# 《七傳說》現代森林戰場 · 地形資產包（terrain）

等角 2.5D（2:1 菱形）手繪像素地形：地磚圖集、地表格物件、焦點區覆蓋層。全部為原生 1:1 像素格、透明 RGBA（alpha 只取 0 / 255）、無抗鋸齒、無文字。

## 0. 交付清單

| 檔案 | 尺寸 | 說明 |
| --- | --- | --- |
| `tileset_atlas.png` | 440×168 | 地磚圖集：6 列×4 行、每格 64×32、格間距 gutter=8 px（含四邊 8 px 邊距）、共 24 格 |
| `seam_check.png` | 256×128 | 4×4 平鋪接縫檢查（16 格 64×32 草磚混鋪、原生 1:1、無透明破洞）；`seam_check@4x.png`（1024×512）為最近鄰 4× 檢視版 |
| `objects/*.png` | 128×128 / 192×192（+ 1 張 340×206） | **36 張地表物件**＝**原 21 件**（Doubao 包，7 類×3 變體）＋**pixel-grove 補充 15 件**（2026-12-24：`barrel`／`campfire`／`crate`／`glowing_mushroom`／`gravestone`／`mossy_wall`／`rock`／`signpost`／`stone_arch`／`stone_bridge`／`stone_column`／`stonelantern`／`stump`／`torch`／`well`，見 `design/reference/pixel_grove_props/`）；透明底、不裁切畫布（`stone_bridge` 為沿橋軸接長的 340×206） |
| `manifest.json` | — | 物件清單（**`objects` 36 條＝原 21＋補充 15**，`object_count: 36`）：名稱/尺寸/bbox/掛點/變體數/指標 + 調色板/光向/輪廓約定 |
| `objects_on_tiles.png`（= `scale_contact.png`） | 940×620 | **原 21 件**物件按 manifest 掛點落在 12×12 地磚場上的 1:1 合成圖（另有 `@2x` 放大檢視）。⚠ **合成圖仍只含原 21 件**：生成腳本 `build/render_composites.py` 不在倉庫，pixel-grove 補充 15 件未重製進圖（其視覺預覽另見 `design/reference/pixel_grove_props/{props_sheet,diorama_preview}.png`） |
| `rune_ring.png` | 256×128 | 水晶基座符文石圈（透明疊加層，貼合 2:1 等角，中心透空可透見基座） |
| `spawn_marker.png` | 128×64 | 出生口提示：等角冰藍箭頭 + 放射地裂 + 舊金符文 |
| `focus_overlay_composite.png` | 960×640 | `rune_ring` + `spawn_marker` + 6 件小物件疊在 12×12 地磚場上的 1:1 合成圖（另有 `@2x`） |
| `README.md` | — | 本文件（色票說明 / 指標 / 方法 / 來源） |

## 1. 色票（有限色階，7 條手工離散梯 + 6 個規格錨色）

### 1.1 規格錨色（逐字）

| 名稱 | Hex | 在本包中的角色 |
| --- | --- | --- |
| 夜幕蓝灰 | `#17212B` | 轮廓 / 深影 / 贴地影 |
| 石板蓝 | `#34434B` | 湿石、石柱基色 |
| 苔藓绿 | `#52624E` | 草地、苔藓、灌木 |
| 冷青 | `#4D8280` | 草尖冷调、湿石冷高光、水洼 |
| 水晶冰蓝 | `#A5D7D8` | 焦点：冰蓝苔、水晶、符文高光 |
| 旧金 | `#B79A60` | 符文、旧金点缀、蘑菇/落叶暖调 |

### 1.2 離散階梯（index 0 = 最暗；**粗體**為規格錨色）

