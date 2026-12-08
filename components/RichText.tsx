'use client';
/**
 * Styles the text in the Feed by what it is, like a code editor does:
 *
 *   code blocks          ```fenced```, highlighted, with the language shown
 *   inline code          `like this`
 *   headings             # / ## / ###
 *   lists                - item, * item, 1. item
 *   quotes               > text
 *   tool steps           ● Read(src/app.ts), ⏺ Bash(npm test): what Claude Code did
 *   success              ✓ / ✔ / "passed" / "Done" lines, in gold
 *   errors and warnings  Error:, failed, ✗, Traceback, Warning:, in red / amber
 *   diff lines           +added / -removed inside code
 *   file paths           src/app/page.tsx, timer.html
 *   links                https only
 *   redactions           [REDACTED:kind] and ▒▒▒ shown as a blacked-out bar with what was hidden
 *
 * Everything is built as React elements (no raw HTML), except highlight.js output, which escapes its input.
 */
import { Fragment, type ReactNode } from 'react';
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
    '(https:\\/\\/[^\\s)<>"\']+)', // 4 link
    '(\\*\\*[^*\\n]+\\*\\*)', // 5 bold
    '((?:\\.{0,2}\\/)?(?:[\\w@.-]+\\/)+[\\w.-]+\\.[a-z0-9]{1,6}\\b|\\b[\\w-]+\\.(?:html?|css|jsx?|tsx?|mjs|py|rb|go|rs|java|swift|kt|sql|json|ya?ml|toml|md|sh|txt|csv)\\b)', // 6 file path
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
    else if (m[4]) out.push(<a key={k} className="rt-link" href={m[4]} target="_blank" rel="noopener noreferrer">{m[4]}</a>);
    else if (m[5]) out.push(<strong key={k}>{m[5].slice(2, -2)}</strong>);
    else if (m[6]) out.push(<span key={k} className="rt-path">{m[6]}</span>);
    last = at + m[0].length;
  }
  if (last < text.length) out.push(text.slice(last));
  return <>{out}</>;
}

function CodeBlock({ lang, code }: { lang: string; code: string }) {
  let html: string | null = null;
  const language = lang && hljs.getLanguage(lang) ? lang : null;
  try {
    if (code.length < 60_000) {
      html = language ? hljs.highlight(code, { language, ignoreIllegals: true }).value : hljs.highlightAuto(code).value;
    }
  } catch {
    html = null;
  }
  const diff = !language && code.split('\n').filter((l) => /^[+-](?![+-])/.test(l)).length >= 2;
  return (
    <figure className="rt-block">
      <figcaption>{lang || (diff ? 'diff' : 'code')}</figcaption>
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

const TOOL = /^\s*[●⏺•]\s*([A-Z][A-Za-z]+)\((.*)\)\s*$/;
const TOOL_PLAIN = /^\s*[●⏺]\s+(.*)$/;
const SUCCESS = /^\s*(✓|✔|✅)|^\s*(done|passed|success|all tests pass)/i;
const ERROR = /^\s*(✗|✘|❌)|(^|\s)(error|failed|failure|exception|traceback|fatal)\b[:\s]/i;
const WARN = /^\s*(⚠|warning\b|warn\b)/i;
const HEADING = /^(#{1,3})\s+(.*)$/;
const BULLET = /^\s*([-*•]|\d+[.)])\s+(.*)$/;
const QUOTE = /^\s*>\s?(.*)$/;
const DIFF_STAT = /^\s*\+\d+(\s+[−-]\d+)?\s*$/;

/** Text from Claude, styled line by line, with fenced code turned into highlighted blocks. */
export default function RichText({ text }: { text: string }) {
  const lines = text.replace(/\r\n/g, '\n').split('\n');
  const out: ReactNode[] = [];
  let list: { ordered: boolean; items: string[] } | null = null;
  const flushList = () => {
    if (!list) return;
    const items = list.items.map((t, i) => <li key={i}><Inline text={t} /></li>);
    out.push(list.ordered ? <ol key={out.length} className="rt-list">{items}</ol> : <ul key={out.length} className="rt-list">{items}</ul>);
    list = null;
  };

  for (let i = 0; i < lines.length; i++) {
    const line = lines[i];
    const fence = line.match(/^\s*```\s*([\w+#.-]*)\s*$/);
    if (fence) {
      flushList();
      const body: string[] = [];
      i++;
      while (i < lines.length && !/^\s*```\s*$/.test(lines[i])) body.push(lines[i++]);
      out.push(<CodeBlock key={out.length} lang={fence[1].toLowerCase()} code={body.join('\n')} />);
      continue;
    }
    const b = line.match(BULLET);
    if (b) {
      const ordered = /\d/.test(b[1]);
      if (!list || list.ordered !== ordered) { flushList(); list = { ordered, items: [] }; }
      list.items.push(b[2]);
      continue;
    }
    flushList();
    if (!line.trim()) { out.push(<div key={out.length} className="rt-gap" />); continue; }
    const h = line.match(HEADING);
    if (h) { out.push(<div key={out.length} className={`rt-h rt-h${h[1].length}`}><Inline text={h[2]} /></div>); continue; }
    const t = line.match(TOOL);
    if (t) {
      out.push(<div key={out.length} className="rt-tool"><span className="rt-tool-name">{t[1]}</span><span className="rt-tool-arg"><Inline text={t[2]} /></span></div>);
      continue;
    }
    const tp = line.match(TOOL_PLAIN);
    if (tp) { out.push(<div key={out.length} className="rt-tool"><span className="rt-tool-arg"><Inline text={tp[1]} /></span></div>); continue; }
    if (DIFF_STAT.test(line)) { out.push(<div key={out.length} className="rt-stat">{line.trim()}</div>); continue; }
    const q = line.match(QUOTE);
    if (q) { out.push(<blockquote key={out.length} className="rt-quote"><Inline text={q[1]} /></blockquote>); continue; }
    const cls = SUCCESS.test(line) ? 'rt-ok' : ERROR.test(line) ? 'rt-err' : WARN.test(line) ? 'rt-warn' : 'rt-p';
    out.push(<div key={out.length} className={cls}><Inline text={line} /></div>);
  }
  flushList();
  return <div className="rt">{out.map((n, i) => <Fragment key={i}>{n}</Fragment>)}</div>;
}
