# GDD · 十界 ThemePack 契約與每主題一英雄資料介面（S14）

- 版本：1.0（2026-12-24 定稿）　·　優先級：**P0，進 Phase 3 前必補**
- 權威上游：`docs/studio/01-design-baseline.md` §1.1／§3.4.1／§4.1 S03／S14／§4.3 B4／§6.4、`docs/studio/01a-design-decisions.md` §一 U1／§1.1 C21、`docs/studio/02-art-bible-v2.md` §1.8／§2.1.2／§2.1.3
- 現況：`data/themes/index.json` 僅 `modern_forest` 一項 `enabled=true`；`ThemeCatalog` 已接；`ThemeCombat`／`SceneAmbient` 預置 **7 個平行主題 ID**（C21 已作廢）；`ThemePack.hero_roster` **不存在**（實測 `scripts/` 與 `data/` grep 無命中）；10 名英雄共用 `assets/sprites/hero_<action>_<DIR>.png` 會互相覆蓋。
- 可訪問性級別：**Standard（依 `docs/studio/02-art-bible-v2.md` §6.1）**

---

## 一、目標與範圍

### 1.1 目標

把用戶 **L0「每主題一英雄」** 與 **C21 作廢裁定** 落成唯一可執行的資料契約：10 個界各有 1 名可玩英雄、1 份战役資料、1 套主題池，共用同一份 `main.gd`／`hero.gd`／`meta.gd`／`balance.gd` 與存檔格式；**不為每個主題複製一份戰鬥程式**（`theme-roadmap.md` §19–23 共用底座原則）。

### 1.2 範圍（做／不做）

| 做 | 不做 |
|---|---|
| 統一 10 個 `theme_id` 與 `hero_id`、入庫檔名 | 不承認 C21 作廢的 7 個平行主題 ID 與 7 個英雄 slug |
| `ThemePack` 欄位契約（含 `hero_roster`）、八項入場門檻 | 不讓「英雄素材已入庫」直接等於「主題可玩」 |
| `data/themes/index.json` 向前相容遷移、VFX 相容層對齊 | 不重寫既有戰鬥腳本、不改 `project.godot` 或 `export_presets.cfg` |
| 帳號共用成長 vs 主題池隔離的規則 | 不做跨主題同名英雄同場、不做一主題多名可玩英雄 |

### 1.3 設計支柱對應

- **P2 一界一英雄一母題**：`hero_roster` 是「一主題最多 1 名可玩英雄」在程式層的硬約束；防止 H1 48 表覆蓋 H0。
- **P1 雙壓同屏**：每主題仍須提供完整 8 敵 + 1 首領 + 波次，不得只換英雄不換防線壓力。
- **U1 晶核接力**：切換主題時保留帳號進度（等級／雙星盤／通用裝備），英雄身份隨界接棒；`hero_roster` 只決定外觀與身份，不改數值。

---

## 二、玩家體驗與可觀測選擇

### 2.1 玩家體驗目標

- 玩家在主題選擇 UI 看見 10 個已解鎖／未解鎖界的顯示名、英雄名與剪影（未啟用者不可選，不顯示「尚未推出」的誤導按鈕；依 `02-art-bible-v2.md` §6.7 三重編碼，不以颜色單獨表示解鎖狀態）。
- 選定主題後，英雄外觀、武器、水晶／兵營、敵群、技能／裝備池、天候氛圍一致切換；**水晶 HP、塔數、雙星盤節點與通用裝備不會被重置**。
- 解鎖新界時，玩家感知到「接棒一位新守印者」而非「同一人換衣服」：序幕／首領台詞與英雄身份隨界變化。

### 2.2 可觀測選擇清單

