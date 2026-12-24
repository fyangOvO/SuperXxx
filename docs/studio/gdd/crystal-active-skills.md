# GDD · 水晶主動技能（M7）

- 版本：1.0（2026-12-24 定稿）　·　優先級：**P0，進 Phase 3 前必補**
- 權威上游：`docs/studio/01-design-baseline.md` §4.1 S12／§6.1、`docs/studio/01a-design-decisions.md` §一 U4／§1.2、`docs/studio/02-art-bible-v2.md` §6.1／§6.7
- 現況：`crystal.gd::play_active(grant)` **只有視覺**；`ThemeCombat.grant_fx_id()` 已映射部分 grant；無 5 技能選單、無冷卻、無實際結算。
- 可訪問性級別：**Standard（依 `docs/studio/02-art-bible-v2.md` §6.1）**

---

## 一、目標與範圍

### 1.1 目標

把「水晶」從被動受擊目標升級為**玩家每波可做一次的即時決策點**，補足 `dev-plan.md` §四 R3「塔全自動化導致操作單薄」的缺口，同時不改動支柱 P1「雙壓同屏」與 P3「決策在配置與波間、操作在走位與集怪」。

### 1.2 範圍（做／不做）

| 做 | 不做 |
|---|---|
| 5 條水晶主動技能，**純冷卻、無第二貨幣** | 不新增「能量／充能／水晶法力」等資源維度 |
| **U4 裁定：波間預選單槽快捷鍵**，戰中單鍵觸發 | 不做戰中彈出 5 選單（舊 `dev-plan.md` M7 句【已廢止】） |
| 5 技能各自獨立冷卻 + 全局互斥鎖（同幀最多 1 個主動、同時最多 1 個持續型效果） | 不做多技能連攜／元素反應矩陣 |
| 複用 `data/talents/crystal.json` 既有的 5 條技能線與精通 grant | 不新增第 6 種技能，不重命名既有 5 技能 |
| `crystal.gd::play_active()` 由「只播特效」轉「特效＋實際結算」 | 不改動水晶 HP／碎裂／修復圈既有狀態機 |

### 1.3 設計支柱對應

- **P1 雙壓同屏**：5 技能分屬「保線」「脫困」「輸出」「召喚」「自身強化」，玩家必須取捨，不能同時全開。
- **P3 決策分層**：決策發生在波間預選與釋放時機；操作仍只有走位＋左右鍵＋1 個主動鍵。
- **P4 慢起手**：技能是「 tactical 調節」而非「火力補償」，不得為 48 波抬高基礎傷害。

---

## 二、玩家體驗與可觀測選擇

### 2.1 玩家體驗目標

- 1–3 波內玩家看懂「水晶有 1 個快捷技能、冷卻條可見、按了會發生什麼」。
- R2W06 清場後巨角鹿王突襲、R2W12／R3W11 等承壓波次，玩家面臨「現在放晶壁保線，還是留給下一波」的實質取捨。
- 手感上不中斷割草：從按鍵到效果完成不開任何模態面板。

### 2.2 可觀測選擇清單

| 選擇點 | 觀測方式 | 合格標準 |
|---|---|---|
| 波間預選（5 選 1 裝填） | 日誌 `active_skill_equipped{skill_id, wave}` | 48 波內 5 技能皆被至少選用 1 次（分佈不集中於單一技能 > 60%） |
| 戰中釋放時機 | 日誌 `active_skill_cast{skill_id, wave, crystal_hp_pct, enemy_count, cd_left}` | 每波 ≥1 次有效釋放；48 波累計 ≥8 次；「水晶 HP < 50% 時放保線技」與「密集波放控場／爆發」兩類時機皆出現 |
| 保留冷卻的克制 | 同一波內技能就緒但未釋放的比例 | 存在 > 15% 的「就緒但保留」波次（證明不是冷卻一到就無腦按） |

### 2.3 UX／可訪問性約束（Standard）

- 所有 5 技能在 HUD 以「**顏色＋形狀／圖標＋文字＋剩餘冷卻秒數**」三重編碼（依 `02-art-bible-v2.md` §6.3／§6.7）；不得僅靠冰藍／暖棕紅色塊區分。
- 冷卻條與就緒提示在「最小」特效檔下仍完整可見（§6.4「預警不可被遮擋」延伸）。
- 釋放回饋不得使用純紅全屏閃；採「局部色階-gradient＋方向指示＋音效」，並受設定頁「閃光／閃爍開關」「螢幕震動 0–100%」「特效強度 3 檔」控制（§6.4）。
- 按鍵可重映射（含滑鼠鍵），與 `02-art-bible-v2.md` §6.6 一致。

