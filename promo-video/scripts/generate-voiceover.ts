// Reproducible voiceover pipeline.
//
// Reads ELEVENLABS_API_KEY from promo-video/.env, calls the ElevenLabs
// text-to-speech *with-timestamps* endpoint for EN and RO, and writes:
//   public/audio/voiceover-{en,ro}.mp3
//   src/captions/{en,ro}.json      (char timings -> words -> caption segments + beat timings)
//
//   npm run voiceover              # both languages
//   npm run voiceover -- ro        # one language
//
// The script text lives in src/script.ts (VO). Scene timings follow the
// beats in the JSON automatically, so re-rendering after this is enough.
// Each run spends ElevenLabs credits (one request per language).

import "dotenv/config";
import { mkdirSync, writeFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";
import { buildCaptionData, estimateCharTimings, type CharTimings } from "../src/captions/build";
import { voText, type Lang } from "../src/script";

const ROOT = join(dirname(fileURLToPath(import.meta.url)), "..");

const VOICES: Record<Lang, string> = {
  // "Killian - Clear, Warm, Upbeat & Friendly" (American English)
  en: process.env.ELEVENLABS_VOICE_EN || "Whez8hBysHW6IVGRgjGA",
  // "Sandy - Premium Voice Dynamic Expressive" (native Romanian, comedic range)
  ro: process.env.ELEVENLABS_VOICE_RO || "LCWl46TPLCb5TeAV1vxr",
};
const MODEL = process.env.ELEVENLABS_MODEL || "eleven_multilingual_v2";

type Alignment = {
  characters: string[];
  character_start_times_seconds: number[];
  character_end_times_seconds: number[];
};
type WithTimestampsResponse = {
  audio_base64: string;
  alignment: Alignment | null;
  normalized_alignment: Alignment | null;
};

/**
 * Map the API's character alignment back onto our exact text. Usually they
 * are identical; if the service normalised something, walk both strings and
 * interpolate timings for characters that have no counterpart.
 */
function alignToText(text: string, a: Alignment): CharTimings {
  const src = a.characters;
  if (src.join("") === text) {
    return { starts: a.character_start_times_seconds, ends: a.character_end_times_seconds };
  }
  const starts: (number | null)[] = new Array(text.length).fill(null);
  const ends: (number | null)[] = new Array(text.length).fill(null);
  let j = 0;
  for (let i = 0; i < text.length && j < src.length; i++) {
    // look ahead a little in the alignment for the same char
    let k = j;
    while (k < src.length && k - j < 4 && src[k] !== text[i]) k++;
    if (k < src.length && src[k] === text[i]) {
      starts[i] = a.character_start_times_seconds[k];
      ends[i] = a.character_end_times_seconds[k];
      j = k + 1;
    }
  }
  // fill gaps by linear interpolation between known neighbours
  const fill = (arr: (number | null)[]): number[] => {
    const out = arr.slice();
    let last = -1;
    for (let i = 0; i <= out.length; i++) {
      if (i === out.length || out[i] !== null) {
        const from = last >= 0 ? (out[last] as number) : 0;
        const to = i < out.length ? (out[i] as number) : from;
        for (let g = last + 1; g < i; g++) out[g] = from + ((to - from) * (g - last)) / (i - last);
        last = i;
      }
    }
    return out as number[];
  };
  return { starts: fill(starts), ends: fill(ends) };
}

async function generate(lang: Lang, apiKey: string): Promise<void> {
  const text = voText(lang);
  const url = `https://api.elevenlabs.io/v1/text-to-speech/${VOICES[lang]}/with-timestamps?output_format=mp3_44100_128`;
  console.log(`[${lang}] requesting ${text.length} chars, voice ${VOICES[lang]}, model ${MODEL}`);
  const res = await fetch(url, {
    method: "POST",
    headers: { "xi-api-key": apiKey, "Content-Type": "application/json", Accept: "application/json" },
    body: JSON.stringify({
      text,
      model_id: MODEL,
      language_code: lang,
      voice_settings: { stability: 0.4, similarity_boost: 0.8, style: lang === "ro" ? 0.55 : 0.35, use_speaker_boost: true },
    }),
  });
  if (!res.ok) {
    throw new Error(`[${lang}] ElevenLabs ${res.status}: ${await res.text()}`);
  }
  const json = (await res.json()) as WithTimestampsResponse;
  const audio = Buffer.from(json.audio_base64, "base64");
  const rel = `audio/voiceover-${lang}.mp3`;
  mkdirSync(join(ROOT, "public", "audio"), { recursive: true });
  writeFileSync(join(ROOT, "public", rel), audio);

  const alignment = json.alignment ?? json.normalized_alignment;
  let timings: CharTimings;
  let source: "elevenlabs-timestamps" | "estimated";
  if (alignment && alignment.characters.length) {
    timings = alignToText(text, alignment);
    source = "elevenlabs-timestamps";
  } else {
    console.warn(`[${lang}] no alignment in response, estimating caption timings`);
    timings = estimateCharTimings(text);
    source = "estimated";
  }
  const duration = alignment?.character_end_times_seconds.at(-1);
  const data = buildCaptionData(lang, timings, source, rel, duration);
  mkdirSync(join(ROOT, "src", "captions"), { recursive: true });
  writeFileSync(join(ROOT, "src", "captions", `${lang}.json`), JSON.stringify(data, null, 2) + "\n");
  console.log(`[${lang}] wrote public/${rel} (${(audio.length / 1024).toFixed(0)} KB) + src/captions/${lang}.json (${data.segments.length} segments, ${data.duration}s)`);
}

async function main(): Promise<void> {
  const apiKey = process.env.ELEVENLABS_API_KEY;
  if (!apiKey) {
    console.error("ELEVENLABS_API_KEY is missing. Copy .env.example to .env and set it.");
    process.exit(1);
  }
  const args = process.argv.slice(2).filter((a): a is Lang => a === "en" || a === "ro");
  for (const lang of args.length ? args : (["en", "ro"] as Lang[])) {
    await generate(lang, apiKey);
  }
}

main().catch((err: unknown) => {
  console.error(err instanceof Error ? err.message : err);
  process.exit(1);
});
