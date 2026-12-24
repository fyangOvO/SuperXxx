#!/usr/bin/env python3
"""Build project-ready scene props from pixel-grove iso sprites.

Pipeline (two steps)
  1. (optional, needs node)  runner.js  : collection/*.js -> out/iso/*_iso.png      [upstream CC0]
  2. (this script, needs only Pillow)    assets/_source/pixel_grove_iso/*_iso.png -> assets/terrain/objects/*.png
     The 15 `*_iso.png` intermediates used by step 2 ARE in the repo (assets/_source/pixel_grove_iso/),
     so step 2 is fully reproducible without node / without the upstream repo.

Output convention (matches the other assets/terrain/objects files):
  * 128x128 (1x) small props      : ground contact y = 123, anchor = (64, 120)
  * 192x192 (2x, nearest upscale) : ground contact y = 187, anchor = (96, 184)
  * binary alpha (0/255), MEDIANCUT <= 24 colours, no dithering

Usage
  python tools/pixel_grove_props/build_props.py                 # -> .tmp_eval/pixel_grove_rebuild/
  python tools/pixel_grove_props/build_props.py --out assets/terrain/objects   # write in place
  python tools/pixel_grove_props/build_props.py --verify        # build + compare md5 with assets/terrain/objects
"""
from __future__ import annotations

import argparse
import hashlib
import json
from pathlib import Path

import numpy as np
from PIL import Image

import recolor_lib as R

ROOT = Path(__file__).resolve().parents[2]
DEFAULT_SRC = ROOT / "assets" / "_source" / "pixel_grove_iso"
DEFAULT_OUT = ROOT / ".tmp_eval" / "pixel_grove_rebuild"
LIVE = ROOT / "assets" / "terrain" / "objects"

# name -> recolor overrides (defaults tuned in eval_recolor_variants)
TEAL = (52, 80, 90)
# 遺跡結構：對齊 ruin_arch(44,62,69)/rock_wall(51,72,79) 的暗青石色
STONE_RUIN = dict(sat=0.52, val=0.80, tint_a=0.22, warm_keep=0.40, tint=TEAL,
                  grade=(0.72, 1.0, 1.10), target_lum=0.29)
# 小型石物：對齊 pillar_b(91,113,119) 的亮度與青偏
STONE = dict(sat=0.42, val=0.86, tint_a=0.18, warm_keep=0.40, tint=TEAL,
             grade=(0.76, 1.0, 1.08), target_lum=0.40)
# 木質：對齊 log_a 的低飽和暖木
WOOD = dict(sat=0.34, val=0.86, tint_a=0.14, warm_keep=0.78, tint=(40, 56, 66),
            grade=(0.96, 1.0, 1.02), target_lum=0.35)
FIRE = dict(sat=0.50, val=0.86, tint_a=0.12, warm_keep=0.60, tint=(40, 54, 62), target_lum=0.33)

JOBS = [
    # (pixel-grove key, output file, canvas, scale, palette)
    ("glowing_mushroom", "glowing_mushroom", 128, 1, WOOD),
    ("stump", "stump", 128, 1, WOOD),
    ("rock", "rock", 128, 1, STONE),
    ("stonelantern", "stonelantern", 128, 1, STONE),
    ("torch", "torch", 128, 1, FIRE),
    ("campfire", "campfire", 128, 1, FIRE),
    ("crate", "crate", 128, 1, WOOD),
    ("barrel", "barrel", 128, 1, WOOD),
    ("gravestone", "gravestone", 128, 1, STONE),
    ("signpost", "signpost", 128, 1, WOOD),
    # 2x landmark-scale ruins pieces
    ("mossy_brick_wall", "mossy_wall", 192, 2, STONE_RUIN),
    ("stonearch", "stone_arch", 192, 2, STONE_RUIN),
    ("stonecolumn", "stone_column", 192, 2, STONE_RUIN),
    ("well", "well", 192, 2, WOOD),
    ("stone_arch_bridge", "stone_bridge", 192, 2, STONE_RUIN),
]

IMPORT_TMPL = """[remap]

importer="texture"
type="CompressedTexture2D"
uid="uid://{uid}"
path="res://.godot/imported/{fname}-{md5}.ctex"
metadata={{
"vram_texture": false
}}

[deps]

source_file="res://{rel}"
dest_files=["res://.godot/imported/{fname}-{md5}.ctex"]

[params]

compress/mode=0
compress/high_quality=false
compress/lossy_quality=0.7
compress/uastc_level=0
compress/rdo_quality_loss=0.0
compress/hdr_compression=1
compress/normal_map=0
compress/channel_pack=0
mipmaps/generate=false
mipmaps/limit=-1
roughness/mode=0
roughness/src_normal=""
process/channel_remap/red=0
process/channel_remap/green=1
process/channel_remap/blue=2
process/channel_remap/alpha=3
process/fix_alpha_border=true
process/premult_alpha=false
process/normal_map_invert_y=false
process/hdr_as_srgb=false
process/hdr_clamp_exposure=false
process/size_limit=0
detect_3d/compress_to=1
"""

# --------------------------------------------------------------------------- #
# stone_bridge: the shipped PNG is the 2x sprite stretched along the bridge axis
# (it must cover the 5 wood-bridge tiles at [48,2] on the creek crossing).
# Originally produced ad-hoc as `bridge_stretch_k56.png`; reproduced here.
# --------------------------------------------------------------------------- #
BRIDGE_STRETCH = dict(c0=60, band=4, k=56)   # -> 192x192 sprite bbox 120x94 -> 340x206


