# 設計裁定定稿記錄與 Stage 1 門控核對表（01a）

- 文件編號：`STAGE1-GDD` / `docs/studio/01a-design-decisions.md`
- 建立：2026-12-24　·　角色：文策淵（Vince Coyer，創意與策劃負責人）
- 上游：`docs/studio/01-design-baseline.md`（簡稱「基線」）、`docs/studio/02-art-bible-v2.md`（簡稱「美術聖經 v2」）
- 性質：**用戶裁定正式定稿記錄**。本檔覆寫基線中所有「待用戶裁定／待填充」標記，並與三份 P0 GDD 共同構成 Stage 1 設計門控的 PASS 證據。
- 全文繁體中文；引用舊檔簡體段落時轉寫為繁體。

---

## 一、用戶裁定正式定稿（U1–U6）

> 裁定來源：主理人 2026-12-24 轉達「用戶已對 §7.3 U1–U6 全部拍板『採納推薦整包』」。以下為**不可推翻的設計定稿**，舊檔與基線中與之衝突的表述一律以本節為準。

| 編號 | 議題 | 定稿 | 覆寫基線位置 | 落地文件／動作 |
|---|---|---|---|---|
| **U1** | 九界敘事結構 | **A 晶核接力**：每界一英雄接棒，共用「晶核意志」與帳號等級／雙星盤／裝備；玩家始終是「守晶者」職位而非同一具身體 | 基線 §3.1「待用戶裁定」→ **定稿**；§2.1／§2.3-2／§3.4 接力線由建議稿升為定稿 | `theme-pack-contract.md` §一／§二；`01-design-baseline.md` §3.1／§3.4 待回改為定稿語氣 |
| **U2** | H0 動機與性格 | **A 贖罪守印者**：第一代守印者戰猴之王，森林晶核崩解之夜以戰魂撐住裂隙、記憶碎裂、赤瞳染蝕；動機為找回名字與同伴、合上當年沒守住的裂口；口頭禪「棍子還在，晶核就不准碎。」 | 基線 §3.2「工作版本／待用戶拍板」→ **定稿**；§3.3 原建議「上一代晶核破碎的愧疚」承接有效但載體改為 H0 | `01-design-baseline.md` §3.2 定稿；`data/ui/dialogue.json` 序幕與 `boss_intro`（巨角鹿王＝舊日搭檔）按此重寫 |
| **U3** | 艾琳角色 | **1 晶核傳聲／引路 NPC**：非可玩角色，序幕可與 H0 對話，肖像槽禁用 `"portrait": "hero"`，改 `crystal` 或專屬 NPC 槽 | 基線 §3.3「待用戶裁定」→ **定稿**；基線 C22 衝突解除路径確定 | `data/ui/dialogue.json` 重寫要點（基線 §3.7）；文案不得稱艾琳為「主角」 |
| **U4** | M7 水晶主動交互 | **A 波間預選單槽快捷鍵**：波間從已解鎖技能中預選 1 項裝填，戰中單鍵觸發，不彈 5 選單、不中斷割草；5 技能純冷卻 | 基線 §6.1「交互形態待用戶拍板」→ **定稿**；`dev-plan.md` M7「點水晶 → 5 選單」舊句【已廢止】 | `docs/studio/gdd/crystal-active-skills.md` 全文 |
| **U5** | 8.0 混亂界結局 | **A 晶核重鑄**：九晶核合一，主要由 H9 多相守晶者以自身為代價補上第零道裂口；呼應 H0 贖罪弧 | 基線 §3.6「結局走向三選一，不擅自定稿」→ **定稿**，B 守印者輪替／C 代價性平衡【作廢】 | `01-design-baseline.md` §3.6 定稿；`design/gdd/systems/narrative-canon.md`（P0-5）後續承接 |
| **U6** | M5 弓／槍兵範圍 | **是，納入 P0**，與 M7／M9 並列；A3/A4 退役候選（藤弓遊俠／苔甲守衛）轉用為守軍弓手／槍兵與森林精英敵人外觀，不占「一主題一英雄」名額 | 基線 §2.6 P0 第 ⑥ 項、§6.3、§7.3 U6 → **定稿** | `design/gdd/systems/barracks-units.md`（P0-4）；美術聖經 v2 §1.8 已對齊 |

### 1.1 連帶定稿：C21 作廢裁定與十界 ID

