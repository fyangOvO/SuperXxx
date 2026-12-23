# -*- coding: utf-8 -*-
"""生成英雄星盤的放射式布局（data/talents/hero_layout.json）。

- 只讀 data/talents/hero.json（原始數值/前置/成本不改動）。
- 58 個節點映射到四個扇區：四維（上）/ 主動（右）/ 被動（下）/ 質變（左）。
- 主幹族（同一升級鏈）沿射線由內向外排列；質變節點依前置落在對應外側位置。
- 節點類型：核心（英雄紋章）/ 關鍵（質變 9 個 + 四維終階 4 個）/ 主幹 / 普通（符文石）。
- 碰撞檢查改用各類型的視覺半徑（key 36 / trunk 32 / normal 24 / core 66 + 12px 間隙）。
- 位置一次算好寫入 JSON，遊戲內不再重排；本腳本同時做重疊/越界/前置自檢。

用法：python tools/gen_hero_layout.py [--preview]
"""
from __future__ import annotations

import json
import math
import re
import sys
from collections import OrderedDict
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "data/talents/hero.json"
OUT = ROOT / "data/talents/hero_layout.json"
PREVIEW = ROOT / "design/talent-tree-layout-hero-v2.png"

CANVAS_W, CANVAS_H = 1920, 1920
CENTER = (960.0, 960.0)
R_BASE = 262.0
R_STEP = 90.0
R_MAX = 900.0
RINGS = 8  # 262, 352, 442, 532, 622, 712, 802, 892

# 各類型節點的視覺半徑（與 TalentStyle.NODE_SIZES 一致：大小 ÷ 2）與最小間隙
VIS_R = {"core": 66.0, "key": 36.0, "trunk": 32.0, "normal": 24.0}
PAD = 12.0
KEY_PAD = 12.0  # 關鍵節點（星芒遺物）輪廓更大，額外留白
DEP_OUT = 44.0

# 英雄四星域：獨立配色與專屬徽章（assets/ui/talent/badge_{stat,act,pass,mast}.png）
BRANCHES = [
    ("stat", "四維", "基礎屬性", "#86C2EA", "#E4F4FF", "#1B3A55", "badge_stat.png"),
    ("act", "主動", "技能強化", "#E99B56", "#FFE2BC", "#4A2413", "badge_act.png"),
    ("pass", "被動", "被動專精", "#74D6A4", "#D6FFEA", "#163F33", "badge_pass.png"),
    ("mast", "質變", "玩法質變", "#B48CE8", "#EFE0FF", "#2A1848", "badge_mast.png"),
]
SECTORS = {
    "stat": (-138.0, -48.0),
    "act": (-43.0, 35.0),
    "pass": (40.0, 130.0),
    "mast": (132.0, 218.0),
}
# 扇區內側留白：避免邊界叢集在內環與相鄰扇區碰撞（值為距扇區邊界的角度）
MARGINS = {"stat": 8.0, "act": 6.0, "pass": 5.0, "mast": 5.0}
# 關鍵節點（金色星芒遺物）：九個質變節點 + 四維四條鏈的終階
KEY_IDS: set[str] = {
    "mast_chain", "mast_execute", "mast_parry", "mast_dash", "mast_taunt",
    "mast_storm", "mast_guard", "mast_relic", "mast_mastery",
    "stat_str_3", "stat_agi_3", "stat_vit_3", "stat_spi_3",
}


def polar(angle_deg: float, radius: float) -> tuple[float, float]:
    a = math.radians(angle_deg)
    return (CENTER[0] + math.cos(a) * radius, CENTER[1] + math.sin(a) * radius)


def dist(a, b) -> float:
    return math.hypot(a[0] - b[0], a[1] - b[1])


def need(kind_a: str, kind_b: str) -> float:
    extra = KEY_PAD if (kind_a == "key" or kind_b == "key") else 0.0
    return VIS_R.get(kind_a, 24.0) + VIS_R.get(kind_b, 24.0) + PAD + extra


def cluster_key(nid: str) -> str:
    return re.sub(r"_\d+$", "", nid)


