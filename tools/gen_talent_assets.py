# -*- coding: utf-8 -*-
"""生成水晶星盤 HD Pixel Art UI 素材套件（透明背景、統一像素密度）。

輸出：
  assets/ui/talent/           單張透明 PNG（baked 2x，NEAREST 放大，有限色階）
  assets/ui/talent/manifest.json
  design/talent-asset-sheet.png   拼版預覽

用法：python tools/gen_talent_assets.py
"""
from __future__ import annotations

import json
import math
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "assets/ui/talent"
SHEET = ROOT / "design/talent-asset-sheet.png"
SCALE = 2

PAL = {
    "void": "#070B10", "outline": "#05080C", "night": "#0E161F", "night2": "#131E28",
    "slate": "#1D2B36", "slate_hi": "#2A3D4A", "steel": "#3C5360", "steel_hi": "#5C7684",
    "gold_deep": "#3F2C14", "gold_dk": "#6E5026", "gold": "#A57C3C", "gold_hi": "#D9B36C",
    "gold_pale": "#F6E6BE",
    "ice_deep": "#17384C", "ice_dk": "#25506E", "ice": "#4C8FB8", "ice_hi": "#8FD8F2",
    "ice_pale": "#E6FAFF",
    "white": "#FFFFFF", "mint_bright": "#8AF0DC",
}
BRANCH = {
    "core": {"deep": "#17384C", "dark": "#25506E", "base": "#4C8FB8", "hi": "#8FD8F2", "pale": "#E6FAFF"},
    "tower": {"deep": "#123C3A", "dark": "#1F5A50", "base": "#3E9C86", "hi": "#6FC7A8", "pale": "#D2F8E8"},
    "defense": {"deep": "#3F2C14", "dark": "#5E451F", "base": "#A57A3E", "hi": "#D9B36C", "pale": "#F8E4B4"},
    "resonance": {"deep": "#241740", "dark": "#3F2D63", "base": "#7556AD", "hi": "#B08CE0", "pale": "#EBDCFF"},
    "harvest": {"deep": "#173A24", "dark": "#235432", "base": "#4A9A5C", "hi": "#7EDB8F", "pale": "#DDFFE4"},
}
BRANCH_IDS = ["core", "tower", "defense", "resonance", "harvest"]
# 英雄星盤四星域：獨立配色（鋼藍 / 赤金 / 翡翠 / 暮紫），與水晶五色區隔
HERO_BRANCH = {
    "stat": {"deep": "#1B3A55", "dark": "#2C5A80", "base": "#4F8CBC", "hi": "#86C2EA", "pale": "#E4F4FF"},
    "act": {"deep": "#4A2413", "dark": "#7A3D1F", "base": "#BE6B33", "hi": "#E99B56", "pale": "#FFE2BC"},
    "pass": {"deep": "#163F33", "dark": "#235F4A", "base": "#3E9475", "hi": "#74D6A4", "pale": "#D6FFEA"},
    "mast": {"deep": "#2A1848", "dark": "#452B6E", "base": "#7A55B5", "hi": "#B48CE8", "pale": "#EFE0FF"},
}
BRANCH.update(HERO_BRANCH)
HERO_BRANCH_IDS = ["stat", "act", "pass", "mast"]
HERO_SHEET = ROOT / "design/talent-asset-sheet-hero.png"
GOLD = {"deep": PAL["gold_deep"], "dark": PAL["gold_dk"], "base": PAL["gold"], "hi": PAL["gold_hi"], "pale": PAL["gold_pale"]}
NEUTRAL = {"deep": "#101A23", "dark": "#16232D", "base": "#22333F", "hi": "#314855", "pale": "#4A6472"}
NEUTRAL_GOLD = {"deep": "#2A2114", "dark": "#3B2E1B", "base": "#4E3F26", "hi": "#655133", "pale": "#7A6440"}


def rgba(hexs: str, a: int = 255) -> tuple[int, int, int, int]:
    hexs = hexs.lstrip("#")
    return (int(hexs[0:2], 16), int(hexs[2:4], 16), int(hexs[4:6], 16), a)


def mix(c1: str, c2: str, t: float) -> str:
    a, b = rgba(c1), rgba(c2)
    return "#%02X%02X%02X" % tuple(int(round(a[i] + (b[i] - a[i]) * t)) for i in range(3))


class A:
    """藝術像素畫布：所有座標以藝術像素（輸出 2x）計。"""

    def __init__(self, w: int, h: int):
        self.w, self.h = w, h
        self.img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
        self.px = self.img.load()

    def put(self, x: int, y: int, c: str, a: int = 255):
        if 0 <= x < self.w and 0 <= y < self.h:
            self.px[x, y] = rgba(c, a)

    def get(self, x: int, y: int):
        if 0 <= x < self.w and 0 <= y < self.h:
            return self.px[x, y]
        return (0, 0, 0, 0)

    def rect(self, x0: int, y0: int, x1: int, y1: int, c: str):
        for y in range(y0, y1 + 1):
            for x in range(x0, x1 + 1):
                self.put(x, y, c)

    def hline(self, x0: int, x1: int, y: int, c: str):
        for x in range(x0, x1 + 1):
            self.put(x, y, c)

    def vline(self, x: int, y0: int, y1: int, c: str):
        for y in range(y0, y1 + 1):
            self.put(x, y, c)

    def poly(self, pts, c: str):
        layer = Image.new("RGBA", (self.w, self.h), (0, 0, 0, 0))
        d = ImageDraw.Draw(layer)
        d.polygon([(int(x), int(y)) for x, y in pts], fill=rgba(c))
        self.img.alpha_composite(layer)
        self.px = self.img.load()

    def line(self, x0: int, y0: int, x1: int, y1: int, c: str):
        layer = Image.new("RGBA", (self.w, self.h), (0, 0, 0, 0))
        ImageDraw.Draw(layer).line([(x0, y0), (x1, y1)], fill=rgba(c))
        self.img.alpha_composite(layer)
        self.px = self.img.load()

    def dither(self, x0: int, y0: int, x1: int, y1: int, c: str, phase: int = 0, step: int = 2):
        for y in range(y0, y1 + 1):
            for x in range(x0, x1 + 1):
                if (x + y + phase) % step == 0 and self.px[x, y][3] > 0:
                    self.put(x, y, c)

    def add_outline(self, c: str = PAL["outline"]):
        """在透明像素（4 鄰域相鄰不透明像素）加 1px 硬輪廓，墊在最底層。"""
        src = self.img.copy()
        sp = src.load()
        out = Image.new("RGBA", (self.w, self.h), (0, 0, 0, 0))
        op = out.load()
        col = rgba(c)
        for y in range(self.h):
            for x in range(self.w):
                if sp[x, y][3] > 0:
                    continue
                for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                    nx, ny = x + dx, y + dy
                    if 0 <= nx < self.w and 0 <= ny < self.h and sp[nx, ny][3] > 200:
                        op[x, y] = col
                        break
        out.alpha_composite(src)
        self.img = out
        self.px = self.img.load()

    def paste(self, other: "A", dx: int = 0, dy: int = 0):
        self.img.alpha_composite(other.img, (dx, dy))
        self.px = self.img.load()

    def save(self, path: Path, scale: int = SCALE):
        path.parent.mkdir(parents=True, exist_ok=True)
        big = self.img.resize((self.w * scale, self.h * scale), Image.NEAREST)
        big.save(path)


# ============================================================ 晶胞：小晶石（普通節點）
def crystal_shard(pal: dict, w: int = 24, h: int = 24) -> A:
    a = A(w, h)
    cx = w // 2
    # 主晶體（瘦長六邊形）
    a.poly([(cx, 2), (cx - 6, 8), (cx - 5, 18), (cx, 22), (cx + 5, 18), (cx + 6, 8)], pal["base"])
    # 左上面（受光）
    a.poly([(cx, 2), (cx - 6, 8), (cx - 5, 12), (cx - 1, 12)], pal["pale"])
    a.poly([(cx - 6, 8), (cx - 5, 18), (cx, 22), (cx - 1, 12), (cx - 5, 12)], pal["hi"])
    # 右上面（中間調）
    a.poly([(cx, 2), (cx + 6, 8), (cx + 5, 12), (cx + 1, 12)], pal["hi"])
    # 右下面（背光）
    a.poly([(cx + 6, 8), (cx + 5, 18), (cx, 22), (cx + 1, 12), (cx + 5, 12)], pal["dark"])
    # 底部深面
    a.poly([(cx - 1, 16), (cx + 1, 16), (cx, 22)], pal["deep"])
    # 中脊高光
    a.vline(cx, 4, 16, pal["pale"])
    a.vline(cx - 1, 7, 14, pal["hi"])
    # 階梯高光
    a.put(cx - 4, 9, pal["pale"]); a.put(cx - 4, 10, pal["pale"]); a.put(cx - 3, 8, PAL["white"])
    a.put(cx + 3, 10, pal["hi"]); a.put(cx + 4, 11, pal["hi"])
    # 底部小底座
    a.hline(cx - 5, cx + 5, 22, pal["deep"])
    a.hline(cx - 4, cx + 4, 23, pal["dark"])
    # 星塵
    a.put(3, 5, pal["pale"]); a.put(2, 6, pal["hi"]); a.put(w - 4, 16, pal["hi"])
    # 重新用底座覆蓋底部輪廓
    a.add_outline()
    return a


# ============================================================ 主幹節點：八角晶體徽章
def trunk_badge(pal: dict, gold: dict = None) -> A:
    gold = gold or {"deep": PAL["gold_deep"], "dark": PAL["gold_dk"], "base": PAL["gold"], "hi": PAL["gold_hi"], "pale": PAL["gold_pale"]}
    a = A(32, 32)
    # 八角底板
    octa = [(9, 1), (22, 1), (30, 9), (30, 22), (22, 30), (9, 30), (1, 22), (1, 9)]
    a.poly(octa, PAL["night2"])
    # 內板
    a.poly([(10, 3), (21, 3), (28, 10), (28, 21), (21, 28), (10, 28), (3, 21), (3, 10)], pal["deep"])
    # 棋盤暗紋
    a.dither(6, 6, 25, 25, mix(pal["deep"], pal["dark"], 0.45), 0, 2)
    # 金框（上左亮、下右暗）
    frame = [(10, 2), (21, 2), (29, 10), (29, 21), (21, 29), (10, 29), (2, 21), (2, 10)]
    for i in range(len(frame)):
        x0, y0 = frame[i]
        x1, y1 = frame[(i + 1) % len(frame)]
        col = gold["hi"] if (i in (0, 7)) else (gold["base"] if i in (1, 6, 5) else gold["dark"])
        a.line(x0, y0, x1, y1, col)
    # 四角釘
    for (x, y) in [(4, 4), (27, 4), (4, 27), (27, 27)]:
        a.rect(x, y, x + 1, y + 1, gold["pale"] if x < 10 and y < 10 else gold["base"])
    # 內側暗框
    inner = [(11, 5), (20, 5), (26, 11), (26, 20), (20, 26), (11, 26), (5, 20), (5, 11)]
    for i in range(len(inner)):
        a.line(*inner[i], *inner[(i + 1) % len(inner)], PAL["outline"])
    # 中央菱形晶體
    a.poly([(16, 6), (25, 16), (16, 26), (7, 16)], pal["base"])
    a.poly([(16, 6), (25, 16), (16, 16)], pal["hi"])
    a.poly([(16, 6), (7, 16), (16, 16)], pal["pale"])
    a.poly([(7, 16), (16, 26), (16, 16)], pal["hi"])
    a.poly([(25, 16), (16, 26), (16, 16)], pal["dark"])
    a.poly([(16, 21), (16, 26), (12, 21)], pal["deep"])
    # 菱形高光
    a.vline(16, 8, 15, PAL["white"])
    a.put(10, 14, pal["pale"]); a.put(11, 13, pal["pale"]); a.put(12, 12, pal["pale"])
    a.put(15, 9, PAL["white"])
    # 切面底邊
    a.put(16, 25, pal["deep"])
    a.add_outline()
    return a


