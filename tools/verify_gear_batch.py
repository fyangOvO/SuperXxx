#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""独立复测 S 批(24) + 7dir 批(168) 共 192 张 gear 覆盖层。
不读生成方 QA/manifest 的判定，只从 PNG 像素重算。
每项按张记录，最后给总判定与失败清单。
"""
import hashlib
import json
import sys
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

import numpy as np
from PIL import Image

DELIV = Path(r"C:/Users/11265/Doubao/chats/2026-12-16/new-chat-0/art_delivery")
PROJECT = Path(r"D:/超級混亂")
OUT = PROJECT / "design/gear_batch_verify.json"
FW, FH, NF = 512, 576, 8
GRID, ORIGIN_X = 3, 1

BATCHES = [
    ("S", DELIV / "gear_batch_S"),
    ("7dir", DELIV / "gear_batch_7dir"),
]
SLOTS = {"head", "body", "neck", "hand", "leg", "shin", "foot", "cape"}
ACTIONS = {"walk", "idle", "attack"}
DIRS = {"S", "SE", "E", "NE", "N", "NW", "W", "SW"}


def parse_main(p):
    """hero_gear_{slot}_{action}_{DIR}_0118.png"""
    parts = p.stem.split("_")
    # hero gear slot action DIR 0118
    if len(parts) == 6 and parts[:2] == ["hero", "gear"]:
        return parts[2], parts[3], parts[4]
    return None


def sha12(p):
    return hashlib.sha1(p.read_bytes()).hexdigest()[:12]


def main():
    tasks = []
    for label, d in BATCHES:
        for p in sorted((d / "sheets").glob("hero_gear_*.png")):
            parsed = parse_main(p)
            if parsed:
                tasks.append((label, p, parsed))
    print(f"total main sheets: {len(tasks)}")

    # 底表 64 色板（从所有底表实提）
    base_palette = set()
    for act in ACTIONS:
        for dr in DIRS:
            bp = PROJECT / f"assets/sprites/hero_{act}_{dr}.png"
            arr = np.asarray(Image.open(bp).convert("RGBA"))
            m = arr[:, :, 3] > 127
            base_palette |= {tuple(int(v) for v in px) for px in arr[:, :, :3][m]}
    print(f"base palette colors: {len(base_palette)}")

    failures = []
    per_batch = {label: {"sheets": 0, "px": 0} for label, _ in BATCHES}
    empty_frames = []

    for label, p, (slot, action, dr) in tasks:
        errs = []
        alias = p.parent / f"gear_{slot}_{slot}_{action}_{dr}.png"
        if not alias.exists():
            errs.append("alias missing")
        elif alias.read_bytes() != p.read_bytes():
            errs.append("alias byte mismatch")

        img = Image.open(p)
        if img.size != (4096, 576) or img.mode != "RGBA":
            errs.append(f"canvas {img.size} {img.mode}")
            failures.append((label, p.name, errs))
            continue
        ov = np.asarray(img.convert("RGBA"), dtype=np.uint8)
        av = set(int(v) for v in np.unique(ov[:, :, 3]))
        if av != {0, 255}:
            errs.append(f"alpha {sorted(av)}")

        om = ov[:, :, 3] > 127
        ov_cols = {tuple(int(v) for v in px) for px in ov[:, :, :3][om]}
        if ov_cols - base_palette:
            errs.append(f"oop {len(ov_cols - base_palette)}")
        if len(ov_cols) > 64:
            errs.append(f"colours {len(ov_cols)}")

        ys = np.nonzero(om)[0]
        if len(ys) and (ys.min() < 60 or ys.max() > 518):
            errs.append(f"y {ys.min()}..{ys.max()}")

        ratio = om.sum() / (4096 * 576)
        if ratio > 0.20:
            errs.append(f"coverage {ratio*100:.1f}%")

        # 网格：576/3=192 行 × 510/3=170 列 个 3x3 格（x 从 1 起，跳过第 0 列）
        g = ov[0:576, ORIGIN_X:ORIGIN_X + 510, :].reshape(192, GRID, 170, GRID, 4).transpose(0, 2, 1, 3, 4)
        broken = int(((g != g[:, :, 0:1, 0:1, :]).any(axis=(2, 3))).sum())
        if broken:
            errs.append(f"grid broken {broken}")

        # 底表叠加合法性：head/cape 允许空气；其余只落在底表不透明处
        bp = PROJECT / f"assets/sprites/hero_{action}_{dr}.png"
        base = np.asarray(Image.open(bp).convert("RGBA"), dtype=np.uint8)
        bm = base[:, :, 3] > 127
        on_transparent = int((om & ~bm).sum())
        if slot not in ("head", "cape") and on_transparent:
            errs.append(f"paint on transparent {on_transparent}")
        if slot == "cape" and on_transparent == 0 and om.sum() > 0:
            errs.append("cape not on transparent")

        # 每帧非空（唯一例外 hand SE attack F3）
        px_per_frame = [int((om[:, i*FW:(i+1)*FW]).sum()) for i in range(NF)]
        empty = [i for i, n in enumerate(px_per_frame) if n == 0]
        # 已知允许空帧：S 批 hand×attack×F2、7dir 批 hand×SE×attack×F3
        allowed_empty = (slot == "hand" and action == "attack" and
                         ((label == "S" and empty == [2]) or
                          (label == "7dir" and dr == "SE" and empty == [3])))
        if empty and not allowed_empty:
            errs.append(f"empty frames {empty}")

        if errs:
            failures.append((label, p.name, errs))
        else:
            per_batch[label]["sheets"] += 1
            per_batch[label]["px"] += int(om.sum())
            if empty:
                empty_frames.append(f"{slot} {action} {dr} F{empty}")

    out = {
        "verdict": "PASS" if not failures else "FAIL",
        "total": len(tasks),
        "passed": len(tasks) - len(failures),
        "per_batch": per_batch,
        "base_palette_size": len(base_palette),
        "allowed_empty_frames": empty_frames,
        "failures": [{"batch": b, "file": f, "errors": e} for b, f, e in failures[:100]],
        "failure_count": len(failures),
        "note": "独立复测：色板从底表 PNG 实提；不读生成方 QA/manifest 判定。",
    }
    OUT.write_text(json.dumps(out, ensure_ascii=False, indent=2), encoding="utf-8")
    print(f"=== {out['verdict']} {out['passed']}/{out['total']} ===")
    print("per batch:", json.dumps(per_batch, ensure_ascii=False))
    if failures:
        print("FAIL samples:")
        for b, f, e in failures[:15]:
            print(f"  [{b}] {f}: {e}")
    print(f"allowed empty frames: {empty_frames}")
    return 0 if not failures else 1


if __name__ == "__main__":
    sys.exit(main())
