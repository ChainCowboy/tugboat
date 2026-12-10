'use client';
/**
 * The First Mate: Claude keeps each Voyage's log. It rewrites "where it stands" as the crew works and adds a line
 * to the ship's log after each stretch of work. This shows it, plus "while you were away" when you come back aboard.
 */
import { useEffect, useState } from 'react';
import { sb, INGEST_URL } from '@/lib/supabase';
import type { Build, MateEntry } from './data';
import RichText from './RichText';
import { ago, useUI } from './ui';

/** When you were last aboard this Voyage (this browser), so we can say what happened since. */
export function useLastAboard(buildId: string) {
  const key = `tug_aboard_${buildId}`;
  const [last] = useState<number>(() => {
    try { return Number(localStorage.getItem(key) ?? 0); } catch { return 0; }
  });
  useEffect(() => {
    const save = () => { try { localStorage.setItem(key, String(Date.now())); } catch { /* private mode */ } };
    save();
    const t = setInterval(save, 30_000);
    return () => { clearInterval(t); save(); };
  }, [key]);
  return last;
}

export async function askMate(buildId: string): Promise<string | null> {
  const { data } = await sb().auth.getSession();
  const token = data.session?.access_token;
  if (!token || !INGEST_URL) return 'Sign in again, then try.';
  try {
    const res = await fetch(INGEST_URL, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json', Authorization: `Bearer ${token}` },
      body: JSON.stringify({ event: 'mate', build: buildId }),
    });
    const r = await res.json();
    if (r.ok) return null;
    if (r.reason === 'nothing new') return 'The First Mate is caught up: nothing new since the last entry.';
    if (r.reason === 'ran recently') return 'The First Mate just wrote; try again in a minute.';
    return r.error ?? `The First Mate couldn’t write (${r.reason ?? 'unknown'}).`;
  } catch {
    return 'Couldn’t reach the First Mate.';
  }
}

export function MatePanel({ build, entries, lastAboard }: { build: Build; entries: MateEntry[]; lastAboard: number }) {
  const { toast } = useUI();
  const [busy, setBusy] = useState(false);
  const update = async () => {
    setBusy(true);
    const err = await askMate(build.id);
    setBusy(false);
    toast(err ?? 'The First Mate updated the log.');
  };
  return (
    <section className="mate">
      <header className="mate-head">
        <span className="mate-badge" aria-hidden="true">⚓︎</span>
        <div style={{ flex: 1 }}>
          <h3 className="log-h" style={{ margin: 0 }}>First Mate</h3>
          <span className="lbl">{build.mate_at ? `Claude keeps the ship’s log · updated ${ago(build.mate_at)}` : 'Claude keeps the ship’s log as the crew works'}</span>
        </div>
        <button className="btn sm" onClick={update} disabled={busy} data-key=";">{busy ? 'Writing…' : 'Update now'} <kbd>;</kbd></button>
      </header>
      {build.mate_standing ? (
        <div className="rich mate-standing"><RichText text={build.mate_standing} /></div>
      ) : (
        <p className="note" style={{ margin: 0 }}>Nothing in the log yet. Once the crew trades a few prompts with Claude, the First Mate writes where things stand.</p>
      )}
      {entries.length > 0 && (
        <ol className="mate-log">
          {entries.slice(0, 12).map((e) => (
            <li key={e.id} className={lastAboard && Date.parse(e.created_at) > lastAboard ? 'new' : ''}>
              <span className="lbl">{ago(e.created_at)}</span> {e.text}
            </li>
          ))}
        </ol>
      )}
    </section>
  );
}

/** "While you were away": the log entries since you were last aboard, at the top of the feed. */
export function WhileAway({ entries, lastAboard, onOpen }: { entries: MateEntry[]; lastAboard: number; onOpen: () => void }) {
  const [hide, setHide] = useState(false);
  const since = lastAboard ? entries.filter((e) => Date.parse(e.created_at) > lastAboard) : [];
  if (hide || since.length === 0) return null;
  return (
    <div className="away" role="status">
      <div className="away-top">
        <b>While you were away</b>
        <span className="lbl">from the First Mate</span>
        <button className="btn sm ghost" onClick={() => setHide(true)} aria-label="Dismiss" data-key="Escape">✕ <kbd>Esc</kbd></button>
      </div>
      <ul>{since.slice(0, 4).reverse().map((e) => <li key={e.id}>{e.text}</li>)}</ul>
      <button className="btn sm" onClick={onOpen}>Open the log <kbd>W</kbd></button>
    </div>
  );
}
