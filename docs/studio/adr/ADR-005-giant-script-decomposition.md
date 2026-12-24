# ADR-005 · 巨型腳本拆分邊界、不變量與分步順序

- 狀態：**已接受（Accepted，含 4 項前置條件）** · 2026-12-24
- 決策者：engineering-lead（程基岩）　·　上游：`docs/studio/03-architecture.md` §12（債-06）、`docs/studio/gdd/crystal-active-skills.md` §3.5（「不得在 `crystal.gd` 內散落硬編碼」同源精神）
- 影響檔案（目標）：`scripts/talent_chart.gd`、`scripts/talent_panel.gd`、`scripts/forest_map.gd`、`scripts/hero.gd`、`scripts/enemy.gd`；新增 `scripts/talent_chart_render_*.gd`、`scripts/talent_panel_build.gd`、`scripts/talent_panel_detail.gd`、`scripts/forest_map_gen.gd`、`scripts/forest_map_flow.gd`、`scripts/forest_map_validate.gd`、`scripts/hero_anim.gd`、`scripts/enemy_anim.gd`、`scripts/enemy_status.gd`、`tools/probes/*`
- 關聯：`ADR-004`（`enemy.gd`／`hero.gd` 的動態路徑與 E-4 幀數常量，拆分時一併修）、`ADR-006`（M7／M9 落點，決定拆分後哪個檔案接新介面）

---

## 1. 上下文（讀碼與實測）

### 1.1 五個巨箱（2026-12-24 實測 `wc -l`）

| 檔案 | 行數 | 函式數 | 最大單一函式 | 職責混合 |
|---|---:|---:|---|---|
| `scripts/talent_chart.gd` | **1948** | 89 | `_draw` 簇 691→1948（連續 1258 行繪製） | 狀態機 + 相機 + 輸入 + **4 層繪製** |
| `scripts/talent_panel.gd` | **1327** | 61 | `_refresh_detail` **765→1034（270 行）** | UI 建造 + 詳情渲染 + 升級交易 + 重置信箱 + 14 個 debug API |
| `scripts/forest_map.gd` | **1196** | 64 | `_apply_regions` 443→502、`_place_buildings` 756→845 | 確定性生成 + 查詢 API + flow field + 驗證回退 + 噪聲工具 |
| `scripts/hero.gd` | **937** | 55 | `_melee` 504→549、`_wave` 550→583 | 屬性/裝備 + 圖集動畫 + 戰鬥 + 星盤主動技 |
| `scripts/enemy.gd` | **893** | 56 | `_animate_sheet` 273→315、`take_damage` 828→885 | **兩套並存動畫** + 9 怪種 AI + 元素反應 + 傷害 |

五檔合計 **6301 行 = `scripts/` 總量（實測 8765 行於上述 13 檔）的絕大部分**。

### 1.2 三個「不是風格問題、是實際成本」的證據

1. **`talent_chart.gd` 的 `_draw()` 是單一 1258 行區塊**（`:691` 起）：`_draw_backdrop_bands`(:717)、`_draw_edge_shade`(:726)、`_draw_sector_wedges`(:827)、`_draw_dust`(:868)、`_draw_rings`(:884)、`_draw_stars`(:951)、`_draw_core_halo`(:969)、`_draw_branch_titles`(:999)、`_draw_links`(:1130)、`_draw_nodes`(:1247)、`_draw_far_node`(:1288)、`_draw_one_node`(:1405)、`_draw_labels`(:1657)、`_draw_tooltip`(:1776)、`_draw_fx`(:1874)。**任何一個標籤位置／字重調整都要在一個 1948 行檔案裡 diff**，而這個檔案同時被 `talent_panel.gd` 以 `debug_label_rects()`／`debug_visible_rects()` 反向查詢 → 誰都改不動。
2. **`enemy.gd` 有兩套動畫實作並存**：`_setup_sheet`(:223)／`_animate_sheet`(:273) 是通用表路徑（`int(width/height)` 動態推幀，正確），`_play_wolf_anim`(:336)／`_animate_wolf`(:380) 是狼的專用路徑（用 `WOLF_*_FPS` 常量與 `:31-32` 的 `WOLF_ATTACK_TIME`／`WOLF_HURT_TIME`，**錯的正是這兩個 8 幀假設**，見 `ADR-004` §1.3）。E-4 的根因不是「常量寫錯」，是「同一件事有兩份實作」。
3. **拆分是 M7／M9 的硬前置**：`ADR-006` 要在 `crystal.gd`／`main_campaign.gd` 之外新增 `shop_panel.gd` 與 `CrystalActiveRuntime`；`talent_panel.gd` 的 `_refresh_detail`（270 行）要接新技能線的詳情行，若它仍是一個不可測的巨函式，M7 的「5 技能卡三重編碼」就沒有可掛載點。

