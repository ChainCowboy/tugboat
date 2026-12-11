'use client';
/**
 * The Crow's Nest: the lookout at the top of the mast. Press K from anywhere.
 *   Horizon: who's on deck across your Crews, what's waiting for you, nudges, flags, what just launched.
 *   Chart:   the Captain's view of every Voyage you lead: who's on deck, the to-do list, open flags, ideas waiting.
 * Also: nudges from a spotter pop up here on the site (and in the Mac menu bar).
 */
import Link from 'next/link';
import { useRouter } from 'next/navigation';
import { useCallback, useEffect, useState } from 'react';
import { sb, configured } from '@/lib/supabase';
import type { Crew, Flag, Nudge, Todo } from './data';
import { sound } from './sound';
import Todos, { DueChip } from './Todos';
import { COURSES, etaLabel } from './Mission';
import RichText from './RichText';

/** The First Mate's first bullet, without the markdown. */
const firstLine = (s: string) => s.split('\n').map((l) => l.replace(/^[-*•\s]+/, '').trim()).find(Boolean)?.slice(0, 140) ?? '';
import { ago, Avatar, useMe, usePeople } from './ui';

type Voyage = { id: string; title: string; visibility: string; updated_at: string; note: string | null; created_by: string; mate_standing?: string | null; mate_at?: string | null; mission?: string | null; course?: string; eta?: string | null };
type OnDeck = { id: string; title: string; builder_id: string; build_id: string | null; started_at: string };
type Sug = { id: string; body: string; user_id: string; build_id: string | null; session_id: string | null; pinned: boolean; created_at: string };
type Pub = { id: string; title: string; builder_id: string; created_at: string };
type Kind = 'nudge' | 'flag' | 'idea' | 'launch' | 'credit';
type Credit = { published_id: string; title: string; builder_id: string; created_at: string; roles: string[] };

/** Nudges for me pop up as a flag in the corner, with a soft sound. */
export function NudgeInbox() {
  const me = useMe();
  const people = usePeople([]);
  const [shown, setShown] = useState<(Nudge & { from: string; voyage: string; href?: string })[]>([]);
  useEffect(() => {
    if (!me || !configured) return;
    const db = sb();
    const ch = db
      .channel(`nudges-${me.id}`)
      .on('postgres_changes', { event: 'INSERT', schema: 'public', table: 'nudges' }, async (e) => {
        const n = e.new as Nudge;
        if (n.from_user === me.id) return;
        if (n.to_user && n.to_user !== me.id) return;
        if (!n.to_user) {
          // "Everyone on deck": only if I'm on deck on that Voyage.
          const { data } = await db.from('sessions').select('id').eq('builder_id', me.id).eq('live', true).eq('build_id', n.build_id).maybeSingle();
          if (!data) return;
        }
        const [{ data: f }, { data: b }] = await Promise.all([
          db.from('profiles').select('display_name').eq('id', n.from_user).maybeSingle(),
          db.from('builds').select('title').eq('id', n.build_id).maybeSingle(),
        ]);
        sound.star();
        setShown((l) => [...l, { ...n, from: f?.display_name ?? 'A spotter', voyage: b?.title ?? '' }]);
        setTimeout(() => setShown((l) => l.filter((x) => x.id !== n.id)), 12_000);
        db.from('nudge_seen').insert({ nudge_id: n.id, user_id: me.id }).then(() => {});
      })
      .subscribe();
    return () => { db.removeChannel(ch); };
  }, [me]);
  // Someone asks you to inspect their release: pop it up too.
  useEffect(() => {
    if (!me || !configured) return;
    const db = sb();
    const ch = db.channel(`asks-${me.id}`)
      .on('postgres_changes', { event: 'INSERT', schema: 'public', table: 'signoff_asks', filter: `user_id=eq.${me.id}` }, async (e) => {
        const a = e.new as { request_id: string; asked_by: string };
        const [{ data: f }, { data: r }] = await Promise.all([
          db.from('profiles').select('display_name').eq('id', a.asked_by).maybeSingle(),
          db.from('launch_requests').select('title').eq('id', a.request_id).maybeSingle(),
        ]);
        sound.aboard();
        const n = { id: 'ask-' + a.request_id, build_id: '', from_user: a.asked_by, to_user: me.id, text: `Inspect “${r?.title ?? 'a launch'}” and sign off?`, created_at: new Date().toISOString(), from: f?.display_name ?? 'Someone', voyage: 'asks you to inspect', href: `/launch/${a.request_id}` };
        setShown((l) => [...l, n]);
        setTimeout(() => setShown((l) => l.filter((x) => x.id !== n.id)), 15_000);
      })
      .subscribe();
    return () => { db.removeChannel(ch); };
  }, [me]);
  void people;
  if (!shown.length) return null;
  return (
    <div className="nudges" role="status" aria-live="polite">
      {shown.map((n) => (
        <Link key={n.id} href={n.href ?? `/v/${n.build_id}`} className="nudge" onClick={() => setShown((l) => l.filter((x) => x.id !== n.id))}>
          <span className="lbl">⚑ {n.from} · {n.voyage}</span>
          <span className="nudge-text">{n.text}</span>
        </Link>
      ))}
    </div>
  );
}