---

## 三、數據與公式（標單位）

### 3.1 五技能權威表（直接取自 `data/talents/crystal.json`）

| # | `skill_id` | 名稱 | 星盤精通 grant | 效果（1 級／精通） | 定位 | 基礎冷卻 `CD_base`（秒） | 效果持續 `D`（秒） | 互斥類別 |
|---:|---|---|---|---|---|---:|---:|---|
| 1 | `skill_shock` | 震盪波 | `skill_shock_mastery` | 8 m 內 300 傷害／12 m + 擊退 | 爆發（非保線） | 30 | 瞬發 | 瞬發 |
| 2 | `skill_frost` | 冰封領域 | `skill_frost_mastery` | 全場定身 1.5 s／2.5 s + 受傷 +20% | 控場（非傷害） | 45 | 1.5／2.5 | 持續型 |
| 3 | `skill_wall` | 晶壁 | `skill_wall_mastery` | 水晶 400 護盾 5 s／護盾期間反彈 20% 傷害 | 保線（非控場） | 40 | 5 | 持續型 |
| 4 | `skill_guard` | 召喚守衛 | `skill_guard_mastery` | 2 名臨時守衛 15 s／3 名 + 更強 | 召喚（非增益） | 50 | 15 | 持續型 |
| 5 | `skill_frenzy` | 英雄狂熱 | `skill_frenzy_mastery` | 8 s 攻速 +50%、吸血 15%／12 s + 傷害 +30% | 自身強化（非保線） | 35 | 8／12 | 持續型 |

> 「單技不得三合一」核對：5 技能任一皆不同時具備「高傷＋控場＋保線」三項；震盪波僅傷害（精通加擊退）、冰封僅控場（精通易傷）、晶壁僅護盾（精通反彈）、守衛僅召喚、狂熱僅自身增益。

### 3.2 冷卻公式

```text
CD_eff = CD_base × clamp( 1.0 + ΣCD_reduce , 0.50 , 1.00 )        [單位：秒]
ΣCD_reduce = Balance.total_pct("cooldown") + (-0.20 若 Meta.has_feature("skill_cooldown") 否則 0)
```

- `Balance.total_pct("cooldown")`：`Balance.gd` 裝備詞條 `cooldown` 存為**負值**（例如 +10% 冷卻縮減 → `-0.10`），由 `Balance.apply_equipment()` 寫入；天賦 `cooldown_pct` 亦為負值。
- `skill_cooldown`（冷卻共鳴，-20%）為水晶星盤 grant，可與裝備疊加但總縮減**硬下限 50%**（`clamp` 下限 0.50），避免冷卻趨零。
- 最短有效冷卻：震盪波 `30 × 0.50 = 15.0 s`；最長：召喚守衛 `50 × 1.00 = 50.0 s`。
- 冷卻在**波間結算時繼續倒數**（不重置），避免「每波開局全員就緒」造成爆發責任消失；**新的一局（`begin_run()`）重置全部冷卻為 0**。

### 3.3 效果結算公式

| 技能 | 公式（標單位） |
|---|---|
| 震盪波 | `dmg = 300 × (1 + Balance.total_pct("element_damage"))` [傷害點]；作用半徑 `R = 8.0 m`（精通 `12.0 m`）；精通擊退 `knockback(1.6, crystal.world_pos)` [world 單位]，沿用 `crystal.gd::SHATTER_KNOCKBACK` 同量級 |
| 冰封領域 | 非首領敵 `stun = 1.5 s`（精通 `2.5 s`）；**首領（`Enemy.BOSS=8`）免疫定身，改為減速 50% 且持續時間減半**，避免無腦定住首領；精通受傷 `+20%` 以 `Balance.run_bonus` 的臨時 `damage_taken` 或等效狀態實現， Skills 結束即清除 |
| 晶壁 | `crystal.shield += 400` [護盾點]，上限 `min(crystal.shield, crystal.max_hp × 0.5)`；`D = 5.0 s` 到期移除剩餘護盾；精通反彈 `dmg × 0.20` 回歸來源敵人 |
| 召喚守衛 | 生成 `N = 2`（精通 `3`）名臨時守衛，位置取 `forest_map` 的兵營位／水晶外圈可用格；生命／攻擊 = 劍士基礎 × `1.0`（精通 `1.25`）；`D = 15.0 s` 到期消失，**不計入兵營容量、不消耗補員**，且與既有 `guard_soldier.gd` 共用 AI |
| 英雄狂熱 | `hero_fire_rate × 1.50` 但受 `Balance.HERO_FIRE_RATE_MAX = 3.0` 硬上限約束；吸血 `15%`（按造成傷害）；精通追加 `hero_damage × 1.30`；`D = 8.0 s`（精通 `12.0 s`） |

