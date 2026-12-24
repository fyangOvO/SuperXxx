# Sprint-2 Wave 1 · 設計評審（Design Review · 滾動）

- 評審者：文策淵（design-strategist）　·　開卷：2026-12-24 夜（Sprint-2 開卡）
- 評審對象：`06-sprint-02-plan.md` §2 的 **7 項**（`S1-01`／`S1-03`／`S2-07`／`S7-11`／`DEBT-det0`／`probe_hud_pointer` 輪詢化／`assets/terrain/manifest.json` 21→36）
- 評審依據：`06-sprint-02-plan.md`、`04-epics-stories.md` 各卡 DoD、`01-design-baseline.md` §3.4.1（10 對凍結表）、`gdd/theme-pack-contract.md` §3.2／§3.3／§4.1、`adr/ADR-002` D-2／D-11、`01a-design-decisions.md` §六（**U7**）、`03-accessibility-spec.md` §4 `I-05`／`I-06`、`03-architecture-review.md` §8（BLK 表）
- 評審範圍：**只問「設計對不對、有沒有越界」**；不評工時、不評程式品質、不重複 `06-sprint-02-qa.md` 的測試項
- 本文件**不重複**計劃表的 Story 描述，只寫設計判定、證據與記錄項
- **版本**：**v2.3（2026-12-24／25，v2.2 後的第三筆小訂正）**—— 只訂正**一個數字**，判定不變（**7 PASS ＋ QA PASS ＋ 建議放行**）：§1 ⑥ 原寫「`git rev-list --count 0b7741d..HEAD` = **12 條**」，與同句「至現行 HEAD」自相矛盾（差本檔自己一筆；QA 實測 `0b7741d..d4fe2c8` = **12**、含 `2463282` 為 **13**）→ **改為釘住 EXIT 落盤點**：**至 `d4fe2c8` 共 12 條**，其後只有本評審檔的 docs-only 小訂正（v2.2 `2463282`、v2.3 本筆），**不再寫 `..HEAD`**（自我指涉每筆自己多一）；`git diff --stat 0b7741d..HEAD` 仍 **9 檔**、`scripts/`／`data/`／`assets/` 零改動**不變**。<br>**v2.2（2026-12-24／25，v2.0 後的第二筆小訂正）**—— 只補**掛賬與出處引用**，判定不變（**7 PASS ＋ QA PASS ＋ 建議放行**）：① §8／§11.3 新增 **Q-16**（H1 48 表三前置：`probe_hero_anim.gd` S1-03 區塊 6 條 `_check` 要同批複查——**2 紅**（`:152`／`:155`）／**1 待複核**（`:158`）／**3 不受影響**（`:137`／`:143`／`:161`）；`build_pixellab_hero_a0.py:157` 仍寫別名會覆蓋 H0；原畫未生成；引 QA Q-16 與 EXIT §5 第 8 項）；② §1 ⑤／§11.3 的 **CONCERNS-1 出處**改引裁定原文 **`design/art-asset-register.md:325-326`** 並括注「QA 文檔編號 Q-13」；③ §11.5 Sprint-3 開卡清單加第 ⑤ 項（H1 前置包）；④ §1 ⑥ 的 docs-only 措辭照 QA 複核訂正（**9 檔**＝7 docs ＋ 2 README；`scripts/`／`data/`／`assets/` 零改動，`tools/` 下僅 1 個 README）。<br>**v2.1（2026-12-24／25，v2.0 後的小訂正）**—— 只改**措辭與事實對齊**，判定不變（7 PASS ＋ QA PASS ＋ BLK-2 已關閉 ＋ 建議放行）：① §8／§11.3 的 `05-sprint-01-qa.md` 措辭由「不改／凍結不改」改為「**原文數字與 Sprint-1 結論凍結不改；文檔已加 v1.4 勘誤注（4 行純新增、0 刪改，`c0604ac`，主理人已批准）**」；② §1「QC 回填」⑥ 錨點後 docs 提交清單補上 `c0604ac`／`92b44fb`／`feea7e8`，並引 QA 複核（`git diff --stat 0b7741d..HEAD` 6 條提交只命中 5 個 `docs/studio/*.md`、零 `scripts/`／`data/`／`assets/` 改動〔**v2.2 訂正**：原句寫「／`tools/`」字面不成立，`tools/pixel_grove_props/README.md` 有 2 行使動，見 ④〕→ 結論對 `92b44fb` 及其後 docs-only 提交**仍成立**）；③（QA 側 nit，已採納）原寫「對**當前 HEAD** `92b44fb` 仍成立」→ 改「對 `92b44fb` 及其後的 docs-only 提交（至 `feea7e8`）仍成立」，免得 EXIT 落盤後「當前 HEAD」與倉庫差一格。<br>**v2.0 · 終稿（2026-12-24／25）**—— **7 項全 PASS ＋ QA 獨立複跑 PASS（錨點 `0b7741d`，14 支 222 條）**：§1 表「QA 獨立複跑」欄回填完成、**§7 BLK-2 由 🟡 改判 ✅ 已關閉**（四判據設計口核 ＋ QA 實測 ＋ 主理人簽字）、§11 寫**總結判定（建議放行）**；記入主理人裁定三條（CONCERNS-1 `stone_bridge` 既有書面例外接受關閉／Q-14 帳目訂正 194→196、本波 196+20+6=222 無回歸／Q-12 `scatter_decor` 留 Sprint-3 卡）。<br>**v1.7（2026-12-24 夜，滾動）**—— **記主理人裁定**：V-9／V-10／V-11 記 **Sprint-3 文件清掃**（本波不開提交；V-9 的 `set_rest(bone.transform)` 列 Sprint-3 首個小卡）；白名單門控句採用 §9 措辭；`05-sprint-01-qa.md` §1.2.1 保持 Sprint-1 凍結。判定不變（7 PASS／0 待審）。<br>**v1.6（2026-12-24 夜，滾動）**—— 新增 **§10 `probe_hud_pointer` 輪詢化（`3df66f2`）PASS**：`_poll_physics()` 有界輪詢取代「等固定幀」，**守衛半由「只看第 3 幀」升級為「8 幀逐幀看」**、對照組 30 幀內命中，斷言仍 15 條、判據未軟化；記 **V-11**（README §3 標題「六條」vs 第 7 條）。**7 項全部審完：7 PASS／0 待審**，等 QA 回填後升 v2.0。<br>**v1.5（2026-12-24 夜，滾動）**—— 新增 **§9 `DEBT-det0`（`f13c132`）PASS**：根因 `Bone2D.rest` 零矩陣（16 骨⇄16 條）、修源頭未走白名單備案、W2 11 條一併清零；**確認基線收緊（W1／W2 退出白名單）**供 EXIT 門控；記 **V-9**（`rest` 寫法擴欄風險）、**V-10**（兩處探針註釋仍以「16 行常態」為前提）。§1 表 → **6 PASS／1 待審**。<br>**v1.4（2026-12-24 夜，滾動）**—— **V-8 閉合**：art-director 的微修已落 **`3f6f739`**（`design/assets-inventory.md:75` 生成器欄拆 `vfx-export` 四支／`ui-export` 兩張各自的生成器；次序聲明補「`ui_kit_contact.png` 隨 `gen_pixel_ui.py` 同批、`92e9267` 已刷新」）。我讀過整行 diff 並**訂正自己 v1.3 的一處錯**（`vfx-export` 的產出者是**四支**不是六支——`make_forest_pack_contact.py`／`make_wolf_contact_sheets.py` 寫到 `design/forest_enemies_gate`／`design/wolf_three_states_delivery`，不屬本列）。殘留 0、判定不變。<br>**v1.3**—— **補記 V-8**：`design/assets-inventory.md:75` 的**生成器欄**覆蓋不到 `design/ui-export/` 的兩張總覽圖（art-director 自查提出、**待主理人裁定**、非阻斷）；我已獨立核過行號／`git log`／md5，`S2-07` 判定**不變 PASS**。<br>**v1.2（2026-12-24 夜，滾動）**—— **V-7 閉合**：art-director 的 `6a2fb05` 已改 `a11y` **v1.3** §4 `I-05` 現況注／`art-bible` v2.3 G-8 落地注／`assets-inventory.md:75` 次序聲明，我逐檔核過（§6 V-7 閉合核對）；§8「掛在別人身上的待辦」清空。<br>**v1.1** —— 新增 **§5 `S2-07`（`92e9267`）PASS**（含**我獨立實跑三支生成器的冪等驗證**）與 **§6 `S7-11`（`1f357fd`）PASS**（含 U7 驗收逐條、V-7）；原 §5 BLK-2 → **§7**、原 §6 待審 → **§8**；§1 表更新為 **5 PASS／2 待審**。<br>**v1.0**（開卷）：`S1-01`（`4087580`）／`S1-03`（`187c05b`）／`terrain manifest`（`1046241`）PASS

