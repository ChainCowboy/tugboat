'use client';

import PixelHeadline from '@/components/PixelHeadline';
import { useState } from 'react';
import { sb, configured } from '@/lib/supabase';
import { Brand } from '@/components/Shell';
import { NotConfigured } from '@/components/ui';

// Remember where to come back to after Google (an invite link, a stream someone shared). Same-site paths only.
const rememberNext = () => {
  const n = new URLSearchParams(window.location.search).get('next');
  if (n && n.startsWith('/') && !n.startsWith('//') && !n.startsWith('/\\')) {
    document.cookie = `tug_next=${encodeURIComponent(n)}; path=/; max-age=900; samesite=lax; secure`;
  }
};

export default function Login() {
  const [busy, setBusy] = useState(false);
  const [email, setEmail] = useState('');
  const [sent, setSent] = useState<string | null>(null);
  const [mailErr, setMailErr] = useState<string | null>(null);
  const err = typeof window !== 'undefined' ? new URLSearchParams(window.location.search).get('error') : null;
  if (!configured) return <NotConfigured />;
  const go = async () => {
    setBusy(true);
    rememberNext();
    await sb().auth.signInWithOAuth({ provider: 'google', options: { redirectTo: `${window.location.origin}/auth/callback`, queryParams: { prompt: 'select_account' } } });
  };
  // Any email: a one-time sign-in link (no password). Open it in this same browser.
  const sendLink = async () => {
    const to = email.trim();
    if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(to)) return setMailErr('That doesn’t look like an email address');
    setBusy(true); setMailErr(null);
    rememberNext();
    const { error } = await sb().auth.signInWithOtp({ email: to, options: { emailRedirectTo: `${window.location.origin}/auth/callback` } });
    setBusy(false);
    if (error) return setMailErr(/rate|limit|seconds/i.test(error.message) ? 'Too many sign-in emails just now. Wait a minute and try again.' : error.message);
    setSent(to);
  };
  return (
    <main className="empty" style={{ minHeight: '100vh' }}>
      <span className="flourish">Welcome aboard</span>
      <div className="brand" style={{ fontSize: 'clamp(40px, 8vw, 72px)', gap: 16 }}><Brand />Tugboat</div>
      <PixelHeadline as="p" lines={[[{ text: 'Build games ' }, { text: 'with your crew.', accent: true }]]} size={17} className="login-tag" />
      <p style={{ maxWidth: 460, margin: 0 }}>Your friends make games with Claude here, live. Play them while they’re still being built, tell the captain what to fix, and get your name in the credits when they launch.</p>
      <button className="btn pri" onClick={go} disabled={busy} data-key="g">{busy ? 'One moment…' : 'Sign in with Google'} <kbd>G</kbd></button>
      <span className="lbl">or, with any email</span>
      {sent ? (
        <p style={{ maxWidth: 420, margin: 0 }}>⚓ Check <b>{sent}</b> for a sign-in link from Tugboat, and open it in this browser. <button className="textlink" onClick={() => setSent(null)} data-key="d">Use a different email <kbd>D</kbd></button></p>
      ) : (
        <form className="mail-login" onSubmit={(e) => { e.preventDefault(); sendLink(); }}>
          <input className="field" type="email" autoComplete="email" placeholder="you@anywhere.com" value={email} onChange={(e) => setEmail(e.target.value)} aria-label="Your email" />
          <button className="btn" disabled={busy}>Email me a sign-in link <kbd>⏎</kbd></button>
        </form>
      )}
      {mailErr && <p style={{ color: 'var(--acc)', margin: 0 }}>{mailErr}</p>}
      {err && <p style={{ color: 'var(--acc)', maxWidth: 460, margin: 0 }}>Sign-in failed: {/limited to @/i.test(err) ? err : /database error saving new user/i.test(err) ? 'Tugboat turned the sign-up away (it may be limited to one company’s emails).' : err}</p>}
    </main>
  );
}
