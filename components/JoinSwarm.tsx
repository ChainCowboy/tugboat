'use client';
import Link from 'next/link';
import { useRouter } from 'next/navigation';
import { useEffect, useState } from 'react';
import { sb, configured } from '@/lib/supabase';
import { NotConfigured, useKeys, useUI, guestBlocked } from './ui';

type Info = { slug: string; name: string; description: string | null; invited_by: string; members: number; already: boolean };

/** Where an emailed or texted Harbor invite lands. */
export default function JoinSwarm({ token }: { token: string }) {
  const router = useRouter();
  const { toast } = useUI();
  const [info, setInfo] = useState<Info | null | undefined>(undefined);
  useEffect(() => {
    if (!configured) return;
    sb().rpc('swarm_invite_link_info', { p_token: token }).then(({ data }) => setInfo(((data as Info[]) ?? [])[0] ?? null));
  }, [token]);
  const join = async () => {
    if (guestBlocked('join this Harbor')) return;
    const { data, error } = await sb().rpc('join_swarm_with_link', { p_token: token });
    if (error || !data) return toast('That invite expired. Ask for a new one.');
    toast(`Welcome to ${info?.name ?? 'the Harbor'}`);
    router.push(`/harbors/${data}`);
  };
  useKeys({ Enter: () => info && !info.already && join() }, [info]);

  if (!configured) return <NotConfigured />;
  if (info === undefined) return <div className="empty"><p>Loading…</p></div>;
  if (!info) return <div className="empty"><h2>This invite expired</h2><p>Invite links last 14 days. Ask whoever sent it for a new one.</p></div>;
  return (
    <main className="empty" style={{ minHeight: '70vh' }}>
      <span className="flourish">You&apos;re invited</span>
      <h2>{info.name}</h2>
      {info.description && <p>{info.description}</p>}
      <p>{info.invited_by} invited you to join their Harbor on Tugboat · {info.members} {info.members === 1 ? 'member' : 'members'}</p>
      {info.already ? <Link className="btn pri" href={`/harbors/${info.slug}`} data-key="o">You&apos;re already in. Open it <kbd>O</kbd></Link>
        : <button className="btn pri" onClick={join}>Join {info.name} <kbd>Enter</kbd></button>}
    </main>
  );
}
