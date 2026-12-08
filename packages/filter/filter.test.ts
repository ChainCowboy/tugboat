import { test, describe } from 'node:test';
import assert from 'node:assert/strict';
import { scrub, isSecretName, shannonEntropy } from './filter.ts';

// ---------------------------------------------------------------------------
// Fake-secret factory. Every "secret" below is generated at runtime from a
// seeded PRNG and split prefixes, so no real (or even key-shaped) credential
// literal appears in this source file.
// ---------------------------------------------------------------------------
let seed = 0x5eed1234;
function rand(): number {
  // mulberry32
  seed |= 0;
  seed = (seed + 0x6d2b79f5) | 0;
  let t = Math.imul(seed ^ (seed >>> 15), 1 | seed);
  t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t;
  return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
}
const ALNUM = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789';
const UPPER_NUM = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ234567';
const HEXCH = '0123456789abcdef';
const URLSAFE = ALNUM + '-_';
function gen(n: number, alphabet = ALNUM): string {
  // Guarantee mixed classes so entropy-style checks are realistic.
  let s = '';
  for (let i = 0; i < n; i++) s += alphabet[Math.floor(rand() * alphabet.length)];
  return s;
}
const j = (...parts: string[]) => parts.join('');
const b64url = (o: object) => Buffer.from(JSON.stringify(o)).toString('base64url');

const has = (r: ReturnType<typeof scrub>, kind: string) => r.redactions.some((x) => x.kind === kind);
const count = (r: ReturnType<typeof scrub>, kind: string) => r.redactions.find((x) => x.kind === kind)?.count ?? 0;

/** Assert the secret is gone and the expected placeholder is present. */
function expectRedacted(input: string, secret: string, kind: string) {
  const r = scrub(input);
  assert.ok(!r.text.includes(secret), `secret leaked for ${kind}: ${r.text}`);
  assert.ok(r.text.includes(`[REDACTED:${kind}]`), `expected [REDACTED:${kind}] in: ${r.text} (got ${JSON.stringify(r.redactions)})`);
  return r;
}

/** Assert nothing was redacted. */
function expectClean(input: string, opts?: Parameters<typeof scrub>[1]) {
  const r = scrub(input, opts);
  assert.equal(r.text, input, `unexpected redaction: ${r.text}  ${JSON.stringify(r.redactions)}`);
  assert.deepEqual(r.redactions, []);
  assert.equal(r.risk, 'none');
  assert.equal(r.hold, false);
}

