# Sprint-1 · 設計評審（Design Review · 範圍檢查）

- 評審者：文策淵（design-strategist）　·　日期：2026-12-24
- 評審對象：`docs/studio/05-sprint-01-plan.md` §2 的 **12 支 Story**（＋ §5 的 2 張並行美術卡）
- 評審依據：`01-design-baseline.md`（支柱 P1–P4／範圍分層）／`01a-design-decisions.md` §一（U1–U6 定稿）／`gdd/crystal-active-skills.md`（M7）／`gdd/economy-shop.md`（M9）／`gdd/theme-pack-contract.md`（S14）／`04-ux-spec.md` v1.1／`02-art-bible-v2.md` §6／`03-accessibility-spec.md` v1.1／`04-asset-spec.md`
- 評審範圍：**只問「設計對不對、有沒有越界」**，不評工時、不評程式品質、不重複 `05-sprint-01-qa.md` 的測試項
- 本文件**不重複** Sprint-1 計劃表的 Story 描述，只寫設計判定與發現
- **版本**：**v2.2（Sprint-1 收尾定稿 · 2026-12-24 夜）**—— §1 判定由「PASS（有條件）」改 **PASS（最終）**；新增 **§6 EXIT**（判定更新／D-01~D-03 閉合／`AC-UX-04`・`AC-UX-06` 複簽／`plan §2` 逐列對帳／邊界外與工作區／收尾實跑）；§2、§5 的 D 項加「已閉合」標記。**v2.1 補**：`C-1` 由 `e0d9330` 關閉（`probe_modal_gate` 22→**24/0**）→ §1／§6.1 的非阻斷留白改 **0**、§6.3 `AC-UX-04` 改 **PASS（無留白）**、§6.2／§6.6 的 `probe_modal_gate` 數字同步 24；§6.4 的 `plan §2` 三格已由主理人改完並複讀確認；§7 補「字體檔裁定 ②」一列。**v2.2 補（引用收准）**：§6.3／§6.6 的證據改引 `05-sprint-01-qa.md` **§10.6／§10.7**、錨點 **`HEAD=3862b0f`**（13/13 綠、**194 條**、`probe_modal_gate 24/0`、`acceptance_probe 34/0/2`；§10.5 的 192 條／gate 22 為舊批）；§6.3 補上 6 行探針原文，並**明寫 `=`（`KEY_EQUAL`）一條只有讀碼證據、不算「逐鍵實打」**。<br>（v1 為 2026-12-24 早的範圍檢查版，內容已完整併入，無另存。）

---

## 1. 判定

> **設計門控：PASS（最終 · 2026-12-24 Sprint-1 收尾）** —— 原「PASS（有條件）」的放行條件（D-01／D-02／D-03）**全部閉合**；**無遺留設計阻斷項**。原 1 條非阻斷留白 **`C-1` 亦已關閉**（`e0d9330`，`probe_modal_gate` **24/0**）→ 本判定**無條件成立**。詳見 §6。

| 維度 | 判定 | 一句話理由 |
|---|---|---|
| 範圍**越界**（碰了本期不該碰的設計紅線） | **PASS** | 12 支 Story 無一支觸及定價表、元素數量、7 元素凍結、幣種、永久屬性；Sprint-1 全程零 `assets/` 變更（美術 P0 卡 A-1／A-2 另計、已核准） |
| 與 GDD／UX 規格**一致** | **PASS** | 五支代碼 Story 與 `04-ux-spec.md` §1.5／§4.3／§8.5（U-1／U-2／U-3）**逐字對得上**；`S0-03`／`S0-04`／`S0-05` 對得上 M7／M9 的重置與 `S11`／`S4` 門檻。收尾實跑：13 支探針全 `exit 0`／`fail=0`（§6.6） |
| 與**凍結裁定**一致 | **PASS** | C21（7 主題作廢）、U1–U6、R-2＝a、A-3 否決、R-8（兩層 14 檔）皆未被 Sprint-1 反轉 |
| **可驗收性** | **PASS**（原 CONCERNS 已解） | D-01／D-02 的 DoD 措辭已在 `04-epics-stories.md` 就地改寫、D-03 的 `=` 已從代碼與四處文檔移除（§6.2）。原 1 條非阻斷留白 `C-1`（`AC-UX-04` 的「`Esc` 仍可暫停／`空格` 不開波」兩條無自動化斷言）**已由 `e0d9330` 關閉**：`probe_modal_gate` 加 2 條實打 → **24/0**（§6.3） |

