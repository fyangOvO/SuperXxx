# 森林垂直樣板 · 交付說明

> 版本：2026-12-23　·　分支：本地工作區（未推送遠端）
> 基準：`ARENA_HALF = 24` 平面方盒場地、既有守塔／生存／局外成長與 `data/themes/modern_forest/campaign.json` 流程。

## 1. 現況與實作順序

**接手時現況**

- `scripts/main.gd` 以 `IsoTerrain.fill_arena()` 鋪 49×49 平面地磚、四面矮牆、固定裝飾；`ARENA_HALF=24`，敵人與英雄都只被夾在方盒內。
- 角色、投射物、建築與特效全部呼叫 `Iso.to_screen()`，沒有高度概念；敵人直線追水晶，沒有繞障。
- 塔位是固定 6.5 半徑圓環，兵營固定 9.5 圓環，掉落物只做方形 clamp。
- HUD 警報永久停留、操作說明不可收合、面板可同時疊開、Esc 只切暫停。
- 對話／章節立繪使用 `_cutout.png`（半透明軟邊、20 萬色），全身 `hero_promo_cutout.png` 小腿被去背挖出缺口。

**實作順序（實際執行）**

1. 資料化：`data/forest/forest_map.json`（尺寸／區域／路網／坡道／出生點／地標／鏡頭／渲染參數）、`forest_buildings.json`、`asset_specs.json`。
2. 程序生成與驗證：`scripts/forest_map.gd`（地形、高度、水域、橋、坡道、建築阻擋、BFS 流場、塔位／兵營位、出生點、seed 可重現、安全回退）＋ headless 多 seed 探針。
3. 渲染：`scripts/forest_battlefield.gd`（36 分區各含多高度 TileMapLayer、崖面、橋、坡道、MultiMesh 地表散佈、樹木、地標、建築、視距剔除）。
4. 接入玩法：`ForestTerrain` 統一高度／碰撞／流場 → 主控、英雄、敵人、守軍、波次、掉落、鏡頭；建築破壞同步解阻擋並重算流場。
5. HUD／模態／立繪 A 方向與遮罩修復、HeroRig 8 向回退。
6. Godot 匯入檢查、多 seed 生成、headless 整合驗收、離屏截圖（真實視窗固定在 `-20000,-20000`，內容以 SubViewport 渲染，不改視窗大小）。

## 2. 森林樣板內容

| 項目 | 值 | 說明 |
|---|---|---|
| 可探索範圍 | `radius=84`，169×169 格 | 全寬 168 格 vs 原 48 格 = **3.5 倍寬**；地磚 64×32 等角，約 28,561 格 |
| 每格高度 | `elevation_px=10`（0／1／2） | 台地最高 2 級；崖面 1 級＝10px、2 級＝20px |
| 中央防區 | `sanctum.radius=15` | 濕石鋪面、符文圈、水晶、8 個塔位（半徑 7.4）、2 個兵營位（±90°，半徑 11） |
| 外圍區域 | 林地（西北／南）、溪谷（東側縱貫）、石階台地（西南／北丘）、遺跡（東北）、林地＋溪流 | 區域以橢圓權重混合，加噪聲擾動避免棋盤格 |
| 路網 | 環路 1、主岔 7、支路／繞行 5 | 直段＋ Catmull-Rom 曲線、岔路、環路、西側繞行、東向過溪橋 |
| 水域 | 溪寬 4.2 格＋岸 2.4 格 | 水面不可走、岸線可走；`spoke_e_bridge` 交叉處自動生成橋面（可走） |
| 坡道 | 4 條（台地 3 條 2 級、北丘 1 條 1 級） | 坡道格高度沿線性內插，只有坡道格可跨高度；每條坡道另有專屬「精確走向條帶」素材；兩側 1.5 格肩帶地形對齊坡道的整數層（見下） |
| 地標 | 6 處（林地之心、遺跡門、台地之冠、溪橋、倒木巨樹、北丘烽台） | 手工配置座標＋生成式周邊散佈 |
| 出生點 | 8 個 | 皆驗證可經流場到達水晶（`spawn_reachable=8`） |
| 建築 | 19 件（10 可破壞、9 不可破壞） | 木棚 5、柵欄 5；遺跡拱門 1、岩壁 4、斷柱 3（另 1 個地標柱） |
| 效能 | 分區 36 chunks（每 chunk 32×32 格） | 分區 TileMapLayer、MultiMesh 散佈 703、樹 170、只對視野內 chunk 顯示；地圖與流場只在生成／破壞時更新 |

