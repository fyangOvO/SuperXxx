"""W1 無劍底板 40 表批量驗收：常規門檻 + 與含劍版逐像素差異分析。

用法: python tools/review_hero_nosword.py [ nosword_manifest.json ]
預設定 manifest = .tmp_art_review/nosword/hero_8dir_nosword_40sheets_manifest.json
只讀，不修改任何素材。

常規門檻（與 review_hero_8dir_batch.py 同口徑）：
- 尺寸 4096x576 / 逐幀 512x576；64 色板內、色板外 0
- alpha 只有 0/255；基線 = 不透明像素最大 y = 518
- 橫表 == 逐幀；8 幀 unique（dead 7）
W1 專屬：
- 與含劍版 assets/sprites/hero_<action>_<DIR>.png 同幀對比
- 差異像素應集中在劍/持劍手區；本體其他部位應逐像素一致
- 報告 diff 像素數、diff bbox、diff 佔不透明像素比例（不自動判定，需目視複核 bbox）
"""
import sys, os, json, hashlib
import numpy as np
from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MANIFEST = sys.argv[1] if len(sys.argv) > 1 else os.path.join(
    ROOT, ".tmp_art_review", "nosword", "hero_8dir_nosword_40sheets_manifest.json")
BASE = os.path.dirname(MANIFEST)
m = json.load(open(MANIFEST, encoding="utf-8"))

palette = np.array([tuple(bytes.fromhex(c.lstrip("#"))) for c in m["palette64"]], dtype=np.uint8)
pal_keys = set(int(c[0]) << 16 | int(c[1]) << 8 | int(c[2]) for c in palette)
FW, FH = m["frameWidth"], m["frameHeight"]
BASE_Y = m["footBaselineY"]


def analyze(fr):
    a = np.array(fr, dtype=np.uint8)
    rgb = a[:, :, :3].astype(np.int16)
    alpha = a[:, :, 3]
    op = alpha > 0
    n = int(op.sum())
    semi = int(((alpha > 0) & (alpha < 255)).sum())
    pix = rgb[op]
    if n:
        outpal = n - sum(1 for p in pix if (int(p[0]) << 16 | int(p[1]) << 8 | int(p[2])) in pal_keys)
        colors = len(set(int(p[0]) << 16 | int(p[1]) << 8 | int(p[2]) for p in pix))
    else:
        outpal, colors = 0, 0
    cnt = same = 0
    rr = np.abs(rgb[:, :-1] - rgb[:, 1:]).sum(axis=2) / 3.0
    mr = op[:, :-1] & op[:, 1:]
    cnt += int(mr.sum()); same += int(((rr == 0) & mr).sum())
    rd = np.abs(rgb[:-1, :] - rgb[1:, :]).sum(axis=2) / 3.0
    md = op[:-1, :] & op[1:, :]
    cnt += int(md.sum()); same += int(((rd == 0) & md).sum())
    ys, xs = np.where(op)
    bottom = int(ys.max()) if n else -1
    h = hashlib.sha1(fr.tobytes()).hexdigest()[:8]
    return dict(n=n, semi=semi, colors=colors, outpal=outpal,
                same=100.0 * same / cnt if cnt else 0, bottom=bottom, hash=h)


def diff_vs_sword(fr_ns, fr_sw):
    """逐像素对比无剑帧 vs 含剑帧，返回差异统计与 bbox。"""
    a = np.array(fr_ns, dtype=np.int16)
    b = np.array(fr_sw, dtype=np.int16)
    d = np.any(a != b, axis=2)
    n = int(d.sum())
    if not n:
        return dict(n=0, bbox=None, pct=0.0)
    ys, xs = np.where(d)
    return dict(n=n, bbox=(int(xs.min()), int(ys.min()), int(xs.max()), int(ys.max())),
                pct=100.0 * n / max(1, int((np.array(fr_sw)[:, :, 3] > 0).sum())))


