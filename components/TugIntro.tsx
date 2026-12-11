'use client';
/**
 * Teaching the tug. Three pieces:
 *  - TugDiagram: Claude on the left, the harbor on the right, the tug and its towline between. It attaches and detaches by itself:
 *    the line goes taut, ON AIR lights up, and what's typed in Claude shows up in the harbor. Detach: slack line, quiet.
 *  - TugChecklist: install, attach, first prompt; each step ticks itself when Tugboat sees it happen.
 *  - OnAir: the pill in the top bar that always says whether your Claude is live.
 */
import Link from 'next/link';
import { useCallback, useEffect, useRef, useState } from 'react';
import { sb, configured } from '@/lib/supabase';
import { sound } from './sound';
import { useMe, useStopStreaming, useUI } from './ui';

export const TUG_LINE = 'Attached, your crew watches and helps. Docked, it’s just you and Claude.';

const SAMPLE = ['make me a pirate pong game for 2 players', 'make the paddles faster and add a cannonball powerup', 'add a high score board'];

/** auto: plays by itself (attaches and detaches on a loop) with no switch, for places where a switch would look real. */
export function TugDiagram({ compact = false }: { compact?: boolean }) {
  const auto = true;
  const [on, setOn] = useState(false);
  const onRef = useRef(false);
  const [typed, setTyped] = useState('');
  const [feed, setFeed] = useState<string[]>([]);
  const [cycle, setCycle] = useState(0);
  // Claude's window types one sample prompt after another; when attached, each one sails into the harbor.
  useEffect(() => {
    const text = SAMPLE[cycle % SAMPLE.length];
    let i = 0, t: ReturnType<typeof setTimeout>;
    const step = () => {
      i++; setTyped(text.slice(0, i));
      if (i < text.length) t = setTimeout(step, 38);
      else t = setTimeout(() => { if (onRef.current) setFeed((f) => [...f.slice(-2), text]); setTyped(''); setCycle((c) => c + 1); }, 900);
    };
    t = setTimeout(step, 500);
    return () => clearTimeout(t);
  }, [cycle]);
  const [pop, setPop] = useState(0);
  useEffect(() => {
    if (!auto) return;
    const t = setInterval(() => { const v = !onRef.current; onRef.current = v; setOn(v); setFeed([]); if (v) setPop((n) => n + 1); }, 4200);
    return () => clearInterval(t);
  }, [auto]); // eslint-disable-line react-hooks/exhaustive-deps
  return (
    <div className={`tugd ${on ? 'on' : ''} ${compact ? 'compact' : ''}`}>
      <div className="tugd-pane tugd-claude">
        <span className="tugd-cap">Your Claude</span>
        <div className="tugd-chat">
          <span className="tugd-bubble">{typed}<i className="tugd-caret" /></span>
        </div>
      </div>
      <div className="tugd-line" aria-hidden>
        <svg viewBox="0 0 200 60" preserveAspectRatio="none">
          <path className="tugd-rope" d={on ? 'M0 30 L200 30' : 'M0 30 Q100 58 200 30'} />
        </svg>
        <span className="tugd-tug">⛴️</span>
        {on && <span key={pop} className="tugd-sparks" aria-hidden>{Array.from({ length: 8 }, (_, i) => <i key={i} style={{ ['--a' as string]: `${i * 45}deg` }} />)}</span>}
        {on && <span className="tugd-wake" aria-hidden />}
        <span className={`tugd-air ${on ? 'lit' : ''}`}>ON AIR</span>
      </div>
      <div className="tugd-pane tugd-harbor">
        <span className="tugd-cap">Your crew</span>
        <div className="tugd-feed">
          {!on && <span className="tugd-quiet">Docked. Nobody sees a thing.</span>}
          {on && feed.length === 0 && <span className="tugd-quiet">Live. Waiting for a prompt…</span>}
          {on && feed.map((f, i) => <span key={`${i}${f}`} className="tugd-item">⚓ {f}</span>)}
        </div>
      </div>
      <span className="tugd-demo-cap">{on ? 'Attached: your crew sees it' : 'Docked: nobody sees a thing'}</span>
    </div>
  );
}

