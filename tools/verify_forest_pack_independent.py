# -*- coding: utf-8 -*-
"""Independent full-pack verification for forest_enemies (40 sheets / 320 frames).

Reuses only this project's own frame_metrics() from tools/verify_forest_sample.py.
Does NOT import anything from the generator's build/ directory or QA scripts.
Outputs design/forest_enemy_pack_independent.json.
"""
import json
import sys
from pathlib import Path

import numpy as np
from PIL import Image

PROJECT = Path(r"D:/超級混亂")
DELIV = Path(r"C:/Users/11265/Doubao/chats/2026-12-16/new-chat-0/art_delivery/forest_enemies")
OUT = PROJECT / "design/forest_enemy_pack_independent.json"
sys.path.insert(0, str(PROJECT / "tools"))
from verify_forest_sample import frame_metrics  # our own implementation

FRAME_SPEC = {"boar": (768, 660, 200), "bison": (768, 660, 200),
              "swarm": (512, 440, 120), "spider": (512, 440, 120),
              "centipede": (512, 440, 120), "flower": (512, 440, 120),
              "vine": (512, 440, 120), "boss": (1536, 1320, 550)}
FPS = {"idle": 5, "move": 8, "attack": 12, "hurt": 12, "death": 10, "spawn": 8, "phase2": 8}
KINDS = list(FRAME_SPEC)
STATES = {"boar": ["idle", "move", "attack", "hurt", "death"],
          "bison": ["idle", "move", "attack", "hurt", "death"],
          "swarm": ["idle", "move", "attack", "hurt", "death"],
          "spider": ["idle", "move", "attack", "hurt", "death"],
          "centipede": ["idle", "move", "attack", "hurt", "death"],
          "flower": ["idle", "attack", "hurt", "death"],
          "vine": ["idle", "attack", "hurt", "death"],
          "boss": ["idle", "move", "attack", "hurt", "death", "spawn", "phase2"]}


