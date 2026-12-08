// Bundle once, then render all four compositions to out/*.mp4 plus a poster
// still per composition (out/<id>.png). Also supports ad-hoc review stills.
//
//   node scripts/render-all.mjs                 # 4 videos + 4 stills
//   node scripts/render-all.mjs --stills-only   # just the 4 stills
//   node scripts/render-all.mjs --frames=60,300 --only=Promo-EN-Vertical --stills-only
//        (extra stills: out/review/<id>-f<frame>.png)

import { bundle } from "@remotion/bundler";
import { renderMedia, renderStill, selectComposition } from "@remotion/renderer";
import { mkdirSync, statSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const ROOT = join(dirname(fileURLToPath(import.meta.url)), "..");
const OUT = join(ROOT, "out");
const args = process.argv.slice(2);
const stillsOnly = args.includes("--stills-only");
const only = args.find((a) => a.startsWith("--only="))?.slice(7).split(",");
const frames = args
  .find((a) => a.startsWith("--frames="))
  ?.slice(9)
  .split(",")
  .map(Number);

const IDS = ["Promo-EN-Vertical", "Promo-EN-Landscape", "Promo-RO-Vertical", "Promo-RO-Landscape"].filter(
  (id) => !only || only.includes(id),
);
// Poster frame: just after the ANAF stamp lands on the "ANAF is at the door" screen;
// picked as a fraction of the duration so it follows the voiceover timing.
const POSTER_AT = 0.556;
const chromeMode = "chrome-for-testing";

mkdirSync(OUT, { recursive: true });
const serveUrl = await bundle({ entryPoint: join(ROOT, "src", "index.ts") });

for (const id of IDS) {
  const composition = await selectComposition({ serveUrl, id, chromeMode });
  if (frames?.length) {
    mkdirSync(join(OUT, "review"), { recursive: true });
    for (const f of frames) {
      const output = join(OUT, "review", `${id}-f${f}.png`);
      await renderStill({ serveUrl, composition, frame: Math.min(f, composition.durationInFrames - 1), output, chromeMode });
      console.log(`still ${output}`);
    }
  } else {
    const frame = Math.round(composition.durationInFrames * POSTER_AT);
    const output = join(OUT, `${id}.png`);
    await renderStill({ serveUrl, composition, frame, output, chromeMode });
    console.log(`still ${output} (frame ${frame})`);
  }
  if (!stillsOnly) {
    const output = join(OUT, `${id}.mp4`);
    let last = -1;
    await renderMedia({
      serveUrl,
      composition,
      codec: "h264",
      crf: 18,
      outputLocation: output,
      chromeMode,
      imageFormat: "jpeg",
      jpegQuality: 92,
      onProgress: ({ progress }) => {
        const p = Math.floor(progress * 10);
        if (p !== last) {
          last = p;
          process.stdout.write(`${id} ${p * 10}%\n`);
        }
      },
    });
    const mb = (statSync(output).size / 1024 / 1024).toFixed(1);
    console.log(`video ${output}  ${(composition.durationInFrames / composition.fps).toFixed(2)}s  ${mb} MB`);
  }
}