### 1.3 反證（為什麼不是「全檔重寫」）

- `main.gd`（374）／`main_panels.gd`（114）／`main_campaign.gd`（130）／`main_input.gd`（100）在 Phase 3 前已被拆過一次（`_campaign`／`_panels`／`_arena`／`_input` 四個協作者模式），**這套「宿主 + 協作者 + 顯式傳 `host`」在本專案已被驗證可行**（`main_campaign.gd:3` 註解：「所有狀態欄位仍留在 main」）。本 ADR 沿用同一模式，不引入新概念。

---

## 2. 決策

### D-1 沿用「宿主 + 協作者」模式，不引入框架

每個拆出來的協作者都是 `RefCounted`（純邏輯）或 `Control` 子節點（自繪），**構造時顯式接收 `host`**（與 `main_campaign.gd::_init(host)` 同型），不查 `get_node`、不查 autoload 走 global 路徑以外的東西。

```gdscript
# 目標形態（talent_chart.gd）
var _render_bg: TalentChartRenderBG
var _render_nodes: TalentChartRenderNodes
var _render_fg: TalentChartRenderFG

func _ready() -> void:
    _render_bg = TalentChartRenderBG.new(self)
    _render_nodes = TalentChartRenderNodes.new(self)
    _render_fg = TalentChartRenderFG.new(self)
    ...

func _draw() -> void:
    _render_bg.draw(self)      # 底層：帶狀背景／邊緣遮罩／扇區／塵／環／星／核光暈
    _render_nodes.draw(self)   # 中層：分支標題／連線／節點（含遠景 LOD）
    _render_fg.draw(self)      # 前景：標籤／tooltip／升級特效
```

**技術前提（未驗證，須先過探針，見 §5 步驟 0）**：Godot 4 的 `CanvasItem.draw_*` 是公開方法，限制是必須處於 `_draw()`（`NOTIFICATION_DRAW`）同步期內。也就是說，helper 在宿主 `_draw()` 期間呼叫 `host.draw_rect(...)` 應該可行。
**若探針否證（報 `Drawing is only allowed inside NOTIFICATION_DRAW` 或 headless 下 `_draw` 不被呼叫），採用退路方案 B**：把三個 helper 改成 `Control` 子節點（各掛一層 `CanvasItem`，各自 `_draw()` 自己的圖層，宿主只負責 `z_index` 與轉發 `queue_redraw()`）。
**本項列為知識缺口 G-1，不臆造結論。**

> **G-1 已驗（2026-12-24 · Sprint-1 `S0-12`／`tools/probes/probe_draw.gd`）**：headless（dummy renderer）下 `Control._draw()` **有被呼叫**（`_draw calls=2`），且 helper 在宿主 `_draw()` 期間呼叫 `host.draw_*` **不報錯**（`DRAW_CALLED · HELPER_OK`，helper calls=2）→ **方案 A 成立**；退路方案 B（三個 `Control` 子節點）不啟用。`S3-09` 起 `talent_chart.gd` 可按本 ADR D-2 切 4 檔，並可只對變動層 `queue_redraw()`。

### D-2 `talent_chart.gd`（1948）→ 4 檔，按「繪製圖層」而非按「函式類型」切

