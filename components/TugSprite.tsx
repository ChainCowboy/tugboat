'use client';
/**
 * Drawing a tug: pixel art made in code from someone's tug (model, paint, flag, figurehead), so every tug on
 * Tugboat is drawn the same way everywhere: the editor, the room, the Harbor, the Voyage Map.
 */
import { useEffect, useState } from 'react';
import { sb, configured } from '@/lib/supabase';
import { FLAG_COLORS, tugOf, type Tug } from './tug';

type R = [number, number, number, number, string];
const DARK = '#14202b', GLASS = '#bfe3f5', TYRE = '#2a2a2a', SHADE = 'rgba(0,0,0,.18)';

function shapes(t: Tug, flagAt = true): R[] {
  const r: R[] = [];
  const at = (x: number, y: number, w: number, h: number, c: string) => r.push([x, y, w, h, c]);
  const low = t.model === 'river';
  // hull: stern on the left, a raked bow on the right, sitting on the waterline at y=21
  const top = low ? 16 : 14;
  for (let y = top; y <= 20; y++) {
    const inset = Math.max(0, y - 18);                 // the hull curves in under the water
    const bow = t.model === 'ice' ? 6 - Math.min(6, (y - top)) : Math.max(0, 3 - (y - top)); // raked bow
    at(3 + inset, y, 34 - inset - bow + (low ? 2 : 0), 1, y === 20 ? '#7a2a20' : t.hull);
  }
  at(3, top + 1, low ? 36 : 33, 1, t.stripe);           // the stripe
  at(3, top, low ? 36 : 34, 1, SHADE);                  // deck edge shade
  if (t.model === 'ice') for (let k = 0; k < 4; k++) at(31 + k, top + 1 + k, 2, 1, '#e8f3fb'); // ice plating on the bow
  if (t.model === 'harbor' || t.model === 'steam') for (let x = 6; x < 34; x += 5) at(x, top + 3, 2, 2, TYRE); // tyre fenders
  // the wheelhouse
  if (low) {
    at(10, 11, 16, 5, t.cabin); at(9, 10, 18, 1, DARK);
    for (let x = 12; x < 25; x += 4) at(x, 12, 2, 2, GLASS);
  } else {
    at(15, 7, 11, 7, t.cabin); at(14, 6, 13, 1, DARK);
    for (let x = 17; x < 25; x += 3) at(x, 8, 2, 2, GLASS);
    at(17, 11, 2, 3, DARK);                              // a door
  }
  // funnel
  if (t.model === 'steam') {
    at(8, 2, 4, 12, DARK); at(8, 5, 4, 2, t.stripe);
    at(7, 0, 3, 2, '#e9eef2'); at(10, -1, 3, 2, '#f4f7f9'); at(5, -2, 3, 2, '#dfe6ea'); // steam
  } else if (!low) {
    at(9, 8, 4, 6, DARK); at(9, 9, 4, 1, t.stripe);
  } else {
    at(6, 12, 3, 4, DARK);
  }
  // mast, with the flag flying from it
  const mx = low ? 27 : 27;
  at(mx, 1, 1, top - 1, '#5a3b05');
  if (flagAt) t.flag.forEach((row, y) => row.split('').forEach((c, x) => at(mx + 1 + x, 1 + y, 1, 1, FLAG_COLORS[c] ?? '#fff')));
  // figurehead at the bow
  const fx = low ? 39 : 36, fy = top - 2;
  switch (t.figurehead) {
    case 'gull': at(fx, fy, 1, 1, '#fff'); at(fx + 1, fy - 1, 1, 1, '#fff'); at(fx + 2, fy, 1, 1, '#fff'); at(fx + 1, fy, 1, 1, '#f2c230'); break;
    case 'anchor': at(fx + 1, fy - 2, 1, 4, '#c8a24a'); at(fx, fy + 1, 3, 1, '#c8a24a'); at(fx, fy - 3, 3, 1, '#f2c230'); break;
    case 'lantern': at(fx, fy - 2, 3, 3, '#f6c945'); at(fx + 1, fy - 3, 1, 1, DARK); at(fx - 1, fy - 3, 5, 5, 'rgba(246,201,69,.25)'); break;
    case 'spyglass': at(fx - 1, fy, 4, 1, '#d4a017'); at(fx + 3, fy - 1, 1, 3, '#f2c230'); break;
    case 'octopus': at(fx, fy - 2, 3, 2, '#c9544a'); at(fx, fy, 1, 2, '#c9544a'); at(fx + 2, fy, 1, 2, '#c9544a'); break;
  }
  return r;
}

