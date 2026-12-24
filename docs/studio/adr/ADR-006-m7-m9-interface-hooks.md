# ADR-006 · M7 水晶主動技／M9 商店的介面掛點、模態優先序與 E-9／E-10

- 狀態：**已接受（Accepted，含 3 項知識缺口；原待裁定項 B-1 已由用戶裁定：`C` 鍵 ＋ HUD 水晶技能按鈕）** · 2026-12-24
- 決策者：engineering-lead（程基岩）　·　上游：`docs/studio/gdd/crystal-active-skills.md`（§3.1／§4.1–4.3／§五／§六）、`docs/studio/gdd/economy-shop.md`（§3.1–3.4／§四／§五／§六）、`docs/studio/02-art-bible-v2.md` §8.8（E-9／E-10）
- 影響檔案（目標）：`scripts/crystal.gd`、`scripts/theme_combat.gd`、`scripts/main_input.gd`、`scripts/main.gd`、`scripts/main_campaign.gd`、`scripts/main_panels.gd`、`scripts/skill_runtime.gd`、`scripts/tower.gd`、`scripts/hero.gd`、`scripts/hero_rig.gd`、`scripts/fx.gd`、`scripts/enemy.gd`、`scripts/guard_soldier.gd`；新增 `scripts/crystal_active.gd`、`scripts/shop_panel.gd`、`scripts/shop_logic.gd`、`data/skills/crystal_active.json`
- 關聯：`ADR-002`（10 主題統一 `theme_id` → `grant_fx_id` 的 `DEFAULT_THEME` 回落）、`ADR-003`（`begin_run()` 重置點）、`ADR-004`（`verify_asset_manifest.py` 的 L1 檢查承接 E-9 的表格防漂移）、`ADR-005`（`hero.gd`／`enemy.gd` 拆分與本 ADR 的落點：**拆完再改功能**，I-26）

---

## 1. 上下文（讀碼與實測）

### 1.1 M7 現況：管線缺三段，不是「差一個按鍵」

| 缺口 | 證據 | 後果 |
|---|---|---|
| **不結算** | `crystal.gd:128` 註解自述「只播視覺，機制由呼叫端自行結算」；`play_active(grant)`（`:129-134`）只做 `SkillFx.play()` ＋ `Fx.impact()` | 5 技能（震盪波／冰封／晶壁／守衛／狂熱）目前**沒有任何一條會造成實際效果**；`data/talents/crystal.json` 的 5 條技能線 `implemented=true` 但效果是空的 |
| **無冷卻／無狀態** | `grep cd_left\|gcd\|active_effect scripts/` = 0 命中 | GDD §4.1 的狀態機（`cd_left[5]`、`gcd_left`、`active_effect`）完全沒有宿主 |
| **映射缺 4 個 grant** | `theme_combat.gd:161-174` 的 `match` 只列 `skill_shock*`、`skill_frost*`、`skill_wall*`、`crystal_shield`、`aura_heal*`、`shatter_nova`；**`skill_guard`／`skill_guard_mastery`／`skill_frenzy`／`skill_frenzy_mastery` 落進 `_:` 回空字串** | 這兩個技能即使接上結算，也**沒有特效 id**（`play_active` 會 `return`，玩家看到的是「按了沒反應」）——即 GDD §五 E-5 描述的情境 |
| **無輸入** | `main_input.gd:12-77` 的 `match key` 只有 SPACE/R/I/K/H/Q/E/F/G/V/1–7，**沒有 `C`**；`main_input.gd:18` `if not (event is InputEventKey)` → **滑鼠點擊根本不經過這條路**；`crystal.gd`（`extends Node2D`）**零輸入處理**（`grep _input\|input_event\|_gui_input` = 0） | 「點水晶」不是「加一個 handler」而是「要新開一條命中層」，且**與 hero 左右鍵攻擊衝突**（`hero.gd` 左右鍵共用攻擊冷卻）→ 見 §7 B-1 |
| **模態鎖沒蓋到技能** | `main_input.gd:44-46` 只擋 `side_open`；`skill_runtime.cast()`（Q/E/R）在 `cards.visible`／`event_panel.visible` 時**照樣施放**（`main_panels.gd:40-61` 的 `modal_lock_active()` 根本沒被呼叫） | 債-09 既存缺陷；M7 還要再加一個施放入口、M9 再加一個模態（商店）→ 現在不修，之後會變成「卡片開著還能放技能」的既成事實 |

> 命名風險：`skill_runtime.gd` 是**英雄的 13 條 progression／64 skills**（`data/skills.json`），與 M7 的「水晶 5 技能」是兩套不同系統。本 ADR 刻意把新物件命名為 **`crystal_active.gd`／`class_name CrystalActive`**，不叫 `active_skill_runtime.gd`，避免與 `skill_runtime` 混讀。

### 1.2 M9 現況：金幣鏈完整，商店完全不存在

| 事實 | 出處 |
|---|---|
| `run_gold` 是 `main.gd` 的欄位，只在 **4 個地方**被碰 | 宣告 `main.gd:37`、開局 `:60`（`run_gold = _campaign.start_gold()`）、HUD `:113`、產金 `:177` |
| 產金公式（**GDD 明令不改**） | `main.gd:177` `run_gold += int(roundf(enemy.xp_reward * 0.5 * _gold_multiplier()))`；`_gold_multiplier()` `:186-192`（`gold_drop` + `gold_drop_1` +0.20 + `gold_drop_2` +0.35，上限 1.85） |
| 開局金幣 | `main_campaign.gd:13-19` `start_gold()`（`Balance.value("start_gold")` + `start_gold_1/2`）；`:50` 於 `begin_run()` 寫入 → **每局（12 波）重置** |
| 清波排程**目前硬接在卡片上** | `main.gd:233-245` `_on_wave_cleared()` 尾行直接 `cards.show_cards(...)`；事件在 `main.gd:262-264`（`_on_card_picked` 內 55% 擲骰 → `event_panel.show_event`）→ **沒有可插商店的空隙，要改排程** |
| 塔沒有局內增幅欄位 | `tower.gd` 的 `_damage`／`_fire_rate` 是私有欄位（`:21-22`），有 `reset()`（`:197`）可清，但**沒有 `run_boost`** |
| `run_factor` 現成 | `data/themes/*/campaign.json:16-21` `"run_hp_multipliers": [1.0, 1.35, 1.7, 2.1]` |
| `shop_panel.gd` 不存在 | `scripts/` 無此檔（GDD §六 也標「待建」） |

### 1.3 E-9 實測：8 幀不是「多了特效」，是**另一份重複的半幅**

`assets/sprites/hero_dead_*.png` 全部 **4096×576**，`hero.gd:479-486` 的 `_frame_count()`（height 576 > `HIRES_MIN_HEIGHT` 512 → `frame_px = 512`）→ **hframes = 8**。逐幀像素比對（`hero_dead_S.png`，8 幀 × 512×576，灰度平均絕對差）：

```
frame0 vs frame4 = 0     frame1 vs frame5 = 0
frame2 vs frame6 = 0     frame3 vs frame7 = 0
```

**後 4 幀與前 4 幀逐像素完全相同**。於是 `ACTION_FPS["dead"] = 10.0`（`hero.gd:17`）→ 8 幀 / 10fps = **0.8 s**，其中後 0.4 s 是「倒地動畫重播一遍」= 玩家的體感「站起再倒」。

