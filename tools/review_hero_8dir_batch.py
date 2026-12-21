"""英雄 8 向 32 張動作表的批量量化複審（numpy 加速，口徑與 review_hero_actions.py 一致）。

用法: python tools/review_hero_8dir_batch.py [manifest.json]
預設 manifest = design/reference/hero_8dir_actions/combat_actions_8dir_manifest.json
只讀横表（assets/sprites/hero_<action>_<DIR>.png 在套件內的路徑），不修改任何檔案。

口徑：
- 透明像素不計入相鄰/孤立統計，只比不透明像素
- 同色相鄰 = 右鄰與下鄰中兩端都 opaque 且 RGB 完全相等的比例
- 基線 = 不透明像素最大 y（row count>=8 過濾雜點）
- 不採信包內 audit 的 adjacency/drift 判定，全部重算
"""
import sys, os, json, hashlib
import numpy as np
from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MANIFEST = sys.argv[1] if len(sys.argv) > 1 else os.path.join(
    ROOT, "design", "reference", "hero_8dir_actions", "combat_actions_8dir_manifest.json")
BASE = os.path.dirname(MANIFEST)

m = json.load(open(MANIFEST, encoding="utf-8"))
palette = np.array([tuple(bytes.fromhex(c.lstrip("#"))) for c in m["palette64"]], dtype=np.uint8)
# 用 Set 加速 membership：把 RGB 編碼成 int
pal_keys = set(int(c[0])<<16 | int(c[1])<<8 | int(c[2]) for c in palette)

FW, FH = m["frameWidth"], m["frameHeight"]
BASE_Y = m["footBaselineY"]

def analyze(fr):
    a = np.array(fr, dtype=np.uint8)          # H,W,4
    rgb = a[:, :, :3].astype(np.int16)
    alpha = a[:, :, 3]
    op = alpha > 0
    n = int(op.sum())
    semi = int(((alpha > 0) & (alpha < 255)).sum())
    # 色數 / 色板外
    pix = rgb[op]
    if n:
        colors = set(int(p[0])<<16 | int(p[1])<<8 | int(p[2]) for p in pix)
        outpal = n - sum(1 for p in pix if (int(p[0])<<16|int(p[1])<<8|int(p[2])) in pal_keys)
    else:
        colors, outpal = set(), 0
    # 相鄰（右 + 下）
    cnt = same = high = 0
    dsum = 0
    rr = np.abs(rgb[:, :-1] - rgb[:, 1:]).sum(axis=2) / 3.0
    mr = op[:, :-1] & op[:, 1:]
    cnt += int(mr.sum()); dsum += float(rr[mr].sum())
    same += int(((rr == 0) & mr).sum()); high += int(((rr > 30) & mr).sum())
    rd = np.abs(rgb[:-1, :] - rgb[1:, :]).sum(axis=2) / 3.0
    md = op[:-1, :] & op[1:, :]
    cnt += int(md.sum()); dsum += float(rd[md].sum())
    same += int(((rd == 0) & md).sum()); high += int(((rd > 30) & md).sum())
    # 孤立：8 鄰域無同色 opaque
    key = rgb[:, :, 0].astype(np.int32)<<16 | rgb[:, :, 1].astype(np.int32)<<8 | rgb[:, :, 2].astype(np.int32)
    has_same = np.zeros_like(op)
    for dy in (-1, 0, 1):
        for dx in (-1, 0, 1):
            if dx == 0 and dy == 0:
                continue
            ys0, ys1 = max(0, dy), FH + min(0, dy)
            xs0, xs1 = max(0, dx), FW + min(0, dx)
            sub = key[ys0:ys1, xs0:xs1] == key[ys0-dy:ys1-dy, xs0-dx:xs1-dx]
            has_same[ys0:ys1, xs0:xs1] |= sub & op[ys0-dy:ys1-dy, xs0-dx:xs1-dx]
    isolated = int((op & ~has_same).sum())
    # 基線口徑與 review_hero_actions.py 一致：用全不透明像素最大 y（單點接地也算）。
    # row-count>=8 只用於 bbox/top 過濾雜點，不用於基線判定。
    ys_all, xs_all = np.where(op)
    bottom = int(ys_all.max()) if n else -1
    rowcnt = op.sum(axis=1); colcnt = op.sum(axis=0)
    rows = np.where(rowcnt >= 8)[0]; cols = np.where(colcnt >= 8)[0]
    top = int(rows.min()) if len(rows) else -1
    cy = float(ys_all.mean()) if n else 0; cx = float(xs_all.mean()) if n else 0
    h = hashlib.sha1(fr.tobytes()).hexdigest()[:8]
    return dict(n=n, semi=semi, colors=len(colors), outpal=outpal,
                same=100.0*same/cnt if cnt else 0, avgdiff=dsum/cnt if cnt else 0,
                high=100.0*high/cnt if cnt else 0, iso=100.0*isolated/n if n else 0,
                bottom=bottom, top=top, cy=cy, cx=cx, hash=h)