---

## 1. 滾動判定表

| 順序 | 項 | 提交 | QA 獨立複跑 | 設計評審 | 一句話結論 |
|---:|---|---|---|---|---|
| 1 | `S1-01` `hero_roster[theme_id] → hero_id` | `4087580` | **PASS**（`0b7741d`） | **PASS** | 10 對逐字、API 回副本、未知回落 H0、舊解析兼容（§2） |
| 2 | `S1-03` `hero.gd::_atlas_path()` 走 `hero_id` | `187c05b` | **PASS**（`0b7741d`） | **PASS** | `hero_id` 唯一來源為 `ThemeCatalog`、H0 別名回落、`nosword` 活碼保留（§3） |
| 3 | `S2-07` `gen_pixel_ui.py` 合併式 manifest ＋ 覆蓋守衛 | `92e9267` | **PASS**（`0b7741d`） | **PASS** | 合併式 manifest 保 14 條 `icon_elem_*`、boss 已改色則只補記錄不寫盤；我實跑三支連跑後 `assets/ui` 無 diff（§5） |
| 4 | `S7-11` 字體檔對齊（裁定 ②／`U7`） | `1f357fd` | **PASS**（`0b7741d`） | **PASS** | `FONT_FILES` 的 `hud`／`ui` 改指已入庫 Noto（與 `body`／`FONT_FALLBACK` 同檔）、`font()` 缺檔改 `push_warning`；autoload 仍 11（§6） |
| 5 | `DEBT-det0` `det == 0` ×16 清查 | `f13c132` | **PASS**（`0b7741d`） | **PASS** | 根因＝`Bone2D.rest` 零矩陣（**16 根骨 ⇄ 16 條**）；修源頭 `set_rest(位移)`＋骨架**離樹建好再入樹**（W2 11 條＝11 根非葉骨一併清零）；**W1／W2 退出白名單、再出現即紅**（§9） |
| 6 | `probe_hud_pointer` 對照組輪詢化 | `3df66f2` | **PASS**（`0b7741d`） | **PASS** | `_poll_physics()` 有界輪詢取代「等固定幀」；**守衛半反而變嚴**（8 幀逐幀看）、對照組 30 幀內命中；斷言仍 15 條、判據未軟化（§10） |
| 7 | `terrain manifest` objects 21→36 | `1046241` | **PASS**（`0b7741d`） | **PASS** | 舊 21 條 deep-equal、新 15 條 anchor 與 `forest_battlefield.gd` 逐條相符（§4） |

**QC 回填（「QA 獨立複跑」欄七行同一次複跑：`06-sprint-02-qa.md` §6.3，錨點 `HEAD=0b7741d`，18:41–18:45 串行獨占，跑前無 godot 進程；QA 回填提交 `c5144b7`）**
- ① **範圍與數字**：14 支探針 **222 條**斷言全過（exit 0 ＋ `fail=0`）；回歸鏈 `acceptance_probe 34/0/2`／`forest_smoke 64/0`／`skill_cast q=e=r=true`／`--quit` exit 0（`SCRIPT ERROR` 0、`det == 0` 0、殘餘 W3＝6 leaked／3 resources）；`audit` 腳本 64／孤立 1（既有 `scripts/sprite_stack.gd`）／資料 17 孤立 0；無殘留進程、工作區乾淨。
- ② **`S2-07`（`92e9267`）**：QA 親手連跑 `gen_pixel_ui.py` ×2 → `assets/ui`／`design/ui-export` **0 diff**、md5 三值全中（`f6a9f270…`／`309d57ce…`／`abb91c80…`）→ 與我 v1.1 實跑（§5）**互證**；讀碼確認 `write_manifest()` 合併式（`gen_pixel_ui.py:534-565`）。
- ③ **`DEBT-det0`（`f13c132`）**：QA 逐支 `grep -c` **實測 `det == 0` 全 0、`No Bone2D children` 全 0**（Sprint-1 為 16／11）→ **W1／W2 退出白名單成立**（§9）；骨架修復無副作用（`probe_hero_anim 22/0`、`probe_face_snapshot 2/0`、`probe_draw 3/0`、`probe_perf` median 6.90ms／偏 0.1%）。
- ④ **`probe_hud_pointer`（`3df66f2`）**：QA **串行 ×3 全 15/0**、三次 INFO **逐字相同**（`guard fired=false frames=8/8`／`control hit=true frames=2/30`）；讀碼確認對照組未刪、未鬆（`GUARD_WAIT_FRAMES=8`／`POLL_MAX_FRAMES=30` 有界）。
- ⑤ **`terrain`（`1046241`）**：QA 驗 manifest **36 條**結構 ＋ `build_props.py --verify` **15/15**；`qa_props.py` **14/15**，唯一 FAIL 是 `stone_bridge`（`border_clear=false`／`ground_sits=null`）→ **art 既有書面例外**，**裁定原文見 `design/art-asset-register.md:325-326`**（「主理人裁定（2026-12-24）= ① 接受為書面例外（不重生）」；QA 文檔編號 **Q-13**）→ **主理人裁定：接受為例外、本條關閉**（不影響本項 PASS，見 §4）。
- ⑥ **錨點後只有 docs／README 提交**（**至 EXIT 落盤 `d4fe2c8` 共 12 條**＝`git rev-list --count 0b7741d..d4fe2c8`，`682e8d2`…`d4fe2c8`；`d4fe2c8` 之後只有本評審檔的 docs-only 小訂正〔v2.2 `2463282`、v2.3 本筆〕→ **改為釘住 `d4fe2c8` 而不再寫 `..HEAD`**，免自我指涉每筆自己多一；**（v2.3 訂正：v2.2 原寫「`0b7741d..HEAD` = 12 條」與同句「至現行 HEAD」自相矛盾、差本檔一筆；QA 實測 `0b7741d..d4fe2c8` = 12、含 `2463282` 為 13）**；**QA 複核 `git diff --stat 0b7741d..HEAD` = 9 檔**＝`docs/studio/` **7 檔**（`03-architecture-review`／`04-epics-stories`／`05-sprint-01-exit`／`05-sprint-01-qa`／`06-sprint-02-design-review`／`06-sprint-02-exit`／`06-sprint-02-qa`）＋ `design/reference/pixel_grove_props/README.md` ＋ `tools/pixel_grove_props/README.md`；**`scripts/`／`data/`／`assets/` 零改動，`tools/` 下僅這 1 個 README（2 行、docs 性質）**——**（v2.2 訂正：v2.0／v2.1 寫過「只命中 5 個 `docs/studio/*.md`、零 `tools/`」，那是 `af5eaf5` 時點的點數；現行 HEAD 為 9 檔且 `tools/` 下確有 1 個 README，照 QA 複核訂正措辭）**）→ 複跑結論**對 `0b7741d` 後所有 docs-only 提交（截至 `d4fe2c8` 12 條，加本檔小訂正）仍成立**。

**整體設計門控**：**✅ 通過（設計口簽核）**——7 項設計評審**全 PASS** ＋ QA 獨立複跑 **PASS（`0b7741d`）**、無未閉合阻斷項、**門控 3 雙簽達成**。**BLK-2 四判據全過 → ✅ 已關閉（§7）**；**H1 48 表解禁（本波不入庫）**。白名單已收緊：W1／W2 退出（§9），殘餘合法噪聲只剩 W3／W4 ＋ `probe_hero_anim` 的 W6 ×1。總結判定見 **§11**。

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

## 5. `S2-07`（`92e9267`）設計評審：**PASS**

> 卡面：`04-epics-stories.md` EPIC-2 `S2-07`；計劃：§2 第 3 項／§3.4（修法底線）。評審方式：讀 `tools/gen_pixel_ui.py`／`tools/probes/README.md` 差異 ＋ 讀現檔 ＋ **我獨立實跑三支生成器**（純 python，不啟 Godot）。

