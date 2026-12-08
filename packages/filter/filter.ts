/**
 * Privacy filter for live-streamed Claude Code prompts.
 *
 * scrub() finds secrets and private info in a prompt and replaces each one
 * with a typed placeholder such as [REDACTED:aws-access-key]. It also says how
 * risky the prompt was and whether it should be held for the builder's manual
 * approval instead of auto-publishing.
 *
 * Zero runtime dependencies. Pure function: no I/O, no globals mutated.
 */

/** Base64 decode that works in Node, Deno and browsers. Returns '' on bad input. */
function decodeBase64(b64: string): string {
  try {
    const bin = atob(b64);
    const bytes = Uint8Array.from(bin, (c) => c.charCodeAt(0));
    return new TextDecoder().decode(bytes);
  } catch {
    return '';
  }
}


export type Risk = 'none' | 'low' | 'high';

export interface Redaction {
  kind: string;
  count: number;
}

export interface ScrubResult {
  text: string;
  redactions: Redaction[];
  risk: Risk;
  hold: boolean;
  /** Why the prompt is held (empty when hold is false). */
  holdReasons: string[];
}

export type IpMode = 'all' | 'public' | 'none';

export interface ScrubOptions {
  /** Extra words / phrases / client names to always redact (case-insensitive, whole word). */
  denylist?: string[];
  /**
   * Values that must never be redacted. A string matches the detected value
   * exactly (case-insensitive); a RegExp is tested against the detected value.
   */
  allowlist?: (string | RegExp)[];
  /** Which IPv4 addresses to redact. Default 'public' (private/loopback/link-local kept). */
  ip?: IpMode;
  /** Detector kinds to switch off, e.g. ['email', 'phone']. */
  disable?: string[];
  /** Hold the prompt when at least this many redactions were made. Default 5. */
  holdThreshold?: number;
  /** Minimum Shannon entropy (bits/char) for the generic detector. Default: length-scaled (see entropyThreshold()). */
  minEntropy?: number;
}

// ---------------------------------------------------------------------------
// Kinds and severities
// ---------------------------------------------------------------------------

/** Kinds that are credentials or regulated identifiers. Anything else is 'low'. */
const HIGH_KINDS = new Set<string>([
  'private-key',
  'anthropic-key',
  'openai-key',
  'aws-access-key',
  'aws-secret-key',
  'gcp-api-key',
  'gcp-oauth-token',
  'gcp-client-secret',
  'azure-storage-key',
  'azure-sas-signature',
  'azure-client-secret',
  'stripe-key',
  'stripe-webhook-secret',
  'github-token',
  'gitlab-token',
  'slack-token',
  'slack-webhook',
  'twilio-key',
  'sendgrid-key',
  'npm-token',
  'pypi-token',
  'jwt',
  'bearer-token',
  'basic-auth',
  'auth-header',
  'url-password',
  'url-secret-param',
  'secret-assignment',
  'high-entropy',
  'credit-card',
  'ssn',
]);

/** Kinds that force a hold on their own. */
const HOLD_KINDS: Record<string, string> = {
  'private-key': 'private key block',
  'high-entropy': 'unrecognized high-entropy token',
  'credit-card': 'credit card number',
  ssn: 'US social security number',
};

// ---------------------------------------------------------------------------
// Internal span model
// ---------------------------------------------------------------------------

interface Span {
  start: number;
  end: number;
  kind: string;
  /** Lower = wins overlaps. */
  priority: number;
  /** Replacement text; defaults to [REDACTED:kind]. */
  replacement?: string;
  /** The value checked against the allowlist (defaults to the span text). */
  value?: string;
}

type Detector = (text: string, ctx: Ctx) => Span[];

interface Ctx {
  ip: IpMode;
  minEntropy?: number;
}

const tag = (kind: string) => `[REDACTED:${kind}]`;

/** Run a global regex; for each match return a span over capture group `group` (0 = whole match). */
function spansFrom(text: string, re: RegExp, kind: string, priority: number, group = 0, accept?: (m: RegExpExecArray) => boolean): Span[] {
  const out: Span[] = [];
  re.lastIndex = 0;
  let m: RegExpExecArray | null;
  while ((m = re.exec(text)) !== null) {
    if (m[0].length === 0) {
      re.lastIndex++;
      continue;
    }
    if (accept && !accept(m)) continue;
    const g = m[group];
    if (g === undefined || g.length === 0) continue;
    const start = group === 0 ? m.index : m.index + m[0].indexOf(g, groupOffsetHint(m, group));
    out.push({ start, end: start + g.length, kind, priority });
  }
  return out;
}

