#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""森林野豬 v1 四動作 768² 橫排精靈表組裝（僅輸出至 assembled/，不覆蓋 assets/）。

關鍵姿態：walk 6000 / attack 6102 / hurt 6201 / dead 6300（RD Flow 64 v1 64² 原生）
工作流：64² 原生 → 2× NEAREST 到 128² 工作網格 → 局部運動場派生逐幀 → 6× NEAREST 到 768²
       → 腳底對齊基線 y=664（現役 boar 表底邊）→ 橫排輸出，二值 alpha、≤15 色、不新增任何顏色。
輸出檔名對應 SHEET_INFO：boar_move / boar_attack / boar_hurt / boar_death（boar_idle 保留現役）。

用法：
  ".../.venv/Scripts/python.exe" assemble_boar_v1.py
"""

from __future__ import annotations

import json
import math
from pathlib import Path

import numpy as np
from PIL import Image

ROOT = Path("D:/超級混亂")
HERE = ROOT / "design/mobs/modern_forest/boar"
CAND = HERE / "candidates_rdflow"
OUT = HERE / "assembled"

WORK = 128      # 工作網格 = 64² × 2
FRAME = 768     # 輸出單幀 = 128² × 6
BASELINE = 664  # 現役 boar 各表 alpha 底邊（SHEET_INFO base=660）
FRAME_COUNTS = {"move": 8, "attack": 5, "hurt": 4, "death": 4}
PICKS = {
    "move": ("walk_v1", 6000),
    "attack": ("attack_v1", 6102),
    "hurt": ("hurt_v1", 6201),
    "death": ("dead_v1", 6300),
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
    """在矩形區塊內做整數位移，空出邊緣以 clamp 採樣補滿，避免出現 1–2px 撕裂細縫。"""
    x0, y0, x1, y1 = box
    patch = arr[y0:y1, x0:x1].copy()
    h, w = patch.shape[:2]
    sy = np.clip(np.arange(h)[:, None] - dy, 0, h - 1)
    sx = np.clip(np.arange(w)[None, :] - dx, 0, w - 1)
    arr[y0:y1, x0:x1] = patch[sy, sx]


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


def move_frame(key: np.ndarray, i: int) -> np.ndarray:
    ph = i / FRAME_COUNTS["move"]
    ang = 2 * math.pi * ph
    bob = round(1.0 * math.cos(2 * ang))
    arr = shift_all(key, 0, bob)
    # 後腿 / 前腿在互不重疊的下半條帶內交替邁步（避免區塊重疊造成二次位移細縫）
    hind_dx = round(3.5 * math.sin(ang))
    hind_dy = -max(0, round(2 * math.sin(ang)))
    front_dx = round(-3.5 * math.sin(ang))
    front_dy = -max(0, round(-2 * math.sin(ang)))
    shift_patch(arr, (8, 88, 58, WORK), hind_dx, hind_dy)
    shift_patch(arr, (64, 88, 124, WORK), front_dx, front_dy)
    return arr


def attack_frame(key: np.ndarray, i: int) -> np.ndarray:
    # F0 蓄力後縮 → F1 起衝 → F2 關鍵衝撞 → F3 前送 → F4 落地回穩
    params = [(-5, 1), (-2, -2), (0, 0), (5, -1), (2, 2)]
    dx, dy = params[i]
    return shift_all(key, dx, dy)


def hurt_frame(key: np.ndarray, i: int) -> np.ndarray:
    # F0 受擊瞬間 → F1 後仰 → F2 抖動 → F3 回穩
    params = [(0, 0, 0), (-4, -2, 2), (2, 0, -1), (0, 1, 0)]
    dx, dy, tail_dy = params[i]
    arr = shift_all(key, dx, dy)
    if tail_dy:
        shift_patch(arr, (4, 46, 40, 88), 0, tail_dy)
    return arr


def death_frame(key: np.ndarray, i: int) -> np.ndarray:
    # F0 倒地 → F1 下沉 → F2 有序抖動淡出 → F3 近乎消散
    arr = shift_all(key, 0, [0, 1, 2, 3][i])
    keep = [1.0, 0.92, 0.48, 0.12][i]
    return fade_dither(arr, keep) if keep < 1.0 else arr


def calc_anchor(key: np.ndarray) -> tuple[int, int]:
    """以關鍵幀計算固定錨點，讓派生幀的整體位移（衝鋒／後仰／上下起伏）不被逐幀置中抵消。"""
    im = Image.fromarray(key, "RGBA").resize((FRAME, FRAME), Image.NEAREST)
    a = np.asarray(im)
    ys, xs = np.where(a[:, :, 3] > 0)
    dy = int(BASELINE - (ys.max() + 1))
    dx = int(FRAME // 2 - (xs.min() + xs.max() + 1) / 2)
    return dx, dy


def to_game_frame(arr: np.ndarray, anchor: tuple[int, int]) -> Image.Image:
    """放大到 768²，套用固定錨點對齊基線 y=664 與水平中心。"""
    im = Image.fromarray(arr, "RGBA").resize((FRAME, FRAME), Image.NEAREST)
    a = np.asarray(im)
    dx, dy = anchor
    out = np.zeros_like(a)
    ty0, ty1 = max(0, dy), min(FRAME, FRAME + dy)
    tx0, tx1 = max(0, dx), min(FRAME, FRAME + dx)
    sy0, sy1 = ty0 - dy, ty1 - dy
    sx0, sx1 = tx0 - dx, tx1 - dx
    out[ty0:ty1, tx0:tx1] = a[sy0:sy1, sx0:sx1]
    return Image.fromarray(out, "RGBA")


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    builders = {"move": move_frame, "attack": attack_frame, "hurt": hurt_frame, "death": death_frame}
    manifest, qa = [], {}
    for action, n in FRAME_COUNTS.items():
        key = load_key(action)
        anchor = calc_anchor(key)
        frames = [to_game_frame(builders[action](key, i), anchor) for i in range(n)]
        sheet = Image.new("RGBA", (FRAME * n, FRAME), (0, 0, 0, 0))
        for i, fr in enumerate(frames):
            sheet.alpha_composite(fr, (i * FRAME, 0))
        path = OUT / f"boar_{action}.png"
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
            "file": f"boar_{action}.png", "action": action, "frames": n,
            "source": f"{PICKS[action][0]} seed {PICKS[action][1]}",
            "sheet": "res://assets/sprites/" + f"boar_{action}.png",
        })
        print(action, qa[action], flush=True)
    (OUT / "manifest.json").write_text(json.dumps({"version": "boar_v1_assembled", "entries": manifest}, ensure_ascii=False, indent=2), encoding="utf-8")
    (OUT / "QA_boar_v1.json").write_text(json.dumps(qa, ensure_ascii=False, indent=2), encoding="utf-8")
    print("DONE ->", OUT)


if __name__ == "__main__":
    main()
