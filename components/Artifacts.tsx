'use client';
import { useEffect, useMemo, useState } from 'react';
import hljs from 'highlight.js/lib/common';
import type { Artifact } from './data';
import RichText from './RichText';
import { shipFor } from './ships';
import { ago, useKeys, useUI } from './ui';

/** Lines in a file (none for a claude.ai link). */
export const artLines = (a: Artifact) => (a.link ? null : a.content ? a.content.replace(/\n$/, '').split('\n').length : 0);
const slug = (t: string) => t.toLowerCase().replace(/\.[a-z0-9]+$/, '').replace(/[^a-z0-9]+/g, '-').replace(/^-|-$/g, '');
/**
 * The same thing twice (the claude.ai link and the full copy from the Tugboat folder, e.g. "Lighthouse Morse"
 * and lighthouse-morse.html): keep the full copy, drop the link.
 */
export function withoutDupes(items: Artifact[]): Artifact[] {
  const files = new Set(items.filter((a) => !a.link).map((a) => `${a.session_id}:${slug(a.path.split('/').pop() ?? a.path)}`));
  return items.filter((a) => !a.link || !files.has(`${a.session_id}:${slug(a.path)}`));
}
/** What to call it: a file's name, or a claude.ai artifact's title. */
export const artName = (a: Artifact) => (a.link ? a.path : a.path.split('/').pop() || a.path);
const kindOf = (a: Artifact) => (a.link ? 'link' : /\.html?$/i.test(a.path) ? 'html' : /\.(md|markdown)$/i.test(a.path) ? 'md' : 'code');

function Ship({ a, size }: { a: Artifact; size: number }) {
  const n = artLines(a);
  const ship = shipFor(n);
  return (
    // eslint-disable-next-line @next/next/no-img-element
    <img className={`aship s-${ship.file}`} src={`/art/fleet/${ship.file}.svg`} alt="" width={size} height={Math.round(size * 0.6)}
      title={n ? `${n.toLocaleString()} lines: ${ship.name}` : ship.name} />
  );
}

/** The big button in the feed: the artifact's name and its ship. Opens it in the Artifacts tab. */
export function ArtButton({ a, onOpen, onPlay }: { a: Artifact; onOpen: (a: Artifact) => void; onPlay?: (a: Artifact) => void }) {
  const n = artLines(a);
  const btn = (
    <button className="artbtn" onClick={() => onOpen(a)}>
      <Ship a={a} size={120} />
      <span className="artbtn-txt">
        <span className="artbtn-kind">{a.link ? 'Claude artifact' : a.language && a.language !== 'plaintext' ? a.language : 'file'}{n ? ` · ${n.toLocaleString()} lines` : ''}</span>
        <span className="artbtn-name">{artName(a)}{!a.link && a.edits > 1 && /\.html?$/i.test(a.path) && <span className="artbtn-ver">v{a.edits}</span>}</span>
        <span className="artbtn-go">{a.edits > 1 ? `Updated ${a.edits} times · ` : ''}Open in Artifacts →</span>
      </span>
    </button>
  );
  if (onPlay && a.link) return <LinkPlay a={a} btn={btn} />;
  if (!onPlay || a.link || !/\.html?$/i.test(a.path)) return btn;
  return (
    <div className="artbtn-wrap">
      {btn}
      <button className="btn play artbtn-play" onClick={() => onPlay(a)} title="Play this version now and tell the captain what you find">▶ Play it</button>
    </div>
  );
}

/** A Claude artifact Tugboat only has a link to can't be played here: offer the prompt that brings the page itself
 *  aboard (saved to the Tugboat folder, it shows up in full and gets a Play button). */
