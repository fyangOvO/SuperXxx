# 主題戰鬥框架（英雄／怪物／水晶／箭塔／士兵／元素）

> **【已廢止／歷史快照 · 2026-12-24 · 用戶 C21 裁定】** §2 的第二套 7 平行主題（`ember_candle`／`void_cult`／`sunfire_host`／`frost_ice`／`blood_moon`／`venom_forest`）與 7 英雄 slug（`hero_swordswoman`／`hero_ember_knight`／`hero_void_mage`／`hero_sunfire_priest`／`hero_frost_hunter`／`hero_blood_warrior`／`hero_venom_ranger`）**全數作廢**，不得出現在任何美术文件名或清單。僅保留 11 特效槽、7 元素攻擊與 `ThemeCombat.grant_fx_id()` 映射作為 **VFX 相容層**，並對齊十界統一 `theme_id`（`modern_forest`／`modern_street`／`modern_corp`／`ancient`／`xuanhuan`／`magic`／`tech`／`demon`／`divine`／`chaos`）；詳見 [`docs/studio/gdd/theme-pack-contract.md`](../docs/studio/gdd/theme-pack-contract.md) §五／§六與 [`docs/studio/01a-design-decisions.md`](../docs/studio/01a-design-decisions.md) §1.1。

> 狀態：**框架 + 素材 + 接入已完成**（2026-12-22）。先建框架，再生特效，最後接入口。
> 資料源：`data/themes_combat.json` → `tools/build_theme_combat.mjs` → `data/theme_units.json` → `tools/export_pixelfx_skills.mjs`。
> 查詢層：`scripts/theme_combat.gd`（autoload `ThemeCombat`）。

## 一、設計方針

把「每個主題都不一樣」的戰鬥視覺收斂成**資料驅動的槽位表**，避免每加一個主題就改程式：

- 一個主題 = 一組 hero / 11 個特效槽位 / 主色票 accent。
- 特效 key 命名固定：`unit_<theme_id>_<slot>`；元素攻擊：`element_attack_<元素>`。
- `ThemeCombat` 只回答「目前主題的某槽位特效 id」，未註冊回空字串，呼叫端保留舊行為。
- 目前只有 `modern_forest` 启用（`enabled=true`）；其餘 6 主題為**預先建好的框架**，英雄素材尚未製作（`implemented=false`），但特效已提前生成。

## 二、7 個主題與英雄【已廢止／僅留 VFX 相容層，見頂部橫幅】

| 主題 id | 顯示名 | 主色 / 焦點 | 英雄 | 狀態 |
|---|---|---|---|---|
| `modern_forest` | 現代世界 · 森林 | 苔蘚綠 / 風青 | 女劍士 `hero_swordswoman` | 已啟用、已實作 |
| `ember_candle` | 焰燭騎團 | 火焰橙 / 赤金 | 焰燭騎士 `hero_ember_knight` | 框架預置 |
| `void_cult` | 虛空教團 | 虛空紫 / 亮紫 | 虛空術士 `hero_void_mage` | 框架預置 |
| `sunfire_host` | 日輪血金 | 聖金 / 緋紅 | 日輪祭司 `hero_sunfire_priest` | 框架預置 |
| `frost_ice` | 霜寒冰原 | 冰藍 / 冰川白 | 霜寒獵人 `hero_frost_hunter` | 框架預置 |
| `blood_moon` | 血月緋紅 | 緋紅 / 暗紫 | 血月戰士 `hero_blood_warrior` | 框架預置 |
| `venom_forest` | 毒林秘境 | 毒酸綠 / 毒紫 | 毒林遊俠 `hero_venom_ranger` | 框架預置 |

**【以下 7 英雄名冊已作廢（C21），不得出現在任何美術文件名／清單】** 每個英雄綁 3 條技能線 `lines = [近戰, 彈道, 大招]`，由 `SkillRuntime.hero_line(slot_index)` 讀取；未實作的英雄回退目前已實作的女劍士配置，不會破壞現有玩法。

## 三、11 個特效槽位（每主題各一份）

| 槽位 | Owner | 用途 | 接入點 |
|---|---|---|---|
| `mob_bolt` | mob | 普通怪物彈道 | `enemy.gd::_spit()` → `EnemyShot` 貼圖 |
| `mob_special` | mob | 怪物特殊攻擊彈道 | 預留（蜘蛛網／藤鞭／孢子等） |
| `boss_bolt` | boss | Boss 技能彈道 | `enemy.gd::_spit()`（boss kind） |
| `boss_nova` | boss | Boss 大招範圍 | `enemy.gd::_tick_charger()` boss 分支疊播 |
| `crystal_aura` | theme | 水晶光環 | `crystal.gd::_process()` 週期播放 |
| `crystal_attack` | theme | 水晶自動攻擊 | `crystal.gd::play_attack()`（預留上層接入） |
| `crystal_active` | theme | 水晶主動技能 | `crystal.gd::play_active(grant)`，技能樹 grant 對應 |
| `tower_attack` | theme | 箭塔攻擊彈道 | `tower.gd::_physics_process()`，優先於 `tower_arrow` |
| `tower_revive` | theme | 復甦箭塔修復 | `tower.gd::_revive()` |
| `soldier_attack` | theme | 小士兵攻擊 | `guard_soldier.gd` 近戰命中時 |
| `soldier_elite` | theme | 精英士兵技能 | `guard_soldier.gd` `sword_mastery` 精英週期釋放 |

另有 7 個全域元素攻擊：`element_attack_火/冰/雷/毒/光/暗/風`，在 `hero.gd::_wave()` 中當分級與舊技能都沒有對應貼圖時接管彈道視覺。

