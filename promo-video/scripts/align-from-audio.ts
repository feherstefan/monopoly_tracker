// Derive caption timings for an existing voiceover MP3 that came without
// timestamps (e.g. generated in the ElevenLabs app / connector).
//
// It estimates per-character timings from the script text, then warps them
// onto the real recording using pauses found by ffmpeg's silencedetect, and
// writes src/captions/{lang}.json with source "audio-aligned".
//
//   npx tsx scripts/align-from-audio.ts            # both languages
//   npx tsx scripts/align-from-audio.ts en         # one language
//
// Requires ffmpeg + ffprobe on PATH. Prefer `npm run voiceover` (real
// ElevenLabs character timestamps) when you have an API key.

import { execFileSync, spawnSync } from "node:child_process";
import { existsSync, writeFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";
import { buildCaptionData, estimateCharTimings, warpCharTimings } from "../src/captions/build";
import { voText, type Lang } from "../src/script";

const ROOT = join(dirname(fileURLToPath(import.meta.url)), "..");

function probeDuration(file: string): number {
  const out = execFileSync("ffprobe", ["-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", file]);
  return parseFloat(out.toString().trim());
}

function detectSilences(file: string): { start: number; end: number }[] {
  const r = spawnSync("ffmpeg", ["-hide_banner", "-nostats", "-i", file, "-af", "silencedetect=noise=-38dB:d=0.18", "-f", "null", "-"], {
    encoding: "utf8",
  });
  const log = `${r.stdout}\n${r.stderr}`;
  const starts = [...log.matchAll(/silence_start: ([0-9.]+)/g)].map((m) => parseFloat(m[1]));
  const ends = [...log.matchAll(/silence_end: ([0-9.]+)/g)].map((m) => parseFloat(m[1]));
  return starts.map((s, i) => ({ start: s, end: ends[i] ?? s }));
}

function align(lang: Lang): void {
  const rel = `audio/voiceover-${lang}.mp3`;
  const file = join(ROOT, "public", rel);
  if (!existsSync(file)) {
    console.warn(`[${lang}] ${rel} not found, skipping`);
    return;
  }
  const duration = probeDuration(file);
  const silences = detectSilences(file);
  let speechStart = 0;
  let speechEnd = duration;
  const inner = silences.filter((s) => {
    if (s.start < 0.05) {
      speechStart = s.end;
      return false;
    }
    if (s.end > duration - 0.05) {
      speechEnd = s.start;
      return false;
    }
    return true;
  });
  const text = voText(lang);
  const est = estimateCharTimings(text);
  const warped = warpCharTimings(
    text,
    est,
    speechStart,
    speechEnd,
    inner.map((s) => (s.start + s.end) / 2),
  );
  const data = buildCaptionData(lang, warped, "audio-aligned", rel, duration);
  const out = join(ROOT, "src", "captions", `${lang}.json`);
  writeFileSync(out, JSON.stringify(data, null, 2) + "\n");
  console.log(
    `[${lang}] ${duration.toFixed(2)}s audio, ${inner.length} pauses, ${data.segments.length} caption segments -> src/captions/${lang}.json`,
  );
}

const args = process.argv.slice(2).filter((a): a is Lang => a === "en" || a === "ro");
for (const lang of args.length ? args : (["en", "ro"] as Lang[])) align(lang);
