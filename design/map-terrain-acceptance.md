# 地圖地形素材驗收與接入報告（現代森林 v1）

> （2026-12-21）驗收結論有效；文首「主線仍為 3D、需走路線 B」為當時狀態，路線 B 已於 2026-12-21 完成接入。素材分類見 assets-inventory.md。


- 日期：2026-12-21
- 素材來源：`C:\Users\11265\Doubao\chats\2026-12-18\new-chat-2`（Doubao 生成 + 確定性後處理）
- 對應：用户「地圖的素材都在這裡檢驗驗收然後接入使用」
- 結論：**驗收 PASS，素材已落地工程並在 Godot 4.7.2 實機驗證渲染正常；（當時）主線 main.gd 仍為 3D；路線 B（2D 等角重構）已於同日後續完成，見 route-b-final-report.md。**

---

## 1. 交付清單與落地位置

| 項目 | 來源規格 | 工程落地 | 狀態 |
|---|---|---|---|
| 地磚圖集 | 440×168，6列×4行×64×32，gutter/margin=8，24 格 | `assets/terrain/tileset_atlas.png` | ✅ |
| 地表物件 | 7 類×3 變體=21 張（128/192 畫布，透明） | `assets/terrain/objects/*.png` | ✅ |
| 焦點層 | 符文石圈 256×128、出生口 128×64 | `assets/terrain/rune_ring.png`、`spawn_marker.png` | ✅ |
| 接縫檢查 | 256×128（4×4 平鋪） | `assets/terrain/seam_check.png` | ✅ |
| 清單 | manifest（尺寸/掛點/bbox/指標）+ README（色票/方法/來源） | `assets/terrain/manifest.json`、`README.md` | ✅ |

合計 27 檔，228 KiB，已由 Godot 4.7.2 `--editor --quit` 自動匯入（25 步 reimport 完成）。

## 2. 獨立複測（不採信生成方自報）

腳本：`tools/verify_map_assets.py`（可重跑），原始數據 `design/map_assets_verify.json`。

| 檢查 | 門檻 | 實測 | 判定 |
|---|---|---|---|
| 24 格地磚色數 | 16–28 | 16–21 | ✅ |
| 相鄰色差 | 3.0–7.0 | 3.92–6.92 | ✅ |
| 劇變>30 佔比 | ≤12% | 1.3%–6.5% | ✅ |
| 同色相鄰率 | ≥55% | 66%–74% | ✅ |
| 孤立像素率 | ≤5% | 0.00% | ✅ |
| 最大平塗塊 | ≤32×32 | ≤32×30 | ✅ |
| 21 物件色數/同色率/孤立率 | ≤28 / ≥55% / ≤5% | 全數達標 | ✅ |
| 平鋪內部透明破洞 | 0 | 0 | ✅ |
| RGBA alpha | 二值 0/255 | 全檔二值 | ✅ |

9 項檢查全 PASS，與生成方自報一致。色票全部落在 `art-direction.md` 6 個規格錨色派生的 7 條離散梯內，無表外色；左上 315° 主光、深藍灰選擇性輪廓、1–2px 貼地影均符合全局鐵律。

## 3. 引擎內接入驗證

新建 `tools/terrain_probe.tscn` + `.gd`（唯讀素材、不改 main.gd），離屏跑完即退：

```
[TERRAIN] engine=4.7.2-stable
[TERRAIN] atlas regions=24
[TERRAIN] ground tiles=841 (expect 841)     ← 29×29 菱形鋪滿
[TERRAIN] objects placed=21 / 21            ← 全數按 manifest 掛點落位
[TERRAIN] world 四角 S→cell→中心 hit=true   ← 座標投影命中
[TERRAIN] crystal=(0,0) spawn=(-192,160) child_count=23
```

實機截圖：`design/reference/map_terrain_v1/ingame_overview.png`、`ingame_focus.png`。等角菱形場、泥土小徑、符文圈、21 件物件在 Godot 中渲染正常，無材質丟失、無座標錯位、無適配化糊邊。headless 下截圖為空屬正常（無渲染目標），改用 `--position -3000,-3000` 離屏窗口截取。

## 4. 待用户決策：主線接入方式

素材目前是**已落地、已驗證、可被 Godot 直接使用**的狀態，但主線 `scripts/main.gd` 仍是 `Node3D` + `PlaneMesh` + `Art.GRASS` 的 3D 地形（見 `art-generation-brief.md` §2）。把這批 2D 等角 tile 變成實際可玩地圖有兩條路：

| 路線 | 做法 | 改動 | 風險 |
|---|---|---|---|
| **A（建議先做）** | 保持 3D 戰鬥，僅把 `Art.GRASS` 換成新高密度地磚貼圖 + 物件 billboard | 小（換貼圖/材質），相容 HeroRig/碰撞/波次 | 低，可回退；視覺仍有 3D 透視與等角落差 |
| **B** | 依 `route-b-plan.md` 把 main.gd 改 Node2D + TileMapLayer，P0–P3 原型已完成，剩 P3 全量/P4/P5/P6 | 大（12 腳本、140 處 Vector3、HeroRig 2D 化） | 高，難回退；需 user 授權才動 |

未獲授權前**不改 main.gd**，避免把已驗證的可玩 demo 一次性推翻。

## 5. 復跑命令

```bash
python -X utf8 tools/verify_map_assets.py                       # 數值複測
godot --headless --path . res://tools/terrain_probe.tscn --quit-after 300
godot --path . --position -3000,-3000 res://tools/terrain_probe.tscn  # 離屏截圖
```
