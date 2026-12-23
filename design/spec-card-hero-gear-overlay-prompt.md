# 英雄 gear 覆蓋層 / 無劍底板 · 提示詞規格卡（可直接複製）

> 建立：2026-12-18 19:10。狀態：**已定案（路線 A + W1）／待素材**。
> 來源真源：`design/hero-gear-overlay-plan.md`（技術方案）；本卡只定義提示詞口徑，批量生成腳本 `tools/gen_hero_gear_prompt.py` 由本卡抽取拼裝。
> 適用角色：`hero_swordswoman_8dir_walk_2K_64colors`——每幀 512×576、64 色鎖定色板、角色內容 y 60..518、腳底基線 y=518、8 向全原畫禁鏡像。

---

## 一、定案參數一覽

| 項 | 值 |
|---|---|
| 路線 | A 覆蓋層整圖表（裝備畫成透明覆蓋表，與 body 同座標同幀疊加） |
| 武器 | W1 重出無劍底板（body 去劍＋武器覆蓋層，一次性切換） |
| 範圍 | 8 覆蓋槽（`head/body/neck/hand/leg/shin/foot/cape`）＋ `weapon` 覆蓋層＋無劍底板 |
| 每張畫布 | 單幀 512×576 透明 PNG；8 幀橫表 4096×576 |
| 變體起步 | 每槽先 1 套（預設定案見 §五；其餘變體名見同表，按需遞增） |
| 動作 | walk / idle / attack / hurt / dead 五動作先做；`attack_wave` 待劍氣 body 表到齊 |
| 色板 | 英雄 64 色鎖定色板為上限；裝備可用額外色但須隨素材提交「裝備色板」並登記 |

**前置依賴（2026-12-21 更新）**：`attack_wave`（劍氣）的 body 表 8 向已到貨（`art_delivery/hero_attack_wave/`，`design/prompts-hero-attack-wave.md`），封鎖解除、**可據此產圖**。注意：該底表為**程序化 rig 合成**，袖管/拳頭筆觸較官方原畫粗、站樁式無弓步；覆蓋層必須與底表同像素密度/同筆觸，勿用精緻原畫風格套在較粗底表上造成違和。飛行劍氣本體另見 `sword_wave`（已接入），與本動作表互補。

---

## 二、覆蓋層通用硬規格（每張 gear_<slot> 表都必須滿足）

| 項 | 值 |
|---|---|
| 畫布 | 512×576 px RGBA，**真透明 alpha 0/255，無半透明、無灰白棋盤格假透明** |
| 只畫裝備 | **畫布上只有裝備像素，角色本體區域一律 alpha=0**；疊到 body 表上時不得遮住眼睛／臉／未覆蓋的服裝 |
| 座標系 | 與對應 `hero_<動作>_<DIR>.png` 逐幀同座標：裝備落點跟隨該幀角色部位；腳底基準 y=518；不出畫 |
| 橫表 | 幀寬固定 512，8 幀 → 4096×576；**與 body 表逐幀一一對應**（F0 對 F0） |
| 幀率 | 跟隨 body 狀態機（walk 11 / idle 6 / attack 18 / hurt 12 / dead 10 fps），gear 表本身不帶 fps |
| 色數 | 英雄 64 色板內為優先；額外色須提交裝備色板且整套（8 向 × 6 動作）一致 |
| 畫法 | 手繪像素、離散色階、與 2K 整圖同像素密度；光源左上 315° 冷主光＋底部暖反光；**不得用 128px 舊 gear 放大** |
| 對位 | 以 `hero_<動作>_<DIR>.png` 的**同幀**為底圖疊上去畫，關節、透視、遮擋、動作幅度逐幀吻合 |
| 乾淨 | 無文字／Logo／水印／角標／背景／粒子／烘焙大陰影 |

---

## 三、W1 無劍底板通用硬規格

| 項 | 值 |
|---|---|
| 畫布 | 512×576 透明 PNG；8 幀 → 4096×576；與含劍版 `hero_<動作>_<DIR>.png` 逐幀同座標 |
| 做法 | **局部重繪／inpainting**：以含劍版同幀為底，**只抹掉銀劍、劍柄、持劍的手與劍氣殘影**，補回被劍遮住的背景/身體像素 |
| 不容許 | 角色設計、臉、髮髻、服裝、配色、機位、任何其他部位**逐像素不變**；不得整幀重畫、不得改姿態、不得改基線 y=518 |
| 持劍手 | 抹劍後原持劍手位置補成自然張開／握拳的手（依該幀姿勢），皮肤色用色板內色 |
| 命名 | `hero_<動作>_nosword_<DIR>.png`（引擎接入時 `_atlas_path()` 加後綴，具體見方案 §五） |
| 前提 | 與武器覆蓋層一次性同時切換，禁止只換其一 |

