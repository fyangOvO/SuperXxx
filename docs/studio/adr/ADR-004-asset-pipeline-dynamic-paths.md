# ADR-004 · 動態素材路徑的構建期／啟動期校驗與幀數口徑

- 狀態：**已接受（Accepted，含 1 項條件）** · 2026-12-24
- 決策者：engineering-lead（程基岩）　·　上游：`docs/studio/02-art-bible-v2.md` §2.8／§2.9／§8.8（E-4、E-5）、`docs/studio/gdd/theme-pack-contract.md` §3.4、`tools/audit_report.json`
- 影響檔案（目標）：`scripts/enemy.gd`、`scripts/hero.gd`、`scripts/hero_rig.gd`、`scripts/forest_battlefield.gd`、`scripts/iso_terrain.gd`、`tools/audit_project.py`、新增 `tools/verify_asset_manifest.py`、`export_presets.cfg`（唯讀核對）
- 關聯：`ADR-002`（`hero_roster` 路徑）、`ADR-005`（`enemy.gd`／`hero.gd` 拆分）

---

## 1. 上下文（讀碼與實測）

### 1.1 現況：7 組動態路徑，4 組會靜默降級

| 組 | 模板 | 出處 | 缺檔行為 |
|---:|---|---|---|
| D1 敵人表 | `assets/sprites/%s_idle.png`、`%s_%s.png` | `enemy.gd:228,237` | **靜默**：`_setup_sheet()` 第 2 行 `if not ResourceLoader.exists(idle): return`（`:228-229`）→ 整隻怪退回 `Art.*` 色塊佔位，**無任何警告**；單一 state 缺檔 → `_optional_texture()` 回 `null`（`:217-220`），`_play_sheet_state()` 落回 idle（`:251-258`） |
| D2 英雄圖集 | `hero_%s_%s.png`、`hero_%s_nosword_%s.png`、`gear_weapon_%s_%s_%s.png`、`gear_%s_%s_%s_%s.png`、`hero_gear_%s_%s_%s_0118.png` | `hero.gd:351,356,361,419,424` | 三層回落 action→walk→`Art.HERO_WALK`（`:443-454`），**無警告** |
| D3 分件回落 | `anim_iso/hero_%s.tres`、`weapon_r_%s.png`、`%s_%s.png`、`body_%s_%s.png` | `hero_rig.gd`（4 行） | `hide_character_parts()`（`:329-330,349`）**無警告** |
| D4 森林物件 | `assets/terrain/` + `obj["file"]`／`prop["file"]` | `forest_battlefield.gd`（2 行）、`iso_terrain.gd`（1 行） | 無存在性檢查，直接 `load`（缺檔＝執行期錯誤日誌一次） |
| D5 主題特效 | `unit_<theme>_<slot>`／`element_attack_<el>`／`amb_<theme>_<slot>` | `theme_combat.gd:109,124,136` | `Fx.has_effect()` 先問後播（`crystal.gd:124`、`tower.gd:144`）→ **安全且可預期** |
| D6 技能特效 | `data/skills.json` 的 skill id → manifest key | `skill_fx.gd:54` | 跳過播放，回 `null`（`skill_runtime.gd:4` 註明「不影響傷害邏輯」）→ **安全** |
| D7 裝備變體 | `GEAR_VARIANT_CODES`（`hero.gd:25-36`）× slot × action × facing | 同 D2 | 同上 |

`tools/audit_report.json` 的 `dynamic_lines` 共 **15 行**，即上表 D1–D4 ＋ D7 的聯集（D5/D6 為字串拼接，正則抓不到）。

### 1.2 現況審計的三個盲點

1. **目錄前綴近似**：`tools/audit_project.py:93-118` 對動態行只把 `res://.../` 整個目錄前綴登記為「可達」→ `assets/sprites/hero_*.png` 48 張**一律算已使用**，即使某一張實際從來沒被任何 `(action, facing)` 組合命中，也不會有異常。
2. **靜默降級無信號**：§1.1 D1/D2/D3 的缺檔行為都不寫 log、不計數 → CI 與探針都看不到「這隻怪其實沒有表」。
3. **未命中素材 1,101 件（67.8 MB）**：`tools/audit_report.json` 實測 `unused_assets=1101`、`duplicate_groups=48`。其中大部分是 `assets/_source`／`_standby`（已排除出包），但無法區分「刻意保留」與「真的漏接」。

