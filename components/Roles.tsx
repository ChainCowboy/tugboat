'use client';
/**
 * The ship's roles. Everyone on a Voyage holds one of these at a time; this is the one place that says what
 * each is for, so the room, the joining moments and the Spotter seat all tell the same story.
 */
export type RoleKey = 'captain' | 'helm' | 'crew' | 'spotter' | 'passenger' | 'mate';

export const ROLES: { key: RoleKey; icon: string; name: string; one: string; does: string[]; how: string }[] = [
  { key: 'captain', icon: '🧭', name: 'Captain', one: 'Owns the Voyage and sets its course.',
    does: ['Starts the Voyage and decides what it’s for', 'Publishes the Voyage Map and chooses which prompts it shows', 'Launches Vessels for the whole crew to see'],
    how: 'Whoever starts the Voyage is its Captain.' },
  { key: 'helm', icon: '⚓', name: 'At the helm', one: 'The one person steering right now: their Claude streams into the room.',
    does: ['Prompts Claude while everyone watches live', 'Passes the helm to a crewmate when it’s their turn', 'Gets nudged when the crew sees something'],
    how: 'Any crewmate can take the helm (G) when it’s free.' },
  { key: 'crew', icon: '🪢', name: 'Crew', one: 'Builders on this Voyage. Any of them can take a turn at the helm.',
    does: ['Take the helm and build', 'Nudge whoever’s steering', 'Launch the Vessels they make'],
    how: 'Join the crew (J) on any Voyage you can see.' },
  { key: 'spotter', icon: '🔭', name: 'Spotter', one: 'Watches the water so the helm can keep its eyes on the work.',
    does: ['Pin good ideas so they don’t scroll away (I)', 'Flag a reply that looks wrong: it shows as rough water on the map (Q)', 'Keep the log and the to-do list (W)', 'Nudge whoever’s at the helm (Y)'],
    how: 'Take the Spotter seat (O). Leave it the same way.' },
  { key: 'passenger', icon: '🎟', name: 'Passenger', one: 'Along for the ride: watching, learning, suggesting.',
    does: ['Watch the Voyage live or in Replay', 'Suggest the next prompt for the crew to use', 'Fork it into a sister ship of your own (X)'],
    how: 'Anyone who opens a Voyage they can see is aboard as a Passenger.' },
  { key: 'mate', icon: '🦜', name: 'First Mate', one: 'Claude, keeping the ship’s log so nobody has to.',
    does: ['Writes the catch-up pack for anyone joining late', 'Keeps a Captain sailing solo company', 'Points you to a teammate who’s online'],
    how: 'Always aboard. You don’t have to do anything.' },
];

/** One role, opened when you take it (the Spotter seat), or from the list below. */
export function RoleCard({ role, close, back }: { role: RoleKey; close: () => void; back?: () => void }) {
  const r = ROLES.find((x) => x.key === role)!;
  return (
    <div className="role-card">
      <div className="role-badge" aria-hidden>{r.icon}</div>
      <span className="lbl">Your role</span>
      <h3>{r.name}</h3>
      <p className="role-one">{r.one}</p>
      <ul className="role-does">{r.does.map((d) => <li key={d}>{d}</li>)}</ul>
      <p className="note">{r.how}</p>
      <div className="row" style={{ justifyContent: 'flex-end', gap: 8 }}>
        {back && <button className="btn" onClick={back} data-key="a">All roles <kbd>A</kbd></button>}
        <button className="btn pri" onClick={close} autoFocus>Got it! <kbd>Esc</kbd></button>
      </div>
    </div>
  );
}

/** Every role on the ship, with which one is yours. */
export function ShipsRoles({ mine, close, open }: { mine: RoleKey[]; close: () => void; open: (r: RoleKey) => void }) {
  return (
    <div className="roles-all">
      <span className="lbl">Who does what aboard</span>
      <h3>The ship’s roles</h3>
      <div className="roles-grid">
        {ROLES.map((r, i) => (
          <button key={r.key} className={`role-tile ${mine.includes(r.key) ? 'mine' : ''}`} onClick={() => open(r.key)} data-key={String(i + 1)}>
            <span className="role-tile-icon" aria-hidden>{r.icon}</span>
            <span className="role-tile-name">{r.name}{mine.includes(r.key) && <em> · you</em>} <kbd>{i + 1}</kbd></span>
            <span className="role-tile-one">{r.one}</span>
          </button>
        ))}
      </div>
      <div className="row" style={{ justifyContent: 'flex-end' }}><button className="btn pri" onClick={close} autoFocus>Got it! <kbd>Esc</kbd></button></div>
    </div>
  );
}
