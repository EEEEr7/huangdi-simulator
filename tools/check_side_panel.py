# -*- coding: utf-8 -*-
"""左栏跟随选中人物：行为检查（本地预览 41994）。

流程：重启 -> 开始新政 -> 后宫页 -> 选秀 -> 截左栏 -> 下移一位 -> 再截左栏。
断言：两次左栏（x<236）像素明显不同，说明左栏随选中人物切换。
退出码：0 通过；1 行为不符；2 预览服务不可用。
"""
import io
import json
import sys
import time
import urllib.request

from PIL import Image, ImageChops, ImageStat

BASE = "http://127.0.0.1:41994"


def req(path, body=None):
    data = None if body is None else json.dumps(body).encode()
    r = urllib.request.Request(BASE + path, data=data,
                               headers={"content-type": "application/json"},
                               method="GET" if body is None else "POST")
    with urllib.request.urlopen(r, timeout=10) as resp:
        return resp.read()


def status():
    try:
        return json.loads(req("/status"))
    except Exception as e:
        print("[SKIP] preview not reachable: %s" % e)
        sys.exit(2)


def frame_left():
    data = req("/frame.png")
    im = Image.open(io.BytesIO(data)).convert("L")
    return im.crop((0, 0, 236, im.height))


def mean_diff(a, b):
    d = ImageChops.difference(a, b)
    return ImageStat.Stat(d).mean[0]


def main():
    s = status()
    if s.get("fault"):
        print("[FAIL] runtime fault:", s["fault"])
        sys.exit(1)
    req("/restart", {})
    time.sleep(1.2)
    req("/touch", {"x": 600, "y": 304, "gesture": "tap"})
    time.sleep(0.8)
    req("/touch", {"x": 506, "y": 56, "gesture": "tap"})
    time.sleep(0.6)
    req("/touch", {"x": 340, "y": 362, "gesture": "tap"})  # 选秀
    time.sleep(0.7)
    a = frame_left()
    req("/key", {"key": "down"})
    time.sleep(0.6)
    b = frame_left()
    d = mean_diff(a, b)
    print("left-column mean diff = %.2f" % d)
    if d < 2.0:
        print("[FAIL] 左栏没有随选中变化：仍显示同一人/皇上参数")
        sys.exit(1)
    print("[PASS] 左栏随选中人物切换")


if __name__ == "__main__":
    main()
