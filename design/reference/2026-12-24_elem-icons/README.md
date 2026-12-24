# 2026-12-24 · 元素圖標 14 檔（A-1）

- **規格**：`docs/studio/04-asset-spec.md` **v1.1** §1.1／§1.2／§1.6（16 枚 ＝ 23 檔中的**元素 14 檔**）
- **生產**：`tools/gen_ui_icons.py`（自繪程序生成，可重跑、無 RNG、無第三方素材）
- **裁定**：**R-4 ＝ A 案**（符號固定 `#E4ECEF`）、**R-8 ＝ 兩層 14 檔**（底板 ＋ `_glyph`）

## 三件套狀態（`02-art-bible-v2.md` §3.3 入庫門禁）

| # | 件 | 位置 | 狀態 |
| --- | --- | --- | --- |
| 1 | 量化 QA | `QA.json`（本目錄） | ✅ 完成（14/14 逐檔） |
| 2 | 對照圖 | `design/ui-export/icon_elem_contact.png`（底板／符號／三背景疊合，7 列 × 6 欄） | ✅ 完成 |
| 2b | **實機合成圖** | `inengine_*.png`（1600×900，圖標在真實 HUD／出戰面板） | ⏳ **待工程掛載後補**（`04-asset-spec.md` §1.7 掛載點：`hud.gd:126`、`loadout_panel.gd:120`） |
| 3 | 登記 | `design/art-asset-register.md`（2026-12-24 段）、`assets/ui/manifest.json`（+14 條目，現 36） | ✅ 完成 |
| 4 | 回退備份 | —（新增檔，無改造前版本；重跑腳本即可重建） | — 免 |

## 逐檔實測（`QA.json` 摘錄）

| 檔 | 尺寸 | semi | opaque | 色數 | 色 | 3× 均勻 | 安全邊 | 符號面積比 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `icon_elem_{7}.png`（底板 ×7，7 檔逐位元組相同） | 72×72 | 0 | 4,248 | 3 | `#090E13`／`#17212B`／`#9FB3C8` | ✅ | ✅ | — |
| `icon_elem_wind_glyph.png` | 72×72 | 0 | 414 | 1 | `#E4ECEF` | ✅ | ✅ | 7.99% |
| `icon_elem_fire_glyph.png` | 72×72 | 0 | 1,170 | 2 | `#E4ECEF`／`#FFFFFF` | ✅ | ✅ | 22.57% |
| `icon_elem_ice_glyph.png` | 72×72 | 0 | 576 | 2 | 同上 | ✅ | ✅ | 11.11% |
| `icon_elem_thunder_glyph.png` | 72×72 | 0 | 648 | 2 | 同上 | ✅ | ✅ | 12.50% |
| `icon_elem_poison_glyph.png` | 72×72 | 0 | 648 | 2 | 同上 | ✅ | ✅ | 12.50% |
| `icon_elem_light_glyph.png` | 72×72 | 0 | 504 | 2 | 同上 | ✅ | ✅ | 9.72% |
| `icon_elem_dark_glyph.png` | 72×72 | 0 | 1,017 | 2 | 同上 | ✅ | ✅ | 19.62% |

附加門檻（本批新增）：**符號不越板**——7 檔 `glyph_outside_plate_px == 0`（符號層落在底板不透明區內的像素數 100%）。門檻＝§1.6 #7 符號面積 ≥6%；最緊的一檔是 wind 7.99%。

## 對比（WCAG 2.2，實際量測用色）

| 前景／背景 | 值 | 門檻 |
| --- | --- | --- |
| 符號 `#E4ECEF` on 底板 `#17212B` | **13.61** | ≥3 ✅ |
| 板緣 `#9FB3C8` on 苔綠 `#52624E` | **3.03** | ≥3 ✅ |
| 板緣 on 面板 `#0D161F` | **8.47** | ≥3 ✅ |
| 板緣 on `#34434B` | **4.76** | ≥3 ✅ |
| 板緣 on 底板 `#17212B` | **7.57** | — |
| 底板 `#17212B` on 苔綠 | 2.50 | ＜3 → 所以需要板緣（§1.2） |

## 重跑（順序無關 · S2-07 `92e9267` 後）

三支腳本**任意順序、重複跑都冪等**、互不破壞：
- `tools/gen_pixel_ui.py`：**合併式 manifest**（只刷新自己那 22 條，保留本批 14 條 `icon_elem_*`、鍵序不變）＋ `bar_fill_boss.png` 已帶 v1.1 色板則**跳過寫盤**（判據讀 `recolor_boss_bar.SWAP／KEEP`，單一來源）。
- `tools/gen_ui_icons.py`：只換自己的 14 條 manifest（本批生成器；輸出 14 張 PNG ＋ 聯繫表 `design/ui-export/icon_elem_contact.png`）。
- `tools/recolor_boss_bar.py`：冪等（以 `_archive/2026-12-25_boss-bar/` 原版作 before；已改色則不二次改）。

**驗收法**：跑完任意一支或全部 → `git status --short` 不應多出 `assets/ui/`、`design/ui-export/` 的改動（= 逐位元組沒變）。

〔2026-12-24 舊踩坑筆記（S2-07 前，已失效）：`gen_pixel_ui.py` 曾整體重寫 manifest（只寫 22 條）＋把 `bar_fill_boss.png` 還原成舊色 `#7E6098`／`#46345C`，重跑它會靜默吃掉本批 14 條 manifest 與血條改色；當時順序為 `gen_pixel_ui.py` → `gen_ui_icons.py` → `recolor_boss_bar.py`。〕

## 未完成 / 待他人

1. ~~**`*.png.import` 未產生**~~ → **已解決**：engineering-lead 於 Sprint-1 收尾跑了 `godot --headless --import`，14 個 `.import` 與 `.godot/imported/*.ctex` 均已生成（本檔更新時 14/14 齊全）。本批交付時刻意不代跑，避免動到 `.godot/` 與他人未提交狀態。
2. **實機合成圖**（三件套 #2b）：等 `hud.gd:126` 等掛載點接上後補拍，需由工程或下一次美術回歸產出。
3. **圖標其餘 9 枚**（品級 5／tier 3／危險度 1）不在本批：`04-asset-spec.md` §4 的 A-3～A-6（P1）。
