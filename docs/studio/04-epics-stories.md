# Phase 4 · Epic 與 Story 拆分（04-epics-stories）

- 文件編號：`PHASE4-SCAFFOLD` / `docs/studio/04-epics-stories.md`
- 建立：2026-12-24　·　角色：程基岩（engineering-lead）
- 上游：`docs/studio/03-architecture.md`、`adr/ADR-001`~`ADR-006`、`03-architecture-review.md`（§8 依賴矩陣／§9 裁定記錄）、`03-accessibility-spec.md`、`gdd/*.md`、`02-art-bible-v2.md`
- 本文件回答四件事：**（1）8 個 Epic 拆到 Story 級；（2）Sprint-1 放什麼（一週體量，零 BLK 依賴）；（3）Phase 5 開工前必須關掉的 4 個 BLK 判據；（4）現在明確不要開的 Story。**
- 狀態圖例：`✅ 已完成` ／ `⬜ 待辦` ／ `⛔ 被阻斷`（括號註明等什麼）

---

## 0. 現況摘要

| 項 | 數字 |
|---|---|
| Epic | **8**（EPIC-0 ~ EPIC-7） |
| Story | **70**（EPIC-0 14／EPIC-1 7／EPIC-2 6／EPIC-3 9／EPIC-4 13／EPIC-5 7／EPIC-6 5／EPIC-7 9）—— 比 v1 多 3 支：`S0-14`（U-1 指標守衛）、`S5-07`（商店可發現性）、`S7-09`（Boss 血條），來自 `04-ux-spec.md` §8.5 |
| 已完成（本輪 Phase 4 預製作） | **2**（`S0-01` `probe_boot`、`S0-02` `probe_forest_seed` ＋ `forest_golden.json`） |
| Sprint-1 候選 | **12**（全部屬 EPIC-0，零 BLK 依賴；v1.1 新增 `S0-14`） |
| Phase 5 開工前必關 BLK | **4**（BLK-1／BLK-2／BLK-3／BLK-4；其中 BLK-4 已關） |
| 類型分布（含複合標記） | 含代碼 53（其中純代碼 46）／含探針 15（純探針 11）／含數據 5／含工具 4／含美術 1 |

> **一句話**：EPIC-0（治理地基）可以立刻開；EPIC-1／2 可並行；EPIC-3 的步 1–4 在 Sprint-1 之後就可以動；**EPIC-4／EPIC-5 已解鎖**（BLK-3 已關，見 §10）；EPIC-6 在 EPIC-3 之後；EPIC-7 由 `Access` 起頭。

---

## 1. EPIC-0 · 治理地基（探針、E-9／E-10、模態鎖、新局重置）

**為什麼它排第一**：6 份 ADR 的 41 條驗收今天**一條都不能自動跑**（BLK-1）；E-9／E-10 是兩個 3–20 行就能修掉的**可見缺陷**；模態鎖（債-09）與 `_reset_run_state()` 是 M7／M9 的地基——**先修再擴**比事後補便宜。
**不依賴任何 BLK**（BLK-1 本身就是它在解）。

