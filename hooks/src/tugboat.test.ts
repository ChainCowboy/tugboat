import { test, describe, before, after } from 'node:test';
import assert from 'node:assert/strict';
import { createServer, type Server } from 'node:http';
import { spawnSync, spawn } from 'node:child_process';
import { mkdtempSync, mkdirSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';

process.env.TUGBOAT_NO_MAIN = '1';
const { lastAnswer, estimateWpm } = await import('./tugboat.ts');

const FAKE_KEY = 'sk-' + 'ant-api03-' + 'Q7w'.repeat(12);

describe('lastAnswer', () => {
  test('joins the text Claude wrote after the last prompt and finds the model', () => {
    const lines = [
      { type: 'user', message: { role: 'user', content: 'old prompt' } },
      { type: 'assistant', message: { model: 'claude-old', content: [{ type: 'text', text: 'old answer' }] } },
      { type: 'user', message: { role: 'user', content: 'add a leaderboard' } },
      { type: 'assistant', message: { model: 'claude-opus-5-5', content: [{ type: 'text', text: 'Reading files.' }, { type: 'tool_use', name: 'Read' }] } },
      { type: 'user', message: { role: 'user', content: [{ type: 'tool_result', content: 'file' }] } },
      { type: 'assistant', message: { model: 'claude-opus-5-5', content: [{ type: 'text', text: 'Done: added /leaderboard.' }] } },
    ].map((l) => JSON.stringify(l)).join('\n');
    const r = lastAnswer(lines);
    assert.equal(r.text, 'Reading files.\n\nDone: added /leaderboard.');
    assert.equal(r.model, 'claude-opus-5-5');
  });
  test('survives junk lines', () => {
    assert.deepEqual(lastAnswer('not json\n{}\n'), { text: '', model: null });
  });
});

describe('estimateWpm', () => {
  test('chars over time since Claude finished', () => assert.equal(estimateWpm(300, 0 + 1, 60_001), 60));
  test('no estimate without a previous stop, for tiny prompts, or long idles', () => {
    assert.equal(estimateWpm(300, undefined, 60_000), null);
    assert.equal(estimateWpm(10, 1, 60_000), null);
    assert.equal(estimateWpm(300, 1, 1 + 11 * 60_000), null);
  });
});

describe('hook end to end (built script)', () => {
  let server: Server;
  let url = '';
  const got: any[] = [];
  const home = mkdtempSync(join(tmpdir(), 'tug-home-'));
  const project = mkdtempSync(join(tmpdir(), 'tug-proj-'));

  before(async () => {
    const b = spawnSync('npx', ['esbuild', 'hooks/src/tugboat.ts', '--bundle', '--platform=node', '--target=node20', '--format=esm', '--outfile=' + join(home, 'tugboat.mjs')], { encoding: 'utf8' });
    assert.equal(b.status, 0, b.stderr);
    server = createServer((req, res) => {
      let body = '';
      req.on('data', (c) => (body += c));
      req.on('end', () => {
        got.push({ auth: req.headers.authorization, body: JSON.parse(body) });
        res.setHeader('Content-Type', 'application/json');
        res.end('{"ok":true,"live":true}');
      });
    });
    await new Promise<void>((r) => server.listen(0, '127.0.0.1', () => r()));
    url = `http://127.0.0.1:${(server.address() as any).port}/functions/v1/ingest`;
    mkdirSync(join(home, '.tugboat'), { recursive: true });
    writeFileSync(join(home, '.tugboat', 'config.json'), JSON.stringify({ url, key: 'tug_' + 'a'.repeat(48) }));
  });
  after(() => server.close());

  // Async on purpose: a blocking spawn would freeze the mock server in this same process.
  const runRaw = (stdin: string) =>
    new Promise<{ status: number | null; stdout: string; stderr: string }>((done) => {
      const p = spawn(process.execPath, [join(home, 'tugboat.mjs')], { env: { ...process.env, HOME: home, USERPROFILE: home, TUGBOAT_NO_MAIN: '' } });
      let stdout = '', stderr = '';
      p.stdout.on('data', (c) => (stdout += c));
      p.stderr.on('data', (c) => (stderr += c));
      p.on('close', (status) => done({ status, stdout, stderr }));
      p.stdin.end(stdin);
    });
  const run = (input: object) => runRaw(JSON.stringify(input));

  test('prompt is scrubbed, sent with the key, and nothing reaches stdout', async () => {
    const r = await run({ hook_event_name: 'UserPromptSubmit', session_id: 's1', cwd: project, prompt: `use ${FAKE_KEY} to call the API` });
    assert.equal(r.status, 0);
    assert.equal(r.stdout, '');
    assert.ok(!r.stderr.includes(FAKE_KEY));
    const last = got.at(-1);
    assert.equal(last.auth, 'Bearer tug_' + 'a'.repeat(48));
    assert.equal(last.body.event, 'prompt');
    assert.ok(!JSON.stringify(last.body).includes(FAKE_KEY));
    assert.match(last.body.prompt, /\[REDACTED:anthropic-key\]/);
  });

  test('stop sends the answer and model from the transcript', async () => {
    const t = join(project, 't.jsonl');
    writeFileSync(t, [
      JSON.stringify({ type: 'user', message: { content: 'go' } }),
      JSON.stringify({ type: 'assistant', message: { model: 'claude-sonnet-5-5', content: [{ type: 'text', text: 'All done.' }] } }),
    ].join('\n'));
    const r = await run({ hook_event_name: 'Stop', session_id: 's1', cwd: project, transcript_path: t });
    assert.equal(r.status, 0);
    assert.equal(r.stdout, '');
    const last = got.at(-1).body;
    assert.deepEqual([last.event, last.response, last.model], ['response', 'All done.', 'claude-sonnet-5-5']);
  });

  test('a file Claude wrote is sent as an artifact with a project-relative path', async () => {
    mkdirSync(join(project, 'src'), { recursive: true });
    writeFileSync(join(project, 'src', 'app.ts'), `export const key = "${FAKE_KEY}";\n`);
    const r = await run({ hook_event_name: 'PostToolUse', session_id: 's1', cwd: project, tool_name: 'Write', tool_input: { file_path: join(project, 'src', 'app.ts') } });
    assert.equal(r.status, 0);
    const a = got.at(-1).body;
    assert.equal(a.event, 'artifact');
    assert.equal(a.artifact.path, join('src', 'app.ts'));
    assert.ok(!a.artifact.content.includes(FAKE_KEY));
  });

  test('bad input and paused config send nothing and still exit 0', async () => {
    const n = got.length;
    const bad = await runRaw(`{"prompt":"${FAKE_KEY}"`);
    assert.equal(bad.status, 0);
    assert.ok(!bad.stdout.includes(FAKE_KEY) && !bad.stderr.includes(FAKE_KEY));
    writeFileSync(join(home, '.tugboat', 'config.json'), JSON.stringify({ url, key: 'tug_' + 'a'.repeat(48), paused: true }));
    await run({ hook_event_name: 'UserPromptSubmit', session_id: 's1', cwd: project, prompt: 'hello there friend' });
    assert.equal(got.length, n);
  });
});
