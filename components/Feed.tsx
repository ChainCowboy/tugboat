'use client';
import Link from 'next/link';
import { useEffect, useState } from 'react';
import { configured } from '@/lib/supabase';
import { useLiveSessions } from './data';
import SessionView from './SessionView';
import { NotConfigured, useKeys, useNames, useUI } from './ui';

/** The public feed: one live build at a time; N or → jumps to the next. */
export default function Feed({ startId }: { startId?: string }) {
  const list = useLiveSessions('public');
  const { toast } = useUI();
  const [id, setId] = useState<string | null>(startId ?? null);
  const name = useNames((list ?? []).map((s) => s.builder_id));

  useEffect(() => {
    if (!list || !list.length) return;
    if (!id || (!startId && !list.find((s) => s.id === id))) setId(list[0].id);
  }, [list, id, startId]);

  const i = list ? list.findIndex((s) => s.id === id) : -1;
  const next = list && list.length ? list[(i + 1) % list.length] : null;
  const go = () => {
    if (!list || list.length < 2) return toast(list?.length ? "This is the only live build right now" : 'No one is building in public right now');
    setId(next!.id);
    window.history.replaceState(null, '', `/s/${next!.id}`);
  };
  useKeys({ n: go, ArrowRight: go }, [list, id]);

  if (!configured) return <NotConfigured />;
  if (!list) return <div className="empty"><p>Loading…</p></div>;
  if (!id) {
    return (
      <div className="empty" style={{ minHeight: '70vh' }}>
        <h2>No one is building in public right now</h2>
        <p>Go on deck from your Fleet and teammates can come aboard while you work in Claude.</p>
        <Link className="btn pri" href="/fleet">Launch a Vessel <kbd>3</kbd></Link>
      </div>
    );
  }
  const shown = list.length && i >= 0;
  return (
    <SessionView
      id={id}
      mode="watch"
      nextBar={
        <div className="nextbar">
          <span className="mono mute">{shown ? `${i + 1} / ${list.length}` : 'Linked build'}</span>
          <div style={{ flex: 1, minWidth: 200 }}>
            <div className="lbl">Up next</div>
            <div>{next && next.id !== id ? <>{name(next.builder_id)} <span className="mute">— {next.title}</span></> : <span className="mute">Nobody else is live in public yet</span>}</div>
          </div>
          <button className="btn" onClick={go}>Next build <kbd>N</kbd></button>
        </div>
      }
    />
  );
}
