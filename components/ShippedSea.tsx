'use client';
/**
 * Just shipped: the open sea under the deck, with a ship for every release recently launched. Bigger artifacts sail
 * as bigger ships; the newest sails in from the right. Each ship takes you to its builder's profile, open at their releases, with its name on a little
 * card when you point at it or Tab to it.
 */
import Link from 'next/link';
import { useEffect, useRef, useState } from 'react';
import { ago } from './ui';
import { shipFor, shipForPlayers } from './ships';
import { Livery, useTugs } from './TugSprite';
import type { PublishedRow } from './Explore';
import type { Person } from './ui';

const HASH = (s: string) => { let h = 2166136261; for (let i = 0; i < s.length; i++) h = Math.imul(h ^ s.charCodeAt(i), 16777619); return ((h >>> 0) % 1000) / 1000; };
const WIDTH = { dinghy: 54, sailboat: 72, tug: 96, ferry: 128, cargo: 168, liner: 200 } as Record<string, number>;

/** A launch on the sea: games carry how many have played them (their ship grows with players) and which release they are. */
export type SeaLaunch = PublishedRow & { game?: boolean; players?: number; version?: number };

export default function ShippedSea({ arts, who, title = 'Just shipped', blurb }: { arts: SeaLaunch[]; who: (id: string) => Person; title?: string; blurb?: string }) {
  const fleet = [...arts].sort((a, b) => b.created_at.localeCompare(a.created_at)).slice(0, 10).reverse();
  const lane = 100 / Math.max(1, fleet.length);
  const tugs = useTugs(fleet.map((a) => a.builder_id));
  return (
    <section className="band">
      <div className="band-row">
        <h2 className="band-h" data-flag="vessels">{title}</h2>
        <span className="lbl">{blurb ?? <>Every ship is something someone launched. The bigger it is, the bigger the ship. <kbd>Tab</kbd> to sail through, <kbd>⏎</kbd> to visit the builder’s releases.</>}</span>
      </div>
      <div className="sea" role="list" aria-label="Recently launched">
        <span className="sea-cloud c1" /><span className="sea-cloud c2" /><span className="sea-cloud c3" />
        <span className="sea-isle" />
        {!fleet.length && <p className="sea-empty">Nothing on the water yet. Launch a game from a Voyage and it sails in here.</p>}
        {fleet.map((a, i) => {
          const ship = a.game ? shipForPlayers(a.players ?? 0) : shipFor(a.kind === 'link' ? null : a.lines ?? null), w = WIDTH[ship.file] ?? 90;
          const left = lane * i + lane / 2 + (HASH(a.id) - 0.5) * lane * 0.5, row = i % 2;
          const p = who(a.builder_id), stars = a.stars?.[0]?.count ?? 0;
          return (
            <Link key={a.id} role="listitem" href={a.game ? `/a/${a.id}` : p.handle ? `/u/${p.handle}?vessel=${a.id}#vessels` : `/a/${a.id}`} className={`sea-ship r${row}`}
              style={{ left: `${left}%`, width: w, animationDelay: `${-HASH(a.id + 'b') * 3}s`, zIndex: 2 + row }}>
              <Livery tug={tugs(a.builder_id)} small>
                {/* eslint-disable-next-line @next/next/no-img-element */}
                <img src={`/art/fleet/${ship.file}.svg`} alt="" width={w} height={Math.round(w * 0.6)} />
              </Livery>
              <span className="sea-tag">
                <b>{a.title}</b>
                <span className="lbl">{a.game
                  ? <>{p.name}{a.version && a.version > 1 ? ` · v${a.version}` : ''} · {a.players ? `${a.players} ${a.players === 1 ? 'player' : 'players'}` : 'just launched'} · ▶ play</>
                  : <>{p.name} · {ship.name}{a.lines ? ` · ${a.lines.toLocaleString()} lines` : ''}</>}{stars ? ` · ★ ${stars}` : ''}</span>
              </span>
            </Link>
          );
        })}
      </div>
    </section>
  );
}

const DAY = 24 * 3600_000;
/** Side-view ships (all facing right) for the parade, picked by how many have played: [file, art width, art height]. */
const SIDE: [number, string, number, number][] = [[0, 'dinghy', 18, 10], [3, 'sailboat', 26, 30], [6, 'tug', 32, 24], [13, 'ferry', 46, 24], [31, 'cargo', 76, 28]];
const sideFor = (players: number) => [...SIDE].reverse().find(([min]) => players >= min)!;
const PX = 4;
const CROSSING = 16; // seconds for one ship to sail across