| 核對項 | 核 | 證據 |
|---|---|---|
| ① `write_manifest()` 合併式 | ✅ | `gen_pixel_ui.py:534-564`：先讀現檔 → `merged = dict(existing)`（**保頂層鍵序**）→ 覆寫 `format_version`／`style`／`palette` → `textures` **先走既有鍵**（本腳本有的換新記錄、沒有的原樣留）→ 再把新鍵追加 → `indent=2` 寫回 |
| ② 只刷新自己 **22** 條、**14** 條 `icon_elem_*` 原樣保留 | ✅ | 我實跑輸出：`22 textures (+14 preserved) -> manifest 36 entries`；現檔 36 條、`icon_elem_*` 14 條全在、**鍵序不變**（首 3 鍵 `panel.png`／`panel_inset.png`／`btn_normal.png`；末 3 鍵 `icon_elem_dark.png`／`icon_elem_dark_glyph.png` 一組） |
| ③ 壞 JSON → warning 後重建 | ✅ | `:544-552` `except (OSError, json.JSONDecodeError)` 與「非 dict」兩處都 `print("warning: … rewriting from scratch")` |
| ④ `boss_bar_already_recolored()` 色板**單一來源** | ✅ | `:255-272`；`from recolor_boss_bar import KEEP as BOSS_BAR_KEEP, SWAP as BOSS_BAR_SWAP`（`:44`）；判據 `not (cols & old_cols) and cols <= new_cols`；`recolor_boss_bar.py:28-32` `SWAP` 2 舊→2 新、`KEEP` 高光 `#E89E7C` |
| ⑤ 已改色 → `keep_on_disk=True` **只補 manifest 不寫盤** | ✅ | `:282-285`；現檔 `bar_fill_boss.png` 條目 ＝ `{"size":[64,16],"baked_scale":2,"margin":[8,4,8,4],"note":"高精度無縫分段填充 boss"}`，與 `save()` 路徑（`:286-294`，同 margin/scale/size/note）**逐欄相同** → 見 V-6 |
| ⑥ docstring：重跑順序 ＋ manifest 合約 ＋ boss 守衛 | ✅ | `:11-25`（4 步順序、合約「連跑兩次要 byte-identical」、boss 守衛、指向 `assets-inventory.md:80`／`04-asset-spec.md:384`） |
| ⑦ README §5 改「順序無關」 | ✅ | `tools/probes/README.md` §5 整段重寫（原「…會覆寫…別顛倒」→「S2-07 之後順序不再互相破壞」＋三支生成器各一句＋推薦順序＋判據＋總覽圖註）；原「待辦（Sprint-2）」條已刪 |
| ⑧ `design/ui-export/ui_kit_contact.png` 一併入庫 | ✅ | `git show --stat`：`Bin 31603 → 31605`。我逐色核：**舊圖** boss 血條為舊紫 `#7E6098` 3888 px／`#46345C` 1872 px、新高光 0；**新圖**為 `#9A78B8` 3888 px／`#5B466F` 1872 px、`#E89E7C` 2304 px 不變（＝`KEEP`）。新圖仍見 1296 px 舊紫是 **`icon_hero.png` 本身的紫色**（1× 144 px × 3×3），**不是殘留 bug**（我核過 `assets/ui/icon_hero.png` 含 144 px `#7E6098`） |
| ⑨ **冪等（我獨立實跑）** | ✅ | `python tools/gen_pixel_ui.py` **×2** → 第 2 次後 `git status --short -- assets/ui design/ui-export tools` **無輸出**；md5 不變：`manifest f6a9f270…`／`bar_fill_boss 309d57ce…`／`ui_kit_contact abb91c80…`。再跑 `gen_ui_icons.py`（`files=14 bad=0 manifest_textures=36`）與 `recolor_boss_bar.py`（`alpha identical: True`）→ `assets/ui` **仍無 diff**。→ **三支連跑、順序打亂也不髒樹**（與工程自測一致） |
| ⑩ 其餘兩支幂等、audit 孤立 1 | 採信工程回報 | 我實跑已覆蓋前兩支；`audit_project.py` 未跑（非設計口職權） |

**設計面結論**：① 此前「誰單獨重跑 `gen_pixel_ui.py` 就靜默丟 14 條圖標記錄 / 還原 boss 舊色」的**地雷解除**，重跑順序從「人記」變成「程式保證」；② `bar_fill_boss.png` 的擁有權在**已改色後轉給 `recolor_boss_bar.py`**（`gen_pixel_ui.py` 只補記錄），色板常數只有一份來源 → 不會兩處漂移；③ 總覽圖納入同一次提交，離線參考資料與 `assets/ui/` 對齊。

**記錄 V-6（低，可選）**：`keep_on_disk` 分支把 `(w * 2, h * 2)` 與邊距 `(4, 2, 4, 2)` 寫成字面值（`:283-284`），與 `save()` 路徑的 margin 參數（`:294`）**分兩處**；日後若改條高／邊距要同步改兩處才不會讓 manifest 記錄與實檔不一致。建議抽一組 `BAR_FILL_GEOM`／把邊距提成常量共用。**不阻斷**（現值逐欄相同，我已核）。

**設計意見（主理人問「contact 導出圖是否要寫進 `04-asset-spec`／`assets-inventory` 口徑」）**：**不需要改資產清單口徑。** 理由：`design/assets-inventory.md:75` 已把 `design/ui-export/*` 歸為「**僅離線預覽，不進發布包**」，本就不進資產帳；把它寫進資產規格反而讓它看起來像受管資產。**但建議一句次序聲明**（屬 art-director 的檔，我不改）：「總覽圖由生成器隨批重畫；與 `assets/ui/` 不一致時**以 `assets/ui/` 為準**」——今日舊總覽圖停在舊紫就是這種情況，**不是規格錯、是離線參考圖過期**。此句可掛 `assets-inventory.md:75` 或 `assets/terrain/README.md`（同類註記）旁。

**記錄 V-8（art-director 自查提出 · ~~待主理人裁定~~ → ✅ **已閉合 `3f6f739`**，2026-12-24 · 非阻斷）**：同一列 `design/assets-inventory.md:75` 的**生成器欄**只寫「`tools/make_*_contact.py`、`make_ambient_contact.py` 等」，**覆蓋不到位於 `design/ui-export/` 的兩張總覽圖**。art-director 只讀複核後回報主理人，**未自行改檔**（V-7 是單提交、已落 `6a2fb05`）。我獨立核過（`sed`/`grep`/`git log`/`md5sum`，未跑生成器）：

| 我核的項 | 結果 |
|---|---|
| `tools/gen_pixel_ui.py` | `:503 def make_contact()` → `:529 sheet.save(EXPORT / "ui_kit_contact.png")`；`__main__` 呼叫在 `:586 make_contact()`（`:584 make_cover_bg()`／`:585 total = write_manifest()` 之後 → **先 manifest 後 contact**，與 S2-07 的 manifest 合併式不衝突） |
| `tools/gen_ui_icons.py` | `:384 outp = EXPORT / "icon_elem_contact.png"`、`:386 sheet.save(outp)` → art 引 `:384` 正確；若指「落盤行」建議寫 `:384-386` |
| `git log -- design/ui-export/ui_kit_contact.png` | 最新 = **`92e9267`**（S2-07）→ 總覽圖**確實隨生成物入庫**（非孤兒檔） |
| md5 | `ui_kit_contact.png abb91c80d630c9b75ec63688c7085bdb`（與 QA TC-07-11 參照值、我 v1.1 實跑同值）、`icon_elem_contact.png 43d2cf9e58709b2b59cc3a7cb7e5cc4a`（未受本波影響） |
| 其餘 contact 腳本（**我上一稿寫錯，已訂正**） | `design/vfx-export/*` 的產出者**恰四支**、與目錄內四張 PNG 一一對應：`make_skill_contact.py:9` → `skills_contact.png`、`make_theme_contact.py:44` → `theme_units_contact.png`、`make_tier_contact.py:60` → `tiers_contact.png`、`make_ambient_contact.py:36` → `ambient_contact.png`。另兩支**不屬於本列**：`make_forest_pack_contact.py:14` → `design/forest_enemies_gate`、`make_wolf_contact_sheets.py:20` → `design/wolf_three_states_delivery`（各自在 `design/` 的其他目錄，本列標題只涵蓋 `vfx-export`／`ui-export`） |

→ 判定：**Sprint-1 帶下來的既有小不精確，不是 S2-07 引入**（`92e9267` 只動 `gen_pixel_ui.py` 的 manifest 與 boss 守衛，未動 inventory）。**建議微修（若主理人放行，art 另起一提交 `docs(assets): …`）**：生成器欄拆兩類——`design/vfx-export/*` ← 四支 `make_*_contact.py`（**不是六支**，我上一稿把 `forest_pack`／`wolf` 兩支算進來是錯的，它們寫到別的目錄）；`design/ui-export/*` ← `gen_pixel_ui.py::make_contact()`（`:503`，`ui_kit_contact.png`）與 `gen_ui_icons.py`（`:384-386`，`icon_elem_contact.png`）；次序聲明那句補一句「`ui_kit_contact.png` 隨 `gen_pixel_ui.py` 同批，已於 `92e9267` 刷新」。**`S2-07` 判定不變（PASS）**，本項不阻斷、不計入門控。

