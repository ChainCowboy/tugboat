'use client';
/**
 * Tugboat's sounds, all from the water, synthesized live with Web Audio (no files to load):
 *   key     a soft knock of rope on wood for each character the builder types
 *   send    a line paying out and a sail filling when a prompt fires
 *   done    one strike of the ship's bell when Claude finishes
 *   tick    a winch pawl clicking when you flip through streams
 *   horn    a short tugboat horn when you board
 *   star    a small bell and a drip of water
 *   aboard  two bells when someone comes aboard; a gull's cry when someone joins the crew
 *   launch  the horn, a peal of bells and a splash
 *   sea     waves on the hull, with now and then a gull or the creak of a mooring line, while you're on deck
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

/** A struck bell: a few inharmonic partials that ring and fade, like a ship's bell. */
function bell(a: AudioContext, f: number, at = 0, vol = 0.12, decay = 1.8) {
  [[1, 1], [2.0, 0.5], [2.76, 0.35], [5.4, 0.18], [8.93, 0.08]].forEach(([m, v]) =>
    tone(a, { f: f * m, type: 'sine', at, dur: decay / Math.sqrt(m), vol: vol * v }));
  noise(a, { at, dur: 0.02, vol: vol * 0.6, freq: f * 4, q: 3 }); // the clapper
}
/** A herring gull: a falling, wavering cry, two or three times. */
function gull(a: AudioContext, at = 0, vol = 0.05) {
  const n = 2 + (Math.random() < 0.5 ? 1 : 0);
  for (let i = 0; i < n; i++) {
    const t = a.currentTime + at + i * 0.32;
    const o = a.createOscillator(), g = a.createGain(), lfo = a.createOscillator(), lg = a.createGain(), bp = a.createBiquadFilter();
    o.type = 'sawtooth';
    const f0 = 1500 + Math.random() * 300;
    o.frequency.setValueAtTime(f0, t);
    o.frequency.exponentialRampToValueAtTime(f0 * 0.62, t + 0.24);
    lfo.frequency.value = 28; lg.gain.value = 40; lfo.connect(lg).connect(o.frequency);
    bp.type = 'bandpass'; bp.frequency.value = 2200; bp.Q.value = 1.4;
    g.gain.setValueAtTime(0.0001, t);
    g.gain.exponentialRampToValueAtTime(vol, t + 0.03);
    g.gain.exponentialRampToValueAtTime(0.0001, t + 0.26);
    o.connect(bp).connect(g).connect(master!);
    o.start(t); lfo.start(t); o.stop(t + 0.3); lfo.stop(t + 0.3);
  }
}
/** A mooring line creaking against a cleat. */
function creak(a: AudioContext, at = 0, vol = 0.05) {
  const t = a.currentTime + at;
  const o = a.createOscillator(), g = a.createGain(), bp = a.createBiquadFilter();
  o.type = 'sawtooth';
  o.frequency.setValueAtTime(55, t);
  o.frequency.linearRampToValueAtTime(85 + Math.random() * 30, t + 0.5);
  bp.type = 'bandpass'; bp.frequency.value = 700; bp.Q.value = 6;
  g.gain.setValueAtTime(0.0001, t);
  g.gain.exponentialRampToValueAtTime(vol, t + 0.1);
  g.gain.exponentialRampToValueAtTime(0.0001, t + 0.6);
  o.connect(bp).connect(g).connect(master!);
  o.start(t); o.stop(t + 0.65);
}