def build() -> tuple[dict, list[str]]:
    raw = json.loads(SRC.read_text(encoding="utf-8"))
    nodes = raw["nodes"]
    by_id = {n["id"]: n for n in nodes}
    issues: list[str] = []

    root_id = "hero_root"
    clusters: "OrderedDict[str, dict]" = OrderedDict()
    for n in nodes:
        nid = n["id"]
        if nid == root_id:
            continue
        ck = cluster_key(nid)
        if ck not in clusters:
            clusters[ck] = {"id": ck, "branch": n["branch"], "nodes": []}
        clusters[ck]["nodes"].append(nid)
    for c in clusters.values():
        c["nodes"].sort(key=lambda i: (by_id[i].get("tier", 0), nodes.index(by_id[i])))
        c["trunk"] = c["nodes"][0]

    grouped: dict[str, list[dict]] = {b[0]: [] for b in BRANCHES}
    for c in clusters.values():
        grouped[c["branch"]].append(c)

    placed: dict[str, dict] = {
        root_id: {
            "pos": [CENTER[0], CENTER[1]], "r": 0.0, "angle": 0.0, "ring": -1,
            "branch": "stat", "kind": "core", "cluster": root_id, "is_trunk": True,
            "depth": 0, "lane": 0, "max_rank": 1, "size": 132,
        }
    }
    layouts: list[dict] = []

    for vb, _name, _tag, _col, _bright, _deep, _icon in BRANCHES:
        a0, a1 = SECTORS[vb]
        cls = grouped[vb]
        n = len(cls)
        margin = MARGINS.get(vb, 4.0)
        span = (a1 - a0) - margin * 2.0
        step = span / max(n - 1, 1)
        for lane, c in enumerate(cls):
            c["angle"] = (a0 + margin + lane * step) if n > 1 else (a0 + a1) * 0.5
            c["lane"] = lane

        for c in cls:
            nodes_in = c["nodes"]
            angle = c["angle"]
            # 英雄樹的升級鏈以 tier 排序後即為由內向外的層序（同簇節點以前一階為前置）
            depth = {nid: i for i, nid in enumerate(nodes_in)}
            kinds = {
                nid: ("key" if nid in KEY_IDS else ("trunk" if nid == c["trunk"] else "normal"))
                for nid in nodes_in
            }
            # 所有星域自第 1 環（r=336）起排，核心周圍留出呼吸區，各扇區起點一致
            min_k0 = 1
            for nid in nodes_in:
                for req in by_id[nid].get("requires", []):
                    if req in placed and float(placed[req]["r"]) > 1.0:
                        need_r = float(placed[req]["r"]) + DEP_OUT
                        k_req = math.ceil((need_r - R_BASE) / R_STEP - 1e-6) - depth[nid]
                        min_k0 = max(min_k0, k_req)
            best = None
            for k0 in range(max(0, min_k0), RINGS):
                ok = True
                trial: dict[str, dict] = {}
                for nid in nodes_in:
                    rr = R_BASE + (k0 + depth[nid]) * R_STEP
                    if rr > R_MAX + 0.1:
                        ok = False
                        break
                    p = polar(angle, rr)
                    trial[nid] = {"pos": [round(p[0], 1), round(p[1], 1)], "r": rr, "angle": angle, "ring": k0 + depth[nid]}
                if not ok:
                    continue
                for nid in nodes_in:
                    for req in by_id[nid].get("requires", []):
                        if req in trial and trial[req]["r"] + DEP_OUT > trial[nid]["r"] + 0.01:
                            ok = False
                if not ok:
                    continue
                for nid, t in trial.items():
                    for oid, o in placed.items():
                        if dist(t["pos"], o["pos"]) < need(kinds[nid], o["kind"]):
                            ok = False
                            break
                    if not ok:
                        break
                if ok:
                    best = (k0, trial)
                    break
            if best is None:
                issues.append("叢集 %s 找不到不重疊位置" % c["id"])
                continue
            k0, trial = best
            for nid in nodes_in:
                t = trial[nid]
                node = by_id[nid]
                is_trunk = nid == c["trunk"]
                kind = kinds[nid]
                placed[nid] = {
                    "pos": t["pos"], "r": t["r"], "angle": round(t["angle"], 2), "ring": t["ring"],
                    "branch": vb, "kind": kind, "cluster": c["id"], "is_trunk": is_trunk,
                    "depth": depth[nid], "lane": c["lane"], "max_rank": int(node.get("max_rank", 1)),
                    "size": {"key": 72, "trunk": 64, "normal": 48}.get(kind, 56),
                }
            c.update({"angle": round(angle, 2), "start_ring": k0, "max_depth": max(depth.values())})
            layouts.append({
                "id": c["id"], "branch": vb, "nodes": nodes_in, "trunk": c["trunk"],
                "angle": round(angle, 2), "start_ring": k0, "max_depth": max(depth.values()),
                "lane": c["lane"], "increment": False,
            })

    # 自檢：覆蓋、重疊（依視覺半徑）、越界、前置向外
    missing = [n["id"] for n in nodes if n["id"] not in placed]
    if missing:
        issues.append("缺失節點: %s" % missing)
    ids = list(placed.keys())
    min_pair = None
    min_slack = None
    for i in range(len(ids)):
        for j in range(i + 1, len(ids)):
            a, b = placed[ids[i]], placed[ids[j]]
            d = dist(a["pos"], b["pos"])
            if min_pair is None or d < min_pair[0]:
                min_pair = (d, ids[i], ids[j])
            slack = d - need(str(a["kind"]), str(b["kind"]))
            if min_slack is None or slack < min_slack[0]:
                min_slack = (slack, ids[i], ids[j])
            if slack < -0.01:
                issues.append("重疊 %s ↔ %s 距離 %.1f < 需要 %.0f" % (ids[i], ids[j], d, need(str(a["kind"]), str(b["kind"]))))
    for nid, p in placed.items():
        x, y = p["pos"]
        if not (0 < x < CANVAS_W and 0 < y < CANVAS_H):
            issues.append("越界 %s (%.0f, %.0f)" % (nid, x, y))
    for nid, p in placed.items():
        for req in by_id.get(nid, {}).get("requires", []):
            if req in placed and nid != root_id and float(placed[req]["r"]) > 1.0:
                if placed[req]["r"] + DEP_OUT > p["r"] + 1.0:
                    issues.append("前置未在內側 %s(%.0f) ← %s(%.0f)" % (nid, p["r"], req, placed[req]["r"]))

    kind_count: dict[str, int] = {}
    for p in placed.values():
        k = str(p["kind"])
        kind_count[k] = kind_count.get(k, 0) + 1

    out = {
        "version": 1,
        "tree": "hero",
        "canvas": [CANVAS_W, CANVAS_H],
        "center": [CENTER[0], CENTER[1]],
        "ring_base": R_BASE,
        "ring_step": R_STEP,
        "ring_count": RINGS,
        "incr_radius": R_MAX,
        "min_distance": PAD,
        "branches": [
            {
                "id": b[0], "name": b[1], "tagline": b[2], "color": b[3], "bright": b[4],
                "deep": b[5], "icon": b[6], "legacy": [b[0]], "sector": list(SECTORS[b[0]]),
            }
            for b in BRANCHES
        ],
        "clusters": layouts,
        "nodes": placed,
        "stats": {
            "nodes": len(placed),
            "clusters": len(layouts),
            "kinds": kind_count,
            "min_pair": [round(min_pair[0], 1), min_pair[1], min_pair[2]] if min_pair else None,
            "min_slack": [round(min_slack[0], 1), min_slack[1], min_slack[2]] if min_slack else None,
            "issues": issues,
        },
    }
    return out, issues


