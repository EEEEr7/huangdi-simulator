# -*- coding: utf-8 -*-
"""无字社稷图：金銮殿版画背景 + 皇帝墨线立绘，无任何文字"""
import os
from PIL import Image, ImageDraw, ImageFilter

W, H = 1200, 675
HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "..", "store-assets")
INK = (20, 16, 13)
RED = (176, 50, 36)
PAPER = (250, 245, 235)

def cut_out(path, keep_gray=True):
    im = Image.open(path).convert("L")
    w, h = im.size
    px = im.load()
    minx, miny, maxx, maxy = w, h, 0, 0
    for y in range(h):
        for x in range(w):
            if px[x, y] < 242:
                minx, miny = min(minx, x), min(miny, y)
                maxx, maxy = max(maxx, x), max(maxy, y)
    im = im.crop((minx, miny, maxx + 1, maxy + 1))
    a = im.point(lambda v: 0 if v > 238 else min(255, int((238 - v) * 1.55)))
    return im, a

def main():
    # 背景：金銮殿（版画）
    bg = Image.open(os.path.join(HERE, "..", "art", "raw", "t_throne.png")).convert("L")
    s = max(W / bg.width, H / bg.height)
    bg = bg.resize((int(bg.width * s), int(bg.height * s)), Image.LANCZOS)
    left = (bg.width - W) // 2
    top = int((bg.height - H) * 0.42)
    bg = bg.crop((left, top, left + W, top + H))
    # 提亮 + 暖纸色
    bg = bg.point(lambda v: int(255 - (255 - v) * 0.72))
    paper = Image.new("RGB", (W, H), PAPER)
    canvas = Image.blend(bg.convert("RGB"), paper, 0.18).convert("RGBA")

    # （无文字，朱红只做边饰）

    # 皇帝立绘
    emp, alpha = cut_out(os.path.join(HERE, "..", "art", "raw", "hs_a3_0.png"))
    cw, ch = emp.size
    emp = emp.crop((0, 0, cw, int(ch * 0.82)))
    alpha = alpha.crop((0, 0, cw, int(ch * 0.82)))
    eh = 660
    ew = int(emp.width * eh / emp.height)
    emp = emp.resize((ew, eh), Image.LANCZOS)
    alpha = alpha.resize((ew, eh), Image.LANCZOS)
    # 底部渐隐
    fade = Image.new("L", (ew, eh), 255)
    fd = ImageDraw.Draw(fade)
    for y in range(eh - 110, eh):
        fd.line([(0, y), (ew, y)], fill=int(255 * (eh - y) / 110))
    alpha = Image.composite(alpha, Image.new("L", (ew, eh), 0), fade)

    # 人物背后宣纸光晕，压住背景细节
    halo = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    hd = ImageDraw.Draw(halo)
    hd.ellipse([W - ew - 130, 40, W + 60, H + 60], fill=PAPER + (150,))
    halo = halo.filter(ImageFilter.GaussianBlur(70))
    canvas.alpha_composite(halo)

    black = Image.new("RGB", (ew, eh), INK)
    canvas.paste(black, (W - ew + 18, H - eh + 4), alpha)

    # 朱红竖线收边（左侧）
    d = ImageDraw.Draw(canvas)
    d.rectangle([0, 0, 10, H], fill=RED + (230,))
    # 底部朱红细线
    d.line([(0, H - 6), (W, H - 6)], fill=RED + (120,), width=2)

    out = os.path.join(OUT, "cover-jiangshan-1200x675.jpg")
    canvas.convert("RGB").save(out, quality=94)
    print("art", out)

if __name__ == "__main__":
    main()
