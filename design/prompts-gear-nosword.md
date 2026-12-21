# 英雄 gear 覆蓋層 / 無劍底板 · 完整提示詞（可直接複製）

- 日期：2026-12-18
- 來源：`design/spec-card-hero-gear-overlay-prompt.md`（`tools/gen_hero_gear_prompt.py` 自動拼裝，改規格卡後重跑即可同步）
- 適用：`hero_swordswoman_8dir_walk_2K_64colors`（512×576/幀、64 色、基線 y=518、8 向禁鏡像）
- 本批槽位：nosword

## 用法

1. 工具掛**本體表同幀**作底圖：`design/reference/hero_8dir_walk/hero_walk_<DIR>.png`（或對應動作表）；覆蓋層重繪幅度低，只改裝備不改本體。
2. 中文：整段複製「① 中文正向」＋「② 中文反向」；英文：整段複製「③ English positive」＋「④ English negative」。
3. 一次只出 1 槽 × 1 動作 × 1 方向；產出後跑量化再接入。
4. ⛔ 標「待底圖」的 attack_wave 組不可產圖——須先有劍氣 body 表 `hero_attack_wave_<DIR>.png`。

```bash
python tools/review_hero_8dir_batch.py   # 或 review_hero_actions.py <橫表> <manifest>
```

---

# W1 無劍底板（hero_<action>_nosword_<DIR>.png）

> 以含劍版同幀為底做 inpainting，只去劍；其餘逐像素不變。先於武器覆蓋層產出。

<a id="nosword-s-walk"></a>

## 1. 無劍底板 · S · walk

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

【動作·walk】11 fps 循環 8 幀：裝備隨走路相位擺動——頭部飾品微幅上下、披風/飄帶滯後半拍、護腕隨手臂前後、腿部裝備跟隨邁步；F0 與 F7 銜接一致，無跳位

【方向】正面朝向镜头（南向），全身正面
```

**② 中文反向（整段複製）**

```text
【W1 無劍底板 — 反向｜中】禁止整幀重畫、禁止改姿態/動作幅度、禁止改臉/髮髻/服裝/配色/機位、禁止改基線 y=518、禁止留下劍柄/護手/劍氣殘影/斷手、禁止補出第三隻手或多指、禁止半透明或棋盤格假透明、禁止文字水印背景粒子、禁止其餘部位有任何像素差異。

[W1 NO-SWORD BASE — negative | EN] no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

### English

**③ English positive (copy whole block)**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

[ACTION·walk] 11 fps loop, 8 frames: equipment follows the walk cycle — head accessories bob slightly, cape/ribbons lag half a beat, bracer follows arm swing, leg gear follows the stride; F0 and F7 connect seamlessly with no jump

[FACING] facing south, front view toward the viewer
```

**④ English negative (copy whole block)**

```text
[W1 NO-SWORD BASE — negative | EN]no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

---

<a id="nosword-s-idle"></a>

## 2. 無劍底板 · S · idle

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

【動作·idle】6 fps 循環 8 幀：裝備只有呼吸級微動（1–2px），質心不动；披風/飄帶末端 1px 餘擺；不得出現走路幅度

【方向】正面朝向镜头（南向），全身正面
```

**② 中文反向（整段複製）**

```text
【W1 無劍底板 — 反向｜中】禁止整幀重畫、禁止改姿態/動作幅度、禁止改臉/髮髻/服裝/配色/機位、禁止改基線 y=518、禁止留下劍柄/護手/劍氣殘影/斷手、禁止補出第三隻手或多指、禁止半透明或棋盤格假透明、禁止文字水印背景粒子、禁止其餘部位有任何像素差異。

[W1 NO-SWORD BASE — negative | EN] no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

### English

**③ English positive (copy whole block)**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

[ACTION·idle] 6 fps loop, 8 frames: equipment only breathing-level micro-motion (1–2 px), centroid fixed; 1 px residual sway at cape/ribbon tips; no walk-scale movement

[FACING] facing south, front view toward the viewer
```

**④ English negative (copy whole block)**

```text
[W1 NO-SWORD BASE — negative | EN]no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

---

<a id="nosword-s-attack"></a>

## 3. 無劍底板 · S · attack

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

【動作·attack】18 fps 單次 8 幀：後撤蓄力→舉劍→F4 前衝命中→收勢→F7 回 idle F0；護腕/護手貼持劍手不脫手不變形，披風在挥劍時向後甩；裝備不得擋住劍身

【方向】正面朝向镜头（南向），全身正面
```

**② 中文反向（整段複製）**

```text
【W1 無劍底板 — 反向｜中】禁止整幀重畫、禁止改姿態/動作幅度、禁止改臉/髮髻/服裝/配色/機位、禁止改基線 y=518、禁止留下劍柄/護手/劍氣殘影/斷手、禁止補出第三隻手或多指、禁止半透明或棋盤格假透明、禁止文字水印背景粒子、禁止其餘部位有任何像素差異。

[W1 NO-SWORD BASE — negative | EN] no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

### English

**③ English positive (copy whole block)**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

[ACTION·attack] 18 fps one-shot, 8 frames: wind-up → raise sword → F4 lunge impact → recover → F7 back to idle F0; bracer/glove sticks to the sword hand with no slip or deformation, cape sweeps back on the swing; equipment never blocks the blade

[FACING] facing south, front view toward the viewer
```

**④ English negative (copy whole block)**

```text
[W1 NO-SWORD BASE — negative | EN]no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

---

<a id="nosword-s-hurt"></a>

## 4. 無劍底板 · S · hurt

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

【動作·hurt】12 fps 單次 8 幀：後仰→最大後仰→回正→護胸起身→歸位；頭部飾品前甩、披風隨後仰滯後、護腕貼手腕；水平質心可位移但裝備不得脫離部位

【方向】正面朝向镜头（南向），全身正面
```

**② 中文反向（整段複製）**

```text
【W1 無劍底板 — 反向｜中】禁止整幀重畫、禁止改姿態/動作幅度、禁止改臉/髮髻/服裝/配色/機位、禁止改基線 y=518、禁止留下劍柄/護手/劍氣殘影/斷手、禁止補出第三隻手或多指、禁止半透明或棋盤格假透明、禁止文字水印背景粒子、禁止其餘部位有任何像素差異。

[W1 NO-SWORD BASE — negative | EN] no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

### English

**③ English positive (copy whole block)**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

[ACTION·hurt] 12 fps one-shot, 8 frames: recoil → max recoil → recover → guard-and-rise → settle; head accessories whip forward, cape lags on recoil, bracer stays on the wrist; horizontal centroid may shift but equipment never detaches

[FACING] facing south, front view toward the viewer
```

**④ English negative (copy whole block)**

```text
[W1 NO-SWORD BASE — negative | EN]no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

---

<a id="nosword-s-dead"></a>

## 5. 無劍底板 · S · dead

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

【動作·dead】10 fps 單次 8 幀：中招→跪倒→側倒→着地→躺平→F6=F7 保持；披風/飄帶鋪開貼地不穿地（最低 pixel ≤518）、頭飾不掉不漂浮、鞋底朝上時仍對位

【方向】正面朝向镜头（南向），全身正面
```

**② 中文反向（整段複製）**

```text
【W1 無劍底板 — 反向｜中】禁止整幀重畫、禁止改姿態/動作幅度、禁止改臉/髮髻/服裝/配色/機位、禁止改基線 y=518、禁止留下劍柄/護手/劍氣殘影/斷手、禁止補出第三隻手或多指、禁止半透明或棋盤格假透明、禁止文字水印背景粒子、禁止其餘部位有任何像素差異。

[W1 NO-SWORD BASE — negative | EN] no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

### English

**③ English positive (copy whole block)**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

[ACTION·dead] 10 fps one-shot, 8 frames: hit → kneel → fall sideways → impact → lie flat → F6=F7 hold; cape/ribbons spread on the ground without clipping (lowest pixel <=518), headgear stays on, shoes align even sole-up

[FACING] facing south, front view toward the viewer
```

**④ English negative (copy whole block)**

```text
[W1 NO-SWORD BASE — negative | EN]no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

---

<a id="nosword-s-attack_wave"></a>

## 6. 無劍底板 · S · attack_wave ⛔ 待底圖（劍氣 body 表未提供，禁止產圖）

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

【動作·attack_wave】18 fps 單次 8 幀：站樁水平推送、質心水平位移 ≤12px；F3 劍氣脫手視覺幀，氣刃只在 F3/F4；護腕貼手腕、披風向後小幅擺；**須以劍氣 body 表 hero_attack_wave_<DIR>.png 同幀為底圖**