- **night**（夜幕蓝灰，6 階）：0 `#0C131A` · 1 `#121A23` · **2 `#17212B`** · 3 `#1E2A36` · 4 `#263543` · 5 `#2F4050`
- **slate**（石板蓝，10 階）：0 `#1E2830` · 1 `#27323B` · 2 `#2E3B44` · **3 `#34434B`** · 4 `#3F4E57` · 5 `#4B5B64` · 6 `#586872` · 7 `#667780` · 8 `#76878F` · 9 `#8A9A9F`
- **moss**（苔藓绿，12 階）：0 `#19221A` · 1 `#222D22` · 2 `#2C382B` · 3 `#374434` · 4 `#43513E` · 5 `#4B5A45` · **6 `#52624E`** · 7 `#5F7058` · 8 `#6C7D64` · 9 `#7A8B70` · 10 `#899A7E` · 11 `#98A98B`
- **teal**（冷青，12 階）：0 `#1B3538` · 1 `#234245` · 2 `#2B4E51` · 3 `#34595B` · 4 `#3D6465` · 5 `#457070` · **6 `#4D8280`** · 7 `#5C908D` · 8 `#6E9E9B` · 9 `#82ADAA` · 10 `#96BDBA` · 11 `#ABCFCB`
- **gold**（旧金，12 階）：0 `#4A3A20` · 1 `#56442A` · 2 `#624F33` · 3 `#6E5A3C` · 4 `#7B6645` · 5 `#88734F` · 6 `#968059` · 7 `#A48D63` · **8 `#B79A60`** · 9 `#C2A974` · 10 `#CFB88A` · 11 `#DDD0A2`
- **dirt**（泥土棕，11 階）：0 `#2A211A` · 1 `#332921` · 2 `#3D3227` · 3 `#473B2E` · 4 `#524436` · 5 `#5D4E3E` · 6 `#695947` · 7 `#756451` · 8 `#81705C` · 9 `#8E7C66` · 10 `#9C8A72`
- **ice**（水晶冰蓝，5 階）：0 `#7FB0B2` · 1 `#8FBCC0` · **2 `#A5D7D8`** · 3 `#B8E2E2` · 4 `#D2ECEC`

用色規則：

- 所有像素（地磚、物件、焦點層）只取自上表 7 條梯，無表外色；陰影/暗部一律走 cold 端（night / slate[0..3] / teal[0..3]），不使用純黑。
- 每個材質在單一像素物件上只取 3–5 階明確跳階（例：草地 = moss 5/7/9 ±1，濕石 = slate 4/6/8 + teal 冷高光，蘑菇傘蓋 = 2–3 階 + 少量斑點）。
- 焦點發光只用 `gold` 與 `ice`：符文/舊金 = gold {6, 8, 10}（`#968059` → `#B79A60` → `#CFB88A`）；冰藍光 = ice {0, 2, 4}（`#7FB0B2` → `#A5D7D8` → `#D2ECEC`）。無柔光、無全屏 bloom、無過曝白。

## 2. 光照 / 輪廓 / 陰影（全包統一）

- 主光：左上 315° 冷主光（每格/每件的高光面在左上，暗面在右下），底部僅加環境冷反光（teal/slate 低階，不做球面高光）。
- 輪廓：選擇性深藍灰 `#17212B`（night[2]），受光側 1 px、背光側 2 px；無純黑粗邊。
- 物件貼地影：僅 1–2 px 扁橢圓（night[1] 上行、night[2] 下行）緊貼底部，不延伸到遠方、不蓋單位。
- 地磚無烘焙大陰影：地磚內只有材質自身 1–2 px 貼地暗邊（石縫、石子底、葉脈等），無整塊投影。

## 3. 地磚 `tileset_atlas.png`

### 3.1 圖集佈局

```
每格 64×32（2:1 菱形，透明角），格間距 gutter = 8 px，四邊邊距 8 px
col_x(c) = 8 + c * (64 + 8)      c = 0..5
row_y(r) = 8 + r * (32 + 8)      r = 0..3
atlas 尺寸 = 8 + 6*64 + 5*8 = 440 ；8 + 4*32 + 3*8 = 168
```

| 行 \ 列 | 0 | 1 | 2 | 3 | 4 | 5 |
| --- | --- | --- | --- | --- | --- | --- |
| row 0 | `grass_light_a` | `grass_light_b` | `grass_light_c` | `grass_mid_a` | `grass_mid_b` | `grass_mid_c` |
| row 1 | `grass_dark_a` | `grass_dark_b` | `grass_dark_c` | `wetstone_a` | `wetstone_b` | `wetstone_c` |
| row 2 | `dirt_a` | `dirt_b` | `dirt_c` | `leaf_a` | `leaf_b` | `leaf_c` |
| row 3 | `gravel_a` | `gravel_b` | `gravel_c` | `path_corner_a` | `path_corner_b` | `path_corner_c` |