# ============================================================ 關鍵節點：金框星芒寶石
def key_relic(pal: dict) -> A:
    a = A(36, 36)
    gold = {"deep": PAL["gold_deep"], "dark": PAL["gold_dk"], "base": PAL["gold"], "hi": PAL["gold_hi"], "pale": PAL["gold_pale"]}
    # 頂部冠芒
    a.poly([(18, 0), (23, 6), (13, 6)], gold["hi"])
    a.poly([(18, 0), (21, 6), (18, 6)], gold["pale"])
    a.poly([(10, 3), (14, 7), (9, 7)], gold["base"])
    a.poly([(26, 3), (27, 7), (22, 7)], gold["base"])
    # 八角聖物座
    octa = [(11, 6), (25, 6), (34, 14), (34, 24), (28, 33), (8, 33), (2, 24), (2, 14)]
    a.poly(octa, PAL["night2"])
    a.poly([(12, 8), (24, 8), (32, 15), (32, 23), (27, 31), (9, 31), (4, 23), (4, 15)], pal["deep"])
    a.dither(7, 10, 29, 29, mix(pal["deep"], pal["dark"], 0.5), 0, 2)
    # 金雙框
    for i in range(len(octa)):
        x0, y0 = octa[i]
        x1, y1 = octa[(i + 1) % len(octa)]
        col = gold["hi"] if i in (7, 0) else (gold["base"] if i in (1, 6, 5) else gold["dark"])
        a.line(x0, y0, x1, y1, col)
    a.line(11, 7, 25, 7, gold["pale"])
    a.line(3, 15, 3, 23, gold["base"])
    a.line(33, 15, 33, 23, gold["dark"])
    # 兩側寶石釘
    for (x, y) in [(4, 15), (30, 15)]:
        a.rect(x, y, x + 1, y + 1, pal["pale"])
        a.put(x + 1, y + 1, pal["base"])
    # 中央星切寶石（縱長菱形 + 六切面）
    a.poly([(18, 7), (28, 18), (18, 31), (8, 18)], pal["base"])
    a.poly([(18, 7), (8, 18), (18, 19)], pal["pale"])
    a.poly([(18, 7), (28, 18), (18, 19)], pal["hi"])
    a.poly([(8, 18), (18, 31), (18, 19)], pal["hi"])
    a.poly([(28, 18), (18, 31), (18, 19)], pal["dark"])
    a.poly([(18, 24), (18, 31), (13, 24)], pal["deep"])
    a.poly([(18, 12), (22, 18), (18, 18)], pal["hi"])
    # 星芒刻紋
    a.vline(18, 9, 17, PAL["white"])
    a.hline(13, 17, 18, pal["pale"])
    a.hline(19, 22, 18, pal["hi"])
    a.put(11, 17, PAL["white"]); a.put(12, 16, PAL["white"])
    # 底部金托
    a.hline(14, 22, 31, gold["base"]); a.hline(16, 20, 32, gold["hi"])
    # 星塵
    for (x, y, c) in [(1, 8, gold["pale"]), (34, 8, pal["pale"]), (1, 30, pal["hi"]), (34, 30, gold["base"]), (6, 33, pal["pale"])]:
        a.put(x, y, c)
    a.add_outline()
    return a


# ============================================================ 增量節點：晶石底座（帶 5 個等級槽）
def incr_pedestal(pal: dict, lit: bool = True) -> A:
    a = A(36, 36)
    gold = {"deep": PAL["gold_deep"], "dark": PAL["gold_dk"], "base": PAL["gold"], "hi": PAL["gold_hi"], "pale": PAL["gold_pale"]}
    # 側邊小晶刺
    a.poly([(6, 16), (10, 13), (11, 26), (7, 25)], pal["dark"])
    a.poly([(6, 16), (10, 13), (10, 18)], pal["hi"])
    a.poly([(30, 15), (26, 12), (25, 26), (29, 25)], pal["dark"])
    a.poly([(30, 15), (26, 12), (26, 18)], pal["base"])
    # 主晶體（高瘦稜柱）
    a.poly([(18, 1), (11, 8), (9, 14), (11, 26), (25, 26), (27, 14), (25, 8)], pal["base"])
    a.poly([(18, 1), (11, 8), (9, 14), (17, 15), (18, 1)], pal["pale"])
    a.poly([(9, 14), (11, 26), (17, 26), (17, 15)], pal["hi"])
    a.poly([(18, 1), (25, 8), (27, 14), (19, 15), (18, 1)], pal["hi"])
    a.poly([(27, 14), (25, 26), (19, 26), (19, 15)], pal["dark"])
    a.poly([(19, 21), (25, 26), (19, 26)], pal["deep"])
    a.vline(18, 3, 15, PAL["white"] if lit else pal["pale"])
    a.vline(15, 8, 13, pal["pale"])
    a.put(13, 9, PAL["white"]); a.put(22, 12, pal["hi"]); a.put(23, 16, pal["hi"])
    # 頸部金環
    a.hline(10, 26, 26, gold["base"])
    a.hline(10, 17, 26, gold["hi"])
    a.hline(12, 24, 27, gold["dark"])
    # 底座台階
    a.poly([(9, 28), (27, 28), (30, 31), (6, 31)], PAL["night2"])
    a.hline(9, 27, 28, gold["base"]); a.hline(9, 17, 28, gold["hi"])
    a.hline(7, 29, 30, PAL["slate_hi"]); a.hline(7, 18, 30, PAL["steel"])
    a.hline(5, 31, 32, PAL["slate"]); a.hline(4, 32, 33, PAL["outline"])
    a.hline(7, 29, 34, PAL["night2"]); a.hline(6, 30, 35, PAL["outline"])
    # 五個等級槽（空心，UI 會覆蓋填入）
    for i, sx in enumerate([9, 14, 19, 24, 29]):
        a.rect(sx, 29, sx + 2, 32, PAL["outline"])
        a.put(sx, 29, gold["dark"])
    # 底座寶石小點
    a.put(8, 30, gold["hi"]); a.put(27, 30, gold["dark"])
    a.put(3, 8, pal["pale"]); a.put(32, 7, pal["hi"]); a.put(33, 20, pal["base"])
    a.add_outline()
    return a


