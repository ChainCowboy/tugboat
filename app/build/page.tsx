'use client';
import Link from 'next/link';
import { useCallback, useEffect, useState } from 'react';
import { sb, configured, MCP_URL } from '@/lib/supabase';
import { useDeleteVoyage } from '@/components/DeleteVoyage';
import { StarterGames } from '@/components/Recipes';
import { ago, NotConfigured, signInHref, useKeys, useMe, useStopStreaming, useUI } from '@/components/ui';

type Key = { id: string; label: string; created_at: string; last_used_at: string | null; revoked_at: string | null };

/** Keys made for the Claude connector carry this label. */
const CONNECTOR_LABEL = 'Claude connector';
const FIRST_PROMPT = 'Make me a small multiplayer game and put it on Tugboat.';

/** Connect Claude: a connector link (with a Tugboat key in it) that the builder adds to Claude once. */
function ConnectClaude({ keys, reload }: { keys: Key[]; reload: () => void }) {
  const { toast } = useUI();
  const [link, setLink] = useState<string | null>(null);
  const [busy, setBusy] = useState(false);
  const active = keys.filter((k) => !k.revoked_at);
  const heard = active.filter((k) => k.label === CONNECTOR_LABEL && k.last_used_at).sort((a, b) => b.last_used_at!.localeCompare(a.last_used_at!))[0];
  const copy = async (t: string, what: string) => { try { await navigator.clipboard.writeText(t); toast(`Copied ${what}`); } catch { toast('Select it and copy it'); } };

  const make = async () => {
    setBusy(true);
    const { data, error } = await sb().rpc('create_builder_key', { key_label: CONNECTOR_LABEL });
    setBusy(false);
    if (error || !data) return toast('Could not make your link. Try again.');
    setLink(`${MCP_URL}/${data as string}`);
    reload();
  };
  const revoke = async (id: string) => {
    await sb().from('builder_keys').update({ revoked_at: new Date().toISOString() }).eq('id', id);
    reload();
  };
  // Keep checking until Claude calls in, so "Connected" appears on its own.
  useEffect(() => {
    if (!link || heard) return;
    const t = setInterval(reload, 5000);
    const stop = setTimeout(() => clearInterval(t), 15 * 60_000);
    return () => { clearInterval(t); clearTimeout(stop); };
  }, [link, heard, reload]);
  useKeys({ g: () => !link && make() }, [link]);

  return (
    <section className="panel">
      <div className="band-row" style={{ alignItems: 'center' }}>
        <h2>Connect Claude</h2>
        {heard ? <span><span className="badge ok">Connected</span> <span className="lbl">heard from Claude {ago(heard.last_used_at)}</span></span>
          : link ? <span className="badge">Waiting to hear from Claude</span> : null}
      </div>
      <p className="mute">
        Add Tugboat to Claude once. Then you build in Claude as usual, and each version of your game sails over to your Voyage for your crew to play. Secrets are scrubbed before anything is shown.
      </p>
      <ol className="steps">
        <li>
          {link ? (
            <div className="keybox" style={{ alignSelf: 'stretch' }}>
              <b>Your connector link. Copy it now: it’s only shown once.</b>
              <pre className="cmd">{link}</pre>
              <span className="note">It works like a key to your Tugboat account, so keep it to yourself. Lost it? Make a new one and disconnect the old one below.</span>
              <div><button className="btn sm pri" onClick={() => copy(link, 'your link')} data-key="y">Copy link <kbd>Y</kbd></button></div>
            </div>
          ) : (
            <button className="btn pri" onClick={make} disabled={busy} data-key="g">{busy ? 'Making it…' : 'Get my connector link'} <kbd>G</kbd></button>
          )}
        </li>
        <li>
          <span>In Claude, open <b>Settings → Connectors</b> and choose <b>Add custom connector</b>. Name it <b>Tugboat</b> and paste your link.</span>
          <a className="btn sm" href="https://claude.ai/settings/connectors" target="_blank" rel="noreferrer">Open Claude’s connector settings ↗</a>
        </li>
        <li>
          <span>In a new chat, ask Claude to build something and put it on Tugboat. When Claude asks to use Tugboat, say yes.</span>
          <span style={{ display: 'flex', gap: 8, alignItems: 'center', flexWrap: 'wrap' }}>
            <code className="mono">{FIRST_PROMPT}</code>
            <button className="btn sm" onClick={() => copy(FIRST_PROMPT, 'the prompt')}>Copy</button>
          </span>
        </li>
      </ol>

      {active.length > 0 && (
        <details>
          <summary className="lbl" style={{ cursor: 'pointer' }}>Connected links ({active.length})</summary>
          <table style={{ marginTop: 8 }}>
            <thead><tr><th>Link</th><th>Made</th><th>Last heard</th><th></th></tr></thead>
            <tbody>
              {active.map((k) => (
                <tr key={k.id}><td>{k.label}</td><td>{ago(k.created_at)}</td><td>{k.last_used_at ? ago(k.last_used_at) : 'never'}</td><td className="n"><button className="btn sm" onClick={() => revoke(k.id)}>Disconnect</button></td></tr>
              ))}
            </tbody>
          </table>
        </details>
      )}
    </section>
  );
}

