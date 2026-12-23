#!/usr/bin/env python3
"""Generate and validate the dual talent-tree data files.

Single source of truth for the crystal tree is scripts/crystal_tree.gd
(legacy NODES table). This script parses it, keeps every legacy id/cost/
requires/effects/grants intact, adds star-map coordinates and the new
incremental hub ring, and emits data/talents/*.json.

Rerun:  python tools/gen_talent_data.py
"""
from __future__ import annotations

import json
import math
import re
from collections import defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SOURCE_GD = ROOT / "scripts" / "crystal_tree.gd"
OUT_DIR = ROOT / "data" / "talents"

CRYSTAL_CENTER = (1000.0, 800.0)
CRYSTAL_CANVAS = (2000.0, 1600.0)
HERO_CENTER = (900.0, 700.0)
HERO_CANVAS = (1800.0, 1400.0)

BRANCH_ORDER = [
    "core", "tower", "barrack", "aura", "skill", "element", "econ", "event", "armory"
]
BRANCH_ANGLES = {
    # degrees, clockwise from top
    "core": -90, "tower": -50, "barrack": -10, "aura": 30,
    "skill": 70, "element": 110, "econ": 150, "event": 190, "armory": 230,
}
BRANCH_COLORS = {
    "core": "#A5D7D8", "tower": "#72B2AC", "barrack": "#B79A60",
    "aura": "#7E6098", "skill": "#E0C68A", "element": "#C86A54",
    "econ": "#7EE08A", "event": "#9FB3C8", "armory": "#D6F0F0",
    "incr": "#FFD166",
    "stat": "#72B2AC", "act": "#E0C68A", "pass": "#7EE08A", "mast": "#C86A54",
}


# ---------------------------------------------------------------- parsing
def parse_legacy_nodes(text: str) -> list[dict]:
    blocks = re.findall(r"^\t\{(.*?)^\t\},?$", text, re.M | re.S)
    nodes = []
    for block in blocks:
        m_id = re.search(r'"id":\s*"([^"]+)"', block)
        if not m_id:
            continue
        node = {"id": m_id.group(1)}
        for key in ("name", "desc"):
            m = re.search(r'"%s":\s*"([^"]*)"' % key, block)
            node[key] = m.group(1) if m else ""
        m = re.search(r'"cost":\s*(-?[\d.]+)', block)
        node["cost"] = int(float(m.group(1))) if m else 0
        m = re.search(r'"requires":\s*"([^"]*)"', block)
        node["requires"] = [m.group(1)] if m and m.group(1) else []
        m = re.search(r'"effects":\s*(\{[^}]*\})', block)
        node["effects"] = (
            {k: float(v) for k, v in re.findall(r'"([^"]+)":\s*(-?[\d.]+)', m.group(1))}
            if m else {}
        )
        m = re.search(r'"grants":\s*(\[[^\]]*\])', block)
        node["grants"] = re.findall(r'"([^"]+)"', m.group(1)) if m else []
        node["implemented"] = '"implemented": false' not in block
        nodes.append(node)
    return nodes


def branch_of(node_id: str) -> str:
    if node_id == "root":
        return "root"
    for prefix, branch in (
        ("core_", "core"), ("tower_", "tower"), ("barrack_", "barrack"),
        ("aura_", "aura"), ("skill_", "skill"), ("element_", "element"),
        ("reaction_", "element"), ("econ_", "econ"), ("event_", "event"),
        ("armory_", "armory"), ("incr_", "incr"),
        ("stat_", "stat"), ("act_", "act"), ("pass_", "pass"), ("mast_", "mast"),
    ):
        if node_id.startswith(prefix):
            return branch
    raise ValueError("unknown branch for id: " + node_id)


# ------------------------------------------------------------ layout util
def polar(center: tuple[float, float], radius: float, deg: float) -> list[float]:
    rad = math.radians(deg)
    return [round(center[0] + radius * math.cos(rad), 1),
            round(center[1] + radius * math.sin(rad), 1)]


