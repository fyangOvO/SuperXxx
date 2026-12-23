#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""独立复测 gear_batch_variants：27 代码 × 6 动作 × 8 向 = 1296 张覆盖层。

不采信生成方 QA/manifest 判定：
- 色板从 48 张底表 PNG 实提 64 色
- 空帧口径：变体空帧必须是 v1 同 (slot,action,dir) 实算空帧集合的子集
- 逐张核尺寸/alpha/色板/3x3网格/y范围/覆盖率/manifest(sha,px,px_per_frame,colours,n_colours,variants,base_indices)
- 文件集合与 manifest 1:1；共用别名 variants_sharing_one_file 与 vtable 一致
"""
import hashlib
import json
import sys
from pathlib import Path

import numpy as np
from PIL import Image

DELIV = Path(r"C:/Users/11265/Doubao/chats/2026-12-16/new-chat-0/art_delivery/gear_batch_variants")
PROJECT = Path(r"D:/超級混亂")
OUT = PROJECT / "design/variants_verify.json"
FW, FH, NF = 512, 576, 8
GRID, ORIGIN_X = 3, 1
SLOTS = ["head", "body", "neck", "hand", "leg", "shin", "foot", "cape"]
ACTS = ["walk", "idle", "attack", "attack_wave", "hurt", "dead"]
DIRS = ["S", "SE", "E", "NE", "N", "NW", "W", "SW"]


def rgba(p):
    return np.asarray(Image.open(p).convert("RGBA"), dtype=np.uint8)


def sha12(p):
    return hashlib.sha1(p.read_bytes()).hexdigest()[:12]


def base_path(action, dr):
    return PROJECT / f"assets/sprites/hero_{action}_{dr}.png"


def empty_frames(arr):
    m = arr[:, :, 3] > 127
    return [i for i in range(NF) if int((m[:, i*FW:(i+1)*FW]).sum()) == 0]


def main():
    man = json.loads((DELIV / "manifest.json").read_text(encoding="utf-8"))
    entries = man["entries"]
    print(f"entries={len(entries)} codes={sum(len(v) for v in man['codes'].values())}")

    # 底表 64 色板实提
    pal = set()
    for a in ACTS:
        for d in DIRS:
            arr = rgba(base_path(a, d))
            m = arr[:, :, 3] > 127
            pal |= {tuple(int(v) for v in px) for px in arr[:, :, :3][m]}
    print(f"base palette: {len(pal)} colors")

    # v1 空帧集合（按 slot,act,dir）
    v1_empty = {}
    for slot in SLOTS:
        for a in ACTS:
            for d in DIRS:
                p = PROJECT / f"assets/sprites/hero_gear_{slot}_{a}_{d}_0118.png"
                v1_empty[(slot, a, d)] = empty_frames(rgba(p)) if p.exists() else []
    v1_empty_total = sum(len(v) for v in v1_empty.values())
    print(f"v1 empty frame pool: {v1_empty_total} frames across {sum(1 for v in v1_empty.values() if v)} sheets")

    files_on_disk = {p.name for p in (DELIV / "sheets").glob("gear_*.png")}
    files_in_man = {Path(e["file"]).name for e in entries}
    disk_extra = files_on_disk - files_in_man
    disk_missing = files_in_man - files_on_disk
    print(f"disk files={len(files_on_disk)} manifest files={len(files_in_man)} extra={len(disk_extra)} missing={len(disk_missing)}")

    failures = []
    total_px = 0
    empty_count = 0
    for e in entries:
        name = Path(e["file"]).name
        slot, a, d, code = e["slot"], e["action"], e["direction"], e["variant_code"]
        errs = []
        p = DELIV / e["file"]
        arr = rgba(p)
        if arr.shape != (FH, FW * NF, 4):
            errs.append(f"canvas {arr.shape}")
            failures.append((name, errs))
            continue
        av = set(int(v) for v in np.unique(arr[:, :, 3]))
        if av != {0, 255}:
            errs.append(f"alpha {sorted(av)}")
        m = arr[:, :, 3] > 127
        cols = {tuple(int(v) for v in px) for px in arr[:, :, :3][m]}
        if cols - pal:
            errs.append(f"oop {len(cols-pal)}")
        ys = np.nonzero(m)[0]
        if len(ys) and (ys.min() < 60 or ys.max() > 518):
            errs.append(f"y {ys.min()}..{ys.max()}")
        ratio = m.sum() / (FW * NF * FH)
        if ratio > 0.20:
            errs.append(f"coverage {ratio*100:.2f}%")
        # 3x3 网格
        g = arr[0:FH, ORIGIN_X:ORIGIN_X + 510, :].reshape(192, GRID, 170, GRID, 4).transpose(0, 2, 1, 3, 4)
        broken = int(((g != g[:, :, 0:1, 0:1, :]).any(axis=(2, 3))).sum())
        if broken:
            errs.append(f"grid broken {broken}")
        # 空帧 ⊆ v1 同 (slot,act,dir)
        ef = empty_frames(arr)
        allowed = v1_empty.get((slot, a, d), [])
        if not set(ef).issubset(set(allowed)):
            errs.append(f"empty {ef} not subset v1 {allowed}")
        empty_count += len(ef)
        # manifest 数据
        if e.get("sha1_12") != sha12(p):
            errs.append("sha mismatch")
        px = int(m.sum())
        if int(e.get("painted_px", -1)) != px:
            errs.append(f"px {e.get('painted_px')} != {px}")
        ppf = [int((m[:, i*FW:(i+1)*FW]).sum()) for i in range(NF)]
        if list(e.get("px_per_frame", [])) != ppf:
            errs.append("px_per_frame mismatch")
        mcol = set(tuple(int(h[i:i+2], 16) for i in (0, 2, 4)) for h in (x.lstrip("#") for x in e.get("colours_used", [])))
        if mcol != cols:
            errs.append("colours mismatch")
        if int(e.get("n_colours", -1)) != len(cols):
            errs.append("n_colours mismatch")
        # variants/base_indices 必须与 vtable 对该 code 一致
        vinfo = man["vtable"].get(slot, {}).get(str(e["variant"]))
        if vinfo is None or vinfo.get("sheet_code") != code:
            errs.append("vtable sheet_code mismatch")
        else:
            # base_indices = 基底索引 0..4（v2→1），非 variant 键 2..5
            expect_bi = sorted(set(
                int(v["base_index"]) for k, v in man["vtable"][slot].items() if v.get("sheet_code") == code
            ))
            got_bi = sorted(int(x) for x in e.get("base_indices", []))
            if expect_bi != got_bi:
                errs.append(f"base_indices {got_bi} != vtable {expect_bi}")
            expect_var = sorted(int(k) for k, v in man["vtable"][slot].items() if v.get("sheet_code") == code)
            got_var = sorted(int(x) for x in e.get("variants", []))
            if expect_var != got_var:
                errs.append(f"variants {got_var} != vtable {expect_var}")
        if errs:
            failures.append((name, errs))
        else:
            total_px += px

    # 共用别名：variants_sharing_one_file 声明的 code 应恰好被多个 variant 引用
    alias_issues = []
    for slot, sharing in man["variants_sharing_one_file"].items():
        for code, variants in sharing.items():
            cover = {int(v) for v, vi in man["vtable"][slot].items() if vi["sheet_code"] == code}
            if set(int(x) for x in variants) != cover:
                alias_issues.append(f"{slot}/{code}: declared {variants} vs vtable {sorted(cover)}")

    out = {
        "verdict": "PASS" if not failures and not disk_extra and not disk_missing and not alias_issues else "FAIL",
        "total": len(entries), "passed": len(entries) - len(failures),
        "total_painted_px": total_px, "empty_frames": empty_count,
        "base_palette_size": len(pal),
        "disk_extra": sorted(disk_extra)[:20], "disk_missing": sorted(disk_missing)[:20],
        "alias_issues": alias_issues,
        "failure_count": len(failures),
        "failures": [{"file": f, "errors": e} for f, e in failures[:60]],
        "note": "独立复测：色板从48底表实提；空帧⊆v1同槽动作方向实算集；不采信生成方QA。",
    }
    OUT.write_text(json.dumps(out, ensure_ascii=False, indent=2), encoding="utf-8")
    print(f"=== {out['verdict']} {out['passed']}/{out['total']} px={total_px} empty={empty_count} fails={len(failures)} ===")
    if disk_extra or disk_missing:
        print(f"disk extra={sorted(disk_extra)[:5]} missing={sorted(disk_missing)[:5]}")
    if alias_issues:
        print(f"alias issues: {alias_issues}")
    for f, e in failures[:20]:
        print(f"  {f}: {e}")
    return 0 if out["verdict"] == "PASS" else 1


if __name__ == "__main__":
    sys.exit(main())
