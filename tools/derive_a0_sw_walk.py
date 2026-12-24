#!/usr/bin/env python3
"""用 SE 向行走的运动场，从 SW 原画派生 8 帧 SW 行走（像素格整数位移，不镜像）。

仅在 PixelLab 额度耗尽时的临时补位；额度恢复后请用 animate_character 生成
south-west 原生帧覆盖 anim/A0_walk_south-west/f0..f8.png，再重跑 build_pixellab_hero_a0.py。
"""
import os
from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SRC = os.path.join(ROOT, "design", "reference", "pixellab_daily", "2026-12-24_shadow_monkey_king_a0")
OUT = os.path.join(SRC, "anim", "A0_walk_south-west")
BLOCK = 8
RANGE_X = range(-4, 5)
RANGE_Y = range(-3, 4)


def load_cropped(path):
    im = Image.open(path).convert("RGBA")
    mx, my = (im.width - 128) // 2, (im.height - 128) // 2
    return im.crop((mx, my, mx + 128, my + 128))


def se_walk_frames():
    folder = os.path.join(SRC, "anim", "A0_walk_south-east")
    return [load_cropped(os.path.join(folder, f"f{i}.png")) for i in range(1, 9)]


def motion_field(ref, target, sw):
    """按 BLOCK×BLOCK 块匹配 ref→target 的整数位移，再施加到 sw。"""
    gw, gh = 128 // BLOCK, 128 // BLOCK
    rp, tp, sp = ref.load(), target.load(), sw.load()
    field = [[(0, 0) for _ in range(gw)] for _ in range(gh)]
    for by in range(gh):
        for bx in range(gw):
            x0, y0 = bx * BLOCK, by * BLOCK
            best = (1e18, 0, 0)
            for dy in RANGE_Y:
                for dx in RANGE_X:
                    cost = 0
                    for y in range(y0, y0 + BLOCK):
                        sy = y + dy
                        if sy < 0 or sy >= 128:
                            cost += 4000
                            continue
                        for x in range(x0, x0 + BLOCK):
                            sx = x + dx
                            if sx < 0 or sx >= 128:
                                cost += 4000
                                continue
                            r, g, b, ra = rp[sx, sy]
                            t, u, v, ta = tp[x, y]
                            if ra == 0 and ta == 0:
                                continue
                            # RGB 差异 + alpha 差异，带轻微零位移正则
                            cost += abs(r - t) + abs(g - u) + abs(b - v) + abs(ra - ta) * 0.5
                    cost += 6 * (dx * dx + dy * dy)
                    if cost < best[0]:
                        best = (cost, dx, dy)
            field[by][bx] = (best[1], best[2])
    # 3×3 平滑，减少块状撕裂
    smooth = [[(0.0, 0.0) for _ in range(gw)] for _ in range(gh)]
    for by in range(gh):
        for bx in range(gw):
            sx = sy = n = 0
            for yy in range(max(0, by - 1), min(gh, by + 2)):
                for xx in range(max(0, bx - 1), min(gw, bx + 2)):
                    dx, dy = field[yy][xx]
                    sx += dx
                    sy += dy
                    n += 1
            smooth[by][bx] = (round(sx / n), round(sy / n))
    out = Image.new("RGBA", (128, 128), (0, 0, 0, 0))
    op = out.load()
    for y in range(128):
        for x in range(128):
            dx, dy = smooth[y // BLOCK][x // BLOCK]
            sx, sy = x - dx, y - dy
            if 0 <= sx < 128 and 0 <= sy < 128:
                op[x, y] = sp[sx, sy]
    return out


def main():
    os.makedirs(OUT, exist_ok=True)
    ref = Image.open(os.path.join(SRC, "rotations", "south-east.png")).convert("RGBA")
    sw = Image.open(os.path.join(SRC, "rotations", "south-west.png")).convert("RGBA")
    frames = se_walk_frames()
    derived = [motion_field(ref, f, sw) for f in frames]
    # 与 PixelLab 动画目录结构一致：f0 为参考静帧（172×172 居中留边），f1..f8 为帧
    padded = Image.new("RGBA", (172, 172), (0, 0, 0, 0))
    padded.paste(sw, (22, 22))
    padded.save(os.path.join(OUT, "f0.png"))
    for i, f in enumerate(derived, 1):
        p = Image.new("RGBA", (172, 172), (0, 0, 0, 0))
        p.paste(f, (22, 22))
        p.save(os.path.join(OUT, f"f{i}.png"))
    strip = Image.new("RGBA", (128 * 9, 128), (23, 33, 43, 255))
    strip.alpha_composite(sw, (0, 0))
    for i, f in enumerate(derived):
        strip.alpha_composite(f, ((i + 1) * 128, 0))
    strip.convert("RGB").save(os.path.join(SRC, "check_south-west_walk_derived.png"))
    print("derived 8 SW walk frames ->", OUT)


if __name__ == "__main__":
    main()
