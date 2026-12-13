// 3d-animator · движок сцены для HyperFrames + three.js.
// Рендерер, свет, пост-обработка (bloom, грейд, виньетка, зерно), загрузка CC0-моделей и HDRI,
// окно с солнечными лучами, пыль в луче, мягкая тень. Всё — чистая функция времени t.
// Основа createStage и clamp HDR — cumalibilgic/cinematic-3d-video (MIT), подключение к HyperFrames —
// по контракту примера product-turntable из HyperFrames; остальное написано для цеха.
import * as THREE from 'three';
import { EffectComposer } from 'three/addons/postprocessing/EffectComposer.js';
import { RenderPass } from 'three/addons/postprocessing/RenderPass.js';
import { UnrealBloomPass } from 'three/addons/postprocessing/UnrealBloomPass.js';
import { OutputPass } from 'three/addons/postprocessing/OutputPass.js';
import { ShaderPass } from 'three/addons/postprocessing/ShaderPass.js';
import { RoomEnvironment } from 'three/addons/environments/RoomEnvironment.js';
import { GLTFLoader } from 'three/addons/loaders/GLTFLoader.js';
import { RGBELoader } from 'three/addons/loaders/RGBELoader.js';
import { rng } from './math.js';

export * from './math.js';
export { THREE };

const FULL_VS = 'varying vec2 vUv; void main(){ vUv = uv; gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0); }';

/**
 * Рендерер + сцена + камера + пост-обработка.
 *  bloom: { strength, radius, threshold } или null. Светится только то, что ярче threshold (HDR-цвета > 1).
 *  grade: { saturation, contrast, warmth, vignette, grain } — финальный «киношный» слой, null чтобы выключить.
 */
