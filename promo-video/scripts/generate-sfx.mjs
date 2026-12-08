// Synthesizes every sound effect and music bed used by the promo, in pure Node.
// No samples are downloaded: everything here is maths. Output: public/sfx/*.wav
// (16-bit PCM mono, 44.1 kHz). Deterministic: a seeded PRNG drives the noise,
// so re-running produces byte-identical files.
//
//   node scripts/generate-sfx.mjs

import { mkdirSync, writeFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const SR = 44100;
const OUT = join(dirname(fileURLToPath(import.meta.url)), "..", "public", "sfx");
mkdirSync(OUT, { recursive: true });

// ---------------------------------------------------------------- helpers
let seed = 0x9e3779b9;
const rand = () => {
  // mulberry32
  seed |= 0;
  seed = (seed + 0x6d2b79f5) | 0;
  let t = Math.imul(seed ^ (seed >>> 15), 1 | seed);
  t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t;
  return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
};
const noise = () => rand() * 2 - 1;
const buf = (seconds) => new Float32Array(Math.ceil(seconds * SR));
const TAU = Math.PI * 2;

function writeWav(name, data, peak = 0.9) {
  let max = 0;
  for (const v of data) max = Math.max(max, Math.abs(v));
  const gain = max > 0 ? peak / max : 1;
  const bytes = Buffer.alloc(44 + data.length * 2);
  bytes.write("RIFF", 0);
  bytes.writeUInt32LE(36 + data.length * 2, 4);
  bytes.write("WAVE", 8);
  bytes.write("fmt ", 12);
  bytes.writeUInt32LE(16, 16);
  bytes.writeUInt16LE(1, 20); // PCM
  bytes.writeUInt16LE(1, 22); // mono
  bytes.writeUInt32LE(SR, 24);
  bytes.writeUInt32LE(SR * 2, 28);
  bytes.writeUInt16LE(2, 32);
  bytes.writeUInt16LE(16, 34);
  bytes.write("data", 36);
  bytes.writeUInt32LE(data.length * 2, 40);
  for (let i = 0; i < data.length; i++) {
    // gentle tanh soft-clip after normalisation
    const v = Math.tanh(data[i] * gain * 1.1) / Math.tanh(1.1);
    bytes.writeInt16LE(Math.max(-32768, Math.min(32767, Math.round(v * 32767))), 44 + i * 2);
  }
  writeFileSync(join(OUT, name), bytes);
  console.log(`wrote public/sfx/${name}  ${(data.length / SR).toFixed(2)}s`);
}

// one-pole low-pass, in place
function lowpass(data, cutoffHz) {
  const a = Math.exp((-TAU * cutoffHz) / SR);
  let y = 0;
  for (let i = 0; i < data.length; i++) {
    y = (1 - a) * data[i] + a * y;
    data[i] = y;
  }
  return data;
}
function highpass(data, cutoffHz) {
  const lp = lowpass(Float32Array.from(data), cutoffHz);
  for (let i = 0; i < data.length; i++) data[i] -= lp[i];
  return data;
}
// add src into dst at time t (seconds) with gain
function mix(dst, src, t = 0, gain = 1) {
  const o = Math.round(t * SR);
  for (let i = 0; i < src.length && o + i < dst.length; i++) {
    if (o + i >= 0) dst[o + i] += src[i] * gain;
  }
  return dst;
}
// fade the last `sec` seconds to zero (avoids clicks at the end of loops)
function fadeEdges(data, inSec = 0.002, outSec = 0.01) {
  const ni = Math.round(inSec * SR);
  const no = Math.round(outSec * SR);
  for (let i = 0; i < ni && i < data.length; i++) data[i] *= i / ni;
  for (let i = 0; i < no && i < data.length; i++) data[data.length - 1 - i] *= i / no;
  return data;
}

// ---------------------------------------------------------------- one-shots

// Rubber stamp slamming onto paper: pitched-down thump + papery slap.
function stamp() {
  const d = buf(0.45);
  let ph = 0;
  for (let i = 0; i < d.length; i++) {
    const t = i / SR;
    const f = 55 + 110 * Math.exp(-t * 40);
    ph += (TAU * f) / SR;
    d[i] = Math.sin(ph) * Math.exp(-t * 14);
  }
  const slap = buf(0.06);
  for (let i = 0; i < slap.length; i++) slap[i] = noise() * Math.exp(-(i / SR) * 70);
  lowpass(slap, 2500);
  mix(d, slap, 0, 1.4);
  // tiny wooden handle rattle
  const knock = buf(0.04);
  for (let i = 0; i < knock.length; i++) knock[i] = Math.sin((TAU * 520 * i) / SR) * Math.exp(-(i / SR) * 120);
  mix(d, knock, 0.012, 0.25);
  return fadeEdges(d);
}

// Door knock (ANAF at the door): three hard knuckle knocks on wood.
function knockOnce() {
  const k = buf(0.18);
  let ph = 0;
  for (let i = 0; i < k.length; i++) {
    const t = i / SR;
    ph += (TAU * (150 + 60 * Math.exp(-t * 60))) / SR;
    k[i] = Math.sin(ph) * Math.exp(-t * 32) + 0.35 * Math.sin(ph * 2.7) * Math.exp(-t * 50);
  }
  const n = buf(0.03);
  for (let i = 0; i < n.length; i++) n[i] = noise() * Math.exp(-(i / SR) * 160);
  lowpass(n, 1800);
  mix(k, n, 0, 0.9);
  return k;
}
function knock() {
  const d = buf(0.85);
  mix(d, knockOnce(), 0.0, 1);
  mix(d, knockOnce(), 0.2, 0.95);
  mix(d, knockOnce(), 0.4, 1.05);
  return fadeEdges(d);
}

// Coin / cash register "ka-ching".
function bell(freqs, dur, decay) {
  const d = buf(dur);
  for (let i = 0; i < d.length; i++) {
    const t = i / SR;
    let v = 0;
    freqs.forEach(([f, a], j) => (v += a * Math.sin(TAU * f * t) * Math.exp(-t * decay * (1 + j * 0.4))));
    d[i] = v;
  }
  return d;
}
function coin() {
  const d = buf(0.9);
  mix(d, bell([[2093, 1], [2637, 0.6], [4186, 0.25]], 0.6, 7), 0, 0.8);
  mix(d, bell([[2637, 1], [3136, 0.7], [5274, 0.25]], 0.8, 5), 0.07, 1);
  const clink = buf(0.02);
  for (let i = 0; i < clink.length; i++) clink[i] = noise() * Math.exp(-(i / SR) * 300);
  highpass(clink, 3000);
  mix(d, clink, 0, 0.6);
  mix(d, clink, 0.07, 0.6);
  return fadeEdges(d);
}

// Slot reels spinning, slowing down, then a win ding.
function spin() {
  const d = buf(1.7);
  const click = buf(0.012);
  for (let i = 0; i < click.length; i++) {
    const t = i / SR;
    click[i] = (noise() * 0.6 + Math.sin(TAU * 1400 * t)) * Math.exp(-t * 500);
  }
  let t = 0;
  let gap = 0.035;
  while (t < 1.25) {
    mix(d, click, t, 0.8);
    t += gap;
    if (t > 0.6) gap *= 1.09; // reels slowing
  }
  mix(d, bell([[1568, 1], [2349, 0.5]], 0.4, 9), 1.28, 0.9);
  return fadeEdges(d);
}

// Whoosh for transitions: band-limited noise with a sweeping filter.
function whoosh() {
  const dur = 0.55;
  const d = buf(dur);
  let lp = 0;
  let lp2 = 0;
  for (let i = 0; i < d.length; i++) {
    const t = i / SR;
    const p = t / dur;
    const cutoff = 300 + 4200 * Math.sin(Math.PI * p);
    const a = Math.exp((-TAU * cutoff) / SR);
    lp = (1 - a) * noise() + a * lp;
    lp2 = (1 - a) * lp + a * lp2;
    d[i] = (lp - lp2 * 0.6) * Math.pow(Math.sin(Math.PI * p), 2);
  }
  return fadeEdges(d);
}

// Short mechanical tick (auction clock / UI tap).
function tick() {
  const d = buf(0.06);
  for (let i = 0; i < d.length; i++) {
    const t = i / SR;
    d[i] = (Math.sin(TAU * 2200 * t) + noise() * 0.3) * Math.exp(-t * 180);
  }
  return fadeEdges(d);
}

// Lever "clunk" + flip for the mode switch.
function switchClick() {
  const d = buf(0.3);
  mix(d, tick(), 0, 0.8);
  const thunk = buf(0.2);
  for (let i = 0; i < thunk.length; i++) {
    const t = i / SR;
    thunk[i] = Math.sin(TAU * (90 + 80 * Math.exp(-t * 50)) * t) * Math.exp(-t * 25);
  }
  mix(d, thunk, 0.05, 1);
  return fadeEdges(d);
}

// Comedic "fail" horn (two descending detuned saw notes).
function fail() {
  const d = buf(0.9);
  const notes = [
    [233, 0, 0.3],
    [207, 0.3, 0.55],
  ];
  for (const [f, start, len] of notes) {
    const n = buf(len);
    for (let i = 0; i < n.length; i++) {
      const t = i / SR;
      const env = Math.min(1, t / 0.01) * Math.exp(-t * 2.2);
      const vib = 1 + 0.01 * Math.sin(TAU * 6 * t);
      let v = 0;
      for (const det of [1, 1.006, 0.994]) v += ((((f * det * vib * t) % 1) + 1) % 1) * 2 - 1;
      n[i] = v * env;
    }
    lowpass(n, 1600);
    mix(d, n, start, 1);
  }
  return fadeEdges(d);
}

// ---------------------------------------------------------------- music beds

const midi = (m) => 440 * Math.pow(2, (m - 69) / 12);

function pad(freq, dur, amp) {
  const d = buf(dur);
  for (let i = 0; i < d.length; i++) {
    const t = i / SR;
    const env = Math.min(1, t / 0.4) * Math.min(1, (dur - t) / 0.5);
    d[i] =
      amp *
      env *
      (Math.sin(TAU * freq * t) + 0.3 * Math.sin(TAU * freq * 2.001 * t) + 0.12 * Math.sin(TAU * freq * 3 * t));
  }
  return d;
}
function pluck(freq, dur, amp) {
  const d = buf(dur);
  for (let i = 0; i < d.length; i++) {
    const t = i / SR;
    d[i] = amp * Math.exp(-t * 5) * (Math.sin(TAU * freq * t) + 0.4 * Math.sin(TAU * freq * 2 * t) * Math.exp(-t * 8));
  }
  return d;
}

// Calm Vanilla bed: warm major-7 pad + soft plucks, 96 bpm, 4 bars (10 s), seamless loop.
function bedCalm() {
  const bpm = 96;
  const beat = 60 / bpm;
  const bar = beat * 4;
  const d = buf(bar * 4);
  const chords = [
    [48, 55, 59, 64], // Cmaj7
    [45, 52, 55, 60], // Am7
    [41, 48, 52, 57], // Fmaj7
    [43, 50, 55, 59], // G
  ];
  chords.forEach((ch, b) => {
    ch.forEach((m) => mix(d, pad(midi(m), bar + 0.05, 0.12), b * bar));
    const arp = [ch[1] + 12, ch[2] + 12, ch[3] + 12, ch[2] + 12, ch[1] + 12, ch[3] + 12, ch[2] + 12, ch[3] + 24];
    arp.forEach((m, k) => mix(d, pluck(midi(m), 0.9, 0.18), b * bar + k * (beat / 2)));
    // soft kick on 1 and 3
    [0, 2].forEach((q) => {
      const k = buf(0.3);
      for (let i = 0; i < k.length; i++) {
        const t = i / SR;
        k[i] = Math.sin(TAU * (50 + 60 * Math.exp(-t * 30)) * t) * Math.exp(-t * 12);
      }
      mix(d, k, b * bar + q * beat, 0.35);
    });
  });
  return fadeEdges(d, 0.005, 0.02);
}

// Chaotic Romanian-Mode bed: 140 bpm, D harmonic-minor "lăutar" accordion riff,
// pumping bass, hand-clap offbeats. 4 bars, seamless loop.
function bedChaos() {
  const bpm = 140;
  const beat = 60 / bpm;
  const bar = beat * 4;
  const d = buf(bar * 4);
  const kick = buf(0.25);
  for (let i = 0; i < kick.length; i++) {
    const t = i / SR;
    kick[i] = Math.sin(TAU * (45 + 90 * Math.exp(-t * 35)) * t) * Math.exp(-t * 14);
  }
  const clap = buf(0.12);
  for (let i = 0; i < clap.length; i++) clap[i] = noise() * Math.exp(-(i / SR) * 35);
  highpass(clap, 900);
  const hat = buf(0.04);
  for (let i = 0; i < hat.length; i++) hat[i] = noise() * Math.exp(-(i / SR) * 120);
  highpass(hat, 6000);

  const accordion = (m, len, amp) => {
    const f = midi(m);
    const n = buf(len);
    for (let i = 0; i < n.length; i++) {
      const t = i / SR;
      const env = Math.min(1, t / 0.008) * Math.min(1, (len - t) / 0.02);
      let v = 0;
      for (const det of [1, 1.004]) {
        const ph = (f * det * t) % 1;
        v += ph < 0.5 ? 1 : -1; // reedy square pair
      }
      n[i] = amp * env * v;
    }
    return lowpass(n, 3200);
  };
  const bass = (m, len, amp) => {
    const f = midi(m);
    const n = buf(len);
    for (let i = 0; i < n.length; i++) {
      const t = i / SR;
      n[i] = amp * Math.exp(-t * 6) * (Math.sin(TAU * f * t) + 0.5 * Math.sin(TAU * f * 2 * t));
    }
    return n;
  };
  // D harmonic minor: D E F G A Bb C#
  const scale = [62, 64, 65, 67, 69, 70, 73, 74];
  const phrases = [
    [7, 6, 5, 4, 5, 4, 3, 2],
    [4, 6, 7, 6, 4, 3, 2, 1],
    [7, 6, 5, 4, 5, 4, 3, 2],
    [2, 3, 4, 6, 4, 3, 1, 0],
  ];
  const roots = [50, 46, 50, 45]; // D, Bb, D, A
  for (let b = 0; b < 4; b++) {
    for (let q = 0; q < 4; q++) {
      const t0 = b * bar + q * beat;
      mix(d, kick, t0, 0.8);
      mix(d, hat, t0 + beat / 2, 0.35);
      if (q % 2 === 1) mix(d, clap, t0, 0.45);
      mix(d, bass(roots[b], beat * 0.9, 0.45), t0);
      mix(d, bass(roots[b] + 12, beat * 0.4, 0.2), t0 + beat / 2);
    }
    phrases[b].forEach((deg, k) => mix(d, accordion(scale[deg], beat / 2 - 0.01, 0.11), b * bar + k * (beat / 2)));
  }
  return fadeEdges(d, 0.005, 0.02);
}

writeWav("stamp.wav", stamp());
writeWav("knock.wav", knock());
writeWav("coin.wav", coin(), 0.7);
writeWav("spin.wav", spin(), 0.75);
writeWav("whoosh.wav", whoosh(), 0.6);
writeWav("tick.wav", tick(), 0.6);
writeWav("switch.wav", switchClick());
writeWav("fail.wav", fail(), 0.7);
writeWav("bed-calm.wav", bedCalm(), 0.8);
writeWav("bed-chaos.wav", bedChaos(), 0.8);