// The sea under the deck: a loop of filtered noise, swelling and falling like waves on the hull.
let sea: { stop: () => void } | null = null;
let seaWanted = false;
function startSea() {
  const a = ready();
  if (!a || sea) return;
  const len = a.sampleRate * 4, buf = a.createBuffer(1, len, a.sampleRate), d = buf.getChannelData(0);
  let last = 0;
  for (let i = 0; i < len; i++) { last = (last + 0.02 * (Math.random() * 2 - 1)) / 1.02; d[i] = last * 3.5; } // brown noise: deep, soft
  const src = a.createBufferSource(); src.buffer = buf; src.loop = true;
  const lp = a.createBiquadFilter(); lp.type = 'lowpass'; lp.frequency.value = 520;
  const g = a.createGain(); g.gain.value = 0;
  const swell = a.createOscillator(), depth = a.createGain();
  swell.frequency.value = 0.11; depth.gain.value = 0.045; // one wave every nine seconds or so
  const base = a.createConstantSource(); base.offset.value = 0.06;
  swell.connect(depth).connect(g.gain); base.connect(g.gain);
  src.connect(lp).connect(g).connect(master!);
  src.start(); swell.start(); base.start();
  // now and then: a gull, a creak, a far-off bell buoy
  const life = setInterval(() => {
    const b = ready();
    if (!b) return;
    const r = Math.random();
    if (r < 0.3) gull(b, 0, 0.025);
    else if (r < 0.5) creak(b, 0, 0.03);
    else if (r < 0.58) bell(b, 523, 0, 0.025, 2.4);
  }, 7000);
  sea = { stop: () => { clearInterval(life); try { src.stop(); swell.stop(); base.stop(); } catch { /* already stopped */ } src.disconnect(); g.disconnect(); } };
}
onMute((m) => { if (m) { sea?.stop(); sea = null; } else if (seaWanted) startSea(); });
if (typeof window !== 'undefined') {
  const wake = () => { if (seaWanted) startSea(); };
  window.addEventListener('pointerdown', wake);
  window.addEventListener('keydown', wake);
}

