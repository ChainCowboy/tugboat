'use client';
/**
 * The Voyage Map: a sea chart of how a Voyage was built. Every waypoint is a real prompt, the route takes the colour
 * of whoever was at the helm, rough water marks where a Spotter flagged something, Vessels sit where they were built,
 * forks branch off as dotted routes, and the X is the latest launch. Below: the crew, the log and the Vessels.
 * Drafted automatically; the Captain can leave prompts off and presses Publish before anyone outside sees it.
 */
import Link from 'next/link';
import { useEffect, useMemo, useState } from 'react';
import { sb, configured } from '@/lib/supabase';
import { Avatar, ago, pph, Rate, useKeys, useMe, useUI, NotConfigured } from '@/components/ui';
import { shipFor } from '@/components/ships';

type P = { id?: string; name: string; handle: string | null; avatar: string | null };
export type MapDoc = {
  build: { id: string; title: string; description: string | null; visibility: 'public' | 'private'; status: string; created_at: string;
    captain: P & { id: string }; harbor: { name: string; slug: string } | null; forked_from: { id: string; title: string } | null };
  map: { status: 'draft' | 'published'; published_at: string | null; through: string | null; summary: string | null; hidden: string[] };
  can_edit: boolean; team: boolean;
  voyages: { id: string; started_at: string; ended_at: string | null; by: P & { id: string } }[];
  prompts: { id: string; n: number; voyage: string; by: string; at: string; done_at: string | null; hidden: boolean; text: string | null; reply: string | null }[];
  artifacts: { id: string; path: string; language: string | null; bytes: number; link: string | null; lines: number; voyage: string; prompt_n: number | null; at: string }[];
  launched: { id: string; title: string; kind: string; link: string | null; path: string | null; at: string; stars: number }[];
  assists: { body: string; at: string; by: P }[];
  suggestions: number;
  flags: { prompt: string | null; at: string }[];
  passengers: P[];
  forks: { id: string; title: string; at: string; by: P | null }[];
};

const HELM = ['var(--t0)', 'var(--t3)', 'var(--t1)', 'var(--t2)', 'var(--sea-deep)', 'var(--brass)'];
const W = 1040, PER = 7, ROW = 150, X0 = 200, X1 = 960;
const hash = (s: string) => { let h = 2166136261; for (let i = 0; i < s.length; i++) h = Math.imul(h ^ s.charCodeAt(i), 16777619); return ((h >>> 0) % 1000) / 1000; };
const hours = (ms: number) => (ms < 3600e3 ? `${Math.max(1, Math.round(ms / 60e3))} min` : `${(ms / 3600e3).toFixed(ms < 36e6 ? 1 : 0)} hr`);
const fileName = (p: string) => p.split('/').pop() || p;

// A smooth line through the points (Catmull-Rom as cubic Béziers).
function curve(pts: [number, number][]) {
  if (pts.length < 2) return '';
  let d = `M${pts[0][0]} ${pts[0][1]}`;
  for (let i = 0; i < pts.length - 1; i++) {
    const p0 = pts[i - 1] || pts[i], p1 = pts[i], p2 = pts[i + 1], p3 = pts[i + 2] || p2;
    d += ` C${p1[0] + (p2[0] - p0[0]) / 6} ${p1[1] + (p2[1] - p0[1]) / 6} ${p2[0] - (p3[0] - p1[0]) / 6} ${p2[1] - (p3[1] - p1[1]) / 6} ${p2[0]} ${p2[1]}`;
  }
  return d;
}

