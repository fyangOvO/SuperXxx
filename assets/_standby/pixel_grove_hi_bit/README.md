# pixel-grove Hi-Bit 後續主題素材包

- 來源：<https://github.com/goemon-labs/pixel-grove>（CC0 1.0 Universal，可商用、免署名）
- 風格：`hi`（Hi-Bit，正面 3/4 視角、細膩階調），共 50 張，160–174px 透明畫布
- 狀態：**備用（不接入 1.0 森林）**。`assets/_standby/.gdignore` 使 Godot 跳過本目錄，不匯入、不增加執行開銷。
- 預覽：`hi_bit_sheet.png`；逐件索引與主題對應：`catalog.json`

## 與現行美術的邊界
`design/theme-roadmap.md` 要求各主題共用「高精度像素美術語言」：等角斜角、角色 8 向讀圖、一致像素密度與輪廓處理。Hi-Bit 原圖是正面 3/4 視角、單幀、像素密度偏細，因此**不可直接丟進森林 1.0 的 `assets/` 或與現有等角素材混排**。

## 啟用流程（逐主題）
1. 由 `catalog.json` 的 `theme_fit` 篩出該主題可用件（1.1 街道 22 件、4.0 魔法 22 件、3.0 玄幻 21 件、2.0 古代 20 件、6.0 魔界 17 件、8.0 混亂界 12 件、5.0 科技 10 件、1.2 公司 7 件、7.0 神界 3 件）。
2. 先定該主題的鏡頭視角：若維持等角，Hi-Bit 宜作 **UI 圖標／肖像／商店卡面** 或改繪為等角；若該主題採用正面／横版鏡頭，才可直接取用角色與建築。
3. 調色至主題色盤：可沿用 `.tmp_eval/pixel_grove/recolor_lib.py`（通道分級 → 近黑映射至該主題墨色 → 亮度歸一 → MEDIANCUT 限色 → 二值 alpha），需替換目標色並按 `design/art-direction.md` 複核。
4. 統一畫布／錨點／像素密度，單件小樣進場景對比後再批量，禁止整包一次接入。
5. 啟用後把檔案複出 `_standby/` 至對應主題目錄，並在 `assets/terrain/manifest.json` 或主題 `asset_manifest` 記明來源與 CC0 授權。

## 重跑導出
```
cd .tmp_eval/pixel_grove
node runner.js          # 由 collection/{batch}-hi.js 導出 out/hi/*.png（50 張）
python build_hi_pack.py # 複製到本目錄並生成 catalog.json / hi_bit_sheet.png
```