// ---------------------------------------------------------------------------
describe('vendor keys and tokens', () => {
  test('Anthropic API key', () => {
    const k = j('sk-', 'ant-', 'api03-', gen(93, URLSAFE), 'AA');
    expectRedacted(`use ${k} for the call`, k, 'anthropic-key');
  });
  test('Anthropic admin key', () => {
    const k = j('sk-', 'ant-', 'admin01-', gen(90, URLSAFE));
    expectRedacted(`ADMIN=${k}`, k, 'anthropic-key');
  });
  test('OpenAI project and legacy keys', () => {
    const p = j('sk-', 'proj-', gen(48, URLSAFE), 'T3Blbk', 'FJ', gen(48, URLSAFE));
    expectRedacted(`openai key ${p}`, p, 'openai-key');
    const legacy = j('sk-', gen(48));
    expectRedacted(`key: "${legacy}"`, legacy, 'openai-key');
  });
  test('AWS access key id and secret access key', () => {
    const id = j('AK', 'IA', gen(16, UPPER_NUM));
    expectRedacted(`aws id ${id} here`, id, 'aws-access-key');
    const tmp = j('AS', 'IA', gen(16, UPPER_NUM));
    expectRedacted(`temp creds ${tmp}`, tmp, 'aws-access-key');
    const secret = gen(40, ALNUM + '/+');
    const r = expectRedacted(`aws_secret_access_key = ${secret}`, secret, 'aws-secret-key');
    assert.equal(r.risk, 'high');
  });
  test('GCP API key, OAuth token, client secret', () => {
    const k = j('AI', 'za', gen(35, URLSAFE));
    expectRedacted(`maps key ${k}`, k, 'gcp-api-key');
    const t = j('ya', '29.', gen(60, URLSAFE));
    expectRedacted(`gcloud printed ${t}`, t, 'gcp-oauth-token');
    const c = j('GOC', 'SPX-', gen(28, URLSAFE));
    expectRedacted(`client secret ${c}`, c, 'gcp-client-secret');
  });
  test('GCP service account JSON private key', () => {
    const body = gen(64, ALNUM + '+/');
    const sa = `{"type": "service_account", "private_key": "-----BEGIN ${'PRIVATE'} KEY-----\\n${body}\\n-----END ${'PRIVATE'} KEY-----\\n"}`;
    const r = expectRedacted(sa, body, 'private-key');
    assert.equal(r.hold, true);
  });
  test('Azure storage connection string, SAS signature, client secret', () => {
    const acct = gen(86, ALNUM + '+/') + '==';
    const cs = `DefaultEndpointsProtocol=https;AccountName=demo;AccountKey=${acct};EndpointSuffix=core.windows.net`;
    const r = expectRedacted(cs, acct, 'azure-storage-key');
    assert.ok(r.text.includes('AccountName=demo'));
    const sig = gen(43, ALNUM) + '%3D';
    expectRedacted(`https://demo.blob.core.windows.net/c/f.txt?sv=2022-11-02&sp=r&sig=${sig}`, sig, 'azure-sas-signature');
    const cli = j(gen(3), '8Q~', gen(34, ALNUM + '_-'));
    expectRedacted(`entra secret ${cli}`, cli, 'azure-client-secret');
  });
  test('Stripe secret, restricted, webhook keys', () => {
    const sk = j('sk_', 'live_', gen(99));
    expectRedacted(`stripe.api_key = '${sk}'`, sk, 'stripe-key');
    const rk = j('rk_', 'test_', gen(24));
    expectRedacted(`${rk}`, rk, 'stripe-key');
    const wh = j('wh', 'sec_', gen(32));
    expectRedacted(`webhook ${wh}`, wh, 'stripe-webhook-secret');
  });
  test('GitHub classic and fine-grained tokens', () => {
    for (const pre of ['ghp_', 'gho_', 'ghu_', 'ghs_', 'ghr_']) {
      const t = j(pre, gen(36));
      expectRedacted(`token ${t}`, t, 'github-token');
    }
    const fg = j('github_', 'pat_', gen(22), '_', gen(59));
    expectRedacted(`gh auth with ${fg}`, fg, 'github-token');
  });
  test('GitLab tokens', () => {
    const t = j('gl', 'pat-', gen(20, URLSAFE));
    expectRedacted(`gitlab ${t}`, t, 'gitlab-token');
    const runner = j('GR13', '48941', gen(20, URLSAFE));
    expectRedacted(`runner ${runner}`, runner, 'gitlab-token');
  });
  test('Slack tokens and webhook URLs', () => {
    const bot = j('xo', 'xb-', '1234567890', '-', '1234567890123', '-', gen(24));
    expectRedacted(`slack ${bot}`, bot, 'slack-token');
    const hook = j('https://hooks.', 'slack.com/services/', 'T', gen(10, UPPER_NUM), '/B', gen(10, UPPER_NUM), '/', gen(24));
    expectRedacted(`post to ${hook}`, hook, 'slack-webhook');
  });
  test('Twilio API key SID', () => {
    const t = j('S', 'K', gen(32, HEXCH));
    expectRedacted(`twilio ${t}`, t, 'twilio-key');
  });
  test('SendGrid', () => {
    const t = j('S', 'G.', gen(22, URLSAFE), '.', gen(43, URLSAFE));
    expectRedacted(`sendgrid ${t}`, t, 'sendgrid-key');
  });
  test('npm tokens and .npmrc auth', () => {
    const t = j('np', 'm_', gen(36));
    expectRedacted(`npm ${t}`, t, 'npm-token');
    const raw = gen(30);
    const r = expectRedacted(`//registry.npmjs.org/:_authToken=${raw}`, raw, 'npm-token');
    assert.ok(r.text.startsWith('//registry.npmjs.org/:_authToken='));
  });
  test('PyPI tokens', () => {
    const t = j('py', 'pi-', 'AgEIcHlwaS5vcmc', gen(70, URLSAFE));
    expectRedacted(`twine ${t}`, t, 'pypi-token');
  });
});

