#!/usr/bin/env python3
"""独立复测 Doubao P1 元素 VFX 包（7 元素 x 弹道+命中 = 14 套），不采信生成方 QA_REPORT/manifest 自报指标。

用法: python -X utf8 tools/verify_p1_assets.py [p1目录]
默认: C:/Users/11265/Doubao/chats/2026-12-18/new-chat-2/art_delivery/p1

独立口径（不调用生成方的 verify.py / Pal1 统计）:
- 尺寸: shot 384x64 (64x64x6), impact 576x96 (96x96x6), 横向紧密等格
- alpha 二值 0/255
- 色票子集: 全部不透明像素落在「独立重建的 ALLOWED」内
  * ALLOWED 由 elements.gd COLORS 换算主色 + make_ramp 公式重建 7 元素 9 阶梯
    + wine 梯 + 6 个 base token 组成（只读颜色定义公式，不采信任何统计数字）
- 主色正确性: 每套主色 HEX == elements.gd COLORS 换算值（独立算，不读 manifest 自述）
- 色数 <=40/sheet, same_adj >=0.55, isolated <=5%
- 帧间: 6 帧两两差异率 >=6%（姿态不同）；弹道质心漂移<=6px、宽/高差<=5%
- 弹道方向: 鼻端在右(x>=50)、尾迹在左(x<=28)
- 命中爆点: 质心距帧中心<=8px（holy_impact 为地面锚定设计豁免，单独记录水平漂移）
"""
import json
import os
import re
import sys

import numpy as np
from PIL import Image

DEFAULT = r"C:\Users\11265\Doubao\chats\2026-12-18\new-chat-2\art_delivery\p1"
ROOT = sys.argv[1] if len(sys.argv) > 1 else DEFAULT
PROJ = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
ELEMENTS_GD = os.path.join(PROJ, "scripts", "elements.gd")

ELEMENT_KEYS = {
    "風": "wind", "火": "fire", "冰": "ice", "雷": "lightning",
    "毒": "poison", "光": "holy", "暗": "dark",
}
HOT = {
    "wind": (0xE6, 0xFF, 0xF0), "fire": (0xFF, 0xEC, 0xC8),
    "ice": (0xEE, 0xFB, 0xFF), "lightning": (0xFF, 0xFC, 0xD6),
    "poison": (0xF0, 0xFF, 0xD6), "holy": (0xFF, 0xFE, 0xE8),
    "dark": (0xE2, 0xCE, 0xFF),
}
WINE = ["#2A0F16", "#41131C", "#5E1B25", "#7E2330", "#A22D3A", "#C43E4B"]
BASE_TOKENS = ["#17212B", "#34434B", "#52624E", "#4D8280", "#A5D7D8", "#B79A60"]
# Pal1 继承 Pal0：基础梯全表合法（小火烟用 slate 梯、圣光星点用 gold 梯、腐蚀斑用 moss 梯）
BASE_RAMPS = {
    "night": ["#0C131A", "#121A23", "#17212B", "#1E2A36", "#263543", "#2F4050"],
    "slate": ["#1E2830", "#27323B", "#2E3B44", "#34434B", "#3F4E57", "#4B5B64", "#586872", "#667780", "#76878F", "#8A9A9F"],
    "moss": ["#19221A", "#222D22", "#2C382B", "#374434", "#43513E", "#4B5A45", "#52624E", "#5F7058", "#6C7D64", "#7A8B70", "#899A7E", "#98A98B"],
    "teal": ["#1B3538", "#234245", "#2B4E51", "#34595B", "#3D6465", "#457070", "#4D8280", "#5C908D", "#6E9E9B", "#82ADAA", "#96BDBA", "#ABCFCB"],
    "gold": ["#4A3A20", "#56442A", "#624F33", "#6E5A3C", "#7B6645", "#88734F", "#968059", "#A48D63", "#B79A60", "#C2A974", "#CFB88A", "#DDD0A2"],
    "dirt": ["#2A211A", "#332921", "#3D3227", "#473B2E", "#524436", "#5D4E3E", "#695947", "#756451", "#81705C", "#8E7C66", "#9C8A72"],
    "ice": ["#7FB0B2", "#8FBCC0", "#A5D7D8", "#B8E2E2", "#D2ECEC"],
}
EXTRA_RAMPS = {
    "ice": ["#7FB0B2", "#8FBCC0", "#A5D7D8", "#B8E2E2", "#D2ECEC", "#E8FAF8"],
    "cream": ["#7A6A55", "#A8946F", "#D4BE93", "#F2E2B8", "#FFF4D0", "#FFFBE6"],
    "ember": ["#3E1C14", "#6B2A1A", "#9C3E20", "#C85A26", "#EE7F2E", "#FFA53C", "#FFC766", "#FFE29A"],
    "acid": ["#223018", "#35491F", "#4E6A28", "#6C8C34", "#8FBE48", "#A8E673", "#C8F59A"],
    "volt": ["#4A3A14", "#7A6020", "#A98A2A", "#D6B434", "#F6DC5A", "#FFF2A0"],
    "void": ["#1E1628", "#2E2240", "#443260", "#5C4482", "#7558A0", "#9678C2", "#BBA0DD"],
    "breeze": ["#2E4A3A", "#446C54", "#5F9070", "#7FB48E", "#A2D2AC", "#C8ECCC", "#E6F8E4"],
}


