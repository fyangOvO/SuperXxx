# 設計與規劃文件地圖

最後整理：2026-12-23。本檔是 `design/` 的唯一入口；新文件請按下方分類歸位，歷史記錄不要改名（會被其他文件引用）。

## 1. 必讀主線（改代碼前先看）

| 文件 | 用途 |
|---|---|
| [master-plan-bible.md](master-plan-bible.md) | 總綱：世界觀、主角凍結設定、九界主題、里程碑總表 |
| [dev-plan.md](dev-plan.md) | 開發計劃：里程碑 M1–M10、驗收標準、風險 |
| [ai-handoff.md](ai-handoff.md) | AI 交接：決策記錄、接手順序（2026-12-23 已按本機重寫） |
| [audit-2026-12-23.md](audit-2026-12-23.md) | 2026-12-23 工程體檢與整改計劃 |
| [assets-inventory.md](assets-inventory.md) | 素材四類清單（運行時／來源／備用／可重建）、動態路徑與授權缺口 |
| [theme-roadmap.md](theme-roadmap.md) | 主題版本 1.0–8.0 與共用玩法架構 |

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

## 5. 提示詞與審稿記錄（可壓縮歸檔）

- `prompts-*.md`（含 5.4 MB 的 `prompts-gear-head-body-...md`）、`spec-card-*.md`、`art-review-*.md`
- 建議後續移入 `design/archive/`；移動前需先更新引用它們的 README 與其他文件

## 6. 原型與臨時產物

- `progress-tracker.html`、`crystal-tree-ui-prototype.html`：可視化進度/原型，非權威來源
- 各類 `*.png`、`*.json`（`*_verify.json`、`*_audit.json`）：驗收附圖與機讀結果

## 維護規則

1. 權威狀態看三處：`ai-handoff.md`（現況交接）、`audit-2026-12-23.md`（工程體檢與進度）、`assets-inventory.md`（素材分類），以及各文件頂部的更新日期；正文中的「目前／待做」若與代碼衝突，以代碼與 headless 驗證為準。
2. 新增文件先歸類再落盤；歷史驗收記錄不改寫，改由新文件覆蓋結論。
3. 任何刪除/歸檔都先寫進 `_archive/.../MANIFEST.md`，保持可回溯。
