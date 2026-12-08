import React from "react";
import { AbsoluteFill, interpolate, spring, useCurrentFrame, useVideoConfig } from "remotion";
import { useLayout } from "../components/layout";
import { Paper } from "../components/Paper";
import { Phone } from "../components/Phone";
import { PopWords, Sfx, useEnter, useShake } from "../components/Kinetic";
import { Stamp } from "../components/Stamp";
import { C, FONT_MONO, FONT_UI } from "../theme";
import { Eyebrow, Mono, TextZone, type SceneProps } from "./common";

const clamp = { extrapolateLeft: "clamp", extrapolateRight: "clamp" } as const;

// ---------------------------------------------------------------- 5. Switch
export const SwitchScene: React.FC<SceneProps> = ({ copy, dur }) => {
  const L = useLayout();
  const frame = useCurrentFrame();
  const { fps } = useVideoConfig();
  const flipAt = Math.max(10, Math.round(dur * 0.36));
  const knob = spring({ frame: frame - flipAt, fps, config: { damping: 12, stiffness: 300 } });
  const night = interpolate(frame, [flipAt, flipAt + 4], [0, 1], clamp);
  const flash = interpolate(frame, [flipAt, flipAt + 2, flipAt + 7], [0, 0.85, 0], clamp);
  const stampAt = flipAt + 5;
  const shake = useShake([flipAt, stampAt], 26, 7);

  const pillW = L.vertical ? 560 : 640;
  const pillH = L.vertical ? 200 : 220;
  const knobD = pillH - 28;
  const labelColor = night > 0.5 ? C.white : C.ink;

  return (
    <AbsoluteFill style={{ transform: `translate(${shake.x}px, ${shake.y}px) rotate(${shake.r}deg)` }}>
      <Paper variant="mint" />
      <AbsoluteFill style={{ opacity: night }}>
        <Paper variant="night" />
      </AbsoluteFill>
      <AbsoluteFill style={{ justifyContent: "center", alignItems: "center", gap: 56, paddingBottom: L.vertical ? 240 : 60 }}>
        <PopWords text={copy.flip} at={0} size={L.vertical ? 84 : 92} color={labelColor} align="center" />
        <div
          style={{
            position: "relative",
            width: pillW,
            height: pillH,
            borderRadius: pillH,
            background: interpolate(knob, [0, 1], [0, 1]) > 0.5 ? C.storno : C.cover,
            boxShadow: "inset 0 6px 18px rgba(0,0,0,0.35)",
            border: `6px solid ${night > 0.5 ? C.white : C.ink}`,
          }}
        >
          <div
            style={{
              position: "absolute",
              top: 8,
              left: 8 + knob * (pillW - knobD - 28),
              width: knobD,
              height: knobD,
              borderRadius: knobD,
              background: C.paper,
              boxShadow: "0 8px 20px rgba(0,0,0,0.4)",
            }}
          />
        </div>
        <div style={{ display: "flex", gap: pillW * 0.55, fontFamily: FONT_UI, fontWeight: 800, fontSize: 32, letterSpacing: "0.16em", color: labelColor }}>
          <span style={{ opacity: 1 - night * 0.6 }}>{copy.vanillaTag}</span>
          <span style={{ opacity: 0.4 + night * 0.6 }}>RO</span>
        </div>
      </AbsoluteFill>
      <Stamp
        text={copy.modeName}
        color={C.storno}
        fill="rgba(15,31,25,0.6)"
        at={stampAt}
        x={L.vertical ? L.w / 2 : L.w / 2 + 180}
        y={L.vertical ? 1300 : 820}
        fontSize={L.vertical ? 58 : 72}
        rotate={-7}
        double
      />
      <AbsoluteFill style={{ backgroundColor: C.white, opacity: flash }} />
      <Sfx src="switch.wav" at={flipAt} volume={0.9} />
      <Sfx src="whoosh.wav" at={flipAt - 4} volume={0.5} />
      <Sfx src="stamp.wav" at={stampAt} volume={1} />
    </AbsoluteFill>
  );
};

