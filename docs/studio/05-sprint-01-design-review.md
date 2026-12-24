# Sprint-1 · 設計評審（Design Review · 範圍檢查）

- 評審者：文策淵（design-strategist）　·　日期：2026-12-24
- 評審對象：`docs/studio/05-sprint-01-plan.md` §2 的 **12 支 Story**（＋ §5 的 2 張並行美術卡）
- 評審依據：`01-design-baseline.md`（支柱 P1–P4／範圍分層）／`01a-design-decisions.md` §一（U1–U6 定稿）／`gdd/crystal-active-skills.md`（M7）／`gdd/economy-shop.md`（M9）／`gdd/theme-pack-contract.md`（S14）／`04-ux-spec.md` v1.1／`02-art-bible-v2.md` §6／`03-accessibility-spec.md` v1.1／`04-asset-spec.md`
- 評審範圍：**只問「設計對不對、有沒有越界」**，不評工時、不評程式品質、不重複 `05-sprint-01-qa.md` 的測試項
- 本文件**不重複** Sprint-1 計劃表的 Story 描述，只寫設計判定與發現

---

## 1. 判定

> **設計門控：PASS（有條件）** —— 不是 CONCERNS。

| 維度 | 判定 | 一句話理由 |
|---|---|---|
| 範圍**越界**（碰了本期不該碰的設計紅線） | **PASS** | 12 支 Story 無一支觸及定價表、元素數量、7 元素凍結、幣種、永久屬性；Sprint-1 全程零 `assets/` 變更（美術卡另計） |
| 與 GDD／UX 規格**一致** | **PASS** | S0-06／S0-14 的文字與 `04-ux-spec.md` §1.5／§4.3／§8.5（U-1／U-2／U-3）**逐字對得上**；S0-03／S0-04／S0-05 對得上 M7／M9 的重置與 `S11`／`S4` 門檻 |
| 與**凍結裁定**一致 | **PASS** | C21（7 主題作廢）、U1–U6、R-2＝a、A-3 否決、R-8（兩層 14 檔）皆未被 Sprint-1 反轉 |
| **可驗收性** | **CONCERNS（2 條，非阻斷）** | **D-01／D-02**：S0-06 與 S0-03 的 DoD 各有一句要求「對 Sprint-1 尚不存在的 M7／M9 狀態做事」→ 照字面無法通過，需改措辭（見 §5） |

**放行條件（不阻斷 Sprint-1 開工，但 S0-03／S0-06 提交前要處理）**：D-01、D-02 的 DoD 措辭修正，以及 D-03 的 `KEY_EQUAL` 同步刪除。

---

## 2. 12 支 Story 的設計合規表

