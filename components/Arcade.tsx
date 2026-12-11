'use client';
import Link from 'next/link';
import { useEffect, useState } from 'react';
import { sb, configured } from '@/lib/supabase';
import { Avatar, ago, usePeople, useTick } from './ui';

export type ArcadeGame = {
  kind: 'a' | 'p'; id: string; title: string; builder_id: string; build_id: string | null; session_id: string | null; updated_at: string;
  edits: number; runs: number; players: number; playing_now: number; best: number | null; best_user: string | null; lower_is_better: boolean; multiplayer: boolean;
};

const fmt = (n: number | null, lower: boolean) => (n == null ? null : lower ? `${Math.round(n * 10) / 10}s` : Math.round(Number(n)).toLocaleString());
const nice = (t: string) => t.replace(/\.html?$/i, '').replace(/[-_]+/g, ' ').replace(/\b\w/g, (c) => c.toUpperCase());

export function useArcade(limit = 24) {
  const [games, setGames] = useState<ArcadeGame[] | null>(null);
  const [tick, setTick] = useState(0);
  useTick(30000);
  useEffect(() => {
    if (!configured) return;
    sb().rpc('arcade_games', { p_limit: limit }).then(({ data, error }) => setGames(error ? [] : ((data as ArcadeGame[]) ?? [])));
  }, [limit, tick]);
  // fresh "playing now" every 20 seconds while the page is open
  useEffect(() => { const t = setInterval(() => document.visibilityState === 'visible' && setTick((n) => n + 1), 20000); return () => clearInterval(t); }, []);
  return games;
}

/** A cabinet in the Arcade: the game, who made it, who's on it now, the score to beat. */
export function Cabinet({ g, who }: { g: ArcadeGame; who: ReturnType<typeof usePeople> }) {
  const maker = who(g.builder_id);
  const champ = g.best_user ? who(g.best_user) : null;
  const best = fmt(g.best, g.lower_is_better);
  return (
    <Link href={`/play/${g.kind}/${g.id}`} className={`cabinet ${g.playing_now ? 'hot' : ''}`}>
      <span className="cab-marquee">
        <span className="cab-badge">{g.kind === 'p' ? 'Launched' : 'In the shipyard'}</span>
        {g.multiplayer && <span className="cab-badge mp">Multiplayer</span>}
      </span>
      <span className="cab-title">{nice(g.title)}</span>
      <span className="cab-by"><Avatar p={maker} size={18} /> {maker.name.split(' ')[0]}{g.kind === 'a' && g.edits > 1 ? ` · v${g.edits}` : ''} · {ago(g.updated_at)}</span>
      <span className="cab-screen">
        {g.playing_now > 0
          ? <span className="cab-live"><i /> {g.playing_now} playing now</span>
          : best ? <span className="cab-hi">HI {best}{champ ? ` · ${champ.name.split(' ')[0]}` : ''}</span>
          : <span className="cab-hi dim">{g.runs ? `${g.runs} runs` : 'No runs yet'}</span>}
      </span>
      <span className="cab-play">▶ PLAY</span>
    </Link>
  );
}

/** The Arcade band on the front page: what your crews are building, ready to play. */
export default function Arcade({ games, compact = false }: { games: ArcadeGame[] | null; compact?: boolean }) {
  const who = usePeople((games ?? []).flatMap((g) => [g.builder_id, g.best_user]));
  if (!games) return <section className="band arcade"><p className="mute">Warming up the arcade…</p></section>;
  if (!games.length) return null;
  const now = games.reduce((n, g) => n + g.playing_now, 0);
  return (
    <section className="band arcade" id="arcade">
      <div className="arcade-head">
        <h2 className="band-h" data-flag="vessels">The Arcade</h2>
        <span className="lbl">{now ? <><span className="live" /> {now} playing now · </> : null}{games.length} games from your crews</span>
      </div>
      <div className="cabinets">
        {(compact ? games.slice(0, 8) : games).map((g) => <Cabinet key={`${g.kind}${g.id}`} g={g} who={who} />)}
      </div>
    </section>
  );
}
