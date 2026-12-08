'use client';
import { useCallback, useEffect, useState } from 'react';
import { sb, configured } from '@/lib/supabase';
import { ago, NotConfigured, useMe, useNames, useUI } from '@/components/ui';

type B = { user_id: string; display_name: string; verified: number; awaiting: number };
type A = { user_id: string; display_name: string; assists: number; points: number };
type Ship = { id: string; builder_id: string; what: string; link: string | null; created_at: string; sessions: { title: string } | null };

export default function Leaderboard() {
  const me = useMe();
  const { toast } = useUI();
  const [builders, setBuilders] = useState<B[] | null>(null);
  const [assists, setAssists] = useState<A[] | null>(null);
  const [ships, setShips] = useState<Ship[]>([]);
  const [vouches, setVouches] = useState<{ ship_id: string; user_id: string }[]>([]);
  const name = useNames(ships.map((s) => s.builder_id));

  const load = useCallback(async () => {
    const db = sb();
    const [b, a, s] = await Promise.all([
      db.rpc('leaderboard_builders'),
      db.rpc('leaderboard_assists'),
      db.from('ships').select('id, builder_id, what, link, created_at, sessions(title)').order('created_at', { ascending: false }).limit(40),
    ]);
    setBuilders((b.data as B[]) ?? []);
    setAssists((a.data as A[]) ?? []);
    const list = (s.data as unknown as Ship[]) ?? [];
    setShips(list);
    if (list.length) {
      const { data } = await db.from('vouches').select('ship_id, user_id').in('ship_id', list.map((x) => x.id));
      setVouches(data ?? []);
    }
  }, []);

  useEffect(() => {
    if (!configured) return;
    load();
    const db = sb();
    const ch = db.channel('leaderboard')
      .on('postgres_changes', { event: '*', schema: 'public', table: 'ships' }, load)
      .on('postgres_changes', { event: '*', schema: 'public', table: 'vouches' }, load)
      .subscribe();
    return () => { db.removeChannel(ch); };
  }, [load]);

  if (!configured) return <NotConfigured />;
  const vouch = async (id: string) => {
    const { error } = await sb().from('vouches').insert({ ship_id: id, user_id: me!.id });
    toast(error ? 'Could not vouch' : 'Vouched');
    load();
  };

  return (
    <main className="page">
      <div className="boards">
        <section className="board">
          <h2>Builders</h2>
          <p>Ranked by verified ships. A ship counts once two teammates vouch they saw it work.</p>
          {!builders ? <p className="mute">Loading…</p> : builders.length ? (
            <table><thead><tr><th>#</th><th>Builder</th><th className="n">Verified</th><th className="n">Awaiting</th></tr></thead>
              <tbody>{builders.map((r, i) => <tr key={r.user_id}><td className="mono">{i + 1}</td><td>{r.user_id === me?.id ? 'You' : r.display_name}</td><td className="n">{r.verified}</td><td className="n">{r.awaiting}</td></tr>)}</tbody></table>
          ) : <p className="note">No ships yet. Build something and hit Ship it.</p>}
        </section>
        <section className="board">
          <h2>Assists</h2>
          <p>Viewers earn an assist when a builder uses their suggested prompt: 1 point, 3 if that session goes on to a verified ship.</p>
          {!assists ? <p className="mute">Loading…</p> : assists.length ? (
            <table><thead><tr><th>#</th><th>Viewer</th><th className="n">Assists</th><th className="n">Points</th></tr></thead>
              <tbody>{assists.map((r, i) => <tr key={r.user_id}><td className="mono">{i + 1}</td><td>{r.user_id === me?.id ? 'You' : r.display_name}</td><td className="n">{r.assists}</td><td className="n">{r.points}</td></tr>)}</tbody></table>
          ) : <p className="note">No assists yet. Suggest a prompt while watching.</p>}
        </section>
      </div>
      <section className="board">
        <h2>Recent ships</h2>
        <p>Saw it work? Vouch for it. You can&apos;t vouch for your own.</p>
        {ships.length === 0 && <p className="note">Nothing shipped yet.</p>}
        {ships.map((s) => {
          const vs = vouches.filter((v) => v.ship_id === s.id && v.user_id !== s.builder_id);
          const mine = vs.some((v) => v.user_id === me?.id);
          return (
            <div className="ship" key={s.id}>
              <div>
                <div className="w">{s.what}</div>
                <div className="lbl">{name(s.builder_id)}{s.sessions?.title ? ` · ${s.sessions.title}` : ''} · {ago(s.created_at)}{s.link && <> · <a href={s.link} target="_blank" rel="noopener noreferrer">see it</a></>}</div>
              </div>
              <div style={{ display: 'flex', gap: 8, alignItems: 'center' }}>
                <span className={`badge ${vs.length >= 2 ? 'ok' : ''}`}>{vs.length >= 2 ? 'Verified' : `${vs.length} of 2 vouches`}</span>
                {s.builder_id !== me?.id && <button className="btn sm" disabled={mine} onClick={() => vouch(s.id)}>{mine ? 'Vouched' : 'Vouch'}</button>}
              </div>
            </div>
          );
        })}
      </section>
    </main>
  );
}