**放行條件：無。** 本判定即 Sprint-1 設計門控的終值（初版「PASS（有條件）」已被本節取代，保留在 §5 的發現記錄裡）。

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
| 8 | **`S0-06` 模態 gate 補鎖** | **R-UX-3／U-2／U-3** | `04-ux-spec.md` §1.5（6 行守衛）、§5.3（互斥矩陣）、§8.5 U-2／U-3 | ✅ 一致；**D-01／D-03 已閉合**（§6.2） |
| 9 | `S0-04` E-9（`dead` 截 4 幀，不動 `hframes`） | 死亡動畫播放長度 | `04-asset-spec.md` §3.3；`03-accessibility-spec.md`（不涉） | ✅ 與美術側一致；**不動 48 表結構**，`S0-08` 的斷言仍成立 |
| 10 | `S0-05` E-10（`Fx.flash_node()`／`flash_scale`） | 受擊提亮收斂、`A-01` 閃光開關、`S4` ≤3 次/秒 | `03-accessibility-spec.md` §6.1（0.33 s 最小間隔＝門檻）、§6.3 第 1 列（閃光關清單）、`04-ux-spec.md` §4.7（閃光關通則） | ✅ **0.33 s 間隔就是 `S4` 的 3 次/秒**，數值對得上；`if _action != "hurt"` 與 `04-asset-spec.md` §3.2 一致 |
| 11 | **`S0-03` `_reset_run_state()` 抽取** | M7 `cd_left`／M9 `run_boost`／`run_gold` 的**新局重置** | `gdd/crystal-active-skills.md` §3.2（`begin_run()` 全清 0）、`gdd/economy-shop.md` §3.1（每局重置）／§五 E-4 | ✅ 方向正確（**正是 M7／M9 兩份 GDD 的重置要求**）；**D-02 已閉合**（§6.2，`51af9c1`） |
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

## 5. 發現（7 條；**D-01／D-02／D-03 已於 §6.2 閉合**，D-05 已閉合，D-04／D-06／D-07 為記錄）

