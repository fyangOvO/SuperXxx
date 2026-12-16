# 水晶倖存者｜可玩 Demo

Godot 4.7 / GDScript 的俯視角守塔 × 生存肉鴿 demo。玩家在水晶周圍走位作戰，附屬箭塔自動防守；每波後取得升級與裝備，戰役精華可用於局外成長。

## 開始遊玩

1. 安裝 Godot 4.7 或更新的 4.x 版本。
2. 在 Godot 專案管理器匯入本資料夾的 `project.godot`。
3. 開啟專案後按 F6（執行主場景）或 F5（執行專案）。也可在終端機執行 `godot --path .`。
4. 開局先在畫面下方配置箭塔元素與強化，再按空白鍵開始第一波。

## 操作

| 操作 | 功能 |
|---|---|
| WASD | 移動英雄 |
| 滑鼠左鍵 | 近戰攻擊 |
| 滑鼠右鍵 | 朝滑鼠方向施放元素攻擊 |
| 1–7 | 切換元素 |
| 空白鍵 | 開始下一波；局間結算可繼續 |
| I | 開啟/關閉背包 |
| K | 開啟/關閉水晶樹 |
| Esc | 暫停/恢復 |
| R | 結算畫面重新開始 |

戰鬥提示會顯示在畫面下方。水晶碎裂時，站進水晶旁的金色修復圈即可修復；倒下後英雄會自動重生。

完成首局後可在 K 水晶樹解鎖「兵營 I」；兵營會自動派守軍攔截水晶附近的敵人，守軍陣亡後會自動補員。後續兵營節點可增加守軍容量、補員速度和兵營數量。

## 專案入口

- 主場景：`scenes/main.tscn`
- 遊戲流程：`scripts/main.gd`
- 主題目錄：`data/themes/index.json`、`scripts/theme_catalog.gd`
- 森林戰役資料：`data/themes/modern_forest/campaign.json`
- 設計與開發計劃：`design/dev-plan.md`
- 水晶成長：`design/crystal-tree.md`
- 英雄成長：`design/hero-meta.md`
- 裝備設計：`design/equipment.md`
- 特效庫適配評估：`design/vfx-integration.md`
- 特效匯入清單：`data/vfx/manifest.json`
- 統一美術方向：`design/art-direction.md`
- 主線英雄 8 向像素樣板 Pilot：`pixel_chars/hero_swordswoman_hq_iso8/PILOT.md`
- AI 接手文件：`design/ai-handoff.md`
- 美術素材總表與骨架規格：`design/art-asset-register.md`
- 像素美術生成工具與交付流程：`design/pixel-art-tooling.md`
- 主題版本與共用玩法架構：`design/theme-roadmap.md`

## 狀態

目前是可玩的開發 demo，設計內容包含更多主題與長線成長，尚未全部實作。各里程碑、驗收條件與美術完善順序見 [開發計劃](design/dev-plan.md)。
