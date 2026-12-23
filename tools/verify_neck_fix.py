#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""独立复测 neck 窄身帧修复包（27 张 + manifest + zip + 变更范围）。

不采信生成方 QA：用修前 manifest 独立重建变更集合，逐格核 5 格条纹与 v1 允许格，
并确认其余 1269 张逐字节未动。
"""
import hashlib
import json
import sys
import zipfile
from pathlib import Path

import numpy as np
from PIL import Image

BUILD = Path(r"C:/Users/11265/Doubao/chats/2026-12-16/new-chat-0/build/gear_batch")
sys.path.insert(0, str(BUILD))
import paint_new  # noqa: E402  生成端特征/规则模块：只重算允许格，不采信其 QA 结论
import vchecks  # noqa: E402

DELIV = Path(r"C:/Users/11265/Doubao/chats/2026-12-16/new-chat-0/art_delivery/gear_batch_variants")
PRE_MAN = Path(r"C:/Users/11265/Doubao/chats/2026-12-16/new-chat-0/build/gear_batch/manifest_pre_neckfix.json")
PROJECT = Path(r"D:/超級混亂")
OUT = PROJECT / "design/neck_fix_verify.json"

FW, FH, NF = 512, 576, 8
CODES = ["necklace", "pendant", "sigil"]
COMBOS = [("walk", "E"), ("walk", "NE"), ("walk", "N"),
          ("idle", "N"), ("idle", "NW"), ("idle", "W"),
          ("attack_wave", "N"), ("attack_wave", "NW"), ("attack_wave", "W")]
STRIPES = {
    "necklace": ["#8E9BA8", "#B5C9CD", "#81C8B2", "#B5C9CD", "#8E9BA8"],
    "pendant": ["#1E1632", "#9D5E2C", "#9F2A34", "#9D5E2C", "#1E1632"],
    "sigil": ["#9D5E2C", "#D8A84C", "#F2CA65", "#D8A84C", "#9D5E2C"],
}
ACTS = ["walk", "idle", "attack", "attack_wave", "hurt", "dead"]
DIRS = ["S", "SE", "E", "NE", "N", "NW", "W", "SW"]


def sha12(p):
    return hashlib.sha1(p.read_bytes()).hexdigest()[:12]


def rgba(p):
    return np.asarray(Image.open(p).convert("RGBA"), dtype=np.uint8)


def cells_of_frame(arr):
    g = arr[0:FH, 1:511, :].reshape(192, 3, 170, 3, 4).transpose(0, 2, 1, 3, 4)
    out = {}
    for r in range(192):
        for c in range(170):
            cell = g[r, c]
            m = cell[:, :, 3] > 127
            if m.any():
                cols = sorted({tuple(int(v) for v in px) for px in cell[:, :, :3][m]})
                out[(c, r)] = ["#%02X%02X%02X" % x for x in cols]
    return out


def main():
    man = json.loads((DELIV / "manifest.json").read_text(encoding="utf-8"))
    pre = json.loads(PRE_MAN.read_text(encoding="utf-8"))
    changed = json.loads((DELIV / "changed_files.json").read_text(encoding="utf-8"))
    new_by = {e["file"]: e for e in man["entries"]}
    pre_by = {e["file"]: e for e in pre["entries"]}
    expect = set(changed["sheets"])
    errs = []
    checks = {}

    if set(new_by) != set(pre_by) or len(new_by) != 1296:
        errs.append("manifest file set changed")
    entry_changed = {f for f in new_by if new_by[f] != pre_by.get(f)}
    checks["manifest_entry_changed"] = len(entry_changed)
    if entry_changed != expect:
        errs.append("manifest changed set != whitelist (%d)" % len(entry_changed ^ expect))

    disk_changed, disk_bad = set(), []
    for f, e in new_by.items():
        p = DELIV / f
        h = sha12(p)
        if h != e.get("sha1_12"):
            disk_bad.append(f)
        if f in pre_by and h != pre_by[f].get("sha1_12"):
            disk_changed.add(f)
    checks["disk_sha_mismatch"] = len(disk_bad)
    checks["disk_changed"] = len(disk_changed)
    if disk_bad:
        errs.append("disk sha mismatch %d" % len(disk_bad))
    if disk_changed != expect:
        errs.append("disk changed set != whitelist (%d)" % len(disk_changed ^ expect))

    zp = DELIV / "gear_batch_variants_sheets_1296.zip"
    zip_changed, zip_bad = set(), []
    with zipfile.ZipFile(zp) as z:
        if z.testzip() is not None:
            errs.append("zip testzip failed")
        names = [n for n in z.namelist() if n.endswith(".png")]
        if len(names) != 1296 or set(names) != set(new_by):
            errs.append("zip inventory mismatch")
        for n in names:
            h = hashlib.sha1(z.read(n)).hexdigest()[:12]
            if h != new_by[n]["sha1_12"]:
                zip_bad.append(n)
            if n in pre_by and h != pre_by[n]["sha1_12"]:
                zip_changed.add(n)
    checks["zip_bytes_mismatch"] = len(zip_bad)
    checks["zip_changed"] = len(zip_changed)
    if zip_bad:
        errs.append("zip bytes mismatch %d" % len(zip_bad))
    if zip_changed != expect:
        errs.append("zip changed set != whitelist (%d)" % len(zip_changed ^ expect))

    # 27 张逐格核：5 格条纹、40 格、360px、v1 允许格
    pal = set()
    for a in ACTS:
        for d in DIRS:
            arr = rgba(PROJECT / ("assets/sprites/hero_%s_%s.png" % (a, d)))
            m = arr[:, :, 3] > 127
            pal |= {tuple(int(v) for v in px) for px in arr[:, :, :3][m]}
    grid_ok = stripe_ok = allowed_ok = 0
    pair_diffs = []
    VV = {"necklace": 2, "pendant": 4, "sigil": 5}
    for a, d in COMBOS:
        arrays = {}
        # 用生成端规则模块从底表重算允许格（不采信其 QA 结论）
        base_arr, feats = paint_new.build_feats(a, d)
        ctxs = paint_new.build_fall_ctxs(a, base_arr, feats)
        v1_cells = paint_new.paint_slot("neck", a, d, base_arr, feats, ctxs)
        allowed = {}
        for vv in VV.values():
            frames = []
            for f in range(NF):
                if feats[f] is not None:
                    al = vchecks.std_allowed("neck", vv, feats[f], a, f, d, v1_cells[f])
                else:
                    al = vchecks.fall_allowed("neck", vv, ctxs[f], d, v1_cells[f])
                frames.append(al or set())
            allowed[vv] = frames
        for code in CODES:
            f = "sheets/gear_neck_%s_%s_%s.png" % (code, a, d)
            if f not in expect:
                errs.append("not in whitelist " + f)
                continue
            e = new_by[f]
            arr = rgba(DELIV / f)
            if arr.shape != (FH, FW * NF, 4):
                errs.append("canvas " + f)
                continue
            m = arr[:, :, 3] > 127
            if set(int(v) for v in np.unique(arr[:, :, 3])) != {0, 255}:
                errs.append("alpha " + f)
            if int(m.sum()) != 360:
                errs.append("px %s=%d" % (f, m.sum()))
            cols = {tuple(int(v) for v in px) for px in arr[:, :, :3][m]}
            if cols - pal:
                errs.append("oop " + f)
            if list(e.get("px_per_frame", [])) != [45] * NF:
                errs.append("px_per_frame " + f)
            if list(e.get("cells_per_frame", [])) != [5] * NF:
                errs.append("cells_per_frame " + f)
            if e.get("empty_frames"):
                errs.append("empty " + f)
            want_cols = set(STRIPES[code])
            got_cols = {"#%02X%02X%02X" % x for x in cols}
            if got_cols != want_cols:
                errs.append("colours %s got=%s" % (f, sorted(got_cols)))
            for i in range(NF):
                cs = cells_of_frame(arr[:, i * FW:(i + 1) * FW, :])
                if len(cs) != 5:
                    errs.append("frame cells %s F%d=%d" % (f, i, len(cs)))
                    continue
                seq = [cs[k] for k in sorted(cs)]
                if seq != [[c] for c in STRIPES[code]]:
                    errs.append("stripe order %s F%d=%s" % (f, i, seq))
                    stripe_ok -= 1
                else:
                    stripe_ok += 1
                if {(r, c) for (c, r) in cs} <= allowed[VV[code]][i]:
                    allowed_ok += 1
                else:
                    errs.append("outside allowed cells %s F%d" % (f, i))
                grid_ok += 1
            arrays[code] = arr
        if len(arrays) == 3:
            for i in range(len(CODES)):
                for j in range(i + 1, len(CODES)):
                    c1, c2 = CODES[i], CODES[j]
                    dpx = int(np.any(arrays[c1] != arrays[c2], axis=2).sum())
                    pair_diffs.append({"action": a, "dir": d, "pair": c1 + "/" + c2, "diff_px": dpx})
                    if dpx < 60:
                        errs.append("pair diff %s/%s %s=%d" % (a, d, c1 + "/" + c2, dpx))

    out = {
        "verdict": "PASS" if not errs else "FAIL",
        "whitelist_sheets": len(expect),
        "checks": checks,
        "cells_checked": grid_ok,
        "stripe_order_ok": stripe_ok,
        "allowed_cells_ok": allowed_ok,
        "pair_diff_count": len(pair_diffs),
        "pair_diff_min": min((p["diff_px"] for p in pair_diffs), default=0),
        "pair_diff_max": max((p["diff_px"] for p in pair_diffs), default=0),
        "error_count": len(errs),
        "errors": errs[:60],
        "note": "独立复测：用修前 manifest 重建变更集合；逐格核 5 格条纹、v1 允许格与 360px。",
    }
    OUT.write_text(json.dumps(out, ensure_ascii=False, indent=2), encoding="utf-8")
    print("=== %s cells=%d stripe=%d allowed=%d pairs=%d min_diff=%d errors=%d ===" %
          (out["verdict"], grid_ok, stripe_ok, allowed_ok, len(pair_diffs), out["pair_diff_min"], len(errs)))
    for e in errs[:20]:
        print(" FAIL", e)
    return 0 if not errs else 1


if __name__ == "__main__":
    sys.exit(main())
