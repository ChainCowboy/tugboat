/** Did the builder actually send (something like) a viewer's suggested prompt? Used to confirm assists. */
const STOP = new Set(['the', 'and', 'for', 'with', 'that', 'this', 'please', 'can', 'you', 'add', 'make']);

function words(s: string) {
  return new Set((s.toLowerCase().match(/[a-z0-9]{3,}/g) ?? []).filter((w) => !STOP.has(w)));
}

export function usedSuggestion(suggestion: string, prompt: string): boolean {
  const squash = (x: string) => x.toLowerCase().replace(/[^a-z0-9]+/g, '');
  const s = squash(suggestion);
  if (s.length >= 8 && squash(prompt).includes(s)) return true;
  const sw = words(suggestion);
  if (sw.size < 2) return false;
  const pw = words(prompt);
  let hit = 0;
  for (const w of sw) if (pw.has(w)) hit++;
  return hit / sw.size >= 0.6;
}
