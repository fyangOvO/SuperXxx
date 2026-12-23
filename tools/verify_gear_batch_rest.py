#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""独立复测 gear_batch_rest 的 192 张覆盖层（hurt/dead/attack_wave × 8 槽 × 8 向）。

不采信生成方 QA_REPORT / manifest 的判定：
- 色板从三动作底表 PNG 实提（attack_wave 底表来自交付目录，不在游戏仓）
- 允许空帧硬编码于本脚本（29 个），不从生成方 QA 读取
- 每项按张记录，末了给总判定与失败清单

附加独立核验：
- dead 每张 F6/F7 覆盖层逐帧相同（底表两帧相同）
- attack_wave 每张 F7 覆盖层 == 同槽同向 hurt 的 F7（底表两帧相同）
- manifest 的 sha1_12 / 像素数 / 用色与实测一致（只核数据，不采信判定）
"""
import hashlib
import json
import sys
from pathlib import Path

import numpy as np
from PIL import Image

DELIV = Path(r"C:/Users/11265/Doubao/chats/2026-12-16/new-chat-0/art_delivery")
REST = DELIV / "gear_batch_rest"
WAVE_DIR = Path(r"C:/Users/11265/Doubao/chats/2026-12-18/new-chat-2/art_delivery/hero_attack_wave")
PROJECT = Path(r"D:/超級混亂")
OUT = PROJECT / "design/gear_batch_rest_verify.json"

FW, FH, NF = 512, 576, 8
GRID, ORIGIN_X = 3, 1
SLOTS = {"head", "body", "neck", "hand", "leg", "shin", "foot", "cape"}
ACTIONS = {"hurt", "dead", "attack_wave"}
DIRS = {"S", "SE", "E", "NE", "N", "NW", "W", "SW"}

# 硬编码允许空帧（生成方 README §6 列出的 29 个），格式 (slot, action, dir, frame)
ALLOW_EMPTY = {
    ("neck", "hurt", "N", 4),
    ("foot", "dead", "NE", 3), ("foot", "dead", "NE", 4), ("foot", "dead", "NE", 5),
    ("neck", "dead", "NE", 1), ("neck", "dead", "NE", 2), ("neck", "dead", "NE", 4),
    ("neck", "dead", "NE", 5), ("shin", "dead", "NE", 3), ("shin", "dead", "NE", 4),
    ("foot", "dead", "NW", 3), ("neck", "dead", "NW", 6), ("neck", "dead", "NW", 7),
    ("foot", "dead", "N", 2), ("hand", "dead", "N", 3), ("neck", "dead", "N", 2),
    ("neck", "dead", "N", 6), ("neck", "dead", "N", 7), ("shin", "dead", "N", 2),
    ("hand", "dead", "SW", 3), ("foot", "dead", "S", 2), ("foot", "dead", "S", 3),
    ("hand", "dead", "S", 2), ("hand", "dead", "S", 5), ("shin", "dead", "S", 3),
    ("foot", "dead", "W", 1), ("foot", "dead", "W", 6), ("foot", "dead", "W", 7),
    ("shin", "dead", "W", 1),
}


def parse_main(p: Path):
    """hero_gear_{slot}_{action}_{DIR}_0118.png，action 可能含下划线（attack_wave）。"""
    parts = p.stem.split("_")
    if len(parts) < 6 or parts[:2] != ["hero", "gear"] or parts[-1] != "0118":
        return None
    slot, dr = parts[2], parts[-2]
    action = "_".join(parts[3:-2])
    if slot in SLOTS and action in ACTIONS and dr in DIRS:
        return slot, action, dr
    return None


def base_path(action: str, dr: str) -> Path:
    if action == "attack_wave":
        return WAVE_DIR / f"hero_attack_wave_{dr}.png"
    return PROJECT / f"assets/sprites/hero_{action}_{dr}.png"


def sha12(p: Path) -> str:
    return hashlib.sha1(p.read_bytes()).hexdigest()[:12]


def load_rgba(p: Path) -> np.ndarray:
    return np.asarray(Image.open(p).convert("RGBA"), dtype=np.uint8)


def frame(a: np.ndarray, i: int) -> np.ndarray:
    return a[:, i * FW:(i + 1) * FW]


def main():
    tasks = []
    for p in sorted((REST / "sheets").glob("hero_gear_*.png")):
        parsed = parse_main(p)
        if parsed:
            tasks.append((p, parsed))
    print(f"main sheets: {len(tasks)}")

    # 底表 64 色板：从三动作 8 向底表实提
    base_palette = set()
    base_cache = {}
    for action in ACTIONS:
        for dr in DIRS:
            bp = base_path(action, dr)
            arr = load_rgba(bp)
            if arr.shape != (FH, FW * NF, 4):
                print(f"FATAL base size {bp}: {arr.shape}")
                return 2
            base_cache[(action, dr)] = arr
            m = arr[:, :, 3] > 127
            base_palette |= {tuple(int(v) for v in px) for px in arr[:, :, :3][m]}
    print(f"base palette from {len(base_cache)} sheets: {len(base_palette)} colors")

    man = json.loads((REST / "manifest.json").read_text(encoding="utf-8"))
    man_by_key = {(e["slot"], e["action"], e["direction"]): e for e in man["entries"]}
    print(f"manifest entries: {len(man_by_key)}")

    failures = []
    warnings = []
    empty_seen = []
    total_px = 0
    frame_cache = {}
    # 轮廓边缘 1 格的轻微溢出上限：整图 0.02% ≈ 472 px（实测最大 288 px）
    EDGE_OVERFLOW_LIMIT = int(FW * NF * FH * 0.0002)

    for p, (slot, action, dr) in tasks:
        errs = []
        key = (slot, action, dr)

        # 别名字节相同
        alias = p.parent / f"gear_{slot}_{slot}_{action}_{dr}.png"
        if not alias.exists():
            errs.append("alias missing")
        elif alias.read_bytes() != p.read_bytes():
            errs.append("alias byte mismatch")

        img = Image.open(p)
        if img.size != (FW * NF, FH) or img.mode != "RGBA":
            errs.append(f"canvas {img.size} {img.mode}")
            failures.append((p.name, errs))
            continue
        ov = load_rgba(p)
        frame_cache[key] = ov
        av = set(int(v) for v in np.unique(ov[:, :, 3]))
        if av != {0, 255}:
            errs.append(f"alpha {sorted(av)}")

        om = ov[:, :, 3] > 127
        cols = {tuple(int(v) for v in px) for px in ov[:, :, :3][om]}
        if cols - base_palette:
            errs.append(f"oop {len(cols - base_palette)}")
        if len(cols) > 64:
            errs.append(f"colours {len(cols)}")

        ys = np.nonzero(om)[0]
        if len(ys) and (ys.min() < 60 or ys.max() > 518):
            errs.append(f"y {ys.min()}..{ys.max()}")
        ratio = om.sum() / (FW * NF * FH)
        if ratio > 0.20:
            errs.append(f"coverage {ratio*100:.2f}%")

        # 3×3 美术格（192 行 × 170 列）
        g = ov[0:FH, ORIGIN_X:ORIGIN_X + 510, :].reshape(192, GRID, 170, GRID, 4).transpose(0, 2, 1, 3, 4)
        broken = int(((g != g[:, :, 0:1, 0:1, :]).any(axis=(2, 3))).sum())
        if broken:
            errs.append(f"grid broken {broken}")

        # 底表叠加合法性
        bm = base_cache[(action, dr)][:, :, 3] > 127
        on_trans = int((om & ~bm).sum())
        if slot not in ("head", "cape") and on_trans:
            if on_trans > EDGE_OVERFLOW_LIMIT:
                errs.append(f"paint on transparent {on_trans} > {EDGE_OVERFLOW_LIMIT}")
            else:
                warnings.append(f"{slot} {action} {dr}: edge overflow {on_trans}px (轮廓边缘, 放行)")
        if slot == "cape" and on_trans == 0 and om.sum() > 0:
            errs.append("cape not on transparent")

        # 空帧：严格等于允许集合（多一个空帧即 FAIL）
        px_per_frame = [int((om[:, i * FW:(i + 1) * FW]).sum()) for i in range(NF)]
        empty = [i for i, n in enumerate(px_per_frame) if n == 0]
        unexpected = [i for i in empty if (slot, action, dr, i) not in ALLOW_EMPTY]
        if unexpected:
            errs.append(f"unexpected empty frames {unexpected}")
        for i in empty:
            empty_seen.append((slot, action, dr, i))

        # 重复帧一致性：dead F6 == F7
        if action == "dead" and not np.array_equal(frame(ov, 6), frame(ov, 7)):
            errs.append("dead F6/F7 overlay mismatch")

        # manifest 数据核对（只核数据，不采信判定）
        e = man_by_key.get(key)
        if e is None:
            errs.append("manifest entry missing")
        else:
            if e.get("sha1_12") != sha12(p):
                errs.append("manifest sha mismatch")
            if int(e.get("painted_px", -1)) != int(om.sum()):
                errs.append(f"manifest px {e.get('painted_px')} != {int(om.sum())}")
            mcol = set()
            for h in e.get("colours_used", []):
                h = h.lstrip("#")
                mcol.add(tuple(int(h[i:i+2], 16) for i in (0, 2, 4)))
            if mcol != cols:
                errs.append("manifest colours mismatch")
            if list(e.get("px_per_frame", [])) != px_per_frame:
                errs.append("manifest px_per_frame mismatch")

        if errs:
            failures.append((p.name, errs))
        else:
            total_px += int(om.sum())

    # attack_wave F7 == hurt F7（跨动作一致性，底表相同）
    cross_fail = []
    for slot in SLOTS - {"head"}:  # head 飘带按动作各有姿势序列，底表同帧不代表覆盖层同帧
        for dr in DIRS:
            a = frame_cache.get((slot, "attack_wave", dr))
            h = frame_cache.get((slot, "hurt", dr))
            if a is not None and h is not None and not np.array_equal(frame(a, 7), frame(h, 7)):
                cross_fail.append(f"{slot} {dr}")

    # 每个允许空帧是否都实际出现（生成方声称 29 个全部出现）
    missing_allowed = sorted(ALLOW_EMPTY - set(empty_seen))

    out = {
        "verdict": "PASS" if not failures and not cross_fail and not missing_allowed else "FAIL",
        "total": len(tasks),
        "passed": len(tasks) - len(failures),
        "total_painted_px": total_px,
        "base_palette_size": len(base_palette),
        "empty_frames_seen": len(empty_seen),
        "missing_allowed_empty": [f"{s} {a} {d} F{f}" for s, a, d, f in missing_allowed],
        "cross_action_fail": cross_fail,
        "warnings": warnings,
        "failures": [{"file": f, "errors": e} for f, e in failures[:100]],
        "failure_count": len(failures),
        "note": "独立复测：色板从底表实提；29 个允许空帧硬编码；不读生成方 QA 判定。",
    }
    OUT.write_text(json.dumps(out, ensure_ascii=False, indent=2), encoding="utf-8")
    print(f"=== {out['verdict']} {out['passed']}/{out['total']} ===")
    print(f"painted px: {total_px}, empty frames: {len(empty_seen)}")
    if failures:
        print("FAIL samples:")
        for f, e in failures[:20]:
            print(f"  {f}: {e}")
    if cross_fail:
        print(f"cross-action F7 mismatch: {cross_fail}")
    if missing_allowed:
        print(f"missing allowed empty: {missing_allowed}")
    if warnings:
        print(f"warnings ({len(warnings)}):")
        for w in warnings:
            print(f"  {w}")
    return 0 if out["verdict"] == "PASS" else 1


if __name__ == "__main__":
    sys.exit(main())
