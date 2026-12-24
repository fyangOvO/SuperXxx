# ADR-002 · ThemePack 落地、`hero_roster` 與十界主題 ID 對齊

- 狀態：**已接受（Accepted，含 2 項條件）** · 2026-12-24
- 決策者：engineering-lead（程基岩）　·　上游：`docs/studio/gdd/theme-pack-contract.md`、`docs/studio/01a-design-decisions.md` §1.1（C21）、`docs/studio/02-art-bible-v2.md` §2.1.2／§2.1.3／§2.1.4
- 影響檔案（目標）：`scripts/hero.gd`、`scripts/theme_catalog.gd`、`scripts/theme_combat.gd`、`scripts/scene_ambient.gd`、`data/themes/index.json`、`data/themes_combat.json`、`data/scene_ambient.json`
- 關聯：`ADR-004`（動態路徑校驗）、`ADR-001`（顯存口徑）

---

## 1. 上下文（讀碼實測）

### 1.1 現況缺口

| 契約要求 | 現況 | 證據 |
|---|---|---|
| `hero_roster[theme_id] → hero_id` 單鍵映射 | **不存在**，`grep -rn "hero_roster" scripts/ data/` 0 命中 | — |
| 路徑 `hero_<hero_id>_<action>_<DIR>.png` | `_atlas_path()` 第一行就 `return "res://assets/sprites/hero_%s_%s.png" % [action, facing]`（`hero.gd:350-351`），`PIXELLAB_HERO_SKIN=true`（`:37`）使後面 `nosword`／武器層分支（`:353-357`）成為**死碼** | `hero.gd:37,345-359` |
| 缺省回落 H0 別名 | 現況「只有」H0 別名，無 `hero_id` 概念；回落鏈為 action→walk→`Art.HERO_WALK`（`hero.gd:443-454`） | 同上 |
| 10 個統一 `theme_id` | `data/themes/index.json` 只有 `modern_forest`（無 `format_version` 鍵） | 實測檔內容 |
| 三處目錄共用同一 ID 集 | `data/themes_combat.json` 與 `data/scene_ambient.json` 各含 **7 個 C21 已作廢的平行 ID**：`modern_forest, ember_candle, void_cult, sunfire_host, frost_ice, blood_moon, venom_forest` | 兩檔 `themes[].id` 實測 |
| `ThemeCombat` 依 `theme_id` 查特效 | `fx_id()` 拼 `unit_<theme_id>_<slot>`（`theme_combat.gd:106-109`）、`ambient_id()` 拼 `amb_<theme_id>_<slot>`（`:133-136`）；`set_current()` 未知 ID 回退 `DEFAULT_THEME="modern_forest"`（`:7,16-18`） | — |
| `grant_fx_id` 覆蓋 5 技能＋精通 | 只映射 `skill_shock*/skill_frost*/skill_wall*/crystal_shield/aura_heal*/shatter_nova`，**缺 `skill_guard`、`skill_guard_mastery`、`skill_frenzy`、`skill_frenzy_mastery`**；未知 grant 回 `""`（`:161-174`） | — |
| 八項門檻 G1–G8 | `enabled` 僅為 JSON 布林，`ThemeCatalog` 不做任何校驗（`theme_catalog.gd:59,77`） | — |

### 1.2 顯存事實（決定本 ADR 的約束形狀）

- 英雄表實測 4096×576 RGBA、8 幀（`art-bible-v2.md` §2.9；`hero.gd:11-16,479-486` 以 `height>512 → frame=512px` 推導 8 幀）。
- `.import` 實測 `compress/mode=0`（lossless）、`vram_texture:false`、`mipmaps/generate=false` → **單張 ≈ 9.4 MB 未壓縮**，不是 2.4 MB（s3tc 未生效，見 ADR-001 D-4）。
- `hero.gd:117` `_atlas_cache := {}`，`:443-454` 只寫不刪 → 最多 6 動作 × 8 向 = **48 張全駐留 ≈ 450 MB／英雄**。
- `art-bible-v2.md` §2.1.4 契約：同刻只常駐當前主題英雄；按「當前方向＋當前動作」按需加載，預載僅 `idle`+`walk`；新增英雄前必須確認 `Hero` 沒有快取 48 張的引用表。

