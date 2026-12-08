import { BEAT_ORDER, type BeatId } from "./script";
import type { CaptionData } from "./captions/build";
import { LEAD_IN, TAIL } from "./theme";

export type SceneSlot = { id: BeatId; from: number; dur: number };
export type Timeline = { scenes: SceneSlot[]; total: number };

/** Visuals land this many frames before the matching line is spoken. */
const ANTICIPATE = 4;
const MIN_SCENE = 14;
const MIN_END = 3.4; // seconds

/** Scene boundaries follow the voiceover beats (real timestamps or estimate). */
export function computeTimeline(data: CaptionData, fps: number): Timeline {
  const at = (s: number) => Math.round((LEAD_IN + s) * fps);
  const starts: number[] = BEAT_ORDER.map((b, i) => (i === 0 ? 0 : Math.max(0, at(data.beats[b].start) - ANTICIPATE)));
  for (let i = 1; i < starts.length; i++) starts[i] = Math.max(starts[i], starts[i - 1] + MIN_SCENE);

  const lastStart = starts[starts.length - 1];
  const voiceEnd = at(Math.max(data.duration, data.beats.end.end));
  const total = Math.max(voiceEnd + Math.round(TAIL * fps), lastStart + Math.round(MIN_END * fps));

  const scenes = BEAT_ORDER.map((id, i) => {
    const from = starts[i];
    const to = i + 1 < starts.length ? starts[i + 1] : total;
    return { id, from, dur: to - from };
  });
  return { scenes, total };
}

/** Frame (absolute) at which the mode switch flips — matches SwitchScene's flipAt. */
export function switchFlipFrame(t: Timeline): number {
  const s = t.scenes.find((x) => x.id === "switch");
  if (!s) return 0;
  return s.from + Math.max(10, Math.round(s.dur * 0.36));
}
