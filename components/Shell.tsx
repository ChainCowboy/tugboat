'use client';
import Link from 'next/link';
import { usePathname, useRouter } from 'next/navigation';
import type { ReactNode } from 'react';
import { sb, configured } from '@/lib/supabase';
import { useKeys, useMe, useUI } from './ui';

const NAV = [
  { href: '/', label: 'Watch', key: '1' },
  { href: '/team', label: 'Team', key: '2' },
  { href: '/build', label: 'Build', key: '3' },
  { href: '/leaderboard', label: 'Leaderboard', key: '4' },
];

const HINTS: Record<string, [string, string][]> = {
  watch: [['N', 'next build'], ['F', 'feed'], ['A', 'artifacts'], ['/', 'chat'], ['S', 'suggest'], ['?', 'all shortcuts']],
  build: [['U', 'use newest suggestion'], ['K', 'ship it'], ['E', 'end session'], ['F', 'feed'], ['A', 'artifacts'], ['?', 'all shortcuts']],
  other: [['1', 'watch'], ['2', 'team'], ['3', 'build'], ['4', 'leaderboard'], ['?', 'all shortcuts']],
};

export const SHORTCUTS: [string, string][] = [
  ['1 2 3 4', 'Watch, Team, Build, Leaderboard'],
  ['N or →', 'Next live build'],
  ['F / A', 'Feed or Artifacts'],
  ['[ / ] in artifacts', 'Previous or next file'],
  ['P', 'Preview an HTML artifact'],
  ['/', 'Jump to chat'],
  ['S', 'Suggest a prompt'],
  ['Enter / Esc', 'Send message / leave the box'],
  ['U', 'Use newest suggestion (Build)'],
  ['K', 'Ship it (Build)'],
  ['E', 'End your session (Build)'],
  ['?', 'This list'],
];

export function Brand() {
  return (
    <svg width="26" height="26" viewBox="0 0 32 32" aria-hidden="true">
      <path d="M3 20h26l-3 6H7z" fill="var(--acc)" />
      <rect x="10" y="12" width="11" height="8" rx="1" fill="var(--ink)" />
      <rect x="13" y="7" width="4" height="5" fill="var(--ink)" />
      <rect x="12" y="14" width="3" height="3" fill="var(--bg)" />
      <rect x="16.5" y="14" width="3" height="3" fill="var(--bg)" />
    </svg>
  );
}

export default function Shell({ children }: { children: ReactNode }) {
  const path = usePathname();
  const router = useRouter();
  const me = useMe();
  const { modal } = useUI();
  const bare = path.startsWith('/login');

  const help = () =>
    modal(
      <>
        <h3>Keyboard shortcuts</h3>
        <div className="keys">
          {SHORTCUTS.map(([k, t]) => (
            <span key={k} style={{ display: 'contents' }}>
              <span><kbd>{k}</kbd></span>
              <span>{t}</span>
            </span>
          ))}
        </div>
        <button className="btn" onClick={() => modal(null)}>Close <kbd>Esc</kbd></button>
      </>,
    );

  useKeys({ '1': () => router.push('/'), '2': () => router.push('/team'), '3': () => router.push('/build'), '4': () => router.push('/leaderboard'), '?': help }, [router]);

  if (bare) return <>{children}</>;
  const area = path === '/' || path.startsWith('/s/') ? 'watch' : path.startsWith('/build') ? 'build' : 'other';
  const current = (href: string) => (href === '/' ? path === '/' || path.startsWith('/s/') : path.startsWith(href));

  return (
    <>
      <header className="top">
        <Link className="brand" href="/"><Brand />Tugboat</Link>
        <nav className="tabs" aria-label="Views">
          {NAV.map((n) => (
            <Link key={n.href} href={n.href} aria-current={current(n.href) ? 'page' : undefined}>
              {n.label} <kbd>{n.key}</kbd>
            </Link>
          ))}
        </nav>
        <div className="me">
          <span>{me?.name}</span>
          {configured && me && (
            <button onClick={async () => { await sb().auth.signOut(); router.push('/login'); }}>Sign out</button>
          )}
        </div>
      </header>
      {children}
      <footer className="foot">
        {HINTS[area].map(([k, t]) => (
          <span key={k}><kbd>{k}</kbd> {t}</span>
        ))}
        <span style={{ marginLeft: 'auto' }}>Typing and replies from the Claude app stream 3 s behind, scrubbed. Typing speed is measured for app builders and estimated for Claude Code.</span>
      </footer>
    </>
  );
}