export default function VoyageMap({ id }: { id: string }) {
  const [doc, setDoc] = useState<MapDoc | null | undefined>(undefined);
  const [hidden, setHidden] = useState<Set<string>>(new Set());
  const [summary, setSummary] = useState('');
  const [sel, setSel] = useState<string | null>(null);
  const [busy, setBusy] = useState(false);
  const me = useMe();
  const { toast } = useUI();

  const load = async () => {
    const { data, error } = await sb().rpc('voyage_map', { p_build: id });
    if (error) { setDoc(null); return; }
    const d = data as MapDoc | null;
    setDoc(d);
    if (d) { setHidden(new Set(d.map.hidden)); setSummary(d.map.summary ?? ''); }
  };
  useEffect(() => { if (configured) load(); }, [id, me?.id]); // eslint-disable-line react-hooks/exhaustive-deps

  const chart = useMemo(() => (doc ? layout(doc) : null), [doc]);
  // ← → walk the waypoints; Esc puts the chart down.
  const step = (d: number) => {
    const ps = doc?.prompts ?? [];
    if (!ps.length) return;
    const i = ps.findIndex((p) => p.id === sel);
    setSel(ps[Math.max(0, Math.min(ps.length - 1, i < 0 ? (d > 0 ? 0 : ps.length - 1) : i + d))].id);
  };
  useKeys({ ArrowRight: () => step(1), ArrowLeft: () => step(-1), Escape: () => setSel(null) }, [doc, sel]);
  if (!configured) return <NotConfigured />;
  if (doc === undefined) return <main className="page"><p className="note">Unrolling the chart…</p></main>;
  if (!doc) return (
    <main className="page vmap-none">
      <span className="flourish">Voyage Map</span>
      <h1 style={{ margin: 0 }}>This map isn’t public</h1>
      <p className="note">Either it hasn’t been published yet, or the Voyage belongs to a private Harbor. {me ? 'Ask the Captain to publish it.' : <>If you’re on the crew, <Link href={`/login?next=${encodeURIComponent(`/map/${id}`)}`}>sign in</Link> to see it.</>}</p>
    </main>
  );

  const { build, map } = doc;
  const editing = doc.can_edit;
  const live = (pid: string) => editing ? hidden.has(pid) : doc.prompts.find((p) => p.id === pid)?.hidden;
  const url = typeof window !== 'undefined' ? `${window.location.origin}/map/${build.id}` : `/map/${build.id}`;
  const copy = async () => { try { await navigator.clipboard.writeText(url); toast('Map link copied'); } catch { toast(url); } };
  const publish = async () => {
    setBusy(true);
    const { error } = await sb().rpc('publish_voyage_map', { p_build: build.id, p_hidden: [...hidden], p_summary: summary });
    setBusy(false);
    if (error) return toast(error.message);
    toast(build.visibility === 'public' ? 'Published. Anyone with the link can see it.' : 'Published to your team.');
    load();
  };
  const unpublish = async () => {
    setBusy(true);
    const { error } = await sb().rpc('unpublish_voyage_map', { p_build: build.id });
    setBusy(false);
    if (error) return toast(error.message);
    toast('Taken down. Only your team can see it now.');
    load();
  };
  const flip = (pid: string) => setHidden((h) => { const n = new Set(h); if (n.has(pid)) n.delete(pid); else n.add(pid); return n; });

  // ---- the log
  const prompts = doc.prompts;
  const first = prompts[0]?.at ?? build.created_at, last = prompts[prompts.length - 1]?.done_at ?? prompts[prompts.length - 1]?.at ?? first;
  const lines = doc.artifacts.reduce((a, x) => a + (x.lines || 0), 0);
  const stars = doc.launched.reduce((a, x) => a + x.stars, 0);
  const helmTime = new Map<string, { p: P; ms: number; prompts: number }>();
  for (const v of doc.voyages) {
    const ps = prompts.filter((p) => p.voyage === v.id);
    const end = v.ended_at ?? ps[ps.length - 1]?.done_at ?? ps[ps.length - 1]?.at ?? v.started_at;
    const e = helmTime.get(v.by.id) ?? { p: v.by, ms: 0, prompts: 0 };
    e.ms += Math.max(0, new Date(end).getTime() - new Date(v.started_at).getTime()); e.prompts += ps.length;
    helmTime.set(v.by.id, e);
  }
  const helmsmen = [...helmTime.entries()];
  const colorOf = (uid: string) => HELM[Math.max(0, helmsmen.findIndex(([k]) => k === uid)) % HELM.length];
  const selP = prompts.find((p) => p.id === sel) ?? null;
  const flagged = new Set(doc.flags.map((f) => f.prompt).filter(Boolean) as string[]);

  return (
    <main className="page vmap">
      <div className="band-row">
        <div>
          <span className="flourish">Voyage Map</span>
          <h1 className="vmap-title">{build.title}</h1>
          <p className="vmap-sub">
            Captained by <b>{build.captain.name}</b>{build.harbor && <> · out of <Link href={`/harbors/${build.harbor.slug}`}>{build.harbor.name}</Link></>}
            {' '}· {new Date(first).toLocaleDateString(undefined, { month: 'short', day: 'numeric', year: 'numeric' })}
            {build.forked_from && <> · ⑂ forked from <Link href={`/map/${build.forked_from.id}`}>{build.forked_from.title}</Link></>}
          </p>
          {(editing ? summary : map.summary) && !editing && <p className="vmap-summary">{map.summary}</p>}
        </div>
        <div className="vmap-actions">
          <span className={`pill ${map.status === 'published' ? 'ok' : ''}`}>
            {map.status === 'published' ? (build.visibility === 'public' ? 'Published' : 'Published to your team') : 'Draft · only your team can see it'}
          </span>
          {map.status === 'published' && <button className="btn" onClick={copy} data-key="c">Copy link <kbd>C</kbd></button>}
          {doc.team ? <Link className="btn" href={`/v/${build.id}`} data-key="o">Open the Voyage <kbd>O</kbd></Link>
            : me ? <Link className="btn pri" href={`/v/${build.id}?fork=1`} data-key="x">⑂ Fork this Voyage <kbd>X</kbd></Link>
              : <Link className="btn pri" href={`/login?next=${encodeURIComponent(`/v/${build.id}?fork=1`)}`} data-key="b">Build like this on Tugboat <kbd>B</kbd></Link>}
        </div>
      </div>

      {editing && (
        <section className="vmap-captain">
          <div>
            <b>{map.status === 'published' ? 'Your map is out.' : 'Your map is drafted.'}</b>{' '}
            <span className="note">
              {map.status === 'published'
                ? `It shows the Voyage up to ${new Date(map.through!).toLocaleString()}. Update it to bring it up to now.`
                : 'Nothing leaves your team until you publish. Click a waypoint to read it; leave off any prompt you’d rather not share.'}
              {' '}{hidden.size > 0 && `${hidden.size} prompt${hidden.size === 1 ? '' : 's'} left off.`}
            </span>
          </div>
          <textarea rows={2} maxLength={500} value={summary} onChange={(e) => setSummary(e.target.value)} placeholder="One or two lines on what this Voyage set out to do, and where it landed (optional)" />
          <div className="vmap-row">
            <button className="btn pri" disabled={busy} onClick={publish} data-key="p">{map.status === 'published' ? 'Update the map' : build.visibility === 'public' ? 'Publish the map' : 'Publish to your team'} <kbd>P</kbd></button>
            {map.status === 'published' && <button className="btn" disabled={busy} onClick={unpublish} data-key="t">Take it down <kbd>T</kbd></button>}
            <span className="lbl">{build.visibility === 'public' ? 'Public Voyage: a published map is open to anyone with the link.' : 'Private Voyage: the map stays inside your Harbor.'}</span>
          </div>
        </section>
      )}

      <div className="vmap-sea">
        <svg viewBox={`0 0 ${W} ${chart!.h}`} className="vmap-svg" role="img" aria-label={`Chart of ${prompts.length} prompts across ${doc.voyages.length} legs`}>
          <defs>
            <pattern id="vm-grid" width="52" height="52" patternUnits="userSpaceOnUse"><path d="M52 0H0V52" fill="none" stroke="rgba(27,103,154,.10)" strokeWidth="1" /></pattern>
          </defs>
          <rect width={W} height={chart!.h} fill="url(#vm-grid)" />
          {chart!.isles.map((s, i) => <image key={i} href="/art/island.svg" x={s[0]} y={s[1]} width={s[2]} height={s[2] * 0.5} opacity=".55" style={{ imageRendering: 'pixelated' }} />)}
          {/* compass rose */}
          <g transform={`translate(${W - 62} ${chart!.h - 62})`} opacity=".5">
            <circle r="30" fill="none" stroke="var(--sea)" strokeWidth="1.5" /><path d="M0 -40 L7 0 L0 40 L-7 0Z" fill="var(--sea)" /><path d="M-40 0 L0 -6 L40 0 L0 6Z" fill="var(--sea-light)" />
            <text y="-46" textAnchor="middle" className="vmap-n">N</text>
          </g>
          {/* the home port: the Harbor this Voyage sailed from, a little town down the left edge */}
          <HomePort h={chart!.h} y={chart!.port[1]} />
          <text x="66" y={chart!.port[1] + 52} textAnchor="middle" className="vmap-lbl strong-ink">{build.harbor?.name ?? 'Home port'}</text>
          {/* things in the water */}
          {chart!.critters.map((c, i) => <Critter key={i} kind={c.kind} x={c.x} y={c.y} />)}
          {/* the route, a segment per waypoint, in the helmsman's colour */}
          {chart!.segs.map((s, i) => <path key={i} d={s.d} fill="none" stroke={colorOf(s.by)} strokeWidth="5" strokeLinecap="round" strokeDasharray="0.1 11" opacity=".95" />)}
          {/* forks: dotted side routes */}
          {chart!.forks.map((f) => (
            <g key={f.id}>
              <path d={f.d} fill="none" stroke="var(--mute)" strokeWidth="2.5" strokeDasharray="2 7" strokeLinecap="round" />
              <image href="/art/sailboat.svg" x={f.end[0] - 16} y={f.end[1] - 26} width="32" height="32" style={{ imageRendering: 'pixelated' }} />
              <Link href={`/map/${f.id}`}><text x={f.end[0]} y={f.end[1] + 18} textAnchor="middle" className="vmap-lbl link">⑂ {f.title.length > 22 ? f.title.slice(0, 21) + '…' : f.title}</text></Link>
            </g>
          ))}
          {/* helm changes */}
          {chart!.handoffs.map((h, i) => (
            <g key={i} transform={`translate(${h.x} ${h.y})`}>
              <path d="M0 0 V-34" stroke="var(--ink)" strokeWidth="1.5" /><path d="M0 -34 h18 l-5 6 l5 6 h-18z" fill={colorOf(h.by)} />
              <text x={h.x > W - 190 ? -6 : 22} y="-23" textAnchor={h.x > W - 190 ? 'end' : 'start'} className="vmap-lbl">{h.name} takes the helm</text>
            </g>
          ))}
          {/* rough water where a Spotter flagged something */}
          {chart!.pts.filter((p) => flagged.has(p.id)).map((p) => (
            <path key={'f' + p.id} d={`M${p.x - 26} ${p.y + 22} q6.5 -8 13 0 t13 0 t13 0 t13 0`} fill="none" stroke="var(--buoy)" strokeWidth="2.5" />
          ))}
          {/* Vessels, where they were built */}
          {chart!.ships.map((s) => (
            <g key={s.id}>
              <image href={`/art/${shipFor(s.lines || null).file}.svg`} x={s.x - s.size / 2} y={s.y - s.size} width={s.size} height={s.size} style={{ imageRendering: 'pixelated' }} />
            </g>
          ))}
          {/* the waypoints */}
          {chart!.pts.map((p, i) => {
            const off = live(p.id);
            return (
              <g key={p.id} className={`vmap-wp ${sel === p.id ? 'on' : ''}`} transform={`translate(${p.x} ${p.y})`} onClick={() => setSel(p.id)} role="button" tabIndex={0}
                onKeyDown={(e) => { if (e.key === 'Enter') setSel(p.id); }} aria-label={`Prompt ${i + 1}${off ? ' (left off the map)' : ''}`}>
                <circle r="13" fill={off ? 'var(--s2)' : 'var(--s1)'} stroke={off ? 'var(--line-2)' : colorOf(p.by)} strokeWidth="3" strokeDasharray={off ? '3 3' : undefined} />
                <text y="4.5" textAnchor="middle" className="vmap-num">{i + 1}</text>
              </g>
            );
          })}
          {/* the X: where it's got to */}
          {chart!.x && (
            <g transform={`translate(${chart!.x[0]} ${chart!.x[1]})`}>
              <path d="M-12 -12 L12 12 M12 -12 L-12 12" stroke="var(--buoy)" strokeWidth="6" strokeLinecap="round" />
              <text y="30" textAnchor="middle" className="vmap-lbl strong">{doc.launched.length ? `Launched ${doc.launched[doc.launched.length - 1].title}` : build.status === 'done' ? 'Landfall' : 'Still at sea'}</text>
            </g>
          )}
        </svg>
        <div className="vmap-key">
          {helmsmen.map(([uid, h]) => <span key={uid}><i style={{ background: colorOf(uid) }} />{h.p.name}</span>)}
          {flagged.size > 0 && <span><i className="rough" />Rough water: a Spotter flagged it</span>}
          {doc.forks.length > 0 && <span><i className="dots" />Fork</span>}
        </div>
      </div>

      {selP ? (
        <section className="vmap-wpcard">
          <div className="vmap-row">
            <b>Waypoint {prompts.indexOf(selP) + 1}</b>
            <span className="lbl">{helmTime.get(selP.by)?.p.name ?? 'Someone'} at the helm · {new Date(selP.at).toLocaleString()}</span>
            {flagged.has(selP.id) && <span className="pill">⚑ flagged</span>}
            <span style={{ flex: 1 }} />
            {editing && selP.text !== null && (
              <button className={`btn sm ${hidden.has(selP.id) ? 'on' : ''}`} onClick={() => flip(selP.id)} data-key="h">{hidden.has(selP.id) ? 'Put it back on the map' : 'Leave off the map'} <kbd>H</kbd></button>
            )}
            <button className="btn sm" onClick={() => setSel(null)}>Close <kbd>Esc</kbd></button>
          </div>
          {selP.text === null ? <p className="note">The Captain left this prompt off the map.</p> : (
            <>
              <p className="vmap-prompt">{selP.text}</p>
              {selP.reply && <p className="vmap-reply"><span className="lbl">Claude: </span>{selP.reply}{selP.reply.length >= 600 ? '…' : ''}</p>}
              {editing && hidden.has(selP.id) && <p className="note">Left off: visitors will see a blank waypoint here once you {map.status === 'published' ? 'update' : 'publish'}.</p>}
            </>
          )}
        </section>
      ) : <p className="note" style={{ margin: '-12px 0 0' }}>Click any waypoint, or press <kbd>→</kbd>, to read the prompt that steered the Voyage there.</p>}

      <div className="vmap-cols">
        <section>
          <h2 className="band-h">The log</h2>
          <dl className="vmap-log">
            <div className="wide"><dt>Rate of travel</dt><dd><Rate value={pph(prompts.length, [...helmTime.values()].reduce((x, h) => x + h.ms, 0))} label="prompts per hour at the helm" /></dd></div>
            <div><dt>Time at sea</dt><dd>{hours(new Date(last).getTime() - new Date(first).getTime())}</dd></div>
            <div><dt>Legs</dt><dd>{doc.voyages.length}</dd></div>
            <div><dt>Prompts</dt><dd>{prompts.length}</dd></div>
            <div><dt>Lines written</dt><dd>{lines.toLocaleString()}</dd></div>
            <div><dt>Vessels launched</dt><dd>{doc.launched.length}</dd></div>
            <div><dt>Suggestions used</dt><dd>{doc.assists.length}<small> of {doc.suggestions}</small></dd></div>
            <div><dt>Forks</dt><dd>{doc.forks.length}</dd></div>
            <div><dt>Stars</dt><dd>★ {stars}</dd></div>
          </dl>
        </section>
        <section>
          <h2 className="band-h">The crew</h2>
          <ul className="vmap-crew">
            <li><Avatar p={build.captain} size={34} /><span><b>{build.captain.name}</b><span className="lbl">Captain</span></span></li>
            {helmsmen.filter(([uid]) => uid !== build.captain.id).map(([uid, h]) => (
              <li key={uid}><Avatar p={h.p} size={34} /><span><b>{h.p.name}</b><span className="lbl">at the helm {hours(h.ms)} · {h.prompts} prompts · {Math.round(pph(h.prompts, h.ms))} PPH</span></span></li>
            ))}
            {helmTime.get(build.captain.id) && <li className="lbl">The Captain held the helm {hours(helmTime.get(build.captain.id)!.ms)} · {helmTime.get(build.captain.id)!.prompts} prompts · {Math.round(pph(helmTime.get(build.captain.id)!.prompts, helmTime.get(build.captain.id)!.ms))} PPH</li>}
            {doc.passengers.length > 0 && (
              <li className="vmap-pass"><span className="lbl">Passengers</span>{doc.passengers.map((p, i) => <span key={i} title={p.name}><Avatar p={p} size={26} /></span>)}</li>
            )}
          </ul>
          {doc.assists.length > 0 && (
            <>
              <h3 className="vmap-h3">Assists: suggestions that steered</h3>
              <ul className="vmap-assists">
                {doc.assists.map((a, i) => <li key={i}><Avatar p={a.by} size={22} /><span>“{a.body}” <span className="lbl">· {a.by.name}</span></span></li>)}
              </ul>
            </>
          )}
        </section>
      </div>

      <section className="band" style={{ padding: 0 }}>
        <h2 className="band-h">Vessels built on this Voyage</h2>
        {doc.launched.length === 0 && doc.artifacts.length === 0 && <p className="note">No Vessels yet.</p>}
        <div className="vmap-fleet">
          {doc.launched.map((l) => (
            <a key={l.id} className="vmap-vessel launched" href={l.link ?? `/a/${l.id}`} target={l.link ? '_blank' : undefined} rel="noreferrer">
              <img src={`/art/${shipFor(doc.artifacts.find((a) => a.path === l.path)?.lines ?? null).file}.svg`} alt="" />
              <span><b>{l.title}</b><span className="lbl">Launched {ago(l.at)} · ★ {l.stars}</span></span>
            </a>
          ))}
          {doc.artifacts.filter((a) => !doc.launched.some((l) => l.path === a.path || (a.link && l.link === a.link))).map((a) => {
            const ship = shipFor(a.link ? null : a.lines);
            return (
              <a key={a.id} className="vmap-vessel" href={a.link ?? (doc.team ? `/v/${build.id}` : '#')} target={a.link ? '_blank' : undefined} rel="noreferrer"
                onClick={(e) => { if (!a.link && !doc.team) e.preventDefault(); }}>
                <img src={`/art/${ship.file}.svg`} alt="" />
                <span><b>{a.link ? a.path : fileName(a.path)}</b><span className="lbl">{a.link ? 'Claude artifact' : `${ship.name} · ${a.lines.toLocaleString()} lines`}</span></span>
              </a>
            );
          })}
        </div>
      </section>

      {!doc.team && (
        <section className="vmap-cta">
          <div>
            <b>Small crews, ambitious journeys.</b>
            <p className="note" style={{ margin: '4px 0 0' }}>Tugboat lets your team watch each other build with Claude, live, suggest the next prompt, and take the helm.</p>
          </div>
          {me ? <Link className="btn pri" href={`/v/${build.id}?fork=1`}>⑂ Fork this Voyage <kbd>X</kbd></Link> : <Link className="btn pri" href={`/login?next=${encodeURIComponent(`/map/${build.id}`)}`} data-key="a">Come aboard <kbd>A</kbd></Link>}
        </section>
      )}
    </main>
  );
}