describe('JWT and auth headers', () => {
  test('JWT', () => {
    const jwt = [b64url({ alg: 'HS256', typ: 'JWT' }), b64url({ sub: '1234567890', name: 'Fake User', iat: 1516239022 }), gen(43, URLSAFE)].join('.');
    expectRedacted(`decode ${jwt} please`, jwt, 'jwt');
  });
  test('Bearer header keeps the scheme', () => {
    const t = gen(40, URLSAFE);
    const r = expectRedacted(`curl -H "Authorization: Bearer ${t}" https://api.dev/x`, t, 'bearer-token');
    assert.ok(r.text.includes('Authorization: Bearer [REDACTED:bearer-token]'));
  });
  test('Bearer header with a JWT is reported as jwt', () => {
    const jwt = [b64url({ alg: 'RS256' }), b64url({ sub: 'abc', exp: 1900000000 }), gen(40, URLSAFE)].join('.');
    expectRedacted(`Authorization: Bearer ${jwt}`, jwt, 'jwt');
  });
  test('Basic auth header (base64 user:pass)', () => {
    const cred = Buffer.from(`admin:${gen(12)}`).toString('base64');
    expectRedacted(`Authorization: Basic ${cred}`, cred, 'basic-auth');
  });
  test('X-Api-Key header', () => {
    const t = gen(32);
    expectRedacted(`X-Api-Key: ${t}`, t, 'auth-header');
  });
});

describe('private keys', () => {
  const kinds = ['RSA ', 'EC ', 'OPENSSH ', 'ENCRYPTED ', 'DSA ', ''];
  for (const k of kinds) {
    test(`${k || 'PKCS8 '}PRIVATE KEY block`, () => {
      const body = Array.from({ length: 5 }, () => gen(64, ALNUM + '+/')).join('\n');
      const block = `-----BEGIN ${k}PRIVATE KEY-----\n${body}\n-----END ${k}PRIVATE KEY-----`;
      const r = expectRedacted(`here is my key:\n${block}\nthanks`, body.slice(0, 20), 'private-key');
      assert.ok(r.text.endsWith('\nthanks'));
      assert.equal(r.hold, true);
      assert.equal(r.risk, 'high');
    });
  }
  test('PGP private key block', () => {
    const body = gen(200, ALNUM + '+/');
    const block = `-----BEGIN PGP PRIVATE KEY BLOCK-----\n\n${body}\n-----END PGP PRIVATE KEY BLOCK-----`;
    expectRedacted(block, body, 'private-key');
  });
  test('truncated key block (no END) is redacted to the end', () => {
    const body = gen(120, ALNUM + '+/');
    const r = expectRedacted(`oops -----BEGIN RSA PRIVATE KEY-----\n${body}`, body, 'private-key');
    assert.equal(r.text, 'oops [REDACTED:private-key]');
    assert.equal(r.hold, true);
  });
  test('public certificates are not redacted', () => {
    expectClean('-----BEGIN CERTIFICATE-----\nMIIB\n-----END CERTIFICATE-----');
  });
});