def stretch_along_axis(arr: np.ndarray, c0: int, band: int, k: int) -> np.ndarray:
    """Repeat a 4px band k times (each repeat shifts +4 cols / +2 rows), trim empty tail."""
    H, W, _ = arr.shape
    out = np.zeros((H + 2 * k, W + 4 * k, 4), np.uint8)
    out[0:H, 0:c0] = arr[:, 0:c0]
    for i in range(1, k + 1):
        x = c0 + 4 * (i - 1)
        y = 2 * (i - 1)
        out[y:y + H, x:x + 4] = arr[:, c0:c0 + 4]
    xs = c0 + 4 * k
    out[2 * k:2 * k + H, xs:xs + (W - c0 - band)] = arr[:, c0 + band:]
    cols = np.where(out[..., 3].any(0))[0]
    return out[:, :cols.max() + 1]


ALPHABET = "abcdefghijklmnopqrstuvwxyz0123456789"


def make_uid(tag: str) -> str:
    h = hashlib.md5(("propgrove:" + tag).encode()).digest()
    return "".join(ALPHABET[b % len(ALPHABET)] for b in h)[:12]


def build(src_dir: Path, out_dir: Path, key: str, out: str, canvas: int, scale: int, pal: dict) -> dict:
    src = Image.open(src_dir / f"{key}_iso.png").convert("RGBA")
    src = src.crop(src.getbbox())
    img = R.quantize(R.recolor(src, **pal), 24)
    if scale > 1:
        img = img.resize((img.width * scale, img.height * scale), Image.Resampling.NEAREST)

    W = H = canvas
    assert img.width <= W and img.height <= H - 4, (key, img.size, canvas)
    dst = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    ax, ay = W // 2, H - 8
    bottom = H - 5
    dst.alpha_composite(img, (ax - img.width // 2, bottom - img.height))
    out_dir.mkdir(parents=True, exist_ok=True)
    dst.save(out_dir / f"{out}.png")

    a = np.array(dst)
    alphas = sorted(set(np.unique(a[..., 3]).tolist()))
    rgb = a[..., :3][a[..., 3] > 127]
    colours = len({tuple(v) for v in rgb})
    return dict(out=out, size=[W, H], sprite=[img.width, img.height], anchor=[ax, ay],
                colours=colours, alpha=alphas)


def write_import(out_dir: Path, out: str) -> str:
    rel = f"assets/terrain/objects/{out}.png"
    md5 = hashlib.md5(("res://" + rel).encode()).hexdigest()
    uid = make_uid(out)
    txt = IMPORT_TMPL.format(uid=uid, fname=f"{out}.png", md5=md5, rel=rel)
    (out_dir / f"{out}.png.import").write_text(txt, encoding="utf-8")
    return uid


def md5(p: Path) -> str:
    return hashlib.md5(p.read_bytes()).hexdigest()


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--src", default=str(DEFAULT_SRC), help="dir with *_iso.png (default assets/_source/pixel_grove_iso)")
    ap.add_argument("--out", default=str(DEFAULT_OUT), help="output dir (default .tmp_eval/pixel_grove_rebuild)")
    ap.add_argument("--verify", action="store_true", help="compare built PNGs with assets/terrain/objects (md5)")
    ap.add_argument("--skip-import", action="store_true",
                    help="do not write .import (use when --out is assets/terrain/objects: the live .import uids were "
                         "assigned by Godot on first import and must not be overwritten)")
    args = ap.parse_args()

    src_dir, out_dir = Path(args.src), Path(args.out)
    recs = []
    for key, out, canvas, scale, pal in JOBS:
        r = build(src_dir, out_dir, key, out, canvas, scale, pal)
        if out == "stone_bridge":
            im = Image.open(out_dir / f"{out}.png").convert("RGBA")
            arr = np.array(im.crop(im.getbbox()))
            st = stretch_along_axis(arr, **BRIDGE_STRETCH)
            Image.fromarray(st, "RGBA").save(out_dir / f"{out}.png")
            r["stretched"] = [int(st.shape[1]), int(st.shape[0])]
        if not args.skip_import:
            r["uid"] = write_import(out_dir, out)
        r["src"] = key
        recs.append(r)
        extra = f" stretched->{r['stretched']}" if "stretched" in r else ""
        print(f"{out:18s} canvas {r['size']} sprite {r['sprite']} anchor {r['anchor']} "
              f"colours {r['colours']} alpha {r['alpha']}{extra}")
    (out_dir / "manifest.json").write_text(json.dumps(recs, ensure_ascii=False, indent=1), encoding="utf-8")
    print(f"wrote {len(recs)} png + {len(recs)} .import -> {out_dir}")

    if args.verify:
        same = diff = 0
        for key, out, *_ in JOBS:
            a, b = out_dir / f"{out}.png", LIVE / f"{out}.png"
            if b.exists() and md5(a) == md5(b):
                same += 1
            else:
                diff += 1
                print(f"DIFF {out}.png  rebuilt={md5(a)}  live={md5(b) if b.exists() else 'MISSING'}")
        print(f"verify: {same}/{same + diff} byte-identical with assets/terrain/objects")


if __name__ == "__main__":
    main()
