// Motion Styles · Low-Poly 3D · набор для мультиков.
// Всё гранёное (flatShading), всё — чистая функция времени t: один и тот же t всегда даёт один и тот же кадр.
// Персонажи: makeHuman (человек), makeMascot (коробка-маскот), makeRobot (робот с лицом на экране).
// У каждого персонажа одинаковое управление: ch.pose({ talk, blink, look, emo, armL, armR, hop, lean, turn }).
import * as THREE from 'three';
export { THREE };

// ───────── Материалы и грани ─────────
export const hash3 = (x, y, z) => { const s = Math.sin(x * 127.1 + y * 311.7 + z * 74.7) * 43758.5453; return s - Math.floor(s); };
export const mat = (color, o = {}) => new THREE.MeshStandardMaterial({ color, roughness: 0.88, metalness: 0, flatShading: true, ...o });
export const glow = (color, k = 1) => new THREE.MeshBasicMaterial({ color: new THREE.Color(color).multiplyScalar(k) });
export const shade = (m) => { m.traverse(o => { if (o.isMesh) { o.castShadow = true; o.receiveShadow = true; } }); return m; };
export const mesh = (geo, m) => shade(new THREE.Mesh(geo, m));

// Коробка со срезанными рёбрами: главный «кирпич» стиля. e — ширина фаски.
export function chamferGeo(w, h, d, e) {
  const a = w / 2, b = h / 2, c = d / 2;
  const P = (sx, sy, sz, k) => k === 0 ? [sx * a, sy * (b - e), sz * (c - e)] : k === 1 ? [sx * (a - e), sy * b, sz * (c - e)] : [sx * (a - e), sy * (b - e), sz * c];
  const out = [];
  const tri = (p, q, r) => { const u = [q[0] - p[0], q[1] - p[1], q[2] - p[2]], v = [r[0] - p[0], r[1] - p[1], r[2] - p[2]];
    const n = [u[1] * v[2] - u[2] * v[1], u[2] * v[0] - u[0] * v[2], u[0] * v[1] - u[1] * v[0]];
    if (n[0] * (p[0] + q[0] + r[0]) + n[1] * (p[1] + q[1] + r[1]) + n[2] * (p[2] + q[2] + r[2]) < 0) out.push(...p, ...r, ...q); else out.push(...p, ...q, ...r); };
  const quad = (p, q, r, s) => { tri(p, q, r); tri(p, r, s); };
  const S = [1, -1];
  for (const s of S) {
    quad(P(s, 1, 1, 0), P(s, 1, -1, 0), P(s, -1, -1, 0), P(s, -1, 1, 0));
    quad(P(1, s, 1, 1), P(1, s, -1, 1), P(-1, s, -1, 1), P(-1, s, 1, 1));
    quad(P(1, 1, s, 2), P(1, -1, s, 2), P(-1, -1, s, 2), P(-1, 1, s, 2));
  }
  for (const sx of S) for (const sy of S) quad(P(sx, sy, 1, 0), P(sx, sy, -1, 0), P(sx, sy, -1, 1), P(sx, sy, 1, 1));
  for (const sx of S) for (const sz of S) quad(P(sx, 1, sz, 0), P(sx, -1, sz, 0), P(sx, -1, sz, 2), P(sx, 1, sz, 2));
  for (const sy of S) for (const sz of S) quad(P(1, sy, sz, 1), P(-1, sy, sz, 1), P(-1, sy, sz, 2), P(1, sy, sz, 2));
  for (const sx of S) for (const sy of S) for (const sz of S) tri(P(sx, sy, sz, 0), P(sx, sy, sz, 1), P(sx, sy, sz, 2));
  const g = new THREE.BufferGeometry(); g.setAttribute('position', new THREE.Float32BufferAttribute(out, 3)); g.computeVertexNormals(); return g;
}
export const box = (w, h, d, m) => mesh(new THREE.BoxGeometry(w, h, d), m);
export const cbox = (w, h, d, e, m) => mesh(chamferGeo(w, h, d, e), m);
// «Рубленая» неровность: каждая вершина чуть сдвинута, одинаково при каждом запуске.
export function facet(geo, amt = 0.06) {
  const p = geo.attributes.position;
  for (let i = 0; i < p.count; i++) { const x = p.getX(i), y = p.getY(i), z = p.getZ(i);
    const k = 1 + (hash3(Math.round(x * 1e3), Math.round(y * 1e3), Math.round(z * 1e3)) - 0.5) * amt; p.setXYZ(i, x * k, y * k, z * k); }
  geo.computeVertexNormals(); return geo;
}
export const gem = (r, m, detail = 0) => mesh(facet(new THREE.IcosahedronGeometry(r, detail), 0.05), m);
export const prism = (rTop, rBot, h, sides, m) => mesh(new THREE.CylinderGeometry(rTop, rBot, h, sides), m);

// Оболочка из граней геометрии, обрезанная ровно по линии f(x,y,z) >= 0 (координаты делятся на R).
// Так делаются волосы, борода, шапка, маска: они лежат прямо на гранях головы.
export function clipShell(geo, R, f, k, m) {
  const p = geo.attributes.position, out = [];
  const val = v => f(v.x / R, v.y / R, v.z / R);
  for (let i = 0; i < p.count; i += 3) {
    const vs = [0, 1, 2].map(j => new THREE.Vector3(p.getX(i + j), p.getY(i + j), p.getZ(i + j)));
    const poly = [];
    for (let j = 0; j < 3; j++) { const A = vs[j], B = vs[(j + 1) % 3], fa = val(A), fb = val(B);
      if (fa >= 0) poly.push(A);
      if ((fa >= 0) !== (fb >= 0)) poly.push(A.clone().lerp(B, fa / (fa - fb))); }
    for (let j = 1; j + 1 < poly.length; j++) for (const v of [poly[0], poly[j], poly[j + 1]]) out.push(v.x * k, v.y * k, v.z * k);
  }
  const g = new THREE.BufferGeometry(); g.setAttribute('position', new THREE.Float32BufferAttribute(out, 3)); g.computeVertexNormals();
  return mesh(g, m);
}
const rc = new THREE.Raycaster();
// где передняя поверхность меша в точке (x, y): чтобы глаза, нос и рот садились точно на лицо
export function surfZ(m, x, y) { const t = new THREE.Mesh(m.geometry, m.material);
  rc.set(new THREE.Vector3(x, y, 2), new THREE.Vector3(0, 0, -1)); const h = rc.intersectObject(t); return h.length ? h[0].point.z : 0; }

