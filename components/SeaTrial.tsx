'use client';
/**
 * Sea trials: play a game while it's being built, tell the captain what you found, get credited.
 *
 * A game talks to Tugboat through a few calls Tugboat adds to the page when you press Play:
 *   Tugboat.score(points)                 the score so far (Tugboat.score(secs, { lowerIsBetter: true }) for times)
 *   Tugboat.died('level 2: hit a spike')  the player died, and where or why
 *   Tugboat.event('level', 'reached 3')   anything else worth knowing
 *   Tugboat.over(finalScore)              game over
 * Crashes and errors are caught on their own, so even a game that calls none of these sends useful notes.
 * (Coming next: Tugboat.room(), a shared live room so friends can play the same match.)
 */
import Link from 'next/link';
import { useCallback, useEffect, useMemo, useRef, useState } from 'react';
import { sb } from '@/lib/supabase';
import { sound } from './sound';
import { poke } from './data';
import { Avatar, ago, useMe, usePeople, useTick, useUI } from './ui';

type Ev = { kind: string; note: string; at: number };
type Run = { score: number | null; lower: boolean; deaths: number; errors: number; events: Ev[]; over: boolean };
type Row = { user_id: string; best: number | null; seconds: number; runs: number; lower_is_better: boolean; last_played: string };

/** The prompt that makes a game report to Tugboat. */
export const READY_PROMPT =
  'Make this game Tugboat-ready, without changing how it plays: whenever the score changes call window.Tugboat?.score(points) ' +
  '(for a time where lower wins, call window.Tugboat?.score(seconds, { lowerIsBetter: true })); when the player dies call ' +
  "window.Tugboat?.died('where and why, e.g. level 2: fell off the moving platform'); when the game ends call window.Tugboat?.over(finalScore).";

