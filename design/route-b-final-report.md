# 路線 B 最終報告：2D 等角 TileMapLayer 重構完成

> 日期：2026-12-21　分支：`route-b-iso2d`
> 狀態：**P3 全量 / P4 / P5 / P6 全部完成**，主場景已從 3D 切換為 2D 等角，驗收 29 PASS / 0 FAIL / 2 SKIP。
> 回退點：git tag `route-b-pre-refactor` + `tools/route_b_baseline/`（76 檔）+ `tools/route_b_baseline.tar.gz`。
> 截圖：`design/reference/route_b_iso2d/`（總覽 / 跟隨 / 英雄特寫，離屏渲染跑完即退）。

---

## 1. 完成內容

| 階段 | 內容 | 驗收 |
|---|---|---|
| **P3 全量** | 8 個 3D 動畫批量轉 Skeleton2D VALUE 軌道（44 軌道 / 1141 float）；`hero_attack` 舊骨骼名 arm/forearm 別名映射；2D HeroRig 場景（16 Bone2D + 部件 + 8 向錨點） | 轉換器 8/8 PASS；rig 探針 11/11 PASS（8 動畫載入、骨骼驱动、整圖縮放/腳底對齊） |
| **P4** | hero / enemy / guard_soldier / camera_rig 轉 2D；8 向 WASD 映射（`Iso.wasd_to_world`）；滑鼠 uniso 瞄准（`Iso.mouse_to_world`） | 戰鬥閉環探針 29 PASS |
| **P5** | projectile / enemy_shot / crystal / barracks / pickup / tower / fx / wave_manager 轉 2D；3 個 shader spatial→canvas_item；CPUParticles3D→2D；點光→PointLight2D | 29 PASS，0 SCRIPT ERROR |
| **P6** | 精細地磚素材接入 TileMapLayer（24 格 / 2401 格菱形場地）；40 件裝飾物散佈；焦點層（符文圈/出生口）；離屏截圖 + 最終冒煙 | 29 PASS；截圖確認畫面正確 |

---

## 2. 核心設計：雙坐標約定

```
world_pos : Vector2  ← 邏輯座標，語義 = 原 (x,z)，所有戰鬥邏輯只用這個
position  : Vector2  ← 顯示座標 = Iso.to_screen(world_pos)，只用於渲染與 y-sort
```

- **投影公式**（P1 實測鎖定，全工程唯一來源 `scripts/iso.gd`）：
  `sx=(x−z)·32, sy=(x+z)·16`；逆 `x=(sx/32+sy/16)/2, z=(sy/16−sx/32)/2`
- **y-sort 天然正確**：`∂sy/∂z=16>0`，z 越大越靠前；`ActorLayer.y_sort_enabled=true`，角色繞石柱遮罩無跳變
- **數值零改動**：波次表、掉落、塔位、兵營位、`ARENA_HALF=24`、8 向幀率全部原樣保留
- **物理降級**：`CharacterBody3D.move_and_slide` → 手寫位移。原碰撞體從未做真實阻擋（邊界由 main 手動 clamp、命中由 `distance_to` 判定），改 2D 後行為等價

---

## 3. 8 向輸入映射（plan §3.4，已落地）

| 按鍵 | world (dx,dz) | 螢幕位移 |
|---|---|---|
| W | (−1,−1) | (0,−32) 上 |
| S | (+1,+1) | (0,+32) 下 |
| A | (−1,+1) | (−64,0) 左 |
| D | (+1,−1) | (+64,0) 右 |
| 斜向（NE/SE/NW/SW） | 由 WASD 複合或 `Iso.facing` 判定 | 45° 對角 |

- 8 向整圖素材齊全（walk/idle/attack/hurt/dead × S/N/E/NE/NW/W/SW/SE）
- 分件骨架僅 S/N/E 三向，斜向靠 `flip_h` 複用（與 `art-direction.md` 一致）

---

## 4. 素材落地

- **tileset**：`assets/terrain/tileset_atlas.png`（6×4 = 24 格，64×32），`IsoTerrain.build_tile_set()` 建等角 TileSet
- **場地**：`IsoTerrain.fill_arena()` 用引擎 `local_to_map(Iso.to_screen(world))` 反解 cell（避開 GDScript fmod 取模坑），2401/2401 格正確
- **材質分區**：7×7 格共享材質傾向（低頻分區），草地為主、濕石/泥土/落葉點綴，避免棋盤感
- **裝飾物**：manifest 21 件，隨機散佈 40 件，避開中心與塔/兵營環
- **焦點層**：`rune_ring.png`（水晶基座）、`spawn_marker.png`（出生口）

