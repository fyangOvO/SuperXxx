# 水晶倖存者｜主題像素 UI 規格

## 1. 現況與設計取捨

- 改造前（歷史背景）專案只有美術素材與**程式繪製的扁平 StyleBoxFlat HUD**（`hud.gd`、`card_panel.gd` 等 9 支腳本各自 `_style()`），沒有九宮格貼圖、沒有封面/主選單、沒有對話與轉場；本輪已補齊。
- 本輪**不直接引入外部 UI 插件或素材包**：目前環境無法連外網核對 GitHub  repos 的實際授權與 Godot 版本，而用户已明確要求「其餘項目的素材、字型和程式授權需逐項核對後再商用」。因此改用**本專案原創繪製的像素 UI 素材 + 自寫 GDScript 系統**，等價達成用戶列出的畫面與互動，且無第三方授權風險。
- 生成工具：`tools/gen_pixel_ui.py`（可重跑，固定種子，純整數像素、alpha 二值、無抗鋸齒）；素材與九宮格邊距清冊：`assets/ui/manifest.json`。

## 2. 參考專案研究與授權備註

| 用途 | 參考專案 | 可借鑑的結構 | 本輪做法 / 授權狀態 |
|---|---|---|---|
| 奇幻像素 UI | Pixel UI Fantasy | 九宮格面板、按鈕、血條的層級與角花 | **自繪等價套件**（`assets/ui/`）；未引入原專案素材，無授權疑慮 |
| 像素主選單／標題畫面 | Godot Pixel Art Template | 主視覺＋左側垂直選單、子面板入口 | **自寫 `cover_screen.gd`**，複用本專案森林背景、英雄、水晶貼圖 |
| 劇情對話／角色立繪 | Godot Dialogue Manager | 資料驅動對話、逐字顯示、選項分支 | **自寫 `story_dialogue.gd` + `data/ui/dialogue.json`**；避開 Godot 版本對應問題（用戶提及 MIT，但未連網核對版本，故不直接安裝） |
| 場景切換／過場轉場 | EasyTransition | 集中式轉場入口、淡入淡出 | **自寫 `ui_transition.gd`**（CanvasLayer＋像素塊溶解／擦拭／淡入淡出） |
| 像素溶解／擦拭轉場 | Fancy Fades | 像素階梯溶解、方向性擦拭 | 同上 Shader 實作；無外部程式碼與字型 |

> 若日後要改用上述插件，須先逐項核對素材／字型／程式授權與 Godot 4.7 相容性，再替換對應模組；本輪介面已隔離，可直接抽換。

## 3. 共用色票（承接 `design/art-direction.md`）

| 角色 | 色值 | 用途 |
|---|---|---|
| 夜幕深藍灰 | `#17212B` | 面板主體、HUD 底板 |
| 石板藍 | `#25333E` / `#34434B` | 面板邊框、按鈕常态 |
| 冷青綠 | `#4D8280` / `#72B2AC` | 內框描邊、水晶光暈、按鈕懸停 |
| 水晶冰藍 | `#A5D7D8` / `#D6F0F0` | 焦點高光、水晶血條、徽記 |
| 舊金 | `#B79A60` / `#E0C68A` | 角花、按鈕端帽、標題、分割線 |
| 警示／Boss | `#C86A54` / `#7E6098` | 英雄血條、Boss 血條 |
| 文字 | `#E4ECEF` | 內文（字型沿用 OFL 授權的 `NotoSansTC-Variable.ttf`） |

像素原則：所有 UI 紋理 1 texel = 2 或 4 螢幕 px（生成端以 nearest 整數倍率烘焙進 PNG），與英雄／水晶／地圖／特效 4px 像素簇同級；alpha 二值、無漸層糊邊。

### 風格修正（用戶 2026-12-22 → 2026-12-23 定稿）
- 初版為連續邊框＋大直線（太嚴肅）；第二版改為凌亂像素簇，但實機被評「毛毛太多、對話框底色不好看、血條像虛線」。
- **現行定稿：高精度像素（high-precision-pixel）**：每像素刻意排布，1px 深藍黑描邊＋雙層階梯斜角＋對稱舊金角花＋對稱中心晶鑽；對話框／面板／按鈕主體為乾淨深石板純色，可拉伸區無隨機碎屑，杜絕「毛毛」與拉絲。角花只落在九宮格 margin 內，Godot 端 `AXIS_STRETCH_MODE_STRETCH`。
- **血條重繪**：`bar_frame.png` 為實心深槽＋舊金端帽；`bar_fill_*.png` 為無縫可平鋪分段填充（頂部高光、底色、底部暗部、每 8px 分隔），`AXIS_STRETCH_MODE_TILE`；HUD 水晶／英雄血條高度 24px、經驗 14px。
- **踩坑**：`AXIS_STRETCH_MODE_TILE` 用於 panel 會平鋪角花；`KEEP` 在 Godot 4.7 不存在（只有 STRETCH / TILE / TILE_FIT）。

## 4. 素材與九宮格規格（2026-12-23 重繪後）

