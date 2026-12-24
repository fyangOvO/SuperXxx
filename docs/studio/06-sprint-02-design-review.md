# Sprint-2 Wave 1 · 設計評審（Design Review · 滾動）

- 評審者：文策淵（design-strategist）　·　開卷：2026-12-24 夜（Sprint-2 開卡）
- 評審對象：`06-sprint-02-plan.md` §2 的 **7 項**（`S1-01`／`S1-03`／`S2-07`／`S7-11`／`DEBT-det0`／`probe_hud_pointer` 輪詢化／`assets/terrain/manifest.json` 21→36）
- 評審依據：`06-sprint-02-plan.md`、`04-epics-stories.md` 各卡 DoD、`01-design-baseline.md` §3.4.1（10 對凍結表）、`gdd/theme-pack-contract.md` §3.2／§3.3／§4.1、`adr/ADR-002` D-2／D-11、`01a-design-decisions.md` §六（**U7**）、`03-accessibility-spec.md` §4 `I-05`／`I-06`、`03-architecture-review.md` §8（BLK 表）
- 評審範圍：**只問「設計對不對、有沒有越界」**；不評工時、不評程式品質、不重複 `06-sprint-02-qa.md` 的測試項
- 本文件**不重複**計劃表的 Story 描述，只寫設計判定、證據與記錄項
- **版本**：**v1.0（2026-12-24 夜，滾動開卷）**—— 已收 `S1-01`（`4087580`）PASS、`S1-03`（`187c05b`）PASS、`terrain manifest`（`1046241`）PASS；餘 4 項（`S2-07`／`S7-11`／`DEBT-det0`／`probe_hud_pointer`）待工程 hash 後續填

---

## 1. 滾動判定表

| 順序 | 項 | 提交 | QA 獨立複跑 | 設計評審 | 一句話結論 |
|---:|---|---|---|---|---|
| 1 | `S1-01` `hero_roster[theme_id] → hero_id` | `4087580` | 待 | **PASS** | 10 對逐字、API 回副本、未知回落 H0、舊解析兼容（§2） |
| 2 | `S1-03` `hero.gd::_atlas_path()` 走 `hero_id` | `187c05b` | 待 | **PASS** | `hero_id` 唯一來源為 `ThemeCatalog`、H0 別名回落、`nosword` 活碼保留（§3） |
| 3 | `S2-07` `gen_pixel_ui.py` 合併式 manifest ＋ 覆蓋守衛 | — | — | 待審 | — |
| 4 | `S7-11` 字體檔對齊（裁定 ②／`U7`） | — | — | 待審 | — |
| 5 | `DEBT-det0` `det == 0` ×16 清查 | — | — | 待審 | — |
| 6 | `probe_hud_pointer` 對照組輪詢化 | — | — | 待審 | — |
| 7 | `terrain manifest` objects 21→36 | `1046241` | 待 | **PASS** | 舊 21 條 deep-equal、新 15 條 anchor 與 `forest_battlefield.gd` 逐條相符（§4） |

**整體設計門控**：**滾動中**——已審 3 項全 PASS、無阻斷項；待審 4 項。**BLK-2 的四項關閉判據工程證據已齊，最終關閉條件＝QA 獨立複跑通過**（§5）。

---

## 2. `S1-01`（`4087580`）設計評審：**PASS**

> 卡面：`04-epics-stories.md` EPIC-1 `S1-01`；計劃：§2 第 1 項／§3.1（頂層 `hero_roster` 形狀裁定）。評審方式：讀碼（`scripts/theme_catalog.gd`、`data/themes/index.json`）＋ 看提交內容；**我未跑探針**（本波硬規則：工程跑探針期間其他人不啟 Godot）。

