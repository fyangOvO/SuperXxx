"""H2 資料獵手 (modern_corp / Data Reaper) — RD Flow 64 方向候選生成。

用法：
  "D:/ui工具/Retro-Diffusionrd-flow-64/.venv/Scripts/python.exe" run_candidates.py

遵循 PROMPTING.md：120–200 詞英文提案式描述、不使用 pixel art / sprite / 64x64 等詞、
transparent sprite 預設（不加 --opaque）、鎖定專案全域色票 + H2 訊號冷青白。
"""

from __future__ import annotations

import subprocess
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

TOOL = Path("D:/ui工具/Retro-Diffusionrd-flow-64")
HERE = Path(__file__).resolve().parent
OUT = HERE / "candidates_rdflow"

# 全域色票（art-direction.md）+ H2 辨識色（訊號冷青白）
PALETTE = ",".join([
    "#17212B",  # 夜幕藍灰
    "#24333F",  # 深藏青
    "#34434B",  # 石板藍
    "#52624E",  # 苔蘚綠
    "#4D8280",  # 冷青
    "#A5D7D8",  # 水晶冰藍
    "#9CE8EC",  # H2 訊號冷青白
    "#B79A60",  # 舊金
    "#A9654E",  # 英雄暖棕紅
    "#8FA3A8",  # 中灰
    "#D8E2E4",  # 白灰
])

DIRECTIONS = [
    {
        "id": "A_exosuit",
        "label": "A 標準設定・企業外骨骼 + 資料刃 + 伴飛無人機",
        "seed": 1000,
        "caption": (
            "A lone corporate data hunter stands upright in the centre of the frame, a slim figure in a "
            "white and pale grey corporate exosuit. Short dark hair is cut in a sharp bob, and a narrow "
            "glowing cyan terminal band wraps around the collar. A thin cold-cyan visor covers the eyes. "
            "The tailored jacket has dark navy seams and a slate-blue chest harness, while a single angular "
            "silver cybernetic right arm replaces the natural forearm. Dark navy trousers and short boots "
            "reach the ground. In the right hand a short flat data-slice blade with a pale cyan edge points "
            "down and slightly forward. A small dark grey diamond drone hovers above the left shoulder with "
            "one ice-blue sensor dot. The figure stands calmly facing forward, one foot slightly ahead. The "
            "view is a front three-quarter full-body angle, centred, filling about two-thirds of the frame. "
            "The whole subject is visible with a clear margin on every side and nothing cut off. The "
            "background is transparent. A dark blue-grey outline, flat two-tone shading, cool upper-left "
            "light, and a limited palette of white, pale grey, slate blue, deep navy and cold cyan."
        ),
    },
    {
        "id": "B_hooded_cleaner",
        "label": "B 低調滲透・連帽風衣 + 半面面罩（清道夫）",
        "seed": 2000,
        "caption": (
            "A lone corporate cleaner stands upright in the centre of the frame, wearing a long pale grey "
            "and off-white hooded coat with a high collar. The hood shadows the upper face and a narrow "
            "cold-cyan visor glows across the eyes. A cyan terminal strip sits at the throat above a dark "
            "navy chest strap. The coat has square slate-blue shoulder pads and a "
            "belt with a compact grey tool pouch on the left hip. One arm is a sleek angular silver-grey "
            "cybernetic prosthesis with thin cyan seam lines; the other hand is gloved in dark navy. In the "
            "cybernetic hand a short flat data blade with a bright ice-blue edge hangs downward at the side. "
            "A small dark grey diamond drone hovers near the right shoulder with one pale blue sensor light. "
            "The figure stands in a relaxed forward-facing pose, feet apart. The view is a front "
            "three-quarter full-body angle, centred, filling about two-thirds of the frame. The whole "
            "subject is visible with a clear margin on every side and nothing cut off. The background is "
            "transparent. A dark blue-grey outline, flat two-tone shading, cool upper-left light, and a "
            "limited palette of off-white, pale grey, slate blue, deep navy and cold cyan."
        ),
    },
    {
        "id": "C_heavy_security",
        "label": "C 重武裝・保全機甲 + 資料大刃（獵手）",
        "seed": 3000,
        "caption": (
            "A lone corporate security hunter stands in a wide steady stance at the centre of the frame, "
            "in a bulky white-grey armoured exosuit with broad shoulder plates. A dark helmet with a "
            "cold-cyan visor covers the head, with a bright cyan collar terminal beneath the chin. The chest "
            "has a slate-blue panel with a dark seam and a small ice-blue status square. The left arm is a "
            "thick articulated silver cybernetic limb "
            "with dark joints; the right arm is clad in white-grey plating. A long flat data cleaver blade "
            "in the right hand has a straight edge marked by a pale cyan line, resting diagonally across "
            "the front of the body. A compact dark grey drone with one ice-blue sensor sits above the left "
            "shoulder. Sturdy dark navy greaves and heavy boots anchor the figure. The figure faces forward "
            "with shoulders squared. The view is a front three-quarter full-body angle, centred, filling "
            "roughly two-thirds of the frame. The whole subject is visible with a clear margin on every "
            "side and nothing cut off. The background is transparent. A dark blue-grey outline, flat "
            "two-tone shading, cool upper-left light, and a limited palette of white, pale grey, slate blue, "
            "deep navy and cold cyan."
        ),
    },
]