export function createStage({
  canvas,
  width = 1080,
  height = 1920,
  background = 0x0b0907,
  fov = 35,
  exposure = 1.0,
  envIntensity = 0.4,
  bloom = { strength: 0.45, radius: 0.55, threshold: 1.0 },
  grade = { saturation: 1.05, contrast: 1.06, warmth: 0.04, vignette: 0.35, grain: 0.035 },
  maxHDR = 16,
  shadows = true,
} = {}) {
  const renderer = new THREE.WebGLRenderer({ canvas, antialias: true, preserveDrawingBuffer: true, powerPreference: 'high-performance' });
  renderer.setPixelRatio(1);
  renderer.setSize(width, height, false);
  renderer.outputColorSpace = THREE.SRGBColorSpace;
  renderer.toneMapping = THREE.ACESFilmicToneMapping;
  renderer.toneMappingExposure = exposure;
  renderer.shadowMap.enabled = shadows;
  renderer.shadowMap.type = THREE.PCFSoftShadowMap;

  const scene = new THREE.Scene();
  if (background !== null) scene.background = new THREE.Color(background);
  const pmrem = new THREE.PMREMGenerator(renderer);
  scene.environment = pmrem.fromScene(new RoomEnvironment(), 0.04).texture;
  scene.environmentIntensity = envIntensity;

  const camera = new THREE.PerspectiveCamera(fov, width / height, 0.05, 200);

  // 4x MSAA в HDR-буфере: ровные края и значения > 1 для свечения.
  const target = new THREE.WebGLRenderTarget(width, height, { type: THREE.HalfFloatType, samples: 4 });
  const composer = new EffectComposer(renderer, target);
  composer.setPixelRatio(1);
  composer.setSize(width, height);
  composer.addPass(new RenderPass(scene, camera));
  if (bloom && maxHDR) {
    // Однопиксельный блик бывает в сотни раз ярче 1.0 и превращается в квадратный «светлячок». Режем до maxHDR.
    composer.addPass(new ShaderPass({
      uniforms: { tDiffuse: { value: null }, maxHDR: { value: maxHDR } },
      vertexShader: FULL_VS,
      fragmentShader: 'uniform sampler2D tDiffuse; uniform float maxHDR; varying vec2 vUv;'
        + 'void main(){ vec4 c = texture2D(tDiffuse, vUv); c.rgb = min(c.rgb, vec3(maxHDR)); c.rgb = max(c.rgb, vec3(0.0)); gl_FragColor = c; }',
    }));
  }
  let bloomPass = null;
  if (bloom) {
    bloomPass = new UnrealBloomPass(new THREE.Vector2(width, height), bloom.strength, bloom.radius, bloom.threshold);
    composer.addPass(bloomPass);
  }
  composer.addPass(new OutputPass()); // тон-маппинг + sRGB один раз, здесь

  let gradePass = null;
  if (grade) {
    gradePass = new ShaderPass({
      uniforms: {
        tDiffuse: { value: null }, uTime: { value: 0 },
        uSat: { value: grade.saturation ?? 1 }, uCon: { value: grade.contrast ?? 1 },
        uWarm: { value: grade.warmth ?? 0 }, uVig: { value: grade.vignette ?? 0 }, uGrain: { value: grade.grain ?? 0 },
        uAspect: { value: width / height },
      },
      vertexShader: FULL_VS,
      fragmentShader: `
        uniform sampler2D tDiffuse; uniform float uTime, uSat, uCon, uWarm, uVig, uGrain, uAspect; varying vec2 vUv;
        float hash(vec2 p){ p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
        void main(){
          vec3 c = texture2D(tDiffuse, vUv).rgb;
          float l = dot(c, vec3(0.2126, 0.7152, 0.0722));
          c = mix(vec3(l), c, uSat);                       // насыщенность
          c = (c - 0.5) * uCon + 0.5;                      // контраст вокруг середины
          c += vec3(uWarm, uWarm * 0.35, -uWarm) * (0.35 + 0.65 * l); // тёплый сдвиг, сильнее в светах
          vec2 q = vUv - 0.5; q.x *= uAspect;
          c *= 1.0 - uVig * smoothstep(0.35, 0.95, length(q) * 1.25);   // виньетка
          float n = hash(vUv * 1024.0 + floor(uTime * 60.0)) - 0.5;   // зерно: детерминированно от кадра
          c += n * uGrain;
          gl_FragColor = vec4(clamp(c, 0.0, 1.0), 1.0);
        }`,
    });
    composer.addPass(gradePass);
  }

  const render = (t = 0) => {
    if (gradePass) gradePass.uniforms.uTime.value = t;
    composer.render();
  };
  return { THREE, renderer, scene, camera, composer, bloomPass, gradePass, pmrem, width, height, render };
}

/** HDRI с Poly Haven как заполняющий свет и отражения (не как видимое небо). rotationY крутит отражения. */
export async function loadEnvHDR(stage, url, { intensity = 0.4, rotationY = 0 } = {}) {
  const hdr = await new RGBELoader().loadAsync(url);
  hdr.mapping = THREE.EquirectangularReflectionMapping;
  stage.scene.environment = stage.pmrem.fromEquirectangular(hdr).texture;
  stage.scene.environmentIntensity = intensity;
  if ('environmentRotation' in stage.scene) stage.scene.environmentRotation.y = rotationY;
  hdr.dispose();
}

/**
 * Загружает glTF (Poly Haven, Kenney, KayKit…) и ставит его на пол: основание y=0, центр по x/z.
 * height — высота в метрах (настоящий масштаб предмета), либо width. Тени включаются на всех мешах.
 */