| # | 嚴重度 | 發現 | 建議（我一字不改工程文件，只提請） |
|---|---|---|---|
| **D-01** | ⚠ 中（原：**S0-06 提交前**）→ **✅ 已閉合（§6.2）** | `S0-06` 的 DoD 寫「`skill_runtime.cast()` 與 **`crystal_active.cast()`** 吃同一道 gate」——但 `crystal_active.gd` 在 Sprint-1 **尚不存在**（`S4-02`，Sprint-2）。照字面驗收會「探針找不到對象」 | 把 S0-06 的 DoD 改成：**① gate 做成公開查詢 `modal_lock_active()`（含輸出「鎖住的是哪一層」以便除錯）；② Sprint-1 只對 `skill_runtime.cast()` 實接；③ `crystal_active` 留一句 TODO，由 `S4-02` ／`S4-11` 接上。** 這樣 S0-06 可獨立結案、Sprint-2 不用回頭改 gate 簽名 |
| **D-02** | ⚠ 中（原：**S0-03 提交前**）→ **✅ 已閉合（§6.2）** | `S0-03` 的 DoD 寫「`run_gold`／**M7 `cd_left`**／**M9 `run_boost`** 全走 `_reset_run_state()`」——但 `cd_left`（`S4-02`）與 `run_boost`（`S5-04`）在 Sprint-1 **都還不存在** | 把 DoD 改為「`_reset_run_state()` 先收**既有**重置項（`main_campaign.gd:44-62`：`state`／`_paused`／`time_scale`／`first_wave_started`／`run_gold`／`Balance.reset_run()`／`apply_equipment()`／hero 等級／`reset_actives()`／`crystal.reset()` 等），**並在函式末尾留兩個具名註釋呼叫點**：`# M7 cd_left → S4-02`、`# M9 run_boost → S5-04`；並在 `04-epics-stories.md` 的 S4-02／S5-04 各加一句「須在 `_reset_run_state()` 內註冊」。**設計意圖（新局全清）不變，只是不在本期對不存在的欄位寫斷言** |
| **D-03** | ⚠ 低（**順手改**） | 我在 `04-ux-spec.md` v1.0 §1.5 的 6 行守衛白名單裡**誤植了 `KEY_EQUAL`（`=`）**，`05-sprint-01-plan.md` §2 的 S0-06 照抄了這一版 | **我已從 `04-ux-spec.md` §1.5 移除 `KEY_EQUAL`（v1.1）**，該處加了一行更正說明。**S0-06 請同步刪掉 `=`**——L4 期間沒有任何需要 `=` 的操作（`=` 是星盤放大鍵，而星盤是 L3，與 L4 不可能同場）。白名單最終為 6 鍵：`1`／`2`／`3`／`4`／`空格`／`Esc` |
| **D-04** | 記錄（**Sprint-2 前**） | `04-epics-stories.md` 的 `S4-11` 仍寫「徽章 **`badge_act.png`**」，而 `04-asset-spec.md` §1.7 掛載點表與 `04-ux-spec.md` §4.3 已定 **`emblem_crystal.png`（132×132，縮至 96×96）** | 請工程在動 `S4-11` 之前改字（`badge_act.png` 是星盤節點徽記，`emblem_crystal.png` 才是水晶本體符號）。**不阻斷 Sprint-1** |
| **D-05** | 記錄 → **✅ 已關閉** | Sprint-1 全部是探針與地基，**沒有任何 Story 落地 `S11`（字號 ≥16）與 `Access`／`A-01`～`A-12`**（屬 EPIC-7）——這**不是越界，也不是遺漏**，但 `05-sprint-01-qa.md` 的探針若把「字號」或「`Access` autoload」寫進 Sprint-1 的綠燈條件，會**誤判紅** | **quality-lead 已讀源碼核對（2026-12-24）**：`probe_boot.gd` 的 35 項＝11 個 autoload 名稱＋順序（`EXPECTED_AUTOLOADS` **不含 `Access`**）＋各 autoload 公開 method 存在性 ＋ 4 條 ADR-001 渲染基線，**零字號、零 `Access` 斷言**（實跑 35/0）；`probe_talent_panel.gd` 只比 rect 摘要（`label_count`/`label_digest`/`visible_count`/`visible_digest`），**無 `font_size`**（實跑 12/0）。她並在 `05-sprint-01-qa.md` 單列「**本期不驗清單**」（`S11` 字號、`Access`／A-01～A-12、`AC-UX-*` 的 UI 面），明寫「不驗 ≠ 漏驗」→ **本條結案，判定不變** |
| **D-06** | 記錄（**配合 R-2＝a**） | `hero_attack_*` 與 `hero_attack_wave_*` 逐位元組相同 → 48 條「邏輯路徑」裡只有 40 張唯圖 | `probe_hero_anim` 照計劃加計數欄位 `duplicate_sheets: 8`（plan §2 已註明）。**設計確認：這不影響 `S0-08` 的 48 條斷言**（路徑集合不變），也不影響 `04-ux-spec.md` §3.3 的兩個 action（`attack_melee`／`attack_wave` 仍是兩個綁定，只是共用動畫） |
| **D-07** | 記錄（**過程偏差，已回復**） | `998d95f`（`S0-12` 提交）**誤刪 `scripts/sprite_stack.gd`（59 行）**，4 分鐘後 `fc27ebc` 已恢復（quality-lead 記錄） | **設計面影響＝零**：`sprite_stack.gd` 是英雄分件堆疊（繪製層），不屬 48 表路徑集合、不涉任何設計數值；`probe_hero_anim` 的斷言不受影響。**設計側提醒**：探針類 Story 的提交應限定路徑（`git add` 只加探針檔），否則「探針綠」的證據本身會被夾帶改動污染——這與 `I-26`（不得順手夾帶）同源，建議寫進 QA 的「過程偏差」與 Sprint-2 的提交守則 |

