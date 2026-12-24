# 技術架構評審記錄（03-architecture-review）

- 文件編號：`STAGE3-ARCH` / `docs/studio/03-architecture-review.md`
- 評審日期：2026-12-24　·　評審人：程基岩（engineering-lead）　·　**自評**（無第二人，故所有「通過」皆為自我審查，非獨立複核）
- 被評對象：`docs/studio/03-architecture.md`（13 章）＋ `docs/studio/adr/ADR-001` ~ `ADR-006`（6 份）
- 評審基線：`git 81d7e75` → Phase 4 預製作期間 `c0b9b6c`／`98f35d0`／`615ca72` 三條提交後，本輪再納入 **`04-ux-spec.md`（design-strategist，737 行）** 與 `04-asset-spec.md`（art-director）對讀；`03-accessibility-spec.md` 亦已落盤（見 X-9／§10）
- 版本：**v1.3**（v1.2 落用戶三項裁定：BLK-4／`Access`／路線 A；**v1.3 納入 `04-ux-spec.md`（737 行）與 `04-asset-spec.md` 對讀 → BLK-3 關閉、新增 I-33、ADR-006 修正 A-5、Story 由 67 → 70 支（見 §9.3）**）
- 引擎：Godot **4.7.2.stable.official**（`godot --headless` 實測）
- 評審方法：逐條把 ADR 的「決策 → 驗收」對回原始碼行號；凡無法在碼內找到證據的，記入「知識缺口」而**不補敘事**；凡兩份 ADR 互相依賴的，做一張交叉表強制對齊（§4）。

---

## 1. 自評結論

> **判定：CONCERNS（有條件通過）**——架構方向與 6 份 ADR 本身成立，但**在 4 個阻斷項（§8）落地前，任何依賴這些 ADR 的 Epic 都不能開工**。
> 這不是「PASS 但提醒」，是「文件可用、地基未驗」。

| 維度 | 評分 | 依據 |
|---|---|---|
| 需求可追溯（GDD → 架構 → ADR） | 通過 | 三份 GDD 的每一條介面邊界（`crystal-active-skills.md` §六、`economy-shop.md` §六、`theme-pack-contract.md` §六）都能指到一份 ADR 的某一節；反向亦然（§4.1 交叉表） |
| 現況描述忠實度 | 通過 | 關鍵行號逐條實測（§13 證據索引 20 條）；本輪新抓 3 個碼內缺陷（E-9 重複半幅實測差 = 0、`Fx.flash` 峰值三處不一、`main_input.handle()` 只吃鍵盤事件） |
| 決策有替代方案 | 通過 | 6 份 ADR 共列 **27 個備選項（採用的 3 條 + 被否決的 24 條）**：ADR-001 4、002 4、003 4、004 4、005 5、006 7（其中 006 的 D/E 是對 art-bible §8.8 建議的工程修正） |
| 驗收可執行 | **有保留** | 驗收清單共 **41 條**，但其中 **0 條今天能跑**——專案沒有任何自動化探針（`tools/` 只有 `audit_project.py`，且只做靜態可達性）。**這是 BLK-1。** |
| 引擎相容性 | 有保留 | 兩處 API 級不確定：`_draw()` 期間從 helper 呼叫宿主 `draw_*`（G-1）、`modulate > 1` 在 `gl_compatibility` 的實際過曝程度（G-2）。皆標缺口，未臆造 |
| 範圍控制 | 通過 | 本輪 **0 行 `scripts/` 改動、0 行 `data/` 改動、未動 `project.godot`／`export_presets.cfg`**；§7 明確列出「本輪不做」的 5 類 |

---

## 2. 逐 ADR 評審

### ADR-001 · 渲染顯示基線

| 項 | 內容 |
|---|---|
| 核心決策 | 釘死 `gl_compatibility` ＋ `canvas_items` 1600×900 ＋ `nearest` filter ＋ `.import` 不壓縮不生成 mipmap；顯式禁止 `Forward Plus` 殘留 |
| 最強的證據 | `project.godot:9` 原為 `PackedStringArray("4.7", "Forward Plus")` 而 `:34` 是 `gl_compatibility`——**同一檔自我矛盾**，且已在 P0 修掉；第 9 行本身就是這份 ADR 的存在理由 |
| 主要取捨 | 選「像素完美優先」⇒ 放棄解析度彈性（I-5 禁 `stretch/mode="viewport"`）；選「不壓縮」⇒ 顯存代價（英雄表 4096×576 RGBA ≈ 9.4 MB 未壓，見 R1／ADR-002） |
| 被否替代 | A. `Forward Plus`（與 `s3tc=true` 但 `compress/mode=0` 的實況矛盾，且 2D 專案無收益）；B. `viewport` 拉伸（HUD 字階失效）；C. 開 VRAM 壓縮（破壞 nearest 像素邊緣）；D. 改 mipmap（同 C） |
| 剩餘風險 | 若日後要支援 4K 電視／Steam Deck，`canvas_items`＋1600×900 的整數縮放路徑要重驗（本 ADR 未覆蓋非 16:9） |
| 評審意見 | **通過**。I-1~I-5 五條全部可由 `project.godot`／`.import` 檔一行斷言，零執行期成本。**唯一提醒**：I-4（新節點必須顯式設 `texture_filter`）目前**無自動檢查**，屬 Phase 4 探針可擴充點 |

### ADR-002 · ThemePack 契約與 `hero_roster`

| 項 | 內容 |
|---|---|
| 核心決策 | `hero_roster[theme_id] → hero_id` 為唯一身分來源；`hero_<hero_id>_<action>_<DIR>.png` 為新檔名；`hero_<action>_<DIR>.png` 降格為 **H0 專用別名**；7 個 legacy theme id 用 `LEGACY_THEME_ALIAS` 遷到 10 個統一 ID；`data/themes/index.json` 升 `format_version = 2` |
| 最強的證據 | `hero_roster` 全專案 **0 命中**（grep 實測），而 `hero.gd:349-359` 的 `_atlas_path` **硬編回傳 `hero_%s_%s`**、`:353-357` 的 `nosword` 分支是死碼（`PIXELLAB_HERO_SKIN` 恆 true）→ 契約缺失且**已在碼內留疤** |
| 主要取捨 | ① 選「別名回落」而非「一次性改檔名 48 張」→ 保留舊 `.import`／快取不破，代價是 `_atlas_path` 多一層（可快取，不在熱路徑）；② 選「7→10 ID 用別名表」而非「就地改 `data/themes_combat.json` 的 7 個 key」→ 舊 VFX 目錄檔名不用動，代價是 `LEGACY_THEME_ALIAS` 要當技術債掛著 |
| 被否替代 | A. 直接改 48 張檔名（`.import` 全失效、`audit_project.py` 的 `assets 1747` 計數全變）；B. 把 `hero_id` 寫進 `data/themes/index.json` 每筆（違反 GDD §3.3 的 `hero_roster` 唯一權威）；C. 刪掉 7 個 legacy id（會打死現行 `themes_combat.json` 的實際引用）；D. 在 `hero.gd` 硬編 hero slug（違反 I-7，且 10 主題會變成 10 個 if） |
| 剩餘風險 | ① `_atlas_cache` 無上界（R1／債-10）——I-8 要求上界但**沒給具體數字**，需 Phase 4 用實測顯存定（記入 §7 缺口）；② I-6 是「不得出現**新增**的不帶 hero_id 的表」，靠人守，建議 Phase 4 在 `audit_project.py` 加一條 glob 斷言 |
| 評審意見 | **通過，含 1 項前置**：S-1（`hero_roster` 落地）必須先於任何 H1 48 表入库（BLK-2）。**這是本輪唯一「阻塞別人的別人」**——美術的 H1 批次現在不能開工 |

### ADR-003 · 存檔 v2 與雙星盤

