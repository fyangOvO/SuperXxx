"""放大管线验证：量测源图/对照稿/工程帧的真实构图与精度（原始像素态）。"""
from PIL import Image
import os

ROOT = "D:/超級混亂"
FILES = {
    "pixellab256": ROOT + "/design/reference/pixellab_test/hero_SE_idle_pro256.png",
    "rot_south": ROOT + "/design/reference/pixellab_test/rotations/south.png",
    "anchor1024": "C:/Users/11265/Downloads/hero_full_SE (1).png",
    "walk512x1152": "C:/Users/11265/Downloads/walk_SE_h0_alpha.png",
    "engine_idleS": ROOT + "/assets/sprites/hero_idle_S.png",
    "engine_walkS": ROOT + "/assets/sprites/hero_walk_S.png",
}


def bbox_of(im):
    px = im.load(); w, h = im.size
    minx, miny, maxx, maxy = w, h, -1, -1
    for y in range(h):
        for x in range(w):
            if px[x, y][3] > 16:
                minx = min(minx, x); maxx = max(maxx, x)
                miny = min(miny, y); maxy = max(maxy, y)
    if maxx < 0:
        return None
    return (minx, miny, maxx, maxy)


def precision(im):
    px = im.convert("RGBA").load(); w, h = im.size
    def op(c): return c[3] > 16
    cols = set(); same = 0; tot = 0; huge = 0; iso = 0; n = 0
    for y in range(h):
        for x in range(w):
            a = px[x, y]
            if not op(a): continue
            n += 1; cols.add(a[:3])
            for nx, ny in ((x+1, y), (x, y+1)):
                if nx < w and ny < h and op(px[nx, ny]):
                    tot += 1; b = px[nx, ny]
                    if a[:3] == b[:3]: same += 1
                    df = (abs(a[0]-b[0])+abs(a[1]-b[1])+abs(a[2]-b[2]))/3
                    if df > 30: huge += 1
            k = sum(1 for nx, ny in ((x-1,y),(x+1,y),(x,y-1),(x,y+1))
                    if 0<=nx<w and 0<=ny<h and op(px[nx,ny]) and px[nx,ny][:3]==a[:3])
            if k <= 1: iso += 1
    return dict(colors=len(cols), same=round(100.0*same/tot,1) if tot else 0,
                huge=round(100.0*huge/tot,1) if tot else 0,
                iso=round(100.0*iso/n,1) if n else 0, opaque=n)


for name, p in FILES.items():
    if not os.path.exists(p):
        print("%-14s MISSING %s" % (name, p)); continue
    im = Image.open(p).convert("RGBA")
    bb = bbox_of(im)
    # 对多帧图只量第一帧
    fw = im.width
    if name == "walk512x1152": fw = im.width // 4
    elif name == "engine_walkS": fw = im.width // 8
    first = im.crop((0, 0, fw, im.height))
    pr = precision(first)
    subj = (bb[2]-bb[0]+1, bb[3]-bb[1]+1) if bb else None
    print("%-14s size=%-12s bbox=%-22s subj=%-12s 色=%3d 同色=%5.1f%% 剧变=%4.1f%% 孤立=%4.1f%%" % (
        name, str(im.size), str(bb), str(subj),
        pr["colors"], pr["same"], pr["huge"], pr["iso"]))
