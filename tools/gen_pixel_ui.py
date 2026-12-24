#!/usr/bin/env python3
"""Generate original high-precision pixel UI kit for Crystal Survivors.

Design target (2026-12-23 revision):
  * 高精度像素：每个像素刻意排布，二值 alpha、整数网格、无抗锯齿、无随机噪点毛边。
  * 深蓝灰 / 冷青绿 / 旧金配色；阶梯倒角、清晰 1px 描边、双层斜角、对称旧金角花。
  * 9-slice 可拉伸区保持纯色或低对比结构，杜绝拉丝与「毛毛」；亮色装饰只落在四角块。
  * 血条：实体深色槽＋清晰边框＋可无缝平铺的分段填充，取代旧版锯齿虚线。

9-slice margins are recorded in assets/ui/manifest.json (already baked at scale).

Re-run order (tools/probes/README.md §5) — before editing anything read
design/assets-inventory.md:80 and docs/studio/04-asset-spec.md:384:
  1) python tools/gen_pixel_ui.py        # this script: 22 PNG + manifest merge
  2) python tools/gen_ui_icons.py        # 14 icon_elem_* PNG (+ manifest merge)
  3) python tools/recolor_boss_bar.py    # bar_fill_boss.png palette swap (idempotent)
  4) godot --headless --path . --import  # refresh .import / uid cache

Manifest contract: this script MERGES assets/ui/manifest.json — it only refreshes the
entries it owns (22 keys) and keeps every other key (the 14 icon_elem_* from
tools/gen_ui_icons.py) untouched, in the original key order. Running it twice in a row
must leave both manifest.json and every PNG byte-identical (git diff empty).
bar_fill_boss.png is owned by tools/recolor_boss_bar.py once recolored: when the file on
disk already carries the v1.1 palette (recolor_boss_bar.SWAP / KEEP) this script skips
the write and only refreshes the manifest entry.
"""
from __future__ import annotations

import json
import math
import random
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[1]
TOOLS = Path(__file__).resolve().parent
if str(TOOLS) not in sys.path:
    sys.path.insert(0, str(TOOLS))
# 单一来源：boss 血条改色的旧/新色板（recolor_boss_bar.py 只在 main() 里才动文件）
from recolor_boss_bar import KEEP as BOSS_BAR_KEEP, SWAP as BOSS_BAR_SWAP  # noqa: E402

OUT = ROOT / "assets" / "ui"
EXPORT = ROOT / "design" / "ui-export"
OUT.mkdir(parents=True, exist_ok=True)
EXPORT.mkdir(parents=True, exist_ok=True)

P = {
    "void":      (9, 14, 19, 255),
    "night":     (23, 33, 43, 255),
    "night2":    (28, 40, 51, 255),
    "slate":     (37, 51, 62, 255),
    "slate_hi":  (52, 67, 75, 255),
    "steel":     (75, 95, 104, 255),
    "cyan_dk":   (47, 92, 92, 255),
    "cyan":      (77, 130, 128, 255),
    "cyan_hi":   (114, 178, 172, 255),
    "ice":       (165, 215, 216, 255),
    "ice_hi":    (214, 240, 240, 255),
    "moss":      (82, 98, 78, 255),
    "gold_dk":   (122, 98, 56, 255),
    "gold":      (183, 154, 96, 255),
    "gold_hi":   (224, 198, 138, 255),
    "text":      (228, 236, 239, 255),
    "danger_dk": (118, 55, 46, 255),
    "danger":    (200, 106, 84, 255),
    "danger_hi": (232, 158, 124, 255),
    "violet_dk": (70, 52, 92, 255),
    "violet":    (126, 96, 152, 255),
}

MANIFEST = {"format_version": 2, "style": "high-precision-pixel",
            "palette": {k: "#%02X%02X%02X" % v[:3] for k, v in P.items()}, "textures": {}}


def new(w: int, h: int) -> tuple[np.ndarray, ImageDraw.ImageDraw]:
    a = np.zeros((h, w, 4), dtype=np.uint8)
    return a, ImageDraw.Draw(Image.fromarray(a))


def draw(a: np.ndarray) -> ImageDraw.ImageDraw:
    return ImageDraw.Draw(Image.fromarray(a))


def col(c: str | tuple[int, int, int, int]) -> tuple[int, int, int, int]:
    return P[c] if isinstance(c, str) else c


