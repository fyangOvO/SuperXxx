# 森林敵人生成提示詞（7 種小怪 + 首領巨角鹿王）

> 用途：**直接複製去生成**。配套規格卡：[spec-card-forest-enemies.md](spec-card-forest-enemies.md)。
> 組合公式（每次生成照這條拼）：**① 通用正向護欄 → ② 通用反向詞 → ③ 分類附加禁止 → ④ 本批公共前綴 → ⑤ 物種主體段 → ⑥ 動作狀態段 → ⑦ 交付尾巴**。
> 缺任何一段不出圖。**先看圖再點頭**：7 張參考圖只借剪影分級／配色角色／火焰披掛／道具辨識度，**不照抄白底厚塗人形**。
> 放量紀律：**先只做 `boar_idle` 4→8 幀樣片**，L1 數值＋L2 技法＋L3 與參考圖並排人工比對全過，才做其餘 39 張表。

---

## ① 通用正向護欄（整段貼最前，中英各一份）

```text
【輸出硬約束 — 全部滿足，缺一即退】
1. 背景：必須是真正的透明底 RGBA（alpha=0），不要把棋盤格畫進圖；無法透明則用純洋紅 #FF00FF 或純黑底並在交付時註明。
2. 有限色板：成品像素級色數達標（普通敵人 40–72，首領 80–120）。同一平塗區顏色必須完全一致（同色相鄰率 ≥55%），禁止像素級噪聲抖動。
3. 原生 1:1 像素格交付（1px=1px）；禁止小圖放大、重采樣、抗鋸齒後冒充高精度。
4. 畫法：手繪像素，不是 3D 渲染。離散色階塊按形體走向鋪色、分段關節、選擇性深藍灰輪廓（禁純黑粗邊）、左上 315° 冷主光 + 底部環境反光。
5. 眼睛（有眼部的素材）：必須 6 層——深色眼眶 / 暖白眼白 / 帶深淺的虹膜 / 深色瞳孔 / 冷白高光點 / 下瞼反光。
6. 多幀/多向：每幀姿態差異肉眼可辨；每幀畫布對齊（腳底基線漂移 ≤2px、質心漂移 ≤8px、幀間主體寬/高差 ≤3%）；8 幀 = 8 個不同關鍵姿態（禁 2 姿態交替重複）；不得鏡像翻轉補方向。
7. 投影：最多 1–2px 貼地陰影，禁止烘焙整塊橢圓大陰影。
8. 視角按規格卡（等角斜角 2.5D 單向 S / 3-4 視角），不擅自改為純側視/正視/俯視。
9. 禁工具水印/角標/星標烘焙進畫面；畫面裡除主體外不得有任何非素材元素。

[OUTPUT HARD CONSTRAINTS — all must be satisfied]
1. Background: true transparent RGBA (alpha=0). Never paint a checkerboard into the image. If the tool cannot output transparency, use solid magenta #FF00FF or solid black and note it.
2. Limited palette: final pixel-level color count within budget (normal enemy 40-72, boss 80-120). Identical flat-fill colors must be exactly uniform (same-color adjacency >=55%); no pixel-level noise or dithering.
3. Native 1:1 pixel grid (1px = 1px). Never upscale, resample or anti-alias a small sprite to fake high resolution.
4. Technique: hand-drawn pixel art, NOT a 3D render. Discrete color bands following anatomy, segmented joints, selective dark blue-grey outline (no thick pure black), cold key light from upper-left 315 degrees with warm ambient bounce at bottom.
5. Eyes (for any asset with eyes): six distinct layers — dark socket, warm sclera, shaded iris, dark pupil, cool white highlight dot, lower-lid bounce light.
6. Multi-frame: every frame visibly different in pose; aligned canvas (foot baseline drift <=2px, centroid drift <=8px, subject width/height variation <=3%); 8 frames = 8 distinct key poses (no 2-pose alternation); never mirror-flip.
7. Shadows: at most a 1-2px contact shadow; never bake a large elliptical ground shadow.
8. Viewpoint per spec card (isometric 2.5D, single S-facing 3/4 view); do not change to pure side, front or top view.
9. No tool watermark, corner badge or star mark baked into the image; nothing non-asset inside the frame.
```

---

## ② 通用反向詞（整段貼）

