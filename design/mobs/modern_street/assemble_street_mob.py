#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""街道 1.1 小怪四動作 512² 橫排精靈表組裝（僅輸出至 assembled/，不覆蓋 assets/sprites/）。

沿用 flower/vine 同構管線：
  RD Flow 64 64² 原生候選 → 裁 alpha bbox 等比縮至 42×46@64 並底對齊居中 → 2× 到 128² 工作網格
  → 單一連續可逆二維位移場（基線錨定、無重疊補丁、無逐幀重置中）派生逐幀
  → 15 色鎖定色票最近色吸附 → 4× NEAREST 到 512² → 基線對齊 y=440 → 橫排輸出

attack 三段式大幅度運動場（與 flower/vine 同構）：
  F0–F1 蓄力下壓後縮 → F2–F4 猛然前撲炸開 → F5–F6 過衝回彈 → F7 回穩

用法：
  ".../.venv/Scripts/python.exe" assemble_street_mob.py --mob barricade_bruiser \
      --picks idle=21000,attack=21100,hurt=21200,dead=21300
"""

from __future__ import annotations

import argparse
import json
import math
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFont

ROOT = Path("D:/超級混亂")
HERE = ROOT / "design/mobs/modern_street"
SPRITES = ROOT / "assets/sprites"

WORK = 128
FRAME = 512
BASELINE = 440
Y_BASE = BASELINE // 4  # 110 @128
FRAME_COUNTS = {"idle": 8, "attack": 8, "hurt": 8, "death": 8}
ACTION_TO_FILE = {"idle": "idle", "attack": "attack", "hurt": "hurt", "death": "dead"}
DEFAULT_SEEDS = {
    "barricade_bruiser": {"idle": 21000, "attack": 21101, "hurt": 21201, "dead": 21301},
    "rooftop_thrower": {"idle": 22000, "attack": 22100, "hurt": 22200, "dead": 22303},
}
PALETTE_HEX = [
    "#0C101C", "#17212B", "#24323C", "#34434B", "#4A5C66", "#52624E",
    "#4D8280", "#A5D7D8", "#1C2A36", "#3A2E2C", "#5C4438", "#A9654E",
    "#B79A60", "#E0A458", "#DCE4E6",
]
PALETTE_RGB = np.array([tuple(int(h[i:i + 2], 16) for i in (1, 3, 5)) for h in PALETTE_HEX], dtype=np.int32)
BAYER4 = np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]], dtype=np.float32)
BG = (18, 30, 41)

# 每幀 (ext, fwd, spread, twist)
ATTACK_PARAMS = [
    (+0.22, +0.22, +0.22, -0.9),
    (-0.90, -0.90, -0.90, +0.9),
    (+0.40, +0.45, +0.45, -0.9),
    (+0.95, +0.72, +0.85, +0.8),
    (+0.35, +0.40, +0.42, -0.8),
    (+0.90, +0.68, +0.82, +0.8),
    (+0.55, +0.55, +0.55, -0.8),
    (0.00, 0.00, 0.00, 0.0),
]
## 街道人形小怪算力：現役 attack 關鍵姿态已偏前傾，需比 flower 更強的運動場增益才能拉開幀間幅度
ATTACK_GAIN = 1.35
## 街道人形拿盾/投擲物體偏右，固定錨點左移 24px 預留右側前撲空間（四動作一致，非逐幀置中）
ANCHOR_X_SHIFT = -24
HURT_PARAMS = [
    (0.00, 0.00, 0.00, 0.0),
    (-0.95, -0.85, -0.95, +0.8),
    (-0.70, -0.65, -0.75, -0.7),
    (-0.25, -0.20, -0.30, +0.5),
    (+0.20, +0.15, +0.20, -0.4),
    (-0.12, -0.10, -0.12, +0.2),
    (+0.06, +0.05, +0.06, 0.0),
    (+0.04, +0.03, +0.04, -0.12),
]


def snap_palette(arr: np.ndarray) -> tuple[np.ndarray, int]:
    """將不透明像素吸附到 15 色鎖定色票，回傳 (陣列, 被吸附像素數)。"""
    out = arr.copy()
    opaque = out[:, :, 3] > 0
    rgb = out[:, :, :3].astype(np.int32)
    flat = rgb[opaque]
    if len(flat) == 0:
        return out, 0
    # (N,1,3) - (1,15,3) -> (N,15)，用 int32 避免 int16 平方和溢位
    d = ((flat[:, None, :] - PALETTE_RGB[None, :, :]) ** 2).sum(axis=2)
    idx = d.argmin(axis=1)
    snapped = int((d[np.arange(len(flat)), idx] > 0).sum())
    out[:, :, :3][opaque] = PALETTE_RGB[idx].astype(np.uint8)
    return out, snapped


def load_key(mob: str, action: str, seed: int, out_suffix: str = "_v1") -> np.ndarray:
    """64² 原生候選 → 裁 bbox 等比縮至最多 42×46@64 → 水平居中、底邊 y=55@64 → 2× 到 128²。"""
    folder = f"{action}{out_suffix}"
    src = next((HERE / mob / "candidates_rdflow" / folder).glob(f"*-{seed}.png"))
    im = Image.open(src).convert("RGBA")
    bb = im.getchannel("A").getbbox()
    assert bb is not None, f"empty alpha in {src}"
    crop = im.crop(bb)
    scale = min(42 / crop.width, 46 / crop.height)
    crop = crop.resize((max(1, round(crop.width * scale)), max(1, round(crop.height * scale))), Image.NEAREST)
    small = Image.new("RGBA", (64, 64), (0, 0, 0, 0))
    small.paste(crop, ((64 - crop.width) // 2, 55 - crop.height))
    arr = np.asarray(small.resize((WORK, WORK), Image.NEAREST)).copy()
    assert set(np.unique(arr[:, :, 3])).issubset({0, 255}), f"non-binary alpha in {src}"
    arr, _ = snap_palette(arr)
    return arr


def warp(key: np.ndarray, *, ext: float = 0.0, fwd: float = 0.0, spread: float = 0.0,
         twist: float = 0.0, collapse: float = 0.0) -> np.ndarray:
    """單一連續可逆二維位移場（dest→source 採樣），無重疊補丁、無撕裂細縫、無逐幀重置中。"""
    yy, xx = np.mgrid[0:WORK, 0:WORK].astype(np.float32)
    h = np.clip((Y_BASE - yy) / 84.0, 0.0, 1.35)
    env = np.clip((104.0 - yy) / 16.0, 0.0, 1.0)
    w = np.clip((104.0 - yy) / 44.0, 0.0, 1.0) * env
    cx_h, cy_h = 64.0, 64.0
    rx = np.clip((xx - cx_h) / 30.0, -1.25, 1.25)
    ry = np.clip((yy - cy_h) / 30.0, -1.25, 1.25)

    dy = -12.0 * ext * h * env
    dx = 7.0 * fwd * h * env + 1.5 * fwd * w
    dx += 12.0 * spread * w * rx
    dy += 8.5 * spread * w * ry

    tw = np.clip((Y_BASE - yy - 24.0) / 44.0, 0.0, 1.0) * env
    dx_side = np.clip((xx - cx_h) / 22.0, -1.0, 1.0)
    dy += 3.5 * twist * tw * dx_side

    dy += 22.0 * collapse * h * env
    dx += 6.0 * collapse * w * rx

    sx = np.clip(np.rint(xx - dx).astype(np.int32), 0, WORK - 1)
    sy = np.clip(np.rint(yy - dy).astype(np.int32), 0, WORK - 1)
    return key[sy, sx]


def fade_dither(arr: np.ndarray, keep: float) -> np.ndarray:
    out = arr.copy()
    threshold = (BAYER4 + 0.5) / 16.0
    row = np.arange(WORK)[:, None]
    yy = row % 4
    xx = np.arange(WORK)[None, :] % 4
    drop = (threshold[yy, xx] >= keep) & (out[:, :, 3] > 0) & (row < Y_BASE - 1)
    out[drop] = 0
    return out


def frame_for(action: str, key: np.ndarray, i: int) -> np.ndarray:
    if action == "attack":
        ext, fwd, spread, tw = ATTACK_PARAMS[i]
        return warp(key, ext=ext * ATTACK_GAIN, fwd=fwd * ATTACK_GAIN,
                    spread=spread * ATTACK_GAIN, twist=tw * ATTACK_GAIN)
    if action == "idle":
        ang = 2 * np.pi * i / FRAME_COUNTS["idle"]
        return warp(key, ext=0.22 * math.sin(ang), spread=0.14 * math.sin(ang), twist=0.3 * math.cos(ang))
    if action == "hurt":
        ext, fwd, spread, tw = HURT_PARAMS[i]
        return warp(key, ext=ext, fwd=fwd, spread=spread, twist=tw)
    # death
    collapse = [0.00, 0.14, 0.30, 0.44, 0.50, 0.52, 0.54, 0.55][i]
    spread = [0.00, 0.15, 0.30, 0.45, 0.50, 0.52, 0.54, 0.55][i]
    arr = warp(key, collapse=collapse, spread=spread, ext=-0.10 * collapse)
    keep = [1.0, 1.0, 1.0, 1.0, 0.68, 0.42, 0.20, 0.08][i]
    return fade_dither(arr, keep) if keep < 1.0 else arr


def calc_anchor(key: np.ndarray) -> tuple[int, int]:
    im = Image.fromarray(key, "RGBA").resize((FRAME, FRAME), Image.NEAREST)
    a = np.asarray(im)
    ys, xs = np.where(a[:, :, 3] > 0)
    dy = int(BASELINE - ys.max())
    dx = int(FRAME // 2 - (xs.min() + xs.max() + 1) / 2) + ANCHOR_X_SHIFT
    return dx, dy


def to_game_frame(arr: np.ndarray, anchor: tuple[int, int]) -> Image.Image:
    im = Image.fromarray(arr, "RGBA").resize((FRAME, FRAME), Image.NEAREST)
    a = np.asarray(im)
    dx, dy = anchor
    out = np.zeros_like(a)
    ty0, ty1 = max(0, dy), min(FRAME, FRAME + dy)
    tx0, tx1 = max(0, dx), min(FRAME, FRAME + dx)
    out[ty0:ty1, tx0:tx1] = a[ty0 - dy:ty1 - dy, tx0 - dx:tx1 - dx]
    return Image.fromarray(out, "RGBA")


def font(size: int):
    p = "C:/Windows/Fonts/arial.ttf"
    return ImageFont.truetype(p, size) if Path(p).exists() else ImageFont.load_default()


def bbox_of(im: Image.Image) -> tuple[int, int, int, int] | None:
    a = np.asarray(im)[:, :, 3]
    ys, xs = np.where(a > 0)
    return (int(xs.min()), int(ys.min()), int(xs.max()), int(ys.max())) if len(xs) else None


def fit(im: Image.Image, size: tuple[int, int]) -> Image.Image:
    a = np.asarray(im.convert("RGBA"))[:, :, 3]
    ys, xs = np.where(a > 0)
    if len(xs) == 0:
        return Image.new("RGBA", size, (0, 0, 0, 0))
    c = im.crop((int(xs.min()), int(ys.min()), int(xs.max()) + 1, int(ys.max()) + 1))
    s = min((size[0] - 8) / c.width, (size[1] - 8) / c.height)
    c = c.resize((max(1, round(c.width * s)), max(1, round(c.height * s))), Image.NEAREST)
    out = Image.new("RGBA", size, (0, 0, 0, 0))
    out.alpha_composite(c, ((size[0] - c.width) // 2, (size[1] - c.height) // 2))
    return out


def draw_strip(canvas: Image.Image, label: str, frames: list[Image.Image],
               x: int, y: int, cell: int, f) -> None:
    d = ImageDraw.Draw(canvas)
    d.text((x + 4, y - 20), label, fill=(225, 236, 240), font=f)
    for i in range(8):
        cx = x + i * cell
        d.rectangle([cx, y, cx + cell - 2, y + cell - 2], outline=(48, 70, 86), width=1)
        canvas.alpha_composite(fit(frames[i], (cell - 2, cell - 2)), (cx + 1, y + 1))
        d.text((cx + 4, y + cell - 18), f"F{i}", fill=(180, 200, 212), font=font(12))


def measure(frames: list[Image.Image]) -> dict:
    arrs = [np.asarray(fr) for fr in frames]
    masks = [a[:, :, 3] > 0 for a in arrs]
    diffs = [round(float((a ^ b).mean()) * 100, 2) for a, b in zip(masks, masks[1:])]
    boxes = [bbox_of(fr) for fr in frames]
    bottoms = [b[3] for b in boxes]
    allc = np.concatenate([a[a[:, :, 3] > 0, :3] for a in arrs], axis=0)
    colours = len({tuple(c) for c in allc.reshape(-1, 3)})
    dup_adj = sum(1 for a, b in zip(masks, masks[1:]) if np.array_equal(a, b))
    return {
        "adjacent_mask_diff_pct": diffs,
        "mean_diff_pct": round(sum(diffs) / len(diffs), 2),
        "max_diff_pct": max(diffs),
        "bbox_x": [min(b[0] for b in boxes), max(b[2] for b in boxes)],
        "bbox_y": [min(b[1] for b in boxes), max(b[3] for b in boxes)],
        "bottom_y_min": min(bottoms), "bottom_y_max": max(bottoms),
        "baseline_float_px": max(abs(y - BASELINE) for y in bottoms),
        "pixel_counts": [int(m.sum()) for m in masks],
        "colours": colours,
        "adjacent_duplicate_frames": dup_adj,
        "per_frame_bbox": [list(b) for b in boxes],
    }


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--mob", required=True, choices=sorted(DEFAULT_SEEDS))
    ap.add_argument("--picks", default="", help="idle=21000,attack=21100,hurt=21200,dead=21300")
    ap.add_argument("--out-suffix", default="_v1")
    args = ap.parse_args()
    mob = args.mob
    picks = dict(DEFAULT_SEEDS[mob])
    if args.picks:
        for kv in args.picks.split(","):
            k, v = kv.split("=")
            picks[k] = int(v)

    out = HERE / mob / "assembled"
    out.mkdir(parents=True, exist_ok=True)
    all_frames, qa, manifest = {}, {}, []
    for action, n in FRAME_COUNTS.items():
        cand_action = ACTION_TO_FILE[action]
        key = load_key(mob, cand_action, picks[cand_action], args.out_suffix)
        anchor = calc_anchor(key)
        frames = [to_game_frame(frame_for(action, key, i), anchor) for i in range(n)]
        all_frames[action] = frames
        sheet = Image.new("RGBA", (FRAME * n, FRAME), (0, 0, 0, 0))
        for i, fr in enumerate(frames):
            sheet.alpha_composite(fr, (i * FRAME, 0))
        sheet.save(out / f"{mob}_{action}.png")
        arr = np.asarray(sheet)
        m = measure(frames)
        m.update({
            "size": list(sheet.size), "frames": n,
            "alpha_values": sorted(int(x) for x in np.unique(arr[:, :, 3])),
            "baseline_y": BASELINE,
            "source": f"RD Flow 64 (local) / {cand_action}{args.out_suffix} seed {picks[cand_action]} / 15-colour locked",
        })
        qa[action] = m
        manifest.append({
            "file": f"{mob}_{action}.png", "action": action, "frames": n,
            "source": f"RD Flow 64 (local), {cand_action}{args.out_suffix} seed {picks[cand_action]}, 15-colour locked",
            "proposed_sheet": f"res://assets/sprites/{mob}_{action}.png",
        })
        print(action, json.dumps({k: v for k, v in m.items() if k != "per_frame_bbox"}, ensure_ascii=False), flush=True)

    ia = np.asarray(all_frames["idle"][0])[:, :, 3] > 0
    aa = np.asarray(all_frames["attack"][3])[:, :, 3] > 0
    qa["attack_vs_idle_f0"] = {
        "frame": "attack F3 (max lunge) vs idle F0",
        "xor_pct_of_whole_frame": round(float((ia ^ aa).mean()) * 100, 2),
        "xor_pct_of_union": round(float((ia ^ aa).sum()) / max(1, int((ia | aa).sum())) * 100, 2),
        "iou": round(float((ia & aa).sum()) / max(1, int((ia | aa).sum())), 4),
    }
    qa["provenance"] = {
        "generator": "Retro-Diffusionrd-flow-64 generate.py (local CPU, offline pre-generation)",
        "licence": "MODEL_LICENSE.md: outputs owned by user, commercial use permitted",
        "palette_locked_15": PALETTE_HEX,
        "seeds": picks,
        "motion_field": "single continuous invertible 2D inverse-warp, baseline pinned, no per-frame recentering",
        "assets_sprites_modified": False,
        "theme_enabled": False,
    }

    # 預覽：四動作關鍵幀 / 4×8 全幀條帶 / attack 幅度條帶
    f15, f12 = font(15), font(12)
    picks_key = {"idle": 0, "attack": 3, "hurt": 1, "death": 2}
    cw, ch, head = 240, 220, 28
    sheet = Image.new("RGBA", (cw * 4, ch + head), BG + (255,))
    d = ImageDraw.Draw(sheet)
    for i, (action, idx) in enumerate(picks_key.items()):
        x0 = i * cw
        d.rectangle([x0, head, x0 + cw - 1, head + ch - 1], outline=(48, 70, 86), width=1)
        d.text((x0 + 10, 6), f"{mob} {action} F{idx} (seed {picks[ACTION_TO_FILE[action]]})",
               fill=(225, 236, 240), font=f15)
        im = fit(all_frames[action][idx], (cw - 16, ch - 16))
        sheet.alpha_composite(im, (x0 + (cw - im.width) // 2, head + (ch - im.height) // 2))
    sheet.convert("RGB").save(out / "preview_four_actions.png")

    cell, head, pad = 132, 22, 8
    strips = Image.new("RGBA", (cell * 8 + pad * 2, (cell + head) * 4 + pad * 2), BG + (255,))
    for r, action in enumerate(["idle", "attack", "hurt", "death"]):
        y = pad + r * (cell + head)
        draw_strip(strips, f"{mob} {action}", all_frames[action], pad, y + head, cell, f12)
        ImageDraw.Draw(strips).text((pad + 4, y + 2), f"{mob} {action} (F0..F7)", fill=(225, 236, 240), font=f15)
    strips.convert("RGB").save(out / "preview_frame_strips.png")

    cell, row_head = 168, 24
    av = Image.new("RGBA", (cell * 8 + pad * 2, (cell + row_head) * 2 + pad * 3 + 22), BG + (255,))
    avd = ImageDraw.Draw(av)
    avd.text((pad + 4, 4), f"{mob}: idle F0..F7 (top) vs large-amplitude attack F0..F7 (bottom)",
             fill=(225, 236, 240), font=f15)
    draw_strip(av, "idle", all_frames["idle"], pad, pad + 22 + row_head, cell, f12)
    draw_strip(av, "attack (large amplitude)", all_frames["attack"],
               pad, pad + 22 + row_head + cell + row_head + pad, cell, f12)
    av.convert("RGB").save(out / f"{mob}_attack_amplitude.png")

    (out / "manifest.json").write_text(json.dumps({"version": f"{mob}_v1_assembled", "entries": manifest},
                                                  ensure_ascii=False, indent=2), encoding="utf-8")
    (out / f"QA_{mob}_v1.json").write_text(json.dumps(qa, ensure_ascii=False, indent=2), encoding="utf-8")
    print("DONE ->", out, flush=True)


if __name__ == "__main__":
    main()