### 1.3 E-4 幀數口徑（實測）

| 檔 | 尺寸 | 幀數＝寬/高 | 文件／常量口徑 |
|---|---|---:|---|
| `assets/sprites/wolf_idle.png` | 3840×768 | **5** | `art-asset-register.md` 記「6144×768 / 8 幀」→ 漂移 |
| `assets/sprites/wolf_walk.png` | 6144×768 | 8 | — |
| `assets/sprites/wolf_attack.png` | 3840×768 | **5** | `enemy.gd:31` `WOLF_ATTACK_TIME := 8.0/12`（註解「完整播放 8 幀」） |
| `assets/sprites/wolf_hurt.png` | 3072×768 | **4** | `enemy.gd:32` `WOLF_HURT_TIME := 8.0/12` |
| `assets/sprites/wolf_death.png` | 3072×768 | **4** | `:376` 用 `float(_wolf_frames)/WOLF_DEATH_FPS`（正確，動態） |
| `assets/sprites/boar_idle.png`／`boar_move.png`／`boar_attack.png`／`boar_hurt.png`／`boar_death.png` | 3840×768／6144×768／3840×768／3072×768／3072×768 | **5／8／5／4／4** | `SHEET_INFO` 無幀數字段，靠 `enemy.gd:266` `int(width/height)` 動態推導（正確） |

**碼內影響**：`_wolf_frames` 是動態的（`:354`），但兩個**時序常數**寫死 8 幀：
- `:363` `_attack_left = WOLF_ATTACK_TIME`（0.667 s）→ 實際 5 幀 @12fps 只需 0.417 s，**多出的 ~0.25 s 停在末幀**（`mini(..., _wolf_frames-1)` 夾住）。
- `:857` `_hurt_left = … else WOLF_HURT_TIME`（0.667 s）→ 實際 4 幀 @12fps 只需 0.333 s，**多出 ~0.33 s 停幀**。
- 對照 `_play_sheet_state()`（`:270`）與 `_begin_wolf_death()`（`:376`）都正確使用動態幀數——即**只有狼的 attack／hurt 兩個常量是錯的**。

---

## 2. 決策