類別：`grass_light_*` / `grass_mid_*` / `grass_dark_*`（草地明/中/暗 3 階 ×3 變體）、`wetstone_*`（濕石 ×3）、`dirt_*`（泥土 ×3）、`leaf_*`（落葉 ×3）、`gravel_*`（小碎石 ×3）、`path_corner_*`（路徑轉角 ×3：ne_se 向右下轉、nw_sw 向左下轉、se_sw 上方開口轉）。

### 3.2 單格實測指標（§6.2 地磚行門檻：16–28 色、相鄰色差 3.0–7.0、劇變>30 佔比 ≤12%、同色相鄰率 ≥55%、孤立像素率 ≤5%、單色平塗塊 ≤32×32）

| # | 地磚 | grid | 世界種子 seed | 色數 | 相鄰色差 | 劇變>30 | 同色相鄰率 | 孤立像素率 | 最大平塗塊 | 判定 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | `grass_light_a` | 0,0 | 4 | 16 | 5.18 | 3.7% | 74% | 0.00% | 23×27 | PASS |
| 2 | `grass_light_b` | 1,0 | 9 | 16 | 5.39 | 4.7% | 72% | 0.00% | 25×20 | PASS |
| 3 | `grass_light_c` | 2,0 | 1 | 18 | 6.35 | 4.3% | 67% | 0.00% | 25×26 | PASS |
| 4 | `grass_mid_a` | 3,0 | 0 | 16 | 5.07 | 3.9% | 70% | 0.00% | 18×17 | PASS |
| 5 | `grass_mid_b` | 4,0 | 1 | 18 | 5.63 | 4.3% | 70% | 0.00% | 19×30 | PASS |
| 6 | `grass_mid_c` | 5,0 | 0 | 16 | 4.55 | 1.4% | 71% | 0.00% | 26×15 | PASS |
| 7 | `grass_dark_a` | 0,1 | 2 | 17 | 5.59 | 3.3% | 71% | 0.00% | 28×26 | PASS |
| 8 | `grass_dark_b` | 1,1 | 0 | 19 | 4.88 | 2.9% | 74% | 0.00% | 23×25 | PASS |
| 9 | `grass_dark_c` | 2,1 | 1 | 16 | 5.44 | 3.0% | 69% | 0.00% | 17×20 | PASS |
| 10 | `wetstone_a` | 3,1 | 1 | 18 | 6.17 | 5.8% | 70% | 0.00% | 18×18 | PASS |
| 11 | `wetstone_b` | 4,1 | 11 | 19 | 6.49 | 4.3% | 71% | 0.00% | 22×18 | PASS |
| 12 | `wetstone_c` | 5,1 | 25 | 17 | 6.67 | 6.5% | 73% | 0.00% | 17×19 | PASS |
| 13 | `dirt_a` | 0,2 | 0 | 18 | 3.92 | 1.7% | 74% | 0.00% | 28×29 | PASS |
| 14 | `dirt_b` | 1,2 | 30 | 16 | 4.38 | 2.5% | 73% | 0.00% | 30×19 | PASS |
| 15 | `dirt_c` | 2,2 | 9 | 18 | 4.75 | 1.5% | 68% | 0.00% | 26×23 | PASS |
| 16 | `leaf_a` | 3,2 | 2 | 19 | 5.44 | 3.2% | 68% | 0.00% | 28×24 | PASS |
| 17 | `leaf_b` | 4,2 | 1 | 21 | 6.92 | 5.6% | 66% | 0.00% | 29×17 | PASS |
| 18 | `leaf_c` | 5,2 | 1 | 16 | 5.87 | 3.6% | 67% | 0.00% | 21×17 | PASS |
| 19 | `gravel_a` | 0,3 | 1 | 17 | 5.77 | 4.0% | 70% | 0.00% | 32×21 | PASS |
| 20 | `gravel_b` | 1,3 | 0 | 16 | 5.07 | 1.3% | 70% | 0.00% | 26×25 | PASS |
| 21 | `gravel_c` | 2,3 | 1 | 16 | 4.81 | 2.2% | 71% | 0.00% | 24×23 | PASS |
| 22 | `path_corner_a` | 3,3 | 1 | 16 | 5.64 | 4.8% | 71% | 0.00% | 26×26 | PASS |
| 23 | `path_corner_b` | 4,3 | 3 | 16 | 4.93 | 4.5% | 74% | 0.00% | 32×22 | PASS |
| 24 | `path_corner_c` | 5,3 | 6 | 16 | 6.44 | 6.5% | 70% | 0.00% | 26×15 | PASS |

