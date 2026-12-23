#!/usr/bin/env python3
"""把 35 个场景氛围特效拼成 7 行 x 5 列总览图，用于配色/画面抽检。"""
import json
from pathlib import Path
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
units = json.loads((ROOT / "data" / "ambient_units.json").read_text(encoding="utf-8"))["units"]
report = {r["id"]: r for r in json.loads((ROOT / "design" / "vfx-export" / "pixelfx-skills.json").read_text(encoding="utf-8"))}

CELL_W, CELL_H = 300, 150
TITLE_H = 22
COLS = 5
rows = 7
sheet = Image.new("RGB", (COLS * CELL_W, rows * (CELL_H + TITLE_H)), (16, 21, 27))
draw = ImageDraw.Draw(sheet)

for i, unit in enumerate(units):
    row, col = divmod(i, COLS)
    x, y = col * CELL_W, row * (CELL_H + TITLE_H)
    path = ROOT / "assets" / "fx" / "skills" / f"{unit['id']}.png"
    if path.exists():
        img = Image.open(path).convert("RGBA")
        w, h = report[unit["id"]]["frame_size"]
        # 取导出窗口的中心帧（与导出器峰值截帧一致，避免抽到空首帧）
        idx = min(report[unit["id"]]["frame_count"] - 1,
                  max(0, report[unit["id"]]["frame_count"] // 2))
        cols_n = img.width // w
        fx, fy = (idx % cols_n) * w, (idx // cols_n) * h
        frame = img.crop((fx, fy, fx + w, fy + h))
        scale = min((CELL_W - 8) / w, (CELL_H - 8) / h)
        frame = frame.resize((max(1, int(w * scale)), max(1, int(h * scale))), Image.NEAREST)
        sheet.paste(frame, (x + 4, y + TITLE_H + 4), frame)
    draw.text((x + 6, y + 5), f"{unit['slot']} / {unit['palette']}", fill=(200, 220, 235))

out = ROOT / "design" / "vfx-export" / "ambient_contact.png"
sheet.save(out)
print(f"saved {out}  {sheet.width}x{sheet.height}")
