# 高精度像素美術工具與交付流程

> **【部分口徑已更新 — 2026-12-24】** 現行美術基準以 `docs/studio/02-art-bible-v2.md`（美术圣经 v2.1）為唯一權威。本檔的工具選型與清稿流程仍有效，**但下方「先做小樣」清單已過時**：舊寫「主線英雄 **3 方向** idle/walk、森林敵人 1 種、**32×32** 地面 tile、小型近戰 Slash、**64×64 裝備圖示**」→ 現行應為 **英雄 8 向 × 2 動作（idle/walk，48 表中的 16 張）**、森林敵人 1 種、**64×32 等角地磚**、核心 VFX `slash`、UI 圖示 1 枚（規格見 v2 §3.1、§2.5）。另：**`HeroRig` 分件僅作缺表回落**，不再作為小樣驗收項；「8 槽 gear 裝備圖示」已退役。

正式美術規範見 [統一美術方向](art-direction.md)，素材狀態見 [美術素材總表](art-asset-register.md)。工具只負責生成候選素材；像素密度、色票、錨點、逐格一致性和授權仍須人工驗收。

## 工具建議

| 工具 | 適合本專案的工作 | 建議定位 |
|---|---|---|
| [Aseprite](https://www.aseprite.org/) / LibreSprite | 修像素簇、排動畫影格、色板、圖集切分和錨點 | **正式素材清稿站**；像素成品都應經過此類編輯器檢查 |
| [PixelLab](https://www.pixellab.ai/) | 角色多方向/動作、敵人、場景和 tileset 概念 | **第一候選生成器**；先用同一角色測方向與動畫穩定度 |
| [Retro Diffusion](https://retrodiffusion.ai/) | 小角色、武器/裝備圖示、像素特效、palette 草稿 | **小型素材候選**；輸出逐項人工清稿 |
| [MagicPixel 粒子特效](https://magicpixel.art/particles) | Slash、Hit、Wind、Shatter、Gem burst 等戰鬥特效 | **特效來源候選**；先確認匯出、授權、像素密度並接入現有 `Fx` |
| [Anormal VFX Pix](https://github.com/AlanUncommon/anormal-vfx-pix) | 曲線/時間軸設計的大招、複合技能，以及 PNG 精靈表/WAV 輸出 | **技能特效製作工作台**；匯出圖像經 `data/vfx/manifest.json` 接入，工作台本身不作 Godot 執行時依賴 |
| [SpriteLab](https://www.sprite-lab.com/) / [SpriteCook](https://www.spritecook.ai/) | 同主題角色、道具、動畫/圖集候選稿 | **A/B 比較候選**；用一個森林小怪包與 PixelLab 比較一致性 |
| [Ludo.ai Sprite Generator](https://ludo.ai/tools/sprite-animation) / [AutoSprite](https://www.autosprite.io/) | 單張角色轉動作序列、快速預覽 | **動畫參考工具**；檢查幀間像素爬動、腳底和樞軸 |
| [LlamaGen PixelBox](https://llamagen.ai/lv/game/pixel-box)、[SpriteGen.io](https://spritegen.io/)、[SpriteGen.ai](https://spritegen.ai/) | 像素角色、動畫和圖集候選 | **備選比較**；產品名稱相近但服務不同，先確認匯出格式 |
| [Scenario](https://www.scenario.com/) / [Layer](https://layer.ai/) | 風格樣板成熟後大量生產、多人協作和審稿 | **後期候選**；資產量成為瓶頸前不需先買團隊流程 |
| [Sprite AI](https://www.sprite-ai.art/) | 單張角色/道具構圖和概念 | **概念參考**；使用前確認素材來源與方案授權 |

推薦的最小組合是 **PixelLab（角色/場景候選）＋ Aseprite（像素清稿/動畫/圖集）＋ MagicPixel（戰鬥 VFX 候選）**。Retro Diffusion 作小型圖示、裝備和替代產出；不要同時把所有生成服務當正式主流程。

## 先做小樣再決定工具

使用同一份提示和規格，先產出：~~主線英雄 3 方向 idle/walk、森林敵人 1 種、32×32 地面 tile、小型近戰 Slash、64×64 裝備圖示~~ **【已更新 2026-12-24】** → **英雄 8 向 × 2 動作（idle/walk = 16 張）**、森林敵人 1 種、**64×32 等角地磚**（32×32 是已廢止口徑）、小型近戰 `slash`、UI 圖示 1 枚（v2 §3.1 風格板 13 項为此的正式版本）。把結果按遊戲實際縮放放在一張對照圖上，檢查：

- 像素簇邊緣清楚、沒有平滑抗鋸齒或尺寸混雜。
- 同一角色跨方向/動作保持服裝、武器、比例、色板和腳底基線。
- 角色、地面、圖示、特效的像素密度相同；整數縮放不模糊。
- 背景透明乾淨**（alpha 必須二值，半透明像素 = 0）**，動畫圖集格數/尺寸固定~~，分件能對齊 `HeroRig.ANCHORS`~~（分件僅缺表回落，不再作為小樣驗收項）。
- 檔案能匯出為可編輯源檔和 Godot 可讀格式；授權允許本專案預定用途。

通過小樣後只鎖一種主生成流程和一種清稿工具；失敗的輸出只留作靈感，不直接放進遊戲。每次商業或公開發佈前，都重新核對服務方案、第三方參考圖權利和當下的素材授權。

## 專案交付流程

1. 先依 [統一美術方向](art-direction.md) 鎖定色票、像素密度、輪廓和鏡頭；不在生成提示內為不同素材各造一套畫風。
2. 角色先出全身概念稿和方向/動作測試；確認比例後拆成 `body_*`、`gear_*`、`weapon_*`，對齊 `HeroRig.ANCHORS`。完整精靈角色可用於不需換裝的獨立生物。
3. VFX 以透明逐格 PNG 交付；每項記錄格寬高、列數、幀數、FPS、播放方式和世界尺寸。地圖交 tileset、物件表和地面網格尺寸。
4. 在 Aseprite 或等價工具逐格清理像素簇、輪廓、色階、空隙和錨點；不要用模糊縮放修整不同尺寸輸出。
5. Godot 匯入採 nearest filtering，按整數倍率查看不同遊戲縮放；同時確認碰撞、攻擊判定和世界尺寸不依賴貼圖透明邊界。
6. 記錄工具/作者、方案、生成日期、提示詞、參考圖權利、原始稿、修稿稿、輸出規格、動畫資訊、授權證明與遊戲內截圖。

## 生成提示詞母版

```text
高精度像素遊戲美術，等角斜角 2.5D 奇幻戰場，角色 8 向；清晰像素簇與階梯邊緣，非平滑手繪縮圖；
深藍灰、冷青綠、苔蘚綠為主，舊金和水晶冰藍作局部焦點；左上冷色主光，以有限色階表現材質；
遵循專案統一像素密度、輪廓、鏡頭和色票；在實際遊戲尺寸下仍清楚；
主體：[英雄/守軍/小怪/Boss/裝備/技能/水晶/兵營/場景/UI]；主題：[填入]；方向/動作：[填入]；
透明背景或指定像素場景；畫布和樞軸固定；不加文字、水印、Logo、抗鋸齒、柔焦或向量漸層。
```

> ⚠ **防復發（全素材）**：每次出提示詞前先讀 [art-gen-defect-ledger.md](art-gen-defect-ledger.md)，並把 [art-prompt-guardrails.md](art-prompt-guardrails.md) 的通用護欄/反向詞/分類禁止整段貼上；避免重踩假透明、噪點、小圖放大、4 幀同姿、白方塊眼、翻轉補向等坑。

## 相關工具與授權來源

- [PixelLab](https://www.pixellab.ai/) / [文件](https://www.pixellab.ai/docs)
- [Retro Diffusion](https://retrodiffusion.ai/) / [Aseprite](https://www.aseprite.org/)
- [MagicPixel 粒子特效](https://magicpixel.art/particles) / [精靈表匯出](https://magicpixel.art/sprite-sheet-generator) / [服務條款](https://magicpixel.art/tos)
- [Anormal VFX Pix](https://github.com/AlanUncommon/anormal-vfx-pix)：MIT；第三方程式和素材依其 `NOTICE.md` 分別確認。
- [Ludo.ai](https://ludo.ai/docs/game-asset-generation)、[SpriteLab](https://www.sprite-lab.com/terms)、[SpriteCook](https://www.spritecook.ai/docs)
- [Scenario 常見問題](https://help.scenario.com/articles/1129045411-frequently-asked-questions-faq)、[Layer](https://layer.ai/)
