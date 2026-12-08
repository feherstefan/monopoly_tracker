import React from "react";
import { AbsoluteFill, interpolate, useCurrentFrame } from "remotion";
import { useLayout } from "../components/layout";
import { Paper } from "../components/Paper";
import { Phone } from "../components/Phone";
import { PopWords, Sfx, useEnter, useShake } from "../components/Kinetic";
import { Stamp } from "../components/Stamp";
import { C, FONT_UI } from "../theme";
import { Mono, rnd, type SceneProps } from "./common";

const clamp = { extrapolateLeft: "clamp", extrapolateRight: "clamp" } as const;
const STAMPS: { t: string; c: string }[] = [
  { t: "ANAF", c: C.stornoLight },
  { t: "PLĂTIT", c: C.violetLight },
  { t: "STORNO", c: C.stornoLight },
  { t: "ÎNCASAT", c: C.mint },
];

// ---------------------------------------------------------------- 10. Payoff
export const PayoffScene: React.FC<SceneProps> = ({ lang, copy, dur }) => {
  const L = useLayout();
  const frame = useCurrentFrame();
  const split = interpolate(frame, [0, 8], [0, 1], clamp);
  const exactAt = Math.round(dur * 0.45);
  const every = 5;
  const hits = Array.from({ length: Math.floor((exactAt + 4) / every) }, (_, i) => 2 + i * every);
  const shake = useShake(hits, 10, 4);

  // halves: chaos = top (vertical) / left (landscape); bank = the other half
  const half = L.vertical ? { w: L.w, h: L.h / 2 } : { w: L.w / 2, h: L.h };
  const bankStyle: React.CSSProperties = L.vertical
    ? { left: 0, top: L.h / 2 + (1 - split) * L.h / 2, width: L.w, height: L.h / 2 }
    : { left: L.w / 2 + (1 - split) * L.w / 2, top: 0, width: L.w / 2, height: L.h };

  const ledger =
    lang === "en"
      ? [
          ["R9", "Ana declared rent tax", "-15"],
          ["R9", "Bogdan repaid the cămătar", "-345"],
          ["R9", "Cristi passed GO", "+200"],
        ]
      : [
          ["R9", "Ana a declarat impozitul", "-15"],
          ["R9", "Bogdan a plătit cămătarul", "-345"],
          ["R9", "Cristi · START", "+200"],
        ];

  return (
    <AbsoluteFill>
      {/* chaos half */}
      <AbsoluteFill style={{ width: half.w, height: half.h, overflow: "hidden" }}>
        <Paper variant="night" />
        <AbsoluteFill style={{ transform: `translate(${shake.x}px, ${shake.y}px) rotate(${shake.r}deg)` }}>
          {hits.map((h, i) => {
            const s = STAMPS[i % STAMPS.length];
            return (
              <Stamp
                key={i}
                text={s.t}
                color={s.c}
                at={h}
                x={60 + rnd(i * 3 + 1) * (half.w - 120)}
                y={60 + rnd(i * 3 + 2) * (half.h - 120)}
                fontSize={44 + rnd(i * 3 + 3) * 30}
                rotate={-25 + rnd(i * 7) * 50}
              />
            );
          })}
          <AbsoluteFill style={{ justifyContent: "center", alignItems: "center", padding: 60 }}>
            <div style={{ background: "rgba(15,31,25,0.82)", padding: "18px 34px", borderRadius: 22 }}>
              <PopWords text={copy.chaos} at={2} size={L.vertical ? 92 : 86} color={C.white} weight={900} align="center" />
            </div>
          </AbsoluteFill>
        </AbsoluteFill>
      </AbsoluteFill>
      {/* bank half */}
      <div style={{ position: "absolute", overflow: "hidden", ...bankStyle }}>
        <AbsoluteFill style={{ backgroundColor: C.paper }}>
          <Paper variant="mint" drift={false} />
        </AbsoluteFill>
        <AbsoluteFill
          style={{
            padding: L.vertical ? "70px 80px 0" : "0 80px",
            justifyContent: L.vertical ? "flex-start" : "center",
            gap: 14,
          }}
        >
          {ledger.map((row, i) => {
            const at = 6 + i * 6;
            const o = interpolate(frame, [at, at + 5], [0, 1], clamp);
            return (
              <div
                key={i}
                style={{
                  display: "flex",
                  gap: 22,
                  opacity: o,
                  borderBottom: `2px solid ${C.paperLine}`,
                  paddingBottom: 10,
                }}
              >
                <Mono size={L.vertical ? 32 : 30} color={C.inkSoft}>{row[0]}</Mono>
                <Mono size={L.vertical ? 32 : 30} style={{ flex: 1 }}>{row[1]}</Mono>
                <Mono size={L.vertical ? 32 : 30} color={row[2].startsWith("+") ? C.credit : C.ink}>{row[2]}</Mono>
              </div>
            );
          })}
          <div style={{ marginTop: 26 }}>
            <PopWords text={copy.exact} at={exactAt} size={L.vertical ? 84 : 76} color={C.cover} weight={900} />
          </div>
        </AbsoluteFill>
      </div>
      {hits.map((h, i) => (i % 2 === 0 ? <Sfx key={i} src="stamp.wav" at={h} volume={0.45} playbackRate={1 + (i % 3) * 0.12} /> : null))}
      <Sfx src="coin.wav" at={exactAt + 4} volume={0.5} />
    </AbsoluteFill>
  );
};

