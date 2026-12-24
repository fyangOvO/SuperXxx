# 04 · 資產規格（Phase 4 預製作）

- **版本**：**v1.1（定稿）**（2026-12-24）；v1.0 ＝ 初版（同日）。
  - **v1.1 變更＝主理人裁定的落盤（R-1 / R-2 / R-3 / R-4 / R-8 ＋ A-3）**：R-8 ＝ **兩層 14 檔**（底板 ＋ `_glyph`）｜R-2 ＝ **選項 (a)**（`attack` 與 `attack_wave` 併回一套 0.25d，`attack_wave` 專屬動作 **純可選、列 P2**）｜R-4 ＝ **A 案**（符號固定 `#E4ECEF`）｜R-1 / R-3 ＝ **已回改** `02-art-bible-v2.md`（v2.2，逐處見該檔 §8.5(4)）｜A-3 ＝ **已採納**（否決 idle 截幀；工程已關 `debt-idle-cycle`，改記 P2 重製 4 幀呼吸）。
  - **v1.1 之後已進入執行**：`A-1`（`tools/gen_ui_icons.py` 生產 14 檔）、`A-2`（`tools/recolor_boss_bar.py` 改色 ＋ `_archive/2026-12-25_boss-bar/` 備份）由 Task #18 依本規格 §1／§2 執行；執行結果不在本檔，見 `design/reference/2026-12-24_elem-icons/QA.json` 與 `design/reference/2026-12-25_boss-bar/QA.json`。
- **作者**：林繪澄（Lin Wayson）· 美術與視覺表現指導（art-director）
- **任務**：PHASE4-ASSET-SPEC（Task #12）· Phase 4 · P1；v1.1 ＝ SPRINT1-ART-DOCS（Task #17）
- **上游權威（衝突以此為準）**：
  1. `docs/studio/02-art-bible-v2.md` **v2.2** — §2.7（UI／HUD／圖標契約：≤32 色、alpha 二值、24×24 邏輯格／72×72 檔、`baked_scale 3`、**禁把文字烘進貼圖**）、§3.3（入庫三件套＋回退備份）、§5.3（7 條發布紅線）、§8.5（H0 動作實測）、§8.8（E-8／E-9／E-10）
  2. `docs/studio/03-accessibility-spec.md` **v1.1** — §5.6（三重編碼落點表）、§4 I-11（Boss 血條）、§6.3（「閃光關」清單與 `Fx.flash_node()` 對接口）、§4 I-09（`crystal_active`）
  3. `docs/studio/03-architecture.md` ＋ `ADR-006` — D-6（幀數口徑）、D-7（`Fx.flash_node()`／`Fx.flash_scale`）、A-2（`crystal_active` 進 InputMap）
  4. `docs/studio/gdd/crystal-active-skills.md` §3.4／§4.4 R-2（`C` 鍵 ＋ HUD 可點擊按鈕）
- **本文性質**：可生產、可驗收。逐件給「檔名／畫布／色數／結構／對比／驗收方法／掛載點／優先序／估量」。
- **本輪不變量（硬約束）**：**v1.0 只出規格**——不改 `assets/` 任何像素檔、不改 `scripts/`／`data/`／`docs/` 其他文件（v1.0 僅動 `03-accessibility-spec.md` 與本檔）、不 git commit、不開瀏覽器／CDP／圖像生成。**v1.1 起解禁的是執行**（`assets/ui/` 新圖標與 `bar_fill_boss.png`、`assets/ui/manifest.json`、`tools/gen_ui_icons.py`、`tools/recolor_boss_bar.py`、`design/art-asset-register.md`、`design/ui-export/` 與 `design/reference/`、`_archive/` 備份）；**`scripts/`／`data/`／其他 `docs/` 仍不動**，仍不 git commit。
- **實測口徑**（2026-12-24，對現行 repo）：全部用 Pillow ＋ numpy，**不採信任何交付包自述**（`art-gen-defect-ledger` D-19）。亮度＝不透明像素 **mean RGB**（與 `02-art-bible-v2.md` §8.5 同口徑，數值可直接對讀）；對比＝WCAG 2.2 相對亮度；色差＝CIELAB ΔE\*ab；幀去重＝逐幀 `md5`。腳本見附錄 A（可複跑）。

---

## 0. 摘要（TL;DR）

| # | 結論 |
|---|---|
| 1 | **本輪要生產 16 枚圖標 ＝ 23 個 PNG**：元素 7 枚 **× 2 層**（底板 ＋ 符號）＝ 14 檔、品級 5、tier 3、危險度 1。全部 `72×72`（24×24 邏輯格 × 3 烘焙）、RGBA8、**alpha 二值**、**≤32 色（目標 ≤12）**、`baked_scale 3`。 |
| 2 | **7 枚元素圖標是 S2／S3 的硬依賴**：沒有它，`03-accessibility-spec.md` §5.6 的三重編碼在 HUD 上只剩文字，色盲 LUT（`Elements.color()`）也無「形狀通道」可搭。 |
| 3 | **元素圖標的符號不用元素色**（本文採 **A 案**）：符號固定 `#E4ECEF`、底板 `#17212B`、描邊 `#9FB3C8` → 圖標是**純形狀通道**，**LUT 不需要為圖標另出圖**；顏色通道仍由 `Elements.color()` 承載（HUD 元素文字、彈道 `tint`、元素特效）。**R-4 已拍板 ＝ A 案（定稿）**；B 案（符號用元素本色）留 §1.8 存查。 |
| 4 | **對比已驗算**：符號 `#E4ECEF` on 底板 `#17212B` ＝ **13.61**；描邊 `#9FB3C8` vs 苔綠地磚 `#52624E` ＝ **3.03**、vs 面板 `#0D161F` ＝ **8.47**、vs `#34434B` ＝ **4.76**。→ 圖標在任何背景上**邊界 ≥3:1**、符號 **≥13:1**。（現役做法是「元素色直接壓戰場」：火在苔綠 **2.82**、暗在苔綠 **1.88** —— 這就是必須加底板＋描邊的量化理由。） |
| 5 | **`bar_fill_boss.png` 只做三色替換**：`#7E6098`(×432 px) → **`#9A78B8`**、`#46345C`(×208) → **`#5B466F`**、`#E89E7C`(×128) 保留；**1px `#E4ECEF` 亮邊不烘進 PNG**（由工程 `StyleBoxFlat` 1px border 承擔，§2.3 給三條理由）。該檔目前**全專案 0 引用**，S12 需要「改色 ＋ 工程新增 HUD 元件」兩件都做才算通。 |
| 6 | **H0 六動作實測**：`idle` 8 幀 ＝ **1 張靜幀**（md5 `ecd26958` ×8）；`dead` 4 唯一幀重複兩遍（亮度 66.3→56.5→39.1→20.7）；`hurt` 提亮峰值 **+78%～+83%**（8 向，超 §6.4 上限 +60%）；`attack`／`attack_wave` 各 **5 個唯一姿態**，且**兩套 8 向 PNG 位元組完全一致**（所謂「48 表」實際只有 **40 張唯一圖**）；`walk` 八向 **64 幀互異**（`SW` **不是**鏡像派生）。 |
| 7 | **A-3 裁定：否決「idle 截 4 幀」**。idle 的 8 幀**逐位元組全同**——不是「半幅重複」而是「沒有動畫」→ 截幀零效果，也不存在 0.67s／1.33s 的週期問題（§3.4 給證據與理由）。真正的解是「重製真 idle 4 幀呼吸循環」（P2，1.0 人日）。**主理人已採納**：工程已關 `debt-idle-cycle`（改記「idle ＝ 靜幀」已知缺陷），P2 重製 4 幀呼吸掛 A-10。 |
| 8 | **E-9 的 `hframes` 口徑以工程為準**：`hero_dead_*.png` 是 4096×576，`hero.gd:479-485 _frame_count()` 按 `FRAME_PX_HIRES=512` 導出 **hframes=8**；設 `hframes=4` 會變 1024 寬「半幀＋半幀」→ 正確修法是「**截可播幀數到 4，`hframes` 留 8**」（`ADR-006` D-6）。`02-art-bible-v2.md` §8.8 那句 **v1.1 已回改**（`art-bible` v2.2 的 §8.5(2) ＋ §8.8 E-9，兩處同源錯處都已改）。 |
| 9 | **排期結論（v1.1 依 R-2 ＝ (a) 更新）**：P0 ＝ 7 元素圖標（2.0d）＋ boss 血條改色（0.25d）＝ 2.25d；P1 ＝ 品級／tier／危險度 9 枚（1.5d）＋ `hurt` 重烘（0.25d）＋ `dead` 重製（1.5d）＝ 3.25d；P2 ＝ `attack` 重製（1.0d）、`idle` 真動畫（1.0d）、5 枚水晶技能圖標（1.25d）＝ 3.25d。**合計 8.75 人日**（不含等工程接線的實機圖時間）。**`attack_wave` 重製（1.0d）依 R-2 ＝ (a) 轉為「純可選、P2」**——若日後要做，總量回到 9.75d。 |
| 10 | **入庫門禁不變**：三件套（量化 QA ＋ 實機合成圖 ＋ 登記）＋替換備份，缺一不進 `assets/`；**7 條發布紅線仍在**（G-9／G-1／G-2／G-7／G-5／G-6／G-10）。本輪 23 檔新圖標從第一天就該走完，不重演 D-2 整批回退。 |
| 11 | **生產路線已定：程序化自繪**（`tools/gen_ui_icons.py`，可重跑、授權＝本工作室自有、不新增紅線）＋ boss 血條 `tools/recolor_boss_bar.py` 三色替換。走生成工具（PixelLab／ImageGen）**須先存條款原文**（§5.2 末）。 |

