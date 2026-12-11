'use client';
import PhotoPicker from './PhotoPicker';
import Link from 'next/link';
import { useCallback, useEffect, useState } from 'react';
import { sb, configured } from '@/lib/supabase';
import Artifacts from './Artifacts';
import type { Artifact } from './data';
import { ArtifactCard, type PublishedRow } from './Explore';
import { PublishForm } from './Publish';
import { ago, Avatar, NotConfigured, useKeys, useMe, usePeople, useUI, Rate, useRate, guestBlocked } from './ui';
import { shipFor } from './ships';
import { TugSprite, useTugs } from './TugSprite';
import ProfileGames, { useProfileGames } from './ProfileGames';
import { ShowOffOnGitHub, SocialLinks } from './Socials';
import { isGame, isTugboatReady } from './SeaTrial';

type Prof = { id: string; display_name: string; handle: string; bio: string | null; website: string | null; github: string | null; x_handle: string | null; avatar_url: string | null; created_at: string };
export type Stats = {
  sessions: number; prompts: number; published: number; stars_received: number; assists_given: number; suggestions_used: number;
  wpm: number | null; wpm_measured: boolean; followers: number; following: number; longest_streak: number; current_streak: number;
  swarms_founded: number; top_artifact_stars: number;
  /** From the inspector's log: launches you signed off, and the biggest Captain (by stars) you did it for. */
  inspections?: number; top_captain_stars?: number;
};
type Day = { day: string; prompts: number; published: number };
type Inspection = { published_id: string; title: string; kind: string; lines: number | null; captain_id: string; captain_name: string; captain_handle: string; captain_avatar: string | null; captain_stars: number; at: string };
type SessionRow = { id: string; title: string; started_at: string; prompt_count: number; live: boolean; visibility: string };

// ---------------------------------------------------------------------------
// Achievements: earned by making and helping, never by watching.
// ---------------------------------------------------------------------------
export type Badge = { id: string; name: string; how: string; icon: string; color: string; earned: (s: Stats) => boolean };
export const BADGES: Badge[] = [
  { id: 'first-light', name: 'First Light', how: 'Launched your first artifact', icon: 'M10 21l1-12h2l1 12z M9 9h6 M10.5 9V7h3v2 M12 7V5.5 M3.5 5.5l4.5 2.5 M20.5 5.5L16 8 M3.5 11.5L8 10.5 M20.5 11.5L16 10.5 M7 21h10', color: 'var(--gold)', earned: (s) => s.published >= 1 },
  { id: 'marquee', name: 'Marquee', how: 'An artifact with 3+ stars', icon: 'M12 3l2.6 5.6 6.1.7-4.5 4.2 1.2 6-5.4-3-5.4 3 1.2-6L3.3 9.3l6.1-.7z M12 3v13.5 M3.3 9.3l8.7 4.2 M20.7 9.3L12 13.5', color: 'var(--acc)', earned: (s) => s.top_artifact_stars >= 3 },
  { id: 'headliner', name: 'Headliner', how: '25 stars in all', icon: 'M8.5 6L9 3.5l1.6 1.3L12 2.8l1.4 2 1.6-1.3.5 2.5z M12 7.8a1.7 1.7 0 1 0 0 3.4 1.7 1.7 0 0 0 0-3.4z M12 11.2V21 M8 13.5h8 M5 16.5c1.4 2.8 4 4.5 7 4.5s5.6-1.7 7-4.5 M3.5 17.5l1.5-1 1 1.6 M20.5 17.5l-1.5-1-1 1.6', color: 'var(--acc)', earned: (s) => s.stars_received >= 25 },
  { id: 'wingman', name: 'Wingman', how: 'The tug on the line used your suggestion', icon: 'M10 2h4v3l2 3v12a2 2 0 0 1-2 2h-4a2 2 0 0 1-2-2V8l2-3z M10.5 11h3v6h-3z M9.5 11.5h1 M13.5 16.5h1', color: 'var(--gold)', earned: (s) => s.assists_given >= 1 },
  { id: 'playmaker', name: 'Playmaker', how: '10 suggestions used', icon: 'M12 6a6 6 0 1 0 0 12 6 6 0 0 0 0-12z M12 2.5v19 M2.5 12h19 M5.3 5.3l13.4 13.4 M18.7 5.3L5.3 18.7 M12 10.3a1.7 1.7 0 1 0 0 3.4 1.7 1.7 0 0 0 0-3.4z', color: 'var(--blue)', earned: (s) => s.assists_given >= 10 },
  { id: 'good-ears', name: 'Good Ears', how: 'Used 5 teammates’ suggestions', icon: 'M7.5 15V9a4.5 4.5 0 0 1 9 0v6l1.5 2h-12z M10.5 4.6V3h3v1.6 M12 17v2.5 M10.5 20.5h3 M4 8c-1 1.2-1 3 0 4.2 M20 8c1 1.2 1 3 0 4.2', color: 'var(--blue)', earned: (s) => s.suggestions_used >= 5 },
  { id: 'hot-streak', name: 'Hot Streak', how: 'Launched 5 days in a row', icon: 'M10 3h4 M9 5h6 M8.5 5h7v13h-7z M8 18h8 M12 8.5c1.6 2 1.6 3.6 0 5.2-1.6-1.6-1.6-3.2 0-5.2z M10 21h4 M8.5 8h7', color: 'var(--acc)', earned: (s) => s.longest_streak >= 5 },
  { id: 'fast-hands', name: 'Fast Hands', how: 'Measured 90+ words per minute', icon: 'M4 12c0-3.5 5-3.5 8 0s8 3.5 8 0-5-3.5-8 0-8 3.5-8 0z M2 7.5L4.5 10 M22 16.5L19.5 14', color: 'var(--gold)', earned: (s) => s.wpm_measured && (s.wpm ?? 0) >= 90 },
  { id: 'regular', name: 'Regular', how: '10 legs', icon: 'M12 3a9 9 0 1 0 0 18 9 9 0 0 0 0-18z M12 6.5l2 5.5-2 5.5-2-5.5z M12 1.5v2 M12 20.5v2 M1.5 12h2 M20.5 12h2', color: 'var(--blue)', earned: (s) => s.sessions >= 10 },
  { id: 'inspector', name: 'Inspector', how: 'Signed off a launch', icon: 'M3 14l10-5.5 2 3.6-10 5.5z M13 8.5l3-1.7 2 3.6-3 1.7 M6 16.5l-1.5 4.5 M8.5 15l2 5.5 M18.5 4.5l1-2 M20.5 7l2-.5', color: 'var(--blue)', earned: (s) => (s.inspections ?? 0) >= 1 },
  { id: 'harbor-pilot', name: 'Harbor Pilot', how: 'Signed off 10 launches', icon: 'M12 3v18 M12 3h8v6h-8 M16 3v6 M5 21h14 M7 17l5-3 5 3', color: 'var(--acc)', earned: (s) => (s.inspections ?? 0) >= 10 },
  { id: 'admirals-eye', name: 'Admiral’s Eye', how: 'Signed off for a Captain with 25+ stars', icon: 'M2.5 12c2.5-4 6-6 9.5-6s7 2 9.5 6c-2.5 4-6 6-9.5 6s-7-2-9.5-6z M12 9.2l.9 1.9 2 .2-1.5 1.4.4 2-1.8-1-1.8 1 .4-2-1.5-1.4 2-.2z', color: 'var(--gold)', earned: (s) => (s.top_captain_stars ?? 0) >= 25 },
  { id: 'founder', name: 'Founder', how: 'Started a Harbor', icon: 'M3 16h18 M5 16v-3h14v3 M8 13V8.5 M16 13V8.5 M6.5 8.5h3 M14.5 8.5h3 M12 13V4 M12 4l4 1.5-4 1.5 M2.5 20c2 0 2-1.2 4-1.2s2 1.2 4 1.2 2-1.2 4-1.2 2 1.2 4 1.2 2-1.2 3-1.2', color: 'var(--gold)', earned: (s) => s.swarms_founded >= 1 },
];

