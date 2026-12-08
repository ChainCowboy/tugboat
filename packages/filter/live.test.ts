import { test } from 'node:test';
import assert from 'node:assert/strict';
import { liveText, MASK } from './live.ts';

const KEY = 'sk-' + 'ant-api03-' + 'Zq8mN2vX5pL1kR9tY3wB7cF4hJ6dG0sA';

test('a half-typed Anthropic key is hidden at every length', () => {
  for (let i = 3; i <= KEY.length; i++) {
    const shown = liveText('use this key ' + KEY.slice(0, i));
    assert.ok(!shown.includes(KEY.slice(0, i)), `leaked at ${i} chars: ${shown}`);
  }
});

test('a finished key is redacted, and following words still show', () => {
  const shown = liveText(`use ${KEY} for the call`);
  assert.ok(!shown.includes(KEY));
  assert.match(shown, /for the call$/);
});

test('a password being typed after "password:" is hidden', () => {
  assert.equal(liveText('my password: hunter2'), 'my password: ' + MASK);
  assert.equal(liveText('DB_PASSWORD=sup'), MASK);
});

test('an unfinished private key block is hidden from its start', () => {
  const shown = liveText('here is the key -----BEGIN OPENSSH PRIVATE KEY-----\nb3BlbnNzaC1rZXktdjEAAAAA');
  assert.ok(shown.startsWith('here is the key '));
  assert.ok(!shown.includes('b3BlbnNzaC1rZXktdjEAAAAA') && !shown.includes('BEGIN OPENSSH'));
});

test('a long mixed token at the end is hidden until it ends', () => {
  for (const partial of ['abcd1234efgh56', 'abcd1234efgh5678', 'abcd1234efgh5678ijkl']) {
    const shown = liveText('token ' + partial);
    assert.ok(!shown.includes(partial), `leaked: ${shown}`);
  }
});

test('ordinary typing shows as typed', () => {
  for (const s of ['Add a /leaderboard command', 'make the button red', 'see src/app/page.tsx', 'version 1.2.3', 'call me at 5', 'https://example.com/docs']) {
    assert.equal(liveText(s), s);
  }
});
