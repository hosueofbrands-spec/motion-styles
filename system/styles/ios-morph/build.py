"""Motion Styles · стиль iOS Morph · сборка: НАСТРОЙКИ + template.tpl -> index.html.
Тёмные серые обои iOS 26 и ОДНА стеклянная плашка, которая всё время меняет форму:
капсула-плеер → обложка → значок Календаря → месяц → капсула-вопрос → карточка-список → плашка с ником.
Ролик держится на музыке и щелчках, голос не обязателен. Меняешь только блок НАСТРОЙКИ. Запуск из папки ролика:
    python build.py          — по BEATS (секунды) или, если есть vraw.json и KEYS, по словам озвучки
    python build.py --demo   — всегда по BEATS (превью стиля)
"""
import calendar, datetime, json, os, re, subprocess, sys, wave

# ===================== НАСТРОЙКИ =====================
TITLE = "iOS Morph"
INTRO = "новый стиль в моём плагине"        # слова по одному снизу, на щелчки
NAME = "Apple iOS"                          # жёсткая склейка на это слово, потом оно улетает с конца по буквам
PLAYER = {"TRACK": "Название", "ARTIST": "Исполнитель", "T0": "0:24", "T9": "-2:24"}
COVER = "assets/cover.png"                  # обложка трека: своя картинка; чужие обложки в GitHub не класть
DATE = "2026-12-14"                         # какой день загорается красным в календаре
EVENT = "Новый стиль Apple iOS"             # красная плашка-событие под месяцем
QUESTION = "что я использовал?"
LIST = ["Шрифт SF Pro", "Эффект Liquid Glass", "UI элементы"]   # 2–4 пункта, слова встают по щелчкам
HANDLE = "motion.styles"
AVATAR = "assets/avatar.png"                # своё фото: assets/avatar.jpg
AVATAR_FIT = "center/cover"                 # подогнать лицо: например "50% 4%/190% auto"
BG = "assets/bg_ios26.png"                  # обои; свои тёмные обои iOS 26 кладёшь в assets/ и пишешь имя здесь
# Моменты ролика в секундах (по умолчанию — ритм ролика 34). Двигаешь число — двигается вся сцена.
BEATS = {"intro": .05, "title": 1.48, "fly": 2.17, "cap": 3.0, "cover": 4.0, "icon": 6.5, "month": 7.25,
         "walk": 7.8, "today": 8.6, "ask": 10.1, "card": 11.05, "list": 11.4, "nick": 14.27, "out": 16.5}
END = 16.9
LIST_STEP = .16                             # щелчок на каждое слово списка
# По словам озвучки (по желанию): имя момента -> начало слова. Пример: KEYS = [("cap", "плеер"), ("icon", "календарь")]
KEYS = []
MUSIC = None                    # своя песня, например "assets/music.mp3" (чужую музыку в GitHub не класть)
MUSIC_FROM = 0.0                # с какой секунды песни начинать (припев)
MUSIC_VOL = .55
SFX_VOL = .4
# =====================================================

DEMO_MODE = "--demo" in sys.argv or not (KEYS and os.path.exists("vraw.json"))
C = dict(BEATS)
VOICE_END = 0
if not DEMO_MODE:
    words = json.load(open("vraw.json", encoding="utf-8"))["words"]
    norm = lambda s: re.sub(r"[^\w]", "", s.lower().replace("ё", "е"))
    pos = 0
    for k, *pre in KEYS:
        for i in range(pos, len(words)):
            if any(norm(words[i]["text"]).startswith(norm(p)) for p in pre):
                C[k] = round(words[i]["start"], 3); pos = i + 1; break
        else:
            sys.exit(f"Слово не найдено: {pre}. Проверь KEYS и vraw.json")
    VOICE_END = words[-1]["end"]
    END = max(END, round(VOICE_END + 1.2, 2))
C["END"] = END

esc = lambda s: s.replace("&", "&amp;").replace("<", "&lt;")
js = lambda s: s.replace("\\", "").replace("'", "\\'").replace("<", "").replace("&", "и")   # текст внутри JS-строки

# ---- вступление и название ----
iw = INTRO.split()
INTRO_HTML = " ".join(f'<span class="wd">{esc(w)}</span>' for w in iw)
NAME_HTML = "".join(" " if ch == " " else f'<span class="ch">{esc(ch)}</span>' for ch in NAME)
INTRO_T = [round(C["intro"] + k * .14 + (.06 if k == len(iw) - 1 else 0), 3) for k in range(len(iw))]

# ---- список: строки и время каждого слова ----
if not 2 <= len(LIST) <= 4:
    sys.exit("LIST: нужно от 2 до 4 пунктов")
LIST_HTML, LIST_T, t = [], [], C["list"]
for n, line in enumerate(LIST):
    ws = [f"{n + 1}."] + line.split()
    LIST_HTML.append(f'<div class="ln" style="top:{404 + 68 * n}px">' + "".join(
        f'<span class="wd">{esc(w)}</span>' + ("" if j == 0 or j == len(ws) - 1 else " ") for j, w in enumerate(ws)) + "</div>")
    for j in range(len(ws)):
        LIST_T.append(round(t, 3)); t += LIST_STEP
    t += LIST_STEP * .6                    # вдох между строками
if LIST_T[-1] > C["nick"] - .6:
    print("! список не успевает до ника: сдвинь BEATS[nick] позже или уменьши LIST_STEP")
ex = (len(LIST) - 3) * 68                   # карточка растёт под число строк
G = {"D": [468, 181 - ex / 2, 980, 489 + ex], "Dx": [444, 160 - ex / 2, 1028, 531 + ex], "listTop": -4 - ex / 2, "qTop": 262 - ex / 2}

