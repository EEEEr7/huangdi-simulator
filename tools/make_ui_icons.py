# -*- coding: utf-8 -*-
"""生成应用内 UI 图标（64x64 画，32x32 输出，供 XIC 2 阶）"""
import os, math
from PIL import Image, ImageDraw

S = 64
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "icon_src")
os.makedirs(OUT, exist_ok=True)

def canvas():
    im = Image.new("L", (S, S), 255)
    return im, ImageDraw.Draw(im)

def save(name, im):
    im = im.resize((32, 32), Image.LANCZOS).point(lambda v: 0 if v < 150 else 255)
    im.save(os.path.join(OUT, name + ".png"))

def hall():
    im, d = canvas()
    d.polygon([(4, 30), (32, 8), (60, 30)], fill=0)
    d.rectangle([10, 30, 54, 36], fill=0)
    for x in (12, 28, 44, 56):
        d.rectangle([x - 3, 36, x + 3, 58], fill=0)
    d.rectangle([4, 58, 60, 62], fill=0)
    save("tab_court", im)

def scroll():
    im, d = canvas()
    # 横展卷轴
    d.rounded_rectangle([10, 16, 54, 48], radius=3, fill=0)
    d.rectangle([16, 22, 48, 42], fill=255)
    for y in (27, 32, 37):
        d.rectangle([20, y, 44, y + 2], fill=0)
    d.rounded_rectangle([2, 12, 14, 52], radius=6, fill=0)
    d.rounded_rectangle([50, 12, 62, 52], radius=6, fill=0)
    d.rectangle([8, 30, 10, 34], fill=255)
    d.rectangle([54, 30, 56, 34], fill=255)
    save("tab_decree", im)

def hairpin():
    im, d = canvas()
    # 宫门：门框 + 垂帘 + 门环
    d.rectangle([12, 8, 52, 60], fill=0)
    d.rectangle([18, 14, 46, 56], fill=255)
    d.rectangle([20, 16, 44, 30], fill=0)      # 帘
    for x in (24, 30, 36, 42):
        d.rectangle([x, 30, x + 2, 40], fill=0)  # 流苏
    d.rectangle([31, 44, 33, 52], fill=0)      # 门缝
    d.ellipse([35, 45, 39, 49], fill=0)        # 环
    save("tab_harem", im)

def tablet():
    im, d = canvas()
    # 乌纱帽：宽帽体 + 展翅 + 帽顶
    d.rectangle([20, 14, 44, 40], fill=0)
    d.pieslice([20, 6, 44, 30], 180, 360, fill=0)
    d.rectangle([26, 4, 38, 10], fill=0)
    d.rectangle([12, 22, 52, 32], fill=0)
    d.rectangle([2, 24, 12, 28], fill=0)
    d.rectangle([52, 24, 62, 28], fill=0)
    d.rectangle([24, 34, 40, 40], fill=255)
    save("tab_courtlist", im)

def banner():
    im, d = canvas()
    d.rectangle([14, 6, 20, 60], fill=0)
    d.polygon([(20, 8), (54, 8), (46, 22), (54, 36), (20, 36)], fill=0)
    d.polygon([(24, 14), (46, 14), (42, 22), (46, 30), (24, 30)], fill=255)
    save("tab_war", im)

def mountain():
    im, d = canvas()
    d.polygon([(2, 56), (22, 18), (36, 44), (44, 30), (62, 56)], fill=0)
    d.rectangle([2, 56, 62, 60], fill=0)
    save("st_guo", im)

def people():
    im, d = canvas()
    d.ellipse([24, 6, 40, 22], fill=0)
    d.polygon([(18, 56), (18, 32), (24, 24), (40, 24), (46, 32), (46, 56)], fill=0)
    d.ellipse([6, 16, 18, 28], fill=0)
    d.polygon([(4, 54), (4, 38), (8, 32), (16, 32), (20, 38), (20, 54)], fill=0)
    d.ellipse([46, 16, 58, 28], fill=0)
    d.polygon([(44, 54), (44, 38), (48, 32), (56, 32), (60, 38), (60, 54)], fill=0)
    save("st_min", im)

def shield():
    im, d = canvas()
    d.polygon([(32, 4), (56, 12), (54, 34), (32, 60), (10, 34), (8, 12)], fill=0)
    d.polygon([(32, 14), (46, 20), (44, 34), (32, 48), (20, 34), (18, 20)], fill=255)
    d.rectangle([29, 20, 35, 40], fill=0)
    save("st_jun", im)

def levy():
    im, d = canvas()
    d.polygon([(32, 4), (56, 12), (54, 34), (32, 60), (10, 34), (8, 12)], fill=0)
    d.polygon([(32, 14), (46, 20), (44, 34), (32, 48), (20, 34), (18, 20)], fill=255)
    d.rectangle([28, 20, 36, 40], fill=0)
    d.rectangle([20, 26, 44, 34], fill=0)
    save("act_levy", im)

def star():
    im, d = canvas()
    pts = []
    for i in range(10):
        r = 28 if i % 2 == 0 else 12
        a = -90 + i * 36
        pts.append((32 + r * math.cos(math.radians(a)), 32 + r * math.sin(math.radians(a))))
    d.polygon(pts, fill=0)
    save("st_wei", im)

def brush():
    im, d = canvas()
    d.line([(44, 8), (56, 20)], fill=0, width=7)
    d.polygon([(42, 12), (52, 22), (24, 50), (12, 56), (16, 44)], fill=0)
    save("st_cai", im)

