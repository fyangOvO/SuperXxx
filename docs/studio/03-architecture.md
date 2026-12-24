# 技術架構總覽（03-architecture）

- 文件編號：`STAGE3-ARCH` / `docs/studio/03-architecture.md`
- 建立：2026-12-24　·　角色：程基岩（engineering-lead）
- 上游權威：`docs/studio/01-design-baseline.md`、`docs/studio/01a-design-decisions.md` §五、`docs/studio/gdd/*.md`（三份 P0）、`docs/studio/02-art-bible-v2.md` §2.1.4／§2.8／§8.8
- 引擎：Godot 4.7（`project.godot:1` 註解「Godot 4.7 專案設定」，headless 實測版本 `v4.7.2.stable.official`）
- 性質：**現況描述 + 目標架構**。凡標「現況」者為讀碼實測；標「目標」者為本文件與 6 份 ADR 要落地的方向。
- 行號口徑：全部以 2026-12-24 基線提交 `2a88d0f` + `81d7e75` 後的檔案為準。

> 相關文件：`adr/ADR-001-render-display.md`、`ADR-002-theme-pack-hero-roster.md`、`ADR-003-save-dual-talent-tree.md`、`ADR-004-asset-pipeline-dynamic-paths.md`、`ADR-005-giant-script-decomposition.md`、`ADR-006-m7-m9-interface-hooks.md`、評審記錄 `03-architecture-review.md`。

---

## 0. 一句話結論

現況是一個**「單場景 + 程式建構 + 資料驅動查詢」的 Godot 4 2D 塔防**：4 個 `.tscn` 都只有 1 個根節點，全部節點樹由 `main.gd` 在執行期以 `main_arena.gd`／`main_panels.gd` 搭建；11 個 autoload 構成「存檔／數值／資源／表現」四類全域服務；戰鬥狀態機只有 3 態（`PREP / WAVE / END`，`main.gd:12`），波次資料由 `data/themes/<id>/campaign.json` 驅動（`wave_manager.gd:13-22,54-72`）；玩法內容 100% 走 `data/*.json` 查詢層。

主要架構債務集中在四處：**（1）主題／英雄身分資料契約缺失**（`hero_roster` 全專案 0 命中，`hero.gd:349-359` 仍拼接無 `hero_id` 的舊檔名）、**（2）巨型腳本**（`talent_chart.gd` 1948 行、`talent_panel.gd` 1327 行、`forest_map.gd` 1196 行、`hero.gd` 937 行、`enemy.gd` 893 行）、**（3）動態素材路徑缺構建期／啟動期校驗**（`enemy.gd:228` 缺表直接 `return` 靜默降級）、**（4）M7／M9 只留了掛點**（`crystal.gd:129-134` 的 `play_active()` 只播特效；`run_gold` 只進不出，`main.gd:177`）。

---

## 1. 運行時分層與 11 個 autoload

### 1.1 分層

```text
┌── L3 入口／總控 ────────────────────────────────────────────────┐
│  scenes/cover.tscn → cover_screen.gd（封面、主題入口）            │
│  scenes/main.tscn  → main.gd（狀態機、訊號匯流；委派 4 個 helper）  │
│      ├─ main_arena.gd   場景搭建        ├─ main_panels.gd  面板與模態互斥
│      ├─ main_campaign.gd 戰役生命周期    ├─ main_input.gd   按鍵路由
└──────────────────────────────────────────────────────────────┘
┌── L2 全域服務（autoload，project.godot:11-23，共 11 個）──────────┐
│  存檔：Meta          資源目錄：ThemeCatalog / ThemeCombat / UiTheme │
│  數值：Balance       表現：Fx / SkillFx / Sfx / Music / UiTrans     │
│  工具：WindowParker（僅 --park／--park-debug 生效）                 │
└──────────────────────────────────────────────────────────────┘
┌── L1 玩法單元（class_name，非 autoload）──────────────────────────┐
│  Crystal・Hero・HeroRig・Enemy・ArrowTower・Barracks・GuardSoldier │
│  Projectile・EnemyShot・Pickup・Aura・SkillRuntime・WaveManager      │
│  ForestMap・ForestTerrain・ForestBattlefield・ForestBuilding         │
│  TalentTree・Cards・Events・Equipment・Elements・Art・Iso・CameraRig │
└──────────────────────────────────────────────────────────────┘
┌── L0 面板／UI（CanvasLayer 或 Control，皆由 main 在執行期 new）─────┐
│  Hud・LoadoutPanel・InventoryPanel・CardPanel・EventPanel             │
│  CrystalPanel(舊)・TalentPanel・TalentChart・RunSummaryPanel         │
│  ThemeSelectPanel・UiCinematic・StoryDialogue・CoverInfoPanel        │
└──────────────────────────────────────────────────────────────┘
```

### 1.2 11 個 autoload 職責與依賴方向

