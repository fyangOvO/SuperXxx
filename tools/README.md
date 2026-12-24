# 工具鏈索引（`tools/`）

最後整理：2026-12-23。本檔是 `tools/` 的唯一入口；**本輪只做分組索引，不移動檔案**——多支生成器硬編碼 `design/`、`assets/`、`data/` 路徑，且 `tools/` 是工程保留的離線工具鏈。`design/` 的文件地圖見 [design/README.md](../design/README.md)，兩者分開維護。

> 命名約定：`*.gd` 與同名 `*.tscn` 構成一個 Godot 場景工具；`*.gd.uid` 是 Godot 自動生成的 UID 伴随檔，不逐條列舉。

## 1. 工程審計與資料校驗（離線 Python）

| 檔案 | 用途 |
|---|---|
| `audit_project.py`、`audit_report.json` | 全工程引用可達性、孤立腳本／資料／素材、重複檔、工具鏈專用資料（`tool_only_data`）；`python tools/audit_project.py --json tools/audit_report.json` |
| `verify_talent_data.py`、`talent_verify_report.json`、`validate_talents.py` | 雙星盤節點 ID／前置／效果鍵／grants 驗證（145 / 175 / 58） |
| `verify_wolf_three_states.py`、`design/wolf_three_states_audit.json` | 狼三態 3 表／24 幀獨立復測（26 色鎖色板、覆蓋、基線、幀間差異） |
| `verify_*.py`（14 支） | 美術批次與素材驗收：`verify_barracks_assets`、`verify_forest_pack`、`verify_forest_pack_independent`、`verify_forest_sample`、`verify_gear_batch`、`verify_gear_batch_rest`、`verify_gear_head_walk_S`、`verify_map_assets`、`verify_neck_fix`、`verify_p0_assets`、`verify_p1_assets`、`verify_sword_wave_assets`、`verify_variants`、`verify_wave_weapon` |
| `review_*.py`（6 支）、`retest_27_variants.py`、`detect_facing.py` | 自動審圖、27 變體複測、朝向偵測：`review_gear_weapon`、`review_hero_8dir_batch`、`review_hero_actions`、`review_hero_nosword`、`review_wolf`、`review_wolf_move` |

## 2. 資料與素材產生器（可重跑）

| 類別 | 檔案 |
|---|---|
| 天賦與像素 UI | `gen_talent_data.py`、`gen_crystal_layout.py`、`gen_hero_layout.py`、`gen_talent_assets.py`、`gen_pixel_ui.py`、`gen_pixel_font_atlas.py`、`gen_crystal_prototype.py`、`fetch_fonts.py` |
| 提示詞組裝（讀 `design/spec-card-*.md`） | `gen_hero_prompt_doc.py`、`gen_hero_gear_prompt.py`、`gen_hero_attack_wave_prompt.py` |
| 特效／戰鬥資料展開（讀 `data/*.json`） | `build_scene_ambient.mjs`、`build_theme_combat.mjs`、`build_skill_progressions.mjs`、`export_pixelfx_skills.mjs` |
| 森林／角色／裝備素材 | `gen_forest_assets.py`、`forest_art_kit.py`、`forest_ramp_kit.py`、`build_hero_8dir.py`、`build_wolf_pixellab_pack.py`、`build_atlas.gd`、`build_hero_anims.gd`（3D 源動畫，供 `rig_converter.gd` 輸入）、`build_hero_rig_scene.gd`（2D `hero_rig.tscn` 外殼生成）、`make_cutout_styles.py`、`wolf_three_states_gen.py`（狼三態主表，由 `wolf_idle.png` F0 部位重組）、`build_wolf_delivery.py`（由主表切片產生 24 張逐幀 PNG 與 `design/wolf_three_states_delivery/QA_wolf.json`、`manifest.json`，逐像素回核；自述見 `SELF_REPORT_wolf.md`） |
| 放大管線與總覽圖 | `upscale_anim.py`、`upscale_pipeline.py`、`upscale_sprite.py`、`make_ambient_contact.py`、`make_forest_pack_contact.py`、`make_forest_pack_overview.py`、`make_skill_contact.py`、`make_theme_contact.py`、`make_tier_contact.py`、`make_wolf_contact_sheets.py`（狼三態 contact／總覽／169px 遊戲尺度對照圖） |

## 3. Godot 離線建置、截圖與輔助