// ───────── Время ─────────
export const clamp01 = x => Math.max(0, Math.min(1, x));
export const lerp = (a, b, k) => a + (b - a) * k;
export const smooth = x => { x = clamp01(x); return x * x * (3 - 2 * x); };
export const win = (t, a, b, fade = 0.2) => smooth((t - a) / fade) * (1 - smooth((t - b) / fade));   // 0→1→0 на отрезке [a, b]
// Моргание: короткое (0,14 с), раз в 2,6–4 с, у каждого персонажа своё (seed). 1 — глаз закрыт.
export function blinkAt(t, seed = 1) {
  let s = 0.6 + hash3(seed, 0, 0) * 1.5;
  for (let i = 0; i < 400 && s < t + 1; i++) { const d = t - s; if (d >= 0 && d < 0.14) return Math.sin(d / 0.14 * Math.PI); s += 2.6 + hash3(seed, i, 7) * 1.4; }
  return 0;
}
// Прыжок: присед → полёт → приземление с отскоком. Возвращает { y, squash }.
export function hopAt(t, at, h = 0.12, air = 0.42) {
  const d = t - at; if (d < -0.12 || d > air + 0.2) return { y: 0, squash: 1 };
  if (d < 0) return { y: 0, squash: 1 - 0.12 * Math.sin((d + 0.12) / 0.12 * Math.PI / 2) };
  if (d < air) { const k = d / air; return { y: 4 * h * k * (1 - k), squash: 1 + 0.08 * Math.sin(k * Math.PI) }; }
  const k = (d - air) / 0.2; return { y: 0, squash: 1 - 0.1 * Math.sin(k * Math.PI) * (1 - k) };
}

// ───────── Голос: открытие рта по громкости ─────────
// window.VOICE[id] = { env: [0..1 на каждый кадр 60 к/с], words: [{t,s,e}] } — пишет build.py.
export function talk(id, at, t) {
  const v = (window.VOICE || {})[id]; if (!v) return 0;
  const e = i => (i >= 0 && i < v.env.length ? v.env[i] : 0), i = Math.round((t - at) * 60);
  return clamp01(((e(i - 1) + 2 * e(i) + e(i + 1)) / 4) * 1.25);
}
// Сколько говорит персонаж в момент t по всем его репликам: LINES = [{ id, who, at }]
export const talkOf = (who, lines, t) => Math.max(0, ...lines.filter(l => l.who === who).map(l => talk(l.id, l.at, t)));

// ───────── Эмоции: одна таблица на всех ─────────
// brow: подъём бровей, tilt: наклон (− злой, + грустный), eye: высота глаз, mouth: форма рта (smile > 0, frown < 0)
export const EMO = {
  neutral:   { brow: 0,     tilt: 0,     eye: 1,    mouth: 0 },
  happy:     { brow: 0.25,  tilt: 0,     eye: 0.55, mouth: 1 },
  sad:       { brow: 0.1,   tilt: 0.35,  eye: 0.8,  mouth: -1 },
  angry:     { brow: -0.45, tilt: -0.45, eye: 0.75, mouth: -0.6 },
  surprised: { brow: 0.8,   tilt: 0,     eye: 1.25, mouth: 0.2 },
  tired:     { brow: -0.15, tilt: 0.15,  eye: 0.45, mouth: -0.3 },
  sly:       { brow: -0.1,  tilt: -0.15, eye: 0.6,  mouth: 0.6 },
};
// плавный переход между эмоциями: emo может быть именем или [имя, имя, k]
export function emoOf(e) { if (!e) return EMO.neutral; if (typeof e === 'string') return EMO[e] || EMO.neutral;
  const [a, b, k] = e, A = EMO[a], B = EMO[b]; const o = {}; for (const key in A) o[key] = lerp(A[key], B[key], k); return o; }

// Общее для всех персонажей: тело на пружине (прыжок, наклон, поворот).
function rig(root, body) {
  return (s) => {
    const h = s.hop || { y: 0, squash: 1 };
    body.position.y = (body.userData.y0 ?? (body.userData.y0 = body.position.y)) + h.y;
    body.scale.set(1 / Math.sqrt(h.squash), h.squash, 1 / Math.sqrt(h.squash));
    body.rotation.z = s.lean || 0; body.rotation.x = s.bow || 0;
    if (s.turn !== undefined) root.rotation.y = s.turn;
  };
}

