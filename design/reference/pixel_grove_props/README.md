# pixel-grove 道具接入记录（2026-12-24）

來源：<https://github.com/goemon-labs/pixel-grove>（CC0 1.0，可商用、免署名）。
素材由 `collection/{batch}-iso.js` 以 Node + `@napi-rs/canvas` 離線導出，再經 `recolor_lib.py` 調色、限色與對齊畫布。

## 預覽
- `props_sheet.png` — 15 件產物一覽（標註接入位置與散佈權重）
- `diorama_preview.png` — 專案地磚 + 新舊素材同框合成（驗證尺度、錨點、色調）

## 規格
| 類別 | 畫布 | 縮放 | 地面線 | 錨點 | 限色 | 透明 |
|---|---|---|---|---|---|---|
| 小物 | 128×128 | 1x | y=123 | (64,120) | ≤24 | 0/255 硬邊 |
| 遺跡結構 | 192×192 | 2x（最近鄰） | y=187 | (96,184) | ≤24 | 0/255 硬邊 |

與 `assets/terrain/objects/` 既有素材完全一致；每張 PNG 均附對應 `.import`（uid 唯一、md5 路徑自洽）。

## 調色配方（對齊專案色板）
- 石（遺跡結構）：降飽和→冷青偏 → 通道分級 `(0.72, 1.00, 1.10)` → 不透明區平均亮度歸一到 **0.29**（對齊 `ruin_arch` 44/62/69、`rock_wall` 51/72/79）
- 石（小物）：分級 `(0.76, 1.00, 1.08)`，平均亮度 **0.40**（對齊 `pillar_b` 91/113/119）
- 木：`(0.96, 1.00, 1.02)`，平均亮度 **0.35**、飽和度 ~0.29（對齊 `log_a`）
- 火 / 發光體：保留約 55% 原始飽和度，平均亮度 0.33
- 所有類別：近黑像素（lum < 42）統一拉到 `#17212B` 夜幕墨色；`MEDIANCUT` 24 色、無抖色

## 接入位置
| 檔案 | 系統 | 說明 |
|---|---|---|
| `glowing_mushroom.png`、`stump.png` | `SCATTER_OBJECTS` tag `wood` | 林間散佈，僅林地／高密度區 |
| `rock.png`、`signpost.png` | `SCATTER_OBJECTS` tag `any` | 荒野與分區皆可出現 |
| `stonelantern.png`、`torch.png`、`crate.png`、`barrel.png`、`gravestone.png` | `SCATTER_OBJECTS` tag `ruin` | 新增分區過濾：僅 `kind == "ruins"` 分區生成 |
| `campfire.png` | `LANDMARK_PROPS.grove` | 林地空地營火 |
| `stone_arch.png`、`mossy_wall.png`、`stone_column.png` | `LANDMARK_PROPS.ruin` | 遺跡拱門群（192 2x） |
| `signpost.png` | `LANDMARK_PROPS.plateau` | 高地路標 |
| `well.png` | `LANDMARK_PROPS.settlement` + 地標 `settlement_well` | 聚落水井（聖域廣場邊緣 `[4,14]`，anchor 96,184） |
| `stone_bridge.png` | `LANDMARK_PROPS.bridge` + 地標 `creek_bridge` | 溪流石橋（`[48,2]`）：由 2x 原件沿橋軸接長為 340×206 以覆蓋 5 格木橋地磚，anchor 170,100 |

## 重跑（管線已落 `tools/`，2026-12-24 更新）
```bash
python tools/pixel_grove_props/build_props.py --verify   # 重建 → .tmp_eval/pixel_grove_rebuild/ 並與 live 比 md5（15/15 byte-identical）
python tools/pixel_grove_props/qa_props.py               # 逐檔 QA → 寫本目錄 QA.json
python tools/pixel_grove_props/build_props.py --out assets/terrain/objects --skip-import   # 原地重寫（必須 --skip-import）
```
- 輸入：`assets/_source/pixel_grove_iso/*_iso.png`（15 張上游匯出**已入倉**）；只需 Pillow + numpy。
- 上游匯出步驟（`runner.js`，需 Node + `@napi-rs/canvas` + 上游 `collection/`）**不在倉內可跑**（collection 未 vendored）→ 可重建邊界寫在 `tools/pixel_grove_props/README.md`。
- **勿覆寫 live `.import` 的 uid**（Godot 首匯會改寫 uid，腳本算出的與 live 不同）→ 原地重寫一律 `--skip-import`。
- `diorama.py`（本目錄 `diorama_preview.png`／`props_sheet.png` 的合成腳本）與 `build_hi_pack.py` 仍留在 `.tmp_eval/pixel_grove/`（gitignored），**未搬入 `tools/`**，不屬 15 件主線重建路徑。

## QA（`QA.json`，2026-12-24）
**14/15 pass**。逐檔檢查：尺寸／alpha 二值（semi 0）／色數 ≤24／最外 1px 安全邊／地面接合（最低不透明列 = 122 或 186）／`.import` 齊且 `source_file` 相符／與重建結果 md5 一致。
- 過關 14 檔：色數 6（`gravestone`、`stone_column`）～20（`well`），opaque 1,409（`torch`）～12,504（`well`）。
- **未過 1 檔：`stone_bridge.png`** — `border_clear=false`（340×206 恰為 sprite bbox，四邊無 1px 透明留白）、`ground_sits=null`（非 128/192 標準畫布，不落地）。其餘項目全過（二值 alpha、10 色、`.import`、重建一致）。技術影響：nearest filter ＋ mipmaps off ＋ 不進 tile atlas → 無取樣溢色風險。**主理人裁定（2026-12-24）＝ ① 接受為書面例外（不重生）**：bbox 貼邊是設計使然（`stone_bridge` 是疊在 5 格橋面地磚上的 overlay）；最近鄰 ＋ 無 mipmap ＋ 不進 atlas → 無溢色風險，屬「統一規格」合規項而非可見缺陷；改 342×208 需連動 `forest_battlefield.gd`／`asset_specs.json`／anchor，收益為零。**本例外僅限此 1 檔**（其餘 14 檔仍照「最外 1px 透明」規格執行）；QA 已記 Q-13／CONCERNS-1 並關閉（同 `design/art-asset-register.md`「已知不達標」列）。

## Hi-Bit 後續主題素材包
- 位置：`assets/_standby/pixel_grove_hi_bit/`（受 `assets/_standby/.gdignore` 保護，不進 Godot 匯入、不增加 1.0 森林執行開銷）
- 內容：`sprites/` 50 張 Hi-Bit 原圖 + `catalog.json`（逐件對應 `theme-roadmap.md` 1.1／1.2／2.0–8.0 主題與角色定位）+ `hi_bit_sheet.png`
- 重跑：`cd .tmp_eval/pixel_grove && python build_hi_pack.py`
- 原則：Hi-Bit 為正面 3/4 視角且像素密度不同，**不直接混入森林 1.0**；啟用主题時先定視角、調色至該主題色盤、統一像素密度與錨點，再單件驗收（詳見包內 README）。
