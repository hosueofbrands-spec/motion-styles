<!doctype html>
<html lang="ru">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=1080, height=1920">
<title>{{TITLE}}</title>
<script src="assets/gsap.min.js"></script>
<script src="voice.js"></script>
<style>
  @font-face { font-family: 'Montserrat'; src: url('assets/fonts/Montserrat.ttf') format('truetype'); font-weight: 100 900; }
  html, body { margin: 0; background: #000; overflow: hidden; }
  #root { position: relative; width: 1080px; height: 1920px; overflow: hidden; background: #000; }
  #c3d { position: absolute; inset: 0; width: 100%; height: 100%; display: block; }
  /* Субтитр: одна строка по центру, чуть ниже середины кадра, с обводкой — читается на любом фоне */
  #sub { position: absolute; left: 50px; right: 50px; top: 1190px; text-align: center;
         font: 800 52px/1.2 'Montserrat', 'Arial Black', sans-serif; color: #fff; opacity: 0;
         -webkit-text-stroke: 9px rgba(0,0,0,.85); paint-order: stroke fill; text-shadow: 0 4px 16px rgba(0,0,0,.6); }
  #sub i { font-style: normal; font-weight: 600; opacity: .75; }
  /* Надпись-карточка: «02:14», «3 часа спустя» */
  #card { position: absolute; left: 0; right: 0; top: 170px; text-align: center; font: 800 64px 'Montserrat', sans-serif;
          color: #fff; letter-spacing: .04em; opacity: 0; -webkit-text-stroke: 8px rgba(0,0,0,.6); paint-order: stroke fill; }
  #black { position: absolute; inset: 0; background: #000; opacity: 0; }
{{SUB_CSS}}
</style>
<script type="importmap">
{ "imports": { "three": "./assets/vendor/three/build/three.module.min.js", "three/addons/": "./assets/vendor/three/examples/jsm/" } }
</script>
</head>
<body>
<div id="root" data-composition-id="main" data-start="0" data-duration="{{DUR}}" data-width="1080" data-height="1920" data-fps="60">
  <canvas id="c3d"></canvas>
  <div id="black"></div>
  <div id="card"></div>
  <div id="sub"></div>
</div>
<script>
(function () {
  var host = { duration: {{DUR}}, clock: { t: 0 }, render: null };
  window.__scene3d = host;
  var tl = gsap.timeline({ paused: true });
  tl.to(host.clock, { t: host.duration, duration: host.duration, ease: 'none', onUpdate: function () { if (host.render) host.render(host.clock.t); } });
  window.__timelines = { main: tl };
})();
</script>
<script type="module">
import * as K from './assets/lowpoly/lowpoly.js';
import { createStage } from './assets/lib/stage3d.js';
await document.fonts.load('800 52px Montserrat').catch(() => {});
const stage = createStage({ canvas: document.getElementById('c3d'), width: 1080, height: 1920, background: 0x0a0b12, fov: 38,
  exposure: 1.05, envIntensity: 0.15, bloom: { strength: 0.35, radius: 0.5, threshold: 1.0 },
  grade: { saturation: 1.04, contrast: 1.04, warmth: 0.015, vignette: 0.3, grain: 0 } });
stage.camera.near = 0.02; stage.camera.far = 30; stage.camera.updateProjectionMatrix();
const ui = { sub: document.getElementById('sub'), card: document.getElementById('card'), black: document.getElementById('black') };
const { default: setup } = await import('./{{SCENES}}');
const update = setup({ ...K, K, stage, scene: stage.scene, cam: stage.camera, ui, LINES: window.LINES, END: window.END });
const subs = K.subtitles(ui.sub, window.LINES);
const host = window.__scene3d;
host.render = (t) => { update(t); subs(t); stage.render(t); };
host.render(0);
</script>
</body>
</html>
