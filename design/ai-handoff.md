# AI 接手文件

> **【已廢止／歷史快照 · 2026-12-24】** §22「使用者已確認的決策」第 1 條「沿用主線女劍士」**已廢止**，改為「每主題一英雄，H0 赤瞳戰猴／暗影猴王為起點，H0–H9 十名主題英雄」；§24／§27／§32 的 gear overlay／換裝骨架敘述為 v1【歷史快照】；§19「尚未實作金幣與商店」需校正為「產金已接、消費出口未做」。接手先讀 [`docs/studio/01-design-baseline.md`](../docs/studio/01-design-baseline.md)、[`01a-design-decisions.md`](../docs/studio/01a-design-decisions.md) 與 `docs/studio/gdd/`；本檔其餘工程現況僅作 2026-12-23 快照。

最後整理：2026-12-23（以本機 `D:\超級混亂` 實際狀態為準）。下一位接手者先讀本文件，再讀下方連結，直接從「下一步」繼續。

## 專案位置與 Git

- 工作目錄：`D:\超級混亂`
- 專案：Crystal Survivors，Godot 4.7.2 / GDScript，渲染 `gl_compatibility`。
- 目前分支：`route-b-iso2d`（HEAD `94441f6`）。
- **注意多 worktree**：另有 Codex worktree（detached HEAD，較舊，`main.gd` 以 K 開 `CrystalPanel`、`Meta` 依賴 `CrystalTree`）。本機為最新版本，改動前先確認你在哪個 worktree。
- 舊水晶樹 `crystal_panel.gd` + `crystal_tree.gd`（145 節點）**不可直接刪除**，保留分支相容；本地 `main.gd` 僅實例化 `CrystalPanel`，無開啟入口。

## 產品目標與現況

目標是「英雄割草生存 × 水晶守衛塔防 × 局外肉鴿成長」的 Godot demo。

- 入口：`scenes/cover.tscn` 封面／主選單 → `scenes/main.tscn` 主戰鬥。
- 現行玩法：WASD 移動、Q/E/R 近戰／元素彈／大招、1–7 切元素、元素箭塔、4 局 × 12 波森林戰役、升級選卡、波間事件、裝備、兵營守軍、雙天賦星盤（K 水晶／H 英雄）與局外精華／天賦點存檔。
- 尚未實作：金幣與商店、水晶主動技能（M7）、其他主題（街道／公司／古代）。
- 操作與入口以根目錄 [README.md](../README.md) 為準；里程碑與狀態見 [dev-plan.md](dev-plan.md)；最新審計見 [audit-2026-12-23.md](audit-2026-12-23.md)。

## 使用者已確認的決策

1. **畫風**：高精度像素畫，**【已廢止：沿用主線女劍士 → U1 每主題一英雄／H0 赤瞳戰猴，見 01a-design-decisions.md §一】**，128×128 英雄級精細度，等角斜角 2.5D + 角色 8 向。
2. **角色交付**：先通過 `ref1` 與 SE 方向 Pilot 審查，再批次產生其他方向；`art-direction.md` 規定像素簇、色票、描邊、光源。
3. 使用者提供的暗色地圖只借用冷暗奇幻氣氛、藍綠水域、環形焦點與晶體光點，不用其手繪材質。
4. 人形沿用共用 `HeroRig` 骨架與分件錨點；整角色 sprite sheet 是造型／動作參考，不能未經確認取代換裝骨架。
5. 各主題共用系統與像素語言，以水晶、兵營、敵人、技能、裝備、色票與限定英雄做差異。

## 美術與素材現況

- `assets/sprites` 已交付英雄 8 向、裝備 overlay、森林 8 種敵人 × 40 張精靈表；Kenney 素材僅存於 `assets/_source` 離線歸檔，執行時不引用。
- `assets/_source`、`assets/_standby` 是離線製作來源／備用，**不是垃圾**，不可僅憑執行時無引用就刪。
- `HeroRig` 目前仍只有 `S/N/E` 錨點（`hero_rig.gd:66`），缺 `NE/SE`。
- VFX：`data/vfx/manifest.json` 已有 254 條特效（含 pixelfx 導出）；`Fx._ready()` 讀 manifest 註冊動畫精靈，缺檔回退 shader/CPU 特效。曲線／時間軸只做演出節奏，碰撞命中由戰鬥程式決定。
- 規範入口：[art-direction.md](art-direction.md)、[art-asset-register.md](art-asset-register.md)、[pixel-art-tooling.md](pixel-art-tooling.md)、[vfx-integration.md](vfx-integration.md)。

## 主要技術缺口與優先順序

| 優先度 | 範圍 | 內容 |
|---|---|---|
| P0 | 版本基準 | 基線提交 `731d52b` 已完成，重構分支 `cleanup/2026-12` |
| P1 | `main.gd` | 已拆出 `main_arena.gd`（場景搭建）、`main_panels.gd`（面板協調）、`main_campaign.gd`（開局重置／通關結算／主題切換／結束）、`main_input.gd`（按鍵映射與英雄星盤主動技）；欄位仍留在 `main`，`_input` 僅轉發 |
| P1 | `Meta` / `Balance` / `TalentTree` | 節點 ID、前置、效果鍵與 grants 驗證（`tools/verify_talent_data.py`）；存檔版本 v0/v1→v2 遷移、壞檔隔離回退、效果／機制彙總快取（`tools/meta_cache_probe.tscn`，27 PASS） |
| P1 | 素材 | 執行時／來源／備用／可重建四類清單；授權審核；確認無引用且可重建才移出發佈包 |
| P2 | HUD 與天賦面板 | 共用像素主題、焦點狀態與排版元件；布局與購買邏輯分離 |
| P2 | 效能 | 已以 Godot Performance 監視器＋幀牆鐘量測 0/20/60/120 敵人與真實末波（[profiler-acceptance.md](profiler-acceptance.md)）；p95 ≤ 15.67 ms、暫不需要更新降頻／批次／物件池 |
| P2 | 文件 | README 入口、dev-plan 里程碑、art-direction 美術、crystal-tree 設計；定期對照程式 |

## 驗收清單

1. 用專案指定 Godot 版本匯入並執行主場景，檢查錯誤輸出。
2. 隔離存檔驗證初始狀態、購買、前置不足、餘額不足、重啟保留、舊檔載入。
3. 驗證 K 面板、波次、結算、裝備與兵營解鎖。
4. 檢查匯出包動態素材路徑、授權與缺圖回退。

> 現況（2026-12-23）：桌面 12 態視覺驗收（24 PASS / 0 FAIL，`design/desktop-acceptance/01..12.png`）、輸入邏輯入口（14 PASS / 0 FAIL / 2 SKIP）與完整 4 局 48 波長跑（10 PASS / 0 FAIL，含 44 次選卡、13–16 次事件、3 次局間結算、通關演出與 Meta 存檔）已完成，見 [desktop-campaign-acceptance.md](desktop-campaign-acceptance.md)。難度曲線三檔承壓（[difficulty-curve-acceptance.md](difficulty-curve-acceptance.md)：理論 200→31,663 HP／158.3×，零操作第 3 局崩盤、基礎自動操作 48 波通關水晶 76%）與 Godot profiler 效能量測（[profiler-acceptance.md](profiler-acceptance.md)：120 敵人 p95 14.87 ms、暫不需要降頻／批次／物件池）亦已完成。剩餘邊界：真人硬體 WASD／滑鼠手感、多種子勝率統計與可見全屏桌面效能覆核、逐項授權審核。未跑項目不得寫成通過。
