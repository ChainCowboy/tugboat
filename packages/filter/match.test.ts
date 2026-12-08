import { test } from 'node:test';
import assert from 'node:assert/strict';
import { usedSuggestion as u } from './match.ts';

test('a suggestion pasted or reworded into the prompt counts', () => {
  assert.ok(u('add a 30 second turn timer', 'Add a 30-second turn timer and eliminate players who run out'));
  assert.ok(u('make losing streaks show an ice cube', 'make losing streaks show a little ice cube instead of the flame'));
});
test('an unrelated prompt does not count', () => {
  assert.ok(!u('add a dark mode toggle', 'write tests for the elo module'));
  assert.ok(!u('ok', 'ok sounds good'));
});