【方向】正面朝向镜头（南向），全身正面
```

**② 中文反向（整段複製）**

```text
【W1 無劍底板 — 反向｜中】禁止整幀重畫、禁止改姿態/動作幅度、禁止改臉/髮髻/服裝/配色/機位、禁止改基線 y=518、禁止留下劍柄/護手/劍氣殘影/斷手、禁止補出第三隻手或多指、禁止半透明或棋盤格假透明、禁止文字水印背景粒子、禁止其餘部位有任何像素差異。

[W1 NO-SWORD BASE — negative | EN] no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

### English

**③ English positive (copy whole block)**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

[ACTION·attack_wave] 18 fps one-shot, 8 frames: grounded horizontal push, centroid shift <=12 px; F3 is the wave-release visual frame, blade-energy only on F3/F4; bracer stays on wrist, cape sways slightly back; **must use the wave body sheet hero_attack_wave_<DIR>.png as same-frame underlay**

[FACING] facing south, front view toward the viewer
```

**④ English negative (copy whole block)**

```text
[W1 NO-SWORD BASE — negative | EN]no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

---

<a id="nosword-se-walk"></a>

## 7. 無劍底板 · SE · walk

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

【動作·walk】11 fps 循環 8 幀：裝備隨走路相位擺動——頭部飾品微幅上下、披風/飄帶滯後半拍、護腕隨手臂前後、腿部裝備跟隨邁步；F0 與 F7 銜接一致，無跳位

【方向】斜向畫面右下的 3/4 前視（東南向）
```

**② 中文反向（整段複製）**

```text
【W1 無劍底板 — 反向｜中】禁止整幀重畫、禁止改姿態/動作幅度、禁止改臉/髮髻/服裝/配色/機位、禁止改基線 y=518、禁止留下劍柄/護手/劍氣殘影/斷手、禁止補出第三隻手或多指、禁止半透明或棋盤格假透明、禁止文字水印背景粒子、禁止其餘部位有任何像素差異。

[W1 NO-SWORD BASE — negative | EN] no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

### English

**③ English positive (copy whole block)**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

[ACTION·walk] 11 fps loop, 8 frames: equipment follows the walk cycle — head accessories bob slightly, cape/ribbons lag half a beat, bracer follows arm swing, leg gear follows the stride; F0 and F7 connect seamlessly with no jump

[FACING] three-quarter front view facing bottom-right (south-east)
```

**④ English negative (copy whole block)**

```text
[W1 NO-SWORD BASE — negative | EN]no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

---

<a id="nosword-se-idle"></a>

## 8. 無劍底板 · SE · idle

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

【動作·idle】6 fps 循環 8 幀：裝備只有呼吸級微動（1–2px），質心不动；披風/飄帶末端 1px 餘擺；不得出現走路幅度

【方向】斜向畫面右下的 3/4 前視（東南向）
```

**② 中文反向（整段複製）**

```text
【W1 無劍底板 — 反向｜中】禁止整幀重畫、禁止改姿態/動作幅度、禁止改臉/髮髻/服裝/配色/機位、禁止改基線 y=518、禁止留下劍柄/護手/劍氣殘影/斷手、禁止補出第三隻手或多指、禁止半透明或棋盤格假透明、禁止文字水印背景粒子、禁止其餘部位有任何像素差異。

[W1 NO-SWORD BASE — negative | EN] no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

### English

**③ English positive (copy whole block)**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

[ACTION·idle] 6 fps loop, 8 frames: equipment only breathing-level micro-motion (1–2 px), centroid fixed; 1 px residual sway at cape/ribbon tips; no walk-scale movement

[FACING] three-quarter front view facing bottom-right (south-east)
```

**④ English negative (copy whole block)**

```text
[W1 NO-SWORD BASE — negative | EN]no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

---

<a id="nosword-se-attack"></a>

## 9. 無劍底板 · SE · attack

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

【動作·attack】18 fps 單次 8 幀：後撤蓄力→舉劍→F4 前衝命中→收勢→F7 回 idle F0；護腕/護手貼持劍手不脫手不變形，披風在挥劍時向後甩；裝備不得擋住劍身

【方向】斜向畫面右下的 3/4 前視（東南向）
```

**② 中文反向（整段複製）**

```text
【W1 無劍底板 — 反向｜中】禁止整幀重畫、禁止改姿態/動作幅度、禁止改臉/髮髻/服裝/配色/機位、禁止改基線 y=518、禁止留下劍柄/護手/劍氣殘影/斷手、禁止補出第三隻手或多指、禁止半透明或棋盤格假透明、禁止文字水印背景粒子、禁止其餘部位有任何像素差異。

[W1 NO-SWORD BASE — negative | EN] no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

### English

**③ English positive (copy whole block)**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

[ACTION·attack] 18 fps one-shot, 8 frames: wind-up → raise sword → F4 lunge impact → recover → F7 back to idle F0; bracer/glove sticks to the sword hand with no slip or deformation, cape sweeps back on the swing; equipment never blocks the blade

[FACING] three-quarter front view facing bottom-right (south-east)
```

**④ English negative (copy whole block)**

```text
[W1 NO-SWORD BASE — negative | EN]no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

---

<a id="nosword-se-hurt"></a>

## 10. 無劍底板 · SE · hurt

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

【動作·hurt】12 fps 單次 8 幀：後仰→最大後仰→回正→護胸起身→歸位；頭部飾品前甩、披風隨後仰滯後、護腕貼手腕；水平質心可位移但裝備不得脫離部位

【方向】斜向畫面右下的 3/4 前視（東南向）
```

**② 中文反向（整段複製）**

```text
【W1 無劍底板 — 反向｜中】禁止整幀重畫、禁止改姿態/動作幅度、禁止改臉/髮髻/服裝/配色/機位、禁止改基線 y=518、禁止留下劍柄/護手/劍氣殘影/斷手、禁止補出第三隻手或多指、禁止半透明或棋盤格假透明、禁止文字水印背景粒子、禁止其餘部位有任何像素差異。

[W1 NO-SWORD BASE — negative | EN] no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

### English

**③ English positive (copy whole block)**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

[ACTION·hurt] 12 fps one-shot, 8 frames: recoil → max recoil → recover → guard-and-rise → settle; head accessories whip forward, cape lags on recoil, bracer stays on the wrist; horizontal centroid may shift but equipment never detaches

[FACING] three-quarter front view facing bottom-right (south-east)
```

**④ English negative (copy whole block)**

```text
[W1 NO-SWORD BASE — negative | EN]no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

---

<a id="nosword-se-dead"></a>

## 11. 無劍底板 · SE · dead

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

【動作·dead】10 fps 單次 8 幀：中招→跪倒→側倒→着地→躺平→F6=F7 保持；披風/飄帶鋪開貼地不穿地（最低 pixel ≤518）、頭飾不掉不漂浮、鞋底朝上時仍對位

【方向】斜向畫面右下的 3/4 前視（東南向）
```

**② 中文反向（整段複製）**

```text
【W1 無劍底板 — 反向｜中】禁止整幀重畫、禁止改姿態/動作幅度、禁止改臉/髮髻/服裝/配色/機位、禁止改基線 y=518、禁止留下劍柄/護手/劍氣殘影/斷手、禁止補出第三隻手或多指、禁止半透明或棋盤格假透明、禁止文字水印背景粒子、禁止其餘部位有任何像素差異。

[W1 NO-SWORD BASE — negative | EN] no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

### English

**③ English positive (copy whole block)**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

[ACTION·dead] 10 fps one-shot, 8 frames: hit → kneel → fall sideways → impact → lie flat → F6=F7 hold; cape/ribbons spread on the ground without clipping (lowest pixel <=518), headgear stays on, shoes align even sole-up

[FACING] three-quarter front view facing bottom-right (south-east)
```

**④ English negative (copy whole block)**

```text
[W1 NO-SWORD BASE — negative | EN]no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

---

<a id="nosword-se-attack_wave"></a>

## 12. 無劍底板 · SE · attack_wave ⛔ 待底圖（劍氣 body 表未提供，禁止產圖）

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

【動作·attack_wave】18 fps 單次 8 幀：站樁水平推送、質心水平位移 ≤12px；F3 劍氣脫手視覺幀，氣刃只在 F3/F4；護腕貼手腕、披風向後小幅擺；**須以劍氣 body 表 hero_attack_wave_<DIR>.png 同幀為底圖**