---

## 四、公共提示詞塊（正/反，中/英）

> 以下四塊為所有 gear 覆蓋表共用；本卡第五、六節提供「裝備外觀段」與「動作對位段」，由腳本自動拼到正向塊後面。

### 4.1 覆蓋層正向硬約束（中）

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
```

### 4.2 覆蓋層正向硬約束（英）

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
```

### 4.3 覆蓋層反向（中）

```text
禁止：畫出完整角色、畫出角色本體/臉/頭髮/其他服裝、非裝備區有任何不透明像素、灰白棋盤格假透明、半透明像素、不同於本體表的座標或縮放、裝備飄離對應部位、遮住眼睛或臉（頭盔/面罩經標註例外除外）、破壞基線 y=518、把 128px 舊素材放大、平滑/抗鋸齒/發光/柔焦、色板外亂加色且整套不一致、幀間裝備跳位或忽大忽小、遊戲文字/水印/Logo/角標/背景/粒子/烘焙大陰影。
```

### 4.4 覆蓋層反向（英）

```text
NEGATIVE: full character drawn, body or face or hair or other clothing included, any opaque pixel outside the equipment, fake checkerboard transparency, semi-transparent pixels, coordinates or scale differing from the body sheet, equipment floating off its body part, covering the eyes or face (except marked helmet/mask), breaking the y=518 baseline, upscaled 128px legacy assets, smoothing, antialiasing, glow, soft focus, arbitrary colors outside the palette or inconsistent across the set, equipment jitter or size flicker between frames, game text, watermark, logo, badge, background, particles, baked large shadows.
```

### 4.5 W1 無劍底板正向硬約束（中／英）

```text
【W1 無劍底板 — 正向｜中】任務：以既有含劍整圖 hero_<動作>_<DIR>.png 同幀為底做局部重繪（inpainting），只移除銀劍、劍柄、持劍的手與殘影，補回被遮住的背景/身體，其餘角色像素逐像素不變。512×576 單幀、8 幀 → 4096×576、alpha 0/255、基線 y=518 不變；不改臉/髮髻/服裝/配色/機位/姿態；持劍手補成自然張開或握拳（皮膚用色板內色）；無文字/水印/背景/粒子；輸出 hero_<動作>_nosword_<DIR>.png。64 色鎖定色板見 §4.1。

[W1 NO-SWORD BASE — positive | EN] Task: locally inpaint the existing sword-bearing full sheet hero_<action>_<DIR>.png, same frame as underlay — remove ONLY the silver sword, hilt, the sword-holding hand and afterimages, and restore the occluded background/body; every other character pixel stays pixel-identical. 512x576 per frame, 8 frames -> 4096x576, alpha 0/255, baseline y=518 unchanged; do not change face, hairstyle, outfit, palette, camera or pose; restore the sword hand as a natural open or clenched hand (skin in palette); no text/watermark/background/particles; output hero_<action>_nosword_<DIR>.png. 64-color locked palette in §4.2.
```

### 4.6 W1 無劍底板反向（中／英）

```text
【W1 無劍底板 — 反向｜中】禁止整幀重畫、禁止改姿態/動作幅度、禁止改臉/髮髻/服裝/配色/機位、禁止改基線 y=518、禁止留下劍柄/護手/劍氣殘影/斷手、禁止補出第三隻手或多指、禁止半透明或棋盤格假透明、禁止文字水印背景粒子、禁止其餘部位有任何像素差異。

[W1 NO-SWORD BASE — negative | EN] no full-frame redraw, no changed pose or motion amplitude, no changed face/hairstyle/outfit/palette/camera, no changed baseline y=518, no leftover hilt/guard/sword-energy afterimage or severed hand, no third hand or extra fingers, no semi-transparency or fake checkerboard, no text/watermark/background/particles, no pixel differences in any other part.
```

---

