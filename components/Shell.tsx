'use client';
import MyLane from './MyLane';
import UpdateBanner from './UpdateBanner';
import Link from 'next/link';
import { usePathname, useRouter } from 'next/navigation';
import { useEffect, useState, type ReactNode } from 'react';
import { sb, configured } from '@/lib/supabase';
import CrowsNest, { NudgeInbox } from './CrowsNest';
import ShipsBell from './ShipsBell';
import { OnAir } from './TugIntro';
import { isMuted, onMute, setMuted } from './sound';
import { Avatar, useKeys, useMe, useUI, guestBlocked, signInHref } from './ui';

const NAV = [
  { href: '/', label: 'Explore', key: '1' },
  { href: '/harbors', label: 'Harbors', key: '2' },
  { href: '/build', label: 'Build', key: '3' },
];

const HINTS: Record<string, [string, string][]> = {
  explore: [['← →', 'browse voyages'], ['Enter', 'watch'], ['P / R', 'popular or recent artifacts'], ['?', 'all shortcuts']],
  watch: [['N', 'next voyage'], ['F', 'feed'], ['A', 'vessels'], ['/', 'chat'], ['S', 'suggest'], ['H', 'listen along'], ['Esc', 'back to Explore'], ['?', 'all shortcuts']],
  build: [['U', 'use newest suggestion'], ['A', 'artifacts, then L to launch'], ['E', 'cast off'], ['F', 'feed'], ['?', 'all shortcuts']],
  voyage: [['G', 'attach your tug'], ['H', 'pass the towline'], ['E', 'cast off'], ['J', 'join the crew'], ['O', 'spotter seat'], ['Y', 'nudge'], ['L', 'the ship’s roles'], ['+', 'invite'], ['.', 'set the mission'], ['W', 'log & to-dos'], ['X', 'fork it'], ['R', 'replay'], ['K', 'crow’s nest']],
  swarm: [['a–z', 'open a Harbor'], ['N', 'start a Harbor'], ['?', 'all shortcuts']],
  other: [['1', 'explore'], ['2', 'crews'], ['3', 'build'], ['4', 'you'], ['K', 'crow’s nest'], ['?', 'all shortcuts']],
};

export const SHORTCUTS: [string, string][] = [
  ['1 2 3 4', 'Explore, Harbors, Build, your profile'],
  ['← → / Enter', 'Explore: browse who’s on deck, watch one'],
  ['G / H / J / X / R', 'On a Voyage: attach your tug, pass it, join the crew, fork it, replay'],
  ['N or →', 'Watching a leg: next Voyage on the water'],
  ['F / A', 'Feed or Artifacts'],
  ['[ / ]', 'Previous or next file'],
  ['P', 'Preview an HTML artifact'],
  ['L', 'Launch the open file (Shipyard tab, your leg)'],
  ['J', 'Launch a claude.ai artifact by link (Shipyard tab)'],
  ['/', 'Jump to chat'],
  ['S', 'Suggest a prompt (watching a leg) · Star (on an artifact)'],
  ['F', 'Follow (on a profile)'],
  ['a–z / N', 'Harbors: open one, or start a new one'],
  ['I', 'Invite someone (on a Harbor)'],
  ['E', 'Edit your profile'],
  ['Enter / Esc', 'Send message / leave the box or go back'],
  ['U', 'Use newest suggestion (while you’re on the line)'],
  ['E', 'Cast off: stop streaming (Build)'],
  ['K or ⌘K', 'Crow’s Nest: the lookout (H horizon, C Captain’s chart)'],
  ['O / Y', 'On a Voyage: take the spotter seat / nudge whoever’s on the line'],
  ['M', 'Sound on or off'],
  ['H', 'Listen along: play the helmsman’s Spotify song in yours (needs the Mac helper)'],
  ['⌃⌥L / ⌃⌥D', 'Mac helper: attach your tug or stop streaming / go dark'],
  ['?', 'This list'],
];