【方向】斜向畫面右下的 3/4 前視（東南向）
```

**② 中文反向（整段複製）**

```text
【W1 無劍底板 — 反向｜中】禁止整幀重畫、禁止改姿態/動作幅度、禁止改臉/髮髻/服裝/配色/機位、禁止改基線 y=518、禁止留下劍柄/護手/劍氣殘影/斷手、禁止補出第三隻手或多指、禁止半透明或棋盤格假透明、禁止文字水印背景粒子、禁止其餘部位有任何像素差異。

[W1 NO-SWORD BASE — negative | EN] no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

### English

**③ English positive (copy whole block)**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

[ACTION·attack_wave] 18 fps one-shot, 8 frames: grounded horizontal push, centroid shift <=12 px; F3 is the wave-release visual frame, blade-energy only on F3/F4; bracer stays on wrist, cape sways slightly back; **must use the wave body sheet hero_attack_wave_<DIR>.png as same-frame underlay**

[FACING] three-quarter front view facing bottom-right (south-east)
```

**④ English negative (copy whole block)**

```text
[W1 NO-SWORD BASE — negative | EN]no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

---

<a id="nosword-e-walk"></a>

## 13. 無劍底板 · E · walk

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

【動作·walk】11 fps 循環 8 幀：裝備隨走路相位擺動——頭部飾品微幅上下、披風/飄帶滯後半拍、護腕隨手臂前後、腿部裝備跟隨邁步；F0 與 F7 銜接一致，無跳位

【方向】畫面右側的正側面（朝右，東向）
```

**② 中文反向（整段複製）**

```text
【W1 無劍底板 — 反向｜中】禁止整幀重畫、禁止改姿態/動作幅度、禁止改臉/髮髻/服裝/配色/機位、禁止改基線 y=518、禁止留下劍柄/護手/劍氣殘影/斷手、禁止補出第三隻手或多指、禁止半透明或棋盤格假透明、禁止文字水印背景粒子、禁止其餘部位有任何像素差異。

[W1 NO-SWORD BASE — negative | EN] no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

### English

**③ English positive (copy whole block)**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

[ACTION·walk] 11 fps loop, 8 frames: equipment follows the walk cycle — head accessories bob slightly, cape/ribbons lag half a beat, bracer follows arm swing, leg gear follows the stride; F0 and F7 connect seamlessly with no jump

[FACING] right-side profile facing right (east)
```

**④ English negative (copy whole block)**

```text
[W1 NO-SWORD BASE — negative | EN]no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

---

<a id="nosword-e-idle"></a>

## 14. 無劍底板 · E · idle

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

【動作·idle】6 fps 循環 8 幀：裝備只有呼吸級微動（1–2px），質心不动；披風/飄帶末端 1px 餘擺；不得出現走路幅度

【方向】畫面右側的正側面（朝右，東向）
```

**② 中文反向（整段複製）**

```text
【W1 無劍底板 — 反向｜中】禁止整幀重畫、禁止改姿態/動作幅度、禁止改臉/髮髻/服裝/配色/機位、禁止改基線 y=518、禁止留下劍柄/護手/劍氣殘影/斷手、禁止補出第三隻手或多指、禁止半透明或棋盤格假透明、禁止文字水印背景粒子、禁止其餘部位有任何像素差異。

[W1 NO-SWORD BASE — negative | EN] no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

### English

**③ English positive (copy whole block)**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

[ACTION·idle] 6 fps loop, 8 frames: equipment only breathing-level micro-motion (1–2 px), centroid fixed; 1 px residual sway at cape/ribbon tips; no walk-scale movement

[FACING] right-side profile facing right (east)
```

**④ English negative (copy whole block)**

```text
[W1 NO-SWORD BASE — negative | EN]no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

---

<a id="nosword-e-attack"></a>

## 15. 無劍底板 · E · attack

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

【動作·attack】18 fps 單次 8 幀：後撤蓄力→舉劍→F4 前衝命中→收勢→F7 回 idle F0；護腕/護手貼持劍手不脫手不變形，披風在挥劍時向後甩；裝備不得擋住劍身

【方向】畫面右側的正側面（朝右，東向）
```

**② 中文反向（整段複製）**

```text
【W1 無劍底板 — 反向｜中】禁止整幀重畫、禁止改姿態/動作幅度、禁止改臉/髮髻/服裝/配色/機位、禁止改基線 y=518、禁止留下劍柄/護手/劍氣殘影/斷手、禁止補出第三隻手或多指、禁止半透明或棋盤格假透明、禁止文字水印背景粒子、禁止其餘部位有任何像素差異。

[W1 NO-SWORD BASE — negative | EN] no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

### English

**③ English positive (copy whole block)**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

[ACTION·attack] 18 fps one-shot, 8 frames: wind-up → raise sword → F4 lunge impact → recover → F7 back to idle F0; bracer/glove sticks to the sword hand with no slip or deformation, cape sweeps back on the swing; equipment never blocks the blade

[FACING] right-side profile facing right (east)
```

**④ English negative (copy whole block)**

```text
[W1 NO-SWORD BASE — negative | EN]no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

---

<a id="nosword-e-hurt"></a>

## 16. 無劍底板 · E · hurt

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

【動作·hurt】12 fps 單次 8 幀：後仰→最大後仰→回正→護胸起身→歸位；頭部飾品前甩、披風隨後仰滯後、護腕貼手腕；水平質心可位移但裝備不得脫離部位

【方向】畫面右側的正側面（朝右，東向）
```

**② 中文反向（整段複製）**

```text
【W1 無劍底板 — 反向｜中】禁止整幀重畫、禁止改姿態/動作幅度、禁止改臉/髮髻/服裝/配色/機位、禁止改基線 y=518、禁止留下劍柄/護手/劍氣殘影/斷手、禁止補出第三隻手或多指、禁止半透明或棋盤格假透明、禁止文字水印背景粒子、禁止其餘部位有任何像素差異。

[W1 NO-SWORD BASE — negative | EN] no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

### English

**③ English positive (copy whole block)**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

[ACTION·hurt] 12 fps one-shot, 8 frames: recoil → max recoil → recover → guard-and-rise → settle; head accessories whip forward, cape lags on recoil, bracer stays on the wrist; horizontal centroid may shift but equipment never detaches

[FACING] right-side profile facing right (east)
```

**④ English negative (copy whole block)**

```text
[W1 NO-SWORD BASE — negative | EN]no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

---

<a id="nosword-e-dead"></a>

## 17. 無劍底板 · E · dead

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

【動作·dead】10 fps 單次 8 幀：中招→跪倒→側倒→着地→躺平→F6=F7 保持；披風/飄帶鋪開貼地不穿地（最低 pixel ≤518）、頭飾不掉不漂浮、鞋底朝上時仍對位

【方向】畫面右側的正側面（朝右，東向）
```

**② 中文反向（整段複製）**

```text
【W1 無劍底板 — 反向｜中】禁止整幀重畫、禁止改姿態/動作幅度、禁止改臉/髮髻/服裝/配色/機位、禁止改基線 y=518、禁止留下劍柄/護手/劍氣殘影/斷手、禁止補出第三隻手或多指、禁止半透明或棋盤格假透明、禁止文字水印背景粒子、禁止其餘部位有任何像素差異。

[W1 NO-SWORD BASE — negative | EN] no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

### English

**③ English positive (copy whole block)**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

[ACTION·dead] 10 fps one-shot, 8 frames: hit → kneel → fall sideways → impact → lie flat → F6=F7 hold; cape/ribbons spread on the ground without clipping (lowest pixel <=518), headgear stays on, shoes align even sole-up

[FACING] right-side profile facing right (east)
```

**④ English negative (copy whole block)**

```text
[W1 NO-SWORD BASE — negative | EN]no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

---

<a id="nosword-e-attack_wave"></a>

## 18. 無劍底板 · E · attack_wave ⛔ 待底圖（劍氣 body 表未提供，禁止產圖）

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

【動作·attack_wave】18 fps 單次 8 幀：站樁水平推送、質心水平位移 ≤12px；F3 劍氣脫手視覺幀，氣刃只在 F3/F4；護腕貼手腕、披風向後小幅擺；**須以劍氣 body 表 hero_attack_wave_<DIR>.png 同幀為底圖**

【方向】畫面右側的正側面（朝右，東向）
```

**② 中文反向（整段複製）**

```text
【W1 無劍底板 — 反向｜中】禁止整幀重畫、禁止改姿態/動作幅度、禁止改臉/髮髻/服裝/配色/機位、禁止改基線 y=518、禁止留下劍柄/護手/劍氣殘影/斷手、禁止補出第三隻手或多指、禁止半透明或棋盤格假透明、禁止文字水印背景粒子、禁止其餘部位有任何像素差異。

