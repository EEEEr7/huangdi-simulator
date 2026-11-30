"""批量把 art/raw/<key>_0.png 裁头肩并转 240×300 黑白 XIC（后宫 c*、大臣 m*）。"""
import os
import subprocess
import sys

from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
KEYS = [f"c{i}" for i in range(1, 9)] + [f"m{i}" for i in range(1, 11)]
CROP = (0.18, 0.0, 0.82, 0.70)


def crop(src, dst):
    im = Image.open(src).convert("RGBA")
    w, h = im.size
    box = (int(w * CROP[0]), int(h * CROP[1]), int(w * CROP[2]), int(h * CROP[3]))
    im.crop(box).save(dst)


def main():
    done, skip = [], []
    for key in KEYS:
        raw = os.path.join(ROOT, "art", "raw", f"{key}_0.png")
        if not os.path.exists(raw):
            skip.append(key)
            continue
        cut = os.path.join(ROOT, ".tmp", f"{key}_c.png")
        os.makedirs(os.path.dirname(cut), exist_ok=True)
        crop(raw, cut)
        out = os.path.join(ROOT, "project-files", "assets", f"{key}.xic")
        prev = os.path.join(ROOT, "art", "out", f"{key}.png")
        subprocess.run([
            sys.executable, os.path.join(ROOT, "tools", "make_xic.py"), cut,
            "--size", "240x300", "--mode", "bw", "--fit", "contain", "--trim",
            "--out", out, "--preview", prev,
        ], check=True, stdout=subprocess.DEVNULL)
        done.append(key)
    print("done:", " ".join(done))
    print("skip:", " ".join(skip))


if __name__ == "__main__":
    main()