// ------------------------------------------------------------------ 6. ANAF
export const AnafScene: React.FC<SceneProps> = ({ lang, copy, dur }) => {
  const L = useLayout();
  const frame = useCurrentFrame();
  const knocks = [2, 8, 14];
  const shake = useShake(knocks, 14, 4);
  const phoneIn = useEnter(0, 14, 160);
  const lineAt = Math.round(dur * 0.3);
  const fineAt = Math.round(dur * 0.5);
  const stampAt = Math.round(dur * 0.58);
  const stampShake = useShake([stampAt], 20, 6);

  return (
    <Paper variant="night">
      <AbsoluteFill style={{ transform: `translate(${stampShake.x}px, ${stampShake.y}px)` }}>
        <TextZone L={L} gap={L.vertical ? 20 : 30}>
          <div style={{ transform: `translate(${shake.x}px, ${shake.y}px) rotate(${shake.r}deg)` }}>
            <PopWords text={copy.knock} at={1} stagger={6} size={L.vertical ? 120 : 132} color={C.stornoLight} weight={900} stretch={110} />
          </div>
          <PopWords text={copy.anafLine} at={lineAt} size={L.vertical ? 64 : 70} color={C.white} weight={700} />
          <div
            style={{
              opacity: interpolate(frame, [fineAt, fineAt + 6], [0, 1], clamp),
              transform: `translateY(${interpolate(frame, [fineAt, fineAt + 8], [20, 0], clamp)}px)`,
              alignSelf: "flex-start",
              border: `3px solid ${C.violetLight}`,
              borderRadius: 16,
              padding: "12px 22px",
            }}
          >
            <Mono size={L.vertical ? 38 : 40} color={C.violetLight}>
              {copy.anafFine}
            </Mono>
          </div>
        </TextZone>
        <Phone
          src={lang === "ro" ? "screens/phone-prompt-ro.png" : "screens/phone-prompt.png"}
          height={L.phone.height}
          cx={L.phone.cx}
          cy={L.phone.cy}
          translateX={(1 - phoneIn) * (L.vertical ? 0 : 700) + shake.x * 0.6}
          translateY={(1 - phoneIn) * (L.vertical ? 900 : 0)}
          rotate={3}
        >
          <Stamp
            text="ANAF"
            color={C.storno}
            at={stampAt}
            x={L.phone.height * 0.23}
            y={L.phone.height * 0.2}
            fontSize={L.phone.height * 0.085}
            rotate={-14}
            fill="rgba(228,238,230,0.35)"
          />
        </Phone>
      </AbsoluteFill>
      <Sfx src="knock.wav" at={1} volume={1} />
      <Sfx src="stamp.wav" at={stampAt} volume={1} />
    </Paper>
  );
};