export async function loadModel(url, { height, width, castShadow = true, receiveShadow = true } = {}) {
  const gltf = await new GLTFLoader().loadAsync(url);
  const obj = gltf.scene;
  obj.traverse((o) => {
    if (o.isMesh) {
      o.castShadow = castShadow; o.receiveShadow = receiveShadow;
      const mats = Array.isArray(o.material) ? o.material : [o.material];
      for (const m of mats) if (m && m.map) m.map.anisotropy = 8;
    }
  });
  const box = new THREE.Box3().setFromObject(obj);
  const size = box.getSize(new THREE.Vector3());
  const center = box.getCenter(new THREE.Vector3());
  const k = height ? height / size.y : width ? width / Math.max(size.x, size.z) : 1;
  obj.scale.setScalar(k);
  obj.position.set(-center.x * k, -box.min.y * k, -center.z * k);
  const wrap = new THREE.Group();
  wrap.add(obj);
  wrap.userData.size = size.multiplyScalar(k);
  wrap.userData.animations = gltf.animations;
  return wrap;
}

/** Мягкий круглый спрайт (для пыли и бликов) без файлов. */
export function softSprite(size = 64) {
  const c = document.createElement('canvas');
  c.width = c.height = size;
  const g = c.getContext('2d');
  const r = size / 2, gr = g.createRadialGradient(r, r, 0, r, r, r);
  gr.addColorStop(0, 'rgba(255,255,255,1)'); gr.addColorStop(0.35, 'rgba(255,255,255,.4)'); gr.addColorStop(1, 'rgba(255,255,255,0)');
  g.fillStyle = gr; g.fillRect(0, 0, size, size);
  return new THREE.CanvasTexture(c);
}

/**
 * Пылинки в объёме box=[x0,x1,y0,y1,z0,z1]. Возвращает Points с методом .at(t): медленный дрейф, чистая функция t.
 * insideBeam(p) — необязательная функция яркости 0..1 (например, внутри солнечного луча пыль видна, вне — нет).
 */
export function dust({ count = 600, box = [-2, 2, 0, 2.5, -2, 2], seed = 7, color = 0xffe2b0, size = 0.012, opacity = 0.9, insideBeam = null } = {}) {
  const rand = rng(seed);
  const base = new Float32Array(count * 3), ph = new Float32Array(count), pos = new Float32Array(count * 3), col = new Float32Array(count * 3);
  for (let i = 0; i < count; i++) {
    base.set([box[0] + rand() * (box[1] - box[0]), box[2] + rand() * (box[3] - box[2]), box[4] + rand() * (box[5] - box[4])], i * 3);
    ph[i] = rand() * 100;
  }
  const geo = new THREE.BufferGeometry();
  geo.setAttribute('position', new THREE.BufferAttribute(pos, 3));
  geo.setAttribute('color', new THREE.BufferAttribute(col, 3));
  const c = new THREE.Color(color);
  const pts = new THREE.Points(geo, new THREE.PointsMaterial({
    size, map: softSprite(), vertexColors: true, transparent: true, opacity, depthWrite: false, blending: THREE.AdditiveBlending, sizeAttenuation: true,
  }));
  pts.at = (t) => {
    for (let i = 0; i < count; i++) {
      const p = ph[i];
      const x = base[i * 3] + Math.sin(t * 0.21 + p) * 0.05 + t * 0.006;
      const y = base[i * 3 + 1] + Math.sin(t * 0.13 + p * 1.7) * 0.06 - t * 0.004;
      const z = base[i * 3 + 2] + Math.cos(t * 0.17 + p * 0.6) * 0.05;
      pos.set([x, y, z], i * 3);
      const k = insideBeam ? insideBeam(x, y, z) : 1;
      const tw = 0.6 + 0.4 * Math.sin(t * 1.3 + p * 3.1); // мерцание пылинки, поворачивающейся к свету
      col.set([c.r * k * tw, c.g * k * tw, c.b * k * tw], i * 3);
    }
    geo.attributes.position.needsUpdate = true;
    geo.attributes.color.needsUpdate = true;
  };
  pts.at(0);
  return pts;
}

/**
 * Стена с оконным проёмом и переплётом. Возвращает Group; солнце, светящее сквозь проём, само даст пятна света
 * и тени рамы на столе и полу (shadow map). Размеры в метрах, стена в плоскости XY, толщина по Z.
 */