- 建置／綁骨／框架：`rig_converter.gd/.tscn`（3D→2D 動畫轉換，8/8 PASS）、`make_guide.gd`、`make_guide_ne.gd`、`key_parts.gd`、`slice_body.gd`、`check_parts.gd`、`test_equipment.gd`、`godot_offscreen.py`
- 截圖與取樣：`screenshot_probe.gd/.tscn`、`ui_capture.gd/.tscn`、`forest_capture.gd/.tscn`、`forest_gen_probe.gd/.tscn`、`iso2d_hero.gd/.tscn`、`iso2d_screenshot.gd/.tscn`、`dir8_shot.gd/.tscn`（已 2D 化）、`dir8_probe.gd/.tscn`（已 2D 化，19 PASS / 0 FAIL）
- 量測與放大驗證：`measure_frames.gd`、`measure_idle.gd`、`measure_ne.gd`、`scale_probe.gd/.tscn`、`upscale_probe.gd/.tscn`（已 2D 化，7 PASS / 0 FAIL）、`upscale_probe8.gd/.tscn`（已 2D 化，8/8 OK）、`anim_probe.gd/.tscn`（已 2D 化，8 PASS / 0 FAIL）、`skill_runtime_dummy_enemy.gd`

## 4. 現行回歸探針（headless，常用）

| 探針（`*.gd` + 同名 `*.tscn`） | 覆蓋範圍 |
|---|---|
| `acceptance_probe` | 主玩法驗收：天賦面板、面板開關、戰役流程（30 PASS / 2 SKIP） |
| `talent_probe` | 雙星盤資料、升級與存量一致性（88 PASS） |
| `meta_cache_probe` | `Meta` 效果快取、v0/v1/v2 存檔遷移、壞檔隔離回退（27 PASS） |
| `ui_probe` | 封面／面板／HUD（39 PASS） |
| `theme_select_probe` | 主題選擇與開局分流 |
| `forest_smoke_probe`（場景 `forest_smoke.tscn`） | 森林地圖與煙霧流程（64/64 PASS，含開局英雄居中與 1.45/2.15 縮放斷言） |
| 專項探針 | `pace_probe`（38 PASS，放大視角、英雄略快於最快小怪、5.2 移速硬上限、左右鍵共用 2.0s 冷卻、等級不直接給屬性、局內卡片／局外天賦雙通道，詳見 [pace-tuning-acceptance.md](../design/pace-tuning-acceptance.md)）、`aim_probe`（76 PASS，滑鼠反投影／劍氣方向回環）、`ambient_probe`、`terrain_probe`、`barracks_probe`、`hero_probe`（52 PASS，已 2D 化）、`hero_actions_probe`（fails=0，已 2D 化）、`hero_8dir_actions_probe`（fails=0，已 2D 化）、`gear_overlay_probe`、`gear_rest_probe`、`gear_variants_probe`、`wolf_probe`（27 PASS）、`wolf_actions_probe`（28 PASS）、`wolf_showcase`（8 PASS，2D 等角）、`skill_runtime_probe`、`skill_cast_probe`、`skill_fx_probe`、`skill_tier_probe`、`tower_arrow_probe`、`sword_wave_probe`、`theme_combat_probe`、`forest_enemy_sheet_probe`（188/188） |

### 桌面視覺與完整戰局（2026-12-23 新增，詳見 [desktop-campaign-acceptance.md](../design/desktop-campaign-acceptance.md)）

| 探針（`*.gd` + 同名 `*.tscn`） | 執行方式 | 覆蓋範圍 |
|---|---|---|
| `desktop_visual_probe` | 非 headless `--position -3000,-3000` | 封面＋主場景 12 態真實渲染截圖（24 PASS / 0 FAIL），輸出 `design/desktop-acceptance/01..12.png` |
| `desktop_input_probe` | 非 headless `--position -3000,-3000` | WASD 8 向映射、SE 整圖貼圖、左鍵近戰命中、右鍵元素彈與 `shot_info` 契約（14 PASS / 0 FAIL / 2 SKIP 真人硬體手感） |
| `full_campaign_probe` | `--headless` | 森林 4 局 × 12 波全流程（10 PASS / 0 FAIL；48 波、44 選卡、13–16 事件、3 次局間結算、通關演出、Meta 存檔） |

### 難度曲線與效能量測（2026-12-23 新增，詳見 [difficulty-curve-acceptance.md](../design/difficulty-curve-acceptance.md) 與 [profiler-acceptance.md](../design/profiler-acceptance.md)）