| 項 | 內容 |
|---|---|
| 核心決策 | 存檔 `user://meta.cfg` 維持 `SAVE_VERSION := 2`、**不改任何既有 section/key**；雙星盤（crystal 175／hero 58）並存；舊 `CrystalPanel`／`CrystalTree`(145) 分 S1–S4 四步退役 |
| 最強的證據 | `main_panels.gd:19-21` 真的 `CrystalPanel.new()` 了一個實例，但 `:103-107` 的 `toggle_side_panel("crystal")` 走的是 `talent_panel`——**舊面板被 new 但永不 `open()`**（R10）。這不是「程式碼風格」，是一個活著的死物件 |
| 主要取捨 | 選「先搬家再拆舊」的四步退役（S1 移除 `CrystalPanel.new()` → S2 遷 `is_open()` 呼叫 → S3 凍結 `crystal_tree.gd` → S4 刪檔），因為一次刪會讓「舊存檔的 `talent_ranks` 鍵名」失去對照；代價是四步、要跨 3 個 worktree 階段 |
| 被否替代 | A. 直接刪 `crystal_panel.gd`/`crystal_tree.gd`（存檔舊鍵無對照，且 `meta.gd:60-75` 的 `_ensure_cache()` 依賴 `TalentTree.tree_ids()` 遍歷順序 → C-02 會炸）；B. 把 v2 直接升 v3 重寫（使用者已有存檔會流失）；C. 兩套星盤各存一份 `talent_ranks`（真相分裂，違反 I-12） |
| 剩餘風險 | 跨 worktree 兼容：`ADR-003` 的三條約束 (a)(b)(c) 依賴「另一個 worktree 不改同一個 section」——這無法用程式強制，只能靠 **I-11 的「新增只能加在既有 section 下且必須有預設值讀取」**當社會契約 |
| 評審意見 | **通過**。I-11~I-15 五條都能用「讀寫一次存檔再比對 key 集合」的探針驗（Phase 4 Epic 6 的第一支）。**C-02 的行遍歷順序**是本 ADR 最脆的一點，已單列為控制項 |

### ADR-004 · 動態路徑校驗與幀數口徑

| 項 | 內容 |
|---|---|
| 核心決策 | 建 `asset manifest`（7 組展開規則）＋ L1 構建期／L2 啟動期警告／L3 回歸探針三層；把 3 處靜默降級改成「可觀測降級」；刪 `enemy.gd:31-32` 兩個寫死 8 幀的時序常量 |
| 最強的證據 | `enemy.gd:228-229` 缺表直接 `return`（**整隻怪退回色塊，無任何 log**）；`wolf_idle.png` 實測 3840×768 = **5 幀**，但 `WOLF_ATTACK_TIME := 8.0/12`、`WOLF_HURT_TIME := 8.0/12` 註解寫「完整播放 8 幀」→ 實際各多停 0.25 s／0.33 s。**註解自己承認了口徑，數字自己違反了口徑** |
| 主要取捨 | 選「manifest 先於行為改動」：先讓「缺什麼」可見，再談補檔。代價是 L2 要在熱路徑加 `push_warning` → 必須去重（I-18，每 path 只警告一次），否則 120 敵 × 每幀 = 刷屏 |
| 被否替代 | A. 只在 CI 跑靜態檢查（抓不到「執行期真的走了哪條組合」）；B. 把缺檔改成 `assert`（會讓遊戲無法啟動，違反 I-18）；C. 靠 `audit_project.py` 目錄前綴判定（**現況盲點**：`assets/sprites/hero_*.png` 48 張一律算已用，見 §1.2） |
| 剩餘風險 | `unused_assets = 1101`（67.8 MB）、`duplicate_groups = 48` 是既存事實；manifest 只能標「有沒有」，不能標「該不該刪」。**本 ADR 不承諾清理資產**，只承諾「不再靜默」 |
| 評審意見 | **通過**。I-16~I-20 是本輪最可自動化的 5 條（Python 一支腳本即可）。**注意**：`tools/verify_asset_manifest.py` 是本 ADR 的**產出物**，目前不存在 → 屬 Phase 4 Epic 2 的第一個 Story |

### ADR-005 · 巨型腳本拆分

| 項 | 內容 |
|---|---|
| 核心決策 | 沿用 `main_*` 四協作者模式（宿主 + 顯式注入 `host`），**不引入框架**；5 檔拆成 15 檔；9 步順序（探針 → enemy → hero → talent_panel → forest_map → talent_chart）；I-21 的「森林 golden hash 逐位元相等」為硬門 |
| 最強的證據 | ① `talent_chart.gd` 的 `_draw()` 簇是**連續 1258 行**（:691→1948），而其中三層（背景／節點／前景）的重繪頻率不同 → 拆完順帶能只重繪變動層；② `enemy.gd` 有**兩套動畫實作並存**（`_animate_sheet` :273 用動態幀數、`_animate_wolf` :380 用寫死常量）→ **E-4 的根因不是常量寫錯，是同一件事有兩份實作**；③ `talent_panel.gd::_refresh_detail` 是**單一 270 行函式**（:765→1034） |
| 主要取捨 | ① 選「照既有模式」⇒ 不引入任何新概念、新人成本不升，代價是協作者數上升（15 檔）；② 選「先拆 `enemy` 再拆 `talent_chart`」⇒ 風險由低到高，代價是「最痛的那個」最後才動；③ 選「主動技不拆」（D-5）⇒ 與 M7 同幀語義不被打散，代價是 `hero.gd` 拆完仍有 ≈ 690 行 |
| 被否替代 | A. 只加導航註解不拆（解決不了 3 個實際成本）；B. 全檔重寫（`forest_map` 的隱式生成順序會重推地形，`talent_chart` 的 15 個 `_draw_*` 會重踩像素對齊）；C. 引入外掛（零第三方現況）；D. 只拆最痛的一個（漏掉 E-4 會再犯）；E. 拆到 <300 行碎檔（違反 I-25 熱路徑 ≤ 1 層） |
| 剩餘風險 | ① **G-1**：headless 下 `_draw()` 是否被呼叫、helper 能否呼叫宿主 `draw_*`——**未驗**，方案 A 建基於「可以」；若否證要走方案 B（三個 `Control` 子節點），工作量 +50%；② `preload` 環狀引用（`talent_chart.gd` ↔ `render_*` 互相標型別）；③ 9 個提交要佔一段不受干擾的時間窗 |
| 評審意見 | **有條件通過**。條件 = G-1 探針先跑（ADR-005 §5 前置 1）。**本 ADR 是 6 份裡唯一「方案可能整體換掉」的一份**——若 G-1 否證，D-2 的三檔方案要改寫成子節點方案，但 §1 的拆解邊界、D-3~D-6、I-21~I-26 全部不受影響（這是我把它寫成「邊界與不變量為主、實作手法為附」的原因） |

### ADR-006 · M7／M9 介面掛點與 E-9／E-10

