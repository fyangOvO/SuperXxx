#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""街道 1.1 其餘 6 怪 attack 候選 contact sheet（6 怪 × 4 seed，可增量更新）。

用法：python make_attack_contact.py
"""

from __future__ import annotations

from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFont

HERE = Path(__file__).resolve().parent
CAND = HERE / "candidates_rdflow"
BG = (18, 30, 41)
CHECK = (26, 40, 52)
MOBS = ["street_punk", "street_racer", "street_bomber", "street_sniper",
        "street_lieutenant", "street_riot_mob"]


def font(size: int):
    p = "C:/Windows/Fonts/arial.ttf"
    return ImageFont.truetype(p, size) if Path(p).exists() else ImageFont.load_default()


def fit(im: Image.Image, box: tuple[int, int]) -> Image.Image:
    a = np.asarray(im.convert("RGBA"))[:, :, 3]
    ys, xs = np.where(a > 0)
    if len(xs) == 0:
        return Image.new("RGBA", box, (0, 0, 0, 0))
    c = im.crop((int(xs.min()), int(ys.min()), int(xs.max()) + 1, int(ys.max()) + 1))
    s = min(box[0] / c.width, box[1] / c.height)
    return c.resize((max(1, round(c.width * s)), max(1, round(c.height * s))), Image.NEAREST)


def candidates(mob: str) -> list[Path]:
    folder = CAND / f"{mob}_attack_v1"
    return sorted(p for p in folder.glob("*.png") if not p.stem.endswith("-x8")) if folder.exists() else []


def main() -> None:
    cell, pad, head = 200, 8, 44
    w = cell * 4 + pad * 5
    h = (cell + head) * len(MOBS) + pad * (len(MOBS) + 1)
    out = Image.new("RGBA", (w, h), BG + (255,))
    d = ImageDraw.Draw(out)
    for r, mob in enumerate(MOBS):
        files = candidates(mob)
        y0 = pad + r * (cell + head + pad)
        d.text((pad + 4, y0 + 2), f"{mob}  attack candidates ({len(files)}/4)",
               fill=(225, 236, 240), font=font(13))
        for c in range(4):
            x = pad + c * (cell + pad)
            y = y0 + head
            d.rectangle([x, y, x + cell - 1, y + cell - 1], fill=CHECK + (255,), outline=(52, 74, 90), width=1)
            if c < len(files):
                im = fit(Image.open(files[c]), (cell - 12, cell - 12))
                out.alpha_composite(im, (x + (cell - im.width) // 2, y + (cell - im.height) // 2))
                d.text((x + 6, y - 20), f"seed {files[c].stem.rsplit('-', 1)[-1]}",
                       fill=(225, 236, 240), font=font(12))
            else:
                d.text((x + 6, y - 20), f"seed #{c} (pending)", fill=(140, 160, 172), font=font(12))
    dest = HERE / "attack_candidates_contact.png"
    out.convert("RGB").save(dest)
    print("->", dest, "total=", sum(len(candidates(m)) for m in MOBS))


if __name__ == "__main__":
    main()
