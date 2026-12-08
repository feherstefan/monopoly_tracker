import { Config } from "@remotion/cli/config";

Config.setVideoImageFormat("jpeg");
Config.setJpegQuality(92);
Config.setOverwriteOutput(true);
Config.setCodec("h264");
Config.setCrf(18);
// The bundled chrome-headless-shell never fires requestAnimationFrame on this
// macOS setup (root never loads). Chrome for Testing works reliably.
Config.setChromeMode("chrome-for-testing");