| 新檔 | 承接 | 預估行數 | class_name |
|---|---|---:|---|
| `talent_chart.gd`（宿主，瘦身） | 狀態／樹載入（`_init` :68、`_ready` :75、`set_tree` :82、`_load_tree` :95、`_build_decor` :150）／選擇與聚類（`select_node` :323、`_cluster_open` :338、`toggle_cluster` :371、`visible_records` :397、`_is_visible` :406、`move_selection` :434、`_hit_node` :467、`_expand_badge_at` :493）／相機與縮放（`_fit_zoom` :186、`fit_view` :193、`reset_view` :210、`focus_node` :215、`focus_branch_view` :233、`zoom_step` :258、`_zoom_at_screen` :263、`_clamp_center` :272、`_screen` :280、`_node_factor` :288、`_on_resized` :300、`_clamp_camera_now` :309）／輸入（`_process` :532、`_gui_input` :560、`_handle_mouse_*` :569/:636、`_start_drag` :628、`_handle_key` :663） | ≈ 700 | `TalentChart`（**不變**） |
| `talent_chart_render_bg.gd` | `_draw_backdrop_bands`、`_draw_edge_shade`、`_draw_sector_wedges`、`_draw_dust`、`_draw_rings`、`_draw_stars`、`_draw_core_halo`（原 :717–998） | ≈ 300 | `TalentChartRenderBG` |
| `talent_chart_render_nodes.gd` | `_draw_branch_titles`、`_draw_links`、`_draw_nodes`、`_draw_far_node`、`_draw_one_node`（原 :999–1656） | ≈ 420 | `TalentChartRenderNodes` |
| `talent_chart_render_fg.gd` | `_draw_labels`、`_draw_tooltip`、`_draw_fx`（原 :1657–1948） | ≈ 300 | `TalentChartRenderFG` |

**切法理由**：三層的**重繪頻率不同**（背景只在 `set_tree`／`resized` 變，節點層在選中／縮放變，前景層每幀因 tooltip／fx 變）。分層後 Phase 4 可以只對變動層 `queue_redraw()`，這是拆分順帶的性能紅利；若改按「函式類型」切（幾何一檔、文字一檔），這條路就沒了。

### D-3 `talent_panel.gd`（1327）→ 3 檔，先把 270 行的 `_refresh_detail` 打散

| 新檔 | 承接 | 預估行數 |
|---|---|---:|
| `talent_panel.gd`（宿主） | 開關生命週期（`open` :90、`_after_open` :98、`close` :107、`toggle` :119、`set_tree` :126）、事件與交易（`_on_selection_changed` :1035、`_on_req_pressed` :1041、`_on_upgrade_requested` :1063、`_do_upgrade` :1071、`_on_reset_view` :1124、`_open_reset_modal` :1133、`_do_reset` :1163）、`_toast` :1184、`_input` :1206、debug API 全部（:1250–1326，**一支不改**，它是 Phase 4 探針的唯一入口） | ≈ 480 |
| `talent_panel_build.gd` | `_build` :154、`_build_top_bar` :188、`_build_nav` :307、`_build_legend` :360、`_legend_row` :379、`_refresh_legend` :402、`_build_side` :432、`_build_bottom` :460、`_build_toast` :481、`_build_modal` :492、`_make_plain_button` :537、`_vsep` :545、`_hsep` :553、`_rebuild_nav` :561、`_refresh_nav` :577 | ≈ 460 |
| `talent_panel_detail.gd` | `_refresh_detail` :765 **拆 5 子 builder**：`_detail_header`（名牌／階級／狀態）／`_detail_effects`（效果行，用 `_effect_rows` :733）／`_detail_requirements`（需求與解鎖路徑）／`_detail_next`（下一階預覽，用 `_next_node_texture` :753）／`_detail_actions`（升級／一鍵升級按鈕）；共用 `_dl` :699、`_section` :715、`_inset_panel` :727、`_clear_detail` :694 | ≈ 420 |

**硬性**：`_refresh_detail` 拆分後，**5 個子 builder 的呼叫順序必須與原函式一致**，且 `_clear_detail()` 必須在第一個 builder 前呼叫（原 `:694` 語義）。

### D-4 `forest_map.gd`（1196）→ 4 檔，用「黃金 seed hash」當守門員

