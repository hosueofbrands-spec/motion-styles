#!/usr/bin/env node
// Motion Styles · новый ролик из шаблона.
// Запускать из своей рабочей папки (там появятся video-projects/ и память/):
//   node <плагин>/system/tools/new-reel.mjs --init                 первый раз: создать память/ с правилами
//   node <плагин>/system/tools/new-reel.mjs --styles                список стилей
//   node <плагин>/system/tools/new-reel.mjs 01-tema --style soft-paper   новый ролик в выбранном стиле
//   node <плагин>/system/tools/new-reel.mjs 01-tema --update       обновить только визуал в готовом ролике
// Стили лежат в system/styles/<имя>/ (STYLE.md, template.tpl, build.py, cover.png). --dark = --style dark-glass.
import { cpSync, existsSync, mkdirSync, readFileSync, readdirSync, writeFileSync } from 'node:fs';
import { dirname, join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const SYS = resolve(dirname(fileURLToPath(import.meta.url)), '..');
const ROOT = process.cwd();
const args = process.argv.slice(2);

function initMemory() {
  const mem = join(ROOT, 'память');
  mkdirSync(mem, { recursive: true });
  for (const f of readdirSync(join(SYS, 'memory-template'))) {
    const dst = join(mem, f);
    if (existsSync(dst)) { console.log('Уже есть, не трогаю:', dst); continue; }
    cpSync(join(SYS, 'memory-template', f), dst);
    console.log('Создан:', dst);
  }
}

if (args.includes('--init')) { initMemory(); process.exit(0); }

const STY = join(SYS, 'styles');
const styles = readdirSync(STY).filter(d => existsSync(join(STY, d, 'template.tpl')));
if (args.includes('--styles')) {
  for (const d of styles) {
    const md = readFileSync(join(STY, d, 'STYLE.md'), 'utf8');
    const line = (md.match(/^>\s*(.+)$/m) || [, ''])[1];
    console.log(`${d}\t${line}\t${join(STY, d, 'cover.png')}`);
  }
  process.exit(0);
}
const si = args.indexOf('--style');
const style = args.includes('--dark') ? 'dark-glass' : si >= 0 ? args[si + 1] : null;

const slug = args.find((a, i) => !a.startsWith('--') && args[i - 1] !== '--style');
if (!slug || !/^\d{2}-[a-z0-9-]+$/.test(slug)) {
  console.error('Нужно имя вида 01-tema (номер-латиница).'); process.exit(1);
}
const dst = join(ROOT, 'video-projects', slug);
const sysAssets = join(dst, 'assets', 'system');
const copyVisual = () => {
  mkdirSync(sysAssets, { recursive: true });
  for (const f of ['tokens.css', 'components.css', 'moves.js', 'paper.css', 'paper.js', 'fonts.css', 'ios.css', 'ios.js']) cpSync(join(SYS, 'visual', f), join(sysAssets, f));
};

if (args.includes('--update')) {
  if (!existsSync(dst)) { console.error('Нет такого ролика:', dst); process.exit(1); }
  copyVisual(); console.log('Обновлён визуал системы в', sysAssets); process.exit(0);
}
if (!style || !styles.includes(style)) {
  console.error(`Укажи стиль: --style ${styles.join(' | ')}  (список с описанием: --styles)`); process.exit(1);
}
if (existsSync(dst)) { console.error('Папка уже есть, не трогаю:', dst); process.exit(1); }
if (!existsSync(join(ROOT, 'память'))) initMemory();

cpSync(join(SYS, 'template'), dst, { recursive: true });
for (const f of ['template.tpl', 'build.py']) cpSync(join(STY, style, f), join(dst, f));
// у стиля могут быть свои файлы (звуки): styles/<имя>/assets -> assets ролика
if (existsSync(join(STY, style, 'assets'))) cpSync(join(STY, style, 'assets'), join(dst, 'assets'), { recursive: true });
// стиль может взять файлы другого стиля без второй копии: styles/<имя>/borrow.txt, строки вида ios-glass/assets/mx -> assets/mx ролика
const borrow = join(STY, style, 'borrow.txt');
if (existsSync(borrow)) {
  for (const p of readFileSync(borrow, 'utf8').split(/\r?\n/).map(s => s.trim()).filter(s => s && !s.startsWith('#'))) {
    const rel = p.split('/assets/')[1];
    if (rel && existsSync(join(STY, p))) cpSync(join(STY, p), join(dst, 'assets', rel), { recursive: true });
    else console.warn('borrow.txt: нет такого пути, пропускаю:', p);
  }
}
copyVisual();
mkdirSync(join(dst, 'voice'), { recursive: true });
mkdirSync(join(dst, 'renders'), { recursive: true });
writeFileSync(join(dst, 'ТЕКСТ.txt'), '');
writeFileSync(join(dst, 'VERIFY.md'), `# ${slug}: проверка\n- Стиль: ${style}\n- Озвучка:\n- Lint:\n- Рендер:\n- Кадры:\n- Не проверено:\n`);
console.log('Готово:', dst);
console.log('Дальше: ТЕКСТ.txt → озвучка в voice/ → vraw.json → настройки в build.py → python build.py');