describe('connection strings and URL credentials', () => {
  test('postgres URL keeps user and host, drops password', () => {
    const pw = gen(16);
    const r = expectRedacted(`DATABASE_URL=postgres://app_user:${pw}@db.internal:5432/prod`, pw, 'url-password');
    assert.ok(r.text.includes('postgres://app_user:[REDACTED:url-password]@db.internal:5432/prod'));
  });
  test('mongodb+srv, redis with empty user, amqp', () => {
    const a = gen(14);
    expectRedacted(`mongodb+srv://admin:${a}@cluster0.mongodb.net/test`, a, 'url-password');
    const b = gen(14);
    expectRedacted(`redis://:${b}@cache:6379/0`, b, 'url-password');
    const c = gen(10);
    expectRedacted(`amqp://guest:${c}@rabbit/`, c, 'url-password');
  });
  test('secret query parameters', () => {
    const t = gen(32);
    expectRedacted(`https://api.service.io/v1/data?access_token=${t}&page=2`, t, 'url-secret-param');
  });
  test('URL without password is untouched', () => {
    expectClean('see https://user@github.com/org/repo and https://example.com/a?page=2&sort=desc');
  });
});

describe('secret-looking assignments', () => {
  test('.env style', () => {
    const v = gen(18);
    const r = expectRedacted(`DB_PASSWORD=${v}\nDB_HOST=localhost`, v, 'secret-assignment');
    assert.ok(r.text.includes('DB_PASSWORD=[REDACTED:secret-assignment]'));
    assert.ok(r.text.includes('DB_HOST=localhost'));
  });
  test('export with quotes, JSON, YAML, CLI flag', () => {
    const a = gen(20);
    expectRedacted(`export API_KEY="${a}"`, a, 'secret-assignment');
    const b = 'hunter2!' + gen(4);
    expectRedacted(`{"client_secret": "${b}"}`, b, 'secret-assignment');
    const c = 'pa55' + gen(6);
    expectRedacted(`database:\n  password: ${c}\n`, c, 'secret-assignment');
    const d = 'Tr0ub4dor' + gen(3);
    expectRedacted(`mysql --password=${d} -h db`, d, 'secret-assignment');
    const e = 'S3cr3t' + gen(4);
    expectRedacted(`./deploy --token ${e}`, e, 'secret-assignment');
  });
  test('camelCase names', () => {
    const v = 'xY7' + gen(12);
    expectRedacted(`const apiKey = '${v}';`, v, 'secret-assignment');
  });
  test('isSecretName', () => {
    for (const n of ['SECRET', 'GITHUB_TOKEN', 'db_password', 'apiKey', 'x-api-key', 'AWS_SECRET_ACCESS_KEY', 'clientSecret', 'SENTRY_DSN', 'PRIVATE_KEY'])
      assert.equal(isSecretName(n), true, n);
    for (const n of ['MAX_TOKENS', 'TOKEN_URL', 'author', 'PASSWORD_MIN_LENGTH', 'tokenizer', 'key', 'monkey', 'token_count', 'SECRET_NAME', 'passive'])
      assert.equal(isSecretName(n), false, n);
  });
  test('placeholders and code expressions are not redacted', () => {
    expectClean('API_KEY=<your-api-key>\nTOKEN=${GITHUB_TOKEN}\nSECRET=xxxxxxxx\nPASSWORD=changeme\nDB_PASSWORD=');
    expectClean('const token = await getToken();\nconst password = req.body.password;\nif (password === "") return;');
    expectClean('const apiKey = process.env.API_KEY;\nheaders: { token }\nmax_tokens: 4096');
    expectClean('const { password } = form;\nuser.password = hash;');
  });
});

