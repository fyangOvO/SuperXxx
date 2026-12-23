"""Analytic isometric ramp-strip generator for the forest battlefield.

Each ramp in ``data/forest/forest_map.json`` ("ramps") is rendered as one
pixel-art sprite in true isometric projection:

* stair treads are strictly perpendicular to the ramp axis (quantised in
  world units, not tile pixels), so every ramp gets its own exact direction
  even when it runs diagonally across the cell grid;
* the surface follows the continuous height ``lerp(from_h, to_h, s / L)``
  instead of jumping in whole elevation layers, so the stair lines stay
  continuous from the first to the last tread;
* a stone retaining skirt closes the visible side edge (and a thin dark rim
  guards the far side), which hides the <= half-elevation quantisation seam
  against the neighbouring ground tiles;
* slabs, curb stones, joints, cracks and moss are hashed from world-space
  coordinates, so nothing repeats per tile cell.

``gen_forest_assets.py`` calls :func:`make_ramps` to write
``assets/forest/ramps/<id>.png`` plus ``assets/forest/ramps/ramps.json``
(anchor + geometry signature).  At runtime ``forest_battlefield.gd`` only
uses a sprite when the signature still matches the live map config and falls
back to the legacy stair tiles otherwise.
"""
from __future__ import annotations

import json
import math
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw

from forest_art_kit import R, _BAYER4 as BAYER, hnoise

HALF_W, HALF_H = 32.0, 16.0
STONE = R["stone"]
LEAF = R["leaf"]
NIGHT = R["night"]

# Tuning knobs (world units unless suffixed _PX).
STEP_LEN = 0.46      # depth of one stair tread along the ramp axis
CURB_W = 0.30        # width of the side curb stones on both edges
CURB_BLOCK = 0.52    # curb stone length along the axis
WALL_SKIRT_PX = 8    # retaining skirt height below the visible edge (px)
FAR_SKIRT_PX = 0     # optional dark guard below the far edge (0 = rely on the 1 px rim)
LANE_W = 0.92        # slab length along the axis before a cross joint
# Cold key light from the upper-left: world-space direction the light travels
# towards the viewer (x, z).  Used only for a gentle cross-strip gradient.
LIGHT_W = (-0.92, -0.39)


# ------------------------------------------------------------------ hashing --
def _hash_arr(ix, iy, seed: int) -> np.ndarray:
    """Vectorised twin of forest_art_kit.hnoise -> [0, 1)."""
    ix = np.asarray(ix).astype(np.int64)
    iy = np.asarray(iy).astype(np.int64)
    n = (ix * 374761393 + iy * 668265263 + seed * 144665 + ix * iy * 97) & 0xFFFFFFFF
    n = ((n ^ (n >> 13)) * 1274126177) & 0xFFFFFFFF
    return ((n ^ (n >> 16)) & 0xFFFF).astype(np.float64) / 65535.0


def _seed_of(ramp: dict) -> int:
    text = str(ramp.get("id", "ramp"))
    return sum((i + 1) * ord(ch) for i, ch in enumerate(text)) % 9973


# ---------------------------------------------------------------- geometry ---
def ramp_signature(ramp: dict, elev: float) -> dict:
    """Geometry fingerprint stored next to the PNG for runtime validation."""
    return {
        "from": [round(float(ramp["from"][0]), 3), round(float(ramp["from"][1]), 3)],
        "to": [round(float(ramp["to"][0]), 3), round(float(ramp["to"][1]), 3)],
        "width": round(float(ramp.get("width", 3.0)), 3),
        "from_h": int(ramp.get("from_h", 0)),
        "to_h": int(ramp.get("to_h", 1)),
        "elevation_px": round(float(elev), 3),
        "step_len": STEP_LEN,
        "skirt_px": WALL_SKIRT_PX,
    }


