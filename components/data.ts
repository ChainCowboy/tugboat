'use client';
import { useEffect, useRef, useState } from 'react';
import { sb, configured } from '@/lib/supabase';

export type Session = {
  id: string; builder_id: string; title: string; visibility: 'public' | 'private'; live: boolean;
  started_at: string; updated_at: string; model: string | null; wpm: number | null; prompt_count: number;
  held_count: number; playlist_name: string | null; playlist_url: string | null;
  dark: boolean; wpm_source: 'estimate' | 'keystrokes';
  now_playing: NowPlaying | null; now_playing_at: string | null;
  build_id: string | null;
};
export type NowPlaying = { track: string; name: string; artist: string; playing: boolean; position: number; duration: number };
export type Prompt = {
  id: string; session_id: string; n: number; text: string; held: boolean; response: string | null;
  model: string | null; status: 'working' | 'done'; created_at: string; responded_at: string | null;
};
export type Artifact = {
  id: string; session_id: string; path: string; language: string | null; content: string; bytes: number;
  edits: number; last_prompt_n: number | null; updated_at: string;
  /** Made on claude.ai: its link (no contents). */
  link?: string | null;
};
export type Draft = { text: string; pasting: boolean; dark?: boolean; at: number };

/** Claude's answer as it's being written, straight off the broadcast (faster than the database copy). */
export type LiveReply = { text: string; done: boolean; model: string | null; n: number; at: number };
/** One thing Claude did while working ("Searching the web", "Reading index.html"), with when it started. */
export type Step = { text: string; at: number };
export type LiveState = {
  draft: Draft | null;
  activity: string;
  /** What Claude has been doing on the current prompt, oldest first. */
  steps: Step[];
  reply: LiveReply | null;
  /** A prompt that just left the message box, before it's confirmed in the conversation. */
  sending: { text: string; held: boolean; at: number } | null;
  /** The confirmed prompt, the moment it lands (before the database copy arrives). */
  landed: { id: string; n: number; text: string; held: boolean; at: number } | null;
  /** The broadcast link: connecting, live, or reconnecting. */
  link: 'connecting' | 'live' | 'lost';
  /** When the last frame arrived (for the "live" pulse). */
  heard: number;
};
const EMPTY: LiveState = { draft: null, activity: '', steps: [], reply: null, sending: null, landed: null, link: 'connecting', heard: 0 };

/**
 * Everything live from a builder's stream, over one private Realtime broadcast per session, shared by every
 * component that asks (the lane, the feed, the home page). Typing, Claude's status, Claude's answer as it's
 * written, and prompts as they land. Frames carry the helper's sequence number: late, out-of-order ones are
 * dropped. The link reconnects by itself. Scrubbed on the builder's Mac before it's sent, and again on the server.
 */
type Hub = { state: LiveState; subs: Set<(s: LiveState) => void>; stop: () => void };
const hubs = new Map<string, Hub>();

