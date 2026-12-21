# P1 元素 VFX 生成提示詞（7 元素 · 彈道 + 命中 = 14 套）

> 用途：直接複製去生成素材。14 套沿用與地圖 v1 / P0 相同的美術基準與畫法，元素色相由 `elements.gd` 精確換算，能與已驗收的地磚、水晶、VFX 混用。
> 生成順序建議：**先各出 1 套靜態主圖確認畫風與色相 → 過了再放量做幀序列**。AI 直出通常不合格，後處理見文末。
> 規格來源：`art-asset-register.md` P1 元素 VFX 行、`vfx-integration.md` §Godot 接入規格、`elements.gd` COLORS、`prompts-p0-core-assets.md` 公共前綴。
> 交付 key 命名必須與本文件一致，註冊進 `data/vfx/manifest.json` 後即可自動取代程式佔位，戰鬥數值零改動。

---

## 公共前綴（每段提示詞前都要貼）

```text
高精度手繪像素特效，非 3D 渲染；等角斜角 2.5D 現代森林戰場，統一左上 315° 冷主光 + 底部環境反光。
離散色階塊塑形：每套 3–5 階明確跳色、按能量走向鋪色，不用平滑漸變；發光區用離散色階色帶，不用柔光/全螢幕 bloom。
同色平塗完全一致（同色相鄰率 ≥55%），禁像素噪點/抖動/高頻散點。
選擇性深藍灰 #17212B 輪廓 1–2px，受光側細、背光側粗，禁純黑粗邊。
透明 RGBA 底（alpha=0），原生 1:1 像素格，禁小圖放大/抗鋸齒。
基礎色票：夜幕藍灰 #17212B、石板藍 #34434B、苔蘚綠 #52624E、冷青 #4D8280、水晶冰藍 #A5D7D8、舊金 #B79A60。
元素色相按每套指定的主色 HEX 為準（見色票表），暗部一律向夜幕藍灰 #17212B 收斂，亮部可提 1 階但禁過曝純白大片。
色數預算：每格 ≤40 色，同色相鄰率 ≥55%，禁幀間色板漂移。
多幀紀律：6 幀 = 6 個不同關鍵姿態（禁 2 姿態交替或複製貼上），質心漂移 ≤6px、主體寬高差 ≤5%、奔跑/飛行方向不可反轉；一次性特效首尾幀可淡出但不可整體上下跳動。
橫向緊密等格 sprite sheet：無間距、無裁邊、每格同尺寸。不畫文字、水印、Logo、角標、棋盤格假透明、外框。
```

## 反向詞（整段貼）

```text
禁止：3D 渲染、平滑打光、球體高光、空氣筆、柔焦、抗鋸齒、抖動噪點、高頻噪聲、隨機散點、照片質感、寫實材質、向量圖、賽璐璐動漫風、體素拼貼、純黑粗描邊、全螢幕光暈、過曝、文字、水印、Logo、混合像素尺寸、假透明棋盤格、小圖放大糊感、角標星標、幀間色板漂移、2 姿態交替冒充 6 幀、鏡像翻轉補方向。
NEGATIVE: 3d render, smooth shading, airbrush, soft gradient, spherical highlight, blur, antialiasing, dithering noise, high-frequency noise, random speckles, photorealistic, vector art, cel-shaded anime, voxel, thick pure black outline, uniform outline, glow, bloom, overexposed, text, watermark, logo, corner badge, mixed pixel scale, fake checkerboard transparency, upscaled low-res blur, copied identical frames, two alternating key poses as six frames, frame-to-frame palette shift, mirror-flipped directions.
```

**分類附加禁令（元素 VFX 專用，按段貼）**

```text
【元素 VFX】禁把七元素只換色冒充不同效果：每元素要有可辨的形態特徵（風=旋刃/火=跳焰/冰=棱面/雷=分叉電弧/毒=滴液氣泡/光=羽翼聖芒/暗=影絲暗焰）。
禁遮住角色、地面命中點與 HUD；命中特效直徑不超過角色身寬的 1.5 倍；發光用離散色階，不用平滑光暈。
彈道供引擎沿飛行方向旋轉，主體統一畫成「水平向右飛行、尾跡在後」，禁在圖內烘焙斜向角度。
禁把元素色洗成中性白——每套主色必須在圖中佔可辨比例（亮階主色 + 中階 + 暗階三階齊全）。
```

---

## 元素色票表（主色由 `elements.gd` 精确換算，务必按 HEX 铺色）