// Each achievement is a signal pennant on a brass rod, with its own piece of ship's gear stitched on:
// a lighthouse, a nautical star, a crowned anchor, a message in a bottle, the wheel, the bell, a lantern, a knot,
// a compass, a pier. Not yet earned: an empty pennant, outlined.
// What each pennant means, and how far along you are.
export const LORE: Record<string, { gear: string; story: string; goal: (s: Stats) => [number, number] }> = {
  'first-light': { gear: 'A lighthouse', story: 'A lighthouse’s first lit night tells every ship the harbor is open. This is yours: your first launch.', goal: (s) => [s.published, 1] },
  marquee: { gear: 'A nautical star', story: 'Sailors steered by the stars. One of your launches has three stars from the crew who watched it being built.', goal: (s) => [s.top_artifact_stars, 3] },
  headliner: { gear: 'A crowned anchor', story: 'A crown on the anchor marks the flagship. Twenty-five stars across everything you’ve launched.', goal: (s) => [s.stars_received, 25] },
  wingman: { gear: 'A message in a bottle', story: 'A message in a bottle that someone actually read: whoever was on the line used your suggestion as their prompt.', goal: (s) => [s.assists_given, 1] },
  playmaker: { gear: 'The ship’s wheel', story: 'Ten of your suggestions have steered the ship. You’re practically at the wheel already.', goal: (s) => [s.assists_given, 10] },
  'good-ears': { gear: 'The ship’s bell', story: 'The bell is for listening. You’ve taken five suggestions from your crew and sailed with them.', goal: (s) => [s.suggestions_used, 5] },
  'hot-streak': { gear: 'A lantern', story: 'A lantern kept burning five nights running: you launched something five days in a row.', goal: (s) => [s.longest_streak, 5] },
  'fast-hands': { gear: 'A knot', story: 'Speed at sea is measured in knots. Yours: 90 words a minute or more, measured from your keystrokes.', goal: (s) => [s.wpm_measured ? s.wpm ?? 0 : 0, 90] },
  regular: { gear: 'A compass', story: 'A compass you know by heart: ten legs on the line.', goal: (s) => [s.sessions, 10] },
  inspector: { gear: 'A spyglass', story: 'Before a ship leaves port, someone looks her over. You signed off on a launch: your name sails with that launch for good.', goal: (s) => [s.inspections ?? 0, 1] },
  'harbor-pilot': { gear: 'The pilot’s flag', story: 'A harbor pilot brings ships safely out to sea. Ten launches have gone out with your sign-off.', goal: (s) => [s.inspections ?? 0, 10] },
  'admirals-eye': { gear: 'The admiral’s eye', story: 'You sea-trialed and signed off a launch for a big-name Captain, one with 25 or more stars to their name.', goal: (s) => [s.top_captain_stars ?? 0, 25] },
  founder: { gear: 'A pier', story: 'Every harbor starts with one pier. You started a Harbor of your own.', goal: (s) => [s.swarms_founded, 1] },
};