rows_out = []
fails = []
for k, v in m["actions"].items():
    sheet_path = os.path.join(BASE, v["sheetFile"])
    im = Image.open(sheet_path).convert("RGBA")
    assert im.size == (v["sheetWidth"], v["sheetHeight"]), (k, im.size)
    folder = os.path.join(BASE, "frames", v["direction"], v["action"])
    sheets = []
    stats = []
    for i in range(8):
        fr = im.crop((i*FW, 0, (i+1)*FW, FH))
        sheets.append(fr)
        fp = os.path.join(folder, "hero_%s_%s_f%d.png" % (v["action"], v["direction"], i))
        fp_stats = analyze(Image.open(fp).convert("RGBA")) if os.path.exists(fp) else None
        st = analyze(fr)
        # 横表 == 逐幀
        same_sheet = os.path.exists(fp) and Image.open(fp).convert("RGBA").tobytes() == fr.tobytes()
        st["sheet_eq_frame"] = same_sheet
        stats.append(st)
    uniq = len(set(s["hash"] for s in stats))
    bottoms = sorted(set(s["bottom"] for s in stats))
    colors = [s["colors"] for s in stats]
    outpal = sum(s["outpal"] for s in stats)
    semi = sum(s["semi"] for s in stats)
    same_avg = sum(s["same"] for s in stats)/8
    high_avg = sum(s["high"] for s in stats)/8
    iso_avg = sum(s["iso"] for s in stats)/8 if False else sum(s["iso"] for s in stats)/8
    eq_all = all(s["sheet_eq_frame"] for s in stats)
    # 判定
    errs = []
    if outpal: errs.append("outpal=%d" % outpal)
    if semi: errs.append("semi=%d" % semi)
    if bottoms != [BASE_Y]: errs.append("baseline=%s" % bottoms)
    if not eq_all: errs.append("sheet!=frame")
    if min(colors) < 40 or max(colors) > 64: errs.append("colors=%d..%d" % (min(colors), max(colors)))
    if same_avg < 55: errs.append("same=%.1f" % same_avg)
    if iso_avg > 5: errs.append("iso=%.1f" % iso_avg)
    exp_uniq = 7 if v["action"] == "dead" else 8
    if uniq != exp_uniq: errs.append("uniq=%d(exp%d)" % (uniq, exp_uniq))
    status = "OK" if not errs else "FAIL:" + ",".join(errs)
    if errs: fails.append((k, errs))
    print("%-20s colors=%2d-%2d outpal=%d semi=%d same=%.1f%% high=%.1f%% iso=%.1f%% bottom=%s uniq=%d eq=%s %s" % (
        k, min(colors), max(colors), outpal, semi, same_avg, high_avg, iso_avg,
        bottoms, uniq, eq_all, status))
    rows_out.append((k, v, status))
print("\nTOTAL %d sheets, %d frames, FAIL %d" % (len(rows_out), len(rows_out)*8, len(fails)))
for k, e in fails:
    print("  FAIL", k, e)
with open(os.path.join(BASE, "review_8dir_result.json"), "w", encoding="utf-8") as f:
    json.dump([{"key": k, "action": v["action"], "direction": v["direction"], "status": s} for k,v,s in rows_out], f, ensure_ascii=False, indent=1)
print("result json ->", os.path.join(BASE, "review_8dir_result.json"))