用戶已正式下達 **C21 作廢裁定**：`design/theme-combat-framework.md` §2 的第二套 7 平行主題（`ember_candle`／`void_cult`／`sunfire_host`／`frost_ice`／`blood_moon`／`venom_forest`）與 7 英雄 slug（`hero_swordswoman`／`hero_ember_knight`／`hero_void_mage`／`hero_sunfire_priest`／`hero_frost_hunter`／`hero_blood_warrior`／`hero_venom_ranger`）**全數作廢**；僅保留 11 特效槽、7 元素攻擊與 `ThemeCombat.grant_fx_id()` 映射作為 VFX 相容層，並以下列 10 個統一 `theme_id` 為對齊目標：

`modern_forest` / `modern_street` / `modern_corp` / `ancient` / `xuanhuan` / `magic` / `tech` / `demon` / `divine` / `chaos`

> 完整 `theme_id` ↔ `hero_id` ↔ 入庫檔名對照表見基線 §3.4.1 與 `docs/studio/gdd/theme-pack-contract.md` §二；美術聖經 v2 §1.8／§2.1.2 已同步。 用戶已授權回改舊檔加【已廢止／歷史快照】橫幅（本輪已執行，見 §三）。

### 1.2 一項設計口徑修正（M7 技能名）

基線 §6.1 曾提案 5 個新技能名（晶震／冰封護壁／脈衝過載／聖輝修復／裂隙風暴）。核對 `data/talents/crystal.json` 後發現**水晶星盤已內建 5 條完整技能線與精通節點**，為避免與既有資料／grant／VFX 映射分裂，本輪定稿**改採星盤既有 5 技能**：`skill_shock` 震盪波、`skill_frost` 冰封領域、`skill_wall` 晶壁、`skill_guard` 召喚守衛、`skill_frenzy` 英雄狂熱。基線 §6.1 提案名【作廢】，以 `docs/studio/gdd/crystal-active-skills.md` 為唯一權威。

---

## 二、基線 §1.2 衝突清單與 §1.3 同步清單關閉狀態

### 2.1 §1.2 二十三項衝突（C01–C23）

| 編號 | 裁決狀態 | 關閉依據 |
|---|---|---|
| C01–C07（`master-plan-bible.md`） | **設計裁定已關閉**；舊檔橫幅已加，全文重寫列為後續文件同步 | 本檔 U1–U5；`01-design-baseline.md` §3.1–3.7；§三橫幅清單 |
| C08–C09（`theme-roadmap.md`） | **設計裁定已關閉**；§63–78 標【已廢止】，全文重寫列為後續 | 本檔 U1；§三橫幅；`theme-pack-contract.md` |
| C10–C13（`dev-plan.md`） | **設計裁定已關閉**；橫幅已加，§72／§157 行內標註已完成 | 本檔 U4／U6；§三橫幅；`crystal-active-skills.md`／`economy-shop.md` |
| C14（`ai-handoff.md`） | **設計裁定已關閉**；決策 1 行內標【已廢止】 | 本檔 U1；§三橫幅 |
| C15（`design/README.md`） | **設計裁定已關閉**；索引對齊列為後續（非本輪授權寫入範圍） | 本檔 §1.1；基線 §1.3 |
| C16／C19／C23（v1 立繪／造型／A3/A4） | **美術側已收口關閉** | `02-art-bible-v2.md` §1.8；本檔 U6（A3/A4 轉用守軍） |
| C17（`hero-meta.md`） | **設計裁定已關閉**；橫幅與行內標註已加 | 本檔 U1；§三橫幅 |
| C18（`equipment.md`） | **設計裁定已關閉**；橫幅與行內標註已加 | `theme-pack-contract.md` §二／§四；§三橫幅 |
| C20（`art-asset-register.md`） | **已關閉**（2026-12-24 橫幅既存） | `02-art-bible-v2.md` §1.8 |
| C21（`theme-combat-framework.md`） | **用戶裁定已關閉**；橫幅與 §2 行內標註已加 | 本檔 §1.1；`theme-pack-contract.md` §五；§三橫幅 |
| C22（`data/ui/dialogue.json`） | **設計裁定已關閉**；實際文案重寫列為 P0-5 `narrative-canon.md` 與工程實作 | 本檔 U2／U3；基線 §3.7 |
| C13 延伸（`scripts/events.gd` 8 則 vs 文件 6 則） | **設計裁定已關閉**；文件對齊已標 | `economy-shop.md` §三；§三橫幅 |

