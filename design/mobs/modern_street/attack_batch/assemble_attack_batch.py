#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""街道 1.1 其餘 6 怪 attack 8 幀大幅度表組裝（沿用 flower/vine 同構位移場）。

流程：RD Flow 64 64² 關鍵候選 → bbox 裁切等比縮至 42×46@64、底對齊 y=55@64 → 2× 到 128²
      → 15 色鎖定色票最近色吸附（int32）→ 單一連續可逆二維位移場（ATTACK_GAIN=1.35、
        ANCHOR_X_SHIFT=-24，基線錨定、無逐幀置中）→ 4× NEAREST 到 512² → 橫排 4096×512
      → QA 門控 → 可選 --install 到 assets/sprites/（拒絕覆蓋）

用法：
  ".../.venv/Scripts/python.exe" assemble_attack_batch.py [--picks street_punk=23001,...] [--install]
"""

from __future__ import annotations

import argparse
import hashlib
import json
import shutil
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFont

ROOT = Path("D:/超級混亂")
HERE = ROOT / "design/mobs/modern_street/attack_batch"
OUT = HERE / "assembled"
SPRITES = ROOT / "assets/sprites"
CAND = HERE / "candidates_rdflow"

WORK, FRAME, BASELINE = 128, 512, 440
Y_BASE = BASELINE // 4
## 關鍵候選縮放上限：與 B2/B3 實測 F0 身高 259–303px@512 對齊（36@64 → 288px@512），
## 避免偏高候選在 F3/F5 猛撲時上緣逼近 y=0
KEY_MAX_W, KEY_MAX_H = 42, 36
MOBS = ["street_punk", "street_racer", "street_bomber", "street_sniper",
        "street_lieutenant", "street_riot_mob"]
DEFAULT_SEEDS = {
    "street_punk": 23003, "street_racer": 24002, "street_bomber": 25003,
    "street_sniper": 26001, "street_lieutenant": 27001, "street_riot_mob": 28000,
}
PALETTE_HEX = [
    "#0C101C", "#17212B", "#24323C", "#34434B", "#4A5C66", "#52624E",
    "#4D8280", "#A5D7D8", "#1C2A36", "#3A2E2C", "#5C4438", "#A9654E",
    "#B79A60", "#E0A458", "#DCE4E6",
]
PALETTE_RGB = np.array([tuple(int(h[i:i + 2], 16) for i in (1, 3, 5)) for h in PALETTE_HEX], dtype=np.int32)
BG = (18, 30, 41)
ATTACK_GAIN = 1.35
ANCHOR_X_SHIFT = -24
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


def snap_palette(arr: np.ndarray) -> tuple[np.ndarray, int]:
    out = arr.copy()
    opaque = out[:, :, 3] > 0
    flat = out[:, :, :3].astype(np.int32)[opaque]
    if len(flat) == 0:
        return out, 0
    d = ((flat[:, None, :] - PALETTE_RGB[None, :, :]) ** 2).sum(axis=2)
    idx = d.argmin(axis=1)
    snapped = int((d[np.arange(len(flat)), idx] > 0).sum())
    out[:, :, :3][opaque] = PALETTE_RGB[idx].astype(np.uint8)
    return out, snapped


def load_key(mob: str, seed: int) -> np.ndarray:
    folder = CAND / f"{mob}_attack_v1"
    src = next(folder.glob(f"*-{seed}.png"))
    im = Image.open(src).convert("RGBA")
    bb = im.getchannel("A").getbbox()
    assert bb is not None, f"empty alpha in {src}"
    crop = im.crop(bb)
    scale = min(KEY_MAX_W / crop.width, KEY_MAX_H / crop.height)
    crop = crop.resize((max(1, round(crop.width * scale)), max(1, round(crop.height * scale))), Image.NEAREST)
    small = Image.new("RGBA", (64, 64), (0, 0, 0, 0))
    small.paste(crop, ((64 - crop.width) // 2, 55 - crop.height))
    arr = np.asarray(small.resize((WORK, WORK), Image.NEAREST)).copy()
    assert set(np.unique(arr[:, :, 3])).issubset({0, 255}), f"non-binary alpha in {src}"
    arr, _ = snap_palette(arr)
    return arr


def warp(key: np.ndarray, *, ext: float, fwd: float, spread: float, twist: float) -> np.ndarray:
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

    sx = np.clip(np.rint(xx - dx).astype(np.int32), 0, WORK - 1)
    sy = np.clip(np.rint(yy - dy).astype(np.int32), 0, WORK - 1)
    return key[sy, sx]


def calc_anchor(key: np.ndarray) -> tuple[int, int]:
    im = Image.fromarray(key, "RGBA").resize((FRAME, FRAME), Image.NEAREST)
    a = np.asarray(im)
    ys, xs = np.where(a[:, :, 3] > 0)
    return (int(FRAME // 2 - (xs.min() + xs.max() + 1) / 2) + ANCHOR_X_SHIFT,
            int(BASELINE - ys.max()))


def to_game_frame(arr: np.ndarray, anchor: tuple[int, int]) -> Image.Image:
    a = np.asarray(Image.fromarray(arr, "RGBA").resize((FRAME, FRAME), Image.NEAREST))
    dx, dy = anchor
    out = np.zeros_like(a)
    ty0, ty1 = max(0, dy), min(FRAME, FRAME + dy)
    tx0, tx1 = max(0, dx), min(FRAME, FRAME + dx)
    out[ty0:ty1, tx0:tx1] = a[ty0 - dy:ty1 - dy, tx0 - dx:tx1 - dx]
    return Image.fromarray(out, "RGBA")


def bbox_of(im: Image.Image) -> tuple[int, int, int, int]:
    a = np.asarray(im)[:, :, 3]
    ys, xs = np.where(a > 0)
    return (int(xs.min()), int(ys.min()), int(xs.max()), int(ys.max()))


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
        "colours": colours,
        "adjacent_duplicate_frames": dup_adj,
        "per_frame_bbox": [list(b) for b in boxes],
    }


def font(size: int):
    p = "C:/Windows/Fonts/arial.ttf"
    return ImageFont.truetype(p, size) if Path(p).exists() else ImageFont.load_default()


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


def md5(p: Path) -> str:
    return hashlib.md5(p.read_bytes()).hexdigest()


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--picks", default="")
    ap.add_argument("--install", action="store_true")
    args = ap.parse_args()
    picks = dict(DEFAULT_SEEDS)
    if args.picks:
        for kv in args.picks.split(","):
            k, v = kv.split("=")
            picks[k] = int(v)
    OUT.mkdir(parents=True, exist_ok=True)

    summary, all_frames, installed = {}, {}, {}
    for mob in MOBS:
        key = load_key(mob, picks[mob])
        anchor = calc_anchor(key)
        frames = []
        for i, (ext, fwd, spread, tw) in enumerate(ATTACK_PARAMS):
            w = warp(key, ext=ext * ATTACK_GAIN, fwd=fwd * ATTACK_GAIN,
                     spread=spread * ATTACK_GAIN, twist=tw * ATTACK_GAIN)
            frames.append(to_game_frame(w, anchor))
        all_frames[mob] = frames
        sheet = Image.new("RGBA", (FRAME * 8, FRAME), (0, 0, 0, 0))
        for i, fr in enumerate(frames):
            sheet.alpha_composite(fr, (i * FRAME, 0))
        dest = OUT / f"{mob}_attack.png"
        sheet.save(dest)
        arr = np.asarray(sheet)
        q = measure(frames)
        q.update({
            "size": list(sheet.size), "frames": 8,
            "alpha_values": sorted(int(x) for x in np.unique(arr[:, :, 3])),
            "baseline_y": BASELINE,
            "seed": picks[mob],
            "source": f"RD Flow 64 (local) / {mob}_attack_v1 seed {picks[mob]} / 15-colour locked",
        })
        blockers = []
        if q["mean_diff_pct"] < 10.0 or q["max_diff_pct"] < 14.0:
            blockers.append(f"amplitude_low:{q['mean_diff_pct']}%/{q['max_diff_pct']}%")
        if q["bbox_x"][0] < 8 or q["bbox_x"][1] > 503:
            blockers.append(f"clipped_x:{q['bbox_x']}")
        if q["bbox_y"][0] < 8:
            blockers.append(f"clipped_y_top:{q['bbox_y']}")
        if q["baseline_float_px"] != 0:
            blockers.append(f"baseline_float:{q['baseline_float_px']}")
        if q["colours"] > 15 or q["alpha_values"] != [0, 255]:
            blockers.append("palette_or_alpha")
        if q["adjacent_duplicate_frames"] != 0:
            blockers.append("duplicate_frames")
        q["blockers"] = blockers
        summary[mob] = q
        print(mob, json.dumps({k: v for k, v in q.items() if k != "per_frame_bbox"}, ensure_ascii=False), flush=True)
        if args.install:
            if blockers:
                raise RuntimeError(f"refuse to install {mob}: {blockers}")
            target = SPRITES / f"{mob}_attack.png"
            if target.exists():
                raise RuntimeError(f"refuse to overwrite existing file: {target}")
            shutil.copy2(dest, target)
            assert md5(dest) == md5(target)
            installed[target.name] = md5(target)

    # 6 × 8 逐幀總覽
    f15, f12 = font(15), font(12)
    cell, head, pad = 136, 22, 8
    w = cell * 8 + pad * 2
    h = pad * 2 + 24 + (cell + head) * len(MOBS)
    canvas = Image.new("RGBA", (w, h), BG + (255,))
    d = ImageDraw.Draw(canvas)
    d.text((pad + 4, 4), "modern_street 6 mobs: large-amplitude attack F0..F7 (seed picks)",
           fill=(225, 236, 240), font=f15)
    for r, mob in enumerate(MOBS):
        y = pad + 24 + r * (cell + head)
        q = summary[mob]
        d.text((pad + 4, y + 2), f"{mob}  seed={q['seed']}  mean={q['mean_diff_pct']}%  max={q['max_diff_pct']}%",
               fill=(225, 236, 240), font=f12)
        for i, fr in enumerate(all_frames[mob]):
            x = pad + i * cell
            yy = y + head
            d.rectangle([x, yy, x + cell - 2, yy + cell - 2], outline=(48, 70, 86), width=1)
            canvas.alpha_composite(fit(fr, (cell - 2, cell - 2)), (x + 1, yy + 1))
            d.text((x + 4, yy + cell - 18), f"F{i}", fill=(180, 200, 212), font=font(12))
    canvas.convert("RGB").save(HERE / "street_six_attack_contact.png")
    summary["_meta"] = {
        "generator": "Retro-Diffusionrd-flow-64 generate.py (local CPU, offline pre-generation)",
        "licence": "MODEL_LICENSE.md: outputs owned by user, commercial use permitted",
        "palette_locked_15": PALETTE_HEX,
        "motion_field": "single continuous invertible 2D inverse-warp, baseline pinned, ATTACK_GAIN=1.35, ANCHOR_X_SHIFT=-24",
        "installed_files": installed,
    }
    (HERE / "attack_batch_summary.json").write_text(json.dumps(summary, ensure_ascii=False, indent=2), encoding="utf-8")
    print("DONE ->", OUT, flush=True)


if __name__ == "__main__":
    main()
