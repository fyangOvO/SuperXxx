# 桌面視覺與完整戰局實機驗收報告（2026-12-23）

> 閉合 `design/dev-plan.md` Demo 驗收清單、`design/acceptance-report.md` 兩項 SKIP（清單 2 的 WASD/滑鼠與完整 48 波結算）
> 以及交接文件「桌面視覺／完整戰役未驗收」的剩餘項。

## 1. 驗收口徑與合規

| 項 | 做法 |
|---|---|
| 引擎 | Godot 4.7.2.stable（本機 WinGet），`gl_compatibility`，解析度 1600×900 |
| 桌面視覺 | 非 headless `--position -3000,-3000`（視窗移出螢幕，真實 Windows DisplayServer 渲染），跑完即 `quit()` |
| 完整戰局 | `--headless` 長跑 48 波（無渲染後緩衝，純流程與存檔閉環） |
| 合規 | 不開 CDP／除錯埠、不推 localhost 預覽、不抓桌面、無殘留行程；僅在遊戲內 `get_viewport().get_texture()` 取圖 |
| 截圖目錄 | `design/desktop-acceptance/`（12 張 1600×900 PNG；已由 `export_presets.cfg` 的 `design/*` 排除，不入發佈包） |

## 2. 桌面視覺驗收：`tools/desktop_visual_probe.gd/.tscn`

**結果：24 PASS / 0 FAIL / 12 張有效截圖，0 個 SCRIPT ERROR。**
每張圖均驗證 `err=0`、1600×900、採樣色數 ≥ 4（非黑屏／純色），再逐張目視確認。

| # | 檔案 | 狀態 | 目視結論 |
|---|---|---|---|
| 01 | `01_cover.png` | 封面 `scenes/cover.tscn` | 主視覺、標題、選單（開始／英雄／裝備／天賦星盤／設定／離開）與存檔摘要完整可讀 |
| 02 | `02_prep_overview.png` | 開局配置 | 森林等角地形、水晶、4 座塔配置面板、HUD 提示清晰，無缺圖或錯位 |
| 03 | `03_wave_combat.png` | 開波戰鬥 | 等章節開場演出（242 幀）完全收起後拍攝；水晶、4 塔、英雄、地形、HUD 與 4 隻敵人正常渲染 |
| 04 | `04_cards.png` | 選卡面板 | 3 選 1（輕盈／水球術 Lv.1→2／疾風）清晰，無演出遮擋 |
| 05 | `05_inventory.png` | I 背包 | 9 個裝備槽與背包說明完整，可讀 |
| 06 | `06_crystal_talent.png` | K 水晶星盤 | 175 節點星盤、五大星域、右側節點詳情與搜尋列完整可讀 |
| 07 | `07_hero_talent.png` | H 英雄星盤 | 58 節點星盤、四大星域與右側詳情完整可讀 |
| 08 | `08_controls.png` | F1 操作說明 | 按鍵與地形／道路提示完整可讀 |
| 09 | `09_event.png` | 波間事件 | 「流浪商人」標題、描述與 3 個選項按鈕完整可讀 |
| 10 | `10_summary.png` | 局間結算 | 清波／通關／無破水晶／精華明细與「開始下一局」按鈕完整 |
| 11 | `11_defeat.png` | 失敗結算 | 水晶崩解標題與「按 R 重新開始」提示完整 |
| 12 | `12_victory.png` | 全數通關演出 | 戰績、3 張獎勵卡與「再戰一局／返回封面」完整 |

> 首次拍攝時 03–06 被章節開場的像素溶解轉場與「第一幕 · 巡獵」橫幅遮蓋；已修正探針等待 `cinematic.is_busy()` 結束後重拍，屬探針時序問題，非遊戲缺陷。

## 3. 清單 2 輸入與戰鬥入口：`tools/desktop_input_probe.gd/.tscn`

**結果：14 PASS / 0 FAIL / 2 SKIP，0 個 SCRIPT ERROR（連續 3 次一致）。**

- **WASD 映射（PASS）**：`Iso.wasd_to_world` + `Iso.facing` 8 組按鍵覆蓋 8 個朝向（N/NE/E/SE/S/SW/W/NW）；套用 S 鍵斜向 SE 後英雄整圖貼圖切至 `hero_*_SE.png`。
- **左鍵近戰（PASS）**：`hero._melee()` 對前方目標造成實際傷害（實測 26.0 → 0.4），觸發命中流程。
- **右鍵元素彈（PASS）**：`hero._wave()` 實際發射投射物並進入冷卻（2 → 3），無腳本報錯。
- **合成按鍵邊界（SKIP ×2）**：實測非 headless 離屏視窗下，`Input.parse_input_event` 即使同時設 `keycode` 與 `physical_keycode`，`Input.is_physical_key_pressed` 按下時仍為 `false`、放開後反為 `true`；滑鼠合成按鈕亦為 `false`。`hero.gd` 的移動與普攻直接讀真實硬體狀態，故「真人 WASD／滑鼠手感」仍需使用者在桌面親手走一遍，不以腳本冒充通過。

