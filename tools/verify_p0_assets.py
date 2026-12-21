#!/usr/bin/env python3
"""独立复测 Doubao P0 核心素材包（水晶/箭塔/VFX/小怪），不采信生成方自报指标。

用法: python -X utf8 tools/verify_p0_assets.py [p0目录]
默认: C:/Users/11265/Doubao/chats/2026-12-18/new-chat-2/art_delivery/p0

口径:
- 色数预算 建筑<=56 / VFX<=40 / 小怪<=72 / 图标<=24 (art-prompt-guardrails.md)
- same_adj >= 0.55, isolated <= 0.05, alpha 二值 0/255
- 色票子集: 全部不透明像素必须落在 pal3 + EXTRA_RAMPS 的离散色阶内
- 尺寸: sheet == frame_size * frame_count (逐格等距切分)
"""
import json
import os
import sys

import numpy as np
from PIL import Image

DEFAULT = r"C:\Users\11265\Doubao\chats\2026-12-18\new-chat-2\art_delivery\p0"
ROOT = sys.argv[1] if len(sys.argv) > 1 else DEFAULT
PAL3 = os.path.join(os.path.dirname(ROOT), "..", "build", "pal3.py")
PXK = os.path.join(os.path.dirname(ROOT), "..", "build", "p0", "pxk.py")

# 独立重建允许色票集合（读生成脚本的色阶定义，只取颜色表，不采信其统计结论）
BASE_RAMPS = {
    "night": ["#0C131A", "#121A23", "#17212B", "#1E2A36", "#263543", "#2F4050"],
    "slate": ["#1E2830", "#27323B", "#2E3B44", "#34434B", "#3F4E57", "#4B5B64", "#586872", "#667780", "#76878F", "#8A9A9F"],
    "moss": ["#19221A", "#222D22", "#2C382B", "#374434", "#43513E", "#4B5A45", "#52624E", "#5F7058", "#6C7D64", "#7A8B70", "#899A7E", "#98A98B"],
    "teal": ["#1B3538", "#234245", "#2B4E51", "#34595B", "#3D6465", "#457070", "#4D8280", "#5C908D", "#6E9E9B", "#82ADAA", "#96BDBA", "#ABCFCB"],
    "gold": ["#4A3A20", "#56442A", "#624F33", "#6E5A3C", "#7B6645", "#88734F", "#968059", "#A48D63", "#B79A60", "#C2A974", "#CFB88A", "#DDD0A2"],
    "dirt": ["#2A211A", "#332921", "#3D3227", "#473B2E", "#524436", "#5D4E3E", "#695947", "#756451", "#81705C", "#8E7C66", "#9C8A72"],
    "ice": ["#7FB0B2", "#8FBCC0", "#A5D7D8", "#B8E2E2", "#D2ECEC"],
}
EXTRA = {
    "ice": ["#7FB0B2", "#8FBCC0", "#A5D7D8", "#B8E2E2", "#D2ECEC", "#E8FAF8"],
    "cream": ["#7A6A55", "#A8946F", "#D4BE93", "#F2E2B8", "#FFF4D0", "#FFFBE6"],
    "ember": ["#3E1C14", "#6B2A1A", "#9C3E20", "#C85A26", "#EE7F2E", "#FFA53C", "#FFC766", "#FFE29A"],
    "acid": ["#223018", "#35491F", "#4E6A28", "#6C8C34", "#8FBE48", "#A8E673", "#C8F59A"],
    "volt": ["#4A3A14", "#7A6020", "#A98A2A", "#D6B434", "#F6DC5A", "#FFF2A0"],
    "void": ["#1E1628", "#2E2240", "#443260", "#5C4482", "#7558A0", "#9678C2", "#BBA0DD"],
    "breeze": ["#2E4A3A", "#446C54", "#5F9070", "#7FB48E", "#A2D2AC", "#C8ECCC", "#E6F8E4"],
}
ALLOWED = set()
for ramp in BASE_RAMPS.values():
    for h in ramp:
        ALLOWED.add(tuple(int(h[i:i+2], 16) for i in (1, 3, 5)))
for ramp in EXTRA.values():
    for h in ramp:
        ALLOWED.add(tuple(int(h[i:i+2], 16) for i in (1, 3, 5)))

BUDGET = {"crystal": 56, "tower": 56, "vfx": 40, "mob": 72}
ICON_KEYS = {"module_icons"}


def frame_metrics(px):
    """px: HxWx4 int array, single frame. Return colour/same_adj/isolated/out_of_palette."""
    alpha = px[:, :, 3]
    m = alpha > 127
    n = int(m.sum())
    if n == 0:
        return dict(colours=0, same_adj=None, isolated=None, oop=0, opaque=0)
    rgb = px[:, :, :3]
    cols = rgb[m]
    colours = len({tuple(v) for v in cols})
    # out of palette
    oop = 0
    for v in {tuple(int(x) for x in c) for c in cols}:
        if v not in ALLOWED:
            oop += 1
    # same-adjacency (4-neighbour, both opaque)
    left = m[:, :-1] & m[:, 1:]
    up = m[:-1, :] & m[1:, :]
    same = 0
    pairs = 0
    for mask, sa, sb in (
        (left, (slice(None), slice(None, -1)), (slice(None), slice(1, None))),
        (up, (slice(None, -1), slice(None)), (slice(1, None), slice(None))),
    ):
        a = rgb[sa][mask]
        b = rgb[sb][mask]
        if len(a):
            same += int((a == b).all(axis=1).sum())
            pairs += len(a)
    same_adj = same / pairs if pairs else 0.0
    # isolated: opaque pixel with no same-colour opaque 4-neighbour
    lab = {}
    h, w = m.shape
    ys, xs = np.nonzero(m)
    labels = np.full((h, w), -1, np.int32)
    for y, x in zip(ys, xs):
        key = tuple(int(v) for v in rgb[y, x])
        if key not in lab:
            lab[key] = len(lab)
        labels[y, x] = lab[key]
    iso = 0
    for y, x in zip(ys, xs):
        l = labels[y, x]
        if not ((y > 0 and labels[y-1, x] == l) or (y+1 < h and labels[y+1, x] == l)
                or (x > 0 and labels[y, x-1] == l) or (x+1 < w and labels[y, x+1] == l)):
            iso += 1
    return dict(colours=colours, same_adj=round(same_adj, 4),
                isolated=round(iso / n, 4), oop=oop, opaque=n)


