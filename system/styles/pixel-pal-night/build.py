"""Motion Styles · стиль Pixel Pal Night · сборка: template.tpl -> index.html + renders/mix.wav
3D-сцена (three.js): воксельные мини-Клоды на светящемся кольце, шапка глав, субтитры с рамкой-выделением,
шкала глав внизу. Сцены и время слов стоят прямо в template.tpl (HEADS, слова субтитров, главы) — правь там.
Запуск из папки ролика:  python build.py      (нужен ffmpeg)
Меняешь только блок НАСТРОЙКИ.
"""
import glob, os, shutil, subprocess
os.chdir(os.path.dirname(os.path.abspath(__file__)))

# ===================== НАСТРОЙКИ =====================
VOICE = (sorted(glob.glob('voice/*.mp3')) + sorted(glob.glob('voice/*.wav')) + [''])[0]
TAIL = 1.3                                   # секунд после голоса
MUSIC = 'assets/music/ghost-digital-clouds.mp3'
MUSIC_VOL = 0.085                            # музыка еле слышно под голосом
S = 'assets/sfx_soft/'
CUES = [  # секунда, звук из sfx_soft, громкость[, длина]  — пример из ролика 33 «Оркестрация»
    (0.10, 'open', .30), (1.15, 'blip', .30), (4.60, 'pop', .30), (5.00, 'pop2', .28),
    (12.95, 'whoosh', .40), (13.35, 'shimmer', .35), (17.35, 'thud', .45), (21.30, 'confirm', .35),
    (22.70, 'whoosh', .35), (28.50, 'whoosh', .35), (30.75, 'whoosh', .35), (34.55, 'whoosh', .35),
    (36.00, 'confirm', .35), (37.55, 'confirm2', .38), (38.70, 'riser', .30), (39.05, 'shimmer', .40),
]
# =====================================================

shutil.copyfile('template.tpl', 'index.html')
print('ok index.html')
if not VOICE:
    raise SystemExit('Нет озвучки в voice/ — звук не собран')
vo = float(subprocess.run(['ffprobe', '-v', 'error', '-show_entries', 'format=duration', '-of', 'csv=p=0', VOICE],
                          capture_output=True, text=True).stdout)
DUR = round(vo + TAIL, 2)
inputs = ['-i', VOICE, '-stream_loop', '-1', '-i', MUSIC]
parts = ['[0:a]aresample=48000[v]',
         f'[1:a]aresample=48000,atrim=0:{DUR},volume={MUSIC_VOL},afade=t=in:d=0.8,afade=t=out:st={DUR - 1.8}:d=1.8[m]']
labels = ['[v]', '[m]']
for i, (t, f, vol, *L) in enumerate(CUES):
    cut = f',atrim=0:{L[0]},afade=t=in:d=0.15,afade=t=out:st={L[0] - 1.2}:d=1.2' if L else ''
    inputs += ['-i', S + f + '.wav']; ms = int(t * 1000)
    parts.append(f'[{i + 2}:a]aresample=48000{cut},volume={vol},adelay={ms}|{ms}[s{i}]'); labels.append(f'[s{i}]')
parts.append(''.join(labels) + f'amix=inputs={len(labels)}:normalize=0:duration=longest,atrim=0:{DUR},loudnorm=I=-16:TP=-1.5:LRA=11[out]')
os.makedirs('renders', exist_ok=True)
subprocess.run(['ffmpeg', '-v', 'error', '-y', *inputs, '-filter_complex', ';'.join(parts), '-map', '[out]',
                '-ar', '48000', '-ac', '2', 'renders/mix.wav'], check=True)
print(f'ok renders/mix.wav ({DUR} c)')
print('Рендер: npx hyperframes render --fps 60 --output renders/v1.mp4')
print('Звук:   ffmpeg -i renders/v1.mp4 -i renders/mix.wav -map 0:v -map 1:a -c:v copy -c:a aac -b:a 192k -shortest renders/final.mp4')
