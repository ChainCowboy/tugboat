'use client';
import Link from 'next/link';
import { useEffect, useState } from 'react';
import { sb, configured } from '@/lib/supabase';
import { PlayScreen } from './SeaTrial';
import { NotConfigured, useMe } from './ui';

type Game = { title: string; content: string; sessionId: string | null; builderId: string | null; back: string | null };

/** The play page: the game full-window, with its room, board and notes beside it. */
export default function PlayPage({ kind, id }: { kind: 'a' | 'p'; id: string }) {
  const me = useMe();
  const [g, setG] = useState<Game | null | undefined>(undefined);
  useEffect(() => {
    if (!configured) return;
    (async () => {
      const db = sb();
      if (kind === 'a') {
        const { data: a } = await db.from('artifacts').select('path, content, session_id').eq('id', id).maybeSingle();
        if (!a) return setG(null);
        const { data: s } = await db.from('sessions').select('builder_id, build_id').eq('id', a.session_id).maybeSingle();
        setG({ title: a.path.split('/').pop() || a.path, content: a.content, sessionId: a.session_id, builderId: s?.builder_id ?? null, back: s?.build_id ? `/b/${s.build_id}` : `/s/${a.session_id}` });
      } else {
        const { data: p } = await db.from('published').select('title, content, session_id, builder_id, path').eq('id', id).maybeSingle();
        if (!p || !p.content) return setG(null);
        setG({ title: p.title, content: p.content, sessionId: p.session_id, builderId: p.builder_id, back: `/v/${id}` });
      }
    })();
  }, [kind, id, me?.id]);
  if (!configured) return <NotConfigured />;
  if (g === undefined) return <div className="empty"><p>Loading the game…</p></div>;
  if (!g) return <div className="empty"><h2>Can’t open this game</h2><p>It may be private, or you may need to <Link href="/login">sign in</Link> first.</p></div>;
  return (
    <main className="play-page">
      {g.back && <Link href={g.back} className="lbl">← Back to where it was built</Link>}
      <div className="play-frame">
        <PlayScreen title={g.title} content={g.content} artifactId={kind === 'a' ? id : undefined} publishedId={kind === 'p' ? id : undefined} sessionId={g.sessionId} builderId={g.builderId} />
      </div>
    </main>
  );
}