| 探針／腳本 | 執行方式 | 覆蓋範圍 |
|---|---|---|
| `difficulty_curve_probe.gd/.tscn` | `--headless`，`--mode=passive|active|assisted`，可加 `--max-wave=N` | 48 波理論威脅曲線＋三檔真實承壓採樣（水晶／英雄 HP、峰值同屏敵人、波次耗時、强制清場標記）；`--max-wave=18` 用於「前 12 波＋第 2 局第 6 波（R2W06）清場後首領突襲」前期驗收，輸出 `design/early-game-active.json` |
| `build_difficulty_report.py` | `python` | 校核 `enemy.gd` 數值一致性、合併 `design/difficulty-curve.json`、生成 `design/difficulty-curve.svg` |
| `profiler_probe.gd/.tscn` | 非 headless `--position -3000,-3000`（可 `--headless` 對照） | `Performance` 監視器＋牆鐘採樣，0/20/60/120 敵人與真實第 4 局第 12 波，產出 `design/profiler-report.json`／`profiler-report-headless.json` |
| `build_profiler_report.py` | `python` | 產出分位數摘要表與 `design/profiler-curve.svg` |

## 5. 階段歷史探針與一次性截圖（P0–P3 / W1）

保留供歷史驗收復現，不納入現行回歸鏈：

- `p0_*`：`p0_api_probe`、`p0_assets_probe`、`p0_iso_probe`、`p0_screenshot`
- `p1_*`：`p1_proto`、`p1_screenshot`、`p1_vfx_probe`
- `p2_proto`、`p3_*`：`p3_api_probe`、`p3_full_probe`、`p3_rig_proto`
- `w1_*`：`w1_overlay_probe`、`w1_shot_probe`、`talent_shot_probe`

## 6. 離線產物與隨附依賴

- `route_b_baseline.tar.gz`、`route_b_baseline/` — 路線 B 基線快照
- `pixelfx/` — Pixelfx 特效庫（MIT；含 `LICENSE`、`NOTICE.md`、`src/`、`skills/`）
- `audit_report.json`、`talent_verify_report.json` — 最近一次審計／校驗結果
- `_enum_probe.gd.uid`、`_ui_api_probe.gd.uid` — 歷史遺留孤兒 UID，無對應腳本，保留不刪
- `__pycache__/` — Python 快取，不手動維護

## 7. 常用命令與維護規則

```bash
python tools/audit_project.py --json tools/audit_report.json
python tools/verify_talent_data.py
"<Godot 4.7>" --headless --path . res://tools/acceptance_probe.tscn --quit-after 600
"<Godot 4.7>" --position -3000,-3000 --path . res://tools/desktop_visual_probe.tscn --quit-after 1800
"<Godot 4.7>" --position -3000,-3000 --path . res://tools/desktop_input_probe.tscn --quit-after 600
"<Godot 4.7>" --headless --path . res://tools/full_campaign_probe.tscn --quit-after 45000
```

1. 新增工具先按上方 1–6 組歸位並補本表；不移動既有檔案，避免破壞生成器硬編碼路徑與歷史驗收復現。
2. 現行回歸鏈以 §4 為準；結果與工程現況以 [design/ai-handoff.md](../design/ai-handoff.md)、[design/audit-2026-12-23.md](../design/audit-2026-12-23.md) 為準。
3. **3D 遺留腳本處置口徑（2026-12-23）**：原 12 支含 `Vector3` 的 3D 時代工具已分類收口——8 支探針／截圖（`anim_probe`、`dir8_probe`、`dir8_shot`、`upscale_probe`、`upscale_probe8`、`hero_probe`、`hero_actions_probe`、`hero_8dir_actions_probe`）改為 `Vector2`／`Sprite2D`／`HeroRig._apply_flat_body` 2D 標定（scale≈0.14035、offset.y≈-32.28、顯示高 64px），HEADLESS 下 walk 物理按鍵分支標 SKIP；`build_hero_rig_scene.gd` 改為只產出 2D `Node2D` 外殼，不再覆蓋為 3D 骨架；`build_hero_anims.gd`、`p3_rig_proto.gd`、`rig_converter.gd` 的 `Vector3` 僅用於讀取 `assets/anim/*.tres` 3D 源動畫軌道，輸出全為 2D，屬合法離線轉換鏈（實測 `rig_converter` 8/8 PASS 且 `assets/anim_iso` 無差異），依工程基準保留、勿機械替換為 `Vector2`。
4. **離屏截圖補跑口徑（2026-12-23）**：`--headless --position -3000,-3000` **無效**（headless DisplayServer 忽略視窗位置且無渲染後緩衝，`dir8_shot` 仍 SKIP）；須用非 headless 的 `--position -3000,-3000`（視窗移出螢幕、跑完即 `quit`，不推預覽、不開除錯埠），並以 `get_tree().process_frame` 等待（`RenderingServer.frame_post_draw` 在離屏視窗不觸發），截圖前設 `main.set("first_wave_started", true)` 並隱藏 `main.get("loadout")` 收起開局配置面板。實測 `dir8_shot` 與 `screenshot_probe` 產出 1600×900 PNG，prep/wave 兩幀雜湊不同、無腳本錯誤。
