'use client';
/**
 * The ship's bell: when someone you follow launches something, the bell rings (ding-ding, ding-ding) and a card drops
 * in at the top right with a Play button. Lasts 15 seconds unless you point at it. Only public launches you can see.
 */
import Link from 'next/link';
import { useEffect, useRef, useState } from 'react';
import { sb, configured } from '@/lib/supabase';
import { sound } from './sound';
import { Avatar, useMe, usePeople } from './ui';

type Launch = { id: string; title: string; builder_id: string };

export default function ShipsBell() {
  const me = useMe();
  const follows = useRef<Set<string>>(new Set());
  const [ring, setRing] = useState<Launch | null>(null);
  const hold = useRef(false);
  const people = usePeople([ring?.builder_id]);
  useEffect(() => {
    if (!me || !configured) return;
    const db = sb();
    db.from('follows').select('followee_id').eq('follower_id', me.id).then(({ data }) => { follows.current = new Set((data ?? []).map((r) => r.followee_id as string)); });
    const ch = db.channel(`ships-bell:${me.id}`)
      .on('postgres_changes', { event: 'INSERT', schema: 'public', table: 'follows', filter: `follower_id=eq.${me.id}` }, (e) => { follows.current.add((e.new as { followee_id: string }).followee_id); })
      .on('postgres_changes', { event: 'INSERT', schema: 'public', table: 'published' }, (e) => {
        const l = e.new as Launch & { visibility?: string };
        if (!follows.current.has(l.builder_id) || l.visibility === 'private') return;
        setRing({ id: l.id, title: l.title, builder_id: l.builder_id });
        sound.shipsBell();
      })
      .subscribe();
    return () => { db.removeChannel(ch); };
  }, [me?.id]); // eslint-disable-line react-hooks/exhaustive-deps
  useEffect(() => {
    if (!ring) return;
    const t = setInterval(() => { if (!hold.current) setRing(null); }, 15_000);
    return () => clearInterval(t);
  }, [ring]);
  if (!ring) return null;
  const p = people(ring.builder_id);
  return (
    <aside className="ships-bell" role="status" onMouseEnter={() => (hold.current = true)} onMouseLeave={() => (hold.current = false)}>
      <span className="ships-bell-icon" aria-hidden>🔔</span>
      <Avatar p={p} size={36} />
      <span className="ships-bell-main">
        <span className="lbl">{p.name.split(' ')[0]} just launched</span>
        <b>{ring.title}</b>
      </span>
      <Link className="btn play" href={`/a/${ring.id}`} onClick={() => setRing(null)}>▶ Play</Link>
      <button className="welcome-x" onClick={() => setRing(null)} aria-label="Dismiss">✕</button>
    </aside>
  );
}
