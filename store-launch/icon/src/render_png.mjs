// Usage: node render_png.mjs <wsUrl> <url> <w> <h> <transparent 0|1> <out.png>
// Renders a page (SVG or HTML) at exact pixel size, optionally on a transparent background.
import { writeFileSync } from 'node:fs';
const [ws, url, w, h, transparent, out] = process.argv.slice(2);
const sock = new WebSocket(ws);
let id = 0; const pending = new Map();
sock.onmessage = (m) => { const msg = JSON.parse(m.data); if (msg.id && pending.has(msg.id)) { pending.get(msg.id)(msg); pending.delete(msg.id); } };
const send = (method, params = {}, sessionId) => new Promise((res) => { const i = ++id; pending.set(i, res); sock.send(JSON.stringify({ id: i, method, params, sessionId })); });
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
await new Promise((r) => (sock.onopen = r));
const { result: { targetId } } = await send('Target.createTarget', { url: 'about:blank' });
const { result: { sessionId } } = await send('Target.attachToTarget', { targetId, flatten: true });
await send('Emulation.setDeviceMetricsOverride', { width: +w, height: +h, deviceScaleFactor: 1, mobile: false }, sessionId);
if (transparent === '1') await send('Emulation.setDefaultBackgroundColorOverride', { color: { r: 0, g: 0, b: 0, a: 0 } }, sessionId);
await send('Page.enable', {}, sessionId);
await send('Page.navigate', { url }, sessionId);
await sleep(2500);
const shot = await send('Page.captureScreenshot', { format: 'png', clip: { x: 0, y: 0, width: +w, height: +h, scale: 1 } }, sessionId);
writeFileSync(out, Buffer.from(shot.result.data, 'base64'));
await send('Target.closeTarget', { targetId }); sock.close();
