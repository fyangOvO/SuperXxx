#!/usr/bin/env python3
"""Generate the 7 element icons (plate + glyph) for Crystal Survivors.

Spec      : docs/studio/04-asset-spec.md §1.1 / §1.2 / §1.6 (v1.1, 2026-12-24)
Decision  : R-4 = A 案（符號固定白，不跟 LUT）、R-8 = 兩層 14 檔（底板 7 + glyph 7）
Design    : 24x24 logical grid -> NEAREST 3x -> 72x72 PNG (RGBA8, binary alpha, <=12 colours)
Palette   : glyph #E4ECEF + highlight #FFFFFF | plate #17212B | rim #9FB3C8 | outline #090E13
Outputs   : assets/ui/icon_elem_<el>.png            (plate, 7 files)
            assets/ui/icon_elem_<el>_glyph.png      (glyph, 7 files)
            assets/ui/manifest.json                 (+14 entries, merged in place)
            design/reference/2026-12-24_elem-icons/QA.json          (quantified QA)
            design/ui-export/icon_elem_contact.png                  (contact sheet)

Self-authored, deterministic, rerunnable (no RNG, no third-party pixels).
"""
from __future__ import annotations

import json
from datetime import date
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[1]
UI = ROOT / "assets" / "ui"
EXPORT = ROOT / "design" / "ui-export"
REF = ROOT / "design" / "reference" / "2026-12-24_elem-icons"

G = 24      # logical grid
S = 3       # bake scale -> 72x72
XPIX = np.arange(G) + 0.5
YS = np.arange(G) + 0.5
XS, YS = np.meshgrid(XPIX, YS)      # pixel-centre coordinates

C = {
    "glyph":   (228, 236, 239, 255),   # #E4ECEF  text
    "hi":      (255, 255, 255, 255),   # #FFFFFF
    "plate":   (23, 33, 43, 255),      # #17212B  night
    "rim":     (159, 179, 200, 255),   # #9FB3C8  muted_hi
    "outline": (9, 14, 19, 255),       # #090E13  void
}

ELEMENTS = ["wind", "fire", "ice", "thunder", "poison", "light", "dark"]
NOTE_ZH = {
    "wind": "風", "fire": "火", "ice": "冰", "thunder": "雷",
    "poison": "毒", "light": "光", "dark": "暗",
}
GLYPH_ZH = {
    "wind": "三旋弧", "fire": "雙尖焰", "ice": "六角結晶", "thunder": "鋸齒閃電",
    "poison": "三角毒滴＋氣泡", "light": "八芒星", "dark": "缺口月牙＋星點",
}


# --------------------------------------------------------------------------- #
# primitives
# --------------------------------------------------------------------------- #
def blank() -> np.ndarray:
    return np.zeros((G, G, 4), dtype=np.uint8)


def chamfer_mask(inset: int, ch: int) -> np.ndarray:
    """Chamfered-square mask (same formula as tools/gen_pixel_ui.py)."""
    ys, xs = np.mgrid[0:G, 0:G]
    x0, y0, x1, y1 = inset, inset, G - 1 - inset, G - 1 - inset
    ok = (xs >= x0) & (xs <= x1) & (ys >= y0) & (ys <= y1)
    if ch > 0:
        ok &= (xs - x0) + (ys - y0) >= ch
        ok &= (x1 - xs) + (ys - y0) >= ch
        ok &= (xs - x0) + (y1 - ys) >= ch
        ok &= (x1 - xs) + (y1 - ys) >= ch
    return ok


def spans(rows: dict[int, list[tuple[int, int]]]) -> np.ndarray:
    """Row -> list of inclusive x spans."""
    m = np.zeros((G, G), dtype=bool)
    for y, segs in rows.items():
        for x0, x1 in segs:
            m[y, x0:x1 + 1] = True
    return m


def disk(cx: float, cy: float, r: float) -> np.ndarray:
    return (XS - cx) ** 2 + (YS - cy) ** 2 <= r * r