export function windowWall({ width = 6, height = 3.2, thickness = 0.18, hole = { x: 0, y: 1.55, w: 1.6, h: 1.5 }, cols = 2, rows = 2, bar = 0.05, wallColor = 0xd9c8b0, frameColor = 0xf1e9dc } = {}) {
  const g = new THREE.Group();
  const s = new THREE.Shape();
  s.moveTo(-width / 2, 0); s.lineTo(width / 2, 0); s.lineTo(width / 2, height); s.lineTo(-width / 2, height); s.lineTo(-width / 2, 0);
  const hp = new THREE.Path();
  hp.moveTo(hole.x - hole.w / 2, hole.y - hole.h / 2); hp.lineTo(hole.x + hole.w / 2, hole.y - hole.h / 2);
  hp.lineTo(hole.x + hole.w / 2, hole.y + hole.h / 2); hp.lineTo(hole.x - hole.w / 2, hole.y + hole.h / 2);
  s.holes.push(hp);
  const wall = new THREE.Mesh(new THREE.ExtrudeGeometry(s, { depth: thickness, bevelEnabled: false }),
    new THREE.MeshStandardMaterial({ color: wallColor, roughness: 0.92 }));
  wall.position.z = -thickness / 2;
  wall.castShadow = wall.receiveShadow = true;
  g.add(wall);
  const fm = new THREE.MeshStandardMaterial({ color: frameColor, roughness: 0.6 });
  const addBar = (w, h, x, y) => {
    const m = new THREE.Mesh(new THREE.BoxGeometry(w, h, thickness * 0.6), fm);
    m.position.set(x, y, 0); m.castShadow = m.receiveShadow = true; g.add(m);
  };
  const x0 = hole.x - hole.w / 2, y0 = hole.y - hole.h / 2;
  addBar(hole.w + bar, bar, hole.x, y0); addBar(hole.w + bar, bar, hole.x, y0 + hole.h);
  addBar(bar, hole.h, x0, hole.y); addBar(bar, hole.h, x0 + hole.w, hole.y);
  for (let i = 1; i < cols; i++) addBar(bar * 0.7, hole.h, x0 + (hole.w * i) / cols, hole.y);
  for (let j = 1; j < rows; j++) addBar(hole.w, bar * 0.7, hole.x, y0 + (hole.h * j) / rows);
  // подоконник
  const sill = new THREE.Mesh(new THREE.BoxGeometry(hole.w + 0.25, 0.05, thickness + 0.16), fm);
  sill.position.set(hole.x, y0 - 0.025, 0.08); sill.castShadow = sill.receiveShadow = true; g.add(sill);
  g.userData.hole = hole;
  return g;
}

/**
 * Видимый солнечный луч (объёмный свет) от окна по направлению солнца: аддитивная призма с мягкими краями.
 * from — центр проёма в мире, dir — направление света (куда светит солнце), length — длина луча.
 */
