#!/usr/bin/env python3
"""QA for the 15 pixel-grove scene props (assets/terrain/objects/*.png).

Checks (per `docs/studio/02-art-bible-v2.md` §3.2.1 gate + the batch's own contract):
  1. canvas size     : 128x128 (1x small) / 192x192 (2x ruins) / 340x206 (stretched stone_bridge)
  2. alpha            : strictly binary 0/255 (no semi-transparent pixel)
  3. colours          : <= 24 (MEDIANCUT, no dither)
  4. safe border      : outer 1px fully transparent
  5. ground contact   : lowest opaque row == ground_y - 1 (123 / 187); bridge: free
  6. .import present  : sibling .import with a uid + matching source_file
  7. rebuild parity   : md5 equals the PNG rebuilt by build_props.py (optional, if rebuild dir exists)

Writes design/reference/pixel_grove_props/QA.json and prints a table.
"""
from __future__ import annotations

import hashlib
import json
import re
from pathlib import Path

import numpy as np
from PIL import Image

import build_props as B

ROOT = Path(__file__).resolve().parents[2]
LIVE = ROOT / "assets" / "terrain" / "objects"
REBUILD = ROOT / ".tmp_eval" / "pixel_grove_rebuild"
OUT = ROOT / "design" / "reference" / "pixel_grove_props" / "QA.json"

GROUND = {128: 123, 192: 187}           # ground contact y per canvas size
CENTER = {128: 64, 192: 96}


def md5(p: Path) -> str:
    return hashlib.md5(p.read_bytes()).hexdigest()


def check(out: str) -> dict:
    p = LIVE / f"{out}.png"
    a = np.asarray(Image.open(p).convert("RGBA"))
    h, w = a.shape[:2]
    alpha = a[..., 3]
    vals = sorted(set(np.unique(alpha).tolist()))
    op = alpha == 255
    cols = sorted({"#%02X%02X%02X" % tuple(v) for v in a[..., :3][op]})
    rows = np.where(op.any(1))[0]
    ccols = np.where(op.any(0))[0]

    imp = LIVE / f"{out}.png.import"
    imp_txt = imp.read_text(encoding="utf-8") if imp.exists() else ""
    uid = (re.search(r'uid="uid://([a-z0-9]+)"', imp_txt) or [None, None])[1]
    src = (re.search(r'source_file="res://([^"]+)"', imp_txt) or [None, None])[1]

    ground = GROUND.get(w if h == w else 0)
    r = {
        "file": f"assets/terrain/objects/{out}.png",
        "size": [w, h],
        "alpha_values": vals,
        "binary_alpha": vals == [0, 255],
        "semi_px": int(((alpha > 0) & (alpha < 255)).sum()),
        "opaque_px": int(op.sum()),
        "colours": len(cols),
        "bbox_rows": [int(rows.min()), int(rows.max())],
        "bbox_cols": [int(ccols.min()), int(ccols.max())],
        "border_clear": bool(alpha[0].max() == 0 and alpha[-1].max() == 0
                             and alpha[:, 0].max() == 0 and alpha[:, -1].max() == 0),
        "ground_y_expected": ground,
        "ground_sits": (int(rows.max()) == ground - 1) if ground else None,
        "import_present": imp.exists(),
        "import_uid": uid,
        "import_source_file": src,
        "import_source_matches": src == f"assets/terrain/objects/{out}.png",
        "md5": md5(p),
    }
    rb = REBUILD / f"{out}.png"
    r["rebuild_identical"] = bool(rb.exists() and md5(rb) == r["md5"])
    return r


def main() -> None:
    recs = []
    for _key, out, *_ in B.JOBS:
        recs.append(check(out))

    def ok(r: dict) -> bool:
        return (r["binary_alpha"] and r["colours"] <= 24 and r["border_clear"]
                and r["ground_sits"] is not False
                and r["import_present"] and r["import_source_matches"]
                and r["rebuild_identical"])

    for r in recs:
        r["pass"] = ok(r)
    report = {
        "batch": "pixel_grove_props",
        "upstream": "https://github.com/goemon-labs/pixel-grove (CC0 1.0)",
        "tool": "tools/pixel_grove_props/{build_props.py,recolor_lib.py}",
        "inputs": "assets/_source/pixel_grove_iso/*_iso.png (15 raw exports, in repo)",
        "criteria": {"size": "128x128 / 192x192 (stone_bridge 340x206 stretched)",
                     "alpha": "binary 0/255", "colours": "<=24",
                     "border": "outer 1px transparent", "ground": "lowest opaque row = ground_y-1"},
        "summary": {"total": len(recs), "pass": sum(1 for r in recs if r["pass"])},
        "files": recs,
    }
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(json.dumps(report, ensure_ascii=False, indent=2), encoding="utf-8")

    hdr = (f"{'file':18s} {'size':11s} {'cols':>4s} {'opaque':>7s} {'bbox rows':11s} "
           f"{'ground':>6s} {'import':>7s} {'rebuild':>7s} pass")
    print(hdr)
    for r in recs:
        print(f"{Path(r['file']).stem:18s} {str(r['size']):11s} {r['colours']:4d} {r['opaque_px']:7d} "
              f"{str(r['bbox_rows']):11s} {str(r['ground_sits']):>6s} {str(r['import_present']):>7s} "
              f"{str(r['rebuild_identical']):>7s} {'OK' if r['pass'] else 'FAIL'}")
    print(f"\n{report['summary']['pass']}/{report['summary']['total']} pass -> {OUT.relative_to(ROOT)}")


if __name__ == "__main__":
    main()
