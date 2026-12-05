# -*- coding: utf-8 -*-
"""用万相生图重做小图标（黑白、白底、无字），再转 24/18/16 三档 XIC。
   python tools/gen_ui_icons_ai.py [--only name1,name2]
"""
import json, os, subprocess, sys, time

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
GEN = os.path.join(ROOT, ".tmp", "gen_icons")
OUT = os.path.join(ROOT, "project-files", "assets")
PY = sys.executable
SKILL = r"C:\Users\Administrator\.cursor\skills\doubao-seedream-image\scripts\generate.py"

ICONS = [
    ("tab_court",   "一座中国宫殿正面的极简剪影，重檐屋顶，柱子，正门", (24,)),
    ("tab_decree",  "一卷展开的古代诏书，两端有轴，纸面空白", (24,)),
    ("tab_harem",   "中国宫殿圆月门与垂帘的极简剪影，门内一盏宫灯", (24,)),
    ("tab_courtlist","一顶中国古代官员的乌纱帽，正面剪影，两侧帽翅", (24,)),
    ("tab_war",     "一面中国古代军旗插在旗杆上，旗面空白无字，边缘破损", (24,)),
    ("st_guo",      "层叠山峰与一座小城的极简剪影，象征国势", (18,)),
    ("st_min",      "三个人并肩站立的极简剪影，象征民心", (18,)),
    ("st_jun",      "一面盾牌与一支长戈交叉的极简剪影，象征军心", (18,)),
    ("st_wei",      "一枚方形印章与放射光芒的极简剪影，象征威望", (18,)),
    ("st_cai",      "一支毛笔与一卷书简的极简剪影，象征才略", (18,)),
    ("st_de",       "一尊三足铜鼎的极简剪影，象征德行", (18,)),
    ("act_play",    "一个实心三角形播放符号，粗线条", (24,)),
    ("act_book",    "一本竖排线装古书的极简剪影", (24,)),
    ("act_help",    "一盏宫灯的极简剪影，象征指引", (24,)),
    ("act_ok",      "一个粗重的对勾符号，墨线笔触", (24,)),
    ("act_seal",    "一枚方形玉玺印章俯视图，印面空白无字", (24,)),
    ("act_coin",    "一枚中国古代铜钱的正面，外圆内方孔", (24,)),
    ("act_sword",   "一把中国古代长剑的极简剪影，剑尖向下", (24,)),
    ("act_castle",  "一座城墙与城楼的极简剪影，带垛口", (24,)),
    ("act_crown",   "一顶中国古代帝王冕冠的极简剪影，带垂旒", (24,)),
    ("act_fan",     "一把团扇的极简剪影，扇面空白", (24,)),
    ("act_heart",   "一个实心心形符号，墨线粗壮", (16,)),
    ("act_portrait","一个圆形人物肖像框，肩部剪影", (24,)),
    ("act_roster",  "三枚叠放的竹简或名册的极简剪影", (24,)),
    ("act_left",    "一个粗重的左向箭头", (24,)),
    ("act_right",   "一个粗重的右向箭头", (24,)),
    ("act_back",    "一个粗重的返回箭头，向左折返", (24,)),
    ("act_levy",    "一面盾牌上一支长矛的极简剪影，象征征兵", (24,)),
]

STYLE = ("图标设计：单色纯黑剪影，纯白背景，粗重墨线，轮廓封闭清晰，"
         "极简几何，居中构图，四周留白，无文字、无字母、无数字、无边框、无水印；"
         "印谱/木刻版画的力道，适合 24 像素小尺寸识别。主体：")

def gen(name, desc):
    os.makedirs(GEN, exist_ok=True)
    req = os.path.join(GEN, name + ".json")
    with open(req, "w", encoding="utf-8") as f:
        json.dump({"prompt": STYLE + desc, "size": "1024*1024", "watermark": False}, f, ensure_ascii=False)
    png = os.path.join(GEN, name + "_0.png")
    if os.path.exists(png) and os.path.getsize(png) > 10000:
        return png
    subprocess.run([PY, SKILL, os.path.join(GEN, name), req, "--model", "wan2.7-image-pro"],
                   check=True, capture_output=True)
    return png

def to_xic(name, png, sizes):
    for s in sizes:
        out = os.path.join(OUT, f"ui_{name}_{s}.xic")
        subprocess.run([PY, os.path.join(ROOT, "tools", "make_xic.py"), png,
                        "--size", f"{s}x{s}", "--mode", "bw", "--fit", "contain", "--trim",
                        "--threshold", "150", "--out", out], check=True, capture_output=True)

if __name__ == "__main__":
    only = None
    if "--only" in sys.argv:
        only = set(sys.argv[sys.argv.index("--only") + 1].split(","))
    for name, desc, sizes in ICONS:
        if only and name not in only:
            continue
        t0 = time.time()
        png = gen(name, desc)
        to_xic(name, png, sizes)
        print(f"{name} ok {time.time()-t0:.1f}s", flush=True)
    print("ALL DONE")
