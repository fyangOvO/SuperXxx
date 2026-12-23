"""Shared pixel-art toolkit for the forest battlefield generator.

Everything here is deterministic and palette-driven: project palette ramps,
ordered-dither quantisation (no smooth gradients), hard alpha, cold key light
from the upper-left, 1 px night outline.  Used by tools/gen_forest_assets.py.
"""
from __future__ import annotations

import math
import random

import numpy as np
from PIL import Image, ImageDraw

# --------------------------------------------------------------- palettes ----
NIGHT = ["#0C131A", "#121A23", "#17212B", "#1E2A36", "#263543", "#2F4050"]
SLATE = ["#1E2830", "#27323B", "#2E3B44", "#34434B", "#3F4E57", "#4B5B64", "#586872",
         "#667780", "#76878F", "#8A9A9F"]
MOSS = ["#19221A", "#222D22", "#2C382B", "#374434", "#43513E", "#4B5A45", "#52624E",
        "#5F7058", "#6C7D64", "#7A8B70", "#899A7E", "#98A98B"]
TEAL = ["#1B3538", "#234245", "#2B4E51", "#34595B", "#3D6465", "#457070", "#4D8280",
        "#5C908D", "#6E9E9B", "#82ADAA", "#96BDBA", "#ABCFCB"]
GOLD = ["#4A3A20", "#56442A", "#624F33", "#6E5A3C", "#7B6645", "#88734F", "#968059",
        "#A48D63", "#B79A60", "#C2A974", "#CFB88A", "#DDD0A2"]
DIRT = ["#2A211A", "#332921", "#3D3227", "#473B2E", "#524436", "#5D4E3E", "#695947",
        "#756451", "#81705C", "#8E7C66", "#9C8A72"]
ICE = ["#7FB0B2", "#8FBCC0", "#A5D7D8", "#B8E2E2", "#D2ECEC"]

# Extended ramps tuned to the same value structure (dark -> cold lit).
LEAF = ["#0F1A17", "#14221C", "#1A2C23", "#21372A", "#294432", "#324F3A", "#3C5C43",
        "#476A4C", "#547955", "#628A5F", "#729B6B", "#84AC7A", "#98BD8B", "#AECF9E",
        "#C4DDB4"]
BARK = ["#12100E", "#191512", "#211B16", "#2A221B", "#342A21", "#3F3328", "#4B3D30",
        "#584838", "#675541", "#77634C"]
WOOD = ["#1A130E", "#241A13", "#2F2219", "#3B2B1F", "#483527", "#56402F", "#654C38",
        "#755A43", "#86694F", "#987A5D", "#AB8C6C"]
ROOF = ["#0C1819", "#112122", "#162A2B", "#1C3435", "#233F40", "#2A4B4B", "#335857",
        "#3D6764", "#497972", "#578B82", "#69A096"]
STONE = ["#0E171E", "#141F28", "#1B2933", "#22333F", "#2A3E4B", "#334957", "#3D5563",
         "#496370", "#58737F", "#698590", "#7D98A1", "#93ADB3", "#ADC4C6"]
STONE_WARM = ["#161414", "#1E1B19", "#27221F", "#312925", "#3C322C", "#483C34", "#55483E",
              "#63554A", "#736356", "#857364", "#978474"]
WATER = ["#0B1E22", "#0F272B", "#143236", "#1A3F42", "#204C4E", "#28595A", "#316665",
         "#3B7572", "#48847F"]
HEMP = ["#3A2E1C", "#4B3B24", "#5C492C", "#6E5936", "#816A41", "#957C4E", "#AA8F5C",
        "#BEA26C"]
FLOWER_GOLD = ["#8A6A2E", "#A88338", "#C2A04A", "#D9BC6A", "#EDD88F"]


def rgb(hex_str: str) -> tuple[int, int, int]:
    h = hex_str.lstrip("#")
    return int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16)


def _ramp(hexes: list[str]) -> list[tuple[int, int, int]]:
    return [rgb(h) for h in hexes]


