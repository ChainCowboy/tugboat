'use client';
/**
 * The Boardwalk: a wooden pier under the Just Shipped sea, with a booth for every game your crews made.
 * Each booth runs its game in miniature (attract mode: no sound, no input) once it scrolls into view, and stops
 * when it scrolls away. The chalkboard has the score to beat; the ticket takes you to play.
 */
import Link from 'next/link';
import { useEffect, useRef, useState } from 'react';
import { sb, configured } from '@/lib/supabase';
import { withSdk } from './SeaTrial';
import { useForkGame } from './ForkGame';
import { Avatar, ago, usePeople, useTick } from './ui';

export type ArcadeGame = {
  kind: 'a' | 'p'; id: string; title: string; builder_id: string; build_id: string | null; session_id: string | null; updated_at: string;
  edits: number; runs: number; players: number; playing_now: number; best: number | null; best_user: string | null; lower_is_better: boolean; multiplayer: boolean;
};

const fmt = (n: number | null, lower: boolean) => (n == null ? null : lower ? `${Math.round(Number(n) * 10) / 10}s` : Math.round(Number(n)).toLocaleString());
const nice = (t: string) => t.replace(/\.html?$/i, '').replace(/[-_]+/g, ' ').replace(/\b\w/g, (c) => c.toUpperCase());
const AWNINGS = ['#e0533f', '#1b679a', '#24744a', '#c8921f', '#a83a52', '#6b4fbb'];
const awning = (id: string) => AWNINGS[[...id].reduce((h, c) => (h * 31 + c.charCodeAt(0)) >>> 0, 5) % AWNINGS.length];

export function useArcade(limit = 24) {
  const [games, setGames] = useState<ArcadeGame[] | null>(null);
  const [tick, setTick] = useState(0);
  useTick(30000);
  useEffect(() => {
    if (!configured) return;
    sb().rpc('arcade_games', { p_limit: limit }).then(({ data, error }) => setGames(error ? [] : ((data as ArcadeGame[]) ?? [])));
  }, [limit, tick]);
  useEffect(() => { const t = setInterval(() => document.visibilityState === 'visible' && setTick((n) => n + 1), 20000); return () => clearInterval(t); }, []);
  return games;
}

/** Attract mode: an autopilot that starts the game and keeps pressing keys (and restarts after game over), so the
 *  booth shows real play, not a title screen. Only in previews; the real game never gets it. */
const AUTOPILOT = `<script>(function(){var ks=['ArrowLeft','ArrowRight','ArrowUp','ArrowDown',' ','ArrowLeft','ArrowRight',' ','1','5','9'];
function k(t,key){var e=new KeyboardEvent(t,{key:key,bubbles:true});window.dispatchEvent(e);document.dispatchEvent(e)}
function go(){var key=ks[(Math.random()*ks.length)|0];k('keydown',key);setTimeout(function(){k('keyup',key)},90+Math.random()*260);setTimeout(go,180+Math.random()*380)}
setTimeout(function(){k('keydown',' ');setTimeout(function(){k('keyup',' ')},60);setTimeout(go,300)},350)})();</script>`;
function attract(html: string) {
  const i = html.toLowerCase().lastIndexOf('</body>');
  return i >= 0 ? html.slice(0, i) + AUTOPILOT + html.slice(i) : html + AUTOPILOT;
}

/** The game running small, as a preview: loads when the booth is on screen, stops when it isn't. */
export function MiniScreen({ g }: { g: Pick<ArcadeGame, "kind" | "id" | "title"> }) {
  const box = useRef<HTMLDivElement>(null);
  const [seen, setSeen] = useState(false);
  const [html, setHtml] = useState<string | null>(null);
  const still = typeof window !== 'undefined' && window.matchMedia?.('(prefers-reduced-motion: reduce)').matches;
  useEffect(() => {
    const el = box.current; if (!el || still) return;
    const io = new IntersectionObserver(([e]) => setSeen(e.isIntersecting), { rootMargin: '80px' });
    io.observe(el); return () => io.disconnect();
  }, [still]);
  useEffect(() => {
    if (!seen || html !== null) return;
    const q = g.kind === 'a' ? sb().from('artifacts').select('content').eq('id', g.id) : sb().from('published').select('content').eq('id', g.id);
    q.maybeSingle().then(({ data }) => setHtml((data as { content?: string } | null)?.content ?? ''));
  }, [seen, html, g.kind, g.id]);
  return (
    <div className="booth-screen" ref={box} aria-hidden>
      {seen && html ? (
        <iframe title="" tabIndex={-1} sandbox="allow-scripts" srcDoc={attract(withSdk(html))} loading="lazy" />
      ) : (
        <span className="booth-idle">{nice(g.title).slice(0, 1)}</span>
      )}
      <span className="booth-glass" />
    </div>
  );
}