---

## 5. 驗收結果

### 5.1 戰鬥閉環（`tools/acceptance_probe.tscn`）
**29 PASS / 0 FAIL / 2 SKIP**，涵蓋：場景掛載、開波、刷怪、擊殺給經驗、波次結算、選卡、I/K 面板、Esc 暫停/恢復、水晶碎裂/站圈修復、塔癱瘓、存檔持久化。

2 項 SKIP：WASD/滑鼠（headless 無法注入真實硬體，須桌面實測）、完整 48 波長跑。

### 5.2 P3 全量（`/tools/p3_full_probe.tscn`）
**11/11 PASS**：rig 為 Node2D、Skeleton2D 16 骨骼、8 動畫全部載入、部件掛載、整圖 scale 0.14、offset −32、walk 动画逼真驱动 thigh_l 旋轉。

### 5.3 動畫轉換器（`tools/rig_converter.tscn`）
**8/8 PASS**：44 軌道全部轉換，`hero_attack` arm/forearm 別名映射正確。

### 5.4 畫面（離屏截圖）
- `ingame_overview.png`：菱形場地、符文圈、石柱/倒木/蘑菇裝飾、HUD 全部正確
- `hero_closeup.png`：精細像素英雄（绿夹克/紫发）腳底對齊地磚、等角比例正確

### 5.5 編譯
`--headless --editor --quit` 零 SCRIPT ERROR；主場景 headless 冒煙零 SCRIPT ERROR。

---

## 6. 待桌面實測（plan R3/R5）

| 項 | 驗證方式 |
|---|---|
| W 向螢幕上 / D 向螢幕右 | 開遊戲按 WASD 看英雄走位 |
| 滑鼠指向與攻擊方向一致 | 左鍵近戰 / 右鍵劍氣朝游標 |
| 英雄繞石柱/水晶 y-sort 無跳變 | 走位穿過裝飾物 |
| 8 向動畫無抖動、武器不脫手 | 各方向走動與攻擊 |

> headless 的 `Input.is_physical_key_pressed` / `is_mouse_button_pressed` 只認真實硬體，無法注入，這 2 項必須桌面實機確認。

---

## 7. 已知Charm/取捨

- **headless Bone2D warning**：16 個「No Bone2D children…Using transform rotation」+ `affine_invert det==0`，是 Godot 在無渲染環境下 Bone2D 尺度退化所致；離屏窗口截圖（有渲染）無此問題，英雄與守軍骨架動畫驗證正常。不影響實機。
- **開局配置面板**：預備狀態下常駐（原設計），截圖時為觀察英雄手動隱藏，實際游戏邏輯未改。
- **material 分區**：當前用整數 hash 分區，邊界略硬；若需更自然可用 Perlin 雜訊，但屬美術微調，不阻塞可玩性。

---

## 8. 檔案清單（本輪新增/修改）

**新增工具**：`scripts/iso.gd`、`scripts/iso_terrain.gd`、`tools/rig_converter.gd/.tscn`、`tools/p3_full_probe.gd/.tscn`、`tools/iso2d_screenshot.gd/.tscn`、`tools/iso2d_hero.gd/.tscn`、`assets/anim_iso/*.tres`（8 個）

**改寫源碼**（12 個）：`main.gd`、`hero.gd`、`hero_rig.gd`、`enemy.gd`、`guard_soldier.gd`、`tower.gd`、`projectile.gd`、`enemy_shot.gd`、`crystal.gd`、`barracks.gd`、`pickup.gd`、`camera_rig.gd`、`fx.gd`、`wave_manager.gd`

**場景/設定**：`scenes/main.tscn`（Node3D→Node2D）、`scenes/hero_rig.tscn`（3D 骨架→Node2D 空殼，代碼動態搭）、`project.godot`（gl_compatibility + 深色背景）

**文件/截圖**：本報告、`design/reference/route_b_iso2d/`（3 張）、`tools/acceptance_probe.gd`（雙坐標修復判定適配）

**回退**：`git checkout route-b-pre-refactor -- scripts/ scenes/ project.godot` 或解包 `tools/route_b_baseline.tar.gz`。
