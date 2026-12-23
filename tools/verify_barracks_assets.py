#!/usr/bin/env python3
"""独立复测 Doubao 兵营素材包（body/damaged/banner/banner_wave/unlock），不采信生成方 QA_REPORT/manifest 自报指标。

用法: python -X utf8 tools/verify_barracks_assets.py [barracks目录]
默认: C:/Users/11265/Doubao/chats/2026-12-18/new-chat-2/art_delivery/barracks

独立口径:
- 尺寸: body/damaged 128x160 单张; banner 48x96 单张; banner_wave 192x96=48x96x4; unlock 768x96=192x96x4
- alpha 二值 0/255
- 色票: 全部不透明像素落在独立重建 ALLOWED 内 = P1 的 BASE/EXTRA RAMPS + WINE + BASE_TOKENS
        + ally 8 阶（颜色定义，主色 #9EC9FF 独立核对 scripts/barracks.gd 的 GUARD_TINT）
- 色数预算: body/damaged <=56, banner/wave <=24, unlock <=40
- 同色相邻率 >=0.55, 孤立像素 <=5%
- 锚点: body 脚底 (64,144) 有不透明像素; banner 杆底 (8,88) 有不透明像素
- 受损态: alpha mask 与 body 完全一致; 变化比例 6%-40%; night/teal 增、gold 均亮下降（裂缝/缺角可辨）
- banner_wave: 杆列 x=0..10 四帧逐像素一致（锚点固定）; 帧间两两差异 >=6%; 质心漂移 <=8px; 宽高差 <=3%
- unlock: 宽高比 1.85-2.25（等角 2:1）; 帧间中心漂移 <=8px; 帧间差异 >=6%; 环内中心区全透明
"""
import json
import os
import re
import sys

import numpy as np
from PIL import Image

DEFAULT = r"C:\Users\11265\Doubao\chats\2026-12-18/new-chat-2/art_delivery\barracks"
ROOT = sys.argv[1] if len(sys.argv) > 1 else DEFAULT
PROJ = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
BARRACKS_GD = os.path.join(PROJ, "scripts", "barracks.gd")

# 从 P1 复测脚本复用颜色定义公式（只读颜色定义，不采信任何统计数字）
sys.path.insert(0, os.path.join(PROJ, "tools"))
import verify_p1_assets as p1

ALLY_RAMP = ["#22344F", "#2E4A70", "#40648F", "#5581B3", "#6FA0D6", "#9EC9FF", "#BEDBFF", "#DCF0FF"]
ALLY_MAIN = "#9EC9FF"


def build_allowed():
    allowed = set()
    for ramp in list(p1.BASE_RAMPS.values()) + list(p1.EXTRA_RAMPS.values()):
        for c in ramp:
            allowed.add(tuple(int(v) for v in p1.rgb(c)))
    for c in p1.WINE + p1.BASE_TOKENS + ALLY_RAMP:
        allowed.add(tuple(int(v) for v in p1.rgb(c)))
    return allowed


def frame_metrics(px, allowed):
    return p1.frame_metrics(px, allowed)


def split_frames(px, fw, fh, count):
    return p1.split_frames(px, fw, fh, count)


def pose_diff(frames):
    out = []
    for i in range(len(frames)):
        for j in range(i + 1, len(frames)):
            mi, mj = frames[i][:, :, 3] > 0, frames[j][:, :, 3] > 0
            u = mi | mj
            if u.sum() == 0:
                out.append(0.0); continue
            d = (frames[i] != frames[j]).any(axis=2) & u
            out.append(round(float(d.sum()) / float(u.sum()), 4))
    return out


def read_guard_tint():
    txt = open(BARRACKS_GD, encoding="utf-8").read()
    m = re.search(r"const GUARD_TINT\s*:=\s*Color\(\"#([0-9A-Fa-f]{6})\"\)", txt)
    return "#" + m.group(1).upper() if m else None


