// Retina screenshots of a scroll-driven page with headless Chrome (DevTools protocol, no npm packages).
// Usage: node screenshots.mjs <url> <out-dir> [width=1440] [height=900]
// Shots: hero (with a cursor sweep so the reveal effect shows), #prologue, and every .ch section at --p ≈ .86.
// Needs Google Chrome installed (macOS path below; set CHROME=/path/to/chrome elsewhere) and Node 22+.
import { spawn } from 'node:child_process';
import { writeFileSync, mkdtempSync, mkdirSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';

const [url, out, W = '1440', H = '900'] = process.argv.slice(2);
if (!url || !out) { console.error('usage: node screenshots.mjs <url> <out-dir> [w] [h]'); process.exit(1); }
mkdirSync(out, { recursive: true });
const CHROME = process.env.CHROME || '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome';
const PORT = 9300 + Math.floor(Math.random() * 500);
const chrome = spawn(CHROME, ['--headless=new', `--remote-debugging-port=${PORT}`, `--user-data-dir=${mkdtempSync(join(tmpdir(), 'shot-'))}`,
  '--hide-scrollbars', `--window-size=${W},${H}`, '--no-first-run', '--no-default-browser-check', 'about:blank'], { stdio: 'ignore' });
const sleep = ms => new Promise(r => setTimeout(r, ms));

let target;
for (let i = 0; i < 60 && !target; i++) {
  await sleep(200);
  try { target = (await (await fetch(`http://127.0.0.1:${PORT}/json/list`)).json()).find(t => t.type === 'page'); } catch {}
}
if (!target) { chrome.kill(); throw new Error('Chrome did not start'); }
const ws = new WebSocket(target.webSocketDebuggerUrl);
await new Promise(r => ws.addEventListener('open', r, { once: true }));
let id = 0; const pend = new Map();
ws.addEventListener('message', e => { const m = JSON.parse(e.data); if (pend.has(m.id)) { pend.get(m.id)(m); pend.delete(m.id); } });
const send = (method, params = {}) => new Promise(r => { const i = ++id; pend.set(i, r); ws.send(JSON.stringify({ id: i, method, params })); });
const js = async e => (await send('Runtime.evaluate', { expression: e, awaitPromise: true, returnByValue: true })).result?.result?.value;
const shot = async name => { const r = await send('Page.captureScreenshot', { format: 'png' }); writeFileSync(join(out, name), Buffer.from(r.result.data, 'base64')); console.log('saved', name); };

await send('Emulation.setDeviceMetricsOverride', { width: +W, height: +H, deviceScaleFactor: 2, mobile: false });
await send('Page.navigate', { url: url + (url.includes('?') ? '&' : '?') + 'shot=' + Date.now() });   // cache-buster
await sleep(4500);
await js(`document.fonts.ready.then(()=>{document.documentElement.style.scrollBehavior='auto';return 1})`);

// hero: sweep the cursor across the face area (centre-ish of the viewport) so the reveal blob shows
const mv = (x, y) => send('Input.dispatchMouseEvent', { type: 'mouseMoved', x, y });
for (let k = 0; k <= 40; k++) { const t = k / 40; await mv(+W * (.39 + t * .16), +H * (.37 - Math.sin(t * Math.PI) * .045 - t * .055)); await sleep(16); }
await sleep(260);
await shot('01-hero.png');
await mv(+W - 10, 20); await js(`document.getElementById('hero')?.dispatchEvent(new PointerEvent('pointerleave')); 1`);

const go = async (expr) => { await js(`(()=>{${expr}; dispatchEvent(new Event('scroll')); dispatchEvent(new Event('resize')); return 1})()`); await sleep(1800); };
if (await js(`!!document.getElementById('prologue')`)) { await go(`const s=document.getElementById('prologue'); scrollTo(0, s.getBoundingClientRect().top + scrollY)`); await shot('02-about.png'); }
const ids = await js(`[...document.querySelectorAll('.ch, .ath, .case')].map(s=>s.id).filter(Boolean)`);
let n = 3;
for (const sid of ids) {
  await go(`const s=document.getElementById('${sid}'); scrollTo(0, s.getBoundingClientRect().top + scrollY + .86*(s.offsetHeight-innerHeight))`);
  await shot(`${String(n++).padStart(2, '0')}-${sid}.png`);
}
ws.close(); chrome.kill();
