#!/usr/bin/env python3
"""彙總難度曲線三檔量測，核對 enemy.gd 數值並產出 JSON 與 SVG 曲線圖。"""
import json
import os
import re

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DESIGN = os.path.join(ROOT, "design")
KINDS = ["wolf", "boar", "bison", "swarm", "spider", "centipede", "flower", "vine", "boss"]

# 與 difficulty_curve_probe.gd BASE_STATS 對齊的 [hp, damage, xp]
PROBE_STATS = {
    "wolf": [50.0, 9.0, 10.0], "boar": [120.0, 14.0, 16.0],
    "bison": [380.0, 26.0, 40.0], "swarm": [16.0, 4.0, 4.0],
    "spider": [85.0, 8.0, 14.0], "centipede": [140.0, 11.0, 12.0],
    "flower": [150.0, 14.0, 12.0], "vine": [130.0, 7.0, 10.0],
    "boss": [1400.0, 45.0, 150.0],
}


def check_enemy_stats():
    text = open(os.path.join(ROOT, "scripts", "enemy.gd"), encoding="utf-8").read()
    seg = text[text.index("func setup(enemy_kind: int, hp_mult: float)"):text.index("func _stats(")]
    mismatches = []
    for i, kind in enumerate(KINDS):
        m = re.search(r"\t\t%s:\s*\n\t\t\t_stats\(([^)]+)\)" % kind.upper(), seg)
        if not m:
            mismatches.append((kind, "missing"))
            continue
        nums = [float(x.strip()) for x in m.group(1).split(",")]
        expected = [nums[0], nums[2], nums[5]]
        if expected != PROBE_STATS[kind]:
            mismatches.append((kind, expected, PROBE_STATS[kind]))
    return mismatches


def load_mode(mode):
    path = os.path.join(DESIGN, "difficulty-curve-%s.json" % mode)
    if not os.path.exists(path):
        return None
    return json.load(open(path, encoding="utf-8"))


def main():
    mismatches = check_enemy_stats()
    modes = {m: load_mode(m) for m in ("passive", "active", "assisted")}
    modes = {k: v for k, v in modes.items() if v}
    theory = modes["assisted"]["theory_waves"] if "assisted" in modes else modes[list(modes)[0]]["theory_waves"]

    merged = {
        "enemy_stat_sync": len(mismatches) == 0,
        "enemy_stat_mismatches": mismatches,
        "theory_waves": theory,
        "modes": {k: {"summary": v["summary"], "measured_waves": v["measured_waves"],
                      "ok": v["ok"], "reason": v["reason"], "frames": v["frames"],
                      "game_seconds": v["game_seconds"]}
                  for k, v in modes.items()},
    }
    out_json = os.path.join(DESIGN, "difficulty-curve.json")
    with open(out_json, "w", encoding="utf-8") as f:
        json.dump(merged, f, ensure_ascii=False, indent=2)

    print("enemy_stat_sync:", len(mismatches) == 0, mismatches)
    for k, v in modes.items():
        s = v["summary"]
        print("MODE %-8s waves=%2d collapse=R%dW%02d victory=%s crystal=%.1f%% hero=%.1f%% reason=%s" % (
            k, s["waves_started"], s["collapse_run"], s["collapse_wave"], s["victory"],
            s["final_crystal_hp_pct"], s["final_hero_hp_pct"], v["reason"]))
    print("THEORY first:", theory[0]["hp_total"], "last:", theory[-1]["hp_total"],
          "ratio:", round(theory[-1]["hp_total"] / theory[0]["hp_total"], 1))

    draw_svg(theory, modes, os.path.join(DESIGN, "difficulty-curve.svg"))


