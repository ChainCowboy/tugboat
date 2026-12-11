'use client';
/**
 * Just shipped: the open sea under the deck, with a ship for every release recently launched. Bigger artifacts sail
 * as bigger ships; the newest sails in from the right. Each ship takes you to its builder's profile, open at their releases, with its name on a little
 * card when you point at it or Tab to it.
 */
import Link from 'next/link';
import { useEffect, useState } from 'react';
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
const CROSSING = 11; // seconds for one ship to sail across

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

  const span = quiet && fleet.length ? Math.max(DAY, now - Date.parse(fleet[0].created_at)) : DAY;
  const at = (x: SeaLaunch) => Math.min(100, Math.max(0, 100 - ((now - Date.parse(x.created_at)) / span) * 100));
  const p = a ? who(a.builder_id) : null;
  const ship = a ? (a.game ? shipForPlayers(a.players ?? 0) : shipFor(a.lines ?? null)) : null;
  const w = ship ? Math.max(120, (WIDTH[ship.file] ?? 90) * 1.4) : 0;
  return (
    <section className="band" id="launches">
      <div className="band-row">
        <h2 className="band-h" data-flag="vessels">{title}</h2>
        <span className="lbl">{quiet
          ? <>A quiet day on the water: no launches in the last 24 hours, so here are the latest.</>
          : <>{fleet.length} {fleet.length === 1 ? 'game' : 'games'} launched in the last 24 hours, sailing past in order. Point at one to hold it; click to play.</>}</span>
      </div>
      <div className="sea parade" aria-label="Launches in the last 24 hours">
        <span className="sea-cloud c1" /><span className="sea-cloud c2" /><span className="sea-cloud c3" />
        <span className="sea-isle" />
        {!a && <p className="sea-empty">Nothing on the water yet. Launch a game from a Voyage and it sails in here.</p>}
        {a && p && ship && (
          <Link key={`${a.id}:${lap}`} href={`/a/${a.id}`} className="parade-ship" onAnimationEnd={(e) => { if (e.animationName === 'parade-sail') next(); }}
            style={{ width: w, animationDuration: `${CROSSING}s` }}>
            <span className="parade-card">
              <b>{a.title}</b>
              <span className="lbl">{p.name}{a.version && a.version > 1 ? ` · v${a.version}` : ''} · launched {ago(a.created_at)}{a.players ? ` · ${a.players} ${a.players === 1 ? 'player' : 'players'}` : ''}</span>
              <span className="parade-play">▶ Play</span>
            </span>
            <span className="parade-hull" style={{ animationDuration: `${CROSSING}s` }}>
              <span className="parade-rock">
                <span className="parade-wake" aria-hidden><i /><i /><i /></span>
                <Livery tug={tugs(a.builder_id)} small>
                  {/* eslint-disable-next-line @next/next/no-img-element */}
                  <img src={`/art/fleet/${ship.file}.svg`} alt="" width={w} height={Math.round(w * 0.6)} />
                </Livery>
                <span className="parade-spray" aria-hidden><i /><i /><i /><i /></span>
              </span>
            </span>
          </Link>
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
