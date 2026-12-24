#!/usr/bin/env python3
"""Recolor assets/ui/bar_fill_boss.png -- three-colour swap only.

Spec   : docs/studio/04-asset-spec.md §2.2 / §2.5 (v1.1)
Swap   : #7E6098 -> #9A78B8 (body)   #46345C -> #5B466F (dark step)   #E89E7C kept (top highlight)
Keep   : size 64x16, every pixel position, alpha channel, colour count (3), opaque count (768)
Backup : _archive/2026-12-25_boss-bar/bar_fill_boss.png (+ MANIFEST.md, .gdignore)
QA     : design/reference/2026-12-25_boss-bar/QA.json
         design/reference/2026-12-25_boss-bar/palette_before_after.png
Note   : the 1px #E4ECEF rim is NOT baked in (engine StyleBoxFlat border, §2.3)
Idempotent: reads the archived original as "before", so reruns reproduce the same file.
"""
from __future__ import annotations

import json
import shutil
from collections import Counter
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[1]
SRC = ROOT / "assets" / "ui" / "bar_fill_boss.png"
ARCH = ROOT / "_archive" / "2026-12-25_boss-bar"
REF = ROOT / "design" / "reference" / "2026-12-25_boss-bar"

SWAP = {
    (0x7E, 0x60, 0x98): (0x9A, 0x78, 0xB8),   # body  432 px
    (0x46, 0x34, 0x5C): (0x5B, 0x46, 0x6F),   # dark step / left bleed  208 px
}
KEEP = (0xE8, 0x9E, 0x7C)                     # top highlight  128 px (unchanged)
EXPECT_OPAQUE = 768
EXPECT_SEMI = 0
EXPECT_COLORS = 3


def hexc(rgb) -> str:
    return "#%02X%02X%02X" % tuple(int(v) for v in rgb[:3])


def lum(hexs: str) -> float:
    h = hexs.lstrip("#")
    r, g, b = (int(h[i:i + 2], 16) / 255.0 for i in (0, 2, 4))
    f = lambda c: c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4
    return 0.2126 * f(r) + 0.7152 * f(g) + 0.0722 * f(b)


def contrast(a: str, b: str) -> float:
    la, lb = lum(a), lum(b)
    hi, lo = max(la, lb), min(la, lb)
    return round((hi + 0.05) / (lo + 0.05), 2)


def stats(arr: np.ndarray) -> dict:
    op = arr[..., 3] == 255
    cnt = Counter(hexc(p) for p in arr[op][:, :3])
    return {
        "size": [int(arr.shape[1]), int(arr.shape[0])],
        "opaque": int(op.sum()),
        "semi": int(((arr[..., 3] > 0) & (arr[..., 3] < 255)).sum()),
        "colors": len(cnt),
        "counts": dict(cnt.most_common()),
        "mode": cnt.most_common(1)[0][0],
    }


def recolor(arr: np.ndarray) -> np.ndarray:
    out = arr.copy()
    for old, new in SWAP.items():
        m = (arr[..., 0] == old[0]) & (arr[..., 1] == old[1]) & (arr[..., 2] == old[2]) & (arr[..., 3] == 255)
        out[m, 0], out[m, 1], out[m, 2] = new
    return out


def strip(before: np.ndarray, after: np.ndarray, b_stat: dict, a_stat: dict) -> Path:
    z = 6                                    # 64x16 -> 384x96
    pad, head = 16, 40
    W = max(pad * 2 + 64 * z, pad + 3 * 190 + pad)   # room for 3 palette swatches
    H = head + 2 * (16 * z + 30) + 2 * 74 + 32
    im = Image.new("RGBA", (W, H), (13, 22, 31, 255))
    d = ImageDraw.Draw(im)
    try:
        f = ImageFont.load_default(size=15)
        fb = ImageFont.load_default(size=17)
    except TypeError:
        f = fb = ImageFont.load_default()

    def blit(arr, y, label, note):
        box = Image.fromarray(arr, mode="RGBA").resize((64 * z, 16 * z), Image.Resampling.NEAREST)
        im.alpha_composite(box, (pad, y))
        d.text((pad, y - 22), f"{label}  {note}", fill=(228, 236, 239), font=f)

    d.text((pad, 12), "bar_fill_boss.png  |  before / after  (64x16 @2x, shown 6x NEAREST)",
           fill=(228, 236, 239), font=fb)
    y1 = head + 22
    blit(before, y1, "BEFORE", f"mode {b_stat['mode']}  opaque {b_stat['opaque']}  colors {b_stat['colors']}")
    y2 = y1 + 16 * z + 46
    blit(after, y2, "AFTER ", f"mode {a_stat['mode']}  opaque {a_stat['opaque']}  colors {a_stat['colors']}")
    y3 = y2 + 16 * z + 34
    for i, (name, st) in enumerate((("BEFORE", b_stat), ("AFTER", a_stat))):
        yy = y3 + i * 74
        d.text((pad, yy), f"{name} palette", fill=(150, 165, 175), font=f)
        x = pad
        for hx, n in sorted(st["counts"].items(), key=lambda kv: -kv[1]):
            rgb = tuple(int(hx[j:j + 2], 16) for j in (1, 3, 5))
            d.rectangle([x, yy + 20, x + 60, yy + 58], fill=rgb + (255,))
            d.text((x + 68, yy + 26), f"{hx} x{n}", fill=(228, 236, 239), font=f)
            x += 190
    outp = REF / "palette_before_after.png"
    im.save(outp)
    return outp


