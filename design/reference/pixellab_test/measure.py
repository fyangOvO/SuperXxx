from PIL import Image
import os, collections

P = os.path.join(os.path.dirname(os.path.abspath(__file__)), "hero_SE_idle_pro256.png")
im = Image.open(P).convert("RGBA")
px = im.load(); w, h = im.size

# 只取非透明像素
def opaque(c): return c[3] > 16

# 色数
colors = collections.Counter()
for y in range(h):
    for x in range(w):
        if opaque(px[x,y]):
            colors[px[x,y][:3]] += 1

# 相邻色差 (4邻域, 右+下), 剧变>30, 同色相邻率
same = 0; total = 0; sumdiff = 0.0; huge = 0
for y in range(h):
    for x in range(w):
        a = px[x,y]
        if not opaque(a): continue
        for nx,ny in ((x+1,y),(x,y+1)):
            if nx>=w or ny>=h: continue
            b = px[nx,ny]
            if not opaque(b): continue
            total += 1
            if a[:3]==b[:3]:
                same += 1
            d = (abs(a[0]-b[0])+abs(a[1]-b[1])+abs(a[2]-b[2]))/3.0
            sumdiff += d
            if d > 30: huge += 1

# 孤立像素: 4邻域同色数<=1 的非透明像素
iso = 0; opN = 0
for y in range(h):
    for x in range(w):
        a = px[x,y]
        if not opaque(a): continue
        opN += 1
        cnt = 0
        for nx,ny in ((x-1,y),(x+1,y),(x,y-1),(x,y+1)):
            if 0<=nx<w and 0<=ny<h and opaque(px[nx,ny]) and px[nx,ny][:3]==a[:3]:
                cnt += 1
        if cnt <= 1: iso += 1

avgdiff = sumdiff/total if total else 0
print("canvas:", (w,h))
print("opaque px:", opN)
print("color count:", len(colors), " (门槛 48-80)")
print("top8 share: %.1f%%" % (100.0*sum(c for _,c in colors.most_common(8))/opN))
print("same-neighbor rate: %.1f%%  (门槛 >=55%%)" % (100.0*same/total))
print("avg neighbor diff: %.2f  (旧噪点图 11-37)" % avgdiff)
print("jump>30 rate: %.1f%%  (门槛 <=12%%)" % (100.0*huge/total))
print("isolated px rate: %.1f%%  (门槛 <=5%%)" % (100.0*iso/opN))
print("top colors:", [("#%02x%02x%02x"%k, v) for k,v in colors.most_common(12)])