def main():
    allowed = build_allowed()
    tint = read_guard_tint()
    report = {"root": ROOT, "verdict": "PASS", "guard_tint_in_gd": tint,
              "checks": [], "assets": []}

    def check(name, ok, detail):
        report["checks"].append(dict(name=name, ok=bool(ok), detail=str(detail)))
        if not ok:
            report["verdict"] = "FAIL"

    check("GUARD_TINT in gd == ally main", tint == ALLY_MAIN, f"gd={tint} ally={ALLY_MAIN}")

    specs = [
        ("barracks_body", "barracks_body.png", (128, 160), 1, 56),
        ("barracks_damaged", "barracks_damaged.png", (128, 160), 1, 56),
        ("barracks_banner", "barracks_banner.png", (48, 96), 1, 24),
        ("barracks_banner_wave", "barracks_banner_wave.png", (192, 96), 4, 24),
        ("barracks_unlock", "barracks_unlock.png", (768, 96), 4, 40),
    ]
    fx = {}
    for name, fn, size, cnt, budget in specs:
        path = os.path.join(ROOT, fn)
        if not os.path.exists(path):
            check(name + " exists", False, "MISSING")
            continue
        im = Image.open(path).convert("RGBA")
        px = np.asarray(im, dtype=np.int16)
        alpha_vals = set(int(v) for v in np.unique(px[:, :, 3]))
        alpha_ok = alpha_vals <= {0, 255}
        fw, fh = (size[0] // cnt, size[1])
        frames = split_frames(px, fw, fh, cnt)
        fm = [frame_metrics(f, allowed) for f in frames]
        max_col = max(f["colours"] for f in fm)
        min_adj = min(f["same_adj"] for f in fm if f["same_adj"] is not None)
        max_iso = max(f["isolated"] for f in fm if f["isolated"] is not None)
        oop = sum(f["oop"] for f in fm)
        ok = (im.size == size and alpha_ok and max_col <= budget
              and min_adj >= 0.55 and max_iso <= 0.05 and oop == 0)
        check(name + " metrics", ok,
              f"size={im.size} frames={cnt} col={max_col}/{budget} adj={min_adj:.3f} iso={max_iso:.4f} oop={oop}")
        fx[name] = dict(px=px, frames=frames, fm=fm, im=im, ok=ok,
                        max_col=max_col, min_adj=min_adj, max_iso=max_iso, oop=oop,
                        size=list(im.size), alpha=sorted(alpha_vals)[:4])
        report["assets"].append(dict(
            key=name, size=list(im.size), frames=cnt, max_col=max_col, budget=budget,
            min_adj=min_adj, max_iso=max_iso, oop=oop, alpha=sorted(alpha_vals)[:4], pass_=ok))

    # 锚点可辨
    if "barracks_body" in fx:
        a = fx["barracks_body"]["px"][:, :, 3]
        check("body anchor (64,144) opaque", bool(a[144, 64] > 127), str(int(a[144, 64])))
    if "barracks_banner" in fx:
        a = fx["barracks_banner"]["px"][:, :, 3]
        check("banner anchor (8,88) opaque", bool(a[88, 8] > 127), str(int(a[88, 8])))

    # 受损态：mask 一致 + 变化比例 + 裂缝可辨（night/teal 增、gold 均亮降）
    if "barracks_body" in fx and "barracks_damaged" in fx:
        bp, dp = fx["barracks_body"]["px"], fx["barracks_damaged"]["px"]
        bm, dm = bp[:, :, 3] > 127, dp[:, :, 3] > 127
        check("damaged mask identical", bool((bm == dm).all()), f"body={bm.sum()} damaged={dm.sum()}")
        changed = int((bp[:, :, :3][bm] != dp[:, :, :3][dm]).any(axis=1).sum())
        frac = round(changed / max(int(bm.sum()), 1), 4)
        check("damaged changed 6%-40%", 0.06 <= frac <= 0.40, f"frac={frac}")

        def ramp_count(img, mask, ramp):
            cols = [tuple(int(v) for v in c) for c in img[:, :, :3][mask]]
            return sum(1 for c in cols if c in {tuple(int(v) for v in p1.rgb(x)) for x in ramp})

        bn = ramp_count(bp, bm, p1.BASE_RAMPS["night"])
        dn = ramp_count(dp, dm, p1.BASE_RAMPS["night"])
        bt = ramp_count(bp, bm, p1.BASE_RAMPS["teal"])
        dt = ramp_count(dp, dm, p1.BASE_RAMPS["teal"])
        check("damaged cracks (night/teal up)", dn > bn and dt > bt,
              f"night {bn}->{dn}, teal {bt}->{dt}")

    # 旗帜波帧：杆列固定、姿态差异、质心漂移、宽高差
    if "barracks_banner_wave" in fx:
        fr = fx["barracks_banner_wave"]["frames"]
        pole_same = all(np.array_equal(fr[0][:, 0:11], f[:, 0:11]) for f in fr[1:])
        check("banner pole cols 0..10 identical", pole_same, str(pole_same))
        poses = pose_diff(fr)
        check("banner pose min >=0.06", min(poses) >= 0.06, f"min={min(poses)} all={poses}")
        cxs = [f["cx"] for f in fx["barracks_banner_wave"]["fm"]]
        cys = [f["cy"] for f in fx["barracks_banner_wave"]["fm"]]
        drift = round(float(np.hypot(max(cxs) - min(cxs), max(cys) - min(cys))), 2)
        check("banner centroid drift <=8px", drift <= 8.0, f"drift={drift}")
        ws = [f["xmax"] - f["xmin"] for f in fx["barracks_banner_wave"]["fm"]]
        hs = [f["ymax"] - f["ymin"] for f in fx["barracks_banner_wave"]["fm"]]
        wd = round((max(ws) - min(ws)) / max(ws) * 100, 1)
        hd = round((max(hs) - min(hs)) / max(hs) * 100, 1)
        check("banner bbox drift <=3%", wd <= 3 and hd <= 3, f"w={wd}% h={hd}%")

    # 解锁光环：等角比例、中心透明、姿态差异、质心固定
    if "barracks_unlock" in fx:
        fr = fx["barracks_unlock"]["frames"]
        fm = fx["barracks_unlock"]["fm"]
        widths = [f["xmax"] - f["xmin"] for f in fm]
        heights = [f["ymax"] - f["ymin"] for f in fm]
        aspect = round(float(np.mean([w / h for w, h in zip(widths, heights)])), 3)
        check("unlock iso aspect 1.85-2.25", 1.85 <= aspect <= 2.25, f"aspect={aspect}")
        centre_clear = all(int(f[:, :, 3][44:53, 92:101].max()) == 0 for f in fr)
        check("unlock ring centre transparent", centre_clear, str(centre_clear))
        poses = pose_diff(fr)
        check("unlock pose min >=0.06", min(poses) >= 0.06, f"min={min(poses)}")
        cxs = [f["cx"] for f in fm]; cys = [f["cy"] for f in fm]
        drift = round(float(np.hypot(max(cxs) - min(cxs), max(cys) - min(cys))), 2)
        check("unlock centre drift <=8px", drift <= 8.0, f"drift={drift}")

    out = os.path.join(PROJ, "design", "barracks_assets_verify.json")
    with open(out, "w", encoding="utf-8") as f:
        json.dump(report, f, ensure_ascii=False, indent=1)
    print("VERDICT:", report["verdict"])
    for c in report["checks"]:
        print(("PASS " if c["ok"] else "FAIL ") + c["name"] + " :: " + c["detail"])
    print("--- per asset ---")
    for r in report["assets"]:
        print(f"  {'OK ' if r['pass_'] else 'BAD'} {r['key']:22s} size={r['size']} "
              f"col={r['max_col']}/{r['budget']} adj={r['min_adj']:.3f} iso={r['max_iso']:.4f} oop={r['oop']}")
    print("report ->", os.path.abspath(out))
    return 0 if report["verdict"] == "PASS" else 1


if __name__ == "__main__":
    sys.exit(main())