def px(a: np.ndarray, x: int, y: int, c: str | tuple[int, int, int, int]) -> None:
    h, w = a.shape[:2]
    if 0 <= x < w and 0 <= y < h:
        a[y, x] = col(c)


def rect(a: np.ndarray, x: int, y: int, w: int, h: int,
         c: str | tuple[int, int, int, int]) -> None:
    H, W = a.shape[:2]
    a[max(0, y):min(H, y + h), max(0, x):min(W, x + w)] = col(c)


def diamond(a: np.ndarray, cx: int, cy: int, r: int,
            c: str | tuple[int, int, int, int], hi: str | None = None) -> None:
    for dy in range(-r, r + 1):
        half = r - abs(dy)
        for dx in range(-half, half + 1):
            px(a, cx + dx, cy + dy, c)
    if hi and r >= 2:
        for dy in range(-r + 1, 0):
            half = r - abs(dy)
            for dx in range(-half // 2, half // 2 + 1):
                px(a, cx + dx, cy + dy, hi)


def chamfer_mask(w: int, h: int, inset: int, ch: int) -> np.ndarray:
    """Boolean mask of a chamfered rectangle (corners cut diagonally)."""
    ys, xs = np.mgrid[0:h, 0:w]
    x0, y0, x1, y1 = inset, inset, w - 1 - inset, h - 1 - inset
    ok = (xs >= x0) & (xs <= x1) & (ys >= y0) & (ys <= y1)
    if ch > 0:
        c1 = (xs - x0) + (ys - y0) >= ch
        c2 = (x1 - xs) + (ys - y0) >= ch
        c3 = (xs - x0) + (y1 - ys) >= ch
        c4 = (x1 - xs) + (y1 - ys) >= ch
        ok = ok & c1 & c2 & c3 & c4
    return ok


def pixel_frame(a: np.ndarray, w: int, h: int, body: str,
                outline: str = "void", hi: str = "slate_hi",
                lo: str = "night", ch: int = 3, inset: int = 1) -> None:
    """Crisp chamfered double-bevel frame. Stretch center stays uniform."""
    a[:, :] = col(outline)
    outer = chamfer_mask(w, h, inset, ch)
    inner = chamfer_mask(w, h, inset + 1, max(0, ch - 1))
    deep = chamfer_mask(w, h, inset + 2, max(0, ch - 2))
    a[outer] = col("slate")
    a[inner] = col(body)
    # 1px top/left bevel highlight, bottom/right shadow along the inner rim
    ys, xs = np.mgrid[0:h, 0:w]
    rim = inner & ~deep
    a[rim & ((ys < h // 2) | (xs < w // 2))] = col(hi)
    a[rim & ((ys >= h // 2) & (xs >= w // 2))] = col(lo)


def corner_bracket(a: np.ndarray, cx: int, cy: int, sx: int, sy: int,
                   bright: bool = True, reach: int = 9, crystal: bool = True) -> None:
    """Deliberate stepped old-gold corner filigree (symmetric, no random dust)."""
    gold = "gold_hi" if bright else "gold"
    # Outer L, 1px stepped
    for i in range(2, reach + 1):
        px(a, cx + sx * i, cy + sy * 1, "gold_dk" if i > reach - 3 else gold)
        px(a, cx + sx * 1, cy + sy * i, "gold_dk" if i > reach - 3 else gold)
    # Inner stepped L
    for i in range(3, reach - 2):
        px(a, cx + sx * i, cy + sy * 3, gold if i % 3 else "gold_dk")
        px(a, cx + sx * 3, cy + sy * i, gold if i % 3 else "gold_dk")
    # Corner keystone
    rect(a, cx, cy, 3, 3, "gold_dk")
    px(a, cx + sx * 1, cy + sy * 1, gold)
    px(a, cx + sx * 2, cy + sy * 2, "gold_hi" if bright else "gold")
    # Small crystal pip near the corner
    if crystal:
        px(a, cx + sx * (reach - 3), cy + sy * (reach - 3), "cyan_hi")
        px(a, cx + sx * (reach - 4), cy + sy * (reach - 3), "ice")
        px(a, cx + sx * (reach - 3), cy + sy * (reach - 4), "ice")


def manifest_entry(size: tuple[int, int] | list[int], margin: tuple[int, int, int, int] | None,
                   scale: int, note: str) -> dict:
    """One manifest texture record (key order: size, baked_scale, margin, note)."""
    entry = {"size": list(size), "baked_scale": scale}
    if margin:
        entry["margin"] = [m * scale for m in margin]
    if note:
        entry["note"] = note
    return entry


def save(a: np.ndarray, name: str, margin: tuple[int, int, int, int] | None = None,
         scale: int = 2, note: str = "") -> None:
    im = Image.fromarray(a, mode="RGBA")
    if scale > 1:
        im = im.resize((im.width * scale, im.height * scale), Image.Resampling.NEAREST)
    im.save(OUT / name, optimize=True)
    MANIFEST["textures"][name] = manifest_entry(im.size, margin, scale, note)


# 1) Main panel -------------------------------------------------------------
def make_panel() -> None:
    w, h = 64, 64
    a, _ = new(w, h)
    pixel_frame(a, w, h, "night", ch=4, inset=1, hi="slate_hi", lo="void")
    # Subtle stepped inner recess at the four corners only (center stays clean)
    for cx, cy, sx, sy in [(5, 5, 1, 1), (w - 6, 5, -1, 1),
                           (5, h - 6, 1, -1), (w - 6, h - 6, -1, -1)]:
        corner_bracket(a, cx, cy, sx, sy, True, reach=11, crystal=True)
    save(a, "panel.png", (14, 14, 14, 14), 2, "高精度像素面板：倒角雙框＋對稱舊金角花")


# 2) Inset panel ------------------------------------------------------------
def make_panel_inset() -> None:
    w, h = 64, 64
    a, _ = new(w, h)
    pixel_frame(a, w, h, "void", ch=4, inset=1, hi="slate", lo="night2")
    for cx, cy, sx, sy in [(5, 5, 1, 1), (w - 6, 5, -1, 1),
                           (5, h - 6, 1, -1), (w - 6, h - 6, -1, -1)]:
        corner_bracket(a, cx, cy, sx, sy, False, reach=9, crystal=False)
    save(a, "panel_inset.png", (12, 12, 12, 12), 2, "高精度內嵌槽：暗色倒角＋低調角花")


# 3) Buttons ----------------------------------------------------------------
def make_button(state: str) -> None:
    w, h = 72, 28
    a, _ = new(w, h)
    if state == "disabled":
        body, hi, lo = "night", "slate", "void"
        bright, crystal = False, False
    elif state == "pressed":
        body, hi, lo = "void", "cyan_dk", "night"
        bright, crystal = False, True
    elif state == "hover":
        body, hi, lo = "cyan_dk", "ice", "cyan_dk"
        bright, crystal = True, True
    else:
        body, hi, lo = "slate", "slate_hi", "night"
        bright, crystal = True, True
    pixel_frame(a, w, h, body, ch=3, inset=1, hi=hi, lo=lo)
    for cx, cy, sx, sy in [(4, 4, 1, 1), (w - 5, 4, -1, 1),
                           (4, h - 5, 1, -1), (w - 5, h - 5, -1, -1)]:
        corner_bracket(a, cx, cy, sx, sy, bright, reach=8, crystal=crystal)
    if state == "hover":
        # crisp 1px cyan inner line confined to corner blocks (no center streak)
        for x in range(10, 16):
            px(a, x, 4, "ice")
            px(a, w - 1 - x, 4, "ice")
    save(a, f"btn_{state}.png", (10, 8, 10, 8), 2, f"高精度像素按鈕 {state}")


# 4) Bars: solid trough + crisp bevel + seamless segmented fill -------------
def make_bar_frame() -> None:
    w, h = 40, 16
    a, _ = new(w, h)
    pixel_frame(a, w, h, "void", ch=2, inset=0, hi="slate_hi", lo="night")
    # Crisp gold end caps, confined to left/right margin blocks
    for cx, sx in [(3, 1), (w - 4, -1)]:
        rect(a, cx, 2, 2, h - 4, "gold_dk")
        px(a, cx + sx, 2, "gold_hi")
        px(a, cx + sx, h - 3, "gold_hi")
        px(a, cx + sx, h // 2, "gold")
    save(a, "bar_frame.png", (6, 4, 6, 4), 2, "高精度血條外框：實心深槽＋舊金端帽")


def boss_bar_already_recolored() -> bool:
    """True when OUT/bar_fill_boss.png already carries tools/recolor_boss_bar.py's palette.

    Old / new colours both come from recolor_boss_bar.SWAP (+ KEEP for the kept top
    highlight), so that script stays the single source of truth for this asset.
    """
    p = OUT / "bar_fill_boss.png"
    if not p.exists():
        return False
    arr = np.asarray(Image.open(p).convert("RGBA"))
    opaque = arr[..., 3] == 255
    if not opaque.any():
        return False
    cols = {tuple(int(c) for c in pixel[:3]) for pixel in arr[opaque][:, :3]}
    old_cols = set(BOSS_BAR_SWAP.keys())
    new_cols = set(BOSS_BAR_SWAP.values()) | {tuple(BOSS_BAR_KEEP)}
    return not (cols & old_cols) and cols <= new_cols


def make_bar_fill(name: str, dark: str, mid: str, light: str, seed: int,
                  keep_on_disk: bool = False) -> None:
    """Seamless tileable segmented bar fill — crisp highlight, no ragged noise.

    keep_on_disk=True: the PNG on disk is the recolored asset owned by
    tools/recolor_boss_bar.py — do not regenerate it, only refresh the manifest record.
    """
    w, h = 32, 8
    if keep_on_disk:
        MANIFEST["textures"][f"bar_fill_{name}.png"] = manifest_entry(
            (w * 2, h * 2), (4, 2, 4, 2), 2, f"高精度無縫分段填充 {name}")
        return
    a, _ = new(w, h)
    rect(a, 0, 1, w, h - 2, col(mid))
    rect(a, 0, 1, w, 1, col(light))       # top specular line
    rect(a, 0, h - 2, w, 1, col(dark))    # bottom shade
    # Segment dividers every 8 px (tileable, deliberate)
    for sx in range(0, w, 8):
        rect(a, sx, 1, 1, h - 2, col(dark))
        px(a, sx + 1, 2, col(light))
    save(a, f"bar_fill_{name}.png", (4, 2, 4, 2), 2, f"高精度無縫分段填充 {name}")


# 5) Card frame -------------------------------------------------------------
def make_card_frame() -> None:
    w, h = 112, 144
    a, _ = new(w, h)
    pixel_frame(a, w, h, "night", ch=5, inset=1, hi="slate_hi", lo="void")
    for cx, cy, sx, sy in [(6, 6, 1, 1), (w - 7, 6, -1, 1),
                           (6, h - 7, 1, -1), (w - 7, h - 7, -1, -1)]:
        corner_bracket(a, cx, cy, sx, sy, True, reach=14, crystal=True)
    save(a, "card_frame.png", (16, 16, 16, 16), 2, "高精度卡片框：倒角＋對稱符文角花")


# 6) Dialogue frame ---------------------------------------------------------
def make_dialogue() -> None:
    w, h = 144, 64
    a, _ = new(w, h)
    pixel_frame(a, w, h, "night2", ch=4, inset=1, hi="slate_hi", lo="void")
    for cx, cy, sx, sy in [(5, 5, 1, 1), (w - 6, 5, -1, 1),
                           (5, h - 6, 1, -1), (w - 6, h - 6, -1, -1)]:
        corner_bracket(a, cx, cy, sx, sy, True, reach=11, crystal=True)
    save(a, "dialogue.png", (16, 12, 16, 12), 2, "高精度對話框：乾淨深石板底＋舊金角花")


# 7) Divider: symmetric stepped rune bar + center crystal -------------------
def make_divider() -> None:
    w, h = 64, 12
    a, _ = new(w, h)
    # symmetric stepped gold lines with a deliberate gap for the center crystal
    for i in range(4, 27):
        d = abs(i - 15)
        if d > 2:
            px(a, i, 6, "gold_dk" if d > 7 else "gold")
            px(a, w - 1 - i, 6, "gold_dk" if d > 7 else "gold")
        if 5 <= d <= 9:
            px(a, i, 5, "gold_hi")
            px(a, w - 1 - i, 5, "gold_hi")
    # end caps
    for ex in (2, w - 3):
        diamond(a, ex, 6, 2, "gold_dk", "gold_hi")
    diamond(a, w // 2, 6, 5, "cyan_dk", "ice")
    diamond(a, w // 2, 5, 3, "ice", "ice_hi")
    px(a, w // 2, 2, "gold_hi")
    px(a, w // 2, 10, "gold_hi")
    save(a, "divider.png", (14, 2, 14, 2), 2, "高精度對稱符文分割線＋中心晶鑽")


# 8) High-precision icons (crisp silhouettes, no random dust) ----------------
def icon_play() -> None:
    a, _ = new(24, 24)
    # Clean right-pointing triangle (apex at x=21, base x=7), 1px dark outline
    shape = np.zeros((24, 24), dtype=bool)
    for y in range(4, 21):
        span = int(round((1.0 - abs(y - 12) / 8.5) * 14))
        for x in range(7, 8 + span):
            shape[y, x] = True
    for y in range(24):
        for x in range(24):
            if shape[y, x]:
                for oy in (-1, 0, 1):
                    for ox in (-1, 0, 1):
                        if 0 <= y + oy < 24 and 0 <= x + ox < 24 and not shape[y + oy, x + ox]:
                            px(a, x + ox, y + oy, "void")
    for y in range(4, 21):
        span = int(round((1.0 - abs(y - 12) / 8.5) * 14))
        for x in range(7, 8 + span):
            px(a, x, y, "gold_hi" if x >= 5 + span else "gold")
            if y == 12 and x >= 12:
                px(a, x, y, "ice_hi")
    save(a, "icon_play.png", None, 3, "高精度開始圖標：舊金箭頭")


def icon_hero() -> None:
    a, _ = new(24, 24)
    # hair (blue-purple ponytail)
    rect(a, 8, 3, 7, 6, "violet_dk")
    rect(a, 9, 3, 5, 2, "violet")
    for i in range(6):
        px(a, 15 + i // 2, 4 + i, "violet")
        px(a, 16 + i // 2, 4 + i, "violet_dk")
    # face
    rect(a, 10, 6, 4, 4, "gold_hi")
    px(a, 11, 8, "void")
    # green jacket + white inner
    rect(a, 7, 11, 10, 7, "cyan_dk")
    rect(a, 10, 11, 4, 7, "text")
    rect(a, 8, 11, 2, 7, "cyan")
    rect(a, 14, 11, 2, 7, "cyan")
    px(a, 8, 13, "ice")
    # legs
    rect(a, 9, 18, 2, 4, "slate_hi")
    rect(a, 13, 18, 2, 4, "slate_hi")
    # sword
    for i in range(9):
        px(a, 18 + i // 3, 16 - i, "ice_hi")
    save(a, "icon_hero.png", None, 3, "高精度英雄圖標：劍士剪影")


def icon_equip() -> None:
    a, _ = new(24, 24)
    # shield
    for y in range(5, 18):
        half = 6 if y < 13 else max(1, 6 - (y - 12))
        for x in range(7 - half // 2, 7 + half // 2 + 1):
            px(a, x, y, "cyan_dk" if x == 7 - half // 2 else "cyan")
    for y in range(7, 15):
        px(a, 7, y, "ice")
    px(a, 7, 10, "ice_hi")
    # sword crossing diagonally
    for i in range(13):
        px(a, 12 + i, 20 - i, "gold_hi" if i > 6 else "ice_hi")
        px(a, 13 + i, 20 - i, "gold" if i > 6 else "ice")
    save(a, "icon_equip.png", None, 3, "高精度裝備圖標：晶盾與金劍")


def icon_tree() -> None:
    a, _ = new(24, 24)
    for cx, cy, r in [(8, 8, 4), (16, 7, 5), (5, 15, 3), (18, 16, 4), (12, 17, 3)]:
        diamond(a, cx, cy, r, "cyan", "ice_hi")
        diamond(a, cx, cy, max(1, r - 2), "ice", "ice_hi")
    save(a, "icon_tree.png", None, 3, "高精度水晶樹圖標：晶簇")


def icon_settings() -> None:
    a, _ = new(24, 24)
    # clean 8-tooth gear
    for y in range(4, 20):
        for x in range(4, 20):
            d2 = (x - 12) ** 2 + (y - 12) ** 2
            if 26 <= d2 <= 58:
                px(a, x, y, "gold" if d2 > 40 else "gold_dk")
    for i in range(8):
        ang = math.radians(i * 45)
        tx, ty = round(12 + math.cos(ang) * 8), round(12 + math.sin(ang) * 8)
        rect(a, tx - 1, ty - 1, 3, 3, "gold_hi")
    diamond(a, 12, 12, 3, "void")
    px(a, 12, 12, "ice")
    save(a, "icon_settings.png", None, 3, "高精度設定圖標：舊金齒輪")


def emblem_crystal() -> None:
    a, _ = new(44, 44)
    # Gold stepped frame around crystal
    for cx, cy, sx, sy in [(3, 3, 1, 1), (40, 3, -1, 1),
                           (3, 40, 1, -1), (40, 40, -1, -1)]:
        corner_bracket(a, cx, cy, sx, sy, True, reach=9, crystal=False)
    # Faceted crystal, crisp planes
    for y in range(6, 38):
        t = (y - 6) / 31.0
        half = int(2 + min(t, 1.0 - t) * 2 * 11) if t < 0.35 else int(13 * (1.0 - (t - 0.35) / 0.65))
        half = max(1, min(13, half))
        for x in range(22 - half, 22 + half + 1):
            if x < 20:
                c = "ice_hi" if y < 19 else "ice"
            elif x < 23:
                c = "ice" if y < 22 else "cyan_hi"
            else:
                c = "cyan" if y < 24 else "cyan_dk"
            px(a, x, y, c)
    px(a, 22, 6, "ice_hi")
    px(a, 22, 38, "gold_hi")
    save(a, "emblem_crystal.png", None, 3, "高精度水晶徽記：刻面晶體＋舊金框")


# 9) Cover fallback background: reuse clean stepped pixel forest ------------
def make_cover_bg() -> None:
    rng = random.Random(20261222)
    w, h = 400, 225
    a, _ = new(w, h)
    rect(a, 0, 0, w, h, P["void"])
    # Clean night sky bands (stepped, no scattered noise)
    for y in range(40, 165, 6):
        for x in range(0, w, 12):
            if rng.random() < 0.55:
                rect(a, x + rng.randint(0, 3), y + rng.randint(-1, 1), 8, 2, P["night"])
    mx, my = 82, 54
    diamond(a, mx, my, 15, "cyan_dk", "ice")
    diamond(a, mx, my, 9, "ice", "ice_hi")
    # Stepped tree silhouettes
    for layer, base_y, c_main, c_hi in [(0, 160, "night2", "slate"), (1, 182, "night", "moss")]:
        x = -10
        while x < w + 10:
            th = rng.randint(38, 66)
            cx = x + 7
            rect(a, cx - 1, base_y - th + 10, 3, th, P[c_main])
            for k in range(6):
                cy = base_y - th + 8 + k * (th // 7)
                half = 3 + k * 2
                for dy in range(-3, 5):
                    hw = max(1, half - abs(dy))
                    rect(a, cx - hw, cy + dy, hw * 2 + 1, 1, P[c_main])
            for _ in range(4):
                px(a, cx + rng.randint(-9, 9), base_y - rng.randint(10, th), c_hi)
            x += 16 + rng.randint(0, 4)
    rect(a, 0, 184, w, h - 184, P["night"])
    for x in range(0, w, 8):
        rect(a, x, 182 + rng.randint(-2, 2), 8, 3, P["moss"] if rng.random() < 0.4 else P["night2"])
    # crystal glow ring, stepped
    cx, cy = 290, 190
    for r in (46, 32, 20):
        for i in range(0, 360, 12):
            a0 = math.radians(i)
            px(a, round(cx + math.cos(a0) * r), round(cy + math.sin(a0) * r * 0.28), "cyan_dk")
    for sx, sy, r in [(cx - 38, 146, 4), (cx + 38, 140, 5)]:
        diamond(a, sx, sy, r * 2, "cyan", "ice_hi")
    save(a, "cover_bg.png", None, 4, "高精度像素夜森林備援封面")


def make_contact() -> None:
    names = [
        "panel.png", "panel_inset.png", "card_frame.png", "dialogue.png", "divider.png",
        "btn_normal.png", "btn_hover.png", "btn_pressed.png", "btn_disabled.png",
        "bar_frame.png", "bar_fill_crystal.png", "bar_fill_hp.png", "bar_fill_xp.png",
        "bar_fill_boss.png", "icon_play.png", "icon_hero.png", "icon_equip.png",
        "icon_tree.png", "icon_settings.png", "emblem_crystal.png",
    ]
    cols, cw, ch = 4, 280, 330
    rows = (len(names) + cols - 1) // cols
    sheet = Image.new("RGBA", (cols * cw, rows * ch), P["void"])
    sd = ImageDraw.Draw(sheet)
    for idx, name in enumerate(names):
        cx = (idx % cols) * cw
        cy = (idx // cols) * ch
        im = Image.open(OUT / name).convert("RGBA")
        sc = max(1, min((cw - 28) // im.width, (ch - 40) // im.height))
        disp = im.resize((im.width * sc, im.height * sc), Image.Resampling.NEAREST)
        px0 = cx + (cw - disp.width) // 2
        py0 = cy + 8 + (ch - 40 - disp.height) // 2
        for by in range(0, disp.height, 8):
            for bx in range(0, disp.width, 8):
                if ((bx // 8) + (by // 8)) % 2 == 0:
                    sd.rectangle([px0 + bx, py0 + by, px0 + bx + 7, py0 + by + 7], fill=(18, 24, 30, 255))
        sheet.alpha_composite(disp, (px0, py0))
        sd.text((cx + 12, cy + ch - 22), name, fill=P["text"][:3])
    sheet.save(EXPORT / "ui_kit_contact.png")
    cov = Image.open(OUT / "cover_bg.png")
    cov.resize((cov.width // 2, cov.height // 2), Image.Resampling.NEAREST).save(EXPORT / "cover_bg_preview.png")


def write_manifest() -> int:
    """Merge MANIFEST into assets/ui/manifest.json (never drop another tool's entries).

    Only the keys this script generated are refreshed; everything else (the 14
    icon_elem_* entries written by tools/gen_ui_icons.py) is kept as-is and the
    original key order is preserved (known keys keep their slot, new keys append).
    """
    mp = OUT / "manifest.json"
    existing: dict = {}
    if mp.exists():
        try:
            existing = json.loads(mp.read_text(encoding="utf-8"))
        except (OSError, json.JSONDecodeError) as exc:
            print("warning: assets/ui/manifest.json unreadable (%s) — rewriting from scratch" % exc)
            existing = {}
        if not isinstance(existing, dict):
            print("warning: assets/ui/manifest.json is not an object — rewriting from scratch")
            existing = {}
    merged: dict = dict(existing)                      # 保持顶层键序
    merged["format_version"] = MANIFEST["format_version"]
    merged["style"] = MANIFEST["style"]
    merged["palette"] = MANIFEST["palette"]
    textures: dict = {}
    if isinstance(existing.get("textures"), dict):
        for name, rec in existing["textures"].items():
            textures[name] = MANIFEST["textures"].get(name, rec)
    for name, rec in MANIFEST["textures"].items():
        if name not in textures:
            textures[name] = rec
    merged["textures"] = textures
    mp.write_text(json.dumps(merged, ensure_ascii=False, indent=2), encoding="utf-8")
    return len(textures)


def main() -> None:
    make_panel()
    make_panel_inset()
    for st in ("normal", "hover", "pressed", "disabled"):
        make_button(st)
    make_bar_frame()
    make_bar_fill("crystal", "cyan_dk", "cyan", "ice", 411)
    make_bar_fill("hp", "danger_dk", "danger", "danger_hi", 412)
    make_bar_fill("xp", "gold_dk", "gold", "gold_hi", 413)
    keep_boss = boss_bar_already_recolored()
    make_bar_fill("boss", "violet_dk", "violet", "danger_hi", 414, keep_on_disk=keep_boss)
    make_bar_fill("shield", "cyan_dk", "cyan_hi", "ice_hi", 415)
    make_card_frame()
    make_dialogue()
    make_divider()
    icon_play(); icon_hero(); icon_equip(); icon_tree(); icon_settings(); emblem_crystal()
    make_cover_bg()
    total = write_manifest()
    make_contact()
    print("High-precision pixel UI kit generated: %d textures (+%d preserved) -> manifest %d entries"
          % (len(MANIFEST["textures"]), total - len(MANIFEST["textures"]), total))
    if keep_boss:
        print("bar_fill_boss.png kept on disk (already recolored by tools/recolor_boss_bar.py)")


if __name__ == "__main__":
    main()