[W1 NO-SWORD BASE — negative | EN] no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

### English

**③ English positive (copy whole block)**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

[ACTION·attack_wave] 18 fps one-shot, 8 frames: grounded horizontal push, centroid shift <=12 px; F3 is the wave-release visual frame, blade-energy only on F3/F4; bracer stays on wrist, cape sways slightly back; **must use the wave body sheet hero_attack_wave_<DIR>.png as same-frame underlay**

[FACING] right-side profile facing right (east)
```

**④ English negative (copy whole block)**

```text
[W1 NO-SWORD BASE — negative | EN]no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

---

<a id="nosword-ne-walk"></a>

## 19. 無劍底板 · NE · walk

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

【動作·walk】11 fps 循環 8 幀：裝備隨走路相位擺動——頭部飾品微幅上下、披風/飄帶滯後半拍、護腕隨手臂前後、腿部裝備跟隨邁步；F0 與 F7 銜接一致，無跳位

【方向】斜向畫面右上的 3/4 背面（東北向）
```

**② 中文反向（整段複製）**

```text
【W1 無劍底板 — 反向｜中】禁止整幀重畫、禁止改姿態/動作幅度、禁止改臉/髮髻/服裝/配色/機位、禁止改基線 y=518、禁止留下劍柄/護手/劍氣殘影/斷手、禁止補出第三隻手或多指、禁止半透明或棋盤格假透明、禁止文字水印背景粒子、禁止其餘部位有任何像素差異。

[W1 NO-SWORD BASE — negative | EN] no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

### English

**③ English positive (copy whole block)**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

[ACTION·walk] 11 fps loop, 8 frames: equipment follows the walk cycle — head accessories bob slightly, cape/ribbons lag half a beat, bracer follows arm swing, leg gear follows the stride; F0 and F7 connect seamlessly with no jump

[FACING] three-quarter back view facing upper-right (north-east)
```

**④ English negative (copy whole block)**

```text
[W1 NO-SWORD BASE — negative | EN]no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

---

<a id="nosword-ne-idle"></a>

## 20. 無劍底板 · NE · idle

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

【動作·idle】6 fps 循環 8 幀：裝備只有呼吸級微動（1–2px），質心不动；披風/飄帶末端 1px 餘擺；不得出現走路幅度

【方向】斜向畫面右上的 3/4 背面（東北向）
```

**② 中文反向（整段複製）**

```text
【W1 無劍底板 — 反向｜中】禁止整幀重畫、禁止改姿態/動作幅度、禁止改臉/髮髻/服裝/配色/機位、禁止改基線 y=518、禁止留下劍柄/護手/劍氣殘影/斷手、禁止補出第三隻手或多指、禁止半透明或棋盤格假透明、禁止文字水印背景粒子、禁止其餘部位有任何像素差異。

[W1 NO-SWORD BASE — negative | EN] no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

### English

**③ English positive (copy whole block)**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

[ACTION·idle] 6 fps loop, 8 frames: equipment only breathing-level micro-motion (1–2 px), centroid fixed; 1 px residual sway at cape/ribbon tips; no walk-scale movement

[FACING] three-quarter back view facing upper-right (north-east)
```

**④ English negative (copy whole block)**

```text
[W1 NO-SWORD BASE — negative | EN]no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

---

<a id="nosword-ne-attack"></a>

## 21. 無劍底板 · NE · attack

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

【動作·attack】18 fps 單次 8 幀：後撤蓄力→舉劍→F4 前衝命中→收勢→F7 回 idle F0；護腕/護手貼持劍手不脫手不變形，披風在挥劍時向後甩；裝備不得擋住劍身

【方向】斜向畫面右上的 3/4 背面（東北向）
```

**② 中文反向（整段複製）**

```text
【W1 無劍底板 — 反向｜中】禁止整幀重畫、禁止改姿態/動作幅度、禁止改臉/髮髻/服裝/配色/機位、禁止改基線 y=518、禁止留下劍柄/護手/劍氣殘影/斷手、禁止補出第三隻手或多指、禁止半透明或棋盤格假透明、禁止文字水印背景粒子、禁止其餘部位有任何像素差異。

[W1 NO-SWORD BASE — negative | EN] no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

### English

**③ English positive (copy whole block)**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

[ACTION·attack] 18 fps one-shot, 8 frames: wind-up → raise sword → F4 lunge impact → recover → F7 back to idle F0; bracer/glove sticks to the sword hand with no slip or deformation, cape sweeps back on the swing; equipment never blocks the blade

[FACING] three-quarter back view facing upper-right (north-east)
```

**④ English negative (copy whole block)**

```text
[W1 NO-SWORD BASE — negative | EN]no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

---

<a id="nosword-ne-hurt"></a>

## 22. 無劍底板 · NE · hurt

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

【動作·hurt】12 fps 單次 8 幀：後仰→最大後仰→回正→護胸起身→歸位；頭部飾品前甩、披風隨後仰滯後、護腕貼手腕；水平質心可位移但裝備不得脫離部位

【方向】斜向畫面右上的 3/4 背面（東北向）
```

**② 中文反向（整段複製）**

```text
【W1 無劍底板 — 反向｜中】禁止整幀重畫、禁止改姿態/動作幅度、禁止改臉/髮髻/服裝/配色/機位、禁止改基線 y=518、禁止留下劍柄/護手/劍氣殘影/斷手、禁止補出第三隻手或多指、禁止半透明或棋盤格假透明、禁止文字水印背景粒子、禁止其餘部位有任何像素差異。

[W1 NO-SWORD BASE — negative | EN] no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

### English

**③ English positive (copy whole block)**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

[ACTION·hurt] 12 fps one-shot, 8 frames: recoil → max recoil → recover → guard-and-rise → settle; head accessories whip forward, cape lags on recoil, bracer stays on the wrist; horizontal centroid may shift but equipment never detaches

[FACING] three-quarter back view facing upper-right (north-east)
```

**④ English negative (copy whole block)**

```text
[W1 NO-SWORD BASE — negative | EN]no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

---

<a id="nosword-ne-dead"></a>

## 23. 無劍底板 · NE · dead

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

【動作·dead】10 fps 單次 8 幀：中招→跪倒→側倒→着地→躺平→F6=F7 保持；披風/飄帶鋪開貼地不穿地（最低 pixel ≤518）、頭飾不掉不漂浮、鞋底朝上時仍對位

【方向】斜向畫面右上的 3/4 背面（東北向）
```

**② 中文反向（整段複製）**

```text
【W1 無劍底板 — 反向｜中】禁止整幀重畫、禁止改姿態/動作幅度、禁止改臉/髮髻/服裝/配色/機位、禁止改基線 y=518、禁止留下劍柄/護手/劍氣殘影/斷手、禁止補出第三隻手或多指、禁止半透明或棋盤格假透明、禁止文字水印背景粒子、禁止其餘部位有任何像素差異。

[W1 NO-SWORD BASE — negative | EN] no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

### English

**③ English positive (copy whole block)**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

[ACTION·dead] 10 fps one-shot, 8 frames: hit → kneel → fall sideways → impact → lie flat → F6=F7 hold; cape/ribbons spread on the ground without clipping (lowest pixel <=518), headgear stays on, shoes align even sole-up

[FACING] three-quarter back view facing upper-right (north-east)
```

**④ English negative (copy whole block)**

```text
[W1 NO-SWORD BASE — negative | EN]no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

---

<a id="nosword-ne-attack_wave"></a>

## 24. 無劍底板 · NE · attack_wave ⛔ 待底圖（劍氣 body 表未提供，禁止產圖）

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

【動作·attack_wave】18 fps 單次 8 幀：站樁水平推送、質心水平位移 ≤12px；F3 劍氣脫手視覺幀，氣刃只在 F3/F4；護腕貼手腕、披風向後小幅擺；**須以劍氣 body 表 hero_attack_wave_<DIR>.png 同幀為底圖**

【方向】斜向畫面右上的 3/4 背面（東北向）
```

**② 中文反向（整段複製）**

```text
【W1 無劍底板 — 反向｜中】禁止整幀重畫、禁止改姿態/動作幅度、禁止改臉/髮髻/服裝/配色/機位、禁止改基線 y=518、禁止留下劍柄/護手/劍氣殘影/斷手、禁止補出第三隻手或多指、禁止半透明或棋盤格假透明、禁止文字水印背景粒子、禁止其餘部位有任何像素差異。