**→ 閉合核對（`3f6f739`，`docs(assets): contact 生成器归属更正`，1 檔 `1+/1−`，我讀過整行 diff）**：
- ✅ **生成器欄拆三簇**：`design/vfx-export/*`：`make_skill_contact.py`／`make_theme_contact.py`／`make_tier_contact.py`／`make_ambient_contact.py`（**四支＝目錄內四張，逐支對得上**，見上表）；`design/ui-export/ui_kit_contact.png`：`gen_pixel_ui.py::make_contact()`（`:503/529`，註明「隨生成器同批重畫」）；`design/ui-export/icon_elem_contact.png`：`gen_ui_icons.py:384`。**我引的 `:384` 被採納**（未擴寫成 `:384-386`，可接受——`:384` 是 `outp` 賦值、`:386` 才是 `sheet.save`，指路已足夠）。
- ✅ **次序聲明句尾補**：「`ui_kit_contact.png` 隨 `gen_pixel_ui.py` 同批重畫、**S2-07 `92e9267` 已刷新入库**；`icon_elem_contact.png` 隨 `gen_ui_icons.py`」——與我 §5 的設計意見（總覽圖是下游派生視圖、以 `assets/ui/` 為準）同口徑，**未改帳口徑**（仍「僅離線預覽，不進發布包」）。
- ✅ **未夾帶**：`git show --stat 3f6f739` = 僅 `design/assets-inventory.md`（`numstat 1/1`），`assets/ui` 與 `design/ui-export` 一字未動（md5 仍 `abb91c80…`）。
- **V-8 閉合判定：✅ 已閉合**（無殘留）。**「掛在別人身上的待辦」再次清空**。

---

## 6. `S7-11`（`1f357fd`）設計評審：**PASS**

> 卡面：`04-epics-stories.md` EPIC-7 `S7-11`；裁定：`01a-design-decisions.md` §六 **`U7`**（2026-12-24 主理人裁定 ②）；計劃：§2 第 4 項／§3.5。評審方式：讀 `git show 1f357fd`（單檔 `scripts/ui_theme.gd`，`+9 / −4`）＋ 讀 `project.godot`／`assets/fonts/`／`scripts/` grep；**未跑探針**。

| U7 驗收項 | 核 | 證據 |
|---|---|---|
| `grep "FusionPixel"`／`"ArkPixel"` 在 `scripts/` **只剩註釋** | ✅ | 我實跑兩支並列：`grep -rn "FusionPixel" scripts/` 與 `grep -rn "ArkPixel" scripts/` → **都只命中 `scripts/ui_theme.gd:9` 那一行註釋** |
| `FONT_FILES` 不再指不存在的 `.ttf` | ✅ | `ui_theme.gd:11-12`：`"hud"`／`"ui"` → `res://assets/fonts/NotoSansTC-Variable.ttf`（＝`FONT_FALLBACK` 同一檔）；`"body"`／`"title"` 未動（Noto Sans／Noto Serif）。**四 key 指向的檔都在庫**（`assets/fonts/` 只有兩檔 Noto ＋ 2 `.import` ＋ 2 OFL） |
| `font()` 缺檔改 **`push_warning`**（不再靜默） | ✅ | `:207` `push_warning("[UiTheme] 字體檔缺檔：%s（kind=%s）→ 降級 %s" % [path, kind, FONT_FALLBACK])`；文案含檔案路徑、kind、降級目標 → 可一眼定位 |
| **autoload 仍 11**（禁加第 12 個） | ✅ | 我讀 `project.godot` `[autoload]`：**11**（`Sfx`／`Music`／`Meta`／`ThemeCatalog`／`Balance`／`Fx`／`SkillFx`／`ThemeCombat`／`UiTheme`／`UiTrans`／`WindowParker`）→ 未加新 autoload |
| 未動 `fetch_fonts.py`（選項 ① 工具、非阻斷） | ✅ | `git show --stat` 只 1 檔 `scripts/ui_theme.gd` |
| 未動 `pixel_label.gd` 位圖圖集 | ✅ | 同一提交只 1 檔；`pixel_font_atlas.*`／`pixel_title_atlas.*` 未在 diff |
| 註釋寫明裁定 ② | ✅ | `:8-10`：四個 key 全走 Noto；像素 UI 文字暫不啟用（上游 `.otf`、與 `I-05` 像素字只 12/24/36 衝突、見 `S7-11` 決策記錄 ②）；hud／ui 改走像素字屬 **P3 再議**；屆時要先對齊 `assets/fonts/` 落盤檔名與本表兩端 |
| 渲染結果不變（不改黃金檔） | ✅ | `hud`／`ui` 現在與 `FONT_FALLBACK` **同檔** → 改前改後都是 Noto → `probe_talent_panel`／`probe_perf` 黃金檔不應變（工程報 `probe_boot 35/0 warn=0`、`probe_face_snapshot 2/0` **且 `face_snapshot.txt` 無 diff**；提交只動 1 檔，我讀 `git show --stat` 確認無快照改動） |
| 探針實跑值（boot 35/0 warn=0、face 2/0、`--quit` exit 0／`SCRIPT ERROR` 0／只 W3） | 採信工程回報 | 我未跑（本波硬規則）；獨立復跑歸 QA |

**「降級寫明白」到位判定（裁定 ② 的核心不是改字體、是把話說清）**：✅ **到位**——三層都寫明白了：① **代碼註釋**講清「為什麼不用像素字＋何時再議（P3）＋再議要先做什麼」；② **運行期**缺檔有 `push_warning`（路徑／kind／降級目標），不再靜默；③ **四 key  指向實存檔** → 今日實跑**零警告**，`warn=0` 與 `probe_boot 35/0` 相符。→ `I-05` v1.2 現況注裡那句「全程靜默回落」自此**不再成立**（見 V-7；`I-05` 現況注已於 **v1.3** 對齊 `1f357fd`，`6a2fb05`）。

**記錄 V-7（~~建議~~ → ✅ **已閉合 `6a2fb05`**，2026-12-24）**：`03-accessibility-spec.md` §4 `I-05` 現況注（`v1.2`，`:347`）有三處因 `1f357fd` 而**過期**：
1. 「像素字（12px 設計）」列的**現況**仍寫 `hud`=FusionPixel-12px／`ui`=ArkPixel-12px → 現況已是**四 key 全 Noto**；
2. 「處置待定（字體檔修不修由主理人／工程定案）」→ 已**裁定 ②（`U7`）**，且已落地 `1f357fd`；
3. 「全程**靜默**回落 `FONT_FALLBACK`」→ 現在缺檔會 `push_warning`（今日零警告）。

→ 建議 art-director 在 `I-05` 現況注補一句：「**`S7-11` 已落（`1f357fd`）：`FONT_FILES` 的 `hud`／`ui` 改指 `NotoSansTC-Variable.ttf`（與 `FONT_FALLBACK`／`body` 同檔）、`font()` 缺檔改 `push_warning`；`fs_pixel()` 自 P3 再議，`I-06` 的 ≥16 仍按 Noto 度量**」。`02-art-bible-v2.md` v2.3 §5.1 G-8 現況欄同理（它是「僅 Noto」的事實陳述，仍成立，可補「已落地 hash」）。
→ 主理人問的「`FONT_FILES` 的 `hud`／`ui` 值與 `body` 同檔是否需要補進 I-05 現況注」：**需要**，而且不只這一句（上述三點都要）。**我已直接告訴 art-director**。

