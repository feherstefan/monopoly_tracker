// Loads src/captions/{en,ro}.json when present (written by
// scripts/generate-voiceover.ts or scripts/align-from-audio.ts) and falls back
// to estimated timings otherwise. require.context lets the bundle build even
// when the JSON files do not exist yet.

import type { Lang } from "../script";
import { estimatedCaptions, type CaptionData } from "./build";

type JsonContext = {
  keys(): string[];
  (id: string): unknown;
};
type WebpackRequire = {
  context(dir: string, recursive: boolean, filter: RegExp): JsonContext;
};

// After type-stripping this is a literal `require.context(...)`, which webpack
// resolves at bundle time.
const ctx = (require as unknown as WebpackRequire).context("./", false, /^\.\/(en|ro)\.json$/);

const isCaptionData = (x: unknown): x is CaptionData =>
  typeof x === "object" &&
  x !== null &&
  Array.isArray((x as CaptionData).segments) &&
  typeof (x as CaptionData).beats === "object";

export function loadCaptions(lang: Lang): CaptionData {
  const key = `./${lang}.json`;
  if (ctx.keys().includes(key)) {
    const raw = ctx(key);
    const data = (raw as { default?: unknown }).default ?? raw;
    if (isCaptionData(data)) return data;
  }
  return estimatedCaptions(lang);
}