[W1 NO-SWORD BASE — negative | EN] no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

### English

**③ English positive (copy whole block)**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

[ACTION·attack_wave] 18 fps one-shot, 8 frames: grounded horizontal push, centroid shift <=12 px; F3 is the wave-release visual frame, blade-energy only on F3/F4; bracer stays on wrist, cape sways slightly back; **must use the wave body sheet hero_attack_wave_<DIR>.png as same-frame underlay**

[FACING] three-quarter back view facing upper-right (north-east)
```

**④ English negative (copy whole block)**

```text
[W1 NO-SWORD BASE — negative | EN]no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

---

<a id="nosword-n-walk"></a>

## 25. 無劍底板 · N · walk

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

【動作·walk】11 fps 循環 8 幀：裝備隨走路相位擺動——頭部飾品微幅上下、披風/飄帶滯後半拍、護腕隨手臂前後、腿部裝備跟隨邁步；F0 與 F7 銜接一致，無跳位

【方向】正背面，背對鏡頭（北向）
```

**② 中文反向（整段複製）**

```text
【W1 無劍底板 — 反向｜中】禁止整幀重畫、禁止改姿態/動作幅度、禁止改臉/髮髻/服裝/配色/機位、禁止改基線 y=518、禁止留下劍柄/護手/劍氣殘影/斷手、禁止補出第三隻手或多指、禁止半透明或棋盤格假透明、禁止文字水印背景粒子、禁止其餘部位有任何像素差異。

[W1 NO-SWORD BASE — negative | EN] no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

### English

**③ English positive (copy whole block)**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

[ACTION·walk] 11 fps loop, 8 frames: equipment follows the walk cycle — head accessories bob slightly, cape/ribbons lag half a beat, bracer follows arm swing, leg gear follows the stride; F0 and F7 connect seamlessly with no jump

[FACING] back view facing away from the viewer (north)
```

**④ English negative (copy whole block)**

```text
[W1 NO-SWORD BASE — negative | EN]no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

---

<a id="nosword-n-idle"></a>

## 26. 無劍底板 · N · idle

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

【動作·idle】6 fps 循環 8 幀：裝備只有呼吸級微動（1–2px），質心不动；披風/飄帶末端 1px 餘擺；不得出現走路幅度

【方向】正背面，背對鏡頭（北向）
```

**② 中文反向（整段複製）**

```text
【W1 無劍底板 — 反向｜中】禁止整幀重畫、禁止改姿態/動作幅度、禁止改臉/髮髻/服裝/配色/機位、禁止改基線 y=518、禁止留下劍柄/護手/劍氣殘影/斷手、禁止補出第三隻手或多指、禁止半透明或棋盤格假透明、禁止文字水印背景粒子、禁止其餘部位有任何像素差異。

[W1 NO-SWORD BASE — negative | EN] no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

### English

**③ English positive (copy whole block)**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

[ACTION·idle] 6 fps loop, 8 frames: equipment only breathing-level micro-motion (1–2 px), centroid fixed; 1 px residual sway at cape/ribbon tips; no walk-scale movement

[FACING] back view facing away from the viewer (north)
```

**④ English negative (copy whole block)**

```text
[W1 NO-SWORD BASE — negative | EN]no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

---

<a id="nosword-n-attack"></a>

## 27. 無劍底板 · N · attack

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

【動作·attack】18 fps 單次 8 幀：後撤蓄力→舉劍→F4 前衝命中→收勢→F7 回 idle F0；護腕/護手貼持劍手不脫手不變形，披風在挥劍時向後甩；裝備不得擋住劍身

【方向】正背面，背對鏡頭（北向）
```

**② 中文反向（整段複製）**

```text
【W1 無劍底板 — 反向｜中】禁止整幀重畫、禁止改姿態/動作幅度、禁止改臉/髮髻/服裝/配色/機位、禁止改基線 y=518、禁止留下劍柄/護手/劍氣殘影/斷手、禁止補出第三隻手或多指、禁止半透明或棋盤格假透明、禁止文字水印背景粒子、禁止其餘部位有任何像素差異。

[W1 NO-SWORD BASE — negative | EN] no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

### English

**③ English positive (copy whole block)**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

[ACTION·attack] 18 fps one-shot, 8 frames: wind-up → raise sword → F4 lunge impact → recover → F7 back to idle F0; bracer/glove sticks to the sword hand with no slip or deformation, cape sweeps back on the swing; equipment never blocks the blade

[FACING] back view facing away from the viewer (north)
```

**④ English negative (copy whole block)**

```text
[W1 NO-SWORD BASE — negative | EN]no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

---

<a id="nosword-n-hurt"></a>

## 28. 無劍底板 · N · hurt

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

【動作·hurt】12 fps 單次 8 幀：後仰→最大後仰→回正→護胸起身→歸位；頭部飾品前甩、披風隨後仰滯後、護腕貼手腕；水平質心可位移但裝備不得脫離部位

【方向】正背面，背對鏡頭（北向）
```

**② 中文反向（整段複製）**

```text
【W1 無劍底板 — 反向｜中】禁止整幀重畫、禁止改姿態/動作幅度、禁止改臉/髮髻/服裝/配色/機位、禁止改基線 y=518、禁止留下劍柄/護手/劍氣殘影/斷手、禁止補出第三隻手或多指、禁止半透明或棋盤格假透明、禁止文字水印背景粒子、禁止其餘部位有任何像素差異。

[W1 NO-SWORD BASE — negative | EN] no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

### English

**③ English positive (copy whole block)**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

[ACTION·hurt] 12 fps one-shot, 8 frames: recoil → max recoil → recover → guard-and-rise → settle; head accessories whip forward, cape lags on recoil, bracer stays on the wrist; horizontal centroid may shift but equipment never detaches

[FACING] back view facing away from the viewer (north)
```

**④ English negative (copy whole block)**

```text
[W1 NO-SWORD BASE — negative | EN]no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

---

<a id="nosword-n-dead"></a>

## 29. 無劍底板 · N · dead

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

【動作·dead】10 fps 單次 8 幀：中招→跪倒→側倒→着地→躺平→F6=F7 保持；披風/飄帶鋪開貼地不穿地（最低 pixel ≤518）、頭飾不掉不漂浮、鞋底朝上時仍對位

【方向】正背面，背對鏡頭（北向）
```

**② 中文反向（整段複製）**

```text
【W1 無劍底板 — 反向｜中】禁止整幀重畫、禁止改姿態/動作幅度、禁止改臉/髮髻/服裝/配色/機位、禁止改基線 y=518、禁止留下劍柄/護手/劍氣殘影/斷手、禁止補出第三隻手或多指、禁止半透明或棋盤格假透明、禁止文字水印背景粒子、禁止其餘部位有任何像素差異。

[W1 NO-SWORD BASE — negative | EN] no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

### English

**③ English positive (copy whole block)**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

[ACTION·dead] 10 fps one-shot, 8 frames: hit → kneel → fall sideways → impact → lie flat → F6=F7 hold; cape/ribbons spread on the ground without clipping (lowest pixel <=518), headgear stays on, shoes align even sole-up

[FACING] back view facing away from the viewer (north)
```

**④ English negative (copy whole block)**

```text
[W1 NO-SWORD BASE — negative | EN]no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

---

<a id="nosword-n-attack_wave"></a>

## 30. 無劍底板 · N · attack_wave ⛔ 待底圖（劍氣 body 表未提供，禁止產圖）

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

【動作·attack_wave】18 fps 單次 8 幀：站樁水平推送、質心水平位移 ≤12px；F3 劍氣脫手視覺幀，氣刃只在 F3/F4；護腕貼手腕、披風向後小幅擺；**須以劍氣 body 表 hero_attack_wave_<DIR>.png 同幀為底圖**

【方向】正背面，背對鏡頭（北向）
```

**② 中文反向（整段複製）**

```text
【W1 無劍底板 — 反向｜中】禁止整幀重畫、禁止改姿態/動作幅度、禁止改臉/髮髻/服裝/配色/機位、禁止改基線 y=518、禁止留下劍柄/護手/劍氣殘影/斷手、禁止補出第三隻手或多指、禁止半透明或棋盤格假透明、禁止文字水印背景粒子、禁止其餘部位有任何像素差異。

[W1 NO-SWORD BASE — negative | EN] no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

### English

**③ English positive (copy whole block)**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