**→ 閉合核對（`6a2fb05`，3 檔 `5+/5−`，我逐檔讀過）**：
- ✅ **`03-accessibility-spec.md` v1.2 → v1.3**（**仍 917 行**）：版本頭記「僅 §4 `I-05` 現況注對齊 `S7-11`／`1f357fd`（裁定 ②／`U7`）落地，無政策變更」；**§4 `I-05` 像素字列兩格照建議改**——現況欄「`ui_theme.gd:13-18`：`FONT_FILES` 四 key **全指 Noto**（`hud`／`ui`／`body` 同 `NotoSansTC-Variable.ttf`，`title` 為 `NotoSerifTC-Variable.ttf`；註解註明像素 UI 文字暫不啟用、上游為 `.otf`、P3 再議）」；驗收欄「已裁定 ② 且已落地 `1f357fd`／`font()`（`:202-217`）缺檔 `push_warning`（`:206-208`）／四 key 在庫→今日實跑零警告／`fs_pixel()` 自 P3 再議／`I-06` 的 ≥16 仍按 Noto 度量／日後 P3 要先對齊兩端檔名」。**舊句「處置待定」「全程靜默回落」已不在文中**（我 grep 確認）。
- ✅ **`02-art-bible-v2.md`**（版本**仍 v2.3**，未升 v2.4——同口徑落地注）：§5.1 G-8 現況欄把「〔v2.3 補實測〕」標明**時點＝`S7-11` 落地前**、末尾補「**已由 `S7-11`（`1f357fd`）落地**」細節並指向 `I-05` v1.3；§5.2 G-8 關閉標準列加「已落地 `S7-11`／`1f357fd`」。
- ✅ **`design/assets-inventory.md:75`**（140 行）：`design/vfx-export/*`、`design/ui-export/*` 列末加**次序聲明**——「總覽圖由生成器隨批重畫，是**下遊派生視圖**；與 `assets/ui/*.png` 不一致時**以 `assets/ui/` 為準**；舊總覽圖停在舊紫 `#7E6098` 屬**預覽過期、非規格錯**」。**帳口徑未改**（仍「僅離線預覽，不進發布包」）→ 與我 §5 的設計意見一致（不把總覽圖寫進資產帳，只加優先序聲明）。art 註明「沒寫 S2-07 已重畫 contact」（要跑 `make_*_contact.py` 才刷新）——正確，`ui_kit_contact.png` 是 `gen_pixel_ui.py` 的 `make_contact()` 重畫的（本波已隨 `92e9267` 入庫），非 `make_*_contact.py`。
- **V-7 閉合判定：✅ 已閉合**（無殘留）。`S7-11` 卡與 `01a` `U7` 的「同口徑三處」我同步把 `I-05` 版本號 `v1.2` → **`v1.3`**。

---

## 7. BLK-2 關閉狀態（設計口記帳）：**✅ 已關閉（2026-12-24／25，錨點 `0b7741d`）**

| 判據 | 設計口核（讀碼） | QA 獨立複跑（`06-sprint-02-qa.md` §6.3） | 狀態 |
|---|---|---|---|
| ① `index.json` 有 `hero_roster` 且 `format_version=2` | `4087580`（`data/themes/index.json`，10 對逐字對過 `01-design-baseline.md` §3.4.1） | `python -c` 讀檔：`format_version 2`、`hero_roster` **10 對**；`4087580` 只增不改 | ✅ |
| ② `ThemeCatalog.hero_roster()`／`hero_id_for()` 可用（含未知回落 H0） | `4087580`（`theme_catalog.gd:133-151`；`HERO_ROSTER_FALLBACK = h0_forest_monkey`） | **`probe_hero_roster` 20/0**；讀碼：`CATALOG_FORMAT_SUPPORTED=2`、`format_version > 2` 拒載、`hero_roster()` 回副本 | ✅ |
| ③ `hero.gd::_atlas_path()` 無硬編碼直回 | `187c05b`（`hero.gd:392-394` 先賦 `alias_path` 再 `return`） | **`grep -c 'return "res://assets/sprites/hero_%s_%s.png"' scripts/hero.gd` == 0** | ✅ |
| ④ `probe_hero_anim` H0 別名回落 PASS 且 48 條路徑等於拆前集合 | `187c05b`（22/0，工程回報；路徑段未改） | **`probe_hero_anim` 22/0**：48 條路徑全為 `hero_<action>_<DIR>.png`、互不重複、48 張全在、全 4096×576；`ls assets/sprites ｜ grep -c '^hero_h0'` == **0** → 與拆前同一集合；`nosword` 活碼仍在（`hero.gd:389-391`） | ✅ |

- **關閉判定**：四項判據**設計口逐條核過（讀碼）＋ QA 獨立複跑實測全過 ＋ 主理人簽字** → **BLK-2 ✅ 已關閉**。
- **已同步**：`04-epics-stories.md` §10 BLK-2 列（🟡 → ✅）與 EPIC-1 前置；`03-architecture-review.md` §7 阻斷表 BLK-2 列與「放行判定」、§8.2「現在不要開」的 H1 48 表列。
- **H1 48 表：解禁**（`06-sprint-02-plan.md` §3.2 註「本波不實際入庫，只解鎖」→ **本波不入庫、只解鎖**，由 art-director 下一波開卡）。
- **W1／W2 白名單**：QA 實測 `det == 0` 與 `No Bone2D children` 全 0（Sprint-1 各 16／11）→ W1／W2 **確實退出白名單**（§9 基線變化確認**已被實測兌現**）。

---

## 8. 待審（**0 項，已清空**；本節留作「此後還等什麼」的記錄）

~~`DEBT-det0`（`det == 0` ×16 歸零或最小白名單）~~ → ✅ **已審 `f13c132`，PASS（§9）**；~~`probe_hud_pointer` 對照組輪詢化~~ → ✅ **已審 `3df66f2`，PASS（§10）**。**本文件「待審」清空：7 項全審完、7 PASS／0 待審。** ~~待回填：QA 獨立複跑逐支數字與 `06-sprint-02-qa.md` §6.3 錨點~~ → ✅ **已回填（錨點 `0b7741d`，QA `c5144b7`；§1 欄位 ＋ §7 BLK-2 改判 ＋ §11 總結判定）**。**本節此後無待辦。**

**帳目訂正（主理人裁定採納，QA 提出）**：Sprint-1 的「**194 條**」逐支相加實為 **196 條**（差 2）；本波 **222 = 196 + 20（`probe_hero_roster`）+ 6（`probe_hero_anim` 16→22）**，逐支與 Sprint-1 完全一致 → **無回歸**。`05-sprint-01-qa.md`：**原文數字與 Sprint-1 結論凍結不改**；文檔已加 **v1.4 勘誤注**（**4 行純新增、0 刪改**，`c0604ac`，主理人 18:5x 批准）——頭部修訂行 v1.4 ＋ **§0〔勘誤 v1.4〕**（含算式 35+5+2+16+10+12+6+3+24+29+32+15+7＝196）＋ §10.6 表外一條；訂正另記在 `06-sprint-02-qa.md` §0／§2.1／Q-14 與本節。**（v2.1 訂正：v2.0 原寫「`05-sprint-01-qa.md` 不改／凍結不改」——與 `c0604ac` 落地後的事實不符，已改此措辭。）**

**Q-12／R-1（掛 Sprint-3 卡，主理人裁定）**：`iso_terrain.gd:94 scatter_decor()` 消費 `objects` 全表 → **啟用非森林主題前必須加過濾**（`06-sprint-02-qa.md` §7 Q-12；我 §4.1 R-1）。**本波不驗證**，但**必須在 Sprint-3 開卡**（否則第二個主題一開就散出森林道具）。

**Q-16（H1 48 表三前置，QA 提、我讀碼複核屬實）**：H1 48 表「解禁但本波不入庫」——**一入庫就會踩三個硬前置**：① **`tools/probes/probe_hero_anim.gd` 的 S1-03 區塊 6 條 `_check`（`:137`／`:143`／`:152`／`:155`／`:158`／`:161`）要同批複查**——按我讀碼：**2 條立即轉紅**（`:152`「H1 缺表時 48 條全回落 H0 別名」、`:155`「`_roster_warned` 恰一鍵」；H1 有表後改走 `hero_h1_*`、warn 0）、**1 條待複核**（`:158` `_roster_path_cache.size() == 48`——有表時仍會寫入 48 筆，**預期仍綠**）、**3 條不受影響**（`:137` 預設主題仍 H0、`:143` 切 `modern_street` 的 id 映射、`:161` 還原主題後走 H0 別名）；② `tools/build_pixellab_hero_a0.py:157` 仍 `out = … hero_{action}_{facing}.png` → 執行會**覆蓋 H0 別名檔**（要加 `--hero-id` ＋ 拒絕寫別名的 guard）；③ `assets/sprites` 無 `hero_h1_*`（`ls ｜ grep -c '^hero_h1'` == 0）＝**原畫未生成**。→ **Sprint-3 開 H1 卡時同批處理**（探針改雙分支：H1 有表走 `hero_h1_*`；負向改用無表 hero（如 `h2_corp_data_reaper`）驗回落／warn-once／cache）。**本波不入庫 → 尚未觸發**；出處：`06-sprint-02-qa.md` Q-16、`06-sprint-02-exit.md` §5 第 8 項。

