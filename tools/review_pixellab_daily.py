# -*- coding: utf-8 -*-
"""PixelLab 8 向角色候選量化評審（A1 守軍弓手起用；PIL only）。
用法: python tools/review_pixellab_daily.py <rotations_dir> <out_contact_png> [--label NAME]
輸出: 每向色數／透明比／同色相鄰率／孤立像素率／bbox／半透明像素數，並產出 4x2 放大聯絡表。
"""
import os
import sys
from PIL import Image

DIRS = ["south", "south-west", "west", "north-west", "north", "north-east", "east", "south-east"]


def diff(a, b):
    return (abs(a[0] - b[0]) + abs(a[1] - b[1]) + abs(a[2] - b[2])) / 3.0


def review(path):
    im = Image.open(path).convert("RGBA")
    W, H = im.size
    px = im.load()
    total = W * H
    opaque = 0
    semi = 0
    colors = {}
    xs, ys = [], []
    for y in range(H):
        for x in range(W):
            r, g, b, a = px[x, y]
            if a == 0:
                continue
            if a < 255:
                semi += 1
            opaque += 1
            xs.append(x)
            ys.append(y)
            c = (r, g, b)
            colors[c] = colors.get(c, 0) + 1
    # adjacency metrics on fully opaque subject pixels
    n = same = high = 0
    for y in range(H):
        for x in range(W):
            if px[x, y][3] != 255:
                continue
            c = px[x, y]
            for dx, dy in ((1, 0), (0, 1)):
                nx, ny = x + dx, y + dy
                if nx < W and ny < H and px[nx, ny][3] == 255:
                    d = diff(c, px[nx, ny])
                    n += 1
                    if d == 0:
                        same += 1
                    elif d > 30:
                        high += 1
    # isolated pixels (no 8-neighbour with identical colour)
    iso = 0
    for y in range(H):
        for x in range(W):
            if px[x, y][3] == 0:
                continue
            c = px[x, y]
            if not any(
                0 <= x + dx < W and 0 <= y + dy < H and (dx or dy) and px[x + dx, y + dy] == c
                for dy in (-1, 0, 1)
                for dx in (-1, 0, 1)
            ):
                iso += 1
    bbox = (min(xs), min(ys), max(xs), max(ys)) if xs else (0, 0, 0, 0)
    return {
        "size": (W, H),
        "colors": len(colors),
        "transparent_pct": round(100.0 * (total - opaque) / total, 1),
        "semi_px": semi,
        "same_adj_pct": round(100.0 * same / n, 1) if n else 0.0,
        "high_diff_pct": round(100.0 * high / n, 1) if n else 0.0,
        "isolated_pct": round(100.0 * iso / max(1, opaque), 2),
        "bbox": bbox,
        "bbox_wh": (bbox[2] - bbox[0] + 1, bbox[3] - bbox[1] + 1),
        "top_colors": sorted(colors.items(), key=lambda kv: -kv[1])[:5],
    }


def main():
    rdir = sys.argv[1]
    out = sys.argv[2]
    label = sys.argv[3] if len(sys.argv) > 3 else "8DIR"
    scale = 3
    cw = ch = 128 * scale
    pad = 16
    sheet = Image.new("RGBA", (4 * cw + 5 * pad, 2 * (ch + 14) + 3 * pad), (23, 33, 43, 255))
    for i, d in enumerate(DIRS):
        p = os.path.join(rdir, d + ".png")
        r = review(p)
        print(
            "%-12s %s colors=%d transp=%.1f%% semi=%d same_adj=%.1f%% diff>30=%.1f%% iso=%.2f%% bbox=%s wh=%s top=%s"
            % (d, r["size"], r["colors"], r["transparent_pct"], r["semi_px"], r["same_adj_pct"],
               r["high_diff_pct"], r["isolated_pct"], r["bbox"], r["bbox_wh"],
               ["#%02X%02X%02X x%d" % (c[0], c[1], c[2], k) for c, k in r["top_colors"][:3]])
        )
        im = Image.open(p).convert("RGBA").resize((cw, ch), Image.NEAREST)
        col, row = i % 4, i // 4
        x0 = pad + col * (cw + pad)
        y0 = pad + row * (ch + 14 + pad)
        # checker free neutral panel
        panel = Image.new("RGBA", (cw, ch), (28, 40, 50, 255))
        panel.alpha_composite(im)
        sheet.paste(panel, (x0, y0))
    sheet.convert("RGB").save(out)
    print("contact sheet ->", out)


if __name__ == "__main__":
    main()
