
# -*- coding: utf-8 -*-
"""彩色商城封面：暗红金调 + 线刻皇帝烫金，纯代码排版"""
import os
from PIL import Image, ImageDraw, ImageFont, ImageFilter

W, H = 1200, 675
FONT_BD = r"C:\Windows\Fonts\msyhbd.ttc"
FONT_RG = r"C:\Windows\Fonts\msyh.ttc"
OUT = os.path.join(os.path.dirname(__file__), "..", "store-assets")

GOLD = (240, 196, 106)
GOLD_D = (176, 130, 52)
CREAM = (247, 243, 234)
RED = (108, 20, 24)

def font(path, size):
    return ImageFont.truetype(path, size)

def tint(im):
    """把灰度线稿烫成金色：白→透明，深墨→亮金"""
    g = im.convert("L")
    w, h = g.size
    out = Image.new("RGBA", (w, h))
    px = g.load()
    op = out.load()
    for y in range(h):
        for x in range(w):
            v = px[x, y]
            a = 0 if v > 246 else min(255, (246 - v) * 2)
            if a:
                # 越深越接近亮金
                k = (246 - v) / 246.0
                r = int(120 + 130 * k)
                gg = int(88 + 120 * k)
                bb = int(40 + 70 * k)
                op[x, y] = (r, gg, bb, a)
            else:
                op[x, y] = (0, 0, 0, 0)
    return out

def trim(im, pad=0):
    g = im.convert("L")
    w, h = g.size
    px = g.load()
    minx, miny, maxx, maxy = w, h, 0, 0
    for y in range(h):
        for x in range(w):
            if px[x, y] < 245:
                if x < minx: minx = x
                if y < miny: miny = y
                if x > maxx: maxx = x
                if y > maxy: maxy = y
    if maxx <= minx:
        return im
    box = (max(0, minx - pad), max(0, miny - pad), min(w, maxx + 1 + pad), min(h, maxy + 1 + pad))
    return im.crop(box)

def bg_vertical():
    im = Image.new("RGB", (W, H))
    d = ImageDraw.Draw(im)
    for y in range(H):
        t = y / (H - 1)
        r = int(14 + 44 * t)
        g = int(10 + 8 * t)
        b = int(9 + 10 * t)
        d.line([(0, y), (W, y)], fill=(r, g, b))
    return im

def glow(canvas, cx, cy, rad, color, alpha=90):
    layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    steps = 26
    for i in range(steps, 0, -1):
        rr = int(rad * i / steps)
        a = int(alpha * (1 - i / steps) ** 1.6)
        d.ellipse([cx - rr, cy - rr * 0.9, cx + rr, cy + rr * 0.9], fill=color + (a,))
    layer = layer.filter(ImageFilter.GaussianBlur(26))
    canvas.alpha_composite(layer)

