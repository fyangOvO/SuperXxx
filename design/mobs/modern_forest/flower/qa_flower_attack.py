#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
flower 大幅度 attack QA 量測與門控工具 (MOB-FLOWER-Q1 / quality-lead 严守真)

功能：
  1. --mode baseline : 量測現役 4 表，建立鎖定色票與 attack 幅度基線 -> qa_baseline.json
  2. --mode accept   : 量測 assembled 4 表，與現役 attack 同口徑對比 -> qa_report.json
                       + 逐幀對比圖 qa_attack_diff_sheet.png
  3. --wait N        : 輪詢等待 assembled 表出現（與 --mode accept 搭配）

計量定義（與既有 QA_centipede_v1.json / QA_spider_v1.json 同口徑）：
  adjacent_mask_diff_pct = mean( (alpha_i > 0) XOR (alpha_{i+1} > 0) ) * 100
                           以整格 512x512 為分母（不是以主體面積為分母）
  基線底邊 baseline_y = 各幀不透明像素最大 y 的中位數（現役規格 440）
  裁切檢查 = 逐幀 bbox 是否觸及單格邊界 0 或 511（left/top==0, right/bottom==511）
  色數 = 不透明像素的 RGB 唯一色數；鎖定色票 = 現役 4 表不透明 RGB 聯集（41 色）
  唯一幀數 = 以 (alpha, RGB) 位元組雜湊去重，禁止 F_i == F_{i+1}

質量門檻（advisory，最終放行由用戶決定）：
  amplitude_multiplier = assembled attack 平均幀間差異 / 現役 attack 平均幀間差異
  PASS      : multiplier >= 1.8，且 無裁切 / 無新色 / 無重複幀 / 基線穩定(漂移<=2, |median-440|<=2)
              / 全幀非空 / alpha 二值 / 8 幀 4096x512
              幅度目標參考：平均幀間差異 >=10%，最大幀間差異 >=15%
  CONCERNS  : 1.2 <= multiplier < 1.8，或少數輕微裁切(1~2 幀且觸邊 <=2px)
              ，或小幅新色(<=3 色且新增像素 <=0.5%)，或僅峰值達標但平均不足
  FAIL      : multiplier < 1.2，或尺寸/幀數/alpha/空幀/重複幀/明顯裁切/破圖
