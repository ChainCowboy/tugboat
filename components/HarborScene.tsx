'use client';
/**
 * A Harbor, drawn as an 8-bit harbor town with a shipyard:
 *   the town      every member has a house on the hill; their window is lit while they're on deck. Members who
 *                 are away show faintly at their door.
 *   the shipyard  each Voyage (the 10 most recent) is a slipway on the shore: a ramp, scaffolding and a crane that
 *                 grow as the Voyage does, lanterns lit while someone is working it. Whoever is on deck is tied up
 *                 at the slipway of their Voyage (face and tug); on deck but between Voyages, at the town pier.
 *   the bay       releases launched in the last 24 hours, flying their builder's flag. After a day they sail on to
 *                 "Sailed out of …" further down the page.
 * The picture is pixels (an SVG of square cells); faces, tugs, signs and ships are links laid over it. No frame:
 * its edges fade into the page.
 */
import Link from 'next/link';
import { useEffect, useMemo, useState } from 'react';
import { sb, configured } from '@/lib/supabase';
import { shipFor } from './ships';
import { Livery, TugSprite, useTugs } from './TugSprite';
import { Avatar, ago, type Person } from './ui';

const W = 320, H = 176;
const SHORE = 92;            // where the water starts
const HASH = (s: string) => { let h = 2166136261; for (let i = 0; i < s.length; i++) h = Math.imul(h ^ s.charCodeAt(i), 16777619); return (h >>> 0) / 4294967296; };
const px = (x: number) => `${(x / W) * 100}%`, py = (y: number) => `${(y / H) * 100}%`;

type Cell = [number, number, number, number, string];
export type HarborHand = { id: string; owner: boolean; live: boolean; voyage?: string | null };
export type HarborVoyage = { id: string; title: string; created_by: string; updated_at: string; visibility: string; onDeck: number };
export type HarborLaunch = { id: string; title: string; builder_id: string; kind: string; lines?: number | null; created_at: string };

/** Where things go: member houses on the hill, one slipway per Voyage along the shore. */
function plan(memberIds: string[], voyages: number) {
  const n = Math.max(1, memberIds.length), band = (W - 40) / n;
  const houses = memberIds.map((id, i) => ({ id, x: Math.round(14 + i * band + HASH(id) * Math.max(0, band - 14)), base: Math.round(SHORE - 14 - (i % 3) * 7 - HASH(id + 'y') * 4) }));
  const lo = 58, hi = W - 8, step = voyages ? Math.min(30, (hi - lo) / voyages) : 0;
  const slips = Array.from({ length: voyages }, (_, i) => Math.round(lo + i * step + (step - 24) / 2));
  return { houses, slips, step };
}

