'use client';
/**
 * A Voyage: one project, its crew and everyone aboard watching. Faces light up when they're here, the Captain
 * is marked, everyone on deck lands in one feed, and you see each of them typing or Claude working for them.
 */
import Link from 'next/link';
import { useRouter } from 'next/navigation';
import { Fragment, useCallback, useEffect, useMemo, useRef, useState } from 'react';
import { sb, configured } from '@/lib/supabase';
import Artifacts, { withoutDupes } from './Artifacts';
import { poke, useBuild, useLive, useRoom, useTyping, type Artifact, type Build, type Crew, type Prompt, type Session } from './data';
import Todos from './Todos';
import { MatePanel, useLastAboard, WhileAway } from './FirstMate';
import { PickItUp } from './PickItUp';
import { PublishForm } from './Publish';
import { Inline } from './RichText';
import { ChatRail, Entry, Incoming } from './SessionView';
import { sound } from './sound';
import { RoleCard, ShipsRoles, type RoleKey } from './Roles';
import { InviteCard } from './Invite';
import Mission from './Mission';
import Cheers from './Cheers';
import { PlayModal, SeaTrialsLive } from './SeaTrial';
import { useDeleteVoyage } from './DeleteVoyage';
import { TugSprite, useTugs } from './TugSprite';
import { shipFor } from './ships';
import { ago, Avatar, clock, dur, NotConfigured, Rate, useKeys, useMe, usePeople, useRate, useStopStreaming, useTick, useUI, useFeedScroll, guestBlocked } from './ui';

type Person = { name: string; handle: string | null; avatar: string | null };

/** One crew member on deck: what they're typing, or what Claude is doing for them. */
export function Lane({ s, who, tone, mine, prompts, tug }: { s: Session; who: Person; tone: number; mine: boolean; prompts: Prompt[]; tug: unknown }) {
  const live = useLive(s.id);
  const { draft, activity } = live;
  const cur = prompts.find((p) => p.session_id === s.id && p.status === 'working');
  // Typing speed right now: characters over the last few seconds of snapshots.
  const samples = useRef<{ n: number; at: number }[]>([]);
  const [wpm, setWpm] = useState(0);
  useEffect(() => {
    const n = (draft?.text ?? '').length, at = Date.now();
    const list = [...samples.current.filter((x) => at - x.at < 6000), { n, at }];
    samples.current = list;
    const first = list[0], gained = n - first.n, secs = (at - first.at) / 1000;
    setWpm(secs > 1.5 && gained > 0 ? Math.min(220, Math.round((gained / 5) / (secs / 60))) : 0);
  }, [draft?.text]);
  useTick(cur || live.sending ? 1000 : 0);
  const typed = useRef(0);
  useEffect(() => {
    const n = draft?.pasting ? typed.current : (draft?.text ?? '').length;
    const d = n - typed.current;
    if (!mine && d > 0 && d <= 12) sound.keys(d);
    typed.current = n;
  }, [draft?.text, draft?.pasting, mine]);
  const typing = !!(draft?.text || draft?.pasting);
  // Typing wins: while Claude works on the last prompt, the next one being typed shows here as it's written.
  const sending = live.sending && Date.now() - live.sending.at < 20_000 && !cur;
  const state = s.dark ? 'dark' : typing ? 'typing' : sending ? 'sending' : cur ? 'working' : 'idle';
  return (
    <div className={`lane t${tone % 4} ${state}`}>
      <Avatar p={who} size={28} />
      <div className="lane-txt">
        <span className="lbl lane-status">{mine ? 'You' : who.name} · {state === 'typing' ? (cur ? `typing the next prompt · Claude is working · ${clock(cur.created_at)}` : 'typing') : state === 'sending' ? 'sent! Claude is picking it up…' : state === 'working' ? `Claude is ${live.reply && !live.reply.done ? 'writing the answer' : 'working'} · ${clock(cur!.created_at)}` : state === 'dark' ? 'dark: typing hidden' : 'here, not typing'}
          {state === 'typing' && wpm > 0 && <span className={`wpm-chip ${wpm >= 90 ? 'hot' : ''}`} title="Typing speed right now">⚡ {wpm} wpm</span>}
          <span className={`link-dot ${live.link}`} title={live.link === 'live' ? 'Live link: connected' : live.link === 'lost' ? 'Live link: reconnecting…' : 'Live link: connecting…'} /></span>
        <div className="lane-line">
          {/* The prompt just sent is already in the feed: here, only what Claude is doing with it. */}
          {state === 'sending' ? <span className="activity">Sent to Claude ✓</span>
            : state === 'working' ? <span className="activity">{live.reply && !live.reply.done ? `✍ ${live.reply.text.trim().split(/\s+/).length} words so far` : activity || 'Thinking…'}</span>
            : state === 'typing' ? <>{draft?.pasting ? 'Pasting…' : <Inline text={(draft?.text ?? '').slice(-4000)} />}<span className="caret" aria-hidden="true" /></>
            : <span className="mute">—</span>}
        </div>
      </div>
      {/* their tug, beside what they're typing: it chugs while Claude works on the prompt */}
      <span className="lane-tug" title={mine ? 'Your tug' : `${who.name}’s tug`}><span className="lane-wake" aria-hidden /><TugSprite tug={tug} width={92} /></span>
    </div>
  );
}

function GoLiveHere({ build, chapter, done }: { build: Build; chapter: number; done: () => void }) {
  const { toast, modal } = useUI();
  const [title, setTitle] = useState(`${build.title}: leg ${chapter}`);
  const go = async () => {
    const { error } = await sb().rpc('go_live', { p_title: title.trim() || build.title, p_build: build.id });
    if (error) return toast(/helm/.test(error.message) ? error.message : 'Couldn’t attach your tug');
    modal(null);
    sound.send();
    toast('Your tug is attached. Prompt Claude as usual; everyone aboard sees it here.');
    done();
  };
  return (
    <form className="form" onSubmit={(e) => { e.preventDefault(); go(); }}>
      <h3 style={{ margin: 0 }}>Attach your tug: {build.title}</h3>
      <p className="note" style={{ margin: 0 }}>Your prompts and Claude’s replies become this Voyage’s feed. The crew watches and suggests; pass the towline (H) when someone else should steer. Cast off here (E) or from the tug menu (⌃⌥L).</p>
      <label>What are you working on?<input className="field" autoFocus maxLength={120} value={title} onChange={(e) => setTitle(e.target.value)} /></label>
      <div><button className="btn pri">Attach your tug <kbd>Enter</kbd></button></div>
    </form>
  );
}

/** Music on/off for whoever's on the line. The helper shares Spotify; this decides whether Tugboat shows it. */
function MusicSwitch({ userId, playing }: { userId: string; playing: string | null }) {
  const { toast } = useUI();
  const [on, setOn] = useState<boolean | null>(null);
  useEffect(() => {
    sb().from('profiles').select('share_music').eq('id', userId).maybeSingle()
      .then(({ data }) => setOn((data as { share_music?: boolean } | null)?.share_music !== false));
  }, [userId]);
  if (on === null) return null;
  const flip = async () => {
    const next = !on;
    setOn(next);
    const { error } = await sb().from('profiles').update({ share_music: next }).eq('id', userId);
    if (error) { setOn(!next); return toast(/share_music/.test(error.message) ? 'Music needs a database update: run 20261210000000_music_flags_crew_requests.sql in the Supabase SQL editor' : `Couldn’t change it: ${error.message}`); }
    toast(next ? 'Music on: the crew hears what you play in Spotify' : 'Music off: your Spotify stays private');
  };
  return (
    <button className={`btn ${on ? 'on' : ''}`} onClick={flip} aria-pressed={on} data-key="b"
      title={on ? (playing ? `Sharing: ${playing}` : 'Sharing your Spotify when it plays') : 'Not sharing your music'}>
      {on ? '🎵 Music on' : '🔇 Music off'} <kbd>B</kbd>
    </button>
  );
}

