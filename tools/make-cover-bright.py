# -*- coding: utf-8 -*-
"""暖纸底彩色封面：墨线皇帝 + 朱红金饰，明亮不阴暗"""
import os
from PIL import Image, ImageDraw, ImageFont, ImageFilter

W, H = 1200, 675
BD = r"C:\Windows\Fonts\msyhbd.ttc"
RG = r"C:\Windows\Fonts\msyh.ttc"
HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "..", "store-assets")

INK = (26, 21, 17)
VERM = (168, 44, 34)
GOLD = (198, 150, 66)
PAPER_TOP = (250, 244, 232)
PAPER_BOT = (238, 226, 203)

def font(p, s):
    return ImageFont.truetype(p, s)

def trim_white(im, pad=0):
    g = im.convert("L")
    w, h = g.size
    px = g.load()
    minx, miny, maxx, maxy = w, h, 0, 0
    for y in range(h):
        for x in range(w):
            if px[x, y] < 244:
                minx, miny = min(minx, x), min(miny, y)
                maxx, maxy = max(maxx, x), max(maxy, y)
    if maxx <= minx:
        return im
    return im.crop((max(0, minx - pad), max(0, miny - pad), min(w, maxx + 1 + pad), min(h, maxy + 1 + pad)))

def main():
    canvas = Image.new("RGB", (W, H), PAPER_TOP)
    d = ImageDraw.Draw(canvas)
    for y in range(H):
        t = y / (H - 1)
        c = tuple(int(PAPER_TOP[i] + (PAPER_BOT[i] - PAPER_TOP[i]) * t) for i in range(3))
        d.line([(0, y), (W, y)], fill=c)

    # 右侧朱红圆光
    halo = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    hd = ImageDraw.Draw(halo)
    for i in range(30, 0, -1):
        r = int(330 * i / 30)
        a = int(26 * (1 - i / 30) ** 1.4)
        hd.ellipse([960 - r, 330 - r, 960 + r, 660 + r], fill=VERM + (a,))
    halo = halo.filter(ImageFilter.GaussianBlur(30))
    canvas = Image.alpha_composite(canvas.convert("RGBA"), halo)

    # 皇帝墨线像
    emp = trim_white(Image.open(os.path.join(HERE, "..", "art", "raw", "hs_a3_0.png")).convert("L"), 6)
    cw, ch = emp.size
    emp = emp.crop((0, 0, cw, int(ch * 0.78)))
    eh = 648
    ew = int(emp.width * eh / emp.height)
    emp = emp.resize((ew, eh), Image.LANCZOS)
    mask = Image.new("L", (ew, eh), 255)
    md = ImageDraw.Draw(mask)
    for y in range(eh - 120, eh):
        md.line([(0, y), (ew, y)], fill=int(255 * (eh - y) / 120))
    canvas.paste(Image.merge("RGB", (emp, emp, emp)), (W - ew + 6, H - eh + 6), mask)

    # 龙纹水印（淡金）
    try:
        sei = trim_white(Image.open(os.path.join(HERE, "..", "art", "raw", "app_icon_s.png")).convert("L"), 3)
        sw = 420
        sei = sei.resize((sw, int(sei.height * sw / sei.width)), Image.LANCZOS).rotate(-10, expand=True, fillcolor=255)
        gold = Image.new("RGBA", sei.size, GOLD + (40,))
        gold.putalpha(sei.point(lambda v: int((255 - v) * 0.12)))
        canvas.alpha_composite(gold, (620, -30))
    except Exception as e:
        print("seal skip", e)

    d = ImageDraw.Draw(canvas)
    # 左侧朱红色竖条
    d.rectangle([0, 0, 12, H], fill=VERM)
    # 顶部金线
    d.line([(64, 58), (620, 58)], fill=GOLD, width=2)
    # 小金龙印
    try:
        ic = trim_white(Image.open(os.path.join(HERE, "..", "art", "raw", "app_icon_s.png")).convert("L"), 4).resize((54, 54), Image.LANCZOS)
        canvas.paste(Image.merge("RGB", (ic, ic, ic)), (64, 74), ic.point(lambda v: 255 - v))
    except Exception:
        pass

    d.text((140, 70), "一 部 冷 峻 的 宫 廷 账 簿", font=font(RG, 24), fill=VERM)
    d.text((62, 156), "皇帝成长计划", font=font(BD, 96), fill=INK)
    d.line([(64, 276), (64 + 560, 276)], fill=GOLD, width=3)
    d.text((64, 300), "上朝理政 · 后宫立储 · 军国征伐", font=font(RG, 28), fill=(88, 74, 60))

    feats = ["四十道折子，每月一决", "七百人名册，人人有传", "九种结局，六维定国运"]
    y = 364
    for t in feats:
        d.rectangle([64, y + 9, 76, y + 21], fill=VERM)
        d.text((92, y), t, font=font(RG, 27), fill=INK)
        y += 52

    d.text((64, 596), "横屏 800×480 · 单机 · 自动存档", font=font(RG, 21), fill=(120, 106, 92))
    # 右下朱印
    d.rectangle([1044, 588, 1136, 640], outline=VERM, width=3)
    d.text((1056, 598), "承 平", font=font(BD, 30), fill=VERM)

    out = os.path.join(OUT, "cover-bright-1200x675.jpg")
    canvas.convert("RGB").save(out, quality=93)
    print("cover", out)

if __name__ == "__main__":
    main()
