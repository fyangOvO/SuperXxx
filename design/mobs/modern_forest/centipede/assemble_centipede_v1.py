#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""森林蜈蚣 centipede v1 四動作 512² 橫排精靈表組裝（僅輸出至 assembled/，不覆蓋 assets/）。

關鍵姿態：walk 10000 / attack 10102 / hurt 10200 / dead 10302（RD Flow 64 v1 64² 原生）
工作流：64² 原生 → 裁 alpha bbox 等比縮至 60² 居中（保留觸角／尾端，不裁切）→ 2× 到 128² 工作網格
       → 非重疊條帶局部運動場派生逐幀 → 4× NEAREST 到 512² → 基線對齊 y=440（現役 centipede 表底邊）
       → 橫排輸出，二值 alpha、≤15 色。
輸出檔名對應 SHEET_INFO：centipede_move / centipede_attack / centipede_hurt / centipede_death（centipede_idle 保留現役）。

用法：
  ".../.venv/Scripts/python.exe" assemble_centipede_v1.py
"""

from __future__ import annotations

import json
import math
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFont

ROOT = Path("D:/超級混亂")
HERE = ROOT / "design/mobs/modern_forest/centipede"
CAND = HERE / "candidates_rdflow"
OUT = HERE / "assembled"

WORK = 128      # 工作網格 = 64² × 2
FRAME = 512     # 輸出單幀 = 128² × 4
BASELINE = 440  # 現役 centipede 各表 alpha 底邊（SHEET_INFO base=440）
FRAME_COUNTS = {"move": 8, "attack": 8, "hurt": 8, "death": 8}
PICKS = {
    "move": ("walk_v1", 10000),
    "attack": ("attack_v1", 10102),
    "hurt": ("hurt_v1", 10200),
    "death": ("dead_v1", 10302),
}
BAYER4 = np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]], dtype=np.float32)


def load_key(action: str) -> np.ndarray:
    folder, seed = PICKS[action]
    src = next((CAND / folder).glob(f"*-{seed}.png"))
    im = Image.open(src).convert("RGBA")
    bb = im.getchannel("A").getbbox()
    assert bb is not None
    crop = im.crop(bb)
    scale = min(60 / crop.width, 60 / crop.height)
    crop = crop.resize((round(crop.width * scale), round(crop.height * scale)), Image.NEAREST)
    small = Image.new("RGBA", (64, 64), (0, 0, 0, 0))
    small.paste(crop, ((64 - crop.width) // 2, (64 - crop.height) // 2))
    arr = np.asarray(small.resize((WORK, WORK), Image.NEAREST)).copy()
    assert set(np.unique(arr[:, :, 3])).issubset({0, 255})
    return arr


def shift_patch(arr: np.ndarray, box: tuple[int, int, int, int], dx: int, dy: int) -> None:
    """在矩形區塊內做整數位移，空出邊緣以 clamp 採樣補滿，避免撕裂細縫。"""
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
    arr = shift_all(key, 0, 0)
    # 多足沿軀幹由左至右波浪式交替抬起（非重疊縱向條帶，避免二次位移細縫）
    bands = [(4, 34), (35, 64), (65, 94), (95, 124)]
    for k, (x0, x1) in enumerate(bands):
        a = ang + k * math.pi / 2
        dy = -max(0, round(2.0 * math.sin(a)))
        dx = round(1.5 * math.cos(a))
        shift_patch(arr, (x0, 74, x1, WORK), dx, dy)
    # 上半背甲分段微幅起伏，強化蠕動波浪感
    for k, (x0, x1) in enumerate(bands):
        a = ang + k * math.pi / 2
        shift_patch(arr, (x0, 14, x1, 72), 0, round(1.0 * math.cos(a)))
    return arr


def attack_frame(key: np.ndarray, i: int) -> np.ndarray:
    # F0–F1 蓄力 → F2–F5 頭端昂起前衝 → F6 壓低 → F7 回穩
    params = [(-2, 1), (-1, 0), (0, -1), (1, -1), (2, -1), (2, 0), (1, 1), (0, 0)]
    dx, dy = params[i]
    arr = shift_all(key, dx, dy)
    if i in (2, 3, 4, 5):
        # 右端黃綠頭與觸角再前頂上揚 1px
        shift_patch(arr, (88, 12, 126, 88), 1, -1)
    return arr


def hurt_frame(key: np.ndarray, i: int) -> np.ndarray:
    # F0 受擊 → F1–F2 頭端縮回 → F3–F4 足部外張抖動 → F5–F7 回穩
    params = [(0, 0), (-2, -1), (-3, -1), (-1, 0), (1, 0), (1, 1), (1, 0), (0, 0)]
    dx, dy = params[i]
    arr = shift_all(key, dx, dy)
    if i in (1, 2, 3):
        shift_patch(arr, (88, 14, 126, 92), -1, 1)
        shift_patch(arr, (4, 74, 62, WORK), -1, 0)
    return arr


def death_frame(key: np.ndarray, i: int) -> np.ndarray:
    # F0 癱倒 → F1–F3 下沉 → F4–F7 有序抖動淡出
    arr = shift_all(key, 0, [0, 1, 1, 2, 2, 3, 3, 3][i])
    keep = [1.0, 0.95, 0.84, 0.66, 0.46, 0.26, 0.10, 0.05][i]
    return fade_dither(arr, keep) if keep < 1.0 else arr


def calc_anchor(key: np.ndarray) -> tuple[int, int]:
    """以關鍵幀計算固定錨點，讓派生幀的整體位移不被逐幀置中抵消。"""
    im = Image.fromarray(key, "RGBA").resize((FRAME, FRAME), Image.NEAREST)
    a = np.asarray(im)
    ys, xs = np.where(a[:, :, 3] > 0)
    dy = int(BASELINE - (ys.max() + 1))
    dx = int(FRAME // 2 - (xs.min() + xs.max() + 1) / 2)
    return dx, dy


def to_game_frame(arr: np.ndarray, anchor: tuple[int, int]) -> Image.Image:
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


def font(size: int):
    for p in ["C:/Windows/Fonts/arial.ttf"]:
        if Path(p).exists():
            return ImageFont.truetype(p, size)
    return ImageFont.load_default()


def make_previews(frames: dict[str, list[Image.Image]]) -> None:
    picks = {"move": 0, "attack": 4, "hurt": 1, "death": 0}
    cw, ch, head = 240, 200, 28
    sheet = Image.new("RGBA", (cw * 4, ch + head), (18, 30, 41, 255))
    d = ImageDraw.Draw(sheet)
    f = font(15)
    for i, (action, idx) in enumerate(picks.items()):
        x0 = i * cw
        d.rectangle([x0, head, x0 + cw - 1, head + ch - 1], outline=(48, 70, 86), width=1)
        d.text((x0 + 10, 6), f"centipede {action} F{idx} (seed {PICKS[action][1]})",
               fill=(225, 236, 240), font=f)
        im = frames[action][idx].copy()
        im.thumbnail((cw - 16, ch - 16), Image.NEAREST)
        sheet.alpha_composite(im, (x0 + (cw - im.width) // 2, head + (ch - im.height) // 2))
    sheet.convert("RGB").save(OUT / "preview_four_actions.png")

    # 現役 vs 組裝：120px 實機尺度（SHEET_INFO world=120）+ 2× 細節
    pad, head = 12, 26
    pw, ph = 360, 300
    w, h = pw * 2 + pad * 3, (ph + head) * 2 + pad * 3
    cmp = Image.new("RGBA", (w, h), (18, 30, 41, 255))
    dc = ImageDraw.Draw(cmp)
    pairs = [("existing centipede idle F0", Image.open(ROOT / "assets/sprites/centipede_idle.png").crop((0, 0, FRAME, FRAME))),
             ("assembled centipede move F0 (120px)", frames["move"][0])]
    for col, (label, im) in enumerate(pairs):
        x0, y0 = pad + col * (pw + pad), pad + head
        y1 = pad + (ph + head + pad) + head
        dc.text((x0 + 4, y0 - 21), label, fill=(225, 236, 240), font=f)
        dc.text((x0 + 4, y1 - 21), "2x detail zoom (same scale)", fill=(225, 236, 240), font=f)
        cell = Image.new("RGBA", (pw, ph), (18, 30, 41, 255))
        a = np.asarray(im)[:, :, 3]
        ys, xs = np.where(a > 0)
        crop = im.crop((int(xs.min()), int(ys.min()), int(xs.max()) + 1, int(ys.max()) + 1))
        scale = min((pw - 20) / crop.width, 120 / crop.height, 1.0)
        crop = crop.resize((round(crop.width * scale), round(crop.height * scale)), Image.NEAREST)
        cell.alpha_composite(crop, ((pw - crop.width) // 2, (ph - crop.height) // 2))
        cmp.paste(cell, (x0, y0))
        zoom = cell.crop((90, 70, 270, 250)).resize((pw, ph), Image.NEAREST)
        cmp.paste(zoom, (x0, y1))
    for r in range(2):
        for c in range(2):
            x0 = pad + c * (pw + pad)
            y0 = pad + r * (ph + head + pad) + head
            dc.rectangle([x0, y0, x0 + pw - 1, y0 + ph - 1], outline=(48, 70, 86), width=1)
    cmp.convert("RGB").save(OUT / "centipede_ingame_compare_assembled.png")


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    builders = {"move": move_frame, "attack": attack_frame, "hurt": hurt_frame, "death": death_frame}
    manifest, qa, all_frames = [], {}, {}
    for action, n in FRAME_COUNTS.items():
        key = load_key(action)
        anchor = calc_anchor(key)
        frames = [to_game_frame(builders[action](key, i), anchor) for i in range(n)]
        all_frames[action] = frames
        sheet = Image.new("RGBA", (FRAME * n, FRAME), (0, 0, 0, 0))
        for i, fr in enumerate(frames):
            sheet.alpha_composite(fr, (i * FRAME, 0))
        path = OUT / f"centipede_{action}.png"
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
            "file": f"centipede_{action}.png", "action": action, "frames": n,
            "source": f"{PICKS[action][0]} seed {PICKS[action][1]}",
            "sheet": "res://assets/sprites/" + f"centipede_{action}.png",
        })
        print(action, qa[action], flush=True)
    make_previews(all_frames)
    (OUT / "manifest.json").write_text(json.dumps({"version": "centipede_v1_assembled", "entries": manifest}, ensure_ascii=False, indent=2), encoding="utf-8")
    (OUT / "QA_centipede_v1.json").write_text(json.dumps(qa, ensure_ascii=False, indent=2), encoding="utf-8")
    print("DONE ->", OUT)


if __name__ == "__main__":
    main()
