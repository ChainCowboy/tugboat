'use client';
/**
 * Replays: game film of a session or a whole Build. Each prompt is typed out, Claude works, the answer streams
 * back, and files land when they were written. Long waits are squeezed out so a build plays in minutes.
 */
import Link from 'next/link';
import { useRouter } from 'next/navigation';
import { useEffect, useMemo, useRef, useState } from 'react';
import { sb, configured } from '@/lib/supabase';
import type { Artifact, Build, Prompt, Session } from './data';
import RichText, { Inline } from './RichText';
import { sound } from './sound';
import { ago, Avatar, NotConfigured, pad2, useKeys, usePeople } from './ui';

type Seg = { p: Prompt; start: number; typeEnd: number; workEnd: number; end: number; who: string };
const SPEEDS = [1, 2, 4, 8];

/** Turn real timestamps into story time (seconds): typing, Claude working, the answer streaming, a beat. */
function storyboard(prompts: Prompt[], owner: (sid: string) => string): Seg[] {
  let t = 0;
  return prompts.map((p) => {
    const typing = p.held ? 0.8 : Math.min(3.5, 0.6 + p.text.length / 45);
    const real = p.responded_at ? (Date.parse(p.responded_at) - Date.parse(p.created_at)) / 1000 : 4;
    const working = Math.min(3, Math.max(0.8, real / 20));
    const reveal = Math.min(7, 0.6 + (p.response?.length ?? 0) / 500);
    const seg = { p, start: t, typeEnd: t + typing, workEnd: t + typing + working, end: t + typing + working + reveal, who: owner(p.session_id) };
    t = seg.end + 1.2;
    return seg;
  });
}

