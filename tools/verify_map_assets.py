#!/usr/bin/env python3
"""独立复测 Doubao 地形资产包（不信任生成方自报指标）。

用法: python -X utf8 tools/verify_map_assets.py [资产目录]
默认目录: C:/Users/11265/Doubao/chats/2026-12-18/new-chat-2
口径与 art-gen-spec-v2-hires.md 6.2 / art-prompt-guardrails.md 一致。
"""
import json
import os
import sys
from collections import deque

import numpy as np
from PIL import Image

DEFAULT_DIR = r"C:\Users\11265\Doubao\chats\2026-12-18\new-chat-2"
ROOT = sys.argv[1] if len(sys.argv) > 1 else DEFAULT_DIR


def rgb(im):
    return np.asarray(im.convert("RGBA"), dtype=np.int16)


def opaque(a):
    return a[:, :, 3] > 127


def metrics(im):
    px = rgb(im)
    alpha = px[:, :, 3]
    m = alpha > 127
    n = int(m.sum())
    if n == 0:
        return dict(colours=0, adj_diff=None, big_jump=None, same_adj=None, isolated=None)
    c = px[:, :, :3][m]
    colours = len({tuple(v) for v in c})
    # 4-neighbour pairs, both opaque
    diffs, same, pairs = 0, 0, 0
    left = m[:, :-1] & m[:, 1:]
    up = m[:-1, :] & m[1:, :]
    for mask, sl_a, sl_b in (
        (left, (slice(None), slice(None, -1)), (slice(None), slice(1, None))),
        (up, (slice(None, -1), slice(None)), (slice(1, None), slice(None))),
    ):
        a = px[:, :, :3][sl_a][mask]
        b = px[:, :, :3][sl_b][mask]
        if len(a):
            d = np.abs(a - b).mean(axis=1)
            diffs += float(d.sum())
            same += int((d == 0).sum())
            pairs += len(d)
    adj = diffs / pairs if pairs else None
    big = float((np.abs(px[:, :, :3][sl_a][mask] - px[:, :, :3][sl_b][mask]).mean(axis=1) > 30).mean()) if pairs else None
    # big_jump needs combined; recompute properly
    all_d = []
    for mask, sl_a, sl_b in (
        (left, (slice(None), slice(None, -1)), (slice(None), slice(1, None))),
        (up, (slice(None, -1), slice(None)), (slice(1, None), slice(None))),
    ):
        a = px[:, :, :3][sl_a][mask]
        b = px[:, :, :3][sl_b][mask]
        if len(a):
            all_d.append(np.abs(a - b).mean(axis=1))
    all_d = np.concatenate(all_d)
    big = float((all_d > 30).mean())
    same_adj = same / pairs if pairs else 0.0
    # isolated opaque pixels: no opaque same-colour 4-neighbour
    col = np.zeros(m.shape, dtype=np.int64)
    uniq = {}
    for idx, v in enumerate(map(tuple, c)):
        pass
    # vectorised labelling of opaque pixels by colour tuple
    labels = np.full(m.shape, -1, dtype=np.int64)
    ys, xs = np.nonzero(m)
    for y, x in zip(ys, xs):
        key = tuple(px[y, x, :3])
        if key not in uniq:
            uniq[key] = len(uniq)
        labels[y, x] = uniq[key]
    isolated = 0
    for y, x in zip(ys, xs):
        lab = labels[y, x]
        ok = False
        if y > 0 and labels[y - 1, x] == lab:
            ok = True
        elif y + 1 < m.shape[0] and labels[y + 1, x] == lab:
            ok = True
        elif x > 0 and labels[y, x - 1] == lab:
            ok = True
        elif x + 1 < m.shape[1] and labels[y, x + 1] == lab:
            ok = True
        if not ok:
            isolated += 1
    return dict(colours=colours, adj_diff=round(adj, 2), big_jump=round(big, 4),
                same_adj=round(same_adj, 4), isolated=round(isolated / n, 4))


def alpha_binary(path):
    a = np.asarray(Image.open(path).convert("RGBA"))[:, :, 3]
    return sorted(set(int(v) for v in np.unique(a)))


def largest_flat_block(im):
    px = rgb(im)
    m = opaque(px)
    labels = {}
    best = 0
    h, w = m.shape
    seen = np.zeros((h, w), bool)
    for y in range(h):
        for x in range(w):
            if not m[y, x] or seen[y, x]:
                continue
            key = tuple(px[y, x, :3])
            q = deque([(y, x)])
            seen[y, x] = True
            x0 = x1 = x
            y0 = y1 = y
            cnt = 0
            while q:
                cy, cx = q.popleft()
                cnt += 1
                x0, x1 = min(x0, cx), max(x1, cx)
                y0, y1 = min(y0, cy), max(y1, cy)
                for ny, nx in ((cy - 1, cx), (cy + 1, cx), (cy, cx - 1), (cy, cx + 1)):
                    if 0 <= ny < h and 0 <= nx < w and m[ny, nx] and not seen[ny, nx] and tuple(px[ny, nx, :3]) == key:
                        seen[ny, nx] = True
                        q.append((ny, nx))
            best = max(best, x1 - x0 + 1, y1 - y0 + 1)
    return best


