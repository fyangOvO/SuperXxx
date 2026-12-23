"""High-detail deterministic pixel art for the modern forest battlefield.

All art is original and drawn procedurally in the project palette / style:
high-detail pixel, isometric 2.5D, cold key light from the upper-left, deep
blue-grey + moss green + cold teal with sparse old gold, hard alpha, ordered
dithering and nearest-neighbour display.

Outputs (same canvas sizes & anchors as the first pass, so data files, anchors,
collision and navigation need no edits - overwrite PNGs only):
  assets/forest/forest_extra.png                 64x32 extra tileset (6x2, 8 px gutter)
  assets/forest/cliff_{left,right}_{10,20}.png   cliff faces (32 px wide)
  assets/forest/props/tree_{a,b,c}.png     broadleaf / tall broadleaf / conifer
  assets/forest/props/ruin_arch.png        192x184 (anchor 96,170)
  assets/forest/props/rock_wall.png        176x128 (anchor 88,112)
  assets/forest/props/wood_shed_{base,damaged,rubble}.png  160x176 (anchor 80,162)
  assets/forest/props/fence_{base,damaged,rubble}.png      208x112 (anchor 104,98)
  assets/forest/ramps/<ramp id>.png + ramps.json           per-ramp stair strips whose
      treads are analytically perpendicular to each configured ramp axis
      (see tools/forest_ramp_kit.py; re-run whenever data/forest/forest_map.json
      "ramps" / "elevation_px" change - the battlefield validates the stored
      geometry signature and falls back to legacy tiles on mismatch)

Run: python tools/gen_forest_assets.py
"""
from __future__ import annotations

import math
import random
import sys
from pathlib import Path

import numpy as np
from PIL import Image

sys.path.insert(0, str(Path(__file__).resolve().parent))

from forest_ramp_kit import make_ramps  # noqa: E402
from forest_art_kit import (  # noqa: E402
    Art, R, rgb, hnoise, bayer, _BAYER4 as BAYER, shift, poly_mask, organic_blob,
    depth_field, dome_shade, linear_level, bevel, brickwork, foliage_mass,
    moss_patch, vine, grass_tuft, ground_shadow, finalize, add_outline, clamp_idx,
)

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "assets" / "forest"
PH = OUT / "props"
OUT.mkdir(parents=True, exist_ok=True)
PH.mkdir(parents=True, exist_ok=True)

NIGHT, SLATE, MOSS, TEAL, GOLD, DIRT, ICE = (R["night"], R["slate"], R["moss"], R["teal"],
                                             R["gold"], R["dirt"], R["ice"])
LEAF, BARK, WOOD, ROOF, STONE = R["leaf"], R["bark"], R["wood"], R["roof"], R["stone"]
WATER, HEMP, STONE_WARM = R["water"], R["hemp"], R["stone_warm"]

OUTLINE_COL = rgb("#0B1219")


# =============================================================== extra tiles ==
TILE_W, TILE_H = 64, 32
_TY, _TX = np.mgrid[0:TILE_H, 0:TILE_W]
_TU = (_TX + 0.5 - 32.0) / 32.0
_TV = (_TY + 0.5 - 16.0) / 16.0
_TIN = (np.abs(_TU) + np.abs(_TV)) <= 1.0


def make_tile(fn) -> Image.Image:
    out = np.zeros((TILE_H, TILE_W, 4), np.uint8)
    for ty in range(TILE_H):
        for tx in range(TILE_W):
            if not _TIN[ty, tx]:
                continue
            c = fn(tx, ty, float(_TU[ty, tx]), float(_TV[ty, tx]))
            if c is not None:
                out[ty, tx, :3] = c
                out[ty, tx, 3] = 255
    return Image.fromarray(out, "RGBA")


