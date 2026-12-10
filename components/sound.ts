'use client';
/**
 * Tugboat's sounds, synthesized live with Web Audio (no files to load):
 *   key    a soft mechanical key click for each character the builder types
 *   send   a low "thunk" when a prompt fires
 *   done   a two-note chime when Claude finishes
 *   tick   a detent click when you flip through streams on Explore
 *   horn   a short tugboat horn when you board a stream
 *   star   a bright sparkle for stars and publishing
 * M mutes everything (remembered on this browser).
 */
let ctx: AudioContext | null = null;
let master: GainNode | null = null;
let muted = false;
try { muted = localStorage.getItem('tug_muted') === '1'; } catch { /* storage may be off */ }
const listeners = new Set<(m: boolean) => void>();

function audio(): AudioContext | null {
  if (typeof window === 'undefined') return null;
  if (!ctx) {
    const AC = window.AudioContext ?? (window as unknown as { webkitAudioContext?: typeof AudioContext }).webkitAudioContext;
    if (!AC) return null;
    ctx = new AC();
    master = ctx.createGain();
    master.gain.value = 0.5;
    master.connect(ctx.destination);
  }
  if (ctx.state === 'suspended') ctx.resume().catch(() => {});
  return ctx;
}

// Browsers only allow sound after you click or press a key; wake the audio on the first one.
if (typeof window !== 'undefined') {
  const wake = () => { audio(); window.removeEventListener('pointerdown', wake); window.removeEventListener('keydown', wake); };
  window.addEventListener('pointerdown', wake);
  window.addEventListener('keydown', wake);
}

export const isMuted = () => muted;
export function setMuted(m: boolean) {
  muted = m;
  try { localStorage.setItem('tug_muted', m ? '1' : '0'); } catch { /* ignore */ }
  listeners.forEach((f) => f(m));
}
export function onMute(f: (m: boolean) => void) { listeners.add(f); return () => { listeners.delete(f); }; }

function ready() {
  if (muted) return null;
  const a = audio();
  return a && a.state === 'running' && master ? a : null;
}

function tone(a: AudioContext, { f, type = 'sine', at = 0, dur = 0.2, vol = 0.3, to }: { f: number; type?: OscillatorType; at?: number; dur?: number; vol?: number; to?: number }) {
  const t = a.currentTime + at;
  const o = a.createOscillator();
  const g = a.createGain();
  o.type = type;
  o.frequency.setValueAtTime(f, t);
  if (to) o.frequency.exponentialRampToValueAtTime(to, t + dur);
  g.gain.setValueAtTime(0.0001, t);
  g.gain.exponentialRampToValueAtTime(vol, t + Math.min(0.012, dur / 4));
  g.gain.exponentialRampToValueAtTime(0.0001, t + dur);
  o.connect(g).connect(master!);
  o.start(t);
  o.stop(t + dur + 0.02);
}

let noiseBuf: AudioBuffer | null = null;
function noise(a: AudioContext, { at = 0, dur = 0.03, vol = 0.2, freq = 3000, q = 1.2 }: { at?: number; dur?: number; vol?: number; freq?: number; q?: number }) {
  if (!noiseBuf) {
    noiseBuf = a.createBuffer(1, a.sampleRate * 0.5, a.sampleRate);
    const d = noiseBuf.getChannelData(0);
    for (let i = 0; i < d.length; i++) d[i] = Math.random() * 2 - 1;
  }
  const t = a.currentTime + at;
  const s = a.createBufferSource();
  s.buffer = noiseBuf;
  const bp = a.createBiquadFilter();
  bp.type = 'bandpass';
  bp.frequency.value = freq;
  bp.Q.value = q;
  const g = a.createGain();
  g.gain.setValueAtTime(vol, t);
  g.gain.exponentialRampToValueAtTime(0.0001, t + dur);
  s.connect(bp).connect(g).connect(master!);
  s.start(t, Math.random() * 0.4);
  s.stop(t + dur + 0.01);
}

