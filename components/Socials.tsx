'use client';
/** A builder's GitHub, X and website, with their public GitHub numbers, and the "show it off on GitHub" snippets. */
import { useEffect, useState } from 'react';
import { useUI } from './ui';

const GH = 'M12 .5a12 12 0 0 0-3.8 23.4c.6.1.8-.3.8-.6v-2c-3.3.7-4-1.6-4-1.6-.6-1.4-1.4-1.8-1.4-1.8-1.1-.7.1-.7.1-.7 1.2.1 1.9 1.3 1.9 1.3 1.1 1.8 2.8 1.3 3.5 1 .1-.8.4-1.3.8-1.6-2.7-.3-5.5-1.3-5.5-6 0-1.3.5-2.4 1.2-3.2-.1-.3-.5-1.5.1-3.2 0 0 1-.3 3.3 1.2a11.5 11.5 0 0 1 6 0C17.3 4.7 18.3 5 18.3 5c.7 1.7.2 2.9.1 3.2.8.8 1.2 1.9 1.2 3.2 0 4.7-2.8 5.7-5.5 6 .4.4.8 1.1.8 2.2v3.3c0 .3.2.7.8.6A12 12 0 0 0 12 .5Z';
const X = 'M18.9 2H22l-6.8 7.8L23 22h-6.2l-4.9-6.4L6.3 22H3.2l7.3-8.3L1 2h6.3l4.4 5.8L18.9 2Zm-1.1 18h1.7L6.3 3.9H4.5L17.8 20Z';
const Icon = ({ d }: { d: string }) => <svg width="15" height="15" viewBox="0 0 24 24" fill="currentColor" aria-hidden><path d={d} /></svg>;

export function SocialLinks({ github, x, website }: { github: string | null; x: string | null; website: string | null }) {
  const [gh, setGh] = useState<{ public_repos: number; followers: number } | null>(null);
  useEffect(() => {
    if (!github) return;
    fetch(`https://api.github.com/users/${encodeURIComponent(github)}`).then((r) => (r.ok ? r.json() : null)).then((d) => d && setGh({ public_repos: d.public_repos, followers: d.followers })).catch(() => {});
  }, [github]);
  if (!github && !x && !website) return null;
  return (
    <div className="socials">
      {github && <a href={`https://github.com/${github}`} target="_blank" rel="noopener noreferrer" className="soc"><Icon d={GH} /> {github}{gh && <span className="lbl"> · {gh.public_repos} repos · {gh.followers} followers</span>}</a>}
      {x && <a href={`https://x.com/${x}`} target="_blank" rel="noopener noreferrer" className="soc"><Icon d={X} /> @{x}</a>}
      {website && <a href={website} target="_blank" rel="noopener noreferrer" className="soc">🔗 {website.replace(/^https:\/\//, '').replace(/\/$/, '')}</a>}
    </div>
  );
}

function Snippet({ label, code }: { label: string; code: string }) {
  const { toast } = useUI();
  return (
    <div className="snip">
      <span className="snip-head">
        <span className="lbl">{label}</span>
        <button className="btn sm" onClick={async () => { try { await navigator.clipboard.writeText(code); toast('Copied. Paste it into your README.'); } catch { toast('Couldn’t copy'); } }}>Copy</button>
      </span>
      <code>{code}</code>
    </div>
  );
}

/** On your own profile: the README card, ready to paste into your GitHub profile. */
export function ShowOffOnGitHub({ handle, github }: { handle: string; github: string | null }) {
  const origin = typeof window === 'undefined' ? 'https://tugboat-topaz.vercel.app' : window.location.origin;
  const md = `[![${handle} on Tugboat](${origin}/api/card/${handle}.svg)](${origin}/u/${handle})`;
  return (
    <section className="showoff">
      <div className="band-row"><h2 className="band-h" data-flag="follow">Show it off on GitHub</h2>
        <span className="lbl">Your launched games, live, on your GitHub profile. It updates as people play.</span></div>
      <div className="showoff-body">
        {/* eslint-disable-next-line @next/next/no-img-element */}
        <img src={`/api/card/${handle}.svg`} alt={`${handle} on Tugboat`} width={495} height={165} className="showoff-card" />
        <div className="showoff-steps">
          <ol>
            <li>Open your profile README on GitHub{github ? <> (<a className="rt-link" href={`https://github.com/${github}/${github}`} target="_blank" rel="noopener noreferrer">{github}/{github}</a>)</> : <> (a repo named after your username)</>}.</li>
            <li>Paste this anywhere in it:</li>
          </ol>
          <Snippet label="Markdown" code={md} />
        </div>
      </div>
    </section>
  );
}

/** On a launched game: a "Play on Tugboat" badge for its repo. */
export function RepoBadge({ id }: { id: string }) {
  const origin = typeof window === 'undefined' ? 'https://tugboat-topaz.vercel.app' : window.location.origin;
  const md = `[![Play on Tugboat](${origin}/api/badge/${id}.svg)](${origin}/play/p/${id})`;
  return (
    <section className="showoff">
      <div className="band-row"><h2 className="band-h" data-flag="follow">Put it on GitHub</h2><span className="lbl">A live badge for your game’s repo: one click and people are playing.</span></div>
      {/* eslint-disable-next-line @next/next/no-img-element */}
      <img src={`/api/badge/${id}.svg`} alt="Play on Tugboat" height={20} style={{ alignSelf: 'flex-start' }} />
      <Snippet label="Markdown for your README" code={md} />
    </section>
  );
}
