// Стартовая сцена Low-Poly 3D: ночь, стол, ноутбук и три персонажа — человек, маскот-коробка и робот.
// build.py кладёт этот файл в папку ролика как scenes.js. Меняй всё: персонажей, место, кадры, события.
// Функция получает набор (lowpoly.js), сцену и камеру и возвращает update(t) — кадр в момент t.
export default function setup({ THREE, scene, cam, ui, LINES, END, YA, makeHuman, makeMascot, makeRobot, makeRoom, makeDesk, makeLaptop,
  lightRig, blobShadow, camera, shotOn, talkOf, blinkAt, hopAt, win, smooth, clamp01, lerp }) {

  // ── 1. Мир ──
  const room = makeRoom(scene, { wall: 0x5d4b40, floor: 0x3a2e27, sky: 'night', windowAt: [-0.55, 1.45] });
  const light = lightRig(scene, { center: [0, 0.85, 0], spread: 1.4 });
  makeDesk(scene, { w: 1.3, d: 0.7, top: 0.75, color: 0x7a4e33 });
  const laptop = makeLaptop(scene, { pos: [0.02, 0.75, -0.2], rotY: Math.PI, w: 0.27 });

  // ── 2. Персонажи (каждый: одна черта силуэта + свой цвет) ──
  // YA — готовый герой мультика «Измена». Свой: makeHuman({ shirt: 0x2f5d8a, hair: 0x3b2618, hairStyle: 'short', beard: 'stubble', ... })
  const hero = makeHuman({ ...YA, seated: true, height: 1.3 });
  hero.root.position.set(0, 0, -0.62); scene.add(hero.root);
  const box = makeMascot({ color: 0xd97757, size: [0.17, 0.125, 0.14], antenna: true });
  box.root.position.set(-0.27, 0.75, 0.16); box.root.rotation.y = 0.35; scene.add(box.root); blobShadow(box.root, 0.11);
  const bot = makeRobot({ body: 0xf1efe9, accent: 0x2fb79a, face: 0x5ff2d2, label: 'BOT', size: 0.95 });
  bot.root.position.set(0.28, 0.75, 0.14); bot.root.rotation.y = -0.4; scene.add(bot.root); blobShadow(bot.root, 0.1);

  // ── 3. Кадры: общий + крупно каждого. Меняются на репликах ──
  const wide = { pos: [0, 1.3, 2.1], look: [0, 0.92, -0.1], fov: 34, push: 0.06 };
  const SHOTS = [
    { at: 0, ...wide },
    { at: 0.5, ...shotOn(hero, { dist: 1.4, side: 0.18, fov: 34 }) },
    { at: 2.45, ...shotOn(box, { dist: 0.85, side: 0.25, up: 0.08, fov: 32 }) },
    { at: 5.4, ...shotOn(bot, { dist: 0.9, side: -0.2, up: 0.08, fov: 32 }) },
    { at: 7.7, ...wide, pos: [0.12, 1.28, 2.05], push: 0.07 },
  ];
  const shoot = camera(cam, SHOTS, END);

  // ── 4. События ──
  const BOT_HOP = 4.95;           // робот подпрыгивает перед своей репликой
  const where = ch => ch.root.position;
  const yawTo = (ch, other) => { const a = where(ch), b = where(other); return Math.atan2(b.x - a.x, b.z - a.z) - ch.root.rotation.y; };

  // ── 5. Кадр ──
  return (t) => {
    light.set('night');
    shoot(t);
    const speaking = LINES.filter(l => t >= l.at - 0.1).at(-1)?.who;    // кто говорит последним
    const target = { hero, box, bot }[speaking] || box;

    hero.pose({ talk: talkOf('hero', LINES, t), blink: blinkAt(t, 1),
      look: [target === hero ? 0 : yawTo(hero, target) * 0.6, -0.12], emo: t > 7.6 ? 'tired' : t > 5.4 ? ['neutral', 'sly', clamp01((t - 5.4) * 2)] : 'neutral',
      armL: 0.9, armR: 0.9, elbowL: 1.1, elbowR: 1.1 });
    box.pose({ talk: talkOf('box', LINES, t), blink: blinkAt(t, 2), look: [speaking === 'box' ? -0.3 : yawTo(box, target) * 0.5, 0.15],
      emo: t > 2.4 && t < 5.4 ? 'happy' : t >= 5.4 ? 'angry' : 'surprised', armL: t > 2.6 && t < 4.6 ? 1.2 + 0.3 * Math.sin(t * 9) : 0.1, armR: 0.1,
      hop: hopAt(t, 2.45, 0.05, 0.3) });
    bot.pose({ talk: talkOf('bot', LINES, t), blink: blinkAt(t, 3), look: [yawTo(bot, target) * 0.5, 0.1],
      emo: t > 5.4 ? 'sly' : 'neutral', hop: hopAt(t, BOT_HOP, 0.09, 0.4), armR: t > 5.6 && t < 7.6 ? 1.3 : 0, armL: 0 });

    // экран ноутбука (его видит герой): тёплый свет на лицо
    const g = laptop.ctx; g.fillStyle = '#1d2433'; g.fillRect(0, 0, 1400, 900); g.fillStyle = '#e8553e'; g.font = '700 90px Montserrat, sans-serif';
    g.fillText('ERROR', 520, 470); laptop.update(); laptop.light.intensity = 0.5 + 0.1 * Math.sin(t * 3);

    // надпись-время в начале
    ui.card.textContent = '02:14'; ui.card.style.opacity = win(t, 0.1, 1.8, 0.25);
  };
}