describe('generic high-entropy strings', () => {
  test('unknown random token is redacted and held', () => {
    const t = gen(40);
    const r = expectRedacted(`set the header to ${t} and retry`, t, 'high-entropy');
    assert.equal(r.hold, true);
    assert.ok(r.holdReasons.some((x) => x.includes('high-entropy')));
  });
  test('git SHAs and UUIDs are kept', () => {
    expectClean('revert commit 3f2c1a9b8e7d6c5b4a39281706f5e4d3c2b1a098 and also 3f2c1a9');
    expectClean('request id 123e4567-e89b-12d3-a456-426614174000 failed');
    expectClean('sha256: e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855');
  });
  test('hex / UUID next to a secret word IS redacted', () => {
    const hex = gen(32, HEXCH);
    expectRedacted(`the twilio auth token is ${hex}`, hex, 'high-entropy');
    const uuid = '9f1c2d3e-4b5a-4c6d-8e7f-0a1b2c3d4e5f';
    expectRedacted(`heroku api key ${uuid}`, uuid, 'high-entropy');
  });
  test('identifiers, paths, lockfile hashes, data URIs are kept', () => {
    expectClean('rename getUserByIdForAuthentication2 to ReactDOMServerRenderStream18 in src/components/v2/HeaderNavBar.tsx');
    expectClean('install eslint-plugin-react-hooks@4.6.0 and x86_64-unknown-linux-gnu toolchain; see TS2345ArgumentOfTypeError');
    expectClean('"integrity": "sha512-' + 'q4Vn3ZD1pU4x5V0gF0QXq8m2t9k3Jdj5WfK0ZrA0bQ7hV3sYv0aI2YyY0k2xXwA6p3m9dZq1N8sQ4v2LrZ0vRg=="');
    expectClean('<img src="data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk">');
  });
  test('entropy helper', () => {
    assert.equal(shannonEntropy('aaaa'), 0);
    assert.equal(shannonEntropy('abcd'), 2);
  });
});

describe('PII', () => {
  test('email addresses', () => {
    expectRedacted('ping jane.doe+streams@acme-corp.io about it', 'jane.doe+streams@acme-corp.io', 'email');
  });
  test('emails inside URL query strings are still caught', () => {
    expectRedacted('https://app.io/invite?email=jane@acme-corp.io&x=1', 'jane@acme-corp.io', 'email');
  });
  test('example/test emails, git SSH, retina assets are kept', () => {
    expectClean('user@example.com, a@b.test, git@github.com:org/repo.git, logo@2x.png, npm i @types/node');
  });
  test('phone numbers', () => {
    for (const p of ['(512) 555-0182', '512-555-0182', '+1 512.555.0182', '+44 20 7946 0958', '+49 30 901820']) {
      expectRedacted(`call me at ${p} tomorrow`, p, 'phone');
    }
  });
  test('non-phone numbers are kept', () => {
    expectClean('timestamp 1700000000 and 1700000000123, port 8080, range 100-200, date 2024-01-15, version 10.2.3, 3.14159');
  });
  test('credit cards (Luhn-checked)', () => {
    for (const c of ['4111 1111 1111 1111', '5500-0000-0000-0004', '378282246310005', '6011111111111117']) {
      const r = expectRedacted(`card ${c} exp 12/29`, c, 'credit-card');
      assert.equal(r.hold, true);
    }
  });
  test('Luhn-failing and non-card digit runs are kept', () => {
    expectClean('order 4111 1111 1111 1112 and id 1234567890123456');
  });
  test('US SSN', () => {
    const r = expectRedacted('my ssn is 123-45-6789', '123-45-6789', 'ssn');
    assert.equal(r.hold, true);
    expectRedacted('SSN: 123456789', '123456789', 'ssn');
  });
  test('invalid SSNs are kept', () => {
    expectClean('codes 000-12-3456, 666-12-3456, 900-12-3456, 123-00-4567');
  });
  test('IPv4: public redacted by default, private kept', () => {
    const r = expectRedacted('server at 203.0.113.42 and db at 10.0.0.5 and 192.168.1.10', '203.0.113.42', 'ip-address');
    assert.ok(r.text.includes('10.0.0.5') && r.text.includes('192.168.1.10') && r.text.includes('127.0.0.1') === false);
    assert.equal(count(r, 'ip-address'), 1);
  });
  test('IPv4 modes all / none', () => {
    assert.equal(count(scrub('10.0.0.5 and 8.8.8.8', { ip: 'all' }), 'ip-address'), 2);
    expectClean('10.0.0.5 and 8.8.8.8', { ip: 'none' });
  });
  test('version numbers are not IPs', () => {
    expectClean('upgrade to v1.2.3.4 (version 2.0.0.1) and node 20.11.1');
  });
});