/** The pennant opened up: what it is, what it means, and how close you are. */
export function MedalCard({ b, on, stats, close }: { b: Badge; on: boolean; stats: Stats | null; close: () => void }) {
  const lore = LORE[b.id];
  const [have, need] = stats && lore ? lore.goal(stats) : [0, 1];
  const pct = Math.max(0, Math.min(1, have / need));
  return (
    <div className={`medal-card ${on ? 'on' : ''}`} aria-label={`${b.name} achievement`}>
      <div className="medal-card-flag"><Medal b={b} on={on} big /></div>
      <div className="medal-card-txt">
        <span className={`medal-status ${on ? 'on' : ''}`}>{on ? '✓ Earned' : 'Not yet'}</span>
        <h3>{b.name}</h3>
        <span className="lbl">{lore?.gear ?? 'A pennant'}</span>
        <p>{lore?.story ?? b.how}</p>
        <p className="note" style={{ margin: 0 }}><b>How to earn it:</b> {b.how}.</p>
        {!on && stats && (
          <div className="medal-prog" aria-label={`${Math.min(have, need)} of ${need}`}>
            <span style={{ width: `${pct * 100}%`, background: b.color }} /><span className="lbl">{Math.min(Math.round(have), need)} of {need}</span>
          </div>
        )}
      </div>
      <div className="medal-card-foot"><button className="btn pri" onClick={close} autoFocus>Got it! <kbd>Esc</kbd></button></div>
    </div>
  );
}

export function Medal({ b, on, big, onOpen, open }: { b: Badge; on: boolean; big?: boolean; onOpen?: () => void; open?: boolean }) {
  const Tag = (onOpen ? 'button' : 'div') as 'button';
  return (
    <Tag className={`medal ${on ? 'on' : ''} ${big ? 'big' : ''} ${open ? 'open' : ''}`} title={`${b.name}: ${b.how}${on ? '' : ' (not yet)'}`}
      {...(onOpen ? { type: 'button' as const, onClick: onOpen, 'aria-expanded': !!open } : {})}>
      <svg className="medal-flag" viewBox="0 0 64 84" aria-hidden="true" style={{ ['--c' as string]: b.color }}>
        <rect x="5" y="4" width="54" height="5" rx="2.5" className="mf-rod" />
        <circle cx="5" cy="6.5" r="3.5" className="mf-rod" /><circle cx="59" cy="6.5" r="3.5" className="mf-rod" />
        <path d="M18 9v4 M46 9v4" className="mf-cord" />
        <path d="M10 12H54V72L32 61L10 72Z" className="mf-cloth" />
        <path d="M14.5 16.5H49.5V64.5L32 55.8L14.5 64.5Z" className="mf-stitch" />
        <g transform="translate(18.8 21) scale(1.1)"><path d={b.icon} className="mf-icon" /></g>
      </svg>
      {!big && <span className="medal-name">{b.name}</span>}
    </Tag>
  );
}

// ---------------------------------------------------------------------------
// The year in squares: brighter for more publishing (and prompting) that day.
// ---------------------------------------------------------------------------
export function Calendar({ days }: { days: Day[] }) {
  if (!days.length) return null;
  const first = new Date(days[0].day + 'T00:00:00');
  const pad = first.getDay(); // start the first column on Sunday
  const cells: (Day | null)[] = [...Array(pad).fill(null), ...days];
  const weeks: (Day | null)[][] = [];
  for (let i = 0; i < cells.length; i += 7) weeks.push(cells.slice(i, i + 7));
  const level = (d: Day) => {
    const score = d.published * 4 + d.prompts;
    return score === 0 ? 0 : score <= 3 ? 1 : score <= 8 ? 2 : score <= 20 ? 3 : 4;
  };
  const months: { col: number; label: string }[] = [];
  weeks.forEach((w, c) => {
    const d = w.find(Boolean);
    if (d && new Date(d.day + 'T00:00:00').getDate() <= 7) months.push({ col: c, label: new Date(d.day + 'T00:00:00').toLocaleString('en', { month: 'short' }) });
  });
  const totalPub = days.reduce((n, d) => n + d.published, 0);
  const totalPrompts = days.reduce((n, d) => n + d.prompts, 0);
  return (
    <div className="cal">
      <div className="cal-title"><b>{totalPub}</b> launched · <b>{totalPrompts}</b> prompts in the last year</div>
      <div className="cal-scroll" ref={(el) => { if (el) el.scrollLeft = el.scrollWidth; }}>
        <div className="cal-months" style={{ gridTemplateColumns: `repeat(${weeks.length}, 13px)` }}>
          {months.map((m) => <span key={m.col} style={{ gridColumn: m.col + 1 }}>{m.label}</span>)}
        </div>
        <div className="cal-grid" style={{ gridTemplateColumns: `repeat(${weeks.length}, 13px)` }}>
          {weeks.map((w, c) =>
            Array.from({ length: 7 }).map((_, r) => {
              const d = w[r];
              return d ? (
                <span key={`${c}-${r}`} className={`cal-c l${level(d)}`} style={{ gridColumn: c + 1, gridRow: r + 1 }}
                  title={`${new Date(d.day + 'T00:00:00').toDateString()}: ${d.published} launched, ${d.prompts} prompts`} />
              ) : <span key={`${c}-${r}`} style={{ gridColumn: c + 1, gridRow: r + 1 }} />;
            }),
          )}
        </div>
      </div>
      <div className="cal-key lbl">Less <span className="cal-c l0" /><span className="cal-c l1" /><span className="cal-c l2" /><span className="cal-c l3" /><span className="cal-c l4" /> More</div>
    </div>
  );
}