### 高度、碰撞、導航

- **統一入口 `ForestTerrain`（`scripts/forest_terrain.gd`）**：`height_at`／`height_px`／`is_walkable`／`move`／`find_free_near`／`flow_dir`；沒有地圖時自動退回平面座標，封面與舊探針不受影響。
- **投影 `Iso.view_pos(w)`**：等角座標再扣掉 `height * elevation_px`；角色、敵人、守軍、掉落物、投射物、特效、建築、樹木、鏡頭全部改用同一投影；`Iso.mouse_to_world()` 以疊代扣高度修正滑鼠瞄準。地形格另以多高度 TileMapLayer 分層繪製並保持 32px 等角格對齊。
- **可通行規則**：目標格必須 `F_WALK`、非水、非阻擋；相鄰格高度差 ≤1 且低格必須是坡道（`can_step_cells`）；橋只連同高度路；水域／岸邊不可建塔。
- **導航**：敵人往水晶的長程移動改用 **BFS 流場**（`map.flow`，以水晶為源點、8 向、只走可跨越的格），`_steer_move()` 依流場轉向並以 `move_circle` 做圓形碰撞滑動；短程追擊與首領衝鋒直線前進、撞障改走流場或中止衝刺；蜘蛛與守軍同樣吃地形碰撞。未使用 `NavigationRegion3D`（2D 等角專案無 3D 導航需求），以等效流場＋分區取代，成本固定在生成／破壞時重算。
- **出生點**：波次使用 `wave_manager.spawn_points`（取自地圖），生成時再檢查 `is_circle_free` 並就近找空格；掉落在森林以 `find_free_near` 找可走位置。
- **坡道精確走向（`tools/forest_ramp_kit.py`、`assets/forest/ramps/`、`forest_battlefield._prepare_ramps/_build_ramps`）**：舊 `forest_extra.png` 的坡道格是「固定斜向」階梯貼圖，鋪在斜向坡道上時踏面不垂直於行進方向、相鄰高度層之間還會露縫。現在每條 `config.ramps` 坡道在生成時以等角解析投影畫成一張連續條帶 `assets/forest/ramps/<id>.png`＋`ramps.json`：踏面嚴格垂直於該坡道世界軸向（0.46 世界/階）、沿軸向以連續高度 `lerp(from_h, to_h, s/L)` 爬升（不再一格跳一層）、交錯石板縫與裂縫以世界座標雜訊生成、兩側路緣石、可見側有 8px 擋土裙牆、遠側 1px 暗緣。遊戲內 `forest_battlefield.gd` 先核對 `ramps.json` 的幾何簽名（`from/to/width/from_h/to_h/elevation_px`）才使用條帶（z 蓋過地磚與崖面）；不符或欠檔時該坡道自動退回舊石階磚。使用條帶的坡道格底磚改鋪 `terrace` 岩面並照常生成崖面（封住量化高度差在兩側留下的縫隙）。另外 `ForestTerrain.height_px()` 改走 `ForestMap.visual_height_px()`：條帶足跡（`s∈[0,L]`、`|q|≤寬/2`）內以幾何位置直接算連續高度（不依格位取整，走在條帶任何位置含路緣都平滑），出了足跡後在 `RAMP_VIS_BLEND`（0.6 世界）內以 smoothstep 平滑落到肩帶地面；角色／掉落／鏡頭在斜坡與路緣都平滑升降，可通行與跨階規則仍用整數格高度（`height_at`）。
- **坡道中段高度連續（`forest_map._conform_ramp_shoulders`、`RAMP_SHOULDER=1.5`、`RAMP_VIS_BLEND=0.6`）**：先前坡道條帶雖是連續斜線，但兩側地形仍按自然台地橢圓帶以斜向台階切過坡道中段（例如 0→2 坡道在 s≈2.8 旁側已抬到 1 層、s≈11 又切到 2 層），造成條帶時而埋在草面下、崖面齒狀穿插，且走在路緣附近時腳底高度在連續值與整數層間反覆跳 3–7px。現在 `_apply_ramps()` 末尾把每條坡道兩肩（`s∈[0,L]`、`|q|≤寬/2+1.5`，以格中心計）內的非坡道、非水格高度改為坡道在該格軸向位置的 `roundi(lerp(from_h,to_h,s/L))`（兩條坡道肩帶重疊時取離坡道邊緣較近者）；被降回 0 層的舊石台地磚改回草地，其餘由 `_mark_rims()` 重標台面邊緣。於是坡道兩側地形與坡道自身的離散層（`s≈L/4`、`3L/4`）在同一條垂直線上換層，中段兩側是同一層平台，不再有斜向台階切斷坡道；`visual_height_px()` 以條帶幾何足跡判斷並在邊緣 0.6 世界內平滑混合，實測沿條帶邊緣最大步進 0.125px、橫越路緣 0.250px（修正前沿條帶邊緣在格位交界單步會跳 3–7px）。

