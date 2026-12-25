# H2 資料獵手／企業清道夫 — B 連帽清道夫・加厚輪廓修正版（v2）

- 版本：2026-12-25，依 `candidates_rdflow/H0_vs_H2_ABC_ingame_compare.png` 實機對比結論修正
- 選定方向：**B 低調滲透・連帽風衣＋半面冷青罩（清道夫）**，並對齊已鎖方向公約（右手持刃／左肩伴飛無人機）
- 用途：立繪錨點（ImageGen 2K）、128px 原生入庫（PixelLab / retrodiffusion）、RD Flow 64 候選複跑
- 未改動：`assets/`、`scripts/`；本檔只提供提示詞，不覆蓋 v1 `prompt.md`

## 相對 v1 的三處修正

| 實機問題 | v1 寫法 | v2 修正 |
|---|---|---|
| 72px 下輪廓太細、白灰融進棕泥／灰石 | `selective deep blue-grey outlines` | `bold heavy #17212B cel-shaded outlines, 2–3 px around entire silhouette + 1–2 px interior seam lines`；128px 版寫死 `2px solid #17212B outline` |
| 白灰面積太大、實機像一團白塊 | 整件 `off-white and pale grey` 外套 | 白灰只留「上胸／兜帽正面」，**大面積深藏青 `#24333F`＋石板藍 `#34434B` 側片、深內襯與下擺**，並集中 `#9CE8EC` 於領口／面罩／刃口／無人機四個點 |
| 人物只佔 64px 格約 70%，比 H0 矮約 20% | `filling about two-thirds of the frame` | 改為 `filling almost the entire vertical frame`／`solid figure fills 88% of the 128px height with boots aligned to the bottom baseline`（貼地、不留大邊距） |

---

## 一、立繪提示詞（ImageGen 2K / 1:1，可直接複製）

```text
Full-body character design reference sheet for a dark-fantasy isometric 2D tower-defense survival game, one standalone human hero: 'Data Reaper / Corporate Cleaner', a corporate data hunter from the modern corporate district. Agile medium build, long hooded corporate cleaner coat with a deep structured hood and high collar, off-white and pale grey upper coat panels framed by large deep navy #24333F and slate blue #34434B side panels, dark lining and a split lower coat skirt, square slate-blue shoulder pads, dark navy chest strap and a compact grey tool pouch on the left hip. The hood casts a deep shadow over the upper face, with a narrow horizontal cold-cyan half-visor across the eyes and a signal-cyan terminal strip glowing at the throat. One angular silver-grey cybernetic right forearm with thin cyan seam lines, dark navy gloved left hand, dark navy fitted trousers and reinforced short boots. A short flat rectangular data-slice blade with a crisp pale cyan edge held low in the right hand, and one small dark grey diamond-shaped hovering companion drone with a single ice-blue sensor light floating above the left shoulder. Bold heavy dark midnight blue-grey #17212B cel-shaded outlines, 2 to 3 pixels thick around the entire silhouette plus 1 to 2 pixel interior seam lines, high-contrast flat two-tone colour blocks, crisp discrete edges, cool top-left 315-degree key light. Palette of midnight blue-grey #17212B, deep navy #24333F, slate blue #34434B, cool teal #4D8280, ice cyan #A5D7D8 and off-white #D8E2E4, with signal cyan-white #9CE8EC concentrated only on the collar terminal, visor, blade edge and drone sensor, and small muted old-gold #B79A60 details on the belt clasp and shoulder trim. Calm alert neutral standing pose, three-quarter front view facing the viewer, weight slightly forward, full figure from head to boots occupying nearly the entire frame height with small headroom and boots close to the bottom edge, centred. Flat dark slate background, no text, no watermark, no checkerboard, no multiple characters, no UI, no weapons floating separately, no soft glow, no smooth gradients, high detail concept art.
```

---