function draw(seed: string, houses: { id: string; x: number; base: number }[], lit: Set<string>, slips: number[], stages: number[], busy: boolean[]) {
  const r: Cell[] = [];
  const rect = (x: number, y: number, w: number, h: number, c: string) => r.push([x, y, w, h, c]);
  const rnd = (() => { let n = Math.floor(HASH(seed) * 1e9) || 7; return () => ((n = (n * 1103515245 + 12345) % 2147483648) / 2147483648); })();
  ['#d9eef9', '#d2ebf8', '#cbe7f6', '#c4e3f4', '#bddff2', '#b6dbf0'].forEach((c, i) => rect(0, i * 10, W, 10, c));
  const ridge = (base: number, amp: number, f: number, ph: number, c: string) => {
    for (let x = 0; x < W; x += 2) {
      const y = Math.round(base - amp * (0.55 + 0.45 * Math.sin(x * f + ph)) - amp * 0.35 * Math.sin(x * f * 2.7 + ph * 2));
      rect(x, y, 2, SHORE - y, c);
    }
  };
  ridge(46, 22, 0.018, 1.2, '#9dbdd3');
  ridge(56, 16, 0.027, 3.1, '#7fa6bf');
  // the hill the town sits on, with pines along its crest
  for (let x = 0; x < W; x += 2) {
    const y = Math.round(54 - 6 * Math.sin(x * 0.012 + 0.4) - 3 * Math.sin(x * 0.05));
    rect(x, y, 2, SHORE - y, '#4d7d5a');
    if (rnd() < 0.5) { const h = 4 + Math.floor(rnd() * 5); for (let k = 0; k < h; k++) rect(x - Math.floor((h - k) / 3), y - k - 1, 1 + 2 * Math.floor((h - k) / 3), 1, k % 2 ? '#2f5a3d' : '#376648'); }
  }
  // background houses (nobody's): small and dim
  for (let i = 0; i < 14; i++) {
    const x = Math.floor(rnd() * (W - 12)), w = 6 + Math.floor(rnd() * 4), h = 4 + Math.floor(rnd() * 2), base = SHORE - 30 - Math.floor(rnd() * 10);
    rect(x, base - h, w, h, ['#c9c2b4', '#b7a98f', '#9fb0bd'][i % 3]);
    for (let k = 0; k < Math.ceil(w / 2); k++) rect(x + k, base - h - k, w - 2 * k, 1, '#55606b');
  }
  // members' houses: clapboard with a pitched roof; the windows glow while they're on deck
  const walls = ['#f4f1ea', '#e9d9a8', '#c9544a', '#9fb7c9', '#d8c8b0', '#6f8fa8'], roofs = ['#3a4a5c', '#7a2e24', '#4a5560', '#2e3d4f'];
  for (const hs of houses) {
    const w = 11, h = 7, wall = walls[Math.floor(HASH(hs.id) * walls.length)], roof = roofs[Math.floor(HASH(hs.id + 'r') * roofs.length)];
    const on = lit.has(hs.id);
    if (on) rect(hs.x - 3, hs.base - h - 3, w + 6, h + 6, 'rgba(246,201,69,.25)');
    rect(hs.x, hs.base - h, w, h, wall);
    for (let k = 0; k < 6; k++) rect(hs.x - 1 + k, hs.base - h - k, w + 2 - 2 * k, 1, roof);
    rect(hs.x + 2, hs.base - h + 2, 3, 3, on ? '#f6c945' : '#2c3e50');
    rect(hs.x + 6, hs.base - h + 2, 3, 3, on ? '#ffe28a' : '#2c3e50');
    rect(hs.x + 5, hs.base - 3, 2, 3, '#5a3b20');
  }
  // granite along the waterline
  for (let x = 0; x < W; x += 3) { const h = 1 + Math.floor(rnd() * 3); rect(x, SHORE - h, 3, h + 1, rnd() < 0.5 ? '#9a9a92' : '#83837c'); }
  // the bay
  ['#5aa9d6', '#4f9fcf', '#4596c8', '#3b8cc0', '#3283b8', '#2b7aae', '#2571a4'].forEach((c, i) => rect(0, SHORE + i * 12, W, 12, c));
  for (let k = 0; k < 70; k++) { const x = Math.floor(rnd() * W), y = SHORE + 22 + Math.floor(rnd() * (H - SHORE - 22)); rect(x, y, 3, 1, '#8ccbec'); }
  // the town pier on the left
  rect(0, SHORE + 6, 52, 3, '#a5713b'); for (let x = 2; x < 52; x += 8) rect(x, SHORE + 9, 2, 7, '#4a3216');
  for (let x = 0; x < 52; x += 5) rect(x, SHORE + 6, 1, 3, '#8a5b2c');
  // the shipyard: one slipway per Voyage
  slips.forEach((x, i) => {
    const st = stages[i], on = busy[i];
    for (let k = 0; k < 18; k++) { rect(x + 2 + k * 0.6, SHORE - 4 + k, 2, 1, '#6b4a22'); rect(x + 16 + k * 0.6, SHORE - 4 + k, 2, 1, '#6b4a22'); }
    for (let k = 0; k < 18; k += 3) rect(x + 2 + k * 0.6, SHORE - 4 + k, 16, 1, '#8a5b2c');
    const sh = 4 + st * 5;                                   // scaffolding grows with the Voyage
    for (let k = 0; k <= 2; k++) rect(x + 3 + k * 7, SHORE - 4 - sh, 1, sh, '#b98a4c');
    for (let y = SHORE - 4 - sh; y < SHORE - 4; y += 5) rect(x + 3, y, 15, 1, '#b98a4c');
    const ch = 14 + st * 5;                                  // and so does the crane
    rect(x + 21, SHORE - 4 - ch, 2, ch, '#d9a648'); rect(x + 6, SHORE - 4 - ch, 18, 2, '#d9a648'); rect(x + 9, SHORE - 2 - ch, 1, 6 + st * 2, '#2c3e50');
    rect(x + 3, SHORE - 6 - sh, 2, 2, on ? '#f6c945' : '#55606b'); rect(x + 16, SHORE - 6 - sh, 2, 2, on ? '#f6c945' : '#55606b');
    if (on) { rect(x + 1, SHORE - 8 - sh, 6, 6, 'rgba(246,201,69,.3)'); rect(x + 14, SHORE - 8 - sh, 6, 6, 'rgba(246,201,69,.3)'); }
  });
  // a lighthouse on a rock out in the bay
  const ix = W - 24, iy = SHORE + 54;
  rect(ix - 10, iy + 6, 28, 3, '#8f8f88'); rect(ix - 6, iy + 3, 20, 3, '#9a9a92');
  rect(ix, iy - 12, 4, 15, '#f7f7f2'); rect(ix, iy - 8, 4, 2, '#c9544a'); rect(ix, iy - 3, 4, 2, '#c9544a');
  rect(ix - 1, iy - 14, 6, 2, '#2c3e50'); rect(ix + 1, iy - 13, 2, 1, '#f6c945');
  return r;
}

