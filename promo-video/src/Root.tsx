import React from "react";
import { Composition, type CalculateMetadataFunction } from "remotion";
import { loadCaptions } from "./captions";
import { Promo, type PromoProps } from "./Promo";
import { FPS } from "./theme";
import { computeTimeline } from "./timeline";

// Duration follows the voiceover (real timestamps when present, else estimate).
const calculateMetadata: CalculateMetadataFunction<PromoProps> = ({ props }) => {
  const t = computeTimeline(loadCaptions(props.lang), FPS);
  return { durationInFrames: t.total, props };
};

const VARIANTS = [
  { id: "Promo-EN-Vertical", lang: "en", width: 1080, height: 1920 },
  { id: "Promo-EN-Landscape", lang: "en", width: 1920, height: 1080 },
  { id: "Promo-RO-Vertical", lang: "ro", width: 1080, height: 1920 },
  { id: "Promo-RO-Landscape", lang: "ro", width: 1920, height: 1080 },
] as const;

export const RemotionRoot: React.FC = () => (
  <>
    {VARIANTS.map((v) => (
      <Composition
        key={v.id}
        id={v.id}
        component={Promo}
        defaultProps={{ lang: v.lang } satisfies PromoProps}
        calculateMetadata={calculateMetadata}
        durationInFrames={1200}
        fps={FPS}
        width={v.width}
        height={v.height}
      />
    ))}
  </>
);
