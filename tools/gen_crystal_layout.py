# -*- coding: utf-8 -*-
"""生成水晶星盤的放射式布局（data/talents/crystal_layout.json）。

- 只讀 data/talents/crystal.json（原始數值/前置/成本不改動）。
- 175 個節點映射到五個扇區：晶核 / 箭塔 / 防線 / 共振 / 收穫。
- 主幹族（同一升級鏈）沿射線由內向外排列；30 個增量樞紐放在外圈星環。
- 位置一次算好寫入 JSON，遊戲內不再重排；本腳本同時做重疊/越界/交叉自檢。

用法：python tools/gen_crystal_layout.py [--preview]
"""
from __future__ import annotations

import json
import math
import sys
from collections import defaultdict, OrderedDict
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "data/talents/crystal.json"
OUT = ROOT / "data/talents/crystal_layout.json"
PREVIEW = ROOT / "design/talent-tree-layout-crystal-v2.png"

CANVAS_W, CANVAS_H = 2400, 2300
CENTER = (1200.0, 1150.0)
R_BASE = 300.0
R_STEP = 68.0
R_INCR = 932.0
MIN_DIST = 66.0
MIN_INCR_DIST = 80.0
DEP_OUT = 44.0
RINGS = 9  # 300, 368, 436, 504, 572, 640, 708, 776, 844

BRANCHES = [
    # id, name, tagline, color, bright, deep, icon, icon sprite
    ("core", "晶核", "生命與修復", "#8FD8F2", "#E8FBFF", "#24506E", "badge_core.png", "晶核徽章"),
    ("tower", "箭塔", "輸出與強化", "#6FC7A8", "#D2F8E8", "#1F5A50", "badge_tower.png", "箭塔徽章"),
    ("defense", "防線", "防禦與守軍", "#D9B36C", "#F8E4B4", "#5E451F", "badge_defense.png", "防線徽章"),
    ("resonance", "共振", "元素與技能", "#B08CE0", "#EBDCFF", "#3F2D63", "badge_resonance.png", "共振徽章"),
    ("harvest", "收穫", "資源與成長", "#7EDB8F", "#DDFFE4", "#235432", "badge_harvest.png", "收穫徽章"),
]
# 扇區角度（度，-90 = 正上方，順時針為正）
SECTORS = {
    "core": (-110.5, -72.5),        # 38°
    "tower": (-67.5, 4.5),          # 72°
    "defense": (9.5, 49.5),         # 40°
    "resonance": (54.5, 171.5),     # 117°
    "harvest": (176.5, 244.5),      # 68°
}
SECTOR_GAP = 6.0

LEGACY_MAP = {
    "core": "core", "tower": "tower", "barrack": "defense",
    "aura": "resonance", "skill": "resonance", "element": "resonance",
    "econ": "harvest", "event": "harvest", "armory": "harvest",
    "incr_core": "core", "incr_tower": "tower", "incr_barrack": "defense",
    "incr_aura": "resonance", "incr_econ": "harvest",
}
KEY_IDS = {
    "core_shield_1", "core_shatter_2", "tower_slot_3", "tower_enh_multi_2",
    "barrack_count_2", "aura_break_2", "aura_resonance", "skill_slot_2",
    "skill_frost_2", "skill_guard_2", "skill_frenzy_2", "skill_cooldown",
    "element_pen_2", "element_resonance", "econ_essence_3", "econ_tower_slot",
    "econ_skill_slot", "econ_mercenary", "event_immunity", "armory_grade_4",
    "armory_set_1", "armory_second_weapon",
}
# 增量樞紐的外環順序（每組 6 個，均勻鋪在扇區外圈）
INCR_GROUPS = ["incr_core", "incr_tower", "incr_barrack", "incr_aura", "incr_econ"]


def polar(angle_deg: float, radius: float) -> tuple[float, float]:
    a = math.radians(angle_deg)
    return (CENTER[0] + math.cos(a) * radius, CENTER[1] + math.sin(a) * radius)


def dist(a, b) -> float:
    return math.hypot(a[0] - b[0], a[1] - b[1])