---

## 1. 圖標規格（16 枚 ＝ 23 檔）

### 1.1 共同規格（所有 23 檔一體適用）

| 項 | 規定 | 依據 |
|---|---|---|
| 邏輯格 | **24×24** | §2.7；既有 `icon_*.png` 實測 72×72 且 3×3 區塊均勻 → 邏輯 24 |
| 檔案 | **72×72 PNG**，RGBA8，sRGB，非隔行，無 EXIF | §2.8 |
| 烘焙 | 24×24 設計 → **NEAREST 3×**（每個 3×3 區塊必須單色，可腳本判） | §2.8、§3.2 |
| 色數 | **≤32 色／枚（目標 ≤12）**；現役 5 枚實測 **3–10 色**（只計不透明像素） | §2.7 |
| alpha | **二值 0/255，半透明像素 ＝ 0**（硬門禁） | §1.3 R5 |
| 光向 | 左上光源；高光在上／左，暗階在下／右 | §2.7「同一像素格與左上光」 |
| 安全邊 | 最外 1px（第 0／23 列與行）**全透明**；有效區 22×22 | 本文新定（與 3× 烘焙對齊） |
| 描邊 | 板式：外輪廓 1px `#090E13` ＋ 板緣 1px `#9FB3C8`；自由式：1px `#090E13` | 本文新定（對比需求，§1.2） |
| 文字 | **禁把文字烘進貼圖**（漢字、數字、羅馬數字都不行） | §2.7 |
| 命名 | `icon_elem_<wind\|fire\|ice\|thunder\|poison\|light\|dark>.png`、`icon_elem_<…>_glyph.png`、`icon_grade_<1..5>.png`、`icon_tier_<1..3>.png`、`icon_danger.png` | §2.8（全小寫 snake_case、無空格、無中文、無版本後綴） |
| 落點 | `assets/ui/`（與既有 `icon_*.png` 同層）；**同步** `assets/ui/manifest.json` → `textures` 增條目（`size`／`baked_scale`／`note`），PNG 與 `.import` 一併提交 | §2.7、§3.3 |
| 顯示 | 1:1（72px @1600×900 `canvas_items`）；`default_texture_filter=0` 沿用；**禁非整數縮放**（需縮小只准 ÷2、÷3） | §2.8、`project.godot:33` |
| 狀態（選） | hover／按下態只准「色階調整」或「加 1px 亮框」，**禁改形狀** | §2.7「hover/選取態必須另附色版」 |

### 1.2 元素圖標 7 枚（板式 ＝ 底板 ＋ 符號，共 14 檔）

**結構（24×24 邏輯格，由下而上三層）**

| 層 | 內容 | 色 | 對比（實測） |
|---|---|---|---|
| 1 輪廓 | 22×22 圓角（切角 2px）外描邊 1px | `#090E13` | 與 `#17212B` 1.19（只作外輪廓，不承載資訊） |
| 2 底板 | 22×22 填滿 | **`#17212B`**（night） | vs 苔綠 `#52624E` **2.50**（＜3 → 所以需要第 3 層描邊） |
| 3 板緣高光 | 沿板內側 1px 環 | **`#9FB3C8`**（muted_hi） | vs `#52624E` **3.03**／vs `#0D161F` **8.47**／vs `#34434B` **4.76**／vs `#17212B` **7.57** |
| 4 符號（另檔） | 12×12–16×16 置中，最小筆畫 **2px**（邏輯） | **`#E4ECEF`**（text）＋亮階 `#FFFFFF` | vs 底板 **13.61** |

**逐枚符號編碼（與 `03-accessibility-spec.md` §5.6 的「形狀」欄一一對應）**

| 元素 | 底板檔名 | 符號檔名 | 符號形狀（24 格描述） | §5.6 對應 |
|---|---|---|---|---|
| 風 | `icon_elem_wind.png` | `icon_elem_wind_glyph.png` | **三旋弧**：3 條 2px 弧，由左下往右上捲，右端收尖（弧長 10／8／6） | 「風＝旋紋」 |
| 火 | `icon_elem_fire.png` | `icon_elem_fire_glyph.png` | **雙尖火焰**：外焰 14px 高、2 尖，內焰 6px 亮階，右上 2 顆 2×2 火星 | 「火＝焰尖」 |
| 冰 | `icon_elem_ice.png` | `icon_elem_ice_glyph.png` | **六角結晶**：中心 4×4，6 條 2px 射線（長 6），端點各 2×2 | 「冰＝六角結晶」 |
| 雷 | `icon_elem_thunder.png` | `icon_elem_thunder_glyph.png` | **鋸齒閃電**：3 折鋸齒，寬 3px、縱向 14px，右上～左下走向 | 「雷＝鋸齒符」 |
| 毒 | `icon_elem_poison.png` | `icon_elem_poison_glyph.png` | **三角毒滴 ＋ 2 氣泡**：滴高 10px、底 8px，左上 2 顆 2×2 氣泡 | 「毒＝三角滴」 |
| 光 | `icon_elem_light.png` | `icon_elem_light_glyph.png` | **八芒星**：4 長（12px）＋4 短（6px），中心 4×4，外圍 1px 光暈像素簇（不越板） | 「光＝星芒」 |
| 暗 | `icon_elem_dark.png` | `icon_elem_dark_glyph.png` | **缺口月牙 ＋ 1 星點**：月牙開口朝右上，右上一顆 2×2 點 | 「暗＝缺月」 |

> **為什麼要兩層檔**：符號層單獨存在，才能被 `CanvasItem.modulate = Elements.color()` 上色（LUT 換色時**只換符號、不動底板**），或維持 A 案的白色不動。若合成單檔，`modulate` 會連 22×22 底板一起染 → 底板對比會隨模式漂移（例：板 × 火 → `#171209`，板緣 × 火 → `#9E6333`，板緣 vs 苔綠掉到 ~2，破 3:1）。**兩層是為了讓「形狀通道」與「顏色通道」徹底解耦**。
> 工程端最小實作：`IconView`（`Control`）＝ `TextureRect(plate)` ＋ `TextureRect(glyph)` 疊放，兩者同 72×72、`stretch_mode = KEEP`、`texture_filter = NEAREST`；**A 案下 `glyph.modulate = Color.WHITE`（寫死）**，元素色由 HUD 文字承擔。
> 別名：`icon_elem_<x>.png` 不動（底板）；底板檔名後綴不叫 `_plate` 是為了讓「`icon_elem_fire`」自然讀作「火的圖標」，符號另以 `_glyph` 區分。
> **R-8 已裁定（v1.1，主理人）：走兩層 14 檔**（底板 7 ＋ `_glyph` 7）。單層 7 檔的退路**作廢不再討論**——A 案下雖然單層功能成立，但兩層才留得住「hover 只換符號亮階」「未來 B 案只重烘符號」兩條路。工程側照 `IconView = TextureRect(plate) + TextureRect(glyph)` 兩張疊放實作。

**參考：現役元素色（`elements.gd:9-18` 浮點 → hex）與它們壓苔綠地磚 `#52624E` 的對比**（＝必須上底板的原因，數據取自 `03-accessibility-spec.md` 附錄 B，本輪複算一致）