// ------------------------------------------------------------------ 11. End
export const EndScene: React.FC<SceneProps> = ({ copy, dur }) => {
  const L = useLayout();
  const frame = useCurrentFrame();
  const markIn = useEnter(0, 14, 120);
  const phonesIn = useEnter(6, 15, 110);
  const stampAt = Math.min(Math.round(dur * 0.35), 40);
  const fadeOut = interpolate(frame, [dur - 10, dur], [1, 0], clamp);
  const phoneH = L.vertical ? 760 : 820;
  const gap = L.vertical ? 210 : 175;

  return (
    <AbsoluteFill style={{ opacity: fadeOut }}>
      <Paper variant="cover">
        <div
          style={{
            position: "absolute",
            left: L.vertical ? 0 : L.text.x,
            top: L.vertical ? 170 : 0,
            width: L.vertical ? L.w : L.text.w,
            height: L.vertical ? undefined : L.h,
            display: "flex",
            flexDirection: "column",
            alignItems: L.vertical ? "center" : "flex-start",
            justifyContent: "center",
            gap: 18,
          }}
        >
          <div
            style={{
              fontFamily: FONT_UI,
              fontWeight: 900,
              fontStretch: "112%",
              fontSize: L.vertical ? 210 : 230,
              lineHeight: 0.95,
              letterSpacing: "-0.03em",
              color: C.white,
              transform: `translateY(${(1 - markIn) * 60}px)`,
              opacity: markIn,
            }}
          >
            {copy.appName}
          </div>
          <div
            style={{
              fontFamily: FONT_UI,
              fontWeight: 700,
              fontSize: L.vertical ? 58 : 62,
              color: C.mint,
              opacity: interpolate(frame, [6, 14], [0, 1], clamp),
            }}
          >
            {copy.tagline}
          </div>
          <div style={{ display: "flex", gap: 16, marginTop: 14, opacity: interpolate(frame, [12, 20], [0, 1], clamp) }}>
            {[copy.vanillaTag, copy.roTag].map((t, i) => (
              <div
                key={t}
                style={{
                  fontFamily: FONT_UI,
                  fontWeight: 800,
                  fontSize: 28,
                  letterSpacing: "0.16em",
                  padding: "10px 20px",
                  borderRadius: 12,
                  border: `3px solid ${i === 0 ? C.paper : C.violetLight}`,
                  color: i === 0 ? C.paper : C.violetLight,
                }}
              >
                {t}
              </div>
            ))}
          </div>
          <div
            style={{
              fontFamily: FONT_UI,
              fontWeight: 600,
              fontSize: 34,
              color: C.white,
              opacity: interpolate(frame, [16, 24], [0, 0.9], clamp),
              marginTop: 8,
            }}
          >
            {copy.langs}
          </div>
          <div
            style={{
              fontFamily: FONT_UI,
              fontWeight: 500,
              fontSize: 26,
              color: C.paperLine,
              opacity: interpolate(frame, [20, 28], [0, 1], clamp),
            }}
          >
            {copy.disclaimer}
          </div>
          <div
            style={{
              fontFamily: FONT_UI,
              fontWeight: 600,
              fontSize: 28,
              color: C.mint,
              opacity: interpolate(frame, [24, 32], [0, 1], clamp),
            }}
          >
            {copy.lan}
          </div>
        </div>
        <Phone
          src="screens/phone-table.png"
          height={phoneH}
          cx={(L.vertical ? L.w / 2 : 1480) - gap}
          cy={L.vertical ? 1420 : L.h / 2 + 20}
          rotate={-8 * phonesIn}
          translateY={(1 - phonesIn) * 900}
          scale={0.92}
        />
        <Phone
          src="screens/phone-table-ro-dark.png"
          height={phoneH}
          cx={(L.vertical ? L.w / 2 : 1480) + gap}
          cy={L.vertical ? 1440 : L.h / 2 + 40}
          rotate={8 * phonesIn}
          translateY={(1 - phonesIn) * 1000}
          scale={0.92}
        />
        <Stamp
          text="PLĂTIT"
          color={C.mint}
          at={stampAt}
          x={L.vertical ? L.w / 2 : L.text.x + 640}
          y={L.vertical ? 890 : L.h / 2 - 300}
          fontSize={L.vertical ? 52 : 60}
          rotate={-14}
        />
      </Paper>
      <Sfx src="whoosh.wav" at={4} volume={0.45} />
      <Sfx src="stamp.wav" at={stampAt} volume={0.9} />
    </AbsoluteFill>
  );
};
