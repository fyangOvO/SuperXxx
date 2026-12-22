# -*- coding: utf-8 -*-
"""Independent gate check for forest enemies boar_idle sample.

Does NOT import the generator's check_l1.py / l1_metrics.py / diag_flat.py.
Outputs design/forest_enemy_sample_verify.json.
"""
import json
from pathlib import Path

import numpy as np
from PIL import Image

DELIV = Path(r"C:/Users/11265/Doubao/chats/2026-12-16/new-chat-0/art_delivery/forest_enemies")
OUT = Path(r"D:/超級混亂/design/forest_enemy_sample_verify.json")

TH = dict(cov_min=45.0, col_lo=40, col_hi=72, adj_lo=4.0, adj_hi=8.0,
          jump_max=12.0, same_min=55.0, iso_max=5.0, mono_max=24,
          baseline=660, baseline_drift=2.0, centroid_drift=8.0, wh_diff=3.0)


def frame_metrics(fr):
    a = fr[:, :, 3]
    m = a > 0
    n = int(m.sum())
    rgb = fr[:, :, :3].astype(np.int16)
    cols, counts = np.unique(rgb[m].reshape(-1, 3), axis=0, return_counts=True)
    d = []
    take = m[:, :-1] & m[:, 1:]
    d.append((np.abs(rgb[:, 1:, :] - rgb[:, :-1, :]).sum(axis=2) / 3.0)[take])
    take = m[:-1, :] & m[1:, :]
    d.append((np.abs(rgb[1:, :, :] - rgb[:-1, :, :]).sum(axis=2) / 3.0)[take])
    d = np.concatenate(d)
    # isolated: 8-neighbour same-colour absent
    pad = np.zeros((fr.shape[0] + 2, fr.shape[1] + 2, 3), np.int16)
    pad[1:-1, 1:-1] = rgb
    pm = np.zeros(pad.shape[:2], bool)
    pm[1:-1, 1:-1] = m
    same = np.zeros(m.shape, bool)
    for dy in (-1, 0, 1):
        for dx in (-1, 0, 1):
            if dx == 0 and dy == 0:
                continue
            nb = pad[1 + dy:1 + dy + fr.shape[0], 1 + dx:1 + dx + fr.shape[1]]
            nm = pm[1 + dy:1 + dy + fr.shape[0], 1 + dx:1 + dx + fr.shape[1]]
            same |= nm & np.all(nb == rgb, axis=2)
    iso = int((m & ~same).sum())
    # independent maximal same-colour square DP
    H, W = m.shape
    dp = np.zeros(W, np.int32)
    best = 0
    for y in range(1, H):
        eq_up = m[y] & m[y - 1] & np.all(rgb[y] == rgb[y - 1], axis=1)
        eq_left = np.zeros(W, bool)
        eq_left[1:] = m[y, 1:] & m[y, :-1] & np.all(rgb[y, 1:] == rgb[y, :-1], axis=1)
        eq_diag = np.zeros(W, bool)
        eq_diag[1:] = m[y, 1:] & m[y - 1, :-1] & np.all(rgb[y, 1:] == rgb[y - 1, :-1], axis=1)
        ok = eq_up & eq_left & eq_diag
        nd = np.where(m[y], 1, 0).astype(np.int32)
        prev = dp.copy()
        for x in range(1, W):
            if ok[x]:
                nd[x] = 1 + min(prev[x], nd[x - 1], prev[x - 1])
        dp = nd
        best = max(best, int(dp.max()))
    ys, xs = np.nonzero(m)
    return dict(opaque=n, coverage=round(100.0 * n / (H * W), 2), colours=len(cols),
                adj=round(float(d.mean()), 3), jump=round(float(100.0 * (d > 30).mean()), 3),
                same=round(float(100.0 * (d == 0).mean()), 3),
                isolated=round(100.0 * iso / n, 3), mono_sq=best,
                alpha_vals=[int(v) for v in np.unique(a)],
                bbox=[int(xs.min()), int(ys.min()), int(xs.max()), int(ys.max())],
                centroid=[round(float(xs.mean()), 2), round(float(ys.mean()), 2)])