"""

from __future__ import annotations

import argparse
import hashlib
import json
import sys
import time
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFont

ROOT = Path("D:/超級混亂")
EXISTING_DIR = ROOT / "assets" / "sprites"
FLOWER_DIR = ROOT / "design" / "mobs" / "modern_forest" / "flower"
ASSEMBLED_DIR = FLOWER_DIR / "assembled"
STATES = ("idle", "attack", "hurt", "death")
CELL = 512
EXPECTED_FRAMES = 8
NOMINAL_BASELINE = 440
UPPER_ZONE_Y = 240  # 上半部花瓣／孢子囊區（y < 240）

GATE_POLICY = {
    "amplitude_multiplier_definition": (
        "assembled attack mean(adjacent_mask_diff_pct) / existing attack mean(adjacent_mask_diff_pct)"
    ),
    "PASS": "multiplier >= 1.8 AND no clipping AND no new colours AND no duplicate frames AND stable baseline",
    "CONCERNS": "1.2 <= multiplier < 1.8 OR minor edge clipping (1-2 frames, <=2px) OR negligible new colours",
    "FAIL": "multiplier < 1.2 OR structural breakage (size/frames/alpha/empty/duplicate/major clipping)",
    "advisory_amplitude_target": {"mean_adjacent_diff_pct": 10.0, "max_adjacent_diff_pct": 15.0,
                                  "attack_vs_idle_F0_diff_pct": 20.0, "baseline_y": NOMINAL_BASELINE},
    "locked_palette_rule": "colours <= 15 OR opaque RGB subset of locked palette (existing 4 flower sheets)",
}


def log(msg: str) -> None:
    try:
        print(msg, flush=True)
    except UnicodeEncodeError:
        print(msg.encode("ascii", "replace").decode("ascii"), flush=True)


def sheet_path(directory: Path, state: str) -> Path:
    return directory / f"flower_{state}.png"


def load_frames(path: Path) -> tuple[list[np.ndarray], list[np.ndarray], tuple[int, int]]:
    """回傳 (rgb_frames, mask_frames, sheet_size)。"""
    with Image.open(path) as im:
        rgba = np.asarray(im.convert("RGBA"), dtype=np.uint8)
    h, w, _ = rgba.shape
    if h != CELL or w % CELL != 0:
        raise ValueError(f"{path.name}: 非預期尺寸 {w}x{h}（高度須為 {CELL}，寬度須為 {CELL} 整數倍）")
    n = w // CELL
    rgb_frames, mask_frames = [], []
    for i in range(n):
        cell = rgba[:, i * CELL:(i + 1) * CELL, :]
        mask_frames.append(cell[:, :, 3] > 0)
        rgb_frames.append(cell[:, :, :3])
    return rgb_frames, mask_frames, (w, h)


def palette_of(rgb_frames: list[np.ndarray], masks: list[np.ndarray]) -> set[tuple[int, int, int]]:
    out: set[tuple[int, int, int]] = set()
    for rgb, m in zip(rgb_frames, masks):
        px = rgb[m]
        if px.size:
            for c in np.unique(px.reshape(-1, 3), axis=0):
                out.add((int(c[0]), int(c[1]), int(c[2])))
    return out


def frame_stats(rgb: np.ndarray, mask: np.ndarray, locked_palette: set[tuple[int, int, int]] | None) -> dict:
    ys, xs = np.where(mask)
    area = int(mask.sum())
    if area == 0:
        return {
            "nonempty": False, "area_px": 0, "coverage_pct": 0.0,
            "bbox": None, "centroid": None, "bbox_area_px": 0,
            "upper_zone_area_px": 0, "colours": 0, "new_colours": 0,
            "new_colour_px_pct": 0.0,
            "clipping": {"left": False, "top": False, "right": False, "bottom": False, "any": False,
                         "max_overflow_px": 0},
        }
    left, right = int(xs.min()), int(xs.max())
    top, bottom = int(ys.min()), int(ys.max())
    touches = {"left": left == 0, "top": top == 0, "right": right == CELL - 1,
               "bottom": bottom == CELL - 1}
    overflow = max(CELL - 1 - right if touches["right"] else 0,
                   CELL - 1 - bottom if touches["bottom"] else 0,
                   left if touches["left"] else 0,
                   top if touches["top"] else 0)
    touches["any"] = any(touches[k] for k in ("left", "top", "right", "bottom"))
    touches["max_overflow_px"] = int(overflow)
    uniq = np.unique(rgb[mask].reshape(-1, 3), axis=0)
    colours = [tuple(int(v) for v in c) for c in uniq]
    new_colours = 0
    new_px = 0
    if locked_palette is not None:
        locked_arr = np.asarray(sorted(locked_palette), dtype=np.uint8)
        flat = rgb[mask].reshape(-1, 3)
        in_locked = np.isin(flat.view(np.dtype((np.void, 3))),
                            np.ascontiguousarray(locked_arr).view(np.dtype((np.void, 3)))).ravel()
        new_px = int((~in_locked).sum())
        new_set = {tuple(int(v) for v in c) for c in np.unique(flat[~in_locked].reshape(-1, 3), axis=0)} if new_px else set()
        new_colours = len(new_set)
    return {
        "nonempty": True,
        "area_px": area,
        "coverage_pct": round(100.0 * area / (CELL * CELL), 2),
        "bbox": {"left": left, "top": top, "right": right, "bottom": bottom},
        "centroid": {"x": round(float(xs.mean()), 2), "y": round(float(ys.mean()), 2)},
        "bbox_area_px": (right - left + 1) * (bottom - top + 1),
        "upper_zone_area_px": int(mask[:UPPER_ZONE_Y, :].sum()),
        "colours": len(colours),
        "new_colours": new_colours,
        "new_colour_px_pct": round(100.0 * new_px / max(1, area), 4),
        "clipping": touches,
    }


def analyze_sheet(path: Path, locked_palette: set[tuple[int, int, int]] | None) -> dict:
    rgb_frames, masks, size = load_frames(path)
    with Image.open(path) as im:
        unique_alpha = sorted(int(v) for v in np.unique(np.asarray(im.convert("RGBA"))[:, :, 3]))
    binary_alpha = set(unique_alpha).issubset({0, 255})
    per_frame = []
    diffs = []
    dup_pairs = []
    hashes = []
    for i, (rgb, m) in enumerate(zip(rgb_frames, masks)):
        st = frame_stats(rgb, m, locked_palette)
        h = hashlib.sha256(rgb[m].tobytes() + b"|" + str(int(m.sum())).encode("ascii")).hexdigest()[:16]
        st["hash"] = h
        hashes.append(h)
        if i > 0:
            d = round(100.0 * float((masks[i - 1] ^ m).mean()), 2)
            diffs.append(d)
            st["adjacent_diff_pct"] = d
            st["identical_to_prev"] = (d == 0.0)
            if d == 0.0:
                dup_pairs.append([i - 1, i])
        else:
            st["adjacent_diff_pct"] = None
            st["identical_to_prev"] = False
        # bbox 全體（跨幀）
        per_frame.append(st)
    bottoms = [f["bbox"]["bottom"] for f in per_frame if f["bbox"]]
    baseline_y = float(np.median(bottoms)) if bottoms else None
    baseline_drift = (max(bottoms) - min(bottoms)) if bottoms else None
    sheet_palette = palette_of(rgb_frames, masks)
    new_colours_total = sorted(sheet_palette - locked_palette) if locked_palette is not None else []
    new_colour_px_total = 0
    if locked_palette is not None:
        locked_view = np.ascontiguousarray(np.asarray(sorted(locked_palette), dtype=np.uint8)).view(np.dtype((np.void, 3)))
        for rgb, m in zip(rgb_frames, masks):
            px = rgb[m].reshape(-1, 3)
            if px.size:
                keep = np.isin(np.ascontiguousarray(px).view(np.dtype((np.void, 3))), locked_view)
                new_colour_px_total += int((~keep).sum())
    return {
        "file": str(path),
        "size": list(size),
        "frames": len(masks),
        "colours": len(sheet_palette),
        "palette_hex": sorted("#%02x%02x%02x" % c for c in sheet_palette),
        "alpha_values": unique_alpha,
        "alpha_binary": binary_alpha,
        "baseline_y": baseline_y,
        "baseline_drift_px": baseline_drift,
        "baseline_stable": (baseline_y is not None and baseline_drift <= 2
                            and abs(baseline_y - NOMINAL_BASELINE) <= 2),
        "adjacent_mask_diff_pct": diffs,
        "adjacent_max_pct": max(diffs) if diffs else 0.0,
        "adjacent_mean_pct": round(float(np.mean(diffs)), 2) if diffs else 0.0,
        "unique_frames": len(set(hashes)),
        "duplicate_adjacent_pairs": dup_pairs,
        "all_nonempty": all(f["nonempty"] for f in per_frame),
        "clipped_frames": [i for i, f in enumerate(per_frame) if f["clipping"]["any"]],
        "new_colours_vs_locked": [("#%02x%02x%02x" % c) for c in new_colours_total],
        "new_colour_px_total": new_colour_px_total,
        "new_colour_px_pct": round(100.0 * new_colour_px_total /
                                   max(1, sum(f["area_px"] for f in per_frame)), 4),
        "palette_ok": (len(sheet_palette) <= 15) or (len(new_colours_total) == 0),
        "per_frame": per_frame,
    }, rgb_frames, masks


def attack_amplitude(attack_stats: dict, attack_masks: list[np.ndarray],
                     idle_masks: list[np.ndarray], idle_label: str) -> dict:
    """attack 幅度核心指標：質心位移、bbox 面積變化、與 idle F0 的 IoU/差異、外擴面積增量。"""
    ref = idle_masks[0]
    ref_st = frame_stats(np.zeros((CELL, CELL, 3), np.uint8), ref, None)
    ref_area = ref_st["area_px"]
    out: dict = {
        "idle_reference": idle_label,
        "idle_F0_area_px": ref_area,
        "idle_F0_centroid": ref_st["centroid"],
        "idle_F0_bbox_area_px": ref_st["bbox_area_px"],
        "idle_F0_upper_zone_area_px": ref_st["upper_zone_area_px"],
        "frames": {},
    }
    for k in (0, 2, 4):
        if k >= len(attack_masks):
            continue
        m = attack_masks[k]
        st = frame_stats(np.zeros((CELL, CELL, 3), np.uint8), m, None)
        inter = int((m & ref).sum())
        union = int((m | ref).sum())
        diff_pct = round(100.0 * float((m ^ ref).mean()), 2)
        iou = round(inter / max(1, union), 4)
        dx = round(st["centroid"]["x"] - ref_st["centroid"]["x"], 2)
        dy = round(st["centroid"]["y"] - ref_st["centroid"]["y"], 2)
        disp = round(float(np.hypot(dx, dy)), 2)
        bbox_delta = round(100.0 * (st["bbox_area_px"] - ref_st["bbox_area_px"]) /
                           max(1, ref_st["bbox_area_px"]), 2)
        new_area = int((m & ~ref).sum())
        lost_area = int((ref & ~m).sum())
        upper_delta = round(100.0 * (st["upper_zone_area_px"] - ref_st["upper_zone_area_px"]) /
                            max(1, ref_st["upper_zone_area_px"]), 2)
        out["frames"][f"F{k}"] = {
            "centroid_displacement_px": disp,
            "centroid_delta": {"dx": dx, "dy": dy},
            "bbox_area_change_pct": bbox_delta,
            "mask_iou_vs_idle_F0": iou,
            "mask_diff_pct_vs_idle_F0": diff_pct,
            "new_silhouette_area_px": new_area,
            "new_silhouette_area_pct_of_idle": round(100.0 * new_area / max(1, ref_area), 2),
            "lost_silhouette_area_px": lost_area,
            "upper_zone_area_px": st["upper_zone_area_px"],
            "upper_zone_area_growth_pct": upper_delta,
        }
    vals = out["frames"]
    out["max_mask_diff_pct_vs_idle_F0"] = max((v["mask_diff_pct_vs_idle_F0"] for v in vals.values()), default=0.0)
    out["min_mask_iou_vs_idle_F0"] = min((v["mask_iou_vs_idle_F0"] for v in vals.values()), default=1.0)
    out["max_centroid_displacement_px"] = max((v["centroid_displacement_px"] for v in vals.values()), default=0.0)
    out["max_bbox_area_change_pct"] = max((abs(v["bbox_area_change_pct"]) for v in vals.values()), default=0.0)
    out["max_new_silhouette_area_pct_of_idle"] = max((v["new_silhouette_area_pct_of_idle"] for v in vals.values()), default=0.0)
    out["max_upper_zone_area_growth_pct"] = max((v["upper_zone_area_growth_pct"] for v in vals.values()), default=0.0)
    out["attack_adjacent_max_pct"] = attack_stats["adjacent_max_pct"]
    out["attack_adjacent_mean_pct"] = attack_stats["adjacent_mean_pct"]
    return out


def summarize_sheet(stats: dict) -> dict:
    return {k: v for k, v in stats.items() if k != "per_frame"}


def evaluate_gate(old: dict, new: dict, old_amp: dict, new_amp: dict,
                  assembled_states: list[str]) -> dict:
    mult_mean = round(new_amp["attack_adjacent_mean_pct"] / max(0.01, old_amp["attack_adjacent_mean_pct"]), 3)
    mult_max = round(new_amp["attack_adjacent_max_pct"] / max(0.01, old_amp["attack_adjacent_max_pct"]), 3)
    mult_idle_diff = round(new_amp["max_mask_diff_pct_vs_idle_F0"] /
                           max(0.01, old_amp["max_mask_diff_pct_vs_idle_F0"]), 3)
    mult_centroid = round(new_amp["max_centroid_displacement_px"] /
                          max(0.01, old_amp["max_centroid_displacement_px"]), 3)
    mult_expansion = round(new_amp["max_new_silhouette_area_pct_of_idle"] /
                           max(0.01, old_amp["max_new_silhouette_area_pct_of_idle"]), 3)

    checks: list[dict] = []

    def add(name: str, ok: bool, detail: str, severity: str = "blocker") -> None:
        checks.append({"check": name, "ok": bool(ok), "detail": detail, "severity": severity})

    add("amplitude_multiplier>=1.8", mult_mean >= 1.8,
        f"mean adjacent diff multiplier {mult_mean}x (max {mult_max}x)", "blocker")
    add("amplitude_target_mean>=10%", new_amp["attack_adjacent_mean_pct"] >= 10.0,
        f"assembled mean adjacent diff {new_amp['attack_adjacent_mean_pct']}% (target >=10%)", "advisory")
    add("amplitude_target_max>=15%", new_amp["attack_adjacent_max_pct"] >= 15.0,
        f"assembled max adjacent diff {new_amp['attack_adjacent_max_pct']}% (target >=15%)", "advisory")
    add("attack_vs_idle_diff>=20%", new_amp["max_mask_diff_pct_vs_idle_F0"] >= 20.0,
        f"max attack vs idle F0 diff {new_amp['max_mask_diff_pct_vs_idle_F0']}% (target >=20%)", "advisory")

    for state in assembled_states:
        s = new[state]
        add(f"{state}:sheet_spec", s["size"] == [4096, 512] and s["frames"] == 8,
            f"size={s['size']} frames={s['frames']}")
        add(f"{state}:alpha_binary", s["alpha_binary"], f"alpha_values={s['alpha_values']}")
        add(f"{state}:all_nonempty", s["all_nonempty"], "all 8 frames have opaque pixels")
        add(f"{state}:no_duplicate_frames", s["unique_frames"] == 8 and not s["duplicate_adjacent_pairs"],
            f"unique_frames={s['unique_frames']} duplicate_adjacent={s['duplicate_adjacent_pairs']}")
        clip_frames = s["clipped_frames"]
        minor_clip = (len(clip_frames) <= 2 and
                      all(s["per_frame"][i]["clipping"]["max_overflow_px"] <= 2 for i in clip_frames))
        add(f"{state}:no_clipping", len(clip_frames) == 0,
            f"clipped_frames={clip_frames}", "minor" if minor_clip else "blocker")
        add(f"{state}:palette_locked", s["palette_ok"],
            f"colours={s['colours']} new_colours={len(s['new_colours_vs_locked'])} "
            f"new_px_pct={s['new_colour_px_pct']}%", "minor" if s["new_colour_px_pct"] <= 0.5 else "blocker")
        add(f"{state}:baseline_stable", s["baseline_stable"],
            f"baseline_y={s['baseline_y']} drift={s['baseline_drift_px']}px (nominal {NOMINAL_BASELINE})")

    blockers = [c for c in checks if c["severity"] == "blocker" and not c["ok"]]
    minors = [c for c in checks if c["severity"] == "minor" and not c["ok"]]
    if mult_mean >= 1.8 and not blockers and not minors:
        verdict = "PASS"
    elif mult_mean >= 1.2 and not [c for c in blockers if not c["check"].startswith("amplitude_multiplier")]:
        verdict = "CONCERNS"
    else:
        verdict = "FAIL"

    return {
        "verdict": verdict,
        "amplitude_multiplier": mult_mean,
        "multipliers_vs_existing": {
            "mean_adjacent_diff": mult_mean,
            "max_adjacent_diff": mult_max,
            "max_attack_vs_idle_diff": mult_idle_diff,
            "max_centroid_displacement": mult_centroid,
            "max_new_silhouette_area": mult_expansion,
        },
        "checks": checks,
        "blocking_failures": [c["check"] for c in blockers],
        "minor_failures": [c["check"] for c in minors],
        "gate_policy": GATE_POLICY,
    }


def _font(size: int) -> ImageFont.ImageFont:
    for p in ("C:/Windows/Fonts/consola.ttf", "C:/Windows/Fonts/arial.ttf",
              "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"):
        if Path(p).exists():
            try:
                return ImageFont.truetype(p, size)
            except OSError:
                pass
    return ImageFont.load_default()


def checker_bg(size: int, sq: int = 16) -> Image.Image:
    im = Image.new("RGB", (size, size), (210, 210, 210))
    d = ImageDraw.Draw(im)
    for y in range(0, size, sq):
        for x in range(0, size, sq):
            if ((x // sq) + (y // sq)) % 2 == 0:
                d.rectangle((x, y, x + sq - 1, y + sq - 1), fill=(238, 238, 238))
    return im


def composite_cell(rgb: np.ndarray, mask: np.ndarray, panel: int) -> Image.Image:
    full = Image.new("RGBA", (CELL, CELL), (0, 0, 0, 0))
    full.paste(Image.fromarray(np.dstack([rgb, np.uint8(mask) * 255]), "RGBA"), (0, 0))
    bg = checker_bg(panel, sq=16).convert("RGBA")
    bg.alpha_composite(full.resize((panel, panel), Image.Resampling.NEAREST))
    return bg.convert("RGB")


def mask_diff_cell(a: np.ndarray, b: np.ndarray, panel: int) -> Image.Image:
    """a-only 紅、b-only 綠、重疊 深灰。"""
    arr = np.full((CELL, CELL, 3), (246, 246, 246), dtype=np.uint8)
    arr[a & b] = (70, 70, 70)
    arr[a & ~b] = (220, 60, 60)
    arr[~a & b] = (40, 175, 80)
    return Image.fromarray(arr, "RGB").resize((panel, panel), Image.Resampling.NEAREST)


def make_diff_sheet(old_masks: list[np.ndarray], old_rgb: list[np.ndarray],
                    new_masks: list[np.ndarray] | None, new_rgb: list[np.ndarray] | None,
                    idle_f0: np.ndarray, idle_rgb: np.ndarray,
                    meta: dict, out_path: Path) -> None:
    panel = 196
    gutter = 10
    label_h = 22
    header_h = 96
    cols = 5 if new_masks is not None else 3
    col_names = (["IDLE F0 REF", "EXISTING F_i", "ASSEMBLED F_i", "XOR EXIST/NEW", "NEW MOTION diff"]
                 if cols == 5 else ["IDLE F0 REF", "EXISTING F_i", "MOTION diff"])
    width = gutter + cols * (panel + gutter)
    height = header_h + 8 * (panel + label_h + gutter) + gutter
    canvas = Image.new("RGB", (width, height), (28, 30, 34))
    d = ImageDraw.Draw(canvas)
    f_title = _font(16)
    f_small = _font(12)
    title = "flower ATTACK AMPLITUDE QA  |  " + ("EXISTING BASELINE" if new_masks is None else "EXISTING vs ASSEMBLED")
    d.text((gutter, 10), title, fill=(245, 245, 245), font=f_title)
    lines = [
        f"existing: max={meta['existing_max']}% mean={meta['existing_mean']}% | "
        f"vs idle F0 maxdiff={meta['existing_idle_diff']}%",
    ]
    if new_masks is not None:
        lines.append(
            f"assembled: max={meta['new_max']}% mean={meta['new_mean']}% | "
            f"MULT={meta['mult']}x | vs idle F0 maxdiff={meta['new_idle_diff']}% | "
            f"VERDICT={meta['verdict']}"
        )
        lines.append("legend: red = prev/old only | green = cur/new only | dark = overlap")
    else:
        lines.append("assembled sheets not yet present - baseline reference sheet")
        lines.append("legend: red = prev only | green = cur only | dark = overlap")
    for j, line in enumerate(lines):
        d.text((gutter, 36 + j * 18), line, fill=(190, 210, 230), font=f_small)

    for c, name in enumerate(col_names):
        x = gutter + c * (panel + gutter)
        d.text((x + 2, header_h - 4), name, fill=(255, 220, 130), font=f_small)

    for i in range(EXPECTED_FRAMES):
        y = header_h + i * (panel + label_h + gutter)
        d.text((gutter + 2, y), f"F{i}", fill=(255, 255, 255), font=f_small)
        y_img = y + label_h
        canvas.paste(composite_cell(idle_rgb, idle_f0, panel), (gutter, y_img))
        canvas.paste(composite_cell(old_rgb[i], old_masks[i], panel), (gutter + 1 * (panel + gutter), y_img))
        if new_masks is None:
            prev = old_masks[i - 1] if i > 0 else idle_f0
            canvas.paste(mask_diff_cell(prev, old_masks[i], panel),
                         (gutter + 2 * (panel + gutter), y_img))
        else:
            canvas.paste(composite_cell(new_rgb[i], new_masks[i], panel),
                         (gutter + 2 * (panel + gutter), y_img))
            canvas.paste(mask_diff_cell(old_masks[i], new_masks[i], panel),
                         (gutter + 3 * (panel + gutter), y_img))
            prev = new_masks[i - 1] if i > 0 else idle_f0
            canvas.paste(mask_diff_cell(prev, new_masks[i], panel),
                         (gutter + 4 * (panel + gutter), y_img))

    canvas.save(out_path)
    log(f"[QA] diff sheet -> {out_path}")


def build_locked_palette(existing_dir: Path) -> tuple[set[tuple[int, int, int]], dict]:
    palettes = {}
    union: set[tuple[int, int, int]] = set()
    for state in STATES:
        p = sheet_path(existing_dir, state)
        if not p.exists():
            raise FileNotFoundError(f"缺少現役表：{p}")
        rgb_frames, masks, _ = load_frames(p)
        pal = palette_of(rgb_frames, masks)
        palettes[state] = {"colours": len(pal), "palette_hex": sorted("#%02x%02x%02x" % c for c in pal)}
        union |= pal
    return union, {"states": palettes, "union_colours": len(union),
                   "union_palette_hex": sorted("#%02x%02x%02x" % c for c in union)}


def wait_for_assembled(directory: Path, timeout: float, interval: float) -> bool:
    end = time.time() + timeout
    log(f"[QA] 輪詢 assembled 4 表，最多 {timeout:.0f}s (間隔 {interval:.0f}s)...")
    while time.time() < end:
        if all(sheet_path(directory, s).exists() for s in STATES):
            return True
        time.sleep(interval)
    return all(sheet_path(directory, s).exists() for s in STATES)


def main() -> int:
    ap = argparse.ArgumentParser(description="flower attack 幅度 QA 量測與門控")
    ap.add_argument("--mode", choices=("baseline", "accept", "auto"), default="auto")
    ap.add_argument("--existing-dir", type=Path, default=EXISTING_DIR)
    ap.add_argument("--assembled-dir", type=Path, default=ASSEMBLED_DIR)
    ap.add_argument("--out-dir", type=Path, default=FLOWER_DIR)
    ap.add_argument("--wait", type=float, default=0.0, help="accept/auto 模式下輪詢等待秒數")
    ap.add_argument("--interval", type=float, default=10.0)
    args = ap.parse_args()

    out_dir: Path = args.out_dir
    out_dir.mkdir(parents=True, exist_ok=True)
    locked, palette_info = build_locked_palette(args.existing_dir)
    log(f"[QA] 鎖定色票：{len(locked)} 色（現役 4 表聯集）")

    existing: dict = {}
    old_rgb: dict = {}
    old_masks: dict = {}
    for state in STATES:
        st, rgb, masks = analyze_sheet(sheet_path(args.existing_dir, state), locked)
        existing[state] = st
        old_rgb[state], old_masks[state] = rgb, masks
        log(f"[QA] existing {state}: colours={st['colours']} baseline={st['baseline_y']} "
            f"adj_mean={st['adjacent_mean_pct']}% adj_max={st['adjacent_max_pct']}% "
            f"unique={st['unique_frames']}/8 clipped={st['clipped_frames']}")
    old_amp = attack_amplitude(existing["attack"], old_masks["attack"], old_masks["idle"], "existing idle F0")

    baseline_data = {
        "schema": "flower_attack_qa_baseline_v1",
        "source": str(args.existing_dir),
        "metric_definitions": {
            "adjacent_mask_diff_pct": "mean((alpha_i>0) XOR (alpha_{i+1}>0))*100 over full 512x512 cell",
            "baseline_y": "median over frames of max opaque y (nominal 440)",
            "clipping": "per-frame bbox touches 0 or 511 on any edge of 512x512 cell",
            "upper_zone": f"y < {UPPER_ZONE_Y} (petal / spore-sac region)",
        },
        "locked_palette": palette_info,
        "sheets": {k: summarize_sheet(v) for k, v in existing.items()},
        "attack_amplitude": old_amp,
    }
    baseline_path = out_dir / "qa_baseline.json"
    baseline_path.write_text(json.dumps(baseline_data, ensure_ascii=False, indent=2), encoding="utf-8")
    log(f"[QA] baseline -> {baseline_path}")

    # 若為 baseline 模式或尚未有 assembled 表，產出參考對比圖與 PENDING 報告
    assembled_attack = sheet_path(args.assembled_dir, "attack")
    if args.mode == "baseline" or (args.mode == "auto" and not assembled_attack.exists() and args.wait <= 0):
        make_diff_sheet(old_masks["attack"], old_rgb["attack"], None, None,
                        old_masks["idle"][0], old_rgb["idle"][0],
                        {"existing_max": old_amp["attack_adjacent_max_pct"],
                         "existing_mean": old_amp["attack_adjacent_mean_pct"],
                         "existing_idle_diff": old_amp["max_mask_diff_pct_vs_idle_F0"]},
                        out_dir / "qa_attack_diff_sheet.png")
        if args.mode == "baseline":
            return 0
        report = {
            "schema": "flower_attack_qa_report_v1",
            "status": "PENDING_ASSEMBLED",
            "verdict": "PENDING",
            "assembled_dir": str(args.assembled_dir),
            "existing_attack": old_amp,
            "baseline_file": str(baseline_path),
            "gate_policy": GATE_POLICY,
        }
        (out_dir / "qa_report.json").write_text(json.dumps(report, ensure_ascii=False, indent=2), encoding="utf-8")
        log("[QA] assembled 表尚未產出 -> qa_report.json 標記 PENDING_ASSEMBLED")
        return 0

    if args.wait > 0 and not all(sheet_path(args.assembled_dir, s).exists() for s in STATES):
        if not wait_for_assembled(args.assembled_dir, args.wait, args.interval):
            log("[QA] 等待逾時，assembled 表未齊")
            if assembled_attack.exists():
                log("[QA] 但 assembled attack 已存在，改以此表進行初步量測")
            else:
                return 2

    present = [s for s in STATES if sheet_path(args.assembled_dir, s).exists()]
    if "attack" not in present:
        log(f"[QA] 仍無 assembled attack，present={present}")
        return 2

    new: dict = {}
    new_rgb: dict = {}
    new_masks: dict = {}
    for state in present:
        st, rgb, masks = analyze_sheet(sheet_path(args.assembled_dir, state), locked)
        new[state] = st
        new_rgb[state], new_masks[state] = rgb, masks
        log(f"[QA] assembled {state}: colours={st['colours']} baseline={st['baseline_y']} "
            f"adj_mean={st['adjacent_mean_pct']}% adj_max={st['adjacent_max_pct']}% "
            f"new_colours={len(st['new_colours_vs_locked'])} clipped={st['clipped_frames']}")

    idle_new = new_masks["idle"] if "idle" in present else old_masks["idle"]
    idle_ref_label = "assembled idle F0" if "idle" in present else "existing idle F0 (fallback)"
    new_amp = attack_amplitude(new["attack"], new_masks["attack"], idle_new, idle_ref_label)
    gate = evaluate_gate(existing, new, old_amp, new_amp, present)

    report = {
        "schema": "flower_attack_qa_report_v1",
        "status": "ACCEPTED" if all(s in present for s in STATES) else "PARTIAL_ASSEMBLED",
        "verdict": gate["verdict"],
        "locked_palette_colours": len(locked),
        "baseline_file": str(baseline_path),
        "existing": {k: summarize_sheet(v) for k, v in existing.items()},
        "assembled_sheets_present": present,
        "assembled": {k: summarize_sheet(v) for k, v in new.items()},
        "existing_attack_amplitude": old_amp,
        "assembled_attack_amplitude": new_amp,
        "gate": gate,
    }
    report_path = out_dir / "qa_report.json"
    report_path.write_text(json.dumps(report, ensure_ascii=False, indent=2), encoding="utf-8")
    log(f"[QA] report -> {report_path} | VERDICT={gate['verdict']} | "
        f"MULT={gate['amplitude_multiplier']}x (max {gate['multipliers_vs_existing']['max_adjacent_diff']}x)")
    log(f"[QA] blockers={gate['blocking_failures']} minors={gate['minor_failures']}")

    make_diff_sheet(old_masks["attack"], old_rgb["attack"],
                    new_masks["attack"], new_rgb["attack"],
                    idle_new[0], new_rgb.get("idle", [old_rgb["idle"][0]])[0],
                    {"existing_max": old_amp["attack_adjacent_max_pct"],
                     "existing_mean": old_amp["attack_adjacent_mean_pct"],
                     "existing_idle_diff": old_amp["max_mask_diff_pct_vs_idle_F0"],
                     "new_max": new_amp["attack_adjacent_max_pct"],
                     "new_mean": new_amp["attack_adjacent_mean_pct"],
                     "new_idle_diff": new_amp["max_mask_diff_pct_vs_idle_F0"],
                     "mult": gate["amplitude_multiplier"],
                     "verdict": gate["verdict"]},
                    out_dir / "qa_attack_diff_sheet.png")
    return 0


if __name__ == "__main__":
    try:
        sys.stdout.reconfigure(encoding="utf-8", errors="replace")
    except Exception:
        pass
    raise SystemExit(main())