> 結論：**23/23 項冲突的設計裁定均已關閉**；剩餘為「舊檔全文重寫」與「程式／資料落地」的執行項，不再阻塞設計門控。

### 2.2 §1.3 文件同步清單狀態

| 處置類別 | 本輪狀態 | 說明 |
|---|---|---|
| 7 份設計類舊檔橫幅＋最小行內標註 | **已完成** | `master-plan-bible.md`、`theme-roadmap.md`、`dev-plan.md`、`ai-handoff.md`、`hero-meta.md`、`equipment.md`、`theme-combat-framework.md`（見 §三） |
| `design/pixellab-daily-plan.md` | **本輪刻意跳過** | 避免與 art-director 的 Task #5（L45/L47 風格錨點）同檔寫衝突；A3/A4 退役與名冊一致性由 art-director 在 `02-art-bible-v2.md` §1.8 已裁定，待其同檔處理或由主理人派工補標 |
| 美術類 4 份舊檔（`art-direction.md`、`art-asset-register.md`、`art-gen-spec-v2-hires.md`、`pixel-art-tooling.md`） | **由 art-director 持有** | `02-art-bible-v2.md` §1.7／§1.8 已收口，本輪不碰 |
| `design/README.md`、`README.md` 索引行 | **待主理人派工** | C15／C16；非本輪授權寫入範圍 |
| 舊檔「必須重寫」全文 | **設計定稿已完成，文字重寫待派工** | 所有新口徑已在本基線、本檔與三份 GDD 寫定，可作為重寫藍本 |
| `data/ui/dialogue.json` 文案 | **待 P0-5／工程落地** | U2／U3 定稿已給，詳見基線 §3.7 |

---

## 三、本輪舊文檔橫幅清單（只加頂部橫幅＋最小行內標註）

| 檔案 | 橫幅位置 | 行內最小標註 |
|---|---|---|
| `design/master-plan-bible.md` | H1 下、版本行前 | §3 標題【已廢止】、§3.1 代號列【已廢止】、§3.3【已定稿 U2】、§7 槽位 1／2／6【已定稿】 |
| `design/theme-roadmap.md` | H1 下 | §63【已廢止】 |
| `design/dev-plan.md` | H1 下（狀態校正前） | §72【已廢止】、§157「6 種」→ 標「實測 8 則」 |
| `design/ai-handoff.md` | H1 下 | §22 決策 1【已廢止】 |
| `design/hero-meta.md` | H1 下 | §一／§五首條【已廢止】 |
| `design/equipment.md` | H1 下 | L228 主線英雄句【已廢止】 |
| `design/theme-combat-framework.md` | H1 下 | §2 標題與表頭【已廢止／僅 VFX 相容層】 |
| `design/pixellab-daily-plan.md` | **跳過**（見 §2.2） | — |

---

## 四、Stage 1 設計門控自檢：**PASS**

> 判定由基線 §7.2 的 **CONCERNS** 更新為 **PASS**。理由：全部用戶裁定（U1–U6、C21）已定稿、23/23 衝突已裁決、三份 P0 八節 GDD 已產出、可訪問性 Standard 已引用、舊檔橫幅已加。下列核對表全綠即放行 Phase 3 制作。

| # | 門控條件（基線 §7.2 轉 PASS 清單） | 狀態 | 證據 |
|---:|---|---|---|
| 1 | 用戶對 U1–U6 全部拍板 | **PASS** | 本檔 §一（U1 A／U2 A／U3 1／U4 A／U5 A／U6 是） |
| 2 | C21 作廢裁定與十界 ID 統一 | **PASS** | 本檔 §1.1；基線 §3.4.1；`theme-pack-contract.md` §二／§五 |
| 3 | §1.2 二十三項衝突裁決完成 | **PASS** | 本檔 §2.1（23/23） |
| 4 | §1.3 授權範圍內舊檔橫幅完成 | **PASS** | 本檔 §三（7 份；`pixellab-daily-plan.md` 按授權迴避，已說明） |
| 5 | 三份必補 P0 GDD 八節齊全（公式標單位、每份 ≥3 類邊緣情況） | **PASS** | `gdd/crystal-active-skills.md`、`gdd/economy-shop.md`、`gdd/theme-pack-contract.md` |
| 6 | 可訪問性級別 Standard 被設計側顯式引用 | **PASS** | 基線 §2.7；三份 GDD 的「邊緣情況／驗收清單」均引用 `02-art-bible-v2.md` §6.1／§6.7 |
| 7 | H0 主角／九界首領／對話口徑定稿 | **PASS** | U2／U3／U5；基線 §3.2／§3.4／§3.7；文案實作列 P0-5 |
| 8 | 設計理論紅線（主導策略／經濟失衡／認知過載／支柱漂移）防護寫入 GDD | **PASS** | 三份 GDD 的「平衡與驗證指標」節 |

