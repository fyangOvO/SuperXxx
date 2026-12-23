"""从 design/spec-card-hero-gear-overlay-prompt.md 抽取公共块与表段，拼成可直接复制的 gear 提示词。

用法:
    python tools/gen_hero_gear_prompt.py head                 # 单槽，全部方向 x 5 动作
    python tools/gen_hero_gear_prompt.py head neck cape       # 多槽
    python tools/gen_hero_gear_prompt.py weapon               # 武器覆盖层（含 W1 专属对位/反向）
    python tools/gen_hero_gear_prompt.py nosword              # W1 无剑底板专用提示词
    python tools/gen_hero_gear_prompt.py all                  # 全部 8 槽 + weapon + nosword

输出: design/prompts-gear-<slots>.md
口径: 单一真源 = 规格卡；本脚本只做拼装。每组 4 段，中文两块相邻、英文两块相邻。
"""
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SPEC = os.path.join(ROOT, "design", "spec-card-hero-gear-overlay-prompt.md")
REF_DIR = "design/reference/hero_8dir_walk"

text = open(SPEC, encoding="utf-8").read()
parts = re.split(r"(?m)^## ", text)


def find_sec(prefix):
    for p in parts:
        if p.startswith(prefix):
            return p
    raise SystemExit("section not found: " + prefix)


def text_blocks(sec):
    return re.findall(r"```text\n(.*?)\n```", sec, flags=re.S)


def cell(s):
    return s.strip().strip("`")


# ---------- §四 公共块 ----------
pub = find_sec("四、公共提示詞塊")
blocks = [b.strip() for b in text_blocks(pub)]
pos_cn = next(b for b in blocks if b.startswith("【GEAR 輸出硬約束"))
pos_en = next(b for b in blocks if b.startswith("[GEAR OUTPUT HARD"))
neg_cn = next(b for b in blocks if b.startswith("禁止："))
neg_en = next(b for b in blocks if b.startswith("NEGATIVE:"))
w1_pos = next(b for b in blocks if b.startswith("【W1 無劍底板 — 正向"))
w1_neg = next(b for b in blocks if b.startswith("【W1 無劍底板 — 反向"))

# 从正向块中分离出「64 色色板」行（供文案引用，不重复填入）
assert pos_cn.count("#0D111F") == 1 and pos_en.count("#0D111F") == 1, "palette missing/duplicated in common block"

# ---------- §五 槽位表 ----------
slot_sec = find_sec("五、8 槽裝備外觀段")
slots = {}
for line in slot_sec.splitlines():
    if not line.startswith("| "):
        continue
    cells = [cell(c) for c in line.strip().strip("|").split("|")]
    if len(cells) < 5 or cells[0] == "slot" or not re.fullmatch(r"[a-z]+", cells[0]):
        continue
    key, var, desc_cn, desc_en, opts = cells[:5]
    slots[key] = {"variant": var, "cn": desc_cn, "en": desc_en, "opts": opts}
assert len(slots) == 8, "expected 8 slots, got " + str(len(slots))

# ---------- §六 动作表 ----------
act_sec = find_sec("六、動作對位段")
acts = {}
for line in act_sec.splitlines():
    if not line.startswith("| "):
        continue
    cells = [cell(c) for c in line.strip().strip("|").split("|")]
    if len(cells) < 4 or not re.fullmatch(r"[a-z_]+", cells[0]):
        continue
    key, cn, en, status = cells[:4]
    acts[key] = {"cn": cn, "en": en, "status": status}
assert set(acts) == {"walk", "idle", "attack", "hurt", "dead", "attack_wave"}, "actions mismatch"

ACT_ORDER = ["walk", "idle", "attack", "hurt", "dead", "attack_wave"]
NO_SWORD_STATUS = "待底圖"
## 2026-12-21：attack_wave 底表已到（程序化合成、筆觸較粗），封鎖解除但须提醒風格協調。
COARSE_STATUS = "底表已到"
COARSE_WARN = " ⚠ 底表為程序化合成、筆觸較粗；覆蓋層须同像素密度/同筆觸，勿用精緻原畫風格套上去"


def status_warn(st: str) -> str:
    if NO_SWORD_STATUS in st:
        return " ⛔ 待底圖（劍氣 body 表未提供，禁止產圖）"
    if COARSE_STATUS in st:
        return COARSE_WARN
    return ""