[ACTION·attack_wave] 18 fps one-shot, 8 frames: grounded horizontal push, centroid shift <=12 px; F3 is the wave-release visual frame, blade-energy only on F3/F4; bracer stays on wrist, cape sways slightly back; **must use the wave body sheet hero_attack_wave_<DIR>.png as same-frame underlay**

[FACING] back view facing away from the viewer (north)
```

**④ English negative (copy whole block)**

```text
[W1 NO-SWORD BASE — negative | EN]no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

---

<a id="nosword-nw-walk"></a>

## 31. 無劍底板 · NW · walk

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

【動作·walk】11 fps 循環 8 幀：裝備隨走路相位擺動——頭部飾品微幅上下、披風/飄帶滯後半拍、護腕隨手臂前後、腿部裝備跟隨邁步；F0 與 F7 銜接一致，無跳位

【方向】斜向畫面左上的 3/4 背面（西北向）
```

**② 中文反向（整段複製）**

```text
【W1 無劍底板 — 反向｜中】禁止整幀重畫、禁止改姿態/動作幅度、禁止改臉/髮髻/服裝/配色/機位、禁止改基線 y=518、禁止留下劍柄/護手/劍氣殘影/斷手、禁止補出第三隻手或多指、禁止半透明或棋盤格假透明、禁止文字水印背景粒子、禁止其餘部位有任何像素差異。

[W1 NO-SWORD BASE — negative | EN] no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

### English

**③ English positive (copy whole block)**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

[ACTION·walk] 11 fps loop, 8 frames: equipment follows the walk cycle — head accessories bob slightly, cape/ribbons lag half a beat, bracer follows arm swing, leg gear follows the stride; F0 and F7 connect seamlessly with no jump

[FACING] three-quarter back view facing upper-left (north-west)
```

**④ English negative (copy whole block)**

```text
[W1 NO-SWORD BASE — negative | EN]no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

---

<a id="nosword-nw-idle"></a>

## 32. 無劍底板 · NW · idle

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

【動作·idle】6 fps 循環 8 幀：裝備只有呼吸級微動（1–2px），質心不动；披風/飄帶末端 1px 餘擺；不得出現走路幅度

【方向】斜向畫面左上的 3/4 背面（西北向）
```

**② 中文反向（整段複製）**

```text
【W1 無劍底板 — 反向｜中】禁止整幀重畫、禁止改姿態/動作幅度、禁止改臉/髮髻/服裝/配色/機位、禁止改基線 y=518、禁止留下劍柄/護手/劍氣殘影/斷手、禁止補出第三隻手或多指、禁止半透明或棋盤格假透明、禁止文字水印背景粒子、禁止其餘部位有任何像素差異。

[W1 NO-SWORD BASE — negative | EN] no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

### English

**③ English positive (copy whole block)**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

[ACTION·idle] 6 fps loop, 8 frames: equipment only breathing-level micro-motion (1–2 px), centroid fixed; 1 px residual sway at cape/ribbon tips; no walk-scale movement

[FACING] three-quarter back view facing upper-left (north-west)
```

**④ English negative (copy whole block)**

```text
[W1 NO-SWORD BASE — negative | EN]no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

---

<a id="nosword-nw-attack"></a>

## 33. 無劍底板 · NW · attack

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

【動作·attack】18 fps 單次 8 幀：後撤蓄力→舉劍→F4 前衝命中→收勢→F7 回 idle F0；護腕/護手貼持劍手不脫手不變形，披風在挥劍時向後甩；裝備不得擋住劍身

【方向】斜向畫面左上的 3/4 背面（西北向）
```

**② 中文反向（整段複製）**

```text
【W1 無劍底板 — 反向｜中】禁止整幀重畫、禁止改姿態/動作幅度、禁止改臉/髮髻/服裝/配色/機位、禁止改基線 y=518、禁止留下劍柄/護手/劍氣殘影/斷手、禁止補出第三隻手或多指、禁止半透明或棋盤格假透明、禁止文字水印背景粒子、禁止其餘部位有任何像素差異。

[W1 NO-SWORD BASE — negative | EN] no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

### English

**③ English positive (copy whole block)**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

[ACTION·attack] 18 fps one-shot, 8 frames: wind-up → raise sword → F4 lunge impact → recover → F7 back to idle F0; bracer/glove sticks to the sword hand with no slip or deformation, cape sweeps back on the swing; equipment never blocks the blade

[FACING] three-quarter back view facing upper-left (north-west)
```

**④ English negative (copy whole block)**

```text
[W1 NO-SWORD BASE — negative | EN]no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

---

<a id="nosword-nw-hurt"></a>

## 34. 無劍底板 · NW · hurt

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

【動作·hurt】12 fps 單次 8 幀：後仰→最大後仰→回正→護胸起身→歸位；頭部飾品前甩、披風隨後仰滯後、護腕貼手腕；水平質心可位移但裝備不得脫離部位

【方向】斜向畫面左上的 3/4 背面（西北向）
```

**② 中文反向（整段複製）**

```text
【W1 無劍底板 — 反向｜中】禁止整幀重畫、禁止改姿態/動作幅度、禁止改臉/髮髻/服裝/配色/機位、禁止改基線 y=518、禁止留下劍柄/護手/劍氣殘影/斷手、禁止補出第三隻手或多指、禁止半透明或棋盤格假透明、禁止文字水印背景粒子、禁止其餘部位有任何像素差異。

[W1 NO-SWORD BASE — negative | EN] no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

### English

**③ English positive (copy whole block)**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

[ACTION·hurt] 12 fps one-shot, 8 frames: recoil → max recoil → recover → guard-and-rise → settle; head accessories whip forward, cape lags on recoil, bracer stays on the wrist; horizontal centroid may shift but equipment never detaches

[FACING] three-quarter back view facing upper-left (north-west)
```

**④ English negative (copy whole block)**

```text
[W1 NO-SWORD BASE — negative | EN]no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

---

<a id="nosword-nw-dead"></a>

## 35. 無劍底板 · NW · dead

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

【動作·dead】10 fps 單次 8 幀：中招→跪倒→側倒→着地→躺平→F6=F7 保持；披風/飄帶鋪開貼地不穿地（最低 pixel ≤518）、頭飾不掉不漂浮、鞋底朝上時仍對位

【方向】斜向畫面左上的 3/4 背面（西北向）
```

**② 中文反向（整段複製）**

```text
【W1 無劍底板 — 反向｜中】禁止整幀重畫、禁止改姿態/動作幅度、禁止改臉/髮髻/服裝/配色/機位、禁止改基線 y=518、禁止留下劍柄/護手/劍氣殘影/斷手、禁止補出第三隻手或多指、禁止半透明或棋盤格假透明、禁止文字水印背景粒子、禁止其餘部位有任何像素差異。

[W1 NO-SWORD BASE — negative | EN] no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

### English

**③ English positive (copy whole block)**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

[ACTION·dead] 10 fps one-shot, 8 frames: hit → kneel → fall sideways → impact → lie flat → F6=F7 hold; cape/ribbons spread on the ground without clipping (lowest pixel <=518), headgear stays on, shoes align even sole-up

[FACING] three-quarter back view facing upper-left (north-west)
```

**④ English negative (copy whole block)**

```text
[W1 NO-SWORD BASE — negative | EN]no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

---

<a id="nosword-nw-attack_wave"></a>

## 36. 無劍底板 · NW · attack_wave ⛔ 待底圖（劍氣 body 表未提供，禁止產圖）

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

【動作·attack_wave】18 fps 單次 8 幀：站樁水平推送、質心水平位移 ≤12px；F3 劍氣脫手視覺幀，氣刃只在 F3/F4；護腕貼手腕、披風向後小幅擺；**須以劍氣 body 表 hero_attack_wave_<DIR>.png 同幀為底圖**

【方向】斜向畫面左上的 3/4 背面（西北向）
```

**② 中文反向（整段複製）**

```text
【W1 無劍底板 — 反向｜中】禁止整幀重畫、禁止改姿態/動作幅度、禁止改臉/髮髻/服裝/配色/機位、禁止改基線 y=518、禁止留下劍柄/護手/劍氣殘影/斷手、禁止補出第三隻手或多指、禁止半透明或棋盤格假透明、禁止文字水印背景粒子、禁止其餘部位有任何像素差異。

[W1 NO-SWORD BASE — negative | EN] no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

### English

**③ English positive (copy whole block)**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

[ACTION·attack_wave] 18 fps one-shot, 8 frames: grounded horizontal push, centroid shift <=12 px; F3 is the wave-release visual frame, blade-energy only on F3/F4; bracer stays on wrist, cape sways slightly back; **must use the wave body sheet hero_attack_wave_<DIR>.png as same-frame underlay**

