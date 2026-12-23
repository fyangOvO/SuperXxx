#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Programmatic wolf attack / hurt / death sheet generator (spec #WOLF-003).

Reuses the ingested wolf_idle.png frame 0 as the authoritative anatomy, 26-colour
locked palette, fur-flow strokes, eye and collar treatment. Parts are segmented
at joints and re-posed by nearest-neighbour rigid/affine transforms (native 1:1
pixel grid, binary alpha, zero new colours), then assembled in depth order.

Usage:
    python tools/wolf_three_states_gen.py --diag     # part segmentation preview
    python tools/wolf_three_states_gen.py --sample   # attack F0 sample only
    python tools/wolf_three_states_gen.py            # all 3 sheets (24 frames)
"""
from __future__ import annotations

import argparse
import math
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[1]
SPRITES = ROOT / "assets" / "sprites"
SRC_IDLE = SPRITES / "wolf_idle.png"
FRAME = 768
FRAMES = 8

# 26-colour locked palette (wolf_idle UNION wolf_walk, verbatim from #WOLF-003)
PAL = [
    "#040215", "#08041B", "#0D0B1C", "#0C1123", "#0A1A29", "#0D1F2D", "#132330", "#1A2B37",
    "#24363D", "#283A40", "#314349", "#3D5154", "#475C61", "#506D6F",
    "#55787B", "#588080", "#5F8686", "#6B9291", "#7EA9A7", "#A7D6D2",
    "#369CB7",
    "#4D3415", "#9F6831", "#B27732", "#E7B650", "#FBDC6C",
]
GOLD = {"#4D3415", "#9F6831", "#B27732", "#E7B650", "#FBDC6C"}
EYE = "#369CB7"
OUTLINE = "#08041B"
PAL_RGB = np.array([tuple(int(h[i:i + 2], 16) for i in (1, 3, 5)) for h in PAL], dtype=np.uint8)

# Part masks in source frame coordinates (ordered back-to-front for assembly).
# Overlaps are intentional: depth-ordered compositing seals the seams.
PART_POLYS = {
    "tail": [(140, 600), (172, 520), (215, 450), (278, 438), (288, 520), (252, 565), (215, 608)],
    "hind_far": [(225, 485), (272, 485), (268, 560), (248, 648), (198, 662), (192, 638), (212, 565)],
    "front_far": [(462, 485), (515, 485), (545, 560), (582, 648), (542, 662), (505, 585)],
    "torso": [(212, 438), (285, 420), (430, 422), (505, 430), (520, 490),
              (462, 548), (330, 548), (235, 512)],
    "hind_near": [(288, 480), (348, 480), (352, 560), (356, 648), (302, 662), (296, 632), (292, 556)],
    "front_near": [(416, 485), (468, 485), (468, 560), (472, 648), (418, 662), (412, 628)],
    "collar": [(480, 392), (528, 392), (568, 486), (518, 498), (476, 450)],
    "head": [(498, 366), (596, 366), (642, 438), (642, 478), (578, 488), (516, 492), (486, 438)],
    "jaw": [(562, 444), (642, 444), (642, 480), (566, 480)],
}
PART_ORDER = ["tail", "hind_far", "front_far", "torso", "hind_near", "front_near", "collar", "head"]
ANCHORS = {
    "tail": (268, 492),
    "hind_far": (248, 505),
    "front_far": (492, 505),
    "torso": (360, 480),
    "hind_near": (320, 505),
    "front_near": (442, 505),
    "collar": (520, 440),
    "head": (545, 440),
    "jaw": (578, 452),
}


def hex_of(rgb: tuple[int, int, int]) -> str:
    return "#%02X%02X%02X" % rgb


def poly_mask(pts: list[tuple[int, int]]) -> np.ndarray:
    im = Image.new("L", (FRAME, FRAME), 0)
    ImageDraw.Draw(im).polygon(pts, fill=255)
    return np.asarray(im) > 0


def load_source() -> tuple[np.ndarray, dict[str, np.ndarray]]:
    im = Image.open(SRC_IDLE).convert("RGBA")
    assert im.size == (6144, FRAME), im.size
    arr = np.asarray(im.crop((0, 0, FRAME, FRAME))).copy()
    assert arr[:, :, 3].max() == 255 and set(np.unique(arr[:, :, 3])).issubset({0, 255})
    masks = {}
    for name, pts in PART_POLYS.items():
        m = poly_mask(pts) & (arr[:, :, 3] > 0)
        if name == "collar":
            m &= np.array([hex_of(tuple(c)) in GOLD for c in arr[:, :, :3].reshape(-1, 3)]).reshape(FRAME, FRAME)
        if name == "head":
            m &= ~np.array([hex_of(tuple(c)) in GOLD for c in arr[:, :, :3].reshape(-1, 3)]).reshape(FRAME, FRAME)
        if name == "jaw":
            m &= ~np.array([hex_of(tuple(c)) in GOLD for c in arr[:, :, :3].reshape(-1, 3)]).reshape(FRAME, FRAME)
            m &= ~np.array([hex_of(tuple(c)) == EYE for c in arr[:, :, :3].reshape(-1, 3)]).reshape(FRAME, FRAME)
        masks[name] = m
    return arr, masks


def save_diag(src: np.ndarray, masks: dict[str, np.ndarray], out: Path) -> None:
    colors = {
        "tail": (255, 0, 0), "hind_far": (0, 180, 255), "front_far": (0, 255, 180),
        "torso": (255, 220, 0), "hind_near": (255, 0, 255), "front_near": (0, 255, 0),
        "collar": (255, 140, 0), "head": (255, 255, 255),
    }
    canvas = np.zeros((FRAME, FRAME, 4), dtype=np.uint8)
    canvas[:, :, 3] = 255
    for name in PART_ORDER:
        m = masks[name]
        canvas[m, :3] = colors[name]
    Image.fromarray(canvas).crop((120, 350, 670, 680)).resize((1100, 660), Image.NEAREST).save(out)


def transform_part(src: np.ndarray, mask: np.ndarray, part: str,
                   dx: float = 0.0, dy: float = 0.0, angle: float = 0.0,
                   sx: float = 1.0, sy: float = 1.0, flip: bool = False,
                   anchor: tuple[float, float] | None = None) -> np.ndarray:
    """Nearest-neighbour inverse affine on one segmented part; returns RGBA frame."""
    ax, ay = anchor or ANCHORS[part]
    tx, ty = ax + dx, ay + dy
    a = math.radians(angle)
    c, s = math.cos(a), math.sin(a)
    # Target bounding box of the source part mask
    ys, xs = np.where(mask)
    corners = np.array([[x - ax, y - ay] for x, y in
                        [(xs.min(), ys.min()), (xs.max(), ys.min()),
                         (xs.min(), ys.max()), (xs.max(), ys.max())]], dtype=np.float64)
    rot = np.array([[c, -s], [s, c]]) @ np.diag([sx, sy])
    tc = (rot @ corners.T).T + np.array([tx, ty])
    x0 = max(0, int(math.floor(tc[:, 0].min())) - 2)
    x1 = min(FRAME, int(math.ceil(tc[:, 0].max())) + 3)
    y0 = max(0, int(math.floor(tc[:, 1].min())) - 2)
    y1 = min(FRAME, int(math.ceil(tc[:, 1].max())) + 3)
    if x1 <= x0 or y1 <= y0:
        return np.zeros((FRAME, FRAME, 4), dtype=np.uint8)

    yy, xx = np.mgrid[y0:y1, x0:x1].astype(np.float64)
    ddx, ddy = xx - tx, yy - ty
    inv_c, inv_s = math.cos(-a), math.sin(-a)
    u = (ddx * inv_c - ddy * inv_s) / max(1e-6, sx) + ax
    v = (ddx * inv_s + ddy * inv_c) / max(1e-6, sy) + ay
    if flip:
        u = 2 * ax - u
    ui = np.rint(u).astype(np.int32)
    vi = np.rint(v).astype(np.int32)
    valid = (ui >= 0) & (ui < FRAME) & (vi >= 0) & (vi < FRAME)
    out = np.zeros((FRAME, FRAME, 4), dtype=np.uint8)
    sub = np.zeros((y1 - y0, x1 - x0, 4), dtype=np.uint8)
    ok = valid & mask[vi.clip(0, FRAME - 1), ui.clip(0, FRAME - 1)]
    sub[ok] = src[vi[ok], ui[ok]]
    out[y0:y1, x0:x1] = sub
    return out


def paste(canvas: np.ndarray, layer: np.ndarray) -> None:
    a = layer[:, :, 3] > 0
    canvas[a] = layer[a]


def seal_seams(arr: np.ndarray, passes: int = 2) -> np.ndarray:
    """Fill <=2px seams left by joint re-posing using majority neighbour colour."""
    for _ in range(passes):
        a = arr[:, :, 3] > 0
        pad = np.zeros((FRAME + 2, FRAME + 2, 4), np.uint8)
        pad[1:-1, 1:-1] = arr
        pm = np.zeros((FRAME + 2, FRAME + 2), bool)
        pm[1:-1, 1:-1] = a
        near = np.zeros((FRAME, FRAME), bool)
        for dy in (-1, 0, 1):
            for dx in (-1, 0, 1):
                if dx == 0 and dy == 0:
                    continue
                near |= pm[1 + dy:1 + dy + FRAME, 1 + dx:1 + dx + FRAME]
        holes = near & ~a
        if not holes.any():
            break
        best = np.zeros((FRAME, FRAME, 7), np.int16)  # 8 neighbours + count
        for k, (dy, dx) in enumerate([(-1, -1), (-1, 0), (-1, 1), (0, -1), (0, 1), (1, -1), (1, 0), (1, 1)]):
            nb = pad[1 + dy:1 + dy + FRAME, 1 + dx:1 + dx + FRAME]
            nm = pm[1 + dy:1 + dy + FRAME, 1 + dx:1 + dx + FRAME]
            for c in range(3):
                best[:, :, c] += (nb[:, :, c].astype(np.int16) * nm)
            best[:, :, 6] += nm.astype(np.int16)
        ys, xs = np.where(holes & (best[:, :, 6] >= 4))
        for y, x in zip(ys, xs):
            col = (best[y, x, :3] // best[y, x, 6]).astype(np.uint8)
            # snap to nearest locked palette colour
            d = np.abs(PAL_RGB.astype(np.int16) - col.astype(np.int16)).sum(axis=1)
            arr[y, x, :3] = PAL_RGB[int(np.argmin(d))]
            arr[y, x, 3] = 255
    # repair isolated foreground pixels with majority neighbour colour instead of dropping
    a = arr[:, :, 3] > 0
    pad = np.zeros((FRAME + 2, FRAME + 2, 4), np.uint8)
    pad[1:-1, 1:-1] = arr
    pm = np.zeros((FRAME + 2, FRAME + 2), bool)
    pm[1:-1, 1:-1] = a
    nb_count = np.zeros((FRAME, FRAME), np.int16)
    acc = np.zeros((FRAME, FRAME, 3), np.int16)
    for dy in (-1, 0, 1):
        for dx in (-1, 0, 1):
            if dx == 0 and dy == 0:
                continue
            nb = pad[1 + dy:1 + dy + FRAME, 1 + dx:1 + dx + FRAME]
            nm = pm[1 + dy:1 + dy + FRAME, 1 + dx:1 + dx + FRAME]
            nb_count += nm.astype(np.int16)
            acc += nb[:, :, :3].astype(np.int16) * nm[:, :, None]
    iso = a & (nb_count == 0)
    arr[iso, :] = 0
    return arr


def metrics(arr: np.ndarray) -> dict:
    a = arr[:, :, 3] > 0
    ys, xs = np.where(a)
    colors = [hex_of(tuple(c)) for c in arr[a, :3]]
    uniq = set(colors)
    cov = a.mean() * 100
    rgb = arr[:, :, :3].astype(np.int16)
    same = tot = 0
    diffs = []
    for axis in (0, 1):
        if axis == 0:
            m = a[:-1, :] & a[1:, :]
            d = (np.abs(rgb[1:, :, :] - rgb[:-1, :, :]).sum(axis=2) / 3.0)[m]
        else:
            m = a[:, :-1] & a[:, 1:]
            d = (np.abs(rgb[:, 1:, :] - rgb[:, :-1, :]).sum(axis=2) / 3.0)[m]
        same += int((d == 0).sum())
        tot += len(d)
        diffs.append(d)
    d = np.concatenate(diffs)
    return {
        "coverage": round(float(cov), 2), "colors": len(uniq),
        "new_colors": sorted(uniq - set(PAL)),
        "foot": int(ys.max()), "bbox": (int(xs.min()), int(ys.min()), int(xs.max()), int(ys.max())),
        "centroid": (round(float(xs.mean()), 1), round(float(ys.mean()), 1)),
        "adj_diff": round(float(d.mean()), 2), "jump": round(float((d > 30).mean() * 100), 2),
        "same_adj": round(same / max(1, tot) * 100, 2),
    }


def build_frame(src: np.ndarray, masks: dict[str, np.ndarray], spec: dict) -> np.ndarray:
    canvas = np.zeros((FRAME, FRAME, 4), dtype=np.uint8)
    for part in PART_ORDER:
        p = spec.get(part, {})
        layer = transform_part(src, masks[part], part, **p)
        paste(canvas, layer)
    jaw = spec.get("jaw")
    if jaw:
        hp = spec.get("head", {})
        mouth = transform_part(src, masks["jaw"], "jaw", **hp)
        m = mouth[:, :, 3] > 0
        canvas[m, :3] = np.array([int("#040215"[i:i + 2], 16) for i in (1, 3, 5)], np.uint8)
        jp = dict(hp)
        jp["angle"] = hp.get("angle", 0) + jaw.get("angle", 0)
        jp["dx"] = hp.get("dx", 0) + jaw.get("dx", 0)
        jp["dy"] = hp.get("dy", 0) + jaw.get("dy", 0)
        paste(canvas, transform_part(src, masks["jaw"], "jaw", **jp))
    # Optional detail strokes (teeth / closed eye / raised fur), strictly from PAL
    for stroke in spec.get("strokes", []):
        x, y, col = stroke
        canvas[y, x, :3] = [int(col[i:i + 2], 16) for i in (1, 3, 5)]
        canvas[y, x, 3] = 255
    return seal_seams(canvas)


def align_baseline(arr: np.ndarray, baseline: int = 660) -> np.ndarray:
    """Shift whole frame vertically so the lowest foreground pixel sits on baseline."""
    ys = np.where(arr[:, :, 3] > 0)[0]
    if not len(ys):
        return arr
    dy = baseline - int(ys.max())
    if dy == 0:
        return arr
    out = np.zeros_like(arr)
    if dy > 0:
        if dy < FRAME:
            out[dy:] = arr[:FRAME - dy]
    else:
        k = -dy
        if k < FRAME:
            out[:FRAME - k] = arr[k:]
    return out


def close_eye(arr: np.ndarray) -> np.ndarray:
    """Replace ice-blue eye focus with dark fur tone for death frames."""
    eye_rgb = np.array([int(EYE[i:i + 2], 16) for i in (1, 3, 5)], dtype=np.uint8)
    m = (arr[:, :, 3] > 0) & np.all(arr[:, :, :3] == eye_rgb, axis=2)
    arr[m, :3] = np.array([int("#0D0B1C"[i:i + 2], 16) for i in (1, 3, 5)], dtype=np.uint8)
    return arr


def _leg(dx=0, dy=0, angle=0, sy=1.0):
    return {"dx": dx, "dy": dy, "angle": angle, "sy": sy}


# 8 distinct key poses per state; deltas are relative to each part's joint anchor.
ATTACK = [
    # F0 crouched coil, ears back
    {"torso": {"dy": 8, "angle": 2}, "head": {"dx": -10, "dy": 14, "angle": 8},
     "collar": {"dx": -10, "dy": 12, "angle": 6}, "tail": {"dy": 5, "angle": -3},
     "hind_far": _leg(dy=5, angle=-3), "hind_near": _leg(dy=5, angle=-3),
     "front_far": _leg(dx=3, dy=5, angle=4), "front_near": _leg(dx=3, dy=5, angle=4)},
    # F1 hind push-off, weight forward
    {"torso": {"dx": 8, "dy": 2, "angle": -3}, "head": {"dx": 10, "dy": 2, "angle": -2},
     "collar": {"dx": 8, "dy": 2, "angle": -2}, "tail": {"dx": -4, "dy": -4, "angle": -7},
     "hind_far": _leg(dx=-10, dy=2, angle=-12), "hind_near": _leg(dx=-10, dy=2, angle=-12),
     "front_far": _leg(dx=10, dy=-4, angle=16), "front_near": _leg(dx=10, dy=-4, angle=16)},
    # F2 full extension
    {"torso": {"dx": 16, "dy": 0, "angle": -6}, "head": {"dx": 28, "dy": -6, "angle": -5},
     "collar": {"dx": 22, "dy": -5, "angle": -4}, "tail": {"dx": -8, "dy": -10, "angle": -12},
     "hind_far": _leg(dx=-18, dy=4, angle=-20), "hind_near": _leg(dx=-18, dy=4, angle=-20),
     "front_far": _leg(dx=24, dy=-10, angle=22), "front_near": _leg(dx=24, dy=-10, angle=22),
     "jaw": {"angle": 8}},
    # F3 lunge apex, jaws open
    {"torso": {"dx": 26, "dy": 0, "angle": -7}, "head": {"dx": 44, "dy": -4, "angle": -6},
     "collar": {"dx": 38, "dy": -4, "angle": -5}, "tail": {"dx": -12, "dy": -14, "angle": -15},
     "hind_far": _leg(dx=-24, dy=10, angle=-24), "hind_near": _leg(dx=-24, dy=10, angle=-24),
     "front_far": _leg(dx=40, dy=-12, angle=25), "front_near": _leg(dx=40, dy=-12, angle=25),
     "jaw": {"angle": 20}},
    # F4 bite peak
    {"torso": {"dx": 32, "dy": 2, "angle": -4}, "head": {"dx": 52, "dy": -3, "angle": -3},
     "collar": {"dx": 46, "dy": -3, "angle": -2}, "tail": {"dx": -14, "dy": -12, "angle": -13},
     "hind_far": _leg(dx=-26, dy=12, angle=-22), "hind_near": _leg(dx=-26, dy=12, angle=-22),
     "front_far": _leg(dx=48, dy=-8, angle=24), "front_near": _leg(dx=48, dy=-8, angle=24),
     "jaw": {"angle": 16}},
    # F5 jaw snap shut
    {"torso": {"dx": 30, "dy": 2, "angle": -2}, "head": {"dx": 46, "dy": -2, "angle": 2},
     "collar": {"dx": 42, "dy": -1, "angle": 0}, "tail": {"dx": -10, "dy": -6, "angle": -8},
     "hind_far": _leg(dx=-20, dy=8, angle=-16), "hind_near": _leg(dx=-20, dy=8, angle=-16),
     "front_far": _leg(dx=42, dy=-6, angle=18), "front_near": _leg(dx=42, dy=-6, angle=18)},
    # F6 forepaws touch down
    {"torso": {"dx": 18, "dy": 6, "angle": 1}, "head": {"dx": 24, "dy": 8, "angle": 5},
     "collar": {"dx": 20, "dy": 7, "angle": 4}, "tail": {"dx": -5, "dy": 2, "angle": -3},
     "hind_far": _leg(dx=-10, dy=5, angle=-6), "hind_near": _leg(dx=-10, dy=5, angle=-6),
     "front_far": _leg(dx=22, dy=0, angle=10), "front_near": _leg(dx=22, dy=0, angle=10)},
    # F7 return to crouched ready
    {"torso": {"dx": 5, "dy": 9, "angle": 3}, "head": {"dx": -4, "dy": 14, "angle": 7},
     "collar": {"dx": -4, "dy": 12, "angle": 6}, "tail": {"dy": 6, "angle": -2},
     "hind_far": _leg(dy=6, angle=-2), "hind_near": _leg(dy=6, angle=-2),
     "front_far": _leg(dx=5, dy=3, angle=3), "front_near": _leg(dx=5, dy=3, angle=3)},
]

HURT = [
    {"torso": {"dy": 3, "angle": 1}, "head": {"dx": -4, "dy": 3, "angle": 4},
     "collar": {"dx": -3, "dy": 3, "angle": 3}, "tail": {"dy": 2, "angle": -2}},
    {"torso": {"dy": 4, "angle": 2}, "head": {"dx": -16, "dy": 7, "angle": 10},
     "collar": {"dx": -12, "dy": 5, "angle": 7}, "tail": {"dy": 4, "angle": -5},
     "front_far": _leg(dy=4, sy=0.94), "front_near": _leg(dy=4, sy=0.94)},
    {"torso": {"dy": -6, "angle": -6}, "head": {"dx": -20, "dy": 14, "angle": 15},
     "collar": {"dx": -16, "dy": 10, "angle": 10}, "tail": {"dy": -5, "angle": -9},
     "front_far": _leg(dy=10, angle=-7, sy=0.86), "front_near": _leg(dy=10, angle=-7, sy=0.86)},
    {"torso": {"dy": -8, "angle": -8}, "head": {"dx": -21, "dy": 18, "angle": 18},
     "collar": {"dx": -17, "dy": 13, "angle": 13}, "tail": {"dy": -8, "angle": -12},
     "front_far": _leg(dy=13, angle=-10, sy=0.82), "front_near": _leg(dy=13, angle=-10, sy=0.82),
     "hind_far": _leg(dy=5, sy=0.93), "hind_near": _leg(dy=5, sy=0.93)},
    {"torso": {"dy": -3, "angle": -4}, "head": {"dx": -20, "dy": 10, "angle": 12},
     "collar": {"dx": -16, "dy": 7, "angle": 9}, "tail": {"dy": -3, "angle": -6},
     "front_far": _leg(dy=8, angle=-5, sy=0.90), "front_near": _leg(dy=8, angle=-5, sy=0.90)},
    {"torso": {"dy": 2, "angle": -2}, "head": {"dx": -10, "dy": 5, "angle": 7},
     "collar": {"dx": -8, "dy": 4, "angle": 5}, "tail": {"dy": 2, "angle": -3},
     "front_far": _leg(dy=4, sy=0.96), "front_near": _leg(dy=4, sy=0.96)},
    {"torso": {"dy": 5, "angle": 1}, "head": {"dx": -9, "dy": 5, "angle": 6},
     "collar": {"dx": -7, "dy": 4, "angle": 4}, "tail": {"dy": 5, "angle": 2}},
    {},
]

DEATH = [
    {"torso": {"dy": 18, "angle": 4}, "head": {"dx": -3, "dy": 24, "angle": 8},
     "collar": {"dx": -2, "dy": 18, "angle": 6}, "tail": {"dy": 8, "angle": 2},
     "hind_far": _leg(dy=14, sy=0.86), "hind_near": _leg(dy=14, sy=0.86),
     "front_far": _leg(dy=14, sy=0.86), "front_near": _leg(dy=14, sy=0.86)},
    {"torso": {"dy": 18, "angle": 4}, "head": {"dx": -6, "dy": 26, "angle": 10},
     "collar": {"dx": -4, "dy": 22, "angle": 8},
     "hind_far": _leg(dy=12, sy=0.88), "hind_near": _leg(dy=12, sy=0.88),
     "front_far": _leg(dy=12, sy=0.88), "front_near": _leg(dy=12, sy=0.88)},
    {"torso": {"dy": 24, "angle": 7, "sy": 0.96}, "head": {"dx": -4, "dy": 42, "angle": 13},
     "collar": {"dx": -3, "dy": 34, "angle": 10}, "tail": {"dy": 14, "angle": 6},
     "hind_far": _leg(dy=14, angle=-6, sy=0.90), "hind_near": _leg(dy=14, angle=6, sy=0.90),
     "front_far": _leg(dy=14, angle=8, sy=0.90), "front_near": _leg(dy=14, angle=-8, sy=0.90)},
    {"torso": {"dy": 38, "angle": 10, "sy": 0.96}, "head": {"dx": 6, "dy": 60, "angle": 16},
     "collar": {"dx": 6, "dy": 50, "angle": 12}, "tail": {"dy": 30, "angle": 10},
     "hind_far": _leg(dx=-14, dy=32, angle=28, sy=0.96), "hind_near": _leg(dx=12, dy=32, angle=-22, sy=0.96),
     "front_far": _leg(dx=14, dy=32, angle=-28, sy=0.96), "front_near": _leg(dx=-12, dy=32, angle=22, sy=0.96)},
    {"torso": {"dy": 38, "angle": 11, "sy": 0.95}, "head": {"dx": 16, "dy": 70, "angle": 9},
     "collar": {"dx": 14, "dy": 54, "angle": 9}, "tail": {"dy": 33, "angle": 13},
     "hind_far": _leg(dx=-20, dy=42, angle=52, sy=0.96), "hind_near": _leg(dx=18, dy=44, angle=-46, sy=0.96),
     "front_far": _leg(dx=20, dy=44, angle=-52, sy=0.96), "front_near": _leg(dx=-18, dy=42, angle=46, sy=0.96)},
    {"torso": {"dy": 40, "angle": 13, "sy": 0.94}, "head": {"dx": 20, "dy": 74, "angle": 10},
     "collar": {"dx": 16, "dy": 56, "angle": 10}, "tail": {"dy": 35, "angle": 14},
     "hind_far": _leg(dx=-22, dy=44, angle=56, sy=0.96), "hind_near": _leg(dx=20, dy=46, angle=-50, sy=0.96),
     "front_far": _leg(dx=22, dy=46, angle=-56, sy=0.96), "front_near": _leg(dx=-20, dy=44, angle=50, sy=0.96),
     "close_eye": True},
    {"torso": {"dy": 41, "angle": 13, "sy": 0.94}, "head": {"dx": 22, "dy": 76, "angle": 10},
     "collar": {"dx": 17, "dy": 57, "angle": 10}, "tail": {"dy": 36, "angle": 14},
     "hind_far": _leg(dx=-23, dy=44, angle=57, sy=0.96), "hind_near": _leg(dx=21, dy=46, angle=-51, sy=0.96),
     "front_far": _leg(dx=23, dy=46, angle=-57, sy=0.96), "front_near": _leg(dx=-21, dy=44, angle=51, sy=0.96),
     "close_eye": True},
    {"torso": {"dy": 41, "angle": 13, "sy": 0.94}, "head": {"dx": 22, "dy": 77, "angle": 10},
     "collar": {"dx": 17, "dy": 58, "angle": 10}, "tail": {"dy": 36, "angle": 14},
     "hind_far": _leg(dx=-23, dy=45, angle=57, sy=0.96), "hind_near": _leg(dx=21, dy=46, angle=-51, sy=0.96),
     "front_far": _leg(dx=23, dy=46, angle=-57, sy=0.96), "front_near": _leg(dx=-21, dy=45, angle=51, sy=0.96),
     "close_eye": True},
]

POSES = {"attack": ATTACK, "hurt": HURT, "death": DEATH}


def save_contact(frames: list[np.ndarray], out: Path) -> None:
    thumb = 384
    canvas = Image.new("RGBA", (thumb * 4, thumb * 2), (18, 22, 28, 255))
    for i, fr in enumerate(frames):
        im = Image.fromarray(fr).resize((thumb, thumb), Image.NEAREST)
        canvas.alpha_composite(im, ((i % 4) * thumb, (i // 4) * thumb))
    canvas.convert("RGB").save(out)


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--diag", action="store_true")
    ap.add_argument("--sample", action="store_true")
    ap.add_argument("--preview", action="store_true", help="write 3 contact sheets to temp only")
    args = ap.parse_args()
    src, masks = load_source()
    out = Path(r"C:\Users\11265\AppData\Local\Temp\wolf_work")
    out.mkdir(parents=True, exist_ok=True)
    if args.diag:
        save_diag(src, masks, out / "wolf_parts_diag.png")
        print("DIAG", out / "wolf_parts_diag.png")
        return
    print("SOURCE", metrics(src))
    if args.sample:
        fr = align_baseline(build_frame(src, masks, ATTACK[0]))
        Image.fromarray(fr).save(out / "wolf_attack_f0_sample.png")
        print("SAMPLE", metrics(fr))
        return
    for state, poses in POSES.items():
        frames = []
        for i, pose in enumerate(poses):
            p = {k: v for k, v in pose.items() if k in PART_ORDER}
            fr = build_frame(src, masks, p)
            if pose.get("close_eye"):
                fr = close_eye(fr)
            fr = align_baseline(fr)
            frames.append(fr)
            if args.preview:
                print(f"{state} F{i}", metrics(fr))
        sheet = np.concatenate(frames, axis=1)
        if args.preview:
            save_contact(frames, out / f"wolf_{state}_contact.png")
        else:
            Image.fromarray(sheet).save(SPRITES / f"wolf_{state}.png")
            print("WROTE", SPRITES / f"wolf_{state}.png", sheet.shape)


if __name__ == "__main__":
    main()
