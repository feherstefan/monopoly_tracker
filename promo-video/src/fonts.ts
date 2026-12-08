import { continueRender, delayRender, staticFile } from "remotion";

// Archivo and JetBrains Mono are variable TTFs (OFL), shipped in public/fonts.
const faces: { family: string; file: string; weight: string; stretch?: string }[] = [
  { family: "Archivo", file: "fonts/Archivo.ttf", weight: "100 900", stretch: "62% 125%" },
  { family: "JetBrains Mono", file: "fonts/JetBrainsMono.ttf", weight: "100 800" },
];

let started = false;

export function ensureFonts(): void {
  if (started || typeof document === "undefined") return;
  started = true;
  const handle = delayRender("Loading Archivo + JetBrains Mono");
  Promise.all(
    faces.map(async (f) => {
      const face = new FontFace(f.family, `url(${staticFile(f.file)}) format("truetype")`, {
        weight: f.weight,
        stretch: f.stretch,
      });
      await face.load();
      (document.fonts as unknown as { add(f: FontFace): void }).add(face);
    }),
  )
    .then(() => continueRender(handle))
    .catch((err) => {
      console.error("Font loading failed", err);
      continueRender(handle);
    });
}