### 4.1 不阻塞 Stage 1 門控、但不得寫成「已通過」的交付邊界

| 邊界 | 所屬階段 | 口徑 |
|---|---|---|
| 真人硬體 WASD／滑鼠手感（初始 2.0 s／單發 48／移速 4.0） | Phase 3 製作／上線前 | 待用戶桌面覆核（`pace-tuning-acceptance.md` §7） |
| 多種子 N≥20 勝率統計（active／assisted 兩檔） | Phase 3 平衡驗收 | 現有均為單次或少次抽樣，不宣稱固定勝率 |
| R4W12 終局首領可擊倒性 VERIFY | Phase 3 驗收 | 目前只驗 R2W06 突襲 |
| 可見全屏 GPU 幀率、逐項授權審核（含 H0 concept G-11／B-8）、Steam 就緒 | 1.0 發布前 | 沿用既有離屏結論，不寫成通過 |
| `design/gdd/systems/ux-accessibility.md`（P0-6） | Phase 3 UX 實作前 | 基線 §2.7 已定級與流程；完整設定頁規格待補 |

---

## 五、轉交 engineering-lead 的 Phase 3 接口邊界（經主理人）

1. **M7（見 `crystal-active-skills.md`）**：在 `crystal.gd` 增加主動技能狀態機與冷卻；`play_active(grant)` 由「只播特效」轉「特效＋實際結算」；新增 `C` 鍵／點水晶雙觸發與互斥鎖；補 `skill_guard`／`skill_frenzy` 的 `ThemeCombat.grant_fx_id` 映射（缺省回 `crystal_active`）。既有 `skill_slot_1/2`、`econ_skill_slot` 重釋義為「波間預選方案數」，不作為 5 技能解鎖門檻。
2. **M9（見 `economy-shop.md`）**：沿用 `main.gd:177` 產金公式與 `main_campaign.gd::start_gold()`／`begin_run()` 每局重置，新增波間商店 UI 與定價／折扣／商品白名單；`shop_discount_1/2` 取最大不疊加；金幣不跨局、不兌精華、禁售永久屬性。
3. **S14（見 `theme-pack-contract.md`）**：`scripts/hero.gd` 增加 `hero_roster[theme_id] → hero_id`，路徑拼 `hero_<hero_id>_<action>_<DIR>.png`，缺省回落 H0 別名 `hero_<action>_<DIR>.png`；**roster 落地前 H1 48 表禁止進 `assets/sprites/`**。ThemeCatalog 以 10 個統一 `theme_id` 遷移 `data/themes/index.json`（既有解析向前相容）；`ThemeCombat`／`SceneAmbient` 的 7 平行 ID 對齊至 10 ID 前不得設 `enabled=true`。

> 三份 GDD 的「依賴與接口邊界」「驗收清單」節為工程實作與探針驗收的逐條依據。

---

## 六、Sprint-2 追加裁定（1 條：`U7`）

> 本節是 `U1`–`U6` 之後新增的裁定，**不覆寫 §一 任何一條**。來源：**主理人 2026-12-24 夜（用戶已簽「開工 Sprint-2」）**；卡面 `04-epics-stories.md` `S7-11`、計畫 `06-sprint-02-plan.md` §2 第 4 項／§3.5。

### 6.1 U7（＝`S7-11`）字體檔對齊：**不啟用像素 UI 文字、把降級寫明白**