---

## 6. Sprint-1 EXIT 的設計門控（收尾實做 · `HEAD=5d0d627` 之後）

> 本節取代初版（2026-12-24 早）的「三條待辦」。初版的兩個抽查點（`AC-UX-04`／`AC-UX-06` 前半）、三條 D 項與計劃表對帳，全部在下面逐條結案。

### 6.1 判定更新

| | 初版（開工時） | 終版（收尾） |
|---|---|---|
| 設計門控 | PASS（**有條件**） | **PASS（最終）** |
| 放行條件 | D-01／D-02 的 DoD 措辭 ＋ D-03 的 `=` 刪除 | **無**（三條全部閉合，見 §6.2） |
| 設計側阻斷項 | 0 | **0** |
| 非阻斷留白 | — | **0**（原 1 條 `C-1` 已由 `e0d9330` 關閉，見 §6.3） |

### 6.2 D-01／D-02／D-03 閉合判定

| # | 原問題 | 閉合證據（我逐條在 `HEAD` 上覆核，不只看提交訊息） | 判定 |
|---|---|---|---|
| **D-01** | `S0-06` 的 DoD 要「`crystal_active.cast()` 吃同一道 gate」，但 `crystal_active.gd` 在 Sprint-1 不存在 | ① **文檔**：`04-epics-stories.md:38`（主理人改）已寫「`skill_runtime.cast()` 吃 gate；`crystal_active.cast()`（**S4-02，尚不存在**）留具名鉤子共用同一道 gate」；驗收欄改「…（`C` 的實打歸 `S4-11`，Sprint-1 僅驗 `modal_lock_layer()` 預接 `shop_panel`）」。② **代碼**：`skill_runtime.gd:191-193 is_modal_locked()` ＋ `main.gd:72` 注入 `Callable(_panels, "modal_lock_active")`；`main_panels.gd:57 modal_lock_layer() -> String`、`:86-88 modal_lock_active()`。③ **探針**：`probe_modal_gate` **24/0**（斷 `modal_lock_layer()`，不引用未存在符號；原 22 條，`e0d9330` 為關 `C-1` 加 2 條）。④ **無硬引用**：`grep -r crystal_active scripts/` 無 `cast()` 呼叫 | **✅ 閉合** |
| **D-02** | `S0-03` 的 DoD 要「`run_gold`／`cd_left`／`run_boost` 全走 `_reset_run_state()`」，但 `cd_left`／`run_boost` 不存在 | ① **代碼**：`main_campaign.gd:47 func _reset_run_state()`，`:77-78` 兩條**具名註釋呼叫點** `## TODO(S4-02): crystal_active.reset_run_state() ← M7`／`## TODO(S5-04): 全塔 run_boost 清空 ← M9`；`:83 begin_run()`／`:103 on_theme_chosen()` 只呼它。② **探針**：`probe_reset_run_state` **32/0**（225 行，含「全檔只有 1 處 `host.state = host.State.PREP`」「`reset_run` 先於 `apply_equipment`」「7 條弄髒後歸零」「4 條 `on_theme_chosen` 歸零」「M7／M9 鉤子是**註釋**且代碼不含 `crystal_active`／`run_boost`」）。③ **提交**：`51af9c1` | **✅ 閉合** |
| **D-03** | 我在 `04-ux-spec.md` v1.0 §1.5 誤植 `KEY_EQUAL`（`=`），`S0-06` 照抄 → 白名單 7 鍵 | ① **代碼**：`main_input.gd:43-47` 是**顯式 6 鍵放行**（`key != KEY_1`…`KEY_4`、`KEY_SPACE`、`KEY_ESCAPE`），註釋自帶「`=` 屬 L3、與 L4 不可能同場，v1.0 列進來是誤植（設計評審 D-03）」。② **反例鎖**：`05-sprint-01-qa.md:356` `TC-06-05`「卡片開啟時按 `KEY_EQUAL` → 無反應」＋ grep 斷白名單無 `KEY_EQUAL`。③ **文檔四處全改**：`04-ux-spec.md` §1.5（v1.1 更正註）／§8.6、`04-epics-stories.md:38`、`03-architecture-review.md:292`、`adr/ADR-006:311` —— 我全庫 grep `KEY_EQUAL`／`空格／=` **零規格級殘留**（僅 §1.5 與 §8.6 的「更正說明」文字本身提到 `=`） | **✅ 閉合** |