| ID | Story | 類型 | 前置 | 驗收證據 | DoD 一句話 |
|---|---|---|---|---|---|
| `S0-01` | `tools/probes/probe_boot.gd`：11 個 autoload 就位 ＋ ADR-001 三條渲染基線 | 探針 | — | `tools/probes/probe_boot.gd`；`--headless` 退出 0、`RESULT pass=35 fail=0` | **✅ 已完成**：`--headless -s` 實跑 `pass=35 fail=0`，印出 11 個 autoload 名稱 |
| `S0-02` | `probe_forest_seed.gd` ＋ `forest_golden.json`（5 seed × 6 陣列 SHA-256 ＋ aggregate ＋ args 摘要） | 探針 | — | `tools/probes/probe_forest_seed.gd`、`tools/probes/forest_golden.json` | **✅ 已完成**：首跑 WRITE、再跑 `pass=5 fail=0`（同 hash） |
| `S0-03` | 把「新局重置」抽成 `main_campaign._reset_run_state()`（`Balance.reset_run`／`apply_equipment`／`run_gold`／M7 `cd_left`／M9 `run_boost` 全走它） | 代碼 | `S0-01` | `git diff` 只有 `main_campaign.gd`；`probe_boot` 仍 PASS | `begin_run()` 與 `on_theme_chosen()` 只呼叫它，新增局內狀態只需改一處（I-15） |
| `S0-04` | **E-9**：`ACTION_PLAY_FRAMES := {"dead": 4}` ＋ `_advance_action()` 截幀（**不動 `hframes`**） | 代碼 | `S0-08` | `probe_hero_anim`：`hframes==8`、`_play_frames("dead")==4`、死亡 0.4 s±1 幀 | 死亡動畫不再播重複的後 4 幀（消除「站起再倒」） |
| `S0-05` | **E-10**：`Fx.flash_node()` ＋ `Fx.flash_scale` ＋ 3 個呼叫點收斂 ＋ `HeroRig.flash()` 薄轉發 ＋ **`Fx.flash_node()` 內建 0.33 s 最小間隔**（≤3 次／秒）＋ **`hero.gd:650` 呼叫端守衛** `if _action != "hurt"`（`hurt` 圖集自帶 +78%~+83% 提亮，防二次提亮；美術重烘後可拆） | 代碼 | `S0-08` | `probe_hero_anim`；`flash_scale=0` 時 `modulate` 恆白且不建 tween；`hurt` 期間 `flash_node` 呼叫數 = 0 | 全 repo 只有 3 個 `flash_node` 呼叫、0 個新 `create_tween` 閃光（I-32）；同一幀只有一個提亮來源 |
| `S0-06` | **債-09 第二半 ＋ R-UX-3**：① `modal_lock_active()` 判定範圍擴為「**任何覆蓋層**」（強制模態 ＋ 商店 ＋ 側邊面板，ux-spec U-2）；② `main_input.gd` 加 6 行 **L4 前置守衛**（白名單 `1`–`4`／空格／`=`／`Esc`，照抄 ux-spec §1.5，U-3）；③ `skill_runtime.cast()` 與 `crystal_active.cast()` 吃同一道 gate | 代碼 | — | 探針：卡片／事件／summary／商店 開啟時 `cast()` 回 `false`，`Q/E/R` 與 `C` 按了無反應 | 任何覆蓋層開啟時戰鬥輸入全封（I-30；ux-spec R-UX-3／U-2／U-3） |
| `S0-07` | 公開面快照 `face_snapshot.txt`（`class_name`／公開 method／signal／`@export`） | 探針 | `S0-01` | `tools/probes/face_snapshot.txt` | 拆檔前先有 diff 基準（I-22 可驗） |
| `S0-08` | `probe_hero_anim.gd`：48 表路徑集合 ＋ `frames==8` ＋ `_atlas_path` 解析結果 | 探針 | `S0-01` | `tools/probes/probe_hero_anim.gd` | 48 條路徑與拆前集合逐項相同（I-21） |
| `S0-09` | `probe_enemy_sheets.gd`：9 個 `KIND_NAMES` × 各 state 的 sheet 路徑與 `frames` | 探針 | `S0-01` | `tools/probes/probe_enemy_sheets.gd` | `MISSING_SHEETS` 為空；wolf 5／4 幀與實測一致 |
| `S0-10` | `probe_talent_panel.gd`：兩個 `tree_id` × 三個選中狀態跑 `debug_*`，輸出 `debug_label_rects()` | 探針 | `S0-01` | `tools/probes/probe_talent_panel.gd` | 詳情面板拆分前後 rect 清單逐項相等（ADR-005 步 5/6 的守門） |
| `S0-11` | `probe_perf.gd`：600 幀中位數 ＋ `Performance.get_monitor()` 快照 | 探針 | `S0-01` | `tools/probes/probe_perf.json` | 拆檔前後中位數差 < 5%（I-25） |
| `S0-12` | **`probe_draw.gd`（G-1 先驗）**：headless 下 `Control._draw()` 是否被呼叫；helper 能否在 `_draw()` 期間呼叫 `host.draw_*` | 探針 | `S0-01` | 探針自報 `DRAW_CALLED` / `SKIP`（**不許偽綠**） | 判定 ADR-005 D-2 走方案 A 還是退路方案 B |
| `S0-13` | 森林 golden 覆蓋度：50 seed 的 hash 分佈（替 `S0-02` 的 5 seed 補代表） | 探針 | `S0-02` | `tools/probes/forest_seed_coverage.json` | 確認 5 seed 的 hash 不出現「全同」的分支收斂（G-11） |
| `S0-14` | **HUD 指標守衛（ux-spec U-1／U-9 前半）**：`hud.is_pointer_over_ui() -> bool`（查 HUD／面板的 `Control` 命中）＋ `hero.gd:237-239` 的近戰判定在指標落在 UI 上時 `return` | 代碼 | — | 探針 `probe_hud_pointer`：`is_pointer_over_ui() == true` 時不進近戰分支；`probe_boot` 仍 `pass=35` | 點 HUD 按鈕不再順帶揮一刀（I-33）；**`S4-11`／`S5-03` 的硬前置** |

---

## 2. EPIC-1 · 主題與英雄身分契約（ADR-002）

**前置**：`S1-01` 是 **BLK-2** 的關閉者（不落地就不准進 H1 48 表）。`grep -rn "hero_roster"` 目前 0 命中。

> **本輪新發現（art-director `04-asset-spec` §3.5，我已用 md5 復算確認）**：`hero_attack_<DIR>.png` 與 `hero_attack_wave_<DIR>.png` 的 **8 個方向逐位元組完全相同**（S 兩張的 8 幀 md5 都是 `[ecd26958, 066e23d6, b9c89feb, efa09dc8, b4bf32b6, efa09dc8, 066e23d6, ecd26958]`）→ 所謂「48 表」實際只有 **40 張唯一圖**，普攻與波攻共用同一套動畫；另 `attack` 是**回文 5 幀**（f0=f7、f1=f6、f2=f5，第 1 與第 8 幀＝idle 幀）。**處置待主理人拍板（art 的 R-2）**：(a) 併回 1 套（省 8 檔，`_atlas_texture()` 對 `attack_wave` 回退讀 `attack`，**成本 0.25 人日**）／(b) 重製 `attack_wave`。**在拍板前 `S0-08` 的 48 條路徑斷言照舊（48 條「邏輯路徑」不變），但探針要另出一行 `duplicate_sheets: 8`**，免得下一個人以為是 bug。

