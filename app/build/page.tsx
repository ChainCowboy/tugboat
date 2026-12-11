'use client';
import Link from 'next/link';
import { useRouter } from 'next/navigation';
import { useCallback, useEffect, useState } from 'react';
import { sb, configured, INGEST_URL } from '@/lib/supabase';
import SessionView from '@/components/SessionView';
import { useDeleteVoyage } from '@/components/DeleteVoyage';
import { StarterGames } from '@/components/Recipes';
import { TUG_LINE, TugChecklist, TugDiagram, useTugGraduated } from '@/components/TugIntro';
import { ago, NotConfigured, signInHref, useKeys, useMe, useStopStreaming, useUI } from '@/components/ui';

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
        Tugboat reads what you do in Claude and shows it to teammates only while you&apos;re on deck. Keys, tokens, emails and your home folder are scrubbed on your Mac before anything leaves it, and again on the server.
      </p>

      <div className="connect-grid">
        <div className="connect-card">
          <span className="kicker">Claude app or claude.ai · Mac</span>
          <ol className="steps">
            <li>
              <a className="btn" href={HELPER_ZIP} data-key="h">Download Tugboat Helper <kbd>H</kbd></a>
              <span className="note">Unzip it, drag it into Applications, and open it. A little tug appears in your menu bar. If macOS won&apos;t open it, go to System Settings → Privacy &amp; Security and press Open Anyway.</span>
            </li>
            <li>
              <button className="btn pri" onClick={connectMac}>Connect this Mac <kbd>C</kbd></button>
              {mac.code ? (
                <span className="note">The helper will ask you to confirm. If nothing opened, click the tug → Connect to Tugboat… and type <b className="mono paircode">{mac.code}</b> (good for 10 minutes).</span>
              ) : <span className="note">Then allow it under Accessibility when macOS asks, so it can read the Claude window.</span>}
            </li>
            <li><span>Attach your tug from the tug menu, or press <kbd>⌃⌥L</kbd> anywhere. <kbd>⌃⌥D</kbd> goes dark.</span></li>
            <li>
              <span><b>Artifacts in full.</b> The helper makes a <b>Tugboat</b> folder in your home folder. While you&apos;re live, whatever is saved there sails into your feed, and pages show as pages.</span>
              <a className="btn sm" href="/tugboat-dock.skill" download data-key="s">Get the Tugboat skill <kbd>S</kbd></a>
              <span className="note">Add it in Claude under Settings → Capabilities → Skills. From then on, Claude saves a copy of each artifact it makes to your Tugboat folder. The first time in a chat, it asks to use that folder: say yes.</span>
            </li>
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
                  <button className="btn sm" onClick={() => copy(ccCmd)} data-key="y">Copy command <kbd>Y</kbd></button>
                </>
              ) : <button className="btn" onClick={() => cc.make()} data-key="g">Get my setup command <kbd>G</kbd></button>}
            </li>
            <li><span>Restart Claude Code. Pause anytime with <code className="mono">node ~/.tugboat/tugboat.mjs off</code></span></li>
            <li><span>Attach your tug on this page, or from the helper&apos;s tug menu if you have it.</span></li>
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
            Need a raw key for something else? <button className="btn sm" onClick={makeKey} data-key="r">Make a key by hand <kbd>R</kbd></button>
          </p>
          {fresh && (
            <div className="keybox" style={{ marginTop: 8 }}>
              <b>Your key. Copy it now: it won&apos;t be shown again.</b>
              <pre className="cmd">{fresh}</pre>
              <div><button className="btn sm" onClick={() => copy(fresh)} data-key="u">Copy key <kbd>U</kbd></button></div>
            </div>
          )}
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

type MyBuild = { id: string; title: string; visibility: 'public' | 'private'; updated_at: string };