### 建築（`scripts/forest_building.gd`、`scenes/forest_building.tscn`）

- 資料驅動：`data/forest/forest_buildings.json` 定義 `types`（category／destructible／hp／states／anchor／footprint／block_nav／passable_after_destroy／fragments／contact_radius／replacement）與 `placements`。
- 木棚（110 HP，2×2 格）與柵欄（45 HP，3×1 格）：受損外觀在 HP ≤55% 切換 `damaged`，歸零切 `rubble`，一次性解除阻擋並 `rebuild_flow()`；碎片限額 `DEBRIS_LIMIT=5`；`_destroy()` 具重入保護，重複命中不會重播事件。
- 岩壁／遺跡拱門／斷柱：`destructible=false`，任何傷害無效，永久阻擋，顏色以冷色微亮與木質建築區分。
- 英雄近戰呼叫 `battlefield.hit_buildings(origin, reach, damage, dir)`，命中可破壞建築；新一局 `reset_destructibles()` 還原外觀、重新阻擋並重算流場。
- 建築破壞時 `main._on_building_destroyed()` 觸發短暫警報與提示。

### 生成驗證與安全回退

- 生成後驗證：水晶可達、8 個出生點可達、塔位／兵營位無碰撞且可走、建築全部合法放置；失敗會 `_build_safe_fallback()` 建 33×33 安全樣板並在 HUD 顯示「安全地圖」警報。
- 同 seed 完全可重現；seed 由 `forest_map.json` 的 `seed` 固定，執行時可用 `-- --forest-seed=123` 覆寫（本輪多 seed 僅變動道路擺動與細節，尺寸／區域／驗證不變）。

## 3. 可調參數

