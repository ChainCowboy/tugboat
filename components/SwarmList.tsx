'use client';
import Link from 'next/link';
import { useRouter } from 'next/navigation';
import { useCallback, useEffect, useState } from 'react';
import { sb, configured } from '@/lib/supabase';
import { NotConfigured, useKeys, useMe, useUI } from './ui';

type Row = { id: string; slug: string; name: string; description: string | null; members: number; live: number };
type Invite = { swarm_id: string; swarms: { name: string; slug: string } | null };
const LETTERS = 'abcdefghijklmnopqrstuvwxyz';

/** Your Harbors, one letter each. Press the letter to open it; N starts a new one. */
export default function SwarmList() {
  const me = useMe();
  const router = useRouter();
  const { modal, toast } = useUI();
  const [rows, setRows] = useState<Row[] | null>(null);
  const [invites, setInvites] = useState<Invite[]>([]);

  const load = useCallback(async () => {
    if (!me) return;
    const db = sb();
    const [m, inv] = await Promise.all([
      db.from('swarm_members').select('swarms(id, slug, name, description, swarm_members(user_id))').eq('user_id', me.id).order('joined_at'),
      db.from('swarm_invites').select('swarm_id, swarms(name, slug)').eq('user_id', me.id),
    ]);
    type Raw = { swarms: { id: string; slug: string; name: string; description: string | null; swarm_members: { user_id: string }[] } | null };
    const swarms = ((m.data as unknown as Raw[]) ?? []).map((r) => r.swarms!).filter(Boolean);
    const everyone = [...new Set(swarms.flatMap((s) => s.swarm_members.map((x) => x.user_id)))];
    const { data: live } = everyone.length
      ? await db.from('sessions').select('builder_id').eq('live', true).in('builder_id', everyone)
      : { data: [] as { builder_id: string }[] };
    const liveSet = new Set((live ?? []).map((x) => x.builder_id));
    setRows(swarms.map((s) => ({
      id: s.id, slug: s.slug, name: s.name, description: s.description,
      members: s.swarm_members.length, live: s.swarm_members.filter((x) => liveSet.has(x.user_id)).length,
    })));
    setInvites((inv.data as unknown as Invite[]) ?? []);
  }, [me]);
  useEffect(() => { if (configured) load(); }, [load]);

  const create = () => modal(<CreateSwarm />);
  const accept = async (id: string, slug?: string) => {
    const { error } = await sb().rpc('accept_swarm_invite', { p_swarm: id });
    if (error) return toast('Could not join');
    toast('You’re in');
    slug ? router.push(`/harbors/${slug}`) : load();
  };
  const keys: Record<string, () => void> = { '+': create, '=': create, n: create };
  (rows ?? []).slice(0, 26).forEach((r, k) => {
    // n is "new", m is mute and k is the Crow's Nest; skip them so the letters stay predictable.
    const letter = LETTERS.replace(/[kmn]/g, '')[k];
    if (letter) keys[letter] = () => router.push(`/harbors/${r.slug}`);
  });
  useKeys(keys, [rows]);

  if (!configured) return <NotConfigured />;
  const letters = LETTERS.replace(/[kmn]/g, '');
  return (
    <main className="page" style={{ maxWidth: 760 }}>
      <div className="band-row">
        <div>
          <span className="flourish">All hands</span>
          <h1 style={{ margin: 0 }}>Your Harbors</h1>
        </div>
        <button className="btn pri" onClick={create}>New Harbor <kbd>N</kbd></button>
      </div>
      <p className="mute" style={{ marginTop: 4 }}>A Harbor is your team’s home port: you see each other’s private Voyages, your Fleet moors here together, and you get your own leaderboard. Anyone can start one and invite anyone.</p>

      {invites.length > 0 && (
        <div className="invites">
          {invites.map((i) => (
            <div key={i.swarm_id} className="invite">
              <span>You’re invited to <b>{i.swarms?.name}</b></span>
              <button className="btn sm pri" onClick={() => accept(i.swarm_id, i.swarms?.slug)} data-key="y">Join <kbd>Y</kbd></button>
              <button className="btn sm" onClick={async () => { await sb().from('swarm_invites').delete().eq('swarm_id', i.swarm_id).eq('user_id', me!.id); load(); }} data-key="x">Decline <kbd>X</kbd></button>
            </div>
          ))}
        </div>
      )}

      {!rows ? <p className="note">Loading…</p> : rows.length === 0 ? (
        <div className="empty" style={{ minHeight: 220 }}>
          <h2>No Harbors yet</h2>
          <p>Start one for your team, a club, or your friends.</p>
          <button className="btn pri" onClick={create}>Start a Harbor <kbd>N</kbd></button>
        </div>
      ) : (
        <ol className="swarm-list">
          {rows.map((r, k) => (
            <li key={r.id}>
              <Link href={`/harbors/${r.slug}`} className="swarm-row">
                <kbd className="swarm-key">{letters[k] ?? '·'}</kbd>
                <span className="swarm-name">{r.name}</span>
                {r.description && <span className="mute swarm-desc">{r.description}</span>}
                <span className="lbl swarm-meta">{r.members} {r.members === 1 ? 'member' : 'members'}{r.live > 0 && <> · <span style={{ color: 'var(--acc)' }}><span className="live" /> {r.live} on deck</span></>}</span>
              </Link>
            </li>
          ))}
        </ol>
      )}
    </main>
  );
}

function CreateSwarm() {
  const router = useRouter();
  const { modal, toast } = useUI();
  const [name, setName] = useState('');
  const [desc, setDesc] = useState('');
  const save = async () => {
    if (name.trim().length < 2) return toast('Give it a name');
    const { data, error } = await sb().rpc('create_swarm', { p_name: name.trim(), p_description: desc.trim() || null });
    if (error || !data) return toast('Could not create it');
    modal(null);
    router.push(`/harbors/${data}`);
  };
  return (
    <form className="form" onSubmit={(e) => { e.preventDefault(); save(); }}>
      <h3 style={{ margin: 0 }}>Start a Harbor</h3>
      <label>Name<input className="field" autoFocus maxLength={60} value={name} onChange={(e) => setName(e.target.value)} placeholder="the boys" /></label>
      <label>What’s it for? <span className="note">optional</span><input className="field" maxLength={200} value={desc} onChange={(e) => setDesc(e.target.value)} placeholder="Weekend builds" /></label>
      <div><button className="btn pri">Create <kbd>⏎</kbd></button></div>
    </form>
  );
}