/** A Mac menu bar with the tug in it, and its menu open on "Attach your tug…", so people know where to look. */
export function MenuBarMock() {
  const [now, setNow] = useState(() => new Date());
  useEffect(() => { const t = setInterval(() => setNow(new Date()), 20_000); return () => clearInterval(t); }, []);
  const clock = `${now.toLocaleDateString(undefined, { weekday: 'short', month: 'short', day: 'numeric' })}  ${now.toLocaleTimeString(undefined, { hour: 'numeric', minute: '2-digit' })}`;
  return (
    <div className="mbar" aria-label="Where to find the tug: in your Mac's menu bar, top right">
      <div className="mbar-strip">
        <span className="mbar-left"><b>Claude</b><span>File</span><span>Edit</span><span>View</span><span>Window</span></span>
        <span className="mbar-right">
          <span className="mbar-tug">
            {/* eslint-disable-next-line @next/next/no-img-element */}
            <img src="/art/tug-16.svg" alt="" width={18} height={18} />
          </span>
          <span className="mbar-cc" aria-hidden><i /><i /></span>
          <span className="mbar-clock">{clock}</span>
        </span>
      </div>
      <div className="mbar-menu">
        <span className="mbar-item dim">Docked: nothing is shared</span>
        <span className="mbar-sep" />
        <span className="mbar-item hot">Attach your tug… <kbd>⌃⌥L</kbd></span>
        <span className="mbar-item">Go dark <kbd>⌃⌥D</kbd></span>
        <span className="mbar-item">Open Tugboat</span>
      </div>
      <span className="mbar-hint">Your tug lives up here ↑</span>
    </div>
  );
}

type Key = { last_used_at: string | null; revoked_at: string | null };
const GRAD = 'tugboat.tug.graduated';
/** Has this browser seen you finish all three steps? Then the intro stays out of your way. */
export function useTugGraduated() {
  const [g, setG] = useState<boolean | undefined>(undefined);
  useEffect(() => {
    const read = () => { try { setG(localStorage.getItem(GRAD) === '1'); } catch { setG(false); } };
    read(); window.addEventListener('tugboat-tug-graduated', read); return () => window.removeEventListener('tugboat-tug-graduated', read);
  }, []);
  return g;
}

/** The three setup steps, ticking themselves as Tugboat notices each one. Returns null once it's all done and celebrated. */
export function TugChecklist({ keys, liveId, liveBuild, onInstall }: { keys: Key[]; liveId: string | null; liveBuild: string | null; onInstall: () => void }) {
  const me = useMe();
  const [prompted, setPrompted] = useState<boolean | undefined>(undefined);
  const [party, setParty] = useState(false);
  const check = useCallback(async () => {
    if (!me || !configured) return;
    const { data } = await sb().from('prompts').select('id, sessions!inner(builder_id)').eq('sessions.builder_id', me.id).limit(1);
    setPrompted(!!data?.length);
  }, [me]);
  useEffect(() => { check(); const t = setInterval(check, 6000); return () => clearInterval(t); }, [check]);
  const installed = keys.some((k) => !k.revoked_at && k.last_used_at);
  const attached = !!liveId;
  const done = installed && attached && !!prompted;
  const was = useRef<boolean | null>(null);
  useEffect(() => {
    if (prompted === undefined) return; // not checked yet: don't celebrate a step that was done long ago
    if (done) { try { localStorage.setItem(GRAD, '1'); } catch { /* storage off */ } }
    if (was.current === false && done) { setParty(true); sound.launch(); }
    else if (was.current === null && done) window.dispatchEvent(new Event('tugboat-tug-graduated'));
    was.current = done;
  }, [done, prompted]);
  if (prompted === undefined || (done && !party)) return null;
  if (party) {
    return (
      <section className="tugc party">
        <span className="tugc-burst" aria-hidden>🎉</span>
        <div><b>You’re live!</b><span className="lbl">Your crew can watch, play and pitch in.</span></div>
        {liveBuild ? <Link className="btn pri" href={`/v/${liveBuild}`} onClick={() => window.dispatchEvent(new Event('tugboat-tug-graduated'))}>Go to your Voyage →</Link>
          : <button className="btn" onClick={() => { setParty(false); window.dispatchEvent(new Event('tugboat-tug-graduated')); }}>Nice</button>}
      </section>
    );
  }
  const steps = [
    { done: installed, title: 'Install the tug', body: 'A tiny menu-bar app. It only reads Claude, only while attached.', act: <button className="btn sm pri" onClick={onInstall}>Get the tug ↓</button> },
    { done: attached, title: 'Attach it', body: <>Click the tug at the top right of your screen and choose <b>Attach your tug…</b>, or press <kbd>⌃⌥L</kbd>.</>, act: null, show: <MenuBarMock /> },
    { done: prompted, title: 'Ask Claude anything', body: 'Ticks the moment it lands here.', act: null },
  ];
  const at = steps.findIndex((s) => !s.done);
  return (
    <section className="tugc">
      <h3>Your first tug <span className="lbl">{steps.filter((s) => s.done).length} of 3</span></h3>
      <ol>
        {steps.map((s, i) => (
          <li key={s.title} className={`${s.done ? 'done' : ''} ${i === at ? 'now' : ''}`}>
            <span className="tugc-tick" aria-hidden>{s.done ? '✓' : i + 1}</span>
            <span className="tugc-main"><b>{s.title}</b><span className="lbl">{s.body}</span></span>
            {!s.done && i === at && s.act}
            {!s.done && i === at && i > 0 && <span className="tugc-wait">watching…</span>}
            {!s.done && i === at && 'show' in s && s.show}
          </li>
        ))}
      </ol>
    </section>
  );
}

