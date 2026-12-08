import React from "react";
import type { Copy, Lang } from "../script";
import { C, FONT_MONO, FONT_UI } from "../theme";
import type { Layout } from "../components/layout";

export type SceneProps = { lang: Lang; copy: Copy; dur: number };

/** Absolutely positioned text column (top zone when vertical, left when landscape). */
export const TextZone: React.FC<{ L: Layout; children: React.ReactNode; gap?: number; style?: React.CSSProperties }> = ({
  L,
  children,
  gap = 24,
  style,
}) => (
  <div
    style={{
      position: "absolute",
      left: L.text.x,
      top: L.text.y,
      width: L.text.w,
      height: L.text.h,
      display: "flex",
      flexDirection: "column",
      justifyContent: L.vertical ? "flex-start" : "center",
      gap,
      ...style,
    }}
  >
    {children}
  </div>
);

export const Eyebrow: React.FC<{ text: string; color: string; border?: string; opacity?: number }> = ({
  text,
  color,
  border,
  opacity = 1,
}) => (
  <div
    style={{
      alignSelf: "flex-start",
      fontFamily: FONT_UI,
      fontWeight: 800,
      fontSize: 30,
      letterSpacing: "0.18em",
      color,
      border: `3px solid ${border ?? color}`,
      borderRadius: 12,
      padding: "8px 18px",
      fontStretch: "112%",
      opacity,
    }}
  >
    {text}
  </div>
);

export const Mono: React.FC<{ children: React.ReactNode; size: number; color?: string; style?: React.CSSProperties }> = ({
  children,
  size,
  color = C.ink,
  style,
}) => (
  <div style={{ fontFamily: FONT_MONO, fontSize: size, color, fontWeight: 500, letterSpacing: "0.02em", ...style }}>
    {children}
  </div>
);

/** Deterministic pseudo-random in [0,1) from an integer. */
export const rnd = (i: number) => {
  const x = Math.sin(i * 127.1 + 311.7) * 43758.5453;
  return x - Math.floor(x);
};