同法掃過全部 6 個動作（S 向）：

| 動作 | 幀數 | 前半 vs 後半平均差 | 判定 |
|---|---:|---:|---|
| `hero_idle_S.png` | 8 | **0** | ⚠ **實測更正（art-director，2026-12-24；我用 Pillow 逐幀 md5 復算確認）**：不是「後半＝前半」，是 **8 幀全部相同**（S＝`ecd26958` ×8、SE＝`3e690e86` ×8）→ **idle 是靜幀**：沒有動畫就沒有週期，「0.67 → 1.33 s」「截 4 幀變 2 倍速」兩個說法**一併作廢**。截幀是無效操作 → `debt-idle-cycle` **關閉為非問題**，改記「idle ＝ 靜幀」既有缺陷（`art-bible` §8.5）；真解＝美術重製 4 幀呼吸循環（`04-asset-spec` A-10／P2，1.0 人日；若輸出 2048×576，`_frame_count()` 自動得 **4**，**工程零改動**） |
| `hero_walk_S.png` | 8 | 20 | 8 幀各異，正常 |
| `hero_attack_S.png` | 8 | 17 | 正常 |
| `hero_attack_wave_S.png` | 8 | 17 | 正常 |
| `hero_hurt_S.png` | 8 | 20 | 正常 |
| `hero_dead_S.png` | 8 | **0** | **重複半幅 → 必須截到 4 幀** |

**關鍵工程細節（與 art-bible §8.8 的括號寫法不同，須以本條為準）**：art-bible 寫「按 4 幀播（**或 `hframes=4`**）」。**不能設 `hframes=4`**——4096/4 = 1024，每幀會變成寬 1024 的「半幀＋半幀」，直接切錯圖。`hframes` 必須留 8（幀寬 512），要截的是**可播螢幕數**。

### 1.4 E-10 現況：三份閃光實作、零個開關

| 實作 | 位置 | 峰值／時長 | 作用對象 |
|---|---|---|---|
| `HeroRig.flash(peak := Color(2.4,2.4,2.4), duration := 0.16)` | `hero_rig.gd:378-386` | 寫死 2.4／0.16 | 走訪 `_parts`（body ＋ 武器層 ＋ 8 裝扮層 ＋ 分件），**每個 Sprite 各建一條 tween** |
| `Fx.flash(sprite: Sprite2D)` | `fx.gd:270-275` | 寫死 2.2／0.04+0.14 | 單一 Sprite2D |
| 表內烘焙 | 各 `*_hurt.png`／`enemy_*_hurt.png` | — | 美術層（art-bible §8.8 E-10 要讓它退場） |

呼叫點：`hero.gd:650`（`_rig.flash()`）、`enemy.gd:861`（`Fx.flash(_sprite)`）、`guard_soldier.gd:124`（`_rig.flash(Color(1.7,2.0,2.4), 0.1)`）。**三處峰值三個值。**

三個實際問題：
1. **峰值無單一來源**（2.4／2.2／1.7/2.0/2.4）→ 無法做「閃光強度」設定。
2. **無「閃光關」開關**：`grep setting\|volume\|flash scripts/meta.gd` = 0 命中 → `meta.cfg` 裡沒有任何設定項（音量在 `sfx.gd:49` 有 `BASE_DB` 常量，但設定值本身存在**另一個檔**）。
   > **本節初版有誤，此處更正**：初版說「整個專案沒有任何 settings 儲存」，是只 grep 了 `meta.gd` 的結論。實際 **`user://ui.cfg` 存在**（`cover_screen.gd:7`、`cover_info_panel.gd:9`，既有 section `audio/muted`、`story/*`；設定頁 `cover_info_panel.gd:176-194 _build_settings()` 已有一顆靜音鈕）——由 art-director 的 `03-accessibility-spec.md` §3.3（C-4）指出，並已補記到 `03-architecture.md` §7.1。因此 E-10 的「閃光關」**有可落腳的地方**：`user://ui.cfg` 新增 `[access]` section，見 §2 D-7 修正 A-1。
3. **連擊堆疊 tween**：`take_damage` 每次命中都 `create_tween()`，8 個 part × 每次命中 ＝ 每擊 8 條 tween；前一條不 kill 就疊上去，`modulate` 互相覆寫 → 高頻受擊時閃光會「搶」到結束後殘留半亮。

---

## 2. 決策

### D-1（M7）新增 `scripts/crystal_active.gd`：`CrystalActive`，宿主是 `main.gd`

```gdscript
class_name CrystalActive
extends RefCounted
# 由 main.gd 持有：var crystal_active: CrystalActive
# 構造：CrystalActive.new(hero, crystal, balance_ref, meta_ref)  # 全部顯式注入，不 get_node
```

職責（單一責任：**5 技能的局內狀態與原子判定**）：
- 資料：`cd_left: Dictionary`（5 個 `skill_id` → 剩餘秒）、`gcd_left: float`、`active_effect: String`（`""` = 無持續型在場）、`selected: String`（武裝槽目前裝的 `skill_id`）、`plans: Array[Dictionary]`（波間預選方案，GDD §3.4）。
- 方法：`tick(delta)`（由 `main._process` 呼叫；**波間也 tick**，GDD §3.2「冷卻在波間結算時繼續倒數」）、`cast(skill_id) -> bool`、`begin_run()`（重置）、`selected_cd_left() -> float`（HUD 讀）。
- 常數全來自 **`data/skills/crystal_active.json`**（新檔，`format_version: 1`）＋ `Balance`；**`crystal.gd` 內不得出現任何技能數值**（GDD §3.5 明文）。

**`cast()` 的順序（固定，不可調）**：
```
1) if host._panels.modal_lock_active(): return false      # 模態鎖（見 I-30）
2) if gcd_left > 0.0: return false                        # G-1 全局 GCD 0.80s
3) if active_effect != "" and 該技能為持續型: return false  # G-2 同時最多 1 個持續型（震盪波無視）
4) if cd_left[skill_id] > 0.0: 提示「就緒倒數」並 return false
5) cd_left[skill_id] = CD_eff; gcd_left = GCD; active_effect = skill_id（若持續型）
6) crystal.play_active(grant)          # 既有入口不動：特效仍在 crystal 裡
7) settlement.dispatch(skill_id)       # ← 新的：實際結算（見 D-2）
8) 寫日誌 active_skill_cast
```
**為什麼結算放在 `play_active` 之後**：`crystal.gd:129-134` 的語義是「只播視覺」，GDD §六 也要求「保留特效播放」；把結算留在 `CrystalActive` 而不是塞回 `crystal.gd`，可以讓 `crystal.gd` 維持 246 行不被污染，而且**特效與結算各自可單獨探針**。

**結算分派表與 FX 映射表分離**：`theme_combat.gd::grant_fx_id()` 只管「這 grant 播哪個特效」（缺映射仍可播 fallback）；`CrystalActive` 的 `SETTLE` 表管「這 skill_id 結算什麼」（缺映射 → 只播特效不結算，向前相容 GDD §六）。**GDD §五 E-5 的「結算照常執行、特效缺失不得造成技能失效」由這個分離直接滿足。**