// Лохматая причёска героя мультика «Измена»: шапка из граней + рубленые куски сверху,
// волнистые пряди на затылке, чёлка с пробором и пряди, торчащие над ушами.
// Пример того, как из одной фигуры (клин из 4 граней) собирается сложная причёска.
function messyHair(head, headGeo, R, hairM, hair2M, seed = 17) {
  const HS = new THREE.Vector3(0.9 * R, 1.06 * R, 0.93 * R);
  // прядь: плоский клин, лежит вдоль головы и загибается наружу на кончике
  const chunk = (dir, len, wid, m, sweep, out = 0.15, lift = 1.0) => {
    const d = new THREE.Vector3(...dir).normalize();
    const geo = new THREE.ConeGeometry(wid, len, 4, 1); geo.translate(0, len / 2, 0);
    const c = mesh(geo, m);
    c.position.copy(d.clone().multiply(HS).multiplyScalar(lift));
    const sw = new THREE.Vector3(...sweep); sw.addScaledVector(d, -sw.dot(d)).normalize();
    c.quaternion.setFromUnitVectors(new THREE.Vector3(0, 1, 0), sw.addScaledVector(d, out).normalize());
    const n = d.clone().applyQuaternion(c.quaternion.clone().invert());
    c.scale.set(1 - 0.55 * Math.abs(n.x), 1, 1 - 0.55 * Math.abs(n.z));
    head.add(c); return c; };
  let s = seed; const r = () => { s = (s * 9301 + 49297) % 233280; return s / 233280; };
  const pick = () => r() < 0.5 ? hairM : hair2M;
  // объём сверху
  for (const [x, y, z, k] of [[-0.35, 0.85, 0.15, 1], [0.3, 0.88, 0.05, 1.05], [0, 0.95, -0.35, 1.1], [-0.55, 0.6, -0.45, 0.9], [0.55, 0.6, -0.4, 0.9], [0.05, 0.75, 0.42, 0.85]]) {
    const b = mesh(new THREE.DodecahedronGeometry(0.055 * k, 0), pick());
    b.position.copy(new THREE.Vector3(x, y, z).normalize().multiply(HS).multiplyScalar(1.02)); b.scale.set(1.15, 0.62, 1.05);
    b.lookAt(b.position.clone().multiplyScalar(3)); b.rotateZ(r() * 3); head.add(b); }
  // затылок: пряди вниз, кончики наружу
  for (let i = 0; i < 18; i++) { const ang = Math.PI * (0.32 + 1.36 * i / 17) + (r() - 0.5) * 0.12;
    const x = Math.sin(ang + Math.PI / 2), z = Math.cos(ang + Math.PI / 2);
    if (z > -0.2) continue;
    chunk([x, 0.25 + r() * 0.25, z], 0.08 + r() * 0.025, 0.034 + r() * 0.01, pick(), [x * 0.2, -1, z * 0.2], 0.16, 1.03); }
  // чёлка: от лба вверх и в стороны, пробор слева
  for (const [x, sx, l, w] of [[-0.5, -1, 0.075, 0.042], [-0.28, -0.7, 0.085, 0.046], [-0.05, 0.6, 0.09, 0.048], [0.2, 0.9, 0.09, 0.046], [0.45, 1, 0.08, 0.042], [0.65, 1, 0.07, 0.036]])
    chunk([x, 0.7, 0.62], l, w, x < -0.1 ? hair2M : hairM, [sx * 0.8, 1, -0.3], 0.06, 1.02);
  // бока: пряди торчат в стороны над ушами и за ними
  for (const sx of [-1, 1]) for (const [y, z, l, w, dy, dz] of [
      [0.42, 0.02, 0.07, 0.042, 0.2, 0.1], [0.36, -0.28, 0.075, 0.044, 0.0, -0.4], [0.28, -0.55, 0.07, 0.042, -0.3, -0.7],
      [0.2, 0.12, 0.065, 0.04, -0.6, 0.15], [0.12, -0.15, 0.075, 0.044, -0.7, -0.3], [0.05, -0.42, 0.075, 0.042, -0.8, -0.5],
      [-0.08, -0.3, 0.065, 0.038, -1, -0.3], [-0.12, -0.58, 0.065, 0.036, -1, -0.5]])
    chunk([sx * 0.9, y, z], l + r() * 0.01, w, pick(), [sx * 0.35, dy, dz], 0.42 + r() * 0.15, 0.99).rotateY(r() * 1.2);
}

// Готовый герой мультика «Измена» (автор плагина в low-poly): makeHuman({ ...YA, seated: true }).
export const YA = { skin: 0xe3a985, shirt: 0x1f1f23, hair: 0x6e4128, hair2: 0x5a321d, hairStyle: 'messy', beard: 'jaw', beardColor: 0x4a2d1c, seed: 17 };

