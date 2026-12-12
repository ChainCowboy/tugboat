/**
 * What's New: the ship's log of everything substantive that changed on Tugboat, newest first.
 * Add an entry at the top whenever something users would notice ships. Keep it in plain words, about what they can
 * now do, not how it was built. `id` must be unique and never change (it's how "new since your last visit" works).
 */
export type Tag = 'games' | 'watch' | 'build' | 'crew' | 'tug' | 'look' | 'helper';

export type LogEntry = {
  id: string;
  date: string; // YYYY-MM-DD
  title: string;
  blurb: string;
  tag: Tag;
  bullets?: string[];
  try?: { label: string; href: string };
  big?: boolean; // a headline release: shown larger
};

export const TAGS: Record<Tag, { label: string; icon: string }> = {
  games: { label: 'Games', icon: '🕹️' },
  watch: { label: 'Watching', icon: '🔭' },
  build: { label: 'Building', icon: '🛠️' },
  crew: { label: 'Crew', icon: '🧭' },
  tug: { label: 'Your tug', icon: '⛴️' },
  look: { label: 'Look & feel', icon: '🎨' },
  helper: { label: 'Mac helper', icon: '🖥️' },
};

export const LOG: LogEntry[] = [
  {
    id: '2026-12-12-claude-connector', date: '2026-12-12', tag: 'build', big: true,
    title: 'Build in Claude, launch on Tugboat: no Mac app needed',
    blurb: 'Tugboat is now a connector you add to Claude. Build your game in Claude as usual, on any computer, and ask Claude to put it on Tugboat: each version lands in your Voyage, ready for your crew to play.',
    bullets: [
      'Ask Claude what your crew wants fixed. When Claude uses a fix, that crewmate gets the credit',
      'Fork a game here, then tell Claude to open your fork and keep building',
      'Tell Claude when it’s ready, and it asks two crewmates who played it to sign off on the launch',
    ],
    try: { label: 'Connect Claude', href: '/build' },
  },
  {
    id: '2026-12-11-guests', date: '2026-12-11', tag: 'crew', big: true,
    title: 'Come aboard, no sign-up needed',
    blurb: 'Anyone can now look around, watch builds and play every game without an account. Sign in only when you want to build, join a crew or chat.',
  },
  {
    id: '2026-12-11-tug-onboarding', date: '2026-12-11', tag: 'helper', big: true,
    title: 'Meet your tug',
    blurb: 'New to Tugboat? The Build page now shows how the tug works: flip the switch and watch your Claude connect to the harbor. A three-step checklist ticks itself off as you install the tug, attach it and send your first prompt.',
    bullets: ['An ON AIR light in the top bar always tells you whether your Claude is live; click it to detach'],
    try: { label: 'See how it works', href: '/build' },
  },
  {
    id: '2026-12-11-profile-photo', date: '2026-12-11', tag: 'crew',
    title: 'Pick your profile picture',
    blurb: 'Upload a photo or choose a pixel portrait from Edit profile.',
  },
  {
    id: '2026-12-11-tonight', date: '2026-12-11', tag: 'games', big: true,
    title: 'Tonight on the Boardwalk',
    blurb: 'Pick a game and a time, and everyone plays it together. The front page counts down, shows who’s coming and adds it to your calendar. When it starts, the room fits 50 players, on the house.',
    try: { label: 'Plan a night', href: '/' },
  },
  {
    id: '2026-12-11-ships-bell', date: '2026-12-11', tag: 'crew',
    title: 'The ship’s bell',
    blurb: 'When someone you follow launches a game, the bell rings (ding-ding, ding-ding) and a card drops in so you can play it right away.',
  },
  {
    id: '2026-12-11-credits', date: '2026-12-11', tag: 'games',
    title: 'You’re in the credits',
    blurb: 'Tested a game while it was being built? When it launches, the Crow’s Nest tells you you’re in its credits.',
  },
  {
    id: '2026-12-11-welcome-back', date: '2026-12-11', tag: 'look',
    title: 'Welcome back',
    blurb: 'Been away a couple of days? The front page greets you with the biggest thing that’s new since your last visit.',
  },
  {
    id: '2026-12-11-rename-voyage', date: '2026-12-11', tag: 'build',
    title: 'Rename a Voyage',
    blurb: 'Change a Voyage’s name right where you set its heading (press . on the Voyage page).',
  },
  {
    id: '2026-12-11-whats-new', date: '2026-12-11', tag: 'look',
    title: 'This page, and your say in it',
    blurb: 'A ship’s log of everything that changes on Tugboat. React to any change and leave a comment: it goes straight to the people building Tugboat. Press N from the front page to check in.',
  },
  {
    id: '2026-12-11-parade', date: '2026-12-11', tag: 'games', big: true,
    title: 'The launch parade',
    blurb: 'Just launched now sails the last 24 hours of launches past you, one ship at a time. Each one sails straight across, bobbing on the swell with its hull in the water, and leaves a wake of foam behind it. The more people have played, the bigger the ship: dinghy, sailboat, tug, ferry, cargo ship. Point at a ship to hold it; click to play.',
    bullets: ['A 24-hour line under the sea marks every launch; click a mark to send that ship out next', 'The more people play a game, the bigger its ship'],
    try: { label: 'Watch the parade', href: '/#launches' },
  },
  {
    id: '2026-12-11-booths-play', date: '2026-12-11', tag: 'games',
    title: 'Boardwalk booths play themselves',
    blurb: 'Every booth on the Boardwalk now shows its game actually being played, like a demo cabinet, and the game fills the booth.',
    try: { label: 'Walk the Boardwalk', href: '/#boardwalk' },
  },
  {
    id: '2026-12-11-faces', date: '2026-12-11', tag: 'crew',
    title: 'Faces on the leaderboards',
    blurb: 'Builders and Assists show everyone’s portrait next to their name.',
  },
  {
    id: '2026-12-11-github', date: '2026-12-11', tag: 'crew',
    title: 'Tugboat on your GitHub',
    blurb: 'Add your GitHub and X to your profile, and show your launched games on GitHub with a live card that updates as people play.',
    bullets: ['Your profile shows your GitHub stats', 'Every public game has a “▶ Play on Tugboat” badge for its repo'],
  },
  {
    id: '2026-12-11-chandlery', date: '2026-12-11', tag: 'tug',
    title: 'The Chandlery opens (window shopping only)',
    blurb: 'The harbor store: liveries and parts for your tug, booth awnings, launch fireworks and bigger multiplayer rooms. Nothing costs money yet; tell us what you’d buy.',
    try: { label: 'Browse the Chandlery', href: '/shop' },
  },
  {
    id: '2026-12-11-profiles', date: '2026-12-11', tag: 'crew',
    title: 'Profiles lead with your games',
    blurb: 'Launched games up front with how they’re doing (players, runs, time played, high score, forks, who’s playing right now), then games still in the shipyard, then everything else.',
  },
  {
    id: '2026-12-11-fork', date: '2026-12-11', tag: 'games',
    title: 'Fork any game',
    blurb: 'Like a game? Fork it from the Boardwalk and you get your own Voyage with a copy to remix. Booths count their forks.',
  },
  {
    id: '2026-12-11-launches', date: '2026-12-11', tag: 'games', big: true,
    title: 'Games get launched',
    blurb: 'A finished game is launched into the water: crew who actually played it sign off, and each launch is a version (v1, v2…) so a game can keep getting better.',
  },
  {
    id: '2026-12-11-boardwalk', date: '2026-12-11', tag: 'games', big: true,
    title: 'The Boardwalk',
    blurb: 'A long pier of striped booths, one per game, with string lights and the score to beat. Scroll sideways, press Play, or start your own from an empty booth.',
    try: { label: 'Walk the Boardwalk', href: '/#boardwalk' },
  },
  {
    id: '2026-12-11-multiplayer', date: '2026-12-11', tag: 'games', big: true,
    title: 'Multiplayer, built in',
    blurb: 'Games can be multiplayer with one line. Everyone who presses Play on the same game lands in the same live match. Starter recipes build a multiplayer game in one prompt.',
  },
  {
    id: '2026-12-11-sea-trials', date: '2026-12-11', tag: 'games', big: true,
    title: 'Sea trials: play it while it’s being built',
    blurb: 'Hit Play on a game that’s still in progress. Scores and crashes are reported automatically, there’s a shared high-score board, and your notes land in the captain’s chat as ready-to-use prompts. Testers get credits when it launches.',
  },
  {
    id: '2026-12-11-feed', date: '2026-12-11', tag: 'watch',
    title: 'A livelier feed',
    blurb: 'Prompts launch in with a wake, a tiny tug pulls Claude’s text while it writes, and answers dock with a splash.',
  },
  {
    id: '2026-12-11-refresh', date: '2026-12-11', tag: 'look',
    title: 'Never miss an update',
    blurb: 'When a new version of Tugboat goes live, open pages offer a refresh. They never reload on their own.',
  },
  {
    id: '2026-12-11-voyage-delete', date: '2026-12-11', tag: 'build',
    title: 'Delete a Voyage; Harbors as postcards',
    blurb: 'Clean up old Voyages from their header or the Harbor’s chart room. Your Harbors page is now a stack of little harbor postcards, with a tug bobbing for everyone on deck.',
    try: { label: 'See your Harbors', href: '/harbors' },
  },
  {
    id: '2026-12-11-helper-prompts', date: '2026-12-11', tag: 'helper',
    title: 'Prompts land every time',
    blurb: 'The Mac helper now catches prompts written as lists or Markdown, waits for prompts sent just before you switch away, and no longer mistakes a pasted picture for a send.',
  },
  {
    id: '2026-12-10-fast-lane', date: '2026-12-10', tag: 'watch',
    title: 'Watch in real time',
    blurb: 'Answers start streaming to viewers the moment Claude starts writing, and prompts queued while Claude is busy show up in order.',
  },
  {
    id: '2026-12-10-missions', date: '2026-12-10', tag: 'build',
    title: 'Run Voyages like projects',
    blurb: 'A Mission strip (goal, course, progress), a work board with owners and due dates, and the Crow’s Nest for everything that needs you.',
  },
  {
    id: '2026-12-10-dry-dock', date: '2026-12-10', tag: 'tug', big: true,
    title: 'Your own tug',
    blurb: 'The dry dock: pick a model, paint it, design your flag, add a figurehead and a horn. Your tug follows you everywhere and chugs beside your prompt while Claude works.',
  },
  {
    id: '2026-12-10-pennants', date: '2026-12-10', tag: 'crew',
    title: 'Pennants',
    blurb: 'Achievements you fly on your profile, from common to legendary, with your progress toward each one in the pennant locker.',
  },
  {
    id: '2026-12-10-harbor-town', date: '2026-12-10', tag: 'look',
    title: 'Harbors you can walk around',
    blurb: 'Each Harbor is drawn as an 8-bit harbor town: houses light up for who’s on deck, every Voyage has a slipway, and today’s launches sail out into the bay.',
  },
  {
    id: '2026-12-10-voyage-maps', date: '2026-12-10', tag: 'watch',
    title: 'Voyage Maps',
    blurb: 'Every Voyage leaves a chart: a dotted route through every prompt, with a compass rose, buoys and moored ships you can open.',
  },
  {
    id: '2026-12-10-nudges', date: '2026-12-10', tag: 'crew',
    title: 'Nudges and invites',
    blurb: 'Nudge crewmates to jump in (1–9, 0 for everyone), invite friends with the + button, and get asked to sign off launches.',
  },
  {
    id: '2026-12-10-email-sign-in', date: '2026-12-10', tag: 'crew',
    title: 'Sign in with any email',
    blurb: 'A one-time sign-in link, alongside Google.',
  },
  {
    id: '2026-12-09-crows-nest', date: '2026-12-09', tag: 'crew',
    title: 'The Crow’s Nest',
    blurb: 'Press K for the lookout: who’s on deck, what just launched, and everything waiting for you. Clear things with X.',
  },
  {
    id: '2026-12-09-tugboat-folder', date: '2026-12-09', tag: 'build',
    title: 'The Tugboat folder',
    blurb: 'Anything saved in ~/Tugboat on your Mac sails into your feed in full, so viewers see pages as pages.',
  },
  {
    id: '2026-12-09-harbor-theme', date: '2026-12-09', tag: 'look',
    title: 'All hands on deck',
    blurb: 'Tugboat becomes a harbor: Captains, crews, Harbors, Voyages, and launching what you build.',
  },
  {
    id: '2026-12-08-listen-along', date: '2026-12-08', tag: 'watch',
    title: 'Listen along',
    blurb: 'Viewers can hear what the builder is listening to on Spotify: same song, same spot.',
  },
  {
    id: '2026-12-08-live-typing', date: '2026-12-08', tag: 'helper', big: true,
    title: 'Go live from your Mac',
    blurb: 'The menu-bar helper streams your prompts and Claude’s replies as you type, about a second behind, and updates itself.',
  },
  {
    id: '2026-12-07-first-light', date: '2026-12-07', tag: 'watch', big: true,
    title: 'First light',
    blurb: 'Tugboat sets sail: watch your friends build with Claude, live.',
  },
];

export const LATEST = LOG[0]?.id ?? '';
const SEEN = 'tugboat.log.seen';

/** How many log entries are newer than the last one you saw (0 if you've never been here: everything counts as new, capped). */
export function unseenCount(): number {
  let seen: string | null = null;
  try { seen = localStorage.getItem(SEEN); } catch { /* storage off */ }
  if (!seen) return Math.min(LOG.length, 9);
  const i = LOG.findIndex((e) => e.id === seen);
  return i < 0 ? Math.min(LOG.length, 9) : i;
}
export function seenId(): string | null { try { return localStorage.getItem(SEEN); } catch { return null; } }
export function markSeen() { try { localStorage.setItem(SEEN, LATEST); } catch { /* storage off */ } }
