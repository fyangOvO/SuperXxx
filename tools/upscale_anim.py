"""动画序列放大管线：pixminimax 180x180 多帧 -> 工程 512x1152 横排 spritesheet。
用法：python tools/upscale_anim.py <源帧目录> <输出sheet> [倍数=5] [脚底Y=940] [帧数=8]
口径：hero.gd 帧宽512、图高>512判hires、pixel_size=2.304/图高、hframes=图宽/512。
与单帧管线的差别：逐帧 bbox 底对齐到统一脚底（消除帧间漂移导致的抖动），
水平中心用全体帧的中位中心（保留走路侧摆，避免逐帧居中导致角色左右晃）。
硬约束：整数倍 + NEAREST，否则破坏像素阶梯。
"""
from PIL import Image
import os
import sys

TARGET_W, TARGET_H = 512, 1152


def bbox(im):
    px = im.load(); w, h = im.size
    minx, miny, maxx, maxy = w, h, -1, -1
    for y in range(h):
        for x in range(w):
            if px[x, y][3] > 16:
                minx = min(minx, x); maxx = max(maxx, x)
                miny = min(miny, y); maxy = max(maxy, y)
    return minx, miny, maxx, maxy


def upscale_sequence(src_dir: str, dst: str, scale: int = 5, foot_y: int = 940, n: int = 8) -> None:
    frames = []
    for i in range(n):
        p = os.path.join(src_dir, "%d.png" % i)
        if not os.path.exists(p):
            raise FileNotFoundError(p)
        frames.append(Image.open(p).convert("RGBA"))
    boxes = [bbox(im) for im in frames]
    # 水平锚点：全体 bbox 中心的中位数，避免逐帧居中抹掉走路侧摆
    centers = sorted((b[0] + b[2]) / 2.0 for b in boxes)
    anchor_cx = centers[len(centers) // 2]
    sheet = Image.new("RGBA", (TARGET_W * n, TARGET_H), (0, 0, 0, 0))
    for i, (im, b) in enumerate(zip(frames, boxes)):
        sub = im.crop((b[0], b[1], b[2] + 1, b[3] + 1))
        aw, ah = sub.size[0] * scale, sub.size[1] * scale
        if aw > TARGET_W:
            raise ValueError("frame%d 放大后宽 %d > %d，请降倍数" % (i, aw, TARGET_W))
        big = sub.resize((aw, ah), Image.NEAREST)
        # 水平：目标帧居中 + 相对侧摆偏移（保留走路侧摆，但幅度受控在像素级）
        sub_cx = (b[0] + b[2]) / 2.0
        ox = int(round((TARGET_W - aw) / 2.0 + (sub_cx - anchor_cx) * scale))
        ox = max(0, min(TARGET_W - aw, ox))
        oy = foot_y - ah + 1  # 逐帧底对齐，消除 5px 漂移
        sheet.alpha_composite(big, (i * TARGET_W + ox, oy))
        print("f%d 主体=%dx%d → ×%d=%dx%d 贴入x=%d y=%d 脚底=%d (源中心%.1f 锚点%.1f)" % (
            i, sub.size[0], sub.size[1], scale, aw, ah, ox, oy, oy + ah - 1, sub_cx, anchor_cx))
    sheet.save(dst)
    print("输出 sheet=%s 尺寸=%s hframes=%d" % (dst, sheet.size, sheet.width // TARGET_W))


if __name__ == "__main__":
    if len(sys.argv) < 3:
        print(__doc__); sys.exit(1)
    upscale_sequence(sys.argv[1], sys.argv[2],
                     int(sys.argv[3]) if len(sys.argv) > 3 else 5,
                     int(sys.argv[4]) if len(sys.argv) > 4 else 940,
                     int(sys.argv[5]) if len(sys.argv) > 5 else 8)
