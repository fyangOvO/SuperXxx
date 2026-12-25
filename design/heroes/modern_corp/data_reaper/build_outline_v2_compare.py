"""H2 B 方向加厚輪廓 v2 候選總覽 + H0 / v1 / v2 同尺度實機對比。"""

from __future__ import annotations

import sys
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

ROOT = Path("D:/超級混亂")
HERE = ROOT / "design/heroes/modern_corp/data_reaper"
CAND = HERE / "candidates_rdflow"
V2 = CAND / "B_outline_v2"
BG = ROOT / "design/desktop-acceptance/03_wave_combat.png"

sys.path.insert(0, str(HERE))
from build_ingame_compare import SCALE, BASELINE, FRAME_W, FRAME_H, to_game_frame, font


def checker(cell: int) -> Image.Image:
    bg = Image.new("RGBA", (cell, cell), (23, 33, 43, 255))
    d = ImageDraw.Draw(bg)
    for y in range(0, cell, 16):
        for x in range(0, cell, 16):
            if ((x // 16) + (y // 16)) % 2 == 0:
                d.rectangle([x, y, x + 15, y + 15], fill=(32, 45, 57, 255))
    return bg


def contact_sheet() -> Path:
    files = sorted(V2.glob("*-x8.png"))
    cell, pad, hdr = 384, 12, 28
    sheet = Image.new("RGB", (pad + len(files) * (cell + pad), hdr + cell + pad), (15, 22, 30))
    dr = ImageDraw.Draw(sheet)
    f = font(16)
    for i, fp in enumerate(files):
        x = pad + i * (cell + pad)
        seed = fp.stem.split("-")[-2]
        dr.text((x + 2, 6), f"v2 B outline · seed {seed}", fill=(165, 215, 216), font=f)
        im = Image.open(fp).convert("RGBA").resize((cell, cell), Image.NEAREST)
        bg = checker(cell)
        bg.alpha_composite(im)
        sheet.paste(bg.convert("RGB"), (x, hdr))
    dst = V2 / "contact_B_outline_v2.png"
    sheet.save(dst)
    return dst


def ingame_compare() -> Path:
    items = [
        ("H0 現役猴王 (128px 原生)", None),
        ("v1 B 2000 (細輪廓/約70%)", CAND / "B_hooded_cleaner/a-lone-corporate-cleaner-stands-upright-in-the-c-2000-x8.png"),
    ] + [
        (f"v2 B {2100 + i} (加厚輪廓/94%)", V2 / f"a-lone-corporate-cleaner-stands-upright-in-the-c-{2100 + i}-x8.png")
        for i in range(4)
    ]
    terrain = Image.open(BG).convert("RGB").crop((60, 230, 420, 550))
    pw, ph = terrain.size
    zoom = 3
    in_game_w, in_game_h = round(FRAME_W * SCALE), round(FRAME_H * SCALE)
    pad, hdr = 12, 32
    W = pad + len(items) * (pw + pad)
    H = pad + hdr + ph + pad + hdr + in_game_h * zoom + pad
    out = Image.new("RGB", (W, H), (15, 22, 30))
    dr = ImageDraw.Draw(out)
    f_lbl = font(16)

    for i, (label, path) in enumerate(items):
        x0 = pad + i * (pw + pad)
        dr.text((x0 + 4, pad + 6), label, fill=(165, 215, 216), font=f_lbl)
        panel = terrain.copy().convert("RGBA")
        small = to_game_frame(path).resize((in_game_w, in_game_h), Image.NEAREST)
        panel.alpha_composite(small, ((pw - in_game_w) // 2, 250 - in_game_h))
        out.paste(panel.convert("RGB"), (x0, pad + hdr))

        y2 = pad + hdr + ph + pad + hdr
        dr.text((x0 + 4, y2 - 26), "3× 細節放大（同一實機縮放）", fill=(165, 215, 216), font=f_lbl)
        big = small.resize((in_game_w * zoom, in_game_h * zoom), Image.NEAREST)
        bg = checker(big.width)
        bg.alpha_composite(big)
        out.paste(bg.convert("RGB"), (x0 + (pw - big.width) // 2, y2))

    dst = V2 / "H0_vs_B_v1_vs_B_outline_v2.png"
    out.save(dst)
    print(f"in-game scale = {in_game_w}x{in_game_h} px (s={SCALE:.5f}) -> {dst}")
    return dst


if __name__ == "__main__":
    print(contact_sheet())
    print(ingame_compare())