| 元素 | 現役 hex | vs `#17212B`（底板） | vs `#52624E`（苔綠） |
|---|---|---|---|
| 風 | `#8CF2B3` | 12.00 | 4.81 |
| 火 | `#FF8C40` | 7.04 | **2.82** ❌ |
| 冰 | `#8CD9FF` | 10.46 | 4.19 |
| 雷 | `#FFEB66` | 13.44 | 5.39 |
| 毒 | `#B3FF73` | 13.55 | 5.43 |
| 光 | `#FFFAB8` | 15.22 | 6.10 |
| 暗 | `#9E73E6` | 4.69 | **1.88** ❌ |

> 以上對比在 A 案下**僅供對照**（A 案符號是 `#E4ECEF`，不再用元素色）；它們是 B 案的風險證據，也是「為什麼 HUD 元素文字禁止用元素色當字色」的同一組數據。

### 1.3 品級圖標 5 枚（自由式）

| 項 | 規定 |
|---|---|
| 檔名 | `icon_grade_1.png` ～ `icon_grade_5.png`（**1＝普通 … 5＝神話**，對齊 `equipment.gd:7 GRADE_NAMES` 的索引） |
| 內容 | **N 個菱形刻度**橫排置中（N ＝ 品級）：刻度 4×4 菱形（邏輯），相鄰間距 1px；N=1 置中、N=5 剛好 5×4＋4×1 ＝ 24 滿版 |
| 顏色 | `equipment.gd:8-12 GRADE_COLORS`：`#DBDBDB`／`#73DB73`／`#66A8F5`／`#B880F5`／`#F5C24C`；每枚刻度左上一格亮階（＋40% 白），外輪廓 1px `#090E13` |
| 對比 | 五色 vs 面板 `#0D161F`：**13.17／10.51／7.37／6.46／11.03**；vs `#17212B`：11.77／9.40／6.58／5.78／9.86 —— 全 ≥6.4 ✓ |
| 語義（S2） | **枚數 ＝ 品級**（1..5）→ 色盲下仍可讀：deutan 下 `稀有↔史詩` ΔE 僅 **3.0**（`03-access` 附錄 B.3），靠「3 枚 vs 4 枚」區分 |
| 文字不可取代 | `inventory_panel.gd:190-191` 已有品級名 RichText 上色（「稀有」等字）→ 圖標只補「形狀通道」，**不得移除文字** |

### 1.4 tier 圖標 3 枚（自由式）

| 項 | 規定 |
|---|---|
| 檔名 | `icon_tier_1.png` ～ `icon_tier_3.png`（卡牌 tier，對齊 `cards.gd:5 TIER_COLORS`） |
| 內容 | **N 顆五芒星**橫排置中：N=1 → 1 顆 10×10；N=2 → 2 顆 8×8（間距 2）；N=3 → 3 顆 6×6（間距 1） |
| 顏色 | `#DBDBDB`／`#66A8F5`／`#F5C24C`；外輪廓 1px `#090E13` |
| 對比 | vs 面板 `#0D161F`：13.17／7.37／11.03；vs 卡框內底 `#1C2833`：10.83／6.06／9.07 ✓ |
| 語義（S2） | **星數 ＝ tier**；`card_panel.gd:88-93` 標題列前置（文字「★×N」可選，**不強制**——星數已是符號通道） |
| 現況 | `card_panel.gd:70-72` 只有 `tier` → `color`，**無任何非色彩通道** → 這 3 枚是 S2 的缺口補丁 |

### 1.5 危險度圖標 1 枚（板式）

| 項 | 規定 |
|---|---|
| 檔名 | `icon_danger.png` |
| 結構 | 同 §1.2 的板（`#17212B` 22×22 ＋ 1px `#9FB3C8` ＋ 外輪廓 `#090E13`）＋ 符號：**三角尖角標**（底邊 12、高 12，`#C86A54` danger）＋ 中央 2×6 直條 ＋ 2×2 點（`#E4ECEF`） |
| 對比 | `#C86A54` vs `#17212B` **4.38** ✓；`#E4ECEF` vs `#17212B` 13.61 ✓；板緣 vs 苔綠 3.03 ✓ |
| 用法 | 只掛在「**精英骨架（`Art.ELITE`）與 Boss 之外的強化怪**」頭頂；三種基礎貼圖（`art.gd:10-12`：GRUNT／SAPPER／ELITE）**已提供形狀差異** → **不另出 3 枚**，1 枚即可（`03-access` §5.6 原案「3 張 12×12」在此收斂為 1 枚＋既有 3 貼圖） |
| 顯示 | **24×24**（72 ÷ 3 整數縮放）掛 `enemy.gd` 頭頂；`z_index` 高於 `_sprite`、低於 HUD |
| 現況 | `enemy.gd:153-181` 八種怪全靠 `_look(tex, tint, scale)` 的**顏色 tint** 區分，deutan 下最小 ΔE **2.2**（`sapper_a`↔`sapper_c`）→ 危險度必須有形狀通道 |

### 1.6 逐枚驗收（可自動化，對應 §7 AC 的資產側）

| # | 檢查 | 門檻 | 方法 | 自動化 |
|---|---|---|---|---|
| 1 | 尺寸 | 72×72 | `PIL.Image.size` | **[CI]** |
| 2 | 3× 烘焙 | 全部 3×3 區塊單色 | `reshape(24,3,24,3,4)` 比對 min／max | **[CI]** |
| 3 | alpha 二值 | `semi == 0` | `((a>0)&(a<255)).sum()` | **[CI]** |
| 4 | 色數 | ≤32（目標 ≤12） | `len(set(opaque RGB))` | **[CI]** |
| 5 | 安全邊 | 最外 1px 全透明 | 邊框像素 alpha 全 0（現役 5 枚有 4 枚通過；`icon_equip.png` 最外圈有像素 → **既有資產不動**，新件一律要求） | **[CI]** |
| 6 | 板式對比 | 符號 vs 底板 ≥3:1；板緣 vs `#52624E` ≥3:1 | 取樣中位／眾數色 → WCAG 公式 | **[CI]** |
| 7 | 符號面積 | 符號層不透明像素 ≥ 72×72 的 6%（可辨識） | `opaque / 5184` | **[CI]** |
| 8 | 無文字 | 無漢字／數字筆畫 | 人眼 + 對照表 | [目視] |
| 9 | 實機合成圖 | 1600×900，圖標在真實 HUD／背包／卡面上 | 三件套 #2 | [半] |
| 10 | 登記 | `art-asset-register.md` 補行 ＋ `manifest.json` 條目 ＋ `assets-inventory.md` 分類 | 三件套 #3 | [半] |

**批次紀律（§3.4）**：`先樣片後放量`——先出 **1 枚**（建議 `icon_elem_fire.png` ＋ `icon_elem_fire_glyph.png`，因為「火」是苔綠上最糟的 2.82）走完三件套，再放量其餘 6 枚；**一批一類**（元素 14 檔一批、品級 5 檔一批、tier 3 檔一批、危險度 1 檔一批）。

> **執行註（v1.1，Task #18）**：元素 14 檔**一次出齊**（未拆「1 枚樣片 → 6 枚」）。理由：7 枚底板是**同一張圖重複 7 次**、符號各為 1 檔，共用結構使「樣片才發現的問題」必然全批同時中；改以「**整批逐檔 QA 全過才入庫**」替代抽樣——`design/reference/2026-12-24_elem-icons/QA.json` 對 14 檔逐檔留證（尺寸／semi／色數／3× 均勻／安全邊／符號面積比／**符號不越板 0 px**）。「火」仍在 `design/ui-export/icon_elem_contact.png` 目視逐枚校過（該批共用同一組生成器與色票，未改規格）。

### 1.7 掛載點（工程交接；本輪不動程式）