def _geom(ramp: dict, elev: float) -> dict:
    a = np.array(ramp["from"], dtype=np.float64)
    b = np.array(ramp["to"], dtype=np.float64)
    w = float(ramp.get("width", 3.0))
    fh = float(ramp.get("from_h", 0))
    th = float(ramp.get("to_h", 1))
    ab = b - a
    length = float(np.hypot(ab[0], ab[1]))
    if length < 1e-4:
        length = 1e-4
    d = ab / length
    n = np.array([-d[1], d[0]])
    # side whose outward normal points towards the camera (screen +y)
    vis = 1.0 if (n[0] + n[1]) > 0.0 else -1.0
    return {"a": a, "b": b, "w": w, "fh": fh, "th": th, "l": length, "d": d, "n": n,
            "vis": vis, "elev": float(elev)}


def _h_at(g: dict, s: np.ndarray | float) -> np.ndarray | float:
    t = np.clip(np.asarray(s, dtype=np.float64) / g["l"], 0.0, 1.0)
    return g["fh"] + (g["th"] - g["fh"]) * t


def _edge_pts(g: dict, q: float, dy: float = 0.0, nseg: int | None = None) -> np.ndarray:
    """Screen polyline of the strip edge at lateral offset q (+dy px downward)."""
    steps = nseg or max(32, int(round(g["l"] * 14.0)))
    ss = np.linspace(0.0, g["l"], steps + 1)
    hs = _h_at(g, ss)
    px = g["a"][0] + g["d"][0] * ss + g["n"][0] * q
    pz = g["a"][1] + g["d"][1] * ss + g["n"][1] * q
    sx = (px - pz) * HALF_W
    sy = (px + pz) * HALF_H - hs * g["elev"] + dy
    return np.stack([sx, sy], axis=1)


def _poly_mask(w: int, h: int, pts: list[tuple[float, float]]) -> np.ndarray:
    im = Image.new("L", (w, h), 0)
    ImageDraw.Draw(im).polygon([(int(round(x)), int(round(y))) for x, y in pts], fill=255)
    return np.array(im) > 127


def _band_poly(top: np.ndarray, bottom: np.ndarray) -> list[tuple[float, float]]:
    pts = [tuple(p) for p in top] + [tuple(p) for p in bottom[::-1]]
    return pts


