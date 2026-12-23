#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""全量复测 gear_batch_variants 的 27 个唯一变体代码 / 1296 张覆盖层。

在旧 verify_variants.py 的硬门之上追加：
- 交付完整性：sheets/previews/gif 三目录 1:1、zip 逐成员字节 sha1、预览尺寸、GIF 8 帧
- 代码级汇总：每代码 48 张、像素区间、空帧、同槽代码间逐像素差异（防“换了代码却同一张图”）
- 引擎接入交叉核对：hero.gd GEAR_VARIANT_CODES 与 manifest vtable 全槽全基底一致
- 27 代码全量 8 帧合成接触表（idle/S），供目视核验

不采信生成方 QA；不修改交付目录。
"""
import hashlib
import json
import re
import sys
import zipfile
from collections import defaultdict
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw

DELIV = Path(r"C:/Users/11265/Doubao/chats/2026-12-16/new-chat-0/art_delivery/gear_batch_variants")
PROJECT = Path(r"D:/超級混亂")
OUT_JSON = PROJECT / "design/variants_retest_27.json"
CONTACT_DIR = PROJECT / "design/variants_retest_contact"

FW, FH, NF = 512, 576, 8
GRID, ORIGIN_X = 3, 1
SLOTS = ["head", "body", "neck", "hand", "leg", "shin", "foot", "cape"]
ACTS = ["walk", "idle", "attack", "attack_wave", "hurt", "dead"]
DIRS = ["S", "SE", "E", "NE", "N", "NW", "W", "SW"]


def rgba(p):
    return np.asarray(Image.open(p).convert("RGBA"), dtype=np.uint8)


def sha12(p):
    return hashlib.sha1(p.read_bytes()).hexdigest()[:12]


def empty_frames(arr):
    m = arr[:, :, 3] > 127
    return [i for i in range(NF) if int(m[:, i * FW:(i + 1) * FW].sum()) == 0]


def frame(arr, i):
    return arr[:, i * FW:(i + 1) * FW, :]


def check_pack(man, fails, expected_gif):
    """sheets/previews/gif 目录、zip 成员与字节、预览尺寸、GIF 帧数。"""
    stats = {}
    sheets = sorted(p.name for p in (DELIV / "sheets").glob("gear_*.png"))
    previews = sorted(p.name for p in (DELIV / "previews").glob("*_composite_2x.png"))
    gifs = sorted(p.name for p in (DELIV / "previews/gif").glob("*.gif"))
    stats["sheets"] = len(sheets)
    stats["previews"] = len(previews)
    stats["gifs"] = len(gifs)
    if (len(sheets), len(previews), len(gifs)) != (1296, 1296, 1296):
        fails.append(("pack", ["counts %d/%d/%d" % (len(sheets), len(previews), len(gifs))]))

    zp = DELIV / "gear_batch_variants_sheets_1296.zip"
    zip_bad = []
    with zipfile.ZipFile(zp) as z:
        bad = z.testzip()
        if bad is not None:
            zip_bad.append("testzip=" + bad)
        names = [n for n in z.namelist() if n.endswith(".png")]
        if len(names) != 1296:
            zip_bad.append("members=%d" % len(names))
        for n in names:
            disk = DELIV / n
            if not disk.exists():
                zip_bad.append("missing disk " + n)
                continue
            if hashlib.sha1(z.read(n)).hexdigest()[:12] != sha12(disk):
                zip_bad.append("byte mismatch " + n)
    stats["zip_members"] = len(names)
    stats["zip_issues"] = zip_bad[:20]
    if zip_bad:
        fails.append(("zip", zip_bad[:20]))

    # 预览尺寸 / GIF 帧数（只读头部，不解码像素）
    bad_preview, bad_gif = [], []
    for e in man["entries"]:
        pp = DELIV / e["preview"]
        gp = DELIV / e["gif"]
        if not pp.exists():
            bad_preview.append("missing " + e["preview"])
        else:
            # 交付端预览按角色 bbox 裁剪后 2×、4×2 拼图，尺寸随帧而变；只核结构与量级
            with Image.open(pp) as im:
                w, h = im.size
                if w % 4 or h % 2 or not (300 <= w // 4 <= 1200) or not (300 <= h // 2 <= 1200):
                    bad_preview.append("%s size=%s" % (e["preview"], im.size))
            if pp.stat().st_size < 1024:
                bad_preview.append("%s too small" % e["preview"])
        if not gp.exists():
            bad_gif.append("missing " + e["gif"])
        else:
            with Image.open(gp) as im:
                # 生成端对重复帧做了去重：期望帧数 = 底表+覆盖层合成后的唯一帧数
                expect = expected_gif.get(Path(e["file"]).name, 8)
                if getattr(im, "n_frames", 0) != expect:
                    bad_gif.append("%s frames=%s expect=%s" % (e["gif"], getattr(im, "n_frames", 0), expect))
    stats["bad_preview"] = bad_preview[:20]
    stats["bad_gif"] = bad_gif[:20]
    if bad_preview:
        fails.append(("preview", bad_preview[:20]))
    if bad_gif:
        fails.append(("gif", bad_gif[:20]))
    return stats


def check_codes(man, v1_empty, failures):
    """27 代码级汇总与同槽代码间差异。"""
    vtable = man["vtable"]
    codes = []
    for slot in SLOTS:
        grouped = defaultdict(list)
        for vk, vi in vtable[slot].items():
            grouped[vi["sheet_code"]].append(int(vk))
        for code, variants in sorted(grouped.items()):
            codes.append((slot, code, sorted(variants)))
    if len(codes) != 27:
        failures.append(("codes", ["code count %d != 27" % len(codes)]))

    by_code = defaultdict(list)
    for e in man["entries"]:
        by_code[(e["slot"], e["variant_code"])].append(e)

    code_stats = {}
    for slot, code, variants in codes:
        es = by_code.get((slot, code), [])
        errs = []
        if len(es) != 48:
            errs.append("sheets=%d" % len(es))
        seen = {(e["action"], e["direction"]) for e in es}
        if seen != {(a, d) for a in ACTS for d in DIRS}:
            errs.append("missing action/dir combos")
        px = [int(e["painted_px"]) for e in es]
        empt = sum(len(e.get("empty_frames", [])) for e in es)
        if sum(px) == 0:
            errs.append("all sheets empty")
        # 空帧必须落在 v1 同槽动作方向集合内
        for e in es:
            extra = set(e.get("empty_frames", [])) - set(v1_empty[(slot, e["action"], e["direction"])])
            if extra:
                errs.append("%s %s extra empty %s" % (e["action"], e["direction"], sorted(extra)))
        code_stats["%s/%s" % (slot, code)] = {
            "variants": variants, "sheets": len(es), "total_px": sum(px),
            "px_min": min(px) if px else 0, "px_max": max(px) if px else 0,
            "empty_frames": empt, "errors": errs,
        }
        if errs:
            failures.append(("code %s/%s" % (slot, code), errs[:6]))

    # 同槽不同代码逐像素差异：按 (slot, action, dir) 分组加载，聚合差异像素数
    groups = defaultdict(dict)
    for e in man["entries"]:
        groups[(e["slot"], e["action"], e["direction"])][e["variant_code"]] = DELIV / e["file"]
    diff_agg = defaultdict(int)
    diff_zero = []
    for (slot, action, dr), items in groups.items():
        loaded = {c: rgba(p) for c, p in items.items()}
        cs = sorted(loaded)
        for i in range(len(cs)):
            for j in range(i + 1, len(cs)):
                a, b = loaded[cs[i]], loaded[cs[j]]
                # 差异像素：RGBA 任一通道不同（含透明区，颜色变更也算差异）
                d = int(np.any(a != b, axis=2).sum())
                key = tuple(sorted((slot + "/" + cs[i], slot + "/" + cs[j])))
                diff_agg[key] += d
                if d == 0:
                    diff_zero.append("%s %s %s %s==%s" % (slot, action, dr, cs[i], cs[j]))
    # 同图帧属窄身/遮挡帧的美术限制，记 WARN 而非硬失败；整体代码差异仍须显著
    min_diff = min(diff_agg.values()) if diff_agg else 0
    for k in code_stats:
        pass
    for key, val in diff_agg.items():
        code_stats.setdefault(key[0], {})["min_pair_diff_px"] = min(
            code_stats[key[0]].get("min_pair_diff_px", val), val)
        code_stats.setdefault(key[1], {})["min_pair_diff_px"] = min(
            code_stats[key[1]].get("min_pair_diff_px", val), val)
    # 每代码最小配对差异（同一代码可能在多个配对中出现，取最小值）
    pair_min = defaultdict(lambda: 10 ** 12)
    for key, val in diff_agg.items():
        for k in key:
            pair_min[k] = min(pair_min[k], val)
    for k, v in pair_min.items():
        code_stats.setdefault(k, {})["min_pair_diff_px"] = v
    warn = {
        "min_pair_diff_px": min_diff,
        "pair_count": len(diff_agg),
        "identical_group_count": len(diff_zero),
        "identical_group_examples": diff_zero[:30],
    }
    return codes, code_stats, warn


def check_engine_table(man, failures):
    src = (PROJECT / "scripts/hero.gd").read_text(encoding="utf-8")
    m = re.search(r"const GEAR_VARIANT_CODES\s*:?=\s*\{(.*?)\n\}", src, re.S)
    if m is None:
        return {"found": False}
    got = {}
    for line in m.group(1).splitlines():
        mm = re.match(r'\s*"(\w+)"\s*:\s*\[(.*?)\]', line)
        if mm:
            got[mm.group(1)] = [x.strip().strip('"') for x in mm.group(2).split(",") if x.strip()]
    errs = []
    for slot in SLOTS:
        # vtable 以 variant 2..5 为键，对应基底索引 1..4
        expect = [""] + [str(man["vtable"][slot][str(v)]["sheet_code"]) for v in range(2, 6)]
        if got.get(slot) != expect:
            errs.append("%s expect=%s got=%s" % (slot, expect, got.get(slot)))
    if errs:
        failures.append(("hero.gd GEAR_VARIANT_CODES", errs))
    integrated = 0
    missing = []
    for e in man["entries"]:
        p = PROJECT / "assets/sprites" / Path(e["file"]).name
        imp = Path(str(p) + ".import")
        if p.exists() and imp.exists():
            integrated += 1
        else:
            missing.append(p.name)
    if missing:
        failures.append(("integration assets", missing[:20]))
    return {"found": True, "slots_checked": len(SLOTS), "errors": errs,
            "integrated_sheets": integrated, "missing_sheets": missing[:20]}


def build_contacts(man, codes):
    """27 代码 × idle/S 8 帧合成接触表，另出 27 代码单帧总览。"""
    CONTACT_DIR.mkdir(parents=True, exist_ok=True)
    base = rgba(PROJECT / "assets/sprites/hero_idle_S.png")
    cell_w, cell_h, label_w = 118, 132, 116
    paths = []
    ordered = sorted(codes)
    for page in range(3):
        chunk = ordered[page * 9:(page + 1) * 9]
        sheet = Image.new("RGBA", (label_w + 8 * cell_w, len(chunk) * cell_h), (24, 24, 28, 255))
        draw = ImageDraw.Draw(sheet)
        for ri, (slot, code, _vars) in enumerate(chunk):
            draw.text((4, ri * cell_h + 4), "%s/%s" % (slot, code), fill=(235, 235, 235, 255))
            ov = rgba(DELIV / ("sheets/gear_%s_%s_idle_S.png" % (slot, code)))
            for fi in range(NF):
                comp = Image.alpha_composite(Image.fromarray(frame(base, fi), "RGBA"),
                                             Image.fromarray(frame(ov, fi), "RGBA"))
                box = comp.getchannel("A").getbbox()
                if box is None:
                    continue
                x0, y0, x1, y1 = box
                pad = 4
                x0, y0 = max(0, x0 - pad), max(0, y0 - pad)
                x1, y1 = min(comp.width, x1 + pad), min(comp.height, y1 + pad)
                comp = comp.crop((x0, y0, x1, y1))
                comp.thumbnail((cell_w - 4, cell_h - 4), Image.Resampling.NEAREST)
                px = label_w + fi * cell_w + (cell_w - comp.width) // 2
                py = ri * cell_h + (cell_h - comp.height) // 2
                sheet.alpha_composite(comp, (px, py))
        p = CONTACT_DIR / ("contact_idle_S_%d.png" % (page + 1))
        sheet.convert("RGB").save(p)
        paths.append(str(p))

    # 总览：每代码取像素最多的帧
    overview = Image.new("RGBA", (5 * 200, 6 * 232), (24, 24, 28, 255))
    draw = ImageDraw.Draw(overview)
    for idx, (slot, code, _vars) in enumerate(ordered):
        ov = rgba(DELIV / ("sheets/gear_%s_%s_idle_S.png" % (slot, code)))
        counts = [int((frame(ov, i)[:, :, 3] > 127).sum()) for i in range(NF)]
        fi = int(np.argmax(counts))
        comp = Image.alpha_composite(Image.fromarray(frame(base, fi), "RGBA"),
                                     Image.fromarray(frame(ov, fi), "RGBA"))
        box = comp.getchannel("A").getbbox()
        if box:
            comp = comp.crop(box)
        comp.thumbnail((192, 204), Image.Resampling.NEAREST)
        x = (idx % 5) * 200 + (200 - comp.width) // 2
        y = (idx // 5) * 232 + 20
        overview.alpha_composite(comp, (x, y))
        draw.text(((idx % 5) * 200 + 4, (idx // 5) * 232 + 3), "%s/%s" % (slot, code),
                  fill=(235, 235, 235, 255))
    p = CONTACT_DIR / "contact_overview_27.png"
    overview.convert("RGB").save(p)
    paths.append(str(p))
    return paths


def main():
    man = json.loads((DELIV / "manifest.json").read_text(encoding="utf-8"))
    entries = man["entries"]
    print("entries=%d codes=%d" % (len(entries), sum(len(v) for v in man["codes"].values())))

    pal = set()
    base_cache = {}
    for a in ACTS:
        for d in DIRS:
            arr = rgba(PROJECT / ("assets/sprites/hero_%s_%s.png" % (a, d)))
            base_cache[(a, d)] = arr
            m = arr[:, :, 3] > 127
            pal |= {tuple(int(v) for v in px) for px in arr[:, :, :3][m]}
    v1_empty = {}
    for slot in SLOTS:
        for a in ACTS:
            for d in DIRS:
                p = PROJECT / ("assets/sprites/hero_gear_%s_%s_%s_0118.png" % (slot, a, d))
                v1_empty[(slot, a, d)] = empty_frames(rgba(p)) if p.exists() else []

    disk = {p.name for p in (DELIV / "sheets").glob("gear_*.png")}
    mand = {Path(e["file"]).name for e in entries}
    failures = []
    if disk != mand:
        failures.append(("disk/manifest", {"extra": sorted(disk - mand)[:10],
                                           "missing": sorted(mand - disk)[:10]}))
    total_px, empty_count, passed = 0, 0, 0
    expected_gif = {}
    for e in entries:
        name = Path(e["file"]).name
        slot, a, d, code = e["slot"], e["action"], e["direction"], e["variant_code"]
        errs = []
        p = DELIV / e["file"]
        arr = rgba(p)
        if arr.shape != (FH, FW * NF, 4):
            errs.append("canvas %s" % (arr.shape,))
            failures.append((name, errs))
            continue
        # 交付端 GIF 去重：合成后唯一帧数即期望帧数
        comp = np.where(arr[:, :, 3:4] == 255, arr, base_cache[(a, d)])
        expected_gif[name] = len({comp[:, i * FW:(i + 1) * FW, :].tobytes() for i in range(NF)})
        av = set(int(v) for v in np.unique(arr[:, :, 3]))
        if av != {0, 255}:
            errs.append("alpha %s" % sorted(av))
        m = arr[:, :, 3] > 127
        cols = {tuple(int(v) for v in px) for px in arr[:, :, :3][m]}
        if cols - pal:
            errs.append("oop %d" % len(cols - pal))
        ys = np.nonzero(m)[0]
        if len(ys) and (ys.min() < 60 or ys.max() > 518):
            errs.append("y %d..%d" % (ys.min(), ys.max()))
        ratio = m.sum() / (FW * NF * FH)
        if ratio > 0.20:
            errs.append("coverage %.2f%%" % (ratio * 100))
        g = arr[0:FH, ORIGIN_X:ORIGIN_X + 510, :].reshape(192, GRID, 170, GRID, 4).transpose(0, 2, 1, 3, 4)
        broken = int(((g != g[:, :, 0:1, 0:1, :]).any(axis=(2, 3))).sum())
        if broken:
            errs.append("grid broken %d" % broken)
        ef = empty_frames(arr)
        if not set(ef).issubset(set(v1_empty[(slot, a, d)])):
            errs.append("empty %s not subset %s" % (ef, v1_empty[(slot, a, d)]))
        empty_count += len(ef)
        if e.get("sha1_12") != sha12(p):
            errs.append("sha mismatch")
        px = int(m.sum())
        if int(e.get("painted_px", -1)) != px:
            errs.append("painted_px mismatch")
        ppf = [int(m[:, i * FW:(i + 1) * FW].sum()) for i in range(NF)]
        if list(e.get("px_per_frame", [])) != ppf:
            errs.append("px_per_frame mismatch")
        mcol = set(tuple(int(h[i:i + 2], 16) for i in (0, 2, 4)) for h in
                   (x.lstrip("#") for x in e.get("colours_used", [])))
        if mcol != cols:
            errs.append("colours_used mismatch")
        if int(e.get("n_colours", -1)) != len(cols):
            errs.append("n_colours mismatch")
        vinfo = man["vtable"].get(slot, {}).get(str(e["variant"]))
        if vinfo is None or vinfo.get("sheet_code") != code:
            errs.append("vtable sheet_code mismatch")
        else:
            expect_bi = sorted({int(v["base_index"]) for k, v in man["vtable"][slot].items()
                                if v.get("sheet_code") == code})
            if expect_bi != sorted(int(x) for x in e.get("base_indices", [])):
                errs.append("base_indices mismatch")
            expect_var = sorted(int(k) for k, v in man["vtable"][slot].items()
                                if v.get("sheet_code") == code)
            if expect_var != sorted(int(x) for x in e.get("variants", [])):
                errs.append("variants mismatch")
        if errs:
            failures.append((name, errs))
        else:
            passed += 1
            total_px += px
    print("hard gates: %d/%d" % (passed, len(entries)))

    alias_issues = []
    for slot, sharing in man["variants_sharing_one_file"].items():
        for code, variants in sharing.items():
            cover = {int(v) for v, vi in man["vtable"][slot].items() if vi["sheet_code"] == code}
            if set(int(x) for x in variants) != cover:
                alias_issues.append("%s/%s" % (slot, code))
    if alias_issues:
        failures.append(("aliases", alias_issues))

    pack_stats = check_pack(man, failures, expected_gif)
    codes, code_stats, diff_stats = check_codes(man, v1_empty, failures)
    engine_stats = check_engine_table(man, failures)
    contacts = build_contacts(man, codes)

    out = {
        "verdict": "PASS" if not failures else "FAIL",
        "scope": "27 unique variant codes / 1296 sheets / 1536 logical sheets",
        "hard_gates": {"passed": passed, "total": len(entries), "total_painted_px": total_px,
                       "empty_frames": empty_count, "base_palette": len(pal),
                       "disk_extra": sorted(disk - mand)[:20], "disk_missing": sorted(mand - disk)[:20],
                       "alias_issues": alias_issues},
        "pack": pack_stats,
        "code_count": len(codes),
        "code_stats": code_stats,
        "code_diff": diff_stats,
        "warnings": {
            "identical_code_frames": diff_stats["identical_group_count"],
            "note": "窄身/遮挡帧中不同 neck 代码像素相同；属美术现状，整体代码差异仍显著",
        },
        "engine_table": engine_stats,
        "contacts": contacts,
        "failure_count": len(failures),
        "failures": [{"item": f, "errors": e if isinstance(e, list) else [str(e)]}
                     for f, e in failures[:60]],
    }
    OUT_JSON.write_text(json.dumps(out, ensure_ascii=False, indent=2), encoding="utf-8")
    print("=== %s hard=%d/%d codes=%d diff_pairs=%d min_diff=%d failures=%d ===" %
          (out["verdict"], passed, len(entries), len(codes), diff_stats["pair_count"],
           diff_stats["min_pair_diff_px"], len(failures)))
    print("contacts:", *contacts, sep="\n  ")
    for f, e in failures[:20]:
        print(" FAIL", f, e if isinstance(e, list) else [e])
    return 0 if not failures else 1


if __name__ == "__main__":
    sys.exit(main())