// ───────── Человек ─────────
// o: { skin, shirt, pants, hair, hair2, hairStyle: 'short'|'sides'|'long'|'bun'|'bald'|'messy', beard: 'none'|'u'|'jaw'|'full'|'stubble',
//      beardColor, eyes: 0x24160f, height: 1, seated: false, glasses: false, seed }
export function makeHuman(o = {}) {
  o = { skin: 0xe3a985, shirt: 0x2b4c7e, pants: 0x2a2a30, hair: 0x4a2d1c, hairStyle: 'short', beard: 'none', eyes: 0x24160f,
        height: 1, seated: false, glasses: false, seed: 3, ...o };
  const skin = mat(o.skin), skin2 = mat(new THREE.Color(o.skin).multiplyScalar(0.9)), shirt = mat(o.shirt, { roughness: 0.95 });
  const hairM = mat(o.hair, { roughness: 0.9 }), beardM = mat(o.beardColor ?? o.hair, { roughness: 0.95 }), pants = mat(o.pants);
  const root = new THREE.Group(); root.scale.setScalar(o.height);
  const body = new THREE.Group(); root.add(body);
  const HIP = o.seated ? 0.42 : 0.52;
  // ноги
  const legs = [-1, 1].map(s => { const g = new THREE.Group(); g.position.set(s * 0.065, HIP, 0); body.add(g);
    const th = prism(0.05, 0.042, 0.26, 6, pants); th.position.y = -0.13; g.add(th);
    const knee = new THREE.Group(); knee.position.y = -0.26; g.add(knee);
    const sh = prism(0.04, 0.034, 0.24, 6, pants); sh.position.y = -0.12; knee.add(sh);
    const foot = cbox(0.07, 0.04, 0.12, 0.01, mat(0x1d1b1a)); foot.position.set(0, -0.25, 0.03); knee.add(foot);
    if (o.seated) { g.rotation.x = -Math.PI / 2; knee.rotation.x = Math.PI / 2; }
    return { g, knee }; });
  // туловище: семигранник, сплюснутый спереди назад
  const chest = new THREE.Group(); chest.position.y = HIP; body.add(chest);
  const tg = new THREE.CylinderGeometry(0.16, 0.13, 0.33, 7, 2); { const p = tg.attributes.position;
    for (let i = 0; i < p.count; i++) p.setZ(i, p.getZ(i) * 0.62); } facet(tg, 0.05);
  const torso = mesh(tg, shirt); torso.position.y = 0.165; chest.add(torso);
  const neck = new THREE.Group(); neck.position.y = 0.33; chest.add(neck);
  const nm = prism(0.043, 0.05, 0.09, 6, skin); nm.position.y = 0.035; neck.add(nm);
  // руки: плечо → локоть → кисть, у каждого сустава своя группа
  const arms = [-1, 1].map(s => { const sh = new THREE.Group(); sh.position.set(s * 0.17, 0.29, 0); chest.add(sh);
    const up = prism(0.045, 0.04, 0.22, 6, shirt); up.position.y = -0.11; sh.add(up);
    const el = new THREE.Group(); el.position.y = -0.22; sh.add(el);
    const lo = prism(0.036, 0.03, 0.2, 6, skin); lo.position.y = -0.1; el.add(lo);
    const hand = gem(0.036, skin); hand.scale.set(0.8, 1, 0.6); hand.position.y = -0.22; el.add(hand);
    sh.rotation.z = s * 0.12; return { sh, el, s }; });
  // голова: икосаэдр, вытянут, сужается к подбородку
  const R = 0.125, headGeo = new THREE.IcosahedronGeometry(1, 1);
  { const p = headGeo.attributes.position;
    for (let i = 0; i < p.count; i++) { let x = p.getX(i), y = p.getY(i), z = p.getZ(i);
      let sx = x * 0.9, sy = y * 1.06, sz = z * 0.93;
      if (y < 0) { sx *= 1 - 0.2 * -y; sz *= 1 - 0.06 * -y; }
      if (z > 0.35) sz = 0.35 + (sz - 0.35) * 0.7;
      p.setXYZ(i, sx * R, sy * R, sz * R); } facet(headGeo, 0.07); }
  const headG = new THREE.Group(); headG.position.y = 0.06; neck.add(headG);
  const head = new THREE.Group(); head.position.set(0, 0.105, 0.012); headG.add(head);
  const headM = mesh(headGeo, skin); head.add(headM);
  // волосы: одна функция-маска на каждую причёску
  const HAIR = {
    short: (x, y, z) => Math.min(y - 0.28 + 0.25 * Math.max(0, -z), 0.62 - z),
    sides: (x, y, z) => Math.max(Math.min(y - 0.3 + 0.3 * Math.max(0, -z), 0.55 - z), Math.min(Math.abs(x) - 0.72, y + 0.25, 0.25 - z)),
    long:  (x, y, z) => Math.max(Math.min(y - 0.25, 0.6 - z), Math.min(-z + 0.05, y + 0.95), Math.min(Math.abs(x) - 0.7, 0.3 - z, y + 0.6)),
    bun:   (x, y, z) => Math.min(y - 0.22 + 0.25 * Math.max(0, -z), 0.62 - z),
    bald:  () => -1,
    messy: (x, y, z) => ((y > 0.62 || (y > 0.42 && z < 0.55)) || (y > -0.15 && z < 0.15) || (z < -0.4 && y > -0.75)) ? 1 : -1,
  };
  const hairF = HAIR[o.hairStyle] || HAIR.short;
  if (o.hairStyle !== 'bald') head.add(clipShell(headGeo, R, hairF, o.hairStyle === 'messy' ? 1.075 : 1.06, hairM));
  if (o.hairStyle === 'bun') { const b = gem(0.05, hairM, 1); b.position.set(0, 0.12, -0.08); head.add(b); }
  if (o.hairStyle === 'messy') messyHair(head, headGeo, R, hairM, mat(o.hair2 ?? new THREE.Color(o.hair).multiplyScalar(0.8), { roughness: 0.9 }), o.seed);
  // борода: тоже маска по граням
  const BEARD = {
    u: (x, y, z) => Math.min(lerp(-0.66, -0.2, clamp01((Math.abs(x) - 0.14) / 0.68)) - y, (z + 0.12) * 1.2),
    full: (x, y, z) => Math.min(-0.22 - y + (Math.abs(x) < 0.3 ? 0.1 * (1 - Math.abs(x) / 0.3) : 0), (z + 0.1) * 1.2),
    stubble: (x, y, z) => Math.min(-0.5 - y, (z + 0.05) * 1.2),
    // тонкая полоса по челюсти без усов, как у героя «Измены»
    jaw: (x, y, z) => { const ax = Math.abs(x), top = ax < 0.14 ? -0.66 : ax < 0.3 ? lerp(-0.66, -0.58, (ax - 0.14) / 0.16) : lerp(-0.58, -0.2, Math.min(1, (ax - 0.3) / 0.52));
      return Math.min(top - y, (z + 0.12) * 1.2); },
  };
  if (BEARD[o.beard]) head.add(clipShell(headGeo, R, BEARD[o.beard], o.beard === 'stubble' ? 1.012 : o.beard === 'jaw' ? 1.026 : 1.03, beardM));
  // лицо: глаза с бликом, брови, нос-пирамидка, рот (тёмная щель + губа), уши
  const EY = 0.002, eyeM = new THREE.MeshStandardMaterial({ color: o.eyes, roughness: 0.22, flatShading: true }), white = new THREE.MeshBasicMaterial({ color: 0xffffff });
  const eyes = [-1, 1].map(s => { const g = new THREE.Group(); g.position.set(s * 0.045, EY, surfZ(headM, s * 0.045, EY) - 0.002); head.add(g);
    const e = new THREE.Mesh(new THREE.SphereGeometry(1, 10, 8), eyeM); e.scale.set(0.0175, 0.021, 0.008); g.add(e);
    const h = new THREE.Mesh(new THREE.CircleGeometry(0.0052, 8), white); h.position.set(-0.0055, 0.0068, 0.0082); g.add(h);
    const h2 = new THREE.Mesh(new THREE.CircleGeometry(0.0022, 6), white); h2.position.set(0.006, -0.006, 0.0078); g.add(h2);
    return g; });
  const brows = [-1, 1].map(s => { const b = cbox(0.04, 0.012, 0.014, 0.003, beardM);
    b.position.set(s * 0.044, EY + 0.032, surfZ(headM, s * 0.044, EY + 0.032) + 0.003); head.add(b); b.userData.y0 = b.position.y; return b; });
  const nose = mesh(new THREE.ConeGeometry(0.017, 0.032, 4), skin2); nose.rotation.set(Math.PI / 2, Math.PI / 4, 0);
  nose.position.set(0, -0.02, surfZ(headM, 0, -0.02) + 0.01); nose.scale.set(1, 1, 0.8); head.add(nose);
  const mouthG = new THREE.Group(); mouthG.position.set(0, -0.069, surfZ(headM, 0, -0.07) * (BEARD[o.beard] ? 1.03 : 1) + 0.002); head.add(mouthG);
  const mouth = new THREE.Mesh(chamferGeo(0.03, 0.007, 0.006, 0.0018), mat(0x3a1410, { roughness: 0.7 })); mouthG.add(mouth);
  const lip = new THREE.Mesh(chamferGeo(0.026, 0.004, 0.006, 0.0012), skin2); lip.position.y = -0.0055; mouthG.add(lip);
  for (const s of [-1, 1]) { const ear = gem(0.028, skin); ear.scale.set(0.45, 1, 0.75); ear.position.set(s * R * 0.9, 0, -0.01); head.add(ear); }
  if (o.glasses) { const gm = mat(0x151515, { roughness: 0.4 });
    for (const s of [-1, 1]) { const r = mesh(new THREE.TorusGeometry(0.024, 0.004, 4, 6), gm); r.position.set(s * 0.045, EY, surfZ(headM, s * 0.045, EY) + 0.008); head.add(r); }
    const br = box(0.03, 0.004, 0.004, gm); br.position.set(0, EY + 0.004, surfZ(headM, 0, EY) + 0.01); head.add(br); }
  shade(root);
  const base = rig(root, body);
  const pose = (s = {}) => {
    base(s);
    const e = emoOf(s.emo), bl = s.blink || 0, tk = s.talk || 0;
    for (const g of eyes) g.scale.y = Math.max(0.08, e.eye * (1 - bl));
    brows.forEach((b, i) => { const sgn = i ? 1 : -1; b.position.y = b.userData.y0 + e.brow * 0.012; b.rotation.z = sgn * e.tilt * 0.35; });
    mouth.scale.set(1 + 0.25 * e.mouth * (1 - tk), 0.6 + tk * 2.6, 1); mouthG.rotation.z = 0;
    lip.position.y = -0.0055 - tk * 0.007; mouthG.position.y = -0.069 + e.mouth * 0.002;
    const [yaw, pitch] = s.look || [0, 0]; headG.rotation.set(pitch + tk * 0.03, yaw, 0);
    // руки: armL/armR — подъём плеча в радианах (0 — опущена, 1.4 — вперёд, 2.6 — вверх), elbow — сгиб
    arms.forEach(a => { const v = a.s < 0 ? s.armL : s.armR; a.sh.rotation.x = -(v ?? 0); a.el.rotation.x = -(a.s < 0 ? s.elbowL ?? 0.25 : s.elbowR ?? 0.25); });
  };
  pose();
  return { root, body, head: headG, chest, arms, legs, pose, kind: 'human', face: head };
}