| ID | Story | 類型 | 前置 | 驗收證據 | DoD 一句話 |
|---|---|---|---|---|---|
| `S1-01` | `hero_roster[theme_id] → hero_id` 落地：`ThemeCatalog.hero_roster()`／`hero_id_for(theme_id)`；`data/themes/index.json` 加 `hero_roster`（H0 = `h0_forest_monkey`） | 數據+代碼 | — | `probe_hero_anim`（含 `hero_id` 解析） | `hero_roster` 有值、10 主題皆可解析、未知主題回落 H0（**BLK-2 關閉判據 1/3**） |
| `S1-02` | `data/themes/index.json` 升 `format_version: 2`；`ThemeCatalog` 校驗版本與八項入場門檻 G1–G8 | 數據+代碼 | `S1-01` | 探針：舊檔（無 `format_version`）仍可讀，缺門檻時 `enabled` 不得為 true | `ThemeCatalog` 不再把 `enabled` 當「一個布林」直接信（債-12） |
| `S1-03` | `hero.gd::_atlas_path()` 改走 `hero_id`（`hero_<hero_id>_<action>_<DIR>.png`），H0 別名回落；**刪 `nosword` 死碼**（`:353-357`） | 代碼 | `S0-08`、`S1-01` | `probe_hero_anim` 48 條路徑集合 | H0 用別名、H1 用工單名，行為等價（**BLK-2 關閉判據 2/3**） |
| `S1-04` | `_atlas_cache`／`_overlay_cache`／`_gear_cache` 上界與清空點（`on_theme_chosen`／`begin_run`） | 代碼 | `S0-03` | 探針：切主題 3 次後快取 size 不增（I-8） | 快取不會隨切主題無限長（G-7 的數字待實測，先設保守上界） |
| `S1-05` | `LEGACY_THEME_ALIAS`（7 個作廢主題 ID → 10 ID）＋ `data/themes_combat.json`／`scene_ambient.json` 遷移 | 數據+代碼 | `S1-02` | `probe_theme_fx`：7 個舊 ID 都能查到非空 `fx_id` | 舊 VFX 目錄不改檔名也能對到 10 主題（債-02） |
| `S1-06` | `ThemeCombat.set_current()` 未知字串回落 `DEFAULT_THEME`（不崩、不空轉） | 代碼 | `S1-05` | 探針：`set_current("不存在")` → `current == DEFAULT_THEME` | 任何未知主題字串都不會讓 VFX 靜默全滅（I-9） |
| `S1-07` | `data/themes/<id>/` 7 個目錄占位（`modern_corp`／`ancient`／`xuanhuan`／`magic`／`tech`／`demon`／`divine`／`chaos` 中的 7 個，E-3） | 數據 | `S1-02` | 目錄存在且 `campaign_path` 可解析 | 10 主題的資料夾不再是「只有 `modern_forest`」 |

---

## 3. EPIC-2 · 素材管線校驗（ADR-004）

**前置**：`S2-01` 的 manifest 是所有 L1 檢查的底座；`S2-03` 是 E-9 的防漂移（與 `S0-04` 互相對鎖）。

| ID | Story | 類型 | 前置 | 驗收證據 | DoD 一句話 |
|---|---|---|---|---|---|
| `S2-01` | `tools/verify_asset_manifest.py`：7 組模板顯式展開 → `tools/asset_manifest.json`（`exists`／`frames`） | 工具 | — | `tools/asset_manifest.json`＋腳本退出碼 | 7 組動態路徑全部列得出來、缺檔會被點名 |
| `S2-02` | L2 可觀測降級：`Enemy.MISSING_SHEETS`／`Hero.MISSING_ATLASES`／`ForestTerrain.MISSING_OBJECTS`；**每 path 只 `push_warning` 一次**（Dictionary 去重） | 代碼 | `S2-01` | `probe_enemy_sheets`／`probe_hero_anim` | 缺表不再靜默（`enemy.gd:228` 前先警告），且不刷屏（I-18） |
| `S2-03` | `duplicate_halves` 檢查：8 幀圖集「後半 == 前半」→ 與 `ACTION_PLAY_FRAMES` 對帳（`idle` 豁免） | 工具 | `S2-01`、`S0-04` | `verify_asset_manifest.py` 輸出 `duplicate_halves` | E-9 的表不會與素材漂移（表格一改就 fail） |
| `S2-04` | `opaque_pixels > 0` 空圖斷言（P0 事故教訓：`tower_top_4dir.png` 曾 0 opaque） | 工具 | `S2-01` | 同一支腳本的 `empty_images` 段 | 交付的空 PNG 在 CI 就被擋（I-20） |
| `S2-05` | L3 回歸探針 `probe_asset_manifest.gd`：啟動一幀後斷言三張缺失表為空、48 表 `frames==8` | 探針 | `S2-02` | `tools/probes/probe_asset_manifest.gd` | 缺檔在回歸期就紅（不是等到玩家看見色塊） |
| `S2-06` | `export_presets.cfg:11` `exclude_filter` 十項斷言（I-19） | 探針/工具 | `S2-01` | 腳本內 `EXCLUDE_REQUIRED` 清單比對 | 導出時這 10 條規則一條都不能少 |

---

## 4. EPIC-3 · 巨型腳本拆分（ADR-005，9 步）

**前置**：`S0-01`~`S0-13`；**`S3-09` 另需 `S0-12`（G-1）的結論**。每步一個提交、一步一檔（I-26）。
**回退判據**：`S3-08` 的森林 hash 不等 → **立刻回退，不看原因**。