| # | autoload | 腳本 | 職責（實證） | 依賴方向 |
|---:|---|---|---|---|
| 1 | `Sfx` | `scripts/sfx.gd` | 短音效；`preload` 14 個 wav（`sfx.gd:5-18`），`play(name, db, pitch)`（`sfx.gd:38`） | 只依賴 `assets/audio/*.wav`，**不讀遊戲狀態** |
| 2 | `Music` | `scripts/music.gd` | 場景／戰鬥 BGM 交叉淡入；`preload` 2 個串流（`music.gd:10-11`） | 同上，零狀態依賴 |
| 3 | `Meta` | `scripts/meta.gd` | 局外存檔＋雙星盤等級＋英雄 XP；效果／機制彙總快取（`meta.gd:28-31,60-75`） | 讀 `TalentTree`（靜態）；**被** `Balance`、`Hero`、`main_*`、面板查詢 |
| 4 | `ThemeCatalog` | `scripts/theme_catalog.gd` | 讀 `data/themes/index.json`，管理可選主題與 `campaign_path`（`theme_catalog.gd:15-47,76-90`） | 只讀該 JSON |
| 5 | `Balance` | `scripts/balance.gd` | 最終數值層：`value(key)`／`total_pct(key)`（`balance.gd:61-81`），硬上限 `HERO_SPEED_MAX=5.2`／`HERO_FIRE_RATE_MAX=3.0`（`balance.gd:7,9`） | 依賴 `Meta`（讀取）；被全部玩法單元查詢 |
| 6 | `Fx` | `scripts/fx.gd` | 精靈特效 manifest（`data/vfx/manifest.json`，`fx.gd:6,10`）＋程序化 quad／impact 回饋 | 依賴 manifest 與 `assets/fx/**` |
| 7 | `SkillFx` | `scripts/skill_fx.gd` | 技能特效目錄（讀 `data/skills.json`，`skill_fx.gd:6,17`）＋ `play()` 轉呼叫 `Fx`（`skill_fx.gd:101-110`） | →`Fx`；**素材缺失時返回 null，不影響結算**（`skill_runtime.gd:4` 註解） |
| 8 | `ThemeCombat` | `scripts/theme_combat.gd` | 主題→特效槽查詢：`fx_id()` 拼 `unit_<theme>_<slot>`（`theme_combat.gd:106-109`）、`ambient_id()`（`:133-136`）、`grant_fx_id()`（`:161-174`）；並載入 `data/scene_ambient.json`（`:47-56`） | 依賴 `data/themes_combat.json`／`data/scene_ambient.json`；被 `crystal.gd:123,130`、`tower.gd:143-145` 查詢 |
| 9 | `UiTheme` | `scripts/ui_theme.gd` | 像素 UI 樣式：`assets/ui/manifest.json` 九宮格邊距＋字體分層（`ui_theme.gd:5-16`） | 只讀資源；被所有面板使用（含 `TalentStyle`） |
| 10 | `UiTrans` | `scripts/ui_transition.gd` | CanvasLayer 轉場 shader（碎塊溶解／擦拭／淡入）；`process_mode=ALWAYS`（`ui_transition.gd:1-8`） | 零遊戲狀態依賴 |
| 11 | `WindowParker` | `scripts/window_parker.gd` | 僅在命令列帶 `--park` 時把視窗移出螢幕（`window_parker.gd:1-18`）；headless 直接跳過（`:14-16`） | 純工具，無業務依賴 |

**依賴方向鐵律（現況已遵守，列為控制清單 C-01）**：
`L0 面板 → L1 玩法 → L2 服務`，而 **L2 只向下依賴資料檔與更低階服務**：`Balance → Meta → TalentTree(靜態) → data/talents/*.json`；`Sfx/Music/UiTrans/WindowParker` 完全不依賴遊戲狀態；`ThemeCombat` 不知道 `main` 存在，由 `main_arena.gd:140` 反向注入 `ThemeCombat.set_current(ThemeCatalog.selected_theme_id)`。

> 違規風險記錄：`Meta._ready()`（`meta.gd:34-36`）直接吃 `TalentTree` 靜態類，這是「服務→資料層」而非「服務→服務」，可接受；但 `Meta._ensure_cache()`（`meta.gd:60-75`）依賴 `TalentTree.tree_ids()/nodes()` 的**遍歷順序**（註解 `meta.gd:66` 明寫「加總順序與原實作一致」）→ 這是隱式契約，屬控制清單 C-02。

**第 12 個 autoload `Access`（已核可並由用戶裁定採納，2026-12-24；尚未落地）**：`03-accessibility-spec.md` §4 I-01 定義（`scripts/access.gd`，唯讀 `user://ui.cfg` 的 `[access]` section，零依賴 → 落在上表「純工具／零遊戲狀態」這一類，與 `WindowParker` 同層，**不違反下方鐵律**）。本文件與 `ADR-006` 修正 A-1 接受其為**第 12 個 autoload**；用戶 2026-12-24 裁定「採納 `Access` autoload ＋ `user://ui.cfg[access]`」。**控制清單 C-04 隨之改寫**：見 `03-architecture-review.md` §4.1。
> 註：`ADR-005` I-23 的「不新增 autoload（維持 11 個）」是**拆分工作範圍內的約束**（拆分不得順手造服務），不是對全專案的永久禁令——兩者不衝突，措辭界線在此寫明以免誤讀。

---

## 2. 場景與節點樹

### 2.1 `.tscn` 極簡：4 個場景皆單根節點

| 場景 | 內容 | 證據 |
|---|---|---|
| `scenes/cover.tscn` | 1 節點 `Cover(Node2D)` + `cover_screen.gd` | `cover.tscn:1-6` |
| `scenes/main.tscn` | 1 節點 `Main(Node2D)` + `main.gd` | `main.tscn:1-6` |
| `scenes/hero_rig.tscn` | 1 節點 `HeroRig(Node2D)` + `hero_rig.gd` | `hero_rig.tscn:1-6` |
| `scenes/forest_building.tscn` | 森林可破壞建築外殼 | `scenes/` 目錄 |

**含意**：所有節點樹都是**執行期由程式建立**（`main_arena.gd:11-39`、`main_panels.gd:8-36`）。好處是零場景衝突、易 headless；代價是編輯器不可視、節點路徑無法用 `.tscn` diff 審查 → 控制清單 C-03：**新增節點必須在 `main_arena`/`main_panels` 有對應建立語句，並在探針可讀的欄位落腳**（現有探針直接 `main.get("towers")` 等，見 `main_arena.gd:3` 註解）。

### 2.2 `main` 執行期節點樹（現況，自 `main.gd:56-77` 呼叫序推導）

```text
Main (Node2D, main.gd)
├── GroundLayer (TileMapLayer, z=-10)          ← 僅非森林主題（main_arena.gd:51-60）
├── FocusLayer (Node2D, z=-5)                  ← 僅非森林主題（:63-70）
├── SceneAmbient (Node)                        ← 僅非森林主題（:71-74）
├── ForestBattlefield (Node2D)                 ← 僅森林主題（:33-37）
├── ActorLayer (Node2D, y_sort_enabled)        ← 單位層（:21-24）
│   ├── Crystal (Node2D)                       ← :106-114
│   ├── Hero (Node2D)                          ← :122-125
│   ├── ArrowTower × tower_limit               ← :186-195
│   ├── Barracks × 0..2                        ← :228-239（PREP 每幀 sync，main.gd:83-84）
│   └── Enemy / Pickup / Projectile（執行期）  ← main.gd:157-167,311-333
├── FxLayer (Node2D, y_sort, z=50)             ← :26-30
├── CameraRig (Node2D)                         ← :127-135
├── Hud (CanvasLayer)                          ← :137-138
├── WaveManager (Node)                         ← :141-149
├── SkillRuntime (Node)                        ← main.gd:64-67
└── 面板群（main_panels.gd:10-36）
    ├── LoadoutPanel（main_arena.gd:197-199）
    ├── InventoryPanel / CardPanel / EventPanel
    ├── CrystalPanel（舊，見 §12 債-03）
    ├── TalentPanel → TalentChart
    ├── RunSummaryPanel / ThemeSelectPanel / UiCinematic / StoryDialogue
```

