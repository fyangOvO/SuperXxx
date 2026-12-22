# -*- coding: utf-8 -*-
"""Game-scale contact sheet: wolf_idle F0 + every forest-enemy kind idle F0 at their in-game display size.

Reads the delivered sheets (does NOT modify them), writes
  design/forest_enemies_gate/game_scale_contact.png       (1x game scale, dark bg)
  design/forest_enemies_gate/game_scale_small_zoom3x.png  (120px kinds + wolf, nearest 3x, to eyeball pixel language)
Usage: python make_forest_pack_contact.py
"""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

DELIV = Path(r"C:/Users/11265/Doubao/chats/2026-12-16/new-chat-0/art_delivery/forest_enemies")
WOLF = Path(r"D:/超級混亂/assets/sprites/wolf_idle.png")
OUTDIR = Path(r"D:/超級混亂/design/forest_enemies_gate")

# name -> (sheet file or None, display px, label)
ROWS = [
    ("wolf_idle", WOLF, 169, 0),
    ("boar", DELIV / "boar_idle.png", 200, 0),
    ("bison", DELIV / "bison_idle.png", 200, 0),
    ("swarm", DELIV / "swarm_idle.png", 120, 0),
    ("spider", DELIV / "spider_idle.png", 120, 0),
    ("centipede", DELIV / "centipede_idle.png", 120, 0),
    ("flower", DELIV / "flower_idle.png", 120, 0),
    ("vine", DELIV / "vine_idle.png", 120, 0),
    ("boss", DELIV / "boss_attack.png", 550, 4),
]


def frame0(path, idx=0):
    im = Image.open(path).convert("RGBA")
    h = im.height
    idx = max(0, min(im.width // h - 1, idx))
    return im.crop((h * idx, 0, h * (idx + 1), h))


def bg_color(im):
    """use the first frame's border average as the sheet bg (sheets are transparent)"""
    return (26, 34, 44, 255)


def compose(scaled, size=None):
    W = 1500
    H = size[1] if size else (90 + sum(px + 22 for (_n, _im, px) in scaled) + 16)
    canvas = Image.new("RGBA", (W, H), (26, 34, 44, 255))
    dr = ImageDraw.Draw(canvas)
    try:
        f_big = ImageFont.truetype(r"C:\Windows\Fonts\arialbd.ttf", 30)
        f_sm = ImageFont.truetype(r"C:\Windows\Fonts\arial.ttf", 20)
    except Exception:
        f_big = f_sm = ImageFont.load_default()
    dr.text((30, 18), "forest enemies  game-scale contact (idle F0; boss = attack F4)  vs wolf_idle F0", font=f_big, fill=(224, 232, 236, 255))
    y = 80
    for name, im, px in scaled:
        # baseline guide for each row
        base_y = y + px
        dr.line([(20, base_y), (W - 20, base_y)], fill=(70, 96, 110, 255), width=1)
        dr.text((24, y + 2), "%s  %dpx" % (name, px), font=f_sm, fill=(176, 206, 214, 255))
        canvas.alpha_composite(im, (150, y))
        y += px + 22
    return canvas


def main():
    OUTDIR.mkdir(parents=True, exist_ok=True)
    scaled = []
    for name, path, px, idx in ROWS:
        if not path.exists():
            print("MISSING", name, path)
            continue
        f = frame0(path, idx).resize((px, px), Image.NEAREST)
        scaled.append((name, f, px))
    canvas = compose(scaled)
    out1 = OUTDIR / "game_scale_contact.png"
    canvas.convert("RGB").save(out1)
    print("wrote", out1, canvas.size)

    # zoom strip: wolf + small kinds (120px), nearest x3
    small = [(n, im.resize((im.width * 3, im.height * 3), Image.NEAREST), im.width) for (n, im, px) in scaled if px <= 169]
    W = 1500
    H = 90 + sum(s[1].height + 20 for s in small)
    z = Image.new("RGBA", (W, H), (26, 34, 44, 255))
    dr = ImageDraw.Draw(z)
    try:
        f_sm = ImageFont.truetype(r"C:\Windows\Fonts\arial.ttf", 20)
    except Exception:
        f_sm = ImageFont.load_default()
    dr.text((30, 16), "wolf + 120px kinds at game scale, nearest zoom x3 (pixel-language check)", font=f_sm, fill=(224, 232, 236, 255))
    y = 70
    for n, im, px in small:
        dr.text((24, y + 2), "%s (%dpx x3)" % (n, px), font=f_sm, fill=(176, 206, 214, 255))
        z.alpha_composite(im, (150, y))
        y += im.height + 20
    out2 = OUTDIR / "game_scale_small_zoom3x.png"
    z.convert("RGB").save(out2)
    print("wrote", out2, z.size)


if __name__ == "__main__":
    main()