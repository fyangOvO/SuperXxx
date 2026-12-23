#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Build wolf three-state frame PNGs and QA_wolf.json (spec #WOLF-003, section 2/8).

Slices the ingested 6144x768 sheets into 24 exact 768x768 frame PNGs and writes
QA_wolf.json in the same shape as the forest-enemies QA_<kind>.json files,
using the wolf-specific L1 gates from spec section 3.

Usage: python tools/build_wolf_delivery.py
"""
from __future__ import annotations

import json
import sys
from pathlib import Path

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
from verify_wolf_three_states import BASELINE, PAL, frame_metrics  # noqa: E402

SPRITES = ROOT / "assets" / "sprites"
DELIV = ROOT / "design" / "wolf_three_states_delivery"
FRAMES = DELIV / "frames"
QA = DELIV / "QA_wolf.json"
STATES = ("attack", "hurt", "death")
FPS = {"attack": 12, "hurt": 12, "death": 10}


def l1_fails(f: dict) -> list[str]:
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
    return fails


def build_state(state: str) -> dict:
    sheet = SPRITES / f"wolf_{state}.png"
    im = Image.open(sheet).convert("RGBA")
    if im.size != (6144, 768):
        raise ValueError(f"{sheet.name}: size {im.size} != (6144, 768)")
    arr = np.asarray(im)
    per, bases = [], []
    match = 0
    for i in range(8):
        fr = arr[:, i * 768:(i + 1) * 768]
        m = frame_metrics(fr)
        fails = l1_fails(m)
        m["fails"] = fails
        per.append(dict(
            ok=not fails,
            fails=fails,
            opaque_px=m["opaque"],
            coverage_pct=m["coverage"],
            n_colours=m["colors"],
            new_colours=m["new_colors"],
            adj_diff_avg=m["adj"],
            jump_gt30_pct=m["jump"],
            same_adj_pct=m["same"],
            isolated_pct=m["isolated"],
            max_mono_square=m["mono_sq"],
            alpha_vals=m["alpha_vals"],
            bbox=m["bbox"],
            centroid=m["centroid"],
        ))
        bases.append(m["bbox"][3])
        fp = FRAMES / f"wolf_{state}_f{i}.png"
        Image.fromarray(fr).save(fp, format="PNG")
        # read-back exact pixel equality with the sheet slice
        if np.array_equal(np.asarray(Image.open(fp).convert("RGBA")), fr):
            match += 1

    cx = [f["centroid"][0] for f in per]
    cy = [f["centroid"][1] for f in per]
    w = [f["bbox"][2] - f["bbox"][0] + 1 for f in per]
    h = [f["bbox"][3] - f["bbox"][1] + 1 for f in per]
    cdrift = [round(max(cx) - min(cx), 2), round(max(cy) - min(cy), 2)]
    wv = round(100.0 * (max(w) - min(w)) / (sum(w) / 8.0), 2)
    hv = round(100.0 * (max(h) - min(h)) / (sum(h) / 8.0), 2)

    frames = [arr[:, i * 768:(i + 1) * 768].astype(np.int16) for i in range(8)]
    diffs = []
    for i in range(8):
        for j in range(i + 1, 8):
            a, b = frames[i], frames[j]
            ma, mb = a[:, :, 3] > 0, b[:, :, 3] > 0
            union = ma | mb
            changed = (ma ^ mb) | np.any(a[:, :, :3] != b[:, :, :3], axis=2)
            diffs.append((int((changed & union).sum()), i, j))
    px, i, j = min(diffs)
    mean_subject = sum(f["opaque_px"] for f in per) / 8.0
    min_pct = round(100.0 * px / max(1.0, mean_subject), 2)

    errs, warns = [], []
    if max(bases) - min(bases) > 2:
        errs.append(f"baseline drift {max(bases) - min(bases)}")
    if max(cdrift) > 26:
        errs.append(f"centroid drift {cdrift} > 26 (one-shot relaxed ceiling)")
    if min_pct < 5.0 and not (state == "death" and any(d[1:] == (6, 7) for d in diffs if d[0] == px)):
        errs.append(f"pairwise min diff {min_pct}% < 5%")
    if match != 8:
        errs.append(f"frame png match {match}/8")
    if wv > 12 or hv > 12:
        warns.append(f"one-shot pose wh variation (relaxed): centroid {cdrift} wv {wv}% hv {hv}%")
    elif max(cdrift) > 12 or wv > 3 or hv > 3:
        warns.append(f"one-shot pose drift (informational): centroid {cdrift} wv {wv}% hv {hv}%")
    if min_pct < 5.0:
        warns.append(f"death final settled pair diff {min_pct}% (allowed by spec section 5)")

    return dict(
        kind="wolf",
        state=state,
        size=[6144, 768],
        fps=FPS[state],
        loop=False,
        palette_locked=sorted(PAL),
        per_frame=per,
        centroid_drift=cdrift,
        width_range=[min(w), max(w)],
        width_var_pct=wv,
        height_range=[min(h), max(h)],
        height_var_pct=hv,
        baseline_y=bases,
        min_pair_diff=[px, i, j],
        min_pair_diff_pct=min_pct,
        frame_png_match=f"{match}/8",
        warnings=warns,
        errors=errs,
        all_pass=not errs and all(f["ok"] for f in per),
    )


def main() -> None:
    FRAMES.mkdir(parents=True, exist_ok=True)
    qa = {s: build_state(s) for s in STATES}
    QA.write_text(json.dumps(qa, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    total = 0
    for s, r in qa.items():
        total += len(r["errors"])
        print(f"{s:7s} all_pass={r['all_pass']} frames=8/8 png_match={r['frame_png_match']} "
              f"min_diff={r['min_pair_diff_pct']}% warns={len(r['warnings'])} errs={len(r['errors'])}")
        for e in r["errors"]:
            print("   ERR", e)
        for w in r["warnings"]:
            print("   WARN", w)
    print("WROTE", FRAMES, "(24 PNG),", QA, "total_errs=", total)
    raise SystemExit(1 if total else 0)


if __name__ == "__main__":
    main()
