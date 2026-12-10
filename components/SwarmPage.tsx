'use client';
import Link from 'next/link';
import { useRouter } from 'next/navigation';
import { useCallback, useEffect, useState } from 'react';
import { sb, configured } from '@/lib/supabase';
import { type PublishedRow } from './Explore';
import ShippedSea from './ShippedSea';
import { ago, Avatar, NotConfigured, useKeys, useMe, usePeople, useUI, Rate, useRate } from './ui';

type Swarm = { id: string; slug: string; name: string; description: string | null; created_by: string };
type Member = { user_id: string; role: 'owner' | 'member' };
type Live = { id: string; title: string; builder_id: string; started_at: string; visibility: string; prompt_count: number; build_id: string | null };
type Voyage = { id: string; title: string; visibility: string; updated_at: string; created_by: string };
type Builder = { user_id: string; display_name: string; handle: string; published: number; stars: number };
type Assister = { user_id: string; display_name: string; handle: string; assists: number; points: number };

export default function SwarmPage({ slug }: { slug: string }) {
  const me = useMe();
  const router = useRouter();
  const { modal, toast } = useUI();
  const [sw, setSw] = useState<Swarm | null | undefined>(undefined);
  const [members, setMembers] = useState<Member[]>([]);
  const [live, setLive] = useState<Live[]>([]);
  const [pubs, setPubs] = useState<PublishedRow[]>([]);
  const [builders, setBuilders] = useState<Builder[]>([]);
  const [assisters, setAssisters] = useState<Assister[]>([]);
  const [fleet, setFleet] = useState<Voyage[]>([]);
  // People asking to join (members see them all; you see your own).
  const [asks, setAsks] = useState<{ user_id: string; message: string | null; created_at: string }[]>([]);
  const people = usePeople([...members.map((m) => m.user_id), ...live.map((l) => l.builder_id), ...fleet.map((b) => b.created_by), ...asks.map((a) => a.user_id)]);

  const load = useCallback(async () => {
    const db = sb();
    const { data: s } = await db.from('swarms').select('id, slug, name, description, created_by').eq('slug', slug).maybeSingle();
    setSw((s as Swarm) ?? null);
    if (!s) return;
    const { data: m } = await db.from('swarm_members').select('user_id, role').eq('swarm_id', s.id).order('joined_at');
    const ids = ((m as Member[]) ?? []).map((x) => x.user_id);
    setMembers((m as Member[]) ?? []);
    const { data: rq } = await db.from('swarm_join_requests').select('user_id, message, created_at').eq('swarm_id', s.id).order('created_at');
    setAsks((rq as { user_id: string; message: string | null; created_at: string }[]) ?? []);
    const [l, p, b, a] = await Promise.all([
      db.from('sessions').select('id, title, builder_id, started_at, visibility, prompt_count, build_id').eq('live', true).in('builder_id', ids).order('started_at', { ascending: false }),
      db.from('published').select('id, builder_id, title, kind, path, language, lines, created_at, stars(count)').in('builder_id', ids).order('created_at', { ascending: false }).limit(12),
      db.rpc('leaderboard_builders', { p_swarm: s.id }),
      db.rpc('leaderboard_assists', { p_swarm: s.id }),
      // The Harbor's Fleet: Voyages private to this Harbor, and open Voyages captained by its members.
      db.from('builds').select('id, title, visibility, updated_at, created_by').or(`swarm_id.eq.${s.id},created_by.in.(${ids.join(',') || '00000000-0000-0000-0000-000000000000'})`).eq('status', 'open').order('updated_at', { ascending: false }).limit(12)
        .then((r) => setFleet((r.data as Voyage[]) ?? [])),
    ]);
    setLive((l.data as Live[]) ?? []);
    setPubs((p.data as unknown as PublishedRow[]) ?? []);
    setBuilders((b.data as Builder[]) ?? []);
    setAssisters((a.data as Assister[]) ?? []);
  }, [slug]);
  useEffect(() => { if (configured) load(); }, [load]);

  const mine = !!me && members.some((m) => m.user_id === me.id);
  const asked = !!me && asks.some((a) => a.user_id === me.id);
  const requestJoin = async () => {
    if (!me || !sw) return;
    const { error } = await sb().from('swarm_join_requests').insert({ swarm_id: sw.id, user_id: me.id });
    if (error && !/duplicate/i.test(error.message)) return toast(/swarm_join_requests/.test(error.message) ? 'Run the latest Tugboat migration in Supabase first' : `Couldn’t send the request: ${error.message}`);
    toast(`Asked to join ${sw.name}. A member will let you in.`); load();
  };
  const withdraw = async () => {
    if (!me || !sw) return;
    await sb().from('swarm_join_requests').delete().eq('swarm_id', sw.id).eq('user_id', me.id);
    load();
  };
  const approve = async (uid: string) => {
    if (!sw) return;
    const { error } = await sb().rpc('approve_join_request', { p_swarm: sw.id, p_user: uid });
    if (error) return toast(`Couldn’t let them in: ${error.message}`);
    toast(`${people(uid).name} is in ${sw.name}`); load();
  };
  const decline = async (uid: string) => {
    if (!sw) return;
    await sb().from('swarm_join_requests').delete().eq('swarm_id', sw.id).eq('user_id', uid);
    load();
  };
  const invite = () => sw && modal(<InviteForm swarm={sw} done={() => { modal(null); load(); }} />);
  const leave = async () => {
    if (!me || !sw || !confirm(`Leave ${sw.name}?`)) return;
    await sb().from('swarm_members').delete().eq('swarm_id', sw.id).eq('user_id', me.id);
    toast(`Left ${sw.name}`);
    router.push('/harbors');
  };
  const rate = useRate({ swarm: sw?.id ?? null, days: 30 });
  useKeys({ i: () => mine && invite(), Enter: () => live[0] && router.push(live[0].build_id ? `/v/${live[0].build_id}` : `/s/${live[0].id}`) }, [mine, sw, live]);

  if (!configured) return <NotConfigured />;
  if (sw === undefined) return <div className="empty"><p>Loading…</p></div>;
  if (!sw) return <div className="empty"><h2>No Harbor by that name</h2><p><Link href="/harbors">See your Harbors</Link></p></div>;

  return (
    <main className="page">
      <div className="band-row">
        <div>
          <span className="flourish">Harbor</span>
          <h1 style={{ margin: 0 }}>{sw.name}</h1>
          {sw.description && <p className="mute" style={{ margin: '4px 0 0' }}>{sw.description}</p>}
          {rate && rate.prompts > 0 && <div className="rates"><Rate value={rate.avg} label="Harbor · last 30 days" />{rate.now > 0 && <Rate value={rate.now} label="last hour" live />}</div>}
        </div>
        {mine ? (
          <div style={{ display: 'flex', gap: 8 }}>
            <button className="btn pri" onClick={invite}>Invite <kbd>I</kbd></button>
            <button className="btn" onClick={leave} data-key="l">Leave <kbd>L</kbd></button>
          </div>
        ) : me && (
          <div style={{ display: 'flex', gap: 8, alignItems: 'center' }}>
            {asked
              ? <><span className="badge">Request sent ✓</span><button className="btn" onClick={withdraw} data-key="c">Cancel request <kbd>C</kbd></button></>
              : <button className="btn pri" onClick={requestJoin} data-key="j">Request to join <kbd>J</kbd></button>}
          </div>
        )}
      </div>

      {mine && asks.length > 0 && (
        <div className="join-asks">
          <h3 style={{ margin: 0 }}>Asking to join</h3>
          {asks.map((a) => {
            const p = people(a.user_id);
            return (
              <div key={a.user_id} className="join-ask">
                <Avatar p={p} size={32} />
                <span style={{ flex: 1 }}><b>{p.name}</b> <span className="lbl">· {ago(a.created_at)}</span>{a.message ? <><br />{a.message}</> : null}</span>
                <button className="btn pri sm" onClick={() => approve(a.user_id)} data-key="y">Let them in <kbd>Y</kbd></button>
                <button className="btn sm" onClick={() => decline(a.user_id)} data-key="n">Decline <kbd>N</kbd></button>
              </div>
            );
          })}
        </div>
      )}

      {/* The Harbor itself: the crew standing on the quay, their Voyages moored in the slips below */}
      <section className="harbor" aria-label={`${sw.name}: its crew and its Voyages`}>
        <div className="quay">
          <div className="quay-sign"><span className="lbl">Harbor of</span><b>{sw.name}</b><span className="lbl">{members.length} aboard · {live.length} on deck</span></div>
          <div className="quay-crew">
            {[...members].sort((a, b) => Number(live.some((l) => l.builder_id === b.user_id)) - Number(live.some((l) => l.builder_id === a.user_id)) || (a.role === 'owner' ? -1 : 1)).map((m, k) => {
              const p = people(m.user_id);
              const isLive = live.some((l) => l.builder_id === m.user_id);
              return (
                <Link key={m.user_id} href={p.handle ? `/u/${p.handle}` : '#'} className={`dockhand ${isLive ? 'aboard' : ''}`} style={{ animationDelay: `${-k * 0.37}s` }} title={p.name}>
                  <span className="dockhand-face"><Avatar p={p} size={68} />{m.role === 'owner' && <span className="dockhand-cap" aria-label="Harbormaster">⚓</span>}</span>
                  <span className="dockhand-name">{p.name.split(' ')[0]}</span>
                  <span className="lbl">{isLive ? <span className="ondeck">on deck</span> : m.role === 'owner' ? 'harbormaster' : 'crew'}</span>
                </Link>
              );
            })}
          </div>
        </div>
        <div className="slips">
          {fleet.length === 0 ? <p className="slips-empty">The slips are empty. Start a New Voyage from Build (3) and moor it in {sw.name}.</p>
            : fleet.map((b, k) => {
              const onDeck = live.filter((l) => l.build_id === b.id).length;
              const file = onDeck ? 'tug' : ['sailboat', 'ferry', 'tug', 'cargo', 'sailboat', 'dinghy'][(b.id.charCodeAt(0) + k) % 6];
              return (
                <Link key={b.id} href={`/v/${b.id}`} className={`slip ${onDeck ? 'busy' : ''}`}>
                  <span className="slip-post l" /><span className="slip-post r" />
                  {/* eslint-disable-next-line @next/next/no-img-element */}
                  <img src={`/art/fleet/${file}.svg`} alt="" className="slip-ship" style={{ animationDelay: `${-k * 0.6}s` }} />
                  <span className="slip-tag">
                    <b>{b.title}</b>
                    <span className="lbl">{onDeck ? <><span className="live" /> {onDeck} on deck</> : `in port · ${ago(b.updated_at)}`}{b.visibility === 'private' ? ' · private' : ''}</span>
                    <span className="slip-cap"><Avatar p={people(b.created_by)} size={18} /> Captain {people(b.created_by).name.split(' ')[0]}</span>
                  </span>
                </Link>
              );
            })}
        </div>
      </section>

      <h2 className="band-h">On deck now</h2>
      {live.length === 0 ? <p className="note">Nobody in {sw.name} is on deck.</p> : (
        <ol className="timeline">
          {live.map((l, k) => (
            <li key={l.id}>
              <Link href={l.build_id ? `/v/${l.build_id}` : `/s/${l.id}`}>{l.title}</Link>
              <span className="lbl"> · {people(l.builder_id).name} · {l.prompt_count} prompts · started {ago(l.started_at)}{l.visibility === 'private' ? ' · private' : ''}</span>
              {k === 0 && <span className="lbl"> · <kbd>Enter</kbd></span>}
            </li>
          ))}
        </ol>
      )}

      <ShippedSea arts={pubs} who={people} title={`Sailed out of ${sw.name}`} blurb="Every Vessel this Harbor launched. Click a ship to see its builder’s Vessels." />

      <section className="boards">
        <div className="board">
          <h2 className="band-h">Builders</h2>
          {builders.length ? (
            <table><thead><tr><th>#</th><th>Builder</th><th className="n">★</th><th className="n">Launched</th></tr></thead>
              <tbody>{builders.map((r, k) => <tr key={r.user_id}><td className="mono">{k + 1}</td><td><Link href={`/u/${r.handle}`}>{r.display_name}</Link></td><td className="n">{r.stars}</td><td className="n">{r.published}</td></tr>)}</tbody></table>
          ) : <p className="note">No rankings yet.</p>}
        </div>
        <div className="board">
          <h2 className="band-h">Assists</h2>
          {assisters.length ? (
            <table><thead><tr><th>#</th><th>Viewer</th><th className="n">Assists</th><th className="n">Points</th></tr></thead>
              <tbody>{assisters.map((r, k) => <tr key={r.user_id}><td className="mono">{k + 1}</td><td><Link href={`/u/${r.handle}`}>{r.display_name}</Link></td><td className="n">{r.assists}</td><td className="n">{r.points}</td></tr>)}</tbody></table>
          ) : <p className="note">No assists yet.</p>}
        </div>
      </section>
    </main>
  );
}