| 項 | 內容 |
|---|---|
| 核心決策 | M7：新 `crystal_active.gd`（`CrystalActive`，RefCounted，宿主 `main.gd`）承接 5 技能狀態機與結算，**`crystal.gd::play_active()` 保持「只播特效」不變**；補 4 個 `grant_fx_id` 映射；先落 `C` 鍵，「點水晶」**不自行發明手勢**。M9：`shop_logic.gd`（純邏輯）＋ `shop_panel.gd`（UI）；排程改 `_on_wave_cleared`→`_on_card_picked` 的 `return` 結構；`tower.run_boost` 新增。E-9：截可播幀數為 4，**不動 `hframes`**。E-10：`Fx.flash_node()` 單一入口＋`Fx.flash_scale` 單一峰值來源 |
| 最強的證據 | ① **E-9 實測**：`hero_dead_*.png` 4096×576（`_frame_count` → hframes 8），逐幀比對後 4 幀與前 4 幀**平均絕對差 = 0**（完全相同），10 fps 下多播 0.4 s = 玩家看到的「站起再倒」。**同時發現 `hero_idle_S.png` 也是重複半幅（差 = 0）**——idle 是循環所以視覺無害，只是週期 0.67→1.33 s，記債不動；② **E-10**：三處閃光峰值不一（`hero_rig.gd:378` 2.4／`fx.gd:270` 2.2／`guard_soldier.gd:124` 1.7-2.0），`hero_rig.flash()` 每次受擊對 **8 個 part 各建一條 tween** 且不 kill 前條；③ **M7 缺 4 個 grant 映射**（`theme_combat.gd:161-174` 的 `match` 直接落進 `_:`）；④ **`main_input.handle()` 只吃 `InputEventKey`**（`:18`）→ 滑鼠點水晶不是「加 handler」是「新開命中層」，且與 hero 左右鍵攻擊衝突；⑤ **模態鎖沒蓋到技能**（`:44-46` 只擋 `side_open`，Q/E/R 在卡片開著時照放）——債-09 既存缺陷 |
| 主要取捨 | ① 選「結算放新物件、不塞回 `crystal.gd`」⇒ 可單獨探針、`crystal.gd` 維持 246 行，代價是新增一個 1 級協作者（但 **不新增 autoload**，維持 11 個）；② 選「先 C 鍵、點水晶待 UX 裁定」⇒ 不踩 hero 攻擊鍵，代價是 GDD §3.4 的「雙觸發」暫時只有一條；③ 選「idle 的重複半幅不動」⇒ 不引體感改動，代價是留一條名為 `debt-idle-cycle` 的債；④ 選「`flash_scale` 是執行期變數、不建 settings 檔」⇒ 不撞 ADR-003 的 v2 凍結，代價是 E-6 的「閃光關」開關**目前無處儲存**（§7 缺口） |
| 被否替代 | 7 條：A 結算塞 `crystal.gd`；B 擴充 `skill_runtime.gd`（那是英雄 13 progression／64 skills，冷卻歸屬完全不同）；C 商店邏輯寫進 UI（違反「ui 不持有遊戲狀態」，且 GDD B2 物價可複算驗不了）；D E-9 用 `hframes=4`（**直接錯圖**：4096/4=1024 會把兩幀併一幀）；E E-9 改 `ACTION_FPS = 20`（站起再倒還在，只是變快）；F E-10 用 shader（為 0.16 s 閃光加材質與批次，不划算）；G 建 `settings.gd` autoload（違反 I-23） |
| 剩餘風險 | ① `modulate > 1` 在 `gl_compatibility` 的實際過曝程度未實測（G-1）；② `Tween.kill()` 後立刻 `create_tween()` 是否 1 幀殘留（G-3）；③ 5 個技能目前只有 2 個特效 id（`debt-vfx-skill-distinct`），視覺上分不出技能；④ M7 改動與 ADR-005 拆檔撞期 → 靠 I-26「一提交一檔」錯開 |
| 評審意見 | **有條件通過**。原 3 個條件現況：BLK-4（點水晶手勢）**已由用戶裁定**為 `C` 鍵 ＋ HUD 按鈕（見 §9.1）；BLK-3（GDD 模態口徑）**已由 design-strategist 以 §4.4 R-1／R-2 收斂**（商店改為可選覆蓋層，工程更省）；G-1（`_draw` 探針）仍待跑。**本 ADR 的最大貢獻其實是 E-9 的重複半幅實測**：它把 art-bible 的「按 4 幀播（或 hframes=4）」修正為「只能截可播幀數」，並解釋清為什麼 `hframes=4` 會切錯圖 |

---

## 3. 跨 ADR 一致性交叉檢查（8 條，全部人工對過）

| # | 交叉點 | 相關條文 | 一致性 | 結論 |
|---:|---|---|---|---|
| X-1 | 主題 ID 的唯一權威 | ADR-002 D-1（10 ID）· ADR-006 D-2（`grant_fx_id` 用 `% DEFAULT_THEME`）· ADR-002 D-6（`LEGACY_THEME_ALIAS` 7→10） | **一致** | 沒有任何一處硬編主題字串；`ADR-006` 明寫沿用 `% DEFAULT_THEME`，不新增常量 |
| X-2 | 局內重置點 | ADR-003 I-15（`begin_run()` 是唯一重置點）· ADR-006 I-28（M7 `cd_left`）· ADR-006 I-29（`run_gold`）· ADR-002 I-8（`_atlas_cache` 清空） | **一致，但落點分散** | 四份 ADR 都指向 `main_campaign.gd::begin_run()`；Phase 4 應把「新局重置」抽成 `_reset_run_state()` 一支（見 §9 STORY-0-3 的建議），否則下一個加局內狀態的人會漏 |
| X-3 | 動態路徑校驗 vs 拆檔 | ADR-004 D-2（L2 `MISSING_SHEETS` 計數）· ADR-005 D-6（`enemy_anim.gd` 承接兩條動畫） | **一致且有依賴** | `ADR-005` 步 1 把狼的專用路徑併進 `SHEET_INFO`，正好是 `MISSING_SHEETS` 能遍歷 9 個 `KIND_NAMES` 的前提 → **拆完才驗得完**（ADR-005 §4 步 1） |
| X-4 | E-9 的表格防漂移 | ADR-006 D-6（`ACTION_PLAY_FRAMES`）· ADR-004 D-2（`verify_asset_manifest.py`） | **一致，已約定掛載點** | `ADR-006` 明寫「L1 檢查加 `duplicate_halves`，與 `ACTION_PLAY_FRAMES` 不一致即 fail，`idle` 豁免」——這是兩份 ADR 唯一共用的一支檢查 |
| X-5 | 顯存與快取上界 | ADR-001 D-3（不壓縮）· ADR-002 I-8（`_atlas_cache` 上界） | **一致但缺數字** | 兩份都承認代價（9.4 MB／表），但 I-8 的「上界」**沒給具體值** → 記入 §7 缺口 G-7 |
| X-6 | 模態鎖的唯一判定點 | 03-architecture §3.3 · ADR-006 I-30 | **一致** | `main_panels.gd:40-61` 是唯一入口；ADR-006 明寫「新增模態必須先過它」；Q/E/R 的補鎖點也已指名（`skill_runtime.cast`） |
| X-7 | `export_presets.cfg:11` | ADR-004 I-19（長期不變量）· P0 已修（`assets/stacking/*,.tmp_art_review/*,docs/*`） | **一致** | ADR-004 不再改設定，只列不變量＋加檢查 → 避免「同一個檔被兩份 ADR 改兩次」 |
| X-8 | 幀數口徑 | ADR-004 §1.3（wolf 5／hurt 4）· ADR-005 D-6（動態推導）· ADR-006 D-6（英雄 dead 4／8） | **一致** | 三份 ADR 共用同一條規則「幀數只能由 `寬÷高` 或 manifest 提供，禁止 `const` 寫死」（I-17）；`ADR-006` 的 `ACTION_PLAY_FRAMES` 是**「可播幀數」不是「幀數」**，不違反 I-17——本案的關鍵區分，已在 D-6 寫明 |
| **X-9** | **與 `03-accessibility-spec.md`（art-director，本輪同期產出）的 4 個接點** | 該規格 §3.3 C-3（要求新增第 12 個 autoload `Access`）· C-4（要求補記 `user://ui.cfg`）· §4 I-01（`Access` 服務）· §4 I-09（20 個 InputMap action） versus 本文件 C-04／ADR-005 I-23／§7 存檔契約／ADR-006 D-3、D-7 | **3 條已對齊，1 條未對齊** | ① **`Access` 已核可**為第 12 個 autoload（見下方補記與 ADR-006 修正 A-1）；② **`ui.cfg` 已補記**到 `03-architecture.md` §7.1（並新增 C-19）；③ **`Fx.flash_scale` 的寫入方 = `Access`**（ADR-006 D-7 改寫）；④ **未對齊**：該規格的 20 個 action 清單**沒有水晶主動技**（有 `skill_q/e/r`、`act_charge/warcry/whirl`，但無 `crystal_active`），也**沒有「點水晶」的滑鼠手勢** → ADR-006 D-3 的 `C` 鍵必須在 I-09 的 InputMap 遷移中成為一個 action，否則「全部動作可重映射」（S10）會漏一格。已寫入 ADR-006 修正 A-2／A-3 |