## 五、8 槽裝備外觀段（替換 `{SLOT_CN}` / `{SLOT_EN}`；由腳本依所選變體填入）

> 每槽列：預設變體（取 `equipment.gd` 每槽第 1 項）＋中英外觀描述＋該槽可選變體名。描述已按 64 色板與角色畫風寫好；若換變體，替換描述中的裝備形制即可，其餘硬約束不變。

| slot | 預設變體（中/英） | 外觀描述（中） | Appearance (EN) | 可選變體（`equipment.gd`） |
|---|---|---|---|---|
| head | 髮帶 / headband | 靛紫色布質髮帶，寬約 6px，繫在高馬尾根部，末端帶一小段飄帶；只用色板內紫／深紫階，像素邊緣清晰 | Indigo cloth headband about 6 px wide tied at the base of the high ponytail, with a short trailing ribbon; palette purples only, crisp pixel edges | 髮帶/貝雷帽/兜帽/頭盔/王冠 |
| body | 運動外套 / track jacket | 輕薄運動外套覆蓋軀幹，拉鏈與領口用亮色，袖口收紧；不遮臉不遮手；沿角色原夾克輪廓逐幀對位，色板內綠／白／灰階 | Light track jacket over the torso, bright zipper and collar, fitted cuffs; never covers face or hands; follows the original jacket silhouette frame-by-frame, palette green/white/gray | 運動外套/夾克/皮甲/戰袍/聖衣 |
| neck | 護符 / amulet | 頸間小護符，圓形金屬墜＋深色繩結，直徑約 10px，貼鎖骨位置；色板內金／銀／深階，隨呼吸微微起伏 | Small round metal amulet on a dark cord about 10 px across at the collarbone; palette gold/silver/dark steps, subtle breathing motion | 護符/項鍊/臂環/吊墜/聖印 |
| hand | 護腕 / bracer | 右手腕皮革護腕，寬約 8px，帶 2 道縫線與小鉚釘；貼手腕逐幀對位，挥劍時不脫手不變形；色板內棕／灰階 | Leather bracer on the right wrist about 8 px wide with two stitch lines and a small rivet; follows the wrist frame-by-frame, never slips or deforms during swings; palette brown/gray | 護腕/手套/拳套/指虎/符文護手 |
| leg | 短褲 / shorts | 寬鬆短褲覆蓋大腿上段，褲口與褶皺用色板深靛藍階；不覆蓋小腿與鞋；逐幀跟隨腿部動作，走路/倒地不穿模 | Loose shorts covering the upper thighs, deep indigo hems and folds; never covers shins or shoes; follows leg motion frame-by-frame with no clipping in walk/death | 短褲/緊身褲/戰裙/腿甲/腿甲 |
| shin | 綁腿 / leg wraps | 小腿交叉布條綁腿，3–4 道斜向纏繞，末端打結；色板內灰／棕階；貼小腿逐幀對位，蹲跪時不滑動 | Criss-cross cloth leg wraps with 3–4 diagonal bands and a knot; palette gray/brown; follows the shin frame-by-frame, no sliding when kneeling | 綁腿/護脛/脛甲/脛甲/脛甲 |
| foot | 運動鞋 / sneakers | 運動鞋覆蓋原有紅白底鞋，鞋面浅色、鞋底深色、鞋帶清晰；逐幀貼合腳部，走路腳掌翻轉與倒地都對位，基線 y=518 不變 | Sneakers covering the original red-white shoes, light upper, dark sole, clear laces; follows the foot frame-by-frame through walk foot-roll and death, baseline y=518 unchanged | 運動鞋/短靴/長靴/戰靴/戰靴 |
| cape | 短披 / short cape | 肩背處短披風，長度不過膝，隨動作有自然垂墜與擺動；畫在角色身後（遮擋 priority < body），不遮脸不遮劍；色板內深紫／靛階 | Short cape from the shoulders no longer than the knees, natural drape and sway with motion; drawn behind the body (priority < body), never covers face or sword; palette deep purple/indigo | 短披/披風/斗篷/長袍/長袍 |

---

## 六、動作對位段（替換 `{ACT_CN}` / `{ACT_EN}`；由腳本填入）