| 新檔 | 承接 | 預估行數 |
|---|---|---:|
| `forest_map.gd`（宿主 + 查詢 API） | 字段宣告（:8–64）、`_init`(:75)（含 `_generate()` 呼叫，**呼叫點不動**）、查詢族 `in_bounds` :90 → `visual_height_px` :171、`is_water_at` :197、`_passable` :201、`is_walkable*` :208/:212、`cell_dist_at` :217、`is_reachable` :221、`_height_pair_ok` :228、`can_step_cells` :239、`is_circle_free` :256、`_transition_ok` :279、`move_circle` :288、`find_free_near` :336 | ≈ 400 |
| `forest_map_gen.gd` | `_generate` :350、`_reset_natural` :371、`_generate_layout` :393、`_build_buildings_config` :411、`_place_landmarks` :420、`_prepare_spawns_from_config` :434、`_apply_regions` :443、`_apply_sanctum` :503、`_apply_creek` :529、`_apply_roads` :562、`_apply_ramps` :622、`_conform_ramp_shoulders` :661、`_mark_rims` :719、`_compute_slots` :740、`_place_buildings` :756、`_try_place_building` :777、`x1_of` :846／`z1_of` :850、`_terrain_from_name` :1078、`_zone_id` :1092、噪聲與幾何工具 `_hash01` :1100 → `_dist_to_polyline` :1186 | ≈ 470 |
| `forest_map_flow.gd` | `rebuild_flow` :854、`flow_dir` :307、`set_cells_blocked` :891 | ≈ 110 |
| `forest_map_validate.gd` | `_sanitize_spawns` :905、`_nearest_reachable` :926、`_spawn_ok` :940、`_fix_start_pos` :948、`_validate_and_finalize` :958、`_collect_stats` :1002、`_build_safe_fallback` :1025 | ≈ 200 |

**生成必須逐位元可重現**：拆分前的第一件事是錄 `tools/probes/forest_golden.json`（5 個 seed × 六張 `Packed*Array` 的 SHA-256）。拆分後 hash 不相同＝**直接回退，不看原因**。理由：`forest_map.gd` 的 `_hash01(x, z, salt)` 是純函數，但呼叫**順序**決定 `terrain/height/flags/zone/road_mask/blocked`；跨檔搬移若順手「整理了迴圈順序」，怪物行走路線會變，且這種 bug 不會在任何冒煙測試裡現形。

### D-5 `hero.gd`（937）→ 2 檔（本輪只拆一刀，主動技不拆）

| 新檔 | 承接 | 預估行數 |
|---|---|---:|
| `hero_anim.gd` | `_animate` :251、`_play_action` :289、`_advance_action` :306、`_tick_dead` :312、`_refresh_parts` :319、`_has_atlas` :345、`_atlas_path` :349、`_weapon_path` :361、`_load_weapon_variant` :365、`_weapon_overlay_texture` :383、`_refresh_weapon_overlay` :395、`_refresh_gear_overlays` :414、`_atlas_texture` :443、`_try_load` :456、`_apply_body_texture` :463、`_set_frame` :471、`_frame_count` :479 | ≈ 250 |
| `hero.gd`（宿主） | 屬性／裝備（`refresh_stats` :131、`equip` :140、`pick_up` :155、`replace_item` :163）、`_ready` :179、`_physics_process` :199、`_apply_facing` :243、戰鬥（`_update_aim` :488 → `take_damage` :658）、星盤主動技（`reset_actives` :664 → `add_xp` :928） | ≈ 690 |

**主動技（:664–930，≈ 270 行）本輪不拆**：`_tick_actives`(:694) 與 `_physics_process`(:199) 同幀讀寫 `_charge_uses`／`_warcry_left`／`_whirl_left`／`_parry_cd`；拆到獨立物件會把「同幀語義」變成跨物件呼叫順序問題，而 M7（`ADR-006`）本來就要改這一段——**先修功能再談拆檔**，避免同一個 PR 裡「行為改動」與「結構改動」混在一起無法二分回退。

### D-6 `enemy.gd`（893）→ 4 檔，第一刀順手消滅「兩套動畫」

