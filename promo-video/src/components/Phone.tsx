import React from "react";
import { Img, staticFile } from "remotion";

const SCREEN_ASPECT = 780 / 1688; // the app screenshots are 390x844 @2x

/**
 * A phone drawn in code (no third-party frame): dark rounded body, thin bezel,
 * dynamic-island pill, side buttons. The real app screenshot fills the screen.
 */
export const Phone: React.FC<{
  src: string;
  height: number;
  cx: number;
  cy: number;
  rotate?: number;
  scale?: number;
  opacity?: number;
  translateY?: number;
  translateX?: number;
  /** Extra overlay rendered on top of the screen (stamps etc). */
  children?: React.ReactNode;
  /** Optional second screenshot cross-faded on top (0..1). */
  overlaySrc?: string;
  overlayOpacity?: number;
}> = ({
  src,
  height,
  cx,
  cy,
  rotate = 0,
  scale = 1,
  opacity = 1,
  translateY = 0,
  translateX = 0,
  children,
  overlaySrc,
  overlayOpacity = 0,
}) => {
  const bezel = height * 0.018;
  const screenH = height - bezel * 2;
  const screenW = screenH * SCREEN_ASPECT;
  const width = screenW + bezel * 2;
  const radius = width * 0.15;
  const screenRadius = radius - bezel * 0.9;

  return (
    <div
      style={{
        position: "absolute",
        left: cx - width / 2,
        top: cy - height / 2,
        width,
        height,
        opacity,
        transform: `translate(${translateX}px, ${translateY}px) rotate(${rotate}deg) scale(${scale})`,
        transformOrigin: "50% 50%",
      }}
    >
      {/* side buttons */}
      <div style={btn(-5, height * 0.2, height * 0.07)} />
      <div style={btn(-5, height * 0.3, height * 0.1)} />
      <div style={{ ...btn(width - 1, height * 0.26, height * 0.13) }} />
      {/* body */}
      <div
        style={{
          position: "absolute",
          inset: 0,
          borderRadius: radius,
          background: "linear-gradient(145deg, #2a302d 0%, #0c0f0e 45%, #1c211f 100%)",
          boxShadow:
            "0 40px 80px rgba(0,0,0,0.35), 0 12px 24px rgba(0,0,0,0.25), inset 0 0 0 2px rgba(255,255,255,0.08)",
        }}
      />
      {/* screen */}
      <div
        style={{
          position: "absolute",
          left: bezel,
          top: bezel,
          width: screenW,
          height: screenH,
          borderRadius: screenRadius,
          overflow: "hidden",
          background: "#000",
        }}
      >
        <Img src={staticFile(src)} style={{ width: "100%", height: "100%", objectFit: "cover" }} />
        {overlaySrc ? (
          <Img
            src={staticFile(overlaySrc)}
            style={{
              position: "absolute",
              inset: 0,
              width: "100%",
              height: "100%",
              objectFit: "cover",
              opacity: overlayOpacity,
            }}
          />
        ) : null}
        {/* status bar strip so the screenshot reads as a live phone */}
        <div
          style={{
            position: "absolute",
            top: screenH * 0.012,
            left: "50%",
            width: screenW * 0.3,
            height: screenH * 0.032,
            transform: "translateX(-50%)",
            borderRadius: 999,
            background: "#050606",
          }}
        />
        {/* glass sheen */}
        <div
          style={{
            position: "absolute",
            inset: 0,
            background: "linear-gradient(120deg, rgba(255,255,255,0.10) 0%, rgba(255,255,255,0) 35%)",
            pointerEvents: "none",
          }}
        />
        <div style={{ position: "absolute", inset: 0 }}>{children}</div>
      </div>
    </div>
  );
};

const btn = (left: number, top: number, h: number): React.CSSProperties => ({
  position: "absolute",
  left,
  top,
  width: 6,
  height: h,
  borderRadius: 3,
  background: "#1b201e",
});

export const phoneWidthFor = (height: number) => {
  const bezel = height * 0.018;
  return (height - bezel * 2) * SCREEN_ASPECT + bezel * 2;
};
