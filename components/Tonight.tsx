'use client';
/**
 * Tonight on the Boardwalk: one game, one time, everyone plays together. The front page shows the next night (or the
 * one happening now) with a countdown, who's coming, "I'm in", and a calendar reminder. When it's on, Play joins a
 * room big enough for everyone (on the house). Anyone can plan one.
 */
import Link from 'next/link';
import { useCallback, useEffect, useState } from 'react';
import { sb, configured } from '@/lib/supabase';
import type { ArcadeGame } from './Arcade';
import { Avatar, useMe, usePeople, useTick, useUI, guestBlocked } from './ui';

type Night = { id: string; kind: 'a' | 'p'; game_id: string; title: string; note: string | null; starts_at: string; minutes: number; created_by: string };

const nice = (t: string) => t.replace(/\.html?$/i, '').replace(/[-_]+/g, ' ').replace(/\b\w/g, (c) => c.toUpperCase());

function when(at: Date) {
  const now = new Date(), tomorrow = new Date(now); tomorrow.setDate(now.getDate() + 1);
  const time = at.toLocaleTimeString(undefined, { hour: 'numeric', minute: '2-digit' });
  if (at.toDateString() === now.toDateString()) return `Tonight at ${time}`;
  if (at.toDateString() === tomorrow.toDateString()) return `Tomorrow at ${time}`;
  return `${at.toLocaleDateString(undefined, { weekday: 'long', month: 'short', day: 'numeric' })} at ${time}`;
}
function countdown(ms: number) {
  const m = Math.round(ms / 60_000);
  if (m < 60) return `in ${m} min`;
  const h = Math.floor(m / 60);
  return h < 24 ? `in ${h}h ${m % 60}m` : `in ${Math.round(h / 24)} days`;
}
/** A calendar file, so the night lands in whatever calendar you use. */
function ics(n: Night) {
  const f = (d: Date) => d.toISOString().replace(/[-:]/g, '').replace(/\.\d{3}/, '');
  const start = new Date(n.starts_at), end = new Date(start.getTime() + n.minutes * 60_000);
  const url = `${window.location.origin}/play/${n.kind}/${n.game_id}?night=${n.id}`;
  const body = ['BEGIN:VCALENDAR', 'VERSION:2.0', 'PRODID:-//Tugboat//Boardwalk night//EN', 'BEGIN:VEVENT', `UID:${n.id}@tugboat`,
    `DTSTAMP:${f(new Date())}`, `DTSTART:${f(start)}`, `DTEND:${f(end)}`, `SUMMARY:Boardwalk night: ${nice(n.title)}`,
    `DESCRIPTION:Everyone plays ${nice(n.title)} together on Tugboat. ${url}`, `URL:${url}`,
    'BEGIN:VALARM', 'TRIGGER:-PT10M', 'ACTION:DISPLAY', 'DESCRIPTION:Boardwalk night in 10 minutes', 'END:VALARM', 'END:VEVENT', 'END:VCALENDAR'].join('\r\n');
  return `data:text/calendar;charset=utf-8,${encodeURIComponent(body)}`;
}

