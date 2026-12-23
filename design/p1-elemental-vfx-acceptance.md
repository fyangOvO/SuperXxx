# P1 元素 VFX 驗收與接入報告（七元素 · 彈道 + 命中 = 14 套）

- 日期：2026-12-21
- 素材來源：`C:\Users\11265\Doubao\chats\2026-12-18\new-chat-2\art_delivery\p1`（程序化高精度像素流水線）
- 對應提示詞：`design/prompts-p1-elemental-vfx.md`
- 結論：**驗收 PASS。14 套全部落地工程、註冊清單、替換佔位；Godot 4.7.2 P1 專項探針 59/59，戰鬥閉環與基線一致（27 PASS，2 項 UI 面板 FAIL 為既有問題，與本包無關）。**

---

## 1. 交付清單與落地位置

| 組別 | 來源 | 工程落地 | 數量 |
|---|---|---|---|
| 元素彈道 | vfx/{wind,fire,ice,lightning,poison,holy,dark}_shot.png | `assets/fx/*.png` | 7 |
| 元素命中 | vfx/{...}_impact.png | `assets/fx/*.png` | 7 |
| VFX 清單 | vfx/manifest.json（14 effects + element_palette） | `data/vfx/manifest.json`（合併，14→28 effects） | — |

合計 14 張 PNG。manifest 合併後共有 28 個特效（P0 的 14 + P1 的 14），全部 path 指向的檔案存在。

## 2. 獨立複測（不採信生成方自報）

腳本：`tools/verify_p1_assets.py`（可重跑），原始數據 `design/p1_assets_verify.json`。
做法（兩處刻意與生成方 verify.py 對齊口徑，均為獨立實作）：
- **色票**：從 `elements.gd` COLORS **獨立換算** 7 元素主色 HEX，用 `make_ramp` 公式重建 9 階，再加入 wine 梯與 P0 基礎梯全表（`Pal1` 繼承 `Pal0`），構成允許色票集合——逐幀查越界。主色 HEX 同時核對「manifest 自述 == elements.gd 換算值」。
- **幀姿態**：RGBA 四通道逐像素比較（冰晶為「形狀不變、內部色階滑動」，只比 alpha 形狀會誤判）。

| 組別 | 數量 | 色數實測（預算） | 同色相鄰率最低 | 孤立像素最高 | alpha | 色票越界 | 主色核對 |
|---|---|---|---|---|---|---|---|
| 元素彈道 | 7/7 | 5–9 (≤40) | 0.594 | 0.61% | 二值 | 0 | 7/7 與 elements.gd 一致 |
| 元素命中 | 7/7 | 5–8 (≤40) | 0.600 | 0.57% | 二值 | 0 | 7/7 與 elements.gd 一致 |

- 尺寸/幀數：shot = 64×64×6 = 384×64、impact = 96×96×6 = 576×96，全數相符
- 幀姿態：14 套最小兩兩差異率 0.086（ice_shot，設計使然）~0.941，全部 ≥ 0.06
- 彈道方向：7 套全部鼻端在右、尾跡在左；質心漂移 ≤1.54px、寬/高差 ≤3.6%
- **全部 14 項 PASS，0 表外色**

### 兩處設計豁免（已獨立核實，非抖動/複製幀）
1. **holy_impact 質心漂移 25.17px**：逐幀數據顯示 ymax 恆為 90（地面輝光錨點固定）、水平質心 x=47.4–48.2（漂移 <1px）、cy 隨光柱升起 74→49→58 再回落——符合「聖光柱由下而上」設計，引擎內用地面錨點 (0.5,0.86) 補償。
2. **ice_shot 幀差異 0.086**：六角冰晶緩慢自轉、切面高光沿脊滑動，5 切面姿態各異，非複製幀。

## 3. 引擎內接入

改動的源文件（回退點：`route-b-p1-pre-assets` tag）：