export const sound = {
  /** Someone you follow launched: the ship's bell rung in pairs, ding-ding, ding-ding. */
  shipsBell() {
    const a = ready();
    if (!a) return;
    [0, 0.28, 0.9, 1.18].forEach((t) => bell(a, 932, t, 0.1, 1.9));
  },
  /** One key press: a soft knock of rope on wood, never quite the same twice. */
  key() {
    const a = ready();
    if (!a) return;
    const now = performance.now();
    if (now - lastKey < 35) return; // bursts from a fast typist still sound like typing, not a buzz
    lastKey = now;
    noise(a, { dur: 0.03, vol: 0.1, freq: 900 + Math.random() * 500, q: 3 });
    tone(a, { f: 190 + Math.random() * 60, type: 'triangle', dur: 0.06, vol: 0.06 });
  },
  /** Several keys at once (a word arrived in one update). */
  keys(n: number) {
    const a = ready();
    if (!a || n <= 0) return;
    const count = Math.min(n, 6);
    for (let i = 0; i < count; i++) {
      const at = i * (0.045 + Math.random() * 0.03);
      noise(a, { at, dur: 0.03, vol: 0.08, freq: 900 + Math.random() * 500, q: 3 });
      tone(a, { f: 190 + Math.random() * 60, type: 'triangle', at, dur: 0.06, vol: 0.05 });
    }
  },
  /** A prompt fires: a line pays out and the sail fills. */
  send() {
    const a = ready();
    if (!a) return;
    for (let i = 0; i < 5; i++) noise(a, { at: i * 0.025, dur: 0.02, vol: 0.08, freq: 2400 - i * 250, q: 4 }); // rope through a block
    noise(a, { at: 0.08, dur: 0.35, vol: 0.12, freq: 380, q: 0.6 }); // the sail filling
    tone(a, { f: 120, to: 80, type: 'sine', at: 0.1, dur: 0.25, vol: 0.18 });
  },
  /** Claude finished: one strike of the ship's bell. */
  done() {
    const a = ready();
    if (a) bell(a, 880, 0, 0.11, 1.6);
  },
  /** Flipping through streams: a winch pawl clicking over. */
  tick() {
    const a = ready();
    if (!a) return;
    noise(a, { dur: 0.015, vol: 0.16, freq: 1800, q: 5 });
    tone(a, { f: 320, type: 'triangle', dur: 0.03, vol: 0.05 });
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
  /** A star: a small bright bell and a drop of water. */
  star() {
    const a = ready();
    if (!a) return;
    bell(a, 1760, 0, 0.06, 1.1);
    tone(a, { f: 900, to: 1700, type: 'sine', at: 0.12, dur: 0.07, vol: 0.06 });
  },
  /** Someone came aboard: two bells. */
  aboard() {
    const a = ready();
    if (!a) return;
    bell(a, 988, 0, 0.09, 1.4);
    bell(a, 988, 0.32, 0.08, 1.8);
  },
  /** Someone joined the crew: a gull and a bell. */
  crew() {
    const a = ready();
    if (!a) return;
    gull(a, 0, 0.05);
    bell(a, 784, 0.5, 0.09, 1.8);
  },
  /** A Vessel launched: the tug's horn, a peal of bells and a splash. */
  launch() {
    const a = ready();
    if (!a) return;
    sound.horn();
    [1047, 880, 784, 659, 523].forEach((f, i) => bell(a, f, 0.6 + i * 0.16, 0.06, 1.6));
    noise(a, { at: 1.1, dur: 0.7, vol: 0.08, freq: 700, q: 0.4 });
  },
  /** Someone's own horn (from their tug), when they attach their tug or launch. */
  tugHorn(style: string) {
    const a = ready();
    if (!a) return;
    const voice = (f: number, dur: number, type: OscillatorType, vol: number, lp: number, vib = 0, at = 0) => {
      const t = a.currentTime + at, o = a.createOscillator(), g = a.createGain(), f1 = a.createBiquadFilter();
      o.type = type; o.frequency.setValueAtTime(f * 0.97, t); o.frequency.linearRampToValueAtTime(f, t + 0.08);
      if (vib) { const l = a.createOscillator(), lg = a.createGain(); l.frequency.value = 7; lg.gain.value = vib; l.connect(lg).connect(o.frequency); l.start(t); l.stop(t + dur + 0.05); }
      f1.type = 'lowpass'; f1.frequency.value = lp;
      g.gain.setValueAtTime(0.0001, t); g.gain.exponentialRampToValueAtTime(vol, t + 0.06); g.gain.setValueAtTime(vol, t + dur * 0.7); g.gain.exponentialRampToValueAtTime(0.0001, t + dur);
      o.connect(f1).connect(g).connect(master!); o.start(t); o.stop(t + dur + 0.05);
    };
    switch (style) {
      case 'bell': bell(a, 988, 0, 0.1, 1.5); bell(a, 988, 0.3, 0.09, 1.8); break;
      case 'whistle': voice(1180, 0.9, 'sine', 0.1, 4000, 12); voice(1480, 0.9, 'sine', 0.05, 4000, 12); noise(a, { dur: 0.9, vol: 0.05, freq: 2500, q: 0.8 }); break;
      case 'foghorn': voice(62, 1.8, 'sawtooth', 0.2, 500); voice(93, 1.8, 'sawtooth', 0.08, 500); break;
      case 'kazoo': voice(330, 0.35, 'square', 0.07, 2200, 18); voice(392, 0.45, 'square', 0.07, 2200, 18, 0.38); break;
      default: sound.horn();
    }
  },
  /** A cheer from someone watching: small and quick, never in the way. */
  cheer(kind: string) {
    const a = ready();
    if (!a) return;
    if (kind === 'bell') bell(a, 1320 + Math.random() * 200, 0, 0.05, 0.9);
    else if (kind === 'whoosh') noise(a, { dur: 0.35, vol: 0.06, freq: 1400, q: 0.7 });
    else if (kind === 'clap') for (let i = 0; i < 3; i++) noise(a, { at: i * 0.07 + Math.random() * 0.02, dur: 0.03, vol: 0.09, freq: 1800, q: 1.2 });
    else noise(a, { dur: 0.5, vol: 0.06, freq: 600, q: 0.4 });
  },
  /** The sea under the deck, on while you're in a Voyage (and not muted). */
  sea(on: boolean) {
    seaWanted = on;
    if (on) startSea(); else { sea?.stop(); sea = null; }
  },
};
