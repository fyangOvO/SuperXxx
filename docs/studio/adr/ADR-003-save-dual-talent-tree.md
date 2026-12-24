# ADR-003 · 存檔 v2 契約、雙天賦星盤與舊 `CrystalTree`(145) 退役路徑

- 狀態：**已接受（Accepted，含 1 項條件）** · 2026-12-24
- 決策者：engineering-lead（程基岩）　·　上游：`docs/studio/01-design-baseline.md` §4.1、`docs/studio/gdd/theme-pack-contract.md` §4.1、`docs/studio/02-art-bible-v2.md` §2.9
- 影響檔案（目標）：`scripts/meta.gd`、`scripts/main_panels.gd`、`scripts/main.gd`、`scripts/crystal_panel.gd`、`scripts/crystal_tree.gd`、`scripts/cover_info_panel.gd`
- 關聯：`ADR-006`（M7/M9 不寫入存檔的紅線）、`ADR-005`（巨型腳本拆分）

---

## 1. 上下文（讀碼實測）

### 1.1 現況存檔契約（v2，已運作）

| 項目 | 值 | 證據 |
|---|---|---|
| 路徑 | `user://meta.cfg`（`ConfigFile`） | `meta.gd:5,300-311` |
| 版本鍵 | `meta/save_version = 2` | `meta.gd:8,302` |
| 版本語義 | 0=僅 `[meta] unlocked`；1=雙星盤無版本鍵；2=雙星盤＋版本鍵 | `meta.gd:6-7` |
| 寫入節點 | `meta/{save_version,essence,wins,best_wave,unlocked}`、`talents/{ranks,hero_points,hero_level,hero_xp}` | `meta.gd:300-311` |
| 讀取驗證 | `themes`／`ranks` 型別檢查，失敗 → 隔離 | `meta.gd:348-372` |
| 壞檔隔離 | `user://meta_corrupt_<stamp>.cfg`，然後 `_reset_to_defaults()` | `meta.gd:326-345` |
| 遷移 | v0→v2：`unlocked` 陣列轉 `talent_ranks["crystal"][id]=1`；v1→v2：僅補版號 | `meta.gd:390-402` |
| 效果快取 | `_effect_cache`／`_feature_cache` 以 `hash(talent_ranks)` 簽名失效（探針直接改字典也能生效） | `meta.gd:28-31,55-75` |

### 1.2 兩棵星盤

| 樹 | 節點數 | 貨幣 | 資料檔 | 佈局 | 證據 |
|---|---:|---|---|---|---|
| `crystal` 水晶星盤 | **175** | `essence`（精華） | `data/talents/crystal.json` | `crystal_layout.json` | 實測 JSON `nodes` 長度 175；`meta.gd:112-113` |
| `hero` 英雄星盤 | **58** | `hero_points`（天賦點，升級得） | `data/talents/hero.json` | `hero_layout.json` | 實測 58；`meta.gd:212-227` |

`TalentTree` 是純靜態資料層（`talent_tree.gd:1-5`：不碰存檔與戰鬥），`Meta` 是唯一寫入端，`Balance` 只讀。驗證工具：`tools/verify_talent_data.py`／`validate_talents.py`（`tools/README.md` 第 1 節，145 / 175 / 58 三個數字）。回歸：`talent_probe` 88 PASS、`meta_cache_probe` 27 PASS。

### 1.3 舊 `CrystalTree`(145) 與 `crystal_panel.gd` 的殘留處境

- `scripts/crystal_tree.gd:1-617` 定義 `CrystalTree.NODES`（實測 `"id":` 計數 **145**），仍被 `crystal_panel.gd:81,88,104,118`（`_unlocked_count()`／列表繪製／`node_data`）與 `cover_info_panel.gd:4`（註解＋封面資訊）讀取。
- `main_panels.gd:19-21` 仍 `new()` 出 `CrystalPanel`（`main.gd:27 var tree_panel: CrystalPanel`），但 `toggle_side_panel("crystal")` 走的是 `talent_panel.open("crystal")`（`main_panels.gd:103-107`）→ **舊面板被實例化、被 `modal_lock_active()`／`close_top_modal()` 檢查（`:45,66,75-77`），卻沒有任何人能把它打開**（`is_open()` 恆 `false`）。
- `Meta` 的五個舊 API 仍存在並指向雙星盤：`is_unlocked(id)`＝`rank_of("crystal", id)>0`、`can_unlock`→`can_rank_up("crystal", …)`、`unlock`→`rank_up("crystal", …)`（`meta.gd:80-89`），且 `rank_up` 會同步 `unlocked[id]=true`（`:134-135`），`load_save` 反向由 `talent_ranks["crystal"]` 重建 `unlocked`（`:394-397`）。