| 圖標 | 檔案:行 | 動作 | 對應 AC |
|---|---|---|---|
| 元素（HUD 元素列） | `hud.gd:126` `_element_label` | 文字前加 72×72 圖標（`HBoxContainer`）；**字色改 `UiTheme.COLOR["text"]`**（現 `hud.gd:274` 用 `Elements.color()` 當字色）；括號內狀態字（燃燒／麻痺）保留 | AC-07／AC-08 |
| 元素（出戰元素鈕） | `loadout_panel.gd:120` | 鈕面改「圖標 ＋ 元素名」，`font_color` 改文字色（現為 `Elements.color()`） | AC-08 |
| 品級 | `inventory_panel.gd:190-191` | 品級名前插 `icon_grade_<i>.png`（`item["grade"]` 為 1..5） | — （S2） |
| tier | `card_panel.gd:88-93` | 卡名左側加 `icon_tier_<n>.png`（`card["tier"]` 1..3） | — （S2） |
| 危險度 | `enemy.gd:132-135`（`_sprite` 建立）之後、`:197-201 _look()` | 新增 `_danger: Sprite2D`（`texture = icon_danger.png`、`scale = 1/3` → 顯示 24×24），僅強化怪開 | — （S2） |
| 水晶技能鈕 | `hud.gd`（M7 新增控件） | 用**既有** `emblem_crystal.png`（132×132）＋技能名文字＋冷卻秒數；**5 枚技能專屬圖標不在本輪 16 枚**（`ADR-006` 明文：在此之前不得把「圖標可區分技能」寫進驗收） | AC-22（`crystal_active`） |
| Boss 血條 | `hud.gd`（新增 `_boss_bar`） | 引用 `bar_fill_boss.png`（改色後），見 §2.4 | AC-27 |

### 1.8 符號色決策：**A 案（已拍板·定稿）** vs B 案（備選，存查）

| 案 | 符號色 | 好處 | 代價 |
|---|---|---|---|
| **A（本文採用）** | `#E4ECEF`（固定白，禁改） | 圖標是**純形狀通道**：LUT 換色零成本、色盲模式下視覺零變化、對比恆 13.61；與 §5.6「形狀不可換」完全一致 | 圖標本身不顯示元素色（元素色由 HUD 文字／彈道／特效承擔） |
| B（備選） | 元素本色（`Elements.color()` 烘焙，7 枚各 1 色） | 視覺更「有色」 | 色盲模式下圖標不跟 LUT → 同一畫面上「文字已換色、圖標未換色」；且底板／板緣被染後對比漂移（§1.2 註） |

> 改 B 案只需：重烘 7 個 `_glyph` 檔的符號色（底板不動）＋ 在 `03-accessibility-spec.md` §5.6 註明「圖標符號不隨 LUT」。**R-4 已拍板 ＝ 維持 A 案**（2026-12-24），B 案僅存查、不再排在待決清單。

---

## 2. `bar_fill_boss.png` 改色規格（D-3）

### 2.1 現況實測（64×16，`baked_scale 2`，邏輯 32×8）

| 色 | 像素數 | 位置 |
|---|---|---|
| `#7E6098` | **432** | 主體（列 4–11，欄 1–63） |
| `#46345C` | **208** | 底部暗階（列 12–13）＋ 左端留邊（欄 0，列 2–13） |
| `#E89E7C` | **128** | 頂部高光（列 2–3） |
| 透明 `a=0` | **256** | 列 0–1、列 14–15（上下各 2 行留白） |

- 總 opaque ＝ 768；`semi == 0`；色數 3（＋透明）。
- `assets/ui/manifest.json` 條目：`size [64,16]`、`baked_scale 2`、`margin [8,4,8,4]`、`note 高精度無縫分段填充 boss`。
- **引用：全專案 0**（`grep -rn "bar_fill_boss" scripts/ data/ scenes/` 無命中；`UiTheme.make_bar()` 只被 `hud.gd:73/132/135` 呼叫，kind ∈ `crystal`／`hp`／`xp`）。

### 2.2 改後色表（**只做三色替換，位置／alpha 一律不動**）

| 原色 | 用途 | 改後 | 說明 | 對比 vs `#17212B` |
|---|---|---|---|---|
| `#7E6098` | 主體 | **`#9A78B8`** | D-3 定稿值 | **4.46**（≥3:1 圖形 ✓） |
| `#46345C` | 暗階／左端留邊 | **`#5B466F`** | 保持同色系層次：H 272°、相對 V 比 0.606、S 0.37（由 `#9A78B8` 反推） | 1.98（裝飾暗階，不承載資訊，可接受） |
| `#E89E7C` | 頂高光 | **不動** | 暖色高光保留（與其他 4 條 bar 的高光家族一致） | 7.46 |

- 驗收（可 [CI]）：主色眾數 == `#9A78B8`；opaque 仍 768；三色計數仍 **432／208／128**；`semi == 0`；色數仍 3。
- 風險：改色後**不要**順手改 `margin` 或 `baked_scale`（`manifest.json` 與 9-slice 都依賴）。

### 2.3 1px `#E4ECEF` 亮邊：**不烘進 PNG**，落點在 HUD 元件

| 理由 | 說明 |
|---|---|
| ① 這是 9-slice 平鋪填充 | `margin [8,4,8,4]` ＋ `AXIS_STRETCH_MODE_STRETCH`（`ui_theme.gd:125-126`）：fill 圖只負責「中段拉伸」，烘上下邊會變成**躺在填充內部**的兩條線，不是血條外框 |
| ② 亮邊要框住的是「整條血條（含 `bar_frame.png`）」 | PNG 只管 fill，管不到外框與 Boss 名條；框要框在外面 |
| ③ 可訪問性需要它可調 | `03-accessibility-spec.md` §6.3 要求元件在「閃光關」下行為可調、§4 I-11 已定用 `StyleBoxFlat`；做在 PNG 裡就鎖死了 |

**落點**：`PanelContainer` 包 `ProgressBar`，`StyleBoxFlat(border_width_* = 1, border_color = #E4ECEF, bg_color = Color(0,0,0,0))`（`03-access` I-11 已寫）。對比：`#E4ECEF` vs `#17212B` **13.61**；亮邊 vs 填充 `#9A78B8` **3.05**（邊界由亮邊承擔）。

### 2.4 引用狀態與工程依賴（S12 是「兩件事」不是一件）

| 件 | 現況 | 負責 | 完成判據 |
|---|---|---|---|
| 改色 | 未做（仍 `#7E6098`） | **美術（本規格）** | AC-27 [CI]：Pillow 眾數色 == `#9A78B8` |
| HUD 元件 | 不存在（`hud.gd` 無 Boss 血條） | 工程（`03-access` I-11） | `make_bar("boss", 720, 22)` ＋ 名條 ＋ 1px 亮邊 ＋ 數值文字（`1234 / 2000`） |
| 資料來源 | — | 工程 | `main.gd:103-121 _refresh_hud()` 從 `enemies` 群組找 `kind == Enemy.BOSS`（`enemy.gd:61`） |

> 只改色不接 HUD ＝ S12 仍 ❌；只接 HUD 不改色 ＝ Boss 血條會是三族色系外的紫（`#7E6098` vs 其他 bar 的 `#4D8280`／`#C86A54`／`#B79A60`／`#72B2AC`），且對比 4.46 → **3.11**（`#7E6098` vs `#17212B`，本輪改色腳本實測；【v1.1 更正】原稿誤記 3.86）掉到圖形門檻邊緣。**兩件都做才算閉。**

### 2.5 驗收與備份

| 步 | 內容 |
|---|---|
| 1 | 備份舊檔 → `_archive/2026-12-25_boss-bar/bar_fill_boss.png` ＋ `MANIFEST.md` ＋ `.gdignore` |
| 2 | 改色（script 三色替換，保留原 alpha 與像素位置） |
| 3 | 量化：AC-27 全項（眾數色／像素計數／semi／色數）→ `design/reference/2026-12-25_boss-bar/QA.json` |
| 4 | 改前／改後對照圖（色票 strip）：`design/reference/2026-12-25_boss-bar/palette_before_after.png` |
| 5 | 實機圖（**待工程 I-11 落地後補**）：`inengine_before.png`／`inengine_after.png`（1600×900，Boss 出場時） |
| 6 | 登記：`art-asset-register.md` 加一行（來源＝自繪改色／工具＝`tools/recolor_boss_bar.py`／授權＝本工作室自有） |

---

## 3. H0 動作 backlog 與處置

### 3.1 六動作實測總表（8 向 × 8 幀，`FRAME_PX_HIRES=512`；亮度＝不透明像素 mean RGB）

