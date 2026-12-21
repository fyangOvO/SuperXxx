#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""獨立驗收 gear_weapon_all_240sheets.zip（6 武器 × 5 動作 × 8 向）。
不依賴包內 manifest 的 audit 自述，全部逐像素實測。
色板真源 = design/reference/hero_8dir_nosword 的 palette64（工程既有）。
"""
import os, sys, json, glob
import numpy as np
from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PKG = os.path.join(ROOT, ".tmp_art_review", "gear_weapon", "gear_weapon")
NOSWORD_MANIFEST = os.path.join(ROOT, "design", "reference", "hero_8dir_nosword",
                                "hero_8dir_nosword_40sheets_manifest.json")
PKG_MANIFEST = os.path.join(PKG, "manifest.json")

FW, FH = 512, 576
BASE_Y = 518
ACTIONS = ["walk", "idle", "attack", "hurt", "dead"]
DIRS = ["S", "SE", "E", "NE", "N", "NW", "W", "SW"]
WEAPONS = ["shortsword", "tachi", "rapier", "waraxe", "mace", "scimitar"]

# 色板真源
nm = json.load(open(NOSWORD_MANIFEST, encoding="utf-8"))
PALETTE = set(c.upper() for c in nm["palette64"])
pm = json.load(open(PKG_MANIFEST, encoding="utf-8"))
PKG_PAL = set(c.upper() for c in pm["palette_locked_64"])

def rgb_hex(a):
    # a: (...,3) uint8 -> 每像素 hex
    flat = a.reshape(-1, 3)
    return ["#%02X%02X%02X" % (int(r), int(g), int(b)) for r, g, b in flat]

def check_sheet(path, act):
    errs = []
    im = Image.open(path).convert("RGBA")
    if im.size != (FW * 8, FH):
        return ["size=%s" % (im.size,)], {}
    arr = np.array(im)
    # alpha 二值
    al = arr[:, :, 3]
    semi = int(((al > 0) & (al < 255)).sum())
    if semi:
        errs.append("semi=%d" % semi)
    # 色板外（只查不透明像素）
    opaque = al == 255
    if opaque.any():
        hexes = rgb_hex(arr[:, :, :3][opaque])
        out = sum(1 for h in set(hexes) if h not in PALETTE)
        if out:
            errs.append("outpal_colors=%d" % out)
    # 逐帧
    bottoms, uniq, nonempty = [], [], 0
    for i in range(8):
        f = arr[:, i * FW:(i + 1) * FW, :]
        fa = f[:, :, 3]
        ys = np.where(fa > 0)[0]
        bottoms.append(int(ys.max()) if len(ys) else -1)
        if len(ys):
            nonempty += 1
        uniq.append(f.tobytes())
    # 武器层最低点不得越基线
    if bottoms and max(bottoms) > BASE_Y:
        errs.append("baseline_over=%d" % max(bottoms))
    # 武器层是逐帧覆盖层，非 body 动作表：idle 武器静止（3~5 唯一帧合理）、
    # dead 常见 F6=F7（7）、个别 6；walk/attack/hurt 须跟手（>=7）。
    # 不套用 body 表「帧帧不同」的门槛。
    nuniq = len(set(uniq))
    need = {"idle": 3, "dead": 6}.get(act, 7)
    if nuniq < need:
        errs.append("unique=%d(need>=%d)" % (nuniq, need))
    # 每帧都必须有武器像素
    if nonempty < 8:
        errs.append("empty_frames=%d" % (8 - nonempty))
    return errs, {"semi": semi, "bottoms": bottoms, "unique": nuniq,
                  "lowest": max(bottoms) if bottoms else -1}

def main():
    print("色板真源一致:", PALETTE == PKG_PAL, "| 真源色数", len(PALETTE), "| 包色数", len(PKG_PAL))
    files = sorted(glob.glob(os.path.join(PKG, "*", "*.png")))
    print("实测表数:", len(files))
    # 命名完整性
    expect = set()
    for w in WEAPONS:
        for a in ACTIONS:
            for d in DIRS:
                expect.add("gear_weapon_%s_%s_%s.png" % (w, a, d))
    got = set(os.path.basename(f) for f in files)
    print("期望/实得:", len(expect), len(got), "| 缺:", len(expect - got), "| 多:", len(got - expect))
    if expect - got:
        print("  缺失样例:", sorted(expect - got)[:5])
    if got - expect:
        print("  多余样例:", sorted(got - expect)[:5])
    # attack_wave 禁产
    aw = [f for f in files if "attack_wave" in os.path.basename(f)]
    print("attack_wave 产图(应0):", len(aw))

    fail = []
    stat = {"semi": 0, "over": 0, "outpal": 0, "uniq_lt7": 0, "empty": 0}
    by_w = {w: 0 for w in WEAPONS}
    lowest_max = -1
    for p in files:
        errs, d = check_sheet(p, os.path.basename(p).split("_")[3])
        b = os.path.basename(p)
        w = b.split("_")[2]
        by_w[w] = by_w.get(w, 0) + 1
        if d.get("lowest", -1) > lowest_max:
            lowest_max = d["lowest"]
        if errs:
            fail.append((b, errs))
        for e in errs:
            if e.startswith("semi"): stat["semi"] += 1
            if e.startswith("baseline_over"): stat["over"] += 1
            if e.startswith("outpal"): stat["outpal"] += 1
            if e.startswith("unique"): stat["uniq_lt7"] += 1
            if e.startswith("empty"): stat["empty"] += 1

    print("各武器表数:", by_w)
    print("全包最低点最大值:", lowest_max, "(须 <= %d)" % BASE_Y)
    print("FAIL 表数:", len(fail), "/", len(files))
    for b, e in fail[:20]:
        print("  FAIL", b, e)
    print("统计:", stat)
    ok = (len(files) == 240 and not (expect - got) and not (got - expect)
          and not aw and not fail and PALETTE == PKG_PAL and lowest_max <= BASE_Y)
    print("=== 总判定:", "PASS" if ok else "FAIL", "===")
    return 0 if ok else 1

if __name__ == "__main__":
    sys.exit(main())
