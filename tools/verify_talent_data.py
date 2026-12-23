#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""节点数据验证器（P1）：校验水晶树 / 双星盘节点表的完整性。

校验项：
  1. 节点 ID 唯一
  2. requires 指向存在的节点
  3. 前置链无环
  4. effects 键名合法（_flat / _pct 后缀 + 基础键在 Base 数值键或已知键内）
  5. grants 为非空字符串，且列出「无任何脚本读取」的 grants / effects（警告）
  6. cost / max_rank 为数字，max_rank >= 1（有该字段时）

用法：
  python tools/verify_talent_data.py                 # 当前工作区
  python tools/verify_talent_data.py --root <dir>    # 指定工作区（如 Codex worktree）
  python tools/verify_talent_data.py --json out.json
不可验证项会明确列出，不当作通过。
"""
import ast
import json
import os
import re
import sys

KNOWN_EXTRA_KEYS = {
    # 不在 Balance.BASE 里、但公式会读取的键（见 balance.gd / hero.gd / criterion 等）
    "crit_chance", "crit_damage", "element_damage", "cooldown", "hero_armor",
    "hero_heal", "lifesteal", "talent_scale", "gold_gain", "essence_gain",
    "hero_hp_regen", "crystal_hp_regen", "tower_range", "aura_heal", "aura_radius",
}


def read(p):
    with open(p, "r", encoding="utf-8", errors="ignore") as f:
        return f.read()


def parse_crystal_tree(path):
    """把 scripts/crystal_tree.gd 的 const NODES 数组解析成 Python 对象。"""
    text = read(path)
    m = re.search(r"const\s+NODES\s*:=\s*\[", text)
    if not m:
        return None
    start = m.end() - 1
    depth = 0
    end = -1
    in_str = False
    quote = ""
    i = start
    while i < len(text):
        ch = text[i]
        if in_str:
            if ch == "\\":
                i += 2
                continue
            if ch == quote:
                in_str = False
        elif ch in "\"'":
            in_str = True
            quote = ch
        elif ch == "#":
            j = text.find("\n", i)
            i = len(text) if j == -1 else j
            continue
        elif ch in "[{":
            depth += 1
        elif ch in "]}":
            depth -= 1
            if depth == 0:
                end = i + 1
                break
        i += 1
    if end == -1:
        return None
    literal = text[start:end]
    literal = re.sub(r"\btrue\b", "True", literal)
    literal = re.sub(r"\bfalse\b", "False", literal)
    literal = re.sub(r"\bnull\b", "None", literal)
    try:
        return ast.literal_eval(literal)
    except Exception as e:  # noqa
        print(f"[WARN] 无法解析 {path}: {e}")
        return None


def parse_balance_keys(script_dir):
    base = read(os.path.join(script_dir, "balance.gd"))
    m = re.search(r"const\s+BASE\s*:=\s*\{(.*?)\n\}", base, re.S)
    keys = set(re.findall(r'"([a-z0-9_]+)"\s*:', m.group(1))) if m else set()
    keys |= KNOWN_EXTRA_KEYS
    return keys


def parse_effect_label_keys(script_dir):
    tt = read(os.path.join(script_dir, "talent_tree.gd"))
    m = re.search(r"const\s+EFFECT_META\s*:=\s*\{(.*?)\n\}", tt, re.S)
    return set(re.findall(r'"([a-z0-9_]+)"\s*:', m.group(1))) if m else set()


def parse_talent_json(path):
    """data/talents/*.json：支持 {nodes:[...]} 或直接数组。"""
    d = json.loads(read(path))
    if isinstance(d, dict):
        return d.get("nodes", [])
    return d


def collect_nodes(root):
    """返回 [(来源名, 节点数组, 字段口径)]。"""
    out = []
    sc = os.path.join(root, "scripts")
    ct = parse_crystal_tree(os.path.join(sc, "crystal_tree.gd"))
    if ct is not None:
        out.append(("scripts/crystal_tree.gd: NODES（旧水晶树 / Codex 基准）", ct, "crystal"))
    tdir = os.path.join(root, "data", "talents")
    if os.path.isdir(tdir):
        for name in sorted(os.listdir(tdir)):
            if name.endswith(".json") and name not in ("index.json",) and not name.endswith("_layout.json"):
                nodes = parse_talent_json(os.path.join(tdir, name))
                if isinstance(nodes, list) and nodes and isinstance(nodes[0], dict):
                    out.append((f"data/talents/{name}", nodes, "talent"))
    return out


def read_balance_base_keys(script_dir):
    """只取 Balance.BASE（数值层定义的键），与技能/天赋标签表分开统计。"""
    base = read(os.path.join(script_dir, "balance.gd"))
    m = re.search(r"const\s+BASE\s*:=\s*\{(.*?)\n\}", base, re.S)
    return set(re.findall(r'"([a-z0-9_]+)"\s*:', m.group(1))) if m else set()


def script_corpus(root):
    """脚本语料；节点数据文件本身不算「消费点」。"""
    corpus = ""
    for base, dirs, names in os.walk(root):
        dirs[:] = [d for d in dirs if d not in (".git", ".godot", "tools", "design", "assets", "_archive")]
        for n in names:
            if not n.endswith((".gd", ".tscn")):
                continue
            if n in ("crystal_tree.gd", "talent_tree.gd"):
                continue
            corpus += read(os.path.join(base, n)) + "\n"
    return corpus


def check_table(label, nodes, balance_keys, corpus, talent_mode):
    res = {"label": label, "count": len(nodes), "errors": [], "warnings": [], "stats": {}}
    ids = {}
    for i, n in enumerate(nodes):
        if not isinstance(n, dict):
            res["errors"].append(f"[{i}] 节点不是字典")
            continue
        nid = n.get("id")
        if not nid or not isinstance(nid, str):
            res["errors"].append(f"[{i}] 缺少 id")
            continue
        if nid in ids:
            res["errors"].append(f"重复 id: {nid}（第 {ids[nid]+1} 与第 {i+1} 项）")
        ids[nid] = i
    # requires / 环
    for n in nodes:
        if not isinstance(n, dict):
            continue
        nid = n.get("id", "?")
        req = n.get("requires", "")
        if talent_mode:
            reqs = n.get("requires", [])
            if isinstance(reqs, str):
                reqs = [reqs] if reqs else []
            for r in reqs:
                if r and r not in ids:
                    res["errors"].append(f"{nid}: requires 指向不存在的节点 {r}")
        else:
            if req and req not in ids:
                res["errors"].append(f"{nid}: requires 指向不存在的节点 {req}")

    def parents(nid):
        n = nodes[ids[nid]]
        req = n.get("requires", "")
        if talent_mode:
            reqs = n.get("requires", [])
            return [r for r in (reqs if isinstance(reqs, list) else [reqs]) if r]
        return [req] if req else []

    state = {}

    def walk(nid, path):
        if state.get(nid) == 1:
            res["errors"].append("前置循环: " + " -> ".join(path + [nid]))
            return True
        if state.get(nid) == 2:
            return False
        state[nid] = 1
        for p in parents(nid):
            if p in ids and walk(p, path + [nid]):
                return True
        state[nid] = 2
        return False

    for nid in ids:
        walk(nid, [])

    # effects / grants
    used_keys = set()
    used_grants = set()
    all_effects = set()
    all_grants = set()
    for n in nodes:
        if not isinstance(n, dict):
            continue
        nid = n.get("id", "?")
        eff = n.get("effects", {}) or {}
        if not isinstance(eff, dict):
            res["errors"].append(f"{nid}: effects 不是字典")
            continue
        for k, v in eff.items():
            all_effects.add(k)
            if not isinstance(k, str) or not (k.endswith("_flat") or k.endswith("_pct")):
                res["errors"].append(f"{nid}: effects 键 `{k}` 未带 _flat/_pct 后缀")
            base_key = re.sub(r"_(flat|pct)$", "", str(k))
            consumed = bool(re.search(r"\b" + re.escape(base_key) + r"\b", corpus))
            # 消费判定优先：base key 若在脚本语料（含 hero.gd 等直接读取点）出现即视为已知；
            # 只有既不在 Balance/标签白名单、也无任何脚本消费时才报错。
            if not consumed and base_key not in balance_keys:
                res["errors"].append(f"{nid}: effects 键 `{k}` 的基础键 `{base_key}` 既不在 Balance 已知键内，也未被任何脚本读取")
            if not isinstance(v, (int, float)):
                res["errors"].append(f"{nid}: effects[{k}] 值不是数字（{v!r}）")
            if consumed:
                used_keys.add(k)
        grants = n.get("grants", []) or []
        if not isinstance(grants, list):
            res["errors"].append(f"{nid}: grants 不是数组")
            continue
        for g in grants:
            all_grants.add(g)
            if not isinstance(g, str) or not g:
                res["errors"].append(f"{nid}: grants 含非法值 {g!r}")
            elif re.search(r"\b" + re.escape(g) + r"\b", corpus):
                used_grants.add(g)
        # cost / max_rank
        if "cost" in n and not isinstance(n["cost"], (int, float)):
            res["errors"].append(f"{nid}: cost 不是数字")
        if talent_mode and "max_rank" in n and (not isinstance(n["max_rank"], int) or n["max_rank"] < 1):
            res["errors"].append(f"{nid}: max_rank 非法 ({n['max_rank']!r})")
        if "cost_per_rank" in n and not isinstance(n["cost_per_rank"], (int, float)):
            res["errors"].append(f"{nid}: cost_per_rank 不是数字")

    res["stats"] = {
        "roots": len([n for n in nodes if isinstance(n, dict) and not n.get("requires")]),
        "effect_keys": sorted(all_effects),
        "unread_effect_keys": sorted(all_effects - used_keys),
        "grants_total": len(all_grants),
        "unread_grants": sorted(all_grants - used_grants),
    }
    if res["stats"]["unread_effect_keys"]:
        res["warnings"].append("未被脚本引用的 effects 键: " + ", ".join(res["stats"]["unread_effect_keys"]))
    if res["stats"]["unread_grants"]:
        res["warnings"].append("未被脚本引用的 grants: " + ", ".join(res["stats"]["unread_grants"]))
    return res


def main():
    args = sys.argv[1:]
    root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    if "--root" in args:
        root = args[args.index("--root") + 1]
    out_json = args[args.index("--json") + 1] if "--json" in args else None

    base_keys = read_balance_base_keys(os.path.join(root, "scripts"))
    label_keys = parse_effect_label_keys(os.path.join(root, "scripts"))
    all_known = set()
    for k in (base_keys | label_keys | KNOWN_EXTRA_KEYS):
        all_known.add(k)
    balance_keys = all_known
    corpus = script_corpus(root)
    tables = collect_nodes(root)
    print(f"工作区: {root}")
    print(f"Balance 已知键 {len(balance_keys)} 个；发现节点表 {len(tables)} 张")
    print()
    report = []
    total_err = 0
    for label, nodes, mode in tables:
        r = check_table(label, nodes, balance_keys, corpus, mode == "talent")
        report.append(r)
        total_err += len(r["errors"])
        print(f"== {label} ==  节点 {r['count']}  根节点 {r['stats'].get('roots', '?')}")
        print(f"   错误 {len(r['errors'])} / 警告 {len(r['warnings'])}")
        for e in r["errors"][:20]:
            print("   [ERR]", e)
        if len(r["errors"]) > 20:
            print(f"   ... 其余 {len(r['errors'])-20} 条见 json")
        for w in r["warnings"]:
            print("   [WARN]", w[:300])
        print()
    if out_json:
        with open(out_json, "w", encoding="utf-8") as f:
            json.dump(report, f, ensure_ascii=False, indent=1)
        print("json ->", out_json)
    print("RESULT:", "PASS" if total_err == 0 else f"FAIL ({total_err} errors)")


if __name__ == "__main__":
    main()
