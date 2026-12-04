# -*- coding: utf-8 -*-
"""朝会等场景内 UI 物件（程序化墨线素材），输出 PNG 供 make_xic 转换"""
import os, math
from PIL import Image, ImageDraw

S = 3  # 超采样
OUT = os.path.join(".tmp", "sceneui")
os.makedirs(OUT, exist_ok=True)

def canvas(w, h):
    im = Image.new("L", (w * S, h * S), 255)
    return im, ImageDraw.Draw(im)

def save(im, name):
    im.resize((im.width // S, im.height // S), Image.LANCZOS).save(os.path.join(OUT, name + ".png"))

def scroll():
    w, h = 560, 150
    im, d = canvas(w, h)
    def rr(x, y, ww, hh, r, fill=None, outline=0, width=3):
        d.rounded_rectangle([x*S, y*S, (x+ww)*S, (y+hh)*S], r*S, fill=fill, outline=outline, width=width*S)
    # 纸面（两端留出轴）
    d.rectangle([36*S, 18*S, (w-36)*S, (h-18)*S], fill=255, outline=0, width=3*S)
    d.line([36*S, 18*S, 36*S, (h-18)*S], fill=0, width=3*S)
    d.line([(w-36)*S, 18*S, (w-36)*S, (h-18)*S], fill=0, width=3*S)
    # 纸边毛边
    for x in range(40, w-40, 7):
        d.line([x*S, 18*S, (x+3)*S, 18*S], fill=120, width=1*S)
        d.line([x*S, (h-18)*S, (x+3)*S, (h-18)*S], fill=120, width=1*S)
    # 左右木轴
    for x0 in (6, w-22):
        rr(x0, 6, 16, h-12, 8, fill=40, outline=0)
        rr(x0-2, 2, 20, 10, 5, fill=0, outline=0)
        rr(x0-2, h-12, 20, 10, 5, fill=0, outline=0)
        d.line([(x0+8)*S, 14*S, (x0+8)*S, (h-14)*S], fill=200, width=1*S)
    save(im, "scroll")

def strip():
    w, h = 480, 56
    im, d = canvas(w, h)
    pts = [(2,6),(w-3,4),(w-6,10),(w-2,h-8),(w-8,h-3),(6,h-5),(3,h-12),(5,14)]
    d.polygon([(x*S, y*S) for x, y in pts], fill=255)
    d.line([(x*S, y*S) for x, y in pts] + [(2*S, 6*S)], fill=0, width=3*S)
    # 只在两侧留短纹理，中间保持干净，避免线穿字
    for y in range(14, h-8, 6):
        d.line([10*S, y*S, 34*S, y*S], fill=190, width=1*S)
        d.line([(w-34)*S, y*S, (w-12)*S, y*S], fill=190, width=1*S)
    save(im, "strip")
    # 反白版
    inv = Image.eval(im, lambda v: 255 - v)
    save(inv, "strip_on")

def plaque():
    w, h = 160, 48
    im, d = canvas(w, h)
    d.rounded_rectangle([1*S, 6*S, (w-1)*S, (h-2)*S], 4*S, fill=255, outline=0, width=3*S)
    # 只在两端做木纹短划，中间留白写字
    for yy in (14, 24, 34):
        d.line([6*S, yy*S, 26*S, yy*S], fill=150, width=1*S)
        d.line([(w-26)*S, yy*S, (w-6)*S, yy*S], fill=150, width=1*S)
    # 挂环
    d.ellipse([(w//2-6)*S, 0, (w//2+6)*S, 10*S], outline=0, width=3*S)
    save(im, "plaque")
    save(Image.eval(im, lambda v: 255 - v), "plaque_on")

def banner():
    w, h = 120, 160
    im, d = canvas(w, h)
    d.line([18*S, 2*S, 18*S, (h-2)*S], fill=0, width=5*S)
    d.ellipse([14*S, 0, 22*S, 8*S], fill=0)
    pts = [(26,18),(110,14),(106,74),(112,96),(104,120),(108,142),(96,152),(30,146)]
    d.polygon([(x*S, y*S) for x, y in pts], fill=255)
    d.line([(26*S,18*S),(110*S,14*S)], fill=0, width=3*S)
    d.line([(110*S,14*S),(106*S,74*S)], fill=0, width=3*S)
    d.line([(106*S,74*S),(112*S,96*S)], fill=0, width=3*S)
    d.line([(112*S,96*S),(104*S,120*S)], fill=0, width=3*S)
    d.line([(104*S,120*S),(108*S,142*S)], fill=0, width=3*S)
    d.line([(108*S,142*S),(96*S,152*S)], fill=0, width=3*S)
    d.line([(96*S,152*S),(30*S,146*S)], fill=0, width=3*S)
    d.line([(30*S,146*S),(26*S,18*S)], fill=0, width=3*S)
    for i in range(4):
        d.line([(40+i*16)*S, 24*S, (44+i*16)*S, 66*S], fill=150, width=1*S)
    save(im, "banner")
    save(Image.eval(im, lambda v: 255 - v), "banner_on")

def seal():
    w = 96
    im, d = canvas(w, w)
    d.rounded_rectangle([6*S, 10*S, 90*S, 94*S], 8*S, fill=255, outline=0, width=4*S)
    d.rounded_rectangle([12*S, 16*S, 84*S, 88*S], 4*S, outline=0, width=3*S)
    # 印钮（环）
    d.ellipse([36*S, 2*S, 60*S, 22*S], outline=0, width=4*S)
    # 抽象篆纹（无字）
    d.arc([22*S, 26*S, 74*S, 78*S], 200, 340, fill=0, width=4*S)
    d.arc([30*S, 34*S, 66*S, 70*S], 20, 160, fill=0, width=4*S)
    d.line([48*S, 26*S, 48*S, 78*S], fill=0, width=3*S)
    save(im, "seal")

def fan():
    w = 120
    im, d = canvas(w, w)
    cx, cy, r = 60, 54, 44
    d.ellipse([(cx-r)*S, (cy-r)*S, (cx+r)*S, (cy+r)*S], outline=0, width=4*S)
    d.ellipse([(cx-r+8)*S, (cy-r+8)*S, (cx+r-8)*S, (cy+r-8)*S], outline=0, width=2*S)
    for k in range(9):
        a = math.radians(200 + k * 20)
        d.line([cx*S, cy*S, (cx + r*math.cos(a))*S, (cy + r*math.sin(a))*S], fill=0, width=2*S)
    d.line([cx*S, (cy+r-2)*S, cx*S, 116*S], fill=0, width=5*S)
    save(im, "fan")

def token():
    w, h = 120, 72
    im, d = canvas(w, h)
    d.rounded_rectangle([2*S, 8*S, (w-2)*S, (h-8)*S], 6*S, fill=255, outline=0, width=4*S)
    for x in (2, w-2):
        pass
    d.ellipse([(w//2-8)*S, (h//2-8)*S, (w//2+8)*S, (h//2+8)*S], outline=0, width=3*S)
    for x0 in (16, w-24):
        d.line([x0*S, 16*S, (x0+8)*S, 22*S], fill=0, width=3*S)
        d.line([(x0+8)*S, 22*S, x0*S, 30*S], fill=0, width=3*S)
    save(im, "token")

for f in (scroll, strip, plaque, banner, seal, fan, token):
    f()
print("done", sorted(os.listdir(OUT)))