def cluster_key(node: dict) -> str:
    nid = node["id"]
    branch = node["branch"]
    if branch == "core" and nid == "core_resist_1":
        return "core_resist"
    # 去掉尾部 _數字的升級階
    parts = nid.rsplit("_", 1)
    if len(parts) == 2 and parts[1].isdigit():
        base = parts[0]
        # 這些是獨立單節點，不合併
        if base in ("aura_heal",) and False:
            return nid
        if branch == "armory" and base in ("armory_set", "armory_second_weapon"):
            return nid
        if base == "armory_second_weapon":
            return nid
        return base
    return nid


def build() -> tuple[dict, list[str]]:
    raw = json.loads(SRC.read_text(encoding="utf-8"))
    nodes = raw["nodes"]
    by_id = {n["id"]: n for n in nodes}
    issues: list[str] = []

    # 1) 分支映射 + 叢集（升級鏈）
    clusters: "OrderedDict[str, dict]" = OrderedDict()
    for n in nodes:
        nid = n["id"]
        if nid == "root":
            continue
        if n["branch"] == "incr":
            continue  # 增量樞紐之後統一排外環
        vb = LEGACY_MAP[n["branch"]]
        ck = cluster_key(n)
        if ck not in clusters:
            clusters[ck] = {"id": ck, "branch": vb, "legacy": n["branch"], "nodes": []}
        clusters[ck]["nodes"].append(nid)
    for c in clusters.values():
        c["nodes"].sort(key=lambda i: (by_id[i]["tier"], nodes.index(by_id[i])))
        c["trunk"] = c["nodes"][0]

    # 依分支分組，並按原始分支 + 首次出現順序排序
    branch_order = [b[0] for b in BRANCHES]
    grouped: dict[str, list[dict]] = {b: [] for b in branch_order}
    for c in clusters.values():
        grouped[c["branch"]].append(c)

    placed: dict[str, dict] = {}  # id -> {pos, r, angle, branch, kind, ...}
    placed["root"] = {
        "pos": [CENTER[0], CENTER[1]], "r": 0.0, "angle": 0.0, "ring": -1,
        "branch": "core", "kind": "core", "cluster": "root", "is_trunk": True,
        "depth": 0, "lane": 0, "max_rank": 1, "size": 132,
    }
    layouts: list[dict] = []

    def radius_of(nid: str) -> float:
        return float(placed[nid]["r"]) if nid in placed else 0.0

    # 2) 每個分支逐個叢集沿射線放置
    for vb in branch_order:
        a0, a1 = SECTORS[vb]
        cls = grouped[vb]
        n = len(cls)
        margin = 2.6
        span = (a1 - a0) - margin * 2
        step = span / max(n - 1, 1)
        # 先算好每叢集角度（lane 固定），再按跨叢集依賴拓撲排序放置
        lanes = {}
        for lane, c in enumerate(cls):
            lanes[c["id"]] = lane
            c["angle"] = (a0 + margin + lane * step) if n > 1 else (a0 + a1) * 0.5
        cid_of = {}
        for c in cls:
            for nid in c["nodes"]:
                cid_of[nid] = c["id"]
        deps = {c["id"]: set() for c in cls}
        for c in cls:
            for nid in c["nodes"]:
                for req in by_id[nid]["requires"]:
                    if req in cid_of and cid_of[req] != c["id"]:
                        deps[c["id"]].add(cid_of[req])
        ordered = []
        done = set()
        while len(ordered) < len(cls):
            ready = [c for c in cls if c["id"] not in done and deps[c["id"]] <= done]
            if ready:
                # 長鏈優先（需要連續同角徑向位置），其次單元優先
                ready.sort(key=lambda c: (-len(c["nodes"]), -c.get("_depth_span", 0), c["id"]))
                pick = ready[0]
                ordered.append(pick)
                done.add(pick["id"])
            else:  # 環（不應存在）→ 直接加入剩餘
                for c in cls:
                    if c["id"] not in done:
                        ordered.append(c)
                        done.add(c["id"])
                break
        for c in ordered:
            lane = lanes[c["id"]]
            angle = c["angle"]
            nodes_in = c["nodes"]
            depth = {nid: 0 for nid in nodes_in}
            # 依 requires 計算鏈內深度（可處理同一叢集內的分支）
            for _ in range(len(nodes_in) + 1):
                changed = False
                for nid in nodes_in:
                    for req in by_id[nid]["requires"]:
                        if req in depth:
                            d = depth[req] + 1
                            if d > depth[nid]:
                                depth[nid] = d
                                changed = True
                if not changed:
                    break

            # 跨叢集前置：起始環必須讓子節點落在前置外側
            min_k0 = 0
            for nid in nodes_in:
                for req in by_id[nid]["requires"]:
                    if req in placed:
                        need_r = float(placed[req]["r"]) + DEP_OUT
                        k_req = math.ceil((need_r - R_BASE) / R_STEP - 1e-6) - depth[nid]
                        min_k0 = max(min_k0, k_req)
            # 嘗試各起始環；同一叢集內同一深度若有多個節點，允許小角度展開
            best = None
            for k0 in range(max(0, min_k0), RINGS):
                ok = True
                trial: dict[str, dict] = {}
                # 同深度分組 → 小夾角錯開
                by_depth: dict[int, list[str]] = defaultdict(list)
                for nid in nodes_in:
                    by_depth[depth[nid]].append(nid)
                for d, group in by_depth.items():
                    g = len(group)
                    for gi, nid in enumerate(group):
                        da = 0.0 if g == 1 else (gi - (g - 1) / 2.0) * 8.0
                        ang = angle + da
                        rr = R_BASE + (k0 + d) * R_STEP
                        if rr > R_BASE + (RINGS - 1) * R_STEP + 0.1:
                            ok = False
                            break
                        p = polar(ang, rr)
                        trial[nid] = {"pos": [round(p[0], 1), round(p[1], 1)], "r": rr, "angle": ang, "ring": k0 + d}
                    if not ok:
                        break
                if not ok:
                    continue
                # 依賴要在外側
                for nid in nodes_in:
                    for req in by_id[nid]["requires"]:
                        if req in trial and trial[req]["r"] + DEP_OUT > trial[nid]["r"] + 0.01:
                            ok = False
                if not ok:
                    continue
                # 碰撞檢查
                for nid, t in trial.items():
                    for oid, o in placed.items():
                        if dist(t["pos"], o["pos"]) < MIN_DIST:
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
                kind = "key" if nid in KEY_IDS else ("trunk" if nid == c["trunk"] else "normal")
                placed[nid] = {
                    "pos": t["pos"], "r": t["r"], "angle": round(t["angle"], 2), "ring": t["ring"],
                    "branch": vb, "kind": kind, "cluster": c["id"], "is_trunk": nid == c["trunk"],
                    "depth": depth[nid], "lane": lane, "max_rank": int(node["max_rank"]),
                    "size": 60 if kind == "key" else (56 if kind == "trunk" else 48),
                }
            c.update({"angle": round(angle, 2), "start_ring": k0, "max_depth": max(depth.values()), "lane": lane})
            layouts.append(c)

    # 3) 增量樞紐：沿其前置叢集的射線放在外圈星環（連線短且不繞盤）
    incr_nodes = [n for n in nodes if n["branch"] == "incr"]
    cid_of_node = {}
    for c in layouts:
        for nid in c["nodes"]:
            cid_of_node[nid] = c["id"]
    cluster_angle = {c["id"]: c["angle"] for c in layouts if not c.get("increment")}
    min_ang = math.degrees(2.0 * math.asin(min(1.0, (MIN_INCR_DIST * 1.14) / (2.0 * R_INCR))))
    for g in INCR_GROUPS:
        vb = LEGACY_MAP[g]
        a0, a1 = SECTORS[vb]
        group = [n for n in incr_nodes if n["id"].startswith(g + "_") and cluster_key(n) == n["id"]]
        # 後備：以 icon 前綴歸組
        if not group:
            group = [n for n in incr_nodes if n.get("icon", "").startswith(g)]
        group.sort(key=lambda n: nodes.index(n))
        m = len(group)
        if m == 0:
            issues.append("增量組 %s 沒有節點" % g)
            continue
        lo, hi = a0 + 3.5, a1 - 3.5
        # 期望角度 = 前置節點所屬叢集的射線角度
        angs = []
        for n in group:
            ang = None
            for req in n.get("requires", []):
                rc = cid_of_node.get(req)
                if rc in cluster_angle:
                    ang = cluster_angle[rc]
                    break
            angs.append(min(max(ang if ang is not None else (lo + hi) * 0.5, lo), hi))
        # 同組過近：以最小角度間距向兩側推開，最後夾回扇區
        for _ in range(60):
            moved = False
            for i in range(1, m):
                gap = angs[i] - angs[i - 1]
                if gap < min_ang - 1e-9:
                    push = (min_ang - gap) * 0.5 + 0.01
                    angs[i - 1] -= push
                    angs[i] += push
                    moved = True
            for i in range(m):
                angs[i] = min(max(angs[i], lo), hi)
            for i in range(m - 2, -1, -1):
                if angs[i + 1] - angs[i] < min_ang - 1e-9:
                    angs[i] = max(lo, angs[i + 1] - min_ang)
                    moved = True
            for i in range(1, m):
                if angs[i] - angs[i - 1] < min_ang - 1e-9:
                    angs[i] = min(hi, angs[i - 1] + min_ang)
                    moved = True
            if not moved:
                break
        for i, n in enumerate(group):
            ang = angs[i]
            p = polar(ang, R_INCR)
            nid = n["id"]
            # 碰撞檢查
            for oid, o in placed.items():
                if dist(p, o["pos"]) < MIN_INCR_DIST:
                    issues.append("增量 %s 與 %s 太近 (%.1f)" % (nid, oid, dist(p, o["pos"])))
            placed[nid] = {
                "pos": [round(p[0], 1), round(p[1], 1)], "r": R_INCR, "angle": round(ang, 2), "ring": 99,
                "branch": vb, "kind": "increment", "cluster": nid, "is_trunk": True,
                "depth": 0, "lane": 100 + i, "max_rank": int(n["max_rank"]), "size": 60,
            }
            layouts.append({
                "id": nid, "branch": vb, "legacy": "incr", "nodes": [nid], "trunk": nid,
                "angle": round(ang, 2), "start_ring": -1, "max_depth": 0, "increment": True,
            })

    # 4) 自檢：覆蓋、重疊、越界、依賴向外
    missing = [n["id"] for n in nodes if n["id"] not in placed]
    if missing:
        issues.append("缺失節點: %s" % missing)
    ids = list(placed.keys())
    min_pair = None
    for i in range(len(ids)):
        for j in range(i + 1, len(ids)):
            a, b = placed[ids[i]], placed[ids[j]]
            d = dist(a["pos"], b["pos"])
            if min_pair is None or d < min_pair[0]:
                min_pair = (d, ids[i], ids[j])
            need = MIN_INCR_DIST if ("increment" in (a["kind"], b["kind"])) else MIN_DIST
            if d < need - 0.01:
                issues.append("重疊 %s ↔ %s 距離 %.1f < %.0f" % (ids[i], ids[j], d, need))
    for nid, p in placed.items():
        x, y = p["pos"]
        if not (0 < x < CANVAS_W and 0 < y < CANVAS_H):
            issues.append("越界 %s (%.0f, %.0f)" % (nid, x, y))
    for nid, p in placed.items():
        for req in by_id.get(nid, {}).get("requires", []):
            if req in placed and nid != "root":
                if placed[req]["r"] + 1.0 > p["r"] + DEP_OUT:
                    issues.append("前置未在內側 %s(%.0f) ← %s(%.0f)" % (nid, p["r"], req, placed[req]["r"]))
    # 交叉數（跨叢集連線，僅統計估算）
    edges = []
    for nid, p in placed.items():
        for req in by_id.get(nid, {}).get("requires", []):
            if req in placed and placed[req]["cluster"] != p["cluster"]:
                edges.append((nid, req))

    def seg_cross(a, b, c, d) -> bool:
        def ccw(p, q, r):
            return (r[1] - p[1]) * (q[0] - p[0]) - (q[1] - p[1]) * (r[0] - p[0])
        d1, d2 = ccw(a, b, c), ccw(a, b, d)
        d3, d4 = ccw(c, d, a), ccw(c, d, b)
        return (d1 * d2 < 0) and (d3 * d4 < 0)

    cross = 0
    for i in range(len(edges)):
        a1 = placed[edges[i][1]]["pos"]
        a2 = placed[edges[i][0]]["pos"]
        for j in range(i + 1, len(edges)):
            if set(edges[i]) & set(edges[j]):
                continue
            b1 = placed[edges[j][1]]["pos"]
            b2 = placed[edges[j][0]]["pos"]
            if seg_cross(a1, a2, b1, b2):
                cross += 1

    # 5) 組裝輸出
    out = {
        "version": 1,
        "tree": "crystal",
        "canvas": [CANVAS_W, CANVAS_H],
        "center": [CENTER[0], CENTER[1]],
        "ring_base": R_BASE,
        "ring_step": R_STEP,
        "incr_radius": R_INCR,
        "min_distance": MIN_DIST,
        "branches": [
            {
                "id": b[0], "name": b[1], "tagline": b[2], "color": b[3], "bright": b[4],
                "deep": b[5], "icon": b[6], "legacy": [k for k in LEGACY_MAP if LEGACY_MAP[k] == b[0]],
                "sector": list(SECTORS[b[0]]),
            }
            for b in BRANCHES
        ],
        "legacy_map": LEGACY_MAP,
        "clusters": layouts,
        "nodes": placed,
        "stats": {
            "nodes": len(placed),
            "clusters": len(layouts),
            "min_pair": [round(min_pair[0], 1), min_pair[1], min_pair[2]] if min_pair else None,
            "cross_cluster_edges": len(edges),
            "estimated_crossings": cross,
            "issues": issues,
        },
    }
    return out, issues