# ------------------------------------------------------------------ render ---
def render_ramp(ramp: dict, elev: float = 10.0) -> dict:
    """Render one ramp strip.  Returns image (RGBA PIL), anchor (x, y) in iso canvas px."""
    g = _geom(ramp, elev)
    seed = _seed_of(ramp)
    w, l = g["w"], g["l"]
    vis = g["vis"]

    left = _edge_pts(g, -w * 0.5)
    right = _edge_pts(g, w * 0.5)
    vis_edge = _edge_pts(g, vis * w * 0.5)
    far_edge = _edge_pts(g, -vis * w * 0.5)

    skirt_px = max(4.0, WALL_SKIRT_PX * (0.85 + 0.15 * min(1.0, abs(g["th"] - g["fh"]))))
    wall_top = vis_edge
    wall_bot = vis_edge + np.array([0.0, skirt_px])
    far_bot = far_edge + np.array([0.0, FAR_SKIRT_PX])

    surf_poly = _band_poly(left, right)
    wall_poly = _band_poly(wall_top, wall_bot)

    all_pts = np.concatenate([left, right, wall_bot], axis=0)
    x0 = int(math.floor(float(all_pts[:, 0].min()))) - 2
    y0 = int(math.floor(float(all_pts[:, 1].min()))) - 2
    x1 = int(math.ceil(float(all_pts[:, 0].max()))) + 2
    y1 = int(math.ceil(float(all_pts[:, 1].max()))) + 2
    cw, ch = x1 - x0, y1 - y0

    def shift_scaled(pts: np.ndarray) -> list[tuple[float, float]]:
        return [(float(x - x0), float(y - y0)) for x, y in pts]

    surf = _poly_mask(cw, ch, shift_scaled(surf_poly))
    wall = _poly_mask(cw, ch, shift_scaled(wall_poly))
    wall &= ~surf
    fars = _poly_mask(cw, ch, shift_scaled(_band_poly(far_edge, far_bot))) & ~surf & ~wall if FAR_SKIRT_PX > 0 else np.zeros_like(surf)

    yy, xx = np.mgrid[0:ch, 0:cw]
    cx = x0 + xx + 0.5
    cy = y0 + yy + 0.5
    bayer = BAYER[yy % 4, xx % 4]

    rgb = np.zeros((ch, cw, 3), np.uint8)
    alpha = np.zeros((ch, cw), np.uint8)

    def put(mask: np.ndarray, level: np.ndarray | float, dither: float = 0.9,
            palette: list | None = None) -> None:
        if not mask.any():
            return
        ramp_pal = np.asarray(palette or STONE, dtype=np.uint8)
        top = len(ramp_pal) - 1
        if np.ndim(level) == 0:
            lv = np.full(yy.shape, float(level), np.float64)
        else:
            lv = np.asarray(level, dtype=np.float64)
        idx = np.clip(np.rint(lv + (bayer - 0.5) * dither), 0, top).astype(np.int32)
        rgb[mask] = ramp_pal[idx[mask]]
        alpha[mask] = 255

    # ---------------------------------------------------------- far guard ---
    if FAR_SKIRT_PX > 0:
        put(fars, 1.6, dither=0.4, palette=STONE)

    # ------------------------------------------------------ retaining wall ---
    if wall.any():
        # nearest top-edge sample gives (s, drop px) for every wall pixel
        sample_s = np.linspace(0.0, l, len(vis_edge))
        wy, wx = np.nonzero(wall)
        px = (x0 + wx + 0.5)[:, None]
        py = (y0 + wy + 0.5)[:, None]
        d2 = (px - vis_edge[None, :, 0]) ** 2 + (py - vis_edge[None, :, 1]) ** 2
        nearest = np.argmin(d2, axis=1)
        s_w = sample_s[nearest]
        drop = py[:, 0] - vis_edge[nearest, 1]
        drop = np.maximum(drop, 0.0)

        grip = _hash_arr(np.floor(s_w * 12.0), np.floor(drop * 0.9), seed + 71) - 0.5
        blk = s_w / 0.66
        bi = np.floor(blk)
        bf = blk - bi
        tone = (_hash_arr(bi, np.full_like(bi, 7.0), seed + 73) - 0.5) * 1.5
        lvl = 4.9 - drop * 0.30 + tone + grip * 1.3
        lvl = np.where(drop < 1.2, 2.9 + grip * 0.5, lvl)          # shadow line under the curb
        lvl = np.where(bf < 0.075, 1.9 + grip * 0.4, lvl)           # vertical block joints
        lvl = np.where(drop > skirt_px - 1.6, 1.2, lvl)             # base contact shadow
        moss = (_hash_arr(np.floor(s_w * 5.0), 3.0, seed + 79) > 0.74) & (drop > skirt_px - 2.4) \
            & (_hash_arr(np.floor(s_w * 16.0), np.floor(drop), seed + 83) > 0.42)
        widx = np.rint(lvl + (bayer[wy, wx] - 0.5) * 0.9).astype(np.int32)
        widx = np.clip(widx, 0, len(STONE) - 1)
        rgb[wy, wx] = np.asarray(STONE, np.uint8)[widx]
        rgb[wy[moss], wx[moss]] = np.asarray(LEAF, np.uint8)[4 if seed % 2 else 3]
        alpha[wy, wx] = 255

    # -------------------------------------------------------------- surface ---
    sy, sx = np.nonzero(surf)
    if len(sy):
        pxc = (x0 + sx + 0.5)
        pyc = (y0 + sy + 0.5)
        elev = g["elev"]
        wx0 = (pxc / HALF_W + pyc / HALF_H) * 0.5
        wz0 = (pyc / HALF_H - pxc / HALF_W) * 0.5
        k1 = (elev / HALF_W) * (g["d"][0] + g["d"][1])
        k2 = (elev / HALF_W) * (g["n"][0] + g["n"][1])
        s0 = (wx0 - g["a"][0]) * g["d"][0] + (wz0 - g["a"][1]) * g["d"][1]
        q0 = (wx0 - g["a"][0]) * g["n"][0] + (wz0 - g["a"][1]) * g["n"][1]
        k = g["th"] - g["fh"]
        den = 1.0 - k * k1 / l
        if abs(den) < 0.25:            # degenerate geometry: clamp the correction
            den = 0.25 if den >= 0 else -0.25
        h_f = (g["fh"] + k * s0 / l) / den
        s = s0 + h_f * k1
        q = q0 + h_f * k2
        s = np.clip(s, 0.0, l)
        q = np.clip(q, -w * 0.5 + 1e-4, w * 0.5 - 1e-4)
        b = bayer[sy, sx]

        gx = np.floor(s * 13.0)
        gy = np.floor((q + w * 0.5) * 13.0)
        n1 = _hash_arr(gx, gy, seed + 3) - 0.5
        n2 = _hash_arr(gx // 2, gy // 2, seed + 17) - 0.5

        # stair bands along the axis: downhill lip -> tread -> drop -> riser shadow
        u = s / STEP_LEN
        bi = np.floor(u)
        bf = u - bi
        step_i = bi.astype(np.int64)
        is_nose = bf < 0.105
        is_tread = (bf >= 0.105) & (bf < 0.66)
        is_drop = (bf >= 0.66) & (bf < 0.83)
        is_riser = bf >= 0.83

        # lateral light gradient (lit side of the strip is the one facing the key light)
        lit_sign = 1.0 if (g["n"][0] * LIGHT_W[0] + g["n"][1] * LIGHT_W[1]) > 0.0 else -1.0
        lat = (q / (w * 0.5)) * lit_sign
        wear = 1.0 - np.clip(np.abs(q) / (w * 0.5), 0.0, 1.0) ** 2

        lvl = np.full(sy.shape, 5.8, np.float64)

        # --- nosing lip (lit) with broken chips
        nose_lvl = 8.5 + n2 * 1.4
        chip = _hash_arr(np.floor(q * 9.0), step_i, seed + 31) > 0.90
        nose_lvl = np.where(chip, nose_lvl - 2.4, nose_lvl)
        lvl = np.where(is_nose, nose_lvl, lvl)

        # --- tread top: slabs with staggered cross joints
        phase = _hash_arr(step_i, np.full_like(step_i, 3), seed + 11) * 1.9
        pj = (q + phase) / LANE_W
        pj_i = np.floor(pj)
        pf = pj - pj_i
        tone = (_hash_arr(step_i, pj_i, seed + 23) - 0.5) * 1.7
        tread_lvl = 6.0 + tone + n1 * 1.5 + n2 * 0.6 + wear * 0.45
        tread_lvl = np.where(pf < 0.034, 2.6 + n1 * 0.5, tread_lvl)
        lvl = np.where(is_tread, tread_lvl, lvl)

        # --- step front drop + riser shadow
        drop_lvl = 3.8 + n1 * 1.3 - np.clip(lat, -1.0, 1.0) * 0.55
        riser_lvl = 2.05 + n1 * 0.9 - np.clip(lat, -1.0, 1.0) * 0.45
        lvl = np.where(is_drop, drop_lvl, lvl)
        lvl = np.where(is_riser, riser_lvl, lvl)

        # global cross gradient + centre wear
        lvl = lvl + np.clip(lat, -1.0, 1.0) * 0.62

        # hairline cracks across the treads (world hashed, so no per-cell repeats)
        crack = (_hash_arr(np.floor(s * 6.0), np.floor((q + w * 0.5) * 10.0), seed + 53) > 0.946) \
            & (is_tread | is_drop)
        lvl = np.where(crack, lvl - 2.6, lvl)

        # --- side curbs
        ac = np.abs(q)
        inner = w * 0.5 - CURB_W
        in_curb = ac > inner + 0.032
        cb = (s + np.where(q > 0.0, CURB_BLOCK * 0.5, 0.0)) / CURB_BLOCK
        ci = np.floor(cb)
        cf = cb - ci
        cside = np.where(q > 0.0, 1.0, 0.0)
        ctone = (_hash_arr(ci, cside, seed + 41) - 0.5) * 1.5
        curb_lvl = 6.5 + ctone + n1 * 1.2 + np.clip(lat, -1.0, 1.0) * 0.5
        curb_lvl = np.where(cf < 0.07, 2.3 + n1 * 0.4, curb_lvl)
        curb_lvl = np.where(ac > w * 0.5 - 0.04, 4.3 + n2 * 0.6, curb_lvl)   # outer edge rim
        groove = (ac > inner) & (ac <= inner + 0.032)
        lvl = np.where(in_curb, curb_lvl, lvl)
        lvl = np.where(groove, 2.8 + n1 * 0.5, lvl)

        # moss creeping in from curb joints on the shaded side
        moss_band = (ac > inner - 0.07) & (ac <= inner + 0.09)
        moss = moss_band & (_hash_arr(np.floor(s * 11.0), np.floor(ac * 20.0), seed + 61) > 0.80) \
            & (n2 > -0.05)
        lvl = np.where(moss, 5.9, lvl)

        idx = np.clip(np.rint(lvl + (b - 0.5) * 0.95), 0, len(STONE) - 1).astype(np.int32)
        rgb[sy, sx] = np.asarray(STONE, np.uint8)[idx]
        # moss pixels use the leaf ramp (kept sparse and cold)
        if moss.any():
            my, mx = sy[moss], sx[moss]
            alt = _hash_arr(np.floor(q[moss] * 21.0), np.floor(s[moss] * 9.0), seed + 67) > 0.5
            rgb[my, mx] = np.asarray(LEAF, np.uint8)[np.where(alt, 4, 3)]
        alpha[sy, sx] = 255

        # --- far-edge dark rim (1 px, top boundary row) tightens the silhouette
        surf_full = np.zeros((ch, cw), bool)
        surf_full[sy, sx] = True
        pad = np.pad(surf_full, 1, constant_values=False)
        rim = surf_full & ~pad[:-2, 1:-1]
        ry, rx = np.nonzero(rim)
        if len(ry):
            rgb[ry, rx] = np.asarray(STONE, np.uint8)[1]

    img = Image.fromarray(np.dstack([rgb, alpha]), "RGBA")
    return {"image": img, "anchor": (x0, y0), "signature": ramp_signature(ramp, elev)}


# ------------------------------------------------------------------ output ---
RAMPS_DIR = "assets/forest/ramps"
MANIFEST = "ramps.json"


def make_ramps(root: Path, verbose: bool = True) -> dict:
    """Render every ramp configured in data/forest/forest_map.json."""
    root = Path(root)
    cfg_path = root / "data" / "forest" / "forest_map.json"
    cfg = json.loads(cfg_path.read_text(encoding="utf-8"))
    elev = float(cfg.get("elevation_px", 10.0))
    out_dir = root / RAMPS_DIR
    out_dir.mkdir(parents=True, exist_ok=True)
    manifest: dict = {"elevation_px": elev, "ramps": {}}
    for ramp in cfg.get("ramps", []):
        rid = str(ramp.get("id", "ramp"))
        res = render_ramp(ramp, elev)
        fname = f"{rid}.png"
        res["image"].save(out_dir / fname)
        ax, ay = res["anchor"]
        manifest["ramps"][rid] = {
            "file": fname,
            "anchor": [int(ax), int(ay)],
            "size": [int(res["image"].width), int(res["image"].height)],
            "signature": res["signature"],
        }
        if verbose:
            print(f"[ramp] {rid}: {res['image'].width}x{res['image'].height} anchor=({ax},{ay})")
    (out_dir / MANIFEST).write_text(json.dumps(manifest, ensure_ascii=False, indent=1), encoding="utf-8")
    # tidy stale PNGs from removed ramps
    keep = {str(v["file"]) for v in manifest["ramps"].values()}
    for stale in out_dir.glob("*.png"):
        if stale.name not in keep:
            stale.unlink()
    return manifest
