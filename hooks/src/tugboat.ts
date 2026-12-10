/**
 * Tugboat for Claude Code: one script, two jobs.
 *
 * 1. As a Claude Code hook (no arguments, hook JSON on stdin) it sends to Tugboat:
 *    - UserPromptSubmit: the prompt, scrubbed, plus an estimated typing speed
 *    - Stop: Claude's answer, scrubbed, plus the model that wrote it
 *    - PostToolUse on Write/Edit/MultiEdit/NotebookEdit: the file Claude changed (an "artifact"), scrubbed
 *    It never prints to stdout (Claude Code would add that to the conversation), never blocks
 *    Claude, and always exits 0. Nothing is shown to anyone unless you went live on the Tugboat site.
 *
 * 2. As a command: `node tugboat.mjs setup | status | on | off | uninstall`.
 */
import { readFileSync, writeFileSync, mkdirSync, existsSync, copyFileSync, chmodSync, statSync } from 'node:fs';
import { homedir, userInfo } from 'node:os';
import { join, relative, isAbsolute, resolve, dirname } from 'node:path';
import { createInterface } from 'node:readline/promises';
import { scrub } from '../../packages/filter/filter.ts';

const HOME = homedir();
const DIR = join(HOME, '.tugboat');
const CONFIG = join(DIR, 'config.json');
const STATE = join(DIR, 'state.json');
const INSTALLED = join(DIR, 'tugboat.mjs');
const CLAUDE_SETTINGS = join(HOME, '.claude', 'settings.json');
const ARTIFACT_TOOLS = 'Write|Edit|MultiEdit|NotebookEdit';
const MAX_ARTIFACT = 200_000;
const TIMEOUT_MS = 2500;

type Config = { url: string; key: string; paused?: boolean; denylist?: string[] };

function readJson<T>(path: string, fallback: T): T {
  try {
    return JSON.parse(readFileSync(path, 'utf8')) as T;
  } catch {
    return fallback;
  }
}

function writePrivate(path: string, data: unknown) {
  mkdirSync(DIR, { recursive: true });
  writeFileSync(path, JSON.stringify(data, null, 2) + '\n', { mode: 0o600 });
  try { chmodSync(path, 0o600); } catch { /* Windows */ }
}

function loadConfig(): Config | null {
  const c = readJson<Partial<Config>>(CONFIG, {});
  const url = process.env.TUGBOAT_URL || c.url;
  const key = process.env.TUGBOAT_KEY || c.key;
  return url && key ? { url, key, paused: !!c.paused, denylist: c.denylist ?? [] } : null;
}

function denylist(cfg: Config) {
  let user = '';
  try { user = userInfo().username; } catch { /* ignore */ }
  return [...(cfg.denylist ?? []), ...(user && user.length > 2 ? [user] : [])];
}

async function post(cfg: Config, body: Record<string, unknown>): Promise<any> {
  const ctl = new AbortController();
  const t = setTimeout(() => ctl.abort(), TIMEOUT_MS);
  try {
    const res = await fetch(cfg.url, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json', Authorization: `Bearer ${cfg.key}` },
      body: JSON.stringify(body),
      signal: ctl.signal,
    });
    return await res.json().catch(() => ({ status: res.status }));
  } finally {
    clearTimeout(t);
  }
}

function readStdin(): Promise<string> {
  return new Promise((done) => {
    let data = '';
    process.stdin.setEncoding('utf8');
    process.stdin.on('data', (c) => (data += c));
    process.stdin.on('end', () => done(data));
    process.stdin.on('error', () => done(data));
  });
}

/** Claude's answer for the turn that just ended, and the model, read from the local transcript. */
export function lastAnswer(jsonl: string): { text: string; model: string | null } {
  const lines = jsonl.split('\n').filter(Boolean);
  const parts: string[] = [];
  let model: string | null = null;
  for (let i = lines.length - 1; i >= 0; i--) {
    let e: any;
    try { e = JSON.parse(lines[i]); } catch { continue; }
    const msg = e?.message;
    if (e?.type === 'assistant' && msg) {
      if (!model && typeof msg.model === 'string' && !msg.model.startsWith('<')) model = msg.model;
      const blocks = Array.isArray(msg.content) ? msg.content : [];
      const text = blocks.filter((b: any) => b?.type === 'text' && b.text).map((b: any) => b.text).join('\n');
      if (text) parts.unshift(text);
    } else if (e?.type === 'user' && msg) {
      const c = msg.content;
      const isPrompt = typeof c === 'string' || (Array.isArray(c) && c.some((b: any) => b?.type === 'text'));
      if (isPrompt && !e.isMeta) break; // reached the builder's prompt: this turn is complete
    }
  }
  return { text: parts.join('\n\n').trim(), model };
}

