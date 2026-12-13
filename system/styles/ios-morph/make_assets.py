"""Motion Styles · iOS Morph · свои заглушки стиля (свободные, рисуются кодом):
  assets/bg_ios26.png  — тёмные серые обои в духе iOS 26: большие пересекающиеся круги с тонким светлым краем
  assets/cover.png     — абстрактная обложка трека (заглушка; свою кладёшь поверх)
  assets/avatar.png    — серый аватар-силуэт (заглушка; своё фото кладёшь как assets/avatar.jpg)
Запуск один раз: python make_assets.py (нужны numpy и Pillow). Сид фиксированный — картинка всегда одна и та же."""
import numpy as np
from PIL import Image, ImageFilter
W, H = 1080, 1920
yy, xx = np.mgrid[0:H, 0:W].astype(np.float32)


def disc(cx, cy, r):
    d = np.hypot(xx - cx, yy - cy) - r          # <0 внутри
    return d


def wallpaper():
    img = np.full((H, W), 17.0, np.float32)
    img += 10 * (1 - yy / H)                     # чуть светлее сверху
    # круги: (центр x, y, радиус, светлота центра, светлота края)
    for cx, cy, r, a, b in [(1500, 300, 1150, 52, 22), (-250, 1650, 980, 46, 16), (1250, 1500, 620, 40, 14)]:
        d = disc(cx, cy, r)
        inside = d < 0
        t = np.clip(-d / r, 0, 1)                # 0 у края, 1 в центре
        fill = b + (a - b) * (1 - t) ** 1.6      # к краю светлее, к центру темнее — объём «линзы»
        # тень снаружи
        shadow = np.exp(-np.clip(d, 0, None) / 60) * 10 * (~inside)
        img = np.where(inside, fill, img - shadow)
        # тонкий светлый край
        rim = np.exp(-(d / 1.6) ** 2) * 120 + np.exp(-(d / 6) ** 2) * 18
        img = img + rim
    rng = np.random.default_rng(7)
    img += rng.normal(0, 2.2, img.shape)         # зерно
    img = np.clip(img, 0, 255).astype(np.uint8)
    rgb = np.stack([img, img, (img.astype(np.int16) + 2).clip(0, 255).astype(np.uint8)], -1)
    Image.fromarray(rgb).save("assets/bg_ios26.png", optimize=True)


def cover():
    s = 720
    y, x = np.mgrid[0:s, 0:s].astype(np.float32) / s
    r = 30 + 200 * np.exp(-((x - .3) ** 2 + (y - .35) ** 2) / .05)
    g = 40 + 120 * np.exp(-((x - .7) ** 2 + (y - .6) ** 2) / .06)
    b = 80 + 160 * np.exp(-((x - .5) ** 2 + (y - .8) ** 2) / .08)
    im = Image.fromarray(np.clip(np.stack([r, g, b], -1), 0, 255).astype(np.uint8))
    im.filter(ImageFilter.GaussianBlur(18)).save("assets/cover.png", optimize=True)


def avatar():
    s = 400
    y, x = np.mgrid[0:s, 0:s].astype(np.float32)
    bg = 200 + 25 * (1 - y / s)
    head = np.hypot(x - 200, y - 160) < 78
    body = (np.hypot((x - 200) / 1.25, y - 400) < 170)
    v = np.where(head | body, 140.0, bg)
    im = Image.fromarray(np.stack([v, v + 4, v + 10], -1).clip(0, 255).astype(np.uint8))
    im.filter(ImageFilter.GaussianBlur(1.2)).save("assets/avatar.png", optimize=True)


if __name__ == "__main__":
    wallpaper(); cover(); avatar()
    print("готово: assets/bg_ios26.png, cover.png, avatar.png")