| 選擇點 | 觀測方式 | 合格標準 |
|---|---|---|
| 主題／英雄切換 | 日誌 `theme_chosen{theme_id, hero_id}`、`hero_atlas{path}` | `hero_atlas` 路徑與 §三 `hero_id` 表逐字一致；切換 H0↔H1 不互相覆蓋 |
| 池隔離 | 日誌 `drop_pool{theme_id, pool_type, item_id}` | 主題限定技能／裝備／事件只出現在所屬 `theme_id`；通用裝備可跨主題 |
| 帳號進度保留 | `Meta` 精華／天賦點／裝備欄在切主題前後比對 | 切換後各項完全不變；`Balance.reset_run()` 只清局內加成 |
| 入場門檻 | `ThemeCatalog.available_theme_ids()` 與八項檢查表 | 未齊八項的主題 `enabled=false`，不出現在可選列表 |

---

## 三、數據與公式（標單位）

### 3.1 十界 `theme_id` ↔ `hero_id` ↔ 入庫檔名（唯一權威）

> 與 `01-design-baseline.md` §3.4.1、`02-art-bible-v2.md` §2.1.2 完全一致；**凍結後不再重命名**（含 `xuanhuan` 拼音 ID）。

| # | `theme_id` | `hero_id` | 入庫檔名（逐字模板） | 現況 |
|---:|---|---|---|---|
| H0 | `modern_forest` | `h0_forest_monkey` | `hero_h0_forest_monkey_<action>_<DIR>.png` | 已入庫；現役 `hero_<action>_<DIR>.png` 為 **H0 相容別名** |
| H1 | `modern_street` | `h1_street_block_patrol` | `hero_h1_street_block_patrol_<action>_<DIR>.png` | concept PASS，8 向待生成 |
| H2 | `modern_corp` | `h2_corp_data_reaper` | `hero_h2_corp_data_reaper_<action>_<DIR>.png` | 待辦 |
| H3 | `ancient` | `h3_ancient_halberdier` | `hero_h3_ancient_halberdier_<action>_<DIR>.png` | 待辦 |
| H4 | `xuanhuan` | `h4_xuanhuan_sect_disciple` | `hero_h4_xuanhuan_sect_disciple_<action>_<DIR>.png` | 待辦 |
| H5 | `magic` | `h5_magic_arcane_magus` | `hero_h5_magic_arcane_magus_<action>_<DIR>.png` | 待辦 |
| H6 | `tech` | `h6_tech_mech_tech` | `hero_h6_tech_mech_tech_<action>_<DIR>.png` | 待辦 |
| H7 | `demon` | `h7_demon_abyss_warlock` | `hero_h7_demon_abyss_warlock_<action>_<DIR>.png` | 待辦 |
| H8 | `divine` | `h8_divine_celestial_paladin` | `hero_h8_divine_celestial_paladin_<action>_<DIR>.png` | 待辦 |
| H9 | `chaos` | `h9_chaos_rift_chimera` | `hero_h9_chaos_rift_chimera_<action>_<DIR>.png` | 待辦 |

- `<action>` ∈ `{walk, idle, attack, attack_wave, hurt, dead}`（6 動作），`<DIR>` ∈ `{S, SE, E, NE, N, NW, W, SW}`（8 向）→ **48 張／英雄**；每張 4096×576、8 幀 @512×576、腳底基線 y=518（`02-art-bible-v2.md` §2.1.1）。
- **命名空間提醒**：`ancient` 亦為 `data/forest/forest_buildings.json` 的 `category: "ancient"`（建築分類），與 `theme_id` 不衝突，文件與日誌須標明語境。
- **硬規則（阻塞 H1 入庫）**：在 `scripts/hero.gd` 增加 `hero_roster[theme_id] → hero_id` 之前，**H1 的 48 表禁止進入 `assets/sprites/`**；`assets/sprites/hero_<action>_<DIR>.png` 保留為 H0 相容別名，不再寫入新內容（`02-art-bible-v2.md` §2.1.3）。

### 3.2 `ThemePack` 欄位契約（Resource／JSON 對等）

