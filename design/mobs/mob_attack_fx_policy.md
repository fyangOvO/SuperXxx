# 小怪攻擊特效對應規範（所有主題通用）

> _surface 生效日：2026-12-25。範圍：所有主題的**普通小怪**（不含精英／Boss／英雄）。
> 來源：`data/vfx/manifest.json`（254 條，pixelfx v0.3.1 MIT + 專案自製）／`scripts/fx.gd`／`scripts/enemy.gd`。

## 一、基本原則

每做出一隻小怪的四動作素材（walk／attack／hurt／dead），**必須同時指定一個攻击特效 ID**，並在接入時由 `Fx.play_sprite_effect()` 或 `ThemeCombat` 彈道播放。特效按**攻擊距離與形态**分兩類，不跨類混用：

| 類型 | 特效來源（manifest 欄位） | 播放方式 | 範例 |
|---|---|---|---|
| **近戰 melee** | `group == "monster"` 且 `owner == "mob"`，非 `slot_kind == "projectile"` | `enemy.gd` 的 `_fx(id, world_pos, ...)`，在命中／撲擊幀觸發 | `mob_claw`、`mob_claw_upgrade`、`mob_hammer_smash`、`mob_ground_slam`、`mob_vine_whip`、`mob_web_upgrade`、`mob_charge`、`mob_stomp` |
| **遠程 ranged** | `group == "theme_units"` 且 `owner == "mob"`，`slot == "mob_bolt"` / `"mob_special"`；命中再加 `mob_bullet_impact` / `mob_ricochet` | `_spit()` 由 `ThemeCombat.current_fx("mob_bolt")` 自動帶入主題彈道；命中特效由投射物／`_fx()` 播放 | `unit_modern_forest_mob_bolt`、`unit_ember_candle_mob_bolt`、`unit_venom_forest_mob_special` |

**禁用誤配**：近戰怪不得用 `*_bolt`／`*_shot`／`mob_bullet_impact` 當起手特效；遠程怪不得用 `mob_claw`／`mob_hammer_smash` 當彈道特效。遠程彈道優先走 `ThemeCombat` 主題槽位，以維持各主題元素色調一致。

## 二、近戰特效選用表（manifest `group=monster`）

| 特效 ID | 名稱／元素 | 適用攻击形态 | 幀數／時長 | 備註 |
|---|---|---|---|---|
| `mob_claw` | 三道爪痕／冰藍 | **野獸爪撲、撕咬**（狼） | 6f／0.375s | 暖白＋石板藍＋冰藍，與森林狼配色同調；**H2 狼已選用** |
| `mob_claw_upgrade` | 野獸·利爪／blood | 蟲群、蜘蛛、蜈蚣近戰 | 8f／0.333s | 血紅爪痕，anchor 偏左下 |
| `mob_hammer_smash` | 重甲·錘擊／earth | 重型近戰砸擊 | 8f／0.333s | 適用重甲／鈍器怪 |
| `mob_ground_slam` | 野豬·震撼／earth | 衝鋒落地震盪 | 8f／0.333s | 野豬 `_trample()` 已用 |
| `mob_charge` | 衝鋒塵煙／earth | 衝刺起手／備援 | 6f／0.375s | `_trample()` 二線回退 |
| `mob_stomp` | 踐踏／earth | 重型踩踏 | 8f／0.5s | 入場／重擊 |
| `mob_vine_whip` | 藤妖·鞭擊／poison | 藤鞭、觸手 | 8f／0.333s | 藤妖已用 |
| `mob_web_upgrade` | 蛛后·纏網／poison | 近距離吐網／束縛 | 8f／0.333s | 蜘蛛遠程吐網已用，近戰束縛亦可 |

## 三、遠程特效選用表（manifest `group=theme_units`）

