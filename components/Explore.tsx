'use client';
/**
 * Explore: live streams as a centered, swipeable carousel. ← → browse, Enter drops you into the stream.
 * Below: top Captains, launched artifacts (popular or recent), and the leaderboard.
 */
import PixelHeadline from './PixelHeadline';
import { DriftingSky, HeroScene } from './HeroScene';
import { TAGLINE } from './tagline';
import Arcade, { useArcade } from './Arcade';
import { StarterGames } from './Recipes';
import Link from 'next/link';
import { useRouter } from 'next/navigation';
import { useCallback, useEffect, useRef, useState } from 'react';
import { sb, configured } from '@/lib/supabase';
import ShippedSea from './ShippedSea';
import { useLiveSessions, useSession, useTyping, type Session } from './data';
import RichText, { Inline } from './RichText';
import { sound } from './sound';
import { Livery, useTugs } from './TugSprite';
import { ago, Avatar, dur, NotConfigured, pad2, prettyModel, useKeys, useMe, usePeople, useTick } from './ui';

type BuildCard = { id: string; title: string; description: string | null; visibility: string; updated_at: string; build_members: { user_id: string }[] };
type Builder = { user_id: string; display_name: string; handle: string; published: number; stars: number };
type Assister = { user_id: string; display_name: string; handle: string; assists: number; points: number };
export type PublishedRow = {
  id: string; builder_id: string; title: string; kind: 'file' | 'link'; path: string | null; language: string | null;
  created_at: string; stars: { count: number }[]; lines?: number | null;
};

export { shipFor } from './ships';
import { shipFor } from './ships';

function LivePreview({ s }: { s: Session }) {
  const { prompts, artifacts } = useSession(s.id);
  const { draft, activity } = useTyping(s.id);
  const last = prompts.at(-1);
  return (
    <div className="pv-body">
      {last ? (
        <div className="pv-entry">
          <div className="p"><Inline text={last.held ? 'Private prompt' : last.text} /></div>
          {activity && last.status === 'working' && <div className="pv-activity">{activity}</div>}
          {last.response && <div className="r rich pv-reply"><RichText text={last.response.slice(-1200)} /></div>}
        </div>
      ) : (
        <div className="mute">Warming up: no prompts yet.</div>
      )}
      {(draft?.text || draft?.pasting) && (
        <div className="pv-typing"><span className="lbl">Typing</span> {draft.pasting ? 'Pasting…' : <Inline text={draft.text.slice(-220)} />}<span className="caret" /></div>
      )}
      <div className="pv-foot lbl">#{pad2(prompts.length)} prompts · {artifacts.length} artifacts</div>
    </div>
  );
}

function StreamCard({ s, crew, active, onOpen }: { s: Session; crew: string[]; active: boolean; onOpen: () => void }) {
  const person = usePeople([s.builder_id, ...crew]);
  const p = person(s.builder_id);
  return (
    <article className={`pv ${active ? 'on' : ''}`} onClick={onOpen} role="button" tabIndex={-1} aria-label={`${p.name}: ${s.title}. Press Enter to watch.`}>
      <header className="pv-head">
        {crew.length > 1 ? (
          <span className="stack">{crew.slice(0, 4).map((u) => <Avatar key={u} p={person(u)} size={32} />)}</span>
        ) : <Avatar p={p} size={36} />}
        <div style={{ minWidth: 0, flex: 1 }}>
          <div className="kicker"><span className="live" /> {crew.length > 1 ? `${crew.length} on deck` : 'On deck'} · {dur(s.started_at)} · {crew.length > 1 ? crew.map((u) => person(u).name.split(' ')[0]).join(' + ') : p.name}</div>
          <h2 className="pv-title">{s.title}</h2>
        </div>
      </header>
      <div className="pv-stats lbl">{s.wpm ?? '—'} wpm · {s.prompt_count} prompts · {prettyModel(s.model)}</div>
      {active ? <LivePreview s={s} /> : <div className="pv-body pv-dim" />}
      {active && <div className="pv-enter"><kbd>Enter</kbd> watch</div>}
    </article>
  );
}

