'use client';
import { useEffect, useMemo, useState } from 'react';
import hljs from 'highlight.js/lib/common';
import type { Artifact } from './data';
import { ago, useKeys } from './ui';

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
  /** Builder only: publish the open file (L). */
  onPublish?: (a: Artifact) => void;
  /** Builder only: publish something made in the Claude app or claude.ai, by its share link (J). */
  onPublishLink?: () => void;
  /** Extra line under each file, e.g. which session it came from. */
  sub?: (a: Artifact) => string;
  empty?: string;
  /** Spotters: flag a file ("look here"). flagged() returns the flag's note line, if any. */
  onFlag?: (a: Artifact) => void;
  flagged?: (a: Artifact) => string | null;
};

export default function Artifacts({ items, isFresh, onPublish, onPublishLink, sub, empty, onFlag, flagged }: Props) {
  const [sel, setSel] = useState<string | null>(null);
  const [preview, setPreview] = useState(false);
  const cur = items.find((a) => a.id === sel) ?? items[0];
  useEffect(() => { if (!sel && items[0]) setSel(items[0].id); }, [items, sel]);
  const isHtml = !!cur && /\.html?$/i.test(cur.path);
  useEffect(() => setPreview(false), [cur?.id]);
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
        <p>{empty ?? 'Files Claude writes or edits in this session show up here as it works.'}</p>
        {onPublishLink && <button className="btn" onClick={onPublishLink}>Publish a claude.ai artifact by link <kbd>J</kbd></button>}
      </div>
    );
  }
  return (
    <div className="arts">
      <div className="alist" role="listbox" aria-label="Files">
        {items.map((a) => (
          <button key={a.id} role="option" aria-selected={a.id === cur?.id} onClick={() => setSel(a.id)}>
            <span className={`path ${isFresh(a.id) ? 'fresh' : ''}`}>{a.path}</span>
            {sub && <span className="lbl asub">{sub(a)}</span>}
            {flagged?.(a) && <span className="lbl aflag">⚑ {flagged(a)}</span>}
            <span className="lbl">{a.edits > 1 ? `${a.edits} edits` : 'new'} · {ago(a.updated_at)}{a.last_prompt_n ? ` · after #${String(a.last_prompt_n).padStart(2, '0')}` : ''}</span>
          </button>
        ))}
        {onPublishLink && (
          <button className="alink" onClick={onPublishLink}>
            <span className="path">+ Publish a claude.ai artifact</span>
            <span className="lbl">Made in the Claude app? Paste its share link. <kbd>J</kbd></span>
          </button>
        )}
      </div>
      {cur && (
        <div className="aview">
          <div className="ahead">
            <span className="mono" style={{ fontSize: 13 }}>{cur.path}</span>
            <span style={{ display: 'flex', gap: 8, alignItems: 'center' }}>
              <span className="lbl">{(cur.bytes / 1024).toFixed(1)} KB · <kbd>[</kbd> <kbd>]</kbd> files</span>
              {isHtml && (
                <button className="btn sm" onClick={() => setPreview((v) => !v)}>{preview ? 'Code' : 'Preview'} <kbd>P</kbd></button>
              )}
              {onFlag && <button className="btn sm" onClick={() => onFlag(cur)}>{flagged?.(cur) ? 'Clear flag' : '⚑ Flag'}</button>}
              {onPublish && <button className="btn sm pri" onClick={() => onPublish(cur)}>Publish <kbd>L</kbd></button>}
            </span>
          </div>
          {preview && isHtml ? (
            // Sandboxed: scripts may run but cannot reach Tugboat, cookies or the page around it.
            <iframe className="preview" title={`Preview of ${cur.path}`} sandbox="allow-scripts" srcDoc={cur.content} />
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