```text
禁止：3D 渲染、平滑打光、smooth shading、球體高光、空氣筆、柔焦、抗鋸齒、抖動噪點、
高頻噪聲、隨機散點、照片質感、寫實材質、向量圖、赛璐璐动漫风、体素方块拼贴、等粗圆柱四肢、
白方块眼睛、纯黑粗描边、每个零件独立描边、模糊、光晕、过曝、文字、水印、Logo、混合像素尺寸、
灰白棋盘格画进图里（假透明）、小图放大的糊感、整块烘焙阴影、多帧复制粘贴、2 姿态交替充当 8 帧、
帧间上下弹跳或大小闪动、角标水印、镜像翻转补方向。

NEGATIVE: 3d render, smooth shading, airbrush, soft gradient, spherical highlight, depth of field,
blurry, antialiasing, dithering noise, film grain, high-frequency noise, random speckles,
photorealistic, vector art, cel-shaded anime, voxel blocky body, cylinder limbs, single white square eye,
thick pure black outline, uniform outline, glow, bloom, overexposed, text, watermark, logo,
mixed pixel scale, fake checkerboard transparency baked into image, upscaled low-res blur,
baked large ellipse shadow, copied identical frames, two alternating key poses as eight frames,
frame-to-frame vertical bounce or size flicker, corner badge / star watermark, mirror-flipped directions.
```

---

## ③ 分類附加禁止（敵人/首領 + 動畫面，兩段都貼）

```text
【敵人 / 首領（非人形）】禁圓筒四肢/楔形頭錐；禁白方塊眼；禁自適應鏡像補向；禁大塊平塗冒充體積；首領禁和小怪同剪影只放大。
Extra negatives: no cylinder limbs or cone/wedge head; no single white square eye; no auto-mirrored directions; no flat blob posing as volume; boss must not be a scaled-up mob silhouette.

【動畫面（所有類型）】禁 8 幀複製同一姿態；禁 2 姿態交替充數；禁幀間整體位移/上下跳（基線 ≤2px、質心 ≤8px）；禁幀間色板漂移/亮度跳變；禁角標水印。
Extra negatives: no duplicated identical pose across eight frames; no 2-pose alternation posing as eight frames; no vertical bounce or centroid drift between frames; no palette shift or brightness flicker; no corner badge or star watermark.
```

---

## ④ 本批公共前綴（正確性/配色/精度/紀律，每段提示詞都要貼）

```text
高精度手繪像素畫，非 3D 渲染；等角斜角 2.5D 現代森林戰場，單向 S（面朝鏡頭下方、3/4 視角），統一左上 315° 冷主光 + 底部環境反光。
離散色階塊塑形：每個材質 3–5 階明確跳色、按形體走向鋪色，不用平滑漸變；毛髮/苔蘚/甲殼用 3–8 像素成組筆觸簇，簇內同向、簇間差 1 階。
同色平塗完全一致（同色相鄰率 ≥55%），禁像素噪點/抖動/高頻散點；劇變>30 的相鄰對 ≤12%、孤立像素 ≤5%、主體非透明像素 ≥45%。
選擇性深藍灰 #17212B 輪廓 1–2px，受光側細、背光側粗，禁純黑粗邊；眼睛 6 層（眼眶/暖白眼白/虹膜/瞳孔/冷白高光/下瞼反光）。
透明 RGBA 底（alpha=0），原生 1:1 像素格，禁小圖放大/抗鋸齒；貼地陰影僅 1–2px，禁大橢圓。
色票：夜幕藍灰 #17212B、石板藍 #34434B、苔蘚綠 #52624E、冷青 #4D8280、水晶冰藍 #A5D7D8（焦點）、舊金 #B79A60（點綴）、英雄暖棕紅 #A9654E。暗部偏冷青藍灰，反光偏環境色。
色數：普通敵人每幀 40–72、首領 80–120；相鄰色差 4.0–8.0（下限擋平塗、上限擋噪點）；單色平塗塊 ≤24×24；4 倍 nearest 放大後邊緣必須純階梯。
多幀紀律：8 幀 = 8 個不同關鍵姿態（禁 2 姿態交替），同一畫布、同一腳底基線（見各物種），基線漂移 ≤2px、質心漂移 ≤8px、幀間主體寬高差 ≤3%，禁幀間上下跳動/大小閃動/色板漂移。
不畫文字、水印、Logo、角標、棋盤格假透明。
```

---

## ⑤ 物種主體段（逐物種，選一段貼在 ④ 後面）

> 下段每行都是**必畫**，不是建議。生成方要能在交付自述裡逐條指出畫法。
> 造型來源：自然生物，**不是**參考圖的人形盔甲戰士；參考圖只借配色角色與火焰/披掛離散化思路。