**結論**：`_atlas_cache` 現況違反 §2.1.4 第 3 條。`hero_roster` 落地若不同時修快取，10 英雄＝10 倍洩漏，故兩者必須同一批交付。

---

## 2. 決策

**D-1 以 `ThemePack` 的 `hero_roster` 作為唯一身分入口**：`hero_id = hero_roster.get(theme_id, "")`；單鍵、單值、禁止陣列（契約 §3.2）。⚠ 措辭校正：**`ThemePack` 是契約裡的名字，專案裡沒有這個 `class_name`**（`grep -rn "class_name ThemePack" scripts/` = 0 命中）——程式的落點是 **autoload `ThemeCatalog`**（`scripts/theme_catalog.gd`，`extends Node`，無 `class_name`）。本 ADR 之後凡寫「`ThemePack.hero_roster`」皆指契約欄位，程式一律走 `ThemeCatalog` 的 API（見 D-11）。
**D-2 `Hero` 取得 `hero_id` 的唯一來源是 `ThemeCatalog`**：新增 `ThemeCatalog.current_hero_id()`（回傳 `hero_roster.get(selected_theme_id, "")`），`Hero` 不自行讀 JSON；`main_campaign.on_theme_chosen()`（`main_campaign.gd:81-95`）在 `ThemeCatalog.select_theme()` 成功後立即讓 `Hero` 重算 `_atlas_path` 並清空 `_atlas_cache`。
**D-3 檔案路徑模板凍結**（與契約 §3.1 逐字一致）：
```
hero_id 非空：res://assets/sprites/hero_<hero_id>_<action>_<DIR>.png
hero_id 為空或該檔不存在：res://assets/sprites/hero_<action>_<DIR>.png   ← 僅 H0 相容別名
兩者皆缺：push_warning 一次（每個 key 只警告一次）+ 沿用 Art.HERO_WALK 佔位
```
**D-4 廢除 `PIXELLAB_HERO_SKIN` 旗標的「短路」語義**：`hero.gd:37` 的常數改為 `USE_HERO_ROSTER := true`，`_atlas_path()` 不再有硬編碼早退（`:350-351`）；`nosword`／武器層分支保留但**由 `hero_roster` 路徑優先**，即 `hero_<hero_id>_<action>_<DIR>` 不存在才進入舊分件回落。
**D-5 `_atlas_cache` 改為有界 LRU（上限 4 張）＋ 只預載 `idle` + `walk` 的當前朝向**；`on_theme_chosen()` 與 `begin_run()` 清空快取；`_overlay_cache`／`_gear_cache` 同步套用上限與清空（`hero.gd:127-128`）。
**D-6 `data/themes/index.json` 升 `format_version=2`，新增欄位全部為「可選」**：`theme_pack_path`、`hero_roster`、`unlock_id`、`version`。`ThemeCatalog._load_catalog()`（`theme_catalog.gd:15-47`）保持**只認 id/display_name/campaign_path/enabled** 的解析路徑（讀到不認得的鍵直接忽略），但新增：讀到 `format_version > CATALOG_FORMAT_SUPPORTED` 時 `push_error` 並拒載（向前失敗要顯式）。
**D-7 `theme_roster` 解析表內建於 `ThemeCatalog`**（10 個 `theme_id → hero_id` 常數表，與 `docs/studio/gdd/theme-pack-contract.md` §3.1 同源），供 `index.json` 尚未帶 `hero_roster` 時作為唯一解析來源；**不在 `hero.gd` 內硬編 10 條字串**。
**D-8 C21 後的 VFX 相容層分兩步，先相容後遷移**：
1. **先建映射（不破壞現況）**：`ThemeCombat` 新增 `LEGACY_THEME_ALIAS := { "ember_candle": "magic", "void_cult": "demon", "sunfire_host": "divine", "frost_ice": "ancient", "blood_moon": "chaos", "venom_forest": "xuanhuan" }`（保 `modern_forest` 自我映射），`set_current(theme_id)` 先查 10 ID、再查別名、皆無才回 `DEFAULT_THEME`。
2. **再遷資料**：`data/themes_combat.json` 與 `data/scene_ambient.json` 的 `themes[]` 由 7 條改為 10 條（`format_version` 由 1 → 2），逐字沿用 `unit_<theme_id>_<slot>`／`amb_<theme_id>_<slot>` 命名規則；**舊 7 條的 `slot_specs`／`enabled` 狀態不得改語義**，只增 ID。
**D-9 `ThemeCombat.grant_fx_id()` 補齊 5 技能全集**（與 `gdd/crystal-active-skills.md` §3.1 對齊）：`skill_guard*`、`skill_frenzy*` 映射到 `unit_<current_theme>_crystal_active`；**未知 grant 仍回 `""`**（維持「未註冊回空字串、呼叫端保留舊行為」的既有契約，`theme_combat.gd:173-174`）。
**D-10 八項門檻 G1–G8 先以「宣告式檢查表」落地，不阻擋既有流程**：新增 `ThemeCatalog.validate_theme(theme_id) -> Dictionary`，逐項檢查並回傳 `{g1..g8: bool, first_failing: String}`；`select_theme()` 在 `enabled=true` 但 `validate` 有 false 時仍允許切換（現況寬鬆），但**記錄 `push_warning`**；Phase 4 再切為硬拒絕。