### 6.3 `AC-UX-04`／`AC-UX-06` 前半：設計復簽（對應 `05-sprint-01-qa.md` §3.4／§4 門控 3.4）

| 條 | 證據（quality-lead 獨立復跑；錨點 **`HEAD=3862b0f`**，`05-sprint-01-qa.md` §10.6／§10.7） | 我的復簽 |
|---|---|---|
| **`AC-UX-04`**（L4 期間 `Q/E/R/F/G/V/1–7/C`／左右鍵皆無效、`Esc` 仍可暫停） | `acceptance_probe` **34/0/2**（原文 4 行）：`[PROBE][PASS] 清單4-L4卡片開著I無效 ｜ inventory._panel.visible=false`／`清單4-L4卡片開著K無效 ｜ talent_panel.visible=false layer=cards`／`清單4-L4層名為cards ｜ modal_lock_layer()=cards`／`清單4-按1選卡收起面板 ｜ cards.visible=false`；`probe_modal_gate` **24/0**（`e0d9330` 新增 2 條，原文）：`[GATE PASS] 卡片開著時 Esc 仍可暫停（time_scale 1→0），再按一次恢復 0→1（白名單放行，C-1）`／`[GATE PASS] 卡片開著時 空格不開波（state 仍 PREP=0、cards 仍 visible，C-1）`；`04fa1ed` 把 README 22→24；源碼 `main_input.gd:43-47` 為**顯式 6 鍵放行**而非黑名單漏網。<br>**界線講清楚**：`=`（`KEY_EQUAL`）那一條**沒有探針專條**，證據是**讀碼**（`main_input.gd` 已無 `KEY_EQUAL`、ux-spec v1.1 已刪 `=`）＋ QA 的 `TC-06-05` 讀碼結論 —— **不算「逐鍵實打」**，本復簽也不把它寫成實打 | **PASS（無留白）**。原 `C-1`（白名單 6 鍵裡 `Esc`／`空格` 兩鍵無自動化斷言）**已由 `e0d9330` 關閉、复跑 24/0**；「下次有人改這條 `if` 會把 `Esc`／空格一起封掉而無紅」的風險點現已被兩條紅線鎖住（`probe_modal_gate.gd:96-114`），**設計側 close** |
| **`AC-UX-06` 前半**（`is_pointer_over_ui() == true` 時點按鈕不同時揮刀） | `probe_hud_pointer` **15/0**：注入鉤子 `hud.set_pointer_override(pos, enabled)` ＋ `parse_input_event` 真送左鍵；**含對照組**（`[HUD-PTR PASS] 指標在 HUD 上按左鍵 → 不進近戰分支（_attack_cd 仍 0）` ／ `對照組：指標離開 HUD 後按左鍵 → 近戰打出去（_attack_cd > 0）`）；`hero.gd:237-239` 守衛已落地；`face_snapshot +3/−0` | **PASS**。**按鈕本體（四態文字／點按鈕不揮刀）仍屬 `S4-11`，本期不簽**，屆時重簽整條 `AC-UX-06` |

> 註：上表引的探針輸出原文，其欄位分隔的 `|` 在此**改寫成全角 `｜`**（免得把 Markdown 表格撐破），字句本身未改；要對原始輸出請看 `05-sprint-01-qa.md` §10.6／§10.7 或 `tools/probes/probe_modal_gate.gd:96-114`。

### 6.4 `05-sprint-01-plan.md` §2 狀態表逐列對帳（對 `git log`，不只看表）

