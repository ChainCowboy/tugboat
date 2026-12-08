'use client';
import Link from 'next/link';
import { useCallback, useEffect, useState } from 'react';
import { sb, configured, INGEST_URL } from '@/lib/supabase';
import SessionView from '@/components/SessionView';
import { ago, NotConfigured, useKeys, useMe, useUI } from '@/components/ui';

type Key = { id: string; label: string; created_at: string; last_used_at: string | null; revoked_at: string | null };

function Connect({ keys, reload }: { keys: Key[]; reload: () => void }) {
  const { toast } = useUI();
  const [fresh, setFresh] = useState<string | null>(null);
  const origin = typeof window !== 'undefined' ? window.location.origin : '';
  const active = keys.filter((k) => !k.revoked_at);
  const heard = active.find((k) => k.last_used_at);
  const make = async () => {
    const { data, error } = await sb().rpc('create_builder_key', { key_label: 'Claude Code' });
    if (error) return toast('Could not make a key');
    setFresh(data as string);
    reload();
  };
  const revoke = async (id: string) => {
    await sb().from('builder_keys').update({ revoked_at: new Date().toISOString() }).eq('id', id);
    reload();
  };
  const copy = async (t: string) => { try { await navigator.clipboard.writeText(t); toast('Copied'); } catch { toast('Select and copy it'); } };
  const cmd = `curl -fsSL ${origin}/tugboat.mjs -o /tmp/tugboat.mjs && node /tmp/tugboat.mjs setup --url ${INGEST_URL}`;

  return (
    <section className="panel">
      <h2>Connect Claude Code</h2>
      <p className="mute">
        Tugboat listens to Claude Code on your machine through hooks: each prompt, Claude&apos;s answer and the files it writes.
        A privacy filter scrubs keys, tokens, emails and your home folder before anything leaves your computer, and again on the server.
        Nothing is shown until you press Go live.
      </p>
      {heard ? <p><span className="badge ok">Connected</span> <span className="lbl">last heard from {ago(heard.last_used_at)}</span></p>
        : active.length ? <p><span className="badge">Key made, not heard from yet</span> <span className="lbl">run the command below, then prompt Claude Code once</span></p> : null}
      <ol style={{ margin: 0, paddingLeft: 20, display: 'flex', flexDirection: 'column', gap: 10 }}>
        <li>
          <div style={{ display: 'flex', gap: 10, alignItems: 'center', flexWrap: 'wrap' }}>
            Make a key for this computer. <button className="btn sm" onClick={make}>Make a key</button>
          </div>
          {fresh && (
            <div className="keybox" style={{ marginTop: 8 }}>
              <b>Your key. Copy it now: it won&apos;t be shown again.</b>
              <pre className="cmd">{fresh}</pre>
              <div><button className="btn sm" onClick={() => copy(fresh)}>Copy key</button></div>
            </div>
          )}
        </li>
        <li>
          In a terminal, run this and paste the key when it asks:
          <pre className="cmd" style={{ marginTop: 8 }}>{cmd}</pre>
          <button className="btn sm" style={{ marginTop: 8 }} onClick={() => copy(cmd)}>Copy command</button>
        </li>
        <li>Restart Claude Code. To pause anytime: <code className="mono">node ~/.tugboat/tugboat.mjs off</code></li>
      </ol>
      {active.length > 0 && (
        <details>
          <summary className="lbl" style={{ cursor: 'pointer' }}>Your keys ({active.length})</summary>
          <table style={{ marginTop: 8 }}>
            <thead><tr><th>Made</th><th>Last used</th><th></th></tr></thead>
            <tbody>
              {active.map((k) => (
                <tr key={k.id}><td>{ago(k.created_at)}</td><td>{k.last_used_at ? ago(k.last_used_at) : 'never'}</td><td className="n"><button className="btn sm" onClick={() => revoke(k.id)}>Revoke</button></td></tr>
              ))}
            </tbody>
          </table>
        </details>
      )}
    </section>
  );
}