def sweep(points: list[tuple[float, float]], r0: float, r1: float) -> np.ndarray:
    """Tapered round-capped stroke along a polyline (union of disks)."""
    pts = np.asarray(points, dtype=np.float64)
    seg = np.diff(pts, axis=0)
    seg_len = np.hypot(seg[:, 0], seg[:, 1])
    total = float(seg_len.sum())
    steps = max(64, int(total * 24))
    acc = np.zeros((G, G), dtype=bool)
    for i in range(steps + 1):
        t = i / steps
        d = t * total
        k, rem = 0, d
        while k < len(seg_len) - 1 and rem > seg_len[k]:
            rem -= seg_len[k]
            k += 1
        u = 0.0 if seg_len[k] == 0 else rem / seg_len[k]
        x = pts[k, 0] + seg[k, 0] * u
        y = pts[k, 1] + seg[k, 1] * u
        r = r0 + (r1 - r0) * t
        acc |= (XS - x) ** 2 + (YS - y) ** 2 <= r * r
    return acc


def curve(p0, p1, p2, n: int = 64) -> list[tuple[float, float]]:
    """Quadratic Bezier, sampled densely (pixel-centre coordinate space)."""
    t = (np.linspace(0.0, 1.0, n))[:, None]
    p0, p1, p2 = (np.asarray(p, dtype=np.float64) for p in (p0, p1, p2))
    pts = (1 - t) ** 2 * p0 + 2 * (1 - t) * t * p1 + t ** 2 * p2
    return [tuple(x) for x in pts]


def stroke_taper(pts, r_body: float = 0.78, r_tip: float = 0.5, split: float = 0.72) -> np.ndarray:
    """Constant-width body, then a tapered tip (used by the wind arcs)."""
    k = max(2, int(len(pts) * split))
    m = sweep(pts[:k], r_body, r_body)
    m |= sweep(pts[k - 1:], r_body, r_tip)
    return m


def rect(x0: int, y0: int, w: int, h: int) -> np.ndarray:
    m = np.zeros((G, G), dtype=bool)
    m[y0:y0 + h, x0:x0 + w] = True
    return m


# --------------------------------------------------------------------------- #
# plate (7 identical files, 3 colours)
# --------------------------------------------------------------------------- #
def plate() -> np.ndarray:
    """22x22 chamfered plate: 1px #090E13 outline + 1px #9FB3C8 rim + #17212B body."""
    a = blank()
    outer = chamfer_mask(1, 2)     # 22x22, corners cut 2
    rim = chamfer_mask(2, 1)       # 20x20
    body = chamfer_mask(3, 1)      # 18x18
    a[outer & ~rim] = C["outline"]
    a[rim & ~body] = C["rim"]
    a[body] = C["plate"]
    return a


# --------------------------------------------------------------------------- #
# glyphs — each returns a 24x24 RGBA array, safe area = indices 1..22
# --------------------------------------------------------------------------- #
def glyph_wind() -> np.ndarray:
    """三旋弧：3 條 2px 弧，由左下往右上捲，右端收尖（弧長 10／8／6）."""
    a = blank()
    arcs = [
        ((4.0, 10.0), (8.0, 8.4), (13.0, 5.0)),    # long  10
        ((5.0, 16.0), (9.0, 14.6), (12.0, 12.0)),  # mid    8
        ((9.0, 21.0), (12.0, 20.2), (15.0, 18.0)), # short  6
    ]
    m = np.zeros((G, G), dtype=bool)
    for p0, p1, p2 in arcs:
        m |= stroke_taper(curve(p0, p1, p2), 0.92, 0.58)
    a[m] = C["glyph"]
    return a


def glyph_fire() -> np.ndarray:
    """雙尖火焰：外焰 14px 高、2 尖；內焰 6px 亮階；右上 2 顆 2x2 火星."""
    a = blank()
    outer = spans({
        3:  [(9, 10)],            # main tip (tall, leans left)
        4:  [(9, 11)],
        5:  [(8, 11)],
        6:  [(8, 12)],
        7:  [(7, 12), (15, 16)],  # second tip starts (deeper V notch)
        8:  [(7, 13), (14, 17)],
        9:  [(6, 13), (14, 17)],
        10: [(6, 17)],            # notch closes
        11: [(5, 17)],
        12: [(5, 17)],
        13: [(5, 16)],
        14: [(6, 15)],
        15: [(7, 14)],
        16: [(8, 13)],
        17: [(10, 12)],
    })
    core = spans({
        10: [(11, 12)],
        11: [(11, 12)],
        12: [(10, 13)],
        13: [(10, 12)],
        14: [(11, 12)],
    })
    a[outer] = C["glyph"]
    a[core] = C["hi"]
    a[rect(17, 3, 2, 2)] = C["hi"]          # 2 sparks, upper-right
    a[rect(19, 7, 2, 2)] = C["glyph"]
    return a