| 順序 | Story | 觸及的設計面 | 對應設計依據 | 設計判定 |
|---:|---|---|---|---|
| 1 | `S0-07` 公開面快照 | 無（工具） | — | ✅ 不涉設計 |
| 2 | `S0-08` `probe_hero_anim` | 48 邏輯路徑集合不變 | `theme-pack-contract.md`（`hero_<hero_id>_<action>_<DIR>`；`hero_<action>_<DIR>` 為 H0 別名） | ✅ 探針守住 H0 別名路徑，**方向與 BLK-2 一致**（先凍結、後改走 `hero_id`） |
| 3 | `S0-09` `probe_enemy_sheets` | 敵人 sheet 9 種 | `01-design-baseline.md` §4（S08 敵人系統） | ✅ 不涉玩法改動 |
| 4 | `S0-10` `probe_talent_panel` | 星盤詳情 panel 幾何 | `02-art-bible-v2.md` §7（星盤拆分不改版面） | ✅ **為「拆分不改 UI」守門**，正是設計要的 |
| 5 | `S0-11` `probe_perf` | 效能基線（120 敵 p95 14.87 ms） | `01-design-baseline.md` §2.6（P1 雙壓同屏的效能前提） | ✅ 設計上「不新增逐幀迴圈」的守門 |
| 6 | `S0-12` `probe_draw`（G-1） | 無（探針先驗） | — | ✅ 只影響 ADR-005 實作方案，**不動任何設計數值**。**已結案**：quality-lead 實跑 `DRAW_CALLED · HELPER_OK`（`_draw` calls=2、helper calls=2）→ **方案 A 成立**（「呼叫時機＋helper 可畫」為真），本評審原先掛慮的「退方案 B」未發生；`probe_talent_panel` 的 rect digest 可作守門證據 |
| 7 | `S0-13` 50 seed 覆蓋度 | 森林生成可重現 | `01-design-baseline.md` §6（關卡／地圖） | ✅ 不涉設計改動 |
| 8 | **`S0-06` 模態 gate 補鎖** | **R-UX-3／U-2／U-3** | `04-ux-spec.md` §1.5（6 行守衛）、§5.3（互斥矩陣）、§8.5 U-2／U-3 | ✅ 一致；⚠ 見 **D-01**、**D-03** |
| 9 | `S0-04` E-9（`dead` 截 4 幀，不動 `hframes`） | 死亡動畫播放長度 | `04-asset-spec.md` §3.3；`03-accessibility-spec.md`（不涉） | ✅ 與美術側一致；**不動 48 表結構**，`S0-08` 的斷言仍成立 |
| 10 | `S0-05` E-10（`Fx.flash_node()`／`flash_scale`） | 受擊提亮收斂、`A-01` 閃光開關、`S4` ≤3 次/秒 | `03-accessibility-spec.md` §6.1（0.33 s 最小間隔＝門檻）、§6.3 第 1 列（閃光關清單）、`04-ux-spec.md` §4.7（閃光關通則） | ✅ **0.33 s 間隔就是 `S4` 的 3 次/秒**，數值對得上；`if _action != "hurt"` 與 `04-asset-spec.md` §3.2 一致 |
| 11 | **`S0-03` `_reset_run_state()` 抽取** | M7 `cd_left`／M9 `run_boost`／`run_gold` 的**新局重置** | `gdd/crystal-active-skills.md` §3.2（`begin_run()` 全清 0）、`gdd/economy-shop.md` §3.1（每局重置）／§五 E-4 | ✅ 方向正確（**正是 M7／M9 兩份 GDD 的重置要求**）；⚠ 見 **D-02** |
| 12 | **`S0-14` HUD 指標守衛（U-1／U-9 前半）** | **`hud.is_pointer_over_ui()`＋`hero.gd:237-239` 守衛** | `04-ux-spec.md` §4.3（按鈕 `mouse_filter = STOP` 的必要配套）、§8.5 U-1／U-9 | ✅ **這是 `S4-11`（HUD 水晶技能按鈕）的硬前置**，排進 Sprint-1 是對的（早一期消掉「點按鈕順帶揮刀」的體感 bug） |

**§5 的 2 張並行美術卡**：`A-1`（7 元素 14 檔，符號 `#E4ECEF` 固定、底板 `#17212B`、描邊 `#9FB3C8`）＝ `04-asset-spec.md` §1 的 R-8 A 案，**採兩層**，與 `S2`／`S3` 的色盲需求一致，設計側 **核准**；`A-2`（`bar_fill_boss.png` 改 `#9A78B8`，位置／alpha 不動）＝ `04-ux-spec.md` §4.4 的 `S12` 前置，設計側 **核准**（`#9A78B8` 是圖形色，**不得**被當正文色，兩份文件都已寫明）。

---

## 3. 四條設計紅線與四項凍結的核對