// ───────── Маскот-коробка ─────────
// o: { color, size: [w,h,d], legs: 4|2|0, arms: true, antenna: true, eyes: 'rect'|'round', mouth: true }
export function makeMascot(o = {}) {
  o = { color: 0xd97757, size: [0.26, 0.19, 0.21], legs: 4, arms: true, antenna: false, eyes: 'rect', mouth: true, seed: 5, ...o };
  const [W, H, D] = o.size, LEG = o.legs ? H * 0.45 : 0;
  const m = mat(o.color, { roughness: 0.92 }), dark = mat(new THREE.Color(o.color).multiplyScalar(0.6));
  const root = new THREE.Group(), body = new THREE.Group(); body.position.y = LEG; root.add(body);
  const b = cbox(W, H, D, W * 0.05, m); b.position.y = H / 2; body.add(b);
  const lx = W * 0.32, lz = D * 0.28, lw = W * 0.16;
  const legs = (o.legs === 4 ? [[-lx, lz], [lx, lz], [-lx, -lz], [lx, -lz]] : o.legs === 2 ? [[-lx, 0], [lx, 0]] : [])
    .map(([x, z]) => { const l = cbox(lw, LEG + 0.01, lw, lw * 0.1, m); l.position.set(x, (LEG + 0.01) / 2, z); root.add(l); return l; });
  const arms = o.arms ? [-1, 1].map(s => { const g = new THREE.Group(); g.position.set(s * W / 2, H * 0.42, 0); body.add(g);
    const a = cbox(W * 0.19, H * 0.3, D * 0.3, 0.004, m); a.position.set(s * W * 0.09, -H * 0.08, 0); g.add(a); return { g, s }; }) : [];
  if (o.antenna) { const a = prism(0.004, 0.005, H * 0.6, 5, mat(0x2a2522)); a.position.set(W * 0.05, H * 1.3, -D * 0.1); body.add(a);
    const tip = gem(0.012, glow(0xffd27a, 1.5)); tip.position.set(W * 0.05, H * 1.6, -D * 0.1); body.add(tip); }
  const eyeM = mat(0x1a110c, { roughness: 0.35 }), hi = new THREE.MeshBasicMaterial({ color: 0xd8cbc0 });
  const ex = W * 0.2, ey = H * 0.56, ez = D / 2 + 0.001;
  const eyes = [-1, 1].map(s => { const g = new THREE.Group(); g.position.set(s * ex, ey, ez); body.add(g);
    const e = o.eyes === 'round' ? new THREE.Mesh(new THREE.CircleGeometry(W * 0.06, 8), eyeM) : new THREE.Mesh(new THREE.BoxGeometry(W * 0.1, H * 0.27, 0.004), eyeM);
    g.add(e); const h = new THREE.Mesh(new THREE.PlaneGeometry(W * 0.025, H * 0.05), hi); h.position.set(-W * 0.018, H * 0.08, 0.003); g.add(h); return g; });
  const brows = [-1, 1].map(s => { const br = cbox(W * 0.17, H * 0.065, 0.006, 0.002, dark); br.position.set(s * ex, ey + H * 0.23, ez + 0.002); br.userData.y0 = br.position.y; body.add(br); return br; });
  let mouth = null; if (o.mouth) { mouth = new THREE.Mesh(chamferGeo(W * 0.16, H * 0.06, 0.006, 0.002), mat(0x2a120c)); mouth.position.set(0, H * 0.24, ez + 0.001); body.add(mouth); }
  shade(root);
  const base = rig(root, body);
  const pose = (s = {}) => {
    base(s); const e = emoOf(s.emo), bl = s.blink || 0, tk = s.talk || 0;
    for (const g of eyes) g.scale.y = Math.max(0.08, e.eye * (1 - bl));
    brows.forEach((br, i) => { br.position.y = br.userData.y0 + e.brow * H * 0.1; br.rotation.z = (i ? 1 : -1) * e.tilt * 0.4; });
    if (mouth) { mouth.visible = tk > 0.04 || Math.abs(e.mouth) > 0.3; mouth.scale.set(1 + 0.3 * e.mouth, 0.5 + tk * 1.6, 1); }
    const [yaw, pitch] = s.look || [0, 0]; body.rotation.y = yaw * 0.6; if (!s.bow) body.rotation.x = pitch * 0.4;
    arms.forEach(a => { a.g.rotation.z = a.s * ((a.s < 0 ? s.armL : s.armR) ?? 0) * 0.9; });
  };
  pose();
  const face = new THREE.Object3D(); face.position.set(0, H * 0.5, D / 2); body.add(face);
  return { root, body, arms, legs, pose, kind: 'mascot', face };
}

