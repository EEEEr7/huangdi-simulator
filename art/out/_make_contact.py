#!/usr/bin/env python
"""Build the 2x contact sheet and the delivery report stats for art/out."""
import os

from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "art", "out")

FONT_CANDIDATES = [
    r"C:\Windows\Fonts\msyh.ttc",
    r"C:\Windows\Fonts\msyhbd.ttc",
    r"C:\Windows\Fonts\simhei.ttf",
]


def font(size, bold=False):
    for path in FONT_CANDIDATES:
        if os.path.exists(path):
            try:
                return ImageFont.truetype(path, size)
            except OSError:
                continue
    return ImageFont.load_default()


ASSETS = [
    ("p_emp", 160, 200, "gray4"),
    ("p_emp_old", 160, 200, "gray4"),
    ("p_empress", 160, 200, "gray4"),
    ("s_flood", 384, 144, "bw"),
    ("s_famine", 384, 144, "bw"),
    ("s_harem", 384, 144, "bw"),
    ("s_court", 384, 144, "bw"),
    ("s_mystery", 384, 144, "bw"),
    ("s_war", 384, 144, "bw"),
    ("s_omen", 384, 144, "bw"),
    ("s_reform", 384, 144, "bw"),
    ("t_throne", 384, 240, "gray4"),
    ("e_end", 384, 240, "gray4"),
    ("app_icon_s", 88, 88, "bw"),
]

SECTIONS = [
    ("人物立绘 · 160×200 · gray4 · contain", ["p_emp", "p_emp_old", "p_empress"], 2),
    ("场景 · 384×144 · bw · cover", [k for k, _, _, _ in ASSETS if k.startswith("s_")], 2),
    ("静态大图 · 384×240 · gray4 · cover", ["t_throne", "e_end"], 2),
    ("应用图标 · 88×88 · bw", ["app_icon_s"], 2),
]
INFO = {k: (w, h, m) for k, w, h, m in ASSETS}

MARGIN = 48
GAP = 24
LABEL_H = 34
TITLE_SIZE, SECTION_SIZE, LABEL_SIZE = 36, 26, 18


def corner_stats(im):
    """Return (corner_all_white, black_ratio) for a mode-L preview."""
    w, h = im.size
    px = im.load()
    corners_white = True
    for bx, by in ((0, 0), (w - 8, 0), (0, h - 8), (w - 8, h - 8)):
        for y in range(by, min(h, by + 8)):
            for x in range(bx, min(w, bx + 8)):
                if px[x, y] != 255:
                    corners_white = False
    black = sum(1 for v in im.getdata() if v == 0)
    return corners_white, black / (w * h)


def main():
    stats = {}
    rows = []
    for title, keys, per_row in SECTIONS:
        ims = []
        for key in keys:
            w, h, _ = INFO[key]
            im = Image.open(os.path.join(OUT, key + ".png")).convert("L")
            assert im.size == (w, h), (key, im.size)
            stats[key] = corner_stats(im)
            ims.append((key, im.resize((w * 2, h * 2), Image.NEAREST)))
        rows.append((title, ims, per_row))

    width = 1640
    height = MARGIN + 70 + 46
    for title, ims, per_row in rows:
        height += 44
        for start in range(0, len(ims), per_row):
            height += max(im.size[1] for _, im in ims[start:start + per_row]) + LABEL_H + GAP
        height += 16
    height += MARGIN

    sheet = Image.new("RGB", (width, height), (255, 255, 255))
    d = ImageDraw.Draw(sheet)
    f_title, f_section, f_label = font(TITLE_SIZE, True), font(SECTION_SIZE, True), font(LABEL_SIZE)

    d.text((MARGIN, MARGIN), "皇帝成长计划 · XIC 素材总览（2× 最终像素）", fill=(0, 0, 0), font=f_title)
    d.text((MARGIN, MARGIN + 52),
           "白底为设备纯白；每格下方标注 key / 尺寸 / 模式。素材源：project-files/assets/*.xic",
           fill=(90, 90, 90), font=f_label)

    y = MARGIN + 70 + 46
    for title, ims, per_row in rows:
        d.line((MARGIN, y - 8, width - MARGIN, y - 8), fill=(180, 180, 180), width=1)
        d.text((MARGIN, y), title, fill=(0, 0, 0), font=f_section)
        y += 44
        for start in range(0, len(ims), per_row):
            chunk = ims[start:start + per_row]
            total_w = sum(im.size[0] for _, im in chunk) + GAP * (len(chunk) - 1)
            x = (width - total_w) // 2
            row_h = max(im.size[1] for _, im in chunk)
            for key, im in chunk:
                w2, h2 = im.size
                sheet.paste(im.convert("RGB"), (x, y))
                d.rectangle((x, y, x + w2 - 1, y + h2 - 1), outline=(170, 170, 170))
                d.text((x, y + h2 + 6), f"{key}  {INFO[key][0]}×{INFO[key][1]}  {INFO[key][2]}",
                       fill=(40, 40, 40), font=f_label)
                x += w2 + GAP
            y += row_h + LABEL_H + GAP
        y += 16

    sheet.save(os.path.join(OUT, "contact-sheet.png"))
    print("contact-sheet:", sheet.size)

    for key, (white, black) in stats.items():
        print(f"{key:12s} corners_white={white} black_ratio={black:.1%}")


if __name__ == "__main__":
    main()
