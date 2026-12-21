"""验收 pixminimax walking south 8 帧：脚底基线、帧间差异分布、精度。原始像素态量测。"""
from PIL import Image, ImageDraw, ImageChops
import os

ROOT = os.path.dirname(os.path.abspath(__file__))


def load(i):
    return Image.open(os.path.join(ROOT, "south", str(i) + ".png")).convert("RGBA")


frames = [load(i) for i in range(8)]
W, H = frames[0].size


def bbox(im):
    px = im.load()
    w, h = im.size
    minx, miny, maxx, maxy = w, h, -1, -1
    for y in range(h):
        for x in range(w):
            if px[x, y][3] > 16:
                minx = min(minx, x); maxx = max(maxx, x)
                miny = min(miny, y); maxy = max(maxy, y)
    return minx, miny, maxx, maxy


print("=== 1. 脚底基线 / 主体尺寸 ===")
boxes = []
for i, im in enumerate(frames):
    b = bbox(im); boxes.append(b)
    print("f%d bbox=%s 主体=%dx%d 脚底y=%d" % (i, b, b[2]-b[0]+1, b[3]-b[1]+1, b[3]))
feet = [b[3] for b in boxes]
print("脚底漂移: %d px (max %d - min %d)" % (max(feet)-min(feet), max(feet), min(feet)))

print("=== 2. 帧间差异分布（按 y 段，每段30px）===")
for i in range(7):
    a, b = frames[i], frames[i+1]
    pa, pb = a.load(), b.load()
    rows = {}
    total = 0
    for y in range(H):
        for x in range(W):
            ca, cb = pa[x, y], pb[x, y]
            if ca[3] <= 16 and cb[3] <= 16:
                continue
            d = sum(abs(ca[k]-cb[k]) for k in range(3)) / 3
            if d > 24:
                total += 1
                seg = y // 30
                rows[seg] = rows.get(seg, 0) + 1
    top = sorted(rows.items(), key=lambda kv: -kv[1])[:4]
    print("f%d->f%d 差异像素=%d 主要段落(y30)=%s" % (i, i+1, total, top))

print("=== 3. 精度（原始像素态）===")
print("%-4s %6s %8s %8s %8s" % ("frame", "colors", "same%", "jump%", "iso%"))
for i, im in enumerate(frames):
    px = im.load()
    def op(c): return c[3] > 16
    cols = set(); same = tot = huge = iso = n = 0
    for y in range(H):
        for x in range(W):
            a = px[x, y]
            if not op(a): continue
            n += 1; cols.add(a[:3])
            for nx, ny in ((x+1, y), (x, y+1)):
                if nx < W and ny < H and op(px[nx, ny]):
                    tot += 1; b = px[nx, ny]
                    if a[:3] == b[:3]: same += 1
                    if sum(abs(a[k]-b[k]) for k in range(3))/3 > 30: huge += 1
            k = sum(1 for nx, ny in ((x-1,y),(x+1,y),(x,y-1),(x,y+1)) if 0<=nx<W and 0<=ny<H and op(px[nx,ny]) and px[nx,ny][:3]==a[:3])
            if k <= 1: iso += 1
    print("f%-3d %6d %7.1f%% %7.1f%% %7.1f%%" % (i, len(cols), 100.0*same/tot, 100.0*huge/tot, 100.0*iso/n))

print("=== 4. 拼图 ===")
cell = 180 * 2
lbl = 26
sheet = Image.new("RGB", (cell*4, (cell+lbl)*2), (30, 30, 38))
d = ImageDraw.Draw(sheet)
for i, im in enumerate(frames):
    bg = Image.new("RGBA", im.size, (46, 46, 56, 255))
    bg.alpha_composite(im)
    cx = (i % 4) * cell
    cy = (i // 4) * (cell + lbl)
    sheet.paste(bg.convert("RGB").resize((cell, cell), Image.NEAREST), (cx, cy+lbl))
    d.text((cx+8, cy+6), "frame %d" % i, fill=(230, 230, 240))
sheet.save(os.path.join(ROOT, "walk_S_8f_sheet.png"))

# 手部特写（f0 / f3 / f7），确认握剑在各帧保持
for i in (0, 3, 7):
    im = frames[i]
    hand = im.crop((105, 85, 165, 135))
    hand.resize((hand.width*8, hand.height*8), Image.NEAREST).save(os.path.join(ROOT, "hand_f%d_x8.png" % i))
print("sheet + hand crops saved")
