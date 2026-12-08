import React, { useMemo } from "react";
import { AbsoluteFill, useCurrentFrame, useVideoConfig } from "remotion";
import { C } from "../theme";

type Variant = "mint" | "night" | "cover";

const palette: Record<Variant, { bg: string; line: string; opacity: number }> = {
  mint: { bg: C.paper, line: C.paperLine, opacity: 0.55 },
  night: { bg: C.night, line: C.nightLine, opacity: 0.9 },
  cover: { bg: C.cover, line: "#1B6A51", opacity: 0.7 },
};

/** Security-paper background with fine guilloché line work, like the app. */
export const Paper: React.FC<{ variant?: Variant; drift?: boolean; children?: React.ReactNode }> = ({
  variant = "mint",
  drift = true,
  children,
}) => {
  const { width, height } = useVideoConfig();
  const frame = useCurrentFrame();
  const p = palette[variant];

  const paths = useMemo(() => {
    const out: string[] = [];
    const spacing = 15;
    const rows = Math.ceil((height + 200) / spacing);
    for (let r = 0; r < rows; r++) {
      const y0 = r * spacing - 100;
      const phase = r * 0.37;
      let d = "";
      for (let x = -40; x <= width + 40; x += 16) {
        const y =
          y0 +
          6 * Math.sin(x * 0.012 + phase) +
          3.5 * Math.sin(x * 0.031 - phase * 1.7) +
          2 * Math.sin(x * 0.0045 + r * 0.11);
        d += `${x === -40 ? "M" : "L"}${x.toFixed(1)},${y.toFixed(1)}`;
      }
      out.push(d);
    }
    return out;
  }, [width, height]);

  const dx = drift ? (frame * 0.25) % 64 : 0;

  return (
    <AbsoluteFill style={{ backgroundColor: p.bg }}>
      <svg
        width={width + 80}
        height={height}
        style={{ position: "absolute", left: -40 - dx * 0.5, top: 0, opacity: p.opacity }}
      >
        {paths.map((d, i) => (
          <path key={i} d={d} fill="none" stroke={p.line} strokeWidth={1.1} />
        ))}
      </svg>
      {variant === "cover" ? <CoverFrame /> : null}
      {children}
    </AbsoluteFill>
  );
};

/** Embossed double border of a passbook cover. */
const CoverFrame: React.FC = () => {
  const { width, height } = useVideoConfig();
  const m = 36;
  return (
    <svg width={width} height={height} style={{ position: "absolute", inset: 0 }}>
      <rect
        x={m}
        y={m}
        width={width - m * 2}
        height={height - m * 2}
        rx={28}
        fill="none"
        stroke="#2B7A5F"
        strokeWidth={3}
      />
      <rect
        x={m + 14}
        y={m + 14}
        width={width - (m + 14) * 2}
        height={height - (m + 14) * 2}
        rx={20}
        fill="none"
        stroke="#0A3A2B"
        strokeWidth={2}
      />
    </svg>
  );
};