### 3.4 解鎖與預選槽（與既有天賦資料的對齊裁定）

- **5 技能全部自 M7 上線起可用**（純冷卻，無額外解鎖門檻），這是對舊 M7「5 技能純冷卻」的忠實落地。
- `data/talents/crystal.json` 既有的 `skill_slot_1`（grant `skill_slot_2`）、`skill_slot_2`（grant `skill_slot_3`）、`econ_skill_slot`（grant `skill_slot_extra`）**重釋義為「波間預選方案數」**，不作為 5 技能的解鎖門檻：
  `方案數 = 1 + (1 若 skill_slot_2) + (1 若 skill_slot_3) + (1 若 skill_slot_extra)`，上限 4。
- 每個方案 = 「5 選 1 裝填的 `skill_id` + 其冷卻狀態」，**方案間共享同一份冷卻字典**（不能靠切方案規避冷卻）；切換方案僅在波間，戰中只武裝 1 個方案到單一快捷鍵。
- 觸發手勢（依 §4.4 R-2）：**`C` 鍵（可重映射）＋ HUD 上一個可點擊的「水晶技能」按鈕**雙觸發，兩者共用同一支 `_try_cast_active()` 入口與冷卻狀態；`cast_from_click()` 保留為**接口不綁滑鼠手勢**（`main_input.handle()` 只吃鍵盤、左右鍵皆綁英雄攻擊，不新增點擊戰場的管線）。不再支援「點水晶」手勢。
- 鍵位、HUD 按鈕位置／尺寸／冷卻環／禁用態／三重編碼一律由 **`docs/studio/04-ux-spec.md` §3（重映射表）與 §4（HUD 變更）** 定稿；本表只鎖定「`C` 默認鍵 + HUD 按鈕雙觸發」與「不綁滑鼠點戰場」兩條約束。

### 3.5 常數歸屬

所有新增常數（`ACTIVE_SKILL_BASE_CD`、`ACTIVE_SKILL_GCD`、`ACTIVE_SKILL_SHIELD_CAP_PCT`）集中於 `Balance` 或 `data/skills/crystal_active.json`；**不得在 `crystal.gd` 內散落硬編碼**（`dev-plan.md` §五）。

---

## 四、狀態機與交互流程

> **裁定 R-1／R-2 已落定（§4.4）**，本節表述為唯一口徑；面板優先序的完整狀態機圖以 `docs/studio/04-ux-spec.md` §5 為準，本節只保留與水晶技能相關的分支。

### 4.1 水晶主動技能狀態機

