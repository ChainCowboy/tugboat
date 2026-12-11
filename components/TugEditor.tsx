'use client';
/**
 * The dry dock: deck out your tug. Pick a model, paint it, draw your flag (start from a template, or roll the dice),
 * choose a figurehead, a horn and a wake. Earned parts show which pennant unlocks them; shop parts open the Chandlery.
 */
import Link from 'next/link';
import { useEffect, useState } from 'react';
import { sb, configured } from '@/lib/supabase';
import { useEarned } from './earned';
import { sound } from './sound';
import { FIGUREHEADS, FLAG_COLORS, FLAG_TEMPLATES, HORNS, MODELS, PAINTS, WAKES, randomFlag, tugOf, unlocked, wakeStyle, type Part, type Tug } from './tug';
import { TugSprite, forgetTug } from './TugSprite';
import { NotConfigured, useKeys, useMe, useUI } from './ui';
import { usePaywall } from './Paywall';
import { PARTS } from './catalog';

export default function TugEditor() {
  const me = useMe();
  const { toast } = useUI();
  const pay = usePaywall();
  const { earned } = useEarned(me?.id);
  const [tug, setTug] = useState<Tug | null>(null);
  const [saved, setSaved] = useState<string>('');
  const [ink, setInk] = useState('r');
  const [painting, setPainting] = useState(false);
  useEffect(() => {
    if (!configured || !me) return;
    sb().from('profiles').select('tug').eq('id', me.id).maybeSingle().then(({ data }) => { const t = tugOf(data?.tug); setTug(t); setSaved(JSON.stringify(t)); });
  }, [me]);
  const set = (patch: Partial<Tug>) => setTug((t) => (t ? { ...t, ...patch } : t));
  const save = async () => {
    if (!me || !tug) return;
    const { error } = await sb().from('profiles').update({ tug }).eq('id', me.id);
    if (error) return toast('Could not save your tug');
    forgetTug(me.id); setSaved(JSON.stringify(tug)); sound.tugHorn(tug.horn); toast('Your tug is ready to sail ⚓');
  };
  const roll = () => { set({ flag: randomFlag() }); sound.tick(); };
  useKeys({ r: roll }, [tug]);
  if (!configured) return <NotConfigured />;
  if (!tug) return <div className="empty"><p>Opening the dry dock…</p></div>;
  const dirty = JSON.stringify(tug) !== saved;

  const paint = (x: number, y: number) => set({ flag: tug.flag.map((row, ry) => (ry === y ? row.slice(0, x) + ink + row.slice(x + 1) : row)) });
  const template = (make: (a: string, b: string, c: string) => string[]) => {
    // keep the two or three colours already on the flag, in order of how much of it they cover
    const counts: Record<string, number> = {};
    tug.flag.join('').split('').forEach((c) => (counts[c] = (counts[c] ?? 0) + 1));
    const cs = Object.keys(counts).sort((a, b) => counts[b] - counts[a]);
    set({ flag: make(cs[0] ?? 'b', cs[1] ?? 'w', cs[2] ?? 'r') });
  };

  const Shelf = ({ title, parts, value, pick, preview }: { title: string; parts: Part[]; value: string; pick: (id: string) => void; preview?: (id: string) => void }) => (
    <section className="dd-shelf">
      <h3>{title}</h3>
      <div className="dd-parts">
        {parts.map((p) => {
          const ok = unlocked(p, earned), on = value === p.id;
          return (
            <button key={p.id} className={`dd-part ${on ? 'on' : ''} ${ok ? '' : 'locked'}`} onClick={() => { preview?.(p.id); if (ok) pick(p.id); else if (p.unlock.kind === 'earn') toast(`Earn the ${p.unlock.label} pennant to unlock it`); else { const it = PARTS.find((x) => x.id === `part-${p.id}`); if (it) pay({ ...it, context: 'dry-dock', preview: <span className="ch-icon">{it.icon}</span> }); } }}
              title={p.note ?? p.name}>
              <b>{p.name}</b>
              {p.unlock.kind === 'earn' && <span className={`dd-tag ${ok ? 'earned' : ''}`}>{ok ? '✓ earned' : `🔒 ${p.unlock.label}`}</span>}
              {p.unlock.kind === 'shop' && <span className="dd-tag shop">🔒 {p.unlock.price} · Chandlery</span>}
            </button>
          );
        })}
      </div>
    </section>
  );

  return (
    <main className="page drydock">
      <div className="band-row">
        <div>
          <span className="flourish">The dry dock</span>
          <h1 style={{ margin: 0 }}>Deck out your tug</h1>
          <p className="mute" style={{ margin: '4px 0 0' }}>Your tug is you on Tugboat: it’s what attaches to a Voyage, waits at your Harbor’s pier and pulls the route on Voyage Maps. Your flag and stripe fly on every release you launch.</p>
        </div>
        <div className="row" style={{ gap: 8 }}>
          {me?.handle && <Link className="btn" href={`/u/${me.handle}`} data-key="b">Back <kbd>B</kbd></Link>}
          <button className="btn pri" onClick={save} disabled={!dirty} data-key="s">{dirty ? 'Save my tug' : 'Saved ✓'} <kbd>S</kbd></button>
        </div>
      </div>

      <div className="dd-stage" aria-label="Your tug">
        <div className="dd-water" />
        <TugSprite tug={tug} width={360} title="Your tug" bob />
        <svg className="dd-wake" viewBox="0 0 300 20" aria-hidden><path d="M0 10 H300" fill="none" stroke={wakeStyle(tug.wake).color ?? tug.hull} strokeWidth={wakeStyle(tug.wake).width} strokeDasharray={wakeStyle(tug.wake).dash} strokeLinecap={wakeStyle(tug.wake).cap} /></svg>
      </div>

      <div className="dd-grid">
        <div className="dd-col">
          <Shelf title="Model" parts={MODELS} value={tug.model} pick={(id) => set({ model: id })} />
          <section className="dd-shelf">
            <h3>Paint</h3>
            {(['hull', 'stripe', 'cabin'] as const).map((k) => (
              <div key={k} className="dd-paint"><span className="lbl">{k === 'hull' ? 'Hull' : k === 'stripe' ? 'Stripe' : 'Wheelhouse'}</span>
                <div className="dd-swatches">{PAINTS.map((c) => <button key={c} className={`dd-sw ${tug[k] === c ? 'on' : ''}`} style={{ background: c }} onClick={() => set({ [k]: c } as Partial<Tug>)} aria-label={`${k} ${c}`} />)}</div>
              </div>
            ))}
          </section>
          <Shelf title="Figurehead" parts={FIGUREHEADS} value={tug.figurehead} pick={(id) => set({ figurehead: id })} />
          <Shelf title="Horn" parts={HORNS} value={tug.horn} pick={(id) => set({ horn: id })} preview={(id) => sound.tugHorn(id)} />
          <Shelf title="Wake" parts={WAKES} value={tug.wake} pick={(id) => set({ wake: id })} />
        </div>

        <section className="dd-shelf dd-flag">
          <h3>Your flag</h3>
          <p className="note" style={{ margin: 0 }}>Pick a colour and paint the squares (click and drag). Or start from a template, or roll the dice.</p>
          <div className="dd-flag-grid" onMouseLeave={() => setPainting(false)} onMouseUp={() => setPainting(false)}>
            {tug.flag.map((row, y) => row.split('').map((c, x) => (
              <button key={`${x}-${y}`} className="dd-px" style={{ background: FLAG_COLORS[c] }} aria-label={`Square ${x + 1}, ${y + 1}`}
                onMouseDown={() => { setPainting(true); paint(x, y); }} onMouseEnter={() => painting && paint(x, y)} />
            )))}
          </div>
          <div className="dd-inks">{Object.entries(FLAG_COLORS).map(([k, c]) => <button key={k} className={`dd-sw ${ink === k ? 'on' : ''}`} style={{ background: c }} onClick={() => setInk(k)} aria-label={`Paint with ${c}`} />)}</div>
          <div className="dd-templates">
            <button className="btn pri" onClick={roll}>🎲 Randomize <kbd>R</kbd></button>
            {FLAG_TEMPLATES.map((t) => (
              <button key={t.id} className="dd-tpl" onClick={() => template(t.make)} title={t.name}>
                <svg viewBox="0 0 9 7" width="45" height="35" shapeRendering="crispEdges">{t.make('b', 'w', 'r').flatMap((row, y) => row.split('').map((c, x) => <rect key={`${x}${y}`} x={x} y={y} width="1" height="1" fill={FLAG_COLORS[c]} />))}</svg>
                <span>{t.name}</span>
              </button>
            ))}
          </div>
        </section>
      </div>
    </main>
  );
}
