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
  // A neon-tube tugboat under an eight-point star: original drawing, in the sign's colors.
  return (
    <svg width="30" height="30" viewBox="0 0 32 32" fill="none" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
      <path d="M24 3.5v6M21 6.5h6M22 4.5l4 4M26 4.5l-4 4" stroke="var(--gold)" strokeWidth="1.4" />
      <path d="M3 20h26l-3.5 6h-19z" stroke="var(--acc)" strokeWidth="1.8" />
      <path d="M9 20v-7h10v7" stroke="var(--blue)" strokeWidth="1.8" />
      <path d="M12 13V9h4v4" stroke="var(--blue)" strokeWidth="1.8" />
      <circle cx="12.5" cy="16.5" r="1.1" fill="var(--bulb)" />
      <circle cx="16" cy="16.5" r="1.1" fill="var(--bulb)" />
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
        <span style={{ marginLeft: 'auto' }}>Typing and replies from the Claude app stream live, scrubbed before they leave the builder's Mac. Typing speed is measured for app builders and estimated for Claude Code.</span>
      </footer>
    </>
  );
}