def jade():
    im, d = canvas()
    d.ellipse([8, 8, 56, 56], fill=0)
    d.ellipse([18, 18, 46, 46], fill=255)
    d.ellipse([27, 27, 37, 37], fill=0)
    save("st_de", im)

def arrow(direction):
    im, d = canvas()
    if direction == "left":
        d.polygon([(46, 8), (46, 56), (10, 32)], fill=0)
    elif direction == "right":
        d.polygon([(18, 8), (18, 56), (54, 32)], fill=0)
    else:
        d.rectangle([10, 27, 46, 37], fill=0)
        d.polygon([(10, 32), (28, 14), (28, 50)], fill=0)
    return im

def check():
    im, d = canvas()
    d.line([(8, 34), (24, 52), (56, 10)], fill=0, width=9)
    save("act_ok", im)

def seal():
    im, d = canvas()
    d.rounded_rectangle([8, 8, 56, 56], radius=6, fill=0)
    d.rectangle([16, 16, 48, 24], fill=255)
    d.rectangle([16, 30, 48, 38], fill=255)
    d.rectangle([22, 34, 26, 48], fill=255)
    save("act_seal", im)

def coin():
    im, d = canvas()
    d.ellipse([6, 6, 58, 58], fill=0)
    d.rectangle([23, 23, 41, 41], fill=255)
    save("act_coin", im)

def sword():
    im, d = canvas()
    d.polygon([(52, 4), (60, 12), (24, 48), (16, 40)], fill=0)
    d.rectangle([10, 40, 24, 46], fill=0)
    d.polygon([(8, 54), (16, 44), (22, 50)], fill=0)
    save("act_sword", im)

def castle():
    im, d = canvas()
    d.rectangle([8, 26, 56, 58], fill=0)
    for x in (8, 22, 38, 52):
        d.rectangle([x, 16, x + 8, 28], fill=0)
    d.rectangle([26, 40, 38, 58], fill=255)
    d.rectangle([16, 34, 22, 42], fill=255)
    d.rectangle([42, 34, 48, 42], fill=255)
    save("act_castle", im)

def crown():
    im, d = canvas()
    d.polygon([(8, 48), (8, 18), (20, 32), (32, 10), (44, 32), (56, 18), (56, 48)], fill=0)
    d.rectangle([8, 52, 56, 60], fill=0)
    save("act_crown", im)

def book():
    im, d = canvas()
    d.rounded_rectangle([14, 4, 50, 60], radius=4, fill=0)
    d.rectangle([20, 6, 24, 58], fill=255)
    d.rectangle([28, 18, 44, 22], fill=255)
    d.rectangle([28, 28, 44, 32], fill=255)
    save("act_book", im)

def play():
    im, d = canvas()
    d.polygon([(18, 6), (56, 32), (18, 58)], fill=0)
    save("act_play", im)

def fan():
    im, d = canvas()
    d.pieslice([6, 2, 58, 54], 180, 360, fill=0)
    d.pieslice([12, 8, 52, 48], 180, 360, fill=255)
    d.rectangle([30, 48, 34, 62], fill=0)
    save("act_fan", im)

def heart():
    im, d = canvas()
    d.ellipse([8, 12, 34, 38], fill=0)
    d.ellipse([30, 12, 56, 38], fill=0)
    d.polygon([(8, 30), (32, 58), (56, 30)], fill=0)
    save("act_heart", im)

def portrait():
    im, d = canvas()
    d.rounded_rectangle([8, 6, 56, 58], radius=6, fill=0)
    d.rounded_rectangle([14, 12, 50, 52], radius=4, fill=255)
    d.ellipse([24, 18, 40, 34], fill=0)
    d.polygon([(18, 52), (46, 52), (42, 38), (22, 38)], fill=0)
    save("act_portrait", im)

def roster():
    im, d = canvas()
    for y in (8, 22, 36, 50):
        d.rectangle([6, y, 44, y + 8], fill=0)
        d.rectangle([48, y + 2, 58, y + 6], fill=0)
    save("act_roster", im)

def pages(direction):
    im, d = canvas()
    d.rectangle([6, 18, 38, 50], fill=0)
    d.rectangle([12, 24, 32, 44], fill=255)
    d.rectangle([22, 6, 52, 38], fill=0)
    d.rectangle([28, 12, 46, 32], fill=255)
    if direction == "up":
        d.polygon([(32, 10), (20, 24), (44, 24)], fill=0)
    else:
        d.polygon([(32, 50), (20, 36), (44, 36)], fill=0)
    save("act_page_" + direction, im)

def help_icon():
    im, d = canvas()
    d.ellipse([6, 6, 58, 58], fill=0)
    d.ellipse([14, 14, 50, 50], fill=255)
    d.arc([22, 16, 40, 34], 180, 20, fill=0, width=7)
    d.rectangle([29, 34, 35, 40], fill=0)
    d.ellipse([27, 44, 37, 54], fill=0)
    save("act_help", im)

for fn in (hall, scroll, hairpin, tablet, banner, mountain, people, shield, levy, star, brush, jade, check, seal, coin, sword, castle, crown, book, play, fan, heart, portrait, roster, help_icon):
    fn()
for dname in ("left", "right", "back"):
    save("act_" + dname, arrow(dname))
for p in ("up", "down"):
    pages(p)
print("icons", len(os.listdir(OUT)))
