'use client';
import Link from 'next/link';
import { configured } from '@/lib/supabase';
import { useLiveSessions } from '@/components/data';
import { ago, dur, NotConfigured, prettyModel, useNames, useTick } from '@/components/ui';

/** Private projects you were invited to: a check-in board, not a feed. */
export default function Team() {
  useTick();
  const list = useLiveSessions('private');
  const name = useNames((list ?? []).map((s) => s.builder_id));
  if (!configured) return <NotConfigured />;
  return (
    <main className="page">
      <div>
        <h1>Team check-in</h1>
        <p className="mute" style={{ margin: 0 }}>Private projects you&apos;re part of. Only people the builder invited can open them.</p>
      </div>
      {!list ? <p className="mute">Loading…</p> : list.length === 0 ? (
        <div className="empty"><h2>No private projects live</h2><p>When a teammate goes live privately and invites you, it shows up here.</p></div>
      ) : (
        <div className="cards">
          {list.map((s) => (
            <Link key={s.id} className="tcard" href={`/s/${s.id}`}>
              <span className="kicker"><span className="live" /> {name(s.builder_id)} · {dur(s.started_at)}</span>
              <h3>{s.title}</h3>
              <div className="row"><span><b>{s.prompt_count}</b> prompts</span><span><b>{s.wpm ?? '—'}</b> wpm</span><span>{prettyModel(s.model)}</span></div>
              <span className="lbl">Last activity {ago(s.updated_at)}</span>
            </Link>
          ))}
        </div>
      )}
    </main>
  );
}
