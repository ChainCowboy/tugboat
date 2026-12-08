'use client';
import { useState } from 'react';
import { sb, configured } from '@/lib/supabase';
import { Brand } from '@/components/Shell';
import { NotConfigured } from '@/components/ui';

export default function Login() {
  const [busy, setBusy] = useState(false);
  const err = typeof window !== 'undefined' ? new URLSearchParams(window.location.search).get('error') : null;
  if (!configured) return <NotConfigured />;
  const go = async () => {
    setBusy(true);
    await sb().auth.signInWithOAuth({ provider: 'google', options: { redirectTo: `${window.location.origin}/auth/callback` } });
  };
  return (
    <main className="empty" style={{ minHeight: '100vh' }}>
      <span className="flourish">Welcome aboard</span>
      <div className="brand" style={{ fontSize: 'clamp(40px, 8vw, 72px)', gap: 16 }}><Brand />Tugboat</div>
      <p style={{ maxWidth: 440 }}>Watch teammates build with Claude, suggest the next prompt, and vouch for what they ship.</p>
      <button className="btn pri" onClick={go} disabled={busy}>{busy ? 'Opening Google…' : 'Sign in with Google'}</button>
      {err && <p style={{ color: 'var(--acc)' }}>Sign-in failed: {err}</p>}
    </main>
  );
}
