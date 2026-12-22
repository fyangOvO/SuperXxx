# -*- coding: utf-8 -*-
"""森林敵人 40 張精靈表總覽（每 kind 取 5 個代表幀：idle F0 / move F2 / attack F4 / hurt F2 / death F5）。
輸出：design/forest_enemies_gate/pack_overview.png
用法：python -X utf8 tools/make_forest_pack_overview.py
"""
import os
from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SRC = r"C:\Users\11265\Doubao\chats\2026-12-16\new-chat-0\art_delivery\forest_enemies"
OUT = os.path.join(ROOT, "design", "forest_enemies_gate", "pack_overview.png")

# (kind, label, [(state, frame_idx, caption), ...], cell_px)
ROWS = [
    ("boar", "boar 200px", [("idle", 0, "idle F0"), ("move", 2, "move F2"), ("attack", 4, "attack F4"), ("hurt", 2, "hurt F2"), ("death", 5, "death F5")], 200),
    ("bison", "bison 200px", [("idle", 0, "idle F0"), ("move", 2, "move F2"), ("attack", 4, "attack F4"), ("hurt", 2, "hurt F2"), ("death", 5, "death F5")], 200),
    ("swarm", "swarm 120px", [("idle", 0, "idle F0"), ("move", 2, "move F2"), ("attack", 4, "attack F4"), ("hurt", 2, "hurt F2"), ("death", 5, "death F5")], 170),
    ("spider", "spider 120px", [("idle", 0, "idle F0"), ("move", 2, "move F2"), ("attack", 4, "attack F4"), ("hurt", 2, "hurt F2"), ("death", 5, "death F5")], 170),
    ("centipede", "centipede 120px", [("idle", 0, "idle F0"), ("move", 2, "move F2"), ("attack", 4, "attack F4"), ("hurt", 2, "hurt F2"), ("death", 5, "death F5")], 170),
    ("flower", "flower 120px", [("idle", 0, "idle F0"), ("attack", 4, "attack F4"), ("hurt", 2, "hurt F2"), ("death", 5, "death F5")], 170),
    ("vine", "vine 120px", [("idle", 0, "idle F0"), ("attack", 4, "attack F4"), ("hurt", 2, "hurt F2"), ("death", 5, "death F5")], 170),
    ("boss", "boss 550px", [("idle", 0, "idle F0"), ("spawn", 0, "spawn F0"), ("attack", 4, "attack F4"), ("death", 5, "death F5"), ("phase2", 0, "phase2 F0")], 360),
]

BG = (20, 22, 28)
PANEL = (30, 33, 42)
TXT = (226, 230, 236)
SUB = (150, 158, 170)
PAD = 14
LABW = 150
HEAD = 54


def font(sz):
    for name in ("segoeui.ttf", "arial.ttf"):
        try:
            return ImageFont.truetype(name, sz)
        except Exception:
            pass
    return ImageFont.load_default()


def frame(kind, state, idx):
    p = os.path.join(SRC, "frames", "%s_%s_f%d.png" % (kind, state, idx))
    return Image.open(p).convert("RGBA")


def main():
    width = LABW + 5 * 360 + PAD * 2
    ys = []
    y = HEAD
    for (k, lab, cells, cell) in ROWS:
        ys.append((y, cell))
        y += cell + PAD + 22
    height = y + PAD
    im = Image.new("RGB", (width, height), BG)
    d = ImageDraw.Draw(im)
    f_h = font(22)
    f_l = font(18)
    f_s = font(14)
    d.text((PAD, 14), "forest enemies — 40 sheets pack overview (representative frames, nearest-neighbour)", fill=TXT, font=f_h)
    for (k, lab, cells, cell), (ry, _) in zip(ROWS, ys):
        d.rectangle([PAD, ry, width - PAD, ry + cell], fill=PANEL)
        d.text((PAD + 12, ry + 10), lab, fill=TXT, font=f_l)
        d.text((PAD + 12, ry + 36), "%s*" % k, fill=SUB, font=f_s)
        x = PAD + LABW
        for (st, idx, cap) in cells:
            fr = frame(k, st, idx)
            t = fr.resize((cell - 8, cell - 8), Image.NEAREST)
            # 保持長寬比：frame 是正方形，直接貼
            im.paste(t, (x + 4, ry + 4), t)
            tw = d.textlength(cap, font=f_s)
            d.text((x + (cell - tw) / 2, ry + cell - 20), cap, fill=SUB, font=f_s)
            x += cell
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    im.save(OUT)
    print("wrote", OUT, im.size)


if __name__ == "__main__":
    main()