function openHub(id: string): Hub {
  const db = sb();
  const hub: Hub = { state: { ...EMPTY }, subs: new Set(), stop: () => {} };
  const lastSeq: Record<string, number> = {};
  let ch: ReturnType<typeof db.channel> | null = null;
  // what was last sent: a late or repeated typing frame with this same text is the sent prompt, not new typing
  let sentText = '';
  const squash = (t: string) => t.replace(/\s+/g, ' ').trim();
  const wasSent = (t: string) => { const q = squash(t); return !!q && !!sentText && (sentText === q || (q.length >= 12 && sentText.startsWith(q))); };
  let alive = true, retry: ReturnType<typeof setTimeout> | null = null, stale: ReturnType<typeof setTimeout> | null = null;
  const set = (patch: Partial<LiveState>) => {
    hub.state = { ...hub.state, ...patch, heard: patch.link ? hub.state.heard : Date.now() };
    hub.subs.forEach((f) => f(hub.state));
  };
  // drop frames older than the newest one already shown for that kind
  const fresh = (kind: string, p: { seq?: number }) => {
    if (typeof p.seq !== 'number') return true;
    if (p.seq <= (lastSeq[kind] ?? -1)) return false;
    lastSeq[kind] = p.seq;
    return true;
  };
  const connect = async () => {
    if (!alive) return;
    await db.realtime.setAuth(); // lets Realtime check this viewer may watch the session
    if (!alive) return;
    ch = db
      .channel(`typing:${id}`, { config: { private: true } })
      .on('broadcast', { event: 'draft' }, ({ payload }) => {
        const d = payload as Draft & { seq?: number; sent?: boolean };
        if (!fresh('draft', d)) return;
        if (d.text && wasSent(d.text)) { if (hub.state.draft) set({ draft: null }); return; }
        if (d.text) sentText = ''; // typing something new
        set({ draft: d.text || d.pasting ? d : null });
        if (stale) clearTimeout(stale);
        stale = setTimeout(() => set({ draft: null }), 300_000); // the builder walked away mid-sentence
      })
      .on('broadcast', { event: 'activity' }, ({ payload }) => {
        const a = payload as { text?: string; seq?: number };
        if (!fresh('activity', a)) return;
        const text = String(a.text ?? '');
        const steps = hub.state.steps;
        set({ activity: text, steps: text && steps[steps.length - 1]?.text !== text ? [...steps, { text, at: Date.now() }].slice(-12) : steps });
      })
      .on('broadcast', { event: 'sending' }, ({ payload }) => {
        const p = payload as { text: string; held: boolean; seq?: number };
        if (!fresh('sending', p)) return;
        if (!p.text && !p.held) { set({ sending: null }); return; } // the helper took it back: not a send after all
        if (p.text) sentText = squash(p.text);
        set({ sending: { text: p.text, held: p.held, at: Date.now() }, draft: null });
      })
      .on('broadcast', { event: 'prompt' }, ({ payload }) => {
        const p = payload as { id: string; n: number; text: string; held: boolean };
        if (p.text) sentText = squash(p.text);
        // a new prompt: Claude's steps start over (the previous answer stays, matched by its number)
        set({ landed: { ...p, at: Date.now() }, sending: null, steps: [], activity: '', draft: null });
      })
      .on('broadcast', { event: 'reply' }, ({ payload }) => {
        const r = payload as { text: string; done: boolean; model: string | null; n: number; seq?: number };
        if (!fresh('reply', r)) return;
        // a straggler from an earlier prompt's answer never paints over the current one
        if (hub.state.landed && typeof r.n === 'number' && r.n < hub.state.landed.n) return;
        set({ reply: { text: r.text, done: r.done, model: r.model, n: r.n, at: Date.now() }, ...(r.done ? { activity: '' } : {}) });
      })
      .subscribe((status) => {
        if (status === 'SUBSCRIBED') set({ link: 'live' });
        else if (status === 'CHANNEL_ERROR' || status === 'TIMED_OUT' || status === 'CLOSED') {
          set({ link: 'lost' });
          if (alive && !retry) retry = setTimeout(() => { retry = null; if (ch) db.removeChannel(ch); ch = null; connect(); }, 1500);
        }
      });
  };
  connect();
  // coming back to the tab: make sure the link is still up
  const wake = () => { if (document.visibilityState === 'visible' && hub.state.link !== 'live' && !retry) { if (ch) db.removeChannel(ch); ch = null; connect(); } };
  document.addEventListener('visibilitychange', wake);
  hub.stop = () => {
    alive = false;
    if (retry) clearTimeout(retry);
    if (stale) clearTimeout(stale);
    document.removeEventListener('visibilitychange', wake);
    if (ch) db.removeChannel(ch);
  };
  return hub;
}

/** Live state for a session (null id: nothing). Shared: many components, one channel. */
export function useLive(id: string | null): LiveState {
  const [state, setState] = useState<LiveState>(() => (id && hubs.get(id)?.state) || EMPTY);
  useEffect(() => {
    if (!id || !configured) { setState(EMPTY); return; }
    let hub = hubs.get(id);
    if (!hub) { hub = openHub(id); hubs.set(id, hub); }
    hub.subs.add(setState);
    setState(hub.state);
    return () => {
      hub!.subs.delete(setState);
      // keep the channel a moment in case another component picks it up (page changes, re-renders)
      setTimeout(() => { if (hub && hub.subs.size === 0 && hubs.get(id) === hub) { hub.stop(); hubs.delete(id); } }, 3000);
    };
  }, [id]);
  return state;
}

/** Live typing and Claude's status line (the old shape, for the places that only need those). */
export function useTyping(id: string | null) {
  const s = useLive(id);
  return { draft: s.draft, activity: s.activity };
}

