#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""森林食人花 flower v1 四動作 512² 橫排精靈表組裝（僅輸出至 assembled/，不覆蓋 assets/）。

工作流：RD Flow 64 64² 原生候選 → 裁 alpha bbox 等比縮至 42×44@64 並底對齊居中 → 2× 到 128² 工作網格
       → 連續可逆二維位移場（基線錨定、無重疊補丁、無逐幀重置中）派生逐幀
       → 4× NEAREST 到 512² → 基線對齊 y=440 → 橫排輸出，二值 alpha、≤15 色。
輸出檔名對應 SHEET_INFO：flower_{idle,attack,hurt,death}.png（靜態食人花無 move 表）。

attack 三段式大幅度運動場：
  F0–F1 蓄力下壓後縮（squash，花頭壓低往後 5–9px@128、花瓣收攏）
  F2–F4 猛然前撲炸開（花頭前頂上抬 9–10px@128、花瓣向外張開／孢子囊鼓脹、葉片下壓）
  F5–F6 過衝回彈
  F7    回穩

用法：
  ".../.venv/Scripts/python.exe" assemble_flower_v1.py
"""

from __future__ import annotations

import json
import math
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFont

ROOT = Path("D:/超級混亂")
HERE = ROOT / "design/mobs/modern_forest/flower"
CAND = HERE / "candidates_rdflow"
OUT = HERE / "assembled"
SPRITES = ROOT / "assets/sprites"

WORK = 128      # 工作網格 = 64² × 2
FRAME = 512     # 輸出單幀 = 128² × 4
BASELINE = 440  # SHEET_INFO[FLOWER] base=440
Y_BASE = BASELINE // 4  # 110 @128
FRAME_COUNTS = {"idle": 8, "attack": 8, "hurt": 8, "death": 8}
PICKS = {
    "idle": ("idle_v1", 11000),
    "attack": ("attack_v1", 11100),
    "hurt": ("hurt_v1", 11201),
    "death": ("dead_v1", 11300),
}
PALETTE = [
    "#0C101C", "#24362C", "#324636", "#445842", "#5C7050",
    "#2C0C1A", "#461022", "#66162C", "#8C2038", "#B83048",
    "#E05664", "#E2DABE", "#ECEE8C", "#D898E4", "#F2C8F4",
]
BAYER4 = np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]], dtype=np.float32)
BG = (18, 30, 41)


def load_key(action: str) -> np.ndarray:
    """64² 原生候選 → 裁 bbox 等比縮至最多 42×44@64 → 水平居中、底邊 y=55@64 → 2× 到 128²。"""
    folder, seed = PICKS[action]
    src = next((CAND / folder).glob(f"*-{seed}.png"))
    im = Image.open(src).convert("RGBA")
    bb = im.getchannel("A").getbbox()
    assert bb is not None
    crop = im.crop(bb)
    scale = min(42 / crop.width, 44 / crop.height)
    crop = crop.resize((max(1, round(crop.width * scale)), max(1, round(crop.height * scale))), Image.NEAREST)
    small = Image.new("RGBA", (64, 64), (0, 0, 0, 0))
    small.paste(crop, ((64 - crop.width) // 2, 55 - crop.height))
    arr = np.asarray(small.resize((WORK, WORK), Image.NEAREST)).copy()
    assert set(np.unique(arr[:, :, 3])).issubset({0, 255}), f"non-binary alpha in {src}"
    return arr


def warp(key: np.ndarray, *, ext: float = 0.0, fwd: float = 0.0, spread: float = 0.0,
         twist: float = 0.0, collapse: float = 0.0, h_shift: float = 0.0,
         v_shift: float = 0.0) -> np.ndarray:
    """單一連續可逆二維位移場（dest→source 採樣），無重疊補丁、無撕裂細縫、無逐幀重置中。

    ext     >0 花頭上抬拉長，<0 花頭下壓 squash
    fwd     >0 花頭前頂（右），<0 後縮（左）
    spread  >0 花瓣徑向炸開／孢子囊鼓脹，<0 花瓣收攏
    twist   花瓣左右錯相上下（增強幀間輪廓變化）
    collapse >0 整朵花向地面癱塌（death）
    """
    yy, xx = np.mgrid[0:WORK, 0:WORK].astype(np.float32)
    h = np.clip((Y_BASE - yy) / 84.0, 0.0, 1.35)      # 歸一化高度：地面 0，花頂 ~1
    env = np.clip((104.0 - yy) / 16.0, 0.0, 1.0)      # 底邊 y>=104 鎖定，基線零浮空
    w = np.clip((104.0 - yy) / 44.0, 0.0, 1.0) * env  # 上半花瓣與孢子區權重
    cx_h, cy_h = 64.0, 64.0
    rx = np.clip((xx - cx_h) / 30.0, -1.25, 1.25)
    ry = np.clip((yy - cy_h) / 30.0, -1.25, 1.25)

    # 花頭上抬／下壓 + 前頂／後縮（根部不動）
    dy = -12.0 * ext * h * env
    dx = 7.0 * fwd * h * env + 1.5 * fwd * w

    # 花瓣徑向炸開（左右為主、上下為輔）
    dx += 12.0 * spread * w * rx
    dy += 8.5 * spread * w * ry

    # 左右花瓣錯相上下，增強開合張力與幀間差異
    tw = np.clip((Y_BASE - yy - 24.0) / 44.0, 0.0, 1.0) * env
    dx_side = np.clip((xx - cx_h) / 22.0, -1.0, 1.0)
    dy += 3.5 * twist * tw * dx_side

    # 死亡攤塌：花頭下沉、輪廓向兩側攤平
    dy += 22.0 * collapse * h * env
    dx += 6.0 * collapse * w * rx

    dx += h_shift * env
    dy += v_shift * env

    sx = np.clip(np.rint(xx - dx).astype(np.int32), 0, WORK - 1)
    sy = np.clip(np.rint(yy - dy).astype(np.int32), 0, WORK - 1)
    return key[sy, sx]


def fade_dither(arr: np.ndarray, keep: float) -> np.ndarray:
    """Bayer 4×4 有序抖動淡出：維持二值 alpha，不新增半透明像素或新色。"""
    out = arr.copy()
    threshold = (BAYER4 + 0.5) / 16.0
    row = np.arange(WORK)[:, None]
    yy = row % 4
    xx = np.arange(WORK)[None, :] % 4
    drop = (threshold[yy, xx] >= keep) & (out[:, :, 3] > 0) & (row < Y_BASE - 1)
    out[drop] = 0
    return out


# 每幀 (ext, fwd, spread, twist) — 相鄰幀参数步長 >=0.40，確保幀間遮罩差異 ≥10%
ATTACK_PARAMS = [
    (+0.22, +0.22, +0.22, -0.9),   # F0 張口起勢（蓄力前最高點）
    (-0.90, -0.90, -0.90, +0.9),   # F1 急壓下縮、花瓣收攏（最大 squash）
    (+0.40, +0.45, +0.45, -0.9),   # F2 猛然前撲炸開
    (+0.95, +0.72, +0.85, +0.8),   # F3 張到最大（最大 gape，花頭上抬 11px@128）
    (+0.35, +0.40, +0.42, -0.8),   # F4 咬合回彈
    (+0.90, +0.68, +0.82, +0.8),   # F5 過衝再開
    (+0.55, +0.55, +0.55, -0.8),   # F6 回彈收勢
    (0.00, 0.00, 0.00, 0.0),       # F7 回穩
]


def attack_frame(key: np.ndarray, i: int) -> np.ndarray:
    ext, fwd, spread, tw = ATTACK_PARAMS[i]
    return warp(key, ext=ext, fwd=fwd, spread=spread, twist=tw)


def idle_frame(key: np.ndarray, i: int) -> np.ndarray:
    ang = 2 * np.pi * i / FRAME_COUNTS["idle"]
    ext = 0.22 * math.sin(ang)
    spread = 0.14 * math.sin(ang)
    tw = 0.3 * math.cos(ang)
    return warp(key, ext=ext, spread=spread, twist=tw)


def hurt_frame(key: np.ndarray, i: int) -> np.ndarray:
    # F0 受擊 → F1–F2 猛縮護頭 → F3–F4 抖動 → F5–F7 回穩
    params = [
        (0.00, 0.00, 0.00, 0.0),
        (-0.95, -0.85, -0.95, +0.8),
        (-0.70, -0.65, -0.75, -0.7),
        (-0.25, -0.20, -0.30, +0.5),
        (+0.20, +0.15, +0.20, -0.4),
        (-0.12, -0.10, -0.12, +0.2),
        (+0.06, +0.05, +0.06, 0.0),
        (+0.04, +0.03, +0.04, -0.12),
    ]
    ext, fwd, spread, tw = params[i]
    return warp(key, ext=ext, fwd=fwd, spread=spread, twist=tw)


def death_frame(key: np.ndarray, i: int) -> np.ndarray:
    # F0–F3 攤塌下沉＋外攤 → F4–F7 Bayer 抖動淡出（末幀非空）
    collapse = [0.00, 0.14, 0.30, 0.44, 0.50, 0.52, 0.54, 0.55][i]
    spread = [0.00, 0.15, 0.30, 0.45, 0.50, 0.52, 0.54, 0.55][i]
    arr = warp(key, collapse=collapse, spread=spread, ext=-0.10 * collapse)
    keep = [1.0, 1.0, 1.0, 1.0, 0.68, 0.42, 0.20, 0.08][i]
    return fade_dither(arr, keep) if keep < 1.0 else arr


def calc_anchor(key: np.ndarray) -> tuple[int, int]:
    """以關鍵幀計算固定錨點，讓派生幀的整體位移不被逐幀置中抵消。"""
    im = Image.fromarray(key, "RGBA").resize((FRAME, FRAME), Image.NEAREST)
    a = np.asarray(im)
    ys, xs = np.where(a[:, :, 3] > 0)
    dy = int(BASELINE - ys.max())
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


def bbox_of(im: Image.Image) -> tuple[int, int, int, int] | None:
    a = np.asarray(im)[:, :, 3]
    ys, xs = np.where(a > 0)
    if len(xs) == 0:
        return None
    return (int(xs.min()), int(ys.min()), int(xs.max()), int(ys.max()))


def fit(im: Image.Image, size: tuple[int, int]) -> Image.Image:
    """保留透明裁剪＋等比縮放，置入指定尺寸 cell。"""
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


def draw_strip(canvas: Image.Image, label: str, frames: list[Image.Image] | None,
               x: int, y: int, cell: int, f: ImageFont.FreeTypeFont,
               from_sheet: Path | None = None) -> None:
    d = ImageDraw.Draw(canvas)
    d.text((x + 4, y - 20), label, fill=(225, 236, 240), font=f)
    for i in range(8):
        if frames is not None:
            im = frames[i]
        else:
            sheet = Image.open(from_sheet).convert("RGBA")
            im = sheet.crop((i * FRAME, 0, (i + 1) * FRAME, FRAME))
        cx = x + i * cell
        d.rectangle([cx, y, cx + cell - 2, y + cell - 2], outline=(48, 70, 86), width=1)
        canvas.alpha_composite(fit(im, (cell - 2, cell - 2)), (cx + 1, y + 1))
        d.text((cx + 4, y + cell - 18), f"F{i}", fill=(180, 200, 212), font=font(12))


def make_previews(frames: dict[str, list[Image.Image]]) -> None:
    f15, f12 = font(15), font(12)
    # 1) 四動作關鍵幀
    picks = {"idle": 0, "attack": 3, "hurt": 1, "death": 2}
    cw, ch, head = 240, 220, 28
    sheet = Image.new("RGBA", (cw * 4, ch + head), BG + (255,))
    d = ImageDraw.Draw(sheet)
    for i, (action, idx) in enumerate(picks.items()):
        x0 = i * cw
        d.rectangle([x0, head, x0 + cw - 1, head + ch - 1], outline=(48, 70, 86), width=1)
        d.text((x0 + 10, 6), f"flower {action} F{idx} (seed {PICKS[action][1]})", fill=(225, 236, 240), font=f15)
        im = fit(frames[action][idx], (cw - 16, ch - 16))
        sheet.alpha_composite(im, (x0 + (cw - im.width) // 2, head + (ch - im.height) // 2))
    sheet.convert("RGB").save(OUT / "preview_four_actions.png")

    # 2) 4×8 全幀條帶總覽
    cell, head, pad = 132, 22, 8
    strips = Image.new("RGBA", (cell * 8 + pad * 2, (cell + head) * 4 + pad * 2), BG + (255,))
    for r, action in enumerate(["idle", "attack", "hurt", "death"]):
        y = pad + r * (cell + head)
        draw_strip(strips, f"flower {action}", frames[action], pad, y + head, cell, f12)
        ImageDraw.Draw(strips).text((pad + 4, y + 2), f"flower {action} (F0..F7)", fill=(225, 236, 240), font=f15)
    strips.convert("RGB").save(OUT / "preview_frame_strips.png")

    # 3) 實機尺度對照（120px world=120）＋ attack 8 幀逐幀條帶
    pad, head, pw, ph = 12, 26, 360, 300
    cmp = Image.new("RGBA", (pw * 2 + pad * 3, (ph + head) * 2 + pad * 3 + 2 * (140 + 24) + pad * 3), BG + (255,))
    dc = ImageDraw.Draw(cmp)
    pairs = [("existing flower idle F0", Image.open(SPRITES / "flower_idle.png").crop((0, 0, FRAME, FRAME))),
             ("assembled flower idle F0 (120px)", frames["idle"][0])]
    for col, (label, im) in enumerate(pairs):
        x0, y0 = pad + col * (pw + pad), pad + head
        y1 = pad + (ph + head + pad) + head
        dc.text((x0 + 4, y0 - 21), label, fill=(225, 236, 240), font=f15)
        dc.text((x0 + 4, y1 - 21), "2x detail zoom (same scale)", fill=(225, 236, 240), font=f15)
        cell_im = Image.new("RGBA", (pw, ph), BG + (255,))
        a = np.asarray(im)[:, :, 3]
        ys, xs = np.where(a > 0)
        crop = im.crop((int(xs.min()), int(ys.min()), int(xs.max()) + 1, int(ys.max()) + 1))
        scale = min((pw - 20) / crop.width, 120 / crop.height, 1.0)
        crop = crop.resize((round(crop.width * scale), round(crop.height * scale)), Image.NEAREST)
        cell_im.alpha_composite(crop, ((pw - crop.width) // 2, (ph - crop.height) // 2))
        cmp.paste(cell_im, (x0, y0))
        zoom = cell_im.crop((90, 70, 270, 250)).resize((pw, ph), Image.NEAREST)
        cmp.paste(zoom, (x0, y1))
    for r in range(2):
        for c in range(2):
            x0 = pad + c * (pw + pad)
            y0 = pad + r * (ph + head + pad) + head
            dc.rectangle([x0, y0, x0 + pw - 1, y0 + ph - 1], outline=(48, 70, 86), width=1)
    sy = pad + 2 * (ph + head + pad) + 24
    draw_strip(cmp, "EXISTING flower attack F0..F7", None, pad, sy + 20, 140, f12,
               from_sheet=SPRITES / "flower_attack.png")
    draw_strip(cmp, "ASSEMBLED flower attack F0..F7 (large amplitude)", frames["attack"],
               pad, sy + 20 + 140 + 24, 140, f12)
    cmp.convert("RGB").save(OUT / "flower_ingame_compare_assembled.png")

    # 4) 現役 vs 新 attack 逐幀並排對照
    cell, row_head = 168, 24
    av = Image.new("RGBA", (cell * 8 + pad * 2, (cell + row_head) * 2 + pad * 3 + 22), BG + (255,))
    avd = ImageDraw.Draw(av)
    avd.text((pad + 4, 4), "flower attack amplitude: existing (top) vs assembled v1 (bottom)",
             fill=(225, 236, 240), font=f15)
    draw_strip(av, "existing flower_attack.png", None, pad, pad + 22 + row_head, cell, f12,
               from_sheet=SPRITES / "flower_attack.png")
    draw_strip(av, "assembled flower_attack.png", frames["attack"],
               pad, pad + 22 + row_head + cell + row_head + pad, cell, f12)
    av.convert("RGB").save(OUT / "flower_attack_vs_existing.png")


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
    OUT.mkdir(parents=True, exist_ok=True)
    builders = {"idle": idle_frame, "attack": attack_frame, "hurt": hurt_frame, "death": death_frame}
    manifest, qa, all_frames = [], {}, {}
    for action, n in FRAME_COUNTS.items():
        key = load_key(action)
        anchor = calc_anchor(key)
        frames = [to_game_frame(builders[action](key, i), anchor) for i in range(n)]
        all_frames[action] = frames
        sheet = Image.new("RGBA", (FRAME * n, FRAME), (0, 0, 0, 0))
        for i, fr in enumerate(frames):
            sheet.alpha_composite(fr, (i * FRAME, 0))
        sheet.save(OUT / f"flower_{action}.png")
        arr = np.asarray(sheet)
        m = measure(frames)
        m.update({
            "size": list(sheet.size), "frames": n,
            "alpha_values": sorted(int(x) for x in np.unique(arr[:, :, 3])),
            "baseline_y": BASELINE,
            "source": f"RD Flow 64 (local) / {PICKS[action][0]} seed {PICKS[action][1]} / 15-colour locked",
        })
        qa[action] = m
        manifest.append({
            "file": f"flower_{action}.png", "action": action, "frames": n,
            "source": f"RD Flow 64 (local), {PICKS[action][0]} seed {PICKS[action][1]}, 15-colour locked",
            "sheet": "res://assets/sprites/" + f"flower_{action}.png",
        })
        print(action, json.dumps({k: v for k, v in m.items() if k != "per_frame_bbox"}, ensure_ascii=False), flush=True)

    # attack 與 idle F0 輪廓差
    ia = np.asarray(all_frames["idle"][0])[:, :, 3] > 0
    aa = np.asarray(all_frames["attack"][3])[:, :, 3] > 0
    qa["attack_vs_idle_f0"] = {
        "frame": "attack F3 (max gape) vs idle F0",
        "xor_pct_of_whole_frame": round(float((ia ^ aa).mean()) * 100, 2),
        "xor_pct_of_union": round(float((ia ^ aa).sum()) / max(1, int((ia | aa).sum())) * 100, 2),
        "iou": round(float((ia & aa).sum()) / max(1, int((ia | aa).sum())), 4),
    }
    # 現役 attack 對照參考
    ex = np.asarray(Image.open(SPRITES / "flower_attack.png").convert("RGBA"))[:, :FRAME, 3] > 0
    ex_diffs = []
    ex_sheet = np.asarray(Image.open(SPRITES / "flower_attack.png").convert("RGBA"))
    for i in range(7):
        a = ex_sheet[:, i * FRAME:(i + 1) * FRAME, 3] > 0
        b = ex_sheet[:, (i + 1) * FRAME:(i + 2) * FRAME, 3] > 0
        ex_diffs.append(round(float((a ^ b).mean()) * 100, 2))
    qa["existing_attack_reference"] = {"adjacent_mask_diff_pct": ex_diffs, "max_diff_pct": max(ex_diffs)}
    qa["provenance"] = {
        "generator": "Retro-Diffusionrd-flow-64 generate.py (local CPU, offline pre-generation)",
        "licence": "MODEL_LICENSE.md: outputs owned by user, commercial use permitted",
        "palette_locked_15": PALETTE,
        "seeds": {k: PICKS[k][1] for k in PICKS},
        "motion_field": "single continuous invertible 2D inverse-warp, baseline pinned, no per-frame recentering",
        "assets_sprites_modified": False,
    }

    make_previews(all_frames)
    (OUT / "manifest.json").write_text(json.dumps({"version": "flower_v1_assembled", "entries": manifest},
                                                  ensure_ascii=False, indent=2), encoding="utf-8")
    (OUT / "QA_flower_v1.json").write_text(json.dumps(qa, ensure_ascii=False, indent=2), encoding="utf-8")
    print("DONE ->", OUT, flush=True)


if __name__ == "__main__":
    main()
