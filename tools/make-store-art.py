#!/usr/bin/env python
# -*- coding: utf-8 -*-
"""生成商店素材：512 图标、1200x675 封面、88/200x150 设备图标、3 张 1440x2400 详情图。
输入：project-files 与 art/raw 现成黑白素材 + .tmp/shot-*.png 真实截图。
所有中文由代码绘制，不使用生图模型写小字。
"""
import os
from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
RAW = os.path.join(ROOT, "art", "raw")
TMP = os.path.join(ROOT, ".tmp")
OUT = os.path.join(ROOT, "store-assets")
os.makedirs(OUT, exist_ok=True)

FONT_BD = "C:/Windows/Fonts/msyhbd.ttc"
FONT_RG = "C:/Windows/Fonts/msyh.ttc"


def font(path, size):
    return ImageFont.truetype(path, size)


def trim_white(im, thresh=245):
    g = im.convert("L")
    mask = g.point(lambda v: 255 if v < thresh else 0)
    box = mask.getbbox()
    return im.crop(box) if box else im


def fit(im, w, h):
    im = trim_white(im)
    r = min(w / im.width, h / im.height)
    return im.resize((max(1, int(im.width * r)), max(1, int(im.height * r))), Image.LANCZOS)


def sealed_dragon(size):
    src = Image.open(os.path.join(RAW, "app_icon_s.png")).convert("L")
    src = trim_white(src)
    # 方形白底，龙纹居中留 6% 边
    pad = int(size * 0.06)
    canvas = Image.new("L", (size, size), 255)
    inner = size - pad * 2
    r = min(inner / src.width, inner / src.height)
    img = src.resize((int(src.width * r), int(src.height * r)), Image.LANCZOS)
    canvas.paste(img, ((size - img.width) // 2, (size - img.height) // 2))
    return canvas.convert("RGB")


def make_icons():
    icon = sealed_dragon(512)
    icon.save(os.path.join(OUT, "icon-512.png"))
    sealed_dragon(88).save(os.path.join(OUT, "device-icon-88.png"))
    # 200x150 设备图标：白底，龙纹居中不裁切
    src = trim_white(Image.open(os.path.join(RAW, "app_icon_s.png")).convert("L"))
    canvas = Image.new("L", (200, 150), 255)
    r = min(180 / src.width, 136 / src.height)
    img = src.resize((int(src.width * r), int(src.height * r)), Image.LANCZOS)
    canvas.paste(img, ((200 - img.width) // 2, (150 - img.height) // 2))
    canvas.convert("RGB").save(os.path.join(OUT, "device-icon-200x150.png"))
    print("icons ok")


def make_cover():
    W, H = 1200, 675
    canvas = Image.new("RGB", (W, H), (255, 255, 255))
    d = ImageDraw.Draw(canvas)

    # 右侧皇帝立绘
    emp = trim_white(Image.open(os.path.join(RAW, "p_emp.png")).convert("L"))
    eh = 640
    ew = int(emp.width * eh / emp.height)
    emp = emp.resize((ew, eh), Image.LANCZOS)
    ex = W - ew - 24
    if ex < 660:
        ex = 660
    mask = emp.point(lambda v: 255 if v < 248 else 0)
    canvas.paste(emp, (ex, H - eh - 8), mask)

    # 左侧品牌章
    dragon = sealed_dragon(92)
    canvas.paste(dragon, (64, 60), None)

    d.text((176, 66), "一部冷峻的宫廷账簿", font=font(FONT_RG, 28), fill=60)
    d.text((64, 180), "皇帝成长计划", font=font(FONT_BD, 88), fill=0)
    d.line([(66, 296), (600, 296)], fill=0, width=4)
    d.text((66, 318), "上朝理政 · 后宫立储 · 军国征伐", font=font(FONT_RG, 30), fill=40)

    feats = ["四十道折子，每月一决", "七百人名册，人人有传", "九种结局，六维定国运"]
    y = 392
    for t in feats:
        d.rectangle([66, y + 12, 78, y + 24], fill=0)
        d.text((94, y), t, font=font(FONT_RG, 26), fill=30)
        y += 54

    d.text((66, 620), "横屏 800×480 · 单机 · 自动存档", font=font(FONT_RG, 22), fill=90)
    canvas.save(os.path.join(OUT, "cover-1200x675.jpg"), quality=92)
    print("cover ok")


def detail_page(idx, shot, heading, caption, bullets):
    W, H = 1440, 2400
    canvas = Image.new("RGB", (W, H), (255, 255, 255))
    d = ImageDraw.Draw(canvas)

    dragon = sealed_dragon(96)
    canvas.paste(dragon, (96, 88))
    d.text((216, 104), "皇帝成长计划", font=font(FONT_BD, 44), fill=0)
    d.line([(96, 206), (W - 96, 206)], fill=0, width=3)

    d.text((96, 260), heading, font=font(FONT_BD, 78), fill=0)
    d.text((98, 372), caption, font=font(FONT_RG, 36), fill=50)

    # 截图卡片
    im = Image.open(os.path.join(TMP, shot)).convert("L")
    sw = 1240
    sh = int(im.height * sw / im.width)
    im = im.resize((sw, sh), Image.LANCZOS).convert("RGB")
    sx = (W - sw) // 2
    sy = 470
    d.rectangle([sx - 6, sy - 6, sx + sw + 6, sy + sh + 6], fill=0)
    canvas.paste(im, (sx, sy))

    y = sy + sh + 70
    d.text((96, y), "本页看点", font=font(FONT_BD, 40), fill=0)
    y += 74
    for t in bullets:
        d.rectangle([100, y + 14, 120, y + 34], fill=0)
        d.text((146, y), t, font=font(FONT_RG, 38), fill=25)
        y += 66

    # 怎么开始：三步
    d.line([(96, 1580), (W - 96, 1580)], fill=0, width=2)
    d.text((96, 1622), "怎么开始", font=font(FONT_BD, 44), fill=0)
    steps = ["选年号与难度，开始新政", "每月批一道折子，选项各有代价", "结算看粮草银两，再入下月"]
    sy2 = 1712
    for i, t in enumerate(steps):
        cx, cy = 128, sy2 + i * 92 + 28
        d.ellipse([cx - 26, cy - 26, cx + 26, cy + 26], outline=0, width=4)
        num = str(i + 1)
        tw = d.textlength(num, font=font(FONT_BD, 34))
        d.text((cx - tw / 2, cy - 24), num, font=font(FONT_BD, 34), fill=0)
        d.text((190, sy2 + i * 92), t, font=font(FONT_RG, 40), fill=20)

    d.text((96, 2010), "每一道折子都有代价：赈灾耗银，征兵伤民，修仙误国。",
           font=font(FONT_RG, 34), fill=45)
    d.text((96, 2062), "撑过十年，史官自有评说。", font=font(FONT_RG, 34), fill=45)

    # 页尾
    d.line([(96, H - 150), (W - 96, H - 150)], fill=0, width=2)
    d.text((96, H - 118), "横屏墨水屏 · 单机养成", font=font(FONT_RG, 30), fill=80)
    pg = "%d / 3" % idx
    tw = d.textlength(pg, font=font(FONT_RG, 32))
    d.text((W - 96 - tw, H - 120), pg, font=font(FONT_RG, 32), fill=80)
    canvas.save(os.path.join(OUT, "screenshot-%d.jpg" % idx), quality=90)
    print("detail", idx, "ok")


def make_details():
    detail_page(
        1, "shot-court.png", "御案批红", "每月一道折子，批红定天下",
        ["四十道事件折子，选项各有代价", "国势、民心、军心、威望、才略、德行", "批完入结算，粮草银两当月变化"],
    )
    detail_page(
        2, "shot-roster.png", "后宫 · 名册", "三百妃嫔，各有容才德与小传",
        ["三百妃嫔、四百大臣，人人独立属性与小传", "按派系、家世筛选，征辟或选入", "选中谁，左栏就是谁的立绘与参数"],
    )
    detail_page(
        3, "shot-war.png", "军国大事", "征伐、和亲、戍边，胜算与代价一目了然",
        ["三国边患，敌众我寡各不同", "胜算随兵力、库银、才略浮动", "战端一开，非胜即负"],
    )


if __name__ == "__main__":
    make_icons()
    make_cover()
    make_details()
    print("ALL DONE ->", OUT)
