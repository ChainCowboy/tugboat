'use client';
/**
 * The pennant locker: every achievement on Tugboat, grouped by what earns it, with how far along you are on each.
 * Open one for its story and exactly what it takes.
 */
import Link from 'next/link';
import { useEffect, useState } from 'react';
import { sb, configured } from '@/lib/supabase';
import { BADGES, LORE, Medal, MedalCard, type Stats } from './Profile';
import { NotConfigured, useMe, useUI } from './ui';

const GROUPS: { title: string; blurb: string; ids: string[] }[] = [
  { title: 'Launching', blurb: 'Ship Vessels and earn stars from the crew who watched them get built.', ids: ['first-light', 'marquee', 'headliner', 'hot-streak'] },
  { title: 'Crewing', blurb: 'Help whoever is on the line: suggestions they use, and suggestions you take.', ids: ['wingman', 'playmaker', 'good-ears'] },
  { title: 'Inspecting', blurb: 'Look Vessels over and sign off on their launch. Big-name Captains count for more.', ids: ['inspector', 'harbor-pilot', 'admirals-eye'] },
  { title: 'Seamanship', blurb: 'Time on the line, quick hands, and starting a Harbor of your own.', ids: ['regular', 'fast-hands', 'founder'] },
];

export default function Pennants() {
  const me = useMe();
  const { modal } = useUI();
  const [stats, setStats] = useState<Stats | null>(null);
  // How rare each pennant is: how many builders fly it
  const [counts, setCounts] = useState<Record<string, number> | null>(null);
  useEffect(() => { if (configured) sb().rpc('pennant_counts').then(({ data }) => setCounts((data as Record<string, number>) ?? null)); }, []);
  const rarity = (id: string) => {
    if (!counts || !counts._builders) return null;
    const n = counts[id] ?? 0, pct = n / counts._builders;
    const tier = n === 0 ? 'unclaimed' : pct <= 0.05 ? 'legendary' : pct <= 0.15 ? 'rare' : pct <= 0.4 ? 'uncommon' : 'common';
    const label = n === 0 ? 'Nobody flies this yet' : `Flown by ${n} of ${counts._builders} builder${counts._builders === 1 ? '' : 's'}`;
    return { tier, label };
  };
  useEffect(() => {
    if (!configured || !me) return;
    Promise.all([sb().rpc('profile_stats', { p_user: me.id }), sb().rpc('inspector_log', { p_user: me.id })]).then(([s, il]) => {
      const st = ((s.data as Stats[]) ?? [])[0] ?? null;
      const log = (il.data as { captain_stars: number }[]) ?? [];
      setStats(st && { ...st, inspections: log.length, top_captain_stars: log.reduce((m, x) => Math.max(m, x.captain_stars), 0) });
    });
  }, [me]);
  if (!configured) return <NotConfigured />;
  const earned = stats ? BADGES.filter((b) => b.earned(stats)).length : 0;
  const open = (id: string) => { const b = BADGES.find((x) => x.id === id)!; modal(<MedalCard b={b} on={!!stats && b.earned(stats)} stats={stats} close={() => modal(null)} />); };
  let n = 0;
  return (
    <main className="page pennants">
      <div className="band-row">
        <div>
          <span className="flourish">The pennant locker</span>
          <h1 style={{ margin: 0 }}>Every pennant, and what it takes</h1>
          <p className="mute" style={{ margin: '4px 0 0' }}>{stats ? <>You’ve flown <b>{earned}</b> of {BADGES.length}. Open any pennant for its story and how close you are.</> : 'Open any pennant for its story and what it takes.'}</p>
        </div>
        {me?.handle && <Link className="btn" href={`/u/${me.handle}`} data-key="b">Back to my profile <kbd>B</kbd></Link>}
      </div>
      {GROUPS.map((g) => (
        <section key={g.title} className="pn-group">
          <h2 className="band-h">{g.title}</h2>
          <p className="note" style={{ margin: '2px 0 12px' }}>{g.blurb}</p>
          <div className="pn-grid">
            {g.ids.map((id) => {
              const b = BADGES.find((x) => x.id === id);
              if (!b) return null;
              const on = !!stats && b.earned(stats);
              const [have, need] = stats && LORE[id] ? LORE[id].goal(stats) : [0, 1];
              const k = ++n;
              return (
                <button key={id} className={`pn-card ${on ? 'on' : ''}`} onClick={() => open(id)} data-key={k <= 9 ? String(k) : undefined}>
                  <Medal b={b} on={on} big />
                  <span className="pn-txt">
                    <span className={`medal-status ${on ? 'on' : ''}`}>{on ? '✓ Earned' : 'Not yet'}</span>
                    <b>{b.name} {k <= 9 && <kbd>{k}</kbd>}</b>
                    <span className="lbl">{LORE[id]?.gear}</span>
                    <span className="pn-how">{b.how}</span>
                    {(() => { const r = rarity(id); return r && <span className={`pn-rare ${r.tier}`}><i>{r.tier}</i> {r.label}</span>; })()}
                    {!on && stats && (
                      <span className="medal-prog"><span style={{ width: `${Math.min(1, have / need) * 100}%`, background: b.color }} /><span className="lbl">{Math.min(Math.round(have), need)} of {need}</span></span>
                    )}
                  </span>
                </button>
              );
            })}
          </div>
        </section>
      ))}
    </main>
  );
}