/** The ON AIR pill in the top bar: always tells you whether your Claude is live, and lets you detach. */
export function OnAir() {
  const me = useMe();
  const { modal } = useUI();
  const stop = useStopStreaming();
  const [live, setLive] = useState<{ id: string; build_id: string | null; title: string | null } | null | undefined>(undefined);
  const load = useCallback(async () => {
    if (!me || !configured) return;
    const { data } = await sb().from('sessions').select('id, build_id, title').eq('builder_id', me.id).eq('live', true).order('started_at', { ascending: false }).limit(1).maybeSingle();
    let title = (data as { title?: string | null } | null)?.title ?? null;
    if (data?.build_id) {
      const { data: b } = await sb().from('builds').select('title').eq('id', data.build_id).maybeSingle();
      title = (b as { title?: string } | null)?.title ?? title;
    }
    setLive(data ? { id: data.id, build_id: data.build_id ?? null, title } : null);
  }, [me]);
  useEffect(() => {
    load();
    const t = setInterval(load, 10_000);
    if (!me || !configured) return () => clearInterval(t);
    const ch = sb().channel(`onair:${me.id}`)
      .on('postgres_changes', { event: '*', schema: 'public', table: 'sessions', filter: `builder_id=eq.${me.id}` }, () => load())
      .subscribe();
    return () => { clearInterval(t); sb().removeChannel(ch); };
  }, [load, me]);
  if (!me || live === undefined) return null;
  if (!live) {
    return (
      <button className="onair off" title="Your tug is docked: nothing you do in Claude is shared. Click to see how to attach it."
        onClick={() => modal(<><h3>Your tug is docked</h3><p className="note" style={{ margin: 0 }}>{TUG_LINE}</p><TugDiagram compact /><MenuBarMock /><p className="note" style={{ margin: 0 }}>To attach: click the tug at the top right of your screen and choose <b>Attach your tug…</b>, or press <kbd>⌃⌥L</kbd>. This light turns red within a few seconds.</p><div style={{ display: 'flex', gap: 8 }}><Link className="btn pri" href="/build" onClick={() => modal(null)}>Set up or attach <kbd>3</kbd></Link><button className="btn" onClick={() => modal(null)}>Close <kbd>Esc</kbd></button></div></>)}>
        <span className="onair-dot" /> Docked · private
      </button>
    );
  }
  return (
    <button className="onair on" title="Your tug is attached: your crew sees your Claude live. Click to see where, or to detach."
      onClick={() => modal(<>
        <h3>🔴 You’re on air</h3>
        <p className="note" style={{ margin: 0 }}>Your Claude is connected to Tugboat{live.title ? <>, streaming into <b>{live.title}</b></> : null}. Your crew sees your prompts and Claude’s answers as they happen.</p>
        <div style={{ display: 'flex', gap: 8, flexWrap: 'wrap' }}>
          {live.build_id && <Link className="btn" href={`/v/${live.build_id}`} onClick={() => modal(null)}>Go to the Voyage</Link>}
          <button className="btn pri" onClick={() => { modal(null); stop(live.id, () => load()); }}>Detach my tug</button>
          <button className="btn" onClick={() => modal(null)}>Keep going <kbd>Esc</kbd></button>
        </div>
      </>)}>
      <span className="onair-dot" /> ON AIR · tug attached
    </button>
  );
}