def tile_cells(atlas, tw, th, cols, rows, gutter, margin):
    out = []
    for r in range(rows):
        for c in range(cols):
            x = margin + c * (tw + gutter)
            y = margin + r * (th + gutter)
            out.append(atlas.crop((x, y, x + tw, y + th)))
    return out


def main():
    report = {"root": ROOT, "checks": [], "verdict": "PASS"}
    def check(name, ok, detail):
        report["checks"].append(dict(name=name, ok=bool(ok), detail=detail))
        if not ok:
            report["verdict"] = "FAIL"

    atlas_path = os.path.join(ROOT, "tileset_atlas.png")
    atlas = Image.open(atlas_path).convert("RGBA")
    check("atlas size 440x168", atlas.size == (440, 168), str(atlas.size))
    cells = tile_cells(atlas, 64, 32, 6, 4, 8, 8)
    names = ["grass_light_a", "grass_light_b", "grass_light_c", "grass_mid_a", "grass_mid_b", "grass_mid_c",
             "grass_dark_a", "grass_dark_b", "grass_dark_c", "wetstone_a", "wetstone_b", "wetstone_c",
             "dirt_a", "dirt_b", "dirt_c", "leaf_a", "leaf_b", "leaf_c", "gravel_a", "gravel_b", "gravel_c",
             "path_corner_a", "path_corner_b", "path_corner_c"]
    tile_rows = []
    for i, (nm, cell) in enumerate(zip(names, cells)):
        mt = metrics(cell)
        block = largest_flat_block(cell)
        ok = (16 <= mt["colours"] <= 28 and 3.0 <= mt["adj_diff"] <= 7.0
              and mt["big_jump"] <= 0.12 and mt["same_adj"] >= 0.55
              and mt["isolated"] <= 0.05 and block <= 32)
        tile_rows.append(dict(name=nm, **mt, block=block, pass_=ok))
    check("24 tiles all PASS", all(t["pass_"] for t in tile_rows),
          "fails=" + ",".join(t["name"] for t in tile_rows if not t["pass_"]))
    report["tiles"] = tile_rows

    seam = Image.open(os.path.join(ROOT, "seam_check.png")).convert("RGBA")
    check("seam_check 256x128", seam.size == (256, 128), str(seam.size))
    # internal transparent holes = transparent pixels not connected to border
    pm = opaque(rgb(seam))
    h, w = pm.shape
    trans = ~pm
    seen = np.zeros_like(trans)
    q = deque()
    for x in range(w):
        for y in (0, h - 1):
            if trans[y, x]: seen[y, x] = True; q.append((y, x))
    for y in range(h):
        for x in (0, w - 1):
            if trans[y, x]: seen[y, x] = True; q.append((y, x))
    while q:
        cy, cx = q.popleft()
        for ny, nx in ((cy-1,cx),(cy+1,cx),(cy,cx-1),(cy,cx+1)):
            if 0 <= ny < h and 0 <= nx < w and trans[ny,nx] and not seen[ny,nx]:
                seen[ny,nx] = True; q.append((ny,nx))
    holes = int((trans & ~seen).sum())
    check("seam no internal hole", holes == 0, f"holes={holes}")

    manifest = json.load(open(os.path.join(ROOT, "manifest.json"), encoding="utf-8"))
    objs = []
    for o in manifest["objects"]:
        p = os.path.join(ROOT, o["file"])
        im = Image.open(p).convert("RGBA")
        mt = metrics(im)
        ok = (im.size == tuple(o["size"]) and mt["colours"] <= 28
              and mt["same_adj"] >= 0.55 and mt["isolated"] <= 0.05)
        objs.append(dict(name=o["name"], size=list(im.size), **mt, pass_=ok))
    check("21 objects PASS", len(objs) == 21 and all(o["pass_"] for o in objs),
          "fails=" + ",".join(o["name"] for o in objs if not o["pass_"]))
    report["objects"] = objs

    for nm, fn in (("rune_ring", "rune_ring.png"), ("spawn_marker", "spawn_marker.png")):
        im = Image.open(os.path.join(ROOT, fn)).convert("RGBA")
        mt = metrics(im)
        check(f"{nm} alpha binary", set(np.unique(np.asarray(im)[:, :, 3])) <= {0, 255}, str(alpha_binary(os.path.join(ROOT, fn))[:8]))
        report[nm] = dict(size=list(im.size), **mt)

    check("atlas alpha binary", set(np.unique(np.asarray(atlas)[:, :, 3])) <= {0, 255}, str(alpha_binary(atlas_path)[:8]))
    check("all object alpha binary", all(len(alpha_binary(os.path.join(ROOT, o["file"]))) <= 2 for o in manifest["objects"]), "count=" + str(len(manifest["objects"])))

    out = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "design", "map_assets_verify.json")
    with open(out, "w", encoding="utf-8") as f:
        json.dump(report, f, ensure_ascii=False, indent=1)
    print("VERDICT:", report["verdict"])
    for c in report["checks"]:
        print(("PASS " if c["ok"] else "FAIL ") + c["name"] + " :: " + c["detail"])
    print("report ->", os.path.abspath(out))
    return 0 if report["verdict"] == "PASS" else 1


if __name__ == "__main__":
    sys.exit(main())