def draw_preview(data: dict, path: Path) -> None:
    from PIL import Image, ImageDraw
    W, H = 1100, 1050
    s = 0.47
    img = Image.new("RGB", (W, H), "#090E13")
    d = ImageDraw.Draw(img)
    cx, cy = W / 2, H / 2

    def pt(p):
        return (cx + (p[0] - CENTER[0]) * s, cy + (p[1] - CENTER[1]) * s)

    colors = {b["id"]: b["color"] for b in data["branches"]}
    d.ellipse((cx - 240 * s, cy - 240 * s, cx + 240 * s, cy + 240 * s), outline="#22323E")
    d.ellipse((cx - 300 * s, cy - 300 * s, cx + 300 * s, cy + 300 * s), outline="#1B2831")
    d.ellipse((cx - 660 * s, cy - 660 * s, cx + 660 * s, cy + 660 * s), outline="#1B2831")
    d.ellipse((cx - 772 * s, cy - 772 * s, cx + 772 * s, cy + 772 * s), outline="#3A3424")
    for nid, p in data["nodes"].items():
        col = colors[p["branch"]]
        for req in data["clusters"]:
            pass
    # edges
    raw = json.loads(SRC.read_text(encoding="utf-8"))
    for n in raw["nodes"]:
        nid = n["id"]
        if nid not in data["nodes"]:
            continue
        for req in n["requires"]:
            if req in data["nodes"]:
                a, b = pt(data["nodes"][req]["pos"]), pt(data["nodes"][nid]["pos"])
                inc = data["nodes"][req]["kind"] == "increment" or data["nodes"][nid]["kind"] == "increment"
                d.line([a, b], fill="#5E4E2E" if inc else "#2C3D47", width=2 if inc else 1)
    for nid, p in data["nodes"].items():
        x, y = pt(p["pos"])
        col = "#FFD166" if p["kind"] == "increment" else colors[p["branch"]]
        r = 6 if p["kind"] in ("core",) else (4.5 if p["kind"] == "increment" else (3.5 if p["is_trunk"] else 2))
        d.rectangle((x - r, y - r, x + r, y + r), fill=col if p["is_trunk"] or p["kind"] == "increment" else "#131D26", outline=col)
    # sector labels
    for b in data["branches"]:
        a = math.radians((b["sector"][0] + b["sector"][1]) / 2)
        d.text((cx + math.cos(a) * 810 * s - 12, cy + math.sin(a) * 810 * s - 6), b["id"], fill=b["color"])
    img.save(path)


def main() -> int:
    data, issues = build()
    OUT.write_text(json.dumps(data, ensure_ascii=False, indent=1), encoding="utf-8")
    st = data["stats"]
    print("nodes=%d clusters=%d min_pair=%s cross_edges=%d est_crossings=%d" % (
        st["nodes"], st["clusters"], st["min_pair"], st["cross_cluster_edges"], st["estimated_crossings"]))
    print("issues=%d" % len(issues))
    for m in issues[:30]:
        print("  !", m)
    if "--preview" in sys.argv:
        draw_preview(data, PREVIEW)
        print("preview ->", PREVIEW)
    return 1 if issues else 0


if __name__ == "__main__":
    raise SystemExit(main())