| 卡面 DoD | 核 | 證據 |
|---|---|---|
| `format_version` 升 2 | ✅ | `data/themes/index.json:1` `"format_version": 2`；numstat `13 / 0`（純新增） |
| 頂層 `hero_roster` 10 對與 `01-design-baseline.md` §3.4.1 逐字一致 | ✅ | 逐行比對 `01-design-baseline.md:238-247`：**10/10 一致**（含 `xuanhuan`／`divine` 這類易錯行；`ancient` 的建築分類同名陷阱另記在基線 §3.4.1） |
| `hero_roster()` 回副本 | ✅ | `theme_catalog.gd:133-137` 先 `DEFAULT_HERO_ROSTER.duplicate()` 再覆寫 → 改返回值不動內部；探針 `:91-95` 實測「改它不影響 `hero_id_for`」 |
| `hero_id_for()` 十主題解析 ＋ 未知回落 H0 | ✅ | `:141-146` 三分支（JSON → 內建表 → `HERO_ROSTER_FALLBACK`）；探針 `:103`（十主題）／`:106`（`no_such_theme`）／`:109`（空串） |
| `current_hero_id()`（ADR-002 D-2 唯一入口） | ✅ | `:150-151` `hero_id_for(selected_theme_id)`；探針 `:115-118` |
| 舊解析向前相容 | ✅ | `get("format_version", 1)`／`get("hero_roster", {})`；`_themes` 解析一字未改；探針 `:67` `theme_count() >= 1` |
| 守門探針口徑（主理人已接受新探針） | ✅ | `probe_hero_roster.gd` **靜態 20 個 `_check`**（`:41/46/49/54/59/63/67/69/70/71/75/80/84/89/93/103/106/109/115/118`）；README 已登記 `[ROSTER] RESULT pass=20 fail=0` |
| `face_snapshot` 重錄 | ✅ | numstat `6 / 0`，hunk 全 `+`（3 `const` ＋ 3 `func`），**無既有行改寫** → 合 I-22「只增不改」 |
| 探針實跑值（20/0、`probe_boot` 35/0、`probe_face_snapshot` 2/0） | 採信工程回報 | 我未復跑；獨立復跑歸 QA |

**另核到兩處加分（不在 DoD、合 ADR）**：`format_version > 2` 顯式拒載（D-6，`:46-48`）；JSON 與內建表不一致時 `push_error` 但**以 JSON 為準**（D-11③，`:59-61`）。

**記錄 V-1（卡面勘誤，已改）**：`S1-01` 卡「守門」欄原寫 `probe_hero_anim`（含 `hero_id` 解析），實際另起 `probe_hero_roster`（20 條）。已於 `04-epics-stories.md` 改為「`probe_hero_roster`（20 條…）＋ `probe_boot`／`probe_face_snapshot`」，並註明「卡面勘誤 2026-12-24：`probe_hero_anim` 的 `hero_id` 回落斷言歸 `S1-03`（16→22）」。**這是設計口卡面的筆誤，不是工程的偏差。**

**記錄 V-2（範圍提醒，已改）**：`S1-02` 卡原寫「`index.json` 升 `format_version: 2`；`ThemeCatalog` 校驗版本與八項門檻 G1–G8」，但 `format_version=2` 與版本校驗（`CATALOG_FORMAT_SUPPORTED`／D-6 拒載）已隨 `4087580` 落地 → `S1-02` **實際只剩 G1–G8 門檻校驗**。已在 `S1-02` 卡面就地標「~~升 `format_version: 2`~~ 已由 `S1-01` 前置完成；本卡實際只剩這半」，免得 Wave 2 重做一遍。

**設計面結論**：① 「一主題一英雄」硬約束仍在（`hero_roster` 單鍵單值、禁陣列）；② 未知／空 `theme_id` 回落 `h0_forest_monkey` **不會造成主導策略**——八項門檻 G8 擋住「素材未齊就啟用」，回落只是不崩的保險（與 `theme-pack-contract.md` §五 E-2 同口徑）；③ a11y 不受影響（無字號／色票／鍵盤路徑改動）。

---

## 3. `S1-03`（`187c05b`）設計評審：**PASS**