def glyph_ice() -> np.ndarray:
    """六角結晶：中心 4x4，6 條 2px 射線（長 6），端點各 2x2."""
    a = blank()
    cx = cy = 12.0
    rays = []
    for k in range(6):
        ang = np.deg2rad(90 * 0 + 90 + k * 60)      # 90°=down(screen), 6 dirs step 60°
        dx, dy = np.cos(ang), np.sin(ang)
        rays.append(((cx + dx * 6.0, cy + dy * 6.0), dx, dy))
    m = np.zeros((G, G), dtype=bool)
    for (ex, ey), dx, dy in rays:
        m |= sweep([(cx, cy), (ex, ey)], 0.75, 0.75)     # 2px wide
    ends = np.zeros((G, G), dtype=bool)
    for (ex, ey), dx, dy in rays:
        x0 = int(round(ex - 0.5 - 0.5))
        y0 = int(round(ey - 0.5 - 0.5))
        ends |= rect(x0, y0, 2, 2)
    a[m | ends] = C["glyph"]
    a[rect(10, 10, 4, 4)] = C["hi"]
    return a


def glyph_thunder() -> np.ndarray:
    """鋸齒閃電：3 折鋸齒，寬 3px、縱向 14px，右上～左下走向."""
    a = blank()
    pts = [(16.0, 4.5), (9.4, 10.6), (14.0, 11.0), (8.6, 18.0)]
    m = sweep(pts, 1.68, 1.45)
    a[m] = C["glyph"]
    hi = sweep([(15.0, 5.2), (10.4, 9.9)], 0.62, 0.52)
    a[hi & m] = C["hi"]
    return a


def glyph_poison() -> np.ndarray:
    """三角毒滴 ＋ 2 氣泡：滴高 10px、底 8px；左上 2 顆 2x2 氣泡."""
    a = blank()
    drop = spans({
        7:  [(11, 12)],
        8:  [(11, 12)],
        9:  [(10, 13)],
        10: [(10, 13)],
        11: [(9, 14)],
        12: [(9, 14)],
        13: [(8, 15)],
        14: [(7, 16)],
        15: [(7, 16)],
        16: [(8, 15)],
        17: [(10, 13)],
    })
    a[drop] = C["glyph"]
    hi = spans({8: [(11, 11)], 9: [(10, 10)], 10: [(10, 10)], 11: [(9, 9)]})
    a[hi & drop] = C["hi"]
    a[rect(5, 5, 2, 2)] = C["glyph"]
    a[rect(8, 2, 2, 2)] = C["glyph"]
    return a


def glyph_light() -> np.ndarray:
    """八芒星：4 長（12px）＋4 短（6px），中心 4x4，外圍 1px 光暈像素簇."""
    a = blank()
    cx = cy = 12.0
    m = np.zeros((G, G), dtype=bool)
    for ang, ln, r0, r1 in [(90, 6.0, 1.15, 0.35), (270, 6.0, 1.15, 0.35),
                            (0, 6.0, 1.15, 0.35), (180, 6.0, 1.15, 0.35),
                            (45, 3.2, 1.00, 0.80), (135, 3.2, 1.00, 0.80),
                            (225, 3.2, 1.00, 0.80), (315, 3.2, 1.00, 0.80)]:
        rad = np.deg2rad(ang)
        ex, ey = cx + np.cos(rad) * ln, cy + np.sin(rad) * ln
        m |= sweep([(cx, cy), (ex, ey)], r0, r1)
    a[m] = C["glyph"]
    a[rect(10, 10, 4, 4)] = C["hi"]
    for gx, gy in [(7, 7), (7, 16), (16, 7), (16, 16)]:   # 4 corner sparkles (1px glow)
        if not m[gy, gx]:
            a[gy, gx] = C["glyph"]
    return a


def glyph_dark() -> np.ndarray:
    """缺口月牙 ＋ 1 星點：月牙開口朝右上，右上一顆 2x2 點."""
    a = blank()
    outer = disk(11.5, 12.0, 8.2)
    inner = disk(16.2, 8.6, 7.4)
    cres = outer & ~inner
    a[cres] = C["glyph"]
    a[rect(17, 4, 2, 2)] = C["hi"]
    return a


