# 主線英雄像素樣板：Iso8 × 128

## 已確認的製作設定

- 視角：2:1 等角斜角，8 向。
- 精細度：128×128 英雄級高精度像素。
- 母版：沿用專案現有主線女劍士設計。
- 使用目的：先驗收角色設計，再驗收 SE 方向走路；完整角色表只作動作/造型參考，正式遊戲角色仍拆回共用 `HeroRig` 部件。

## 第一步：生成角色設計稿 `ref1`

在 Nano Banana 3 將以下本機圖檔作為 Image 1：

`D:\超級混亂\pixel_chars\hero_swordswoman\upload\1_character.jpg`

設定 1:1、1K，貼上提示詞：

```text
Redesign the exact existing swordswoman in Image 1 as one original, high-detail pixel RPG character reference. Preserve her recognizable identity: young female swordswoman, dark navy hair with a high bun and short bangs, calm expressive face, and a short sword. Reimagine her modern teal jacket as practical dark-forest adventurer gear: layered deep teal and charcoal cloth/leather, muted moss accents, a few antique-gold fasteners, and a restrained icy-blue crystal detail on the sword. Keep the outfit readable and suitable for a modern-fantasy forest campaign.

CAMERA & PROPORTIONS: 2:1 isometric, three-quarter front-right facing Southeast (SE); heroic_128 proportions, about 3.7 heads tall, designed on a 128x128 virtual pixel canvas. One complete standing character, centered, neutral ready pose, full body and sword visible.

PIXEL CRAFT: high-precision true pixel art, crisp square pixel clusters, consistent cluster scale, selective closed deep navy outline, controlled 4-tone shading per material, cool upper-left key light. Dark navy/blue-gray, muted teal, moss green, antique gold and restrained crystal ice-blue palette. Keep a clear silhouette at normal game scale.

BACKGROUND: perfectly flat solid #FF00FF magenta for clean extraction. No floor shadow, no glow outside the character, no scenery, no extra props, no text, no labels, no watermark, no logo. Zero anti-aliasing, blur, smooth gradients, 3D rendering, or painterly strokes. Output one character design only; do not make a sprite sheet or multiple directions.
```

將結果另存為：

`D:\超級混亂\pixel_chars\hero_swordswoman_hq_iso8\raw\ref1.png`

先把 `ref1.png` 傳回來確認角色輪廓、服裝和色票；確認前不要批次生走路影格。

## 第二步：SE 走路 Pilot（確認 `ref1` 後）

以已確認的 `ref1.png` 當 Image 1。分兩次生成，均設定 16:9、2K：

- Image 2：`D:\超級混亂\.agents\skills\nb3-pixel-character-craft\mannequins\heroic_128\iso8\cards\ref2_walk_SE_h0.png`
- Image 2：`D:\超級混亂\.agents\skills\nb3-pixel-character-craft\mannequins\heroic_128\iso8\cards\ref2_walk_SE_h1.png`

以 `nb3-pixel-character-craft` 的 Template B（h0）產生前 4 幀；檢視通過後，用 Template C（h1）和 h0 結果產生後 4 幀。兩次結果都存成 PNG 或最高品質 JPG：

- `D:\超級混亂\pixel_chars\hero_swordswoman_hq_iso8\raw\walk_SE_h0.png`
- `D:\超級混亂\pixel_chars\hero_swordswoman_hq_iso8\raw\walk_SE_h1.png`

`ref1` 與 SE 走路 Pilot 都確認後，再擴展 `S/E/NE/N` 原畫方向，並鏡像 `SW/W/NW`；整套最終拆成 HeroRig 身體/裝備部件並補齊 `NE/SE` 錨點。