| 檔案 | 參數 | 作用 |
|---|---|---|
| `data/forest/forest_map.json` | `seed`、`radius`、`elevation_px` | 地圖尺寸與高度像素（`radius` 直接改探索範圍） |
| `scripts/forest_map.gd` | `RAMP_SHOULDER`（1.5）、`RAMP_VIS_BLEND`（0.6） | 坡道肩帶對齊寬度（以格中心的世界軸向距離計）、坡道足跡外視覺高度混合寬度 |
| | `sanctum.radius / tower_ring / tower_count / barracks_ring / barracks_angles_deg` | 水晶防區、塔位數與半徑、兵營位 |
| | `regions[]`（`center/rx/rz/base/levels/density/kind`） | 區域種類、範圍、高度台地、植被密度 |
| | `creek.points/width/shore` | 溪流走向與寬度 |
| | `roads[]`（`ring` 或 `polyline`、`width`、`points`） | 路網（直段、曲線、岔路、環路、繞行） |
| | `ramps[]`（`from/to/width/from_h/to_h`） | 高度入口；改動後重跑 `python tools/gen_forest_assets.py` 重新生成坡道條帶（否則該條自動退回舊石階磚） |
| | `spawn_points[]`、`start_pos`、`landmarks[]` | 出生點、英雄起點、手工地標 |
| | `camera.overview_zoom / follow_zoom / overview_focus` | 總覽與跟隨鏡頭；`overview_focus=defense` 聚焦水晶與防線 |
| | `render.chunk_cells / cull_margin / tree_count / scatter_count` | 分區大小、視距剔除邊界、樹與地表散佈數量 |
| `data/forest/forest_buildings.json` | `types.*` | 建築 HP、狀態貼圖、footprint、阻擋與破壞後通行、碎片上限、替換說明 |
| | `placements[]` | 建築座標 |
| `data/forest/asset_specs.json` | `terrain_atlas`、`forest_atlas`、`ramps`、`cliffs`、`buildings`、`trees`、`ground_scatter`、`portraits` | 素材規格、狀態、替換入口 |
| `tools/forest_ramp_kit.py` | `STEP_LEN`、`CURB_W`、`CURB_BLOCK`、`WALL_SKIRT_PX`、`LANE_W`、`LIGHT_W` | 坡道條帶的踏面深度、路緣寬與塊長、擋土裙牆高度、石板長、受光方向 |
| `scripts/forest_map.gd` | `Terrain`、`F_*` flags、`_zone_id` | 地形種類與區域代碼 |
| `scripts/hud.gd` | `ALERT_DEFAULT_TIME`、`_build_controls_panel()` 字級 | 警報秒數、操作說明字級 |

## 4. 素材規格與替換入口

- 既有已驗收素材沿用：`assets/terrain/tileset_atlas.png`（6×4 地磚）、`assets/terrain/objects/*`（草／灌木／花／菇／柱）、符文圈、出生點標記。
- **本次新增（已由同風格像素完稿替換，`status: final`，已標在 `asset_specs.json`；仍可用同名同尺寸 PNG 覆蓋替換）**：
  - `assets/forest/forest_extra.png`：440×168 補充圖集 6×2 格、40 色（水 3 格：冷青三階水色＋虛線細浪峰＋冰藍反光點；岸 3 格：濕卵石岸＋泡沫線＋淺水帶；橋橫／縱：7 板橋面＋木紋＋舊金釘＋欄杆立柱；坡道 3：3 階石階＋踏板石板縫＋受光踏面／暗面；台地石階：6 塊 Voronoi 石板＋受光倒角＋苔蘚）。
  - `assets/forest/ramps/<id>.png` ＋ `ramps.json`（`ramp_plateau_south/west/east`、`ramp_hill_south`）：每條坡道一張等角條帶（如 south 314×356、west 914×206、east 244×410、hill 414×228）與錨點／幾何簽名；踏面垂直坡道軸向、連續高度、石板交錯縫、路緣石與擋土裙牆。
  - `assets/forest/cliff_{left,right}_{10,20}.png`：32px 寬崖面（1／2 級；苔蘚覆簷亮唇、波狀岩層、垂直裂紋、垂根、底部夜幕暗面）。
  - `assets/forest/props/tree_{a,b,c}.png`：闊葉大樹（128×160，錨點 64,152）／高瘦闊葉樹（112×176，56,168）／針葉杉（112×176，56,168）；前後遮疊樹冠、受光葉簇弧、暗部葉洞、舊金果實、樹皮溝紋與根部。
  - `assets/forest/props/wood_shed_{base,damaged,rubble}.png`（160×176，錨點 80,162）、`fence_{base,damaged,rubble}.png`（208×112，錨點 104,98）、`ruin_arch.png`（192×184，錨點 96,170：磚砌倒角、楔石分縫、拱心石舊金符文、右端崩口、垂藤）、`rock_wall.png`（176×128，錨點 88,112：五塊稜角巨石、岩階棱線、裂紋、苔帽、地衣與舊金礦點）。
  - 生成方式：`python tools/gen_forest_assets.py`（共用 `tools/forest_art_kit.py`：專案色票、Bayer 4×4 有序抖動、每張 MEDIANCUT 限色 ≤26 色、硬邊 alpha 0/255 與 2 階抖動硬邊陰影、1px 夜幕 `#0B1219` 描邊、固定種子；坡道條帶由 `tools/forest_ramp_kit.py` 直接輸出專案色票色、硬邊 alpha，約 11–12 秒）；輸出色數 13–26 色，與既有 `assets/terrain/objects`（14–24 色）一致；替換方式：覆蓋同名同尺寸 PNG 即可，不需改碰撞、錨點、資料或生成程式。