R: dict[str, list[tuple[int, int, int]]] = {
    "night": _ramp(NIGHT), "slate": _ramp(SLATE), "moss": _ramp(MOSS), "teal": _ramp(TEAL),
    "gold": _ramp(GOLD), "dirt": _ramp(DIRT), "ice": _ramp(ICE), "leaf": _ramp(LEAF),
    "bark": _ramp(BARK), "wood": _ramp(WOOD), "roof": _ramp(ROOF), "stone": _ramp(STONE),
    "stone_warm": _ramp(STONE_WARM), "water": _ramp(WATER), "hemp": _ramp(HEMP),
    "flower": _ramp(FLOWER_GOLD),
}

# ------------------------------------------------------------- noise / grid ----
_BAYER4 = np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]],
                   np.float32) / 16.0


def bayer(h: int, w: int) -> np.ndarray:
    return np.tile(_BAYER4, (h // 4 + 1, w // 4 + 1))[:h, :w]


def hnoise(ix: int, iy: int, seed: int = 0) -> float:
    """Cheap deterministic hash -> [0, 1)."""
    n = (int(ix) * 374761393 + int(iy) * 668265263 + int(seed) * 144665 + int(ix) * int(iy) * 97) & 0xFFFFFFFF
    n = ((n ^ (n >> 13)) * 1274126177) & 0xFFFFFFFF
    return ((n ^ (n >> 16)) & 0xFFFF) / 65535.0


def clamp_idx(ramp: list, i: float) -> tuple[int, int, int]:
    return ramp[max(0, min(len(ramp) - 1, int(round(i))))]


# ------------------------------------------------------------ mask helpers ----
def shift(m: np.ndarray, dy: int, dx: int) -> np.ndarray:
    """Shift mask content by (dx, dy) pixels (out[y, x] = m[y - dy, x - dx])."""
    out = np.zeros_like(m)
    h, w = m.shape[:2]
    ys0, ys1 = max(0, dy), min(h, h + dy)
    xs0, xs1 = max(0, dx), min(w, w + dx)
    if ys1 > ys0 and xs1 > xs0:
        out[ys0:ys1, xs0:xs1] = m[ys0 - dy:ys1 - dy, xs0 - dx:xs1 - dx]
    return out


def erode(m: np.ndarray) -> np.ndarray:
    p = np.pad(m, 1, constant_values=False)
    return (p[1:-1, 1:-1] & p[:-2, 1:-1] & p[2:, 1:-1] & p[1:-1, :-2] & p[1:-1, 2:]
            & p[:-2, :-2] & p[:-2, 2:] & p[2:, :-2] & p[2:, 2:])


def depth_field(mask: np.ndarray, limit: int = 96) -> tuple[np.ndarray, int]:
    """Erosion depth: 0 outside, 1 on the deepest interior pixel, linear between."""
    cur = mask.copy()
    depth = np.zeros(mask.shape, np.float32)
    k = 0
    while k < limit and cur.any():
        depth += cur
        cur = erode(cur)
        k += 1
    if k:
        depth /= float(k)
    return depth, k


def poly_mask(w: int, h: int, pts: list[tuple[float, float]]) -> np.ndarray:
    im = Image.new("L", (w, h), 0)
    ImageDraw.Draw(im).polygon([(int(round(x)), int(round(y))) for x, y in pts], fill=255)
    return np.array(im) > 127


def circles_mask(w: int, h: int, circles: list[tuple[float, float, float, float]]) -> np.ndarray:
    yy, xx = np.mgrid[0:h, 0:w]
    m = np.zeros((h, w), bool)
    for cx, cy, rx, ry in circles:
        m |= (((xx + 0.5 - cx) / rx) ** 2 + ((yy + 0.5 - cy) / ry) ** 2) <= 1.0
    return m


def organic_blob(w: int, h: int, cx: float, cy: float, rx: float, ry: float,
                 seed: int, wobble: float = 0.10, lobes=(3, 5, 7)) -> np.ndarray:
    """Perturbed ellipse giving a hand-cut silhouette."""
    yy, xx = np.mgrid[0:h, 0:w]
    dx = (xx + 0.5 - cx) / rx
    dy = (yy + 0.5 - cy) / ry
    r = np.sqrt(dx * dx + dy * dy)
    ang = np.arctan2(dy, dx)
    rng = random.Random(seed * 7919 + 13)
    bound = np.ones_like(r)
    for n in lobes:
        a = wobble * rng.uniform(0.55, 1.0) / math.sqrt(n)
        ph = rng.uniform(0.0, math.tau)
        bound = bound + a * np.sin(n * ang + ph)
    return r <= bound


def rect_mask(w: int, h: int, x0: int, y0: int, x1: int, y1: int) -> np.ndarray:
    m = np.zeros((h, w), bool)
    m[max(0, y0):max(0, y1 + 1), max(0, x0):max(0, x1 + 1)] = True
    return m


# --------------------------------------------------------- shading helpers ----
def dome_shade(depth: np.ndarray, k: int, light=(-0.58, -0.80, 0.62), curv: float = 1.0,
               base: float = 0.46, amp: float = 0.58, ao: float = 0.52,
               ao_gain: float = 3.1) -> np.ndarray:
    """Lambert-ish shade in [0, 1] from an erosion-depth dome."""
    gy, gx = np.gradient(depth)
    nx = -gx * k * curv
    ny = -gy * k * curv
    ln = np.sqrt(nx * nx + ny * ny + 1.0)
    lv = np.array(light, np.float32)
    lv = lv / np.linalg.norm(lv)
    lam = (nx * lv[0] + ny * lv[1] + lv[2]) / ln
    s = base + amp * lam
    s = s * (ao + (1.0 - ao) * np.clip(depth * ao_gain, 0.0, 1.0))
    return np.clip(s, 0.0, 1.0)


# -------------------------------------------------------------------- Art -----
class Art:
    """Tiny RGBA pixel canvas with palette-dither painting."""

    def __init__(self, w: int, h: int):
        self.w, self.h = w, h
        self.rgb = np.zeros((h, w, 3), np.uint8)
        self.a = np.zeros((h, w), np.uint8)

    # -- single pixels -----------------------------------------------------
    def put(self, x, y, c: tuple[int, int, int], clip: np.ndarray | None = None, alpha: int = 255) -> None:
        x = int(round(x))
        y = int(round(y))
        if 0 <= x < self.w and 0 <= y < self.h and (clip is None or clip[y, x]):
            if alpha >= 255:
                self.rgb[y, x] = c
                self.a[y, x] = 255
            else:
                old = self.a[y, x] / 255.0
                na = alpha / 255.0
                oa = na + old * (1.0 - na)
                if oa > 0:
                    cur = self.rgb[y, x].astype(np.float32)
                    new = np.array(c, np.float32)
                    self.rgb[y, x] = np.clip((new * na + cur * old * (1.0 - na)) / oa, 0, 255).astype(np.uint8)
                    self.a[y, x] = int(oa * 255)

    def opaque(self) -> np.ndarray:
        return self.a > 0

    # -- mask painting -----------------------------------------------------
    def paint(self, mask: np.ndarray, ramp: list, shade: np.ndarray | None = None,
              level=None, dither: float = 0.55, alpha: int = 255) -> None:
        """Paint `mask` with a ramp. Either `shade` in [0,1] or `level` in ramp-index units."""
        ys, xs = np.nonzero(mask)
        if len(ys) == 0:
            return
        top = len(ramp) - 1
        b = bayer(self.h, self.w)[ys, xs]
        if shade is not None:
            s = shade[ys, xs].astype(np.float32)
            idx = np.clip(np.rint(s * top + (b - 0.5) * dither), 0, top).astype(np.int32)
        elif level is not None:
            if np.ndim(level) == 0:
                lv = np.full(len(ys), float(level), np.float32)
            else:
                lv = np.asarray(level, np.float32)[ys, xs]
            idx = np.clip(np.rint(lv + (b - 0.5) * dither), 0, top).astype(np.int32)
        else:
            idx = np.full(len(ys), top // 2, np.int32)
        self.rgb[ys, xs] = np.asarray(ramp, dtype=np.uint8)[idx]
        self.a[ys, xs] = alpha

    def paint_ramp_field(self, mask: np.ndarray, ramp: list, level: np.ndarray, dither: float = 0.6) -> None:
        """Per-pixel continuous ramp index (float array) with ordered dither."""
        ys, xs = np.nonzero(mask)
        if len(ys) == 0:
            return
        top = len(ramp) - 1
        b = bayer(self.h, self.w)[ys, xs]
        lv = level[ys, xs]
        idx = np.clip(np.rint(lv + (b - 0.5) * dither), 0, top).astype(np.int32)
        self.rgb[ys, xs] = np.asarray(ramp, dtype=np.uint8)[idx]
        self.a[ys, xs] = 255

    def tint(self, mask: np.ndarray, c, strength: float) -> None:
        m = mask & (self.a > 0)
        if not m.any():
            return
        cv = np.array(c, np.float32)
        cur = self.rgb[m].astype(np.float32)
        self.rgb[m] = np.clip(cur * (1.0 - strength) + cv * strength, 0, 255).astype(np.uint8)

    def darken(self, mask: np.ndarray, factor: float) -> None:
        m = mask & (self.a > 0)
        if m.any():
            self.rgb[m] = np.clip(self.rgb[m].astype(np.float32) * factor, 0, 255).astype(np.uint8)

    def erase(self, mask: np.ndarray) -> None:
        self.a[mask & (self.a > 0)] = 0

    def poly(self, pts, ramp, i0: float, i1: float, axis: str = "y", dither: float = 0.8,
             noise: float = 0.0, seed: int = 0, clip: np.ndarray | None = None) -> np.ndarray:
        """Fill polygon with a linear ramp-index gradient (optionally grainy)."""
        mask = poly_mask(self.w, self.h, pts)
        if clip is not None:
            mask &= clip
        level = linear_level(mask, i0, i1, axis, noise, seed, self.w, self.h)
        self.paint(mask, ramp, level=level, dither=dither)
        return mask

    def image(self) -> Image.Image:
        return Image.fromarray(np.dstack([self.rgb, self.a]), "RGBA")


def linear_level(mask: np.ndarray, i0: float, i1: float, axis: str = "y",
                 noise: float = 0.0, seed: int = 0, w: int | None = None,
                 h: int | None = None) -> np.ndarray:
    """Ramp-index field: i0 -> i1 along an axis inside bbox of mask (+ optional grain)."""
    ys, xs = np.nonzero(mask)
    out = np.zeros(mask.shape, np.float32)
    if len(ys) == 0:
        return out
    y0, y1 = int(ys.min()), int(ys.max())
    x0, x1 = int(xs.min()), int(xs.max())
    yy, xx = np.mgrid[0:mask.shape[0], 0:mask.shape[1]]
    if axis == "y":
        t = (yy - y0) / float(max(1, y1 - y0))
    elif axis == "x":
        t = (xx - x0) / float(max(1, x1 - x0))
    elif axis == "-y":
        t = 1.0 - (yy - y0) / float(max(1, y1 - y0))
    else:
        t = ((xx - x0) / float(max(1, x1 - x0)) + (yy - y0) / float(max(1, y1 - y0))) * 0.5
    out = i0 + (i1 - i0) * t
    if noise > 0.0:
        g = (np.vectorize(lambda v: hnoise(v, 3, seed))(xx // 2) - 0.5) * noise
        g2 = (np.vectorize(lambda v: hnoise(v, 7, seed + 9))(yy // 2) - 0.5) * noise
        out = out + g + g2
    return out.astype(np.float32)


# ------------------------------------------------------------- edge bevels ----
def bevel(art: Art, mask: np.ndarray, ramp: list, high: float | None = None,
          low: float = 1.0, mid_low: float | None = None, top_only: bool = False) -> None:
    """Hard 1 px bevel: top/left light edge, bottom/right dark edge."""
    top_e = mask & ~shift(mask, 1, 0)
    bot_e = mask & ~shift(mask, -1, 0)
    lef_e = mask & ~shift(mask, 0, 1)
    rig_e = mask & ~shift(mask, 0, -1)
    if high is not None:
        art.paint(top_e, ramp, level=high, dither=0.0)
        art.paint(lef_e & ~top_e, ramp, level=max(0.0, high - 1.0), dither=0.0)
        if top_only:
            return
    else:
        art.paint(lef_e, ramp, level=min(1.5, low + 1.0), dither=0.0)
    art.paint(rig_e, ramp, level=low, dither=0.0)
    art.paint(bot_e & ~rig_e, ramp, level=low, dither=0.0)


def brickwork(art: Art, mask: np.ndarray, ramp: list, course_h: int = 9, brick_w: int = 15,
              seed: int = 0, base_lo: float = 3.4, base_hi: float = 5.6, dither: float = 0.95,
              bevel_top: float | None = None, bevel_low: float = 1.0, weather: float = 0.6) -> None:
    """Ashlar courses clipped to mask with per-brick tone, bevels and weather specks."""
    ys_all, xs_all = np.nonzero(mask)
    if len(ys_all) == 0:
        return
    rng = random.Random(seed * 3571 + 5)
    top = len(ramp) - 1
    y0, y1 = int(ys_all.min()), int(ys_all.max())
    x0, x1 = int(xs_all.min()), int(xs_all.max())
    hi = bevel_top if bevel_top is not None else top - 1.0
    yy, xx = np.mgrid[0:art.h, 0:art.w]
    row = 0
    y = y0
    while y <= y1:
        ya, yb = y, min(y1, y + course_h - 1)
        off = (brick_w // 2 + row % 2 * 2) if row % 2 else 0
        bx = x0 - brick_w + off
        while bx <= x1:
            xa, xb = max(x0, bx), min(x1, bx + brick_w - 1)
            if xb >= xa:
                sub = np.zeros_like(mask)
                sub[ya:yb + 1, xa:xb + 1] = True
                sub &= mask
                if sub.any():
                    lvl = rng.uniform(base_lo, base_hi)
                    grain = (np.vectorize(lambda v: hnoise(v, row, seed + 17))(xx // 3) - 0.5) * weather
                    field = np.full(mask.shape, lvl, np.float32) + grain
                    field = field + (np.vectorize(lambda v: hnoise(v, row + 3, seed + 29))(yy // 2) - 0.5) * weather * 0.6
                    art.paint_ramp_field(sub, ramp, field, dither=dither)
                    # brick edges: shared edges stay subtle
                    top_e = sub & ~shift(mask, 1, 0)
                    left_e = sub & ~shift(mask, 0, 1) & (xx == xa)
                    right_e = sub & ~shift(mask, 0, -1) & (xx == xb)
                    bot_e = sub & ~shift(mask, -1, 0) & (yy == yb)
                    art.paint(top_e, ramp, level=hi, dither=0.0)
                    art.paint(left_e & (xx == xa), ramp, level=min(top, float(lvl) + 1.0), dither=0.0)
                    art.paint(bot_e, ramp, level=bevel_low, dither=0.0)
                    art.paint(right_e & (xx == xb), ramp, level=min(top, float(lvl) - 1.4), dither=0.0)
                    # joint line between horizontally adjacent bricks
                    seam = sub & (xx == xb) & (xx < x1)
                    art.paint(seam, ramp, level=0.3, dither=0.0)
            bx += brick_w
        row += 1
        y += course_h


# ------------------------------------------------------- foliage / clutter ----
def leaf_clumps(art: Art, mask: np.ndarray, shade: np.ndarray, cx: float, cy: float,
                rx: float, ry: float, seed: int, ramp: list, count: int = 120,
                brightness: float = 0.0) -> None:
    """Short directional leaf clumps: lit arcs on the upper-left, cavities lower-right."""
    ys, xs = np.nonzero(mask)
    if len(ys) == 0:
        return
    rng = random.Random(seed * 131 + 7)
    top = len(ramp) - 1
    n = len(ys)
    for _ in range(count):
        k = rng.randrange(n)
        x, y = int(xs[k]), int(ys[k])
        facing = -((x - cx) * 0.58 + (y - cy) * 0.82) / max(rx, ry, 1.0)
        lvl = shade[y, x] * top + brightness * top
        if facing > 0.12 and rng.random() < 0.62:
            c1 = ramp[min(top, int(round(lvl)) + 2)]
            c2 = ramp[min(top, int(round(lvl)) + 1)]
            pat = rng.choice([[(0, 0), (1, 0), (2, 1)], [(0, 0), (1, 1)], [(0, 1), (1, 0), (2, 0)],
                              [(0, 0), (0, 1), (1, 1), (2, 2)]])
            for i, (ax, ay) in enumerate(pat):
                art.put(x + ax, y + ay, c1 if i in (0, len(pat) - 1) else c2, clip=mask)
            art.put(x - 1, y + 2, ramp[max(0, int(round(lvl)) - 1)], clip=mask)
        else:
            c1 = ramp[max(0, int(round(lvl)) - 2)]
            c2 = ramp[max(0, int(round(lvl)) - 1)]
            pat = rng.choice([[(0, 0), (1, 0)], [(0, 0), (1, 1)], [(0, 0), (0, 1), (1, 1)]])
            for (ax, ay) in pat:
                art.put(x + ax, y + ay, c1, clip=mask)
            art.put(x + 1, y - 1, c2, clip=mask)


def foliage_mass(art: Art, cx: float, cy: float, rx: float, ry: float, seed: int,
                 ramp: list | None = None, brightness: float = 0.0, contrast: float = 1.0,
                 leaves: int = 120, shadow: bool = True, cast: tuple[int, int] = (4, 3),
                 cast_factor: float = 0.62, wobble: float = 0.10, berries: int = 0,
                 curv: float = 1.05) -> np.ndarray:
    ramp = ramp or R["leaf"]
    mask = organic_blob(art.w, art.h, cx, cy, rx, ry, seed, wobble=wobble)
    if shadow:
        art.darken(shift(mask, cast[1], cast[0]) & ~mask, cast_factor)
    depth, k = depth_field(mask)
    shade = dome_shade(depth, k, curv=curv, base=0.46, amp=0.56, ao=0.50, ao_gain=3.0)
    shade = np.clip((shade - 0.5) * contrast + 0.5 + brightness, 0.0, 1.0)
    art.paint(mask, ramp, shade=shade, dither=0.5)
    leaf_clumps(art, mask, shade, cx, cy, rx, ry, seed, ramp, leaves, brightness)
    if berries > 0:
        rng = random.Random(seed * 53 + 11)
        ys, xs = np.nonzero(mask & (depth > 0.25))
        if len(ys):
            for _ in range(berries):
                k2 = rng.randrange(len(ys))
                x, y = int(xs[k2]), int(ys[k2])
                if shade[y, x] < 0.40:
                    continue
                art.put(x, y, R["gold"][10], clip=mask)
                art.put(x + 1, y, R["gold"][8], clip=mask)
                art.put(x, y + 1, R["gold"][6], clip=mask)
                art.put(x - 1, y + 1, ramp[3], clip=mask)
    return mask


def moss_patch(art: Art, cx: float, cy: float, rx: float, ry: float, seed: int,
               clip: np.ndarray | None = None, brightness: float = 0.0, leaves: int = 14) -> None:
    """Rounded moss cushion with lit clumps; optionally clipped to an existing mask."""
    mask = organic_blob(art.w, art.h, cx, cy, rx, ry, seed, wobble=0.16, lobes=(4, 6))
    if clip is not None:
        mask &= clip
    if not mask.any():
        return
    depth, k = depth_field(mask)
    shade = dome_shade(depth, k, curv=1.0, base=0.44, amp=0.55, ao=0.48, ao_gain=2.6)
    shade = np.clip(shade + brightness, 0.0, 1.0)
    art.paint(mask, R["leaf"], shade=shade, dither=0.55)
    leaf_clumps(art, mask, shade, cx, cy, rx, ry, seed + 3, R["leaf"], leaves, brightness)


def vine(art: Art, x: float, y: float, length: int, seed: int, drift: float = 0.35,
         clip: np.ndarray | None = None) -> None:
    rng = random.Random(seed * 97 + 3)
    ramp = R["leaf"]
    for i in range(length):
        cx = x + math.sin(i * 0.42 + seed) * 1.3 + drift * i * 0.25
        cy = y + i
        c = ramp[rng.choice([4, 5, 6, 7])]
        art.put(cx, cy, c, clip=clip)
        if rng.random() < 0.34:
            art.put(cx + rng.choice([-1, 1]), cy, ramp[rng.choice([6, 7, 8])], clip=clip)
        if rng.random() < 0.12:
            art.put(cx, cy, ramp[3], clip=clip)
    # leaf tip
    art.put(x + math.sin(length * 0.42 + seed) * 1.3 + drift * length * 0.25 + 1, y + length,
            ramp[8], clip=clip)


def grass_tuft(art: Art, x: int, y: int, h: int, seed: int, ramp: list | None = None,
               clip: np.ndarray | None = None) -> None:
    rng = random.Random(seed * 43 + 1)
    ramp = ramp or R["leaf"]
    for i in range(rng.randint(3, 5)):
        dx = rng.randint(-4, 4)
        hh = h + rng.randint(-2, 4)
        bend = rng.choice([-1, 0, 1])
        for k in range(hh):
            c = ramp[5 + min(4, k // 3)] if k > hh * 0.45 else ramp[4]
            if k == hh - 1 and rng.random() < 0.5:
                c = ramp[9]
            art.put(x + dx + (bend if k > hh * 0.6 else 0), y - k, c, clip=clip)


# ------------------------------------------------------------ finalisation ----
def add_outline(img: Image.Image, color: tuple[int, int, int], radius: int = 1) -> Image.Image:
    arr = np.array(img)
    alpha = arr[:, :, 3] > 0
    grown = alpha.copy()
    for dy in range(-radius, radius + 1):
        for dx in range(-radius, radius + 1):
            if 0 < abs(dx) + abs(dy) <= radius:
                grown |= shift(alpha, dy, dx)
    edge = grown & ~alpha
    out = arr.copy()
    out[edge, 0] = color[0]
    out[edge, 1] = color[1]
    out[edge, 2] = color[2]
    out[edge, 3] = 255
    return Image.fromarray(out, "RGBA")


def ground_shadow(w: int, h: int, cx: float, cy: float, rx: float, ry: float,
                  strength: float = 1.0) -> Image.Image:
    """Hard-alpha contact shadow: solid navy core + 2-step Bayer-dithered rim (no soft alpha)."""
    yy, xx = np.mgrid[0:h, 0:w]
    d = ((xx + 0.5 - cx) / rx) ** 2 + ((yy + 0.5 - cy) / ry) ** 2
    arr = np.zeros((h, w, 4), np.uint8)
    b = bayer(h, w)
    core = d <= 0.58
    mid = (d > 0.58) & (d <= 0.80)
    ring = (d > 0.80) & (d <= 1.0)
    c0, c1 = rgb(NIGHT[0]), rgb(NIGHT[1])
    arr[core] = (*(c1 if strength >= 0.9 else c0), 255)
    arr[mid] = (*c0, 255)
    arr[mid & (b > 0.66)] = (*c1, 255)
    arr[ring & (b < 0.42)] = (*c0, 255)
    return Image.fromarray(arr, "RGBA")


def quantize_sprite(img: Image.Image, colors: int = 26) -> Image.Image:
    """Snap an RGBA sprite to <= `colors` palette entries with binary alpha (0/255)."""
    arr = np.array(img)
    alpha = arr[:, :, 3]
    mask = alpha > 0
    if not mask.any():
        return img
    rgb = arr[:, :, :3].copy()
    fill = np.median(rgb[mask], axis=0).astype(np.uint8)
    rgb[~mask] = fill
    q = Image.fromarray(rgb, "RGB").quantize(colors=colors, method=Image.Quantize.MEDIANCUT,
                                             dither=Image.Dither.NONE)
    qarr = np.array(q.convert("RGB"))
    out = arr.copy()
    out[mask, :3] = qarr[mask]
    out[~mask] = 0
    out[mask, 3] = 255
    return Image.fromarray(out, "RGBA")


def finalize(art: Art, shadow: Image.Image | None = None,
             outline: tuple[int, int, int] | None = None, radius: int = 1,
             colors: int = 26) -> Image.Image:
    body = art.image()
    if outline is not None:
        body = add_outline(body, outline, radius)
    if shadow is not None:
        base = Image.new("RGBA", body.size, (0, 0, 0, 0))
        base.alpha_composite(shadow)
        base.alpha_composite(body)
        body = base
    return quantize_sprite(body, colors)