彙總（24/24 PASS）：色數 16–21；相鄰色差 3.92–6.92；劇變>30 1.3%–6.5%；同色相鄰率 66%–74%；孤立像素率 0.00%；最大平塗塊 32×30（≤32×32）。

指標口徑：非透明像素逐像素 RGB 三通道絕對差均值 = 相鄰色差；劇變 = 相鄰差 >30 的像素對佔比；同色相鄰率 = 4 鄰域同色像素對佔比；孤立像素 = 無同色 4 鄰的像素佔比；平塗塊 = 同色 4 連通域 bbox 最大寬/高。

### 3.3 無縫平鋪的實現要點

- 所有材質噪聲（草叢密度、石板 Voronoi、土粒、落葉分佈、碎石卵石）都在**世界格點座標**上取樣（菱形格 → (u,v) 旋轉座標 = 2:1 等角地表平面），不是按貼圖座標取樣，因此相鄰兩格的圖案跨邊界天然連續。
- 菱形外的四角為 alpha=0，堆放時由下層或相鄰格補滿；2:1 菱形格按 `origin(i,j) = (32*(i-j), 16*(i+j))` 排列即完全覆蓋平面，無縫、不錯位、不露底。
- 同材質跨格連續：同一世界窗只出一格，24 格取 24 個互不重疊的世界窗（`grid` 欄），因此無「同一張複製」的變體；`seed` 是為同時滿足全部數值閘門而做的同窗種子微調（0–59 次內首個通過者）。
- `seam_check.png`：4×4 = 16 格（草地明/中/暗混鋪，64×32/格 → 原生 256×128；`seam_check@4x.png` 為 1024×512 的 4× 檢視版）整幅平鋪。菱形外側四角為 alpha=0，屬正常菱形外區域且與畫布邊界連通；不在邊界連通的透明破洞數 = **0**（無破洞、無接縫線、無錯位）。

## 4. 地表物件 `objects/` + `manifest.json`

> **本節（§4 主表）只描述原 21 件（Doubao 包）**；pixel-grove 補充 15 件見 **§4.1**，兩批的共同注意事項見 **§4.2**。

原 21 件：7 類 × 3 變體 = 21 張透明 PNG（alpha 0/255），畫布 128×128（草、灌木、flower_*、mushroom_*、vine_b）或 192×192（vine_a、vine_c、pillar_*、log_*），**不裁切**，物件內容按 anchor 貼合；外形差異見 manifest `anchor_hint` 與 `bbox`。

- 掛點 `anchor`：絕大多數 = bottom-center（物件底行中點），落位時把 anchor 對到地磚中心 + (0, +8)（見 `objects_on_tiles.png`）；`vine_a` 為垂掛變體，anchor = top-center（掛在樹枝/岩壁下緣）。
- 輪廓：以 lit/shade 側往外畫 night[2] 1–2 px（草/藤 0–1 px、其餘 1–2 px）；貼地影 = 2 px 扁橢圓（night[1] / night[2]）。
- 驗收口徑（細輪廓物件）：色數 8–28、同色相鄰率 ≥55%、孤立像素率 ≤5%。相鄰色差/劇變>30 同時列出供參考：草/藤/花/細柄蘑菇因大片透明底+細輪廓，邊緣像素佔比高，adj 天然偏大；石柱/倒木/寬蓋蘑菇等實心件 adj 5.9–8.9、內部劇變 5–10%，與地磚同級。