- **素材現況**：上一輪列出的素材缺口（樹 3、木棚 3 態、柵欄 3 態、遺跡拱門、岩壁、崖面 4 張、橋面、水面、岸線、坡道、台地石階）已全部以同風格像素補齊，資料夾由 `assets/forest/placeholder/` 更名為 `assets/forest/props/`（同步更新 `forest_buildings.json`、`asset_specs.json`、`forest_battlefield.gd`）。森林地表散佈沿用既有已驗收草地／灌木／花／菇素材。若之後取得正式美術，逐項覆蓋即可，尺寸、錨點與狀態入口見 `asset_specs.json`。
- **立繪 A 方向**：`UiTheme.hero_art(true/false)` 回傳最近鄰硬邊限色變體，缺失逐級回退。
  - 半身（對話／英雄資訊）：`assets/ui/hero_portrait_cutout_pixel.png`（832×1248，alpha 僅 0/255，21 色，1px 夜幕描邊）。
  - 全身（章節／勝利）：`assets/ui/hero_promo_cutout_pixel.png`（960×1440，23 色）；來源 `hero_promo_cutout.png` 已修復小腿遮罩缺口（`tools/make_cutout_styles.py::repair_full_body_mask`，補回 5,550 px 褲管與橫跨光帶）。
  - 回退：`*_pixel.png` → `*_cutout.png` → 原始 `*.jpg` → 無立繪（文字仍正常）。

## 5. HUD、模態與 HeroRig

- **HUD**：左上水晶（標題／血條／副標）、右上波次／箭塔／守軍與「操作說明 [F1]」按鈕、左下元素／技能／英雄血條／XP／提示。所有容器以錨點與 `MarginContainer` 排版；字級已調大以利 720p 閱讀。
- **短暫警報**：`flash_alert()` 2.2 秒自動淡出（波次、箭塔癱瘓、建築破壞）；水晶碎裂修復使用 sticky 警報，修復或結束時 `hide_alert()`。
- **操作說明**：F1 或右上按鈕收合／展開，說明文字 `autowrap`。
- **模態管理**：`_modal_lock_active()` 在背包、星盤、卡片、事件、結算、劇情、章節演出、主題選擇開啟時鎖住英雄移動／攻擊（`hero.input_locked`）；Esc 先關最上層可關面板，無面板才切暫停；I／K／H 開啟其一會收起其餘，K↔H 在星盤內切換水晶／英雄樹。長文字標籤統一 `AUTOWRAP_WORD_SMART`。
- **HeroRig 8 向**：`resolve_direction()` 優先使用自身分件（SE／NE／NW／SW），缺件時退回最近正向並自動 `flip`（W、NW、SW），全部缺失回傳 false 由 `hero.gd` 退回整圖 atlas；`set_flip` 由 rig 內部管理。

