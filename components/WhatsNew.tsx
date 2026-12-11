'use client';
/**
 * What's New: the ship's log. Every substantive change to Tugboat, newest first, grouped by day. Entries you haven't
 * seen yet are marked "new" (remembered per browser); opening the page marks everything seen. Filter by kind of change.
 */
import Link from 'next/link';
import { useCallback, useEffect, useRef, useState } from 'react';
import { sb, configured } from '@/lib/supabase';
import { sound } from './sound';
import { Avatar, ago, useMe, usePeople, useUI, type Person, guestBlocked } from './ui';
import { LATEST, LOG, markSeen, seenId, TAGS, type LogEntry, type Tag } from '@/lib/changelog';

const day = (d: string) => new Date(`${d}T12:00:00`).toLocaleDateString(undefined, { weekday: 'long', month: 'long', day: 'numeric' });
const REACTS = [{ id: 'fire', e: '🔥', label: 'Love it' }, { id: 'party', e: '🎉', label: 'Finally' }, { id: 'heart', e: '❤️', label: 'Delightful' }, { id: 'think', e: '🤔', label: 'Not sure' }] as const;
type React = { entry_id: string; user_id: string; emoji: string };
type Comment = { id: string; entry_id: string; user_id: string; body: string; created_at: string };

/** Reactions and comments for every entry, live. */
function useFeedback() {
  const [reacts, setReacts] = useState<React[]>([]);
  const [comments, setComments] = useState<Comment[]>([]);
  const [ready, setReady] = useState(true);
  const load = useCallback(async () => {
    if (!configured) return;
    const db = sb();
    const [r, c] = await Promise.all([
      db.from('log_reactions').select('entry_id, user_id, emoji').limit(5000),
      db.from('log_comments').select('id, entry_id, user_id, body, created_at').order('created_at').limit(2000),
    ]);
    if (r.error && /log_reactions/.test(r.error.message)) setReady(false);
    setReacts((r.data as React[]) ?? []);
    setComments((c.data as Comment[]) ?? []);
  }, []);
  useEffect(() => {
    load();
    if (!configured) return;
    const ch = sb().channel('ships-log')
      .on('postgres_changes', { event: '*', schema: 'public', table: 'log_reactions' }, () => load())
      .on('postgres_changes', { event: '*', schema: 'public', table: 'log_comments' }, () => load())
      .subscribe();
    return () => { sb().removeChannel(ch); };
  }, [load]);
  return { reacts, comments, ready, load, setReacts, setComments };
}

