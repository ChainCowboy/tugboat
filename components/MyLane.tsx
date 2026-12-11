'use client';
/**
 * Your prompt box, everywhere: while your tug is attached, what you type in Claude shows here at the bottom of
 * every Tugboat page (home, Harbors, profiles…), not just inside the Voyage. Click it to go to the Voyage.
 * The Voyage room shows its own lanes, so this one stays out of the way there.
 */
import Link from 'next/link';
import { usePathname } from 'next/navigation';
import { useEffect, useState } from 'react';
import { sb, configured } from '@/lib/supabase';
import { Lane } from './BuildRoom';
import { useTugs } from './TugSprite';
import { useMe, usePeople } from './ui';
import type { Prompt, Session } from './data';

export default function MyLane() {
  const me = useMe();
  const path = usePathname();
  const [s, setS] = useState<Session | null>(null);
  const [prompts, setPrompts] = useState<Prompt[]>([]);
  useEffect(() => {
    if (!configured || !me) return;
    let alive = true;
    const load = async () => {
      const { data } = await sb().from('sessions').select('*').eq('builder_id', me.id).eq('live', true).order('updated_at', { ascending: false }).limit(1);
      const cur = ((data as Session[]) ?? [])[0] ?? null;
      if (!alive) return;
      setS(cur);
      if (cur) {
        const { data: p } = await sb().from('prompts').select('*').eq('session_id', cur.id).eq('status', 'working').limit(1);
        if (alive) setPrompts((p as Prompt[]) ?? []);
      }
    };
    load();
    const t = setInterval(load, 5000);
    return () => { alive = false; clearInterval(t); };
  }, [me]);
  const people = usePeople([me?.id]);
  const tugs = useTugs([me?.id]);
  if (!s || !me) return null;
  const inRoom = (s.build_id && path.startsWith(`/v/${s.build_id}`)) || path.startsWith(`/s/${s.id}`) || path.startsWith('/login');
  if (inRoom) return null;
  return (
    <div className="my-lane" role="region" aria-label="Your prompt box">
      <Link href={s.build_id ? `/v/${s.build_id}` : `/s/${s.id}`} className="my-lane-go" title="Go to your Voyage">
        <span className="lbl"><span className="live" /> On the line · {s.title}</span><span className="lbl">Open the Voyage →</span>
      </Link>
      <Lane s={s} who={people(me.id)} tone={0} mine prompts={prompts} tug={tugs(me.id)} />
    </div>
  );
}
