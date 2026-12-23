#!/usr/bin/env python3
"""將 profiler-report.json 轉成易讀摘要與 wall/draw 曲線圖。"""
import json
import os

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DESIGN = os.path.join(ROOT, "design")


def main():
    src = os.path.join(DESIGN, "profiler-report.json")
    d = json.load(open(src, encoding="utf-8"))
    stages = d.get("stages", [])
    print("display=%s viewport=%s renderer=%s godot=%s errors=%d" % (
        d["display_server"], d["viewport"], d["renderer"], d["godot_version"], len(d["script_errors"])))
    print("| stage | enemies | nodes | engine_fps p50 | wall p50 | wall p95 | wall max | process p95 | physics p95 | draws p50 | vram MB |")
    print("|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|")
    for s in stages:
        print("| %s | %d | %d | %.1f | %.2f | %.2f | %.2f | %.2f | %.2f | %.0f | %.1f |" % (
            s["stage"], s["enemies"], s["node_count"], s["engine_fps"]["p50"],
            s["wall_ms"]["p50"], s["wall_ms"]["p95"], s["wall_ms"]["max"],
            s["process_ms"]["p95"], s["physics_ms"]["p95"], s["draw_calls"]["p50"],
            s["video_mem_mb"]["p50"]))
    draw_svg(stages, os.path.join(DESIGN, "profiler-curve.svg"))


def draw_svg(stages, path):
    if not stages:
        return
    w, h = 1160, 460
    left, right, top, bottom = 74, 74, 60, 74
    pw, ph = w - left - right, h - top - bottom
    n = len(stages)
    max_ms = max(s["wall_ms"]["p95"] for s in stages) * 1.15
    max_dc = max(s["draw_calls"]["p50"] for s in stages) * 1.15 or 1.0
    x = lambda i: left + pw * i / max(1, n - 1)
    y_ms = lambda v: top + ph * (1.0 - v / max_ms)
    y_dc = lambda v: top + ph * (1.0 - v / max_dc)

    out = [
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 %d %d" width="%d" height="%d">' % (w, h, w, h),
        '<rect width="%d" height="%d" fill="#141b24" rx="12"/>' % (w, h),
        '<text x="%d" y="28" fill="#e8eef5" font-size="17" font-weight="700">Godot Performance 量測：高波次成本（離屏 1600×900 / gl_compatibility）</text>' % left,
    ]
    for pct in (0, 25, 50, 75, 100):
        yy = top + ph * (1.0 - pct / 100.0)
        out.append('<line x1="%d" y1="%.1f" x2="%d" y2="%.1f" stroke="#263241"/>' % (left, yy, left + pw, yy))
        out.append('<text x="%d" y="%.1f" fill="#8fa2b8" font-size="10" text-anchor="end">%.1f ms</text>' % (
            left - 8, yy + 3, max_ms * pct / 100.0))
        out.append('<text x="%d" y="%.1f" fill="#8fa2b8" font-size="10" text-anchor="start">%.0f</text>' % (
            left + pw + 8, yy + 3, max_dc * pct / 100.0))
    for key, color, label in (("p50", "#4cd6a0", "wall p50"), ("p95", "#ffb454", "wall p95"), ("max", "#ff6b6b", "wall max")):
        pts = " ".join("%.1f,%.1f" % (x(i), y_ms(s["wall_ms"][key])) for i, s in enumerate(stages))
        out.append('<polyline points="%s" fill="none" stroke="%s" stroke-width="2.4"/>' % (pts, color))
        for i, s in enumerate(stages):
            out.append('<circle cx="%.1f" cy="%.1f" r="3.5" fill="%s"/>' % (x(i), y_ms(s["wall_ms"][key]), color))
    dc = " ".join("%.1f,%.1f" % (x(i), y_dc(s["draw_calls"]["p50"])) for i, s in enumerate(stages))
    out.append('<polyline points="%s" fill="none" stroke="#5b9bff" stroke-width="2" stroke-dasharray="6,4"/>' % dc)
    for i, s in enumerate(stages):
        out.append('<text x="%.1f" y="%d" fill="#c8d4e3" font-size="11" text-anchor="middle">%s</text>' % (
            x(i), top + ph + 18, s["stage"].replace("_enemies", "").replace("real_", "")))
        out.append('<text x="%.1f" y="%d" fill="#8fa2b8" font-size="10" text-anchor="middle">n=%d</text>' % (
            x(i), top + ph + 33, s["enemies"]))
    lx = left + 12
    for label, color in (("wall p50", "#4cd6a0"), ("wall p95", "#ffb454"), ("wall max", "#ff6b6b"), ("draw calls p50", "#5b9bff")):
        out.append('<rect x="%d" y="%d" width="12" height="4" fill="%s"/>' % (lx, top + 8, color))
        out.append('<text x="%d" y="%d" fill="#c8d4e3" font-size="11">%s</text>' % (lx + 16, top + 12, label))
        lx += 155
    out.append('<text x="%d" y="%d" fill="#8fa2b8" font-size="11" transform="rotate(-90 %d %d)" text-anchor="middle">幀時 (ms)</text>' % (
        20, top + ph / 2, 20, top + ph / 2))
    out.append('<text x="%d" y="%d" fill="#8fa2b8" font-size="11" transform="rotate(90 %d %d)" text-anchor="middle">Draw Calls</text>' % (
        w - 20, top + ph / 2, w - 20, top + ph / 2))
    out.append('</svg>')
    with open(path, "w", encoding="utf-8") as f:
        f.write("\n".join(out))
    print("SVG:", path)


if __name__ == "__main__":
    main()