# ---------- §七 方向表 ----------
dir_sec = find_sec("七、8 方向替換表")
dirs = {}
for line in dir_sec.splitlines():
    if not line.startswith("| "):
        continue
    cells = [cell(c) for c in line.strip().strip("|").split("|")]
    if len(cells) < 3 or not re.fullmatch(r"[A-Z]{1,2}", cells[0]):
        continue
    dirs[cells[0]] = {"cn": cells[1], "en": cells[2]}
assert len(dirs) == 8, "expected 8 directions"

# 方向校正句（中/英）
tune_sec_parts = dir_sec.split("**方向校正追加句**")
tune_lines = [l for l in tune_sec_parts[1].splitlines() if l.strip().startswith("- 中：") or l.strip().startswith("- 英：")] if len(tune_sec_parts) > 1 else []
tune_cn = tune_lines[0].split("中：", 1)[1].strip().strip("`") if tune_lines else ""
tune_en = tune_lines[1].split("英：", 1)[1].strip().strip("`") if len(tune_lines) > 1 else ""
assert "{DIR_CN}" in tune_cn and "{DIR_EN}" in tune_en, "facing-correction placeholders missing"

# ---------- §八 武器专属 ----------
weap_sec = find_sec("八、武器覆蓋層")
weap_rows = {}
for line in weap_sec.splitlines():
    if not line.startswith("| "):
        continue
    cells = [cell(c) for c in line.strip().strip("|").split("|")]
    if len(cells) < 3 or cells[0] in ("項", "---") or set(cells[0]) <= set("- "):
        continue
    weap_rows[cells[0]] = (cells[1], cells[2])


def get_weap(key):
    if key not in weap_rows:
        raise SystemExit("weapon row not found: " + key)
    return weap_rows[key]


weap_align_cn, weap_align_en = get_weap("專屬對位")
weap_neg_cn, weap_neg_en = get_weap("專屬反向")
weap_underlay_cn, weap_underlay_en = get_weap("底圖（weapon 專用，必讀）")

# ---------- §8.1 武器變體外觀表（6 種）----------
# 表頭：variant_code | 中文名 | EN name | 外觀描述（中） | Appearance (EN) | 裝備系統對應
weap_sec_81 = weap_sec.split("### 8.2")[0]
weap_variants = {}
for line in weap_sec_81.splitlines():
    if not line.startswith("| "):
        continue
    cells = [cell(c) for c in line.strip().strip("|").split("|")]
    if len(cells) < 6 or cells[0] in ("variant_code", "---") or not re.fullmatch(r"[a-z]+", cells[0]):
        continue
    weap_variants[cells[0]] = {
        "cn": cells[1], "en": cells[2], "desc_cn": cells[3], "desc_en": cells[4], "sys": cells[5],
    }
assert len(weap_variants) == 6, "expected 6 weapon variants, got " + str(len(weap_variants))
WEAPON_ORDER = ["shortsword", "tachi", "rapier", "waraxe", "mace", "scimitar"]
assert set(weap_variants) == set(WEAPON_ORDER), "weapon variant mismatch"

DIRS = ["S", "SE", "E", "NE", "N", "NW", "W", "SW"]

req = sys.argv[1:] or ["head"]
if req == ["all"]:
    req = list(slots.keys()) + ["weapon", "nosword"]
for k in req:
    if k not in slots and k not in ("weapon", "nosword"):
        raise SystemExit("unknown slot: " + k)

out_name = "prompts-gear-" + "-".join(req) + ".md"
out_path = os.path.join(ROOT, "design", out_name)


def fill(s, mapping):
    for k, v in mapping.items():
        s = s.replace("{" + k + "}", v)
    for token in re.findall(r"\{(?:SLOT|ACT|DIR)_(?:CN|EN|VAR)\}", s):
        raise SystemExit("unfilled placeholder %s in: %s" % (token, s[:80]))
    return s


def facing_cn(d):
    return fill(tune_cn, {"動作": "walk", "DIR_CN": dirs[d]["cn"], "DIR_EN": dirs[d]["en"]})


def facing_en(d):
    return fill(tune_en, {"動作": "walk", "DIR_CN": dirs[d]["cn"], "DIR_EN": dirs[d]["en"]})


