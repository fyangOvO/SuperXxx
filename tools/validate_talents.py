#!/usr/bin/env python3
"""Validate dual talent-tree JSON data and GDScript static consistency.

Rerun:  python tools/validate_talents.py
"""
from __future__ import annotations

import json
import math
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DATA = ROOT / "data" / "talents"
SCRIPTS = ROOT / "scripts"

REQUIRED_FIELDS = {
    "id", "tree", "name", "branch", "tier", "pos", "requires",
    "max_rank", "cost", "cost_step", "currency", "icon", "desc",
    "effects", "effects_per_rank", "grants", "implemented",
}


def check_json():
    index = json.loads((DATA / "index.json").read_text(encoding="utf-8"))
    assert index["version"] == 1
    assert [t["id"] for t in index["trees"]] == ["hero", "crystal"]
    per_tree = {}
    for entry in index["trees"]:
        path = ROOT / entry["file"].replace("res://", "")
        doc = json.loads(path.read_text(encoding="utf-8"))
        assert doc["tree"] == entry["id"]
        nodes = doc["nodes"]
        ids = [n["id"] for n in nodes]
        assert len(ids) == len(set(ids)), "duplicate id in " + entry["id"]
        id_set = set(ids)
        for n in nodes:
            assert REQUIRED_FIELDS <= set(n.keys()), (entry["id"], n["id"], REQUIRED_FIELDS - set(n.keys()))
            assert n["tree"] == entry["id"]
            assert n["currency"] == entry["currency"]
            assert len(n["pos"]) == 2
            assert 0 <= n["pos"][0] <= entry["canvas"][0]
            assert 0 <= n["pos"][1] <= entry["canvas"][1]
            assert n["max_rank"] >= 1 and n["cost"] >= 0 and n["cost_step"] >= 0
            for r in n["requires"]:
                assert r in id_set, "%s requires missing %s" % (n["id"], r)
            for eff in (n["effects"], n["effects_per_rank"]):
                assert all(isinstance(v, (int, float)) for v in eff.values())
        # DAG
        dep = {n["id"]: n["requires"] for n in nodes}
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
        # min spacing
        min_d = min(
            math.hypot(a["pos"][0] - b["pos"][0], a["pos"][1] - b["pos"][1])
            for i, a in enumerate(nodes) for b in nodes[i + 1:]
        )
        assert min_d >= 44.0, "too close in %s: %.1f" % (entry["id"], min_d)
        per_tree[entry["id"]] = nodes

    # legacy coverage
    legacy = (SCRIPTS / "crystal_tree.gd").read_text(encoding="utf-8")
    legacy_ids = set(re.findall(r'^\t\t"id":\s*"([^"]+)"', legacy, re.M))
    crystal_ids = {n["id"] for n in per_tree["crystal"]}
    assert legacy_ids <= crystal_ids, "missing legacy ids"
    incr = [n for n in per_tree["crystal"] if n["branch"] == "incr"]
    assert len(incr) == 30 and all(n["max_rank"] >= 2 and n["effects_per_rank"] for n in incr)
    assert sum(1 for n in incr if n["max_rank"] == 5) == 29
    return index, per_tree


def collect_api():
    api = {}
    for path in SCRIPTS.glob("*.gd"):
        text = path.read_text(encoding="utf-8")
        cls = re.search(r"^class_name\s+(\w+)", text, re.M)
        funcs = set(re.findall(r"^\s*(?:static\s+)?func\s+(\w+)\s*\(", text, re.M))
        if cls:
            funcs.add("new")
            api[cls.group(1)] = funcs
    return api


def check_gdscript(api):
    files = ["talent_tree.gd", "talent_panel.gd", "meta.gd", "cover_screen.gd",
             "cover_info_panel.gd", "main.gd"]
    for name in files:
        text = (SCRIPTS / name).read_text(encoding="utf-8")
        # stripped code (remove comments and quoted strings, keep newlines)
        stripped = []
        for line in text.splitlines():
            out = []
            in_str = False
            i = 0
            while i < len(line):
                ch = line[i]
                if ch == '"' and (i == 0 or line[i - 1] != "\\"):
                    in_str = not in_str
                elif not in_str and ch == "#":
                    break
                elif not in_str:
                    out.append(ch)
                i += 1
            stripped.append("".join(out))
        code = "\n".join(stripped)
        pairs = {"(": ")", "[": "]", "{": "}"}
        stack = []
        for ch in code:
            if ch in pairs:
                stack.append(pairs[ch])
            elif ch in pairs.values():
                assert stack and stack[-1] == ch, "%s unbalanced %s" % (name, ch)
                stack.pop()
        assert not stack, "%s unclosed %s" % (name, stack)
        for cls, funcs in api.items():
            for call in re.findall(r"\b%s\.(\w+)\s*\(" % cls, code):
                assert call in funcs, "%s calls unknown %s.%s" % (name, cls, call)
    return api


def main():
    index, per_tree = check_json()
    api = collect_api()
    check_gdscript(api)
    print("OK: hero=%d, crystal=%d (incr=%d), GDScript=%d files checked" % (
        len(per_tree["hero"]), len(per_tree["crystal"]),
        sum(1 for n in per_tree["crystal"] if n["branch"] == "incr"), 6))
    print("OK: class APIs:", ", ".join(sorted(api.keys())))


if __name__ == "__main__":
    main()