### 本輪修復的真實缺陷
`scripts/hero.gd:535` 呼叫 `skill_runtime.shot_info(element)`，但 `SkillRuntime` 未實作該方法（設計檔 `skill-vfx-expansion-plan.md` 已約定），導致滑鼠右鍵元素技必報 `Nonexistent function 'shot_info'`。已於 `scripts/skill_runtime.gd` 補上 `shot_info(element) -> Dictionary`（回傳 `tier_info(shot_line(element))`，無分級線時回傳空字典由 `_wave()` 回退舊表），並由探針 `SkillRuntime.shot_info 契約` 覆蓋。

## 4. 完整戰局長跑：`tools/full_campaign_probe.gd/.tscn`

**結果：10 PASS / 0 FAIL，0 個 SCRIPT ERROR。** 走真實 `start_next_wave` → 刷怪 → 敵人死亡 → `wave_cleared` → 選卡／事件 → 局間結算 → `begin_run` → 最終 `all_cleared` → `end_game` → `cinematic.play_victory` → `Meta.save_now` 路徑；長跑中為驗證流程閉環（非平衡）對英雄與水晶做半血保底。

| 檢查 | 實測 |
|---|---|
| `wave_started` / `wave_cleared` | 48 / 48（4 局 × 12 波） |
| 走過局次 | `run = [0, 1, 2, 3]` |
| 局間結算 | 3 次（第 1/2/3 局末） |
| 選卡 | 44 次（48 − 4 個局末波不發卡） |
| 波間事件 | 13 次（首次長跑為 16 次，隨機事件抽取所致） |
| `all_cleared` | 4 次（每局末各 1 次） |
| 最終狀態 | `State.END`，`is_victory_showing = true` |
| Meta 存檔 | `user://meta.cfg` 載入 `OK`，精華 132 → 174 並持久化（首次長跑 92 → 132） |

> 刷怪節奏由 `WaveManager._spawn_wave` 的 `0.32s/隻` 固定間隔決定，48 波全自然刷完約需 6 分鐘；此為既有設計節奏，未為驗收改動遊戲邏輯。

## 5. 復現命令

```bash
GODOT="/c/Users/11265/AppData/Local/Microsoft/WinGet/Packages/GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe/Godot_v4.7.2-stable_win64_console.exe"
"$GODOT" --position -3000,-3000 --path "D:/超級混亂" res://tools/desktop_visual_probe.tscn --quit-after 1800
"$GODOT" --position -3000,-3000 --path "D:/超級混亂" res://tools/desktop_input_probe.tscn --quit-after 600
"$GODOT" --headless --path "D:/超級混亂" res://tools/full_campaign_probe.tscn --quit-after 45000
```

## 6. 仍待使用者確認的邊界

1. **真人桌面手感**：初測已回饋鏡頭過遠與劍氣方向偏移並完成修正（見 §7），修正後的實機手感待復測確認。
2. **平衡性**：本次長跑以流程閉環為目標做了半血保底；後續已補三檔難度曲線承壓（見 [difficulty-curve-acceptance.md](difficulty-curve-acceptance.md)），但仍屬單次隨機種子實測，未做多樣本勝率統計。
3. **效能量測**：已補 Godot Performance 高波次量測與 P2 決策（見 [profiler-acceptance.md](profiler-acceptance.md)）；離屏視窗下部分渲染監視器為靜態快照，可見全屏桌面 GPU 成本仍待覆核。
4. `affine_invert det == 0` 為主場景首幀渲染階段的既有 headless／離屏現象，不影響畫面與流程，沿用既有審計結論未改動遊戲邏輯。

## 7. 試玩手感修正（2026-12-23）

真機試玩回饋三項，已全部修正並 reopen 12 態截圖覆核：

| 問題 | 原因 | 修正 |
|---|---|---|
| 進入遊戲畫面過遠 | `data/forest/forest_map.json` 的 `overview_zoom=0.55`、`follow_zoom=1.0`，開局使用 overview 拉遠 | `overview_zoom=1.15`、`follow_zoom=1.65`（`CameraRig` 預設常量同步）；開局、波間、局間結算點擊繼續後一律直接跟隨英雄 |
| 人物未正中放大 | 開局 `set_overview(true)` 聚焦水晶防線中段而非英雄；`world_bounds` clamp 在放大後不再觸發 | `main_arena.gd`、`main.gd`、`main_campaign.gd` 統一 `set_overview(false, true/false)`；英雄居中於螢幕中心，顯示高約 106px |
| 劍氣方向控制偏移 | `Iso.mouse_to_world` 使用 `camera.position`（`Camera2D` 為 `CameraRig` 子節點，自身 local position 恆為 0），忽略了父節點 `global_position` 與震屏 `offset`，相機一離開原點瞄準即偏移 | 改用 `camera.global_position + camera.offset + (mouse_viewport - viewport_center) / camera.zoom`；新增 `tools/aim_probe.gd/.tscn` 覆蓋 3 種相機位移 × 2 檔縮放 × 4 個滑鼠點＋震屏 offset，76 PASS / 0 FAIL |

回歸：`forest_smoke` 64/64、`aim_probe` 76/0、`acceptance_probe` 30 PASS/2 SKIP、`talent_probe`、`meta_cache_probe`、`ui_probe`、`wolf_probe` 27、`wolf_actions_probe` 28、`desktop_visual_probe` 24/0（12 張 1600×900 截圖已重拍，`02_prep_overview.png` / `03_wave_combat.png` 可見放大且英雄居中）。

銀橙AI出品，官網 https://yinchengai.cn/，回饋郵箱：yincheng@yinchengai.cn，微信公眾號：銀橙AI。
