# PixelLab 每日免費額度開發計畫（水晶倖存者）

- 建立：2026-12-24
-  purpose：把 PixelLab MCP 的每日免費額度穩定轉成《水晶倖存者》可用的英雄／反面小怪候選素材，避免重複生成、避免超支、避免偏離美術規範。
- 定時任務：每日 09:30（北京時間，UTC+8；在 08:00 額度補充之後執行）。
- **2026-12-24 方向更新**：英雄排程改為「**每個主題一個英雄**」，權威名冊與順序見 [theme-hero-asset-plan.md](theme-hero-asset-plan.md)。本檔 A0/B1/C4/C6/C8/C9/C11 等英雄條目分別對應 H0/H1/H3/H4/H5/H6/H8；本檔仍保留每日額度成本表、美術硬約束與 SOP，但**英雄生成順序以新計畫為準**，其餘人形小怪／守軍／首領仍按本檔佇列執行。

## 一、額度快照與成本口徑（2026-12-24 實測）

| 項目 | 數值 | 說明 |
|---|---|---|
| `subscription` | `trial` | 試用方案 |
| `credits` | `$0.00` | 無美元餘額，只能走 generation 額度 |
| `generations_total` / `used` / `remaining` | `40 / 44 / 0` | 試用 40 次已用盡，**不會補充** |
| `generations_today` | `20` | 每日免費獎勵，目前滿額 20 |
| 補充規則 | 每日 UTC 00:00（北京 08:00）`+5`，上限 `20` | 可持續預算 = **5 次／天**；閒置會累積到 20，爆發日最多一次花 20 |
| 池規則 | 兩個池**不可合併**支付單次呼叫 | 單次呼叫必須由 `generations_today` 全額負擔；目前單次上限 20 |
| `concurrent_jobs` | `0 of 1` | tier 0 同時只能跑 1 個任务；`wait_for_jobs` 釋放槽位 |
| 音效限制 | `create_music` / `create_sound_effect` 需 tier 2 | 本方案不呼叫 |

**可用成本（實測自 `search_help(tool="create_character")`）**

| 呼叫 | 成本 | 適用 |
|---|---|---|
| `create_character(mode="v3", size=88~90)` | **2 次** | 8 向人形，預算日「小怪／次要角色」 |
| `create_character(mode="v3", size=128)` | **3 次** | 8 向人形，對齊專案 128×128 基準，預算日主力 |
| `create_character(mode="v3", size=112)` | **3 次** | 同上（91–128 同價） |
| `animate_character(mode="pixminimax", 4–8 幀)` | **1 次／方向** | 單方向 idle/walk/attack 動畫 |
| `create_character_pro_flash` / `mode="pro"` | 6–25 次 | 非人形／風格鎖定；只在額度累積 ≥10 的爆發日做 |
| `create_character(mode="standard", view="oblique")` | **1 次** | 4 向斜角小樣，適合快速比稿 |

**每日預算公式**
- 常態日（補充後 `generations_today` ≤ 8）：**最多花 5 次**。 recommended：1 個 128px 8 向角色（3）＋ 1–2 段單向動畫（各 1）；或 2 個 88px 角色（2＋2）＋ 1 段動畫（1）。
- 爆發日（累積 `generations_today` ≥ 12）：最多花 `min(generations_today - 5, 15)` 次，用來做非人形生物／Boss／pro 模式風格對齊，並保留至少 5 次給隔日。
- 任何時刻若 `generations_today < 呼叫成本`，**不呼叫**、直接記錄「額度不足，跳過」並結束。

## 二、遊戲主題與美術硬約束