[FACING] three-quarter back view facing upper-left (north-west)
```

**④ English negative (copy whole block)**

```text
[W1 NO-SWORD BASE — negative | EN]no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

---

<a id="nosword-w-walk"></a>

## 37. 無劍底板 · W · walk

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

【動作·walk】11 fps 循環 8 幀：裝備隨走路相位擺動——頭部飾品微幅上下、披風/飄帶滯後半拍、護腕隨手臂前後、腿部裝備跟隨邁步；F0 與 F7 銜接一致，無跳位

【方向】畫面左側的正側面（朝左，西向）
```

**② 中文反向（整段複製）**

```text
【W1 無劍底板 — 反向｜中】禁止整幀重畫、禁止改姿態/動作幅度、禁止改臉/髮髻/服裝/配色/機位、禁止改基線 y=518、禁止留下劍柄/護手/劍氣殘影/斷手、禁止補出第三隻手或多指、禁止半透明或棋盤格假透明、禁止文字水印背景粒子、禁止其餘部位有任何像素差異。

[W1 NO-SWORD BASE — negative | EN] no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

### English

**③ English positive (copy whole block)**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

[ACTION·walk] 11 fps loop, 8 frames: equipment follows the walk cycle — head accessories bob slightly, cape/ribbons lag half a beat, bracer follows arm swing, leg gear follows the stride; F0 and F7 connect seamlessly with no jump

[FACING] left-side profile facing left (west)
```

**④ English negative (copy whole block)**

```text
[W1 NO-SWORD BASE — negative | EN]no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

---

<a id="nosword-w-idle"></a>

## 38. 無劍底板 · W · idle

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

【動作·idle】6 fps 循環 8 幀：裝備只有呼吸級微動（1–2px），質心不动；披風/飄帶末端 1px 餘擺；不得出現走路幅度

【方向】畫面左側的正側面（朝左，西向）
```

**② 中文反向（整段複製）**

```text
【W1 無劍底板 — 反向｜中】禁止整幀重畫、禁止改姿態/動作幅度、禁止改臉/髮髻/服裝/配色/機位、禁止改基線 y=518、禁止留下劍柄/護手/劍氣殘影/斷手、禁止補出第三隻手或多指、禁止半透明或棋盤格假透明、禁止文字水印背景粒子、禁止其餘部位有任何像素差異。

[W1 NO-SWORD BASE — negative | EN] no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

### English

**③ English positive (copy whole block)**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

[ACTION·idle] 6 fps loop, 8 frames: equipment only breathing-level micro-motion (1–2 px), centroid fixed; 1 px residual sway at cape/ribbon tips; no walk-scale movement

[FACING] left-side profile facing left (west)
```

**④ English negative (copy whole block)**

```text
[W1 NO-SWORD BASE — negative | EN]no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

---

<a id="nosword-w-attack"></a>

## 39. 無劍底板 · W · attack

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

【動作·attack】18 fps 單次 8 幀：後撤蓄力→舉劍→F4 前衝命中→收勢→F7 回 idle F0；護腕/護手貼持劍手不脫手不變形，披風在挥劍時向後甩；裝備不得擋住劍身

【方向】畫面左側的正側面（朝左，西向）
```

**② 中文反向（整段複製）**

```text
【W1 無劍底板 — 反向｜中】禁止整幀重畫、禁止改姿態/動作幅度、禁止改臉/髮髻/服裝/配色/機位、禁止改基線 y=518、禁止留下劍柄/護手/劍氣殘影/斷手、禁止補出第三隻手或多指、禁止半透明或棋盤格假透明、禁止文字水印背景粒子、禁止其餘部位有任何像素差異。

[W1 NO-SWORD BASE — negative | EN] no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

### English

**③ English positive (copy whole block)**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

[ACTION·attack] 18 fps one-shot, 8 frames: wind-up → raise sword → F4 lunge impact → recover → F7 back to idle F0; bracer/glove sticks to the sword hand with no slip or deformation, cape sweeps back on the swing; equipment never blocks the blade

[FACING] left-side profile facing left (west)
```

**④ English negative (copy whole block)**

```text
[W1 NO-SWORD BASE — negative | EN]no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

---

<a id="nosword-w-hurt"></a>

## 40. 無劍底板 · W · hurt

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

【動作·hurt】12 fps 單次 8 幀：後仰→最大後仰→回正→護胸起身→歸位；頭部飾品前甩、披風隨後仰滯後、護腕貼手腕；水平質心可位移但裝備不得脫離部位

【方向】畫面左側的正側面（朝左，西向）
```

**② 中文反向（整段複製）**

```text
【W1 無劍底板 — 反向｜中】禁止整幀重畫、禁止改姿態/動作幅度、禁止改臉/髮髻/服裝/配色/機位、禁止改基線 y=518、禁止留下劍柄/護手/劍氣殘影/斷手、禁止補出第三隻手或多指、禁止半透明或棋盤格假透明、禁止文字水印背景粒子、禁止其餘部位有任何像素差異。

[W1 NO-SWORD BASE — negative | EN] no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

### English

**③ English positive (copy whole block)**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

[ACTION·hurt] 12 fps one-shot, 8 frames: recoil → max recoil → recover → guard-and-rise → settle; head accessories whip forward, cape lags on recoil, bracer stays on the wrist; horizontal centroid may shift but equipment never detaches

[FACING] left-side profile facing left (west)
```

**④ English negative (copy whole block)**

```text
[W1 NO-SWORD BASE — negative | EN]no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

---

<a id="nosword-w-dead"></a>

## 41. 無劍底板 · W · dead

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

【動作·dead】10 fps 單次 8 幀：中招→跪倒→側倒→着地→躺平→F6=F7 保持；披風/飄帶鋪開貼地不穿地（最低 pixel ≤518）、頭飾不掉不漂浮、鞋底朝上時仍對位

【方向】畫面左側的正側面（朝左，西向）
```

**② 中文反向（整段複製）**

```text
【W1 無劍底板 — 反向｜中】禁止整幀重畫、禁止改姿態/動作幅度、禁止改臉/髮髻/服裝/配色/機位、禁止改基線 y=518、禁止留下劍柄/護手/劍氣殘影/斷手、禁止補出第三隻手或多指、禁止半透明或棋盤格假透明、禁止文字水印背景粒子、禁止其餘部位有任何像素差異。

[W1 NO-SWORD BASE — negative | EN] no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

### English

**③ English positive (copy whole block)**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

[ACTION·dead] 10 fps one-shot, 8 frames: hit → kneel → fall sideways → impact → lie flat → F6=F7 hold; cape/ribbons spread on the ground without clipping (lowest pixel <=518), headgear stays on, shoes align even sole-up

[FACING] left-side profile facing left (west)
```

**④ English negative (copy whole block)**

```text
[W1 NO-SWORD BASE — negative | EN]no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

---

<a id="nosword-w-attack_wave"></a>

## 42. 無劍底板 · W · attack_wave ⛔ 待底圖（劍氣 body 表未提供，禁止產圖）

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

【動作·attack_wave】18 fps 單次 8 幀：站樁水平推送、質心水平位移 ≤12px；F3 劍氣脫手視覺幀，氣刃只在 F3/F4；護腕貼手腕、披風向後小幅擺；**須以劍氣 body 表 hero_attack_wave_<DIR>.png 同幀為底圖**

【方向】畫面左側的正側面（朝左，西向）
```

**② 中文反向（整段複製）**

```text
【W1 無劍底板 — 反向｜中】禁止整幀重畫、禁止改姿態/動作幅度、禁止改臉/髮髻/服裝/配色/機位、禁止改基線 y=518、禁止留下劍柄/護手/劍氣殘影/斷手、禁止補出第三隻手或多指、禁止半透明或棋盤格假透明、禁止文字水印背景粒子、禁止其餘部位有任何像素差異。

[W1 NO-SWORD BASE — negative | EN] no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

### English

**③ English positive (copy whole block)**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

[ACTION·attack_wave] 18 fps one-shot, 8 frames: grounded horizontal push, centroid shift <=12 px; F3 is the wave-release visual frame, blade-energy only on F3/F4; bracer stays on wrist, cape sways slightly back; **must use the wave body sheet hero_attack_wave_<DIR>.png as same-frame underlay**

[FACING] left-side profile facing left (west)
```

**④ English negative (copy whole block)**

```text
[W1 NO-SWORD BASE — negative | EN]no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

---

<a id="nosword-sw-walk"></a>

