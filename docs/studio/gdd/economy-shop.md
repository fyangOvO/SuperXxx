# GDD · 金幣、商店與波間事件經濟（M9）

- 版本：1.0（2026-12-24 定稿）　·　優先級：**P0，進 Phase 3 前必補**
- 權威上游：`docs/studio/01-design-baseline.md` §4.1 S10–S11／§6.2、`docs/studio/01a-design-decisions.md` §一 U6／§五 2、`docs/studio/02-art-bible-v2.md` §6.1／§6.7
- 現況：`main.gd:177` **已產金**（`run_gold += xp_reward × 0.5 × gold_mult`）、HUD 已顯示、星盤 `start_gold`／`gold_drop`／`shop_discount`／`shop_stock` grants 已存在；**無商店 UI、無消費出口、無定價表**。`scripts/events.gd` 實測 **8 則**波間事件（非 `dev-plan.md` §157 所寫 6 則）。
- 可訪問性級別：**Standard（依 `docs/studio/02-art-bible-v2.md` §6.1）**

---

## 一、目標與範圍

### 1.1 目標

把已經存在但「只進不出」的 `run_gold` 轉為**波間確定性消費**，與既有 8 則事件的「風險性取捨」互補，讓玩家每 1–2 波有一次「修水晶 vs 補輸出」的可觀測選擇，同時不破壞雙壓同屏（P1）與局外／局內經濟隔離。

### 1.2 範圍（做／不做）

| 做 | 不做 |
|---|---|
| 金幣**僅供局內（每 12 波一局）消費**，局末／戰役末歸零 | 不跨局攜帶、不兌換精華、不寫入 `Meta` 存檔 |
| 波間商店（4 商品位，`shop_stock` +1），**禁售永久屬性** | 不做常駐商店、不做戰中商店、不做即時購買 |
| 沿用既有「擊殺折算入帳」，不新增金幣實體掉落物 | 不改拾取管線（保住 120 敵 p95 14.87 ms 效能基線） |
| 商品白名單 6 類；定價跟隨 `campaign.json` `run_hp_multipliers` | 不引入拍賣、合成、裝備出售變現、金幣賭博 |
| 8 則事件維持「不花金幣、以水晶 HP／屬性換收益」 | 不把 `merchant` 事件改成第二個商店 |

### 1.3 設計支柱對應

- **P1 雙壓同屏**：商品同時覆蓋「保線（修水晶／補員）」與「輸出（塔強化／重鑄／消耗卡）」，迫使玩家按當下水晶 HP 取捨。
- **P3 決策分層**：確定性消費（商店）與風險性取捨（事件）皆在波間，不搶英雄走位操作。
- **P4 慢起手**：商店只能買「本局有效」的節奏調節，不能買永久數值跳過雙通道成長。

---

## 二、玩家體驗與可觀測選擇

### 2.1 玩家體驗目標

- 1–3 波內玩家看懂「金幣從哪來、只能在波間花、買了只影響本局」。
- R1W06、R2W06（首領突襲）、R2W12（實測最重單波）等節點，玩家會為「水晶只剩 40%：先修，還是先補塔輸出拼過這波」猶豫。
- 事件的代價感與商店的確定性形成互補：事件是「用血量／未來換當下」，商店是「用已賺的金幣換當下」。

### 2.2 可觀測選擇清單

| 選擇點 | 觀測方式 | 合格標準 |
|---|---|---|
| 商店開閉與購買 | 日誌 `shop_offer{seed, wave, items}`、`shop_buy{item_id, price, gold_after, crystal_hp_pct}` | 每局（12 波）≥6 次商店決策（含「不買」也算 1 次）；48 波 ≥24 次 |
| 保線 vs 輸出分配 | 按 `crystal_hp_pct < 50%` 分層統計購買類別 | 低水晶 HP 時「修復／補員」購買佔比 ≥ 55%；高水晶 HP 時「輸出／重鑄／消耗」佔比 ≥ 55%（兩類皆 > 20%，避免一邊倒主導策略） |
| 事件 vs 商店 | 波間事件接受率與商店購買率 | 兩者皆有使用，事件接受率 30–85%（非 0% 或 100%） |
| 折扣與擴充感知 | `shop_discount_1/2`、`shop_stock` 點亮前後單次購買件數 | 點亮 `shop_stock` 後平均單次購買件數上升；折扣生效後實際扣款與定價表一致 |