def main() -> None:
    ARCH.mkdir(parents=True, exist_ok=True)
    REF.mkdir(parents=True, exist_ok=True)

    backup = ARCH / "bar_fill_boss.png"
    if not backup.exists():
        shutil.copy2(SRC, backup)
    (ARCH / ".gdignore").write_text("", encoding="utf-8")

    before = np.asarray(Image.open(backup).convert("RGBA"))
    b_stat = stats(before)
    after = recolor(before)
    a_stat = stats(after)

    Image.fromarray(after, mode="RGBA").save(SRC, optimize=True)

    # --- assertions (spec §2.2 acceptance) ---
    assert a_stat["size"] == [64, 16], a_stat["size"]
    assert a_stat["opaque"] == EXPECT_OPAQUE, a_stat["opaque"]
    assert a_stat["semi"] == EXPECT_SEMI, a_stat["semi"]
    assert a_stat["colors"] == EXPECT_COLORS, a_stat["colors"]
    assert a_stat["mode"] == "#9A78B8", a_stat["mode"]
    assert a_stat["counts"].get("#9A78B8") == 432, a_stat["counts"]
    assert a_stat["counts"].get("#5B466F") == 208, a_stat["counts"]
    assert a_stat["counts"].get("#E89E7C") == 128, a_stat["counts"]
    assert (before[..., 3] == after[..., 3]).all(), "alpha changed"
    assert (before[..., 3] == 255).sum() == (after[..., 3] == 255).sum()

    report = {
        "file": "assets/ui/bar_fill_boss.png",
        "spec": "docs/studio/04-asset-spec.md §2.2/§2.5 (v1.1)",
        "tool": "tools/recolor_boss_bar.py",
        "backup": "_archive/2026-12-25_boss-bar/bar_fill_boss.png",
        "swap": {hexc(k): hexc(v) for k, v in SWAP.items()},
        "kept": hexc(KEEP),
        "before": b_stat,
        "after": a_stat,
        "alpha_identical": bool((before[..., 3] == after[..., 3]).all()),
        "contrast": {
            "body_9A78B8_on_night_17212B": contrast("#9A78B8", "#17212B"),
            "dark_5B466F_on_night_17212B": contrast("#5B466F", "#17212B"),
            "hi_E89E7C_on_night_17212B": contrast("#E89E7C", "#17212B"),
            "rim_E4ECEF_on_body_9A78B8": contrast("#E4ECEF", "#9A78B8"),
            "rim_E4ECEF_on_night_17212B": contrast("#E4ECEF", "#17212B"),
            "OLD_body_7E6098_on_night_17212B": contrast("#7E6098", "#17212B"),
        },
        "rim_not_baked": "1px #E4ECEF rim is drawn by the HUD StyleBoxFlat (spec §2.3) — not in this PNG",
    }
    (REF / "QA.json").write_text(json.dumps(report, ensure_ascii=False, indent=2), encoding="utf-8")
    sp = strip(before, after, b_stat, a_stat)

    print("before:", b_stat["counts"], "opaque", b_stat["opaque"], "colors", b_stat["colors"])
    print("after :", a_stat["counts"], "opaque", a_stat["opaque"], "colors", a_stat["colors"])
    print("alpha identical:", report["alpha_identical"])
    print("contrast:", report["contrast"])
    print("backup:", backup.relative_to(ROOT), "| strip:", sp.relative_to(ROOT))


if __name__ == "__main__":
    main()