// ----------------------------------------------------------------- 7. Șpagă
export const SpagaScene: React.FC<SceneProps> = ({ copy, dur }) => {
  const L = useLayout();
  const frame = useCurrentFrame();
  const failAt = Math.round(dur * 0.58);
  const spinFrames = Math.min(frame, failAt);
  const angle = spinFrames * 34; // degrees per frame
  const landed = frame >= failAt;
  const sx = landed ? 1 : Math.cos((angle * Math.PI) / 180);
  const face = Math.floor((angle + 90) / 180) % 2 === 0;
  const coinBob = landed ? 0 : -Math.abs(Math.sin((spinFrames / Math.max(1, failAt)) * Math.PI)) * 140;
  const D = L.vertical ? 380 : 420;
  const shake = useShake([failAt + 2], 22, 6);

  return (
    <Paper variant="night">
      <AbsoluteFill style={{ transform: `translate(${shake.x}px, ${shake.y}px)` }}>
        <TextZone L={L} gap={L.vertical ? 18 : 28}>
          <PopWords text={copy.spagaTitle} at={0} size={L.vertical ? 150 : 170} color={C.violetLight} weight={900} />
          <PopWords text={copy.spagaOdds} at={5} stagger={2} size={L.vertical ? 50 : 54} color={C.white} weight={600} />
          <div
            style={{
              opacity: interpolate(frame, [failAt, failAt + 4], [0, 1], clamp),
              transform: `scale(${interpolate(frame, [failAt, failAt + 6], [1.3, 1], clamp)})`,
              transformOrigin: "left center",
              fontFamily: FONT_UI,
              fontWeight: 800,
              fontSize: L.vertical ? 54 : 58,
              color: C.stornoLight,
            }}
          >
            {copy.spagaFail}
          </div>
        </TextZone>
        <div
          style={{
            position: "absolute",
            left: L.phone.cx - D / 2,
            top: L.phone.cy - D / 2 + coinBob,
            width: D,
            height: D,
            transform: `scaleX(${Math.max(0.04, Math.abs(sx))})`,
          }}
        >
          <div
            style={{
              width: "100%",
              height: "100%",
              borderRadius: "50%",
              background: face || landed ? "radial-gradient(circle at 35% 30%, #CDB6F2, #5B3A8C 75%)" : "radial-gradient(circle at 35% 30%, #A7E7C4, #0F6B4C 75%)",
              border: "10px solid rgba(255,255,255,0.25)",
              boxShadow: "0 30px 60px rgba(0,0,0,0.45), inset 0 0 0 14px rgba(0,0,0,0.12)",
              display: "flex",
              alignItems: "center",
              justifyContent: "center",
              fontFamily: FONT_UI,
              fontWeight: 900,
              fontSize: D * 0.27,
              color: C.white,
            }}
          >
            50%
          </div>
        </div>
        <Stamp
          text="PLĂTIT ×2"
          color={C.storno}
          at={failAt + 2}
          x={L.vertical ? L.phone.cx : L.phone.cx - 40}
          y={L.phone.cy + D * 0.05}
          fontSize={L.vertical ? 62 : 56}
          rotate={-13}
          fill="rgba(15,31,25,0.55)"
        />
      </AbsoluteFill>
      <Sfx src="coin.wav" at={0} volume={0.5} />
      <Sfx src="fail.wav" at={failAt} volume={0.7} />
      <Sfx src="stamp.wav" at={failAt + 2} volume={0.9} />
    </Paper>
  );
};

