// Usage: node cdp_shot.mjs <wsUrl> <url> <w> <h> <scale> <dark 0|1> <out.png> [x,y | t:text | w:ms ...]
import { writeFileSync } from 'node:fs';

const [ws, url, w, h, scale, dark, out, ...taps] = process.argv.slice(2);
const sock = new WebSocket(ws);
let id = 0;
const pending = new Map();
sock.onmessage = (m) => {
  const msg = JSON.parse(m.data);
  if (msg.id && pending.has(msg.id)) { pending.get(msg.id)(msg); pending.delete(msg.id); }
};
const send = (method, params = {}, sessionId) =>
  new Promise((res) => { const i = ++id; pending.set(i, res); sock.send(JSON.stringify({ id: i, method, params, sessionId })); });
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

await new Promise((r) => (sock.onopen = r));
const { result: { targetId } } = await send('Target.createTarget', { url: 'about:blank' });
const { result: { sessionId } } = await send('Target.attachToTarget', { targetId, flatten: true });
await send('Emulation.setDeviceMetricsOverride',
  { width: +w, height: +h, deviceScaleFactor: +scale, mobile: false }, sessionId);
await send('Emulation.setEmulatedMedia',
  { features: [{ name: 'prefers-color-scheme', value: dark === '1' ? 'dark' : 'light' }] }, sessionId);
await send('Page.enable', {}, sessionId);
await send('Page.navigate', { url }, sessionId);
await sleep(7000);
for (const t of taps) {
  if (t.startsWith('t:')) { await send('Input.insertText', { text: t.slice(2) }, sessionId); await sleep(800); continue; }
  if (t.startsWith('w:')) { await sleep(+t.slice(2)); continue; }
  const [x, y] = t.split(',').map(Number);
  for (const type of ['mousePressed', 'mouseReleased']) {
    await send('Input.dispatchMouseEvent', { type, x, y, button: 'left', clickCount: 1 }, sessionId);
  }
  await sleep(1500);
}
// Park the pointer off-canvas so no hover state is captured.
await send('Input.dispatchMouseEvent', { type: 'mouseMoved', x: 2, y: 130 }, sessionId);
await sleep(600);
const shot = await send('Page.captureScreenshot', { format: 'png' }, sessionId);
writeFileSync(out, Buffer.from(shot.result.data, 'base64'));
await send('Target.closeTarget', { targetId });
sock.close();