| 欄位 | 型別 | 必填 | 用途與約束 |
|---|---|---|---|
| `theme_id` | String | 是 | 必須屬於 §3.1 的 10 個 ID；全專案唯一 |
| `version` | String | 是 | 內容版號（如 `1.0`），與 `data/themes/index.json` 同步 |
| `display_name` | String | 是 | 主題選擇 UI 顯示名 |
| `unlock_id` | String | 是 | 解鎖條件 ID；H0 為 `default_unlock`，其餘依战役進度 |
| `hero_roster` | Dictionary | 是 | **單鍵映射** `{ "<theme_id>": "<hero_id>" }`；一 `theme_id` 恰對應 1 個 `hero_id`，禁止陣列／多英雄 |
| `palette` | Dictionary | 是 | 色票輔助色；只替換主題焦點，不改全域色票與光向 |
| `background`, `music`, `crystal_scene`, `barracks_scene` | String（路徑） | 是 | 場景與水晶／兵營外觀入口 |
| `map_ids` | Array[String] | 是 | 地圖 ID 清單（首版 1 張） |
| `campaign_path` | String | 是 | `res://data/themes/<theme_id>/campaign.json`，與 `ThemeCatalog` 對齊 |
| `enemy_ids`, `boss_ids` | Array[String] | 是 | 8 種敵人 + 1 首領，ID 逐字對齊 `ENEMY_KIND_BY_ID` |
| `wave_data` | Dictionary | 是 | `campaign.json` 解析結果（`run_names`／`act_names`／`waves_per_act`／`run_hp_multipliers`／`boss_ambush`／`runs`） |
| `skill_pool`, `equipment_pool`, `event_pool`, `tower_modules` | Array / Dictionary | 是 | 主題限定池；每項帶 `theme_id` 與穩定 `id` |
| `vfx_palette`, `asset_manifest` | Dictionary / String | 是 | 特效色盤与素材授權／來源清單 |
| `seed` | int | 否 | 波次／掉落隨機源，預設取 `theme_id` 雜湊以可重播 |

> 所有定義含穩定 `id`、所屬 `theme_id`、平衡參數、素材路徑與解鎖條件；**程式處理規則，Resource／表格提供內容**（`theme-roadmap.md` §47–59）。

> **對齊（主理人 2026-12-24 §3.1 裁定，`06-sprint-02-plan.md`）**：`hero_roster` 的**單一事實源是 `data/themes/index.json` 的頂層 `"hero_roster"`**（10 對 `theme_id → hero_id` 一次寫齊，見 §4.1）。本表的 `ThemePack.hero_roster` 仍是**主題包欄位契約**——欄位名、必填、以及「一 `theme_id` 恰對 1 個 `hero_id`、禁止陣列／多英雄」的形狀**不變**，只是**值一律以頂層表為準**（主題包內的同名鏡像不得與頂層表不一致）。讀取入口為 `ThemeCatalog.hero_roster()`（返回副本，防外部改寫）與 `ThemeCatalog.hero_id_for(theme_id)`（**未知主題回落 `h0_forest_monkey`**，見 §3.3）。

### 3.3 `hero_roster` 解析公式

```text
hero_id   = ThemeCatalog.hero_id_for(theme_id)                 [字串]
            ＝ index.json 頂層 "hero_roster".get(theme_id, "h0_forest_monkey")
               （單一事實源；10 個 theme_id 皆有值，未知 theme_id 回落 h0_forest_monkey）
atlas_path = "res://assets/sprites/hero_%s_%s_%s.png" % [hero_id, action, DIR]
             （上限：1 個 hero_id／theme_id）
fallback   = hero_id 指向的檔案不存在 → "res://assets/sprites/hero_%s_%s.png" % [action, DIR]
             （僅 H0 相容別名；H1–H9 缺表時回退 H0 並記警告，不得靜默覆蓋 H0 檔案）
             （`hero_id == ""` 分支自 `S1-01` 起不再出現：未知主題已由 `hero_id_for()` 回落 `h0_forest_monkey`）
```