export const isTugboatReady = (html: string) => /Tugboat\s*\?*\.\s*(score|died|over|event)\s*\(/.test(html);
export const isGame = (path: string | null | undefined) => !!path && /\.html?$/i.test(path);

const SDK = `<script>/* Tugboat sea trials */(function(){
var post=function(m){try{m.tugboat=1;parent.postMessage(m,'*')}catch(e){}};
var s=function(v,n){return v==null?'':String(v).slice(0,n)};
window.Tugboat={
 score:function(n,o){var x=Number(n);if(isFinite(x))post({type:'score',score:x,lower:!!(o&&o.lowerIsBetter)})},
 died:function(note){post({type:'event',kind:'died',note:s(note,200)})},
 event:function(k,note){post({type:'event',kind:s(k,40)||'event',note:s(note,200)})},
 over:function(score){if(score!=null)window.Tugboat.score(score);post({type:'over'})}
};
window.addEventListener('error',function(e){post({type:'error',note:s(e.message||'Error',160)+(e.lineno?' (line '+e.lineno+')':'')})});
window.addEventListener('unhandledrejection',function(e){post({type:'error',note:'Unhandled: '+s(e.reason&&e.reason.message||e.reason,160)})});
})();</script>`;

/** The game's page with Tugboat's calls added first, so its own scripts (and their crashes) are covered. */
export function withSdk(html: string) {
  const m = html.match(/<head[^>]*>/i);
  if (m && m.index !== undefined) return html.slice(0, m.index + m[0].length) + SDK + html.slice(m.index + m[0].length);
  const d = html.match(/<!doctype[^>]*>/i);
  if (d && d.index !== undefined) return html.slice(0, d.index + d[0].length) + SDK + html.slice(d.index + d[0].length);
  return SDK + html;
}

const fmt = (n: number | null, lower: boolean) => (n == null ? '—' : lower ? `${Math.round(n * 10) / 10}s` : Math.round(n).toLocaleString());
const mmss = (s: number) => `${Math.floor(s / 60)}:${String(s % 60).padStart(2, '0')}`;

/** What happened in a run, as a prompt the captain can use as-is. */
function draftNote(run: Run, secs: number) {
  const bits: string[] = [];
  const errs = run.events.filter((e) => e.kind === 'error');
  if (errs.length) bits.push(`The game hit ${errs.length === 1 ? 'an error' : `${errs.length} errors`}: ${[...new Set(errs.map((e) => e.note))].slice(0, 2).join('; ')}. Please fix ${errs.length === 1 ? 'it' : 'them'}.`);
  const deaths = run.events.filter((e) => e.kind === 'died');
  if (deaths.length) {
    const where = new Map<string, number>();
    deaths.forEach((d) => d.note && where.set(d.note, (where.get(d.note) ?? 0) + 1));
    const top = [...where.entries()].sort((a, b) => b[1] - a[1])[0];
    bits.push(`I died ${deaths.length} time${deaths.length === 1 ? '' : 's'} in ${mmss(secs)}${top ? `, mostly at "${top[0]}"${top[1] > 1 ? ` (${top[1]}×)` : ''}` : ''}.`);
  }
  return bits.join(' ');
}

/** Play a game. Your run is saved as you go; the leaderboard and your notes to the captain sit beside it. */
export function PlayModal({ title, content, artifactId, publishedId, sessionId, builderId }: {
  title: string; content: string; artifactId?: string; publishedId?: string; sessionId?: string | null; builderId?: string | null;
}) {
  const me = useMe();
  const { toast, modal } = useUI();
  const frame = useRef<HTMLIFrameElement>(null);
  const [run, setRun] = useState<Run>({ score: null, lower: false, deaths: 0, errors: 0, events: [], over: false });
  const runRef = useRef(run); runRef.current = run;
  const [secs, setSecs] = useState(0);
  const secsRef = useRef(0);
  const playId = useRef<string | null>(null);
  const [round, setRound] = useState(0);
  const [note, setNote] = useState('');
  const [sent, setSent] = useState(0);
  const [board, setBoard] = useState(0);
  const src = useMemo(() => withSdk(content), [content]);
  const ready = isTugboatReady(content);
  const mine = !!me && me.id === builderId;
  const [target, setTarget] = useState<{ build_id: string } | { session_id: string } | null>(null);

  // where notes go: the Voyage's crew chat, or the session's chat
  useEffect(() => {
    if (!sessionId) return;
    sb().from('sessions').select('build_id').eq('id', sessionId).maybeSingle().then(({ data }) =>
      setTarget(data?.build_id ? { build_id: data.build_id } : { session_id: sessionId }));
  }, [sessionId]);

  // a run starts when you press Play (and again on Play again)
  useEffect(() => {
    if (!me) return;
    let gone = false;
    playId.current = null;
    sb().from('plays').insert({ user_id: me.id, artifact_id: artifactId ?? null, published_id: publishedId ?? null }).select('id').single()
      .then(({ data }) => { if (!gone && data) playId.current = data.id; });
    return () => { gone = true; };
  }, [me, artifactId, publishedId, round]);

  const save = useCallback(async (playing: boolean) => {
    const id = playId.current; if (!id) return;
    const r = runRef.current;
    await sb().from('plays').update({
      score: r.score, lower_is_better: r.lower, seconds: secsRef.current, deaths: r.deaths, errors: r.errors,
      events: r.events.slice(-60).map((e) => ({ kind: e.kind, note: e.note, at: e.at })), playing,
    }).eq('id', id);
  }, []);

  // the clock runs while you're looking at the game; the run is saved every few seconds and when you close
  useEffect(() => {
    const t = setInterval(() => { if (document.visibilityState === 'visible' && !runRef.current.over) { secsRef.current += 1; setSecs(secsRef.current); } }, 1000);
    const s = setInterval(() => { if (!runRef.current.over) save(true); }, 5000);
    return () => { clearInterval(t); clearInterval(s); save(false); };
  }, [save]);

  // messages from the game
  useEffect(() => {
    const on = (e: MessageEvent) => {
      if (e.source !== frame.current?.contentWindow) return;
      const d = e.data as { tugboat?: number; type?: string; score?: number; lower?: boolean; kind?: string; note?: string };
      if (!d || d.tugboat !== 1) return;
      const at = secsRef.current;
      setRun((r) => {
        if (d.type === 'score' && typeof d.score === 'number') {
          const lower = !!d.lower;
          const best = r.score == null ? d.score : lower ? Math.min(r.score, d.score) : Math.max(r.score, d.score);
          return { ...r, score: best, lower };
        }
        if (d.type === 'event') return { ...r, deaths: r.deaths + (d.kind === 'died' ? 1 : 0), events: [...r.events, { kind: String(d.kind), note: String(d.note ?? ''), at }].slice(-60) };
        if (d.type === 'error') {
          if (r.events.some((x) => x.kind === 'error' && x.note === d.note)) return { ...r, errors: r.errors + 1 };
          return { ...r, errors: r.errors + 1, events: [...r.events, { kind: 'error', note: String(d.note ?? 'Error'), at }].slice(-60) };
        }
        if (d.type === 'over') return { ...r, over: true };
        return r;
      });
    };
    window.addEventListener('message', on);
    return () => window.removeEventListener('message', on);
  }, []);
  useEffect(() => { if (run.over) { save(false); setBoard((b) => b + 1); } }, [run.over, save]);

  const again = () => {
    save(false); // reads this run before it's cleared
    setBoard((b) => b + 1);
    secsRef.current = 0; setSecs(0);
    runRef.current = { score: null, lower: false, deaths: 0, errors: 0, events: [], over: false };
    setRun(runRef.current);
    setRound((n) => n + 1); // a fresh run, and a fresh copy of the game
  };

  const auto = draftNote(run, secs);
  const send = async () => {
    if (!me || !target) return;
    const own = note.trim();
    if (!own && !auto) return toast('Say what you found first');
    const first = (me.name || 'A crewmate').split(' ')[0];
    const body = `Sea-trial note from ${first} on ${title}${run.score != null ? ` (score ${fmt(run.score, run.lower)})` : ''}: ${[own, auto].filter(Boolean).join(' ')}`.slice(0, 500);
    const { error } = await sb().from('chat_messages').insert({ ...target, user_id: me.id, body, is_suggestion: true, source: 'playtest', artifact_id: artifactId ?? null, play_id: playId.current });
    if (error) return toast(`Couldn’t send: ${error.message}`);
    poke(); sound.cheer('bell');
    setNote(''); setSent((n) => n + 1);
    toast(mine ? 'Added to the crew chat as a suggestion' : 'Sent to the captain. If they use it, you’re in the credits.');
  };

  return (
    <div className="seatrial">
      <div className="st-game">
        <div className="st-bar">
          <span className="st-title"><span className="st-dot" aria-hidden /> Sea trial · <b>{title}</b></span>
          <span className="st-stats">
            <span title="Your best this run">★ {fmt(run.score, run.lower)}</span>
            <span title="Deaths">☠ {run.deaths}</span>
            {run.errors > 0 && <span className="st-err" title="Errors the game hit">⚠ {run.errors}</span>}
            <span className="mono">{mmss(secs)}</span>
          </span>
          <span style={{ display: 'flex', gap: 6 }}>
            <button className="btn sm" onClick={again}>Play again</button>
            <button className="btn sm ghost" onClick={() => modal(null)}>Close <kbd>Esc</kbd></button>
          </span>
        </div>
        <iframe key={round} ref={frame} className="st-frame" title={`Play ${title}`} sandbox="allow-scripts allow-pointer-lock allow-modals" srcDoc={src} />
        {run.over && <div className="st-over">Game over · {fmt(run.score, run.lower)} <button className="btn sm pri" onClick={again}>Play again</button></div>}
      </div>
      <aside className="st-side">
        <Leaderboard artifactId={artifactId} publishedId={publishedId} refresh={board} />
        {!ready && (
          <div className="st-hint">
            {mine ? (
              <>
                <b>Scores aren’t hooked up yet.</b> Times and crashes still count. To get scores and deaths, give Claude this prompt:
                <button className="btn sm" onClick={async () => { try { await navigator.clipboard.writeText(READY_PROMPT); toast('Copied. Paste it into Claude.'); } catch { toast('Couldn’t copy'); } }}>Copy the hook-up prompt</button>
              </>
            ) : <>This game doesn’t report scores yet, so the board ranks time played. Crashes still reach the captain.</>}
          </div>
        )}
        {target && (
          <div className="st-note">
            <span className="lbl">{mine ? 'Note to self' : 'Send to captain'}</span>
            {auto && <p className="st-auto">From your run: {auto}</p>}
            <textarea className="field" rows={3} maxLength={400} value={note} onChange={(e) => setNote(e.target.value)}
              placeholder={'What should change? e.g. "The first jump is too far" or "Add a double jump"'}
              onKeyDown={(e) => { if (e.key === 'Enter' && (e.metaKey || e.ctrlKey)) { e.preventDefault(); send(); } }} />
            <button className="btn pri" onClick={send} disabled={!note.trim() && !auto}>{mine ? 'Add to crew chat' : 'Send to captain'} <kbd>⌘⏎</kbd></button>
            <span className="lbl">{sent ? `${sent} sent. ` : ''}It lands as a ready-to-use prompt; if it’s used, you’re in the game’s credits.</span>
          </div>
        )}
        {run.events.length > 0 && (
          <div className="st-log">
            <span className="lbl">This run</span>
            <ol>{run.events.slice(-8).reverse().map((e, i) => <li key={i} className={`ev-${e.kind}`}><span className="mono">{mmss(e.at)}</span> {e.kind === 'died' ? '☠' : e.kind === 'error' ? '⚠' : '•'} {e.note || e.kind}</li>)}</ol>
          </div>
        )}
      </aside>
    </div>
  );
}

/** Each player's best. Updates when anyone finishes a run. */
export function Leaderboard({ artifactId, publishedId, refresh = 0, compact = false }: { artifactId?: string; publishedId?: string; refresh?: number; compact?: boolean }) {
  const me = useMe();
  const [rows, setRows] = useState<Row[] | null>(null);
  const [tick, setTick] = useState(0);
  const people = usePeople(rows?.map((r) => r.user_id) ?? []);
  useEffect(() => {
    sb().rpc('game_leaderboard', { p_artifact: artifactId ?? null, p_published: publishedId ?? null, p_limit: compact ? 5 : 10 })
      .then(({ data }) => setRows((data as Row[]) ?? []));
  }, [artifactId, publishedId, refresh, tick, compact]);
  useEffect(() => {
    const col = artifactId ? 'artifact_id' : 'published_id';
    const val = artifactId ?? publishedId;
    if (!val) return;
    const ch = sb().channel(`plays:${val}:${Math.random().toString(36).slice(2, 8)}`)
      .on('postgres_changes', { event: '*', schema: 'public', table: 'plays', filter: `${col}=eq.${val}` }, () => setTick((t) => t + 1))
      .subscribe();
    return () => { sb().removeChannel(ch); };
  }, [artifactId, publishedId]);
  if (!rows) return <div className="st-board"><span className="lbl">High scores</span><p className="mute">Loading…</p></div>;
  const scored = rows.some((r) => r.best != null);
  return (
    <div className="st-board">
      <span className="lbl">{scored ? 'High scores' : 'Longest runs'}</span>
      {rows.length === 0 ? <p className="mute" style={{ margin: 0 }}>No runs yet. Be the first on the board.</p> : (
        <ol>
          {rows.map((r, i) => { const p = people(r.user_id); return (
            <li key={r.user_id} className={r.user_id === me?.id ? 'me' : ''}>
              <span className="st-rank">{i === 0 ? '🏆' : i + 1}</span>
              <Avatar p={p} size={20} />
              <span className="st-name">{r.user_id === me?.id ? 'You' : p.name.split(' ')[0]}</span>
              <span className="st-best mono">{scored ? fmt(r.best, r.lower_is_better) : mmss(r.seconds)}</span>
              {!compact && <span className="lbl">{r.runs} run{r.runs === 1 ? '' : 's'}</span>}
            </li>
          ); })}
        </ol>
      )}
    </div>
  );
}

type Live = { id: string; user_id: string; artifact_id: string | null; score: number | null; lower_is_better: boolean; seconds: number; deaths: number; errors: number; events: Ev[]; playing: boolean; updated_at: string };

/**
 * For the captain: who's playing your games right now, and how it's going. Recent runs stay for a while.
 * `files` names the games (and lets you jump into one yourself).
 */
export function SeaTrialsLive({ sessionIds, files, onPlay }: { sessionIds: string[]; files: { id: string; path: string }[]; onPlay?: (artifactId: string) => void }) {
  const [rows, setRows] = useState<Live[]>([]);
  const [tick, setTick] = useState(0);
  useTick(15000);
  const people = usePeople(rows.map((r) => r.user_id));
  const key = sessionIds.join(',');
  useEffect(() => {
    if (!sessionIds.length) return;
    const since = new Date(Date.now() - 6 * 3600_000).toISOString();
    sb().from('plays').select('id, user_id, artifact_id, score, lower_is_better, seconds, deaths, errors, events, playing, updated_at')
      .in('session_id', sessionIds).gte('updated_at', since).order('updated_at', { ascending: false }).limit(12)
      .then(({ data }) => setRows((data as Live[]) ?? []));
  }, [key, tick]); // eslint-disable-line react-hooks/exhaustive-deps
  useEffect(() => {
    if (!sessionIds.length) return;
    const ch = sb().channel(`seatrials:${key.slice(0, 80)}:${Math.random().toString(36).slice(2, 8)}`)
      .on('postgres_changes', { event: '*', schema: 'public', table: 'plays', filter: `session_id=in.(${sessionIds.join(',')})` }, () => setTick((t) => t + 1))
      .subscribe();
    return () => { sb().removeChannel(ch); };
  }, [key]); // eslint-disable-line react-hooks/exhaustive-deps
  if (!rows.length) return null;
  const name = (id: string | null) => files.find((f) => f.id === id)?.path.split('/').pop() ?? 'a game';
  // one card per player and game: their newest run
  const seen = new Set<string>();
  const cards = rows.filter((r) => { const k = `${r.user_id}:${r.artifact_id}`; if (seen.has(k)) return false; seen.add(k); return true; });
  return (
    <div className="st-live" aria-label="Sea trials">
      <span className="lbl">Sea trials</span>
      {cards.slice(0, 6).map((r) => {
        const p = people(r.user_id);
        const fresh = r.playing && Date.now() - new Date(r.updated_at).getTime() < 20_000;
        const last = [...(r.events ?? [])].reverse().find((e) => e.kind === 'died' || e.kind === 'error');
        return (
          <div key={r.id} className={`st-card ${fresh ? 'on' : ''}`}>
            <Avatar p={p} size={22} />
            <span className="st-card-txt">
              <b>{p.name.split(' ')[0]}</b> {fresh ? 'is playing' : 'played'} <span className="mono">{name(r.artifact_id)}</span>
              <span className="lbl">
                {r.score != null ? `★ ${fmt(r.score, r.lower_is_better)} · ` : ''}{mmss(r.seconds)}{r.deaths ? ` · ☠ ${r.deaths}` : ''}{r.errors ? ` · ⚠ ${r.errors}` : ''}{fresh ? '' : ` · ${ago(r.updated_at)}`}
              </span>
              {last && <span className={`st-last ev-${last.kind}`}>{last.kind === 'died' ? '☠' : '⚠'} {last.note}</span>}
            </span>
            {onPlay && r.artifact_id && <button className="btn sm ghost" onClick={() => onPlay(r.artifact_id!)} title="Play it yourself">▶</button>}
          </div>
        );
      })}
    </div>
  );
}

const ROLES: Record<string, { label: string; blurb: string }> = {
  captain: { label: 'Captain', blurb: 'built it' },
  crew: { label: 'Crew', blurb: 'prompts the captain used' },
  tester: { label: 'Sea trials', blurb: 'played it while it was being built' },
  inspector: { label: 'Inspected', blurb: 'signed off the launch' },
};

/** The credits roll: everyone who shaped a launched Vessel. */
export function Credits({ publishedId }: { publishedId: string }) {
  const [rows, setRows] = useState<{ user_id: string; role: string; n: number }[] | null>(null);
  const people = usePeople(rows?.map((r) => r.user_id) ?? []);
  useEffect(() => { sb().rpc('vessel_credits', { p_published: publishedId }).then(({ data }) => setRows(data ?? [])); }, [publishedId]);
  if (!rows || rows.length <= 1) return null;
  return (
    <section className="credits" aria-label="Credits">
      <span className="kicker">Credits</span>
      {Object.entries(ROLES).map(([role, r]) => {
        const who = rows.filter((x) => x.role === role).sort((a, b) => Number(b.n) - Number(a.n));
        if (!who.length) return null;
        return (
          <div key={role} className="cr-row">
            <span className="cr-role">{r.label}<span className="lbl">{r.blurb}</span></span>
            <span className="cr-names">
              {who.map((x) => { const p = people(x.user_id); return (
                <Link key={x.user_id} href={p.handle ? `/u/${p.handle}` : '#'} className="cr-name"><Avatar p={p} size={22} /> {p.name}
                  {role === 'crew' && Number(x.n) > 1 && <span className="lbl"> ×{x.n}</span>}
                  {role === 'tester' && <span className="lbl"> · {x.n} run{Number(x.n) === 1 ? '' : 's'}</span>}
                </Link>
              ); })}
            </span>
          </div>
        );
      })}
    </section>
  );
}
