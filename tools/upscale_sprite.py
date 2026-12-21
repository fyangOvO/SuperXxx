"""放大管线（可复用）：Pixellab 256×256 方图 -> 工程 512×1152 帧画布。
用法：python tools/upscale_sprite.py <源图路径> <输出路径> [倍数=3] [脚底Y=940]
口径（来自 hero.gd）：帧宽512、图高>512判hires、pixel_size=2.304/图高、角色世界高恒定2.304。
管线：裁切主体 bbox -> 整数倍 NEAREST -> 水平居中+脚底对齐 -> 贴入 512×1152 透明画布。
硬约束：倍数必须整数、必须用 NEAREST，否则破坏像素阶梯（见 upscale_pipeline.py 对比数据）。
"""
from PIL import Image
import sys

TARGET_W, TARGET_H = 512, 1152


def upscale(src: str, dst: str, scale: int = 3, foot_y: int = 940) -> None:
    im = Image.open(src).convert("RGBA")
    px = im.load(); w, h = im.size
    minx, miny, maxx, maxy = w, h, -1, -1
    for y in range(h):
        for x in range(w):
            if px[x, y][3] > 16:
                minx = min(minx, x); maxx = max(maxx, x)
                miny = min(miny, y); maxy = max(maxy, y)
    subject = im.crop((minx, miny, maxx + 1, maxy + 1))
    sw, sh = subject.size
    aw, ah = sw * scale, sh * scale
    if aw > TARGET_W:
        raise ValueError("放大后宽 %d > 画布宽 %d，请降倍数" % (aw, TARGET_W))
    if ah > TARGET_H - (TARGET_H - foot_y):
        raise ValueError("放大后高 %d 超出画布可用高度" % ah)
    big = subject.resize((aw, ah), Image.NEAREST)
    canvas = Image.new("RGBA", (TARGET_W, TARGET_H), (0, 0, 0, 0))
    ox = (TARGET_W - aw) // 2
    oy = foot_y - ah + 1
    canvas.alpha_composite(big, (ox, oy))
    canvas.save(dst)
    print("源=%dx%d 主体=%dx%d → ×%d=%dx%d 贴入(%d,%d) 脚底=%d 输出=%s" % (
        w, h, sw, sh, scale, aw, ah, ox, oy, oy + ah - 1, dst))


if __name__ == "__main__":
    if len(sys.argv) < 3:
        print(__doc__); sys.exit(1)
    upscale(sys.argv[1], sys.argv[2],
            int(sys.argv[3]) if len(sys.argv) > 3 else 3,
            int(sys.argv[4]) if len(sys.argv) > 4 else 940)