| 主題 theme | 普通彈道 `mob_bolt` | 特殊彈道 `mob_special` | 元素 |
|---|---|---|---|
| `modern_forest` | `unit_modern_forest_mob_bolt` | `unit_modern_forest_mob_special` | poison |
| `ember_candle` | `unit_ember_candle_mob_bolt` | `unit_ember_candle_mob_special` | fire |
| `void_cult` | `unit_void_cult_mob_bolt` | `unit_void_cult_mob_special` | shadow |
| `sunfire_host` | `unit_sunfire_host_mob_bolt` | `unit_sunfire_host_mob_special` | holy |
| `frost_ice` | `unit_frost_ice_mob_bolt` | `unit_frost_ice_mob_special` | ice |
| `blood_moon` | `unit_blood_moon_mob_bolt` | `unit_blood_moon_mob_special` | blood |
| `venom_forest` | `unit_venom_forest_mob_bolt` | `unit_venom_forest_mob_special` | poison_acid |
| `modern_street`（1.1，11 槽全註冊） | `unit_modern_street_mob_bolt` | `unit_modern_street_mob_special` | fire |

> 街道 1.1 已補齊全 11 槽（`data/themes_combat.json`／`data/theme_units.json`／`data/vfx/manifest.json`）：`mob_bolt` 琥珀曳光、`mob_special` 燃燒瓶火柱、`boss_bolt`／`crystal_*`／`tower_*` 冷青電脈衝、`soldier_*` 琥珀警棍連擊；`data/themes_combat.json` 中 `modern_street.enabled=false`（尚未解禁），`ThemeCatalog` 亦未把街道設為可選。

命中可疊 `mob_bullet_impact`（冰白彈著）／`mob_ricochet`（雷電跳彈）；酸液／孢子／毒網類可用 `mob_spore_burst`、`mob_acid_puddle`、`mob_web_upgrade`。

## 四、第一主題（1.0 森林 `modern_forest`）對應

| 怪物 | 攻擊類型 | 特效 ID | 狀態 |
|---|---|---|---|
| `wolf` | 近戰爪撲 | **`mob_claw`** | ✅ v2 四表已覆蓋接入，`enemy.gd` 已改 |
| `boar` | 近戰衝鋒 | `mob_ground_slam`（回退 `mob_charge`） | 現役 |
| `bison` | 近戰衝撞 | `mob_charge`／`mob_stomp` | 現役 |
| `swarm` | 近戰撕咬 | `mob_claw_upgrade` | 現役 |
| `spider` | 遠程吐網＋近戰 | `mob_web_upgrade` | 現役 |
| `centipede` | 近戰撕咬 | `mob_claw_upgrade` | 現役 |
| `flower` | 遠程孢子弹 | `mob_spore_burst` + `unit_modern_forest_mob_bolt` | 現役 |
| `vine` | 近戰藤鞭 | `mob_vine_whip` | 現役 |

### 街道 1.1（2 隻已入庫，詳見 `design/mobs/modern_street/street_roster.md`）

| 怪物 | 攻擊類型 | 特效 ID | 狀態 |
|---|---|---|---|
| `barricade_bruiser`（打手） | 近戰路障重砸 | `mob_hammer_smash`（scale 0.6） | ✅ `enemy.gd` 已接入 |
| `rooftop_thrower`（槍手） | 遠程投擲／射擊 | `mob_spore_burst` 起手 + `unit_modern_street_mob_bolt`（`ThemeCombat` 自動帶入） | ✅ 彈道槽已註冊；待 `enemy.gd` 指定街道起手特效 |

## 五、新小怪交付檢查清單

1. 四動作表（walk／attack／hurt／dead）尺寸／幀數／基線與 `enemy.gd` 對齊。
2. 宣告攻擊類型 `melee`／`ranged`，並由上表選定特效 ID；若需新特效，先註冊進 `data/vfx/manifest.json`（`enabled: true`、`owner: "mob"`、`group` 正確）並重新匯入貼圖。
3. 近戰：在 `_hit_target()`／`_tick_hero_contact()` 命中分支呼叫 `_fx(<id>, world_pos.lerp(target.world_pos, 0.65), Color.WHITE, 1.0)`；遠程：走 `_spit()` + `ThemeCombat.current_fx("mob_bolt")`／`"mob_special"`。
4. 近戰特效縮放建議 **0.55–0.65**（96px 原幀→約 53–62px，不超過角色可讀高度一半），落點在角色**身前胸口／前爪高度**，不可飄到頭頂或整塊蓋住角色；狼的實作見 `_wolf_fx_pos()`（腳底 Iso 螢幕正上約 48px＝world `(-1.5,-1.5)`，再沿撲擊方向前推 0.4 world）。遠程彈道沿用 `ThemeCombat` 錨點；alpha 淡出與 `Fx.flash_node()` 白閃不衝突。
