# -*- coding: utf-8 -*-
"""无字群像封面：左侧战场与武将、妃嫔，右侧皇帝"""
import os
from PIL import Image, ImageDraw, ImageFilter

W, H = 1200, 675
HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.join(HERE, "..")
OUT = os.path.join(ROOT, "store-assets")
INK = (20, 16, 13)
RED = (176, 50, 36)
PAPER = (250, 245, 235)

def cut(path, top=0.0, bottom=1.0):
    im = Image.open(path).convert("L")
    w, h = im.size
    px = im.load()
    minx, miny, maxx, maxy = w, h, 0, 0
    for y in range(h):
        for x in range(w):
            if px[x, y] < 240:
                minx, miny = min(minx, x), min(miny, y)
                maxx, maxy = max(maxx, x), max(maxy, y)
    im = im.crop((minx, miny, maxx + 1, maxy + 1))
    w, h = im.size
    im = im.crop((0, int(h * top), w, int(h * bottom)))

    # 从四边泛洪找“外部白底”，只让它透明；人物内部的白色（皮肤/高光）保留
    binm = im.point(lambda v: 255 if v >= 244 else 0)
    for seed in [(0, 0), (binm.width - 1, 0), (0, binm.height - 1), (binm.width - 1, binm.height - 1)]:
        if binm.getpixel(seed) == 255:
            ImageDraw.floodfill(binm, seed, 128, thresh=8)
    alpha = binm.point(lambda v: 0 if v == 128 else 255)
    rgb = Image.new("L", im.size, 250)
    rgb.paste(im.point(lambda v: 255 if v >= 244 else v), (0, 0), alpha)
    return rgb, alpha

def place(canvas, path, cx, bottom, height, top=0.0, cut_bottom=1.0, fade=0.16):
    im, a = cut(path, top, cut_bottom)
    w = int(im.width * height / im.height)
    im = im.resize((w, height), Image.LANCZOS)
    a = a.resize((w, height), Image.LANCZOS)
    fd = Image.new("L", (w, height), 255)
    d = ImageDraw.Draw(fd)
    fh = int(height * fade)
    for y in range(height - fh, height):
        d.line([(0, y), (w, y)], fill=int(255 * (height - y) / fh))
    a = Image.composite(a, Image.new("L", (w, height), 0), fd)
    layer = Image.merge("RGBA", (im, im, im, a))
    canvas.alpha_composite(layer, (int(cx - w / 2), int(bottom - height)))

def main():
    # 背景：战场，提亮并暖化
    bg = Image.open(os.path.join(ROOT, "art", "raw", "s_war.png")).convert("L")
    bw, bh = bg.size
    bb = bg.point(lambda v: 255 if v < 240 else 0).getbbox()
    if bb:
        bg = bg.crop((max(0, bb[0] - 20), max(0, bb[1] - 20), min(bw, bb[2] + 20), min(bh, bb[3] + 20)))
    s = max(W / bg.width, H / bg.height)
    bg = bg.resize((int(bg.width * s), int(bg.height * s)), Image.LANCZOS)
    bg = bg.crop(((bg.width - W) // 2, int((bg.height - H) * 0.62), (bg.width - W) // 2 + W, int((bg.height - H) * 0.45) + H))
    bg = bg.point(lambda v: int(255 - (255 - v) * 0.70))
    paper = Image.new("RGB", (W, H), PAPER)
    canvas = Image.blend(bg.convert("RGB"), paper, 0.12).convert("RGBA")

    # 朱红日轮（左上留白处）
    sun = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    sd = ImageDraw.Draw(sun)
    sd.ellipse([110, 74, 352, 316], fill=(198, 62, 42, 210))
    sun = sun.filter(ImageFilter.GaussianBlur(1))
    canvas.alpha_composite(sun)

    # 顶部朱红天光
    glow = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow)
    gd.rectangle([0, 0, W, 190], fill=RED + (26,))
    glow = glow.filter(ImageFilter.GaussianBlur(60))
    canvas.alpha_composite(glow)

    # 左侧武将：一老一壮，错落
    place(canvas, os.path.join(ROOT, "art", "raw", "m17_0.png"), 120, 664, 392, 0.02, 0.90)
    place(canvas, os.path.join(ROOT, "art", "raw", "m2_0.png"), 322, 652, 366, 0.02, 0.90)

    # 中间妃嫔：戎装与胡服，退后半步
    place(canvas, os.path.join(ROOT, "art", "raw", "c19_0.png"), 486, 632, 330, 0.02, 0.90)
    place(canvas, os.path.join(ROOT, "art", "raw", "c12_0.png"), 614, 640, 336, 0.02, 0.90)

    # 右侧皇帝：最大
    place(canvas, os.path.join(ROOT, "art", "raw", "hs_a3_0.png"), 1002, 672, 648, 0.0, 0.84, fade=0.13)

    # 左侧朱红边 + 底部朱线
    d = ImageDraw.Draw(canvas)
    d.rectangle([0, 0, 9, H], fill=RED + (220,))
    d.line([(0, H - 5), (W, H - 5)], fill=RED + (110,), width=2)

    out = os.path.join(OUT, "cover-cast-1200x675.jpg")
    canvas.convert("RGB").save(out, quality=94)
    print("art", out)

if __name__ == "__main__":
    main()
