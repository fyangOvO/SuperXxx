# 實機驗收報告（Crystal Survivors）

> （2026-12-16）**歷史快照**：本文記錄當時狀態；文中「Kenney／佔位素材」「manifest 空表」「3D 地形」等其中已被後續交付取代的部分不再更新。現況見 [ai-handoff.md](ai-handoff.md) 與 [audit-2026-12-23.md](audit-2026-12-23.md)。
> **2026-12-23 補跑**：本文 S6 的兩項未閉合（清單 2 WASD/滑鼠、完整 48 波結算）已由 [desktop-campaign-acceptance.md](desktop-campaign-acceptance.md) 補上離屏桌面視覺 12 態、輸入入口與 4 局 48 波長跑；真人硬體手感仍保留給使用者桌面確認。


驗收日期：2026-12-16　｜　對應：`design/dev-plan.md` Demo 驗收清單 + `design/intake-audit.md` Q1/Q2
執行引擎：Godot 4.7.2.stable（本機 WinGet）　｜　解析度：1600×900
執行方式：headless 邏輯探針（`tools/acceptance_probe.tscn`）+ 離屏截圖探針（`tools/screenshot_probe.tscn`）
**所有探針跑完即 `quit()`，不開調試埠、不殘留 GUI 視窗。**

---

## S1 結論摘要

1. **五項 Demo 驗收清單中，四項已實測通過，一項部分通過**：清單 1/3/4/5 全數由 headless 探針通過；清單 2 的 WASD/滑鼠因 headless 不產生物理按鍵狀態而標記 SKIP，但同一清單的「箭塔自動攻擊」已由實際刷間接驗證。
2. **畫面確認真實渲染**：離屏截圖取得開局與戰鬥兩張 1600×900 有效畫面，HUD、水晶、4 座箭塔、英雄、敵人、投射物、鏡頭切換全部可見，非黑屏或空畫面。
3. **最終計分 29 PASS / 0 FAIL / 2 SKIP**：
   - SKIP-1：WASD 移動與滑鼠攻擊（headless 限制，非缺陷）
   - SKIP-2：完整 48 波結算（超出單次 smoke 範圍，已驗證 wave_cleared + 選卡路徑）
4. **視覺現況印證交接判斷**：畫面仍為 Kenney/程式佔位幾何 + 低解析精靈，與既定的高精度像素 + 等角 2.5D + 8 向角色方向差距明顯，屬 P0/P1 美術欠債，非本輪缺陷。
5. **建議動作**：清單 2 的 WASD/滑鼠需你在桌面親自走一遍（我無法用 headless 替代）；其餘可視為 demo 流程已驗收。

## S2 適用口徑聲明

| 項 | 口徑 | 狀態 |
|---|---|---|
| 真實性 | 注入真實 `InputEventKey` 走 `_input`；直接讀執行期物件；遊戲內 `get_viewport()` 截圖 | 已執行 |
| 邊界 | `Input.is_physical_key_pressed` / `is_mouse_button_pressed` 只認真實硬體狀態，headless 注入無效 | 已標 SKIP |
| 截圖合規 | 視窗 `--position -3000,-3000` 移出螢幕；不使用 CDP / 9333 / 任何調試埠；`quit()` 後查無殘留行程 | 已執行 |
| 不改原始碼 | 只新增 `tools/*_probe.*` 與報告，未改任何既有 `.gd` / `.tscn` | 已遵守 |
| 存檔副作用 | 探針呼叫 `Meta.save_now()` 寫入 `user://meta.cfg`，值與記憶體一致（essence=54） | 已知並接受 |

## S3 依據與推導：逐項驗收結果

### 清單 1：開啟後進入場景，HUD 與角色可見，沒有腳本解析錯誤 — 通過

| 檢查 | 結果 |
|---|---|
| 主場景實例化 | PASS |
| 水晶 / 英雄 / HUD / 波次節點掛載 | PASS（全部在場景樹中） |
| 自動生成箭塔 | PASS（4 座） |
| HUD 可見且非空 | PASS（HUD.visible=true，子節點存在） |
| 腳本解析錯誤 | PASS（本輪 0 個 SCRIPT ERROR） |
| 視覺佐證 | `design/acceptance_prep.png`：水晶發光、4 塔環繞、英雄、完整 HUD 皆可見 |

### 清單 2：WASD 移動、滑鼠攻擊；水晶周圍箭塔自動攻擊 — 部分通過

| 檢查 | 結果 |
|---|---|
| WASD 移動 | **SKIP**：headless 不產生真實物理按鍵；須桌面實機 |
| 滑鼠左鍵近戰 / 右鍵元素技 | **SKIP**：同上 |
| 箭塔自動攻擊 | PASS（間接）：開波後場上出現 4 個敵人 + 投射物光點，`design/acceptance_wave.png` 可見 |

### 清單 3：空白鍵開始波次；擊殺升級可選卡；波次結束能繼續 — 通過

| 檢查 | 結果 |
|---|---|
| 初始狀態 PREP | PASS（state=0） |
| 空白鍵開波 | PASS（state=1，wave_started=1） |
| 刷怪請求 | PASS（spawn_requested=1） |
| 敵人節點生成 | PASS |
| 擊殺給經驗 | PASS（xp 0.0 → 10.0） |
| 刷怪佇列結束 | PASS（spawning=false） |
| 波次結算 | PASS（wave_cleared=1） |
| 選卡面板（3 選 1） | PASS（cards.visible=true，offers=3，has_next=true） |
| 回到 PREP 可繼續 | PASS（state=0） |