### 2.3 UX／可訪問性約束（Standard）

- 商品卡以「**圖標＋名稱＋效果文字＋數字價格＋可負擔狀態**」呈現，稀有度／類別不得只靠顏色（`02-art-bible-v2.md` §6.3／§6.7 三重編碼）。
- 價格與餘額用等寬高對比 `#E4ECEF` 數字；商品描述可換行可滾動，**不得用省略號截斷關鍵數值**（§6.5）。
- **商店不是模態，是 PREP 狀態下由玩家主動開啟的可選覆蓋層**（`panel_shop`／`B` 鍵／HUD「商店」按鈕）：**同波最多 1 個「強制模態」**（卡片恆開、55% 事件取代其後空位，事件一旦出現本波不再開第二個）；商店**不進這條隊列、不自動彈出、不排隊**，隨時可按 `Esc` 關閉並跳過（不強制消費）。口徑與 `crystal-active-skills.md` §4.4 R-1 ／ `04-ux-spec.md` §5.1 同文。

---

## 三、數據與公式（標單位）

### 3.1 金幣產出（既有，不改公式）

```text
run_gold += round( xp_reward × 0.5 × gold_mult )               [單位：金幣]
gold_mult = 1.0 + Meta.bonus_pct("gold_drop")
              + (0.20 若 Meta.has_feature("gold_drop_1") 否則 0)
              + (0.35 若 Meta.has_feature("gold_drop_2") 否則 0)
```

- 依據：`scripts/main.gd::177` 與 `_gold_multiplier()`；`Meta.bonus_pct("gold_drop")` 彙總 `gold_drop_pct`（英雄星盤 `pass_loot_1/2/3` 各 +0.10）。
- `gold_mult` 最大值 `1 + 0.30 + 0.20 + 0.35 = 1.85`；最小值 `1.00`。
- 開局金幣（`main_campaign.gd::start_gold()`）：`Balance.value("start_gold")` 基礎 `0` + `start_gold_1` `30` + `start_gold_2` `60` [金幣]。
- **重置點**：`main_campaign.gd::begin_run()` 每局（12 波）設 `run_gold = start_gold()`，即**每局歸零重算**，48 波結束亦不帶出。

### 3.2 逐波金幣預算（由 `design/difficulty-curve.json` 實測曲線推導）

以 `gold_mult = 1.00`（無天賦加成）計，單波收入 `= 0.5 × xp_total`：

| 局 | 單波收入範圍（金幣） | W03 累計 | W06 累計 | W09 累計 | W12 累計（整局總收入） |
|---|---:|---:|---:|---:|---:|
| R1 | 16 – 174 | 70 | 197 | 359 | **731** |
| R2 | 37 – 246 | 149 | 370 | 658 | **1,148** |
| R3 | 34 – 326 | 193 | 468 | 871 | **1,507** |
| R4 | 70 – 479 | 278 | 800 | 1,312 | **2,417** |

> 48 波基礎總產出 5,803 金幣，但**分 4 局各自重置**，故定價必須按局內 12 波預算校準，不可按 48 波總額定價。

### 3.3 定價公式

```text
price_final = round( price_base × run_factor[run] × (1 - discount) )        [單位：金幣]
run_factor  = campaign.json::run_hp_multipliers[run-1] = [1.0, 1.35, 1.7, 2.1]
discount    = max( 0.25 若 shop_discount_2 ,
                   0.15 若 shop_discount_1 , 0.0 )                          [無單位]
```

- **折扣取最大不疊加**：`shop_discount_1`（-15%）與 `shop_discount_2`（-25%）同時點亮時**只套 -25%**，不疊成 -40%，避免商店失去成本感（經濟失衡防護）。
- 定價錨點：令「1 次關鍵消費 ≈ 1–2 波金幣收入」，使 R1W03（累計 70）即能買入第一件低價品，R1W06（累計 197）可做一次完整取捨；`run_factor` 與威脅曲線同步，R4 單波收入 70–479 時物價同比上升而不通膨。

