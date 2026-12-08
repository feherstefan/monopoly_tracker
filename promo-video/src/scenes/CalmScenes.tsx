import React from "react";
import { AbsoluteFill, interpolate, useCurrentFrame } from "remotion";
import { useLayout } from "../components/layout";
import { Paper } from "../components/Paper";
import { Phone } from "../components/Phone";
import { PopWords, Sfx, useEnter } from "../components/Kinetic";
import { Stamp } from "../components/Stamp";
import { C, FONT_MONO, FONT_UI } from "../theme";
import { Eyebrow, Mono, TextZone, type SceneProps } from "./common";

const clamp = { extrapolateLeft: "clamp", extrapolateRight: "clamp" } as const;

/** Real app screenshots in the composition language. */
const tableScreen = (lang: SceneProps["lang"]) => (lang === "ro" ? "screens/phone-table-ro.png" : "screens/phone-table.png");

// ------------------------------------------------------------------ 1. Hook
export const HookScene: React.FC<SceneProps> = ({ lang, copy, dur }) => {
  const L = useLayout();
  const frame = useCurrentFrame();
  const bAt = Math.max(14, Math.round(dur * 0.42));
  const phoneIn = useEnter(bAt - 8, 15, 120);
  const stampAt = bAt + 14;
  const size = L.vertical ? 96 : 104;
  const brand = interpolate(frame, [0, 10], [0, 1], clamp);

  return (
    <Paper variant="cover">
      <TextZone L={L} gap={L.vertical ? 18 : 28}>
        <div
          style={{
            fontFamily: FONT_UI,
            fontWeight: 800,
            fontSize: 30,
            letterSpacing: "0.32em",
            color: C.mint,
            opacity: brand,
            fontStretch: "120%",
          }}
        >
          CARNET
        </div>
        <PopWords text={copy.hookA} at={3} size={size} color={C.white} />
        <PopWords text={copy.hookB} at={bAt} size={size} color={C.mint} highlight={[]} />
      </TextZone>
      <Phone
        src={tableScreen(lang)}
        height={L.phone.height}
        cx={L.phone.cx}
        cy={L.phone.cy}
        translateY={(1 - phoneIn) * 900}
        rotate={(1 - phoneIn) * 8 + interpolate(frame, [bAt, dur], [0, -2], clamp)}
      >
        <Stamp text="ÎNCASAT" color={C.violet} at={stampAt} x={L.phone.height * 0.23} y={L.phone.height * 0.27} fontSize={L.phone.height * 0.05} rotate={-12} />
      </Phone>
      <Sfx src="whoosh.wav" at={bAt - 8} volume={0.5} />
      <Sfx src="stamp.wav" at={stampAt} volume={0.9} />
    </Paper>
  );
};

// --------------------------------------------------------------- 2. Vanilla
export const VanillaScene: React.FC<SceneProps> = ({ lang, copy, dur }) => {
  const L = useLayout();
  const frame = useCurrentFrame();
  const n = copy.features.length;
  const first = 6;
  const step = Math.max(5, Math.floor((dur * 0.78 - first) / n));
  const float = Math.sin(frame / 22) * 6;
  const labelSize = L.vertical ? 42 : 46;
  const detailSize = L.vertical ? 30 : 32;

  return (
    <Paper variant="mint">
      <TextZone L={L} gap={L.vertical ? 4 : 8}>
        <div style={{ marginBottom: L.vertical ? 12 : 18, display: "flex" }}>
          <Eyebrow text={copy.vanillaTag} color={C.cover} />
        </div>
        {copy.features.map((f, i) => {
          const at = first + i * step;
          const o = interpolate(frame, [at, at + 5], [0, 1], clamp);
          const x = interpolate(frame, [at, at + 7], [-40, 0], clamp);
          const lineW = interpolate(frame, [at, at + 10], [0, 100], clamp);
          return (
            <div key={f.label} style={{ opacity: o, transform: `translateX(${x}px)` }}>
              <div
                style={{
                  display: "flex",
                  alignItems: "baseline",
                  justifyContent: "space-between",
                  gap: 20,
                  padding: L.vertical ? "8px 0" : "10px 0",
                }}
              >
                <div style={{ fontFamily: FONT_UI, fontWeight: 750, fontSize: labelSize, color: C.ink, whiteSpace: "nowrap" }}>
                  {f.label}
                </div>
                <div style={{ fontFamily: FONT_MONO, fontSize: detailSize, color: C.credit, textAlign: "right" }}>
                  {f.detail}
                </div>
              </div>
              <div style={{ height: 2, width: `${lineW}%`, background: C.paperLine }} />
            </div>
          );
        })}
      </TextZone>
      <Phone
        src={tableScreen(lang)}
        height={L.phone.height}
        cx={L.phone.cx}
        cy={L.phone.cy}
        translateY={float}
        rotate={-2}
      />
      {copy.features.map((_, i) => (
        <Sfx key={i} src="tick.wav" at={first + i * step} volume={0.45} />
      ))}
      <Sfx src="coin.wav" at={first + (n - 1) * step + 6} volume={0.35} />
    </Paper>
  );
};