/** A tug, drawn. `width` in CSS pixels; it keeps its proportions. */
export function TugSprite({ tug, width = 120, title, bob }: { tug: unknown; width?: number; title?: string; bob?: boolean }) {
  const t = tugOf(tug);
  return (
    <svg viewBox="0 -3 42 25" width={width} height={(width * 25) / 42} shapeRendering="crispEdges" className={`tug-sprite ${bob ? 'bob' : ''}`} role="img" aria-label={title ?? 'A tug'}>
      {shapes(t).map(([x, y, w, h, c], i) => <rect key={i} x={x} y={y} width={w} height={h} fill={c} />)}
    </svg>
  );
}

/** Just the flag, for flying on releases (livery). */
export function TugFlag({ tug, size = 18 }: { tug: unknown; size?: number }) {
  const t = tugOf(tug);
  return (
    <svg viewBox="0 0 10 8" width={size} height={(size * 8) / 10} shapeRendering="crispEdges" className="tug-flag" aria-hidden>
      <rect x="0" y="0" width="1" height="8" fill="#5a3b05" />
      {t.flag.flatMap((row, y) => row.split('').map((c, x) => <rect key={`${x}-${y}`} x={x + 1} y={y} width="1" height="1" fill={FLAG_COLORS[c] ?? '#fff'} />))}
    </svg>
  );
}

// Everyone's tugs, fetched in batches and cached for the page.
const cache = new Map<string, Tug | null>();
const waiting = new Set<() => void>();
let queued: string[] = [];
let timer: ReturnType<typeof setTimeout> | null = null;
async function flush() {
  timer = null;
  const ids = [...new Set(queued)].filter((id) => !cache.has(id));
  queued = [];
  if (!ids.length) return;
  ids.forEach((id) => cache.set(id, null));
  const { data } = await sb().from('profiles').select('id, tug').in('id', ids);
  (data ?? []).forEach((p: { id: string; tug: unknown }) => cache.set(p.id, p.tug ? tugOf(p.tug) : null));
  waiting.forEach((f) => f());
}
/** The tugs for these people (null where someone hasn't decked one out yet: draw the default). */
export function useTugs(ids: (string | null | undefined)[]) {
  const [, force] = useState(0);
  const key = ids.filter(Boolean).join(',');
  useEffect(() => {
    if (!configured) return;
    const f = () => force((n) => n + 1);
    waiting.add(f);
    const need = key.split(',').filter((id) => id && !cache.has(id));
    if (need.length) { queued.push(...need); if (!timer) timer = setTimeout(flush, 30); }
    return () => { waiting.delete(f); };
  }, [key]);
  return (id: string | null | undefined): Tug => tugOf(id ? cache.get(id) : null);
}
export function forgetTug(id: string) { cache.delete(id); }

/** A release wearing its builder's livery: their own flag flying above it. */
export function Livery({ tug, children, small }: { tug: unknown; children: React.ReactNode; small?: boolean }) {
  const t = tugOf(tug);
  return (
    <span className={`livery ${small ? 'sm' : ''}`}>
      {children}
      <span className="livery-flag"><TugFlag tug={t} size={small ? 14 : 20} /></span>
    </span>
  );
}
