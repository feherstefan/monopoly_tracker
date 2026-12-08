// CEC-passbook visual world, matching the app.
export const C = {
  cover: "#0F4D3A", // bottle-green passbook cover
  coverDeep: "#0A3A2B",
  paper: "#E4EEE6", // mint security paper
  paperLine: "#9FBFAD",
  ink: "#1A2420",
  inkSoft: "#4A5A53",
  violet: "#5B3A8C", // teller-stamp ink
  violetLight: "#B79CE6",
  storno: "#B3261E",
  stornoLight: "#F08A7E",
  credit: "#0F6B4C",
  mint: "#7FD3A8", // accent used by the dark theme
  night: "#0F1F19", // dark theme paper
  nightLine: "#1E3A2F",
  white: "#F4F8F5",
} as const;

export const FONT_UI = "Archivo, 'Helvetica Neue', Arial, sans-serif";
export const FONT_MONO = "'JetBrains Mono', Menlo, monospace";

export const FPS = 30;
/** Seconds of picture before the voiceover starts. */
export const LEAD_IN = 0.5;
/** Seconds the end card holds after the voiceover ends. */
export const TAIL = 2.6;
