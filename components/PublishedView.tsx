'use client';
import Link from 'next/link';
import { useCallback, useEffect, useMemo, useState } from 'react';
import hljs from 'highlight.js/lib/common';
import { sb, configured } from '@/lib/supabase';
import { sound } from './sound';
import { ago, Avatar, NotConfigured, useKeys, useMe, usePeople, useUI, guestBlocked } from './ui';
import { Credits, Leaderboard, PlayModal, isMultiplayer } from './SeaTrial';
import { useForkGame } from './ForkGame';
import { usePaywall } from './Paywall';
import { RepoBadge } from './Socials';
import { AWNINGS, ROOMS } from './catalog';

type Pub = {
  id: string; builder_id: string; session_id: string | null; title: string; description: string | null; kind: 'file' | 'link';
  path: string | null; language: string | null; content: string | null; link: string | null; visibility: string; created_at: string;
  sessions: { title: string } | null;
};

export default function PublishedView({ id }: { id: string }) {
  const me = useMe();
  const { toast, modal } = useUI();
  const fork = useForkGame();
  const pay = usePaywall();
  const [p, setP] = useState<Pub | null | undefined>(undefined);
  const [stars, setStars] = useState<string[]>([]);
  const [canStar, setCanStar] = useState(false);
  const [preview, setPreview] = useState(true);
  const [showCode, setShowCode] = useState(false);
  // Which release of its game this is, and the newest one if this isn't it.
  const [rel, setRel] = useState<{ version: number; releases: number; latest: string; game: boolean } | null>(null);
  useEffect(() => { if (configured) sb().rpc('release_info', { p_published: id }).then(({ data }) => setRel((data as typeof rel[] | null)?.[0] ?? null)); }, [id]);
  const [inspectors, setInspectors] = useState<{ user_id: string; note: string | null }[]>([]);
  const people = usePeople([p?.builder_id, ...stars, ...inspectors.map((x) => x.user_id)]);

  const load = useCallback(async () => {
    const db = sb();
    const [a, s, c] = await Promise.all([
      db.from('published').select('*, sessions(title)').eq('id', id).maybeSingle(),
      db.from('stars').select('user_id').eq('published_id', id),
      db.rpc('can_star', { pid: id }),
    ]);
    setP((a.data as Pub) ?? null);
    setStars((s.data ?? []).map((x) => x.user_id));
    db.from('inspections').select('user_id, note').eq('published_id', id).order('created_at').then(({ data }) => setInspectors(data ?? []));
    setCanStar(!!c.data);
  }, [id]);
  useEffect(() => { if (configured) load(); }, [load]);

  const starred = !!me && stars.includes(me.id);
  const toggleStar = async () => {
    if (!me || !p) return;
    if (guestBlocked('star games')) return;
    if (starred) await sb().from('stars').delete().eq('published_id', id).eq('user_id', me.id);
    else if (!canStar) return toast(p.builder_id === me.id ? 'You can’t star your own work' : 'Only people who watched this being built can star it');
    else {
      const { error } = await sb().from('stars').insert({ published_id: id, user_id: me.id });
      if (error) return toast('Could not star');
      sound.star();
      toast('Starred');
    }
    load();
  };
  const isHtml = !!p?.path && /\.html?$/i.test(p.path);
  const play = () => p && isHtml && modal(<PlayModal title={p.title} content={p.content ?? ''} publishedId={p.id} sessionId={p.session_id} builderId={p.builder_id} />);
  useKeys({ s: toggleStar, p: () => isHtml && setPreview((v) => !v), y: play }, [starred, canStar, p, isHtml]);

  const code = useMemo(() => {
    if (!p?.content) return '';
    try {
      return p.language && hljs.getLanguage(p.language) ? hljs.highlight(p.content, { language: p.language, ignoreIllegals: true }).value
        : hljs.highlightAuto(p.content.slice(0, 60_000)).value;
    } catch { return ''; }
  }, [p?.content, p?.language]);

  if (!configured) return <NotConfigured />;
  if (p === undefined) return <div className="empty"><p>Loading…</p></div>;
  if (!p) return <div className="empty"><h2>Not found</h2><p>It may have been unpublished, or it’s private.</p></div>;
  const who = people(p.builder_id);

  return (
    <main className="page">
      <div className="pub-head">
        <div style={{ flex: 1, minWidth: 260 }}>
          <span className="kicker">{rel?.game ? <><span className="rel-badge">Launch v{rel.version}</span> · launched {ago(p.created_at)}</> : <>{p.kind === 'link' ? 'Claude artifact' : p.path} · launched {ago(p.created_at)}</>}{p.visibility === 'private' ? ' · private' : ''}</span>
          <h1>{p.title}</h1>
          {p.description && <p className="mute" style={{ margin: '4px 0 0' }}>{p.description}</p>}
          <p style={{ margin: '10px 0 0', display: 'flex', gap: 8, alignItems: 'center' }}>
            <Avatar p={who} size={24} />
            {who.handle ? <Link href={`/u/${who.handle}`}>{who.name}</Link> : who.name}
            {p.session_id && <span className="lbl">· built live in <Link href={`/s/${p.session_id}`}>{p.sessions?.title ?? 'a session'}</Link></span>}
          </p>
          {inspectors.length > 0 && (
            <p className="pub-inspected">
              <span className="lbl">Inspected and launched by</span>
              {inspectors.map((x) => { const q = people(x.user_id); return (
                <Link key={x.user_id} href={q.handle ? `/u/${q.handle}` : '#'} className="pub-insp" title={x.note ?? q.name}><Avatar p={q} size={22} /> {q.name.split(' ')[0]}</Link>
              ); })}
            </p>
          )}
        </div>
        <button className={`btn ${starred ? 'pri' : ''} starbtn`} onClick={toggleStar} aria-pressed={starred}>
          ★ {starred ? 'Starred' : 'Star'} <span className="mono">{stars.length}</span> <kbd>S</kbd>
        </button>
      </div>

      {rel && rel.latest !== p.id && (
        <div className="rel-newer">⚓ This is v{rel.version}. A newer launch is out (v{rel.releases}). <Link className="btn sm pri" href={`/a/${rel.latest}`}>Go to the newest</Link></div>
      )}
      {isHtml && (
        <section className="game-hero">
          <div className="gh-cab">
            <span className="cab-marquee"><span className="cab-badge">{rel?.game ? `Launch v${rel.version}` : 'Launched'}</span>{isMultiplayer(p.content ?? '') && <span className="cab-badge mp">Multiplayer</span>}</span>
            <span className="gh-title">{p.title}</span>
            <span style={{ display: 'flex', gap: 10, alignItems: 'center', flexWrap: 'wrap' }}>
              <button className="btn play big" onClick={play}>▶ Play <kbd>Y</kbd></button>
              {rel?.game && <button className="btn big gh-fork" onClick={() => fork('p', p.id, p.title)}>⑂ Fork</button>}
            </span>
            {me?.id === p.builder_id && (
              <span className="gh-upsell">
                <button className="btn sm ghost gh-invite" onClick={() => { const r = ROOMS[1]; pay({ ...r, context: 'launch-page', preview: <span className="ch-icon">{r.icon}</span> }); }}>🛶 Dinghy room (4 players) · Upgrade</button>
                <button className="btn sm ghost gh-invite" onClick={() => { const a = AWNINGS[1]; pay({ ...a, context: 'launch-page-booth', preview: <span className="ch-awning" style={{ background: `repeating-linear-gradient(90deg, ${a.look![0]} 0 18px, ${a.look![1]} 18px 36px)` }} /> }); }}>🎪 Dress up your booth</button>
              </span>
            )}
            <button className="btn sm ghost gh-invite" onClick={async () => { const url = `${location.origin}/play/p/${p.id}`; try { await navigator.clipboard.writeText(url); toast('Link copied. Send it to friends and play together.'); } catch { toast(url); } }}>Invite friends to play</button>
          </div>
          <div className="gh-board"><Leaderboard publishedId={p.id} /></div>
        </section>
      )}
      <div id="credits"><Credits publishedId={p.id} /></div>
      {rel?.game && me?.id === p.builder_id && p.visibility === 'public' && <RepoBadge id={p.id} />}

      {p.kind === 'link' ? (
        <a className="linkcard" href={p.link!} target="_blank" rel="noopener noreferrer">
          <span className="flourish">Open it</span>
          <span className="linkcard-url">{p.link}</span>
          <span className="lbl">Opens on claude.ai in a new tab</span>
        </a>
      ) : isHtml && !showCode ? (
        <button className="btn sm ghost" style={{ alignSelf: 'flex-start' }} onClick={() => setShowCode(true)}>Show how it’s made (the page and its code)</button>
      ) : (
        <div className="screen" style={{ minHeight: 420 }}>
          <div className="sbar">
            <span className="mono">{p.path}</span>
            {isHtml && <button className="btn sm" onClick={() => setPreview((v) => !v)}>{preview ? 'Code' : 'Preview'} <kbd>P</kbd></button>}
          </div>
          {isHtml && preview ? (
            <iframe className="preview" title={`Preview of ${p.title}`} sandbox="allow-scripts allow-forms allow-modals allow-pointer-lock" srcDoc={p.content ?? ''} style={{ minHeight: 520 }} />
          ) : code ? (
            <pre className="code hljs" dangerouslySetInnerHTML={{ __html: code }} />
          ) : (
            <pre className="code">{p.content}</pre>
          )}
        </div>
      )}


      {stars.length > 0 && (
        <div className="lbl" style={{ display: 'flex', gap: 8, alignItems: 'center', flexWrap: 'wrap' }}>
          Starred by {stars.slice(0, 12).map((u) => <Avatar key={u} p={people(u)} size={22} />)}
        </div>
      )}
    </main>
  );
}
