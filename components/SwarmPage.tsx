'use client';
import Link from 'next/link';
import { useRouter } from 'next/navigation';
import { useCallback, useEffect, useState } from 'react';
import { sb, configured } from '@/lib/supabase';
import { type PublishedRow } from './Explore';
import ShippedSea from './ShippedSea';
import HarborScene from './HarborScene';
import { COURSES, etaLabel } from './Mission';
import { ago, Avatar, NotConfigured, useKeys, useMe, usePeople, useUI, Rate, useRate, guestBlocked } from './ui';
import { useDeleteVoyage } from './DeleteVoyage';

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
      db.from('published').select('id, builder_id, title, kind, path, language, lines, created_at, stars(count)').in('builder_id', ids).order('created_at', { ascending: false }).limit(40),
      db.rpc('leaderboard_builders', { p_swarm: s.id }),
      db.rpc('leaderboard_assists', { p_swarm: s.id }),
      // The Harbor's Fleet: Voyages private to this Harbor, and open Voyages captained by its members.
      db.from('builds').select('*').or(`swarm_id.eq.${s.id},created_by.in.(${ids.join(',') || '00000000-0000-0000-0000-000000000000'})`).eq('status', 'open').order('updated_at', { ascending: false }).limit(10)
        .then((r) => setFleet((r.data as Voyage[]) ?? [])),
    ]);
    setLive((l.data as Live[]) ?? []);
    setPubs((p.data as unknown as PublishedRow[]) ?? []);
    setBuilders((b.data as Builder[]) ?? []);
    setAssisters((a.data as Assister[]) ?? []);
  }, [slug]);
  useEffect(() => { if (configured) load(); }, [load]);

  const mine = !!me && members.some((m) => m.user_id === me.id);
  // Launches from the last day sail in the Harbor's bay; after that they move on to "Sailed out of …"
  const dayAgo = Date.now() - 864e5;
  const today = pubs.filter((p) => new Date(p.created_at).getTime() > dayAgo);
  const older = pubs.filter((p) => new Date(p.created_at).getTime() <= dayAgo);
  const asked = !!me && asks.some((a) => a.user_id === me.id);
  const requestJoin = async () => {
    if (!me || !sw) return;
    if (guestBlocked('join a Harbor')) return;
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

      <HarborScene name={sw.name} people={people}
        hands={members.map((m) => { const l = live.find((x) => x.builder_id === m.user_id); return { id: m.user_id, owner: m.role === 'owner', live: !!l, voyage: l?.build_id ?? null }; })}
        voyages={fleet.map((b) => ({ ...b, onDeck: live.filter((l) => l.build_id === b.id).length }))}
        launched={today} />

      <VoyageBoard voyages={fleet} live={live} people={people} me={me?.id ?? null} onDeleted={load} />

      <h2 className="band-h" data-flag="live">On deck now</h2>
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

      <ShippedSea arts={older} who={people} title={`Sailed out of ${sw.name}`} blurb="Everything this Harbor launched. Click a ship to see its builder’s launches." />

      <section className="boards">
        <div className="board">
          <h2 className="band-h" data-flag="builders">Builders</h2>
          {builders.length ? (
            <table><thead><tr><th>#</th><th>Builder</th><th className="n">★</th><th className="n">Launched</th></tr></thead>
              <tbody>{builders.map((r, k) => <tr key={r.user_id}><td className="mono">{k + 1}</td><td><Link href={`/u/${r.handle}`}>{r.display_name}</Link></td><td className="n">{r.stars}</td><td className="n">{r.published}</td></tr>)}</tbody></table>
          ) : <p className="note">No rankings yet.</p>}
        </div>
        <div className="board">
          <h2 className="band-h" data-flag="assists">Assists</h2>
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

/** The Harbor's chart room: every Voyage at a glance, like a project portfolio. Mission, course, ETA, progress. */
function VoyageBoard({ voyages, live, people, me, onDeleted }: { me: string | null; onDeleted: () => void; voyages: (Voyage & { mission?: string | null; course?: string; eta?: string | null })[]; live: { build_id: string | null; builder_id: string }[]; people: (id: string) => { name: string; handle: string | null; avatar: string | null } }) {
  const [work, setWork] = useState<Record<string, { done: number; doing: number; total: number; late: number }>>({});
  const del = useDeleteVoyage();
  const ids = voyages.map((v) => v.id).join(',');
  useEffect(() => {
    if (!configured || !ids) return;
    sb().from('todos').select('build_id, done, status, due').in('build_id', ids.split(',')).then(({ data }) => {
      const m: Record<string, { done: number; doing: number; total: number; late: number }> = {};
      const today = new Date().toISOString().slice(0, 10);
      (data ?? []).forEach((t: { build_id: string; done: boolean; status?: string; due?: string | null }) => {
        const w = (m[t.build_id] ??= { done: 0, doing: 0, total: 0, late: 0 });
        w.total++; if (t.done) w.done++; else if (t.status === 'doing') w.doing++;
        if (!t.done && t.due && t.due < today) w.late++;
      });
      setWork(m);
    });
  }, [ids]);
  if (!voyages.length) return null;
  return (
    <section className="vboard">
      <div className="band-row"><h2 className="band-h" data-flag="maps">The chart room</h2><span className="lbl">Every Voyage at a glance: its mission, course, ETA and how much of the work board is done</span></div>
      <div className="vboard-table" role="table">
        <div className="vb-row vb-head" role="row"><span>Voyage</span><span>Course</span><span>ETA</span><span>Work board</span><span>Captain</span><span>On deck</span><span /></div>
        {voyages.map((v) => {
          const c = COURSES.find((x) => x.id === (v.course ?? 'on_course'))!, e = etaLabel(v.eta), w = work[v.id], deck = live.filter((l) => l.build_id === v.id);
          return (
            <Link key={v.id} href={`/v/${v.id}`} className="vb-row" role="row">
              <span className="vb-title"><b>{v.title}</b><span className="lbl">{v.mission ? v.mission.slice(0, 110) + (v.mission.length > 110 ? '…' : '') : 'No mission set yet'}</span></span>
              <span className={`vb-course c-${c.id}`}>{c.icon} {c.label}</span>
              <span className={`vb-eta ${e?.late ? 'late' : e?.soon ? 'soon' : ''}`}>{e ? e.text.split(' · ')[0] : '—'}</span>
              <span className="vb-work">{w ? <><span className="mp-bar"><span className="mp-done" style={{ width: `${(w.done / w.total) * 100}%` }} /><span className="mp-doing" style={{ width: `${(w.doing / w.total) * 100}%` }} /></span><span className="lbl">{w.done}/{w.total} done{w.late ? ` · ${w.late} late` : ''}</span></> : <span className="lbl">no cards yet</span>}</span>
              <span className="vb-cap"><Avatar p={people(v.created_by)} size={22} /> {people(v.created_by).name.split(' ')[0]}</span>
              <span>{deck.length ? <span className="stack">{deck.map((d) => <Avatar key={d.builder_id} p={people(d.builder_id)} size={22} />)}</span> : <span className="lbl">{ago(v.updated_at)}</span>}</span>
              <span>{v.created_by === me && <button className="vb-del" title={`Delete ${v.title}`} aria-label={`Delete ${v.title}`}
                onClick={(e) => { e.preventDefault(); e.stopPropagation(); del({ id: v.id, title: v.title }, onDeleted); }}>🗑</button>}</span>
            </Link>
          );
        })}
      </div>
    </section>
  );
}