// ───────── Робот: голова-экран со светящимся лицом ─────────
// Лицо нарисовано на холсте, поэтому эмоция и рот меняются как угодно. o: { body, face: цвет свечения, label: 'BOT' }
export function makeRobot(o = {}) {
  o = { body: 0xf1efe9, accent: 0x5ff2d2, face: 0x5ff2d2, label: '', size: 1, ...o };
  const m = mat(o.body, { roughness: 0.55 }), acc = mat(o.accent, { roughness: 0.5 }), dk = mat(0x23252b, { roughness: 0.5 });
  const root = new THREE.Group(); root.scale.setScalar(o.size); const body = new THREE.Group(); body.position.y = 0.06; root.add(body);
  for (const s of [-1, 1]) { const l = cbox(0.035, 0.07, 0.04, 0.006, dk); l.position.set(s * 0.04, 0.035, 0); root.add(l); }
  const torso = cbox(0.14, 0.12, 0.1, 0.014, m); torso.position.y = 0.06; body.add(torso);
  const arms = [-1, 1].map(s => { const g = new THREE.Group(); g.position.set(s * 0.078, 0.1, 0); body.add(g);
    const a = cbox(0.03, 0.08, 0.03, 0.005, m); a.position.y = -0.04; g.add(a); const h = gem(0.018, dk); h.position.y = -0.085; g.add(h); return { g, s }; });
  const headG = new THREE.Group(); headG.position.y = 0.13; body.add(headG);
  const hd = cbox(0.2, 0.15, 0.13, 0.016, m); hd.position.y = 0.075; headG.add(hd);
  for (const s of [-1, 1]) { const e = cbox(0.025, 0.05, 0.05, 0.006, acc); e.position.set(s * 0.108, 0.075, 0); headG.add(e); }
  const ant = prism(0.003, 0.004, 0.05, 5, dk); ant.position.set(0, 0.17, 0); headG.add(ant);
  const tip = gem(0.011, glow(o.face, 1.6)); tip.position.set(0, 0.198, 0); headG.add(tip);
  const visor = cbox(0.165, 0.11, 0.01, 0.006, mat(0x0e1116, { roughness: 0.25 })); visor.position.set(0, 0.075, 0.064); headG.add(visor);
  const cv = document.createElement('canvas'); cv.width = 330; cv.height = 220; const g = cv.getContext('2d');
  const tex = new THREE.CanvasTexture(cv); tex.colorSpace = THREE.SRGBColorSpace;
  const face = new THREE.Mesh(new THREE.PlaneGeometry(0.15, 0.1), new THREE.MeshBasicMaterial({ map: tex, transparent: true, color: new THREE.Color(1.4, 1.4, 1.4) }));
  face.position.set(0, 0.075, 0.0705); headG.add(face);
  if (o.label) { const lc = document.createElement('canvas'); lc.width = 512; lc.height = 192; const lg = lc.getContext('2d');
    lg.font = '900 128px Montserrat, sans-serif'; lg.textAlign = 'center'; lg.textBaseline = 'middle'; lg.fillStyle = '#' + new THREE.Color(o.accent).getHexString(); lg.fillText(o.label, 256, 100);
    const lt = new THREE.CanvasTexture(lc); lt.colorSpace = THREE.SRGBColorSpace;
    const lp = new THREE.Mesh(new THREE.PlaneGeometry(0.08, 0.03), new THREE.MeshBasicMaterial({ map: lt, transparent: true })); lp.position.set(0, 0.07, 0.051); body.add(lp); }
  const col = '#' + new THREE.Color(o.face).getHexString();
  const drawFace = (e, bl, tk) => {
    g.clearRect(0, 0, 330, 220); g.strokeStyle = col; g.fillStyle = col; g.lineWidth = 16; g.lineCap = 'round'; g.lineJoin = 'round';
    g.shadowColor = col; g.shadowBlur = 18;
    for (const s of [-1, 1]) { const x = 165 + s * 70, y = 88 - e.brow * 10;
      if (bl > 0.5 || e.eye < 0.6) { g.beginPath(); g.moveTo(x - 24, y + 6); g.quadraticCurveTo(x, y - 18 * (e.eye < 0.6 ? 1 : 0), x + 24, y + 6); g.stroke(); }
      else { g.beginPath(); g.ellipse(x, y, 16, 24 * Math.min(1.3, e.eye) * (1 - bl), 0, 0, 7); g.fill(); }
      g.beginPath(); g.moveTo(x - 24, y - 42 - e.brow * 14 + s * e.tilt * 14); g.lineTo(x + 24, y - 42 - e.brow * 14 - s * e.tilt * 14); g.lineWidth = 10; g.stroke(); g.lineWidth = 16; }
    g.beginPath();
    if (tk > 0.05) g.ellipse(165, 162, 30 + 10 * e.mouth, 8 + tk * 26, 0, 0, 7), g.fill();
    else { g.moveTo(120, 160 - e.mouth * 4); g.quadraticCurveTo(165, 160 + e.mouth * 28, 210, 160 - e.mouth * 4); g.stroke(); }
    tex.needsUpdate = true;
  };
  shade(root); face.castShadow = false;
  const base = rig(root, body);
  const pose = (s = {}) => {
    base(s); const e = emoOf(s.emo); drawFace(e, s.blink || 0, s.talk || 0);
    const [yaw, pitch] = s.look || [0, 0]; headG.rotation.set(pitch, yaw, 0);
    arms.forEach(a => { a.g.rotation.x = -((a.s < 0 ? s.armL : s.armR) ?? 0); });
    face.material.opacity = s.screenOff ? 0 : 1;
  };
  pose();
  return { root, body, head: headG, arms, pose, kind: 'robot', face };
}

