'use client';
import Link from 'next/link';
import { useCallback, useEffect, useState } from 'react';
import { sb, configured } from '@/lib/supabase';
import Artifacts from './Artifacts';
import type { Artifact } from './data';
import { ArtifactCard, type PublishedRow } from './Explore';
import { PublishForm } from './Publish';
import { ago, Avatar, NotConfigured, useKeys, useMe, usePeople, useUI } from './ui';

type Prof = { id: string; display_name: string; handle: string; bio: string | null; website: string | null; avatar_url: string | null; created_at: string };
type Stats = {
  sessions: number; prompts: number; published: number; stars_received: number; assists_given: number; suggestions_used: number;
  wpm: number | null; wpm_measured: boolean; followers: number; following: number; longest_streak: number; current_streak: number;
  swarms_founded: number; top_artifact_stars: number;
};
type Day = { day: string; prompts: number; published: number };
type SessionRow = { id: string; title: string; started_at: string; prompt_count: number; live: boolean; visibility: string };

// ---------------------------------------------------------------------------
// Achievements: earned by making and helping, never by watching.
// ---------------------------------------------------------------------------
type Badge = { id: string; name: string; how: string; icon: string; color: string; earned: (s: Stats) => boolean };
const BADGES: Badge[] = [
  { id: 'first-light', name: 'First Light', how: 'Launched your first artifact', icon: 'M12 3v4M12 17v4M3 12h4M17 12h4M6 6l2.5 2.5M15.5 15.5L18 18M6 18l2.5-2.5M15.5 8.5L18 6', color: 'var(--gold)', earned: (s) => s.published >= 1 },
  { id: 'marquee', name: 'Marquee', how: 'An artifact with 3+ stars', icon: 'M12 3l2.6 5.6 6.1.7-4.5 4.2 1.2 6-5.4-3-5.4 3 1.2-6L3.3 9.3l6.1-.7z', color: 'var(--acc)', earned: (s) => s.top_artifact_stars >= 3 },
  { id: 'headliner', name: 'Headliner', how: '25 stars in all', icon: 'M4 20h16M6 20V9l6-5 6 5v11M10 20v-6h4v6', color: 'var(--acc)', earned: (s) => s.stars_received >= 25 },
  { id: 'wingman', name: 'Wingman', how: 'The helmsman used your suggestion', icon: 'M9 18h6M10 22h4M12 2a7 7 0 0 0-4 12.7c.6.5 1 1.3 1 2.1V17h6v-.2c0-.8.4-1.6 1-2.1A7 7 0 0 0 12 2z', color: 'var(--gold)', earned: (s) => s.assists_given >= 1 },
  { id: 'playmaker', name: 'Playmaker', how: '10 suggestions used', icon: 'M5 12h14M13 6l6 6-6 6', color: 'var(--blue)', earned: (s) => s.assists_given >= 10 },
  { id: 'good-ears', name: 'Good Ears', how: 'Used 5 teammates’ suggestions', icon: 'M3 12a9 9 0 0 1 18 0v4a2 2 0 0 1-2 2h-1v-6h3M3 12v4a2 2 0 0 0 2 2h1v-6H3', color: 'var(--blue)', earned: (s) => s.suggestions_used >= 5 },
  { id: 'hot-streak', name: 'Hot Streak', how: 'Launched 5 days in a row', icon: 'M12 2c1 4 5 5 5 10a5 5 0 0 1-10 0c0-2 1-3 2-4 0 2 1 3 2 3 0-3-1-5 1-9z', color: 'var(--acc)', earned: (s) => s.longest_streak >= 5 },
  { id: 'fast-hands', name: 'Fast Hands', how: 'Measured 90+ words per minute', icon: 'M13 2L4 14h7l-1 8 9-12h-7z', color: 'var(--gold)', earned: (s) => s.wpm_measured && (s.wpm ?? 0) >= 90 },
  { id: 'regular', name: 'Regular', how: '10 voyages', icon: 'M4 4h16v12H4zM8 20h8M12 16v4', color: 'var(--blue)', earned: (s) => s.sessions >= 10 },
  { id: 'founder', name: 'Founder', how: 'Started a Harbor', icon: 'M12 4a3 3 0 1 1 0 6 3 3 0 0 1 0-6zM5 9a2 2 0 1 1 0 4 2 2 0 0 1 0-4zM19 9a2 2 0 1 1 0 4 2 2 0 0 1 0-4zM6 20c0-3 3-5 6-5s6 2 6 5M1 19c0-2 2-4 4-4M23 19c0-2-2-4-4-4', color: 'var(--gold)', earned: (s) => s.swarms_founded >= 1 },
];