## 四、素材與調整流程

1. 改 `data/themes_combat.json` 的主題 `slots` 或 `element_attacks`（值是 `[pixelfx source, palette 名]`）。
2. `node tools/build_theme_combat.mjs` 展開成 `data/theme_units.json`。
3. `node tools/export_pixelfx_skills.mjs theme_units` 只重導這批素材並更新 manifest。
4. `python tools/make_theme_contact.py` 產出 `design/vfx-export/theme_units_contact.png` 人工抽檢。
5. 新增主題：在 `themes` 加一筆並補 `data/themes/<id>/campaign.json`；未補戰役前不要設 `enabled=true`。

palette 沿用 `skills.json`／`art-direction.md`：深藍灰、石板藍、苔蘚綠為底，元素色只作局部焦點。

## 四之一、場景氛圍（7 主題 × 5 槽 = 35 個）

在戰鬥特效之外，另建**場景氛圍框架**，讓切換主題時連環境也一起換。資料源 `data/scene_ambient.json`，與戰鬥框架並列由 `ThemeCombat` 載入。

| 槽位 | 層 | 用途 | 代表來源 |
|---|---|---|---|
| `sky` | 全屏 | 天候疊層：落葉／神光／極光／暴雪／暴雨／螢火 | `weather/*`（320×180，add 混合、透明度 0.42） |
| `landmark` | 落地 | 場景地標：營火／火盆／暗焰／日輪／月蝕／孢子 | `fire/campfire`、`fire/brazier`、`holy/sunburst` |
| `portal` | 落地 | 怪物出生口／傳送門 | `spawn/spawn-portal`、`arcane/portal`、`holy/holy-pillar` |
| `rune` | 地面 | 水晶基座符文圈 | `arcane/rune-circle`、`shadow/hex-sigil` |
| `ground` | 地面 | 地面氛圍：雨滴／餘燼／毒霧／霜花 | `water/rain-splash`、`nature/toxic-puddle` |

特效 id 命名 `amb_<theme_id>_<slot>`；播放由 `scripts/scene_ambient.gd`（`SceneAmbient`）按主題鋪設，main 建場時建立、主題切換時重建。素材缺檔自動跳過，不影響戰鬥。

各主題氛圍配色：

| 主題 | 天候 | 地標 | 傳送門 | 地面 |
|---|---|---|---|---|
| `modern_forest` | 落葉（風青） | 營火 | 紫色裂口 | 雨滴（湖水藍） |
| `ember_candle` | 神光（餘燼橙） | 火盆 | 焰色裂口 | 營火 |
| `void_cult` | 極光（虛空紫） | 暗焰 | 直立傳送門 | 紫毒霧 |
| `sunfire_host` | 神光（聖白） | 日輪 | 光柱 | 治療光環 |
| `frost_ice` | 暴雪（冰藍） | 霜爆 | 冰裂口 | 霜花 |
| `blood_moon` | 暴雨（緋紅） | 月蝕 | 緋紅裂口 | 血焰 |
| `venom_forest` | 螢火（毒綠） | 孢子 | 酸綠裂口 | 毒潭 |

重新生成：`node tools/build_scene_ambient.mjs` → `node tools/export_pixelfx_skills.mjs ambient` → `python tools/make_ambient_contact.py`。
總覽圖：`design/vfx-export/ambient_contact.png`（7 行 × 5 槽，已人工抽檢）。

> 注意：`scene_ambient.json` 的主題 id 必須與 `themes_combat.json` 完全一致（毒林是 `venom_forest`，不是 `poison_forest`）；曾因不一致導致 5 個 id 缺失，已修正。

## 五、技能樹 ↔ 水晶特效對應

`ThemeCombat.grant_fx_id(grant)` 把現有水晶樹的機制 grant 映射到水晶特效：

| grant | 對應水晶特效 |
|---|---|
| `skill_shock` / `skill_shock_mastery` / `skill_frost*` / `shatter_nova` | `crystal_active` |
| `skill_wall*` / `crystal_shield` / `aura_heal*` | `crystal_aura` |

呼叫端（技能樹解鎖或事件）用 `crystal.play_active(grant)` 播放；目前是**視覺層**，實際傷害／護盾機制仍走原本 `Meta.has_feature()`。

## 六、驗收（2026-12-22）

- 展開：7 主題 × 11 槽位 + 7 元素 = **84 個 unit**，導出 **84/84 OK、0 FAIL**。
- manifest effects：135 → **219**（清掉一筆簡繁重複的殘留 key）。
- 探針 `tools/theme_combat_probe.tscn`：`themes=7 slots=11 elements=7 missing=[]`，退出碼 0。
- Godot 4.7.2 headless 重新匯入：0 個剖析/腳本錯誤。
- 主場景 180 幀冒烟：無 SCRIPT ERROR（僅既有骨骼警告）。
- 視覺：`design/vfx-export/theme_units_contact.png` 7 行 × 6 代表槽位，已人工抽檢配色差異。
- 場景氛圍：**35/35 OK、0 FAIL**；manifest 219 → **254**；探針 `tools/ambient_probe.tscn`：`themes=7 slots=5 missing=[] placed=5 sky=1 prop=4`，退出碼 0；主場景冒烟 `ambient=5`，無腳本錯誤。

## 七、尚未實作（框架已留介面）

- 6 個預置主題的英雄整圖素材、戰役 campaign.json、怪物/Boss 專屬模型。
- `mob_special`、`crystal_attack` 目前只有特效與播放方法，上層機制呼叫點尚未接。
- 技能樹 grant → 水晶主動技的**實際戰鬥效果**（目前只有視覺）。