| 項 | 基準 | Sprint-1 有沒有碰 | 判定 |
|---|---|---|---|
| 定價權威表 | `economy-shop.md` §3.3／§3.4（多商品 `price_base`／`run_factor`／折扣不疊加） | **沒碰**（`R-UX-2 ＝ A` 的裁定就是「不改任何數值」） | ✅ |
| 商品白名單與禁售清單 | `economy-shop.md` §3.4（6 類、禁永久屬性） | 沒碰 | ✅ |
| 元素數量與 7 元素凍結 | `01a-design-decisions.md` §1.1（C21 後 10 主題共用 5 技能、7 元素不變） | 沒碰（`A-1` 只做 7 元素圖標，**不新增元素**） | ✅ |
| 幣種與經濟隔離 | `economy-shop.md` §3.1（`run_gold` 局內、不寫 `Meta`） | `S0-03` 只是把重置集中，**不新增幣種** | ✅ |
| A-3｜`idle` 截 4 幀 | 已否決（8 幀 md5 全同＝靜帧） | 沒碰 | ✅ |
| R-2｜`attack` / `attack_wave` 併回一套 | 拍板 ＝ a | Sprint-1 **不做**（屬 `S1-03`／資產側）；`probe_hero_anim` 只需多一行 `duplicate_sheets: 8` | ✅（見 D-06） |
| R-8｜元素圖標兩層 | 拍板 ＝ 兩層 14 檔 | `A-1` 照做 | ✅ |
| R-UX-1｜同波最多 1 個強制模態 | `04-ux-spec.md` §5.1 | Sprint-1 不建商店面板（`S5-03` 在 Sprint-3）；`S0-06` 的 gate 只做「有覆蓋層就封鎖」，**不改排程** | ✅ |

**Sprint-1 明確不做（本文件確認認可）**：M7 結算、`hero_roster`、`assets/` 像素替換、EPIC-3 拆分。這四項不進 Sprint-1 **都是設計上正確的**：M7 結算前置是 `S0-06`（本期做）；`hero_roster` 是 BLK-2（Sprint-2 首卡）；美術像素替換在 Sprint-1 會與 48 表的探針撞車。

---

## 4. 通過的部分（明確列出，免得被當成漏審）

1. **`S0-06` 的守衛白名單與我的規格一致**：`1`–`4`（卡片 1–3 ＋ 事件 1–4 共用的 4 個數字鍵）／`空格`／`Esc`，形成「L4 期間連 `C`、`Q/E/R`、方向鍵、左右鍵都封」的閉包。**這就是我把 BLK-3 的 R-1 落到輸入層的關鍵一步**。
2. **`modal_lock_active()` 判定範圍擴為「任何覆蓋層」** = `04-ux-spec.md` §5.3 互斥矩陣，與 R-UX-1 不衝突（R-UX-1 管「會不會自動出現」，此處管「出現時能不能操作」——兩件事）。
3. **`S0-14` 排在 `S4-11` 之前**：`04-ux-spec.md` §4.3 的按鈕若無 `is_pointer_over_ui()`，`hero.gd:237` 的全域 `is_mouse_button_pressed` 會在點按鈕的同一幀揮刀。Sprint-1 做掉＝Sprint-2 的 HUD 按鈕不用回頭補。
4. **`S0-05` 的「同一幀只有一個提亮來源」**：與 `02-art-bible-v2.md` §6.4 的「連發不得疊成持續高亮」同向，也讓 `S9`／`S4` 驗收**不需要額外故事**。
5. **`S0-04` 不動 `hframes`**（只截可播幀數）：符合「48 表邏輯結構凍結」——這條若動了，`S0-08` 的 48 條斷言與 `S1-03` 的 `hero_id` 遷移會同時失去基準。

---

## 5. 發現（6 條；D-01～D-03 需動作，D-04～D-06 為記錄）

