# -*- coding: utf-8 -*-
"""PixelLab pixminimax 動畫幀組評審（對位後比較；PIL only）。
用法: python tools/review_pixellab_anim.py <anim_dir> <out_strip_png>
檢查: 每幀 alpha 透明/色數/bbox/腳底基線/質心；幀間（質心對齊後）改變像素比例與 IoU；
偵測 D-11 同姿、D-15 幀位漂移、D-16 兩姿態交替。
"""
import os
import sys
from PIL import Image


def stats(im):
    W, H = im.size
    px = im.load()
    xs = ys = 0
    n = 0
    sx = sy = 0.0
    cols = set()
    for y in range(H):
        for x in range(W):
            r, g, b, a = px[x, y]
            if a == 0:
                continue
            n += 1
            sx += x
            sy += y
            xs += 1
            cols.add((r, g, b))
            if x < getattr(stats, "_minx", W):
                pass
    return n


def analyze(im):
    W, H = im.size
    px = im.load()
    minx, miny, maxx, maxy = W, H, -1, -1
    n = 0
    sx = sy = 0.0
    cols = {}
    for y in range(H):
        for x in range(W):
            r, g, b, a = px[x, y]
            if a == 0:
                continue
            n += 1
            sx += x
            sy += y
            if x < minx:
                minx = x
            if x > maxx:
                maxx = x
            if y < miny:
                miny = y
            if y > maxy:
                maxy = y
            cols[(r, g, b)] = cols.get((r, g, b), 0) + 1
    return {
        "n": n, "cx": sx / max(1, n), "cy": sy / max(1, n),
        "bbox": (minx, miny, maxx, maxy), "w": maxx - minx + 1, "h": maxy - miny + 1,
        "colors": len(cols), "top": sorted(cols.items(), key=lambda kv: -kv[1])[0][0],
    }


def shifted_compare(a, b, st_a, st_b):
    """把 b 以質心差平移對齊到 a 的座標系後，回傳 (改變像素比例, IoU, 主色相同率)。"""
    W, H = a.size
    pa = a.load()
    pb = b.load()
    dx = int(round(st_a["cx"] - st_b["cx"]))
    dy = int(round(st_a["cy"] - st_b["cy"]))
    both = only = 0
    changed = 0
    for y in range(H):
        for x in range(W):
            ca = pa[x, y]
            bx, by = x - dx, y - dy
            cb = pb[bx, by] if 0 <= bx < W and 0 <= by < H else (0, 0, 0, 0)
            aa, ab = ca[3] > 0, cb[3] > 0
            if aa and ab:
                both += 1
                d = (abs(ca[0] - cb[0]) + abs(ca[1] - cb[1]) + abs(ca[2] - cb[2])) / 3.0
                if d > 24:
                    changed += 1
            elif aa or ab:
                only += 1
    union = both + only
    return (100.0 * changed / max(1, both + only), 100.0 * both / max(1, union), dx, dy)


def main():
    adir = sys.argv[1]
    out = sys.argv[2]
    frames = sorted(f for f in os.listdir(adir) if f.endswith(".png") and f.startswith("f"))
    ims = [Image.open(os.path.join(adir, f)).convert("RGBA") for f in frames]
    sts = [analyze(im) for im in ims]
    print("frames:", len(ims), "size:", ims[0].size)
    for f, s in zip(frames, sts):
        print("  %s opaque=%d colors=%d bbox=%s wh=%dx%d cx=%.1f cy=%.1f bottom=%d" % (
            f, s["n"], s["colors"], s["bbox"], s["w"], s["h"], s["cx"], s["cy"], s["bbox"][3]))
    ws = [s["w"] for s in sts]
    hs = [s["h"] for s in sts]
    bots = [s["bbox"][3] for s in sts]
    cys = [s["cy"] for s in sts]
    cxs = [s["cx"] for s in sts]
    print("  width range %d..%d (%.1f%%) | height range %d..%d (%.1f%%)" % (
        min(ws), max(ws), 100.0 * (max(ws) - min(ws)) / max(ws), min(hs), max(hs), 100.0 * (max(hs) - min(hs)) / max(hs)))
    print("  baseline(bottom) drift=%dpx | centroid x drift=%.1fpx y drift=%.1fpx" % (
        max(bots) - min(bots), max(cxs) - min(cxs), max(cys) - min(cys)))
    print("  pairwise (centroid-aligned): changed% / IoU% / dx,dy applied")
    n = len(ims)
    for i in range(n):
        row = []
        for j in range(i + 1, n):
            ch, iou, dx, dy = shifted_compare(ims[i], ims[j], sts[i], sts[j])
            row.append("%d-%d: chg=%.1f%% iou=%.1f%%" % (i, j, ch, iou))
        print("   ", " | ".join(row))
    # strip 5 per row at 3x
    S = 3
    cw = ims[0].size[0] * S
    per = 5
    rows = (n + per - 1) // per
    pad = 8
    sheet = Image.new("RGBA", (per * cw + (per + 1) * pad, rows * (cw + pad) + pad), (28, 40, 50, 255))
    for i, im in enumerate(ims):
        big = im.resize((cw, cw), Image.NEAREST)
        sheet.alpha_composite(big, (pad + (i % per) * (cw + pad), pad + (i // per) * (cw + pad)))
    sheet.convert("RGB").save(out)
    print("strip ->", out)


if __name__ == "__main__":
    main()