### 清單 4：I/K 介面開關，Esc 暫停/恢復；死亡、修復、結算流程 — 通過（結算長跑除外）

| 檢查 | 結果 |
|---|---|
| I 開背包 | PASS（`_panel.visible=true`） |
| I 關背包 | PASS（`_panel.visible=false`） |
| K 開水晶樹 | PASS（`_panel.visible=true`） |
| Esc 暫停 | PASS（time_scale=0） |
| Esc 恢復 | PASS（time_scale=1） |
| 水晶碎裂 | PASS（is_broken=true，broken 信號觸發） |
| 站進修復圈完成修復 | PASS（repaired=1，30 幀內完成） |
| 箭塔癱瘓 | PASS（destroyed=1，disabled=true） |
| 完整 48 波結算 | **SKIP**：超出單次 smoke 範圍 |

### 清單 5：確認存檔與重新啟動後的局外進度 — 通過

| 檢查 | 結果 |
|---|---|
| 存檔寫入 | PASS（`user://meta.cfg` 可讀，load=0） |
| 精華數值一致 | PASS（memory=54, disk=54） |
| 解鎖列表非空 | PASS（unlocked=1） |
| 重新啟動後讀回 | PASS（`Meta._ready()` 走 `load_save()`，與寫入值一致） |

## S4 十四項既有風險的實測對照

| 交接/審計所列風險 | 實測結論 |
|---|---|
| 塔全自動化，操作單薄 | 畫面與流程印證：玩家操作集中在英雄 + 開局配置 |
| 第一局從零開始太硬 | 開局即 4 座塔（非交接 M1 所述 3 座），起始資源比設計文件寬鬆 |
| Kenney/佔位素材未統一 | **視覺確認屬實**：草地/石柱為低多邊形佔位，角色為低解析精靈 |
| 8 向角色未落地 | 畫面中英雄為既有方向，未見 NE/SE 專用幀 |
| 特效 manifest 空表 | 戰鬥畫面未見 sprite-sheet VFX，僅投射物光點，與 fallback 一致 |

## S5 实操動作

### 你能直接在桌面執行的驗收命令

```bash
GODOT="/c/Users/11265/AppData/Local/Microsoft/WinGet/Packages/GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe/godot.cmd"

# 正常視窗跑遊戲，自行走清單 2（WASD + 左/右鍵）
"$GODOT" --path "D:/超級混亂"

# 重跑 headless 邏輯驗收（29 PASS / 0 FAIL 預期）
"$GODOT" --headless --path "D:/超級混亂" res://tools/acceptance_probe.tscn

# 重跑離屏截圖（改寫 C:/Users/11265/AppData/Local/Temp/accept_*.png）
"$GODOT" --path "D:/超級混亂" --position -3000,-3000 res://tools/screenshot_probe.tscn --quit-after 600
```

### 待你補做的唯一一項

- **清單 2 的 WASD/滑鼠**：請在桌面實際按 WASD 走位、左鍵近戰、右鍵元素技，確認手感與命中。這是 headless 无法替代的環節。

## S6 邊界與待核實

| 事項 | 影響 | 提供方 | 閉合方式 | 不閉合後果 | 當前狀態 |
|---|---|---|---|---|---|
| WASD/滑鼠手感 | 玩家操作核心 | 用戶桌面 | 開遊戲親自走一遍 | 清單 2 無法標記完整通過 | 閉合中（待用戶） |
| 完整 48 波 / 4 局戰役 | 長線平衡與結算 | 用戶或長跑腳本 | 寫自動化滿血通關腳本 | 只能聲稱單波閉環 | 未閉合 |
| 存檔副作用 | 探針寫入 essence=54 | 本輪 | 如不想保留可清除 `user://meta.cfg` 或重置 | 局外進度被探針值影響 | 已告知 |
| 美術一致性 | 視覺偏離既定方向 | 美術流程 | 依 art-direction / art-asset-register 替換 | demo 仍為佔位感 | 未閉合 |

---

## 本輪產出 / 未完成 / 建議下一步

- **本輪產出**：`design/acceptance-report.md`（本報告）；`design/acceptance_prep.png`、`design/acceptance_wave.png` 兩張實機截圖；`tools/acceptance_probe.gd/.tscn`（29 項邏輯探針）、`tools/screenshot_probe.gd/.tscn`（離屏截圖探針）；未改任何既有原始碼。
- **未完成**：清單 2 的 WASD/滑鼠（SKIP，需桌面）、完整 48 波長跑（SKIP）；探針檔案尚未決定是否納入 Git。
- **建議下一步**：請回報 Q1/Q2 的後續 —— 清單 2 由你在桌面走一遍後，即可把 Demo 驗收清單全部打勾；接著可進入 `intake-audit.md` 的 P1（8 向錨點 / VFX / Pilot）或 P2 整改。

銀橙AI出品，官網 https://yinchengai.cn/，回饋郵箱：yincheng@yinchengai.cn，微信公眾號：銀橙AI。
