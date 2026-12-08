// Pure (DOM/Node-free) caption maths shared by the compositions and the scripts.
//
// Everything is derived from per-character timings over voText(lang):
//   - ElevenLabs /with-timestamps gives real ones,
//   - estimateCharTimings() synthesises them from text length,
//   - warpCharTimings() bends estimates onto pauses detected in a real audio file.

import { BEAT_ORDER, beatCharRanges, voText, type BeatId, type Lang } from "../script";

export type Word = { text: string; start: number; end: number };
export type Segment = { text: string; start: number; end: number; words: Word[] };
export type BeatTiming = { start: number; end: number };
export type CaptionSource = "elevenlabs-timestamps" | "audio-aligned" | "estimated";

export type CaptionData = {
  lang: Lang;
  source: CaptionSource;
  /** Path relative to public/, or null when there is no voiceover file. */
  audioFile: string | null;
  /** Seconds of voiceover audio (or estimated speech) from t=0 of the file. */
  duration: number;
  beats: Record<BeatId, BeatTiming>;
  segments: Segment[];
};

export type CharTimings = { starts: number[]; ends: number[] };

const MAX_WORDS_PER_SEGMENT = 6;

/** Synthetic per-char timings: a constant speaking rate plus pauses at punctuation. */
export function estimateCharTimings(text: string, charsPerSecond = 15): CharTimings {
  const starts: number[] = [];
  const ends: number[] = [];
  let t = 0;
  for (let i = 0; i < text.length; i++) {
    const c = text[i];
    starts.push(t);
    let d = 1 / charsPerSecond;
    if (c === "." && text[i + 1] === ".") d += 0.12; // ellipsis builds suspense
    else if (c === "." || c === "!" || c === "?") d += 0.34;
    else if (c === "," || c === ";" || c === ":") d += 0.14;
    t += d;
    ends.push(t);
  }
  return { starts, ends };
}

/** Indices (into text) of characters that end a sentence-ish phrase: likely pauses. */
export function pauseAnchors(text: string): number[] {
  const out: number[] = [];
  for (let i = 0; i < text.length; i++) {
    const c = text[i];
    const next = text[i + 1];
    if ((c === "." || c === "!" || c === "?") && next !== "." && (next === undefined || next === " ")) {
      if (i < text.length - 1) out.push(i);
    }
  }
  return out;
}

/**
 * Warp estimated char timings onto a real recording.
 * speechStart/speechEnd: first/last non-silent second of the audio.
 * silences: midpoints (s) of detected pauses. Each sentence end in the text is
 * matched to the nearest unused silence within `window` seconds of its linearly
 * scaled estimate; the timeline is then piecewise-linearly warped through
 * those anchors.
 */
export function warpCharTimings(
  text: string,
  est: CharTimings,
  speechStart: number,
  speechEnd: number,
  silences: number[],
  window = 1.0,
): CharTimings {
  const estTotal = est.ends[est.ends.length - 1];
  const scale = (speechEnd - speechStart) / estTotal;
  const lin = (t: number) => speechStart + t * scale;

  // anchor pairs: [estimated time, real time]
  const anchors: [number, number][] = [[0, speechStart]];
  const used = new Set<number>();
  for (const idx of pauseAnchors(text)) {
    // the pause sits between the punctuation end and the next word start
    const estMid = (est.ends[idx] + (est.starts[idx + 2] ?? est.ends[idx])) / 2;
    // guess relative to the previous anchor so drift does not accumulate
    const prev = anchors[anchors.length - 1];
    const remainingScale = (speechEnd - prev[1]) / Math.max(1e-6, estTotal - prev[0]);
    const guess = anchors.length > 1 ? prev[1] + (estMid - prev[0]) * remainingScale : lin(estMid);
    let best = -1;
    let bestDist = window;
    silences.forEach((s, k) => {
      const dist = Math.abs(s - guess);
      if (!used.has(k) && dist < bestDist) {
        best = k;
        bestDist = dist;
      }
    });
    const last = anchors[anchors.length - 1];
    if (best >= 0 && silences[best] > last[1] && estMid > last[0]) {
      used.add(best);
      anchors.push([estMid, silences[best]]);
    }
  }
  anchors.push([estTotal, speechEnd]);

  const warp = (t: number) => {
    for (let k = 1; k < anchors.length; k++) {
      const [e0, r0] = anchors[k - 1];
      const [e1, r1] = anchors[k];
      if (t <= e1 || k === anchors.length - 1) {
        const p = e1 === e0 ? 0 : (t - e0) / (e1 - e0);
        return r0 + p * (r1 - r0);
      }
    }
    return t;
  };
  return { starts: est.starts.map(warp), ends: est.ends.map(warp) };
}

/** Turn per-char timings for voText(lang) into words, caption segments and beat timings. */
export function buildCaptionData(
  lang: Lang,
  timings: CharTimings,
  source: CaptionSource,
  audioFile: string | null,
  duration?: number,
): CaptionData {
  const text = voText(lang);
  if (timings.starts.length !== text.length) {
    throw new Error(`timings length ${timings.starts.length} != text length ${text.length} for ${lang}`);
  }

  // words with char spans
  const words: (Word & { from: number; to: number })[] = [];
  const re = /\S+/g;
  let m: RegExpExecArray | null;
  while ((m = re.exec(text))) {
    const from = m.index;
    const to = m.index + m[0].length - 1;
    words.push({ text: m[0], start: timings.starts[from], end: timings.ends[to], from, to });
  }

  // segments: split at sentence ends, then chunk long sentences evenly
  const segments: Segment[] = [];
  let sentence: typeof words = [];
  const flush = () => {
    if (!sentence.length) return;
    const chunks = Math.ceil(sentence.length / MAX_WORDS_PER_SEGMENT);
    const per = Math.ceil(sentence.length / chunks);
    for (let i = 0; i < sentence.length; i += per) {
      const ws = sentence.slice(i, i + per);
      segments.push({
        text: ws.map((w) => w.text).join(" "),
        start: ws[0].start,
        end: ws[ws.length - 1].end,
        words: ws.map(({ text: t, start, end }) => ({ text: t, start, end })),
      });
    }
    sentence = [];
  };
  for (const w of words) {
    sentence.push(w);
    if (/[.!?]$/.test(w.text) && !/\.\.\.$/.test(w.text)) flush();
  }
  flush();

  const ranges = beatCharRanges(lang);
  const beats = {} as Record<BeatId, BeatTiming>;
  for (const b of BEAT_ORDER) {
    const r = ranges[b];
    beats[b] = { start: timings.starts[r.start], end: timings.ends[r.end - 1] };
  }

  const round = (n: number) => Math.round(n * 1000) / 1000;
  return {
    lang,
    source,
    audioFile,
    duration: round(duration ?? timings.ends[timings.ends.length - 1]),
    beats: Object.fromEntries(
      Object.entries(beats).map(([k, v]) => [k, { start: round(v.start), end: round(v.end) }]),
    ) as Record<BeatId, BeatTiming>,
    segments: segments.map((s) => ({
      text: s.text,
      start: round(s.start),
      end: round(s.end),
      words: s.words.map((w) => ({ text: w.text, start: round(w.start), end: round(w.end) })),
    })),
  };
}

export const estimatedCaptions = (lang: Lang): CaptionData =>
  buildCaptionData(lang, estimateCharTimings(voText(lang)), "estimated", null);
