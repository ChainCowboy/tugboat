'use client';
import { useState } from 'react';
import { useUI } from './ui';

/** What every recipe tells Claude about Tugboat, so the game reports scores and can be multiplayer from the first prompt. */
const TUGBOAT_API =
  'It runs inside Tugboat, which provides window.Tugboat; there is no server to write. ' +
  'Report to Tugboat: Tugboat.score(points) whenever your score changes (Tugboat.score(secs, { lowerIsBetter: true }) for times), Tugboat.died("where and why") when you lose a life, Tugboat.over(finalScore) when a game ends. ' +
  'Multiplayer with Tugboat rooms: const room = Tugboat.room(); room.on("players", list => …) gives [{ id, name, color, host }] on join and leave; room.me is you; ' +
  'room.isHost() is true on exactly one player, who runs the shared logic (rounds, timers, scoring) and sends results with room.send(type, data); others receive room.on(type, (data, from) => …); ' +
  'room.setState(obj) shares your own position or move up to 20 times a second, received with room.on("state", (state, from) => …); keep messages under 8 KB. ' +
  'Each player appears in their own color with their name. It must still work alone, with simple bots if it needs opponents. One self-contained HTML file, no external libraries. ' +
  'Publish each playable version to Tugboat with the Tugboat connector.';

export type Recipe = { id: string; name: string; tag: string; players: string; blurb: string; prompt: string };

export const RECIPES: Recipe[] = [
  {
    id: 'harbor-tag', name: 'Harbor Tag', tag: 'Chase', players: '2–8 players · 60s rounds',
    blurb: 'Tugboats in a harbor. Whoever holds the foghorn is it. Tag someone to pass it on.',
    prompt:
      'Build "Harbor Tag", a multiplayer party game. Tugboats drift around a small top-down 8-bit harbor with docks and buoys. One tug holds the FOGHORN and is "it"; touching another tug passes it, with a 1-second no-tag-backs grace. ' +
      'Rounds last 60 seconds; your score is seconds spent WITHOUT the foghorn. Big countdown, live scoreboard, a "HONK!" splash and sound on every tag, a 5-second results screen, then the next round. ' +
      'Arrow keys or WASD, drag-to-steer on touch; tugs accelerate and drift a little. The host referees: rounds, timer, tags and scores. Alone, add two bot tugs. ',
  },
  {
    id: 'cannon-cove', name: 'Cannon Cove', tag: 'Artillery', players: '2–4 players · turns',
    blurb: 'Pirate ships on rolling waves take turns lobbing cannonballs. Wind changes every turn.',
    prompt:
      'Build "Cannon Cove", a turn-based multiplayer artillery game. Each player has a little 8-bit pirate ship bobbing on a side-view sea with islands in between. ' +
      'On your turn, drag back from your ship to aim (angle and power, with a dotted arc preview); the cannonball flies with gravity and a WIND that changes every turn (show an arrow and strength). ' +
      'Hits knock 1 of 3 hearts off; islands block shots and crumble a little where hit. Last ship floating wins the round; score is rounds won. ' +
      'The host decides turn order, wind, and whether shots hit, and sends each shot so every screen replays the same arc. Alone, play against a bot that aims a bit off. ',
  },
  {
    id: 'lighthouse-quiz', name: 'Lighthouse Quiz', tag: 'Party trivia', players: '2–10 players · 10 questions',
    blurb: 'Quick-fire trivia with a lighthouse beam that sweeps to whoever buzzes in first.',
    prompt:
      'Build "Lighthouse Quiz", a multiplayer trivia party game. A cozy night harbor scene with a lighthouse whose beam sweeps to the player who answers first. ' +
      'Ten multiple-choice questions per game from a built-in bank of at least 60 fun general-knowledge questions; 12 seconds each. Faster correct answers score more (1000 down to 200); wrong answers score 0. ' +
      'After each question show everyone\'s pick and a mini leaderboard; at the end, a podium. Each player can pick a question category before the game starts. ' +
      'The host picks the questions, runs the timer, scores the answers and sends results; everyone answers with room.send("answer", …). Alone, play against two bot crewmates who answer at random speeds. ',
  },
];

export const recipePrompt = (r: Recipe) => r.prompt + TUGBOAT_API;

/** Starter games: one click copies a prompt that builds a Tugboat-ready, multiplayer game. */
export function StarterGames({ title = 'Start with a game', note }: { title?: string; note?: string }) {
  const { toast } = useUI();
  const [copied, setCopied] = useState<string | null>(null);
  const copy = async (r: Recipe) => {
    try { await navigator.clipboard.writeText(recipePrompt(r)); setCopied(r.id); toast(`Copied the ${r.name} prompt. Paste it into Claude, with the Tugboat connector on.`); }
    catch { toast('Couldn’t copy'); }
  };
  return (
    <section className="band recipes">
      <h2 className="band-h" data-flag="vessels">{title}</h2>
      <p className="mute" style={{ margin: '0 0 12px' }}>{note ?? 'Each one is a single prompt that builds a multiplayer game, ready for sea trials. Copy it, paste it into Claude (with the Tugboat connector on), and press ▶ Play when it lands.'}</p>
      <div className="recipe-grid">
        {RECIPES.map((r) => (
          <div key={r.id} className={`recipe r-${r.id}`}>
            <span className="recipe-tag">{r.tag}</span>
            <h3>{r.name}</h3>
            <p>{r.blurb}</p>
            <span className="lbl">{r.players}</span>
            <button className="btn play" onClick={() => copy(r)}>{copied === r.id ? '✓ Copied' : 'Copy the prompt'}</button>
          </div>
        ))}
      </div>
    </section>
  );
}