export default function Explore() {
  useTick(30000);
  const router = useRouter();
  const pub = useLiveSessions('public');
  const priv = useLiveSessions('private'); // only the private ones you're in (aboard, your Crew, or invited)
  const live = pub && priv ? [...pub, ...priv].sort((a, b) => b.updated_at.localeCompare(a.updated_at)) : pub;
  const [builds, setBuilds] = useState<BuildCard[] | null>(null);
  const me = useMe();
  const [follows, setFollows] = useState<string[]>([]);
  useEffect(() => {
    if (me && configured) sb().from('follows').select('followee_id').eq('follower_id', me.id).then(({ data }) => setFollows((data ?? []).map((r) => r.followee_id)));
  }, [me]);
  const [i, setI] = useState(0);
  const games = useArcade(24);
  const track = useRef<HTMLDivElement>(null);
  const [builders, setBuilders] = useState<Builder[] | null>(null);
  const [assisters, setAssisters] = useState<Assister[] | null>(null);
  const [arts, setArts] = useState<PublishedRow[] | null>(null);
  // Releases for the sea: games, sized by how many have played them, and the other launches for the quiet shelf.
  type Launch = { id: string; builder_id: string; title: string; kind: 'file' | 'link'; path: string | null; lines: number | null; created_at: string; game: boolean; players: number; stars: number };
  const [launches, setLaunches] = useState<Launch[] | null>(null);
  useEffect(() => { if (configured) sb().rpc('recent_launches', { p_limit: 40 }).then(({ data, error }) => setLaunches(error ? null : ((data as Launch[]) ?? []))); }, []);
  const [sort, setSort] = useState<'popular' | 'recent'>('popular');
  // Published Voyage Maps: how other crews built things, newest first.
  const [maps, setMaps] = useState<{ build_id: string; title: string; captain: string; published_at: string; prompts: number }[]>([]);
  useEffect(() => { if (configured) sb().rpc('recent_voyage_maps', { p_limit: 8 }).then(({ data }) => setMaps(data ?? [])); }, []);
  const people = usePeople([...follows, ...(arts ?? []).map((a) => a.builder_id), ...(launches ?? []).map((l) => l.builder_id), ...(builders ?? []).map((b) => b.user_id), ...(builds ?? []).flatMap((b) => b.build_members.map((m) => m.user_id))]);

  const load = useCallback(async () => {
    const db = sb();
    const [b, a, p] = await Promise.all([
      db.rpc('leaderboard_builders'),
      db.rpc('leaderboard_assists'),
      db.from('published').select('id, builder_id, title, kind, path, language, lines, created_at, stars(count)').order('created_at', { ascending: false }).limit(60),
      db.from('builds').select('id, title, description, visibility, updated_at, build_members(user_id)').eq('status', 'open').order('updated_at', { ascending: false }).limit(9)
        .then((r) => setBuilds((r.data as unknown as BuildCard[]) ?? [])),
    ]);
    setBuilders((b.data as Builder[]) ?? []);
    setAssisters((a.data as Assister[]) ?? []);
    setArts((p.data as unknown as PublishedRow[]) ?? []);
  }, []);
  useEffect(() => { if (configured) load(); }, [load]);

  // One card per Voyage: crew on deck together share a card, and boarding opens the Voyage.
  const grouped = new Map<string, { s: Session; crew: string[] }>();
  for (const s of live ?? []) {
    const k = s.build_id ?? s.id;
    const g = grouped.get(k);
    if (g) { if (!g.crew.includes(s.builder_id)) g.crew.push(s.builder_id); } else grouped.set(k, { s, crew: [s.builder_id] });
  }
  const cards = [...grouped.values()];
  const list = cards.map((c) => c.s);
  const href = (s: Session) => (s.build_id ? `/v/${s.build_id}` : `/s/${s.id}`);
  const idx = Math.min(i, Math.max(0, list.length - 1));
  const go = (n: number) => {
    if (!list.length) return;
    const next = (n + list.length) % list.length;
    if (next !== idx) sound.tick();
    setI(next);
    track.current?.children[next]?.scrollIntoView({ behavior: 'smooth', inline: 'center', block: 'nearest' });
  };
  // Keep the highlighted card in sync when someone swipes with a trackpad or finger.
  const onScroll = () => {
    const el = track.current;
    if (!el) return;
    const mid = el.scrollLeft + el.clientWidth / 2;
    let best = 0, dist = Infinity;
    Array.from(el.children).forEach((c, k) => {
      const h = c as HTMLElement;
      const d = Math.abs(h.offsetLeft + h.offsetWidth / 2 - mid);
      if (d < dist) { dist = d; best = k; }
    });
    if (best !== idx) { sound.tick(); setI(best); }
  };
  useKeys(
    {
      ArrowRight: () => go(idx + 1),
      ArrowLeft: () => go(idx - 1),
      Enter: () => list[idx] && router.push(href(list[idx])),
      p: () => setSort('popular'),
      r: () => setSort('recent'),
    },
    [list, idx],
  );

  if (!configured) return <NotConfigured />;
  const starCount = (a: PublishedRow) => a.stars?.[0]?.count ?? 0;
  const shown = [...(arts ?? [])].sort((x, y) => (sort === 'popular' ? starCount(y) - starCount(x) : 0) || y.created_at.localeCompare(x.created_at)).slice(0, 12);

  return (
    <main className="explore">
      <section className="hero">
        <DriftingSky />
        <div>
          <p className="kicker">{(() => {
            const playing = (games ?? []).reduce((n, g) => n + g.playing_now, 0);
            if (playing) return <><span className="live" /> {playing} playing in the Arcade right now</>;
            if (list.length) return <><span className="live" /> {list.length} {list.length === 1 ? 'game' : 'games'} being built right now</>;
            return 'The harbor is quiet';
          })()}</p>
          <PixelHeadline lines={TAGLINE} />
          <p className="hero-sub">Your friends make games with Claude here, live. Play them while they’re still being built, tell the captain what to fix, and get your name in the credits when it ships.</p>
          <div className="hero-actions">
            {games && games.length > 0 && <Link className="btn play big" href={`/play/${games[0].kind}/${games[0].id}`}>▶ Play {games[0].playing_now ? 'with them' : 'now'}</Link>}
            {list.length > 0 && <button className="btn" onClick={() => router.push(href(list[idx]))}>Watch a build <kbd>Enter</kbd></button>}
            <Link className="btn" href="/build">Build a game <kbd>3</kbd></Link>
          </div>
        </div>
        <HeroScene />
      </section>
      <section className="carousel" aria-label="Who’s on deck">
        {!live ? <div className="empty"><p>Tuning in…</p></div> : list.length === 0 ? (
          <div className="empty harbor" style={{ minHeight: 360 }}>
            <span className="flourish">Calm seas this morning</span>
            <h2>No one is on deck right now</h2>
            <p>Attach your tug from the tug in your menu bar (⌃⌥L), or from Build (3).</p>
            <Link className="btn pri" href="/build">New Voyage <kbd>3</kbd></Link>
          </div>
        ) : (
          <>
            <div className="track" ref={track} onScroll={onScroll}>
              {cards.map(({ s, crew }, k) => <StreamCard key={s.id} s={s} crew={crew} active={k === idx} onOpen={() => (k === idx ? router.push(href(s)) : go(k))} />)}
            </div>
            <div className="car-nav">
              <button className="btn sm" onClick={() => go(idx - 1)} aria-label="Previous stream"><kbd>←</kbd></button>
              <span className="mono mute">{idx + 1} / {list.length} live</span>
              <button className="btn sm" onClick={() => go(idx + 1)} aria-label="Next stream"><kbd>→</kbd></button>
            </div>
          </>
        )}
      </section>

      {launches ? (
        <ShippedSea
          arts={launches.filter((l) => l.game).map((l) => ({ ...l, language: null, stars: [{ count: Number(l.stars) }], players: Number(l.players) }))}
          who={people}
          title="Just released"
          blurb="Every ship is a game someone released. The more people play it, the bigger it sails. Click one to play it."
        />
      ) : arts && <ShippedSea arts={arts} who={people} />}
      <Arcade games={games} />
      {launches && launches.some((l) => !l.game) && (
        <section className="band also-launched">
          <span className="lbl">Also launched</span>
          <div className="also-row">
            {launches.filter((l) => !l.game).slice(0, 12).map((l) => <Link key={l.id} href={`/a/${l.id}`} className="also-chip">{l.title} <span className="lbl">· {people(l.builder_id).name.split(' ')[0]}</span></Link>)}
          </div>
        </section>
      )}

      {games && games.length < 6 && <StarterGames title="Build your first game" />}

      {follows.length > 0 && (
        <section className="band">
          <h2 className="band-h" data-flag="follow">Builders you follow</h2>
          <div className="faces">
            {[...follows].sort((x, y) => Number(list.some((s) => s.builder_id === y)) - Number(list.some((s) => s.builder_id === x))).map((uid) => {
              const s = list.find((x) => x.builder_id === uid);
              const p = people(uid);
              return (
                <Link key={uid} href={s ? href(s) : p.handle ? `/u/${p.handle}` : '#'} className="face">
                  <span className={`ring ${s ? 'r0' : 'r3'}`}><Avatar p={p} size={56} /></span>
                  <span className="face-name">{p.name}</span>
                  <span className="lbl">{s ? <span style={{ color: 'var(--acc)' }}>on deck · watch</span> : 'ashore'}</span>
                </Link>
              );
            })}
          </div>
        </section>
      )}

      <section className="band">
        <h2 className="band-h" data-flag="voyages">Voyages you can watch</h2>
        {builds && builds.length === 0 && <p className="note">No Voyages yet. Start a New Voyage from Build (3) and your crew can come aboard and build it with you.</p>}
        <div className="art-grid">
          {(builds ?? []).map((b) => {
            const liveHere = (live ?? []).filter((s) => s.build_id === b.id).length;
            return (
              <Link key={b.id} href={`/v/${b.id}`} className="acard bcard">
                <span className="acard-kind">{liveHere ? <><span className="live" /> {liveHere > 1 ? `${liveHere} on deck` : 'on deck'}</> : `Voyage · ${ago(b.updated_at)}`}{b.visibility === 'private' ? ' · private' : ''}</span>
                <span className="acard-title">{b.title}</span>
                {b.description && <span className="mute acard-path">{b.description}</span>}
                <span className="acard-foot"><span className="stack">{b.build_members.slice(0, 5).map((m) => <Avatar key={m.user_id} p={people(m.user_id)} size={22} />)}</span><span className="lbl">{b.build_members.length} crew</span></span>
              </Link>
            );
          })}
        </div>
      </section>

      <section className="band">
        <h2 className="band-h" data-flag="builders">Top Builders</h2>
        {builders && builders.length === 0 && <p className="note">Nothing launched yet. The first one gets the marquee.</p>}
        <div className="faces">
          {(builders ?? []).slice(0, 10).map((b, k) => (
            <Link key={b.user_id} href={`/u/${b.handle}`} className="face">
              <span className={`ring r${Math.min(k, 3)}`}><Avatar p={people(b.user_id)} size={64} /></span>
              <span className="face-name">{b.display_name}</span>
              <span className="lbl">★ {b.stars} · {b.published} launched</span>
            </Link>
          ))}
        </div>
      </section>

      {maps.length > 0 && (
        <section className="band">
          <h2 className="band-h" data-flag="maps">Voyage Maps</h2>
          <p className="note" style={{ margin: '-8px 0 0' }}>How other crews built it: every prompt, every tug on the line.</p>
          <div className="vmap-fleet">
            {maps.map((m) => (
              <Link key={m.build_id} className="vmap-vessel" href={`/map/${m.build_id}`}>
                <img src="/art/lighthouse.svg" alt="" />
                <span><b>{m.title}</b><span className="lbl">Captain {m.captain} · {m.prompts} prompts · {ago(m.published_at)}</span></span>
              </Link>
            ))}
          </div>
        </section>
      )}

      <section className="band">
        <div className="band-row">
          <h2 className="band-h" data-flag="vessels">Launched Vessels</h2>
          <div className="stabs" role="tablist">
            <button role="tab" aria-selected={sort === 'popular'} onClick={() => setSort('popular')}>Popular <kbd>P</kbd></button>
            <button role="tab" aria-selected={sort === 'recent'} onClick={() => setSort('recent')}>Recent <kbd>R</kbd></button>
          </div>
        </div>
        {arts && arts.length === 0 && <p className="note">Nothing launched yet. Launch one from the Vessels tab of any Voyage.</p>}
        <div className="art-grid">
          {shown.map((a) => <ArtifactCard key={a.id} a={a} who={people(a.builder_id)} />)}
        </div>
      </section>

      <section className="band boards">
        <div className="board">
          <h2 className="band-h" data-flag="builders">Builders</h2>
          <p>Ranked by stars on what they launch. Stars only count from people who watched it being built.</p>
          {builders?.length ? (
            <table><thead><tr><th>#</th><th>Builder</th><th className="n">★</th><th className="n">Launched</th></tr></thead>
              <tbody>{builders.slice(0, 15).map((r, k) => <tr key={r.user_id}><td className="mono">{k + 1}</td><td><Link href={`/u/${r.handle}`}>{r.display_name}</Link></td><td className="n">{r.stars}</td><td className="n">{r.published}</td></tr>)}</tbody></table>
          ) : <p className="note">No rankings yet.</p>}
        </div>
        <div className="board">
          <h2 className="band-h" data-flag="assists">Assists</h2>
          <p>Counted when whoever’s on the line uses your suggestion: 1 point, 3 if that leg launches something afterward.</p>
          {assisters?.length ? (
            <table><thead><tr><th>#</th><th>Viewer</th><th className="n">Assists</th><th className="n">Points</th></tr></thead>
              <tbody>{assisters.slice(0, 15).map((r, k) => <tr key={r.user_id}><td className="mono">{k + 1}</td><td><Link href={`/u/${r.handle}`}>{r.display_name}</Link></td><td className="n">{r.assists}</td><td className="n">{r.points}</td></tr>)}</tbody></table>
          ) : <p className="note">No assists yet. Suggest a prompt while watching.</p>}
        </div>
      </section>
    </main>
  );
}