| 新檔 | 承接 | 預估行數 |
|---|---|---:|
| `enemy_anim.gd` | **合併** 通用表路徑（`_look` :197、`_look_wolf` :204、`_optional_texture` :217、`_setup_sheet` :223、`_play_sheet_state` :251、`_animate_sheet` :273、`_trigger_sheet_attack` :316、`_begin_sheet_death` :321）**與** 狼專用路徑（`_play_wolf_anim` :336、`_wolf_trigger_attack` :361、`_begin_wolf_death` :366、`_animate_wolf` :380）為**一條**路徑；`WOLF_ATTACK_TIME`／`WOLF_HURT_TIME`（:31-32）改由 `_anim_frames(state)` 動態推導 | ≈ 240 |
| `enemy_status.gd` | `apply_element` :709、`_status_window` :741、`_try_reaction` :760、`knockback` :790、`taunt` :798、`_tick_status` :804 | ≈ 130 |
| `enemy_ai.gd` | `_physics_process` :411、`_is_crystal_target` :440、`_steer_move` :444、`_tick_walker` :472、`_tick_charger` :489、`_tick_spider` :527、`_tick_siege` :547、`_tick_vine` :561、`_tick_hero_contact` :577、`_fx` :589、`_trample` :594、`_hit_target` :613、`_spit` :627、`_rage_mult` :639、`_pick_target` :645、`_nearest_guard` :659、`_pick_ranged_target` :673、`_nearest_tower` :683、`_find_hero` :694、`_face` :698、`_shake` :703 | ≈ 330 |
| `enemy.gd`（宿主） | `_ready` :129、`set_world_pos` :138、`setup` :143、`_stats` :188、`take_damage` :828、`_summon_pack` :886、`SHEET_INFO`／`SHEET_FPS`／`BOSS_SKILLS` 常量表 | ≈ 280 |

**合併的判據**：`_play_sheet_state(state, loop, fps)`(:251) 與 `_play_wolf_anim(anim)`(:336) 都是「切 state → 換 texture → 設 fps → 從 0 播」；`SHEET_INFO` 已含 `states` 陣列（`wolf` 缺 `SHEET_INFO` 條目正是它長出專用路徑的原因）→ **合併的第一步是給 `SHEET_INFO` 補 `WOLF` 條目**（`fw: 768, base: 660, world: …`，`states: ["idle","move","attack","hurt","death"]`），狼專用路徑隨即變成冗餘碼刪除。這一刀同時解掉 E-4 與 `ADR-004` 的 I-19。

### D-7 不做的事（範圍否定，避免過度工程）

- **不新增 autoload**（維持 11 個），不新增第 12 個全域單例。
- **不引入第三方外掛**（不改 `addons/`），不引入 DI 框架／事件匯流排。
- **不改 `class_name`／公開 method 名／signal 名／export 變數名**（既有呼叫端零修改；見 I-22）。
- **不把 `talent_*` 的繪製移到 GPU shader**、不把 `forest_map` 的 `PackedByteArray` 改成 `Dictionary`（記憶體佈局與確定性都變）。
- **不為了行數硬切**：拆完若某檔仍在 700 行以下即停手，不追加第二輪；`hero.gd` 的主動技簇明確**不拆**（D-5）。

---

## 3. 不變量（拆分過程必須恆真）

