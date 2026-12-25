"""H0 vs H2 A/B/C 2× 放大＿實機對比合成。

依 scripts/hero_rig.gd 真實參數縮放：
  TARGET_HEIGHT = 64.0, HIRES_CONTENT_PX = 456.0, HIRES_BASELINE_Y = 518.0
  4096×576 表每幀 512×576 → 螢幕縮放 s = 64 / 456 ≈ 0.14035 → 約 72×81 px。
背景取專案實機截圖 design/desktop-acceptance/03_wave_combat.png 的地形區塊。
"""

from __future__ import annotations

from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

ROOT = Path("D:/超級混亂")
HERE = ROOT / "design/heroes/modern_corp/data_reaper"
CAND = HERE / "candidates_rdflow"
BG = ROOT / "design/desktop-acceptance/03_wave_combat.png"

SCALE = 64.0 / 456.0          # HeroRig.TARGET_HEIGHT / HIRES_CONTENT_PX
BASELINE = 518.0              # HeroRig.HIRES_BASELINE_Y
FRAME_W, FRAME_H = 512, 576

HEROES = [
    ("H0 現役猴王 (128px 原生)", None),
    ("A 標準外骨骼 (64→2×128)", CAND / "A_exosuit/a-lone-corporate-data-hunter-stands-upright-in-t-1002-x8.png"),
    ("B 連帽清道夫 (64→2×128)", CAND / "B_hooded_cleaner/a-lone-corporate-cleaner-stands-upright-in-the-c-2000-x8.png"),
    ("C 重武裝保全 (64→2×128)", CAND / "C_heavy_security/a-lone-corporate-security-hunter-stands-in-a-wid-3002-x8.png"),
]


def to_game_frame(path: Path | None) -> Image.Image:
    """回傳與 HeroRig 相同的 512×576 單幀（RGBA，腳底對齊基線 518）。"""
    if path is None:
        return Image.open(ROOT / "assets/sprites/hero_walk_S.png").convert("RGBA").crop((0, 0, FRAME_W, FRAME_H))
    im = Image.open(path).convert("RGBA")
    # -x8 預覽為 512×512；還原成 64×64 原生再 8× NEAREST 回到 512×512，確保與 4× 的 H0 同畫布
    native = im.resize((64, 64), Image.NEAREST)
    big = native.resize((512, 512), Image.NEAREST)
    bbox = big.getchannel("A").getbbox()
    bottom = bbox[3] if bbox else 512
    frame = Image.new("RGBA", (FRAME_W, FRAME_H), (0, 0, 0, 0))
    frame.alpha_composite(big, (0, int(BASELINE - bottom)))
    return frame


def font(size: int):
    try:
        return ImageFont.truetype("C:/Windows/Fonts/msyh.ttc", size)
    except OSError:
        return ImageFont.load_default()


def main() -> None:
    f_lbl = font(16)
    terrain = Image.open(BG).convert("RGB").crop((60, 230, 420, 550))  # 360×320 實機地形（無其他角色／UI）
    pw, ph = terrain.size
    zoom = 3  # 細節行：實機尺寸的 3×
    in_game_w, in_game_h = round(FRAME_W * SCALE), round(FRAME_H * SCALE)  # 72×81
    pad, hdr = 12, 32
    W = pad + len(HEROES) * (pw + pad)
    H = pad + hdr + ph + pad + hdr + in_game_h * zoom + pad
    out = Image.new("RGB", (W, H), (15, 22, 30))
    dr = ImageDraw.Draw(out)

    for i, (label, path) in enumerate(HEROES):
        x0 = pad + i * (pw + pad)
        dr.text((x0 + 4, pad + 6), label, fill=(165, 215, 216), font=f_lbl)
        panel = terrain.copy()
        frame = to_game_frame(path)
        small = frame.resize((in_game_w, in_game_h), Image.NEAREST)
        # 置中偏下，腳底落在 y = 250
        px, py = (pw - in_game_w) // 2, 250 - in_game_h
        panel_rgba = panel.convert("RGBA")
        panel_rgba.alpha_composite(small, (px, py))
        out.paste(panel_rgba.convert("RGB"), (x0, pad + hdr))

        # 細節行：把同一實機縮放結果再放大 3× 供目視像素密度檢視
        y2 = pad + hdr + ph + pad + hdr
        dr.text((x0 + 4, y2 - 26), "3× 細節放大（同一實機縮放）", fill=(165, 215, 216), font=f_lbl)
        big = small.resize((in_game_w * zoom, in_game_h * zoom), Image.NEAREST)
        bg = Image.new("RGBA", big.size, (23, 33, 43, 255))
        d = ImageDraw.Draw(bg)
        for y in range(0, big.height, 16):
            for x in range(0, big.width, 16):
                if ((x // 16) + (y // 16)) % 2 == 0:
                    d.rectangle([x, y, x + 15, y + 15], fill=(32, 45, 57, 255))
        bg.alpha_composite(big)
        out.paste(bg.convert("RGB"), (x0 + (pw - big.width) // 2, y2))

    dst = CAND / "H0_vs_H2_ABC_ingame_compare.png"
    out.save(dst)
    print(f"in-game scale = {in_game_w}x{in_game_h} px (s={SCALE:.5f}) -> {dst}")


if __name__ == "__main__":
    main()
