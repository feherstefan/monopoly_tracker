# Carnet promo video (Remotion)

A 30 fps promo for **Carnet: Board Game Banker** (RO: *Carnet: Bancherul de joc*), built entirely in code with [Remotion](https://remotion.dev) 4.0.549. The storyboard, script and SFX cues are in [`SCRIPT.md`](./SCRIPT.md).

| Composition | Size | Language |
|---|---|---|
| `Promo-EN-Vertical` | 1080×1920 | English |
| `Promo-EN-Landscape` | 1920×1080 | English |
| `Promo-RO-Vertical` | 1080×1920 | Română |
| `Promo-RO-Landscape` | 1920×1080 | Română |

Each one runs about 43 s. The length follows the voiceover.

## Quick start

```bash
cd promo-video
npm install
npm run typecheck          # tsc --noEmit
npm run studio             # opens Remotion Studio to preview and scrub
```

## Render

```bash
# all four videos to out/<id>.mp4, plus one poster still each to out/<id>.png
npm run render:all

# only the four poster stills
npm run stills

# a single composition with the Remotion CLI
npx remotion render src/index.ts Promo-EN-Vertical out/Promo-EN-Vertical.mp4
npx remotion still  src/index.ts Promo-RO-Landscape out/Promo-RO-Landscape.png --frame=650

# review stills at specific frames, written to out/review/
node scripts/render-all.mjs --stills-only --only=Promo-RO-Vertical --frames=80,640,980
```

`remotion.config.ts` sets `chromeMode` to `chrome-for-testing`. On this Mac the default `chrome-headless-shell` never fires `requestAnimationFrame`, so the root component never loads. Chrome for Testing (about 190 MB) downloads into `node_modules/.remotion` on the first render.

## Voiceover

The voice lines live in `src/script.ts` (`VO`, split into 11 beats). Scene cuts follow the beat timings in `src/captions/{en,ro}.json`.

### Option A: ElevenLabs API with real character timestamps

```bash
cp .env.example .env      # then set ELEVENLABS_API_KEY=...
npm run voiceover         # EN and RO; or: npm run voiceover -- ro
```

`scripts/generate-voiceover.ts` calls `POST /v1/text-to-speech/{voice}/with-timestamps` once per language. It writes:

- `public/audio/voiceover-{en,ro}.mp3`
- `src/captions/{en,ro}.json`, which holds the char timings turned into words, caption segments and beat timings (`source: "elevenlabs-timestamps"`)

Default voices are Killian (EN) and Sandy (RO), with model `eleven_multilingual_v2`. You can override them with `ELEVENLABS_VOICE_EN`, `ELEVENLABS_VOICE_RO` and `ELEVENLABS_MODEL` in `.env`. Each run spends ElevenLabs credits.

### Option B: you already have an MP3 without timestamps

Drop the file in as `public/audio/voiceover-{en,ro}.mp3`, then run:

```bash
npm run align             # needs ffmpeg + ffprobe on PATH
```

`scripts/align-from-audio.ts` estimates char timings from the text and warps them onto the pauses that ffmpeg `silencedetect` finds. It writes `src/captions/{lang}.json` with `source: "audio-aligned"`. The voiceovers in this repo were made this way: one `eleven_v4` take per language from the ElevenLabs app, then aligned.

### No voiceover at all

The JSON files are loaded through `require.context`, so the project still builds and renders if they are deleted. Captions and scene timings then fall back to an estimate from the text length (`source: "estimated"`). The voiceover track is only added when the MP3 exists in `public/`. Without it, the music beds play louder.

## Sound effects and music

```bash
npm run sfx               # regenerates public/sfx/*.wav (deterministic)
```

Every sound is synthesized in `scripts/generate-sfx.mjs` (stamp thud, door knock, coin, slot spin, whoosh, tick, switch, fail horn, and a calm and a chaos music bed). Nothing is downloaded.

## Layout of the project

```
src/
  index.ts, Root.tsx       composition registration + calculateMetadata (duration from captions)
  Promo.tsx                scene sequencing, captions, voiceover, music beds
  script.ts                VO lines (per beat) + on-screen copy (EN/RO)
  timeline.ts              beat timings -> scene frames
  captions/                build.ts (timing maths), index.ts (loader + fallback), {en,ro}.json
  components/              Paper (guilloché), Phone (drawn mockup), Stamp, Kinetic, Captions, layout
  scenes/                  Calm / Chaos / Final scenes
public/
  fonts/                   Archivo + JetBrains Mono variable TTFs (OFL, licences included)
  screens/                 real app screenshots (780×1688 @2x phone), EN + RO, original street names
  sfx/                     synthesized WAVs
  audio/                   voiceover MP3s
scripts/                   generate-sfx.mjs, generate-voiceover.ts, align-from-audio.ts, render-all.mjs
out/                       renders (*.mp4 are gitignored; poster PNGs can be committed)
```

## Brand rules

- Never write or say the name of the board game this app accompanies, or its owner. Use "board game night" / "your favourite property-trading board game".
- Visual world: CEC passbook. Bottle green `#0F4D3A`, mint paper `#E4EEE6`, ink `#1A2420`, teller violet `#5B3A8C`, storno red `#B3261E`, credit green `#0F6B4C`.
- No real money is involved anywhere, and the end card says so.
