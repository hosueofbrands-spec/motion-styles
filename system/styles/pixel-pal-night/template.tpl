<!doctype html>
<html lang="ru">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=1080, height=1920">
<title>33 Оркестрация</title>
<script src="assets/gsap.min.js"></script>
<style>
  @font-face { font-family: 'Onest'; src: url('assets/fonts/Onest.ttf') format('truetype'); font-weight: 100 900; }
  @font-face { font-family: 'Playfair'; src: url('assets/fonts-dl/PlayfairItalic.ttf') format('truetype'); font-weight: 400 900; font-style: italic; }
  html, body { margin: 0; background: #0f0a07; overflow: hidden; }
  #root { position: relative; width: 1080px; height: 1920px; overflow: hidden; background: #0f0a07; font-family: 'Onest', sans-serif; }
  #c3d { position: absolute; inset: 0; width: 100%; height: 100%; display: block; }
  #scrim { position: absolute; left: 0; right: 0; bottom: 0; height: 720px; pointer-events: none;
           background: linear-gradient(rgba(15,10,7,0), rgba(15,10,7,.78) 40%, rgba(15,10,7,.92)); }
  #scrimTop { position: absolute; left: 0; right: 0; top: 0; height: 560px; pointer-events: none;
           background: linear-gradient(rgba(15,10,7,.75), rgba(15,10,7,.45) 60%, rgba(15,10,7,0)); }

  /* шапка */
  #head { position: absolute; left: 0; right: 0; top: 205px; text-align: center; color: #fff; }
  .step { display: inline-block; font: 800 26px/1 'Onest'; letter-spacing: .06em; padding: 9px 18px 8px; border-radius: 30px; color: #fff; }
  .small { margin-top: 16px; font: 800 40px/1.1 'Onest'; letter-spacing: .01em; text-transform: uppercase; color: rgba(255,255,255,.9); }
  .title { margin-top: 8px; font: 800 76px/1.04 'Onest'; letter-spacing: -.01em; text-transform: uppercase; text-shadow: 0 4px 30px rgba(0,0,0,.6); }
  .dash { width: 70px; height: 4px; border-radius: 3px; margin: 24px auto 0; }

  /* субтитр */
  #sub { position: absolute; left: 60px; right: 60px; top: 1335px; text-align: center; font: 600 52px/1.2 'Onest'; color: #fff;
         text-shadow: 0 3px 18px rgba(0,0,0,.7); }
  #sub .w { display: inline-block; margin: 0 7px; }
  .key { position: relative; display: inline-block; font: italic 600 60px/1 'Playfair'; padding: 2px 12px 8px; }
  .key::before { content: ''; position: absolute; inset: 0; border: 2px solid var(--c); background: color-mix(in srgb, var(--c) 18%, transparent); }
  .key i { position: absolute; width: 9px; height: 9px; background: #fff; border: 2px solid var(--c); border-radius: 50%; }

  /* подписи и прицел над 3D */
  .tag { position: absolute; transform: translate(-50%, -100%); white-space: nowrap; font: 800 22px/1 'Onest'; letter-spacing: .06em; color: #fff;
         padding: 7px 12px 6px; border-radius: 16px; background: rgba(20,14,10,.85); border: 2px solid var(--c); box-shadow: 0 0 16px color-mix(in srgb, var(--c) 60%, transparent); }
  #aim { position: absolute; width: 250px; height: 210px; --c: #8B6CF6; opacity: 0; transform-origin: 50% 50%; }
  #aim b { position: absolute; width: 34px; height: 34px; border: 5px solid var(--c); filter: drop-shadow(0 0 8px var(--c)) drop-shadow(0 0 18px var(--c)); }
  #aim b:nth-child(1) { left: 0; top: 0; border-right: 0; border-bottom: 0; } #aim b:nth-child(2) { right: 0; top: 0; border-left: 0; border-bottom: 0; }
  #aim b:nth-child(3) { left: 0; bottom: 0; border-right: 0; border-top: 0; } #aim b:nth-child(4) { right: 0; bottom: 0; border-left: 0; border-top: 0; }

  /* шкала глав */
  #bar { position: absolute; left: 85px; width: 910px; top: 1468px; height: 170px; color: #fff; }
  #bar .track { position: absolute; left: 0; right: 0; top: 112px; height: 7px; border-radius: 4px; background: rgba(255,255,255,.16); }
  #bar .fill { position: absolute; left: 0; top: 112px; height: 7px; border-radius: 4px; background: #D97757; box-shadow: 0 0 14px rgba(217,119,87,.7); }
  #bar .knob { position: absolute; top: 101px; width: 22px; height: 22px; margin-left: -14px; border-radius: 50%; background: #D97757;
               border: 3px solid #fff; box-shadow: 0 0 18px rgba(217,119,87,.9); }
  #bar .ticks { position: absolute; left: 0; right: 0; top: 130px; height: 10px;
                background: repeating-linear-gradient(90deg, rgba(255,255,255,.28) 0 2px, transparent 2px 91px); }
  #bar .meta { position: absolute; left: 0; right: 0; top: 146px; display: flex; justify-content: space-between; align-items: baseline;
               font: 600 25px/1 'Onest'; color: rgba(255,255,255,.55); }
  #bar .meta b { font: 800 19px/1 'Onest'; letter-spacing: .32em; color: rgba(255,255,255,.6); }
  .frow { position: absolute; left: -6px; right: -6px; top: 38px; display: flex; justify-content: space-between; align-items: flex-end; }
  .flag { position: relative; }
  #leads { position: absolute; left: 0; top: 0; overflow: visible; }
  .flag .pole { position: absolute; left: 0; width: 2px; background: rgba(255,255,255,.55); }
  .flag .pill { position: relative; display: inline-block; transform: scale(var(--a)); transform-origin: 50% 100%; white-space: nowrap; font: 800 20px/1 'Onest'; letter-spacing: .04em;
                padding: 6px 11px 5px; border-radius: 20px; border: 2px solid var(--c); color: var(--c); background: rgba(15,10,7,.6); }
  .flag.done .pill { background: var(--c); color: #1a120c; }
  .flag.done .pill::after { content: ' ✓'; color: #157a43; }
  .flag.now .pill { background: var(--c); color: #fff; box-shadow: 0 0 22px var(--c); }
  .flag.white .pill { background: #fff; color: #111; border-color: #111; }
  .flag.white.now .pill { box-shadow: 0 0 22px rgba(255,255,255,.7); }
</style>
<script type="importmap">
{ "imports": { "three": "./assets/vendor/three/build/three.module.min.js", "three/addons/": "./assets/vendor/three/examples/jsm/" } }
</script>
</head>
<body>
<div id="root" data-composition-id="main" data-start="0" data-duration="43.4" data-width="1080" data-height="1920" data-fps="60">
  <canvas id="c3d" class="clip" data-start="0" data-duration="43.4" data-track-index="1"></canvas>
  <div id="scrimTop" class="clip" data-start="0" data-duration="43.4" data-track-index="2"></div>
  <div id="scrim" class="clip" data-start="0" data-duration="43.4" data-track-index="3"></div>
  <div id="tags" class="clip" data-start="0" data-duration="43.4" data-track-index="4" style="position:absolute;inset:0"><div id="aim"><b></b><b></b><b></b><b></b></div></div>
  <div id="head" class="clip" data-start="0" data-duration="43.4" data-track-index="5"></div>
  <div id="sub" class="clip" data-start="0" data-duration="43.4" data-track-index="6"></div>
  <div id="bar" class="clip" data-start="0" data-duration="43.4" data-track-index="7">
    <div class="track"></div><div class="fill" id="fill"></div><div class="ticks"></div><div class="knob" id="knob"></div>
    <div class="meta"><span id="time">0:00 / 0:42</span><span>Claude Code</span><b>ОРКЕСТРАЦИЯ</b></div>
    <div id="flags"></div>
  </div>
</div>

<script>
(function () {
  var root = document.getElementById('root');
  var duration = Math.max(0.001, parseFloat(root.dataset.duration) || 8);
  var clock = { t: 0 };
  var host = { duration: duration, clock: clock, render: null };
  window.__scene3d = host;
  window.__hf = window.__hf || {};
  window.__hf.buildReady = window.__hf.buildReady || {};
  window.__hf.buildReady.scene3d = new Promise(function (resolve) { host.ready = resolve; });
  var tl = gsap.timeline({ paused: true });
  tl.to(clock, { t: duration, duration: duration, ease: 'none', onUpdate: function () { if (host.render) host.render(clock.t); } });
  window.__timelines = window.__timelines || {};
  window.__timelines['main'] = tl;
})();
</script>

<script type="module">
import { THREE, createStage, contactShadow, cameraAt, connect, keys, seg, ease, rng, clamp01, lerp } from './assets/lib/stage3d.js';

const W = 1080, H = 1920, VO = 42.1;
await document.fonts.load("italic 600 50px Playfair"); await document.fonts.ready;

const C = { clawd: 0xD97757, opus: 0xF0A04B, sonnet: 0x8B6CF6, haiku: 0x2FD3B0, check: 0x3BD47A, neon: 0xFFB08A, red: 0xFF4D5E };
const CSS = { opus: '#F0A04B', sonnet: '#8B6CF6', haiku: '#2FD3B0', check: '#3BD47A', clawd: '#D97757', white: '#ffffff' };
const hdr = (hex, k) => new THREE.Color(hex).multiplyScalar(k);
const pop = (t, s, d = 0.45) => seg(t, s, d, ease.outBack);
const inn = (t, s, d = 0.4) => seg(t, s, d, ease.outCubic);
const out = (t, s, d = 0.35) => 1 - seg(t, s, d, ease.inCubic);
const win = (t, a, b, fi = 0.35, fo = 0.3) => Math.min(inn(t, a, fi), out(t, b, fo));

async function svgImg(file, color) {
  const txt = (await (await fetch(file)).text()).replace('<svg ', `<svg fill="${color}" `);
  const img = new Image(); img.src = 'data:image/svg+xml;charset=utf-8,' + encodeURIComponent(txt); await img.decode(); return img;
}
const claudeImg = await svgImg('assets/img/claude.svg', '#D97757');
const tgImg = await svgImg('assets/img/telegram.svg', '#2AABEE');

// =====================================================================
// HTML: шапка, субтитры, шкала глав
// =====================================================================
const HEADS = [
  [0.15, '1 / 5', CSS.white, '', 'Лимит Claude Code'],
  [4.1, '1 / 5', CSS.white, 'Самая умная модель', 'не всё сама'],
  [8.0, '1 / 5', CSS.white, 'Дорогие токены', 'на мелкие правки'],
  [13.06, '', '', 'Сейчас расскажу', 'Оркестрация'],
  [15.3, '', '', 'Главная модель', 'делегирует'],
  [20.72, '', '', 'а потом', 'проверяет'],
  [22.76, '', '', 'На примере', 'Claude Code'],
  [24.76, '2 / 5', CSS.opus, '', 'Opus пишет план'],
  [28.62, '3 / 5', CSS.sonnet, '', 'Код пишет Sonnet'],
  [30.68, '4 / 5', CSS.haiku, '', 'Поиск — Haiku'],
  [34.64, '5 / 5', CSS.check, '', 'Проверка'],
  [38.74, '', '', 'Материал', 'в тг в шапке'],
];
const headEl = document.getElementById('head');
function drawHead(t) {
  let i = -1; for (let k = 0; k < HEADS.length; k++) if (t >= HEADS[k][0]) i = k;
  if (i < 0) { headEl.style.opacity = 0; return; }
  const [t0, pill, pc, small, big] = HEADS[i];
  const nextT = HEADS[i + 1] ? HEADS[i + 1][0] : 99;
  const n = Math.round(big.length * clamp01((t - t0 - 0.08) / 0.38));
  const sh = inn(t, t0, 0.3), leave = out(t, nextT - 0.12, 0.12);
  const dashC = pc && pc !== CSS.white ? pc : CSS.clawd;
  headEl.innerHTML =
    (pill ? `<span class="step" style="background:${pc};color:${pc === CSS.white ? '#111' : '#fff'};transform:scale(${0.6 + 0.4 * pop(t, t0, 0.4)})">${pill}</span>` : '') +
    (small ? `<div class="small" style="opacity:${sh}">${small}</div>` : '') +
    `<div class="title">${big.slice(0, n)}<span style="opacity:0">${big.slice(n)}</span></div>` +
    `<div class="dash" style="background:${dashC};box-shadow:0 0 14px ${dashC};width:${70 * inn(t, t0 + 0.3, 0.4)}px"></div>`;
  headEl.style.opacity = leave;
  headEl.style.filter = `blur(${(1 - leave) * 8}px)`;
  headEl.style.transform = `translateY(${-(1 - leave) * 30}px)`;
}

const SUBS = [
  [0.0, 'Я перестал упираться'], [1.22, 'в {лимит} Claude Code,', 'clawd'], [2.32, 'когда понял одну вещь:'],
  [4.12, 'самая умная модель'], [5.48, 'не должна делать'], [6.5, 'всю работу {сама}.', 'clawd'],
  [8.0, 'Дорогие модели'], [8.84, 'не должны тратить {токены}', 'opus'], [10.32, 'на каждый поиск'], [11.46, 'или мелкие правки.'],
  [13.06, 'Сейчас расскажу'], [13.86, 'про {оркестрацию} —', 'clawd'],
  [15.32, 'это когда главная модель'], [16.84, '{делегирует} написание кода', 'clawd'], [18.42, 'и быстрый поиск'], [19.52, 'дешёвым моделям,'],
  [20.72, 'а потом {проверяет} их работу.', 'check'],
  [22.76, 'Разберём на примере'], [23.74, '{Claude Code}.', 'clawd'],
  [24.76, 'Opus пишет {план}', 'opus'], [25.94, 'и отправляет субагентов'], [27.4, 'выполнять задачи.'],
  [28.62, 'Код может писать {Sonnet},', 'sonnet'],
  [30.68, 'мелкий поиск'], [31.48, 'и сбор контекста'], [32.42, 'выполняет'], [33.0, 'супердешёвая {Haiku},', 'haiku'],
  [34.64, 'а потом главная модель'], [35.94, 'проверяет их результат'], [37.08, 'и {исправляет} его.', 'check'],
  [38.74, 'Материал по {оркестрации}', 'clawd'], [40.0, 'можешь забрать в {тг}', 'haiku'], [41.2, 'в шапке профиля.'],
];
const subEl = document.getElementById('sub');
const dots = '<i style="left:-6px;top:-6px"></i><i style="right:-6px;top:-6px"></i><i style="left:-6px;bottom:-6px"></i><i style="right:-6px;bottom:-6px"></i>';
function drawSub(t) {
  let i = -1; for (let k = 0; k < SUBS.length; k++) if (t >= SUBS[k][0]) i = k;
  if (i < 0 || t > 42.6) { subEl.innerHTML = ''; return; }
  const [t0, text, ck] = SUBS[i]; const t1 = SUBS[i + 1] ? SUBS[i + 1][0] : 42.2;
  const parts = text.match(/\{[^}]+\}[.,:—]*|[^\s{}]+/g);
  const span = Math.max(0.2, (t1 - t0) * 0.8);
  subEl.innerHTML = parts.map((p, j) => {
    const wt = t0 + span * j / parts.length; const on = inn(t, wt, 0.18);
    const op = 0.3 + 0.7 * on, y = (1 - on) * 14;
    if (p.startsWith('{')) {
      const word = p.slice(1, p.indexOf('}')), tail = p.slice(p.indexOf('}') + 1); const c = CSS[ck] || CSS.clawd;
      const box = inn(t, wt + 0.05, 0.25);
      return `<span class="w" style="opacity:${op};transform:translateY(${y}px)"><span class="key" style="--c:${c};clip-path:inset(-12px ${100 - 100 * box}% -12px -12px)">${word}${dots}</span>${tail}</span>`;
    }
    return `<span class="w" style="opacity:${op};transform:translateY(${y}px)">${p}</span>`;
  }).join('');
}

const CH = [
  { t: 0.0, label: 'ЛИМИТ', c: CSS.white, lift: 0, white: true, appear: 0.3 },
  { t: 24.76, label: 'OPUS', now: 'OPUS · ПЛАН', c: CSS.opus, lift: 0, appear: 13.5 },
  { t: 28.62, label: 'SONNET', now: 'SONNET · КОД', c: CSS.sonnet, lift: 48, appear: 13.75 },
  { t: 30.68, label: 'HAIKU', now: 'HAIKU · ПОИСК', c: CSS.haiku, lift: 96, appear: 14.0 },
  { t: 34.64, label: 'ПРОВЕРКА', now: 'ПРОВЕРКА', c: CSS.check, lift: 0, appear: 14.25 },
];
const END = 38.74;
const px = (t) => 910 * clamp01(t / VO);
const flagsEl = document.getElementById('flags');
const slot = (i) => 910 * (i + 0.5) / CH.length;
const barEl = document.getElementById('bar');
const fmt = (s) => `0:${String(Math.floor(s)).padStart(2, '0')}`;
function drawBar(t) {
  barEl.style.opacity = inn(t, 0.15, 0.5);
  const tt = Math.min(t, VO);
  document.getElementById('fill').style.width = px(tt) + 'px';
  document.getElementById('knob').style.left = px(tt) + 'px';
  document.getElementById('time').textContent = `${fmt(tt)} / 0:42`;
  const A = CH.map((ch) => pop(t, ch.appear, 0.45));
  flagsEl.innerHTML = '<svg id="leads" width="910" height="170"></svg><div class="frow">' + CH.map((ch, i) => {
    const next = CH[i + 1] ? CH[i + 1].t : END;
    const state = t >= next ? 'done' : t >= ch.t ? 'now' : 'next';
    const label = state === 'now' ? (ch.now || ch.label) : state === 'next' ? ch.label + ' ?' : ch.label;
    return `<div class="flag ${state} ${ch.white ? 'white' : ''}" style="--c:${ch.c}; --a:${A[i]}"><div class="pill">${label}</div></div>`;
  }).join('') + '</div>';
  const row = flagsEl.querySelector('.frow'), pills = row.querySelectorAll('.flag');
  flagsEl.querySelector('#leads').innerHTML = CH.map((ch, i) => { const a = A[i]; if (a <= 0.001) return '';
    const el = pills[i], x0 = row.offsetLeft + el.offsetLeft + el.offsetWidth / 2, y0 = 38 + row.offsetHeight + 2, x1 = px(ch.t), y1 = 115;
    const ya = y1 - (y1 - y0) * a, xa = x1 + (x0 - x1) * a;
    return `<line x1="${x1}" y1="${y1}" x2="${xa}" y2="${ya}" stroke="${ch.c}" stroke-opacity=".55" stroke-width="2"/><circle cx="${x1}" cy="${y1}" r="${5 * a}" fill="${ch.c}"/>`; }).join('');
}

// =====================================================================
// 3D
// =====================================================================
const stage = createStage({
  canvas: document.getElementById('c3d'), width: W, height: H,
  background: 0x0f0a07, fov: 34, exposure: 0.8, envIntensity: 0.3,
  bloom: { strength: 0.55, radius: 0.5, threshold: 1.15 },
  grade: { saturation: 1.08, contrast: 1.08, warmth: 0.03, vignette: 0.55, grain: 0.03 },
});
const { scene, camera } = stage;
scene.fog = new THREE.Fog(0x0f0a07, 10, 22);

const floor = new THREE.Mesh(new THREE.PlaneGeometry(40, 40), new THREE.MeshStandardMaterial({ color: 0x1a110c, roughness: 0.85 }));
floor.rotation.x = -Math.PI / 2; floor.receiveShadow = true; scene.add(floor);
const grid = new THREE.GridHelper(40, 80, 0x3a2a20, 0x2a1d16); grid.position.y = 0.002; grid.material.transparent = true; grid.material.opacity = 0.35; scene.add(grid);
const glowTex = (() => { const c = document.createElement('canvas'); c.width = c.height = 256; const g = c.getContext('2d');
  const r = g.createRadialGradient(128, 128, 0, 128, 128, 128); r.addColorStop(0, 'rgba(255,255,255,1)'); r.addColorStop(1, 'rgba(255,255,255,0)');
  g.fillStyle = r; g.fillRect(0, 0, 256, 256); const t = new THREE.CanvasTexture(c); t.colorSpace = THREE.SRGBColorSpace; return t; })();
const haze = new THREE.Mesh(new THREE.PlaneGeometry(9, 9), new THREE.MeshBasicMaterial({ map: glowTex, color: 0xff965a, transparent: true, opacity: 0.12, depthWrite: false, fog: false }));
haze.position.set(2.6, 3.4, -6); scene.add(haze);
const glowSprite = (col, size, op = 0.8) => new THREE.Mesh(new THREE.PlaneGeometry(size, size), new THREE.MeshBasicMaterial({ map: glowTex, color: new THREE.Color(col), transparent: true, opacity: op, depthWrite: false, blending: THREE.AdditiveBlending }));

// ---------- кольцо-дорога, рисуется само ----------
const R = 1.0, ROAD = 0.22, SEGS = 240, A0 = -Math.PI / 2;
const angAt = (k) => A0 + k * Math.PI * 2;
function ribbon(r0, r1, y) {
  const pos = [], idx = [];
  for (let i = 0; i <= SEGS; i++) { const a = angAt(i / SEGS); pos.push(Math.cos(a) * r0, y, Math.sin(a) * r0, Math.cos(a) * r1, y, Math.sin(a) * r1); }
  for (let i = 0; i < SEGS; i++) { const a = i * 2; idx.push(a, a + 1, a + 2, a + 1, a + 3, a + 2); }
  const g = new THREE.BufferGeometry(); g.setAttribute('position', new THREE.Float32BufferAttribute(pos, 3)); g.setIndex(idx); g.computeVertexNormals(); return g;
}
const road = new THREE.Mesh(ribbon(R - ROAD / 2, R + ROAD / 2, 0.012), new THREE.MeshStandardMaterial({ color: 0x2a2320, roughness: 0.7, side: THREE.DoubleSide }));
road.receiveShadow = true; scene.add(road);
const circ = (r, y) => new THREE.CatmullRomCurve3(Array.from({ length: 121 }, (_, i) => { const a = angAt(i / 120); return new THREE.Vector3(Math.cos(a) * r, y, Math.sin(a) * r); }), false);
const neonA = new THREE.Mesh(new THREE.TubeGeometry(circ(R + ROAD / 2, 0.03), SEGS, 0.014, 8, false), new THREE.MeshBasicMaterial({ color: hdr(C.neon, 2.2) }));
const neonB = new THREE.Mesh(new THREE.TubeGeometry(circ(R - ROAD / 2, 0.03), SEGS, 0.012, 8, false), new THREE.MeshBasicMaterial({ color: hdr(C.neon, 1.7) }));
scene.add(neonA, neonB);
const dashes = []; const dashG = new THREE.BoxGeometry(0.06, 0.004, 0.014), dashM = new THREE.MeshBasicMaterial({ color: hdr(0xfff1e0, 1.1) });
for (let i = 0; i < 44; i++) { const k = (i + 0.5) / 44, a = angAt(k); const d = new THREE.Mesh(dashG, dashM);
  d.position.set(Math.cos(a) * R, 0.02, Math.sin(a) * R); d.rotation.y = -a + Math.PI / 2; d.userData.k = k; scene.add(d); dashes.push(d); }
const comet = glowSprite(0xffd2b0, 0.6, 1); comet.rotation.x = -Math.PI / 2; scene.add(comet);
const cometCore = new THREE.Mesh(new THREE.SphereGeometry(0.03, 16, 12), new THREE.MeshBasicMaterial({ color: hdr(0xfff0e0, 5) })); scene.add(cometCore);
const RING_T = 13.3, RING_D = 1.6;
const ringK = (t) => seg(t, RING_T, RING_D, ease.inOutCubic);

const stations = {};
function station(name, ang, col) {
  const p = new THREE.Vector3(Math.cos(ang) * R, 0, Math.sin(ang) * R);
  const ball = new THREE.Mesh(new THREE.SphereGeometry(0.055, 32, 20), new THREE.MeshBasicMaterial({ color: hdr(col, 1.25) }));
  ball.position.copy(p).setY(0.07); scene.add(ball);
  const halo = glowSprite(col, 0.7, 0.25); halo.rotation.x = -Math.PI / 2; halo.position.copy(p).setY(0.02); scene.add(halo);
  const light = new THREE.PointLight(col, 0.6, 1.6, 2); light.position.copy(p).setY(0.35); scene.add(light);
  const k = (((ang - A0) / (Math.PI * 2)) % 1 + 1) % 1;
  stations[name] = { p, ball, halo, light, col, k };
}
station('opus', -Math.PI / 2, C.opus);
station('haiku', Math.PI * 0.18, C.haiku);
station('check', Math.PI * 0.5, C.check);
station('sonnet', Math.PI * 0.82, C.sonnet);

// ---------- воксельный мини-Клод ----------
function clawd({ v = 0.05, color = C.clawd, seed = 3 } = {}) {
  const g = new THREE.Group(); const R1 = rng(seed); const cells = [];
  for (let x = 0; x < 8; x++) for (let y = 2; y < 7; y++) for (let z = 0; z < 4; z++) cells.push([x, y, z, 'body']);
  for (const lx of [0, 2, 5, 7]) for (let y = 0; y < 2; y++) cells.push([lx, y, 1, 'leg'], [lx, y, 2, 'leg']);
  for (const ax of [-1, 8]) cells.push([ax, 4, 1, 'arm'], [ax, 4, 2, 'arm'], [ax, 3, 1, 'arm'], [ax, 3, 2, 'arm']);
  const geo = new THREE.BoxGeometry(v * 0.95, v * 0.95, v * 0.95);
  const im = new THREE.InstancedMesh(geo, new THREE.MeshStandardMaterial({ roughness: 0.55 }), cells.length); im.castShadow = true; im.receiveShadow = true;
  const base = new THREE.Color(color), m4 = new THREE.Matrix4(), col = new THREE.Color();
  cells.forEach(([x, y, z, kind], i) => { m4.makeTranslation((x - 3.5) * v, (y + 0.5) * v, (z - 1.5) * v); im.setMatrixAt(i, m4);
    im.setColorAt(i, col.copy(base).multiplyScalar((kind === 'leg' ? 0.82 : 1) * (0.94 + R1() * 0.1) * (y === 6 ? 1.08 : 1))); });
  const body = new THREE.Group(); body.add(im); g.add(body);
  const eyeM = new THREE.MeshStandardMaterial({ color: 0x1a0f0a, roughness: 0.4 }); const eyes = [];
  for (const ex of [2, 5]) { const e = new THREE.Mesh(new THREE.BoxGeometry(v * 0.9, v * 1.8, v * 0.2), eyeM); e.position.set((ex - 3.5) * v, 5 * v, 2.05 * v); body.add(e); eyes.push(e); }
  const sh = contactShadow(v * 13, 0.5); sh.position.y = 0.004; g.add(sh);
  g.userData = { v, body, eyes, sh };
  return g;
}
function pose(o, { x, z, ry = 0, hop = 0, squash = 0, scale = 1, blink = 1 }) {
  o.visible = scale > 0.001;
  o.position.set(x, 0, z); o.rotation.y = ry; o.scale.setScalar(Math.max(0.0001, scale));
  const b = o.userData.body; b.position.y = hop; b.scale.set(1 + squash * 0.5, 1 - squash, 1 + squash * 0.5);
  o.userData.sh.scale.setScalar(Math.max(0.2, 1 - Math.min(0.8, hop * 3)));
  for (const e of o.userData.eyes) e.scale.y = blink;
}
const blinkAt = (t, seed) => { const p = (t + seed * 1.7) % 3.1; return p < 0.12 ? 0.15 : 1; };
const opus = clawd({ v: 0.06, seed: 5 }); scene.add(opus);
const sonnet = clawd({ v: 0.04, seed: 8 }); scene.add(sonnet);
const haiku = clawd({ v: 0.028, seed: 11 }); scene.add(haiku);
const SON = { x: stations.sonnet.p.x + 0.12, z: stations.sonnet.p.z - 0.3 };
const HAI = { x: stations.haiku.p.x - 0.12, z: stations.haiku.p.z - 0.26 };
const OPU = { x: 0, z: -0.05 };

// ---------- карточки на canvas ----------
function roundShape(w, h, r) { const s = new THREE.Shape(), x = -w / 2, y = -h / 2;
  s.moveTo(x + r, y); s.lineTo(x + w - r, y); s.absarc(x + w - r, y + r, r, -Math.PI / 2, 0); s.lineTo(x + w, y + h - r);
  s.absarc(x + w - r, y + h - r, r, 0, Math.PI / 2); s.lineTo(x + r, y + h); s.absarc(x + r, y + h - r, r, Math.PI / 2, Math.PI);
  s.lineTo(x, y + r); s.absarc(x + r, y + r, r, Math.PI, Math.PI * 1.5); return s; }
function card(w, h, accent, { res = 512, glow = 0.3, light = true, r = Math.min(w, h) * 0.18 } = {}) {
  const c = document.createElement('canvas'); c.width = res; c.height = Math.round(res * h / w); const g = c.getContext('2d');
  const tex = new THREE.CanvasTexture(c); tex.colorSpace = THREE.SRGBColorSpace; tex.anisotropy = 4;
  const grp = new THREE.Group();
  const mc = document.createElement('canvas'); mc.width = c.width; mc.height = c.height; const mg = mc.getContext('2d');
  mg.fillStyle = '#000'; mg.fillRect(0, 0, mc.width, mc.height); mg.fillStyle = '#fff'; mg.beginPath(); mg.roundRect(0, 0, mc.width, mc.height, r / w * mc.width); mg.fill();
  const mask = new THREE.CanvasTexture(mc);
  const face = new THREE.Mesh(new THREE.PlaneGeometry(w, h), new THREE.MeshBasicMaterial({ map: tex, color: hdr(0xffffff, light ? 0.92 : 1.0), toneMapped: false, transparent: true, alphaMap: mask }));
  const ew = w + Math.min(w, h) * 0.04, eh = h + Math.min(w, h) * 0.04;
  const edge = new THREE.LineLoop(new THREE.BufferGeometry().setFromPoints(roundShape(ew, eh, r + (ew - w) / 2).getPoints(12)), new THREE.LineBasicMaterial({ color: hdr(accent, 3), transparent: true }));
  const gl = glowSprite(accent, Math.max(w, h) * 1.7, glow); gl.position.z = -0.01;
  grp.add(gl, face, edge);
  grp.userData = { c, g, tex, face, edge, gl, w, h, baseGlow: glow };
  return grp;
}
function fade(grp, a) { grp.visible = a > 0.002; const u = grp.userData; u.face.material.opacity = a; u.edge.material.opacity = a; u.gl.material.opacity = u.baseGlow * a; }
const rr = (g, x, y, w, h, r) => { g.beginPath(); g.roundRect(x, y, w, h, r); };

const gauge = card(0.62, 0.2, C.clawd, { res: 620 }); scene.add(gauge);
let gaugeKey = '';
function drawGauge(val, label) {
  const keyS = label + Math.round(val * 100); if (keyS === gaugeKey) return; gaugeKey = keyS;
  const { g, c } = gauge.userData; g.fillStyle = '#fff4ea'; g.fillRect(0, 0, c.width, c.height);
  g.fillStyle = '#1d1a17'; g.font = '800 46px Onest'; g.textAlign = 'left'; g.fillText(label, 30, 70);
  g.font = '800 46px Onest'; g.textAlign = 'right'; g.fillText(Math.round(val * 100) + '%', c.width - 30, 70); g.textAlign = 'left';
  rr(g, 30, 110, c.width - 60, 52, 26); g.fillStyle = '#e7ddd2'; g.fill();
  const col = val < 0.25 ? '#FF4D5E' : val < 0.55 ? '#F0A04B' : '#3BD47A';
  rr(g, 30, 110, Math.max(52, (c.width - 60) * val), 52, 26); g.fillStyle = col; g.fill();
  gauge.userData.tex.needsUpdate = true;
}

const TASKS = [['поиск', 4.6], ['правка', 5.0], ['файл', 5.74], ['поиск', 6.5], ['правка', 7.18], ['код', 8.44], ['поиск', 9.46], ['правка', 10.62], ['файл', 11.46]];
const tiles = TASKS.map(([txt, t0], i) => {
  const cd = card(0.24, 0.1, C.clawd, { res: 240, glow: 0.18 });
  const { g, c } = cd.userData; g.fillStyle = '#fff4ea'; g.fillRect(0, 0, c.width, c.height);
  g.fillStyle = '#B85C3E'; g.beginPath(); g.arc(34, 50, 14, 0, 7); g.fill(); g.fillStyle = '#1d1a17'; g.font = '700 46px Onest'; g.fillText(txt, 62, 66);
  cd.userData.tex.needsUpdate = true; scene.add(cd); return { cd, t0, a: i * 2.399 };
});
const coinG = new THREE.CylinderGeometry(0.03, 0.03, 0.008, 20), coinM = new THREE.MeshBasicMaterial({ color: hdr(0xffc45a, 2.4) });
const RC = rng(42); const coins = Array.from({ length: 26 }, (_, i) => { const m = new THREE.Mesh(coinG, coinM); scene.add(m);
  return { m, t0: 9.6 + i * 0.11 + RC() * 0.06, vx: (RC() - 0.5) * 0.9, vz: (RC() - 0.5) * 0.6, vy: 1.3 + RC() * 0.6, spin: RC() * 6 }; });

const ccCard = card(0.78, 0.36, C.clawd, { res: 780, glow: 0.35, light: false }); scene.add(ccCard);
{ const { g, c } = ccCard.userData; g.fillStyle = '#17110d'; g.fillRect(0, 0, c.width, c.height);
  g.drawImage(claudeImg, 40, 46, 96, 96); g.fillStyle = '#fff'; g.font = '800 64px Onest'; g.fillText('Claude Code', 160, 118);
  g.fillStyle = '#D97757'; g.font = '600 38px Onest'; g.fillText('> claude', 44, 250);
  g.fillStyle = 'rgba(255,255,255,.4)'; g.fillRect(212, 220, 20, 40); ccCard.userData.tex.needsUpdate = true; }

const plan = card(0.56, 0.45, C.opus); scene.add(plan);
let planKey = '';
function drawPlan(t) {
  const rows = [['код — Sonnet', '#8B6CF6', 25.9, [36.0, 'ok']], ['поиск — Haiku', '#2FD3B0', 26.25, [36.6, 'err', 37.5]], ['проверка', '#3BD47A', 26.6, [37.9, 'ok']]];
  const st = rows.map(([, , ta, chk]) => { const a = Math.round(clamp01((t - ta) / 0.25) * 10); const [tc, kind, tfix] = chk; let s = t >= tc ? kind : ''; if (kind === 'err' && t >= tfix) s = 'ok'; return a + s; }).join('|');
  if (st === planKey) return; planKey = st;
  const { g, c } = plan.userData; g.fillStyle = '#fff4ea'; g.fillRect(0, 0, c.width, c.height);
  g.fillStyle = '#1d1a17'; g.font = '800 54px Onest'; g.fillText('План', 36, 78);
  rows.forEach(([txt, col, ta, chk], i) => { const a = clamp01((t - ta) / 0.25); if (a <= 0) return; const y = 150 + i * 70;
    g.globalAlpha = a; g.fillStyle = col; g.beginPath(); g.arc(52, y - 14, 15, 0, 7); g.fill();
    g.fillStyle = '#3a332e'; g.font = '600 36px Onest'; g.fillText(txt, 84, y);
    const [tc, kind, tfix] = chk; let s = t >= tc ? kind : null; if (kind === 'err' && t >= tfix) s = 'ok';
    if (s) { g.lineWidth = 9; g.lineCap = 'round'; g.strokeStyle = s === 'ok' ? '#1f9d5a' : '#FF4D5E'; g.beginPath();
      if (s === 'ok') { g.moveTo(410, y - 18); g.lineTo(428, y); g.lineTo(462, y - 38); } else { g.moveTo(414, y - 36); g.lineTo(450, y); g.moveTo(450, y - 36); g.lineTo(414, y); }
      g.stroke(); }
    g.globalAlpha = 1; });
  plan.userData.tex.needsUpdate = true;
}

const codeCard = card(0.5, 0.36, C.sonnet, { res: 500, glow: 0.4, light: false }); scene.add(codeCard);
const CODE = ['function render() {', '  scenes.forEach(s =>', '    s.animate())', '  return video', '}'];
let codeKey = -1;
function drawCode(t) {
  const total = CODE.join('').length; let n = Math.floor(total * clamp01((t - 29.0) / 1.5));
  if (n === codeKey) return; codeKey = n;
  const { g, c } = codeCard.userData; g.fillStyle = '#15111c'; g.fillRect(0, 0, c.width, c.height);
  g.fillStyle = '#8B6CF6'; g.font = '700 26px Onest'; g.fillText('Sonnet · код', 26, 44);
  g.font = '500 28px monospace';
  CODE.forEach((ln, i) => { const s = ln.slice(0, Math.max(0, n)); n -= ln.length; g.fillStyle = i % 2 ? '#c8b8ff' : '#f2eefc'; g.fillText(s, 26, 100 + i * 42); });
  codeCard.userData.tex.needsUpdate = true;
}
const FILES = ['notes.md', 'scene.js', 'ref.mp4', 'plan.txt'].map((name, i) => {
  const cd = card(0.22, 0.09, C.haiku, { res: 220, glow: 0.2 }); const { g, c } = cd.userData;
  g.fillStyle = '#eafffa'; g.fillRect(0, 0, c.width, c.height); g.fillStyle = '#16806b'; g.font = '700 36px Onest'; g.fillText(name, 18, 60);
  cd.userData.tex.needsUpdate = true; scene.add(cd); return { cd, t0: 31.0 + i * 0.62, a: 0.3 + i * 1.6 }; });
const res1 = card(0.2, 0.09, C.sonnet, { res: 200, glow: 0.3 }), res2 = card(0.2, 0.09, C.haiku, { res: 200, glow: 0.3 });
for (const [cd, txt, col] of [[res1, 'код', '#6a4fd8'], [res2, 'файлы', '#16806b']]) { const { g, c } = cd.userData; g.fillStyle = '#fff'; g.fillRect(0, 0, c.width, c.height); g.fillStyle = col; g.font = '800 40px Onest'; g.fillText(txt, 20, 60); cd.userData.tex.needsUpdate = true; scene.add(cd); }

const cta = card(0.9, 0.42, 0x2AABEE, { res: 900, glow: 0.2, light: false, r: 0.04 }); scene.add(cta);
{ const { g, c } = cta.userData; g.fillStyle = '#14100d'; g.fillRect(0, 0, c.width, c.height);
  g.drawImage(tgImg, 40, 50, 120, 120); g.fillStyle = '#fff'; g.font = '800 58px Onest'; g.fillText('Материал', 190, 100);
  g.fillText('по оркестрации', 190, 164); g.fillStyle = '#2AABEE'; g.font = '700 42px Onest'; g.fillText('↑ ссылка в шапке профиля', 44, 300);
  cta.userData.tex.needsUpdate = true; }

function beam(toX, toZ, col) {
  const from = new THREE.Vector3(0, 0.45, -0.05), to = new THREE.Vector3(toX, 0.25, toZ);
  const curve = new THREE.QuadraticBezierCurve3(from, from.clone().lerp(to, 0.5).setY(0.75), to);
  const m = new THREE.Mesh(new THREE.TubeGeometry(curve, 80, 0.006, 8, false), new THREE.MeshBasicMaterial({ color: hdr(col, 3.0), transparent: true }));
  const pk = new THREE.Mesh(new THREE.BoxGeometry(0.06, 0.045, 0.006), new THREE.MeshBasicMaterial({ color: hdr(0xf3eaff, 1.3), transparent: true }));
  scene.add(m, pk); return { m, pk, curve };
}
const bS = beam(SON.x, SON.z, C.sonnet), bH = beam(HAI.x, HAI.z, C.haiku);
function drawBeam(b, t, t0, t1) {
  const grow = seg(t, t0, 0.5, ease.outCubic), a = grow > 0 ? out(t, t1, 0.4) : 0;
  b.m.visible = a > 0.01; b.m.geometry.setDrawRange(0, Math.floor(80 * grow) * 48); b.m.material.opacity = a;
  b.pk.visible = a > 0.01 && grow >= 1; const u = ((t - t0) * 0.7) % 1; b.pk.position.copy(b.curve.getPoint(u)); b.pk.lookAt(camera.position); b.pk.material.opacity = a;
}
const checkRing = new THREE.Mesh(new THREE.TorusGeometry(0.5, 0.012, 10, 120), new THREE.MeshBasicMaterial({ color: hdr(C.check, 3), transparent: true }));
checkRing.rotation.x = -Math.PI / 2; checkRing.position.set(0, 0.03, -0.05); scene.add(checkRing);

const key = new THREE.DirectionalLight(0xffd2b0, 2.2); key.position.set(1.5, 4, 3); key.castShadow = true;
key.shadow.mapSize.set(2048, 2048); Object.assign(key.shadow.camera, { left: -3, right: 3, top: 3, bottom: -3 }); key.shadow.radius = 4; scene.add(key);
scene.add(new THREE.HemisphereLight(0xffc9a8, 0x1a0f0a, 0.35));
const opusLight = new THREE.PointLight(0xffb070, 0, 2.5, 2); opusLight.position.set(0, 1.0, 0.5); scene.add(opusLight);

// ---------- камера ----------
const OV = [0.45, 4.05, 7.2], OVL = [0, 0.42, 0.15];
const shot = {
  pos: [[0, [0.35, 1.55, 3.6]], [3.6, [0.25, 1.5, 3.4]], [7.4, [-0.45, 1.6, 3.5]], [12.4, [-0.3, 1.55, 3.3]], [15.2, OV], [22.4, [0.3, 3.9, 6.9]],
        [24.5, [0.2, 2.6, 4.2]], [28.1, [0.25, 2.45, 3.9]], [29.1, [-1.5, 2.0, 3.9]], [30.4, [-1.5, 1.95, 3.8]], [31.2, [1.2, 2.4, 4.4]], [34.1, [1.1, 2.3, 4.2]],
        [35.2, [0.4, 3.7, 6.5]], [38.3, [0.35, 3.6, 6.3]], [39.6, [0, 3.9, 6.0]], [43.4, [0, 3.8, 5.8]]],
  look: [[0, [0, 0.5, -0.05]], [3.6, [0, 0.5, -0.05]], [7.4, [0, 0.52, -0.05]], [12.4, [0, 0.52, -0.05]], [15.2, OVL], [22.4, [0, 0.45, 0.1]],
        [24.5, [0, 0.62, -0.1]], [28.1, [0, 0.62, -0.1]], [29.1, [-0.6, 0.45, 0.25]], [30.4, [-0.6, 0.45, 0.25]], [31.2, [0.5, 0.3, 0.5]], [34.1, [0.5, 0.3, 0.5]],
        [35.2, [0, 0.5, 0.15]], [38.3, [0, 0.5, 0.15]], [39.6, [0, 1.0, 0.0]], [43.4, [0, 1.0, 0.0]]],
  fov: [[0, 30], [43.4, 30]],
};

let hx = HAI.x, hz = HAI.z;
const _v = new THREE.Vector3();
function pinScreen(obj, yPx, dist) { camera.updateMatrixWorld(); _v.set(0, 1 - 2 * yPx / 1920, 0.5).unproject(camera).sub(camera.position).normalize();
  obj.position.copy(camera.position).addScaledVector(_v, dist); }
function update(t) {
  cameraAt(camera, shot, t, keys, ease.inOutSine);

  const rk = ringK(t), nseg = Math.floor(SEGS * rk);
  road.geometry.setDrawRange(0, nseg * 6); neonA.geometry.setDrawRange(0, nseg * 48); neonB.geometry.setDrawRange(0, nseg * 48);
  for (const d of dashes) d.visible = d.userData.k < rk;
  const ca = angAt(rk); const cv = rk > 0.002 && rk < 0.998;
  comet.visible = cometCore.visible = cv; comet.position.set(Math.cos(ca) * R, 0.04, Math.sin(ca) * R); cometCore.position.set(Math.cos(ca) * R, 0.05, Math.sin(ca) * R);
  const activeSt = t >= 34.64 ? 'check' : t >= 30.68 ? 'haiku' : t >= 28.62 ? 'sonnet' : t >= 24.76 ? 'opus' : null;
  for (const [name, s] of Object.entries(stations)) {
    const on = pop(t, RING_T + RING_D * s.k, 0.4); const act = name === activeSt && t < 38.74 ? 1 : 0;
    const flash = name === 'check' ? Math.max(seg(t, 21.3, 0.2) * out(t, 22.3, 0.5), seg(t, 37.6, 0.2) * out(t, 38.6, 0.5)) : 0;
    s.ball.visible = on > 0.001; s.ball.scale.setScalar(Math.max(0.001, on * (1 + 0.35 * act + 0.5 * flash)));
    s.ball.material.color.copy(hdr(s.col, 1.25 + act * (1.2 + 0.4 * Math.sin(t * 6)) + flash * 2));
    s.halo.material.opacity = on * (0.25 + 0.45 * act + 0.5 * flash); s.light.intensity = on * (0.6 + 1.6 * act + 2 * flash);
  }

  const busy = seg(t, 4.3, 0.6) * out(t, 12.6, 0.5);
  const stress = seg(t, 9.6, 0.5) * out(t, 12.8, 0.4);
  const cheer = seg(t, 38.9, 0.2) * out(t, 41.5, 0.4);
  pose(opus, { x: OPU.x + Math.sin(t * 23) * 0.006 * stress, z: OPU.z, ry: 0.15 * Math.sin(t * 0.7) + busy * 0.25 * Math.sin(t * 3.1),
    hop: Math.max(0, Math.sin(t * 7)) * 0.015 * busy + Math.max(0, Math.sin((t - 38.9) * 9)) * 0.05 * cheer,
    squash: 0.04 * stress * Math.abs(Math.sin(t * 11)), blink: stress > 0.3 ? 0.45 : blinkAt(t, 1) });
  opusLight.intensity = 1.2 * seg(t, 15.3, 0.6) * out(t, 17.2, 0.6);

  const dropS = seg(t, 16.9, 0.45, ease.inCubic), landS = t - 17.35, dropH = seg(t, 18.55, 0.4, ease.inCubic), landH = t - 18.95;
  const sqS = landS > 0 ? Math.exp(-landS * 7) * Math.sin(landS * 22) * 0.25 : 0, sqH = landH > 0 ? Math.exp(-landH * 7) * Math.sin(landH * 22) * 0.25 : 0;
  pose(sonnet, { x: SON.x, z: SON.z, ry: 0.6, scale: dropS > 0 ? 1 : 0,
    hop: (1 - dropS) * 1.6 + Math.max(0, Math.sin((t - 28.7) * 9)) * 0.04 * win(t, 28.7, 30.5) + Math.max(0, Math.sin((t - 39.1) * 9)) * 0.04 * cheer,
    squash: sqS, blink: blinkAt(t, 2) });
  const run = win(t, 30.9, 34.0, 0.3, 0.3); const runA = stations.haiku.k + 0.14 * Math.sin(Math.PI * seg(t, 30.9, 3.2, ease.inOutSine));
  const ha = angAt(runA); hx = lerp(HAI.x, Math.cos(ha) * R, run); hz = lerp(HAI.z, Math.sin(ha) * R, run);
  pose(haiku, { x: hx, z: hz, ry: lerp(-0.5, -ha, run), scale: dropH > 0 ? 1 : 0,
    hop: (1 - dropH) * 1.6 + Math.abs(Math.sin(t * 14)) * 0.02 * run + Math.max(0, Math.sin((t - 39.2) * 9)) * 0.03 * cheer,
    squash: sqH, blink: blinkAt(t, 3) });

  const gv = t < 20 ? keys([[0.6, 1.0], [3.3, 0.86], [8.0, 0.74], [12.2, 0.1]], t, ease.inOutSine) : 0.9;
  const ga = t < 20 ? win(t, 1.1, 13.0) : 0;
  drawGauge(gv, t > 30 ? 'ЛИМИТ' : 'ЛИМИТ');
  if (t > 30) pinScreen(gauge, 478 + 6 * Math.sin(t * 1.4), 6.4); else gauge.position.set(0, 0.86 + 0.015 * Math.sin(t * 1.4), -0.1); gauge.scale.setScalar(Math.max(0.001, (0.8 + 0.2 * ga) * (t > 30 ? 1.35 : 1)));
  gauge.lookAt(camera.position); fade(gauge, ga);

  tiles.forEach((tl, i) => { const a = pop(t, tl.t0, 0.4) * out(t, 12.9 + i * 0.03, 0.35); const ang = tl.a + t * 0.9;
    const rad = 0.5 + 0.06 * (i % 3) + (1 - out(t, 12.9, 0.35)) * 0.8;
    tl.cd.position.set(Math.cos(ang) * rad, 0.28 + 0.13 * (i % 3) + 0.02 * Math.sin(t * 2 + i), -0.05 + Math.sin(ang) * rad * 0.8);
    tl.cd.lookAt(camera.position); tl.cd.scale.setScalar(Math.max(0.001, a)); fade(tl.cd, Math.min(1, a)); });
  for (const c of coins) { const dt = t - c.t0; const life = dt > 0 && dt < 1.2;
    c.m.visible = life; if (!life) continue;
    c.m.position.set(c.vx * dt, 0.55 + c.vy * dt - 1.6 * dt * dt, -0.05 + c.vz * dt); c.m.rotation.set(dt * c.spin, dt * 3, 1.2); }

  const cc = win(t, 22.9, 24.65, 0.4, 0.3); ccCard.position.set(0, 1.05 + 0.08 * (1 - cc), 0.1); ccCard.lookAt(camera.position);
  ccCard.scale.setScalar(Math.max(0.001, 0.85 + 0.15 * cc)); fade(ccCard, cc);

  const pa = t < 38.6 ? pop(t, 25.4, 0.5) : out(t, 38.6, 0.4); drawPlan(t);
  plan.position.set(0, 0.8 + 0.02 * Math.sin(t * 1.3), -0.45); plan.rotation.set(-0.12, 0, 0); const pv = Math.min(1, pa) * (1 - win(t, 28.75, 34.45, 0.3, 0.35)); plan.scale.setScalar(Math.max(0.001, pa)); fade(plan, pv);

  drawBeam(bS, t, 26.3, 29.8); drawBeam(bH, t, 26.55, 30.9);

  const ka = win(t, 28.85, 34.4); drawCode(t);
  codeCard.position.set(SON.x - 0.05, 0.74 + 0.05 * (1 - ka), SON.z - 0.05); codeCard.lookAt(camera.position); codeCard.scale.setScalar(Math.max(0.001, 0.8 + 0.2 * ka)); fade(codeCard, ka);

  FILES.forEach((f) => { const k = seg(t, f.t0, 0.55, ease.inOutCubic); const a = win(t, f.t0 - 0.25, f.t0 + 0.45, 0.2, 0.15);
    const sx = Math.cos(f.a) * 1.9, sz = Math.sin(f.a) * 1.4 - 0.2;
    f.cd.position.set(lerp(sx, hx, k), lerp(0.7, 0.15, k), lerp(sz, hz, k)); f.cd.lookAt(camera.position); f.cd.scale.setScalar(Math.max(0.001, 1 - 0.6 * k)); fade(f.cd, a); });

  for (const [cd, sx, sz, t0] of [[res1, SON.x, SON.z, 35.0], [res2, HAI.x, HAI.z, 35.45]]) {
    const k = seg(t, t0, 0.75, ease.inOutCubic); const a = win(t, t0 - 0.15, t0 + 0.7, 0.15, 0.2);
    cd.position.set(lerp(sx, 0, k), 0.35 + Math.sin(k * Math.PI) * 0.45, lerp(sz, -0.2, k)); cd.lookAt(camera.position); fade(cd, a); }

  const cr1 = t < 23 ? seg(t, 21.3, 0.7, ease.outCubic) : 0, cr2 = t < 39 ? seg(t, 37.6, 0.7, ease.outCubic) : 0; const cr = Math.max(cr1, cr2);
  checkRing.scale.setScalar(0.5 + cr * 1.6); checkRing.material.opacity = 1 - cr; checkRing.visible = cr > 0 && cr < 1;

  const ct = seg(t, 39.0, 0.7, ease.outBack); pinScreen(cta, 700 + 8 * Math.sin(t * 1.5), 6.2); cta.lookAt(camera.position);
  cta.scale.setScalar(Math.max(0.001, ct * 1.2)); fade(cta, Math.min(1, ct));
}

const tags = [[opus, 'OPUS', CSS.opus, 24.76, 99], [sonnet, 'SONNET', CSS.sonnet, 17.6, 99], [haiku, 'HAIKU', CSS.haiku, 19.2, 99],
              [opus, 'ГЛАВНАЯ', CSS.clawd, 15.5, 24.6]].map(([o, txt, c, a, b]) => {
  const el = document.createElement('div'); el.className = 'tag'; el.textContent = txt; el.style.setProperty('--c', c);
  document.getElementById('tags').appendChild(el); return { o, el, a, b }; });
const v3 = new THREE.Vector3(); const aim = document.getElementById('aim');
const toScreen = (x, y, z) => { v3.set(x, y, z).project(camera); return [(v3.x + 1) / 2 * W, (1 - v3.y) / 2 * H]; };
function overlays(t) {
  camera.updateMatrixWorld();
  for (const g of tags) { const a = win(t, g.a, g.b, 0.3, 0.25) * out(t, 38.7, 0.3); g.el.style.opacity = a;
    if (a <= 0) continue; const [x, y] = toScreen(g.o.position.x, g.o.userData.v * 9.5 + g.o.userData.body.position.y, g.o.position.z);
    g.el.style.left = x + 'px'; g.el.style.top = (y - 6) + 'px'; }
  const isS = t < 30.6; const target = isS ? sonnet : haiku;
  const aa = isS ? win(t, 28.7, 30.45, 0.25, 0.2) : win(t, 30.8, 34.3, 0.25, 0.25);
  const sz = isS ? 1 : 0.8;
  const [ax, ay] = toScreen(target.position.x, target.userData.v * 4, target.position.z);
  aim.style.opacity = aa; aim.style.setProperty('--c', isS ? CSS.sonnet : CSS.haiku); aim.style.left = (ax - 125) + 'px'; aim.style.top = (ay - 105) + 'px';
  aim.style.transform = `scale(${sz * (1.25 - 0.25 * inn(t, isS ? 28.7 : 30.8, 0.35)) * (1 + 0.03 * Math.sin(t * 3))})`;
}

function frame(t) { update(t); overlays(t); drawHead(t); drawSub(t); drawBar(t); }
connect({ update: frame, render: stage.render });
</script>
</body>
</html>