### 3.4 商品白名單（6 類，全部本局有效）

| `item_id` | 名稱 | 效果（本局有效） | `price_base`（R1，金幣） | 開局條件／限制 |
|---|---|---|---:|---|
| `shop_crystal_heal` | 晶核補淬火 | 水晶 HP `+10% max_hp`（不超上限；碎裂狀態不可用） | 60 | 常駐；每波最多買 2 次 |
| `shop_reinforce` | 守軍急補 | 立即補滿現存兵營容量（無兵營時改為「英雄回滿血」） | 55 | 常駐；每波最多買 1 次 |
| `shop_tower_boost` | 單塔增幅 | 指定 1 座箭塔本局 `damage ×1.25`、`fire_rate ×1.20`；若目標塔癱瘓則立即喚醒 | 75 | 常駐；每塔本局最多 1 次 |
| `shop_reroll` | 裝備重鑄 | 重擲 1 件已裝備裝備的詞條，品質不變、槽位不變 | 85 | 需背包至少 1 件裝備；每波最多 1 次 |
| `shop_consume_card` | 戰術補給 | 立即套用 1 張隨機 tier 0/1 卡效果（取自 `cards.gd::POOL`，不佔三選一） | 70 | 常駐；每波最多 1 次 |
| `shop_mercenary` | 援軍助陣 | 召喚 1 名援軍助陣 1 波（戰力同劍士） | 120 | **需 `Meta.has_feature("mercenary")`（`econ_mercenary`）** |

- **商品位**：固定 4 位，`shop_stock` +1（共 5 位）。每位從白名單中按可買條件篩選後以**種子 RNG** 抽取，同一波不重複；`shop_crystal_heal` 與 `shop_reinforce` 保證至少各出現 1 位（保線選項可預期，避免 RNG 把玩家逼死）。
- **禁止清單（寫死為設計紅線）**：永久屬性、塔位上限、星盤節點、精華、跨局金幣、英雄永久等級、第 8 元素、任何可直接通關的即時清場道具。

### 3.5 波間事件（既有 8 則，科研口徑對齊）

`scripts/events.gd::POOL` 實測 8 則：`shrine`、`merchant`、`supply`、`storm`、`gambler`、`rift`、`soldier`、`calm`。**維持不花金幣**，以水晶 HP／英雄屬性／裝備風險換收益；`merchant` 事件文案需與 M9 商店區隔（事件為「流浪商人不收錢、只換代價」，商店為「固定價目、只收局內金幣」），避免玩家誤以為是同一系統。文件口徑由「6 種」校正為「8 則」。

---

## 四、狀態機與交互流程

```text
[WAVE_CLEARED（main.gd::_on_wave_cleared）] ── 強制段（同波最多 1 個強制模態，R-1）
   ├─ 1) 三選一升級卡（cards.visible，恆開）
   ├─ 1b) 55% 機率抽事件（events.gd::draw，既有；命中即取代其後空位並 return）
   │      └─ 玩家選 option → _apply_effects → 返回波間
   │
   └─ PREP 自由態（以下皆為「可選、不排隊、可跳過」，玩家主動開啟）
        ├─ 2) 商店（`panel_shop`／`B` 鍵／HUD「商店」按鈕；`shop_panel.visible`）
        │      ├─ 以 current_wave + seed 生成 4（或 5）件商品與 price_final
        │      ├─ 玩家買：if run_gold >= price_final 且 未達每波次數上限 → 扣款、套用效果、該位標「已售」
        │      ├─ 可多次購買不同商品；Esc／`panel_shop` 再按／「離開商店」關閉
        │      └─ 寫日誌 shop_offer / shop_buy / shop_skip
        ├─ 3) 水晶技能預選（crystal-active-skills.md §四，輕量控件非模態，可跳過）
        └─ 空白鍵 → [NEXT_WAVE]（需 cards／event_panel／summary／shop_panel 皆不可見）

[RUN_CLEARED / on_all_cleared → begin_run]
   └─ run_gold = start_gold()，商店庫存、每波購買計數、塔增幅全部清空

[GAME_OVER / 失敗]
   └─ run_gold 丟棄，不寫入 Meta，不顯示為結算獎勵
```

