"""从 design/spec-card-hero-actions.md 抽取公共块与动作内容段，拼成可直接复制的完整提示词。

用法:
    python tools/gen_hero_prompt_doc.py            # 默认 S E
    python tools/gen_hero_prompt_doc.py SE E S     # 任意方向组合

输出: design/prompts-hero-actions-<DIR1>-<DIR2>.md
口径: 单一真源 = 规格卡；方向句 = 规格卡 §六 方向表；本脚本只做拼装，不另造约束。
"""
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SPEC = os.path.join(ROOT, "design", "spec-card-hero-actions.md")
REF_DIR = "design/reference/hero_ref_frames"
MANIFEST = "design/reference/hero_se_actions_8f/combat_actions_manifest.json"


def find_sec(parts, prefix):
    for p in parts:
        if p.startswith(prefix):
            return p
    raise SystemExit("section not found: " + prefix)


def text_blocks(sec):
    return re.findall(r"```text\n(.*?)\n```", sec, flags=re.S)


text = open(SPEC, encoding="utf-8").read()
parts = re.split(r"(?m)^## ", text)

# ---------- §四 公共块 ----------
pub = find_sec(parts, "四、公共提示詞塊")
pb = text_blocks(pub)
pos_cn = next(b for b in pb if b.startswith("【输出硬约束"))
pos_en = next(b for b in pb if b.startswith("[OUTPUT HARD"))
neg_cn = next(b for b in pb if b.startswith("禁止："))
neg_en = next(b for b in pb if b.startswith("NEGATIVE:"))

# ---------- §五 动作内容段 ----------
act_sec = find_sec(parts, "五、四個動作的內容段")
subs = re.split(r"(?m)^### ", act_sec)[1:]
acts = {}
for s in subs:
    title = s.splitlines()[0].strip()
    m = re.match(r"5\.\d+ (\w+) · (中文內容段|English content)", title)
    if not m:
        continue
    act, lang = m.group(1), ("cn" if m.group(2).startswith("中文") else "en")
    b = text_blocks(s)
    assert len(b) == 1, (title, len(b))
    acts.setdefault(act, {})[lang] = b[0].strip()
    xc = re.search(r"專屬反向（中）：`(.+?)`", s, flags=re.S)
    xe = re.search(r"專屬反向（英）：`(.+?)`", s, flags=re.S)
    if xc:
        acts[act]["x_cn"] = xc.group(1).strip()
    if xe:
        acts[act]["x_en"] = xe.group(1).strip()

# ---------- §六 方向表 ----------
dir_sec = find_sec(parts, "六、8 方向替換表")
dirs = {}
for line in dir_sec.splitlines():
    if not line.startswith("| "):
        continue
    cells = [c.strip() for c in line.strip().strip("|").split("|")]
    if len(cells) < 3 or not re.fullmatch(r"[A-Z]{1,2}", cells[0]):
        continue
    dirs[cells[0]] = {"cn": cells[1], "en": cells[2]}

# ---------- 动作元信息（与规格卡 §三 一致） ----------
META = {
    "idle": {
        "title": "idle 待機",
        "name": "待機（呼吸循環）",
        "frames": "8 幀",
        "fps": "6 fps 循環 ≈1.33s",
        "sheet": "4096×576",
        "sample": "design/reference/hero_se_actions/sheets/hero_idle_se_4096x576.png",
        "tool": "輸出 8 幀 4096×576 橫表（或 8 張 512×576 逐幀）；循環動畫",
    },
    "attack": {
        "title": "attack 攻擊",
        "name": "攻擊（揮劍單次）",
        "frames": "8 幀",
        "fps": "18 fps 單次 ≈0.44s，F4 命中",
        "sheet": "4096×576",
        "sample": "design/reference/hero_se_actions/sheets/hero_attack_se_4096x576.png",
        "tool": "輸出 8 幀 4096×576 橫表（或 8 張 512×576 逐幀）；非循環",
    },
    "hurt": {
        "title": "hurt 受擊",
        "name": "受擊（後仰→回正→起身）",
        "frames": "8 幀",
        "fps": "12 fps 單次 ≈0.667s",
        "sheet": "4096×576",
        "sample": "design/reference/hero_se_actions_8f/sheets/hero_hurt_se_4096x576.png",
        "tool": "輸出 8 幀 4096×576 橫表（或 8 張 512×576 逐幀）；非循環，F7 與 idle F0 相同",
    },
    "dead": {
        "title": "dead 倒地",
        "name": "倒地死亡（末幀保持）",
        "frames": "8 幀",
        "fps": "10 fps 單次 ≈0.8s，F7 保持",
        "sheet": "4096×576",
        "sample": "design/reference/hero_se_actions/sheets/hero_dead_se_4096x576.png",
        "tool": "輸出 8 幀 4096×576 橫表（或 8 張 512×576 逐幀）；F6=F7 為允許的保持幀",
    },
}
ACT_ORDER = ["idle", "attack", "hurt", "dead"]