/** Rough typing speed: prompt length over the time since Claude last finished. Labelled an estimate on the site. */
export function estimateWpm(chars: number, sinceMs: number | undefined, now: number): number | null {
  if (!sinceMs) return null;
  const minutes = (now - sinceMs) / 60000;
  if (minutes < 5 / 60 || minutes > 10 || chars < 20) return null;
  const wpm = chars / 5 / minutes;
  return wpm > 5 && wpm < 220 ? Math.round(wpm) : null;
}

async function runHook() {
  const raw = await readStdin();
  const cfg = loadConfig();
  if (!cfg || cfg.paused) return;
  let input: any;
  try { input = JSON.parse(raw); } catch { return; } // never print the input: it may hold a prompt
  const event = input?.hook_event_name;
  const sid = String(input?.session_id ?? '');
  const opts = { denylist: denylist(cfg) };
  const state = readJson<{ lastStop?: Record<string, number> }>(STATE, {});

  if (event === 'UserPromptSubmit') {
    const prompt = String(input.prompt ?? '');
    if (!prompt.trim()) return;
    const f = scrub(prompt, opts);
    const wpm = estimateWpm(prompt.length, state.lastStop?.[sid], Date.now());
    await post(cfg, { event: 'prompt', claude_session_id: sid, prompt: f.hold ? '' : f.text, held: f.hold, wpm });
    return;
  }

  if (event === 'Stop') {
    const lastStop = { ...(state.lastStop ?? {}), [sid]: Date.now() };
    for (const k of Object.keys(lastStop)) if (Date.now() - lastStop[k] > 86_400_000) delete lastStop[k];
    writePrivate(STATE, { ...state, lastStop });
    if (!input.transcript_path) return;
    let jsonl = '';
    try { jsonl = readFileSync(String(input.transcript_path), 'utf8'); } catch { return; }
    const { text, model } = lastAnswer(jsonl);
    if (!text) return;
    await post(cfg, { event: 'response', claude_session_id: sid, response: scrub(text.slice(-16000), opts).text, model });
    return;
  }

  if (event === 'PostToolUse') {
    const ti = input.tool_input ?? {};
    const file = String(ti.file_path ?? ti.notebook_path ?? '');
    if (!file) return;
    const cwd = String(input.cwd ?? process.cwd());
    const abs = isAbsolute(file) ? file : resolve(cwd, file);
    let content = '';
    try {
      if (statSync(abs).size > MAX_ARTIFACT) return;
      content = readFileSync(abs, 'utf8');
    } catch { return; }
    if (content.includes('\u0000')) return; // binary
    const rel = relative(cwd, abs);
    const path = rel && !rel.startsWith('..') ? rel : abs.split(/[\\/]/).slice(-2).join('/');
    await post(cfg, { event: 'artifact', claude_session_id: sid, artifact: { path: scrub(path, opts).text, content: scrub(content, opts).text } });
  }
}

// ---------------------------------------------------------------------------
// Commands
// ---------------------------------------------------------------------------
function hookCommand() {
  return `node "${INSTALLED}"`;
}

function installHooks() {
  const settings = readJson<any>(CLAUDE_SETTINGS, {});
  if (existsSync(CLAUDE_SETTINGS)) copyFileSync(CLAUDE_SETTINGS, CLAUDE_SETTINGS + '.before-tugboat');
  settings.hooks = settings.hooks ?? {};
  const entry = (matcher?: string) => ({ ...(matcher ? { matcher } : {}), hooks: [{ type: 'command', command: hookCommand(), timeout: 10 }] });
  const want: Record<string, string | undefined> = { UserPromptSubmit: undefined, Stop: undefined, PostToolUse: ARTIFACT_TOOLS };
  for (const [ev, matcher] of Object.entries(want)) {
    const list: any[] = (settings.hooks[ev] = (settings.hooks[ev] ?? []).filter(
      (g: any) => !JSON.stringify(g).includes('tugboat.mjs'),
    ));
    list.push(entry(matcher));
  }
  mkdirSync(join(HOME, '.claude'), { recursive: true });
  writeFileSync(CLAUDE_SETTINGS, JSON.stringify(settings, null, 2) + '\n');
}