describe('home directory paths', () => {
  test('macOS, Linux, Windows usernames become ~', () => {
    let r = scrub('open /Users/evanb/code/app/src/index.ts');
    assert.equal(r.text, 'open ~/code/app/src/index.ts');
    assert.ok(has(r, 'home-path'));
    r = scrub('cd /home/jdoe/projects && ls /home/jdoe');
    assert.equal(r.text, 'cd ~/projects && ls ~');
    r = scrub('C:\\Users\\John Smith\\Desktop\\notes.txt and C:/Users/jsmith/AppData');
    assert.equal(r.text, '~\\Desktop\\notes.txt and ~/AppData');
    r = scrub('{"cwd": "C:\\\\Users\\\\jsmith\\\\repo"}');
    assert.equal(r.text, '{"cwd": "~\\\\repo"}');
    assert.equal(scrub('logs in /home/bob.').text, 'logs in ~.');
  });
  test('paths without usernames are kept', () => {
    expectClean('edit src/app/home/page.tsx, /usr/local/bin/node, /Users/Shared/data, ./home/user-guide.md, /var/log/syslog');
  });
  test('home paths are low risk and do not hold', () => {
    const r = scrub('/Users/evanb/a');
    assert.equal(r.risk, 'low');
    assert.equal(r.hold, false);
  });
});

describe('denylist and allowlist', () => {
  test('denylist is case-insensitive and whole-word', () => {
    const r = scrub('Working on the ACME Corp launch for acme; Acmeville is fine; project bluebird too', {
      denylist: ['Acme Corp', 'acme', 'Project Bluebird'],
    });
    assert.equal(r.text, 'Working on the [REDACTED:denylist] launch for [REDACTED:denylist]; Acmeville is fine; [REDACTED:denylist] too');
    assert.equal(count(r, 'denylist'), 3);
    assert.equal(r.risk, 'low');
  });
  test('denylist handles regex metacharacters', () => {
    assert.equal(scrub('ask C++ Labs (c++ labs)', { denylist: ['C++ Labs'] }).text, 'ask [REDACTED:denylist] ([REDACTED:denylist])');
  });
  test('allowlist strings and regexes suppress redaction', () => {
    expectClean('email support@outlier.bet', { allowlist: ['SUPPORT@outlier.bet'] });
    expectClean('team: a@outlier.bet, b@outlier.bet', { allowlist: [/@outlier\.bet$/] });
    const r = scrub('a@outlier.bet and x@other.io', { allowlist: [/@outlier\.bet$/] });
    assert.equal(r.text, 'a@outlier.bet and [REDACTED:email]');
  });
  test('disable switches detectors off', () => {
    expectClean('mail me: jane@acme.io', { disable: ['email'] });
  });
});

