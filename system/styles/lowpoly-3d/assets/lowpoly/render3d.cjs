// Low-Poly 3D · покадровый рендер: свой сервер → Chrome (GPU) → window.__scene3d.render(t) → ffmpeg, 60 к/с.
// Запуск из папки ролика:
//   node assets/lowpoly/render3d.cjs renders/video.mp4          весь ролик (длина берётся из window.END)
//   ONLY=1,4.5,9 node assets/lowpoly/render3d.cjs               только эти секунды -> renders/frames/<t>.png
// Переменные: PAGE (index.html), FPS (60), DUR (вместо window.END), CHROME (путь к chrome.exe).
const http = require('http'), fs = require('fs'), path = require('path'), { spawn } = require('child_process');
const ROOT = process.cwd();
const find = (name) => { for (const p of [ROOT, path.join(ROOT, '..'), path.join(ROOT, '../..'), path.join(ROOT, '../../..'), __dirname]) {
  try { return require(require.resolve(name, { paths: [p] })); } catch {} } return null; };
const puppeteer = find('puppeteer-core') || find('puppeteer');
if (!puppeteer) { console.error('Нужен puppeteer-core: npm i puppeteer-core'); process.exit(1); }
const CHROMES = [process.env.CHROME, 'C:/Program Files/Google/Chrome/Application/chrome.exe', 'C:/Program Files (x86)/Google/Chrome/Application/chrome.exe',
  '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome', '/usr/bin/google-chrome', '/usr/bin/chromium', '/usr/bin/chromium-browser'].filter(Boolean);
const CHROME = CHROMES.find(p => fs.existsSync(p));
if (!CHROME) { console.error('Не нашёл Chrome. Укажи путь: CHROME=... node assets/lowpoly/render3d.cjs'); process.exit(1); }
const FPS = +(process.env.FPS || 60), OUT = process.argv[2] || 'renders/video.mp4', ONLY = process.env.ONLY, PAGE = process.env.PAGE || 'index.html';
const MIME = { '.html': 'text/html', '.js': 'text/javascript', '.svg': 'image/svg+xml', '.png': 'image/png', '.jpg': 'image/jpeg', '.ttf': 'font/ttf', '.json': 'application/json', '.glb': 'model/gltf-binary' };
const srv = http.createServer((q, r) => { const f = path.join(ROOT, decodeURIComponent(q.url.split('?')[0]));
  fs.readFile(f, (e, d) => { if (e) { r.writeHead(404); r.end(); return; } r.writeHead(200, { 'Content-Type': MIME[path.extname(f)] || 'application/octet-stream' }); r.end(d); }); });
srv.listen(0, async () => {
  const gl = process.platform === 'win32' ? ['--use-angle=d3d11'] : ['--use-angle=default'];
  const b = await puppeteer.launch({ executablePath: CHROME, headless: 'new', args: [...gl, '--hide-scrollbars'] });
  const p = await b.newPage();
  p.on('pageerror', e => console.log('ОШИБКА в сцене:', e.message));
  await p.setViewport({ width: 1080, height: 1920, deviceScaleFactor: 1 });
  await p.goto(`http://127.0.0.1:${srv.address().port}/${PAGE}`);
  await p.waitForFunction('window.__scene3d && typeof window.__scene3d.render === "function"', { timeout: 120000 });
  const DUR = +(process.env.DUR || await p.evaluate(() => window.END));
  const shot = async (t) => { await p.evaluate(x => window.__scene3d.render(x), t); return p.screenshot({ type: 'png' }); };
  if (ONLY) { fs.mkdirSync(path.join(ROOT, 'renders/frames'), { recursive: true });
    for (const t of ONLY.split(',')) fs.writeFileSync(path.join(ROOT, 'renders/frames', `${t}.png`), await shot(+t));
    console.log('кадры: renders/frames/'); }
  else {
    fs.mkdirSync(path.dirname(path.join(ROOT, OUT)), { recursive: true });
    const ff = spawn('ffmpeg', ['-v', 'error', '-y', '-f', 'image2pipe', '-framerate', FPS, '-i', '-', '-c:v', 'libx264', '-preset', 'slow', '-pix_fmt', 'yuv420p', '-crf', '14', path.join(ROOT, OUT)], { stdio: ['pipe', 'inherit', 'inherit'] });
    const N = Math.round(FPS * DUR);
    for (let i = 0; i < N; i++) { ff.stdin.write(await shot(i / FPS)); if (i % 120 === 0) console.log(`кадр ${i} / ${N}`); }
    ff.stdin.end(); await new Promise(r => ff.on('close', r)); console.log('ok', OUT);
  }
  await b.close(); srv.close();
});
