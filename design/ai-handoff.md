# AI 接手文件

最後整理：2026-12-16。下一位 AI 請先讀本文件，再讀下方連結的設計文件，直接從「下一步」繼續，不要重問已確認的美術選擇。

## 專案位置與 Git

- 工作目錄：`D:\超級混亂`
- 專案：Crystal Survivors，Godot 4.7.2 / GDScript。
- 遠端：`https://github.com/fyangOvO/SuperXxx.git`
- 目前分支：`main`。本地已有提交，工作區在交接時應保持乾淨；最新相關提交：
  - `3cb788f docs: align VFX art direction with iso8 target`
  - `4ba4d27 feat: add manifest-driven pixel VFX integration`
  - `a667077 docs: standardize high-detail pixel art direction`
  - `69cb192 Move forest waves into theme campaign data`
  - `3e2db99 Add barracks gameplay and theme production roadmap`
- 使用者先前要求提交 Git，但目前這些變更只記錄為本地 commit；沒有明確要求時不要推送遠端。

## 產品目標與現況

目標是「英雄割草生存 × 水晶守衛塔防 × 局外肉鴿成長」的可玩 Godot demo。現有玩法包含英雄移動/攻擊、中心水晶、自動箭塔、敵人波次、升級選卡、裝備、事件和局外水晶樹/兵營成長。森林戰役資料已有 4 局 × 12 波的 JSON；目前只開放森林主題，其他主題尚屬規劃。

開啟方式和操作以根目錄 [README.md](../README.md) 為準。`design/dev-plan.md` 記錄 demo 狀態與未驗收項目。先前只做過 headless 載入檢查，不等於桌面視覺/完整戰役驗收；本交接回合沒有執行遊戲測試。

## 使用者已確認的決策

1. **畫風**：先採高精度像素畫，不採用手繪插畫方向。
2. **鏡頭/角色方向**：等角斜角 2.5D，角色 8 向。
3. **英雄規格**：128×128 英雄級精細度，沿用專案現有主線女劍士作母版。
4. **角色交付範圍**：目標是完整 8 向走路；美術技能要求先通過 `ref1` 與 SE 方向 Pilot 審查，再批次產生其他方向。
5. 使用者最初提供的暗色地圖圖像只作冷暗奇幻氣氛、藍綠水域、環形焦點和晶體光點參考，不用其手繪材質。
6. 人形仍保留共用 `HeroRig`、身體/裝備分件和錨點。高精度整角色 sprite sheet 是造型與動作參考，不能未經確認就取代共用換裝骨架。
7. 各主題共用遊戲系統與像素語言，主題以水晶、兵營、敵人、技能、裝備、色票和限定英雄做差異；依版本逐主題交付。

## 最近完成的工作

### 統一美術規範

- 新增 [art-direction.md](art-direction.md)：高精度像素簇、色票、描邊、光源、等角鏡頭、8 向角色、主題色彩變奏及各類素材驗收規則。
- 更新 [art-asset-register.md](art-asset-register.md)：將英雄目標改為 5 個原畫方向 `S/SE/E/NE/N`，其餘方向鏡像或特製；明列現有 rig 只有 `S/N/E`，缺 `NE/SE`。
- 更新 [pixel-art-tooling.md](pixel-art-tooling.md)：PixelLab/Aseprite/Retro Diffusion/MagicPixel 等作為候選工具，正式素材仍須遵守同一規格。
- 更新 [theme-roadmap.md](theme-roadmap.md) 和 [dev-plan.md](dev-plan.md)：所有主題使用相同等角高精度像素風格，先做森林垂直切片再擴充。

### Anormal VFX Pix 與 Godot 接線