- **模態互斥（＝ R-UX-1／R-1）**：**同波最多 1 個強制模態**（卡片／55% 事件，兩者互斥、不可疊）；**商店與水晶技能預選都是 PREP 的可選控件，不佔強制模態位、不排隊、不自動開啟**，玩家可整波不開。任何時刻螢幕上只有 1 個面板可見（商店與側邊面板組內互斥，與事件「先後可分、同時不可」）。商店可跳過，不阻塞開波。
- **`_on_wave_cleared()`／`_on_card_picked()` 一字不改**：商店不串進任何 `if`，`main.gd:261-263` 的既有 `return` 保留（工程側 `ADR-006` D-4 同此）。
- **塔增幅歸屬**：`shop_tower_boost` 寫入塔實例的 `run_boost` 欄位，`tower.reset()` 於新局清除，不污染開局模組配置（P3「塔模組開局鎖定」不被商店繞過）。

---

## 五、邊緣情況（≥3 類，共 6 類）

| 類 | 情境 | 裁定 |
|---|---|---|
| **E-1 邊界值／不足額** | `run_gold < price_final`，或水晶已滿 HP 仍買 `shop_crystal_heal` | 按鈕置灰並顯示「金幣不足／已滿」文字（非僅靠顏色）；禁止扣款；已滿 HP 的修復位改顯示「已滿」不消耗購買次數 |
| **E-2 狀態衝突** | 水晶碎裂（`is_broken=true`）時開商店、或買 `shop_reinforce` 時尚無兵營 | 碎裂時 `shop_crystal_heal` 從商品池排除（避免與金色修復圈機制打架）；無兵營時 `shop_reinforce` 效果降級為「英雄回滿血」並在文案明示 |
| **E-3 並發／重入** | 連點購買、Esc 與「繼續」同時、商店與事件在同一波內先後開啟 | 扣款與效果套用在同一函式內原子判定，第二次點擊在按鈕 disabled 後忽略；模態優先序見 §四；商店關閉時不殘留 tint／暫停狀態 |
| **E-4 存檔／跨局** | 玩家在商店買完後通關／失敗／切主題／重開遊戲 | `run_gold` 與塔增幅不寫入 `Meta`；`begin_run()` 與 `on_theme_chosen()` 重置；舊 v2 存檔不含商店欄位，載入時以空狀態補齊，不觸發壞檔隔離 |
| **E-5 缺檔／資料異常** | 商品白名單被主題包改壞、或 `shop_stock` 要求的第 5 位無合格商品 | 過濾後不足位數時以「晶核補淬火」補位；仍不足則該位顯示「售罄」不崩潰；折扣取 `max`，不因重複點亮產生負價格 |
| **E-6 經濟極端** | 全點 `gold_drop_1/2` + `pass_loot_1/2/3`（`gold_mult=1.85`）與 `shop_discount_2` 疊加 | 金幣充裕但商品「每波購買次數上限」仍生效，且禁售永久屬性 → 金幣無法轉化為跨局碾壓；`passive` 模式仍不得靠商店 48 波通關 |

---

## 六、依賴與接口邊界

