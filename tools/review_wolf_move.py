"""wolf move 评审脚本（2x2 四帧或 4 张独立图均可复测）
用法: python tools/review_wolf_move.py "<图片路径>"
输出: 假透明 / 色数 / 同色率 / 孤立率 / 各帧 bbox·质心·底边 / 帧间 IoU / 水印检测
"""
import sys
from collections import Counter, deque
from PIL import Image

path = sys.argv[1]
im = Image.open(path).convert("RGBA")
W, H = im.size
print("size:", W, H)

# 1) alpha / 假透明
a = im.split()[3]
amin, amax = a.getextrema()
print("alpha extrema:", (amin, amax), "-> true transparent:", amin < 32)

px = im.load()

def is_bg(c):
    mx, mn = max(c[:3]), min(c[:3])
    return (mx - mn) <= 12 and 45 <= mn and mx <= 195

bg_n = subj_n = 0
for y in range(0, H, 3):
    for x in range(0, W, 3):
        if is_bg(px[x, y]): bg_n += 1
        else: subj_n += 1
print("bg share (sampled): %.1f%%" % (100.0 * bg_n / (bg_n + subj_n)))

# 2) 切 4 格（若 2x2 则按 512 切；若 4 张独立 768x768 也按 4 等分横向？——本脚本先支持 2x2）
cw, ch = W // 2, H // 2
frames = [im.crop((c * cw, r * ch, (c + 1) * cw, (r + 1) * ch)) for r in range(2) for c in range(2)]
masks = []
for i, f in enumerate(frames):
    fp = f.load()
    m = [[False] * cw for _ in range(ch)]
    for y in range(ch):
        for x in range(cw):
            if i == 3 and x > cw - 82 and y > ch - 82:  # 排除右下角工具水印（单独检测）
                m[y][x] = False
            else:
                m[y][x] = not is_bg(fp[x, y])
    masks.append(m)

def d3(a, b):
    return (abs(a[0] - b[0]) + abs(a[1] - b[1]) + abs(a[2] - b[2])) / 3.0

for i, f in enumerate(frames):
    fp = f.load(); m = masks[i]
    pts = [(x, y) for y in range(ch) for x in range(cw) if m[y][x]]
    xs = [p[0] for p in pts]; ys = [p[1] for p in pts]
    cols = Counter(fp[x, y][:3] for x, y in pts)
    n = same = high = 0; dsum = 0
    for y in range(ch - 1):
        for x in range(cw - 1):
            if not m[y][x]: continue
            c0 = fp[x, y]
            for dx, dy in ((1, 0), (0, 1)):
                if m[y + dy][x + dx]:
                    dd = d3(c0, fp[x + dx, y + dy]); n += 1; dsum += dd
                    same += dd == 0; high += dd > 30
    iso = 0
    for y in range(1, ch - 1):
        for x in range(1, cw - 1):
            if not m[y][x]: continue
            c0 = fp[x, y]; ok = False
            for dy in (-1, 0, 1):
                for dx in (-1, 0, 1):
                    if (dx or dy) and m[y + dy][x + dx] and fp[x + dx, y + dy] == c0: ok = True
            iso += not ok
    rows = [y for y in range(ch) if sum(m[y]) >= 8]
    cols = [x for x in range(cw) if sum(m[y][x] for y in range(ch)) >= 8]
    print("F%d bbox %dx%d  centroid(%.1f,%.1f)  bottom=%d  colors=%d  same=%.1f%%  avgdiff=%.2f  >30=%.1f%%  iso=%.1f%%"
          % (i, cols[-1] - cols[0] + 1, rows[-1] - rows[0] + 1, sum(xs) / len(xs), sum(ys) / len(ys),
             rows[-1] if rows else -1, len(cols) if False else len(set(fp[x, y][:3] for x, y in pts)),
             100.0 * same / n, dsum / n, 100.0 * high / n, 100.0 * iso / len(pts)))

# 3) 质心对齐 IoU
cen = []
for i in range(4):
    m = masks[i]
    pts = [(x, y) for y in range(ch) for x in range(cw) if m[y][x]]
    cen.append((sum(p[0] for p in pts) / len(pts), sum(p[1] for p in pts) / len(pts), len(pts)))
for i in range(4):
    for j in range(i + 1, 4):
        dx = round(cen[i][0] - cen[j][0]); dy = round(cen[i][1] - cen[j][1])
        inter = 0
        for y in range(ch):
            for x in range(cw):
                if m_ := masks[i][y][x]:
                    x2, y2 = x - dx, y - dy
                    if 0 <= x2 < cw and 0 <= y2 < ch and masks[j][y2][x2]: inter += 1
        iou = inter / (cen[i][2] + cen[j][2] - inter)
        print("IoU F%d-F%d (centroid-aligned): %.2f" % (i, j, iou))

# 4) 水印/角标：右下角 120x120 内亮灰像素
wm = sum(1 for y in range(H - 120, H) for x in range(W - 120, W) if min(px[x, y][:3]) > 185 and max(px[x, y][:3]) - min(px[x, y][:3]) < 20)
print("watermark-like bright gray px in bottom-right 120x120:", wm, "-> suspect watermark:", wm > 50)