export function Brand() {
  // The pixel tug: an original drawing (public/art/tug.svg), always shown at whole-pixel scale.
  // eslint-disable-next-line @next/next/no-img-element
  return <img className="tug" src="/art/tug.svg" width={32} height={24} alt="" />;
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

  const [nest, setNest] = useState(false);
  // ⌘K / Ctrl-K opens the Crow's Nest even while typing; plain K works anywhere else.
  useEffect(() => {
    const onKey = (e: KeyboardEvent) => {
      if ((e.metaKey || e.ctrlKey) && (e.key === 'k' || e.key === 'K')) { e.preventDefault(); setNest((x) => !x); }
    };
    window.addEventListener('keydown', onKey);
    return () => window.removeEventListener('keydown', onKey);
  }, []);
  // Build (3): if you're on the line right now, straight to that Voyage; otherwise the Build page.
  const goBuild = async () => {
    if (configured && me) {
      const { data } = await sb().from('sessions').select('build_id').eq('builder_id', me.id).eq('live', true).not('build_id', 'is', null)
        .order('started_at', { ascending: false }).limit(1).maybeSingle();
      if (data?.build_id) return router.push(`/v/${data.build_id}`);
    }
    router.push('/build');
  };
  useKeys(
    { k: () => (guestBlocked('use the Crow’s Nest') ? undefined : setNest(true)), m: () => setMuted(!isMuted()), '1': () => router.push('/'), '2': () => router.push('/harbors'), '3': goBuild, '4': () => (me?.guest ? guestBlocked('have a profile') : me?.handle && router.push(`/u/${me.handle}`)), '?': help },
    [router, me?.handle, me?.id],
  );

  if (bare) return <>{children}</>;
  const area = path === '/' ? 'explore' : path.startsWith('/s/') ? 'watch' : path.startsWith('/build') ? 'build' : path.startsWith('/v/') ? 'voyage' : path.startsWith('/harbors') ? 'swarm' : 'other';
  const current = (href: string) => (href === '/' ? path === '/' || path.startsWith('/s/') || path.startsWith('/a/') : path.startsWith(href));
  const mine = !!me?.handle && path === `/u/${me.handle}`;

  return (
    <>
      <header className="top">
        <Link className="brand" href="/"><Brand />Tugboat</Link>
        <nav className="tabs" aria-label="Views">
          {NAV.map((n) => (
            <Link key={n.href} href={n.href} aria-current={current(n.href) ? 'page' : undefined}
              onClick={n.href === '/build' ? (e) => { if (e.metaKey || e.ctrlKey) return; e.preventDefault(); goBuild(); } : undefined}>
              {n.label} <kbd>{n.key}</kbd>
            </Link>
          ))}
        </nav>
        <div className="me">
          {!me?.guest && <OnAir />}
          <Link className="nestbtn chand" href="/shop" title="The Chandlery: the harbor store">⚓ Chandlery</Link>
          {me?.guest && <a className="btn pri sm guest-signin" href={signInHref()} title="Looking around is free. Sign in to build, join crews and chat.">Sign in</a>}
          {me && !me.guest && <button className="nestbtn" onClick={() => setNest(true)} title="Crow’s Nest: the lookout (K)">🔭 Crow’s Nest <kbd>K</kbd></button>}
          {me?.handle && !me.guest && (
            <Link className="you" href={`/u/${me.handle}`} aria-current={mine ? 'page' : undefined} title="Your profile (4)">
              <Avatar p={{ name: me.name, handle: me.handle, avatar: me.avatar }} size={28} /><span>{me.name}</span> <kbd>4</kbd>
            </Link>
          )}
          {configured && me && !me.guest && (
            <button onClick={async () => { await sb().auth.signOut(); router.push('/login'); }}>Sign out</button>
          )}
        </div>
      </header>
      {children}
      <MyLane />
      <UpdateBanner />
      {nest && <CrowsNest close={() => setNest(false)} />}
      <ShipsBell />
      <NudgeInbox />
      <footer className="foot">
        {HINTS[area].map(([k, t]) => (
          <span key={k}><kbd>{k}</kbd> {t}</span>
        ))}
        <button className="soundbtn" onClick={() => setMuted(!mutedNow)} aria-pressed={!mutedNow}><kbd>M</kbd> sound {mutedNow ? 'off' : 'on'}</button>
        <span style={{ marginLeft: 'auto' }}>Everything streams live, scrubbed before it leaves the helmsman’s Mac.</span>
      </footer>
    </>
  );
}