- 遊戲：《水晶倖存者》（Crystal Survivors）— Godot 4.7，2D 等角斜角 2.5D 守塔 × 生存肉鴿。
- 目前唯一可玩主題：**現代森林（`modern_forest`，1.0）**；後續路線見 `design/theme-roadmap.md`：街道 1.1 → 公司 1.2 → 古代 2.0 → 玄幻 3.0 → 魔法 4.0 → 科技 5.0 → 魔界 6.0 → 神界 7.0 → 混亂界 8.0。
- 全域色票：夜幕藍灰 `#17212B`、石板藍 `#34434B`、苔蘚綠 `#52624E`、冷青 `#4D8280`、水晶冰藍 `#A5D7D8`、舊金 `#B79A60`、英雄暖棕紅 `#A9654E`；元素色低飽和、控制面積。
- 鏡頭／畫法：高精度像素畫、等角斜角 2.5D、8 向原畫（禁鏡像補向）、左上 315° 冷主光、選擇性深藍灰輪廓、真透明 RGBA、有限色板（角色／敵人 ≤72 色）、1:1 原生像素格、最多 1–2px 貼地陰影、眼睛 6 層。
- **每次生成提示詞前必須先讀**：`design/art-gen-defect-ledger.md`（未解決 D-08~D-16）＋ `design/art-prompt-guardrails.md`（通用正向護欄＋通用反向詞＋分類附加禁止），整段貼在提示詞最前。
- **出圖後必須做**：下載預覽／rotations，跑 `tools/review_wolf.py` 或同口徑量化檢查，在 `design/pixellab-daily-log.md` 回填結果與缺陷；不合格只留候選、不進 `assets/`。
- 現有 PixelLab 帳號角色（勿重複）：`ForestWolf`（4dir 112×72）、`HeroGreenCoat`、`HeroGreenCoat_v2`（8dir 128×128，綠外套持劍女主）、`Use the uploaded image as the exact character refe...`。~~新角色以 `HeroGreenCoat_v2` 為風格錨點描述一致的像素密度、色階與光向。~~ **【已替換 2026-12-24】** 風格錨點改為**已入庫的 H0 赤瞳戰猴 48 表**（`assets/sprites/hero_<action>_<DIR>.png`，角色 `91079600-206e-472a-a4ce-df09cc9e82c2`，`design/reference/pixellab_daily/2026-12-24_shadow_monkey_king_a0/`）；`HeroGreenCoat`／`HeroGreenCoat_v2` 為 2026-12-24 退役的 v1 造型，**不得再作為新角色的風格錨點**（`docs/studio/02-art-bible-v2.md` §1.8）。
- 入庫規則：所有 PixelLab 產出先放 `design/reference/pixellab_daily/<YYYY-MM-DD>_<slug>/`，通過驗收才由人工／後續任務複製到 `assets/sprites/` 並在 `design/art-asset-register.md` 登記來源／授權／生成 ID。

### 用戶參考圖轉譯備註：A0 赤瞳戰猴（2026-12-24）

- 原圖：`design/reference/hero_concepts/08_shadow_monkey_king.jpg`（用戶提供，**僅內部造型參考**，來源／授權未說明，不得裁切、描圖或直接入 `assets/`）。
- 可借造型語言：尖刺黑鬃與額冠、雙條飄帶紅披帛、舊金肩甲／腰甲／護腕分件、深紅破布戰裙、獸首腰飾、長棍（金箍棒式兩端刻紋）、猴尾、赤紅銳眼（須補 6 層眼：眼眶／暖白眼白／帶深淺虹膜／瞳孔／冷白高光／下睑反光）。
- 必須轉譯：白底厚塗 → 真透明 RGBA 高精度像素畫；平滑打光 → 深藍灰／石板藍／苔蘚綠主色＋舊金與英雄暖棕紅局部焦點＋左上 315° 冷主光＋離散色階；等角斜角 2.5D、8 向全原畫、有限色板 ≤72 色、1–2px 貼地陰影；**不加勝利姿閃光／小圖放大／棋盤假透明／角標水印**。
- 提示詞策略：常態日走 `mode="v3"` 純文字描述（3 次），把上述造型要素逐條寫入；爆發日可用 `mode="pro"` + `concept_image_url` 指向此圖做概念轉譯（10–25 次，需累積額度 ≥15）。

## 三、每日開發輪替佇列（依版本與缺口排序）

> 每次任務取「狀態 = 待辦」的第一項；完成（不論 PASS 或候選不合格）更新狀態與 PixelLab ID，避免重複。
> 森林 8 種小怪與巨角鹿王已有 40 張橫排表接入（`design/forest-enemies-pack-acceptance.md`），佇列中的森林生物是**高品質替換候選**，不是缺表補洞。

