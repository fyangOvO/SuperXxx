# -*- coding: utf-8 -*-
"""Generate wolf three-state visual review sheets (spec #WOLF-003, sections 2 & 8).

Reads ingested sheets only (never modifies them) and writes into the delivery folder:
  wolf_attack_contact.png / wolf_hurt_contact.png / wolf_death_contact.png
      4x2 contact grid, 1536x768, same shape as forest_enemies/boar_idle_contact.png
  wolf_three_states_overview.png
      4 rows (idle baseline vs attack / hurt / death) x 8 frames, nearest 1/3
  game_scale_wolf_three_states.png
      top: 4 rows x 8 frames at true in-game 169px (768 * WOLF_SCALE 0.22)
      bottom: 4x nearest-neighbour zoom of key poses for silhouette / collar / eye checks

Usage: python tools/make_wolf_contact_sheets.py
"""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(r"D:/超級混亂")
SPRITES = ROOT / "assets/sprites"
OUT = ROOT / "design/wolf_three_states_delivery"

BG = (26, 34, 44, 255)
GRID = (52, 68, 80, 255)
BASELINE = (70, 96, 110, 255)
TITLE = (224, 232, 236, 255)
SUB = (176, 206, 214, 255)
ACCENT = (255, 220, 120, 255)

FRAME = 768
FOOT = 660
SCALE = 0.22
GAME_PX = round(FRAME * SCALE)  # 169

STATES = ("wolf_idle", "wolf_attack", "wolf_hurt", "wolf_death")
LABELS = {
    "wolf_idle": "wolf_idle  [baseline]",
    "wolf_attack": "attack",
    "wolf_hurt": "hurt",
    "wolf_death": "death",
}
PARAMS = {
    "wolf_idle": "12fps loop",
    "wolf_attack": "12fps, 0.667s",
    "wolf_hurt": "12fps, 0.667s",
    "wolf_death": "10fps, 0.800s+0.15s",
}
SHORT = {"wolf_idle": "idle F0", "wolf_attack": "attack F3", "wolf_hurt": "hurt F3", "wolf_death": "death F7"}
KEY_FRAME = {"wolf_idle": 0, "wolf_attack": 3, "wolf_hurt": 3, "wolf_death": 7}


def font(size: int, bold: bool = False):
    try:
        p = r"C:\Windows\Fonts\arialbd.ttf" if bold else r"C:\Windows\Fonts\arial.ttf"
        return ImageFont.truetype(p, size)
    except Exception:
        return ImageFont.load_default()


def frame_of(state: str, idx: int) -> Image.Image:
    im = Image.open(SPRITES / f"{state}.png").convert("RGBA")
    return im.crop((idx * FRAME, 0, (idx + 1) * FRAME, FRAME))


def cell(canvas: Image.Image, fr: Image.Image, x: int, y: int, size: int, tag: str, base_y: int, f_sm) -> None:
    """Composite one nearest-scaled frame with frame tag and foot-baseline guide."""
    dr = ImageDraw.Draw(canvas)
    dr.rectangle([x, y, x + size - 1, y + size - 1], outline=GRID, width=1)
    by = y + round(base_y * size / FRAME)
    dr.line([(x + 4, by), (x + size - 5, by)], fill=BASELINE, width=1)
    scaled = fr.resize((size, size), Image.Resampling.NEAREST)
    canvas.alpha_composite(scaled, (x, y))
    dr.text((x + 6, y + 4), tag, font=f_sm, fill=ACCENT)