| ID | Story | 類型 | 前置 | 驗收證據 | DoD 一句話 |
|---|---|---|---|---|---|
| `S3-01` | `enemy.gd` → `enemy_anim.gd`（`SHEET_INFO` 補 `WOLF` → 刪狼專用路徑）＋ **E-4 常量改動態** | 代碼 | `S0-09` | `probe_enemy_sheets`；狼 `scale`/`offset` 差 < 0.5 px（G-5） | 兩套動畫併成一套、`WOLF_ATTACK_TIME`/`WOLF_HURT_TIME` 消失 |
| `S3-02` | `enemy.gd` → `enemy_status.gd`（元素／反應／狀態，零行為變更） | 代碼 | `S3-01` | `probe_enemy_sheets`；元素反應 6 組黃金值 | 反應鎖時長與拆前一致 |
| `S3-03` | `enemy.gd` → `enemy_ai.gd`（9 怪種 tick＋索敵） | 代碼 | `S3-02` | 跑 3 波不崩、敵人不卡住 | 每怪種行為與拆前同 |
| `S3-04` | `hero.gd` → `hero_anim.gd`（圖集與圖層，純搬移） | 代碼 | `S0-08`、`S1-03` | `probe_hero_anim` 路徑集合不變 | `hero.gd` ≤ 700 行（主動技簇不拆，見 ADR-005 D-5） |
| `S3-05` | `talent_panel.gd` → `talent_panel_detail.gd`（`_refresh_detail` 270 行拆 5 個子 builder） | 代碼 | `S0-10` | `probe_talent_panel` rect 清單逐項相等 | 單一函式 ≤ 120 行、呼叫順序與原函式一致 |
| `S3-06` | `talent_panel.gd` → `talent_panel_build.gd`（`_build*` 族） | 代碼 | `S3-05` | `probe_talent_panel`；`debug_reset_confirm()`/`debug_close_modal()` | 節點樹層級不變 |
| `S3-07` | `forest_map.gd` → `forest_map_flow.gd` ＋ `forest_map_validate.gd` | 代碼 | `S0-02` | `probe_forest_seed` `pass=5 fail=0` | hash 不變（flow／validate 不參與生成） |
| `S3-08` | `forest_map.gd` → `forest_map_gen.gd`（**最高風險**：搬生成碼） | 代碼 | `S3-07`、`S0-13` | `probe_forest_seed` 六陣列 hash 逐位元相等 | **hash 不等即回退**（I-21） |
| `S3-09` | `talent_chart.gd` → `talent_chart_render_bg/nodes/fg.gd` | 代碼 | `S0-12`（G-1 結論） | `probe_draw` 依結論走方案 A 或 B；`probe_talent_panel` 仍 PASS | 三層繪製分離、可只 `queue_redraw()` 變動層 |

---

## 5. EPIC-4 · M7 水晶主動技（ADR-006 S-3 ~ S-6）

**前置**：`S0-06`（模態鎖）、`S0-03`（`_reset_run_state`）、`S0-14`（U-1 指標守衛，HUD 按鈕的硬前置）。**BLK-4 已關**（`C` 鍵 ＋ HUD 按鈕）；**BLK-3 已關**（GDD §4.4 R-1／R-2 與 `04-ux-spec.md` 均已落盤並提交）。