### D-2（M7）`theme_combat.gd:161-174` 補 4 個 grant 映射

| `grant` | 新增映射 | 依據 |
|---|---|---|
| `skill_guard`、`skill_guard_mastery` | `unit_%s_crystal_active`（`DEFAULT_THEME`） | GDD §六「需補 `skill_guard*`／`skill_frenzy*` 的 `grant_fx_id()` 映射（缺省回 `crystal_active`）」 |
| `skill_frenzy`、`skill_frenzy_mastery` | 同上 | 同上 |

`_` 分支維持回空字串（既有契約：未註冊回空字串，呼叫端保留舊行為）。`DEFAULT_THEME` 沿 `ADR-002` 的 10 主題統一後由 `ThemeCatalog` 決定，**此處不硬寫主題字串**（既有 `:163-172` 已用 `% DEFAULT_THEME`，沿用）。

### D-3（M7）輸入：先落 `C` 鍵；「點水晶」不自行發明手勢

- `main_input.gd` 的 `match key` 新增 `KEY_C:` → `if host.crystal_active != null and not side_open: host.crystal_active.cast(host.crystal_active.selected)`。放在 `KEY_F/G/V` 區塊旁（同一類「玩家主動技」）。
- **`C` 鍵與既有鍵位零衝突**（`match key` 現有集合：SPACE/R/I/K/H/Q/E/F/G/V/1–7）。
- **「點水晶」→ 改為 HUD 水晶技能按鈕（用戶裁定，2026-12-24；BLK-4 已解）**：`main_input.handle()` 第 18 行硬性只吃 `InputEventKey`，滑鼠根本不經過；而 hero 的左右鍵都被攻擊佔用（`hero.gd` 共用攻擊冷卻）——**任何自創滑鼠手勢都會踩到走位或攻擊**。裁定為：
  - **(1) `C` 鍵**（鍵盤，GDD §3.4 的原建議鍵位）→ `host.crystal_active.cast(selected)`；
  - **(2) HUD 水晶技能按鈕**（新增控件）：`hud.gd` 加一顆按鈕，顯示武裝中的技能（圖標 ＋ 技能名 ＋ 冷卻數字/冷卻環），點擊 → **同一個 `crystal_active.cast(selected)` 入口**（與 `C` 鍵共用，不是第二條路徑 → 保證 I-27 的原子判定只有一個入口）。
  - **`cast_from_click()` 保留但不綁任何滑鼠手勢**（只是 `cast(selected)` 的別名，供 HUD 按鈕與未來的 `crystal_hit.gd` 命中層呼叫）；**`scripts/crystal_hit.gd` 本輪不建**。
  - **HUD 按鈕的三重編碼（不只靠顏色）**：① 徽章圖標 ＋ ② 技能名文字（就緒時顯示「就緒」，冷卻中顯示「冷卻 Ns」）＋ ③ 冷卻環／進度（`TextureProgressBar` 或 `_draw` 冷卻環，隨 `cd_left` 變化）。**禁用態**：冷卻未到、GCD 中、已有持續型在場、或 `modal_lock_active()` 為真時 → `disabled = true` **且**文字明示原因（「冷卻 12s」／「互斥中」／「先關閉面板」）；**不得只把按鈕變灰**（可訪問性 §6 三重編碼）。
  - ⚠ **圖標層的現況（實測，不能假裝有）**：`data/talents/crystal.json` 的 5 個技能節點 `icon` 全是**通用 key `"skill"`**，而 `assets/ui/talent/` 下**沒有 `skill.png`**（`TalentStyle.tex()` 找不到就回 `null`，`talent_chart.gd:1019` 的 `if icon != null` 直接跳過 → **星盤上這 5 個技能節點目前就是不畫圖標的**）。因此：
    - 立即可用：沿用已存在的 **`assets/ui/talent/badge_act.png`**（「主動技」徽章）當 HUD 按鈕的通用圖標 → 零新素材。
    - **5 個技能之間目前無法靠圖標區分**（全靠技能名文字 ＋ 冷卻環）→ 若要「一看圖標就認得技能」，需美術補 5 張專屬圖標並在 `data/skills/crystal_active.json` 給 `icon` 欄位；在此之前**不要把「圖標可區分技能」寫進任何驗收條**。
    - 這一條同時解釋了為什麼 GDD §2.3 的「三重編碼」在 M7 只能達到「徽章 ＋ 文字 ＋ 環」而**不是「專屬圖標 ＋ 文字 ＋ 環」**。
  - `cast()` 回 `false` 時 HUD 按鈕**抖一下並寫提示**（沿用 `hud.set_hint()` 的既有格式），不做音效懲罰。
  - **`04-ux-spec.md` §4.3 落盤後的補充（2026-12-24 晚，§7.1 對接表）**：
    - InputMap action 名：**`crystal_active`（預設 `C`）**，與 `panel_shop`（`B`）一起進 34 條清單（ux-spec §3.1；修正 A-2 已結項）。
    - 按鈕 `pressed` 與 `crystal_active` action 都指向 **`main._try_cast_active()` 單一入口**（ux-spec U-7）；`cast_from_click()` 保留但不算第二條路徑。
    - 按鈕標籤由 `Access.bind_label("crystal_active")` 生成（ux-spec §3.6／U-8）→ 玩家改鍵後標籤跟著改。
    - 按鈕 `mouse_filter = STOP`、位置與尺寸照 ux-spec §4.3（右下）；`disabled` 的四種原因文字（就緒／冷卻 Ns／互斥中／先關閉面板）照 ux-spec §4.3 表。
    - ⚠ **硬前置 U-1**：`hero.gd:237-239` 用全域 `Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)`，**不看事件是否被 UI 吃掉** → 點按鈕的同一幀英雄仍會揮一刀。先落 `S0-14`（`hud.is_pointer_over_ui()` ＋ hero 短路）、再寫 `S4-11`（見新增不變量 I-33）。

### D-4（M9）新增 `scripts/shop_logic.gd`（純邏輯）＋ `scripts/shop_panel.gd`（UI）

| 檔 | 型別 | 職責 |
|---|---|---|
| `shop_logic.gd` | `RefCounted`，`class_name ShopLogic` | 白名單 6 類；`price_final = round(price_base × run_factor[run] × (1 − discount))`；`discount = max(0.25 shop_discount_2, 0.15 shop_discount_1, 0)`（**取最大不疊加**）；`stock_slots() = 4 + (1 若 shop_stock)`；`roll(wave, seed, meta_features, crystal_broken, has_barracks, inventory_count) -> Array[Dictionary]`（**用種子 RNG，同波同結果**；`crystal_heal`／`reinforce` 各保底 1 位）；`can_buy(item, run_gold, wave_counts) -> {ok, reason}`（`reason` 是文字不是顏色 → 三重編碼）；`buy()` 原子扣款 |
| `shop_panel.gd` | `Control`，`class_name ShopPanel` | 形狀照 `event_panel.gd`（既有模態範式）；`show_shop(items)`／`is_showing()`／`closed` 訊號；沿用 `UiTheme` 字體分層；**不持有 `run_gold`**（讀 `host.run_gold`，寫入只透過 `ShopLogic.buy()` → `host.run_gold` 單一出口） |