## 6. 改動檔案

**新增**
- `scripts/forest_map.gd`、`scripts/forest_terrain.gd`、`scripts/forest_battlefield.gd`、`scripts/forest_building.gd`、`scenes/forest_building.tscn`
- `data/forest/forest_map.json`、`data/forest/forest_buildings.json`、`data/forest/asset_specs.json`
- `assets/forest/*`（圖集、崖面）、`assets/forest/props/*`（樹 3、木棚 3 態、柵欄 3 態、遺跡拱門、岩壁）、`assets/forest/ramps/*`（4 條坡道精確走向條帶＋`ramps.json`）、`tools/gen_forest_assets.py`、`tools/forest_art_kit.py`（共用像素繪圖工具）、`tools/forest_ramp_kit.py`（坡道條帶解析生成器）
- `tools/forest_gen_probe.gd`（多 seed 生成）、`tools/forest_smoke.tscn` + `forest_smoke_probe.gd`（整合驗收）、`tools/forest_capture.tscn` + `forest_capture.gd`（截圖）
- `assets/ui/hero_portrait_cutout_pixel.png`、`hero_portrait_cutout_neon.png`、`hero_promo_cutout_pixel.png`、`hero_promo_cutout_neon.png`
- `design/forest/shots/*.png`、`design/forest/vertical-slice.md`（本文件）

**修改**
- `scripts/iso.gd`：新增 `view_pos()`、`mouse_to_world()` 高度修正、`facing()`／`FACINGS_8`。
- `scripts/main.gd`：森林／平面雙路徑、`_cmdline_seed()`、塔位／兵營位／起點、鏡頭設定與邊界、建築事件、掉落定位、模態鎖定與 Esc／I／K／H／F1 管理、警報改 sticky／flash。
- `scripts/camera_rig.gd`：`configure()`、`overview_focus`、`set_world_bounds()`、`set_overview(instant)`。
- `scripts/hero.gd`：地形移動、`input_locked`、HeroRig 8 向呼叫、近戰命中建築。
- `scripts/hero_rig.gd`：`DIR8_FALLBACK`／`resolve_direction()`／`_has_body_parts()`，`apply_character_skin()` 内含鏡像與缺件回退。
- `scripts/enemy.gd`：流場轉向 `_steer_move()`、衝鋒／蜘蛛／擊退的地形處理。
- `scripts/guard_soldier.gd`、`scripts/wave_manager.gd`：守軍地形碰撞、波次出生點改用地圖點。
- `scripts/hud.gd`：重寫為錨點排版、可收合操作說明、短暫警報、字級調整。
- `scripts/story_dialogue.gd`、`scripts/ui_cinematic.gd`、`scripts/cover_info_panel.gd`、`scripts/ui_theme.gd`：A 方向立繪與近鄰顯示、`hero_art()` 回退鏈。
- `scripts/inventory_panel.gd`、`scripts/crystal_panel.gd`：新增 `close()`／`is_open()`。
- `tools/make_cutout_styles.py`：新增 `repair_full_body_mask()`。
- 素材更名配套：`data/forest/forest_buildings.json`、`data/forest/asset_specs.json`、`scripts/forest_battlefield.gd`（`assets/forest/placeholder/` → `assets/forest/props/`；`asset_specs.json` 各項狀態改 `final` 並補上完稿描述）。
- 坡道精確走向與中段高度連續：`scripts/forest_map.gd`（`ramp_id_of`、`ramp_index_at(_cell)`、`_ramp_geometry`、`ramp_continuous_height`、`visual_height_px` 幾何足跡＋邊緣混合、`_conform_ramp_shoulders` 肩帶對齊坡道整數層、`RAMP_SHOULDER`／`RAMP_VIS_BLEND`）、`scripts/forest_terrain.gd`（`height_px` 改連續視覺高度）、`scripts/forest_battlefield.gd`（`_prepare_ramps`／`_build_ramps`／條帶簽名核對與回退／坡道格底磚與崖面規則）、`data/forest/asset_specs.json`（新增 `ramps` 區塊）、`tools/gen_forest_assets.py`（呼叫 `make_ramps`）、`tools/forest_ramp_kit.py`、`tools/forest_smoke_probe.gd`（新增坡道條帶與連續高度檢查、修正敵人投影檢查的時序依賴）。
- `assets/ui/hero_promo_cutout.png`（修復遮罩；並重生 `_pixel`／`_neon`）。
- `scripts/talent_tree.gd`（**並行編輯檔案**，僅修兩處阻塞執行的語法／型別推導：`in ("key","core")` → `in ["key","core"]`、`var copy: Dictionary = ...`；其餘未動）。