| 物件 | 類別 | 畫布 | 內容 bbox (x0,y0,x1,y1) | 色數 | 相鄰色差 | 劇變>30 | 同色相鄰率 | 孤立像素率 | 掛點 | 建議用途 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `grass_a` | grass | 128×128 | 42,43,86,122 | 9 | 13.38 | 21.8% | 70% | 3.13% | (64,120) bottom-center (base of tuft) | 地面草叢 |
| `grass_b` | grass | 128×128 | 16,52,112,122 | 10 | 8.22 | 7.7% | 66% | 1.53% | (64,120) bottom-center (mound base) | 地面草叢 |
| `grass_c` | grass | 128×128 | 13,31,116,121 | 9 | 16.83 | 25.8% | 65% | 3.36% | (66,119) bottom-center (fan base) | 地面草叢 |
| `bush_a` | bush | 128×128 | 10,38,118,122 | 14 | 8.98 | 8.7% | 68% | 0.25% | (62,120) bottom-center (stem base) | 中景灌木 |
| `bush_b` | bush | 128×128 | 12,26,116,122 | 14 | 6.77 | 7.2% | 73% | 0.28% | (80,120) bottom-center (stem base) | 中景灌木 |
| `bush_c` | bush | 128×128 | 9,34,119,122 | 15 | 12.96 | 16.2% | 64% | 0.47% | (82,120) bottom-center (stem base) | 中景灌木 |
| `vine_a` | vine | 192×192 | 58,27,133,185 | 12 | 12.35 | 18.7% | 63% | 2.23% | (76,183) top-center (hangs from branch/wall) | 藤蔓（a 垂掛 / b 匍匐 / c 盤卷） |
| `vine_b` | vine | 128×128 | 8,97,120,122 | 13 | 15.55 | 18.9% | 59% | 2.77% | (80,120) bottom-center (ground creeper) | 藤蔓（a 垂掛 / b 匍匐 / c 盤卷） |
| `vine_c` | vine | 192×192 | 61,19,131,186 | 14 | 9.39 | 11.6% | 71% | 1.73% | (80,184) bottom-center (coiled stem base) | 藤蔓（a 垂掛 / b 匍匐 / c 盤卷） |
| `mushroom_a` | mushroom | 128×128 | 14,27,114,122 | 24 | 8.79 | 10.8% | 81% | 0.26% | (78,120) bottom-center (stem foot) | 林下蘑菇 |
| `mushroom_b` | mushroom | 128×128 | 35,12,93,122 | 22 | 11.94 | 13.1% | 71% | 0.30% | (63,120) bottom-center (stem cluster foot) | 林下蘑菇 |
| `mushroom_c` | mushroom | 128×128 | 20,26,107,122 | 20 | 8.86 | 8.9% | 78% | 0.43% | (60,120) bottom-center (stem foot) | 林下蘑菇 |
| `pillar_a` | pillar | 192×192 | 56,18,136,186 | 15 | 6.30 | 7.6% | 82% | 0.05% | (98,184) bottom-center (plinth foot) | 石柱/祭壇 |
| `pillar_b` | pillar | 192×192 | 29,89,163,186 | 23 | 7.43 | 7.9% | 78% | 0.16% | (96,184) bottom-center (altar foot) | 石柱/祭壇 |
| `pillar_c` | pillar | 192×192 | 65,12,127,186 | 19 | 5.85 | 6.2% | 82% | 0.18% | (96,184) bottom-center (monolith foot) | 石柱/祭壇 |
| `log_a` | log | 192×192 | 13,76,179,186 | 20 | 7.07 | 8.1% | 75% | 0.19% | (71,184) bottom-center (log underside) | 倒木障礙 |
| `log_b` | log | 192×192 | 21,71,171,186 | 21 | 10.05 | 8.6% | 67% | 0.25% | (46,184) bottom-center (log underside) | 倒木障礙 |
| `log_c` | log | 192×192 | 25,64,167,186 | 19 | 6.26 | 7.4% | 78% | 0.10% | (86,184) bottom-center (hollow log base) | 倒木障礙 |
| `flower_a` | flower | 128×128 | 30,55,97,122 | 19 | 16.98 | 15.8% | 70% | 1.31% | (68,120) bottom-center (stem foot) | 點綴花卉 |
| `flower_b` | flower | 128×128 | 45,28,82,122 | 19 | 12.08 | 17.2% | 66% | 1.21% | (62,120) bottom-center (stem foot) | 點綴花卉 |
| `flower_c` | flower | 128×128 | 8,51,120,122 | 16 | 10.79 | 14.5% | 68% | 1.30% | (64,120) bottom-center (patch centre) | 點綴花卉 |

### 4.1 pixel-grove 補充 15 件（2026-12-24，CC0 1.0）

上游 <https://github.com/goemon-labs/pixel-grove>（**CC0 1.0**，可商用、免署名）的等角精靈，經 `tools/pixel_grove_props/build_props.py` 離線處理：裁 bbox → 調色（降飽和 0.34–0.52／亮度 0.80–0.86／冷青偏移／近黑統一 `#17212B`）→ `MEDIANCUT` ≤24 色 → 二值 alpha → 貼畫布（128×128 錨點 (64,120)、192×192 錨點 (96,184)，2x 者為最近鄰×2）→ `stone_bridge` 再沿橋軸接長為 **340×206**（錨點 (170,100)）。調色與接線細節見 `design/reference/pixel_grove_props/`、`tools/pixel_grove_props/README.md`、`design/art-asset-register.md`。

