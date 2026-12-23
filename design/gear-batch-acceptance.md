# 裝扮覆蓋層批量驗收（S 批 24 + 7dir 批 168 = 192 張）

日期：2026-12-22 · 交付：`C:\Users\11265\Doubao\chats\2026-12-16\new-chat-0\art_delivery\{gear_batch_S,gear_batch_7dir}`

## 1. 範圍

8 槽（head/body/neck/hand/leg/shin/foot/cape）× 3 動作（walk/idle/attack）× 8 方向（S/SE/E/NE/N/W/SW/NW）= 192 張。
每張 4096×576 RGBA = 8 幀 × 512×576，透明裝備覆蓋層，與 `hero_{action}_{DIR}.png` 底表逐幀同座標疊加。
此批為各槽第 1 變體；hurt/dead 動作、weapon 變體、第 2+ 變體、attack_wave 等未做（560 組未動）。

## 2. 獨立復測（不採信生成方 QA 自報）

工具 `tools/verify_gear_batch.py`，原始數據 `design/gear_batch_verify.json`：

- **192/192 PASS**（S 24 + 7dir 168），0 失敗。
- 色板從底表 PNG 實際提取（64 色）獨立核對：覆蓋層用色全在色板內、≤64 色。
- alpha 二值 0/255；尺寸 4096×576 RGBA；內容 y ∈ [60,518] 不出畫。
- 3×3 美術格完整（192 行 × 170 列向量化核對，0 破碎）。
- 覆蓋率 <20%；head/cape 允許落在底表透明處（飄帶/披風在身後），其餘槽 0 像素落在透明處。
- 每幀非空，已知例外 2 幀單獨放行：S 批 hand×attack×F2、7dir 批 hand×SE×attack×F3（握劍手被遮）。

  > 復測中修正 3 處**腳本**口徑錯誤（非素材問題）：① 網格行數 576/3=192 誤寫 170；② reshape 維度順序須先切行再切列（transpose）；③ 兩批各 1 個已知空幀需放行。修正後全過。

## 3. 視覺抽檢

2× 合成預覽抽 3 張高風險槽：
- `head_attack_N`：髮帶跟隨各方向馬尾，背面視角位置正確。
- `cape_walk_E`：側視披風只在背側（畫面左），前胸不出現。
- `neck_idle_SW`：護符在正面胸前 V 區，與衣領不打架。
與已驗收 S 向驗證片畫風一致，無違和。

## 4. 入庫

- `assets/sprites/hero_gear_{slot}_{action}_{DIR}_0118.png` × 192（與武器層同目錄同約定），192 個 `.import` 已生成。
- 8 槽 × 8 方向各 24 張，分布正確。

## 5. 引擎接入

- `scripts/hero_rig.gd`：新增 8 個 flat 整圖覆蓋層 sprite（`flat_{slot}`，前綴避免與骨骼分件 `gear_head` 等鍵名衝突），z=5 在 body 之上、weapon(6) 之下；新增 `set_gear_overlay()` / `sync_gear_frame()`；`hide_character_parts()` 一并清空。
- `scripts/hero.gd`：新增 `GEAR_SLOTS`/`GEAR_ACTIONS`、`_gear_cache`、`_refresh_gear_overlays()`；按 loadout 的 8 槽裝備 + 當前動作/方向載入對應表，轉向/動作切換/換裝/walk↔idle 時刷新，幀索引與 body 同步；hurt/dead/attack_wave 無素材時清空不疊。武器/戰鬥數值零改動。

## 6. 引擎驗證

| 項 | 結果 |
|---|---|
| 裝扮專項探針 `tools/gear_overlay_probe.tscn` | **75/75 PASS**：8 槽 sprite/z/初始隱藏、空 loadout 隱藏、裝滿載入、8 向×3 動作 192 張路徑全有效、frame 同步、hurt 清空 |
| W1 武器層回歸 `w1_overlay_probe.tscn` | 1213 OK / 0 FAIL（無退化） |
| 劍氣 `sword_wave_probe` | 15/15 PASS |
| 塔箭 `tower_arrow_probe` | 13/13 PASS |
| 元素 VFX `p1_vfx_probe` | 59/59 PASS |
| 編輯器編譯 | 0 SCRIPT ERROR |
| 主場景無頭冒煙 | 0 SCRIPT ERROR（僅退出時無害資源佔用警告） |

## 7. 預留 / 約束

- 放量時須維持同一程序化管線（3×3 網格 + 底表 64 色板對位），勿混精製原畫風。
- hurt/dead 動作無裝扮素材，這些動作會暫時不顯示裝扮層（回落底表），不影響可玩性。
- 8 槽第 1 變體以外的外觀（其餘 4 變體/槽）尚未產出。
- 實機手感類事項依約往後，本輪全為腳本/無頭驗證。