| # | 嚴重度 | 發現 | 建議（我一字不改工程文件，只提請） |
|---|---|---|---|
| **D-01** | ⚠ 中（**S0-06 提交前**） | `S0-06` 的 DoD 寫「`skill_runtime.cast()` 與 **`crystal_active.cast()`** 吃同一道 gate」——但 `crystal_active.gd` 在 Sprint-1 **尚不存在**（`S4-02`，Sprint-2）。照字面驗收會「探針找不到對象」 | 把 S0-06 的 DoD 改成：**① gate 做成公開查詢 `modal_lock_active()`（含輸出「鎖住的是哪一層」以便除錯）；② Sprint-1 只對 `skill_runtime.cast()` 實接；③ `crystal_active` 留一句 TODO，由 `S4-02` ／`S4-11` 接上。** 這樣 S0-06 可獨立結案、Sprint-2 不用回頭改 gate 簽名 |
| **D-02** | ⚠ 中（**S0-03 提交前**） | `S0-03` 的 DoD 寫「`run_gold`／**M7 `cd_left`**／**M9 `run_boost`** 全走 `_reset_run_state()`」——但 `cd_left`（`S4-02`）與 `run_boost`（`S5-04`）在 Sprint-1 **都還不存在** | 把 DoD 改為「`_reset_run_state()` 先收**既有**重置項（`main_campaign.gd:44-62`：`state`／`_paused`／`time_scale`／`first_wave_started`／`run_gold`／`Balance.reset_run()`／`apply_equipment()`／hero 等級／`reset_actives()`／`crystal.reset()` 等），**並在函式末尾留兩個具名註釋呼叫點**：`# M7 cd_left → S4-02`、`# M9 run_boost → S5-04`；並在 `04-epics-stories.md` 的 S4-02／S5-04 各加一句「須在 `_reset_run_state()` 內註冊」。**設計意圖（新局全清）不變，只是不在本期對不存在的欄位寫斷言** |
| **D-03** | ⚠ 低（**順手改**） | 我在 `04-ux-spec.md` v1.0 §1.5 的 6 行守衛白名單裡**誤植了 `KEY_EQUAL`（`=`）**，`05-sprint-01-plan.md` §2 的 S0-06 照抄了這一版 | **我已從 `04-ux-spec.md` §1.5 移除 `KEY_EQUAL`（v1.1）**，該處加了一行更正說明。**S0-06 請同步刪掉 `=`**——L4 期間沒有任何需要 `=` 的操作（`=` 是星盤放大鍵，而星盤是 L3，與 L4 不可能同場）。白名單最終為 6 鍵：`1`／`2`／`3`／`4`／`空格`／`Esc` |
| **D-04** | 記錄（**Sprint-2 前**） | `04-epics-stories.md` 的 `S4-11` 仍寫「徽章 **`badge_act.png`**」，而 `04-asset-spec.md` §1.7 掛載點表與 `04-ux-spec.md` §4.3 已定 **`emblem_crystal.png`（132×132，縮至 96×96）** | 請工程在動 `S4-11` 之前改字（`badge_act.png` 是星盤節點徽記，`emblem_crystal.png` 才是水晶本體符號）。**不阻斷 Sprint-1** |
| **D-05** | 記錄 → **✅ 已關閉** | Sprint-1 全部是探針與地基，**沒有任何 Story 落地 `S11`（字號 ≥16）與 `Access`／`A-01`～`A-12`**（屬 EPIC-7）——這**不是越界，也不是遺漏**，但 `05-sprint-01-qa.md` 的探針若把「字號」或「`Access` autoload」寫進 Sprint-1 的綠燈條件，會**誤判紅** | **quality-lead 已讀源碼核對（2026-12-24）**：`probe_boot.gd` 的 35 項＝11 個 autoload 名稱＋順序（`EXPECTED_AUTOLOADS` **不含 `Access`**）＋各 autoload 公開 method 存在性 ＋ 4 條 ADR-001 渲染基線，**零字號、零 `Access` 斷言**（實跑 35/0）；`probe_talent_panel.gd` 只比 rect 摘要（`label_count`/`label_digest`/`visible_count`/`visible_digest`），**無 `font_size`**（實跑 12/0）。她並在 `05-sprint-01-qa.md` 單列「**本期不驗清單**」（`S11` 字號、`Access`／A-01～A-12、`AC-UX-*` 的 UI 面），明寫「不驗 ≠ 漏驗」→ **本條結案，判定不變** |
| **D-06** | 記錄（**配合 R-2＝a**） | `hero_attack_*` 與 `hero_attack_wave_*` 逐位元組相同 → 48 條「邏輯路徑」裡只有 40 張唯圖 | `probe_hero_anim` 照計劃加計數欄位 `duplicate_sheets: 8`（plan §2 已註明）。**設計確認：這不影響 `S0-08` 的 48 條斷言**（路徑集合不變），也不影響 `04-ux-spec.md` §3.3 的兩個 action（`attack_melee`／`attack_wave` 仍是兩個綁定，只是共用動畫） |
| **D-07** | 記錄（**過程偏差，已回復**） | `998d95f`（`S0-12` 提交）**誤刪 `scripts/sprite_stack.gd`（59 行）**，4 分鐘後 `fc27ebc` 已恢復（quality-lead 記錄） | **設計面影響＝零**：`sprite_stack.gd` 是英雄分件堆疊（繪製層），不屬 48 表路徑集合、不涉任何設計數值；`probe_hero_anim` 的斷言不受影響。**設計側提醒**：探針類 Story 的提交應限定路徑（`git add` 只加探針檔），否則「探針綠」的證據本身會被夾帶改動污染——這與 `I-26`（不得順手夾帶）同源，建議寫進 QA 的「過程偏差」與 Sprint-2 的提交守則 |