export default function WhatsNew() {
  const me = useMe();
  const { toast } = useUI();
  const fb = useFeedback();
  const [seen, setSeen] = useState<string | null | undefined>(undefined);
  const [tag, setTag] = useState<Tag | 'all'>('all');
  const [open, setOpen] = useState<string | null>(null);
  useEffect(() => {
    setSeen(seenId()); markSeen(); window.dispatchEvent(new Event('tugboat-log-seen'));
    const h = window.location.hash.slice(1); if (h) setOpen(h);
  }, []);
  // cards rise into view as you scroll; the little tug on the line follows how far down the log you are
  const rail = useRef<HTMLOListElement>(null);
  const [progress, setProgress] = useState(0);
  useEffect(() => {
    const io = new IntersectionObserver((es) => es.forEach((e) => { if (e.isIntersecting) { e.target.classList.add('in'); io.unobserve(e.target); } }), { rootMargin: '0px 0px -8% 0px' });
    document.querySelectorAll('.wn-entry:not(.in)').forEach((el) => io.observe(el));
    const onScroll = () => {
      const r = rail.current?.getBoundingClientRect(); if (!r) return;
      setProgress(Math.min(1, Math.max(0, (window.innerHeight * 0.45 - r.top) / Math.max(1, r.height))));
    };
    onScroll(); window.addEventListener('scroll', onScroll, { passive: true });
    return () => { io.disconnect(); window.removeEventListener('scroll', onScroll); };
  }, [tag, fb.reacts.length]);

  const people = usePeople(fb.comments.map((c) => c.user_id));
  const cut = seen ? LOG.findIndex((e) => e.id === seen) : -1;
  const isNew = (i: number) => seen !== undefined && seen !== LATEST && (cut < 0 ? i < 9 : i < cut);
  const fresh = LOG.filter((_, i) => isNew(i)).length;
  const shown = LOG.map((e, i) => ({ e, i })).filter(({ e }) => tag === 'all' || e.tag === tag);
  const days = [...new Set(shown.map(({ e }) => e.date))];
  const headline = LOG.find((e) => e.big) ?? LOG[0];
  const count = (t: Tag | 'all') => (t === 'all' ? LOG.length : LOG.filter((e) => e.tag === t).length);
  const talk = fb.comments.length, loved = fb.reacts.length;

  const react = async (entry: string, emoji: string) => {
    if (!me) return toast('Sign in to react');
    if (guestBlocked('react')) return;
    if (!fb.ready) return toast('Reactions need a database update: run 20261212100000_log_feedback.sql in the Supabase SQL editor');
    const mine = fb.reacts.some((r) => r.entry_id === entry && r.user_id === me.id && r.emoji === emoji);
    fb.setReacts((l) => mine ? l.filter((r) => !(r.entry_id === entry && r.user_id === me.id && r.emoji === emoji)) : [...l, { entry_id: entry, user_id: me.id, emoji }]);
    const { error } = mine
      ? await sb().from('log_reactions').delete().eq('entry_id', entry).eq('user_id', me.id).eq('emoji', emoji)
      : await sb().from('log_reactions').insert({ entry_id: entry, emoji });
    if (error) { toast('Couldn’t save that'); fb.load(); }
    else if (!mine) sound.star();
  };

  return (
    <main className="wn">
      <header className="wn-hero">
        <span className="wn-stars" aria-hidden />
        <div className="wn-hero-text">
          <span className="wn-kicker">📜 The ship’s log</span>
          <h1>What’s new<br />on Tugboat</h1>
          <p>{fresh ? <><b>{fresh} new</b> since you last looked.</> : <>You’re all caught up.</>} We ship something most days. React, tell us what you think, and we’ll keep building.</p>
          <div className="wn-stats">
            <span><b>{LOG.length}</b> changes</span>
            <span><b>{new Set(LOG.map((e) => e.date)).size}</b> days at sea</span>
            {loved > 0 && <span><b>{loved}</b> reactions</span>}
            {talk > 0 && <span><b>{talk}</b> {talk === 1 ? 'comment' : 'comments'}</span>}
          </div>
        </div>
        {headline && (
          <a className="wn-feature" href={`#${headline.id}`} onClick={() => setOpen(headline.id)}>
            <span className="wn-feature-tag">Latest headline</span>
            <span className="wn-feature-icon" aria-hidden>{TAGS[headline.tag].icon}</span>
            <b>{headline.title}</b>
            <span>{headline.blurb}</span>
            <span className="wn-feature-go">Read & react ↓</span>
          </a>
        )}
        <span className="wn-swell" aria-hidden />
      </header>

      <nav className="wn-filter" role="tablist" aria-label="Kinds of change">
        <button role="tab" aria-selected={tag === 'all'} onClick={() => setTag('all')}>Everything <i>{count('all')}</i></button>
        {(Object.keys(TAGS) as Tag[]).filter((t) => count(t)).map((t) => (
          <button key={t} role="tab" aria-selected={tag === t} className={`t-${t}`} onClick={() => setTag(t)}>{TAGS[t].icon} {TAGS[t].label} <i>{count(t)}</i></button>
        ))}
      </nav>

      <ol className="wn-rail" ref={rail}>
        <span className="wn-tug" style={{ top: `${progress * 100}%` }} aria-hidden>⛴️</span>
        {days.map((d) => (
          <li key={d} className="wn-day">
            <h2 className="wn-date"><span className="wn-buoy" aria-hidden />{day(d)}</h2>
            <ul>
              {shown.filter(({ e }) => e.date === d).map(({ e, i }) => {
                const rs = fb.reacts.filter((r) => r.entry_id === e.id), cs = fb.comments.filter((c) => c.entry_id === e.id);
                const isOpen = open === e.id;
                return (
                  <li key={e.id} id={e.id} className={`wn-entry t-${e.tag} ${e.big ? 'big' : ''} ${isNew(i) ? 'fresh' : ''}`}>
                    {isNew(i) && <span className="wn-new">New</span>}
                    <span className="wn-tag">{TAGS[e.tag].icon} {TAGS[e.tag].label}</span>
                    <h3>{e.title}</h3>
                    <p>{e.blurb}</p>
                    {e.bullets && <ul className="wn-bullets">{e.bullets.map((b) => <li key={b}>{b}</li>)}</ul>}
                    <div className="wn-acts">
                      <span className="wn-reacts">
                        {REACTS.map((r) => {
                          const n = rs.filter((x) => x.emoji === r.id).length, mine = !!me && rs.some((x) => x.emoji === r.id && x.user_id === me.id);
                          return <button key={r.id} className={`wn-react ${mine ? 'on' : ''} ${n ? 'has' : ''}`} onClick={() => react(e.id, r.id)} title={r.label} aria-pressed={mine}>{r.e}{n ? <i>{n}</i> : null}</button>;
                        })}
                      </span>
                      <button className={`wn-talk ${isOpen ? 'on' : ''}`} onClick={() => setOpen(isOpen ? null : e.id)} aria-expanded={isOpen}>💬 {cs.length ? `${cs.length} ${cs.length === 1 ? 'comment' : 'comments'}` : 'Tell us what you think'}</button>
                      {e.try && <Link className="btn sm pri wn-try" href={e.try.href}>{e.try.label} →</Link>}
                    </div>
                    {isOpen && <Thread entry={e.id} comments={cs} people={people} fb={fb} />}
                  </li>
                );
              })}
            </ul>
          </li>
        ))}
        <li className="wn-day wn-origin"><h2 className="wn-date"><span className="wn-buoy" aria-hidden />Where it all began</h2><p className="lbl">December 7, 2026: Tugboat leaves the harbor for the first time.</p></li>
      </ol>
    </main>
  );
}