def main():
    errs = []
    warns = []
    sheet = Image.open(DELIV / "boar_idle.png").convert("RGBA")
    if sheet.size != (6144, 768):
        errs.append("sheet size %s" % (sheet.size,))
    arr = np.asarray(sheet)
    frames = [arr[:, i * 768:(i + 1) * 768, :] for i in range(8)]
    per = [frame_metrics(f) for f in frames]
    for i, r in enumerate(per):
        checks = dict(cov=r["coverage"] >= TH["cov_min"],
                      colours=TH["col_lo"] <= r["colours"] <= TH["col_hi"],
                      adj=TH["adj_lo"] <= r["adj"] <= TH["adj_hi"],
                      jump=r["jump"] <= TH["jump_max"], same=r["same"] >= TH["same_min"],
                      iso=r["isolated"] <= TH["iso_max"], mono=r["mono_sq"] <= TH["mono_max"],
                      alpha=r["alpha_vals"] == [0, 255])
        bad = [k for k, v in checks.items() if not v]
        if bad:
            errs.append("F%d %s" % (i, bad))

    bottom = [r["bbox"][3] for r in per]
    base_drift = max(bottom) - min(bottom)
    if abs(bottom[0] - TH["baseline"]) > TH["baseline_drift"] or base_drift > TH["baseline_drift"]:
        errs.append("baseline %s" % bottom)
    cx = [r["centroid"][0] for r in per]
    cy = [r["centroid"][1] for r in per]
    cd = max((max(cx) - min(cx)), (max(cy) - min(cy)))
    if cd > TH["centroid_drift"]:
        errs.append("centroid drift %.2f" % cd)
    widths = [r["bbox"][2] - r["bbox"][0] + 1 for r in per]
    heights = [r["bbox"][3] - r["bbox"][1] + 1 for r in per]
    wd = 100.0 * (max(widths) - min(widths)) / min(widths)
    hd = 100.0 * (max(heights) - min(heights)) / min(heights)
    if wd > TH["wh_diff"] or hd > TH["wh_diff"]:
        errs.append("wh diff %.2f %.2f" % (wd, hd))

    pairwise = []
    for i in range(8):
        for j in range(i + 1, 8):
            a = np.any(frames[i][:, :, :3] != frames[j][:, :, :3], axis=2) | (frames[i][:, :, 3] != frames[j][:, :, 3])
            pairwise.append(int(a.sum()))
    min_pair = min(pairwise)
    if min_pair < 1000:
        errs.append("pairwise min diff %d" % min_pair)
    # 2-pose alternation test: clustering frames by near-duplicate threshold
    dupe_pairs = [(i, j) for k, (i, j) in enumerate(
        [(i, j) for i in range(8) for j in range(i + 1, 8)]) if pairwise[k] < 5000]
    if dupe_pairs:
        warns.append("near-duplicate frame pairs %s" % dupe_pairs[:10])

    # individual frames must equal sheet slices
    frame_match = 0
    for i in range(8):
        p = DELIV / "frames" / ("boar_idle_f%d.png" % i)
        if not p.exists():
            errs.append("missing %s" % p.name)
            continue
        f = np.asarray(Image.open(p).convert("RGBA"))
        if np.array_equal(f, frames[i]):
            frame_match += 1
        else:
            errs.append("frame mismatch %s" % p.name)

    man = json.loads((DELIV / "manifest.json").read_text(encoding="utf-8"))
    want = dict(frame_w=768, frame_h=768, cols=8, rows=1, frames=8, fps=5, loop=True,
                foot_baseline=660, world_size=[200, 200])
    got = man.get("boar", {}).get("idle", {})
    if got != want:
        errs.append("manifest boar.idle %s != %s" % (got, want))
    if sorted(man) != ["boar"] or sorted(man["boar"]) != ["idle"]:
        errs.append("manifest keys %s" % sorted(man))

    for n in ["boar_idle_contact.png", "boar_idle_head_zoom4x.png", "l3_compare_boar_idle.png",
              "boar_idle_f0_2x.png", "SELF_REPORT_boar_idle.md", "QA_L1_boar_idle.json"]:
        if not (DELIV / n).exists():
            errs.append("missing deliverable %s" % n)

    out = dict(verdict="PASS" if not errs else "FAIL", errors=errs, warnings=warns,
               thresholds=TH, per_frame=per, baseline_rows=bottom, baseline_drift=base_drift,
               centroid_drift=round(cd, 2), width_diff_pct=round(wd, 2), height_diff_pct=round(hd, 2),
               pairwise_min_diff_px=min_pair, pairwise_all=pairwise, frame_match=frame_match,
               manifest=got)
    OUT.write_text(json.dumps(out, ensure_ascii=False, indent=1), encoding="utf-8")
    print("VERDICT", out["verdict"], "errors", len(errs), "warnings", len(warns))
    print("baseline", bottom, "centroid_drift", cd, "wh_diff", wd, hd, "pair_min", min_pair, "frame_match", frame_match)
    for i, r in enumerate(per):
        print("F%d cov=%.2f col=%d adj=%.2f jump=%.2f same=%.2f iso=%.2f sq=%d alpha=%s bbox=%s" %
              (i, r["coverage"], r["colours"], r["adj"], r["jump"], r["same"], r["isolated"],
               r["mono_sq"], r["alpha_vals"], r["bbox"]))
    if errs:
        print("ERRORS", errs[:20])
    if warns:
        print("WARN", warns[:20])


if __name__ == "__main__":
    main()
