'use client';
/**
 * A launch waiting for sign-off. Its builder shares this page; two other people with accounts open it, look the
 * release over (rendered right here) and sign off. The second sign-off launches it, and this page then goes to it.
 */
import Link from 'next/link';
import { useRouter } from 'next/navigation';
import { useCallback, useEffect, useState } from 'react';
import { sb, configured } from '@/lib/supabase';
import { PlayModal } from './SeaTrial';
import RichText from './RichText';
import { shipFor } from './ships';
import { sound } from './sound';
import { Avatar, NotConfigured, ago, useMe, usePeople, useUI, guestBlocked } from './ui';

export const SIGNOFFS_NEEDED = 2;
type Req = { id: string; builder_id: string; session_id: string | null; title: string; description: string | null; kind: 'file' | 'link'; path: string | null; language: string | null; content: string | null; link: string | null; visibility: string; created_at: string };

export function launchUrl(id: string) { return `${typeof window !== 'undefined' ? window.location.origin : ''}/launch/${id}`; }

/** Shown to the builder right after asking: how many have signed, and ways to bring two people in. */
export function SignoffStatus({ id, title, signed, close }: { id: string; title: string; signed: string[]; close: () => void }) {
  const { toast } = useUI();
  const people = usePeople(signed);
  const url = launchUrl(id);
  const text = `Can you sign off on my launch “${title}” on Tugboat? Two sign-offs and it launches.`;
  const copy = async () => { try { await navigator.clipboard.writeText(url); toast('Sign-off link copied'); } catch { toast('Copy the link above'); } };
  return (
    <div className="signoff-card">
      <span className="lbl">Ready for sign-off</span>
      <h3>Two crewmates launch it</h3>
      <p className="note" style={{ margin: 0 }}>It launches once two other people have looked it over and signed off. Ask your followers or anyone on Tugboat: they get it in their Crow’s Nest and can sign straight away.</p>
      <SignoffMeter signed={signed} who={people} />
      <AskPeople id={id} />
      <span className="lbl">Or send the link yourself</span>
      <div className="invite-link"><input className="field" readOnly value={url} onFocus={(e) => e.target.select()} aria-label="Sign-off link" />
        <button className="btn pri" onClick={copy} data-key="Enter" autoFocus>Copy link <kbd>⏎</kbd></button></div>
      <div className="invite-ways">
        <a className="btn" href={`mailto:?subject=${encodeURIComponent('Sign off on my launch?')}&body=${encodeURIComponent(`${text}\n\n${url}`)}`} data-key="m">✉️ Email <kbd>M</kbd></a>
        <button className="btn" onClick={() => (navigator.share ? navigator.share({ title: 'Tugboat', text, url }).catch(() => {}) : (window.location.href = `sms:?&body=${encodeURIComponent(`${text} ${url}`)}`))} data-key="t">💬 Text or share <kbd>T</kbd></button>
        <Link className="btn" href={`/launch/${id}`} data-key="o">Open it <kbd>O</kbd></Link>
      </div>
      <div className="role-actions"><button className="btn" onClick={close}>Done <kbd>Esc</kbd></button></div>
    </div>
  );
}

export function SignoffMeter({ signed, who }: { signed: string[]; who: (id: string) => { name: string; handle: string | null; avatar: string | null } }) {
  return (
    <div className="signoff-meter" aria-label={`${signed.length} of ${SIGNOFFS_NEEDED} sign-offs`}>
      {Array.from({ length: SIGNOFFS_NEEDED }, (_, i) => {
        const u = signed[i];
        return u ? <span key={i} className="so-slot on" title={who(u).name}><Avatar p={who(u)} size={36} /><span className="so-tick">✓</span></span>
          : <span key={i} className="so-slot" title="Waiting for a sign-off">?</span>;
      })}
      <span className="lbl">{signed.length} of {SIGNOFFS_NEEDED} signed off</span>
    </div>
  );
}