/**
 * The launch parade: the last 24 hours of launches, oldest first, sailing in from the left one at a time and out the
 * right. Under the sea, a 24-hour line with a mark for each launch; the one on the water lights up. Point at the ship
 * to hold it in place; click it to play. A quiet day shows the most recent launches instead, and says so.
 */
export function LaunchParade({ arts, who, title = 'Just launched' }: { arts: SeaLaunch[]; who: (id: string) => Person; title?: string }) {
  const [now] = useState(() => Date.now());
  const sorted = [...arts].sort((a, b) => a.created_at.localeCompare(b.created_at));
  const today = sorted.filter((a) => now - Date.parse(a.created_at) <= DAY);
  const quiet = today.length === 0;
  const fleet = quiet ? sorted.slice(-6) : today;
  const [i, setI] = useState(0);
  const [lap, setLap] = useState(0);
  const tugs = useTugs(fleet.map((a) => a.builder_id));
  const k = fleet.length ? i % fleet.length : 0;
  const a = fleet[k];
  const next = () => { setI((n) => n + 1); setLap((n) => n + 1); };
  const pick = (n: number) => { setI(n); setLap((x) => x + 1); };
  // Reduced motion: no sailing, just change the ship every few seconds.
  useEffect(() => {
    if (!fleet.length || !window.matchMedia?.('(prefers-reduced-motion: reduce)').matches) return;
    const t = setTimeout(next, 5000); return () => clearTimeout(t);
  }, [lap, fleet.length]); // eslint-disable-line react-hooks/exhaustive-deps

  // The voyage itself: a steady course from the far left (small, near the horizon) to the near right, with the wake
  // left behind on the water as foam that spreads into a V and fades, the way a real wake does.
  const seaRef = useRef<HTMLDivElement>(null), shipRef = useRef<HTMLAnchorElement>(null), foamRef = useRef<HTMLCanvasElement>(null);
  const held = useRef(false);
  useEffect(() => {
    const sea = seaRef.current, el = shipRef.current, cv = foamRef.current;
    if (!sea || !el || !cv || window.matchMedia?.('(prefers-reduced-motion: reduce)').matches) return;
    const ctx = cv.getContext('2d'); if (!ctx) return;
    type Foam = { x: number; y: number; vx: number; vy: number; age: number; life: number; s: number };
    const foam: Foam[] = [];
    let t = 0, last = performance.now(), spawn = 0, raf = 0, done = false;
    const W = () => sea.clientWidth, H = () => sea.clientHeight;
    const size = () => { cv.width = W(); cv.height = H(); };
    size();
    const tick = (now: number) => {
      const dt = Math.min(0.05, (now - last) / 1000); last = now;
      if (!held.current) t += dt / CROSSING;
      const w = W(), h = H(), k = Math.min(1, t);
      // A straight course along one lane of water, bow to the right; the hull rides the swell (heave) and the bow
      // lifts and dips (pitch). The last few rows of the hull sit below the waterline.
      const sw = el.offsetWidth, sh = el.offsetHeight;
      const x = -sw - 20 + (w + sw + 40) * k;
      const water = h * 0.66;                                  // the waterline of the lane
      const heave = Math.sin(now / 520) * 2.2 + Math.sin(now / 1370) * 1.2;
      const pitch = Math.sin(now / 760 + 0.8) * 1.6;
      const sink = Math.round(sh * 0.12);
      el.style.transform = `translate(${x}px, ${water - sh + sink + heave}px) rotate(${pitch}deg)`;
      // wake from the stern (left end, at the waterline), spray off the bow (right end)
      const sternX = x + sw * 0.06, sternY = water + heave * 0.5, bowX = x + sw * 0.96, bowY = water + heave * 0.5;
      if (!held.current && k > 0 && k < 1) {
        spawn += dt;
        while (spawn > 0.045) {
          spawn -= 0.045;
          for (const side of [-1, 1]) foam.push({ x: sternX + (Math.random() - 0.5) * 4, y: sternY + side * (1 + Math.random() * 2), vx: -6 - Math.random() * 4, vy: side * (1.5 + Math.random() * 2.5), age: 0, life: 2.8 + Math.random() * 1.4, s: 3 });
          foam.push({ x: sternX - 4 + (Math.random() - 0.5) * 6, y: sternY + (Math.random() - 0.5) * 3, vx: -3, vy: (Math.random() - 0.5) * 1, age: 0, life: 1.4 + Math.random(), s: 4 });
          // a line of foam along the hull where it meets the water
          foam.push({ x: x + sw * (0.1 + Math.random() * 0.85), y: water + heave * 0.5 + (Math.random() - 0.5) * 2, vx: -2, vy: 0, age: 0, life: 0.5 + Math.random() * 0.4, s: 2 });
          if (Math.random() < 0.7) foam.push({ x: bowX + Math.random() * 3, y: bowY - 2 + Math.random() * 3, vx: 4 + Math.random() * 6, vy: -(4 + Math.random() * 6), age: 0, life: 0.6 + Math.random() * 0.4, s: 2 });
        }
      }
      ctx.clearRect(0, 0, cv.width, cv.height);
      for (let i = foam.length - 1; i >= 0; i--) {
        const f = foam[i];
        if (!held.current) { f.age += dt; f.x += f.vx * dt; f.y += f.vy * dt; f.vy = f.vy * 0.985 + (f.s === 2 && f.vy < 0 ? 18 * dt : 0); }
        if (f.age > f.life) { foam.splice(i, 1); continue; }
        const a = (1 - f.age / f.life) * 0.85;
        ctx.fillStyle = `rgba(255,255,255,${a.toFixed(3)})`;
        const s = Math.round(f.s + f.age * 1.5);
        ctx.fillRect(Math.round(f.x), Math.round(f.y), s, Math.max(2, Math.round(s * 0.6)));
      }
      if (k >= 1 && !done && foam.length < 40) { done = true; next(); return; }
      raf = requestAnimationFrame(tick);
    };
    raf = requestAnimationFrame(tick);
    window.addEventListener('resize', size);
    return () => { cancelAnimationFrame(raf); window.removeEventListener('resize', size); };
  }, [lap, fleet.length]); // eslint-disable-line react-hooks/exhaustive-deps

  const span = quiet && fleet.length ? Math.max(DAY, now - Date.parse(fleet[0].created_at)) : DAY;
  const at = (x: SeaLaunch) => Math.min(100, Math.max(0, 100 - ((now - Date.parse(x.created_at)) / span) * 100));
  const p = a ? who(a.builder_id) : null;
  const side = a ? sideFor(a.players ?? 0) : null;
  const ship = side ? { file: side[1] } : null;
  const w = side ? side[2] * PX : 0, hgt = side ? side[3] * PX : 0;
  return (
    <section className="band" id="launches">
      <div className="band-row">
        <h2 className="band-h" data-flag="vessels">{title}</h2>
        <span className="lbl">{quiet
          ? <>A quiet day on the water: no launches in the last 24 hours, so here are the latest.</>
          : <>{fleet.length} {fleet.length === 1 ? 'game' : 'games'} launched in the last 24 hours, sailing past in order. Point at one to hold it; click to play.</>}</span>
      </div>
      <div className="sea parade" ref={seaRef} aria-label="Launches in the last 24 hours">
        <span className="sea-cloud c1" /><span className="sea-cloud c2" /><span className="sea-cloud c3" />
        <span className="sea-isle" />
        <canvas className="parade-foam" ref={foamRef} aria-hidden />
        {!a && <p className="sea-empty">Nothing on the water yet. Launch a game from a Voyage and it sails in here.</p>}
        {a && p && ship && (
          <>
            <Link href={`/a/${a.id}`} className="parade-now" onMouseEnter={() => (held.current = true)} onMouseLeave={() => (held.current = false)}>
              <span className="lbl">Now sailing</span>
              <b>{a.title}</b>
              <span className="lbl">{p.name}{a.version && a.version > 1 ? ` · v${a.version}` : ''} · launched {ago(a.created_at)}{a.players ? ` · ${a.players} ${a.players === 1 ? 'player' : 'players'}` : ''}</span>
              <span className="parade-play">▶ Play</span>
            </Link>
            <Link key={`${a.id}:${lap}`} href={`/a/${a.id}`} className="parade-ship" ref={shipRef} aria-label={`Play ${a.title}`}
              onMouseEnter={() => (held.current = true)} onMouseLeave={() => (held.current = false)} style={{ width: w }}>
              <span className="parade-rock">
                {/* eslint-disable-next-line @next/next/no-img-element */}
                <img src={`/art/${ship.file}.svg`} alt="" width={w} height={hgt} />
                <span className="parade-waterline" aria-hidden style={{ WebkitMaskImage: `url(/art/${ship.file}.svg)`, maskImage: `url(/art/${ship.file}.svg)` }} />
              </span>
            </Link>
          </>
        )}
      </div>
      {fleet.length > 0 && (
        <div className="parade-day" role="tablist" aria-label="Launch times">
          <span className="parade-axis"><span>{quiet ? ago(fleet[0].created_at) : '24h ago'}</span><span>now</span></span>
          {fleet.map((x, n) => (
            <button key={x.id} role="tab" aria-selected={n === k} className="parade-mark" style={{ left: `${at(x)}%` }}
              onClick={() => pick(n)} title={`${x.title} · ${who(x.builder_id).name} · ${ago(x.created_at)}`} />
          ))}
        </div>
      )}
    </section>
  );
}