| 檔案 | 原始尺寸 | margin | 顯示倍率 | 用途 |
|---|---|---|---|---|
| `panel.png` | 64×64 | 14,14,14,14 | 2 | 通用面板／HUD 卡片／暫停 |
| `panel_inset.png` | 64×64 | 12,12,12,12 | 2 | 內嵌欄位、裝備格 |
| `btn_normal/hover/pressed/disabled.png` | 72×28 | 10,8,10,8 | 2 | 所有 Button 四態 |
| `bar_frame.png` | 40×16 | 6,4,6,4 | 2 | 水晶／英雄／Boss／經驗血條外框 |
| `bar_fill_crystal/hp/xp/boss/shield.png` | 32×8 | 4,2,4,2 | 2 | 無縫分段填充 |
| `card_frame.png` | 112×144 | 16,16,16,16 | 2 | 選卡／通關獎勵卡片 |
| `dialogue.png` | 144×64 | 16,12,16,12 | 2 | 劇情對話框 |
| `divider.png` | 64×12 | 14,2,14,2 | 2 | 標題下分割線 |
| `icon_play/hero/equip/tree/settings.png` | 24×24 | — | 3 | 主選單圖示 |
| `emblem_crystal.png` | 44×44 | — | 3 | 標題／水晶徽記 |
| `cover_bg.png` | 400×225 | — | 4 | 對話時切換的乾净像素夜森林底（1600×900） |

## 5. 畫面配置

| 畫面 | 實作 | 內容 |
|---|---|---|
| 遊戲封面＋主選單 | `scripts/cover_screen.gd`、`scenes/cover.tscn` | 全屏 16:9 森林主視覺（`assets/ui/cover_key_visual.jpg`，精緻插畫、線性濾波）＋左側五段壓暗＋左上點陣標題＋左下高精度像素浮動按鈕列；**對話時自動切到 `cover_bg.png` 並隱藏選單**，避免封面英雄與對話立繪人物重複；降級順序：右側全身立繪 `hero_promo.jpg` → 像素英雄＋發光水晶 |
| 關卡開場 | `scripts/ui_cinematic.gd`（由 `main.gd` 觸發） | 像素溶解進場＋地圖淡入＋右側**透明摳圖人物** `hero_promo_cutout.png` 淡入（直接疊在像素戰場上，無矩形背景）＋章節名稱／幕次字幕＋鏡頭推進 |
| Boss 登場 | `ui_cinematic.play_boss_intro()` | 全屏 16:9 Boss 插畫（`assets/ui/boss_intro_visual.jpg`）淡入 0.92＋Boss 名與警告字幕＋鏡頭震動（使用既有 `CameraRig`），不中斷戰鬥邏輯 |
| 通關 | `ui_cinematic.play_victory()` | 戰績面板（波次／水晶完好／精華）＋獎勵卡片（舊金框）＋透明摳圖英雄背板，沿用 `RunSummaryPanel`／`CardPanel` 主題 |
| 劇情對話 | `scripts/story_dialogue.gd`、`data/ui/dialogue.json` | 英雄對話、逐字打字、選項分支、右側**透明摳圖半身人物** `hero_portrait_cutout.png`（832×1248）；乾淨高精度像素對話框；首次開局可播放序幕，也可由封面「劇情」重看 |

## 6. 字體分層（2026-12-22 新增）

| 層級 | 首選字體 | 降級字體 | 套用位置 |
|---|---|---|---|
| HUD | Fusion Pixel 12px proportional（OFL） | Noto Sans TC | 水晶／波次／技能／提示，`UiTheme.font("hud")` |
| UI | Ark Pixel 12px proportional（OFL） | Noto Sans TC | 選單、數值、裝備、水晶樹、按鈕，`UiTheme.font("ui")` |
| 內文 | Noto Sans TC / CJK（OFL） | 同左 | 長篇劇情、設定、自動換行段落，`UiTheme.font("body")` |
| 標題 | 專屬 12px 點陣字樣 | Noto Serif TC（OFL） | 封面「水晶倖存者」、章節開場、Boss 登場、通關標題 |

- 正式字體可由 `python tools/fetch_fonts.py` 從 TakWolf 的 GitHub releases 下載（12px proportional OTF，附 OFL 授權）；`UiTheme` 會自動偵測檔案是否存在並優先使用，缺席時不影響執行。
- 點陣標題由 `tools/gen_pixel_font_atlas.py` 產生兩套字集：`pixel_font_atlas.png/.json`（12px 網格，HUD 小字備用）與 `pixel_title_atlas.png/.json`（24px 網格、1304 字、二值 alpha，封面／章節標題用，筆畫比 12px 完整易讀）。`scripts/pixel_label.gd` 以整數倍放大逐字繪製，疊舊金主色、冰藍偏移光與暗影；不依賴第三方字體檔也能重跑。
- `FontFile` 關閉抗鋸齒、次像素定位與 hinting，避免 12px 字骨被糊掉；所有既有按鈕／標籤 API 向後相容。

## 7. 接入與相容性

- 新增 autoload `UiTheme`（`scripts/ui_theme.gd`），只提供樣式與主題，不碰任何戰鬥數值、平衡參數或既有存檔格式。
- 既有 UI 腳本改為委派 `UiTheme`；6 個面板的 `_style()`／`_theme()`／`_label()` 薄封裝已於 2026-12-23 移除並直連 `UiTheme`（`hud.gd` 仍保留 `_label()` 薄封裝）。按鈕統一套用四態 StyleBoxTexture；原有 signal／method 簽名完全保留。
- `project.godot` 的 `run/main_scene` 為 `res://scenes/cover.tscn`（F5 先進封面／主選單，點「開始」後由 `cover_screen.gd` 切至 `res://scenes/main.tscn`）；`scenes/main.tscn` 亦可單獨執行；開局序幕為可選、不阻塞既有快捷鍵。