**待辦（非本文件，掛在別人身上）**：~~四處「重跑順序注」→「順序無關」~~ **已完成（art-director `7cadb59`，3 檔 `11+/6−`）**：`design/assets-inventory.md` §2 注／`docs/studio/04-asset-spec.md` §5.3 注／`design/reference/2026-12-24_elem-icons/README.md` 統一改「**重跑（順序無關 · S2-07 `92e9267` 後）**」，含三支腳本職責 ＋ 驗收法（`git status --short assets/ui design/ui-export` 不應有改動），舊順序注保留為「**已作廢（S2-07 前）**」；art 自驗兩套順序（A：`pixel_ui→ui_icons→recolor`；B：`ui_icons→recolor→pixel_ui`）**278 檔 md5 全等、36 條 manifest 鍵序不變**（與我 §5 的獨立實跑一致）。
- **第 4 處 `_archive/2026-12-25_boss-bar/MANIFEST.md`**：同步改了，但依倉庫 `.gitignore`（`:31`）**不入版本庫**——**主理人裁定①：保持 ignored、不 `git add -f`、不改 `.gitignore`**，僅本地盤更新。記在此免得下一個人對帳時以為漏提交。

**V-8（~~待主理人裁定~~ → ✅ **已閉合 `3f6f739`**）**：`design/assets-inventory.md:75` 生成器欄微修已落（見 §5 V-8 閉合核對三條）；我並在此訂正自己 v1.3 的一處誤記（`vfx-export` 產出者為**四支** `make_*_contact.py`，非六支）。

**主理人裁定（2026-12-24，對 v1.5／v1.6 三條記錄項）**：**V-9／V-10／V-11 一律記 Sprint-3「文件清掃」，本波不開提交**（工程已停手，不為低優先註釋再動代碼）——① **V-9** 的建議改法 `bone.set_rest(bone.transform)` 列入 **Sprint-3 首個小卡**；② **V-10** 兩處探針註釋（`probe_reset_run_state.gd:18`／`probe_flash.gd:143`）隨同清；③ **V-11** `tools/probes/README.md:97` 標題「六條」→「七條」隨同清。**白名單門控句採用 §9 我寫的措辭**（`det == 0` 與 `No Bone2D children` 必須為 0；白名單只剩 W3／W4 ＋ `probe_hero_anim` 的 W6×1；W1／W2／W5 任一即紅）。`05-sprint-01-qa.md` §1.2.1 **保持 Sprint-1 凍結原樣**（同意；該檔另有的 **v1.4 §0 勘誤注** 屬帳目訂正、不涉 §1.2.1 條款——見 §8）。→ 三條記錄項**已有處置、非懸空**。

**掛在別人身上的待辦已清空**：`I-05` 現況注補 `S7-11` 已落一句 → ✅ **已閉合 `6a2fb05`**（見 V-7；`a11y` v1.3／`art-bible` G-8 落地注／`assets-inventory` 次序聲明）。全部審完後本文件升 **v2.0** 並寫總結判定。

---

## 9. `DEBT-det0`（`f13c132`）設計評審：**PASS**

> 卡面：`06-sprint-02-plan.md` §2 第 5 項（並見 §5 風險表「`DEBT-det0` 根因在引擎內部／註定不歸零 → 限時排查…如實回報，不硬壓」）。評審方式：讀 `git show f13c132`（2 檔 `23+/15−`）、`scripts/hero_rig.gd` 全文相關段、`tools/probes/README.md` 差異、`git show f13c132^:scripts/hero_rig.gd` 修前對照；**我未跑探針**（本波硬規則：工程跑探針期間其他人不啟 Godot）。

| 卡面 DoD | 核 | 證據 |
|---|---|---|
| ① 定位零縮放 `Transform2D` 來源 | ✅ | 來源**不是** CanvasItem 縮放（工程 main.tscn 診斷「zero-det CanvasItems 0」）而是 `Bone2D.rest`：`Bone2D.new()` 的 rest 預設**零矩陣**（只有編輯器存檔會寫），`Skeleton2D::_update_bone_setup()` 對 `get_skeleton_rest()` 求 `affine_inverse()` → 每骨一條 `det == 0`。**數目對證（我實算）**：`hero_rig.gd:118-120` 的 `order` 恰 **16 根骨** ＝ 每次載 `main.tscn` 的 **16 條**；`BONES`（`:31-48`）每條只有 `[parent, position]`、無零縮放因子 → 16 條只能來自 rest |
| ② **修源頭**（未走「最小白名單」備案） | ✅ | `hero_rig.gd:135` 每根骨 `bone.set_rest(Transform2D(0.0, bone.position))`：旋轉 0 ＋ 位移 → **det = 1**；且 rest 取「**相對父骨的本地** rest」（`:129` 先設 `bone.position`、`:141`／`:143` 才入樹，座標系一致）→ 與編輯器建骨同義。**卡面的備案條款（引擎內部不可消除 → 寫明來源＋最小白名單）因此作廢**——備案是下限，不是目標 |
| ③ 載入 `main.tscn` 後 `det == 0` 歸 0 | 採信工程回報 | 14 支探針（`probe_boot 35/0`、`hero_roster 20/0`、`hero_anim 22/0`、`face 2/0`、`enemy_sheets 10/0`、`talent_panel 12/0`、`flash 29/0`、`gate 24/0`、`reset 32/0`、`hud_pointer 15/0` 等）＋`acceptance 34/0/2`＋`forest_smoke 64/0`＋`skill_cast q/e/r=true`＋`--quit` exit 0／`SCRIPT ERROR` 0／只剩 W3，全部自報 det 0；**我未復跑**（歸 QA §3.5 TC-D01／D07 逐支 `grep -c`） |
| ④ README W1 條同步 | ✅ | 逐行讀 diff：§2.1 表 **W1／W2 兩列改「已清零…不再豁免：再出現即紅」＋根因＋修法**（`:71-72`）；§1「會載 `main.tscn` 的探針」段改「W1／W2 已清零，只餘退出期 W3／W4」；§2.2「什麼不算紅」改「**W3／W4／W6**」並明寫「W1／W2 已由 `DEBT-det0` 清零 → 再出現即紅（不是白名單）」；§3 第 3 條鬆綁（不再說「載 `main.tscn` 會噴 W1／W2」）；§6 回歸鏈兩列改「W1／W2 已清零，只餘 W3」；§2.1 標題改 **W1~W6** |
| ⑤ 順帶清 W2（`No Bone2D children` ×11） | ✅（範圍內） | 同函式、同風險面：`add_child(_skeleton)` 由迴圈**前**（原 `:117`）移到迴圈**後**（`:148`）→ 整棵骨架離樹建好再入樹；READY 由子而父，非葉骨當下已見自己的 Bone2D 子骨。**數目對證（我實算）**：非葉骨 **11 根**（16 − 5 葉：`head`／`hand_l`／`hand_r`／`foot_l`／`foot_r`）＝ 修前 W2 **11 條** |
| ⑥ 不動結構（節點名／掛點／掛骨方式／動畫軌道路徑／`face_snapshot`） | ✅ | `git show --stat f13c132` **只 2 檔**（`scripts/hero_rig.gd`＋`tools/probes/README.md`）；diff 僅 3 個 hunk、**全在 `_build_skeleton`**：`order` 16 名未改、`BONES`／`PARTS`／`ANCHORS` 未改、`_build_parts()`／`_build_animation_player()` 未動 → 節點路徑 `Skeleton2D/root/...` 與動畫軌道路徑不變；`face_snapshot.txt` **無 diff**（未新增／改名 const 或 func）→ 合 I-22 |
| ⑦ 無視覺變化 | 設計同意（讀碼） | 部件仍 `bone.add_child(spr)`（`:195`），渲染走節點 transform；`rest` 只被 `Skeleton2D` 的 bone_setup 消費——**全倉 `modification_stack`／`set_bone_rest`／IK 皆 0 命中**（我 grep 過 `scripts/`）→ **沒有任何東西用 rest 改寫節點 transform** → 畫面不變。root 骨 rest 相對 `Skeleton2D`、其餘相對父骨，座標系一致 |

**設計面結論**：① 這支真正的價值**不是「少 16 行噪音」，是補上「會被噪聲掩蓋的真錯」這個盲區**——修前每次載 `main.tscn` 固定刷 16 條 `ERROR`，新 `ERROR` 容易被當噪聲掠過；工程**沒走「最小白名單」備案而修源頭，是我按卡面最想要的結果**。② 修法在**引擎語義層**（rest 明寫）而非「加係數繞過」——與 `S1-01` 把 `hero_roster` 抬成單一事實源同一種思路：**把隱式假設寫成明碼**。③ 備案既然作廢，卡面「最小白名單」那半句**不要再當可選路徑引用**（EXIT 口徑見下）。