| ID | Story | 類型 | 前置 | 驗收證據 | DoD 一句話 |
|---|---|---|---|---|---|
| `S4-01` | `data/skills/crystal_active.json`（5 技能 `CD_base` 30/45/40/50/35、`D`、`grant`、`icon`）；對 GDD §3.1 五欄表逐項校對（G-4） | 數據 | — | `probe_crystal_active` 讀表 | 5 技能的數值只有這一個來源，`crystal.gd` 內零硬編碼（GDD §3.5） |
| `S4-02` | `crystal_active.gd` 狀態機：`cd_left`／`gcd_left`／`active_effect`／`selected`／`plans`／`tick()`／`begin_run()` | 代碼 | `S4-01`、`S0-03` | `probe_crystal_active` | 5 個 `cd_left` 波間繼續倒數、`begin_run()` 全清 0（I-28） |
| `S4-03` | `cast()` 原子判定 ＋ 冒煙探針 `probe_crystal_active.gd` | 代碼+探針 | `S4-02` | 連兩幀 `cast()`：第 2 次 `false`、`cd_left` 只扣一次（I-27） | 同幀雙觸發只結算一次（GDD E-1） |
| `S4-04` | 結算 `skill_shock`（8 m 內 300 傷害；精通 12 m ＋ `knockback(1.6)`） | 代碼 | `S4-03`、`S0-06` | 探針黃金值（V-4） | 傷害與半徑與 GDD §3.3 一致 |
| `S4-05` | 結算 `skill_frost`（非首領定身 1.5/2.5 s；**首領 `Enemy.BOSS=8` 免疫定身 → 減速 50%、時間減半**） | 代碼 | `S4-04` | 探針：首領分支 | 首府不會被無腦定住（GDD §3.3） |
| `S4-06` | 結算 `skill_wall`（`shield += 400`、上限 `crystal.max_hp × 0.5`、5 s 後移除、精通反彈 20%） | 代碼 | `S4-04` | 探針：上限與到期 | 護盾不覆蓋開局護盾邏輯（GDD E-2） |
| `S4-07` | 結算 `skill_guard`（2／3 名臨時守衛 15 s，不計兵營容量、不消耗補員、共用 `guard_soldier.gd`） | 代碼 | `S4-04` | 探針：生成數量與到期消失 | 水晶碎裂時一併清除（GDD E-4） |
| `S4-08` | 結算 `skill_frenzy`（`fire_rate × 1.5` 受 `HERO_FIRE_RATE_MAX=3.0` 約束、吸血 15%、精通 +30% 傷害） | 代碼 | `S4-04` | 探針：上限被 clamp | 英雄死亡時狂熱立即中止（GDD E-4） |
| `S4-09` | `theme_combat.gd::grant_fx_id()` 補 `skill_guard*`／`skill_frenzy*` 4 個映射；特效缺失不影響結算 | 代碼 | `S1-06` | `probe_crystal_active`：10 個 grant 全回非空 id | GDD E-5：結算照常、特效缺失不讓技能失效 |
| `S4-10` | `C` 鍵 ＋ `crystal_active` InputMap action（與 `03-accessibility-spec.md` I-09 同批） | 代碼 | `S4-03` | 探針：`C` 按下 → `cast` 被呼叫一次 | 鍵位可重映射（S10 不漏格） |
| `S4-11` | **HUD 水晶技能按鈕**（徽章 `badge_act.png` ＋ 技能名文字 ＋ 冷卻環；四種禁用原因各有文字；`mouse_filter = STOP`，位置尺寸照 ux-spec §4.3）＋ **`main._try_cast_active()` 單一入口**（`crystal_active` action 與按鈕 `pressed` 都指它，ux-spec U-7）＋ 標籤走 `Access.bind_label("crystal_active")`（U-8） | 代碼 | `S4-03`、**`S0-14`** | 探針：`disabled` 與文字；headless 建控件不崩；**`is_pointer_over_ui()==true` 時不觸發 `attack_melee`（U-1 生效）** | 三重編碼、不只靠顏色、不與左右鍵攻擊衝突（ADR-006 D-3／I-33／ux-spec §4.3） |
| `S4-12` | 波間預選控件（`selected`／`plans`；`skill_slot_2/3/extra` 重釋義為方案數，上限 4）——**GDD R-1 定為「輕量控件（非模態）」，可跳過** | 代碼 | `S4-11` | 探針：方案數 1→4；跳過時沿用上次武裝 | 非模態、不進強制隊列、不與商店互斥（GDD R-1） |
| `S4-13` | 冷卻顯示與提示文案（就緒／冷卻 Ns／互斥中／先關閉面板） | 代碼 | `S4-11` | `probe_talent_panel` 風格快照 | 4 種拒絕原因都有文字，不只灰階 |

---

## 6. EPIC-5 · M9 商店與經濟（ADR-006 S-7 ~ S-8）

**前置**：~~BLK-3~~ **已關**（GDD R-1 ＋ ux-spec §4.6／§5.3：商店＝PREP 可選覆蓋層，`panel_shop`（`B`）／HUD 按鈕，不排隊、不與事件互斥）→ EPIC-5 **解鎖**。`S5-01` 可獨立開；`S5-03` 需 `S5-02` ＋ `S0-06` ＋ `S0-14`。

| ID | Story | 類型 | 前置 | 驗收證據 | DoD 一句話 |
|---|---|---|---|---|---|
| `S5-01` | `shop_logic.gd`（純邏輯）：白名單 6 類、`price_final`、折扣取 max、`4(+1)` 位、保底 2 位、每波次數上限、種子 RNG | 代碼 | — | `probe_shop_logic`（20 seed 復算，V-7~V-9） | 不需 UI 就能複算 GDD B2／B3 |
| `S5-02` | `shop_panel.gd`（UI，形狀照 `event_panel`） | 代碼 | `S5-01` | 探針：`show_shop` → `is_showing()` | UI 不持有 `run_gold`（只讀 `host.run_gold`） |
| `S5-03` | **商店入口 ＋ 3 個 gate 補鎖**：`panel_shop`（預設 `B`，**命名照 ux-spec §3.1 裁定，不取 `open_shop`**）＋ HUD「商店 [B]」按鈕 → 只在 `state == PREP` 且 `not modal_lock_active()` 時 `shop_panel.open()`；`Esc`／再按 `panel_shop`／離開鈕關閉。**併入**：`_start_next_wave()` 4 個 gate 加 `not shop_panel.visible`（U-4）；`close_top_modal()` 最前補 `shop_panel.close()`（U-5）；商店開啟時只放行 `panel_shop`／`Esc`／`I`/`K`/`H`（U-2）。**`_on_wave_cleared`／`_on_card_picked` 一字不改**（GDD R-1） | 代碼 | `S5-02`、`S0-06`、`S0-14` | 探針：`[BATTLE]` 按 `B` 無反應；商店開著按空格不開波、`I`/`K`/`H` 先關商店再開；技能 `cast()` 回 `false`（I-30） | 商店是「可選覆蓋層」而非排隊模態，開啟期間一律計入 `modal_lock_active()`（ux-spec §5.3） |
| `S5-04` | `tower.run_boost` ＋ `apply_run_boost()` ＋ `reset()` 清空 | 代碼 | `S0-03` | 探針：`begin_run()` 後全塔 `run_boost == {}` | 塔增幅不跨局、不寫 `Meta`（I-29） |
| `S5-05` | `shop_mercenary`（需 `Meta.has_feature("mercenary")`；援軍 1 波） | 代碼 | `S5-01` | 探針：無 feature 時不入池 | 商品池依 feature 正確篩選 |
| `S5-06` | 日誌事件 `shop_offer`／`shop_buy`／`shop_skip` ＋ `run_gold` 三處寫入斷言 | 代碼+探針 | `S5-03` | `grep -n "run_gold" scripts/` 寫入行 = 3（V-8） | 金幣封閉：只有開局／產金／扣款（C-15） |
| `S5-07` | **商店可發現性兜底**（ux-spec §4.7／R-UX-1）：`hud.set_prep_mode()`（U-9 後半）＋「商店 [B]」鈕**首次**進入 PREP 呼吸高亮 1.5 s（`cyan_hi` alpha 0.45↔1.0，≤1 次/秒）；**A-01 閃光關 → 不建 `Tween`**，改靜態 2 px `cyan_hi` 框、金幣提示 5 s→8 s；`run_gold < 最低價` → 灰階 `steel` 框 ＋ 文案「金幣還不夠」；**非模態、不搶焦點、不擋空格開波** | 代碼 | `S5-03`（A-01 接線待 `S7-01`） | 探針：`flash=false` 時 0 個新 `Tween`；`run_gold=20` 時框色＝`steel`；只亮 1 次 | 只加一個 `Tween`，不改任何邏輯與模態（ux-spec §4.7 四條約束） |