def run_direction(d: dict) -> list[Path]:
    out_dir = OUT / d["id"]
    out_dir.mkdir(parents=True, exist_ok=True)
    cmd = [
        str(TOOL / ".venv" / "Scripts" / "python.exe"),
        str(TOOL / "generate.py"),
        d["caption"],
        "--n", "4",
        "--seed", str(d["seed"]),
        "--palette", PALETTE,
        "--scale", "8",
        "--out", str(out_dir),
    ]
    print(f"\n=== {d['label']} (seed {d['seed']}) ===", flush=True)
    print(f"words={len(d['caption'].split())}", flush=True)
    res = subprocess.run(cmd, cwd=str(TOOL), capture_output=True, text=True, encoding="utf-8", errors="replace")
    print(res.stdout.strip(), flush=True)
    if res.returncode != 0:
        print(res.stderr.strip(), file=sys.stderr, flush=True)
        raise RuntimeError(f"generate.py failed for {d['id']}")
    return sorted(out_dir.glob("*-x8.png"))


def checkerboard(size: int, cell: int = 16) -> Image.Image:
    im = Image.new("RGBA", (size, size), (23, 33, 43, 255))
    dr = ImageDraw.Draw(im)
    for y in range(0, size, cell):
        for x in range(0, size, cell):
            if ((x // cell) + (y // cell)) % 2 == 0:
                dr.rectangle([x, y, x + cell - 1, y + cell - 1], fill=(32, 45, 57, 255))
    return im


def contact_sheet(groups: dict[str, list[Path]], cell: int, out_path: Path) -> None:
    cols = max(len(v) for v in groups.values())
    rows = len(groups)
    header = 34
    pad = 12
    w = pad + cols * (cell + pad)
    h = pad + rows * (header + cell + pad)
    sheet = Image.new("RGB", (w, h), (15, 22, 30))
    dr = ImageDraw.Draw(sheet)
    try:
        font = ImageFont.truetype("C:/Windows/Fonts/msyh.ttc", 15)
    except OSError:
        font = ImageFont.load_default()
    for r, (label, paths) in enumerate(groups.items()):
        y0 = pad + r * (header + cell + pad)
        dr.text((pad, y0 + 6), label, fill=(165, 215, 216), font=font)
        for c, p in enumerate(paths[:cols]):
            x0 = pad + c * (cell + pad)
            y = y0 + header
            im = Image.open(p).convert("RGBA").resize((cell, cell), Image.NEAREST)
            bg = checkerboard(cell).copy()
            bg.alpha_composite(im)
            sheet.paste(bg.convert("RGB"), (x0, y))
            dr.text((x0 + 4, y + 4), p.stem.split("-")[-1], fill=(255, 255, 255), font=font)
    sheet.save(out_path)
    print(f"contact sheet -> {out_path}", flush=True)


def main() -> None:
    groups: dict[str, list[Path]] = {}
    for d in DIRECTIONS:
        groups[f"{d['label']}  |  {len(d['caption'].split())} words"] = run_direction(d)
    contact_sheet(groups, 256, OUT / "H2_directions_overview.png")
    for d in DIRECTIONS:
        paths = groups[f"{d['label']}  |  {len(d['caption'].split())} words"]
        contact_sheet({d["label"]: paths}, 512, OUT / f"contact_{d['id']}.png")
    (OUT / "prompts.md").write_text(
        "# H2 資料獵手 RD Flow 64 候選提示詞\n\n"
        f"Palette locked: `{PALETTE}`\n\n"
        + "\n\n".join(f"## {d['id']} — {d['label']} (seed {d['seed']}, {len(d['caption'].split())} words)\n\n{d['caption']}" for d in DIRECTIONS)
        + "\n",
        encoding="utf-8",
    )


if __name__ == "__main__":
    main()