**交叉檢查發現 1 個未覆蓋點**：`03-architecture.md` §12 的債-11（預警 z 通道未分層，E-7）**沒有任何 ADR 認領**（6 份 ADR 都不覆蓋）。決定：**不為它補一份 ADR**，記為「Phase 4 視覺 Epic 的 Story 級事項」——它是一條 z_index 表，不是架構決策。**這是本輪唯一一項「有意不 ADR 化」的取捨，記錄在此以免被當成遺漏。**

---

## 4. 控制清單（一頁，程式設計師可立即執行）

> 這頁是本輪 6 份 ADR 的**可執行摘要**。衝突時以 ADR 原文為準；這頁過期是缺陷。

### 4.1 架構禁令（C 系列）

| # | 規則 | 違反長什麼樣 | 出處 |
|---:|---|---|---|
| **C-01** | **依賴方向鐵律**：`autoload` 之間只允許「服務 → 資料層」，不允許「資料層 → 服務」。分層見 03-architecture §1.2。 | 在 `meta.gd` 裡 `ThemeCatalog`／`Fx`；在 `talent_tree.gd` 裡 `Meta.*` | 03-arch §1 |
| **C-02** | **`Meta._ensure_cache()` 依賴 `TalentTree.tree_ids()/nodes()` 的遍歷順序**（`meta.gd:60-75`，註解自承）。任何人改 `talent_tree.gd` 的節點排序／`tree_ids()` 回傳順序，**必須同時驗 `Meta` 的加總結果** | 為了「整齊」把 `talent_tree.gd` 的字典鍵排序 | ADR-003 |
| **C-03** | **所有節點都在執行期建立**：新增 UI／世界節點必須在 `main_arena.gd` 或 `main_panels.gd` 有對應建立語句，並在**探針可讀的欄位**落腳（現有探針直接 `main.get("towers")`）。`.tscn` 只有 1 個根節點，別去改場景檔 | 在編輯器裡開 `main.tscn` 加子節點 | 03-arch §2 |
| **C-04** | **拆分與玩法改動不得新增 autoload**（`ADR-005` I-23，拆分範圍內的約束）。全專案層級的 autoload 變更**須經 ADR 與本評審**——目前**已核可 1 項**：第 12 個 `Access`（唯讀 `user://ui.cfg`，零下游依賴，見 X-9）。新服務一律 `RefCounted` + 構造注入 `host` | 為了方便建 `GameManager`／`Settings` autoload（**`Access` 已核可，不算違規**） | ADR-005 D-7／I-23、`03-architecture.md` §1.2 補述 |
| **C-19** | **設定一律寫 `user://ui.cfg`**（既有 `audio`／`story` 或新 section）；**不得寫入 `user://meta.cfg`**（壞檔隔離會 `_reset_to_defaults()` 清掉偏好）；不得新增第三個設定檔 | 把「閃光開關」塞進 `meta.cfg`；或又開一個 `user://settings.cfg` | 03-arch §7.1 |
| **C-05** | **顯存與快取**：新增任何 `Texture2D` 快取必須同時寫上界與清空點（掛 `on_theme_chosen`／`begin_run`） | 再開一個 `_xxx_cache = {}` 不設上限 | ADR-002 I-8 |
| **C-06** | **存檔只增不改**：`meta.cfg` 既有 section/key 名稱與型別凍結；新增欄位必須加在既有 section 下、且有預設值讀取（照 `meta.gd:374-380` 的寫法） | 把 `SAVE_VERSION` 改成 3、重排 section | ADR-003 I-11 |
| **C-07** | **不得寫 `Meta.unlocked`**，只准用 `rank_of()/has_feature()/bonus_*()`；扣款與寫檔只走 `Meta.rank_up()` | 直接 `Meta.talent_ranks[id] += 1` | ADR-003 I-12／I-13 |
| **C-08** | **壞檔必須先另存再重置**（`meta.gd:326-345` 既有行為），不得直接覆蓋 | 「反正讀不了，`DirAccess.remove` 掉」 | ADR-003 I-14 |
| **C-09** | **`res://` 動態拼接必須進 manifest**（7 組模板）；新動態路徑沒進 manifest 視為未完成 | 寫 `"res://assets/new/%s.png" % name` 就交 | ADR-004 I-16 |
| **C-10** | **幀數只能由 `寬 ÷ 高`（或 manifest）得到**；禁止在 `const` 寫死幀數。**「可播幀數」≠「幀數」**，後者要截時用 `ACTION_PLAY_FRAMES` 這種表，**不得改 `hframes`** | `const FRAMES := 8`；對 8 幀圖集設 `hframes = 4` | ADR-004 I-17／ADR-006 I-31 |
| **C-11** | **缺檔不得讓遊戲死**：執行期缺失只 `push_warning`（每 path 只一次，Dictionary 去重），不得改 `assert`／`push_error` | 「加個 assert 保證有圖」 | ADR-004 I-18 |
| **C-12** | **`export_presets.cfg:11` 的 `exclude_filter` 必含**：`assets/_source/*`、`assets/_standby/*`、`_archive/*`、`design/*`、`tools/*`、`pixel_chars/*`、`*.miora`、`assets/stacking/*`、`.tmp_art_review/*`、`docs/*` | 為了讓某個檔進包而整段重寫該行 | ADR-004 I-19 |
| **C-13** | **素材不得有 0 不透明像素的空圖**（P0 事故直接教訓：`tower_top_4dir.png` 曾 384×64／0 opaque）；新表需 `opaque_pixels > 0` | 交付一張沒對齊的空 PNG | ADR-004 I-20 |
| **C-14** | **模態只有一個判定點**：`main_panels.gd::modal_lock_active()`。任何新模態／新技能施放入口都必須先過它；不允許在別處複製一份「if cards.visible or ...」 | 在新面板的程式裡自己寫一串 `if` 判模態 | ADR-006 I-30 |
| **C-15** | **`run_gold` 只准三處寫入**：`begin_run()`（= `start_gold()`）、`_on_enemy_died()`（`main.gd:177` 公式**一字不改**）、`ShopLogic.buy()`。**不寫 `Meta`**，失敗局丟棄 | 在商店 UI 裡 `host.run_gold -= price` | ADR-006 I-29 |
| **C-16** | **受擊閃光唯一入口 `Fx.flash_node()`**，峰值唯一來源 `Fx.flash_scale`（預設 1.0）。不得新寫 `create_tween()` 對 `modulate` 做閃光 | `var t = create_tween(); t.tween_property(self,"modulate",...)` | ADR-006 I-32 |
| **C-17** | **渲染基線不可動**：`config/features` 與 `rendering_method` 同義（`gl_compatibility`）；`default_texture_filter=0`；新節點顯式 `TEXTURE_FILTER_NEAREST`；`.import` 不壓縮不 mipmap、不開 `stretch/mode="viewport"` | 改回 `Forward Plus`；或為省記憶開 VRAM 壓縮 | ADR-001 I-1~I-5 |
| **C-18** | **拆分紀律**：一次只拆一檔、一提交；**同一提交不得混行為改動**（唯一例外：`enemy_anim` 的 E-4 修正，須在 message 明寫）；拆完單函式 ≤ 120 行、單檔 ≤ 700 行；熱路徑額外呼叫層 ≤ 1 | 「順手改了變數名」、「順便把常數調了」 | ADR-005 I-24／I-25／I-26 |

### 4.2 不變量索引（I-1 ~ I-33，一頁查表）