/**
 * Spotting: highlight words in any reply to flag them or pin them to the crew chat. A small toolbar
 * appears over the selection.
 */
function SpotterTools({ buildId, box, flag }: { buildId: string; box: React.RefObject<HTMLDivElement | null>; flag: (promptId: string, quote: string) => void }) {
  const me = useMe();
  const { toast } = useUI();
  const [sel, setSel] = useState<{ text: string; promptId: string; x: number; y: number } | null>(null);
  useEffect(() => {
    const el = box.current;
    if (!el) return;
    const check = () => setTimeout(() => {
      const s = window.getSelection();
      const text = s?.toString().trim() ?? '';
      if (!s || !text || s.rangeCount === 0) return setSel(null);
      const node = s.anchorNode instanceof Element ? s.anchorNode : s.anchorNode?.parentElement;
      const entry = node?.closest<HTMLElement>('[data-prompt]');
      if (!entry || !el.contains(entry)) return setSel(null);
      const r = s.getRangeAt(0).getBoundingClientRect();
      setSel({ text: text.slice(0, 500), promptId: entry.dataset.prompt!, x: r.left + r.width / 2, y: r.top });
    }, 0);
    el.addEventListener('mouseup', check);
    el.addEventListener('keyup', check);
    const clear = () => setSel(null);
    el.addEventListener('scroll', clear, { passive: true });
    return () => { el.removeEventListener('mouseup', check); el.removeEventListener('keyup', check); el.removeEventListener('scroll', clear); };
  }, [box]);
  if (!sel) return null;
  const pinToChat = async () => {
    if (!me) return;
    if (guestBlocked('chat with the crew')) return;
    const { data, error } = await sb().from('chat_messages').insert({ build_id: buildId, user_id: me.id, body: `“${sel.text}”` }).select('id').single();
    if (error || !data) return toast(`Couldn’t post it: ${error?.message ?? 'unknown error'}`);
    await sb().rpc('pin_message', { p_message: (data as { id: string }).id, p_on: true });
    poke(); toast('Pinned to the crew chat'); setSel(null); window.getSelection()?.removeAllRanges();
  };
  return (
    <div className="spot-pop" style={{ left: sel.x, top: sel.y }} onMouseDown={(e) => e.preventDefault()}>
      <button className="btn sm" onClick={() => { flag(sel.promptId, sel.text); setSel(null); }} data-key="q">⚑ Flag this <kbd>Q</kbd></button>
      <button className="btn sm" onClick={pinToChat} data-key="i">📌 Pin to chat <kbd>I</kbd></button>
    </div>
  );
}

function ForkForm({ build, onDone }: { build: Build; onDone: (id: string, next: 'fork-live' | 'fork-setup') => void }) {
  const { toast, modal } = useUI();
  const [title, setTitle] = useState(`${build.title} (my version)`);
  const [vis, setVis] = useState<'public' | 'private'>(build.visibility);
  const [busy, setBusy] = useState(false);
  const go = async () => {
    setBusy(true);
    const { data, error } = await sb().rpc('fork_build', { p_build: build.id, p_title: title.trim() || build.title, p_visibility: vis });
    if (error || !data) { setBusy(false); return toast(error?.message ?? 'Could not fork it'); }
    const nid = data as string;
    // Straight to the helm of your new Voyage if your Mac is connected; otherwise, the steps to get there.
    const { count } = await sb().from('builder_keys').select('id', { count: 'exact', head: true }).is('revoked_at', null);
    let live = false;
    if (count) {
      const { error: le } = await sb().rpc('go_live', { p_title: `${title.trim() || build.title}: leg 1`, p_build: nid });
      live = !le;
    }
    setBusy(false);
    modal(null); sound.star();
    onDone(nid, live ? 'fork-live' : 'fork-setup');
  };
  return (
    <form className="form" onSubmit={(e) => { e.preventDefault(); go(); }}>
      <h3 style={{ margin: 0 }}>⑂ Fork {build.title}</h3>
      <p className="note" style={{ margin: 0 }}>Build your own version: a sister ship in your Fleet that starts with this Voyage’s note and latest files. Your work goes there; this one stays as it is, and shows it has a fork.</p>
      <label>Name it<input className="field" autoFocus maxLength={120} value={title} onChange={(e) => setTitle(e.target.value)} /></label>
      {build.visibility === 'public' ? (
        <fieldset className="chips">
          <legend>Who can see it</legend>
          <button type="button" className="chip" aria-pressed={vis === 'public'} onClick={() => setVis('public')} data-key="u">Public <kbd>U</kbd></button>
          <button type="button" className="chip" aria-pressed={vis === 'private'} onClick={() => setVis('private')} data-key="v">Just me (for now) <kbd>V</kbd></button>
        </fieldset>
      ) : <p className="lbl" style={{ margin: 0 }}>Private, like the original.</p>}
      <div><button className="btn pri" disabled={busy}>{busy ? 'Forking…' : 'Fork it'} <kbd>Enter</kbd></button></div>
    </form>
  );
}