export type Chat = { id: string; session_id: string; user_id: string; body: string; is_suggestion: boolean; used: boolean; created_at: string; pinned?: boolean; source?: string | null; artifact_id?: string | null };

const STALE_MS = 30 * 60_000;

/** For the catch-up checks: only touch the list if a prompt actually changed (keeps the feed from re-drawing). */
function mergePrompt<T extends Prompt>(l: T[], row: T, sort: (a: T, b: T) => number) {
  const x = l.find((y) => y.id === row.id);
  if (x && x.status === row.status && x.response === row.response && x.text === row.text && x.model === row.model) return l;
  return upsert(l, row, sort);
}

/** Ask the open page to re-check now (after you send, pin or use something), not at the next poll. */
export const poke = () => { if (typeof window !== 'undefined') window.dispatchEvent(new Event('tugboat:poke')); };
/** Replace changed rows (same id) and add new ones, keeping the list's order. */
function mergeRows<T extends { id: string }>(list: T[], rows: T[], sort: (a: T, b: T) => number): T[] {
  let changed = false;
  const byId = new Map(list.map((x) => [x.id, x]));
  for (const r of rows) {
    const cur = byId.get(r.id);
    if (!cur || JSON.stringify(cur) !== JSON.stringify(r)) { byId.set(r.id, r); changed = true; }
  }
  return changed ? [...byId.values()].sort(sort) : list;
}

function upsert<T extends { id: string }>(list: T[], row: T, sort?: (a: T, b: T) => number) {
  const i = list.findIndex((x) => x.id === row.id);
  const next = i >= 0 ? list.map((x, j) => (j === i ? { ...x, ...row } : x)) : [...list, row];
  return sort ? next.sort(sort) : next;
}

/** Live sessions in a scope. RLS already limits private ones to people who were invited. */
export function useLiveSessions(scope: 'public' | 'private') {
  const [list, setList] = useState<Session[] | null>(null);
  useEffect(() => {
    if (!configured) return;
    const db = sb();
    let alive = true;
    const load = async () => {
      const { data } = await db
        .from('sessions')
        .select('*')
        .eq('live', true)
        .eq('visibility', scope)
        .gte('updated_at', new Date(Date.now() - STALE_MS).toISOString())
        .order('updated_at', { ascending: false });
      if (alive) setList((data as Session[]) ?? []);
    };
    load();
    let t: ReturnType<typeof setTimeout> | null = null;
    const ch = db
      .channel(`sessions-${scope}-${Math.random().toString(36).slice(2)}`)
      .on('postgres_changes', { event: '*', schema: 'public', table: 'sessions' }, () => {
        if (t) clearTimeout(t);
        t = setTimeout(load, 400);
      })
      .subscribe();
    const poll = setInterval(load, 60_000);
    return () => {
      alive = false;
      clearInterval(poll);
      if (t) clearTimeout(t);
      db.removeChannel(ch);
    };
  }, [scope]);
  return list;
}

