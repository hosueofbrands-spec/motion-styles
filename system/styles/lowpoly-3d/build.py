"""Motion Styles · стиль Low-Poly 3D · сборка мультика: реплики + scenes.js + template.tpl -> index.html.
Запуск из папки ролика:
    python build.py            — собрать index.html и voice.js (без озвучки — демо: рот и субтитры по тексту)
    python build.py --mix      — свести звук: реплики + звуки SFX -> renders/audio.wav
    python build.py --final    — склеить renders/video.mp4 и renders/audio.wav -> renders/final.mp4
Рендер картинки (60 к/с, покадрово):  node assets/lowpoly/render3d.cjs renders/video.mp4
Проверочные кадры:                   ONLY=1,4.5,9 node assets/lowpoly/render3d.cjs   -> renders/frames/
Нужно: Python 3 + numpy, ffmpeg, Node + puppeteer-core, Chrome.
"""
import json, os, re, subprocess, sys

# ===================== НАСТРОЙКИ =====================
TITLE = "Low-Poly 3D"
# Кто говорит: имя -> цвет субтитров. Имена используются в LINES и в scenes.js.
CAST = {"hero": "#ffffff", "box": "#f2a06a", "bot": "#5ff2d2"}
# Реплики по порядку. at — секунда ролика, когда реплика начинается. file — озвучка (mp3/wav), если её ещё нет — демо.
# text — текст реплики (для демо и для субтитров, если нет слов из Whisper). pre — приписка перед субтитром, например «(шёпотом)».
LINES = [
    {"id": "01", "who": "hero", "at": 0.6, "file": "voice/01.mp3", "text": "Так. Опять всё сломалось?"},
    {"id": "02", "who": "box",  "at": 2.6, "file": "voice/02.mp3", "text": "Ничего не сломалось! Оно просто… отдыхает."},
    {"id": "03", "who": "bot",  "at": 5.6, "file": "voice/03.mp3", "text": "Я бы починил быстрее.", "pre": "(шёпотом)"},
    {"id": "04", "who": "hero", "at": 7.9, "file": "voice/04.mp3", "text": "Без драк, пожалуйста."},
]
# Слова с таймингом (Whisper): {"voice/01.mp3": [{"t": "Так.", "s": 0.05, "e": 0.4}, ...]}. Нет файла — слова расставятся по тексту.
WORDS = "voice/words.json"
# Звуки: (секунда, файл, громкость). Пути от папки ролика.
SFX = [
    # (4.9, "assets/sfx/pop.wav", 0.5),
]
MUSIC = None            # ("assets/music.mp3", с какой секунды, громкость 0.12)
TAIL = 1.2              # секунд после последней реплики
SCENES = "scenes.js"    # твои сцены: персонажи, кадры, действие
# =====================================================

os.makedirs("renders", exist_ok=True)

def ff_dur(f):
    out = subprocess.run(["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", f], capture_output=True, text=True).stdout
    return float(out.strip())

def envelope(f):
    """Громкость реплики 60 раз в секунду, 0..1 — по ней открывается рот."""
    import numpy as np
    pcm = subprocess.run(["ffmpeg", "-v", "error", "-i", f, "-ac", "1", "-ar", "48000", "-f", "f32le", "-"], capture_output=True).stdout
    a = np.frombuffer(pcm, np.float32); n = 800
    rms = np.sqrt(np.array([np.mean(a[i:i + n] ** 2) for i in range(0, len(a), n)]))
    env = np.clip(rms / max(1e-6, np.percentile(rms, 98)), 0, 1)
    return [round(float(x), 3) for x in env], len(a) / 48000

def fake(text):
    """Демо без озвучки: слова по 0,3 с, рот открывается на каждый слог."""
    words, t = [], 0.0
    for w in text.split():
        d = 0.12 + 0.065 * len(re.sub(r"[^\w]", "", w)); words.append({"t": w, "s": round(t, 3), "e": round(t + d, 3)}); t += d + 0.06
    env = []
    for i in range(int((t + 0.2) * 60)):
        x = i / 60; on = any(w["s"] <= x < w["e"] for w in words)
        env.append(round(abs(__import__("math").sin(x * 22)) * 0.9, 3) if on else 0)
    return env, words, t + 0.2

