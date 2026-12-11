'use client';
import { useEffect, useState } from 'react';

const MINE = process.env.NEXT_PUBLIC_BUILD;

/**
 * "A new version of Tugboat is ready": shown when a newer build goes live while this page is open.
 * Checks every two minutes and whenever you come back to the tab. Never reloads on its own (you might be mid-game).
 */
export default function UpdateBanner() {
  const [newer, setNewer] = useState(false);
  const [hidden, setHidden] = useState(false);
  useEffect(() => {
    if (!MINE || MINE.startsWith('local-')) return;
    let stop = false;
    const check = async () => {
      if (stop || document.visibilityState !== 'visible') return;
      try {
        const r = await fetch('/api/version', { cache: 'no-store' });
        const { build } = (await r.json()) as { build: string | null };
        if (build && build !== MINE) { setNewer(true); stop = true; }
      } catch { /* offline: try again later */ }
    };
    const t = setInterval(check, 120_000);
    document.addEventListener('visibilitychange', check);
    const first = setTimeout(check, 15_000);
    return () => { stop = true; clearInterval(t); clearTimeout(first); document.removeEventListener('visibilitychange', check); };
  }, []);
  if (!newer || hidden) return null;
  return (
    <div className="update-banner" role="status">
      <span>⚓ A new version of Tugboat is ready.</span>
      <button className="btn sm pri" onClick={() => location.reload()}>Refresh</button>
      <button className="btn sm ghost" onClick={() => setHidden(true)} aria-label="Later">Later</button>
    </div>
  );
}