export default function Replay({ buildId, sessionId }: { buildId?: string; sessionId?: string }) {
  const router = useRouter();
  const [build, setBuild] = useState<Build | null>(null);
  const [sessions, setSessions] = useState<Session[]>([]);
  const [prompts, setPrompts] = useState<Prompt[] | null>(null);
  const [arts, setArts] = useState<Artifact[]>([]);
  const [t, setT] = useState(0);
  const [playing, setPlaying] = useState(false);
  const [speed, setSpeed] = useState(1);
  const people = usePeople(sessions.map((s) => s.builder_id));
  const log = useRef<HTMLDivElement>(null);

  useEffect(() => {
    if (!configured) return;
    (async () => {
      const db = sb();
      let ss: Session[] = [];
      if (buildId) {
        const [b, s] = await Promise.all([db.from('builds').select('*').eq('id', buildId).maybeSingle(), db.from('sessions').select('*').eq('build_id', buildId).order('started_at')]);
        setBuild(b.data as Build | null);
        ss = (s.data as Session[]) ?? [];
      } else if (sessionId) {
        const { data } = await db.from('sessions').select('*').eq('id', sessionId).maybeSingle();
        ss = data ? [data as Session] : [];
      }
      setSessions(ss);
      const ids = ss.map((s) => s.id);
      if (!ids.length) { setPrompts([]); return; }
      const [p, a] = await Promise.all([
        db.from('prompts').select('*').in('session_id', ids).order('created_at').limit(2000),
        db.from('artifacts').select('*').in('session_id', ids).order('updated_at'),
      ]);
      setPrompts((p.data as Prompt[]) ?? []);
      setArts((a.data as Artifact[]) ?? []);
    })();
  }, [buildId, sessionId]);

  const bySession = useMemo(() => new Map(sessions.map((s) => [s.id, s])), [sessions]);
  const segs = useMemo(() => storyboard(prompts ?? [], (sid) => bySession.get(sid)?.builder_id ?? ''), [prompts, bySession]);
  const total = segs.length ? segs[segs.length - 1].end + 1 : 0;
  const tones = useMemo(() => {
    const order = [...new Set(sessions.map((s) => s.builder_id))];
    return (uid: string) => Math.max(0, order.indexOf(uid));
  }, [sessions]);
  // A file shows up at the end of the last prompt sent before it was written.
  const fileAt = useMemo(() => arts.map((a) => {
    let at = 0;
    for (const s of segs) if (Date.parse(s.p.created_at) <= Date.parse(a.updated_at)) at = s.end;
    return { a, at };
  }), [arts, segs]);

  // The clock.
  useEffect(() => {
    if (!playing) return;
    let last = performance.now();
    let raf = 0;
    const step = (now: number) => {
      const dt = ((now - last) / 1000) * speed;
      last = now;
      setT((x) => {
        const n = Math.min(total, x + dt);
        if (n >= total) setPlaying(false);
        return n;
      });
      raf = requestAnimationFrame(step);
    };
    raf = requestAnimationFrame(step);
    return () => cancelAnimationFrame(raf);
  }, [playing, speed, total]);

  // Sounds follow the story: keys while typing, a thunk when it's sent, a chime when Claude's done.
  const prev = useRef(0);
  useEffect(() => {
    const was = prev.current;
    prev.current = t;
    if (!playing || t < was) return;
    for (const s of segs) {
      if (was < s.typeEnd && t >= s.typeEnd) sound.send();
      else if (was < s.end && t >= s.end) sound.done();
      else if (t > s.start && t < s.typeEnd && !s.p.held && Math.floor(t * 14) !== Math.floor(was * 14)) sound.key();
    }
  }, [t, playing, segs]);

  const curIdx = segs.findIndex((s) => t < s.end + 1.2);
  const jump = (k: number) => {
    const i = Math.max(0, Math.min(segs.length - 1, k));
    if (segs[i]) setT(segs[i].start + 0.01);
  };
  useKeys(
    {
      ' ': () => { if (t >= total) setT(0); setPlaying((x) => !x); },
      ArrowRight: () => jump((curIdx < 0 ? segs.length : curIdx) + 1),
      ArrowLeft: () => jump((curIdx < 0 ? segs.length : curIdx) - (t - (segs[curIdx]?.start ?? 0) > 1.5 ? 0 : 1)),
      x: () => setSpeed((v) => SPEEDS[(SPEEDS.indexOf(v) + 1) % SPEEDS.length]),
      Escape: () => router.push(buildId ? `/b/${buildId}` : `/s/${sessionId}`),
    },
    [t, total, segs, curIdx],
  );
  useEffect(() => { log.current?.scrollTo({ top: log.current.scrollHeight }); }, [curIdx, Math.floor(t * 2)]);

  if (!configured) return <NotConfigured />;
  if (prompts === null) return <div className="empty"><p>Loading the film…</p></div>;
  if (!sessions.length) return <div className="empty"><h2>Nothing to replay</h2><p>It may be private, or it hasn&apos;t started yet.</p></div>;

  const title = build?.title ?? sessions[0]?.title ?? 'Replay';
  const shown = segs.filter((s) => t >= s.start);
  const files = fileAt.filter((f) => t >= f.at);
  const latest = new Map<string, { a: Artifact; at: number }>();
  for (const f of files) latest.set(f.a.path, f);
  const mmss = (x: number) => `${Math.floor(x / 60)}:${pad2(Math.floor(x % 60))}`;
  const span = sessions.length ? `${new Date(sessions[0].started_at).toLocaleDateString()} · ${segs.length} prompts · ${sessions.length} ${sessions.length === 1 ? 'session' : 'chapters'}` : '';

  return (
    <div className="wrap replay">
      <section className="stage">
        <div className="room-head">
          <div style={{ flex: 1, minWidth: 240 }}>
            <span className="kicker">Replay · {span}</span>
            <h1>{title}</h1>
            <span className="stack">{[...new Set(sessions.map((s) => s.builder_id))].map((u) => <Avatar key={u} p={people(u)} size={24} />)}</span>
          </div>
          <Link className="btn" href={buildId ? `/b/${buildId}` : `/s/${sessionId}`}>Back <kbd>Esc</kbd></Link>
        </div>

        <div className="screen">
          <div className="log" ref={log}>
            {segs.length === 0 && <div className="mute">No prompts in this one.</div>}
            {shown.map((s) => {
              const who = people(s.who);
              const typing = t < s.typeEnd;
              const working = !typing && t < s.workEnd;
              const frac = Math.min(1, Math.max(0, (t - s.workEnd) / (s.end - s.workEnd)));
              const resp = s.p.response ?? '';
              const partial = resp.slice(0, Math.floor(resp.length * frac));
              const text = s.p.held ? 'Private prompt' : s.p.text;
              return (
                <div key={s.p.id} className={`entry tone t${tones(s.who) % 4}`}>
                  <div className="by"><Avatar p={who} size={20} /> <b>{who.name}</b> <span className="lbl">· {ago(s.p.created_at)}</span></div>
                  <div className="p">
                    {typing ? <>{text.slice(0, Math.floor(text.length * Math.min(1, (t - s.start) / (s.typeEnd - s.start))))}<span className="caret" aria-hidden="true" /></> : <Inline text={text} />}
                  </div>
                  {working && <div className="r">Claude is working…</div>}
                  {!typing && !working && resp && <div className="r rich"><RichText text={frac >= 1 ? resp : partial} /></div>}
                </div>
              );
            })}
          </div>
          {segs.some((s) => t >= s.typeEnd && t < s.workEnd) && <div className="run" />}
        </div>

        <div className="scrub">
          <button className="btn pri" onClick={() => { if (t >= total) setT(0); setPlaying(!playing); }} aria-label={playing ? 'Pause' : 'Play'}>
            {playing ? 'Pause' : t >= total && total > 0 ? 'Replay' : 'Play'} <kbd>Space</kbd>
          </button>
          <div className="scrub-bar" onClick={(e) => {
            const r = e.currentTarget.getBoundingClientRect();
            setT(Math.max(0, Math.min(total, ((e.clientX - r.left) / r.width) * total)));
          }} role="slider" aria-label="Replay position" aria-valuemin={0} aria-valuemax={Math.round(total)} aria-valuenow={Math.round(t)} tabIndex={-1}>
            {segs.map((s) => <span key={s.p.id} className={`tick t${tones(s.who) % 4}`} style={{ left: `${(s.start / (total || 1)) * 100}%` }} />)}
            {fileAt.map((f) => <span key={f.a.id} className="ftick" style={{ left: `${(f.at / (total || 1)) * 100}%` }} title={f.a.path} />)}
            <span className="scrub-fill" style={{ width: `${(t / (total || 1)) * 100}%` }} />
          </div>
          <span className="mono mute">{mmss(t)} / {mmss(total)}</span>
          <button className="btn sm" onClick={() => setSpeed(SPEEDS[(SPEEDS.indexOf(speed) + 1) % SPEEDS.length])}>{speed}× <kbd>X</kbd></button>
        </div>
        <p className="lbl" style={{ margin: 0 }}><kbd>←</kbd> <kbd>→</kbd> previous / next prompt · waits are squeezed out so it plays fast</p>
      </section>

      <aside className="rail">
        <div className="rhead"><span>Files so far</span><span className="lbl">{latest.size}</span></div>
        <div className="feed">
          {latest.size === 0 && <div className="mute">Files appear here when Claude writes them.</div>}
          {[...latest.values()].reverse().map(({ a, at }) => (
            <div key={a.path} className={`msg rfile ${t - at < 2.5 ? 'fresh' : ''}`}>
              <span className="rt-path">{a.path}</span>
              <span className="lbl"> · {people(bySession.get(a.session_id)?.builder_id).name}</span>
            </div>
          ))}
        </div>
      </aside>
    </div>
  );
}