| 動作 | 中「動作對位」段 | EN "motion alignment" block | 底圖狀態 |
|---|---|---|---|
| walk | 11 fps 循環 8 幀：裝備隨走路相位擺動——頭部飾品微幅上下、披風/飄帶滯後半拍、護腕隨手臂前後、腿部裝備跟隨邁步；F0 與 F7 銜接一致，無跳位 | 11 fps loop, 8 frames: equipment follows the walk cycle — head accessories bob slightly, cape/ribbons lag half a beat, bracer follows arm swing, leg gear follows the stride; F0 and F7 connect seamlessly with no jump | ✅ 已有 |
| idle | 6 fps 循環 8 幀：裝備只有呼吸級微動（1–2px），質心不动；披風/飄帶末端 1px 餘擺；不得出現走路幅度 | 6 fps loop, 8 frames: equipment only breathing-level micro-motion (1–2 px), centroid fixed; 1 px residual sway at cape/ribbon tips; no walk-scale movement | ✅ 已有 |
| attack | 18 fps 單次 8 幀：後撤蓄力→舉劍→F4 前衝命中→收勢→F7 回 idle F0；護腕/護手貼持劍手不脫手不變形，披風在挥劍時向後甩；裝備不得擋住劍身 | 18 fps one-shot, 8 frames: wind-up → raise sword → F4 lunge impact → recover → F7 back to idle F0; bracer/glove sticks to the sword hand with no slip or deformation, cape sweeps back on the swing; equipment never blocks the blade | ✅ 已有 |
| hurt | 12 fps 單次 8 幀：後仰→最大後仰→回正→護胸起身→歸位；頭部飾品前甩、披風隨後仰滯後、護腕貼手腕；水平質心可位移但裝備不得脫離部位 | 12 fps one-shot, 8 frames: recoil → max recoil → recover → guard-and-rise → settle; head accessories whip forward, cape lags on recoil, bracer stays on the wrist; horizontal centroid may shift but equipment never detaches | ✅ 已有 |
| dead | 10 fps 單次 8 幀：中招→跪倒→側倒→着地→躺平→F6=F7 保持；披風/飄帶鋪開貼地不穿地（最低 pixel ≤518）、頭飾不掉不漂浮、鞋底朝上時仍對位 | 10 fps one-shot, 8 frames: hit → kneel → fall sideways → impact → lie flat → F6=F7 hold; cape/ribbons spread on the ground without clipping (lowest pixel <=518), headgear stays on, shoes align even sole-up | ✅ 已有 |
| attack_wave | 18 fps 單次 8 幀：站樁水平推送、質心水平位移 ≤12px；F3 劍氣脫手視覺幀，氣刃只在 F3/F4；護腕貼手腕、披風向後小幅擺；**須以劍氣 body 表 hero_attack_wave_<DIR>.png 同幀為底圖** | 18 fps one-shot, 8 frames: grounded horizontal push, centroid shift <=12 px; F3 is the wave-release visual frame, blade-energy only on F3/F4; bracer stays on wrist, cape sways slightly back; **must use the wave body sheet hero_attack_wave_<DIR>.png as same-frame underlay** | ✅ 底表已到（程序化合成、筆觸較粗；覆蓋層须同風格） |

---

## 七、8 方向替換表（`{DIR_CN}` / `{DIR_EN}`）

| DIR | 中文 | English | 參考底圖 |
|---|---|---|---|
| S | 正面朝向镜头（南向），全身正面 | facing south, front view toward the viewer | `hero_walk_S.png` 第 1 幀 |
| SE | 斜向畫面右下的 3/4 前視（東南向） | three-quarter front view facing bottom-right (south-east) | `hero_walk_SE.png` 第 1 幀 |
| E | 畫面右側的正側面（朝右，東向） | right-side profile facing right (east) | `hero_walk_E.png` 第 1 幀 |
| NE | 斜向畫面右上的 3/4 背面（東北向） | three-quarter back view facing upper-right (north-east) | `hero_walk_NE.png` 第 1 幀 |
| N | 正背面，背對鏡頭（北向） | back view facing away from the viewer (north) | `hero_walk_N.png` 第 1 幀 |
| NW | 斜向畫面左上的 3/4 背面（西北向） | three-quarter back view facing upper-left (north-west) | `hero_walk_NW.png` 第 1 幀 |
| W | 畫面左側的正側面（朝左，西向） | left-side profile facing left (west) | `hero_walk_W.png` 第 1 幀 |
| SW | 斜向畫面左下的 3/4 前視（西南向） | three-quarter front view facing bottom-left (south-west) | `hero_walk_SW.png` 第 1 幀 |