| 動作 | 檔數 | 唯一幀 | 幀重複關係 | 逐幀亮度（SE） | 判定 | 處置 |
|---|---|---|---|---|---|---|
| `idle` | 8 | **1** | 8 幀 md5 全同（`ecd26958`） | 66.3 恆定 | ❌ **無動畫**（靜幀） | **A-3：否決截幀**；重製真呼吸循環 → P2（§3.4） |
| `walk` | 8 | **8** | 8 向 64 幀兩兩互異 | 66.1–67.6 | ✅ 唯一原生 | **撤銷**「SW 派生」條目（§3.6、C-15） |
| `attack` | 8 | **5** | f0=f7、f1=f6、f3=f5（ping-pong） | 66.3 恆定 | ⚠ 派生 | 重製 → P2（§3.5） |
| `attack_wave` | 8 | **5** | 同 `attack`；**且與 `attack` 逐位元組相同** | 66.3 恆定 | ⚠ 同 `attack` | **R-2 ＝ (a) 已裁定**：併回一套（§3.5） |
| `hurt` | 8 | **5** | f5=f6=f7=f0；f1–f3 烘焙提亮 | **66.3→106.5→118.2→89.1**→66.3 | ⚠ 峰值 **+78%** 超上限 | 去提亮重烘 → P1（§3.2） |
| `dead` | 8 | **4** | f0..f3 ＝ f4..f7（重複兩遍） | 66.3→56.5→39.1→20.7（×2） | ❌ 「站起再倒」 | 工程 E-9 截幀（P0）＋ 重製 8 幀 → P1（§3.3） |

### 3.2 `hurt`：峰值壓回 +60% 以下，提亮改由 `Fx.flash_node()` 承擔

**實測**（`hero_hurt_SE.png`，mean RGB）：`66.3 / 106.5 / 118.2 / 89.1 / 66.3 / 66.3 / 66.3 / 66.3` → 相對基準 `+0% / +61% / +78% / +34% / +0% …`；**8 向峰值 +78%（SE/SW）～+83%（NW/W）**（方向間差 5pt，屬烘焙批次差）。
（鏡像口徑：BT.709 加權亮度為 `62.5 / 103.8 / 115.8 / 86.0`，峰值 +85%；**本文沿用 mean RGB 口徑以便與 `art-bible` §8.5 的「66→106→118→89」逐格對讀**。）

**問題**：
1. 峰值 **+78%** 超 `02-art-bible-v2.md` §6.4／§8.5 的 **+60%** 上限（f1 +61% 微超、f2 +78% 超 18pt）。
2. 整圖路徑下（`_layered == false` — 現況：`hero_rig.apply_character_skin()` 需 8 個部位貼圖，`assets/sprites/` 只有 `weapon_r_{E,N,S}.png` → **無部位貼圖 → `_has_body_parts()` 為 false → 走整圖路徑**），**表內提亮是目前唯一的受擊反饋**；而 `hero_rig.flash()`（`:378-385`）只作用分件，**整圖路徑吃不到**。
3. 表內提亮**不吃 `flash_enabled` 開關**（它是烘焙像素）→「閃光關」時仍會亮。
4. **閃頻**：`ACTION_FPS["hurt"] = 12.0`（`hero.gd:16`）→ 提亮 3 幀落在 0.25s 內（≈12 Hz 亮度跳變）；連續受擊會重播 → 違反 §6.4「角色閃爍 ≤3 次/秒」。

**定稿處置（與 `ADR-006` D-7、`03-accessibility-spec.md` §6.3 對接口一致）**

| # | 動作 | 負責 | 量 |
|---|---|---|---|
| 1 | 受擊高亮唯一入口 `Fx.flash_node()`，峰值唯一來源 `Fx.flash_scale`（0..1，0＝閃光關）；`hero_rig.flash()` 保留簽名做薄轉發 | 工程（`ADR-006` D-7／S-2） | — |
| 2 | `hero.gd:650`／`enemy.gd:861`／`guard_soldier.gd:124` 三處呼叫統一（原峰值 2.4／2.2／1.7–2.0 三份實作收成一份） | 工程 | — |
| 3 | **`Fx.flash_node()` 內建 0.33s 最小間隔**（≤3 次/秒，§6.4） | 工程 | 3 行 |
| 4 | **美術重烘 `hurt`：f1–f3 提亮歸零**（保留姿態與位移，只去提亮）：逐幀對不透明像素做等比縮放 `scale = 66.3 / frame_mean`，>255 夾回；f0、f4–f7 不動 | **美術** | 0.25d |
| 5 | **重烘完成前的過渡**：`Fx.flash_node()` 對 `hero._action == "hurt"` 期間**短路**（否則 `modulate` 2.4× × 表內 +78% 會二次提亮） | 工程 | 2 行 |
| 6 | 重烘後複驗：8 向逐幀 mean RGB 恆 66.3（±1）；`semi == 0`；色數不增 | 美術 | — |

> **為什麼是「歸零」而不是「壓到 +60%」**：`modulate` 提亮與烘焙提亮是**乘法疊加**，壓到 +60% 仍會讓總峰值隨 `Fx.flash_scale` 漂移；且烘焙值不可被使用者關閉。歸零後峰值完全由 `Fx.flash_scale` 單一來源控制，才符合 §6.4 的「閃光關時不得閃」。

### 3.3 `dead`：E-9 截幀（工程，P0）＋ 8 幀重製（美術，P1）

**實測**：唯一幀 4（md5 `dbd65d38`／`0e8f388b`／`a8e5f27f`／`a64175f4`），f4..f7 ＝ f0..f3 重複；亮度 `66.3 / 56.5 / 39.1 / 20.7`（倒地過程）。
**缺陷量化**：`ACTION_FPS["dead"] = 10.0`、`_advance_action()` 用 `mini(int(_action_time * fps), hframes - 1)`（`hero.gd:306-309`）→ 0.8s 內，**t≈0.4s 時 f4 回到 f0（站立姿）**，肉眼見到「站起再倒」，最後停在 f7（＝f3，倒地）。

| # | 動作 | 內容 |
|---|---|---|
| 1（工程 P0） | **截可播幀數到 4，`hframes` 留 8** | `hero.gd:479-485 _frame_count()` ＝ `width / FRAME_PX_HIRES(512)` ＝ 4096/512 ＝ **8**；若照 `art-bible` §8.8 舊句設 `hframes=4` → 幀寬 1024 → **半幀＋半幀**（角色被對半切）。實作建議：加 `const ACTION_PLAY_FRAMES := {"dead": 4}`，動畫時長與 `_advance_action()` 的夾值都用它（`ADR-006` D-6 已寫） |
| 2（美術 P1） | **重製 8 個唯一幀的真倒地**：站立→失衡→跪→側倒→落地→塵→定姿→（末幀停留）；8 向 × 8 幀；亮度序列建議單調下降（例 66→58→50→42→34→27→21→18），末兩幀差 ≤3 讓「停住」自然 | — |
| 3 | 估量 **1.5d**（PixelLab 8 向 × 8 幀＋二值 alpha 重烘＋逐幀亮度複驗＋三件套） | — |
| 4 | 交付前不改「截幀」修法；兩者可並存（截幀讓 4 幀播完停在 f3，重製後改 8 幀播完停 f7） | — |

### 3.4 `idle`：**A-3 裁定 ＝ 否決「截 4 幀」**（工程提問的正式答覆 · **主理人已採納，工程已關 `debt-idle-cycle`**）

**工程提問**：「`hero_idle_S.png` 同樣是重複半幅（差 = 0）；idle 是循環所以視覺無害，只是有效週期從 0.67s 變成 1.33s。截成 4 幀會讓 idle 變 2 倍速 —— 這是體感改動，需要你點頭。」

**實測反證**：`hero_idle_<DIR>.png` 的 **8 幀 md5 全部相同**（SE ＝ `ecd26958` ×8；其餘 7 個方向各為 1 張靜幀，8 向互異）。不是「f0..f3 ＝ f4..f7」，是 **8 張都是同一張**。

**結論**：
- 「有效週期 0.67s → 1.33s」**不成立**——沒有動畫就沒有週期（8 幀是同一張圖，`frame` 怎麼走畫面都不變）。
- 「截 4 幀會變 2 倍速」**也不成立**——同理，畫面不動。
- **裁定：不截**（無效操作，還多一次改動與一次回歸風險）。工程可把 `debt-idle-cycle` **關閉為「非問題」**，改記為「idle ＝ 靜幀（已知缺陷，見 `art-bible` §8.5）」。
- **真正的修法**：重製 `idle` 為 4 個唯一幀的呼吸循環（8 向），`hframes` 保持 8 或改 4 皆可（**改動前先與我確認**——若走 4 幀檔，`_frame_count()` 會自動給 4，正好不用改程式）；`IDLE_FPS = 6.0`（`hero.gd:9`）→ 4 幀 ＝ 0.67s 一循環。估量 **1.0d**，列 P2。

### 3.5 `attack` / `attack_wave`：5 個唯一姿態 ＋ **兩套位元組相同**（新發現）