- 使用者提供 [Anormal VFX Pix](https://github.com/AlanUncommon/anormal-vfx-pix)，這是像素 VFX 製作工作台，適合技能、武器、命中、元素和多階段大招。
- 建議只把它當離線/本機製作工具：先匯出透明 PNG sprite sheet 和可選 WAV；不要把整套 React/Electron 工作台當 Godot 執行時依賴。若未來移植 SDK 程式碼，要查其 MIT 條款及第三方 `NOTICE.md`。
- 更新 [scripts/fx.gd](../scripts/fx.gd)：`Fx._ready()` 讀 `res://data/vfx/manifest.json`，將等格 PNG 註冊為 `AnimatedSprite3D`；缺檔、關閉或格式錯誤時保留原 shader/CPU 特效 fallback。
- 新增 [manifest.json](../data/vfx/manifest.json)，目前 `effects` 是空表；實際 PNG/WAV 尚未匯入。
- manifest 每項包含 `enabled`、`path`、`frame_size`、`frame_count`、`fps`、`pixel_size`、`loop`。目前播放器只支援**等格、緊密無間距、逐列排列**的圖集；Anormal 若匯出有裁邊/間距/自訂不規則 atlas，要先整理成緊密網格或擴充 loader。
- 碰撞與命中由 Godot 戰鬥程式決定；曲線/時間軸適合設計效果節奏，不能把命中判定烘焙在特效內。WAV 應由 `Sfx` 獨立播放。
- 第一個建議大招樣例：「蓄力聚劍 → 劍陣收束 → 巨劍斬落」，其後做元素 palette 變體。一般 Slash/Hit 可優先補。
- 詳細入口與對照看 [vfx-integration.md](vfx-integration.md)。

## 角色 Pilot 現況與下一步

本工作階段沒有 Nano Banana 3 圖像生成接口，因此未生成任何新圖。已準備本地工作目錄和手動 relay prompt：[PILOT.md](../pixel_chars/hero_swordswoman_hq_iso8/PILOT.md)。來源角色圖為 `pixel_chars/hero_swordswoman/upload/1_character.jpg`。

按該流程執行：

1. 用 NB3 從來源角色圖先生成 1:1、1K 的 `ref1.png`，輸出到 `pixel_chars/hero_swordswoman_hq_iso8/raw/ref1.png`。請使用者先確認剪影、服裝、武器和色票。
2. 確認 `ref1` 後，用 `heroic_128/iso8` 的 SE mannequin 卡，做 `walk_SE_h0` 前 4 幀；先檢查格位、腳底、像素簇和角色一致性，再讓使用者確認。
3. h0 確認後用 `walk_SE_h1` 延續後 4 幀，檢查完整 8 幀循環。
4. Pilot 通過後，再生產其他原畫方向 `S/E/NE/N`，最後由 `E/NE/SE` 鏡像得 `W/NW/SW`；若鏡像造成持劍手、徽記、披風或光源錯誤，該方向需單獨修畫。
5. 將完整角色稿作為動畫/造型參考，拆回 `HeroRig` 身體分件及裝備層；不要將整張 sprite sheet 直接塞進骨架部件。

## 主要技術缺口

- `scripts/hero_rig.gd` 的 `ANCHORS` 目前只有 `S/N/E`；`set_direction()` 缺少方向時會回退到 `S`。需要補 `SE/NE` 錨點、換裝路徑、方向翻轉規則和方向一致的動畫/武器掛點。
- 玩家面向邏輯目前要核對並改為 8 向 quantization；需跟等角地圖座標、WASD 走位、滑鼠瞄準與斜向攻擊方向一致。
- 目前 Demo 的 3D 地形、Kenney/程式佔位素材仍未統一為高精度像素；`art-asset-register.md` 中標示的 P0/P1 替換工作仍待做。
- 新主題 manifest/選擇 UI、水晶/兵營主題場景、主題技能/裝備池仍未全部資料化，依 [theme-roadmap.md](theme-roadmap.md) 分版本擴展。

## 建議接手順序

1. 先讀本文件、[art-direction.md](art-direction.md)、[PILOT.md](../pixel_chars/hero_swordswoman_hq_iso8/PILOT.md) 和 [vfx-integration.md](vfx-integration.md)。不要重問 8 向、128×128、主線女劍士這些已確認選擇。
2. 等使用者提供 `ref1.png` 後先評審；Pilot 未確認前不要批次生成其餘方向。
3. 完成 SE 走路 Pilot 的 h0/h1 驗收，再擴方向並同步整理 `HeroRig` 8 向錨點/裝備掛點。
4. 同時可依 Anormal VFX Pix 先製作 Slash/Hit 或三階段大招，輸出圖放 `assets/fx/`，在 `data/vfx/manifest.json` 登記；音效放 `assets/audio/` 並走 `Sfx`。
5. 以森林作第一張完整一致性風格板，再換英雄/守軍/敵人/Boss/水晶/兵營/箭塔/地圖/技能與 UI。每個素材先標記佔位/待製作/驗收，不要宣稱尚未完成的美術已統一。
6. 做了程式修改後依使用者要求提交 Git；除非使用者明確要求，不推送 GitHub。提交前記錄實際做過的驗收，不要把未跑的測試寫成通過。