// Where everything sits on the chart. A serpentine route, row by row; each waypoint drifts off the line a little,
// more where a Spotter flagged trouble, so an easy Voyage runs straight and a hard one zigzags.
function layout(doc: MapDoc) {
  const ps = doc.prompts, n = Math.max(1, ps.length);
  const flagged = new Set(doc.flags.map((f) => f.prompt));
  const bid = doc.build.id;
  const rows = Math.ceil(n / PER), h = 150 + rows * ROW;
  const pts = ps.map((p, i) => {
    const row = Math.floor(i / PER), col = i % PER, cols = Math.min(PER, n - row * PER);
    const span = cols <= 1 ? 0 : (X1 - X0) * ((cols - 1) / (PER - 1));
    let x = X0 + 60 + (cols <= 1 ? 0 : (col / (cols - 1)) * span);
    if (row % 2) x = X1 + X0 - x + 60;
    const amp = flagged.has(p.id) ? 34 : 12;
    return { id: p.id, by: p.by, voyage: p.voyage, n: p.n, at: p.at, x: Math.round(x + (hash(p.id) - 0.5) * 30), y: Math.round(110 + row * ROW + (hash(p.id + 'y') - 0.5) * amp * 2) };
  });
  const port: [number, number] = [150, 110];
  const all: [number, number][] = [port, ...pts.map((p) => [p.x, p.y] as [number, number])];
  // one segment per waypoint, cut from the one smooth curve, so each can take its helmsman's colour
  const full = curve(all).split(' C').slice(1);
  const segs = pts.map((p, i) => ({ by: p.by, d: full[i] ? `M${all[i][0]} ${all[i][1]} C${full[i]}` : '' }));
  const handoffs: { x: number; y: number; by: string; name: string }[] = [];
  pts.forEach((p, i) => {
    if (i > 0 && pts[i - 1].by !== p.by) {
      const v = doc.voyages.find((x) => x.id === p.voyage);
      handoffs.push({ x: (pts[i - 1].x + p.x) / 2, y: (pts[i - 1].y + p.y) / 2 - 6, by: p.by, name: v?.by.name ?? 'Someone' });
    }
  });
  const ships = doc.artifacts.map((a, k) => {
    let i = ps.findIndex((p) => p.voyage === a.voyage && p.n === a.prompt_n);
    if (i < 0) i = Math.max(0, ps.findIndex((p) => p.at > a.at) - 1);
    const p = pts[i] ?? pts[pts.length - 1];
    if (!p) return null;
    const lines = a.link ? 0 : a.lines, size = [44, 54, 64, 76, 90, 104][Math.max(0, ['dinghy', 'sailboat', 'tug', 'ferry', 'cargo', 'liner'].indexOf(shipFor(lines || null).file))];
    return { id: a.id, lines, size, x: p.x + 30 + (k % 3) * 10, y: p.y - 14 - (k % 2) * 8 };
  }).filter(Boolean) as { id: string; lines: number; size: number; x: number; y: number }[];
  const lastPt = pts[pts.length - 1];
  const xMark: [number, number] | null = lastPt ? [Math.min(W - 40, lastPt.x + (Math.floor((n - 1) / PER) % 2 ? -58 : 58)), lastPt.y + 4] : null;
  const forks = doc.forks.map((f, k) => {
    let i = ps.findIndex((p) => p.at > f.at); if (i < 0) i = ps.length - 1;
    const p = pts[Math.max(0, i)];
    if (!p) return null;
    const end: [number, number] = [Math.min(W - 60, Math.max(60, p.x + (k % 2 ? -90 : 90))), p.y + 62];
    return { id: f.id, title: f.title, end, d: `M${p.x} ${p.y} Q${(p.x + end[0]) / 2 + 30} ${p.y + 10} ${end[0]} ${end[1]}` };
  }).filter(Boolean) as { id: string; title: string; end: [number, number]; d: string }[];
  const isles: [number, number, number][] = [];

  // Open water for the sea's own residents: a kraken, a whirlpool, a shark, a bottle drifting by.
  // Each goes in a gap between rows of the route (or below a single row), clear of every waypoint and ship.
  const kinds: Critter['kind'][] = ['kraken', 'whirlpool', 'fin', 'bottle', 'serpent', 'whirlpool', 'fin'];
  const spots: [number, number][] = [];
  for (let r = 0; r < rows; r++) for (let c = 0; c < 4; c++) spots.push([260 + c * 200 + Math.round((hash(bid + 'cx' + r + c) - 0.5) * 80), 110 + r * ROW + 78 + Math.round((hash(bid + 'cy' + r + c) - 0.5) * 20)]);
  const clear = (x: number, y: number) => pts.every((p) => Math.hypot(p.x - x, p.y - y) > 70) && ships.every((p) => Math.hypot(p.x - x, p.y - y) > 80)
    && forks.every((f) => Math.hypot(f.end[0] - x, f.end[1] - y) > 110)
    && (!xMark || Math.hypot(xMark[0] - x, xMark[1] + 15 - y) > 150);
  for (let r = 0; r < rows; r++) { const ix = W - 150, iy = 150 + r * ROW + 30; if (hash(bid + r) > 0.4 && clear(ix + 50, iy) && clear(ix + 50, iy - 40)) isles.push([ix, iy - 20, 100]); }
  const critters: { kind: Critter['kind']; x: number; y: number }[] = [];
  for (const [x, y] of spots.sort((a, b) => hash(bid + a[0] + a[1]) - hash(bid + b[0] + b[1]))) {
    if (critters.length >= Math.min(kinds.length, 2 + rows) || !clear(x, y) || critters.some((c) => Math.hypot(c.x - x, c.y - y) < 160)) continue;
    critters.push({ kind: kinds[critters.length], x, y });
  }
  return { h, pts, segs, handoffs, ships, x: xMark, forks, isles, port, critters };
}