**繪製層級（z-index 事實彙整）**：地面 `z=-10`（`main_arena.gd:58`）→ 焦點層 `z=-5`（`:67`）→ `ActorLayer`（y-sort，無 z 覆寫，`z=0`）→ `FxLayer` `z=50`（`:29`）。單位內部再分層：`Crystal` 符文圈 `z=5`、修復輝光 `z=6`、基座 `z=9`、本體 `z=10`（`crystal.gd:91,95,103,107`）；`ArrowTower` 塔頂 `z=1`（`tower.gd:65`）。

> 缺口：`art-bible-v2.md` §8.8 E-7 要求「地形→單位→VFX 命中→**預警**→飄字→HUD」的預警層尚未有專屬 z 通道（現況只有 `FxLayer z=50` 一個粗粒度層）→ 列為 §12 債-11。

---

## 3. 主狀態機

### 3.1 三態

`enum State { PREP, WAVE, END }`（`main.gd:12`），欄位 `state`（`:14`）。

| 由 → 到 | 觸發 | 程式位置 | 守衛／條件 |
|---|---|---|---|
| （初始）→ `PREP` | `main._ready()` | `main.gd:56-77`（`state` 預設值 `:14`） | — |
| `PREP` → `WAVE` | 空白鍵／`_start_next_wave()` | `main.gd:141-148`；輸入 `main_input.gd:48-52` | `state == PREP`、`cards/event_panel/summary` 皆未顯示、`waves.start_next_wave()` 成功（`main.gd:144-146`）；成功後 `first_wave_started = true`（`:147`） |
| `WAVE` → `PREP` | 波次清空 | `main.gd:233-236`（`_on_wave_cleared` → `state = State.PREP`） | 無下一波時直接 return（`:238-239`） |
| `PREP`/`WAVE` → `END`（勝） | 全數通關 | `main_campaign.gd:28-29,104-130` | `waves.next_run()` 失敗 |
| `PREP`/`WAVE` → `END`（敗） | 水晶崩解倒數耗盡 | `crystal.gd:111-116` → `main.gd:364-365` → `main_campaign.gd:99-100` | `collapse_left <= 0` |
| `PREP` → `PREP`（局間） | 局間結算「繼續」 | `main_campaign.gd:38-40` → `begin_run()`（`:44-77`） | — |
| `END` → 重載 | `R` 鍵 | `main_input.gd:35-38`（`reload_current_scene()`） | 僅 `state == END` |
| 任意 → 封面 | 通關演出「繼續」 | `main_panels.gd:32` → `main.gd:373-374`（`UiTrans.transition_to`） | `cinematic.is_victory_showing()` |

### 3.2 暫停（正交於狀態機）

`_paused`（`main.gd:35`）以 `Engine.time_scale = 0.0` 實作（`main_input.gd:31-33`）；`Esc` 先嘗試 `_panels.close_top_modal()`，沒有可關面板才切暫停（`main_input.gd:28-34`、`main_panels.gd:71-81`）。`SkillRuntime.tick()` 被 `not _paused` 保護（`main.gd:81-82`）。

### 3.3 模態互斥（單一判定點）

`main_panels.gd::modal_lock_active()`（`:40-61`）是**唯一**鎖英雄輸入的地方，由 `main.gd:89-90` 每幀寫入 `hero.input_locked`。判定集合：`_paused`、`inventory.is_open()`、`tree_panel.is_open()`、`talent_panel.visible`、`cards.visible`、`event_panel.visible`、`summary.is_showing()`、`story.is_showing()`、`cinematic.is_victory_showing()`、`theme_select.is_showing()`。

側邊面板（背包／星盤）互斥由 `close_other_side_panels()`（`:86-90`）與 `toggle_side_panel()`（`:94-107`）處理；`I/K/H` 三個鍵（`main_input.gd:56-61`）。輸入在側邊面板開啟時只放行 `I/K/H`（`main_input.gd:44-46`）。

**缺口（記錄）**：`summary`、`story`、`cinematic` 只鎖 `hero.input_locked`，未鎖 `SkillRuntime.cast`（`main_input.gd:53-55,62-64` 只擋側邊面板）→ 可在通關演出時按 Q/E/R（狀態已是 `END` 時由 `main_input.gd:35-38` 提前 return 擋住；`summary` 顯示時 `state` 仍為 `PREP` 而非 `END`，因此**存在可施放窗口**）。列為 §12 債-09。

---

## 4. 戰鬥循環

### 4.1 每幀順序（`main.gd:80-100`）

1. `skill_runtime.tick(delta)`（`:81-82`）——充能／冷卻／分級。
2. `state == PREP` 時 `_arena.sync_barracks()`（`:83-84`）——依 `Meta.has_feature("barrack_1/2", "barrack_troops_1/2", "barrack_respawn_1/2")` 增刪兵營（`main_arena.gd:202-239`）。
3. `_refresh_hud()`（`:85`）——**每幀**把水晶／波次／英雄／金幣／兵力／技能文字推給 HUD（`:103-121`）。
4. `loadout.visible = state == PREP and not first_wave_started`（`:86-87`）。
5. `hero.input_locked = _panels.modal_lock_active()`（`:89-90`）。
6. 水晶碎裂時：英雄在 `Crystal.REPAIR_RADIUS`（3.6，`crystal.gd:10`）內則 `repair_tick(delta)`（`main.gd:91-98`；修復速度 `Balance.value("crystal_repair_per_sec")`，`crystal.gd:195`）。

> 效能註記：`_refresh_hud()` 每幀重建字串（`main.gd:111`）——目前可接受，但屬熱路徑配置；若 Phase 4 做 HUD 抖動優化，這是第一個候選（`main.gd:103-121`）。

### 4.2 波次管線（訊號圖）