**驗收口徑與原 21 件不同**：本批按 **art-bible §3.2.1**（二值 alpha／≤24 色／最外 1 px 安全邊），實測 **14/15 過**；`stone_bridge` 因 340×206 恰為 sprite bbox、四邊無 1 px 留白，由主理人**裁定為書面例外**（不重生；理由：nearest filter＋mipmaps off＋不進 tile atlas，無取樣溢色風險）。

| 物件 | 類別 | 畫布 | 內容 bbox (x0,y0,x1,y1) | 色數 | 相鄰色差 | 劇變>30 | 同色相鄰率 | 孤立像素率 | 掛點 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `barrel` | barrel | 128×128 | 39,59,89,122 | 13 | 19.20 | 26.1% | 58% | 4.58% | (64,120) bottom-center (barrel base) |
| `campfire` | campfire | 128×128 | 33,59,94,122 | 18 | 12.73 | 12.1% | 52% | 9.21% | (64,120) bottom-center (hearth base) |
| `crate` | crate | 128×128 | 35,64,93,122 | 10 | 18.18 | 16.4% | 53% | 4.36% | (64,120) bottom-center (crate base) |
| `glowing_mushroom` | glow_mushroom | 128×128 | 33,66,95,122 | 7 | 19.52 | 23.6% | 65% | 5.46% | (64,120) bottom-center (stem cluster foot) |
| `gravestone` | gravestone | 128×128 | 39,62,89,122 | 6 | 9.37 | 10.9% | 78% | 1.31% | (64,120) bottom-center (headstone foot) |
| `mossy_wall` | wall | 192×192 | 45,63,146,186 | 13 | 9.56 | 12.1% | 74% | 0.00% | (96,184) bottom-center (wall footing) |
| `rock` | rock | 128×128 | 32,72,95,122 | 7 | 10.59 | 9.4% | 73% | 5.44% | (64,120) bottom-center (rock base) |
| `signpost` | signpost | 128×128 | 35,62,92,122 | 11 | 11.79 | 12.5% | 66% | 1.98% | (64,120) bottom-center (post foot) |
| `stone_arch` | arch | 192×192 | 37,45,154,186 | 10 | 6.80 | 9.0% | 87% | 0.00% | (96,184) bottom-center (arch footing) |
| `stone_bridge` | bridge | 340×206 | 0,0,339,205 | 10 | 5.89 | 5.7% | 81% | 0.00% | (170,100) bridge centre (spans creek along +x; not ground contact) |
| `stone_column` | column | 192×192 | 53,57,138,186 | 6 | 4.51 | 5.3% | 83% | 0.00% | (96,184) bottom-center (column plinth) |
| `stonelantern` | lantern | 128×128 | 35,59,93,122 | 11 | 14.68 | 15.2% | 70% | 3.63% | (64,120) bottom-center (lantern base) |
| `stump` | stump | 128×128 | 33,68,95,122 | 8 | 14.68 | 20.6% | 61% | 2.95% | (64,120) bottom-center (stump root flare) |
| `torch` | torch | 128×128 | 44,60,84,122 | 14 | 11.21 | 7.6% | 57% | 7.67% | (64,120) bottom-center (torch foot) |
| `well` | well | 192×192 | 35,47,156,186 | 20 | 9.16 | 12.3% | 80% | 0.00% | (96,184) bottom-center (well kerb) |

指標口徑同 §3.2/§4：相鄰色差＝4 鄰域不透明對 RGB 絕對差均值；劇變＝差 >30 的對佔比；同色相鄰率＝差 0 的對佔比；孤立像素率＝無同色 4 鄰的不透明像素佔比（`manifest.json` 另有 `fill`＝不透明像素/畫布面積、`inner_*`＝剔除輪廓色 `#17212B` 後同組指標）。

### 4.2 注意（2026-12-24：`objects` 由 21 → 36 後的連帶）

