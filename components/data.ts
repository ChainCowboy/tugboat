'use client';
import { useEffect, useRef, useState } from 'react';
import { sb, configured } from '@/lib/supabase';

export type Session = {
  id: string; builder_id: string; title: string; visibility: 'public' | 'private'; live: boolean;
  started_at: string; updated_at: string; model: string | null; wpm: number | null; prompt_count: number;
  held_count: number; playlist_name: string | null; playlist_url: string | null;
  dark: boolean; wpm_source: 'estimate' | 'keystrokes';
  now_playing: NowPlaying | null; now_playing_at: string | null;
};
export type NowPlaying = { track: string; name: string; artist: string; playing: boolean; position: number; duration: number };
export type Prompt = {
  id: string; session_id: string; n: number; text: string; held: boolean; response: string | null;
  model: string | null; status: 'working' | 'done'; created_at: string; responded_at: string | null;
};
export type Artifact = {
  id: string; session_id: string; path: string; language: string | null; content: string; bytes: number;
  edits: number; last_prompt_n: number | null; updated_at: string;
};
export type Draft = { text: string; pasting: boolean; dark?: boolean; at: number };

/**
 * Live typing, and Claude's status line while it works, from the Mac helper,
 * over a private Realtime broadcast (never stored).
 * Scrubbed on the builder's Mac before it is sent, and again on the server.
 */
export function useTyping(id: string | null) {
  const [draft, setDraft] = useState<Draft | null>(null);
  const [activity, setActivity] = useState('');
  useEffect(() => {
    setDraft(null);
    setActivity('');
    if (!id || !configured) return;
    const db = sb();
    let ch: ReturnType<typeof db.channel> | null = null;
    let stale: ReturnType<typeof setTimeout> | null = null;
    let alive = true;
    (async () => {
      await db.realtime.setAuth(); // lets Realtime check this viewer may watch the session
      if (!alive) return;
      ch = db
        .channel(`typing:${id}`, { config: { private: true } })
        .on('broadcast', { event: 'draft' }, ({ payload }) => {
          const d = payload as Draft;
          setDraft(d.text || d.pasting ? d : null);
          if (stale) clearTimeout(stale);
          stale = setTimeout(() => setDraft(null), 20_000); // the builder walked away mid-sentence
        })
        .on('broadcast', { event: 'activity' }, ({ payload }) => setActivity(String((payload as { text?: string }).text ?? '')))
        .subscribe();
    })();
    return () => {
      alive = false;
      if (stale) clearTimeout(stale);
      if (ch) db.removeChannel(ch);
    };
  }, [id]);
  return { draft, activity };
}

export type Chat = { id: string; session_id: string; user_id: string; body: string; is_suggestion: boolean; used: boolean; created_at: string };

const STALE_MS = 30 * 60_000;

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
      .subscribe();
    return () => {
      alive = false;
      db.removeChannel(ch);
    };
  }, [id]);

  const isFresh = (aid: string) => Date.now() - (fresh.current[aid] ?? 0) < 15_000;
  return { session, prompts, artifacts, chat, loaded, isFresh, setChat };
}
