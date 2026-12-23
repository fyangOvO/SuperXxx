#!/usr/bin/env python3
"""把 assets/fx/skills 的首帧拼成 8x8 _contact sheet，用于人工抽检。"""
from pathlib import Path
from PIL import Image, ImageDraw
import json

ROOT = Path(__file__).resolve().parent.parent
catalog = json.loads((ROOT / "data" / "skills.json").read_text(encoding="utf-8"))
out = ROOT / "design" / "vfx-export" / "skills_contact.png"
out.parent.mkdir(parents=True, exist_ok=True)

cell_w, cell_h, cols = 190, 140, 8
skills = catalog["skills"]
rows = (len(skills) + cols - 1) // cols
sheet = Image.new("RGB", (cols * cell_w, rows * cell_h), (18, 20, 26))
draw = ImageDraw.Draw(sheet)
report_path = ROOT / "design" / "vfx-export" / "pixelfx-skills.json"
report = {r["id"]: r for r in json.loads(report_path.read_text(encoding="utf-8"))}

for i, skill in enumerate(skills):
    path = ROOT / "assets" / "fx" / "skills" / f"{skill['id']}.png"
    if not path.exists():
        continue
    img = Image.open(path).convert("RGBA")
    # 用导出报告里的 frame_size 取「最亮的一帧」，首帧往往还没起效
    w, h = report[skill["id"]]["frame_size"]
    count = report[skill["id"]]["frame_count"]
    best, best_score = None, -1
    for idx in range(count):
        candidate = img.crop((idx * w, 0, (idx + 1) * w, h))
        score = sum(candidate.getchannel("A").getdata())
        if score > best_score:
            best, best_score = candidate, score
    frame = best
    scale = min((cell_w - 12) / w, (cell_h - 30) / h)
    frame = frame.resize((max(1, int(w * scale)), max(1, int(h * scale))), Image.Resampling.NEAREST)
    x = (i % cols) * cell_w + (cell_w - frame.width) // 2
    y = (i // cols) * cell_h + 4
    bg = Image.new("RGBA", frame.size, (24, 28, 36, 255))
    bg.alpha_composite(frame)
    sheet.paste(bg.convert("RGB"), (x, y))
    draw.text(((i % cols) * cell_w + 5, (i // cols) * cell_h + cell_h - 20), skill["id"], fill=(220, 224, 235))

sheet.save(out)
print(out)
