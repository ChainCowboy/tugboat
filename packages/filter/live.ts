/**
 * For text viewers see while it is still being typed or streamed.
 *
 * The full filter only recognizes a secret once it is complete. While someone is mid-way through
 * typing a key, or Claude is mid-way through printing one, the last word on screen may be the start
 * of a secret. liveText scrubs everything that is complete, then hides that trailing fragment
 * whenever it could be the start of a key, token or password.
 */
import { scrub, type ScrubOptions } from './filter.ts';

export const MASK = '▒▒▒';

// Starts of well-known key and token formats.
const KEY_START = /^(sk-|sk_|rk_|ghp_|gho_|ghu_|ghs_|ghr_|github_pat_|glpat-|xox[abprse]-|AKIA|ASIA|AIza|ya29\.|eyJ|SG\.|npm_|pypi-|whsec_|tug_|AC[0-9a-f]{4}|-----BEGIN|BEGIN)/i;
// "password: hun", "API_KEY=sk", "token = abc"
const ASSIGNMENT = /(pass(word|wd|phrase)?|secret|token|api[_-]?key|apikey|private[_-]?key|access[_-]?key|auth)\s*["']?\s*[:=]\s*["']?\S*$/i;

function looksRisky(tail: string, before: string): boolean {
  if (KEY_START.test(tail)) return true;
  if (ASSIGNMENT.test(before.slice(-80))) return true;
  // A run of 10+ characters that mixes letters and digits and isn't a path, URL, or plain word: could be a token.
  if (tail.length >= 10 && /[a-z]/i.test(tail) && /\d/.test(tail) && !/[\/\\.:@]/.test(tail) && !/^\d+$/.test(tail)) return true;
  return false;
}

export function liveText(text: string, opts?: ScrubOptions): string {
  let t = scrub(text, opts).text;
  // An unfinished private key block: hide everything from its start.
  const pem = t.search(/-----BEGIN [A-Z ]*PRIVATE KEY-----/);
  if (pem >= 0) t = t.slice(0, pem) + MASK;
  const m = t.match(/(\S+)$/);
  if (m && looksRisky(m[1], t)) t = t.slice(0, t.length - m[1].length) + MASK;
  return t;
}

export { scrub };
