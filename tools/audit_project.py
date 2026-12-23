#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""离线审计 Crystal Survivors 工程：脚本/素材引用可达性、孤立文件、重复文件。

用法:
    python tools/audit_project.py
    python tools/audit_project.py --json tools/audit_report.json
零依赖，纯标准库。
"""
import json
import os
import re
import sys
import hashlib
from collections import defaultdict

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
RES_RE = re.compile(r"res://[^\s\"',)\]}]+")
DYNAMIC_HINTS = ("%", "+", ".format(")
SKIP_DIRS = {".godot", ".git", "preview", ".workbuddy", ".agents", ".creative-design",
             ".tmp_actions", ".tmp_art_review", "tools", "design", "pixel_chars", "assets"}


def p(rel):
    return os.path.join(ROOT, rel.replace("/", os.sep))


def read_text(path):
    try:
        with open(path, "r", encoding="utf-8", errors="ignore") as f:
            return f.read()
    except OSError:
        return ""


def normalize_res(m):
    """res://a/b/c 或 res://a/b/ -> 去掉尾部标点。"""
    return m.rstrip(".,;:)")


def main():
    as_json = sys.argv[sys.argv.index("--json") + 1] if "--json" in sys.argv else None

    project = read_text(p("project.godot"))
    autoloads = re.findall(r'^(\w+)="\*?(res://[^"]+)"', project, re.M)
    main_scene = re.search(r'run/main_scene="(res://[^"]+)"', project)

    entry = {"res://data/skills.json", "res://data/themes/index.json"}
    if main_scene:
        entry.add(main_scene.group(1))
    for _, path in autoloads:
        entry.add(path)
    for f in os.listdir(p("scenes")):
        if f.endswith(".tscn"):
            entry.add("res://scenes/" + f)

    files = []
    for base, dirs, names in os.walk(ROOT):
        dirs[:] = [d for d in dirs if d not in SKIP_DIRS]
        for n in names:
            if n.endswith((".gd", ".tscn", ".json", ".tres", ".godot")):
                rel = os.path.relpath(os.path.join(base, n), ROOT).replace(os.sep, "/")
                files.append(rel)
    files.sort()

    # 符号表：class_name -> res，autoload 名 -> res
    sym_to_res = defaultdict(set)
    for rel in files:
        if not rel.endswith(".gd"):
            continue
        m = re.search(r"^\s*class_name\s+(\w+)", read_text(p(rel)), re.M)
        if m:
            sym_to_res[m.group(1)].add("res://" + rel)
    for name, path in autoloads:
        sym_to_res[name].add(path)

    # 正向边
    forward = defaultdict(set)
    dynamic_lines = []
    for rel in files:
        text = read_text(p(rel))
        refs = {normalize_res(x) for x in RES_RE.findall(text)}
        for t in set(re.findall(r"[A-Za-z_]\w*", text)):
            refs |= sym_to_res.get(t, set())
        for line in text.splitlines():
            if "res://" in line and any(h in line for h in DYNAMIC_HINTS):
                dynamic_lines.append({"file": rel, "line": line.strip()[:200]})
                for m in RES_RE.findall(line):
                    head = m.rsplit("/", 1)[0] + "/"
                    refs.add(head)       # 目录级引用：整目录视为潜在使用
        forward["res://" + rel] = refs

    def expand_dir(d):
        out = []
        real = p(d[6:].rstrip("/"))
        if os.path.isdir(real):
            for base, dirs, names in os.walk(real):
                for n in names:
                    out.append("res://" + os.path.relpath(os.path.join(base, n), ROOT).replace(os.sep, "/"))
        return out

    reachable = set()
    stack = list(entry)
    while stack:
        cur = stack.pop()
        if cur in reachable:
            continue
        reachable.add(cur)
        if cur.endswith("/"):
            for r in expand_dir(cur):
                if r not in reachable:
                    stack.append(r)
            continue
        for nxt in forward.get(cur, ()):
            if nxt in reachable:
                continue
            if nxt.endswith("/") or os.path.exists(p(nxt[6:])) or os.path.exists(p(nxt[6:] + ".uid")):
                stack.append(nxt)

    all_scripts = sorted(f for f in files if f.startswith("scripts/") and f.endswith(".gd"))
    all_data = sorted(f for f in files if f.startswith("data/") and f.endswith(".json"))
    dead_scripts = [s for s in all_scripts if ("res://" + s) not in reachable]
    runtime_dead_data = [d for d in all_data if ("res://" + d) not in reachable]
    # 离线工具链（tools/ 下的生成/导出脚本）也会读写 data/，不能只按运行时可达判死
    tool_corpus = ""
    if os.path.isdir(p("tools")):
        for base, dirs, names in os.walk(p("tools")):
            for n in names:
                if n.endswith((".py", ".mjs", ".js", ".gd", ".json")):
                    tool_corpus += read_text(os.path.join(base, n)) + "\n"
    tool_only_data = [d for d in runtime_dead_data if os.path.basename(d) in tool_corpus]
    dead_data = [d for d in runtime_dead_data if d not in tool_only_data]

    # 资源清单
    real_assets = []
    for base, dirs, names in os.walk(p("assets")):
        dirs[:] = sorted(dirs)
        for n in names:
            if n.endswith(".import"):
                continue
            rel = os.path.relpath(os.path.join(base, n), ROOT).replace(os.sep, "/")
            real_assets.append(rel)
    real_assets.sort()

    # 目录级可达（保底：res://dir/ 出现在 forward 值里就算）
    dir_reach = {r for r in reachable if r.endswith("/")}
    # 也统计被 .import 引用的源文件（.import 里的 source_file 相对或绝对）
    def is_used(a):
        res = "res://" + a
        if res in reachable:
            return True
        parent = res.rsplit("/", 1)[0] + "/"
        return parent in dir_reach

    unused = [a for a in real_assets if not is_used(a)]

    by_hash = defaultdict(list)
    for a in real_assets:
        if os.path.getsize(p(a)) < 1024:
            continue
        h = hashlib.md5()
        with open(p(a), "rb") as f:
            for chunk in iter(lambda: f.read(1 << 20), b""):
                h.update(chunk)
        by_hash[h.hexdigest()].append(a)
    dups = [v for v in by_hash.values() if len(v) > 1]

    dir_stats = defaultdict(lambda: [0, 0])
    for a in real_assets:
        top = "/".join(a.split("/")[:2])
        sz = os.path.getsize(p(a))
        dir_stats[top][1] += sz
        if a not in unused:
            dir_stats[top][0] += sz

    report = {
        "entry": sorted(entry),
        "scripts_total": len(all_scripts),
        "dead_scripts": dead_scripts,
        "data_total": len(all_data),
        "dead_data": dead_data,
        "tool_only_data": tool_only_data,
        "assets_total": len(real_assets),
        "unused_assets": unused,
        "unused_bytes": sum(os.path.getsize(p(a)) for a in unused),
        "duplicate_groups": dups,
        "dynamic_lines": dynamic_lines,
        "dir_usage": dict(dir_stats),
    }

    print("=== 审计摘要 ===")
    print(f"脚本 {len(all_scripts)}，孤立 {len(dead_scripts)}: {dead_scripts}")
    print(f"数据 {len(all_data)}，孤立 {len(dead_data)}: {dead_data}")
    print(f"数据仅被 tools/ 离线工具链引用（保留）: {tool_only_data}")
    print(f"素材 {len(real_assets)}，未命中 {len(unused)} ({report['unused_bytes']/1048576:.1f} MB)")
    print("重复组", len(dups))
    print()
    for k, (u, t) in sorted(dir_stats.items(), key=lambda kv: -kv[1][1]):
        print(f"  {k:26s} 用 {u/1048576:6.1f} / 总 {t/1048576:6.1f} MB")
    print("\n未命中素材 Top30:")
    for a in sorted(unused, key=lambda x: -os.path.getsize(p(x)))[:30]:
        print(f"  {os.path.getsize(p(a))/1024:8.1f} KB  {a}")
    if as_json:
        with open(as_json, "w", encoding="utf-8") as f:
            json.dump(report, f, ensure_ascii=False, indent=1)
        print("json ->", as_json)


if __name__ == "__main__":
    main()