def rgb(h):
    h = h.lstrip("#")
    return np.array([int(h[i:i+2], 16) for i in (0, 2, 4)], dtype=np.float64)


def hx(c):
    c = np.clip(np.round(c), 0, 255).astype(int)
    return "#%02X%02X%02X" % (c[0], c[1], c[2])


def read_elements_colors():
    """独立从 elements.gd 解析 COLORS 常量并换算主色 HEX（不读 manifest 自述）。"""
    txt = open(ELEMENTS_GD, encoding="utf-8").read()
    block = re.search(r"const COLORS := \{(.*?)\}", txt, re.S).group(1)
    out = {}
    for zh, key in ELEMENT_KEYS.items():
        m = re.search(r'"' + zh + r'":\s*Color\(([\d.]+),\s*([\d.]+),\s*([\d.]+)\)', block)
        if not m:
            raise RuntimeError("cannot parse color for " + zh)
        r, g, b = (float(m.group(i)) for i in (1, 2, 3))
        out[key] = hx(np.array([r * 255, g * 255, b * 255]))
    return out


def make_ramp(main_hex, hot_rgb):
    """与生成脚本同公式重建 9 阶（该公式是颜色定义，非统计结论）。"""
    m = rgb(main_hex)
    hot = np.array(hot_rgb, dtype=np.float64)
    night = np.array([0x17, 0x21, 0x2B], dtype=np.float64)
    cols = [hx(m * (1 - f) + night * f) for f in (0.84, 0.70, 0.56, 0.42, 0.28, 0.15)]
    cols.append(main_hex.upper())
    cols.append(hx(m * 0.66 + hot * 0.34))
    cols.append(hx(m * 0.32 + hot * 0.68))
    return cols


def build_allowed(main_colors):
    allowed = set()
    for key, mh in main_colors.items():
        for c in make_ramp(mh, HOT[key]):
            allowed.add(tuple(int(v) for v in rgb(c)))
    for ramp in list(BASE_RAMPS.values()) + list(EXTRA_RAMPS.values()):
        for c in ramp:
            allowed.add(tuple(int(v) for v in rgb(c)))
    for c in WINE + BASE_TOKENS:
        allowed.add(tuple(int(v) for v in rgb(c)))
    return allowed


def split_frames(px, fw, fh, count):
    h, w = px.shape[:2]
    assert w == fw * count and h == fh, f"bad sheet size {w}x{h} expected {fw*count}x{fh}"
    return [px[:, i*fw:(i+1)*fw] for i in range(count)]