**排程（依 GDD v1.1 §4.4 裁定 R-1 修正 —— 商店不再進強制隊列）**

> **修正說明（2026-12-24，GDD `crystal-active-skills.md` §4.4 R-1 落定後）**：本 ADR 初版把商店寫成「事件未命中時的自動排隊模態」（`_on_card_picked` 第二個 `return`）。GDD 收斂後的裁定是：**強制模態最多 1 個／波（卡片恆開；55% 事件命中即 `return`）**，**商店是 PREP 狀態下玩家主動開啟的可選覆蓋層**（`B` 鍵或 HUD「商店」按鈕），**不排隊、不強制、不與事件互斥**。本節據此改寫；`_on_wave_cleared`／`_on_card_picked` 的既有結構**完全不動**（比初版更省）。

```
_on_wave_cleared():   # 既有，一字不改
_on_card_picked():    # 既有，一字不改（55% 事件 → return）
# 新增（只在 PREP 生效，且不插入上面兩支）：
main_input: KEY_B → if state == PREP and not modal_lock_active(): shop_panel.open()
hud:        商店按鈕 → 同一入口（可訪問性：按鈕 + 可重映射 action `panel_shop`）
shop_panel.open():  items = ShopLogic.roll(current_wave, seed, ...)；顯示；Esc/繼續 → close()
```
**I-30 的精確表述因此改為**：「同波最多 1 個**強制**模態（卡片／事件）；商店與水晶技能預選是**可選／非模態**控件，但**開啟期間必須計入 `modal_lock_active()`**（否則玩家能在商店開著時讓英雄到處走）」。

### D-5（M9）`tower.gd` 增 `run_boost`

新增 `var run_boost: Dictionary = {}`（`{"damage": 1.0, "fire_rate": 1.0}`）＋ `apply_run_boost()`（在 `_apply_modules()` 之後乘上）＋ `reset()`（`:197`）清空。
**不變量**：`run_boost` **不得寫回 `data/` 或 `Meta`**，不得改 `_apply_modules()` 的模組計算（P3「塔模組開局鎖定」不被商店繞過）；`shop_tower_boost` 對同一座塔本局最多 1 次（`ShopLogic` 記 `boosted_towers: Dictionary`）；目標塔癱瘓時立即 `_revive()`。

### D-6（E-9）`ACTION_PLAY_FRAMES` 表 ＋ `_advance_action()` 截幀，**不動 `hframes`**

```gdscript
# hero.gd
const ACTION_PLAY_FRAMES := {"dead": 4}   ## 8 幀圖集後半等於前半（實測差 = 0），只播前 4 幀

func _play_frames(action: String) -> int:
    return int(ACTION_PLAY_FRAMES.get(action, 1 << 20))   # 未列者不截

func _advance_action() -> void:
    if _sprite == null or _sprite.hframes <= 1: return
    var last: int = mini(_sprite.hframes, _play_frames(_action)) - 1
    _set_frame(mini(int(_action_time * _action_fps), last))
```
- `_frame_count()` **不改**（它決定 `hframes = 8`，決定幀寬 512）；`_tick_dead`／`_play_action` 不改。
- 效果：`dead` 0.4 s 播完即停在末幀（`_action == "dead"` 之後 `_play_action` 直接 `return true`，`:291-292`，不會被其他動作打斷）→ 「站起再倒」消失。
- **防漂移**：`ADR-004` 的 `tools/verify_asset_manifest.py` 加一條 L1 檢查——對每張 8 幀英雄圖集比對「後半 vs 前半」，輸出 `duplicate_halves: [...]`；若清單含 `dead` 而 `ACTION_PLAY_FRAMES` 沒有 `dead: 4`（或反之）→ **非零退出**。⚠ 修正：`idle` 也在清單裡，但它其實是「8 幀全同」（不是後半重複）→ 檢查規則明寫「`idle` 豁免」仍成立；另實測 `attack`／`attack_wave` 是**回文 5 幀**（f0=f7、f1=f6、f2=f5），不會被這條命中。
- **`idle` 本 ADR 不改（截幀方案已被 art-director 否決）**：實測 8 幀 md5 全同＝靜幀（見 §1.3 表更正）→ `debt-idle-cycle` 關閉為「非問題」；真解是重製 4 幀循環（A-10／P2）。工程側**不動 `IDLE_FPS`、不加 `ACTION_PLAY_FRAMES["idle"]`**。

### D-7（E-10）閃光收斂到 `Fx.flash_node()` 單一入口，峰值唯一來源

```gdscript
# fx.gd
var flash_scale := 1.0            ## 0.0 = 閃光關；1.0 = 預設峰值 Color(2.4,2.4,2.4)
const FLASH_PEAK_DEFAULT := 2.4

func flash_peak() -> Color:
    if flash_scale <= 0.01: return Color.WHITE
    var v := 1.0 + (FLASH_PEAK_DEFAULT - 1.0) * clampf(flash_scale, 0.0, 1.0)
    return Color(v, v, v)

func flash_node(node: CanvasItem, duration := 0.16) -> void:
    if node == null: return
    var peak := flash_peak()
    if peak == Color.WHITE: return                       # 「閃光關」：連 tween 都不建
    var prev: Tween = node.get_meta("_flash_tween", null)
    if prev != null and prev.is_valid(): prev.kill()     # 殺掉上一條，防連擊堆疊
    node.modulate = Color.WHITE
    var t := node.create_tween()
    t.tween_property(node, "modulate", peak, duration * 0.25)
    t.tween_property(node, "modulate", Color.WHITE, duration * 0.75)
    node.set_meta("_flash_tween", t)
```
- 三處呼叫統一：`hero.gd:650` → `Fx.flash_node(self)`（`modulate` 在 `CanvasItem` 上會**乘算傳染給子孫** → 一次覆蓋 body ＋ 武器覆蓋層 ＋ 8 個裝扮層）；`enemy.gd:861` → `Fx.flash_node(_sprite)`（沿用 `Fx.flash` 的目標，補上 kill 與開關）；`guard_soldier.gd:124` → `Fx.flash_node(self, 0.1)`。
- `hero_rig.gd::flash()` **保留簽名**（`ADR-005` I-22 公開面凍結）但改為薄轉發：`func flash(peak := Color(2.4,2.4,2.4), duration := 0.16): Fx.flash_node(self, duration)`——舊呼叫端不會斷，`peak` 參數從此不再生效（`guard_soldier.gd:124` 的 `Color(1.7,2.0,2.4)` 一併收斂）。
- **峰值只從 `Fx.flash_scale` 來**。設定值的來源是 **`user://ui.cfg` 的 `[access]` section**（既定事實：`cover_screen.gd:7`；`03-accessibility-spec.md` §3.4 定 key 表），由 **第 12 個 autoload `Access`** 讀寫（`03-accessibility-spec.md` §4 I-01）。本 ADR 只做兩件事：① 建立執行期 choke point `Fx.flash_scale`（預設 1.0）；② 不改 `Meta` 存檔版本（`ADR-003` 凍結 v2）、不新建第三個設定檔。**接線方式**：`Access` 初始化的最後一行呼叫 `Fx.flash_scale = Access.flash_scale()`（0..1），此後 UI 改設定 → `Access` 發 `changed` → 再賦值一次。**本 ADR 的程式在 `Access` 尚未存在時即可獨立上線**（欄位預設 1.0），這是刻意的最少耦合。art-director 已在 `Access` 的 API 最小集補 `flash_scale() -> float`（回 `1.0` 或 `0.0`），並寫進她的 §4 I-01：`_ready()` 最後一行 `Fx.flash_scale = flash_scale()`、`changed("flash_enabled")` 再寫一次。**`Access` 寫 `Fx` 的欄位是她「零下游依賴」的唯一例外**（只寫資料、不呼叫方法、不建節點）——我接受這個例外，因為它把 choke point 留在 `Fx` 而不是散到呼叫端。

