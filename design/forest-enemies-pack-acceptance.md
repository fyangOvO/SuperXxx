# 森林敵人 40 張精靈表 — 驗收與接入報告

- 日期：2026-12-23
- 素材來源：`C:\Users\11265\Doubao\chats\2026-12-16\new-chat-0\art_delivery\forest_enemies\`
- 上位依據：`spec-card-forest-enemies.md`、`forest-enemies-sample-gate.md`、`art-asset-register.md`
- 結論：**PASS，已入庫並接入 `scripts/enemy.gd`**；戰鬥數值零改動，`wolf` 與佔位回退完整保留。

---

## 一、獨立復測（不採信生成方 `QA_<kind>.json` 與 `verify_forest_pack.py`）

自寫腳本 `tools/verify_forest_pack_independent.py`，L1 量測函式僅複用本端 `tools/verify_forest_sample.py`，
原始數據 `design/forest_enemy_pack_independent.json`。

| 項目 | 結果 |
|---|---|
| 表 / 幀 | **40 張表、320 幀全過，0 錯誤** |
| alpha / 尺寸 | 全 {0,255} 二值；尺寸與 manifest 逐張精確（768²×8／512²×8／1536²×8） |
| 覆蓋率 ≥45% | 最低 45.15%（bison move）；**swarm 五態最低 45.25%**（舊包 20% 被退的復發點已消除） |
| 色數 | 小怪 40–57（門 40–72），boss 82–89（門 80–120） |
| 相鄰色差 | 4.62–7.82（門 4.0–8.0）；劇變 >30 最高 8.90%（門 ≤12%）；同色相鄰 ≥74.3%；孤立 ≤0.72% |
| 最大同色方塊 | ≤24（flower hurt / boss 多態為 24，在門內） |
| 基線 | 全表漂移 ≤2px；boar death 660–662、bison death 660–661，其餘全 0 漂移；boss 全 1320 |
| 逐幀 PNG | **320/320 與表切片逐像素一致** |
| manifest | 8 kind / 40 筆逐欄精確，key 逐字等於 `ENEMY_KIND_BY_ID`，無 `boss_stag`、無表外 ID |
| 近重複幀 | 無；每張表 8 幀兩兩最小差異 ≥2.26% 主體像素 |
| boss phase2 vs idle | 8/8 幀 diff_frac 0.386–0.427（≥0.05）、暖移 d(R−B) 12.3–14.4（≥12）、不變像素 0.597–0.637（≥0.10）→ 冰焰轉暗紫緋紅＋裂痕，非整圖換色 |
| 警告 | 4 條 informational，皆為一次性動作態位移（boar death dy44.14、swarm attack dx27.85、boss attack dx42.41、boss spawn dy29.93 / 高變 13.88%），屬合法姿態變化 |

**與樣片閘門的差異**：正式包把 boar 在內的畫師升級為 `furstyle`（值噪聲邊界＋順毛流短筆觸），
源圖 4× 下的 Voronoi 蜂巢觀感已移除；`pack_overview.png`、`game_scale_contact.png`、`game_scale_small_zoom3x.png`
目視覆核：8 種辨識度清楚，全部側身朝畫面右、與 wolf 同向，遊戲尺度無蜂巢／低模切面。

---

## 二、入庫與接入

1. **入庫**：40 張 PNG 覆寫入 `assets/sprites/{kind}_{state}.png`，sha1 40/40 與交付一致；
   Godot 無頭 `--editor --quit` 重導入，生成 40 個 `.import`，0 SCRIPT ERROR / 0 Parse Error。
2. **`scripts/enemy.gd` 接入**（配合 manifest，不改 `_stats()` 任何數值、`_collide_radius` 不變）：
   - 新增 `KIND_NAMES`、`SHEET_INFO`、`SHEET_FPS` 常數表，與 40 筆 manifest 對齊。
   - `setup()` 末尾呼叫 `_setup_sheet(kind)`：令 `idle` 表存在才切正式模式；缺表時保留原本 `_look(Art.*)` 佔位。
   - 縮放＝`world_size / frame_w`，offset＝`-(foot_baseline - frame_w/2) × scale`，讓腳底基線落在 `Iso.to_screen(world_pos)`；`modulate` 還原 `Color.WHITE`，`hframes=8`。
   - 狀態機 `_animate_sheet()`：death(10fps, 非 loop) > hurt(12) > attack(12) > spawn/phase2(8, 非 loop) > move(8, loop) > idle(5, loop)；一次性態停末幀。
   - 觸發點：`_hit_target`、`_tick_hero_contact`、`_spit`、`_trample`、`_tick_vine` 觸發 attack；`take_damage` 觸發 hurt／death；`BOSS` 血量 ≤30% 觸發 `phase2`（並保留 `_summon_pack()` 與原有技能特效）。
   - `flip_h` 沿用 `_face()`，與 wolf 一致；未改主場景與 `wave_manager.gd`。
3. ** wolf 三態缺口**：`wolf_idle.png`／`wolf_walk.png` 仍走原有 `_look_wolf()` 專用動畫，本批未覆蓋狼素材；其 attack/hurt/death 另案。

---

## 三、引擎驗證

- 新增探針 `tools/forest_enemy_sheet_probe.gd/.tscn`：**188/188 PASS**
  （40 張貼圖尺寸、8 kind 縮放/基線偏移/hframes/原色、initial/move/attack/hurt/death 狀態機、
  boss spawn→idle 與 phase2 觸發、wolf 回退、未知 kind 不進表模式）。
- 回歸：`acceptance_probe` 27 PASS / 2 FAIL / 2 SKIP（FAIL 仍為既有 I/K 面板問題，與本輪無關）；
  `p3_full_probe` 11/11 PASS；`theme_combat_probe` 無錯誤。
- 既有 `wolf_probe.gd` / `wolf_actions_probe.gd` 的 `Vector3→Vector2` 解析錯誤為 2D 等角重構遺留，
  與本輪 `enemy.gd` 改動無關，本輪未改動這兩份舊探針。

---

## 四、已知偏差與限制

- 沿用閘門已接受項：boar 獠牙/吻部階數多於字面、偶蹄為單蹄＋裂溝（boss 已做真兩瓣）、
  貼近色數下限 40 與 swarm 色差上限 8.0、boss 覆蓋率貼近 45。
- bison 主體為棕褐獸皮＋石板藍肩甲（規格文字「石板藍厚甲體」的部位分配詮釋），與配色角色一致。
- boss 二階段期間若播放 attack/hurt，會短暫切回一階段表，技術性限制，不影響 phase2 觸發與停留。
- 實機手感相關項目依用戶要求仍往後，本輪未動。

---

## 五、本輪產出／更新檔案

- 新增 `assets/sprites/` 40 PNG + 40 `.import`
- 修改 `scripts/enemy.gd`
- 新增 `tools/verify_forest_pack_independent.py`、`design/forest_enemy_pack_independent.json`、
  `tools/forest_enemy_sheet_probe.gd/.tscn`、`design/forest-enemies-pack-acceptance.md`
- 更新 `design/art-asset-register.md`、工作日誌