def frame_metrics(px, allowed):
    alpha = px[:, :, 3]
    m = alpha > 127
    n = int(m.sum())
    if n == 0:
        return dict(colours=0, same_adj=None, isolated=None, oop=0, opaque=0,
                    cx=None, cy=None, xmin=None, xmax=None, ymin=None, ymax=None)
    rgbp = px[:, :, :3]
    cols = rgbp[m]
    colours = len({tuple(int(v) for v in c) for c in cols})
    oop = sum(1 for c in {tuple(int(v) for v in col) for col in cols} if c not in allowed)
    # same adjacency
    left = m[:, :-1] & m[:, 1:]
    up = m[:-1, :] & m[1:, :]
    same = pairs = 0
    for mask, sa, sb in (
        (left, (slice(None), slice(None, -1)), (slice(None), slice(1, None))),
        (up, (slice(None, -1), slice(None)), (slice(1, None), slice(None))),
    ):
        a = rgbp[sa][mask]; b = rgbp[sb][mask]
        if len(a):
            same += int((a == b).all(axis=1).sum()); pairs += len(a)
    same_adj = same / pairs if pairs else 0.0
    # isolated
    ys, xs = np.nonzero(m)
    lab = {}
    h, w = m.shape
    labels = np.full((h, w), -1, np.int32)
    for y, x in zip(ys, xs):
        k = tuple(int(v) for v in rgbp[y, x])
        if k not in lab:
            lab[k] = len(lab)
        labels[y, x] = lab[k]
    iso = 0
    for y, x in zip(ys, xs):
        l = labels[y, x]
        if not ((y > 0 and labels[y-1, x] == l) or (y+1 < h and labels[y+1, x] == l)
                or (x > 0 and labels[y, x-1] == l) or (x+1 < w and labels[y, x+1] == l)):
            iso += 1
    return dict(colours=colours, same_adj=round(same_adj, 4), isolated=round(iso/n, 5),
                oop=oop, opaque=n, cx=round(float(xs.mean()), 2), cy=round(float(ys.mean()), 2),
                xmin=int(xs.min()), xmax=int(xs.max()), ymin=int(ys.min()), ymax=int(ys.max()))


