'use client';
import { useState } from 'react';
import { useUI } from './ui';

/**
 * Invite someone aboard a Voyage: copy its link, email it or text it. A public Voyage opens for anyone signed in;
 * a private one also needs them in its Harbor, so the card says so and points to the Harbor's own invite.
 */
export function InviteCard({ title, url, isPrivate, harbor, close, why }: {
  title: string; url: string; isPrivate: boolean; harbor?: { slug: string; name: string } | null; close: () => void; why?: string;
}) {
  const { toast } = useUI();
  const [copied, setCopied] = useState(false);
  const text = `Come aboard my Voyage on Tugboat: ${title}`;
  const copy = async () => { try { await navigator.clipboard.writeText(url); setCopied(true); toast('Invite link copied'); } catch { toast('Copy the link above'); } };
  const share = async () => {
    if (navigator.share) { try { await navigator.share({ title: 'Tugboat', text, url }); } catch { /* they closed it */ } }
    else window.location.href = `sms:?&body=${encodeURIComponent(`${text} ${url}`)}`;
  };
  return (
    <div className="invite-card">
      <span className="lbl">Invite to the crew</span>
      <h3>Bring someone aboard</h3>
      <p className="note" style={{ margin: 0 }}>{why ?? 'Anyone with this link can come aboard as a Passenger, then join the crew and attach your tug.'}</p>
      <div className="invite-link"><input className="field" readOnly value={url} onFocus={(e) => e.target.select()} aria-label="Invite link" />
        <button className="btn pri" onClick={copy} data-key="Enter" autoFocus>{copied ? 'Copied ✓' : 'Copy link'} <kbd>⏎</kbd></button></div>
      <div className="invite-ways">
        <a className="btn" href={`mailto:?subject=${encodeURIComponent(text)}&body=${encodeURIComponent(`${text}\n\n${url}`)}`} data-key="m">✉️ Email <kbd>M</kbd></a>
        <button className="btn" onClick={share} data-key="t">💬 Text or share <kbd>T</kbd></button>
        {harbor && <a className="btn" href={`/harbors/${harbor.slug}`} data-key="h">⚓ Invite to {harbor.name} <kbd>H</kbd></a>}
      </div>
      {isPrivate && <p className="note" style={{ margin: 0 }}>This Voyage is private: they’ll also need to be in {harbor ? harbor.name : 'its Harbor'} to see it.</p>}
      <div className="role-actions"><button className="btn" onClick={close}>Done <kbd>Esc</kbd></button></div>
    </div>
  );
}