```text
WaveManager.start_next_wave()            wave_manager.gd:203-215
   └─ spawn_requested(kind, pos, hp_mult)      signal :5
        └─ main._on_spawn_requested → _spawn_enemy       main.gd:153-167
             ├─ 森林主題：位置衝突用 forest_map.find_free_near 修正（:160-161）
             ├─ enemy.setup(kind, hp_mult) → 各 kind 數值表      enemy.gd:143-186
             └─ enemy.died → main._on_enemy_died               main.gd:174-183
                  ├─ hero.add_xp(xp_reward)                    :175
                  ├─ run_gold += round(xp_reward*0.5*gold_mult) :177（M9 產金，GDD 已凍結此公式）
                  ├─ lifesteal：Balance.total_pct("lifesteal")   :179-181
                  └─ waves.on_enemy_died() → _finish_wave()      wave_manager.gd:226-248
                       └─ wave_cleared(index, act) → main._on_wave_cleared  main.gd:233-245
                            ├─ state = PREP；xp +15
                            ├─ _drop_equipment()（含 equipment_drop 機率追加）   :241-244
                            └─ cards.show_cards(Cards.draw(3, ...))              :245
                                 └─ picked → _on_card_picked                     :248-264
                                      ├─ upgrade 類 → skill_runtime.upgrade(line)
                                      ├─ 其餘 → Balance.run_bonus[key] += value
                                      └─ wave>0 且 rng<0.55 → events 面板（:261-263）
                                           └─ chosen → _apply_effects             :267-303
all_cleared → main._on_all_cleared → main_campaign.on_all_cleared   :343-344 / main_campaign.gd:23-34
ambush_requested → main._on_ambush_requested → 直接生成首領（不計數）  :336-340
```

### 4.3 波次資料契約（`campaign.json`）

實測 `data/themes/modern_forest/campaign.json` 頂層鍵：`theme_id, display_name, run_names(4), act_names(3), waves_per_act(4), run_hp_multipliers(4), boss_ambush{run,wave,enemy,label}, runs`；`runs` 為 4 局 × 12 波，每波為 `[[kind_string, count], ...]` 群組陣列（ex. `[["wolf", 4]]`）。`WaveManager._load_campaign()`（`wave_manager.gd:72-153`）把 `kind_string` 經 `ENEMY_KIND_BY_ID`（`:13-22`）映到 `Enemy.*` 整數常數，`boss_ambush` 解析為 `_ambush_run/_ambush_wave/_ambush_kind/_ambush_label`（`:40-44`）。`reload_campaign()` 換檔失敗時保留原戰役（`:54-70`，配合 `main_campaign.gd:89-92` 提示）。

### 4.4 數值層公式（`balance.gd`）

```
value(key)     = (BASE[key] + Meta.bonus_flat(key)×s + equipment_flat[key])
                 × (1 + Meta.bonus_pct(key)×s + Balance.run_bonus[key] + equipment_pct[key])
total_pct(key) = Meta.bonus_pct(key)×s + run_bonus[key] + equipment_pct[key]
   s = 1.1 若 Meta.has_feature("hero_mast_mastery") 否則 1.0        balance.gd:56-58
硬上限：hero_speed ≤ 5.2、hero_fire_rate ∈ [0.1, 3.0]               balance.gd:7,9,71-74
```
`run_bonus` 於 `begin_run()` 經 `Balance.reset_run()` 清空（`main_campaign.gd:51`），`equipment_*` 由 `apply_equipment(hero.loadout)` 重建（`:52`）。

---

## 5. 資料流（data → 查詢層 → 使用端）

| 資料檔 | 載入者（查詢層） | 主要使用端 | 備註／證據 |
|---|---|---|---|
| `data/talents/index.json`（2 trees） | `TalentTree.ensure_loaded()` | `Meta`、`TalentTree` 全 API | `talent_tree.gd:7,81-112` |
| `data/talents/crystal.json`（175 節點）、`hero.json`（58 節點） | `TalentTree`（+ `*_layout.json` 佈局） | `Meta.rank_up/effect_sum` → `Balance` | `meta.gd:60-75,121-138`；`talent_tree.gd:8-12,456-479` |
| `data/talents/crystal_layout.json`／`hero_layout.json` | `TalentTree._apply_layout` | `TalentChart`／`TalentPanel` 座標 | `talent_tree.gd:8-12,163-268` |
| `data/themes/index.json`（現況 1 主題、無 `format_version`） | `ThemeCatalog._load_catalog` | `main_arena.gd:15,140-148`、`main_campaign.gd:84-92` | `theme_catalog.gd:15-47` |
| `data/themes/modern_forest/campaign.json` | `WaveManager._load_campaign` | 波次／首領突襲／局名 | `wave_manager.gd:24,72-153` |
| `data/themes_combat.json`（7 slots? → 實測 **11 slot_specs + 7 元素 + 7 themes**） | `ThemeCombat.load_catalog` | `crystal.gd:123,130`、`tower.gd:143-145`、`hero`?（無） | `theme_combat.gd:33-64` |
| `data/scene_ambient.json`（5 槽 × 7 主題） | `ThemeCombat.load_catalog`（同檔載入，`:47-56`） | `scene_ambient.gd:30` | `scene_ambient.gd` 5 槽 |
| `data/skills.json`（64 skills／13 progressions／26 palettes） | `SkillRuntime`（`skill_runtime.gd:7`）＋ `SkillFx.load_catalog`（`skill_fx.gd:6,17`） | Q/E/R 分級、技能卡升級 | `skill_runtime.gd:2-4` |
| `data/vfx/manifest.json` | `Fx.load_sprite_effect_manifest` | `Fx.play_sprite_effect`／`SkillFx.play` | `fx.gd:6,10-53` |
| `data/forest/forest_map.json`、`forest_buildings.json`、`asset_specs.json` | `ForestMap`（`forest_map.gd:8-9`）／`ForestBattlefield`／`IsoTerrain` | 地形、阻擋、塔位、兵營位、可破壞物 | `main_arena.gd:42-48` |
| `data/ui/dialogue.json` | `StoryDialogue` | 序幕／首領台詞 | `data/ui/dialogue.json` |
| `data/themes_combat.json` 的 `element_attacks`（7 元素） | `ThemeCombat.element_attack_id`（`:121-129`） | 元素彈視覺 | — |
| `data/ambient_units.json`（35）、`data/theme_units.json`（84） | **僅 `tools/` 離線工具鏈** | 無執行期讀者 | `tools/audit_report.json` `tool_only_data` 2 項 |

**資料流鐵律（現況已遵守）**：`data/*.json` 只被「查詢層」讀，不直接被玩法單元讀；玩法單元只問 `Balance.value()/total_pct()`、`Meta.has_feature()`、`TalentTree.*`、`ThemeCombat.fx_id()`、`ThemeCatalog.*`。唯一例外：`Main` 直接 `Balance.reset_run()` 與 `ThemeCatalog.select_theme()`。

---

## 6. 素材載入管線

### 6.1 靜態路徑（`preload`／`const`，可被 `audit_project.py` 直接解析）

