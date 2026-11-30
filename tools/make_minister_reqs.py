import io
import json
import os

TMPL = ("黑白漫画肖像，{d}，头肩占画面九成，粗黑轮廓线，网点纸阴影，纯白背景，无文字。"
        "避免：彩色、渐变、水彩、噪点、细线、小字、半透明、复杂背景。")

PEOPLE = {
    "m1": "中年文臣，乌纱帽、圆领补服、双手持笏，清瘦正派，短须，目光坦荡",
    "m2": "武将，铁盔甲胄、一手按剑，浓眉短须，面相刚猛，风霜满面",
    "m3": "老臣，白须三绺、乌纱帽，皱纹深重，目光老辣，神情端肃",
    "m4": "青年文士，白面无须、幞头青衫，书卷气，眉眼清秀",
    "m5": "权臣，紫袍玉带、鹰目薄唇，嘴角下压，神情阴鸷，两鬓微霜",
    "m6": "清官，旧官袍洗得发白、面瘦无须，眉骨高，神情耿直",
    "m7": "宗室亲王，蟒袍玉带、面圆体丰，养尊处优，笑意和缓",
    "m8": "内廷总管，圆领内监服、白面无须，低眉顺目，嘴角含笑",
    "m9": "谋士，纶巾羽扇、山羊须，眼含笑意，神情从容",
    "m10": "外戚，锦袍金冠、体面富态，眼神活络，笑得热络",
}

os.makedirs("art/raw", exist_ok=True)
for key, desc in PEOPLE.items():
    body = {
        "model": "doubao-seedream-5-0-pro-260628",
        "prompt": TMPL.format(d=desc),
        "size": "1024x1280",
        "output_format": "png",
        "watermark": False,
    }
    p = f"art/raw/req_{key}.json"
    io.open(p, "w", encoding="utf-8", newline="\n").write(
        json.dumps(body, ensure_ascii=False, indent=2) + "\n")
    print("wrote", p)
