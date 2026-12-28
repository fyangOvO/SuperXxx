# 街道 1.1（`modern_street`）小怪名冊

> 正典來源：`design/crystal-tree.md` §「現代世界 · 小主題 2：街道」（8 種敵人 + 1 首領、 Weak/Resist、12 波編排）。
> 對齊合約：`docs/studio/gdd/theme-pack-contract.md` §3.2 `enemy_ids`（8 種）＋`boss_ids`（1 種）、§3.4 G2。
> 命名裁定（2026-12-28）：`design/pixellab-daily-plan.md` 批次 B2／B3 為候選称呼，正式 ID 以本表為準；既有兩套已生成貼圖直接對應正典原型，不重做。

## 一、8 種小怪 + 首領

| kind | ID | 中文名／原型 | 行為 | 弱／抗（`crystal-tree.md`） | 建議基礎數值 `[hp, dmg, xp]` | 素材狀態 |
|---:|---|---|---|---|---|---|
| 9 | `barricade_bruiser` | **打手**（原 B2 路障暴徒） | 坦・高血慢速拆塔、路障重砸 | 冰 1.5×／火 0.6× | `[180, 18, 18]` | ✅ 4 表已入庫（大幅度 attack 14.51%） |
| 10 | `rooftop_thrower` | **槍手**（原 B3 幫派投擲手） | 遠程・站遠處點名英雄與塔 | 雷 1.5×／風 0.6× | `[90, 12, 14]` | ✅ 4 表已入庫（大幅度 attack 13.24%） |
| 11 | `street_punk` | **混混** | 近戰群・低血成群從巷子湧出 | 光 1.5×／毒 0.6× | `[45, 8, 6]` | 🟡 attack 已入庫（13.31%／16.38%，seed 23003）；待 idle/hurt/death |
| 12 | `street_racer` | **飙车党** | 衝撞・直線高速撞飛小兵 | 雷 1.5×／暗 0.6× | `[110, 16, 14]` | 🟡 attack 已入庫（15.02%／18.32%，seed 24002）；待 idle/hurt/death |
| 13 | `street_bomber` | **炸彈客** | 特殊・貼近後自爆範圍傷害 | 冰 1.5×／火 0.6× | `[60, 28, 12]` | 🟡 attack 已入庫（14.74%／17.72%，seed 25003）；待 idle/hurt/death |
| 14 | `street_sniper` | **狙擊手** | 遠程・超遠單體高傷，有瞄準線 | 暗 1.5×／光 0.6× | `[70, 22, 16]` | 🟡 attack 已入庫（13.57%／16.74%，seed 26001）；待 idle/hurt/death |
| 15 | `street_lieutenant` | **小頭目** | 精英・中型血量，光環強化周圍小兵 | 毒 1.5×／雷 0.6× | `[320, 20, 45]` | 🟡 attack 已入庫（14.41%／17.06%，seed 27001）；待 idle/hurt/death |
| 16 | `street_riot_mob` | **街頭暴民** | 蟲群・極多極弱，靠數量淹沒 | 風 1.5×／毒免疫 | `[14, 4, 3]` | 🟡 attack 已入庫（14.72%／17.49%，seed 28000）；待 idle/hurt/death |
| 8 | `boss` | **黑幫老大**（街道首領） | 800 血，帶 4 名持槍保鑣，週期呼叫增援 | 待填充 | `[800, 45, 150]` | ⏳ 暫沿用 `Enemy.BOSS` 森林表，待街道首領素材 |

> 建議數值為接入 `enemy.gd setup()` 前的平衡起點，尚須實機曲線覆核；弱／抗逐字取自 `crystal-tree.md`。
> `boss` 維持跨主題共用 ID `boss`（`art-bible-v2.md` 禁自造 ID，且 `ENEMY_KIND_BY_ID` 森林正典即用 `boss`），街道顯示名由 campaign／ThemePack 提供「黑幫老大」。

## 二、波次解鎖順序（`crystal-tree.md`）

| 局 | 登場敵人 |
|---|---|
| 1 | 混混、槍手、打手、街頭暴民 |
| 2 | +飙车党、炸彈客（首領突襲） |
| 3 | +狙擊手、小頭目 |
| 4 | 全 8 種（黑幫老大終局） |

## 三、程式落地狀態（B 分區）