| 事實 | 證據 |
|---|---|
| 各只有 **5 個唯一姿態**（f0=f7、f1=f6、f3=f5） | 逐幀 md5 去重；`art-bible` §8.5 已記 |
| 8 向亮度恆 66.3（無提亮，無紅閃） | 本輪複算 |
| **`hero_attack_<DIR>.png` 與 `hero_attack_wave_<DIR>.png` 8 個方向全部位元組相同** | 逐檔 `md5(open(...,'rb').read())` 相等；例：S `ec4a5edd`／SE `ac24db77`／E `ce2518bc` |
| ⇒ 「48 表」實際只有 **40 張唯一 PNG**（6 動作 × 8 向 ＝ 48，但 attack_wave 8 張是 attack 的副本） | 同上 |

**處置選項（R-2 已裁定 ＝ (a)，2026-12-24）**

| 選項 | 內容 | 成本 | 影響 | 裁定 |
|---|---|---|---|---|
| **(a) 併回 1 套** | 保留 `hero_attack_*`，`attack_wave` 走同一組檔（改 `_atlas_texture()` 對 `attack_wave` 回退到 `attack`） | 0.25d（程式）＋ 資產帳面修正 | 省 8 檔、帳面誠實；但兩招視覺仍相同 | ✅ **採納（本輪執行）** |
| (b) 重製 `attack_wave` | 8 向 × 8 幀真動畫：揮出弧形波（前端 1 幀 + 波擴散 3 幀 + 收招 4 幀） | 1.0d | 兩招終於看得出差別（打擊感 ＋ S2 形狀通道以外的手感辨識） | ⏸ 純可選，列 **P2**（不在 Sprint-1 排程內） |
| (c) 順帶重製 `attack`（5→8 姿態真揮砍） | 8 向 × 8 幀 | 1.0d | 補 ping-pong（§3.1） | ⏸ 維持 P2（A-8） |

> 可訪問性角度看，三案 **都不影響任何 Standard 必過項**（attack 系無提亮、無閃爍、無色盲依賴），屬體驗債。**裁定＝先 (a) 止血記帳**（工程改 `_atlas_texture()`，帳面 48 → 40 張唯一圖）；(b) 只在 P2 有空且要看得出兩招差別時才做。

### 3.6 `walk`：**「SW 派生幀」說法不成立**（撤回 backlog 條目）

**實測**：`walk` 8 個方向**各自 8 個唯一幀**（64 幀兩兩互異）；`SW` 與鏡像 `SE` 的逐幀平均絕對差 **29.85**（`E`↔`W` 22.10、`NE`↔`NW` 24.36；若為鏡像派生應為 0）。→ **沒有鏡像派生的證據**。
**結論**：`02-art-bible-v2.md` §8.5 的「walk …（SW 仍為派生幀）」與「SW 原生覆蓋」backlog 條目**建議撤銷**（§6 R-3）。**→ v1.1：主理人已授權並已回改 `art-bible` v2.2**（4 處同源表述一併對齊，見該檔 §8.5(4)）。`walk` 維持 ✅，不做任何處置。

### 3.7 H0 排期小結（只列美術側；工程 E-9／E-10 見 `ADR-006`）

| 優先 | 件 | 估量 | 依賴 | 完成判據 |
|---|---|---|---|---|
| P0 | （無美術件阻塞 1.0 可訪問性；dead 截幀是工程的 0.5 行） | — | — | — |
| P1 | `hurt` 8 檔重烘（去提亮） | 0.25d | 與 E-10 同批 | 8 向逐幀 mean RGB ＝ 66.3±1 |
| P1 | `dead` 8 向 × 8 幀重製 | 1.5d | 工程 E-9 先上（可並行） | 8 個唯一幀、亮度單調、末兩幀 ≤3 |
| P2 | `attack` 重製（5→8 姿態） | 1.0d | — | 8 唯一幀 |
| P2 | `attack_wave` 重製（**可選**；併回 (a) 已裁定） | 1.0d（併回 0.25d 已由工程執行） | R-2 ＝ (a) 已裁定 | 併回後：與 `attack` 位元組**不**再要求不同（同一組檔）；若做 (b) 才要求「與 `attack` 不同」 |
| P2 | `idle` 4 幀呼吸循環 | 1.0d | — | 4 個唯一幀、循環無縫（f3→f0 位移 ≤2px） |

---

## 4. 資產排期與優先級（總表）

| 優先 | 編號 | 件 | 數量 | 估量 | 阻斷的 Story／驗收 | 前置 |
|---|---|---|---|---|---|---|
| **P0** | A-1 | 7 枚元素圖標（底板＋符號，14 檔） | 14 | **2.0d** | **S2／S3**；`03-access` I-07（HUD 底板）／I-08（LUT 注入）；AC-07／AC-08 | 先出 1 枚樣片過三件套；工程先定 §1.7 掛載點 |
| **P0** | A-2 | `bar_fill_boss.png` 改色（三色替換） | 1 | **0.25d** | **S12**；AC-27；`03-access` I-11 | 工程 I-11 接 HUD 後補實機圖 |
| **P1** | A-3 | 品級圖標 5 枚 | 5 | 0.75d | S2（背包品級比較） | — |
| **P1** | A-4 | tier 圖標 3 枚 | 3 | 0.5d | S2（卡牌 tier） | — |
| **P1** | A-5 | 危險度圖標 1 枚 | 1 | 0.25d | S2（敵人危險度） | 工程 `enemy.gd` 加 `_danger` |
| **P1** | A-6 | `hurt` 8 檔重烘（去提亮） | 8 | 0.25d | S9 加強 ＋ §6.4 上限；配 `ADR-006` E-10 | 與 E-10 同批 |
| **P1** | A-7 | `dead` 8 向 × 8 幀重製 | 64 幀 | 1.5d | 觀感（E-9 已由工程先修） | 工程 E-9 可並行 |
| **P2** | A-8 | `attack` 重製 | 64 幀 | 1.0d | 手感 | — |
| **P2** | A-9 | `attack_wave` 重製（**可選**） | 64 幀 | 1.0d（純可選） | 手感 ＋ C-13 | **R-2 ＝ (a) 已裁定**：併回 0.25d 由工程做（資產側 0 人日）；本列只在要做 (b) 時計 |
| **P2** | A-10 | `idle` 4 幀呼吸循環 | 32 幀 | 1.0d | 觀感（§7.3 CONCERNS 最後一格） | — |
| **P2** | A-11 | 5 枚水晶技能圖標 | 5 | 1.25d | M7 HUD 按鈕的「圖標可區分技能」 | `ADR-006` 解除該驗收禁令後 |
| **P2** | A-12 | 盾形 1 枚 ＋ 狀態 7 枚 | 8 | 1.0d | S2 補強（`03-access` §5.6 P1） | 超出本輪 16 枚，另計 |

**合計（A-1 ~ A-11，不含 A-12）**：P0 **2.25d** ＋ P1 **3.25d** ＋ P2 **3.25d** ＝ **8.75 人日**（v1.1：R-2 ＝ (a) 後 P2 由 4.25d 減 1.0d＝`attack_wave` 重製轉純可選；若做 (b)，總量回到 9.75d）。
**依賴鏈**：A-1 → I-08（LUT）→ AC-07/08；A-2 → I-11（Boss 血條）→ AC-27；A-6 ↔ E-10（同一批上線，否則二次提亮）；A-7 ↔ E-9。

---

## 5. 入庫門禁復述（不因本輪改變）

### 5.1 三件套 ＋ 備份（缺一不進 `assets/`；`art-bible` §3.3）

| # | 件 | 內容 | 位置 |
|---|---|---|---|
| 1 | 量化 QA | 本規格 §1.6／§2.5 的逐項實測（附錄 A 腳本可跑）；替換批次附「改前／改後同指標對照」 | `design/reference/<批次>/QA.json` |
| 2 | 實機合成圖 | 1600×900 主場景，圖標在真實 HUD／背包／卡面；替換類必附**改前／改後兩圖** | `design/reference/<批次>/inengine*.png` |
| 3 | 登記 | `design/art-asset-register.md` 補行（來源／工具／生成 ID／授權／憑證／狀態）；`design/assets-inventory.md` 分類同步；`assets/ui/manifest.json` 條目 | 兩個 md ＋ 1 個 json |
| 4 | 回退備份（替換類） | 被覆蓋檔完整副本 → `_archive/<日期>_<批次>/` ＋ `MANIFEST.md` ＋ `.gdignore` | `_archive/` |

