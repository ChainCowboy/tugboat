'use client';
/**
 * Claude's replies, typeset like a good page: it reads Markdown the way the Claude app does, plus a few things
 * only Tugboat shows (Claude Code's tool steps, the privacy filter's redactions, file paths).
 *
 *   paragraphs           lines that belong together are joined (a single line break is a soft break)
 *   headings             # to ####
 *   lists                -, *, •, 1. and nested by indent; [ ] / [x] task items
 *   tables               | a | b | with a --- row
 *   quotes, rules        > text, ---
 *   code                 ```fenced``` blocks (highlighted, language label, Copy), `inline`
 *   inline               **bold**, *italic*, ~~strike~~, [links](https://…), bare https links, file paths
 *   Claude Code steps    ● Read(src/app.ts) / ⏺ Bash(npm test), success ✓ and error lines
 *   redactions           [REDACTED:kind] and ▒▒▒, shown as a small dark tag naming what was hidden
 *
 * Everything is built as React elements (no raw HTML), except highlight.js output, which escapes its input.
 */
import { Fragment, useState, type ReactNode } from 'react';
import hljs from 'highlight.js/lib/common';

const REDACTION_NAMES: Record<string, string> = {
  'anthropic-key': 'API key', 'openai-key': 'API key', 'aws-access-key': 'AWS key', 'aws-secret-key': 'AWS secret',
  'github-token': 'GitHub token', 'gitlab-token': 'GitLab token', 'slack-token': 'Slack token', 'stripe-key': 'Stripe key',
  jwt: 'token', 'bearer-token': 'token', 'basic-auth': 'password', 'url-password': 'password', 'secret-assignment': 'secret',
  'private-key': 'private key', 'high-entropy': 'secret', email: 'email', phone: 'phone', 'credit-card': 'card number',
  ssn: 'SSN', 'ip-address': 'IP address', denylist: 'hidden word', secret: 'secret',
};

// Inline pieces, in priority order. Each alternative is one capture group.
const INLINE = new RegExp(
  [
    '(\\[REDACTED:[a-z0-9-]+\\])', // 1 redaction
    '(▒▒▒)', // 2 live mask
    '(`[^`\\n]+`)', // 3 inline code
    '(\\[[^\\]\\n]+\\]\\(https:\\/\\/[^\\s)]+\\))', // 4 markdown link (https only)
    '(https:\\/\\/[^\\s)<>"\']+[^\\s)<>"\'.,;:!?])', // 5 bare link
    '(\\*\\*[^*\\n]+\\*\\*|__[^_\\n]+__)', // 6 bold
    '((?<![\\w*])\\*(?!\\s)[^*\\n]+?(?<!\\s)\\*(?![\\w*])|(?<![\\w_])_(?!\\s)[^_\\n]+?(?<!\\s)_(?![\\w_]))', // 7 italic
    '(~~[^~\\n]+~~)', // 8 strikethrough
    '((?:\\.{0,2}\\/)?(?:[\\w@.-]+\\/)+[\\w.-]+\\.[a-z0-9]{1,6}\\b|\\b[\\w-]+\\.(?:html?|css|jsx?|tsx?|mjs|py|rb|go|rs|java|swift|kt|sql|json|ya?ml|toml|md|sh|txt|csv)\\b)', // 9 file path
  ].join('|'),
  'gi',
);

function Redacted({ kind }: { kind: string }) {
  const label = REDACTION_NAMES[kind] ?? kind.replace(/-/g, ' ');
  return <span className="rt-redact" title={`Hidden by the privacy filter: ${label}`}>{label} hidden</span>;
}

