#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""独立复测 head×S×walk 装扮覆盖层验证图。
不读生成方 manifest/QA_REPORT 的判定，只从 PNG 像素重算：
色板从底表实际提取；对位/橙圈/网格/不遮脸均独立计算。
"""
import hashlib
import json
import sys
from collections import Counter
from pathlib import Path

import numpy as np
from PIL import Image

SRC = Path(r"C:/Users/11265/Doubao/chats/2026-12-16/new-chat-0/art_delivery/gear_head_walk_S")
PROJECT = Path(r"D:/超級混亂")
UNDERLAY = PROJECT / "assets/sprites/hero_walk_S.png"
PRIMARY = SRC / "hero_gear_head_walk_S_0118.png"
ALIAS = SRC / "gear_head_head_walk_S.png"
OUT = PROJECT / "design/gear_head_walk_S_verify.json"

FW, FH, NF = 512, 576, 8
GRID = 3
ORIGIN_X = 1
TIE_COLORS = {(214, 142, 82), (147, 73, 40)}  # #D68E52 橙圈本体 + #934928 阴影边

results = []


def check(name, ok, detail=""):
    results.append({"name": name, "ok": bool(ok), "detail": str(detail)})


def sha12(p):
    return hashlib.sha1(p.read_bytes()).hexdigest()[:12]


def frame(arr, i):
    return arr[:, i * FW:(i + 1) * FW, :]


def main():
    # 1 文件
    check("both files exist", PRIMARY.exists() and ALIAS.exists())
    b1, b2 = PRIMARY.read_bytes(), ALIAS.read_bytes()
    check("alias byte-identical", b1 == b2, f"{len(b1)}B sha1={sha12(PRIMARY)}")

    ov_img = Image.open(PRIMARY)
    check("canvas 4096x576 RGBA", ov_img.size == (4096, 576) and ov_img.mode == "RGBA",
          f"{ov_img.size} {ov_img.mode}")
    base_img = Image.open(UNDERLAY)
    check("underlay 4096x576 RGBA", base_img.size == (4096, 576) and base_img.mode == "RGBA",
          f"{base_img.size} {base_img.mode}")

    ov = np.asarray(ov_img.convert("RGBA"), dtype=np.uint8)
    base = np.asarray(base_img.convert("RGBA"), dtype=np.uint8)

    # 2 alpha 二值
    av = sorted(set(int(v) for v in np.unique(ov[:, :, 3])))
    check("alpha binary 0/255", av == [0, 255], f"values={av}")

    # 3 色板：从底表独立提取
    bm = base[:, :, 3] > 127
    base_palette = {tuple(int(v) for v in p) for p in base[:, :, :3][bm]}
    om = ov[:, :, 3] > 127
    ov_cols = {tuple(int(v) for v in p) for p in ov[:, :, :3][om]}
    oop = ov_cols - base_palette
    check("colours subset of underlay palette", len(ov_cols) <= 64 and not oop,
          f"overlay={len(ov_cols)} base={len(base_palette)} oop={[('#%02X%02X%02X' % c) for c in sorted(oop)]}")

    # 4 3x3 网格完整 + 0 出格（覆盖层）
    ghost = 0
    cells_total = 0
    for r in range(0, FH, GRID):
        for c in range(ORIGIN_X, FW, GRID):
            blk = ov[r:r + GRID, c:c + GRID, :]
            if (blk[:, :, 3] == 0).all():
                continue
            cells_total += 1
            if not (blk == blk[0, 0]).all():
                ghost += 1
    check("3x3 grid intact (overlay)", ghost == 0, f"cells={cells_total} broken={ghost}")

    # 5 底表 3x3 一致率（帧0头部）
    mis = 0
    tot = 0
    bf = frame(base, 0)
    for r in range(0, 200, GRID):
        for c in range(ORIGIN_X, FW, GRID):
            blk = bf[r:r + GRID, c:c + GRID, :]
            if (blk[:, :, 3] == 0).all():
                continue
            tot += 1
            if not (blk == blk[0, 0]).all():
                mis += 1
    check("underlay grid consistency", mis == 0, f"blocks={tot} mismatch={mis}")

    # 6 内容 y 60..518
    ys, xs = np.nonzero(om)
    check("content within y 60..518", ys.min() >= 60 and ys.max() <= 518,
          f"y={ys.min()}..{ys.max()} x={xs.min()}..{xs.max()}")

    # 7 相位 F4=F0 ... F7=F3，4 相位互异
    fr_hashes = []
    for i in range(NF):
        fr_hashes.append(hashlib.sha1(frame(ov, i).tobytes()).hexdigest()[:12])
    dup_ok = all(fr_hashes[i] == fr_hashes[i + 4] for i in range(4))
    uniq = len(set(fr_hashes[:4]))
    check("F4=F0..F7=F3", dup_ok, f"hashes={fr_hashes}")
    check("4 unique phases", uniq == 4, f"unique={uniq}")

    # 8 只画装备：面积占比 + 同格同色巧合
    base_opaque = int(bm.sum())
    ratio = int(om.sum()) / base_opaque
    check("overlay area <10%", ratio < 0.10, f"ratio={ratio*100:.2f}%")
    same = 0
    hit = 0
    for y, x in zip(ys[::7], xs[::7]):  # 抽样加速
        hit += 1
        if tuple(int(v) for v in ov[y, x, :3]) == tuple(int(v) for v in base[y, x, :3]):
            same += 1
    coinci = same / max(1, hit)
    check("same-colour coincidence <=5%", coinci <= 0.05, f"{coinci*100:.2f}%")

    # 9 逐帧对位：覆盖层顶列 == 底表发圈列
    band_rows = []
    tie_rows = []
    for i in range(4):
        of = frame(ov, i)
        # 带身是 ~12 美术格宽（36px），飘带只有 1 格（3px）且 F3 会上扬到带身上方；
        # 所以取「每行不透明宽度 >= 30px」的最小行，才是带身顶列。
        row_widths = (of[:, :, 3] > 127).sum(axis=1)
        band_rows.append(int(np.nonzero(row_widths >= 30)[0].min() // GRID))
        bf = frame(base, i)
        tie_mask = np.zeros(bf.shape[:2], dtype=bool)
        for col in TIE_COLORS:
            tie_mask |= (bf[:, :, :3] == np.array(col, dtype=np.uint8)).all(axis=2)
        ty, tx = np.nonzero(tie_mask & (np.arange(FH)[:, None] < 110))
        tie_rows.append(int(ty.min() // GRID) if len(ty) else -1)
    check("band top row == base tie row", band_rows == tie_rows,
          f"band={band_rows} tie={tie_rows}")

    # 10 橙圈全覆盖：叠加后头部发髻区无橙残留
    comp = ov.copy()
    alpha = (comp[:, :, 3] > 127)
    comp[:, :, :3][alpha] = ov[:, :, :3][alpha]
    # 叠加后：覆盖层不透明处取覆盖层色，其余取底表色
    comp_arr = base.copy()
    comp_arr[alpha] = ov[alpha]
    residue = 0
    for i in range(NF):
        cf = frame(comp_arr, i)[60:100]
        for col in TIE_COLORS:
            residue += int((cf[:, :, :3] == np.array(col, dtype=np.uint8)).all(axis=2).sum())
    check("orange tie fully covered", residue == 0, f"residue px={residue}")

    # 11 不遮脸：覆盖层不压底表肤色/眼白（y>=100 的脸部区暖亮色）
    face_hit = 0
    for y, x in zip(ys, xs):
        if y >= 100:
            bc = tuple(int(v) for v in base[y, x, :3])
            if bc[0] > 180 and bc[1] > 120 and bc[2] > 110:
                face_hit += 1
    check("no face/eye occlusion", face_hit == 0, f"px on face-like colours={face_hit}")

    verdict = "PASS" if all(c["ok"] for c in results) else "FAIL"
    out = {
        "pack": "gear_head_walk_S",
        "verdict": verdict,
        "checks": results,
        "summary": {"total": len(results), "passed": sum(c["ok"] for c in results)},
        "note": "独立复测：色板从底表 PNG 实际提取，对位/橙圈/网格独立重算，不采信生成方 QA_REPORT。",
    }
    OUT.write_text(json.dumps(out, ensure_ascii=False, indent=2), encoding="utf-8")
    for c in results:
        print(("  OK  " if c["ok"] else " FAIL ") + c["name"] + "  " + c["detail"][:90])
    print(f"=== {verdict} {out['summary']['passed']}/{out['summary']['total']} ===")
    return 0 if verdict == "PASS" else 1


if __name__ == "__main__":
    sys.exit(main())
