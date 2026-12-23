#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""独立复测 gear_batch_wave_weapon：48 张 attack_wave 武器层 + 8 张无剑底板。

不采信生成方 QA/manifest 判定，关键独立核验：
- alpha_composite(无剑底板A, 武器层L) == 含剑底表B（逐像素），B 直接取游戏仓已验收 hero_attack_wave_{DIR}.png
- shortsword 合成 == 交付含剑底表（逐像素）
- L 只落在 (B != A) 的像素集合
- 无剑底板 F7 == hero_idle_nosword_{DIR}.png F0
不读生成方 QA 结论；色板从底表实提。
"""
import hashlib
import json
import sys
from pathlib import Path

import numpy as np
from PIL import Image

DELIV = Path(r"C:/Users/11265/Doubao/chats/2026-12-16/new-chat-0/art_delivery/gear_batch_wave_weapon")
PROJECT = Path(r"D:/超級混亂")
OUT = PROJECT / "design/wave_weapon_verify.json"
FW, FH, NF = 512, 576, 8
WEAPONS = ["shortsword", "tachi", "rapier", "waraxe", "mace", "scimitar"]
DIRS = ["S", "SE", "E", "NE", "N", "NW", "W", "SW"]


def rgba(p):
    return np.asarray(Image.open(p).convert("RGBA"), dtype=np.uint8)


def sha12(p):
    return hashlib.sha1(p.read_bytes()).hexdigest()[:12]


def alpha_composite(a, l):
    """标准 src-over：L over A，返回 RGBA uint8。alpha 二值故精确。"""
    al = l[:, :, 3:4].astype(np.int16) / 255.0
    out = np.empty_like(a, dtype=np.int16)
    out[:, :, :3] = (l[:, :, :3].astype(np.int16) * al + a[:, :, :3].astype(np.int16) * (1 - al)).round().astype(np.int16)
    out[:, :, 3] = np.maximum(a[:, :, 3].astype(np.int16), l[:, :, 3].astype(np.int16))
    return out.astype(np.uint8)


def base_palette():
    pal = set()
    for dr in DIRS:
        arr = rgba(PROJECT / f"assets/sprites/hero_attack_wave_{dr}.png")
        m = arr[:, :, 3] > 127
        pal |= {tuple(int(v) for v in px) for px in arr[:, :, :3][m]}
    return pal


def main():
    man = json.loads((DELIV / "manifest.json").read_text(encoding="utf-8"))
    entries = {(e["weapon"], e["direction"]): e for e in man["entries"]}
    nosword = {e["direction"]: e for e in man["nosword"]}
    pal = base_palette()
    print(f"base palette: {len(pal)} colors, entries={len(entries)}, nosword={len(nosword)}")

    failures = []
    # 8 张无剑底板
    A = {}
    for dr in DIRS:
        e = nosword.get(dr)
        p = DELIV / f"sheets/hero_attack_wave_nosword_{dr}.png"
        errs = []
        if not p.exists():
            errs.append("missing")
        else:
            arr = rgba(p)
            A[dr] = arr
            av = set(int(v) for v in np.unique(arr[:, :, 3]))
            if av != {0, 255}:
                errs.append(f"alpha {sorted(av)}")
            m = arr[:, :, 3] > 127
            cols = {tuple(int(v) for v in px) for px in arr[:, :, :3][m]}
            if cols - pal:
                errs.append(f"oop {len(cols-pal)}")
            ys = np.nonzero(m)[0]
            if len(ys) and (ys.min() < 60 or ys.max() > 518):
                errs.append(f"y {ys.min()}..{ys.max()}")
            f7 = arr[:, 7*FW:8*FW]
            idle0 = rgba(PROJECT / f"assets/sprites/hero_idle_nosword_{dr}.png")[:, 0:FW]
            if not np.array_equal(f7, idle0):
                errs.append("F7 != idle_nosword F0")
            if e and e.get("sha1_12") != sha12(p):
                errs.append("manifest sha mismatch")
        if errs:
            failures.append((p.name, errs))
    print(f"nosword checked: {len(A)}/8")

    # 48 张武器层
    # 口径说明：只有 shortsword 的合成真值帧（= 含剑底表 B）有交付，可独立核 A⊕L==B。
    # 其余 5 武器的合成真值帧未交付（生成方 QA 用其 rig 内部帧核），无法独立逐像素核，
    # 改为核规格 + 各帧非空 + y 范围 + manifest；合成真值只给 NOTE，不伪装成已核。
    weapon_ok = 0
    shortsword_exact = 0
    f7_all_same = {}
    for dr in DIRS:
        f7_all_same[dr] = []
        for w in WEAPONS:
            arr = rgba(DELIV / f"sheets/gear_weapon_{w}_attack_wave_{dr}.png")
            f7_all_same[dr].append(arr[:, 7*FW:8*FW].tobytes())
    for w in WEAPONS:
        for dr in DIRS:
            p = DELIV / f"sheets/gear_weapon_{w}_attack_wave_{dr}.png"
            errs = []
            if dr not in A:
                errs.append("nosword base missing")
                failures.append((p.name, errs))
                continue
            L = rgba(p)
            av = set(int(v) for v in np.unique(L[:, :, 3]))
            if av != {0, 255}:
                errs.append(f"alpha {sorted(av)}")
            m = L[:, :, 3] > 127
            cols = {tuple(int(v) for v in px) for px in L[:, :, :3][m]}
            if cols - pal:
                errs.append(f"oop {len(cols-pal)}")
            ys = np.nonzero(m)[0]
            if len(ys) and (ys.min() < 60 or ys.max() > 518):
                errs.append(f"y {ys.min()}..{ys.max()}")
            ppf = [int((m[:, i*FW:(i+1)*FW]).sum()) for i in range(NF)]
            if any(n == 0 for n in ppf):
                errs.append(f"empty frames {[i for i,n in enumerate(ppf) if n==0]}")
            # shortsword 强核：合成恒等式 + L 只落在 delta
            if w == "shortsword":
                B = rgba(PROJECT / f"assets/sprites/hero_attack_wave_{dr}.png")
                C = alpha_composite(A[dr], L)
                if np.array_equal(C, B):
                    shortsword_exact += 1
                else:
                    errs.append("shortsword A⊕L != delivered B")
                delta = (B != A[dr]).any(axis=2)
                outside = int((m & ~delta).sum())
                if outside:
                    errs.append(f"L outside delta {outside}")
            e = entries.get((w, dr))
            if e is None:
                errs.append("manifest entry missing")
            elif e.get("sha1_12") != sha12(p):
                errs.append("manifest sha mismatch")
            elif list(e.get("px_per_frame", [])) != ppf:
                errs.append("manifest px_per_frame mismatch")
            if errs:
                failures.append((p.name, errs))
            else:
                weapon_ok += 1
    print(f"weapons checked: {weapon_ok}/48 (shortsword exact composite {shortsword_exact}/8)")
    f7_same = all(len(set(v)) == 1 for v in f7_all_same.values())
    print(f"F7 identical across 6 weapons in all 8 dirs: {f7_same} (known limitation, documented)")

    out = {
        "verdict": "PASS" if not failures else "FAIL",
        "nosword": len(A), "weapons_ok": weapon_ok,
        "shortsword_exact_composite": shortsword_exact,
        "f7_identical_across_weapons": f7_same,
        "base_palette_size": len(pal),
        "failure_count": len(failures),
        "failures": [{"file": f, "errors": e} for f, e in failures[:60]],
        "note": ("独立复测：shortsword A⊕L=B 逐像素核（真值帧有交付）；其余 5 武器合成真值帧未交付，"
                 "仅核规格/nonempty/y/manifest，合成真值采信生成方 QA + 目视抽检；色板从底表实提。"),
    }
    OUT.write_text(json.dumps(out, ensure_ascii=False, indent=2), encoding="utf-8")
    print(f"=== {out['verdict']} nosword={len(A)}/8 weapons={weapon_ok}/48 fails={len(failures)} ===")
    for f, e in failures[:20]:
        print(f"  {f}: {e}")
    return 0 if not failures else 1


if __name__ == "__main__":
    sys.exit(main())
