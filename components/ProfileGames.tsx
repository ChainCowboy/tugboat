'use client';
/**
 * A builder's games on their profile: launched games up front with how they're doing, then games still in the shipyard.
 */
import Link from 'next/link';
import { useEffect, useState } from 'react';
import { sb, configured } from '@/lib/supabase';
import { MiniScreen } from './Arcade';
import { useForkGame } from './ForkGame';
import { Avatar, ago, usePeople, useTick } from './ui';

export type ProfileGame = {
  shelf: 'released' | 'shipyard'; kind: 'a' | 'p'; id: string; title: string; file: string; build_id: string | null; session_id: string | null; updated_at: string;
  versions: number; edits: number; players: number; runs: number; playing_now: number; play_seconds: number;
  best: number | null; best_user: string | null; lower_is_better: boolean; forks: number; stars: number; multiplayer: boolean;
};

const nice = (t: string) => t.replace(/\.html?$/i, '').replace(/[-_]+/g, ' ').replace(/\b\w/g, (c) => c.toUpperCase());
const score = (n: number | null, lower: boolean) => (n == null ? '—' : lower ? `${Math.round(Number(n) * 10) / 10}s` : Math.round(Number(n)).toLocaleString());
const hours = (s: number) => (s < 3600 ? `${Math.max(1, Math.round(s / 60))}m` : `${(s / 3600).toFixed(s < 36000 ? 1 : 0)}h`);

export function useProfileGames(userId: string | null) {
  const [games, setGames] = useState<ProfileGame[] | null>(null);
  const [tick, setTick] = useState(0);
  useTick(30000);
  useEffect(() => {
    if (!configured || !userId) return;
    sb().rpc('profile_games', { p_user: userId }).then(({ data, error }) => setGames(error ? [] : ((data as ProfileGame[]) ?? [])));
  }, [userId, tick]);
  useEffect(() => { const t = setInterval(() => document.visibilityState === 'visible' && setTick((n) => n + 1), 30000); return () => clearInterval(t); }, []);
  return games;
}

function Released({ g, who }: { g: ProfileGame; who: ReturnType<typeof usePeople> }) {
  const champ = g.best_user ? who(g.best_user) : null;
  const fork = useForkGame();
  return (
    <article className="pg-rel">
      <Link href={`/play/p/${g.id}`} className="pg-screen" aria-label={`Play ${g.title}`}><MiniScreen g={g} /><span className="pg-play">▶ PLAY</span></Link>
      <div className="pg-body">
        <div className="pg-top">
          <Link href={`/a/${g.id}`} className="pg-title">{g.title}</Link>
          <span className="rel-badge">v{g.versions}</span>
          {g.multiplayer && <span className="pg-tag">👥 multiplayer</span>}
          {g.playing_now > 0 && <span className="pg-live"><i /> {g.playing_now} playing now</span>}
        </div>
        <span className="lbl">Launched {ago(g.updated_at)}{g.versions > 1 ? ` · ${g.versions} launches` : ''}</span>
        <dl className="pg-stats">
          <div><dt>Players</dt><dd>{g.players.toLocaleString()}</dd></div>
          <div><dt>Runs</dt><dd>{g.runs.toLocaleString()}</dd></div>
          <div><dt>Played</dt><dd>{g.play_seconds ? hours(g.play_seconds) : '—'}</dd></div>
          <div><dt>High score</dt><dd>{score(g.best, g.lower_is_better)}{champ && <span className="pg-champ"><Avatar p={champ} size={16} /> {champ.name.split(' ')[0]}</span>}</dd></div>
          <div><dt>Forks</dt><dd>{g.forks}</dd></div>
          <div><dt>Stars</dt><dd>★ {g.stars}</dd></div>
        </dl>
        <div className="pg-acts">
          <Link href={`/play/p/${g.id}`} className="btn play sm">▶ Play</Link>
          <Link href={`/a/${g.id}`} className="btn sm">Launch page</Link>
          <button className="btn sm ghost" onClick={() => fork('p', g.id, g.title)}>⑂ Fork</button>
        </div>
      </div>
    </article>
  );
}

function Yard({ g }: { g: ProfileGame }) {
  return (
    <article className="pg-yard">
      <Link href={`/play/a/${g.id}`} className="pg-screen sm" aria-label={`Play ${g.title}`}><MiniScreen g={g} /></Link>
      <div className="pg-body">
        <span className="pg-title sm">{nice(g.title)}</span>
        <span className="lbl">v{g.edits} · changed {ago(g.updated_at)}{g.multiplayer ? ' · 👥' : ''}</span>
        <span className="lbl">{g.players ? `Sea-trialed by ${g.players} · ${g.runs} run${g.runs === 1 ? '' : 's'}${g.best != null ? ` · best ${score(g.best, g.lower_is_better)}` : ''}` : 'No sea trials yet'}</span>
        <div className="pg-acts">
          <Link href={`/play/a/${g.id}`} className="btn play sm">▶ Play</Link>
          {g.build_id ? <Link href={`/v/${g.build_id}`} className="btn sm">Voyage</Link> : g.session_id && <Link href={`/s/${g.session_id}`} className="btn sm">Session</Link>}
        </div>
      </div>
    </article>
  );
}

/** The two game shelves on a profile. `isMe` shows the nudges for an empty shelf. */
export default function ProfileGames({ games, isMe, name }: { games: ProfileGame[] | null; isMe: boolean; name: string }) {
  const released = (games ?? []).filter((g) => g.shelf === 'released').sort((a, b) => b.players - a.players || b.updated_at.localeCompare(a.updated_at));
  const yard = (games ?? []).filter((g) => g.shelf === 'shipyard').sort((a, b) => b.updated_at.localeCompare(a.updated_at));
  const who = usePeople(released.map((g) => g.best_user));
  if (!games) return null;
  const totals = released.reduce((t, g) => ({ players: t.players + Number(g.players), runs: t.runs + Number(g.runs) }), { players: 0, runs: 0 });
  return (
    <>
      <section className="pg-shelf" id="releases">
        <div className="band-row">
          <h2 className="band-h" data-flag="vessels">Launched games</h2>
          <span className="lbl">{released.length ? `${released.length} launched · ${totals.players.toLocaleString()} players · ${totals.runs.toLocaleString()} runs` : ''}</span>
        </div>
        {released.length ? <div className="pg-rel-grid">{released.map((g) => <Released key={g.id} g={g} who={who} />)}</div>
          : <p className="note">{isMe ? 'Nothing launched yet. When two crewmates who played your game sign off, it’s launched here and on the Boardwalk.' : `${name} hasn’t launched a game yet.`}</p>}
      </section>
      <section className="pg-shelf">
        <div className="band-row">
          <h2 className="band-h" data-flag="voyages">In the shipyard</h2>
          <span className="lbl">{yard.length ? `${yard.length} game${yard.length === 1 ? '' : 's'} being built` : ''}</span>
        </div>
        {yard.length ? <div className="pg-yard-grid">{yard.map((g) => <Yard key={g.id} g={g} />)}</div>
          : <p className="note">{isMe ? <>No games being built. <Link href="/build">Start one</Link>: a starter game is one prompt away.</> : `Nothing in ${name}’s shipyard right now.`}</p>}
      </section>
    </>
  );
}