lines = []
lines.append("# 英雄 gear 覆蓋層 / 無劍底板 · 完整提示詞（可直接複製）")
lines.append("")
import datetime
lines.append("- 日期：2026-12-18（初版）；attack_wave 底表狀態 2026-12-21 更新（重跑同步）")
lines.append("- 來源：`design/spec-card-hero-gear-overlay-prompt.md`（`tools/gen_hero_gear_prompt.py` 自動拼裝，改規格卡後重跑即可同步）")
lines.append("- 適用：`hero_swordswoman_8dir_walk_2K_64colors`（512×576/幀、64 色、基線 y=518、8 向禁鏡像）")
lines.append("- 本批槽位：" + " / ".join(req))
lines.append("")
lines.append("## 用法")
lines.append("")
lines.append("1. 工具掛**本體表同幀**作底圖：`design/reference/hero_8dir_walk/hero_walk_<DIR>.png`（或對應動作表）；覆蓋層重繪幅度低，只改裝備不改本體。")
lines.append("   - **weapon 槽例外**：必須掛**無劍底板** `design/reference/hero_8dir_nosword/assets/sprites/hero_<動作>_nosword_<DIR>.png` 作底圖；掛含劍版會畫出雙劍。含劍版只可作角度參考。")
lines.append("2. 中文：整段複製「① 中文正向」＋「② 中文反向」；英文：整段複製「③ English positive」＋「④ English negative」。")
lines.append("3. 一次只出 1 槽 × 1 動作 × 1 方向；產出後跑量化再接入。")
lines.append("4. ⚠ attack_wave 組底表已到（`hero_attack_wave_<DIR>.png`，程序化合成、筆觸較粗）；覆蓋層须同像素密度/同筆觸，勿用精緻原畫風格套上去造成違和。")
lines.append("")
lines.append("```bash")
lines.append("python tools/review_hero_8dir_batch.py   # 或 review_hero_actions.py <橫表> <manifest>")
lines.append("```")
lines.append("")
lines.append("---")
lines.append("")

n = 0

# ---------- 无剑底板组 ----------
if "nosword" in req:
    lines.append("# W1 無劍底板（hero_<action>_nosword_<DIR>.png）")
    lines.append("")
    lines.append("> 以含劍版同幀為底做 inpainting，只去劍；其餘逐像素不變。先於武器覆蓋層產出。")
    lines.append("")
    for d in DIRS:
        for a in ACT_ORDER:
            n += 1
            st = acts[a]["status"]
            warn = status_warn(st)
            cn_pos = w1_pos.strip() + "\n\n" + fill(
                "【動作·%s】%s" % (a, acts[a]["cn"]), {}
            ) + "\n\n" + fill("【方向】" + dirs[d]["cn"], {})
            en_pos = w1_pos.strip() + "\n\n" + ("[ACTION·%s] %s" % (a, acts[a]["en"])) + "\n\n" + ("[FACING] " + dirs[d]["en"])
            lines.append('<a id="nosword-%s-%s"></a>' % (d.lower(), a))
            lines.append("")
            lines.append("## %d. 無劍底板 · %s · %s%s" % (n, d, a, warn))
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
            lines.append(w1_neg.strip())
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
            lines.append("[W1 NO-SWORD BASE — negative | EN]" + w1_neg.split("| EN] ", 1)[1].strip())
            lines.append("```")
            lines.append("")
            lines.append("---")
            lines.append("")

# ---------- 覆盖层 / 武器组 ----------
slot_keys = [k for k in req if k in slots]
if "weapon" in req:
    slot_keys.append("weapon")

# 展開為 (skey, variant_code, variant_cn, variant_en, desc_cn, desc_en) 工作項；
# weapon 展開成 6 種武器，其餘槽各一項。
jobs = []
for skey in slot_keys:
    if skey == "weapon":
        for code in WEAPON_ORDER:
            w = weap_variants[code]
            jobs.append((skey, code, w["cn"], w["en"], w["desc_cn"], w["desc_en"]))
    else:
        s = slots[skey]
        vcn, ven = s["variant"].split(" / ")
        jobs.append((skey, skey, vcn, ven, s["cn"], s["en"]))