def relax(nodes: list[dict], center: tuple[float, float], min_dist: float = 52.0,
          canvas: tuple[float, float] = (2000.0, 1600.0), iterations: int = 90) -> None:
    """Gentle collision relaxation so no two nodes overlap on the star chart."""
    by_id = {n["id"]: n for n in nodes}
    movable = [n for n in nodes if n["id"] != "root"]
    for _ in range(iterations):
        moved = False
        for i, a in enumerate(movable):
            pa = a["pos"]
            for b in movable[i + 1:]:
                pb = b["pos"]
                dx, dy = pb[0] - pa[0], pb[1] - pa[1]
                d = math.hypot(dx, dy)
                if d < min_dist:
                    if d < 0.01:
                        dx, dy, d = 1.0, 0.0, 1.0
                    push = (min_dist - d) * 0.5
                    nx, ny = dx / d * push, dy / d * push
                    pa[0] -= nx; pa[1] -= ny
                    pb[0] += nx; pb[1] += ny
                    moved = True
            # keep outside core halo
            cd = math.hypot(pa[0] - center[0], pa[1] - center[1])
            if cd < 118.0:
                if cd < 0.01:
                    pa[0], pa[1] = center[0] + 118.0, center[1]
                else:
                    pa[0] = center[0] + (pa[0] - center[0]) / cd * 118.0
                    pa[1] = center[1] + (pa[1] - center[1]) / cd * 118.0
                moved = True
            pa[0] = round(max(46.0, min(canvas[0] - 46.0, pa[0])), 1)
            pa[1] = round(max(46.0, min(canvas[1] - 46.0, pa[1])), 1)
        if not moved:
            break
    for n in nodes:
        n["pos"] = [round(float(n["pos"][0]), 1), round(float(n["pos"][1]), 1)]