> 卡面：`04-epics-stories.md` EPIC-1 `S1-03`；計劃：§2 第 2 項／§3.3（D-項預警）。評審方式：讀 `scripts/hero.gd`、`git show 187c05b`、`tools/probes/probe_hero_anim.gd`、`tools/probes/README.md`。

| 卡面 DoD／預警 | 核 | 證據 |
|---|---|---|
| `_atlas_path()` 先問 `ThemeCatalog.current_hero_id()` | ✅ | `hero.gd:379-380`（`hero_id` 不硬編 10 條字串） |
| `hero_id ≠ H0` 且專屬檔存在 → 用 `hero_<hero_id>_<action>_<DIR>.png` | ✅ | `:381-384`；存在性查詢快取在 `_has_roster_atlas()` `:398-405` |
| 否則回落 H0 相容別名 | ✅ | `:393-394`（`alias_path` 先賦值再 `return` → BLK-2 判據③「字面量直接 return」全檔 0 命中） |
| H0 只有別名檔 | ✅ | `HERO_ID_ALIAS_ONLY := "h0_forest_monkey"`（`:45`）＋ `:381` 判斷 |
| 缺表每 `hero_id` 只 warn 一次 | ✅ | `:409-414`（`_roster_warned`）；探針 `:154-155` 驗「恰一鍵」；README 新增 **W6** 白名單「恰 1 行」 |
| `_atlas_texture` 快取鍵帶 `hero_id` | ✅ | `:500-501`（`current_hero_id() + "｜" + action + "_" + facing`）→ 換主題不沿用上一英雄圖集 |
| **`nosword` 活碼保留（本卡最大修正）** | ✅ | `:388-391` 分支保留；`ls assets/sprites ｜ grep -c nosword` = **0** → 今日行為不變；卡面已勘誤（見 V-3） |
| 刪 `PIXELLAB_HERO_SKIN` 短路 | ✅ | `git show` 刪 2 行（`- if PIXELLAB_HERO_SKIN:` ＋ 其 `return`）；旗標仍在 `:455`／`:474`（`_refresh_weapon_overlay`／`_refresh_gear_overlays`）使用，未動 |
| `probe_hero_anim` 16→22（+6） | ✅ | diff `+32 / 0`、6 個 `_check`：`current_hero_id` 為 H0／切 `modern_street` → `h1_street_block_patrol`／H1 缺表 48 條全回落別名／warn-once／`_roster_path_cache` 48 條／還原主題後仍走 H0 別名 |
| `face_snapshot` 重錄 | ✅ | numstat `1 / 0`（`+ const HERO_ID_ALIAS_ONLY`），純新增（I-22） |
| README 同步 | ✅ | `probe_hero_anim` 計數 16→22；新增 **W6**（探針誘發、非引擎噪聲、恰 1 行） |
| BLK-2 判據 ②③④ | ✅ | ② `hero_id` 走 `ThemeCatalog`（本卡）；③ 見上「先賦值再 return」；④ 48 條路徑與拆前同一集合（探針第一段既有 48 條斷言未改） |

**記錄 V-3（卡面勘誤，已改）**：`S1-03` 卡原寫「**刪 `nosword` 死碼**（`:353-357`）」——**已過時**：`hero.gd:388-391` 的 `nosword` 分支是**活碼**（裝備武器時的無劍底板 ＋ 武器層，`WEAPON_ACTIONS` 依賴，`:388` 條件為 `_weapon_variant != "" and WEAPON_ACTIONS.has(action)`）。已在卡面改為「**保留 `nosword` 活碼**（`:388-391`）＋ 卡面勘誤說明（原指過時、不得刪；今日無素材檔、行為不變）」。工程未盲刪，**這是設計口卡面寫錯、工程查實後回報**的正面案例。

