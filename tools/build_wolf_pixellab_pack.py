"""把 pixellab wolf (148x148, 112x72 角色) 帧整理成工程可用的精灵表/候选帧：
   - 5x NEAREST 放大；统一映射 (x,y)->(34+5x, 150+5y)；脚底基线 y=102 -> 660
   - 输出 768x768 透明 PNG：<prefix>_0..N.png + manifest.json + preview_sheet.png
   - 存在的动作自动生成横向精灵表 <prefix>_sheet.png（hframes=N）
用法: python tools/build_wolf_pixellab_pack.py
"""
import json, os
from PIL import Image

BASE = "design/reference/pixellab_test/wolf_v3"
OUT = os.path.join(BASE, "game_ready")
os.makedirs(OUT, exist_ok=True)

SCALE = 5
SRC_BASELINE_Y = 102      # pixellab 帧内狼脚底基线
DST_BASELINE_Y = 660      # 旧 manifest foot_baseline
OFF_X = 34                # 让狼 bbox 水平居中于 768 画布
OFF_Y = DST_BASELINE_Y - SRC_BASELINE_Y * SCALE  # 150

# (源目录, 输出前缀, 帧数, manifest state 名, fps, loop)
STATES = [
    ("idle_south",   "wolf_idle",   8, "idle",   5,  True),
    ("walk_south",   "wolf_walk",   8, "move",   8,  True),
    ("attack_south", "wolf_attack", 8, "attack", 12, False),
    ("hurt_south",   "wolf_hurt",   4, "hurt",   12, False),
    ("death_south",  "wolf_death",  8, "death",  10, False),
]

def convert(src, dst):
    im = Image.open(src).convert("RGBA")
    big = im.resize((im.width * SCALE, im.height * SCALE), Image.NEAREST)
    canvas = Image.new("RGBA", (768, 768), (0, 0, 0, 0))
    canvas.paste(big, (OFF_X, OFF_Y))
    canvas.save(dst)

present = []
states_meta = {}
for folder, prefix, frames, state, fps, loop in STATES:
    src_dir = os.path.join(BASE, folder)
    if not os.path.isdir(src_dir):
        continue
    files = []
    count = 0
    for i in range(frames):
        src = os.path.join(src_dir, f"f{i}.png")
        if not os.path.exists(src):
            break
        dst = os.path.join(OUT, f"{prefix}_{i}.png")
        convert(src, dst)
        files.append(f"{prefix}_{i}.png")
        count += 1
    if count == 0:
        continue
    # horizontal sprite sheet
    strip = Image.new("RGBA", (768 * count, 768), (0, 0, 0, 0))
    for i in range(count):
        strip.paste(Image.open(os.path.join(OUT, f"{prefix}_{i}.png")), (i * 768, 0))
    strip.save(os.path.join(OUT, f"{prefix}_sheet.png"))
    states_meta[state] = {"files": files, "frames": count, "fps": fps, "loop": loop}
    present.append((state, prefix, count))

manifest = {
    "name": "wolf",
    "source": "pixellab ForestWolf a63d4bb6-7ab4-4e46-a441-9fa7ede44807 (v3 ref, 4 dirs, 112x72)",
    "frame_w": 768, "frame_h": 768,
    "foot_baseline": 660,
    "world_size": 200,
    "upscale": {"factor": SCALE, "mode": "NEAREST", "off_x": OFF_X, "off_y": OFF_Y, "src_baseline_y": SRC_BASELINE_Y},
    "states": states_meta,
    "directions": {"south": "side profile facing right", "east": "rotations/east.png", "north": "rotations/north.png", "west": "rotations/west.png"},
    "palette_union": 52,
}
with open(os.path.join(OUT, "manifest.json"), "w", encoding="utf-8") as f:
    json.dump(manifest, f, ensure_ascii=False, indent=2)

# preview sheet: rows = present states, 8 cols, downscale 1/4 for viewing
cols = max(c for _, _, c in present) if present else 8
sheet = Image.new("RGBA", (768 * cols, 768 * len(present)), (28, 34, 40, 255))
for r, (state, prefix, count) in enumerate(present):
    for i in range(count):
        fr = Image.open(os.path.join(OUT, f"{prefix}_{i}.png"))
        sheet.alpha_composite(fr, (i * 768, r * 768))
sheet.resize((sheet.width // 4, sheet.height // 4), Image.LANCZOS).save(os.path.join(OUT, "preview_sheet.png"))

print("built states:", [(s, c) for s, _, c in present], "manifest + preview_sheet.png")
