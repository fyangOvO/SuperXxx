# 像素美術生成工具與交付流程

本專案已有統一人形 `HeroRig`、方向錨點和分件命名。生成器適合出概念、獨立道具、特效、圖塊或完整精靈表；模型輸出不會自動符合現有骨架。人形角色要正式接入，必須先校正畫布、腳底原點、輪廓和配色，再切成身體/裝備部件或重新整理動畫片格。

## 推薦次序

| 工具 | 最適合用在本專案 | 優點 | 使用前留意 | 建議 |
|---|---|---|---|---|
| [PixelLab](https://www.pixellab.ai/) | 人物多方向/動作、主題敵人、地圖與 tileset | 像素遊戲專用；有參考圖編輯、地圖、物件狀態、動畫和 Aseprite/API 工作流 | 生成是候選稿，仍要鎖色票、腳底樞軸、骨架尺寸並人工清理；檢查當前套餐和素材條款 | **首選試用**：先做一名主線英雄的 4 方向待機/走路測樣，再決定是否付費 |
| [Retro Diffusion](https://retrodiffusion.ai/) | 小尺寸角色、武器/道具圖示、像素特效與 palette 固定 | 官方主打真像素格、透明背景、精靈表；含像素修正/切片；官方頁面表示生成輸出可商用 | 精細角色多方向仍需逐格檢查；付費是點數/套餐，生成前看單次成本 | **首選試用**：補 PixelLab 不好控的小圖、技能圖標和特效 |
| [Aseprite](https://www.aseprite.org/) / LibreSprite | 修像素、排幀、調色板、手動補錨點 | 人工控制最穩；可直接整理圖層、動畫標籤和圖集 | Aseprite 是編輯器，不負責自動生成；匯入後要在遊戲縮放下檢查 | **必備整理站**：所有正式角色/動畫都經它或等價像素編輯器清稿 |
| [Ludo.ai Sprite Generator](https://ludo.ai/tools/sprite-animation) | 由角色稿生成動作、精靈表和 Godot 匯出檔 | 官方有多種動畫模式、像素畫風格、Godot 4 `SpriteFrames`/SpriteSheet 匯出工具 | 對現有 3D 骨架分件不會直接適配；生成資產的權利按當前條款/套餐確認 | **快速動畫試稿**：拿同一角色稿測 idle/walk/attack，挑好動作後人工統一幀位 |
| [SpriteLab](https://www.sprite-lab.com/) | 快速生成 2D 角色、道具、動畫與圖集 | 專為遊戲資產；官方條款列明 Starter、Pro、Studio 方案下生成的輸出可用於商業用途 | 依生成當時的方案條款；不能把輸出原樣當素材包轉售；避免提示既有 IP | **低成本對照**：用同一提示跟 PixelLab/Retro Diffusion 比較再選一個主流程 |
| [SpriteCook](https://www.spritecook.ai/) | 一套生成主題角色、道具、tileset、UI 並接續動畫 | 官方提供統一主題/色板、透明 PNG 與 sprite sheet；官方 FAQ 表示生成內容可商用 | 風格參考/逐格控制要先用小樣確認，AI 對動畫的像素細節仍需清稿 | **PixelLab 替代候選**：拿同一森林敵人包做 A/B，不需兩個平台都長期訂閱 |
| [LlamaGen PixelBox](https://llamagen.ai/lv/game/pixel-box) | 從一張角色圖轉像素動畫與精靈表 | 適合快速把角色概念轉成動作參考 | 檢查各動作輪廓、幀尺寸/授權；先用小樣，不直接接入 `HeroRig` | **動畫備選**：和 Ludo/AutoSprite 比同一張主線英雄稿 |
| [Sprite AI](https://www.sprite-ai.art/) | 單張像素角色/道具和簡單動畫 | 生成速度快、可直接做概念或 prototype | 公開 Gallery 僅可非商用；付費方案自行生成的素材才包含商業授權 | **概念稿/測試**：不使用他人的公開 Gallery 素材上架 |
| [Scenario](https://www.scenario.com/) | 後期大量內容保持同一風格、團隊共用自訓模型 | 風格模型、資產管理、批次生產，較適合有一套自有樣稿後擴大量 | 免費層僅個人/評估使用；付費生成可商用；自訓要擁有上傳訓練圖權利 | **擴量階段再評估**，目前個人 demo 不必先買團隊方案 |
| [Layer](https://layer.ai/) | 大型批次 2D/3D/音效生產與多人審稿 | 面向工作室流程，支援自有風格訓練、生成與資產管理 | 功能面廣但對本 demo 可能過重；逐模型/套餐看授權與輸入資料條款 | **非首發必需**，只有素材批次和協作成為瓶頸時再評估 |
| [AutoSprite](https://www.autosprite.io/) | 將單張角色稿轉成動畫序列作預覽 | 可輸出多方向 PNG sprite sheet 與 JSON，能快速預覽動作 | 生成連續性、像素穩定度和幀錨點需要仔細人工檢查；不要直接當正式骨架動畫 | **實驗用途**：作動作參考或低風險小怪原型 |
| [MagicPixel 粒子特效](https://magicpixel.art/particles) | 補技能、武器、命中、掉落與水晶特效 | 有現成像素特效與可調色盤，和目前 `Fx` 逐格動畫接口相配 | 它是特效素材庫，不是角色生成器；正式匯出前確認帳戶/素材授權並記錄到素材表 | **搭配使用**：先補 Slash、Hit、Element impact、Shatter、Gem burst，不用它生成角色骨架 |

Sprite AI 可用來快速試單張圖，但公開 Gallery 授權只允許非商用；商用遊戲應使用付費方案自行生成的素材，不能直接把別人的 Gallery 圖拿去發行。

截圖把 PixelBox、SpriteGen、SpriteCook 並列，但它們是不同服務；「SpriteGen」名稱也對應多個站點/產品。[SpriteGen.io](https://spritegen.io/) 主打可編輯像素網格，[SpriteGen.ai](https://spritegen.ai/) 主打動畫精靈表。兩者可作補充測試候選，先完成 PixelLab/Retro Diffusion 樣稿比較再排入。

## 本專案的實際工作流

1. **先凍結美術錨點**：角色高度、輪廓寬度、色票、腳底座標、鏡頭和像素密度都以現有 [素材表](art-asset-register.md) 為準；先完成主線英雄樣板和一個敵人樣板。
2. **小樣對比再付費**：對同一個角色和同一提示，生成 idle/walk/attack 三種動作；放進遊戲實際鏡頭尺寸，對比輪廓、幀間一致性、透明邊、比例和匯出格式。每種工具先取 1 個樣本，不先批量出完整主題。
3. **鎖定單一主流程**：PixelLab 負責角色/場景成套生成，Retro Diffusion 負責小道具/VFX 和修正；Aseprite 負責清稿、排幀和 palette。若 Ludo/AutoSprite 動畫品質勝出，僅將其作動畫來源，仍走同一清稿/命名規格。
4. **把角色稿轉成骨架素材**：生成全身圖作正側背參考；正式人形拆成 `body_*`、`gear_*`、`weapon_*`，對齊 `HeroRig.ANCHORS`。未能拆乾淨的全身動畫只用於獨立 Sprite3D 生物，不混用人形裝備覆蓋系統。
5. **特效與環境分開驗收**：技能/VFX 單獨匯出透明逐格 PNG；地圖 tileset 用 tile 尺寸與無縫檢查；兩者都不可依賴生成圖內烘焙文字/傷害數字。
6. **匯入引擎並記錄來源**：依 Godot nearest filtering 和整數縮放設定；記下生成工具、方案、生成日期、提示詞、原始圖、修稿圖、授權證明、輸出尺寸、幀數/FPS 和遊戲截圖。

## 生成提示詞母版

每次用以下欄位組提示，角色、怪物和物件要沿用同一份風格描述：

```text
俯視角 HD-2D 像素遊戲角色；真像素格，不要柔焦或抗鋸齒；
角色高度 48 px，四方向視圖，透明背景，腳底中心對齊同一基線；
限制色盤：深靛藍描邊、暖米色皮膚、暗紅布料、青綠水晶高光；
輪廓清楚，低細節，適合在戰鬥中縮至 32 px 顯示；
角色設計：[填外觀]；方向：[N/S/E/W]；動作：[idle/walk/attack/hurt/dead]；
每個影格人物尺寸與樞軸固定，不加文字、陰影背景、格線或多餘配件。
```

對森林、街道、公司等主題只換該主題的 palette 和道具/建築詞，不改基礎比例、描邊與角色像素密度。生成影格不符合骨架/腳底基線時，回到原始圖人工修，不用不同縮放把不一致遮掉。

## 選工具的快速決策

- 先出能玩的角色與敵群樣稿：PixelLab + Aseprite/LibreSprite。
- 需要真正像素格、特效、小圖標與色板修正：Retro Diffusion。
- 主要卡在動畫序列：並測 Ludo.ai 和 AutoSprite，但驗收不通過就當參考稿。
- 需要一次批次補多個主題且風格已穩定：再評估 Scenario 或 Layer。
- 任何商業發行前，逐件確認生成素材的方案、當時服務條款、第三方輸入圖權利和商店平台的 AI 內容揭露要求；工具允許商用不代表可以生成他人角色、商標或直接重售素材。

## 官方功能/條款來源

- [PixelLab](https://www.pixellab.ai/) / [PixelLab 文件](https://www.pixellab.ai/docs)
- [PixelLab 4/8 方向角色與動畫流程](https://www.pixellab.ai/docs/ways-to-use-pixellab)
- [Retro Diffusion](https://retrodiffusion.ai/) / [Aseprite 工作流程](https://retrodiffusion.ai/aseprite-ai-plugin)
- [Ludo.ai 遊戲資產文件](https://ludo.ai/docs/game-asset-generation)
- [SpriteLab 服務條款](https://www.sprite-lab.com/terms)
- [SpriteCook](https://www.spritecook.ai/) / [SpriteCook 文件](https://www.spritecook.ai/docs)
- [LlamaGen PixelBox](https://llamagen.ai/lv/game/pixel-box)
- [SpriteGen.io](https://spritegen.io/) / [SpriteGen.ai](https://spritegen.ai/)
- [Sprite AI Gallery 授權](https://www.sprite-ai.art/license)
- [Scenario FAQ / 商用與訓練圖權利](https://help.scenario.com/articles/1129045411-frequently-asked-questions-faq)
- [Layer](https://layer.ai/)
- [AutoSprite 文件](https://www.autosprite.io/docs/introduction)