export default function BuildRoom({ id }: { id: string }) {
  useTick(15000);
  const me = useMe();
  const router = useRouter();
  const { modal, toast } = useUI();
  const { build, crew, sessions, prompts, artifacts, chat, todos, flags, mate, loaded, isFresh } = useBuild(id);
  const delVoyage = useDeleteVoyage();
  const lastOf = useMemo(() => new Map<string, string>(), []);
  const lastAboard = useLastAboard(id);
  const [tab, setTab] = useState<'feed' | 'arts' | 'note'>('feed');
  const live = sessions.filter((s) => s.live);
  const myLive = live.find((s) => s.builder_id === me?.id);
  const isCrew = !!me && crew.some((c) => c.user_id === me.id);
  const captain = crew.find((c) => c.role === 'owner')?.user_id ?? build?.created_by;
  const mySeat = crew.find((c) => c.user_id === me?.id);
  const isSpotter = !!mySeat?.spotter;
  const canSpot = !!me && (captain === me.id || isSpotter); // the Captain and spotters steer from the side
  const openFlags = flags.filter((f) => !f.resolved);
  const here = useRoom(id, me ? { id: me.id, name: me.name, avatar: me.avatar } : null, { live: !!myLive, tab });
  const [credited, setCredited] = useState<Map<string, { by: string; playtest: boolean }>>(new Map());
  const people = usePeople([...crew.map((c) => c.user_id), ...sessions.map((s) => s.builder_id), ...here.map((h) => h.user_id), ...[...credited.values()].map((c) => c.by)]);
  // Tugs: whoever attaches sounds their own horn.
  const tugs = useTugs([...crew.map((c) => c.user_id), ...sessions.map((s) => s.builder_id)]);
  const lastTug = useRef<string | null | undefined>(undefined);
  const onLine = sessions.find((s) => s.live)?.builder_id ?? null;
  useEffect(() => {
    if (lastTug.current !== undefined && onLine && onLine !== lastTug.current) sound.tugHorn(tugs(onLine).horn);
    lastTug.current = onLine;
  }, [onLine]); // eslint-disable-line react-hooks/exhaustive-deps
  // The deck is audible: the sea under the hull while you're here, two bells when someone comes aboard, a gull and a bell for a new crewmate.
  useEffect(() => { sound.sea(true); return () => sound.sea(false); }, []);
  const seenAboard = useRef<Set<string> | null>(null), seenCrew = useRef<Set<string> | null>(null);
  useEffect(() => {
    const now = new Set(here.map((h) => h.user_id));
    if (seenAboard.current && [...now].some((u) => !seenAboard.current!.has(u) && u !== me?.id)) sound.aboard();
    seenAboard.current = now;
  }, [here, me?.id]);
  useEffect(() => {
    const now = new Set(crew.map((c) => c.user_id));
    if (seenCrew.current && seenCrew.current.size && [...now].some((u) => !seenCrew.current!.has(u) && u !== me?.id)) sound.crew();
    if (crew.length) seenCrew.current = now;
  }, [crew, me?.id]);
  const tones = useMemo(() => {
    const order = [...new Set([...crew.map((c) => c.user_id), ...sessions.map((s) => s.builder_id)])];
    return (uid: string) => Math.max(0, order.indexOf(uid));
  }, [crew, sessions]);
  const bySession = useMemo(() => new Map(sessions.map((s) => [s.id, s])), [sessions]);
  const log = useRef<HTMLDivElement>(null);

  // Watching counts as watching every live chapter (for stars and listen along).
  useEffect(() => {
    if (!me) return;
    const others = live.filter((s) => s.builder_id !== me.id);
    if (!others.length) return;
    // The one with music goes last, so listen along follows it.
    const ordered = [...others].sort((a, b) => Number(!!a.now_playing) - Number(!!b.now_playing));
    const beat = async () => {
      for (const s of ordered) await sb().from('session_views').upsert({ session_id: s.id, user_id: me.id, last_seen: new Date().toISOString() }, { onConflict: 'session_id,user_id' });
    };
    beat();
    const t = setInterval(beat, 20_000);
    return () => clearInterval(t);
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [me?.id, live.map((s) => s.id + !!s.now_playing).join()]);

  // Sounds: a thunk when anyone's prompt fires, a chime when Claude finishes.
  const heard = useRef<{ n: number; working: number } | null>(null);
  useEffect(() => {
    if (!loaded) return;
    const now = { n: prompts.length, working: prompts.filter((p) => p.status === 'working').length };
    if (heard.current) {
      if (now.n > heard.current.n) sound.send();
      else if (now.working < heard.current.working) sound.done();
    }
    heard.current = now;
  }, [prompts, loaded]);
  useEffect(() => { if (loaded) sound.horn(); }, [loaded]);
  useFeedScroll(log, [prompts.length, prompts.at(-1)?.response, tab], [tab, id]);

  const catchUp = (why: 'join' | 'helm' | 'fork-live' | 'fork-setup' | 'pack' = 'pack') =>
    build && modal(<PickItUp build={build} crew={crew} prompts={prompts} artifacts={artifacts} sessions={sessions} why={why} />);
  const join = async () => {
    if (!me || isCrew) return;
    if (guestBlocked('join the crew')) return;
    const { error } = await sb().from('build_members').insert({ build_id: id, user_id: me.id });
    if (error && !/duplicate|already/i.test(error.message)) return toast(`Couldn’t join: ${error.message}`);
    poke();
    sound.star();
    catchUp('join');
  };

  // The helm: one person streams at a time. Offers to pass it arrive live.
  const [offer, setOffer] = useState<{ from_user: string; to_user: string; expires_at: string } | null>(null);
  const loadOffer = useCallback(async () => {
    const { data } = await sb().from('helm_offers').select('from_user, to_user, expires_at').eq('build_id', id).maybeSingle();
    setOffer(data && new Date(data.expires_at) > new Date() ? data : null);
  }, [id]);
  useEffect(() => {
    loadOffer();
    const ch = sb().channel(`helm:${id}`)
      .on('postgres_changes', { event: '*', schema: 'public', table: 'helm_offers', filter: `build_id=eq.${id}` }, () => loadOffer())
      .subscribe();
    const t = setInterval(loadOffer, 5000);
    return () => { clearInterval(t); sb().removeChannel(ch); };
  }, [id, loadOffer]);
  const atHelm = live[0]; // there's only ever one now
  const heldFor = build?.helm_held_for && build.helm_held_until && new Date(build.helm_held_until) > new Date() ? build.helm_held_for : null;
  const passHelm = () => {
    if (!myLive) return toast('Only the tug on the line can pass the towline');
    const others = crew.filter((c) => c.user_id !== me?.id);
    if (!others.length) return toast('Nobody else is on the crew yet. Copy the link and invite someone.');
    modal(
      <div className="form">
        <h3 style={{ margin: 0 }}>Pass the towline</h3>
        <p className="note" style={{ margin: 0 }}>They get a “attach your tug” button. When they attach, your stream stops and theirs starts, so the feed carries on from their Claude.</p>
        <div className="helm-pick">
          {others.map((c, i) => {
            const p = people(c.user_id);
            return (
              <button key={c.user_id} className="btn" data-key={i < 9 ? String(i + 1) : undefined} onClick={async () => {
                const { error } = await sb().rpc('pass_helm', { p_build: id, p_to: c.user_id });
                if (error) return toast(error.message);
                modal(null); loadOffer(); toast(`Offered the towline to ${p.name}`);
              }}><Avatar p={p} size={22} /> {p.name}{here.some((h) => h.user_id === c.user_id) ? ' · aboard' : ''}{i < 9 && <kbd>{i + 1}</kbd>}</button>
            );
          })}
        </div>
      </div>,
    );
  };
  const takeHelm = async () => {
    const { error } = await sb().rpc('take_helm', { p_build: id });
    if (error) return toast(error.message);
    sound.star(); loadOffer(); router.refresh();
    catchUp('helm');
  };
  const dropOffer = async () => { await sb().rpc('drop_helm_offer', { p_build: id }); loadOffer(); };

  // Forks: where this one came from, and how many sister ships it has.
  const [forks, setForks] = useState<{ count: number; from: { id: string; title: string } | null }>({ count: 0, from: null });
  // Rate of travel: prompts per hour on the line, over the whole Voyage and in the last hour.
  const rate = useRate({ build: id, days: 3650 });
  // Launches: anyone aboard who launches a release puts a notice in the top right of everyone's screen, with a
  // fanfare. Checked every few seconds against the Voyage's legs; the launcher is sent straight back to the feed.
  const [launches, setLaunches] = useState<{ id: string; title: string; builder_id: string; kind: string; lines: number | null; at: number }[]>([]);
  const seenLaunch = useRef<Set<string> | null>(null);
  const sessionIds = sessions.map((x) => x.id).join(',');
  useEffect(() => {
    if (!configured || !sessionIds) return;
    let gone = false;
    const check = async () => {
      const { data } = await sb().from('published').select('id, title, builder_id, kind, lines, created_at').in('session_id', sessionIds.split(',')).order('created_at', { ascending: false }).limit(10);
      if (gone || !data) return;
      if (!seenLaunch.current) { seenLaunch.current = new Set(data.map((d) => d.id)); return; } // what was there before you arrived
      const fresh = data.filter((d) => !seenLaunch.current!.has(d.id));
      if (!fresh.length) return;
      fresh.forEach((d) => seenLaunch.current!.add(d.id));
      sound.launch();
      setLaunches((l) => [...fresh.map((d) => ({ id: d.id, title: d.title, builder_id: d.builder_id, kind: d.kind, lines: d.lines, at: Date.now() })), ...l].slice(0, 3));
    };
    check();
    const t = setInterval(check, 3000);
    const poked = () => check();
    window.addEventListener('tugboat:poke', poked);
    return () => { gone = true; clearInterval(t); window.removeEventListener('tugboat:poke', poked); };
  }, [sessionIds]);
  useEffect(() => {
    if (!launches.length) return;
    const t = setTimeout(() => setLaunches((l) => l.filter((x) => Date.now() - x.at < 14000)), 14500);
    return () => clearTimeout(t);
  }, [launches]);
  const launched = () => { setTab('feed'); poke(); };
  // Launches waiting for sign-off on this Voyage: a strip under the header with Inspect buttons, and two bells
  // when a new one arrives.
  const [asks, setAsks] = useState<{ id: string; title: string; builder_id: string; signed: string[] }[]>([]);
  const seenAsk = useRef<Set<string> | null>(null);
  useEffect(() => {
    if (!configured || !sessionIds) return;
    let gone = false;
    const check = async () => {
      const { data } = await sb().from('launch_requests').select('id, title, builder_id, launch_signoffs(user_id)').in('session_id', sessionIds.split(',')).order('created_at', { ascending: false }).limit(6);
      if (gone || !data) return;
      const rows = (data as unknown as { id: string; title: string; builder_id: string; launch_signoffs: { user_id: string }[] }[]).map((d) => ({ id: d.id, title: d.title, builder_id: d.builder_id, signed: d.launch_signoffs.map((x) => x.user_id) }));
      if (seenAsk.current && rows.some((r) => !seenAsk.current!.has(r.id) && r.builder_id !== me?.id)) sound.aboard();
      seenAsk.current = new Set(rows.map((r) => r.id));
      setAsks(rows);
    };
    check();
    const t = setInterval(check, 4000);
    return () => { gone = true; clearInterval(t); };
  }, [sessionIds, me?.id]);
  useEffect(() => {
    if (!build) return;
    (async () => {
      const [{ count }, from] = await Promise.all([
        sb().from('builds').select('id', { count: 'exact', head: true }).eq('forked_from', build.id),
        build.forked_from ? sb().from('builds').select('id, title').eq('id', build.forked_from).maybeSingle() : Promise.resolve({ data: null }),
      ]);
      setForks({ count: count ?? 0, from: (from.data as { id: string; title: string } | null) ?? null });
    })();
  }, [build?.id, build?.forked_from]); // eslint-disable-line react-hooks/exhaustive-deps
  const fork = () => build && modal(<ForkForm build={build} onDone={(nid, next) => router.push(`/v/${nid}?catchup=${next}`)} />);
  // Just forked: hand over the catch-up pack once the new Voyage opens.
  useEffect(() => {
    if (!loaded || !build || typeof window === 'undefined') return;
    const next = new URLSearchParams(window.location.search).get('catchup');
    if (next === 'fork-live' || next === 'fork-setup') {
      catchUp(next);
      window.history.replaceState(null, '', `/v/${id}`);
    }
    // Came from a Voyage Map's "Fork this Voyage".
    if (new URLSearchParams(window.location.search).get('fork') === '1') {
      window.history.replaceState(null, '', `/v/${id}`);
      fork();
    }
  }, [loaded, build?.id]); // eslint-disable-line react-hooks/exhaustive-deps
  const stopStreamingRaw = useStopStreaming();
  // When the Captain comes off the helm, the Voyage Map is waiting as a draft: offer to review and publish it.
  const stopStreaming = (sid: string) => stopStreamingRaw(sid, () => {
    if (build && me && build.created_by === me.id) modal(
      <>
        <h3>Your Voyage Map is drafted</h3>
        <p className="note" style={{ margin: 0 }}>A chart of this Voyage, prompt by prompt, with the crew, the log and the launches. Nothing leaves your team until you publish it, and you can leave any prompt off first.</p>
        <div style={{ display: 'flex', gap: 8 }}>
          <Link className="btn pri" href={`/map/${id}`} onClick={() => modal(null)} data-key="Enter" autoFocus>Review the map <kbd>Enter</kbd></Link>
          <button className="btn" onClick={() => modal(null)}>Later <kbd>Esc</kbd></button>
        </div>
      </>,
    );
  });
  const goLive = () => {
    if (!build) return;
    if (myLive) return toast('Your tug is already attached');
    modal(<GoLiveHere build={build} chapter={sessions.length + 1} done={() => router.refresh()} />);
  };
  const toggleSpotter = async () => {
    if (!me) return;
    const { error } = await sb().rpc('set_spotter', { p_build: id, p_on: !isSpotter });
    if (error) return toast('Could not change seats');
    if (isSpotter) return toast('You left the spotter seat');
    sound.star();
    showRole('spotter');
  };
  // The ship's roles: which ones are yours right now, one role's card, and the whole list.
  const myRoles: RoleKey[] = [
    ...(me && captain === me.id ? ['captain' as const] : []),
    ...(myLive ? ['helm' as const] : []),
    ...(isCrew ? ['crew' as const] : []),
    ...(isSpotter ? ['spotter' as const] : []),
    ...(!isCrew && !isSpotter ? ['passenger' as const] : []),
  ];
  const showRoles = () => modal(<ShipsRoles mine={myRoles} close={() => modal(null)} open={(r) => showRole(r, true)} />);
  function showRole(r: RoleKey, fromList = false) {
    modal(<RoleCard role={r} close={() => modal(null)} back={fromList ? showRoles : undefined} />);
  }
  // Nudge anyone on the crew: the Captain, spotters and whoever is on the line can all do it.
  const nudge = () => {
    if (!isCrew && !canSpot) return toast('Join the crew (J) to nudge your crewmates');
    const others = [...new Set([...live.map((s) => s.builder_id), ...crew.map((c) => c.user_id)])].filter((u) => u !== me?.id);
    if (!others.length) return toast('No one else on this crew yet. Invite someone, then nudge away.');
    const status = (u: string) => (live.some((s) => s.builder_id === u) ? 'on the line' : here.some((h) => h.user_id === u) ? 'aboard' : 'ashore');
    modal(<NudgeForm buildId={id} crew={others.map((u) => ({ id: u, status: status(u) }))} />);
  };
  const flagPrompt = (p: Prompt) => {
    const f = openFlags.find((x) => x.prompt_id === p.id);
    if (f) { sb().from('flags').update({ resolved: true }).eq('id', f.id).then(() => {}); return; }
    modal(<FlagForm buildId={id} target={{ prompt_id: p.id }} what="this reply" />);
  };
  const flagQuote = (promptId: string, quote: string) => modal(<FlagForm buildId={id} target={{ prompt_id: promptId }} what="this passage" quote={quote} />);
  const flagFile = (a: Artifact) => {
    const f = openFlags.find((x) => x.artifact_id === a.id);
    if (f) { sb().from('flags').update({ resolved: true }).eq('id', f.id).then(() => {}); return; }
    modal(<FlagForm buildId={id} target={{ artifact_id: a.id }} what={a.path} />);
  };
  // The Harbor this Voyage sails from, for the invite card.
  const [harbor, setHarbor] = useState<{ slug: string; name: string } | null>(null);
  useEffect(() => {
    if (!build?.swarm_id) return setHarbor(null);
    sb().from('swarms').select('slug, name').eq('id', build.swarm_id).maybeSingle().then(({ data }) => setHarbor(data ?? null));
  }, [build?.swarm_id]);
  // The typing lanes never leave the window: when the bottom of the screen is below the fold, the lanes dock to
  // the bottom of the window (lined up with the screen) until you scroll it into view.
  const lanesRef = useRef<HTMLDivElement>(null);
  const [docked, setDocked] = useState(false);
  const [dock, setDock] = useState({ left: 0, width: 0 });
  useEffect(() => {
    const check = () => {
      const el = screen.current;
      if (!el) return;
      const r = el.getBoundingClientRect(), vh = window.innerHeight;
      const shouldDock = r.bottom > vh - 4 && r.top < vh - 120;   // the screen is on show but its bottom is cut off
      setDocked(shouldDock);
      if (shouldDock) setDock({ left: r.left, width: r.width });
    };
    check();
    window.addEventListener('scroll', check, { passive: true });
    window.addEventListener('resize', check);
    const t = setInterval(check, 1000);
    return () => { window.removeEventListener('scroll', check); window.removeEventListener('resize', check); clearInterval(t); };
  }, [build?.id, tab]);
  // The screen fills the rest of the window, so the feed scrolls inside it and the typing lane never leaves view.
  const screen = useRef<HTMLDivElement>(null);
  useEffect(() => {
    const fit = () => {
      const el = screen.current;
      if (!el) return;
      const top = el.getBoundingClientRect().top + window.scrollY;
      // Big: nearly the whole window. Scroll down and the header slides away; the typing lane docks to the
      // bottom of the window whenever the screen's own bottom is out of view, so it's always in sight.
      void top;
      el.style.setProperty('--screen-h', `${Math.max(520, window.innerHeight - 28)}px`);
    };
    fit();
    const ro = new ResizeObserver(fit);
    const head = screen.current?.parentElement;
    if (head) ro.observe(head);
    window.addEventListener('resize', fit);
    return () => { ro.disconnect(); window.removeEventListener('resize', fit); };
  }, [build?.id]);
  const invite = (why?: string) => build && modal(<InviteCard title={build.title} url={`${window.location.origin}/v/${id}`} isPrivate={build.visibility === 'private'}
    harbor={harbor} close={() => modal(null)} why={why} />);
  const copyLink = async () => { try { await navigator.clipboard.writeText(window.location.href); toast('Link copied'); } catch { toast('Copy the address bar'); } };
  useKeys(
    { f: () => setTab('feed'), a: () => setTab('arts'), w: () => setTab('note'), g: goLive, e: () => myLive && stopStreaming(myLive.id), j: () => tab !== 'arts' && join(), x: fork, h: passHelm, r: () => router.push(`/v/${id}/replay`), o: toggleSpotter, y: nudge, l: showRoles, '+': () => invite(), '=': () => invite() },
    [build, myLive, isCrew, crew, prompts, artifacts, sessions, isSpotter, canSpot, live, here, tab],
  );

  // Latest version of each file across every chapter.
  const [artFocus, setArtFocus] = useState<{ id: string; at: number } | null>(null);
  const openArt = (a: Artifact) => { setArtFocus({ id: a.id, at: Date.now() }); setTab('arts'); };
  // Sea trial: play the file as a game, right here.
  const play = (a: Artifact) => modal(
    <PlayModal title={a.path.split('/').pop() || a.path} content={a.content} artifactId={a.id} sessionId={a.session_id} builderId={bySession.get(a.session_id)?.builder_id ?? null} />,
  );
  // Prompts that came from someone's suggestion or sea trial, and whose.
  const usedCount = chat.filter((m) => m.used).length;
  useEffect(() => {
    if (!sessions.length) return;
    sb().from('assists').select('prompt_id, viewer_id, chat_messages(source)').in('session_id', sessions.map((x) => x.id)).not('prompt_id', 'is', null)
      .then(({ data }) => {
        const m = new Map<string, { by: string; playtest: boolean }>();
        for (const r of (data ?? []) as unknown as { prompt_id: string; viewer_id: string; chat_messages: { source: string | null } | null }[]) {
          m.set(r.prompt_id, { by: r.viewer_id, playtest: r.chat_messages?.source === 'playtest' });
        }
        setCredited(m);
      });
  }, [sessions.length, usedCount, prompts.length]); // eslint-disable-line react-hooks/exhaustive-deps
  const files = useMemo(() => {
    const seen = new Map<string, Artifact>();
    for (const a of artifacts) if (!seen.has(a.path)) seen.set(a.path, a);
    return withoutDupes([...seen.values()]);
  }, [artifacts]);
  // Each artifact shows up in the feed under the prompt that last made or changed it.
  const artsByPrompt = useMemo(() => {
    const m = new Map<string, Artifact[]>();
    for (const a of files) if (a.last_prompt_n) {
      const k = `${a.session_id}:${a.last_prompt_n}`;
      m.set(k, [...(m.get(k) ?? []), a]);
    }
    return m;
  }, [files]);

  if (!configured) return <NotConfigured />;
  if (!loaded) return <div className="wrap"><section className="stage"><div className="empty"><p>Opening the room…</p></div></section></div>;
  if (!build) return <div className="wrap"><section className="stage"><div className="empty"><h2>This Voyage isn&apos;t in view</h2><p>It may be private to a crew you&apos;re not part of.</p></div></section></div>;

  const hereIds = new Set(here.map((h) => h.user_id));
  const liveIds = new Set(live.map((s) => s.builder_id));
  const roster = [...new Set([...crew.map((c) => c.user_id), ...here.map((h) => h.user_id)])];
  const watching = here.filter((h) => !crew.some((c) => c.user_id === h.user_id)).length;
  const myTone = me ? tones(me.id) : 0;

  return (
    <div className={`wrap room ${isSpotter ? 'spotting' : ''}`}>
      {launches.length > 0 && (
        <div className="launch-stack" role="status" aria-live="polite">
          {launches.map((l, i) => (
            <div key={l.id} className="launch-note">
              {/* eslint-disable-next-line @next/next/no-img-element */}
              <img src={`/art/fleet/${shipFor(l.kind === 'link' ? null : l.lines).file}.svg`} alt="" width={84} height={50} />
              <span className="launch-txt">
                <span className="lbl">⚓ {l.builder_id === me?.id ? 'You' : people(l.builder_id).name} launched one</span>
                <b>{l.title}</b>
                <span className="launch-acts">
                  <Link className="btn sm pri" href={`/a/${l.id}`} data-key={i === 0 ? 'Enter' : undefined}>Go see it {i === 0 && <kbd>⏎</kbd>}</Link>
                  <button className="btn sm" onClick={() => setLaunches((x) => x.filter((y) => y.id !== l.id))} data-key={i === 0 ? 'Escape' : undefined}>Dismiss {i === 0 && <kbd>Esc</kbd>}</button>
                </span>
              </span>
            </div>
          ))}
        </div>
      )}
      <section className="stage">
        <Mission build={build} todos={todos} captain={people(build.created_by)} canEdit={isCrew} />
        <div className="room-head">
          {atHelm && <Link href={people(atHelm.builder_id).handle ? `/u/${people(atHelm.builder_id).handle}` : '#'} className="room-tug" title={`${people(atHelm.builder_id).name}’s tug, on the line`}><TugSprite tug={tugs(atHelm.builder_id)} width={120} bob /></Link>}
          <div style={{ flex: 1, minWidth: 240 }}>
            <span className="kicker">
              {atHelm ? <><span className="live" /> {atHelm.builder_id === me?.id ? 'Your tug is attached' : `${people(atHelm.builder_id).name} on the line`}</> : `Voyage · last out ${ago(build.updated_at)}`}
              <span className="pill">{build.visibility === 'private' ? 'Private' : 'Public'}</span>
              {forks.count > 0 && <span className="pill" title="Sister ships forked from this Voyage">⑂ {forks.count} fork{forks.count === 1 ? '' : 's'}</span>}
              {build.status === 'done' && <span className="pill">Done</span>}
            </span>
            <h1>{build.title}</h1>
            {rate && rate.prompts > 0 && (
              <div className="rates">
                <Rate value={rate.avg} label="this Voyage" />
                {atHelm && <Rate value={rate.now} label="last hour" live />}
              </div>
            )}
            {forks.from && <p className="forked-from">⑂ Forked from <Link href={`/v/${forks.from.id}`}>{forks.from.title}</Link></p>}
            {build.description && <p className="mute" style={{ margin: 0 }}>{build.description}</p>}
          </div>
          <div className="room-actions">
            {myLive ? (
              <>
                <button className="btn pri" onClick={() => stopStreaming(myLive.id)} title="Stop sharing what you do in Claude">
                  <span className="live" /> Cast off <kbd>E</kbd></button>
                <button className="btn" onClick={passHelm} title="Hand control to a crewmate">➰ Pass the towline <kbd>H</kbd></button>
                <MusicSwitch userId={myLive.builder_id} playing={myLive.now_playing ? `${myLive.now_playing.name} · ${myLive.now_playing.artist}` : null} />
              </>
            ) : atHelm || (heldFor && heldFor !== me?.id) ? null
              : isCrew ? <button className="btn pri" onClick={goLive} title="Stream your Claude into this Voyage">🪝 Attach your tug <kbd>G</kbd></button>
              : null}
            {!isCrew && <button className={`btn ${atHelm ? '' : 'pri'}`} onClick={join}>Join the crew <kbd>J</kbd></button>}
            <button className={`btn ${isSpotter ? 'on' : ''}`} onClick={toggleSpotter} aria-pressed={isSpotter}>{isSpotter ? '🔭 Spotting' : '🔭 Spotter seat'} <kbd>O</kbd></button>
            {(canSpot || isCrew) && <button className="btn" onClick={nudge}>⚑ Nudge <kbd>Y</kbd></button>}
            <button className="btn pri-soft" onClick={() => invite()} title="Bring a teammate aboard">＋ Invite <kbd>+</kbd></button>
            <button className="btn" onClick={showRoles} title="Who does what aboard">🪢 Roles <kbd>L</kbd></button>
            <button className="btn" onClick={fork} title="Build your own version: a sister ship in your Fleet">⑂ Fork it <kbd>X</kbd></button>
            <Link className="btn" href={`/v/${id}/replay`}>Replay <kbd>R</kbd></Link>
            <Link className="btn" href={`/map/${id}`} title="The shareable chart of this Voyage" data-key="v">🗺 Voyage Map <kbd>V</kbd></Link>
            <button className="btn" onClick={copyLink} data-key="c">Copy link <kbd>C</kbd></button>
            {build.created_by === me?.id && <button className="btn ghost danger-ghost" onClick={() => delVoyage({ id: build.id, title: build.title }, () => router.push('/build'))} title="Delete this Voyage for good">🗑 Delete</button>}
          </div>
        </div>

        {offer && me && offer.to_user === me.id && (
          <div className="helm-offer" role="status">
            <span>⚓ <b>{people(offer.from_user).name}</b> is passing you the helm.</span>
            <span style={{ display: 'flex', gap: 8 }}>
              <button className="btn pri" onClick={takeHelm} data-key="t">Attach your tug <kbd>T</kbd></button>
              <button className="btn" onClick={dropOffer} data-key="n">Not now <kbd>N</kbd></button>
            </span>
          </div>
        )}
        {offer && me && offer.from_user === me.id && (
          <div className="helm-offer mine" role="status">
            <span>You offered the towline to <b>{people(offer.to_user).name}</b>. When they attach, your stream stops and theirs starts.</span>
            <button className="btn" onClick={dropOffer} data-key="z">Take it back <kbd>Z</kbd></button>
          </div>
        )}
        {heldFor && !atHelm && (
          <p className="note" style={{ margin: 0 }}>{heldFor === me?.id ? 'The towline is held for you. Attach your tug (G) to start streaming.' : `${people(heldFor).name} is attaching their tug.`}</p>
        )}

        {asks.length > 0 && (
          <div className="ask-strip" role="region" aria-label="Launches waiting for sign-off">
            {asks.map((r, i) => {
              const mine = r.builder_id === me?.id, signed = !!me && r.signed.includes(me.id);
              return (
                <div key={r.id} className="ask-row">
                  <span className="ask-flag" aria-hidden>⚑</span>
                  <span style={{ flex: 1, minWidth: 0 }}><b>{mine ? 'You' : people(r.builder_id).name.split(' ')[0]}</b> {mine ? 'asked' : 'asks'} to launch <b>{r.title}</b> <span className="lbl">· {r.signed.length} of 2 signed off{signed ? ' · you signed ✓' : ''}</span></span>
                  <Link className={`btn sm ${mine || signed ? '' : 'pri'}`} href={`/launch/${r.id}`} data-key={i === 0 ? 'p' : undefined}>{mine ? 'See it' : signed ? 'Look again' : 'Inspect & sign off'}{i === 0 && <kbd>P</kbd>}</Link>
                </div>
              );
            })}
          </div>
        )}
        <div className="roster" aria-label="The crew, and who’s aboard">
          {roster.map((uid) => {
            const p = people(uid);
            const isHere = hereIds.has(uid), isLive = liveIds.has(uid);
            return (
              <Link key={uid} href={p.handle ? `/u/${p.handle}` : '#'} className={`rmate t${tones(uid) % 4} ${isHere ? 'here' : ''} ${isLive ? 'live' : ''}`}
                title={`${p.name}${captain === uid ? ' · Captain' : ''}${isLive ? ' · on the line' : isHere ? ' · aboard' : ' · ashore'}`}>
                <Avatar p={p} size={40} />
                {isLive && <span className="rmate-tag">ON DECK</span>}
                {captain === uid && <span className="rmate-cap" title="Captain" aria-label="Captain">⚓</span>}
                {captain !== uid && crew.find((c) => c.user_id === uid)?.spotter && <span className="rmate-cap" title="Spotter" aria-label="Spotter">🔭</span>}
                <span className="rmate-name">{uid === me?.id ? 'You' : p.name.split(' ')[0]}</span>
              </Link>
            );
          })}
          {watching > 0 && <span className="lbl" title="Passengers: aboard, watching, not on the crew">+ {watching} passenger{watching === 1 ? '' : 's'}</span>}
        </div>

        <div className="screen" ref={screen}>
          {tab === 'feed' && <Cheers topic={id} />}
          <div className="sbar">
            <div className="stabs" role="tablist">
              <button role="tab" aria-selected={tab === 'feed'} onClick={() => setTab('feed')}>Feed - {prompts.length} <kbd>F</kbd></button>
              <button role="tab" aria-selected={tab === 'arts'} onClick={() => setTab('arts')}>Shipyard - {files.length} <kbd>A</kbd></button>
              <button role="tab" aria-selected={tab === 'note'} onClick={() => setTab('note')}>Log {todos.filter((t) => !t.done).length ? `· ${todos.filter((t) => !t.done).length} to do` : ''} <kbd>W</kbd></button>
            </div>
            <span className="lbl">{sessions.length} {sessions.length === 1 ? 'leg' : 'legs'} · {crew.length} crew</span>
          </div>
          {live.some((s) => prompts.some((p) => p.session_id === s.id && p.status === 'working')) && <div className="run" />}

          {tab === 'feed' && isSpotter && (
            <div className="spot-strip" role="region" aria-label="Spotter's deck">
              <span><b>🔭 You’re spotting.</b> Highlight any words in a reply to flag them or pin them to the crew chat. Nudge whoever’s on the line with <kbd>Y</kbd>.</span>
              {openFlags.length ? (
                <span className="spot-flags">
                  {openFlags.slice(0, 5).map((f, i) => (
                    <button key={f.id} className="chip" data-key={String(i + 5)} onClick={() => {
                      const el = f.prompt_id ? log.current?.querySelector(`[data-prompt="${f.prompt_id}"]`) : null;
                      if (el) el.scrollIntoView({ behavior: 'smooth', block: 'start' }); else if (f.artifact_id) setTab('arts');
                    }}>⚑ {f.quote ? `“${f.quote.slice(0, 32)}${f.quote.length > 32 ? '…' : ''}”` : f.note ? f.note.slice(0, 36) : 'Flagged reply'} <kbd>{i + 5}</kbd></button>
                  ))}
                </span>
              ) : <span className="lbl">No open flags</span>}
            </div>
          )}
          {tab === 'feed' && canSpot && <SpotterTools buildId={id} box={log} flag={flagQuote} />}
          {tab === 'feed' && (
            <div className="log" ref={log}>
              <WhileAway entries={mate} lastAboard={lastAboard} onOpen={() => setTab('note')} />
              <SeaTrialsLive sessionIds={sessions.map((x) => x.id)} files={files} onPlay={(aid) => { const a = files.find((f) => f.id === aid); if (a) play(a); }} />
              {prompts.length === 0 && (
                <div className="empty" style={{ minHeight: 200 }}>
                  <h2>Nothing yet</h2>
                  <p>{isCrew ? 'Attach your tug (G) and prompt Claude as usual. The crew watches here, suggests prompts in chat, and attaches their tug when you pass the towline.' : 'When the crew starts prompting, it shows up here.'}</p>
                </div>
              )}
              {prompts.map((p, k) => {
                const s = bySession.get(p.session_id);
                if (k === 0) { lastOf.clear(); prompts.forEach((x) => lastOf.set(x.session_id, x.id)); }
                const prev = prompts[k - 1];
                const who = people(s?.builder_id);
                const newChapter = !prev || prev.session_id !== p.session_id;
                const fresh = !prev || bySession.get(prev.session_id)?.builder_id !== s?.builder_id || newChapter;
                return (
                  <Fragment key={p.id}>
                    {newChapter && k === prompts.findIndex((x) => x.session_id === p.session_id) && s && (
                      <div className="chapter"><span className="lbl">{who.name} set out · {s.title} · {ago(s.started_at)}</span></div>
                    )}
                    <Entry p={p} tone={tones(s?.builder_id ?? '')} watch={!!s?.live && lastOf.get(p.session_id) === p.id}
                      arts={artsByPrompt.get(`${p.session_id}:${p.n}`)} onOpenArt={openArt} onPlayArt={play}
                      credit={(() => { const c = credited.get(p.id); return c ? { name: people(c.by).name.split(' ')[0], playtest: c.playtest } : null; })()}
                      flag={(() => { const f = openFlags.find((x) => x.prompt_id === p.id); return f ? { note: f.note, by: people(f.created_by).name, quote: f.quote } : null; })()}
                      onFlag={canSpot ? () => flagPrompt(p) : undefined}
                      by={fresh ? <><Avatar p={who} size={20} /> <b>{s?.builder_id === me?.id ? 'You' : who.name}</b></> : undefined} />
                  </Fragment>
                );
              })}
              {/* prompts on their way to Claude, from anyone on deck */}
              {live.map((s) => (
                <Incoming key={'in' + s.id} sessionId={s.id} lastN={Math.max(0, ...prompts.filter((p) => p.session_id === s.id).map((p) => p.n))}
                  tone={tones(s.builder_id)} by={<><Avatar p={people(s.builder_id)} size={20} /> <b>{s.builder_id === me?.id ? 'You' : people(s.builder_id).name}</b></>} />
              ))}
            </div>
          )}
          {tab === 'arts' && (
            <Artifacts
              items={files}
              isFresh={isFresh}
              focus={artFocus}
              sub={(a) => people(bySession.get(a.session_id)?.builder_id).name}
              onPublish={isCrew ? (a) => modal(<PublishForm file={a} sessionId={a.session_id} defaultPrivate={build.visibility === 'private'} onLaunched={launched} crewSize={crew.length} onInvite={() => invite('Launches get starred by the crew who watched them being built. Bring two teammates aboard and your launches land with an audience.')} />) : undefined}
              onPublishLink={isCrew ? () => modal(<PublishForm sessionId={myLive?.id ?? null} defaultPrivate={build.visibility === 'private'} onLaunched={launched} crewSize={crew.length} onInvite={() => invite('Launches get starred by the crew who watched them being built. Bring two teammates aboard and your launches land with an audience.')} />) : undefined}
              empty="Files Claude writes on any leg of this Voyage show up here."
              onFlag={canSpot ? flagFile : undefined}
              flagged={(a) => { const f = openFlags.find((x) => x.artifact_id === a.id); return f ? (f.note || 'look here') : null; }}
              onPlay={play}
            />
          )}
          {tab === 'note' && (
            <div className="note-pane">
              <MatePanel build={build} entries={mate} lastAboard={lastAboard} />
              <h3 className="log-h">Work board</h3>
              <Todos buildId={id} todos={todos} crew={crew} canEdit={isCrew} />
              <h3 className="log-h">The crew’s own note</h3>
              <Note build={build} canEdit={isCrew} />
              <div><button className="btn sm" onClick={() => catchUp('pack')} data-key="d">Get the catch-up pack <kbd>D</kbd></button> <span className="lbl">to work on it in your own Claude</span></div>
              {build.created_by === me?.id && (
                <div className="danger-zone">
                  <span className="lbl">Done with this Voyage for good?</span>
                  <button className="btn sm danger" onClick={() => delVoyage({ id: build.id, title: build.title }, () => router.push('/build'))}>Delete this Voyage</button>
                </div>
              )}
            </div>
          )}

          {tab === 'feed' && live.length > 0 && (
            <div className={`lanes ${docked ? 'docked' : ''}`} ref={lanesRef} style={docked ? { left: dock.left, width: dock.width } : undefined}>
              {live.map((s) => <Lane key={s.id} s={s} who={people(s.builder_id)} tone={tones(s.builder_id)} mine={s.builder_id === me?.id} prompts={prompts} tug={tugs(s.builder_id)} />)}
            </div>
          )}
        </div>
        {myLive && <p className="note" style={{ margin: 0 }}>You&apos;re on deck in <span className={`toneword t${myTone % 4}`}>this color</span>. Cast off here (<kbd>E</kbd>) or from the tug menu.</p>}
      </section>
      <ChatRail target={{ build_id: id }} chat={chat} canUse={!!myLive} canSuggest canPin={canSpot} title="Crew chat" />
    </div>
  );
}

function Note({ build, canEdit }: { build: Build; canEdit: boolean }) {
  const { toast } = useUI();
  const [text, setText] = useState(build.note ?? '');
  const [dirty, setDirty] = useState(false);
  useEffect(() => { if (!dirty) setText(build.note ?? ''); }, [build.note, dirty]);
  const save = async () => {
    const { error } = await sb().from('builds').update({ note: text.trim() || null, updated_at: new Date().toISOString() }).eq('id', build.id);
    if (error) return toast('Could not save');
    setDirty(false);
    toast('Saved. Whoever picks this up gets it.');
  };
  return (
    <div className="note-inner">
      <p className="lbl" style={{ margin: 0 }}>What works, what’s next, what to watch out for. Handed to whoever picks it up.</p>
      {canEdit ? (
        <>
          <textarea className="field" rows={12} maxLength={4000} value={text} placeholder={'Works: the timer and the Slack post.\nNext: let people snooze it.\nCareful: the cron runs in UTC.'}
            onChange={(e) => { setText(e.target.value); setDirty(true); }}
            onKeyDown={(e) => { if (e.key === 'Enter' && (e.metaKey || e.ctrlKey)) save(); }} />
          <div style={{ display: 'flex', gap: 8, alignItems: 'center' }}>
            <button className="btn pri" disabled={!dirty} onClick={save}>Save <kbd>⌘ Enter</kbd></button>
            {build.updated_at && <span className="lbl">updated {ago(build.updated_at)}</span>}
          </div>
        </>
      ) : <div className="rich">{build.note ? <Inline text={build.note} /> : <span className="mute">The crew hasn’t written anything yet.</span>}</div>}
    </div>
  );
}


const QUICK = ['Check the tests', 'Commit this now', 'Look at the chat', 'That reply looks off', 'Nice! Keep going'];

/** A spotter's nudge: pops up on the builder's screen and in their Mac menu bar. */
function NudgeForm({ buildId, crew }: { buildId: string; crew: { id: string; status: string }[] }) {
  const me = useMe();
  const { modal, toast } = useUI();
  const people = usePeople(crew.map((c) => c.id));
  // Whoever is on the line is picked first; press a number to pick someone else, 0 for everyone on deck.
  const [to, setTo] = useState<string>(crew.find((c) => c.status === 'on the line')?.id ?? crew[0]?.id ?? '');
  const [text, setText] = useState('');
  const box = useRef<HTMLInputElement>(null);
  const pick = (u: string) => { setTo(u); setTimeout(() => box.current?.focus(), 0); };
  const send = async (t = text) => {
    if (!me || !t.trim()) return;
    if (guestBlocked('nudge the crew')) return;
    const { error } = await sb().from('nudges').insert({ build_id: buildId, from_user: me.id, to_user: to || null, text: t.trim().slice(0, 140) });
    if (error) return toast(/policy|row-level|permission/i.test(error.message) ? 'Run the latest Tugboat SQL in Supabase so the whole crew can nudge' : 'Could not send the nudge');
    sound.tick();
    modal(null);
    toast(`Nudged ${to ? people(to).name : 'everyone on deck'}`);
  };
  return (
    <form className="form" onSubmit={(e) => { e.preventDefault(); send(); }}>
      <h3 style={{ margin: 0 }}>⚑ Nudge</h3>
      <p className="note" style={{ margin: 0 }}>A short flag that pops up on their screen, and in their Mac menu bar if they have the helper.</p>
      <div className="nudge-crew" role="radiogroup" aria-label="Who to nudge">
        {crew.map((c, i) => {
          const p = people(c.id);
          return (
            <button type="button" key={c.id} role="radio" aria-checked={to === c.id} className={`nudge-face ${to === c.id ? 'on' : ''}`} onClick={() => pick(c.id)} data-key={i < 9 ? String(i + 1) : undefined} autoFocus={to === c.id}>
              <Avatar p={p} size={52} />
              <span className="nudge-name">{p.name.split(' ')[0]}</span>
              <span className="lbl">{c.status}</span>
              {i < 9 && <kbd>{i + 1}</kbd>}
            </button>
          );
        })}
        <button type="button" role="radio" aria-checked={!to} className={`nudge-face all ${!to ? 'on' : ''}`} onClick={() => pick('')} data-key="0">
          <span className="nudge-all">⚓</span><span className="nudge-name">Everyone</span><span className="lbl">on deck</span><kbd>0</kbd>
        </button>
      </div>
      <div className="chips">{QUICK.map((q) => <button type="button" key={q} className="chip" onClick={() => send(q)}>{q}</button>)}</div>
      <label>Or say it your way<input ref={box} className="field" maxLength={140} value={text} onChange={(e) => setText(e.target.value)} placeholder="The cron runs in UTC, not Central" /></label>
      <div><button className="btn pri" disabled={!text.trim()}>Send nudge to {to ? people(to).name.split(' ')[0] : 'everyone'} <kbd>Enter</kbd></button></div>
    </form>
  );
}

/** Flag a reply or a file so the crew looks at it. */
function FlagForm({ buildId, target, what, quote }: { buildId: string; target: { prompt_id: string } | { artifact_id: string }; what: string; quote?: string }) {
  const me = useMe();
  const { modal, toast } = useUI();
  const [note, setNote] = useState('');
  const save = async () => {
    if (!me) return;
    if (guestBlocked('flag things')) return;
    const { error } = await sb().from('flags').insert({ build_id: buildId, ...target, note: note.trim() || null, created_by: me.id, ...(quote ? { quote: quote.slice(0, 500) } : {}) });
    if (error) return toast(/quote/.test(error.message) ? 'Run the latest Tugboat migration in Supabase to flag highlighted text' : /policy|permission|row-level/i.test(error.message) ? 'Only the Captain or a spotter can flag' : `Couldn’t flag it: ${error.message}`);
    poke(); modal(null); toast('Flagged for the crew');
  };
  return (
    <form className="form" onSubmit={(e) => { e.preventDefault(); save(); }}>
      <h3 style={{ margin: 0 }}>⚑ Flag {what}</h3>
      {quote && <blockquote className="flagquote">“{quote.length > 280 ? quote.slice(0, 280) + '…' : quote}”</blockquote>}
      <label>What should the crew look at? <span className="note">optional</span>
        <input className="field" autoFocus maxLength={300} value={note} onChange={(e) => setNote(e.target.value)} placeholder="This deletes the old rows without a backup" />
      </label>
      <div><button className="btn pri">Flag it <kbd>Enter</kbd></button></div>
    </form>
  );
}

export type { Crew };
