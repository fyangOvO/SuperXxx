# H2 資料獵手／企業清道夫（Data Reaper）— 概念設定／立繪提示詞

- 版本：1.2 現代·公司（`modern_corp` / `h2_corp_data_reaper`）
- 工具：ImageGen（Hy Image 3.5，2K，1:1），2026-12-25
- 用途：造型錨點／立繪母版，**不進 `assets/sprites/`**；後續轉譯為 128×128、8 向全原畫高精度像素畫
- 對齊：`design/theme-hero-asset-plan.md` §三 H2、`design/art-direction.md` 色票、`design/heroes/modern_street/block_patrol/prompt.md`（H1 同系列語法）

## 提示詞（原文）

```text
Full-body character design reference sheet for a dark-fantasy isometric 2D tower-defense survival game, one standalone human hero: 'Data Reaper / Corporate Cleaner', a corporate data hunter from the modern corporate district. Slim and agile build, off-white and pale grey tailored corporate exosuit jacket with dark navy seam lines and a compact slate-blue chest harness, a narrow glowing signal-cyan terminal band around the collar, a thin cold-cyan half-visor over the eyes, short sharp dark hair, one angular silver cybernetic right forearm with thin cyan seam lines, dark navy fitted trousers and reinforced short boots. A short flat rectangular data-slice blade with a discrete pale cyan edge held low in the right hand, and one small dark grey diamond-shaped hovering companion drone with a single ice-blue sensor light floating above the left shoulder. Calm, alert neutral standing pose, three-quarter front view facing the viewer, weight slightly forward, clear readable silhouette, crisp discrete color blocks, cool top-left 315-degree key light, selective deep blue-grey outlines, palette of midnight blue-grey #17212B, slate blue #34434B, cool teal #4D8280, ice cyan #A5D7D8 with signal cyan-white #9CE8EC accents on the collar terminal, blade edge and drone sensor, small muted old-gold #B79A60 detail on the belt clasp. Flat dark slate background, no text, no watermark, no checkerboard, no multiple characters, no UI, no weapons floating separately, no soft glow, no smooth gradients, high detail concept art, centered full figure with headroom and footroom.
```

## 造型鎖（與 H1 同系列）

- 單人全身、3/4 正面中立站姿；斜側剪影由「單側義臂＋短資料刃＋左肩伴飛無人機」造成不對稱
- 辨識色：訊號冷青白 `#9CE8EC`（領口終端、刃口、無人機感測器局部點綴）
- 全域色票：夜幕藍灰 `#17212B`、石板藍 `#34434B`、冷青 `#4D8280`、水晶冰藍 `#A5D7D8`、舊金 `#B79A60`
- 轉譯約束：發光處改為**離散像素色帶**，禁柔光／平滑漸層；8 向 128px 全原畫禁鏡像；眼睛補 6 層；貼地陰影 1–2px

## 方向候選（本機 RD Flow 64）

- 腳本：`run_candidates.py`（`--n 4`、`--scale 8`、鎖定 11 色專案色票）
- 三方向：A 標準企業外骨骼／B 低調連帽清道夫／C 重武裝保全機甲；成果見 `candidates_rdflow/H2_directions_overview.png`
