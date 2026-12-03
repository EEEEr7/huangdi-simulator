# -*- coding: utf-8 -*-
"""批量生成 100 大臣(m21..m120) + 100 妃嫔(c21..c120) 黑白漫画立绘，并转 240x300 XIC。
可中断续跑：已有 assets/<key>.xic 即跳过。"""
import json, os, subprocess, sys, time
from concurrent.futures import ThreadPoolExecutor

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
GEN = os.path.join(ROOT, ".tmp", "gen_portraits")
RAW = os.path.join(ROOT, "art", "raw")
ASSETS = os.path.join(ROOT, "project-files", "assets")
SKILL = r"C:\Users\Administrator\.cursor\skills\doubao-seedream-image\scripts\generate.py"
os.makedirs(GEN, exist_ok=True); os.makedirs(RAW, exist_ok=True)

STYLE = ("中国古风黑白漫画半身立绘，日系历史漫画线稿风格，粗黑轮廓线，网点灰阶阴影，"
         "五官写实锐利，纯白背景，正面略微侧身，胸部以上构图，头顶留白；"
         "画面中绝对不要出现任何文字、字母、印章、书法、logo、水印。人物：")

MIN_DESC = [
    "青年文官，清瘦儒雅，无须，戴黑纱幞头，着绯色圆领官袍，目光沉静",
    "中年文官，方正脸，短须，戴乌纱帽，着紫色官袍，神情持重",
    "老年文官，花白长须，面容清癯，戴展脚幞头，着青色官袍，手执笏板",
    "魁梧武将，络腮胡，戴铁盔，着黑色山文甲，肩甲高耸，目光凶悍",
    "青年武将，剑眉星目，无须，着银灰鱼鳞甲，系红缨，神情果决",
    "老将，须发斑白，面有刀疤，着旧铁甲，披红披风，神情沉稳",
    "中年御史，面容严峻，短须，戴獬豸冠，着玄色官袍，按剑而立",
    "瘦削谋士，中年，山羊须，戴纶巾，着素色长衫，眼神深邃",
    "宗室王侯，青年，面容俊美，无须，戴金冠，着朱红蟒袍，神情矜贵",
    "边地使节，中年，虬髯，戴皮帽，着异域毛领袍，目光警觉",
    "青年状元，清秀，无须，戴乌纱帽，着绯袍，手持卷轴，神情自信",
    "中年户部官，圆脸微胖，短须，着绿色官袍，手执算筹，笑容精明",
    "武将，壮硕，短髯，赤膊外罩皮甲，背负长弓，眼神冷峻",
    "老年丞相，白须及胸，戴进贤冠，着紫金官袍，拄杖而立，气度威严",
]

FEI_DESC = [
    "十六岁少女，鹅蛋脸，双环髻，簪白玉步摇，着浅绯宫装，温婉含笑",
    "二十岁女子，冷艳，高髻插金钗，着玄色绣金宫装，目光清冷",
    "十八岁女子，英气，高马尾，着红色骑装，腰佩短剑，神态飒爽",
    "二十二岁女子，端庄，垂鬟分肖髻，着月白宫装，执团扇，浅笑",
    "十九岁女子，娇俏，双丫髻，簪海棠花，着鹅黄襦裙，眼神灵动",
    "二十五岁女子，雍容，飞仙髻，戴凤钗，着朱红大袖宫装，神情威仪",
    "十七岁女子，清纯，披发，系发带，着素白交领衣，低头含羞",
    "二十一岁女子，妩媚，堕马髻，簪红宝石，着绛紫纱衣，眼波流转",
    "二十三岁女子，忧郁，低髻，插素银簪，着青灰宫装，眉目含愁",
    "二十岁女子，胡服，编发，戴毡帽，着窄袖胡袍，腰束革带，英姿勃勃",
    "十八岁女子，宗室贵女，高髻戴小冠，着碧色织金宫装，神情矜持",
    "二十四岁女子，医女出身，简单发髻，着素色衣裙，背药箱，目光沉静",
]

def prompt_for(kind, i):
    pool = MIN_DESC if kind == "m" else FEI_DESC
    d = pool[(i - 1) % len(pool)]
    extra = "" if kind == "m" else "，女性"
    return STYLE + d + extra

def gen_one(key, kind, i):
    out_xic = os.path.join(ASSETS, key + ".xic")
    if os.path.exists(out_xic):
        return (key, "skip")
    req = {"prompt": prompt_for(kind, i), "size": "1024*1280", "watermark": False}
    jf = os.path.join(GEN, key + ".json")
    with open(jf, "w", encoding="utf-8") as f:
        json.dump(req, f, ensure_ascii=False)
    img = os.path.join(GEN, key + "_0.png")
    if not os.path.exists(img):
        r = subprocess.run([sys.executable, SKILL, os.path.join(GEN, key), jf, "--model", "wan2.7-image-pro"],
                           capture_output=True, text=True)
        if not os.path.exists(img):
            return (key, "gen-fail " + (r.stderr or r.stdout)[-120:])
    # 裁头肩 + 转 XIC
    from PIL import Image
    im = Image.open(img).convert("RGBA")
    w, h = im.size
    cut = os.path.join(GEN, key + "_c.png")
    im.crop((int(w * 0.18), 0, int(w * 0.82), int(h * 0.70))).save(cut)
    r = subprocess.run([sys.executable, os.path.join(ROOT, "tools", "make_xic.py"), cut,
                        "--size", "240x300", "--mode", "bw", "--fit", "contain", "--trim",
                        "--out", out_xic, "--preview", os.path.join(ROOT, "art", "out", key + ".png")],
                       capture_output=True, text=True)
    if not os.path.exists(out_xic):
        return (key, "xic-fail " + (r.stderr or r.stdout)[-120:])
    return (key, "ok")

def main():
    jobs = [("m", i) for i in range(21, 121)] + [("c", i) for i in range(21, 121)]
    done = 0
    with ThreadPoolExecutor(max_workers=2) as ex:
        futs = [ex.submit(gen_one, f"{k}{i}", k, i) for k, i in jobs]
        for f in futs:
            key, st = f.result()
            done += 1
            print(f"[{done}/200] {key} {st}", flush=True)
    print("DONE")

if __name__ == "__main__":
    main()