**方向校正追加句**（貼在正向末尾，避免機位漂移）：

- 中：`【方向校正】裝備機位須與本體表 hero_<動作>_<DIR>.png 完全一致：{DIR_CN}；禁止鏡像其他方向、禁止改機位。`
- 英：`[FACING CORRECTION] Equipment camera must exactly match the body sheet hero_<action>_<DIR>.png: {DIR_EN}; never mirror another direction, never change the camera.`

---

## 八、武器覆蓋層（`weapon` 槽）專用段

> W1 下武器不是畫在含劍 body 上，而是畫在 §三 的無劍底板上。武器覆蓋層提示詞＝§4.1/4.2 公共塊＋本段＋§六動作段＋§七方向句。
> **武器選型（2026-12-21 用戶定案）**：混合近戰 6 種——短劍/太刀/細劍/戰斧/釘錘/彎刀，全部單手揮砍姿態，可共用現有 40 張無劍底板逐幀對位；不採弓/法杖/盾（動作語義不符，須重出底板）。

### 8.1 武器變體外觀表（6 種，逐幀對位無劍底板）

> 每種武器的握柄都必須落在無劍底板補好的右手上，挥劍 F0–F7 角度與原含劍版一致；只換武器形制，其餘硬約束不變。描述已按 64 色板與角色畫風寫好。

| variant_code | 中文名 | EN name | 外觀描述（中） | Appearance (EN) | 裝備系統對應 |
|---|---|---|---|---|---|
| shortsword | 短劍 | short sword | 銀色直劍，劍身約 4px 寬、長約 56px，金色十字護手與棕色纏柄；右手單手握持角度逐幀對位；只用色板內銀／金／棕階 | Straight silver blade about 4 px wide and 56 px long, gold crossguard and brown wrapped grip; right-hand single-grip angle aligned frame-by-frame; palette silver/gold/brown only | ✅ 短劍（既有） |
| tachi | 太刀 | tachi | 微微內彎的細長刀身，長約 64px，銀亮刀鋒帶一道深色刃紋；黑色菱格柄卷、金色菱形鍔；單手握柄下段，挥砍角度對位 | Slightly inward-curved slender blade about 64 px long, bright silver edge with a dark hamon line; black diamond-wrapped grip, gold diamond guard; single-hand grip at lower handle, swing aligned | ✅ 太刀（既有） |
| rapier | 細劍 | rapier | 極細長直劍身，長約 68px、寬約 2px，銀色；小巧弧形護手與細纏柄；刺擊與挥砍都以右手單手對位 | Very thin straight blade about 68 px long and 2 px wide, silver; small curved guard and slim wrapped grip; thrust and swing both aligned to the right hand | ✅ 細劍（既有） |
| waraxe | 戰斧 | war axe | 單手戰斧，深棕木柄約 42px，頂端半月形銀灰斧刃約 20px 寬，棕灰配色；斧刃朝前，挥砍弧度與原劍一致 | One-handed war axe, dark brown wooden haft about 42 px, crescent silver-gray axe head about 20 px wide, brown/gray; edge facing forward, swing arc matches the original sword | ⚠️ 新增基底 |
| mace | 釘錘 | mace | 單手釘錘，深灰短柄約 42px，頂端銀灰錘頭約 16px 見方帶 4–6 枚短釘；深灰金屬階，挥砍質量感與原劍一致 | One-handed mace, dark gray short haft about 42 px, silver-gray head about 16 px square with 4–6 short spikes; dark gray metal steps, swing weight matches the original sword | ⚠️ 新增基底 |
| scimitar | 彎刀 | scimitar | 向外彎的弧刀，長約 58px，銀亮刀鋒、刀背較厚；銅色半月護手與棕色纏柄；單手握持，挥砍角度對位 | Outward-curved scimitar about 58 px long, bright silver edge with thicker spine; bronze crescent guard and brown wrapped grip; single-hand grip, swing aligned | ⚠️ 新增基底 |

### 8.2 武器專用硬約束（所有變體共用）