- **解析入口（`S1-01` 落地，`4087580`）**：`ThemeCatalog.hero_roster() -> Dictionary`（**合併後**的有效表：JSON 優先、缺鍵回落內建 `DEFAULT_HERO_ROSTER`；返回**副本**，防外部改寫）／`ThemeCatalog.hero_id_for(theme_id: String) -> String`（JSON → 內建表 → **未知回落 `h0_forest_monkey`**）。舊讀法 `ThemePack.hero_roster.get(theme_id, "")` 保留相容，但**不再是事實源**；JSON 與內建表逐鍵不一致時 `push_error` 並**以 JSON 為準**。
- **與 ADR-002 D-11 的口徑變更**：原約定「`hero_id_for()` 查不到 → `""`，由呼叫端走 fallback」自 Sprint-2／`S1-01` 起改為「**由 roster 統一回落 `h0_forest_monkey`**」（`HERO_ROSTER_FALLBACK`），不再回空字串（`adr/ADR-002` D-11 對齊注）。
- 帳號共用公式（不因英雄切換而變）：
  `最終值 = (Balance.BASE + Meta.bonus_flat × 1.1 + equipment_flat) × (1 + Meta.bonus_pct × 1.1 + Balance.run_bonus + equipment_pct)`，移速／攻速另受 `HERO_SPEED_MAX=5.2`／`HERO_FIRE_RATE_MAX=3.0` 硬上限（`scripts/balance.gd::60–73`）。
- 池隔離規則：`通用裝備 usable_theme_ids = "all"`；`主題限定裝備 usable_theme_ids = [theme_id]`，只加入所屬主題掉落／商店池；技能／事件／塔模組同理不跨池。

### 3.4 八項入場門檻（`enabled=true` 前必須全齊）

| # | 門檻 | 查核方式 |
|---:|---|---|
| G1 | `campaign.json` 完整（4 局 × 12 波或經验收的短戰役 + `boss_ambush`） | `WaveManager.reload_campaign()` 零錯誤 |
| G2 | 8 種敵人 + 1 首領資料、抗性與 5 態動作 | `ENEMY_KIND_BY_ID` 核對 + 敵人表存在 |
| G3 | ≥3 個主題技能／卡片 + 精通／冷卻映射 | `ThemePack.skill_pool` 非空且 ID 唯一 |
| G4 | 6–8 件限定裝備基底（含 `usable_theme_ids`） | `Equipment.roll()` 主題池抽樣命中率 100% |
| G5 | 水晶與兵營外觀、地圖與氛圍槽 | `crystal_scene`／`barracks_scene`／`SceneAmbient.build()` 缺檔不崩 |
| G6 | 水晶主動 `grant_fx_id` 映射對齊 10 主題（VFX 相容層） | `ThemeCombat.fx_id(theme_id, slot)` 全 11 槽註冊或明確回退 |
| G7 | 主題事件池（與通用 8 則事件不衝突） | `event_pool` 載入正常 |
| G8 | H 英雄 48 張入庫表 + `hero_roster` 映射生效 + QA 通過 | `hero_atlas` 指向 `hero_<hero_id>_*` 且 48/48 存在 |

> **裁定**：任一門檻未齊，`data/themes/index.json` 該主題 `enabled=false`，不得出現在 `ThemeCatalog.available_theme_ids()`；**英雄素材先行入庫不解除 G1–G7**（`theme-hero-asset-plan.md` §六、`theme-roadmap.md` §78）。

---

## 四、狀態機與交互流程