### boar 野豬（768×768，腳底基線 y=660）
```text
主體：厚實前衝的森林野豬，苔蘚綠與石板藍背鬃、骨白外露獠牙，低伏前傾剪影。
必畫：上下獠牙 2 階骨白 + 吻部軟骨 3 階；背頸鬃毛分束、每束 3 階、3–8px 筆觸簇、順前衝方向倒伏；肩峰有明顯轉折色階（不是圓筒）；眼睛 6 層；四肢肩→上臂→蹄、每關節 1 階；偶蹄 2 瓣角質 3 階；短細尾。
禁：等粗圓筒四肢、一根錐子當鼻、白方塊眼、大塊平塗背鬃、整圖平滑打光。
```

### bison 野牛（768×768，腳底基線 y=660）
```text
主體：厚重肩峰的森林野牛，石板藍厚甲體、舊金彎角、冰藍霜斑（局部焦點 ≤10% 面積）、苔綠縫隙，全剪影最高點是肩峰。
必畫：肩峰 3–5 階厚甲；舊金角 2–3 階、角基有過渡；霜斑用冰藍離散色帶不漸層；眼睛 6 層 + 鼻鏡 2 階；四肢粗壯分段、腕/蹄可辨；腹線暗帶順體長。
禁：角是兩根等粗光棒、霜斑畫成平滑漸層、身體是大圓筒、純黑粗邊。
```

### swarm 蟲群（512×512，腳底基線 y=440）
```text
主體：小而密的森林蟲群，多隻小蟲互相重疊成團，苔蘚綠＋黃綠毒焰小點，剪影「小而密」但 1:1 下不糊成一團。
必畫：主體非透明像素 ≥45%（舊包僅 20% 被退，這是硬門）；每隻至少可辨頭/胸/腹三段 + 2–4 足；翅用 2 階冷青表現半透明感、不作平滑透明；毒焰點黃綠 2–3 階離散點、不成柔光；可見的每隻眼睛 6 層。
禁：一團模糊綠點、少數幾隻大蟲冒充蟲群、噪點刷色差、瞳孔缺席。
```

### spider 蜘蛛（512×512，腳底基線 y=440）
```text
主體：八足森林蜘蛛，深藍灰＋暗紫，冰白蛛絲，頭胸與腹部兩段分明。
必畫：腹背花紋筆觸簇；八足每足分 3 節、節間 1 階、關節轉折可讀（禁等粗直筒）；蛛絲冰白離散點串、等角拋物線不成平滑直線；8 眼中至少 4 隻可見 6 層；毒牙 2 階。
禁：蜘蛛腿是直筒、蛛絲是平滑白線、白方塊眼、整張只有紫色平塗。
```

### centipede 蜈蚣（512×512，腳底基線 y=440）
```text
主體：多節長軀森林蜈蚣，苔綠多節甲殼 + 冷青腹節，節間 3 階，長軀在 8 幀中保持全長不伸縮。
必畫：≥8 體節、每節甲片 3 階、節間 1 階過渡；每節一對分段步足；頭部觸角 + 毒牙可辨、眼睛 6 層；冷青腹節與苔綠背節分區清楚。
禁：長軀畫成一整條平塗直筒、體節用噪點分隔、步足等粗、幀間長短忽變。
```

### flower 食人花／孢子團（512×512，腳底基線 y=440）
```text
主體：靜態紮根的森林食人花，粉紫花瓣 + 苔綠莖 + 孢子囊，張口可讀。
必畫：花冠 4–6 片花瓣、每片 3 階；口部齒狀內緣 2 階 + 喉部暗階；莖分節、有 3–8px 葉簇；孢子囊粉紫／黃綠 2–3 階離散點；根部固定 y 基線、紮根不位移。
禁：花瓣平滑漸層、孢子囊是柔光暈、整株是一團粉色、根部每幀換位置。
```

### vine 藤蔓（512×512，腳底基線 y=440）
```text
主體：靜態紮根的森林藤蔓，苔綠藤蔓分節 + 深藍灰木質，末端抓人倒鉤清楚。
必畫：主藤分節、每節 3 階、關節可彎；抓人鉤末端倒鉤 2–3 階、形狀可讀；葉簇生、每簇 3 階；木質與苔綠分區；基部固定在 y 基線。
禁：一整塊綠色平塗冒充體積、倒鉤是白色三角、藤蔓平滑管狀、基部漂移。
```

### boss 巨角鹿王（1536×1536，腳底基線 y=1320）
```text
主體：高大的森林巨角鹿王，木質鹿角主干 + 3–5 分叉、冰藍焰、舊金苔掛，壓迫感剪影（不是小怪放大）。
必畫：鹿角主干 + 3–5 分叉、粗細逐級遞減、木質環紋 2–3 階；額頭骨質色階、頰骨轉折、吻部細長；眼睛 6 層、比小怪更銳利；頸鬃分束比狼更長、帶苔掛；軀幹胸深腹淺 + 1–2 塊苔蘚/傷痕筆觸簇；偶蹄 2 瓣、角質 3 階；輪廓比小怪更尖銳、對比更強。
禁：鹿角是兩根等粗光棒、与小怪同剪影只放大、冰焰是平滑光暈、眼睛白點、pure black outline。
```