## 二、128×128 原生精靈造型鎖（PixelLab / retrodiffusion 正式入庫用）

把以下造型鎖接上 `prompts_pixellab.md` 的 8 向視角句或 6 動作句即可；**整段取代 v1 造型鎖**。

```text
128x128 native pixel-art character sprite, full body, low-angle isometric 3/4 camera, dark-fantasy isometric 2D tower-defense survival game hero 'Data Reaper / Corporate Cleaner', a hooded corporate cleaner. Deep structured hood with high collar, narrow horizontal cold-cyan half-visor across the eyes, signal-cyan terminal strip at the throat, long off-white and pale grey hooded coat with large deep navy #24333F and slate blue #34434B side panels, dark lining and split lower skirt, square slate-blue shoulder pads, dark navy chest strap, grey tool pouch on the left hip, angular silver-grey cybernetic right forearm with 1px cyan seam, dark navy gloved left hand, dark navy trousers and reinforced short boots. Short flat rectangular data-slice blade with a discrete pale cyan edge in RIGHT hand; small dark grey diamond hovering drone with one ice-blue sensor above LEFT shoulder. BOLD 2px solid #17212B outline around the entire exterior silhouette plus 1px #17212B interior lines separating major colour blocks, high-contrast flat two-tone shading, cool top-left 315-degree key light, 1-2px grounded shadow, 6-layer readable eyes, crisp discrete pixel clusters, no anti-aliasing, no soft glow, no smooth gradient, true transparent background, max 72 colours, figure fills 88% of the 128px height with boots aligned to the bottom baseline, palette: #17212B #24333F #34434B #4D8280 #A5D7D8 #9CE8EC #B79A60 #D8E2E4.
```

---

## 三、RD Flow 64 加厚輪廓複跑提示詞（120–200 詞，符合 PROMPTING.md）

```text
A lone corporate cleaner stands upright in the centre of the frame, a medium-built figure in a long pale grey and off-white hooded coat with large deep navy side panels, a dark lining and a split lower skirt. The deep hood shadows the upper face, with a narrow cold-cyan visor across the eyes and a bright cyan terminal strip at the throat. Square slate-blue shoulder pads and a dark chest strap frame a compact grey tool pouch on the left hip. One angular silver cybernetic right forearm holds a short flat data blade with a bright ice-blue edge; the other hand is gloved in dark navy. Dark navy trousers and reinforced boots reach the ground. A small dark grey diamond drone hovers above the left shoulder with one pale blue sensor light. Standing steadily with feet apart, the figure fills almost the entire vertical frame from just below the top edge to just above the bottom edge. The background is transparent. A bold thick dark blue-grey outline surrounds the entire silhouette and separates the major coat panels, with high-contrast flat two-tone shading, cool upper-left light, and a limited palette of off-white, pale grey, slate blue, deep navy and cold cyan.
```

本機複跑（可直接貼 `run.bat`）：
```bat
run.bat "<貼入上方第三段全文>" --n 4 --seed 2100 --palette "#17212B,#24333F,#34434B,#52624E,#4D8280,#A5D7D8,#9CE8EC,#B79A60,#A9654E,#8FA3A8,#D8E2E4" --scale 8
```

---

## 入庫 QA 驗收點（對齊 `hero_rig.gd` 實機尺度）

1. 輪廓：128px 原圖下外輪廓 `#17212B` 連續 2px、無斷線；縮到實機 72×81 px 後仍可見深色邊。
2. 對比：白灰 `#D8E2E4` 面積不超過人物可見面積 35%；深藏青／石板藍下半身與側片形成明確深色塊。
3. 佔格：人物頭頂至靴底 ≥ 112/128 px，靴底貼齊 y=124–126 基線；轉 48 表後統一基線 y=518。
4. 其它沿用：≤72 色、真透明、6 層眼睛、1–2px 貼地陰影、8 向禁鏡像、右手刃／左肩無人機。