```text
[冷啟動 / ThemeCatalog._ready()]
   └─ 讀 data/themes/index.json（向後相容：只認 id / display_name / campaign_path / enabled，
        忽略新欄位 theme_pack_path / hero_roster / unlock_id）
        └─ default_theme_id = modern_forest，且必須 enabled=true

[主題選擇（main_campaign.gd::on_theme_chosen）]
   ├─ 若 first_wave_started → 拒絕（既有規則）
   ├─ ThemeCatalog.select_theme(theme_id) → 校驗八項門檻 G1–G8（新增）
   ├─ 載入 ThemePack → hero_roster 解析 hero_id → hero.gd 更新 _atlas_path()
   ├─ ThemeCombat.set_current(theme_id) + SceneAmbient.build(theme_id)
   ├─ waves.reload_campaign(ThemePack.campaign_path)
   ├─ Balance.reset_run(); Balance.apply_equipment(hero.loadout)（帳號裝備保留）
   └─ 寫日誌 theme_chosen / hero_atlas

[波次／掉落／結算]
   ├─ 卡牌、裝備、事件、塔模組皆從 ThemePack 對應池抽取（帶 seed 可重現）
   ├─ 精華／天賦點／裝備寫入 Meta（save_version=2，跨主題保留）
   └─ run_gold 不寫入 Meta（見 economy-shop.md）
```

### 4.1 `data/themes/index.json` 遷移

現行（2026-12-24）：

```json
{
  "default_theme_id": "modern_forest",
  "themes": [
    { "id": "modern_forest", "display_name": "現代世界 · 森林",
      "campaign_path": "res://data/themes/modern_forest/campaign.json",
      "enabled": true }
  ]
}
```

目標（向後相容擴充，既有 `ThemeCatalog._load_catalog()` **無需改解析即可讀**）：

```json
{
  "format_version": 2,
  "default_theme_id": "modern_forest",
  "hero_roster": {
    "modern_forest": "h0_forest_monkey",
    "modern_street": "h1_street_block_patrol",
    "modern_corp": "h2_corp_data_reaper",
    "ancient": "h3_ancient_halberdier",
    "xuanhuan": "h4_xuanhuan_sect_disciple",
    "magic": "h5_magic_arcane_magus",
    "tech": "h6_tech_mech_tech",
    "demon": "h7_demon_abyss_warlock",
    "divine": "h8_divine_celestial_paladin",
    "chaos": "h9_chaos_rift_chimera"
  },
  "themes": [
    { "id": "modern_forest", "display_name": "現代世界 · 森林",
      "campaign_path": "res://data/themes/modern_forest/campaign.json",
      "theme_pack_path": "res://data/themes/modern_forest/theme_pack.json",
      "unlock_id": "default_unlock", "enabled": true }
  ]
}
```

- **`hero_roster` 放頂層，不掛在單條 `themes[]` 下**（主理人 2026-12-24 §3.1 裁定）：現況 `themes` 只有 1 項（`modern_forest`），若 roster 只掛在該條下，無法驗收「10 主題皆可解析」；頂層表是**單一事實源**，`ThemePack.hero_roster`（§3.2）是主題包欄位契約、值以頂層表為準。舊代碼不認識 `hero_roster`／`format_version` 不報錯（向前相容）。
- **已落地現況（`S1-01`，`4087580`）**：`data/themes/index.json` 已升 `format_version: 2` 並寫入上述**10 對**；`themes[0]` 仍只有 `id`／`display_name`／`campaign_path`／`enabled` —— 上例的 `theme_pack_path`／`unlock_id` 屬**後續主題**欄位，`S1-01` 未加（不影響向前相容；`themes` 仍只有 1 條，10 條待各主題齊八項門檻時逐條加入）。
- 10 個 ID 依序加入 `themes` 陣列，未齊八項者 `enabled=false`；**H0 為唯一 `default_theme_id`**。
- 存檔：`Meta` 維持 `save_version=2`；若需持久化 `selected_theme_id`，升 v2→v3（沿用 v0/v1→v2 的自動遷移、壞檔隔離回退與彙總快取機制）；舊 `CrystalTree`（145 節點）分支相容保留，不刪。