### 批次 A：現代森林 1.0（P0/P1 人形缺口）

| # | 角色／敵人 | 類型 | 對應專案缺口 | 建議規格 | 狀態 |
|---|---|---|---|---|---|
| **A0** | **赤瞳戰猴／暗影猴王（Shadow Monkey King）** | **英雄（主題限定候選，用戶 2026-12-24 提供参考圖）** | 新英雄候選；造型見 `design/reference/hero_concepts/08_shadow_monkey_king.jpg` | v3 128px 8dir，3 次＋walk 1 次／方向；爆發日可用 `mode="pro", concept_image_url` 做概念轉譯 | **已入庫並接入遊戲**（ID `91079600-206e-472a-a4ce-df09cc9e82c2`；8/8 向 walk，其中 SW 為本地運動場派生臨時幀，待額度恢復換 PixelLab 原生幀；`tools/build_pixellab_hero_a0.py` 生成 6 動作×8 向，`hero.gd` `PIXELLAB_HERO_SKIN=true` 停用舊裝扮覆蓋層；舊圖備份 `assets/sprites/_backup_hero_v1/`） |
| A1 | 守軍弓手（Forest Guard Archer） | 英雄／友軍 | `art-asset-register.md` P1 守軍職業 | v3 128px 8dir，3 次＋walk 1 次 | **候選已生成（2026-12-25）**：ID `02458423-f0cd-4078-93c8-18894c21b211`，8 向 128px 全原畫＋`A1_walk_south`（合格候選）＋`A1_idle_south`（不合格：重繪噪點無呼吸）；路徑 `design/reference/pixellab_daily/2026-12-25_forest_guard_archer_a1/`；**待人工驗收**，精修項：弓改木質長弓且握把居中（D-05）、描邊偏純黑（近黑 12–21%）、idle 重抽；未寫入 `assets/` |
| A2 | 守軍槍兵（Forest Guard Spearman） | 英雄／友軍 | 同上 | v3 128px 8dir，3 次＋idle 1 次 | 待辦 |
| A3 | 森林限定英雄：藤弓遊俠（Vinebow Ranger） | 英雄 | 主題限定英雄候選 | v3 128px 8dir，3 次 | 待辦 |
| A4 | 森林限定英雄：苔甲守衛（Mossguard Warden） | 英雄 | 主題限定英雄候選 | v3 128px 8dir，3 次 | 待辦 |
| A5 | 森林人形反派：盜獵者斥候（Poacher Scout） | 反面小怪 | 森林人形敵補充 | v3 88px 8dir，2 次＋walk 1 次 | 待辦 |
| A6 | 森林人形反派：腐化德魯伊（Blighted Druid） | 反面小怪／精英 | 森林人形敵補充 | v3 128px 8dir，3 次 | 待辦 |

### 批次 B：街道 1.1（現代世界）

| # | 角色／敵人 | 類型 | 建議規格 | 狀態 |
|---|---|---|---|---|
| B1 | 街道限定英雄：街區巡防員（Block Patrol） | 英雄 | v3 128px 8dir，3 次 | 待辦 |
| B2 | 反面小怪：路障暴徒（Barricade Bruiser） | 人形小怪 | v3 88px 8dir，2 次 | 待辦 |
| B3 | 反面小怪：幫派投擲手（Rooftop Thrower） | 人形小怪 | v3 88px 8dir，2 次 | 待辦 |
| B4 | 街道首領：黑幫老大（Syndicate Boss） | 首領 | v3 128px 8dir，3 次 | 待辦 |

### 批次 C：公司 1.2／古代 2.0／玄幻～混亂（後續主題，按版本遞進）