# ============================================================ 中央水晶核心
def core_crystal(pal: dict) -> A:
    a = A(72, 72)
    ice, dark, base, hi, pale = pal["base"], pal["dark"], pal["base"], pal["hi"], pal["pale"]
    gd, gdk, gb, ghi, gp = PAL["gold_deep"], PAL["gold_dk"], PAL["gold"], PAL["gold_hi"], PAL["gold_pale"]
    # 背景星環虛線（像素弧）
    ring = [(36 + int(round(math.cos(t) * 31)), 38 + int(round(math.sin(t) * 31))) for t in [i * math.pi / 22 for i in range(44)]]
    for i, (x, y) in enumerate(ring):
        if i % 4 in (0, 1):
            a.put(x, y, mix(PAL["ice_hi"], PAL["void"], 0.35))
    # 底座托環
    a.hline(18, 54, 66, gd)
    a.hline(20, 52, 65, gdk)
    for x in range(22, 51, 6):
        a.hline(x, x + 2, 68, ghi if (x // 6) % 2 == 0 else gb)
    # 兩側小晶刺
    a.poly([(9, 38), (17, 30), (18, 48), (14, 58), (10, 52)], dark)
    a.poly([(9, 38), (17, 30), (17, 40), (12, 42)], hi)
    a.poly([(17, 30), (18, 48), (17, 40)], base)
    a.poly([(63, 34), (55, 26), (54, 44), (58, 54), (62, 48)], dark)
    a.poly([(63, 34), (55, 26), (55, 36), (60, 38)], base)
    a.poly([(55, 26), (54, 44), (55, 36)], hi)
    # 主晶體輪廓
    body = [(36, 5), (22, 17), (17, 32), (21, 49), (29, 60), (43, 60), (51, 49), (55, 32), (50, 17)]
    a.poly(body, base)
    # 左上半面（最亮）
    a.poly([(36, 5), (22, 17), (17, 32), (36, 30)], pale)
    # 左下半面
    a.poly([(17, 32), (21, 49), (29, 60), (36, 60), (36, 30)], hi)
    # 右上半面
    a.poly([(36, 5), (50, 17), (55, 32), (36, 30)], hi)
    # 右下半面
    a.poly([(55, 32), (51, 49), (43, 60), (36, 60), (36, 30)], dark)
    # 左下暗切面
    a.poly([(21, 49), (29, 60), (36, 60), (30, 49)], base)
    # 右下深切面
    a.poly([(51, 49), (43, 60), (36, 60), (42, 49)], mix(dark, PAL["gold_deep"], 0.22))
    # 內部核心高光（小晶核）
    a.poly([(36, 22), (29, 33), (32, 45), (36, 50), (40, 45), (43, 33)], mix(hi, pale, 0.55))
    a.poly([(36, 25), (32, 34), (35, 44), (36, 44)], PAL["white"])
    a.poly([(36, 25), (40, 34), (37, 44), (36, 44)], mix(hi, pale, 0.5))
    # 中脊
    a.vline(36, 6, 30, PAL["white"])
    a.vline(36, 30, 58, mix(pale, PAL["ice_pale"], 0.4))
    a.vline(35, 31, 55, mix(hi, base, 0.4))
    # 切面線
    a.line(22, 17, 36, 30, mix(pale, hi, 0.6))
    a.line(50, 17, 36, 30, mix(hi, base, 0.55))
    a.line(17, 32, 36, 30, mix(pale, base, 0.35))
    a.line(55, 32, 36, 30, dark)
    a.line(21, 49, 30, 49, dark)
    a.line(51, 49, 42, 49, mix(dark, PAL["outline"], 0.3))
    # 階梯高光塊
    for (x, y) in [(24, 18), (25, 19), (24, 20), (22, 22), (23, 22), (20, 27), (26, 14), (23, 25),
                   (30, 8), (31, 9), (33, 7)]:
        a.put(x, y, PAL["white"] if y < 20 else pale)
    for (x, y) in [(30, 36), (31, 37), (30, 39), (29, 42), (38, 34), (39, 35), (37, 36)]:
        a.put(x, y, PAL["ice_hi"])
    # 右側暗面刻紋
    for (x, y) in [(46, 28), (47, 30), (48, 36), (47, 40), (45, 44), (43, 50), (41, 54)]:
        a.put(x, y, mix(dark, PAL["outline"], 0.35))
    # 金色底座托爪
    a.poly([(20, 58), (14, 62), (18, 67), (28, 64), (29, 60)], gdk)
    a.poly([(20, 58), (14, 62), (17, 64), (26, 61)], ghi)
    a.poly([(52, 58), (58, 62), (54, 67), (44, 64), (43, 60)], gdk)
    a.poly([(52, 58), (58, 62), (55, 64), (46, 61)], ghi)
    a.hline(14, 17, 62, gp)
    a.rect(35, 63, 37, 66, gb); a.put(36, 63, gp); a.put(36, 62, ghi)
    a.hline(34, 38, 67, gd)
    # 星芒
    for (x, y, length, col, col2) in [(10, 12, 3, pale, hi), (61, 10, 3, pale, hi), (8, 30, 2, hi, base),
                                      (64, 22, 2, pale, hi), (16, 6, 2, hi, base), (57, 58, 2, gp, gb),
                                      (24, 4, 1, pale, hi), (63, 42, 1, hi, base), (4, 18, 1, hi, base)]:
        a.put(x, y, col)
        if length >= 2:
            a.put(x - length, y, col2); a.put(x + length, y, col2)
            a.put(x, y - length, col2); a.put(x, y + length, col2)
            a.put(x - 1, y, col); a.put(x + 1, y, col); a.put(x, y - 1, col); a.put(x, y + 1, col)
    a.add_outline()
    return a


# ============================================================ 英雄星盤：符文石（普通節點 24x24）
def rune_stone(pal: dict) -> A:
    """英雄普通節點：六角符文石（與水晶瘦長晶體區分剪影），中央暗色符文面刻發光符文。"""
    a = A(24, 24)
    body = [(12, 1), (19, 4), (21, 11), (19, 19), (15, 22), (9, 22), (5, 19), (3, 11), (5, 4)]
    a.poly(body, pal["base"])
    # 四個切面（左上最亮、右下最暗）
    a.poly([(12, 1), (5, 4), (3, 11), (12, 11)], pal["pale"])
    a.poly([(12, 1), (19, 4), (21, 11), (12, 11)], pal["hi"])
    a.poly([(3, 11), (12, 11), (12, 22), (9, 22), (5, 19)], pal["hi"])
    a.poly([(12, 11), (21, 11), (19, 19), (15, 22), (12, 22)], pal["dark"])
    # 上緣階梯高光
    a.put(7, 4, PAL["white"]); a.put(8, 3, PAL["white"]); a.put(6, 5, pal["pale"])
    a.put(13, 1, PAL["white"]); a.put(14, 2, PAL["white"])
    a.put(4, 10, pal["pale"]); a.put(4, 9, pal["pale"]); a.put(18, 6, pal["pale"])
    # 內嵌暗色符文面
    panel = [(12, 5), (17, 7), (18, 12), (16, 17), (12, 20), (8, 17), (6, 12), (7, 7)]
    a.poly(panel, mix(pal["deep"], PAL["void"], 0.35))
    # 面板內框（上左亮、下右暗）
    a.line(12, 5, 6, 12, mix(pal["base"], pal["deep"], 0.4))
    a.line(6, 12, 12, 20, mix(pal["dark"], pal["deep"], 0.4))
    a.line(12, 5, 18, 12, pal["deep"])
    a.line(18, 12, 12, 20, PAL["void"])
    # 發光符文
    a.vline(11, 8, 17, pal["pale"])
    a.put(11, 8, PAL["white"])
    a.line(11, 9, 15, 11, pal["pale"])
    a.line(15, 11, 11, 13, pal["pale"])
    a.line(12, 14, 15, 17, pal["hi"])
    a.put(15, 11, PAL["white"]); a.put(14, 10, pal["pale"]); a.put(13, 15, pal["hi"])
    a.put(9, 13, pal["hi"]); a.put(14, 8, pal["pale"])
    # 底座
    a.hline(7, 17, 22, pal["deep"])
    a.hline(8, 16, 23, pal["dark"])
    # 星塵
    a.put(2, 6, pal["pale"]); a.put(22, 15, pal["hi"]); a.put(3, 16, pal["hi"])
    a.put(20, 20, pal["pale"])
    a.add_outline()
    return a


# ============================================================ 英雄星盤：中央紋章核心 72x72
def hero_core(pal: dict | None = None) -> A:
    """英雄星盤核心：盾形紋章（鋼藍切面＋金框）＋守晶之劍＋金冠＋階梯羽翼。"""
    stat = pal or HERO_BRANCH["stat"]
    a = A(72, 72)
    gd, gdk, gb, ghi, gp = GOLD["deep"], GOLD["dark"], GOLD["base"], GOLD["hi"], GOLD["pale"]
    ice_hi, ice_pale, ice = PAL["ice_hi"], PAL["ice_pale"], PAL["ice"]

    def mirror(pts):
        return [(72 - x, y) for (x, y) in pts]

    # 背景星環虛線
    for i in range(48):
        ang = i * math.pi / 24
        x = 36 + int(round(math.cos(ang) * 32))
        y = 37 + int(round(math.sin(ang) * 32))
        if i % 4 in (0, 1):
            a.put(x, y, mix(PAL["gold_hi"], PAL["void"], 0.40))

    # 羽翼（左，右鏡像）：三層階梯羽片
    for pts, fill in [
        ([(24, 30), (9, 12), (12, 22), (22, 34)], gdk),
        ([(23, 35), (5, 24), (9, 34), (21, 40)], gb),
        ([(22, 41), (7, 40), (11, 48), (22, 47)], gdk),
    ]:
        a.poly(pts, fill)
        a.poly(mirror(pts), fill)
    # 羽翼高光邊與內側羽紋
    a.line(9, 12, 12, 22, ghi); a.line(10, 13, 13, 21, gp)
    a.line(5, 24, 9, 34, ghi); a.line(6, 25, 10, 33, gp)
    a.line(7, 40, 11, 48, gb); a.line(8, 40, 11, 46, ghi)
    a.line(13, 22, 20, 33, gd); a.line(10, 34, 19, 39, gd); a.line(12, 44, 20, 44, gd)
    a.line(63, 12, 60, 22, ghi); a.line(62, 13, 59, 21, gp)
    a.line(67, 24, 63, 34, gb); a.line(66, 25, 62, 33, ghi)
    a.line(65, 40, 61, 48, gdk); a.line(64, 40, 61, 46, gb)
    a.line(59, 22, 52, 33, gd); a.line(62, 34, 53, 39, gd); a.line(60, 44, 52, 44, gd)

    # 盾形紋章主體
    body = [(24, 14), (48, 14), (57, 21), (58, 38), (51, 54), (36, 63), (21, 54), (14, 38), (15, 21)]
    a.poly(body, mix(stat["deep"], PAL["night"], 0.35))
    # 內部切面
    a.poly([(18, 23), (25, 17), (36, 17), (36, 42), (19, 38)], mix(stat["dark"], stat["base"], 0.30))
    a.poly([(25, 17), (36, 17), (36, 26), (27, 23)], mix(stat["base"], stat["hi"], 0.25))
    a.poly([(36, 17), (47, 17), (54, 23), (55, 37), (36, 42)], mix(stat["deep"], stat["dark"], 0.55))
    a.poly([(19, 38), (23, 52), (36, 60), (36, 42)], stat["deep"])
    a.poly([(55, 37), (49, 52), (36, 60), (36, 42)], mix(stat["deep"], PAL["void"], 0.30))
    # 切面刻線
    a.line(36, 17, 36, 42, mix(stat["hi"], stat["base"], 0.35))
    a.line(18, 23, 36, 42, mix(stat["base"], stat["deep"], 0.45))
    a.line(54, 23, 36, 42, mix(stat["dark"], stat["deep"], 0.45))
    a.line(19, 38, 36, 42, mix(stat["base"], stat["deep"], 0.5))
    a.line(55, 37, 36, 42, stat["deep"])
    # 盾面棋盤暗紋（低對比）
    a.dither(17, 20, 54, 55, mix(stat["deep"], PAL["void"], 0.35), 0, 4)
    # 盾框（金）：上左亮、下右暗
    for p0, p1, c0 in [
        ((24, 14), (48, 14), gp), ((48, 14), (57, 21), ghi), ((57, 21), (58, 38), gb),
        ((58, 38), (51, 54), gdk), ((51, 54), (36, 63), gdk), ((36, 63), (21, 54), gdk),
        ((21, 54), (14, 38), gd), ((14, 38), (15, 21), ghi), ((15, 21), (24, 14), ghi),
    ]:
        a.line(*p0, *p1, c0)
    # 盾框第二道內線
    a.line(25, 16, 47, 16, mix(ghi, gd, 0.4))
    a.line(16, 22, 16, 37, mix(ghi, gd, 0.4))
    a.line(56, 22, 56, 37, mix(gb, gd, 0.5))
    # 鉚釘
    for (x, y) in [(18, 25), (54, 25), (21, 40), (51, 40)]:
        a.put(x, y, gp); a.put(x + 1, y + 1, gdk)
    # 盾後金芒
    for (x, y) in [(22, 36), (50, 36), (26, 52), (46, 52), (23, 22), (49, 22)]:
        a.put(x, y, mix(ghi, stat["pale"], 0.5))

    # 守晶之劍（縱向）
    a.poly([(36, 18), (39, 25), (39, 43), (33, 43), (33, 25)], ice_hi)
    a.poly([(36, 18), (33, 25), (33, 43), (35, 43), (35, 21)], ice_pale)
    a.vline(36, 20, 42, PAL["white"])
    a.put(34, 22, PAL["white"]); a.put(34, 24, PAL["white"]); a.put(34, 26, ice_pale)
    a.vline(38, 28, 42, ice); a.put(39, 30, ice_hi); a.put(39, 34, mix(ice_hi, ice, 0.4))
    a.put(37, 19, PAL["white"]); a.put(38, 23, ice_pale)
    # 劍格（金）
    a.rect(27, 43, 45, 45, gb)
    a.hline(27, 45, 43, ghi); a.hline(27, 36, 43, gp)
    a.hline(27, 45, 45, gd)
    a.put(26, 43, gp); a.put(26, 44, ghi); a.put(46, 43, ghi); a.put(46, 44, gb)
    # 握柄
    a.rect(34, 46, 38, 53, gdk)
    a.vline(34, 46, 53, gd); a.vline(37, 47, 52, gb)
    a.put(36, 47, ghi); a.put(36, 50, gb); a.put(36, 53, gdk)
    a.hline(33, 39, 46, gb)
    # 柄頭晶石
    a.poly([(36, 53), (39, 56), (36, 59), (33, 56)], ice_hi)
    a.poly([(36, 53), (36, 56), (33, 56)], ice_pale)
    a.put(36, 54, PAL["white"]); a.put(37, 57, ice)

    # 底座托環與金爪
    a.hline(20, 52, 66, gd)
    a.hline(22, 50, 65, gdk)
    for x in range(24, 49, 6):
        a.hline(x, x + 2, 68, ghi if (x // 6) % 2 == 0 else gb)
    claw_l = [(22, 61), (15, 64), (19, 68), (29, 65), (30, 62)]
    claw_r = mirror(claw_l)
    a.poly(claw_l, gdk); a.poly(claw_r, gdk)
    a.poly([(22, 61), (15, 64), (18, 65), (27, 62)], ghi)
    a.poly([(50, 61), (57, 64), (54, 65), (45, 62)], ghi)
    a.rect(35, 64, 37, 67, gb); a.put(36, 64, gp); a.put(36, 63, ghi)
    a.hline(34, 38, 68, gd)

    # 王冠（盾頂上方）
    a.rect(27, 9, 45, 12, gdk)
    a.hline(27, 45, 9, ghi); a.hline(27, 36, 9, gp)
    a.hline(28, 44, 12, gd); a.vline(46, 10, 12, gd)
    a.poly([(27, 9), (24, 2), (30, 7), (32, 9)], gb)
    a.poly([(27, 9), (24, 2), (27, 6)], ghi)
    a.put(24, 2, gp); a.put(25, 3, gp)
    a.poly([(31, 9), (36, 1), (36, 9)], ghi)
    a.poly([(36, 1), (41, 9), (36, 9)], gb)
    a.vline(36, 2, 8, PAL["white"])
    a.put(35, 3, gp); a.put(34, 4, gp); a.put(38, 6, gdk)
    a.poly([(40, 9), (42, 7), (48, 2), (45, 9)], gb)
    a.poly([(45, 9), (48, 2), (45, 6)], gdk)
    a.put(48, 2, ghi); a.put(47, 3, ghi)
    # 冠帶寶石
    a.put(29, 10, ice_hi); a.put(30, 10, ice_pale); a.put(29, 11, ice)
    a.put(42, 10, ice_hi); a.put(43, 10, ice_pale); a.put(43, 11, ice)
    a.rect(35, 10, 37, 11, gp); a.put(36, 10, PAL["white"]); a.put(36, 11, ghi)

    # 星芒
    for (x, y, length, col, col2) in [
        (9, 8, 3, gp, ghi), (62, 7, 3, gp, ghi), (5, 20, 2, ghi, gb),
        (66, 18, 2, gp, ghi), (13, 56, 2, gp, gb), (59, 57, 2, ghi, gb),
        (69, 44, 2, ghi, gb), (3, 34, 1, gp, gb), (30, 2, 1, gp, ghi),
        (43, 2, 1, ghi, gb), (66, 55, 1, gp, gb), (17, 6, 1, ice_hi, ice_pale),
    ]:
        a.put(x, y, col)
        if length >= 2:
            a.put(x - length, y, col2); a.put(x + length, y, col2)
            a.put(x, y - length, col2); a.put(x, y + length, col2)
            a.put(x - 1, y, col); a.put(x + 1, y, col); a.put(x, y - 1, col); a.put(x, y + 1, col)
    a.add_outline()
    return a


# ============================================================ 分支徽章 30x30（水晶五色 + 英雄四色）
def badge(branch: str) -> A:
    pal = BRANCH[branch]
    a = A(30, 30)
    # 切角底板
    plate = [(4, 1), (25, 1), (28, 4), (28, 25), (25, 28), (4, 28), (1, 25), (1, 4)]
    a.poly(plate, PAL["night2"])
    a.poly([(5, 3), (24, 3), (26, 5), (26, 24), (24, 26), (5, 26), (3, 24), (3, 5)], pal["deep"])
    a.dither(5, 5, 24, 24, mix(pal["deep"], pal["dark"], 0.5), 0, 2)
    # 外框（上左金亮、下右金暗）
    for i in range(len(plate)):
        x0, y0 = plate[i]
        x1, y1 = plate[(i + 1) % len(plate)]
        col = PAL["gold_hi"] if i in (7, 0) else (PAL["gold"] if i in (1, 6, 5) else PAL["gold_dk"])
        a.line(x0, y0, x1, y1, col)
    # 內側暗線
    a.line(5, 3, 24, 3, PAL["gold_dk"]); a.line(3, 5, 3, 24, PAL["gold_dk"])
    # 角釘
    for (x, y) in [(2, 2), (25, 2), (2, 25), (25, 25)]:
        a.rect(x, y, x + 1, y + 1, PAL["gold_pale"])
        a.put(x + 1, y + 1, PAL["gold"])

    if branch == "core":
        # 冰晶簇：中央大晶 + 兩側小晶
        a.poly([(10, 15), (13, 10), (16, 14), (15, 23), (11, 23)], pal["hi"])
        a.poly([(10, 15), (13, 10), (13, 15)], pal["pale"])
        a.poly([(20, 15), (17, 10), (14, 14), (15, 23), (19, 23)], pal["base"])
        a.poly([(20, 15), (17, 10), (17, 15)], pal["hi"])
        a.poly([(15, 6), (20, 12), (20, 21), (15, 25), (10, 21), (10, 12)], pal["pale"])
        a.poly([(15, 6), (10, 12), (10, 21), (15, 25), (15, 6)], pal["hi"])
        a.poly([(15, 6), (20, 12), (15, 14), (15, 6)], pal["pale"])
        a.poly([(20, 12), (20, 21), (15, 25), (15, 14)], pal["dark"])
        a.vline(15, 7, 23, PAL["white"])
        a.put(12, 12, PAL["white"]); a.put(13, 11, pal["pale"]); a.put(18, 16, pal["pale"])
    elif branch == "tower":
        # 塔身 + 垛口 + 箭形
        a.poly([(8, 24), (22, 24), (21, 21), (9, 21)], PAL["slate"])
        a.hline(8, 22, 24, PAL["gold_dk"])
        a.rect(10, 11, 20, 21, pal["dark"])
        a.rect(11, 12, 15, 21, pal["base"])
        a.dither(11, 12, 19, 21, pal["dark"], 0, 2)
        # 垛口
        for x0 in (9, 13, 17, 21):
            a.rect(x0, 8, x0 + 1, 11, pal["hi"] if x0 < 15 else pal["base"])
        a.hline(9, 22, 11, pal["deep"])
        # 箭窗
        a.rect(14, 14, 15, 18, PAL["night"])
        # 青綠箭矢
        a.vline(16, 5, 16, PAL["mint_bright"])
        a.put(15, 6, PAL["mint_bright"]); a.put(17, 6, PAL["mint_bright"])
        a.put(14, 7, pal["pale"]); a.put(18, 7, pal["pale"])
        a.put(15, 5, pal["pale"]); a.put(17, 5, pal["pale"])
        a.put(13, 18, pal["hi"]); a.put(19, 18, pal["hi"])
        # 塔頂寶石
        a.put(16, 9, PAL["mint_bright"]); a.put(15, 9, pal["pale"]); a.put(17, 9, pal["pale"])
    elif branch == "defense":
        # 舊金盾牌
        a.poly([(15, 5), (23, 8), (23, 17), (15, 25), (7, 17), (7, 8)], pal["base"])
        a.poly([(15, 5), (23, 8), (23, 17), (15, 25), (15, 5)], pal["dark"])
        a.poly([(15, 6), (21, 9), (21, 16), (15, 22)], pal["hi"])
        a.poly([(15, 6), (9, 9), (9, 16), (15, 22)], pal["pale"])
        # 盾框
        a.line(15, 5, 23, 8, PAL["gold_pale"]); a.line(15, 5, 7, 8, PAL["gold_pale"])
        a.line(7, 8, 7, 17, PAL["gold_hi"]); a.line(23, 8, 23, 17, PAL["gold"])
        a.line(7, 17, 15, 25, PAL["gold"]); a.line(23, 17, 15, 25, PAL["gold_dk"])
        # 盾心結晶
        a.poly([(15, 9), (19, 14), (15, 20), (11, 14)], PAL["gold_pale"])
        a.poly([(15, 9), (19, 14), (15, 15)], PAL["white"])
        a.poly([(19, 14), (15, 20), (15, 15)], PAL["gold"])
        a.vline(15, 10, 14, PAL["gold_pale"])
        # 鉚釘
        for (x, y) in [(9, 10), (21, 10), (9, 16), (21, 16)]:
            a.put(x, y, PAL["gold_pale"])
    elif branch == "resonance":
        # 紫晶八芒星 + 共振環
        cx, cy = 15, 15
        # 斜向短芒
        for sx, sy in [(1, 1), (-1, 1), (1, -1), (-1, -1)]:
            for k in range(1, 6):
                a.put(cx + sx * k, cy + sy * k, pal["base"] if k > 2 else pal["hi"])
                if k % 2 == 1:
                    a.put(cx + sx * k + 1, cy + sy * k, pal["dark"])
        # 正芒
        a.poly([(15, 4), (18, 15), (15, 26), (12, 15)], pal["base"])
        a.poly([(5, 15), (15, 12), (25, 15), (15, 18)], pal["dark"])
        a.poly([(15, 4), (15, 15), (12, 15)], pal["pale"])
        a.poly([(15, 4), (18, 15), (15, 15)], pal["hi"])
        a.poly([(5, 15), (15, 12), (15, 15)], pal["hi"])
        a.poly([(25, 15), (15, 18), (15, 15)], pal["base"])
        a.poly([(15, 26), (15, 15), (18, 15)], pal["deep"])
        a.poly([(15, 26), (15, 15), (12, 15)], pal["dark"])
        # 中心寶石
        a.poly([(15, 10), (19, 15), (15, 20), (11, 15)], pal["pale"])
        a.poly([(15, 10), (19, 15), (15, 15)], PAL["white"])
        a.poly([(19, 15), (15, 20), (15, 15)], pal["hi"])
        a.put(15, 12, PAL["white"])
        # 外側環點
        for (x, y) in [(7, 7), (23, 7), (7, 23), (23, 23), (15, 2), (2, 15), (28, 15), (15, 28)]:
            a.put(x, y, pal["pale"])
        a.put(8, 6, pal["hi"]); a.put(22, 6, pal["hi"])
    elif branch == "harvest":
        # 翠綠寶箱
        a.poly([(7, 14), (9, 10), (21, 10), (23, 14), (23, 22), (7, 22)], pal["dark"])
        a.poly([(8, 14), (10, 11), (20, 11), (22, 14)], pal["base"])
        a.poly([(9, 15), (21, 15), (21, 21), (9, 21)], pal["deep"])
        a.dither(10, 16, 20, 20, pal["dark"], 0, 2)
        # 金邊與箱帶
        a.hline(8, 22, 14, PAL["gold"])
        a.hline(8, 14, 14, PAL["gold_hi"])
        a.vline(10, 11, 22, PAL["gold_dk"]); a.vline(20, 11, 22, PAL["gold_dk"])
        a.vline(11, 12, 22, PAL["gold"])
        a.vline(21, 12, 22, PAL["gold_dk"])
        a.hline(8, 22, 22, PAL["gold_dk"])
        a.hline(9, 21, 23, PAL["outline"])
        # 箱蓋寶石
        a.poly([(15, 10), (18, 13), (15, 16), (12, 13)], pal["hi"])
        a.poly([(15, 10), (18, 13), (15, 13)], pal["pale"])
        a.poly([(18, 13), (15, 16), (15, 13)], pal["base"])
        a.put(15, 11, PAL["white"])
        # 鎖扣
        a.rect(14, 13, 16, 16, PAL["gold_pale"])
        a.put(15, 15, PAL["gold_dk"])
        # 星芒
        for (x, y) in [(6, 8), (24, 8), (25, 18), (6, 19)]:
            a.put(x, y, pal["pale"])
        a.put(4, 25, pal["hi"]); a.put(25, 25, pal["hi"])
    elif branch == "stat":
        # 四維羅盤：上下長芒、左右短芒、四角小菱形（力／敏／體／精）
        a.poly([(15, 5), (18, 15), (15, 25), (12, 15)], pal["base"])
        a.poly([(5, 15), (15, 12), (25, 15), (15, 18)], pal["dark"])
        a.poly([(15, 5), (15, 15), (12, 15)], pal["pale"])
        a.poly([(15, 5), (18, 15), (15, 15)], pal["hi"])
        a.poly([(5, 15), (15, 12), (15, 15)], pal["hi"])
        a.poly([(25, 15), (15, 18), (15, 15)], pal["base"])
        a.poly([(15, 25), (15, 15), (18, 15)], pal["deep"])
        a.poly([(15, 25), (15, 15), (12, 15)], pal["dark"])
        for (cx, cy) in [(8, 8), (22, 8), (8, 22), (22, 22)]:
            a.put(cx, cy - 1, pal["pale"]); a.put(cx + 1, cy, pal["hi"])
            a.put(cx, cy + 1, pal["base"]); a.put(cx - 1, cy, pal["hi"])
            a.put(cx, cy, PAL["white"])
        a.poly([(15, 10), (19, 15), (15, 20), (11, 15)], pal["pale"])
        a.poly([(15, 10), (19, 15), (15, 15)], PAL["white"])
        a.poly([(19, 15), (15, 20), (15, 15)], pal["hi"])
        a.put(15, 12, PAL["white"])
    elif branch == "act":
        # 主動交叉雙劍：兩道斜劍刃、金護手、中心碰撞火花
        a.line(7, 5, 20, 18, pal["pale"])
        a.line(8, 5, 21, 18, pal["hi"])
        a.line(8, 6, 21, 19, pal["base"])
        a.put(7, 5, PAL["white"]); a.put(6, 4, pal["pale"])
        a.line(22, 5, 9, 18, pal["pale"])
        a.line(21, 5, 8, 18, pal["hi"])
        a.line(21, 6, 8, 19, pal["base"])
        a.put(22, 5, PAL["white"]); a.put(23, 4, pal["pale"])
        # 金護手與握柄（靠近下方兩角）
        a.line(19, 20, 23, 16, PAL["gold_hi"]); a.put(18, 20, PAL["gold"]); a.put(24, 16, PAL["gold"])
        a.line(10, 20, 6, 16, PAL["gold_hi"]); a.put(11, 20, PAL["gold"]); a.put(5, 16, PAL["gold"])
        a.line(21, 20, 23, 22, PAL["gold_dk"]); a.put(24, 23, PAL["gold_pale"])
        a.line(8, 20, 6, 22, PAL["gold_dk"]); a.put(4, 23, PAL["gold_pale"])
        # 中心火花
        a.rect(14, 11, 16, 13, PAL["white"])
        a.put(15, 9, pal["pale"]); a.put(15, 15, pal["pale"])
        a.put(12, 12, pal["pale"]); a.put(18, 12, pal["pale"])
        a.put(11, 11, pal["hi"]); a.put(19, 11, pal["hi"])
        a.put(11, 13, pal["hi"]); a.put(19, 13, pal["hi"])
    elif branch == "pass":
        # 被動翡翠之心：心形寶石＋白色治癒十字
        heart = [(15, 23), (7, 14), (7, 10), (10, 7), (15, 9), (20, 7), (23, 10), (23, 14)]
        a.poly(heart, pal["dark"])
        a.poly([(15, 22), (8, 14), (8, 10), (11, 8), (15, 10)], pal["hi"])
        a.poly([(15, 10), (11, 8), (8, 10), (8, 12), (12, 11)], pal["pale"])
        a.poly([(15, 22), (22, 14), (22, 10), (19, 8), (15, 10)], pal["base"])
        a.poly([(15, 12), (22, 12), (22, 14), (15, 22)], pal["dark"])
        a.put(10, 10, PAL["white"]); a.put(11, 9, PAL["white"]); a.put(10, 11, pal["pale"])
        a.hline(13, 17, 15, PAL["white"]); a.vline(15, 13, 17, PAL["white"])
        for (x, y) in [(5, 6), (25, 6), (4, 20), (26, 20)]:
            a.put(x, y, pal["pale"])
    elif branch == "mast":
        # 質變暮紫王冠：三尖金冠＋中央紫晶寶石
        a.poly([(7, 19), (23, 19), (22, 24), (8, 24)], PAL["gold_dk"])
        a.hline(7, 22, 19, PAL["gold"]); a.hline(7, 14, 19, PAL["gold_hi"])
        a.hline(8, 22, 24, PAL["gold_deep"]); a.vline(22, 20, 23, PAL["gold_deep"])
        a.poly([(7, 19), (5, 8), (11, 14), (13, 19)], pal["base"])
        a.poly([(7, 19), (5, 8), (8, 14), (9, 19)], pal["hi"])
        a.put(5, 8, pal["pale"]); a.put(5, 9, pal["hi"]); a.put(6, 9, pal["pale"])
        a.poly([(17, 19), (19, 14), (25, 8), (23, 19)], pal["dark"])
        a.poly([(21, 19), (23, 13), (25, 8), (23, 19)], pal["base"])
        a.put(25, 8, pal["pale"]); a.put(25, 9, pal["hi"])
        a.poly([(11, 19), (15, 4), (15, 19)], pal["hi"])
        a.poly([(15, 4), (19, 19), (15, 19)], pal["base"])
        a.vline(15, 5, 18, pal["pale"]); a.put(15, 4, PAL["white"]); a.put(14, 7, pal["pale"])
        # 中央寶石
        a.poly([(15, 15), (18, 19), (15, 23), (12, 19)], pal["pale"])
        a.poly([(15, 15), (18, 19), (15, 19)], PAL["white"])
        a.poly([(18, 19), (15, 23), (15, 19)], pal["hi"])
        a.put(15, 17, PAL["white"])
        a.put(9, 21, pal["pale"]); a.put(10, 21, pal["hi"]); a.put(21, 21, pal["pale"]); a.put(20, 21, pal["hi"])
        for (x, y) in [(4, 5), (26, 5), (4, 22), (26, 22)]:
            a.put(x, y, pal["pale"])
    a.add_outline()
    return a


# ============================================================ 覆蓋框（可購買 / 滿級 / 選中 / 鎖）
def frame_overlay(size: int, kind: str) -> A:
    a = A(size, size)
    if kind == "avail":
        hi, pale, dark = "#8AF0DC", "#E8FFFA", "#1E6F6A"
        arm = max(5, size // 5)
        pts = []
        for (ox, oy, dx, dy) in [(1, 1, 1, 1), (size - 2, 1, -1, 1), (1, size - 2, 1, -1), (size - 2, size - 2, -1, -1)]:
            for i in range(arm):
                a.put(ox + dx * i, oy, pale if i < 2 else hi)
                a.put(ox, oy + dy * i, pale if i < 2 else hi)
                if i >= 2:
                    a.put(ox + dx * i, oy + 1, dark)
                    a.put(ox + 1, oy + dy * i, dark)
            # 內角倒鉤
            a.put(ox + dx * 2, oy + dy * 2, hi)
        # 頂部小菱形指示
        cx = size // 2
        a.put(cx, 0, pale); a.put(cx - 1, 1, hi); a.put(cx + 1, 1, hi); a.put(cx, 2, hi); a.put(cx, 1, pale)
        a.put(cx, 1, pale)
    elif kind == "max":
        g_pale, g_hi, g, g_dk, g_deep = PAL["gold_pale"], PAL["gold_hi"], PAL["gold"], PAL["gold_dk"], PAL["gold_deep"]
        # 完整金框（切角）
        c = 4
        coords = [(c, 0), (size - 1 - c, 0), (size - 1, c), (size - 1, size - 1 - c),
                  (size - 1 - c, size - 1), (c, size - 1), (0, size - 1 - c), (0, c)]
        for i in range(len(coords)):
            x0, y0 = coords[i]
            x1, y1 = coords[(i + 1) % len(coords)]
            col = g_pale if i == 0 else (g_hi if i in (7, 1) else (g if i in (6, 2) else g_dk))
            a.line(x0, y0, x1, y1, col)
        # 內金線
        c2 = 6
        coords2 = [(c2, 2), (size - 3 - c2, 2), (size - 3, c2), (size - 3, size - 3 - c2),
                   (size - 3 - c2, size - 3), (c2, size - 3), (2, size - 3 - c2), (2, c2)]
        for i in range(len(coords2)):
            a.line(*coords2[i], *coords2[(i + 1) % len(coords2)], g_deep)
        # 四角寶石
        for (x, y) in [(2, 2), (size - 5, 2), (2, size - 5), (size - 5, size - 5)]:
            a.rect(x, y, x + 2, y + 2, g)
            a.put(x, y, g_pale); a.put(x + 1, y, g_hi); a.put(x + 2, y + 2, g_dk)
            a.put(x + 1, y + 1, g_pale)
        # 完成標記（右上角勾）
        bx, by = size - 12, 1
        a.poly([(bx, by), (bx + 5, by), (bx + 9, by + 4), (bx + 5, by + 8), (bx, by + 8), (bx - 4, by + 4)], g_dk)
        a.poly([(bx, by + 1), (bx + 4, by + 1), (bx + 7, by + 4), (bx + 4, by + 7), (bx, by + 7), (bx - 2, by + 4)], g_hi)
        # 勾
        for (dx, dy) in [(0, 0), (1, 0), (2, 1), (3, 2), (4, 1), (5, 0), (6, -1)]:
            a.put(bx + dx - 1, by + 4 + dy, PAL["outline"])
            a.put(bx + dx - 1, by + 3 + dy, PAL["gold_pale"])
    elif kind == "select":
        ice, pale, dark = "#D6F0F0", "#FFFFFF", "#17384C"
        # 虛線外框
        for x in range(size):
            for y in (0, size - 1):
                if (x // 2) % 2 == 0:
                    a.put(x, y, pale if y == 0 else ice)
                    a.put(x, min(y + 1, size - 1) if y == 0 else y - 1, dark)
            for y in range(size):
                if (y // 2) % 2 == 0:
                    a.put(0 if x == 0 else size - 1, y, ice)
        # 四角加粗括號
        L = 6
        for (ox, oy, dx, dy) in [(0, 0, 1, 1), (size - 1, 0, -1, 1), (0, size - 1, 1, -1), (size - 1, size - 1, -1, -1)]:
            for i in range(L):
                a.put(ox + dx * i, oy + dy * 1, pale)
                a.put(ox + dx * 1, oy + dy * i, pale)
                a.put(ox + dx * i, oy + dy * 2, dark if i > 3 else ice)
                a.put(ox + dx * 2, oy + dy * i, dark if i > 3 else ice)
            a.put(ox + dx * 2, oy + dy * 2, dark)
            a.put(ox + dx * 2, oy + dy * 2, pale)
        # 底部小三角
        cx = size // 2
        a.put(cx, size - 1, pale); a.put(cx - 1, size - 2, ice); a.put(cx + 1, size - 2, ice)
        a.put(cx, size - 3, ice); a.put(cx, size - 2, pale)
    a.add_outline(PAL["outline"]) if kind == "avail" else None
    return a


def icon_lock() -> A:
    a = A(12, 12)
    g, gh, gp, gd = PAL["gold"], PAL["gold_hi"], PAL["gold_pale"], PAL["gold_dk"]
    # 鎖樑
    a.hline(4, 7, 1, PAL["steel_hi"])
    a.vline(3, 2, 5, PAL["steel_hi"]); a.vline(8, 2, 5, PAL["steel_hi"])
    a.put(4, 1, PAL["steel"]); a.put(7, 1, PAL["steel"])
    # 鎖身
    a.rect(2, 5, 9, 10, gd)
    a.rect(3, 6, 8, 9, g)
    a.hline(3, 8, 6, gh)
    a.hline(3, 8, 10, PAL["gold_deep"])
    a.vline(5, 7, 8, PAL["outline"]); a.put(6, 8, PAL["outline"]); a.put(5, 9, PAL["outline"])
    a.add_outline()
    return a


# ============================================================ 等級刻度
def pip(kind: str) -> A:
    a = A(6, 10)
    if kind == "empty":
        a.rect(1, 1, 4, 8, "#0A1118")
        a.vline(1, 1, 8, PAL["slate_hi"]); a.hline(1, 4, 1, PAL["steel"])
        a.vline(4, 1, 8, PAL["outline"]); a.hline(1, 4, 8, PAL["outline"])
    elif kind == "full":
        a.rect(1, 1, 4, 8, "#DDE8EE")
        a.vline(1, 1, 8, PAL["white"]); a.hline(1, 3, 1, PAL["white"])
        a.vline(4, 1, 8, "#8FA6B5"); a.hline(2, 4, 8, "#8FA6B5")
        a.dither(1, 2, 4, 7, "#B8CCD8", 0, 2)
    elif kind == "gold":
        a.rect(1, 1, 4, 8, PAL["gold_hi"])
        a.vline(1, 1, 8, PAL["gold_pale"]); a.hline(1, 3, 1, PAL["gold_pale"])
        a.vline(4, 1, 8, PAL["gold"]); a.hline(2, 4, 8, PAL["gold_dk"])
        a.put(2, 2, PAL["white"]); a.put(2, 3, PAL["white"])
    else:  # next
        a.rect(1, 1, 4, 8, "#0E2C2C")
        a.vline(1, 1, 8, PAL["mint_bright"]); a.hline(1, 4, 1, PAL["mint_bright"])
        a.vline(4, 1, 8, "#2A7A74"); a.hline(2, 4, 8, "#2A7A74")
        a.put(2, 2, "#D8FFF8")
    return a


# ============================================================ 九宮格面板 / 按鈕
def panel_box(w: int, h: int, inset: bool = False) -> A:
    a = A(w, h)
    if inset:
        a.rect(1, 1, w - 2, h - 2, "#0A121A")
        # 棋盤暗紋
        for y in range(3, h - 3):
            for x in range(3, w - 3):
                if (x + y) % 2 == 0:
                    a.put(x, y, "#0B141C")
        # 內凹倒角：上左暗、下右亮
        a.hline(1, w - 2, 1, PAL["outline"]); a.vline(1, 1, h - 2, PAL["outline"])
        a.hline(2, w - 2, 2, "#060C12"); a.vline(2, 2, h - 2, "#060C12")
        a.hline(2, w - 2, h - 2, "#1F2F3B"); a.vline(w - 2, 2, h - 2, "#1F2F3B")
        a.hline(1, w - 1, 0, PAL["outline"]); a.hline(1, w - 1, h - 1, "#12303A")
        a.vline(0, 0, h - 1, PAL["outline"]); a.vline(w - 1, 0, h - 1, "#12303A")
        for (x, y) in [(5, 5), (w - 6, 5), (5, h - 6), (w - 6, h - 6)]:
            a.put(x, y, PAL["ice_hi"]); a.put(x + 1, y, PAL["ice"])
            a.put(x, y + 1, PAL["ice"]); a.put(x + 1, y + 1, PAL["ice_deep"])
    else:
        a.rect(1, 1, w - 2, h - 2, "#0D161F")
        # 中段細棋盤 + 暗帶
        for y in range(3, h - 3):
            for x in range(3, w - 3):
                if (x + y) % 2 == 0:
                    a.put(x, y, "#0B131B")
        # 外輪廓
        a.hline(2, w - 3, 0, PAL["outline"]); a.hline(2, w - 3, h - 1, PAL["outline"])
        a.vline(0, 2, h - 3, PAL["outline"]); a.vline(w - 1, 2, h - 3, PAL["outline"])
        # 倒角外框
        for (x, y) in [(1, 1), (2, 1), (1, 2), (w - 2, 1), (w - 3, 1), (w - 2, 2),
                       (1, h - 2), (2, h - 2), (1, h - 3), (w - 2, h - 2), (w - 3, h - 2), (w - 2, h - 3)]:
            a.put(x, y, "#1E2E3A")
        # 外框亮邊（上左）
        a.hline(3, w - 4, 1, "#38505E"); a.vline(1, 3, h - 4, "#38505E")
        a.hline(3, w - 4, h - 2, "#0A1118"); a.vline(w - 2, 3, h - 4, "#0A1118")
        # 金線內框（距邊 3）
        a.hline(4, w - 5, 3, PAL["gold"]); a.vline(3, 4, h - 5, PAL["gold_hi"])
        a.hline(4, w - 5, h - 4, PAL["gold_dk"]); a.vline(w - 4, 4, h - 5, PAL["gold_dk"])
        # 四角暗轉折
        for (x, y) in [(3, 3), (w - 4, 3), (3, h - 4), (w - 4, h - 4)]:
            a.rect(x, y, x + 1, y + 1, "#0A1219")
        # 四角水晶角花（在 12 art px 的角區內）
        for (ox, oy, sx, sy) in [(4, 4, 1, 1), (w - 5, 4, -1, 1), (4, h - 5, 1, -1), (w - 5, h - 5, -1, -1)]:
            # 金階梯
            for i in range(0, 7):
                a.put(ox + sx * i, oy, PAL["gold_hi"] if i < 4 else PAL["gold"])
                a.put(ox, oy + sy * i, PAL["gold_hi"] if i < 4 else PAL["gold"])
            for i in range(1, 6):
                a.put(ox + sx * (i + 1), oy + sy * (i + 1), PAL["gold_dk"] if i < 3 else PAL["gold_deep"])
            # 角花上的小水晶
            cx, cy = ox + sx * 3, oy + sy * 3
            a.put(cx, cy - sy, PAL["ice_pale"]); a.put(cx - sx, cy, PAL["ice_hi"])
            a.put(cx, cy, PAL["ice_hi"]); a.put(cx + sx, cy, PAL["ice"]); a.put(cx, cy + sy, PAL["ice_dk"])
            # 外側小金釘
            a.put(ox + sx * 8, oy, PAL["gold"]); a.put(ox, oy + sy * 8, PAL["gold"])
            # 星塵
            a.put(ox + sx * 9, oy + sy * 2, PAL["gold_dk"]); a.put(ox + sx * 2, oy + sy * 9, PAL["gold_dk"])
    return a


def button_box(state: str) -> A:
    a = A(72, 28)
    if state == "normal":
        fill, top, bot, edge_hi, edge_dk, gold_l, gold_d = "#1A2A36", "#293E4D", "#0C141C", "#4C6675", "#0A1118", PAL["gold_hi"], PAL["gold_dk"]
    elif state == "hover":
        fill, top, bot, edge_hi, edge_dk, gold_l, gold_d = "#203848", "#3B606F", "#0E1A22", "#7FC8CE", "#0A1118", PAL["gold_pale"], PAL["gold"]
    elif state == "pressed":
        fill, top, bot, edge_hi, edge_dk, gold_l, gold_d = "#111D26", "#0B131A", "#22323E", "#2A3C48", "#0A1118", PAL["gold"], PAL["gold_deep"]
    else:  # disabled
        fill, top, bot, edge_hi, edge_dk, gold_l, gold_d = "#121B23", "#18232C", "#0C1319", "#22303A", "#0A1118", "#3E4C55", "#26333C"
    # 切角底板
    plate = [(3, 0), (68, 0), (71, 3), (71, 24), (68, 27), (3, 27), (0, 24), (0, 3)]
    a.poly(plate, fill)
    # 上下色帶（有限色階）
    a.hline(3, 68, 1, top)
    a.hline(2, 69, 2, fill)
    a.hline(3, 68, 25, bot)
    a.hline(4, 67, 26, "#0B131A")
    # 棋盤暗紋（中央）
    if state != "disabled":
        for y in range(4, 23):
            for x in range(6, 66):
                if (x + y) % 4 == 0:
                    a.put(x, y, mix(fill, top, 0.35))
    # 外緣
    for i in range(len(plate)):
        a.line(*plate[i], *plate[(i + 1) % len(plate)], edge_dk)
    # 上左亮邊
    a.hline(4, 67, 0, edge_hi if state != "pressed" else edge_dk)
    a.vline(0, 4, 23, edge_hi if state != "pressed" else edge_dk)
    # 下右暗邊
    a.hline(4, 67, 27, edge_dk); a.vline(71, 4, 23, edge_dk)
    # 內框金線
    a.hline(5, 66, 3, gold_l); a.vline(3, 5, 22, gold_l)
    a.hline(5, 66, 23, gold_d); a.vline(67, 5, 22, gold_d)
    a.hline(5, 66, 4, gold_d); a.vline(4, 5, 22, gold_d)
    # 四角切角
    for (x, y) in [(3, 0), (68, 0), (3, 27), (68, 27), (0, 3), (71, 3), (0, 24), (71, 24)]:
        a.put(x, y, edge_dk)
    # 四角小括號
    for (ox, oy, sx, sy) in [(3, 3, 1, 1), (68, 3, -1, 1), (3, 24, 1, -1), (68, 24, -1, -1)]:
        for i in range(0, 5):
            a.put(ox + sx * i, oy, gold_l if i < 3 else gold_d)
            a.put(ox, oy + sy * i, gold_l if i < 3 else gold_d)
        a.put(ox + sx * 3, oy + sy * 3, "#0A1118")
        a.put(ox + sx * 2, oy + sy * 2, gold_l)
    # hover 高光點
    if state == "hover":
        for (x, y) in [(8, 6), (9, 6), (8, 7), (63, 20), (62, 21), (63, 21)]:
            a.put(x, y, PAL["mint_bright"])
    if state == "pressed":
        a.hline(5, 66, 5, "#070C11"); a.vline(5, 6, 22, "#070C11")
    if state == "disabled":
        for (x, y) in [(8, 6), (9, 6), (63, 21)]:
            a.put(x, y, "#2C3A44")
    a.hline(2, 69, 28, "#04070A") if False else None
    return a


# ============================================================ 連接線 tiles
def line_tiles():
    # 水平：16x8 輸出（8x4 藝術像素）→ 中間 2px 高光 + 上下暗邊
    h = A(8, 4)
    h.hline(0, 7, 1, "#DCE8EE"); h.hline(0, 7, 2, "#8FA6B5"); h.hline(0, 7, 3, "#31434F")
    h.put(0, 0, "#0A1118"); h.put(4, 0, "#0A1118")
    v = A(4, 8)
    v.vline(1, 0, 7, "#DCE8EE"); v.vline(2, 0, 7, "#8FA6B5"); v.vline(3, 0, 7, "#31434F")
    c = A(8, 8)
    # 右上轉角
    c.hline(0, 5, 1, "#DCE8EE"); c.hline(0, 5, 2, "#8FA6B5"); c.hline(0, 5, 3, "#31434F")
    c.vline(5, 1, 7, "#DCE8EE"); c.vline(6, 1, 7, "#8FA6B5"); c.vline(7, 1, 7, "#31434F")
    c.put(4, 1, "#8FA6B5")
    return h, v, c


def icon_essence() -> A:
    a = A(16, 16)
    pal = BRANCH["core"]
    # 晶石
    a.poly([(8, 1), (12, 5), (13, 10), (8, 15), (3, 10), (4, 5)], pal["base"])
    a.poly([(8, 1), (4, 5), (4, 10), (8, 15), (8, 1)], pal["pale"])
    a.poly([(8, 1), (12, 5), (8, 8), (8, 1)], pal["hi"])
    a.poly([(12, 5), (13, 10), (8, 15), (8, 8)], pal["dark"])
    a.vline(8, 2, 8, PAL["white"])
    a.put(5, 6, PAL["white"]); a.put(6, 5, PAL["white"]); a.put(10, 9, pal["hi"])
    # 金邊小托
    a.put(4, 15, PAL["gold"]); a.put(5, 15, PAL["gold_hi"]); a.put(10, 15, PAL["gold_hi"]); a.put(11, 15, PAL["gold"])
    a.add_outline()
    return a


def compose_max(base: A, out_size: int) -> A:
    """把 lit 節點與滿級金框 + 完成標記合成為同尺寸滿級素材。"""
    overlay = frame_overlay(out_size // SCALE, "max")
    out = A(out_size // SCALE, out_size // SCALE)
    out.paste(base, (out.w - base.w) // 2, (out.h - base.h) // 2)
    out.paste(overlay, 0, 0)
    return out


# ============================================================ 生成全部
def build_all():
    OUT.mkdir(parents=True, exist_ok=True)
    manifest = {"style": "HD Pixel Art", "baked_scale": SCALE, "palette": {**PAL, "branches": BRANCH, "hero_branches": HERO_BRANCH}, "files": {}}

    def emit(a: A, name: str, meta: dict | None = None):
        a.save(OUT / name)
        info = {"size": [a.w * SCALE, a.h * SCALE], "art": [a.w, a.h]}
        if meta:
            info.update(meta)
        manifest["files"][name] = info

    # 核心
    core = core_crystal(BRANCH["core"])
    emit(core, "core_crystal.png", {"note": "中央大型多面水晶核心"})

    # 徽章
    for b in BRANCH_IDS:
        emit(badge(b), "badge_%s.png" % b, {"note": "分支徽章 " + b})

    # 節點（dim / lit / max）
    for b in BRANCH_IDS:
        pal = BRANCH[b]
        # 普通（48）：僅 lit / dim，max 由覆蓋框合成
        emit(crystal_shard(NEUTRAL), "node_normal_%s_dim.png" % b, {"kind": "normal", "state": "dim"})
        emit(crystal_shard(pal), "node_normal_%s_lit.png" % b, {"kind": "normal", "state": "lit"})
        # 主幹（64）
        emit(trunk_badge(NEUTRAL, NEUTRAL_GOLD), "node_trunk_%s_dim.png" % b, {"kind": "trunk", "state": "dim"})
        emit(trunk_badge(pal), "node_trunk_%s_lit.png" % b, {"kind": "trunk", "state": "lit"})
        emit(compose_max(trunk_badge(pal), 64), "node_trunk_%s_max.png" % b, {"kind": "trunk", "state": "max"})
        # 關鍵（72）
        emit(key_relic(NEUTRAL), "node_key_%s_dim.png" % b, {"kind": "key", "state": "dim"})
        emit(key_relic(pal), "node_key_%s_lit.png" % b, {"kind": "key", "state": "lit"})
        emit(compose_max(key_relic(pal), 72), "node_key_%s_max.png" % b, {"kind": "key", "state": "max"})
        # 增量（72）
        emit(incr_pedestal(NEUTRAL, False), "node_incr_%s_dim.png" % b, {"kind": "increment", "state": "dim"})
        emit(incr_pedestal(pal), "node_incr_%s_lit.png" % b, {"kind": "increment", "state": "lit"})
        emit(compose_max(incr_pedestal(pal), 72), "node_incr_%s_max.png" % b, {"kind": "increment", "state": "max"})
        # 可購買（普通節點 + 青框）合成示例
        nv = A(32, 32)
        nv.paste(crystal_shard(pal), 4, 4)
        nv.paste(frame_overlay(32, "avail"), 0, 0)
        emit(nv, "node_normal_%s_avail.png" % b, {"kind": "normal", "state": "avail"})

    # ---- 英雄星盤素材：紋章核心、四星域徽章、符文石普通節點、主幹、關鍵 ----
    emit(hero_core(HERO_BRANCH["stat"]), "hero_core.png", {"note": "英雄星盤中央紋章核心（盾徽＋守晶之劍＋金冠＋羽翼）"})
    for b in HERO_BRANCH_IDS:
        emit(badge(b), "badge_%s.png" % b, {"note": "英雄星域徽章 " + b})
    for b in HERO_BRANCH_IDS:
        pal = BRANCH[b]
        # 普通（48）：符文石
        emit(rune_stone(NEUTRAL), "node_normal_%s_dim.png" % b, {"kind": "normal", "state": "dim", "tree": "hero"})
        emit(rune_stone(pal), "node_normal_%s_lit.png" % b, {"kind": "normal", "state": "lit", "tree": "hero"})
        nv = A(32, 32)
        nv.paste(rune_stone(pal), 4, 4)
        nv.paste(frame_overlay(32, "avail"), 0, 0)
        emit(nv, "node_normal_%s_avail.png" % b, {"kind": "normal", "state": "avail", "tree": "hero"})
        # 主幹（64）：八角徽章
        emit(trunk_badge(NEUTRAL, NEUTRAL_GOLD), "node_trunk_%s_dim.png" % b, {"kind": "trunk", "state": "dim", "tree": "hero"})
        emit(trunk_badge(pal), "node_trunk_%s_lit.png" % b, {"kind": "trunk", "state": "lit", "tree": "hero"})
        emit(compose_max(trunk_badge(pal), 64), "node_trunk_%s_max.png" % b, {"kind": "trunk", "state": "max", "tree": "hero"})
        # 關鍵（72）：金冠星芒遺物
        emit(key_relic(NEUTRAL), "node_key_%s_dim.png" % b, {"kind": "key", "state": "dim", "tree": "hero"})
        emit(key_relic(pal), "node_key_%s_lit.png" % b, {"kind": "key", "state": "lit", "tree": "hero"})
        emit(compose_max(key_relic(pal), 72), "node_key_%s_max.png" % b, {"kind": "key", "state": "max", "tree": "hero"})

    # 覆蓋框
    for size in (32, 36):
        suffix = "64" if size == 32 else "72"
        emit(frame_overlay(size, "avail"), "overlay_avail_%s.png" % suffix)
        emit(frame_overlay(size, "max"), "overlay_max_%s.png" % suffix)
        emit(frame_overlay(size, "select"), "overlay_select_%s.png" % suffix)
    emit(icon_lock(), "icon_lock.png")

    # 等級刻度
    for k in ("empty", "full", "gold", "next"):
        emit(pip(k), "pip_%s.png" % k)

    # 面板 / 按鈕
    emit(panel_box(64, 64, False), "tpanel.png", {"margin": [28, 28, 28, 28], "note": "星盤面板九宮格"})
    emit(panel_box(48, 48, True), "tpanel_inset.png", {"margin": [20, 20, 20, 20], "note": "內嵌凹槽九宮格"})
    for st in ("normal", "hover", "pressed", "disabled"):
        emit(button_box(st), "tbtn_%s.png" % st, {"margin": [20, 16, 20, 16], "note": "按鈕 " + st})

    # 連線 tiles
    h, v, c = line_tiles()
    emit(h, "line_h.png", {"note": "像素連接線（水平 tile）"})
    emit(v, "line_v.png", {"note": "像素連接線（垂直 tile）"})
    emit(c, "line_corner.png", {"note": "像素連接線（轉角 tile）"})

    # 貨幣圖標
    emit(icon_essence(), "icon_essence.png")

    (OUT / "manifest.json").write_text(json.dumps(manifest, ensure_ascii=False, indent=1), encoding="utf-8")
    return manifest


def contact_sheet():
    from PIL import ImageDraw
    W, H = 1720, 1320
    bg = Image.new("RGBA", (W, H), rgba("#0B1118"))
    # 棋盤底（表現透明）
    d = ImageDraw.Draw(bg)
    for y in range(0, H, 16):
        for x in range(0, W, 16):
            if (x // 16 + y // 16) % 2 == 0:
                d.rectangle((x, y, x + 15, y + 15), fill=rgba("#0E161F"))

    def font(sz):
        try:
            return ImageFont.truetype(str(ROOT / "assets/fonts/NotoSansTC-Variable.ttf"), sz)
        except Exception:
            return ImageFont.load_default()

    f_title = font(26); f_sub = font(15); f_label = font(13)

    def load(name):
        return Image.open(OUT / name).convert("RGBA")

    def paste(mat, name, cx, cy):
        im = load(name)
        bg.alpha_composite(im, (int(cx - im.width / 2), int(cy - im.height / 2)))

    d.text((32, 20), "水晶星盤 · HD Pixel Art 素材套件", font=f_title, fill=rgba(PAL["gold_pale"]))
    d.text((32, 58), "baked 2x · 透明背景 · 有限色階 · 左上光源 · 所有素材獨立排列", font=f_sub, fill=rgba("#8FA6B5"))

    # Row 1: core + badges
    d.text((32, 100), "01 中央核心與五分支徽章", font=f_sub, fill=rgba(PAL["ice_hi"]))
    paste(bg, "core_crystal.png", 130, 230)
    d.text((70, 330), "core_crystal", font=f_label, fill=rgba("#9FB3C8"))
    for i, b in enumerate(BRANCH_IDS):
        paste(bg, "badge_%s.png" % b, 300 + i * 110, 160)
        d.text((268 + i * 110, 205), "badge_" + b, font=f_label, fill=rgba(BRANCH[b]["hi"]))
    # Row 2: nodes
    d.text((32, 370), "02 節點類型 × 五大分支（dim / lit / max / 狀態覆蓋）", font=f_sub, fill=rgba(PAL["ice_hi"]))
    groups = [
        ("normal", 48, ["dim", "lit"], "avail", 64),
        ("trunk", 64, ["dim", "lit", "max"], "max", 64),
        ("key", 72, ["dim", "lit", "max"], "select", 72),
        ("incr", 72, ["dim", "lit", "max"], "pips", 72),
    ]
    for b_i, b in enumerate(BRANCH_IDS):
        y = 404 + b_i * 116
        paste(bg, "badge_%s.png" % b, 70, y + 38)
        d.text((48, y + 76), b, font=f_label, fill=rgba(BRANCH[b]["hi"]))
        x = 122
        for kind, size, states, extra, esize in groups:
            gw = len(states) * (size + 16) + esize + 26
            for j, st in enumerate(states):
                paste(bg, "node_%s_%s_%s.png" % (kind, b, st), x + j * (size + 16) + size // 2, y + 38)
                d.text((x + j * (size + 16) + 4, y + 78), st, font=f_label, fill=rgba("#7E93A3"))
            ex = x + len(states) * (size + 16) + 8
            if extra in ("avail", "max", "select"):
                paste(bg, "overlay_%s_%d.png" % (extra, esize), ex + esize // 2, y + 38)
                d.text((ex + 4, y + 78), extra, font=f_label, fill=rgba("#8AF0DC" if extra == "avail" else PAL["gold_hi"] if extra == "max" else "#D6F0F0"))
            else:
                for pi in range(5):
                    bg.alpha_composite(load("pip_full.png" if pi < 3 else "pip_next.png"), (ex + pi * 12 + 12, y + 56))
                d.text((ex + 4, y + 78), "pips 3/5", font=f_label, fill=rgba(PAL["gold_hi"]))
            x += gw + 26
            if x > W - 180:
                break
    # Row 3: widgets
    y3 = 990
    d.text((32, y3), "03 元件：等級刻度 / 鎖 / 貨幣 / 連線", font=f_sub, fill=rgba(PAL["ice_hi"]))
    for i, k in enumerate(["empty", "full", "gold", "next"]):
        im = load("pip_%s.png" % k)
        bg.alpha_composite(im, (40 + i * 34, y3 + 44))
        d.text((32 + i * 34, y3 + 70), k, font=f_label, fill=rgba("#9FB3C8"))
    paste(bg, "icon_lock.png", 250, y3 + 52)
    paste(bg, "icon_essence.png", 310, y3 + 52)
    d.text((226, y3 + 74), "lock", font=f_label, fill=rgba("#9FB3C8"))
    d.text((288, y3 + 74), "essence", font=f_label, fill=rgba("#9FB3C8"))
    for i, nm in enumerate(["line_h.png", "line_v.png", "line_corner.png"]):
        im = load(nm)
        bg.alpha_composite(im, (370 + i * 44, y3 + 44))
        d.text((366 + i * 44, y3 + 74), nm.replace("line_", "").replace(".png", ""), font=f_label, fill=rgba("#9FB3C8"))

    # Row 4: panel & buttons (variable size 9-slice demo)
    d.text((32, 1090), "04 面板邊框 / 按鈕四態（九宮格拉伸）", font=f_sub, fill=rgba(PAL["ice_hi"]))

    def nine(name, w, h, margin):
        im = load(name)
        ml, mt, mr, mb = margin
        out = Image.new("RGBA", (w, h), (0, 0, 0, 0))
        # 簡易 9-slice
        xs = [(0, ml, 0, ml), (ml, im.width - mr, ml, w - mr), (im.width - mr, im.width, w - mr, w)]
        ys = [(0, mt, 0, mt), (mt, im.height - mb, mt, h - mb), (im.height - mb, im.height, h - mb, h)]
        for sx0, sx1, dx0, dx1 in xs:
            for sy0, sy1, dy0, dy1 in ys:
                if sx1 <= sx0 or sy1 <= sy0 or dx1 <= dx0 or dy1 <= dy0:
                    continue
                crop = im.crop((sx0, sy0, sx1, sy1)).resize((dx1 - dx0, dy1 - dy0), Image.NEAREST)
                out.alpha_composite(crop, (dx0, dy0))
        return out

    bg.alpha_composite(nine("tpanel.png", 360, 170, (28, 28, 28, 28)), (32, 1124))
    d.text((48, 1244), "tpanel.png 9-slice 360×170", font=f_label, fill=rgba("#8FA6B5"))
    bg.alpha_composite(nine("tpanel_inset.png", 190, 84, (20, 20, 20, 20)), (420, 1168))
    d.text((420, 1260), "tpanel_inset.png", font=f_label, fill=rgba("#8FA6B5"))
    for i, st in enumerate(["normal", "hover", "pressed", "disabled"]):
        bg.alpha_composite(nine("tbtn_%s.png" % st, 168, 52, (20, 16, 20, 16)), (636 + (i % 2) * 186, 1124 + (i // 2) * 74))
        d.text((636 + (i % 2) * 186, 1180 + (i // 2) * 74), st, font=f_label, fill=rgba("#8FA6B5"))

    # 狀態總覽（右側）
    d.text((1010, 1124), "lore: 鎖定 = dim + icon_lock · 可購買 = dim + avail 青框", font=f_label, fill=rgba("#7E93A3"))
    d.text((1010, 1148), "已購買 = lit · 滿級 = max 金框 + 完成勾 · 選中 = select 虛線框", font=f_label, fill=rgba("#7E93A3"))
    d.text((1010, 1172), "增量節點 = 晶石底座 + 5 格等級刻度（3/5 示例）", font=f_label, fill=rgba("#7E93A3"))
    d.text((1010, 1210), "5 分支色：晶核 #8FD8F2 / 箭塔 #6FC7A8 / 防線 #D9B36C / 共振 #B08CE0 / 收穫 #7EDB8F", font=f_label, fill=rgba("#7E93A3"))

    bg.convert("RGB").save(SHEET)


def contact_sheet_hero():
    """英雄星盤素材拼版：紋章核心、四星域徽章、符文石/主幹/關鍵節點各狀態。"""
    W, H = 1720, 1030
    bg = Image.new("RGBA", (W, H), rgba("#0B1118"))
    d = ImageDraw.Draw(bg)
    for y in range(0, H, 16):
        for x in range(0, W, 16):
            if (x // 16 + y // 16) % 2 == 0:
                d.rectangle((x, y, x + 15, y + 15), fill=rgba("#0E161F"))

    def font(sz):
        try:
            return ImageFont.truetype(str(ROOT / "assets/fonts/NotoSansTC-Variable.ttf"), sz)
        except Exception:
            return ImageFont.load_default()

    f_title = font(26); f_sub = font(15); f_label = font(13)

    def load(name):
        return Image.open(OUT / name).convert("RGBA")

    def paste(name, cx, cy):
        im = load(name)
        bg.alpha_composite(im, (int(cx - im.width / 2), int(cy - im.height / 2)))

    d.text((32, 20), "英雄星盤 · HD Pixel Art 素材套件", font=f_title, fill=rgba(PAL["gold_pale"]))
    d.text((32, 58), "baked 2x · 透明背景 · 有限色階 · 左上光源 · 與水晶星盤同一像素密度與光源", font=f_sub, fill=rgba("#8FA6B5"))

    # Row 1: hero core + badges
    d.text((32, 100), "01 紋章核心與四星域徽章（四維／主動／被動／質變）", font=f_sub, fill=rgba(PAL["gold_hi"]))
    paste("hero_core.png", 150, 232)
    d.text((80, 318), "hero_core.png", font=f_label, fill=rgba("#9FB3C8"))
    d.text((80, 340), "盾徽＋守晶之劍＋金冠＋羽翼", font=f_label, fill=rgba("#7E93A3"))
    for i, b in enumerate(HERO_BRANCH_IDS):
        cx = 430 + i * 150
        paste("badge_%s.png" % b, cx, 190)
        d.text((cx - 46, 232), "badge_" + b, font=f_label, fill=rgba(HERO_BRANCH[b]["hi"]))
        d.text((cx - 46, 254), HERO_BRANCH[b]["hi"], font=f_label, fill=rgba("#7E93A3"))
    labels = [
        "四維 = 四芒羅盤星＋四角小菱形（力／敏／體／精）",
        "主動 = 交叉雙劍＋金護手＋中心火花",
        "被動 = 翡翠之心＋治癒十字",
        "質變 = 三尖金冠＋中央紫晶寶石",
    ]
    for i, t in enumerate(labels):
        d.text((980, 160 + i * 30), t, font=f_label, fill=rgba("#9FB3C8"))

    # Row 2: nodes
    d.text((32, 372), "02 節點類型 × 四星域（普通＝符文石／主幹＝八角徽章／關鍵＝星芒遺物；dim / lit / max / 覆蓋）", font=f_sub, fill=rgba(PAL["gold_hi"]))
    y0 = 408
    for i, b in enumerate(HERO_BRANCH_IDS):
        y = y0 + i * 132
        paste("badge_%s.png" % b, 70, y + 46)
        d.text((48, y + 84), b, font=f_label, fill=rgba(HERO_BRANCH[b]["hi"]))
        x = 132
        # normal 48
        for j, st in enumerate(["dim", "lit"]):
            paste("node_normal_%s_%s.png" % (b, st), x + j * 62 + 24, y + 44)
            d.text((x + j * 62 + 8, y + 76), st, font=f_label, fill=rgba("#7E93A3"))
        paste("overlay_avail_64.png", x + 2 * 62 + 24, y + 44)
        d.text((x + 2 * 62 + 4, y + 76), "avail", font=f_label, fill=rgba("#8AF0DC"))
        x += 3 * 62 + 28
        # trunk 64
        for j, st in enumerate(["dim", "lit", "max"]):
            paste("node_trunk_%s_%s.png" % (b, st), x + j * 76 + 32, y + 44)
            d.text((x + j * 76 + 12, y + 82), st, font=f_label, fill=rgba("#7E93A3"))
        x += 3 * 76 + 28
        # key 72
        for j, st in enumerate(["dim", "lit", "max"]):
            paste("node_key_%s_%s.png" % (b, st), x + j * 84 + 36, y + 44)
            d.text((x + j * 84 + 14, y + 86), st, font=f_label, fill=rgba("#7E93A3"))
        x += 3 * 84 + 16
        paste("overlay_select_72.png", x + 36, y + 44)
        d.text((x + 14, y + 86), "select", font=f_label, fill=rgba("#D6F0F0"))

    # Row 3: notes
    y3 = H - 96
    d.text((32, y3), "狀態：鎖定 = dim＋小鎖 · 可購買 = lit/dim＋冷青 avail 框 · 已購買 = lit · 滿級 = max 金框＋完成勾 · 選中 = select 框", font=f_label, fill=rgba("#9FB3C8"))
    d.text((32, y3 + 26), "英雄四色：四維 #86C2EA · 主動 #E99B56 · 被動 #74D6A4 · 質變 #B48CE8（皆帶深藍灰底與舊金框，與水晶五色區隔）", font=f_label, fill=rgba("#9FB3C8"))
    d.text((32, y3 + 52), "英雄星盤無增量節點；共 58 節點＝核心 1＋關鍵 13（九質變＋四維終階）＋主幹 14＋普通 30", font=f_label, fill=rgba("#7E93A3"))

    bg.convert("RGB").save(HERO_SHEET)


if __name__ == "__main__":
    m = build_all()
    contact_sheet()
    contact_sheet_hero()
    print("files:", len(m["files"]))
    print("sheet:", SHEET)
    print("sheet:", HERO_SHEET)