let lastKey = 0;
export const sound = {
  /** One key press: a click with a little thock under it, never quite the same twice. */
  key() {
    const a = ready();
    if (!a) return;
    const now = performance.now();
    if (now - lastKey < 35) return; // bursts from a fast typist still sound like typing, not a buzz
    lastKey = now;
    noise(a, { dur: 0.025, vol: 0.12, freq: 2600 + Math.random() * 1400, q: 2 });
    tone(a, { f: 140 + Math.random() * 40, type: 'triangle', dur: 0.05, vol: 0.06 });
  },
  /** Several keys at once (a word arrived in one update). */
  keys(n: number) {
    const a = ready();
    if (!a || n <= 0) return;
    const count = Math.min(n, 6);
    for (let i = 0; i < count; i++) {
      const at = i * (0.045 + Math.random() * 0.03);
      noise(a, { at, dur: 0.025, vol: 0.1, freq: 2600 + Math.random() * 1400, q: 2 });
      tone(a, { f: 140 + Math.random() * 40, type: 'triangle', at, dur: 0.05, vol: 0.05 });
    }
  },
  send() {
    const a = ready();
    if (!a) return;
    tone(a, { f: 180, to: 70, type: 'sine', dur: 0.22, vol: 0.4 });
    noise(a, { dur: 0.08, vol: 0.15, freq: 900, q: 0.8 });
    tone(a, { f: 660, to: 990, type: 'triangle', at: 0.05, dur: 0.12, vol: 0.06 });
  },
  done() {
    const a = ready();
    if (!a) return;
    tone(a, { f: 784, type: 'sine', dur: 0.5, vol: 0.12 });
    tone(a, { f: 1175, type: 'sine', at: 0.1, dur: 0.7, vol: 0.1 });
  },
  tick() {
    const a = ready();
    if (!a) return;
    noise(a, { dur: 0.018, vol: 0.18, freq: 4200, q: 3 });
    tone(a, { f: 1800, type: 'square', dur: 0.012, vol: 0.03 });
  },
  horn() {
    const a = ready();
    if (!a) return;
    // Two reedy notes a fifth apart, like a small boat saying hello.
    for (const [f, v] of [[110, 0.16], [165, 0.11], [220, 0.05]] as const) {
      const t = a.currentTime;
      const o = a.createOscillator();
      const lp = a.createBiquadFilter();
      const g = a.createGain();
      o.type = 'sawtooth';
      o.frequency.setValueAtTime(f * 0.97, t);
      o.frequency.linearRampToValueAtTime(f, t + 0.08);
      lp.type = 'lowpass';
      lp.frequency.value = 900;
      g.gain.setValueAtTime(0.0001, t);
      g.gain.exponentialRampToValueAtTime(v, t + 0.06);
      g.gain.setValueAtTime(v, t + 0.45);
      g.gain.exponentialRampToValueAtTime(0.0001, t + 0.8);
      o.connect(lp).connect(g).connect(master!);
      o.start(t);
      o.stop(t + 0.85);
    }
    noise(a, { at: 0.02, dur: 0.5, vol: 0.05, freq: 500, q: 0.5 }); // water
  },
  star() {
    const a = ready();
    if (!a) return;
    [1047, 1319, 1568, 2093].forEach((f, i) => tone(a, { f, type: 'sine', at: i * 0.06, dur: 0.35, vol: 0.09 }));
  },
  /** A Vessel launched: the tug's horn, then a rising fanfare and a splash. */
  launch() {
    const a = ready();
    if (!a) return;
    sound.horn();
    [523, 659, 784, 1047, 1319].forEach((f, i) => tone(a, { f, type: 'triangle', at: 0.55 + i * 0.08, dur: 0.45, vol: 0.08 }));
    noise(a, { at: 1.0, dur: 0.6, vol: 0.06, freq: 900, q: 0.4 });
  },
};