**`hurt` 圖集自帶提亮 → 二次提亮要擋（art-director 實測 +78%~+83%，`ACTION_FPS["hurt"]=12`）**：`Fx.flash_node()` 是全域通用工具，**不該知道 hero 的 `_action`**（耦合方向錯）；所以守衛放在**呼叫端**：`hero.gd:650` 改成 `if _action != "hurt": Fx.flash_node(self)`（1 行）。等美術重烘 `hurt`（f1–f3 提亮歸零，`04-asset-spec` P1）後移除這 1 行。同一幀只有**一個**提亮來源。順帶：`Fx.flash_node()` 內建 **0.33 s 最小間隔**（≤3 次／秒，`art-bible` §6.4），由 `fx.gd` 自持一個 `_last_flash_ms`——這條在 `flash_scale = 0` 時不影響（本來就不建 tween）。

---

## 修正記錄（Amendment，2026-12-24 評審期內）

| # | 修正 | 起因 | 影響條文 |
|---:|---|---|---|
| **A-1** | **接受第 12 個 autoload `Access`**（`scripts/access.gd`，唯讀 `user://ui.cfg`，零下游依賴）；`Fx.flash_scale` 的寫入方是它；`03-architecture.md` §1.2 已補述、§7.1 補記 `user://ui.cfg`　→　**已由用戶裁定採納（2026-12-24）：`Access` autoload ＋ `user://ui.cfg[access]`，控制清單 C-19 生效** | `03-accessibility-spec.md` §3.3 C-3／C-4、§4 I-01（art-director 指出 engineering-lead 需補記） | D-7 尾段改為「設定來源 = `ui.cfg[access]`」；`ADR-005` I-23 的「不新增 autoload」限定為**拆分範圍內**的約束（見 `03-architecture.md` §1.2 末註）；控制清單 C-04 改寫 |
| **A-2** | **M7 的 `C` 鍵必須在 InputMap 遷移中成為一個 action**（`crystal_active`） | 該規格 v1.0 的 action 清單沒有水晶主動技 —— 兩份文件在這一格對不上 | **✅ 已結（art-director 2026-12-24 更新）**：I-09 逐條列舉實為 **32** 條（「20」是 v1.0 粗數，已寫更正說明）→ 補 `crystal_active`(C) 33 → 補 `panel_shop`(B) 34。**終值 34 條**（與 ux-spec §3.1 同口徑）；D-3 的落點不變（`main_input.gd`），實作與 I-09 的 7 個改點一起做 |
| **A-3** | ~~`03-accessibility-spec.md` 未覆蓋「點水晶」手勢~~ | ~~B-1 仍成立~~ | **✅ 已結（closures）**：GDD §4.4 R-2 撤回「點水晶」手勢、用戶裁定 `C` 鍵 ＋ HUD 按鈕 → **`crystal_active_mouse` 不新增**（HUD 按鈕是 `Control` 吃滑鼠事件、與 `C` 鍵同一支入口）；art-director 已在 I-09 的 `crystal_active` 註記此事 |
| **A-4** | **按 GDD §4.4 R-1／R-2 改寫排程與手勢**：商店從「自動排隊模態」改為「PREP 可選覆蓋層（`B`／HUD 按鈕，不排隊、不與事件互斥）」；`_on_wave_cleared`／`_on_card_picked` **完全不動**；I-30 改為「最多 1 個**強制**模態 ＋ 商店開啟期間仍計入 `modal_lock_active()`」；「點水晶」正式撤回（`C` 鍵 ＋ HUD 按鈕） | GDD `crystal-active-skills.md` §4.4 R-1／R-2（design-strategist，2026-12-24，工作區已落盤未提交）；用戶對 BLK-4 的裁定與之相同 | D-3、D-4、I-30、§7 BLK-3 註；`04-epics-stories.md` 的 `S4-12`／`S5-03` 已同步 |
| **A-5** | **接 `04-ux-spec.md`（737 行）§8.5 的 9 條工程邊界 U-1~U-9**：① action 改名（商店 `open_shop` → **`panel_shop`**，ux-spec §3.1 裁定，最終值）；② InputMap 總數 **34 條**（舊計數「20 個」作廢）＋ 13 條面板局部鍵不重映射；③ **模態鎖範圍擴為「任何覆蓋層」**（強制模態 ＋ 商店 ＋ 側邊面板，I-30 改寫）；④ 新增 **I-33**（UI 命中優先於戰場，U-1）；⑤ 新增 `S0-14`／`S5-07`／`S7-09` 三支 Story，`S0-06`／`S4-11`／`S5-03`／`S7-06` 四支改寫 | `04-ux-spec.md` §3.1／§1.5／§4.3／§4.7／§5.3／§8.5（design-strategist，2026-12-24） | §2 D-3／D-4、§3 I-30／I-33、§7.1（新增）；`04-epics-stories.md` 同步 |

---

## 3. 不變量

