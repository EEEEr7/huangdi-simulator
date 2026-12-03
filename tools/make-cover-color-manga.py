# -*- coding: utf-8 -*-
"""彩色漫画皇帝 + 新背景（两种）合成 1200x675 封面"""
import os
from PIL import Image, ImageDraw, ImageFilter

W, H = 1200, 675
HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.join(HERE, "..")
OUT = os.path.join(ROOT, "store-assets")

def load(rel):
    return Image.open(os.path.join(ROOT, rel)).convert("RGBA")

def fit(im, w, h):
    s = max(w / im.width, h / im.height)
    r = im.resize((round(im.width * s), round(im.height * s)), Image.LANCZOS)
    return r.crop(((r.width - w) // 2, (r.height - h) // 2, (r.width - w) // 2 + w, (r.height - h) // 2 + h))

def cutout(im):
    g = im.convert("L")
    binm = g.point(lambda v: 255 if v >= 240 else 0)
    for seed in [(0, 0), (binm.width - 1, 0), (0, binm.height - 1), (binm.width - 1, binm.height - 1)]:
        if binm.getpixel(seed) == 255:
            ImageDraw.floodfill(binm, seed, 128, thresh=10)
    alpha = binm.point(lambda v: 0 if v == 128 else 255)
    # 羽化边缘 1px，避免锯齿
    alpha = alpha.filter(ImageFilter.GaussianBlur(0.6))
    im = im.copy(); im.putalpha(alpha)
    return im

def compose(bg_rel, mirror, emp_cx, emp_h, out_name, glow=True):
    bg = fit(load(bg_rel), W, H)
    if mirror:
        bg = bg.transpose(Image.FLIP_LEFT_RIGHT)
    canvas = bg.copy()

    emp = cutout(load(".tmp/gen/color1_0.png"))
    eh = emp_h
    ew = round(emp.width * eh / emp.height)
    emp = emp.resize((ew, eh), Image.LANCZOS)

    # 底部渐隐
    fade = Image.new("L", (ew, eh), 255)
    fd = ImageDraw.Draw(fade)
    fh = int(eh * 0.12)
    for y in range(eh - fh, eh):
        fd.line([(0, y), (ew, y)], fill=int(255 * (eh - y) / fh))
    a = Image.composite(emp.split()[3], Image.new("L", (ew, eh), 0), fade)
    emp.putalpha(a)

    ex = emp_cx - ew // 2
    ey = H - eh + 6

    if glow:
        g = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        gd = ImageDraw.Draw(g)
        gd.ellipse([ex + ew * 0.12, ey - 40, ex + ew * 0.95, H + 40], fill=(232, 150, 60, 120))
        g = g.filter(ImageFilter.GaussianBlur(70))
        canvas.alpha_composite(g)

    canvas.alpha_composite(emp, (ex, ey))
    canvas.convert("RGB").save(os.path.join(OUT, out_name), quality=95)
    print("cover", out_name)

if __name__ == "__main__":
    compose(".tmp/gen/bgA_0.png", False, 330, 640, "cover-cm-dark-1200x675.jpg", glow=True)
    compose(".tmp/gen/bgB_0.png", True, 900, 630, "cover-cm-light-1200x675.jpg", glow=False)
