#!/usr/bin/env python3
"""把 12 条技能线的 3 级特效拼成对比图（含真实 scale），用于人工抽检分级差异。"""
from pathlib import Path
from PIL import Image, ImageDraw
import json

ROOT = Path(__file__).resolve().parent.parent
catalog = json.loads((ROOT / "data" / "skills.json").read_text(encoding="utf-8"))
report = {r["id"]: r for r in json.loads(
    (ROOT / "design" / "vfx-export" / "pixelfx-skills.json").read_text(encoding="utf-8")
)}

cell_w, cell_h, cols = 300, 190, 3
lines = catalog["progressions"]
rows = len(lines)
sheet = Image.new("RGB", (cols * cell_w, rows * cell_h), (14, 16, 22))
draw = ImageDraw.Draw(sheet)

for row, line in enumerate(lines):
    base = None
    for col, tier in enumerate(line["tiers"]):
        tid = tier["id"]
        path = ROOT / "assets" / "fx" / "skills" / f"{tid}.png"
        if not path.exists():
            continue
        img = Image.open(path).convert("RGBA")
        w, h = report[tid]["frame_size"]
        count = report[tid]["frame_count"]
        best, best_score = None, -1
        for idx in range(count):
            cand = img.crop((idx * w, 0, (idx + 1) * w, h))
            score = sum(cand.getchannel("A").getdata())
            if score > best_score:
                best, best_score = cand, score
        # 以最大 level(1.62x) 为容纳基准，让 1→3 级的体积差在图上真实可见
        fit = min((cell_w - 30) / w, (cell_h - 58) / h) / 1.62
        disp = fit * float(tier["scale"])
        fw, fh = max(1, int(w * disp)), max(1, int(h * disp))
        frame = best.resize((fw, fh), Image.Resampling.NEAREST)
        x = col * cell_w + (cell_w - fw) // 2
        y = row * cell_h + 8 + (cell_h - 58 - fh) // 2
        bg = Image.new("RGBA", frame.size, (23, 27, 35, 255))
        bg.alpha_composite(frame)
        sheet.paste(bg.convert("RGB"), (x, y))
        draw.rectangle(
            (col * cell_w + 2, row * cell_h + 2, (col + 1) * cell_w - 2, (row + 1) * cell_h - 2),
            outline=(48, 56, 72),
        )
        draw.text(
            (col * cell_w + 8, row * cell_h + cell_h - 44),
            f"Lv.{tier['tier']} {tier['name']}  x{tier['count']} / {tier['scale']:.2f}",
            fill=(224, 232, 244),
        )
        draw.text(
            (col * cell_w + 8, row * cell_h + cell_h - 24),
            f"{line['name']}  ·  {tier['palette']}",
            fill=(120, 190, 214),
        )

out = ROOT / "design" / "vfx-export" / "tiers_contact.png"
sheet.save(out)
print(out)