> 註：工作區另有其他並行中的修改（`scripts/meta.gd`、`scripts/talent_panel.gd`、`data/vfx/manifest.json`、`design/*` 等）非本次森林樣板產物，未納入本文件。

## 7. 驗證結果

| 項目 | 指令 | 結果 |
|---|---|---|
| Godot 版本 | `Godot_v4.7.2-stable_win64_console.exe --version` | 4.7.2 |
| 資源匯入／載入 | `godot --headless --path . --import` | 無腳本／資源錯誤（僅既有 `tools/route_b_baseline` 警告） |
| 多 seed 生成 | `godot --headless --path . --script tools/forest_gen_probe.gd` | seed 20261223／1／7／42／999／123456 全部 `ok=true fallback=false`，約 0.6–0.7 s／張；8/8 出生點可達、塔位與兵營位無衝突、建築 19 件 |
| 整合驗收 | `godot --headless --path . res://tools/forest_smoke.tscn` | **62 checks / 0 fail**（前 57 項＋：4/4 坡道條帶素材啟用且 0 退回、坡道中段連續高度 h=0.740 vs 格高度 1、條帶邊緣沿軸向最大步進 0.125px、橫越路緣最大步進 0.250px、154 格肩帶高度全部等於最近坡道在該格的整數層；註：原「敵人螢幕投影」檢查改比對敵人自身 `world_pos` 的投影，消除 headless 物理幀時序造成的偶發誤差） |
| 坡道中段高度連續 | 探針逐條沿坡道取樣 161 點×兩側邊緣、5 處橫越路緣 30 步 | 修正前邊緣單步跳 3–7px；修正後 0.125px／0.250px，肩帶 154 格全對齊 |
| 坡道回退路徑 | 暫時移除 `assets/forest/ramps/ramps.json` 後跑整合驗收 | `ramps=0 ramp_fallback=4`、崖面回到 126（舊石階磚路徑）、無崩潰；還原後恢復 4/4 |
| 素材生成 | `python tools/gen_forest_assets.py` | 重新產出圖集、4 張崖面、3 棵樹、拱門、岩壁、木棚 3 態、柵欄 3 態、4 張坡道條帶＋`ramps.json`，`--import` 無錯誤 |
| 素材替換後重驗 | `godot --headless --path . res://tools/forest_smoke.tscn`、`forest_capture.tscn`（離屏） | 62 checks / 0 fail；14 張截圖全數重拍（`04_ramp_slope.png` 已換成精確走向條帶＋對齊肩帶），路徑更名後遊戲內正常顯示 |
| 多 seed 實際主場景 | `godot --headless --path . res://tools/forest_smoke.tscn -- --forest-seed=N`（N=1、42、999） | 三個 seed 皆 **62 checks / 0 fail**，主控正確套用種子 |
| 實機截圖 | `godot --path . --position -20000,-20000 --show-window res://tools/forest_capture.tscn` | 真實視窗回報位置 `(-20000,-20000)`，內容於 SubViewport 擷取，不縮放／不置中真實視窗；14 張 PNG（見下） |

