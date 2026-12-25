#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""森林狼 v2 四動作 768² 橫排精靈表組裝（僅輸出至 assembled/，不覆蓋 assets/）。

關鍵姿態：walk 5000 / attack 5100 / hurt 5202 / dead 5300（RD Flow 64 v2 64² 原生）
工作流：64² 原生 → 2× NEAREST 到 128² 工作網格 → 局部運動場派生逐幀 → 6× NEAREST 到 768²
       → 腳底對齊基線 y=660 → 橫排輸出，二值 alpha、≤15 色、不新增任何顏色。

用法：
  ".../.venv/Scripts/python.exe" assemble_wolf_v2.py
"""

from __future__ import annotations

import json
import math
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFont

ROOT = Path("D:/超級混亂")
HERE = ROOT / "design/mobs/modern_forest/wolf"
CAND = HERE / "candidates_rdflow"
OUT = HERE / "assembled"

WORK = 128      # 工作網格 = 64² × 2
FRAME = 768     # 輸出單幀 = 128² × 6
BASELINE = 660  # scripts/enemy.gd WOLF_OFFSET_Y 對應基線
FRAME_COUNTS = {"walk": 8, "attack": 5, "hurt": 4, "death": 4}
PICKS = {
    "walk": ("walk_v2", 5000),
    "attack": ("attack_v2", 5100),
    "hurt": ("hurt_v2", 5202),
    "death": ("dead_v2", 5300),
}
BAYER4 = np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]], dtype=np.float32)


def load_key(action: str) -> np.ndarray:
    folder, seed = PICKS[action]
    src = next((CAND / folder).glob(f"*-{seed}.png"))
    im = Image.open(src).convert("RGBA").resize((64, 64), Image.NEAREST)
    im = im.resize((WORK, WORK), Image.NEAREST)
    arr = np.asarray(im).copy()
    assert set(np.unique(arr[:, :, 3])).issubset({0, 255})
    return arr


def shift_patch(arr: np.ndarray, box: tuple[int, int, int, int], dx: int, dy: int) -> None:
    """把矩形區塊的內容清空後按整數位移貼回（保持二值 alpha、零新色）。"""
    x0, y0, x1, y1 = box
    patch = arr[y0:y1, x0:x1].copy()
    arr[y0:y1, x0:x1] = 0
    tx0, ty0 = x0 + dx, y0 + dy
    tx1, ty1 = x1 + dx, y1 + dy
    sx0, sy0 = max(0, -tx0), max(0, -ty0)
    sx1, sy1 = patch.shape[1] - max(0, tx1 - WORK), patch.shape[0] - max(0, ty1 - WORK)
    dx0, dy0 = max(0, tx0), max(0, ty0)
    dx1, dy1 = min(WORK, tx1), min(WORK, ty1)
    if dx1 > dx0 and dy1 > dy0 and sx1 > sx0 and sy1 > sy0:
        dest = arr[dy0:dy1, dx0:dx1]
        src = patch[sy0:sy1, sx0:sx1]
        dest[src[:, :, 3] > 0] = src[src[:, :, 3] > 0]


def shift_all(arr: np.ndarray, dx: int, dy: int) -> np.ndarray:
    out = np.zeros_like(arr)
    sx0, sy0 = max(0, -dx), max(0, -dy)
    sx1, sy1 = WORK - max(0, dx), WORK - max(0, dy)
    dx0, dy0 = max(0, dx), max(0, dy)
    dx1, dy1 = dx0 + (sx1 - sx0), dy0 + (sy1 - sy0)
    if dx1 > dx0 and dy1 > dy0:
        out[dy0:dy1, dx0:dx1] = arr[sy0:sy1, sx0:sx1]
    return out


def fade_dither(arr: np.ndarray, keep: float) -> np.ndarray:
    """Bayer 4×4 有序抖動淡出：維持二值 alpha，不新增半透明或新色。"""
    out = arr.copy()
    threshold = (BAYER4 + 0.5) / 16.0
    yy = np.arange(WORK)[:, None] % 4
    xx = np.arange(WORK)[None, :] % 4
    drop = (threshold[yy, xx] >= keep) & (out[:, :, 3] > 0)
    out[drop] = 0
    return out


def walk_frame(key: np.ndarray, i: int) -> np.ndarray:
    ph = i / FRAME_COUNTS["walk"]
    ang = 2 * math.pi * ph
    bob = round(1.0 * math.cos(2 * ang))
    arr = shift_all(key, 0, bob)
    # 後腿 / 前腿交替邁步，尾巴與頭部帶輕微相位差
    hind_dx = round(3 * math.sin(ang))
    hind_dy = -max(0, round(2 * math.sin(ang)))
    front_dx = round(-3 * math.sin(ang))
    front_dy = -max(0, round(-2 * math.sin(ang)))
    shift_patch(arr, (16, 86, 62, WORK), hind_dx, hind_dy)
    shift_patch(arr, (62, 86, 122, WORK), front_dx, front_dy)
    shift_patch(arr, (2, 40, 38, 90), 0, round(2 * math.sin(ang + 0.8)))
    shift_patch(arr, (82, 22, WORK, 66), 0, round(0.8 * math.cos(2 * ang)))
    return arr


def attack_frame(key: np.ndarray, i: int) -> np.ndarray:
    # F0 蓄力 → F1 起跳 → F2 關鍵姿態 → F3 前送 → F4 落地
    params = [
        (-3, 2, -2, 0),
        (-1, -2, 2, -1),
        (0, 0, 0, 0),
        (3, -1, 3, 0),
        (2, 2, 2, 1),
    ]
    dx, dy, fore_dx, head_dx = params[i]
    arr = shift_all(key, dx, dy)
    if fore_dx:
        shift_patch(arr, (64, 62, 124, WORK), fore_dx, -1 if i == 1 else 0)
    if head_dx:
        shift_patch(arr, (84, 20, WORK, 68), head_dx, 0)
    return arr


def hurt_frame(key: np.ndarray, i: int) -> np.ndarray:
    # F0 受擊瞬間 → F1 後仰 → F2 抖動 → F3 回穩
    params = [(0, 0, 0, 0), (-3, -1, -2, 2), (1, 0, -1, -1), (0, 1, 0, 0)]
    dx, dy, head_dy, tail_dy = params[i]
    arr = shift_all(key, dx, dy)
    if head_dy:
        shift_patch(arr, (78, 20, WORK, 68), 0, head_dy)
    if tail_dy:
        shift_patch(arr, (2, 42, 40, 92), 0, tail_dy)
    return arr


def death_frame(key: np.ndarray, i: int) -> np.ndarray:
    # F0 倒地 → F1 下沉 → F2 有序抖動淡出 → F3 近乎消散
    arr = shift_all(key, 0, [0, 1, 2, 3][i])
    keep = [1.0, 0.92, 0.48, 0.12][i]
    return fade_dither(arr, keep) if keep < 1.0 else arr


def to_game_frame(arr: np.ndarray) -> Image.Image:
    """放大到 768² 並把 alpha 底邊對齊基線 y=660、水平置中。"""
    im = Image.fromarray(arr, "RGBA").resize((FRAME, FRAME), Image.NEAREST)
    a = np.asarray(im)
    ys, xs = np.where(a[:, :, 3] > 0)
    if len(ys) == 0:
        return im
    dy = int(BASELINE - (ys.max() + 1))
    dx = int(FRAME // 2 - (xs.min() + xs.max() + 1) / 2)
    out = np.zeros_like(a)
    ty0, ty1 = max(0, dy), min(FRAME, FRAME + dy)
    tx0, tx1 = max(0, dx), min(FRAME, FRAME + dx)
    sy0, sy1 = ty0 - dy, ty1 - dy
    sx0, sx1 = tx0 - dx, tx1 - dx
    out[ty0:ty1, tx0:tx1] = a[sy0:sy1, sx0:sx1]
    return Image.fromarray(out, "RGBA")


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    builders = {"walk": walk_frame, "attack": attack_frame, "hurt": hurt_frame, "death": death_frame}
    manifest, qa = [], {}
    for action, n in FRAME_COUNTS.items():
        key = load_key(action)
        frames = [to_game_frame(builders[action](key, i)) for i in range(n)]
        sheet = Image.new("RGBA", (FRAME * n, FRAME), (0, 0, 0, 0))
        for i, fr in enumerate(frames):
            sheet.alpha_composite(fr, (i * FRAME, 0))
        path = OUT / f"wolf_{action}.png"
        sheet.save(path)
        arr = np.asarray(sheet)
        used = arr[arr[:, :, 3] > 0, :3]
        colours = len({tuple(c) for c in used.reshape(-1, 3)})
        diffs = []
        for a, b in zip(frames, frames[1:]):
            aa, bb = np.asarray(a), np.asarray(b)
            diff = (aa[:, :, 3] > 0) ^ (bb[:, :, 3] > 0)
            diffs.append(round(float(diff.mean()) * 100, 2))
        qa[action] = {
            "size": list(sheet.size), "frames": n, "colours": colours,
            "alpha_values": sorted(int(x) for x in np.unique(arr[:, :, 3])),
            "adjacent_mask_diff_pct": diffs,
            "baseline_y": BASELINE,
        }
        manifest.append({
            "file": f"wolf_{action}.png", "action": action, "frames": n,
            "source": f"{PICKS[action][0]} seed {PICKS[action][1]}",
            "sheet": "res://assets/sprites/" + f"wolf_{action}.png",
        })
        print(action, qa[action], flush=True)
    (OUT / "manifest.json").write_text(json.dumps({"version": "wolf_v2_assembled", "entries": manifest}, ensure_ascii=False, indent=2), encoding="utf-8")
    (OUT / "QA_wolf_v2.json").write_text(json.dumps(qa, ensure_ascii=False, indent=2), encoding="utf-8")
    print("DONE ->", OUT)


if __name__ == "__main__":
    main()
