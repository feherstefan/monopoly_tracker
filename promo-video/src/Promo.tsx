import React from "react";
import { AbsoluteFill, getStaticFiles, Html5Audio, interpolate, Sequence, staticFile, useVideoConfig } from "remotion";
import { loadCaptions } from "./captions";
import { Captions } from "./components/Captions";
import { ensureFonts } from "./fonts";
import { COPY, type BeatId, type Lang } from "./script";
import { CalmScene, HookScene, PassbookScene, VanillaScene } from "./scenes/CalmScenes";
import { AnafScene, CamatariScene, PacaneleScene, SpagaScene, SwitchScene } from "./scenes/ChaosScenes";
import { EndScene, PayoffScene } from "./scenes/FinalScenes";
import type { SceneProps } from "./scenes/common";
import { LEAD_IN } from "./theme";
import { computeTimeline, switchFlipFrame } from "./timeline";

export type PromoProps = { lang: Lang };

const SCENES: Record<BeatId, React.FC<SceneProps>> = {
  hook: HookScene,
  vanilla: VanillaScene,
  passbook: PassbookScene,
  calm: CalmScene,
  switch: SwitchScene,
  anaf: AnafScene,
  spaga: SpagaScene,
  camatari: CamatariScene,
  pacanele: PacaneleScene,
  payoff: PayoffScene,
  end: EndScene,
};

/** Scenes whose background is dark: captions flip to a light pill there. */
const DARK: Partial<Record<BeatId, true>> = { anaf: true, spaga: true, camatari: true, pacanele: true };

/** Voiceover file for a language, only if it actually exists in public/. */
export function voiceoverFile(lang: Lang): string | null {
  const data = loadCaptions(lang);
  const wanted = data.audioFile ?? `audio/voiceover-${lang}.mp3`;
  const exists = getStaticFiles().some((f) => f.name === wanted);
  return exists ? wanted : null;
}

export const Promo: React.FC<PromoProps> = ({ lang }) => {
  ensureFonts();
  const { fps, width, height } = useVideoConfig();
  const vertical = height > width;
  const captions = loadCaptions(lang);
  const timeline = computeTimeline(captions, fps);
  const copy = COPY[lang];
  const vo = voiceoverFile(lang);
  const flip = switchFlipFrame(timeline);
  const bedVol = vo ? 0.2 : 0.38;

  return (
    <AbsoluteFill style={{ backgroundColor: "#000" }}>
      {timeline.scenes.map((s) => {
        const Scene = SCENES[s.id];
        return (
          <Sequence key={s.id} from={s.from} durationInFrames={s.dur} name={s.id}>
            <Scene lang={lang} copy={copy} dur={s.dur} />
          </Sequence>
        );
      })}

      {/* captions, split per scene so the pill colour follows the background */}
      {timeline.scenes.map((s) => (
        <Sequence key={`cap-${s.id}`} from={s.from} durationInFrames={s.dur} name={`captions ${s.id}`} layout="none">
          <CaptionsAt offset={s.from} dark={Boolean(DARK[s.id]) || (s.id === "payoff" && !vertical)} lang={lang} />
        </Sequence>
      ))}

      {vo ? (
        <Sequence from={Math.round(LEAD_IN * fps)} name="voiceover" layout="none">
          <Html5Audio src={staticFile(vo)} volume={1} />
        </Sequence>
      ) : null}

      <Sequence from={0} durationInFrames={flip + 6} name="bed calm" layout="none">
        <Html5Audio
          src={staticFile("sfx/bed-calm.wav")}
          loop
          volume={(f) => interpolate(f, [0, 12, flip - 6, flip + 6], [0, bedVol, bedVol, 0], { extrapolateRight: "clamp" })}
        />
      </Sequence>
      <Sequence from={flip} durationInFrames={timeline.total - flip} name="bed chaos" layout="none">
        <Html5Audio
          src={staticFile("sfx/bed-chaos.wav")}
          loop
          volume={(f) => {
            const len = timeline.total - flip;
            return interpolate(f, [0, 3, len - 45, len], [0, bedVol * 1.05, bedVol * 1.05, 0], {
              extrapolateLeft: "clamp",
              extrapolateRight: "clamp",
            });
          }}
        />
      </Sequence>
    </AbsoluteFill>
  );
};

/** Captions need absolute time; Sequence resets the frame, so re-offset it. */
const CaptionsAt: React.FC<{ offset: number; dark: boolean; lang: Lang }> = ({ offset, dark, lang }) => (
  <Sequence from={-offset} layout="none">
    <Captions data={loadCaptions(lang)} dark={dark} />
  </Sequence>
);