| 類別 | 位置 | 數量／實證 |
|---|---|---|
| 音效 | `sfx.gd:5-18` `preload` | 14 個 wav |
| BGM | `music.gd:10-11` | 2 個串流 |
| 水晶貼圖 | `crystal.gd:15-20` | 6 個（idle/pulse/base/ring/broken/repair） |
| 箭塔貼圖 | `tower.gd:26-30` | 4 個（body/top_4dir/disabled/arrow）＋ `ARROW_EFFECT` manifest key |
| 字體 | `ui_theme.gd:10-16` | 4 層＋1 回退 |
| UI 九宮格 | `ui_theme.gd:5-7` `assets/ui/manifest.json` | — |
| 預設精靈 | `Art.*`（`art.gd`）＋ `hero.gd:448`（`Art.HERO_WALK` 兜底） | — |

### 6.2 動態路徑（審計工具抓到的 15 行 → 歸併 7 組）

| 組 | 模板 | 出處行號 | 鍵空間 | 缺檔行為（現況） |
|---:|---|---|---|---|
| D1 | `res://assets/sprites/%s_idle.png`、`%s_%s.png` | `enemy.gd:228`、`enemy.gd:237` | `SHEET_INFO[*].name` × `states` | **靜默**：idle 不存在直接 `return`（`:228-229`），維持佔位色塊；單一 state 缺檔 → `_optional_texture` 回 null，`_play_sheet_state` 落回 idle（`:251-258`） |
| D2 | `hero_%s_%s.png`、`hero_%s_nosword_%s.png`、`gear_weapon_%s_%s_%s.png`、`hero_gear_%s_%s_%s_0118.png`、`gear_%s_%s_%s_%s.png` | `hero.gd:351,356,361,419,424`（`_atlas_path`／`_weapon_path`／gear overlay） | action×facing×variant×slot×code | `_atlas_texture` 三層回落：action → walk → `Art.HERO_WALK`（`:443-454`） |
| D3 | `res://assets/anim_iso/hero_%s.tres`、`weapon_r_%s.png`、`%s_%s.png`、`body_%s_%s.png` | `hero_rig.gd`（4 行，審計 `dynamic_lines`） | action／dir／part | `hide_character_parts()` 靜默隱藏（`hero_rig.gd:329-330,349`） |
| D4 | `res://assets/terrain/` + `obj["file"]`／`prop["file"]` | `forest_battlefield.gd`（2 行）、`iso_terrain.gd`（1 行） | `data/forest/asset_specs.json` | 無檔案檢查；缺檔＝執行期 load 失敗（錯誤日誌） |
| D5 | `unit_<theme>_<slot>`／`element_attack_<el>`／`amb_<theme>_<slot>` | `theme_combat.gd:109,124,136` | 11 slot + 7 元素 + 5 氛圍槽 × theme | 統一 `Fx.has_effect()` 先問後播（`crystal.gd:124`、`tower.gd:144`、`crystal.gd:131`）→ **安全降級** |
| D6 | `data/skills.json` 的 skill id → `Fx` manifest key | `skill_fx.gd:54`（`if id.is_empty() or not Fx.has_effect(id)`） | 64 skills + 13 progressions | 跳過播放，`SkillFx.play` 回 null（`skill_runtime.gd:4`）→ **不影響結算** |
| D7 | `assets/sprites/gear_%s_%s_%s_%s.png` 變體碼表 | `hero.gd:25-36` `GEAR_VARIANT_CODES` | slot×code×action×facing | 與 D2 同一快取；`_gear_cache`（`hero.gd:128`） |

**快取與顯存（對照 `art-bible-v2.md` §2.1.4）**：

| 快取 | 位置 | 上界 | 是否符合 §2.1.4 |
|---|---|---|---|
| `hero._atlas_cache` | `hero.gd:117,443-454` | **無上界**（key=action_facing，最多 6×8=48 張全 4096×576） | ❌ 違反「按需加載、不得缓存 48 张」——列入 ADR-002 待辦 |
| `hero._overlay_cache`／`_gear_cache` | `hero.gd:127-128` | 隨 slot/action/facing 增長 | ⚠ 同一問題 |
| `enemy._sheet_states` | `enemy.gd:116,236-237` | 每 kind 5–7 張 | 可接受（單表 ≤ 10 張，且敵人數量大時共用同一 cache 前未共享 → 每隻敵人各自持有引用） |
| `Fx` 特效 frames | `fx.gd:53-98` | manifest 為準 | 可接受 |

> 實測依據：`assets/sprites/hero_*.png` 為 4096×576、8 幀（`art-bible-v2.md` §2.9 表），未壓縮 ≈ 9.4 MB／張；48 張全駐留 ≈ 450 MB／英雄。`_atlas_cache` 目前無淘汰機制（`hero.gd:443-454` 只寫不刪）→ ADR-002 決議改為 per-theme、per-(action, facing) LRU，上限 2 張常駐 + 預載 idle/walk。

### 6.3 離線審計（現況唯一自動化素材治理）

`python tools/audit_project.py --json tools/audit_report.json`（`tools/audit_project.py:1-10` 用法）：以「resources 可達性 + 動態前綴」近似判定，本輪實測結果（`tools/audit_report.json`）：

- 腳本 64（`scripts/*.gd`），孤立 1 = `scripts/sprite_stack.gd`（已裁定保留，見 `art-bible-v2.md` §4.5）
- 資料 17，孤立 0；`tool_only_data` 2（`data/ambient_units.json`、`data/theme_units.json`）
- 素材 1,747，未命中 1,101（67,821,029 bytes），重複組 48
- 動態路徑行 15（§6.2 的 7 組）

> 審計局限（ADR-004 要處理）：`audit_project.py:93-118` 對動態路徑只註冊「整個目錄前綴」為可達，因此 `assets/sprites/hero_*.png` 48 張一律算「已使用」而**不做逐檔／逐表驗證**；缺表只能在執行期發現，且 `enemy.gd:228` 是靜默的。

---

## 7. 存檔契約（Meta v2）

- 路徑：`user://meta.cfg`（`meta.gd:5`）；格式 `ConfigFile`（`:300-311`）
- 版本：`SAVE_VERSION := 2`（`meta.gd:8`）；語義註解 `:6-7`（0=僅 `[meta] unlocked`；1=雙星盤無版本鍵；2=雙星盤 + `save_version`）