export default function HarborScene({ name, hands, voyages, launched, people }: {
  name: string; hands: HarborHand[]; voyages: HarborVoyage[]; launched: HarborLaunch[]; people: (id: string) => Person;
}) {
  const yard = voyages.slice(0, 10);
  // how far along each Voyage is (prompts across its legs) sets the height of its scaffolding
  const [prompts, setPrompts] = useState<Record<string, number>>({});
  const ids = yard.map((v) => v.id).join(',');
  useEffect(() => {
    if (!configured || !ids) return;
    sb().from('sessions').select('build_id, prompt_count').in('build_id', ids.split(',')).then(({ data }) => {
      const m: Record<string, number> = {};
      (data ?? []).forEach((s: { build_id: string; prompt_count: number }) => { m[s.build_id] = (m[s.build_id] ?? 0) + (s.prompt_count ?? 0); });
      setPrompts(m);
    });
  }, [ids]);
  const stage = (n: number) => (n >= 100 ? 4 : n >= 50 ? 3 : n >= 20 ? 2 : n >= 5 ? 1 : 0);
  const order = useMemo(() => [...hands].sort((a, b) => Number(b.owner) - Number(a.owner) || a.id.localeCompare(b.id)), [hands]);
  const { houses, slips, step } = useMemo(() => plan(order.map((h) => h.id), yard.length), [order, yard.length]);
  const litKey = hands.filter((h) => h.live).map((h) => h.id).join(), busyKey = yard.map((v) => v.onDeck).join();
  const cells = useMemo(() => draw(name, houses, new Set(litKey.split(',')), slips, yard.map((v) => stage(prompts[v.id] ?? 0)), yard.map((v) => v.onDeck > 0)),
    [name, houses, slips, prompts, litKey, busyKey]); // eslint-disable-line react-hooks/exhaustive-deps
  const tugs = useTugs([...hands.map((h) => h.id), ...launched.map((l) => l.builder_id)]);
  const slipOf = new Map(yard.map((v, i) => [v.id, i]));
  const atPier = hands.filter((h) => h.live && (!h.voyage || !slipOf.has(h.voyage)));

  const hand = (h: HarborHand, size = 40) => {
    const p = people(h.id);
    return (
      <Link key={h.id} href={p.handle ? `/u/${p.handle}` : '#'} className="ys-hand" title={`${p.name}, on deck`}>
        <span className="ys-face"><Avatar p={p} size={size} />{h.owner && <span className="hhand-cap" aria-label="Harbormaster">⚓</span>}</span>
        <span className="ys-tug"><TugSprite tug={tugs(h.id)} width={54} bob /></span>
      </Link>
    );
  };

  return (
    <section className="hscene yard" aria-label={`${name}: the crew, the shipyard and today’s launches`}>
      <svg viewBox={`0 0 ${W} ${H}`} preserveAspectRatio="xMidYMax slice" className="hscene-art" aria-hidden shapeRendering="crispEdges">
        {cells.map(([x, y, w, h, c], i) => <rect key={i} x={x} y={y} width={w} height={h} fill={c} />)}
      </svg>
      <div className="hscene-sign"><span>Harbor of</span><b>{name}</b></div>

      {/* the town: members away show faintly at their door; on deck, their windows are lit and they're down at the water */}
      {houses.map((hs) => {
        const h = hands.find((x) => x.id === hs.id)!;
        if (h.live) return null;
        const p = people(hs.id);
        return (
          <Link key={hs.id} href={p.handle ? `/u/${p.handle}` : '#'} className="ys-home" style={{ left: px(hs.x + 5.5), top: py(hs.base - 15) }} title={`${p.name}: away`}>
            <Avatar p={p} size={26} />
          </Link>
        );
      })}

      {/* the town pier: on deck, between Voyages */}
      {atPier.length > 0 && <div className="ys-pier" style={{ left: px(4), top: py(SHORE - 13) }}>{atPier.slice(0, 3).map((h) => hand(h, 34))}</div>}

      {/* the shipyard */}
      {yard.map((v, i) => {
        const crew = hands.filter((h) => h.live && h.voyage === v.id);
        return (
          <div key={v.id} className={`ys-slip ${v.onDeck ? 'busy' : ''}`} style={{ left: px(slips[i]), width: px(Math.max(24, step - 2)), top: py(SHORE - 2) }}>
            <div className="ys-crew">{crew.slice(0, 2).map((h) => hand(h, 30))}</div>
            <Link href={`/v/${v.id}`} className="ys-sign" title={`${v.title}: ${v.onDeck ? `${v.onDeck} on deck` : `quiet since ${ago(v.updated_at)}`} · Captain ${people(v.created_by).name}`}>
              <b>{v.title}</b>
              <span>{v.onDeck ? <><span className="live" /> {v.onDeck} working</> : ago(v.updated_at)}</span>
            </Link>
          </div>
        );
      })}
      {yard.length === 0 && <p className="hscene-empty" style={{ top: py(SHORE + 4) }}>The shipyard is empty. Start a New Voyage from Build (3) and its slipway goes up here.</p>}

      {/* the bay: today's launches */}
      <div className="ys-bay" style={{ top: py(SHORE + 26) }}>
        {launched.length === 0 ? <p className="ys-bay-empty">Nothing launched in the last day. Launches sail out here for 24 hours.</p>
          : launched.slice(0, 8).map((l, k) => {
            const ship = shipFor(l.kind === 'link' ? null : l.lines ?? null);
            return (
              <Link key={l.id} href={`/a/${l.id}`} className="ys-ship" style={{ left: `${4 + ((k * 23 + HASH(l.id) * 14) % 80)}%`, top: `${(k % 3) * 26 + HASH(l.id + 'y') * 6}%`, animationDelay: `${-k * 3.1}s` }}
                title={`${l.title}, launched ${ago(l.created_at)} by ${people(l.builder_id).name}`}>
                <Livery tug={tugs(l.builder_id)} small>
                  {/* eslint-disable-next-line @next/next/no-img-element */}
                  <img src={`/art/fleet/${ship.file}.svg`} alt="" />
                </Livery>
                <span className="ys-ship-tag">{l.title} <i>{ago(l.created_at)}</i></span>
              </Link>
            );
          })}
      </div>
    </section>
  );
}
