# 設計與規劃文件地圖

最後整理：2026-12-23。本檔是 `design/` 的唯一入口；**只做分組索引，不移動檔案**（多支生成器硬編碼 `design/` 路徑，歷史記錄亦被其他文件引用）。`tools/` 的工具鏈索引獨立維護於 [tools/README.md](../tools/README.md)，兩者分開。新文件請按下方分類歸位，歷史記錄不要改名。

## 1. 必讀主線（改代碼前先看）

| 文件 | 用途 |
|---|---|
| [master-plan-bible.md](master-plan-bible.md) | 總綱：世界觀、主角凍結設定、九界主題、里程碑總表 |
| [dev-plan.md](dev-plan.md) | 開發計劃：里程碑 M1–M10、驗收標準、風險 |
| [ai-handoff.md](ai-handoff.md) | AI 交接：決策記錄、接手順序（2026-12-23 已按本機重寫） |
| [audit-2026-12-23.md](audit-2026-12-23.md) | 2026-12-23 工程體檢與整改計劃 |
| [assets-inventory.md](assets-inventory.md) | 素材四類清單（運行時／來源／備用／可重建）、動態路徑與授權缺口 |
| [export-exclude-preview.md](export-exclude-preview.md) | 匯出預設排除清單（A–G 逐檔列示、體積與實測結果；倉庫不刪檔） |
| [wolf-three-states-plan.md](wolf-three-states-plan.md) | 狼 attack/hurt/death 三態方案 #WOLF-003（§8 1–4 已完成） |
| [wolf-three-states-acceptance.md](wolf-three-states-acceptance.md) | 狼三態驗收報告（獨立復測、交付件、目視對照、引擎五態與回歸結果） |
| [desktop-campaign-acceptance.md](desktop-campaign-acceptance.md) | 桌面視覺 12 態與完整 4 局 48 波實機驗收（12 張 1600×900 截圖與 `shot_info` 修復）；截圖見 `desktop-acceptance/` |
| [difficulty-curve-acceptance.md](difficulty-curve-acceptance.md) | 48 波理論威脅曲線＋三檔無保底／保底實測承壓（含 `difficulty-curve.json` 與 `difficulty-curve.svg`） |
| [profiler-acceptance.md](profiler-acceptance.md) | Godot Performance 高波次效能量測與 P2 決策（含離屏／headless 原始 JSON 與 `profiler-curve.svg`） |
| [theme-roadmap.md](theme-roadmap.md) | 主題版本 1.0–8.0 與共用玩法架構 |
| [theme-hero-asset-plan.md](theme-hero-asset-plan.md) | **每主題一英雄**素材總計畫：10 名英雄名冊、交付規格、工具路由與優先佇列（2026-12-24 起為英雄素材權威） |

## 2. 系統設計（對應 `scripts/` 與 `data/`）

| 文件 | 對應代碼 |
|---|---|
| [crystal-tree.md](crystal-tree.md) | 局外水晶樹設計稿（現行資料在 `data/talents/crystal.json`；舊 `crystal_tree.gd` 保留相容不刪） |
| [hero-meta.md](hero-meta.md) | 英雄局外成長 |
| [talent-tree-spec.md](talent-tree-spec.md)、[talent-star-chart-v2.md](talent-star-chart-v2.md) | 雙天賦星盤：資料層 `talent_tree.gd`、繪製 `talent_chart.gd`、面板 `talent_panel.gd` |
| [equipment.md](equipment.md) | 裝備：`equipment.gd`、`inventory_panel.gd` |
| [theme-combat-framework.md](theme-combat-framework.md) | 主題戰鬥槽位：`theme_combat.gd`、`data/themes_combat.json` |
| [skill-vfx-expansion-plan.md](skill-vfx-expansion-plan.md)、[vfx-integration.md](vfx-integration.md) | 技能與特效：`data/skills.json`、`skill_fx.gd`、`skill_runtime.gd`、`fx.gd` |
| [ui-spec.md](ui-spec.md) | 像素 UI：`ui_theme.gd`、`assets/ui/manifest.json` |
| [forest/vertical-slice.md](forest/vertical-slice.md) | 森林垂直切片 |

## 3. 美術規範（凍結結論）

