"""从已抠好的人物 PNG 生成两种不同风格的变体（保留透明底）。

风格 A  pixel  : 硬边点阵像素立绘（限色 16 色 + 1px 深色描边 + 最近邻放大）
风格 B  neon   : 冷光剪影（深蓝灰剪影 + 冰蓝内轮廓光 + 旧金外描边 + 外发光 + 保留青色魔法高光）

用法: python tools/make_cutout_styles.py [src.png] [out_prefix]
默认处理 assets/ui/hero_portrait_cutout.png，输出到 assets/ui/hero_portrait_cutout_pixel.png / _neon.png
"""
from __future__ import annotations

import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageFilter
from collections import deque

ROOT = Path(__file__).resolve().parents[1]
UI = ROOT / "assets" / "ui"
EXPORT = ROOT / "design" / "ui-export"

# 主题色（深蓝灰 / 冷青绿 / 旧金）
OUTLINE = (10, 17, 28)
NAVY = np.array([13, 27, 46], dtype=np.float32) / 255.0
ICE = np.array([168, 240, 255], dtype=np.float32) / 255.0
ICE_HOT = np.array([232, 252, 255], dtype=np.float32) / 255.0
GOLD = np.array([230, 180, 90], dtype=np.float32) / 255.0



def _maxf(mask: np.ndarray, r: int) -> np.ndarray:
    return np.asarray(Image.fromarray((mask.astype(np.uint8) * 255)).filter(ImageFilter.MaxFilter(2 * r + 1))) > 127


def _minf(mask: np.ndarray, r: int) -> np.ndarray:
    return np.asarray(Image.fromarray((mask.astype(np.uint8) * 255)).filter(ImageFilter.MinFilter(2 * r + 1))) > 127


