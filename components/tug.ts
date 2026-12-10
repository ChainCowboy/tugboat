/**
 * Your tug: the little boat that is you on Tugboat. A tug guides big ships in and out of port, the way a builder
 * guides Claude, so everyone's own craft is a tug, dressed the way they like. Its parts:
 *   model       the kind of tug (harbor, river, steam, icebreaker)
 *   hull/stripe/cabin  its paint
 *   flag        a 9x7 pixel flag you draw yourself
 *   figurehead  an ornament at the bow
 *   horn        the sound when you attach your tug or launch
 *   wake        how your stretch of a Voyage Map's route is drawn
 * Some parts come free, some are earned with pennants (they mean something precisely because money can't buy
 * them), and some will be in the shop. Size still means what you built: Vessels keep their earned size and
 * just wear your colours and flag.
 */
export type Tug = {
  model: string; hull: string; stripe: string; cabin: string;
  flag: string[];            // 7 rows of 9 characters, each a key into FLAG_COLORS
  figurehead: string; horn: string; wake: string;
};
export type Unlock = { kind: 'free' } | { kind: 'earn'; badge: string; label: string } | { kind: 'shop'; price: string };
export type Part = { id: string; name: string; unlock: Unlock; note?: string };

export const FLAG_COLORS: Record<string, string> = {
  r: '#d9412f', y: '#f2c230', b: '#1b5fa0', w: '#ffffff', k: '#14202b', g: '#2e8a57', o: '#ef7d2b', p: '#7c3aed', s: '#86c9ea', n: '#8a5b2c',
};
export const PAINTS = ['#d9412f', '#1b5fa0', '#2e8a57', '#14304a', '#f2c230', '#ef7d2b', '#7c3aed', '#ffffff', '#14202b', '#8a5b2c', '#e7b6c8', '#86c9ea'];

export const MODELS: Part[] = [
  { id: 'harbor', name: 'Harbor tug', unlock: { kind: 'free' }, note: 'The classic: stout, high wheelhouse, tyre fenders all round.' },
  { id: 'river', name: 'River tug', unlock: { kind: 'free' }, note: 'Long and low, made for pushing barges up a river.' },
  { id: 'steam', name: 'Steam tug', unlock: { kind: 'earn', badge: 'regular', label: 'Regular: 10 legs' }, note: 'A tall funnel and a plume of steam. Old school.' },
  { id: 'ice', name: 'Icebreaker', unlock: { kind: 'shop', price: '$4' }, note: 'A reinforced bow for the coldest seas.' },
];
export const FIGUREHEADS: Part[] = [
  { id: 'none', name: 'None', unlock: { kind: 'free' } },
  { id: 'gull', name: 'Gull', unlock: { kind: 'free' } },
  { id: 'anchor', name: 'Crowned anchor', unlock: { kind: 'earn', badge: 'headliner', label: 'Headliner: 25 stars' } },
  { id: 'lantern', name: 'Lantern', unlock: { kind: 'earn', badge: 'hot-streak', label: 'Hot Streak: 5 days of launches' } },
  { id: 'spyglass', name: 'Gold spyglass', unlock: { kind: 'earn', badge: 'admirals-eye', label: 'Admiral’s Eye' } },
  { id: 'octopus', name: 'Octopus', unlock: { kind: 'shop', price: '$2' } },
];
export const HORNS: Part[] = [
  { id: 'classic', name: 'Tug horn', unlock: { kind: 'free' } },
  { id: 'bell', name: 'Ship’s bell', unlock: { kind: 'free' } },
  { id: 'whistle', name: 'Steam whistle', unlock: { kind: 'earn', badge: 'first-light', label: 'First Light: your first launch' } },
  { id: 'foghorn', name: 'Foghorn', unlock: { kind: 'earn', badge: 'harbor-pilot', label: 'Harbor Pilot: 10 sign-offs' } },
  { id: 'kazoo', name: 'Kazoo', unlock: { kind: 'shop', price: '$1' } },
];
export const WAKES: Part[] = [
  { id: 'dots', name: 'Dotted', unlock: { kind: 'free' } },
  { id: 'dashes', name: 'Dashed', unlock: { kind: 'free' } },
  { id: 'bubbles', name: 'Bubbles', unlock: { kind: 'earn', badge: 'wingman', label: 'Wingman: a suggestion used' } },
  { id: 'gold', name: 'Gold leaf', unlock: { kind: 'earn', badge: 'marquee', label: 'Marquee: a Vessel with 3 stars' } },
  { id: 'fire', name: 'Fire', unlock: { kind: 'shop', price: '$3' } },
];