/** Your Fleet: every Voyage you captain or crew, newest first. */
function FleetList() {
  const me = useMe();
  const [rows, setRows] = useState<{ role: string; builds: { id: string; title: string; visibility: string; updated_at: string; status: string } | null }[] | null>(null);
  const [n, setN] = useState(0);
  const del = useDeleteVoyage();
  useEffect(() => {
    if (!me) return;
    sb().from('build_members').select('role, builds(id, title, visibility, updated_at, status)').eq('user_id', me.id).then(({ data }) => setRows((data as never) ?? []));
  }, [me, n]);
  const list = (rows ?? []).filter((r) => r.builds).sort((a, b) => b.builds!.updated_at.localeCompare(a.builds!.updated_at));
  if (!rows || list.length === 0) return null;
  return (
    <section className="band" style={{ padding: 0 }}>
      <div className="art-grid">
        {list.map((r) => (
          <div key={r.builds!.id} className="bcard-wrap">
            <Link href={`/v/${r.builds!.id}`} className="acard bcard">
              <span className="acard-kind">{r.role === 'owner' ? 'Captain' : 'Crew'} · {r.builds!.status === 'done' ? 'docked' : ago(r.builds!.updated_at)}{r.builds!.visibility === 'private' ? ' · private' : ''}</span>
              <span className="acard-title">{r.builds!.title}</span>
            </Link>
            {r.role === 'owner' && (
              <button className="bcard-del" title="Delete this Voyage" aria-label={`Delete ${r.builds!.title}`}
                onClick={() => del({ id: r.builds!.id, title: r.builds!.title }, () => setN((x) => x + 1))}>🗑</button>
            )}
          </div>
        ))}
      </div>
    </section>
  );
}

export default function Build() {
  const me = useMe();
  const [keys, setKeys] = useState<Key[]>([]);
  const [live, setLive] = useState<{ id: string; build_id: string | null } | null | undefined>(undefined);

  const load = useCallback(async () => {
    if (!me || me.guest) return;
    const [k, s] = await Promise.all([
      sb().from('builder_keys').select('id, label, created_at, last_used_at, revoked_at').order('created_at', { ascending: false }),
      // A leftover stream from the old Mac tug, if any: offer to end it.
      sb().from('sessions').select('id, build_id').eq('builder_id', me.id).eq('live', true).order('started_at', { ascending: false }).limit(1).maybeSingle(),
    ]);
    setKeys((k.data as Key[]) ?? []);
    setLive((s.data as { id: string; build_id: string | null } | null) ?? null);
  }, [me]);
  useEffect(() => { load(); }, [load]);

  const stopStreaming = useStopStreaming();
  const end = () => live && stopStreaming(live.id, () => setLive(null));

  if (!configured) return <NotConfigured />;
  if (me?.guest) {
    return (
      <main className="page">
        <section className="tug-intro">
          <div className="tug-intro-head">
            <span className="flourish">Build a game with Claude</span>
            <h2>Sign in to start building</h2>
            <p>Watching and playing are free. To build, you add Tugboat to Claude, and every version of your game sails over here for your crew to play.</p>
          </div>
          <div style={{ display: 'flex', gap: 8, justifyContent: 'center' }}><a className="btn pri" href={signInHref()}>Sign in to build</a><Link className="btn" href="/">Keep looking around</Link></div>
        </section>
      </main>
    );
  }
  if (!me || live === undefined) return <div className="empty"><p>Loading…</p></div>;

  return (
    <main className="page">
      <div>
        <span className="flourish">Your Fleet</span>
        <h1>Build a game in Claude. Your crew plays it here.</h1>
        <p className="mute" style={{ margin: 0 }}>Connect Claude once, then build as usual. Each version Claude publishes lands in your Voyage with a ▶ Play button, so friends can play it while you build. Ask Claude what your crew wants fixed, and they get the credit.</p>
      </div>
      {live && (
        <div className="ondeck-banner">
          <span><span className="live" /> An old tug stream is still on deck. Tugboat now connects through Claude instead.</span>
          <span style={{ display: 'flex', gap: 8 }}>
            {live.build_id && <Link className="btn" href={`/v/${live.build_id}`}>Go to the Voyage</Link>}
            <button className="btn pri" onClick={end}>End it</button>
          </span>
        </div>
      )}
      <ConnectClaude keys={keys} reload={load} />
      <FleetList />
      <StarterGames title="Need an idea? Start with a game" />
    </main>
  );
}
