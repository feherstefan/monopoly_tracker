import React, { useId } from "react";
import { interpolate, spring, useCurrentFrame, useVideoConfig } from "remotion";
import { FONT_UI } from "../theme";

/**
 * Rotated rubber teller stamp that slams down at `at` (frame, local to the
 * enclosing Sequence). Ink edges are roughened with an SVG turbulence filter.
 */
export const Stamp: React.FC<{
  text: string;
  color: string;
  at: number;
  fontSize?: number;
  rotate?: number;
  x: number;
  y: number;
  /** Anchor: x/y is the stamp centre. */
  double?: boolean;
  fill?: string;
}> = ({ text, color, at, fontSize = 64, rotate = -8, x, y, double = false, fill }) => {
  const frame = useCurrentFrame();
  const { fps } = useVideoConfig();
  const rawId = useId();
  const id = `ink${rawId.replace(/[^a-zA-Z0-9]/g, "")}`;
  const local = frame - at;
  if (local < 0) return null;

  const s = spring({ frame: local, fps, config: { damping: 11, stiffness: 260, mass: 0.6 } });
  const scale = interpolate(s, [0, 1], [2.3, 1]);
  const opacity = interpolate(local, [0, 3], [0, 0.94], { extrapolateRight: "clamp" });
  const wobble = interpolate(local, [0, 6], [6, 0], { extrapolateRight: "clamp" });
  const border = Math.max(4, fontSize * 0.09);

  return (
    <div
      style={{
        position: "absolute",
        left: x,
        top: y,
        transform: `translate(-50%, -50%) rotate(${rotate + wobble}deg) scale(${scale})`,
        opacity,
        pointerEvents: "none",
      }}
    >
      <svg width="0" height="0" style={{ position: "absolute" }}>
        <defs>
          <filter id={id} x="-10%" y="-10%" width="120%" height="120%">
            <feTurbulence type="fractalNoise" baseFrequency="0.9" numOctaves={2} seed={7} result="n" />
            <feDisplacementMap in="SourceGraphic" in2="n" scale={fontSize * 0.06} result="d" />
            <feTurbulence type="fractalNoise" baseFrequency="0.035" numOctaves={3} seed={3} result="blot" />
            <feColorMatrix
              in="blot"
              type="matrix"
              values="0 0 0 0 0  0 0 0 0 0  0 0 0 0 0  0 0 0 -2.2 1.75"
              result="mask"
            />
            <feComposite in="d" in2="mask" operator="in" />
          </filter>
        </defs>
      </svg>
      <div
        style={{
          filter: `url(#${id})`,
          border: `${border}px solid ${color}`,
          outline: double ? `${border * 0.5}px solid ${color}` : undefined,
          outlineOffset: double ? border * 0.8 : undefined,
          borderRadius: fontSize * 0.22,
          padding: `${fontSize * 0.1}px ${fontSize * 0.36}px`,
          color,
          background: fill,
          fontFamily: FONT_UI,
          fontWeight: 800,
          fontSize,
          letterSpacing: "0.14em",
          lineHeight: 1.1,
          whiteSpace: "nowrap",
          textTransform: "uppercase",
          fontStretch: "112%",
        }}
      >
        {text}
      </div>
    </div>
  );
};
