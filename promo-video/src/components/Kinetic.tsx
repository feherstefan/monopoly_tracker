import React from "react";
import { Html5Audio, interpolate, Sequence, spring, staticFile, useCurrentFrame, useVideoConfig } from "remotion";
import { FONT_UI } from "../theme";

/** Words that spring up one after another. */
export const PopWords: React.FC<{
  text: string;
  at?: number;
  stagger?: number;
  size: number;
  color: string;
  weight?: number;
  stretch?: number;
  align?: "left" | "center";
  lineHeight?: number;
  letterSpacing?: string;
  uppercase?: boolean;
  /** Words (case-insensitive, punctuation ignored) to paint in `accent`. */
  highlight?: string[];
  accent?: string;
  style?: React.CSSProperties;
}> = ({
  text,
  at = 0,
  stagger = 3,
  size,
  color,
  weight = 800,
  stretch = 100,
  align = "left",
  lineHeight = 1.02,
  letterSpacing = "-0.02em",
  uppercase = false,
  highlight = [],
  accent,
  style,
}) => {
  const frame = useCurrentFrame();
  const { fps } = useVideoConfig();
  const words = text.split(" ");
  const norm = (s: string) => s.toLowerCase().replace(/[^\p{L}\p{N}]/gu, "");
  const hl = new Set(highlight.map(norm));
  return (
    <div
      style={{
        fontFamily: FONT_UI,
        fontWeight: weight,
        fontStretch: `${stretch}%`,
        fontSize: size,
        lineHeight,
        letterSpacing,
        color,
        textAlign: align,
        textTransform: uppercase ? "uppercase" : undefined,
        ...style,
      }}
    >
      {words.map((w, i) => {
        const local = frame - at - i * stagger;
        const s = spring({ frame: local, fps, config: { damping: 14, stiffness: 180 } });
        const y = interpolate(s, [0, 1], [size * 0.6, 0]);
        const o = interpolate(local, [0, 4], [0, 1], { extrapolateLeft: "clamp", extrapolateRight: "clamp" });
        return (
          <span
            key={i}
            style={{
              display: "inline-block",
              transform: `translateY(${y}px)`,
              opacity: o,
              marginRight: i === words.length - 1 ? 0 : "0.24em",
              color: hl.has(norm(w)) && accent ? accent : undefined,
            }}
          >
            {w}
          </span>
        );
      })}
    </div>
  );
};

/** Ease-out entrance value 0..1 starting at `at`. */
export const useEnter = (at = 0, damping = 16, stiffness = 140): number => {
  const frame = useCurrentFrame();
  const { fps } = useVideoConfig();
  return spring({ frame: frame - at, fps, config: { damping, stiffness } });
};

/** Decaying camera shake that starts at each frame listed in `hits`. */
export const useShake = (hits: number[], intensity = 18, decay = 9): { x: number; y: number; r: number } => {
  const frame = useCurrentFrame();
  let x = 0;
  let y = 0;
  let r = 0;
  for (const h of hits) {
    const t = frame - h;
    if (t < 0 || t > decay * 3) continue;
    const a = intensity * Math.exp(-t / decay);
    x += a * Math.sin(t * 2.1 + h);
    y += a * Math.cos(t * 2.7 + h * 0.5);
    r += a * 0.04 * Math.sin(t * 1.7);
  }
  return { x, y, r };
};

/** One-shot sound effect at a local frame. */
export const Sfx: React.FC<{ src: string; at: number; volume?: number; playbackRate?: number }> = ({
  src,
  at,
  volume = 0.8,
  playbackRate = 1,
}) => (
  <Sequence from={Math.max(0, Math.round(at))} layout="none" name={`sfx ${src}`}>
    <Html5Audio src={staticFile(`sfx/${src}`)} volume={volume} playbackRate={playbackRate} />
  </Sequence>
);