| # | 不變量 | 驗證方式 |
|---|---|---|
| **I-21** | **拆分零行為變更**：`ForestMap` 於 5 個固定 seed 的 `terrain`／`height`／`flags`／`zone`／`road_mask`／`blocked` 六張陣列 SHA-256 與拆前相同；`Hero`／`Enemy` 對「action × facing × state」的素材路徑解析結果集合與拆前**完全相同**（探針列舉比對，不只抽樣） | `tools/probes/forest_golden.json`、`probe_hero_anim`、`probe_enemy_sheets` |
| **I-22** | **公開面凍結**：`TalentChart`／`TalentPanel`／`ForestMap`／`Hero`／`Enemy` 的 `class_name`、公開 method 簽名、signal、export 變數**只增不改**；`talent_panel.gd` 的 14 個 `debug_*`（:1250–1326）是一支不改的對外測試面 | 拆前 `grep -n "^func \|^signal \|^@export"` 存快照 → 拆後 diff 只允許新增 |
| **I-23** | 協作者一律 `RefCounted`（或 `Control` 子節點）＋**構造注入 `host`**；不 `get_node` 反查、不新增 autoload、不持有跨場景引用；`queue_free` 前必須解除 host 反向引用（防 `ObjectDB instances were leaked at exit` 復發——現有 headless 已報 6 個洩漏） | headless 退出日誌 |
| **I-24** | 拆分後：單一函式 ≤ **120 行**、單一檔案 ≤ **700 行**；超標須在檔頭寫 `# DEBT: <理由>`，且不得為了行數把一條連續邏輯切到兩個檔案（判斷標準：函式內部不得因「為了短」而多一個純轉發層） | 人工 review ＋ `wc -l` |
| **I-25** | **熱路徑不退化**：`_physics_process`／`_process`／`_draw` 的額外呼叫層數 ≤ 1；不得在每幀配置新的 `Array`／`Dictionary`；拆前後各跑 600 幀，幀時間中位數差值 < **5%**，`Performance.get_monitor(MEMORY_STATIC)` 不增 | `tools/probes/probe_perf.gd`（headless，取中位數） |
| **I-26** | 一次只拆一個檔案、一個檔案一次提交；**同一提交內不得混入行為改動**（`enemy_anim.gd` 的 E-4 修正為唯一例外，且必須在同提交的 message 明寫「含 E-4 幀數修正」） | `git log` 審閱 |

---

## 4. 分步順序（探針先行，風險由低到高）

| 步 | 內容 | 前置 | 守門探針 | 回退判據 |
|---:|---|---|---|---|
| **0** | **補 6 支探針 ＋ 錄基線**：`probe_boot`（autoload 11 個就位、`state==PREP`）、`probe_hero_anim`、`probe_enemy_sheets`（9 種 `KIND_NAMES` × 5-7 state）、`probe_forest_seed`（→ `forest_golden.json`）、`probe_talent_panel`（`debug_*` 全跑一遍）、`probe_perf`（600 幀中位數）；同時錄「公開面快照」（I-22）與五檔 `wc -l` | 無 | — | 探針本身跑不綠 → 先修探針，不動原始碼 |
| **1** | `enemy.gd` → `enemy_anim.gd`（`SHEET_INFO` 補 `WOLF` → 刪專用路徑）＋ **E-4 常量改動態** | 步 0 | `probe_enemy_sheets` ＋ 實測 `wolf_attack`(5 幀@12fps=0.417s)／`wolf_hurt`(4 幀=0.333s) 的 `_attack_left`／`_hurt_left` 實際時長 | 任何一隻怪 sprite 不見 → 回退 |
| **2** | `enemy.gd` → `enemy_status.gd`（零行為變更） | 步 1 | `probe_enemy_sheets` ＋ 元素反應 6 組黃金值 | 反應鎖時長變化 → 回退 |
| **3** | `enemy.gd` → `enemy_ai.gd` | 步 2 | `probe_boot` ＋ 一局自動跑 3 波（不崩、敵人不卡住） | 敵人停頓／卡牆 → 回退 |
| **4** | `hero.gd` → `hero_anim.gd`（純搬移，路徑解析集合不變） | 步 0 | `probe_hero_anim`（48 表 × frames==8） | 任一路徑字串變化 → 回退 |
| **5** | `talent_panel.gd` → `talent_panel_detail.gd`（`_refresh_detail` 拆 5 子 builder） | 步 0 | `probe_talent_panel`：兩個 `tree_id` × 三個選中狀態 → `debug_label_rects()`／`debug_visible_rects()` 與拆前**逐項相等** | 詳情面板任一行消失 → 回退 |
| **6** | `talent_panel.gd` → `talent_panel_build.gd` | 步 5 | 同上 ＋ `debug_reset_confirm()`／`debug_close_modal()` | 節點樹層級變化 → 回退 |
| **7** | `forest_map.gd` → `forest_map_flow.gd` ＋ `forest_map_validate.gd` | 步 0 | `forest_golden.json` hash 全等（flow 與 validation 都不參與生成，hash 必等） | hash 不等 → 立刻回退 |
| **8** | `forest_map.gd` → `forest_map_gen.gd`（**最高風險**：搬生成碼） | 步 7 | 同上，**六張陣列 hash 逐位元相等** | hash 不等 → 立刻回退，不看原因 |
| **9** | `talent_chart.gd` → 3 個 render helper | 步 0 **＋ G-1 探針**（見 §5） | `probe_draw`：`_draw()` 是否在 headless 被呼叫；若否，記 SKIP（**不得記 PASS**） | helper 呼叫報 `NOTIFICATION_DRAW` 錯 → 走退路方案 B |