| section/key | 型別 | 寫入行 | 讀取行 | 備註 |
|---|---|---|---|---|
| `meta/save_version` | int | `:302` | `:374` | `< SAVE_VERSION` 時只補版本鍵（`:400-402`） |
| `meta/essence` | int | `:303` | `:375` | 水晶星盤貨幣 |
| `meta/wins` | int | `:304` | `:376` | — |
| `meta/best_wave` | int | `:305` | `:377` | — |
| `meta/unlocked` | Array[String] | `:306` | `:365` | v0 遷移來源，v1/v2 為向後相容鏡像（`:394-397`） |
| `talents/ranks` | `{tree:{id:rank}}` | `:307` | `:356-364` | 雙星盤等級表 |
| `talents/hero_points` | int | `:308` | `:378` | — |
| `talents/hero_level` | int | `:309` | `:379` | — |
| `talents/hero_xp` | int | `:310` | `:380` | — |

**不寫入存檔的東西（設計紅線）**：`run_gold`、`Balance.run_bonus`、水晶 HP、塔增幅、水晶技能冷卻（GDD `economy-shop.md` §一、`crystal-active-skills.md` §3.2）。

**遷移矩陣**：`v0 → v2`（`unlocked` 陣列 → `talent_ranks["crystal"][id]=1`，`meta.gd:390-393`）；`v1 → v2`（只補 `save_version`，`:400-402`）。壞檔隔離：`load_save()` 解析失敗或型別不符 → `_quarantine_corrupt_save()` 另存 `user://meta_corrupt_<stamp>.cfg`（`:326-345`）→ `_reset_to_defaults()`（`:314-323`）。命中率探針：`tools/meta_cache_probe.gd`（27 PASS，`tools/README.md` 第 4 節）。

**跨 worktree 兼容約束（ADR-003 主題）**：`Meta` 的 `unlocked` 兼作舊 `CrystalTree` 介面（`is_unlocked/can_unlock/unlock`，`meta.gd:80-89`），舊樹 145 節點仍在 `crystal_tree.gd:1-617`，且 `crystal_panel.gd:81,88,104,118` 與 `cover_info_panel.gd:4` 仍讀它。故**不得刪 `CrystalTree` 或改 `unlocked` 語義**，直到 `CrystalPanel` 退役。

### 7.1 第二個設定檔 `user://ui.cfg`（本節由 `03-accessibility-spec.md` §3.3 C-4 補記）

> **更正**：本文件 §7 初版只記 `meta.cfg`，漏了實際在用的第二個存檔檔。由 art-director 的 `03-accessibility-spec.md` §3.3（C-4）指出，此處補記。

| 項 | 內容 | 證據 |
|---|---|---|
| 路徑 | `user://ui.cfg` | `cover_screen.gd:7`、`cover_info_panel.gd:9`（兩處各宣告一次 `const SETTINGS_PATH`，**未收斂到單一常量** → 記債-16） |
| 格式 | `ConfigFile`，**無版本鍵**（與 `meta.cfg` 不同：後者有 `save_version`） | `cover_info_panel.gd:176-194` |
| 既有 section | `audio`（`muted: bool`）、`story`（`prologue_seen` 等） | `cover_info_panel.gd:181-192`；`story_dialogue.gd` |
| 寫入方式 | **UI 就地讀寫**：`_build_settings()` 內 `cfg.load()` → `cfg.set_value()` → `cfg.save()`（每次按鈕都寫檔），**無快取、無壞檔隔離** | `cover_info_panel.gd:179-193` |
| 設定頁位置 | `cover_info_panel.gd:176-194 _build_settings()`，目前只有 1 顆「音效／音樂」靜音鈕 + 3 行說明文字 | 同上 |
| 與 `meta.cfg` 的隔離理由 | `meta.gd` 的壞檔隔離會 `_reset_to_defaults()`（`meta.gd:314-323`）整份重置 → 使用者的無障礙／音量偏好**不得**放進去 | `03-accessibility-spec.md` §3.3 |
| 可訪問性擴充 | `[access]` section 由 `03-accessibility-spec.md` §3.4 定義；`Access` 服務（第 12 個 autoload，見 §1.2 補述與 `ADR-006` 修正 A-1）唯讀此檔 | `03-accessibility-spec.md` §4 I-01 |

**由此產生的控制項（新增 C-19，**已由用戶裁定生效** 2026-12-24）**：任何新設定項一律寫 `user://ui.cfg` 的既有 section 或新增 section（無障礙統一在 `[access]`），**不得寫進 `user://meta.cfg`**（避免壞檔隔離把偏好清掉），亦不得新增第三個設定檔。配套：`Access`（第 12 個 autoload）唯讀此檔；`Fx.flash_scale` 由它驅動（`ADR-006` D-7）。

---

## 8. 主題包機制（現況 vs 契約）

| 契約項（`gdd/theme-pack-contract.md`） | 現況 | 證據 |
|---|---|---|
| 10 個統一 `theme_id` | `data/themes/index.json` 只有 `modern_forest` 一項 `enabled=true`；無 `format_version` | `data/themes/index.json:1-11` |
| `ThemeCatalog` 向後相容讀取 | 只讀 `id/display_name/campaign_path/enabled` + 根 `default_theme_id`，**不讀 `format_version`、不讀 `theme_pack_path`/`hero_roster`/`unlock_id`** | `theme_catalog.gd:26-46` |
| `hero_roster[theme_id] → hero_id` | **不存在**（`grep -rn "hero_roster" scripts/ data/` 0 命中） | — |
| `hero_<hero_id>_<action>_<DIR>.png` | **未使用**；`_atlas_path()` 回 `hero_<action>_<facing>.png`（H0 舊別名） | `hero.gd:349-359`（`:351` 為硬編碼回傳，含 `PIXELLAB_HERO_SKIN=true`，`:37`） |
| 八項門檻 G1–G8 與 `enabled` | `enabled` 只是一個 JSON 布林，**無任何校驗**（`theme_catalog.gd:59,77`） | — |
| VFX 對齊 10 ID | `data/themes_combat.json` 與 `data/scene_ambient.json` 各含 **7 個作廢平行 ID**（`modern_forest, ember_candle, void_cult, sunfire_host, frost_ice, blood_moon, venom_forest`） | 兩檔 `themes[].id` 實測 |
| `grant_fx_id` 覆蓋 5 技能 | 只映射 `skill_shock*/skill_frost*/skill_wall*/crystal_shield/aura_heal*/shatter_nova`，**缺 `skill_guard*`、`skill_frenzy*`**，未知 grant 回 `""` | `theme_combat.gd:161-174` |
| 主題切換入口 | `on_theme_chosen()`：`first_wave_started` 守衛 → `ThemeCatalog.select_theme` → `ThemeCombat.set_current` → `SceneAmbient.build` → `waves.reload_campaign` → `Balance.reset_run()` | `main_campaign.gd:81-95` |