const fileSlug = (name: string) => name.toLowerCase().replace(/[^a-z0-9]+/g, '-').replace(/^-|-$/g, '').slice(0, 40) || 'my-game';
function LinkPlay({ a, btn }: { a: Artifact; btn: React.ReactNode }) {
  const { modal, toast } = useUI();
  const name = artName(a);
  const prompt = `Save the full HTML of the "${name}" artifact as ${fileSlug(name)}.html in my ~/Tugboat folder, so I can play it on Tugboat. Keep it one self-contained file.`;
  const open = () => modal(<>
    <h3>Make “{name}” playable here</h3>
    <p className="note" style={{ margin: 0 }}>Tugboat only got a link to this artifact, not the page itself, so there’s nothing to run yet. Ask Claude to save a copy to your Tugboat folder: it lands here in full, with a ▶ Play button.</p>
    <pre className="linkplay-prompt">{prompt}</pre>
    <div style={{ display: 'flex', gap: 8 }}>
      <button className="btn pri" onClick={async () => { try { await navigator.clipboard.writeText(prompt); toast('Prompt copied. Paste it to Claude.'); } catch { toast('Couldn’t copy'); } modal(null); }}>Copy the prompt</button>
      <button className="btn" onClick={() => modal(null)}>Close <kbd>Esc</kbd></button>
    </div>
  </>);
  return (
    <div className="artbtn-wrap">
      {btn}
      <button className="btn artbtn-play linkplay" onClick={open} title="This artifact lives on claude.ai: here’s how to play it on Tugboat">▶ Play it here?</button>
    </div>
  );
}

const escapeHtml = (s: string) => s.replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' })[c]!);

/** Highlighted lines. Falls back to escaped plain text for unknown languages or huge files. */
function highlight(a: Artifact): string[] {
  let html: string;
  try {
    html = a.content.length < 120_000 && a.language && a.language !== 'plaintext' && hljs.getLanguage(a.language)
      ? hljs.highlight(a.content, { language: a.language, ignoreIllegals: true }).value
      : escapeHtml(a.content);
  } catch {
    html = escapeHtml(a.content);
  }
  // Split highlighted HTML into lines, re-opening spans that cross line breaks.
  const out: string[] = [];
  let open: string[] = [];
  for (const raw of html.split('\n')) {
    const line = open.join('') + raw;
    for (const m of raw.matchAll(/<span[^>]*>|<\/span>/g)) {
      if (m[0] === '</span>') open.pop();
      else open.push(m[0]);
    }
    out.push(line + '</span>'.repeat(open.length));
  }
  return out;
}

type Props = {
  items: Artifact[];
  isFresh: (id: string) => boolean;
  /** Crew: launch the open file (L). */
  onPublish?: (a: Artifact) => void;
  /** Crew: launch something made in the Claude app or claude.ai, by its share link (J). */
  onPublishLink?: () => void;
  /** Extra line under each file, e.g. which session it came from. */
  sub?: (a: Artifact) => string;
  /** Open this one (from a button in the feed). `at` changes each click, so the same one can be opened again. */
  focus?: { id: string; at: number } | null;
  empty?: string;
  /** Spotters: flag a file ("look here"). flagged() returns the flag's note line, if any. */
  onFlag?: (a: Artifact) => void;
  flagged?: (a: Artifact) => string | null;
  /** Play a page as a game (sea trial). */
  onPlay?: (a: Artifact) => void;
};

