"""英雄 8 向 2K 系列动作評審腳本（純 PIL，無 numpy）
用法: python tools/review_hero_actions.py "<資料夾或橫表路徑>"
  資料夾: 內含 frames 逐幀 PNG（512×576），檔名含 f0..fN
  或直接給 4096×576 / 2048×576 橫表
輸出: alpha/色板/同色相鄰/色差/孤立/基線/bbox/質心/IoU/幀唯一性
口徑與 walk 驗收一致（透明像素不計入相鄰統計；只比不透明像素）。
"""
import sys, os, glob, hashlib
from PIL import Image

PALETTE = None

def d3(a, b):
    return (abs(a[0]-b[0]) + abs(a[1]-b[1]) + abs(a[2]-b[2])) / 3.0

def load_frames(path):
    if os.path.isdir(path):
        files = sorted(glob.glob(os.path.join(path, "*.png")))
        return None, files, None
    im = Image.open(path).convert("RGBA")
    w, h = im.size
    fw = 512
    n = max(w // fw, 1)
    return im, None, [im.crop((i*fw, 0, (i+1)*fw, h)) for i in range(n)]

def analyze(im, palette):
    w, h = im.size
    px = im.load()
    opaque = []
    semi = 0
    alpha_set = set()
    for y in range(h):
        for x in range(w):
            r, g, b, a = px[x, y]
            alpha_set.add(a)
            if a == 0:
                continue
            if a < 255:
                semi += 1
            opaque.append((x, y))
    out_pal = 0
    cols = set()
    for x, y in opaque:
        c = px[x, y][:3]
        cols.add(c)
        if palette is not None and c not in palette:
            out_pal += 1
    n = same = high = 0
    dsum = 0.0
    for x, y in opaque:
        c0 = px[x, y]
        for dx, dy in ((1, 0), (0, 1)):
            x2, y2 = x + dx, y + dy
            if 0 <= x2 < w and 0 <= y2 < h and px[x2, y2][3] > 0:
                dd = d3(c0, px[x2, y2])
                n += 1
                dsum += dd
                same += (dd == 0)
                high += (dd > 30)
    iso = 0
    for x, y in opaque:
        c0 = px[x, y]
        ok = False
        for dy in (-1, 0, 1):
            for dx in (-1, 0, 1):
                if dx == 0 and dy == 0:
                    continue
                x2, y2 = x + dx, y + dy
                if 0 <= x2 < w and 0 <= y2 < h and px[x2, y2][3] > 0 and px[x2, y2] == c0:
                    ok = True
        iso += (not ok)
    xs = [p[0] for p in opaque]
    ys = [p[1] for p in opaque]
    rows = {}
    colcnt = {}
    for x, y in opaque:
        rows[y] = rows.get(y, 0) + 1
        colcnt[x] = colcnt.get(x, 0) + 1
    rows = [y for y, c in rows.items() if c >= 8]
    colsx = [x for x, c in colcnt.items() if c >= 8]
    bbox = (min(colsx), max(colsx), min(rows), max(rows)) if rows and colsx else None
    return {
        "w": w, "h": h, "opaque": len(opaque), "semi": semi, "alpha_min": min(alpha_set), "alpha_max": max(alpha_set),
        "colors": len(cols), "out_pal": out_pal,
        "same_pct": 100.0 * same / n if n else 0, "avgdiff": dsum / n if n else 0,
        "high_pct": 100.0 * high / n if n else 0, "iso_pct": 100.0 * iso / len(opaque) if opaque else 0,
        "bottom": max(ys) if ys else -1, "bbox": bbox,
        "cx": sum(xs) / len(xs) if xs else 0, "cy": sum(ys) / len(ys) if ys else 0,
        "hash": hashlib.sha1(im.tobytes()).hexdigest()[:8],
        "px": px,
    }

def main():
    path = sys.argv[1]
    palette = None
    if len(sys.argv) > 2 and os.path.exists(sys.argv[2]):
        import json
        palette = set(tuple(bytes.fromhex(x.lstrip("#"))) for x in json.load(open(sys.argv[2], encoding="utf-8"))["palette64"])
    im, files, crops = load_frames(path)
    frames = []
    names = []
    if crops is not None:
        frames = crops
        names = ["f%d" % i for i in range(len(crops))]
    else:
        for i, f in enumerate(files):
            frames.append(Image.open(f).convert("RGBA"))
            names.append(os.path.basename(f))
    print("frames:", len(frames))
    stats = []
    for i, fr in enumerate(frames):
        s = analyze(fr, palette)
        stats.append(s)
        b = s["bbox"]
        print("F%d [%s] alpha(%d..%d) semi=%d colors=%d outPal=%d same=%.1f%% avgdiff=%.2f >30=%.1f%% iso=%.1f%% bottom=%d bbox=%s centroid=(%.1f,%.1f) hash=%s"
              % (i, names[i], s["alpha_min"], s["alpha_max"], s["semi"], s["colors"], s["out_pal"],
                 s["same_pct"], s["avgdiff"], s["high_pct"], s["iso_pct"], s["bottom"],
                 ("%dx%d@%d,%d" % (b[1]-b[0]+1, b[3]-b[2]+1, b[0], b[2])) if b else "none",
                 s["cx"], s["cy"], s["hash"]))
    n = len(frames)
    print("summary: hashes unique=%d/%d  sameAvg=%.1f%% avgdiffAvg=%.2f >30Avg=%.1f%% isoAvg=%.1f%%"
          % (len(set(s["hash"] for s in stats)), n, sum(s["same_pct"] for s in stats)/n,
             sum(s["avgdiff"] for s in stats)/n, sum(s["high_pct"] for s in stats)/n,
             sum(s["iso_pct"] for s in stats)/n))
    cxs = [s["cx"] for s in stats]; cys = [s["cy"] for s in stats]
    print("centroid drift: x=%.1f y=%.1f  bottoms=%s" % (max(cxs)-min(cxs), max(cys)-min(cys), sorted(set(s["bottom"] for s in stats))))
    if all(s["bbox"] for s in stats):
        ws = [s["bbox"][1]-s["bbox"][0]+1 for s in stats]
        hs = [s["bbox"][3]-s["bbox"][2]+1 for s in stats]
        print("bbox W %d..%d  H %d..%d  Wvar=%.1f%% Hvar=%.1f%%" % (min(ws), max(ws), min(hs), max(hs), 100.0*(max(ws)-min(ws))/min(ws), 100.0*(max(hs)-min(hs))/min(hs)))
    # raw-canvas adjacent IoU (same 512x576 coordinate system)
    print("adjacent-frame IoU (raw canvas):")
    for i in range(n-1):
        a, b = stats[i], stats[i+1]
        pa, pb = a["px"], b["px"]
        inter = union = 0
        for y in range(576):
            for x in range(512):
                aa = pa[x, y][3] > 0; bb = pb[x, y][3] > 0
                if aa and bb: inter += 1
                if aa or bb: union += 1
        print("  F%d-F%d: %.2f" % (i, i+1, inter/union if union else 0))

if __name__ == "__main__":
    main()