def split_frames(px, fw, fh, count):
    """横向等距切帧；module_icons 为 6列x2行网格。"""
    h, w = px.shape[:2]
    frames = []
    if count <= 0:
        return frames
    if w == fw * count and h == fh:  # 单行横排
        for i in range(count):
            frames.append(px[:, i*fw:(i+1)*fw])
    elif count == 11 and w == fw * 6 and h == fh * 2:  # 6x2 图标网格 (12格, 末格空)
        for i in range(count):
            r, c = divmod(i, 6)
            frames.append(px[r*fh:(r+1)*fh, c*fw:(c+1)*fw])
    else:
        frames.append(px)
    return frames


def main():
    report = {"root": ROOT, "verdict": "PASS", "checks": [], "assets": []}
    def check(name, ok, detail):
        report["checks"].append(dict(name=name, ok=bool(ok), detail=detail))
        if not ok:
            report["verdict"] = "FAIL"

    man = json.load(open(os.path.join(ROOT, "manifest.json"), encoding="utf-8"))
    all_ok = True
    group_stats = {}
    for group, assets in man["groups"].items():
        g_rows = []
        for key, spec in assets.items():
            path = os.path.join(ROOT, spec["file"])
            if not os.path.exists(path):
                check(f"{group}/{key} exists", False, "MISSING")
                all_ok = False
                continue
            im = Image.open(path).convert("RGBA")
            px = np.asarray(im, dtype=np.int16)
            fw, fh = spec["frame_size"]
            cnt = spec["frame_count"]
            expected = (fw * cnt, fh) if not (key == "module_icons") else (fw * 6, fh * 2)
            size_ok = im.size == expected
            # alpha binary on whole sheet
            alpha_vals = set(int(v) for v in np.unique(px[:, :, 3]))
            alpha_ok = alpha_vals <= {0, 255}
            frames = split_frames(px, fw, fh, cnt)
            fmetrics = [frame_metrics(f) for f in frames]
            max_col = max(f["colours"] for f in fmetrics)
            min_adj = min(f["same_adj"] for f in fmetrics if f["same_adj"] is not None)
            max_iso = max(f["isolated"] for f in fmetrics if f["isolated"] is not None)
            total_oop = sum(f["oop"] for f in fmetrics)
            budget = 24 if key in ICON_KEYS else BUDGET[group]
            ok = (size_ok and alpha_ok and max_col <= budget
                  and min_adj >= 0.55 and max_iso <= 0.05 and total_oop == 0)
            row = dict(group=group, key=key, size=list(im.size), expected=list(expected),
                       frames=len(frames), max_col=max_col, budget=budget,
                       min_adj=min_adj, max_iso=max_iso, oop=total_oop,
                       alpha=sorted(alpha_vals)[:6], pass_=ok)
            report["assets"].append(row)
            g_rows.append(row)
            if not ok:
                all_ok = False
        group_stats[group] = dict(
            assets=len(g_rows), passed=sum(1 for r in g_rows if r["pass_"]),
            max_col=max((r["max_col"] for r in g_rows), default=0),
            min_adj=min((r["min_adj"] for r in g_rows if r["min_adj"] is not None), default=1.0),
            max_iso=max((r["max_iso"] for r in g_rows), default=0.0),
        )
    check("all 25 assets pass independent metrics", all_ok,
          "fails=" + ",".join(r["key"] for r in report["assets"] if not r["pass_"]))
    check("group counts 6/5/8/6",
          [group_stats[g]["assets"] for g in ("crystal", "tower", "vfx", "mob")] == [6, 5, 8, 6],
          str({g: group_stats[g]["assets"] for g in group_stats}))
    report["groups"] = group_stats

    out = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "design", "p0_assets_verify.json")
    with open(out, "w", encoding="utf-8") as f:
        json.dump(report, f, ensure_ascii=False, indent=1)
    print("VERDICT:", report["verdict"])
    for c in report["checks"]:
        print(("PASS " if c["ok"] else "FAIL ") + c["name"] + " :: " + c["detail"])
    print("--- per group ---")
    for g, s in group_stats.items():
        print(f"  {g}: {s['passed']}/{s['assets']} max_col={s['max_col']} min_adj={s['min_adj']} max_iso={s['max_iso']}")
    print("--- fails ---")
    for r in report["assets"]:
        if not r["pass_"]:
            print("  ", r["key"], "size", r["size"], "exp", r["expected"],
                  "col", r["max_col"], "/", r["budget"], "adj", r["min_adj"],
                  "iso", r["max_iso"], "oop", r["oop"], "alpha", r["alpha"])
    print("report ->", os.path.abspath(out))
    return 0 if report["verdict"] == "PASS" else 1


if __name__ == "__main__":
    sys.exit(main())