| 文件 | 用途 |
|---|---|
| [art-direction.md](art-direction.md) | 統一美術方向：色票、光源、等角鏡頭、8 向 |
| [art-style-handpainted-spec.md](art-style-handpainted-spec.md) | 高精度手繪像素上位規範 |
| [art-gen-spec-v2-hires.md](art-gen-spec-v2-hires.md) | 生成决策 D1–D14 與精度門檻 |
| [art-asset-register.md](art-asset-register.md) | 素材總表、授權與驗收狀態（分類與缺口盤點見 assets-inventory.md） |
| [pixel-art-tooling.md](pixel-art-tooling.md) | 工具鏈與交付流程 |
| [art-prompt-guardrails.md](art-prompt-guardrails.md)、[art-gen-defect-ledger.md](art-gen-defect-ledger.md) | 提示詞護欄、缺陷帳本 |

## 4. 驗收與交付記錄（只讀證據，不代表目前狀態）

- 玩法：`acceptance-report*.md`、`barracks-acceptance.md`、`map-terrain-acceptance.md`、`route-b-*-report.md`、`integration-report-w1-weapon-overlay.md`
- 角色/裝備：`acceptance-report-hero-nosword.md`、`acceptance-report-gear-weapon.md`、`gear-batch-*.md`、`neck-narrow-fix-acceptance.md`、`variants-*.md`、`wave-weapon-acceptance.md`
- 敵人：`forest-enemies-pack-*.md`、`forest-enemies-sample-gate.md`、`spec-card-forest-enemies.md`
- 素材：`p0-core-assets-acceptance.md`、`p1-elemental-vfx-acceptance.md`、`map-terrain-acceptance.md`

## 5. 提示詞與審稿記錄（索引分組，不移動）

- `prompts-*.md`（11 份，含 `prompts-gear-head-body-neck-hand-leg-shin-foot-cape-weapon-nosword.md`）、`spec-card-*.md`（6 份）、`art-review-*.md`（10 份）
- `gen_hero_prompt_doc.py`、`gen_hero_gear_prompt.py`、`gen_hero_attack_wave_prompt.py` 直接讀寫 `spec-card-*.md`，因此僅按前綴索引歸組，不實體遷移

## 6. 原型與臨時產物

- `wolf_three_states_delivery/`：狼三態同構交付目錄（`frames/wolf_{attack,hurt,death}_f0..f7.png` 24 張逐幀、`QA_wolf.json`、`manifest.json`、`SELF_REPORT_wolf.md`、5 張目視對照圖 `wolf_{attack,hurt,death}_contact.png` / `wolf_three_states_overview.png` / `game_scale_wolf_three_states.png`；由 `tools/build_wolf_delivery.py` 與 `tools/make_wolf_contact_sheets.py` 從入庫主表產生並逐像素核對）
- `progress-tracker.html`、`crystal-tree-ui-prototype.html`：可視化進度/原型，非權威來源；說明見 `crystal-tree-ui-prototype.md`
- 各類 `*.png`、`*.json`（`*_verify.json`、`*_audit.json`）：驗收附圖與機讀結果

## 7. 專項規劃與歷史快照

| 類別 | 檔案 |
|---|---|
| 專項規劃／決策 | `wolf-three-states-plan.md`（狼三態缺口方案）、`hero-gear-overlay-plan.md`、`hero-8dir-art-spec.md`、`hero-sheet-animation-decision.md`、`enemy-id-audit.md`、`art-upscale-pipeline-verify.md`、`route-b-plan.md` |
| 歷史快照（頂部已加橫幅，只讀證據） | `art-generation-brief.md`、`art-precision-rework-brief.md`、`art-upgrade-plan.md`、`external-assets-usability-v1.md`、`intake-audit.md`、`map-art-research.md` |
| 其他驗收／評審 | `art-pilot-review.md`、`scale-up-prototype-report.md`、`sword_wave-acceptance.md` |

## 維護規則

1. 權威狀態看三處：`ai-handoff.md`（現況交接）、`audit-2026-12-23.md`（工程體檢與進度）、`assets-inventory.md`（素材分類），以及各文件頂部的更新日期；正文中的「目前／待做」若與代碼衝突，以代碼與 headless 驗證為準。
2. 新增文件先歸類再落盤；歷史驗收記錄不改寫，改由新文件覆蓋結論。
3. 本輪僅做分組索引，**不移動 `design/` 與 `tools/` 檔案**；任何刪除/歸檔都先寫進 `_archive/.../MANIFEST.md`，保持可回溯。