function GoLive({ onLive }: { onLive: (id: string, buildId: string | null) => void }) {
  const me = useMe();
  const { toast } = useUI();
  const [mine, setMine] = useState<MyBuild[]>([]);
  const [pick, setPick] = useState<MyBuild | null>(null);
  const [vis, setVis] = useState<'public' | 'private'>('public');
  const [q, setQ] = useState('');
  const [hits, setHits] = useState<{ id: string; display_name: string }[]>([]);
  const [invited, setInvited] = useState<{ id: string; display_name: string }[]>([]);
  const [swarm, setSwarm] = useState<{ id: string; name: string } | null>(null);
  const [busy, setBusy] = useState(false);
  const [swarms, setSwarms] = useState<{ id: string; slug: string; name: string }[]>([]);
  useEffect(() => {
    if (!me) return;
    sb().from('swarm_members').select('swarms(id, slug, name)').eq('user_id', me.id).then(({ data }) =>
      setSwarms(((data ?? []) as unknown as { swarms: { id: string; slug: string; name: string } | null }[]).map((x) => x.swarms!).filter(Boolean)));
    sb().from('build_members').select('builds(id, title, visibility, updated_at, status)').eq('user_id', me.id).then(({ data }) => {
      const list = ((data ?? []) as unknown as { builds: (MyBuild & { status: string }) | null }[]).map((x) => x.builds!).filter((b) => b && b.status === 'open');
      setMine(list.sort((x, y) => y.updated_at.localeCompare(x.updated_at)).slice(0, 6));
    });
  }, [me]);

  useEffect(() => {
    if (vis !== 'private' || pick) return;
    const t = setTimeout(async () => {
      let req = sb().from('profiles').select('id, display_name').order('display_name').limit(8);
      if (q.trim()) req = req.ilike('display_name', `%${q.trim().replace(/[%_]/g, '')}%`);
      const { data } = await req;
      setHits((data ?? []).filter((p) => p.id !== me?.id && !invited.find((x) => x.id === p.id)));
    }, 200);
    return () => clearTimeout(t);
  }, [q, vis, invited, me?.id, pick]);

  const submit = async (e: React.FormEvent<HTMLFormElement>) => {
    e.preventDefault();
    const title = String(new FormData(e.currentTarget).get('title')).trim();
    if (!title) return;
    setBusy(true);
    let buildId = pick?.id ?? null;
    if (!buildId) {
      const { data, error } = await sb().rpc('create_build', {
        p_title: title, p_visibility: vis, p_swarm: vis === 'private' ? swarm?.id ?? null : null, p_members: vis === 'private' ? invited.map((x) => x.id) : [],
      });
      if (error || !data) { setBusy(false); return toast('Couldn’t start the Voyage'); }
      buildId = data as string;
    }
    const { data, error } = await sb().rpc('go_live', { p_title: title, p_build: buildId });
    setBusy(false);
    if (error) return toast('Couldn’t attach your tug');
    onLive(data as string, buildId);
  };

  return (
    <section className="panel">
      <h2>Attach your tug</h2>
      <form className="form" onSubmit={submit}>
        {mine.length > 0 && (
          <fieldset>
            <legend>Attach your tug to one of your Voyages, or start a New Voyage</legend>
            <div className="chips">
              <button type="button" className="chip" aria-pressed={!pick} onClick={() => setPick(null)} data-key="n">+ New Voyage <kbd>N</kbd></button>
              {mine.map((b, i) => <button type="button" key={b.id} className="chip" aria-pressed={pick?.id === b.id} onClick={() => setPick(b)} data-key={i < 5 ? String(i + 5) : undefined}>{b.title}{b.visibility === 'private' ? ' · private' : ''}{i < 5 && <kbd>{i + 5}</kbd>}</button>)}
            </div>
          </fieldset>
        )}
        <label>{pick ? `What are you working on in ${pick.title}?` : 'What are you building?'}
          <input className="field" name="title" required maxLength={120} key={pick?.id ?? 'new'} defaultValue={pick ? '' : undefined} placeholder={pick ? 'Adding a snooze button' : 'A Slack bot that summarizes our standups'} />
        </label>
        {pick ? (
          <p className="note" style={{ margin: 0 }}>You’ll be on deck with anyone else working on it. Who can watch follows the Voyage ({pick.visibility}).</p>
        ) : (
          <fieldset>
            <legend>Who can watch and join</legend>
            <label className="opt"><input type="radio" name="vis" checked={vis === 'public'} onChange={() => setVis('public')} data-key="p" />
              <span>Public Voyage <kbd>P</kbd><br /><span className="note">On Explore. Anyone signed in can watch, suggest prompts, and join the crew.</span></span></label>
            <label className="opt"><input type="radio" name="vis" checked={vis === 'private'} onChange={() => setVis('private')} data-key="v" />
              <span>Private Voyage <kbd>V</kbd><br /><span className="note">Only the people you invite, or a whole Harbor. Locked by the database, not just hidden.</span></span></label>
            {vis === 'private' && (
              <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
                {swarms.length > 0 && (
                  <div className="chips">
                    {swarms.map((sw) => <button type="button" key={sw.slug} className="chip" aria-pressed={swarm?.id === sw.id} onClick={() => setSwarm(swarm?.id === sw.id ? null : sw)}>Everyone in {sw.name}</button>)}
                  </div>
                )}
                <label>Or invite people<input className="field" value={q} onChange={(e) => setQ(e.target.value)} placeholder="Search by name" autoComplete="off" /></label>
                <div className="chips">{hits.map((h) => <button type="button" key={h.id} className="chip" onClick={() => setInvited([...invited, h])}>+ {h.display_name}</button>)}</div>
                {invited.length > 0 && <div className="chips">{invited.map((h) => <button type="button" key={h.id} className="chip" onClick={() => setInvited(invited.filter((x) => x.id !== h.id))}>{h.display_name} ✕</button>)}</div>}
              </div>
            )}
          </fieldset>
        )}
        <div><button className="btn pri" disabled={busy}>{busy ? 'Heading out…' : pick ? 'Attach your tug' : 'Start New Voyage'} <kbd>⏎</kbd></button></div>
      </form>
    </section>
  );
}