---

## 五、邊緣情況（≥3 類，共 7 類）

| 類 | 情境 | 裁定 |
|---|---|---|
| **E-1 命名衝突／覆蓋** | H1 48 表誤寫入 `assets/sprites/hero_<action>_<DIR>.png` | 硬規則禁止入庫；`hero_roster` 落地前 H1 只留 `design/heroes/modern_street/block_patrol/` 候選區；CI／`tools/audit_project.py` 檢查不得出現無 `hero_id` 的新 48 表 |
| **E-2 缺表／缺門檻** | `hero_roster` 指向的 48 表缺幀、或 theme 缺 G1–G7 | 回退 H0 相容別名並 `push_warning` + HUD 提示「主題素材未齊」；`enabled=false` 不進選擇列表；不得靜默以 H1 覆蓋 H0 |
| **E-3 C21 平行 ID 殘留** | `data/themes_combat.json`／`data/scene_ambient.json` 仍含 7 個作廢 ID，或 `ThemeCombat.set_current("modern_street")` 找不到 | `set_current()` 既有行為回退 `DEFAULT_THEME = modern_forest`（不崩）；但**不得以此理由把新主題設 `enabled=true`**；對齊完成前新主題 VFX 一律視為 G6 未過 |
| **E-4 並發／重入** | 主題選擇 UI 連點、或波次開始瞬間切主題 | `first_wave_started` 既有守衛阻擋；按鈕在切換中 disabled；`on_theme_chosen()` 具重入保護，不重複 `reload_campaign()` |
| **E-5 存檔／跨版本** | 舊 v2 存檔載入新 10 主題目錄，或 `selected_theme_id` 指向已停用 ID | 缺失選題欄位補 `modern_forest`；指向 `enabled=false` 時回退 `default_theme_id` 並提示，不觸發壞檔隔離 |
| **E-6 池污染** | 主題限定裝備／技能被另一主題掉落，或通用裝備詞條被主題重置 | `usable_theme_ids` 在 `Equipment.roll()` 與卡片抽取前過濾；`Balance.apply_equipment()` 只讀帳號 `hero.loadout`，切主題不重擲 |
| **E-7 可訪問性／標示** | 未解鎖主題在選擇 UI 以灰暗颜色單獨表示 | 依 `02-art-bible-v2.md` §6.3／§6.7 補「鎖形圖標＋『未解鎖』文字＋所需解鎖條件」，颜色 only 作輔助 |

---

## 六、依賴與接口邊界

| 方向 | 對象 | 介面／約束 |
|---|---|---|
| 前置 | `scripts/theme_catalog.gd`、`data/themes/index.json` | 向後相容讀 `id`／`display_name`／`campaign_path`／`enabled`；新增可選欄位 |
| 前置 | `scripts/hero.gd`、`scripts/meta.gd`、`scripts/balance.gd` | 新增 `hero_roster[theme_id] → hero_id`；**不複製玩法程式**，帳號數值共用 |
| 前置 | `scripts/theme_combat.gd`、`scripts/scene_ambient.gd`、`data/themes_combat.json`、`data/scene_ambient.json` | C21 作廢 7 平行主題與 7 英雄 slug；保留 11 特效槽 + 7 元素 + `grant_fx_id` 為 VFX 相容層，對齊 10 個 `theme_id` |
| 前置 | `scripts/wave_manager.gd`、`data/themes/<id>/campaign.json` | 战役資料契約沿用森林既有 schema |
| 並行 | `02-art-bible-v2.md` §2.1.2／§2.1.3／§2.3 | 10 個 `hero_id` 與 48 表命名、A3/A4 轉用守軍弓／槍兵（走 §2.3 單位契約，不進 `hero_roster`） |
| 下游 | `crystal-active-skills.md`、`economy-shop.md` | 5 水晶技能跨 10 主題共用；商店白名單跨主題共用，主題限定池隔離 |
| 不碰 | `assets/`、`scripts/`、`export_presets.cfg`、`project.godot`、美術類 `design/*.md` | 本輪只交付設計規格 |