**截圖清單（`design/forest/shots/`）**

- `01_overview_1600x900.png`：建造總覽（水晶、塔環、濕石防區與周邊森林）。
- `02_follow_bridge_valley.png`：戰鬥跟隨、溪谷與過溪橋。
- `03_plateau_high_ground.png`：西南石階台地（高度 2、崖面、地標柱）。
- `04_ramp_slope.png`：台地石階坡道（精確走向條帶：踏面垂直坡道軸向、連續高度、岩面肩部與崖面封縫；兩側肩帶地形已對齊坡道整數層，中段兩側為同一層平台）。
- `05_shed_before.png`／`06_shed_damaged.png`／`07_shed_destroyed.png`：木棚破壞前／受損／殘骸（含碎片與破壞警報）。
- `08_overview_1280x720.png`、`09_overview_1920x1080.png`、`10_overview_1024x768_4x3.png`、`12_overview_1720x720_ultrawide.png`：720p／1080p／4:3／超寬排版。
- `11_controls_1280x720.png`：720p 展開操作說明。
- `13_dialogue_portrait_A.png`：A 方向半身對話立繪。
- `14_chapter_fullbody_A.png`：A 方向全身章節立繪（含修復後的小腿）。

## 8. 已知限制與未執行項目

- **未在白晝／實機完整打完 48 波**：僅驗證波次啟動、出生點生成與流場可達；未做全戰役平衡試玩。
- **碰撞未接 Godot 物理**：角色／敵人採地圖格＋圓形滑動的手動碰撞（與原專案一致），沒有 PhysicsBody 層。
- **無實際 NavigationRegion3D**：以 BFS 流場＋滑動等效；動態建築僅在摧毀／重置時重算流場，流場為整張地圖重建（約數十毫秒），未做增量更新。
- **seed 差異**：區域、路網骨架與建築配置為固定樣板，seed 只影響曲線擺動、散佈／樹木／地標細節與部分路面變體；若要更強的程序變化需擴充 `forest_map.gd` 的區域擾動參數。
- **森林素材為程序生成像素完稿**：水面、岸、橋、坡道條帶、台地石階、崖面、樹、建築三態已是同風格像素完稿（非佔位色塊），但仍是程序繪製而非手繪正式美術。坡道已改為依 `config.ramps` 解析生成的精確走向條帶；**若只改 `forest_map.json` 的坡道座標／寬度／高度差或 `elevation_px` 而沒有重跑 `python tools/gen_forest_assets.py`，遊戲會偵測簽名不符並讓該坡道退回舊的固定斜向石階磚**（仍可玩，只是方向回到近似）。坡道中段的高度連續已處理：條帶足跡內視覺高度以幾何位置連續計算、路緣外 0.6 世界混合到肩帶，兩肩 1.5 格內地形對齊坡道整數層（平台換層線與坡道離散層同在 `s≈L/4`、`3L/4` 的垂直線）。仍保留的取整：**可通行與跨階規則用整數格高度**（`height_at`）；肩帶對齊以格中心判斷、半格取整在 `s≈L/4`／`3L/4` 會有一級（10px）台階貼著條帶兩肩（屬台地擋土牆，行走只能在坡道格跨層）；若在 JSON 改坡道參數而未重跑生成器，該坡道退回舊斜向石階磚，但肩帶仍會依新參數對齊。
- **總覽鏡頭**：只聚焦水晶與防線中段（`overview_zoom=0.55`），不顯示整座 3.5 倍森林；探索其他區域需切換跟隨鏡頭。
- **並行編輯**：工作期間 `scripts/talent_tree.gd`、`scripts/talent_panel.gd`、`scripts/meta.gd` 正由其他工作修改；曾因 `talent_panel.gd` 解析錯誤使最後一輪補拍失敗一次（既有截圖不受影響）。如專案再次出現 `TalentPanel` 解析錯誤，需由該並行工作修正。
