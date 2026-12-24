# pixel_grove_props — 15 件補充道具的可重建管線

`assets/terrain/objects/` 的 15 件補充道具（pixel-grove 調色版）之重建與 QA 工具。
上游素材：<https://github.com/goemon-labs/pixel-grove>（**CC0 1.0**，可商用、免署名）。

## 檔案

| 檔案 | 角色 | 依賴 |
|---|---|---|
| `build_props.py` | **主入口**：`assets/_source/pixel_grove_iso/*_iso.png` → `assets/terrain/objects/*.png`（裁 bbox → 調色 → MEDIANCUT ≤24 色 → 2x 最近鄰 → 貼畫布；`stone_bridge` 再沿橋軸接長） | Python 3 + `Pillow` + `numpy` |
| `recolor_lib.py` | 調色／限色庫（`recolor()`、`quantize()`），`build_props.py` 以 `import recolor_lib` 直接引用（**不經子目錄執行路徑**） | 同上 |
| `qa_props.py` | 逐檔 QA：尺寸／二值 alpha／色數／最外 1px 安全邊／地面接合 y／`.import`／與重建結果 md5 一致 → 寫 `design/reference/pixel_grove_props/QA.json` | 同上（並需先有重建目錄，`rebuild_identical` 才會有值） |
| `runner.js` | **上游匯出器（步驟 1）**：`collection/*.js` → `out/iso/*_iso.png` | **Node + `@napi-rs/canvas`（見 package.json）** |
| `package.json` | 步驟 1 的 npm 依賴清單（`@napi-rs/canvas ^1.2.1`） | — |

## 兩步管線與「可重建」邊界

```
(1) 上游匯出  [需要 node，倉內不可跑]
    pixel-grove 上游 repo 的 collection/*.js  ──runner.js──▶  *_iso.png (440 張)
                                                              │
                                       其中 15 張已入倉：assets/_source/pixel_grove_iso/
                                                              ▼
(2) 調色 + 貼畫布  [只需 Pillow，完全可在倉內重建]
    assets/_source/pixel_grove_iso/*_iso.png ──build_props.py──▶ assets/terrain/objects/*.png
```

- **步驟 2 屬 B 可重建（已驗證）**：`python tools/pixel_grove_props/build_props.py --verify` → `verify: 15/15 byte-identical with assets/terrain/objects`。
- **步驟 1 不在倉內可跑**：`runner.js` 讀 `tools/pixel_grove_props/collection/*.js`，而**上游 collection 未隨倉庫提供**（CC0 但沒 vendored）；且需 Node + `@napi-rs/canvas` 原生模組。要重跑步驟 1：自行 clone 上游，把 `collection/` 放到 `tools/pixel_grove_props/collection/`、`npm i`，再 `node runner.js`。
- 因此本批的**重建邊界**就寫在步驟 1/2 之間：**輸入 15 張 `*_iso.png` 已在倉（C 類來源素材）→ 步驟 2 可離線重現與 live 逐位元組相同的 15 棵 PNG**。若連上游匯出也要能重跑，需另立卡把上游 `collection/` vendored 進 `assets/_source/`。

## 用法

```bash
# 重建到預設輸出（.tmp_eval/pixel_grove_rebuild/，不動 live 檔）
python tools/pixel_grove_props/build_props.py

# 重建後逐檔比對 live 的 md5
python tools/pixel_grove_props/build_props.py --verify

# 逐檔 QA → 寫 design/reference/pixel_grove_props/QA.json（先跑上面一步）
python tools/pixel_grove_props/qa_props.py

# 原地重寫（謹慎：見下方 uid 警告）
python tools/pixel_grove_props/build_props.py --out assets/terrain/objects --skip-import
```

參數：`--src`（預設 `assets/_source/pixel_grove_iso`）／`--out`（預設 `.tmp_eval/pixel_grove_rebuild`）／`--verify`／`--skip-import`。

### ⚠ 兩個必讀警告