| # | 不變量 | 驗證 |
|---|---|---|
| **I-27** | M7 施放**原子判定**：同幀雙觸發（`C` 鍵 ＋ HUD 水晶技能按鈕 ＋ `cast_from_click()`，三者同一入口）只結算一次；第二次直接忽略——**不排隊、不扣冷卻、不開模態**（GDD §五 E-1） | 探針 `probe_crystal_active`：連續兩幀各呼叫 `cast()`，第 2 次回 `false` 且 `cd_left` 只被扣一次 |
| **I-28** | M7 **不寫存檔**：`cd_left`／`gcd_left`／`active_effect`／`selected`／`plans` 皆為局內狀態；`begin_run()` 全量重置；技能結算只讀 `Balance.total_pct`／`Meta.has_feature`，**不寫 `Meta`**（GDD §五 E-6） | `git diff` 不得出現 `Meta.set`／`Meta.save`；`begin_run()` 後 5 個 `cd_left == 0` |
| **I-29** | M9 **金幣封閉**：`run_gold` 只允許三處寫入——`begin_run()`（= `start_gold()`）、`_on_enemy_died()`（`:177` 公式**一字不改**）、商店扣款（且只在 `ShopLogic.buy()` 內）；**不寫 `Meta`**，失敗局丟棄（GDD §四） | `grep -n "run_gold" scripts/` 的寫入行數 = 3 |
| **I-30** | **同波最多 1 個「強制」模態**（卡片恆開；55% 事件命中即 `return`——GDD R-1）；**商店與水晶技能預選是可選／非模態控件**，但**兩者開啟期間都必須計入 `main_panels.modal_lock_active()`**（唯一判定點）；`skill_runtime.cast()`（Q/E/R）與 `crystal_active.cast()` 都要吃這道 gate（順帶修債-09） | 探針：卡片開啟時 `cast()` 回 `false`；商店開啟時英雄不能走位／攻擊、`cast()` 回 `false`。**依 ux-spec U-2（2026-12-24）：`modal_lock_active()` 的判定範圍含「強制模態 ＋ 商店 ＋ 側邊面板」三者，`C` 鍵同列封鎖名單** |
| **I-31** | E-9 **只截可播幀數，不動 `hframes`、不改 `ACTION_FPS`**：`hframes` 由 `_frame_count()`＝`width/frame_px` 決定（8），`ACTION_FPS["dead"]` 保持 10.0 | `probe_hero_anim`：`_sprite.hframes == 8`、`_play_frames("dead") == 4`、死亡總時長 0.4 s ± 1 幀 |
| **I-32** | 受擊閃光**唯一入口** `Fx.flash_node()`；新程式碼不得再 `create_tween()` 直接對 `modulate` 做閃光；峰值唯一來源 `Fx.flash_scale`（預設 1.0 → Color(2.4,2.4,2.4)）；**同一幀只有一個提亮來源**——`hero._action == "hurt"` 期間由 `hero.gd:650` 的呼叫端守衛短路（`Fx` 不認識 hero，耦合方向不得倒過來）；`Fx.flash_node()` 內建 0.33 s 最小間隔（≤3 次／秒） | `grep -rn "modulate" scripts/` 不得出現新的閃光 tween；探針測 `flash_scale = 0` 時 `modulate` 不變；`hurt` 期間 `flash_node` 呼叫次數 = 0 |
| **I-33** | **UI 命中優先於戰場**（ux-spec U-1）：指標落在 HUD／面板任何 `Control` 上時（`hud.is_pointer_over_ui() == true`），`hero.gd` 的近戰／攻擊判定**必須不成立**——點 HUD 按鈕不得順帶揮刀。判準是「事件被 UI 吃掉」而**非**「滑鼠是否按著」 | 探針 `probe_hud_pointer`：`is_pointer_over_ui()` 回 `true` 時 `_try_attack()` 不進近戰分支；手動：點水晶技能鈕不同時揮刀（`AC-UX-06`） |

---

## 4. 落地順序（每一步可獨立回退）

| 步 | 內容 | 前置 | 守門 |
|---:|---|---|---|
| S-1 | **E-9**（3 行改動＋1 張表） | `ADR-005` 步 0 探針 | `probe_hero_anim`；實機看死亡 0.4 s 停格 |
| S-2 | **E-10** `Fx.flash_node` ＋ 三處呼叫統一（含 `HeroRig.flash` 薄轉發） | S-1 | `probe_hero_anim`＋連擊 10 次不殘留 |
| S-3 | **I-30 模態 gate**：`skill_runtime.cast()` 補 `modal_lock_active()`（修債-09） | S-2 | 探針：卡片／事件開啟時 Q/E/R 回 `false` |
| S-4 | **M7 資料與狀態**：`data/skills/crystal_active.json` ＋ `crystal_active.gd`（`tick`／`cast` 判定／`begin_run`／`selected`／`plans`），**結算先接 1 個技能（`skill_shock`）** | S-3 | `probe_crystal_active`；`data/talents/crystal.json` 的 5 條線 `grant` 與表一致 |
| S-5 | **M7 結算 5 技能 ＋ `grant_fx_id` 補 4 個** | S-4 | 逐技能黃金值（見 §8 V-4） |
| S-6 | **M7 預選 UI**（波間，`selected`＋`plans`、`skill_slot_2/3/extra` 重釋義） | S-5 | 模態優先序：商店之後、可跳過 |
| S-7 | **M9 `shop_logic.gd`（純邏輯，先無 UI）** | S-3 | 定價／折扣／白名單／次數上限 的口徑探針（不需 UI） |
| S-8 | **M9 `shop_panel.gd` ＋ `_on_wave_cleared` 排程 ＋ `tower.run_boost`** | S-7 | 同波單模態、`run_gold` 三處寫入、跨局不殘留 |

**為什麼 S-7/S-8 排在 M7 之後**：M9 的排程要插在 `_on_card_picked` 的 55% 分支之後，而 M7 的預選又要插在商店之後——三個模態的**順序**一次排定比分兩次改安全（改兩次會出現「商店在卡片前」的中間態）。

---

## 5. 備選方案與否決理由

| 方案 | 否決 |
|---|---|
| **A. 把 5 技能結算塞進 `crystal.gd::play_active()`** | `crystal.gd` 已 246 行且職責是「水晶的 HP／護盾／破壞／修復」；塞進「5 技能的冷卻、GCD、互斥」會讓它同時是狀態機與戰鬥結算器，且**不可單獨探針**（要跑整場才能測冷卻）。GDD §3.5 明文禁止在 `crystal.gd` 散落技能常數。 |
| **B. 用 `skill_runtime.gd` 擴充來承載 5 技能** | 那是英雄 13 條 progression／64 skills 的執行期（`data/skills.json`）；兩者的**冷卻歸屬、解鎖條件、互斥規則**全不同（GDD §4.2 是水晶側 GCD＋持續型唯一，英雄側無此概念）。合併＝日後無法分別測試。 |
| **C. 商店邏輯寫在 `shop_panel.gd` 裡（UI 直接算價）** | 違反「ui 不持有遊戲狀態」；定價公式會被埋在 `_build` 裡無法單測，GDD §3.3 的 R1–R4 物價可複算性（驗收 B2）就驗不了。 |
| **D. E-9 用 `hframes = 4`** | **直接錯圖**：`hframes` 同時決定幀寬（4096/4 = 1024），會把「兩幀併成一幀」；art-bible §8.8 的括號建議是美術視角，工程必須用「截可播幀數」而不是改 `hframes`。 |
| **E. E-9 改 `ACTION_FPS["dead"] = 20` 湊 0.4 s** | 播完 8 幀＝仍是「站起再倒」快速版；缺陷還在。且會改到 `hurt` 之外的共用常數語義。 |
| **F. E-10 用 `Sprite2D.self_modulate` 加 shader 做閃光** | 峰值 >1 的白光在 `gl_compatibility` 已有既存做法（直接 `modulate` Color(2.4,2.4,2.4)）；改 shader 要新增材質與繪製批次，且與「特效強度 3 檔」（E-6）無關。**不為一個 0.16 s 的閃光加 shader。** |
| **G. 建一個 `settings.gd` autoload 存閃光開關** | 違反 `ADR-005` I-23（不新增 autoload，維持 11 個）；且 `Meta` v2 存檔契約剛凍結（`ADR-003`）。用 `Fx.flash_scale` 這個**執行期變數**當 choke point，等 E-6 有 UI 再由 UI 寫它。 |

---

## 6. 後果

**正面**
- M7 的 5 技能從「有 grant 沒效果」變成「有狀態機＋可結算＋可探針」；`data/talents/crystal.json` 的 `implemented=true` 終於說得通。
- 模態鎖拉回單一判定點 → 債-09 一併清掉，M9 加模態不再靠「記得擋」。
- 商店邏輯與 UI 分離 → GDD 的定價／折扣／保底全部可用 headless 探針複算（驗收 B2/B3 可自動化）。
- E-9 讓「0.4–0.8 s 站起再倒」消失，且**不改一幀美術資產**；E-10 讓三處閃光收成一處，並在 `Fx.flash_scale` 上預留了可訪問性開關，E-6 不需要回頭改這些檔。