| 順序 | Story | 表內 hash | `git log` 覆核 | 對帳 |
|---:|---|---|---|---|
| 1 | `S0-07` | `0fd82bc` | `feat(probes): 公开面快照 face_snapshot.txt（S0-07）` | ✅ |
| 2 | `S0-08` | `8ff0d03` | `feat(probes): probe_hero_anim 48 表…` | ✅ |
| 3 | `S0-09` | `21bca2a` | `feat(probes): probe_enemy_sheets 45 张…` | ✅ |
| 4 | `S0-10` | `73cd0b7` | `feat(probes): probe_talent_panel…` | ✅ |
| 5 | `S0-11` | `56c75a9` | `feat(probes): probe_perf 600 帧基线…` | ✅ |
| 6 | `S0-12` | `998d95f` | `feat(probes): probe_draw G-1 判定…` | ✅ 表內已加註「此提交誤刪 `scripts/sprite_stack.gd`，已由 `fc27ebc` 恢復，D-07」 |
| 7 | `S0-13` | `b86452e` | `feat(probes): 50-seed 覆盖度探针…` | ✅ |
| 8 | `S0-06` | `194e60b` | `feat(gate): 模态锁唯一判定点化 + L4 全封输入…` | ✅ |
| 9 | `S0-04` | `f54a7d2` | `fix(hero): E-9 死亡动画只播可播帧数…` | ✅ |
| 10 | `S0-05` | `8caabe1` | `fix(fx): E-10 闪光收敛到 Fx.flash_node…` | ✅（註：本表前一版寫 `972f02d`，歷史被重寫過；`8caabe1` 為現行 hash） |
| 11 | `S0-03` | `51af9c1` | `refactor(campaign): 新局重置抽成 _reset_run_state()（S0-03）` | ✅ **主理人已改**（原表寫「⏳ 進行中」，現為 `✅ 51af9c1（probe_reset_run_state 32/0）`） |
| 12 | `S0-14` | `6a82e63` | `fix(hud): is_pointer_over_ui 守卫近战点击（S0-14）` | ✅ |
| — | `S0-01`／`S0-02` | Phase 4 | 表內標「— ✅ Phase 4」 | ✅ |

**原提的三格「要補」——主理人已全部改完（2026-12-24 收尾，我複讀表格確認）**：
1. **表頭**已改「12 支，**12/12 已完成**」。
2. **「本期追加」行**已補 `5d0d627`（probes README）／`ac32ea9`／`a5c28dc`（邊界外批次）／`fc27ebc`；`51af9c1` 已進第 11 列。`07230f9` 亦在列。
3. **`S0-12` 行**已加 D-07 註；**`S0-05` 行**已是 `8caabe1`（順帶記一句：本表前一版寫的 `972f02d` 是被重寫掉的舊 hash，對帳以現行 `git log` 為準）。
4. 仍未寫的一條（**不阻斷、僅建議**）：本文 §2 只寫「12 支 Story ＋ 2 美術卡」，而 `05-sprint-01-qa.md` 的探針是 **13 支**（`probe_flash`／`probe_reset_run_state`／`probe_hud_pointer` 是隨 `S0-05`／`S0-03`／`S0-14` 一起進來的，不算新 Story）—— 建議在 §2 加半句，免得日後有人問「12 支卻有 13 支探針」。

### 6.5 邊界外批次與工作區（門控 5「工作區乾淨」對不上帳的部分，逐項列明）