// -------------------------------------------------------------- 8. Cămătari
export const CamatariScene: React.FC<SceneProps> = ({ lang, copy, dur }) => {
  const L = useLayout();
  const frame = useCurrentFrame();
  const phoneIn = useEnter(0, 15, 150);
  const rows = [300, 345, 397]; // 300 × 1.15 per round, rounded
  const rowStep = Math.max(5, Math.round(dur * 0.16));
  const rowsAt = Math.round(dur * 0.2);
  const seizeAt = rowsAt + rowStep * rows.length + 2;
  const stampAt = Math.round(dur * 0.12);

  return (
    <Paper variant="night">
      <TextZone L={L} gap={L.vertical ? 14 : 22}>
        <div style={{ display: "flex", alignItems: "center", gap: 24, flexWrap: "wrap" }}>
          <PopWords text={copy.camatarTitle} at={0} size={L.vertical ? 116 : 130} color={C.violetLight} weight={900} />
          <div style={{ opacity: interpolate(frame, [4, 9], [0, 1], clamp) }}>
            <Eyebrow text={copy.camatarRate} color={C.mint} />
          </div>
        </div>
        <div style={{ display: "flex", flexDirection: "column", gap: 4 }}>
          {rows.map((v, i) => {
            const at = rowsAt + i * rowStep;
            const o = interpolate(frame, [at, at + 4], [0, 1], clamp);
            return (
              <div key={i} style={{ display: "flex", gap: 30, alignItems: "baseline", opacity: o, transform: `translateX(${(1 - o) * -30}px)` }}>
                <Mono size={L.vertical ? 40 : 44} color={C.paperLine}>
                  {`R${i + 1}`}
                </Mono>
                <Mono size={L.vertical ? 56 : 60} color={i === rows.length - 1 ? C.stornoLight : C.white} style={{ fontWeight: 700, minWidth: 140 }}>
                  {v}
                </Mono>
                {i > 0 ? (
                  <Mono size={L.vertical ? 34 : 36} color={C.stornoLight}>
                    +15%
                  </Mono>
                ) : null}
              </div>
            );
          })}
        </div>
        <div
          style={{
            opacity: interpolate(frame, [seizeAt, seizeAt + 5], [0, 1], clamp),
            fontFamily: FONT_UI,
            fontWeight: 700,
            fontSize: L.vertical ? 40 : 44,
            lineHeight: 1.15,
            color: C.stornoLight,
          }}
        >
          {copy.camatarSeize}
        </div>
      </TextZone>
      <Phone
        src={lang === "ro" ? "screens/phone-table-ro-dark.png" : "screens/phone-table-dark.png"}
        height={L.phone.height}
        cx={L.phone.cx}
        cy={L.phone.cy}
        translateY={(1 - phoneIn) * (L.vertical ? 900 : 0)}
        translateX={(1 - phoneIn) * (L.vertical ? 0 : 700)}
        rotate={-3}
      >
        <Stamp text="ÎNCASAT" color={C.violetLight} at={stampAt} x={L.phone.height * 0.24} y={L.phone.height * 0.62} fontSize={L.phone.height * 0.05} rotate={-10} fill="rgba(15,31,25,0.5)" />
      </Phone>
      <Sfx src="coin.wav" at={stampAt - 2} volume={0.6} />
      <Sfx src="stamp.wav" at={stampAt} volume={0.7} />
      {rows.map((_, i) => (
        <Sfx key={i} src="tick.wav" at={rowsAt + i * rowStep} volume={0.5} />
      ))}
    </Paper>
  );
};

// ------------------------------------------------------ 9. Păcănele + Ciordeală
const SYMBOLS = ["2×", "7", "0", "4×", "lei", "2×", "0", "7"];

const Reel: React.FC<{ stopAt: number; size: number; index: number; land: number }> = ({ stopAt, size, index, land }) => {
  const frame = useCurrentFrame();
  const { fps } = useVideoConfig();
  const cell = size;
  const total = SYMBOLS.length * cell;
  // fast linear spin, then a spring settle onto the landing symbol
  const settle = spring({ frame: frame - stopAt, fps, config: { damping: 13, stiffness: 160 } });
  const spinPos = Math.min(frame, stopAt) * cell * 0.9 + index * cell * 2.3;
  const target = Math.ceil(spinPos / total) * total + land * cell;
  const pos = frame < stopAt ? spinPos : spinPos + (target - spinPos) * settle;
  const offset = pos % total;
  const blur = frame < stopAt ? 3 : 0;
  return (
    <div style={{ position: "relative", width: cell, height: cell, overflow: "hidden", background: C.paper, borderRadius: 18 }}>
      <div style={{ position: "absolute", top: -offset, left: 0, filter: `blur(${blur}px)` }}>
        {[...SYMBOLS, ...SYMBOLS].map((s, i) => (
          <div
            key={i}
            style={{
              width: cell,
              height: cell,
              display: "flex",
              alignItems: "center",
              justifyContent: "center",
              fontFamily: FONT_UI,
              fontWeight: 900,
              fontSize: cell * 0.42,
              color: s === "2×" ? C.credit : s === "4×" ? C.violet : s === "0" ? C.storno : C.ink,
            }}
          >
            {s}
          </div>
        ))}
      </div>
    </div>
  );
};