| 方向 | 對象 | 介面／約束 |
|---|---|---|
| 前置 | `scripts/main.gd:177`、`scripts/balance.gd`、`scripts/main_campaign.gd::start_gold()/begin_run()` | 既有產金公式、`start_gold` 與每局重置；**不改動產金公式** |
| 前置 | `data/talents/crystal.json`、`data/talents/hero.json` | `gold_drop_1/2`、`start_gold_1/2`、`shop_discount_1/2`、`shop_stock`、`mercenary`、`pass_loot_1/2/3`、`gold_drop_pct` 已存在且 `implemented=true` |
| 前置 | `scripts/events.gd`、`scripts/event_panel.gd`、`scripts/cards.gd` | 8 則事件與 55% 觸發機率保持；商店為**新的可選覆蓋層（非模態）**，沿用 `ui_theme.gd` 像素 UI 與 `UiTheme` 字體分層 |
| 下游 | `scripts/hud.gd::set_gold()`、`scripts/shop_panel.gd`（待建）、`scripts/main.gd` | HUD 金幣顯示已接；新增商店面板與其開關（`panel_shop`／HUD 按鈕，只在 `State.PREP` 且非模態鎖時開） |
| 並行 | `crystal-active-skills.md` §4.4 R-1、`04-ux-spec.md` §5 | **同波最多 1 個強制模態（卡片／事件）**；商店與水晶技能預選為 PREP 可選控件，不排隊、不佔位 |
| 美術／UX | `02-art-bible-v2.md` §6.1／§6.3／§6.5／§6.7 | 三重編碼、等寬數字、底板 ≥85% 或不透明度、可換行不截斷；**本 GDD 不訂美術規格** |
| 不碰 | `assets/`、`scripts/`、`export_presets.cfg`、`project.godot` | 本輪只交付設計規格 |

---

## 七、平衡與驗證指標

### 7.1 設計理論紅線防護

- **主導策略**：禁售永久屬性；修復／補員／輸出三類價位接近但作用隨水晶 HP 改變；每波購買次數上限；折扣取最大不疊加。
- **經濟失衡**：金幣局內封頂、每局重置、不兌精華；定價隨 `run_hp_multipliers` 同步；逐波預算表（§3.2）可複算。
- **認知過載**：4（+1）商品位、固定白名單、可跳過、**同波最多 1 個強制模態**（商店為可選覆蓋層，玩家可整波不開）。
- **支柱漂移**：商店只提供「本局節奏調節」，不代償英雄主動輸出，也不讓塔自動化取走走位責任。

### 7.2 驗證指標口徑

| 指標 | 定義 | 目標 |
|---|---|---|
| 勝率 | `active`／`assisted` 兩檔、**N≥20 種子**，報告 95% CI | `active` 終局水晶 HP 中位數 60–95%；`passive` **不得** 48 波通關 |
| 承傷 | 終局水晶 HP%、單波最大掉點、水晶首次歸零波次 | R2W12 與 R2W06 仍為主要承壓點；商店不抹平陡坡 |
| 耗時 | 單次商店交互 ≤ 20 s；48 波全流程增加 ≤ 3 分鐘 | 不因波間覆蓋層拖慢節奏 |
| 可觀測選擇 | §2.2 四條日誌命題 | 每局 ≥6 次商店決策；低／高水晶 HP 兩類購買佔比皆 > 20%；事件接受率 30–85% |
| 可訪問性 | `02-art-bible-v2.md` §6.7 | 商品卡三重編碼、價格等寬、可換行不截斷、Esc 可跳過 |

---

## 八、驗收清單

- [ ] **B1 金幣既有鏈核對**：`main.gd:177` 產金與 `main_campaign.gd::begin_run()` 每局重置維持不變；`gold_mult` 在 `1.00`–`1.85` 與 §3.2 逐波預算表一致。
- [ ] **B2 定價與折扣**：`price_final` 與 §3.3 公式一致；`shop_discount_1/2` 取最大不疊加；`shop_stock` 使商品位 4→5；R1–R4 物價隨 `run_factor` 縮放。
- [ ] **B3 商品白名單**：6 類效果全部本局有效、無永久屬性；`shop_mercenary` 僅在 `mercenary` grant 下出現；每波至少 1 個保線位。
- [ ] **B4 事件接口**：`scripts/events.gd` 8 則維持不花金幣；`merchant` 文案與商店區隔；`dev-plan.md` §157／`master-plan-bible.md` §137「6 種」已標誤。
- [ ] **B5 邊緣情況**：§五 E-1–E-6 全數通過，特別是碎裂排除修復、連點不重複扣款、跨局／失敗不寫入 `Meta`。
- [ ] **B6 平衡＋可訪問性**：N≥20 種子 `active` 水晶 HP 中位數 60–95%、`passive` 不通關；低／高 HP 購買分布兩類皆 > 20%；商品卡三重編碼與文字無截斷通過 `02-art-bible-v2.md` §6.7。