/** Everything you can move to on the lookout, top to bottom. */
const nestRows = () => [...document.querySelectorAll<HTMLElement>('.nest .nest-row, .nest .linkish')];

export default function CrowsNest({ close }: { close: () => void }) {
  const me = useMe();
  const router = useRouter();
  const [lens, setLens] = useState<'horizon' | 'chart'>('horizon');
  const [onDeck, setOnDeck] = useState<OnDeck[]>([]);
  const [voyages, setVoyages] = useState<Record<string, Voyage>>({});
  const [sugs, setSugs] = useState<Sug[]>([]);
  const [mine, setMine] = useState<Todo[]>([]);
  const [flags, setFlags] = useState<Flag[]>([]);
  const [nudges, setNudges] = useState<Nudge[]>([]);
  const [pubs, setPubs] = useState<Pub[]>([]);
  const [credits, setCredits] = useState<Credit[]>([]);
  const [inspect, setInspect] = useState<{ request_id: string; asked_by: string; created_at: string; title: string; builder_id: string }[]>([]);
  const [captained, setCaptained] = useState<Voyage[]>([]);
  const [chart, setChart] = useState<Record<string, { crew: Crew[]; todos: Todo[]; flags: Flag[]; sugs: number }>>({});
  const [loaded, setLoaded] = useState(false);
  // What you've cleared off the lookout (kept in the database, so it stays cleared on every device)
  const [cleared, setCleared] = useState<Set<string>>(new Set());
  const [undo, setUndo] = useState<{ label: string; items: [Kind, string][]; todo?: string } | null>(null);
  const people = usePeople([
    ...onDeck.map((s) => s.builder_id), ...inspect.map((x) => x.asked_by), ...sugs.map((x) => x.user_id), ...nudges.map((n) => n.from_user), ...pubs.map((p) => p.builder_id), ...credits.map((c) => c.builder_id),
    ...flags.map((f) => f.created_by), ...Object.values(chart).flatMap((c) => c.crew.map((m) => m.user_id)),
  ]);

  const load = useCallback(async () => {
    if (!me) return;
    const db = sb();
    const [live, crewRows, todosMine, nd, pb] = await Promise.all([
      db.from('sessions').select('id, title, builder_id, build_id, started_at').eq('live', true).order('started_at', { ascending: false }).limit(40),
      db.from('build_members').select('build_id, role, builds(*)').eq('user_id', me.id),
      db.from('todos').select('*').eq('assignee', me.id).eq('done', false).order('created_at').limit(20),
      db.from('nudges').select('*').or(`to_user.eq.${me.id},to_user.is.null`).neq('from_user', me.id).gte('created_at', new Date(Date.now() - 86_400_000).toISOString()).order('created_at', { ascending: false }).limit(10),
      db.from('published').select('id, title, builder_id, created_at').order('created_at', { ascending: false }).limit(12),
    ]);
    const { data: ia } = await db.from('signoff_asks').select('request_id, asked_by, created_at, launch_requests(title, builder_id)').eq('user_id', me.id).order('created_at', { ascending: false }).limit(20);
    setInspect(((ia ?? []) as unknown as { request_id: string; asked_by: string; created_at: string; launch_requests: { title: string; builder_id: string } | null }[])
      .filter((x) => x.launch_requests).map((x) => ({ request_id: x.request_id, asked_by: x.asked_by, created_at: x.created_at, title: x.launch_requests!.title, builder_id: x.launch_requests!.builder_id })));
    // Launches that put you in the credits (tester, crew, inspector), one row per game
    const { data: cr } = await db.rpc('my_credits', { p_days: 14 });
    const byGame = new Map<string, Credit>();
    for (const r of ((cr as (Omit<Credit, 'roles'> & { role: string })[]) ?? [])) {
      const c = byGame.get(r.published_id) ?? { published_id: r.published_id, title: r.title, builder_id: r.builder_id, created_at: r.created_at, roles: [] };
      if (!c.roles.includes(r.role)) c.roles.push(r.role);
      byGame.set(r.published_id, c);
    }
    setCredits([...byGame.values()]);
    const { data: cl } = await db.from('nest_cleared').select('kind, ref_id').eq('user_id', me.id).gte('cleared_at', new Date(Date.now() - 30 * 864e5).toISOString());
    setCleared(new Set(((cl as { kind: string; ref_id: string }[]) ?? []).map((c) => `${c.kind}:${c.ref_id}`)));
    type Row = { build_id: string; role: string; builds: (Voyage & { status: string }) | null };
    const rows = ((crewRows.data as unknown as Row[]) ?? []).filter((r) => r.builds && r.builds.status === 'open');
    const v: Record<string, Voyage> = {};
    rows.forEach((r) => { v[r.build_id] = r.builds!; });
    const myVessels = Object.keys(v);
    const [sg, fl, lv] = await Promise.all([
      myVessels.length
        ? db.from('chat_messages').select('id, body, user_id, build_id, session_id, pinned, created_at').in('build_id', myVessels).eq('is_suggestion', true).eq('used', false).neq('user_id', me.id).order('created_at', { ascending: false }).limit(20)
        : Promise.resolve({ data: [] }),
      myVessels.length ? db.from('flags').select('*').in('build_id', myVessels).eq('resolved', false).order('created_at', { ascending: false }).limit(30) : Promise.resolve({ data: [] }),
      // Titles for Voyages people are on deck in, that I'm not crew of.
      Promise.resolve(null),
    ]);
    void lv;
    const liveRows = (live.data as OnDeck[]) ?? [];
    const others = [...new Set(liveRows.map((s) => s.build_id).filter((b): b is string => !!b && !v[b]))];
    if (others.length) {
      const { data } = await db.from('builds').select('id, title, visibility, updated_at, note, created_by, mate_standing, mate_at').in('id', others);
      ((data as Voyage[]) ?? []).forEach((b) => { v[b.id] = b; });
    }
    setOnDeck(liveRows);
    setVoyages(v);
    setSugs((sg.data as Sug[]) ?? []);
    setFlags((fl.data as Flag[]) ?? []);
    setMine((todosMine.data as Todo[]) ?? []);
    setNudges((nd.data as Nudge[]) ?? []);
    setPubs((pb.data as Pub[]) ?? []);

    // The Captain's chart: every Voyage I lead.
    const cap = rows.filter((r) => r.role === 'owner').map((r) => r.builds!) as Voyage[];
    setCaptained(cap);
    if (cap.length) {
      const capIds = cap.map((c) => c.id);
      const [cr, td] = await Promise.all([
        db.from('build_members').select('*').in('build_id', capIds),
        db.from('todos').select('*').in('build_id', capIds).order('created_at'),
      ]);
      const c: typeof chart = {};
      for (const id of capIds) {
        c[id] = {
          crew: ((cr.data as Crew[]) ?? []).filter((m) => m.build_id === id),
          todos: ((td.data as Todo[]) ?? []).filter((t) => t.build_id === id),
          flags: ((fl.data as Flag[]) ?? []).filter((f) => f.build_id === id),
          sugs: ((sg.data as Sug[]) ?? []).filter((x) => x.build_id === id).length,
        };
      }
      setChart(c);
    }
    setLoaded(true);
  }, [me]);
  useEffect(() => { if (configured) load(); }, [load]);
  useEffect(() => { const t = setInterval(load, 15_000); return () => clearInterval(t); }, [load]);

  useEffect(() => {
    const onKey = (e: KeyboardEvent) => {
      const typing = (e.target as HTMLElement)?.closest('input, textarea, select, [contenteditable]');
      // While the lookout is open, its keys win over the page underneath.
      const stop = () => { e.preventDefault(); e.stopPropagation(); };
      if (e.key === 'Escape') { stop(); close(); }
      else if (typing || e.metaKey || e.ctrlKey) return;
      else if (e.key === 'h' || e.key === 'H') { stop(); setLens('horizon'); }
      else if (e.key === 'c' || e.key === 'C') { stop(); setLens('chart'); }
      else if (e.key === 'ArrowDown' || e.key === 'ArrowUp') {
        // ↑ ↓ move through everything on the lookout, wherever the focus was when it opened
        stop();
        const rows = nestRows(); if (!rows.length) return;
        const i = rows.findIndex((r) => r === document.activeElement || r.contains(document.activeElement));
        const next = i < 0 ? (e.key === 'ArrowDown' ? 0 : rows.length - 1) : (i + (e.key === 'ArrowDown' ? 1 : -1) + rows.length) % rows.length;
        rows[next].focus(); rows[next].scrollIntoView({ block: 'nearest' });
      }
      else if (e.key === 'x' || e.key === 'X') {
        // clear the highlighted item (or the first clearable one), then land on the next
        stop();
        const rows = nestRows();
        const item = (document.activeElement?.closest('.nest-item') ?? document.querySelector('.nest .nest-item')) as HTMLElement | null;
        const at = item ? rows.findIndex((r) => item.contains(r)) : -1;
        (item?.querySelector('.nest-x') as HTMLButtonElement | null)?.click();
        setTimeout(() => { const after = nestRows(); after[Math.min(Math.max(at, 0), after.length - 1)]?.focus(); }, 60);
      }
      else if (e.key === 'u' || e.key === 'U') { stop(); (document.querySelector('.nest-undo button') as HTMLButtonElement | null)?.click(); }
      else if (e.key === 'a' || e.key === 'A') { stop(); (document.querySelector('.nest-clear-all') as HTMLButtonElement | null)?.click(); }
      else if (e.key.length === 1 && e.key !== '?') stop(); // don't drive the page behind
    };
    window.addEventListener('keydown', onKey, true);
    return () => window.removeEventListener('keydown', onKey, true);
  }, [close]);

  const go = (href: string) => { close(); router.push(href); };
  const isOut = (k: Kind, id: string) => cleared.has(`${k}:${id}`);
  /** Clear items off the lookout (with an undo). */
  const clear = async (items: [Kind, string][], label: string) => {
    if (!me || !items.length) return;
    setCleared((c) => new Set([...c, ...items.map(([k, id]) => `${k}:${id}`)]));
    setUndo({ label, items });
    sound.tick();
    await sb().from('nest_cleared').upsert(items.map(([kind, ref_id]) => ({ user_id: me.id, kind, ref_id })), { onConflict: 'user_id,kind,ref_id' });
  };
  /** Check off one of your to-dos, right here. */
  const doneTodo = async (t: Todo) => {
    setMine((l) => l.filter((x) => x.id !== t.id));
    setUndo({ label: `Checked off “${t.text.slice(0, 40)}”`, items: [], todo: t.id });
    sound.done();
    const { error } = await sb().from('todos').update({ status: 'done' }).eq('id', t.id);
    if (error) await sb().from('todos').update({ done: true, done_at: new Date().toISOString(), done_by: me?.id }).eq('id', t.id);
  };
  const undoIt = async () => {
    if (!undo || !me) return;
    const u = undo; setUndo(null);
    if (u.todo) { await sb().from('todos').update({ done: false, done_at: null, done_by: null }).eq('id', u.todo); load(); return; }
    setCleared((c) => { const n = new Set(c); u.items.forEach(([k, id]) => n.delete(`${k}:${id}`)); return n; });
    for (const [kind, id] of u.items) await sb().from('nest_cleared').delete().eq('user_id', me.id).eq('kind', kind).eq('ref_id', id);
  };
  const deckByVessel = new Map<string, OnDeck[]>();
  for (const s of onDeck) {
    const k = s.build_id ?? `s:${s.id}`;
    deckByVessel.set(k, [...(deckByVessel.get(k) ?? []), s]);
  }
  const vNudges = nudges.filter((n) => !isOut('nudge', n.id)), vFlags = flags.filter((f) => !isOut('flag', f.id)), vSugs = sugs.filter((x) => !isOut('idea', x.id));
  const vPubs = pubs.filter((p) => !isOut('launch', p.id)).slice(0, 6);
  const vCredits = credits.filter((c) => !isOut('credit', c.published_id));
  const ROLE: Record<string, string> = { tester: 'tester', crew: 'crew', inspector: 'inspector' };
  const mineSorted = [...mine].sort((a, b) => (a.due ?? '9999').localeCompare(b.due ?? '9999'));
  const waiting = vSugs.length + mine.length + vFlags.length + vNudges.length + inspect.length + vCredits.length;
  const decline = async (rid: string) => { if (!me) return; setInspect((l) => l.filter((x) => x.request_id !== rid)); await sb().from('signoff_asks').delete().eq('request_id', rid).eq('user_id', me.id); };
  const clearAll = () => clear([...vNudges.map((n) => ['nudge', n.id] as [Kind, string]), ...vFlags.map((f) => ['flag', f.id] as [Kind, string]), ...vSugs.map((x) => ['idea', x.id] as [Kind, string])], `Cleared ${vNudges.length + vFlags.length + vSugs.length} items`);
  /** A row on the lookout with a clear (or check-off) button beside it. */
  const item = (key: string, row: React.ReactNode, onClear: () => void, label: string) => (
    <div key={key} className="nest-item">{row}<button className="nest-x" onClick={onClear} title={`${label} (X)`} aria-label={label}>✓</button></div>
  );

  return (
    <div className="nest-scrim" onMouseDown={(e) => { if (e.target === e.currentTarget) close(); }}>
      <section className="nest" role="dialog" aria-modal="true" aria-label="Crow’s Nest">
        <header className="nest-head">
          <div>
            <span className="kicker">The lookout</span>
            <h2>Crow’s Nest</h2>
          </div>
          <div className="stabs" role="tablist">
            <button role="tab" aria-selected={lens === 'horizon'} onClick={() => setLens('horizon')}>Horizon <kbd>H</kbd></button>
            <button role="tab" aria-selected={lens === 'chart'} onClick={() => setLens('chart')}>Captain’s chart <kbd>C</kbd></button>
          </div>
          <span className="lbl"><kbd>↑</kbd> <kbd>↓</kbd> move · <kbd>⏎</kbd> open · <kbd>X</kbd> clear</span>
          <button className="btn sm" onClick={close}>Close <kbd>Esc</kbd></button>
        </header>

        {undo && <div className="nest-undo" role="status">{undo.label} <button className="btn sm" onClick={undoIt}>Undo <kbd>U</kbd></button><button className="btn sm ghost" onClick={() => setUndo(null)} aria-label="Dismiss">✕</button></div>}
        {!loaded ? <p className="note">Climbing the mast…</p> : lens === 'horizon' ? (
          <div className="nest-grid">
            <div className="nest-col">
              <h3 className="nest-h">On deck now</h3>
              {deckByVessel.size === 0 && <p className="note">Calm seas. Nobody’s on deck.</p>}
              {[...deckByVessel.entries()].map(([k, list]) => {
                const v = k.startsWith('s:') ? null : voyages[k];
                const href = v ? `/v/${v.id}` : `/s/${list[0].id}`;
                return (
                  <button key={k} className="nest-row" onClick={() => go(href)}>
                    <span className="stack">{list.map((s) => <Avatar key={s.id} p={people(s.builder_id)} size={24} />)}</span>
                    <span className="nest-main"><b>{v?.title ?? list[0].title}</b><span className="lbl">{list.map((s) => people(s.builder_id).name.split(' ')[0]).join(' + ')} · {list.length > 1 ? `${list.length} on deck` : 'on deck'} · {ago(list[0].started_at)}</span>
                      {v?.mate_standing && <span className="nest-mate">⚓︎ {firstLine(v.mate_standing)}</span>}</span>
                    <span className="lbl">Watch →</span>
                  </button>
                );
              })}

              <h3 className="nest-h">Just launched</h3>
              {vPubs.length === 0 && <p className="note">You’re all caught up on launches.</p>}
              {vPubs.map((p) => item(p.id,
                <button className="nest-row" onClick={() => go(`/a/${p.id}`)}>
                  <Avatar p={people(p.builder_id)} size={22} />
                  <span className="nest-main"><b>{p.title}</b><span className="lbl">{people(p.builder_id).name} · {ago(p.created_at)}</span></span>
                </button>, () => clear([['launch', p.id]], `Cleared “${p.title}”`), 'Seen it: clear'))}
              {vPubs.length > 1 && <button className="btn sm ghost" onClick={() => clear(vPubs.map((p) => ['launch', p.id] as [Kind, string]), `Cleared ${vPubs.length} launches`)}>Clear all launches</button>}
            </div>

            <div className="nest-col">
              <h3 className="nest-h">Waiting for you {waiting > 0 && <span className="pill">{waiting}</span>}
                {vNudges.length + vFlags.length + vSugs.length > 1 && <button className="btn sm ghost nest-clear-all" onClick={clearAll}>Clear all <kbd>A</kbd></button>}</h3>
              {waiting === 0 && <p className="note nest-clear">⚓ All clear. Nothing needs you right now.</p>}
              {vCredits.length > 0 && <h4 className="nest-sub">🎬 You’re in the credits</h4>}
              {vCredits.map((c) => item(`credit-${c.published_id}`,
                <button className="nest-row credit" onClick={() => go(`/a/${c.published_id}#credits`)}>
                  <Avatar p={people(c.builder_id)} size={22} />
                  <span className="nest-main"><b>{c.title}</b><span className="lbl">{people(c.builder_id).name.split(' ')[0]} launched it {ago(c.created_at)}, with you as {c.roles.map((r) => ROLE[r] ?? r).join(' and ')}</span></span>
                  <span className="lbl">See credits →</span>
                </button>, () => clear([['credit', c.published_id]], `Cleared “${c.title}”`), 'Seen it: clear'))}
              {inspect.length > 0 && <h4 className="nest-sub">Asked to inspect</h4>}
              {inspect.map((x) => item(x.request_id,
                <button className="nest-row inspect" onClick={() => go(`/launch/${x.request_id}`)}>
                  <span aria-hidden="true">🔍</span>
                  <span className="nest-main"><b>{x.title}</b><span className="lbl">{people(x.asked_by).name} asks you to inspect and sign off · {ago(x.created_at)}</span></span>
                </button>, () => decline(x.request_id), 'Decline'))}
              {mineSorted.length > 0 && <h4 className="nest-sub">Your cards</h4>}
              {mineSorted.map((t) => item(t.id,
                <button className="nest-row" onClick={() => go(`/v/${t.build_id}`)}>
                  <span aria-hidden="true">{t.status === 'doing' ? '▶' : '☐'}</span>
                  <span className="nest-main"><b>{t.text}</b><span className="lbl">{t.status === 'doing' ? 'doing' : 'to do'} · {voyages[t.build_id]?.title ?? ''} {t.due && <DueChip due={t.due} />}</span></span>
                </button>, () => doneTodo(t), 'Done: check it off'))}
              {vNudges.length > 0 && <h4 className="nest-sub">Nudges</h4>}
              {vNudges.map((n) => item(n.id,
                <button className="nest-row nudged" onClick={() => go(`/v/${n.build_id}`)}>
                  <span aria-hidden="true">⚑</span>
                  <span className="nest-main"><b>{n.text}</b><span className="lbl">nudge from {people(n.from_user).name}{voyages[n.build_id]?.title ? ` · ${voyages[n.build_id].title}` : ''} · {ago(n.created_at)}</span></span>
                </button>, () => clear([['nudge', n.id]], 'Nudge cleared'), 'Got it: clear'))}
              {vFlags.length > 0 && <h4 className="nest-sub">Flags</h4>}
              {vFlags.map((f) => item(f.id,
                <button className="nest-row flagged" onClick={() => go(`/v/${f.build_id}`)}>
                  <span aria-hidden="true">⚑</span>
                  <span className="nest-main"><b>{f.note || 'Look here'}</b><span className="lbl">flagged by {people(f.created_by).name} · {voyages[f.build_id]?.title ?? ''} · {ago(f.created_at)}</span></span>
                </button>, () => clear([['flag', f.id]], 'Flag cleared'), 'Seen it: clear'))}
              {vSugs.length > 0 && <h4 className="nest-sub">Ideas</h4>}
              {vSugs.map((x) => item(x.id,
                <button className="nest-row" onClick={() => go(`/v/${x.build_id}`)}>
                  <span aria-hidden="true">{x.pinned ? '📌' : '💡'}</span>
                  <span className="nest-main"><b>{x.body}</b><span className="lbl">idea from {people(x.user_id).name} · {x.build_id ? voyages[x.build_id]?.title ?? '' : ''}</span></span>
                </button>, () => clear([['idea', x.id]], 'Idea cleared'), 'Seen it: clear'))}
            </div>
          </div>
        ) : (
          <div className="nest-chart">
            {captained.length === 0 && <p className="note">You aren’t Captain of a Voyage yet. Start a New Voyage from Build (3) and its chart shows up here.</p>}
            {captained.map((v) => {
              const c = chart[v.id];
              const deck = onDeck.filter((s) => s.build_id === v.id);
              const open = c?.todos.filter((t) => !t.done) ?? [];
              return (
                <article key={v.id} className="chart-card">
                  <header className="chart-top">
                    <button className="linkish" onClick={() => go(`/v/${v.id}`)}><h3>{v.title}</h3></button>
                    <span className="lbl">{COURSES.find((c) => c.id === v.course)?.icon} {COURSES.find((c) => c.id === v.course)?.label ?? 'On course'}{v.eta ? ` · ${etaLabel(v.eta)?.text}` : ''} · {deck.length ? <><span className="live" /> {deck.length} on deck</> : `last out ${ago(v.updated_at)}`} · {open.length} to do · {c?.flags.length ?? 0} flagged · {c?.sugs ?? 0} ideas waiting</span>
                  </header>
                  {v.mission && <p className="chart-mission"><span className="lbl">⚑ Mission</span> {v.mission}</p>}
                  <div className="chart-crew">
                    {(c?.crew ?? []).map((m) => {
                      const has = open.filter((t) => t.assignee === m.user_id).length;
                      const on = deck.some((s) => s.builder_id === m.user_id);
                      return (
                        <span key={m.user_id} className={`chart-mate ${on ? 'on' : ''}`} title={on ? 'on deck' : 'ashore'}>
                          <Avatar p={people(m.user_id)} size={24} />
                          <span>{people(m.user_id).name.split(' ')[0]}{m.role === 'owner' ? ' ⚓' : m.spotter ? ' 🔭' : ''}</span>
                          <span className="lbl">{has ? `${has} to do` : 'free'}</span>
                        </span>
                      );
                    })}
                  </div>
                  {c && <Todos buildId={v.id} todos={c.todos} crew={c.crew} canEdit compact />}
                  {v.mate_standing ? (
                    <div className="chart-note rich"><span className="lbl">First Mate{v.mate_at ? ` · ${ago(v.mate_at)}` : ''}</span><RichText text={v.mate_standing} /></div>
                  ) : v.note ? <p className="chart-note"><span className="lbl">Where it stands:</span> {v.note.slice(0, 240)}{v.note.length > 240 ? '…' : ''}</p> : null}
                </article>
              );
            })}
          </div>
        )}
      </section>
    </div>
  );
}
