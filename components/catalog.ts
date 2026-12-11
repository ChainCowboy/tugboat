/** What the Chandlery sells. Prices are placeholders until payments are connected. */
import { FIGUREHEADS, HORNS, MODELS, WAKES } from './tug';

export type Item = { id: string; name: string; kind: 'livery' | 'part' | 'awning' | 'fireworks' | 'horn' | 'room' | 'bundle'; price: number; per?: 'month'; blurb: string; look?: string[]; icon?: string; players?: number };

const shopParts = [...MODELS, ...FIGUREHEADS, ...HORNS, ...WAKES].filter((p) => p.unlock.kind === 'shop');
export const PARTS: Item[] = shopParts.map((p) => ({
  id: `part-${p.id}`, name: p.name, kind: p.id === 'kazoo' ? 'horn' : 'part',
  price: Number((p.unlock as { price: string }).price.replace('$', '')), blurb: p.note ?? 'For your tug, in the dry dock.',
  icon: ({ ice: '🧊', octopus: '🐙', kazoo: '🎺', fire: '🔥' } as Record<string, string>)[p.id] ?? '⚓',
}));

export const LIVERIES: Item[] = [
  { id: 'livery-brass-navy', name: 'Brass & Navy', kind: 'livery', price: 3, blurb: 'A navy hull with brass trim, like an admiral’s launch.', look: ['#14304a', '#c8921f', '#ffffff'] },
  { id: 'livery-sunset', name: 'Sunset Stripe', kind: 'livery', price: 3, blurb: 'Orange to pink down the hull, for boats that work late.', look: ['#ef7d2b', '#e7b6c8', '#ffe36b'] },
  { id: 'livery-neon', name: 'Neon Night', kind: 'livery', price: 4, blurb: 'Black hull, glowing green and magenta trim.', look: ['#14202b', '#9ad67f', '#e05bd0'] },
];

export const AWNINGS: Item[] = [
  { id: 'awning-candy', name: 'Candy Stripe', kind: 'awning', price: 2, blurb: 'Pink and white for your game’s booth on the Boardwalk.', look: ['#e7608f', '#ffffff'] },
  { id: 'awning-gold', name: 'Gold Rush', kind: 'awning', price: 2, blurb: 'Gold and navy. Your booth looks like a casino on the pier.', look: ['#c8921f', '#14304a'] },
  { id: 'awning-rainbow', name: 'Rainbow', kind: 'awning', price: 3, blurb: 'Every colour, for the booth nobody can walk past.', look: ['#e0533f', '#f6c945', '#24744a', '#1b679a', '#6b4fbb'] },
  { id: 'awning-pirate', name: 'Jolly Roger', kind: 'awning', price: 2, blurb: 'Black and bone. Arr.', look: ['#14202b', '#f2e6cf'] },
];

export const FIREWORKS: Item[] = [
  { id: 'fx-rocket', name: 'Rocket Burst', kind: 'fireworks', price: 2, blurb: 'Fireworks over the harbor when your game launches, for everyone watching.', icon: '🎆' },
  { id: 'fx-lighthouse', name: 'Lighthouse Lasers', kind: 'fireworks', price: 3, blurb: 'The lighthouse sweeps the whole page in your colours on launch night.', icon: '🗼' },
  { id: 'fx-confetti', name: 'Confetti Cannon', kind: 'fireworks', price: 2, blurb: 'A cannon on your booth fires confetti whenever someone beats the high score.', icon: '🎉' },
];

export const HORN_SOUNDS: Item[] = [
  { id: 'horn-cruise', name: 'Cruise Ship', kind: 'horn', price: 1, blurb: 'The big one. Rattles the windows of everyone on deck.', icon: '🛳' },
  { id: 'horn-goose', name: 'Goose', kind: 'horn', price: 1, blurb: 'Honk. Your crew will hate it. You will love it.', icon: '🪿' },
];

/** Multiplayer room sizes, per game. Dinghy is free. */
export const ROOMS: Item[] = [
  { id: 'room-dinghy', name: 'Dinghy', kind: 'room', price: 0, blurb: 'Up to 4 players in a room. Free for every game.', players: 4, icon: '🛶' },
  { id: 'room-ferry', name: 'Ferry', kind: 'room', price: 5, per: 'month', blurb: 'Up to 12 players in a room, twice the message rate. Game nights with the whole crew.', players: 12, icon: '⛴' },
  { id: 'room-liner', name: 'Ocean Liner', kind: 'room', price: 15, per: 'month', blurb: 'Up to 50 players, saved game state between sessions, season leaderboards.', players: 50, icon: '🛳' },
  { id: 'room-armada', name: 'Armada', kind: 'room', price: 40, per: 'month', blurb: 'Up to 200 players, for launch nights, jams and company game days.', players: 200, icon: '⚓' },
];
export const FREE_ROOM = 4;

export const BUNDLES: Item[] = [
  { id: 'bundle-captain', name: 'Captain’s Kit', kind: 'bundle', price: 9, blurb: 'Every livery, awning and horn in the Chandlery today, plus one fireworks show.', icon: '🎁' },
];