// ---------------------------------------------------------------------------
// Pixel art for the chart, drawn from little grids: one letter per block.
// ---------------------------------------------------------------------------
const PAL: Record<string, string> = {
  m: '#c8453a', M: '#8e2a2a', t: '#a8363a', k: '#14304a', w: '#ffffff', b: '#1b679a', l: '#86c9ea', f: '#e8f6fd',
  g: '#5f9a5a', G: '#3f7a45', s: '#e9d3a1', S: '#cdb27a', r: '#e0533f', R: '#a83a2c', y: '#f6c945', h: '#f3e7d3', H: '#d9c7ab',
  n: '#6b4a2b', c: '#8a9aa8', C: '#5d6f80', p: '#3b7d4c', o: '#2f6f9f',
};
function Grid({ rows, x, y, px }: { rows: string[]; x: number; y: number; px: number }) {
  const out: React.ReactElement[] = [];
  rows.forEach((row, j) => [...row].forEach((ch, i) => { if (PAL[ch]) out.push(<rect key={`${i}-${j}`} x={x + i * px} y={y + j * px} width={px + 0.3} height={px + 0.3} fill={PAL[ch]} />); }));
  return <g shapeRendering="crispEdges">{out}</g>;
}
const KRAKEN = [
  '.......MMMM.......',
  '.....MmmmmmmM.....',
  '....MmmmmmmmmM....',
  '....mmwkmmwkmm....',
  '....mmmmmmmmmm....',
  '.tt..mmmmmmmm..tt.',
  't..t.tt.mm.tt.t..t',
  't..tt.t.tt.t.tt..t',
  '.t..t.tt..tt.t..t.',
  'ffffffffffffffffff',
  '.lllllllllllllllll',
];
const SERPENT = [
  '....ggg...........',
  '...gGkgg..ggg..gg.',
  '.yggggGg.gGGg.gGg.',
  '....ggGg.g..gg..g.',
  'ffffffffffffffffff',
  '.lllllllllllllllll',
];
const FIN = ['....C...', '...CC...', '..CcC...', '.CccC...', 'CcccC...', 'ffffffff', '.lllllll'];
const BOTTLE = ['...kk...', '...pp...', '..pwwp..', '..pwwp..', '..pppp..', 'ffffffff'];
type Critter = { kind: 'kraken' | 'whirlpool' | 'fin' | 'bottle' | 'serpent' };
function Critter({ kind, x, y }: Critter & { x: number; y: number }) {
  if (kind === 'whirlpool') return (
    <g transform={`translate(${x} ${y})`} aria-label="A whirlpool">
      <g className="vmap-swirl">
        <ellipse rx="40" ry="20" fill="#5fb1dc" opacity=".35" />
        {[36, 27, 18, 10].map((r, i) => <ellipse key={r} rx={r} ry={r * 0.5} fill="none" stroke={i % 2 ? '#ffffff' : '#1b679a'} strokeWidth={i % 2 ? 2.5 : 3.5} strokeDasharray={`${r * 1.6} ${r * 0.7}`} strokeLinecap="round" opacity=".85" />)}
        <ellipse rx="4" ry="2" fill="#12476b" />
      </g>
    </g>
  );
  const art = { kraken: KRAKEN, serpent: SERPENT, fin: FIN, bottle: BOTTLE }[kind];
  const px = kind === 'kraken' ? 5 : kind === 'serpent' ? 5 : 5;
  return <g className={`vmap-critter ${kind}`}><Grid rows={art} x={x - (art[0].length * px) / 2} y={y - art.length * px + 10} px={px} /></g>;
}
// The home port: a strip of coast down the left edge with a town, a lighthouse and a pier out to the route's start.
function HomePort({ h, y }: { h: number; y: number }) {
  const town = [
    '..........r.........',
    '.........rR.........',
    '....RR...hh....RRR..',
    '...RRRR..hh...RRRRR.',
    '...hkhh..rr...hkhkh.',
    '...hhhh..hh...hhhhh.',
    '..ggggggghhgggggggg.',
    'gggggggggggggggggggg',
    'GgGgGgGgGgGgGgGgGgGg',
    'ssssssssssssssssssss',
  ];
  const px = 6, top = y - town.length * px + 8;
  return (
    <g aria-label="The home port">
      <rect x="0" y="0" width="128" height={h} fill="#e9d3a1" />
      <rect x="0" y="0" width="112" height={h} fill="#7fb36f" />
      {Array.from({ length: Math.ceil(h / 24) }, (_, i) => <rect key={i} x={112 + (i % 2) * 4} y={i * 24} width="12" height="12" fill="#cdb27a" />)}
      <Grid rows={town} x={4} y={top} px={px} />
      {/* woods and fields down the coast */}
      {Array.from({ length: Math.max(0, Math.floor((h - y - 60) / 70)) }, (_, i) => (
        <Grid key={i} rows={['..GG....', '.GgGG...', 'GgggGG.G', '.GGnG.GgG', '...n..GG.']} x={14 + (i % 2) * 42} y={y + 70 + i * 70} px={6} />
      ))}
      <rect x="120" y={y - 2} width="34" height="7" fill="#8a5b06" />
      {[124, 136, 148].map((px2) => <rect key={px2} x={px2} y={y + 5} width="3" height="9" fill="#5a3b05" />)}
    </g>
  );
}
