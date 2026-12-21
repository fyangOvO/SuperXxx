"""Build hero 8-dir walk sprite sheets from the downloaded hero_swordswoman_8dir_walk pack.

Source layout (unzipped):
  frames/<s|se|e|ne|n|nw|w|sw>/walk_*_f1..f8_512x576.png
Outputs:
  assets/sprites/hero_walk_<S|SE|E|NE|N|NW|W|SW>.png  (4096x576, 8 frames horizontal)
  design/reference/hero_8dir_walk/manifest.json
  design/reference/hero_8dir_walk/preview_sheet.png
"""
from __future__ import annotations

import glob
import json
import os
import sys

from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SRC = os.path.join(ROOT, ".tmp_hero_zip", "frames")
OUT_SPRITES = os.path.join(ROOT, "assets", "sprites")
OUT_REF = os.path.join(ROOT, "design", "reference", "hero_8dir_walk")

DIRS = [
    ("s", "S"), ("se", "SE"), ("e", "E"), ("ne", "NE"),
    ("n", "N"), ("nw", "NW"), ("w", "W"), ("sw", "SW"),
]
FRAME_W, FRAME_H = 512, 576
FRAMES = 8
BASELINE_Y = 518  # measured: every frame's lowest opaque row


def main() -> int:
    os.makedirs(OUT_SPRITES, exist_ok=True)
    os.makedirs(OUT_REF, exist_ok=True)
    manifest = {
        "name": "hero_swordswoman_walk_8dir",
        "source": "hero_swordswoman_8dir_walk_2K_64colors",
        "frame_w": FRAME_W,
        "frame_h": FRAME_H,
        "frames": FRAMES,
        "fps": 11,
        "loop": True,
        "baseline_y": BASELINE_Y,
        "directions": {},
    }
    for src_dir, facing in DIRS:
        files = sorted(glob.glob(os.path.join(SRC, src_dir, "*.png")))
        if len(files) != FRAMES:
            print(f"FAIL {facing}: expected {FRAMES} frames, got {len(files)}")
            return 1
        sheet = Image.new("RGBA", (FRAME_W * FRAMES, FRAME_H), (0, 0, 0, 0))
        colors = set()
        for i, path in enumerate(files):
            frame = Image.open(path).convert("RGBA")
            if frame.size != (FRAME_W, FRAME_H):
                print(f"FAIL {facing} frame {i}: size {frame.size}")
                return 1
            sheet.paste(frame, (i * FRAME_W, 0))
            colors.update(frame.getdata())
        out_path = os.path.join(OUT_SPRITES, f"hero_walk_{facing}.png")
        sheet.save(out_path)
        manifest["directions"][facing] = {
            "sheet": f"hero_walk_{facing}.png",
            "frames": [os.path.basename(p) for p in files],
            "colors": len([c for c in colors if c[3] > 0]),
        }
        print(f"OK {facing}: {out_path} {sheet.size} colors={manifest['directions'][facing]['colors']}")

    # preview: downscaled 1/2 sheet, 8 dirs stacked
    pw, ph = 2048 // 2, 576 // 2
    preview = Image.new("RGBA", (pw, ph * len(DIRS)), (36, 40, 48, 255))
    for r, (_, facing) in enumerate(DIRS):
        sheet = Image.open(os.path.join(OUT_SPRITES, f"hero_walk_{facing}.png")).convert("RGBA")
        small = sheet.resize((pw, ph), Image.LANCZOS)
        preview.alpha_composite(small, (0, r * ph))
    preview.convert("RGB").save(os.path.join(OUT_REF, "preview_sheet.png"))
    with open(os.path.join(OUT_REF, "manifest.json"), "w", encoding="utf-8") as handle:
        json.dump(manifest, handle, ensure_ascii=False, indent=2)
    print("manifest + preview written")
    return 0


if __name__ == "__main__":
    sys.exit(main())
