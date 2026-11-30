"""把 18 张 240×300 立绘拼成两张联络表（妃嫔 4×2、大臣 5×2）。"""
import os
from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CELL_W, CELL_H, GAP, PAD = 240, 300, 12, 16


def sheet(keys, cols, out):
    rows = (len(keys) + cols - 1) // cols
    W = PAD * 2 + cols * CELL_W + (cols - 1) * GAP
    H = PAD * 2 + rows * CELL_H + (rows - 1) * GAP
    img = Image.new("L", (W, H), 255)
    for i, key in enumerate(keys):
        p = os.path.join(ROOT, "art", "out", key + ".png")
        if not os.path.exists(p):
            continue
        im = Image.open(p).convert("L")
        x = PAD + (i % cols) * (CELL_W + GAP)
        y = PAD + (i // cols) * (CELL_H + GAP)
        img.paste(im, (x, y))
        # 细边框，便于裁切对照
        for dx in range(CELL_W):
            img.putpixel((x + dx, y), 0)
            img.putpixel((x + dx, y + CELL_H - 1), 0)
        for dy in range(CELL_H):
            img.putpixel((x, y + dy), 0)
            img.putpixel((x + CELL_W - 1, y + dy), 0)
    img.save(out)
    print("wrote", out, img.size)


def main():
    consorts = [f"c{i}" for i in range(1, 9)]
    ministers = [f"m{i}" for i in range(1, 11)]
    out_dir = os.path.join(ROOT, "docs", "screens")
    os.makedirs(out_dir, exist_ok=True)
    sheet(consorts, 4, os.path.join(out_dir, "10-consorts.png"))
    sheet(ministers, 5, os.path.join(out_dir, "11-ministers.png"))


if __name__ == "__main__":
    main()
