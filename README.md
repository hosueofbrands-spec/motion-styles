# Motion Styles · моушн-графика для Claude Code

[![Лицензия: MIT](https://img.shields.io/badge/лицензия-MIT-blue.svg)](LICENSE)
[![Claude Code](https://img.shields.io/badge/для-Claude_Code-d97757.svg)](https://claude.com/claude-code)
[![Telegram](https://img.shields.io/badge/Telegram-janclaude__ai-26a5e4.svg)](https://t.me/janclaude_ai)

*English: a free Claude Code plugin with a library of motion-graphics styles. Claude animates a vertical video (1080×1920, 60 fps) to your voiceover, word by word, in the style you pick. [Jump to English](#english)*

<p align="center"><img src="docs/styles.gif" width="100%" alt="Один и тот же текст в двух стилях: слева Dark Glass (тёмный, стекло, слова по центру), справа Soft Paper (бумага, заголовок с таблеткой, субтитры внизу)"></p>
<p align="center"><sub>один и тот же текст и голос · слева <b>Dark Glass</b> · справа <b>Soft Paper</b></sub></p>

Вы пишете текст и записываете голос, выбираете стиль. Claude рисует ролик с нуля: слова, карточки, иконки, звуки и переходы, и каждое движение стоит на своём слове озвучки. Правите словами, система запоминает ваш вкус и дальше делает так же.

## Стили

Скажите Claude **«покажи стили»**, он покажет обложки и спросит, какой взять. Или сразу: **«сделай ролик в стиле Soft Paper про …»**.

| | Стиль | Что получится | Для чего |
|---|---|---|---|
| <img src="system/styles/dark-glass/cover.png" width="140"> | **Dark Glass** | тёмный экран, слова по центру из размытия, стеклянные карточки, хром-иконки, камера без склеек | «как это устроено», ролики про ИИ и технологии |
| <img src="system/styles/soft-paper/cover.png" width="140"> | **Soft Paper** | тёплая бумага, огромный заголовок с тёмной таблеткой, белая карточка, субтитры внизу, сцены как страницы | советы, цифры, «было → стало», сравнения |
| <img src="system/styles/red-grid/cover.png" width="140"> | **Red Grid** | красный фон в сетку, огромная тёмная цифра, слова КАПСОМ по центру, тёмные плитки и плашки, вспышки в белую сцену | списки «1-2-3», «7 → 1», громкие тезисы |
| <img src="system/styles/weave/cover.png" width="140"> | **Weave** | тёмный холст, белые нити и синий огонёк, карточки появляются на нитях ровно на своих словах, сцены сменяет пучок нитей | «много разного → одно целое», инструменты и процессы |
| <img src="system/styles/live-code/cover.png" width="140"> | **Live Code** | весь текст печатается кодом в тёмном редакторе, камера плывёт за курсором с размытием, пункты встают карточками на оранжевом закате и подключаются к шару «claude» 1/5 → 5/5 | «5 скиллов / фишек / шагов», ролики про ИИ и код |
| <img src="system/styles/ember-glass/cover.png" width="140"> | **Ember Glass** | тёплый почти чёрный экран, нити и клетки сзади, звёздочка Claude тянет нити к карточкам, ключевое слово горит угольком, луч по стеклу, 3D-карусель и стена клеток в финале | «что внутри + главное», анонсы системы или продукта |
| <img src="system/styles/ios-glass/cover.png" width="140"> | **iOS Glass** | одна камера без склеек: жидкое стекло с настоящим преломлением, неоновый предмет превращается из кнопки в меню, поле, барабан и галочку, Заметки в телефоне, уведомления, взрыв цвета, логотип рисуется светом | приложения и сервисы, инструкции по шагам, анонсы |
| <img src="system/styles/ios-morph/cover.png" width="140"> | **iOS Morph** | тёмные серые обои iOS 26 и одна прозрачная стеклянная плашка-оборотень: капсула-плеер → обложка → значок Календаря → месяц → вопрос → список → плашка с ником; голубая дорожка света по краю, текст по щелчкам | короткие анонсы под музыку, «что я использовал», визитка |
| <img src="system/styles/pixel-pal/cover.png" width="140"> | **Pixel Pal** | белый фон в точку, живой пиксельный мини-Клод сам делает работу в кадре: прыгает, печатает, кидает иконки в мини-кадр «ролик.mp4», жмёт «Подписаться»; шапка-подпись сверху с оранжевым словом и рукописным подчёркиванием | «как это работает» по шагам, анонс инструмента, который работает за тебя |
| <img src="system/styles/pixel-pal-night/cover.png" width="140"> | **Pixel Pal Night** | ночной 3D-брат Pixel Pal: воксельные мини-Клоды на светящемся неоновом кольце, у каждой роли свой цвет; шапка главы, субтитры со словом в рамке, бумажные карточки, шкала глав с флажками | «кто что делает», роли и процесс по главам |
| <img src="system/styles/halo/cover.png" width="140"> | **Halo** | монтаж под бит ~90 BPM: строб первых слов, тепловая фигура с золотым нимбом, 3D-кольцо из фото, перебор кадров, полёт обложек, буквы названия на каждый удар, финал с овалом ручкой | анонсы и «смотри, что я сделал», где решают музыка, ритм и фото |
| <img src="system/styles/score/cover.png" width="140"> | **Score** | кино-видоискатель на весь экран: код бежит в глубину, частицы, HUD; строка кода становится партитурой с нотами, ноты — кадрами, кадры — видео; плашки висят в воздухе с тенью, субтитры «расшифровываются» и разлетаются в 3D, слова-удары | «как это сделано кодом», анонсы стиля, инструмента или процесса |
| <img src="system/styles/lowpoly-3d/cover.png" width="140"> | **Low-Poly 3D** | гранёный 3D-мультик кодом, без Blender: свои персонажи из простых фигур говорят озвучкой, рот открывается по голосу, субтитры по словам цветом героя, свет задаёт время суток, кадры меняются на репликах | скетчи, диалоги, истории с героями |

Стиль — это не только цвет: где стоит текст, как идут подписи, как сменяются сцены, какие карточки. Цвет внутри стиля меняется просьбой: «сделай светлее», «акцент оранжевый». Новые стили выходят регулярно, следите за обновлениями.

## Быстрый старт

В Claude Code введите по очереди:

```
/plugin marketplace add makanaliev/motion-styles
/plugin install motion-styles@motion-styles
```

Откройте пустую папку и напишите: **«настрой систему»**. Claude сам поставит всё нужное (Node.js, Python, ffmpeg, HyperFrames, Whisper), спросив разрешение один раз. Потом: **«сделай новый ролик про …»**.

Плагин бесплатный. Сам Claude Code нужен свой (платная подписка).

Новости, материалы и примеры роликов: [Telegram @janclaude_ai](https://t.me/janclaude_ai).

## Что умеет

1. **Темы.** Предлагает три варианта, вы отвечаете «беру 2».
2. **Стили.** Показывает обложки, вы выбираете.
3. **Сценарий.** Первая фраза — крючок с цифрой, последняя — ваш призыв к действию.
4. **Голос.** ElevenLabs или свой голос на телефон.
5. **Разметка слов.** Whisper бесплатно, на вашем компьютере, отмечает время каждого слова.
6. **Анимация.** Каждое движение привязано к слову озвучки: сказали «три» — выскочила цифра.
7. **Автопроверка после каждой правки.** Текст под кнопками Instagram, дёрганая анимация, неподключённая сцена — всё ловится сразу.
8. **Рендер.** 1080×1920, 60 кадров в секунду.
9. **Правки словами.** «Сделай заголовок крупнее» — Claude правит и сохраняет новую версию.
10. **Память.** Что одобрено, что отвергнуто, технические уроки. Каждый следующий ролик лучше предыдущего.

## Что внутри

| Часть | Что внутри |
|---|---|
| **Стили** | Dark Glass, Soft Paper, Red Grid, Weave, Live Code, Ember Glass, iOS Glass, iOS Morph, Pixel Pal, Pixel Pal Night, Halo, Score и Low-Poly 3D: у каждого свои подписи, сетка кадра, карточки и переходы |
| **Библиотека графики** | около 30 плашек (стекло, карточки, таблетки, шаги, плитки), 22 приёма движения (вылет, проявление, печать, караоке, хлёст, камера, счётчик), цвета, шрифты, сетка кадра с безопасными зонами Instagram |
| **Материалы** | шрифты, 3D-эмодзи, эмодзи Apple (скачиваются у вас одной командой), хром-иконки, логотипы, звуки (синтезированы, без чужих записей) |
| **Скиллы** | `mo-setup` (настройка и установка), `mo-video` (ролик от темы до рендера), `mo-dark-glass` (сцены в стиле Dark Glass) |
| **Хук** | автопроверка после каждой правки |
| **Память** | папка `память/` у вас: правила, решения, уроки, статус роликов |

## Как работает

**текст → голос → разметка слов → сцены из библиотеки → проверка → рендер → правки**

## Что ставится на компьютер

Ставить руками ничего не нужно: скилл `mo-setup` проверит и поставит сам (Windows — winget, Mac — brew).

| Программа | Зачем |
|---|---|
| [Node.js](https://nodejs.org) 22+ | HyperFrames и скрипты системы |
| [Python](https://python.org) 3.10+ | сборка ролика и Whisper |
| [ffmpeg](https://ffmpeg.org) | звук и проверка готового видео |
| [HyperFrames](https://github.com/heygen-com/hyperframes) + его скиллы | превращает HTML-сцены в видео |
| faster-whisper | разметка слов |

## Что лежит в плагине

```
skills/        mo-setup · mo-video · mo-dark-glass
hooks/         автопроверка после каждой правки
system/
  styles/      dark-glass/ · soft-paper/ · red-grid/ · weave/ · live-code/ · ember-glass/ · ios-glass/ · ios-morph/ · pixel-pal/ · pixel-pal-night/ · halo/ · score/ · lowpoly-3d/ (STYLE.md, шаблон, обложка, превью) · СТИЛИ.md
  visual/      tokens.css · components.css · moves.js · paper.css/js · ВИЗУАЛ.md
  template/    шрифты, звуки, 3D-эмодзи, хром-иконки, логотипы
  tools/       new-reel.mjs · check-reel.mjs · apple-emoji.mjs · transcribe.py · voice-receiver.py · генераторы звуков
  memory-template/   пустые файлы памяти, копируются к вам при первом запуске
```

## Эмодзи Apple

Эмодзи как в айфоне 🔥🍑🚀 можно ставить в свои ролики. В репозитории их нет: это рисунки Apple, раздавать их нельзя. Скрипт сам скачает их к вам на компьютер (один раз, ~100 МБ, в `system/cache/`, в git не уходит) и положит нужные в ролик:

```
node <плагин>/system/tools/apple-emoji.mjs video-projects/01-tema fire peach 🚀
node <плагин>/system/tools/apple-emoji.mjs --find heart
```

Файлы появятся в `assets/emoji-apple/`. Или просто скажите Claude: «поставь эмодзи Apple 🍑 после слова „какой в“». Размер картинок 64×64: в кадре держите их не крупнее ~100 px, в строке текста. Для крупного эмодзи на весь экран берите 3D-эмодзи Fluent. Права на картинки у Apple, используете на свой риск.

## Свой стиль

Сделайте форк, добавьте папку в `system/styles/` (как — в [СТИЛИ.md](system/styles/СТИЛИ.md)) и ставьте плагин из своего форка.

## Лицензии

Код — MIT. Рендер — HyperFrames (Apache-2.0), анимация — GSAP (бесплатная стандартная лицензия). Скрипты генерации звуков взяты из Herk Edit Kit (Nate Herk, MIT). Шрифты Onest, Montserrat, Unbounded, Oswald, JetBrains Mono, Great Vibes, Marck Script, Bad Script, Caveat, Lobster — SIL OFL. 3D-эмодзи — Microsoft Fluent Emoji (MIT). Звуки — Kenney (CC0) и свои синтезированные; в стилях Live Code, Ember Glass, iOS Glass и Halo музыка и вжухи Mixkit; иконки Lucide (ISC) (бесплатная лицензия). Логотипы — Simple Icons (CC0), товарные знаки принадлежат владельцам. Подробно: [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).


## English

**Motion Styles** is a free [Claude Code](https://claude.com/claude-code) plugin: a library of motion-graphics styles. You write a script and record (or generate) a voiceover; Claude transcribes it locally with Whisper, animates every scene on the spoken words with [HyperFrames](https://github.com/heygen-com/hyperframes), checks it with a hook after every edit and renders 1080×1920 at 60 fps.

**Pick a style.** Ask *"show me the styles"*, or say *"make a video in Soft Paper about …"*:
- **Dark Glass**: dark grid, centred word-by-word captions, glass cards, chrome icons, one continuous camera.
- **Soft Paper**: warm paper, a huge headline with a dark pill, one white card per scene, captions at the bottom, page-turn transitions.
- **Red Grid**: a red grid background, a huge dark number, CAPS words in the centre, dark tiles and plates, flashes into a white scene.
- **Weave**: a dark canvas with thin white threads and a blue spark; icon cards appear on the threads exactly on their words, a bundle of threads wipes between scenes.
- **Live Code**: the whole script is typed as code in a dark editor; the camera follows the cursor with depth of field and motion blur; each point rises as a card on an orange sunset and plugs into a glowing "claude" orb (1/5 → 5/5).
- **Ember Glass**: warm near-black with drifting threads and cells; the Claude spark pulls threads to cards on their words, key words glow like embers, a light beam runs along the glass; points gather into a glass plate that becomes a 3D carousel, ending on a wall of cells and a pill.
- **iOS Glass**: one continuous camera, no hard cuts: real liquid glass with edge refraction, a neon object that morphs from button to menu, field, picker and checkmark, Notes inside a phone, notifications, a colour burst, and a logo drawn with light. Built on the shared `visual/ios.css` + `ios.js` library.
- **iOS Morph**: dark grey iOS 26 wallpaper and a single clear glass plate that keeps changing shape: player capsule, album cover, Calendar icon, month view, question capsule, list card and an avatar plate with a handle. A blue light streak runs around the edge on every new shape, text lands on clicks. Built for short music-driven announcements.
- **Pixel Pal**: white dotted paper and a living pixel mini-Claude who does the work on screen: jumps, types, throws icons into a tiny "video.mp4" frame and hits Subscribe; header captions at the top with an orange key word and a hand-drawn underline. Made for step-by-step "how it works" videos.
- **Pixel Pal Night**: the dark 3D sibling of Pixel Pal. Voxel mini-Claudes stand on a glowing neon ring and do the work themselves; every role has its own colour, a chapter header on top, word-boxed captions, paper cards and a chapter timeline with flags at the bottom. For "who does what" explainers and step-by-step processes.
- **Halo**: cut to a ~90 BPM beat: a strobe of the first words, a thermal figure with a golden halo, a 3D ring of photos, rapid frame flips, flying covers, title letters on every beat and a hand-drawn oval in the finale. For launches and "look what I made" videos driven by music, rhythm and photos.
- **Score**: a full-screen cinema viewfinder: code scrolling in depth, particles and a HUD; a line of code becomes a score of note-diamonds, notes become film frames, frames become a finished video. Plates float in the air with soft shadows, captions decode letter by letter and scatter in 3D, giant impact words. For "made with code" videos and launches of a style, tool or process.
- **Low-Poly 3D**: a faceted 3D cartoon made in code, no Blender. Build your own characters from simple shapes (or start from the human, box mascot and screen-faced robot builders), their mouths move with the voice, they blink, react and show emotions; word-timed captions in each character's colour, lighting sets the time of day, shots cut on the lines. Rendered frame by frame at 60 fps. For sketches and dialogue stories.

**It installs itself.** Say *"set up the system"* and Claude installs Node.js, Python, ffmpeg, HyperFrames and Whisper for you, after one OK.

**Apple emoji.** Not shipped (Apple's artwork can't be redistributed). `node system/tools/apple-emoji.mjs <reel> fire peach 🚀` downloads them once to your machine (`system/cache/`, git-ignored) and copies the ones you need into the reel. 64×64 px: keep them small, inline with text. Use at your own risk.

**It remembers your taste.** Approvals, rejections and lessons go into a `память/` (memory) folder in your project, so the next video starts where the last one ended.

**Install** (inside Claude Code):
```
/plugin marketplace add makanaliev/motion-styles
/plugin install motion-styles@motion-styles
```
The skills talk Russian by default; ask Claude to answer in English and it will.