**D-1 建立「素材清單（asset manifest）」作為動態路徑的唯一真相**：新增 `tools/verify_asset_manifest.py`，把 7 組模板的**展開規則**寫成顯式程式碼（不是猜），輸出 `data/asset_manifest.json`（或 `tools/asset_manifest.json`，不進執行期）：
```
{ "generated_at": "...", "groups": {
   "enemy_sheets": [{kind, state, path, exists, frames}],
   "hero_atlases": [{theme_id, hero_id, action, facing, path, exists, frames}],
   "hero_parts":   [{action, dir, path, exists}],
   "terrain_objects": [{id, path, exists}],
   "theme_fx": [{theme_id, slot, fx_id, registered}],
   "skill_fx": [{skill_id, fx_id, registered}],
   "gear_variants": [{slot, code, action, facing, path, exists}]
}}
```
**D-2 校驗分三層，全部可 headless 重跑**：
- **L1 構建期（離線）**：`verify_asset_manifest.py` 逐條比對 `exists` 與 `frames`，任何 `exists=false` 的項目以非零退出碼回報；`tools/audit_project.py` 的 `--strict-assets` 模式加註「本清單未覆蓋的素材」而不靜默通過。
- **L2 啟動期（執行期自檢）**：`Enemy`／`Hero`／`ForestBattlefield` 在首次解析失敗時 `push_warning` **並** 累加到全域計數器（`Enemy.MISSING_SHEETS: Dictionary`、`Hero.MISSING_ATLASES: Dictionary`、`ForestTerrain.MISSING_OBJECTS: Dictionary`），鍵為模板 key、值為路徑；可由探針讀取。
- **L3 回歸期**：新增 `tools/asset_audit_probe.gd/.tscn`（headless），啟動主場景一幀後 Assert 三張缺失表為空、並斷言 `hero` 48 表全部 `frames == 8`、`wolf/boar` 的 `frames` 與 manifest 一致。
**D-3 消滅三處靜默降級（改「可觀測降級」）**：
- `enemy.gd:228-229`：`return` 之前 `push_warning("Enemy: missing idle sheet for %s: %s" % [sheet_name, path])` ＋ `MISSING_SHEETS[...] = path`；**行為不變（仍退回佔位）**，改的是可觀測性。
- `enemy.gd:217-220` `_optional_texture()`：加 `push_warning` 與計數（同一 path 只警告一次，避免 120 敵刷屏）。
- `hero.gd:443-454` `_atlas_texture()`：三層回落中任一層觸發時記 `MISSING_ATLASES[key]`；`Art.HERO_WALK` 兜底仍保留（保命線，不可刪）。
- `hero_rig.gd:329-330`：`hide_character_parts()` 前記一次 `PART_FALLBACKS` 計數。
- `forest_battlefield.gd`／`iso_terrain.gd` 的 `assets/terrain/` + `file`：改 `if not ResourceLoader.exists(p): push_warning + 跳過該物件`（今日是「交給 load 去炸」）。
**D-4 幀數口徑統一為「寬 ÷ 高（正方形幀）」推導，禁止在常數裡寫死幀數**：
- 刪 `WOLF_ATTACK_TIME`／`WOLF_HURT_TIME` 兩個常數（`enemy.gd:31-32`），改用 `_frames_of(path) / fps`（與 `:376` 同一寫法）→ `_attack_left`／`_hurt_left` 不再依賴「8」。
- `SHEET_INFO`（`:46-63`）補上實測 `frames` 作為**文件性欄位**（不驅動執行期，只給 manifest 校驗比對），值由 `verify_asset_manifest.py` 寫入／核對，避免再漂移。
- 同步修正登記文件：`design/art-asset-register.md` 的「6144×768 / 8 幀」改為實測值（wolf/boar idle 5、attack 5、hurt 4、death 4、walk/move 8）——**由美術側（art-director）執行**，本 ADR 只提介面。
**D-5 `export_presets.cfg` 排除合規（E-5，已完成）**：第 11 行已含 `assets/stacking/*,.tmp_art_review/*,docs/*`，與原有 `assets/_source/*,assets/_standby/*,_archive/*,design/*,tools/*,pixel_chars/*,*.miora,…` 併列。本 ADR 只把它列為**長期不變量**並加進校驗（見 §4.3 I-19），不再改設定。
**D-6 `assets/terrain/manifest.json` 與 `data/forest/asset_specs.json` 的關係維持現狀**（前者為執行期清單、後者為配置資料），但 `verify_asset_manifest.py` 需同時檢查兩者列舉的 `file` 都存在於 `assets/terrain/`。

---

## 3. 備選方案

| 方案 | 優點 | 缺點 | 取捨 |
|---|---|---|---|
| **A. 顯式展開表 + 三層校驗（採用）** | 能在離線一次抓完；執行期零新增依賴；不改變任何玩法行為 | 需要維護一支新 Python 工具（~200 行）與一支探針 | — |
| B. 只加執行期警告（不做清單） | 改動最小 | 警告只在真的跑到時才出現（48 表要跑 48 次才發現）；CI 無法攔 | 不足 |
| C. 改成「資源索引 JSON，執行期只查表不拼字串」 | 最乾淨、可完全靜態化 | 動到大範圍 `hero.gd`／`enemy.gd`（ADR-005 的拆分範圍，時機未到） | 延後（Phase 4 拆分後可選） |
| D. 用 `DirAccess` 掃目錄並把缺檔直接 `assert` 崩潰 | 問題一定被看見 | 發佈版崩潰風險（缺一張特效圖就開不了遊戲），違反「特效缺失不得造成技能失效」的既有契約（`crystal-active-skills.md` §五 E-5） | 否決 |
| E. 把 `s3tc`／`compress/mode` 打開來省體積（回應 1,101 未命中 67.8 MB） | 減少包體 | 未命中素材根本不會進包（多數在 `_source`／`_standby`，已於 exclude）；開壓縮會破像素門禁（見 ADR-001） | 否決 |

---

## 4. 後果

