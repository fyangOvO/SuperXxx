"""放大管线验证：把 Pixellab 256 方图转成工程 512x1152 帧画布。
正确管线 A：裁切主体 -> 整数倍 NEAREST -> 脚底对齐贴 512x1152
错误管线 B：非整数倍直接 resize(BILINEAR) -> 对照，证明会插值糊边
"""
from PIL import Image
import os

ROOT = "D:/超級混亂"
SRC = ROOT + "/design/reference/pixellab_test/rotations/south.png"
OUT = ROOT + "/design/reference/pixellab_test/upscale"
os.makedirs(OUT, exist_ok=True)

TARGET_W, TARGET_H = 512, 1152
FOOT_Y = 940           # 工程脚底基线
SCALE = 3              # 整数倍

im = Image.open(SRC).convert("RGBA")
px = im.load(); w, h = im.size
# 1) 裁切到主体 bbox
minx, miny, maxx, maxy = w, h, -1, -1
for y in range(h):
    for x in range(w):
        if px[x, y][3] > 16:
            minx = min(minx, x); maxx = max(maxx, x)
            miny = min(miny, y); maxy = max(maxy, y)
subject = im.crop((minx, miny, maxx+1, maxy+1))
sw, sh = subject.size
print("源图 bbox=(%d,%d,%d,%d) 主体=%dx%d" % (minx, miny, maxx, maxy, sw, sh))

# ---- 管线 A：整数倍 NEAREST ----
aw, ah = sw*SCALE, sh*SCALE
big = subject.resize((aw, ah), Image.NEAREST)
canvasA = Image.new("RGBA", (TARGET_W, TARGET_H), (0,0,0,0))
ox = (TARGET_W - aw)//2          # 水平居中
oy = FOOT_Y - ah + 1             # 脚底对齐
canvasA.alpha_composite(big, (ox, oy))
canvasA.save(OUT + "/hero_idle_SE_pipelineA.png")
print("管线A(整数3x NEAREST): 放大主体=%dx%d 贴入偏移=(%d,%d) 脚底=%d" % (aw, ah, ox, oy, oy+ah-1))

# ---- 管线 B：非整数倍直接 resize（错误示范）----
# 直接把 256 方图拉成 512x1152，非等比 + 双线性插值
wrong = im.resize((TARGET_W, TARGET_H), Image.BILINEAR)
wrong.save(OUT + "/hero_idle_SE_pipelineB_wrong.png")
print("管线B(非整数BILINEAR): 直接拉成 %dx%d（非等比，对照用）" % (TARGET_W, TARGET_H))

# ---- 精度量测 ----
def precision(path):
    img = Image.open(path).convert("RGBA"); p = img.load(); W, H = img.size
    def op(c): return c[3] > 16
    cols=set(); same=0; tot=0; huge=0; iso=0; n=0; half=0
    for y in range(H):
        for x in range(W):
            a=p[x,y]
            if not op(a): continue
            n+=1; cols.add(a[:3])
            if 0<a[3]<255: half+=1   # 半透明边缘像素
            for nx,ny in ((x+1,y),(x,y+1)):
                if nx<W and ny<H and op(p[nx,ny]):
                    tot+=1; b=p[nx,ny]
                    if a[:3]==b[:3]: same+=1
                    df=(abs(a[0]-b[0])+abs(a[1]-b[1])+abs(a[2]-b[2]))/3
                    if df>30: huge+=1
            k=sum(1 for nx,ny in ((x-1,y),(x+1,y),(x,y-1),(x,y+1))
                  if 0<=nx<W and 0<=ny<H and op(p[nx,ny]) and p[nx,ny][:3]==a[:3])
            if k<=1: iso+=1
    return len(cols), round(100.0*same/tot,1), round(100.0*huge/tot,1), round(100.0*iso/n,1), half

print("\n%-34s %6s %8s %8s %8s %8s" % ("图","色数","同色%","剧变%","孤立%","半透明边"))
for lbl, path in [("源256", SRC),
                  ("管线A 整数3x NEAREST", OUT+"/hero_idle_SE_pipelineA.png"),
                  ("管线B 非整数BILINEAR", OUT+"/hero_idle_SE_pipelineB_wrong.png")]:
    c,s,hu,iso,half = precision(path)
    print("%-34s %6d %7.1f%% %7.1f%% %7.1f%% %8d" % (lbl,c,s,hu,iso,half))

# ---- 边缘阶梯纯度：放大后每个源像素应为 3x3 纯色块 ----
# 取管线A主体区，检查 3x3 网格内是否全同色
pa = Image.open(OUT+"/hero_idle_SE_pipelineA.png").convert("RGBA").load()
grid_ok = grid_tot = 0
for y in range(oy, oy+ah-2, 3):
    for x in range(ox, ox+aw-2, 3):
        c = pa[x,y]
        if c[3] <= 16: continue
        grid_tot += 1
        pure = all(pa[x+dx,y+dy][:3]==c[:3] for dx in range(3) for dy in range(3))
        if pure: grid_ok += 1
print("\n管线A 3x3纯色块率: %d/%d = %.1f%% (100%%=像素阶梯完全保真)" % (
    grid_ok, grid_tot, 100.0*grid_ok/grid_tot))