function removeHooks() {
  const settings = readJson<any>(CLAUDE_SETTINGS, null as any);
  if (!settings?.hooks) return;
  for (const ev of Object.keys(settings.hooks)) {
    settings.hooks[ev] = settings.hooks[ev].filter((g: any) => !JSON.stringify(g).includes('tugboat.mjs'));
    if (!settings.hooks[ev].length) delete settings.hooks[ev];
  }
  writeFileSync(CLAUDE_SETTINGS, JSON.stringify(settings, null, 2) + '\n');
}

function arg(name: string) {
  const i = process.argv.indexOf('--' + name);
  return i > 0 ? process.argv[i + 1] : undefined;
}

async function statusLine(cfg: Config | null) {
  if (!cfg) return 'Not set up. Run: node ~/.tugboat/tugboat.mjs setup';
  if (cfg.paused) return 'Paused: nothing is sent. Run `node ~/.tugboat/tugboat.mjs on` to resume.';
  try {
    const r = await post(cfg, { event: 'ping' });
    if (r?.error) return `Tugboat says: ${r.error}`;
    return r?.live ? 'Connected and LIVE: your prompts, answers and files are being shown.' : 'Connected. Not live: nothing is shown until you press Go live on the Tugboat site.';
  } catch {
    return 'Could not reach Tugboat. Check the URL and your connection.';
  }
}

const say = (s: string) => process.stdout.write(s + '\n');

type Pulled = {
  ok?: boolean; error?: string; chapters: number; last_answer: string | null;
  build: { id: string; title: string; description: string | null; note: string | null };
  prompts: { who: string; text: string }[]; files: { path: string; content: string }[];
};

/** The catch-up pack: write a Build's latest files and a brief into this folder. Never writes outside it. */
async function pull(id: string, force: boolean) {
  const cfg = loadConfig();
  if (!cfg) { say('Not set up yet. Get the setup command on the Tugboat Build page.'); process.exitCode = 1; return; }
  if (!/^[0-9a-f-]{36}$/.test(id)) { say('Usage: node tugboat.mjs pull <vessel id>  (copy the command from the catch-up pack on the Vessel)'); process.exitCode = 1; return; }
  let r: Pulled;
  try {
    const res = await fetch(cfg.url, { method: 'POST', headers: { 'Content-Type': 'application/json', Authorization: `Bearer ${cfg.key}` }, body: JSON.stringify({ event: 'pull', build: id }) });
    r = (await res.json()) as Pulled;
  } catch { say('Could not reach Tugboat. Check your connection and try again.'); process.exitCode = 1; return; }
  if (!r.ok) { say(`Tugboat says: ${r.error ?? 'that did not work'}`); process.exitCode = 1; return; }
  const here = process.cwd();
  let wrote = 0;
  const skipped: string[] = [];
  for (const f of r.files) {
    const rel = f.path.replace(/^[A-Za-z]:/, '').replace(/^\/+/, '');
    const dest = resolve(here, rel);
    const inside = relative(here, dest);
    if (!inside || inside.startsWith('..') || isAbsolute(inside)) { skipped.push(f.path); continue; }
    if (existsSync(dest) && !force) { skipped.push(`${rel} (already here; --force to overwrite)`); continue; }
    mkdirSync(dirname(dest), { recursive: true });
    writeFileSync(dest, f.content);
    wrote++;
  }
  const b = r.build;
  const brief = [
    `# Catching up on: ${b.title}`, '',
    `You're continuing a build my teammates started with Claude, tracked on Tugboat. Read this, look at the files in this folder, tell me in a few lines what the project is and what you'd do next, then wait for me.`, '',
    b.description ? `**What it is:** ${b.description}\n` : '',
    '## Where it stands', '', b.note?.trim() || '_No note from the crew. The prompts below show the latest direction._', '',
    r.prompts.length ? '## The latest prompts (oldest first)\n\n' + r.prompts.map((p) => `- ${p.who}: ${p.text.replace(/\s+/g, ' ').slice(0, 400)}`).join('\n') + '\n' : '',
    r.last_answer ? `## Claude's last answer\n\n${r.last_answer}\n` : '',
    `## Files\n\n${r.files.map((f) => `- ${f.path}`).join('\n') || '_none yet_'}`, '',
  ].join('\n');
  writeFileSync(join(here, 'TUGBOAT_BRIEF.md'), brief);
  say(`Caught up on "${b.title}": ${wrote} file${wrote === 1 ? '' : 's'} and TUGBOAT_BRIEF.md written here.`);
  if (skipped.length) say(`Skipped: ${skipped.join(', ')}`);
  say('Next: start Claude Code here and say "read TUGBOAT_BRIEF.md". Take the helm on the Vessel so your crew sees you.');
}

