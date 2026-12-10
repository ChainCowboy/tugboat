'use client';
/**
 * A Harbor, drawn as an 8-bit harbor town in the spirit of a Maine harbor: blue mountains behind, pine woods,
 * clapboard houses and a white steeple climbing the hill, granite rocks at the shore, a wooden town pier where the
 * crew stand (their real faces), and the bay below with every Voyage on its own mooring. A little lighthouse
 * island sits out in the bay. The picture is pixels (an SVG of square cells); the faces and boats sit on top of it
 * as links, so they stay sharp and clickable. It has no frame: its edges fade into the page.
 */
import Link from 'next/link';
import { useMemo } from 'react';
import { Avatar, ago, type Person } from './ui';
import { Livery, TugSprite, useTugs } from './TugSprite';

const W = 320, H = 168;
const SHORE = 74;  // where the water starts
const PIER = 82;   // the pier's deck
const HASH = (s: string) => { let h = 2166136261; for (let i = 0; i < s.length; i++) h = Math.imul(h ^ s.charCodeAt(i), 16777619); return (h >>> 0) / 4294967296; };

type Cell = [number, number, number, number, string];

function draw(seed: string) {
  const r: Cell[] = [];
  const rect = (x: number, y: number, w: number, h: number, c: string) => r.push([x, y, w, h, c]);
  const rnd = (() => { let n = Math.floor(HASH(seed) * 1e9) || 7; return () => ((n = (n * 1103515245 + 12345) % 2147483648) / 2147483648); })();
  // sky, in bands
  ['#d9eef9', '#d2ebf8', '#cbe7f6', '#c4e3f4', '#bddff2'].forEach((c, i) => rect(0, i * 10, W, 10, c));
  // the far mountains: two ridges, columns of pixels
  const ridge = (base: number, amp: number, f: number, ph: number, c: string) => {
    for (let x = 0; x < W; x += 2) {
      const y = Math.round(base - amp * (0.55 + 0.45 * Math.sin(x * f + ph)) - amp * 0.35 * Math.sin(x * f * 2.7 + ph * 2));
      rect(x, y, 2, SHORE - y, c);
    }
  };
  ridge(46, 22, 0.018, 1.2, '#9dbdd3');
  ridge(54, 16, 0.027, 3.1, '#7fa6bf');
  // the near hill the town is built on, with pine woods along its crest
  for (let x = 0; x < W; x += 2) {
    const y = Math.round(58 - 8 * Math.sin(x * 0.012 + 0.4) - 3 * Math.sin(x * 0.05));
    rect(x, y, 2, SHORE - y, '#4d7d5a');
    if (rnd() < 0.55) { // a pine
      const h = 4 + Math.floor(rnd() * 5), px = x;
      for (let k = 0; k < h; k++) rect(px - Math.floor((h - k) / 3), y - k - 1, 1 + 2 * Math.floor((h - k) / 3), 1, k % 2 ? '#2f5a3d' : '#376648');
      rect(px, y, 1, 1, '#5a3b20');
    }
  }
  // the town: clapboard houses with pitched roofs, stepping up the hill, and a white church steeple
  const roofs = ['#3a4a5c', '#7a2e24', '#4a5560', '#2e3d4f'];
  const walls = ['#f4f1ea', '#e9d9a8', '#c9544a', '#9fb7c9', '#f4f1ea', '#d8c8b0', '#6f8fa8'];
  for (let i = 0; i < 26; i++) {
    const x = 12 + Math.floor(rnd() * (W - 110)), w = 8 + Math.floor(rnd() * 7), h = 5 + Math.floor(rnd() * 4);
    const base = SHORE - 2 - Math.floor(rnd() * 12);
    const wall = walls[Math.floor(rnd() * walls.length)], roof = roofs[Math.floor(rnd() * roofs.length)];
    rect(x, base - h, w, h, wall);
    for (let k = 0; k < Math.ceil(w / 2); k++) rect(x + k, base - h - k, w - 2 * k, 1, roof);
    for (let wx = x + 2; wx < x + w - 1; wx += 3) rect(wx, base - h + 2, 1, 2, '#2c3e50');
    rect(x + Math.floor(w / 2), base - 2, 1, 2, '#5a3b20');
  }
  const cx = 214;
  rect(cx, SHORE - 20, 8, 14, '#f7f7f2');                              // church
  for (let k = 0; k < 4; k++) rect(cx + k, SHORE - 20 - k, 8 - 2 * k, 1, '#3a4a5c');
  rect(cx + 2, SHORE - 34, 4, 12, '#f7f7f2');                          // tower
  rect(cx + 3, SHORE - 30, 2, 2, '#2c3e50');
  for (let k = 0; k < 6; k++) rect(cx + 3 - (k > 3 ? 0 : 0), SHORE - 35 - k, 2, 1, '#f7f7f2'); // spire
  rect(cx + 3, SHORE - 42, 2, 1, '#c8a24a');
  // granite at the waterline
  for (let x = 0; x < W; x += 3) { const h = 1 + Math.floor(rnd() * 3); rect(x, SHORE - h, 3, h + 1, rnd() < 0.5 ? '#9a9a92' : '#83837c'); }
  // the bay, in bands, with little wave marks
  ['#5aa9d6', '#4f9fcf', '#4596c8', '#3b8cc0', '#3283b8', '#2b7aae', '#2571a4'].forEach((c, i) => rect(0, SHORE + i * 13, W, 13, c));
  for (let k = 0; k < 90; k++) { const x = Math.floor(rnd() * W), y = SHORE + 8 + Math.floor(rnd() * (H - SHORE - 8)); rect(x, y, 3, 1, '#8ccbec'); }
  // a lighthouse island out in the bay
  const ix = 262, iy = SHORE + 4;
  rect(ix - 14, iy + 6, 36, 3, '#8f8f88'); rect(ix - 10, iy + 3, 28, 3, '#9a9a92'); rect(ix - 6, iy + 1, 14, 2, '#4d7d5a');
  for (let k = 0; k < 5; k++) rect(ix + 10 - Math.floor((5 - k) / 2), iy - k, 1 + 2 * Math.floor((5 - k) / 2), 1, '#2f5a3d');
  rect(ix, iy - 12, 4, 13, '#f7f7f2'); rect(ix, iy - 8, 4, 2, '#c9544a'); rect(ix, iy - 3, 4, 2, '#c9544a');
  rect(ix - 1, iy - 14, 6, 2, '#2c3e50'); rect(ix + 1, iy - 13, 2, 1, '#f6c945');
  // the town pier: a long wooden deck on pilings, with a float at its end
  for (let x = 0; x < 214; x += 10) rect(x + 3, PIER, 2, 9, '#4a3216');
  rect(0, PIER - 4, 214, 4, '#a5713b');
  for (let x = 0; x < 214; x += 6) rect(x, PIER - 4, 1, 4, '#8a5b2c');
  rect(0, PIER, 214, 1, '#6b4a22');
  for (let x = 0; x < 214; x += 26) rect(x + 1, PIER - 9, 1, 5, '#6b4a22'); // bollards and lamp posts
  return r;
}