function GoLive({ onLive }: { onLive: (id: string) => void }) {
  const me = useMe();
  const { toast } = useUI();
  const [vis, setVis] = useState<'public' | 'private'>('public');
  const [q, setQ] = useState('');
  const [hits, setHits] = useState<{ id: string; display_name: string }[]>([]);
  const [invited, setInvited] = useState<{ id: string; display_name: string }[]>([]);
  const [busy, setBusy] = useState(false);

  useEffect(() => {
    if (vis !== 'private') return;
    const t = setTimeout(async () => {
      let req = sb().from('profiles').select('id, display_name').order('display_name').limit(8);
      if (q.trim()) req = req.ilike('display_name', `%${q.trim().replace(/[%_]/g, '')}%`);
      const { data } = await req;
      setHits((data ?? []).filter((p) => p.id !== me?.id && !invited.find((x) => x.id === p.id)));
    }, 200);
    return () => clearTimeout(t);
  }, [q, vis, invited, me?.id]);

  const submit = async (e: React.FormEvent<HTMLFormElement>) => {
    e.preventDefault();
    const f = new FormData(e.currentTarget);
    const url = String(f.get('url') || '').trim();
    if (url && !/^https:\/\//.test(url)) return toast('Playlist link must start with https://');
    setBusy(true);
    const { data, error } = await sb().rpc('go_live', {
      p_title: String(f.get('title')).trim(),
      p_visibility: vis,
      p_members: invited.map((x) => x.id),
      p_playlist_name: String(f.get('music') || ''),
      p_playlist_url: url || null,
    });
    setBusy(false);
    if (error) return toast('Could not go live');
    onLive(data as string);
  };

  return (
    <section className="panel">
      <h2>Go live</h2>
      <form className="form" onSubmit={submit}>
        <label>What are you building?<input className="field" name="title" required maxLength={120} placeholder="A Slack bot that summarizes our standups" /></label>
        <fieldset>
          <legend>Who can watch</legend>
          <label className="opt"><input type="radio" name="vis" checked={vis === 'public'} onChange={() => setVis('public')} />
            <span>Public project<br /><span className="note">In the Watch feed. Anyone at the company can drop in, learn and suggest prompts.</span></span></label>
          <label className="opt"><input type="radio" name="vis" checked={vis === 'private'} onChange={() => setVis('private')} />
            <span>Private project<br /><span className="note">Only teammates you invite, from their Team page. Locked by the database, not just hidden.</span></span></label>
          {vis === 'private' && (
            <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
              <label>Invite teammates<input className="field" value={q} onChange={(e) => setQ(e.target.value)} placeholder="Search by name" autoComplete="off" /></label>
              <div className="chips">{hits.map((h) => <button type="button" key={h.id} className="chip" onClick={() => setInvited([...invited, h])}>+ {h.display_name}</button>)}</div>
              <span className="lbl">Invited</span>
              <div className="chips">{invited.length ? invited.map((h) => <button type="button" key={h.id} className="chip" onClick={() => setInvited(invited.filter((x) => x.id !== h.id))}>{h.display_name} ✕</button>) : <span className="note">Nobody yet</span>}</div>
            </div>
          )}
        </fieldset>
        <label>Your playlist <span className="note">optional; viewers get a link to listen along in their own app</span><input className="field" name="music" maxLength={80} placeholder="Deep focus" /></label>
        <label>Playlist link <span className="note">optional, https only</span><input className="field" name="url" maxLength={300} placeholder="https://open.spotify.com/playlist/…" /></label>
        <div><button className="btn pri" disabled={busy}>{busy ? 'Going live…' : 'Go live'}</button></div>
      </form>
    </section>
  );
}

export default function Build() {
  const me = useMe();
  const { modal, toast } = useUI();
  const [keys, setKeys] = useState<Key[]>([]);
  const [liveId, setLiveId] = useState<string | null | undefined>(undefined);

  const load = useCallback(async () => {
    if (!me) return;
    const [k, s] = await Promise.all([
      sb().from('builder_keys').select('id, label, created_at, last_used_at, revoked_at').order('created_at', { ascending: false }),
      sb().from('sessions').select('id').eq('builder_id', me.id).eq('live', true).order('started_at', { ascending: false }).limit(1).maybeSingle(),
    ]);
    setKeys((k.data as Key[]) ?? []);
    setLiveId(s.data?.id ?? null);
  }, [me]);
  useEffect(() => { load(); }, [load]);

  const ship = () => {
    if (!liveId || !me) return;
    const Form = () => {
      const [what, setWhat] = useState('');
      const [link, setLink] = useState('');
      const save = async () => {
        if (!what.trim()) return;
        if (link && !/^https:\/\//.test(link)) return toast('Link must start with https://');
        const { error } = await sb().from('ships').insert({ session_id: liveId, builder_id: me.id, what: what.trim(), link: link.trim() || null });
        modal(null);
        toast(error ? 'Could not save the ship' : 'Shipped. It counts once two teammates vouch.');
      };
      return (
        <>
          <h3>Ship it</h3>
          <p className="note" style={{ margin: 0 }}>Say what works now. It counts on the leaderboard once two teammates vouch they saw it work.</p>
          <label className="lbl" htmlFor="sw">What shipped</label>
          <input id="sw" className="field" autoFocus maxLength={200} value={what} onChange={(e) => setWhat(e.target.value)} onKeyDown={(e) => e.key === 'Enter' && save()} placeholder="Leaderboard command works in our Discord" />
          <label className="lbl" htmlFor="sl">Link to see it (optional, https)</label>
          <input id="sl" className="field" maxLength={300} value={link} onChange={(e) => setLink(e.target.value)} />
          <div style={{ display: 'flex', gap: 8 }}><button className="btn pri" onClick={save}>Ship it</button><button className="btn" onClick={() => modal(null)}>Cancel</button></div>
        </>
      );
    };
    modal(<Form />);
  };
  const end = () =>
    modal(
      <>
        <h3>End your session?</h3>
        <p className="note" style={{ margin: 0 }}>Claude Code keeps working as normal; Tugboat just stops showing it. Your prompts, artifacts and ships stay on record.</p>
        <div style={{ display: 'flex', gap: 8 }}>
          <button className="btn pri" autoFocus onClick={async () => {
            await sb().from('sessions').update({ live: false, ended_at: new Date().toISOString() }).eq('id', liveId!);
            modal(null); setLiveId(null); toast('Session ended');
          }}>End session</button>
          <button className="btn" onClick={() => modal(null)}>Keep going</button>
        </div>
      </>,
    );
  useKeys({ k: ship, e: () => liveId && end() }, [liveId, me]);

  if (!configured) return <NotConfigured />;
  if (!me || liveId === undefined) return <div className="empty"><p>Loading…</p></div>;

  if (liveId) {
    return (
      <SessionView
        id={liveId}
        mode="build"
        actions={
          <div style={{ display: 'flex', gap: 8, flexWrap: 'wrap' }}>
            <Link className="btn" href={`/s/${liveId}`}>Viewer&apos;s view</Link>
            <button className="btn" onClick={ship}>Ship it <kbd>K</kbd></button>
            <button className="btn" onClick={end}>End <kbd>E</kbd></button>
          </div>
        }
      />
    );
  }
  return (
    <main className="page">
      <div>
        <h1>Build in Claude Code. Teammates watch here.</h1>
        <p className="mute" style={{ margin: 0 }}>Connect once, then go live whenever you want an audience. Keep this page open as a second screen for chat and suggestions.</p>
      </div>
      <GoLive onLive={(id) => { setLiveId(id); toast("You're live. Prompt Claude Code as usual."); }} />
      <Connect keys={keys} reload={load} />
    </main>
  );
}