```text
[WAVE_CLEARED → PREP 波間]（裁定 R-1：強制模態最多 1 個／波，商店為可選面板）
   ├─ 1) 升級三選一卡（cards.show_cards，每波固定，強制）
   │      └─ _on_card_picked：
   │           ├─ 若 upgrade 卡 → 播技能覺醒 → 直接回 PREP
   │           └─ 否則 55% 機率 → 2) 事件（event_panel，強制，本波不再開第二個強制模態）
   ├─ 2') 事件（非必經分支：只有 55% 命中時才走到；選完即回 PREP，絕不接續開第二個模態）
   ├─ 3) 商店（**玩家主動開啟的可選面板**：PREP 狀態按 `B` 或點 HUD「商店」按鈕；
   │        不排隊、不強制、**不與事件搶模態位**（兩者先後可分、同時不可）；未開即略過，不影響開波）
   └─ 4) 水晶技能預選（PREP 內的輕量控件，非模態；可跳過，沿用上次武裝）
          └─ 按空白鍵開波 → [BATTLE]

[BATTLE]
   ├─ 每幀：對所有 5 個 cd_left 做 cd_left = max(0, cd_left - delta)
   ├─ 輸入 `C` 或點 HUD 技能按鈕（撤回「點水晶」手勢，見 §4.4 R-2）：
   │    ├─ 若武裝技能 cd_left > 0 → 播「就緒倒數」提示（不扣任何資源、不開模態）
   │    ├─ 若 gcd_left > 0 或已有持續型效果在場 → 拒絕並提示「互斥鎖」
   │    └─ 否則：
   │         1) 設 cd_left[skill_id] = CD_eff
   │         2) 設 gcd_left = 0.80 s，設 active_effect = skill_id（若為持續型）
   │         3) call crystal.play_active(grant) → 特效 ＋ 實際結算
   │         4) 寫日誌 active_skill_cast
   └─ 若為冰封／晶壁／守衛／狂熱：D 到期 → 清除狀態與暫時加成

[RUN_CLEARED / SUMMARY]
   ├─ 冷卻繼續倒數（跨波保留）
   └─ 若進入下一局 begin_run() → 全部 cd_left = 0、active_effect = null
```

### 4.2 互斥鎖規則

1. **全局 GCD** `GCD = 0.80 s` [秒]：任意兩次主動釋放間隔 ≥ 0.80 s，防止單幀連放。
2. **同時生效上限**：`冰封領域`、`晶壁`、`召喚守衛`、`英雄狂熱` 四個持續型效果**同時最多 1 個在場**；震盪波為瞬發，不受此限但仍受 GCD 約束。
3. **冷卻獨立**：5 技能 `cd_left` 各自計時，不因切換預選方案而重置或共享縮短。

### 4.3 與現有流程的接線點

| 既有函式／訊號 | 接線動作 |
|---|---|
| `main.gd::_on_wave_cleared()` | 波間依 §4.1／§4.4 R-1 排程：卡片（強制）→ 55% 事件（強制，最多 1 個強制模態）→ PREP 可選商店（`B`／HUD）→ 輕量預選控件 |
| `main.gd::_on_card_picked()` | 保留既有 `if waves.current_wave > 0 and _rng.randf() < 0.55: show_event; return`；**不改為串接商店**（R-1） |
| `main_campaign.gd::begin_run()` | 重置 `cd_left` 全部為 0、`active_effect = null`、`gcd_left = 0` |
| `crystal.gd::play_active(grant)` | 保留特效播放，新增「依 `grant` 分派結算函式」；未註冊 grant 時仍可播預設 `crystal_active` 但不結算（向前相容） |
| `crystal.gd::_break_down()` | 水晶碎裂時**中斷**持續型效果（晶壁護盾歸零、冰封解除、狂熱解除），守衛是否留存見 §五 E-4 |

### 4.4 與工程對齊的兩項裁定（2026-12-24，R-1／R-2）

**R-1 模態排程（修正本 GDD v1.0 §四 自相矛盾的排序寫法）**：
- 波間**強制模態最多 1 個**：升級三選一卡恆開；`_on_card_picked` 內 55% 命中即開事件並 `return`，**本波不再開第二個強制模態**。
- **商店不進入這條強制隊列**：它是 PREP 狀態下的**玩家主動開啟可選面板**（InputMap action **`panel_shop`**，預設 `B`；或點 HUD「商店」按鈕），事件後、選卡後、或未觸發事件時皆可開；**不與事件搶模態位（先後可分、同時不可）、不排隊、不強制、可隨時 `Esc` 關閉**。
- 水晶技能預選為 PREP 內**輕量控件（非模態）**，可跳過。
- 因此本 GDD 與 `economy-shop.md` 的「同波單模態」口徑統一為：**「同波最多 1 個強制模態；商店為可選覆蓋層」**，兩份文件不再衝突。

