"""產生兩套二值點陣字集，供 PixelLabel 動態繪製奇幻標題。

- pixel_font_atlas：12px 小字級（優先用 Fusion Pixel / Ark Pixel，缺席時由 OFL Noto 降采樣）。
- pixel_title_atlas：24px 標題字級（OFL Noto Serif 粗體二值化，筆畫比 12px 完整）。

正式 Fusion Pixel / Ark Pixel 可自行由 tools/fetch_fonts.py 下載。
"""

from __future__ import annotations

import json
import re
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "assets" / "fonts"
OUT = ROOT / "assets" / "ui"
EXPORT = ROOT / "design" / "ui-export"

PIXEL_FONTS = [
    SRC / "FusionPixel-12px-proportional.ttf",
    SRC / "FusionPixel-12px-proportional.otf",
    SRC / "ArkPixel-12px-proportional.ttf",
    SRC / "ArkPixel-12px-proportional.otf",
]
FALLBACK_FONTS = [SRC / "NotoSerifTC-Variable.ttf", SRC / "NotoSansTC-Variable.ttf"]
TITLE_FONT = SRC / "NotoSerifTC-Variable.ttf"
COLS = 32
EXTRA = "水晶倖存者CRYSTAL SURVIVORS塔防倖存者章節開場第一幕巡獵現代森林巨角鹿王全數通關戰績獎勵卡片英雄裝備水晶樹設定劇情回顧序幕開始遊戲按空白繼續精華通關最佳波次已暫停返回遊戲"


def collect_chars() -> list[str]:
    chars: set[str] = set(EXTRA)
    for folder in (ROOT / "scripts", ROOT / "data"):
        for path in folder.rglob("*"):
            if path.suffix.lower() not in {".gd", ".json", ".md", ".tscn"}:
                continue
            try:
                text = path.read_text(encoding="utf-8")
            except UnicodeDecodeError:
                continue
            for ch in text:
                if ch.isspace() or ord(ch) < 32:
                    continue
                if ch in "()[]{}<>\"'`:=/\\,#&*|_+-~^%$@!?;。，、；：！？（）「」『』《》·—…":
                    chars.add(ch)
                elif 0x2E80 <= ord(ch) <= 0x9FFF or 0xFF00 <= ord(ch) <= 0xFFEF or ch.isascii():
                    chars.add(ch)
    return sorted(chars)


def pick_font() -> tuple[Path, bool]:
    for path in PIXEL_FONTS:
        if path.exists():
            return path, True
    for path in FALLBACK_FONTS:
        if path.exists():
            return path, False
    raise SystemExit("找不到可用字體，請先放置 Fusion Pixel / Ark Pixel / Noto Serif TC / Noto Sans TC")


def build_atlas(chars: list[str], font_path: Path, *, cell: int, hi: int,
                threshold: int, bold: bool, png: str, meta: str) -> dict[str, list[int]]:
    rows = (len(chars) + COLS - 1) // COLS
    atlas = Image.new("RGBA", (COLS * cell, rows * cell), (0, 0, 0, 0))
    draw = ImageDraw.Draw(atlas)
    font = ImageFont.truetype(str(font_path), hi)
    if bold:
        try:
            font.set_variation_by_name("Bold")
        except Exception:
            pass
    mapping: dict[str, list[int]] = {}
    # 用 3x 緩衝畫布＋固定視窗居中，避免 Noto Serif 粗體下緣／右緣超出 cell 被裁半截字。
    render = hi * 3
    center = render // 2
    win = max(hi + 8, int(round(hi * 1.45)))
    half = win // 2
    target = cell - 2
    for idx, ch in enumerate(chars):
        col, row = idx % COLS, idx // COLS
        ox, oy = col * cell, row * cell
        mask = Image.new("L", (render, render), 0)
        ImageDraw.Draw(mask).text((center, center), ch, font=font, fill=255, anchor="mm")
        crop = mask.crop((center - half, center - half, center - half + win, center - half + win))
        fitted = crop.resize((target, target), Image.Resampling.LANCZOS)
        small = Image.new("L", (cell, cell), 0)
        small.paste(fitted, (1, 1))
        pix = small.load()
        for y in range(cell):
            for x in range(cell):
                if pix[x, y] >= threshold:
                    draw.point((ox + x, oy + y), fill=(255, 255, 255, 255))
        mapping[ch] = [col, row]
    atlas.save(OUT / png, optimize=True)
    (OUT / meta).write_text(
        json.dumps({"cell": cell, "cols": COLS, "rows": rows, "glyphs": mapping},
                   ensure_ascii=False, indent=1), encoding="utf-8")
    return mapping


def preview(mapping: dict[str, list[int]], png: str, cell: int, scale: int,
            sample: str, out: str) -> None:
    atlas = Image.open(OUT / png)
    width = sum((7 if ch == " " else cell) * scale for ch in sample)
    image = Image.new("RGBA", (max(1, width + 8), cell * scale + 16), (9, 14, 19, 255))
    draw = ImageDraw.Draw(image)
    x = 4
    for ch in sample:
        if ch == " ":
            x += 7 * scale
            continue
        entry = mapping.get(ch)
        if entry is None:
            continue
        col, row = entry
        for y in range(cell):
            for px in range(cell):
                if atlas.getpixel((col * cell + px, row * cell + y))[3] > 0:
                    draw.rectangle([x + px * scale, 8 + y * scale,
                                    x + px * scale + scale - 1, 8 + y * scale + scale - 1],
                                   fill=(224, 198, 138, 255))
        x += cell * scale
    EXPORT.mkdir(parents=True, exist_ok=True)
    image.save(EXPORT / out)


def main() -> None:
    chars = collect_chars()
    font_path, native = pick_font()
    small = build_atlas(chars, font_path, cell=12, hi=12 if native else 20,
                        threshold=108 if native else 75, bold=not native,
                        png="pixel_font_atlas.png", meta="pixel_font_atlas.json")
    title_path = TITLE_FONT if TITLE_FONT.exists() else font_path
    big = build_atlas(chars, title_path, cell=24,
                      hi=24 if title_path == TITLE_FONT else (12 if native else 20),
                      threshold=120 if title_path == TITLE_FONT else 108,
                      bold=title_path != font_path or not native,
                      png="pixel_title_atlas.png", meta="pixel_title_atlas.json")
    preview(small, "pixel_font_atlas.png", 12, 4, "水晶倖存者 · 章節開場", "pixel_font_preview.png")
    preview(big, "pixel_title_atlas.png", 24, 2, "第一幕 · 巡獵", "pixel_title_preview.png")
    print(f"[PIXELFONT] small={font_path.name} native={native} chars={len(chars)}")
    print(f"[PIXELFONT] title={title_path.name} chars={len(chars)}")


if __name__ == "__main__":
    main()