def spread(text, dur, env):
    """Слова без Whisper: делим звучащую часть реплики по длине слов."""
    on = next((i for i, v in enumerate(env) if v > 0.08), 0) / 60
    off = (len(env) - next((i for i, v in enumerate(env[::-1]) if v > 0.08), 0)) / 60
    ws = text.split(); total = sum(len(w) + 2 for w in ws); t = on; out = []
    for w in ws:
        d = (off - on) * (len(w) + 2) / total; out.append({"t": w, "s": round(t, 3), "e": round(t + d * 0.9, 3)}); t += d
    return out

if "--final" in sys.argv:
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", "renders/video.mp4", "-i", "renders/audio.wav", "-map", "0:v", "-map", "1:a",
                    "-c:v", "copy", "-c:a", "aac", "-b:a", "192k", "-shortest", "renders/final.mp4"], check=True)
    print("ok renders/final.mp4"); sys.exit()

W = json.load(open(WORDS, encoding="utf-8")) if os.path.exists(WORDS) else {}
voice, end, demo = {}, 0.0, []
for L in LINES:
    if os.path.exists(L["file"]):
        env, dur = envelope(L["file"])
        words = W.get(L["file"]) or spread(L["text"], dur, env)
    else:
        env, words, dur = fake(L["text"]); demo.append(L["id"])
    voice[L["id"]] = {"env": env, "words": words, "dur": round(dur, 3)}
    end = max(end, L["at"] + dur)
END = round(end + TAIL, 2)

if "--mix" in sys.argv:
    cues = [(L["at"], L["file"], 1.0, "") for L in LINES if os.path.exists(L["file"])] + [(t, f, v, "") for t, f, v in SFX]
    if MUSIC: cues.append((MUSIC[1], MUSIC[0], MUSIC[2], f"afade=t=out:st={max(0, END - MUSIC[1] - 0.6)}:d=0.6"))
    if not cues: sys.exit("Нечего сводить: нет ни озвучки, ни звуков.")
    args, fl = ["ffmpeg", "-v", "error", "-y"], []
    for i, (t, f, v, extra) in enumerate(cues):
        args += ["-i", f]; ms = int(round(t * 1000))
        fl.append(f"[{i}]aresample=48000,aformat=channel_layouts=stereo," + (extra + "," if extra else "") + f"volume={v},adelay={ms}|{ms}[a{i}]")
    fl.append("".join(f"[a{i}]" for i in range(len(cues))) + f"amix=inputs={len(cues)}:normalize=0,apad,atrim=0:{END},loudnorm=I=-16:TP=-1.5,aresample=48000[out]")
    subprocess.run(args + ["-filter_complex", ";".join(fl), "-map", "[out]", "-c:a", "pcm_s16le", "renders/audio.wav"], check=True)
    print(f"ok renders/audio.wav ({END} c, {len(cues)} звуков)"); sys.exit()

lines = [{k: L[k] for k in ("id", "who", "at") if k in L} | ({"pre": L["pre"]} if L.get("pre") else {}) for L in LINES]
open("voice.js", "w", encoding="utf-8").write(
    "window.VOICE = " + json.dumps(voice, ensure_ascii=False) + ";\nwindow.LINES = " + json.dumps(lines, ensure_ascii=False) + f";\nwindow.END = {END};\n")
if not os.path.exists(SCENES):
    import shutil; shutil.copy("assets/lowpoly/scenes.js", SCENES); print("scenes.js создан из стартовой сцены")
css = "\n".join(f"  #sub.{who} {{ color: {col}; }}" for who, col in CAST.items())
page = open("template.tpl", encoding="utf-8").read()
for k, v in {"TITLE": TITLE, "DUR": str(END), "SUB_CSS": css, "SCENES": SCENES}.items(): page = page.replace("{{" + k + "}}", v)
open("index.html", "w", encoding="utf-8").write(page)
print(f"ok index.html · {END} c · реплик {len(LINES)}" + (f" · демо без озвучки: {', '.join(demo)}" if demo else ""))