| 元素 | key 前綴 | 主色 HEX | 命中狀態 | 形態特徵（差異化重點） |
|---|---|---|---|---|
| 風 Wind | `wind` | `#8CF2B2` | 擊退 | 旋轉風刃 + 向後拖尾氣流 |
| 火 Fire | `fire` | `#FF8C40` | 燃燒 | 跳動焰舌 + 餘燼飛屑 |
| 冰 Ice | `ice` | `#8CD9FF` | 減速 | 冰晶棱面 + 寒氣碎屑 |
| 雷 Lightning | `lightning` | `#FFEB66` | 麻痺 | 分叉鋸齒電弧 + 麻痹星芒 |
| 毒 Poison | `poison` | `#B2FF73` | 中毒 | 毒液滴 + 上升氣泡 + 腐蝕斑 |
| 光 Holy | `holy` | `#FFFAB8` | 回復 | 羽翼聖芒 + 治愈光點（暖白偏黃） |
| 暗 Dark | `dark` | `#9E73E6` | 吸血 | 影絲暗焰 + 暗紅吸血邊（紫為主，暗紅點綴） |

> 每套用**主色 + 中階（主色降 15–20% 明度）+ 暗階（向 #17212B 收斂）**三階；亮階可提 1 階但禁大片純白過曝。
> 無元素（普通彈）不必生成——沿用已驗收的 `hit` / `slash`。

---

## ① 元素彈道（7 套 `_shot`，每套 6 幀循環）

> 命名：`wind_shot.png`、`fire_shot.png`、`ice_shot.png`、`lightning_shot.png`、`poison_shot.png`、`holy_shot.png`、`dark_shot.png`
> 規格統一：每格 64×64 × 6 幀橫排 = 384×64，loop=true，24 FPS。主體水平向右飛行、尾跡在左，供引擎按速度方向旋轉。

```text
【任務：森林等角戰場 · 七元素劍氣/彈道特效組（彈道篇）】
高精度手繪像素特效，透明底，等角 2:1 與地磚同像素密度；每張 64×64 × 6 幀橫向緊密排列 = 384×64，loop=true，24 FPS。
主體統一畫成「水平向右飛行的彈丸/劍氣，尾跡拖在後方」，引擎會依飛行方向旋轉，禁圖內烘焙斜角。
6 幀為飛行中的不同關鍵姿態（形態/亮度交替推進，禁 2 幀複製），質心連續、不上下跳動、不反轉方向。

1) wind_shot.png — 風刃彈道，主色 #8CF2B2。
   2–3 片旋轉月牙風刃疊成箭形，邊緣 1 階冷青 #4D8280；尾後 3–4 縷氣流絲向後拖，刃口隨幀旋轉。

2) fire_shot.png — 火焰彈道，主色 #FF8C40。
   火球核心亮階偏暖白（小面積），外層焰舌逐幀向上跳動，尾後 2–3 點餘燼屑；禁畫成平滑球體高光。

3) ice_shot.png — 冰晶彈道，主色 #8CD9FF。
   菱形/六角冰晶棱面，3–5 個切面按面鋪 2–3 階；尾後細碎冰屑，幀間晶體微旋但不翻面。

4) lightning_shot.png — 雷電彈道，主色 #FFEB66。
   1–2 條分叉鋸齒電弧為主體，Nodes 亮階近白（小面積），尾後電弧消散；每幀分叉位置不同而非整段平移。

5) poison_shot.png — 毒液彈道，主色 #B2FF73。
   黏稠液滴為核心 + 2–3 顆上升氣泡，暗階偏苔蘚綠 #52624E；尾後滴狀拖尾，禁畫成乾淨圓球。

6) holy_shot.png — 聖光彈道，主色 #FFFAB8。
   暖白偏黃核心 + 2 片羽翼狀光芒 + 少量舊金 #B79A60 星點；亮度克制，禁整團過曝純白。

7) dark_shot.png — 暗影彈道，主色 #9E73E6。
   紫黑影團為核心，外緣 1 階暗紅吸血邊，尾後影絲纏繞；暗部向 #17212B 收斂，保持輪廓可讀。

交付：7 張 sprite sheet + 每張 frame_size 64×64 / frame_count 6 / fps 24 / loop=true 資料表 + 放大 4 倍自查圖（nearest）。
每格 ≤40 色，同色相鄰率 ≥55%，禁幀間色板漂移。
```

---

## ② 元素命中（7 套 `_impact`，每套 6 幀一次性）

> 命名：`wind_impact.png`、`fire_impact.png`、`ice_impact.png`、`lightning_impact.png`、`poison_impact.png`、`holy_impact.png`、`dark_impact.png`
> 規格統一：每格 96×96 × 6 幀橫排 = 576×96，loop=false，24 FPS。爆點居中，向外擴散後淡出；禁遮住角色。

