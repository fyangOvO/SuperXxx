# ADR-001 · 渲染與顯示基線

- 狀態：**已接受（Accepted）** · 2026-12-24
- 決策者：engineering-lead（程基岩）　·　上游：`docs/studio/02-art-bible-v2.md` §2.8「環境」、`docs/studio/01-design-baseline.md` §2.1
- 影響檔案（唯讀參考，本輪不動）：`project.godot`、`export_presets.cfg`、`assets/**/*.import`
- 關聯：`ADR-002`（英雄顯存）、`ADR-004`（素材管線）、`03-architecture.md` §9

---

## 1. 上下文

本專案是 **2D 像素風塔防**：全部內容為 `CanvasItem`（`Sprite2D`／`AnimatedSprite2D`／`TileMapLayer`／自繪 `_draw()`，如 `scripts/sprite_stack.gd:44-64`）＋ 一個 `canvas_item` shader（`scripts/ui_transition.gd:6-30`）。無 3D 節點、無 3D 物理、無 GI／SSAO 需求。

基線提交前存在一處**自相矛盾的設定**：
- `project.godot:9` `config/features=PackedStringArray("4.7", "Forward Plus")`
- `project.godot:34` `renderer/rendering_method="gl_compatibility"`

`config/features` 是編輯器用來判斷「專案以哪個渲染後端建立」的標記；標成 `Forward Plus` 而實際走 `gl_compatibility`，會讓編輯器在匯入／建立資源時按 Forward Plus 路徑提示，並使新加入的節點預設值與實際後端不一致。Task #3 已修正為 `gl_compatibility`（`git diff` 可查）。

實測現況（2026-12-24）：
- 視口 `1600×900`、`window/stretch/mode="canvas_items"`（`project.godot:27-29`）
- `textures/canvas_textures/default_texture_filter=0`（nearest，`project.godot:33`）
- `environment/defaults/default_clear_color=Color(0.09, 0.12, 0.16, 1)`（`project.godot:36`）
- 導出預設：`texture_format/s3tc=true`、`bptc=false`、`etc=false`、`etc2=false`（`export_presets.cfg:26-29`）
- 實際貼圖匯入參數（抽樣 `assets/tower/tower_top_4dir.png.import`、`assets/sprites/hero_idle_SE.png.import`）：`compress/mode=0`（Lossless）、`vram_texture: false`、`mipmaps/generate=false`、`process/fix_alpha_border=true`、`detect_3d/compress_to=1`

---

## 2. 決策

**D-1 渲染後端固定為 `gl_compatibility`**，並讓 `config/features` 與之對齊（已完成，見 §3 變更記錄）。
**D-2 視口 1600×900 ＋ `canvas_items` 伸展**，不改整數縮放比例；像素密度靠素材原生尺寸（英雄 4× 密度，`art-bible-v2.md` §2.1.1）保證。
**D-3 全域預設濾鏡 = nearest（`default_texture_filter=0`）**；所有動態建立的 `Sprite2D`／`AnimatedSprite2D` 仍顯式設 `CanvasItem.TEXTURE_FILTER_NEAREST`（`crystal.gd:77,89,101`、`tower.gd:43,64`、`sprite_stack.gd:24`）→ 雙保險。
**D-4 保留 `s3tc=true` 作為導出能力旗標，但明確認知：現況所有已匯入貼圖 `compress/mode=0` + `vram_texture:false`，s3tc 實際上未生效**；顯存預算必須按**未壓縮**計（4096×576 RGBA ≈ 9.4 MB／張），不得引用「s3tc 後 ≈2.4 MB」當作現況。
**D-5 禁止 mipmap、禁止非整數縮放、PNG 與 `.import` 同時提交**（沿用 `art-bible-v2.md` §2.8「導入」列，且 `.import` 實測 `mipmaps/generate=false`）。

---

## 3. 變更記錄（Task #3 已落地，非本輪）

```diff
--- a/project.godot
+++ b/project.godot
@@ -6,7 +6,7 @@
 run/main_scene="res://scenes/cover.tscn"
-config/features=PackedStringArray("4.7", "Forward Plus")
+config/features=PackedStringArray("4.7", "gl_compatibility")
```

其他基線數值（1600×900、canvas_items、default_texture_filter=0、s3tc）**未變更**。

---

## 4. 備選方案與取捨