/** One session with its prompts, artifacts and chat, kept live. */
export function useSession(id: string | null) {
  const [session, setSession] = useState<Session | null>(null);
  const [prompts, setPrompts] = useState<Prompt[]>([]);
  const [artifacts, setArtifacts] = useState<Artifact[]>([]);
  const [chat, setChat] = useState<Chat[]>([]);
  const [loaded, setLoaded] = useState(false);
  const fresh = useRef<Record<string, number>>({});

  useEffect(() => {
    setSession(null); setPrompts([]); setArtifacts([]); setChat([]); setLoaded(false);
    if (!id || !configured) return;
    const db = sb();
    let alive = true;
    (async () => {
      const [s, p, a, c] = await Promise.all([
        db.from('sessions').select('*').eq('id', id).maybeSingle(),
        db.from('prompts').select('*').eq('session_id', id).order('n'),
        db.from('artifacts').select('*').eq('session_id', id).order('updated_at', { ascending: false }),
        db.from('chat_messages').select('*').eq('session_id', id).order('created_at', { ascending: false }).limit(150),
      ]);
      if (!alive) return;
      setSession(s.data as Session | null);
      setPrompts((p.data as Prompt[]) ?? []);
      setArtifacts((a.data as Artifact[]) ?? []);
      setChat(((c.data as Chat[]) ?? []).reverse());
      setLoaded(true);
    })();
    const byN = (a: Prompt, b: Prompt) => a.n - b.n;
    const byUpdated = (a: Artifact, b: Artifact) => b.updated_at.localeCompare(a.updated_at);
    const byTime = (a: Chat, b: Chat) => a.created_at.localeCompare(b.created_at);
    const f = `session_id=eq.${id}`;
    const ch = db
      .channel(`session-${id}-${Math.random().toString(36).slice(2)}`)
      .on('postgres_changes', { event: '*', schema: 'public', table: 'sessions', filter: `id=eq.${id}` }, (e) => {
        if (e.new && 'id' in e.new) setSession((s) => ({ ...(s ?? {}), ...(e.new as Session) }));
      })
      .on('postgres_changes', { event: '*', schema: 'public', table: 'prompts', filter: f }, (e) => {
        if (e.eventType === 'DELETE') setPrompts((l) => l.filter((x) => x.id !== (e.old as Prompt).id));
        else setPrompts((l) => upsert(l, e.new as Prompt, byN));
      })
      .on('postgres_changes', { event: '*', schema: 'public', table: 'artifacts', filter: f }, (e) => {
        if (e.eventType === 'DELETE') return setArtifacts((l) => l.filter((x) => x.id !== (e.old as Artifact).id));
        const row = e.new as Artifact;
        fresh.current[row.id] = Date.now();
        setArtifacts((l) => upsert(l, row, byUpdated));
      })
      .on('postgres_changes', { event: '*', schema: 'public', table: 'chat_messages', filter: f }, (e) => {
        if (e.eventType === 'DELETE') setChat((l) => l.filter((x) => x.id !== (e.old as Chat).id));
        else setChat((l) => upsert(l, e.new as Chat, byTime).slice(-200));
      })
      .subscribe((status, err) => {
        if (status !== 'SUBSCRIBED') console.warn(`[tugboat] live updates for this session: ${status}`, err?.message ?? '');
      });
    // Safety net: while the session is on deck, also check every few seconds, so the feed catches up
    // even if the live connection drops or is refused.
    const check = async () => {
      if (!alive || document.hidden) return;
      const { data: c } = await db.from('chat_messages').select('*').eq('session_id', id).order('created_at', { ascending: false }).limit(60);
      if (alive && c) setChat((l) => mergeRows(l, c as Chat[], (a, b) => a.created_at.localeCompare(b.created_at)).slice(-200));
      const { data: s } = await db.from('sessions').select('*').eq('id', id).maybeSingle();
      if (!alive || !s) return;
      setSession((cur) => (cur && cur.updated_at === (s as Session).updated_at && cur.live === (s as Session).live ? cur : { ...(cur ?? {}), ...(s as Session) }));
      if (!(s as Session).live) return;
      const [p, a] = await Promise.all([
        db.from('prompts').select('*').eq('session_id', id).order('n', { ascending: false }).limit(8),
        db.from('artifacts').select('*').eq('session_id', id).order('updated_at', { ascending: false }).limit(10),
      ]);
      if (!alive) return;
      for (const row of (p.data as Prompt[]) ?? []) setPrompts((l) => mergePrompt(l, row, byN));
      for (const row of (a.data as Artifact[]) ?? []) setArtifacts((l) => (l.some((x) => x.id === row.id && x.updated_at === row.updated_at) ? l : upsert(l, row, byUpdated)));
    };
    const poll = setInterval(check, 3000);
    window.addEventListener('tugboat:poke', check);
    return () => {
      alive = false;
      clearInterval(poll);
      window.removeEventListener('tugboat:poke', check);
      db.removeChannel(ch);
    };
  }, [id]);

  const isFresh = (aid: string) => Date.now() - (fresh.current[aid] ?? 0) < 15_000;
  return { session, prompts, artifacts, chat, loaded, isFresh, setChat };
}