export default function Profile({ handle }: { handle: string }) {
  const me = useMe();
  const { toast, modal } = useUI();
  const [prof, setProf] = useState<Prof | null | undefined>(undefined);
  const [stats, setStats] = useState<Stats | null>(null);
  const [inspections, setInspections] = useState<Inspection[]>([]);
  const [arranging, setArranging] = useState(false);
  const tugs = useTugs([prof?.id]);
  const [days, setDays] = useState<Day[]>([]);
  const [pubs, setPubs] = useState<PublishedRow[]>([]);
  const [gameIds, setGameIds] = useState<Set<string>>(new Set());
  const myGames = useProfileGames(prof?.id ?? null);
  const [sessions, setSessions] = useState<SessionRow[]>([]);
  const [swarms, setSwarms] = useState<{ slug: string; name: string }[]>([]);
  const [following, setFollowing] = useState(false);
  const [arts, setArts] = useState<(Artifact & { sessions: { title: string; visibility: string } })[]>([]);
  const [tab, setTab] = useState<'published' | 'all'>('published');
  const people = usePeople([prof?.id]);

  const load = useCallback(async () => {
    const db = sb();
    const { data: p } = await db.from('profiles').select('id, display_name, handle, bio, website, github, x_handle, avatar_url, created_at').eq('handle', handle).maybeSingle();
    setProf((p as Prof) ?? null);
    if (!p) return;
    const [s, c, pb, se, sw, f, ar, il] = await Promise.all([
      db.rpc('profile_stats', { p_user: p.id }),
      db.rpc('profile_calendar', { p_user: p.id }),
      db.from('published').select('id, builder_id, title, kind, path, language, lines, created_at, profile_rank, profile_hidden, stars(count)').eq('builder_id', p.id).order('created_at', { ascending: false }).limit(60),
      db.from('sessions').select('id, title, started_at, prompt_count, live, visibility').eq('builder_id', p.id).order('started_at', { ascending: false }).limit(8),
      db.from('swarm_members').select('swarms(slug, name)').eq('user_id', p.id),
      me ? db.from('follows').select('follower_id').eq('follower_id', me.id).eq('followee_id', p.id).maybeSingle() : Promise.resolve({ data: null }),
      // Every file Claude wrote in their sessions (only the sessions you're allowed to see).
      db.from('artifacts').select('id, session_id, path, language, content, bytes, edits, last_prompt_n, updated_at, sessions!inner(title, visibility, builder_id)')
        .eq('sessions.builder_id', p.id).order('updated_at', { ascending: false }).limit(100),
      db.rpc('inspector_log', { p_user: p.id }),
    ]);
    db.rpc('games_by', { p_user: p.id }).then(({ data }) => setGameIds(new Set(((data as { id: string }[]) ?? []).map((x) => x.id))));
    const log = (il.data as Inspection[]) ?? [];
    setInspections(log);
    setArts((ar.data as unknown as (Artifact & { sessions: { title: string; visibility: string } })[]) ?? []);
    const st = ((s.data as Stats[]) ?? [])[0] ?? null;
    setStats(st && { ...st, inspections: log.length, top_captain_stars: log.reduce((m, x) => Math.max(m, x.captain_stars), 0) });
    setDays((c.data as Day[]) ?? []);
    let pubRows = pb.data as unknown as PublishedRow[] | null;
    if (pb.error) { // before the arranging columns exist: load without them
      const r = await db.from('published').select('id, builder_id, title, kind, path, language, lines, created_at, stars(count)').eq('builder_id', p.id).order('created_at', { ascending: false }).limit(60);
      pubRows = r.data as unknown as PublishedRow[] | null;
    }
    setPubs(pubRows ?? []);
    setSessions((se.data as SessionRow[]) ?? []);
    setSwarms(((sw.data as unknown as { swarms: { slug: string; name: string } | null }[]) ?? []).map((x) => x.swarms!).filter(Boolean));
    setFollowing(!!f.data);
  }, [handle, me]);
  useEffect(() => { if (configured) load(); }, [load]);

  const isMe = !!me && prof?.id === me.id;
  // Games live on their own shelves above; everything else stays down here.
  const otherPubs = pubs.filter((a) => !gameIds.has(a.id));
  const otherArts = arts.filter((a) => !(isGame(a.path) && isTugboatReady(a.content ?? '')));
  const toggleFollow = async () => {
    if (!me || !prof || isMe) return;
    if (guestBlocked('follow builders')) return;
    if (following) await sb().from('follows').delete().eq('follower_id', me.id).eq('followee_id', prof.id);
    else await sb().from('follows').insert({ follower_id: me.id, followee_id: prof.id });
    toast(following ? 'Unfollowed' : `Following ${prof.display_name}`);
    load();
  };
  const edit = () => prof && !guestBlocked('set up your profile') && modal(<EditProfile prof={prof} done={() => { modal(null); load(); }} reload={load} />);
  const publishFile = (a: Artifact) => {
    const x = arts.find((y) => y.id === a.id);
    modal(<PublishForm file={a} sessionId={a.session_id} defaultPrivate={x?.sessions.visibility === 'private'} />);
  };
  const rate = useRate({ user: prof?.id ?? null, days: 3650 });
  useKeys({ f: toggleFollow, e: () => isMe && edit(), a: () => setTab((t) => (t === 'all' ? 'published' : 'all')) }, [following, prof, isMe]);

  if (!configured) return <NotConfigured />;
  if (prof === undefined) return <div className="empty"><p>Loading…</p></div>;
  if (!prof) return <div className="empty"><h2>No one by that name</h2><p>Check the handle, or find people on Explore.</p></div>;
  const who = people(prof.id);
  const per = stats && stats.published ? Math.round(stats.prompts / stats.published) : null;

  return (
    <main className="profile">
      <aside className="prof-side">
        <span className="prof-photo"><Avatar p={{ ...who, avatar: prof.avatar_url }} size={180} /></span>
        <h1 className="prof-name">{prof.display_name}</h1>
        <div className="prof-handle">@{prof.handle}</div>
        {isMe ? <button className="btn" style={{ width: '100%', justifyContent: 'center' }} onClick={edit}>Edit profile <kbd>E</kbd></button>
          : <button className={`btn ${following ? '' : 'pri'}`} style={{ width: '100%', justifyContent: 'center' }} onClick={toggleFollow}>{following ? 'Following' : 'Follow'} <kbd>F</kbd></button>}
        {prof.bio && <p className="prof-bio">{prof.bio}</p>}
        {rate && rate.prompts > 0 && <Rate value={rate.avg} label="on the line" />}
        <div className="lbl">
          <button className="linkbtn" onClick={() => modal(<FollowList userId={prof.id} name={prof.display_name} which="followers" />)} data-key="o"><b className="mono">{stats?.followers ?? 0}</b> followers <kbd>O</kbd></button>
          {' · '}
          <button className="linkbtn" onClick={() => modal(<FollowList userId={prof.id} name={prof.display_name} which="following" />)} data-key="g"><b className="mono">{stats?.following ?? 0}</b> following <kbd>G</kbd></button>
        </div>
        <SocialLinks github={prof.github} x={prof.x_handle} website={prof.website} />

        <div className="prof-tug">
          <TugSprite tug={tugs(prof.id)} width={200} title={`${prof.display_name}’s tug`} bob />
          {isMe && <Link className="btn sm" href="/tug" data-key="d">🎨 Deck out your tug <kbd>D</kbd></Link>}
        </div>
        <h2 className="side-h">Achievements <Link className="side-more" href="/pennants" data-key="n">All pennants <kbd>N</kbd></Link></h2>
        <div className="medals">{BADGES.map((b) => <Medal key={b.id} b={b} on={!!stats && b.earned(stats)} onOpen={() => modal(<MedalCard b={b} on={!!stats && b.earned(stats)} stats={stats} close={() => modal(null)} />)} />)}</div>

        <h2 className="side-h">Harbors</h2>
        {swarms.length ? <div className="chips">{swarms.map((s) => <Link key={s.slug} className="chip" href={`/harbors/${s.slug}`}>{s.name}</Link>)}</div>
          : <p className="note">{isMe ? <>Not in a Harbor yet. <Link href="/harbors">Start one</Link>.</> : 'Not in a Harbor yet.'}</p>}
      </aside>

      <section className="prof-main">
        <div className="prof-stats">
          <div><span className="lbl">Launched</span><span className="stat">{stats?.published ?? 0}</span></div>
          <div><span className="lbl">Stars</span><span className="stat">★ {stats?.stars_received ?? 0}</span></div>
          <div><span className="lbl">{stats?.wpm_measured ? 'Typing speed' : 'Typing speed (est.)'}</span><span className="stat">{stats?.wpm ?? '—'} <small>wpm</small></span></div>
          <div><span className="lbl">Prompts per launch</span><span className="stat">{per ?? '—'}</span></div>
          <div><span className="lbl">Launch streak</span><span className="stat">{stats?.current_streak ?? 0}<small> now · {stats?.longest_streak ?? 0} best</small></span></div>
          <div><span className="lbl">Assists</span><span className="stat">{stats?.assists_given ?? 0}</span></div>
        </div>

        <VesselHighlight ready={pubs.length} />
        <WaitingLaunches userId={prof.id} isMe={isMe} />
        <ProfileGames games={myGames} isMe={isMe} name={prof.display_name.split(' ')[0]} />
        {isMe && <ShowOffOnGitHub handle={prof.handle} github={prof.github} />}

        <div className="band-row" id="vessels">
          <h2 className="band-h" data-flag="log">Everything else</h2>
          <div className="stabs" role="tablist">
            <button role="tab" aria-selected={tab === 'published'} onClick={() => setTab('published')}>Launched - {otherPubs.length} <kbd>A</kbd></button>
            <button role="tab" aria-selected={tab === 'all'} onClick={() => setTab('all')}>Everything Claude made - {otherArts.length} <kbd>A</kbd></button>
          </div>
        </div>
        {tab === 'published' && isMe && otherPubs.length > 1 && (
          <div className="arrange-bar">
            {arranging ? <><span className="note">Pin launches to the front in your order, or hide them from your profile. Hidden ones still count.</span><button className="btn sm pri" onClick={() => setArranging(false)} data-key="r">Done <kbd>R</kbd></button></>
              : <button className="btn sm" onClick={() => setArranging(true)} data-key="r">Arrange my launches <kbd>R</kbd></button>}
          </div>
        )}
        {tab === 'published' ? (
          otherPubs.length ? (arranging
            ? <ArrangeList pubs={otherPubs} onChange={(next) => setPubs([...pubs.filter((x) => gameIds.has(x.id)), ...next])} />
            : <div className="art-grid">{shownPubs(otherPubs, isMe).map((a) => <ArtifactCard key={a.id} a={a} who={who} />)}</div>)
            : <p className="note">{isMe ? <>Nothing else launched. Pages, tools and docs you launch land here; games go to Launched games above.</> : 'Nothing else launched yet.'}</p>
        ) : (
          <div className="prof-arts">
            <Artifacts
              items={otherArts}
              isFresh={() => false}
              sub={(a) => arts.find((x) => x.id === a.id)?.sessions.title ?? ''}
              onPublish={isMe ? publishFile : undefined}
              onPublishLink={isMe ? () => modal(<PublishForm />) : undefined}
              empty={isMe ? 'Everything Claude writes that isn’t a game lands here: pages, tools, notes and code.' : 'Nothing here yet.'}
            />
          </div>
        )}

        <Calendar days={days} />

        <InspectorLog log={inspections} name={prof.display_name.split(' ')[0]} isMe={isMe} />
        <h2 className="band-h" data-flag="voyages">Recent legs</h2>
        <ol className="timeline">
          {sessions.map((s) => (
            <li key={s.id}>
              <Link href={`/s/${s.id}`}>{s.title}</Link>{!s.live && <> · <Link className="lbl" href={`/s/${s.id}/replay`}>replay</Link></>}
              <span className="lbl"> · {s.prompt_count} prompts · {s.live ? <span style={{ color: 'var(--acc)' }}>live now</span> : ago(s.started_at)}{s.visibility === 'private' ? ' · private' : ''}</span>
            </li>
          ))}
          {sessions.length === 0 && <li className="note">No legs yet.</li>}
        </ol>
      </section>
    </main>
  );
}