/** Flag templates for the flag designer. */
const fill = (f: (x: number, y: number) => string) => Array.from({ length: 7 }, (_, y) => Array.from({ length: 9 }, (_, x) => f(x, y)).join(''));
export const FLAG_TEMPLATES: { id: string; name: string; make: (a: string, b: string, c: string) => string[] }[] = [
  { id: 'solid', name: 'Solid', make: (a) => fill(() => a) },
  { id: 'halves', name: 'Halves', make: (a, b) => fill((x) => (x < 5 ? a : b)) },
  { id: 'stripes', name: 'Stripes', make: (a, b) => fill((_, y) => (y % 2 ? b : a)) },
  { id: 'tricolor', name: 'Tricolour', make: (a, b, c) => fill((_, y) => (y < 2 ? a : y < 5 ? b : c)) },
  { id: 'quarters', name: 'Quarters', make: (a, b) => fill((x, y) => ((x < 5) === (y < 4) ? a : b)) },
  { id: 'cross', name: 'Cross', make: (a, b) => fill((x, y) => (x === 3 || y === 3 ? b : a)) },
  { id: 'saltire', name: 'Saltire', make: (a, b) => fill((x, y) => (Math.abs(x - y * 8 / 6) < 1.1 || Math.abs(x - (8 - y * 8 / 6)) < 1.1 ? b : a)) },
  { id: 'diagonal', name: 'Diagonal', make: (a, b) => fill((x, y) => (x > y * 9 / 7 ? a : b)) },
  { id: 'border', name: 'Border', make: (a, b) => fill((x, y) => (x === 0 || y === 0 || x === 8 || y === 6 ? b : a)) },
  { id: 'square', name: 'Centre square', make: (a, b) => fill((x, y) => (x >= 3 && x <= 5 && y >= 2 && y <= 4 ? b : a)) },
  { id: 'checks', name: 'Checks', make: (a, b) => fill((x, y) => ((Math.floor(x / 3) + Math.floor(y / 3)) % 2 ? b : a)) },
  { id: 'star', name: 'Star', make: (a, b) => fill((x, y) => ((x === 4 && y >= 1 && y <= 5) || (y === 3 && x >= 2 && x <= 6) || (Math.abs(x - 4) === 1 && Math.abs(y - 3) === 1) ? b : a)) },
];
export function randomFlag(): string[] {
  const keys = Object.keys(FLAG_COLORS);
  const pick = () => keys[Math.floor(Math.random() * keys.length)];
  let a = pick(), b = pick(), c = pick();
  while (b === a) b = pick();
  while (c === a || c === b) c = pick();
  return FLAG_TEMPLATES[Math.floor(Math.random() * FLAG_TEMPLATES.length)].make(a, b, c);
}

export const DEFAULT_TUG: Tug = {
  model: 'harbor', hull: '#d9412f', stripe: '#ffffff', cabin: '#f2c230',
  flag: FLAG_TEMPLATES[1].make('b', 'w', 'r'), figurehead: 'none', horn: 'classic', wake: 'dots',
};
/** A saved tug, with anything missing (or not yet unlocked) filled from the default. */
export function tugOf(raw: unknown): Tug {
  const t = (raw && typeof raw === 'object' ? raw : {}) as Partial<Tug>;
  const flag = Array.isArray(t.flag) && t.flag.length === 7 && t.flag.every((r) => typeof r === 'string' && r.length === 9) ? t.flag : DEFAULT_TUG.flag;
  return { ...DEFAULT_TUG, ...t, flag };
}
/** Whether someone has unlocked a part, given the pennants they fly. Shop parts aren't for sale yet. */
export function unlocked(p: Part, earned: Set<string>) {
  return p.unlock.kind === 'free' || (p.unlock.kind === 'earn' && earned.has(p.unlock.badge));
}

/** How a wake draws a route on the Voyage Map: [stroke dasharray, width, colour override]. */
export function wakeStyle(w: string): { dash: string; width: number; color?: string; cap: 'round' | 'butt' } {
  switch (w) {
    case 'dashes': return { dash: '10 8', width: 4.5, cap: 'butt' };
    case 'bubbles': return { dash: '0.1 16', width: 9, cap: 'round' };
    case 'gold': return { dash: '0.1 10', width: 6, color: '#d4a017', cap: 'round' };
    case 'fire': return { dash: '6 4', width: 5, color: '#ef7d2b', cap: 'round' };
    default: return { dash: '0.1 12', width: 5.5, cap: 'round' };
  }
}