**這是「跨 worktree 兼容約束」的來源**：舊分支／舊探針／封面資訊面板仍以 `Meta.unlocked`／`CrystalTree.NODES` 為介面；只要它們存在，`unlocked` 就不能停寫、`CrystalTree.NODES` 就不能刪。

---

## 2. 決策

**D-1 存檔維持 `save_version=2`，欄位與型別凍結**（除非需要持久化 `selected_theme_id`，才另升 v3，見 D-4）。以下為唯一權威：
```
[meta]    save_version:int=2  essence:int  wins:int  best_wave:int  unlocked:Array[String]
[talents] ranks:Dictionary{ "crystal":{id:int}, "hero":{id:int} }
          hero_points:int  hero_level:int  hero_xp:int
```
**D-2 不把局內狀態寫入存檔**（設計紅線，GDD 已定）：`run_gold`、`Balance.run_bonus`、`crystal.hp/shield`、塔增幅、水晶技能冷卻、商店庫存、`first_wave_started`。`begin_run()` 為唯一重置點（`main_campaign.gd:44-77`）。
**D-3 `unlocked` 的定位改為「相容鏡像」而非真相**：真相是 `talent_ranks["crystal"]`；`unlocked` 每次 `rank_up`／`load_save`／`reset_tree` 都重新由它導出（`meta.gd:134-135,191-192,394-397`）。**不得**讓任何新程式以 `unlocked` 為寫入源。
**D-4 `selected_theme_id` 暫不持久化**（現況：每次啟動回 `default_theme_id`，`theme_catalog.gd:46`）。若 Phase 4 需要記憶上局主題，升 `save_version=3`，遷移規則固定為「缺鍵 → 補 `modern_forest`；指向 `enabled=false` → 回退 `default_theme_id` 並提示，不觸發壞檔隔離」（契約 §五 E-5）。
**D-5 舊 `CrystalPanel` 先「降級為休眠」再退役，分四步**：
1. **S1（立即，可與其他工作並行）**：在 `main_panels.gd:19-21` 移除 `CrystalPanel.new()` 與 `setup()`；`main.gd:27` 欄位改為可空（`var tree_panel: CrystalPanel = null`）；移除 `main_panels.gd:45,66,75-77,89-90,113` 的 `tree_panel` 判斷（改為 `if host.tree_panel != null` 保留兼容形狀即可）。效果：**少一個常駐 CanvasLayer，`is_open()` 死狀態消失**。
2. **S2**：`cover_info_panel.gd` 的節點計數改讀 `TalentTree.nodes("crystal").size()`（175）＋標註「舊 145 已退役」。
3. **S3**：`crystal_panel.gd` 加檔頭 `## 【已廢止／DEPRECATED 2026-12-24】僅保留供舊探針引用，禁止新功能`，並在 `tools/audit_project.py` 的輸出中作為已知孤立腳本白名單項登記（與 `sprite_stack.gd` 同列）。
4. **S4（確認無引用後）**：刪 `crystal_panel.gd`、`crystal_tree.gd`（145 節點）——**只在 `grep -rn "CrystalTree\|crystal_panel\|CrystalPanel" scripts/ scenes/ tools/` 只剩註解時才執行**，並同時把 `meta.gd:80-89` 五個舊 API 標記為 `@deprecated` 保留（不刪，因舊探針 `acceptance_probe`／`meta_cache_probe` 仍可能觸及）。
**D-6 不刪 `meta.gd:80-89` 舊 API**，直到 `S4` 之後再單獨評估；刪除屬破壞性變更，需另開 ADR。
**D-7 跨 worktree 兼容三條（強制）**：
- (a) `unlocked` 必須繼續可讀可寫（v0 遷移入口）；
- (b) `CrystalTree.NODES` 的**節點 ID 不得重新命名或刪除**（舊存檔的 `unlocked` 值就是這些 ID）；
- (c) `talent_ranks` 內的 crystal 節點 ID 必須與 `CrystalTree` 的對應 ID 逐字一致（同一套 ID，`meta.gd:391-393` 直接搬遷）。

---

## 3. 備選方案