**R-2 觸發手勢（回應工程實測 `main_input.handle()` 只吃鍵盤、左右鍵皆綁攻擊）**：
- **撤回「點水晶」手勢**（`dev-plan.md` M7 舊語義「點水晶 → 技能選單」自 U4 起已不作戰中選單用途）；M7 觸發改為 **`C` 鍵（可重映射，InputMap action **`crystal_active`**）＋ HUD 上一個可點擊的技能按鈕**（Control 吃掉滑鼠事件，不落到戰場，避免與左右鍵攻擊衝突；⚠ 需 `hero.gd:237` 加 `is_pointer_over_ui()` 守衛，見 `04-ux-spec.md` §8.5 U-1）。
- 不在 `main_input.gd` 新增滑鼠點擊戰場的管線；HUD 按鈕與 `C` 鍵走同一支 `_try_cast_active()` 入口，共用 §4.2 互斥鎖。
- 可訪問性：按鈕與 `C` 鍵皆可重映射（`02-art-bible-v2.md` §6.6），按鈕帶三重編碼（圖標＋文字＋冷卻秒數）。

---

## 五、邊緣情況（≥3 類，共 6 類）

| 類 | 情境 | 裁定 |
|---|---|---|
| **E-1 並發／重入** | 同幀雙觸發（`C` 鍵與 HUD 技能按鈕同幀按下）、或 GCD 內連按 | `gcd_left` 與 `active_effect` 在同一次 `_process` 內原子判定；第二次輸入直接忽略，不排隊、不扣冷卻 |
| **E-2 邊界值** | `CD_eff` 被天賦＋裝備壓到下限；`crystal.shield` 已有開局護盾（`core_shield_1/2`、`econ_shield`） | 冷卻 `clamp(..., 0.50, 1.00)`；晶壁為**加法** `shield += 400` 但總上限 `crystal.max_hp × 0.5`，且不覆蓋 `max_shield` 既定開局護盾邏輯 |
| **E-3 面板排程衝突** | 清波後同時觸發升級三選一卡（`main.gd:262` 55% 機率）、事件與商店 | 依 §4.4 R-1：**同波最多 1 個強制模態**（卡片恆開；55% 事件命中即 `return`）；商店是 PREP **可選覆蓋層**（`B`／HUD，不排隊不強制）；預選為輕量控件可跳過（沿用上次武裝），不強制玩家每次選。完整模態優先序狀態機見 `docs/studio/04-ux-spec.md` §5 |
| **E-4 水晶碎裂／死亡** | 晶壁作用中水晶碎裂、或英雄死亡時狂熱／守衛仍在場 | 水晶 `_break_down()` 立即清 `shield` 與所有持續型效果；英雄死亡時狂熱立即中止；臨時守衛隨水晶碎裂一併清除，避免死局殘留單位 |
| **E-5 缺檔／映射缺失** | `ThemeCombat.grant_fx_id()` 未註冊 `skill_guard`／`skill_frenzy`、或 VFX 缺檔 | 特效回退 `unit_<theme_id>_crystal_active` 或 `Fx.impact()` 簡易回饋；**結算照常執行**，特效缺失不得造成技能失效（與 `theme-combat-framework.md` §一「未註冊回空字串，呼叫端保留舊行為」一致） |
| **E-6 存檔／主題切換** | 玩家在波間開星盤改點 `skill_cooldown`、或 `on_theme_chosen()` 切換主題 | 星盤改點即時重算 `CD_eff`（不回溯已啟動冷卻）；`begin_run()`／`on_theme_chosen()` 重置冷卻與武裝槽；C21 後 10 主題共用同一套 5 技能，不因主題不同而消失 |

---

## 六、依賴與接口邊界

| 方向 | 對象 | 介面／約束 |
|---|---|---|
| 前置 | `scripts/crystal.gd`、`scripts/balance.gd`、`scripts/meta.gd` | 水晶 HP／護盾／碎裂；`Balance.total_pct("cooldown")`；`Meta.has_feature("skill_cooldown")` 與 10 個技能／精通 grant |
| 前置 | `data/talents/crystal.json` | 5 技能線與精通 grant 已存在，勿另立 ID；`skill_slot_1/2`、`econ_skill_slot` 按 §3.4 重釋義 |
| 並行 | `scripts/theme_combat.gd`、`data/themes_combat.json` | 需補 `skill_guard*`／`skill_frenzy*` 的 `grant_fx_id()` 映射（缺省回 `crystal_active`）；10 個統一 `theme_id` 對齊見 `theme-pack-contract.md` §五 |
| 下游 | `scripts/main.gd`、`scripts/main_campaign.gd`、`scripts/hud.gd`、`scripts/main_input.gd` | 預選 UI 排程、開局重置、冷卻 HUD 三重編碼；輸入走 **`C` 鍵 + HUD 可點擊技能按鈕**（§4.4 R-2）；InputMap action 名與默認鍵見 `04-ux-spec.md` §3 |
| UX | `docs/studio/04-ux-spec.md` §3／§4／§5 | 重映射表、HUD 技能按鈕（位置／尺寸／冷卻環／禁用態／三重編碼）、模態優先序；本 GDD 不重複定義 UI 幾何 |
| 美術／UX | `02-art-bible-v2.md` §6.1／§6.3／§6.4／§6.7 | 三重編碼、無純紅閃、受設定頁開關控制；**本 GDD 不訂美術規格** |
| 不碰 | `assets/`、`scripts/`、`export_presets.cfg`、`project.godot` | 本輪只交付設計規格，落地由 engineering-lead 排程 |