/** Best-effort offset of a capture group within the match (uses d-flag indices when present). */
function groupOffsetHint(m: RegExpExecArray, group: number): number {
  const ind = (m as RegExpExecArray & { indices?: [number, number][] }).indices;
  if (ind && ind[group]) return ind[group][0] - m.index;
  return 0;
}

// ---------------------------------------------------------------------------
// Detectors
// ---------------------------------------------------------------------------

// Token boundary: not preceded/followed by characters that could be part of the token.
const B = '(?<![A-Za-z0-9_\\-])';
const E = '(?![A-Za-z0-9_\\-])';

/** PEM / OpenSSH / PGP private key blocks. Truncated blocks (no END line) are redacted to end of text. */
const detectPrivateKeys: Detector = (text) => {
  const re = /-----BEGIN ((?:[A-Z0-9]+ )*)PRIVATE KEY( BLOCK)?-----[\s\S]*?(?:-----END \1PRIVATE KEY(?: BLOCK)?-----|$(?![\s\S]))/g;
  return spansFrom(text, re, 'private-key', 0);
};

interface TokenRule {
  kind: string;
  re: RegExp;
  group?: number;
}

/** Vendor-specific token formats. Order matters only for priority ties. */
const TOKEN_RULES: TokenRule[] = [
  // Anthropic: sk-ant-api03-..., sk-ant-admin01-..., sk-ant-oat01-...
  { kind: 'anthropic-key', re: new RegExp(`${B}sk-ant-[a-z]+\\d{2}-[A-Za-z0-9_\\-]{32,}${E}`, 'g') },
  // OpenAI: sk-proj-..., sk-svcacct-..., sk-admin-..., legacy sk-<48>
  { kind: 'openai-key', re: new RegExp(`${B}sk-(?!ant-)(?:proj-|svcacct-|admin-|None-)?[A-Za-z0-9_\\-]{32,}${E}`, 'g') },
  // AWS access key IDs (long-term AKIA, temporary ASIA, and other IAM unique-ID prefixes)
  { kind: 'aws-access-key', re: /(?<![A-Z0-9])(?:AKIA|ASIA|ABIA|ACCA|AGPA|AIDA|AROA|AIPA|ANPA|ANVA|APKA)[A-Z0-9]{16}(?![A-Z0-9])/g },
  // AWS secret access key next to its usual names (bare 40-char secrets fall to the entropy detector)
  {
    kind: 'aws-secret-key',
    re: /aws.{0,20}?secret.{0,20}?["'`]?\s*(?:[:=]|=>)\s*["'`]?([A-Za-z0-9/+]{40})(?![A-Za-z0-9/+=])/gid,
    group: 1,
  },
  // Google API key
  { kind: 'gcp-api-key', re: new RegExp(`${B}AIza[0-9A-Za-z_\\-]{35}${E}`, 'g') },
  // Google OAuth access token / client secret
  { kind: 'gcp-oauth-token', re: new RegExp(`${B}ya29\\.[0-9A-Za-z_\\-]{20,}${E}`, 'g') },
  { kind: 'gcp-client-secret', re: new RegExp(`${B}GOCSPX-[0-9A-Za-z_\\-]{28}${E}`, 'g') },
  // Azure storage account key inside connection strings
  { kind: 'azure-storage-key', re: /(?:AccountKey|SharedAccessKey)\s*=\s*([A-Za-z0-9+/]{20,}={0,2})/gd, group: 1 },
  // Azure SAS signature in URLs / connection strings
  { kind: 'azure-sas-signature', re: /[?&;]sig=([A-Za-z0-9%+/=]{20,})/gd, group: 1 },
  // Azure AD (Entra) client secret: e.g. abc8Q~...
  { kind: 'azure-client-secret', re: new RegExp(`${B}[A-Za-z0-9_~.\\-]{3}\\d[Q]~[A-Za-z0-9_~.\\-]{31,34}${E}`, 'g') },
  // Stripe secret / restricted keys, webhook signing secrets
  { kind: 'stripe-key', re: new RegExp(`${B}(?:sk|rk)_(?:live|test)_[A-Za-z0-9]{20,}${E}`, 'g') },
  { kind: 'stripe-webhook-secret', re: new RegExp(`${B}whsec_[A-Za-z0-9]{24,}${E}`, 'g') },
  // GitHub classic / fine-grained tokens
  { kind: 'github-token', re: new RegExp(`${B}gh[pousr]_[A-Za-z0-9]{36,255}${E}`, 'g') },
  { kind: 'github-token', re: new RegExp(`${B}github_pat_[A-Za-z0-9_]{50,255}${E}`, 'g') },
  // GitLab tokens (personal, deploy, runner, pipeline trigger, feed, OAuth app secret, ...)
  { kind: 'gitlab-token', re: new RegExp(`${B}(?:glpat|gldt|glrt|glptt|glft|glsoat|glcbt|glimt|glagent|gloas|glffct)-[A-Za-z0-9_\\-]{20,}${E}`, 'g') },
  { kind: 'gitlab-token', re: new RegExp(`${B}GR1348941[A-Za-z0-9_\\-]{20,}${E}`, 'g') },
  // Slack tokens and incoming webhooks
  { kind: 'slack-token', re: new RegExp(`${B}xox[abposre]-[A-Za-z0-9\\-]{10,}${E}`, 'g') },
  { kind: 'slack-token', re: new RegExp(`${B}xapp-\\d-[A-Z0-9]+-\\d+-[a-z0-9]+${E}`, 'g') },
  { kind: 'slack-webhook', re: /https:\/\/hooks\.slack\.com\/(?:services|workflows|triggers)\/[A-Za-z0-9_/\-]+/g },
  // Twilio API key SID (SK + 32 hex). Account SIDs (AC...) are identifiers, not secrets.
  { kind: 'twilio-key', re: /(?<![A-Za-z0-9])SK[0-9a-fA-F]{32}(?![A-Za-z0-9])/g },
  // SendGrid
  { kind: 'sendgrid-key', re: new RegExp(`${B}SG\\.[A-Za-z0-9_\\-]{22}\\.[A-Za-z0-9_\\-]{43}${E}`, 'g') },
  // npm automation / publish tokens and .npmrc auth lines
  { kind: 'npm-token', re: new RegExp(`${B}npm_[A-Za-z0-9]{36}${E}`, 'g') },
  { kind: 'npm-token', re: /:_(?:authToken|auth|password)\s*=\s*([^\s"']+)/gd, group: 1 },
  // PyPI upload tokens (macaroons)
  { kind: 'pypi-token', re: new RegExp(`${B}pypi-[A-Za-z0-9_\\-]{50,}${E}`, 'g') },
];

const detectVendorTokens: Detector = (text) => {
  const out: Span[] = [];
  for (const rule of TOKEN_RULES) out.push(...spansFrom(text, rule.re, rule.kind, 1, rule.group ?? 0));
  return out;
};

/** JSON Web Tokens (header.payload.signature, signature may be empty for alg=none). */
const detectJwt: Detector = (text) =>
  spansFrom(text, new RegExp(`${B}eyJ[A-Za-z0-9_\\-]{8,}\\.eyJ[A-Za-z0-9_\\-]{8,}\\.[A-Za-z0-9_\\-]*`, 'g'), 'jwt', 2);

/** Authorization headers: Bearer / Basic / Token schemes, plus generic Authorization: values. */
const detectAuthHeaders: Detector = (text) => {
  const out: Span[] = [];
  // Bearer / Token <credential>. Require a digit to avoid prose like "Bearer authentication".
  out.push(
    ...spansFrom(text, /\b(?:Bearer|Token)\s+([A-Za-z0-9._~+/\-]{12,}=*)/gd, 'bearer-token', 3, 1, (m) => /\d/.test(m[1]) && /[A-Za-z]/.test(m[1])),
  );
  // Basic <base64(user:pass)>. Must decode to something containing ':'.
  out.push(
    ...spansFrom(text, /\bBasic\s+([A-Za-z0-9+/]{8,}={0,2})(?![A-Za-z0-9+/=])/gd, 'basic-auth', 3, 1, (m) => {
      try {
        const decoded = decodeBase64(m[1]);
        return /^[\x20-\x7e]+:[\x20-\x7e]*$/.test(decoded);
      } catch {
        return false;
      }
    }),
  );
  // Other Authorization / API-key headers:  X-Api-Key: abc123..., Authorization: <raw token>
  out.push(
    ...spansFrom(
      text,
      /\b(?:Authorization|Proxy-Authorization|X-Api-Key|X-Auth-Token|Api-Key|X-Access-Token)\s*:\s*(?!Bearer\b|Basic\b|Token\b)["']?([A-Za-z0-9._~+/=\-]{12,})/gid,
      'auth-header',
      3,
      1,
      (m) => /\d/.test(m[1]),
    ),
  );
  return out;
};

/** URLs / connection strings with embedded credentials, plus secret query parameters. */
const detectUrlCredentials: Detector = (text) => {
  const out: Span[] = [];
  // scheme://user:password@host  (user may be empty: redis://:pass@host)
  const re = /\b[a-z][a-z0-9+.\-]{1,20}:\/\/([^\s:@/?#'"`]*):([^\s@/?#'"`]+)@(?=[^\s@]*)/gi;
  let m: RegExpExecArray | null;
  while ((m = re.exec(text)) !== null) {
    const pw = m[2];
    if (isPlaceholderValue(pw)) continue;
    const start = m.index + m[0].length - 1 - pw.length;
    out.push({ start, end: start + pw.length, kind: 'url-password', priority: 4 });
  }
  // ?token=..., &api_key=..., &password=... in URLs
  const q = /[?&](?:access_token|refresh_token|id_token|token|api_key|apikey|key|secret|client_secret|password|passwd|pwd|auth|signature|x-amz-signature|x-amz-security-token|x-goog-signature)=([^&\s#'"`]{6,})/gid;
  while ((m = q.exec(text)) !== null) {
    const v = m[1];
    if (isPlaceholderValue(v)) continue;
    const start = (m as RegExpExecArray & { indices: [number, number][] }).indices[1][0];
    out.push({ start, end: start + v.length, kind: 'url-secret-param', priority: 4 });
  }
  return out;
};

// --- KEY=value assignments -------------------------------------------------

const SECRET_WORDS = new Set(['secret', 'secrets', 'token', 'password', 'passwd', 'pwd', 'pass', 'passphrase', 'credential', 'credentials', 'apikey', 'dsn', 'privatekey', 'pat']);
const SECRET_PAIRS: [string, string][] = [
  ['api', 'key'],
  ['access', 'key'],
  ['private', 'key'],
  ['secret', 'key'],
  ['client', 'secret'],
  ['signing', 'key'],
  ['encryption', 'key'],
  ['master', 'key'],
  ['session', 'key'],
  ['account', 'key'],
  ['auth', 'key'],
  ['license', 'key'],
  ['webhook', 'secret'],
];
/** Words that make a secret-ish name non-secret (TOKEN_URL, MAX_TOKENS, PASSWORD_MIN_LENGTH, ...). */
const NON_SECRET_WORDS = new Set([
  'count', 'counts', 'limit', 'limits', 'len', 'length', 'size', 'max', 'min', 'url', 'uri', 'endpoint', 'path', 'file', 'filename', 'dir',
  'type', 'types', 'name', 'names', 'field', 'fields', 'expiry', 'expires', 'expiration', 'ttl', 'timeout', 'header', 'prefix', 'policy', 'hint',
  'regex', 'pattern', 'label', 'placeholder', 'input', 'id', 'ids', 'usage', 'budget', 'enabled', 'required', 'rotation', 'reset', 'strength', 'env', 'var', 'arn', 'ref',
]);

/** Split an identifier into lower-case words: AWS_SECRET_ACCESS_KEY, apiKey, x-api-key, db.password. */
function nameWords(name: string): string[] {
  return name
    .replace(/([a-z0-9])([A-Z])/g, '$1 $2')
    .replace(/([A-Z]+)([A-Z][a-z])/g, '$1 $2')
    .toLowerCase()
    .split(/[^a-z0-9]+/)
    .filter(Boolean);
}

export function isSecretName(name: string): boolean {
  const w = nameWords(name);
  if (w.length === 0) return false;
  if (w.some((x) => NON_SECRET_WORDS.has(x))) return false;
  if (w.some((x) => SECRET_WORDS.has(x))) return true;
  for (let i = 0; i < w.length - 1; i++) {
    for (const [a, b] of SECRET_PAIRS) if (w[i] === a && w[i + 1] === b) return true;
  }
  return false;
}

const PLACEHOLDER_WORDS = new Set([
  'password', 'passwd', 'secret', 'token', 'apikey', 'api_key', 'changeme', 'example', 'redacted', 'none', 'null', 'nil', 'undefined', 'true', 'false',
  'xxx', 'todo', 'tbd', 'string', 'required', 'optional', 'test', 'dummy', 'placeholder', 'your_token', 'your-token', 'mypassword',
]);

/** Values that are obviously not real secrets: templates, env references, masks, short words. */
export function isPlaceholderValue(v: string): boolean {
  const s = v.trim();
  if (s.length < 4) return true;
  if (PLACEHOLDER_WORDS.has(s.toLowerCase())) return true;
  if (/^\[REDACTED:/.test(s)) return true;
  if (/^(.)\1+$/.test(s)) return true; // xxxx, ****, ....
  if (/^[x*•.\-_]+$/i.test(s)) return true;
  if (/^<[^>]*>$/.test(s) || /^\{\{.*\}\}$/.test(s) || /^\$\{.*\}$/.test(s) || /^%[A-Za-z_]+%$/.test(s)) return true;
  if (/^\$[A-Za-z_]\w*$/.test(s)) return true; // $ENV_VAR
  if (/^(?:your|my|insert|enter|replace|put)[-_ ]?\w*/i.test(s) && !/\d/.test(s)) return true;
  if (/^(?:process\.env|os\.environ|os\.getenv|env\(|ENV\[|import\.meta\.env|Deno\.env|secrets\.)/.test(s)) return true;
  return false;
}

/** Looks like code (identifier, member access, call) rather than a literal secret. */
function looksLikeCodeExpr(v: string): boolean {
  if (/[(\[]/.test(v)) return true;
  if (/^[A-Za-z_$][\w$]*(?:\.[A-Za-z_$][\w$]*)+$/.test(v)) return true; // req.body.password
  if (/^[A-Za-z_$][A-Za-z_$]*$/.test(v)) return true; // bare identifier with no digits
  return false;
}

const detectAssignments: Detector = (text) => {
  const out: Span[] = [];
  // NAME = value | NAME: value | "name": "value" | export NAME="value" | --name=value | NAME := value
  const re =
    /(?<![\w.$])(?:-{1,2})?(["'`]?)([A-Za-z_][\w.\-]*)\1[ \t]*(:=|=(?![=>~])|:(?![:\/]))[ \t]*(?:(["'`])((?:\\.|(?!\4)[^\\\n])*)\4|(\$\{[^}\s]*\}|[^\s,;'"`)\]}]+))/g;
  let m: RegExpExecArray | null;
  while ((m = re.exec(text)) !== null) {
    const name = m[2];
    if (!isSecretName(name)) continue;
    const quoted = m[5] !== undefined;
    const value = quoted ? m[5] : m[6];
    if (value === undefined || isPlaceholderValue(value)) continue;
    const sep = m[3];
    if (!quoted) {
      // In code (`password: password`, `token = getToken()`) the value is an expression, not a literal.
      if (looksLikeCodeExpr(value)) continue;
      if (sep === ':' && /^\d+$/.test(value)) continue; // "pwd: 3" style counters
    }
    const valueStart = quoted ? m.index + m[0].length - 1 - value.length : m.index + m[0].length - value.length;
    out.push({ start: valueStart, end: valueStart + value.length, kind: 'secret-assignment', priority: 5 });
  }
  // CLI flags with a space: --password hunter2, --token abc123
  const flag = /(?<![\w-])--?(?:password|passwd|pass|token|api-key|apikey|secret|client-secret|auth-token|access-token)[ \t]+(["']?)([^\s"'-][^\s"']*)\1/gid;
  while ((m = flag.exec(text)) !== null) {
    const v = m[2];
    if (isPlaceholderValue(v) || looksLikeCodeExpr(v)) continue;
    const s = (m as RegExpExecArray & { indices: [number, number][] }).indices[2][0];
    out.push({ start: s, end: s + v.length, kind: 'secret-assignment', priority: 5 });
  }
  return out;
};

// --- PII -------------------------------------------------------------------

const EXAMPLE_DOMAIN = /(?:^|\.)(?:example\.(?:com|org|net)|example|test|invalid|localhost|local)$/i;

const detectEmails: Detector = (text) =>
  spansFrom(
    text,
    /(?<![A-Za-z0-9._%+\-])[A-Za-z0-9._%+\-]{1,64}@[A-Za-z0-9](?:[A-Za-z0-9\-]{0,61}[A-Za-z0-9])?(?:\.[A-Za-z0-9](?:[A-Za-z0-9\-]{0,61}[A-Za-z0-9])?)*\.[A-Za-z]{2,24}(?![A-Za-z0-9\-])/g,
    'email',
    7,
    0,
    (m) => {
      const [local, domain] = m[0].split('@');
      if (EXAMPLE_DOMAIN.test(domain)) return false;
      if (local === 'git') return false; // git@github.com:org/repo
      if (/:\/\/[^\s\/?#@]*$/.test(text.slice(Math.max(0, m.index - 200), m.index))) return false; // https://user@host (URL userinfo, not an email)
      if (/^\d/.test(domain) && /\.(?:png|jpe?g|gif|svg|webp)$/i.test(domain)) return false; // icon@2x.png
      if (/\.(?:png|jpe?g|gif|svg|webp|js|ts|css)$/i.test(domain)) return false;
      return true;
    },
  );

const detectPhones: Detector = (text) => {
  const out: Span[] = [];
  // North American numbers with parentheses or a consistent separator: (512) 555-0182, 512-555-0182, +1 512.555.0182
  const nanp =
    /(?<![\w.+\-\/])(?:\+?1[ .\-]?)?(?:\([2-9]\d{2}\)[ .\-]?[2-9]\d{2}[ .\-]\d{4}|[2-9]\d{2}([ .\-])[2-9]\d{2}\1\d{4})(?![\w\-]|\.\d)/g;
  out.push(...spansFrom(text, nanp, 'phone', 8));
  // International: +44 20 7946 0958, +49-30-901820
  const intl = /(?<![\w+])\+(?!1[ .\-]?[2-9]\d{2})[1-9]\d{0,2}(?:[ .\-]?\(?\d{1,4}\)?){2,5}(?![\w\-]|\.\d)/g;
  out.push(
    ...spansFrom(text, intl, 'phone', 8, 0, (m) => {
      const digits = m[0].replace(/\D/g, '').length;
      return digits >= 8 && digits <= 15;
    }),
  );
  return out;
};

function luhn(digits: string): boolean {
  let sum = 0;
  let dbl = false;
  for (let i = digits.length - 1; i >= 0; i--) {
    let d = digits.charCodeAt(i) - 48;
    if (dbl) {
      d *= 2;
      if (d > 9) d -= 9;
    }
    sum += d;
    dbl = !dbl;
  }
  return sum % 10 === 0;
}

const CARD_PREFIX = /^(?:4|5[1-5]|2(?:2[2-9]|[3-6]\d|7[01]|720)|3[47]|3(?:0[0-5]|[68])|6(?:011|5|4[4-9]|22)|35)/;

const detectCards: Detector = (text) =>
  spansFrom(text, /(?<![\d.\-])(?:\d[ \-]?){12,18}\d(?![\d\-]|\.\d)/g, 'credit-card', 6, 0, (m) => {
    const raw = m[0];
    // Separators, if any, must be consistent and group the number (4-4-4-4, 4-6-5).
    const seps = raw.match(/[ \-]/g);
    if (seps && new Set(seps).size > 1) return false;
    const digits = raw.replace(/\D/g, '');
    if (digits.length < 13 || digits.length > 19) return false;
    if (!CARD_PREFIX.test(digits)) return false;
    if (/^(\d)\1+$/.test(digits)) return false;
    return luhn(digits);
  });

const detectSsn: Detector = (text) => {
  const out = spansFrom(text, /(?<![\d\-])(?!000|666|9\d\d)\d{3}-(?!00)\d{2}-(?!0000)\d{4}(?![\d\-])/g, 'ssn', 6);
  // Undashed SSNs only next to an explicit label.
  out.push(...spansFrom(text, /\b(?:SSN|social security(?: number| no\.?)?)\s*[:#]?\s*((?!000|666|9\d\d)\d{3}[ ]?(?!00)\d{2}[ ]?(?!0000)\d{4})\b/gid, 'ssn', 6, 1));
  return out;
};

function ipClass(o: number[]): 'private' | 'public' {
  const [a, b] = o;
  if (a === 10 || a === 127 || a === 0) return 'private';
  if (a === 172 && b >= 16 && b <= 31) return 'private';
  if (a === 192 && b === 168) return 'private';
  if (a === 169 && b === 254) return 'private';
  if (a === 100 && b >= 64 && b <= 127) return 'private'; // CGNAT
  if (a >= 224) return 'private'; // multicast / reserved / broadcast
  return 'public';
}

const detectIps: Detector = (text, ctx) => {
  if (ctx.ip === 'none') return [];
  const oct = '(?:25[0-5]|2[0-4]\\d|1\\d\\d|[1-9]?\\d)';
  const re = new RegExp(`(?<![\\w.])${oct}(?:\\.${oct}){3}(?![\\w]|\\.\\d)`, 'g');
  return spansFrom(text, re, 'ip-address', 9, 0, (m) => {
    // Skip version strings: v1.2.3.4, "version 1.2.3.4"
    const before = text.slice(Math.max(0, m.index - 12), m.index);
    if (/(?:\bv|version\s*|ver\.?\s*|@)$/i.test(before)) return false;
    if (ctx.ip === 'all') return true;
    return ipClass(m[0].split('.').map(Number)) === 'public';
  });
};

const GENERIC_HOME_NAMES = new Set(['shared', 'public', 'default', 'default user', 'all users', 'guest']);

/** /Users/name, /home/name, C:\\Users\\name (also C:/Users/name and JSON-escaped C:\\\\Users\\\\name) -> ~ */
const detectHomePaths: Detector = (text) => {
  const out: Span[] = [];
  const NAME = '[A-Za-z0-9_\\-]+(?:\\.[A-Za-z0-9_\\-]+)*';
  const unix = new RegExp(`(?<![\\w.~/])/(?:Users|home)/(${NAME})(?![\\w.\\-]*[A-Za-z0-9_\\-])`, 'g');
  // Windows names may contain one space ("John Smith") only when a path separator follows.
  const win = new RegExp(`(?<![\\w])[A-Za-z]:(\\\\\\\\|\\\\|/)(?:Users|Documents and Settings)\\1(${NAME} ${NAME}(?=\\1)|${NAME})(?![A-Za-z0-9_\\-])`, 'g');
  for (const [re, g] of [[unix, 1], [win, 2]] as [RegExp, number][]) {
    let m: RegExpExecArray | null;
    while ((m = re.exec(text)) !== null) {
      const user = m[g];
      if (!user || GENERIC_HOME_NAMES.has(user.toLowerCase())) continue;
      out.push({ start: m.index, end: m.index + m[0].length, kind: 'home-path', priority: 9, replacement: '~', value: user });
    }
  }
  return out;
};

// --- Generic high-entropy --------------------------------------------------

export function shannonEntropy(s: string): number {
  const freq = new Map<string, number>();
  for (const c of s) freq.set(c, (freq.get(c) ?? 0) + 1);
  let h = 0;
  for (const n of freq.values()) {
    const p = n / s.length;
    h -= p * Math.log2(p);
  }
  return h;
}

/** Entropy (bits/char) a random base62/base64 string of this length comfortably clears, while words/identifiers do not. */
export function entropyThreshold(len: number): number {
  if (len < 24) return 3.6;
  if (len < 32) return 3.9;
  if (len < 48) return 4.2;
  return 4.4;
}

const SECRET_CONTEXT = /(?:secret|token|passw(?:or)?d|pwd|api[_\- ]?key|access[_\- ]?key|private[_\- ]?key|auth|credential|signature|\bkey\b)[\w\s"'`]{0,12}[:=]?\s*["'`]?$/i;
const HEX = /^[0-9a-f]+$/i;
const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

/** camelCase / PascalCase / snake identifiers: most characters sit inside word-like runs. */
function looksLikeIdentifier(tok: string): boolean {
  const words = tok.match(/[A-Z]?[a-z]{3,}|(?<![A-Za-z0-9])[A-Z]{3,}(?![A-Za-z0-9])/g) ?? [];
  const covered = words.reduce((n, w) => n + w.length, 0);
  return covered / tok.length >= 0.6;
}

const detectHighEntropy: Detector = (text, ctx) => {
  const out: Span[] = [];
  const re = /(?<![A-Za-z0-9+\/=_\-])[A-Za-z0-9+\/_\-]{20,}={0,2}(?![A-Za-z0-9+\/=_\-])/g;
  let m: RegExpExecArray | null;
  while ((m = re.exec(text)) !== null) {
    const tok = m[0];
    const before = text.slice(Math.max(0, m.index - 40), m.index).split('\n').pop() ?? '';
    const nearSecretWord = SECRET_CONTEXT.test(before);

    // Data URIs, SRI / lockfile integrity hashes.
    if (/base64,$/.test(before) || /^sha(?:1|256|384|512)-/.test(tok)) continue;
    // Pure hex (git SHAs, sha256 digests) and UUIDs only when labelled as a secret.
    if (UUID.test(tok) || HEX.test(tok)) {
      if (nearSecretWord && tok.replace(/-/g, '').length >= 32) out.push({ start: m.index, end: m.index + tok.length, kind: 'high-entropy', priority: 10 });
      continue;
    }
    // Paths and identifiers: every '/'- or '-'/'_'-separated piece is a plain word.
    const pieces = tok.split(/[\/_\-]+/).filter(Boolean);
    if (pieces.length > 1 && pieces.every((p) => /^[A-Za-z]+\d{0,2}$|^\d{1,4}$/.test(p))) continue;
    // Random tokens nearly always mix digits with letters at this length.
    const hasDigit = /\d/.test(tok);
    const hasLower = /[a-z]/.test(tok);
    const hasUpper = /[A-Z]/.test(tok);
    if (!hasDigit || !(hasLower || hasUpper)) continue;
    if (!(hasLower && hasUpper) && !nearSecretWord) continue; // single-case alnum: only when labelled
    if (!nearSecretWord && looksLikeIdentifier(tok)) continue;
    const core = tok.replace(/=+$/, '');
    const threshold = ctx.minEntropy ?? entropyThreshold(core.length);
    if (shannonEntropy(core) < (nearSecretWord ? threshold - 0.4 : threshold)) continue;
    out.push({ start: m.index, end: m.index + tok.length, kind: 'high-entropy', priority: 10 });
  }
  return out;
};

// --- Denylist ----------------------------------------------------------------

function escapeRe(s: string): string {
  return s.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
}

function detectDenylist(text: string, words: string[]): Span[] {
  const terms = words.map((w) => w.trim()).filter(Boolean);
  if (terms.length === 0) return [];
  // Longest first so "Acme Corp" wins over "Acme".
  terms.sort((a, b) => b.length - a.length);
  const body = terms.map((t) => escapeRe(t).replace(/\s+/g, '\\s+')).join('|');
  const re = new RegExp(`(?<![\\p{L}\\p{N}_])(?:${body})(?![\\p{L}\\p{N}_])`, 'giu');
  return spansFrom(text, re, 'denylist', 8);
}

// ---------------------------------------------------------------------------
// Orchestration
// ---------------------------------------------------------------------------

const DETECTORS: { kinds: string[]; run: Detector }[] = [
  { kinds: ['private-key'], run: detectPrivateKeys },
  { kinds: [...new Set(TOKEN_RULES.map((r) => r.kind))], run: detectVendorTokens },
  { kinds: ['jwt'], run: detectJwt },
  { kinds: ['bearer-token', 'basic-auth', 'auth-header'], run: detectAuthHeaders },
  { kinds: ['url-password', 'url-secret-param'], run: detectUrlCredentials },
  { kinds: ['secret-assignment'], run: detectAssignments },
  { kinds: ['credit-card'], run: detectCards },
  { kinds: ['ssn'], run: detectSsn },
  { kinds: ['email'], run: detectEmails },
  { kinds: ['phone'], run: detectPhones },
  { kinds: ['ip-address'], run: detectIps },
  { kinds: ['home-path'], run: detectHomePaths },
  { kinds: ['high-entropy'], run: detectHighEntropy },
];

/** Every kind scrub() can report. */
export const ALL_KINDS: string[] = [...new Set([...DETECTORS.flatMap((d) => d.kinds), 'denylist'])];

function isAllowed(value: string, allow: (string | RegExp)[]): boolean {
  for (const a of allow) {
    if (typeof a === 'string') {
      if (a.toLowerCase() === value.toLowerCase()) return true;
    } else {
      a.lastIndex = 0;
      if (a.test(value)) return true;
    }
  }
  return false;
}

export function scrub(text: string, opts: ScrubOptions = {}): ScrubResult {
  if (typeof text !== 'string') text = String(text ?? '');
  const disabled = new Set(opts.disable ?? []);
  const allow = opts.allowlist ?? [];
  const ctx: Ctx = { ip: opts.ip ?? 'public', minEntropy: opts.minEntropy };

  let spans: Span[] = [];
  for (const d of DETECTORS) {
    if (d.kinds.every((k) => disabled.has(k))) continue;
    spans.push(...d.run(text, ctx).filter((s) => !disabled.has(s.kind)));
  }
  if (!disabled.has('denylist') && opts.denylist?.length) spans.push(...detectDenylist(text, opts.denylist));

  if (allow.length) spans = spans.filter((s) => !isAllowed(s.value ?? text.slice(s.start, s.end), allow));

  // Resolve overlaps: higher priority (lower number) first, then longer spans.
  spans.sort((a, b) => a.priority - b.priority || b.end - b.start - (a.end - a.start) || a.start - b.start);
  const accepted: Span[] = [];
  for (const s of spans) {
    if (s.end <= s.start) continue;
    if (accepted.some((a) => s.start < a.end && a.start < s.end)) continue;
    accepted.push(s);
  }
  accepted.sort((a, b) => a.start - b.start);

  let outText = '';
  let pos = 0;
  const counts = new Map<string, number>();
  for (const s of accepted) {
    outText += text.slice(pos, s.start) + (s.replacement ?? tag(s.kind));
    pos = s.end;
    counts.set(s.kind, (counts.get(s.kind) ?? 0) + 1);
  }
  outText += text.slice(pos);

  const redactions = [...counts.entries()].map(([kind, count]) => ({ kind, count })).sort((a, b) => b.count - a.count || a.kind.localeCompare(b.kind));

  let risk: Risk = 'none';
  if (redactions.length) risk = redactions.some((r) => HIGH_KINDS.has(r.kind)) ? 'high' : 'low';

  const holdReasons: string[] = [];
  for (const r of redactions) if (HOLD_KINDS[r.kind]) holdReasons.push(HOLD_KINDS[r.kind]);
  const total = accepted.length;
  const threshold = opts.holdThreshold ?? 5;
  if (total >= threshold) holdReasons.push(`${total} redactions (threshold ${threshold})`);

  return { text: outText, redactions, risk, hold: holdReasons.length > 0, holdReasons };
}