// ───────── Мир ─────────
// Свет из трёх ламп: ключевой (тёплый, сбоку), заполняющий (холодный, слабый), контровой (сзади, отделяет от фона).
// MOODS — готовые настроения: время суток и настроение меняются только светом.
export const MOODS = {
  night: { key: [0xffb36b, 2.2], fill: [0x5b78c9, 0.5], rim: [0x8fb4ff, 1.6], amb: [0x1a1d2e, 0.6], bg: 0x0a0b12, sky: 'night' },
  day:   { key: [0xfff1d6, 2.6], fill: [0xbcd3ff, 0.9], rim: [0xffffff, 1.0], amb: [0xd7dce6, 0.9], bg: 0xcfd6e0, sky: 'day' },
  dawn:  { key: [0xffa878, 2.4], fill: [0x9c8bd1, 0.7], rim: [0xffd2a8, 1.4], amb: [0x4a3d4f, 0.8], bg: 0x2a2233, sky: 'dawn' },
  cozy:  { key: [0xffc27a, 2.4], fill: [0x7a6a9c, 0.6], rim: [0xffe2b0, 1.2], amb: [0x2a2220, 0.8], bg: 0x18120f, sky: 'night' },
};
export function lightRig(scene, { center = [0, 0.8, 0], spread = 1.6 } = {}) {
  const [cx, cy, cz] = center;
  const key = new THREE.DirectionalLight(0xffffff, 1); key.position.set(cx - spread, cy + spread * 1.2, cz + spread); key.target.position.set(cx, cy, cz);
  key.castShadow = true; key.shadow.mapSize.set(2048, 2048); const c = key.shadow.camera; c.left = c.bottom = -spread * 1.5; c.right = c.top = spread * 1.5; c.near = 0.1; c.far = spread * 6;
  key.shadow.bias = -0.0004; key.shadow.normalBias = 0.01;
  const fill = new THREE.DirectionalLight(0xffffff, 1); fill.position.set(cx + spread * 1.4, cy + spread * 0.4, cz + spread * 0.8);
  const rim = new THREE.DirectionalLight(0xffffff, 1); rim.position.set(cx + spread * 0.4, cy + spread, cz - spread * 1.6);
  const amb = new THREE.HemisphereLight(0xffffff, 0x222222, 1);
  for (const l of [key, key.target, fill, rim, amb]) scene.add(l);
  const set = (a, b = a, k = 0) => {   // плавный переход между настроениями
    const A = typeof a === 'string' ? MOODS[a] : a, B = typeof b === 'string' ? MOODS[b] : b;
    for (const [l, n] of [[key, 'key'], [fill, 'fill'], [rim, 'rim'], [amb, 'amb']]) { l.color.set(A[n][0]).lerp(new THREE.Color(B[n][0]), k); l.intensity = lerp(A[n][1], B[n][1], k); }
    if (scene.background?.isColor) scene.background.set(A.bg).lerp(new THREE.Color(B.bg), k);
  };
  return { key, fill, rim, amb, set };
}
// Небо за окном на холсте: night / day / dawn. Огни города — мягкие, «не в фокусе».
export function skyTexture(kind = 'night', seed = 5) {
  const c = document.createElement('canvas'); c.width = 1024; c.height = 820; const x = c.getContext('2d');
  const G = { night: ['#070b1a', '#141a36', '#3a2a3a'], day: ['#8fc0ef', '#cfe4f5', '#f3efe2'], dawn: ['#3b3a6e', '#d98a7a', '#ffd29a'] }[kind];
  const gr = x.createLinearGradient(0, 0, 0, c.height); G.forEach((col, i) => gr.addColorStop(i / 2, col)); x.fillStyle = gr; x.fillRect(0, 0, c.width, c.height);
  let s = seed; const r = () => { s = (s * 9301 + 49297) % 233280; return s / 233280; };
  for (let layer = 0; layer < 2; layer++) { let bx = -20;
    while (bx < c.width) { const bw = 60 + r() * 120, bh = (layer ? 260 : 380) + r() * 330, top = c.height - bh;
      x.fillStyle = kind === 'day' ? (layer ? '#7c8aa0' : '#a9b6c8') : kind === 'dawn' ? (layer ? '#2a2238' : '#4a3a55') : (layer ? '#05070e' : '#0b1020'); x.fillRect(bx, top, bw, bh);
      if (kind !== 'day') for (let wy = top + 14; wy < c.height - 10; wy += 22) for (let wx = bx + 8; wx < bx + bw - 10; wx += 18)
        if (r() < (layer ? 0.3 : 0.16) * (kind === 'dawn' ? 0.4 : 1)) { x.fillStyle = r() < 0.75 ? '#ffd08a' : '#a8c8ff'; x.fillRect(wx, wy, 8, 11); }
      bx += bw + 4 + r() * 18; } }
  const c2 = document.createElement('canvas'); c2.width = c.width; c2.height = c.height; const x2 = c2.getContext('2d');
  x2.filter = 'blur(8px)'; x2.drawImage(c, 0, 0); x2.filter = 'none'; x2.globalAlpha = 0.35; x2.drawImage(c, 0, 0);
  const t = new THREE.CanvasTexture(c2); t.colorSpace = THREE.SRGBColorSpace; return t;
}
// Комната-коробка: пол, задняя и боковая стена, окно. Возвращает { group, window: { set(kind) } }.
export function makeRoom(scene, { w = 4, d = 4, h = 2.6, wall = 0x6d5a4c, floor = 0x4a3a30, sky = 'night', windowAt = [0.4, 1.35], windowSize = [1.3, 1.0] } = {}) {
  const g = new THREE.Group(); scene.add(g);
  const fl = box(w, 0.04, d, mat(floor)); fl.position.y = -0.02; g.add(fl);
  const back = box(w, h, 0.06, mat(wall)); back.position.set(0, h / 2, -d / 2); g.add(back);
  const side = box(0.06, h, d, mat(new THREE.Color(wall).multiplyScalar(0.85))); side.position.set(-w / 2, h / 2, 0); g.add(side);
  const sk = { night: skyTexture('night'), day: skyTexture('day'), dawn: skyTexture('dawn') };
  const [ww, wh] = windowSize, glass = new THREE.Mesh(new THREE.PlaneGeometry(ww, wh), new THREE.MeshBasicMaterial({ map: sk[sky], color: new THREE.Color(1.4, 1.4, 1.4) }));
  glass.position.set(windowAt[0], windowAt[1], -d / 2 + 0.035); g.add(glass);
  const fm = mat(0x1b1715);
  for (const [fx, fy, fw, fh] of [[0, wh / 2, ww + 0.05, 0.05], [0, -wh / 2, ww + 0.05, 0.05], [-ww / 2, 0, 0.05, wh], [ww / 2, 0, 0.05, wh], [0, 0, 0.03, wh]]) {
    const f = box(fw, fh, 0.05, fm); f.position.set(windowAt[0] + fx, windowAt[1] + fy, -d / 2 + 0.05); g.add(f); }
  return { group: g, window: { set: k => { glass.material.map = sk[k]; glass.material.needsUpdate = true; } } };
}
// Стол на четырёх ножках. top — высота столешницы.
export function makeDesk(parent, { w = 1.3, d = 0.7, top = 0.75, color = 0x8a5a3a, pos = [0, 0, 0] } = {}) {
  const g = new THREE.Group(); g.position.set(...pos); parent.add(g); const m = mat(color);
  const t = cbox(w, 0.045, d, 0.008, m); t.position.y = top - 0.0225; g.add(t);
  for (const sx of [-1, 1]) for (const sz of [-1, 1]) { const l = box(0.05, top - 0.045, 0.05, mat(new THREE.Color(color).multiplyScalar(0.8))); l.position.set(sx * (w / 2 - 0.06), (top - 0.045) / 2, sz * (d / 2 - 0.06)); g.add(l); }
  return g;
}
// Ноутбук с живым экраном: рисуй в ctx (1400×900), потом screen.update().
export function makeLaptop(parent, { pos = [0, 0.75, 0], rotY = 0, w = 0.36 } = {}) {
  const g = new THREE.Group(); g.position.set(...pos); g.rotation.y = rotY; parent.add(g);
  const body = mat(0x9aa0a8, { roughness: 0.4, metalness: 0.3 });
  const base = cbox(w, 0.014, w * 0.68, 0.004, body); base.position.y = 0.007; g.add(base);
  const lid = new THREE.Group(); lid.position.set(0, 0.014, -w * 0.34); lid.rotation.x = -0.25; g.add(lid);
  const back = cbox(w, w * 0.64, 0.01, 0.003, body); back.position.y = w * 0.32; lid.add(back);
  const cv = document.createElement('canvas'); cv.width = 1400; cv.height = 900; const ctx = cv.getContext('2d');
  const tex = new THREE.CanvasTexture(cv); tex.colorSpace = THREE.SRGBColorSpace;
  const scr = new THREE.Mesh(new THREE.PlaneGeometry(w * 0.94, w * 0.6), new THREE.MeshBasicMaterial({ map: tex })); scr.position.set(0, w * 0.32, 0.0055); lid.add(scr);
  const glowL = new THREE.PointLight(0x9fc3ff, 0.6, 1.2); glowL.position.set(0, w * 0.3, 0.15); lid.add(glowL);
  shade(g); scr.castShadow = false;
  return { group: g, lid, ctx, update: () => { tex.needsUpdate = true; }, light: glowL, screenMesh: scr };
}
// Мягкое пятно тени под персонажем (дешевле настоящей тени и всегда читается).
export function blobShadow(parent, r = 0.12, opacity = 0.3) {
  const m = new THREE.Mesh(new THREE.CircleGeometry(r, 12), new THREE.MeshBasicMaterial({ color: 0, transparent: true, opacity, depthWrite: false }));
  m.rotation.x = -Math.PI / 2; parent.add(m); return m;
}