**記錄 V-4（探針手法，非阻斷）**：`probe_hero_anim.gd:142` 直接 `tc.set("selected_theme_id", "modern_street")`（`:160` 還原），**沒走 `select_theme()`** —— 因為 `modern_street` 還不在 `themes[]`（不 enabled），`select_theme()` 會拒。設計側**接受**此手法（本卡只驗「路徑回落」，屬單元級；「主題可否被選」是 G1–G8 的守門，歸 `S1-02`）。**建議**：在探針註釋與 README 標明「direct field write，非 `select_theme()` 路徑」，免得後人誤讀成「`modern_street` 已可選」。

**記錄 V-5（快取上界，對 I-8／G-7，Sprint-3 處理）**：`_atlas_cache` 鍵帶 `hero_id` 後**不會錯用**舊英雄圖集，但**舊 hero 的項目不會被清**（今日唯一清空點是 `_load_weapon_variant()` `:430`，換主題不觸發）。今日只有 2 個 `hero_id` 上限（H0＋H1）、每個 ≤48 張；10 英雄時會累積（對照 `03-architecture-review` G-7「`_atlas_cache` 上界沒有數字」）。**建議 Sprint-3**：`on_theme_chosen()`（或每局 `begin_run()`）清 `_atlas_cache`，或改「只留當前 `hero_id`」的收拾，並與 G-7 的數字一起定。**本波不阻斷**（`themes[]` 只有 1 條）。

**設計面結論**：① 一界一英雄的視覺身分切換在「素材未入庫」前**安全降級**（回落 H0 別名、不覆蓋 H0 檔、只 warn 一次）；② 探針誘發的缺表警告進了 W6 白名單且限定「恰 1 行」，不會掩蓋真警告；③ `nosword` 保留使「裝備武器 → 無劍底板 ＋ 武器層」的既有表現不變，屬 W1 原意。

---

## 4. `assets/terrain/manifest.json`（`1046241`）設計評審：**PASS**

> 卡面：`06-sprint-02-plan.md` §2 第 7 項（art-director 持有）。評審方式：純 JSON 比對 ＋ 讀 `scripts/forest_battlefield.gd`／`scripts/iso_terrain.gd`／`scripts/main_arena.gd`；**不跑 Godot**。

| 核對項 | 核 | 證據 |
|---|---|---|
| ① 舊 21 條一字不動 | ✅ | 以 `git show 1046241^:assets/terrain/manifest.json` 與現檔 **deep compare**：`objects` 舊 21 條 **21/21 全等**（0 改寫、0 刪除）；頂層只有 `object_count` 21→36 一格變動；其餘頂層鍵（`palette`／`tile_ref`／`light`／`outline`／`shadow`／`variants`／`tileset`／`seam_check`／`focus_overlays`／`composites`／`palette_notes`）全等 |
| ② 計數與唯一性 | ✅ | `object_count` = 36 = `len(objects)` = 36；`name` 36 個唯一；新增 15 個正是計劃列的那 15 件（`barrel`／`campfire`／`crate`／`glowing_mushroom`／`gravestone`／`mossy_wall`／`rock`／`signpost`／`stone_arch`／`stone_bridge`／`stone_column`／`stonelantern`／`stump`／`torch`／`well`） |
| ③ 新 15 條 `anchor` 與 `forest_battlefield.gd` 表一致 | ✅ | 我用 regex 抽出 `SCATTER_PROPS` ＋ `LANDMARK_PROPS` 的 `(file, anchor)` 對（`:26-71`）逐條比：**15/15 命中**，無「表有檔無」；小物 `(64,120)`、大型 `(96,184)`、`stone_bridge` `(170,100)` 與工程描述逐字一致 |
| ④ `stone_bridge` 的 `anchor_space` 合理 | ✅ | 條目寫 `bridge-axis centre (not ground contact)`，`anchor_hint` 寫「bridge centre (spans creek along +x; not ground contact)」——它是**跨溪的 span**，anchor 取橋軸中點而非地面接觸點，語義正確；`anchor` `(170,100)` 與 `LANDMARK_PROPS` `:71` 逐字相同（bbox 中心 ≈ `(170,103)`，差 3px 屬刻意取橋面中心，代碼以表為準即可） |
| ⑤ 檔案存在與尺寸 | ✅ | 36/36 檔在 `assets/terrain/objects/`；PNG IHDR 實讀尺寸與條目 `size` **0 不符** |
| ⑥ `cls` 分類可作日後白名單 | 記錄 | 舊 21：`grass`／`bush`／`vine`／`mushroom`／`pillar`／`log`／`flower` 各 3；新 15：每類 1（含 `bridge`／`wall`／`arch`／`well`／`column`）→ 「一類一物」的 `cls` 是現成的 scatter 白名單依據（見 R-1） |