def _blur(f: np.ndarray, sigma: float) -> np.ndarray:
    return np.asarray(Image.fromarray(np.clip(f * 255, 0, 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(sigma)), dtype=np.float32) / 255.0

def bleed_rgb(rgb: np.ndarray, alpha: np.ndarray, passes: int = 12) -> np.ndarray:
    """把不透明像素颜色向透明区扩散，避免缩放时出现黑边。"""
    rgb = rgb.copy()
    known = alpha > 16
    for _ in range(passes):
        acc = np.zeros_like(rgb)
        cnt = np.zeros(alpha.shape, dtype=np.float32)
        for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            shifted = np.roll(np.roll(rgb, dy, 0), dx, 1)
            k = np.roll(np.roll(known, dy, 0), dx, 1)
            acc += shifted * k[..., None]
            cnt += k
        fill = (~known) & (cnt > 0)
        rgb[fill] = acc[fill] / cnt[fill][:, None]
        known = known | fill
    return rgb


def clean_small(mask: np.ndarray, min_area: int) -> np.ndarray:
    h, w = mask.shape
    seen = np.zeros_like(mask, dtype=bool)
    keep = np.zeros_like(mask, dtype=bool)
    for y in range(h):
        for x in range(w):
            if mask[y, x] and not seen[y, x]:
                q = deque([(y, x)])
                seen[y, x] = True
                comp = []
                while q:
                    cy, cx = q.popleft()
                    comp.append((cy, cx))
                    for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                        ny, nx = cy + dy, cx + dx
                        if 0 <= ny < h and 0 <= nx < w and mask[ny, nx] and not seen[ny, nx]:
                            seen[ny, nx] = True
                            q.append((ny, nx))
                if len(comp) >= min_area:
                    for cy, cx in comp:
                        keep[cy, cx] = True
    return keep


def repair_full_body_mask(img: Image.Image) -> Image.Image:
    """修正全身立繪（hero_promo）小腿處的自動去背缺口。

    原圖中能量光帶橫跨褲管，去背時被誤判為透明，導致小腿與大腿分離。
    依上下褲管邊界內插補回褲管，保留一道橫跨的青色光帶，並補 1px 深色外描邊。
    只填補原本 alpha<128 的像素，可重複執行。
    """
    arr = np.array(img, dtype=np.uint8)
    h, w = arr.shape[:2]
    if w < 820 or h < 1200:
        return img
    changed = 0
    for y in range(1072, 1182):
        left = int(round(683.0 + (y - 1070) * (733.0 - 683.0) / 120.0))
        right = int(round(786.0 + (y - 1070) * (808.0 - 786.0) / 120.0))
        for x in range(left, right + 1):
            if arr[y, x, 3] >= 128:
                continue
            t = (x - left) / max(float(right - left), 1.0)
            # 褲管深藍灰底色：左暗右亮，維持左上冷光
            r = 20.0 + 16.0 * t
            g = 36.0 + 22.0 * t
            b = 86.0 + 34.0 * t
            # 橫跨缺口的光帶（由左下往右上），與原圖能量走向一致
            band = (1160.0 - 0.54 * (x - 645.0)) - y
            if -2.2 <= band <= 2.2:
                r, g, b = 196.0, 246.0, 255.0
            elif -6.5 <= band <= 6.5:
                r, g, b = 78.0, 176.0, 228.0
            elif -13.0 <= band <= 13.0:
                r = r * 0.55 + 34.0
                g = g * 0.55 + 96.0
                b = b * 0.55 + 150.0
            # 邊緣 1px 深色描邊
            if x <= left or x >= right:
                r, g, b = float(OUTLINE[0]), float(OUTLINE[1]), float(OUTLINE[2])
            arr[y, x, 0] = int(max(0, min(255, r)))
            arr[y, x, 1] = int(max(0, min(255, g)))
            arr[y, x, 2] = int(max(0, min(255, b)))
            arr[y, x, 3] = 255
            changed += 1
    if changed > 0:
        print(f"repair_full_body_mask: filled {changed} px")
    return Image.fromarray(arr, "RGBA")


# ---------------------------------------------------------------- 风格 A ----
def style_pixel(img: Image.Image, grid: int = 3, colors: int = 22) -> Image.Image:
    w, h = img.size
    arr = np.asarray(img, dtype=np.float32) / 255.0
    rgb = bleed_rgb(arr[..., :3], arr[..., 3] * 255.0)
    sw, sh = w // grid, h // grid

    # 彩色通道用 LANCZOS 缩小，alpha 用 BOX 再阈值化 → 硬边
    rgb_img = Image.fromarray((rgb * 255).astype(np.uint8)).resize((sw, sh), Image.LANCZOS)
    a_img = Image.fromarray((arr[..., 3] * 255).astype(np.uint8)).resize((sw, sh), Image.BOX)
    a_small = np.asarray(a_img, dtype=np.float32)

    # 提饱和 + 微对比：先处理再限色，避免 16 色把肤色压灰
    rgb_f = np.asarray(rgb_img, dtype=np.float32)
    mean = rgb_f.mean(axis=2, keepdims=True)
    rgb_f = mean + (rgb_f - mean) * 1.42
    rgb_f = np.clip((rgb_f - 128.0) * 1.08 + 132.0, 0, 255)
    rgb_img = Image.fromarray(rgb_f.astype(np.uint8))

    # 限色（中值切分、无抖动）
    q = rgb_img.quantize(colors=colors, method=Image.MEDIANCUT, dither=Image.NONE)
    q_rgb = np.asarray(q.convert("RGB"), dtype=np.float32)

    mask = clean_small(a_small > 120, 4)
    out = np.zeros((sh, sw, 4), dtype=np.float32)
    out[..., :3] = q_rgb / 255.0
    out[..., 3] = mask.astype(np.float32)

    # 1px 深色描边（外扩一圈，形成清晰剪影）
    dil = _maxf(mask, 1)
    ring = dil & ~mask
    out[ring, :3] = np.array(OUTLINE, dtype=np.float32) / 255.0
    out[ring, 3] = 1.0

    # 最近邻放大回原尺寸（832x1248），保持硬像素块且尺寸不偏移
    oy = (np.arange(h) * sh // h)
    ox = (np.arange(w) * sw // w)
    up = out[oy][:, ox]
    return Image.fromarray((up * 255).astype(np.uint8), "RGBA")


# ---------------------------------------------------------------- 风格 B ----
def style_neon(img: Image.Image) -> Image.Image:
    arr = np.asarray(img, dtype=np.float32) / 255.0
    rgb = bleed_rgb(arr[..., :3], arr[..., 3] * 255.0)
    a = arr[..., 3].copy()
    mask = a > 0.35

    lum = 0.299 * rgb[..., 0] + 0.587 * rgb[..., 1] + 0.114 * rgb[..., 2]

    # 剪影主体：压暗并推向深蓝灰，保留少量形体信息
    dark = rgb * 0.24 + NAVY * 0.52
    dark *= 0.55 + 0.45 * lum[..., None]

    # 保留青色魔法高光（手部能量、环绕光带）
    cyan = np.clip(rgb[..., 2] - rgb[..., 0], 0, 1)
    hot = np.clip((lum - 0.50) / 0.30, 0, 1) * np.clip((cyan - 0.05) / 0.25, 0, 1)
    hot = np.clip(hot * 1.5, 0, 1) * mask
    emissive = np.clip(rgb * 1.25 + 0.08, 0, 1)
    body = dark * (1 - hot[..., None]) + emissive * hot[..., None]

    # 冰蓝内轮廓光（沿剪影内缘 3px），上亮下略暗
    er = _minf(mask, 3)
    rim = mask & ~er
    rim_soft = _blur(rim.astype(np.float32), 0.8)
    rim_soft = np.clip(rim_soft * 1.6, 0, 1) * a
    ys = np.linspace(0, 1, arr.shape[0])[:, None]
    rim_col = ICE[None, None, :] * (1 - ys[..., None] * 0.35) + ICE_HOT[None, None, :] * (ys[..., None] * 0.35)
    body = body * (1 - rim_soft[..., None] * 0.92) + rim_col * rim_soft[..., None] * 0.92

    # 旧金外描边（外扩 2px）
    dil2 = _maxf(mask, 2)
    gold_ring = dil2 & ~mask
    gold_a = _blur(gold_ring.astype(np.float32), 0.6)
    gold_a = np.clip(gold_a * 1.5, 0, 1)

    # 外发光（金色光晕 + 少量冰蓝）
    halo = _maxf(mask, 6).astype(np.float32)
    halo = _blur(halo, 9.0)
    halo = np.clip(halo * 1.15, 0, 1) * 0.42
    glow_col = GOLD[None, None, :] * 0.55 + ICE[None, None, :] * 0.45

    # 自底向上合成
    out = np.zeros_like(body)
    out_a = np.zeros(mask.shape, dtype=np.float32)
    # 1) 光晕
    out = glow_col * halo[..., None]
    out_a = halo
    # 2) 金色描边
    out = out * (1 - gold_a[..., None]) + GOLD[None, None, :] * gold_a[..., None]
    out_a = out_a * (1 - gold_a) + gold_a
    # 3) 剪影主体
    out = out * (1 - a[..., None]) + body * a[..., None]
    out_a = out_a * (1 - a) + a

    rgba = np.concatenate([np.clip(out, 0, 1), np.clip(out_a, 0, 1)[..., None]], axis=-1)
    return Image.fromarray((rgba * 255).astype(np.uint8), "RGBA")


def build_compare(items: list[tuple[str, Image.Image]], out_path: Path) -> None:
    """深色板对比图：原版 / 像素立绘 / 冷光剪影。"""
    from PIL import ImageDraw, ImageFont

    panel_h = 720
    pad = 26
    cells = []
    for label, im in items:
        scale = panel_h / im.height
        cells.append((label, im.resize((int(im.width * scale), panel_h), Image.LANCZOS)))

    head = 76
    foot = 20
    W = pad + sum(c.width + pad for _, c in cells)
    H = head + panel_h + foot
    sheet = Image.new("RGB", (W, H), (16, 23, 35))
    d = ImageDraw.Draw(sheet)
    try:
        font = ImageFont.truetype("C:/Windows/Fonts/msyhbd.ttc", 30)
    except Exception:
        font = ImageFont.load_default()

    x = pad
    for label, c in cells:
        # 卡片底：深石板 + 细边框
        d.rectangle([x - 4, head - 4, x + c.width + 4, head + panel_h + 4], outline=(58, 82, 104), width=2)
        # 棋盘格提示透明底
        for yy in range(head, head + panel_h, 24):
            for xx in range(x, x + c.width, 24):
                if ((xx - x) // 24 + (yy - head) // 24) % 2 == 0:
                    d.rectangle([xx, yy, min(xx + 23, x + c.width - 1), min(yy + 23, head + panel_h - 1)], fill=(21, 30, 44))
        sheet.paste(c, (x, head), c)
        d.text((x + 4, 16), label, font=font, fill=(232, 196, 122))
        x += c.width + pad
    out_path.parent.mkdir(parents=True, exist_ok=True)
    sheet.save(out_path)


def main() -> None:
    src = Path(sys.argv[1]) if len(sys.argv) > 1 else UI / "hero_portrait_cutout.png"
    if not src.is_absolute():
        src = ROOT / src
    prefix = sys.argv[2] if len(sys.argv) > 2 else "hero_portrait_cutout"
    img = Image.open(src).convert("RGBA")
    if prefix == "hero_promo_cutout":
        fixed = repair_full_body_mask(img)
        if fixed is not img:
            fixed.save(src)
            img = fixed

    pixel = style_pixel(img)
    neon = style_neon(img)

    p_out = UI / f"{prefix}_pixel.png"
    n_out = UI / f"{prefix}_neon.png"
    pixel.save(p_out)
    neon.save(n_out)

    build_compare(
        [("原版 · 写实厚涂", img), ("风格 A · 像素立绘（硬边限色）", pixel), ("风格 B · 冷光剪影（冰蓝+旧金）", neon)],
        EXPORT / f"{prefix}_styles_compare.png",
    )
    print("saved", p_out, pixel.size)
    print("saved", n_out, neon.size)
    print("saved", EXPORT / f"{prefix}_styles_compare.png")


if __name__ == "__main__":
    main()
