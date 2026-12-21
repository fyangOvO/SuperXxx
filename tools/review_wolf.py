"""wolf idle 样片量化评审 + 分帧拆解（纯 PIL，无 numpy）
用法: python tools/review_wolf.py "<图片路径>"
"""
import sys
from PIL import Image

path = sys.argv[1]
im = Image.open(path).convert("RGBA")
W, H = im.size
px = im.load()
print("image size:", W, H)

# --- 棋盘式假透明检测 ---
gray = 0
for y in range(0, H, 7):
    for x in range(0, W, 7):
        r, g, b, a = px[x, y]
        if abs(r-g) < 12 and abs(g-b) < 12 and 95 < r < 190:
            gray += 1
tot = len(range(0, H, 7)) * len(range(0, W, 7))
print("checkerboard-like grey px (sampled): %.0f%% -> fake transparency confirmed: %s" % (100.0*gray/tot, gray/tot > 0.3))

# --- 背景掩码：灰且低饱和 -> 视作背景；其余视作主体 ---
def is_bg(r, g, b):
    mx, mn = max(r, g, b), min(r, g, b)
    return (mx - mn) <= 16 and 90 <= mn and mx <= 200

mask = [[not is_bg(px[x, y][0], px[x, y][1], px[x, y][2]) for x in range(W)] for y in range(H)]
subj = sum(sum(r) for r in mask)
print("subject px: %d (%.2f%% of canvas)" % (subj, 100.0*subj/(W*H)))

# 主体 bbox
ys = [y for y in range(H) if any(mask[y])]
xs = [x for x in range(W) if any(mask[y][x] for y in range(H))]
print("bbox: x %d..%d y %d..%d  -> w=%d h=%d" % (min(xs), max(xs), min(ys), max(ys), max(xs)-min(xs)+1, max(ys)-min(ys)+1))

# 色数
colors = {}
for y in range(H):
    row = mask[y]
    for x in range(W):
        if row[x]:
            c = px[x, y][:3]
            colors[c] = colors.get(c, 0) + 1
print("color count(subject): %d" % len(colors))
print("top colors:", sorted(colors.items(), key=lambda kv: -kv[1])[:6])

def diff(a, b):
    return (abs(a[0]-b[0]) + abs(a[1]-b[1]) + abs(a[2]-b[2])) / 3.0

diffs = 0.0; n = 0; high = 0; same = 0
for y in range(H):
    for x in range(W):
        if not mask[y][x]:
            continue
        c = px[x, y]
        for dx, dy in ((1, 0), (0, 1)):
            nx, ny = x+dx, y+dy
            if nx < W and ny < H and mask[ny][nx]:
                d = diff(c, px[nx, ny])
                diffs += d; n += 1
                if d > 30: high += 1
                if d == 0: same += 1
print("adjacent diff avg=%.2f | diff>30 rate=%.1f%% | same-color rate=%.1f%%" % (diffs/n if n else 0, 100.0*high/n if n else 0, 100.0*same/n if n else 0))

# 孤立像素
iso = 0
for y in range(1, H-1):
    for x in range(1, W-1):
        if not mask[y][x]: continue
        c = px[x, y]
        if not any(1 for dy in (-1, 0, 1) for dx in (-1, 0, 1) if (dx or dy) and mask[y+dy][x+dx] and px[x+dx, y+dy] == c):
            iso += 1
print("isolated px rate: %.1f%%" % (100.0*iso/subj))

# 分 2x2 帧，比较帧间差异
cw, ch = W // 2, H // 2
frames = [im.crop((c*cw, r*ch, (c+1)*cw, (r+1)*ch)) for r in range(2) for c in range(2)]
print("frame size:", cw, ch)
for i in range(len(frames)):
    for j in range(i+1, len(frames)):
        a, b = frames[i].load(), frames[j].load()
        d = 0; cnt = 0
        for y in range(0, ch, 2):
            for x in range(0, cw, 2):
                ca, cb = a[x, y], b[x, y]
                if is_bg(ca[0], ca[1], ca[2]) and is_bg(cb[0], cb[1], cb[2]):
                    continue
                dd = diff(ca, cb)
                if dd > 24: d += 1
                cnt += 1
        print("frame %d vs %d: changed(non-bg, diff>24) = %.1f%% of non-bg samples" % (i+1, j+1, 100.0*d/cnt if cnt else 0))