---

## 6. Sprint-1 EXIT 的設計門控（對應 `05-sprint-01-plan.md` §4 的最後一項）

| # | 條件 | 我的動作 |
|---|---|---|
| 1 | `S0-06` 落地後，我抽查「L4 期間按 `C`／`Q`／`E`／`R`／方向鍵／左右鍵／`1`–`7` 皆無效、`Esc` 仍可暫停、白名單只有 6 鍵」 | 復核 `AC-UX-04`（真機或探針輸出皆可）。**quality-lead 已把「按 `=` 也無效」寫成獨立反例用例**（正好鎖住 D-03 的刪改），我收貨時看這一條的通過紀錄 |
| 2 | `S0-14` 落地後，我抽查「`is_pointer_over_ui() == true` 時不進近戰分支」 | 復核 `AC-UX-06` 的前半（按鈕實作在 `S4-11`，本期只驗守衛） |
| 3 | D-01／D-02／D-03 三條措辭修正是否進 `05-sprint-01-plan.md` 與 `04-epics-stories.md` | 若未進，**不影響本判定**，但記為「Sprint-2 開工前的第一件事」 |

**本判定在 Sprint-1 收尾時更新一次**（把「PASS（有條件）」改為最終 PASS 或 CONCERNS）；目前不預先假定通過。

---

## 7. 未決項

**無。** 設計側在 Sprint-1 的所有裁定均已結案：

| 原編號 | 裁定 | 落點 |
|---|---|---|
| R-UX-2 | **A**：接受 ＋ 空狀態引導，不改任何數值 | `04-ux-spec.md` §6.6（文案定稿＋取捨記錄）、§7.3 |
| R-UX-3 | **採納**：L4 戰鬥輸入全封 | `04-ux-spec.md` §1.5 → `S0-06` |
| R-UX-4 | **維持**：商店單擊即買 | `04-ux-spec.md` §6.5 |
| R-UX-5 | **授權已用**：`economy-shop.md` 兩句措辭對齊 R-UX-1（不涉數值） | `economy-shop.md` §2.3 第 3 條、§四 狀態機＋模態互斥條 |
| A-3 | **否決**；`04-ux-spec.md` 全篇無 idle 引用（grep 0 命中），無需改口徑 | `04-asset-spec.md` §3.4；`04-ux-spec.md` §8.6 |
| R-2 | **a**；設計側無動作（§3.3 兩個 action 保留） | `04-asset-spec.md` §3.5 |
| I-09 | **34 條**，兩份文件同數 | `03-accessibility-spec.md` v1.1 §4 I-09／I-09a／I-09b、`04-ux-spec.md` §3 |