---

## 9. 構建與導出

- 主場景：`res://scenes/cover.tscn`（`project.godot:8`）；封面 → 主戰鬥（`ui_transition.gd` 轉場，`main.gd:373-374`）
- 顯示：1600×900，`window/stretch/mode="canvas_items"`（`project.godot:27-29`）
- 渲染：`renderer/rendering_method="gl_compatibility"`（`project.godot:34`）與 `.mobile` 同值（`:35`）；`config/features` 已修正為 `PackedStringArray("4.7","gl_compatibility")`（`:9`，Task #3 修復，見 ADR-001）
- 貼圖過濾：`textures/canvas_textures/default_texture_filter=0`（nearest，`project.godot:33`）
- 清屏色：`Color(0.09,0.12,0.16,1)`（`project.godot:36`）
- 導出預設（`export_presets.cfg`）：Windows Desktop／runnable（`:3-5`）；`export_filter="all_resources"`（`:9`）；`exclude_filter`（**:11**）現含 `assets/_source/*,assets/_standby/*,_archive/*,design/*,tools/*,pixel_chars/*,*.miora,capture_rig.gd,capture_rig.gd.uid,capture_rig.tscn,減脂午餐菜單.md,assets/stacking/*,.tmp_art_review/*,docs/*`；`export_path="build/CrystalSurvivors.exe"`（`:12`）；`script_export_mode=2`（`:17`）；`binary_format/embed_pck=false`（`:24`）；`x86_64`（`:25`）；`s3tc=true`（`:27`）、`bptc=false`/`etc=false`/`etc2=false`（`:26,28,29`）

**合規核對**：`art-bible-v2.md` §2.8 要求排除 `assets/stacking/*` 與 `.tmp_art_review/*`；Task #3 已補（見 ADR-004 §合規）。`_archive/*` 被排除 → 本輪 `chest_unregistered.png` 等歸檔件不會進包（`:11` + `.gitignore:31`）。

---

## 10. 可測試性

1. **探針場景**：`tools/*.gd` + 同名 `.tscn`，直接 `get_node`／`main.get("towers")` 讀欄位（`main_arena.gd:3` 註解明示探針讀取契約）。現行 headless 回歸：`acceptance_probe`（30 PASS/2 SKIP）、`talent_probe`（88）、`meta_cache_probe`（27）、`ui_probe`（39）、`pace_probe`（38）、`aim_probe`（76）、`forest_smoke_probe`（64/64）、`full_campaign_probe`（10 PASS）等（`tools/README.md` 第 4 節）。
2. **呼叫口徑**：`<Godot 4.7> --headless --path . res://tools/acceptance_probe.tscn --quit-after 600`（`tools/README.md:84-87`）。
3. **可注入的命令列**：`--forest-seed=N`（`main_arena.gd:78-82`）；`--park`（`window_parker.gd:17-18`）；`--mode=passive|active|assisted`、`--max-wave=N`（`difficulty_curve_probe.gd`）。
4. **離線稽核**：`tools/audit_project.py`（§6.3）＋ `verify_talent_data.py`（145/175/58）、`validate_talents.py` 等（`tools/README.md` 第 1 節）。
5. **Sprint-1 探針基線（2026-12-24）**：`tools/probes/` 下 12 支 headless 探針（`probe_boot` 35、`probe_forest_seed` 5、`probe_hero_anim`、`probe_enemy_sheets`、`probe_talent_panel`、`probe_perf`、`probe_draw`、`probe_forest_seed_coverage`（50 seed）、`probe_modal_gate`、`probe_flash`、`probe_reset_run_state`、`probe_hud_pointer`）＋ 公開面快照 `face_snapshot.txt`；跑法與「綠」的判定見 `tools/probes/README.md`，逐條結果見 `05-sprint-01-qa.md`。**`probe_draw` 已證 G-1**：headless 下 `Control._draw()` 被呼叫、helper 可在宿主 `_draw()` 期內呼叫 `host.draw_*`（`DRAW_CALLED · HELPER_OK`）→ ADR-005 方案 A 成立（見 `adr/ADR-005` §8 G-1）。
6. **本輪實跑**：`godot.cmd --headless --path "D:/超級混亂" --quit` 退出碼 0，輸出僅啟動橫幅與退出清理告警（`WARNING: 6 ObjectDB instances were leaked at exit`、`ERROR: 3 resources still in use at exit`），無 `SCRIPT ERROR`。

**測試缺口（ADR-005 前置）**：`talent_chart.gd`、`talent_panel.gd`、`forest_map.gd`、`hero.gd`、`enemy.gd` 這五個巨型檔中，`hero.gd`／`enemy.gd` 有專屬探針（`hero_probe`、`wolf_probe` 等），但 **`talent_chart.gd`／`talent_panel.gd` 的行為探針只覆蓋資料與開關**（`talent_probe` 測 `TalentTree`+升級；`acceptance_probe` 測面板開關），**繪製／鏡頭／點擊命中沒有獨立探針**；`forest_map.gd` 有 `terrain_probe`／`forest_smoke_probe` 覆蓋生成與通行，但**坡道連續高度、流場**只有間接覆蓋。

---

## 11. 執行期風險清單（與 ADR 對應）

| # | 風險 | 影響 | ADR |
|---:|---|---|---|
| R1 | `_atlas_cache` 無上界（`hero.gd:117,443-454`） | 10 英雄切換會爆顯存（每張 9.4 MB 未壓） | ADR-002 |
| R2 | `_atlas_path` 硬編碼回傳（`:351`），`nosword` 分支成死碼（`:353-357`） | H1 無法接入而不覆蓋 H0 | ADR-002 |
| R3 | `grant_fx_id()` 缺 2 技能映射、7 個 legacy theme id | M7 上線時 VFX 靜默消失 | ADR-002／006 |
| R4 | `enemy.gd:228` 缺表靜默 `return`；`_optional_texture` 回 null 無警告 | 缺表＝無聲降級，難在 CI 攔 | ADR-004 |
| R5 | 幀數靠 `width/height` 推導（`enemy.gd:266,354`、`hero.gd:479-486`）但常數硬編 8 幀（`enemy.gd:31-32`） | wolf／boar 實測 5 幀 → 時序錯位 | ADR-004 |
| R6 | 巨型腳本無內部邊界（`talent_chart.gd` 1948 等） | 改一處怕連動；無單元探針 | ADR-005 |
| R7 | `play_active()` 只播特效（`crystal.gd:129-134`） | M7 五技能全無實際結算 | ADR-006 |
| R8 | `run_gold` 只進不出（`main.gd:177`） | M9 經濟無出口 | ADR-006 |
| R9 | 模態期間 `SkillRuntime.cast` 未被鎖（`main_input.gd:44-55,62-64`） | `summary` 顯示時仍可按 Q/E/R | ADR-006 |
| R10 | 舊 `CrystalPanel` 實例被 new 但永不 `open()`（`main_panels.gd:19-21` vs `:103-107`） | 死介面仍吃記憶體、`is_open()` 恆 false 的隱性狀態 | ADR-003 |
| R11 | 無預警 z 通道（`main_arena.gd:26-30` 只有 FxLayer z=50） | E-7 預警可能被特效遮 | 記於 §12 債-11 |
| R12 | `_drop_equipment()`／`Aura` 等每幀群組查詢（`tower.gd:160`、`crystal.gd:235`） | 120 敵時可接受（既有 p95 14.87 ms 基線），但無保護 | 觀察項 |

