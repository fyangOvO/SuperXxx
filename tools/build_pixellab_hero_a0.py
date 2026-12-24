#!/usr/bin/env python3
"""把 PixelLab A0 赤瞳战猴 (ShadowMonkeyKing_A0) 构建为游戏现有英雄精灵表规格。

输入：design/reference/pixellab_daily/2026-12-24_shadow_monkey_king_a0/
输出：assets/sprites/hero_<action>_<facing>.png  (4096x576, 8 frames @ 512x576, baseline y=518)
旧素材备份：assets/sprites/_backup_hero_v1/

帧对齐：PixelLab animate_character(pixminimax) 输出画布为 128 + 2*margin，
f0 与 rotations/<dir>.png 只差 margin 偏移，故裁剪 (w-128)//2 即可与旋转图逐像素对齐。
"""
import os
import shutil
from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SRC = os.path.join(ROOT, "design", "reference", "pixellab_daily", "2026-12-24_shadow_monkey_king_a0")
SPRITES = os.path.join(ROOT, "assets", "sprites")
BACKUP = os.path.join(SPRITES, "_backup_hero_v1")

FACINGS = ["S", "SE", "E", "NE", "N", "NW", "W", "SW"]
DIRS = {
    "S": "south", "SE": "south-east", "E": "east", "NE": "north-east",
    "N": "north", "NW": "north-west", "W": "west", "SW": "south-west",
}
# 屏幕方向对应的前冲向量（x, y），用于由静帧派生 attack/hurt 位移
LUNGE = {
    "S": (0, 1), "SE": (1, 1), "E": (1, 0), "NE": (1, -1),
    "N": (0, -1), "NW": (-1, -1), "W": (-1, 0), "SW": (-1, 1),
}
ACTIONS = ["walk", "idle", "attack", "attack_wave", "hurt", "dead"]
FRAME_W, FRAME_H = 512, 576
BASELINE_Y = 518
SCALE = 4  # 128px 原生像素格 ×4 = 512px，保持 1:1 整数倍率


def alpha_bbox(im):
    return im.getchannel("A").getbbox()


def load_rot(d):
    return Image.open(os.path.join(SRC, "rotations", d + ".png")).convert("RGBA")


def load_walk(d):
    """返回 f1..f8，裁剪到与 rotations/<d>.png 同尺寸同坐标；缺失返回 None。"""
    folder = os.path.join(SRC, "anim", "A0_walk_" + d)
    if not os.path.isdir(folder):
        return None
    frames = []
    for i in range(1, 9):
        p = os.path.join(folder, f"f{i}.png")
        if not os.path.exists(p):
            return None
        im = Image.open(p).convert("RGBA")
        margin_x = (im.width - 128) // 2
        margin_y = (im.height - 128) // 2
        frames.append(im.crop((margin_x, margin_y, margin_x + 128, margin_y + 128)))
    return frames


def shift(im, dx, dy):
    out = Image.new("RGBA", im.size, (0, 0, 0, 0))
    out.paste(im, (dx, dy))
    return out


def tint_flash(im, amount):
    px = im.load()
    for y in range(im.height):
        for x in range(im.width):
            r, g, b, a = px[x, y]
            if a:
                px[x, y] = (
                    min(255, int(r + (255 - r) * amount)),
                    min(255, int(g + (255 - g) * amount * 0.55)),
                    min(255, int(b + (255 - b) * amount * 0.35)),
                    a,
                )
    return im


def darken(im, amount):
    px = im.load()
    for y in range(im.height):
        for x in range(im.width):
            r, g, b, a = px[x, y]
            if a:
                px[x, y] = (int(r * (1 - amount)), int(g * (1 - amount)), int(b * (1 - amount)), a)
    return im


def derive_attack(rot, facing):
    vx, vy = LUNGE[facing]
    offsets = [0, 1, 2, 3, 4, 3, 1, 0]
    return [shift(rot, vx * n, vy * n) for n in offsets]


def derive_hurt(rot, facing):
    vx, vy = LUNGE[facing]
    offsets = [0, -2, -3, -2, -1, 0, 0, 0]
    flashes = [0.0, 0.35, 0.45, 0.2, 0.0, 0.0, 0.0, 0.0]
    return [tint_flash(shift(rot, vx * n, vy * n), f) for n, f in zip(offsets, flashes)]


def derive_dead(rot):
    """顺时针 90° 倒地，底边对齐脚底基线，逐帧压暗（4 态 ×2 填 8 帧）。"""
    body = rot.rotate(-90, expand=True, resample=Image.NEAREST)
    bb = alpha_bbox(body)
    if bb is None:
        return [rot] * 8
    body = body.crop(bb)
    base_y = 126
    stages = []
    for drop, dark in [(0, 0.0), (1, 0.14), (2, 0.30), (3, 0.46)]:
        f = Image.new("RGBA", (128, 128), (0, 0, 0, 0))
        x = max(0, (128 - body.width) // 2)
        y = min(127 - body.height, base_y - body.height + drop)
        f.paste(darken(body, dark), (x, y))
        stages.append(f)
    return stages + stages


def to_engine_frame(im128):
    big = im128.resize((128 * SCALE, 128 * SCALE), Image.NEAREST)
    canvas = Image.new("RGBA", (FRAME_W, FRAME_H), (0, 0, 0, 0))
    x = (FRAME_W - big.width) // 2
    y = BASELINE_Y - big.height  # = 6，底部落在 baseline 518
    canvas.paste(big, (x, y))
    return canvas


def build():
    os.makedirs(BACKUP, exist_ok=True)
    for action in ACTIONS:
        for facing in FACINGS:
            src_path = os.path.join(SPRITES, f"hero_{action}_{facing}.png")
            bak_path = os.path.join(BACKUP, f"hero_{action}_{facing}.png")
            if os.path.exists(src_path) and not os.path.exists(bak_path):
                shutil.copy2(src_path, bak_path)

    for facing in FACINGS:
        d = DIRS[facing]
        rot = load_rot(d)
        walk = load_walk(d)
        sheets = {
            "walk": walk if walk else [rot] * 8,
            "idle": [rot] * 8,
            "attack": derive_attack(rot, facing),
            "attack_wave": derive_attack(rot, facing),
            "hurt": derive_hurt(rot, facing),
            "dead": derive_dead(rot),
        }
        for action in ACTIONS:
            sheet = Image.new("RGBA", (FRAME_W * 8, FRAME_H), (0, 0, 0, 0))
            for i, f in enumerate(sheets[action]):
                sheet.paste(to_engine_frame(f), (i * FRAME_W, 0))
            out = os.path.join(SPRITES, f"hero_{action}_{facing}.png")
            sheet.save(out, optimize=True)
        print("built", facing, "walk_frames=", "animated" if walk else "static(rotation)")

    # 预览：8 向 × 5 动作（walk/idle/attack/hurt/dead）首帧
    preview = Image.new("RGBA", (8 * 192, 5 * 216), (23, 33, 43, 255))
    for row, action in enumerate(["walk", "idle", "attack", "hurt", "dead"]):
        for col, facing in enumerate(FACINGS):
            im = Image.open(os.path.join(SPRITES, f"hero_{action}_{facing}.png")).convert("RGBA")
            fr = im.crop((0, 0, FRAME_W, FRAME_H)).resize((192, 216), Image.NEAREST)
            preview.alpha_composite(fr, (col * 192, row * 216))
    preview.convert("RGB").save(os.path.join(SPRITES, "_check_hero_a0.png"))
    print("saved _check_hero_a0.png")


if __name__ == "__main__":
    build()
