"""把 PixelLab 2026-12-24 重绘的 wolf / boar (144x112) 整理成游戏既有 768x768 横向精灵表。

规则：5x NEAREST 放大 → 720x560 置入 768x768 透明画布，脚底基线统一 y=660；
hurt/death 由源帧衍生（受击红闪回弹 / 侧倒渐暗），不改动战斗数值。
用法: python tools/build_pixellab_monster_v2.py
"""
import json
import os
from PIL import Image

ROOT = "D:/超級混亂"
SRC = os.path.join(ROOT, "design/reference/pixellab_daily/2026-12-24_monster_refresh")
OUT = os.path.join(ROOT, "assets/sprites")
SCALE = 5
CELL = 768
BASELINE = 660

# (state, folder, frame_count) — index 0 是输入帧，1..4/8 为生成帧
STATES = {
    "wolf":  [("idle", "wolf_idle", 5), ("move", "wolf_anim", 8), ("attack", "wolf_attack", 5)],
    "boar":  [("idle", "boar_idle", 5), ("move", "boar_anim", 8), ("attack", "boar_attack", 5)],
}


def load_frames(kind, folder, count):
    return [Image.open(os.path.join(SRC, folder, f"f{i}.png")).convert("RGBA") for i in range(count)]


def source_baseline(frames):
    ys = []
    for im in frames:
        for y in range(im.height - 1, -1, -1):
            if any(im.getpixel((x, y))[3] > 0 for x in range(im.width)):
                ys.append(y)
                break
    return max(ys)


def place(frame, off_x, off_y):
    big = frame.resize((frame.width * SCALE, frame.height * SCALE), Image.NEAREST)
    canvas = Image.new("RGBA", (CELL, CELL), (0, 0, 0, 0))
    canvas.paste(big, (off_x, off_y))
    return canvas


def derive_hurt(base, off_x, off_y):
    """4 帧受击：红闪 + 水平后坐 + 轻微压低，逐帧衰减。"""
    out = []
    for i, (shift, flash) in enumerate([(6, 0.28), (3, 0.18), (-2, 0.10), (0, 0.04)]):
        f = Image.new("RGBA", base.size, (0, 0, 0, 0))
        f.paste(base, (shift, 0))
        px = f.load()
        for y in range(f.height):
            for x in range(f.width):
                r, g, b, a = px[x, y]
                if a == 0:
                    continue
                px[x, y] = (min(255, int(r * (1 - flash) + 225 * flash)),
                            int(g * (1 - flash) + 48 * flash),
                            int(b * (1 - flash) + 48 * flash), a)
        out.append(place(f, off_x, off_y))
    return out


def derive_death(base, off_x, off_y):
    """4 帧倒地：保持侧视轮廓、逐帧压低身形（NEAREST）并压暗，脚底贴回基线。"""
    ys = [y for y in range(base.height) if any(base.getpixel((x, y))[3] > 0 for x in range(base.width))]
    low = max(ys) if ys else base.height - 1
    out = []
    for i, (squash, dark) in enumerate([(0.78, 0.10), (0.62, 0.22), (0.50, 0.34), (0.44, 0.46)]):
        h = max(1, int(base.height * squash))
        collapsed = base.resize((base.width, h), Image.NEAREST)
        f = Image.new("RGBA", base.size, (0, 0, 0, 0))
        f.paste(collapsed, (0, low - h))
        px = f.load()
        for y in range(f.height):
            for x in range(f.width):
                r, g, b, a = px[x, y]
                if a == 0:
                    continue
                px[x, y] = (int(r * (1 - dark)), int(g * (1 - dark)), int(b * (1 - dark)), a)
        out.append(place(f, off_x, off_y))
    return out


def save_sheet(frames, path, fw=CELL):
    strip = Image.new("RGBA", (fw * len(frames), CELL), (0, 0, 0, 0))
    for i, f in enumerate(frames):
        strip.paste(f, (i * fw, 0))
    strip.save(path)
    return strip.size


manifest = {}
for kind, states in STATES.items():
    all_src = [load_frames(kind, folder, count) for _, folder, count in states]
    base_y = source_baseline([f for group in all_src for f in group])
    off_x = (CELL - 144 * SCALE) // 2
    off_y = BASELINE - base_y * SCALE
    info = {"src_baseline_y": base_y, "off_x": off_x, "off_y": off_y, "states": {}}
    for (state, folder, count), frames in zip(states, all_src):
        built = [place(f, off_x, off_y) for f in frames]
        sheet_name = "wolf_walk" if kind == "wolf" and state == "move" else f"{kind}_{state}"
        size = save_sheet(built, os.path.join(OUT, f"{sheet_name}.png"))
        info["states"][state] = {"frames": len(built), "size": size}
    base = frames[0]
    hurt = derive_hurt(base, off_x, off_y)
    death = derive_death(base, off_x, off_y)
    info["states"]["hurt"] = {"frames": len(hurt), "size": save_sheet(hurt, os.path.join(OUT, f"{kind}_hurt.png")),
                               "derived": True}
    info["states"]["death"] = {"frames": len(death), "size": save_sheet(death, os.path.join(OUT, f"{kind}_death.png")),
                                "derived": True}
    manifest[kind] = info

with open(os.path.join(SRC, "build_manifest.json"), "w", encoding="utf-8") as f:
    json.dump(manifest, f, ensure_ascii=False, indent=2)
print(json.dumps(manifest, ensure_ascii=False, indent=2))