- `assets/sprites/street_{punk,racer,bomber,sniper,lieutenant,riot_mob}_attack.png`：6 張 4096×512（8 幀／512²）大幅度 attack 表已入庫並完成 Godot 匯入；由 `design/mobs/modern_street/attack_batch/` 本地 RD Flow 64 24 張候選選種（`23003/24002/25003/26001/27001/28000`）＋單一連續可逆位移場（`ATTACK_GAIN=1.35`、`ANCHOR_X_SHIFT=-24`、`KEY_MAX_H=36`）派生，15 色鎖定、二值 alpha、基線 440 零漂移、零裁切、QA 全 PASS（mean 13.31–15.02%、max 16.38–18.32%）。總覽見 `attack_batch/street_six_attack_contact.png`、明細見 `attack_batch/attack_batch_summary.json`。
- `scripts/enemy.gd`：`BARRICADE_BRUISER=9`、`ROOFTOP_THROWER=10` 已進 `KIND_NAMES`／`SHEET_INFO`／`setup()`；`STREET_PUNK=11` … `STREET_RIOT_MOB=16` 仍為**預留常數**，刻意不進 `KIND_NAMES`／`SHEET_INFO`——目前只有 attack 單一動作，缺 idle/hurt/death 時進表會讓 `probe_enemy_sheets` 立刻抓到缺表。6 隻已在 `setup()` 補佔位數值／抗性／`_look()`，`street_sniper` 走 `_tick_siege`、`street_racer` 走 `_tick_charger`，其餘走 `_tick_walker`，避免街道戰役生成 0 血敵人。
- `scripts/wave_manager.gd`：`ENEMY_KIND_BY_THEME["modern_street"]` 一次寫齊 8 敵 + `boss`，未知主題回落森林表。
- `data/themes/modern_street/campaign.json`：4 局 × 12 波已成，逐波對齊 `crystal-tree.md`；「全 8 種混合（約 45／55）」展開為 45／55 隻显式組成，終局「全 7 種大量 + 黑幫老大」除 `street_lieutenant` 外 7 種 + `boss`×1；首領突襲 `run=1, wave=5`（第 2 局第 6 波）。
- `tools/probes/probe_street_campaign.gd` + `.tscn`：G1 探針（`WaveManager.reload_campaign()` 零錯誤、4×12、解鎖順序、還原森林）；`tools/probes/probe_enemy_sheets.gd`：釘住「預留常數不得誤入 `KIND_NAMES`／`SHEET_INFO`」與街道映射 9 筆指向正確常數。
- `data/themes_combat.json`／`data/theme_units.json`／`data/vfx/manifest.json`：G6 全 11 槽已註冊並產出貼圖；`tools/theme_combat_probe.gd` 驗證 8 主題 × 11 槽零缺失。
- `data/themes/modern_street/theme_pack.json`：G3 技能池 4 項（含 mastery／cooldown／vfx_slot）、G4 限定裝備 7 件（`usable_theme_ids=["modern_street"]`）、G7 事件池 3 則（不撞通用 8 則）、塔模組 2 項；`tools/probes/probe_street_theme_pack.gd` + `.tscn` 驗證 13 項全過。
- `data/themes/index.json`：`modern_street` 仍 `enabled=false`；G2 需 8 敵 + 首領表與 5 態動作全齊、G5 場景／音樂槽就位、G8 H1 英雄 48 表完成後才可解禁。

## 四、待辦（依優先序）

1. ✅ 6 隻大幅度 attack 表已入庫（`attack_batch/`）。下一步補這 6 隻的 idle／hurt／death 三動作，四動作齊全後才把 11–16 移入 `KIND_NAMES`／`SHEET_INFO` 並更新 `probe_enemy_sheets.gd` 的 `EXTRA_KINDS`／`RESERVED_STREET_KINDS`；另補黑幫老大首領表。
2. ✅ 已完成 G6 全 11 槽特效（`rooftop_thrower`／`street_sniper` 走 `ThemeCombat.current_fx("mob_bolt")`）。
3. 補街道自爆／光環等特殊行為分支（`street_bomber` 自爆、`street_lieutenant` 光環；`street_racer` 已暫走 `_tick_charger`），以及 G5 場景／音樂／地圖資產。
4. 黑幫老大首領表與 48 張 H1 英雄表完成後，才評估 G1–G8 與 `enabled=true`。