export function lightShaft({ from, dir, w = 1.4, h = 1.3, length = 5, color = 0xffd9a0, intensity = 0.22 }) {
  // Текстура луча: яркость = (затухание вдоль) × (мягкий колокол поперёк). Никаких жёстких краёв у плоскости.
  const c = document.createElement('canvas');
  c.width = 64; c.height = 256;
  const g = c.getContext('2d');
  const img = g.createImageData(64, 256);
  for (let y = 0; y < 256; y++) {
    const v = y / 255, along = Math.pow(1 - v, 1.6) * Math.min(1, v * 12); // мягко у окна и к концу
    for (let x = 0; x < 64; x++) {
      const u = (x + 0.5) / 64, across = Math.pow(Math.sin(Math.PI * u), 2.2);
      const a = Math.round(255 * along * across), i = (y * 64 + x) * 4;
      img.data[i] = img.data[i + 1] = img.data[i + 2] = a; img.data[i + 3] = 255;
    }
  }
  g.putImageData(img, 0, 0);
  const tex = new THREE.CanvasTexture(c);
  const mat = new THREE.MeshBasicMaterial({
    map: tex, color: new THREE.Color(color).multiplyScalar(intensity), transparent: true, depthWrite: false, toneMapped: true,
    blending: THREE.AdditiveBlending, side: THREE.DoubleSide, fog: false,
  });
  const grp = new THREE.Group();
  const d = new THREE.Vector3(...dir).normalize();
  // две скрещённые плоскости + две по краям дают объём с любой стороны
  for (const [rot, off] of [[0, 0], [Math.PI / 2, 0], [0, 0.35], [0, -0.35]]) {
    const pl = new THREE.Mesh(new THREE.PlaneGeometry(rot ? h : w, length), mat);
    pl.rotation.y = rot;
    pl.position.set(rot ? 0 : 0, -length / 2, off * h);
    const holder = new THREE.Group();
    holder.add(pl);
    grp.add(holder);
  }
  grp.position.set(...from);
  grp.quaternion.setFromUnitVectors(new THREE.Vector3(0, -1, 0), d);
  grp.renderOrder = 10;
  grp.material = mat;
  return grp;
}

/** Мягкая контактная тень под предметом (дешевле shadow map, без лесенки). */
export function contactShadow(size = 1, opacity = 0.45) {
  const c = document.createElement('canvas');
  c.width = c.height = 128;
  const g = c.getContext('2d'), gr = g.createRadialGradient(64, 64, 0, 64, 64, 64);
  gr.addColorStop(0, `rgba(0,0,0,${opacity})`); gr.addColorStop(1, 'rgba(0,0,0,0)');
  g.fillStyle = gr; g.fillRect(0, 0, 128, 128);
  const m = new THREE.Mesh(new THREE.PlaneGeometry(size, size), new THREE.MeshBasicMaterial({ map: new THREE.CanvasTexture(c), transparent: true, depthWrite: false }));
  m.rotation.x = -Math.PI / 2;
  m.position.y = 0.002;
  return m;
}

/** Солнце: направленный свет с тенью. dir — куда светит. Тень покрывает квадрат area×area вокруг target. */
export function sun({ color = 0xffd29a, intensity = 3, dir = [-0.35, -0.5, 0.8], target = [0, 0.8, 0], area = 4, mapSize = 2048 } = {}) {
  const l = new THREE.DirectionalLight(color, intensity);
  const d = new THREE.Vector3(...dir).normalize();
  l.target.position.set(...target);
  l.position.copy(l.target.position).addScaledVector(d, -20);
  l.castShadow = true;
  l.shadow.mapSize.set(mapSize, mapSize);
  Object.assign(l.shadow.camera, { left: -area, right: area, top: area, bottom: -area, near: 1, far: 40 });
  l.shadow.bias = -0.0004;
  l.shadow.normalBias = 0.02;
  l.shadow.radius = 3;
  return l;
}

/**
 * Камера по ключам: позиция и точка взгляда — отдельно (как в Blender: dolly + aim target).
 * shot = { pos: [[t,[x,y,z]],...], look: [[t,[x,y,z]],...], fov: [[t,deg],...] }, ease — одна функция на весь пролёт.
 */
export function cameraAt(camera, shot, t, keys, ease) {
  camera.position.set(...keys(shot.pos, t, ease));
  if (shot.fov) { camera.fov = keys(shot.fov, t, ease); camera.updateProjectionMatrix(); }
  camera.lookAt(...keys(shot.look, t, ease));
  if (shot.roll) camera.rotateZ(keys(shot.roll, t, ease));
}

/**
 * Подключает сцену к HyperFrames. В index.html классический скрипт уже создал window.__scene3d
 * (часы GSAP + обещание buildReady). Здесь отдаём функцию кадра и снимаем ожидание.
 */
export function connect({ update, render }) {
  const host = window.__scene3d;
  host.render = (t) => { update(t); render(t); };
  host.render(host.clock.t);
  host.ready();
}