function Booth({ g, who }: { g: ArcadeGame; who: ReturnType<typeof usePeople> }) {
  const maker = who(g.builder_id);
  const fork = useForkGame();
  const [forks, setForks] = useState(0);
  useEffect(() => { if (configured) sb().rpc('game_forks', { p_kind: g.kind, p_id: g.id }).then(({ data }) => setForks(Number(data ?? 0))); }, [g.kind, g.id]);
  const champ = g.best_user ? who(g.best_user) : null;
  const best = fmt(g.best, g.lower_is_better);
  const href = `/play/${g.kind}/${g.id}`;
  return (
    <div className={`booth ${g.playing_now ? 'busy' : ''}`} style={{ ['--awn' as string]: awning(g.id) }}>
      <span className="booth-awning" aria-hidden />
      <Link href={href} className="booth-window" aria-label={`Play ${nice(g.title)}`}>
        <MiniScreen g={g} />
        <span className="booth-sign">{nice(g.title)}</span>
        <span className="booth-chalk">
          {g.playing_now ? <><i className="booth-dot" /> {g.playing_now} playing</>
            : best ? <>HI {best}{champ ? ` · ${champ.name.split(' ')[0]}` : ''}</>
            : 'be first on the board'}
        </span>
        <span className="booth-hover">▶ PLAY</span>
      </Link>
      <span className="booth-foot">
        <span className="booth-by" title={`${maker.name} · ${g.kind === 'p' ? 'launched' : 'still being built'} · ${ago(g.updated_at)}`}><Avatar p={maker} size={18} /> {maker.name.split(' ')[0]} · {g.kind === 'p' ? (g.edits > 1 ? `v${g.edits}` : 'launched') : g.edits > 1 ? `v${g.edits}` : 'new'}{g.multiplayer ? ' · 👥' : ''}</span>
        <Link href={href} className="booth-ticket">▶ Play</Link>
        <button className="booth-fork" onClick={() => fork(g.kind, g.id, nice(g.title))} title="Make your own version of this game">⑂{forks ? <span className="booth-forks"> {forks}</span> : null}</button>
      </span>
    </div>
  );
}

/** The Boardwalk: one long pier of booths. Lots of games scroll sideways (arrows, wheel, swipe). */
export default function Arcade({ games }: { games: ArcadeGame[] | null }) {
  const who = usePeople((games ?? []).flatMap((g) => [g.builder_id, g.best_user]));
  const row = useRef<HTMLDivElement>(null);
  const [edge, setEdge] = useState({ left: false, right: false });
  const measure = () => {
    const el = row.current; if (!el) return;
    setEdge({ left: el.scrollLeft > 4, right: el.scrollLeft + el.clientWidth < el.scrollWidth - 4 });
  };
  useEffect(() => {
    measure();
    const el = row.current; if (!el) return;
    const ro = new ResizeObserver(measure); ro.observe(el);
    return () => ro.disconnect();
  }, [games?.length]); // eslint-disable-line react-hooks/exhaustive-deps
  if (!games || !games.length) return null;
  const now = games.reduce((n, g) => n + g.playing_now, 0);
  const slide = (d: number) => row.current?.scrollBy({ left: d * (row.current.clientWidth - 120), behavior: 'smooth' });
  return (
    <section className="band arcade" id="boardwalk">
      <div className="band-row">
        <h2 className="band-h" data-flag="vessels">The Boardwalk</h2>
        <span className="lbl">{now ? <><span className="live" /> {now} playing now · </> : null}{games.length} {games.length === 1 ? 'game' : 'games'} your crews made. Play one, then tell the captain what to fix.</span>
      </div>
      <div className={`pier ${edge.left ? 'more-left' : ''} ${edge.right ? 'more-right' : ''}`}>
        <span className="pier-lights" aria-hidden />
        <div className="booths" ref={row} onScroll={measure}>
          {games.map((g) => <Booth key={`${g.kind}${g.id}`} g={g} who={who} />)}
          {Array.from({ length: Math.max(0, 4 - games.length) }, (_, i) => (
            <Link key={`open${i}`} href="/build" className="booth open">
              <span className="booth-awning" aria-hidden />
              <span className="booth-window">
                <span className="booth-screen"><span className="booth-idle">?</span></span>
                <span className="booth-sign">Your game here</span>
                <span className="booth-chalk">booth for rent</span>
              </span>
              <span className="booth-foot"><span className="booth-by">Pick a starter, or your own idea</span><span className="booth-ticket">+ Build</span></span>
            </Link>
          ))}
        </div>
        {edge.left && <button className="pier-arrow l" onClick={() => slide(-1)} aria-label="Earlier games">◀</button>}
        {edge.right && <button className="pier-arrow r" onClick={() => slide(1)} aria-label="More games">▶</button>}
        <span className="pier-posts" aria-hidden />
      </div>
      <span className="pier-water" aria-hidden />
    </section>
  );
}