## 43. 無劍底板 · SW · walk

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

【動作·walk】11 fps 循環 8 幀：裝備隨走路相位擺動——頭部飾品微幅上下、披風/飄帶滯後半拍、護腕隨手臂前後、腿部裝備跟隨邁步；F0 與 F7 銜接一致，無跳位

【方向】斜向畫面左下的 3/4 前視（西南向）
```

**② 中文反向（整段複製）**

```text
【W1 無劍底板 — 反向｜中】禁止整幀重畫、禁止改姿態/動作幅度、禁止改臉/髮髻/服裝/配色/機位、禁止改基線 y=518、禁止留下劍柄/護手/劍氣殘影/斷手、禁止補出第三隻手或多指、禁止半透明或棋盤格假透明、禁止文字水印背景粒子、禁止其餘部位有任何像素差異。

[W1 NO-SWORD BASE — negative | EN] no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

### English

**③ English positive (copy whole block)**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

[ACTION·walk] 11 fps loop, 8 frames: equipment follows the walk cycle — head accessories bob slightly, cape/ribbons lag half a beat, bracer follows arm swing, leg gear follows the stride; F0 and F7 connect seamlessly with no jump

[FACING] three-quarter front view facing bottom-left (south-west)
```

**④ English negative (copy whole block)**

```text
[W1 NO-SWORD BASE — negative | EN]no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

---

<a id="nosword-sw-idle"></a>

## 44. 無劍底板 · SW · idle

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

【動作·idle】6 fps 循環 8 幀：裝備只有呼吸級微動（1–2px），質心不动；披風/飄帶末端 1px 餘擺；不得出現走路幅度

【方向】斜向畫面左下的 3/4 前視（西南向）
```

**② 中文反向（整段複製）**

```text
【W1 無劍底板 — 反向｜中】禁止整幀重畫、禁止改姿態/動作幅度、禁止改臉/髮髻/服裝/配色/機位、禁止改基線 y=518、禁止留下劍柄/護手/劍氣殘影/斷手、禁止補出第三隻手或多指、禁止半透明或棋盤格假透明、禁止文字水印背景粒子、禁止其餘部位有任何像素差異。

[W1 NO-SWORD BASE — negative | EN] no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

### English

**③ English positive (copy whole block)**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

[ACTION·idle] 6 fps loop, 8 frames: equipment only breathing-level micro-motion (1–2 px), centroid fixed; 1 px residual sway at cape/ribbon tips; no walk-scale movement

[FACING] three-quarter front view facing bottom-left (south-west)
```

**④ English negative (copy whole block)**

```text
[W1 NO-SWORD BASE — negative | EN]no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

---

<a id="nosword-sw-attack"></a>

## 45. 無劍底板 · SW · attack

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

【動作·attack】18 fps 單次 8 幀：後撤蓄力→舉劍→F4 前衝命中→收勢→F7 回 idle F0；護腕/護手貼持劍手不脫手不變形，披風在挥劍時向後甩；裝備不得擋住劍身

【方向】斜向畫面左下的 3/4 前視（西南向）
```

**② 中文反向（整段複製）**

```text
【W1 無劍底板 — 反向｜中】禁止整幀重畫、禁止改姿態/動作幅度、禁止改臉/髮髻/服裝/配色/機位、禁止改基線 y=518、禁止留下劍柄/護手/劍氣殘影/斷手、禁止補出第三隻手或多指、禁止半透明或棋盤格假透明、禁止文字水印背景粒子、禁止其餘部位有任何像素差異。

[W1 NO-SWORD BASE — negative | EN] no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

### English

**③ English positive (copy whole block)**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

[ACTION·attack] 18 fps one-shot, 8 frames: wind-up → raise sword → F4 lunge impact → recover → F7 back to idle F0; bracer/glove sticks to the sword hand with no slip or deformation, cape sweeps back on the swing; equipment never blocks the blade

[FACING] three-quarter front view facing bottom-left (south-west)
```

**④ English negative (copy whole block)**

```text
[W1 NO-SWORD BASE — negative | EN]no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

---

<a id="nosword-sw-hurt"></a>

## 46. 無劍底板 · SW · hurt

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

【動作·hurt】12 fps 單次 8 幀：後仰→最大後仰→回正→護胸起身→歸位；頭部飾品前甩、披風隨後仰滯後、護腕貼手腕；水平質心可位移但裝備不得脫離部位

【方向】斜向畫面左下的 3/4 前視（西南向）
```

**② 中文反向（整段複製）**

```text
【W1 無劍底板 — 反向｜中】禁止整幀重畫、禁止改姿態/動作幅度、禁止改臉/髮髻/服裝/配色/機位、禁止改基線 y=518、禁止留下劍柄/護手/劍氣殘影/斷手、禁止補出第三隻手或多指、禁止半透明或棋盤格假透明、禁止文字水印背景粒子、禁止其餘部位有任何像素差異。

[W1 NO-SWORD BASE — negative | EN] no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

### English

**③ English positive (copy whole block)**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

[ACTION·hurt] 12 fps one-shot, 8 frames: recoil → max recoil → recover → guard-and-rise → settle; head accessories whip forward, cape lags on recoil, bracer stays on the wrist; horizontal centroid may shift but equipment never detaches

[FACING] three-quarter front view facing bottom-left (south-west)
```

**④ English negative (copy whole block)**

```text
[W1 NO-SWORD BASE — negative | EN]no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

---

<a id="nosword-sw-dead"></a>

## 47. 無劍底板 · SW · dead

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

【動作·dead】10 fps 單次 8 幀：中招→跪倒→側倒→着地→躺平→F6=F7 保持；披風/飄帶鋪開貼地不穿地（最低 pixel ≤518）、頭飾不掉不漂浮、鞋底朝上時仍對位

【方向】斜向畫面左下的 3/4 前視（西南向）
```

**② 中文反向（整段複製）**

```text
【W1 無劍底板 — 反向｜中】禁止整幀重畫、禁止改姿態/動作幅度、禁止改臉/髮髻/服裝/配色/機位、禁止改基線 y=518、禁止留下劍柄/護手/劍氣殘影/斷手、禁止補出第三隻手或多指、禁止半透明或棋盤格假透明、禁止文字水印背景粒子、禁止其餘部位有任何像素差異。

[W1 NO-SWORD BASE — negative | EN] no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

### English

**③ English positive (copy whole block)**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

[ACTION·dead] 10 fps one-shot, 8 frames: hit → kneel → fall sideways → impact → lie flat → F6=F7 hold; cape/ribbons spread on the ground without clipping (lowest pixel <=518), headgear stays on, shoes align even sole-up

[FACING] three-quarter front view facing bottom-left (south-west)
```

**④ English negative (copy whole block)**

```text
[W1 NO-SWORD BASE — negative | EN]no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

---

<a id="nosword-sw-attack_wave"></a>

## 48. 無劍底板 · SW · attack_wave ⛔ 待底圖（劍氣 body 表未提供，禁止產圖）

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

【動作·attack_wave】18 fps 單次 8 幀：站樁水平推送、質心水平位移 ≤12px；F3 劍氣脫手視覺幀，氣刃只在 F3/F4；護腕貼手腕、披風向後小幅擺；**須以劍氣 body 表 hero_attack_wave_<DIR>.png 同幀為底圖**

【方向】斜向畫面左下的 3/4 前視（西南向）
```

**② 中文反向（整段複製）**

```text
【W1 無劍底板 — 反向｜中】禁止整幀重畫、禁止改姿態/動作幅度、禁止改臉/髮髻/服裝/配色/機位、禁止改基線 y=518、禁止留下劍柄/護手/劍氣殘影/斷手、禁止補出第三隻手或多指、禁止半透明或棋盤格假透明、禁止文字水印背景粒子、禁止其餘部位有任何像素差異。

[W1 NO-SWORD BASE — negative | EN] no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

### English

**③ English positive (copy whole block)**

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.

[ACTION·attack_wave] 18 fps one-shot, 8 frames: grounded horizontal push, centroid shift <=12 px; F3 is the wave-release visual frame, blade-energy only on F3/F4; bracer stays on wrist, cape sways slightly back; **must use the wave body sheet hero_attack_wave_<DIR>.png as same-frame underlay**

[FACING] three-quarter front view facing bottom-left (south-west)
```

**④ English negative (copy whole block)**

```text
[W1 NO-SWORD BASE — negative | EN]no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

---

銀橙AI出品，官網 https://yinchengai.cn/，反饋郵箱：yincheng@yinchengai.cn，微信公眾號：銀橙AI。