### 5.2 7 條發布紅線（`art-bible` §5.3／§8.7，本輪無一閉合）

`G-9`（在役 H0 48 表授權憑證待存）·`G-1`（8 kind 森林敵人 40 表未登記）·`G-2`（terrain／crystal／tower／barracks／mob／fx 未登記）·`G-7`（terrain 來源與 `build/obj3.py`）·`G-5`（wolf 條款原文）·`G-6`（ChatGPT 插畫商用條款）·`G-10`（stacking 回退解除；已隨回退落地解除）

> **對本輪的含義**：新增 23 檔圖標若走**程序化自繪**（推薦路線，見下），授權＝本工作室自有 → **不新增紅線**；若改走生成工具（PixelLab／ImageGen），必須**先**存條款原文再生成（重演 G-5／G-9 的補件成本很高）。

### 5.3 本輪 23 檔 ＋ 1 改色的交付清單（美術可勾）

| # | 內容 | 檔數 | QA 門檻 | 登記 | 實機圖 |
|---|---|---|---|---|---|
| 1 | `icon_elem_{wind,fire,ice,thunder,poison,light,dark}.png`（底板） | 7 | §1.6 全項 | register ＋ manifest | 連同符號層一張 |
| 2 | `icon_elem_*_glyph.png`（符號） | 7 | §1.6 全項＋與底板疊合後符號對比 ≥3:1 | 同上 | 同上 |
| 3 | `icon_grade_1..5.png` | 5 | §1.6 全項 | 同上 | 背包欄 |
| 4 | `icon_tier_1..3.png` | 3 | §1.6 全項 | 同上 | 卡牌三選一 |
| 5 | `icon_danger.png` | 1 | §1.6 全項 | 同上 | 戰鬥畫面 |
| 6 | `bar_fill_boss.png`（改色） | 1（替換） | §2.5 全項 | register 加行 ＋ `_archive` 備份 | 改前／改後 |

**推薦生產路線（v1.1 已採用）**：`tools/gen_ui_icons.py`（**程序化像素生成**，用矩形／線段／弧像素繪製 24×24 網格再 NEAREST 3× 放大）。理由：這 16 枚是純幾何符號，程序化可**逐像素確定、可 diff、可重跑、授權零風險**，且天生滿足 3× 均勻與二值 alpha。備選：PixelLab／ImageGen（須先核條款）。
**v1.1 落地**：`tools/gen_ui_icons.py`（元素 14 檔，已入庫）＋ `tools/recolor_boss_bar.py`（血條三色替換，已入庫）。

> **✅ 重跑順序無關（v1.1 註，2026-12-24 更新 · S2-07 `92e9267` 後）**：三支腳本**任意順序、重複跑皆冪等**、互不破壞 —— `tools/gen_pixel_ui.py` 改為**合併式 manifest**（只刷新它自己的 22 條、保留 `gen_ui_icons.py` 的 14 條 `icon_elem_*`、鍵序不變）＋ `bar_fill_boss.png` 已帶 v1.1 色板時**跳過寫盤**（判據讀 `recolor_boss_bar.SWAP／KEEP`，單一來源）；`gen_ui_icons.py` 只換自己的 14 條；`recolor_boss_bar.py` 冪等（`_archive/2026-12-25_boss-bar/` 原版作 before）。**驗收法**：跑完 `git status --short` 不應多出 `assets/ui/`、`design/ui-export/` 的改動（逐位元組沒變）。<br>〔已作廢的 v1.1 舊注：`gen_pixel_ui.py` 曾整體重寫 manifest（只寫 22 條）並把 `bar_fill_boss.png` 還原成舊色 `#7E6098`／`#46345C`，當時須按 `gen_pixel_ui.py` → `gen_ui_icons.py` → `recolor_boss_bar.py` 順序補跑；後兩支本就可單獨重跑〕

---

## 6. 風險與待確認（v1.1：全部已結案／機構拍板，無待決項）

> **狀態欄說明**：`✅ 已裁定`＝主理人／用戶拍板並已寫入本文；`✅ 已回改`＝授權回改的舊句已落地；`—` ＝ 維持本文預設（無人反對）。

| # | 項 | 內容 | 決定者 | 狀態（v1.1） |
|---|---|---|---|---|
| **R-1** | `art-bible` §8.8 的 E-9 口徑要回改 | 舊句「dead 按 4 幀播（資料驅動幀數，或工程側對該動作 `hframes=4`）」→ 後半不成立（`hframes=4` 會變 1024 寬半幀）。改為「**截可播幀數到 4，`hframes` 留 8**」（`ADR-006` D-6）。 | 主理人授權 | ✅ **已回改**：`art-bible` v2.2 —— §8.5(2) ＋ §8.8 E-9 兩處同源處方都改（見該檔 §8.5(4) 注的逐處清單） |
| **R-2** | `attack_wave` 與 `attack` 位元組相同（C-13） | 併回 1 套（0.25d）或重製（1.0d）？ | 主理人 + 用戶 | ✅ **已裁定 ＝ (a) 併回一套**（0.25d，工程改 `_atlas_texture()` 回退）；`attack_wave` 專屬動作**純可選、列 P2**（§3.5／§4） |
| **R-3** | `art-bible` §8.5 「walk SW 仍派生」被否證（C-15） | 撤銷「SW 原生覆蓋」backlog 條目 | 主理人授權 | ✅ **已回改**：`art-bible` v2.2 撤銷該說法並寫入否證（64 幀互異、與鏡像 SE 平均差 29.85），同源 4 處對齊 |
| **R-4** | 元素圖標符號色 A/B 案 | A＝`#E4ECEF`（本文採用）／B＝元素本色（不跟 LUT） | 用戶 | ✅ **已裁定 ＝ A 案**（§1.8 定稿，B 案存查） |
| **R-5** | 元素「無」（`#F2F2DB`）要不要圖標 | 目前 `Elements.LIST` 只 7 色、HUD 只顯示 7 色 → **不出「無」的圖標**（需要的話用文字「無」即可） | 設計側 | — **維持預設（不出）**；無反對即為結論，不阻塞 |
| **R-6** | 超出 16 枚的 8 枚（盾形 1＋狀態 7）與 5 枚技能圖標 | 不在本輪範圍，需另開卡（A-11／A-12） | 主理人派工 | ⏳ **仍待派工**（Sprint-1 只派了 P0 的 A-1／A-2；A-11／A-12 未開卡，不影響 Sprint-1） |
| **R-7** | `04-ux-spec.md` 尚未落地 | 按鈕字串、圖標在 HUD 的具體位置（左／右對齊）待 UX 規格對齊；本文只定**尺寸、對比、掛載點** | `design-strategist` | ✅ **已解除**：`04-ux-spec.md` 已落盤（769 行）—— §4.3 已把水晶技能鈕徽章改為 `emblem_crystal.png`（96×96，依本文 §1.7）；本文掛載點／尺寸／對比為準 |
| **R-8** | 元素圖標的「兩層檔」對工程的額外成本 | `IconView` 兩張 `TextureRect`（或一個 `HBoxContainer`）；若工程拒絕兩層，退路＝A 案符號直接烘進單檔 | 工程 | ✅ **已裁定 ＝ 兩層 14 檔**（用戶／主理人）：底板 7 ＋ `_glyph` 7；**單層退路作廢**。詳 §1.2 註 |

> **R-8 結案後的合規口徑（取代 v1.0 的「單層/兩層皆可」）**：元素圖標**一律交 14 檔**（7 底板 ＋ 7 `_glyph`）。理由：A 案下兩層雖功能等價於單層，但兩層才留得住「hover 只換符號亮階」與「未來 B 案只重烘符號」兩條路；工程依 §1.2 註的 `IconView`（兩張 `TextureRect` 疊放，`glyph.modulate = Color.WHITE` 寫死）實作。**§1 的「23 檔」為最終檔數，不再有 16 檔版本。**

---

## 附錄 A · 可複跑驗收腳本（Python 3 + Pillow + numpy）