export default function LaunchReview({ id }: { id: string }) {
  const me = useMe();
  const router = useRouter();
  const { toast, modal } = useUI();
  const [req, setReq] = useState<Req | null | undefined>(undefined);
  const [signed, setSigned] = useState<string[]>([]);
  const [note, setNote] = useState('');
  const [busy, setBusy] = useState(false);
  // A game's release is signed off by crew who played it: the file it came from (to play), and whether you have.
  const [gameFile, setGameFile] = useState<string | null>(null);
  const [played, setPlayed] = useState(false);
  const people = usePeople([...(req ? [req.builder_id] : []), ...signed]);

  const load = useCallback(async () => {
    const db = sb();
    const [{ data: r }, { data: s }] = await Promise.all([
      db.from('launch_requests').select('*').eq('id', id).maybeSingle(),
      db.from('launch_signoffs').select('user_id, created_at').eq('request_id', id).order('created_at'),
    ]);
    if (!r) {
      const { data: p } = await db.from('published').select('id').eq('id', id).maybeSingle();
      if (p) { router.replace(`/a/${id}`); return; }
    }
    setReq((r as Req) ?? null);
    setSigned((s ?? []).map((x) => x.user_id));
    const rr = r as Req | null;
    if (rr && rr.kind === 'file' && rr.session_id && /\.html?$/i.test(rr.path ?? '') && /Tugboat\s*\?*\.\s*(score|died|over|event|room)\s*\(/.test(rr.content ?? '')) {
      const { data: me } = await db.auth.getUser();
      const file = (rr.path ?? '').split('/').pop() ?? '';
      const { data: sess } = await db.from('sessions').select('build_id').eq('id', rr.session_id).maybeSingle();
      const legs = sess?.build_id ? ((await db.from('sessions').select('id').eq('build_id', sess.build_id)).data ?? []).map((x) => x.id) : [rr.session_id];
      const { data: arts } = await db.from('artifacts').select('id, path, updated_at').in('session_id', legs).ilike('path', `%${file}`).order('updated_at', { ascending: false }).limit(5);
      setGameFile((arts ?? []).find((a) => (a.path.split('/').pop() ?? '').toLowerCase() === file.toLowerCase())?.id ?? null);
      if (me.user) { const { data: pl } = await db.rpc('played_game', { p_user: me.user.id, p_session: rr.session_id, p_path: rr.path }); setPlayed(!!pl); }
    } else setGameFile(null);
  }, [id, router]);
  useEffect(() => { if (configured) load(); }, [load]);
  useEffect(() => { const t = setInterval(load, 5000); return () => clearInterval(t); }, [load]);

  if (!configured) return <NotConfigured />;
  if (req === undefined) return <div className="empty"><p>Bringing it alongside…</p></div>;
  if (!req) return <div className="empty"><h2>No launch waiting here</h2><p>It may have been withdrawn, or it’s on a private Voyage you can’t see.</p><Link className="btn" href="/">Home</Link></div>;

  const mine = req.builder_id === me?.id, iSigned = !!me && signed.includes(me.id);
  const lines = req.content ? req.content.split('\n').length : 0;
  const ship = shipFor(req.kind === 'link' ? null : lines);
  const isHtml = /\.html?$/i.test(req.path ?? ''), isMd = /\.(md|markdown)$/i.test(req.path ?? '');

  const sign = async () => {
    setBusy(true);
    const { data, error } = await sb().rpc('sign_off_launch', { p_request: id, p_note: note || null });
    setBusy(false);
    if (error) return toast(/play it first/i.test(error.message) ? 'Play it first: a game’s launch is signed off by people who played it.' : error.message);
    if ((data as { launched: boolean }).launched) { sound.launch(); toast('Your sign-off launched it! ⚓'); router.push(`/a/${id}`); return; }
    sound.star(); toast('Signed off. One more and it launches.'); load();
  };
  const unsign = async () => { await sb().rpc('withdraw_signoff', { p_request: id }); load(); };
  const withdraw = async () => { const { error } = await sb().from('launch_requests').delete().eq('id', id); if (error) return toast('Could not withdraw it'); toast('Launch withdrawn. The file is still saved.'); router.push('/'); };

  return (
    <main className="page launch-review">
      <header className="lr-head">
        {/* eslint-disable-next-line @next/next/no-img-element */}
        <img src={`/art/fleet/${ship.file}.svg`} alt="" width={120} height={72} />
        <div style={{ flex: 1, minWidth: 0 }}>
          <span className="kicker">⚓ {gameFile ? 'Launch waiting for sign-off' : 'Waiting to launch'} · {ship.name}{lines && req.kind === 'file' ? ` · ${lines.toLocaleString()} lines` : ''} · asked {ago(req.created_at)}</span>
          <h1>{req.title}</h1>
          <span className="lr-by"><Avatar p={people(req.builder_id)} size={24} /> {mine ? 'You' : people(req.builder_id).name} built it{req.description ? ` · ${req.description}` : ''}</span>
        </div>
        <SignoffMeter signed={signed} who={people} />
      </header>

      <div className="lr-actions">
        {mine ? (
          <>
            <button className="btn pri" onClick={() => modal(<SignoffStatus id={id} title={req.title} signed={signed} close={() => modal(null)} />)} data-key="i">Ask people to inspect <kbd>I</kbd></button>
            <button className="btn" onClick={withdraw} data-key="w">Withdraw <kbd>W</kbd></button>
            <span className="note">You can’t sign off your own launch.</span>
          </>
        ) : iSigned ? (
          <>
            <span className="badge">You signed off ✓</span>
            <button className="btn" onClick={unsign} data-key="u">Take it back <kbd>U</kbd></button>
          </>
        ) : (
          <>
            {gameFile && (
              <button className={`btn ${played ? '' : 'play'}`} data-key="y"
                onClick={() => modal(<PlayModal title={req.title} content={req.content ?? ''} artifactId={gameFile} sessionId={req.session_id} builderId={req.builder_id} />)}>
                {played ? '▶ Play again' : '▶ Play it first'} <kbd>Y</kbd>
              </button>
            )}
            <input className="field" style={{ maxWidth: 360 }} placeholder={gameFile ? 'How did it play? (optional)' : 'A note for the builder (optional)'} value={note} onChange={(e) => setNote(e.target.value)} maxLength={280} />
            <button className="btn pri" onClick={sign} disabled={busy || (!!gameFile && !played)} data-key="s"
              title={gameFile && !played ? 'Play it first: a game’s launch is signed off by people who played it' : undefined}>
              {busy ? 'Signing…' : `Sign off${signed.length === SIGNOFFS_NEEDED - 1 ? ' and launch' : ''}`} <kbd>S</kbd></button>
            {gameFile && !played && <span className="note">Games are signed off by people who played them.</span>}
          </>
        )}
      </div>

      <div className="lr-body">
        {req.kind === 'link' ? <div className="vessel-link"><p>Made in the Claude app. Open it on claude.ai to inspect it, then come back to sign off.</p><a className="btn pri" href={req.link!} target="_blank" rel="noreferrer" data-key="o">Open on claude.ai ↗ <kbd>O</kbd></a></div>
          : isHtml ? <iframe title={`${req.title}, rendered`} sandbox="allow-scripts allow-forms allow-modals allow-pointer-lock" srcDoc={req.content ?? ''} />
          : isMd ? <div className="vessel-md rich"><RichText text={req.content ?? ''} /></div>
          : <pre className="vessel-code"><code>{req.content}</code></pre>}
      </div>
    </main>
  );
}

/** Ask people to inspect: your followers first, or search anyone on Tugboat by name or handle. */
export function AskPeople({ id }: { id: string }) {
  const me = useMe();
  const { toast } = useUI();
  const [q, setQ] = useState('');
  const [followers, setFollowers] = useState<P[]>([]);
  const [found, setFound] = useState<P[]>([]);
  const [asked, setAsked] = useState<Set<string>>(new Set());
  useEffect(() => {
    if (!me) return;
    const db = sb();
    db.from('follows').select('follower_id').eq('followee_id', me.id).limit(60).then(async ({ data }) => {
      const ids = (data ?? []).map((x: { follower_id: string }) => x.follower_id);
      if (!ids.length) return;
      const { data: ps } = await db.from('profiles').select('id, display_name, handle, avatar_url').in('id', ids);
      setFollowers((ps as P[]) ?? []);
    });
    db.from('signoff_asks').select('user_id').eq('request_id', id).then(({ data }) => setAsked(new Set((data ?? []).map((x: { user_id: string }) => x.user_id))));
  }, [me, id]);
  useEffect(() => {
    const term = q.trim().replace(/^@/, '');
    if (term.length < 2) { setFound([]); return; }
    const t = setTimeout(async () => {
      const like = `%${term.replace(/[%_]/g, '')}%`;
      const { data } = await sb().from('profiles').select('id, display_name, handle, avatar_url').or(`display_name.ilike.${like},handle.ilike.${like}`).neq('id', me?.id ?? '').limit(8);
      setFound((data as P[]) ?? []);
    }, 180);
    return () => clearTimeout(t);
  }, [q, me]);
  const ask = async (p: P) => {
    if (!me || asked.has(p.id)) return;
    if (guestBlocked('ask for inspections')) return;
    const { error } = await sb().from('signoff_asks').insert({ request_id: id, user_id: p.id, asked_by: me.id });
    if (error) return toast(error.message.includes('relation') ? 'Run signoff_asks.sql in Supabase first' : 'Could not ask them');
    setAsked((s) => new Set([...s, p.id])); sound.tick(); toast(`Asked ${p.display_name.split(' ')[0]} to inspect it`);
  };
  const list = q.trim().length >= 2 ? found : followers;
  return (
    <div className="ask-people">
      <span className="lbl">Ask someone to inspect it</span>
      <input className="field" value={q} onChange={(e) => setQ(e.target.value)} placeholder="Search anyone on Tugboat by name or @handle"
        onKeyDown={(e) => { if (e.key === 'Enter' && list[0]) { e.preventDefault(); ask(list[0]); } }} aria-label="Search people" />
      <span className="lbl">{q.trim().length >= 2 ? (found.length ? 'People on Tugboat' : 'Nobody by that name yet') : followers.length ? 'Your followers' : 'Search for anyone above (nobody follows you yet)'}</span>
      <div className="ask-list">
        {list.map((p) => (
          <button key={p.id} className={`ask-person ${asked.has(p.id) ? 'asked' : ''}`} onClick={() => ask(p)} disabled={asked.has(p.id)}>
            <Avatar p={{ name: p.display_name, handle: p.handle, avatar: p.avatar_url }} size={26} />
            <span><b>{p.display_name}</b><i>@{p.handle}</i></span>
            <em>{asked.has(p.id) ? 'Asked ✓' : 'Ask'}</em>
          </button>
        ))}
      </div>
    </div>
  );
}
type P = { id: string; display_name: string; handle: string; avatar_url: string | null };
