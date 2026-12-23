# 裝扮覆蓋層補齊批驗收（hurt/dead/attack_wave × 192 張）

日期：2026-12-22 · 交付：`C:\Users\11265\Doubao\chats\2026-12-16\new-chat-0\art_delivery\gear_batch_rest`

## 1. 範圍

8 槽（head/body/neck/hand/leg/shin/foot/cape）× 3 動作（hurt/dead/attack_wave）× 8 方向 = **192 張**主檔 + 192 張位元組相同的別名檔。
加上前批 192 張（walk/idle/attack），合計 **384 張 = 8 槽第 1 變體 × 6 動作 × 8 方向** 全滿。
每張 4096×576 RGBA = 8 幀 × 512×576，透明裝備覆蓋層，與底表逐幀同座標疊加。

底表來源：hurt/dead 為遊戲倉 `assets/sprites/hero_{action}_{DIR}.png`；attack_wave 原只在交付目錄，本輪一併入庫 `assets/sprites/hero_attack_wave_{DIR}.png`（8 張，4096×576 RGBA，先前 8 向動作表審查已通過）。

## 2. 獨立復測（不採信生成方 QA 自報）

工具 `tools/verify_gear_batch_rest.py`，原始數據 `design/gear_batch_rest_verify.json`：

- **192/192 PASS**，0 硬失敗；上色像素合計 **5,019,291**（與交付 README 一致）。
- 色板從 24 張底表 PNG 實提（64 色）獨立核對：覆蓋層用色全在色板內、≤64 色；alpha 二值 0/255；尺寸/幀數正確；y ∈ [60,518]；覆蓋率 <20%。
- 3×3 美術格（192 行 × 170 列）0 破碎；每張與 manifest 的 sha1 / 像素數 / 用色 / 逐幀像素一致；別名檔位元組相同。
- 空幀：硬編碼 29 個允許空幟（hurt 1、dead 28），實測 **29 個全部出現且無額外空幀**。hurt neck N F4 為背面無 V 皮膚格；dead 28 個皆為倒地遮擋/無附著點，底表本身即同款造型，不會穿幫。
- 重複幀：dead 每張 F6/F7 覆蓋層逐位元組相同（底表兩幀相同）；attack_wave F7 與 hurt F7 的非 head 槽覆蓋層一致。

**6 條 WARN（放行，如實記錄）**：生成方 QA 的 `paint_only_on_base_opaque` 項實際標為 `null`（README §5 說法與資料不符，未真正檢查）。獨立復測發現 6 張 attack_wave 覆蓋層有少量像素落在底表透明處：

| 檔 | 溢出像素 | 性質 |
|---|---|---|
| body attack_wave NW / S | 9 / 12 | 深色輪廓描邊，落部分透明格 |
| leg attack_wave S / SE | 288 / 283 | 褲色/描邊，98/96 格中僅 6/12 格全透明 |
| shin attack_wave S / SE | 72 / 37 | 綁腿色，27/14 格中僅 5/4 格全透明 |

最大 288 px = 整圖 0.012%，2× 合成預覽下不可見，屬輪廓邊缘 1 格溢出，非資料損壞。復測腳本設 0.02%（472 px）上限，超限才判 FAIL。

## 3. 視覺抽檢

2× 合成預覽抽 4 張高風險：
- `leg_dead_N`：站立→跪→倒→躺 8 幀，短褲/綁腿/鞋在蜷腿與躺平幀跟隨身體，F6/F7 一致。
- `hand_hurt_SW`：HAND_OVERRIDE 補丁生效，護腕貼手不誤選胸前 V 碎塊。
- `head_attack_wave_E`：發帶/飄帶跟隨頭部；護腕在 F0–F2 加寬（7px→30px）後可見。
- `leg_attack_wave_S`（WARN 最大張）：溢出在褲管深色描邊處，合成圖看不出違和。

與前批已驗收的 3 動作畫風一致。

## 4. 入庫

- `assets/sprites/hero_gear_{slot}_{action}_{DIR}_0118.png` × 192 + 192 個 `.import`；hurt/dead/attack_wave 各 64 張。
- `assets/sprites/hero_attack_wave_{DIR}.png` × 8 + 8 個 `.import`（attack_wave 底表，引擎路徑現已有效）。
- 全域覆蓋層達 384 張，與武器層同目錄約定。

## 5. 引擎接入

- `scripts/hero.gd`：`GEAR_ACTIONS` 由 3 動作擴為 6 動作（walk/idle/attack/hurt/dead/attack_wave），`ACTION_FPS` 補 attack_wave=18（與原 attack 同節奏）；`_refresh_gear_overlays()` 註記更新。hurt/dead 裝扮層即時生效。
- **attack_wave 播放分叉**：`_wave()` 原先一律 `_play_action("attack")`，`"attack_wave"` 只是無 atlas 時的骨架 fallback，故 64 張 attack_wave 裝扮層沒有播放入口。現改為「無武器變體 → 優先播 attack_wave 動作表（含 8 槽裝扮層）；有武器變體 → 沿用 attack + 武器層」。原因是 attack_wave 沒有對應武器層素材（0 張），有武器時改用專表會讓太刀等外觀突然變回預設短劍。戰鬥數值零改動。
- `assets/sprites/hero_attack_wave_{DIR}.png` × 8 入庫後 `_has_atlas("attack_wave")` 為真，引擎路徑有效。
- `tools/gear_overlay_probe.gd`：舊「hurt 清空裝扮層」斷言已過期，改為「hurt 載入對應裝扮層」。

## 6. 引擎驗證

| 項 | 結果 |
|---|---|
| 補齊批專項探針 `tools/gear_rest_probe.tscn` | **63/63 PASS**：6 動作 × 8 向 × 8 槽 = 384 張路徑全有效、幀同步（含 dead F6/F7 索引）、3 新動作 z=5、`_wave()` 無武器走 attack_wave／有武器走 attack、底表 atlas 可用 |
| 裝扮回歸 `gear_overlay_probe.tscn` | 75/75 PASS（hurt 斷言更新後） |
| W1 武器層回歸 `w1_overlay_probe.tscn` | 1213 OK / 0 FAIL |
| 劍氣 / 塔箭 / 元素 VFX | 15/15、13/13、59/59 PASS |
| 戰鬥閉環 `acceptance_probe.tscn` | 27 PASS / 2 FAIL / 2 SKIP——兩項 FAIL 仍是既有 I/K 面板時序問題，與本輪無關 |
| 編輯器編譯 | 0 SCRIPT ERROR |
| 主場景無頭冒煙 | 0 SCRIPT ERROR（僅退出時無害資源佔用警告） |

## 7. 預留 / 約束

- hurt/dead/attack_wave 為第 1 變體；其餘 4 變體（560 組）未動。
- 放量時須維持同一程序化管線（3×3 網格 + 底表 64 色板對位），勿混精製原畫風。
- dead 的 fall 幾何為啟發式規則，褲口/綁腿交界在蜷腿幀可能偏移 1–2 格；目視抽檢未見明顯違和。
- 實機手感類事項依約往後，本輪全為腳本/無頭驗證。