function Medal({ b, on }: { b: Badge; on: boolean }) {
  return (
    <div className={`medal ${on ? 'on' : ''}`} title={`${b.name}: ${b.how}${on ? '' : ' (not yet)'}`}>
      <span className="medal-ring" style={{ ['--c' as string]: b.color }}>
        <svg width="26" height="26" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.7" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true"><path d={b.icon} /></svg>
      </span>
      <span className="medal-name">{b.name}</span>
    </div>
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
      <div className="cal-scroll">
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
  const [days, setDays] = useState<Day[]>([]);
  const [pubs, setPubs] = useState<PublishedRow[]>([]);
  const [sessions, setSessions] = useState<SessionRow[]>([]);
  const [swarms, setSwarms] = useState<{ slug: string; name: string }[]>([]);
  const [following, setFollowing] = useState(false);
  const [arts, setArts] = useState<(Artifact & { sessions: { title: string; visibility: string } })[]>([]);
  const [tab, setTab] = useState<'published' | 'all'>('published');
  const people = usePeople([prof?.id]);

  const load = useCallback(async () => {
    const db = sb();
    const { data: p } = await db.from('profiles').select('id, display_name, handle, bio, website, avatar_url, created_at').eq('handle', handle).maybeSingle();
    setProf((p as Prof) ?? null);
    if (!p) return;
    const [s, c, pb, se, sw, f, ar] = await Promise.all([
      db.rpc('profile_stats', { p_user: p.id }),
      db.rpc('profile_calendar', { p_user: p.id }),
      db.from('published').select('id, builder_id, title, kind, path, language, lines, created_at, stars(count)').eq('builder_id', p.id).order('created_at', { ascending: false }).limit(24),
      db.from('sessions').select('id, title, started_at, prompt_count, live, visibility').eq('builder_id', p.id).order('started_at', { ascending: false }).limit(8),
      db.from('swarm_members').select('swarms(slug, name)').eq('user_id', p.id),
      me ? db.from('follows').select('follower_id').eq('follower_id', me.id).eq('followee_id', p.id).maybeSingle() : Promise.resolve({ data: null }),
      // Every file Claude wrote in their sessions (only the sessions you're allowed to see).
      db.from('artifacts').select('id, session_id, path, language, content, bytes, edits, last_prompt_n, updated_at, sessions!inner(title, visibility, builder_id)')
        .eq('sessions.builder_id', p.id).order('updated_at', { ascending: false }).limit(100),
    ]);
    setArts((ar.data as unknown as (Artifact & { sessions: { title: string; visibility: string } })[]) ?? []);
    setStats(((s.data as Stats[]) ?? [])[0] ?? null);
    setDays((c.data as Day[]) ?? []);
    setPubs((pb.data as unknown as PublishedRow[]) ?? []);
    setSessions((se.data as SessionRow[]) ?? []);
    setSwarms(((sw.data as unknown as { swarms: { slug: string; name: string } | null }[]) ?? []).map((x) => x.swarms!).filter(Boolean));
    setFollowing(!!f.data);
  }, [handle, me]);
  useEffect(() => { if (configured) load(); }, [load]);

  const isMe = !!me && prof?.id === me.id;
  const toggleFollow = async () => {
    if (!me || !prof || isMe) return;
    if (following) await sb().from('follows').delete().eq('follower_id', me.id).eq('followee_id', prof.id);
    else await sb().from('follows').insert({ follower_id: me.id, followee_id: prof.id });
    toast(following ? 'Unfollowed' : `Following ${prof.display_name}`);
    load();
  };
  const edit = () => prof && modal(<EditProfile prof={prof} done={() => { modal(null); load(); }} />);
  const publishFile = (a: Artifact) => {
    const x = arts.find((y) => y.id === a.id);
    modal(<PublishForm file={a} sessionId={a.session_id} defaultPrivate={x?.sessions.visibility === 'private'} />);
  };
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
        <div className="lbl">
          <button className="linkbtn" onClick={() => modal(<FollowList userId={prof.id} name={prof.display_name} which="followers" />)}><b className="mono">{stats?.followers ?? 0}</b> followers</button>
          {' · '}
          <button className="linkbtn" onClick={() => modal(<FollowList userId={prof.id} name={prof.display_name} which="following" />)}><b className="mono">{stats?.following ?? 0}</b> following</button>
        </div>
        {prof.website && <a className="rt-link" href={prof.website} target="_blank" rel="noopener noreferrer">{prof.website.replace(/^https:\/\//, '')}</a>}

        <h2 className="side-h">Achievements</h2>
        <div className="medals">{BADGES.map((b) => <Medal key={b.id} b={b} on={!!stats && b.earned(stats)} />)}</div>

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

        <div className="band-row">
          <h2 className="band-h">Artifacts</h2>
          <div className="stabs" role="tablist">
            <button role="tab" aria-selected={tab === 'published'} onClick={() => setTab('published')}>Launched {pubs.length}</button>
            <button role="tab" aria-selected={tab === 'all'} onClick={() => setTab('all')}>Everything Claude made {arts.length} <kbd>A</kbd></button>
          </div>
        </div>
        {tab === 'published' ? (
          pubs.length ? <div className="art-grid">{pubs.map((a) => <ArtifactCard key={a.id} a={a} who={who} />)}</div>
            : <p className="note">{isMe ? <>Nothing launched yet. Open <button className="btn sm" onClick={() => setTab('all')}>Everything Claude made</button>, pick a file and press Launch.</> : 'Nothing published yet.'}</p>
        ) : (
          <div className="prof-arts">
            <Artifacts
              items={arts}
              isFresh={() => false}
              sub={(a) => arts.find((x) => x.id === a.id)?.sessions.title ?? ''}
              onPublish={isMe ? publishFile : undefined}
              onPublishLink={isMe ? () => modal(<PublishForm />) : undefined}
              empty={isMe ? 'Files Claude writes while you’re live on Tugboat land here, from every voyage.' : 'Nothing here yet.'}
            />
          </div>
        )}

        <Calendar days={days} />

        <h2 className="band-h">Recent voyages</h2>
        <ol className="timeline">
          {sessions.map((s) => (
            <li key={s.id}>
              <Link href={`/s/${s.id}`}>{s.title}</Link>{!s.live && <> · <Link className="lbl" href={`/s/${s.id}/replay`}>replay</Link></>}
              <span className="lbl"> · {s.prompt_count} prompts · {s.live ? <span style={{ color: 'var(--acc)' }}>live now</span> : ago(s.started_at)}{s.visibility === 'private' ? ' · private' : ''}</span>
            </li>
          ))}
          {sessions.length === 0 && <li className="note">No voyages yet.</li>}
        </ol>
      </section>
    </main>
  );
}

function EditProfile({ prof, done }: { prof: Prof; done: () => void }) {
  const { toast } = useUI();
  const [handle, setHandle] = useState(prof.handle);
  const [bio, setBio] = useState(prof.bio ?? '');
  const [site, setSite] = useState(prof.website ?? '');
  const save = async () => {
    const h = handle.toLowerCase().replace(/[^a-z0-9]/g, '');
    if (h.length < 2) return toast('Handles need 2–24 letters or numbers');
    if (site && !/^https:\/\//.test(site)) return toast('Website must start with https://');
    const { error } = await sb().from('profiles').update({ handle: h, bio: bio.trim() || null, website: site.trim() || null }).eq('id', prof.id);
    if (error) return toast(/duplicate|unique/i.test(error.message) ? 'That handle is taken' : 'Could not save');
    toast('Saved');
    if (h !== prof.handle) window.location.href = `/u/${h}`;
    else done();
  };
  return (
    <form className="form" onSubmit={(e) => { e.preventDefault(); save(); }}>
      <h3 style={{ margin: 0 }}>Edit profile</h3>
      <label>Handle<input className="field" autoFocus maxLength={24} value={handle} onChange={(e) => setHandle(e.target.value)} /></label>
      <label>Bio <span className="note">up to 200 characters</span><input className="field" maxLength={200} value={bio} onChange={(e) => setBio(e.target.value)} placeholder="Builds fun things with Claude." /></label>
      <label>Website <span className="note">optional, https</span><input className="field" maxLength={200} value={site} onChange={(e) => setSite(e.target.value)} /></label>
      <div><button className="btn pri">Save</button></div>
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