export default function Tonight({ games }: { games: ArcadeGame[] | null }) {
  const me = useMe();
  const { toast } = useUI();
  useTick(30_000);
  const [night, setNight] = useState<Night | null | undefined>(undefined);
  const [coming, setComing] = useState<string[]>([]);
  const [planning, setPlanning] = useState(false);
  const load = useCallback(async () => {
    if (!configured) return;
    const db = sb();
    const { data } = await db.from('boardwalk_nights').select('*').gte('starts_at', new Date(Date.now() - 4 * 3600_000).toISOString()).order('starts_at').limit(5);
    const n = ((data as Night[]) ?? []).find((x) => Date.parse(x.starts_at) + x.minutes * 60_000 > Date.now()) ?? null;
    setNight(n);
    if (n) {
      const { data: r } = await db.from('boardwalk_rsvps').select('user_id').eq('night_id', n.id);
      setComing(((r as { user_id: string }[]) ?? []).map((x) => x.user_id));
    }
  }, []);
  useEffect(() => { load(); }, [load]);
  useEffect(() => {
    if (!configured) return;
    const ch = sb().channel('boardwalk-nights')
      .on('postgres_changes', { event: '*', schema: 'public', table: 'boardwalk_nights' }, () => load())
      .on('postgres_changes', { event: '*', schema: 'public', table: 'boardwalk_rsvps' }, () => load())
      .subscribe();
    return () => { sb().removeChannel(ch); };
  }, [load]);
  const people = usePeople([...coming, night?.created_by]);
  if (night === undefined) return null;

  if (!night) {
    return (
      <section className="tonight quiet">
        <span className="tonight-lights" aria-hidden />
        <div className="tonight-main">
          <span className="tonight-kicker">🎡 Boardwalk night</span>
          <b>Pick a game and a time. Everyone plays it together.</b>
          <span className="lbl">The room’s big enough for the whole harbor, on the house.</span>
        </div>
        {me ? <button className="btn pri" onClick={() => { if (!guestBlocked('plan a night')) setPlanning(true); }}>Plan a night</button> : <Link className="btn" href="/login">Sign in to plan one</Link>}
        {planning && <PlanNight games={games} close={() => setPlanning(false)} done={() => { setPlanning(false); load(); }} />}
      </section>
    );
  }

  const start = Date.parse(night.starts_at), now = Date.now();
  const live = now >= start - 5 * 60_000;
  const going = !!me && coming.includes(me.id);
  const rsvp = async () => {
    if (!me) return toast('Sign in to say you’re coming');
    if (guestBlocked('say you’re coming')) return;
    const q = going ? sb().from('boardwalk_rsvps').delete().eq('night_id', night.id).eq('user_id', me.id) : sb().from('boardwalk_rsvps').insert({ night_id: night.id });
    const { error } = await q;
    if (error) return toast(/boardwalk/.test(error.message) ? 'Run the credits_and_tonight update in Supabase first' : 'Couldn’t save that');
    toast(going ? 'Maybe next time' : 'You’re in. See you on the Boardwalk 🎡');
    load();
  };
  const cancel = async () => {
    const { error } = await sb().from('boardwalk_nights').delete().eq('id', night.id);
    if (!error) { toast('Night cancelled'); load(); }
  };
  const playHref = `/play/${night.kind}/${night.game_id}?night=${night.id}`;
  return (
    <section className={`tonight ${live ? 'on' : ''}`}>
      <span className="tonight-lights" aria-hidden />
      <div className="tonight-main">
        <span className="tonight-kicker">{live ? <><i className="booth-dot" /> Happening now on the Boardwalk</> : `🎡 ${when(new Date(start))} · ${countdown(start - now)}`}</span>
        <b>{nice(night.title)}</b>
        <span className="lbl">{night.note ?? 'Everyone plays together. The room fits the whole harbor, on the house.'}{` · planned by ${people(night.created_by).name.split(' ')[0]}`}</span>
      </div>
      <div className="tonight-crowd">
        <span className="stack">{coming.slice(0, 8).map((u) => <Avatar key={u} p={people(u)} size={28} />)}</span>
        <span className="lbl">{coming.length ? `${coming.length} coming` : 'Be the first in'}</span>
      </div>
      <div className="tonight-acts">
        {live
          ? <Link className="btn play big" href={playHref}>▶ Join the match</Link>
          : <>
              <button className={`btn ${going ? '' : 'pri'}`} onClick={rsvp}>{going ? '✓ You’re in' : 'I’m in'}</button>
              <a className="btn" href={ics(night)} download="boardwalk-night.ics">📅 Remind me</a>
            </>}
        {me?.id === night.created_by && !live && <button className="btn sm ghost" onClick={cancel}>Cancel night</button>}
      </div>
    </section>
  );
}

function PlanNight({ games, close, done }: { games: ArcadeGame[] | null; close: () => void; done: () => void }) {
  const { toast } = useUI();
  const list = games ?? [];
  const [pick, setPick] = useState(list[0] ? `${list[0].kind}:${list[0].id}` : '');
  // default: tonight at 8, or tomorrow if it's past 7
  const [at, setAt] = useState(() => {
    const d = new Date(); if (d.getHours() >= 19) d.setDate(d.getDate() + 1); d.setHours(20, 0, 0, 0);
    const z = (n: number) => String(n).padStart(2, '0');
    return `${d.getFullYear()}-${z(d.getMonth() + 1)}-${z(d.getDate())}T20:00`;
  });
  const [note, setNote] = useState('');
  const save = async () => {
    const g = list.find((x) => `${x.kind}:${x.id}` === pick);
    if (!g) return toast('Pick a game');
    const starts = new Date(at);
    if (Number.isNaN(starts.getTime()) || starts.getTime() < Date.now() - 60_000) return toast('Pick a time that hasn’t happened yet');
    const { error } = await sb().from('boardwalk_nights').insert({ kind: g.kind, game_id: g.id, title: nice(g.title), starts_at: starts.toISOString(), note: note.trim() || null });
    if (error) return toast(/boardwalk/.test(error.message) ? 'Run the credits_and_tonight update in Supabase first' : `Couldn’t plan it: ${error.message}`);
    toast('Night planned. Tell your crew 🎡');
    done();
  };
  return (
    <div className="nest-scrim" onMouseDown={(e) => { if (e.target === e.currentTarget) close(); }}>
      <form className="heading-form tonight-form" onSubmit={(e) => { e.preventDefault(); save(); }} onKeyDown={(e) => { if (e.key === 'Escape') close(); }}>
        <span className="lbl">Plan a Boardwalk night</span>
        <h3>Everyone plays one game, together</h3>
        <label className="lbl" htmlFor="night-game">Game</label>
        <select id="night-game" className="field" value={pick} onChange={(e) => setPick(e.target.value)} autoFocus>
          {list.map((g) => <option key={`${g.kind}:${g.id}`} value={`${g.kind}:${g.id}`}>{nice(g.title)}{g.multiplayer ? ' · 👥 multiplayer' : ''}</option>)}
        </select>
        <label className="lbl" htmlFor="night-at">When</label>
        <input id="night-at" className="field" type="datetime-local" value={at} onChange={(e) => setAt(e.target.value)} />
        <label className="lbl" htmlFor="night-note">A line for the poster (optional)</label>
        <input id="night-note" className="field" maxLength={200} value={note} onChange={(e) => setNote(e.target.value)} placeholder="e.g. Loser buys the first round. Bring your best foghorn." />
        <div className="role-actions"><button type="button" className="btn" onClick={close}>Cancel <kbd>Esc</kbd></button><button className="btn pri">Plan it <kbd>⏎</kbd></button></div>
      </form>
    </div>
  );
}