```text
【任務：森林等角戰場 · 七元素命中特效組（命中篇）】
高精度手繪像素特效，透明底，等角 2:1 與地磚同像素密度；每張 96×96 × 6 幀橫向緊密排列 = 576×96，loop=false，24 FPS。
爆點居中心，能量向外擴散 → 峰值 → 消散，6 幀為不同關鍵姿態；直徑不超過角色身寬 1.5 倍，禁遮住角色與地面命中點。
每套主色按指定 HEX，三階齊全，形態特徵必須可辨（不可只換色）。

1) wind_impact.png — 風擊退，主色 #8CF2B2。
   3–4 圈離散風刃衝擊環向外擴 + 中心十字氣壓星；尾段氣流貼地拖尾，擊退感由不對稱拖尾表現。

2) fire_impact.png — 火燃燒，主色 #FF8C40。
   中心焰爆 + 6–8 點餘燼向外拋射 + 短促煙圈（石板藍 #34434B）；燃燒感由跳動焰舌表現，禁平滑光暈。

3) ice_impact.png — 冰減速，主色 #8CD9FF。
   冰晶放射狀碎裂 + 1–2 圈霜環；碎片帶棱面切面，末幀剩零星冰屑，減速感由收縮霜環表現。

4) lightning_impact.png — 雷麻痺，主色 #FFEB66。
   中心雷擊星爆 + 4–6 條分叉電弧向外；Nodes 亮階小面積近白，麻痹感由鋸齒電弧與不規則分叉表現。

5) poison_impact.png — 毒中毒，主色 #B2FF73。
   毒液濺射 + 擴散毒霧（離散色階圓斑）+ 地面腐蝕斑（≤2px 貼地）；中毒感由氣泡與腐蝕斑表現。

6) holy_impact.png — 光回復，主色 #FFFAB8。
   聖光柱由下而上 + 羽翼光芒 + 上升治愈光點；暖白偏黃，舊金 #B79A60 星點點綴，禁過曝。

7) dark_impact.png — 暗吸血，主色 #9E73E6。
   暗影侵蝕向外擴 + 暗紅吸血絲回流（暗紅只作點綴）+ 中心紫黑影核；吸血感由「向外侵蝕 + 向內回流」雙向動態表現。

交付：7 張 sprite sheet + 每張 frame_size 96×96 / frame_count 6 / fps 24 / loop=false 資料表 + 放大 4 倍自查圖（nearest）。
每格 ≤40 色，同色相鄰率 ≥55%，禁幀間色板漂移。
```

---

## 後處理與驗收（每套都要過）

1. **減色**：用索引色/調色盤工具減到 ≤40 色，把 AI 給的漸變改成明確色階斷層。
2. **清噪**：高頻散點與抖動一律刪除；同色平塗區必須完全一致。
3. **重畫能量流**：火焰/氣流/電弧/影絲按 3–8px 成組、簇內同向；緊貼主色三階。
4. **自查**：nearest 放大 4 倍看，必須看到色階簇而不是糊成一團；透明底確認 alpha 二值（0/255）。
5. **幀序列**：逐幀疊圖看質心漂移 ≤6px、寬高差 ≤5%；6 幀必須 6 個不同姿態。
6. **元素辨析**：7 套並排看，閉眼也能靠形態（非僅顏色）分辨風火冰雷毒光暗。

## 接入時的落位（生成後我來做，這裡先寫清楚）

- **存放**：14 張 PNG 放 `assets/fx/`；key 與本文件一致（`{element}_shot` / `{element}_impact`）。
- **註冊**：在 `data/vfx/manifest.json` 按 `vfx-integration.md` 格式逐條填入 `path` / `frame_size` / `frame_count` / `fps` / `pixel_size` / `loop`；`fx.gd` 無需改動、開機自動註冊。
- **彈道替換**：`projectile.gd` 的 `_tint()` 目前給 `Polygon2D` 上色；物件攜帶 `element`（中文名），用映射 `{"風":"wind","火":"fire","冰":"ice","雷":"lightning","毒":"poison","光":"holy","暗":"dark"}` 查 key，`launch()` 時把視覺換成 `AnimatedSprite2D` 播 `{element}_shot`，引擎按 `velocity.angle()` 旋轉；命中判定（`world_pos.distance_to < 1.0`）完全不動。
- **命中替換**：`projectile.gd:92` 的 `Fx.impact(world_pos, Elements.color(element))` 改為優先 `Fx.play_sprite_effect("{element}_impact", world_pos, ...)`，未註冊時回落原 `Fx.impact`；元素狀態（`apply_element`）與暗元素吸血（`_heal_crystal`）邏輯零改動。
- **驗證**：P0 素材探針擴充檢查 14 個新 key 註冊/播放；戰鬥閉環探針 29 PASS 不得退化；離屏截圖確認七元素彈道/命中朝向與可讀性。

## 授權提醒

Mythryl 等付費包明確禁 AI 訓練，別拿它的圖當生成輸入；只用文字描述或 CC0 包（Zuujis / Kenney）作參考。生成服務的輸出授權條款請留存截圖，補進 `art-asset-register.md` 的憑證欄。