| 項 | 中 | EN |
|---|---|---|
| 底圖（weapon 專用，必讀） | 以**無劍底板** `hero_<動作>_nosword_<DIR>.png` 同幀為底圖疊上去畫；**不得以含劍本體表為底圖**（會畫出第二把劍）。含劍版僅可作挥劍角度參考，不可當底圖 | Use the **no-sword base** `hero_<action>_nosword_<DIR>.png` as the same-frame underlay; **never use the sword-bearing body sheet as underlay** (it would produce a second sword). The sword-bearing sheet may only be an angle reference, never the underlay |
| 專屬對位 | 武器握柄必須落在無劍底板補好的右手上；挥砍 F0–F7 角度與原含劍版一致（可拿原表作角度參考但不要畫出原武器）；不得出現兩件武器 | Weapon grip must land on the restored right hand of the no-sword base; swing angles F0–F7 match the original sword-bearing sheet (use it as angle reference but do not draw the original weapon); never two weapons |
| 專屬反向 | 禁止武器脫離右手、禁止畫出原劍造成雙武器、禁止武器出畫/彎曲變形/發光、禁止改握持角度、禁止畫成弓/法杖/盾等動作語義不符的武器 | no weapon leaving the right hand, no original sword drawn (no double weapon), no weapon out of canvas/bent-deformed/glowing, no changed grip angle, no bow/staff/shield or other action-semantics mismatch |

---

## 九、批量生成腳本

```bash
# 依 §五/§六/§七 自動抽取拼裝，中英成塊（中文正向+反向 → English positive+negative）
python tools/gen_hero_gear_prompt.py head            # head 槽，全部方向 × 5 動作
python tools/gen_hero_gear_prompt.py head neck cape  # 多槽
python tools/gen_hero_gear_prompt.py weapon          # 武器覆蓋層（含 W1 專屬段）
python tools/gen_hero_gear_prompt.py nosword         # W1 無劍底板專用提示詞
python tools/gen_hero_gear_prompt.py all             # 全部槽 + 武器 + 無劍底板
```

- 輸出：`design/prompts-gear-<slots>.md`，每組 4 段（① 中文正向 ② 中文反向 ③ English positive ④ English negative），中英各自成塊不穿插。
- 真源＝本卡；改本卡後重跑腳本即可同步。腳本自檢：色板 64 色、方向 8、動作段齊全、無 `{SLOT_*}`/`{ACT_*}`/`{DIR_*}` 殘留。
- attack_wave 組會自動標「⛔ 待底圖」，可拼提示詞但產圖前須先有劍氣 body 表。

---

## 十、驗收門檻（每張覆蓋表／底板）

| 項 | 門檻 |
|---|---|
| 尺寸 | 4096×576、8 幀；與對應 body 表逐幀同座標 |
| 透明 | alpha 只有 0/255；覆蓋表非裝備區 100% 透明；無棋盤格假透明 |
| 色數 | 64 色板內（或已登記的裝備色板）；色板外 = 0；8 向 × 6 動作色板一致 |
| 對位 | 與 body 表同幀疊合：裝備不超過部位、不遮眼臉（頭盔例外需標註）、與 action/motion 幅度吻合 |
| 基線 | 最低不透明 pixel ≤518；W1 底板與含劍版除劍區外逐像素一致 |
| 逐幀 | 8 幀與 body 逐幀對應；靜態件 unique<8 需標註；attack F7=idle F0、dead F6=F7 保持 |
| 目視 | 8 向無鏡像、遮擋正確、武器不雙把、W1 切換前後無空手/雙劍 |
| 驗收工具 | `python tools/review_hero_8dir_batch.py` 可直接換路徑複測（口徑：不透明像素統計、基線取最大 y） |

---

## 十一、待辦與邊界

| 事項 | 提供方 | 現況 |
|---|---|---|
| 每槽變體選哪套（預設為每槽第 1 項） | 你 | 待定；不指定則按 §五預設定案 |
| attack_wave body 8 表 | 玩家生成（見 `spec-card-hero-wave-actions.md`） | 已到貨（2026-12-21，程序化合成）；覆蓋層可產圖，须同筆觸風格 |
| 素材來源/授權/憑證 | 你 | 生成後進集中授權表 |
| 裝備色板（若用 64 色外顏色） | 隨素材提交 | 待定 |
| 引擎接入（§五清單） | 我，素材驗收後 | 排隊中；本輪不改程式 |

---

銀橙AI出品，官網 https://yinchengai.cn/，反饋郵箱：yincheng@yinchengai.cn，微信公眾號：銀橙AI。
