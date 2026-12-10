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
import Todos from './Todos';
import RichText from './RichText';

/** The First Mate's first bullet, without the markdown. */
const firstLine = (s: string) => s.split('\n').map((l) => l.replace(/^[-*•\s]+/, '').trim()).find(Boolean)?.slice(0, 140) ?? '';
import { ago, Avatar, useMe, usePeople } from './ui';

type Voyage = { id: string; title: string; visibility: string; updated_at: string; note: string | null; created_by: string; mate_standing?: string | null; mate_at?: string | null };
type OnDeck = { id: string; title: string; builder_id: string; build_id: string | null; started_at: string };
type Sug = { id: string; body: string; user_id: string; build_id: string | null; session_id: string | null; pinned: boolean; created_at: string };
type Pub = { id: string; title: string; builder_id: string; created_at: string };

/** Nudges for me pop up as a flag in the corner, with a soft sound. */
export function NudgeInbox() {
  const me = useMe();
  const people = usePeople([]);
  const [shown, setShown] = useState<(Nudge & { from: string; voyage: string })[]>([]);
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
  void people;
  if (!shown.length) return null;
  return (
    <div className="nudges" role="status" aria-live="polite">
      {shown.map((n) => (
        <Link key={n.id} href={`/v/${n.build_id}`} className="nudge" onClick={() => setShown((l) => l.filter((x) => x.id !== n.id))}>
          <span className="lbl">⚑ {n.from} · {n.voyage}</span>
          <span className="nudge-text">{n.text}</span>
        </Link>
      ))}
    </div>
  );
}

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
  const [captained, setCaptained] = useState<Voyage[]>([]);
  const [chart, setChart] = useState<Record<string, { crew: Crew[]; todos: Todo[]; flags: Flag[]; sugs: number }>>({});
  const [loaded, setLoaded] = useState(false);
  const people = usePeople([
    ...onDeck.map((s) => s.builder_id), ...sugs.map((x) => x.user_id), ...nudges.map((n) => n.from_user), ...pubs.map((p) => p.builder_id),
    ...flags.map((f) => f.created_by), ...Object.values(chart).flatMap((c) => c.crew.map((m) => m.user_id)),
  ]);

  const load = useCallback(async () => {
    if (!me) return;
    const db = sb();
    const [live, crewRows, todosMine, nd, pb] = await Promise.all([
      db.from('sessions').select('id, title, builder_id, build_id, started_at').eq('live', true).order('started_at', { ascending: false }).limit(40),
      db.from('build_members').select('build_id, role, builds(id, title, visibility, updated_at, note, created_by, status, mate_standing, mate_at)').eq('user_id', me.id),
      db.from('todos').select('*').eq('assignee', me.id).eq('done', false).order('created_at').limit(20),
      db.from('nudges').select('*').or(`to_user.eq.${me.id},to_user.is.null`).neq('from_user', me.id).gte('created_at', new Date(Date.now() - 86_400_000).toISOString()).order('created_at', { ascending: false }).limit(10),
      db.from('published').select('id, title, builder_id, created_at').order('created_at', { ascending: false }).limit(5),
    ]);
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
      else if (e.key.length === 1 && e.key !== '?') stop(); // don't drive the page behind
    };
    window.addEventListener('keydown', onKey, true);
    return () => window.removeEventListener('keydown', onKey, true);
  }, [close]);

  const go = (href: string) => { close(); router.push(href); };
  const deckByVessel = new Map<string, OnDeck[]>();
  for (const s of onDeck) {
    const k = s.build_id ?? `s:${s.id}`;
    deckByVessel.set(k, [...(deckByVessel.get(k) ?? []), s]);
  }
  const waiting = sugs.length + mine.length + flags.length + nudges.length;

  return (
    <div className="nest-scrim" onMouseDown={(e) => { if (e.target === e.currentTarget) close(); }}>
      <section className="nest" role="dialog" aria-modal="true" aria-label="Crow’s Nest" onKeyDown={(e) => {
        // ↑ ↓ move through everything on the lookout; Enter opens it.
        if (e.key !== 'ArrowDown' && e.key !== 'ArrowUp') return;
        const rows = [...e.currentTarget.querySelectorAll<HTMLElement>('.nest-row, .nest .linkish')];
        if (!rows.length) return;
        e.preventDefault();
        const i = rows.indexOf(document.activeElement as HTMLElement);
        rows[(i + (e.key === 'ArrowDown' ? 1 : -1) + rows.length + (i < 0 && e.key === 'ArrowUp' ? 1 : 0)) % rows.length].focus();
      }}>
        <header className="nest-head">
          <div>
            <span className="kicker">The lookout</span>
            <h2>Crow’s Nest</h2>
          </div>
          <div className="stabs" role="tablist">
            <button role="tab" aria-selected={lens === 'horizon'} onClick={() => setLens('horizon')}>Horizon <kbd>H</kbd></button>
            <button role="tab" aria-selected={lens === 'chart'} onClick={() => setLens('chart')}>Captain’s chart <kbd>C</kbd></button>
          </div>
          <span className="lbl"><kbd>↑</kbd> <kbd>↓</kbd> to move · <kbd>⏎</kbd> to open</span>
          <button className="btn sm" onClick={close}>Close <kbd>Esc</kbd></button>
        </header>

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
              {pubs.length === 0 && <p className="note">Nothing yet.</p>}
              {pubs.map((p) => (
                <button key={p.id} className="nest-row" onClick={() => go(`/a/${p.id}`)}>
                  <Avatar p={people(p.builder_id)} size={22} />
                  <span className="nest-main"><b>{p.title}</b><span className="lbl">{people(p.builder_id).name} · {ago(p.created_at)}</span></span>
                </button>
              ))}
            </div>

            <div className="nest-col">
              <h3 className="nest-h">Waiting for you {waiting > 0 && <span className="pill">{waiting}</span>}</h3>
              {waiting === 0 && <p className="note">All clear. Nothing needs you right now.</p>}
              {nudges.map((n) => (
                <button key={n.id} className="nest-row nudged" onClick={() => go(`/v/${n.build_id}`)}>
                  <span aria-hidden="true">⚑</span>
                  <span className="nest-main"><b>{n.text}</b><span className="lbl">nudge from {people(n.from_user).name} · {voyages[n.build_id]?.title ?? ''} · {ago(n.created_at)}</span></span>
                </button>
              ))}
              {mine.map((t) => (
                <button key={t.id} className="nest-row" onClick={() => go(`/v/${t.build_id}`)}>
                  <span aria-hidden="true">☐</span>
                  <span className="nest-main"><b>{t.text}</b><span className="lbl">your to-do · {voyages[t.build_id]?.title ?? ''}</span></span>
                </button>
              ))}
              {flags.map((f) => (
                <button key={f.id} className="nest-row flagged" onClick={() => go(`/v/${f.build_id}`)}>
                  <span aria-hidden="true">⚑</span>
                  <span className="nest-main"><b>{f.note || 'Look here'}</b><span className="lbl">flagged by {people(f.created_by).name} · {voyages[f.build_id]?.title ?? ''} · {ago(f.created_at)}</span></span>
                </button>
              ))}
              {sugs.map((x) => (
                <button key={x.id} className="nest-row" onClick={() => go(`/v/${x.build_id}`)}>
                  <span aria-hidden="true">{x.pinned ? '📌' : '💡'}</span>
                  <span className="nest-main"><b>{x.body}</b><span className="lbl">idea from {people(x.user_id).name} · {x.build_id ? voyages[x.build_id]?.title ?? '' : ''}</span></span>
                </button>
              ))}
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
                    <span className="lbl">{deck.length ? <><span className="live" /> {deck.length} on deck</> : `last out ${ago(v.updated_at)}`} · {open.length} to do · {c?.flags.length ?? 0} flagged · {c?.sugs ?? 0} ideas waiting</span>
                  </header>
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
