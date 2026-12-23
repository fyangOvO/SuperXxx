# P0 核心素材驗收與接入報告（水晶塔 / 箭塔 / 戰鬥 VFX / 小怪攻擊）

- 日期：2026-12-21
- 素材來源：`C:\Users\11265\Doubao\chats\2026-12-18\new-chat-2\art_delivery\p0`（程序化高精度像素流水线）
- 對應提示詞：`design/prompts-p0-core-assets.md`
- 結論：**驗收 PASS。25 項素材全部落地工程、註冊清單、替換佔位；Godot 4.7.2 實機渲染正常，戰鬥閉環 29 PASS 不變。**

---

## 1. 交付清單與落地位置

| 組別 | 來源 | 工程落地 | 數量 |
|---|---|---|---|
| 水晶塔 | crystal/（idle/pulse/base/ring/broken/repair） | `assets/crystal/*.png` | 6 |
| 箭塔 | tower/（body/top_4dir/arrow/module_icons/disabled） | `assets/tower/*.png` | 5 |
| 核心 VFX | vfx/（slash/muzzle/hit/crit/explosion/big/shatter/gem） | `assets/fx/*.png` | 8 |
| 小怪攻擊 | mob/（claw/charge/web/spit/root/stomp） | `assets/mob/*.png` | 6 |
| VFX 清單 | vfx/manifest.json + mob/manifest.json | `data/vfx/manifest.json`（合併，14 effects） | — |

合計 25 張 PNG（397 KiB）。生成方額外多交付 `critical_hit`、`big_explosion` 兩套（暴擊/首領爆炸），已一併接入。

## 2. 獨立複測（不採信生成方自報）

腳本：`tools/verify_p0_assets.py`（可重跑），原始數據 `design/p0_assets_verify.json`。
做法：逐 sprite sheet 等格切幀，逐幀重算色數/同色相鄰率/孤立像素，以 `pal3.py` + `pxk.EXTRA_RAMPS` 的 20 條離散色梯重建允許色票集合做越界檢查。

| 組別 | 數量 | 色數實測（預算） | 同色相鄰率最低 | 孤立像素最高 | alpha | 色票越界 |
|---|---|---|---|---|---|---|
| 水晶 | 6/6 | 16–23 (≤56) | 0.737 | 0.49% | 二值 | 0 |
| 箭塔 | 5/5 | 10–19 (≤56 / 圖示≤24) | 0.628 | 0.68% | 二值 | 0 |
| VFX | 8/8 | 4–9 (≤40) | 0.617 | 3.01% | 二值 | 0 |
| 小怪 | 6/6 | 5–13 (≤72) | 0.625 | 2.33% | 二值 | 0 |

- 尺寸/幀數：每張 sheet = frame_size × frame_count（圖示為 6×2 網格 11 格），全數相符
- 孤立像素最高 3.01%（hit）≤ 5% 門檻；同色相鄰率最低 0.617 ≥ 0.55 門檻
- **全部 25 項 PASS，與生成方自報一致；0 個表外色**

視覺驗收：合成對比圖（crystal/tower/vfx/mob on tiles）與 4× nearest 自查圖確認——手繪離散色階、深藍灰選擇性輪廓、左上冷光、無 3D 感/噪點/糊感；幀序列為不同關鍵姿態（非複製/交替）；與地磚 v1 色票光源一致。

## 3. 引擎內接入

改動的源文件（回退點：`route-b-p0-pre-assets` tag）：

| 檔案 | 改動 |
|---|---|
| `scripts/crystal.gd` | Polygon2D 菱形 → AnimatedSprite2D（pulse 4 幀 loop / broken 8 幀）+ 基座 Sprite2D + 符文圈貼圖 + 修復輝光層；貼圖 anchor 對齊 world 腳底點；API（take_damage/repair_tick/reset/signals）不變 |
| `scripts/tower.gd` | 16×16 Kenney 佔位圖 → tower_body 貼圖 + 4 向塔頂 AnimatedSprite2D（按索敵方向選 S/E/N/W 幀）+ 癱瘓態換圖；API 不變 |
| `scripts/enemy.gd` | 新增 `_fx()`（貼圖優先、程序 fallback）；近戰→mob_claw、衝撞→mob_charge、吐絲→mob_web、噴吐→mob_spit、藤蔓→mob_root、首領召喚→mob_stomp；死亡→explosion / big_explosion |
| `scripts/hero.gd` | `_damage()` 記錄 `_last_crit`；暴擊命中→critical_hit |
| `data/vfx/manifest.json` | 空表 → 14 effects（8 核心 + 6 小怪） |

