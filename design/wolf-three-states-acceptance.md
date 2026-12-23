# 森林狼 attack / hurt / death 三態驗收報告（#WOLF-003）

- 日期：2026-12-23 · 分支：`cleanup/2026-12`
- 上位方案：`design/wolf-three-states-plan.md`（§八驗收與配套清單 1–5 條）
- 結論：**全部通過**（素材 L1／L2、逐幀與交付件、目視、引擎五態、回歸）

## 一、入庫主表與接入

| 檔案 | 規格 | fps / loop / 時長 | 接入 |
|---|---|---|---|
| `assets/sprites/wolf_attack.png` | 6144×768，8 幀 × 768² | 12 / 否 / 0.667s | `WOLF_ATTACK_TIME = 8.0 / 12.0` |
| `assets/sprites/wolf_hurt.png` | 6144×768，8 幀 × 768² | 12 / 否 / 0.667s | `WOLF_HURT_TIME = 8.0 / 12.0` |
| `assets/sprites/wolf_death.png` | 6144×768，8 幀 × 768² | 10 / 否 / 0.800s + 0.15s buffer | 無需調參 |

三張 `.png.import` 由 Godot 4.7.2 headless 重導入生成，0 編譯錯誤；沿用 `scripts/enemy.gd` 既有 `_look_wolf()` 分支（A0 案），戰鬥數值、`_collide_radius=0.32`、傷害公式與冷卻均未改動。

## 二、獨立復測（§8.1）

- 生成器：`tools/wolf_three_states_gen.py`（由 `wolf_idle.png` F0 分解 9 部位、26 色鎖色板零新色、零隨機確定性重組）
- 獨立驗收：`tools/verify_wolf_three_states.py`（不引用生成器指標）→ `design/wolf_three_states_audit.json`：**24/24 幀 L1 全過、total_errs=0**
- 交付件：`tools/build_wolf_delivery.py` → `design/wolf_three_states_delivery/`
  - `frames/wolf_{attack,hurt,death}_f0..f7.png`：**24/24 與主表切片逐像素一致**
  - `QA_wolf.json`：3 態 `all_pass=true`、0 錯誤
  - `manifest.json`：3 筆，方案 §2 九欄位逐欄複測 0 錯誤
  - `SELF_REPORT_wolf.md`：seed／26 色色階表／每部位處理／工具名／完整提示詞

| 態 | 覆蓋率 % | 色數 | 基線 y | 質心漂移 (dx, dy) px | 寬／高變異 % | 幀間最小差異（QA／審計 union） |
|---|---|---|---|---|---|---|
| attack | 9.90–11.29 | 26 | 660（漂移 0） | (19.11, 21.99) | 11.71 / 10.98 | 48.87% / 50.05% |
| hurt | 9.75–10.07 | 26 | 660（漂移 0） | (5.04, 4.47) | 11.83 / 10.33 | 29.48% / 28.65% |
| death | 9.46–9.71 | 25–26 | 660（漂移 0） | (8.38, 24.30) | 22.30 / 21.02 | 8.66% / 8.52% |

- 相鄰色差 4.52–5.70、同色相鄰 84.51–87.96%、劇變 ≤6.86%、最大同色方塊 ≤42、孤立 ≤2%，均落在wolf 專屬門內；色值 ⊆ 26 色並集（零新色）。
- 3 條 `warnings` 為一次性動作的姿態位移資訊（attack/hurt 質心 ≤26px、寬高 ≤12%；death 側倒寬高 22.30%/21.02% 按方案 §3「一次性動作放寬」），與 `verify_forest_pack.py` 口徑一致。

## 三、目視對照（§8.2）

`tools/make_wolf_contact_sheets.py` 從入庫主表最近鄰生成 5 張圖，24/24 contact 格逐像素複算精確：

- `design/wolf_three_states_delivery/wolf_{attack,hurt,death}_contact.png`（4×2，1536×768）
- `design/wolf_three_states_delivery/wolf_three_states_overview.png`（`wolf_idle` 基線 vs 三態，4×8，2277×1202）
- `design/wolf_three_states_delivery/game_scale_wolf_three_states.png`（169px 遊戲尺度 4×8 + 4× 重點幀放大，1506×2326）

目視確認三態與 `wolf_idle.png` F0 為同一隻狼：剪影、舊金頸圈、冰藍眼、毛流與朝右 3/4 朝向一致，無蜂巢／低模切面／變色。

## 四、引擎驗證（§8.3／§8.4）

修復 3D 遺留 `Vector3→Vector2`／`Sprite3D` 解析錯誤並改寫為 2D 等角接口：

| 探針 | 結果 | 覆蓋 |
|---|---|---|
| `tools/wolf_probe.gd` | **27 PASS / 0 FAIL** | `Sprite2D`、`WOLF_SCALE=0.22`、`WOLF_OFFSET_Y=-55`、hframes=8、NEAREST、原色、三態表尺寸、idle/walk 切換、暈眩回 idle 與解除恢復、boar 表模式不受影響 |
| `tools/wolf_actions_probe.gd` | **28 PASS / 0 FAIL** | idle/walk/attack/hurt/death 五態切換、8 幀 hframes、基線偏移、一次性動作結束回 idle、死亡離 `enemies` 組與 `queue_free` |
| `tools/wolf_showcase.gd` / `.tscn` | **8 PASS / 0 FAIL** | Node2D 展示畫布、169px 參照柱、idle/walk 並排與幀差異 |

測試期間將探針狼暫時移出 `enemies` 組，隔離主場景箭塔／守衛自動選敵造成的外部 hurt；死亡段前加回組以驗證移除語義，並手動關閉 `_physics_process` 使動畫斷言確定性。

回歸：`forest_enemy_sheet_probe` **188/188**、`acceptance_probe` **30 PASS / 2 SKIP**、`p3_full_probe` **11/11**；`main.tscn` 無腳本錯誤。

## 五、剩餘邊界

- 本報告只覆蓋素材接入、狀態機與既有回歸；實機手感、技能線、戰鬥數值不在 #WOLF-003 範圍。
- 工具鏈中原有 12 支 3D 時代遺留腳本已於本輪完成處置：8 支探針／截圖腳本（`anim_probe`、`dir8_probe`、`dir8_shot`、`upscale_probe`、`upscale_probe8`、`hero_probe`、`hero_actions_probe`、`hero_8dir_actions_probe`）全數改為 `Vector2`／`Sprite2D`／2D 縮放與腳底基線口徑並跑通；`build_hero_rig_scene.gd` 改為 2D 場景外殼生成；其餘 3 支（`build_hero_anims`、`p3_rig_proto`、`rig_converter`）為合法 3D→2D 離線轉換鏈，`Vector3` 僅用於讀取 `assets/anim/*.tres` 3D 源動畫軌道，執行時不讀取、非解析錯誤，依工程基準保留（詳見 [tools/README.md](../tools/README.md) §7）。