---

## ⑥ 動作狀態段（選一段貼在 ⑤ 後面；8 個不同關鍵幀）

```text
【idle】8 幀呼吸/體重微轉：耳/尾/鬃/葉隨節奏微動，腳底零漂移；8 幀兩兩姿態可辨，禁只動一條線充數。
【move】8 幀完整步態循環：前後肢交替、重心左右轉移、頭部小幅跟隨；F0 與 F8 可 seamless 接回；禁整圖平移當走路。
【attack】8 幀前搖→出擊→收勢：前搖可讀（壓低/後縮）、出擊有速度線（離散色帶）、收勢回中立；禁只有一幀張嘴。
【hurt】8 幀向後縮身/甩頭：眼睛眯、耳/角後貼、重心後移再回穩；中斷 attack 的姿態可讀。
【death】8 幀倒地：四肢/體節失去支撐、頭垂地、前 6 幀姿態各異、最後 2 幀落地趨穩（**死亡是「8 幀 8 姿態」的唯一例外**，F6/F7 靜止不算違規）；禁瞬間消失或整圖旋轉倒下。
【spawn（僅 boss）】8 幀由伏到立、鹿角逐節展開、冰藍焰由弱到強；剪影由低到高、壓迫感逐幀建立。
【phase2（僅 boss）】8 幀二階段：鹿角/冰焰轉暗紫緋紅、裂痕與苔掛灼痕可辨、體態更前傾；與 idle 逐幀可區分，禁整圖換色。
```

物種專用動作提示（貼在對應動作段後）：
- `boar / bison` attack = 低頭衝撞、肩峰先動、蹄刨地揚塵（塵埃貼地 1–2px，不遮角色）。
- `swarm` attack = 成團向前撲咬、部分小蟲離群再回到群體，群體不透明像素全程 ≥45%。
- `spider` attack = 前肢壓低吐絲、蛛絲等角拋物線由腹部射出。
- `centipede` attack = 頭部前咬、體節跟進成波、全長不縮。
- `flower / vine` 無 move；attack = 花冠張口/藤鉤甩出，基部固定不位移。
- `boss` attack = 鹿角下壓 + 前蹄震地（配合已接入 `mob_stomp` / `boss_ground_pound` 特效）。

---

## ⑦ 交付尾巴（每段提示詞最後都要貼）

```text
交付：1 張橫排精靈表 PNG，尺寸 = 8 × 單幀邊長（boar/bison 6144×768；swarm/spider/centipede/flower/vine 4096×512；boss 12288×1536），8 幀由左至右。
manifest 欄位：name / frame_w / frame_h / cols=8 / rows=1 / frames=8 / fps / loop / foot_baseline / world_size。
自述：用了哪些色階、每部位如何處理、工具名、本段完整提示詞（含反向詞）。
4 倍 nearest 放大自查：看到色階簇才算過；看到平滑或噪點就重做，別交上來。
```

---

## 後處理與驗收（生成方必讀，我方照此退貨）

1. **減色**：每幀降到普通敵人 40–72 / 首領 80–120 色，把平滑漸層改成明確色階斷層。
2. **清噪**：刪高頻散點與抖動；同色平塗區完全一致；相鄰色差壓回 4.0–8.0。
3. **重畫筆觸簇**：毛/苔/甲/葉按 3–8px 成組、簇內同向。
4. **補眼睛 6 層**、重描選擇性輪廓（受光側細、背光側粗）。
5. **自查**：alpha 二值（0/255）、4× nearest 純階梯、基線漂移 ≤2px、質心漂移 ≤8px、8 幀 8 姿態。
6. **對照參考圖**：只比「畫法同源」（離散色階＋筆觸簇＋6 層眼），不比人形造型。

---

## 接入落位（生成後我做，本書不改程式碼）

- PNG → `assets/sprites/{kind}_{state}.png`，Godot 無頭 reimport 生 `.import`。
- `enemy.gd` 按 wolf 模式為 8 個 kind 加 sprite sheet 路徑 + 狀態機；無表時回退 `Art.*` 佔位。
- manifest key 逐字等於 kind 名，與 `wave_manager.gd::ENEMY_KIND_BY_ID` 對齊；血量/傷害/抗性/間隔零改動。
- 復測：40 張路徑存在、幀數推導、狀態切換、死亡回收。