- **`scripts/iso_terrain.gd:94` 的 `scatter_decor()` 會消費 `objects` 全表**（隨機挑一條，用 `file`／`anchor` 落位）。它**只在非森林主題分支**被呼叫（`scripts/main_arena.gd:57 _build_flat_decor()`），而 `data/themes/index.json` 目前僅 `modern_forest` enabled → **現時運行零影響**（森林走 `ForestBattlefield`，用自身 `SCATTER_OBJECTS`／`LANDMARK_PROPS`）。**⚠ 啟用任何非森林主題之前**必須先給它加過濾（`cls` 或 `size` 白名單，或另加欄位），否則會把 192×192 遺跡件與 340×206 石橋當一般裝飾隨機落在平場上。
- **`manifest.variants` 不列新 15 件**：仍是原 7 類 × 3（`grass`／`bush`／`vine`／`mushroom`／`pillar`／`log`／`flower`）；補充 15 件各立一類、每類 1 件（`glowing_mushroom` 用獨立類 `glow_mushroom`，不併入 `mushroom`），故不進 `variants`。
- **指標不可跨批直接比較**：補充件 `isolated` 為 0.00%–9.21%，高於原 21 件的 0.05%–3.36%（pixel-grove 原件有較多 1 px 細節亮點）。`tools/verify_map_assets.py` 的 L1 閘門（如 `isolated ≤ 5%`）是 **Doubao 包**的門檻，**不適用於**本批（本批看 §4.1 的 art-bible §3.2.1 口徑）。
- **本 README 為手動補寫**：§0 兩列與 §4.1／§4.2 是 2026-12-24 手改；`build/write_readme.py`（不在倉庫）若被重跑會整篇覆寫、沖掉本節，重跑前先合併。補充 15 件不在 §7 的來源流程（非 Doubao、無 `build/obj3.py`）也不在 §8 的重跑範圍，重跑指令只重建原 21 件。

## 5. 焦點區 `rune_ring.png` / `spawn_marker.png`

| 檔案 | 尺寸 | 色數 | 相鄰色差 | 同色相鄰率 | 孤立像素率 | 非透明佔比 | 說明 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `rune_ring.png` | 256×128 | 26 | 8.70 | 74% | 0.29% | 84.1% | 符文石圈：石板藍外環（符文帶 + 內圈立石）+ 苔蘚綠苔斑 + 舊金符文；中心透空可直接露出水晶基座；外輪廓 night 1 px 受光 / 2 px 背光 |
| `spawn_marker.png` | 128×64 | 10 | 23.84 | 62% | 1.57% | 12.4% | 出生口：等角右下向箭頭（ice 0/2/4 三階色帶 + 1 px night 描邊）+ 8 條 2 px 粗放射地裂（近心 ice[2]/ice[0] → 中段 ice[0]/teal[3] → 遠端 teal[2]/night[2]）+ 5 枚舊金符文（gold 10/8）+ 4 粒石屑 |

- `rune_ring.png` 256×128 = 4×4 地磚菱形範圍，中心對齊 tile(6,5) 中心；疊放偏移 = 中心 − (128, 64)。貼合 2:1 等角（石板環長軸:短軸 ≈ 2:1，立石沿橢圓排布）。石面畫法 = 濕石（slate 冷灰 + 裂隙 + 水漬冷青高光）+ 苔蘚（moss 綠簇）＋冰藍晶苔（ice 0/2 僅少數高光點）。 
- `spawn_marker.png` 128×64 = 2×2 地磚菱形範圍，中心對齊 tile(2,8) 中心；疊放偏移 = 中心 − (64, 32)。單色域 decal（冰藍 + 舊金 + 暗縫），不套 16–28 色地磚口徑，數值見上表。

## 6. 合成圖（疊放驗證）

- `objects_on_tiles.png` / `scale_contact.png`（940×620，1:1）：12×12 地磚場（濕石廣場在 tile(6,5) 周圍、泥土小徑通向右角、落葉/碎石/草叢明暗斑），**原 21 件**物件全部按 manifest 掛點落位、按掛點 y 排序遮擋（**補充 15 件不在本合成圖**，見 §0 註與 §4.1）；`objects_on_tiles@2x.png` 為最近鄰 2× 檢視版。比例參考：草叢約 80–100 px 高、石柱 170–175 px、倒木 140–170 px 寬，對 64×32 地磚（約 2–5 倍磚高）。
- `focus_overlay_composite.png`（960×640，1:1）：同一地形場，`rune_ring` 置中於濕石廣場、`spawn_marker` 置於左前方草地，另疊 6 件小物件（花、灌木、草叢、蘑菇）作比例參照；`focus_overlay_composite@2x.png` 為最近鄰 2× 檢視版。

