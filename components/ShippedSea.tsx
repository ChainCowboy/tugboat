'use client';
/**
 * Just shipped: the open sea under the deck, with a ship for every release recently launched. Bigger artifacts sail
 * as bigger ships; the newest sails in from the right. Each ship takes you to its builder's profile, open at their releases, with its name on a little
 * card when you point at it or Tab to it.
 */
import Link from 'next/link';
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
        <span className="lbl">{blurb ?? <>Every ship is something someone released. The bigger it is, the bigger the ship. <kbd>Tab</kbd> to sail through, <kbd>⏎</kbd> to visit the builder’s releases.</>}</span>
      </div>
      <div className="sea" role="list" aria-label="Recently launched releases">
        <span className="sea-cloud c1" /><span className="sea-cloud c2" /><span className="sea-cloud c3" />
        <span className="sea-isle" />
        {!fleet.length && <p className="sea-empty">No releases on the water yet. Release a game from a Voyage and it sails in here.</p>}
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
                  ? <>{p.name}{a.version && a.version > 1 ? ` · v${a.version}` : ''} · {a.players ? `${a.players} ${a.players === 1 ? 'player' : 'players'}` : 'new release'} · ▶ play</>
                  : <>{p.name} · {ship.name}{a.lines ? ` · ${a.lines.toLocaleString()} lines` : ''}</>}{stars ? ` · ★ ${stars}` : ''}</span>
              </span>
            </Link>
          );
        })}
      </div>
    </section>
  );
}