export function ArtifactCard({ a, who }: { a: PublishedRow; who: { name: string; handle: string | null; avatar: string | null } }) {
  const stars = a.stars?.[0]?.count ?? 0;
  const tugs = useTugs([a.builder_id]);
  return (
    <Link href={`/a/${a.id}`} className="acard" id={`vessel-${a.id}`}>
      {(() => {
        const ship = shipFor(a.lines);
        return (
          <Livery tug={tugs(a.builder_id)}>
            {/* eslint-disable-next-line @next/next/no-img-element */}
            <img className={`acard-ship s-${ship.file}`} src={`/art/fleet/${ship.file}.svg`} alt="" width={160} height={96}
              title={a.lines ? `${a.lines.toLocaleString()} lines: ${ship.name}` : ship.name} />
          </Livery>
        );
      })()}
      <span className="acard-kind">{a.kind === 'link' ? 'Claude artifact' : (a.language && a.language !== 'plaintext' ? a.language : 'file')}{a.lines ? ` · ${a.lines.toLocaleString()} lines` : ''}</span>
      <span className="acard-title">{a.title}</span>
      {a.path && <span className="rt-path acard-path">{a.path}</span>}
      <span className="acard-foot"><Avatar p={who} size={20} /> <span>{who.name}</span><span className="lbl">· {ago(a.created_at)}</span><span className="acard-stars">★ {stars}</span></span>
    </Link>
  );
}