// ───────── Камера: список планов ─────────
// SHOTS = [{ at, pos:[x,y,z], look:[x,y,z], fov, push: 0.04 }]. Активен последний план с at <= t.
// push — медленный наезд за время плана (доля расстояния до точки взгляда): кадр не стоит мёртво.
export function camera(cam, SHOTS, END) {
  return (t) => {
    let i = 0; for (let j = 0; j < SHOTS.length; j++) if (SHOTS[j].at <= t) i = j;
    const S = SHOTS[i], t1 = SHOTS[i + 1]?.at ?? END, k = clamp01((t - S.at) / Math.max(0.01, t1 - S.at));
    const p = new THREE.Vector3(...S.pos), l = new THREE.Vector3(...S.look);
    if (S.to) p.lerp(new THREE.Vector3(...S.to), smooth(k));
    p.lerp(l, (S.push ?? 0.04) * k);
    cam.position.copy(p); cam.fov = S.fov ?? 40; cam.updateProjectionMatrix(); cam.lookAt(l);
    return i;
  };
}
// План «на персонажа»: камера смотрит в лицо с расстояния dist. side — смещение в сторону (−1…1).
export function shotOn(ch, { dist = 0.7, side = 0.25, up = 0.04, fov = 34 } = {}) {
  ch.root.updateMatrixWorld(true);
  const f = ch.face.getWorldPosition(new THREE.Vector3());
  const dir = new THREE.Vector3(side, 0, 1).normalize().applyQuaternion(ch.root.getWorldQuaternion(new THREE.Quaternion()));
  return { pos: f.clone().addScaledVector(dir, dist).add(new THREE.Vector3(0, up, 0)).toArray(), look: f.clone().add(new THREE.Vector3(0, -dist * 0.13, 0)).toArray(), fov };
}

// ───────── Субтитры по словам ─────────
// Фраза держится, пока звучит, по 2–4 слова. Цвет — класс по имени говорящего (CSS: #sub.<who>).
export function subtitles(el, LINES, { maxWords = 4, gap = 0.35 } = {}) {
  const chunks = [];
  for (const L of LINES) { const v = (window.VOICE || {})[L.id]; if (!v || !v.words?.length) continue;
    let cur = []; const flush = () => { if (cur.length) chunks.push({ who: L.who, s: cur[0].s + L.at, e: cur[cur.length - 1].e + L.at, words: cur.map(w => ({ ...w, s: w.s + L.at })), pre: L.pre || '' }); cur = []; };
    v.words.forEach((w, i) => { cur.push(w); const end = /[.!?…,]$/.test(w.t) || cur.length >= maxWords || (v.words[i + 1] && v.words[i + 1].s - w.e > gap); if (end) flush(); }); flush(); }
  let last = '';
  return (t) => {
    const c = chunks.find(c => t >= c.s - 0.05 && t < c.e + 0.25);
    const html = c ? (c.pre ? `<i>${c.pre}</i> ` : '') + c.words.filter(w => w.s <= t + 0.02).map(w => w.t).join(' ') : '';
    const key = (c ? c.who : '') + html; if (key !== last) { el.className = c ? c.who : ''; el.innerHTML = html; last = key; }
    el.style.opacity = c ? 1 : 0;
  };
}
