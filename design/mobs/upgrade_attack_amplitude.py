#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""為前 6 隻森林小怪以既有 attack 關鍵候選重建大幅度 attack 8/5 幀表。

不改動其他三動作、不改動 scripts/enemy.gd；只讀取既有 RD Flow 64 候選，
套用 flower/vine 已驗證的單一連續可逆位移場（基線錨定、零新色、無逐幀置中）。

用法：
  python upgrade_attack_amplitude.py                # 僅產出 assembled/*_attack_amp.png + QA
  python upgrade_attack_amplitude.py --replace      # QA PASS 者備份並覆蓋 assets/sprites/
"""

from __future__ import annotations

import argparse
import json
import math
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFont

ROOT = Path("D:/超級混亂")
BASE = ROOT / "design/mobs/modern_forest"
SPRITES = ROOT / "assets/sprites"

MOBS = {
    "wolf":      {"folder": "attack_v2", "seed": 5100, "frame": 768, "baseline": 660, "frames": 5, "x_bias": 0.47, "fwd_cap": 0.45, "spread_scale": 0.72},
    "boar":      {"folder": "attack_v1", "seed": 6102, "frame": 768, "baseline": 660, "frames": 5, "x_bias": 0.47, "fwd_cap": 0.45, "spread_scale": 0.72},
    "bison":     {"folder": "attack_v1", "seed": 7101, "frame": 768, "baseline": 660, "frames": 8, "x_bias": 0.47, "fwd_cap": 0.45, "spread_scale": 0.72},
    "swarm":     {"folder": "attack_v1", "seed": 8101, "frame": 512, "baseline": 440, "frames": 8, "x_bias": 0.50, "fwd_cap": 0.72, "spread_scale": 1.10},
    "spider":    {"folder": "attack_v1", "seed": 9103, "frame": 512, "baseline": 440, "frames": 8, "x_bias": 0.47, "fwd_cap": 0.72, "spread_scale": 0.90},
    "centipede": {"folder": "attack_v1", "seed": 10102, "frame": 512, "baseline": 440, "frames": 8, "x_bias": 0.47, "fwd_cap": 0.45, "spread_scale": 0.72},
}

# 8 幀三段式（flower/vine 已 QA PASS 的參數）
PARAMS_8 = [
    (+0.22, +0.22, +0.22, -0.9),
    (-0.90, -0.90, -0.90, +0.9),
    (+0.40, +0.45, +0.45, -0.9),
    (+0.95, +0.72, +0.85, +0.8),
    (+0.35, +0.40, +0.42, -0.8),
    (+0.90, +0.68, +0.82, +0.8),
    (+0.55, +0.55, +0.55, -0.8),
    (0.00, 0.00, 0.00, 0.0),
]
# 5 幀三段式（wolf/boar）
PARAMS_5 = [
    (+0.35, +0.30, +0.35, -1.0),
    (-1.00, -0.90, -1.00, +1.0),
    (+1.00, +0.72, +1.00, +1.0),
    (+0.50, +0.45, +0.55, -1.0),
    (0.00, 0.00, 0.00, 0.0),
]


def load_key(mob: str, cfg: dict, work: int) -> np.ndarray:
    src = next((BASE / mob / "candidates_rdflow" / cfg["folder"]).glob(f"*-{cfg['seed']}.png"))
    im = Image.open(src).convert("RGBA")
    bb = im.getchannel("A").getbbox()
    assert bb is not None, src
    crop = im.crop(bb)
    # 留 ~19% 左右的位移餘量，避免大幅度撲擊貼邊裁切
    scale = min((0.58 * work) / crop.width, (0.62 * work) / crop.height)
    crop = crop.resize((max(1, round(crop.width * scale)), max(1, round(crop.height * scale))), Image.NEAREST)
    y_base = cfg["baseline"] // 4
    small = Image.new("RGBA", (work, work), (0, 0, 0, 0))
    small.paste(crop, (round(cfg["x_bias"] * work - crop.width / 2), y_base - crop.height))
    arr = np.asarray(small).copy()
    assert set(np.unique(arr[:, :, 3])).issubset({0, 255}), f"non-binary alpha in {src}"
    return arr


def warp(key: np.ndarray, cfg: dict, *, ext: float, fwd: float, spread: float, twist: float) -> np.ndarray:
    """與 flower/vine 同構的單一連續可逆二維位移場，按 work 尺寸等比縮放。"""
    work = key.shape[0]
    s = work / 128.0
    y_base = cfg["baseline"] // 4
    yy, xx = np.mgrid[0:work, 0:work].astype(np.float32)
    h = np.clip((y_base - yy) / (84.0 * s), 0.0, 1.35)
    env = np.clip((y_base - 6.0 - yy) / (16.0 * s), 0.0, 1.0)
    w = np.clip((y_base - 6.0 - yy) / (44.0 * s), 0.0, 1.0) * env
    cx, cy = work / 2.0, work / 2.0
    rx = np.clip((xx - cx) / (30.0 * s), -1.25, 1.25)
    ry = np.clip((yy - cy) / (30.0 * s), -1.25, 1.25)

    dy = -16.0 * s * ext * h * env
    dx = 9.0 * s * fwd * h * env + 2.0 * s * fwd * w
    dx += 16.0 * s * spread * w * rx
    dy += 11.0 * s * spread * w * ry
    # 水平伸縮（squash & stretch）：讓撲擊時軀體明顯拉長／蓄力時明顯壓扁
    dx += 0.14 * spread * w * (xx - cx)
    tw = np.clip((y_base - yy - 24.0 * s) / (44.0 * s), 0.0, 1.0) * env
    dx_side = np.clip((xx - cx) / (22.0 * s), -1.0, 1.0)
    dy += 5.0 * s * twist * tw * dx_side

    sx = np.clip(np.rint(xx - dx).astype(np.int32), 0, work - 1)
    sy = np.clip(np.rint(yy - dy).astype(np.int32), 0, work - 1)
    return key[sy, sx]


def measure(sheet: Image.Image, baseline: int) -> dict:
    f = sheet.height
    n = sheet.width // f
    masks = [np.asarray(sheet.crop((i * f, 0, (i + 1) * f, f)))[:, :, 3] > 0 for i in range(n)]
    diffs = [round(float((a ^ b).mean()) * 100, 2) for a, b in zip(masks, masks[1:])]
    boxes, bottoms = [], []
    for m in masks:
        ys, xs = np.where(m)
        boxes.append((int(xs.min()), int(ys.min()), int(xs.max()), int(ys.max())))
        bottoms.append(int(ys.max()))
    arr = np.asarray(sheet)
    rgb = arr[arr[:, :, 3] > 0, :3]
    colours = len({tuple(c) for c in rgb.reshape(-1, 3)})
    clipped = [i for i, b in enumerate(boxes) if b[0] <= 0 or b[1] <= 0 or b[2] >= f - 1 or b[3] >= f - 1]
    dups = [i for i, (a, b) in enumerate(zip(masks, masks[1:])) if np.array_equal(a, b)]
    return {
        "frames": n, "frame_size": f,
        "adjacent_mask_diff_pct": diffs,
        "mean_diff_pct": round(float(np.mean(diffs)), 2),
        "max_diff_pct": round(float(max(diffs)), 2),
        "bbox_x": [min(b[0] for b in boxes), max(b[2] for b in boxes)],
        "bbox_y": [min(b[1] for b in boxes), max(b[3] for b in boxes)],
        "baseline_float_px": max(abs(y - baseline) for y in bottoms),
        "colours": colours, "alpha_values": sorted(int(x) for x in np.unique(arr[:, :, 3])),
        "clipped_frames": clipped, "adjacent_duplicate_frames": dups,
        "per_frame_bbox": [list(b) for b in boxes],
    }


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--replace", action="store_true", help="QA PASS 者備份並覆蓋 assets/sprites/")
    ns = ap.parse_args()
    summary = {}
    for mob, cfg in MOBS.items():
        f, n, base = cfg["frame"], cfg["frames"], cfg["baseline"]
        key = load_key(mob, cfg, f // 4)
        params = PARAMS_5 if n == 5 else PARAMS_8
        sheet = Image.new("RGBA", (f * n, f), (0, 0, 0, 0))
        for i, (ext, fwd, spread, tw) in enumerate(params):
            fwd = min(fwd, cfg["fwd_cap"]) * cfg["spread_scale"]
            spread *= cfg["spread_scale"]
            fr = Image.fromarray(warp(key, cfg, ext=ext, fwd=fwd, spread=spread, twist=tw), "RGBA")
            fr = fr.resize((f, f), Image.NEAREST)
            sheet.alpha_composite(fr, (i * f, 0))
        new_q = measure(sheet, base)
        existing = Image.open(SPRITES / f"{mob}_attack.png").convert("RGBA")
        old_q = measure(existing, base)
        mult = round(new_q["mean_diff_pct"] / max(0.01, old_q["mean_diff_pct"]), 3)
        # 新色檢查：新表不透明 RGB 是否全屬現役 attack 表色票
        old_cols = {tuple(c) for c in np.asarray(existing)[np.asarray(existing)[:, :, 3] > 0, :3].reshape(-1, 3)}
        new_arr = np.asarray(sheet)
        new_cols = {tuple(c) for c in new_arr[new_arr[:, :, 3] > 0, :3].reshape(-1, 3)}
        new_colours = len(new_cols - old_cols)
        blockers = []
        if new_q["clipped_frames"]:
            blockers.append("clipped:" + str(new_q["clipped_frames"]))
        if new_q["adjacent_duplicate_frames"]:
            blockers.append("duplicate:" + str(new_q["adjacent_duplicate_frames"]))
        if new_q["baseline_float_px"] > 2:
            blockers.append(f"baseline_float:{new_q['baseline_float_px']}")
        if new_colours > 0:
            blockers.append(f"new_colours:{new_colours}")
        if new_q["alpha_values"] != [0, 255]:
            blockers.append("non_binary_alpha")
        # 幅度門檻：原本已偏活潑的（mean≥9%）要求 ≥1.5×，其餘要求 ≥1.8×；最大幀差 ≥10%
        req = 1.5 if old_q["mean_diff_pct"] >= 9.0 else 1.8
        if mult < req or new_q["max_diff_pct"] < 10.0:
            blockers.append(f"amplitude_low:{mult}x<{req}x/max{new_q['max_diff_pct']}%")
        verdict = "PASS" if not blockers else "CONCERNS" if mult >= 1.3 and not any(
            b.startswith(("clipped", "duplicate", "baseline", "new_colours", "non_binary")) for b in blockers
        ) else "FAIL"
        out_dir = BASE / mob / "assembled"
        out_dir.mkdir(parents=True, exist_ok=True)
        amp_path = out_dir / f"{mob}_attack_amp.png"
        sheet.save(amp_path)
        qa = {
            "mob": mob, "source": f"existing RD Flow 64 key {cfg['folder']} seed {cfg['seed']}",
            "existing": old_q, "assembled_amp": new_q,
            "amplitude_multiplier": mult, "new_colours_vs_existing": new_colours,
            "blockers": blockers, "verdict": verdict,
        }
        (out_dir / "QA_attack_amp.json").write_text(json.dumps(qa, ensure_ascii=False, indent=2), encoding="utf-8")
        summary[mob] = {
            "old_mean": old_q["mean_diff_pct"], "new_mean": new_q["mean_diff_pct"],
            "multiplier": mult, "new_max": new_q["max_diff_pct"],
            "bbox_x": new_q["bbox_x"], "baseline_float": new_q["baseline_float_px"],
            "new_colours": new_colours, "verdict": verdict, "blockers": blockers,
        }
        print(f"{mob:10s} {old_q['mean_diff_pct']:5.2f}% -> {new_q['mean_diff_pct']:5.2f}% "
              f"({mult:.2f}x) max {new_q['max_diff_pct']:5.2f}% bbox_x {new_q['bbox_x']} "
              f"base {new_q['baseline_float_px']} newcol {new_colours} {verdict} {blockers}", flush=True)
        if ns.replace and verdict == "PASS":
            bdir = BASE / mob / "backup_attack_before_amp"
            bdir.mkdir(parents=True, exist_ok=True)
            (bdir / f"{mob}_attack.png").write_bytes((SPRITES / f"{mob}_attack.png").read_bytes())
            (SPRITES / f"{mob}_attack.png").write_bytes(amp_path.read_bytes())
            print(f"  REPLACED -> assets/sprites/{mob}_attack.png (backup in {bdir})", flush=True)
    (BASE / "attack_amp_summary.json").write_text(json.dumps(summary, ensure_ascii=False, indent=2), encoding="utf-8")
    print("summary ->", BASE / "attack_amp_summary.json", flush=True)


if __name__ == "__main__":
    main()