# ---------- 方向校正（可选，贴在正向末尾；避免机位漂移） ----------
TUNE = {
    "S": {
        "cn": "【方向校正·正面】機位為正面朝鏡頭：前衝是朝畫面下方的縱深位移（前腳略靠下、後腳略靠上），不要畫成左右劈腿的側弓箭步；劍握在她的右手 → 畫面左側，禁止鏡像成劍在畫面右側；臉與胸口正對鏡頭，不要轉成 3/4 或側面。",
        "en": "[FACING CORRECTION - front view] Front view toward the viewer: the lunge moves in depth toward the bottom of the canvas (front foot lower, back foot higher), never a sideways split stance; the sword is in her RIGHT hand which appears on the LEFT side of the image, never mirror it to the right; face and chest squarely face the viewer, never turn into a 3/4 or profile view.",
    },
    "E": {
        "cn": "【方向校正·右側面】全程右側面朝畫面右：鼻尖、胸口、劍尖一律朝右；前衝沿畫面右方水平位移；只露一側眼睛，不要轉成 3/4 朝鏡頭；背側手臂被軀幹遮住屬正常。",
        "en": "[FACING CORRECTION - right profile] Right-side profile facing right the whole time: nose, chest and sword tip all point right; the lunge moves horizontally to the right; only one eye is visible, never turn toward a 3/4 view; the far arm being hidden behind the torso is expected.",
    },
}

dirs_req = sys.argv[1:] or ["S", "E"]
for d in dirs_req:
    if d not in dirs:
        raise SystemExit("unknown DIR: " + d)
    if d not in TUNE:
        raise SystemExit("no facing-correction text for DIR: " + d)

out_name = "prompts-hero-actions-" + "-".join(dirs_req) + ".md"
out_path = os.path.join(ROOT, "design", out_name)


def fill(s, d):
    s = s.replace("{DIR_CN}", dirs[d]["cn"]).replace("{DIR_EN}", dirs[d]["en"])
    assert "{DIR_" not in s, "placeholder left in " + d
    return s


lines = []
lines.append("# 英雄 8 向 2K · " + " / ".join(dirs_req) + " 向 idle / attack / hurt / dead 完整提示詞（可直接複製）")
lines.append("")
lines.append("- 日期：2026-12-18")
lines.append("- 來源：`design/spec-card-hero-actions.md`（由 `tools/gen_hero_prompt_doc.py` 自動拼裝，改規格卡後重跑即可同步）")
lines.append("- 適用：`hero_swordswoman_8dir_walk_2K_64colors`（512×576 / 幀、64 色鎖定色板、基線 y=518、右手持劍）")
lines.append("- 已過審樣張：SE 向 idle/attack/dead 在 `design/reference/hero_se_actions/sheets/`、8 幀 hurt 在 `design/reference/hero_se_actions_8f/sheets/`（僅作姿態節奏與質量基準，**方向不可照抄**）")
lines.append("")
lines.append("## 用法（每組 4 段，一次只出 1 向 × 1 動作）")
lines.append("")
lines.append("1. 工具掛參考圖：`" + REF_DIR + "/hero_walk_<DIR>_f0.png`（512×576，walk 第 0 幀）；重繪幅度低，只改姿態不改頭臉/髮型/服裝/配色/機位。")
lines.append("2. 中文：整段複製「① 中文正向」+「② 中文反向」（正向已含 11 條公共硬約束 + 動作內容段 + 方向校正；反向已含通用反向 + 動作專屬反向）。")
lines.append("3. English: copy「③ English positive」+「④ English negative」as whole blocks (positive includes 11 hard constraints + action content + facing correction; negative includes general + action-specific).")
lines.append("4. 產出逐幀 512×576 或橫表後，先跑量化再談接入：")
lines.append("")
lines.append("```bash")
lines.append("python tools/review_hero_actions.py <橫表或幀目錄> " + MANIFEST)
lines.append("```")
lines.append("")
lines.append("| 動作 | 幀數 | fps | 橫表 | 樣張（SE 已過審） |")
lines.append("|---|---|---|---|---|")
for a in ACT_ORDER:
    m = META[a]
    lines.append("| %s | %s | %s | %s | `%s` |" % (a, m["frames"], m["fps"], m["sheet"], m["sample"]))