async function runCommand(cmd: string) {
  if (cmd === 'setup') {
    const old = readJson<Partial<Config>>(CONFIG, {});
    let url = arg('url') || old.url || '';
    let key = arg('key') || '';
    const code = arg('code');
    if (code && /^https:\/\//.test(url)) {
      // One-click setup: trade the pairing code from the Build page for a key.
      try {
        const res = await fetch(url, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify({ event: 'pair', code, confirm: true, label: 'Claude Code' }) });
        const r = (await res.json()) as { key?: string; name?: string; error?: string };
        if (!r.key) {
          say(`Tugboat says: ${r.error ?? 'that code did not work'}. Make a new one on the Build page.`);
          process.exitCode = 1;
          return;
        }
        key = r.key;
        say(`Connected as ${r.name}.`);
      } catch {
        say('Could not reach Tugboat. Check your connection and try again.');
        process.exitCode = 1;
        return;
      }
    }
    if (!key && old.key && old.url === url) key = old.key; // already paired (for example by the Mac helper)
    if (!url || !key) {
      const rl = createInterface({ input: process.stdin, output: process.stdout });
      if (!url) url = (await rl.question('Tugboat ingest URL: ')).trim();
      if (!key) key = (await rl.question('Your Tugboat key (from the Build page): ')).trim();
      rl.close();
    }
    if (!/^https:\/\//.test(url) || !/^tug_[0-9a-f]{48}$/.test(key)) {
      say('That URL or key does not look right. Nothing was changed.');
      process.exitCode = 1;
      return;
    }
    mkdirSync(DIR, { recursive: true });
    const self = process.argv[1];
    if (self && resolve(self) !== INSTALLED) copyFileSync(self, INSTALLED);
    writePrivate(CONFIG, { ...old, url, key, paused: false });
    installHooks();
    say('Tugboat hooks installed in ~/.claude/settings.json (a backup is next to it).');
    say(await statusLine(loadConfig()));
    say('Restart Claude Code, or open /hooks once, for the hooks to load.');
    return;
  }
  if (cmd === 'on' || cmd === 'off') {
    const c = readJson<Partial<Config>>(CONFIG, {});
    writePrivate(CONFIG, { ...c, paused: cmd === 'off' });
    say(cmd === 'off' ? 'Paused. Nothing will be sent until you run `on`.' : 'Resumed.');
    return;
  }
  if (cmd === 'status') {
    say(await statusLine(loadConfig()));
    return;
  }
  if (cmd === 'uninstall') {
    removeHooks();
    say('Tugboat hooks removed from ~/.claude/settings.json. Your key is still in ~/.tugboat/config.json; delete that folder to remove it.');
    return;
  }
  if (cmd === 'pull') {
    await pull(process.argv[3] ?? '', process.argv.includes('--force'));
    return;
  }
  say('Usage: node tugboat.mjs setup | status | on | off | pull <vessel id> | uninstall');
}

const cmd = process.argv[2];
if (cmd && !cmd.startsWith('-')) {
  runCommand(cmd).catch(() => {
    process.stdout.write('Something went wrong.\n');
    process.exitCode = 1;
  });
} else if (!process.env.TUGBOAT_NO_MAIN) {
  runHook()
    .catch(() => { /* never block Claude Code */ })
    .finally(() => process.exit(0));
}