```python
# tools/check_icons_and_h0.py  —— 本規格 §1.6 / §2.2 / §3.1 的量化口徑實作
from PIL import Image
import numpy as np, hashlib, sys

def hexc(rgb): return "#%02X%02X%02X" % tuple(int(v) for v in rgb[:3])

def lum(hexs):
    h = hexs.lstrip('#'); r,g,b = [int(h[i:i+2],16)/255.0 for i in (0,2,4)]
    f = lambda c: c/12.92 if c <= 0.04045 else ((c+0.055)/1.055)**2.4
    return 0.2126*f(r) + 0.7152*f(g) + 0.0722*f(b)

def contrast(a, b):
    la, lb = lum(a), lum(b); hi, lo = max(la,lb), min(la,lb)
    return round((hi+0.05)/(lo+0.05), 2)

def check_icon(path, plate=False):
    im = Image.open(path).convert("RGBA"); a = np.asarray(im)
    res = {}
    res["size"] = im.size
    res["semi"] = int(((a[...,3] > 0) & (a[...,3] < 255)).sum())
    op = a[...,3] == 255
    res["opaque"] = int(op.sum())
    res["colors"] = len({tuple(p) for p in a[op][:, :3]})
    # 3x bake: every 3x3 block uniform
    blk = a.reshape(24,3,24,3,4).transpose(0,2,1,3,4).reshape(24,24,9,4)
    res["bake3"] = bool((blk.max(axis=2) == blk.min(axis=2)).all())
    # safe border: outer 1px (logical) transparent
    res["border_clear"] = bool((a[0:3,:,3]==0).all() and (a[-3:,:,3]==0).all()
                               and (a[:,0:3,3]==0).all() and (a[:,-3:,3]==0).all())
    res["glyph_ratio"] = round(float(op.sum()) / (72*72), 4)
    return res

def check_bar(path):
    a = np.asarray(Image.open(path).convert("RGBA"))
    from collections import Counter
    c = Counter(tuple(p) for p in a.reshape(-1,4))
    top = [(hexc(k), v) for k, v in c.most_common(6)]
    return {"top": top, "semi": int(((a[...,3]>0)&(a[...,3]<255)).sum())}

def frame_md5(im, i, fw):
    fr = im.crop((i*fw, 0, (i+1)*fw, im.size[1]))
    return hashlib.md5(fr.tobytes()).hexdigest()[:8]

def frame_mean(im, i, fw):
    fr = np.asarray(im.crop((i*fw, 0, (i+1)*fw, im.size[1]))).astype(np.float64)
    m = fr[...,3] == 255
    return round(float(fr[...,:3][m].mean()), 1) if m.any() else 0.0

def audit_hero(action, dirs=("S","SE","E","NE","N","NW","W","SW")):
    out = {}
    for d in dirs:
        p = f"assets/sprites/hero_{action}_{d}.png"
        im = Image.open(p).convert("RGBA"); fw = im.size[0] // 8
        md = [frame_md5(im, i, fw) for i in range(8)]
        lm = [frame_mean(im, i, fw) for i in range(8)]
        out[d] = {"unique": len(set(md)), "md5": md, "mean": lm,
                  "peak_pct": round((max(lm)/lm[0] - 1) * 100)}
    return out

if __name__ == "__main__":
    import glob
    for f in sorted(glob.glob("assets/ui/icon_*.png")):
        print(f, check_icon(f))
    print("boss bar:", check_bar("assets/ui/bar_fill_boss.png"))
    for act in ("idle","walk","attack","attack_wave","hurt","dead"):
        r = audit_hero(act)
        print(act, {d: (v["unique"], v["peak_pct"]) for d, v in r.items()})
    # 進階：確認 attack/attack_wave 位元組相同
    for d in ("S","SE","E","NE","N","NW","W","SW"):
        same = open(f"assets/sprites/hero_attack_{d}.png","rb").read() == \
               open(f"assets/sprites/hero_attack_wave_{d}.png","rb").read()
        print("attack==attack_wave", d, same)
```

**目前輸出（本輪實測摘要）**

| 標的 | 結果 |
|---|---|
| 既有 `icon_*.png` ×5 | `size (72,72)`／`semi 0`／`colors 3–10`（不透明像素口徑）／`bake3 True`／`border_clear` 4 過 1 不過（`icon_equip.png`）→ 新圖標門檻與現役一致，安全邊為新增硬規則 |
| `bar_fill_boss.png` | 主色 `#7E6098` ×432／`#46345C` ×208／`#E89E7C` ×128／透明 ×256／`semi 0` |
| `idle` | 8 向 `unique == 1`；`mean` 恆 66.3；`peak_pct 0` |
| `walk` | 8 向 `unique == 8`；`mean` 66.1–67.6 |
| `attack` / `attack_wave` | 各 `unique == 5`；`peak_pct 0`；**8 向 `attack==attack_wave` 全 True** |
| `hurt` | `unique == 5`；`mean 66.3,106.5,118.2,89.1,66.3…`；`peak_pct 78` |
| `dead` | `unique == 4`；`mean 66.3,56.5,39.1,20.7` ×2 |

---

## 附錄 B · 本輪新增的數字（供他文引用）

| 量 | 值 | 出處 |
|---|---|---|
| 底板 `#17212B` vs 苔綠 `#52624E` | 2.50（＜3 → 需板緣） | §1.2 |
| 板緣 `#9FB3C8` vs 苔綠／面板／`#34434B`／底板 | **3.03／8.47／4.76／7.57** | §1.2 |
| 符號 `#E4ECEF` vs 底板 `#17212B` | **13.61** | §1.2 |
| 品級 5 色 vs 面板 | 13.17／10.51／7.37／**6.46**／11.03 | §1.3 |
| tier 3 色 vs 卡內底 `#1C2833` | 10.83／6.06／9.07 | §1.4 |
| `#C86A54`（danger）vs `#17212B` | 4.38 | §1.5 |
| Boss 血條改後 `#9A78B8` vs `#17212B` | 4.46；vs `#E4ECEF` 3.05 | §2.2 |
| 暗階 `#5B466F` vs `#17212B` | 1.98（裝飾） | §2.2 |
| 舊主體 `#7E6098` vs `#17212B` | **3.11**（v1.1 更正；原稿誤記 3.86） | §2.4 |
| `hurt` 逐幀 mean RGB（SE） | 66.3 / 106.5 / 118.2 / 89.1 / 66.3×4 → **+61% / +78% / +34%**；8 向峰值 **+78%～+83%** | §3.2 |
| `dead` 逐幀 mean RGB（SE） | 66.3 / 56.5 / 39.1 / 20.7 ×2 | §3.3 |
| `walk` SW vs 鏡像 SE 平均差 | **29.85**（`E↔W` 22.10、`NE↔NW` 24.36） | §3.6 |
| `attack` ↔ `attack_wave` | 8 向**位元組相同** → 48 表實際 40 張唯一圖 | §3.5 |

---

## 附錄 C · 引用清單（本文讀過並引用的檔案）

`docs/studio/02-art-bible-v2.md`（**v2.2**：§1.4.1/§1.5/§2.7/§2.8/§3.2/§3.3/§3.4/§5.3/§6.4/§8.5/§8.8）·`docs/studio/03-accessibility-spec.md` v1.1（§4 I-07/I-08/I-09/I-11、§5.6、§6.3、附錄 B/C）·`docs/studio/04-ux-spec.md`（§4.2 對比數字、§4.3 技能鈕徽章、§4.7 閃光關通則）·`docs/studio/03-architecture.md`（§1.2、§7.1）·`docs/studio/adr/ADR-006-m7-m9-interface-hooks.md`（D-3/D-6/D-7、A-1/A-2、I-27/I-32）·`docs/studio/gdd/crystal-active-skills.md`（§3.4、§4.4 R-2）·`design/art-asset-register.md`·`design/assets-inventory.md`·`assets/ui/manifest.json`·`scripts/elements.gd`（`:7-18, :49-50`）·`scripts/equipment.gd`（`:7-12`）·`scripts/cards.gd`（`:5`）·`scripts/hud.gd`（`:73, :126, :132, :135, :274`）·`scripts/inventory_panel.gd`（`:190-191`）·`scripts/card_panel.gd`（`:70-72, :88-93`）·`scripts/loadout_panel.gd`（`:120`）·`scripts/enemy.gd`（`:61, :132-135, :153-181, :197-201, :861`）·`scripts/art.gd`（`:10-12`）·`scripts/hero.gd`（`:9, :16, :306-309, :479-485, :650`）·`scripts/hero_rig.gd`（`:326-346, :378-385`）·`scripts/guard_soldier.gd`（`:124`）·`scripts/ui_theme.gd`（`:125-126, :254-262`）·`assets/sprites/hero_{idle,walk,attack,attack_wave,hurt,dead}_<DIR>.png`（48 檔）·`assets/ui/icon_*.png`（5 檔）·`assets/ui/bar_fill_boss.png`。
