'use client';
/**
 * The Voyage Map: a sea chart of how a Voyage was built. Every waypoint is a real prompt, the route takes the colour
 * of whoever was at the helm, rough water marks where a Spotter flagged something, Vessels sit where they were built,
 * forks branch off as dotted routes, and the X is the latest launch. Below: the crew, the log and the Vessels.
 * Drafted automatically; the Captain can leave prompts off and presses Publish before anyone outside sees it.
 */
import Link from 'next/link';
import { useEffect, useMemo, useState } from 'react';
import RichText from '@/components/RichText';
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
  const ui = useUI();
  const { toast } = ui;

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
  const { modal } = ui;
  const openVessel = (vid: string) => modal(<VesselView buildId={build.id} id={vid} close={() => modal(null)} />);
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
            <linearGradient id="vm-water" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stopColor="#e6f5fc" /><stop offset=".55" stopColor="#cfe9f6" /><stop offset="1" stopColor="#b5dbef" /></linearGradient>
            <radialGradient id="vm-shallows" cx="0" cy=".2" r=".55"><stop offset="0" stopColor="#f3fbff" stopOpacity=".9" /><stop offset="1" stopColor="#f3fbff" stopOpacity="0" /></radialGradient>
            <radialGradient id="vm-beam" cx="0" cy=".5" r="1"><stop offset="0" stopColor="#f6c945" stopOpacity=".55" /><stop offset="1" stopColor="#f6c945" stopOpacity="0" /></radialGradient>
            <pattern id="vm-waves" width="96" height="58" patternUnits="userSpaceOnUse">
              <path d="M8 14h6v-3h6v3h6 M56 42h6v-3h6v3h6" fill="none" stroke="#7fbbdc" strokeWidth="2" opacity=".32" shapeRendering="crispEdges" />
            </pattern>
            <filter id="vm-lift" x="-30%" y="-30%" width="160%" height="170%"><feDropShadow dx="0" dy="2" stdDeviation="1.6" floodColor="#12476b" floodOpacity=".28" /></filter>
          </defs>
          {/* the sea: deep in the corner, shallows by the coast, little wave marks, depth contours with soundings */}
          <rect width={W} height={chart!.h} fill="url(#vm-water)" />
          <rect width={W} height={chart!.h} fill="url(#vm-shallows)" />
          <rect width={W} height={chart!.h} fill="url(#vm-waves)" />
          {chart!.contours.map((c, i) => <path key={i} d={c} fill="none" stroke="#8cc3e0" strokeWidth="1.3" opacity={0.7 - i * 0.15} />)}
          {chart!.soundings.map((s, i) => <text key={i} x={s[0]} y={s[1]} className="vmap-sound">{s[2]}</text>)}
          {/* rhumb lines from the compass rose */}
          <g opacity=".07" stroke="#12476b" strokeWidth="1">{Array.from({ length: 16 }, (_, k) => { const a = (k / 16) * Math.PI * 2; return <line key={k} x1={chart!.rose[0]} y1={chart!.rose[1]} x2={chart!.rose[0] + Math.cos(a) * 1400} y2={chart!.rose[1] + Math.sin(a) * 1400} />; })}</g>
          {chart!.isles.map((s, i) => <image key={i} href="/art/island.svg" x={s[0]} y={s[1]} width={s[2]} height={s[2] * 0.5} opacity=".75" style={{ imageRendering: 'pixelated' }} />)}
          {/* the home port: the Harbor this Voyage sailed from, its town down the left edge */}
          <HomePort h={chart!.h} y={chart!.port[1]} />
          <Ribbon x={70} y={chart!.port[1] + 58} text={build.harbor?.name ?? 'Home port'} sub="home port" />
          {/* things in the water */}
          {chart!.critters.map((c, i) => <Critter key={i} kind={c.kind} x={c.x} y={c.y} />)}
          {/* the route: a pale wake, then the dotted course in the colour of whoever had the helm */}
          {chart!.segs.map((s, i) => <path key={'w' + i} d={s.d} fill="none" stroke="#ffffff" strokeWidth="10" strokeLinecap="round" opacity=".55" />)}
          {chart!.segs.map((s, i) => <path key={i} d={s.d} fill="none" stroke={colorOf(s.by)} strokeWidth="5.5" strokeLinecap="round" strokeDasharray="0.1 12" />)}
          {/* forks: dotted side routes to a sister ship */}
          {chart!.forks.map((f) => (
            <g key={f.id}>
              <path d={f.d} fill="none" stroke="var(--mute)" strokeWidth="2.5" strokeDasharray="2 7" strokeLinecap="round" />
              <image href="/art/fleet/sailboat.svg" x={f.end[0] - 22} y={f.end[1] - 30} width="44" height="30" style={{ imageRendering: 'pixelated' }} />
              <Link href={`/map/${f.id}`}><text x={f.end[0]} y={f.end[1] + 16} textAnchor="middle" className="vmap-lbl link">⑂ {f.title.length > 22 ? f.title.slice(0, 21) + '…' : f.title}</text></Link>
            </g>
          ))}
          {/* helm changes: a pennant on a pole where the colours change */}
          {chart!.handoffs.map((h, i) => (
            <g key={i} transform={`translate(${h.x} ${h.y})`} filter="url(#vm-lift)">
              <path d="M0 2 V-38" stroke="#5a3b05" strokeWidth="2.5" /><path d="M1 -38 h22 l-6 7 l6 7 h-22z" fill={colorOf(h.by)} />
              <text x={h.x > W - 190 ? -8 : 28} y="-26" textAnchor={h.x > W - 190 ? 'end' : 'start'} className="vmap-lbl">{h.name.split(' ')[0]} takes the helm</text>
            </g>
          ))}
          {/* rough water where a Spotter flagged something */}
          {chart!.pts.filter((p) => flagged.has(p.id)).map((p) => (
            <g key={'f' + p.id}><path d={`M${p.x - 30} ${p.y + 24} q7.5 -8 15 0 t15 0 t15 0 t15 0`} fill="none" stroke="var(--buoy)" strokeWidth="2.5" /><path d={`M${p.x - 22} ${p.y + 31} q7.5 -6 15 0 t15 0 t15 0`} fill="none" stroke="var(--buoy)" strokeWidth="1.8" opacity=".6" /></g>
          ))}
          {/* Vessels, moored beside the waypoint where they were built: click to open */}
          {chart!.ships.map((sh) => (
            <g key={sh.id} className="vmap-ship" role="button" tabIndex={0} onClick={() => openVessel(sh.id)} onKeyDown={(e) => { if (e.key === 'Enter') openVessel(sh.id); }}
              aria-label={`Open ${sh.name}`}>
              <line x1={sh.ax} y1={sh.ay} x2={sh.x} y2={sh.y - 4} stroke="#12476b" strokeWidth="1.2" strokeDasharray="2 3" opacity=".6" />
              <ellipse cx={sh.x} cy={sh.y - 2} rx={sh.w * 0.42} ry="4" fill="#12476b" opacity=".18" />
              <image href={`/art/fleet/${shipFor(sh.lines || null).file}.svg`} x={sh.x - sh.w / 2} y={sh.y - sh.w * 0.6} width={sh.w} height={sh.w * 0.6} style={{ imageRendering: 'pixelated' }} />
              <text x={sh.x} y={sh.y + 14} textAnchor="middle" className="vmap-shiplbl">{sh.name.length > 18 ? sh.name.slice(0, 17) + '…' : sh.name}</text>
            </g>
          ))}
          {/* the waypoints: buoys, numbered, in the helmsman's colour */}
          {chart!.pts.map((p, i) => {
            const off = live(p.id);
            const tip = prompts[i]?.text ? prompts[i].text!.slice(0, 120) : 'Left off the map';
            return (
              <g key={p.id} className={`vmap-wp ${sel === p.id ? 'on' : ''}`} transform={`translate(${p.x} ${p.y})`} onClick={() => setSel(p.id)} role="button" tabIndex={0}
                onKeyDown={(e) => { if (e.key === 'Enter') setSel(p.id); }} aria-label={`Prompt ${i + 1}${off ? ' (left off the map)' : ''}`} filter="url(#vm-lift)">
                <title>{`#${i + 1}: ${tip}`}</title>
                <circle r="15" fill={off ? 'var(--s2)' : '#ffffff'} stroke={off ? 'var(--line-2)' : colorOf(p.by)} strokeWidth="4" strokeDasharray={off ? '3 3' : undefined} />
                <circle r="9.5" fill="none" stroke={off ? 'transparent' : colorOf(p.by)} strokeWidth="1" opacity=".35" />
                <text y="4.5" textAnchor="middle" className="vmap-num">{i + 1}</text>
              </g>
            );
          })}
          {/* the X marks where it's got to, with a ribbon */}
          {chart!.x && (
            <g transform={`translate(${chart!.x[0]} ${chart!.x[1]})`}>
              <path d="M-13 -13 L13 13 M13 -13 L-13 13" stroke="#8e2a2a" strokeWidth="9" strokeLinecap="round" opacity=".25" transform="translate(1.5 2)" />
              <path d="M-13 -13 L13 13 M13 -13 L-13 13" stroke="var(--buoy)" strokeWidth="7" strokeLinecap="round" />
              <Ribbon x={0} y={40} text={doc.launched.length ? doc.launched[doc.launched.length - 1].title : build.status === 'done' ? 'Landfall' : 'Still at sea'} sub={doc.launched.length ? 'launched' : ''} warm />
            </g>
          )}
          {/* the compass rose and the cartouche */}
          <Rose x={chart!.rose[0]} y={chart!.rose[1]} />
          <g transform={`translate(${W - 316} ${chart!.h - 128})`} className="vmap-cartouche">
            <rect x="0" y="0" width="292" height="104" rx="4" fill="#fbf6ea" stroke="#8a5b06" strokeWidth="1.5" />
            <rect x="5" y="5" width="282" height="94" rx="2" fill="none" stroke="#c8921f" strokeWidth="1" />
            <text x="146" y="27" textAnchor="middle" className="vmap-cart-k">A CHART OF THE VOYAGE</text>
            <text x="146" y="54" textAnchor="middle" className="vmap-cart-t">{build.title.length > 26 ? build.title.slice(0, 25) + '…' : build.title}</text>
            <text x="146" y="74" textAnchor="middle" className="vmap-cart-s">Captain {build.captain.name} · {new Date(first).toLocaleDateString(undefined, { month: 'short', day: 'numeric', year: 'numeric' })}</text>
            <g transform="translate(86 84)"><rect width="30" height="5" fill="#14304a" /><rect x="30" width="30" height="5" fill="#fff" stroke="#14304a" strokeWidth=".8" /><rect x="60" width="30" height="5" fill="#14304a" /><rect x="90" width="30" height="5" fill="#fff" stroke="#14304a" strokeWidth=".8" /></g>
          </g>
          {/* the chart's border: a navy-and-white scale all the way round */}
          <ChartFrame w={W} h={chart!.h} />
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
            <a key={l.id} className="vmap-vessel launched" href={`/a/${l.id}`} onClick={(e) => { e.preventDefault(); openVessel(l.id); }}>
              <img src={`/art/${shipFor(doc.artifacts.find((a) => a.path === l.path)?.lines ?? null).file}.svg`} alt="" />
              <span><b>{l.title}</b><span className="lbl">Launched {ago(l.at)} · ★ {l.stars}</span></span>
            </a>
          ))}
          {doc.artifacts.filter((a) => !doc.launched.some((l) => l.path === a.path || (a.link && l.link === a.link))).map((a) => {
            const ship = shipFor(a.link ? null : a.lines);
            return (
              <a key={a.id} className="vmap-vessel" href="#" onClick={(e) => { e.preventDefault(); openVessel(a.id); }}>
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
  const rows = Math.ceil(n / PER), h = Math.max(390, 190 + rows * ROW);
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
  type Ship = { id: string; name: string; lines: number; w: number; x: number; y: number; ax: number; ay: number };
  const ships: Ship[] = [];
  doc.artifacts.forEach((a, k) => {
    let i = ps.findIndex((p) => p.voyage === a.voyage && p.n === a.prompt_n);
    if (i < 0) i = Math.max(0, ps.findIndex((p) => p.at > a.at) - 1);
    const p = pts[i] ?? pts[pts.length - 1];
    if (!p) return;
    const lines = a.link ? 0 : a.lines, w = [48, 62, 78, 96, 116, 136][Math.max(0, ['dinghy', 'sailboat', 'tug', 'ferry', 'cargo', 'liner'].indexOf(shipFor(lines || null).file))];
    const name = a.link ? a.path : a.path.split('/').pop() || a.path;
    // try above the route, then below, stepping along until there's clear water
    const tries: [number, number][] = [];
    for (const dx of [0, 46, -46, 92, -92, 138]) for (const dy of [-46, 66]) tries.push([p.x + dx, p.y + dy]);
    const spot = tries.find(([x, y]) => x > 190 + w / 2 && x < W - 20 - w / 2 && y > w * 0.6 + 14 && ships.every((o) => Math.abs(o.x - x) > (o.w + w) / 2 + 12 || Math.abs(o.y - y) > 64)
      && pts.every((q) => Math.hypot(q.x - x, q.y - (y - w * 0.3)) > 36)) ?? [p.x + 40, p.y - 46];
    ships.push({ id: a.id, name, lines, w, x: spot[0], y: spot[1], ax: p.x, ay: p.y + (spot[1] > p.y ? 14 : -14) });
    void k;
  });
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
  // Depth contours along the coast, with soundings (in fathoms) on them, the way a real chart marks shallows.
  const contours = [178, 236, 318].map((x0, i) => {
    let d = `M${x0} 0`;
    for (let y = 30; y <= h + 30; y += 30) d += ` Q${x0 + 18 * Math.sin(y * 0.031 + i) + 12} ${y - 15} ${x0 + 14 * Math.sin(y * 0.023 + i * 2)} ${y}`;
    return d;
  });
  const soundings: [number, number, string][] = [];
  for (let k = 0; k < Math.round(h / 55); k++) {
    const x = 200 + hash(bid + 's' + k) * (W - 420), y = 40 + hash(bid + 't' + k) * (h - 160);
    if (pts.every((p) => Math.hypot(p.x - x, p.y - y) > 48)) soundings.push([Math.round(x), Math.round(y), String(Math.round(4 + (x - 180) / 40 + hash(bid + 'd' + k) * 6))]);
  }
  const rose: [number, number] = [W - 380, h - 74];

  // Open water for the sea's own residents: a kraken, a whirlpool, a shark, a bottle drifting by.
  // Each goes in a gap between rows of the route (or below a single row), clear of every waypoint and ship.
  const kinds: Critter['kind'][] = ['kraken', 'whirlpool', 'fin', 'bottle', 'serpent', 'whirlpool', 'fin'];
  const spots: [number, number][] = [];
  for (let r = 0; r < rows; r++) for (let c = 0; c < 4; c++) spots.push([260 + c * 200 + Math.round((hash(bid + 'cx' + r + c) - 0.5) * 80), 110 + r * ROW + 78 + Math.round((hash(bid + 'cy' + r + c) - 0.5) * 20)]);
  const clear = (x: number, y: number) => pts.every((p) => Math.hypot(p.x - x, p.y - y) > 70) && ships.every((p) => Math.hypot(p.x - x, p.y - y) > 80)
    && forks.every((f) => Math.hypot(f.end[0] - x, f.end[1] - y) > 110)
    && (!xMark || Math.hypot(xMark[0] - x, xMark[1] + 15 - y) > 150)
    && !(x > W - 340 && y > h - 150) && Math.hypot(rose[0] - x, rose[1] - y) > 90;
  for (let r = 0; r < rows; r++) { const ix = W - 150, iy = 150 + r * ROW + 30; if (hash(bid + r) > 0.4 && clear(ix + 50, iy) && clear(ix + 50, iy - 40)) isles.push([ix, iy - 20, 100]); }
  const critters: { kind: Critter['kind']; x: number; y: number }[] = [];
  for (const [x, y] of spots.sort((a, b) => hash(bid + a[0] + a[1]) - hash(bid + b[0] + b[1]))) {
    if (critters.length >= Math.min(kinds.length, 2 + rows) || !clear(x, y) || critters.some((c) => Math.hypot(c.x - x, c.y - y) < 160)) continue;
    critters.push({ kind: kinds[critters.length], x, y });
  }
  return { h, pts, segs, handoffs, ships, x: xMark, forks, isles, port, critters, contours, soundings: soundings.filter(([x, y]) => !(x > W - 340 && y > h - 150) && ships.every((o) => Math.hypot(o.x - x, o.y - 20 - y) > 60) && critters.every((c) => Math.hypot(c.x - x, c.y - y) > 70) && (!xMark || Math.hypot(xMark[0] - x, xMark[1] + 30 - y) > 110) && Math.hypot(rose[0] - x, rose[1] - y) > 70), rose };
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
// The home port: the coast down the chart's left edge, a harbour town with a lighthouse throwing its beam,
// boats tied up at the pier that runs out to the first waypoint, and woods further down the shore.
function HomePort({ h, y }: { h: number; y: number }) {
  const town = [
    '...............rr.......',
    '..............rRRr......',
    '...RRR........hkkh..RR..',
    '..RRRRR.......hhhh.RRRR.',
    '.RRRRRRR..RR..hrrh.hkkh.',
    '.hhkhkhh.RRRR.hhhh.hhhh.',
    '.hhhhhhh.hkkh.hrrh.hkkh.',
    '.hhnnhhh.hnnh.hhhh.hhhh.',
    'gggggggggggggghhhhgggggg',
    'GgGgGgGgGgGgGgGgGgGgGgGg',
  ];
  const px = 6, top = y - town.length * px + 6;
  let coast = `M0 0 H146`;
  for (let yy = 0; yy <= h; yy += 20) coast += ` L${146 + Math.round(6 * Math.sin(yy * 0.09) + 4 * Math.sin(yy * 0.23))} ${yy}`;
  coast += ` L0 ${h} Z`;
  return (
    <g aria-label="The home port">
      <path d={coast} fill="#e9d3a1" transform="translate(10 0)" />
      <path d={coast} fill="#7fb36f" />
      <path d={coast} fill="none" stroke="#5f9a5a" strokeWidth="2" opacity=".5" />
      {/* the lighthouse's beam sweeping out to sea */}
      <path d={`M${118} ${top + 8} L${330} ${top - 30} L${330} ${top + 50} Z`} fill="url(#vm-beam)" className="vmap-beam" />
      <Grid rows={town} x={0} y={top} px={px} />
      {/* the pier and the boats tied up at it */}
      <rect x="140" y={y - 2} width="16" height="8" fill="#8a5b06" />
      <rect x="146" y={y - 2} width="0" height="8" fill="#8a5b06" />
      {[142, 152].map((px2) => <rect key={px2} x={px2} y={y + 6} width="3" height="10" fill="#5a3b05" />)}
      <Grid rows={['..w.....', '.ww.....', 'rrrrrrr.', '.RRRRR..']} x={142} y={y + 12} px={3} />
      {Array.from({ length: Math.max(0, Math.floor((h - y - 80) / 74)) }, (_, i) => (
        <Grid key={i} rows={['..GG....', '.GgGG...', 'GgggGG.G', '.GGnG.GgG', '...n..GG.']} x={12 + (i % 2) * 52} y={y + 86 + i * 74} px={6} />
      ))}
    </g>
  );
}
// A banner with a name on it (the home port, the last launch).
function Ribbon({ x, y, text, sub, warm }: { x: number; y: number; text: string; sub?: string; warm?: boolean }) {
  const t = text.length > 24 ? text.slice(0, 23) + '…' : text, w = Math.max(90, t.length * 8.4 + 34), fill = warm ? '#e0533f' : '#14304a';
  return (
    <g transform={`translate(${x} ${y})`} filter="url(#vm-lift)">
      <path d={`M${-w / 2 - 12} 3 h12 v18 h-12 l6 -9z M${w / 2 + 12} 3 h-12 v18 h12 l-6 -9z`} fill={warm ? '#a83a2c' : '#0d2740'} />
      <rect x={-w / 2} y="-2" width={w} height="22" rx="2" fill={fill} />
      <text y="13.5" textAnchor="middle" className="vmap-ribbon">{t}</text>
      {sub && <text y="34" textAnchor="middle" className="vmap-ribbon-sub">{sub}</text>}
    </g>
  );
}
// A sixteen-point compass rose with a north arrow.
function Rose({ x, y }: { x: number; y: number }) {
  const pts = (r1: number, r2: number, n: number, off = 0) => Array.from({ length: n }, (_, k) => {
    const a = (k / n) * Math.PI * 2 + off, b = a + Math.PI / n;
    return `M0 0 L${Math.sin(a) * r1} ${-Math.cos(a) * r1} L${Math.sin(b) * r2} ${-Math.cos(b) * r2}Z`;
  }).join(' ');
  return (
    <g transform={`translate(${x} ${y})`} opacity=".9">
      <circle r="44" fill="#fbf6ea" opacity=".75" /><circle r="44" fill="none" stroke="#8a5b06" strokeWidth="1.2" /><circle r="38" fill="none" stroke="#c8921f" strokeWidth=".8" strokeDasharray="2 3" />
      <path d={pts(30, 9, 8, Math.PI / 8)} fill="#86c9ea" stroke="#12476b" strokeWidth=".6" />
      <path d={pts(46, 10, 4)} fill="#1b679a" stroke="#0d2740" strokeWidth=".6" />
      <path d="M0 -46 L6 -10 L0 0z" fill="#e0533f" />
      <circle r="4" fill="#fbf6ea" stroke="#0d2740" />
      <text y="-52" textAnchor="middle" className="vmap-n">N</text>
    </g>
  );
}
// The chart's neat line: a scale of navy and white blocks around the edge.
function ChartFrame({ w, h }: { w: number; h: number }) {
  const blocks: React.ReactElement[] = [];
  for (let x = 8, k = 0; x < w - 8; x += 34, k++) { blocks.push(<rect key={'t' + k} x={x} y="2" width="34" height="5" fill={k % 2 ? '#fff' : '#14304a'} />, <rect key={'b' + k} x={x} y={h - 7} width="34" height="5" fill={k % 2 ? '#14304a' : '#fff'} />); }
  for (let y = 8, k = 0; y < h - 8; y += 34, k++) { blocks.push(<rect key={'l' + k} x="2" y={y} width="5" height="34" fill={k % 2 ? '#fff' : '#14304a'} />, <rect key={'r' + k} x={w - 7} y={y} width="5" height="34" fill={k % 2 ? '#14304a' : '#fff'} />); }
  return (
    <g pointerEvents="none">
      <rect x="1.5" y="1.5" width={w - 3} height={h - 3} fill="none" stroke="#14304a" strokeWidth="1.5" />
      {blocks}
      <rect x="7.5" y="7.5" width={w - 15} height={h - 15} fill="none" stroke="#14304a" strokeWidth="1" />
    </g>
  );
}

/** A Vessel opened from the map: the page itself, rendered, or its words or code. */
function VesselView({ buildId, id, close }: { buildId: string; id: string; close: () => void }) {
  const [v, setV] = useState<{ title: string; path: string | null; language: string | null; content: string | null; link: string | null } | null | undefined>(undefined);
  useEffect(() => { sb().rpc('voyage_vessel', { p_build: buildId, p_id: id }).then(({ data, error }) => setV(error ? null : (data as never))); }, [buildId, id]);
  const name = v ? (v.link ? v.title : (v.path ?? v.title).split('/').pop()) : '';
  const lines = v?.content ? v.content.split('\n').length : 0;
  const ship = shipFor(v?.link ? null : lines);
  const kind = !v ? '' : v.link ? 'link' : /\.html?$/i.test(v.path ?? '') ? 'html' : /\.(md|markdown)$/i.test(v.path ?? '') ? 'md' : 'code';
  return (
    <div className="vessel-view">
      <header className="vessel-head">
        {/* eslint-disable-next-line @next/next/no-img-element */}
        <img src={`/art/fleet/${ship.file}.svg`} alt="" width={72} height={43} />
        <div style={{ flex: 1, minWidth: 0 }}>
          <span className="lbl">{v === undefined ? 'Bringing it alongside…' : v ? `${ship.name}${lines && !v.link ? ` · ${lines.toLocaleString()} lines` : ''}` : ''}</span>
          <h3>{v === null ? 'This Vessel isn’t open to you' : name}</h3>
        </div>
        {v?.link && <a className="btn pri" href={v.link} target="_blank" rel="noreferrer" data-key="o">Open on claude.ai ↗ <kbd>O</kbd></a>}
        <button className="btn" onClick={close}>Close <kbd>Esc</kbd></button>
      </header>
      <div className="vessel-body">
        {v === undefined ? <p className="note">…</p>
          : v === null ? <p className="note">Either the map isn’t published yet, or this Vessel came after it was.</p>
          : kind === 'html' ? <iframe title={`${name}, rendered`} sandbox="allow-scripts allow-forms allow-modals allow-pointer-lock" srcDoc={v.content ?? ''} />
          : kind === 'md' ? <div className="vessel-md rich"><RichText text={v.content ?? ''} /></div>
          : kind === 'link' ? <div className="vessel-link"><p>Made in the Claude app. Its contents live on claude.ai, so it opens there. If it isn’t shared yet, only its maker can open it.</p></div>
          : <pre className="vessel-code"><code>{v.content}</code></pre>}
      </div>
    </div>
  );
}