rows, fails = [], []
diff_all = []
for k, v in m["actions"].items():
    act, dire = v["action"], v["direction"]
    sp = os.path.join(BASE, v["sheetFile"])
    im = Image.open(sp).convert("RGBA")
    assert im.size == (v["sheetWidth"], v["sheetHeight"]), (k, im.size)
    sword_path = os.path.join(ROOT, "assets", "sprites", f"hero_{act}_{dire}.png")
    sword_im = Image.open(sword_path).convert("RGBA") if os.path.exists(sword_path) else None
    stats, diffs = [], []
    for i in range(8):
        fr = im.crop((i * FW, 0, (i + 1) * FW, FH))
        fp = os.path.join(BASE, "frames", dire, act, f"hero_{act}_nosword_{dire}_f{i}.png")
        eq = os.path.exists(fp) and Image.open(fp).convert("RGBA").tobytes() == fr.tobytes()
        st = analyze(fr); st["eq"] = eq
        stats.append(st)
        if sword_im is not None:
            diffs.append(diff_vs_sword(fr, sword_im.crop((i * FW, 0, (i + 1) * FW, FH))))
    uniq = len(set(s["hash"] for s in stats))
    bottoms = sorted(set(s["bottom"] for s in stats))
    colors = [s["colors"] for s in stats]
    outpal = sum(s["outpal"] for s in stats)
    semi = sum(s["semi"] for s in stats)
    same_avg = sum(s["same"] for s in stats) / 8
    eq_all = all(s["eq"] for s in stats)
    errs = []
    if outpal: errs.append(f"outpal={outpal}")
    if semi: errs.append(f"semi={semi}")
    # 基線口徑：walk/idle/attack 腳接地，須每幀 == 518；
    # dead/hurt 含劍版靠劍尖撐到 518，去劍後最低點變身體（<518）是正確物理結果，
    # 只要求不低於地面（<=518）且仍貼近地面（>=400），避免整幀飄走。
    if act in ("walk", "idle", "attack"):
        if bottoms != [BASE_Y]: errs.append(f"baseline={bottoms}")
    else:
        if max(bottoms) > BASE_Y or min(bottoms) < 400: errs.append(f"baseline={bottoms}")
    if not eq_all: errs.append("sheet!=frame")
    if min(colors) < 40 or max(colors) > 64: errs.append(f"colors={min(colors)}..{max(colors)}")
    if same_avg < 55: errs.append(f"same={same_avg:.1f}")
    exp_uniq = 7 if act == "dead" else 8
    if uniq != exp_uniq: errs.append(f"uniq={uniq}(exp{exp_uniq})")
    if sword_im is None: errs.append("no-sword reference missing")
    status = "OK" if not errs else "FAIL:" + ",".join(errs)
    if errs: fails.append((k, errs))
    dmax = max(d["n"] for d in diffs) if diffs else -1
    davg = sum(d["n"] for d in diffs) / 8 if diffs else -1
    bxs = [d["bbox"] for d in diffs if d["bbox"]]
    union = (min(b[0] for b in bxs), min(b[1] for b in bxs),
             max(b[2] for b in bxs), max(b[3] for b in bxs)) if bxs else None
    diff_all.append(dict(key=k, action=act, direction=dire, avg=davg, max=dmax, bbox_union=union))
    print(f"{k:32s} colors={min(colors):2d}-{max(colors):2d} outpal={outpal} semi={semi} "
          f"same={same_avg:5.1f}% bottom={bottoms} uniq={uniq} eq={eq_all} "
          f"diffAvg={davg:6.1f} diffMax={dmax:6d} bbox={union} {status}")

print(f"\nTOTAL {len(rows)} sheets, FAIL {len(fails)}")
for k, e in fails: print("  FAIL", k, e)
json.dump(diff_all, open(os.path.join(BASE, "nosword_diff_result.json"), "w", encoding="utf-8"),
          ensure_ascii=False, indent=1)
print("diff json ->", os.path.join(BASE, "nosword_diff_result.json"))