| 方案 | 優點 | 缺點 | 取捨 |
|---|---|---|---|
| **A. v2 凍結 + 舊介面鏡像（採用）** | 零遷移風險；`meta_cache_probe` 27 PASS 維持 | 短期保留 145 節點的 `CrystalTree` 檔案 | — |
| B. 立即升 v3 並移除 `CrystalTree`／`CrystalPanel` | 乾淨 | 舊存檔 `unlocked` 值無對照表可映射（ID 相同倒是可映射，但無法保證舊 worktree 的探針與封面不炸）；屬破壞性變更 | 否決（延後到 Phase 4+ 單獨提交） |
| C. 用 JSON 取代 `ConfigFile` | 可讀性好、易版本化 | 全部遷移邏輯與壞檔隔離要重寫；`ConfigFile` 已穩定且 `meta_cache_probe` 覆蓋 | 否決 |
| D. 兩個星盤各自存檔 | 隔離 | 兩個檔案可能不同步（買水晶失敗但寫了英雄檔）；備份／隔離翻倍 | 否決 |

---

## 4. 後果

### 4.1 正面
- 存檔契約穩定，Phase 4 的 M7／M9 只需讀寫局內狀態，**完全不碰存檔 schema**（降低壞檔風險）。
- 移除休眠 `CrystalPanel` 實例後，`main_panels.gd` 的模態判定少一條永不成立的判斷，`close_top_modal()` 路徑更短（`:71-81`）。

### 4.2 負面／風險
- `S1` 動到 `main_panels.gd:19-21` 與 `main.gd:27`，屬 **3 處引用耦合**；若某個舊探針直接 `main.get("tree_panel").is_open()` 會拿到 `null` → 必須先用 `grep -rn "tree_panel" tools/` 確認，並在 `S1` 前後各跑一次 `acceptance_probe`／`ui_probe`。
- `unlocked` 鏡像若在未來被新程式誤寫，會造成「真相分裂」（`rank_of` 與 `is_unlocked` 不一致）→ 控制清單 I-12 禁止。
- 舊 `CrystalTree` 的 145 節點與雙星盤 175 節點的差異（30 個）目前**沒有文件說明**；本 ADR 不對它做解釋，只記錄「差 30」這一事實，轉交設計側（`design-strategist`）於後續 GDD 補述。

### 4.3 不變量（控制清單）
- **I-11** `meta.cfg` 的 section/key 名稱與型別不得變更；新增只能加在既有 section 下且必須有預設值讀取（`meta.gd:374-380` 的寫法）。
- **I-12** 任何新程式不得寫 `Meta.unlocked`；只可用 `Meta.rank_of/has_feature/bonus_*`。
- **I-13** `Meta.rank_up()` 是唯一扣款與寫檔入口（`meta.gd:121-138`）；不得繞過它改 `talent_ranks`。
- **I-14** 壞檔隔離必須先另存再重置，禁止直接覆蓋（`meta.gd:326-345` 的既有行為）。
- **I-15** `begin_run()` 必須呼叫 `Balance.reset_run()` 與 `Balance.apply_equipment(hero.loadout)`（`main_campaign.gd:51-52`）——局內狀態的唯一重置點。

---

## 5. 落地順序

1. `tools/grep` 確認 `tree_panel`／`CrystalPanel` 在 `tools/` 的引用面。
2. `S1` 移除 `CrystalPanel.new()`（`main_panels.gd:19-21`）→ 跑 `acceptance_probe`＋`ui_probe`。
3. `S2` `cover_info_panel.gd` 改讀 `TalentTree` → 跑 `ui_probe`。
4. `S3` `crystal_panel.gd` 標 `【已廢止】`；`audit_project.py` 白名單登記。
5. `S4`（後續）刪檔，另開提交。

---

## 6. 驗收

- [ ] `meta.cfg` 在 v0／v1／v2 三種輸入下都能載入且 `save_version` 收斂到 2（`meta_cache_probe` 27 PASS 維持）。
- [ ] 切主題前後 `Meta.essence/hero_points/talent_ranks` 完全一致（契約 T5）。
- [ ] `docs/studio/gdd/economy-shop.md` B5 的「跨局／失敗不寫入 Meta」可由探針斷言：`run_gold`／商店庫存不在 `meta.cfg`（`grep save_now meta.gd:300-311` 無相關 key）。
- [ ] `main_panels.gd` 不再有 `CrystalPanel.new()`；`grep -rn "CrystalPanel" scripts/` 僅剩欄位型別與註解。
- [ ] `grep -rn "CrystalTree" scripts/` 僅剩 `crystal_panel.gd`／`cover_info_panel.gd` 註解（S4 後為 0）。

---

*ADR-003 為 STAGE3-ARCH（Task #8）產出。本輪只寫文件，未修改 `scripts/`／`data/`。*
