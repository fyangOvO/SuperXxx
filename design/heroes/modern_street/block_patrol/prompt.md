# H1 街區巡防員／霓虹盾衛（Block Patrol）— 概念設定提示詞

- 版本：1.1 現代·街道
- 工具：ImageGen（Hy Image 3.5，2K，1:1），2026-12-24
- 產出：`H1_block_patrol.png`（2048×2048 RGB，概念設定，**不進 `assets/sprites/`**）
- 用途：作為 PixelLab `mode="pro"` + `concept_image_url` 的造型錨點，轉譯為 128×128、8 向全原畫高精度像素畫。

## 提示詞（原文）

```text
Full-body character design reference sheet for a dark-fantasy isometric 2D tower-defense survival game, one standalone human hero: 'Block Patrol / Neon Shield', a city district patrol officer. Dark navy-blue tactical jacket with reflective amber warning stripes, shoulder beacon lamp, half-face riot helmet with cold cyan visor, heavy rectangular riot shield in left hand, electrified baton in right hand, worn utility belt, sturdy boots, short practical hair, calm determined stance. Three-quarter front view facing the viewer, neutral standing pose, clear readable silhouette, crisp discrete color blocks, cool top-left 315-degree key light, selective deep blue-grey outlines, palette of midnight blue-grey #17212B, slate blue #34434B, muted teal #4D8280, ice cyan #A5D7D8 with small warning amber #E0A458 accents, subtle crystal-blue glow along shield rim. Flat dark slate background, no text, no watermark, no checkerboard, no multiple characters, no UI, no weapons floating separately, high detail concept art, centered full figure with headroom and footroom.
```

## 目視評審（2026-12-24）

- PASS：單人全身、3/4 正面中立站姿、剪影清楚（盾＋警棍左右不對稱）、深藍灰／冷青主色＋警示琥珀局部焦點、左上冷光、無文字／水印／棋盤／UI。
- 與 `art-direction.md` 街道色票一致（深藍灰、冷青、警示琥珀）。
- 轉譯約束：盾牌冷青發光改為**離散像素色帶**，禁止柔光／平滑漸層；琥珀反光條縮為 1–2px 像素簇；眼睛須補 6 層；8 向全原畫禁鏡像。

## 負面驗證（为何不直接縮小入庫）

`_pixel_preview_128.png` / `_pixel_preview_512.png` 為本地 LANCZOS 縮圖＋48 色量化的快速可讀性檢查：剪影仍可辨，但深色背景殘留、像素簇混濁、抗鋸齒碎片多，**不符合高精度像素規範，僅作比例／剪影參考，不入 `assets/`**。正式 8 向原畫須由 PixelLab / retrodiffusion 生成並按 [theme-hero-asset-plan.md](../../theme-hero-asset-plan.md) §四 QA 驗收。