**D-11 介面與鍵名（回 art-director 2026-12-24 的三個條件）**

她要求三件事才開 H1 48 表的生成卡：欄位名、值域、以及「內建表放哪／JSON 與程式表誰為準」。逐條回答：

| 她的條件 | 本 ADR 的決定 |
|---|---|
| ① 欄位名必須叫 **`hero_roster`** | **接受**。`data/themes/index.json` 的鍵名逐字 `hero_roster`；型別 `Dictionary`；**單鍵** `{theme_id: hero_id}`（禁陣列、禁多英雄）。她的 `grep -rn "hero_roster" scripts/ data/` 門控查法可直接用 |
| ② 值域逐字取 `theme-pack-contract.md` §3.1 十行，且**十行一次內建齊** | **接受**。`ThemeCatalog.DEFAULT_HERO_ROSTER`（`const`）逐字放十行：`modern_forest→h0_forest_monkey`／`modern_street→h1_street_block_patrol`／`modern_corp→h2_corp_data_reaper`／`ancient→h3_ancient_halberdier`／`xuanhuan→h4_xuanhuan_sect_disciple`／`magic→h5_magic_arcane_magus`／`tech→h6_tech_mech_tech`／`demon→h7_demon_abyss_warlock`／`divine→h8_divine_celestial_paladin`／`chaos→h9_chaos_rift_chimera`。H1–H9 的檔案還不存在時走 D-3 的 fallback（回 `hero_<action>_<DIR>.png`）→ **不會壞**，B-5 的「H1 不得進 `assets/sprites/`」前提由此解除 |
| ③ 內建表放在哪／`index.json` 升 `format_version=2` 後誰為準 | **兩者都在，優先序明確**：<br>**解析順序**＝`index.json` 的 `hero_roster`（需 `format_version >= 2` 且該鍵存在）→ `ThemeCatalog.DEFAULT_HERO_ROSTER`。<br>**兩者都有且逐鍵不一致** → `push_error`（D-7 尾段），**以 JSON 為準**（資料優先於程式，方便美術不改程式就換人）。<br>**沒有任何 `ThemePack` 物件／類**：契約的「ThemePack」在實作上就是 `index.json` ＋ `data/themes/<id>/campaign.json`。 |

**API（三個方法，全在 `ThemeCatalog`，`S1-01` 實作）**：

