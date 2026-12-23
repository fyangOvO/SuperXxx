#!/usr/bin/env python3
"""把 7 主题的代表槽位拼成对比图：每主题一行，观察不同主题配色差异。"""
from pathlib import Path
from PIL import Image, ImageDraw
import json

ROOT = Path(__file__).resolve().parent.parent
units = json.loads((ROOT / "data" / "theme_units.json").read_text(encoding="utf-8"))["units"]
report = {r["id"]: r for r in json.loads(
    (ROOT / "design" / "vfx-export" / "pixelfx-skills.json").read_text(encoding="utf-8")
)}
slots = ["mob_bolt", "boss_bolt", "crystal_aura", "tower_attack", "soldier_attack", "soldier_elite"]
cell_w, cell_h = 200, 110
sheet = Image.new("RGB", (len(slots) * cell_w, 7 * cell_h), (14, 16, 22))
draw = ImageDraw.Draw(sheet)

for row, theme in enumerate(["modern_forest", "ember_candle", "void_cult", "sunfire_host", "frost_ice", "blood_moon", "venom_forest"]):
    for col, slot in enumerate(slots):
        tid = f"unit_{theme}_{slot}"
        path = ROOT / "assets" / "fx" / "skills" / f"{tid}.png"
        if not path.exists():
            continue
        img = Image.open(path).convert("RGBA")
        if tid not in report:
            continue
        w, h = report[tid]["frame_size"]
        count = report[tid]["frame_count"]
        best, best_score = None, -1
        for idx in range(count):
            cand = img.crop((idx * w, 0, (idx + 1) * w, h))
            score = sum(cand.getchannel("A").getdata())
            if score > best_score:
                best, best_score = cand, score
        scale = min((cell_w - 16) / w, (cell_h - 26) / h)
        fw, fh = max(1, int(w * scale)), max(1, int(h * scale))
        frame = best.resize((fw, fh), Image.Resampling.NEAREST)
        x = col * cell_w + (cell_w - fw) // 2
        y = row * cell_h + 4
        bg = Image.new("RGBA", frame.size, (23, 27, 35, 255))
        bg.alpha_composite(frame)
        sheet.paste(bg.convert("RGB"), (x, y))
        draw.text((col * cell_w + 5, row * cell_h + cell_h - 18), slot, fill=(200, 214, 230))

out = ROOT / "design" / "vfx-export" / "theme_units_contact.png"
sheet.save(out)
print(out)
