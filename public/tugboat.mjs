// Tugboat hook for Claude Code. Generated from hooks/src; do not edit by hand.

// hooks/src/tugboat.ts
import { readFileSync, writeFileSync, mkdirSync, existsSync, copyFileSync, chmodSync, statSync } from "node:fs";
import { homedir, userInfo } from "node:os";
import { join, relative, isAbsolute, resolve } from "node:path";
import { createInterface } from "node:readline/promises";

// packages/filter/filter.ts
function decodeBase64(b64) {
  try {
    const bin = atob(b64);
    const bytes = Uint8Array.from(bin, (c) => c.charCodeAt(0));
    return new TextDecoder().decode(bytes);
  } catch {
    return "";
  }
}
var HIGH_KINDS = /* @__PURE__ */ new Set([
  "private-key",
  "anthropic-key",
  "openai-key",
  "aws-access-key",
  "aws-secret-key",
  "gcp-api-key",
  "gcp-oauth-token",
  "gcp-client-secret",
  "azure-storage-key",
  "azure-sas-signature",
  "azure-client-secret",
  "stripe-key",
  "stripe-webhook-secret",
  "github-token",
  "gitlab-token",
  "slack-token",
  "slack-webhook",
  "twilio-key",
  "sendgrid-key",
  "npm-token",
  "pypi-token",
  "jwt",
  "bearer-token",
  "basic-auth",
  "auth-header",
  "url-password",
  "url-secret-param",
  "secret-assignment",
  "high-entropy",
  "credit-card",
  "ssn"
]);
var HOLD_KINDS = {
  "private-key": "private key block",
  "high-entropy": "unrecognized high-entropy token",
  "credit-card": "credit card number",
  ssn: "US social security number"
};
var tag = (kind) => `[REDACTED:${kind}]`;
function spansFrom(text, re, kind, priority, group = 0, accept) {
  const out = [];
  re.lastIndex = 0;
  let m;
  while ((m = re.exec(text)) !== null) {
    if (m[0].length === 0) {
      re.lastIndex++;
      continue;
    }
    if (accept && !accept(m)) continue;
    const g = m[group];
    if (g === void 0 || g.length === 0) continue;
    const start = group === 0 ? m.index : m.index + m[0].indexOf(g, groupOffsetHint(m, group));
    out.push({ start, end: start + g.length, kind, priority });
  }
  return out;
}
function groupOffsetHint(m, group) {
  const ind = m.indices;
  if (ind && ind[group]) return ind[group][0] - m.index;
  return 0;
}
var B = "(?<![A-Za-z0-9_\\-])";
var E = "(?![A-Za-z0-9_\\-])";
var detectPrivateKeys = (text) => {
  const re = /-----BEGIN ((?:[A-Z0-9]+ )*)PRIVATE KEY( BLOCK)?-----[\s\S]*?(?:-----END \1PRIVATE KEY(?: BLOCK)?-----|$(?![\s\S]))/g;
  return spansFrom(text, re, "private-key", 0);
};
var TOKEN_RULES = [
  // Anthropic: sk-ant-api03-..., sk-ant-admin01-..., sk-ant-oat01-...
  { kind: "anthropic-key", re: new RegExp(`${B}sk-ant-[a-z]+\\d{2}-[A-Za-z0-9_\\-]{32,}${E}`, "g") },
  // OpenAI: sk-proj-..., sk-svcacct-..., sk-admin-..., legacy sk-<48>
  { kind: "openai-key", re: new RegExp(`${B}sk-(?!ant-)(?:proj-|svcacct-|admin-|None-)?[A-Za-z0-9_\\-]{32,}${E}`, "g") },
  // AWS access key IDs (long-term AKIA, temporary ASIA, and other IAM unique-ID prefixes)
  { kind: "aws-access-key", re: /(?<![A-Z0-9])(?:AKIA|ASIA|ABIA|ACCA|AGPA|AIDA|AROA|AIPA|ANPA|ANVA|APKA)[A-Z0-9]{16}(?![A-Z0-9])/g },
  // AWS secret access key next to its usual names (bare 40-char secrets fall to the entropy detector)
  {
    kind: "aws-secret-key",
    re: /aws.{0,20}?secret.{0,20}?["'`]?\s*(?:[:=]|=>)\s*["'`]?([A-Za-z0-9/+]{40})(?![A-Za-z0-9/+=])/gid,
    group: 1
  },
  // Google API key
  { kind: "gcp-api-key", re: new RegExp(`${B}AIza[0-9A-Za-z_\\-]{35}${E}`, "g") },
  // Google OAuth access token / client secret
  { kind: "gcp-oauth-token", re: new RegExp(`${B}ya29\\.[0-9A-Za-z_\\-]{20,}${E}`, "g") },
  { kind: "gcp-client-secret", re: new RegExp(`${B}GOCSPX-[0-9A-Za-z_\\-]{28}${E}`, "g") },
  // Azure storage account key inside connection strings
  { kind: "azure-storage-key", re: /(?:AccountKey|SharedAccessKey)\s*=\s*([A-Za-z0-9+/]{20,}={0,2})/gd, group: 1 },
  // Azure SAS signature in URLs / connection strings
  { kind: "azure-sas-signature", re: /[?&;]sig=([A-Za-z0-9%+/=]{20,})/gd, group: 1 },
  // Azure AD (Entra) client secret: e.g. abc8Q~...
  { kind: "azure-client-secret", re: new RegExp(`${B}[A-Za-z0-9_~.\\-]{3}\\d[Q]~[A-Za-z0-9_~.\\-]{31,34}${E}`, "g") },
  // Stripe secret / restricted keys, webhook signing secrets
  { kind: "stripe-key", re: new RegExp(`${B}(?:sk|rk)_(?:live|test)_[A-Za-z0-9]{20,}${E}`, "g") },
  { kind: "stripe-webhook-secret", re: new RegExp(`${B}whsec_[A-Za-z0-9]{24,}${E}`, "g") },
  // GitHub classic / fine-grained tokens
  { kind: "github-token", re: new RegExp(`${B}gh[pousr]_[A-Za-z0-9]{36,255}${E}`, "g") },
  { kind: "github-token", re: new RegExp(`${B}github_pat_[A-Za-z0-9_]{50,255}${E}`, "g") },
  // GitLab tokens (personal, deploy, runner, pipeline trigger, feed, OAuth app secret, ...)
  { kind: "gitlab-token", re: new RegExp(`${B}(?:glpat|gldt|glrt|glptt|glft|glsoat|glcbt|glimt|glagent|gloas|glffct)-[A-Za-z0-9_\\-]{20,}${E}`, "g") },
  { kind: "gitlab-token", re: new RegExp(`${B}GR1348941[A-Za-z0-9_\\-]{20,}${E}`, "g") },
  // Slack tokens and incoming webhooks
  { kind: "slack-token", re: new RegExp(`${B}xox[abposre]-[A-Za-z0-9\\-]{10,}${E}`, "g") },
  { kind: "slack-token", re: new RegExp(`${B}xapp-\\d-[A-Z0-9]+-\\d+-[a-z0-9]+${E}`, "g") },
  { kind: "slack-webhook", re: /https:\/\/hooks\.slack\.com\/(?:services|workflows|triggers)\/[A-Za-z0-9_/\-]+/g },
  // Twilio API key SID (SK + 32 hex). Account SIDs (AC...) are identifiers, not secrets.
  { kind: "twilio-key", re: /(?<![A-Za-z0-9])SK[0-9a-fA-F]{32}(?![A-Za-z0-9])/g },
  // SendGrid
  { kind: "sendgrid-key", re: new RegExp(`${B}SG\\.[A-Za-z0-9_\\-]{22}\\.[A-Za-z0-9_\\-]{43}${E}`, "g") },
  // npm automation / publish tokens and .npmrc auth lines
  { kind: "npm-token", re: new RegExp(`${B}npm_[A-Za-z0-9]{36}${E}`, "g") },
  { kind: "npm-token", re: /:_(?:authToken|auth|password)\s*=\s*([^\s"']+)/gd, group: 1 },
  // PyPI upload tokens (macaroons)
  { kind: "pypi-token", re: new RegExp(`${B}pypi-[A-Za-z0-9_\\-]{50,}${E}`, "g") }
];
var detectVendorTokens = (text) => {
  const out = [];
  for (const rule of TOKEN_RULES) out.push(...spansFrom(text, rule.re, rule.kind, 1, rule.group ?? 0));
  return out;
};
var detectJwt = (text) => spansFrom(text, new RegExp(`${B}eyJ[A-Za-z0-9_\\-]{8,}\\.eyJ[A-Za-z0-9_\\-]{8,}\\.[A-Za-z0-9_\\-]*`, "g"), "jwt", 2);
var detectAuthHeaders = (text) => {
  const out = [];
  out.push(
    ...spansFrom(text, /\b(?:Bearer|Token)\s+([A-Za-z0-9._~+/\-]{12,}=*)/gd, "bearer-token", 3, 1, (m) => /\d/.test(m[1]) && /[A-Za-z]/.test(m[1]))
  );
  out.push(
    ...spansFrom(text, /\bBasic\s+([A-Za-z0-9+/]{8,}={0,2})(?![A-Za-z0-9+/=])/gd, "basic-auth", 3, 1, (m) => {
      try {
        const decoded = decodeBase64(m[1]);
        return /^[\x20-\x7e]+:[\x20-\x7e]*$/.test(decoded);
      } catch {
        return false;
      }
    })
  );
  out.push(
    ...spansFrom(
      text,
      /\b(?:Authorization|Proxy-Authorization|X-Api-Key|X-Auth-Token|Api-Key|X-Access-Token)\s*:\s*(?!Bearer\b|Basic\b|Token\b)["']?([A-Za-z0-9._~+/=\-]{12,})/gid,
      "auth-header",
      3,
      1,
      (m) => /\d/.test(m[1])
    )
  );
  return out;
};
var detectUrlCredentials = (text) => {
  const out = [];
  const re = /\b[a-z][a-z0-9+.\-]{1,20}:\/\/([^\s:@/?#'"`]*):([^\s@/?#'"`]+)@(?=[^\s@]*)/gi;
  let m;
  while ((m = re.exec(text)) !== null) {
    const pw = m[2];
    if (isPlaceholderValue(pw)) continue;
    const start = m.index + m[0].length - 1 - pw.length;
    out.push({ start, end: start + pw.length, kind: "url-password", priority: 4 });
  }
  const q = /[?&](?:access_token|refresh_token|id_token|token|api_key|apikey|key|secret|client_secret|password|passwd|pwd|auth|signature|x-amz-signature|x-amz-security-token|x-goog-signature)=([^&\s#'"`]{6,})/gid;
  while ((m = q.exec(text)) !== null) {
    const v = m[1];
    if (isPlaceholderValue(v)) continue;
    const start = m.indices[1][0];
    out.push({ start, end: start + v.length, kind: "url-secret-param", priority: 4 });
  }
  return out;
};
var SECRET_WORDS = /* @__PURE__ */ new Set(["secret", "secrets", "token", "password", "passwd", "pwd", "pass", "passphrase", "credential", "credentials", "apikey", "dsn", "privatekey", "pat"]);
var SECRET_PAIRS = [
  ["api", "key"],
  ["access", "key"],
  ["private", "key"],
  ["secret", "key"],
  ["client", "secret"],
  ["signing", "key"],
  ["encryption", "key"],
  ["master", "key"],
  ["session", "key"],
  ["account", "key"],
  ["auth", "key"],
  ["license", "key"],
  ["webhook", "secret"]
];
var NON_SECRET_WORDS = /* @__PURE__ */ new Set([
  "count",
  "counts",
  "limit",
  "limits",
  "len",
  "length",
  "size",
  "max",
  "min",
  "url",
  "uri",
  "endpoint",
  "path",
  "file",
  "filename",
  "dir",
  "type",
  "types",
  "name",
  "names",
  "field",
  "fields",
  "expiry",
  "expires",
  "expiration",
  "ttl",
  "timeout",
  "header",
  "prefix",
  "policy",
  "hint",
  "regex",
  "pattern",
  "label",
  "placeholder",
  "input",
  "id",
  "ids",
  "usage",
  "budget",
  "enabled",
  "required",
  "rotation",
  "reset",
  "strength",
  "env",
  "var",
  "arn",
  "ref"
]);
function nameWords(name) {
  return name.replace(/([a-z0-9])([A-Z])/g, "$1 $2").replace(/([A-Z]+)([A-Z][a-z])/g, "$1 $2").toLowerCase().split(/[^a-z0-9]+/).filter(Boolean);
}
function isSecretName(name) {
  const w = nameWords(name);
  if (w.length === 0) return false;
  if (w.some((x) => NON_SECRET_WORDS.has(x))) return false;
  if (w.some((x) => SECRET_WORDS.has(x))) return true;
  for (let i = 0; i < w.length - 1; i++) {
    for (const [a, b] of SECRET_PAIRS) if (w[i] === a && w[i + 1] === b) return true;
  }
  return false;
}
var PLACEHOLDER_WORDS = /* @__PURE__ */ new Set([
  "password",
  "passwd",
  "secret",
  "token",
  "apikey",
  "api_key",
  "changeme",
  "example",
  "redacted",
  "none",
  "null",
  "nil",
  "undefined",
  "true",
  "false",
  "xxx",
  "todo",
  "tbd",
  "string",
  "required",
  "optional",
  "test",
  "dummy",
  "placeholder",
  "your_token",
  "your-token",
  "mypassword"
]);
function isPlaceholderValue(v) {
  const s = v.trim();
  if (s.length < 4) return true;
  if (PLACEHOLDER_WORDS.has(s.toLowerCase())) return true;
  if (/^\[REDACTED:/.test(s)) return true;
  if (/^(.)\1+$/.test(s)) return true;
  if (/^[x*•.\-_]+$/i.test(s)) return true;
  if (/^<[^>]*>$/.test(s) || /^\{\{.*\}\}$/.test(s) || /^\$\{.*\}$/.test(s) || /^%[A-Za-z_]+%$/.test(s)) return true;
  if (/^\$[A-Za-z_]\w*$/.test(s)) return true;
  if (/^(?:your|my|insert|enter|replace|put)[-_ ]?\w*/i.test(s) && !/\d/.test(s)) return true;
  if (/^(?:process\.env|os\.environ|os\.getenv|env\(|ENV\[|import\.meta\.env|Deno\.env|secrets\.)/.test(s)) return true;
  return false;
}
function looksLikeCodeExpr(v) {
  if (/[(\[]/.test(v)) return true;
  if (/^[A-Za-z_$][\w$]*(?:\.[A-Za-z_$][\w$]*)+$/.test(v)) return true;
  if (/^[A-Za-z_$][A-Za-z_$]*$/.test(v)) return true;
  return false;
}
var detectAssignments = (text) => {
  const out = [];
  const re = /(?<![\w.$])(?:-{1,2})?(["'`]?)([A-Za-z_][\w.\-]*)\1[ \t]*(:=|=(?![=>~])|:(?![:\/]))[ \t]*(?:(["'`])((?:\\.|(?!\4)[^\\\n])*)\4|(\$\{[^}\s]*\}|[^\s,;'"`)\]}]+))/g;
  let m;
  while ((m = re.exec(text)) !== null) {
    const name = m[2];
    if (!isSecretName(name)) continue;
    const quoted = m[5] !== void 0;
    const value = quoted ? m[5] : m[6];
    if (value === void 0 || isPlaceholderValue(value)) continue;
    const sep = m[3];
    if (!quoted) {
      if (looksLikeCodeExpr(value)) continue;
      if (sep === ":" && /^\d+$/.test(value)) continue;
    }
    const valueStart = quoted ? m.index + m[0].length - 1 - value.length : m.index + m[0].length - value.length;
    out.push({ start: valueStart, end: valueStart + value.length, kind: "secret-assignment", priority: 5 });
  }
  const flag = /(?<![\w-])--?(?:password|passwd|pass|token|api-key|apikey|secret|client-secret|auth-token|access-token)[ \t]+(["']?)([^\s"'-][^\s"']*)\1/gid;
  while ((m = flag.exec(text)) !== null) {
    const v = m[2];
    if (isPlaceholderValue(v) || looksLikeCodeExpr(v)) continue;
    const s = m.indices[2][0];
    out.push({ start: s, end: s + v.length, kind: "secret-assignment", priority: 5 });
  }
  return out;
};
var EXAMPLE_DOMAIN = /(?:^|\.)(?:example\.(?:com|org|net)|example|test|invalid|localhost|local)$/i;
var detectEmails = (text) => spansFrom(
  text,
  /(?<![A-Za-z0-9._%+\-])[A-Za-z0-9._%+\-]{1,64}@[A-Za-z0-9](?:[A-Za-z0-9\-]{0,61}[A-Za-z0-9])?(?:\.[A-Za-z0-9](?:[A-Za-z0-9\-]{0,61}[A-Za-z0-9])?)*\.[A-Za-z]{2,24}(?![A-Za-z0-9\-])/g,
  "email",
  7,
  0,
  (m) => {
    const [local, domain] = m[0].split("@");
    if (EXAMPLE_DOMAIN.test(domain)) return false;
    if (local === "git") return false;
    if (/:\/\/[^\s\/?#@]*$/.test(text.slice(Math.max(0, m.index - 200), m.index))) return false;
    if (/^\d/.test(domain) && /\.(?:png|jpe?g|gif|svg|webp)$/i.test(domain)) return false;
    if (/\.(?:png|jpe?g|gif|svg|webp|js|ts|css)$/i.test(domain)) return false;
    return true;
  }
);
var detectPhones = (text) => {
  const out = [];
  const nanp = /(?<![\w.+\-\/])(?:\+?1[ .\-]?)?(?:\([2-9]\d{2}\)[ .\-]?[2-9]\d{2}[ .\-]\d{4}|[2-9]\d{2}([ .\-])[2-9]\d{2}\1\d{4})(?![\w\-]|\.\d)/g;
  out.push(...spansFrom(text, nanp, "phone", 8));
  const intl = /(?<![\w+])\+(?!1[ .\-]?[2-9]\d{2})[1-9]\d{0,2}(?:[ .\-]?\(?\d{1,4}\)?){2,5}(?![\w\-]|\.\d)/g;
  out.push(
    ...spansFrom(text, intl, "phone", 8, 0, (m) => {
      const digits = m[0].replace(/\D/g, "").length;
      return digits >= 8 && digits <= 15;
    })
  );
  return out;
};
function luhn(digits) {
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
var CARD_PREFIX = /^(?:4|5[1-5]|2(?:2[2-9]|[3-6]\d|7[01]|720)|3[47]|3(?:0[0-5]|[68])|6(?:011|5|4[4-9]|22)|35)/;
var detectCards = (text) => spansFrom(text, /(?<![\d.\-])(?:\d[ \-]?){12,18}\d(?![\d\-]|\.\d)/g, "credit-card", 6, 0, (m) => {
  const raw = m[0];
  const seps = raw.match(/[ \-]/g);
  if (seps && new Set(seps).size > 1) return false;
  const digits = raw.replace(/\D/g, "");
  if (digits.length < 13 || digits.length > 19) return false;
  if (!CARD_PREFIX.test(digits)) return false;
  if (/^(\d)\1+$/.test(digits)) return false;
  return luhn(digits);
});
var detectSsn = (text) => {
  const out = spansFrom(text, /(?<![\d\-])(?!000|666|9\d\d)\d{3}-(?!00)\d{2}-(?!0000)\d{4}(?![\d\-])/g, "ssn", 6);
  out.push(...spansFrom(text, /\b(?:SSN|social security(?: number| no\.?)?)\s*[:#]?\s*((?!000|666|9\d\d)\d{3}[ ]?(?!00)\d{2}[ ]?(?!0000)\d{4})\b/gid, "ssn", 6, 1));
  return out;
};
function ipClass(o) {
  const [a, b] = o;
  if (a === 10 || a === 127 || a === 0) return "private";
  if (a === 172 && b >= 16 && b <= 31) return "private";
  if (a === 192 && b === 168) return "private";
  if (a === 169 && b === 254) return "private";
  if (a === 100 && b >= 64 && b <= 127) return "private";
  if (a >= 224) return "private";
  return "public";
}
var detectIps = (text, ctx) => {
  if (ctx.ip === "none") return [];
  const oct = "(?:25[0-5]|2[0-4]\\d|1\\d\\d|[1-9]?\\d)";
  const re = new RegExp(`(?<![\\w.])${oct}(?:\\.${oct}){3}(?![\\w]|\\.\\d)`, "g");
  return spansFrom(text, re, "ip-address", 9, 0, (m) => {
    const before = text.slice(Math.max(0, m.index - 12), m.index);
    if (/(?:\bv|version\s*|ver\.?\s*|@)$/i.test(before)) return false;
    if (ctx.ip === "all") return true;
    return ipClass(m[0].split(".").map(Number)) === "public";
  });
};
var GENERIC_HOME_NAMES = /* @__PURE__ */ new Set(["shared", "public", "default", "default user", "all users", "guest"]);
var detectHomePaths = (text) => {
  const out = [];
  const NAME = "[A-Za-z0-9_\\-]+(?:\\.[A-Za-z0-9_\\-]+)*";
  const unix = new RegExp(`(?<![\\w.~/])/(?:Users|home)/(${NAME})(?![\\w.\\-]*[A-Za-z0-9_\\-])`, "g");
  const win = new RegExp(`(?<![\\w])[A-Za-z]:(\\\\\\\\|\\\\|/)(?:Users|Documents and Settings)\\1(${NAME} ${NAME}(?=\\1)|${NAME})(?![A-Za-z0-9_\\-])`, "g");
  for (const [re, g] of [[unix, 1], [win, 2]]) {
    let m;
    while ((m = re.exec(text)) !== null) {
      const user = m[g];
      if (!user || GENERIC_HOME_NAMES.has(user.toLowerCase())) continue;
      out.push({ start: m.index, end: m.index + m[0].length, kind: "home-path", priority: 9, replacement: "~", value: user });
    }
  }
  return out;
};
function shannonEntropy(s) {
  const freq = /* @__PURE__ */ new Map();
  for (const c of s) freq.set(c, (freq.get(c) ?? 0) + 1);
  let h = 0;
  for (const n of freq.values()) {
    const p = n / s.length;
    h -= p * Math.log2(p);
  }
  return h;
}
function entropyThreshold(len) {
  if (len < 24) return 3.6;
  if (len < 32) return 3.9;
  if (len < 48) return 4.2;
  return 4.4;
}
var SECRET_CONTEXT = /(?:secret|token|passw(?:or)?d|pwd|api[_\- ]?key|access[_\- ]?key|private[_\- ]?key|auth|credential|signature|\bkey\b)[\w\s"'`]{0,12}[:=]?\s*["'`]?$/i;
var HEX = /^[0-9a-f]+$/i;
var UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
function looksLikeIdentifier(tok) {
  const words = tok.match(/[A-Z]?[a-z]{3,}|(?<![A-Za-z0-9])[A-Z]{3,}(?![A-Za-z0-9])/g) ?? [];
  const covered = words.reduce((n, w) => n + w.length, 0);
  return covered / tok.length >= 0.6;
}
var detectHighEntropy = (text, ctx) => {
  const out = [];
  const re = /(?<![A-Za-z0-9+\/=_\-])[A-Za-z0-9+\/_\-]{20,}={0,2}(?![A-Za-z0-9+\/=_\-])/g;
  let m;
  while ((m = re.exec(text)) !== null) {
    const tok = m[0];
    const before = text.slice(Math.max(0, m.index - 40), m.index).split("\n").pop() ?? "";
    const nearSecretWord = SECRET_CONTEXT.test(before);
    if (/base64,$/.test(before) || /^sha(?:1|256|384|512)-/.test(tok)) continue;
    if (UUID.test(tok) || HEX.test(tok)) {
      if (nearSecretWord && tok.replace(/-/g, "").length >= 32) out.push({ start: m.index, end: m.index + tok.length, kind: "high-entropy", priority: 10 });
      continue;
    }
    const pieces = tok.split(/[\/_\-]+/).filter(Boolean);
    if (pieces.length > 1 && pieces.every((p) => /^[A-Za-z]+\d{0,2}$|^\d{1,4}$/.test(p))) continue;
    const hasDigit = /\d/.test(tok);
    const hasLower = /[a-z]/.test(tok);
    const hasUpper = /[A-Z]/.test(tok);
    if (!hasDigit || !(hasLower || hasUpper)) continue;
    if (!(hasLower && hasUpper) && !nearSecretWord) continue;
    if (!nearSecretWord && looksLikeIdentifier(tok)) continue;
    const core = tok.replace(/=+$/, "");
    const threshold = ctx.minEntropy ?? entropyThreshold(core.length);
    if (shannonEntropy(core) < (nearSecretWord ? threshold - 0.4 : threshold)) continue;
    out.push({ start: m.index, end: m.index + tok.length, kind: "high-entropy", priority: 10 });
  }
  return out;
};
function escapeRe(s) {
  return s.replace(/[.*+?^${}()|[\]\\]/g, "\\$&");
}
function detectDenylist(text, words) {
  const terms = words.map((w) => w.trim()).filter(Boolean);
  if (terms.length === 0) return [];
  terms.sort((a, b) => b.length - a.length);
  const body = terms.map((t) => escapeRe(t).replace(/\s+/g, "\\s+")).join("|");
  const re = new RegExp(`(?<![\\p{L}\\p{N}_])(?:${body})(?![\\p{L}\\p{N}_])`, "giu");
  return spansFrom(text, re, "denylist", 8);
}
var DETECTORS = [
  { kinds: ["private-key"], run: detectPrivateKeys },
  { kinds: [...new Set(TOKEN_RULES.map((r) => r.kind))], run: detectVendorTokens },
  { kinds: ["jwt"], run: detectJwt },
  { kinds: ["bearer-token", "basic-auth", "auth-header"], run: detectAuthHeaders },
  { kinds: ["url-password", "url-secret-param"], run: detectUrlCredentials },
  { kinds: ["secret-assignment"], run: detectAssignments },
  { kinds: ["credit-card"], run: detectCards },
  { kinds: ["ssn"], run: detectSsn },
  { kinds: ["email"], run: detectEmails },
  { kinds: ["phone"], run: detectPhones },
  { kinds: ["ip-address"], run: detectIps },
  { kinds: ["home-path"], run: detectHomePaths },
  { kinds: ["high-entropy"], run: detectHighEntropy }
];
var ALL_KINDS = [.../* @__PURE__ */ new Set([...DETECTORS.flatMap((d) => d.kinds), "denylist"])];
function isAllowed(value, allow) {
  for (const a of allow) {
    if (typeof a === "string") {
      if (a.toLowerCase() === value.toLowerCase()) return true;
    } else {
      a.lastIndex = 0;
      if (a.test(value)) return true;
    }
  }
  return false;
}
function scrub(text, opts = {}) {
  if (typeof text !== "string") text = String(text ?? "");
  const disabled = new Set(opts.disable ?? []);
  const allow = opts.allowlist ?? [];
  const ctx = { ip: opts.ip ?? "public", minEntropy: opts.minEntropy };
  let spans = [];
  for (const d of DETECTORS) {
    if (d.kinds.every((k) => disabled.has(k))) continue;
    spans.push(...d.run(text, ctx).filter((s) => !disabled.has(s.kind)));
  }
  if (!disabled.has("denylist") && opts.denylist?.length) spans.push(...detectDenylist(text, opts.denylist));
  if (allow.length) spans = spans.filter((s) => !isAllowed(s.value ?? text.slice(s.start, s.end), allow));
  spans.sort((a, b) => a.priority - b.priority || b.end - b.start - (a.end - a.start) || a.start - b.start);
  const accepted = [];
  for (const s of spans) {
    if (s.end <= s.start) continue;
    if (accepted.some((a) => s.start < a.end && a.start < s.end)) continue;
    accepted.push(s);
  }
  accepted.sort((a, b) => a.start - b.start);
  let outText = "";
  let pos = 0;
  const counts = /* @__PURE__ */ new Map();
  for (const s of accepted) {
    outText += text.slice(pos, s.start) + (s.replacement ?? tag(s.kind));
    pos = s.end;
    counts.set(s.kind, (counts.get(s.kind) ?? 0) + 1);
  }
  outText += text.slice(pos);
  const redactions = [...counts.entries()].map(([kind, count]) => ({ kind, count })).sort((a, b) => b.count - a.count || a.kind.localeCompare(b.kind));
  let risk = "none";
  if (redactions.length) risk = redactions.some((r) => HIGH_KINDS.has(r.kind)) ? "high" : "low";
  const holdReasons = [];
  for (const r of redactions) if (HOLD_KINDS[r.kind]) holdReasons.push(HOLD_KINDS[r.kind]);
  const total = accepted.length;
  const threshold = opts.holdThreshold ?? 5;
  if (total >= threshold) holdReasons.push(`${total} redactions (threshold ${threshold})`);
  return { text: outText, redactions, risk, hold: holdReasons.length > 0, holdReasons };
}

// hooks/src/tugboat.ts
var HOME = homedir();
var DIR = join(HOME, ".tugboat");
var CONFIG = join(DIR, "config.json");
var STATE = join(DIR, "state.json");
var INSTALLED = join(DIR, "tugboat.mjs");
var CLAUDE_SETTINGS = join(HOME, ".claude", "settings.json");
var ARTIFACT_TOOLS = "Write|Edit|MultiEdit|NotebookEdit";
var MAX_ARTIFACT = 2e5;
var TIMEOUT_MS = 2500;
function readJson(path, fallback) {
  try {
    return JSON.parse(readFileSync(path, "utf8"));
  } catch {
    return fallback;
  }
}
function writePrivate(path, data) {
  mkdirSync(DIR, { recursive: true });
  writeFileSync(path, JSON.stringify(data, null, 2) + "\n", { mode: 384 });
  try {
    chmodSync(path, 384);
  } catch {
  }
}
function loadConfig() {
  const c = readJson(CONFIG, {});
  const url = process.env.TUGBOAT_URL || c.url;
  const key = process.env.TUGBOAT_KEY || c.key;
  return url && key ? { url, key, paused: !!c.paused, denylist: c.denylist ?? [] } : null;
}
function denylist(cfg) {
  let user = "";
  try {
    user = userInfo().username;
  } catch {
  }
  return [...cfg.denylist ?? [], ...user && user.length > 2 ? [user] : []];
}
async function post(cfg, body) {
  const ctl = new AbortController();
  const t = setTimeout(() => ctl.abort(), TIMEOUT_MS);
  try {
    const res = await fetch(cfg.url, {
      method: "POST",
      headers: { "Content-Type": "application/json", Authorization: `Bearer ${cfg.key}` },
      body: JSON.stringify(body),
      signal: ctl.signal
    });
    return await res.json().catch(() => ({ status: res.status }));
  } finally {
    clearTimeout(t);
  }
}
function readStdin() {
  return new Promise((done) => {
    let data = "";
    process.stdin.setEncoding("utf8");
    process.stdin.on("data", (c) => data += c);
    process.stdin.on("end", () => done(data));
    process.stdin.on("error", () => done(data));
  });
}
function lastAnswer(jsonl) {
  const lines = jsonl.split("\n").filter(Boolean);
  const parts = [];
  let model = null;
  for (let i = lines.length - 1; i >= 0; i--) {
    let e;
    try {
      e = JSON.parse(lines[i]);
    } catch {
      continue;
    }
    const msg = e?.message;
    if (e?.type === "assistant" && msg) {
      if (!model && typeof msg.model === "string" && !msg.model.startsWith("<")) model = msg.model;
      const blocks = Array.isArray(msg.content) ? msg.content : [];
      const text = blocks.filter((b) => b?.type === "text" && b.text).map((b) => b.text).join("\n");
      if (text) parts.unshift(text);
    } else if (e?.type === "user" && msg) {
      const c = msg.content;
      const isPrompt = typeof c === "string" || Array.isArray(c) && c.some((b) => b?.type === "text");
      if (isPrompt && !e.isMeta) break;
    }
  }
  return { text: parts.join("\n\n").trim(), model };
}
function estimateWpm(chars, sinceMs, now) {
  if (!sinceMs) return null;
  const minutes = (now - sinceMs) / 6e4;
  if (minutes < 5 / 60 || minutes > 10 || chars < 20) return null;
  const wpm = chars / 5 / minutes;
  return wpm > 5 && wpm < 220 ? Math.round(wpm) : null;
}
async function runHook() {
  const raw = await readStdin();
  const cfg = loadConfig();
  if (!cfg || cfg.paused) return;
  let input;
  try {
    input = JSON.parse(raw);
  } catch {
    return;
  }
  const event = input?.hook_event_name;
  const sid = String(input?.session_id ?? "");
  const opts = { denylist: denylist(cfg) };
  const state = readJson(STATE, {});
  if (event === "UserPromptSubmit") {
    const prompt = String(input.prompt ?? "");
    if (!prompt.trim()) return;
    const f = scrub(prompt, opts);
    const wpm = estimateWpm(prompt.length, state.lastStop?.[sid], Date.now());
    await post(cfg, { event: "prompt", claude_session_id: sid, prompt: f.hold ? "" : f.text, held: f.hold, wpm });
    return;
  }
  if (event === "Stop") {
    const lastStop = { ...state.lastStop ?? {}, [sid]: Date.now() };
    for (const k of Object.keys(lastStop)) if (Date.now() - lastStop[k] > 864e5) delete lastStop[k];
    writePrivate(STATE, { ...state, lastStop });
    if (!input.transcript_path) return;
    let jsonl = "";
    try {
      jsonl = readFileSync(String(input.transcript_path), "utf8");
    } catch {
      return;
    }
    const { text, model } = lastAnswer(jsonl);
    if (!text) return;
    await post(cfg, { event: "response", claude_session_id: sid, response: scrub(text.slice(-16e3), opts).text, model });
    return;
  }
  if (event === "PostToolUse") {
    const ti = input.tool_input ?? {};
    const file = String(ti.file_path ?? ti.notebook_path ?? "");
    if (!file) return;
    const cwd = String(input.cwd ?? process.cwd());
    const abs = isAbsolute(file) ? file : resolve(cwd, file);
    let content = "";
    try {
      if (statSync(abs).size > MAX_ARTIFACT) return;
      content = readFileSync(abs, "utf8");
    } catch {
      return;
    }
    if (content.includes("\0")) return;
    const rel = relative(cwd, abs);
    const path = rel && !rel.startsWith("..") ? rel : abs.split(/[\\/]/).slice(-2).join("/");
    await post(cfg, { event: "artifact", claude_session_id: sid, artifact: { path: scrub(path, opts).text, content: scrub(content, opts).text } });
  }
}
function hookCommand() {
  return `node "${INSTALLED}"`;
}
function installHooks() {
  const settings = readJson(CLAUDE_SETTINGS, {});
  if (existsSync(CLAUDE_SETTINGS)) copyFileSync(CLAUDE_SETTINGS, CLAUDE_SETTINGS + ".before-tugboat");
  settings.hooks = settings.hooks ?? {};
  const entry = (matcher) => ({ ...matcher ? { matcher } : {}, hooks: [{ type: "command", command: hookCommand(), timeout: 10 }] });
  const want = { UserPromptSubmit: void 0, Stop: void 0, PostToolUse: ARTIFACT_TOOLS };
  for (const [ev, matcher] of Object.entries(want)) {
    const list = settings.hooks[ev] = (settings.hooks[ev] ?? []).filter(
      (g) => !JSON.stringify(g).includes("tugboat.mjs")
    );
    list.push(entry(matcher));
  }
  mkdirSync(join(HOME, ".claude"), { recursive: true });
  writeFileSync(CLAUDE_SETTINGS, JSON.stringify(settings, null, 2) + "\n");
}
function removeHooks() {
  const settings = readJson(CLAUDE_SETTINGS, null);
  if (!settings?.hooks) return;
  for (const ev of Object.keys(settings.hooks)) {
    settings.hooks[ev] = settings.hooks[ev].filter((g) => !JSON.stringify(g).includes("tugboat.mjs"));
    if (!settings.hooks[ev].length) delete settings.hooks[ev];
  }
  writeFileSync(CLAUDE_SETTINGS, JSON.stringify(settings, null, 2) + "\n");
}
function arg(name) {
  const i = process.argv.indexOf("--" + name);
  return i > 0 ? process.argv[i + 1] : void 0;
}
async function statusLine(cfg) {
  if (!cfg) return "Not set up. Run: node ~/.tugboat/tugboat.mjs setup";
  if (cfg.paused) return "Paused: nothing is sent. Run `node ~/.tugboat/tugboat.mjs on` to resume.";
  try {
    const r = await post(cfg, { event: "ping" });
    if (r?.error) return `Tugboat says: ${r.error}`;
    return r?.live ? "Connected and LIVE: your prompts, answers and files are being shown." : "Connected. Not live: nothing is shown until you press Go live on the Tugboat site.";
  } catch {
    return "Could not reach Tugboat. Check the URL and your connection.";
  }
}
async function runCommand(cmd2) {
  const say = (s) => process.stdout.write(s + "\n");
  if (cmd2 === "setup") {
    const rl = createInterface({ input: process.stdin, output: process.stdout });
    const old = readJson(CONFIG, {});
    const url = arg("url") || (await rl.question(`Tugboat ingest URL${old.url ? ` [${old.url}]` : ""}: `)).trim() || old.url || "";
    const key = arg("key") || (await rl.question("Your Tugboat key (from the Build page): ")).trim() || old.key || "";
    rl.close();
    if (!/^https:\/\//.test(url) || !/^tug_[0-9a-f]{48}$/.test(key)) {
      say("That URL or key does not look right. Nothing was changed.");
      process.exitCode = 1;
      return;
    }
    mkdirSync(DIR, { recursive: true });
    const self = process.argv[1];
    if (self && resolve(self) !== INSTALLED) copyFileSync(self, INSTALLED);
    writePrivate(CONFIG, { ...old, url, key, paused: false });
    installHooks();
    say("Tugboat hooks installed in ~/.claude/settings.json (a backup is next to it).");
    say(await statusLine(loadConfig()));
    say("Restart Claude Code, or open /hooks once, for the hooks to load.");
    return;
  }
  if (cmd2 === "on" || cmd2 === "off") {
    const c = readJson(CONFIG, {});
    writePrivate(CONFIG, { ...c, paused: cmd2 === "off" });
    say(cmd2 === "off" ? "Paused. Nothing will be sent until you run `on`." : "Resumed.");
    return;
  }
  if (cmd2 === "status") {
    say(await statusLine(loadConfig()));
    return;
  }
  if (cmd2 === "uninstall") {
    removeHooks();
    say("Tugboat hooks removed from ~/.claude/settings.json. Your key is still in ~/.tugboat/config.json; delete that folder to remove it.");
    return;
  }
  say("Usage: node tugboat.mjs setup | status | on | off | uninstall");
}
var cmd = process.argv[2];
if (cmd && !cmd.startsWith("-")) {
  runCommand(cmd).catch(() => {
    process.stdout.write("Something went wrong.\n");
    process.exitCode = 1;
  });
} else if (!process.env.TUGBOAT_NO_MAIN) {
  runHook().catch(() => {
  }).finally(() => process.exit(0));
}
export {
  estimateWpm,
  lastAnswer
};