function Thread({ entry, comments, people, fb }: { entry: string; comments: Comment[]; people: (id: string) => Person; fb: ReturnType<typeof useFeedback> }) {
  const me = useMe();
  const { toast } = useUI();
  const [text, setText] = useState('');
  const [busy, setBusy] = useState(false);
  const post = async () => {
    const body = text.trim(); if (!body || busy) return;
    if (guestBlocked('comment')) return;
    if (!fb.ready) return toast('Comments need a database update: run 20261212100000_log_feedback.sql in the Supabase SQL editor');
    setBusy(true);
    const { data, error } = await sb().from('log_comments').insert({ entry_id: entry, body }).select('id, entry_id, user_id, body, created_at').single();
    setBusy(false);
    if (error) return toast('Couldn’t post that');
    fb.setComments((l) => (l.some((c) => c.id === (data as Comment).id) ? l : [...l, data as Comment]));
    setText(''); sound.send(); toast('Thanks! This goes straight to the people building Tugboat ⚓');
  };
  const remove = async (id: string) => { fb.setComments((l) => l.filter((c) => c.id !== id)); await sb().from('log_comments').delete().eq('id', id); };
  return (
    <div className="wn-thread">
      {comments.length === 0 && <p className="lbl">Be the first: what do you like, what’s confusing, what should we build next?</p>}
      {comments.map((c) => {
        const p = people(c.user_id);
        return (
          <div key={c.id} className="wn-comment">
            <Avatar p={p} size={28} />
            <span><b>{p.name}</b> <span className="lbl">{ago(c.created_at)}</span>{me?.id === c.user_id && <button className="wn-del" onClick={() => remove(c.id)}>delete</button>}<br />{c.body}</span>
          </div>
        );
      })}
      {me ? (
        <form className="wn-say" onSubmit={(ev) => { ev.preventDefault(); post(); }}>
          <Avatar p={people(me.id)} size={28} />
          <textarea className="field" rows={2} maxLength={1000} value={text} onChange={(ev) => setText(ev.target.value)} placeholder="What do you think of this change?"
            onKeyDown={(ev) => { if (ev.key === 'Enter' && !ev.shiftKey) { ev.preventDefault(); post(); } }} />
          <button className="btn pri" disabled={!text.trim() || busy}>Post <kbd>⏎</kbd></button>
        </form>
      ) : <Link className="btn sm" href="/login">Sign in to comment</Link>}
    </div>
  );
}

/** The front-page button: What's new (N), with a count of entries you haven't seen. */
export function WhatsNewButton() {
  const [n, setN] = useState(0);
  useEffect(() => {
    const read = () => import('@/lib/changelog').then((m) => setN(m.unseenCount()));
    read(); window.addEventListener('tugboat-log-seen', read); return () => window.removeEventListener('tugboat-log-seen', read);
  }, []);
  return (
    <Link className={`btn whatsnew ${n ? 'has' : ''}`} href="/new" title="Everything new on Tugboat">
      {n ? <span className="whatsnew-dot" aria-hidden /> : '📜 '}What’s new{n ? <span className="whatsnew-n">{n}</span> : null} <kbd>N</kbd>
    </Link>
  );
}

const VISIT = 'tugboat.lastVisit';

/**
 * Welcome back: when you return after a day and a half or more, a note at the bottom of the front page tells you the
 * biggest thing that's new since your last visit (a headline release if there is one), with a way to try it.
 */
export function WelcomeBack() {
  const [show, setShow] = useState<LogEntry | null>(null);
  const [more, setMore] = useState(0);
  useEffect(() => {
    let last: number | null = null;
    try { last = Number(localStorage.getItem(VISIT)) || null; localStorage.setItem(VISIT, String(Date.now())); } catch { return; }
    if (!last || Date.now() - last < 36 * 3600_000) return;
    const seen = seenId();
    const cut = seen ? LOG.findIndex((e) => e.id === seen) : -1;
    const fresh = (cut < 0 ? LOG.filter((e) => Date.parse(`${e.date}T23:59:59`) > last!) : LOG.slice(0, cut));
    if (!fresh.length) return;
    setShow(fresh.find((e) => e.big) ?? fresh[0]);
    setMore(fresh.length - 1);
  }, []);
  if (!show) return null;
  return (
    <aside className="welcome-back" role="status">
      <span className="welcome-wave" aria-hidden>👋</span>
      <span className="welcome-main">
        <span className="lbl">Welcome back. New since you were here:</span>
        <b>{TAGS[show.tag].icon} {show.title}</b>
        <span className="welcome-blurb">{show.blurb}</span>
        <span className="welcome-acts">
          {show.try && <Link className="btn sm pri" href={show.try.href} onClick={() => setShow(null)}>{show.try.label} →</Link>}
          <Link className="btn sm" href="/new">{more ? `See all ${more + 1} new things` : 'What’s new'} <kbd>N</kbd></Link>
        </span>
      </span>
      <button className="welcome-x" onClick={() => setShow(null)} aria-label="Dismiss">✕</button>
    </aside>
  );
}