// ---------------------------------------------------------------------------
// Builds: the thing being made. Sessions are its chapters; several crew can be live in it at once.
// ---------------------------------------------------------------------------
export type Build = {
  id: string; title: string; description: string | null; note: string | null; created_by: string;
  visibility: 'public' | 'private'; swarm_id: string | null; status: 'open' | 'done'; created_at: string; updated_at: string;
  mate_standing?: string | null; mate_at?: string | null; mate_claim?: string | null;
  /** What this Voyage sets out to do, how it's going, and when it should make landfall. */
  mission?: string | null; course?: 'on_course' | 'rough_water' | 'becalmed' | 'landfall'; eta?: string | null;
  /** The Voyage this one was forked from, if any. */
  forked_from?: string | null;
  /** A helm hand-off in progress: held for this person until then. */
  helm_held_for?: string | null; helm_held_until?: string | null;
};
export type MateEntry = { id: string; build_id: string; text: string; prompts_covered: number; created_at: string };
export type Crew = { build_id: string; user_id: string; role: 'owner' | 'crew'; joined_at: string; spotter?: boolean };
export type Todo = { id: string; build_id: string; text: string; assignee: string | null; done: boolean; created_by: string; created_at: string; done_at: string | null; done_by: string | null;
  status?: 'todo' | 'doing' | 'done'; due?: string | null; sort?: number | null };
export type Flag = { id: string; build_id: string; prompt_id: string | null; artifact_id: string | null; note: string | null; quote?: string | null; created_by: string; created_at: string; resolved: boolean };
export type Nudge = { id: string; build_id: string; from_user: string; to_user: string | null; text: string; created_at: string };