function InviteForm({ swarm, done }: { swarm: Swarm; done: () => void }) {
  const me = useMe();
  const { toast } = useUI();
  const [link, setLink] = useState<string | null>(null);
  const [email, setEmail] = useState('');
  const [phone, setPhone] = useState('');
  const [who, setWho] = useState('');

  useEffect(() => {
    sb().rpc('create_swarm_invite_link', { p_swarm: swarm.id }).then(({ data, error }) => {
      if (error || !data) return toast('Could not make an invite link');
      setLink(`${window.location.origin}/join/${data}`);
    });
  }, [swarm.id, toast]);

  const message = link ? `Come aboard: join ${swarm.name} on Tugboat, where we build with Claude together: ${link}` : '';
  const mail = `mailto:${encodeURIComponent(email.trim())}?subject=${encodeURIComponent(`Join ${swarm.name} on Tugboat`)}&body=${encodeURIComponent(message)}`;
  const text = `sms:${phone.replace(/[^0-9+]/g, '')}${/iPhone|iPad|Mac/.test(typeof navigator !== 'undefined' ? navigator.userAgent : '') ? '&' : '?'}body=${encodeURIComponent(message)}`;
  const copy = async () => { try { await navigator.clipboard.writeText(link!); toast('Link copied'); } catch { toast('Select and copy it'); } };
  const byHandle = async () => {
    const h = who.trim().replace(/^@/, '').toLowerCase();
    const { data: p } = await sb().from('profiles').select('id, display_name').eq('handle', h).maybeSingle();
    if (!p) return toast('No one with that handle yet. Send them the link instead.');
    const { error } = await sb().from('swarm_invites').insert({ swarm_id: swarm.id, user_id: p.id, invited_by: me!.id });
    if (error) return toast(/duplicate/i.test(error.message) ? 'Already invited' : 'They may already be in');
    toast(`Invited ${p.display_name}`);
    done();
  };

  return (
    <div className="form">
      <h3 style={{ margin: 0 }}>Invite to {swarm.name}</h3>
      <p className="note" style={{ margin: 0 }}>Anyone who opens this link and signs in joins the Harbor. It works for 14 days, for as many people as you send it to.</p>
      <div style={{ display: 'flex', gap: 8 }}>
        <input className="field mono" readOnly value={link ?? 'Making a link…'} onFocus={(e) => e.currentTarget.select()} />
        <button className="btn" disabled={!link} onClick={copy} data-key="c">Copy <kbd>C</kbd></button>
      </div>
      <form style={{ display: 'flex', gap: 8 }} onSubmit={(e) => { e.preventDefault(); if (link) window.location.href = mail; }}>
        <input className="field" type="email" value={email} onChange={(e) => setEmail(e.target.value)} placeholder="Their email (optional)" autoFocus />
        <button className="btn pri" disabled={!link}>Email <kbd>⏎</kbd></button>
      </form>
      <form style={{ display: 'flex', gap: 8 }} onSubmit={(e) => { e.preventDefault(); if (link) window.location.href = text; }}>
        <input className="field" type="tel" value={phone} onChange={(e) => setPhone(e.target.value)} placeholder="Their phone number (optional)" />
        <button className="btn pri" disabled={!link}>Text <kbd>⏎</kbd></button>
      </form>
      <form style={{ display: 'flex', gap: 8 }} onSubmit={(e) => { e.preventDefault(); byHandle(); }}>
        <input className="field" value={who} onChange={(e) => setWho(e.target.value)} placeholder="Already on Tugboat? @handle" />
        <button className="btn">Invite <kbd>⏎</kbd></button>
      </form>
      <p className="note" style={{ margin: 0 }}>Email and Text open your own mail and Messages apps with the invite written for you.</p>
    </div>
  );
}