// -------------------------------------------------------------- 3. Passbook
export const PassbookScene: React.FC<SceneProps> = ({ lang, copy, dur }) => {
  const L = useLayout();
  const frame = useCurrentFrame();
  const swap = interpolate(frame, [0, 10], [0, 1], clamp);
  const strikeAt = Math.round(dur * 0.42);
  const strike = interpolate(frame, [strikeAt, strikeAt + 8], [0, 1], clamp);
  const stampAt = strikeAt + 8;
  const cardIn = useEnter(2);
  const lines =
    lang === "en"
      ? [
          { r: "R7", t: "Ana passed GO", v: "+200", c: C.credit },
          { r: "R7", t: "Cristi paid a tax", v: "-200", c: C.ink },
          { r: "R6", t: "Dana → Bogdan · rent", v: "50", c: C.ink },
        ]
      : [
          { r: "R7", t: "Ana · START", v: "+200", c: C.credit },
          { r: "R7", t: "Cristi · impozit", v: "-200", c: C.ink },
          { r: "R6", t: "Dana → Bogdan · chirie", v: "50", c: C.ink },
        ];
  const mono = L.vertical ? 34 : 36;

  return (
    <Paper variant="mint">
      <TextZone L={L} gap={L.vertical ? 26 : 36}>
        <div
          style={{
            position: "relative",
            background: "rgba(244,248,245,0.75)",
            border: `3px solid ${C.cover}`,
            borderRadius: 22,
            padding: L.vertical ? "22px 30px" : "28px 36px",
            transform: `translateY(${(1 - cardIn) * 60}px)`,
            opacity: cardIn,
          }}
        >
          <div style={{ fontFamily: FONT_UI, fontWeight: 800, fontSize: 26, letterSpacing: "0.22em", color: C.cover, marginBottom: 10 }}>
            {copy.passbookTitle}
          </div>
          {lines.map((ln, i) => (
            <div
              key={i}
              style={{
                position: "relative",
                display: "flex",
                gap: 26,
                padding: "12px 0",
                borderTop: i === 0 ? `3px solid ${C.cover}` : `2px solid ${C.paperLine}`,
              }}
            >
              <Mono size={mono} color={C.inkSoft}>{ln.r}</Mono>
              <Mono size={mono} color={i === 0 && strike > 0 ? C.storno : C.ink} style={{ flex: 1 }}>
                {ln.t}
              </Mono>
              <Mono size={mono} color={i === 0 && strike > 0 ? C.storno : ln.c}>{ln.v}</Mono>
              {i === 0 ? (
                <div
                  style={{
                    position: "absolute",
                    left: mono * 2.2,
                    top: "52%",
                    height: 4,
                    width: `calc(${strike * 100}% - ${mono * 2.2 * strike}px)`,
                    background: C.storno,
                  }}
                />
              ) : null}
            </div>
          ))}
          <Stamp text="STORNO" color={C.storno} at={stampAt} x={L.vertical ? 620 : 640} y={70} fontSize={L.vertical ? 50 : 56} rotate={-9} />
        </div>
        <PopWords text={copy.undoExact} at={stampAt + 4} size={L.vertical ? 92 : 100} color={C.ink} />
      </TextZone>
      <Phone
        src={tableScreen(lang)}
        overlaySrc={lang === "ro" ? "screens/phone-passbook-ro.png" : "screens/phone-passbook.png"}
        overlayOpacity={swap}
        height={L.phone.height}
        cx={L.phone.cx}
        cy={L.phone.cy}
        rotate={interpolate(frame, [0, dur], [-2, 1], clamp)}
        translateY={Math.sin(frame / 22) * 6}
      />
      <Sfx src="whoosh.wav" at={0} volume={0.3} />
      <Sfx src="stamp.wav" at={stampAt} volume={0.9} />
    </Paper>
  );
};

// ------------------------------------------------------------------ 4. Calm
export const CalmScene: React.FC<SceneProps> = ({ copy, dur }) => {
  const L = useLayout();
  const frame = useCurrentFrame();
  const zoom = interpolate(frame, [0, dur], [1, 1.05], clamp);
  const aAt = Math.round(dur * 0.3);
  const bAt = Math.round(dur * 0.55);
  const stampAt = Math.round(dur * 0.62);
  const big = L.vertical ? 176 : 240;

  return (
    <Paper variant="mint">
      <AbsoluteFill
        style={{
          justifyContent: "center",
          alignItems: "center",
          transform: `scale(${zoom})`,
          paddingBottom: L.vertical ? 260 : 120,
        }}
      >
        <div style={{ position: "relative", textAlign: "center" }}>
          <PopWords
            text={copy.vanillaWord}
            at={0}
            size={big}
            color={C.cover}
            weight={900}
            stretch={118}
            letterSpacing="0.02em"
            align="center"
          />
          <div style={{ display: "flex", gap: 36, justifyContent: "center", marginTop: 24 }}>
            <PopWords text={copy.calmCorrect[0]} at={aAt} size={L.vertical ? 84 : 96} color={C.ink} weight={600} />
            <PopWords text={copy.calmCorrect[1]} at={bAt} size={L.vertical ? 84 : 96} color={C.credit} weight={600} />
          </div>
          <Stamp
            text="PLĂTIT"
            color={C.violet}
            at={stampAt}
            x={L.vertical ? 700 : 900}
            y={L.vertical ? -40 : -50}
            fontSize={L.vertical ? 64 : 76}
            rotate={-11}
          />
        </div>
      </AbsoluteFill>
      <Sfx src="stamp.wav" at={stampAt} volume={0.85} />
    </Paper>
  );
};