GLYPHS = {
    "wind": glyph_wind, "fire": glyph_fire, "ice": glyph_ice, "thunder": glyph_thunder,
    "poison": glyph_poison, "light": glyph_light, "dark": glyph_dark,
}


# --------------------------------------------------------------------------- #
# output + QA
# --------------------------------------------------------------------------- #
def upscale(a: np.ndarray) -> Image.Image:
    im = Image.fromarray(a, mode="RGBA")
    return im.resize((G * S, G * S), Image.Resampling.NEAREST)


def hexc(rgb) -> str:
    return "#%02X%02X%02X" % tuple(int(v) for v in rgb[:3])


def lum(hexs: str) -> float:
    h = hexs.lstrip("#")
    r, g, b = (int(h[i:i + 2], 16) / 255.0 for i in (0, 2, 4))
    f = lambda c: c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4
    return 0.2126 * f(r) + 0.7152 * f(g) + 0.0722 * f(b)


def contrast(a: str, b: str) -> float:
    la, lb = lum(a), lum(b)
    hi, lo = max(la, lb), min(la, lb)
    return round((hi + 0.05) / (lo + 0.05), 2)


def qa(path: Path, kind: str) -> dict:
    a = np.asarray(Image.open(path).convert("RGBA"))
    op = a[..., 3] == 255
    colors = sorted({hexc(p) for p in a[op][:, :3]})
    blk = a.reshape(G, S, G, S, 4).transpose(0, 2, 1, 3, 4).reshape(G, G, S * S, 4)
    return {
        "kind": kind,
        "size": [int(a.shape[1]), int(a.shape[0])],
        "semi": int(((a[..., 3] > 0) & (a[..., 3] < 255)).sum()),
        "opaque": int(op.sum()),
        "colors": len(colors),
        "color_list": colors,
        "bake3": bool((blk.max(axis=2) == blk.min(axis=2)).all()),
        "border_clear": bool((a[0:3].max() == 0) and (a[-3:].max() == 0)
                             and (a[:, 0:3].max() == 0) and (a[:, -3:].max() == 0)),
        "glyph_ratio": round(float(op.sum()) / (G * S * G * S), 4),
    }


def update_manifest(names: list[tuple[str, str]]) -> int:
    mp = UI / "manifest.json"
    data = json.loads(mp.read_text(encoding="utf-8"))
    for fname, note in names:
        data["textures"][fname] = {"size": [G * S, G * S], "baked_scale": S, "note": note}
    mp.write_text(json.dumps(data, ensure_ascii=False, indent=2), encoding="utf-8")
    return len(data["textures"])


def contact_sheet(comps: dict[str, Image.Image]) -> Path:
    """Per-element strip: plate | glyph | plate+glyph on moss / panel / slate."""
    bg = [(82, 98, 78, 255), (13, 22, 31, 255), (52, 67, 75, 255)]
    lab = [(136, 242, 179), (255, 140, 64), (140, 217, 255), (255, 235, 102),
           (179, 255, 115), (255, 250, 184), (158, 115, 230)]
    zoom = 2                      # 72 -> 144 display
    cell = G * S * zoom
    pad, head, rowh = 16, 34, cell + 34
    cols = 6
    W = pad + 2 * (cell + pad) + cols * (cell + pad) + pad
    H = head + len(ELEMENTS) * rowh + pad + 26
    sheet = Image.new("RGBA", (W, H), (34, 42, 50, 255))
    d = ImageDraw.Draw(sheet)
    try:
        f = ImageFont.load_default(size=16)
        fb = ImageFont.load_default(size=18)
    except TypeError:              # very old Pillow
        f = fb = ImageFont.load_default()
    d.text((pad, 8), "element icons 24x24 x3 (72px)  |  plate | glyph | plate+glyph on moss / panel / slate",
           fill=(228, 236, 239), font=fb)
    for i, el in enumerate(ELEMENTS):
        y = head + i * rowh
        d.text((pad, y), el, fill=lab[i], font=f)
        x = pad
        for img in (comps[f"{el}"], comps[f"{el}_glyph"]):
            sheet.alpha_composite(img, (x, y + 22))
            x += cell + pad
        comp = comps[f"{el}_full"]
        for k, b in enumerate(bg):
            box = Image.new("RGBA", (cell, cell), b)
            box.alpha_composite(comp)
            d.text((x, y), ["moss #52624E", "panel #0D161F", "slate #34434B"][k][:10],
                   fill=(150, 165, 175), font=f)
            sheet.alpha_composite(box, (x, y + 22))
            x += cell + pad
    d.text((pad, H - 24), "tools/gen_ui_icons.py  ·  spec docs/studio/04-asset-spec.md §1 (v1.1)  ·  A 案 glyph #E4ECEF",
           fill=(120, 135, 145), font=f)
    outp = EXPORT / "icon_elem_contact.png"
    EXPORT.mkdir(parents=True, exist_ok=True)
    sheet.save(outp)
    return outp


