#!/usr/bin/env python
# -*- coding: utf-8 -*-
"""飛行劍氣 sword_wave 獨立復測：不採信生成方 QA 自報，硬編碼 8 色板重讀 PNG 逐項核。

用法：python -X utf8 tools/verify_sword_wave_assets.py [交付 PNG 路径]
默认路径：C:/Users/11265/Doubao/chats/2026-12-18/new-chat-2/art_delivery/sword_wave/sword_wave.png
输出：design/sword_wave_assets_verify.json
"""
import sys, json, hashlib
from pathlib import Path
import numpy as np
from PIL import Image

DEFAULT = Path(r"C:/Users/11265/Doubao/chats/2026-12-18/new-chat-2/art_delivery/sword_wave/sword_wave.png")
OUT = Path(r"D:/超級混亂/design/sword_wave_assets_verify.json")

# 独立重建色板（来自 design/prompts-sword-energy-projectile.md 的 8 色，不读生成方 manifest）
PALETTE_HEX = ["#17212B", "#34434B", "#52624E", "#4D8280",
               "#A5D7D8", "#C9D9DC", "#E5EBEE", "#F6F9FA"]
PALETTE = set()
for h in PALETTE_HEX:
    PALETTE.add(tuple(int(h[i:i+2], 16) for i in (1, 3, 5)))

TOP_BRIGHT = {(0xF6, 0xF9, 0xFA), (0xE5, 0xEB, 0xEE)}  # 尖端亮色
TAIL_COLORS = {(0x4D, 0x82, 0x80), (0xA5, 0xD7, 0xD8)}  # 尾迹色

checks = []
def check(name, ok, detail=""):
    checks.append({"name": name, "ok": bool(ok), "detail": str(detail)})