**負面／風險**
| 風險 | 化解 |
|---|---|
| M7 改動集中在 `main.gd`／`main_input.gd`／新增 2 檔，與 `ADR-005` 的 `hero.gd`／`enemy.gd` 拆分同期 → 兩張大單同時開 | S-1/S-2（E-9/E-10）隨 `ADR-005` 步 1 一起走（同檔）；M7 本體在 `ADR-005` I-26「一次只拆一檔」的**空檔期**插入，不與拆檔同提交 |
| 商店讓波間多一個可開模態 → 節奏拖長（GDD §7.2 要求單次交互 ≤ 20 s） | 商店可跳過、`Esc` 可關；`shop_panel` 不出現「載入動畫／過場」（`UiTrans` 只走既有 `is_busy` 檢查） |
| `grant_fx_id` 補映射後，`skill_guard/frenzy` 播的是 `crystal_active` 特效 → 5 個技能共用 2 個特效 id，視覺上分不出技能 | 屬藝術缺口，記為 `debt-vfx-skill-distinct`；不阻止 M7 上線（GDD §五 E-5：特效缺失不得造成技能失效） |
| `run_boost` 被 `tower.reset()` 清掉但塔物件可能跨局復用 → 若 `reset()` 沒被叫到，增幅會帶到下一局 | I-29 ＋ S-8 探針：`begin_run()` 後走訪 `towers` 群組，斷言全部 `run_boost == {}` |

---

## 7. 原待裁定（**全部結案**：B-1 用戶裁定 · BLK-3 GDD 收斂 · UX 規格落盤）

| # | 原待裁定 | **裁定（用戶，2026-12-24）** | 工程落地 |
|---|---|---|---|
| **B-1** | **「點水晶」的手勢** | **`C` 鍵 ＋ HUD 水晶技能按鈕**。理由：`main_input.handle()` 只吃 `InputEventKey`（`:18`），滑鼠左右鍵在 hero 是攻擊（共用攻擊冷卻）→ 任何自創滑鼠手勢都會踩到攻擊。HUD 按鈕觸發**同一個** `crystal_active` 入口，不開第二條路徑 | 見 §2 D-3（三重編碼／禁用態／`badge_act.png` 通用徽章／`crystal_hit.gd` 不建）。`03-accessibility-spec.md` §4 I-09 需補 action `crystal_active`（修正 A-2） |

另：`crystal-active-skills.md` §四 初版「…商店→水晶技能預選」與同節「同波最多 1 個模態（卡片／事件／商店／預選）」**互相矛盾**（若事件與商店都開，就是 2 個模態）。工程一度自行採嚴的那條（事件與商店互斥），**但該暫行裁定已被 GDD §4.4 R-1 取代（工程側更省：不動排程）**。**BLK-3 狀態（2026-12-24 晚）：GDD 已收斂**——`crystal-active-skills.md` §4.4 新增 **R-1／R-2 兩條裁定**（工作區已落盤，`design-strategist` 尚未 commit）：
- **R-1**：波間**強制模態最多 1 個**（卡片恆開；55% 事件命中即 `return`）；**商店＝PREP 可選覆蓋層**（`B` 鍵／HUD 按鈕，不排隊、不強制、不與事件互斥）；**水晶技能預選＝輕量控件（非模態）**。GDD 並明寫「與 `economy-shop.md` 的同波單模態口徑統一為『同波最多 1 個強制模態；商店為可選覆蓋層』」。
- **R-2**：**撤回「點水晶」手勢**，改 `C` 鍵（可重映射）＋ HUD 可點擊技能按鈕（Control 吃掉滑鼠事件不落到戰場）；不新增滑鼠點戰場管線。
→ 本 ADR D-3／D-4 已按 R-1／R-2 改寫（見 §2 與修正 A-4）。**BLK-3 已關閉（2026-12-24 晚）**：`crystal-active-skills.md` §4.4 與 `04-ux-spec.md`（737 行）雙雙落盤，並由 engineering-lead 統一提交（兩份文件由設計口產出、依派工硬約束由工程統一 commit）。`B` 鍵／HUD 商店按鈕的鍵位與幾何**以 ux-spec §3／§4 為準**；它 §8.5 的 9 條工程邊界歸屬見下方 §7.1。


### 7.1 與 `04-ux-spec.md` §8.5 的對接（U-1 ~ U-9）—— **本 ADR 直接引該節，不另做 GDD↔ADR 對照表**

`design-strategist` 提議可補一張「GDD 節號 ↔ ADR 節號」兩欄表；**我判定不需要**：她 §8.5 已是逐條給「檔案:行 ＋ 改法」的清單，金額外一張表只會多一份要維護的對照。歸屬如下（左欄是她的編號，右欄是我這份 ADR 的落點）：

| # | ux-spec 的工程邊界 | 本 ADR 落在哪 | Story |
|---:|---|---|---|
| **U-1** | `hero.gd:237` 用全域 `Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)`，不看事件是否被 UI 吃掉 → **點 HUD 按鈕會順帶揮一刀** | 採她的「改法②」：`if hud.is_pointer_over_ui(): return`（**不採 `_unhandled_input` 重寫**——那會牽動 hero 按住連續攻擊的語義，風險大於收益）。立 **I-33** | **`S0-14`（前置）→ `S4-11`** |
| **U-2** | 模態守衛擴充：商店開啟時只放行 `panel_shop`／`Esc`／`I`/`K`/`H`；`modal_lock_active()` 判定範圍須含可選覆蓋層 | 改寫 I-30：`modal_lock_active()` ＝「**任何覆蓋層皆真**」（強制模態 ＋ 商店 ＋ 側邊面板），`crystal_active`（`C`）列入封鎖名單 | `S0-06`（擴大範圍）、`S5-03` |
| **U-3** | R-UX-3：`main_input.gd:40` 之後 6 行 L4 前置守衛（白名單 6 鍵：`1`–`4`／空格／`Esc`；1.0 誤植的 `=` 已於 v1.1 移除，D-03） | 債-09 的**第二半**（第一半是 `skill_runtime.cast()` 吃 gate）。**照抄 ux-spec §1.5 的 6 行，不自創** | `S0-06` |
| **U-4** | `_start_next_wave()` 的 4 個 gate 補 `shop_panel.visible` | 併入 `S5-03`（否則商店開著按空格會偷開波） | `S5-03` |
| **U-5** | `close_top_modal()` 最前補 `shop_panel.close()`（商店是 L3 最上層） | 併入 `S5-03`；對應原則「關模態只有一個入口」（`main_panels.gd:71-81`） | `S5-03` |
| **U-6** | `hud.set_boss(name, hp, max_hp, visible)` ＋ `_refresh_hud()` 傳值 | 不在 M7／M9 範圍 → 立 **`S7-09`**（EPIC-7） | `S7-09` |
| **U-7** | `_try_cast_active()` 單一入口：`crystal_active` action 與按鈕 `pressed` 都指它；`cast_from_click()` 保留、不接手勢 | 與 D-3 的 (1)(2) 本意相同 → 採她的命名 `main._try_cast_active()`（在 `crystal_active.cast()` 外一層薄殼，HUD 可直接連訊號） | `S4-11` |
| **U-8** | `Access.bind_label(action)`／`reset_access()`／`changed(key)` | 屬 `Access`（`S7-01`）；本 ADR 只在 D-7 承認它是 `Fx.flash_scale` 的寫入方 | `S7-01` |
| **U-9** | `hud.is_pointer_over_ui() -> bool`、`hud.set_prep_mode(is_prep)` | 前者是 U-1 的必要條件 → `S0-14`；後者供 `S5-07`（商店鈕的 PREP 顯示） | `S0-14`、`S5-07` |

