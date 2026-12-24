# 水晶倖存者｜可玩 Demo

Godot 4.7 / GDScript 的 2D 等角（斜角 2.5D）守塔 × 生存肉鴿 demo。玩家在水晶周圍走位作戰，附屬箭塔自動防守；每波後取得升級與裝備，戰役精華可用於局外成長。

## 開始遊玩

1. 安裝 Godot 4.7 或更新的 4.x 版本。
2. 在 Godot 專案管理器匯入本資料夾的 `project.godot`。
3. 開啟專案後按 F5（執行專案）會先進入**封面／主選單**：全屏 16:9 高張力森林主視覺＋左側叠層像素選單，可選「開始遊戲、英雄、裝備、天賦星盤、設定」與「劇情回顧」；首次啟動自動播放序幕對話。主視覺缺席時自動降級為右側全身立繪，再降級為像素英雄＋發光水晶。
4. 想直接進戰鬥 Demo 可開啟 `scenes/main.tscn` 按 F6，或按 F5 後點「開始遊戲」。
5. 開局先在畫面下方配置箭塔元素與強化，再按空白鍵開始第一波。

## 操作

| 操作 | 功能 |
|---|---|
| WASD | 移動英雄 |
| 滑鼠左鍵 / 滑鼠右鍵 | 近戰攻擊 / 朝滑鼠方向施放元素彈 |
| Q / E / R | 技能槽：近戰 / 元素彈 / 元素大招（讀 `data/skills.json` 分級） |
| 1–7 | 切換元素 |
| 空白鍵 | 開始下一波；局間結算可繼續 |
| I | 開啟/關閉背包 |
| K | 開啟/關閉水晶天賦星盤 |
| H | 開啟/關閉英雄天賦星盤 |
| F / G / V | 英雄星盤主動技能：衝鋒／戰吼／旋風斬（需先在英雄星盤點亮） |
| F1 | 展開／收起操作說明 |
| T / Esc | 關閉天賦星盤／關閉最上層面板，無面板時切換暫停 |
| R | 遊戲中：元素大招；結算畫面：重新開始本局 |
| 星盤內：拖曳／滾輪／點選／雙擊 | 平移、縮放、選取節點、聚焦 |
| 星盤內：方向鍵／Enter／Shift+Enter | 移動選取、升級一級、購買可負擔等級 |
| 星盤內：F／R／Shift+R／1–5 | 全圖展開、重置視角、重設星盤（確認返還）、聚焦星域 |

> 開發備註：自動化或背景起遊戲時，可加 `--park` 參數讓視窗啟動後移到螢幕外並最小化（`scripts/window_parker.gd`）；不帶參數時視窗正常顯示。

戰鬥提示會顯示在畫面下方。水晶碎裂時，站進水晶旁的金色修復圈即可修復；倒下後英雄會自動重生。

完成首局後可在 K 水晶天賦星盤解鎖「兵營 I」；兵營會自動派守軍攔截水晶附近的敵人，守軍陣亡後會自動補員。後續兵營節點可增加守軍容量、補員速度和兵營數量。

兩棵星盤的效果都會在主線戰鬥中生效：水晶星盤 30 個增量樞紐（晶核／箭塔／防線／共振／收穫）與共振光環（`scripts/aura.gd`），英雄星盤四維／被動／主動／質變（`scripts/hero.gd`、`scripts/skill_runtime.gd`、`scripts/balance.gd`、`scripts/enemy.gd`、`scripts/main.gd`）。F 衝鋒、G 戰吼、V 旋風斬只在對應「衝鋒／戰吼／旋風斬」節點點亮後可用；詳細「數值鍵 → 生效點」對照見 `design/talent-star-chart-v2.md` §10。

## 專案入口

> 目錄索引分開維護：**工具鏈**見 [`tools/README.md`](tools/README.md)（審計／校驗／產生器／回歸探針），**設計與規劃文件**見 [`design/README.md`](design/README.md)（主線／系統設計／美術規範／驗收與提示詞）。兩者只做分組索引，不移動檔案。