| 範圍 | 主題 | 出處 | 一句話 |
|---|---|---|---|
| I-1 ~ I-5 | 渲染顯示 | ADR-001 | features＝rendering_method；filter=0；不壓縮不 mipmap；新節點 nearest；禁 viewport 拉伸 |
| I-6 ~ I-10 | 主題／英雄身分 | ADR-002 | 不得新增無 `hero_id` 的 48 表；`hero_id` 只來自 `ThemeCatalog`；快取必有上界；未知 theme 必回 `DEFAULT_THEME`；未註冊 grant 回 `""` 呼叫端要容忍 |
| I-11 ~ I-15 | 存檔與重置 | ADR-003 | key 只增不改；不寫 `unlocked`；`rank_up()` 唯一扣款入口；壞檔先另存；`begin_run()` 是唯一重置點 |
| I-16 ~ I-20 | 素材管線 | ADR-004 | 動態路徑必進 manifest；幀數不得寫死；警告每 path 一次；`exclude_filter` 必含 10 項；不得有空圖 |
| I-21 ~ I-26 | 拆分 | ADR-005 | 零行為變更（森林 hash 逐位元相等）；公開面只增不改；不新增 autoload；行數上限；熱路徑 ≤ 1 層；一提交一檔 |
| I-27 ~ I-33 | M7／M9／觀感／輸入 | ADR-006 | 施放原子判定；M7 不寫存檔；金幣三處寫入；同波單模態（＋**任何覆蓋層皆計入 `modal_lock_active()`**）；只截可播幀數不動 hframes；閃光唯一入口；**I-33 指標落在 UI 上時近戰判定必須不成立（ux-spec U-1）** |

### 4.3 三條最常被踩的反面樣例

```gdscript
# ❌ 反例 1（違反 C-14）：自己複製一份模態判斷
if cards.visible or event_panel.visible: return
# ✅ 正解
if host._panels.modal_lock_active(): return

# ❌ 反例 2（違反 C-10 + ADR-006 D-6）：用 hframes 截幀
sprite.hframes = 4          # 4096/4=1024 → 幀寬錯，畫面切成「半幀+半幀」
# ✅ 正解
const ACTION_PLAY_FRAMES := {"dead": 4}
var last := mini(sprite.hframes, _play_frames(_action)) - 1

# ❌ 反例 3（違反 C-16）：每個 part 各一條 tween、不 kill 前條
for p in _parts: create_tween().tween_property(p, "modulate", peak, 0.04)
# ✅ 正解
Fx.flash_node(self)        # 單條 tween、作用在 CanvasItem 根、modulate 乘算傳給子孫
```

---

## 5. 風險登記（44 條風險 → 16 條收斂）

`03-architecture.md` §11 的 R1–R12 全部被 ADR 認領（R11／R12 除外，見 §3 末尾）。本輪評審新增 4 條：

| # | 風險 | 證據 | 處置 |
|---:|---|---|---|
| **R13** | **閃光實作三份、峰值三個值、每次受擊 8 條 tween 不 kill** | `hero_rig.gd:378-386`（2.4）／`fx.gd:270`（2.2）／`guard_soldier.gd:124`（1.7-2.0）；`hero.gd:650` | ADR-006 D-7（C-16） |
| **R14** | **GDD 內部矛盾**：`crystal-active-skills.md` §四 同時寫「卡片→事件／商店→預選」與「同波最多 1 個模態（含事件與商店）」 | GDD §四 兩段並列 | **已由 design-strategist 以 §4.4 R-1 收斂**：強制模態最多 1 個／波，商店移到「可選覆蓋層」不排隊；本文件與 ADR-006 已同步（修正 A-4） |
| **R15** | ~~全專案沒有 settings 儲存介面~~ **已更正（見 §3 X-9）**：`user://ui.cfg` 存在（`cover_screen.gd:7`、`cover_info_panel.gd:9`；section `audio`／`story`），設定頁 `cover_info_panel.gd:176-194` 已有一顆靜音鈕。真正的問題不是「沒有」，而是「**本文件 §7 與 ADR-006 初版都漏了它**」與「**沒有 `[access]` section 與無障礙項**」 | `cover_info_panel.gd:176-194`；`03-accessibility-spec.md` §3.3（C-4 指出本團隊漏記） | 已在 `03-architecture.md` §7.1 補記；`[access]` 由 `03-accessibility-spec.md` §3.4 定義；`Fx.flash_scale` 由 `Access` 驅動（ADR-006 修正 A-1） |
| **R16** | **「點水晶」與 hero 攻擊鍵衝突**：`main_input.handle()` 只吃鍵盤事件（`:18`），滑鼠左右鍵都被 hero 攻擊佔用（共用冷卻） | `main_input.gd:18`、`crystal.gd` 零輸入處理 | **已裁定（§9.1）**：`C` 鍵 ＋ HUD 水晶技能按鈕（同一 `crystal_active` 入口）；不綁滑鼠手勢 |

**觀察項（不處置，留數據）**：R12（每幀群組查詢，p95 14.87 ms 基線下可接受）、G-2 的峰值過曝差異、`idle` 週期 1.33 s（`debt-idle-cycle`）。

---

## 6. 知識缺口匯總（全 6 份 ADR，共 11 條）

| # | 缺口 | 出處 | 該怎麼驗 | 阻斷誰 |
|---:|---|---|---|---|
| **G-1** | headless（dummy renderer）下 `Control._draw()` 是否被呼叫；helper 能否在宿主 `_draw()` 期間呼叫 `host.draw_*` | ADR-005 §8 | 15 行探針（ADR-005 §5 前置 1）；否證 → 走三個 `Control` 子節點（方案 B） | **阻斷 ADR-005 步 9（`talent_chart` 拆分）** |
| **G-2** | `modulate = Color(2.4,2.4,2.4)` 在 `gl_compatibility` 的實際過曝程度 | ADR-006 §8 | 實機截圖比對 2.4／2.2／1.7 三檔 | 不阻斷（沿用現值） |
| **G-3** | `Tween.kill()` 後立刻 `create_tween()` 是否有 1 幀殘留 | ADR-006 §8 | S-2 後快速受擊 10 次，斷言 `modulate == WHITE` | 不阻斷 |
| **G-4** | `data/skills/crystal_active.json` 5 技能的 `D`／`CD_base` | ADR-006 §8 | 對 GDD §3.1 五欄表（30/45/40/50/35） | 阻斷 M7 Story 前的資料校對 |
| **G-5** | `WOLF` 進 `SHEET_INFO` 的 `fw`／`base`／`world` 精確值（現只有 `WOLF_SCALE 0.20`／`WOLF_OFFSET_Y -55.0`） | ADR-005 §8 | 探針輸出合併前後狼的 `scale`／`position` 差 < 0.5 px | 阻斷 ADR-005 步 1 |
| **G-6** | ~~設定值要存在哪裡~~ **已關閉**：定案為 `user://ui.cfg` 的 `[access]` section（`03-accessibility-spec.md` §3.4），不進 `meta.cfg`（壞檔隔離會清掉偏好）、不改 `SAVE_VERSION`。**降級為非阻斷**；唯一殘留未知是「`Access` 這個第 12 個 autoload 的落地順序」（它本身是 EPIC-7 的第一個 Story） | `03-accessibility-spec.md` §3.3／§4 I-01 | 已併入 ADR-006 修正 A-1；本輪 `Fx.flash_scale` 預設值可獨立上線 | 阻斷 EPIC-7 的第一個 Story，不阻斷其他 |
| **G-7** | `_atlas_cache` 的「上界」具體數字（I-8 只說要有上界） | ADR-002 | 實測 10 主題切換的 RSS／VRAM 峰值 | 阻斷 H2 之後的多英雄批次（不阻斷 H1） |
| **G-8** | 引擎 4.7 對「外部呼叫 `CanvasItem.draw_*`」的實際錯誤訊息 | ADR-005 §8 | 同 G-1 | 同 G-1 |
| **G-9** | 4.7 headless 下 `--headless` 與 `--display-driver headless --rendering-driver opengl3` 的行為差異 | 本輪評審（探針設計前提） | 兩條命令各跑一次 `print(DisplayServer.get_name())` | 阻斷探針設計定案 |
| **G-10** | `tools/audit_report.json` 的 `unused_assets=1101`（67.8 MB）裡多少是「刻意保留」多少是「真的漏接」 | ADR-004 §1.2 | manifest 生成後加 `unclassified` 分類 | 不阻斷 |
| **G-11** | `design/forest/*` 的 5 個 seed 是否足以代表生成分支（黃金 hash 的覆蓋度） | ADR-005 D-4 | 先跑 50 seed 的 hash 分佈看是否有分支 | 阻斷 ADR-005 步 8 的探針定稿 |

