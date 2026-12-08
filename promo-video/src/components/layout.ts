import { useVideoConfig } from "remotion";

export type Layout = {
  w: number;
  h: number;
  vertical: boolean;
  /** Box for the headline / kinetic text. */
  text: { x: number; y: number; w: number; h: number };
  /** Box the phone mockup is centred in. */
  phone: { cx: number; cy: number; height: number };
  /** Caption band. */
  captions: { x: number; y: number; w: number };
  /** Headline font size. */
  h1: number;
  /** Secondary text size. */
  body: number;
};

export function useLayout(): Layout {
  const { width: w, height: h } = useVideoConfig();
  const vertical = h > w;
  if (vertical) {
    return {
      w,
      h,
      vertical,
      text: { x: 90, y: 150, w: w - 180, h: 470 },
      phone: { cx: w / 2, cy: 1105, height: 860 },
      captions: { x: 70, y: 1590, w: w - 140 },
      h1: 104,
      body: 46,
    };
  }
  return {
    w,
    h,
    vertical,
    text: { x: 130, y: 150, w: 880, h: 640 },
    phone: { cx: 1440, cy: h / 2, height: 920 },
    captions: { x: 130, y: 850, w: 900 },
    h1: 104,
    body: 42,
  };
}