/** A Build with its crew, every session, every prompt and file, and its room chat, kept live. */
export function useBuild(id: string | null) {
  const [build, setBuild] = useState<Build | null>(null);
  const [crew, setCrew] = useState<Crew[]>([]);
  const [sessions, setSessions] = useState<Session[]>([]);
  const [prompts, setPrompts] = useState<Prompt[]>([]);
  const [artifacts, setArtifacts] = useState<Artifact[]>([]);
  const [chat, setChat] = useState<Chat[]>([]);
  const [todos, setTodos] = useState<Todo[]>([]);
  const [flags, setFlags] = useState<Flag[]>([]);
  const [mate, setMate] = useState<MateEntry[]>([]);
  const [loaded, setLoaded] = useState(false);
  const ids = useRef<Set<string>>(new Set());
  const fresh = useRef<Record<string, number>>({});

  useEffect(() => {
    setBuild(null); setCrew([]); setSessions([]); setPrompts([]); setArtifacts([]); setChat([]); setTodos([]); setFlags([]); setMate([]); setLoaded(false);
    ids.current = new Set();
    if (!id || !configured) return;
    const db = sb();
    let alive = true;
    const byTime = (a: Prompt, b: Prompt) => a.created_at.localeCompare(b.created_at);
    const byUpdated = (a: Artifact, b: Artifact) => b.updated_at.localeCompare(a.updated_at);
    const byChat = (a: Chat, b: Chat) => a.created_at.localeCompare(b.created_at);
    const loadSessions = async () => {
      const { data } = await db.from('sessions').select('*').eq('build_id', id).order('started_at');
      const list = (data as Session[]) ?? [];
      const sids = list.map((s) => s.id);
      ids.current = new Set(sids);
      const [p, a] = sids.length
        ? await Promise.all([
            db.from('prompts').select('*').in('session_id', sids).order('created_at').limit(2000),
            db.from('artifacts').select('*').in('session_id', sids).order('updated_at', { ascending: false }).limit(500),
          ])
        : [{ data: [] }, { data: [] }];
      if (!alive) return;
      setSessions(list);
      setPrompts((p.data as Prompt[]) ?? []);
      setArtifacts((a.data as Artifact[]) ?? []);
    };
    (async () => {
      const [b, c, ch, td, fl, me2] = await Promise.all([
        db.from('builds').select('*').eq('id', id).maybeSingle(),
        db.from('build_members').select('*').eq('build_id', id).order('joined_at'),
        db.from('chat_messages').select('*').eq('build_id', id).order('created_at', { ascending: false }).limit(150),
        db.from('todos').select('*').eq('build_id', id).order('created_at'),
        db.from('flags').select('*').eq('build_id', id).order('created_at', { ascending: false }).limit(100),
        db.from('mate_entries').select('*').eq('build_id', id).order('created_at', { ascending: false }).limit(40),
        loadSessions(),
      ]);
      if (!alive) return;
      setTodos((td.data as Todo[]) ?? []);
      setFlags((fl.data as Flag[]) ?? []);
      setMate((me2.data as MateEntry[]) ?? []);
      setBuild(b.data as Build | null);
      setCrew((c.data as Crew[]) ?? []);
      setChat(((ch.data as Chat[]) ?? []).reverse());
      setLoaded(true);
    })();
    const ch = db
      .channel(`build-${id}-${Math.random().toString(36).slice(2)}`)
      .on('postgres_changes', { event: '*', schema: 'public', table: 'builds', filter: `id=eq.${id}` }, (e) => {
        if (e.new && 'id' in e.new) setBuild((b) => ({ ...(b ?? {}), ...(e.new as Build) }));
      })
      .on('postgres_changes', { event: '*', schema: 'public', table: 'build_members', filter: `build_id=eq.${id}` }, async () => {
        const { data } = await db.from('build_members').select('*').eq('build_id', id).order('joined_at');
        if (alive) setCrew((data as Crew[]) ?? []);
      })
      .on('postgres_changes', { event: '*', schema: 'public', table: 'sessions', filter: `build_id=eq.${id}` }, (e) => {
        const row = e.new as Session;
        if (!row?.id) return;
        if (!ids.current.has(row.id)) { loadSessions(); return; } // someone new went live in this Build
        setSessions((l) => l.map((s) => (s.id === row.id ? { ...s, ...row } : s)));
      })
      // Prompts and files can't be filtered by Build on the server, so keep the ones from this Build's sessions.
      .on('postgres_changes', { event: '*', schema: 'public', table: 'prompts' }, (e) => {
        const row = (e.eventType === 'DELETE' ? e.old : e.new) as Prompt;
        if (!ids.current.has(row.session_id)) return;
        if (e.eventType === 'DELETE') setPrompts((l) => l.filter((x) => x.id !== row.id));
        else setPrompts((l) => upsert(l, row, byTime));
      })
      .on('postgres_changes', { event: '*', schema: 'public', table: 'artifacts' }, (e) => {
        const row = (e.eventType === 'DELETE' ? e.old : e.new) as Artifact;
        if (!ids.current.has(row.session_id)) return;
        if (e.eventType === 'DELETE') return setArtifacts((l) => l.filter((x) => x.id !== row.id));
        fresh.current[row.id] = Date.now();
        setArtifacts((l) => upsert(l, row, byUpdated));
      })
      .on('postgres_changes', { event: '*', schema: 'public', table: 'chat_messages', filter: `build_id=eq.${id}` }, (e) => {
        if (e.eventType === 'DELETE') setChat((l) => l.filter((x) => x.id !== (e.old as Chat).id));
        else setChat((l) => upsert(l, e.new as Chat, byChat).slice(-200));
      })
      .subscribe((status, err) => {
        if (status !== 'SUBSCRIBED') console.warn(`[tugboat] live updates for this Voyage: ${status}`, err?.message ?? '');
      });
    // The Crow's Nest extras on their own connection: if one of these is missing, chat and the feed still flow.
    const ch2 = db
      .channel(`build-x-${id}-${Math.random().toString(36).slice(2)}`)
      .on('postgres_changes', { event: 'INSERT', schema: 'public', table: 'mate_entries', filter: `build_id=eq.${id}` }, (e) => {
        setMate((l) => [e.new as MateEntry, ...l.filter((x) => x.id !== (e.new as MateEntry).id)].slice(0, 60));
      })
      .on('postgres_changes', { event: '*', schema: 'public', table: 'todos', filter: `build_id=eq.${id}` }, (e) => {
        if (e.eventType === 'DELETE') setTodos((l) => l.filter((x) => x.id !== (e.old as Todo).id));
        else setTodos((l) => upsert(l, e.new as Todo, (a, b) => a.created_at.localeCompare(b.created_at)));
      })
      .on('postgres_changes', { event: '*', schema: 'public', table: 'flags', filter: `build_id=eq.${id}` }, (e) => {
        if (e.eventType === 'DELETE') setFlags((l) => l.filter((x) => x.id !== (e.old as Flag).id));
        else setFlags((l) => upsert(l, e.new as Flag, (a, b) => b.created_at.localeCompare(a.created_at)));
      })
      .subscribe((status, err) => {
        if (status !== 'SUBSCRIBED') console.warn(`[tugboat] live updates for this Voyage's log, to-dos and flags: ${status}`, err?.message ?? '');
      });
    // Safety net: check the legs on deck every few seconds, in case live updates are interrupted.
    const check = async () => {
      if (!alive || document.hidden) return;
      // Chat (with pins and used suggestions), the crew, to-dos, flags and the Voyage itself.
      const [c, m, td, fl, b] = await Promise.all([
        db.from('chat_messages').select('*').eq('build_id', id).order('created_at', { ascending: false }).limit(60),
        db.from('build_members').select('*').eq('build_id', id).order('joined_at'),
        db.from('todos').select('*').eq('build_id', id).order('created_at'),
        db.from('flags').select('*').eq('build_id', id).order('created_at', { ascending: false }).limit(100),
        db.from('builds').select('*').eq('id', id).maybeSingle(),
      ]);
      if (!alive) return;
      if (c.data) setChat((l) => mergeRows(l, c.data as Chat[], byChat).slice(-200));
      if (m.data) setCrew((l) => (JSON.stringify(l) === JSON.stringify(m.data) ? l : (m.data as Crew[])));
      if (td.data) setTodos((l) => (JSON.stringify(l) === JSON.stringify(td.data) ? l : (td.data as Todo[])));
      if (fl.data) setFlags((l) => (JSON.stringify(l) === JSON.stringify(fl.data) ? l : (fl.data as Flag[])));
      if (b.data) setBuild((cur) => (JSON.stringify(cur) === JSON.stringify(b.data) ? cur : (b.data as Build)));
      const { data: ss } = await db.from('sessions').select('*').eq('build_id', id).order('started_at');
      if (!alive || !ss) return;
      const list = ss as Session[];
      if (list.some((x) => !ids.current.has(x.id))) { loadSessions(); return; }
      setSessions(list);
      const liveIds = list.filter((x) => x.live).map((x) => x.id);
      if (!liveIds.length) return;
      const { data: p } = await db.from('prompts').select('*').in('session_id', liveIds).order('created_at', { ascending: false }).limit(12);
      if (!alive) return;
      for (const row of (p as Prompt[]) ?? []) setPrompts((l) => mergePrompt(l, row, byTime));
    };
    const poll = setInterval(check, 3000);
    window.addEventListener('tugboat:poke', check);
    return () => {
      alive = false;
      clearInterval(poll);
      window.removeEventListener('tugboat:poke', check);
      db.removeChannel(ch);
      db.removeChannel(ch2);
    };
  }, [id]);

  const isFresh = (aid: string) => Date.now() - (fresh.current[aid] ?? 0) < 15_000;
  return { build, crew, sessions, prompts, artifacts, chat, todos, flags, mate, loaded, isFresh };
}