def contact(state: str) -> None:
    """4x2 contact grid at 1/2 scale (same geometry as boar_idle_contact.png)."""
    size = 384
    canvas = Image.new("RGBA", (4 * size, 2 * size), BG)
    f_sm = font(18, True)
    for i in range(8):
        x = (i % 4) * size
        y = (i // 4) * size
        cell(canvas, frame_of(state, i), x, y, size, f"F{i}", FOOT, f_sm)
    path = OUT / f"{state}_contact.png"
    canvas.convert("RGB").save(path)
    print("WROTE", path, canvas.size)


def overview() -> None:
    """4 rows x 8 frames: idle baseline compared directly against the three new states."""
    size = 256
    label_w = 215
    pad = 14
    top = 88
    W = label_w + 8 * size + pad
    H = top + 4 * (size + pad) + 34
    canvas = Image.new("RGBA", (W, H), BG)
    dr = ImageDraw.Draw(canvas)
    f_big = font(28, True)
    f_row = font(18, True)
    f_sm = font(15, True)
    f_note = font(15)
    dr.text((pad, 18), "wolf three states overview  -  idle baseline vs attack / hurt / death", font=f_big, fill=TITLE)
    dr.text((pad, 52), "6144x768 sheets, 8x768px frames, 26-colour locked palette, native 1:1 pixels (nearest 1/3), foot baseline y=660",
            font=f_note, fill=SUB)
    for r, state in enumerate(STATES):
        y = top + r * (size + pad)
        dr.text((pad, y + 12), LABELS[state], font=f_row, fill=TITLE)
        dr.text((pad, y + 40), PARAMS[state], font=f_note, fill=SUB)
        for i in range(8):
            cell(canvas, frame_of(state, i), label_w + i * size, y, size, f"F{i}", FOOT, f_sm)
    path = OUT / "wolf_three_states_overview.png"
    canvas.convert("RGB").save(path)
    print("WROTE", path, canvas.size)


def game_scale() -> None:
    """Top: true 169px in-game scale; bottom: 4x zoom of idle F0 vs key poses."""
    pad = 14
    label_w = 140
    top = 82
    row_h = GAME_PX + 22
    zoom = GAME_PX * 4  # 676
    zoom_top = top + 4 * row_h + 44
    W = label_w + 8 * GAME_PX + pad
    H = zoom_top + 2 * (zoom + 32) + 20
    canvas = Image.new("RGBA", (W, H), BG)
    dr = ImageDraw.Draw(canvas)
    f_big = font(28, True)
    f_row = font(17, True)
    f_sm = font(14, True)
    f_note = font(15)
    dr.text((pad, 18), "wolf three states  -  in-game scale (169px) and 4x detail check", font=f_big, fill=TITLE)
    dr.text((pad, 52), "WOLF_SCALE = 0.22 -> 768 * 0.22 = 169px; baseline y = round(660 * 0.22) = 145px", font=f_note, fill=SUB)

    for r, state in enumerate(STATES):
        y = top + r * row_h
        dr.text((pad, y + 6), state.replace("wolf_", ""), font=f_row, fill=TITLE)
        dr.text((pad, y + 30), "%dpx" % GAME_PX, font=f_sm, fill=SUB)
        dr.line([(label_w, y + GAME_PX), (W - pad, y + GAME_PX)], fill=BASELINE, width=1)
        for i in range(8):
            cell(canvas, frame_of(state, i), label_w + i * GAME_PX, y, GAME_PX, f"F{i}", FOOT, f_sm)

    dr.text((pad, zoom_top - 34), "4x nearest-neighbour zoom  -  silhouette / collar / eye / fur-flow / facing check",
            font=f_row, fill=TITLE)
    col_w = (W - pad * 3) // 2
    for k, state in enumerate(STATES):
        cx = pad + (k % 2) * (col_w + pad)
        cy = zoom_top + (k // 2) * (zoom + 32)
        dr.text((cx, cy), SHORT[state], font=f_row, fill=TITLE)
        zoom_y = cy + 26
        cell(canvas, frame_of(state, KEY_FRAME[state]), cx, zoom_y, zoom, "", FOOT, font(18, True))

    path = OUT / "game_scale_wolf_three_states.png"
    canvas.convert("RGB").save(path)
    print("WROTE", path, canvas.size)


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    for state in ("wolf_attack", "wolf_hurt", "wolf_death"):
        contact(state)
    overview()
    game_scale()


if __name__ == "__main__":
    main()
