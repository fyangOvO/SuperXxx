#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""bison 四動作候選對比圖（contact / ingame）。

用法：
  python make_bison_compare.py contact attack [hurt dead ...]
  python make_bison_compare.py ingame attack 7102
"""

from __future__ import annotations

import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFont

ROOT = Path("D:/超級混亂")
HERE = ROOT / "design/mobs/modern_forest/bison"
CAND = HERE / "candidates_rdflow"
SPRITES = ROOT / "assets/sprites"
ATLAS = ROOT / "assets/terrain/tileset_atlas.png"

SEEDS = {"walk": [7000, 7001, 7002, 7003],
         "attack": [7100, 7101, 7102, 7103],
         "hurt": [7200, 7201, 7202, 7203],
         "dead": [7300, 7301, 7302, 7303]}
FOLDER = {"walk": "walk_v1", "attack": "attack_v1", "hurt": "hurt_v1", "dead": "dead_v1"}
REF_ACTION = {"walk": "idle", "attack": "attack", "hurt": "hurt", "dead": "death"}
TEXT = {"walk": "walk", "attack": "attack", "hurt": "hurt", "dead": "dead"}

BG = (18, 30, 41)
CHECK_A = (24, 38, 50)
CHECK_B = (30, 46, 59)


def font(size: int) -> ImageFont.FreeTypeFont:
    for p in ["C:/Windows/Fonts/arial.ttf", "C:/Windows/Fonts/msyh.ttc"]:
        if Path(p).exists():
            return ImageFont.truetype(p, size)
    return ImageFont.load_default()


def checker(w: int, h: int, cell: int = 12) -> Image.Image:
    im = Image.new("RGBA", (w, h), BG + (255,))
    d = ImageDraw.Draw(im)
    for y in range(0, h, cell):
        for x in range(0, w, cell):
            if ((x // cell) + (y // cell)) % 2 == 0:
                d.rectangle([x, y, x + cell - 1, y + cell - 1], fill=CHECK_A + (255,))
    return im


def fit_crop(im: Image.Image, box: tuple[int, int]) -> Image.Image:
    """裁到 alpha 外接框，NEAREST 等比縮放至 box 內並置中。"""
    im = im.convert("RGBA")
    a = np.asarray(im)[:, :, 3]
    ys, xs = np.where(a > 0)
    if len(xs) == 0:
        return Image.new("RGBA", box, (0, 0, 0, 0))
    im = im.crop((int(xs.min()), int(ys.min()), int(xs.max()) + 1, int(ys.max()) + 1))
    bw, bh = box
    scale = min(bw / im.width, bh / im.height)
    return im.resize((max(1, round(im.width * scale)), max(1, round(im.height * scale))), Image.NEAREST)


def ref_frame(action: str) -> Image.Image:
    sheet = Image.open(SPRITES / f"bison_{REF_ACTION[action]}.png").convert("RGBA")
    return sheet.crop((0, 0, 768, 768))


def candidate(action: str, seed: int) -> Image.Image:
    folder = CAND / FOLDER[action]
    matches = list(folder.glob(f"*-{seed}-x8.png"))
    if not matches:
        raise FileNotFoundError(f"missing candidate {action} {seed} in {folder}")
    return Image.open(matches[0]).convert("RGBA")


def paste_centered(canvas: Image.Image, im: Image.Image, cx: int, cy: int) -> None:
    canvas.alpha_composite(im, (cx - im.width // 2, cy - im.height // 2))


def make_contact(action: str) -> Path:
    cw, ch, head = 240, 232, 28
    out = Image.new("RGBA", (cw * 5, ch + head), BG + (255,))
    d = ImageDraw.Draw(out)
    f = font(15)
    items = [("existing bison " + REF_ACTION[action] + " F0", ref_frame(action))]
    for s in SEEDS[action]:
        items.append((f"{TEXT[action]} seed {s}", candidate(action, s)))
    for i, (label, im) in enumerate(items):
        x0 = i * cw
        out.paste(checker(cw, ch), (x0, head))
        d.rectangle([x0, head, x0 + cw - 1, head + ch - 1], outline=(48, 70, 86), width=1)
        d.text((x0 + 8, 6), label, fill=(225, 236, 240), font=f)
        fit = fit_crop(im, (cw - 24, ch - 24))
        paste_centered(out, fit, x0 + cw // 2, head + ch // 2)
    dst = CAND / FOLDER[action] / f"contact_{action}_v1_vs_existing.png"
    out.convert("RGB").save(dst)
    print("contact ->", dst, flush=True)
    return dst


def ground_tile(w: int, h: int) -> Image.Image:
    """用 tileset_atlas 菱形等距地磚鋪一塊森林地面。"""
    atlas = Image.open(ATLAS).convert("RGBA")
    tw, th = 440 / 7, 42
    tiles = []
    for r in range(4):
        for c in range(7):
            tile = atlas.crop((round(c * tw), r * th, round((c + 1) * tw), (r + 1) * th))
            tiles.append(tile)
    # 挑石磚與落葉混合的幾塊（行 0 石青、行 2 落葉棕）
    picks = [tiles[0], tiles[2], tiles[4], tiles[14], tiles[16], tiles[18], tiles[20]]
    base = Image.new("RGBA", (w, h), (20, 34, 44, 255))
    dx, dy = 64, 42
    for row in range(-1, h // dy + 3):
        for col in range(-1, w // dx + 3):
            t = picks[(row * 7 + col) % len(picks)]
            base.alpha_composite(t, (col * dx, row * dy))
            base.alpha_composite(picks[(row * 3 + col + 2) % len(picks)], (col * dx + dx // 2, row * dy + dy // 2))
    return base


def make_ingame(action: str, seed: int) -> Path:
    """與現役同 200px 實機尺度對照 + 2× 細節放大。"""
    pad, head = 12, 26
    pw, ph = 360, 360
    w, h = pw * 2 + pad * 3, (ph + head) * 2 + pad * 3
    out = Image.new("RGBA", (w, h), BG + (255,))
    d = ImageDraw.Draw(out)
    f = font(15)
    bg = checker(w, h)

    # 現役 768² 關鍵幀 vs 候選關鍵幀：同裁 alpha bbox、同 200px 高、同基線
    ref = ref_frame(action)
    cand = candidate(action, seed)
    for col, (label, im) in enumerate([(f"existing bison {REF_ACTION[action]} F0", ref),
                                       (f"RD {TEXT[action]} {seed}", cand)]):
        x0 = pad + col * (pw + pad)
        y0 = pad + head
        y1 = pad + (ph + head + pad) + head
        d.text((x0 + 4, y0 - 21), label, fill=(225, 236, 240), font=f)
        d.text((x0 + 4, y1 - 21), "2x detail zoom (same scale)", fill=(225, 236, 240), font=f)

        cell = bg.crop((x0, y0, x0 + pw, y0 + ph))
        fit = fit_crop(im, (pw - 20, ph - 40))
        scale = min(1.0, 200 / fit.height)
        fit = fit.resize((max(1, round(fit.width * scale)), max(1, round(fit.height * scale))), Image.NEAREST)
        paste_centered(cell, fit, pw // 2, ph // 2)
        out.paste(cell, (x0, y0))

        # 2× 細節放大：取精靈外框中心 180×180 再放大至格大小
        cx, cy = pw // 2, ph // 2
        bx0 = max(0, min(pw - 180, cx - 90))
        by0 = max(0, min(ph - 180, cy - 90))
        zoom = cell.crop((bx0, by0, bx0 + 180, by0 + 180)).resize((pw, ph), Image.NEAREST)
        out.paste(zoom, (x0, y1))

    for r in range(2):
        for c in range(2):
            x0 = pad + c * (pw + pad)
            y0 = pad + r * (ph + head + pad) + head
            d.rectangle([x0, y0, x0 + pw - 1, y0 + ph - 1], outline=(48, 70, 86), width=1)
    dst = CAND / FOLDER[action] / f"bison_{action}_ingame_{seed}.png"
    out.convert("RGB").save(dst)
    print("ingame ->", dst, flush=True)
    return dst


PICKS = {"walk": 7000, "attack": 7101, "hurt": 7200, "dead": 7300}


def make_picks() -> Path:
    cw, ch, head = 250, 250, 30
    out = Image.new("RGBA", (cw * 4, ch + head), BG + (255,))
    d = ImageDraw.Draw(out)
    f = font(16)
    for i, (action, seed) in enumerate(PICKS.items()):
        x0 = i * cw
        out.paste(checker(cw, ch), (x0, head))
        d.rectangle([x0, head, x0 + cw - 1, head + ch - 1], outline=(48, 70, 86), width=1)
        d.text((x0 + 10, 6), f"{TEXT[action]}  seed {seed}", fill=(225, 236, 240), font=f)
        fit = fit_crop(candidate(action, seed), (cw - 20, ch - 20))
        paste_centered(out, fit, x0 + cw // 2, head + ch // 2)
    dst = CAND / "bison_v1_four_actions_picks.png"
    out.convert("RGB").save(dst)
    print("picks ->", dst, flush=True)
    return dst


def main() -> None:
    mode = sys.argv[1]
    if mode == "contact":
        for action in sys.argv[2:]:
            make_contact(action)
    elif mode == "ingame":
        make_ingame(sys.argv[2], int(sys.argv[3]))
    elif mode == "picks":
        make_picks()
    else:
        raise SystemExit("usage: make_bison_compare.py contact <actions...> | ingame <action> <seed> | picks")


if __name__ == "__main__":
    main()
