/** The bigger the artifact, the bigger the ship. */
export const SHIPS = [
  { max: 30, file: 'dinghy', name: 'a dinghy' },
  { max: 100, file: 'sailboat', name: 'a sailboat' },
  { max: 300, file: 'tug', name: 'a tugboat' },
  { max: 800, file: 'ferry', name: 'a ferry' },
  { max: 2000, file: 'cargo', name: 'a container ship' },
  { max: Infinity, file: 'liner', name: 'an ocean liner' },
];
export function shipFor(lines?: number | null) {
  return SHIPS.find((x) => (lines ?? 60) < x.max)!; // links (no lines) sail as a sailboat
}

/** A released game sails by how many people have played it: the more players, the bigger the ship. */
const BY_PLAYERS = [1, 3, 6, 11, 26, Infinity];
export function shipForPlayers(players: number) {
  return SHIPS[BY_PLAYERS.findIndex((m) => players < m)];
}