1. **不要覆寫 live 的 `.import`**：腳本寫出的 `.import` 用 `make_uid("propgrove:"+name)`（md5→36 字元表取前 12）；但 Godot 首次匯入後會**改寫 uid**，live 檔的 uid 與腳本輸出的不一致。要原地重寫時一律加 `--skip-import`（只寫 PNG，保留 Godot 指派的 uid）。
2. **`stone_bridge.png` 不是原尺寸**：live 是 340×206（由 192×192 的 sprite bbox 120×94 沿橋軸 `stretch_along_axis(c0=60, band=4, k=56)` 接長，覆蓋 `[48,2]` 的 5 格木橋地磚），`build_props.py` 已重現這段（最早是 eval 期的一次性 inline 腳本 `bridge_stretch_k56.png`）。重建時不要「還原」成 192×192。

## 管道常量（與 `docs/studio/02-art-bible-v2.md` §3.2.1 一致）

| 類別 | 畫布 | 縮放 | 地面線 | 錨點 | 透明 | 限色 |
|---|---|---|---|---|---|---|
| 小物（10 件） | 128×128 | 1x | 最低不透明列 = 122（ground y=123） | (64,120) | 0/255 硬邊 | ≤24 |
| 遺跡結構（4 件） | 192×192 | 2x NEAREST | 最低不透明列 = 186（ground y=187） | (96,184) | 0/255 硬邊 | ≤24 |
| `stone_bridge` | 340×206（特例） | 2x 後接長 | 不適用（不落地，疊在橋面） | (170,100) | 0/255 硬邊 | ≤24 |

調色參數在 `build_props.py` 的 `STONE_RUIN` / `STONE` / `WOOD` / `FIRE` 四組（數值與配方說明見 `design/reference/pixel_grove_props/README.md`）。

## 本次 QA 結果（2026-12-24）

`design/reference/pixel_grove_props/QA.json`：**14/15 pass**。
- 14 檔全過：尺寸、二值 alpha（semi 0）、色數 6–20、最外 1px 透明、地面接合、`.import` 齊且 `source_file` 相符、重建 md5 一致。
- **`stone_bridge.png` FAIL**：`border_clear=false`（340×206 恰為 sprite bbox，四邊無 1px 留白）、`ground_sits=null`（非 128/192 標準畫布，不落地）；其餘項目（二值 alpha、10 色、`.import`、重建一致）全過。
  技術影響評估：`default_texture_filter=0`（最近鄰）＋ `.import` 的 `mipmaps/generate=false`＋ 不走 tile atlas，**無取樣溢色風險**；1px 留白屬「所有地表物件統一規格」的合規項，不是可見缺陷。**已裁定 ①（2026-12-24）接受為書面例外、不重生**（見 `design/reference/pixel_grove_props/README.md` §QA 與 `design/art-asset-register.md`「已知不達標」列；下一節「未搬入的工具」非裁定內容）。

## 未搬入的工具（仍留在 `.tmp_eval/pixel_grove/`，gitignored）

| 原腳本 | 用途 | 為何沒搬 |
|---|---|---|
| `diorama.py` | 合成 `design/reference/pixel_grove_props/diorama_preview.png`、`props_sheet.png` | 一次性預覽產物，依賴 eval 期目錄佈局（`.tmp_eval` 內）與已移除的實驗檔案；預覽圖本身已入 `design/` 供查閱 |
| `build_hi_pack.py` | 產生 `assets/_standby/pixel_grove_hi_bit/`（50 張 Hi-Bit 原圖 + `catalog.json` + `hi_bit_sheet.png`） | 屬 Sprint-2+ 主題包的離線備料，非 1.0 森林執行資產；待啟用主題時再正式化（目前包內已有 `catalog.json` 記錄逐件對應） |

> 兩支都**不在 15 件主線資產的重建路徑上**：`build_props.py` 單獨即可重現全部 15 棵 PNG。