---

## 七、平衡與驗證指標

### 7.1 設計理論紅線防護

- **主導策略**：單技不得三合一（§3.1）；首領免疫冰封定身；冷卻下限 50%；持續型互斥；5 技能冷卻各自獨立但 GCD 0.80 s。
- **經濟失衡**：純冷卻、無第二貨幣，不與 `run_gold`／精華／天賦點交互。
- **認知過載**：戰中不開模態、單鍵、冷卻數字常駐；預選可跳過。
- **支柱漂移**：不以 M7 補足 48 波火力（`active` 基線已 82% 通關）；M7 定位為保線／時機決策。

### 7.2 驗證指標口徑

| 指標 | 定義 | 目標 |
|---|---|---|
| 勝率 | `active` 無保底、N≥20 種子，報告 95% CI（禁單次抽樣宣稱） | 通關率不因 M7 飆升；`passive` 仍**不得** 48 波通關（P1 雙壓紅線） |
| 承傷 | 終局水晶 HP%、單波最大掉點、水晶首次歸零波次 | `active` 終局水晶 HP 中位數 **60–90%**（基線 82%）；不推至接近 100% |
| 耗時 | 單次技能交互（含 UI）≤ 1.5 s；48 波全流程增加 ≤ 3 分鐘 | 不因波間預選 UI 拖慢節奏 |
| 可觀測選擇 | §2.2 三條日誌命題 | 5 技能使用分布無單一 > 60%；每波 ≥1 次有效釋放；48 波累計 ≥8 次；保留冷卻波次 > 15% |
| 可訪問性 | `02-art-bible-v2.md` §6.7 相關項 | 5 技能三重編碼截圖 5/5；最小特效檔下冷卻可見；震動 0% 與閃光關下無違規 |

---

## 八、驗收清單

- [ ] **A1 五技能實際結算**：`crystal.play_active(grant)` 對 5 個 grant 逐一觸發，水晶 HP／護盾、敵人 HP／控制、守軍單位數、英雄攻速／吸血皆產生可量測變化（不再只是特效）。
- [ ] **A2 純冷卻與公式**：`CD_eff` 在有／無 `skill_cooldown`、有／無裝備 `cooldown` 詞條下與 §3.2 公式一致；下限 0.50 生效；跨波倒數、新局重置。
- [ ] **A3 U4 交互**：波間可預選 1 項、戰中單鍵觸發，全程不彈 5 選單；`C` 鍵與 HUD 技能按鈕雙觸發皆可用且皆受重映射（`04-ux-spec.md` §3 的 `crystal_active` action）；不再有「點水晶」手勢。
- [ ] **A4 互斥鎖**：GCD 0.80 s、同幀雙觸發不重複結算、持續型同時最多 1 個；首領免疫冰封定身（改減速 50%）。
- [ ] **A5 邊緣情況**：§五 E-1–E-6 全數通過，特別是水晶碎裂清持續效果、VFX 缺檔仍結算、面板優先序不疊開。
- [ ] **A6 平衡＋可訪問性**：N≥20 種子 `active` 水晶 HP 中位數 60–90%、`passive` 不通關；5 技能三重編碼與設定頁開關聯動通過 `02-art-bible-v2.md` §6.7 驗收。
- [ ] **A7 資料一致性**：`data/talents/crystal.json` 5 技能／精通 grant 未改名；`skill_slot_*` 重釋義已寫入星盤說明文案；`dev-plan.md` M7 舊「5 選單」句已標【已廢止】。