```gdscript
const DEFAULT_HERO_ROSTER := { "modern_forest": "h0_forest_monkey", ... }  # 10 鍵，逐字同 GDD §3.1
func hero_roster() -> Dictionary          # 合併後的有效表（JSON 優先）——斷言用，正常路徑不用它
func hero_id_for(theme_id: String) -> String   # 查不到 → ""（呼叫端走 fallback，不 crash）
func current_hero_id() -> String          # = hero_id_for(selected_theme_id)  ← Hero 的唯一入口（D-2）
```

> **對齊注（2026-12-24 主理人裁定；Sprint-2 `06-sprint-02-plan.md` §3.1／`S1-01` 卡面實際落地 `4087580`）**：上面 `hero_id_for` 那行的「**查不到 → `""`（呼叫端走 fallback）**」**已改由 roster 統一回落** —— 未知／空 `theme_id` 直接回 **`h0_forest_monkey`**（`const HERO_ROSTER_FALLBACK`），**不再回空字串**、不再由呼叫端各自回落；因此 `hero_id == ""` 的分支不再出現。原文保留為歷史，實作與契約（`gdd/theme-pack-contract.md` §3.3）以本注為準。
> 其餘不變：`hero_roster()` 回**合併後的有效表**（JSON 優先）且是**副本**；JSON 與 `DEFAULT_HERO_ROSTER` 逐鍵不一致時 `push_error` **以 JSON 為準**；`current_hero_id()` 仍是 Hero 的唯一入口（D-2）。

**給她的檔名確認**：`hero_h1_street_block_patrol_<action>_<DIR>.png`（action ∈ `idle/walk/attack/attack_wave/hurt/dead`，DIR ∈ 8 向，4096×576，8 幀，基線 y=518）→ **與 D-3 的模板逐字相符，可以開生成卡**。

---

## 3. 備選方案

| 方案 | 優點 | 缺點 | 取捨 |
|---|---|---|---|
| **A. 契約落地（採用）** | 與 GDD／美術聖經逐字一致；H1 48 表有合法落點 | 需同時改 4 個腳本＋2 個 JSON | — |
| B. 每個主題複製一份 `hero.gd` | 零耦合 | 違反 `theme-roadmap.md`「共用底座」；10 份分叉無法維護 | 否決 |
| C. 用 `theme_id` 直接當檔名前綴（`hero_<theme_id>_...`） | 少一層映射 | 與 `art-bible` §2.1.2 的 `hero_id` 表衝突（如 `modern_forest` vs `h0_forest_monkey`）；`theme_id` 未來可能一界多英雄 | 否決 |
| D. 把 48 表打成一張 24576×576 的圖集 + `AtlasTexture` | 單檔載入 | 顯存仍 9.4 MB／48 張同時駐留，違反 §2.1.4；byte 級 diff 與美術審查不可行 | 否決 |
| E. 先做 `hero_roster` 再做顯存快取 | 進度快 | 10 英雄時直接爆記憶體（450 MB／英雄） | **否決（本 ADR 要求同批）** |

---

## 4. 後果

### 4.1 正面
- **H1 48 表解鎖**：`art-bible-v2.md` §2.1.3 的硬規則（`hero_roster` 落地前禁止 H1 進 `assets/sprites/`）獲得解除條件。
- 主題切換成為**單一動作**：`on_theme_chosen()` 一處同時更新 Hero 路徑、快取、VFX、SceneAmbient、戰役（`main_campaign.gd:81-95`）。
- 顯存回到 §2.1.4 預算：常駐 ≤ 4 張 ≈ 37.6 MB／英雄（未壓），而非 450 MB。