---

## 7. EPIC-6 · 舊星盤退役（ADR-003 S1 ~ S4）

**前置**：EPIC-3 的 `talent_panel` 相關拆分（避免在 1948 行裡搬引用）。

| ID | Story | 類型 | 前置 | 驗收證據 | DoD 一句話 |
|---|---|---|---|---|---|
| `S6-01` | 移除 `main_panels.gd:19-21` 的 `CrystalPanel.new()`（保留檔案、只斷實例） | 代碼 | — | `probe_boot` 仍 PASS；`main.get("crystal_panel") == null` | 不再 new 一個永不 `open()` 的舊面板（債-03） |
| `S6-02` | 遷 `is_open()` 呼叫方到 `talent_panel`（`main_panels.gd:103-107`） | 代碼 | `S6-01` | `toggle_side_panel("crystal")` 行為不變 | 舊 `is_open()` 不再被任何路徑查 |
| `S6-03` | 凍結 `crystal_tree.gd`（標 `@deprecated` ＋ 探針斷言無新引用） | 代碼+探針 | `S6-02` | `grep` 引用數 = 1（`meta.gd` 的相容介面除外） | 145 節點不再被新程式讀 |
| `S6-04` | 刪 `crystal_panel.gd`／`crystal_tree.gd`（＋ `audit_report.json` 重跑） | 代碼 | `S6-03` | `dead_scripts` 不新增（V-8） | 舊樹退休，`unlocked` 相容介面同步收斂（I-12） |
| `S6-05` | 存檔 key 集合探針：讀寫一次 `meta.cfg` 比對 section/key/型別 | 探針 | — | `probe_meta_keys` | 任何新欄位都只增不改（I-11） |

---

## 8. EPIC-7 · 可訪問性實現（`03-accessibility-spec.md`）

**前置**：`Access`（`S7-01`）是所有其他 Story 的底座；`S7-06` 與 `S4-10` 共用 `main_input.gd` 改點。

| ID | Story | 類型 | 前置 | 驗收證據 | DoD 一句話 |
|---|---|---|---|---|---|
| `S7-01` | `scripts/access.gd` ＋ `project.godot` 加第 12 個 autoload ＋ `user://ui.cfg[access]` 讀寫 ＋ 預設值 ＋ `changed` 訊號 | 代碼 | — | `probe_boot` 的 autoload 數 11→12 版本；`ui.cfg` 往返 | `Access` 唯讀 `ui.cfg`、零下游依賴（C-19 生效） |
| `S7-02` | `Fx.flash_scale = Access.flash_scale()` 接線 ＋ 「閃光關」驗收 | 代碼 | `S7-01`、`S0-05` | 探針：`flash_scale=0` → 受擊不閃 | E-10 的開關真的讀得到（ADR-006 修正 A-1） |
| `S7-03` | 震動滑桿（接 `_shake()` 與 camera rig） | 代碼 | `S7-01` | 探針：`Access.shake_scale` 影響位移量 | 震動可關／可調（S6） |
| `S7-04` | 特效強度 3 檔 | 代碼 | `S7-01` | 探針：3 檔對應的 `Fx` 倍率 | 特效強度不是寫死常量 |
| `S7-05` | 文本縮放（**路線 A**：`Access.fs()`／`fs_pixel()`；像素字跳 12 倍數，不追求等比例） | 代碼 | `S7-01` | 探針：`fs_pixel(16)` 在 125% 檔回 24 | 125%／150% 檔字不破版（C-5 裁定路線 A） |
| `S7-06` | InputMap 遷移：**34 條 action**（既有 32 ＋ `crystal_active`（`C`）＋ `panel_shop`（`B`）；ux-spec §3.1 更正了舊計數「20 個」）＋ 7 個改點；**13 條面板局部鍵（ux-spec §3.5）明列不重映射** | 代碼 | `S4-10`、`S5-03` | 探針：`InputMap.get_actions()` 覆蓋 34 條清單 | 全部玩家動作可重映射（S10）；面板局部鍵的「不改」也是明文裁定 |
| `S7-07` | 色盲 LUT 3 套 | 代碼+美術 | `S7-01` | 探針：3 套 LUT 可切 | 顏色不是唯一情報通道 |
| `S7-08` | 設定頁 UI（`cover_info_panel` 子頁） | 代碼 | `S7-01`~`S7-07` | 探針：12 項設定可讀寫 | 設定頁從「只有一顆靜音鈕」變成 12 項 |
| `S7-09` | **HUD Boss 血條**（ux-spec §4.4／U-6）：`hud.set_boss(name, hp, max_hp, visible)` ＋ `_refresh_hud()` 從 `enemies` 群組找 `Enemy.BOSS` 傳值 | 代碼 | — | 探針：無 Boss 時 `visible=false`；Boss 出場後數值同步 | Boss 血量以**數值**呈現（`1234 / 2000` ＋ 百分比），不只靠一條色條（可訪問性 S4） |