## 7. 來源、工具與流程

- **地磚 24 格、`rune_ring` 後處理、`spawn_marker`、全部合成圖**：確定性程序化像素繪製（Python 3 + Pillow + NumPy；腳本在 `build/`：`pal3.py` 色票梯、`tiles3.py` 地磚畫法、`render_tiles3.py` 圖集/接縫、`render_focus.py` 焦點層、`render_composites.py` 合成圖、`qa.py` 指標、`render_objects.py` 物件管線）。可重跑復現。
- **物件與符文石圈的 AI 源圖**：工具 `image_gen`（Doubao 圖像生成，model `seedream_5.0_flash`），每變體單張生成（品紅底 #FF00FF 便於鍵控），共 22 張源圖（`build/obj_raw/`，2048×2048，rune 為 2896×1448），再由 `build/obj3.py` 走：品紅鍵控去背 → 面積平均（預乘 alpha，Pillow BOX）降採樣到目標像素尺寸 → 二值 alpha → 最近色調色板量化（按類限定 ramp）→ 去噪/去孤島（min_area）→ 限色數（貪心合併少用色）→ ramp 壓縮（每材質 ≤4 階）→ 嵌入畫布 → 外輪廓（night 1/2 px）+ 2 px 貼地影。
- 生成提示詞母版（每個物件只換【主體】）：

```
高精度手繪像素畫，單一主體置中、完整入鏡、四周留白，純品紅色背景（#FF00FF，便於去背）；
等角 2.5D 遊戲地表物件【主體】；離散色階塊塑形（每材質 3–5 階明確跳階、按形體走向鋪色，無平滑漸層）；
草葉/苔蘚/木紋為 3–8 像素成組同向筆觸簇；選擇性深藍灰 #17212B 細輪廓（受光側細、背光側粗）；
統一左上 315° 冷主光 + 底部環境冷反光；色票：夜幕藍灰 #17212B、石板藍 #34434B、苔蘚綠 #52624E、冷青 #4D8280、
水晶冰藍 #A5D7D8（焦點）、舊金 #B79A60（點綴）；原生 1:1 像素格，無文字/水印/Logo/地面陰影/3D 渲染/平滑打光/抗鋸齒/抖動噪點。
NEGATIVE: 3d render, smooth shading, airbrush, soft gradient, spherical highlight, blur, antialiasing,
dithering noise, photorealistic, vector art, cel-shaded anime, voxel, text, watermark, logo, ground shadow, glow
```

  各類【主體】：grass_a 稀疏細葉草簇 / grass_b 濃密矮圓草丘 / grass_c 寬扇形長草簇；bush_a 低圓頂灌木帶金果 / bush_b 雙瓣不規則灌木 / bush_c 稀疏透枝冷青葉灌木；vine_a 垂掛藤簾三股 / vine_b 匍匐地面藤 / vine_c 盤卷藤蔓螺旋；mushroom_a 寬扁傘蓋+小蘑菇 / mushroom_b 三株細高鈴形 / mushroom_c 傾斜傘蓋帶斑點；pillar_a 斷頂石柱長苔 / pillar_b 方形祭壇石座 / pillar_c 高窄獨石帶冰藍苔帶；log_a 橫臥倒木含年輪 / log_b 斜斷木帶枝杈 / log_c 短粗中空木段；flower_a 三朵冰藍小花 / flower_b 細高舊金花 / flower_c 低矮舊金碎花叢；rune_ring 等角符文石圈（石板環 + 一圈立石 + 舊金符文、中心留空、苔蘚+濕石）。

## 8. 復測方式

```
python -X utf8 build/render_tiles3.py   # 重出 24 格圖集 + seam_check，打印每格指標與 PASS/FAIL
python -X utf8 build/render_objects.py  # 重出 21 件物件 + manifest.json  ⚠ 會把 manifest 覆寫回 21 條（pixel-grove 補充 15 條會丟），見 §4.2
python -X utf8 build/render_focus.py    # 重出 rune_ring.png / spawn_marker.png
python -X utf8 build/render_composites.py  # 重出三張合成圖
python -X utf8 build/write_readme.py    # 用最新實測數據重寫本 README
python -X utf8 build/finalize.py        # 補 manifest 摘要欄位、複製到專案根目錄、全量複檢
```