### 4.1 正面
- 「缺表」從**不可觀測**變成**可有數**（L1 離線報表 + L2 執行期計數 + L3 探針斷言），對齊契約 §3.4 的 G8「48/48 存在」與 §七「命名一致性 10/10」。
- 消掉 3 個硬編常數錯誤來源（`:31-32`），狼／boar 的 attack/hurt 時序回到實際幀數。
- ADR-002 的 `hero_roster` 路徑可直接餵進 manifest（`hero_atlases` 組的 key 含 `theme_id/hero_id`），兩者同一批可測。

### 4.2 負面／風險
- 新增一支 Python 工具與一個探針 → 工具鏈面積變大；必須寫進 `tools/README.md`（由 engineering 維護），否則下個人不知道要跑。
- L2 的警告若打在熱路徑（每次 `_optional_texture` 呼叫）會刷屏 → 必須**每個 path 只警告一次**（用 Dictionary 去重）；本 ADR 把這列為 I-18。
- `data/asset_manifest.json` 是「生成物」，**不得**手改；若進 git 需在檔頭寫 `generated by tools/verify_asset_manifest.py — do not edit`。

### 4.3 不變量（控制清單）
- **I-16** 任何 `res://` 動態拼接必須能被 manifest 的一組展開規則覆蓋；新動態路徑沒進 manifest 視為未完成。
- **I-17** 幀數只能由 `寬 ÷ 高` 或 manifest 提供；禁止在 `const` 裡寫死幀數（`enemy.gd:31-32` 為歷史例外，須移除）。
- **I-18** 執行期缺失警告每個路徑只發一次；不得改為 `assert`／`push_error` 造成遊戲不可啟動。
- **I-19** `export_presets.cfg:11` 的 `exclude_filter` 必須恆含：`assets/_source/*`、`assets/_standby/*`、`_archive/*`、`design/*`、`tools/*`、`pixel_chars/*`、`*.miora`、`assets/stacking/*`、`.tmp_art_review/*`、`docs/*`。
- **I-20** `assets/` 下不得存在 0 不透明像素的「空圖」（P0 事故的直接教訓：`tower_top_4dir.png` 曾 384×64 / 0 opaque）。manifest 校驗需對每張表加 `opaque_pixels > 0` 斷言。

---

## 5. 落地順序

1. `verify_asset_manifest.py`（含 `opaque>0` 與 `frames` 斷言）→ 產出第一版 manifest，記錄現況缺項（預期：0 缺表，`assets/sprites` 48 表齊）。
2. `asset_audit_probe.gd/.tscn`（L3）→ headless 跑一次，作為 Phase 4 的守門探針。
3. `enemy.gd` 三處警告＋計數（D-3）→ 跑 `wolf_probe`（27 PASS）／`wolf_actions_probe`（28 PASS）／`forest_enemy_sheet_probe`。
4. `enemy.gd:31-32` 兩個常數移除（D-4）→ 再由 `wolf_probe` 斷言 attack 時長＝`frames/fps`。
5. `hero.gd:443-454`／`hero_rig.gd:329-330`／`forest_battlefield.gd`／`iso_terrain.gd` 警告＋計數。
6. 交 art-director 改登記表數字（E-4）。

---

## 6. 驗收

- [ ] `python tools/verify_asset_manifest.py --check` 退出碼 0，輸出 7 組、0 缺項，且每張表 `opaque_pixels > 0`。
- [ ] `enemy.gd` 不再含 `WOLF_ATTACK_TIME`／`WOLF_HURT_TIME` 常量；`grep -n "8 幀" scripts/enemy.gd` 0 命中。
- [ ] 故意把 `assets/sprites/wolf_idle.png` 改名後跑 `asset_audit_probe`：探針失敗且 `MISSING_SHEETS` 含該路徑（可回退測試）。
- [ ] `export_presets.cfg:11` 逐項比對 I-19 清單全在。
- [ ] `tools/README.md` 已登錄新工具（由 engineering 在實作批次補）。
- [ ] 既有回歸不降：`forest_enemy_sheet_probe` 188/188、`wolf_probe` 27、`wolf_actions_probe` 28。

---

*ADR-004 為 STAGE3-ARCH（Task #8）產出。本輪只寫文件，未修改 `scripts/`／`tools/`／`export_presets.cfg`／`assets/`。*