---

## 9. Sprint-1 候選清單（一週體量，**零 BLK 依賴**）

只放 EPIC-0。**不動 `scripts/` 介面以外的東西**；每個 Story 一個提交。

| 順序 | Story | 類型 | 為何這一週 | 估時（人日） |
|---:|---|---|---|---:|
| 1 | `S0-07` 公開面快照 | 探針 | 最便宜，且後續所有拆檔都要拿它做 diff 基準 | 0.5 |
| 2 | `S0-08` `probe_hero_anim` | 探針 | `S0-04`／`S0-05`／`S3-04` 的共同守門 | 0.5 |
| 3 | `S0-09` `probe_enemy_sheets` | 探針 | `S3-01` 的守門＋`S2-02` 的 L2 驗收 | 0.5 |
| 4 | `S0-10` `probe_talent_panel` | 探針 | `S3-05`／`S3-06` 的守門（rect 清單） | 0.5 |
| 5 | `S0-11` `probe_perf` | 探針 | I-25 熱路徑預算的基線 | 0.5 |
| 6 | `S0-12` `probe_draw`（**G-1**） | 探針 | 它可能改寫 ADR-005 D-2 的實作方案 → 越早知道越好 | 0.5 |
| 7 | `S0-13` 50 seed 覆蓋度 | 探針 | `S3-08` 的硬門要有足夠代表 | 0.25 |
| 8 | `S0-06` 模態 gate 補鎖（債-09 第二半 ＋ R-UX-3） | 代碼 | 12 行守衛 ＋ `modal_lock_active()` 範圍擴到「任何覆蓋層」，M7／M9 的地基 | 0.25 |
| 9 | `S0-04` **E-9** | 代碼 | 3 行改動、可見缺陷 | 0.25 |
| 10 | `S0-05` **E-10** | 代碼 | 20 行改動、同時為 `S7-02` 預留 choke point | 0.5 |
| 11 | `S0-03` `_reset_run_state()` 抽取 | 代碼 | 不抽，第 5 個加局內狀態的人必漏 | 0.5 |
| 12 | `S0-14` **HUD 指標守衛（U-1）** | 代碼 | 點 HUD 按鈕會順帶揮一刀的可見缺陷，且是 `S4-11`／`S5-03` 的硬前置 | 0.25 |
| | **合計** | | | **≈ 5.0 人日**（留 buffer 到 1 週） |

**Sprint-1 明確不做**：任何 EPIC-3 拆分（要等 `S0-08`~`S0-12` 的探針綠）、任何 M7 結算（**已解鎖但排 Sprint-2**：`S4-01`~`S4-03` 可先做數據與狀態機）、任何 `hero_roster`（等設計面 `hero_id` 表確認）。
**Sprint-1 的出口條件**：`S0-01`~`S0-13` 全綠 → **BLK-1 關閉**（這是 Phase 5 開工的第一把鑰匙）。

---

## 10. Phase 5 開工前必須全關的 4 個 BLK（關閉判據）

| # | BLK | 量化關閉判據（做到才算關） | 誰做 | 目前狀態 |
|---:|---|---|---|---|
| **BLK-1** | 零自動化探針 → 41 條驗收跑不了 | ① 6 支探針齊（`probe_boot`／`probe_forest_seed`／`probe_hero_anim`／`probe_enemy_sheets`／`probe_talent_panel`／`probe_perf`）＋ `face_snapshot`；② 全部 `godot --headless --path . -s …` **退出碼 0**；③ `forest_golden.json` 已入庫；④ 一支 `tools/probes/README.md` 寫明每支的跑法與「綠」的定義 | engineering-lead | **進行中**：2／6 已跑通（`probe_boot` `pass=35 fail=0`；`probe_forest_seed` `pass=5 fail=0`） |
| **BLK-2** | `hero_roster` 缺失 → 阻塞 H1 48 表入库 | ① `data/themes/index.json` 有 `hero_roster` 且 `format_version=2`；② `ThemeCatalog.hero_roster()`／`hero_id_for()` 可用；③ `hero.gd::_atlas_path()` **不再有硬編碼回傳**（`grep` 無 `return "res://assets/sprites/hero_%s_%s.png"`）；④ `probe_hero_anim` 對 H0 別名回落 PASS 且 48 條路徑等於拆前集合 | engineering-lead（程式）＋ art-director（`hero_id` 表確認） | ⬜ 待做（`S1-01`＋`S1-03`） |
| ~~BLK-3~~ | ~~GDD 模態口徑矛盾~~ | **已關閉（2026-12-24 晚，engineering-lead 統一提交）**：① GDD §4.4 R-1／R-2 已落盤；② `04-ux-spec.md`（737 行）§3.1 `panel_shop` 命名裁定、§5.3 模態互斥矩陣、§8.5 U-1~U-9 工程對接清單已落盤；③ 兩份文件由設計口產出、依派工硬約束由工程統一 commit | design-strategist（內容）／engineering-lead（提交） | **✅ 已關**（殘留 1 格不阻斷：`03-accessibility-spec.md` §4 I-09 標題的「20 個」待 art-director 改為 **34**） |
| ~~BLK-4~~ | ~~「點水晶」手勢~~ | **已關閉（2026-12-24 用戶裁定）**：`C` 鍵 ＋ HUD 水晶技能按鈕（同一 `crystal_active` 入口，`cast_from_click()` 保留但不綁滑鼠；`crystal_hit.gd` 不建） | 已落 ADR-006 §2 D-3／評審 §9.1 | **✅ 已關**（殘留 1 格：`03-accessibility-spec.md` §4 I-09 補 action `crystal_active`，不阻斷開發） |