export function Inline({ text }: { text: string }) {
  const out: ReactNode[] = [];
  let last = 0;
  let i = 0;
  for (const m of text.matchAll(INLINE)) {
    const at = m.index ?? 0;
    if (at > last) out.push(text.slice(last, at));
    const k = i++;
    if (m[1]) out.push(<Redacted key={k} kind={m[1].slice(10, -1)} />);
    else if (m[2]) out.push(<span key={k} className="rt-redact" title="Hidden while still being typed">…</span>);
    else if (m[3]) out.push(<code key={k} className="rt-code">{m[3].slice(1, -1)}</code>);
    else if (m[4]) {
      const mm = m[4].match(/^\[([^\]]+)\]\((.+)\)$/)!;
      out.push(<a key={k} className="rt-link" href={mm[2]} target="_blank" rel="noopener noreferrer">{mm[1]}</a>);
    } else if (m[5]) out.push(<a key={k} className="rt-link" href={m[5]} target="_blank" rel="noopener noreferrer">{m[5].replace(/^https:\/\//, '')}</a>);
    else if (m[6]) out.push(<strong key={k}><Inline text={m[6].slice(2, -2)} /></strong>);
    else if (m[7]) out.push(<em key={k}>{m[7].slice(1, -1)}</em>);
    else if (m[8]) out.push(<s key={k}>{m[8].slice(2, -2)}</s>);
    else if (m[9]) out.push(<span key={k} className="rt-path">{m[9]}</span>);
    last = at + m[0].length;
  }
  if (last < text.length) out.push(text.slice(last));
  return <>{out}</>;
}

function CodeBlock({ lang, code }: { lang: string; code: string }) {
  const [copied, setCopied] = useState(false);
  let html: string | null = null;
  const language = lang && hljs.getLanguage(lang) ? lang : null;
  try {
    if (code.length < 60_000) html = language ? hljs.highlight(code, { language, ignoreIllegals: true }).value : hljs.highlightAuto(code).value;
  } catch {
    html = null;
  }
  const diff = lang === 'diff' || (!language && code.split('\n').filter((l) => /^[+-](?![+-])/.test(l)).length >= 2);
  const copy = async () => {
    try { await navigator.clipboard.writeText(code); setCopied(true); setTimeout(() => setCopied(false), 1500); } catch { /* ignore */ }
  };
  const lines = code.split('\n').length;
  return (
    <figure className="rt-block">
      <figcaption>
        <span>{lang || (diff ? 'diff' : 'code')}</span>
        <span className="rt-block-meta">{lines} {lines === 1 ? 'line' : 'lines'}</span>
        <button type="button" onClick={copy}>{copied ? 'Copied' : 'Copy'}</button>
      </figcaption>
      {diff ? (
        <pre className="hljs">
          {code.split('\n').map((l, i) => (
            <span key={i} className={/^\+(?!\+)/.test(l) ? 'rt-add' : /^-(?!-)/.test(l) ? 'rt-del' : undefined}>{l}{'\n'}</span>
          ))}
        </pre>
      ) : html !== null ? (
        <pre className="hljs" dangerouslySetInnerHTML={{ __html: html }} />
      ) : (
        <pre className="hljs">{code}</pre>
      )}
    </figure>
  );
}

const TOOL = /^\s*[●⏺]\s*([A-Z][A-Za-z]+)\((.*)\)\s*$/;
const TOOL_PLAIN = /^\s*[●⏺]\s+(.*)$/;
const TOOL_RESULT = /^\s*⎿\s*(.*)$/;
const SUCCESS = /^\s*(✓|✔|✅)/;
const ERROR = /^\s*(✗|✘|❌)|^\s*(error|failed|failure|exception|traceback|fatal)\b[:\s]/i;
const WARN = /^\s*(⚠️?|warning:)/i;
const HEADING = /^\s{0,3}(#{1,4})\s+(.*?)\s*#*\s*$/;
const BULLET = /^(\s*)([-*+•]|\d+[.)])\s+(.*)$/;
const QUOTE = /^\s*>\s?(.*)$/;
const RULE = /^\s*([-*_])(\s*\1){2,}\s*$/;
const TABLE_ROW = /^\s*\|.*\|\s*$/;
const TABLE_SEP = /^\s*\|?\s*:?-{2,}:?\s*(\|\s*:?-{2,}:?\s*)*\|?\s*$/;
const DIFF_STAT = /^\s*\+\d+(\s+[−-]\d+)?\s*$/;
const FENCE = /^\s*(```+|~~~+)\s*([\w+#.-]*)/;

type Item = { text: string; depth: number; ordered: boolean; start: number; check: null | boolean; children: Item[] };

function ListView({ items, ordered, start }: { items: Item[]; ordered: boolean; start: number }) {
  const lis = items.map((it, i) => (
    <li key={i} className={it.check !== null ? 'rt-task' : undefined}>
      {it.check !== null && <span className={`rt-check ${it.check ? 'on' : ''}`} aria-label={it.check ? 'done' : 'not done'}>{it.check ? '✓' : ''}</span>}
      <Inline text={it.text} />
      {it.children.length > 0 && <ListView items={it.children} ordered={it.children[0].ordered} start={it.children[0].start} />}
    </li>
  ));
  return ordered ? <ol className="rt-list" start={start !== 1 ? start : undefined}>{lis}</ol> : <ul className="rt-list">{lis}</ul>;
}

function splitRow(line: string) {
  return line.trim().replace(/^\|/, '').replace(/\|$/, '').split('|').map((c) => c.trim());
}

/** Text from Claude, typeset. */
export default function RichText({ text }: { text: string }) {
  const lines = text.replace(/\r\n/g, '\n').split('\n');
  const out: ReactNode[] = [];
  const push = (n: ReactNode) => out.push(<Fragment key={out.length}>{n}</Fragment>);
  let para: string[] = [];
  const flushPara = () => {
    if (!para.length) return;
    // Soft line breaks become spaces, as in Markdown.
    const joined = para.map((l) => l.trim()).join(' ').replace(/\s+([,.;:!?)])/g, '$1');
    const cls = SUCCESS.test(joined) ? 'rt-ok' : ERROR.test(joined) ? 'rt-err' : WARN.test(joined) ? 'rt-warn' : 'rt-p';
    push(<p className={cls}><Inline text={joined} /></p>);
    para = [];
  };

  for (let i = 0; i < lines.length; i++) {
    const line = lines[i];

    const fence = line.match(FENCE);
    if (fence) {
      flushPara();
      const body: string[] = [];
      const close = new RegExp(`^\\s*${fence[1][0] === '`' ? '`' : '~'}{${fence[1].length},}\\s*$`);
      i++;
      while (i < lines.length && !close.test(lines[i])) body.push(lines[i++]);
      push(<CodeBlock lang={fence[2].toLowerCase()} code={body.join('\n')} />);
      continue;
    }

    if (!line.trim()) { flushPara(); continue; }

    const h = line.match(HEADING);
    if (h) { flushPara(); const L = h[1].length; push(<div className={`rt-h rt-h${L}`} role="heading" aria-level={L + 2}><Inline text={h[2]} /></div>); continue; }

    if (RULE.test(line) && !para.length) { push(<hr className="rt-hr" />); continue; }

    if (TABLE_ROW.test(line) && i + 1 < lines.length && TABLE_SEP.test(lines[i + 1])) {
      flushPara();
      const head = splitRow(line);
      const aligns = splitRow(lines[i + 1]).map((c) => (/^:-+:$/.test(c) ? 'center' : /-+:$/.test(c) ? 'right' : undefined));
      const rows: string[][] = [];
      i += 2;
      while (i < lines.length && TABLE_ROW.test(lines[i])) rows.push(splitRow(lines[i++]));
      i--;
      push(
        <div className="rt-table-wrap">
          <table className="rt-table">
            <thead><tr>{head.map((c, k) => <th key={k} style={{ textAlign: aligns[k] }}><Inline text={c} /></th>)}</tr></thead>
            <tbody>{rows.map((r, j) => <tr key={j}>{head.map((_, k) => <td key={k} style={{ textAlign: aligns[k] }}><Inline text={r[k] ?? ''} /></td>)}</tr>)}</tbody>
          </table>
        </div>,
      );
      continue;
    }

    const b = line.match(BULLET);
    if (b && !TOOL.test(line) && !TOOL_PLAIN.test(line)) {
      flushPara();
      // Gather the whole list (with nesting by indent, and wrapped continuation lines).
      const root: Item[] = [];
      const stack: Item[] = [];
      for (; i < lines.length; i++) {
        const l = lines[i];
        const m = l.match(BULLET);
        if (m) {
          const depth = Math.floor(m[1].replace(/\t/g, '    ').length / 2);
          let t = m[3];
          let check: null | boolean = null;
          const task = t.match(/^\[([ xX])\]\s+(.*)$/);
          if (task) { check = task[1] !== ' '; t = task[2]; }
          const item: Item = { text: t, depth, ordered: /\d/.test(m[2]), start: parseInt(m[2], 10) || 1, check, children: [] };
          // A top-level switch between bullets and numbers starts a new list.
          if (depth === 0 && root.length && root[0].ordered !== item.ordered) break;
          while (stack.length && stack[stack.length - 1].depth >= depth) stack.pop();
          if (stack.length) stack[stack.length - 1].children.push(item);
          else root.push(item);
          stack.push(item);
        } else if (l.trim() && /^\s{2,}\S/.test(l) && stack.length) {
          stack[stack.length - 1].text += ' ' + l.trim(); // a wrapped line of the item above
        } else if (!l.trim() && i + 1 < lines.length && BULLET.test(lines[i + 1])) {
          continue; // a loose list: blank lines between items
        } else break;
      }
      i--;
      // Lists of one kind side by side at the top level stay one list.
      push(<ListView items={root} ordered={root[0]?.ordered ?? false} start={root[0]?.start ?? 1} />);
      continue;
    }

    const t = line.match(TOOL);
    if (t) {
      flushPara();
      push(<div className="rt-tool"><span className="rt-tool-name">{t[1]}</span><span className="rt-tool-arg"><Inline text={t[2]} /></span></div>);
      continue;
    }
    const tp = line.match(TOOL_PLAIN);
    if (tp) { flushPara(); push(<div className="rt-tool"><span className="rt-tool-arg"><Inline text={tp[1]} /></span></div>); continue; }
    const tr = line.match(TOOL_RESULT);
    if (tr) { flushPara(); push(<div className="rt-tool-result"><Inline text={tr[1]} /></div>); continue; }
    if (DIFF_STAT.test(line)) { flushPara(); push(<div className="rt-stat">{line.trim()}</div>); continue; }

    const q = line.match(QUOTE);
    if (q) {
      flushPara();
      const body: string[] = [q[1]];
      while (i + 1 < lines.length && QUOTE.test(lines[i + 1])) body.push(lines[++i].match(QUOTE)![1]);
      push(<blockquote className="rt-quote"><RichText text={body.join('\n')} /></blockquote>);
      continue;
    }

    // Status lines that stand alone (✓ Done, ✗ Failed) shouldn't be glued to the paragraph before them.
    if (SUCCESS.test(line) || ERROR.test(line) || WARN.test(line)) { flushPara(); para.push(line); flushPara(); continue; }
    para.push(line);
  }
  flushPara();
  return <div className="rt">{out}</div>;
}