def tile_water(seed: int):
    def f(tx, ty, u, v):
        d = 0.50 + 0.36 * u + 0.30 * v
        dn = (hnoise(tx // 4, ty // 3, seed) - 0.5) * 0.13
        idx = max(0.0, min(len(WATER) - 1.05, (d + dn) * (len(WATER) - 1)))
        b = (BAYER[ty % 4, tx % 4] - 0.5) * 0.9
        base_i = max(0, min(len(WATER) - 1, int(round(idx + b))))
        w1 = (math.sin(u * 5.0 + v * 2.6 + seed * 1.7)
              + math.sin(v * 5.8 - u * 1.6 + seed * 2.9)
              + 0.65 * math.sin(u * 9.2 + v * 5.4 + seed * 0.7))
        if w1 > 1.98 and hnoise(tx // 2, ty, seed + 5) > 0.52:
            return ICE[1]                                  # isolated glint
        if 1.44 < w1 <= 1.64 and hnoise(tx // 3, ty // 2, seed + 1) > 0.34:
            return TEAL[10]                                # thin ripple crest (dashed)
        if 1.10 < w1 <= 1.22 and hnoise(tx // 4, ty // 2, seed + 2) > 0.50:
            return TEAL[7]                                 # soft secondary ripple
        if w1 < -1.42:
            return WATER[max(0, int(idx) - 1)]
        return WATER[base_i]
    return f


def tile_shore(seed: int):
    rng = random.Random(seed * 101 + 7)
    pebbles = []
    for gy in range(-2, 11):
        for gx in range(-2, 14):
            px = gx * 6.0 + (gy % 2) * 3.0 + rng.uniform(-1.5, 1.5)
            py = gy * 3.9 + rng.uniform(-1.0, 1.0)
            pebbles.append((px, py, rng.uniform(2.2, 4.2), rng.uniform(1.3, 2.2),
                            rng.uniform(-0.25, 0.25)))

    def f(tx, ty, u, v):
        m = 0.64 * u + 0.36 * v
        wob = 0.052 * math.sin(v * 6.5 + seed * 2.1) + 0.042 * math.sin(u * 8.5 + seed * 1.3)
        edge = 0.24 + wob
        if m > edge:
            dd = m - edge
            wave = math.sin(u * 5.4 + v * 2.8 + seed * 1.9) + math.sin(v * 6.0 - u * 1.5 + seed * 2.3)
            if dd < 0.032:
                return ICE[1] if hnoise(tx // 2, ty, seed + 3) > 0.45 else TEAL[10]
            if dd < 0.08:
                return TEAL[7] if hnoise(tx // 2, ty // 2, seed + 4) > 0.4 else TEAL[8]
            idx = max(0.0, min(len(WATER) - 1.05,
                               (0.42 + dd * 1.5) * (len(WATER) - 1)
                               + (hnoise(tx // 3, ty // 2, seed) - 0.5) * 1.4))
            if wave > 1.62 and hnoise(tx // 2, ty, seed + 8) > 0.45:
                return TEAL[10]
            if 1.24 < wave <= 1.42 and hnoise(tx // 3, ty // 2, seed + 2) > 0.45:
                return TEAL[7]
            return WATER[int(round(idx))]
        wet = max(0.0, 1.0 - (edge - m) / 0.12)
        for (px, py, prx, pry, tone) in pebbles:
            if px + prx < tx - 0.5 or px - prx > tx + 1.5 or py + pry < ty - 0.5 or py - pry > ty + 1.5:
                continue
            dx = (tx - px) / prx
            dy = (ty - py) / pry
            if dx * dx + dy * dy <= 1.0:
                lam = -(dx * 0.58 + dy * 0.80)
                if dx * dx + dy * dy > 0.74:
                    # rim: lit upper-left, dark lower-right
                    if lam > 0.25:
                        return STONE[7 if wet < 0.5 else 5]
                    if lam < -0.35:
                        return STONE[1] if wet < 0.5 else TEAL[1]
                lvl = 4.9 + lam * 2.1 + tone * 3.2 - wet * 2.0 + (hnoise(tx, ty, seed + 6) - 0.5) * 0.8
                return clamp_idx(STONE, lvl)
        n = hnoise(tx, ty, seed + 12)
        if wet > 0.56:
            return TEAL[1] if n > 0.5 else TEAL[2]
        if n > 0.82:
            return LEAF[4]
        if n > 0.70:
            return STONE[2]
        if n > 0.46:
            return STONE[1]
        return LEAF[2] if n > 0.22 else STONE[3]
    return f


def tile_bridge(vertical: bool):
    def f(tx, ty, u, v):
        a, c = (v, u) if vertical else (u, v)
        c_lim = 1.0 - abs(a)
        if c_lim <= 0.02:
            return None
        cb = c / c_lim
        L = abs(cb)
        if L > 0.88:
            return NIGHT[0]
        if L > 0.70:
            post = min(abs(a - 0.56), abs(a + 0.56), abs(a)) < 0.075
            if post:
                return WOOD[2] if cb > 0 else WOOD[3]
            if L < 0.755:
                return ROOF[9] if cb < 0 else WOOD[7]
            return WOOD[4] if cb > 0 else WOOD[6]
        pos = (a + 1.0) * 0.5 * 7.0
        pi = int(pos)
        fr = pos - pi
        if fr < 0.12:
            return WOOD[1]
        lvl = 5.6 - cb * 0.55 + (hnoise(pi, 7, 3) - 0.5) * 1.8 + (hnoise(int(c * 9.0), pi, 5) - 0.5) * 0.8
        if fr < 0.25:
            lvl += 1.0
        if abs(cb) > 0.52 and 0.32 < fr < 0.52:
            return GOLD[7]
        if abs(cb) > 0.58 and hnoise(tx // 2, ty // 2, 9) > 0.70:
            return LEAF[4]
        return clamp_idx(WOOD, lvl)
    return f


def tile_ramp(seed: int):
    def f(tx, ty, u, v):
        edge = 1.0 - (abs(u) + abs(v))
        n = hnoise(tx // 3, ty, seed + 3)
        n2 = hnoise(tx // 2, ty // 2, seed + 17)
        if edge < 0.05:
            return STONE[2] if n > 0.40 else STONE[1]
        s = (tx - ty) / 10.5 + seed * 0.37
        step = math.floor(s)
        band = s - step
        # each tread is cut into slabs: joints alternate per step, broken at random
        joint = (tx + ty + step * 5) % 15
        if band < 0.10:
            lvl = 8.4 if n2 > 0.35 else 7.5          # lit nosing
        elif band < 0.70:
            lvl = 5.7 + (n - 0.5) * 1.6 + (0.9 if n2 > 0.56 else -0.4)
        elif band < 0.85:
            lvl = 3.7 + (n - 0.5) * 1.5              # step-front drop
        else:
            lvl = 1.6 + (n - 0.5) * 1.0              # riser shadow
        if joint == 0 and band >= 0.10:
            lvl -= 1.7
        elif joint == 1 and band >= 0.10 and band < 0.70:
            lvl += 0.8
        if band >= 0.10 and hnoise(tx // 3, ty // 3, seed + 29) > 0.91:
            lvl -= 1.3                                # hairline crack
        # worn centre a touch lighter
        wear = 1.0 - min(1.0, (abs(u) * abs(v)) * 2.6)
        lvl += wear * 0.7
        return clamp_idx(STONE, lvl)
    return f


def tile_terrace(seed: int):
    rng = random.Random(seed * 13 + 3)
    # well-spread flagstone seeds (|u| + |v| keeps them inside the diamond) with jitter
    bases = [(-0.46, -0.16), (-0.06, -0.40), (0.40, -0.22),
             (-0.30, 0.26), (0.14, 0.10), (0.46, 0.28)]
    pts = [(bu + rng.uniform(-0.09, 0.09), bv + rng.uniform(-0.07, 0.07), rng.uniform(0.0, 1.0))
           for bu, bv in bases]

    def f(tx, ty, u, v):
        best = None
        second = None
        for i, (pu, pv, tone) in enumerate(pts):
            d = (u - pu) ** 2 + (v - pv) ** 2
            if best is None or d < best[0]:
                second = best
                best = (d, i, pu, pv, tone)
            elif second is None or d < second[0]:
                second = (d, i, pu, pv, tone)
        gap = math.sqrt(second[0]) - math.sqrt(best[0])
        d1, i, pu, pv, tone = best
        dx, dy = u - pu, v - pv
        lam = -(dx * 0.60 + dy * 0.80) / (math.sqrt(d1) + 1e-3)
        # shaded joint between slabs
        if gap < 0.085:
            n = hnoise(tx // 2, ty, seed + 5)
            if n > 0.70 and dy < 0.05:
                return LEAF[4] if n > 0.86 else LEAF[3]
            return STONE[1] if n > 0.35 else NIGHT[3]
        # bevelled slab edge: lit on the side facing the key light, shadow opposite
        if gap < 0.15:
            if lam > 0.18:
                return STONE[8]
            if lam < -0.18:
                return STONE[2]
        b = BAYER[ty % 4, tx % 4] - 0.5
        n = hnoise(tx // 3, ty // 2, seed + 9 + i)
        idx = 5.0 + lam * 1.7 + (tone - 0.5) * 1.5 + (n - 0.5) * 1.2 + b * 0.65
        # small cracks across a couple of slabs
        if hnoise(tx // 4, ty // 3, seed + 31 + i) > 0.93 and gap > 0.2:
            idx -= 2.2
        # moss creeping in from joints at the shaded lower corners only
        if gap < 0.22 and dy > 0.08 and hnoise(tx, ty, seed + 21) > 0.76:
            return LEAF[4] if hnoise(tx, ty, seed + 22) > 0.4 else LEAF[3]
        if idx < 1.8:
            return STONE[2] if n > 0.5 else STONE[1]
        return clamp_idx(STONE, idx)
    return f


def make_extra_atlas() -> None:
    tiles = [
        make_tile(tile_water(1)), make_tile(tile_water(2)), make_tile(tile_water(3)),
        make_tile(tile_shore(1)), make_tile(tile_shore(2)), make_tile(tile_shore(3)),
        make_tile(tile_bridge(False)), make_tile(tile_bridge(True)),
        make_tile(tile_ramp(0)), make_tile(tile_ramp(1)), make_tile(tile_ramp(2)),
        make_tile(tile_terrace(1)),
    ]
    atlas = Image.new("RGBA", (440, 168), (0, 0, 0, 0))
    for i, tile in enumerate(tiles):
        r, c = divmod(i, 6)
        atlas.alpha_composite(tile, (8 + c * 72, 8 + r * 40))
    atlas.save(OUT / "forest_extra.png")


# ====================================================================== cliffs ==
def make_cliff(side: str, drop: int) -> None:
    h = 16 + drop
    w = 32
    img = np.zeros((h, w, 4), np.uint8)
    rng = random.Random(100 + drop + (7 if side == "left" else 19))
    lit = 0.25 if side == "left" else 0.0
    hangs = [(rng.randint(3, 29), rng.randint(3, 8)) for _ in range(3)]
    for x in range(w):
        slope = x * 16.0 / w
        top = slope if side == "left" else 16.0 - slope
        yt = int(math.floor(top))
        col_seed = 31 + x * 7
        for py in range(yt, yt + drop + 1):
            if not (0 <= py < h):
                continue
            q = (py - top) / float(drop)
            n = hnoise(x // 2, py, col_seed)
            n2 = hnoise(x, py // 2, 101 + drop)
            if q < -0.02:
                continue
            if q < 0.15:
                # mossy overhang lip
                lvl = 4.4 + (0.9 if x < 14 else 0.0) + (n - 0.5) * 2.2 + lit * 2.0
                c = clamp_idx(LEAF, lvl)
                if q < 0.05 and n > 0.35:
                    c = LEAF[8] if lit > 0.1 else LEAF[7]
                if n2 > 0.80:
                    c = LEAF[3]
            else:
                # strata: wavy courses; every course alternates lit face / shadow seam
                course = int((py - top) + 1.8 * math.sin(x * 0.34 + drop * 0.7) + 0.9 * math.sin(x * 0.9 + 2.0))
                cid = int(course // 4)
                in_course = (course % 4) / 4.0
                base = 3.4 + lit * 3.2 - q * 1.7 + (1.4 if cid % 2 == 0 else 0.0)
                lvl = base + (n - 0.5) * 1.3
                if in_course < 0.22:
                    lvl -= 2.0   # seam shadow under each ledge
                elif in_course > 0.80 and cid % 2 == 0:
                    lvl += 1.5   # lit ledge top
                if q > 0.80:
                    lvl -= 1.0
                c = clamp_idx(STONE, lvl)
                # cracks
                if hnoise(x, py // 3, col_seed + 5) > 0.93 and 0.25 < q < 0.85:
                    c = STONE[1]
                # embedded pebbles / moss specks
                if n2 > 0.93 and 0.2 < q < 0.7:
                    c = STONE[8] if lit > 0.1 else STONE[6]
                if q > 0.90 and n > 0.62:
                    c = STONE[1] if n > 0.8 else STONE[2]
            img[py, x] = (*c, 255)
    # hanging root tendrils from the lip
    for (hx, hlen) in hangs:
        slope = hx * 16.0 / w
        top = slope if side == "left" else 16.0 - slope
        y0 = int(math.floor(top)) + 2
        for i in range(hlen):
            yy = y0 + i
            xx = hx + (1 if (i // 2) % 2 else 0) - (1 if i > hlen - 3 else 0)
            if 0 <= yy < h and 0 <= xx < w and img[yy, xx, 3] > 0:
                c = LEAF[5] if i < hlen - 1 else LEAF[8]
                if hnoise(xx, yy, 77) > 0.72:
                    c = LEAF[3]
                img[yy, xx] = (*c, 255)
    Image.fromarray(img, "RGBA").save(OUT / f"cliff_{side}_{drop}.png")


# ======================================================================= trees ==
def draw_trunk(art: Art, bx: int, base_y: int, top_y: int, w_base: float, w_top: float,
               lean: float, seed: int, ramp=None, moss: bool = True) -> None:
    ramp = ramp or BARK
    top = len(ramp) - 1
    span = float(max(1, base_y - top_y))
    for y in range(top_y, base_y + 1):
        t = (y - top_y) / span
        cx = bx + lean * (1.0 - t)
        w = w_top + (w_base - w_top) * (t ** 1.55)
        if t > 0.84:
            w += (t - 0.84) / 0.16 * 3.2
        x0, x1 = int(round(cx - w)), int(round(cx + w))
        for x in range(x0, x1 + 1):
            r = (x - cx) / max(w, 0.5)
            shade = 0.60 - 0.36 * r - 0.10 * (1.0 - t)
            shade += (hnoise(x // 2, y // 3, seed) - 0.5) * 0.16
            if hnoise(x, y // 4, seed + 5) > 0.84 and r > -0.75:
                shade -= 0.18
            c = clamp_idx(ramp, shade * top + (BAYER[y % 4, x % 4] - 0.5) * 1.4)
            art.put(x, y, c)
        # lit left edge highlight
        if (y + seed) % 3 == 0 and t > 0.1:
            art.put(x0, y, ramp[min(top, int(0.74 * top))])
    # root flares
    for side in (-1, 1):
        for i in range(9):
            x = bx + side * int(round(w_base - 2 + i))
            yy = base_y - max(0, 3 - i // 2)
            for y in range(yy - max(0, 2 - i // 4), base_y + 1):
                shade = 0.46 if side < 0 else 0.30
                art.put(x, y, clamp_idx(ramp, shade * top + (BAYER[y % 4, abs(x) % 4] - 0.5) * 1.2))
    if moss:
        moss_patch(art, bx + 3, base_y, w_base + 4, 3.5, seed + 3, brightness=-0.12, leaves=8)


def make_tree(kind: str) -> None:
    if kind == "a":
        W, H, bx, by = 128, 160, 64, 152
        art = Art(W, H)
        draw_trunk(art, bx, by, 78, 11.5, 6.0, -2.0, 11)
        masses = [
            (40, 88, 25, 16, -0.10, 70, 0),
            (88, 86, 24, 16, -0.12, 70, 0),
            (64, 38, 25, 21, 0.05, 100, 0),
            (85, 60, 25, 21, -0.01, 110, 2),
            (44, 61, 24, 21, 0.04, 110, 0),
            (63, 63, 35, 27, 0.04, 180, 4),
        ]
        shadow = ground_shadow(W, H, bx, by - 2, 36, 9)
        for i, (cx, cy, rx, ry, b, leaves, berries) in enumerate(masses):
            foliage_mass(art, cx, cy, rx, ry, 100 + i * 17, brightness=b - 0.03, contrast=1.18,
                         leaves=leaves, berries=berries, cast=(4, 4), cast_factor=0.60)
    elif kind == "b":
        W, H, bx, by = 112, 176, 56, 168
        art = Art(W, H)
        draw_trunk(art, bx, by, 92, 8.0, 4.0, 1.0, 29)
        masses = [
            (56, 88, 21, 13, -0.10, 60, 0),
            (40, 70, 19, 17, -0.06, 80, 0),
            (72, 70, 19, 17, -0.08, 80, 0),
            (56, 25, 19, 17, 0.05, 90, 0),
            (56, 48, 27, 24, 0.03, 160, 3),
        ]
        shadow = ground_shadow(W, H, bx, by - 2, 27, 8)
        for i, (cx, cy, rx, ry, b, leaves, berries) in enumerate(masses):
            foliage_mass(art, cx, cy, rx, ry, 300 + i * 19, brightness=b - 0.03, contrast=1.18,
                         leaves=leaves, berries=berries, cast=(3, 4), cast_factor=0.60)
    else:
        W, H, bx, by = 112, 176, 56, 168
        art = Art(W, H)
        draw_trunk(art, bx, by, 34, 6.0, 3.0, 0.0, 47)
        tiers = [(110, 158, 44), (86, 132, 36), (64, 108, 28), (44, 84, 21), (24, 62, 14)]
        for i, (ytop, ybot, half) in enumerate(tiers):
            conifer_tier(art, bx, ytop, ybot, half, seed=47 + i * 13, brightness=-0.10 + i * 0.035)
        # slim leader tip
        for k in range(14):
            yy = 10 + k
            art.put(bx, yy, LEAF[8 - k // 5])
            if k > 4:
                art.put(bx - 1, yy, LEAF[6])
                art.put(bx + 1, yy, LEAF[4])
            if k > 8:
                art.put(bx - 2, yy, LEAF[5])
                art.put(bx + 2, yy, LEAF[3])
        shadow = ground_shadow(W, H, bx, by - 3, 31, 8)
    img = finalize(art, shadow=shadow, outline=OUTLINE_COL, radius=1)
    img.save(PH / f"tree_{kind}.png")


def conifer_tier(art: Art, cx: int, y_top: int, y_bot: int, half: int, seed: int,
                 brightness: float = 0.0, ramp=None) -> None:
    ramp = ramp or LEAF
    w, h = art.w, art.h
    mask = poly_mask(w, h, [(cx, y_top), (cx - half, y_bot - 3), (cx + half, y_bot - 3)])
    rng = random.Random(seed)
    n_bough = max(3, half // 8)
    for k in range(n_bough):
        bx2 = cx - half + (k + 0.5) * (2.0 * half / n_bough)
        drop = rng.randint(4, 8) - int(abs(bx2 - cx) / max(half, 1) * 2)
        bw = rng.uniform(4.0, 6.5)
        mask |= poly_mask(w, h, [(bx2 - bw, y_bot - 7), (bx2 + bw, y_bot - 7),
                                 (bx2 + rng.uniform(-1.0, 1.0), y_bot - 3 + drop)])
    art.darken(shift(mask, 3, 4) & ~mask, 0.60)
    depth, k = depth_field(mask)
    shade = dome_shade(depth, k, curv=1.35, base=0.44, amp=0.52, ao=0.50, ao_gain=3.4)
    shade = np.clip(shade + brightness, 0.0, 1.0)
    art.paint(mask, ramp, shade=shade, dither=0.55)
    top = len(ramp) - 1
    ys, xs = np.nonzero(mask)
    if len(ys) == 0:
        return
    # drooping bough strokes: run outward & down, lit on the upper side, shaded beneath
    for _ in range(max(14, half * 2)):
        t = rng.uniform(0.15, 1.0)
        side = rng.choice([-1, 1])
        x = cx + side * t * half
        ytop_line = y_top + (y_bot - y_top) * (1.0 - t) * 0.90
        y = rng.uniform(ytop_line + 2.0, y_bot - 2.0)
        xi, yi = int(round(x)), int(round(y))
        if not (0 <= yi < h and 0 <= xi < w and mask[yi, xi]):
            continue
        lvl = shade[yi, xi] * top + brightness * top
        ln = rng.randint(3, 6)
        for j in range(ln):
            px = int(round(x + side * j))
            py = int(round(y + j * 0.5))
            c = ramp[min(top, int(round(lvl)) + (2 if j < 2 else 1))]
            art.put(px, py, c, clip=mask)
            if j < ln - 1 and rng.random() < 0.7:
                art.put(px, py + 1, ramp[max(0, int(round(lvl)) - 2)], clip=mask)


# ================================================================== ruin arch ==
def small_stone(art: Art, cx: float, cy: float, rx: float, ry: float, seed: int,
                ramp=None, clip=None, base: float = 0.46, amp: float = 0.58) -> np.ndarray:
    ramp = ramp or STONE
    m = organic_blob(art.w, art.h, cx, cy, rx, ry, seed, wobble=0.12, lobes=(3, 4))
    if clip is not None:
        m &= clip
    if not m.any():
        return m
    d, k = depth_field(m)
    sh = dome_shade(d, k, curv=1.1, base=base, amp=amp, ao=0.46, ao_gain=3.2)
    art.paint(m, ramp, shade=sh, dither=0.65)
    return m


def make_ruin_arch() -> None:
    W, H = 192, 184
    art = Art(W, H)
    cx = 96.0
    cy = 96.0
    yy, xx = np.mgrid[0:H, 0:W]
    dx = xx + 0.5 - cx
    dy = yy + 0.5 - cy
    rr = np.sqrt(dx * dx + dy * dy)
    ang = np.degrees(np.arctan2(dy, dx)) % 360.0

    # ---- arch ring, broken on the right ----
    break_a = 316.0 + 9.0 * np.sin((rr - 31.0) * 0.85 + 1.2)
    ring = (rr >= 31.5) & (rr <= 49.5) & (ang >= 196.0) & (ang <= 341.0)
    ring &= ang < break_a
    field = np.full((H, W), 4.6, np.float32)
    # concentric lighting: outer rim lit cold, inner soffit dark
    field += np.clip((rr - 44.0) / 5.5, 0.0, 1.0) * 2.6
    field += np.clip((38.0 - rr) / 6.5, 0.0, 1.0) * 1.2
    field -= np.clip((rr - 35.0) / 14.5, 0.0, 1.0) * 1.1
    # voussoir joints every ~13.5 deg
    joint = ((ang - 196.0) % 13.5)
    field = np.where(joint < 1.8, 0.7, field)
    field = np.where((joint >= 1.8) & (joint < 3.4), field + 1.5, field)
    # masonry tone per voussoir unit
    unit = np.floor((ang - 196.0) / 13.5)
    field += (np.vectorize(lambda v: hnoise(int(v), 5, 61))(unit) - 0.5) * 1.5
    field += (np.vectorize(lambda a, b: hnoise(int(a), int(b // 2), 62))(xx // 3, yy) - 0.5) * 0.9
    art.paint_ramp_field(ring, STONE, field, dither=0.8)
    # broken edge: bright fresh chips on the ragged right end
    edge_break = ring & (ang >= break_a - 2.2)
    art.paint(edge_break, STONE, level=7.6, dither=0.35)

    # ---- keystone with old-gold rune & cold glint ----
    ks_pts = [(86, 42), (106, 42), (111, 65), (81, 65)]
    ks = poly_mask(W, H, ks_pts)
    kfield = linear_level(ks, 6.6, 3.9, "y", noise=0.8, seed=71, w=W, h=H)
    art.paint_ramp_field(ks, STONE, kfield, dither=0.8)
    bevel(art, ks, STONE, high=9.0, low=1.0)
    art.paint(ks & ~shift(ks, 0, 1), STONE, level=6.0, dither=0.0)
    # recessed rune panel
    panel = poly_mask(W, H, [(88, 46), (104, 46), (106, 61), (86, 61)])
    art.paint(panel, STONE, level=2.0, dither=0.4)
    art.paint(panel & ~shift(panel, 1, 0), STONE, level=0.8, dither=0.0)
    art.paint(panel & ~shift(panel, -1, 0), STONE, level=5.0, dither=0.0)
    rune = [
        (96, 48), (94, 50), (98, 50), (92, 52), (100, 52), (91, 54), (101, 54),
        (91, 56), (101, 56), (92, 58), (100, 58), (94, 60), (98, 60), (96, 62),
        (96, 51), (96, 53), (96, 55), (96, 57), (96, 59),
    ]
    for i, (rx, ry) in enumerate(rune):
        c = GOLD[10] if i % 3 == 0 else (GOLD[8] if i % 3 == 1 else GOLD[6])
        art.put(rx - 1, ry + 1, GOLD[3])
        art.put(rx, ry, c)
    art.put(96, 48, GOLD[11])
    art.put(95, 47, ICE[1])

    # ---- pillars ----
    # right pillar (further back / broken top)
    jag = np.abs(np.sin((xx - 120) * 0.42 + 0.6)) * 7.0 + np.sin((xx - 120) * 0.95) * 2.0
    right_mask = ((xx >= 120) & (xx <= 146) & (yy >= 98 + jag) & (yy <= 162)).astype(bool)
    # capital remnant, right corner broken off
    cap_r = poly_mask(W, H, [(114, 96), (142, 91), (147, 98), (149, 104), (114, 106)])
    right_mask |= cap_r
    # missing chunk at the very top right
    right_mask &= ~poly_mask(W, H, [(138, 86), (152, 86), (152, 95), (143, 96)])
    brickwork(art, right_mask, STONE, course_h=9, brick_w=13, seed=7, base_lo=2.6, base_hi=4.6,
              dither=0.95, bevel_top=7.0, bevel_low=1.0)
    # cooler shadow side of right pillar
    art.tint(right_mask & (xx > 134), STONE[1], 0.28)
    art.darken(shift(right_mask, 0, -1) & ~right_mask & (art.a > 0), 0.72)
    # right plinth
    plinth_r = poly_mask(W, H, [(112, 158), (154, 158), (156, 170), (110, 170)])
    brickwork(art, plinth_r, STONE, course_h=6, brick_w=20, seed=13, base_lo=3.2, base_hi=5.2,
              dither=0.9, bevel_top=8.4, bevel_low=1.0)
    bevel(art, plinth_r, STONE, high=8.8, low=1.0)

    # left pillar (nearer, intact)
    shaft_l = poly_mask(W, H, [(46, 63), (72, 63), (72, 162), (46, 162)])
    cap_l = poly_mask(W, H, [(40, 53), (78, 53), (80, 66), (38, 66)])
    left_shaft = shaft_l | cap_l
    brickwork(art, left_shaft, STONE, course_h=10, brick_w=15, seed=3, base_lo=3.8, base_hi=5.8,
              dither=0.95, bevel_top=9.2, bevel_low=1.0)
    # capital overhang: darker underside + lit top
    under_cap = poly_mask(W, H, [(38, 66), (80, 66), (80, 71), (38, 71)]) & ~cap_l
    art.paint(under_cap & (xx >= 46) & (xx <= 72), STONE, level=1.3, dither=0.3)
    art.paint(cap_l & ~shift(cap_l, 1, 0), STONE, level=10.0, dither=0.0)
    # inner face (toward arch) darker for volume
    art.tint(left_shaft & (xx > 66), STONE[1], 0.24)
    art.paint(left_shaft & ~shift(left_shaft, 0, 1) & (xx < 50), STONE, level=8.6, dither=0.2)
    # chips & cracks on shaft
    for (sx, sy, sl) in [(52, 84, 9), (62, 110, 12), (49, 128, 8), (66, 140, 10)]:
        for i in range(sl):
            art.put(sx + (i // 3) * (1 if sx % 2 else -1), sy + i, STONE[1], clip=left_shaft)
    # left plinth
    plinth_l = poly_mask(W, H, [(40, 158), (79, 158), (81, 172), (38, 172)])
    brickwork(art, plinth_l, STONE, course_h=7, brick_w=19, seed=21, base_lo=3.6, base_hi=5.8,
              dither=0.9, bevel_top=9.0, bevel_low=1.0)
    bevel(art, plinth_l, STONE, high=9.2, low=1.0)

    # ---- moss, vines, rubble, grass ----
    moss_patch(art, 54, 53, 15, 4.2, 5, brightness=0.02, leaves=18)
    moss_patch(art, 70, 64, 7, 3.0, 8, brightness=-0.04, leaves=8)
    moss_patch(art, 48, 162, 9, 3.5, 9, brightness=-0.02, leaves=8)
    moss_patch(art, 126, 92, 9, 3.2, 12, brightness=-0.06, leaves=8)
    moss_patch(art, 143, 160, 8, 3.2, 14, brightness=-0.05, leaves=7)
    # moss on the arch crown (clipped to ring so it hugs the stone)
    moss_mask = organic_blob(W, H, 74, 41, 14, 5, 31, wobble=0.2, lobes=(4, 6)) & ring
    if moss_mask.any():
        d, k = depth_field(moss_mask)
        sh = dome_shade(d, k, curv=1.0, base=0.44, amp=0.5, ao=0.5, ao_gain=3.0)
        art.paint(moss_mask, LEAF, shade=sh, dither=0.55)
    for (vx, vy, vl, sd) in [(58, 60, 22, 1), (66, 56, 12, 2), (75, 48, 16, 3), (108, 48, 13, 4),
                             (116, 54, 20, 5), (128, 68, 11, 6), (48, 72, 9, 7), (141, 128, 8, 8)]:
        vine(art, vx, vy, vl, sd)
    # fallen blocks & stones at the feet
    small_stone(art, 22, 168, 8, 4.5, 41)
    small_stone(art, 30, 164, 5, 3.5, 42)
    small_stone(art, 166, 166, 9, 5, 43)
    small_stone(art, 158, 170, 5, 3.2, 44)
    small_stone(art, 90, 166, 6, 3.5, 45)
    small_stone(art, 100, 170, 4, 2.6, 46)
    for gx, gh, gs in [(20, 8, 1), (34, 6, 2), (162, 7, 3), (172, 9, 4), (86, 5, 5), (106, 6, 6)]:
        grass_tuft(art, gx, 172, gh, gs)
    for fx, fy in [(26, 163), (168, 161), (94, 164)]:
        art.put(fx, fy, R["flower"][2])
        art.put(fx + 1, fy - 1, R["flower"][4])
        art.put(fx, fy + 1, LEAF[4])

    shadow = ground_shadow(W, H, 96, 170, 62, 10)
    finalize(art, shadow=shadow, outline=OUTLINE_COL, radius=1).save(PH / "ruin_arch.png")


# =================================================================== rock wall ==
def make_rock_wall() -> None:
    W, H = 176, 128
    art = Art(W, H)
    stone = STONE

    def rock(pts, seed, lo=2.8, hi=6.3, curv=1.22, base=0.44, amp=0.58):
        mask = poly_mask(W, H, pts)
        art.darken(shift(mask, 4, 3) & ~mask, 0.60)
        d, k = depth_field(mask)
        sh = dome_shade(d, k, curv=curv, base=base, amp=amp, ao=0.40, ao_gain=2.7)
        grain = (np.vectorize(lambda a, b: hnoise(int(a), int(b), seed))(np.mgrid[0:H, 0:W][1] // 3,
                                                                          np.mgrid[0:H, 0:W][0] // 2) - 0.5) * 0.9
        lvl = sh * (hi - lo) + lo + grain
        art.paint_ramp_field(mask, stone, lvl, dither=0.8)
        return mask, d, k

    def crack(mask, pts, lvl=0.8, wide=1):
        for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
            n = int(max(abs(x1 - x0), abs(y1 - y0)))
            for i in range(n + 1):
                t = i / max(n, 1)
                x = int(round(x0 + (x1 - x0) * t))
                y = int(round(y0 + (y1 - y0) * t))
                for wx in range(wide):
                    art.put(x + wx, y, stone[1], clip=mask)

    def ridge(mask, pts, lvl=9.0):
        for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
            n = int(max(abs(x1 - x0), abs(y1 - y0)))
            for i in range(0, n + 1, 2):
                t = i / max(n, 1)
                art.put(round(x0 + (x1 - x0) * t), round(y0 + (y1 - y0) * t), stone[int(lvl)],
                        clip=mask)

    # left low rock
    m1, d1, _ = rock([(14, 112), (12, 99), (21, 88), (35, 85), (45, 95), (43, 110), (32, 115)], 11,
                     lo=2.2, hi=5.2)
    # right low rock
    m2, d2, _ = rock([(118, 114), (121, 100), (133, 90), (150, 92), (161, 104), (157, 114),
                      (140, 117)], 17, lo=2.0, hi=5.0)
    # main boulder
    m3, d3, _ = rock([(34, 113), (27, 90), (39, 63), (63, 45), (92, 36), (117, 42), (133, 62),
                      (137, 90), (127, 110), (103, 118), (62, 118)], 23, lo=2.6, hi=6.4)
    # top boulder
    m4, d4, _ = rock([(65, 52), (73, 31), (92, 21), (111, 27), (120, 44), (108, 59), (87, 62),
                      (72, 59)], 29, lo=3.2, hi=7.2)
    # small front chunk
    m5, d5, _ = rock([(88, 117), (92, 105), (104, 100), (115, 106), (113, 119)], 31, lo=2.4, hi=5.4)

    # edge highlights (lit cold rim on the upper-left boundary of each boulder)
    for m in (m3, m4, m1, m2, m5):
        rim = m & ~shift(m, 1, 0) & ~shift(m, 0, 1)
        art.paint(rim, stone, level=9.0, dither=0.45)
        rim2 = shift(rim, 1, 1) & m & ~rim
        art.paint(rim2 & (bayer(H, W) > 0.35), stone, level=7.6, dither=0.3)

    # facets, cracks & ledges
    crack(m3, [(60, 50), (70, 72), (64, 96), (74, 116)], lvl=0.6, wide=2)
    crack(m3, [(96, 44), (104, 66), (98, 86)], lvl=0.6)
    crack(m3, [(118, 64), (126, 84), (120, 102)], lvl=0.6)
    crack(m3, [(40, 86), (52, 96), (48, 110)], lvl=0.6)
    crack(m4, [(92, 24), (90, 40), (96, 52)], lvl=0.6)
    crack(m1, [(26, 92), (32, 102)], lvl=0.6)
    crack(m2, [(140, 94), (146, 108)], lvl=0.6)
    ridge(m3, [(42, 72), (56, 78), (68, 92), (76, 104)], lvl=9.0)
    ridge(m3, [(104, 50), (116, 58), (124, 74)], lvl=9.0)
    ridge(m4, [(74, 40), (86, 34), (102, 34), (112, 42)], lvl=10.0)
    ridge(m1, [(20, 96), (30, 90)], lvl=8.0)
    ridge(m2, [(128, 100), (140, 94), (150, 96)], lvl=8.0)

    # moss caps on the top faces
    moss_patch(art, 84, 30, 18, 6.5, 51, brightness=0.0, leaves=26)
    moss_patch(art, 105, 34, 10, 4.5, 52, brightness=-0.04, leaves=14)
    moss_patch(art, 46, 54, 9, 4.0, 53, brightness=-0.02, leaves=12)
    moss_patch(art, 60, 46, 8, 3.5, 54, brightness=0.0, leaves=10)
    moss_patch(art, 126, 78, 7, 3.2, 55, brightness=-0.05, leaves=8)
    moss_patch(art, 25, 90, 7, 3.2, 56, brightness=-0.04, leaves=8)
    moss_patch(art, 146, 94, 7, 3.0, 57, brightness=-0.05, leaves=8)
    # tiny cold lichen flecks & a few old-gold mineral specks
    rng = random.Random(97)
    for m in (m3, m4, m1, m2):
        ys, xs = np.nonzero(m)
        for _ in range(26):
            k = rng.randrange(len(ys))
            x, y = int(xs[k]), int(ys[k])
            art.put(x, y, TEAL[7] if rng.random() < 0.7 else GOLD[7])
    # base pebbles & grass
    small_stone(art, 20, 116, 6, 3.4, 61)
    small_stone(art, 54, 119, 5, 3.0, 62)
    small_stone(art, 132, 119, 6, 3.2, 63)
    small_stone(art, 164, 115, 5, 3.0, 64)
    for gx, gh, gs in [(16, 7, 11), (36, 6, 12), (74, 5, 13), (118, 6, 14), (154, 8, 15), (168, 6, 16)]:
        grass_tuft(art, gx, 121, gh, gs)

    shadow = ground_shadow(W, H, 88, 113, 66, 9)
    finalize(art, shadow=shadow, outline=OUTLINE_COL, radius=1).save(PH / "rock_wall.png")


# ==================================================================== wall util ==
def lerp2(a, b, t):
    return a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t


class Wall:
    """Bilinear wall plane: u along the wall (0..1), v top->bottom (0..1)."""

    def __init__(self, tl, tr, bl, br):
        self.tl, self.tr, self.bl, self.br = tl, tr, bl, br

    def pt(self, u, v):
        tx, ty = lerp2(self.tl, self.tr, u)
        bx, by = lerp2(self.bl, self.br, u)
        return lerp2((tx, ty), (bx, by), v)

    def quad(self, u0, v0, u1, v1):
        return [self.pt(u0, v0), self.pt(u1, v0), self.pt(u1, v1), self.pt(u0, v1)]

    def mask(self, w, h):
        return poly_mask(w, h, [self.tl, self.tr, self.br, self.bl])


def paint_wall(art: Art, wall: Wall, ramp, i_top: float, i_bot: float, boards: int, seed: int,
               dither: float = 0.9, grain_amp: float = 0.7, shade_stripes: bool = True) -> np.ndarray:
    w, h = art.w, art.h
    mask = wall.mask(w, h)
    ys, _ = np.nonzero(mask)
    if len(ys) == 0:
        return mask
    y0, y1 = int(ys.min()), int(ys.max())
    yy, xx = np.mgrid[0:h, 0:w]
    tv = np.clip((yy - y0) / float(max(1, y1 - y0)), 0.0, 1.0)
    field = i_top + (i_bot - i_top) * tv
    grain = (np.vectorize(lambda v: hnoise(v, 3, seed))(xx // 2) - 0.5) * grain_amp
    art.paint_ramp_field(mask, ramp, field + grain, dither=dither)
    for k in range(1, boards):
        u = k / boards
        p0, p1 = wall.pt(u, 0.0), wall.pt(u, 1.0)
        n = int(max(abs(p1[0] - p0[0]), abs(p1[1] - p0[1])))
        for i in range(n + 1):
            t = i / max(n, 1)
            x = int(round(p0[0] + (p1[0] - p0[0]) * t))
            y = int(round(p0[1] + (p1[1] - p0[1]) * t))
            art.put(x, y, ramp[1], clip=mask)
            art.put(x + 1, y, ramp[min(len(ramp) - 1, int(i_top) - 1)], clip=mask)
    if shade_stripes:
        for k in range(boards):
            u0, u1 = k / boards, (k + 1) / boards
            strip = poly_mask(w, h, wall.quad(u0 + 0.006, 0.0, u1 - 0.006, 1.0)) & mask
            art.darken(strip, 0.92 if k % 2 == 0 else 1.05)
    rng = random.Random(seed * 31 + 5)
    for _ in range(int(mask.sum() / 55) + 8):
        u = rng.uniform(0.04, 0.94)
        v = rng.uniform(0.06, 0.90)
        p0 = wall.pt(u, v)
        p1 = wall.pt(u + rng.uniform(-0.005, 0.005), min(1.0, v + rng.uniform(0.05, 0.14)))
        col = ramp[max(0, int(i_top) - 2)] if rng.random() < 0.6 else ramp[min(len(ramp) - 1, int(i_bot) + 2)]
        n = int(max(abs(p1[0] - p0[0]), abs(p1[1] - p0[1])))
        for i in range(n + 1):
            t = i / max(n, 1)
            art.put(round(p0[0] + (p1[0] - p0[0]) * t), round(p0[1] + (p1[1] - p0[1]) * t), col,
                    clip=mask)
    return mask


def beam(art: Art, p0, p1, half_w: int, ramp, i_lit: float, i_mid: float, i_dark: float,
         clip=None, seed: int = 0) -> None:
    """Thick sloped beam painted as vertical strips: lit top-left, shaded bottom-right."""
    n = int(max(abs(p1[0] - p0[0]), abs(p1[1] - p0[1]))) + 1
    for i in range(n):
        t = i / max(n - 1, 1)
        x = int(round(p0[0] + (p1[0] - p0[0]) * t))
        y = int(round(p0[1] + (p1[1] - p0[1]) * t))
        for k in range(-half_w, half_w + 1):
            r = k / max(half_w, 1)
            noise = (hnoise(x, k, seed) - 0.5) * 1.1
            if r < -0.35:
                idx = i_lit + noise
            elif r < 0.45:
                idx = i_mid + noise
            else:
                idx = i_dark + noise
            art.put(x, y + k, clamp_idx(ramp, idx), clip=clip)


def paint_roof_face(art: Art, apex, ea, eb, rows: int, cols: int, seed: int, base_lvl: float,
                    dither: float = 0.85) -> np.ndarray:
    w, h = art.w, art.h
    mask = poly_mask(w, h, [apex, ea, eb])
    ys, xs = np.nonzero(mask)
    if len(ys) == 0:
        return mask
    ex, ey = eb[0] - ea[0], eb[1] - ea[1]
    elen2 = ex * ex + ey * ey
    f_apex = (apex[0] - ea[0]) * ey - (apex[1] - ea[1]) * ex
    yy, xx = np.mgrid[0:h, 0:w]
    fp = (xx + 0.5 - ea[0]) * ey - (yy + 0.5 - ea[1]) * ex
    r = np.clip(fp / f_apex, 0.0, 1.0)
    s = ((xx + 0.5 - ea[0]) * ex + (yy + 0.5 - ea[1]) * ey) / elen2
    rowf = r * rows
    row = np.floor(rowf)
    fr = rowf - row
    cf = s * cols + (row % 2) * 0.5
    col = np.floor(cf)
    fc = cf - col
    tone = (np.vectorize(lambda a, b: hnoise(int(a), int(b), seed + 31))(col, row) - 0.5) * 2.0
    field = base_lvl + (1.0 - r) * 0.9 + tone * 1.3
    field = np.where(fr >= 0.16, field + 1.15, field - 2.5)
    field = np.where((fc < 0.10) & (fr >= 0.16), field - 1.9, field)
    art.paint_ramp_field(mask, ROOF, field, dither=dither)
    return mask


# =================================================================== wood shed ==
SHED_W, SHED_H = 160, 176
# wall corners (screen coords)
SA, SB, SC = (32.0, 92.0), (80.0, 116.0), (128.0, 92.0)
SA0, SB0, SC0 = (32.0, 136.0), (80.0, 160.0), (128.0, 136.0)
# roof pyramid corners
RT, RW, RS, RE = (80.0, 51.0), (16.0, 90.0), (80.0, 128.0), (144.0, 90.0)


def shed_walls():
    return Wall(SA, SB, SA0, SB0), Wall(SB, SC, SB0, SC0)


def shed_base_layers(art: Art, lit_roof: bool = True) -> dict:
    """Paint the intact hut into `art`; returns masks for later damage passes."""
    w, h = art.w, art.h
    rng = random.Random(409)
    wl, wr = shed_walls()
    out = {}

    # ---------------- walls ----------------
    paint_wall(art, wl, WOOD, 6.7, 4.9, boards=6, seed=11)
    paint_wall(art, wr, WOOD, 4.4, 2.7, boards=6, seed=23, dither=0.95)
    # cool ambient on the shaded wall
    art.tint(wr.mask(w, h), STONE[3], 0.14)

    # ---------------- stone foundation ----------------
    found = (poly_mask(w, h, [SA0, SB0, (80.0, 166.0), (32.0, 142.0)])
             | poly_mask(w, h, [SB0, SC0, (128.0, 142.0), (80.0, 166.0)]))
    brickwork(art, found, STONE, course_h=6, brick_w=13, seed=33, base_lo=2.6, base_hi=4.6,
              dither=0.9, bevel_top=7.4, bevel_low=1.0)
    bevel(art, poly_mask(w, h, [SA0, SB0, (80.0, 166.0), (32.0, 142.0)]), STONE, high=7.8, low=1.2)
    bevel(art, poly_mask(w, h, [SB0, SC0, (128.0, 142.0), (80.0, 166.0)]), STONE, high=5.6, low=1.0)
    moss_patch(art, 40, 140, 9, 3.2, 35, clip=found, brightness=-0.04, leaves=8)
    moss_patch(art, 118, 141, 10, 3.4, 36, clip=found, brightness=-0.08, leaves=8)

    # ---------------- door on the lit wall ----------------
    door_q = wl.quad(0.37, 0.30, 0.63, 0.955)
    door = poly_mask(w, h, door_q)
    dfield = linear_level(door, 5.0, 3.2, "y", noise=0.9, seed=41, w=w, h=h)
    art.paint_ramp_field(door, WOOD, dfield, dither=0.85)
    # two leaves with centre seam
    seam0, seam1 = wl.pt(0.5, 0.30), wl.pt(0.5, 0.955)
    beam(art, seam0, seam1, 0, WOOD, 1.0, 1.0, 1.0, clip=door)
    for vv in (0.21, 0.30, 0.38, 0.46, 0.54, 0.62, 0.70):
        p0, p1 = wl.pt(0.39, vv), wl.pt(0.61, vv + 0.004)
        for i in range(int(abs(p1[0] - p0[0])) + 1):
            t = i / max(abs(p1[0] - p0[0]), 1)
            art.put(p0[0] + i, p0[1] + (p1[1] - p0[1]) * t, WOOD[2], clip=door)
    # iron straps with old-gold studs
    for vv in (0.40, 0.72):
        q = wl.quad(0.365, vv, 0.635, vv + 0.065)
        strap = poly_mask(w, h, q)
        art.paint(strap, STONE, level=1.8, dither=0.5)
        art.paint(strap & ~shift(strap, 1, 0), STONE, level=6.5, dither=0.0)
        for uu in (0.40, 0.47, 0.53, 0.60):
            px, py = wl.pt(uu, vv + 0.032)
            art.put(px, py, GOLD[9], clip=strap)
            art.put(px + 1, py + 1, GOLD[5], clip=strap)
    # ring handle
    hx, hy = wl.pt(0.555, 0.58)
    for (ax, ay) in [(-2, -2), (-1, -3), (0, -3), (1, -2), (2, -1), (2, 0), (2, 1), (1, 2), (0, 2),
                     (-1, 2), (-2, 1), (-2, 0), (-2, -1)]:
        art.put(hx + ax, hy + ay, GOLD[8])
    art.put(hx - 1, hy - 2, GOLD[11])
    art.put(hx, hy, STONE[1])
    # lintel
    lq = wl.quad(0.33, 0.245, 0.67, 0.335)
    lintel = poly_mask(w, h, lq)
    art.paint(lintel, WOOD, level=linear_level(lintel, 3.0, 1.4, "y", 0.8, 3, w, h), dither=0.8)
    art.paint(lintel & ~shift(lintel, 1, 0), WOOD, level=8.6, dither=0.0)

    # ---------------- window on the shaded wall ----------------
    win_q = wr.quad(0.29, 0.27, 0.60, 0.61)
    win_frame = poly_mask(w, h, wr.quad(0.25, 0.22, 0.64, 0.66))
    art.paint(win_frame, WOOD, level=linear_level(win_frame, 5.0, 3.4, "y", 0.7, 51, w, h), dither=0.8)
    art.paint(win_frame & ~shift(win_frame, 1, 0), WOOD, level=8.8, dither=0.0)
    art.paint(win_frame & ~shift(win_frame, -1, 0), WOOD, level=1.2, dither=0.0)
    win = poly_mask(w, h, win_q)
    yy, xx = np.mgrid[0:h, 0:w]
    wy0, wy1 = int(yy[win].min()), int(yy[win].max())
    wx0, wx1 = int(xx[win].min()), int(xx[win].max())
    gx = np.clip((xx - wx0) / max(1, wx1 - wx0), 0, 1)
    gy = np.clip((yy - wy0) / max(1, wy1 - wy0), 0, 1)
    glow = 4.2 + (1.0 - np.abs(gx - 0.42) * 1.6 - np.abs(gy - 0.48) * 1.4) * 5.2
    glow += (np.vectorize(lambda a, b: hnoise(int(a), int(b), 53))(xx // 2, yy // 2) - 0.5) * 0.9
    art.paint_ramp_field(win, GOLD, glow, dither=0.75)
    # mullions
    mv = wr.pt(0.445, 0.27), wr.pt(0.445, 0.61)
    mh = wr.pt(0.29, 0.44), wr.pt(0.60, 0.44)
    beam(art, mv[0], mv[1], 1, WOOD, 4.0, 2.2, 1.0, clip=win)
    beam(art, mh[0], mh[1], 1, WOOD, 4.0, 2.2, 1.0, clip=win)
    # warm spill on the shaded wall around the window
    ring = shift(win_frame, 4, 4) & ~win_frame & wr.mask(w, h)
    art.tint(ring, GOLD[6], 0.18)
    # sill
    sill = poly_mask(w, h, wr.quad(0.24, 0.635, 0.65, 0.70))
    art.paint(sill, WOOD, level=linear_level(sill, 5.4, 3.0, "y", 0.7, 57, w, h), dither=0.8)
    art.paint(sill & ~shift(sill, 1, 0), WOOD, level=9.0, dither=0.0)

    # ---------------- timer posts & plates ----------------
    beam(art, (SA[0], SA[1] + 2), (SA0[0], SA0[1] + 1), 2, WOOD, 8.6, 6.4, 2.8, seed=3)
    beam(art, (SB[0], SB[1] + 2), (SB0[0], SB0[1] + 1), 3, WOOD, 7.2, 4.8, 2.0, seed=5)
    beam(art, (SC[0], SC[1] + 2), (SC0[0], SC0[1] + 1), 2, WOOD, 4.6, 3.0, 1.4, seed=7)
    # top plates just under the eaves
    beam(art, (SA[0] - 1, SA[1] + 3), (SB[0], SB[1] + 3), 1, WOOD, 6.4, 4.2, 2.0, seed=9)
    beam(art, (SB[0], SB[1] + 3), (SC[0] + 1, SC[1] + 3), 1, WOOD, 3.6, 2.4, 1.2, seed=10)

    # ---------------- roof ----------------
    # eave shadow cast on the wall tops
    eave_shadow = (poly_mask(w, h, [SA, SB, (SB[0], SB[1] + 9), (SA[0], SA[1] + 9)])
                   | poly_mask(w, h, [SB, SC, (SC[0], SC[1] + 9), (SB[0], SB[1] + 9)]))
    art.darken(eave_shadow & (art.a > 0), 0.68)

    left_roof = paint_roof_face(art, RT, RW, RS, rows=5, cols=9, seed=61, base_lvl=5.9)
    right_roof = paint_roof_face(art, RT, RS, RE, rows=5, cols=9, seed=72, base_lvl=4.0)
    roof = left_roof | right_roof
    # ridge meeting line: lit left px, dark right px
    for y in range(int(RT[1]), int(RS[1])):
        if left_roof[y, 80]:
            art.put(80, y, ROOF[9])
        if right_roof[y, 81]:
            art.put(81, y, ROOF[2])
    # eave fascia: lit inner line + dark bottom edge
    for mask_r, hi_idx in ((left_roof, 8.0), (right_roof, 5.0)):
        bot_e = mask_r & ~shift(mask_r, -1, 0)
        inner = mask_r & shift(bot_e, -2, 0)
        art.paint(inner & ~bot_e, ROOF, level=hi_idx, dither=0.25)
        art.paint(bot_e, ROOF, level=0.5, dither=0.2)
    # ridge cap
    for y in range(int(RT[1]) - 1, int(RT[1]) + 6):
        art.put(80, y, ROOF[10])
    art.put(79, int(RT[1]), ROOF[9])
    # moss & weather on the roof
    moss_patch(art, 30, 102, 11, 4.6, 81, clip=left_roof, brightness=0.02, leaves=16)
    moss_patch(art, 63, 119, 10, 4.0, 82, clip=left_roof, brightness=-0.03, leaves=12)
    moss_patch(art, 131, 100, 9, 4.0, 83, clip=right_roof, brightness=-0.06, leaves=12)
    moss_patch(art, 99, 121, 8, 3.4, 84, clip=right_roof, brightness=-0.06, leaves=10)
    # a couple of worn, lighter shingles
    rng2 = random.Random(91)
    for _ in range(14):
        sx = rng2.randint(34, 126)
        sy = rng2.randint(66, 122)
        if roof[sy, sx] and roof[sy + 1, sx + 1] and roof[sy + 2, sx + 1]:
            art.put(sx, sy, ROOF[9] if left_roof[sy, sx] else ROOF[7])
    out["roof"] = roof
    out["left_roof"] = left_roof
    out["right_roof"] = right_roof

    # ---------------- lantern crystal ----------------
    lx, ly = 100, 123
    for k in range(6):
        art.put(lx + (1 if k % 4 == 3 else 0), ly - 9 + k, STONE[3] if k % 2 else STONE[6])
    art.put(lx, ly - 4, STONE[8])
    for (ax, ay, col) in [(0, -3, ICE[2]), (-1, -2, ICE[3]), (1, -2, ICE[1]), (-2, -1, ICE[1]),
                          (2, -1, ICE[0]), (-1, 0, ICE[4]), (0, 0, ICE[4]), (1, 0, ICE[2]),
                          (0, 1, ICE[3]), (-1, 1, ICE[2]), (1, 1, ICE[0]), (0, 2, ICE[1]),
                          (0, -4, GOLD[8]), (-1, 2, GOLD[6]), (1, 2, GOLD[6])]:
        art.put(lx + ax, ly + ay, col)
    for (ax, ay) in [(-4, 0), (4, -1), (0, 4), (-3, 3), (3, 2)]:
        art.put(lx + ax, ly + ay, TEAL[9])

    # corner grass & stones at the foot
    for gx, gh, gs in [(28, 7, 21), (24, 5, 22), (132, 6, 23), (136, 8, 24), (78, 5, 25), (126, 5, 26)]:
        grass_tuft(art, gx, 168, gh, gs)
    small_stone(art, 26, 166, 5, 3.0, 27)
    small_stone(art, 134, 164, 4.5, 2.8, 28)
    for fx, fy in [(22, 163), (138, 160)]:
        art.put(fx, fy, R["flower"][2])
        art.put(fx + 1, fy - 1, R["flower"][3])
    out["moss"] = found
    return out


def make_wood_shed(state: str) -> None:
    W, H = SHED_W, SHED_H
    art = Art(W, H)
    base_cy = 160
    if state == "base":
        shed_base_layers(art)
    elif state == "damaged":
        layers = shed_base_layers(art)
        wr = shed_walls()[1]
        wl = shed_walls()[0]
        w, h = W, H
        rng = random.Random(777)
        # --- torn hole in the right roof slope (follows shingle course, ragged rim) ---
        hole_pts = [(90, 90), (99, 84), (108, 86), (118, 81), (125, 89), (121, 97), (112, 100),
                    (105, 100), (98, 106), (91, 99)]
        hole = poly_mask(w, h, hole_pts) & layers["right_roof"]
        yy, xx = np.mgrid[0:h, 0:w]
        hc_x, hc_y = 107.0, 93.0
        dist = np.sqrt((xx - hc_x) ** 2 + (yy - hc_y) ** 2)
        glow = np.clip(1.4 - dist / 13.0, 0.0, 1.0)
        grain = (np.vectorize(lambda a, b: hnoise(int(a), int(b), 513))(xx // 2, yy // 2) - 0.5) * 0.9
        art.paint_ramp_field(hole, WOOD, 0.2 + glow * 1.5 + grain * 0.6, dither=1.0)
        art.tint(hole, NIGHT[0], 0.56)
        # two thin rafters glimpsed through the gap
        for k, yy0 in enumerate((92, 99)):
            beam(art, (86, yy0 + 1), (130, yy0 - 9), 0, WOOD, 4.6, 4.6, 4.6, clip=hole, seed=520 + k)
        # charred cross-batten
        beam(art, (101, 84), (111, 103), 0, WOOD, 2.6, 2.6, 2.6, clip=hole, seed=530)
        # ember specks deep in the attic
        ys_h, xs_h = np.nonzero(hole)
        for _ in range(22):
            k = rng.randrange(len(ys_h))
            art.put(int(xs_h[k]), int(ys_h[k]), GOLD[8] if rng.random() < 0.4 else GOLD[5])
        # torn rim: lit top-left lip, shadowed bottom-right lip
        art.paint(hole & ~shift(hole, 1, 0), ROOF, level=9.0, dither=0.25)
        art.paint(hole & ~shift(hole, 0, 1), ROOF, level=8.4, dither=0.25)
        art.paint(hole & ~shift(hole, -1, 0), NIGHT, level=2.2, dither=0.2)
        art.paint(hole & ~shift(hole, 0, -1), NIGHT, level=2.2, dither=0.2)
        # torn shingle tabs drooping under the lower lip + cast shadow under the hole
        art.darken(shift(hole, 3, 2) & ~hole & (art.a > 0), 0.60)
        for (tx0, ty0, tw) in [(96, 103, 5), (104, 100, 6), (113, 99, 5), (119, 96, 4)]:
            tab = poly_mask(w, h, [(tx0, ty0), (tx0 + tw, ty0), (tx0 + tw - 1, ty0 + 6), (tx0 + 1, ty0 + 5)])
            tab &= layers["right_roof"] | hole
            if tab.any():
                art.paint(tab, ROOF, level=2.8, dither=0.8)
                art.paint(tab & ~shift(tab, 1, 0), ROOF, level=6.8, dither=0.2)
                art.paint(tab & ~shift(tab, 0, 1), ROOF, level=7.4, dither=0.2)
        # displaced shingles sliding off below the hole
        for (sx, sy, sw, rot) in [(93, 109, 9, 1), (107, 106, 8, -1), (118, 103, 7, 1), (84, 115, 6, 0)]:
            sh_m = poly_mask(w, h, [(sx, sy), (sx + sw, sy + 3 * rot), (sx + sw - 2, sy + 9 * rot + 2),
                                    (sx - 1, sy + 7 * rot + 1)])
            sh_m &= layers["right_roof"]
            if sh_m.any():
                art.darken(shift(sh_m, 2, 2) & ~sh_m & (art.a > 0), 0.72)
                art.paint(sh_m, ROOF, level=5.6, dither=0.9)
                bevel(art, sh_m, ROOF, high=8.6, low=1.2)

        # --- missing planks on the right wall (dark gap + splintered ends) ---
        gap_q = wr.quad(0.10, 0.46, 0.26, 0.72)
        gap = poly_mask(w, h, gap_q)
        art.paint(gap, NIGHT, level=1.1, dither=1.0)
        art.tint(gap, WOOD[1], 0.35)
        for uu in (0.14, 0.19, 0.23):
            p0, p1 = wr.pt(uu, 0.47), wr.pt(uu + 0.01, 0.71)
            beam(art, p0, p1, 0, WOOD, 3.0, 3.0, 3.0, clip=gap)
        # splinters at top/bottom of the gap
        for k in range(6):
            sx = 84 + k * 2
            art.put(sx, 128 + rng.randint(-1, 1), WOOD[8])
            art.put(sx, 144 + rng.randint(-1, 1), WOOD[7])
        # splintered plank on the lit wall (small crack + missing sliver)
        sliver = poly_mask(w, h, wl.quad(0.14, 0.55, 0.22, 0.86))
        art.paint(sliver, NIGHT, level=1.2, dither=1.2)
        art.paint(sliver & ~shift(sliver, 0, 1), WOOD, level=8.2, dither=0.2)
        # soot streaks above the window & door
        soot1 = poly_mask(w, h, wr.quad(0.27, 0.06, 0.64, 0.23))
        soot2 = poly_mask(w, h, wl.quad(0.35, 0.08, 0.65, 0.25))
        for sm in (soot1, soot2):
            art.darken(sm & (art.a > 0), 0.62)
            art.tint(sm & (art.a > 0), NIGHT[0], 0.22)
        # cracks running across the lit wall
        for pts in [[(52, 100), (58, 112), (54, 124)], [(74, 124), (70, 136), (76, 148)]]:
            for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
                n = int(max(abs(x1 - x0), abs(y1 - y0)))
                for i in range(n + 1):
                    t = i / max(n, 1)
                    art.put(round(x0 + (x1 - x0) * t), round(y0 + (y1 - y0) * t), WOOD[1])
        # lantern flickering dimmer: dim its pixels
        lx, ly = 100, 123
        art.darken(art.opaque() & (np.abs(np.mgrid[0:h, 0:w][1] - lx) <= 4)
                   & (np.abs(np.mgrid[0:h, 0:w][0] - ly) <= 5), 0.80)
        # broken door board hanging loose
        dq = wl.quad(0.50, 0.36, 0.63, 0.58)
        dm = poly_mask(w, h, dq)
        art.paint(dm, WOOD, level=3.0, dither=1.0)
        art.paint(dm & ~shift(dm, 0, 1), WOOD, level=7.6, dither=0.2)
        art.paint(dm & ~shift(dm, 0, -1), WOOD, level=1.0, dither=0.2)
    else:  # rubble
        base_cy = 156
        rng = random.Random(888)
        w, h = W, H
        # scorched ground stain
        for (cx, cy, rx, ry, lv) in [(82, 153, 52, 7.5, 1.1), (70, 151, 32, 5.5, 1.6), (100, 154, 26, 4.6, 1.7)]:
            m = organic_blob(w, h, cx, cy, rx, ry, int(cx + cy), wobble=0.22, lobes=(4, 6))
            art.paint(m, NIGHT, level=lv, dither=1.4)
        art.tint(art.opaque(), STONE[2], 0.12)

        def shingle_sheet(pts, seed, lvl=4.2):
            m = poly_mask(w, h, pts)
            if not m.any():
                return m
            ys, xs = np.nonzero(m)
            y0, y1, x0 = int(ys.min()), int(ys.max()), int(xs.min())
            yy, xx = np.mgrid[0:h, 0:w]
            t = (yy - y0) / float(max(1, y1 - y0))
            field = lvl + (1.0 - t) * 1.3 + (np.vectorize(lambda a, b: hnoise(int(a), int(b), seed))(xx // 3, yy // 2) - 0.5) * 1.8
            field = np.where(((yy + (xx - x0) // 5 * 2) % 5) == 0, field - 1.7, field)
            field = np.where(((xx - x0 + (yy - y0) // 3 * 3) % 7) == 0, field - 1.2, field)
            art.paint_ramp_field(m, ROOF, field, dither=0.9)
            bevel(art, m, ROOF, high=8.4, low=1.2)
            return m

        def plank_panel(pts, seed, i_top=5.8, i_bot=3.4, boards=4):
            m = poly_mask(w, h, pts)
            field = linear_level(m, i_top, i_bot, "y", noise=0.9, seed=seed, w=w, h=h)
            art.paint_ramp_field(m, WOOD, field, dither=0.9)
            ys, xs = np.nonzero(m)
            x0, x1 = int(xs.min()), int(xs.max())
            xx = np.mgrid[0:h, 0:w][1]
            for b in range(1, boards):
                sx = x0 + b * (x1 - x0) / boards
                art.paint(m & (np.abs(xx - sx) < 0.6), WOOD, level=1.0, dither=0.0)
            bevel(art, m, WOOD, high=8.4, low=1.2, top_only=False)
            return m

        # back roof sheets (teal shingles) leaning on the debris
        art.paint(poly_mask(w, h, [(80, 116), (106, 112), (122, 120), (98, 128)]), NIGHT, level=1.0, dither=1.2)
        shingle_sheet([(60, 106), (98, 96), (124, 110), (86, 126)], 111, lvl=3.4)
        # back wall panel, still holding part of the timber frame
        plank_panel([(82, 118), (104, 113), (108, 140), (84, 145)], 121, i_top=5.2, i_bot=3.0, boards=4)
        beam(art, (82, 119), (105, 114), 1, WOOD, 8.0, 5.4, 2.0, seed=122)
        # left shingle sheet
        shingle_sheet([(34, 134), (58, 116), (76, 124), (52, 142)], 112, lvl=4.2)
        # long beams lying across the pile
        beam(art, (40, 146), (90, 136), 2, WOOD, 8.6, 5.6, 2.0, seed=131)
        beam(art, (36, 150), (122, 132), 3, WOOD, 8.2, 5.8, 2.2, seed=132)
        beam(art, (56, 152), (128, 142), 2, WOOD, 7.6, 5.0, 2.0, seed=133)
        # snapped rafters sticking out of the pile
        beam(art, (58, 128), (42, 108), 2, WOOD, 8.2, 5.4, 2.0, seed=134)
        beam(art, (116, 136), (132, 116), 2, WOOD, 8.0, 5.2, 2.0, seed=135)
        # front planks & short fragments
        beam(art, (48, 138), (78, 128), 2, WOOD, 7.8, 5.2, 2.0, seed=136)
        beam(art, (96, 148), (124, 138), 2, WOOD, 8.0, 5.2, 2.0, seed=137)
        beam(art, (64, 140), (92, 146), 1, WOOD, 7.4, 4.8, 1.8, seed=138)
        # stone blocks from the foundation
        for (cx, cy, rx, ry, sd) in [(34, 148, 6, 3.4, 201), (62, 148, 8, 4.4, 202), (92, 151, 9, 5.0, 203),
                                     (112, 146, 6, 3.6, 204), (76, 143, 5, 3.2, 205), (132, 143, 5, 3.0, 206)]:
            small_stone(art, cx, cy, rx, ry, sd)
        # bent lantern in the debris with a cold ember glow
        lx, ly = 88, 134
        for (ax, ay, c) in [(0, 0, ICE[2]), (-1, -1, ICE[3]), (1, -1, ICE[1]), (-1, 0, ICE[1]),
                            (1, 0, ICE[0]), (0, 1, ICE[2]), (-2, 0, GOLD[7]), (2, 0, GOLD[8])]:
            art.put(lx + ax, ly + ay, c)
        for (ax, ay) in [(-4, 1), (4, 0), (0, -4), (-3, -3), (3, 3)]:
            art.put(lx + ax, ly + ay, TEAL[8])
        # dust specks, tufts, and the first sprout reclaiming the wreck
        for _ in range(80):
            x = rng.randint(28, 134)
            y = rng.randint(108, 153)
            if art.a[y, x] == 0:
                art.put(x, y, NIGHT[3] if rng.random() < 0.5 else STONE[3])
        for gx, gh, gs in [(24, 7, 31), (138, 8, 32), (72, 5, 33), (106, 4, 34)]:
            grass_tuft(art, gx, 160, gh, gs)
        for fx, fy in [(56, 152), (114, 150)]:
            art.put(fx, fy, R["flower"][2])
            art.put(fx + 1, fy - 1, R["flower"][3])

    shadow = ground_shadow(W, H, 80, base_cy, 52, 10)
    finalize(art, shadow=shadow, outline=OUTLINE_COL, radius=1).save(PH / f"wood_shed_{state}.png")


# ====================================================================== fence ==
FENCE_W, FENCE_H = 208, 112


def draw_post(art: Art, x: int, top: int, bottom: int, seed: int, width: int = 5,
              lean: float = 0.0, clip=None) -> None:
    rng = random.Random(seed * 17 + 3)
    for y in range(top, bottom + 1):
        t = (y - top) / float(max(1, bottom - top))
        cx = x + lean * (bottom - y)
        x0, x1 = int(round(cx - width)), int(round(cx + width))
        for px in range(x0, x1 + 1):
            r = (px - cx) / max(width, 0.5)
            lvl = 5.6 - r * 2.3 + (hnoise(px // 2, y // 4, seed) - 0.5) * 1.3
            if hnoise(px, y // 5, seed + 7) > 0.86:
                lvl -= 1.4
            art.put(px, y, clamp_idx(WOOD, lvl), clip=clip)
        # lit left edge & dark right edge
        art.put(x0, y, WOOD[8] if (y + seed) % 4 else WOOD[7], clip=clip)
        art.put(x1, y, WOOD[2] if (y + seed) % 3 else WOOD[1], clip=clip)
    # chamfered cap
    cx0 = x + lean * (bottom - top)
    for k in range(7):
        half = width + 1 - int(k * (width + 1) / 7.0)
        for px in range(int(round(cx0 - half)), int(round(cx0 + half)) + 1):
            r = (px - cx0) / max(half, 1)
            lvl = 6.4 - r * 2.4
            art.put(px, top - 6 + k, clamp_idx(WOOD, lvl), clip=clip)
    art.put(cx0 - 1, top - 6, WOOD[9], clip=clip)
    # small notch / carved ring
    art.put(cx0 - 2, top + 7, WOOD[2], clip=clip)
    art.put(cx0 - 1, top + 7, WOOD[2], clip=clip)
    art.put(cx0, top + 7, WOOD[8], clip=clip)


def draw_rail(art: Art, p0, p1, thick: int, seed: int, clip=None) -> None:
    x0, x1 = int(round(min(p0[0], p1[0]))), int(round(max(p0[0], p1[0])))
    for x in range(x0, x1 + 1):
        t = (x - p0[0]) / max(p1[0] - p0[0], 1e-3)
        yc = p0[1] + (p1[1] - p0[1]) * t
        for k in range(thick):
            y = int(round(yc)) + k
            f = k / max(thick - 1, 1)
            noise = (hnoise(x // 3, k, seed) - 0.5) * 1.2
            if k == 0:
                lvl = 8.6 + noise
            elif f < 0.35:
                lvl = 6.6 + noise
            elif f < 0.72:
                lvl = 5.4 + noise + (hnoise(x // 5, 9, seed) - 0.5) * 1.0
            else:
                lvl = 2.6 + noise
            art.put(x, y, clamp_idx(WOOD, lvl), clip=clip)
        # dark bottom edge separating rail from posts behind
        art.put(x, int(round(yc)) + thick, WOOD[1], clip=clip)


def draw_lashing(art: Art, cx: float, cy: float, seed: int, h: int = 5, clip=None) -> None:
    for k in range(h):
        for dx in range(-6, 7):
            if (dx + k) % 2 == 0:
                art.put(cx + dx, cy + k, HEMP[4 + (k % 2)] if (dx + k) % 4 else HEMP[6], clip=clip)
        art.put(cx - 6, cy + k, HEMP[2], clip=clip)
        art.put(cx + 6, cy + k, HEMP[2], clip=clip)
    art.put(cx + 4, cy + h, HEMP[5], clip=clip)
    art.put(cx + 5, cy + h + 1, HEMP[3], clip=clip)


def make_fence(state: str) -> None:
    W, H = FENCE_W, FENCE_H
    art = Art(W, H)
    base_cy = 98
    if state == "base":
        posts = [(40, 46, 96, 0.0), (104, 52, 100, 0.0), (168, 46, 96, 0.0)]
        rails = [((30, 62), (178, 62), 5, 1, True), ((30, 80), (178, 80), 5, 2, True)]
        for (px, pt, pb, lean) in posts:
            # stone footing
            small_stone(art, px, pb, 8, 4, px)
            draw_post(art, px, pt, pb - 1, seed=px, lean=lean)
        # rails follow the post height profile: left 62, mid 68, right 62 (iso-ish shallow V)
        for (p0, p1, th, sd, _) in rails:
            segs = [(p0, (104, p0[1] + 6), th), ((104, p0[1] + 6), p1, th)]
            for (a, b, t) in segs:
                draw_rail(art, a, b, th, sd)
        for px, pt, pb, _ in posts:
            dy = 0 if px == 104 else 0
            for ry in (64, 84):
                yoff = 6 if px == 104 else 0
                if px == 40 or px == 168:
                    yoff = 0
                elif px == 104:
                    yoff = 6
                draw_lashing(art, px, ry + yoff, px + ry, 5)
        for px, pb in [(40, 96), (104, 100), (168, 96)]:
            moss_patch(art, px - 2, pb - 1, 6, 2.6, px, brightness=-0.04, leaves=6)
        for gx, gh, gs in [(24, 6, 41), (144, 5, 42), (188, 7, 43), (74, 4, 44)]:
            grass_tuft(art, gx, 101, gh, gs)
    elif state == "damaged":
        # right post leaning, top rail snapped & hanging, lower rail cracked
        small_stone(art, 40, 96, 8, 4, 40)
        small_stone(art, 104, 100, 8, 4, 104)
        small_stone(art, 170, 97, 8, 4, 168)
        draw_post(art, 40, 46, 95, seed=41)
        draw_post(art, 104, 52, 99, seed=103)
        draw_post(art, 166, 48, 95, seed=167, lean=-0.28)
        # lower rail: intact left span, cracked right span
        draw_rail(art, (30, 80), (104, 86), 5, 2)
        draw_rail(art, (104, 86), (152, 83), 4, 2)
        draw_rail(art, (170, 86), (186, 79), 3, 2)   # dangling stub past the leaning post
        # upper rail: left segment hanging from left post, middle splintered
        draw_rail(art, (30, 62), (66, 64), 5, 1)
        draw_rail(art, (66, 64), (88, 50), 3, 1)     # broken piece kicked upward
        draw_rail(art, (110, 74), (150, 71), 4, 1)   # right span dropped
        # lashings (one undone)
        draw_lashing(art, 40, 67, 51, 5)
        draw_lashing(art, 104, 88, 52, 5)
        for (px, py) in [(64, 64), (90, 54), (112, 74), (150, 72)]:
            for k in range(5):
                art.put(px + k, py + (1 if k % 2 else 0), WOOD[8])
                art.put(px + k, py + 2 + (k % 2), WOOD[2])
        # crack on left post
        for k in range(8):
            art.put(40 + (1 if k > 4 else 0), 62 + k, WOOD[1])
        moss_patch(art, 38, 95, 6, 2.6, 40, brightness=-0.04, leaves=6)
        for gx, gh, gs in [(24, 6, 45), (150, 6, 46), (188, 7, 47), (76, 5, 48)]:
            grass_tuft(art, gx, 101, gh, gs)
        small_stone(art, 122, 100, 5, 2.8, 49)
    else:  # rubble
        base_cy = 99
        # standing snapped post stub on the left, splintered top
        draw_post(art, 36, 72, 95, seed=61, width=4)
        for k in range(7):
            art.put(33 + k, 71 + (k * 2) % 3, WOOD[8] if k % 2 else WOOD[2])
        # collapsed fence panel: two posts leaning toward each other, rails sagging between
        draw_post(art, 68, 62, 96, seed=62, width=4, lean=1.05)
        draw_post(art, 152, 66, 97, seed=63, width=4, lean=-0.95)
        draw_rail(art, (90, 76), (109, 81), 4, 71)
        draw_rail(art, (109, 81), (133, 77), 4, 72)
        draw_rail(art, (77, 89), (110, 95), 4, 73)
        draw_rail(art, (110, 95), (146, 91), 4, 74)
        draw_lashing(art, 90, 74, 75, 4)
        draw_lashing(art, 133, 75, 76, 4)
        # loose planks & fragments on the ground
        draw_rail(art, (28, 98), (60, 93), 4, 77)
        draw_rail(art, (128, 98), (186, 91), 4, 78)
        draw_rail(art, (150, 93), (174, 85), 3, 79)
        rng = random.Random(515)
        for _ in range(16):
            sx = rng.randint(40, 180)
            sy = rng.randint(88, 100)
            art.put(sx, sy, WOOD[8] if rng.random() < 0.5 else WOOD[3])
        # footing stones
        for (cx, cy, rx, ry, sd) in [(20, 98, 6, 3.2, 81), (66, 100, 5, 2.8, 82),
                                     (156, 100, 5, 2.8, 83), (192, 96, 6, 3.2, 84)]:
            small_stone(art, cx, cy, rx, ry, sd)
        moss_patch(art, 35, 94, 6, 2.4, 85, brightness=-0.04, leaves=6)
        for gx, gh, gs in [(18, 6, 55), (94, 5, 56), (166, 6, 57), (198, 5, 58)]:
            grass_tuft(art, gx, 101, gh, gs)
        for fx, fy in [(48, 99), (140, 97)]:
            art.put(fx, fy, R["flower"][2])
            art.put(fx + 1, fy - 1, R["flower"][3])

    shadow = ground_shadow(W, H, 104, base_cy, 80, 8)
    finalize(art, shadow=shadow, outline=OUTLINE_COL, radius=1).save(PH / f"fence_{state}.png")


# ======================================================================= main ==
def main() -> None:
    make_extra_atlas()
    for side in ("left", "right"):
        for drop in (10, 20):
            make_cliff(side, drop)
    for kind in ("a", "b", "c"):
        make_tree(kind)
    make_ruin_arch()
    make_rock_wall()
    for state in ("base", "damaged", "rubble"):
        make_wood_shed(state)
        make_fence(state)
    make_ramps(ROOT)
    print("[forest-assets] generated extra atlas, 4 cliffs, 3 trees, ruin arch, rock wall, shed x3, fence x3, ramps")
    print("[forest-assets] out =", OUT)


if __name__ == "__main__":
    main()
