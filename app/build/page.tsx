'use client';
import Link from 'next/link';
import { useCallback, useEffect, useState } from 'react';
import { sb, configured, INGEST_URL } from '@/lib/supabase';
import SessionView from '@/components/SessionView';
import { ago, NotConfigured, useKeys, useMe, useUI } from '@/components/ui';

type Key = { id: string; label: string; created_at: string; last_used_at: string | null; revoked_at: string | null };

const HELPER_ZIP = 'https://github.com/ChainCowboy/tugboat/releases/download/helper-latest/TugboatHelper.zip';

/** A one-use pairing code, good for 10 minutes. */
function usePairing() {
  const { toast } = useUI();
  const [code, setCode] = useState<string | null>(null);
  const make = async () => {
    const { data, error } = await sb().rpc('create_pairing_code');
    if (error || !data) { toast(error?.message.includes('too many') ? 'Too many codes: wait a few minutes' : 'Could not make a code'); return null; }
    setCode(data as string);
    return data as string;
  };
  return { code, make };
}

function Connect({ keys, reload }: { keys: Key[]; reload: () => void }) {
  const { toast } = useUI();
  const mac = usePairing();
  const cc = usePairing();
  const [fresh, setFresh] = useState<string | null>(null);
  const origin = typeof window !== 'undefined' ? window.location.origin : '';
  const active = keys.filter((k) => !k.revoked_at);
  const heard = [...active].filter((k) => k.last_used_at).sort((a, b) => b.last_used_at!.localeCompare(a.last_used_at!))[0];
  const copy = async (t: string) => { try { await navigator.clipboard.writeText(t); toast('Copied'); } catch { toast('Select and copy it'); } };

  // Keep checking for the new key while a code is out, so "Connected" appears on its own.
  useEffect(() => {
    if (!mac.code && !cc.code) return;
    const t = setInterval(reload, 4000);
    const stop = setTimeout(() => clearInterval(t), 10 * 60_000);
    return () => { clearInterval(t); clearTimeout(stop); };
  }, [mac.code, cc.code, reload]);

  const connectMac = async () => {
    const c = await mac.make();
    if (c) window.location.href = `tugboat://pair?code=${encodeURIComponent(c)}`;
  };
  const ccCmd = cc.code ? `curl -fsSL ${origin}/tugboat.mjs -o /tmp/tugboat.mjs && node /tmp/tugboat.mjs setup --url ${INGEST_URL} --code ${cc.code}` : '';
  const makeKey = async () => {
    const { data, error } = await sb().rpc('create_builder_key', { key_label: 'Made by hand' });
    if (error) return toast('Could not make a key');
    setFresh(data as string);
    reload();
  };
  const revoke = async (id: string) => {
    await sb().from('builder_keys').update({ revoked_at: new Date().toISOString() }).eq('id', id);
    reload();
  };
  useKeys({ c: connectMac }, []);

  return (
    <section className="panel">
      <div className="band-row" style={{ alignItems: 'center' }}>
        <h2>Connect</h2>
        {heard ? <span><span className="badge ok">Connected</span> <span className="lbl">{heard.label} · heard from {ago(heard.last_used_at)}</span></span>
          : active.length ? <span className="badge">Connected, waiting to hear from it</span> : null}
      </div>
      <p className="mute">
        Tugboat reads what you do in Claude and shows it to teammates only while you&apos;re live. Keys, tokens, emails and your home folder are scrubbed on your Mac before anything leaves it, and again on the server.
      </p>

      <div className="connect-grid">
        <div className="connect-card">
          <span className="kicker">Claude app or claude.ai · Mac</span>
          <ol className="steps">
            <li>
              <a className="btn" href={HELPER_ZIP}>Download Tugboat Helper</a>
              <span className="note">Unzip it, drag it into Applications, and open it. A ferry appears in your menu bar. If macOS won&apos;t open it, go to System Settings → Privacy &amp; Security and press Open Anyway.</span>
            </li>
            <li>
              <button className="btn pri" onClick={connectMac}>Connect this Mac <kbd>C</kbd></button>
              {mac.code ? (
                <span className="note">The helper will ask you to confirm. If nothing opened, click the ferry → Connect to Tugboat… and type <b className="mono paircode">{mac.code}</b> (good for 10 minutes).</span>
              ) : <span className="note">Then allow it under Accessibility when macOS asks, so it can read the Claude window.</span>}
            </li>
            <li><span>Go live from the ferry menu, or press <kbd>⌃⌥L</kbd> anywhere. <kbd>⌃⌥D</kbd> goes dark.</span></li>
          </ol>
        </div>

        <div className="connect-card">
          <span className="kicker">Claude Code · terminal</span>
          <ol className="steps">
            <li>
              {cc.code ? (
                <>
                  <span>Paste this into your terminal (it works once, for 10 minutes):</span>
                  <pre className="cmd">{ccCmd}</pre>
                  <button className="btn sm" onClick={() => copy(ccCmd)}>Copy command</button>
                </>
              ) : <button className="btn" onClick={() => cc.make()}>Get my setup command</button>}
            </li>
            <li><span>Restart Claude Code. Pause anytime with <code className="mono">node ~/.tugboat/tugboat.mjs off</code></span></li>
            <li><span>Go live on this page, or from the helper&apos;s ferry menu if you have it.</span></li>
          </ol>
        </div>
      </div>

      {active.length > 0 && (
        <details>
          <summary className="lbl" style={{ cursor: 'pointer' }}>Connected devices ({active.length})</summary>
          <table style={{ marginTop: 8 }}>
            <thead><tr><th>Device</th><th>Connected</th><th>Last heard</th><th></th></tr></thead>
            <tbody>
              {active.map((k) => (
                <tr key={k.id}><td>{k.label}</td><td>{ago(k.created_at)}</td><td>{k.last_used_at ? ago(k.last_used_at) : 'never'}</td><td className="n"><button className="btn sm" onClick={() => revoke(k.id)}>Disconnect</button></td></tr>
              ))}
            </tbody>
          </table>
          <p className="note" style={{ marginTop: 8 }}>
            Need a raw key for something else? <button className="btn sm" onClick={makeKey}>Make a key by hand</button>
          </p>
          {fresh && (
            <div className="keybox" style={{ marginTop: 8 }}>
              <b>Your key. Copy it now: it won&apos;t be shown again.</b>
              <pre className="cmd">{fresh}</pre>
              <div><button className="btn sm" onClick={() => copy(fresh)}>Copy key</button></div>
            </div>
          )}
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
  const [swarms, setSwarms] = useState<{ id: string; slug: string; name: string }[]>([]);
  useEffect(() => {
    if (!me) return;
    sb().from('swarm_members').select('swarms(id, slug, name)').eq('user_id', me.id).then(({ data }) =>
      setSwarms(((data ?? []) as unknown as { swarms: { id: string; slug: string; name: string } | null }[]).map((x) => x.swarms!).filter(Boolean)));
  }, [me]);
  const addSwarm = async (id: string) => {
    const { data } = await sb().from('swarm_members').select('user_id, profiles(id, display_name)').eq('swarm_id', id);
    const ppl = ((data ?? []) as unknown as { profiles: { id: string; display_name: string } | null }[]).map((x) => x.profiles!).filter((p) => p && p.id !== me?.id);
    setInvited((cur) => [...cur, ...ppl.filter((p) => !cur.find((c) => c.id === p.id))]);
  };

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
            <span>Public project<br /><span className="note">On Explore. Anyone at the company can drop in, learn and suggest prompts.</span></span></label>
          <label className="opt"><input type="radio" name="vis" checked={vis === 'private'} onChange={() => setVis('private')} />
            <span>Private project<br /><span className="note">Only the teammates or Swarm you invite. Locked by the database, not just hidden.</span></span></label>
          {vis === 'private' && (
            <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
              {swarms.length > 0 && (
                <div className="chips">{swarms.map((sw) => <button type="button" key={sw.slug} className="chip" onClick={() => addSwarm(sw.id)}>+ Everyone in {sw.name}</button>)}</div>
              )}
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
  useEffect(() => {
    const t = setInterval(load, 8000); // pick up going live or ending from the ferry menu
    return () => clearInterval(t);
  }, [load]);

  const end = () =>
    modal(
      <>
        <h3>End your session?</h3>
        <p className="note" style={{ margin: 0 }}>Claude Code keeps working as normal; Tugboat just stops showing it. Your prompts, artifacts and anything you published stay on record.</p>
        <div style={{ display: 'flex', gap: 8 }}>
          <button className="btn pri" autoFocus onClick={async () => {
            await sb().from('sessions').update({ live: false, ended_at: new Date().toISOString() }).eq('id', liveId!);
            modal(null); setLiveId(null); toast('Session ended');
          }}>End session</button>
          <button className="btn" onClick={() => modal(null)}>Keep going</button>
        </div>
      </>,
    );
  useKeys({ e: () => liveId && end() }, [liveId, me]);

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
            <button className="btn" onClick={end}>End <kbd>E</kbd></button>
          </div>
        }
      />
    );
  }
  return (
    <main className="page">
      <div>
        <h1>Build in Claude. Teammates watch here.</h1>
        <p className="mute" style={{ margin: 0 }}>Connect once, then go live whenever you want an audience: here, from the ferry in your menu bar, or with <kbd>⌃⌥L</kbd>. Keep this page open as a second screen for chat and suggestions.</p>
      </div>
      <GoLive onLive={(id) => { setLiveId(id); toast("You're live. Prompt Claude as usual."); }} />
      <Connect keys={keys} reload={load} />
    </main>
  );
}
