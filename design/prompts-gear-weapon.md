# 英雄 gear 覆蓋層 / 無劍底板 · 完整提示詞（可直接複製）

- 日期：2026-12-18
- 來源：`design/spec-card-hero-gear-overlay-prompt.md`（`tools/gen_hero_gear_prompt.py` 自動拼裝，改規格卡後重跑即可同步）
- 適用：`hero_swordswoman_8dir_walk_2K_64colors`（512×576/幀、64 色、基線 y=518、8 向禁鏡像）
- 本批槽位：weapon

## 用法

1. 工具掛**本體表同幀**作底圖：`design/reference/hero_8dir_walk/hero_walk_<DIR>.png`（或對應動作表）；覆蓋層重繪幅度低，只改裝備不改本體。
2. 中文：整段複製「① 中文正向」＋「② 中文反向」；英文：整段複製「③ English positive」＋「④ English negative」。
3. 一次只出 1 槽 × 1 動作 × 1 方向；產出後跑量化再接入。
4. ⛔ 標「待底圖」的 attack_wave 組不可產圖——須先有劍氣 body 表 `hero_attack_wave_<DIR>.png`。

```bash
python tools/review_hero_8dir_batch.py   # 或 review_hero_actions.py <橫表> <manifest>
```

---

# 武器覆蓋層 gear_weapon · 短劍（weapon overlay gear_weapon · short sword）

> 檔名：`gear_weapon_<variant>_<action>_<DIR>.png`（weapon 與無劍底板配套）。每組 4 段，中文成塊、英文成塊。

| 槽 | 變體 | 可選變體 |
|---|---|---|
| weapon | 短劍 / short sword | 短劍/長劍/太刀/細劍/符文劍 |

<a id="weapon-s-walk"></a>

## 1. weapon · S · 短劍 · walk

| 項 | 值 |
|---|---|
| 參考底圖（機位/設計/對位） | `design/reference/hero_8dir_walk/hero_walk_S.png` 同幀 |
| 輸出 | `gear_weapon_weapon_walk_S.png`，4096×576×8 幀、64 色、基線 y=518 |

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【GEAR 輸出硬約束 — 全部滿足，缺一即退】
任務：為既有 2K 像素角色繪製「裝備覆蓋層」精靈表——畫布上只出現裝備本身，角色本體一律透明。這不是完整角色圖，是要疊到角色身上的透明配件層。
【畫布】單幀 512×576 真透明 PNG（alpha 只有 0/255）；8 幀橫排 → 4096×576；幀寬固定 512。
【座標】與角色本體表 hero_<動作>_<DIR>.png 逐幀共用座標系：裝備落在角色對應部位，腳底基準 y=518，角色內容 y 60..518，不出畫。以本體表同幀為底圖疊上去畫。
【只畫裝備】非裝備像素一律 alpha=0；不得連同被遮住的人體、臉、頭髮、其他服裝一起畫；疊上後不得遮住眼睛或臉（頭盔／面罩類明確標註例外）。
【色板】英雄 64 色鎖定色板（見下）為上限；若需色板外顏色，整組 8 向 × 6 動作必須一致並另行提交裝備色板。
【畫法】手繪像素、離散色階、與 2K 整圖同像素密度；左上 315° 冷主光＋底部暖反光；不得用低解析度舊素材放大、不得平滑/抗鋸齒/發光。
【逐幀】8 幀各自與本體表逐幀對位（F0 對 F0），關節透視遮擋動作幅度吻合；靜態配件（如披風垂墜）可少於 8 個 unique 幀但需標註。
【乾淨】無文字、Logo、水印、角標、背景、粒子特效、烘焙大陰影。

【64 色鎖定色板（優先使用，順序無意義）】
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

【裝備】短劍：銀色直劍，劍身約 4px 寬、長約 56px，金色十字護手與棕色纏柄；右手握持角度逐幀對位；只用色板內銀／金／棕階

【動作對位】11 fps 循環 8 幀：裝備隨走路相位擺動——頭部飾品微幅上下、披風/飄帶滯後半拍、護腕隨手臂前後、腿部裝備跟隨邁步；F0 與 F7 銜接一致，無跳位

劍柄必須落在無劍底板補好的右手上；挥劍 F0–F7 角度與原含劍版一致（可拿原表作角度參考但不要畫出原劍）；不得出現兩把劍

【方向校正】裝備機位須與本體表 hero_<動作>_<DIR>.png 完全一致：正面朝向镜头（南向），全身正面；禁止鏡像其他方向、禁止改機位。
```

**② 中文反向（整段複製）**

```text
禁止：畫出完整角色、畫出角色本體/臉/頭髮/其他服裝、非裝備區有任何不透明像素、灰白棋盤格假透明、半透明像素、不同於本體表的座標或縮放、裝備飄離對應部位、遮住眼睛或臉（頭盔/面罩經標註例外除外）、破壞基線 y=518、把 128px 舊素材放大、平滑/抗鋸齒/發光/柔焦、色板外亂加色且整套不一致、幀間裝備跳位或忽大忽小、遊戲文字/水印/Logo/角標/背景/粒子/烘焙大陰影。
禁止劍脫離右手、禁止畫出原劍造成雙劍、禁止劍身出畫/彎曲/發光、禁止改握持角度
```

### English

**③ English positive (copy whole block)**

```text
[GEAR OUTPUT HARD CONSTRAINTS — all required, reject if any fail]
Task: draw an "equipment overlay" sprite sheet for an existing 2K pixel character — ONLY the equipment appears; the character body must be fully transparent. This is NOT a full character image, it is a transparent accessory layer to composite over the body.
[CANVAS] 512x576 transparent PNG per frame, true alpha 0/255 only; 8 frames in a horizontal strip -> 4096x576; fixed frame width 512.
[COORDINATES] Shares the exact per-frame coordinate system of the body sheet hero_<action>_<DIR>.png: equipment sits on the matching body part, foot baseline y=518, character content y 60..518, nothing out of canvas. Use the same-frame body sheet as the underlay.
[EQUIPMENT ONLY] All non-equipment pixels must be alpha=0; never include the occluded body, face, hair or other clothing; after compositing it must not cover the eyes or face (helmets/masks explicitly marked as exceptions).
[PALETTE] The hero 64-color locked palette (below) is the upper limit; if colors outside it are needed, the whole set (8 directions x 6 actions) must stay consistent and a separate equipment palette must be submitted.
[STYLE] Hand-drawn pixel art, discrete color steps, same pixel density as the 2K full-res sheet; cool key light from upper-left 315 degrees plus warm bounce from below; never upscale low-res assets, no smoothing/antialiasing/glow.
[PER-FRAME] All 8 frames align to the body sheet frame-by-frame (F0 to F0); joints, perspective, occlusion and motion amplitude must match; static parts (e.g. cape drape) may have fewer than 8 unique frames if explicitly noted.
[CLEAN] No text, logo, watermark, badge, background, particles or baked large shadows.

[64-COLOR LOCKED PALETTE — preferred, order irrelevant]
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

[EQUIPMENT] short sword: Straight silver blade about 4 px wide and 56 px long, gold crossguard and brown wrapped grip; right-hand grip angle aligned frame-by-frame; palette silver/gold/brown only

[MOTION ALIGNMENT] 11 fps loop, 8 frames: equipment follows the walk cycle — head accessories bob slightly, cape/ribbons lag half a beat, bracer follows arm swing, leg gear follows the stride; F0 and F7 connect seamlessly with no jump

Hilt must land on the restored right hand of the no-sword base; swing angles F0–F7 match the original sword-bearing sheet (use it as angle reference but do not draw the original sword); never two swords

[FACING CORRECTION] Equipment camera must exactly match the body sheet hero_<action>_<DIR>.png: facing south, front view toward the viewer; never mirror another direction, never change the camera.
```

**④ English negative (copy whole block)**

```text
NEGATIVE: full character drawn, body or face or hair or other clothing included, any opaque pixel outside the equipment, fake checkerboard transparency, semi-transparent pixels, coordinates or scale differing from the body sheet, equipment floating off its body part, covering the eyes or face (except marked helmet/mask), breaking the y=518 baseline, upscaled 128px legacy assets, smoothing, antialiasing, glow, soft focus, arbitrary colors outside the palette or inconsistent across the set, equipment jitter or size flicker between frames, game text, watermark, logo, badge, background, particles, baked large shadows.
no sword leaving the right hand, no original sword drawn (no double sword), no blade out of canvas/bent/glowing, no changed grip angle
```

---

<a id="weapon-s-idle"></a>

## 2. weapon · S · 短劍 · idle

| 項 | 值 |
|---|---|
| 參考底圖（機位/設計/對位） | `design/reference/hero_8dir_walk/hero_idle_S.png` 同幀 |
| 輸出 | `gear_weapon_weapon_idle_S.png`，4096×576×8 幀、64 色、基線 y=518 |

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【GEAR 輸出硬約束 — 全部滿足，缺一即退】
任務：為既有 2K 像素角色繪製「裝備覆蓋層」精靈表——畫布上只出現裝備本身，角色本體一律透明。這不是完整角色圖，是要疊到角色身上的透明配件層。
【畫布】單幀 512×576 真透明 PNG（alpha 只有 0/255）；8 幀橫排 → 4096×576；幀寬固定 512。
【座標】與角色本體表 hero_<動作>_<DIR>.png 逐幀共用座標系：裝備落在角色對應部位，腳底基準 y=518，角色內容 y 60..518，不出畫。以本體表同幀為底圖疊上去畫。
【只畫裝備】非裝備像素一律 alpha=0；不得連同被遮住的人體、臉、頭髮、其他服裝一起畫；疊上後不得遮住眼睛或臉（頭盔／面罩類明確標註例外）。
【色板】英雄 64 色鎖定色板（見下）為上限；若需色板外顏色，整組 8 向 × 6 動作必須一致並另行提交裝備色板。
【畫法】手繪像素、離散色階、與 2K 整圖同像素密度；左上 315° 冷主光＋底部暖反光；不得用低解析度舊素材放大、不得平滑/抗鋸齒/發光。
【逐幀】8 幀各自與本體表逐幀對位（F0 對 F0），關節透視遮擋動作幅度吻合；靜態配件（如披風垂墜）可少於 8 個 unique 幀但需標註。
【乾淨】無文字、Logo、水印、角標、背景、粒子特效、烘焙大陰影。

【64 色鎖定色板（優先使用，順序無意義）】
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

【裝備】短劍：銀色直劍，劍身約 4px 寬、長約 56px，金色十字護手與棕色纏柄；右手握持角度逐幀對位；只用色板內銀／金／棕階

【動作對位】6 fps 循環 8 幀：裝備只有呼吸級微動（1–2px），質心不动；披風/飄帶末端 1px 餘擺；不得出現走路幅度

劍柄必須落在無劍底板補好的右手上；挥劍 F0–F7 角度與原含劍版一致（可拿原表作角度參考但不要畫出原劍）；不得出現兩把劍

【方向校正】裝備機位須與本體表 hero_<動作>_<DIR>.png 完全一致：正面朝向镜头（南向），全身正面；禁止鏡像其他方向、禁止改機位。
```

**② 中文反向（整段複製）**

```text
禁止：畫出完整角色、畫出角色本體/臉/頭髮/其他服裝、非裝備區有任何不透明像素、灰白棋盤格假透明、半透明像素、不同於本體表的座標或縮放、裝備飄離對應部位、遮住眼睛或臉（頭盔/面罩經標註例外除外）、破壞基線 y=518、把 128px 舊素材放大、平滑/抗鋸齒/發光/柔焦、色板外亂加色且整套不一致、幀間裝備跳位或忽大忽小、遊戲文字/水印/Logo/角標/背景/粒子/烘焙大陰影。
禁止劍脫離右手、禁止畫出原劍造成雙劍、禁止劍身出畫/彎曲/發光、禁止改握持角度
```

### English

**③ English positive (copy whole block)**

```text
[GEAR OUTPUT HARD CONSTRAINTS — all required, reject if any fail]
Task: draw an "equipment overlay" sprite sheet for an existing 2K pixel character — ONLY the equipment appears; the character body must be fully transparent. This is NOT a full character image, it is a transparent accessory layer to composite over the body.
[CANVAS] 512x576 transparent PNG per frame, true alpha 0/255 only; 8 frames in a horizontal strip -> 4096x576; fixed frame width 512.
[COORDINATES] Shares the exact per-frame coordinate system of the body sheet hero_<action>_<DIR>.png: equipment sits on the matching body part, foot baseline y=518, character content y 60..518, nothing out of canvas. Use the same-frame body sheet as the underlay.
[EQUIPMENT ONLY] All non-equipment pixels must be alpha=0; never include the occluded body, face, hair or other clothing; after compositing it must not cover the eyes or face (helmets/masks explicitly marked as exceptions).
[PALETTE] The hero 64-color locked palette (below) is the upper limit; if colors outside it are needed, the whole set (8 directions x 6 actions) must stay consistent and a separate equipment palette must be submitted.
[STYLE] Hand-drawn pixel art, discrete color steps, same pixel density as the 2K full-res sheet; cool key light from upper-left 315 degrees plus warm bounce from below; never upscale low-res assets, no smoothing/antialiasing/glow.
[PER-FRAME] All 8 frames align to the body sheet frame-by-frame (F0 to F0); joints, perspective, occlusion and motion amplitude must match; static parts (e.g. cape drape) may have fewer than 8 unique frames if explicitly noted.
[CLEAN] No text, logo, watermark, badge, background, particles or baked large shadows.

[64-COLOR LOCKED PALETTE — preferred, order irrelevant]
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

[EQUIPMENT] short sword: Straight silver blade about 4 px wide and 56 px long, gold crossguard and brown wrapped grip; right-hand grip angle aligned frame-by-frame; palette silver/gold/brown only

[MOTION ALIGNMENT] 6 fps loop, 8 frames: equipment only breathing-level micro-motion (1–2 px), centroid fixed; 1 px residual sway at cape/ribbon tips; no walk-scale movement

Hilt must land on the restored right hand of the no-sword base; swing angles F0–F7 match the original sword-bearing sheet (use it as angle reference but do not draw the original sword); never two swords

[FACING CORRECTION] Equipment camera must exactly match the body sheet hero_<action>_<DIR>.png: facing south, front view toward the viewer; never mirror another direction, never change the camera.
```

**④ English negative (copy whole block)**

```text
NEGATIVE: full character drawn, body or face or hair or other clothing included, any opaque pixel outside the equipment, fake checkerboard transparency, semi-transparent pixels, coordinates or scale differing from the body sheet, equipment floating off its body part, covering the eyes or face (except marked helmet/mask), breaking the y=518 baseline, upscaled 128px legacy assets, smoothing, antialiasing, glow, soft focus, arbitrary colors outside the palette or inconsistent across the set, equipment jitter or size flicker between frames, game text, watermark, logo, badge, background, particles, baked large shadows.
no sword leaving the right hand, no original sword drawn (no double sword), no blade out of canvas/bent/glowing, no changed grip angle
```

---

<a id="weapon-s-attack"></a>

## 3. weapon · S · 短劍 · attack

| 項 | 值 |
|---|---|
| 參考底圖（機位/設計/對位） | `design/reference/hero_8dir_walk/hero_attack_S.png` 同幀 |
| 輸出 | `gear_weapon_weapon_attack_S.png`，4096×576×8 幀、64 色、基線 y=518 |

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【GEAR 輸出硬約束 — 全部滿足，缺一即退】
任務：為既有 2K 像素角色繪製「裝備覆蓋層」精靈表——畫布上只出現裝備本身，角色本體一律透明。這不是完整角色圖，是要疊到角色身上的透明配件層。
【畫布】單幀 512×576 真透明 PNG（alpha 只有 0/255）；8 幀橫排 → 4096×576；幀寬固定 512。
【座標】與角色本體表 hero_<動作>_<DIR>.png 逐幀共用座標系：裝備落在角色對應部位，腳底基準 y=518，角色內容 y 60..518，不出畫。以本體表同幀為底圖疊上去畫。
【只畫裝備】非裝備像素一律 alpha=0；不得連同被遮住的人體、臉、頭髮、其他服裝一起畫；疊上後不得遮住眼睛或臉（頭盔／面罩類明確標註例外）。
【色板】英雄 64 色鎖定色板（見下）為上限；若需色板外顏色，整組 8 向 × 6 動作必須一致並另行提交裝備色板。
【畫法】手繪像素、離散色階、與 2K 整圖同像素密度；左上 315° 冷主光＋底部暖反光；不得用低解析度舊素材放大、不得平滑/抗鋸齒/發光。
【逐幀】8 幀各自與本體表逐幀對位（F0 對 F0），關節透視遮擋動作幅度吻合；靜態配件（如披風垂墜）可少於 8 個 unique 幀但需標註。
【乾淨】無文字、Logo、水印、角標、背景、粒子特效、烘焙大陰影。

【64 色鎖定色板（優先使用，順序無意義）】
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

【裝備】短劍：銀色直劍，劍身約 4px 寬、長約 56px，金色十字護手與棕色纏柄；右手握持角度逐幀對位；只用色板內銀／金／棕階

【動作對位】18 fps 單次 8 幀：後撤蓄力→舉劍→F4 前衝命中→收勢→F7 回 idle F0；護腕/護手貼持劍手不脫手不變形，披風在挥劍時向後甩；裝備不得擋住劍身

劍柄必須落在無劍底板補好的右手上；挥劍 F0–F7 角度與原含劍版一致（可拿原表作角度參考但不要畫出原劍）；不得出現兩把劍

【方向校正】裝備機位須與本體表 hero_<動作>_<DIR>.png 完全一致：正面朝向镜头（南向），全身正面；禁止鏡像其他方向、禁止改機位。
```

**② 中文反向（整段複製）**

```text
禁止：畫出完整角色、畫出角色本體/臉/頭髮/其他服裝、非裝備區有任何不透明像素、灰白棋盤格假透明、半透明像素、不同於本體表的座標或縮放、裝備飄離對應部位、遮住眼睛或臉（頭盔/面罩經標註例外除外）、破壞基線 y=518、把 128px 舊素材放大、平滑/抗鋸齒/發光/柔焦、色板外亂加色且整套不一致、幀間裝備跳位或忽大忽小、遊戲文字/水印/Logo/角標/背景/粒子/烘焙大陰影。
禁止劍脫離右手、禁止畫出原劍造成雙劍、禁止劍身出畫/彎曲/發光、禁止改握持角度
```

### English

**③ English positive (copy whole block)**

```text
[GEAR OUTPUT HARD CONSTRAINTS — all required, reject if any fail]
Task: draw an "equipment overlay" sprite sheet for an existing 2K pixel character — ONLY the equipment appears; the character body must be fully transparent. This is NOT a full character image, it is a transparent accessory layer to composite over the body.
[CANVAS] 512x576 transparent PNG per frame, true alpha 0/255 only; 8 frames in a horizontal strip -> 4096x576; fixed frame width 512.
[COORDINATES] Shares the exact per-frame coordinate system of the body sheet hero_<action>_<DIR>.png: equipment sits on the matching body part, foot baseline y=518, character content y 60..518, nothing out of canvas. Use the same-frame body sheet as the underlay.
[EQUIPMENT ONLY] All non-equipment pixels must be alpha=0; never include the occluded body, face, hair or other clothing; after compositing it must not cover the eyes or face (helmets/masks explicitly marked as exceptions).
[PALETTE] The hero 64-color locked palette (below) is the upper limit; if colors outside it are needed, the whole set (8 directions x 6 actions) must stay consistent and a separate equipment palette must be submitted.
[STYLE] Hand-drawn pixel art, discrete color steps, same pixel density as the 2K full-res sheet; cool key light from upper-left 315 degrees plus warm bounce from below; never upscale low-res assets, no smoothing/antialiasing/glow.
[PER-FRAME] All 8 frames align to the body sheet frame-by-frame (F0 to F0); joints, perspective, occlusion and motion amplitude must match; static parts (e.g. cape drape) may have fewer than 8 unique frames if explicitly noted.
[CLEAN] No text, logo, watermark, badge, background, particles or baked large shadows.

[64-COLOR LOCKED PALETTE — preferred, order irrelevant]
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

[EQUIPMENT] short sword: Straight silver blade about 4 px wide and 56 px long, gold crossguard and brown wrapped grip; right-hand grip angle aligned frame-by-frame; palette silver/gold/brown only

[MOTION ALIGNMENT] 18 fps one-shot, 8 frames: wind-up → raise sword → F4 lunge impact → recover → F7 back to idle F0; bracer/glove sticks to the sword hand with no slip or deformation, cape sweeps back on the swing; equipment never blocks the blade

Hilt must land on the restored right hand of the no-sword base; swing angles F0–F7 match the original sword-bearing sheet (use it as angle reference but do not draw the original sword); never two swords

[FACING CORRECTION] Equipment camera must exactly match the body sheet hero_<action>_<DIR>.png: facing south, front view toward the viewer; never mirror another direction, never change the camera.
```

**④ English negative (copy whole block)**

```text
NEGATIVE: full character drawn, body or face or hair or other clothing included, any opaque pixel outside the equipment, fake checkerboard transparency, semi-transparent pixels, coordinates or scale differing from the body sheet, equipment floating off its body part, covering the eyes or face (except marked helmet/mask), breaking the y=518 baseline, upscaled 128px legacy assets, smoothing, antialiasing, glow, soft focus, arbitrary colors outside the palette or inconsistent across the set, equipment jitter or size flicker between frames, game text, watermark, logo, badge, background, particles, baked large shadows.
no sword leaving the right hand, no original sword drawn (no double sword), no blade out of canvas/bent/glowing, no changed grip angle
```

---

<a id="weapon-s-hurt"></a>

## 4. weapon · S · 短劍 · hurt

| 項 | 值 |
|---|---|
| 參考底圖（機位/設計/對位） | `design/reference/hero_8dir_walk/hero_hurt_S.png` 同幀 |
| 輸出 | `gear_weapon_weapon_hurt_S.png`，4096×576×8 幀、64 色、基線 y=518 |

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【GEAR 輸出硬約束 — 全部滿足，缺一即退】
任務：為既有 2K 像素角色繪製「裝備覆蓋層」精靈表——畫布上只出現裝備本身，角色本體一律透明。這不是完整角色圖，是要疊到角色身上的透明配件層。
【畫布】單幀 512×576 真透明 PNG（alpha 只有 0/255）；8 幀橫排 → 4096×576；幀寬固定 512。
【座標】與角色本體表 hero_<動作>_<DIR>.png 逐幀共用座標系：裝備落在角色對應部位，腳底基準 y=518，角色內容 y 60..518，不出畫。以本體表同幀為底圖疊上去畫。
【只畫裝備】非裝備像素一律 alpha=0；不得連同被遮住的人體、臉、頭髮、其他服裝一起畫；疊上後不得遮住眼睛或臉（頭盔／面罩類明確標註例外）。
【色板】英雄 64 色鎖定色板（見下）為上限；若需色板外顏色，整組 8 向 × 6 動作必須一致並另行提交裝備色板。
【畫法】手繪像素、離散色階、與 2K 整圖同像素密度；左上 315° 冷主光＋底部暖反光；不得用低解析度舊素材放大、不得平滑/抗鋸齒/發光。
【逐幀】8 幀各自與本體表逐幀對位（F0 對 F0），關節透視遮擋動作幅度吻合；靜態配件（如披風垂墜）可少於 8 個 unique 幀但需標註。
【乾淨】無文字、Logo、水印、角標、背景、粒子特效、烘焙大陰影。

【64 色鎖定色板（優先使用，順序無意義）】
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

【裝備】短劍：銀色直劍，劍身約 4px 寬、長約 56px，金色十字護手與棕色纏柄；右手握持角度逐幀對位；只用色板內銀／金／棕階

【動作對位】12 fps 單次 8 幀：後仰→最大後仰→回正→護胸起身→歸位；頭部飾品前甩、披風隨後仰滯後、護腕貼手腕；水平質心可位移但裝備不得脫離部位

劍柄必須落在無劍底板補好的右手上；挥劍 F0–F7 角度與原含劍版一致（可拿原表作角度參考但不要畫出原劍）；不得出現兩把劍

【方向校正】裝備機位須與本體表 hero_<動作>_<DIR>.png 完全一致：正面朝向镜头（南向），全身正面；禁止鏡像其他方向、禁止改機位。
```

**② 中文反向（整段複製）**

```text
禁止：畫出完整角色、畫出角色本體/臉/頭髮/其他服裝、非裝備區有任何不透明像素、灰白棋盤格假透明、半透明像素、不同於本體表的座標或縮放、裝備飄離對應部位、遮住眼睛或臉（頭盔/面罩經標註例外除外）、破壞基線 y=518、把 128px 舊素材放大、平滑/抗鋸齒/發光/柔焦、色板外亂加色且整套不一致、幀間裝備跳位或忽大忽小、遊戲文字/水印/Logo/角標/背景/粒子/烘焙大陰影。
禁止劍脫離右手、禁止畫出原劍造成雙劍、禁止劍身出畫/彎曲/發光、禁止改握持角度
```

### English

**③ English positive (copy whole block)**

```text
[GEAR OUTPUT HARD CONSTRAINTS — all required, reject if any fail]
Task: draw an "equipment overlay" sprite sheet for an existing 2K pixel character — ONLY the equipment appears; the character body must be fully transparent. This is NOT a full character image, it is a transparent accessory layer to composite over the body.
[CANVAS] 512x576 transparent PNG per frame, true alpha 0/255 only; 8 frames in a horizontal strip -> 4096x576; fixed frame width 512.
[COORDINATES] Shares the exact per-frame coordinate system of the body sheet hero_<action>_<DIR>.png: equipment sits on the matching body part, foot baseline y=518, character content y 60..518, nothing out of canvas. Use the same-frame body sheet as the underlay.
[EQUIPMENT ONLY] All non-equipment pixels must be alpha=0; never include the occluded body, face, hair or other clothing; after compositing it must not cover the eyes or face (helmets/masks explicitly marked as exceptions).
[PALETTE] The hero 64-color locked palette (below) is the upper limit; if colors outside it are needed, the whole set (8 directions x 6 actions) must stay consistent and a separate equipment palette must be submitted.
[STYLE] Hand-drawn pixel art, discrete color steps, same pixel density as the 2K full-res sheet; cool key light from upper-left 315 degrees plus warm bounce from below; never upscale low-res assets, no smoothing/antialiasing/glow.
[PER-FRAME] All 8 frames align to the body sheet frame-by-frame (F0 to F0); joints, perspective, occlusion and motion amplitude must match; static parts (e.g. cape drape) may have fewer than 8 unique frames if explicitly noted.
[CLEAN] No text, logo, watermark, badge, background, particles or baked large shadows.

[64-COLOR LOCKED PALETTE — preferred, order irrelevant]
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

[EQUIPMENT] short sword: Straight silver blade about 4 px wide and 56 px long, gold crossguard and brown wrapped grip; right-hand grip angle aligned frame-by-frame; palette silver/gold/brown only

[MOTION ALIGNMENT] 12 fps one-shot, 8 frames: recoil → max recoil → recover → guard-and-rise → settle; head accessories whip forward, cape lags on recoil, bracer stays on the wrist; horizontal centroid may shift but equipment never detaches

Hilt must land on the restored right hand of the no-sword base; swing angles F0–F7 match the original sword-bearing sheet (use it as angle reference but do not draw the original sword); never two swords

[FACING CORRECTION] Equipment camera must exactly match the body sheet hero_<action>_<DIR>.png: facing south, front view toward the viewer; never mirror another direction, never change the camera.
```

**④ English negative (copy whole block)**

```text
NEGATIVE: full character drawn, body or face or hair or other clothing included, any opaque pixel outside the equipment, fake checkerboard transparency, semi-transparent pixels, coordinates or scale differing from the body sheet, equipment floating off its body part, covering the eyes or face (except marked helmet/mask), breaking the y=518 baseline, upscaled 128px legacy assets, smoothing, antialiasing, glow, soft focus, arbitrary colors outside the palette or inconsistent across the set, equipment jitter or size flicker between frames, game text, watermark, logo, badge, background, particles, baked large shadows.
no sword leaving the right hand, no original sword drawn (no double sword), no blade out of canvas/bent/glowing, no changed grip angle
```

---

<a id="weapon-s-dead"></a>

## 5. weapon · S · 短劍 · dead

| 項 | 值 |
|---|---|
| 參考底圖（機位/設計/對位） | `design/reference/hero_8dir_walk/hero_dead_S.png` 同幀 |
| 輸出 | `gear_weapon_weapon_dead_S.png`，4096×576×8 幀、64 色、基線 y=518 |

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【GEAR 輸出硬約束 — 全部滿足，缺一即退】
任務：為既有 2K 像素角色繪製「裝備覆蓋層」精靈表——畫布上只出現裝備本身，角色本體一律透明。這不是完整角色圖，是要疊到角色身上的透明配件層。
【畫布】單幀 512×576 真透明 PNG（alpha 只有 0/255）；8 幀橫排 → 4096×576；幀寬固定 512。
【座標】與角色本體表 hero_<動作>_<DIR>.png 逐幀共用座標系：裝備落在角色對應部位，腳底基準 y=518，角色內容 y 60..518，不出畫。以本體表同幀為底圖疊上去畫。
【只畫裝備】非裝備像素一律 alpha=0；不得連同被遮住的人體、臉、頭髮、其他服裝一起畫；疊上後不得遮住眼睛或臉（頭盔／面罩類明確標註例外）。
【色板】英雄 64 色鎖定色板（見下）為上限；若需色板外顏色，整組 8 向 × 6 動作必須一致並另行提交裝備色板。
【畫法】手繪像素、離散色階、與 2K 整圖同像素密度；左上 315° 冷主光＋底部暖反光；不得用低解析度舊素材放大、不得平滑/抗鋸齒/發光。
【逐幀】8 幀各自與本體表逐幀對位（F0 對 F0），關節透視遮擋動作幅度吻合；靜態配件（如披風垂墜）可少於 8 個 unique 幀但需標註。
【乾淨】無文字、Logo、水印、角標、背景、粒子特效、烘焙大陰影。

【64 色鎖定色板（優先使用，順序無意義）】
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

【裝備】短劍：銀色直劍，劍身約 4px 寬、長約 56px，金色十字護手與棕色纏柄；右手握持角度逐幀對位；只用色板內銀／金／棕階

【動作對位】10 fps 單次 8 幀：中招→跪倒→側倒→着地→躺平→F6=F7 保持；披風/飄帶鋪開貼地不穿地（最低 pixel ≤518）、頭飾不掉不漂浮、鞋底朝上時仍對位

劍柄必須落在無劍底板補好的右手上；挥劍 F0–F7 角度與原含劍版一致（可拿原表作角度參考但不要畫出原劍）；不得出現兩把劍

【方向校正】裝備機位須與本體表 hero_<動作>_<DIR>.png 完全一致：正面朝向镜头（南向），全身正面；禁止鏡像其他方向、禁止改機位。
```

**② 中文反向（整段複製）**

```text
禁止：畫出完整角色、畫出角色本體/臉/頭髮/其他服裝、非裝備區有任何不透明像素、灰白棋盤格假透明、半透明像素、不同於本體表的座標或縮放、裝備飄離對應部位、遮住眼睛或臉（頭盔/面罩經標註例外除外）、破壞基線 y=518、把 128px 舊素材放大、平滑/抗鋸齒/發光/柔焦、色板外亂加色且整套不一致、幀間裝備跳位或忽大忽小、遊戲文字/水印/Logo/角標/背景/粒子/烘焙大陰影。
禁止劍脫離右手、禁止畫出原劍造成雙劍、禁止劍身出畫/彎曲/發光、禁止改握持角度
```

### English

**③ English positive (copy whole block)**

```text
[GEAR OUTPUT HARD CONSTRAINTS — all required, reject if any fail]
Task: draw an "equipment overlay" sprite sheet for an existing 2K pixel character — ONLY the equipment appears; the character body must be fully transparent. This is NOT a full character image, it is a transparent accessory layer to composite over the body.
[CANVAS] 512x576 transparent PNG per frame, true alpha 0/255 only; 8 frames in a horizontal strip -> 4096x576; fixed frame width 512.
[COORDINATES] Shares the exact per-frame coordinate system of the body sheet hero_<action>_<DIR>.png: equipment sits on the matching body part, foot baseline y=518, character content y 60..518, nothing out of canvas. Use the same-frame body sheet as the underlay.
[EQUIPMENT ONLY] All non-equipment pixels must be alpha=0; never include the occluded body, face, hair or other clothing; after compositing it must not cover the eyes or face (helmets/masks explicitly marked as exceptions).
[PALETTE] The hero 64-color locked palette (below) is the upper limit; if colors outside it are needed, the whole set (8 directions x 6 actions) must stay consistent and a separate equipment palette must be submitted.
[STYLE] Hand-drawn pixel art, discrete color steps, same pixel density as the 2K full-res sheet; cool key light from upper-left 315 degrees plus warm bounce from below; never upscale low-res assets, no smoothing/antialiasing/glow.
[PER-FRAME] All 8 frames align to the body sheet frame-by-frame (F0 to F0); joints, perspective, occlusion and motion amplitude must match; static parts (e.g. cape drape) may have fewer than 8 unique frames if explicitly noted.
[CLEAN] No text, logo, watermark, badge, background, particles or baked large shadows.

[64-COLOR LOCKED PALETTE — preferred, order irrelevant]
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

[EQUIPMENT] short sword: Straight silver blade about 4 px wide and 56 px long, gold crossguard and brown wrapped grip; right-hand grip angle aligned frame-by-frame; palette silver/gold/brown only

[MOTION ALIGNMENT] 10 fps one-shot, 8 frames: hit → kneel → fall sideways → impact → lie flat → F6=F7 hold; cape/ribbons spread on the ground without clipping (lowest pixel <=518), headgear stays on, shoes align even sole-up

Hilt must land on the restored right hand of the no-sword base; swing angles F0–F7 match the original sword-bearing sheet (use it as angle reference but do not draw the original sword); never two swords

[FACING CORRECTION] Equipment camera must exactly match the body sheet hero_<action>_<DIR>.png: facing south, front view toward the viewer; never mirror another direction, never change the camera.
```

**④ English negative (copy whole block)**

```text
NEGATIVE: full character drawn, body or face or hair or other clothing included, any opaque pixel outside the equipment, fake checkerboard transparency, semi-transparent pixels, coordinates or scale differing from the body sheet, equipment floating off its body part, covering the eyes or face (except marked helmet/mask), breaking the y=518 baseline, upscaled 128px legacy assets, smoothing, antialiasing, glow, soft focus, arbitrary colors outside the palette or inconsistent across the set, equipment jitter or size flicker between frames, game text, watermark, logo, badge, background, particles, baked large shadows.
no sword leaving the right hand, no original sword drawn (no double sword), no blade out of canvas/bent/glowing, no changed grip angle
```

---

<a id="weapon-s-attack_wave"></a>

## 6. weapon · S · 短劍 · attack_wave ⛔ 待底圖（劍氣 body 表未提供，禁止產圖）

| 項 | 值 |
|---|---|
| 參考底圖（機位/設計/對位） | `design/reference/hero_8dir_walk/hero_attack_wave_S.png` 同幀 |
| 輸出 | `gear_weapon_weapon_attack_wave_S.png`，4096×576×8 幀、64 色、基線 y=518 |

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【GEAR 輸出硬約束 — 全部滿足，缺一即退】
任務：為既有 2K 像素角色繪製「裝備覆蓋層」精靈表——畫布上只出現裝備本身，角色本體一律透明。這不是完整角色圖，是要疊到角色身上的透明配件層。
【畫布】單幀 512×576 真透明 PNG（alpha 只有 0/255）；8 幀橫排 → 4096×576；幀寬固定 512。
【座標】與角色本體表 hero_<動作>_<DIR>.png 逐幀共用座標系：裝備落在角色對應部位，腳底基準 y=518，角色內容 y 60..518，不出畫。以本體表同幀為底圖疊上去畫。
【只畫裝備】非裝備像素一律 alpha=0；不得連同被遮住的人體、臉、頭髮、其他服裝一起畫；疊上後不得遮住眼睛或臉（頭盔／面罩類明確標註例外）。
【色板】英雄 64 色鎖定色板（見下）為上限；若需色板外顏色，整組 8 向 × 6 動作必須一致並另行提交裝備色板。
【畫法】手繪像素、離散色階、與 2K 整圖同像素密度；左上 315° 冷主光＋底部暖反光；不得用低解析度舊素材放大、不得平滑/抗鋸齒/發光。
【逐幀】8 幀各自與本體表逐幀對位（F0 對 F0），關節透視遮擋動作幅度吻合；靜態配件（如披風垂墜）可少於 8 個 unique 幀但需標註。
【乾淨】無文字、Logo、水印、角標、背景、粒子特效、烘焙大陰影。

【64 色鎖定色板（優先使用，順序無意義）】
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

【裝備】短劍：銀色直劍，劍身約 4px 寬、長約 56px，金色十字護手與棕色纏柄；右手握持角度逐幀對位；只用色板內銀／金／棕階

【動作對位】18 fps 單次 8 幀：站樁水平推送、質心水平位移 ≤12px；F3 劍氣脫手視覺幀，氣刃只在 F3/F4；護腕貼手腕、披風向後小幅擺；**須以劍氣 body 表 hero_attack_wave_<DIR>.png 同幀為底圖**

劍柄必須落在無劍底板補好的右手上；挥劍 F0–F7 角度與原含劍版一致（可拿原表作角度參考但不要畫出原劍）；不得出現兩把劍

【方向校正】裝備機位須與本體表 hero_<動作>_<DIR>.png 完全一致：正面朝向镜头（南向），全身正面；禁止鏡像其他方向、禁止改機位。
```

**② 中文反向（整段複製）**

```text
禁止：畫出完整角色、畫出角色本體/臉/頭髮/其他服裝、非裝備區有任何不透明像素、灰白棋盤格假透明、半透明像素、不同於本體表的座標或縮放、裝備飄離對應部位、遮住眼睛或臉（頭盔/面罩經標註例外除外）、破壞基線 y=518、把 128px 舊素材放大、平滑/抗鋸齒/發光/柔焦、色板外亂加色且整套不一致、幀間裝備跳位或忽大忽小、遊戲文字/水印/Logo/角標/背景/粒子/烘焙大陰影。
禁止劍脫離右手、禁止畫出原劍造成雙劍、禁止劍身出畫/彎曲/發光、禁止改握持角度
```

### English

**③ English positive (copy whole block)**

```text
[GEAR OUTPUT HARD CONSTRAINTS — all required, reject if any fail]
Task: draw an "equipment overlay" sprite sheet for an existing 2K pixel character — ONLY the equipment appears; the character body must be fully transparent. This is NOT a full character image, it is a transparent accessory layer to composite over the body.
[CANVAS] 512x576 transparent PNG per frame, true alpha 0/255 only; 8 frames in a horizontal strip -> 4096x576; fixed frame width 512.
[COORDINATES] Shares the exact per-frame coordinate system of the body sheet hero_<action>_<DIR>.png: equipment sits on the matching body part, foot baseline y=518, character content y 60..518, nothing out of canvas. Use the same-frame body sheet as the underlay.
[EQUIPMENT ONLY] All non-equipment pixels must be alpha=0; never include the occluded body, face, hair or other clothing; after compositing it must not cover the eyes or face (helmets/masks explicitly marked as exceptions).
[PALETTE] The hero 64-color locked palette (below) is the upper limit; if colors outside it are needed, the whole set (8 directions x 6 actions) must stay consistent and a separate equipment palette must be submitted.
[STYLE] Hand-drawn pixel art, discrete color steps, same pixel density as the 2K full-res sheet; cool key light from upper-left 315 degrees plus warm bounce from below; never upscale low-res assets, no smoothing/antialiasing/glow.
[PER-FRAME] All 8 frames align to the body sheet frame-by-frame (F0 to F0); joints, perspective, occlusion and motion amplitude must match; static parts (e.g. cape drape) may have fewer than 8 unique frames if explicitly noted.
[CLEAN] No text, logo, watermark, badge, background, particles or baked large shadows.

[64-COLOR LOCKED PALETTE — preferred, order irrelevant]
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

[EQUIPMENT] short sword: Straight silver blade about 4 px wide and 56 px long, gold crossguard and brown wrapped grip; right-hand grip angle aligned frame-by-frame; palette silver/gold/brown only

[MOTION ALIGNMENT] 18 fps one-shot, 8 frames: grounded horizontal push, centroid shift <=12 px; F3 is the wave-release visual frame, blade-energy only on F3/F4; bracer stays on wrist, cape sways slightly back; **must use the wave body sheet hero_attack_wave_<DIR>.png as same-frame underlay**

Hilt must land on the restored right hand of the no-sword base; swing angles F0–F7 match the original sword-bearing sheet (use it as angle reference but do not draw the original sword); never two swords

[FACING CORRECTION] Equipment camera must exactly match the body sheet hero_<action>_<DIR>.png: facing south, front view toward the viewer; never mirror another direction, never change the camera.
```

**④ English negative (copy whole block)**

```text
NEGATIVE: full character drawn, body or face or hair or other clothing included, any opaque pixel outside the equipment, fake checkerboard transparency, semi-transparent pixels, coordinates or scale differing from the body sheet, equipment floating off its body part, covering the eyes or face (except marked helmet/mask), breaking the y=518 baseline, upscaled 128px legacy assets, smoothing, antialiasing, glow, soft focus, arbitrary colors outside the palette or inconsistent across the set, equipment jitter or size flicker between frames, game text, watermark, logo, badge, background, particles, baked large shadows.
no sword leaving the right hand, no original sword drawn (no double sword), no blade out of canvas/bent/glowing, no changed grip angle
```

---

<a id="weapon-se-walk"></a>

## 7. weapon · SE · 短劍 · walk

| 項 | 值 |
|---|---|
| 參考底圖（機位/設計/對位） | `design/reference/hero_8dir_walk/hero_walk_SE.png` 同幀 |
| 輸出 | `gear_weapon_weapon_walk_SE.png`，4096×576×8 幀、64 色、基線 y=518 |

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【GEAR 輸出硬約束 — 全部滿足，缺一即退】
任務：為既有 2K 像素角色繪製「裝備覆蓋層」精靈表——畫布上只出現裝備本身，角色本體一律透明。這不是完整角色圖，是要疊到角色身上的透明配件層。
【畫布】單幀 512×576 真透明 PNG（alpha 只有 0/255）；8 幀橫排 → 4096×576；幀寬固定 512。
【座標】與角色本體表 hero_<動作>_<DIR>.png 逐幀共用座標系：裝備落在角色對應部位，腳底基準 y=518，角色內容 y 60..518，不出畫。以本體表同幀為底圖疊上去畫。
【只畫裝備】非裝備像素一律 alpha=0；不得連同被遮住的人體、臉、頭髮、其他服裝一起畫；疊上後不得遮住眼睛或臉（頭盔／面罩類明確標註例外）。
【色板】英雄 64 色鎖定色板（見下）為上限；若需色板外顏色，整組 8 向 × 6 動作必須一致並另行提交裝備色板。
【畫法】手繪像素、離散色階、與 2K 整圖同像素密度；左上 315° 冷主光＋底部暖反光；不得用低解析度舊素材放大、不得平滑/抗鋸齒/發光。
【逐幀】8 幀各自與本體表逐幀對位（F0 對 F0），關節透視遮擋動作幅度吻合；靜態配件（如披風垂墜）可少於 8 個 unique 幀但需標註。
【乾淨】無文字、Logo、水印、角標、背景、粒子特效、烘焙大陰影。

【64 色鎖定色板（優先使用，順序無意義）】
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

【裝備】短劍：銀色直劍，劍身約 4px 寬、長約 56px，金色十字護手與棕色纏柄；右手握持角度逐幀對位；只用色板內銀／金／棕階

【動作對位】11 fps 循環 8 幀：裝備隨走路相位擺動——頭部飾品微幅上下、披風/飄帶滯後半拍、護腕隨手臂前後、腿部裝備跟隨邁步；F0 與 F7 銜接一致，無跳位

劍柄必須落在無劍底板補好的右手上；挥劍 F0–F7 角度與原含劍版一致（可拿原表作角度參考但不要畫出原劍）；不得出現兩把劍

【方向校正】裝備機位須與本體表 hero_<動作>_<DIR>.png 完全一致：斜向畫面右下的 3/4 前視（東南向）；禁止鏡像其他方向、禁止改機位。
```

**② 中文反向（整段複製）**

```text
禁止：畫出完整角色、畫出角色本體/臉/頭髮/其他服裝、非裝備區有任何不透明像素、灰白棋盤格假透明、半透明像素、不同於本體表的座標或縮放、裝備飄離對應部位、遮住眼睛或臉（頭盔/面罩經標註例外除外）、破壞基線 y=518、把 128px 舊素材放大、平滑/抗鋸齒/發光/柔焦、色板外亂加色且整套不一致、幀間裝備跳位或忽大忽小、遊戲文字/水印/Logo/角標/背景/粒子/烘焙大陰影。
禁止劍脫離右手、禁止畫出原劍造成雙劍、禁止劍身出畫/彎曲/發光、禁止改握持角度
```

### English

**③ English positive (copy whole block)**

```text
[GEAR OUTPUT HARD CONSTRAINTS — all required, reject if any fail]
Task: draw an "equipment overlay" sprite sheet for an existing 2K pixel character — ONLY the equipment appears; the character body must be fully transparent. This is NOT a full character image, it is a transparent accessory layer to composite over the body.
[CANVAS] 512x576 transparent PNG per frame, true alpha 0/255 only; 8 frames in a horizontal strip -> 4096x576; fixed frame width 512.
[COORDINATES] Shares the exact per-frame coordinate system of the body sheet hero_<action>_<DIR>.png: equipment sits on the matching body part, foot baseline y=518, character content y 60..518, nothing out of canvas. Use the same-frame body sheet as the underlay.
[EQUIPMENT ONLY] All non-equipment pixels must be alpha=0; never include the occluded body, face, hair or other clothing; after compositing it must not cover the eyes or face (helmets/masks explicitly marked as exceptions).
[PALETTE] The hero 64-color locked palette (below) is the upper limit; if colors outside it are needed, the whole set (8 directions x 6 actions) must stay consistent and a separate equipment palette must be submitted.
[STYLE] Hand-drawn pixel art, discrete color steps, same pixel density as the 2K full-res sheet; cool key light from upper-left 315 degrees plus warm bounce from below; never upscale low-res assets, no smoothing/antialiasing/glow.
[PER-FRAME] All 8 frames align to the body sheet frame-by-frame (F0 to F0); joints, perspective, occlusion and motion amplitude must match; static parts (e.g. cape drape) may have fewer than 8 unique frames if explicitly noted.
[CLEAN] No text, logo, watermark, badge, background, particles or baked large shadows.

[64-COLOR LOCKED PALETTE — preferred, order irrelevant]
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

[EQUIPMENT] short sword: Straight silver blade about 4 px wide and 56 px long, gold crossguard and brown wrapped grip; right-hand grip angle aligned frame-by-frame; palette silver/gold/brown only

[MOTION ALIGNMENT] 11 fps loop, 8 frames: equipment follows the walk cycle — head accessories bob slightly, cape/ribbons lag half a beat, bracer follows arm swing, leg gear follows the stride; F0 and F7 connect seamlessly with no jump

Hilt must land on the restored right hand of the no-sword base; swing angles F0–F7 match the original sword-bearing sheet (use it as angle reference but do not draw the original sword); never two swords

[FACING CORRECTION] Equipment camera must exactly match the body sheet hero_<action>_<DIR>.png: three-quarter front view facing bottom-right (south-east); never mirror another direction, never change the camera.
```

**④ English negative (copy whole block)**

```text
NEGATIVE: full character drawn, body or face or hair or other clothing included, any opaque pixel outside the equipment, fake checkerboard transparency, semi-transparent pixels, coordinates or scale differing from the body sheet, equipment floating off its body part, covering the eyes or face (except marked helmet/mask), breaking the y=518 baseline, upscaled 128px legacy assets, smoothing, antialiasing, glow, soft focus, arbitrary colors outside the palette or inconsistent across the set, equipment jitter or size flicker between frames, game text, watermark, logo, badge, background, particles, baked large shadows.
no sword leaving the right hand, no original sword drawn (no double sword), no blade out of canvas/bent/glowing, no changed grip angle
```

---

<a id="weapon-se-idle"></a>

## 8. weapon · SE · 短劍 · idle

| 項 | 值 |
|---|---|
| 參考底圖（機位/設計/對位） | `design/reference/hero_8dir_walk/hero_idle_SE.png` 同幀 |
| 輸出 | `gear_weapon_weapon_idle_SE.png`，4096×576×8 幀、64 色、基線 y=518 |

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【GEAR 輸出硬約束 — 全部滿足，缺一即退】
任務：為既有 2K 像素角色繪製「裝備覆蓋層」精靈表——畫布上只出現裝備本身，角色本體一律透明。這不是完整角色圖，是要疊到角色身上的透明配件層。
【畫布】單幀 512×576 真透明 PNG（alpha 只有 0/255）；8 幀橫排 → 4096×576；幀寬固定 512。
【座標】與角色本體表 hero_<動作>_<DIR>.png 逐幀共用座標系：裝備落在角色對應部位，腳底基準 y=518，角色內容 y 60..518，不出畫。以本體表同幀為底圖疊上去畫。
【只畫裝備】非裝備像素一律 alpha=0；不得連同被遮住的人體、臉、頭髮、其他服裝一起畫；疊上後不得遮住眼睛或臉（頭盔／面罩類明確標註例外）。
【色板】英雄 64 色鎖定色板（見下）為上限；若需色板外顏色，整組 8 向 × 6 動作必須一致並另行提交裝備色板。
【畫法】手繪像素、離散色階、與 2K 整圖同像素密度；左上 315° 冷主光＋底部暖反光；不得用低解析度舊素材放大、不得平滑/抗鋸齒/發光。
【逐幀】8 幀各自與本體表逐幀對位（F0 對 F0），關節透視遮擋動作幅度吻合；靜態配件（如披風垂墜）可少於 8 個 unique 幀但需標註。
【乾淨】無文字、Logo、水印、角標、背景、粒子特效、烘焙大陰影。

【64 色鎖定色板（優先使用，順序無意義）】
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

【裝備】短劍：銀色直劍，劍身約 4px 寬、長約 56px，金色十字護手與棕色纏柄；右手握持角度逐幀對位；只用色板內銀／金／棕階

【動作對位】6 fps 循環 8 幀：裝備只有呼吸級微動（1–2px），質心不动；披風/飄帶末端 1px 餘擺；不得出現走路幅度

劍柄必須落在無劍底板補好的右手上；挥劍 F0–F7 角度與原含劍版一致（可拿原表作角度參考但不要畫出原劍）；不得出現兩把劍

【方向校正】裝備機位須與本體表 hero_<動作>_<DIR>.png 完全一致：斜向畫面右下的 3/4 前視（東南向）；禁止鏡像其他方向、禁止改機位。
```

**② 中文反向（整段複製）**

```text
禁止：畫出完整角色、畫出角色本體/臉/頭髮/其他服裝、非裝備區有任何不透明像素、灰白棋盤格假透明、半透明像素、不同於本體表的座標或縮放、裝備飄離對應部位、遮住眼睛或臉（頭盔/面罩經標註例外除外）、破壞基線 y=518、把 128px 舊素材放大、平滑/抗鋸齒/發光/柔焦、色板外亂加色且整套不一致、幀間裝備跳位或忽大忽小、遊戲文字/水印/Logo/角標/背景/粒子/烘焙大陰影。
禁止劍脫離右手、禁止畫出原劍造成雙劍、禁止劍身出畫/彎曲/發光、禁止改握持角度
```

### English

**③ English positive (copy whole block)**

```text
[GEAR OUTPUT HARD CONSTRAINTS — all required, reject if any fail]
Task: draw an "equipment overlay" sprite sheet for an existing 2K pixel character — ONLY the equipment appears; the character body must be fully transparent. This is NOT a full character image, it is a transparent accessory layer to composite over the body.
[CANVAS] 512x576 transparent PNG per frame, true alpha 0/255 only; 8 frames in a horizontal strip -> 4096x576; fixed frame width 512.
[COORDINATES] Shares the exact per-frame coordinate system of the body sheet hero_<action>_<DIR>.png: equipment sits on the matching body part, foot baseline y=518, character content y 60..518, nothing out of canvas. Use the same-frame body sheet as the underlay.
[EQUIPMENT ONLY] All non-equipment pixels must be alpha=0; never include the occluded body, face, hair or other clothing; after compositing it must not cover the eyes or face (helmets/masks explicitly marked as exceptions).
[PALETTE] The hero 64-color locked palette (below) is the upper limit; if colors outside it are needed, the whole set (8 directions x 6 actions) must stay consistent and a separate equipment palette must be submitted.
[STYLE] Hand-drawn pixel art, discrete color steps, same pixel density as the 2K full-res sheet; cool key light from upper-left 315 degrees plus warm bounce from below; never upscale low-res assets, no smoothing/antialiasing/glow.
[PER-FRAME] All 8 frames align to the body sheet frame-by-frame (F0 to F0); joints, perspective, occlusion and motion amplitude must match; static parts (e.g. cape drape) may have fewer than 8 unique frames if explicitly noted.
[CLEAN] No text, logo, watermark, badge, background, particles or baked large shadows.

[64-COLOR LOCKED PALETTE — preferred, order irrelevant]
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

[EQUIPMENT] short sword: Straight silver blade about 4 px wide and 56 px long, gold crossguard and brown wrapped grip; right-hand grip angle aligned frame-by-frame; palette silver/gold/brown only

[MOTION ALIGNMENT] 6 fps loop, 8 frames: equipment only breathing-level micro-motion (1–2 px), centroid fixed; 1 px residual sway at cape/ribbon tips; no walk-scale movement

Hilt must land on the restored right hand of the no-sword base; swing angles F0–F7 match the original sword-bearing sheet (use it as angle reference but do not draw the original sword); never two swords

[FACING CORRECTION] Equipment camera must exactly match the body sheet hero_<action>_<DIR>.png: three-quarter front view facing bottom-right (south-east); never mirror another direction, never change the camera.
```

**④ English negative (copy whole block)**

```text
NEGATIVE: full character drawn, body or face or hair or other clothing included, any opaque pixel outside the equipment, fake checkerboard transparency, semi-transparent pixels, coordinates or scale differing from the body sheet, equipment floating off its body part, covering the eyes or face (except marked helmet/mask), breaking the y=518 baseline, upscaled 128px legacy assets, smoothing, antialiasing, glow, soft focus, arbitrary colors outside the palette or inconsistent across the set, equipment jitter or size flicker between frames, game text, watermark, logo, badge, background, particles, baked large shadows.
no sword leaving the right hand, no original sword drawn (no double sword), no blade out of canvas/bent/glowing, no changed grip angle
```

---

<a id="weapon-se-attack"></a>

## 9. weapon · SE · 短劍 · attack

| 項 | 值 |
|---|---|
| 參考底圖（機位/設計/對位） | `design/reference/hero_8dir_walk/hero_attack_SE.png` 同幀 |
| 輸出 | `gear_weapon_weapon_attack_SE.png`，4096×576×8 幀、64 色、基線 y=518 |

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【GEAR 輸出硬約束 — 全部滿足，缺一即退】
任務：為既有 2K 像素角色繪製「裝備覆蓋層」精靈表——畫布上只出現裝備本身，角色本體一律透明。這不是完整角色圖，是要疊到角色身上的透明配件層。
【畫布】單幀 512×576 真透明 PNG（alpha 只有 0/255）；8 幀橫排 → 4096×576；幀寬固定 512。
【座標】與角色本體表 hero_<動作>_<DIR>.png 逐幀共用座標系：裝備落在角色對應部位，腳底基準 y=518，角色內容 y 60..518，不出畫。以本體表同幀為底圖疊上去畫。
【只畫裝備】非裝備像素一律 alpha=0；不得連同被遮住的人體、臉、頭髮、其他服裝一起畫；疊上後不得遮住眼睛或臉（頭盔／面罩類明確標註例外）。
【色板】英雄 64 色鎖定色板（見下）為上限；若需色板外顏色，整組 8 向 × 6 動作必須一致並另行提交裝備色板。
【畫法】手繪像素、離散色階、與 2K 整圖同像素密度；左上 315° 冷主光＋底部暖反光；不得用低解析度舊素材放大、不得平滑/抗鋸齒/發光。
【逐幀】8 幀各自與本體表逐幀對位（F0 對 F0），關節透視遮擋動作幅度吻合；靜態配件（如披風垂墜）可少於 8 個 unique 幀但需標註。
【乾淨】無文字、Logo、水印、角標、背景、粒子特效、烘焙大陰影。

【64 色鎖定色板（優先使用，順序無意義）】
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

【裝備】短劍：銀色直劍，劍身約 4px 寬、長約 56px，金色十字護手與棕色纏柄；右手握持角度逐幀對位；只用色板內銀／金／棕階

【動作對位】18 fps 單次 8 幀：後撤蓄力→舉劍→F4 前衝命中→收勢→F7 回 idle F0；護腕/護手貼持劍手不脫手不變形，披風在挥劍時向後甩；裝備不得擋住劍身

劍柄必須落在無劍底板補好的右手上；挥劍 F0–F7 角度與原含劍版一致（可拿原表作角度參考但不要畫出原劍）；不得出現兩把劍

【方向校正】裝備機位須與本體表 hero_<動作>_<DIR>.png 完全一致：斜向畫面右下的 3/4 前視（東南向）；禁止鏡像其他方向、禁止改機位。
```

**② 中文反向（整段複製）**

```text
禁止：畫出完整角色、畫出角色本體/臉/頭髮/其他服裝、非裝備區有任何不透明像素、灰白棋盤格假透明、半透明像素、不同於本體表的座標或縮放、裝備飄離對應部位、遮住眼睛或臉（頭盔/面罩經標註例外除外）、破壞基線 y=518、把 128px 舊素材放大、平滑/抗鋸齒/發光/柔焦、色板外亂加色且整套不一致、幀間裝備跳位或忽大忽小、遊戲文字/水印/Logo/角標/背景/粒子/烘焙大陰影。
禁止劍脫離右手、禁止畫出原劍造成雙劍、禁止劍身出畫/彎曲/發光、禁止改握持角度
```

### English

**③ English positive (copy whole block)**

```text
[GEAR OUTPUT HARD CONSTRAINTS — all required, reject if any fail]
Task: draw an "equipment overlay" sprite sheet for an existing 2K pixel character — ONLY the equipment appears; the character body must be fully transparent. This is NOT a full character image, it is a transparent accessory layer to composite over the body.
[CANVAS] 512x576 transparent PNG per frame, true alpha 0/255 only; 8 frames in a horizontal strip -> 4096x576; fixed frame width 512.
[COORDINATES] Shares the exact per-frame coordinate system of the body sheet hero_<action>_<DIR>.png: equipment sits on the matching body part, foot baseline y=518, character content y 60..518, nothing out of canvas. Use the same-frame body sheet as the underlay.
[EQUIPMENT ONLY] All non-equipment pixels must be alpha=0; never include the occluded body, face, hair or other clothing; after compositing it must not cover the eyes or face (helmets/masks explicitly marked as exceptions).
[PALETTE] The hero 64-color locked palette (below) is the upper limit; if colors outside it are needed, the whole set (8 directions x 6 actions) must stay consistent and a separate equipment palette must be submitted.
[STYLE] Hand-drawn pixel art, discrete color steps, same pixel density as the 2K full-res sheet; cool key light from upper-left 315 degrees plus warm bounce from below; never upscale low-res assets, no smoothing/antialiasing/glow.
[PER-FRAME] All 8 frames align to the body sheet frame-by-frame (F0 to F0); joints, perspective, occlusion and motion amplitude must match; static parts (e.g. cape drape) may have fewer than 8 unique frames if explicitly noted.
[CLEAN] No text, logo, watermark, badge, background, particles or baked large shadows.

[64-COLOR LOCKED PALETTE — preferred, order irrelevant]
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

[EQUIPMENT] short sword: Straight silver blade about 4 px wide and 56 px long, gold crossguard and brown wrapped grip; right-hand grip angle aligned frame-by-frame; palette silver/gold/brown only

[MOTION ALIGNMENT] 18 fps one-shot, 8 frames: wind-up → raise sword → F4 lunge impact → recover → F7 back to idle F0; bracer/glove sticks to the sword hand with no slip or deformation, cape sweeps back on the swing; equipment never blocks the blade

Hilt must land on the restored right hand of the no-sword base; swing angles F0–F7 match the original sword-bearing sheet (use it as angle reference but do not draw the original sword); never two swords

[FACING CORRECTION] Equipment camera must exactly match the body sheet hero_<action>_<DIR>.png: three-quarter front view facing bottom-right (south-east); never mirror another direction, never change the camera.
```

**④ English negative (copy whole block)**

```text
NEGATIVE: full character drawn, body or face or hair or other clothing included, any opaque pixel outside the equipment, fake checkerboard transparency, semi-transparent pixels, coordinates or scale differing from the body sheet, equipment floating off its body part, covering the eyes or face (except marked helmet/mask), breaking the y=518 baseline, upscaled 128px legacy assets, smoothing, antialiasing, glow, soft focus, arbitrary colors outside the palette or inconsistent across the set, equipment jitter or size flicker between frames, game text, watermark, logo, badge, background, particles, baked large shadows.
no sword leaving the right hand, no original sword drawn (no double sword), no blade out of canvas/bent/glowing, no changed grip angle
```

---

<a id="weapon-se-hurt"></a>

## 10. weapon · SE · 短劍 · hurt

| 項 | 值 |
|---|---|
| 參考底圖（機位/設計/對位） | `design/reference/hero_8dir_walk/hero_hurt_SE.png` 同幀 |
| 輸出 | `gear_weapon_weapon_hurt_SE.png`，4096×576×8 幀、64 色、基線 y=518 |

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【GEAR 輸出硬約束 — 全部滿足，缺一即退】
任務：為既有 2K 像素角色繪製「裝備覆蓋層」精靈表——畫布上只出現裝備本身，角色本體一律透明。這不是完整角色圖，是要疊到角色身上的透明配件層。
【畫布】單幀 512×576 真透明 PNG（alpha 只有 0/255）；8 幀橫排 → 4096×576；幀寬固定 512。
【座標】與角色本體表 hero_<動作>_<DIR>.png 逐幀共用座標系：裝備落在角色對應部位，腳底基準 y=518，角色內容 y 60..518，不出畫。以本體表同幀為底圖疊上去畫。
【只畫裝備】非裝備像素一律 alpha=0；不得連同被遮住的人體、臉、頭髮、其他服裝一起畫；疊上後不得遮住眼睛或臉（頭盔／面罩類明確標註例外）。
【色板】英雄 64 色鎖定色板（見下）為上限；若需色板外顏色，整組 8 向 × 6 動作必須一致並另行提交裝備色板。
【畫法】手繪像素、離散色階、與 2K 整圖同像素密度；左上 315° 冷主光＋底部暖反光；不得用低解析度舊素材放大、不得平滑/抗鋸齒/發光。
【逐幀】8 幀各自與本體表逐幀對位（F0 對 F0），關節透視遮擋動作幅度吻合；靜態配件（如披風垂墜）可少於 8 個 unique 幀但需標註。
【乾淨】無文字、Logo、水印、角標、背景、粒子特效、烘焙大陰影。

【64 色鎖定色板（優先使用，順序無意義）】
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

【裝備】短劍：銀色直劍，劍身約 4px 寬、長約 56px，金色十字護手與棕色纏柄；右手握持角度逐幀對位；只用色板內銀／金／棕階

【動作對位】12 fps 單次 8 幀：後仰→最大後仰→回正→護胸起身→歸位；頭部飾品前甩、披風隨後仰滯後、護腕貼手腕；水平質心可位移但裝備不得脫離部位

劍柄必須落在無劍底板補好的右手上；挥劍 F0–F7 角度與原含劍版一致（可拿原表作角度參考但不要畫出原劍）；不得出現兩把劍

【方向校正】裝備機位須與本體表 hero_<動作>_<DIR>.png 完全一致：斜向畫面右下的 3/4 前視（東南向）；禁止鏡像其他方向、禁止改機位。
```

**② 中文反向（整段複製）**

```text
禁止：畫出完整角色、畫出角色本體/臉/頭髮/其他服裝、非裝備區有任何不透明像素、灰白棋盤格假透明、半透明像素、不同於本體表的座標或縮放、裝備飄離對應部位、遮住眼睛或臉（頭盔/面罩經標註例外除外）、破壞基線 y=518、把 128px 舊素材放大、平滑/抗鋸齒/發光/柔焦、色板外亂加色且整套不一致、幀間裝備跳位或忽大忽小、遊戲文字/水印/Logo/角標/背景/粒子/烘焙大陰影。
禁止劍脫離右手、禁止畫出原劍造成雙劍、禁止劍身出畫/彎曲/發光、禁止改握持角度
```

### English

**③ English positive (copy whole block)**

```text
[GEAR OUTPUT HARD CONSTRAINTS — all required, reject if any fail]
Task: draw an "equipment overlay" sprite sheet for an existing 2K pixel character — ONLY the equipment appears; the character body must be fully transparent. This is NOT a full character image, it is a transparent accessory layer to composite over the body.
[CANVAS] 512x576 transparent PNG per frame, true alpha 0/255 only; 8 frames in a horizontal strip -> 4096x576; fixed frame width 512.
[COORDINATES] Shares the exact per-frame coordinate system of the body sheet hero_<action>_<DIR>.png: equipment sits on the matching body part, foot baseline y=518, character content y 60..518, nothing out of canvas. Use the same-frame body sheet as the underlay.
[EQUIPMENT ONLY] All non-equipment pixels must be alpha=0; never include the occluded body, face, hair or other clothing; after compositing it must not cover the eyes or face (helmets/masks explicitly marked as exceptions).
[PALETTE] The hero 64-color locked palette (below) is the upper limit; if colors outside it are needed, the whole set (8 directions x 6 actions) must stay consistent and a separate equipment palette must be submitted.
[STYLE] Hand-drawn pixel art, discrete color steps, same pixel density as the 2K full-res sheet; cool key light from upper-left 315 degrees plus warm bounce from below; never upscale low-res assets, no smoothing/antialiasing/glow.
[PER-FRAME] All 8 frames align to the body sheet frame-by-frame (F0 to F0); joints, perspective, occlusion and motion amplitude must match; static parts (e.g. cape drape) may have fewer than 8 unique frames if explicitly noted.
[CLEAN] No text, logo, watermark, badge, background, particles or baked large shadows.

[64-COLOR LOCKED PALETTE — preferred, order irrelevant]
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

[EQUIPMENT] short sword: Straight silver blade about 4 px wide and 56 px long, gold crossguard and brown wrapped grip; right-hand grip angle aligned frame-by-frame; palette silver/gold/brown only

[MOTION ALIGNMENT] 12 fps one-shot, 8 frames: recoil → max recoil → recover → guard-and-rise → settle; head accessories whip forward, cape lags on recoil, bracer stays on the wrist; horizontal centroid may shift but equipment never detaches

Hilt must land on the restored right hand of the no-sword base; swing angles F0–F7 match the original sword-bearing sheet (use it as angle reference but do not draw the original sword); never two swords

[FACING CORRECTION] Equipment camera must exactly match the body sheet hero_<action>_<DIR>.png: three-quarter front view facing bottom-right (south-east); never mirror another direction, never change the camera.
```

**④ English negative (copy whole block)**

```text
NEGATIVE: full character drawn, body or face or hair or other clothing included, any opaque pixel outside the equipment, fake checkerboard transparency, semi-transparent pixels, coordinates or scale differing from the body sheet, equipment floating off its body part, covering the eyes or face (except marked helmet/mask), breaking the y=518 baseline, upscaled 128px legacy assets, smoothing, antialiasing, glow, soft focus, arbitrary colors outside the palette or inconsistent across the set, equipment jitter or size flicker between frames, game text, watermark, logo, badge, background, particles, baked large shadows.
no sword leaving the right hand, no original sword drawn (no double sword), no blade out of canvas/bent/glowing, no changed grip angle
```

---

<a id="weapon-se-dead"></a>

## 11. weapon · SE · 短劍 · dead

| 項 | 值 |
|---|---|
| 參考底圖（機位/設計/對位） | `design/reference/hero_8dir_walk/hero_dead_SE.png` 同幀 |
| 輸出 | `gear_weapon_weapon_dead_SE.png`，4096×576×8 幀、64 色、基線 y=518 |

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【GEAR 輸出硬約束 — 全部滿足，缺一即退】
任務：為既有 2K 像素角色繪製「裝備覆蓋層」精靈表——畫布上只出現裝備本身，角色本體一律透明。這不是完整角色圖，是要疊到角色身上的透明配件層。
【畫布】單幀 512×576 真透明 PNG（alpha 只有 0/255）；8 幀橫排 → 4096×576；幀寬固定 512。
【座標】與角色本體表 hero_<動作>_<DIR>.png 逐幀共用座標系：裝備落在角色對應部位，腳底基準 y=518，角色內容 y 60..518，不出畫。以本體表同幀為底圖疊上去畫。
【只畫裝備】非裝備像素一律 alpha=0；不得連同被遮住的人體、臉、頭髮、其他服裝一起畫；疊上後不得遮住眼睛或臉（頭盔／面罩類明確標註例外）。
【色板】英雄 64 色鎖定色板（見下）為上限；若需色板外顏色，整組 8 向 × 6 動作必須一致並另行提交裝備色板。
【畫法】手繪像素、離散色階、與 2K 整圖同像素密度；左上 315° 冷主光＋底部暖反光；不得用低解析度舊素材放大、不得平滑/抗鋸齒/發光。
【逐幀】8 幀各自與本體表逐幀對位（F0 對 F0），關節透視遮擋動作幅度吻合；靜態配件（如披風垂墜）可少於 8 個 unique 幀但需標註。
【乾淨】無文字、Logo、水印、角標、背景、粒子特效、烘焙大陰影。

【64 色鎖定色板（優先使用，順序無意義）】
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

【裝備】短劍：銀色直劍，劍身約 4px 寬、長約 56px，金色十字護手與棕色纏柄；右手握持角度逐幀對位；只用色板內銀／金／棕階

【動作對位】10 fps 單次 8 幀：中招→跪倒→側倒→着地→躺平→F6=F7 保持；披風/飄帶鋪開貼地不穿地（最低 pixel ≤518）、頭飾不掉不漂浮、鞋底朝上時仍對位

劍柄必須落在無劍底板補好的右手上；挥劍 F0–F7 角度與原含劍版一致（可拿原表作角度參考但不要畫出原劍）；不得出現兩把劍

【方向校正】裝備機位須與本體表 hero_<動作>_<DIR>.png 完全一致：斜向畫面右下的 3/4 前視（東南向）；禁止鏡像其他方向、禁止改機位。
```

**② 中文反向（整段複製）**

```text
禁止：畫出完整角色、畫出角色本體/臉/頭髮/其他服裝、非裝備區有任何不透明像素、灰白棋盤格假透明、半透明像素、不同於本體表的座標或縮放、裝備飄離對應部位、遮住眼睛或臉（頭盔/面罩經標註例外除外）、破壞基線 y=518、把 128px 舊素材放大、平滑/抗鋸齒/發光/柔焦、色板外亂加色且整套不一致、幀間裝備跳位或忽大忽小、遊戲文字/水印/Logo/角標/背景/粒子/烘焙大陰影。
禁止劍脫離右手、禁止畫出原劍造成雙劍、禁止劍身出畫/彎曲/發光、禁止改握持角度
```

### English

**③ English positive (copy whole block)**

```text
[GEAR OUTPUT HARD CONSTRAINTS — all required, reject if any fail]
Task: draw an "equipment overlay" sprite sheet for an existing 2K pixel character — ONLY the equipment appears; the character body must be fully transparent. This is NOT a full character image, it is a transparent accessory layer to composite over the body.
[CANVAS] 512x576 transparent PNG per frame, true alpha 0/255 only; 8 frames in a horizontal strip -> 4096x576; fixed frame width 512.
[COORDINATES] Shares the exact per-frame coordinate system of the body sheet hero_<action>_<DIR>.png: equipment sits on the matching body part, foot baseline y=518, character content y 60..518, nothing out of canvas. Use the same-frame body sheet as the underlay.
[EQUIPMENT ONLY] All non-equipment pixels must be alpha=0; never include the occluded body, face, hair or other clothing; after compositing it must not cover the eyes or face (helmets/masks explicitly marked as exceptions).
[PALETTE] The hero 64-color locked palette (below) is the upper limit; if colors outside it are needed, the whole set (8 directions x 6 actions) must stay consistent and a separate equipment palette must be submitted.
[STYLE] Hand-drawn pixel art, discrete color steps, same pixel density as the 2K full-res sheet; cool key light from upper-left 315 degrees plus warm bounce from below; never upscale low-res assets, no smoothing/antialiasing/glow.
[PER-FRAME] All 8 frames align to the body sheet frame-by-frame (F0 to F0); joints, perspective, occlusion and motion amplitude must match; static parts (e.g. cape drape) may have fewer than 8 unique frames if explicitly noted.
[CLEAN] No text, logo, watermark, badge, background, particles or baked large shadows.

[64-COLOR LOCKED PALETTE — preferred, order irrelevant]
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

[EQUIPMENT] short sword: Straight silver blade about 4 px wide and 56 px long, gold crossguard and brown wrapped grip; right-hand grip angle aligned frame-by-frame; palette silver/gold/brown only

[MOTION ALIGNMENT] 10 fps one-shot, 8 frames: hit → kneel → fall sideways → impact → lie flat → F6=F7 hold; cape/ribbons spread on the ground without clipping (lowest pixel <=518), headgear stays on, shoes align even sole-up

Hilt must land on the restored right hand of the no-sword base; swing angles F0–F7 match the original sword-bearing sheet (use it as angle reference but do not draw the original sword); never two swords

[FACING CORRECTION] Equipment camera must exactly match the body sheet hero_<action>_<DIR>.png: three-quarter front view facing bottom-right (south-east); never mirror another direction, never change the camera.
```

**④ English negative (copy whole block)**

```text
NEGATIVE: full character drawn, body or face or hair or other clothing included, any opaque pixel outside the equipment, fake checkerboard transparency, semi-transparent pixels, coordinates or scale differing from the body sheet, equipment floating off its body part, covering the eyes or face (except marked helmet/mask), breaking the y=518 baseline, upscaled 128px legacy assets, smoothing, antialiasing, glow, soft focus, arbitrary colors outside the palette or inconsistent across the set, equipment jitter or size flicker between frames, game text, watermark, logo, badge, background, particles, baked large shadows.
no sword leaving the right hand, no original sword drawn (no double sword), no blade out of canvas/bent/glowing, no changed grip angle
```

---

<a id="weapon-se-attack_wave"></a>

## 12. weapon · SE · 短劍 · attack_wave ⛔ 待底圖（劍氣 body 表未提供，禁止產圖）

| 項 | 值 |
|---|---|
| 參考底圖（機位/設計/對位） | `design/reference/hero_8dir_walk/hero_attack_wave_SE.png` 同幀 |
| 輸出 | `gear_weapon_weapon_attack_wave_SE.png`，4096×576×8 幀、64 色、基線 y=518 |

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【GEAR 輸出硬約束 — 全部滿足，缺一即退】
任務：為既有 2K 像素角色繪製「裝備覆蓋層」精靈表——畫布上只出現裝備本身，角色本體一律透明。這不是完整角色圖，是要疊到角色身上的透明配件層。
【畫布】單幀 512×576 真透明 PNG（alpha 只有 0/255）；8 幀橫排 → 4096×576；幀寬固定 512。
【座標】與角色本體表 hero_<動作>_<DIR>.png 逐幀共用座標系：裝備落在角色對應部位，腳底基準 y=518，角色內容 y 60..518，不出畫。以本體表同幀為底圖疊上去畫。
【只畫裝備】非裝備像素一律 alpha=0；不得連同被遮住的人體、臉、頭髮、其他服裝一起畫；疊上後不得遮住眼睛或臉（頭盔／面罩類明確標註例外）。
【色板】英雄 64 色鎖定色板（見下）為上限；若需色板外顏色，整組 8 向 × 6 動作必須一致並另行提交裝備色板。
【畫法】手繪像素、離散色階、與 2K 整圖同像素密度；左上 315° 冷主光＋底部暖反光；不得用低解析度舊素材放大、不得平滑/抗鋸齒/發光。
【逐幀】8 幀各自與本體表逐幀對位（F0 對 F0），關節透視遮擋動作幅度吻合；靜態配件（如披風垂墜）可少於 8 個 unique 幀但需標註。
【乾淨】無文字、Logo、水印、角標、背景、粒子特效、烘焙大陰影。

【64 色鎖定色板（優先使用，順序無意義）】
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

【裝備】短劍：銀色直劍，劍身約 4px 寬、長約 56px，金色十字護手與棕色纏柄；右手握持角度逐幀對位；只用色板內銀／金／棕階

【動作對位】18 fps 單次 8 幀：站樁水平推送、質心水平位移 ≤12px；F3 劍氣脫手視覺幀，氣刃只在 F3/F4；護腕貼手腕、披風向後小幅擺；**須以劍氣 body 表 hero_attack_wave_<DIR>.png 同幀為底圖**

劍柄必須落在無劍底板補好的右手上；挥劍 F0–F7 角度與原含劍版一致（可拿原表作角度參考但不要畫出原劍）；不得出現兩把劍

【方向校正】裝備機位須與本體表 hero_<動作>_<DIR>.png 完全一致：斜向畫面右下的 3/4 前視（東南向）；禁止鏡像其他方向、禁止改機位。
```

**② 中文反向（整段複製）**

```text
禁止：畫出完整角色、畫出角色本體/臉/頭髮/其他服裝、非裝備區有任何不透明像素、灰白棋盤格假透明、半透明像素、不同於本體表的座標或縮放、裝備飄離對應部位、遮住眼睛或臉（頭盔/面罩經標註例外除外）、破壞基線 y=518、把 128px 舊素材放大、平滑/抗鋸齒/發光/柔焦、色板外亂加色且整套不一致、幀間裝備跳位或忽大忽小、遊戲文字/水印/Logo/角標/背景/粒子/烘焙大陰影。
禁止劍脫離右手、禁止畫出原劍造成雙劍、禁止劍身出畫/彎曲/發光、禁止改握持角度
```

### English

**③ English positive (copy whole block)**

```text
[GEAR OUTPUT HARD CONSTRAINTS — all required, reject if any fail]
Task: draw an "equipment overlay" sprite sheet for an existing 2K pixel character — ONLY the equipment appears; the character body must be fully transparent. This is NOT a full character image, it is a transparent accessory layer to composite over the body.
[CANVAS] 512x576 transparent PNG per frame, true alpha 0/255 only; 8 frames in a horizontal strip -> 4096x576; fixed frame width 512.
[COORDINATES] Shares the exact per-frame coordinate system of the body sheet hero_<action>_<DIR>.png: equipment sits on the matching body part, foot baseline y=518, character content y 60..518, nothing out of canvas. Use the same-frame body sheet as the underlay.
[EQUIPMENT ONLY] All non-equipment pixels must be alpha=0; never include the occluded body, face, hair or other clothing; after compositing it must not cover the eyes or face (helmets/masks explicitly marked as exceptions).
[PALETTE] The hero 64-color locked palette (below) is the upper limit; if colors outside it are needed, the whole set (8 directions x 6 actions) must stay consistent and a separate equipment palette must be submitted.
[STYLE] Hand-drawn pixel art, discrete color steps, same pixel density as the 2K full-res sheet; cool key light from upper-left 315 degrees plus warm bounce from below; never upscale low-res assets, no smoothing/antialiasing/glow.
[PER-FRAME] All 8 frames align to the body sheet frame-by-frame (F0 to F0); joints, perspective, occlusion and motion amplitude must match; static parts (e.g. cape drape) may have fewer than 8 unique frames if explicitly noted.
[CLEAN] No text, logo, watermark, badge, background, particles or baked large shadows.

[64-COLOR LOCKED PALETTE — preferred, order irrelevant]
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

[EQUIPMENT] short sword: Straight silver blade about 4 px wide and 56 px long, gold crossguard and brown wrapped grip; right-hand grip angle aligned frame-by-frame; palette silver/gold/brown only

[MOTION ALIGNMENT] 18 fps one-shot, 8 frames: grounded horizontal push, centroid shift <=12 px; F3 is the wave-release visual frame, blade-energy only on F3/F4; bracer stays on wrist, cape sways slightly back; **must use the wave body sheet hero_attack_wave_<DIR>.png as same-frame underlay**

Hilt must land on the restored right hand of the no-sword base; swing angles F0–F7 match the original sword-bearing sheet (use it as angle reference but do not draw the original sword); never two swords

[FACING CORRECTION] Equipment camera must exactly match the body sheet hero_<action>_<DIR>.png: three-quarter front view facing bottom-right (south-east); never mirror another direction, never change the camera.
```

**④ English negative (copy whole block)**

```text
NEGATIVE: full character drawn, body or face or hair or other clothing included, any opaque pixel outside the equipment, fake checkerboard transparency, semi-transparent pixels, coordinates or scale differing from the body sheet, equipment floating off its body part, covering the eyes or face (except marked helmet/mask), breaking the y=518 baseline, upscaled 128px legacy assets, smoothing, antialiasing, glow, soft focus, arbitrary colors outside the palette or inconsistent across the set, equipment jitter or size flicker between frames, game text, watermark, logo, badge, background, particles, baked large shadows.
no sword leaving the right hand, no original sword drawn (no double sword), no blade out of canvas/bent/glowing, no changed grip angle
```

---

<a id="weapon-e-walk"></a>

## 13. weapon · E · 短劍 · walk

| 項 | 值 |
|---|---|
| 參考底圖（機位/設計/對位） | `design/reference/hero_8dir_walk/hero_walk_E.png` 同幀 |
| 輸出 | `gear_weapon_weapon_walk_E.png`，4096×576×8 幀、64 色、基線 y=518 |

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【GEAR 輸出硬約束 — 全部滿足，缺一即退】
任務：為既有 2K 像素角色繪製「裝備覆蓋層」精靈表——畫布上只出現裝備本身，角色本體一律透明。這不是完整角色圖，是要疊到角色身上的透明配件層。
【畫布】單幀 512×576 真透明 PNG（alpha 只有 0/255）；8 幀橫排 → 4096×576；幀寬固定 512。
【座標】與角色本體表 hero_<動作>_<DIR>.png 逐幀共用座標系：裝備落在角色對應部位，腳底基準 y=518，角色內容 y 60..518，不出畫。以本體表同幀為底圖疊上去畫。
【只畫裝備】非裝備像素一律 alpha=0；不得連同被遮住的人體、臉、頭髮、其他服裝一起畫；疊上後不得遮住眼睛或臉（頭盔／面罩類明確標註例外）。
【色板】英雄 64 色鎖定色板（見下）為上限；若需色板外顏色，整組 8 向 × 6 動作必須一致並另行提交裝備色板。
【畫法】手繪像素、離散色階、與 2K 整圖同像素密度；左上 315° 冷主光＋底部暖反光；不得用低解析度舊素材放大、不得平滑/抗鋸齒/發光。
【逐幀】8 幀各自與本體表逐幀對位（F0 對 F0），關節透視遮擋動作幅度吻合；靜態配件（如披風垂墜）可少於 8 個 unique 幀但需標註。
【乾淨】無文字、Logo、水印、角標、背景、粒子特效、烘焙大陰影。

【64 色鎖定色板（優先使用，順序無意義）】
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

【裝備】短劍：銀色直劍，劍身約 4px 寬、長約 56px，金色十字護手與棕色纏柄；右手握持角度逐幀對位；只用色板內銀／金／棕階

【動作對位】11 fps 循環 8 幀：裝備隨走路相位擺動——頭部飾品微幅上下、披風/飄帶滯後半拍、護腕隨手臂前後、腿部裝備跟隨邁步；F0 與 F7 銜接一致，無跳位

劍柄必須落在無劍底板補好的右手上；挥劍 F0–F7 角度與原含劍版一致（可拿原表作角度參考但不要畫出原劍）；不得出現兩把劍

【方向校正】裝備機位須與本體表 hero_<動作>_<DIR>.png 完全一致：畫面右側的正側面（朝右，東向）；禁止鏡像其他方向、禁止改機位。
```

**② 中文反向（整段複製）**

```text
禁止：畫出完整角色、畫出角色本體/臉/頭髮/其他服裝、非裝備區有任何不透明像素、灰白棋盤格假透明、半透明像素、不同於本體表的座標或縮放、裝備飄離對應部位、遮住眼睛或臉（頭盔/面罩經標註例外除外）、破壞基線 y=518、把 128px 舊素材放大、平滑/抗鋸齒/發光/柔焦、色板外亂加色且整套不一致、幀間裝備跳位或忽大忽小、遊戲文字/水印/Logo/角標/背景/粒子/烘焙大陰影。
禁止劍脫離右手、禁止畫出原劍造成雙劍、禁止劍身出畫/彎曲/發光、禁止改握持角度
```

### English

**③ English positive (copy whole block)**

```text
[GEAR OUTPUT HARD CONSTRAINTS — all required, reject if any fail]
Task: draw an "equipment overlay" sprite sheet for an existing 2K pixel character — ONLY the equipment appears; the character body must be fully transparent. This is NOT a full character image, it is a transparent accessory layer to composite over the body.
[CANVAS] 512x576 transparent PNG per frame, true alpha 0/255 only; 8 frames in a horizontal strip -> 4096x576; fixed frame width 512.
[COORDINATES] Shares the exact per-frame coordinate system of the body sheet hero_<action>_<DIR>.png: equipment sits on the matching body part, foot baseline y=518, character content y 60..518, nothing out of canvas. Use the same-frame body sheet as the underlay.
[EQUIPMENT ONLY] All non-equipment pixels must be alpha=0; never include the occluded body, face, hair or other clothing; after compositing it must not cover the eyes or face (helmets/masks explicitly marked as exceptions).
[PALETTE] The hero 64-color locked palette (below) is the upper limit; if colors outside it are needed, the whole set (8 directions x 6 actions) must stay consistent and a separate equipment palette must be submitted.
[STYLE] Hand-drawn pixel art, discrete color steps, same pixel density as the 2K full-res sheet; cool key light from upper-left 315 degrees plus warm bounce from below; never upscale low-res assets, no smoothing/antialiasing/glow.
[PER-FRAME] All 8 frames align to the body sheet frame-by-frame (F0 to F0); joints, perspective, occlusion and motion amplitude must match; static parts (e.g. cape drape) may have fewer than 8 unique frames if explicitly noted.
[CLEAN] No text, logo, watermark, badge, background, particles or baked large shadows.

[64-COLOR LOCKED PALETTE — preferred, order irrelevant]
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

[EQUIPMENT] short sword: Straight silver blade about 4 px wide and 56 px long, gold crossguard and brown wrapped grip; right-hand grip angle aligned frame-by-frame; palette silver/gold/brown only

[MOTION ALIGNMENT] 11 fps loop, 8 frames: equipment follows the walk cycle — head accessories bob slightly, cape/ribbons lag half a beat, bracer follows arm swing, leg gear follows the stride; F0 and F7 connect seamlessly with no jump

Hilt must land on the restored right hand of the no-sword base; swing angles F0–F7 match the original sword-bearing sheet (use it as angle reference but do not draw the original sword); never two swords

[FACING CORRECTION] Equipment camera must exactly match the body sheet hero_<action>_<DIR>.png: right-side profile facing right (east); never mirror another direction, never change the camera.
```

**④ English negative (copy whole block)**

```text
NEGATIVE: full character drawn, body or face or hair or other clothing included, any opaque pixel outside the equipment, fake checkerboard transparency, semi-transparent pixels, coordinates or scale differing from the body sheet, equipment floating off its body part, covering the eyes or face (except marked helmet/mask), breaking the y=518 baseline, upscaled 128px legacy assets, smoothing, antialiasing, glow, soft focus, arbitrary colors outside the palette or inconsistent across the set, equipment jitter or size flicker between frames, game text, watermark, logo, badge, background, particles, baked large shadows.
no sword leaving the right hand, no original sword drawn (no double sword), no blade out of canvas/bent/glowing, no changed grip angle
```

---

<a id="weapon-e-idle"></a>

## 14. weapon · E · 短劍 · idle

| 項 | 值 |
|---|---|
| 參考底圖（機位/設計/對位） | `design/reference/hero_8dir_walk/hero_idle_E.png` 同幀 |
| 輸出 | `gear_weapon_weapon_idle_E.png`，4096×576×8 幀、64 色、基線 y=518 |

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【GEAR 輸出硬約束 — 全部滿足，缺一即退】
任務：為既有 2K 像素角色繪製「裝備覆蓋層」精靈表——畫布上只出現裝備本身，角色本體一律透明。這不是完整角色圖，是要疊到角色身上的透明配件層。
【畫布】單幀 512×576 真透明 PNG（alpha 只有 0/255）；8 幀橫排 → 4096×576；幀寬固定 512。
【座標】與角色本體表 hero_<動作>_<DIR>.png 逐幀共用座標系：裝備落在角色對應部位，腳底基準 y=518，角色內容 y 60..518，不出畫。以本體表同幀為底圖疊上去畫。
【只畫裝備】非裝備像素一律 alpha=0；不得連同被遮住的人體、臉、頭髮、其他服裝一起畫；疊上後不得遮住眼睛或臉（頭盔／面罩類明確標註例外）。
【色板】英雄 64 色鎖定色板（見下）為上限；若需色板外顏色，整組 8 向 × 6 動作必須一致並另行提交裝備色板。
【畫法】手繪像素、離散色階、與 2K 整圖同像素密度；左上 315° 冷主光＋底部暖反光；不得用低解析度舊素材放大、不得平滑/抗鋸齒/發光。
【逐幀】8 幀各自與本體表逐幀對位（F0 對 F0），關節透視遮擋動作幅度吻合；靜態配件（如披風垂墜）可少於 8 個 unique 幀但需標註。
【乾淨】無文字、Logo、水印、角標、背景、粒子特效、烘焙大陰影。

【64 色鎖定色板（優先使用，順序無意義）】
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

【裝備】短劍：銀色直劍，劍身約 4px 寬、長約 56px，金色十字護手與棕色纏柄；右手握持角度逐幀對位；只用色板內銀／金／棕階

【動作對位】6 fps 循環 8 幀：裝備只有呼吸級微動（1–2px），質心不动；披風/飄帶末端 1px 餘擺；不得出現走路幅度

劍柄必須落在無劍底板補好的右手上；挥劍 F0–F7 角度與原含劍版一致（可拿原表作角度參考但不要畫出原劍）；不得出現兩把劍

【方向校正】裝備機位須與本體表 hero_<動作>_<DIR>.png 完全一致：畫面右側的正側面（朝右，東向）；禁止鏡像其他方向、禁止改機位。
```

**② 中文反向（整段複製）**

```text
禁止：畫出完整角色、畫出角色本體/臉/頭髮/其他服裝、非裝備區有任何不透明像素、灰白棋盤格假透明、半透明像素、不同於本體表的座標或縮放、裝備飄離對應部位、遮住眼睛或臉（頭盔/面罩經標註例外除外）、破壞基線 y=518、把 128px 舊素材放大、平滑/抗鋸齒/發光/柔焦、色板外亂加色且整套不一致、幀間裝備跳位或忽大忽小、遊戲文字/水印/Logo/角標/背景/粒子/烘焙大陰影。
禁止劍脫離右手、禁止畫出原劍造成雙劍、禁止劍身出畫/彎曲/發光、禁止改握持角度
```

### English

**③ English positive (copy whole block)**

```text
[GEAR OUTPUT HARD CONSTRAINTS — all required, reject if any fail]
Task: draw an "equipment overlay" sprite sheet for an existing 2K pixel character — ONLY the equipment appears; the character body must be fully transparent. This is NOT a full character image, it is a transparent accessory layer to composite over the body.
[CANVAS] 512x576 transparent PNG per frame, true alpha 0/255 only; 8 frames in a horizontal strip -> 4096x576; fixed frame width 512.
[COORDINATES] Shares the exact per-frame coordinate system of the body sheet hero_<action>_<DIR>.png: equipment sits on the matching body part, foot baseline y=518, character content y 60..518, nothing out of canvas. Use the same-frame body sheet as the underlay.
[EQUIPMENT ONLY] All non-equipment pixels must be alpha=0; never include the occluded body, face, hair or other clothing; after compositing it must not cover the eyes or face (helmets/masks explicitly marked as exceptions).
[PALETTE] The hero 64-color locked palette (below) is the upper limit; if colors outside it are needed, the whole set (8 directions x 6 actions) must stay consistent and a separate equipment palette must be submitted.
[STYLE] Hand-drawn pixel art, discrete color steps, same pixel density as the 2K full-res sheet; cool key light from upper-left 315 degrees plus warm bounce from below; never upscale low-res assets, no smoothing/antialiasing/glow.
[PER-FRAME] All 8 frames align to the body sheet frame-by-frame (F0 to F0); joints, perspective, occlusion and motion amplitude must match; static parts (e.g. cape drape) may have fewer than 8 unique frames if explicitly noted.
[CLEAN] No text, logo, watermark, badge, background, particles or baked large shadows.

[64-COLOR LOCKED PALETTE — preferred, order irrelevant]
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

[EQUIPMENT] short sword: Straight silver blade about 4 px wide and 56 px long, gold crossguard and brown wrapped grip; right-hand grip angle aligned frame-by-frame; palette silver/gold/brown only

[MOTION ALIGNMENT] 6 fps loop, 8 frames: equipment only breathing-level micro-motion (1–2 px), centroid fixed; 1 px residual sway at cape/ribbon tips; no walk-scale movement

Hilt must land on the restored right hand of the no-sword base; swing angles F0–F7 match the original sword-bearing sheet (use it as angle reference but do not draw the original sword); never two swords

[FACING CORRECTION] Equipment camera must exactly match the body sheet hero_<action>_<DIR>.png: right-side profile facing right (east); never mirror another direction, never change the camera.
```

**④ English negative (copy whole block)**

```text
NEGATIVE: full character drawn, body or face or hair or other clothing included, any opaque pixel outside the equipment, fake checkerboard transparency, semi-transparent pixels, coordinates or scale differing from the body sheet, equipment floating off its body part, covering the eyes or face (except marked helmet/mask), breaking the y=518 baseline, upscaled 128px legacy assets, smoothing, antialiasing, glow, soft focus, arbitrary colors outside the palette or inconsistent across the set, equipment jitter or size flicker between frames, game text, watermark, logo, badge, background, particles, baked large shadows.
no sword leaving the right hand, no original sword drawn (no double sword), no blade out of canvas/bent/glowing, no changed grip angle
```

---

<a id="weapon-e-attack"></a>

## 15. weapon · E · 短劍 · attack

| 項 | 值 |
|---|---|
| 參考底圖（機位/設計/對位） | `design/reference/hero_8dir_walk/hero_attack_E.png` 同幀 |
| 輸出 | `gear_weapon_weapon_attack_E.png`，4096×576×8 幀、64 色、基線 y=518 |

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【GEAR 輸出硬約束 — 全部滿足，缺一即退】
任務：為既有 2K 像素角色繪製「裝備覆蓋層」精靈表——畫布上只出現裝備本身，角色本體一律透明。這不是完整角色圖，是要疊到角色身上的透明配件層。
【畫布】單幀 512×576 真透明 PNG（alpha 只有 0/255）；8 幀橫排 → 4096×576；幀寬固定 512。
【座標】與角色本體表 hero_<動作>_<DIR>.png 逐幀共用座標系：裝備落在角色對應部位，腳底基準 y=518，角色內容 y 60..518，不出畫。以本體表同幀為底圖疊上去畫。
【只畫裝備】非裝備像素一律 alpha=0；不得連同被遮住的人體、臉、頭髮、其他服裝一起畫；疊上後不得遮住眼睛或臉（頭盔／面罩類明確標註例外）。
【色板】英雄 64 色鎖定色板（見下）為上限；若需色板外顏色，整組 8 向 × 6 動作必須一致並另行提交裝備色板。
【畫法】手繪像素、離散色階、與 2K 整圖同像素密度；左上 315° 冷主光＋底部暖反光；不得用低解析度舊素材放大、不得平滑/抗鋸齒/發光。
【逐幀】8 幀各自與本體表逐幀對位（F0 對 F0），關節透視遮擋動作幅度吻合；靜態配件（如披風垂墜）可少於 8 個 unique 幀但需標註。
【乾淨】無文字、Logo、水印、角標、背景、粒子特效、烘焙大陰影。

【64 色鎖定色板（優先使用，順序無意義）】
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

【裝備】短劍：銀色直劍，劍身約 4px 寬、長約 56px，金色十字護手與棕色纏柄；右手握持角度逐幀對位；只用色板內銀／金／棕階

【動作對位】18 fps 單次 8 幀：後撤蓄力→舉劍→F4 前衝命中→收勢→F7 回 idle F0；護腕/護手貼持劍手不脫手不變形，披風在挥劍時向後甩；裝備不得擋住劍身

劍柄必須落在無劍底板補好的右手上；挥劍 F0–F7 角度與原含劍版一致（可拿原表作角度參考但不要畫出原劍）；不得出現兩把劍

【方向校正】裝備機位須與本體表 hero_<動作>_<DIR>.png 完全一致：畫面右側的正側面（朝右，東向）；禁止鏡像其他方向、禁止改機位。
```

**② 中文反向（整段複製）**

```text
禁止：畫出完整角色、畫出角色本體/臉/頭髮/其他服裝、非裝備區有任何不透明像素、灰白棋盤格假透明、半透明像素、不同於本體表的座標或縮放、裝備飄離對應部位、遮住眼睛或臉（頭盔/面罩經標註例外除外）、破壞基線 y=518、把 128px 舊素材放大、平滑/抗鋸齒/發光/柔焦、色板外亂加色且整套不一致、幀間裝備跳位或忽大忽小、遊戲文字/水印/Logo/角標/背景/粒子/烘焙大陰影。
禁止劍脫離右手、禁止畫出原劍造成雙劍、禁止劍身出畫/彎曲/發光、禁止改握持角度
```

### English

**③ English positive (copy whole block)**

```text
[GEAR OUTPUT HARD CONSTRAINTS — all required, reject if any fail]
Task: draw an "equipment overlay" sprite sheet for an existing 2K pixel character — ONLY the equipment appears; the character body must be fully transparent. This is NOT a full character image, it is a transparent accessory layer to composite over the body.
[CANVAS] 512x576 transparent PNG per frame, true alpha 0/255 only; 8 frames in a horizontal strip -> 4096x576; fixed frame width 512.
[COORDINATES] Shares the exact per-frame coordinate system of the body sheet hero_<action>_<DIR>.png: equipment sits on the matching body part, foot baseline y=518, character content y 60..518, nothing out of canvas. Use the same-frame body sheet as the underlay.
[EQUIPMENT ONLY] All non-equipment pixels must be alpha=0; never include the occluded body, face, hair or other clothing; after compositing it must not cover the eyes or face (helmets/masks explicitly marked as exceptions).
[PALETTE] The hero 64-color locked palette (below) is the upper limit; if colors outside it are needed, the whole set (8 directions x 6 actions) must stay consistent and a separate equipment palette must be submitted.
[STYLE] Hand-drawn pixel art, discrete color steps, same pixel density as the 2K full-res sheet; cool key light from upper-left 315 degrees plus warm bounce from below; never upscale low-res assets, no smoothing/antialiasing/glow.
[PER-FRAME] All 8 frames align to the body sheet frame-by-frame (F0 to F0); joints, perspective, occlusion and motion amplitude must match; static parts (e.g. cape drape) may have fewer than 8 unique frames if explicitly noted.
[CLEAN] No text, logo, watermark, badge, background, particles or baked large shadows.

[64-COLOR LOCKED PALETTE — preferred, order irrelevant]
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

[EQUIPMENT] short sword: Straight silver blade about 4 px wide and 56 px long, gold crossguard and brown wrapped grip; right-hand grip angle aligned frame-by-frame; palette silver/gold/brown only

[MOTION ALIGNMENT] 18 fps one-shot, 8 frames: wind-up → raise sword → F4 lunge impact → recover → F7 back to idle F0; bracer/glove sticks to the sword hand with no slip or deformation, cape sweeps back on the swing; equipment never blocks the blade

Hilt must land on the restored right hand of the no-sword base; swing angles F0–F7 match the original sword-bearing sheet (use it as angle reference but do not draw the original sword); never two swords

[FACING CORRECTION] Equipment camera must exactly match the body sheet hero_<action>_<DIR>.png: right-side profile facing right (east); never mirror another direction, never change the camera.
```

**④ English negative (copy whole block)**

```text
NEGATIVE: full character drawn, body or face or hair or other clothing included, any opaque pixel outside the equipment, fake checkerboard transparency, semi-transparent pixels, coordinates or scale differing from the body sheet, equipment floating off its body part, covering the eyes or face (except marked helmet/mask), breaking the y=518 baseline, upscaled 128px legacy assets, smoothing, antialiasing, glow, soft focus, arbitrary colors outside the palette or inconsistent across the set, equipment jitter or size flicker between frames, game text, watermark, logo, badge, background, particles, baked large shadows.
no sword leaving the right hand, no original sword drawn (no double sword), no blade out of canvas/bent/glowing, no changed grip angle
```

---

<a id="weapon-e-hurt"></a>

## 16. weapon · E · 短劍 · hurt

| 項 | 值 |
|---|---|
| 參考底圖（機位/設計/對位） | `design/reference/hero_8dir_walk/hero_hurt_E.png` 同幀 |
| 輸出 | `gear_weapon_weapon_hurt_E.png`，4096×576×8 幀、64 色、基線 y=518 |

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【GEAR 輸出硬約束 — 全部滿足，缺一即退】
任務：為既有 2K 像素角色繪製「裝備覆蓋層」精靈表——畫布上只出現裝備本身，角色本體一律透明。這不是完整角色圖，是要疊到角色身上的透明配件層。
【畫布】單幀 512×576 真透明 PNG（alpha 只有 0/255）；8 幀橫排 → 4096×576；幀寬固定 512。
【座標】與角色本體表 hero_<動作>_<DIR>.png 逐幀共用座標系：裝備落在角色對應部位，腳底基準 y=518，角色內容 y 60..518，不出畫。以本體表同幀為底圖疊上去畫。
【只畫裝備】非裝備像素一律 alpha=0；不得連同被遮住的人體、臉、頭髮、其他服裝一起畫；疊上後不得遮住眼睛或臉（頭盔／面罩類明確標註例外）。
【色板】英雄 64 色鎖定色板（見下）為上限；若需色板外顏色，整組 8 向 × 6 動作必須一致並另行提交裝備色板。
【畫法】手繪像素、離散色階、與 2K 整圖同像素密度；左上 315° 冷主光＋底部暖反光；不得用低解析度舊素材放大、不得平滑/抗鋸齒/發光。
【逐幀】8 幀各自與本體表逐幀對位（F0 對 F0），關節透視遮擋動作幅度吻合；靜態配件（如披風垂墜）可少於 8 個 unique 幀但需標註。
【乾淨】無文字、Logo、水印、角標、背景、粒子特效、烘焙大陰影。

【64 色鎖定色板（優先使用，順序無意義）】
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

【裝備】短劍：銀色直劍，劍身約 4px 寬、長約 56px，金色十字護手與棕色纏柄；右手握持角度逐幀對位；只用色板內銀／金／棕階

【動作對位】12 fps 單次 8 幀：後仰→最大後仰→回正→護胸起身→歸位；頭部飾品前甩、披風隨後仰滯後、護腕貼手腕；水平質心可位移但裝備不得脫離部位

劍柄必須落在無劍底板補好的右手上；挥劍 F0–F7 角度與原含劍版一致（可拿原表作角度參考但不要畫出原劍）；不得出現兩把劍

【方向校正】裝備機位須與本體表 hero_<動作>_<DIR>.png 完全一致：畫面右側的正側面（朝右，東向）；禁止鏡像其他方向、禁止改機位。
```

**② 中文反向（整段複製）**

```text
禁止：畫出完整角色、畫出角色本體/臉/頭髮/其他服裝、非裝備區有任何不透明像素、灰白棋盤格假透明、半透明像素、不同於本體表的座標或縮放、裝備飄離對應部位、遮住眼睛或臉（頭盔/面罩經標註例外除外）、破壞基線 y=518、把 128px 舊素材放大、平滑/抗鋸齒/發光/柔焦、色板外亂加色且整套不一致、幀間裝備跳位或忽大忽小、遊戲文字/水印/Logo/角標/背景/粒子/烘焙大陰影。
禁止劍脫離右手、禁止畫出原劍造成雙劍、禁止劍身出畫/彎曲/發光、禁止改握持角度
```

### English

**③ English positive (copy whole block)**

```text
[GEAR OUTPUT HARD CONSTRAINTS — all required, reject if any fail]
Task: draw an "equipment overlay" sprite sheet for an existing 2K pixel character — ONLY the equipment appears; the character body must be fully transparent. This is NOT a full character image, it is a transparent accessory layer to composite over the body.
[CANVAS] 512x576 transparent PNG per frame, true alpha 0/255 only; 8 frames in a horizontal strip -> 4096x576; fixed frame width 512.
[COORDINATES] Shares the exact per-frame coordinate system of the body sheet hero_<action>_<DIR>.png: equipment sits on the matching body part, foot baseline y=518, character content y 60..518, nothing out of canvas. Use the same-frame body sheet as the underlay.
[EQUIPMENT ONLY] All non-equipment pixels must be alpha=0; never include the occluded body, face, hair or other clothing; after compositing it must not cover the eyes or face (helmets/masks explicitly marked as exceptions).
[PALETTE] The hero 64-color locked palette (below) is the upper limit; if colors outside it are needed, the whole set (8 directions x 6 actions) must stay consistent and a separate equipment palette must be submitted.
[STYLE] Hand-drawn pixel art, discrete color steps, same pixel density as the 2K full-res sheet; cool key light from upper-left 315 degrees plus warm bounce from below; never upscale low-res assets, no smoothing/antialiasing/glow.
[PER-FRAME] All 8 frames align to the body sheet frame-by-frame (F0 to F0); joints, perspective, occlusion and motion amplitude must match; static parts (e.g. cape drape) may have fewer than 8 unique frames if explicitly noted.
[CLEAN] No text, logo, watermark, badge, background, particles or baked large shadows.

[64-COLOR LOCKED PALETTE — preferred, order irrelevant]
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

[EQUIPMENT] short sword: Straight silver blade about 4 px wide and 56 px long, gold crossguard and brown wrapped grip; right-hand grip angle aligned frame-by-frame; palette silver/gold/brown only

[MOTION ALIGNMENT] 12 fps one-shot, 8 frames: recoil → max recoil → recover → guard-and-rise → settle; head accessories whip forward, cape lags on recoil, bracer stays on the wrist; horizontal centroid may shift but equipment never detaches

Hilt must land on the restored right hand of the no-sword base; swing angles F0–F7 match the original sword-bearing sheet (use it as angle reference but do not draw the original sword); never two swords

[FACING CORRECTION] Equipment camera must exactly match the body sheet hero_<action>_<DIR>.png: right-side profile facing right (east); never mirror another direction, never change the camera.
```

**④ English negative (copy whole block)**

```text
NEGATIVE: full character drawn, body or face or hair or other clothing included, any opaque pixel outside the equipment, fake checkerboard transparency, semi-transparent pixels, coordinates or scale differing from the body sheet, equipment floating off its body part, covering the eyes or face (except marked helmet/mask), breaking the y=518 baseline, upscaled 128px legacy assets, smoothing, antialiasing, glow, soft focus, arbitrary colors outside the palette or inconsistent across the set, equipment jitter or size flicker between frames, game text, watermark, logo, badge, background, particles, baked large shadows.
no sword leaving the right hand, no original sword drawn (no double sword), no blade out of canvas/bent/glowing, no changed grip angle
```

---

<a id="weapon-e-dead"></a>

## 17. weapon · E · 短劍 · dead

| 項 | 值 |
|---|---|
| 參考底圖（機位/設計/對位） | `design/reference/hero_8dir_walk/hero_dead_E.png` 同幀 |
| 輸出 | `gear_weapon_weapon_dead_E.png`，4096×576×8 幀、64 色、基線 y=518 |

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【GEAR 輸出硬約束 — 全部滿足，缺一即退】
任務：為既有 2K 像素角色繪製「裝備覆蓋層」精靈表——畫布上只出現裝備本身，角色本體一律透明。這不是完整角色圖，是要疊到角色身上的透明配件層。
【畫布】單幀 512×576 真透明 PNG（alpha 只有 0/255）；8 幀橫排 → 4096×576；幀寬固定 512。
【座標】與角色本體表 hero_<動作>_<DIR>.png 逐幀共用座標系：裝備落在角色對應部位，腳底基準 y=518，角色內容 y 60..518，不出畫。以本體表同幀為底圖疊上去畫。
【只畫裝備】非裝備像素一律 alpha=0；不得連同被遮住的人體、臉、頭髮、其他服裝一起畫；疊上後不得遮住眼睛或臉（頭盔／面罩類明確標註例外）。
【色板】英雄 64 色鎖定色板（見下）為上限；若需色板外顏色，整組 8 向 × 6 動作必須一致並另行提交裝備色板。
【畫法】手繪像素、離散色階、與 2K 整圖同像素密度；左上 315° 冷主光＋底部暖反光；不得用低解析度舊素材放大、不得平滑/抗鋸齒/發光。
【逐幀】8 幀各自與本體表逐幀對位（F0 對 F0），關節透視遮擋動作幅度吻合；靜態配件（如披風垂墜）可少於 8 個 unique 幀但需標註。
【乾淨】無文字、Logo、水印、角標、背景、粒子特效、烘焙大陰影。

【64 色鎖定色板（優先使用，順序無意義）】
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

【裝備】短劍：銀色直劍，劍身約 4px 寬、長約 56px，金色十字護手與棕色纏柄；右手握持角度逐幀對位；只用色板內銀／金／棕階

【動作對位】10 fps 單次 8 幀：中招→跪倒→側倒→着地→躺平→F6=F7 保持；披風/飄帶鋪開貼地不穿地（最低 pixel ≤518）、頭飾不掉不漂浮、鞋底朝上時仍對位

劍柄必須落在無劍底板補好的右手上；挥劍 F0–F7 角度與原含劍版一致（可拿原表作角度參考但不要畫出原劍）；不得出現兩把劍

【方向校正】裝備機位須與本體表 hero_<動作>_<DIR>.png 完全一致：畫面右側的正側面（朝右，東向）；禁止鏡像其他方向、禁止改機位。
```

**② 中文反向（整段複製）**

```text
禁止：畫出完整角色、畫出角色本體/臉/頭髮/其他服裝、非裝備區有任何不透明像素、灰白棋盤格假透明、半透明像素、不同於本體表的座標或縮放、裝備飄離對應部位、遮住眼睛或臉（頭盔/面罩經標註例外除外）、破壞基線 y=518、把 128px 舊素材放大、平滑/抗鋸齒/發光/柔焦、色板外亂加色且整套不一致、幀間裝備跳位或忽大忽小、遊戲文字/水印/Logo/角標/背景/粒子/烘焙大陰影。
禁止劍脫離右手、禁止畫出原劍造成雙劍、禁止劍身出畫/彎曲/發光、禁止改握持角度
```

### English

**③ English positive (copy whole block)**

```text
[GEAR OUTPUT HARD CONSTRAINTS — all required, reject if any fail]
Task: draw an "equipment overlay" sprite sheet for an existing 2K pixel character — ONLY the equipment appears; the character body must be fully transparent. This is NOT a full character image, it is a transparent accessory layer to composite over the body.
[CANVAS] 512x576 transparent PNG per frame, true alpha 0/255 only; 8 frames in a horizontal strip -> 4096x576; fixed frame width 512.
[COORDINATES] Shares the exact per-frame coordinate system of the body sheet hero_<action>_<DIR>.png: equipment sits on the matching body part, foot baseline y=518, character content y 60..518, nothing out of canvas. Use the same-frame body sheet as the underlay.
[EQUIPMENT ONLY] All non-equipment pixels must be alpha=0; never include the occluded body, face, hair or other clothing; after compositing it must not cover the eyes or face (helmets/masks explicitly marked as exceptions).
[PALETTE] The hero 64-color locked palette (below) is the upper limit; if colors outside it are needed, the whole set (8 directions x 6 actions) must stay consistent and a separate equipment palette must be submitted.
[STYLE] Hand-drawn pixel art, discrete color steps, same pixel density as the 2K full-res sheet; cool key light from upper-left 315 degrees plus warm bounce from below; never upscale low-res assets, no smoothing/antialiasing/glow.
[PER-FRAME] All 8 frames align to the body sheet frame-by-frame (F0 to F0); joints, perspective, occlusion and motion amplitude must match; static parts (e.g. cape drape) may have fewer than 8 unique frames if explicitly noted.
[CLEAN] No text, logo, watermark, badge, background, particles or baked large shadows.

[64-COLOR LOCKED PALETTE — preferred, order irrelevant]
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

[EQUIPMENT] short sword: Straight silver blade about 4 px wide and 56 px long, gold crossguard and brown wrapped grip; right-hand grip angle aligned frame-by-frame; palette silver/gold/brown only

[MOTION ALIGNMENT] 10 fps one-shot, 8 frames: hit → kneel → fall sideways → impact → lie flat → F6=F7 hold; cape/ribbons spread on the ground without clipping (lowest pixel <=518), headgear stays on, shoes align even sole-up

Hilt must land on the restored right hand of the no-sword base; swing angles F0–F7 match the original sword-bearing sheet (use it as angle reference but do not draw the original sword); never two swords

[FACING CORRECTION] Equipment camera must exactly match the body sheet hero_<action>_<DIR>.png: right-side profile facing right (east); never mirror another direction, never change the camera.
```

**④ English negative (copy whole block)**

```text
NEGATIVE: full character drawn, body or face or hair or other clothing included, any opaque pixel outside the equipment, fake checkerboard transparency, semi-transparent pixels, coordinates or scale differing from the body sheet, equipment floating off its body part, covering the eyes or face (except marked helmet/mask), breaking the y=518 baseline, upscaled 128px legacy assets, smoothing, antialiasing, glow, soft focus, arbitrary colors outside the palette or inconsistent across the set, equipment jitter or size flicker between frames, game text, watermark, logo, badge, background, particles, baked large shadows.
no sword leaving the right hand, no original sword drawn (no double sword), no blade out of canvas/bent/glowing, no changed grip angle
```

---

<a id="weapon-e-attack_wave"></a>

## 18. weapon · E · 短劍 · attack_wave ⛔ 待底圖（劍氣 body 表未提供，禁止產圖）

| 項 | 值 |
|---|---|
| 參考底圖（機位/設計/對位） | `design/reference/hero_8dir_walk/hero_attack_wave_E.png` 同幀 |
| 輸出 | `gear_weapon_weapon_attack_wave_E.png`，4096×576×8 幀、64 色、基線 y=518 |

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【GEAR 輸出硬約束 — 全部滿足，缺一即退】
任務：為既有 2K 像素角色繪製「裝備覆蓋層」精靈表——畫布上只出現裝備本身，角色本體一律透明。這不是完整角色圖，是要疊到角色身上的透明配件層。
【畫布】單幀 512×576 真透明 PNG（alpha 只有 0/255）；8 幀橫排 → 4096×576；幀寬固定 512。
【座標】與角色本體表 hero_<動作>_<DIR>.png 逐幀共用座標系：裝備落在角色對應部位，腳底基準 y=518，角色內容 y 60..518，不出畫。以本體表同幀為底圖疊上去畫。
【只畫裝備】非裝備像素一律 alpha=0；不得連同被遮住的人體、臉、頭髮、其他服裝一起畫；疊上後不得遮住眼睛或臉（頭盔／面罩類明確標註例外）。
【色板】英雄 64 色鎖定色板（見下）為上限；若需色板外顏色，整組 8 向 × 6 動作必須一致並另行提交裝備色板。
【畫法】手繪像素、離散色階、與 2K 整圖同像素密度；左上 315° 冷主光＋底部暖反光；不得用低解析度舊素材放大、不得平滑/抗鋸齒/發光。
【逐幀】8 幀各自與本體表逐幀對位（F0 對 F0），關節透視遮擋動作幅度吻合；靜態配件（如披風垂墜）可少於 8 個 unique 幀但需標註。
【乾淨】無文字、Logo、水印、角標、背景、粒子特效、烘焙大陰影。

【64 色鎖定色板（優先使用，順序無意義）】
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

【裝備】短劍：銀色直劍，劍身約 4px 寬、長約 56px，金色十字護手與棕色纏柄；右手握持角度逐幀對位；只用色板內銀／金／棕階

【動作對位】18 fps 單次 8 幀：站樁水平推送、質心水平位移 ≤12px；F3 劍氣脫手視覺幀，氣刃只在 F3/F4；護腕貼手腕、披風向後小幅擺；**須以劍氣 body 表 hero_attack_wave_<DIR>.png 同幀為底圖**

劍柄必須落在無劍底板補好的右手上；挥劍 F0–F7 角度與原含劍版一致（可拿原表作角度參考但不要畫出原劍）；不得出現兩把劍

【方向校正】裝備機位須與本體表 hero_<動作>_<DIR>.png 完全一致：畫面右側的正側面（朝右，東向）；禁止鏡像其他方向、禁止改機位。
```

**② 中文反向（整段複製）**

```text
禁止：畫出完整角色、畫出角色本體/臉/頭髮/其他服裝、非裝備區有任何不透明像素、灰白棋盤格假透明、半透明像素、不同於本體表的座標或縮放、裝備飄離對應部位、遮住眼睛或臉（頭盔/面罩經標註例外除外）、破壞基線 y=518、把 128px 舊素材放大、平滑/抗鋸齒/發光/柔焦、色板外亂加色且整套不一致、幀間裝備跳位或忽大忽小、遊戲文字/水印/Logo/角標/背景/粒子/烘焙大陰影。
禁止劍脫離右手、禁止畫出原劍造成雙劍、禁止劍身出畫/彎曲/發光、禁止改握持角度
```

### English

**③ English positive (copy whole block)**

```text
[GEAR OUTPUT HARD CONSTRAINTS — all required, reject if any fail]
Task: draw an "equipment overlay" sprite sheet for an existing 2K pixel character — ONLY the equipment appears; the character body must be fully transparent. This is NOT a full character image, it is a transparent accessory layer to composite over the body.
[CANVAS] 512x576 transparent PNG per frame, true alpha 0/255 only; 8 frames in a horizontal strip -> 4096x576; fixed frame width 512.
[COORDINATES] Shares the exact per-frame coordinate system of the body sheet hero_<action>_<DIR>.png: equipment sits on the matching body part, foot baseline y=518, character content y 60..518, nothing out of canvas. Use the same-frame body sheet as the underlay.
[EQUIPMENT ONLY] All non-equipment pixels must be alpha=0; never include the occluded body, face, hair or other clothing; after compositing it must not cover the eyes or face (helmets/masks explicitly marked as exceptions).
[PALETTE] The hero 64-color locked palette (below) is the upper limit; if colors outside it are needed, the whole set (8 directions x 6 actions) must stay consistent and a separate equipment palette must be submitted.
[STYLE] Hand-drawn pixel art, discrete color steps, same pixel density as the 2K full-res sheet; cool key light from upper-left 315 degrees plus warm bounce from below; never upscale low-res assets, no smoothing/antialiasing/glow.
[PER-FRAME] All 8 frames align to the body sheet frame-by-frame (F0 to F0); joints, perspective, occlusion and motion amplitude must match; static parts (e.g. cape drape) may have fewer than 8 unique frames if explicitly noted.
[CLEAN] No text, logo, watermark, badge, background, particles or baked large shadows.

[64-COLOR LOCKED PALETTE — preferred, order irrelevant]
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

[EQUIPMENT] short sword: Straight silver blade about 4 px wide and 56 px long, gold crossguard and brown wrapped grip; right-hand grip angle aligned frame-by-frame; palette silver/gold/brown only

[MOTION ALIGNMENT] 18 fps one-shot, 8 frames: grounded horizontal push, centroid shift <=12 px; F3 is the wave-release visual frame, blade-energy only on F3/F4; bracer stays on wrist, cape sways slightly back; **must use the wave body sheet hero_attack_wave_<DIR>.png as same-frame underlay**

Hilt must land on the restored right hand of the no-sword base; swing angles F0–F7 match the original sword-bearing sheet (use it as angle reference but do not draw the original sword); never two swords

[FACING CORRECTION] Equipment camera must exactly match the body sheet hero_<action>_<DIR>.png: right-side profile facing right (east); never mirror another direction, never change the camera.
```

**④ English negative (copy whole block)**

```text
NEGATIVE: full character drawn, body or face or hair or other clothing included, any opaque pixel outside the equipment, fake checkerboard transparency, semi-transparent pixels, coordinates or scale differing from the body sheet, equipment floating off its body part, covering the eyes or face (except marked helmet/mask), breaking the y=518 baseline, upscaled 128px legacy assets, smoothing, antialiasing, glow, soft focus, arbitrary colors outside the palette or inconsistent across the set, equipment jitter or size flicker between frames, game text, watermark, logo, badge, background, particles, baked large shadows.
no sword leaving the right hand, no original sword drawn (no double sword), no blade out of canvas/bent/glowing, no changed grip angle
```

---

<a id="weapon-ne-walk"></a>

## 19. weapon · NE · 短劍 · walk

| 項 | 值 |
|---|---|
| 參考底圖（機位/設計/對位） | `design/reference/hero_8dir_walk/hero_walk_NE.png` 同幀 |
| 輸出 | `gear_weapon_weapon_walk_NE.png`，4096×576×8 幀、64 色、基線 y=518 |

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【GEAR 輸出硬約束 — 全部滿足，缺一即退】
任務：為既有 2K 像素角色繪製「裝備覆蓋層」精靈表——畫布上只出現裝備本身，角色本體一律透明。這不是完整角色圖，是要疊到角色身上的透明配件層。
【畫布】單幀 512×576 真透明 PNG（alpha 只有 0/255）；8 幀橫排 → 4096×576；幀寬固定 512。
【座標】與角色本體表 hero_<動作>_<DIR>.png 逐幀共用座標系：裝備落在角色對應部位，腳底基準 y=518，角色內容 y 60..518，不出畫。以本體表同幀為底圖疊上去畫。
【只畫裝備】非裝備像素一律 alpha=0；不得連同被遮住的人體、臉、頭髮、其他服裝一起畫；疊上後不得遮住眼睛或臉（頭盔／面罩類明確標註例外）。
【色板】英雄 64 色鎖定色板（見下）為上限；若需色板外顏色，整組 8 向 × 6 動作必須一致並另行提交裝備色板。
【畫法】手繪像素、離散色階、與 2K 整圖同像素密度；左上 315° 冷主光＋底部暖反光；不得用低解析度舊素材放大、不得平滑/抗鋸齒/發光。
【逐幀】8 幀各自與本體表逐幀對位（F0 對 F0），關節透視遮擋動作幅度吻合；靜態配件（如披風垂墜）可少於 8 個 unique 幀但需標註。
【乾淨】無文字、Logo、水印、角標、背景、粒子特效、烘焙大陰影。

【64 色鎖定色板（優先使用，順序無意義）】
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

【裝備】短劍：銀色直劍，劍身約 4px 寬、長約 56px，金色十字護手與棕色纏柄；右手握持角度逐幀對位；只用色板內銀／金／棕階

【動作對位】11 fps 循環 8 幀：裝備隨走路相位擺動——頭部飾品微幅上下、披風/飄帶滯後半拍、護腕隨手臂前後、腿部裝備跟隨邁步；F0 與 F7 銜接一致，無跳位

劍柄必須落在無劍底板補好的右手上；挥劍 F0–F7 角度與原含劍版一致（可拿原表作角度參考但不要畫出原劍）；不得出現兩把劍

【方向校正】裝備機位須與本體表 hero_<動作>_<DIR>.png 完全一致：斜向畫面右上的 3/4 背面（東北向）；禁止鏡像其他方向、禁止改機位。
```

**② 中文反向（整段複製）**

```text
禁止：畫出完整角色、畫出角色本體/臉/頭髮/其他服裝、非裝備區有任何不透明像素、灰白棋盤格假透明、半透明像素、不同於本體表的座標或縮放、裝備飄離對應部位、遮住眼睛或臉（頭盔/面罩經標註例外除外）、破壞基線 y=518、把 128px 舊素材放大、平滑/抗鋸齒/發光/柔焦、色板外亂加色且整套不一致、幀間裝備跳位或忽大忽小、遊戲文字/水印/Logo/角標/背景/粒子/烘焙大陰影。
禁止劍脫離右手、禁止畫出原劍造成雙劍、禁止劍身出畫/彎曲/發光、禁止改握持角度
```

### English

**③ English positive (copy whole block)**

```text
[GEAR OUTPUT HARD CONSTRAINTS — all required, reject if any fail]
Task: draw an "equipment overlay" sprite sheet for an existing 2K pixel character — ONLY the equipment appears; the character body must be fully transparent. This is NOT a full character image, it is a transparent accessory layer to composite over the body.
[CANVAS] 512x576 transparent PNG per frame, true alpha 0/255 only; 8 frames in a horizontal strip -> 4096x576; fixed frame width 512.
[COORDINATES] Shares the exact per-frame coordinate system of the body sheet hero_<action>_<DIR>.png: equipment sits on the matching body part, foot baseline y=518, character content y 60..518, nothing out of canvas. Use the same-frame body sheet as the underlay.
[EQUIPMENT ONLY] All non-equipment pixels must be alpha=0; never include the occluded body, face, hair or other clothing; after compositing it must not cover the eyes or face (helmets/masks explicitly marked as exceptions).
[PALETTE] The hero 64-color locked palette (below) is the upper limit; if colors outside it are needed, the whole set (8 directions x 6 actions) must stay consistent and a separate equipment palette must be submitted.
[STYLE] Hand-drawn pixel art, discrete color steps, same pixel density as the 2K full-res sheet; cool key light from upper-left 315 degrees plus warm bounce from below; never upscale low-res assets, no smoothing/antialiasing/glow.
[PER-FRAME] All 8 frames align to the body sheet frame-by-frame (F0 to F0); joints, perspective, occlusion and motion amplitude must match; static parts (e.g. cape drape) may have fewer than 8 unique frames if explicitly noted.
[CLEAN] No text, logo, watermark, badge, background, particles or baked large shadows.

[64-COLOR LOCKED PALETTE — preferred, order irrelevant]
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

[EQUIPMENT] short sword: Straight silver blade about 4 px wide and 56 px long, gold crossguard and brown wrapped grip; right-hand grip angle aligned frame-by-frame; palette silver/gold/brown only

[MOTION ALIGNMENT] 11 fps loop, 8 frames: equipment follows the walk cycle — head accessories bob slightly, cape/ribbons lag half a beat, bracer follows arm swing, leg gear follows the stride; F0 and F7 connect seamlessly with no jump

Hilt must land on the restored right hand of the no-sword base; swing angles F0–F7 match the original sword-bearing sheet (use it as angle reference but do not draw the original sword); never two swords

[FACING CORRECTION] Equipment camera must exactly match the body sheet hero_<action>_<DIR>.png: three-quarter back view facing upper-right (north-east); never mirror another direction, never change the camera.
```

**④ English negative (copy whole block)**

```text
NEGATIVE: full character drawn, body or face or hair or other clothing included, any opaque pixel outside the equipment, fake checkerboard transparency, semi-transparent pixels, coordinates or scale differing from the body sheet, equipment floating off its body part, covering the eyes or face (except marked helmet/mask), breaking the y=518 baseline, upscaled 128px legacy assets, smoothing, antialiasing, glow, soft focus, arbitrary colors outside the palette or inconsistent across the set, equipment jitter or size flicker between frames, game text, watermark, logo, badge, background, particles, baked large shadows.
no sword leaving the right hand, no original sword drawn (no double sword), no blade out of canvas/bent/glowing, no changed grip angle
```

---

<a id="weapon-ne-idle"></a>

## 20. weapon · NE · 短劍 · idle

| 項 | 值 |
|---|---|
| 參考底圖（機位/設計/對位） | `design/reference/hero_8dir_walk/hero_idle_NE.png` 同幀 |
| 輸出 | `gear_weapon_weapon_idle_NE.png`，4096×576×8 幀、64 色、基線 y=518 |

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【GEAR 輸出硬約束 — 全部滿足，缺一即退】
任務：為既有 2K 像素角色繪製「裝備覆蓋層」精靈表——畫布上只出現裝備本身，角色本體一律透明。這不是完整角色圖，是要疊到角色身上的透明配件層。
【畫布】單幀 512×576 真透明 PNG（alpha 只有 0/255）；8 幀橫排 → 4096×576；幀寬固定 512。
【座標】與角色本體表 hero_<動作>_<DIR>.png 逐幀共用座標系：裝備落在角色對應部位，腳底基準 y=518，角色內容 y 60..518，不出畫。以本體表同幀為底圖疊上去畫。
【只畫裝備】非裝備像素一律 alpha=0；不得連同被遮住的人體、臉、頭髮、其他服裝一起畫；疊上後不得遮住眼睛或臉（頭盔／面罩類明確標註例外）。
【色板】英雄 64 色鎖定色板（見下）為上限；若需色板外顏色，整組 8 向 × 6 動作必須一致並另行提交裝備色板。
【畫法】手繪像素、離散色階、與 2K 整圖同像素密度；左上 315° 冷主光＋底部暖反光；不得用低解析度舊素材放大、不得平滑/抗鋸齒/發光。
【逐幀】8 幀各自與本體表逐幀對位（F0 對 F0），關節透視遮擋動作幅度吻合；靜態配件（如披風垂墜）可少於 8 個 unique 幀但需標註。
【乾淨】無文字、Logo、水印、角標、背景、粒子特效、烘焙大陰影。

【64 色鎖定色板（優先使用，順序無意義）】
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

【裝備】短劍：銀色直劍，劍身約 4px 寬、長約 56px，金色十字護手與棕色纏柄；右手握持角度逐幀對位；只用色板內銀／金／棕階

【動作對位】6 fps 循環 8 幀：裝備只有呼吸級微動（1–2px），質心不动；披風/飄帶末端 1px 餘擺；不得出現走路幅度

劍柄必須落在無劍底板補好的右手上；挥劍 F0–F7 角度與原含劍版一致（可拿原表作角度參考但不要畫出原劍）；不得出現兩把劍

【方向校正】裝備機位須與本體表 hero_<動作>_<DIR>.png 完全一致：斜向畫面右上的 3/4 背面（東北向）；禁止鏡像其他方向、禁止改機位。
```

**② 中文反向（整段複製）**

```text
禁止：畫出完整角色、畫出角色本體/臉/頭髮/其他服裝、非裝備區有任何不透明像素、灰白棋盤格假透明、半透明像素、不同於本體表的座標或縮放、裝備飄離對應部位、遮住眼睛或臉（頭盔/面罩經標註例外除外）、破壞基線 y=518、把 128px 舊素材放大、平滑/抗鋸齒/發光/柔焦、色板外亂加色且整套不一致、幀間裝備跳位或忽大忽小、遊戲文字/水印/Logo/角標/背景/粒子/烘焙大陰影。
禁止劍脫離右手、禁止畫出原劍造成雙劍、禁止劍身出畫/彎曲/發光、禁止改握持角度
```

### English

**③ English positive (copy whole block)**

```text
[GEAR OUTPUT HARD CONSTRAINTS — all required, reject if any fail]
Task: draw an "equipment overlay" sprite sheet for an existing 2K pixel character — ONLY the equipment appears; the character body must be fully transparent. This is NOT a full character image, it is a transparent accessory layer to composite over the body.
[CANVAS] 512x576 transparent PNG per frame, true alpha 0/255 only; 8 frames in a horizontal strip -> 4096x576; fixed frame width 512.
[COORDINATES] Shares the exact per-frame coordinate system of the body sheet hero_<action>_<DIR>.png: equipment sits on the matching body part, foot baseline y=518, character content y 60..518, nothing out of canvas. Use the same-frame body sheet as the underlay.
[EQUIPMENT ONLY] All non-equipment pixels must be alpha=0; never include the occluded body, face, hair or other clothing; after compositing it must not cover the eyes or face (helmets/masks explicitly marked as exceptions).
[PALETTE] The hero 64-color locked palette (below) is the upper limit; if colors outside it are needed, the whole set (8 directions x 6 actions) must stay consistent and a separate equipment palette must be submitted.
[STYLE] Hand-drawn pixel art, discrete color steps, same pixel density as the 2K full-res sheet; cool key light from upper-left 315 degrees plus warm bounce from below; never upscale low-res assets, no smoothing/antialiasing/glow.
[PER-FRAME] All 8 frames align to the body sheet frame-by-frame (F0 to F0); joints, perspective, occlusion and motion amplitude must match; static parts (e.g. cape drape) may have fewer than 8 unique frames if explicitly noted.
[CLEAN] No text, logo, watermark, badge, background, particles or baked large shadows.

[64-COLOR LOCKED PALETTE — preferred, order irrelevant]
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

[EQUIPMENT] short sword: Straight silver blade about 4 px wide and 56 px long, gold crossguard and brown wrapped grip; right-hand grip angle aligned frame-by-frame; palette silver/gold/brown only

[MOTION ALIGNMENT] 6 fps loop, 8 frames: equipment only breathing-level micro-motion (1–2 px), centroid fixed; 1 px residual sway at cape/ribbon tips; no walk-scale movement

Hilt must land on the restored right hand of the no-sword base; swing angles F0–F7 match the original sword-bearing sheet (use it as angle reference but do not draw the original sword); never two swords

[FACING CORRECTION] Equipment camera must exactly match the body sheet hero_<action>_<DIR>.png: three-quarter back view facing upper-right (north-east); never mirror another direction, never change the camera.
```

**④ English negative (copy whole block)**

```text
NEGATIVE: full character drawn, body or face or hair or other clothing included, any opaque pixel outside the equipment, fake checkerboard transparency, semi-transparent pixels, coordinates or scale differing from the body sheet, equipment floating off its body part, covering the eyes or face (except marked helmet/mask), breaking the y=518 baseline, upscaled 128px legacy assets, smoothing, antialiasing, glow, soft focus, arbitrary colors outside the palette or inconsistent across the set, equipment jitter or size flicker between frames, game text, watermark, logo, badge, background, particles, baked large shadows.
no sword leaving the right hand, no original sword drawn (no double sword), no blade out of canvas/bent/glowing, no changed grip angle
```

---

<a id="weapon-ne-attack"></a>

## 21. weapon · NE · 短劍 · attack

| 項 | 值 |
|---|---|
| 參考底圖（機位/設計/對位） | `design/reference/hero_8dir_walk/hero_attack_NE.png` 同幀 |
| 輸出 | `gear_weapon_weapon_attack_NE.png`，4096×576×8 幀、64 色、基線 y=518 |

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【GEAR 輸出硬約束 — 全部滿足，缺一即退】
任務：為既有 2K 像素角色繪製「裝備覆蓋層」精靈表——畫布上只出現裝備本身，角色本體一律透明。這不是完整角色圖，是要疊到角色身上的透明配件層。
【畫布】單幀 512×576 真透明 PNG（alpha 只有 0/255）；8 幀橫排 → 4096×576；幀寬固定 512。
【座標】與角色本體表 hero_<動作>_<DIR>.png 逐幀共用座標系：裝備落在角色對應部位，腳底基準 y=518，角色內容 y 60..518，不出畫。以本體表同幀為底圖疊上去畫。
【只畫裝備】非裝備像素一律 alpha=0；不得連同被遮住的人體、臉、頭髮、其他服裝一起畫；疊上後不得遮住眼睛或臉（頭盔／面罩類明確標註例外）。
【色板】英雄 64 色鎖定色板（見下）為上限；若需色板外顏色，整組 8 向 × 6 動作必須一致並另行提交裝備色板。
【畫法】手繪像素、離散色階、與 2K 整圖同像素密度；左上 315° 冷主光＋底部暖反光；不得用低解析度舊素材放大、不得平滑/抗鋸齒/發光。
【逐幀】8 幀各自與本體表逐幀對位（F0 對 F0），關節透視遮擋動作幅度吻合；靜態配件（如披風垂墜）可少於 8 個 unique 幀但需標註。
【乾淨】無文字、Logo、水印、角標、背景、粒子特效、烘焙大陰影。

【64 色鎖定色板（優先使用，順序無意義）】
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

【裝備】短劍：銀色直劍，劍身約 4px 寬、長約 56px，金色十字護手與棕色纏柄；右手握持角度逐幀對位；只用色板內銀／金／棕階

【動作對位】18 fps 單次 8 幀：後撤蓄力→舉劍→F4 前衝命中→收勢→F7 回 idle F0；護腕/護手貼持劍手不脫手不變形，披風在挥劍時向後甩；裝備不得擋住劍身

劍柄必須落在無劍底板補好的右手上；挥劍 F0–F7 角度與原含劍版一致（可拿原表作角度參考但不要畫出原劍）；不得出現兩把劍

【方向校正】裝備機位須與本體表 hero_<動作>_<DIR>.png 完全一致：斜向畫面右上的 3/4 背面（東北向）；禁止鏡像其他方向、禁止改機位。
```

**② 中文反向（整段複製）**

```text
禁止：畫出完整角色、畫出角色本體/臉/頭髮/其他服裝、非裝備區有任何不透明像素、灰白棋盤格假透明、半透明像素、不同於本體表的座標或縮放、裝備飄離對應部位、遮住眼睛或臉（頭盔/面罩經標註例外除外）、破壞基線 y=518、把 128px 舊素材放大、平滑/抗鋸齒/發光/柔焦、色板外亂加色且整套不一致、幀間裝備跳位或忽大忽小、遊戲文字/水印/Logo/角標/背景/粒子/烘焙大陰影。
禁止劍脫離右手、禁止畫出原劍造成雙劍、禁止劍身出畫/彎曲/發光、禁止改握持角度
```

### English

**③ English positive (copy whole block)**

```text
[GEAR OUTPUT HARD CONSTRAINTS — all required, reject if any fail]
Task: draw an "equipment overlay" sprite sheet for an existing 2K pixel character — ONLY the equipment appears; the character body must be fully transparent. This is NOT a full character image, it is a transparent accessory layer to composite over the body.
[CANVAS] 512x576 transparent PNG per frame, true alpha 0/255 only; 8 frames in a horizontal strip -> 4096x576; fixed frame width 512.
[COORDINATES] Shares the exact per-frame coordinate system of the body sheet hero_<action>_<DIR>.png: equipment sits on the matching body part, foot baseline y=518, character content y 60..518, nothing out of canvas. Use the same-frame body sheet as the underlay.
[EQUIPMENT ONLY] All non-equipment pixels must be alpha=0; never include the occluded body, face, hair or other clothing; after compositing it must not cover the eyes or face (helmets/masks explicitly marked as exceptions).
[PALETTE] The hero 64-color locked palette (below) is the upper limit; if colors outside it are needed, the whole set (8 directions x 6 actions) must stay consistent and a separate equipment palette must be submitted.
[STYLE] Hand-drawn pixel art, discrete color steps, same pixel density as the 2K full-res sheet; cool key light from upper-left 315 degrees plus warm bounce from below; never upscale low-res assets, no smoothing/antialiasing/glow.
[PER-FRAME] All 8 frames align to the body sheet frame-by-frame (F0 to F0); joints, perspective, occlusion and motion amplitude must match; static parts (e.g. cape drape) may have fewer than 8 unique frames if explicitly noted.
[CLEAN] No text, logo, watermark, badge, background, particles or baked large shadows.

[64-COLOR LOCKED PALETTE — preferred, order irrelevant]
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

[EQUIPMENT] short sword: Straight silver blade about 4 px wide and 56 px long, gold crossguard and brown wrapped grip; right-hand grip angle aligned frame-by-frame; palette silver/gold/brown only

[MOTION ALIGNMENT] 18 fps one-shot, 8 frames: wind-up → raise sword → F4 lunge impact → recover → F7 back to idle F0; bracer/glove sticks to the sword hand with no slip or deformation, cape sweeps back on the swing; equipment never blocks the blade

Hilt must land on the restored right hand of the no-sword base; swing angles F0–F7 match the original sword-bearing sheet (use it as angle reference but do not draw the original sword); never two swords

[FACING CORRECTION] Equipment camera must exactly match the body sheet hero_<action>_<DIR>.png: three-quarter back view facing upper-right (north-east); never mirror another direction, never change the camera.
```

**④ English negative (copy whole block)**

```text
NEGATIVE: full character drawn, body or face or hair or other clothing included, any opaque pixel outside the equipment, fake checkerboard transparency, semi-transparent pixels, coordinates or scale differing from the body sheet, equipment floating off its body part, covering the eyes or face (except marked helmet/mask), breaking the y=518 baseline, upscaled 128px legacy assets, smoothing, antialiasing, glow, soft focus, arbitrary colors outside the palette or inconsistent across the set, equipment jitter or size flicker between frames, game text, watermark, logo, badge, background, particles, baked large shadows.
no sword leaving the right hand, no original sword drawn (no double sword), no blade out of canvas/bent/glowing, no changed grip angle
```

---

<a id="weapon-ne-hurt"></a>

## 22. weapon · NE · 短劍 · hurt

| 項 | 值 |
|---|---|
| 參考底圖（機位/設計/對位） | `design/reference/hero_8dir_walk/hero_hurt_NE.png` 同幀 |
| 輸出 | `gear_weapon_weapon_hurt_NE.png`，4096×576×8 幀、64 色、基線 y=518 |

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【GEAR 輸出硬約束 — 全部滿足，缺一即退】
任務：為既有 2K 像素角色繪製「裝備覆蓋層」精靈表——畫布上只出現裝備本身，角色本體一律透明。這不是完整角色圖，是要疊到角色身上的透明配件層。
【畫布】單幀 512×576 真透明 PNG（alpha 只有 0/255）；8 幀橫排 → 4096×576；幀寬固定 512。
【座標】與角色本體表 hero_<動作>_<DIR>.png 逐幀共用座標系：裝備落在角色對應部位，腳底基準 y=518，角色內容 y 60..518，不出畫。以本體表同幀為底圖疊上去畫。
【只畫裝備】非裝備像素一律 alpha=0；不得連同被遮住的人體、臉、頭髮、其他服裝一起畫；疊上後不得遮住眼睛或臉（頭盔／面罩類明確標註例外）。
【色板】英雄 64 色鎖定色板（見下）為上限；若需色板外顏色，整組 8 向 × 6 動作必須一致並另行提交裝備色板。
【畫法】手繪像素、離散色階、與 2K 整圖同像素密度；左上 315° 冷主光＋底部暖反光；不得用低解析度舊素材放大、不得平滑/抗鋸齒/發光。
【逐幀】8 幀各自與本體表逐幀對位（F0 對 F0），關節透視遮擋動作幅度吻合；靜態配件（如披風垂墜）可少於 8 個 unique 幀但需標註。
【乾淨】無文字、Logo、水印、角標、背景、粒子特效、烘焙大陰影。

【64 色鎖定色板（優先使用，順序無意義）】
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

【裝備】短劍：銀色直劍，劍身約 4px 寬、長約 56px，金色十字護手與棕色纏柄；右手握持角度逐幀對位；只用色板內銀／金／棕階

【動作對位】12 fps 單次 8 幀：後仰→最大後仰→回正→護胸起身→歸位；頭部飾品前甩、披風隨後仰滯後、護腕貼手腕；水平質心可位移但裝備不得脫離部位

劍柄必須落在無劍底板補好的右手上；挥劍 F0–F7 角度與原含劍版一致（可拿原表作角度參考但不要畫出原劍）；不得出現兩把劍

【方向校正】裝備機位須與本體表 hero_<動作>_<DIR>.png 完全一致：斜向畫面右上的 3/4 背面（東北向）；禁止鏡像其他方向、禁止改機位。
```

**② 中文反向（整段複製）**

```text
禁止：畫出完整角色、畫出角色本體/臉/頭髮/其他服裝、非裝備區有任何不透明像素、灰白棋盤格假透明、半透明像素、不同於本體表的座標或縮放、裝備飄離對應部位、遮住眼睛或臉（頭盔/面罩經標註例外除外）、破壞基線 y=518、把 128px 舊素材放大、平滑/抗鋸齒/發光/柔焦、色板外亂加色且整套不一致、幀間裝備跳位或忽大忽小、遊戲文字/水印/Logo/角標/背景/粒子/烘焙大陰影。
禁止劍脫離右手、禁止畫出原劍造成雙劍、禁止劍身出畫/彎曲/發光、禁止改握持角度
```

### English

**③ English positive (copy whole block)**

```text
[GEAR OUTPUT HARD CONSTRAINTS — all required, reject if any fail]
Task: draw an "equipment overlay" sprite sheet for an existing 2K pixel character — ONLY the equipment appears; the character body must be fully transparent. This is NOT a full character image, it is a transparent accessory layer to composite over the body.
[CANVAS] 512x576 transparent PNG per frame, true alpha 0/255 only; 8 frames in a horizontal strip -> 4096x576; fixed frame width 512.
[COORDINATES] Shares the exact per-frame coordinate system of the body sheet hero_<action>_<DIR>.png: equipment sits on the matching body part, foot baseline y=518, character content y 60..518, nothing out of canvas. Use the same-frame body sheet as the underlay.
[EQUIPMENT ONLY] All non-equipment pixels must be alpha=0; never include the occluded body, face, hair or other clothing; after compositing it must not cover the eyes or face (helmets/masks explicitly marked as exceptions).
[PALETTE] The hero 64-color locked palette (below) is the upper limit; if colors outside it are needed, the whole set (8 directions x 6 actions) must stay consistent and a separate equipment palette must be submitted.
[STYLE] Hand-drawn pixel art, discrete color steps, same pixel density as the 2K full-res sheet; cool key light from upper-left 315 degrees plus warm bounce from below; never upscale low-res assets, no smoothing/antialiasing/glow.
[PER-FRAME] All 8 frames align to the body sheet frame-by-frame (F0 to F0); joints, perspective, occlusion and motion amplitude must match; static parts (e.g. cape drape) may have fewer than 8 unique frames if explicitly noted.
[CLEAN] No text, logo, watermark, badge, background, particles or baked large shadows.

[64-COLOR LOCKED PALETTE — preferred, order irrelevant]
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

[EQUIPMENT] short sword: Straight silver blade about 4 px wide and 56 px long, gold crossguard and brown wrapped grip; right-hand grip angle aligned frame-by-frame; palette silver/gold/brown only

[MOTION ALIGNMENT] 12 fps one-shot, 8 frames: recoil → max recoil → recover → guard-and-rise → settle; head accessories whip forward, cape lags on recoil, bracer stays on the wrist; horizontal centroid may shift but equipment never detaches

Hilt must land on the restored right hand of the no-sword base; swing angles F0–F7 match the original sword-bearing sheet (use it as angle reference but do not draw the original sword); never two swords

[FACING CORRECTION] Equipment camera must exactly match the body sheet hero_<action>_<DIR>.png: three-quarter back view facing upper-right (north-east); never mirror another direction, never change the camera.
```

**④ English negative (copy whole block)**

```text
NEGATIVE: full character drawn, body or face or hair or other clothing included, any opaque pixel outside the equipment, fake checkerboard transparency, semi-transparent pixels, coordinates or scale differing from the body sheet, equipment floating off its body part, covering the eyes or face (except marked helmet/mask), breaking the y=518 baseline, upscaled 128px legacy assets, smoothing, antialiasing, glow, soft focus, arbitrary colors outside the palette or inconsistent across the set, equipment jitter or size flicker between frames, game text, watermark, logo, badge, background, particles, baked large shadows.
no sword leaving the right hand, no original sword drawn (no double sword), no blade out of canvas/bent/glowing, no changed grip angle
```

---

<a id="weapon-ne-dead"></a>

## 23. weapon · NE · 短劍 · dead

| 項 | 值 |
|---|---|
| 參考底圖（機位/設計/對位） | `design/reference/hero_8dir_walk/hero_dead_NE.png` 同幀 |
| 輸出 | `gear_weapon_weapon_dead_NE.png`，4096×576×8 幀、64 色、基線 y=518 |

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【GEAR 輸出硬約束 — 全部滿足，缺一即退】
任務：為既有 2K 像素角色繪製「裝備覆蓋層」精靈表——畫布上只出現裝備本身，角色本體一律透明。這不是完整角色圖，是要疊到角色身上的透明配件層。
【畫布】單幀 512×576 真透明 PNG（alpha 只有 0/255）；8 幀橫排 → 4096×576；幀寬固定 512。
【座標】與角色本體表 hero_<動作>_<DIR>.png 逐幀共用座標系：裝備落在角色對應部位，腳底基準 y=518，角色內容 y 60..518，不出畫。以本體表同幀為底圖疊上去畫。
【只畫裝備】非裝備像素一律 alpha=0；不得連同被遮住的人體、臉、頭髮、其他服裝一起畫；疊上後不得遮住眼睛或臉（頭盔／面罩類明確標註例外）。
【色板】英雄 64 色鎖定色板（見下）為上限；若需色板外顏色，整組 8 向 × 6 動作必須一致並另行提交裝備色板。
【畫法】手繪像素、離散色階、與 2K 整圖同像素密度；左上 315° 冷主光＋底部暖反光；不得用低解析度舊素材放大、不得平滑/抗鋸齒/發光。
【逐幀】8 幀各自與本體表逐幀對位（F0 對 F0），關節透視遮擋動作幅度吻合；靜態配件（如披風垂墜）可少於 8 個 unique 幀但需標註。
【乾淨】無文字、Logo、水印、角標、背景、粒子特效、烘焙大陰影。

【64 色鎖定色板（優先使用，順序無意義）】
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

【裝備】短劍：銀色直劍，劍身約 4px 寬、長約 56px，金色十字護手與棕色纏柄；右手握持角度逐幀對位；只用色板內銀／金／棕階

【動作對位】10 fps 單次 8 幀：中招→跪倒→側倒→着地→躺平→F6=F7 保持；披風/飄帶鋪開貼地不穿地（最低 pixel ≤518）、頭飾不掉不漂浮、鞋底朝上時仍對位

劍柄必須落在無劍底板補好的右手上；挥劍 F0–F7 角度與原含劍版一致（可拿原表作角度參考但不要畫出原劍）；不得出現兩把劍

【方向校正】裝備機位須與本體表 hero_<動作>_<DIR>.png 完全一致：斜向畫面右上的 3/4 背面（東北向）；禁止鏡像其他方向、禁止改機位。
```

**② 中文反向（整段複製）**

```text
禁止：畫出完整角色、畫出角色本體/臉/頭髮/其他服裝、非裝備區有任何不透明像素、灰白棋盤格假透明、半透明像素、不同於本體表的座標或縮放、裝備飄離對應部位、遮住眼睛或臉（頭盔/面罩經標註例外除外）、破壞基線 y=518、把 128px 舊素材放大、平滑/抗鋸齒/發光/柔焦、色板外亂加色且整套不一致、幀間裝備跳位或忽大忽小、遊戲文字/水印/Logo/角標/背景/粒子/烘焙大陰影。
禁止劍脫離右手、禁止畫出原劍造成雙劍、禁止劍身出畫/彎曲/發光、禁止改握持角度
```

### English

**③ English positive (copy whole block)**

```text
[GEAR OUTPUT HARD CONSTRAINTS — all required, reject if any fail]
Task: draw an "equipment overlay" sprite sheet for an existing 2K pixel character — ONLY the equipment appears; the character body must be fully transparent. This is NOT a full character image, it is a transparent accessory layer to composite over the body.
[CANVAS] 512x576 transparent PNG per frame, true alpha 0/255 only; 8 frames in a horizontal strip -> 4096x576; fixed frame width 512.
[COORDINATES] Shares the exact per-frame coordinate system of the body sheet hero_<action>_<DIR>.png: equipment sits on the matching body part, foot baseline y=518, character content y 60..518, nothing out of canvas. Use the same-frame body sheet as the underlay.
[EQUIPMENT ONLY] All non-equipment pixels must be alpha=0; never include the occluded body, face, hair or other clothing; after compositing it must not cover the eyes or face (helmets/masks explicitly marked as exceptions).
[PALETTE] The hero 64-color locked palette (below) is the upper limit; if colors outside it are needed, the whole set (8 directions x 6 actions) must stay consistent and a separate equipment palette must be submitted.
[STYLE] Hand-drawn pixel art, discrete color steps, same pixel density as the 2K full-res sheet; cool key light from upper-left 315 degrees plus warm bounce from below; never upscale low-res assets, no smoothing/antialiasing/glow.
[PER-FRAME] All 8 frames align to the body sheet frame-by-frame (F0 to F0); joints, perspective, occlusion and motion amplitude must match; static parts (e.g. cape drape) may have fewer than 8 unique frames if explicitly noted.
[CLEAN] No text, logo, watermark, badge, background, particles or baked large shadows.

[64-COLOR LOCKED PALETTE — preferred, order irrelevant]
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

[EQUIPMENT] short sword: Straight silver blade about 4 px wide and 56 px long, gold crossguard and brown wrapped grip; right-hand grip angle aligned frame-by-frame; palette silver/gold/brown only

[MOTION ALIGNMENT] 10 fps one-shot, 8 frames: hit → kneel → fall sideways → impact → lie flat → F6=F7 hold; cape/ribbons spread on the ground without clipping (lowest pixel <=518), headgear stays on, shoes align even sole-up

Hilt must land on the restored right hand of the no-sword base; swing angles F0–F7 match the original sword-bearing sheet (use it as angle reference but do not draw the original sword); never two swords

[FACING CORRECTION] Equipment camera must exactly match the body sheet hero_<action>_<DIR>.png: three-quarter back view facing upper-right (north-east); never mirror another direction, never change the camera.
```

**④ English negative (copy whole block)**

```text
NEGATIVE: full character drawn, body or face or hair or other clothing included, any opaque pixel outside the equipment, fake checkerboard transparency, semi-transparent pixels, coordinates or scale differing from the body sheet, equipment floating off its body part, covering the eyes or face (except marked helmet/mask), breaking the y=518 baseline, upscaled 128px legacy assets, smoothing, antialiasing, glow, soft focus, arbitrary colors outside the palette or inconsistent across the set, equipment jitter or size flicker between frames, game text, watermark, logo, badge, background, particles, baked large shadows.
no sword leaving the right hand, no original sword drawn (no double sword), no blade out of canvas/bent/glowing, no changed grip angle
```

---

<a id="weapon-ne-attack_wave"></a>

## 24. weapon · NE · 短劍 · attack_wave ⛔ 待底圖（劍氣 body 表未提供，禁止產圖）

| 項 | 值 |
|---|---|
| 參考底圖（機位/設計/對位） | `design/reference/hero_8dir_walk/hero_attack_wave_NE.png` 同幀 |
| 輸出 | `gear_weapon_weapon_attack_wave_NE.png`，4096×576×8 幀、64 色、基線 y=518 |

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【GEAR 輸出硬約束 — 全部滿足，缺一即退】
任務：為既有 2K 像素角色繪製「裝備覆蓋層」精靈表——畫布上只出現裝備本身，角色本體一律透明。這不是完整角色圖，是要疊到角色身上的透明配件層。
【畫布】單幀 512×576 真透明 PNG（alpha 只有 0/255）；8 幀橫排 → 4096×576；幀寬固定 512。
【座標】與角色本體表 hero_<動作>_<DIR>.png 逐幀共用座標系：裝備落在角色對應部位，腳底基準 y=518，角色內容 y 60..518，不出畫。以本體表同幀為底圖疊上去畫。
【只畫裝備】非裝備像素一律 alpha=0；不得連同被遮住的人體、臉、頭髮、其他服裝一起畫；疊上後不得遮住眼睛或臉（頭盔／面罩類明確標註例外）。
【色板】英雄 64 色鎖定色板（見下）為上限；若需色板外顏色，整組 8 向 × 6 動作必須一致並另行提交裝備色板。
【畫法】手繪像素、離散色階、與 2K 整圖同像素密度；左上 315° 冷主光＋底部暖反光；不得用低解析度舊素材放大、不得平滑/抗鋸齒/發光。
【逐幀】8 幀各自與本體表逐幀對位（F0 對 F0），關節透視遮擋動作幅度吻合；靜態配件（如披風垂墜）可少於 8 個 unique 幀但需標註。
【乾淨】無文字、Logo、水印、角標、背景、粒子特效、烘焙大陰影。

【64 色鎖定色板（優先使用，順序無意義）】
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

【裝備】短劍：銀色直劍，劍身約 4px 寬、長約 56px，金色十字護手與棕色纏柄；右手握持角度逐幀對位；只用色板內銀／金／棕階

【動作對位】18 fps 單次 8 幀：站樁水平推送、質心水平位移 ≤12px；F3 劍氣脫手視覺幀，氣刃只在 F3/F4；護腕貼手腕、披風向後小幅擺；**須以劍氣 body 表 hero_attack_wave_<DIR>.png 同幀為底圖**

劍柄必須落在無劍底板補好的右手上；挥劍 F0–F7 角度與原含劍版一致（可拿原表作角度參考但不要畫出原劍）；不得出現兩把劍

【方向校正】裝備機位須與本體表 hero_<動作>_<DIR>.png 完全一致：斜向畫面右上的 3/4 背面（東北向）；禁止鏡像其他方向、禁止改機位。
```

**② 中文反向（整段複製）**

```text
禁止：畫出完整角色、畫出角色本體/臉/頭髮/其他服裝、非裝備區有任何不透明像素、灰白棋盤格假透明、半透明像素、不同於本體表的座標或縮放、裝備飄離對應部位、遮住眼睛或臉（頭盔/面罩經標註例外除外）、破壞基線 y=518、把 128px 舊素材放大、平滑/抗鋸齒/發光/柔焦、色板外亂加色且整套不一致、幀間裝備跳位或忽大忽小、遊戲文字/水印/Logo/角標/背景/粒子/烘焙大陰影。
禁止劍脫離右手、禁止畫出原劍造成雙劍、禁止劍身出畫/彎曲/發光、禁止改握持角度
```

### English

**③ English positive (copy whole block)**

```text
[GEAR OUTPUT HARD CONSTRAINTS — all required, reject if any fail]
Task: draw an "equipment overlay" sprite sheet for an existing 2K pixel character — ONLY the equipment appears; the character body must be fully transparent. This is NOT a full character image, it is a transparent accessory layer to composite over the body.
[CANVAS] 512x576 transparent PNG per frame, true alpha 0/255 only; 8 frames in a horizontal strip -> 4096x576; fixed frame width 512.
[COORDINATES] Shares the exact per-frame coordinate system of the body sheet hero_<action>_<DIR>.png: equipment sits on the matching body part, foot baseline y=518, character content y 60..518, nothing out of canvas. Use the same-frame body sheet as the underlay.
[EQUIPMENT ONLY] All non-equipment pixels must be alpha=0; never include the occluded body, face, hair or other clothing; after compositing it must not cover the eyes or face (helmets/masks explicitly marked as exceptions).
[PALETTE] The hero 64-color locked palette (below) is the upper limit; if colors outside it are needed, the whole set (8 directions x 6 actions) must stay consistent and a separate equipment palette must be submitted.
[STYLE] Hand-drawn pixel art, discrete color steps, same pixel density as the 2K full-res sheet; cool key light from upper-left 315 degrees plus warm bounce from below; never upscale low-res assets, no smoothing/antialiasing/glow.
[PER-FRAME] All 8 frames align to the body sheet frame-by-frame (F0 to F0); joints, perspective, occlusion and motion amplitude must match; static parts (e.g. cape drape) may have fewer than 8 unique frames if explicitly noted.
[CLEAN] No text, logo, watermark, badge, background, particles or baked large shadows.

[64-COLOR LOCKED PALETTE — preferred, order irrelevant]
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

[EQUIPMENT] short sword: Straight silver blade about 4 px wide and 56 px long, gold crossguard and brown wrapped grip; right-hand grip angle aligned frame-by-frame; palette silver/gold/brown only

[MOTION ALIGNMENT] 18 fps one-shot, 8 frames: grounded horizontal push, centroid shift <=12 px; F3 is the wave-release visual frame, blade-energy only on F3/F4; bracer stays on wrist, cape sways slightly back; **must use the wave body sheet hero_attack_wave_<DIR>.png as same-frame underlay**

Hilt must land on the restored right hand of the no-sword base; swing angles F0–F7 match the original sword-bearing sheet (use it as angle reference but do not draw the original sword); never two swords

[FACING CORRECTION] Equipment camera must exactly match the body sheet hero_<action>_<DIR>.png: three-quarter back view facing upper-right (north-east); never mirror another direction, never change the camera.
```

**④ English negative (copy whole block)**

```text
NEGATIVE: full character drawn, body or face or hair or other clothing included, any opaque pixel outside the equipment, fake checkerboard transparency, semi-transparent pixels, coordinates or scale differing from the body sheet, equipment floating off its body part, covering the eyes or face (except marked helmet/mask), breaking the y=518 baseline, upscaled 128px legacy assets, smoothing, antialiasing, glow, soft focus, arbitrary colors outside the palette or inconsistent across the set, equipment jitter or size flicker between frames, game text, watermark, logo, badge, background, particles, baked large shadows.
no sword leaving the right hand, no original sword drawn (no double sword), no blade out of canvas/bent/glowing, no changed grip angle
```

---

<a id="weapon-n-walk"></a>

## 25. weapon · N · 短劍 · walk

| 項 | 值 |
|---|---|
| 參考底圖（機位/設計/對位） | `design/reference/hero_8dir_walk/hero_walk_N.png` 同幀 |
| 輸出 | `gear_weapon_weapon_walk_N.png`，4096×576×8 幀、64 色、基線 y=518 |

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【GEAR 輸出硬約束 — 全部滿足，缺一即退】
任務：為既有 2K 像素角色繪製「裝備覆蓋層」精靈表——畫布上只出現裝備本身，角色本體一律透明。這不是完整角色圖，是要疊到角色身上的透明配件層。
【畫布】單幀 512×576 真透明 PNG（alpha 只有 0/255）；8 幀橫排 → 4096×576；幀寬固定 512。
【座標】與角色本體表 hero_<動作>_<DIR>.png 逐幀共用座標系：裝備落在角色對應部位，腳底基準 y=518，角色內容 y 60..518，不出畫。以本體表同幀為底圖疊上去畫。
【只畫裝備】非裝備像素一律 alpha=0；不得連同被遮住的人體、臉、頭髮、其他服裝一起畫；疊上後不得遮住眼睛或臉（頭盔／面罩類明確標註例外）。
【色板】英雄 64 色鎖定色板（見下）為上限；若需色板外顏色，整組 8 向 × 6 動作必須一致並另行提交裝備色板。
【畫法】手繪像素、離散色階、與 2K 整圖同像素密度；左上 315° 冷主光＋底部暖反光；不得用低解析度舊素材放大、不得平滑/抗鋸齒/發光。
【逐幀】8 幀各自與本體表逐幀對位（F0 對 F0），關節透視遮擋動作幅度吻合；靜態配件（如披風垂墜）可少於 8 個 unique 幀但需標註。
【乾淨】無文字、Logo、水印、角標、背景、粒子特效、烘焙大陰影。

【64 色鎖定色板（優先使用，順序無意義）】
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

【裝備】短劍：銀色直劍，劍身約 4px 寬、長約 56px，金色十字護手與棕色纏柄；右手握持角度逐幀對位；只用色板內銀／金／棕階

【動作對位】11 fps 循環 8 幀：裝備隨走路相位擺動——頭部飾品微幅上下、披風/飄帶滯後半拍、護腕隨手臂前後、腿部裝備跟隨邁步；F0 與 F7 銜接一致，無跳位

劍柄必須落在無劍底板補好的右手上；挥劍 F0–F7 角度與原含劍版一致（可拿原表作角度參考但不要畫出原劍）；不得出現兩把劍

【方向校正】裝備機位須與本體表 hero_<動作>_<DIR>.png 完全一致：正背面，背對鏡頭（北向）；禁止鏡像其他方向、禁止改機位。
```

**② 中文反向（整段複製）**

```text
禁止：畫出完整角色、畫出角色本體/臉/頭髮/其他服裝、非裝備區有任何不透明像素、灰白棋盤格假透明、半透明像素、不同於本體表的座標或縮放、裝備飄離對應部位、遮住眼睛或臉（頭盔/面罩經標註例外除外）、破壞基線 y=518、把 128px 舊素材放大、平滑/抗鋸齒/發光/柔焦、色板外亂加色且整套不一致、幀間裝備跳位或忽大忽小、遊戲文字/水印/Logo/角標/背景/粒子/烘焙大陰影。
禁止劍脫離右手、禁止畫出原劍造成雙劍、禁止劍身出畫/彎曲/發光、禁止改握持角度
```

### English

**③ English positive (copy whole block)**

```text
[GEAR OUTPUT HARD CONSTRAINTS — all required, reject if any fail]
Task: draw an "equipment overlay" sprite sheet for an existing 2K pixel character — ONLY the equipment appears; the character body must be fully transparent. This is NOT a full character image, it is a transparent accessory layer to composite over the body.
[CANVAS] 512x576 transparent PNG per frame, true alpha 0/255 only; 8 frames in a horizontal strip -> 4096x576; fixed frame width 512.
[COORDINATES] Shares the exact per-frame coordinate system of the body sheet hero_<action>_<DIR>.png: equipment sits on the matching body part, foot baseline y=518, character content y 60..518, nothing out of canvas. Use the same-frame body sheet as the underlay.
[EQUIPMENT ONLY] All non-equipment pixels must be alpha=0; never include the occluded body, face, hair or other clothing; after compositing it must not cover the eyes or face (helmets/masks explicitly marked as exceptions).
[PALETTE] The hero 64-color locked palette (below) is the upper limit; if colors outside it are needed, the whole set (8 directions x 6 actions) must stay consistent and a separate equipment palette must be submitted.
[STYLE] Hand-drawn pixel art, discrete color steps, same pixel density as the 2K full-res sheet; cool key light from upper-left 315 degrees plus warm bounce from below; never upscale low-res assets, no smoothing/antialiasing/glow.
[PER-FRAME] All 8 frames align to the body sheet frame-by-frame (F0 to F0); joints, perspective, occlusion and motion amplitude must match; static parts (e.g. cape drape) may have fewer than 8 unique frames if explicitly noted.
[CLEAN] No text, logo, watermark, badge, background, particles or baked large shadows.

[64-COLOR LOCKED PALETTE — preferred, order irrelevant]
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

[EQUIPMENT] short sword: Straight silver blade about 4 px wide and 56 px long, gold crossguard and brown wrapped grip; right-hand grip angle aligned frame-by-frame; palette silver/gold/brown only

[MOTION ALIGNMENT] 11 fps loop, 8 frames: equipment follows the walk cycle — head accessories bob slightly, cape/ribbons lag half a beat, bracer follows arm swing, leg gear follows the stride; F0 and F7 connect seamlessly with no jump

Hilt must land on the restored right hand of the no-sword base; swing angles F0–F7 match the original sword-bearing sheet (use it as angle reference but do not draw the original sword); never two swords

[FACING CORRECTION] Equipment camera must exactly match the body sheet hero_<action>_<DIR>.png: back view facing away from the viewer (north); never mirror another direction, never change the camera.
```

**④ English negative (copy whole block)**

```text
NEGATIVE: full character drawn, body or face or hair or other clothing included, any opaque pixel outside the equipment, fake checkerboard transparency, semi-transparent pixels, coordinates or scale differing from the body sheet, equipment floating off its body part, covering the eyes or face (except marked helmet/mask), breaking the y=518 baseline, upscaled 128px legacy assets, smoothing, antialiasing, glow, soft focus, arbitrary colors outside the palette or inconsistent across the set, equipment jitter or size flicker between frames, game text, watermark, logo, badge, background, particles, baked large shadows.
no sword leaving the right hand, no original sword drawn (no double sword), no blade out of canvas/bent/glowing, no changed grip angle
```

---

<a id="weapon-n-idle"></a>

## 26. weapon · N · 短劍 · idle

| 項 | 值 |
|---|---|
| 參考底圖（機位/設計/對位） | `design/reference/hero_8dir_walk/hero_idle_N.png` 同幀 |
| 輸出 | `gear_weapon_weapon_idle_N.png`，4096×576×8 幀、64 色、基線 y=518 |

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【GEAR 輸出硬約束 — 全部滿足，缺一即退】
任務：為既有 2K 像素角色繪製「裝備覆蓋層」精靈表——畫布上只出現裝備本身，角色本體一律透明。這不是完整角色圖，是要疊到角色身上的透明配件層。
【畫布】單幀 512×576 真透明 PNG（alpha 只有 0/255）；8 幀橫排 → 4096×576；幀寬固定 512。
【座標】與角色本體表 hero_<動作>_<DIR>.png 逐幀共用座標系：裝備落在角色對應部位，腳底基準 y=518，角色內容 y 60..518，不出畫。以本體表同幀為底圖疊上去畫。
【只畫裝備】非裝備像素一律 alpha=0；不得連同被遮住的人體、臉、頭髮、其他服裝一起畫；疊上後不得遮住眼睛或臉（頭盔／面罩類明確標註例外）。
【色板】英雄 64 色鎖定色板（見下）為上限；若需色板外顏色，整組 8 向 × 6 動作必須一致並另行提交裝備色板。
【畫法】手繪像素、離散色階、與 2K 整圖同像素密度；左上 315° 冷主光＋底部暖反光；不得用低解析度舊素材放大、不得平滑/抗鋸齒/發光。
【逐幀】8 幀各自與本體表逐幀對位（F0 對 F0），關節透視遮擋動作幅度吻合；靜態配件（如披風垂墜）可少於 8 個 unique 幀但需標註。
【乾淨】無文字、Logo、水印、角標、背景、粒子特效、烘焙大陰影。

【64 色鎖定色板（優先使用，順序無意義）】
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

【裝備】短劍：銀色直劍，劍身約 4px 寬、長約 56px，金色十字護手與棕色纏柄；右手握持角度逐幀對位；只用色板內銀／金／棕階

【動作對位】6 fps 循環 8 幀：裝備只有呼吸級微動（1–2px），質心不动；披風/飄帶末端 1px 餘擺；不得出現走路幅度

劍柄必須落在無劍底板補好的右手上；挥劍 F0–F7 角度與原含劍版一致（可拿原表作角度參考但不要畫出原劍）；不得出現兩把劍

【方向校正】裝備機位須與本體表 hero_<動作>_<DIR>.png 完全一致：正背面，背對鏡頭（北向）；禁止鏡像其他方向、禁止改機位。
```

**② 中文反向（整段複製）**

```text
禁止：畫出完整角色、畫出角色本體/臉/頭髮/其他服裝、非裝備區有任何不透明像素、灰白棋盤格假透明、半透明像素、不同於本體表的座標或縮放、裝備飄離對應部位、遮住眼睛或臉（頭盔/面罩經標註例外除外）、破壞基線 y=518、把 128px 舊素材放大、平滑/抗鋸齒/發光/柔焦、色板外亂加色且整套不一致、幀間裝備跳位或忽大忽小、遊戲文字/水印/Logo/角標/背景/粒子/烘焙大陰影。
禁止劍脫離右手、禁止畫出原劍造成雙劍、禁止劍身出畫/彎曲/發光、禁止改握持角度
```

### English

**③ English positive (copy whole block)**

```text
[GEAR OUTPUT HARD CONSTRAINTS — all required, reject if any fail]
Task: draw an "equipment overlay" sprite sheet for an existing 2K pixel character — ONLY the equipment appears; the character body must be fully transparent. This is NOT a full character image, it is a transparent accessory layer to composite over the body.
[CANVAS] 512x576 transparent PNG per frame, true alpha 0/255 only; 8 frames in a horizontal strip -> 4096x576; fixed frame width 512.
[COORDINATES] Shares the exact per-frame coordinate system of the body sheet hero_<action>_<DIR>.png: equipment sits on the matching body part, foot baseline y=518, character content y 60..518, nothing out of canvas. Use the same-frame body sheet as the underlay.
[EQUIPMENT ONLY] All non-equipment pixels must be alpha=0; never include the occluded body, face, hair or other clothing; after compositing it must not cover the eyes or face (helmets/masks explicitly marked as exceptions).
[PALETTE] The hero 64-color locked palette (below) is the upper limit; if colors outside it are needed, the whole set (8 directions x 6 actions) must stay consistent and a separate equipment palette must be submitted.
[STYLE] Hand-drawn pixel art, discrete color steps, same pixel density as the 2K full-res sheet; cool key light from upper-left 315 degrees plus warm bounce from below; never upscale low-res assets, no smoothing/antialiasing/glow.
[PER-FRAME] All 8 frames align to the body sheet frame-by-frame (F0 to F0); joints, perspective, occlusion and motion amplitude must match; static parts (e.g. cape drape) may have fewer than 8 unique frames if explicitly noted.
[CLEAN] No text, logo, watermark, badge, background, particles or baked large shadows.

[64-COLOR LOCKED PALETTE — preferred, order irrelevant]
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

[EQUIPMENT] short sword: Straight silver blade about 4 px wide and 56 px long, gold crossguard and brown wrapped grip; right-hand grip angle aligned frame-by-frame; palette silver/gold/brown only

[MOTION ALIGNMENT] 6 fps loop, 8 frames: equipment only breathing-level micro-motion (1–2 px), centroid fixed; 1 px residual sway at cape/ribbon tips; no walk-scale movement

Hilt must land on the restored right hand of the no-sword base; swing angles F0–F7 match the original sword-bearing sheet (use it as angle reference but do not draw the original sword); never two swords

[FACING CORRECTION] Equipment camera must exactly match the body sheet hero_<action>_<DIR>.png: back view facing away from the viewer (north); never mirror another direction, never change the camera.
```

**④ English negative (copy whole block)**

```text
NEGATIVE: full character drawn, body or face or hair or other clothing included, any opaque pixel outside the equipment, fake checkerboard transparency, semi-transparent pixels, coordinates or scale differing from the body sheet, equipment floating off its body part, covering the eyes or face (except marked helmet/mask), breaking the y=518 baseline, upscaled 128px legacy assets, smoothing, antialiasing, glow, soft focus, arbitrary colors outside the palette or inconsistent across the set, equipment jitter or size flicker between frames, game text, watermark, logo, badge, background, particles, baked large shadows.
no sword leaving the right hand, no original sword drawn (no double sword), no blade out of canvas/bent/glowing, no changed grip angle
```

---

<a id="weapon-n-attack"></a>

## 27. weapon · N · 短劍 · attack

| 項 | 值 |
|---|---|
| 參考底圖（機位/設計/對位） | `design/reference/hero_8dir_walk/hero_attack_N.png` 同幀 |
| 輸出 | `gear_weapon_weapon_attack_N.png`，4096×576×8 幀、64 色、基線 y=518 |

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【GEAR 輸出硬約束 — 全部滿足，缺一即退】
任務：為既有 2K 像素角色繪製「裝備覆蓋層」精靈表——畫布上只出現裝備本身，角色本體一律透明。這不是完整角色圖，是要疊到角色身上的透明配件層。
【畫布】單幀 512×576 真透明 PNG（alpha 只有 0/255）；8 幀橫排 → 4096×576；幀寬固定 512。
【座標】與角色本體表 hero_<動作>_<DIR>.png 逐幀共用座標系：裝備落在角色對應部位，腳底基準 y=518，角色內容 y 60..518，不出畫。以本體表同幀為底圖疊上去畫。
【只畫裝備】非裝備像素一律 alpha=0；不得連同被遮住的人體、臉、頭髮、其他服裝一起畫；疊上後不得遮住眼睛或臉（頭盔／面罩類明確標註例外）。
【色板】英雄 64 色鎖定色板（見下）為上限；若需色板外顏色，整組 8 向 × 6 動作必須一致並另行提交裝備色板。
【畫法】手繪像素、離散色階、與 2K 整圖同像素密度；左上 315° 冷主光＋底部暖反光；不得用低解析度舊素材放大、不得平滑/抗鋸齒/發光。
【逐幀】8 幀各自與本體表逐幀對位（F0 對 F0），關節透視遮擋動作幅度吻合；靜態配件（如披風垂墜）可少於 8 個 unique 幀但需標註。
【乾淨】無文字、Logo、水印、角標、背景、粒子特效、烘焙大陰影。

【64 色鎖定色板（優先使用，順序無意義）】
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

【裝備】短劍：銀色直劍，劍身約 4px 寬、長約 56px，金色十字護手與棕色纏柄；右手握持角度逐幀對位；只用色板內銀／金／棕階

【動作對位】18 fps 單次 8 幀：後撤蓄力→舉劍→F4 前衝命中→收勢→F7 回 idle F0；護腕/護手貼持劍手不脫手不變形，披風在挥劍時向後甩；裝備不得擋住劍身

劍柄必須落在無劍底板補好的右手上；挥劍 F0–F7 角度與原含劍版一致（可拿原表作角度參考但不要畫出原劍）；不得出現兩把劍

【方向校正】裝備機位須與本體表 hero_<動作>_<DIR>.png 完全一致：正背面，背對鏡頭（北向）；禁止鏡像其他方向、禁止改機位。
```

**② 中文反向（整段複製）**

```text
禁止：畫出完整角色、畫出角色本體/臉/頭髮/其他服裝、非裝備區有任何不透明像素、灰白棋盤格假透明、半透明像素、不同於本體表的座標或縮放、裝備飄離對應部位、遮住眼睛或臉（頭盔/面罩經標註例外除外）、破壞基線 y=518、把 128px 舊素材放大、平滑/抗鋸齒/發光/柔焦、色板外亂加色且整套不一致、幀間裝備跳位或忽大忽小、遊戲文字/水印/Logo/角標/背景/粒子/烘焙大陰影。
禁止劍脫離右手、禁止畫出原劍造成雙劍、禁止劍身出畫/彎曲/發光、禁止改握持角度
```

### English

**③ English positive (copy whole block)**

```text
[GEAR OUTPUT HARD CONSTRAINTS — all required, reject if any fail]
Task: draw an "equipment overlay" sprite sheet for an existing 2K pixel character — ONLY the equipment appears; the character body must be fully transparent. This is NOT a full character image, it is a transparent accessory layer to composite over the body.
[CANVAS] 512x576 transparent PNG per frame, true alpha 0/255 only; 8 frames in a horizontal strip -> 4096x576; fixed frame width 512.
[COORDINATES] Shares the exact per-frame coordinate system of the body sheet hero_<action>_<DIR>.png: equipment sits on the matching body part, foot baseline y=518, character content y 60..518, nothing out of canvas. Use the same-frame body sheet as the underlay.
[EQUIPMENT ONLY] All non-equipment pixels must be alpha=0; never include the occluded body, face, hair or other clothing; after compositing it must not cover the eyes or face (helmets/masks explicitly marked as exceptions).
[PALETTE] The hero 64-color locked palette (below) is the upper limit; if colors outside it are needed, the whole set (8 directions x 6 actions) must stay consistent and a separate equipment palette must be submitted.
[STYLE] Hand-drawn pixel art, discrete color steps, same pixel density as the 2K full-res sheet; cool key light from upper-left 315 degrees plus warm bounce from below; never upscale low-res assets, no smoothing/antialiasing/glow.
[PER-FRAME] All 8 frames align to the body sheet frame-by-frame (F0 to F0); joints, perspective, occlusion and motion amplitude must match; static parts (e.g. cape drape) may have fewer than 8 unique frames if explicitly noted.
[CLEAN] No text, logo, watermark, badge, background, particles or baked large shadows.

[64-COLOR LOCKED PALETTE — preferred, order irrelevant]
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

[EQUIPMENT] short sword: Straight silver blade about 4 px wide and 56 px long, gold crossguard and brown wrapped grip; right-hand grip angle aligned frame-by-frame; palette silver/gold/brown only

[MOTION ALIGNMENT] 18 fps one-shot, 8 frames: wind-up → raise sword → F4 lunge impact → recover → F7 back to idle F0; bracer/glove sticks to the sword hand with no slip or deformation, cape sweeps back on the swing; equipment never blocks the blade

Hilt must land on the restored right hand of the no-sword base; swing angles F0–F7 match the original sword-bearing sheet (use it as angle reference but do not draw the original sword); never two swords

[FACING CORRECTION] Equipment camera must exactly match the body sheet hero_<action>_<DIR>.png: back view facing away from the viewer (north); never mirror another direction, never change the camera.
```

**④ English negative (copy whole block)**

```text
NEGATIVE: full character drawn, body or face or hair or other clothing included, any opaque pixel outside the equipment, fake checkerboard transparency, semi-transparent pixels, coordinates or scale differing from the body sheet, equipment floating off its body part, covering the eyes or face (except marked helmet/mask), breaking the y=518 baseline, upscaled 128px legacy assets, smoothing, antialiasing, glow, soft focus, arbitrary colors outside the palette or inconsistent across the set, equipment jitter or size flicker between frames, game text, watermark, logo, badge, background, particles, baked large shadows.
no sword leaving the right hand, no original sword drawn (no double sword), no blade out of canvas/bent/glowing, no changed grip angle
```

---

<a id="weapon-n-hurt"></a>

## 28. weapon · N · 短劍 · hurt

| 項 | 值 |
|---|---|
| 參考底圖（機位/設計/對位） | `design/reference/hero_8dir_walk/hero_hurt_N.png` 同幀 |
| 輸出 | `gear_weapon_weapon_hurt_N.png`，4096×576×8 幀、64 色、基線 y=518 |

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【GEAR 輸出硬約束 — 全部滿足，缺一即退】
任務：為既有 2K 像素角色繪製「裝備覆蓋層」精靈表——畫布上只出現裝備本身，角色本體一律透明。這不是完整角色圖，是要疊到角色身上的透明配件層。
【畫布】單幀 512×576 真透明 PNG（alpha 只有 0/255）；8 幀橫排 → 4096×576；幀寬固定 512。
【座標】與角色本體表 hero_<動作>_<DIR>.png 逐幀共用座標系：裝備落在角色對應部位，腳底基準 y=518，角色內容 y 60..518，不出畫。以本體表同幀為底圖疊上去畫。
【只畫裝備】非裝備像素一律 alpha=0；不得連同被遮住的人體、臉、頭髮、其他服裝一起畫；疊上後不得遮住眼睛或臉（頭盔／面罩類明確標註例外）。
【色板】英雄 64 色鎖定色板（見下）為上限；若需色板外顏色，整組 8 向 × 6 動作必須一致並另行提交裝備色板。
【畫法】手繪像素、離散色階、與 2K 整圖同像素密度；左上 315° 冷主光＋底部暖反光；不得用低解析度舊素材放大、不得平滑/抗鋸齒/發光。
【逐幀】8 幀各自與本體表逐幀對位（F0 對 F0），關節透視遮擋動作幅度吻合；靜態配件（如披風垂墜）可少於 8 個 unique 幀但需標註。
【乾淨】無文字、Logo、水印、角標、背景、粒子特效、烘焙大陰影。

【64 色鎖定色板（優先使用，順序無意義）】
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

【裝備】短劍：銀色直劍，劍身約 4px 寬、長約 56px，金色十字護手與棕色纏柄；右手握持角度逐幀對位；只用色板內銀／金／棕階

【動作對位】12 fps 單次 8 幀：後仰→最大後仰→回正→護胸起身→歸位；頭部飾品前甩、披風隨後仰滯後、護腕貼手腕；水平質心可位移但裝備不得脫離部位

劍柄必須落在無劍底板補好的右手上；挥劍 F0–F7 角度與原含劍版一致（可拿原表作角度參考但不要畫出原劍）；不得出現兩把劍

【方向校正】裝備機位須與本體表 hero_<動作>_<DIR>.png 完全一致：正背面，背對鏡頭（北向）；禁止鏡像其他方向、禁止改機位。
```

**② 中文反向（整段複製）**

```text
禁止：畫出完整角色、畫出角色本體/臉/頭髮/其他服裝、非裝備區有任何不透明像素、灰白棋盤格假透明、半透明像素、不同於本體表的座標或縮放、裝備飄離對應部位、遮住眼睛或臉（頭盔/面罩經標註例外除外）、破壞基線 y=518、把 128px 舊素材放大、平滑/抗鋸齒/發光/柔焦、色板外亂加色且整套不一致、幀間裝備跳位或忽大忽小、遊戲文字/水印/Logo/角標/背景/粒子/烘焙大陰影。
禁止劍脫離右手、禁止畫出原劍造成雙劍、禁止劍身出畫/彎曲/發光、禁止改握持角度
```

### English

**③ English positive (copy whole block)**

```text
[GEAR OUTPUT HARD CONSTRAINTS — all required, reject if any fail]
Task: draw an "equipment overlay" sprite sheet for an existing 2K pixel character — ONLY the equipment appears; the character body must be fully transparent. This is NOT a full character image, it is a transparent accessory layer to composite over the body.
[CANVAS] 512x576 transparent PNG per frame, true alpha 0/255 only; 8 frames in a horizontal strip -> 4096x576; fixed frame width 512.
[COORDINATES] Shares the exact per-frame coordinate system of the body sheet hero_<action>_<DIR>.png: equipment sits on the matching body part, foot baseline y=518, character content y 60..518, nothing out of canvas. Use the same-frame body sheet as the underlay.
[EQUIPMENT ONLY] All non-equipment pixels must be alpha=0; never include the occluded body, face, hair or other clothing; after compositing it must not cover the eyes or face (helmets/masks explicitly marked as exceptions).
[PALETTE] The hero 64-color locked palette (below) is the upper limit; if colors outside it are needed, the whole set (8 directions x 6 actions) must stay consistent and a separate equipment palette must be submitted.
[STYLE] Hand-drawn pixel art, discrete color steps, same pixel density as the 2K full-res sheet; cool key light from upper-left 315 degrees plus warm bounce from below; never upscale low-res assets, no smoothing/antialiasing/glow.
[PER-FRAME] All 8 frames align to the body sheet frame-by-frame (F0 to F0); joints, perspective, occlusion and motion amplitude must match; static parts (e.g. cape drape) may have fewer than 8 unique frames if explicitly noted.
[CLEAN] No text, logo, watermark, badge, background, particles or baked large shadows.

[64-COLOR LOCKED PALETTE — preferred, order irrelevant]
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

[EQUIPMENT] short sword: Straight silver blade about 4 px wide and 56 px long, gold crossguard and brown wrapped grip; right-hand grip angle aligned frame-by-frame; palette silver/gold/brown only

[MOTION ALIGNMENT] 12 fps one-shot, 8 frames: recoil → max recoil → recover → guard-and-rise → settle; head accessories whip forward, cape lags on recoil, bracer stays on the wrist; horizontal centroid may shift but equipment never detaches

Hilt must land on the restored right hand of the no-sword base; swing angles F0–F7 match the original sword-bearing sheet (use it as angle reference but do not draw the original sword); never two swords

[FACING CORRECTION] Equipment camera must exactly match the body sheet hero_<action>_<DIR>.png: back view facing away from the viewer (north); never mirror another direction, never change the camera.
```

**④ English negative (copy whole block)**

```text
NEGATIVE: full character drawn, body or face or hair or other clothing included, any opaque pixel outside the equipment, fake checkerboard transparency, semi-transparent pixels, coordinates or scale differing from the body sheet, equipment floating off its body part, covering the eyes or face (except marked helmet/mask), breaking the y=518 baseline, upscaled 128px legacy assets, smoothing, antialiasing, glow, soft focus, arbitrary colors outside the palette or inconsistent across the set, equipment jitter or size flicker between frames, game text, watermark, logo, badge, background, particles, baked large shadows.
no sword leaving the right hand, no original sword drawn (no double sword), no blade out of canvas/bent/glowing, no changed grip angle
```

---

<a id="weapon-n-dead"></a>

## 29. weapon · N · 短劍 · dead

| 項 | 值 |
|---|---|
| 參考底圖（機位/設計/對位） | `design/reference/hero_8dir_walk/hero_dead_N.png` 同幀 |
| 輸出 | `gear_weapon_weapon_dead_N.png`，4096×576×8 幀、64 色、基線 y=518 |

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【GEAR 輸出硬約束 — 全部滿足，缺一即退】
任務：為既有 2K 像素角色繪製「裝備覆蓋層」精靈表——畫布上只出現裝備本身，角色本體一律透明。這不是完整角色圖，是要疊到角色身上的透明配件層。
【畫布】單幀 512×576 真透明 PNG（alpha 只有 0/255）；8 幀橫排 → 4096×576；幀寬固定 512。
【座標】與角色本體表 hero_<動作>_<DIR>.png 逐幀共用座標系：裝備落在角色對應部位，腳底基準 y=518，角色內容 y 60..518，不出畫。以本體表同幀為底圖疊上去畫。
【只畫裝備】非裝備像素一律 alpha=0；不得連同被遮住的人體、臉、頭髮、其他服裝一起畫；疊上後不得遮住眼睛或臉（頭盔／面罩類明確標註例外）。
【色板】英雄 64 色鎖定色板（見下）為上限；若需色板外顏色，整組 8 向 × 6 動作必須一致並另行提交裝備色板。
【畫法】手繪像素、離散色階、與 2K 整圖同像素密度；左上 315° 冷主光＋底部暖反光；不得用低解析度舊素材放大、不得平滑/抗鋸齒/發光。
【逐幀】8 幀各自與本體表逐幀對位（F0 對 F0），關節透視遮擋動作幅度吻合；靜態配件（如披風垂墜）可少於 8 個 unique 幀但需標註。
【乾淨】無文字、Logo、水印、角標、背景、粒子特效、烘焙大陰影。

【64 色鎖定色板（優先使用，順序無意義）】
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

【裝備】短劍：銀色直劍，劍身約 4px 寬、長約 56px，金色十字護手與棕色纏柄；右手握持角度逐幀對位；只用色板內銀／金／棕階

【動作對位】10 fps 單次 8 幀：中招→跪倒→側倒→着地→躺平→F6=F7 保持；披風/飄帶鋪開貼地不穿地（最低 pixel ≤518）、頭飾不掉不漂浮、鞋底朝上時仍對位

劍柄必須落在無劍底板補好的右手上；挥劍 F0–F7 角度與原含劍版一致（可拿原表作角度參考但不要畫出原劍）；不得出現兩把劍

【方向校正】裝備機位須與本體表 hero_<動作>_<DIR>.png 完全一致：正背面，背對鏡頭（北向）；禁止鏡像其他方向、禁止改機位。
```

**② 中文反向（整段複製）**

```text
禁止：畫出完整角色、畫出角色本體/臉/頭髮/其他服裝、非裝備區有任何不透明像素、灰白棋盤格假透明、半透明像素、不同於本體表的座標或縮放、裝備飄離對應部位、遮住眼睛或臉（頭盔/面罩經標註例外除外）、破壞基線 y=518、把 128px 舊素材放大、平滑/抗鋸齒/發光/柔焦、色板外亂加色且整套不一致、幀間裝備跳位或忽大忽小、遊戲文字/水印/Logo/角標/背景/粒子/烘焙大陰影。
禁止劍脫離右手、禁止畫出原劍造成雙劍、禁止劍身出畫/彎曲/發光、禁止改握持角度
```

### English

**③ English positive (copy whole block)**

```text
[GEAR OUTPUT HARD CONSTRAINTS — all required, reject if any fail]
Task: draw an "equipment overlay" sprite sheet for an existing 2K pixel character — ONLY the equipment appears; the character body must be fully transparent. This is NOT a full character image, it is a transparent accessory layer to composite over the body.
[CANVAS] 512x576 transparent PNG per frame, true alpha 0/255 only; 8 frames in a horizontal strip -> 4096x576; fixed frame width 512.
[COORDINATES] Shares the exact per-frame coordinate system of the body sheet hero_<action>_<DIR>.png: equipment sits on the matching body part, foot baseline y=518, character content y 60..518, nothing out of canvas. Use the same-frame body sheet as the underlay.
[EQUIPMENT ONLY] All non-equipment pixels must be alpha=0; never include the occluded body, face, hair or other clothing; after compositing it must not cover the eyes or face (helmets/masks explicitly marked as exceptions).
[PALETTE] The hero 64-color locked palette (below) is the upper limit; if colors outside it are needed, the whole set (8 directions x 6 actions) must stay consistent and a separate equipment palette must be submitted.
[STYLE] Hand-drawn pixel art, discrete color steps, same pixel density as the 2K full-res sheet; cool key light from upper-left 315 degrees plus warm bounce from below; never upscale low-res assets, no smoothing/antialiasing/glow.
[PER-FRAME] All 8 frames align to the body sheet frame-by-frame (F0 to F0); joints, perspective, occlusion and motion amplitude must match; static parts (e.g. cape drape) may have fewer than 8 unique frames if explicitly noted.
[CLEAN] No text, logo, watermark, badge, background, particles or baked large shadows.

[64-COLOR LOCKED PALETTE — preferred, order irrelevant]
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

[EQUIPMENT] short sword: Straight silver blade about 4 px wide and 56 px long, gold crossguard and brown wrapped grip; right-hand grip angle aligned frame-by-frame; palette silver/gold/brown only

[MOTION ALIGNMENT] 10 fps one-shot, 8 frames: hit → kneel → fall sideways → impact → lie flat → F6=F7 hold; cape/ribbons spread on the ground without clipping (lowest pixel <=518), headgear stays on, shoes align even sole-up

Hilt must land on the restored right hand of the no-sword base; swing angles F0–F7 match the original sword-bearing sheet (use it as angle reference but do not draw the original sword); never two swords

[FACING CORRECTION] Equipment camera must exactly match the body sheet hero_<action>_<DIR>.png: back view facing away from the viewer (north); never mirror another direction, never change the camera.
```

**④ English negative (copy whole block)**

```text
NEGATIVE: full character drawn, body or face or hair or other clothing included, any opaque pixel outside the equipment, fake checkerboard transparency, semi-transparent pixels, coordinates or scale differing from the body sheet, equipment floating off its body part, covering the eyes or face (except marked helmet/mask), breaking the y=518 baseline, upscaled 128px legacy assets, smoothing, antialiasing, glow, soft focus, arbitrary colors outside the palette or inconsistent across the set, equipment jitter or size flicker between frames, game text, watermark, logo, badge, background, particles, baked large shadows.
no sword leaving the right hand, no original sword drawn (no double sword), no blade out of canvas/bent/glowing, no changed grip angle
```

---

<a id="weapon-n-attack_wave"></a>

## 30. weapon · N · 短劍 · attack_wave ⛔ 待底圖（劍氣 body 表未提供，禁止產圖）

| 項 | 值 |
|---|---|
| 參考底圖（機位/設計/對位） | `design/reference/hero_8dir_walk/hero_attack_wave_N.png` 同幀 |
| 輸出 | `gear_weapon_weapon_attack_wave_N.png`，4096×576×8 幀、64 色、基線 y=518 |

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【GEAR 輸出硬約束 — 全部滿足，缺一即退】
任務：為既有 2K 像素角色繪製「裝備覆蓋層」精靈表——畫布上只出現裝備本身，角色本體一律透明。這不是完整角色圖，是要疊到角色身上的透明配件層。
【畫布】單幀 512×576 真透明 PNG（alpha 只有 0/255）；8 幀橫排 → 4096×576；幀寬固定 512。
【座標】與角色本體表 hero_<動作>_<DIR>.png 逐幀共用座標系：裝備落在角色對應部位，腳底基準 y=518，角色內容 y 60..518，不出畫。以本體表同幀為底圖疊上去畫。
【只畫裝備】非裝備像素一律 alpha=0；不得連同被遮住的人體、臉、頭髮、其他服裝一起畫；疊上後不得遮住眼睛或臉（頭盔／面罩類明確標註例外）。
【色板】英雄 64 色鎖定色板（見下）為上限；若需色板外顏色，整組 8 向 × 6 動作必須一致並另行提交裝備色板。
【畫法】手繪像素、離散色階、與 2K 整圖同像素密度；左上 315° 冷主光＋底部暖反光；不得用低解析度舊素材放大、不得平滑/抗鋸齒/發光。
【逐幀】8 幀各自與本體表逐幀對位（F0 對 F0），關節透視遮擋動作幅度吻合；靜態配件（如披風垂墜）可少於 8 個 unique 幀但需標註。
【乾淨】無文字、Logo、水印、角標、背景、粒子特效、烘焙大陰影。

【64 色鎖定色板（優先使用，順序無意義）】
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

【裝備】短劍：銀色直劍，劍身約 4px 寬、長約 56px，金色十字護手與棕色纏柄；右手握持角度逐幀對位；只用色板內銀／金／棕階

【動作對位】18 fps 單次 8 幀：站樁水平推送、質心水平位移 ≤12px；F3 劍氣脫手視覺幀，氣刃只在 F3/F4；護腕貼手腕、披風向後小幅擺；**須以劍氣 body 表 hero_attack_wave_<DIR>.png 同幀為底圖**

劍柄必須落在無劍底板補好的右手上；挥劍 F0–F7 角度與原含劍版一致（可拿原表作角度參考但不要畫出原劍）；不得出現兩把劍

【方向校正】裝備機位須與本體表 hero_<動作>_<DIR>.png 完全一致：正背面，背對鏡頭（北向）；禁止鏡像其他方向、禁止改機位。
```

**② 中文反向（整段複製）**

```text
禁止：畫出完整角色、畫出角色本體/臉/頭髮/其他服裝、非裝備區有任何不透明像素、灰白棋盤格假透明、半透明像素、不同於本體表的座標或縮放、裝備飄離對應部位、遮住眼睛或臉（頭盔/面罩經標註例外除外）、破壞基線 y=518、把 128px 舊素材放大、平滑/抗鋸齒/發光/柔焦、色板外亂加色且整套不一致、幀間裝備跳位或忽大忽小、遊戲文字/水印/Logo/角標/背景/粒子/烘焙大陰影。
禁止劍脫離右手、禁止畫出原劍造成雙劍、禁止劍身出畫/彎曲/發光、禁止改握持角度
```

### English

**③ English positive (copy whole block)**

```text
[GEAR OUTPUT HARD CONSTRAINTS — all required, reject if any fail]
Task: draw an "equipment overlay" sprite sheet for an existing 2K pixel character — ONLY the equipment appears; the character body must be fully transparent. This is NOT a full character image, it is a transparent accessory layer to composite over the body.
[CANVAS] 512x576 transparent PNG per frame, true alpha 0/255 only; 8 frames in a horizontal strip -> 4096x576; fixed frame width 512.
[COORDINATES] Shares the exact per-frame coordinate system of the body sheet hero_<action>_<DIR>.png: equipment sits on the matching body part, foot baseline y=518, character content y 60..518, nothing out of canvas. Use the same-frame body sheet as the underlay.
[EQUIPMENT ONLY] All non-equipment pixels must be alpha=0; never include the occluded body, face, hair or other clothing; after compositing it must not cover the eyes or face (helmets/masks explicitly marked as exceptions).
[PALETTE] The hero 64-color locked palette (below) is the upper limit; if colors outside it are needed, the whole set (8 directions x 6 actions) must stay consistent and a separate equipment palette must be submitted.
[STYLE] Hand-drawn pixel art, discrete color steps, same pixel density as the 2K full-res sheet; cool key light from upper-left 315 degrees plus warm bounce from below; never upscale low-res assets, no smoothing/antialiasing/glow.
[PER-FRAME] All 8 frames align to the body sheet frame-by-frame (F0 to F0); joints, perspective, occlusion and motion amplitude must match; static parts (e.g. cape drape) may have fewer than 8 unique frames if explicitly noted.
[CLEAN] No text, logo, watermark, badge, background, particles or baked large shadows.

[64-COLOR LOCKED PALETTE — preferred, order irrelevant]
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

[EQUIPMENT] short sword: Straight silver blade about 4 px wide and 56 px long, gold crossguard and brown wrapped grip; right-hand grip angle aligned frame-by-frame; palette silver/gold/brown only

[MOTION ALIGNMENT] 18 fps one-shot, 8 frames: grounded horizontal push, centroid shift <=12 px; F3 is the wave-release visual frame, blade-energy only on F3/F4; bracer stays on wrist, cape sways slightly back; **must use the wave body sheet hero_attack_wave_<DIR>.png as same-frame underlay**

Hilt must land on the restored right hand of the no-sword base; swing angles F0–F7 match the original sword-bearing sheet (use it as angle reference but do not draw the original sword); never two swords

[FACING CORRECTION] Equipment camera must exactly match the body sheet hero_<action>_<DIR>.png: back view facing away from the viewer (north); never mirror another direction, never change the camera.
```

**④ English negative (copy whole block)**

```text
NEGATIVE: full character drawn, body or face or hair or other clothing included, any opaque pixel outside the equipment, fake checkerboard transparency, semi-transparent pixels, coordinates or scale differing from the body sheet, equipment floating off its body part, covering the eyes or face (except marked helmet/mask), breaking the y=518 baseline, upscaled 128px legacy assets, smoothing, antialiasing, glow, soft focus, arbitrary colors outside the palette or inconsistent across the set, equipment jitter or size flicker between frames, game text, watermark, logo, badge, background, particles, baked large shadows.
no sword leaving the right hand, no original sword drawn (no double sword), no blade out of canvas/bent/glowing, no changed grip angle
```

---

<a id="weapon-nw-walk"></a>

## 31. weapon · NW · 短劍 · walk

| 項 | 值 |
|---|---|
| 參考底圖（機位/設計/對位） | `design/reference/hero_8dir_walk/hero_walk_NW.png` 同幀 |
| 輸出 | `gear_weapon_weapon_walk_NW.png`，4096×576×8 幀、64 色、基線 y=518 |

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【GEAR 輸出硬約束 — 全部滿足，缺一即退】
任務：為既有 2K 像素角色繪製「裝備覆蓋層」精靈表——畫布上只出現裝備本身，角色本體一律透明。這不是完整角色圖，是要疊到角色身上的透明配件層。
【畫布】單幀 512×576 真透明 PNG（alpha 只有 0/255）；8 幀橫排 → 4096×576；幀寬固定 512。
【座標】與角色本體表 hero_<動作>_<DIR>.png 逐幀共用座標系：裝備落在角色對應部位，腳底基準 y=518，角色內容 y 60..518，不出畫。以本體表同幀為底圖疊上去畫。
【只畫裝備】非裝備像素一律 alpha=0；不得連同被遮住的人體、臉、頭髮、其他服裝一起畫；疊上後不得遮住眼睛或臉（頭盔／面罩類明確標註例外）。
【色板】英雄 64 色鎖定色板（見下）為上限；若需色板外顏色，整組 8 向 × 6 動作必須一致並另行提交裝備色板。
【畫法】手繪像素、離散色階、與 2K 整圖同像素密度；左上 315° 冷主光＋底部暖反光；不得用低解析度舊素材放大、不得平滑/抗鋸齒/發光。
【逐幀】8 幀各自與本體表逐幀對位（F0 對 F0），關節透視遮擋動作幅度吻合；靜態配件（如披風垂墜）可少於 8 個 unique 幀但需標註。
【乾淨】無文字、Logo、水印、角標、背景、粒子特效、烘焙大陰影。

【64 色鎖定色板（優先使用，順序無意義）】
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

【裝備】短劍：銀色直劍，劍身約 4px 寬、長約 56px，金色十字護手與棕色纏柄；右手握持角度逐幀對位；只用色板內銀／金／棕階

【動作對位】11 fps 循環 8 幀：裝備隨走路相位擺動——頭部飾品微幅上下、披風/飄帶滯後半拍、護腕隨手臂前後、腿部裝備跟隨邁步；F0 與 F7 銜接一致，無跳位

劍柄必須落在無劍底板補好的右手上；挥劍 F0–F7 角度與原含劍版一致（可拿原表作角度參考但不要畫出原劍）；不得出現兩把劍

【方向校正】裝備機位須與本體表 hero_<動作>_<DIR>.png 完全一致：斜向畫面左上的 3/4 背面（西北向）；禁止鏡像其他方向、禁止改機位。
```

**② 中文反向（整段複製）**

```text
禁止：畫出完整角色、畫出角色本體/臉/頭髮/其他服裝、非裝備區有任何不透明像素、灰白棋盤格假透明、半透明像素、不同於本體表的座標或縮放、裝備飄離對應部位、遮住眼睛或臉（頭盔/面罩經標註例外除外）、破壞基線 y=518、把 128px 舊素材放大、平滑/抗鋸齒/發光/柔焦、色板外亂加色且整套不一致、幀間裝備跳位或忽大忽小、遊戲文字/水印/Logo/角標/背景/粒子/烘焙大陰影。
禁止劍脫離右手、禁止畫出原劍造成雙劍、禁止劍身出畫/彎曲/發光、禁止改握持角度
```

### English

**③ English positive (copy whole block)**

```text
[GEAR OUTPUT HARD CONSTRAINTS — all required, reject if any fail]
Task: draw an "equipment overlay" sprite sheet for an existing 2K pixel character — ONLY the equipment appears; the character body must be fully transparent. This is NOT a full character image, it is a transparent accessory layer to composite over the body.
[CANVAS] 512x576 transparent PNG per frame, true alpha 0/255 only; 8 frames in a horizontal strip -> 4096x576; fixed frame width 512.
[COORDINATES] Shares the exact per-frame coordinate system of the body sheet hero_<action>_<DIR>.png: equipment sits on the matching body part, foot baseline y=518, character content y 60..518, nothing out of canvas. Use the same-frame body sheet as the underlay.
[EQUIPMENT ONLY] All non-equipment pixels must be alpha=0; never include the occluded body, face, hair or other clothing; after compositing it must not cover the eyes or face (helmets/masks explicitly marked as exceptions).
[PALETTE] The hero 64-color locked palette (below) is the upper limit; if colors outside it are needed, the whole set (8 directions x 6 actions) must stay consistent and a separate equipment palette must be submitted.
[STYLE] Hand-drawn pixel art, discrete color steps, same pixel density as the 2K full-res sheet; cool key light from upper-left 315 degrees plus warm bounce from below; never upscale low-res assets, no smoothing/antialiasing/glow.
[PER-FRAME] All 8 frames align to the body sheet frame-by-frame (F0 to F0); joints, perspective, occlusion and motion amplitude must match; static parts (e.g. cape drape) may have fewer than 8 unique frames if explicitly noted.
[CLEAN] No text, logo, watermark, badge, background, particles or baked large shadows.

[64-COLOR LOCKED PALETTE — preferred, order irrelevant]
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

[EQUIPMENT] short sword: Straight silver blade about 4 px wide and 56 px long, gold crossguard and brown wrapped grip; right-hand grip angle aligned frame-by-frame; palette silver/gold/brown only

[MOTION ALIGNMENT] 11 fps loop, 8 frames: equipment follows the walk cycle — head accessories bob slightly, cape/ribbons lag half a beat, bracer follows arm swing, leg gear follows the stride; F0 and F7 connect seamlessly with no jump

Hilt must land on the restored right hand of the no-sword base; swing angles F0–F7 match the original sword-bearing sheet (use it as angle reference but do not draw the original sword); never two swords

[FACING CORRECTION] Equipment camera must exactly match the body sheet hero_<action>_<DIR>.png: three-quarter back view facing upper-left (north-west); never mirror another direction, never change the camera.
```

**④ English negative (copy whole block)**

```text
NEGATIVE: full character drawn, body or face or hair or other clothing included, any opaque pixel outside the equipment, fake checkerboard transparency, semi-transparent pixels, coordinates or scale differing from the body sheet, equipment floating off its body part, covering the eyes or face (except marked helmet/mask), breaking the y=518 baseline, upscaled 128px legacy assets, smoothing, antialiasing, glow, soft focus, arbitrary colors outside the palette or inconsistent across the set, equipment jitter or size flicker between frames, game text, watermark, logo, badge, background, particles, baked large shadows.
no sword leaving the right hand, no original sword drawn (no double sword), no blade out of canvas/bent/glowing, no changed grip angle
```

---

<a id="weapon-nw-idle"></a>

## 32. weapon · NW · 短劍 · idle

| 項 | 值 |
|---|---|
| 參考底圖（機位/設計/對位） | `design/reference/hero_8dir_walk/hero_idle_NW.png` 同幀 |
| 輸出 | `gear_weapon_weapon_idle_NW.png`，4096×576×8 幀、64 色、基線 y=518 |

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【GEAR 輸出硬約束 — 全部滿足，缺一即退】
任務：為既有 2K 像素角色繪製「裝備覆蓋層」精靈表——畫布上只出現裝備本身，角色本體一律透明。這不是完整角色圖，是要疊到角色身上的透明配件層。
【畫布】單幀 512×576 真透明 PNG（alpha 只有 0/255）；8 幀橫排 → 4096×576；幀寬固定 512。
【座標】與角色本體表 hero_<動作>_<DIR>.png 逐幀共用座標系：裝備落在角色對應部位，腳底基準 y=518，角色內容 y 60..518，不出畫。以本體表同幀為底圖疊上去畫。
【只畫裝備】非裝備像素一律 alpha=0；不得連同被遮住的人體、臉、頭髮、其他服裝一起畫；疊上後不得遮住眼睛或臉（頭盔／面罩類明確標註例外）。
【色板】英雄 64 色鎖定色板（見下）為上限；若需色板外顏色，整組 8 向 × 6 動作必須一致並另行提交裝備色板。
【畫法】手繪像素、離散色階、與 2K 整圖同像素密度；左上 315° 冷主光＋底部暖反光；不得用低解析度舊素材放大、不得平滑/抗鋸齒/發光。
【逐幀】8 幀各自與本體表逐幀對位（F0 對 F0），關節透視遮擋動作幅度吻合；靜態配件（如披風垂墜）可少於 8 個 unique 幀但需標註。
【乾淨】無文字、Logo、水印、角標、背景、粒子特效、烘焙大陰影。

【64 色鎖定色板（優先使用，順序無意義）】
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

【裝備】短劍：銀色直劍，劍身約 4px 寬、長約 56px，金色十字護手與棕色纏柄；右手握持角度逐幀對位；只用色板內銀／金／棕階

【動作對位】6 fps 循環 8 幀：裝備只有呼吸級微動（1–2px），質心不动；披風/飄帶末端 1px 餘擺；不得出現走路幅度

劍柄必須落在無劍底板補好的右手上；挥劍 F0–F7 角度與原含劍版一致（可拿原表作角度參考但不要畫出原劍）；不得出現兩把劍

【方向校正】裝備機位須與本體表 hero_<動作>_<DIR>.png 完全一致：斜向畫面左上的 3/4 背面（西北向）；禁止鏡像其他方向、禁止改機位。
```

**② 中文反向（整段複製）**

```text
禁止：畫出完整角色、畫出角色本體/臉/頭髮/其他服裝、非裝備區有任何不透明像素、灰白棋盤格假透明、半透明像素、不同於本體表的座標或縮放、裝備飄離對應部位、遮住眼睛或臉（頭盔/面罩經標註例外除外）、破壞基線 y=518、把 128px 舊素材放大、平滑/抗鋸齒/發光/柔焦、色板外亂加色且整套不一致、幀間裝備跳位或忽大忽小、遊戲文字/水印/Logo/角標/背景/粒子/烘焙大陰影。
禁止劍脫離右手、禁止畫出原劍造成雙劍、禁止劍身出畫/彎曲/發光、禁止改握持角度
```

### English

**③ English positive (copy whole block)**

```text
[GEAR OUTPUT HARD CONSTRAINTS — all required, reject if any fail]
Task: draw an "equipment overlay" sprite sheet for an existing 2K pixel character — ONLY the equipment appears; the character body must be fully transparent. This is NOT a full character image, it is a transparent accessory layer to composite over the body.
[CANVAS] 512x576 transparent PNG per frame, true alpha 0/255 only; 8 frames in a horizontal strip -> 4096x576; fixed frame width 512.
[COORDINATES] Shares the exact per-frame coordinate system of the body sheet hero_<action>_<DIR>.png: equipment sits on the matching body part, foot baseline y=518, character content y 60..518, nothing out of canvas. Use the same-frame body sheet as the underlay.
[EQUIPMENT ONLY] All non-equipment pixels must be alpha=0; never include the occluded body, face, hair or other clothing; after compositing it must not cover the eyes or face (helmets/masks explicitly marked as exceptions).
[PALETTE] The hero 64-color locked palette (below) is the upper limit; if colors outside it are needed, the whole set (8 directions x 6 actions) must stay consistent and a separate equipment palette must be submitted.
[STYLE] Hand-drawn pixel art, discrete color steps, same pixel density as the 2K full-res sheet; cool key light from upper-left 315 degrees plus warm bounce from below; never upscale low-res assets, no smoothing/antialiasing/glow.
[PER-FRAME] All 8 frames align to the body sheet frame-by-frame (F0 to F0); joints, perspective, occlusion and motion amplitude must match; static parts (e.g. cape drape) may have fewer than 8 unique frames if explicitly noted.
[CLEAN] No text, logo, watermark, badge, background, particles or baked large shadows.

[64-COLOR LOCKED PALETTE — preferred, order irrelevant]
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

[EQUIPMENT] short sword: Straight silver blade about 4 px wide and 56 px long, gold crossguard and brown wrapped grip; right-hand grip angle aligned frame-by-frame; palette silver/gold/brown only

[MOTION ALIGNMENT] 6 fps loop, 8 frames: equipment only breathing-level micro-motion (1–2 px), centroid fixed; 1 px residual sway at cape/ribbon tips; no walk-scale movement

Hilt must land on the restored right hand of the no-sword base; swing angles F0–F7 match the original sword-bearing sheet (use it as angle reference but do not draw the original sword); never two swords

[FACING CORRECTION] Equipment camera must exactly match the body sheet hero_<action>_<DIR>.png: three-quarter back view facing upper-left (north-west); never mirror another direction, never change the camera.
```

**④ English negative (copy whole block)**

```text
NEGATIVE: full character drawn, body or face or hair or other clothing included, any opaque pixel outside the equipment, fake checkerboard transparency, semi-transparent pixels, coordinates or scale differing from the body sheet, equipment floating off its body part, covering the eyes or face (except marked helmet/mask), breaking the y=518 baseline, upscaled 128px legacy assets, smoothing, antialiasing, glow, soft focus, arbitrary colors outside the palette or inconsistent across the set, equipment jitter or size flicker between frames, game text, watermark, logo, badge, background, particles, baked large shadows.
no sword leaving the right hand, no original sword drawn (no double sword), no blade out of canvas/bent/glowing, no changed grip angle
```

---

<a id="weapon-nw-attack"></a>

## 33. weapon · NW · 短劍 · attack

| 項 | 值 |
|---|---|
| 參考底圖（機位/設計/對位） | `design/reference/hero_8dir_walk/hero_attack_NW.png` 同幀 |
| 輸出 | `gear_weapon_weapon_attack_NW.png`，4096×576×8 幀、64 色、基線 y=518 |

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【GEAR 輸出硬約束 — 全部滿足，缺一即退】
任務：為既有 2K 像素角色繪製「裝備覆蓋層」精靈表——畫布上只出現裝備本身，角色本體一律透明。這不是完整角色圖，是要疊到角色身上的透明配件層。
【畫布】單幀 512×576 真透明 PNG（alpha 只有 0/255）；8 幀橫排 → 4096×576；幀寬固定 512。
【座標】與角色本體表 hero_<動作>_<DIR>.png 逐幀共用座標系：裝備落在角色對應部位，腳底基準 y=518，角色內容 y 60..518，不出畫。以本體表同幀為底圖疊上去畫。
【只畫裝備】非裝備像素一律 alpha=0；不得連同被遮住的人體、臉、頭髮、其他服裝一起畫；疊上後不得遮住眼睛或臉（頭盔／面罩類明確標註例外）。
【色板】英雄 64 色鎖定色板（見下）為上限；若需色板外顏色，整組 8 向 × 6 動作必須一致並另行提交裝備色板。
【畫法】手繪像素、離散色階、與 2K 整圖同像素密度；左上 315° 冷主光＋底部暖反光；不得用低解析度舊素材放大、不得平滑/抗鋸齒/發光。
【逐幀】8 幀各自與本體表逐幀對位（F0 對 F0），關節透視遮擋動作幅度吻合；靜態配件（如披風垂墜）可少於 8 個 unique 幀但需標註。
【乾淨】無文字、Logo、水印、角標、背景、粒子特效、烘焙大陰影。

【64 色鎖定色板（優先使用，順序無意義）】
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

【裝備】短劍：銀色直劍，劍身約 4px 寬、長約 56px，金色十字護手與棕色纏柄；右手握持角度逐幀對位；只用色板內銀／金／棕階

【動作對位】18 fps 單次 8 幀：後撤蓄力→舉劍→F4 前衝命中→收勢→F7 回 idle F0；護腕/護手貼持劍手不脫手不變形，披風在挥劍時向後甩；裝備不得擋住劍身

劍柄必須落在無劍底板補好的右手上；挥劍 F0–F7 角度與原含劍版一致（可拿原表作角度參考但不要畫出原劍）；不得出現兩把劍

【方向校正】裝備機位須與本體表 hero_<動作>_<DIR>.png 完全一致：斜向畫面左上的 3/4 背面（西北向）；禁止鏡像其他方向、禁止改機位。
```

**② 中文反向（整段複製）**

```text
禁止：畫出完整角色、畫出角色本體/臉/頭髮/其他服裝、非裝備區有任何不透明像素、灰白棋盤格假透明、半透明像素、不同於本體表的座標或縮放、裝備飄離對應部位、遮住眼睛或臉（頭盔/面罩經標註例外除外）、破壞基線 y=518、把 128px 舊素材放大、平滑/抗鋸齒/發光/柔焦、色板外亂加色且整套不一致、幀間裝備跳位或忽大忽小、遊戲文字/水印/Logo/角標/背景/粒子/烘焙大陰影。
禁止劍脫離右手、禁止畫出原劍造成雙劍、禁止劍身出畫/彎曲/發光、禁止改握持角度
```

### English

**③ English positive (copy whole block)**

```text
[GEAR OUTPUT HARD CONSTRAINTS — all required, reject if any fail]
Task: draw an "equipment overlay" sprite sheet for an existing 2K pixel character — ONLY the equipment appears; the character body must be fully transparent. This is NOT a full character image, it is a transparent accessory layer to composite over the body.
[CANVAS] 512x576 transparent PNG per frame, true alpha 0/255 only; 8 frames in a horizontal strip -> 4096x576; fixed frame width 512.
[COORDINATES] Shares the exact per-frame coordinate system of the body sheet hero_<action>_<DIR>.png: equipment sits on the matching body part, foot baseline y=518, character content y 60..518, nothing out of canvas. Use the same-frame body sheet as the underlay.
[EQUIPMENT ONLY] All non-equipment pixels must be alpha=0; never include the occluded body, face, hair or other clothing; after compositing it must not cover the eyes or face (helmets/masks explicitly marked as exceptions).
[PALETTE] The hero 64-color locked palette (below) is the upper limit; if colors outside it are needed, the whole set (8 directions x 6 actions) must stay consistent and a separate equipment palette must be submitted.
[STYLE] Hand-drawn pixel art, discrete color steps, same pixel density as the 2K full-res sheet; cool key light from upper-left 315 degrees plus warm bounce from below; never upscale low-res assets, no smoothing/antialiasing/glow.
[PER-FRAME] All 8 frames align to the body sheet frame-by-frame (F0 to F0); joints, perspective, occlusion and motion amplitude must match; static parts (e.g. cape drape) may have fewer than 8 unique frames if explicitly noted.
[CLEAN] No text, logo, watermark, badge, background, particles or baked large shadows.

[64-COLOR LOCKED PALETTE — preferred, order irrelevant]
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

[EQUIPMENT] short sword: Straight silver blade about 4 px wide and 56 px long, gold crossguard and brown wrapped grip; right-hand grip angle aligned frame-by-frame; palette silver/gold/brown only

[MOTION ALIGNMENT] 18 fps one-shot, 8 frames: wind-up → raise sword → F4 lunge impact → recover → F7 back to idle F0; bracer/glove sticks to the sword hand with no slip or deformation, cape sweeps back on the swing; equipment never blocks the blade

Hilt must land on the restored right hand of the no-sword base; swing angles F0–F7 match the original sword-bearing sheet (use it as angle reference but do not draw the original sword); never two swords

[FACING CORRECTION] Equipment camera must exactly match the body sheet hero_<action>_<DIR>.png: three-quarter back view facing upper-left (north-west); never mirror another direction, never change the camera.
```

**④ English negative (copy whole block)**

```text
NEGATIVE: full character drawn, body or face or hair or other clothing included, any opaque pixel outside the equipment, fake checkerboard transparency, semi-transparent pixels, coordinates or scale differing from the body sheet, equipment floating off its body part, covering the eyes or face (except marked helmet/mask), breaking the y=518 baseline, upscaled 128px legacy assets, smoothing, antialiasing, glow, soft focus, arbitrary colors outside the palette or inconsistent across the set, equipment jitter or size flicker between frames, game text, watermark, logo, badge, background, particles, baked large shadows.
no sword leaving the right hand, no original sword drawn (no double sword), no blade out of canvas/bent/glowing, no changed grip angle
```

---

<a id="weapon-nw-hurt"></a>

## 34. weapon · NW · 短劍 · hurt

| 項 | 值 |
|---|---|
| 參考底圖（機位/設計/對位） | `design/reference/hero_8dir_walk/hero_hurt_NW.png` 同幀 |
| 輸出 | `gear_weapon_weapon_hurt_NW.png`，4096×576×8 幀、64 色、基線 y=518 |

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【GEAR 輸出硬約束 — 全部滿足，缺一即退】
任務：為既有 2K 像素角色繪製「裝備覆蓋層」精靈表——畫布上只出現裝備本身，角色本體一律透明。這不是完整角色圖，是要疊到角色身上的透明配件層。
【畫布】單幀 512×576 真透明 PNG（alpha 只有 0/255）；8 幀橫排 → 4096×576；幀寬固定 512。
【座標】與角色本體表 hero_<動作>_<DIR>.png 逐幀共用座標系：裝備落在角色對應部位，腳底基準 y=518，角色內容 y 60..518，不出畫。以本體表同幀為底圖疊上去畫。
【只畫裝備】非裝備像素一律 alpha=0；不得連同被遮住的人體、臉、頭髮、其他服裝一起畫；疊上後不得遮住眼睛或臉（頭盔／面罩類明確標註例外）。
【色板】英雄 64 色鎖定色板（見下）為上限；若需色板外顏色，整組 8 向 × 6 動作必須一致並另行提交裝備色板。
【畫法】手繪像素、離散色階、與 2K 整圖同像素密度；左上 315° 冷主光＋底部暖反光；不得用低解析度舊素材放大、不得平滑/抗鋸齒/發光。
【逐幀】8 幀各自與本體表逐幀對位（F0 對 F0），關節透視遮擋動作幅度吻合；靜態配件（如披風垂墜）可少於 8 個 unique 幀但需標註。
【乾淨】無文字、Logo、水印、角標、背景、粒子特效、烘焙大陰影。

【64 色鎖定色板（優先使用，順序無意義）】
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

【裝備】短劍：銀色直劍，劍身約 4px 寬、長約 56px，金色十字護手與棕色纏柄；右手握持角度逐幀對位；只用色板內銀／金／棕階

【動作對位】12 fps 單次 8 幀：後仰→最大後仰→回正→護胸起身→歸位；頭部飾品前甩、披風隨後仰滯後、護腕貼手腕；水平質心可位移但裝備不得脫離部位

劍柄必須落在無劍底板補好的右手上；挥劍 F0–F7 角度與原含劍版一致（可拿原表作角度參考但不要畫出原劍）；不得出現兩把劍

【方向校正】裝備機位須與本體表 hero_<動作>_<DIR>.png 完全一致：斜向畫面左上的 3/4 背面（西北向）；禁止鏡像其他方向、禁止改機位。
```

**② 中文反向（整段複製）**

```text
禁止：畫出完整角色、畫出角色本體/臉/頭髮/其他服裝、非裝備區有任何不透明像素、灰白棋盤格假透明、半透明像素、不同於本體表的座標或縮放、裝備飄離對應部位、遮住眼睛或臉（頭盔/面罩經標註例外除外）、破壞基線 y=518、把 128px 舊素材放大、平滑/抗鋸齒/發光/柔焦、色板外亂加色且整套不一致、幀間裝備跳位或忽大忽小、遊戲文字/水印/Logo/角標/背景/粒子/烘焙大陰影。
禁止劍脫離右手、禁止畫出原劍造成雙劍、禁止劍身出畫/彎曲/發光、禁止改握持角度
```

### English

**③ English positive (copy whole block)**

```text
[GEAR OUTPUT HARD CONSTRAINTS — all required, reject if any fail]
Task: draw an "equipment overlay" sprite sheet for an existing 2K pixel character — ONLY the equipment appears; the character body must be fully transparent. This is NOT a full character image, it is a transparent accessory layer to composite over the body.
[CANVAS] 512x576 transparent PNG per frame, true alpha 0/255 only; 8 frames in a horizontal strip -> 4096x576; fixed frame width 512.
[COORDINATES] Shares the exact per-frame coordinate system of the body sheet hero_<action>_<DIR>.png: equipment sits on the matching body part, foot baseline y=518, character content y 60..518, nothing out of canvas. Use the same-frame body sheet as the underlay.
[EQUIPMENT ONLY] All non-equipment pixels must be alpha=0; never include the occluded body, face, hair or other clothing; after compositing it must not cover the eyes or face (helmets/masks explicitly marked as exceptions).
[PALETTE] The hero 64-color locked palette (below) is the upper limit; if colors outside it are needed, the whole set (8 directions x 6 actions) must stay consistent and a separate equipment palette must be submitted.
[STYLE] Hand-drawn pixel art, discrete color steps, same pixel density as the 2K full-res sheet; cool key light from upper-left 315 degrees plus warm bounce from below; never upscale low-res assets, no smoothing/antialiasing/glow.
[PER-FRAME] All 8 frames align to the body sheet frame-by-frame (F0 to F0); joints, perspective, occlusion and motion amplitude must match; static parts (e.g. cape drape) may have fewer than 8 unique frames if explicitly noted.
[CLEAN] No text, logo, watermark, badge, background, particles or baked large shadows.

[64-COLOR LOCKED PALETTE — preferred, order irrelevant]
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

[EQUIPMENT] short sword: Straight silver blade about 4 px wide and 56 px long, gold crossguard and brown wrapped grip; right-hand grip angle aligned frame-by-frame; palette silver/gold/brown only

[MOTION ALIGNMENT] 12 fps one-shot, 8 frames: recoil → max recoil → recover → guard-and-rise → settle; head accessories whip forward, cape lags on recoil, bracer stays on the wrist; horizontal centroid may shift but equipment never detaches

Hilt must land on the restored right hand of the no-sword base; swing angles F0–F7 match the original sword-bearing sheet (use it as angle reference but do not draw the original sword); never two swords

[FACING CORRECTION] Equipment camera must exactly match the body sheet hero_<action>_<DIR>.png: three-quarter back view facing upper-left (north-west); never mirror another direction, never change the camera.
```

**④ English negative (copy whole block)**

```text
NEGATIVE: full character drawn, body or face or hair or other clothing included, any opaque pixel outside the equipment, fake checkerboard transparency, semi-transparent pixels, coordinates or scale differing from the body sheet, equipment floating off its body part, covering the eyes or face (except marked helmet/mask), breaking the y=518 baseline, upscaled 128px legacy assets, smoothing, antialiasing, glow, soft focus, arbitrary colors outside the palette or inconsistent across the set, equipment jitter or size flicker between frames, game text, watermark, logo, badge, background, particles, baked large shadows.
no sword leaving the right hand, no original sword drawn (no double sword), no blade out of canvas/bent/glowing, no changed grip angle
```

---

<a id="weapon-nw-dead"></a>

## 35. weapon · NW · 短劍 · dead

| 項 | 值 |
|---|---|
| 參考底圖（機位/設計/對位） | `design/reference/hero_8dir_walk/hero_dead_NW.png` 同幀 |
| 輸出 | `gear_weapon_weapon_dead_NW.png`，4096×576×8 幀、64 色、基線 y=518 |

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【GEAR 輸出硬約束 — 全部滿足，缺一即退】
任務：為既有 2K 像素角色繪製「裝備覆蓋層」精靈表——畫布上只出現裝備本身，角色本體一律透明。這不是完整角色圖，是要疊到角色身上的透明配件層。
【畫布】單幀 512×576 真透明 PNG（alpha 只有 0/255）；8 幀橫排 → 4096×576；幀寬固定 512。
【座標】與角色本體表 hero_<動作>_<DIR>.png 逐幀共用座標系：裝備落在角色對應部位，腳底基準 y=518，角色內容 y 60..518，不出畫。以本體表同幀為底圖疊上去畫。
【只畫裝備】非裝備像素一律 alpha=0；不得連同被遮住的人體、臉、頭髮、其他服裝一起畫；疊上後不得遮住眼睛或臉（頭盔／面罩類明確標註例外）。
【色板】英雄 64 色鎖定色板（見下）為上限；若需色板外顏色，整組 8 向 × 6 動作必須一致並另行提交裝備色板。
【畫法】手繪像素、離散色階、與 2K 整圖同像素密度；左上 315° 冷主光＋底部暖反光；不得用低解析度舊素材放大、不得平滑/抗鋸齒/發光。
【逐幀】8 幀各自與本體表逐幀對位（F0 對 F0），關節透視遮擋動作幅度吻合；靜態配件（如披風垂墜）可少於 8 個 unique 幀但需標註。
【乾淨】無文字、Logo、水印、角標、背景、粒子特效、烘焙大陰影。

【64 色鎖定色板（優先使用，順序無意義）】
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

【裝備】短劍：銀色直劍，劍身約 4px 寬、長約 56px，金色十字護手與棕色纏柄；右手握持角度逐幀對位；只用色板內銀／金／棕階

【動作對位】10 fps 單次 8 幀：中招→跪倒→側倒→着地→躺平→F6=F7 保持；披風/飄帶鋪開貼地不穿地（最低 pixel ≤518）、頭飾不掉不漂浮、鞋底朝上時仍對位

劍柄必須落在無劍底板補好的右手上；挥劍 F0–F7 角度與原含劍版一致（可拿原表作角度參考但不要畫出原劍）；不得出現兩把劍

【方向校正】裝備機位須與本體表 hero_<動作>_<DIR>.png 完全一致：斜向畫面左上的 3/4 背面（西北向）；禁止鏡像其他方向、禁止改機位。
```

**② 中文反向（整段複製）**

```text
禁止：畫出完整角色、畫出角色本體/臉/頭髮/其他服裝、非裝備區有任何不透明像素、灰白棋盤格假透明、半透明像素、不同於本體表的座標或縮放、裝備飄離對應部位、遮住眼睛或臉（頭盔/面罩經標註例外除外）、破壞基線 y=518、把 128px 舊素材放大、平滑/抗鋸齒/發光/柔焦、色板外亂加色且整套不一致、幀間裝備跳位或忽大忽小、遊戲文字/水印/Logo/角標/背景/粒子/烘焙大陰影。
禁止劍脫離右手、禁止畫出原劍造成雙劍、禁止劍身出畫/彎曲/發光、禁止改握持角度
```

### English

**③ English positive (copy whole block)**

```text
[GEAR OUTPUT HARD CONSTRAINTS — all required, reject if any fail]
Task: draw an "equipment overlay" sprite sheet for an existing 2K pixel character — ONLY the equipment appears; the character body must be fully transparent. This is NOT a full character image, it is a transparent accessory layer to composite over the body.
[CANVAS] 512x576 transparent PNG per frame, true alpha 0/255 only; 8 frames in a horizontal strip -> 4096x576; fixed frame width 512.
[COORDINATES] Shares the exact per-frame coordinate system of the body sheet hero_<action>_<DIR>.png: equipment sits on the matching body part, foot baseline y=518, character content y 60..518, nothing out of canvas. Use the same-frame body sheet as the underlay.
[EQUIPMENT ONLY] All non-equipment pixels must be alpha=0; never include the occluded body, face, hair or other clothing; after compositing it must not cover the eyes or face (helmets/masks explicitly marked as exceptions).
[PALETTE] The hero 64-color locked palette (below) is the upper limit; if colors outside it are needed, the whole set (8 directions x 6 actions) must stay consistent and a separate equipment palette must be submitted.
[STYLE] Hand-drawn pixel art, discrete color steps, same pixel density as the 2K full-res sheet; cool key light from upper-left 315 degrees plus warm bounce from below; never upscale low-res assets, no smoothing/antialiasing/glow.
[PER-FRAME] All 8 frames align to the body sheet frame-by-frame (F0 to F0); joints, perspective, occlusion and motion amplitude must match; static parts (e.g. cape drape) may have fewer than 8 unique frames if explicitly noted.
[CLEAN] No text, logo, watermark, badge, background, particles or baked large shadows.

[64-COLOR LOCKED PALETTE — preferred, order irrelevant]
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

[EQUIPMENT] short sword: Straight silver blade about 4 px wide and 56 px long, gold crossguard and brown wrapped grip; right-hand grip angle aligned frame-by-frame; palette silver/gold/brown only

[MOTION ALIGNMENT] 10 fps one-shot, 8 frames: hit → kneel → fall sideways → impact → lie flat → F6=F7 hold; cape/ribbons spread on the ground without clipping (lowest pixel <=518), headgear stays on, shoes align even sole-up

Hilt must land on the restored right hand of the no-sword base; swing angles F0–F7 match the original sword-bearing sheet (use it as angle reference but do not draw the original sword); never two swords

[FACING CORRECTION] Equipment camera must exactly match the body sheet hero_<action>_<DIR>.png: three-quarter back view facing upper-left (north-west); never mirror another direction, never change the camera.
```

**④ English negative (copy whole block)**

```text
NEGATIVE: full character drawn, body or face or hair or other clothing included, any opaque pixel outside the equipment, fake checkerboard transparency, semi-transparent pixels, coordinates or scale differing from the body sheet, equipment floating off its body part, covering the eyes or face (except marked helmet/mask), breaking the y=518 baseline, upscaled 128px legacy assets, smoothing, antialiasing, glow, soft focus, arbitrary colors outside the palette or inconsistent across the set, equipment jitter or size flicker between frames, game text, watermark, logo, badge, background, particles, baked large shadows.
no sword leaving the right hand, no original sword drawn (no double sword), no blade out of canvas/bent/glowing, no changed grip angle
```

---

<a id="weapon-nw-attack_wave"></a>

## 36. weapon · NW · 短劍 · attack_wave ⛔ 待底圖（劍氣 body 表未提供，禁止產圖）

| 項 | 值 |
|---|---|
| 參考底圖（機位/設計/對位） | `design/reference/hero_8dir_walk/hero_attack_wave_NW.png` 同幀 |
| 輸出 | `gear_weapon_weapon_attack_wave_NW.png`，4096×576×8 幀、64 色、基線 y=518 |

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【GEAR 輸出硬約束 — 全部滿足，缺一即退】
任務：為既有 2K 像素角色繪製「裝備覆蓋層」精靈表——畫布上只出現裝備本身，角色本體一律透明。這不是完整角色圖，是要疊到角色身上的透明配件層。
【畫布】單幀 512×576 真透明 PNG（alpha 只有 0/255）；8 幀橫排 → 4096×576；幀寬固定 512。
【座標】與角色本體表 hero_<動作>_<DIR>.png 逐幀共用座標系：裝備落在角色對應部位，腳底基準 y=518，角色內容 y 60..518，不出畫。以本體表同幀為底圖疊上去畫。
【只畫裝備】非裝備像素一律 alpha=0；不得連同被遮住的人體、臉、頭髮、其他服裝一起畫；疊上後不得遮住眼睛或臉（頭盔／面罩類明確標註例外）。
【色板】英雄 64 色鎖定色板（見下）為上限；若需色板外顏色，整組 8 向 × 6 動作必須一致並另行提交裝備色板。
【畫法】手繪像素、離散色階、與 2K 整圖同像素密度；左上 315° 冷主光＋底部暖反光；不得用低解析度舊素材放大、不得平滑/抗鋸齒/發光。
【逐幀】8 幀各自與本體表逐幀對位（F0 對 F0），關節透視遮擋動作幅度吻合；靜態配件（如披風垂墜）可少於 8 個 unique 幀但需標註。
【乾淨】無文字、Logo、水印、角標、背景、粒子特效、烘焙大陰影。

【64 色鎖定色板（優先使用，順序無意義）】
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

【裝備】短劍：銀色直劍，劍身約 4px 寬、長約 56px，金色十字護手與棕色纏柄；右手握持角度逐幀對位；只用色板內銀／金／棕階

【動作對位】18 fps 單次 8 幀：站樁水平推送、質心水平位移 ≤12px；F3 劍氣脫手視覺幀，氣刃只在 F3/F4；護腕貼手腕、披風向後小幅擺；**須以劍氣 body 表 hero_attack_wave_<DIR>.png 同幀為底圖**

劍柄必須落在無劍底板補好的右手上；挥劍 F0–F7 角度與原含劍版一致（可拿原表作角度參考但不要畫出原劍）；不得出現兩把劍

【方向校正】裝備機位須與本體表 hero_<動作>_<DIR>.png 完全一致：斜向畫面左上的 3/4 背面（西北向）；禁止鏡像其他方向、禁止改機位。
```

**② 中文反向（整段複製）**

```text
禁止：畫出完整角色、畫出角色本體/臉/頭髮/其他服裝、非裝備區有任何不透明像素、灰白棋盤格假透明、半透明像素、不同於本體表的座標或縮放、裝備飄離對應部位、遮住眼睛或臉（頭盔/面罩經標註例外除外）、破壞基線 y=518、把 128px 舊素材放大、平滑/抗鋸齒/發光/柔焦、色板外亂加色且整套不一致、幀間裝備跳位或忽大忽小、遊戲文字/水印/Logo/角標/背景/粒子/烘焙大陰影。
禁止劍脫離右手、禁止畫出原劍造成雙劍、禁止劍身出畫/彎曲/發光、禁止改握持角度
```

### English

**③ English positive (copy whole block)**

```text
[GEAR OUTPUT HARD CONSTRAINTS — all required, reject if any fail]
Task: draw an "equipment overlay" sprite sheet for an existing 2K pixel character — ONLY the equipment appears; the character body must be fully transparent. This is NOT a full character image, it is a transparent accessory layer to composite over the body.
[CANVAS] 512x576 transparent PNG per frame, true alpha 0/255 only; 8 frames in a horizontal strip -> 4096x576; fixed frame width 512.
[COORDINATES] Shares the exact per-frame coordinate system of the body sheet hero_<action>_<DIR>.png: equipment sits on the matching body part, foot baseline y=518, character content y 60..518, nothing out of canvas. Use the same-frame body sheet as the underlay.
[EQUIPMENT ONLY] All non-equipment pixels must be alpha=0; never include the occluded body, face, hair or other clothing; after compositing it must not cover the eyes or face (helmets/masks explicitly marked as exceptions).
[PALETTE] The hero 64-color locked palette (below) is the upper limit; if colors outside it are needed, the whole set (8 directions x 6 actions) must stay consistent and a separate equipment palette must be submitted.
[STYLE] Hand-drawn pixel art, discrete color steps, same pixel density as the 2K full-res sheet; cool key light from upper-left 315 degrees plus warm bounce from below; never upscale low-res assets, no smoothing/antialiasing/glow.
[PER-FRAME] All 8 frames align to the body sheet frame-by-frame (F0 to F0); joints, perspective, occlusion and motion amplitude must match; static parts (e.g. cape drape) may have fewer than 8 unique frames if explicitly noted.
[CLEAN] No text, logo, watermark, badge, background, particles or baked large shadows.

[64-COLOR LOCKED PALETTE — preferred, order irrelevant]
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

[EQUIPMENT] short sword: Straight silver blade about 4 px wide and 56 px long, gold crossguard and brown wrapped grip; right-hand grip angle aligned frame-by-frame; palette silver/gold/brown only

[MOTION ALIGNMENT] 18 fps one-shot, 8 frames: grounded horizontal push, centroid shift <=12 px; F3 is the wave-release visual frame, blade-energy only on F3/F4; bracer stays on wrist, cape sways slightly back; **must use the wave body sheet hero_attack_wave_<DIR>.png as same-frame underlay**

Hilt must land on the restored right hand of the no-sword base; swing angles F0–F7 match the original sword-bearing sheet (use it as angle reference but do not draw the original sword); never two swords

[FACING CORRECTION] Equipment camera must exactly match the body sheet hero_<action>_<DIR>.png: three-quarter back view facing upper-left (north-west); never mirror another direction, never change the camera.
```

**④ English negative (copy whole block)**

```text
NEGATIVE: full character drawn, body or face or hair or other clothing included, any opaque pixel outside the equipment, fake checkerboard transparency, semi-transparent pixels, coordinates or scale differing from the body sheet, equipment floating off its body part, covering the eyes or face (except marked helmet/mask), breaking the y=518 baseline, upscaled 128px legacy assets, smoothing, antialiasing, glow, soft focus, arbitrary colors outside the palette or inconsistent across the set, equipment jitter or size flicker between frames, game text, watermark, logo, badge, background, particles, baked large shadows.
no sword leaving the right hand, no original sword drawn (no double sword), no blade out of canvas/bent/glowing, no changed grip angle
```

---

<a id="weapon-w-walk"></a>

## 37. weapon · W · 短劍 · walk

| 項 | 值 |
|---|---|
| 參考底圖（機位/設計/對位） | `design/reference/hero_8dir_walk/hero_walk_W.png` 同幀 |
| 輸出 | `gear_weapon_weapon_walk_W.png`，4096×576×8 幀、64 色、基線 y=518 |

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【GEAR 輸出硬約束 — 全部滿足，缺一即退】
任務：為既有 2K 像素角色繪製「裝備覆蓋層」精靈表——畫布上只出現裝備本身，角色本體一律透明。這不是完整角色圖，是要疊到角色身上的透明配件層。
【畫布】單幀 512×576 真透明 PNG（alpha 只有 0/255）；8 幀橫排 → 4096×576；幀寬固定 512。
【座標】與角色本體表 hero_<動作>_<DIR>.png 逐幀共用座標系：裝備落在角色對應部位，腳底基準 y=518，角色內容 y 60..518，不出畫。以本體表同幀為底圖疊上去畫。
【只畫裝備】非裝備像素一律 alpha=0；不得連同被遮住的人體、臉、頭髮、其他服裝一起畫；疊上後不得遮住眼睛或臉（頭盔／面罩類明確標註例外）。
【色板】英雄 64 色鎖定色板（見下）為上限；若需色板外顏色，整組 8 向 × 6 動作必須一致並另行提交裝備色板。
【畫法】手繪像素、離散色階、與 2K 整圖同像素密度；左上 315° 冷主光＋底部暖反光；不得用低解析度舊素材放大、不得平滑/抗鋸齒/發光。
【逐幀】8 幀各自與本體表逐幀對位（F0 對 F0），關節透視遮擋動作幅度吻合；靜態配件（如披風垂墜）可少於 8 個 unique 幀但需標註。
【乾淨】無文字、Logo、水印、角標、背景、粒子特效、烘焙大陰影。

【64 色鎖定色板（優先使用，順序無意義）】
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

【裝備】短劍：銀色直劍，劍身約 4px 寬、長約 56px，金色十字護手與棕色纏柄；右手握持角度逐幀對位；只用色板內銀／金／棕階

【動作對位】11 fps 循環 8 幀：裝備隨走路相位擺動——頭部飾品微幅上下、披風/飄帶滯後半拍、護腕隨手臂前後、腿部裝備跟隨邁步；F0 與 F7 銜接一致，無跳位

劍柄必須落在無劍底板補好的右手上；挥劍 F0–F7 角度與原含劍版一致（可拿原表作角度參考但不要畫出原劍）；不得出現兩把劍

【方向校正】裝備機位須與本體表 hero_<動作>_<DIR>.png 完全一致：畫面左側的正側面（朝左，西向）；禁止鏡像其他方向、禁止改機位。
```

**② 中文反向（整段複製）**

```text
禁止：畫出完整角色、畫出角色本體/臉/頭髮/其他服裝、非裝備區有任何不透明像素、灰白棋盤格假透明、半透明像素、不同於本體表的座標或縮放、裝備飄離對應部位、遮住眼睛或臉（頭盔/面罩經標註例外除外）、破壞基線 y=518、把 128px 舊素材放大、平滑/抗鋸齒/發光/柔焦、色板外亂加色且整套不一致、幀間裝備跳位或忽大忽小、遊戲文字/水印/Logo/角標/背景/粒子/烘焙大陰影。
禁止劍脫離右手、禁止畫出原劍造成雙劍、禁止劍身出畫/彎曲/發光、禁止改握持角度
```

### English

**③ English positive (copy whole block)**

```text
[GEAR OUTPUT HARD CONSTRAINTS — all required, reject if any fail]
Task: draw an "equipment overlay" sprite sheet for an existing 2K pixel character — ONLY the equipment appears; the character body must be fully transparent. This is NOT a full character image, it is a transparent accessory layer to composite over the body.
[CANVAS] 512x576 transparent PNG per frame, true alpha 0/255 only; 8 frames in a horizontal strip -> 4096x576; fixed frame width 512.
[COORDINATES] Shares the exact per-frame coordinate system of the body sheet hero_<action>_<DIR>.png: equipment sits on the matching body part, foot baseline y=518, character content y 60..518, nothing out of canvas. Use the same-frame body sheet as the underlay.
[EQUIPMENT ONLY] All non-equipment pixels must be alpha=0; never include the occluded body, face, hair or other clothing; after compositing it must not cover the eyes or face (helmets/masks explicitly marked as exceptions).
[PALETTE] The hero 64-color locked palette (below) is the upper limit; if colors outside it are needed, the whole set (8 directions x 6 actions) must stay consistent and a separate equipment palette must be submitted.
[STYLE] Hand-drawn pixel art, discrete color steps, same pixel density as the 2K full-res sheet; cool key light from upper-left 315 degrees plus warm bounce from below; never upscale low-res assets, no smoothing/antialiasing/glow.
[PER-FRAME] All 8 frames align to the body sheet frame-by-frame (F0 to F0); joints, perspective, occlusion and motion amplitude must match; static parts (e.g. cape drape) may have fewer than 8 unique frames if explicitly noted.
[CLEAN] No text, logo, watermark, badge, background, particles or baked large shadows.

[64-COLOR LOCKED PALETTE — preferred, order irrelevant]
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

[EQUIPMENT] short sword: Straight silver blade about 4 px wide and 56 px long, gold crossguard and brown wrapped grip; right-hand grip angle aligned frame-by-frame; palette silver/gold/brown only

[MOTION ALIGNMENT] 11 fps loop, 8 frames: equipment follows the walk cycle — head accessories bob slightly, cape/ribbons lag half a beat, bracer follows arm swing, leg gear follows the stride; F0 and F7 connect seamlessly with no jump

Hilt must land on the restored right hand of the no-sword base; swing angles F0–F7 match the original sword-bearing sheet (use it as angle reference but do not draw the original sword); never two swords

[FACING CORRECTION] Equipment camera must exactly match the body sheet hero_<action>_<DIR>.png: left-side profile facing left (west); never mirror another direction, never change the camera.
```

**④ English negative (copy whole block)**

```text
NEGATIVE: full character drawn, body or face or hair or other clothing included, any opaque pixel outside the equipment, fake checkerboard transparency, semi-transparent pixels, coordinates or scale differing from the body sheet, equipment floating off its body part, covering the eyes or face (except marked helmet/mask), breaking the y=518 baseline, upscaled 128px legacy assets, smoothing, antialiasing, glow, soft focus, arbitrary colors outside the palette or inconsistent across the set, equipment jitter or size flicker between frames, game text, watermark, logo, badge, background, particles, baked large shadows.
no sword leaving the right hand, no original sword drawn (no double sword), no blade out of canvas/bent/glowing, no changed grip angle
```

---

<a id="weapon-w-idle"></a>

## 38. weapon · W · 短劍 · idle

| 項 | 值 |
|---|---|
| 參考底圖（機位/設計/對位） | `design/reference/hero_8dir_walk/hero_idle_W.png` 同幀 |
| 輸出 | `gear_weapon_weapon_idle_W.png`，4096×576×8 幀、64 色、基線 y=518 |

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【GEAR 輸出硬約束 — 全部滿足，缺一即退】
任務：為既有 2K 像素角色繪製「裝備覆蓋層」精靈表——畫布上只出現裝備本身，角色本體一律透明。這不是完整角色圖，是要疊到角色身上的透明配件層。
【畫布】單幀 512×576 真透明 PNG（alpha 只有 0/255）；8 幀橫排 → 4096×576；幀寬固定 512。
【座標】與角色本體表 hero_<動作>_<DIR>.png 逐幀共用座標系：裝備落在角色對應部位，腳底基準 y=518，角色內容 y 60..518，不出畫。以本體表同幀為底圖疊上去畫。
【只畫裝備】非裝備像素一律 alpha=0；不得連同被遮住的人體、臉、頭髮、其他服裝一起畫；疊上後不得遮住眼睛或臉（頭盔／面罩類明確標註例外）。
【色板】英雄 64 色鎖定色板（見下）為上限；若需色板外顏色，整組 8 向 × 6 動作必須一致並另行提交裝備色板。
【畫法】手繪像素、離散色階、與 2K 整圖同像素密度；左上 315° 冷主光＋底部暖反光；不得用低解析度舊素材放大、不得平滑/抗鋸齒/發光。
【逐幀】8 幀各自與本體表逐幀對位（F0 對 F0），關節透視遮擋動作幅度吻合；靜態配件（如披風垂墜）可少於 8 個 unique 幀但需標註。
【乾淨】無文字、Logo、水印、角標、背景、粒子特效、烘焙大陰影。

【64 色鎖定色板（優先使用，順序無意義）】
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

【裝備】短劍：銀色直劍，劍身約 4px 寬、長約 56px，金色十字護手與棕色纏柄；右手握持角度逐幀對位；只用色板內銀／金／棕階

【動作對位】6 fps 循環 8 幀：裝備只有呼吸級微動（1–2px），質心不动；披風/飄帶末端 1px 餘擺；不得出現走路幅度

劍柄必須落在無劍底板補好的右手上；挥劍 F0–F7 角度與原含劍版一致（可拿原表作角度參考但不要畫出原劍）；不得出現兩把劍

【方向校正】裝備機位須與本體表 hero_<動作>_<DIR>.png 完全一致：畫面左側的正側面（朝左，西向）；禁止鏡像其他方向、禁止改機位。
```

**② 中文反向（整段複製）**

```text
禁止：畫出完整角色、畫出角色本體/臉/頭髮/其他服裝、非裝備區有任何不透明像素、灰白棋盤格假透明、半透明像素、不同於本體表的座標或縮放、裝備飄離對應部位、遮住眼睛或臉（頭盔/面罩經標註例外除外）、破壞基線 y=518、把 128px 舊素材放大、平滑/抗鋸齒/發光/柔焦、色板外亂加色且整套不一致、幀間裝備跳位或忽大忽小、遊戲文字/水印/Logo/角標/背景/粒子/烘焙大陰影。
禁止劍脫離右手、禁止畫出原劍造成雙劍、禁止劍身出畫/彎曲/發光、禁止改握持角度
```

### English

**③ English positive (copy whole block)**

```text
[GEAR OUTPUT HARD CONSTRAINTS — all required, reject if any fail]
Task: draw an "equipment overlay" sprite sheet for an existing 2K pixel character — ONLY the equipment appears; the character body must be fully transparent. This is NOT a full character image, it is a transparent accessory layer to composite over the body.
[CANVAS] 512x576 transparent PNG per frame, true alpha 0/255 only; 8 frames in a horizontal strip -> 4096x576; fixed frame width 512.
[COORDINATES] Shares the exact per-frame coordinate system of the body sheet hero_<action>_<DIR>.png: equipment sits on the matching body part, foot baseline y=518, character content y 60..518, nothing out of canvas. Use the same-frame body sheet as the underlay.
[EQUIPMENT ONLY] All non-equipment pixels must be alpha=0; never include the occluded body, face, hair or other clothing; after compositing it must not cover the eyes or face (helmets/masks explicitly marked as exceptions).
[PALETTE] The hero 64-color locked palette (below) is the upper limit; if colors outside it are needed, the whole set (8 directions x 6 actions) must stay consistent and a separate equipment palette must be submitted.
[STYLE] Hand-drawn pixel art, discrete color steps, same pixel density as the 2K full-res sheet; cool key light from upper-left 315 degrees plus warm bounce from below; never upscale low-res assets, no smoothing/antialiasing/glow.
[PER-FRAME] All 8 frames align to the body sheet frame-by-frame (F0 to F0); joints, perspective, occlusion and motion amplitude must match; static parts (e.g. cape drape) may have fewer than 8 unique frames if explicitly noted.
[CLEAN] No text, logo, watermark, badge, background, particles or baked large shadows.

[64-COLOR LOCKED PALETTE — preferred, order irrelevant]
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

[EQUIPMENT] short sword: Straight silver blade about 4 px wide and 56 px long, gold crossguard and brown wrapped grip; right-hand grip angle aligned frame-by-frame; palette silver/gold/brown only

[MOTION ALIGNMENT] 6 fps loop, 8 frames: equipment only breathing-level micro-motion (1–2 px), centroid fixed; 1 px residual sway at cape/ribbon tips; no walk-scale movement

Hilt must land on the restored right hand of the no-sword base; swing angles F0–F7 match the original sword-bearing sheet (use it as angle reference but do not draw the original sword); never two swords

[FACING CORRECTION] Equipment camera must exactly match the body sheet hero_<action>_<DIR>.png: left-side profile facing left (west); never mirror another direction, never change the camera.
```

**④ English negative (copy whole block)**

```text
NEGATIVE: full character drawn, body or face or hair or other clothing included, any opaque pixel outside the equipment, fake checkerboard transparency, semi-transparent pixels, coordinates or scale differing from the body sheet, equipment floating off its body part, covering the eyes or face (except marked helmet/mask), breaking the y=518 baseline, upscaled 128px legacy assets, smoothing, antialiasing, glow, soft focus, arbitrary colors outside the palette or inconsistent across the set, equipment jitter or size flicker between frames, game text, watermark, logo, badge, background, particles, baked large shadows.
no sword leaving the right hand, no original sword drawn (no double sword), no blade out of canvas/bent/glowing, no changed grip angle
```

---

<a id="weapon-w-attack"></a>

## 39. weapon · W · 短劍 · attack

| 項 | 值 |
|---|---|
| 參考底圖（機位/設計/對位） | `design/reference/hero_8dir_walk/hero_attack_W.png` 同幀 |
| 輸出 | `gear_weapon_weapon_attack_W.png`，4096×576×8 幀、64 色、基線 y=518 |

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【GEAR 輸出硬約束 — 全部滿足，缺一即退】
任務：為既有 2K 像素角色繪製「裝備覆蓋層」精靈表——畫布上只出現裝備本身，角色本體一律透明。這不是完整角色圖，是要疊到角色身上的透明配件層。
【畫布】單幀 512×576 真透明 PNG（alpha 只有 0/255）；8 幀橫排 → 4096×576；幀寬固定 512。
【座標】與角色本體表 hero_<動作>_<DIR>.png 逐幀共用座標系：裝備落在角色對應部位，腳底基準 y=518，角色內容 y 60..518，不出畫。以本體表同幀為底圖疊上去畫。
【只畫裝備】非裝備像素一律 alpha=0；不得連同被遮住的人體、臉、頭髮、其他服裝一起畫；疊上後不得遮住眼睛或臉（頭盔／面罩類明確標註例外）。
【色板】英雄 64 色鎖定色板（見下）為上限；若需色板外顏色，整組 8 向 × 6 動作必須一致並另行提交裝備色板。
【畫法】手繪像素、離散色階、與 2K 整圖同像素密度；左上 315° 冷主光＋底部暖反光；不得用低解析度舊素材放大、不得平滑/抗鋸齒/發光。
【逐幀】8 幀各自與本體表逐幀對位（F0 對 F0），關節透視遮擋動作幅度吻合；靜態配件（如披風垂墜）可少於 8 個 unique 幀但需標註。
【乾淨】無文字、Logo、水印、角標、背景、粒子特效、烘焙大陰影。

【64 色鎖定色板（優先使用，順序無意義）】
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

【裝備】短劍：銀色直劍，劍身約 4px 寬、長約 56px，金色十字護手與棕色纏柄；右手握持角度逐幀對位；只用色板內銀／金／棕階

【動作對位】18 fps 單次 8 幀：後撤蓄力→舉劍→F4 前衝命中→收勢→F7 回 idle F0；護腕/護手貼持劍手不脫手不變形，披風在挥劍時向後甩；裝備不得擋住劍身

劍柄必須落在無劍底板補好的右手上；挥劍 F0–F7 角度與原含劍版一致（可拿原表作角度參考但不要畫出原劍）；不得出現兩把劍

【方向校正】裝備機位須與本體表 hero_<動作>_<DIR>.png 完全一致：畫面左側的正側面（朝左，西向）；禁止鏡像其他方向、禁止改機位。
```

**② 中文反向（整段複製）**

```text
禁止：畫出完整角色、畫出角色本體/臉/頭髮/其他服裝、非裝備區有任何不透明像素、灰白棋盤格假透明、半透明像素、不同於本體表的座標或縮放、裝備飄離對應部位、遮住眼睛或臉（頭盔/面罩經標註例外除外）、破壞基線 y=518、把 128px 舊素材放大、平滑/抗鋸齒/發光/柔焦、色板外亂加色且整套不一致、幀間裝備跳位或忽大忽小、遊戲文字/水印/Logo/角標/背景/粒子/烘焙大陰影。
禁止劍脫離右手、禁止畫出原劍造成雙劍、禁止劍身出畫/彎曲/發光、禁止改握持角度
```

### English

**③ English positive (copy whole block)**

```text
[GEAR OUTPUT HARD CONSTRAINTS — all required, reject if any fail]
Task: draw an "equipment overlay" sprite sheet for an existing 2K pixel character — ONLY the equipment appears; the character body must be fully transparent. This is NOT a full character image, it is a transparent accessory layer to composite over the body.
[CANVAS] 512x576 transparent PNG per frame, true alpha 0/255 only; 8 frames in a horizontal strip -> 4096x576; fixed frame width 512.
[COORDINATES] Shares the exact per-frame coordinate system of the body sheet hero_<action>_<DIR>.png: equipment sits on the matching body part, foot baseline y=518, character content y 60..518, nothing out of canvas. Use the same-frame body sheet as the underlay.
[EQUIPMENT ONLY] All non-equipment pixels must be alpha=0; never include the occluded body, face, hair or other clothing; after compositing it must not cover the eyes or face (helmets/masks explicitly marked as exceptions).
[PALETTE] The hero 64-color locked palette (below) is the upper limit; if colors outside it are needed, the whole set (8 directions x 6 actions) must stay consistent and a separate equipment palette must be submitted.
[STYLE] Hand-drawn pixel art, discrete color steps, same pixel density as the 2K full-res sheet; cool key light from upper-left 315 degrees plus warm bounce from below; never upscale low-res assets, no smoothing/antialiasing/glow.
[PER-FRAME] All 8 frames align to the body sheet frame-by-frame (F0 to F0); joints, perspective, occlusion and motion amplitude must match; static parts (e.g. cape drape) may have fewer than 8 unique frames if explicitly noted.
[CLEAN] No text, logo, watermark, badge, background, particles or baked large shadows.

[64-COLOR LOCKED PALETTE — preferred, order irrelevant]
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

[EQUIPMENT] short sword: Straight silver blade about 4 px wide and 56 px long, gold crossguard and brown wrapped grip; right-hand grip angle aligned frame-by-frame; palette silver/gold/brown only

[MOTION ALIGNMENT] 18 fps one-shot, 8 frames: wind-up → raise sword → F4 lunge impact → recover → F7 back to idle F0; bracer/glove sticks to the sword hand with no slip or deformation, cape sweeps back on the swing; equipment never blocks the blade

Hilt must land on the restored right hand of the no-sword base; swing angles F0–F7 match the original sword-bearing sheet (use it as angle reference but do not draw the original sword); never two swords

[FACING CORRECTION] Equipment camera must exactly match the body sheet hero_<action>_<DIR>.png: left-side profile facing left (west); never mirror another direction, never change the camera.
```

**④ English negative (copy whole block)**

```text
NEGATIVE: full character drawn, body or face or hair or other clothing included, any opaque pixel outside the equipment, fake checkerboard transparency, semi-transparent pixels, coordinates or scale differing from the body sheet, equipment floating off its body part, covering the eyes or face (except marked helmet/mask), breaking the y=518 baseline, upscaled 128px legacy assets, smoothing, antialiasing, glow, soft focus, arbitrary colors outside the palette or inconsistent across the set, equipment jitter or size flicker between frames, game text, watermark, logo, badge, background, particles, baked large shadows.
no sword leaving the right hand, no original sword drawn (no double sword), no blade out of canvas/bent/glowing, no changed grip angle
```

---

<a id="weapon-w-hurt"></a>

## 40. weapon · W · 短劍 · hurt

| 項 | 值 |
|---|---|
| 參考底圖（機位/設計/對位） | `design/reference/hero_8dir_walk/hero_hurt_W.png` 同幀 |
| 輸出 | `gear_weapon_weapon_hurt_W.png`，4096×576×8 幀、64 色、基線 y=518 |

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【GEAR 輸出硬約束 — 全部滿足，缺一即退】
任務：為既有 2K 像素角色繪製「裝備覆蓋層」精靈表——畫布上只出現裝備本身，角色本體一律透明。這不是完整角色圖，是要疊到角色身上的透明配件層。
【畫布】單幀 512×576 真透明 PNG（alpha 只有 0/255）；8 幀橫排 → 4096×576；幀寬固定 512。
【座標】與角色本體表 hero_<動作>_<DIR>.png 逐幀共用座標系：裝備落在角色對應部位，腳底基準 y=518，角色內容 y 60..518，不出畫。以本體表同幀為底圖疊上去畫。
【只畫裝備】非裝備像素一律 alpha=0；不得連同被遮住的人體、臉、頭髮、其他服裝一起畫；疊上後不得遮住眼睛或臉（頭盔／面罩類明確標註例外）。
【色板】英雄 64 色鎖定色板（見下）為上限；若需色板外顏色，整組 8 向 × 6 動作必須一致並另行提交裝備色板。
【畫法】手繪像素、離散色階、與 2K 整圖同像素密度；左上 315° 冷主光＋底部暖反光；不得用低解析度舊素材放大、不得平滑/抗鋸齒/發光。
【逐幀】8 幀各自與本體表逐幀對位（F0 對 F0），關節透視遮擋動作幅度吻合；靜態配件（如披風垂墜）可少於 8 個 unique 幀但需標註。
【乾淨】無文字、Logo、水印、角標、背景、粒子特效、烘焙大陰影。

【64 色鎖定色板（優先使用，順序無意義）】
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

【裝備】短劍：銀色直劍，劍身約 4px 寬、長約 56px，金色十字護手與棕色纏柄；右手握持角度逐幀對位；只用色板內銀／金／棕階

【動作對位】12 fps 單次 8 幀：後仰→最大後仰→回正→護胸起身→歸位；頭部飾品前甩、披風隨後仰滯後、護腕貼手腕；水平質心可位移但裝備不得脫離部位

劍柄必須落在無劍底板補好的右手上；挥劍 F0–F7 角度與原含劍版一致（可拿原表作角度參考但不要畫出原劍）；不得出現兩把劍

【方向校正】裝備機位須與本體表 hero_<動作>_<DIR>.png 完全一致：畫面左側的正側面（朝左，西向）；禁止鏡像其他方向、禁止改機位。
```

**② 中文反向（整段複製）**

```text
禁止：畫出完整角色、畫出角色本體/臉/頭髮/其他服裝、非裝備區有任何不透明像素、灰白棋盤格假透明、半透明像素、不同於本體表的座標或縮放、裝備飄離對應部位、遮住眼睛或臉（頭盔/面罩經標註例外除外）、破壞基線 y=518、把 128px 舊素材放大、平滑/抗鋸齒/發光/柔焦、色板外亂加色且整套不一致、幀間裝備跳位或忽大忽小、遊戲文字/水印/Logo/角標/背景/粒子/烘焙大陰影。
禁止劍脫離右手、禁止畫出原劍造成雙劍、禁止劍身出畫/彎曲/發光、禁止改握持角度
```

### English

**③ English positive (copy whole block)**

```text
[GEAR OUTPUT HARD CONSTRAINTS — all required, reject if any fail]
Task: draw an "equipment overlay" sprite sheet for an existing 2K pixel character — ONLY the equipment appears; the character body must be fully transparent. This is NOT a full character image, it is a transparent accessory layer to composite over the body.
[CANVAS] 512x576 transparent PNG per frame, true alpha 0/255 only; 8 frames in a horizontal strip -> 4096x576; fixed frame width 512.
[COORDINATES] Shares the exact per-frame coordinate system of the body sheet hero_<action>_<DIR>.png: equipment sits on the matching body part, foot baseline y=518, character content y 60..518, nothing out of canvas. Use the same-frame body sheet as the underlay.
[EQUIPMENT ONLY] All non-equipment pixels must be alpha=0; never include the occluded body, face, hair or other clothing; after compositing it must not cover the eyes or face (helmets/masks explicitly marked as exceptions).
[PALETTE] The hero 64-color locked palette (below) is the upper limit; if colors outside it are needed, the whole set (8 directions x 6 actions) must stay consistent and a separate equipment palette must be submitted.
[STYLE] Hand-drawn pixel art, discrete color steps, same pixel density as the 2K full-res sheet; cool key light from upper-left 315 degrees plus warm bounce from below; never upscale low-res assets, no smoothing/antialiasing/glow.
[PER-FRAME] All 8 frames align to the body sheet frame-by-frame (F0 to F0); joints, perspective, occlusion and motion amplitude must match; static parts (e.g. cape drape) may have fewer than 8 unique frames if explicitly noted.
[CLEAN] No text, logo, watermark, badge, background, particles or baked large shadows.

[64-COLOR LOCKED PALETTE — preferred, order irrelevant]
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

[EQUIPMENT] short sword: Straight silver blade about 4 px wide and 56 px long, gold crossguard and brown wrapped grip; right-hand grip angle aligned frame-by-frame; palette silver/gold/brown only

[MOTION ALIGNMENT] 12 fps one-shot, 8 frames: recoil → max recoil → recover → guard-and-rise → settle; head accessories whip forward, cape lags on recoil, bracer stays on the wrist; horizontal centroid may shift but equipment never detaches

Hilt must land on the restored right hand of the no-sword base; swing angles F0–F7 match the original sword-bearing sheet (use it as angle reference but do not draw the original sword); never two swords

[FACING CORRECTION] Equipment camera must exactly match the body sheet hero_<action>_<DIR>.png: left-side profile facing left (west); never mirror another direction, never change the camera.
```

**④ English negative (copy whole block)**

```text
NEGATIVE: full character drawn, body or face or hair or other clothing included, any opaque pixel outside the equipment, fake checkerboard transparency, semi-transparent pixels, coordinates or scale differing from the body sheet, equipment floating off its body part, covering the eyes or face (except marked helmet/mask), breaking the y=518 baseline, upscaled 128px legacy assets, smoothing, antialiasing, glow, soft focus, arbitrary colors outside the palette or inconsistent across the set, equipment jitter or size flicker between frames, game text, watermark, logo, badge, background, particles, baked large shadows.
no sword leaving the right hand, no original sword drawn (no double sword), no blade out of canvas/bent/glowing, no changed grip angle
```

---

<a id="weapon-w-dead"></a>

## 41. weapon · W · 短劍 · dead

| 項 | 值 |
|---|---|
| 參考底圖（機位/設計/對位） | `design/reference/hero_8dir_walk/hero_dead_W.png` 同幀 |
| 輸出 | `gear_weapon_weapon_dead_W.png`，4096×576×8 幀、64 色、基線 y=518 |

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【GEAR 輸出硬約束 — 全部滿足，缺一即退】
任務：為既有 2K 像素角色繪製「裝備覆蓋層」精靈表——畫布上只出現裝備本身，角色本體一律透明。這不是完整角色圖，是要疊到角色身上的透明配件層。
【畫布】單幀 512×576 真透明 PNG（alpha 只有 0/255）；8 幀橫排 → 4096×576；幀寬固定 512。
【座標】與角色本體表 hero_<動作>_<DIR>.png 逐幀共用座標系：裝備落在角色對應部位，腳底基準 y=518，角色內容 y 60..518，不出畫。以本體表同幀為底圖疊上去畫。
【只畫裝備】非裝備像素一律 alpha=0；不得連同被遮住的人體、臉、頭髮、其他服裝一起畫；疊上後不得遮住眼睛或臉（頭盔／面罩類明確標註例外）。
【色板】英雄 64 色鎖定色板（見下）為上限；若需色板外顏色，整組 8 向 × 6 動作必須一致並另行提交裝備色板。
【畫法】手繪像素、離散色階、與 2K 整圖同像素密度；左上 315° 冷主光＋底部暖反光；不得用低解析度舊素材放大、不得平滑/抗鋸齒/發光。
【逐幀】8 幀各自與本體表逐幀對位（F0 對 F0），關節透視遮擋動作幅度吻合；靜態配件（如披風垂墜）可少於 8 個 unique 幀但需標註。
【乾淨】無文字、Logo、水印、角標、背景、粒子特效、烘焙大陰影。

【64 色鎖定色板（優先使用，順序無意義）】
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

【裝備】短劍：銀色直劍，劍身約 4px 寬、長約 56px，金色十字護手與棕色纏柄；右手握持角度逐幀對位；只用色板內銀／金／棕階

【動作對位】10 fps 單次 8 幀：中招→跪倒→側倒→着地→躺平→F6=F7 保持；披風/飄帶鋪開貼地不穿地（最低 pixel ≤518）、頭飾不掉不漂浮、鞋底朝上時仍對位

劍柄必須落在無劍底板補好的右手上；挥劍 F0–F7 角度與原含劍版一致（可拿原表作角度參考但不要畫出原劍）；不得出現兩把劍

【方向校正】裝備機位須與本體表 hero_<動作>_<DIR>.png 完全一致：畫面左側的正側面（朝左，西向）；禁止鏡像其他方向、禁止改機位。
```

**② 中文反向（整段複製）**

```text
禁止：畫出完整角色、畫出角色本體/臉/頭髮/其他服裝、非裝備區有任何不透明像素、灰白棋盤格假透明、半透明像素、不同於本體表的座標或縮放、裝備飄離對應部位、遮住眼睛或臉（頭盔/面罩經標註例外除外）、破壞基線 y=518、把 128px 舊素材放大、平滑/抗鋸齒/發光/柔焦、色板外亂加色且整套不一致、幀間裝備跳位或忽大忽小、遊戲文字/水印/Logo/角標/背景/粒子/烘焙大陰影。
禁止劍脫離右手、禁止畫出原劍造成雙劍、禁止劍身出畫/彎曲/發光、禁止改握持角度
```

### English

**③ English positive (copy whole block)**

```text
[GEAR OUTPUT HARD CONSTRAINTS — all required, reject if any fail]
Task: draw an "equipment overlay" sprite sheet for an existing 2K pixel character — ONLY the equipment appears; the character body must be fully transparent. This is NOT a full character image, it is a transparent accessory layer to composite over the body.
[CANVAS] 512x576 transparent PNG per frame, true alpha 0/255 only; 8 frames in a horizontal strip -> 4096x576; fixed frame width 512.
[COORDINATES] Shares the exact per-frame coordinate system of the body sheet hero_<action>_<DIR>.png: equipment sits on the matching body part, foot baseline y=518, character content y 60..518, nothing out of canvas. Use the same-frame body sheet as the underlay.
[EQUIPMENT ONLY] All non-equipment pixels must be alpha=0; never include the occluded body, face, hair or other clothing; after compositing it must not cover the eyes or face (helmets/masks explicitly marked as exceptions).
[PALETTE] The hero 64-color locked palette (below) is the upper limit; if colors outside it are needed, the whole set (8 directions x 6 actions) must stay consistent and a separate equipment palette must be submitted.
[STYLE] Hand-drawn pixel art, discrete color steps, same pixel density as the 2K full-res sheet; cool key light from upper-left 315 degrees plus warm bounce from below; never upscale low-res assets, no smoothing/antialiasing/glow.
[PER-FRAME] All 8 frames align to the body sheet frame-by-frame (F0 to F0); joints, perspective, occlusion and motion amplitude must match; static parts (e.g. cape drape) may have fewer than 8 unique frames if explicitly noted.
[CLEAN] No text, logo, watermark, badge, background, particles or baked large shadows.

[64-COLOR LOCKED PALETTE — preferred, order irrelevant]
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

[EQUIPMENT] short sword: Straight silver blade about 4 px wide and 56 px long, gold crossguard and brown wrapped grip; right-hand grip angle aligned frame-by-frame; palette silver/gold/brown only

[MOTION ALIGNMENT] 10 fps one-shot, 8 frames: hit → kneel → fall sideways → impact → lie flat → F6=F7 hold; cape/ribbons spread on the ground without clipping (lowest pixel <=518), headgear stays on, shoes align even sole-up

Hilt must land on the restored right hand of the no-sword base; swing angles F0–F7 match the original sword-bearing sheet (use it as angle reference but do not draw the original sword); never two swords

[FACING CORRECTION] Equipment camera must exactly match the body sheet hero_<action>_<DIR>.png: left-side profile facing left (west); never mirror another direction, never change the camera.
```

**④ English negative (copy whole block)**

```text
NEGATIVE: full character drawn, body or face or hair or other clothing included, any opaque pixel outside the equipment, fake checkerboard transparency, semi-transparent pixels, coordinates or scale differing from the body sheet, equipment floating off its body part, covering the eyes or face (except marked helmet/mask), breaking the y=518 baseline, upscaled 128px legacy assets, smoothing, antialiasing, glow, soft focus, arbitrary colors outside the palette or inconsistent across the set, equipment jitter or size flicker between frames, game text, watermark, logo, badge, background, particles, baked large shadows.
no sword leaving the right hand, no original sword drawn (no double sword), no blade out of canvas/bent/glowing, no changed grip angle
```

---

<a id="weapon-w-attack_wave"></a>

## 42. weapon · W · 短劍 · attack_wave ⛔ 待底圖（劍氣 body 表未提供，禁止產圖）

| 項 | 值 |
|---|---|
| 參考底圖（機位/設計/對位） | `design/reference/hero_8dir_walk/hero_attack_wave_W.png` 同幀 |
| 輸出 | `gear_weapon_weapon_attack_wave_W.png`，4096×576×8 幀、64 色、基線 y=518 |

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【GEAR 輸出硬約束 — 全部滿足，缺一即退】
任務：為既有 2K 像素角色繪製「裝備覆蓋層」精靈表——畫布上只出現裝備本身，角色本體一律透明。這不是完整角色圖，是要疊到角色身上的透明配件層。
【畫布】單幀 512×576 真透明 PNG（alpha 只有 0/255）；8 幀橫排 → 4096×576；幀寬固定 512。
【座標】與角色本體表 hero_<動作>_<DIR>.png 逐幀共用座標系：裝備落在角色對應部位，腳底基準 y=518，角色內容 y 60..518，不出畫。以本體表同幀為底圖疊上去畫。
【只畫裝備】非裝備像素一律 alpha=0；不得連同被遮住的人體、臉、頭髮、其他服裝一起畫；疊上後不得遮住眼睛或臉（頭盔／面罩類明確標註例外）。
【色板】英雄 64 色鎖定色板（見下）為上限；若需色板外顏色，整組 8 向 × 6 動作必須一致並另行提交裝備色板。
【畫法】手繪像素、離散色階、與 2K 整圖同像素密度；左上 315° 冷主光＋底部暖反光；不得用低解析度舊素材放大、不得平滑/抗鋸齒/發光。
【逐幀】8 幀各自與本體表逐幀對位（F0 對 F0），關節透視遮擋動作幅度吻合；靜態配件（如披風垂墜）可少於 8 個 unique 幀但需標註。
【乾淨】無文字、Logo、水印、角標、背景、粒子特效、烘焙大陰影。

【64 色鎖定色板（優先使用，順序無意義）】
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

【裝備】短劍：銀色直劍，劍身約 4px 寬、長約 56px，金色十字護手與棕色纏柄；右手握持角度逐幀對位；只用色板內銀／金／棕階

【動作對位】18 fps 單次 8 幀：站樁水平推送、質心水平位移 ≤12px；F3 劍氣脫手視覺幀，氣刃只在 F3/F4；護腕貼手腕、披風向後小幅擺；**須以劍氣 body 表 hero_attack_wave_<DIR>.png 同幀為底圖**

劍柄必須落在無劍底板補好的右手上；挥劍 F0–F7 角度與原含劍版一致（可拿原表作角度參考但不要畫出原劍）；不得出現兩把劍

【方向校正】裝備機位須與本體表 hero_<動作>_<DIR>.png 完全一致：畫面左側的正側面（朝左，西向）；禁止鏡像其他方向、禁止改機位。
```

**② 中文反向（整段複製）**

```text
禁止：畫出完整角色、畫出角色本體/臉/頭髮/其他服裝、非裝備區有任何不透明像素、灰白棋盤格假透明、半透明像素、不同於本體表的座標或縮放、裝備飄離對應部位、遮住眼睛或臉（頭盔/面罩經標註例外除外）、破壞基線 y=518、把 128px 舊素材放大、平滑/抗鋸齒/發光/柔焦、色板外亂加色且整套不一致、幀間裝備跳位或忽大忽小、遊戲文字/水印/Logo/角標/背景/粒子/烘焙大陰影。
禁止劍脫離右手、禁止畫出原劍造成雙劍、禁止劍身出畫/彎曲/發光、禁止改握持角度
```

### English

**③ English positive (copy whole block)**

```text
[GEAR OUTPUT HARD CONSTRAINTS — all required, reject if any fail]
Task: draw an "equipment overlay" sprite sheet for an existing 2K pixel character — ONLY the equipment appears; the character body must be fully transparent. This is NOT a full character image, it is a transparent accessory layer to composite over the body.
[CANVAS] 512x576 transparent PNG per frame, true alpha 0/255 only; 8 frames in a horizontal strip -> 4096x576; fixed frame width 512.
[COORDINATES] Shares the exact per-frame coordinate system of the body sheet hero_<action>_<DIR>.png: equipment sits on the matching body part, foot baseline y=518, character content y 60..518, nothing out of canvas. Use the same-frame body sheet as the underlay.
[EQUIPMENT ONLY] All non-equipment pixels must be alpha=0; never include the occluded body, face, hair or other clothing; after compositing it must not cover the eyes or face (helmets/masks explicitly marked as exceptions).
[PALETTE] The hero 64-color locked palette (below) is the upper limit; if colors outside it are needed, the whole set (8 directions x 6 actions) must stay consistent and a separate equipment palette must be submitted.
[STYLE] Hand-drawn pixel art, discrete color steps, same pixel density as the 2K full-res sheet; cool key light from upper-left 315 degrees plus warm bounce from below; never upscale low-res assets, no smoothing/antialiasing/glow.
[PER-FRAME] All 8 frames align to the body sheet frame-by-frame (F0 to F0); joints, perspective, occlusion and motion amplitude must match; static parts (e.g. cape drape) may have fewer than 8 unique frames if explicitly noted.
[CLEAN] No text, logo, watermark, badge, background, particles or baked large shadows.

[64-COLOR LOCKED PALETTE — preferred, order irrelevant]
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

[EQUIPMENT] short sword: Straight silver blade about 4 px wide and 56 px long, gold crossguard and brown wrapped grip; right-hand grip angle aligned frame-by-frame; palette silver/gold/brown only

[MOTION ALIGNMENT] 18 fps one-shot, 8 frames: grounded horizontal push, centroid shift <=12 px; F3 is the wave-release visual frame, blade-energy only on F3/F4; bracer stays on wrist, cape sways slightly back; **must use the wave body sheet hero_attack_wave_<DIR>.png as same-frame underlay**

Hilt must land on the restored right hand of the no-sword base; swing angles F0–F7 match the original sword-bearing sheet (use it as angle reference but do not draw the original sword); never two swords

[FACING CORRECTION] Equipment camera must exactly match the body sheet hero_<action>_<DIR>.png: left-side profile facing left (west); never mirror another direction, never change the camera.
```

**④ English negative (copy whole block)**

```text
NEGATIVE: full character drawn, body or face or hair or other clothing included, any opaque pixel outside the equipment, fake checkerboard transparency, semi-transparent pixels, coordinates or scale differing from the body sheet, equipment floating off its body part, covering the eyes or face (except marked helmet/mask), breaking the y=518 baseline, upscaled 128px legacy assets, smoothing, antialiasing, glow, soft focus, arbitrary colors outside the palette or inconsistent across the set, equipment jitter or size flicker between frames, game text, watermark, logo, badge, background, particles, baked large shadows.
no sword leaving the right hand, no original sword drawn (no double sword), no blade out of canvas/bent/glowing, no changed grip angle
```

---

<a id="weapon-sw-walk"></a>

## 43. weapon · SW · 短劍 · walk

| 項 | 值 |
|---|---|
| 參考底圖（機位/設計/對位） | `design/reference/hero_8dir_walk/hero_walk_SW.png` 同幀 |
| 輸出 | `gear_weapon_weapon_walk_SW.png`，4096×576×8 幀、64 色、基線 y=518 |

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【GEAR 輸出硬約束 — 全部滿足，缺一即退】
任務：為既有 2K 像素角色繪製「裝備覆蓋層」精靈表——畫布上只出現裝備本身，角色本體一律透明。這不是完整角色圖，是要疊到角色身上的透明配件層。
【畫布】單幀 512×576 真透明 PNG（alpha 只有 0/255）；8 幀橫排 → 4096×576；幀寬固定 512。
【座標】與角色本體表 hero_<動作>_<DIR>.png 逐幀共用座標系：裝備落在角色對應部位，腳底基準 y=518，角色內容 y 60..518，不出畫。以本體表同幀為底圖疊上去畫。
【只畫裝備】非裝備像素一律 alpha=0；不得連同被遮住的人體、臉、頭髮、其他服裝一起畫；疊上後不得遮住眼睛或臉（頭盔／面罩類明確標註例外）。
【色板】英雄 64 色鎖定色板（見下）為上限；若需色板外顏色，整組 8 向 × 6 動作必須一致並另行提交裝備色板。
【畫法】手繪像素、離散色階、與 2K 整圖同像素密度；左上 315° 冷主光＋底部暖反光；不得用低解析度舊素材放大、不得平滑/抗鋸齒/發光。
【逐幀】8 幀各自與本體表逐幀對位（F0 對 F0），關節透視遮擋動作幅度吻合；靜態配件（如披風垂墜）可少於 8 個 unique 幀但需標註。
【乾淨】無文字、Logo、水印、角標、背景、粒子特效、烘焙大陰影。

【64 色鎖定色板（優先使用，順序無意義）】
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

【裝備】短劍：銀色直劍，劍身約 4px 寬、長約 56px，金色十字護手與棕色纏柄；右手握持角度逐幀對位；只用色板內銀／金／棕階

【動作對位】11 fps 循環 8 幀：裝備隨走路相位擺動——頭部飾品微幅上下、披風/飄帶滯後半拍、護腕隨手臂前後、腿部裝備跟隨邁步；F0 與 F7 銜接一致，無跳位

劍柄必須落在無劍底板補好的右手上；挥劍 F0–F7 角度與原含劍版一致（可拿原表作角度參考但不要畫出原劍）；不得出現兩把劍

【方向校正】裝備機位須與本體表 hero_<動作>_<DIR>.png 完全一致：斜向畫面左下的 3/4 前視（西南向）；禁止鏡像其他方向、禁止改機位。
```

**② 中文反向（整段複製）**

```text
禁止：畫出完整角色、畫出角色本體/臉/頭髮/其他服裝、非裝備區有任何不透明像素、灰白棋盤格假透明、半透明像素、不同於本體表的座標或縮放、裝備飄離對應部位、遮住眼睛或臉（頭盔/面罩經標註例外除外）、破壞基線 y=518、把 128px 舊素材放大、平滑/抗鋸齒/發光/柔焦、色板外亂加色且整套不一致、幀間裝備跳位或忽大忽小、遊戲文字/水印/Logo/角標/背景/粒子/烘焙大陰影。
禁止劍脫離右手、禁止畫出原劍造成雙劍、禁止劍身出畫/彎曲/發光、禁止改握持角度
```

### English

**③ English positive (copy whole block)**

```text
[GEAR OUTPUT HARD CONSTRAINTS — all required, reject if any fail]
Task: draw an "equipment overlay" sprite sheet for an existing 2K pixel character — ONLY the equipment appears; the character body must be fully transparent. This is NOT a full character image, it is a transparent accessory layer to composite over the body.
[CANVAS] 512x576 transparent PNG per frame, true alpha 0/255 only; 8 frames in a horizontal strip -> 4096x576; fixed frame width 512.
[COORDINATES] Shares the exact per-frame coordinate system of the body sheet hero_<action>_<DIR>.png: equipment sits on the matching body part, foot baseline y=518, character content y 60..518, nothing out of canvas. Use the same-frame body sheet as the underlay.
[EQUIPMENT ONLY] All non-equipment pixels must be alpha=0; never include the occluded body, face, hair or other clothing; after compositing it must not cover the eyes or face (helmets/masks explicitly marked as exceptions).
[PALETTE] The hero 64-color locked palette (below) is the upper limit; if colors outside it are needed, the whole set (8 directions x 6 actions) must stay consistent and a separate equipment palette must be submitted.
[STYLE] Hand-drawn pixel art, discrete color steps, same pixel density as the 2K full-res sheet; cool key light from upper-left 315 degrees plus warm bounce from below; never upscale low-res assets, no smoothing/antialiasing/glow.
[PER-FRAME] All 8 frames align to the body sheet frame-by-frame (F0 to F0); joints, perspective, occlusion and motion amplitude must match; static parts (e.g. cape drape) may have fewer than 8 unique frames if explicitly noted.
[CLEAN] No text, logo, watermark, badge, background, particles or baked large shadows.

[64-COLOR LOCKED PALETTE — preferred, order irrelevant]
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

[EQUIPMENT] short sword: Straight silver blade about 4 px wide and 56 px long, gold crossguard and brown wrapped grip; right-hand grip angle aligned frame-by-frame; palette silver/gold/brown only

[MOTION ALIGNMENT] 11 fps loop, 8 frames: equipment follows the walk cycle — head accessories bob slightly, cape/ribbons lag half a beat, bracer follows arm swing, leg gear follows the stride; F0 and F7 connect seamlessly with no jump

Hilt must land on the restored right hand of the no-sword base; swing angles F0–F7 match the original sword-bearing sheet (use it as angle reference but do not draw the original sword); never two swords

[FACING CORRECTION] Equipment camera must exactly match the body sheet hero_<action>_<DIR>.png: three-quarter front view facing bottom-left (south-west); never mirror another direction, never change the camera.
```

**④ English negative (copy whole block)**

```text
NEGATIVE: full character drawn, body or face or hair or other clothing included, any opaque pixel outside the equipment, fake checkerboard transparency, semi-transparent pixels, coordinates or scale differing from the body sheet, equipment floating off its body part, covering the eyes or face (except marked helmet/mask), breaking the y=518 baseline, upscaled 128px legacy assets, smoothing, antialiasing, glow, soft focus, arbitrary colors outside the palette or inconsistent across the set, equipment jitter or size flicker between frames, game text, watermark, logo, badge, background, particles, baked large shadows.
no sword leaving the right hand, no original sword drawn (no double sword), no blade out of canvas/bent/glowing, no changed grip angle
```

---

<a id="weapon-sw-idle"></a>

## 44. weapon · SW · 短劍 · idle

| 項 | 值 |
|---|---|
| 參考底圖（機位/設計/對位） | `design/reference/hero_8dir_walk/hero_idle_SW.png` 同幀 |
| 輸出 | `gear_weapon_weapon_idle_SW.png`，4096×576×8 幀、64 色、基線 y=518 |

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【GEAR 輸出硬約束 — 全部滿足，缺一即退】
任務：為既有 2K 像素角色繪製「裝備覆蓋層」精靈表——畫布上只出現裝備本身，角色本體一律透明。這不是完整角色圖，是要疊到角色身上的透明配件層。
【畫布】單幀 512×576 真透明 PNG（alpha 只有 0/255）；8 幀橫排 → 4096×576；幀寬固定 512。
【座標】與角色本體表 hero_<動作>_<DIR>.png 逐幀共用座標系：裝備落在角色對應部位，腳底基準 y=518，角色內容 y 60..518，不出畫。以本體表同幀為底圖疊上去畫。
【只畫裝備】非裝備像素一律 alpha=0；不得連同被遮住的人體、臉、頭髮、其他服裝一起畫；疊上後不得遮住眼睛或臉（頭盔／面罩類明確標註例外）。
【色板】英雄 64 色鎖定色板（見下）為上限；若需色板外顏色，整組 8 向 × 6 動作必須一致並另行提交裝備色板。
【畫法】手繪像素、離散色階、與 2K 整圖同像素密度；左上 315° 冷主光＋底部暖反光；不得用低解析度舊素材放大、不得平滑/抗鋸齒/發光。
【逐幀】8 幀各自與本體表逐幀對位（F0 對 F0），關節透視遮擋動作幅度吻合；靜態配件（如披風垂墜）可少於 8 個 unique 幀但需標註。
【乾淨】無文字、Logo、水印、角標、背景、粒子特效、烘焙大陰影。

【64 色鎖定色板（優先使用，順序無意義）】
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

【裝備】短劍：銀色直劍，劍身約 4px 寬、長約 56px，金色十字護手與棕色纏柄；右手握持角度逐幀對位；只用色板內銀／金／棕階

【動作對位】6 fps 循環 8 幀：裝備只有呼吸級微動（1–2px），質心不动；披風/飄帶末端 1px 餘擺；不得出現走路幅度

劍柄必須落在無劍底板補好的右手上；挥劍 F0–F7 角度與原含劍版一致（可拿原表作角度參考但不要畫出原劍）；不得出現兩把劍

【方向校正】裝備機位須與本體表 hero_<動作>_<DIR>.png 完全一致：斜向畫面左下的 3/4 前視（西南向）；禁止鏡像其他方向、禁止改機位。
```

**② 中文反向（整段複製）**

```text
禁止：畫出完整角色、畫出角色本體/臉/頭髮/其他服裝、非裝備區有任何不透明像素、灰白棋盤格假透明、半透明像素、不同於本體表的座標或縮放、裝備飄離對應部位、遮住眼睛或臉（頭盔/面罩經標註例外除外）、破壞基線 y=518、把 128px 舊素材放大、平滑/抗鋸齒/發光/柔焦、色板外亂加色且整套不一致、幀間裝備跳位或忽大忽小、遊戲文字/水印/Logo/角標/背景/粒子/烘焙大陰影。
禁止劍脫離右手、禁止畫出原劍造成雙劍、禁止劍身出畫/彎曲/發光、禁止改握持角度
```

### English

**③ English positive (copy whole block)**

```text
[GEAR OUTPUT HARD CONSTRAINTS — all required, reject if any fail]
Task: draw an "equipment overlay" sprite sheet for an existing 2K pixel character — ONLY the equipment appears; the character body must be fully transparent. This is NOT a full character image, it is a transparent accessory layer to composite over the body.
[CANVAS] 512x576 transparent PNG per frame, true alpha 0/255 only; 8 frames in a horizontal strip -> 4096x576; fixed frame width 512.
[COORDINATES] Shares the exact per-frame coordinate system of the body sheet hero_<action>_<DIR>.png: equipment sits on the matching body part, foot baseline y=518, character content y 60..518, nothing out of canvas. Use the same-frame body sheet as the underlay.
[EQUIPMENT ONLY] All non-equipment pixels must be alpha=0; never include the occluded body, face, hair or other clothing; after compositing it must not cover the eyes or face (helmets/masks explicitly marked as exceptions).
[PALETTE] The hero 64-color locked palette (below) is the upper limit; if colors outside it are needed, the whole set (8 directions x 6 actions) must stay consistent and a separate equipment palette must be submitted.
[STYLE] Hand-drawn pixel art, discrete color steps, same pixel density as the 2K full-res sheet; cool key light from upper-left 315 degrees plus warm bounce from below; never upscale low-res assets, no smoothing/antialiasing/glow.
[PER-FRAME] All 8 frames align to the body sheet frame-by-frame (F0 to F0); joints, perspective, occlusion and motion amplitude must match; static parts (e.g. cape drape) may have fewer than 8 unique frames if explicitly noted.
[CLEAN] No text, logo, watermark, badge, background, particles or baked large shadows.

[64-COLOR LOCKED PALETTE — preferred, order irrelevant]
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

[EQUIPMENT] short sword: Straight silver blade about 4 px wide and 56 px long, gold crossguard and brown wrapped grip; right-hand grip angle aligned frame-by-frame; palette silver/gold/brown only

[MOTION ALIGNMENT] 6 fps loop, 8 frames: equipment only breathing-level micro-motion (1–2 px), centroid fixed; 1 px residual sway at cape/ribbon tips; no walk-scale movement

Hilt must land on the restored right hand of the no-sword base; swing angles F0–F7 match the original sword-bearing sheet (use it as angle reference but do not draw the original sword); never two swords

[FACING CORRECTION] Equipment camera must exactly match the body sheet hero_<action>_<DIR>.png: three-quarter front view facing bottom-left (south-west); never mirror another direction, never change the camera.
```

**④ English negative (copy whole block)**

```text
NEGATIVE: full character drawn, body or face or hair or other clothing included, any opaque pixel outside the equipment, fake checkerboard transparency, semi-transparent pixels, coordinates or scale differing from the body sheet, equipment floating off its body part, covering the eyes or face (except marked helmet/mask), breaking the y=518 baseline, upscaled 128px legacy assets, smoothing, antialiasing, glow, soft focus, arbitrary colors outside the palette or inconsistent across the set, equipment jitter or size flicker between frames, game text, watermark, logo, badge, background, particles, baked large shadows.
no sword leaving the right hand, no original sword drawn (no double sword), no blade out of canvas/bent/glowing, no changed grip angle
```

---

<a id="weapon-sw-attack"></a>

## 45. weapon · SW · 短劍 · attack

| 項 | 值 |
|---|---|
| 參考底圖（機位/設計/對位） | `design/reference/hero_8dir_walk/hero_attack_SW.png` 同幀 |
| 輸出 | `gear_weapon_weapon_attack_SW.png`，4096×576×8 幀、64 色、基線 y=518 |

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【GEAR 輸出硬約束 — 全部滿足，缺一即退】
任務：為既有 2K 像素角色繪製「裝備覆蓋層」精靈表——畫布上只出現裝備本身，角色本體一律透明。這不是完整角色圖，是要疊到角色身上的透明配件層。
【畫布】單幀 512×576 真透明 PNG（alpha 只有 0/255）；8 幀橫排 → 4096×576；幀寬固定 512。
【座標】與角色本體表 hero_<動作>_<DIR>.png 逐幀共用座標系：裝備落在角色對應部位，腳底基準 y=518，角色內容 y 60..518，不出畫。以本體表同幀為底圖疊上去畫。
【只畫裝備】非裝備像素一律 alpha=0；不得連同被遮住的人體、臉、頭髮、其他服裝一起畫；疊上後不得遮住眼睛或臉（頭盔／面罩類明確標註例外）。
【色板】英雄 64 色鎖定色板（見下）為上限；若需色板外顏色，整組 8 向 × 6 動作必須一致並另行提交裝備色板。
【畫法】手繪像素、離散色階、與 2K 整圖同像素密度；左上 315° 冷主光＋底部暖反光；不得用低解析度舊素材放大、不得平滑/抗鋸齒/發光。
【逐幀】8 幀各自與本體表逐幀對位（F0 對 F0），關節透視遮擋動作幅度吻合；靜態配件（如披風垂墜）可少於 8 個 unique 幀但需標註。
【乾淨】無文字、Logo、水印、角標、背景、粒子特效、烘焙大陰影。

【64 色鎖定色板（優先使用，順序無意義）】
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

【裝備】短劍：銀色直劍，劍身約 4px 寬、長約 56px，金色十字護手與棕色纏柄；右手握持角度逐幀對位；只用色板內銀／金／棕階

【動作對位】18 fps 單次 8 幀：後撤蓄力→舉劍→F4 前衝命中→收勢→F7 回 idle F0；護腕/護手貼持劍手不脫手不變形，披風在挥劍時向後甩；裝備不得擋住劍身

劍柄必須落在無劍底板補好的右手上；挥劍 F0–F7 角度與原含劍版一致（可拿原表作角度參考但不要畫出原劍）；不得出現兩把劍

【方向校正】裝備機位須與本體表 hero_<動作>_<DIR>.png 完全一致：斜向畫面左下的 3/4 前視（西南向）；禁止鏡像其他方向、禁止改機位。
```

**② 中文反向（整段複製）**

```text
禁止：畫出完整角色、畫出角色本體/臉/頭髮/其他服裝、非裝備區有任何不透明像素、灰白棋盤格假透明、半透明像素、不同於本體表的座標或縮放、裝備飄離對應部位、遮住眼睛或臉（頭盔/面罩經標註例外除外）、破壞基線 y=518、把 128px 舊素材放大、平滑/抗鋸齒/發光/柔焦、色板外亂加色且整套不一致、幀間裝備跳位或忽大忽小、遊戲文字/水印/Logo/角標/背景/粒子/烘焙大陰影。
禁止劍脫離右手、禁止畫出原劍造成雙劍、禁止劍身出畫/彎曲/發光、禁止改握持角度
```

### English

**③ English positive (copy whole block)**

```text
[GEAR OUTPUT HARD CONSTRAINTS — all required, reject if any fail]
Task: draw an "equipment overlay" sprite sheet for an existing 2K pixel character — ONLY the equipment appears; the character body must be fully transparent. This is NOT a full character image, it is a transparent accessory layer to composite over the body.
[CANVAS] 512x576 transparent PNG per frame, true alpha 0/255 only; 8 frames in a horizontal strip -> 4096x576; fixed frame width 512.
[COORDINATES] Shares the exact per-frame coordinate system of the body sheet hero_<action>_<DIR>.png: equipment sits on the matching body part, foot baseline y=518, character content y 60..518, nothing out of canvas. Use the same-frame body sheet as the underlay.
[EQUIPMENT ONLY] All non-equipment pixels must be alpha=0; never include the occluded body, face, hair or other clothing; after compositing it must not cover the eyes or face (helmets/masks explicitly marked as exceptions).
[PALETTE] The hero 64-color locked palette (below) is the upper limit; if colors outside it are needed, the whole set (8 directions x 6 actions) must stay consistent and a separate equipment palette must be submitted.
[STYLE] Hand-drawn pixel art, discrete color steps, same pixel density as the 2K full-res sheet; cool key light from upper-left 315 degrees plus warm bounce from below; never upscale low-res assets, no smoothing/antialiasing/glow.
[PER-FRAME] All 8 frames align to the body sheet frame-by-frame (F0 to F0); joints, perspective, occlusion and motion amplitude must match; static parts (e.g. cape drape) may have fewer than 8 unique frames if explicitly noted.
[CLEAN] No text, logo, watermark, badge, background, particles or baked large shadows.

[64-COLOR LOCKED PALETTE — preferred, order irrelevant]
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

[EQUIPMENT] short sword: Straight silver blade about 4 px wide and 56 px long, gold crossguard and brown wrapped grip; right-hand grip angle aligned frame-by-frame; palette silver/gold/brown only

[MOTION ALIGNMENT] 18 fps one-shot, 8 frames: wind-up → raise sword → F4 lunge impact → recover → F7 back to idle F0; bracer/glove sticks to the sword hand with no slip or deformation, cape sweeps back on the swing; equipment never blocks the blade

Hilt must land on the restored right hand of the no-sword base; swing angles F0–F7 match the original sword-bearing sheet (use it as angle reference but do not draw the original sword); never two swords

[FACING CORRECTION] Equipment camera must exactly match the body sheet hero_<action>_<DIR>.png: three-quarter front view facing bottom-left (south-west); never mirror another direction, never change the camera.
```

**④ English negative (copy whole block)**

```text
NEGATIVE: full character drawn, body or face or hair or other clothing included, any opaque pixel outside the equipment, fake checkerboard transparency, semi-transparent pixels, coordinates or scale differing from the body sheet, equipment floating off its body part, covering the eyes or face (except marked helmet/mask), breaking the y=518 baseline, upscaled 128px legacy assets, smoothing, antialiasing, glow, soft focus, arbitrary colors outside the palette or inconsistent across the set, equipment jitter or size flicker between frames, game text, watermark, logo, badge, background, particles, baked large shadows.
no sword leaving the right hand, no original sword drawn (no double sword), no blade out of canvas/bent/glowing, no changed grip angle
```

---

<a id="weapon-sw-hurt"></a>

## 46. weapon · SW · 短劍 · hurt

| 項 | 值 |
|---|---|
| 參考底圖（機位/設計/對位） | `design/reference/hero_8dir_walk/hero_hurt_SW.png` 同幀 |
| 輸出 | `gear_weapon_weapon_hurt_SW.png`，4096×576×8 幀、64 色、基線 y=518 |

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【GEAR 輸出硬約束 — 全部滿足，缺一即退】
任務：為既有 2K 像素角色繪製「裝備覆蓋層」精靈表——畫布上只出現裝備本身，角色本體一律透明。這不是完整角色圖，是要疊到角色身上的透明配件層。
【畫布】單幀 512×576 真透明 PNG（alpha 只有 0/255）；8 幀橫排 → 4096×576；幀寬固定 512。
【座標】與角色本體表 hero_<動作>_<DIR>.png 逐幀共用座標系：裝備落在角色對應部位，腳底基準 y=518，角色內容 y 60..518，不出畫。以本體表同幀為底圖疊上去畫。
【只畫裝備】非裝備像素一律 alpha=0；不得連同被遮住的人體、臉、頭髮、其他服裝一起畫；疊上後不得遮住眼睛或臉（頭盔／面罩類明確標註例外）。
【色板】英雄 64 色鎖定色板（見下）為上限；若需色板外顏色，整組 8 向 × 6 動作必須一致並另行提交裝備色板。
【畫法】手繪像素、離散色階、與 2K 整圖同像素密度；左上 315° 冷主光＋底部暖反光；不得用低解析度舊素材放大、不得平滑/抗鋸齒/發光。
【逐幀】8 幀各自與本體表逐幀對位（F0 對 F0），關節透視遮擋動作幅度吻合；靜態配件（如披風垂墜）可少於 8 個 unique 幀但需標註。
【乾淨】無文字、Logo、水印、角標、背景、粒子特效、烘焙大陰影。

【64 色鎖定色板（優先使用，順序無意義）】
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

【裝備】短劍：銀色直劍，劍身約 4px 寬、長約 56px，金色十字護手與棕色纏柄；右手握持角度逐幀對位；只用色板內銀／金／棕階

【動作對位】12 fps 單次 8 幀：後仰→最大後仰→回正→護胸起身→歸位；頭部飾品前甩、披風隨後仰滯後、護腕貼手腕；水平質心可位移但裝備不得脫離部位

劍柄必須落在無劍底板補好的右手上；挥劍 F0–F7 角度與原含劍版一致（可拿原表作角度參考但不要畫出原劍）；不得出現兩把劍

【方向校正】裝備機位須與本體表 hero_<動作>_<DIR>.png 完全一致：斜向畫面左下的 3/4 前視（西南向）；禁止鏡像其他方向、禁止改機位。
```

**② 中文反向（整段複製）**

```text
禁止：畫出完整角色、畫出角色本體/臉/頭髮/其他服裝、非裝備區有任何不透明像素、灰白棋盤格假透明、半透明像素、不同於本體表的座標或縮放、裝備飄離對應部位、遮住眼睛或臉（頭盔/面罩經標註例外除外）、破壞基線 y=518、把 128px 舊素材放大、平滑/抗鋸齒/發光/柔焦、色板外亂加色且整套不一致、幀間裝備跳位或忽大忽小、遊戲文字/水印/Logo/角標/背景/粒子/烘焙大陰影。
禁止劍脫離右手、禁止畫出原劍造成雙劍、禁止劍身出畫/彎曲/發光、禁止改握持角度
```

### English

**③ English positive (copy whole block)**

```text
[GEAR OUTPUT HARD CONSTRAINTS — all required, reject if any fail]
Task: draw an "equipment overlay" sprite sheet for an existing 2K pixel character — ONLY the equipment appears; the character body must be fully transparent. This is NOT a full character image, it is a transparent accessory layer to composite over the body.
[CANVAS] 512x576 transparent PNG per frame, true alpha 0/255 only; 8 frames in a horizontal strip -> 4096x576; fixed frame width 512.
[COORDINATES] Shares the exact per-frame coordinate system of the body sheet hero_<action>_<DIR>.png: equipment sits on the matching body part, foot baseline y=518, character content y 60..518, nothing out of canvas. Use the same-frame body sheet as the underlay.
[EQUIPMENT ONLY] All non-equipment pixels must be alpha=0; never include the occluded body, face, hair or other clothing; after compositing it must not cover the eyes or face (helmets/masks explicitly marked as exceptions).
[PALETTE] The hero 64-color locked palette (below) is the upper limit; if colors outside it are needed, the whole set (8 directions x 6 actions) must stay consistent and a separate equipment palette must be submitted.
[STYLE] Hand-drawn pixel art, discrete color steps, same pixel density as the 2K full-res sheet; cool key light from upper-left 315 degrees plus warm bounce from below; never upscale low-res assets, no smoothing/antialiasing/glow.
[PER-FRAME] All 8 frames align to the body sheet frame-by-frame (F0 to F0); joints, perspective, occlusion and motion amplitude must match; static parts (e.g. cape drape) may have fewer than 8 unique frames if explicitly noted.
[CLEAN] No text, logo, watermark, badge, background, particles or baked large shadows.

[64-COLOR LOCKED PALETTE — preferred, order irrelevant]
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

[EQUIPMENT] short sword: Straight silver blade about 4 px wide and 56 px long, gold crossguard and brown wrapped grip; right-hand grip angle aligned frame-by-frame; palette silver/gold/brown only

[MOTION ALIGNMENT] 12 fps one-shot, 8 frames: recoil → max recoil → recover → guard-and-rise → settle; head accessories whip forward, cape lags on recoil, bracer stays on the wrist; horizontal centroid may shift but equipment never detaches

Hilt must land on the restored right hand of the no-sword base; swing angles F0–F7 match the original sword-bearing sheet (use it as angle reference but do not draw the original sword); never two swords

[FACING CORRECTION] Equipment camera must exactly match the body sheet hero_<action>_<DIR>.png: three-quarter front view facing bottom-left (south-west); never mirror another direction, never change the camera.
```

**④ English negative (copy whole block)**

```text
NEGATIVE: full character drawn, body or face or hair or other clothing included, any opaque pixel outside the equipment, fake checkerboard transparency, semi-transparent pixels, coordinates or scale differing from the body sheet, equipment floating off its body part, covering the eyes or face (except marked helmet/mask), breaking the y=518 baseline, upscaled 128px legacy assets, smoothing, antialiasing, glow, soft focus, arbitrary colors outside the palette or inconsistent across the set, equipment jitter or size flicker between frames, game text, watermark, logo, badge, background, particles, baked large shadows.
no sword leaving the right hand, no original sword drawn (no double sword), no blade out of canvas/bent/glowing, no changed grip angle
```

---

<a id="weapon-sw-dead"></a>

## 47. weapon · SW · 短劍 · dead

| 項 | 值 |
|---|---|
| 參考底圖（機位/設計/對位） | `design/reference/hero_8dir_walk/hero_dead_SW.png` 同幀 |
| 輸出 | `gear_weapon_weapon_dead_SW.png`，4096×576×8 幀、64 色、基線 y=518 |

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【GEAR 輸出硬約束 — 全部滿足，缺一即退】
任務：為既有 2K 像素角色繪製「裝備覆蓋層」精靈表——畫布上只出現裝備本身，角色本體一律透明。這不是完整角色圖，是要疊到角色身上的透明配件層。
【畫布】單幀 512×576 真透明 PNG（alpha 只有 0/255）；8 幀橫排 → 4096×576；幀寬固定 512。
【座標】與角色本體表 hero_<動作>_<DIR>.png 逐幀共用座標系：裝備落在角色對應部位，腳底基準 y=518，角色內容 y 60..518，不出畫。以本體表同幀為底圖疊上去畫。
【只畫裝備】非裝備像素一律 alpha=0；不得連同被遮住的人體、臉、頭髮、其他服裝一起畫；疊上後不得遮住眼睛或臉（頭盔／面罩類明確標註例外）。
【色板】英雄 64 色鎖定色板（見下）為上限；若需色板外顏色，整組 8 向 × 6 動作必須一致並另行提交裝備色板。
【畫法】手繪像素、離散色階、與 2K 整圖同像素密度；左上 315° 冷主光＋底部暖反光；不得用低解析度舊素材放大、不得平滑/抗鋸齒/發光。
【逐幀】8 幀各自與本體表逐幀對位（F0 對 F0），關節透視遮擋動作幅度吻合；靜態配件（如披風垂墜）可少於 8 個 unique 幀但需標註。
【乾淨】無文字、Logo、水印、角標、背景、粒子特效、烘焙大陰影。

【64 色鎖定色板（優先使用，順序無意義）】
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

【裝備】短劍：銀色直劍，劍身約 4px 寬、長約 56px，金色十字護手與棕色纏柄；右手握持角度逐幀對位；只用色板內銀／金／棕階

【動作對位】10 fps 單次 8 幀：中招→跪倒→側倒→着地→躺平→F6=F7 保持；披風/飄帶鋪開貼地不穿地（最低 pixel ≤518）、頭飾不掉不漂浮、鞋底朝上時仍對位

劍柄必須落在無劍底板補好的右手上；挥劍 F0–F7 角度與原含劍版一致（可拿原表作角度參考但不要畫出原劍）；不得出現兩把劍

【方向校正】裝備機位須與本體表 hero_<動作>_<DIR>.png 完全一致：斜向畫面左下的 3/4 前視（西南向）；禁止鏡像其他方向、禁止改機位。
```

**② 中文反向（整段複製）**

```text
禁止：畫出完整角色、畫出角色本體/臉/頭髮/其他服裝、非裝備區有任何不透明像素、灰白棋盤格假透明、半透明像素、不同於本體表的座標或縮放、裝備飄離對應部位、遮住眼睛或臉（頭盔/面罩經標註例外除外）、破壞基線 y=518、把 128px 舊素材放大、平滑/抗鋸齒/發光/柔焦、色板外亂加色且整套不一致、幀間裝備跳位或忽大忽小、遊戲文字/水印/Logo/角標/背景/粒子/烘焙大陰影。
禁止劍脫離右手、禁止畫出原劍造成雙劍、禁止劍身出畫/彎曲/發光、禁止改握持角度
```

### English

**③ English positive (copy whole block)**

```text
[GEAR OUTPUT HARD CONSTRAINTS — all required, reject if any fail]
Task: draw an "equipment overlay" sprite sheet for an existing 2K pixel character — ONLY the equipment appears; the character body must be fully transparent. This is NOT a full character image, it is a transparent accessory layer to composite over the body.
[CANVAS] 512x576 transparent PNG per frame, true alpha 0/255 only; 8 frames in a horizontal strip -> 4096x576; fixed frame width 512.
[COORDINATES] Shares the exact per-frame coordinate system of the body sheet hero_<action>_<DIR>.png: equipment sits on the matching body part, foot baseline y=518, character content y 60..518, nothing out of canvas. Use the same-frame body sheet as the underlay.
[EQUIPMENT ONLY] All non-equipment pixels must be alpha=0; never include the occluded body, face, hair or other clothing; after compositing it must not cover the eyes or face (helmets/masks explicitly marked as exceptions).
[PALETTE] The hero 64-color locked palette (below) is the upper limit; if colors outside it are needed, the whole set (8 directions x 6 actions) must stay consistent and a separate equipment palette must be submitted.
[STYLE] Hand-drawn pixel art, discrete color steps, same pixel density as the 2K full-res sheet; cool key light from upper-left 315 degrees plus warm bounce from below; never upscale low-res assets, no smoothing/antialiasing/glow.
[PER-FRAME] All 8 frames align to the body sheet frame-by-frame (F0 to F0); joints, perspective, occlusion and motion amplitude must match; static parts (e.g. cape drape) may have fewer than 8 unique frames if explicitly noted.
[CLEAN] No text, logo, watermark, badge, background, particles or baked large shadows.

[64-COLOR LOCKED PALETTE — preferred, order irrelevant]
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

[EQUIPMENT] short sword: Straight silver blade about 4 px wide and 56 px long, gold crossguard and brown wrapped grip; right-hand grip angle aligned frame-by-frame; palette silver/gold/brown only

[MOTION ALIGNMENT] 10 fps one-shot, 8 frames: hit → kneel → fall sideways → impact → lie flat → F6=F7 hold; cape/ribbons spread on the ground without clipping (lowest pixel <=518), headgear stays on, shoes align even sole-up

Hilt must land on the restored right hand of the no-sword base; swing angles F0–F7 match the original sword-bearing sheet (use it as angle reference but do not draw the original sword); never two swords

[FACING CORRECTION] Equipment camera must exactly match the body sheet hero_<action>_<DIR>.png: three-quarter front view facing bottom-left (south-west); never mirror another direction, never change the camera.
```

**④ English negative (copy whole block)**

```text
NEGATIVE: full character drawn, body or face or hair or other clothing included, any opaque pixel outside the equipment, fake checkerboard transparency, semi-transparent pixels, coordinates or scale differing from the body sheet, equipment floating off its body part, covering the eyes or face (except marked helmet/mask), breaking the y=518 baseline, upscaled 128px legacy assets, smoothing, antialiasing, glow, soft focus, arbitrary colors outside the palette or inconsistent across the set, equipment jitter or size flicker between frames, game text, watermark, logo, badge, background, particles, baked large shadows.
no sword leaving the right hand, no original sword drawn (no double sword), no blade out of canvas/bent/glowing, no changed grip angle
```

---

<a id="weapon-sw-attack_wave"></a>

## 48. weapon · SW · 短劍 · attack_wave ⛔ 待底圖（劍氣 body 表未提供，禁止產圖）

| 項 | 值 |
|---|---|
| 參考底圖（機位/設計/對位） | `design/reference/hero_8dir_walk/hero_attack_wave_SW.png` 同幀 |
| 輸出 | `gear_weapon_weapon_attack_wave_SW.png`，4096×576×8 幀、64 色、基線 y=518 |

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【GEAR 輸出硬約束 — 全部滿足，缺一即退】
任務：為既有 2K 像素角色繪製「裝備覆蓋層」精靈表——畫布上只出現裝備本身，角色本體一律透明。這不是完整角色圖，是要疊到角色身上的透明配件層。
【畫布】單幀 512×576 真透明 PNG（alpha 只有 0/255）；8 幀橫排 → 4096×576；幀寬固定 512。
【座標】與角色本體表 hero_<動作>_<DIR>.png 逐幀共用座標系：裝備落在角色對應部位，腳底基準 y=518，角色內容 y 60..518，不出畫。以本體表同幀為底圖疊上去畫。
【只畫裝備】非裝備像素一律 alpha=0；不得連同被遮住的人體、臉、頭髮、其他服裝一起畫；疊上後不得遮住眼睛或臉（頭盔／面罩類明確標註例外）。
【色板】英雄 64 色鎖定色板（見下）為上限；若需色板外顏色，整組 8 向 × 6 動作必須一致並另行提交裝備色板。
【畫法】手繪像素、離散色階、與 2K 整圖同像素密度；左上 315° 冷主光＋底部暖反光；不得用低解析度舊素材放大、不得平滑/抗鋸齒/發光。
【逐幀】8 幀各自與本體表逐幀對位（F0 對 F0），關節透視遮擋動作幅度吻合；靜態配件（如披風垂墜）可少於 8 個 unique 幀但需標註。
【乾淨】無文字、Logo、水印、角標、背景、粒子特效、烘焙大陰影。

【64 色鎖定色板（優先使用，順序無意義）】
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

【裝備】短劍：銀色直劍，劍身約 4px 寬、長約 56px，金色十字護手與棕色纏柄；右手握持角度逐幀對位；只用色板內銀／金／棕階

【動作對位】18 fps 單次 8 幀：站樁水平推送、質心水平位移 ≤12px；F3 劍氣脫手視覺幀，氣刃只在 F3/F4；護腕貼手腕、披風向後小幅擺；**須以劍氣 body 表 hero_attack_wave_<DIR>.png 同幀為底圖**

劍柄必須落在無劍底板補好的右手上；挥劍 F0–F7 角度與原含劍版一致（可拿原表作角度參考但不要畫出原劍）；不得出現兩把劍

【方向校正】裝備機位須與本體表 hero_<動作>_<DIR>.png 完全一致：斜向畫面左下的 3/4 前視（西南向）；禁止鏡像其他方向、禁止改機位。
```

**② 中文反向（整段複製）**

```text
禁止：畫出完整角色、畫出角色本體/臉/頭髮/其他服裝、非裝備區有任何不透明像素、灰白棋盤格假透明、半透明像素、不同於本體表的座標或縮放、裝備飄離對應部位、遮住眼睛或臉（頭盔/面罩經標註例外除外）、破壞基線 y=518、把 128px 舊素材放大、平滑/抗鋸齒/發光/柔焦、色板外亂加色且整套不一致、幀間裝備跳位或忽大忽小、遊戲文字/水印/Logo/角標/背景/粒子/烘焙大陰影。
禁止劍脫離右手、禁止畫出原劍造成雙劍、禁止劍身出畫/彎曲/發光、禁止改握持角度
```

### English

**③ English positive (copy whole block)**

```text
[GEAR OUTPUT HARD CONSTRAINTS — all required, reject if any fail]
Task: draw an "equipment overlay" sprite sheet for an existing 2K pixel character — ONLY the equipment appears; the character body must be fully transparent. This is NOT a full character image, it is a transparent accessory layer to composite over the body.
[CANVAS] 512x576 transparent PNG per frame, true alpha 0/255 only; 8 frames in a horizontal strip -> 4096x576; fixed frame width 512.
[COORDINATES] Shares the exact per-frame coordinate system of the body sheet hero_<action>_<DIR>.png: equipment sits on the matching body part, foot baseline y=518, character content y 60..518, nothing out of canvas. Use the same-frame body sheet as the underlay.
[EQUIPMENT ONLY] All non-equipment pixels must be alpha=0; never include the occluded body, face, hair or other clothing; after compositing it must not cover the eyes or face (helmets/masks explicitly marked as exceptions).
[PALETTE] The hero 64-color locked palette (below) is the upper limit; if colors outside it are needed, the whole set (8 directions x 6 actions) must stay consistent and a separate equipment palette must be submitted.
[STYLE] Hand-drawn pixel art, discrete color steps, same pixel density as the 2K full-res sheet; cool key light from upper-left 315 degrees plus warm bounce from below; never upscale low-res assets, no smoothing/antialiasing/glow.
[PER-FRAME] All 8 frames align to the body sheet frame-by-frame (F0 to F0); joints, perspective, occlusion and motion amplitude must match; static parts (e.g. cape drape) may have fewer than 8 unique frames if explicitly noted.
[CLEAN] No text, logo, watermark, badge, background, particles or baked large shadows.

[64-COLOR LOCKED PALETTE — preferred, order irrelevant]
#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

[EQUIPMENT] short sword: Straight silver blade about 4 px wide and 56 px long, gold crossguard and brown wrapped grip; right-hand grip angle aligned frame-by-frame; palette silver/gold/brown only

[MOTION ALIGNMENT] 18 fps one-shot, 8 frames: grounded horizontal push, centroid shift <=12 px; F3 is the wave-release visual frame, blade-energy only on F3/F4; bracer stays on wrist, cape sways slightly back; **must use the wave body sheet hero_attack_wave_<DIR>.png as same-frame underlay**

Hilt must land on the restored right hand of the no-sword base; swing angles F0–F7 match the original sword-bearing sheet (use it as angle reference but do not draw the original sword); never two swords

[FACING CORRECTION] Equipment camera must exactly match the body sheet hero_<action>_<DIR>.png: three-quarter front view facing bottom-left (south-west); never mirror another direction, never change the camera.
```

**④ English negative (copy whole block)**

```text
NEGATIVE: full character drawn, body or face or hair or other clothing included, any opaque pixel outside the equipment, fake checkerboard transparency, semi-transparent pixels, coordinates or scale differing from the body sheet, equipment floating off its body part, covering the eyes or face (except marked helmet/mask), breaking the y=518 baseline, upscaled 128px legacy assets, smoothing, antialiasing, glow, soft focus, arbitrary colors outside the palette or inconsistent across the set, equipment jitter or size flicker between frames, game text, watermark, logo, badge, background, particles, baked large shadows.
no sword leaving the right hand, no original sword drawn (no double sword), no blade out of canvas/bent/glowing, no changed grip angle
```

---

銀橙AI出品，官網 https://yinchengai.cn/，反饋郵箱：yincheng@yinchengai.cn，微信公眾號：銀橙AI。
