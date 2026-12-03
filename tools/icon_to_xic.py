# -*- coding: utf-8 -*-
"""把 tools/icon_src/*.png 转成 project-files/assets/ui_<name>_<size>.xic（16/18/24）。"""
import glob, os, subprocess, sys
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SRC = os.path.join(ROOT, "tools", "icon_src")
OUT = os.path.join(ROOT, "project-files", "assets")
for f in sorted(glob.glob(os.path.join(SRC, "*.png"))):
    name = os.path.splitext(os.path.basename(f))[0]
    for size in (16, 18, 24):
        dst = os.path.join(OUT, f"ui_{name}_{size}.xic")
        subprocess.run([sys.executable, os.path.join(ROOT, "tools", "make_xic.py"), f,
                        "--size", f"{size}x{size}", "--mode", "bw", "--fit", "contain",
                        "--threshold", "140", "--out", dst], check=True, stdout=subprocess.DEVNULL)
print("icons->xic done")