---

## 12. 架構債務登記（本輪只登記，不在 Phase 3 修）

| 債 | 內容 | 證據 | 處置 |
|---:|---|---|---|
| 01 | `hero_roster` 缺失、`hero_<action>_<facing>` 舊別名仍唯一路徑 | `hero.gd:349-359` | ADR-002（P0 前置，阻塞 H1 48 表） |
| 02 | VFX 目錄 7 個作廢 theme id 未遷 10 ID | `data/themes_combat.json`、`data/scene_ambient.json` | ADR-002（P1） |
| 03 | `CrystalPanel` 舊面板被 new 但不可達；`CrystalTree` 145 節點仍被它讀 | `main_panels.gd:19-21,103-107`；`crystal_panel.gd:81-118` | ADR-003 |
| 04 | 動態路徑靜默降級、無清單校驗 | `enemy.gd:228,251-258` | ADR-004（P0） |
| 05 | 幀數常數與實際表不符（8 vs 5/4） | `enemy.gd:31-32`；`wolf_idle` 3840×768 | ADR-004 |
| 06 | `hero.gd` 937 行、`enemy.gd` 893 行、`talent_chart` 1948、`talent_panel` 1327、`forest_map` 1196 | `wc -l` | ADR-005 |
| 07 | M7 `play_active` 無結算、無 `C` 鍵、無互斥鎖 | `crystal.gd:129-134`；`main_input.gd:47-77` | ADR-006 |
| 08 | M9 無商店、無定價、無 `shop_panel.gd` | `main.gd:177`；`scripts/` 無 shop 檔 | ADR-006 |
| 09 | 模態鎖未覆蓋 `SkillRuntime` | `main_input.gd:44-65` | ADR-006 |
| 10 | `_atlas_cache` 無上限 | `hero.gd:117,443-454` | ADR-002 |
| 11 | 預警 z 通道未分層 | `main_arena.gd:26-30` | Phase 4 視覺 Epic |
| 12 | `ThemeCatalog` 不校驗 `format_version`／八項門檻 | `theme_catalog.gd:26-46` | ADR-002 |
| 13 | `data/themes/index.json` 缺 `format_version` | 實測檔內容 | ADR-002 |
| 14 | `data/<theme>/` 只有 `modern_forest`（E-3） | `find data/themes` | ADR-002／Phase 4 |
| 15 | `scripts/sprite_stack.gd` 為唯一孤立腳本 | `tools/audit_report.json` | 保留（`art-bible-v2.md` §4.5），接受 |

---

## 13. 證據索引

| 結論 | 證據 |
|---|---|
| 11 autoload 與順序 | `project.godot:11-23` |
| features 已修 gl_compatibility | `project.godot:9`（diff：`PackedStringArray("4.7", "gl_compatibility")`） |
| 顯示 1600×900 + canvas_items、nearest | `project.godot:27-29,33` |
| 4 個 `.tscn` 皆單根 | `scenes/*.tscn` 各 6 行 |
| 狀態機三態與遷移 | `main.gd:12,141-148,233-236`；`main_campaign.gd:104-130` |
| 模態鎖單一入口 | `main_panels.gd:40-61`；`main.gd:89-90` |
| 逐幀 HUD 刷新 | `main.gd:103-121` |
| 波次訊號鏈 | `wave_manager.gd:4-12,203-256`；`main.gd:124-132,233-264` |
| 產金公式 | `main.gd:177,186-192` |
| 數值公式與硬上限 | `balance.gd:7-9,61-81` |
| 動態路徑 15 行 | `tools/audit_report.json` `dynamic_lines` |
| 審計總量 64/17/1747/1101/48 | `tools/audit_report.json` |
| 英雄 48 表尺寸 | `art-bible-v2.md` §2.1.1／§2.9；`hero.gd:11-16,479-486` |
| G-1：headless `_draw` 可跑、helper 可呼叫 `host.draw_*` | `tools/probes/probe_draw.gd` → `DRAW_CALLED · HELPER_OK`（commit `998d95f`）；`adr/ADR-005` §8 |
| wolf／boar 幀數實測 | `wolf_idle` 3840×768=5 幀、`wolf_hurt/death` 3072×768=4 幀、`wolf_walk` 6144×768=8 幀；boar 同構（`boar_move` 6144×768） |
| 7 個 legacy theme id | `data/themes_combat.json` `themes[].id`、`data/scene_ambient.json` `themes[].id` |
| `grant_fx_id` 缺 2 技能 | `theme_combat.gd:161-174` |
| `hero_roster` 0 命中 | `grep -rn "hero_roster" scripts/ data/` 無輸出 |
| `play_active` 只播特效 | `crystal.gd:129-134`（註解自述 `:128`） |
| 舊 `CrystalPanel` 不可達 | `main_panels.gd:19-21`（new）vs `:103-107`（只開 `talent_panel`） |
| `CrystalTree` 145 節點 | `crystal_tree.gd` `"id":` 計數 145；`tools/README.md` 第 1 節「145 / 175 / 58」 |
| 存檔 v2 欄位 | `meta.gd:300-311,348-402` |
| 導出排除項 | `export_presets.cfg:11` |
| headless 實跑無 SCRIPT ERROR | 2026-12-24 實測輸出（§10.5） |

---

*本文件為 STAGE3-ARCH（Task #8）產出，寫入路徑 `docs/studio/03-architecture.md`。本輪只寫文件，未修改 `scripts/`、`data/`、`assets/`、`project.godot`、`export_presets.cfg`，未執行任何 git 操作。*