- 啟動封面／主選單：`scenes/cover.tscn`、`scripts/cover_screen.gd`
- 主場景：`scenes/main.tscn`
- 遊戲流程：`scripts/main.gd`（狀態機／戰鬥事件）＋ `main_arena.gd`（場景搭建）、`main_panels.gd`（面板協調）、`main_campaign.gd`（戰役流轉）、`main_input.gd`（按鍵映射）
- 主題像素 UI：`assets/ui/manifest.json`、`scripts/ui_theme.gd`（autoload `UiTheme`）、`design/ui-spec.md`
- 像素轉場：`scripts/ui_transition.gd`（autoload `UiTrans`，溶塊／擦拭／淡入淡出）
- 劇情對話：`scripts/story_dialogue.gd`、`data/ui/dialogue.json`
- 關卡／Boss／通關演出：`scripts/ui_cinematic.gd`、`scripts/cover_info_panel.gd`
- UI 素材生成：`tools/gen_pixel_ui.py`（可重跑；原創、無外部授權依賴）
- 字體分層：`scripts/ui_theme.gd` 的 `font("hud"/"ui"/"body"/"title")`；首選 Fusion Pixel / Ark Pixel（OFL），缺席時降級到已附授權的 Noto
- 正式字體下載：`python tools/fetch_fonts.py`（GitHub releases，需可連外網；自動寫入 `assets/fonts/`）
- 點陣標題：`tools/gen_pixel_font_atlas.py`、`scripts/pixel_label.gd`、`assets/ui/pixel_font_atlas.png/.json`
- 高張力插畫（精緻插畫，非像素）：`assets/ui/cover_key_visual.jpg`（封面）、`hero_portrait_story.jpg`（劇情半身母版）、`boss_intro_visual.jpg`（Boss 登場）、`hero_promo.jpg`（全身母版）；透明摳圖人物層 `hero_portrait_cutout.png`／`hero_promo_cutout.png` 用於對話與章節／通關演出，直接疊在像素戰場上；母版與全套提示詞見 `design/hero-key-visual/prompts.md`，授權狀態見 `design/art-asset-register.md`
- 高精度像素 UI：`tools/gen_pixel_ui.py` 生成 `assets/ui/` 22 張 PNG 與 `manifest.json`，可重跑
- 主題目錄：`data/themes/index.json`、`scripts/theme_catalog.gd`
- 森林戰役資料：`data/themes/modern_forest/campaign.json`
- 設計與開發計劃：`design/dev-plan.md`
- 匯出預設：`export_presets.cfg`（Windows Desktop；排除 A–G 非運行時目錄，逐檔清單與實測見 `design/export-exclude-preview.md`）
- 雙天賦星盤（英雄／水晶）：`design/talent-tree-spec.md`、`design/talent-star-chart-v2.md`（HD 像素星盤重構）、資料 `data/talents/index.json`、`crystal.json`、`hero.json`、放射佈局 `crystal_layout.json`／`hero_layout.json`、資料層 `scripts/talent_tree.gd`、主題 `scripts/talent_style.gd`、星盤繪製 `scripts/talent_chart.gd`、面板 `scripts/talent_panel.gd`、控件 `talent_rank_ticks.gd`／`talent_progress_bar.gd`／`talent_branch_item.gd`；生成器 `tools/gen_talent_data.py`、`gen_crystal_layout.py`、`gen_hero_layout.py`、`gen_talent_assets.py` → `assets/ui/talent/`（可重跑）
- 水晶成長：`design/crystal-tree.md`
- 英雄成長：`design/hero-meta.md`
- 裝備設計：`design/equipment.md`
- 特效庫適配評估：`design/vfx-integration.md`
- 特效匯入清單：`data/vfx/manifest.json`
- 技能與攻擊特效擴充規劃：`design/skill-vfx-expansion-plan.md`
- 技能特效目錄：`data/skills.json`（播放入口 `scripts/skill_fx.gd`；分級表 `progressions` 13 線 × 3 級）
- 技能分級執行層：`scripts/skill_runtime.gd`（Q 近戰 / E 元素彈 / R 大招；等級越高 → 數量、體積、配色、傷害遞增）
- 主題戰鬥框架：`design/theme-combat-framework.md`、資料 `data/themes_combat.json`、查詢層 `scripts/theme_combat.gd`（7 主題 × 11 槽位 + 7 元素攻擊）
- 場景氛圍框架：`data/scene_ambient.json`（7 主題 × 5 槽 = 35 個天候/地標/傳送門/符文/地面），鋪層 `scripts/scene_ambient.gd`；總覽 `design/vfx-export/ambient_contact.png`
- 特效導出工具：`tools/build_skill_progressions.mjs`、`tools/build_theme_combat.mjs`、`tools/build_scene_ambient.mjs`、`tools/export_pixelfx_skills.mjs`、`tools/pixelfx/`（MIT）
- 統一美術方向：`design/art-direction.md`
- 主線英雄 8 向像素樣板 Pilot：`pixel_chars/hero_swordswoman_hq_iso8/PILOT.md`
- AI 接手文件：`design/ai-handoff.md`
- 美術素材總表與骨架規格：`design/art-asset-register.md`
- 素材四類清單（運行時／來源／備用／可重建、動態路徑與授權缺口）：`design/assets-inventory.md`
- 像素美術生成工具與交付流程：`design/pixel-art-tooling.md`
- 主題版本與共用玩法架構：`design/theme-roadmap.md`
- 每主題一英雄素材總計畫（10 名英雄名冊、規格、工具路由、優先佇列）：`design/theme-hero-asset-plan.md`；舊英雄 v1 與裝扮／武器覆蓋層已退役歸檔於 `_archive/2026-12-24_hero_v1_retire/`

## 狀態

目前是可玩的開發 demo，設計內容包含更多主題與長線成長，尚未全部實作。各里程碑、驗收條件與美術完善順序見 [開發計劃](design/dev-plan.md)。
