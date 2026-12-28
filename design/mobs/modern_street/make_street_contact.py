#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""街道小怪 RD Flow 候選 contact sheet（4 動作 × 4 seed）。

用法：python make_street_contact.py barricade_bruiser
"""

from __future__ import annotations

import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFont

HERE = Path("D:/超級混亂/design/mobs/modern_street")
BG = (18, 30, 41)
CHECK = (26, 40, 52)
ACTIONS = ["idle", "attack", "hurt", "dead"]


def font(size):
    p = "C:/Windows/Fonts/arial.ttf"
    return ImageFont.truetype(p, size) if Path(p).exists() else ImageFont.load_default()


def fit(im, box):
    a = np.asarray(im.convert("RGBA"))[:, :, 3]
    ys, xs = np.where(a > 0)
    if len(xs) == 0:
        return Image.new("RGBA", box, (0, 0, 0, 0))
    c = im.crop((int(xs.min()), int(ys.min()), int(xs.max()) + 1, int(ys.max()) + 1))
    s = min(box[0] / c.width, box[1] / c.height)
    c = c.resize((max(1, round(c.width * s)), max(1, round(c.height * s))), Image.NEAREST)
    return c


def main():
    mob = sys.argv[1]
    cell, pad, head = 200, 8, 26
    w = cell * 4 + pad * 5
    h = (cell + head) * 4 + pad * 5
    out = Image.new("RGBA", (w, h), BG + (255,))
    d = ImageDraw.Draw(out)
    for r, action in enumerate(ACTIONS):
        folder = HERE / mob / "candidates_rdflow" / f"{action}_v1"
        files = sorted(p for p in folder.glob("*.png") if not p.stem.endswith("-x8")) if folder.exists() else []
        for c in range(4):
            x = pad + c * (cell + pad)
            y = pad + r * (cell + head + pad) + head
            d.rectangle([x, y, x + cell - 1, y + cell - 1], fill=CHECK + (255,), outline=(52, 74, 90), width=1)
            if c < len(files):
                im = fit(Image.open(files[c]), (cell - 12, cell - 12))
                out.alpha_composite(im, (x + (cell - im.width) // 2, y + (cell - im.height) // 2))
                d.text((x + 6, y - 20), f"{action} seed {files[c].stem.rsplit('-', 1)[-1]}",
                       fill=(225, 236, 240), font=font(12))
            else:
                d.text((x + 6, y - 20), f"{action} seed #{c} (pending)", fill=(140, 160, 172), font=font(12))
    dest = HERE / mob / "candidates_contact.png"
    out.convert("RGB").save(dest)
    print("->", dest, "files=", sum(len([p for p in (HERE / mob / "candidates_rdflow" / f"{a}_v1").glob("*.png")
                                         if not p.stem.endswith("-x8")])
                                    for a in ACTIONS if (HERE / mob / "candidates_rdflow" / f"{a}_v1").exists()))


if __name__ == "__main__":
    main()