export default function Artifacts({ items, isFresh, onPublish, onPublishLink, sub, empty, onFlag, flagged, focus, onPlay }: Props) {
  const [sel, setSel] = useState<string | null>(null);
  const [showCode, setShowCode] = useState(false);
  const cur = items.find((a) => a.id === sel) ?? items[0];
  useEffect(() => { if (!sel && items[0]) setSel(items[0].id); }, [items, sel]);
  useEffect(() => { if (focus) setSel(focus.id); }, [focus]);
  const kind = cur ? kindOf(cur) : 'code';
  // Pages and notes open rendered, the way they're meant to be seen; code shows as code.
  const canRender = kind === 'html' || kind === 'md';
  const preview = canRender && !showCode;
  const isHtml = canRender;
  const setPreview = (f: (v: boolean) => boolean) => setShowCode((c) => !f(!c));
  useEffect(() => setShowCode(false), [cur?.id]);
  const lines = useMemo(() => (cur ? highlight(cur) : []), [cur?.id, cur?.content]); // eslint-disable-line react-hooks/exhaustive-deps

  const step = (d: number) => {
    if (!items.length) return;
    const i = Math.max(0, items.findIndex((a) => a.id === cur?.id));
    setSel(items[(i + d + items.length) % items.length].id);
  };
  useKeys({ ']': () => step(1), '[': () => step(-1), p: () => isHtml && setPreview((v) => !v), l: () => cur && onPublish?.(cur), j: () => onPublishLink?.() }, [items, cur?.id, isHtml, onPublish, onPublishLink]);

  if (!items.length) {
    return (
      <div className="empty">
        <h2>No artifacts yet</h2>
        <p>{empty ?? 'Files Claude writes or edits on this leg show up here as it works.'}</p>
        {onPublishLink && <button className="btn" onClick={onPublishLink}>Launch a claude.ai artifact by link <kbd>J</kbd></button>}
      </div>
    );
  }
  return (
    <div className="arts">
      <div className="alist" role="listbox" aria-label="Files">
        {items.map((a) => (
          <button key={a.id} role="option" aria-selected={a.id === cur?.id} onClick={() => setSel(a.id)}>
            <span className="arow"><Ship a={a} size={112} /><span className={`path ${isFresh(a.id) ? 'fresh' : ''}`}>{artName(a)}</span></span>
            {sub && <span className="lbl asub">{sub(a)}</span>}
            {flagged?.(a) && <span className="lbl aflag">⚑ {flagged(a)}</span>}
            <span className="lbl">{a.edits > 1 ? `${a.edits} edits` : 'new'} · {ago(a.updated_at)}{a.last_prompt_n ? ` · after #${String(a.last_prompt_n).padStart(2, '0')}` : ''}</span>
          </button>
        ))}
        {onPublishLink && (
          <button className="alink" onClick={onPublishLink}>
            <span className="path">+ Launch a claude.ai artifact</span>
            <span className="lbl">Made in the Claude app? Paste its share link. <kbd>J</kbd></span>
          </button>
        )}
      </div>
      {cur && (
        <div className="aview">
          <div className="ahead">
            <span className="mono" style={{ fontSize: 13 }}>{cur.link ? artName(cur) : cur.path}</span>
            <span style={{ display: 'flex', gap: 8, alignItems: 'center' }}>
              <span className="lbl">{cur.link ? 'On claude.ai' : `${(artLines(cur) ?? 0).toLocaleString()} lines · ${(cur.bytes / 1024).toFixed(1)} KB`} · <kbd>[</kbd> <kbd>]</kbd> artifacts</span>
              {isHtml && (
                <button className="btn sm" onClick={() => setPreview((v) => !v)}>{preview ? 'Show code' : kind === 'md' ? 'Show formatted' : 'Show page'} <kbd>P</kbd></button>
              )}
              {onPlay && kind === 'html' && <button className="btn sm play" onClick={() => onPlay(cur)} data-key="y">▶ Play <kbd>Y</kbd></button>}
              {onFlag && <button className="btn sm" onClick={() => onFlag(cur)} data-key="q">{flagged?.(cur) ? 'Clear flag' : '⚑ Flag'} <kbd>Q</kbd></button>}
              {onPublish && <button className="btn sm pri" onClick={() => onPublish(cur)}>Launch <kbd>L</kbd></button>}
            </span>
          </div>
          {cur.link ? (
            // Made on claude.ai: its contents stay there, so this is a door to it, not a copy.
            <div className="alinkview">
              <Ship a={cur} size={220} />
              <h2>{artName(cur)}</h2>
              <p>Made in the Claude app. Its contents live on claude.ai, so open it there to see it in full.
                If it isn’t shared yet, only its maker can open it.</p>
              <a className="btn pri" href={cur.link} target="_blank" rel="noopener noreferrer" data-key="Enter">Open on claude.ai ↗ <kbd>⏎</kbd></a>
              <span className="lbl">{ago(cur.updated_at)}{cur.last_prompt_n ? ` · after #${String(cur.last_prompt_n).padStart(2, '0')}` : ''}</span>
            </div>
          ) : preview && kind === 'html' ? (
            // Sandboxed: it runs and you can use it (type, press buttons, submit its forms), but it can't reach
            // Tugboat, your sign-in, cookies or the page around it.
            <iframe className="preview" title={`Preview of ${cur.path}`} sandbox="allow-scripts allow-forms allow-modals allow-pointer-lock" srcDoc={cur.content} />
          ) : preview && kind === 'md' ? (
            <div className="amd rich"><RichText text={cur.content} /></div>
          ) : (
            <pre className="code hljs">
              {lines.map((l, i) => <span key={i} className="ln" dangerouslySetInnerHTML={{ __html: l || ' ' }} />)}
            </pre>
          )}
        </div>
      )}
    </div>
  );
}
