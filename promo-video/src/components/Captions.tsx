import React from "react";
import { interpolate, useCurrentFrame, useVideoConfig } from "remotion";
import type { CaptionData } from "../captions/build";
import { C, FONT_UI, LEAD_IN } from "../theme";
import { useLayout } from "./layout";

/**
 * Burned-in captions synced from the timestamps JSON (or the estimate).
 * Shows one segment at a time; the word being spoken is highlighted.
 */
export const Captions: React.FC<{ data: CaptionData; dark: boolean }> = ({ data, dark }) => {
  const frame = useCurrentFrame();
  const { fps } = useVideoConfig();
  const L = useLayout();
  const t = frame / fps - LEAD_IN;

  // keep a segment up through short gaps so captions don't flicker
  const idx = data.segments.findIndex((s, i) => {
    const next = data.segments[i + 1];
    const until = next ? Math.min(next.start, s.end + 0.6) : s.end + 0.8;
    return t >= s.start - 0.05 && t < until;
  });
  if (idx < 0) return null;
  const seg = data.segments[idx];
  const appear = interpolate(t, [seg.start - 0.05, seg.start + 0.1], [0, 1], {
    extrapolateLeft: "clamp",
    extrapolateRight: "clamp",
  });

  const size = L.vertical ? 50 : 40;
  const bg = dark ? "rgba(228,238,230,0.96)" : "rgba(15,77,58,0.95)";
  const fg = dark ? C.ink : C.white;
  const active = dark ? C.violet : C.mint;

  return (
    <div
      style={{
        position: "absolute",
        left: L.captions.x,
        top: L.captions.y,
        width: L.captions.w,
        display: "flex",
        justifyContent: L.vertical ? "center" : "flex-start",
        opacity: appear,
        transform: `translateY(${(1 - appear) * 12}px)`,
      }}
    >
      <div
        style={{
          background: bg,
          color: fg,
          fontFamily: FONT_UI,
          fontWeight: 700,
          fontSize: size,
          lineHeight: 1.22,
          padding: `${size * 0.32}px ${size * 0.55}px`,
          borderRadius: size * 0.35,
          textAlign: L.vertical ? "center" : "left",
          maxWidth: L.captions.w,
          boxShadow: "0 10px 30px rgba(0,0,0,0.18)",
        }}
      >
        {seg.words.map((w, i) => {
          const spoken = t >= w.start;
          const current = spoken && t < w.end + 0.05;
          return (
            <span
              key={i}
              style={{
                color: current ? active : fg,
                opacity: spoken ? 1 : 0.55,
                marginRight: i === seg.words.length - 1 ? 0 : "0.26em",
                display: "inline-block",
              }}
            >
              {w.text}
            </span>
          );
        })}
      </div>
    </div>
  );
};
