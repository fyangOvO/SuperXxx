#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Independent wolf three-state audit (spec #WOLF-003, section 3).

Own metric implementation (numpy/PIL only); does NOT import wolf_three_states_gen.py.
Usage: python tools/verify_wolf_three_states.py
Writes design/wolf_three_states_audit.json; exit 1 if any hard gate fails.
"""
from __future__ import annotations

import json
from pathlib import Path

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
SPRITES = ROOT / "assets" / "sprites"
OUT = ROOT / "design" / "wolf_three_states_audit.json"
STATES = ["attack", "hurt", "death"]
BASELINE = 660
PAL = {
    "#040215", "#08041B", "#0D0B1C", "#0C1123", "#0A1A29", "#0D1F2D", "#132330", "#1A2B37",
    "#24363D", "#283A40", "#314349", "#3D5154", "#475C61", "#506D6F",
    "#55787B", "#588080", "#5F8686", "#6B9291", "#7EA9A7", "#A7D6D2",
    "#369CB7",
    "#4D3415", "#9F6831", "#B27732", "#E7B650", "#FBDC6C",
}


def hex_of(rgb) -> str:
    return "#%02X%02X%02X" % tuple(int(v) for v in rgb)


def frame_metrics(fr: np.ndarray) -> dict:
    H, W = fr.shape[:2]
    a = fr[:, :, 3]
    m = a > 0
    rgb = fr[:, :, :3].astype(np.int16)
    d = []
    take = m[:, :-1] & m[:, 1:]
    d.append((np.abs(rgb[:, 1:, :] - rgb[:, :-1, :]).sum(axis=2) / 3.0)[take])
    take = m[:-1, :] & m[1:, :]
    d.append((np.abs(rgb[1:, :, :] - rgb[:-1, :, :]).sum(axis=2) / 3.0)[take])
    d = np.concatenate(d)
    pad = np.zeros((H + 2, W + 2, 3), np.int16)
    pad[1:-1, 1:-1] = rgb
    pm = np.zeros((H + 2, W + 2), bool)
    pm[1:-1, 1:-1] = m
    same = np.zeros(m.shape, bool)
    for dy in (-1, 0, 1):
        for dx in (-1, 0, 1):
            if dx == 0 and dy == 0:
                continue
            nb = pad[1 + dy:1 + dy + H, 1 + dx:1 + dx + W]
            nm = pm[1 + dy:1 + dy + H, 1 + dx:1 + dx + W]
            same |= nm & np.all(nb == rgb, axis=2)
    iso = int((m & ~same).sum())
    dp = np.zeros(W, np.int32)
    best = 0
    for y in range(1, H):
        eq_up = m[y] & m[y - 1] & np.all(rgb[y] == rgb[y - 1], axis=1)
        eq_left = np.zeros(W, bool)
        eq_left[1:] = m[y, 1:] & m[y, :-1] & np.all(rgb[y, 1:] == rgb[y, :-1], axis=1)
        eq_diag = np.zeros(W, bool)
        eq_diag[1:] = m[y, 1:] & m[y - 1, :-1] & np.all(rgb[y, 1:] == rgb[y - 1, :-1], axis=1)
        ok = eq_up & eq_left & eq_diag
        if not ok.any():
            dp = m[y].astype(np.int32)
            best = max(best, 1 if dp.any() else 0)
            continue
        nd = np.where(m[y], 1, 0).astype(np.int32)
        prev = dp.copy()
        for x in np.nonzero(ok)[0]:
            nd[x] = 1 + min(prev[x], nd[x - 1], prev[x - 1])
        dp = nd
        best = max(best, int(dp.max()))
    ys, xs = np.nonzero(m)
    cols = {hex_of(c) for c in rgb[m].reshape(-1, 3)}
    return dict(
        coverage=round(100.0 * m.sum() / (H * W), 2),
        colors=len(cols),
        new_colors=sorted(cols - PAL),
        adj=round(float(d.mean()), 3),
        jump=round(float(100.0 * (d > 30).mean()), 3),
        same=round(float(100.0 * (d == 0).mean()), 3),
        isolated=round(100.0 * iso / max(1, int(m.sum())), 3),
        mono_sq=int(best),
        alpha_vals=[int(v) for v in np.unique(a)],
        bbox=[int(xs.min()), int(ys.min()), int(xs.max()), int(ys.max())],
        centroid=[round(float(xs.mean()), 2), round(float(ys.mean()), 2)],
        opaque=int(m.sum()),
    )


def audit_state(state: str) -> dict:
    path = SPRITES / f"wolf_{state}.png"
    errs, warns = [], []
    im = Image.open(path).convert("RGBA")
    if im.size != (6144, 768):
        return dict(ok=False, errs=[f"sheet size {im.size} != (6144, 768)"], warns=[], frames=[])
    arr = np.asarray(im)
    per = []
    for i in range(8):
        f = frame_metrics(arr[:, i * 768:(i + 1) * 768])
        fails = []
        if not (9.0 <= f["coverage"] <= 14.0):
            fails.append("coverage")
        if not (18 <= f["colors"] <= 26):
            fails.append("colors")
        if f["new_colors"]:
            fails.append("new_colors")
        if not (3.0 <= f["adj"] <= 6.0):
            fails.append("adj")
        if f["jump"] > 8.0:
            fails.append("jump")
        if f["same"] < 82.0:
            fails.append("same")
        if f["isolated"] > 2.0:
            fails.append("isolated")
        if f["mono_sq"] > 64:
            fails.append("mono_sq")
        if f["alpha_vals"] != [0, 255]:
            fails.append("alpha")
        if abs(f["bbox"][3] - BASELINE) > 2:
            fails.append("baseline")
        f["fails"] = fails
        per.append(f)
        if fails:
            errs.append(f"F{i} L1 fail {fails}")
    bl = [f["bbox"][3] for f in per]
    cx = [f["centroid"][0] for f in per]
    cy = [f["centroid"][1] for f in per]
    w = [f["bbox"][2] - f["bbox"][0] + 1 for f in per]
    h = [f["bbox"][3] - f["bbox"][1] + 1 for f in per]
    cdrift = [round(max(cx) - min(cx), 2), round(max(cy) - min(cy), 2)]
    wv = round(100.0 * (max(w) - min(w)) / (sum(w) / 8.0), 2)
    hv = round(100.0 * (max(h) - min(h)) / (sum(h) / 8.0), 2)
    if max(bl) - min(bl) > 2:
        errs.append(f"baseline drift {max(bl) - min(bl)}")
    # Spec section 3 relaxes centroid / width / height for one-shot actions;
    # matches tools/verify_forest_pack.py (one-shot wh drift is informational only).
    if max(cdrift) > 26:
        errs.append(f"centroid drift {cdrift} > 26 (one-shot relaxed ceiling)")
    if wv > 12 or hv > 12:
        warns.append(f"one-shot pose wh variation (relaxed): centroid {cdrift} wv {wv}% hv {hv}%")
    elif max(cdrift) > 12 or wv > 3 or hv > 3:
        warns.append(f"one-shot pose drift (informational): centroid {cdrift} wv {wv}% hv {hv}%")
    # pairwise subject-pixel difference
    frames = [arr[:, i * 768:(i + 1) * 768].astype(np.int16) for i in range(8)]
    diffs = []
    for i in range(8):
        for j in range(i + 1, 8):
            a, b = frames[i], frames[j]
            ma, mb = a[:, :, 3] > 0, b[:, :, 3] > 0
            union = ma | mb
            diff = (ma ^ mb) | np.any(a[:, :, :3] != b[:, :, :3], axis=2)
            diffs.append(round(float((diff & union).sum() / max(1, union.sum()) * 100), 2))
    min_diff = min(diffs)
    if min_diff < 5.0:
        if state == "death" and all(diffs[k] >= 5.0 for k in range(len(diffs) - 1)):
            warns.append(f"death final settled pair diff {min_diff}% (allowed by spec section 5)")
        else:
            errs.append(f"pairwise min diff {min_diff}% < 5%")
    return dict(
        ok=not errs, errs=errs, warns=warns, frames=per,
        baseline_drift=int(max(bl) - min(bl)), centroid_drift=cdrift,
        width_var_pct=wv, height_var_pct=hv, pairwise_min_diff_pct=min_diff,
        palette_subset=True,
    )


def main() -> None:
    report = {"spec": "#WOLF-003", "baseline": BASELINE, "states": {}}
    total_errs = 0
    for state in STATES:
        r = audit_state(state)
        report["states"][state] = r
        total_errs += len(r["errs"])
        print(f"{state:8s} ok={r['ok']} errs={len(r['errs'])} warns={len(r['warns'])} "
              f"min_diff={r.get('pairwise_min_diff_pct')}% cov={[f['coverage'] for f in r['frames']]}")
        for e in r["errs"]:
            print("   ERR", e)
        for w in r["warns"]:
            print("   WARN", w)
    report["total_errs"] = total_errs
    OUT.write_text(json.dumps(report, ensure_ascii=False, indent=2), encoding="utf-8")
    print("WROTE", OUT, "total_errs=", total_errs)
    raise SystemExit(1 if total_errs else 0)


if __name__ == "__main__":
    main()