def layout_branch_tree(nodes: list[dict], branch: str, center: tuple[float, float],
                       angle_deg: float, sector_deg: float,
                       radius_start: float = 165.0, radius_step: float = 82.0) -> None:
    """Arrange one branch as radial chains rooted at its direct root children."""
    group = [n for n in nodes if n["branch"] == branch]
    if not group:
        return
    by_id = {n["id"]: n for n in group}
    children = defaultdict(list)
    roots = []
    for n in group:
        reqs = [r for r in n["requires"] if r in by_id]
        if not reqs:
            roots.append(n)
        else:
            children[reqs[0]].append(n)

    # Special case: element branch has 21 reactions directly under root;
    # give it a wider sector and split into two rings to avoid crowding.
    spread = sector_deg
    if branch == "element":
        spread = 78.0
    chains = []
    for r in roots:
        chain = []
        cur = r
        while cur is not None:
            chain.append(cur)
            kids = children.get(cur["id"], [])
            cur = kids[0] if kids else None
        chains.append(chain)
    # Remaining nodes not on primary chains (e.g. cross-linked mastery): attach by depth
    placed_ids = {n["id"] for ch in chains for n in ch}
    for n in group:
        if n["id"] not in placed_ids:
            chains.append([n])

    count = len(chains)
    for idx, chain in enumerate(chains):
        offset = (0.0 if count == 1 else (idx / (count - 1) - 0.5) * spread)
        ang = angle_deg + offset
        for depth, n in enumerate(chain):
            radius = radius_start + depth * radius_step
            if branch == "element" and len(chain) == 1 and count > 12:
                # two concentric rings for the 21 reactions
                ring = idx % 2
                radius = radius_start + ring * 86.0 + (idx // 2) * 3.0
            n["pos"] = polar(center, radius, ang)


# --------------------------------------------------------------- builders
def build_crystal(legacy: list[dict]) -> list[dict]:
    nodes = []
    for src in legacy:
        nid = src["id"]
        branch = branch_of(nid)
        nodes.append({
            "id": nid, "tree": "crystal", "name": src["name"], "branch": branch,
            "tier": 0 if nid == "root" else 1,
            "pos": list(CRYSTAL_CENTER) if nid == "root" else [0.0, 0.0],
            "requires": src["requires"], "max_rank": 1, "cost": src["cost"],
            "cost_step": 0, "currency": "essence", "icon": branch,
            "desc": src["desc"], "effects": src["effects"],
            "effects_per_rank": {}, "grants": src["grants"],
            "implemented": src["implemented"],
        })
    by_id = {n["id"]: n for n in nodes}

    for branch in BRANCH_ORDER:
        layout_branch_tree(nodes, branch, CRYSTAL_CENTER, BRANCH_ANGLES[branch], 34.0)

    # Compute tier from requires depth (used by fog-of-war reveal)
    for _ in range(12):
        for n in nodes:
            if not n["requires"]:
                continue
            n["tier"] = max([n["tier"]] + [by_id[r]["tier"] + 1 for r in n["requires"] if r in by_id])

    # --- 30 incremental hubs (5 groups x 6), outer golden ring -------------
    groups = [
        ("core", "晶核", 4, [
            ("incr_core_hp", "晶核血量", "水晶生命 +120 / 級", {"crystal_hp_flat": 120.0}, "core_hp_1"),
            ("incr_core_shield", "晶核護盾", "開局護盾 +40 / 級", {"crystal_shield_flat": 40.0}, "core_shield_1"),
            ("incr_core_regen", "晶核再生", "修復速度 +8% / 級", {"crystal_repair_per_sec_pct": 0.08}, "core_regen_1"),
            ("incr_core_resist", "晶核減傷", "水晶受擊減傷 2% / 級", {"crystal_damage_taken_pct": -0.02}, "core_resist_1"),
            ("incr_core_collapse", "晶核韌性", "崩解倒數 +3 秒 / 級", {"crystal_collapse_time_flat": 3.0}, "core_collapse_1"),
            ("incr_core_shatter", "碎晶餘韻", "碎晶爆傷害 +40 / 級", {"shatter_damage_pct": 0.40}, "core_shatter_1"),
        ]),
        ("tower", "箭塔", 5, [
            ("incr_tower_dmg", "塔傷增幅", "附屬箭塔傷害 +4% / 級", {"tower_damage_pct": 0.04}, "tower_dmg_1"),
            ("incr_tower_rate", "塔速增幅", "附屬箭塔射速 +3% / 級", {"tower_fire_rate_pct": 0.03}, "tower_rate_1"),
            ("incr_tower_range", "塔距增幅", "附屬箭塔射程 +0.3m / 級", {"tower_range_flat": 0.3}, "tower_range_1"),
            ("incr_tower_multi", "塔彈增幅", "每發箭數 +1 / 級", {"tower_projectiles_flat": 1.0}, "tower_enh_multi_1"),
            ("incr_tower_crit", "塔暴增幅", "塔暴擊率 +2% / 級", {"tower_crit_chance_pct": 0.02}, "tower_enh_armorpen_1"),
            ("incr_tower_slot", "塔座增幅", "附屬箭塔上限 +1 / 級", {"tower_limit_flat": 1.0}, "tower_slot_3"),
        ]),
        ("barrack", "防線", 4, [
            ("incr_barrack_troops", "兵力擴編", "每營兵力上限 +1 / 級", {"barrack_troops_flat": 1.0}, "barrack_troops_1"),
            ("incr_barrack_respawn", "補員加速", "守軍重生 -0.4 秒 / 級", {"barrack_respawn_flat": -0.4}, "barrack_respawn_1"),
            ("incr_barrack_hp", "兵員生命", "守軍生命 +8% / 級", {"barrack_hp_pct": 0.08}, "barrack_hp_1"),
            ("incr_barrack_dmg", "兵員攻擊", "守軍攻擊 +8% / 級", {"barrack_damage_pct": 0.08}, "barrack_sword_1"),
            ("incr_barrack_block", "攔截廣度", "同時攔截 +1 敵 / 級", {"barrack_block_flat": 1.0}, "barrack_count_1"),
            ("incr_barrack_durability", "兵營耐久", "兵營承受傷害 -10% / 級", {"barrack_damage_taken_pct": -0.10}, "barrack_count_1"),
        ]),
        ("aura", "共振", 6, [
            ("incr_res_aura_radius", "光環半徑", "所有光環半徑 +0.25m / 級", {"aura_radius_flat": 0.25}, "aura_resonance"),
            ("incr_res_aura_power", "光環強度", "光環效果 +3% / 級", {"aura_power_pct": 0.03}, "aura_might_1"),
            ("incr_res_elem_pen", "元素穿透", "無視抗性 +3% / 級", {"resist_pen_pct": 0.03}, "element_pen_1"),
            ("incr_res_reaction", "反應增傷", "元素反應傷害 +5% / 級", {"reaction_mastery_pct": 0.05}, "element_mastery_1"),
            ("incr_res_cd", "冷卻縮減", "水晶技能冷卻 -3% / 級", {"cooldown_pct": -0.03}, "skill_cooldown"),
            ("incr_res_status", "狀態延長", "元素狀態持續 +5% / 級", {"status_duration_pct": 0.05}, "element_resonance"),
        ]),
        ("econ", "收穫", 5, [
            ("incr_econ_essence", "精華增益", "結算精華 +4% / 級", {"essence_gain_pct": 0.04}, "econ_essence_1"),
            ("incr_econ_gold", "金幣掉落", "擊殺金幣 +5% / 級", {"gold_drop_pct": 0.05}, "econ_gold_1"),
            ("incr_econ_startgold", "開局金幣", "開局金幣 +15 / 級", {"start_gold_flat": 15.0}, "econ_startgold_1"),
            ("incr_econ_affix", "詞綴錘鍊", "裝備詞綴數值 +3% / 級", {"affix_scale_pct": 0.03}, "armory_affix_1"),
            ("incr_econ_grade", "掉落品級", "高品級掉落權重 +5% / 級", {"drop_grade_pct": 0.05}, "armory_grade_2"),
            ("incr_econ_event", "事件收益", "事件獎勵 +5% / 級", {"event_reward_pct": 0.05}, "event_reward"),
        ]),
    ]
    for g_idx, (anchor_branch, group_name, base_cost, items) in enumerate(groups):
        group_angle = BRANCH_ANGLES[anchor_branch]
        for i, (nid, name, desc, effects_per_rank, req) in enumerate(items):
            radius = 640.0 + (i % 2) * 58.0
            angle = group_angle - 24.0 + i * 9.6
            nodes.append({
                "id": nid, "tree": "crystal", "name": "%s · %s" % (group_name, name),
                "branch": "incr", "tier": 5, "pos": polar(CRYSTAL_CENTER, radius, angle),
                "requires": [req], "max_rank": 2 if nid == "incr_tower_slot" else 5,
                "cost": base_cost, "cost_step": 2, "currency": "essence",
                "icon": "incr_" + anchor_branch, "desc": desc,
                "effects": {}, "effects_per_rank": effects_per_rank,
                "grants": [], "implemented": True,
            })

    relax(nodes, CRYSTAL_CENTER, 48.0, CRYSTAL_CANVAS, 140)
    return nodes


def build_hero() -> list[dict]:
    nodes: list[dict] = []

    def add(nid, name, branch, tier, requires, max_rank, cost, desc,
            effects=None, effects_per_rank=None, grants=None, angle=0.0, radius=180.0):
        nodes.append({
            "id": nid, "tree": "hero", "name": name, "branch": branch,
            "tier": tier, "pos": polar(HERO_CENTER, radius, angle),
            "requires": requires, "max_rank": max_rank, "cost": cost,
            "cost_step": 0, "currency": "hero_points", "icon": branch,
            "desc": desc, "effects": effects or {},
            "effects_per_rank": effects_per_rank or {}, "grants": grants or [],
            "implemented": True,
        })

    add("hero_root", "守晶者之心", "root", 0, [], 1, 0,
        "英雄天賦起點", angle=0, radius=0)
    nodes[0]["pos"] = list(HERO_CENTER)

    # Four attributes: 4 chains, 3 ranks each
    attrs = [
        ("stat_str", "力量", "每級基礎傷害 +2%", {"hero_damage_pct": 0.02}, -135),
        ("stat_agi", "敏捷", "每級攻速 +1.5%、移速 +1%",
         {"hero_fire_rate_pct": 0.015, "hero_speed_pct": 0.01}, -45),
        ("stat_vit", "體質", "每級生命 +8", {"hero_hp_flat": 8.0}, 45),
        ("stat_spi", "精神", "每級冷卻 -1%、吸血 +0.3%",
         {"cooldown_pct": -0.01, "lifesteal_pct": 0.003}, 135),
    ]
    for nid, name, desc, eff, ang in attrs:
        prev = "hero_root"
        for rank in range(1, 4):
            cur = "%s_%d" % (nid, rank)
            add(cur, "%s %d" % (name, rank), "stat", rank, [prev], 1, 1,
                desc, effects=eff, angle=ang, radius=165 + rank * 82)
            prev = cur

    # 3 actives: 5 ranks each
    acts = [
        ("act_charge", "衝鋒", "向前衝撞，撞飛並傷害路徑敵人",
         {"charge_damage_pct": 0.20}, -165),
        ("act_warcry", "戰吼", "嘲諷周圍敵人並短時減傷",
         {"warcry_duration_pct": 0.10, "hero_damage_taken_pct": -0.02}, -90),
        ("act_whirl", "旋風斬", "原地旋轉持續範圍傷害",
         {"whirl_damage_pct": 0.18}, -15),
    ]
    for nid, name, desc, eff, ang in acts:
        prev = "hero_root"
        for rank in range(1, 6):
            cur = "%s_%d" % (nid, rank)
            add(cur, "%s %d" % (name, rank), "act", rank, [prev], 1,
                1 if rank <= 2 else 2, desc, effects=eff,
                grants=["hero_act_" + nid.split("_")[1]] if rank == 1 else [],
                angle=ang, radius=155 + rank * 62)

    # 7 passives: 3 ranks each
    passives = [
        ("pass_crit", "致命", "暴擊率 +5% / 級", {"crit_chance_pct": 0.05}, 30),
        ("pass_pen", "破甲", "無視 15% 護甲 / 級", {"armor_pen_pct": 0.15}, 60),
        ("pass_iron", "鋼鐵意志", "受到傷害 -5% / 級", {"hero_damage_taken_pct": -0.05}, 90),
        ("pass_blood", "嗜血", "擊殺回復生命 +2% / 級", {"lifesteal_pct": 0.02}, 120),
        ("pass_swift", "疾行", "移動速度 +6% / 級", {"hero_speed_pct": 0.06}, 150),
        ("pass_fury", "戰意", "攻擊速度 +8% / 級", {"hero_fire_rate_pct": 0.08}, 180),
        ("pass_loot", "尋寶", "金幣與裝備掉落 +10% / 級",
         {"gold_drop_pct": 0.10, "equipment_drop_pct": 0.10}, 210),
    ]
    for nid, name, desc, eff, ang in passives:
        prev = "hero_root"
        for rank in range(1, 4):
            cur = "%s_%d" % (nid, rank)
            add(cur, "%s %d" % (name, rank), "pass", rank, [prev], 1,
                1 if rank == 1 else 2, desc, effects=eff,
                angle=ang, radius=160 + rank * 84)

    # 9 capstone qualitative nodes
    caps = [
        ("mast_chain", "連斬回響", "近戰第三段附加範圍斬擊", ["act_charge_3"], -140),
        ("mast_execute", "斬殺", "對低於 20% 生命敵人傷害 ×2", ["pass_crit_2"], -118),
        ("mast_parry", "格擋反震", "受擊時機率反彈傷害", ["pass_iron_2"], -96),
        ("mast_dash", "衝鋒二段", "衝鋒可連續施放兩次", ["mast_chain"], -140),
        ("mast_taunt", "戰吼聚怪", "戰吼將周圍敵人拉近", ["act_warcry_3"], -74),
        ("mast_storm", "旋風吸附", "旋風斬持續將敵人捲入中心", ["act_whirl_3"], -52),
        ("mast_guard", "守晶護佑", "靠近水晶時英雄與水晶同時減傷", ["pass_iron_3"], 96),
        ("mast_relic", "遺物共鳴", "裝備套裝效果額外 +1 件生效", ["pass_loot_2"], 210),
        ("mast_mastery", "熟練極意", "全屬性 +5%、所有天賦效果 +10%", ["mast_dash", "mast_storm"], -96),
    ]
    for idx, (nid, name, desc, reqs, ang) in enumerate(caps):
        radius = 620.0 + (idx % 3) * 48.0
        add(nid, name, "mast", 6, reqs, 1, 3 if idx < 8 else 5, desc,
            grants=["hero_" + nid], angle=ang, radius=radius)

    relax(nodes, HERO_CENTER, 48.0, HERO_CANVAS, 140)
    return nodes


# -------------------------------------------------------------- validation
def validate(nodes: list[dict], canvas: tuple[float, float], center: tuple[float, float]) -> None:
    ids = [n["id"] for n in nodes]
    assert len(ids) == len(set(ids)), "duplicate id detected"
    id_set = set(ids)
    for n in nodes:
        assert len(n["pos"]) == 2, n["id"]
        assert 0 <= n["pos"][0] <= canvas[0] and 0 <= n["pos"][1] <= canvas[1], n["id"]
        assert n["max_rank"] >= 1 and n["cost"] >= 0, n["id"]
        for req in n["requires"]:
            assert req in id_set, "%s requires missing %s" % (n["id"], req)
    # DAG check
    dep = {n["id"]: list(n["requires"]) for n in nodes}
    state = {}
    def dfs(nid):
        if state.get(nid) == 1:
            raise AssertionError("cycle at " + nid)
        if state.get(nid) == 2:
            return
        state[nid] = 1
        for r in dep[nid]:
            dfs(r)
        state[nid] = 2
    for nid in dep:
        dfs(nid)
    # Collision check
    for i, a in enumerate(nodes):
        for b in nodes[i + 1:]:
            d = math.hypot(a["pos"][0] - b["pos"][0], a["pos"][1] - b["pos"][1])
            assert d >= 44.0, "overlap: %s / %s (%.1f)" % (a["id"], b["id"], d)


def main() -> None:
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    legacy = parse_legacy_nodes(SOURCE_GD.read_text(encoding="utf-8"))
    assert len(legacy) >= 140, "legacy parse failed: %d nodes" % len(legacy)

    crystal = build_crystal(legacy)
    hero = build_hero()
    validate(crystal, CRYSTAL_CANVAS, CRYSTAL_CENTER)
    validate(hero, HERO_CANVAS, HERO_CENTER)

    legacy_ids = {n["id"] for n in legacy if n["id"] != "root"}
    crystal_ids = {n["id"] for n in crystal}
    assert legacy_ids <= crystal_ids, "missing legacy ids: %s" % (legacy_ids - crystal_ids)
    for src in legacy:
        dst = next(n for n in crystal if n["id"] == src["id"])
        assert dst["cost"] == src["cost"] and dst["requires"] == src["requires"]
        assert dst["effects"] == src["effects"] and dst["grants"] == src["grants"]

    index = {
        "version": 1,
        "trees": [
            {"id": "hero", "name": "英雄星盤", "file": "res://data/talents/hero.json",
             "currency": "hero_points", "center": list(HERO_CENTER),
             "canvas": list(HERO_CANVAS), "branches": BRANCH_COLORS},
            {"id": "crystal", "name": "水晶星盤", "file": "res://data/talents/crystal.json",
             "currency": "essence", "center": list(CRYSTAL_CENTER),
             "canvas": list(CRYSTAL_CANVAS), "branches": BRANCH_COLORS},
        ],
        "branch_colors": BRANCH_COLORS,
    }
    (OUT_DIR / "index.json").write_text(
        json.dumps(index, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    (OUT_DIR / "crystal.json").write_text(
        json.dumps({"tree": "crystal", "nodes": crystal}, ensure_ascii=False, indent=2) + "\n",
        encoding="utf-8")
    (OUT_DIR / "hero.json").write_text(
        json.dumps({"tree": "hero", "nodes": hero}, ensure_ascii=False, indent=2) + "\n",
        encoding="utf-8")
    print("OK: crystal=%d nodes (legacy=%d + incremental=%d), hero=%d nodes" % (
        len(crystal), len(legacy), len(crystal) - len(legacy), len(hero)))


if __name__ == "__main__":
    main()