function EditProfile({ prof, done, reload }: { prof: Prof; done: () => void; reload?: () => void }) {
  const { toast } = useUI();
  const [handle, setHandle] = useState(prof.handle);
  const [bio, setBio] = useState(prof.bio ?? '');
  const [site, setSite] = useState(prof.website ?? '');
  const [gh, setGh] = useState(prof.github ?? '');
  const [xh, setXh] = useState(prof.x_handle ?? '');
  const save = async () => {
    const h = handle.toLowerCase().replace(/[^a-z0-9]/g, '');
    if (h.length < 2) return toast('Handles need 2–24 letters or numbers');
    if (site && !/^https:\/\//.test(site)) return toast('Website must start with https://');
    const g = gh.trim().replace(/^https?:\/\/(www\.)?github\.com\//i, '').replace(/^@/, '').replace(/\/.*$/, '');
    const x = xh.trim().replace(/^https?:\/\/(www\.)?(x|twitter)\.com\//i, '').replace(/^@/, '').replace(/\/.*$/, '');
    if (g && !/^[A-Za-z0-9](?:[A-Za-z0-9-]{0,38})$/.test(g)) return toast('That doesn’t look like a GitHub username');
    if (x && !/^[A-Za-z0-9_]{1,15}$/.test(x)) return toast('That doesn’t look like an X handle');
    const { error } = await sb().from('profiles').update({ handle: h, bio: bio.trim() || null, website: site.trim() || null, github: g || null, x_handle: x || null }).eq('id', prof.id);
    if (error) return toast(/duplicate|unique/i.test(error.message) ? 'That handle is taken' : 'Could not save');
    toast('Saved');
    if (h !== prof.handle) window.location.href = `/u/${h}`;
    else done();
  };
  return (
    <form className="form" onSubmit={(e) => { e.preventDefault(); save(); }}>
      <PhotoPicker userId={prof.id} who={{ name: prof.display_name, handle: prof.handle, avatar: prof.avatar_url }} current={prof.avatar_url} onChange={(u) => { prof.avatar_url = u; reload?.(); }} />
      <h3 style={{ margin: 0 }}>Edit profile</h3>
      <label>Handle<input className="field" autoFocus maxLength={24} value={handle} onChange={(e) => setHandle(e.target.value)} /></label>
      <label>Bio <span className="note">up to 200 characters</span><input className="field" maxLength={200} value={bio} onChange={(e) => setBio(e.target.value)} placeholder="Builds fun things with Claude." /></label>
      <label>GitHub <span className="note">username or profile link</span><input className="field" maxLength={80} value={gh} onChange={(e) => setGh(e.target.value)} placeholder="octocat" /></label>
      <label>X <span className="note">handle</span><input className="field" maxLength={40} value={xh} onChange={(e) => setXh(e.target.value)} placeholder="@yourhandle" /></label>
      <label>Website <span className="note">optional, https</span><input className="field" maxLength={200} value={site} onChange={(e) => setSite(e.target.value)} /></label>
      <div><button className="btn pri">Save <kbd>⏎</kbd></button></div>
    </form>
  );
}

/** Who follows this builder, or whom they follow. Follow back right from the list. */
function FollowList({ userId, name, which }: { userId: string; name: string; which: 'followers' | 'following' }) {
  const me = useMe();
  const { modal } = useUI();
  const [ids, setIds] = useState<string[] | null>(null);
  const [mine, setMine] = useState<Set<string>>(new Set());
  const people = usePeople(ids ?? []);
  useEffect(() => {
    const db = sb();
    (which === 'followers'
      ? db.from('follows').select('follower_id').eq('followee_id', userId)
      : db.from('follows').select('followee_id').eq('follower_id', userId)
    ).then(({ data }) => setIds(((data ?? []) as Record<string, string>[]).map((r) => r.follower_id ?? r.followee_id)));
    if (me) db.from('follows').select('followee_id').eq('follower_id', me.id).then(({ data }) => setMine(new Set((data ?? []).map((r) => r.followee_id))));
  }, [userId, which, me]);
  const toggle = async (uid: string) => {
    if (!me) return;
    if (guestBlocked('follow builders')) return;
    if (mine.has(uid)) { await sb().from('follows').delete().eq('follower_id', me.id).eq('followee_id', uid); mine.delete(uid); }
    else { await sb().from('follows').insert({ follower_id: me.id, followee_id: uid }); mine.add(uid); }
    setMine(new Set(mine));
  };
  return (
    <div className="form" style={{ minWidth: 320 }}>
      <h3 style={{ margin: 0 }}>{which === 'followers' ? `Following ${name}` : `${name} follows`}</h3>
      {ids === null ? <p className="note">Loading…</p> : ids.length === 0 ? <p className="note">{which === 'followers' ? 'No followers yet.' : 'Not following anyone yet.'}</p> : (
        <ul className="follow-list">
          {ids.map((uid) => {
            const p = people(uid);
            return (
              <li key={uid}>
                <a href={p.handle ? `/u/${p.handle}` : '#'} onClick={() => modal(null)}><Avatar p={p} size={28} /> <span>{p.name}</span></a>
                {me && uid !== me.id && <button className={`btn sm ${mine.has(uid) ? '' : 'pri'}`} onClick={() => toggle(uid)}>{mine.has(uid) ? 'Following' : 'Follow'}</button>}
              </li>
            );
          })}
        </ul>
      )}
    </div>
  );
}

/** Arriving from a ship on the sea (?vessel=…#vessels): scroll to that release's card and ring it for a moment. */
function VesselHighlight({ ready }: { ready: number }) {
  useEffect(() => {
    const id = new URLSearchParams(window.location.search).get('vessel');
    if (!id || !ready) return;
    const el = document.getElementById(`vessel-${id}`);
    if (!el) return;
    el.scrollIntoView({ block: 'center', behavior: 'smooth' });
    el.classList.add('hl');
    const t = setTimeout(() => el.classList.remove('hl'), 4000);
    return () => clearTimeout(t);
  }, [ready]);
  return null;
}

/** Launches this builder has asked for that are still waiting on sign-offs. */
function WaitingLaunches({ userId, isMe }: { userId: string; isMe: boolean }) {
  const [rows, setRows] = useState<{ id: string; title: string; n: number }[]>([]);
  useEffect(() => {
    sb().from('launch_requests').select('id, title, launch_signoffs(user_id)').eq('builder_id', userId).order('created_at', { ascending: false })
      .then(({ data }) => setRows(((data ?? []) as unknown as { id: string; title: string; launch_signoffs: unknown[] }[]).map((r) => ({ id: r.id, title: r.title, n: r.launch_signoffs.length }))));
  }, [userId]);
  if (!rows.length) return null;
  return (
    <div className="ask-strip" style={{ marginBottom: 12 }}>
      {rows.map((r) => (
        <div key={r.id} className="ask-row">
          <span className="ask-flag" aria-hidden>⚑</span>
          <span style={{ flex: 1 }}><b>{r.title}</b> is waiting to launch <span className="lbl">· {r.n} of 2 signed off</span></span>
          <Link className={`btn sm ${isMe ? '' : 'pri'}`} href={`/launch/${r.id}`}>{isMe ? 'Get sign-offs' : 'Inspect & sign off'}</Link>
        </div>
      ))}
    </div>
  );
}

/** Launches this person inspected and signed off: a badge of honour, biggest Captains first. */
function InspectorLog({ log, name, isMe }: { log: Inspection[]; name: string; isMe: boolean }) {
  if (!log.length) return null;
  const top = log[0];
  return (
    <section className="ilog">
      <div className="band-row">
        <h2 className="band-h" data-flag="inspected">Sea-trialed and signed off</h2>
        <span className="lbl">{log.length} launch{log.length === 1 ? '' : 'es'} {isMe ? 'you' : name} played and signed off{top.captain_stars ? ` · biggest Captain: ${top.captain_name} (★ ${top.captain_stars})` : ''}</span>
      </div>
      <div className="ilog-grid">
        {log.slice(0, 12).map((x) => (
          <Link key={x.published_id} href={`/a/${x.published_id}`} className={`ilog-card ${x.captain_stars >= 25 ? 'big' : ''}`}>
            {/* eslint-disable-next-line @next/next/no-img-element */}
            <img src={`/art/fleet/${shipFor(x.kind === 'link' ? null : x.lines).file}.svg`} alt="" />
            <span className="ilog-t"><b>{x.title}</b>
              <span className="ilog-cap"><Avatar p={{ name: x.captain_name, handle: x.captain_handle, avatar: x.captain_avatar }} size={20} /> Captain {x.captain_name.split(' ')[0]} <span className="ilog-stars">★ {x.captain_stars}</span></span>
              <span className="lbl">signed off {ago(x.at)}</span></span>
          </Link>
        ))}
      </div>
    </section>
  );
}

type Arranged = PublishedRow & { profile_rank?: number | null; profile_hidden?: boolean };
/** Pinned releases first, in the builder's order, then the rest newest first; hidden ones left out (except for their builder, dimmed). */
function shownPubs(pubs: Arranged[], isMe: boolean) {
  const pinned = pubs.filter((p) => p.profile_rank != null && !p.profile_hidden).sort((a, b) => a.profile_rank! - b.profile_rank!);
  const rest = pubs.filter((p) => p.profile_rank == null && !p.profile_hidden);
  return isMe ? [...pinned, ...rest] : [...pinned, ...rest];
}
/** Arrange mode: pin, move up and down, hide or show. Saved as you go. */
function ArrangeList({ pubs, onChange }: { pubs: Arranged[]; onChange: (p: Arranged[]) => void }) {
  const pinned = pubs.filter((p) => p.profile_rank != null).sort((a, b) => a.profile_rank! - b.profile_rank!);
  const rest = pubs.filter((p) => p.profile_rank == null);
  const save = async (next: Arranged[]) => {
    onChange(next);
    const ranks = next.filter((p) => p.profile_rank != null).sort((a, b) => a.profile_rank! - b.profile_rank!);
    await Promise.all(next.map((p) => {
      const rank = p.profile_rank == null ? null : ranks.indexOf(p);
      return sb().from('published').update({ profile_rank: rank, profile_hidden: !!p.profile_hidden }).eq('id', p.id);
    }));
  };
  const set = (id: string, patch: Partial<Arranged>) => save(pubs.map((p) => (p.id === id ? { ...p, ...patch } : p)));
  const move = (id: string, d: -1 | 1) => {
    const order = [...pinned]; const i = order.findIndex((p) => p.id === id), j = i + d;
    if (j < 0 || j >= order.length) return;
    [order[i], order[j]] = [order[j], order[i]];
    save(pubs.map((p) => { const k = order.findIndex((o) => o.id === p.id); return k >= 0 ? { ...p, profile_rank: k } : p; }));
  };
  const row = (p: Arranged, isPinned: boolean, i: number) => (
    <div key={p.id} className={`arr-row ${p.profile_hidden ? 'hidden' : ''}`}>
      {/* eslint-disable-next-line @next/next/no-img-element */}
      <img src={`/art/fleet/${shipFor(p.kind === 'link' ? null : p.lines ?? null).file}.svg`} alt="" />
      <b>{p.title}</b>
      <span className="lbl">{p.profile_hidden ? 'hidden from your profile' : isPinned ? `pinned #${i + 1}` : `launched ${ago(p.created_at)}`}</span>
      <span className="arr-acts">
        {isPinned && <><button className="btn sm" onClick={() => move(p.id, -1)} disabled={i === 0} aria-label="Move up">↑</button><button className="btn sm" onClick={() => move(p.id, 1)} disabled={i === pinned.length - 1} aria-label="Move down">↓</button></>}
        <button className="btn sm" onClick={() => set(p.id, { profile_rank: isPinned ? null : pinned.length })}>{isPinned ? 'Unpin' : '📌 Pin to front'}</button>
        <button className="btn sm" onClick={() => set(p.id, { profile_hidden: !p.profile_hidden })}>{p.profile_hidden ? 'Show' : 'Hide'}</button>
      </span>
    </div>
  );
  return (
    <div className="arr-list">
      {pinned.length > 0 && <span className="lbl">Pinned to the front</span>}
      {pinned.map((p, i) => row(p, true, i))}
      <span className="lbl">Everything else, newest first</span>
      {rest.map((p, i) => row(p, false, i))}
    </div>
  );
}