for skey, variant_code, variant_cn, variant_en, slot_desc_cn, slot_desc_en in jobs:
    if skey == "weapon":
        extra_cn = "\n\n【底圖】" + weap_underlay_cn + "\n\n" + weap_align_cn
        extra_en = "\n\n[UNDERLAY] " + weap_underlay_en + "\n\n" + weap_align_en
        x_cn, x_en = weap_neg_cn, weap_neg_en
        prefix_cn, prefix_en = "武器覆蓋層 gear_weapon", "weapon overlay gear_weapon"
    else:
        extra_cn = extra_en = ""
        x_cn = x_en = ""
        prefix_cn, prefix_en = "裝備覆蓋層 gear_" + skey, "equipment overlay gear_" + skey

    lines.append("# " + prefix_cn + " · " + variant_cn + "（" + prefix_en + " · " + variant_en + "）")
    lines.append("")
    lines.append("> 檔名：`gear_%s_%s_<action>_<DIR>.png`（variant=`%s`）。每組 4 段，中文成塊、英文成塊。" % (skey, variant_code if skey == "weapon" else "<variant>", variant_code))
    lines.append("")
    lines.append("| 槽 | 變體 | variant_code | 裝備系統對應 |")
    lines.append("|---|---|---|---|")
    lines.append("| %s | %s / %s | %s | %s |" % (
        skey, variant_cn, variant_en, variant_code,
        weap_variants[variant_code]["sys"] if skey == "weapon" else "—"))
    lines.append("")

    for d in DIRS:
        for a in ACT_ORDER:
            n += 1
            st = acts[a]["status"]
            warn = status_warn(st)
            mp = {
                "SLOT_CN": prefix_cn,
                "SLOT_EN": prefix_en,
                "ACT_CN": acts[a]["cn"],
                "ACT_EN": acts[a]["en"],
                "DIR_CN": dirs[d]["cn"],
                "DIR_EN": dirs[d]["en"],
            }
            content_cn = "【裝備】%s：%s" % (variant_cn, slot_desc_cn)
            content_en = "[EQUIPMENT] %s: %s" % (variant_en, slot_desc_en)
            base_cn, base_en = pos_cn, pos_en
            cn_facing, en_facing = facing_cn(d), facing_en(d)
            if skey == "weapon":
                # W1：公共塊與方向句中的「本體表底圖」對 weapon 一律改為無劍底板，
                # 避免與 §八 專屬底圖段自相矛盾、平台照公共塊畫出雙劍。
                base_cn = base_cn.replace("以本體表同幀為底圖疊上去畫", "以無劍底板同幀為底圖疊上去畫")
                base_en = base_en.replace("Use the same-frame body sheet as the underlay.",
                                          "Use the same-frame no-sword base as the underlay.")
                cn_facing = cn_facing.replace("裝備機位須與本體表", "裝備機位須與無劍底板")
                en_facing = en_facing.replace("Equipment camera must exactly match the body sheet",
                                              "Equipment camera must exactly match the no-sword base")
            cn_pos = base_cn.rstrip() + "\n\n" + content_cn + "\n\n" + fill("【動作對位】" + acts[a]["cn"], {}) + extra_cn + "\n\n" + cn_facing
            en_pos = base_en.rstrip() + "\n\n" + content_en + "\n\n" + ("[MOTION ALIGNMENT] " + acts[a]["en"]) + extra_en + "\n\n" + en_facing
            cn_neg = neg_cn.rstrip() + ("\n" + x_cn if x_cn else "")
            en_neg = neg_en.rstrip() + ("\n" + x_en if x_en else "")

            lines.append('<a id="%s-%s-%s-%s"></a>' % (skey, variant_code, d.lower(), a))
            lines.append("")
            lines.append("## %d. %s · %s · %s · %s%s" % (n, skey, d, variant_cn, a, warn))
            lines.append("")
            lines.append("| 項 | 值 |")
            lines.append("|---|---|")
            if skey == "weapon":
                # W1：武器覆蓋層必須以無劍底板為底圖，掛含劍版會畫出雙劍
                underlay = "`design/reference/hero_8dir_nosword/assets/sprites/hero_%s_nosword_%s.png` 同幀（無劍底板）" % ("attack_wave" if a == "attack_wave" else a, d)
                lines.append("| 參考底圖（無劍底板，必用） | %s |" % underlay)
                lines.append("| 角度參考（僅供對位，勿當底圖） | `design/reference/hero_8dir_walk/hero_%s_%s.png` 同幀 |" % ("attack_wave" if a == "attack_wave" else a, d))
            else:
                lines.append("| 參考底圖（機位/設計/對位） | `design/reference/hero_8dir_walk/hero_%s_%s.png` 同幀 |" % ("attack_wave" if a == "attack_wave" else a, d))
            lines.append("| 輸出 | `gear_%s_%s_%s_%s.png`，4096×576×8 幀、64 色、基線 y=518 |" % (skey, variant_code, a, d))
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

# 自检
full = "\n".join(lines)
leftover = [t for t in ("{SLOT_", "{ACT_", "{DIR_") if t in full]
print("written:", out_path)
print("chars:", len(full), "groups:", n, "leftover placeholders:", leftover or "none")
print("slots:", ", ".join(req))
assert not leftover, "placeholders left: " + str(leftover)
assert full.count("#0D111F") >= 2 * n or "nosword" in req, "palette count sanity"