| 方案 | 優點 | 缺點 | 為何不選 |
|---|---|---|---|
| **A. `gl_compatibility`（採用）** | OpenGL ES 3.0／WebGL 2 後端；老 GPU、內顯、Steam Deck、遠端桌面與無 Vulkan 環境都能跑；2D canvas shader 全支援（`ui_transition.gd` shader 實測可跑）；headless 無關 | 無 Forward+ 的 2D 全域光照／HDR／SSAO；部分 3D 與 GPUParticle 特性缺失或降級 | — |
| B. `Forward Plus`（Vulkan） | 2D HDR、全域光、較新特效 | 對純 2D 像素無收益；Vulkan 驅動相容性風險（Steam 老機／虛擬機）；與既有素材（nearest、lossless、無 mipmap）完全無關 | 收益為零，風險非零 |
| C. `mobile`（Vulkan Mobile） | 介於兩者 | 同樣需 Vulkan；2D 無差異 | 同上 |
| D. 保留矛盾設定（只改 `rendering_method`，不動 `features`） | 零改動 | 編輯器行為與後端不一致；新資源預設值漂移 | 基線必須自洽 |

**為何不啟用 `s3tc` 的真實 VRAM 壓縮（改 `.import` 的 `compress/mode` 為 VRAM Compressed）**：
1. 像素素材（≤72 色、alpha 二值）在 BC1/BC3 下會產生色塊與 alpha 邊緣破損，直接違反 `art-bible-v2.md` §2.1.5「真透明 RGBA、alpha 二值、無疊影」門禁；
2. 現況 `compress/mode=0` 是**刻意**的（`vram_texture:false`），且 hero 48 表 3.8 MB（實測 `art-bible-v2.md` §2.9）遠低於顯存風險線；
3. 真正需要的是**減少常駐張數**（見 ADR-002），不是壓縮單張。

---

## 5. 後果

### 5.1 正面
- 後端與 `config/features` 自洽，編輯器／執行期行為一致；headless 驗證（本輪實跑退出碼 0、無 SCRIPT ERROR）與桌面行為同源。
- 保留面向老硬體的相容性，符合「Windows Desktop / Steam」目標（`art-bible-v2.md` §2.8 環境列）。
- 顯存口徑校正為未壓縮（9.4 MB／英雄表）後，ADR-002 的「同時只常駐當前主題英雄 + 按需加載」條件才具備正確約束力。

### 5.2 負面／代價
- 放棄 2D HDR 與 Forward+ 光效；若日後要做高動態範圍 2D 光暈，需在 `gl_compatibility` 下用 canvas shader 近似（現有 `Fx` 程序化 quad 已是此路線，`fx.gd:195-316`）。
- `s3tc=true` 成為**無效旗標**（保留但不生效），文件須持續標明，避免後人誤以為已壓縮。

### 5.3 不變量（納入控制清單）
- **I-1** `project.godot` 的 `config/features` 必須與 `renderer/rendering_method` 同義（皆為 `gl_compatibility`）。
- **I-2** `textures/canvas_textures/default_texture_filter=0` 不得改為 1/2/3。
- **I-3** 任何新素材的 `.import` 必須 `mipmaps/generate=false`、`compress/mode=0`；不得為省記憶改 VRAM 壓縮。
- **I-4** 新建立的可視節點必須顯式 `texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST`。
- **I-5** 縮放一律整數或 `canvas_items` 伸展；不得引入 `stretch/mode="viewport"`（會使 1600×900 的 HUD 字階失效）。

---

## 6. 知識缺口（誠實標記）

本 ADR 對 Godot 4.7 的以下行為**未在本機實測**，不作為承諾，僅列為待驗證：
1. `gl_compatibility` 在 4.7 對 `GPUParticles2D` 的支援程度（現況 `Fx` 全為 `Sprite2D` 程序化 quad，未使用 GPUParticles，故無阻塞）。
2. `s3tc=true` 在「無任何 VRAM 壓縮素材」時對最終 `.pck` 體積與載入時間的實際影響（推測為 0，未量測）。
3. `canvas_items` 在非 16:9 視窗（如 16:10、21:9）的 HUD 錨點行為——由 `ui_probe`／`desktop_visual_probe` 覆蓋 1600×900 一種解析度，其他比例未測。

---

## 7. 驗收

- [ ] `grep -n 'config/features' project.godot` 輸出 `PackedStringArray("4.7", "gl_compatibility")`。
- [ ] `grep -n 'rendering_method' project.godot` 兩行皆 `gl_compatibility`。
- [ ] `grep -n 'default_texture_filter' project.godot` 為 `0`。
- [ ] 抽樣 3 個新素材 `.import`：`mipmaps/generate=false`、`compress/mode=0`。
- [ ] `godot --headless --quit` 無 `SCRIPT ERROR`；桌面實跑（`--position -3000,-3000` 或正常人眼）畫面像素密度無模糊。

---

*ADR-001 為 STAGE3-ARCH（Task #8）產出。本輪只寫文件，未修改 `project.godot`／`export_presets.cfg`／`assets/`。*