# ---- календарь ----
d0 = datetime.date.fromisoformat(DATE)
MONTHS = "январь февраль март апрель май июнь июль август сентябрь октябрь ноябрь декабрь".split()
WD = "Пн Вт Ср Чт Пт Сб Вс".split()
cal = calendar.Calendar(0)
weeks = cal.monthdatescalendar(d0.year, d0.month)
cells = [d for w in weeks for d in w]
CAL_GRID = "".join(f'<span class="{"o" if d.month != d0.month else ""}">{d.day}</span>' for d in cells)
rows = len(weeks)
cx = lambda c: 50 + 820 / 7 * (c + .5)
cy = lambda r: 214 + 90 * r + 42
ti = cells.index(d0)
walk = [cells.index(d0 - datetime.timedelta(days=k)) for k in (4, 3, 2, 1) if d0 - datetime.timedelta(days=k) in cells]
G["walk"] = [[round(cx(i % 7), 1), cy(i // 7)] for i in walk]
G["today"] = [round(cx(ti % 7), 1), cy(ti // 7), ti + 1]
cex = (rows - 5) * 90
G["cal"] = [500, 110 - cex / 2, 920, 870 + cex]
G["calx"] = [476, 86 - cex / 2, 968, 918 + cex]
G["ev"] = 706 + cex

# ---- звуки (мягкий набор sfx_soft, свободная лицензия) ----
S = [("click", C["intro"] + k * .14, .3) for k in range(len(iw))]
S += [("pop", C["title"], .35), ("whoosh", C["fly"], .3), ("pop2", C["cap"], .45), ("open", C["cover"], .4),
      ("pop", C["icon"], .45), ("pop2", C["month"], .45)]
S += [("tick", C["walk"] + .2 * k, .3) for k in range(len(G["walk"]))]
S += [("confirm", C["today"], .35), ("pop2", C["ask"], .45), ("pop", C["card"], .4)]
S += [("tick", x, .3) for x in LIST_T]
S += [("pop2", C["nick"], .45), ("swipe", C["out"], .35)]
def flen(p):
    try:
        with wave.open(p) as w:
            return round(w.getnframes() / w.getframerate(), 3)
    except Exception:
        return .6
lanes = {6: 0.0, 7: 0.0, 8: 0.0, 9: 0.0}
AUD = []
for k, (name, t, vol) in enumerate(sorted(S, key=lambda x: x[1]), 1):
    src = f"assets/sfx_soft/{name}.wav"
    lane = next((q for q, free in lanes.items() if free <= t), None)
    if lane is None or not os.path.exists(src):
        continue
    L = min(flen(src), 1.2); lanes[lane] = t + L + .01
    AUD.append(f'<audio id="fx{k}" class="clip" src="{src}" data-start="{t:.3f}" data-duration="{L}" data-track-index="{lane}" data-volume="{vol * SFX_VOL / .4:.2f}"></audio>')

MU = ""
if MUSIC and os.path.exists(MUSIC):
    out = "assets/music_bed.wav"
    af = f"atrim={MUSIC_FROM}:{MUSIC_FROM + END:.2f},asetpts=PTS-STARTPTS,afade=t=in:st=0:d=0.3,afade=t=out:st={END - 1.0:.2f}:d=1.0,volume={MUSIC_VOL}"
    r = subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", MUSIC, "-af", af, "-ar", "48000", "-ac", "2", out], capture_output=True, text=True)
    if r.returncode == 0:
        MU = f'<audio id="mu" class="clip" src="{out}" data-start="0" data-duration="{END:.2f}" data-track-index="10" data-volume="1"></audio>'
    else:
        print("музыка не собрана (нужен ffmpeg):", r.stderr[-300:])
VO = f'<audio id="vo" class="clip" src="assets/voice.wav" data-start="0" data-duration="{VOICE_END + .3:.2f}" data-track-index="5" data-volume="1"></audio>' \
    if VOICE_END and os.path.exists("assets/voice.wav") else ""

html = open("template.tpl", encoding="utf-8").read()
for k, v in {"__TITLE__": TITLE, "__INTRO__": INTRO_HTML, "__NAME__": NAME_HTML,
             "__TRACK__": js(PLAYER["TRACK"]), "__ARTIST__": js(PLAYER["ARTIST"]), "__QUESTION__": js(QUESTION), "__T0__": PLAYER["T0"], "__T9__": PLAYER["T9"],
             "__COVER__": COVER, "__AVATAR__": AVATAR, "__AVFIT__": AVATAR_FIT, "__BG__": BG,
             "__MONTH__": MONTHS[d0.month - 1], "__YEAR__": f"{d0.year} г.", "__WD__": WD[d0.weekday()], "__DAY__": str(d0.day),
             "__DATE__": d0.strftime("%d.%m.%Y"), "__EVENT__": esc(EVENT), "__GRID__": CAL_GRID,
             "__LIST__": "\n    ".join(LIST_HTML), "__HANDLE__": esc(HANDLE),
             "__AUDIO__": "\n  ".join(AUD), "__VOICE__": VO, "__MUSIC__": MU, "__END__": f"{END}",
             "__CUES__": json.dumps(C), "__GEO__": json.dumps(G), "__LT__": json.dumps(LIST_T), "__IT__": json.dumps(INTRO_T)}.items():
    html = html.replace(k, v)
left = re.findall(r"__[A-Z0-9_]+__", html)
if left:
    sys.exit(f"Не заполнено в шаблоне: {left}")
open("index.html", "w", encoding="utf-8").write(html)
print("по BEATS" if DEMO_MODE else "по озвучке", "END", END, "звуков:", len(AUD), "музыка:", "да" if MU else "нет")