**為什麼把 `enemy` 放在最前**：它是唯一「拆完行為會變」的一刀（E-4 修正），需要最長的觀察期；而且 `ADR-004` 的 L2/L3 校驗會同時落地，探針一併驗。
**為什麼把 `talent_chart` 放最後**：它是唯一「純視覺、沒有可行為 oracle」的拆分——headless 下 `_draw` 的觸發不確定（G-1），即使拆壞也只會「畫錯」而不會「報錯」，只能靠人眼截圖；風險最高、收益只是可維護性，故排最後。

---

## 5. 前置條件（4 項，未滿足則不開工）

1. **G-1 探針先驗 — ✅ 已滿足（`S0-12`，commit `998d95f`）**：`tools/probes/probe_draw.gd` headless 實跑 `DRAW_CALLED · HELPER_OK`（`_draw calls=2 · helper calls=2`，3 PASS / 0 FAIL）→ 方案 A 成立、退路方案 B 不啟用。原始問法：headless 下 `Control._draw()` 是否被呼叫、helper 能否在宿主 `_draw()` 期間呼叫 `host.draw_*`。
2. **探針基線入庫**：步 0 的 6 支探針與 `forest_golden.json` 必須先於任何拆檔提交（沒有基線的拆分不可驗證）。
3. **一份不受干擾的時間窗**：拆分是 9 個連續提交，中途不合併其他功能（M7／M9 一律排後，或用獨立分支）。
4. **`ADR-004` 的 L2／L3 已落地**：`enemy.gd` 的 `MISSING_SHEETS` 計數與 `probe_enemy_sheets` 是同一個東西，別做兩次。

---

## 6. 備選方案與被否決理由

| 方案 | 否決理由 |
|---|---|
| **A. 不拆，只加導航註解／區域標記** | 解決不了 3 個實際成本：`_draw()` 1258 行無法只重繪變動層（性能）；`enemy.gd` 兩套動畫並存＝E-4 會再犯；`_refresh_detail` 270 行沒有 M7 的掛載點。 |
| **B. 全檔重寫（先寫新檔再刪舊檔）** | `forest_map` 的確定性生成有數十個隱式順序依賴（`_hash01` 的 `salt`、`_reset_natural` 的初始狀態、`_conform_ramp_shoulders` 的後處理順序）——重寫等於重新推導地形，且會讓所有 `design/forest/*` 的驗收截圖失效。`talent_chart` 的 89 個函式有大量互相依賴的視覺調參（§1.2 的 15 個 `_draw_*`），重寫會重踩已修過的像素對齊問題。 |
| **C. 引入外掛／框架（LimboAI、Phantom Camera、DI 容器）** | `project.godot` 目前零第三方外掛；引入即需評估版本相容（引擎 4.7 為新版本，見 `ADR-001` G-2）、授權、導出相容；收益不抵成本。 |
| **D. 只拆 `talent_chart` 一個（最痛的那個）** | 數字上最划算，但漏掉兩個「會再犯」的結構性問題：`enemy.gd` 的雙動畫（E-4）與 `forest_map` 生成／驗證混在一個 1196 行檔（`_build_safe_fallback` 與 `_generate` 互為退路，改一邊很難看出另一邊耦合）。 |
| **E. 拆到 <300 行的碎檔** | 反效果：協作者數量與跨物件呼叫層數上升，違反 I-25（熱路徑 ≤ 1 層額外呼叫）；本專案的呼叫熱度在 `_physics_process` 與 `_draw`，拆碎會讓每幀多 2–3 層間接呼叫，120 敵人×60fps 下不可省。 |

---

## 7. 後果