def main():
    p = Path(sys.argv[1]) if len(sys.argv) > 1 else DEFAULT
    im = Image.open(p).convert("RGBA")
    arr = np.asarray(im, dtype=np.uint8)
    H, W = arr.shape[:2]
    check("size 256x32", (W, H) == (256, 32), f"{W}x{H}")
    alpha = arr[:, :, 3]
    check("alpha binary 0/255", set(np.unique(alpha)) <= {0, 255}, str(sorted(set(np.unique(alpha).tolist()))))

    FW, FH, N = 64, 32, 4
    frames = []
    for i in range(N):
        f = arr[:, i*FW:(i+1)*FW]
        mask = f[:, :, 3] > 127
        ys, xs = np.nonzero(mask)
        cols = {tuple(int(x) for x in c) for c in f[:, :, :3][mask]}
        hash12 = hashlib.sha1(f.tobytes()).hexdigest()[:12]
        frames.append({"i": i, "mask": mask, "rgb": f[:, :, :3], "cols": cols,
                       "bbox": (int(xs.min()), int(ys.min()), int(xs.max()), int(ys.max())) if len(xs) else None,
                       "w": int(xs.max()-xs.min()+1) if len(xs) else 0,
                       "h": int(ys.max()-ys.min()+1) if len(ys) else 0,
                       "cx": float(xs.mean()) if len(xs) else 0.0,
                       "cy": float(ys.mean()) if len(ys) else 0.0,
                       "opaque": int(mask.sum()), "hash": hash12})

    all_cols = set().union(*[fr["cols"] for fr in frames])
    oop = all_cols - PALETTE
    check("palette subset of 8 colours", len(oop) == 0, f"used={len(all_cols)} oop={['#%02X%02X%02X'%c for c in sorted(oop)]}")
    check("colours <= 16", len(all_cols) <= 16, str(len(all_cols)))

    # 同色相邻率：对每帧 mask 内像素，统计 4 邻中同色比例
    for fr in frames:
        m, rgb = fr["mask"], fr["rgb"]
        same = tot = 0
        ys, xs = np.nonzero(m)
        for y, x in zip(ys, xs):
            c = tuple(int(v) for v in rgb[y, x])
            for dy, dx in ((0,1),(0,-1),(1,0),(-1,0)):
                ny, nx = y+dy, x+dx
                if 0 <= ny < FH and 0 <= nx < FW and m[ny, nx]:
                    tot += 1
                    if tuple(int(v) for v in rgb[ny, nx]) == c:
                        same += 1
        ratio = same / tot if tot else 1.0
        fr["same_adj"] = ratio
        check(f"F{fr['i']} same-adj >= 0.55", ratio >= 0.55, f"{ratio:.3f}")

    # 孤立像素：mask 内 4 邻无任何同色邻居的像素占比
    for fr in frames:
        m, rgb = fr["mask"], fr["rgb"]
        ys, xs = np.nonzero(m)
        iso = 0
        for y, x in zip(ys, xs):
            c = tuple(int(v) for v in rgb[y, x])
            has = False
            for dy, dx in ((0,1),(0,-1),(1,0),(-1,0)):
                ny, nx = y+dy, x+dx
                if 0 <= ny < FH and 0 <= nx < FW and m[ny, nx] and tuple(int(v) for v in rgb[ny, nx]) == c:
                    has = True; break
            if not has: iso += 1
        ratio = iso / max(len(ys), 1)
        check(f"F{fr['i']} isolated <= 0.05", ratio <= 0.05, f"{ratio:.4f}")

    # 宽高比 / 尺寸 / 留白
    for fr in frames:
        w, h, b = fr["w"], fr["h"], fr["bbox"]
        check(f"F{fr['i']} width 40-56", 40 <= w <= 56, str(w))
        check(f"F{fr['i']} height 18-26", 18 <= h <= 26, str(h))
        check(f"F{fr['i']} ratio 2.0-2.5", 2.0 <= w/h <= 2.5, f"{w/h:.2f}")
        check(f"F{fr['i']} left/right margin >= 4", b[0] >= 4 and (FW-1-b[2]) >= 4, f"L{b[0]} R{FW-1-b[2]}")

    # 4 帧哈希唯一 + pose diff 非 2 姿态交替
    hs = [fr["hash"] for fr in frames]
    check("4 frames unique hashes", len(set(hs)) == 4, str(hs))
    def pose_diff(a, b):
        ma, mb = a["mask"], b["mask"]
        union = ma | mb
        diff = 0; tot = 0
        for y in range(FH):
            for x in range(FW):
                if union[y, x]:
                    tot += 1
                    if ma[y, x] != mb[y, x] or tuple(a["rgb"][y,x]) != tuple(b["rgb"][y,x]):
                        diff += 1
        return diff / max(tot, 1)
    pd = [[pose_diff(frames[i], frames[j]) for j in range(4)] for i in range(4)]
    mind = min(pd[i][j] for i in range(4) for j in range(i+1, 4))
    check("pose diff min > 0.15 (no duplicate)", mind > 0.15, f"min={mind:.3f}")
    check("no 2-pose alternation (F0!=F2, F1!=F3)", pd[0][2] > 0.15 and pd[1][3] > 0.15,
          f"F0F2={pd[0][2]:.3f} F1F3={pd[1][3]:.3f}")

    # 质心漂移 / 宽高漂移
    cxs = [fr["cx"] for fr in frames]; cys = [fr["cy"] for fr in frames]
    drift = max(((cx-sum(cxs)/4)**2 + (cy-sum(cys)/4)**2)**0.5 for cx, cy in zip(cxs, cys))
    check("centroid drift <= 4px", drift <= 4.0, f"max={drift:.2f}")
    ws = [fr["w"] for fr in frames]; hs2 = [fr["h"] for fr in frames]
    wd = (max(ws)-min(ws))/max(ws)*100; hd = (max(hs2)-min(hs2))/max(hs2)*100
    check("width drift <= 5%", wd <= 5.0, f"{wd:.1f}%")
    check("height drift <= 5%", hd <= 5.0, f"{hd:.1f}%")

    # 方向：最右不透明列在右半、为亮色；尾迹在最左
    for fr in frames:
        m, rgb = fr["mask"], fr["rgb"]
        # 取 bbox 右端 4 列的不透明像素颜色，应有尖端亮色（尖端在 x≈52-55，非画布边缘）
        bx0, _, bx1, _ = fr["bbox"]
        rc = set()
        for y in range(FH):
            for x in range(max(0, bx1-3), bx1+1):
                if m[y, x]: rc.add(tuple(int(v) for v in rgb[y, x]))
        check(f"F{fr['i']} tip bright on right", bool(rc & TOP_BRIGHT), f"right cols={['#%02X%02X%02X'%c for c in sorted(rc)]}")
        lc = set()
        for y in range(FH):
            for x in range(bx0, bx0+4):
                if m[y, x]: lc.add(tuple(int(v) for v in rgb[y, x]))
        check(f"F{fr['i']} tail on left", bool(lc & TAIL_COLORS), f"left cols={['#%02X%02X%02X'%c for c in sorted(lc)]}")

    fails = [c for c in checks if not c["ok"]]
    result = {"file": str(p), "verdict": "PASS" if not fails else "FAIL",
              "checks_total": len(checks), "checks_pass": len(checks)-len(fails),
              "frames": [{k: fr[k] for k in ("i","w","h","cx","cy","opaque","hash","same_adj")} for fr in frames],
              "pose_diff": pd, "checks": checks}
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(json.dumps(result, ensure_ascii=False, indent=2), encoding="utf-8")
    for c in checks:
        if not c["ok"]:
            print(f"FAIL {c['name']}: {c['detail']}")
    print(f"VERDICT={result['verdict']} {result['checks_pass']}/{result['checks_total']} -> {OUT}")

if __name__ == "__main__":
    main()
