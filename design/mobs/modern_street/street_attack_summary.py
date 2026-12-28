#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""街道 1.1 小怪 attack 大幅度升級總覽圖 + 驗收彙總 JSON + 可選入庫（不覆蓋既有檔）。"""

from __future__ import annotations

import argparse
import hashlib
import json
import shutil
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFont

ROOT = Path("D:/超級混亂")
HERE = ROOT / "design/mobs/modern_street"
SPRITES = ROOT / "assets/sprites"
FRAME = 512
MOBS = ["barricade_bruiser", "rooftop_thrower"]
BG = (18, 30, 41)


def font(size):
    p = "C:/Windows/Fonts/arial.ttf"
    return ImageFont.truetype(p, size) if Path(p).exists() else ImageFont.load_default()


def fit(im, box):
    a = np.asarray(im.convert("RGBA"))[:, :, 3]
    ys, xs = np.where(a > 0)
    if len(xs) == 0:
        return Image.new("RGBA", box, (0, 0, 0, 0))
    c = im.crop((int(xs.min()), int(ys.min()), int(xs.max()) + 1, int(ys.max()) + 1))
    s = min((box[0] - 8) / c.width, (box[1] - 8) / c.height)
    c = c.resize((max(1, round(c.width * s)), max(1, round(c.height * s))), Image.NEAREST)
    return c


def md5(p: Path) -> str:
    return hashlib.md5(p.read_bytes()).hexdigest()


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--install", action="store_true", help="複製 8 張表到 assets/sprites/（拒絕覆蓋）")
    args = ap.parse_args()

    f15, f12 = font(15), font(12)
    cell, head, pad = 140, 22, 10
    width = cell * 8 + pad * 2
    height = pad * 2 + 24 + (cell + head) * 4
    canvas = Image.new("RGBA", (width, height), BG + (255,))
    d = ImageDraw.Draw(canvas)
    d.text((pad + 4, 4), "modern_street 1.1 mobs: idle F0..F7 (rows 1,3) vs large-amplitude attack F0..F7 (rows 2,4)",
           fill=(225, 236, 240), font=f15)

    summary = {}
    for r, mob in enumerate(MOBS):
        qa = json.loads((HERE / mob / "assembled" / f"QA_{mob}_v1.json").read_text(encoding="utf-8"))
        summary[mob] = {
            "idle_mean_diff_pct": qa["idle"]["mean_diff_pct"],
            "attack_mean_diff_pct": qa["attack"]["mean_diff_pct"],
            "attack_max_diff_pct": qa["attack"]["max_diff_pct"],
            "attack_gain_vs_idle": round(qa["attack"]["mean_diff_pct"] / max(0.01, qa["idle"]["mean_diff_pct"]), 2),
            "attack_vs_idle_f0": qa["attack_vs_idle_f0"],
            "attack_bbox_x": qa["attack"]["bbox_x"],
            "baseline_float_px": max(qa[a]["baseline_float_px"] for a in ["idle", "attack", "hurt", "death"]),
            "max_colours": max(qa[a]["colours"] for a in ["idle", "attack", "hurt", "death"]),
            "duplicate_frames": sum(qa[a]["adjacent_duplicate_frames"] for a in ["idle", "attack", "hurt", "death"]),
            "seeds": qa["provenance"]["seeds"],
        }
        for k, action in enumerate(["idle", "attack"]):
            y = pad + 24 + (r * 2 + k) * (cell + head)
            sheet = Image.open(HERE / mob / "assembled" / f"{mob}_{action}.png").convert("RGBA")
            d.text((pad + 4, y + 2), f"{mob} {action} (mean {qa[action]['mean_diff_pct']}%, max {qa[action]['max_diff_pct']}%)",
                   fill=(225, 236, 240), font=f12)
            for i in range(8):
                x = pad + i * cell
                yy = y + head
                d.rectangle([x, yy, x + cell - 2, yy + cell - 2], outline=(48, 70, 86), width=1)
                fr = sheet.crop((i * FRAME, 0, (i + 1) * FRAME, FRAME))
                canvas.alpha_composite(fit(fr, (cell - 2, cell - 2)), (x + 1, yy + 1))
                d.text((x + 4, yy + cell - 18), f"F{i}", fill=(180, 200, 212), font=font(12))
    canvas.convert("RGB").save(HERE / "street_attack_amp_contact.png")

    if args.install:
        installed = {}
        for mob in MOBS:
            for action in ["idle", "attack", "hurt", "death"]:
                src = HERE / mob / "assembled" / f"{mob}_{action}.png"
                dst = SPRITES / f"{mob}_{action}.png"
                if dst.exists():
                    raise RuntimeError(f"refuse to overwrite existing file: {dst}")
                shutil.copy2(src, dst)
                assert md5(src) == md5(dst)
                installed[dst.name] = md5(dst)
        summary["installed_files"] = installed
        summary["scripts_enemy_gd_modified"] = False
        summary["data_themes_index_modified"] = False
        summary["hero_files_modified"] = False

    (HERE / "street_attack_amp_summary.json").write_text(
        json.dumps(summary, ensure_ascii=False, indent=2), encoding="utf-8")
    print(json.dumps(summary, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    main()