> **缺口處理原則**：11 條中 **3 條阻斷**（G-1／G-5／G-11），1 條已關閉（G-6 → `ui.cfg [access]`），其餘 7 條非阻斷。阻斷者必須在對應 Epic 的第一個 Story 之前跑出結果；非阻斷者寫進文件就不再追——**不假裝知道**。

---

## 7. 阻斷項與放行條件（BLOCKER）

| # | 阻斷項 | 內容 | 誰能解 | 放行條件 |
|---:|---|---|---|---|
| **BLK-1** | **零自動化探針** | 6 份 ADR 的 41 條驗收**今天一條都跑不了**；`tools/` 只有 `audit_project.py`（靜態可達性）。所有「驗收通過」目前只能是「人工讀碼確認」 | engineering-lead | 6 支探針（ADR-005 步 0）＋ `forest_golden.json` 入庫，`--headless` 退出碼 0 |
| **BLK-2**（✅ **已關閉 2026-12-24／25**：設計口核 ＋ QA 獨立複跑 PASS `0b7741d` ＋ 主理人簽字） | ~~**`hero_roster` 缺失（全專案 0 命中）**~~ | 阻塞 **H1 48 表入库**（art-bible §8.8 E-1 明標 P0 阻斷）；`_atlas_path` 硬編回傳（`hero.gd:351`）→ H1 來了一定覆蓋 H0。**2026-12-24 已落地（Sprint-2 Wave 1）**：`S1-01` `4087580` —— `index.json` 頂層 `hero_roster` 10 對 ＋ `format_version: 2`，`ThemeCatalog.hero_roster()`／`hero_id_for()`／`current_hero_id()`（未知回落 `h0_forest_monkey`）；`S1-03` `187c05b` —— `hero.gd::_atlas_path()` 改走 `current_hero_id()`（`hero_<hero_id>_<action>_<DIR>.png` 存在則用、否則回落 H0 別名；缺表每 `hero_id` 只 `push_warning` 一次；`nosword` 活碼保留）。四項關閉判據由設計口逐條核過（`06-sprint-02-design-review.md` §2） | engineering-lead（程式）＋ art-director（表） | 放行條件已滿足：`ThemeCatalog.hero_roster()` 可用、`hero.gd` 走 `hero_id`、H0 別名回落探針通過（`probe_hero_roster` **20/0**、`probe_hero_anim` **22/0** —— 工程回報，~~**最終關閉條件：QA 獨立複跑通過**~~ → ✅ **已通過**：`06-sprint-02-qa.md` §6.3 錨點 `0b7741d` 四判據逐條 ✅（`probe_hero_roster 20/0`／`probe_hero_anim 22/0`／grep 硬編 `return` == 0／`hero_roster` 10 對）→ **BLK-2 已關閉，H1 48 表解禁**） |
| ~~BLK-3~~ | ~~GDD 模態口徑矛盾~~ | **✅ 已關閉（2026-12-24 晚）**：`crystal-active-skills.md` §4.4 **R-1／R-2** ＋ `04-ux-spec.md`（737 行）§3.1／§4／§5.3／§8.5 雙雙落盤，並由 engineering-lead 統一 commit（設計口產出、依派工硬約束由工程提交）——**R-1**：強制模態最多 1 個／波（卡片恆開，55% 事件命中即 `return`）；**商店＝PREP 可選覆蓋層**（`panel_shop`／HUD 按鈕，不排隊、不強制、不與事件互斥）；**預選＝非模態輕量控件**。**R-2**：撤回「點水晶」，改 `C` 鍵 ＋ HUD 可點擊技能按鈕 | design-strategist（內容）／engineering-lead（提交） | **關閉判據已全部達成**。R-1 比本文件先前假設的「事件與商店互斥」更寬鬆 → 工程更省：`_on_wave_cleared`／`_on_card_picked` 一字不改（ADR-006 修正 A-4）。殘留 1 格：`03-accessibility-spec.md` §4 I-09 的 action 計數已由 art-director 更新為 **34**（原「20」是 v1.0 粗數），不阻斷 |
| ~~BLK-4~~ | ~~「點水晶」手勢未定~~ | **已關閉（2026-12-24 用戶裁定）**：`C` 鍵 ＋ HUD 水晶技能按鈕 | — | 關閉判據已達成（裁定落進 ADR-006 §2 D-3／§9.1）；殘留一格：`03-accessibility-spec.md` §4 I-09 補 action `crystal_active`（不阻斷 M7 開發，只在該規格遷 InputMap 時一起做） |

**放行判定**：
- **可以現在開工**（不依賴任何 BLK）：`EPIC-0`（探針／E-9／E-10／模態 gate 補鎖／`_reset_run_state()`）、`EPIC-2`（素材管線校驗）、`EPIC-3` 的步 0–4。
- **必須等 BLK**：~~H1 48 表（BLK-2 **…待 QA 獨立複跑後解禁**）~~ → **H1 48 表已解禁（BLK-2 已關，2026-12-24／25；本波不入庫，見 `06-sprint-02-plan.md` §3.2）**、`talent_chart` 拆分（等 G-1）。~~M7 結算與商店（等 BLK-3）~~ → BLK-3 已實質收斂，EPIC-4／EPIC-5 解鎖。
- **已解鎖**：BLK-4 已關閉（`C` 鍵 ＋ HUD 按鈕）→ EPIC-4 的 M7 輸入與 HUD 按鈕 Story 不再被擋。
- **本輪（Phase 3）自評：CONCERNS 而非 FAIL**——因為阻斷項**全部有明確負責人與極低成本解法**，沒有一條是「方向錯」。**現況（Phase 4 預製作完成點）：BLK-4 已關；BLK-3 已實質收斂（待 GDD commit）；BLK-1 已開始解（`probe_boot`、`probe_forest_seed` 已跑通，見 `docs/studio/04-epics-stories.md` §9／§12）；待關：BLK-1 剩 4 支探針／BLK-2（`hero_roster`）／G-1。**〔2026-12-24／25 更新：BLK-1 已於 Sprint-1 關閉、BLK-2 已於 Sprint-2 Wave 1 關閉（§7；QA `0b7741d`）→ **4 條 BLK 全關**；G-1 仍待（EPIC-3 步 9）。〕

---

## 8. 轉交 Phase 4：Epic → 前置依賴矩陣