describe('risk and hold logic', () => {
  test('clean prompt', () => {
    const r = scrub('Refactor the login form to use React Hook Form and add zod validation.');
    assert.deepEqual(r, { text: 'Refactor the login form to use React Hook Form and add zod validation.', redactions: [], risk: 'none', hold: false, holdReasons: [] });
  });
  test('a single known-format key: high risk, redacted, not held', () => {
    const r = scrub(`use ${j('gh', 'p_', gen(36))}`);
    assert.equal(r.risk, 'high');
    assert.equal(r.hold, false);
  });
  test('low-risk PII only: low risk, not held', () => {
    const r = scrub('email jane@acme.io or call 512-555-0182');
    assert.equal(r.risk, 'low');
    assert.equal(r.hold, false);
  });
  test('many redactions trigger hold (default threshold 5)', () => {
    const emails = Array.from({ length: 5 }, (_, i) => `user${i}@acme.io`).join(', ');
    const r = scrub(`notify ${emails}`);
    assert.equal(count(r, 'email'), 5);
    assert.equal(r.hold, true);
    assert.ok(r.holdReasons[0].includes('5 redactions'));
    assert.equal(scrub(`notify ${emails}`, { holdThreshold: 10 }).hold, false);
  });
  test('redactions are counted per kind', () => {
    const r = scrub(`a@acme.io b@acme.io ${j('AK', 'IA', gen(16, UPPER_NUM))}`);
    assert.deepEqual(r.redactions, [
      { kind: 'email', count: 2 },
      { kind: 'aws-access-key', count: 1 },
    ]);
  });
  test('specific detector wins over generic on overlap', () => {
    const k = j('sk', '_live_', gen(30));
    const r = scrub(`STRIPE_SECRET_KEY=${k}`);
    assert.equal(r.text, 'STRIPE_SECRET_KEY=[REDACTED:stripe-key]');
  });
});

describe('false-positive corpus: ordinary prompts stay untouched', () => {
  const corpus = [
    'Can you add a dark mode toggle to the settings page? Keep the existing Tailwind classes.',
    'Fix the bug where useEffect runs twice in development; it is React 18 StrictMode.',
    'function add(a: number, b: number): number { return a + b; }\nexport default add;',
    'Bump typescript from 5.4.5 to 5.6.2 and next from 14.2.3 to 15.0.1',
    'Run `git rebase -i HEAD~3` then `git push --force-with-lease origin feature/login`',
    'The API returns {"status": "ok", "count": 42, "items": []} on success.',
    'Use the token bucket algorithm to rate limit requests to 100 per minute.',
    'Rotate the password policy: minimum 12 characters, one symbol.',
    'Set PASSWORD_MIN_LENGTH=12 and MAX_TOKENS=4096 and TOKEN_URL=https://auth.myapp.dev/token',
    'Write a regex for emails like name@example.com and phone numbers like 555-0100.',
    'docker run -p 3000:3000 -e NODE_ENV=production myimage:latest',
    'SELECT id, email FROM users WHERE created_at > NOW() - INTERVAL 7 DAY LIMIT 50;',
    'The Bearer authentication scheme sends a token in the Authorization header.',
    'kubectl get pods -n kube-system -o wide | grep coredns',
    'import { createHash } from "node:crypto"; const h = createHash("sha256").update(buf).digest("hex");',
    'Our north star metric grew 3.5x QoQ; the CAC payback is 7 months.',
    'Cite RFC 7519 section 4.1 and ISO 8601 dates like 2026-12-07T10:00:00Z.',
  ];
  for (const p of corpus) test(p.slice(0, 50), () => expectClean(p));
});

describe('robustness', () => {
  test('empty and non-string input', () => {
    assert.equal(scrub('').text, '');
    // @ts-expect-error runtime guard
    assert.equal(scrub(undefined).text, '');
  });
  test('large input is handled quickly', () => {
    const big = 'lorem ipsum dolor sit amet 1.2.3 '.repeat(20000) + j('gh', 'p_', gen(36));
    const t0 = performance.now();
    const r = scrub(big);
    assert.ok(performance.now() - t0 < 2000, 'too slow');
    assert.ok(has(r, 'github-token'));
  });
  test('pathological inputs do not hang', () => {
    const t0 = performance.now();
    scrub('a'.repeat(50000));
    scrub('a=b '.repeat(10000));
    scrub('-'.repeat(20000) + 'BEGIN');
    scrub('1 '.repeat(20000));
    scrub('x@'.repeat(10000));
    assert.ok(performance.now() - t0 < 3000, 'too slow');
  });
});