export type Here = { user_id: string; name: string; avatar: string | null; live: boolean; tab: 'feed' | 'arts' | 'note' };

/** Who's in a Build room right now (Realtime presence on a private channel). */
export function useRoom(buildId: string | null, me: { id: string; name: string; avatar: string | null } | null, mine: Omit<Here, 'user_id' | 'name' | 'avatar'>) {
  const [here, setHere] = useState<Here[]>([]);
  const ch = useRef<ReturnType<ReturnType<typeof sb>['channel']> | null>(null);
  useEffect(() => {
    setHere([]);
    if (!buildId || !me || !configured) return;
    const db = sb();
    let alive = true;
    (async () => {
      await db.realtime.setAuth();
      if (!alive) return;
      const c = db.channel(`room:${buildId}`, { config: { private: true, presence: { key: me.id } } });
      c.on('presence', { event: 'sync' }, () => {
        const state = c.presenceState<Here>();
        setHere(Object.values(state).map((v) => v[0]).filter(Boolean));
      }).subscribe(async (status) => {
        if (status === 'SUBSCRIBED') await c.track({ user_id: me.id, name: me.name, avatar: me.avatar, ...mine });
      });
      ch.current = c;
    })();
    return () => {
      alive = false;
      if (ch.current) db.removeChannel(ch.current);
      ch.current = null;
    };
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [buildId, me?.id]);
  // Update what I'm doing (live, which tab) without rejoining.
  useEffect(() => {
    if (ch.current && me) ch.current.track({ user_id: me.id, name: me.name, avatar: me.avatar, ...mine }).catch(() => {});
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [mine.live, mine.tab]);
  return here;
}