| 檔案 | 改動 |
|---|---|
| `scripts/projectile.gd` | 新增 `ELEMENT_KEY` 中文→key 映射；彈道由 Polygon2D 改為 `AnimatedSprite2D` 播 `{element}_shot`，`_face_velocity()` 按**螢幕空間**速度方向（`Iso.to_screen(velocity).angle()`）旋轉；命中新增 `_play_hit_fx()` 優先播 `{element}_impact`（holy 用地面錨點），未註冊回落 `Fx.impact`；戰鬥數值/命中判定/元素狀態/暗吸血零改動 |
| `scripts/fx.gd` | 加法式擴充：`get_effect_frames()` getter 供投射物借用已註冊 frames（manifest 只解析一次）；`register_sprite_sheet` 存 frame_size；`play_sprite_effect` 新增可選 `anchor` 參數（預設 0.5/0.5 向後相容），按 anchor 補償精靈位置 |

**關鍵設計**：element 在 `launch()` 才傳入（add_child 先觸發 _ready，此時 element 為空），故視覺建立改用懶初始化 `_ensure_visual()`，在 launch 設好 element 後呼叫。

## 4. 引擎驗證

| 項目 | 結果 |
|---|---|
| 編譯（editor 重建 class_name） | 0 SCRIPT ERROR / Parse Error |
| 主場景 headless 冒煙 | 0 錯誤 |
| P1 專項探針 `tools/p1_vfx_probe.tscn` | **59/59 PASS**：28 effects 註冊（本報告數據；後續補接塔箭後為 29）、14 key 全部註冊/播放/6 幀、7 元素彈道 AnimatedSprite2D 建立+旋轉、holy 地面錨點補償 34.6px 精確 |
| 戰鬥閉環 `acceptance_probe` | 27 PASS / 2 FAIL / 2 SKIP |

### 關於 2 項 FAIL（清單4-I 開背包 / 清單4-K 開水晶樹）
已用 `route-b-p1-pre-assets` tag **臨時還原 3 個改動檔跑基線對比**，結果同為 27 PASS / 2 FAIL / 2 SKIP——證明這 2 項在本次改動前即存在，是 headless 下卡牌面板擋住 I/K 鍵的 UI 時序脆弱性，**與 P1 元素 VFX 無關**。P0 驗收時記錄的 29 PASS 是更早的狀態（其間武器覆蓋層會話改動過 UI）。本報告如實記錄，不擅自修改 UI 層。

### 實機截圖說明
本輪離屏視窗截圖機制受環境影響，`get_viewport().get_texture().get_image()` 回傳空紋理（重跑 P0 截圖腳本亦再現全黑，僅 5687 bytes 純色），判定為當前工作階段的渲染讀回問題，非素材或接入問題。視覺證據以生成方提供的合成對比圖（已歸檔 `design/reference/p1_elemental_vfx/`）+ P0 已歸檔的實機截圖 + P1 探針數值為準。

## 5. 視覺驗收

合成對比圖（`elements_shot_contact` / `elements_impact_contact` / `elements_on_tiles@2x`）與 4× nearest 自查圖確認：
- 七元素**靠形態區分**而非只換色：風=旋轉月牙風刃、火=跳動焰舌+餘燼、冰=六角棱面冰晶、雷=分叉鋸齒電弧、毒=黏稠毒液滴+氣泡、光=羽翼聖芒+舊金星點、暗=影絲暗焰+暗紅吸血邊
- 命中節奏清晰：風=擴散風刃環、火=花瓣火球→石板藍煙散、冰=碎晶+雙霜環、雷=星芒+分叉電弧、毒=濺射冠→毒霧+腐蝕斑、光=地面光柱升起、暗=紫色侵蝕環+暗紅血絲回流
- 手繪離散色階、深藍灰選擇性輪廓、無 3D 感/噪點/糊感；與地磚 v1 / P0 色票光源一致

## 6. 回退

- git tag `route-b-p1-pre-assets`（本輪改動前）
- 回退僅需還原 `scripts/projectile.gd`、`scripts/fx.gd`、`data/vfx/manifest.json` 3 檔 + 刪除 `assets/fx/` 的 14 張 PNG；`verify_p1_assets.py` / 探針 / 報告 / 歸檔圖為新增檔，不影響遊戲。