def draw_svg(theory, modes, path):
    w, h = 1160, 520
    left, right, top, bottom = 68, 58, 56, 78
    pw, ph = w - left - right, h - top - bottom
    n = len(theory)
    max_hp = max(t["hp_total"] for t in theory)
    x = lambda i: left + pw * i / max(1, n - 1)
    y_hp = lambda v: top + ph * (1.0 - v / max_hp)
    y_pct = lambda v: top + ph * (1.0 - v / 100.0)

    def esc(s):
        return str(s).replace("&", "&amp;").replace("<", "&lt;")

    out = [
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 %d %d" width="%d" height="%d">' % (w, h, w, h),
        '<rect width="%d" height="%d" fill="#141b24" rx="12"/>' % (w, h),
        '<text x="%d" y="28" fill="#e8eef5" font-size="17" font-weight="700">森林戰役 48 波難度曲線（理論總血量 + 實測水晶 HP%%）</text>' % left,
    ]
    # 局分隔與網格
    for ri in range(1, 4):
        bx = x(ri * 12 - 0.5)
        out.append('<line x1="%.1f" y1="%d" x2="%.1f" y2="%d" stroke="#3a4758" stroke-dasharray="4,4"/>' % (bx, top, bx, top + ph))
        out.append('<text x="%.1f" y="%d" fill="#8fa2b8" font-size="11" text-anchor="middle">第 %d 局起</text>' % (bx, top + ph + 32, ri + 1))
    for pct in (0, 25, 50, 75, 100):
        yy = y_pct(pct)
        out.append('<line x1="%d" y1="%.1f" x2="%d" y2="%.1f" stroke="#263241"/>' % (left, yy, left + pw, yy))
        out.append('<text x="%d" y="%.1f" fill="#8fa2b8" font-size="10" text-anchor="end">%d%%</text>' % (left - 8, yy + 3, pct))
    # 理論總血量面積＋折線
    pts = " ".join("%.1f,%.1f" % (x(i), y_hp(t["hp_total"])) for i, t in enumerate(theory))
    area = "%.1f,%.1f " % (x(0), top + ph) + pts + " %.1f,%.1f" % (x(n - 1), top + ph)
    out.append('<polygon points="%s" fill="#2d6cdf" fill-opacity="0.18"/>' % area)
    out.append('<polyline points="%s" fill="none" stroke="#5b9bff" stroke-width="2.2"/>' % pts)
    # 實測水晶 HP% 折線
    colors = {"passive": "#ff6b6b", "active": "#ffb454", "assisted": "#4cd6a0"}
    for mode, data in modes.items():
        mw = data["measured_waves"]
        if not mw:
            continue
        p = " ".join("%.1f,%.1f" % (x(r["seq"] - 1), y_pct(r["crystal_hp_pct_end"])) for r in mw)
        out.append('<polyline points="%s" fill="none" stroke="%s" stroke-width="2.6"/>' % (p, colors.get(mode, "#ffffff")))
        for r in mw:
            out.append('<circle cx="%.1f" cy="%.1f" r="2.6" fill="%s"/>' % (
                x(r["seq"] - 1), y_pct(r["crystal_hp_pct_end"]), colors.get(mode, "#ffffff")))
        s = data["summary"]
        if s["collapse_wave"] > 0:
            idx = (s["collapse_run"] - 1) * 12 + s["collapse_wave"] - 1
            cx, cy = x(min(idx, n - 1)), y_pct(0)
            out.append('<circle cx="%.1f" cy="%.1f" r="6" fill="none" stroke="%s" stroke-width="2"/>' % (cx, cy, colors.get(mode, "#ffffff")))
            out.append('<text x="%.1f" y="%.1f" fill="%s" font-size="11" text-anchor="middle">%s 崩盤 R%dW%02d</text>' % (
                cx, cy - 12, colors.get(mode, "#ffffff"), esc(mode), s["collapse_run"], s["collapse_wave"]))
    # 座標軸
    for i in range(0, n, 6):
        out.append('<text x="%.1f" y="%d" fill="#8fa2b8" font-size="10" text-anchor="middle">%d</text>' % (x(i), top + ph + 16, i + 1))
    out.append('<text x="%d" y="%d" fill="#8fa2b8" font-size="11" text-anchor="middle">波次序號（1..48）</text>' % (left + pw / 2, h - 16))
    out.append('<text x="%d" y="%d" fill="#5b9bff" font-size="11" transform="rotate(-90 %d %d)" text-anchor="middle">理論總血量（頂點 %.0f）</text>' % (
        18, top + ph / 2, 18, top + ph / 2, max_hp))
    # 圖例
    lx = left + 12
    legend = [("理論總血量", "#5b9bff")] + [("%s 水晶 HP%%" % m, colors.get(m, "#fff")) for m in ("passive", "active", "assisted") if m in modes]
    for label, color in legend:
        out.append('<rect x="%d" y="%d" width="12" height="4" fill="%s"/>' % (lx, top + 8, color))
        out.append('<text x="%d" y="%d" fill="#c8d4e3" font-size="11">%s</text>' % (lx + 16, top + 12, esc(label)))
        lx += 150
    out.append('</svg>')
    with open(path, "w", encoding="utf-8") as f:
        f.write("\n".join(out))
    print("SVG:", path)


if __name__ == "__main__":
    main()