### 4.1 風險／遺留（本波不修，記帳）

| # | 風險 | 現況為什麼不炸 | 觸發條件 | 建議處置 |
|---|---|---|---|---|
| **R-1** | `scripts/iso_terrain.gd:94 scatter_decor()` **消費 `objects` 全表**：在 36 條上均勻抽 40 個、只看 `file`／`anchor`，**不看 `cls`／`size`**；唯一呼叫點 `main_arena.gd:70`（`_build_flat_decor()`，**僅非森林分支**） | 今日只 `modern_forest` enabled → `_build_flat_decor()` 這條分支不被走 → **運行時零影響** | **啟用任何非森林主題之前** | 加過濾：`cls` 白名單（只放 `grass`／`bush`／`vine`／`mushroom`／`glow_mushroom`／`flower`／`log`／`stump`／`rock` 之類小物，排除 192×192 地標與 `bridge`／`arch`／`wall`／`well`）**或** 條目加 `scatter: false`；否則隨機撒出石橋／拱門／井 → 視覺崩。→ art-director 正在 `assets/terrain/README.md` 補注意段；**設計口建議 Sprint-3 開一張 `S1-06`-類小卡**，並在「非森林主題啟用前置」checklist 增一項（掛 G1–G8／`S1-02` 門檻旁） |

> 說明：本條由 **art-director 發現**（她在做 21→36 時看出 `scatter_decor` 的全表消費），設計口複核過 `iso_terrain.gd:94-132` 與 `main_arena.gd:57-70` 屬實，記在此以便 Sprint-3 排卡。

---

## 5. BLK-2 關閉狀態（設計口記帳）

| 判據 | 證據 | 狀態 |
|---|---|---|
| ① `index.json` 有 `hero_roster` 且 `format_version=2` | `4087580`（`data/themes/index.json`） | ✅ |
| ② `ThemeCatalog.hero_roster()`／`hero_id_for()` 可用 | `4087580`（`theme_catalog.gd:133-151`）；`probe_hero_roster` 20 條 | ✅（探針值採信工程回報） |
| ③ `hero.gd::_atlas_path()` 無硬編碼直回 | `187c05b`（`hero.gd:392-394` 先賦值再 `return`；`grep -n 'return "res://assets/sprites/hero_%s_%s.png"' scripts/hero.gd` 應為 0） | ✅（讀碼確認結構，grep 可由 QA 復跑） |
| ④ `probe_hero_anim` H0 別名回落 PASS 且 48 條路徑等於拆前集合 | `187c05b`（22/0，工程回報；48 條路徑段未改） | ✅（待 QA 復跑） |

- **設計判定**：**四項判據工程證據齊**；`04-epics-stories.md` §10 與 `03-architecture-review.md` §8 的 BLK-2 已標為「🟡 工程證據齊，**最終關閉條件：QA 獨立複跑通過**」。
- H1 48 表入库：**等 QA 複跑通過後解禁**（`06-sprint-02-plan.md` §3.2 註「本波不實際入庫，只解鎖」）。

---

## 6. 待審（本文件滾動補）

`S2-07`（冪等＋覆蓋守衛）、`S7-11`（字體裁定 ②／`U7` 檢核）、`DEBT-det0`、`probe_hud_pointer` 輪詢化 —— 工程 hash 到手即按卡面 DoD 逐條核，結論補進 §1 表與新章節。