| Epic | 內容 | 主要 ADR | 前置（硬） | 可並行 | 驗收證據路徑 |
|---|---|---|---|---|---|
| **EPIC-0 治理地基** | 探針 6 支（**已有 2 支**）／森林 golden hash（5→50 seed）／公開面快照／性能 600 幀基線／E-9／E-10／模態 gate 補鎖（修債-09）／`_reset_run_state()` 抽取 | ADR-005 步 0、ADR-006 S-1~S-3 | **無** | 與 EPIC-1/2 並行 | `tools/probes/*`、`tools/probes/forest_golden.json`、`tools/probes/face_snapshot.txt` |
| **EPIC-1 主題英雄身分** | `hero_roster` + `hero_id` + H0 別名；`index.json` `format_version=2`；`ThemeCatalog` 校驗八項門檻；`LEGACY_THEME_ALIAS` 7→10；VFX 目錄遷 10 ID | ADR-002 | **BLK-2 解除**（即本 Epic 第一個 Story） | 與 EPIC-2 並行 | `data/themes/index.json`（v2）、`probe_hero_anim`、`tools/verify_asset_manifest.py` 的 `hero_atlases` 組 |
| **EPIC-2 素材管線校驗** | `verify_asset_manifest.py`（7 組展開）＋L2 `MISSING_SHEETS`/`MISSING_ATLASES`/`MISSING_OBJECTS`＋L3 探針；`duplicate_halves` 檢查 | ADR-004 | EPIC-0（探針框架） | 與 EPIC-1 並行 | `data/asset_manifest.json`（不進執行期）、`audit_project.py --strict-assets` |
| **EPIC-3 巨型腳本拆分** | 9 步（enemy_anim → enemy_status → enemy_ai → hero_anim → talent_panel_detail → talent_panel_build → forest_map_flow/validate → forest_map_gen → talent_chart ×3） | ADR-005 | EPIC-0；**步 9 另需 G-1 探針** | 步 1–4 與 EPIC-1/2 並行 | 每步一支探針＋`forest_golden.json` 全等＋`wc -l` |
| **EPIC-4 M7 水晶主動技** | `crystal_active.gd`＋`data/skills/crystal_active.json`＋補 4 個 `grant_fx_id`＋`C` 鍵＋**HUD 水晶技能按鈕**＋5 技能的結算與冷卻＋波間預選（非模態控件） | ADR-006 S-3~S-6 | EPIC-3 步 1–4（不想與拆檔同提交，I-26）；EPIC-2（`grant` 校驗）　·　~~BLK-4~~ 已關　·　~~BLK-3~~ 已收斂 | — | `probe_crystal_active`（V-4~V-6 黃金值） |
| **EPIC-5 商店與經濟** | `shop_logic.gd`＋`shop_panel.gd`＋**`B` 鍵／HUD 商店按鈕入口（不排隊）**＋`tower.run_boost`＋`hud.set_gold` 接口 | ADR-006 S-7~S-8 | ~~BLK-3~~ 已收斂；`S5-01` 可獨立開 | — | `probe_shop_logic`（V-7~V-9 定價／保底／封閉） |
| **EPIC-6 舊星盤退役** | S1 移除 `CrystalPanel.new()`（`main_panels.gd:19-21`）→ S2 遷 `is_open()` → S3 凍結 `crystal_tree.gd` → S4 刪檔 | ADR-003 | EPIC-3（`talent_panel` 相關拆分先落，免得在 1948 行裡搬引用） | — | 存檔 key 集合比對探針（I-11）＋`audit_report.json` `dead_scripts` 不新增 |
| **EPIC-7 可訪問性實現**（`03-accessibility-spec.md`） | 閃光開關／震動滑桿／特效強度 3 檔／文本縮放 3 檔／色盲 LUT＋`Access`（第 12 autoload）＋InputMap 遷移 | `03-accessibility-spec.md` §4（I-01…I-12）、ADR-006 D-7、ADR-001 I-2 | **`Access` 落地**（X-9 ①，已核可）；InputMap 遷移（I-09，與 M7 的 `C` 鍵同一改點） | 與 EPIC-4 共用 `main_input.gd` 改點 | 依 art-director 規格；程式側 choke point 已預留（`Fx.flash_scale`） |

### 8.1 建議的 Story 級首批（前 6 支）

| # | Story | 為何是它 | 完成判據 |
|---:|---|---|---|
| 1 | `STORY-0-1` 建 `tools/probes/` 框架＋`probe_boot` | 所有其他探針的前置 | **✅ 本輪已落盤並跑通**：`tools/probes/probe_boot.gd`，`--headless` 退出 0、`pass=35 fail=0`、輸出 11 個 autoload 名稱 |
| 2 | `STORY-0-2` `probe_forest_seed` → `forest_golden.json`（5 seed × 6 陣列 SHA-256） | ADR-005 步 8 的硬門，必須在拆檔前 | **✅ 本輪已落盤並跑通**：`tools/probes/probe_forest_seed.gd` ＋ `tools/probes/forest_golden.json`（5 seed × 6 欄位 ＋ aggregate ＋ args 摘要），重跑 `pass=5 fail=0` |
| 3 | `STORY-0-3` 把「新局重置」抽成 `main_campaign._reset_run_state()` | X-2 交叉檢查發現的落點分散：`begin_run` 目前要重置 4 份東西（`Balance.reset_run`／`apply_equipment`／`run_gold`／M7 的 `cd_left`／M9 的 `run_boost`）→ **不抽，第 5 個加的人必漏** | 一支函式、一支探針；`begin_run()` 改呼叫它 |
| 4 | `STORY-0-4` E-9（`ACTION_PLAY_FRAMES` + 3 行） | 3 行改動、可見缺陷、零依賴 | V-1 |
| 5 | `STORY-0-5` E-10（`Fx.flash_node` + 3 呼叫點 + `HeroRig.flash` 薄轉發） | 同時為 E-6 預留 choke point | V-2 |
| 6 | `STORY-0-6` `main_panels.modal_lock_active()` 補蓋 `skill_runtime.cast`（債-09） | M7／M9 都要靠它，先修再擴 | V-3 |

### 8.2 明確「現在不要開」的 Story

| Story | 等什麼 |
|---|---|
| ~~H1 48 表入库~~ **已解除（2026-12-24／25）** | ~~BLK-2（`hero_roster`，ADR-002 S-1）~~ → BLK-2 已關（§7；QA `0b7741d`）；**解禁但本波不入庫** |
| `talent_chart` 三檔拆分 | G-1（headless `_draw` 探針） |
| ~~M7 任何結算 Story~~ **已解鎖** | —（BLK-3 已收斂、BLK-4 已關） |
| ~~商店 UI~~ **已解鎖** | —（GDD R-1：商店＝可選覆蓋層，不排隊） |
| 可訪問性 UI（設定頁） | 不再被裁定阻塞（`Access` ＋ `[access]` 已由用戶裁定採納）；但它是 EPIC-7 的 Story 1，須先於其他可訪問性 Story |
| `_atlas_cache` 上界調參 | G-7（實測數字） |

---

## 9. 裁定記錄（Phase 3 提出的 3 項＋2 項規格爭議 → 用戶已裁定 4 項）

### 9.1 已裁定（2026-12-24，用戶）

| # | 原待裁定 | **裁定** | 落地動作 |
|---:|---|---|---|
| **A-2 → BLK-4** | 「點水晶」手勢 | **`C` 鍵 ＋ HUD 水晶技能按鈕**（新增 HUD 控件按鈕，觸發同一個 `crystal_active` 入口；`cast_from_click()` 保留但不綁滑鼠手勢；`crystal_hit.gd` 不建） | ADR-006 §2 D-3 已改寫：三重編碼＝徽章圖標（暫用既有 `assets/ui/talent/badge_act.png`）＋技能名文字＋冷卻環／數字；禁用態需 `disabled` **且**文字明示原因（不只變灰）。⚠ 已記實測：5 個技能節點的 `icon` 都是通用 key `skill` 而 `assets/ui/talent/skill.png` **不存在** → 技能之間目前靠文字區分，不靠圖標。**BLK-4 關閉**；殘留一格：`03-accessibility-spec.md` §4 I-09 需補 action `crystal_active` |
| **G-6／C-3／C-4** | 設定存哪裡、要不要新增 autoload | **採納 `Access` autoload ＋ `user://ui.cfg` 的 `[access]` section** | **C-19 生效**（設定一律寫 `ui.cfg`，不得進 `meta.cfg`）；`03-architecture.md` §1.2／§7.1 已補述；ADR-006 D-7 的峰值來源改為 `Access`→`Fx.flash_scale`。**G-6 關閉**；C-3／C-4 由我方核可，C-04 已改寫 |
| **C-5**（`03-accessibility-spec.md` 附錄 C） | 像素字完美 vs 工作量（92 處字號收斂） | **路線 A**：縮放只放大非像素字（Noto），像素字標籤在 125%／150% 檔**跳到最近的 12 倍數**（16→24、24→36），不追求等比例；路線 B（92 處收斂到 12/24/36）列 P2 不做 | 對工程的影響：`Access.fs()`／`fs_pixel()` 的實作按「兩套字各自縮放、像素字跳級」寫；`ui_theme.gd` 的 92 處字號**本輪不動**（路線 A 不改動既有字號）。此條屬 EPIC-7 的實作前提，不改任何既有 ADR |
| **A-3**（待 art-director 點頭，非用戶裁定） | `idle` 重複半幅要不要修 | **未裁定，工程不動**（現況 idle 週期 1.33 s；截 4 幀會變 0.67 s ＝ 2 倍速，是體感改動） | 記債 `debt-idle-cycle`；EPIC-0 的 E-9 Story **只截 dead，不碰 idle** |