**⚙ 基線變化確認（主理人要我把「白名單縮小」這件事寫實，EXIT 據此寫門控）**
- **方向是單向收緊**（只刪豁免、不新增也不放寬）：`W1`、`W2` 由「豁免但計數」→ **「再出現即紅」**；殘餘合法噪聲 ＝ **`W3`／`W4`（退出期）＋ `probe_hero_anim` 的 `W6` ×1**；`W5`（Thread 未落地）一向不豁免。
- **我確認這項基線變化成立**，建議 EXIT 門控句寫成：「**所有探針／回歸鏈／`--quit` 的 `det == 0` 與 `No Bone2D children` 計數必須為 0；白名單只剩 W3／W4 ＋ `probe_hero_anim` 的 W6×1；出現 W1／W2／W5 任一行即紅**」。→ 這是**比 Sprint-1 更嚴**的門檻（Sprint-1 是「W1 16＋W2 11 算合法噪聲」）。
- **與 QA 對齊（我對稿無出入）**：`06-sprint-02-qa.md` §1.2 已把 W1／W2 列為**已刪除**、寫明「原『不可消除 → 最小白名單』備案條款**作廢**（工程沒走）」、TC-D01／D07 逐支 `grep -c` 歸零、TC-D03 查 README 同步 → 與我讀到的 README §2.1 **同口徑**（該檔現仍為 quality-lead 在飛修改中，我只讀未改）。
- **歷史文件不動**：`05-sprint-01-qa.md` §1.2.1 的 W1~W4 是 **Sprint-1 凍結紀錄**，維持原樣（QA 採「在 `06` §1.2 記『W1／W2 失效』」）→ **我同意這個做法**，不加指路也可。

**記錄 V-9（低，可選）：`rest` 寫法在 `BONES` 擴欄時會靜默失真。** `bone.set_rest(Transform2D(0.0, bone.position))` 硬寫「只有位移」。今日 `BONES` 16 條全是 `[parent, position]`（`:31-48`）→ 正確；但日後若在 `BONES` 加角度／縮放欄（例如改 `bone.rotation`），rest 仍會停在「無旋轉」→ bone_setup 的 length／angle 會算歪（**不會崩、不會噴錯**，但與實際本地 transform 不一致）。二選一：把該行改成 `bone.set_rest(bone.transform)`（此時 rotation／scale 都已設好，rest 必然自洽），或在常量旁註「加角度欄時同步改 rest」。**不阻斷**（現值正確）。

**記錄 V-10（低，可選）：兩處探針註釋仍以「16 行 `det == 0` 是常態」為前提，現已不成立。** ① `tools/probes/probe_reset_run_state.gd:18`「headless 建 HeroRig 的 Skeleton2D 會有 16 行既有 `det == 0` ERROR」；② `tools/probes/probe_flash.gd:143`「那會在 headless 下建 HeroRig 的 Skeleton2D，噴 16 行既有的『det == 0』ERROR」。→ `probe_hud_pointer.gd:15-16` 已由工程在飛那支改好口徑（我讀到新註釋「再看到 `det == 0` 就是紅」），**這兩支還舊**。建議下一支相關提交順帶改（純註釋、零行為），或記 Sprint-3 文件清掃。**不阻斷**。
- 併入 V-10（不另起）：README §2.1 W2 列引的 `hero_rig.gd:139/141…` 是**修前** backtrace 行號（修前 139／141 ＝ 兩處 `add_child`；修後是 `:141`／`:143`）——那是對引擎訊息原文的忠實引用、**不算錯**，若要更保險可加「（修前行號）」。

---

## 10. `probe_hud_pointer` 對照組輪詢化（`3df66f2`）設計評審：**PASS**

> 卡面：`06-sprint-02-plan.md` §2 第 6 項。來源：`05-sprint-01-qa.md` §1 留給 Sprint-2 的第 ② 條（`probe_hud_pointer` 對照組斷言 `FLAKY-SENSITIVE`，建議改輪詢等物理幀）。評審方式：讀 `git show 3df66f2`（2 檔 `38+/10−`）、`tools/probes/probe_hud_pointer.gd` 全文、`scripts/hud.gd:265-279`、`scripts/hero.gd:258-259`；**我未跑探針**。

| 卡面 DoD | 核 | 證據 |
|---|---|---|
| 對照組改**有界輪詢物理幀**，不再依賴單幀時序 | ✅ | `_poll_physics(pred, max_frames)`（`:136-141`）：逐 `await physics_frame` 等謂詞變真、回 `[是否命中, 用掉幾幀]`；對照組 `POLL_MAX_FRAMES = 30`（`:26`，≈0.5s 寬鬆上限）→ 等不到才 FAIL；舊的「`await process_frame`×2 就下判斷」（賭運氣）已移除 |
| 斷言仍 **15/0**、單跑 3 次穩定 | 採信工程回報（歸 QA 復跑） | 我靜態數 `_check` 呼叫點 **16 處**：`:39` 是載入失敗早退、`:73`／`:88` 是「真指標不在 HUD 上」才跑的條件式 → **正常路徑恰 15 條**，與 15/0 相符；**無新增、無刪除斷言**。3 次串行全綠＝工程自報 |
| README §3 第 7 條同步 | ✅ | 改「**已落地**」口徑：寫明 `_poll_physics()` 所在、`GUARD_WAIT_FRAMES = 8`／`POLL_MAX_FRAMES = 30`、實測 2/30 命中、兩行 INFO 的格式（`:99-107`） |
| **判據未軟化**（我逐行核） | ✅ | 對照組仍要求 `_attack_cd > 0` **真的出現**（`bool(ctrl[0])`，`:115-116`），只是「等」由固定 2 幀改成最多 30 幀；**守衛半反而變嚴**：舊寫法只在第 3 幀看一次，新寫法在 **8 個物理幀的每一幀**都取樣，任何一幀 `_attack_cd > 0` 即 FAIL（`:98-102`） |

**→ 只有「等待方式」變了，判據沒變——這是設計口要的「修探針、不修結論」。** 另核三點：
- **`_pointer_over_ui()` 的即時性**：新碼把 `hero._pointer_over_ui()` 斷言（`:96`）移到 `_press_mouse(true)` 之後**不再等幀**。我讀 `hud.gd:265-268` → `_hits_ui(_root, _pointer_position())`、`hero.gd:258-259` → `hud.is_pointer_over_ui()`：**純同步讀值**（override 寫入即生效）→ 不需等幀，**不會引入新的時序依賴**。
- **守衛半不會誤放（假綠）**：`_attack_cd` 一旦被點著就 >0 再逐幀遞減，而輪詢是**每幀取樣**而非只看最後一幀 → 不會出現「第 1 幀打出去、第 8 幀 cd 已歸零就漏抓」。
- **新增兩行 INFO 的歸屬**：`[HUD-PTR] INFO guard fired=… frames=…`／`control hit=… frames=…` 屬 README §2.2「探針自報 INFO（不算紅、不入白名單）」那類。**順帶一個現成觀測點**：這兩行可當 Sprint-2 EXIT 後「實際等幾幀」的漂移指標（工程自報 8/8、2/30）。

**順手記 V-11（極低，可選）**：`tools/probes/README.md:97` 標題仍寫「寫探針的**六條**硬規矩」，本節內已有第 7 條（blockquote，`:99-107`）→ 標題與內容差一。改標題為「七條」或把 blockquote 冠成「補記（第 7 條）」即可。**不阻斷**、不影響任何斷言與門控。

**設計面結論**：① 這支的意義是**測試可信度**——`05-sprint-01-qa.md` §1 第 ② 條指它「對時序／負載敏感」，擱著就會在 Sprint-2 起任何 CPU 噪聲下假紅；現在「等待有上限、命中幀數可查」；② 守衛半由「只看一幀」升級為「8 幀逐幀看」，覆蓋面**變大**而非縮小——與 `DEBT-det0` 的白名單收緊（§9）同一個方向；③ 行為面零改動：只動 `tools/probes/` 兩檔，`scripts/`／`assets/`／`data/` **一字未改** → 無 gameplay 風險、無設計口需追認的行為變更。

---

## 11. 總結判定（v2.0 · 終稿）

### 判定：**✅ PASS —— 設計口簽核通過，建議放行**

| 維度 | 結論 |
|---|---|
| **設計評審** | **7／7 PASS**（§2～§10），無阻斷項、無待審 |
| **QA 獨立複跑** | **PASS**，錨點 `HEAD=0b7741d`（14 支 **222 條**；附 1 條非阻斷 CONCERNS-1） |
| **BLK-2** | **✅ 已關閉**（四判據：設計口逐條核 ＋ QA 實測 ＋ 主理人簽字）→ **H1 48 表解禁（本波不入庫）** |
| **門控 3 雙簽** | 設計評審 PASS ＋ QA 複跑 PASS → **達成** |
| **工作區** | 乾淨；錨點後只有 docs 提交（`682e8d2`／`d306d38`／`c5144b7`） |