---

## 七、平衡與驗證指標

### 7.1 設計理論紅線防護

- **主導策略**：`hero_roster` 一對一且有八項門檻，禁止「帶著森林技能與森林裝備直通 9 界」造成單一流派碾壓。
- **經濟失衡**：帳號共用精華／天賦點，金幣局內封頂不跨界；主題限定池隔離避免掉落表稀釋。
- **認知過載**：主題選擇 UI 只顯示已啟用主題 + 未解鎖的鎖形／文字 reason；一次聚焦一個界，不鋪 10 界全部內容。
- **支柱漂移**：八項門檻把「素材先行」約束為「入庫可、啟用不可」，防止倒掛擴大。

### 7.2 驗證指標口徑

| 指標 | 定義 | 目標 |
|---|---|---|
| 命名一致性 | `hero_atlas` 日誌 × 10 主題比對 §3.1 表 | 10/10 逐字一致，0 次 H1 覆蓋 H0 |
| 門檻完整性 | `ThemeCatalog.available_theme_ids()` 對照 G1–G8 | 任一門檻未齊者 `enabled=false`，0 例誤啟用 |
| 池隔離 | `drop_pool` 日誌按 `theme_id` 分層 | 限定項跨主題命中率 0% |
| 帳號保留 | 切主題前後 `Meta` 精華／天賦點／裝備欄比對 | 差異 0 |
| 可觀測選擇 | 主題／英雄切換、開局塔模組、三選一、波間商店／事件、水晶主動 | 每項可由日誌計數；1.1 街道切片需全部 5 類可觀測 |
| 可訪問性 | `02-art-bible-v2.md` §6.7 | 主題選擇 UI 鎖狀態三重編碼、VFX 缺檔仍有文字提示 |

---

## 八、驗收清單

- [ ] **T1 十界 ID 凍結**：`modern_forest`…`chaos` 10 個 `theme_id` 與 10 個 `hero_id` 寫入契約；C21 的 7 平行 ID 與 7 英雄 slug 在 `data/themes_combat.json`／`data/scene_ambient.json`／任何文件名中 0 命中。
- [ ] **T2 `hero_roster` 落地**：`data/themes/index.json` 頂層 `hero_roster`（10 對，單一事實源）＋ `ThemeCatalog.hero_roster()`／`hero_id_for()`（**未知主題回落 `h0_forest_monkey`**）；`scripts/hero.gd` 以 `hero_id` 拼 `hero_<hero_id>_<action>_<DIR>.png`，缺省回落 H0 別名；H1 48 表在落地前未進 `assets/sprites/`。
- [ ] **T3 八項門檻**：`enabled=true` 前 G1–G8 逐項通過；H1 街道切片為第一個驗收對象，英雄 8 向未生成時不得啟用。
- [ ] **T4 遷移與回退**：`index.json` 升 `format_version=2` 後舊 `ThemeCatalog` 仍可讀；v2 存檔載入不觸發壞檔隔離；`selected_theme_id` 失效時回退 `modern_forest`。
- [ ] **T5 池隔離與帳號保留**：限定裝備／技能／事件跨主題命中率 0%；切換主題前後 `Meta` 精華／天賦點／裝備欄差異 0。
- [ ] **T6 VFX 相容層對齊**：11 特效槽、7 元素攻擊、`grant_fx_id` 保留並以 10 個 `theme_id` 重新索引；`ThemeCombat.set_current()` 未知 ID 回退 `modern_forest` 不崩。
- [ ] **T7 可訪問性**：主題選擇 UI 鎖狀態「鎖形圖標＋『未解鎖』文字＋解鎖條件」三重編碼，符合 `02-art-bible-v2.md` §6.1／§6.7。