def draw_preview(data: dict, path: Path) -> None:
    from PIL import Image, ImageDraw
    W, H = 820, 820
    s = 0.42
    img = Image.new("RGB", (W, H), "#090E13")
    d = ImageDraw.Draw(img)
    cx, cy = W / 2, H / 2

    def pt(p):
        return (cx + (p[0] - CENTER[0]) * s, cy + (p[1] - CENTER[1]) * s)

    colors = {b["id"]: b["color"] for b in data["branches"]}
    for k in range(RINGS):
        rr = (R_BASE + k * R_STEP) * s
        d.ellipse((cx - rr, cy - rr, cx + rr, cy + rr), outline="#1B2831")
    raw = json.loads(SRC.read_text(encoding="utf-8"))
    for n in raw["nodes"]:
        nid = n["id"]
        if nid not in data["nodes"]:
            continue
        for req in n.get("requires", []):
            if req in data["nodes"]:
                d.line([pt(data["nodes"][req]["pos"]), pt(data["nodes"][nid]["pos"])], fill="#3A3424")
    for nid, p in data["nodes"].items():
        col = colors[p["branch"]]
        x, y = pt(p["pos"])
        kind = p["kind"]
        if kind == "core":
            d.rectangle((x - 7, y - 7, x + 7, y + 7), fill="#F6E6BE", outline="#D9B36C")
        elif kind == "key":
            r = 5
            d.polygon([(x, y - r - 1), (x + r, y), (x, y + r + 1), (x - r, y)], fill=col, outline="#F6E6BE")
            d.ellipse((x - 1.5, y - 1.5, x + 1.5, y + 1.5), fill="#FFF6DC")
        elif kind == "trunk":
            d.rectangle((x - 4, y - 4, x + 4, y + 4), fill=col, outline="#F6E6BE")
        else:
            d.rectangle((x - 3, y - 3, x + 3, y + 3), fill="#131D26", outline=col)
    for b in data["branches"]:
        mid = (b["sector"][0] + b["sector"][1]) * 0.5
        tx, ty = pt(polar(mid, R_MAX + 40))
        d.text((tx - 8, ty - 6), b["id"], fill=b["color"])
    img.save(path)


def main() -> int:
    data, issues = build()
    OUT.write_text(json.dumps(data, ensure_ascii=False, indent=1), encoding="utf-8")
    st = data["stats"]
    print("nodes=%d clusters=%d kinds=%s min_pair=%s min_slack=%s issues=%d" % (
        st["nodes"], st["clusters"], st["kinds"], st["min_pair"], st["min_slack"], len(issues)))
    for i in issues:
        print(" !", i)
    if "--preview" in sys.argv:
        draw_preview(data, PREVIEW)
        print("preview ->", PREVIEW)
    return 1 if issues else 0


if __name__ == "__main__":
    sys.exit(main())