| 項 | 歸屬 | 我的處理 |
|---|---|---|
| `ac32ea9`（`art(ui): Sprint-1 P0 元素图标 14 档与 Boss 血条改色`） | **§5 的並行美術 P0 卡**（A-1／A-2），不屬 12 支工程 Story；已另行登記提交 | **已核准**（§2 末段：R-8 兩層 14 檔、`#9A78B8` 為圖形色不作正文色）；不重複評 |
| `a5c28dc`（`art(forest): pixel-grove 補充道具 15 件（CC0 1.0）接入 + 授权登记与可重建管线`） | **邊界外批次**：`assets/terrain/objects/*`、`tools/pixel_grove_props/`、`assets/_source/pixel_grove_iso/`、`assets/_standby/pixel_grove_hi_bit/`、`design/reference/pixel_grove_props/`、`scripts/forest_battlefield.gd`、`data/forest/asset_specs.json`、`data/forest/forest_map.json` | **不評**（不屬 12 支 Story；主理人已確認由 art-director 補登記、單獨提交）。它**沒有碰**任何設計紅線（＝不涉定價、元素、幣種、永久屬性） |
| 7 個**未跟蹤**的 `tools/*.gd.uid`（`aim_probe`／`desktop_input_probe`／`desktop_visual_probe`／`difficulty_curve_probe`／`full_campaign_probe`／`pace_probe`／`profiler_probe`） | 非 Sprint-1 產出（既有舊探針的 `.uid`） | **請工程決定入不入庫**；不入就寫進 `.gitignore`，不然門控 5「工作區乾淨」永遠差 7 個檔 |
| `tools/probes/forest_seed_coverage.json`（曾 dirty） | `S0-13` 探針輸出（`generated_at` 被復跑刷新） | **已還原／已清**（收尾時 `git status` 不再列它）；日後復跑仍請 `git checkout --` 還原，或把 `generated_at` 排除在比對外 |
| 8 份未提交的 `docs/` 修改（`02-art-bible-v2.md`／`03-accessibility-spec.md`／`03-architecture-review.md`／`04-epics-stories.md`／`04-ux-spec.md`／`05-sprint-01-design-review.md`／`05-sprint-01-plan.md`／`adr/ADR-006`） | 文檔側收尾（本審、`S7-10`／`S7-11`／`S2-07` 三張新卡、D-03 四處 7 鍵清理、`AC-UX` 歸屬、v1.2／v2.3 現況注） | 由主理人統一 commit（我不提交）；**不含任何 `scripts/`／`data/`／`assets/` 改動**。`05-sprint-01-qa.md` 已由 quality-lead 提交（`ceb4651`／`3862b0f`） |

### 6.6 收尾實跑（我引用 `05-sprint-01-qa.md` §10.6／§10.7，非我自己跑的數字）

13 支探針的**終值**見 `05-sprint-01-qa.md` **§10.6／§10.7**，錨點 **`HEAD=3862b0f`**（quality-lead 17:46:50–17:47:43 獨占串行復跑，跑前 `tasklist | grep -i godot` 無輸出）→ **13/13 綠、斷言 194 條**（原 192，多出的 2 條即 `e0d9330` 為關 `C-1` 所加）：`probe_boot 35/0`、`probe_forest_seed 5/0`、`probe_face_snapshot 2/0`、`probe_hero_anim 16/0`、`probe_enemy_sheets 10/0`、`probe_talent_panel 12/0`、`probe_perf 6/0`、`probe_draw 3/0`（`DRAW_CALLED · HELPER_OK`）、`probe_forest_seed_coverage 7/0`、`probe_modal_gate 24/0`、`probe_flash 29/0`、`probe_reset_run_state 32/0`、`probe_hud_pointer 15/0`。**引數字時以 §10.6／§10.7 為準**——§10.5 是 v1.2 那一批（`HEAD=5d0d627`、192 條、`probe_modal_gate` 22）的舊記錄，已被取代。**我覆核的事實**：上述 13 支檔案都在 `tools/probes/`、`tools/probes/README.md` 已入庫（`04fa1ed` 後 gate 為 24 條）、`8caabe1`／`6a82e63`／`51af9c1`／`5d0d627`／`07230f9`／`e0d9330`／`04fa1ed` 均能在 `git log` 解析到對應提交。**我沒有重跑任何探針**（設計評審不代替 QA）。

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
| 字體檔（G-8／`I-05` 現況） | **裁定 ②**：不啟用像素 UI 文字、把降級寫明白（`S7-11`，Sprint-2 執行；① 不做） | `04-epics-stories.md` `S7-11`／`S7-10` 注 ①④；`02-art-bible-v2.md` v2.3 §5.1／§5.2 G-8；`03-accessibility-spec.md` v1.2 §4 `I-05` 現況注 |