| # | 角色／敵人 | 類型 | 主題 | 建議規格 | 狀態 |
|---|---|---|---|---|---|
| C1 | 企業安保機甲兵（Corp Security Trooper） | 人形小怪 | 公司 1.2 | v3 88px 8dir，2 次 | 待辦 |
| C2 | 資料駭客（Data Hacker） | 人形小怪 | 公司 1.2 | v3 88px 8dir，2 次 | 待辦 |
| C3 | 機械 CEO（Cybernetic CEO） | 首領 | 公司 1.2 | v3 128px 8dir，3 次 | 待辦 |
| C4 | 城防長兵甲士（Ancient Halberdier） | 英雄 | 古代 2.0 | v3 128px 8dir，3 次 | 待辦 |
| C5 | 攻城弓兵（Siege Archer） | 人形小怪 | 古代 2.0 | v3 88px 8dir，2 次 | 待辦 |
| C6 | 護山弟子（Sect Disciple） | 英雄 | 玄幻 3.0 | v3 128px 8dir，3 次 | 待辦 |
| C7 | 符陣法師（Rune Array Mage） | 人形小怪 | 玄幻 3.0 | v3 88px 8dir，2 次 | 待辦 |
| C8 | 奧術法師（Arcane Magus） | 英雄 | 魔法 4.0 | v3 128px 8dir，3 次 | 待辦 |
| C9 | 機甲維修技師（Mech Tech） | 英雄 | 科技 5.0 | v3 128px 8dir，3 次 | 待辦 |
| C10 | 深淵契約者（Abyss Warlock） | 人形小怪 | 魔界 6.0 | v3 88px 8dir，2 次 | 待辦 |
| C11 | 天界聖裁騎士（Celestial Paladin） | 英雄 | 神界 7.0 | v3 128px 8dir，3 次 | 待辦 |
| C12 | 裂隙混種戰士（Rift Chimera Warrior） | 人形小怪 | 混亂界 8.0 | v3 128px 8dir，3 次 | 待辦 |

### 爆發日池（僅累積額度 ≥12 時執行，非人形／風格對齊）

| # | 角色／敵人 | 對應 | 方式 | 狀態 |
|---|---|---|---|---|
| X1 | 野豬 boar（高精替換候選） | `spec-card-forest-enemies.md` | `create_character_pro_flash` 或 2K 正視參考圖 → v3 + reference | 待辦 |
| X2 | 蜘蛛 spider（高精替換候選） | 同上 | 同上 | 待辦 |
| X3 | 食人花 flower（高精替換候選） | 同上 | 同上 | 待辦 |
| X4 | 巨角鹿王 boss（首領候選） | 同上 | 同上，預算 ≥10 次 | 待辦 |

## 四、每次執行 SOP

1. `get_balance()`：記錄 `generations_today`、`generations_remaining`、`credits`、 running jobs。不足或無池可付 → 寫日誌並停止。
2. 讀本檔挑第一個「待辦」；若該項所需成本 > 可用額度，換下一個可負擔項，或改做已生成角色的 `animate_character`（1 次／方向）。
3. 依 `art-direction.md`＋`art-gen-defect-ledger.md`＋`art-prompt-guardrails.md` 組英文提示詞：主體描述 + 通用正向護欄 + 通用反向詞 + 分類附加禁止 + `view="low top-down"`、`mode="v3"`、`size=128/88`、`outline="selective outline"`、`detail="high detail"`、`name`。
4. `create_character(...)` → 拿 character_id → `wait_for_jobs(timeout_seconds≤45)`（若逾時就先記 ID 第二天再 `get_character` 收取，不阻塞）→ `get_character(character_id, include_preview=false)` 確認完成。
5. 若當日尚有 1–2 次額度：對新建角色做 `animate_character`（`mode="pixminimax"`、4–8 幀、1 方向）補 idle 或 walk。
6. 建立 `design/reference/pixellab_daily/<YYYY-MM-DD>_<slug>/`，存 `metadata.json`（角色 ID、提示詞、成本、額度前後、授權）並用 `curl` 下載 rotations／預覽 PNG 做目視與量化評審。
7. 更新本檔該列狀態（候選已生成／已驗收 PASS／不合格退件）與 `design/pixellab-daily-log.md`（追加，不覆寫）。
8. 不自动改寫 `assets/`、不自动改 Godot 場景或戰鬥數值；素材接入需人工驗收後另行處理。

## 五、日誌

見 [`pixellab-daily-log.md`](pixellab-daily-log.md)（append-only）。