| 欄 | 內容 |
|---|---|
| 編號 | **U7**（裁定編號；對應 Story **`S7-11`**，Sprint-2 Wave 1 第 4 項，0.25d，engineering ＋ design） |
| 議題 | `ui_theme.gd:10-11` 的 `FONT_FILES` 指 `FusionPixel-12px-proportional.ttf`／`ArkPixel-12px-proportional.ttf`，但 `assets/fonts/` **只有兩檔 Noto**；而 `tools/fetch_fonts.py:22-23` 落盤的是 **`.otf`** → 兩頭對不上，`UiTheme.font()` 全程靜默走 `FONT_FALLBACK`（NotoSansTC）。文件寫著像素字、跑的是 Noto |
| 定稿 | **選項 ②：不啟用像素 UI 文字、把降級寫明白**（像素字只保留在 `pixel_label.gd` 的**位圖圖集**路徑） |
| 否決 | **① 啟用像素字**（改抓 `.otf` 或改找 `.ttf` 發行版 ＋ 改 `FONT_FILES`）：`fs_pixel()` 會生效，但 HUD 現有 14／15／16 違反 `03-accessibility-spec.md` §4 `I-05`（**像素字只允許整數倍 12／24／36**）→ `S7-10` 的 4 處目標值須重議、全部 UI 像素字渲染改觀 → 須重錄 `probe_talent_panel` 與 `probe_face_snapshot`；**③ 分層**（`ui` 走像素字、`hud` 強制 `body`）：本波不做 |
| 修法（本卡真正要做的） | `FONT_FILES` **不再指不存在的 `.ttf`** —— 改為指向已入庫的 `NotoSansTC-Variable.ttf`，**或** 保留現表但在 `font()` 對缺檔 `push_warning` 讓缺檔可見（**二者取一由工程定，須在提交信息註明選了哪個**）；並在註釋寫「像素 UI 文字暫不啟用（上游產物為 `.otf`，啟用會與 `I-05` 衝突，見 `S7-11`／本節 U7）」 |
| 本期不做 | `tools/fetch_fonts.py` 的補丁（落盤用真實擴展名 `.otf` ＋ 結尾提示「同步 `FONT_FILES`」）——**屬選項 ① 的工具，非阻斷、可拖** |
| 不變 | ① `pixel_label.gd` 的位圖圖集（`assets/ui/pixel_font_atlas.*`／`pixel_title_atlas.*`）**不受影響**、仍渲染、仍守整數倍；② `03-accessibility-spec.md` §4 `I-05` 的「像素字 12／24／36」不變（只是目前 UI 文字沒有像素字在用） |
| 對 `S7-10` 的約束 | `S7-10` 的 4 處 HUD 字號（14／15／16 → **16**）**按 Noto 度量照走**；已量測（NotoSansTC，`Font.get_string_size`）：`_crystal_sub` 154→**176** px（容器由 `_crystal_bar` 320 決定，不擠）、「守軍 12 / 12」78→**83**、金幣 65→**69**（六位 **86** ≤ 96）、「操作說明 [F1]」82→**94**（鈕寬 168 不動、鈕高 **34 → 40**）；行高 22／23 → **24**；頂列可用 1600−48＝**1552** |
| 驗收 | `grep -n "FusionPixel" scripts/` 與 `grep -n "ArkPixel" scripts/` **只剩註釋**（`FONT_FILES` 不再指不存在的 `.ttf`，或已改 `push_warning`）；`probe_boot` **35/0**（**autoload 仍 11，禁加第 12 個 autoload 做字體**）；`probe_face_snapshot` **2/0**，重錄**只增不改**（I-22）；`S7-10` 的 4 處 HUD 字號按 Noto 預算照走 |
| 同口徑三處 | `03-accessibility-spec.md` **v1.3** §4 `I-05` 現況注（2026-12-24 對齊 `1f357fd`，`6a2fb05`）；`02-art-bible-v2.md` **v2.3** §5.1 G-8 現況欄 ＋ §5.2 G-8 關閉標準（已補「已落地 `S7-11`／`1f357fd`」）；`04-epics-stories.md` `S7-11`（三選一表保留備查）／`S7-10` 注 ①④ |
| 落地 | Sprint-2 Wave 1（`06-sprint-02-plan.md` §2 第 4 項）；**先於 `S7-10`**（`S7-10` 依賴本裁定）。**已落地 `1f357fd`（2026-12-24 夜，單檔 `scripts/ui_theme.gd`）**：工程擇 **A＋B 互補**——`FONT_FILES` 的 `hud`／`ui` 改指 `NotoSansTC-Variable.ttf`（＝`FONT_FALLBACK`／`body` 同檔）**且** `font()` 缺檔改 `push_warning("[UiTheme] 字體檔缺檔：…→ 降級 …")`；未加 autoload（仍 **11**）、未動 `fetch_fonts.py`／`pixel_label.gd`。評審：`06-sprint-02-design-review.md` §6（**PASS**） |

> 記錄日期：2026-12-24 夜（Sprint-2 開卡）。本文只記「裁定是什麼、修法底線、驗收長什麼樣」；實作細節與 hash 以 `S7-11` 的提交信息為準。
