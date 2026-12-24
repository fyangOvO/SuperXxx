"""Recolour pixel-grove iso sprites to the project's cold, desaturated forest palette."""
from __future__ import annotations

import numpy as np
from PIL import Image

INK = np.array([23, 33, 43], dtype=np.float32)      # #17212B  project ink
TINT = np.array([36, 54, 68], dtype=np.float32)     # slate-blue cool cast


def recolor(im: Image.Image, sat: float = 0.50, val: float = 0.82,
            tint_a: float = 0.16, ink_thresh: float = 42.0,
            warm_keep: float = 0.55, tint=(36, 54, 68),
            grade=None, target_lum: float | None = None) -> Image.Image:
    """Desaturate, darken, cool-tint and pull near-black outlines to project ink.

    warm_keep: 0..1 desaturation strength applied to warm (red/orange) pixels;
    1.0 = same desaturation as everything else, lower = keeps more punch
    (used for fire/glow so it still reads at gameplay zoom).
    """
    a = np.array(im.convert("RGBA")).astype(np.float32)
    rgb = a[..., :3]
    alpha = a[..., 3]
    lum = rgb @ np.array([0.299, 0.587, 0.114], dtype=np.float32)
    mx = rgb.max(-1, keepdims=True)
    mn = rgb.min(-1, keepdims=True)
    s0 = (mx - mn) / np.maximum(mx, 1.0)

    # warm pixel mask (red/orange/yellow dominant) -> keep more saturation
    r, g, b = rgb[..., 0], rgb[..., 1], rgb[..., 2]
    warm = ((r > b + 25) & (r >= g)).astype(np.float32)
    warm = np.clip(warm, 0, 1)
    sat_keep = warm * warm_keep + (1.0 - warm)
    sat_map = 1.0 - (1.0 - sat) * sat_keep

    # desaturate toward luma
    out = lum[..., None] + (rgb - lum[..., None]) * sat_map[..., None]
    # value scale
    out *= val
    # cool tint
    tint_v = np.array(tint, dtype=np.float32)
    out = out * (1.0 - tint_a) + tint_v * tint_a
    # per-channel grade (e.g. teal cast for ruins stone)
    if grade is not None:
        out = out * np.array(grade, dtype=np.float32)
    # near-black -> project ink
    m = np.clip((ink_thresh - lum) / ink_thresh, 0.0, 1.0)[..., None]
    out = out * (1.0 - m) + INK * m
    # normalise opaque-area mean luminance to project target
    if target_lum is not None:
        mask = alpha > 127
        cur = out[mask].mean() if mask.any() else 0.0
        if cur > 1.0:
            out = out * (target_lum * 255.0 / cur)

    res = np.dstack([np.clip(out, 0, 255), alpha]).astype(np.uint8)
    return Image.fromarray(res, "RGBA")


def quantize(im: Image.Image, colours: int = 24) -> Image.Image:
    """Binary alpha + palette reduction (keeps hard pixel edges)."""
    a = np.array(im.convert("RGBA"))
    alpha = a[..., 3]
    rgb = a[..., :3].copy()
    rgb[alpha <= 127] = 0
    alpha = np.where(alpha > 127, 255, 0).astype(np.uint8)
    rgb_im = Image.fromarray(rgb, "RGB")
    q = rgb_im.quantize(colors=colours, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE).convert("RGB")
    qa = np.dstack([np.array(q), alpha])
    qa[alpha == 0] = 0
    return Image.fromarray(qa, "RGBA")