def build(name="cover-color-1200x675.jpg", red_side=True):
    canvas = bg_vertical().convert("RGBA")
    glow(canvas, 930, 300, 470, (214, 86, 44), 135)
    # 左侧暗红竖带
    band = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    bd = ImageDraw.Draw(band)
    for x in range(0, 150):
        a = int(120 * (1 - x / 150))
        bd.line([(x, 0), (x, H)], fill=RED + (a,))
    canvas.alpha_composite(band)

    # 皇帝烫金像
    emp = Image.open(os.path.join(os.path.dirname(__file__), "..", "art", "raw", "p_emp.png"))
    emp = trim(emp.convert("L"), 4)
    # 裁到胸像：让人物更近、更有压迫感（保留冕冠与龙袍胸口）
    cw, ch = emp.size
    emp = emp.crop((0, 0, cw, int(ch * 0.62)))
    eh = 690
    ew = int(emp.width * eh / emp.height)
    emp_r = emp.resize((ew, eh), Image.LANCZOS)
    gold_emp = tint(emp_r)
    # 底部淡出
    fade = Image.new("L", (ew, eh), 255)
    fd = ImageDraw.Draw(fade)
    for y in range(eh - 110, eh):
        k = int(255 * (eh - y) / 110)
        fd.line([(0, y), (ew, y)], fill=k)
    alpha = gold_emp.split()[3].point(lambda a: a)
    alpha = Image.composite(alpha, Image.new("L", (ew, eh), 0), fade)
    gold_emp.putalpha(alpha)
    ex = W - ew + 6
    canvas.alpha_composite(gold_emp, (ex, H - eh - 6))

    # 背景龙纹印章（淡金）
    try:
        sei = Image.open(os.path.join(os.path.dirname(__file__), "..", "art", "raw", "app_icon_s.png")).convert("L")
        sei = trim(sei, 2)
        sw = 520
        sh = int(sei.height * sw / sei.width)
        sei = sei.resize((sw, sh), Image.LANCZOS).rotate(-8, expand=True, fillcolor=255)
        gold_sei = tint(sei)
        gold_sei.putalpha(gold_sei.split()[3].point(lambda a: int(a * 0.12)))
        canvas.alpha_composite(gold_sei, (700, 30))
    except Exception as e:
        print("seal skip", e)

    # 人物外缘朱红轮廓光
    base = Image.new("L", (ew + 80, eh + 80), 0)
    base.paste(gold_emp.split()[3], (40, 40))
    grow = base.filter(ImageFilter.MaxFilter(9)).filter(ImageFilter.GaussianBlur(10))
    ring = Image.eval(base, lambda v: 0)
    ring = Image.composite(grow, ring, base.point(lambda v: 0 if v > 8 else 255))
    rim_glow = Image.new("RGBA", ring.size, (238, 96, 44, 255))
    rim_glow.putalpha(ring.point(lambda v: int(v * 0.9)))
    canvas.alpha_composite(rim_glow, (ex - 40, H - eh - 6 - 40))

    # 左上金龙印
    try:
        ic = Image.open(os.path.join(os.path.dirname(__file__), "..", "art", "raw", "app_icon_s.png")).convert("L")
        ic = trim(ic, 4).resize((62, 62), Image.LANCZOS)
        gold_ic = tint(ic)
        canvas.alpha_composite(gold_ic, (60, 34))
    except Exception as e:
        print("icon skip", e)

    # 细金线分隔
    d = ImageDraw.Draw(canvas)
    d.line([(60, 120), (60 + 470, 120)], fill=GOLD_D + (180,), width=2)

    # 标题
    d.text((60, 156), "皇帝成长计划", font=font(FONT_BD, 86), fill=CREAM)
    # 标题下的金色渐隐条
    for i in range(6):
        d.line([(62, 258 + i), (62 + 560, 258 + i)], fill=GOLD)
    d.text((62, 282), "一 部 冷 峻 的 宫 廷 账 簿", font=font(FONT_RG, 27), fill=GOLD)
    d.line([(62, 322), (62 + 560, 322)], fill=GOLD_D + (200,), width=2)

    # 副标与卖点
    d.text((62, 344), "上朝理政 · 后宫立储 · 军国征伐", font=font(FONT_RG, 28), fill=(226, 220, 208))
    feats = ["四十道折子，每月一决", "七百人名册，人人有传", "九种结局，六维定国运"]
    y = 404
    for t in feats:
        d.rectangle([62, y + 10, 72, y + 20], fill=GOLD)
        d.text((88, y), t, font=font(FONT_RG, 27), fill=CREAM)
        y += 52

    # 底注
    d.text((62, 596), "横屏 800×480 · 单机 · 自动存档", font=font(FONT_RG, 21), fill=(176, 168, 158))
    # 右下角印章式标签

    # 暗角
    vig = Image.new("L", (W, H), 0)
    vd = ImageDraw.Draw(vig)
    vd.ellipse([-260, -220, W + 260, H + 220], fill=255)
    vig = vig.filter(ImageFilter.GaussianBlur(120))
    dark = Image.new("RGBA", (W, H), (0, 0, 0, 255))
    dark.putalpha(vig.point(lambda v: int((255 - v) * 0.55)))
    canvas.alpha_composite(dark)

    out = os.path.join(OUT, name)
    canvas.convert("RGB").save(out, quality=92)
    print("cover", out)
    return out

if __name__ == "__main__":
    build()