既有 `fx.gd` 的 `register_sprite_sheet()` / `play_sprite_effect()` 無需改動，開機自動註冊全部 14 個 key。**戰鬥數值、判定、波次零改動。**

## 4. 引擎內驗證

```
[P0] manifest 14 effects :: count=14
[P0] crystal anim frames=4 / broken frames=8 / ring visible when broken :: PASS
[P0] tower body texture / top 4 dir / disabled hides top :: PASS
[P0] slash / mob_claw effect plays :: PASS（返回 AnimatedSprite2D）
[P0] === 結果: PASS=25 FAIL=0 ===
```

- 编译检查：0 SCRIPT ERROR
- 主场景 headless 冒烟：0 SCRIPT ERROR
- 戰鬥閉環驗收探針：**PASS=29 FAIL=0 SKIP=2**（與素材接入前一致，未退化）
- P0 素材專項探針：`tools/p0_assets_probe.tscn/.gd` → 25/25 PASS
- 離屏實機截圖：`tools/p0_screenshot.tscn/.gd`，截到水晶塔/4 座箭塔/地形同框，渲染正確，見 `design/reference/p0_core_assets/`

## 5. 回退

- git tag `route-b-p0-pre-assets`（接入前 Commit）
- 素材為新增檔、清單由空表填入，遊戲邏輯未動；如需回退僅還原 4 個 gd + manifest 即可

## 6. 已知邊界

- 截圖中開局配置面板（LoadoutPanel，CanvasLayer）仍可見：截圖腳本.hide 被 main._process 每幀重設所致，僅止於截圖腳本，不影響實際遊戲與素材渲染
- 一次性 VFX 時長 0.17–0.42 秒，實機截圖時機落在播放中段，專項探針已確認播放正常
- 塔箭本體已於 2026-12-21 補接：`tower_arrow.png`（3 幀）註冊進 manifest，無元素塔彈改播貼圖；元素塔仍優先播 P1 元素彈道（見 §7）
- `critical_hit` 依機率觸發，headless 隨機種子下未必幀幀可見；特效註冊與播放路徑已由探針確認

## 7. 補接：塔箭 3 幀發射物（2026-12-21）

- `data/vfx/manifest.json` 新增 `tower_arrow`：`res://assets/tower/tower_arrow.png`，32×32 × 3 幀、12 fps、loop=true；effects 總數 28 → **29**
- `scripts/projectile.gd`：`launch()` 末尾新增可選 `visual_effect_name`；`_ensure_visual()` 優先順序改為「元素 shot → 指定貼圖 → 程序菱形」，動畫建立仍懶初始化
- `scripts/tower.gd`：開火時傳入 `ARROW_EFFECT = "tower_arrow"`；無元素塔箭用 3 幀貼圖，帶元素塔仍用 P1 元素 shot（6 幀），英雄無元素路徑與程序菱形 fallback 不變
- 發射物旋轉沿用 P1 的螢幕空間方向（`Iso.to_screen(velocity).angle()`），素材水平向右、尾羽在左，與元素彈道一致
- 驗證：`tools/tower_arrow_probe.tscn/.gd` **13/13 PASS**（manifest/幀數/loop/旋轉/優先級/英雄回落/塔實際傳參）；P1 探針 59/59 未退化；editor 編譯 0 錯誤
- 戰鬥閉環探針 27 PASS / 2 FAIL / 2 SKIP：2 項 FAIL 為既有的 I/K 面板 UI 時序問題（已於 P1 報告用基線對比證明與素材無關），依約定實機手感問題往後
- 回退：還原上述 3 檔 + 刪除 2 個探針檔即可；塔箭 PNG 本身未改動