### 9.2 未裁定（**0 項**：原 1 項已結案）

| # | 待裁定 | 現況 | 影響 |
|---:|---|---|---|
| ~~BLK-3~~ | ~~GDD 模態口徑矛盾~~ | **✅ 已結案**：GDD §4.4 R-1／R-2 ＋ `04-ux-spec.md` §3／§4／§5.3 落盤並提交 | **EPIC-4／EPIC-5 已解鎖**；ADR-006 D-4／I-30 按 R-1 改寫（修正 A-4）——`_on_wave_cleared`／`_on_card_picked` 完全不動，商店改由 `panel_shop`（`B`）／HUD 按鈕開 |

### 9.3 04-ux-spec §8.5 的 9 條工程邊界（U-1~U-9）→ 收進哪支 Story（2026-12-24 晚）

`design-strategist` 在 `04-ux-spec.md` §8.5 交了 9 條「轉交工程的實現邊界」，逐條給「檔案:行 ＋ 改法」。**我採納全部 9 條，不另做 GDD↔ADR 對照表**（她那節已是可執行清單，多一張對照表只會多一份要維護的鏡像）。歸屬：

| # | 內容 | 影響 | Story |
|---:|---|---|---|
| **U-1** | `hero.gd:237-239` 用全域 `Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)`，**不看事件是否被 UI 吃掉** → 點 HUD 按鈕同一幀仍揮一刀 | **新缺陷，收進不變量 I-33**；改法採「`if hud.is_pointer_over_ui(): return`」而非 `_unhandled_input` 重寫（按住連續攻擊的語義會被牽動） | **`S0-14`**（前置）→ `S4-11`／`S5-03` |
| **U-2** | `modal_lock_active()` 判定範圍須含可選覆蓋層（商店／側邊面板），`C` 鍵同列封鎖 | I-30 改寫 | `S0-06`、`S5-03` |
| **U-3** | R-UX-3 的 6 行 L4 前置守衛（白名單 6 鍵：`1`–`4`／空格／`Esc`；1.0 誤植的 `=` 已於 v1.1 移除，見 `04-ux-spec.md` §1.5 更正注、D-03） | 債-09 第二半 | `S0-06` |
| **U-4** | `_start_next_wave()` 4 個 gate 補 `shop_panel.visible` | 否則是「商店開著按空格偷開波」 | `S5-03` |
| **U-5** | `close_top_modal()` 最前補 `shop_panel.close()` | 「關模態只有一個入口」 | `S5-03` |
| **U-6** | `hud.set_boss(name, hp, max_hp, visible)` ＋ `_refresh_hud()` | 不在 M7／M9 範圍 | **`S7-09`**（新增） |
| **U-7** | `main._try_cast_active()` 單一入口（action 與按鈕同入口） | 與 D-3 本意一致，採她的命名 | `S4-11` |
| **U-8** | `Access.bind_label()`／`reset_access()`／`changed(key)` | 屬 `Access` | `S7-01` |
| **U-9** | `hud.is_pointer_over_ui()`、`hud.set_prep_mode(is_prep)` | 前者是 U-1 的必要條件 | `S0-14`、`S5-07` |

**兩條口徑改動（已落進 ADR-006 修正 A-5）**：① action 名採她的裁定 **`panel_shop`**（不是我先前提的 `open_shop`）→ `InputMap` 總數 **34 條**（既有 32 ＋ 2），另 13 條面板局部鍵明文不重映射；② 她採納我方提案的「商店呼吸高亮」並加 4 條約束（只亮一次／A-01 閃光關改靜態／非模態不擋空格／`run_gold < 最低價` 改灰階）→ 新增 `S5-07`（成本＝一個 `Tween` ＋ `hud.set_prep_mode()`）。

**另：Phase 3 的 8 份文件在 Phase 4 預製作以顯式路徑提交**（`c0b9b6c`；不含 art-director 的 `03-accessibility-spec.md` —— 她仍在改，不代她提交）。**沒有執行任何 `scripts/`／`data/`／`project.godot`／`export_presets.cfg` 的改動**。

---

## 10. 評審期內的自我更正（2 處，記錄以示不掩飾）

| # | 初版錯誤 | 更正 | 來源 |
|---:|---|---|---|
| **E-1** | ADR-006 §1.4 與本文件 R15／G-6 寫「**整個專案沒有任何 settings 儲存**」「閃光開關無處落腳」 | **錯**：`user://ui.cfg` 存在（`cover_screen.gd:7`、`cover_info_panel.gd:9`），設定頁也已有靜音鈕。錯因＝只 grep 了 `meta.gd`。已補記 `03-architecture.md` §7.1、關閉 G-6、新增 C-19、改寫 ADR-006 D-7 的設定來源 | art-director `03-accessibility-spec.md` §3.3 C-4 |
| **E-2** | 本文件 C-04 寫「不新增 autoload（維持 11 個）」，與 `03-accessibility-spec.md` 要求新增第 12 個 `Access` 直接衝突 | 改寫為「拆分與玩法改動不得新增；全專案層級變更須經 ADR——`Access` 已核可」；並在 `03-architecture.md` §1.2 寫明 `ADR-005` I-23 的「維持 11 個」是**拆分範圍內**的約束 | 同上 C-3（並由對方明寫「需 engineering-lead 補記，本文不代寫」） |

> 兩處都是**別人的文件先指出來的**，不是我自己審出來的——這正好證明 §1 那句「自評非獨立複核」的必要性。本輪 4 份文件互相對讀（3 GDD + art-bible + accessibility spec × 我的 8 份）抓出的不一致共 **3 處**（E-1、E-2、X-9 ④ 的 action 漏格），已全部落成條文或待裁定。

---

## 11. 評審簽署

| 項 | 內容 |
|---|---|
| 判定 | **CONCERNS（有條件通過）** |
| 通過的 | 03-architecture 13 章；ADR-001／003／004（無條件）；ADR-002／005／006（有條件） |
| 條件 | 4 條阻斷現況：**BLK-4 已關**、**BLK-3 已關**（GDD §4.4 ＋ `04-ux-spec.md` 落盤並提交）；**BLK-1 已開始解**（`probe_boot`、`probe_forest_seed` 跑通，4／6 待做，Sprint-1 收尾）；**BLK-2（`hero_roster`）仍待關**（需 art-director 確認 `hero_id` 表）<br>〔**本列為 Phase 3 簽署當時的快照**；**2026-12-24／25 更新**：BLK-1 已於 Sprint-1 關閉（`05-sprint-01-exit.md`）、BLK-2 已關閉（§7，QA `0b7741d`）、BLK-3／BLK-4 已關 → **4 條阻斷全關**，見 `06-sprint-02-design-review.md` §11〕 |
| 已落裁定 | A-2/BLK-4（`C` 鍵＋HUD 按鈕）、G-6/C-3/C-4（`Access` ＋ `ui.cfg[access]`，C-19 生效）、C-5（路線 A）—— 見 §9.1；BLK-3 結案（§9.2）；`04-ux-spec` 的 U-1~U-9 歸屬見 §9.3 |
| 下一次評審 | `EPIC-0` 完成後（探針跑綠）→ 重評 ADR-005 的 G-1、ADR-006 的 G-2/G-3；並複核 `S0-14`（I-33）的落地 |
| 簽署 | 程基岩（engineering-lead）· 2026-12-24 |
| 免責 | **自評，非獨立複核**。凡「通過」都是我把 ADR 對回原始碼行號得出的判斷，不是第二人驗算。真正的外部驗證是 Phase 4 的探針與 `tools/verify_asset_manifest.py` |
