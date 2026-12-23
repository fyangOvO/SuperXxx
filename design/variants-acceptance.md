# v2–v5 裝扮變體驗收（gear_batch_variants：27 代碼 × 6 動作 × 8 向 = 1296 張）

日期：2026-12-22 · 交付：`C:\Users\11265\Doubao\chats\2026-12-16\new-chat-0\art_delivery\gear_batch_variants`

## 1. 範圍

8 槽 × 第 2–5 變體 × 6 動作 × 8 方向 = 1296 張實體覆蓋層，覆蓋 32 個 (槽,變體) × 48 = 1536 邏輯張。
27 個唯一變體代碼：因 leg v5、shin v4/v5、foot v5、cape v5 與同槽較前變體共用裝備基底（腿甲/脛甲/戰靴/長袍），合併為單一檔案。
至此 8 槽 × 5 基底 × 6 動作 × 8 向 = 1920 邏輯張全部到齊（v1 既有 384 + 本包 1536）。

## 2. 獨立復測（不採信生成方 QA）

工具 `tools/verify_variants.py`，原始數據 `design/variants_verify.json`：

- **1296/1296 PASS**，0 失敗；上色像素合計 **48,643,281**（與生成方 README 完全一致）。
- 色板從 48 張底表 PNG 實提 64 色；覆蓋層用色全在內；alpha 二值；尺寸 4096×576 RGBA；y∈[60,518]；覆蓋率 <20%（最大 8.60%）。
- 3×3 美術格 0 破碎；manifest 各欄（sha1_12/painted_px/px_per_frame/colours_used/n_colours/variants/base_indices）逐張核對一致；磁碟 1296 檔與 manifest 1:1，無多餘無缺失。
- 空幀口徑獨立重建：先從 v1 384 張實算各 (槽,動作,方向) 空幀集合（31 幀分佈 18 張），再要求變體空幀為其子集——實測 96 幀全部落在 v1 集合內，無額外空幀。
- 共用別名：leg/legplate、shin/greave、foot/warboot、cape/longrobe 的 `variants_sharing_one_file` 宣告與 vtable 的 sheet_code 映射一致。

  > 復測中修正 2 處**腳本**口徑錯（非素材問題）：① base_indices 是基底索引 0..4 而非 variant 鍵 2..5；② 別名比較 int vs str。

## 3. 視覺抽檢

2× 合成預覽抽 head_crown_walk_S、cape_longrobe_walk_S：王冠隨 8 幀頭部穩定、長袍灰梯形披掛清晰，與 v1 畫風一致。生成方 README §7 記錄的已知限制（兜帽側背偏「露馬尾」、頭盔 S attack F1 只覆蓋小鋼帽、窄身幀項鍊僅 162px）屬現狀收錄，未掩飾。

## 4. 入庫

`assets/sprites/gear_{slot}_{code}_{action}_{DIR}.png` × 1296 + 1296 個 `.import`；與 v1 `hero_gear_*_0118.png`、武器層 `gear_weapon_*` 同目錄。

## 5. 引擎接入

- `scripts/hero.gd`：新增 `GEAR_VARIANT_CODES`（8 槽 × 5 基底代碼表，與 `equipment.gd` BASES / manifest vtable 一致）。
- `_refresh_gear_overlays()`：`grade` 夾到 0..4 作基底索引——0 → v1 `hero_gear_*_0118.png`；1..4 → `gear_{slot}_{code}_{action}_{DIR}.png`；快取 key 帶入基底索引；缺表回退不顯示。
- `_load_weapon_variant()` 增加 `_gear_cache.clear()`——`equip()`/`replace_item()` 換裝後會重選變體貼圖（grade 改變生效）。
- 共用別名槽（leg v5 / shin v4,v5 / foot v5 / cape v5）代碼表直接重複代碼指向同一檔案。幀同步、z=5、6 動作生效邏輯不變。

## 6. 引擎驗證

| 項 | 結果 |
|---|---|
| 變體探針 `gear_variants_probe` | **13/13 PASS**：5 基底 × 8 槽 × 6 動作 × 8 向 = 1920 邏輯路徑全有效、共用別名同檔、換裝 grade 重選、attack_wave 武器分叉、48 武器層路徑、幀同步 |
| 裝扮補齊 / 裝扮回歸探針 | 64/64、75/75 PASS（loadout grade 改 0 對齊 v1 路徑後） |
| 武器層 / 劍氣 / 塔箭 / 元素 | 1213 OK/0 FAIL、15/15、13/13、59/59 |
| 戰鬥閉環 | 27 PASS / 2 FAIL / 2 SKIP——兩項 FAIL 仍是既有 I/K 面板時序問題，與本輪無關 |
| 編輯器編譯 / 主場景冒煙 | 0 SCRIPT ERROR（僅退出時無害資源佔用警告） |