### 4.2 負面／風險
- `hero.gd` 需改動 5 處（`:37,117,127-128,345-359,443-454`），屬 ADR-005 的 `hero.gd` 拆分範圍邊界外的小改；**改動必須先有 `hero_probe` 補強斷言**（見 §6）。
- `data/themes_combat.json` 由 7 → 10 主題會影響 `tools/build_theme_combat.mjs`／`build_scene_ambient.mjs`／`export_pixelfx_skills.mjs` 的重建管線（假設 `tools/README.md` 第 2 節所述生成關係仍成立）；重建後 `Fx` manifest 的 key 會增加，需 `Fx.has_effect()` 全綠才行。
- 若在 `index.json` 寫了 `hero_roster` 卻與 `ThemeCatalog` 內建表不一致，會出現兩個真相 → **D-7 規定 `index.json` 若提供 `hero_roster`，以 JSON 為準並與內建表比對，不一致則 `push_error`**。

### 4.3 不變量（控制清單）
- **I-6** `assets/sprites/` 下不得出现不带 `hero_id` 的**新增** `hero_*` 48 表；`hero_<action>_<DIR>.png` 只作為 H0 別名，不得寫入新內容。
- **I-7** `hero_id` 只能來自 `ThemeCatalog`（`hero_roster` 或內建表），`hero.gd` 內不得硬編 hero slug。
- **I-8** `_atlas_cache`／`_overlay_cache`／`_gear_cache` 必須有上界與清空點（`on_theme_chosen`、`begin_run`）。
- **I-9** `ThemeCombat.set_current()` 對任何未知字串都不得崩，必須回 `DEFAULT_THEME`（現行為 `theme_combat.gd:18`）。
- **I-10** `grant_fx_id()` 對未註冊 grant 回 `""`，呼叫端必須容忍空字串（`crystal.gd:131` 已有此判斷）。

---

## 5. 落地順序（給 Phase 4 的 Epic 拆分）

1. **S-1 探針先行**：`tools/hero_roster_probe.gd` — 驗 `ThemeCatalog.current_hero_id()` 對 10 個 ID 的回傳、`_atlas_path()` 三種情形（有表／H0 別名／全缺）的字串相等、`_atlas_cache.size() ≤ 4`。
2. **S-2 `ThemeCatalog`**：內建 10 ID 表 + `current_hero_id()` + `validate_theme()`；`index.json` 升 `format_version=2`（可加欄位但先不啟用新主題）。
3. **S-3 `Hero`**：`_atlas_path()` 改 `hero_roster` 優先；LRU 快取；`on_theme_chosen` 觸發重載。
4. **S-4 `ThemeCombat`**：`LEGACY_THEME_ALIAS` + `grant_fx_id` 補 2 技能；`data/*.json` 10 ID 遷移（先 `enabled=false` 新 6 ID）。
5. **S-5 回歸**：`hero_probe`、`ui_probe`、`theme_select_probe`、`full_campaign_probe`、`acceptance_probe` 全綠 + 新增 `hero_roster_probe`。

---

## 6. 驗收

- [ ] `hero_roster` 在 `scripts/`、`data/` 至少 1 處命中，且 `ThemeCatalog.current_hero_id()` 有 10 條解析。
- [ ] `_atlas_path()` 對 H0 回傳與現行**逐字相同**（相容性零回歸）：`hero_walk_SE.png`。
- [ ] `_atlas_cache.size()` 在連續切 8 向 × 6 動作後 ≤ 4。
- [ ] `data/themes/index.json` 有 `format_version: 2`；舊 `ThemeCatalog` 讀新檔仍正常（相容反向測試）。
- [ ] `data/themes_combat.json`／`data/scene_ambient.json` 的 `themes[].id` 為 10 個統一 ID、0 個 C21 作廢 ID（T1 驗收項）。
- [ ] `grant_fx_id("skill_guard")` 非空、`grant_fx_id("skill_frenzy_mastery")` 非空、`grant_fx_id("nope")` 為 `""`。
- [ ] `--headless` 全流程 `full_campaign_probe` 10 PASS 維持。

---

*ADR-002 為 STAGE3-ARCH（Task #8）產出。本輪只寫文件，未修改 `scripts/`／`data/`／`assets/`。*
