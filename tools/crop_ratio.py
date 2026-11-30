"""按比例裁掉原图多余留白/衣摆，让头部在立绘里更大（生图统一裁法）。"""
import sys
from PIL import Image

src, dst = sys.argv[1], sys.argv[2]
left, top, right, bottom = [float(v) for v in sys.argv[3:7]]
im = Image.open(src).convert("RGBA")
w, h = im.size
box = (int(w * left), int(h * top), int(w * right), int(h * bottom))
im.crop(box).save(dst)
print("cropped", dst, box)