**正面**
- 五檔合計 6301 行 → 目標約 6300 行分散到 15 檔，單檔中位數 ≈ 420 行，`_refresh_detail` 由 270 行降到 5 個 ≤ 60 行的 builder。
- `enemy.gd` 雙動畫合併 → E-4／E-9／`ADR-004` I-19 一併閉合，且 40 張森林敵人表走的是一條可被探針遍歷的路徑。
- `talent_chart` 分層後具備「只重繪變動層」的優化路徑（Phase 4 可選，不承諾）。
- `main_*` 四協作者的既有模式被複製，不引入新概念 → 新人上手成本不升。

**負面／風險**
| 風險 | 化解 |
|---|---|
| 搬移期間 `preload` 環狀引用（`talent_chart.gd` ↔ `render_*`：型別標註 `TalentChart` 會互相 import） | helper **不標註 `host: TalentChart` 型別**（用 `host` 無型別或 `CanvasItem`），或改 `.gd` 間 `preload` 而不用 `class_name` 交叉引用；以 headless 啟動驗證無循環依賴報錯 |
| `forest_map` 拆分引入生成順序漂移 | I-21 的黃金 hash 是硬門（步 8），不等即回退 |
| 探針本身不穩定（headless 下 `_draw` 不跑） | G-1 先驗；不確定就記 SKIP，**不得偽綠** |
| 9 個提交佔用時間窗 | 步 5–9（talent 拆分）可延後至 M7 之後；步 0–4 是 P0（E-4／E-9 前置） |

---

## 8. 誠實標記（知識缺口）

| # | 缺口 | 現況 | 驗法 |
|---|---|---|---|
| **G-1** | headless（dummy renderer）下 `Control._draw()` 是否被呼叫；helper 能否在宿主 `_draw()` 期間呼叫 `host.draw_*` | **已驗（2026-12-24 · S0-12 · `998d95f`）**：`probe_draw` → `DRAW_CALLED · HELPER_OK`（3 PASS / 0 FAIL）→ 方案 A 成立，方案 B 不啟用 | ~~§5 前置條件 1 的探針~~（已跑，`tools/probes/probe_draw.gd`） |
| **G-2** | `enemy_anim.gd` 合併後，`WOLF` 進 `SHEET_INFO` 的 `fw`/`base`/`world` 欄位精確值 | 狼目前只有 `WOLF_SCALE 0.20`、`WOLF_OFFSET_Y -55.0`（:34-35）常量與 `wolf_*` 路徑；換算成 `fw/base/world` 是**數值改動**，須實機比對縮放 | 步 1 必做：探針輸出合併前後狼的 `scale`／`position` 差值 < 0.5 px |
| **G-3** | 引擎 4.7 對 `CanvasItem` 從外部呼叫 `draw_*` 的實際錯誤訊息與行為 | **已驗（同 G-1）**：helper 在宿主 `_draw()` 同步期內呼叫 `host.draw_*` 成功、無錯誤訊息（`HELPER_OK`）；同步期外的呼叫行為未測（方案 A 不需要） | 同 G-1 |

---

## 9. 驗收

- [ ] **V-1** 步 0 的 6 支探針全部可 `godot --headless --path . -s` 跑，退出碼 0；`forest_golden.json` 已入庫。
- [ ] **V-2** 公開面快照 diff 只含新增（I-22）。
- [ ] **V-3** `forest_golden.json` 5 seed × 6 陣列 hash 全等（I-21）。
- [ ] **V-4** `probe_hero_anim` 列出 48 表路徑集合與拆前逐項相同、`frames == 8`。
- [ ] **V-5** 每支拆出的新檔行數 ≤ 700、單一函式 ≤ 120（或檔首有 `# DEBT:` 記錄，I-24）。
- [ ] **V-6** `probe_perf` 600 幀中位數差 < 5%（I-25）；headless 退出日誌無**新增** `ObjectDB instances were leaked`／`resources still in use`（基線：6 個 instance、3 個 resource）。
- [ ] **V-7** 9 個提交逐一可回退（`git revert -n` 無衝突）且 message 標明本步範圍；`enemy_anim` 那個提交明寫「含 E-4 幀數修正」。
- [ ] **V-8** `tools/audit_project.py` 重跑：`dead_scripts` 不新增（基線只有 `scripts/sprite_stack.gd` 一條）。