**命名裁定（最終值，本 ADR 照改）**：商店 action ＝ **`panel_shop`**（**不取我先前提的 `open_shop`**）——理由：與 `panel_inventory`／`panel_crystal`／`panel_hero` 同前綴家族，重映射子頁分組可共用規則；且它是 toggle（再按一次關），`open_` 會讀成單向動作。水晶主動技 ＝ **`crystal_active`**（`C`）確認。**InputMap 總數 ＝ 34 條**（既有 32 ＋ 新增 2），另 **13 條面板局部鍵裁定不重映射**（ux-spec §3.5 明列，免得被當漏網）。本 ADR 先前引用的「20 個 action」是舊計數 → 以 ux-spec §3.1 的更正為準（`03-accessibility-spec.md` §4 I-09 標題仍用「20」→ 已請 art-director 改標題，不阻斷開發）。

**商店可發現性兜底（ux-spec §4.7／R-UX-1，她採納了本 ADR 的提案）**：首次進入 `PREP` 時 HUD「商店 [B]」按鈕呼吸高亮 1.5 s（`cyan_hi` alpha 0.45 ↔ 1.0，≤ 1 次／秒），帶 4 條約束——① 只亮一次；② **A-01 閃光關 → 不做循環**，改靜態 2 px `cyan_hi` 亮框、金幣提示 5 s → 8 s；③ 非模態、不搶焦點、不擋空格開波；④ `run_gold < 最低價` → 改灰階 `steel` 框（避免誘導玩家點開一個全灰的商店）。工程成本＝`hud.set_prep_mode()` ＋ 一個 `Tween`，**不改任何邏輯、不進模態隊列** → `S5-07`。

---

## 8. 誠實標記（知識缺口）

| # | 缺口 | 影響 | 驗法 |
|---|---|---|---|
| **G-1** | `CanvasItem.modulate` 設 `Color(2.4,2.4,2.4)` 在 **gl_compatibility** 下是否真的過曝、表現與 2.2/1.7 差多少 | E-10 的峰值常數與「特效強度 3 檔」的可見差異 | 需實機截圖比對（headless 量不到）；本 ADR 先沿用既存值 2.4，**不承諾視覺等同** |
| **G-2** | `HeroRig.flash()` 改薄轉發後，`hero.gd:650` 若**還留著舊呼叫**，會與 `Fx.flash_node(self)` 同時作用在同一 agent 上 | `modulate` 同時被子孫（parts）與父（Hero）兩層乘算 → 峰值翻倍 | S-2 必改 3 個呼叫點，不留舊路徑；探針斷言 `flash()` 呼叫次數 = 0（用 `print` 計數法） |
| **G-3** | `Tween.kill()` 之後立刻 `create_tween()` 在同一屬性上是否會出現 1 幀殘留 | 連擊視覺 | S-2 實測：快速受擊 10 次後 `modulate == Color.WHITE` |
| **G-4** | `data/skills/crystal_active.json` 的 5 技能 `D`／`CD_base` 值 | 若與 GDD 表不一致，平衡口徑就錯 | S-4 前逐項對 `crystal-active-skills.md` §3.1 五欄表（`CD_base` 30/45/40/50/35、`D` 1.5-2.5/5/15/8-12/瞬發） |

---

## 9. 驗收

- [ ] **V-1（E-9）** 死亡動作 8 幀圖集只播 4 幀：`_sprite.hframes == 8`、`_play_frames("dead") == 4`、總時長 0.4 s ± 1 幀；`verify_asset_manifest.py` 的 `duplicate_halves` 檢查與 `ACTION_PLAY_FRAMES` 一致（`idle` 豁免規則已明寫）。
- [ ] **V-2（E-10）** `Fx.flash_scale = 0` → 受擊 `modulate` 恆為 `Color.WHITE` 且**不建 tween**；`= 1.0` → 峰值 `Color(2.4,2.4,2.4)`；快速受擊 10 次後不殘留半亮；全 repo 只有 3 個 `flash_node` 呼叫點、0 個 `create_tween` 閃光。
- [ ] **V-3（I-30）** 卡片／事件／商店任一開啟時：`crystal_active.cast()` 回 `false`、`skill_runtime.cast()` 回 `false`、`SPACE` 不開波。
- [ ] **V-4（M7 結算）** 5 技能逐項黃金值（headless 探針）：`skill_shock` 8 m 內 300 傷害（精通半徑 12 m + `knockback(1.6)`）；`skill_frost` 非首領 1.5 s 定身、**首領（`Enemy.BOSS=8`）改減速 50% 且時間減半**；`skill_wall` `shield += 400` 且 `≤ crystal.max_hp × 0.5`、5 s 後移除；`skill_guard` 2（精通 3）名臨時守衛 15 s、不計兵營容量；`skill_frenzy` `fire_rate × 1.5` 受 `Balance.HERO_FIRE_RATE_MAX = 3.0` 約束、吸血 15%。
- [ ] **V-5（M7 冷卻）** `CD_eff = CD_base × clamp(1 + ΣCD_reduce, 0.50, 1.00)`；最短 15.0 s（震盪波）、最長 50.0 s（守衛）；波間繼續倒數；`begin_run()` 全清 0。
- [ ] **V-6（M7 特效）** `grant_fx_id` 對 10 個 grant（5 技能 × 基礎／精通）全部回非空 id；`skill_guard*`／`skill_frenzy*` 有映射（不再是 `_:` 分支）。
- [ ] **V-7（M9 定價）** `price_final` 與 GDD §3.3 一致：R1 白名單 6 件為 60/55/75/85/70/120；R4 乘 2.10；`shop_discount_1` + `shop_discount_2` 同時點亮只套 **-25%**；`shop_stock` 使 4 → 5 位；R1W03 累計 70 能買第一件低價品。
- [ ] **V-8（M9 封閉）** `grep -n "run_gold" scripts/` 的寫入行 = 3（`begin_run`／`_on_enemy_died`／`ShopLogic.buy`）；`_on_enemy_died` 公式與 `main.gd:177` 逐字相同（`git diff` 只多了註解）；`begin_run()` 後 `run_boost` 全空、商店庫存與次數清零；**失敗局 `run_gold` 不寫 `Meta`**。
- [ ] **V-9（M9 保底）** 20 個 seed × 4 局：`shop_crystal_heal`／`shop_reinforce` 各至少 1 位；`shop_mercenary` 只在 `Meta.has_feature("mercenary")` 時出現；水晶碎裂時 `shop_crystal_heal` 被排除。
- [ ] **V-10（模態優先序）** 同波不得連續出現 2 個模態；`Esc` 能關商店且不殘留 tint／暫停狀態。
