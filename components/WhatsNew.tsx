'use client';
/**
 * What's New: the ship's log. Every substantive change to Tugboat, newest first, grouped by day. Entries you haven't
 * seen yet are marked "new" (remembered per browser); opening the page marks everything seen. Filter by kind of change.
 */
import Link from 'next/link';
import { useEffect, useState } from 'react';
import { LATEST, LOG, markSeen, seenId, TAGS, type LogEntry, type Tag } from '@/lib/changelog';

const day = (d: string) => new Date(`${d}T12:00:00`).toLocaleDateString(undefined, { weekday: 'long', month: 'long', day: 'numeric' });

export default function WhatsNew() {
  const [seen, setSeen] = useState<string | null | undefined>(undefined);
  const [tag, setTag] = useState<Tag | 'all'>('all');
  useEffect(() => { setSeen(seenId()); markSeen(); window.dispatchEvent(new Event('tugboat-log-seen')); }, []);
  const cut = seen ? LOG.findIndex((e) => e.id === seen) : -1;
  const isNew = (i: number) => seen !== undefined && seen !== LATEST && (cut < 0 ? i < 9 : i < cut);
  const shown = LOG.map((e, i) => ({ e, i })).filter(({ e }) => tag === 'all' || e.tag === tag);
  const days = [...new Set(shown.map(({ e }) => e.date))];
  const fresh = LOG.filter((_, i) => isNew(i)).length;
  return (
    <main className="log">
      <header className="log-head">
        <span className="kicker">The ship’s log</span>
        <h1>What’s new on Tugboat</h1>
        <p>{fresh
          ? <>{fresh} new since you last looked. We ship something most days; check back with <kbd>N</kbd> from the front page.</>
          : <>You’re all caught up. We ship something most days; check back with <kbd>N</kbd> from the front page.</>}</p>
        <div className="log-tags" role="tablist">
          <button role="tab" aria-selected={tag === 'all'} onClick={() => setTag('all')}>Everything</button>
          {(Object.keys(TAGS) as Tag[]).map((t) => (
            <button key={t} role="tab" aria-selected={tag === t} onClick={() => setTag(t)}>{TAGS[t].icon} {TAGS[t].label}</button>
          ))}
        </div>
      </header>
      <ol className="log-days">
        {days.map((d) => (
          <li key={d} className="log-day">
            <h2><span className="log-pin" aria-hidden />{day(d)}</h2>
            <ul>
              {shown.filter(({ e }) => e.date === d).map(({ e, i }) => (
                <li key={e.id} className={`log-entry ${e.big ? 'big' : ''} ${isNew(i) ? 'fresh' : ''}`}>
                  <span className="log-tag">{TAGS[e.tag].icon} {TAGS[e.tag].label}</span>
                  {isNew(i) && <span className="log-new">NEW</span>}
                  <h3>{e.title}</h3>
                  <p>{e.blurb}</p>
                  {e.bullets && <ul className="log-bullets">{e.bullets.map((b) => <li key={b}>{b}</li>)}</ul>}
                  {e.try && <Link className="btn sm" href={e.try.href}>{e.try.label} →</Link>}
                </li>
              ))}
            </ul>
          </li>
        ))}
      </ol>
    </main>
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
