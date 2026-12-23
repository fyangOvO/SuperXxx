# -*- coding: utf-8 -*-
"""从 spec-card-hero-wave-actions.md 拼装 attack_wave 8 向生成提示词。
改规格卡后重跑即可同步；不臆造内容，只做段落提取 + 方向占位符替换。"""
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SPEC = ROOT / "design" / "spec-card-hero-wave-actions.md"
OUT = ROOT / "design" / "prompts-hero-attack-wave.md"


def first_block_after(marker: str, text: str, nth: int = 1) -> str:
    idx = text.index(marker)
    blocks = re.findall(r"```text\n(.*?)\n```", text[idx:], re.S)
    assert len(blocks) >= nth, f"marker {marker!r} 后找不到第 {nth} 个 text block"
    return blocks[nth - 1].strip()


def main() -> None:
    text = SPEC.read_text(encoding="utf-8")

    cn_common = first_block_after("### 4.1", text)
    en_common = first_block_after("### 4.2", text)
    cn_content = first_block_after("### 5.1", text)
    en_content = first_block_after("### 5.2", text)

    seg7 = text[text.index("## 七、"):]
    neg_blocks = re.findall(r"```text\n(.*?)\n```", seg7, re.S)
    assert len(neg_blocks) >= 2, "§7 应有中文/英文两个反向块"
    cn_neg, en_neg = neg_blocks[0].strip(), neg_blocks[1].strip()

    # 解析 §6 方向表：DIR | {DIR_CN} | {DIR_EN} | 参考帧
    seg6 = text[text.index("## 六、"):text.index("## 七、")]
    dirs = []
    for line in seg6.splitlines():
        m = re.match(r"\|\s*(S|SE|E|NE|N|NW|W|SW)\s*\|\s*(.*?)\s*\|\s*(.*?)\s*\|\s*(.*?)\s*\|", line)
        if m:
            dirs.append((m.group(1), m.group(2).strip(), m.group(3).strip(), m.group(4).strip()))
    assert len(dirs) == 8, f"方向表解析异常，得到 {len(dirs)} 行：{dirs}"

    out = []
    out.append("# 英雄 attack_wave（劍氣）8 向動作表 · 完整生成提示詞（可直接複製）\n")
    out.append("> 日期：2026-12-21 · 來源：`design/spec-card-hero-wave-actions.md`（`tools/gen_hero_attack_wave_prompt.py` 自動拼裝，改規格卡後重跑同步）\n")
    out.append("> 用途：補缺口清單第 1 項——劍氣獨立動作表。一次只出 1 向 × 8 幀橫表 `hero_attack_wave_<DIR>.png`（4096×576），過了再出下一向。\n")
    out.append("> 中英分段：每個方向內「中文兩塊（正向＋反向）」與「English 兩塊（positive＋negative）」各自成塊、不穿插；複製時整段貼。\n")
    out.append("> 命名/落地：`assets/sprites/hero_attack_wave_<DIR>.png`；驗收 `python tools/review_hero_actions.py <橫表> design/reference/hero_se_actions/combat_actions_manifest.json`。\n")
    out.append("> 硬提醒：氣刃只 F3/F4 兩幀、寬 ≤4px 長 ≤32px；F7 回 idle F0；8 向全原畫禁鏡像；F0 即時發射已定案，素材不必為此調整。\n")
    out.append("\n## 方向索引\n")
    out.append("| # | DIR | 方向 | 參考幀（底圖） | 引擎檔名 |\n|---|---|---|---|---|\n")
    for i, (d, cn, en, ref) in enumerate(dirs, 1):
        out.append(f"| {i} | `{d}` | {cn} | {ref} | `hero_attack_wave_{d}.png` |\n")
    out.append("\n---\n")

    for i, (d, cn_dir, en_dir, ref) in enumerate(dirs, 1):
        cn_pos = cn_content.replace("{DIR_CN}", cn_dir)
        en_pos = en_content.replace("{DIR_EN}", en_dir)
        out.append(f"\n## {i}. attack_wave · `{d}` · {cn_dir}\n")
        out.append(f"> 底圖/參考：{ref}（裁自 `assets/sprites/hero_walk_{d}.png` 第 1 幀，僅供人物設計與畫法，姿勢按分幀重畫）\n")
        out.append("\n### 中文（Chinese）\n")
        out.append("\n**① 中文正向（整段複製）**\n\n```text\n" + cn_common + "\n\n" + cn_pos + "\n```\n")
        out.append("\n**② 中文反向（整段複製）**\n\n```text\n" + cn_neg + "\n```\n")
        out.append("\n### English\n")
        out.append("\n**③ English positive (copy whole block)**\n\n```text\n" + en_common + "\n\n" + en_pos + "\n```\n")
        out.append("\n**④ English negative (copy whole block)**\n\n```text\n" + en_neg + "\n```\n")
        out.append("\n---\n")

    out.append("\n銀橙AI出品，官網 https://yinchengai.cn/，反饋郵箱：yincheng@yinchengai.cn，微信公眾號：銀橙AI。\n")
    OUT.write_text("".join(out), encoding="utf-8")

    # 自检：占位符清零、方向数、块数
    body = OUT.read_text(encoding="utf-8")
    assert "{DIR_CN}" not in body and "{DIR_EN}" not in body, "方向占位符未清零"
    assert body.count("## ") >= 8, "方向 section 数不足"
    print(f"[OK] wrote {OUT.relative_to(ROOT)}")
    print(f"[OK] directions={len(dirs)} blocks={body.count('```text')} (expect {len(dirs)*4})")
    print(f"[OK] placeholders remaining: {body.count('{DIR_')}")
    print("[OK] dirs: " + ", ".join(d[0] for d in dirs))


if __name__ == "__main__":
    main()