export type HarborVoyage = { id: string; title: string; created_by: string; updated_at: string; visibility: string; onDeck: number };
export type HarborHand = { id: string; owner: boolean; live: boolean };

export default function HarborScene({ name, hands, voyages, people }: { name: string; hands: HarborHand[]; voyages: HarborVoyage[]; people: (id: string) => Person }) {
  const cells = useMemo(() => draw(name), [name]);
  const tugs = useTugs([...hands.map((h) => h.id), ...voyages.map((v) => v.created_by)]);
  // the crew stand along the pier, harbormaster first, anyone on deck next
  const crew = [...hands].sort((a, b) => Number(b.owner) - Number(a.owner) || Number(b.live) - Number(a.live));
  const shown = crew.slice(0, 11), more = crew.length - shown.length;
  // moorings: spread over the bay below the pier, never on top of each other
  const moored = voyages.slice(0, 10);
  const spots = moored.map((v, i) => {
    const cols = Math.min(5, Math.max(1, Math.ceil(moored.length / 2)));
    const col = i % cols, row = Math.floor(i / cols);
    return { v, x: 8 + (col + 0.5) * (84 / cols) + (row % 2 ? 84 / cols / 2 - 6 : 0) + (HASH(v.id) - 0.5) * 4, y: 59 + row * 18 + (HASH(v.id + 'y') - 0.5) * 2 };
  });
  return (
    <section className="hscene" aria-label={`${name}: the crew on the pier and their Voyages on the water`}>
      <svg viewBox={`0 0 ${W} ${H}`} preserveAspectRatio="xMidYMax slice" className="hscene-art" aria-hidden shapeRendering="crispEdges">
        {cells.map(([x, y, w, h, c], i) => <rect key={i} x={x} y={y} width={w} height={h} fill={c} />)}
      </svg>
      <div className="hscene-sign"><span>Harbor of</span><b>{name}</b></div>
      <div className="hscene-pier">
        {shown.map((h, k) => {
          const p = people(h.id);
          return (
            <Link key={h.id} href={p.handle ? `/u/${p.handle}` : '#'} className={`hhand ${h.live ? 'aboard' : ''}`} title={p.name} style={{ animationDelay: `${-k * 0.41}s` }}>
              <span className="hhand-tug"><TugSprite tug={tugs(h.id)} width={64} title={`${p.name}’s tug`} /></span>
              <span className="hhand-face"><Avatar p={p} size={54} />{h.owner && <span className="hhand-cap" aria-label="Harbormaster">⚓</span>}</span>
              <span className="hhand-name">{p.name.split(' ')[0]}</span>
              {h.live && <span className="hhand-live">on deck</span>}
            </Link>
          );
        })}
        {more > 0 && <span className="hhand more"><span className="hhand-face">+{more}</span></span>}
      </div>
      <div className="hscene-bay">
        {spots.length === 0 && <p className="hscene-empty">No boats on the moorings yet. Start a New Voyage from Build (3) and sail it out of {name}.</p>}
        {spots.map(({ v, x, y }, k) => {
          const file = v.onDeck ? 'tug' : ['sailboat', 'ferry', 'tug', 'cargo', 'sailboat', 'dinghy'][Math.floor(HASH(v.id) * 6)];
          return (
            <Link key={v.id} href={`/v/${v.id}`} className={`hboat ${v.onDeck ? 'busy' : ''}`} style={{ left: `${x}%`, top: `${y}%`, animationDelay: `${-k * 0.7}s` }}>
              <Livery tug={tugs(v.created_by)}>
                {/* eslint-disable-next-line @next/next/no-img-element */}
                <img src={`/art/fleet/${file}.svg`} alt="" />
              </Livery>
              <span className="hboat-tag">
                <b>{v.title}</b>
                <span className="hboat-more">{v.onDeck ? `${v.onDeck} on deck` : `moored · ${ago(v.updated_at)}`} · Captain {people(v.created_by).name.split(' ')[0]}</span>
              </span>
            </Link>
          );
        })}
      </div>
    </section>
  );
}