### 10.1 另 1 個「非 BLK 但會擋特定 Story」的技術前置

| # | 前置 | 擋誰 | 判據 | 狀態 |
|---:|---|---|---|---|
| **G-1** | headless 下 `Control._draw()` 是否被呼叫；helper 能否在 `_draw()` 期間呼叫 `host.draw_*` | `S3-09`（`talent_chart` 拆分） | `probe_draw` 回 `DRAW_CALLED`（走方案 A）或 `SKIP`（走三個 `Control` 子節點方案 B） | ⬜ `S0-12`（Sprint-1） |

---

## 11. 現在明確「不要開」的 Story

| Story／Story 群 | 等什麼 | 為什麼不能先做 |
|---|---|---|
| H1 48 表入库（任何相關 Story） | **BLK-2** | `_atlas_path` 硬編回傳（`hero.gd:351`）→ H1 來了一定覆蓋 H0；且沒有 `hero_id` 就沒有合法檔名 |
| `S3-09`（`talent_chart` 三檔拆分） | **G-1**（`S0-12`） | 方案未定就開工，可能整份重做（方案 A vs B 工作量差 ~50%） |
| ~~`S4-04` ~ `S4-08`（M7 任何結算）~~ **已解鎖** | — | GDD §4.4 R-1 已收斂：結算寫在 `CrystalActive`，不碰排程，口徑不再變 |
| ~~`S4-12`（波間預選）、EPIC-5 全部~~ **已解鎖** | — | 同上（R-1 把商店移出強制隊列後，順序問題消失） |
| EPIC-6（舊星盤退役） | EPIC-3 的 `talent_panel` 拆分 | 在 1948 行的 `talent_chart.gd` 與 1327 行的 `talent_panel.gd` 裡搬引用容易誤傷 |
| `S7-02` ~ `S7-08` | `S7-01`（`Access` 落地） | 所有可訪問性開關的讀寫都掛在 `Access` |
| `S2-03`（`duplicate_halves`） | `S0-04`（E-9 的表） | 那條檢查是「表 ↔ 素材」的對帳，兩邊都得先存在 |
| ~~`idle` 截幀（`debt-idle-cycle`）~~ **已關閉為「非問題」** | — | 實測（art-director 提出、**我逐幀 md5 復算確認**）：`hero_idle_*` 的 **8 幀全部相同**（S=`ecd26958`×8、SE=`3e690e86`×8）＝**靜幀** → 沒有週期可截，截幀是無效操作。真解＝美術重製 4 幀循環（`04-asset-spec` A-10／P2，1.0 人日；輸出 2048×576 時 `_frame_count()` 自動得 4，工程零改動）。**現在不要開任何 idle 相關 Story** |

---

## 12. 本輪（Phase 4 預製作）已落盤的可執行產物

| 檔 | 內容 | 實跑結果 |
|---|---|---|
| `tools/probes/probe_boot.gd` | 11 個 autoload 就位 ＋ 宣告順序 ＋ 公開方法存在性 ＋ ADR-001 三條渲染基線 | `godot.cmd --headless --path . -s tools/probes/probe_boot.gd` → **`RESULT pass=35 fail=0`**，退出碼 **0** |
| `tools/probes/probe_forest_seed.gd` | 5 seed × 6 陣列 SHA-256 ＋ aggregate ＋ args 摘要；有黃金檔則比對、`--write` 重錄 | 首跑 WRITE；再跑 **`pass=5 fail=0`**，退出碼 **0** |
| `tools/probes/forest_golden.json` | 5 seed 的黃金值（`format_version: 1`、`algo: sha256`） | 6,005 bytes；每 seed 六張陣列各 28,561 bytes（`cells=28561`），5 seed 的 `aggregate_sha256` 互不相同 |

**兩個探針的兩個已知非缺陷現象（先寫下來，免得下一個人以為是 bug）**：
1. **`args` 摘要 5 個 seed 全同**（`58df2ae9…`）→ 出生點／塔位／兵營位／起始點是 **config 驅動**（`_prepare_spawns_from_config()`／`_compute_slots()`），不隨 seed 變。所以 seed 的差異全部在 6 張陣列裡，`args` 摘要只當「拆檔時這些位置不能漂移」的鎖。
2. **JSON 來回把整數讀成 float**（Godot 的 JSON 只有 number 一種型）→ `seeds` 必須 `int()` 再比，否則 `[20261223.0,…] != [20261223,…]` 會誤報不符。已修並在程式內留註解。

**本輪未做（留給 Sprint-1）**：其餘 4 支探針、`face_snapshot`、50 seed 覆蓋度、任何 `scripts/` 改動。