def load_sheet(kind, state):
    fw = FRAME_SPEC[kind][0]
    p = DELIV / ("%s_%s.png" % (kind, state))
    im = Image.open(p).convert("RGBA")
    arr = np.asarray(im)
    return im.size, arr, [arr[:, i * fw:(i + 1) * fw, :] for i in range(arr.shape[1] // fw)]


def check_manifest():
    errs = []
    man = json.loads((DELIV / "manifest.json").read_text(encoding="utf-8"))
    if sorted(man) != sorted(KINDS):
        errs.append("manifest kinds %s" % sorted(man))
    expect_files = set()
    for k in KINDS:
        fw, base, world = FRAME_SPEC[k]
        want_states = STATES[k]
        if sorted(man.get(k, {})) != sorted(want_states):
            errs.append("manifest states %s: %s" % (k, sorted(man.get(k, {}))))
        for s in want_states:
            e = man.get(k, {}).get(s, {})
            want = dict(frame_w=fw, frame_h=fw, cols=8, rows=1, frames=8,
                        fps=FPS[s], loop=(s in ("idle", "move")),
                        foot_baseline=base, world_size=[world, world])
            if e != want:
                errs.append("manifest %s.%s %s != %s" % (k, s, e, want))
            expect_files.add("%s_%s.png" % (k, s))
    on_disk = {p.name for p in DELIV.glob("*.png")
               if len(p.name[:-4].split("_")) == 2
               and p.name[:-4].split("_")[0] in FRAME_SPEC
               and p.name[:-4].split("_")[1] in FPS}
    extra = on_disk - expect_files
    missing = expect_files - on_disk
    if extra:
        errs.append("extra sheets %s" % sorted(extra)[:10])
    if missing:
        errs.append("missing sheets %s" % sorted(missing)[:10])
    return errs, man, expect_files


def main():
    errs, warns = [], []
    man_errs, man, expect_files = check_manifest()
    errs.extend(man_errs)
    sheets = []
    frame_png_ok = 0
    frame_png_total = 0

    for k in KINDS:
        fw, base, world = FRAME_SPEC[k]
        col_lo, col_hi = (80, 120) if k == "boss" else (40, 72)
        for s in STATES[k]:
            name = "%s_%s" % (k, s)
            size, arr, frames = load_sheet(k, s)
            if size != (fw * 8, fw):
                errs.append("%s size %s" % (name, size))
                continue
            per = []
            bottoms = []
            for fi, fr in enumerate(frames):
                m = frame_metrics(fr)
                per.append(m)
                bottoms.append(m["bbox"][3])
                if m["coverage"] < 45.0:
                    errs.append("%s F%d coverage %.2f" % (name, fi, m["coverage"]))
                if not (col_lo <= m["colours"] <= col_hi):
                    errs.append("%s F%d colours %d" % (name, fi, m["colours"]))
                if not (4.0 <= m["adj"] <= 8.0):
                    errs.append("%s F%d adj %.2f" % (name, fi, m["adj"]))
                if m["jump"] > 12.0:
                    errs.append("%s F%d jump %.2f" % (name, fi, m["jump"]))
                if m["same"] < 55.0:
                    errs.append("%s F%d same %.2f" % (name, fi, m["same"]))
                if m["isolated"] > 5.0:
                    errs.append("%s F%d iso %.2f" % (name, fi, m["isolated"]))
                if m["mono_sq"] > 24:
                    errs.append("%s F%d mono_sq %d" % (name, fi, m["mono_sq"]))
                if m["alpha_vals"] != [0, 255]:
                    errs.append("%s F%d alpha %s" % (name, fi, m["alpha_vals"]))
                if abs(bottoms[-1] - base) > 2.0:
                    errs.append("%s F%d baseline %d vs %d" % (name, fi, bottoms[-1], base))
                fp = DELIV / "frames" / ("%s_f%d.png" % (name, fi))
                frame_png_total += 1
                if fp.exists():
                    f = np.asarray(Image.open(fp).convert("RGBA"))
                    if np.array_equal(f, fr):
                        frame_png_ok += 1
                    else:
                        errs.append("%s F%d frame png mismatch" % (name, fi))
                else:
                    errs.append("missing %s" % fp.name)
            bdrift = max(bottoms) - min(bottoms)
            if bdrift > 2.0:
                errs.append("%s baseline drift %d" % (name, bdrift))
            cx = [m["centroid"][0] for m in per]
            cy = [m["centroid"][1] for m in per]
            cdx, cdy = max(cx) - min(cx), max(cy) - min(cy)
            widths = [m["bbox"][2] - m["bbox"][0] + 1 for m in per]
            heights = [m["bbox"][3] - m["bbox"][1] + 1 for m in per]
            wv = 100.0 * (max(widths) - min(widths)) / min(widths)
            hv = 100.0 * (max(heights) - min(heights)) / min(heights)
            is_loop = s in ("idle", "move")
            if is_loop and (max(cdx, cdy) > 8.0 or wv > 3.0 or hv > 3.0):
                errs.append("%s loop drift cdx=%.2f cdy=%.2f wv=%.2f hv=%.2f" % (name, cdx, cdy, wv, hv))
            elif not is_loop and (max(cdx, cdy) > 45.0 or wv > 15.0 or hv > 15.0):
                errs.append("%s oneshot drift cdx=%.2f cdy=%.2f wv=%.2f hv=%.2f" % (name, cdx, cdy, wv, hv))
            elif not is_loop and (max(cdx, cdy) > 26.0 or wv > 12.0 or hv > 12.0):
                warns.append("%s oneshot informational drift cdx=%.2f cdy=%.2f wv=%.2f hv=%.2f" %
                             (name, cdx, cdy, wv, hv))
            diffs = []
            for i in range(8):
                for j in range(i + 1, 8):
                    d = np.any(frames[i][:, :, :3] != frames[j][:, :, :3], axis=2)
                    d |= (frames[i][:, :, 3] != frames[j][:, :, 3])
                    diffs.append(int(d.sum()))
            mean_op = float(np.mean([m["opaque"] for m in per]))
            min_diff = min(diffs)
            min_frac = min_diff / mean_op
            if min_frac < 0.01:
                errs.append("%s near-duplicate frames min_frac=%.4f" % (name, min_frac))
            elif min_frac < 0.02:
                warns.append("%s low pairwise min_frac=%.4f" % (name, min_frac))
            sheets.append(dict(name=name, kind=k, state=s, size=list(size),
                               coverage=[min(m["coverage"] for m in per), max(m["coverage"] for m in per)],
                               colours=[min(m["colours"] for m in per), max(m["colours"] for m in per)],
                               adj=[min(m["adj"] for m in per), max(m["adj"] for m in per)],
                               jump=[min(m["jump"] for m in per), max(m["jump"] for m in per)],
                               same=[min(m["same"] for m in per), max(m["same"] for m in per)],
                               iso=[min(m["isolated"] for m in per), max(m["isolated"] for m in per)],
                               mono_sq=max(m["mono_sq"] for m in per),
                               bottom_rows=bottoms, baseline_drift=bdrift,
                               centroid_drift=[round(cdx, 2), round(cdy, 2)],
                               wh_diff_pct=[round(wv, 2), round(hv, 2)],
                               pairwise_min_diff_px=min_diff,
                               pairwise_min_frac=round(min_frac, 4)))
            print("CHECK %-18s cov=%.2f col=%d adj=%.2f jump=%.2f sq=%d base=%s drift=%d pair=%.3f%%" %
                  (name, min(m["coverage"] for m in per), per[0]["colours"],
                   max(m["adj"] for m in per), max(m["jump"] for m in per),
                   max(m["mono_sq"] for m in per), sorted(set(bottoms)), bdrift, 100 * min_frac), flush=True)

    # swarm coverage >=45 all frames
    sw_min = min(x["coverage"][0] for x in sheets if x["kind"] == "swarm")
    if sw_min < 45.0:
        errs.append("swarm coverage min %.2f <45" % sw_min)

    # boss phase2 vs idle per-frame
    _, _, idle_f = load_sheet("boss", "idle")
    _, _, p2_f = load_sheet("boss", "phase2")
    phase_stats = []
    for i in range(8):
        a, b = idle_f[i], p2_f[i]
        ma, mb = a[:, :, 3] > 0, b[:, :, 3] > 0
        changed = np.any(a[:, :, :3].astype(np.int16) != b[:, :, :3].astype(np.int16), axis=2) | (ma != mb)
        diff_frac = float(changed.sum()) / max(1, int(ma.sum()))
        unchanged_frac = float((~changed & ma).sum()) / max(1, int(ma.sum()))
        rb_a = a[:, :, 0].astype(np.float32) - a[:, :, 2].astype(np.float32)
        rb_b = b[:, :, 0].astype(np.float32) - b[:, :, 2].astype(np.float32)
        warm_shift = float((rb_b[changed] - rb_a[changed]).mean()) if changed.any() else 0.0
        phase_stats.append(dict(frame=i, diff_frac=round(diff_frac, 4),
                                unchanged_frac=round(unchanged_frac, 4), warm_shift=round(warm_shift, 2)))
        if diff_frac < 0.05:
            errs.append("boss phase2 F%d diff_frac %.4f <0.05" % (i, diff_frac))
        if warm_shift < 12.0:
            errs.append("boss phase2 F%d warm_shift %.2f <12" % (i, warm_shift))
        if unchanged_frac < 0.10:
            errs.append("boss phase2 F%d unchanged_frac %.4f <0.10" % (i, unchanged_frac))

    out = dict(verdict="PASS" if not errs else "FAIL", sheets_checked=len(sheets),
               frames_checked=len(sheets) * 8, frame_png_match="%d/%d" % (frame_png_ok, frame_png_total),
               manifest_errors=man_errs, error_count=len(errs), errors=errs[:60],
               warn_count=len(warns), warnings=warns[:40],
               swarm_coverage_min=round(sw_min, 2), boss_phase2=phase_stats, sheets=sheets)
    OUT.write_text(json.dumps(out, ensure_ascii=False, indent=1), encoding="utf-8")
    print("=== VERDICT", out["verdict"], "sheets", len(sheets), "errors", len(errs), "warns", len(warns),
          "frame_png", out["frame_png_match"], "===")
    if errs:
        print("ERRORS", errs[:20])


if __name__ == "__main__":
    main()