export const PacaneleScene: React.FC<SceneProps> = ({ copy, dur }) => {
  const L = useLayout();
  const frame = useCurrentFrame();
  const stops = [0.3, 0.38, 0.46].map((p) => Math.round(dur * p));
  const winAt = stops[2] + 6;
  const ciordAt = Math.round(dur * 0.56);
  const slotsOut = interpolate(frame, [ciordAt - 4, ciordAt + 1], [1, 0], clamp);
  const ciordIn = interpolate(frame, [ciordAt + 1, ciordAt + 8], [0, 1], clamp);
  const cell = L.vertical ? 230 : 240;
  const win = frame >= winAt;
  const glow = win ? 0.5 + 0.5 * Math.sin((frame - winAt) / 2) : 0;
  const shake = useShake([ciordAt], 12, 5);

  return (
    <Paper variant="night">
      <AbsoluteFill style={{ transform: `translate(${shake.x}px, ${shake.y}px)` }}>
        <TextZone L={L} gap={L.vertical ? 18 : 26}>
          <div style={{ position: "relative" }}>
            <div style={{ opacity: slotsOut }}>
              <PopWords text={copy.slotsTitle} at={0} size={L.vertical ? 120 : 130} color={C.violetLight} weight={900} />
              <div style={{ display: "flex", gap: 14, flexWrap: "wrap", marginTop: 22 }}>
                {copy.slotsOdds.map((o, i) => (
                  <div
                    key={o}
                    style={{
                      opacity: interpolate(frame, [4 + i * 3, 9 + i * 3], [0, 1], clamp),
                      fontFamily: FONT_MONO,
                      fontWeight: 700,
                      fontSize: L.vertical ? 36 : 38,
                      color: [C.stornoLight, C.mint, C.violetLight][i],
                      border: `3px solid ${[C.stornoLight, C.mint, C.violetLight][i]}`,
                      borderRadius: 14,
                      padding: "8px 18px",
                    }}
                  >
                    {o}
                  </div>
                ))}
              </div>
            </div>
            <div
              style={{
                position: "absolute",
                left: 0,
                top: 0,
                width: "100%",
                opacity: ciordIn,
                transform: `translateX(${(1 - ciordIn) * -200}px) rotate(${(1 - ciordIn) * -4}deg)`,
              }}
            >
              <div style={{ fontFamily: FONT_UI, fontWeight: 900, fontSize: L.vertical ? 120 : 130, color: C.mint, lineHeight: 1.02 }}>
                {copy.ciordTitle}
              </div>
              <div style={{ fontFamily: FONT_UI, fontWeight: 700, fontSize: L.vertical ? 50 : 52, color: C.white, marginTop: 18, lineHeight: 1.15 }}>
                {copy.ciordLine}
              </div>
            </div>
          </div>
        </TextZone>
        {/* slot machine */}
        <div
          style={{
            position: "absolute",
            left: L.phone.cx - (cell * 3 + 2 * 18 + 2 * 36) / 2,
            top: L.phone.cy - (cell + 2 * 36) / 2 - (L.vertical ? 40 : 0),
            padding: 36,
            display: "flex",
            gap: 18,
            background: C.coverDeep,
            border: `8px solid ${win ? C.mint : C.violetLight}`,
            borderRadius: 40,
            boxShadow: `0 30px 70px rgba(0,0,0,0.5), 0 0 ${60 * glow}px rgba(127,211,168,${0.6 * glow})`,
          }}
        >
          {stops.map((s, i) => (
            <Reel key={i} stopAt={s} size={cell} index={i} land={0} />
          ))}
          <div
            style={{
              position: "absolute",
              left: 0,
              right: 0,
              bottom: -86,
              textAlign: "center",
              fontFamily: FONT_UI,
              fontWeight: 900,
              fontSize: 56,
              letterSpacing: "0.2em",
              color: C.mint,
              opacity: win ? 1 : 0,
            }}
          >
            2×
          </div>
        </div>
      </AbsoluteFill>
      <Sfx src="spin.wav" at={0} volume={0.6} playbackRate={1} />
      <Sfx src="coin.wav" at={winAt} volume={0.6} />
      <Sfx src="whoosh.wav" at={ciordAt - 3} volume={0.6} />
    </Paper>
  );
};