def main() -> None:
    UI.mkdir(parents=True, exist_ok=True)
    REF.mkdir(parents=True, exist_ok=True)

    pl = plate()
    manifest_notes: list[tuple[str, str]] = []
    report: dict = {
        "generated": date(2026, 12, 24).isoformat(),
        "generator": "tools/gen_ui_icons.py",
        "spec": "docs/studio/04-asset-spec.md §1.1/§1.2/§1.6 (v1.1)",
        "decisions": {"R-4": "A 案 glyph #E4ECEF", "R-8": "兩層 14 檔 (plate + glyph)"},
        "files": {},
        "contrast": {
            "glyph_on_plate": contrast("#E4ECEF", "#17212B"),
            "rim_on_moss": contrast("#9FB3C8", "#52624E"),
            "rim_on_panel": contrast("#9FB3C8", "#0D161F"),
            "rim_on_slate_hi": contrast("#9FB3C8", "#34434B"),
            "rim_on_plate": contrast("#9FB3C8", "#17212B"),
            "plate_on_moss": contrast("#17212B", "#52624E"),
        },
    }

    comps: dict[str, Image.Image] = {}
    for el in ELEMENTS:
        name = f"icon_elem_{el}.png"
        im = upscale(pl)
        im.save(UI / name, optimize=True)
        report["files"][name] = qa(UI / name, "plate")
        manifest_notes.append((name, f"元素圖標底板：{NOTE_ZH[el]}（24×24 ×3，A 案，R-8 兩層）"))
        comps[el] = im

        gname = f"icon_elem_{el}_glyph.png"
        ga = GLYPHS[el]()
        assert ga[..., 3].max() > 0, f"empty glyph: {el}"
        gim = upscale(ga)
        gim.save(UI / gname, optimize=True)
        report["files"][gname] = qa(UI / gname, "glyph")
        outside = int(((ga[..., 3] > 0) & (pl[..., 3] == 0)).sum())
        report["files"][gname]["glyph_outside_plate_px"] = outside
        manifest_notes.append((gname, f"元素圖標符號：{GLYPH_ZH[el]}（24×24 ×3，固定 #E4ECEF）"))
        comps[f"{el}_glyph"] = gim

        full = im.copy()
        full.alpha_composite(gim)
        comps[f"{el}_full"] = full

    n_tex = update_manifest(manifest_notes)
    report["manifest_textures"] = n_tex
    (REF / "QA.json").write_text(json.dumps(report, ensure_ascii=False, indent=2), encoding="utf-8")
    cp = contact_sheet(comps)

    # ---- console summary ----
    bad = 0
    for k, v in report["files"].items():
        ok = (v["size"] == [72, 72] and v["semi"] == 0 and v["colors"] <= 32
              and v["bake3"] and v["border_clear"]
              and (v["kind"] == "plate"
                   or (v["glyph_ratio"] >= 0.06 and v.get("glyph_outside_plate_px", 0) == 0)))
        bad += 0 if ok else 1
        print(f"{'OK ' if ok else 'BAD'} {k:32s} size={v['size']} semi={v['semi']} "
              f"colors={v['colors']:2d} bake3={v['bake3']} border={v['border_clear']} "
              f"ratio={v['glyph_ratio']}")
    print("contrast:", report["contrast"])
    print(f"files={len(report['files'])} bad={bad} manifest_textures={n_tex}")
    print("contact:", cp.relative_to(ROOT))


if __name__ == "__main__":
    main()