export default function Build() {
  const me = useMe();
  const { modal, toast } = useUI();
  const [keys, setKeys] = useState<Key[]>([]);
  const [liveId, setLiveId] = useState<string | null | undefined>(undefined);
  const [liveBuild, setLiveBuild] = useState<string | null>(null);
  const router = useRouter();
  const graduated = useTugGraduated();

  const load = useCallback(async () => {
    if (!me) return;
    const [k, s] = await Promise.all([
      sb().from('builder_keys').select('id, label, created_at, last_used_at, revoked_at').order('created_at', { ascending: false }),
      sb().from('sessions').select('id, build_id').eq('builder_id', me.id).eq('live', true).order('started_at', { ascending: false }).limit(1).maybeSingle(),
    ]);
    setKeys((k.data as Key[]) ?? []);
    setLiveId(s.data?.id ?? null);
    setLiveBuild((s.data as { build_id?: string | null } | null)?.build_id ?? null);
  }, [me]);
  useEffect(() => { load(); }, [load]);
  useEffect(() => {
    const t = setInterval(load, 8000); // pick up going on deck, or leaving, from the tug menu
    return () => clearInterval(t);
  }, [load]);

  const stopStreaming = useStopStreaming();
  const end = () => liveId && stopStreaming(liveId, () => setLiveId(null));
  useKeys({ e: () => liveId && end(), b: () => liveBuild && router.push(`/v/${liveBuild}`) }, [liveId, me, liveBuild]);

  if (!configured) return <NotConfigured />;
  if (me?.guest) {
    return (
      <main className="page">
        <section className="tug-intro">
          <div className="tug-intro-head">
            <span className="flourish">Build a game with Claude</span>
            <h2>Sign in to start building</h2>
            <p>Watching and playing are free. To build, your tug connects your Claude to Tugboat: <b>flip the switch ↓</b></p>
          </div>
          <TugDiagram />
          <div style={{ display: 'flex', gap: 8, justifyContent: 'center' }}><a className="btn pri" href={signInHref()}>Sign in to build</a><Link className="btn" href="/">Keep looking around</Link></div>
        </section>
      </main>
    );
  }
  if (!me || liveId === undefined) return <div className="empty"><p>Loading…</p></div>;

  // Older legs that aren't part of a Voyage still get their own live view here.
  if (liveId && !liveBuild) {
    return (
      <SessionView
        id={liveId}
        mode="build"
        actions={
          <div style={{ display: 'flex', gap: 8, flexWrap: 'wrap' }}>
            {liveBuild ? <Link className="btn" href={`/v/${liveBuild}`} title="The project page: everyone working on it, chat, to-dos, files">Project page <kbd>B</kbd></Link> : <Link className="btn" href={`/s/${liveId}`}>What viewers see</Link>}
            <button className="btn pri" onClick={end} title="Stop sharing what you do in Claude">Stop streaming <kbd>E</kbd></button>
          </div>
        }
      />
    );
  }
  return (
    <main className="page">
      <div>
        <span className="flourish">Your Fleet</span>
        <h1>Build a game in Claude. Your crew plays it here.</h1>
        <p className="mute" style={{ margin: 0 }}>Attach your tug (here, from the tug in your menu bar, or with <kbd>⌃⌥L</kbd>) and prompt Claude as usual. Every version of your game lands in the Voyage with a ▶ Play button, so friends can play it while you build and send you what to fix.</p>
      </div>
      {liveId && liveBuild && (
        <div className="ondeck-banner">
          <span><span className="live" /> You&apos;re on deck. Your Voyage&apos;s page is where it all happens.</span>
          <span style={{ display: 'flex', gap: 8 }}>
            <Link className="btn pri" href={`/v/${liveBuild}`}>Go to your Voyage <kbd>B</kbd></Link>
            <button className="btn" onClick={end}>Stop streaming <kbd>E</kbd></button>
          </span>
        </div>
      )}
      {graduated === false && (
        <section className="tug-intro">
          <div className="tug-intro-head">
            <span className="flourish">How the tug works</span>
            <h2>Your tug connects Claude to Tugboat</h2>
            <p>Attached, your crew watches and helps. Docked, it’s just you and Claude. <b>Flip the switch ↓</b></p>
          </div>
          <TugDiagram />
          <TugChecklist keys={keys} liveId={liveId} liveBuild={liveBuild} onInstall={() => document.getElementById('connect')?.scrollIntoView({ behavior: 'smooth', block: 'start' })} />
        </section>
      )}
      {graduated && <button className="linkish tug-how" onClick={() => modal(<><h3>How the tug works</h3><p className="note" style={{ margin: 0 }}>{TUG_LINE}</p><TugDiagram compact auto /><button className="btn" onClick={() => modal(null)}>Got it <kbd>Esc</kbd></button></>)}>⛴️ How the tug works</button>}
      <FleetList />
      {!liveId && <GoLive onLive={(id, buildId) => {
        setLiveId(id); setLiveBuild(buildId);
        toast("You're on deck. Prompt Claude as usual.");
        if (buildId) router.push(`/v/${buildId}`);
      }} />}
      <StarterGames title="Need an idea? Start with a game" />
      <div id="connect"><Connect keys={keys} reload={load} /></div>
    </main>
  );
}
