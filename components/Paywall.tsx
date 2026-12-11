'use client';
/**
 * The paywall, before payments are connected: shows what you'd get and the price, and pressing Buy notes your interest
 * (what, how much, where you were) instead of charging. Used by the Chandlery, the dry dock, launches and game rooms.
 */
import Link from 'next/link';
import { useState, type ReactNode } from 'react';
import { sb } from '@/lib/supabase';
import { sound } from './sound';
import { useMe, useUI, guestBlocked } from './ui';

export type Offer = {
  id: string; name: string; kind: 'livery' | 'part' | 'awning' | 'fireworks' | 'horn' | 'room' | 'bundle';
  price: number; per?: 'month'; blurb: string; preview?: ReactNode; context: string;
};

const money = (o: Offer) => `$${o.price % 1 ? o.price.toFixed(2) : o.price}${o.per ? ` / ${o.per}` : ''}`;

function PaywallCard({ o }: { o: Offer }) {
  const me = useMe();
  const { modal } = useUI();
  const [done, setDone] = useState(false);
  const [busy, setBusy] = useState(false);
  const buy = async () => {
    if (guestBlocked('shop the Chandlery')) return;
    if (!me) return;
    setBusy(true);
    await sb().from('purchase_intents').insert({ user_id: me.id, item: o.id, kind: o.kind, price_cents: Math.round(o.price * 100), context: o.context.slice(0, 80) });
    setBusy(false); setDone(true); sound.cheer('bell');
  };
  return (
    <div className="paywall">
      <span className="pw-kicker">⚓ The Chandlery</span>
      {o.preview && <div className="pw-preview">{o.preview}</div>}
      <h3>{o.name}</h3>
      <p className="mute" style={{ margin: 0 }}>{o.blurb}</p>
      {!done ? (
        <>
          <div className="pw-price"><b>{money(o)}</b>{o.per && <span className="lbl">cancel anytime</span>}</div>
          <div className="pw-acts">
            <button className="btn pri big" onClick={buy} disabled={busy || !me}>{busy ? 'One moment…' : `Buy for ${money(o)}`}</button>
            <button className="btn" onClick={() => modal(null)}>Not now <kbd>Esc</kbd></button>
          </div>
          <span className="lbl">{me ? 'Secure checkout · Apple Pay · cards' : <>Sign in to buy. <Link href="/login">Sign in</Link></>}</span>
        </>
      ) : (
        <div className="pw-done">
          <b>🚧 The Chandlery isn’t taking payments yet.</b>
          <span>Nothing was charged. We saved your spot for <b>{o.name}</b>: you’ll be first to know when the doors open.</span>
          <div className="pw-acts"><Link className="btn" href="/shop" onClick={() => modal(null)}>Browse the Chandlery</Link><button className="btn pri" onClick={() => modal(null)}>Back to it</button></div>
        </div>
      )}
    </div>
  );
}

export function usePaywall() {
  const { modal } = useUI();
  return (o: Offer) => modal(<PaywallCard o={o} />);
}