lines.append("")
lines.append("> 驗收門檻見規格卡 §九（色數 40–64 且全在 64 色板內、同色相鄰 ≥55%、孤立 ≤5%、基線 518、幀唯一性、IoU、質心漂移等）。")
lines.append("")
lines.append("## 目錄")
lines.append("")
for d in dirs_req:
    for a in ACT_ORDER:
        anchor = ("%s-%s" % (d.lower(), a))
        lines.append("- [%s · %s](#%s)" % (d, META[a]["title"], anchor))
lines.append("")
lines.append("---")
lines.append("")

n = 0
for d in dirs_req:
    for a in ACT_ORDER:
        n += 1
        m = META[a]
        spec = acts[a]
        for key in ("cn", "en", "x_cn", "x_en"):
            assert key in spec, "missing %s in %s" % (key, a)
        cn_main = fill(spec["cn"], d).strip()
        en_main = fill(spec["en"], d).strip()
        cn_pos = pos_cn.rstrip() + "\n\n" + cn_main + "\n\n" + TUNE[d]["cn"]
        en_pos = pos_en.rstrip() + "\n\n" + en_main + "\n\n" + TUNE[d]["en"]
        cn_neg = neg_cn.rstrip() + "\n" + spec["x_cn"]
        en_neg = neg_en.rstrip() + "\n" + spec["x_en"]
        lines.append('<a id="%s-%s"></a>' % (d.lower(), a))
        lines.append("")
        lines.append("## %d. %s · %s — %s" % (n, d, m["title"], m["name"]))
        lines.append("")
        lines.append("| 項 | 值 |")
        lines.append("|---|---|")
        lines.append("| 參考幀（機位 / 設計 / 畫法） | `%s/hero_walk_%s_f0.png` |" % (REF_DIR, d))
        lines.append("| 已過審同動作樣張（僅姿態節奏參考） | `%s` |" % m["sample"])
        lines.append("| 輸出 | %s；%s；角色內容 y 60..518、基線 y=518、64 色鎖定 |" % (m["frames"], m["fps"]))
        lines.append("| 工具設定 | %s；參考圖重繪幅度低；一次只出 1 向 × 1 動作 |" % m["tool"])
        lines.append("")
        lines.append("### 中文（Chinese）")
        lines.append("")
        lines.append("**① 中文正向（整段複製）**")
        lines.append("")
        lines.append("```text")
        lines.append(cn_pos)
        lines.append("```")
        lines.append("")
        lines.append("**② 中文反向（整段複製）**")
        lines.append("")
        lines.append("```text")
        lines.append(cn_neg)
        lines.append("```")
        lines.append("")
        lines.append("### English")
        lines.append("")
        lines.append("**③ English positive (copy whole block)**")
        lines.append("")
        lines.append("```text")
        lines.append(en_pos)
        lines.append("```")
        lines.append("")
        lines.append("**④ English negative (copy whole block)**")
        lines.append("")
        lines.append("```text")
        lines.append(en_neg)
        lines.append("```")
        lines.append("")
        lines.append("---")
        lines.append("")

lines.append("銀橙AI出品，官網 https://yinchengai.cn/，反饋郵箱：yincheng@yinchengai.cn，微信公眾號：銀橙AI。")
lines.append("")

open(out_path, "w", encoding="utf-8", newline="\n").write("\n".join(lines))
print("written:", out_path, "chars:", sum(len(x) for x in lines), "groups:", n)
for d in dirs_req:
    print(" ", d, dirs[d]["cn"], "|", dirs[d]["en"])
print("actions:", ", ".join("%s(cn=%d,en=%d,xcn=%d,xen=%d)" % (a, len(acts[a]["cn"]), len(acts[a]["en"]), len(acts[a]["x_cn"]), len(acts[a]["x_en"])) for a in ACT_ORDER))