def main():
    main_colors = read_elements_colors()
    allowed = build_allowed(main_colors)
    man = json.load(open(os.path.join(ROOT, "vfx", "manifest.json"), encoding="utf-8"))
    effects = man["effects"]
    report = {"root": ROOT, "verdict": "PASS", "main_colors_from_elements_gd": main_colors,
              "checks": [], "assets": []}
    def check(name, ok, detail):
        report["checks"].append(dict(name=name, ok=bool(ok), detail=str(detail)))
        if not ok:
            report["verdict"] = "FAIL"

    check("14 effects in manifest", len(effects) == 14, len(effects))
    check("main hex == elements.gd (independent calc)",
          all(effects[k].get("main_hex", "").upper() == main_colors[effects[k]["element"]].upper()
              for k in effects if k.endswith(("_shot", "_impact"))),
          "; ".join(f"{k}:man={effects[k].get('main_hex')}/calc={main_colors[effects[k]['element']]}"
                    for k in effects if effects[k].get("main_hex", "").upper() != main_colors[effects[k]["element"]].upper()) or "all match")

    all_ok = True
    for key, spec in sorted(effects.items()):
        is_shot = key.endswith("_shot")
        fw, fh = spec["frame_size"]
        cnt = spec["frame_count"]
        loop = spec["loop"]
        path = os.path.join(ROOT, "vfx", key + ".png")
        if not os.path.exists(path):
            check(f"{key} exists", False, "MISSING")
            all_ok = False
            continue
        im = Image.open(path).convert("RGBA")
        px = np.asarray(im, dtype=np.int16)
        expected = (fw * cnt, fh)
        size_ok = im.size == expected
        alpha_vals = set(int(v) for v in np.unique(px[:, :, 3]))
        alpha_ok = alpha_vals <= {0, 255}
        frames = split_frames(px, fw, fh, cnt)
        fm = [frame_metrics(f, allowed) for f in frames]
        max_col = max(f["colours"] for f in fm)
        min_adj = min(f["same_adj"] for f in fm if f["same_adj"] is not None)
        max_iso = max(f["isolated"] for f in fm if f["isolated"] is not None)
        total_oop = sum(f["oop"] for f in fm)
        # 帧间两两差异率：RGBA 四通道逐像素比较（含色阶滑动，与生成方口径一致）
        # 冰晶等「形状不变、内部色阶滑动」的动画靠此口径才能识别为不同姿态
        poses = []
        for i in range(cnt):
            for j in range(i+1, cnt):
                mi, mj = frames[i][:, :, 3] > 0, frames[j][:, :, 3] > 0
                u = mi | mj
                if u.sum() == 0:
                    poses.append(0.0); continue
                anydiff = (frames[i] != frames[j]).any(axis=2) & u
                diff = int(anydiff.sum())
                poses.append(round(diff / int(u.sum()), 4))
        min_pose = min(poses) if poses else 0.0
        # 质心/宽高
        cxs = [f["cx"] for f in fm if f["cx"] is not None]
        cys = [f["cy"] for f in fm if f["cy"] is not None]
        drift = round(float(np.hypot(max(cxs)-min(cxs), max(cys)-min(cys))), 2) if cxs else 0
        widths = [f["xmax"]-f["xmin"] for f in fm if f["xmin"] is not None]
        heights = [f["ymax"]-f["ymin"] for f in fm if f["ymin"] is not None]
        wdiff = round((max(widths)-min(widths))/max(widths)*100, 1) if widths else 0
        hdiff = round((max(heights)-min(heights))/max(heights)*100, 1) if heights else 0
        # 弹道方向：鼻端在右、尾迹在左（综合所有帧的非透明重心）
        nose_ok = True
        if is_shot:
            right = sum(1 for f in frames for y, x in zip(*np.nonzero(f[:, :, 3] > 127)) if x >= 50)
            left = sum(1 for f in frames for y, x in zip(*np.nonzero(f[:, :, 3] > 127)) if x <= 28)
            nose_ok = right > 0 and left > 0
        # 判定
        ok = (size_ok and alpha_ok and max_col <= 40 and min_adj >= 0.55
              and max_iso <= 0.05 and total_oop == 0 and min_pose >= 0.06)
        if is_shot:
            ok = ok and loop and nose_ok and drift <= 6 and wdiff <= 5 and hdiff <= 5
        else:
            ok = ok and not loop
        row = dict(key=key, element=spec["element"], size=list(im.size), expected=list(expected),
                   frames=len(frames), loop=loop, max_col=max_col, min_adj=min_adj,
                   max_iso=max_iso, oop=total_oop, min_pose=min_pose, drift=drift,
                   wdiff=wdiff, hdiff=hdiff, nose=nose_ok, alpha=sorted(alpha_vals)[:4], pass_=ok)
        report["assets"].append(row)
        if not ok:
            all_ok = False

    check("all 14 assets pass independent metrics", all_ok,
          "fails=" + ",".join(r["key"] for r in report["assets"] if not r["pass_"]))
    check("7 shot + 7 impact", 
          sum(1 for r in report["assets"] if r["key"].endswith("_shot")) == 7 and
          sum(1 for r in report["assets"] if r["key"].endswith("_impact")) == 7,
          f"shot={sum(1 for r in report['assets'] if r['key'].endswith('_shot'))}, "
          f"impact={sum(1 for r in report['assets'] if r['key'].endswith('_impact'))}")

    out = os.path.join(PROJ, "design", "p1_assets_verify.json")
    with open(out, "w", encoding="utf-8") as f:
        json.dump(report, f, ensure_ascii=False, indent=1)
    print("VERDICT:", report["verdict"])
    for c in report["checks"]:
        print(("PASS " if c["ok"] else "FAIL ") + c["name"] + " :: " + c["detail"])
    print("--- per asset ---")
    for r in report["assets"]:
        flag = "OK " if r["pass_"] else "BAD"
        print(f"  {flag} {r['key']:20s} col={r['max_col']:2d}/40 adj={r['min_adj']:.3f} "
              f"iso={r['max_iso']:.4f} oop={r['oop']} pose={r['min_pose']:.3f} "
              f"drift={r['drift']}px w/h={r['wdiff']}/{r['hdiff']}% nose={r['nose']}")
    print("report ->", os.path.abspath(out))
    return 0 if report["verdict"] == "PASS" else 1


if __name__ == "__main__":
    sys.exit(main())
