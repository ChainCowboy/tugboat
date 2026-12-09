'use client';
import Link from 'next/link';
import { usePathname, useRouter } from 'next/navigation';
import { useEffect, useState, type ReactNode } from 'react';
import { sb, configured } from '@/lib/supabase';
import { isMuted, onMute, setMuted } from './sound';
import { Avatar, useKeys, useMe, useUI } from './ui';

const NAV = [
  { href: '/', label: 'Explore', key: '1' },
  { href: '/swarm', label: 'Swarm', key: '2' },
  { href: '/build', label: 'Build', key: '3' },
];

const HINTS: Record<string, [string, string][]> = {
  explore: [['← →', 'browse streams'], ['Enter', 'drop in'], ['P / R', 'popular or recent artifacts'], ['?', 'all shortcuts']],
  watch: [['N', 'next build'], ['F', 'feed'], ['A', 'artifacts'], ['/', 'chat'], ['S', 'suggest'], ['H', 'listen along'], ['Esc', 'back to Explore'], ['?', 'all shortcuts']],
  build: [['U', 'use newest suggestion'], ['A', 'artifacts, then L to publish'], ['E', 'end session'], ['F', 'feed'], ['?', 'all shortcuts']],
  swarm: [['a–z', 'open a Swarm'], ['N', 'start a Swarm'], ['?', 'all shortcuts']],
  other: [['1', 'explore'], ['2', 'swarm'], ['3', 'build'], ['4', 'you'], ['?', 'all shortcuts']],
};

export const SHORTCUTS: [string, string][] = [
  ['1 2 3 4', 'Explore, Swarm, Build, your profile'],
  ['← → / Enter', 'Explore: browse live streams, drop into one'],
  ['N or →', 'In a stream: next live build'],
  ['F / A', 'Feed or Artifacts'],
  ['[ / ]', 'Previous or next file'],
  ['P', 'Preview an HTML artifact'],
  ['L', 'Publish the open file (Artifacts tab, your session)'],
  ['J', 'Publish a claude.ai artifact by link (Artifacts tab)'],
  ['/', 'Jump to chat'],
  ['S', 'Suggest a prompt (in a stream) · Star (on an artifact)'],
  ['F', 'Follow (on a profile)'],
  ['a–z / N', 'Swarms: open one, or start a new one'],
  ['I', 'Invite someone (on a Swarm)'],
  ['E', 'Edit your profile'],
  ['Enter / Esc', 'Send message / leave the box or go back'],
  ['U', 'Use newest suggestion (Build)'],
  ['E', 'End your session (Build)'],
  ['M', 'Sound on or off'],
  ['H', 'Listen along: play the builder’s Spotify song in yours (needs the Mac helper)'],
  ['⌃⌥L / ⌃⌥D', 'Mac helper: go live or end / go dark'],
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
  const [mutedNow, setMutedNow] = useState(false);
  useEffect(() => { setMutedNow(isMuted()); return onMute(setMutedNow); }, []);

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

  useKeys(
    { m: () => setMuted(!isMuted()), '1': () => router.push('/'), '2': () => router.push('/swarm'), '3': () => router.push('/build'), '4': () => me?.handle && router.push(`/u/${me.handle}`), '?': help },
    [router, me?.handle],
  );

  if (bare) return <>{children}</>;
  const area = path === '/' ? 'explore' : path.startsWith('/s/') ? 'watch' : path.startsWith('/build') ? 'build' : path.startsWith('/swarm') ? 'swarm' : 'other';
  const current = (href: string) => (href === '/' ? path === '/' || path.startsWith('/s/') || path.startsWith('/a/') : path.startsWith(href));
  const mine = !!me?.handle && path === `/u/${me.handle}`;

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
          {me?.handle && (
            <Link className="you" href={`/u/${me.handle}`} aria-current={mine ? 'page' : undefined} title="Your profile (4)">
              <Avatar p={{ name: me.name, handle: me.handle, avatar: me.avatar }} size={28} /><span>{me.name}</span> <kbd>4</kbd>
            </Link>
          )}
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
        <button className="soundbtn" onClick={() => setMuted(!mutedNow)} aria-pressed={!mutedNow}><kbd>M</kbd> sound {mutedNow ? 'off' : 'on'}</button>
        <span style={{ marginLeft: 'auto' }}>Everything streams live, scrubbed before it leaves the builder's Mac.</span>
      </footer>
    </>
  );
}