### 11.1 逐項一頁（7 項）

| # | 項 | 提交 | 設計判 | QA 實測（`0b7741d`） | 一句話 |
|---:|---|---|---|---|---|
| 1 | `S1-01` `hero_roster` 單一事實源 | `4087580` | PASS | `probe_hero_roster 20/0` | 10 對逐字、回副本、未知回落 H0 |
| 2 | `S1-03` `_atlas_path()` 走 `hero_id` | `187c05b` | PASS | `probe_hero_anim 22/0`；grep 硬編 `return` == 0 | 48 條路徑集合與拆前相同（互不重複、48 張全在，其中 8 對內容重複屬已知 R-2）、`nosword` 活碼保留 |
| 3 | `S2-07` 合併式 manifest ＋ 覆蓋守衛 | `92e9267` | PASS | 親跑 ×2 → `assets/ui`／`design/ui-export` **0 diff**、md5 三值同 | 重跑安全由「人記」變「程式保證」 |
| 4 | `S7-11` 字體層級對齊（裁定 ②／`U7`） | `1f357fd` | PASS | 四 key 全在庫、實跑零警告 | 降級寫明白三層到位；`I-05` v1.3 已對齊 |
| 5 | `DEBT-det0` `det == 0` ×16 清查 | `f13c132` | PASS | `det == 0` **0**、`No Bone2D children` **0**（原 16／11） | 修源頭（`rest` 明寫）＋ **W1／W2 退出白名單** |
| 6 | `probe_hud_pointer` 對照組輪詢化 | `3df66f2` | PASS | 串行 ×3 全 **15/0**、三次 INFO 逐字同 | 等待有界、**守衛半更嚴**、判據未鬆 |
| 7 | `terrain manifest` objects 21→36 | `1046241` | PASS | manifest 36 條結構 ＋ `build_props --verify` **15/15**；`qa_props` 14/15（1 例既有例外） | 舊 21 條 deep-equal、新 15 條 anchor 逐條相符 |

### 11.2 設計口最在意的三件事（這波到底換到了什麼）

1. **單一事實源**——`hero_roster` 抬到 `data/themes/index.json` 頂層（`S1-01`），`hero.gd` 不再硬編字串（`S1-03`）：**「同一件事兩份資料」的孤島被拆掉**，H1 10 主題不再需要改程式。
2. **重跑安全**——`S2-07` 合併式 manifest ＋ boss 已改色守衛 ＋ 順序無關實測：素材重跑從「靠人記順序」變成「程式保證」，且**我與 QA 各自獨立連跑兩次、`0 diff`、md5 三值相同**。
3. **把盲區補上、把門檻抬高**——`S7-11` 把降級寫明白（三層）；`DEBT-det0` 不只砍 16 行噪音，而是**修源頭、讓白名單單邊收緊**（W1／W2 再出現即紅）——這比 Sprint-1 的門檻更嚴；`probe_hud_pointer` 讓「等待」有界而「判據」不變。

### 11.3 記錄項去向（無一懸空）

| 記錄 | 內容 | 去向 |
|---|---|---|
| V-1／V-2 | 卡面勘誤（`S1-01` 守門探針、`S1-02` 前置已完成） | ✅ 已當場改 `04-epics-stories.md` |
| V-5 | `_atlas_cache` 舊 hero 不清 → 上界 | **Sprint-3**（上界調參卡，等 G-7 實測數字） |
| V-6 | `keep_on_disk` 字面值可抽常量 | **Sprint-3**（低·可選） |
| V-7 | `I-05` 現況注三處過期 | ✅ 已閉合（art `6a2fb05`，a11y **v1.3**） |
| V-8 | `assets-inventory.md:75` 生成器欄 | ✅ 已閉合（art `3f6f739`） |
| V-9 | `set_rest(位移)` 擴欄會靜默失真 | **Sprint-3 首個小卡**（改 `set_rest(bone.transform)`）——主理人裁定 |
| V-10 | 兩處探針註釋仍以「16 行常態」為前提 | **Sprint-3 文件清掃**——主理人裁定 |
| V-11 | README §3 標題「六條」vs 第 7 條 | **Sprint-3 文件清掃**——主理人裁定 |
| Q-12／R-1 | `iso_terrain.gd:94 scatter_decor()` 消費 `objects` 全表 | **Sprint-3 開卡（優先）**：啟非森林主題前必須過濾——主理人裁定、本波不驗證 |
| CONCERNS-1（QA 文檔編號 **Q-13**） | `stone_bridge` `qa_props` **14/15**（`border_clear=false`／`ground_sits=null`） | **art 既有書面例外**，裁定原文 `design/art-asset-register.md:325-326`「主理人裁定（2026-12-24）= ① 接受為書面例外（不重生）」→ **本條關閉**；不進本波門控（兩處 README 舊話已由 art `d40c8b7` 對齊 → Q-15 關閉） |
| Q-16（QA 提、我讀碼複核屬實） | **H1 48 表三前置**（詳見 §8）：① `probe_hero_anim.gd` S1-03 區塊 6 條 `_check` 要同批複查——**2 紅**（`:152`／`:155`）／**1 待複核**（`:158`）／**3 不受影響**（`:137`／`:143`／`:161`）；② `build_pixellab_hero_a0.py:157` 仍寫 `hero_{action}_{facing}.png` → **會覆蓋 H0 別名檔**；③ `assets/sprites` 內 `hero_h1_*` 0 張（原畫未生成） | **Sprint-3 開 H1 卡時一並做**（探針雙分支：有表走 `hero_h1_*`、負向用 `h2_corp_data_reaper` 驗回落／warn-once／cache；構建腳本加 `--hero-id` ＋ 拒絕寫別名 guard）。**本波不入庫 → 未觸發**；QA `06-sprint-02-qa.md` Q-16、`06-sprint-02-exit.md` §5 第 8 項同記 |
| Q-14 | Sprint-1「194」實為 **196**；本波 **222**＝196+20+6 | 已記 `06-sprint-02-qa.md` §0／§2.1 與本文件 §8；`05-sprint-01-qa.md` **原文凍結**，另加 **v1.4 勘誤注**（4 行純新增、0 刪改，`c0604ac`，主理人批准） |

### 11.4 設計紅線掃描（四條全過）

- **主導策略**：本波 7 項全屬治理／契約／工具面；唯一碰執行期的是 `f13c132`（補 `Bone2D.rest`，**無視覺、無行為變更**——`probe_perf` median 6.90ms 偏 0.1%、`probe_draw 3/0`、`probe_hero_anim 22/0`）→ **無**。
- **經濟失衡**：未動經濟／掉落／進度曲線 → 不適用。
- **認知過載**：未動版面／字級（`S7-11` 只改字體落點，`I-06` 的 ≥16 不變）→ **無**。
- **支柱漂移**：`BLK-2` 關閉方向與 ADR-002（**一主題一英雄**／`hero_id` 唯一入口）一致；白名單收緊與「不拿白名單當藉口」一致 → **無漂移**。

### 11.5 給主理人／用戶的三件事

1. **放行**：門控 3 雙簽已達成 → 建議 `06-sprint-02-exit.md` 直接寫放行；**白名單門控句照 §9 措辭**（`det == 0` 與 `No Bone2D children` 必須為 0；白名單只剩 W3／W4 ＋ `probe_hero_anim` 的 W6×1；W1／W2／W5 任一即紅）。
2. **BLK-2 簽字**：四判據齊（§7）→ 簽後解禁 **H1 48 表**（本波不入庫；art-director 已在待命核「H1 入庫解鎖」）。
3. **Sprint-3 開卡建議（依優先序）**：① `scatter_decor()` 過濾（Q-12／R-1，**擋第二主題，最優先**）；② `_atlas_cache` 上界（V-5，待 G-7 實測）；③ 文件／代碼清掃小卡（V-6／V-9／V-10／V-11 可併一張）；④ 承接 Sprint-1 遺留（主理人已收）；⑤ **H1 48 表前置包（Q-16）**——隨 art 的 H1 入庫卡一並做（探針改雙分支 ＋ 構建腳本 `--hero-id`／拒寫別名 guard；H1 原畫尚未生成）。

---

**設計口簽署**：文策淵（design-strategist）· 2026-12-24／25 · 本文件為**設計判定**，非測試執行報告（測試結論見 `06-sprint-02-qa.md` §6）。
