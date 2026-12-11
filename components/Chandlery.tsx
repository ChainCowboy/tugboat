'use client';
/** The Chandlery: the harbor store. Cosmetics for your tug and your game's booth, launch-night fireworks, and room sizes. */
import { AWNINGS, BUNDLES, FIREWORKS, HORN_SOUNDS, LIVERIES, PARTS, ROOMS, type Item } from './catalog';
import { usePaywall } from './Paywall';

const money = (i: Item) => (i.price === 0 ? 'Free' : `$${i.price}${i.per ? `/${i.per === 'month' ? 'mo' : i.per}` : ''}`);

function Look({ i }: { i: Item }) {
  if (i.kind === 'awning' && i.look) return <span className="ch-awning" style={{ background: `repeating-linear-gradient(90deg, ${i.look.map((c, k) => `${c} ${k * 18}px ${(k + 1) * 18}px`).join(', ')})`, backgroundSize: `${i.look.length * 18}px 100%` }} />;
  if (i.kind === 'livery' && i.look) return <span className="ch-livery">{i.look.map((c) => <i key={c} style={{ background: c }} />)}<img src="/art/tug-16.svg" alt="" /></span>;
  return <span className="ch-icon">{i.icon ?? '⚓'}</span>;
}

function Shelf({ title, blurb, items, context }: { title: string; blurb: string; items: Item[]; context: string }) {
  const pay = usePaywall();
  return (
    <section className="ch-shelf">
      <div className="band-row"><h2 className="band-h" data-flag="vessels">{title}</h2><span className="lbl">{blurb}</span></div>
      <div className="ch-grid">
        {items.map((i) => (
          <article key={i.id} className={`ch-item k-${i.kind}`}>
            <div className="ch-look"><Look i={i} /></div>
            <div className="ch-body">
              <b>{i.name}</b>
              <span className="mute">{i.blurb}</span>
              <div className="ch-buy">
                <span className="ch-price">{money(i)}</span>
                {i.price > 0
                  ? <button className="btn pri sm" onClick={() => pay({ ...i, context, preview: <Look i={i} /> })}>Buy</button>
                  : <span className="lbl">Included</span>}
              </div>
            </div>
          </article>
        ))}
      </div>
    </section>
  );
}

export default function Chandlery() {
  return (
    <main className="page chandlery">
      <header className="ch-head">
        <span className="flourish">The harbor store</span>
        <h1>The Chandlery</h1>
        <p className="mute">Dress up your tug and your game’s booth, light up launch night, and make room for the whole crew. Everything you build and play stays free.</p>
      </header>
      <Shelf title="Captain’s Kit" blurb="The lot, for less" items={BUNDLES} context="shop" />
      <Shelf title="Multiplayer rooms" blurb="Per game. Every game gets a free Dinghy room." items={ROOMS} context="shop-rooms" />
      <Shelf title="Booth awnings" blurb="Your game’s booth on the Boardwalk" items={AWNINGS} context="shop" />
      <Shelf title="Launch-night fireworks" blurb="For the moment your game hits the water" items={FIREWORKS} context="shop" />
      <Shelf title="Liveries" blurb="Paint schemes for your tug" items={LIVERIES} context="shop" />
      <Shelf title="Tug parts & horns" blurb="Models, figureheads, wakes and horns" items={[...PARTS, ...HORN_SOUNDS]} context="shop" />
    </main>
  );
}
