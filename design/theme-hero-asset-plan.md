# 每主題一英雄｜素材總計畫（水晶倖存者）

- 建立：2026-12-24
- 性質：**本檔為英雄素材的唯一權威排程**；與 [theme-roadmap.md](theme-roadmap.md)（主題版本）、[art-direction.md](art-direction.md)（美術硬約束）、[pixellab-daily-plan.md](pixellab-daily-plan.md)（每日額度 SOP）配套。三者衝突時，以本檔的英雄名冊與順序為準，額度口徑以 `pixellab-daily-plan.md` 為準。
- 觸發決策：用戶 2026-12-24 指示「現在工具多，繼續把素材進行下去；原本的素材有點差可以去掉；做個計畫，**每個主題一個英雄**那種素材進行下去」。

---

## 一、方向調整（與舊方案的差異）

| 項 | 舊方案（已退役） | 新方案（本計畫） |
|---|---|---|
| 英雄數量 | 1 名跨主題主線英雄（綠外套持劍女戰士）＋ 8 槽 × 5 基底裝扮覆蓋層 | **10 個主題各 1 名專屬英雄**，英雄自帶主題造型、武器與配色 |
| 工程量 | 3,168 張裝扮／武器圖層 + 384 張 v1 裝扮 + 48 張無劍底板 | 每名英雄 48 張 8 向 6 動作表；不再維護 8 槽換裝貼圖 |
| 美術投入 | 分散在大量通用換裝件 | 集中在 10 名英雄的剪影、8 向原畫與專屬動效 |
| 退役處理 | 已歸檔至 `_archive/2026-12-24_hero_v1_retire/`（2,067 PNG / 43.20 MiB，含 `.import` 4,086 檔） | `scripts/hero.gd` `PIXELLAB_HERO_SKIN := true` 停用舊覆蓋層；Godot headless 匯入零錯誤 |

> 主線英雄的跨主題等級／天賦／裝備**數值**仍共用（`hero.gd`、`meta.gd` 不變）；本計畫只替換「外觀與英雄名冊」，不複製玩法程式。後續接入主題選擇時，`ThemePack.hero_roster` 指向對應主題英雄即可。

---

## 二、工具能力與額度實測（2026-12-24 11:00）

| 工具 | 目前狀態 | 能做什麼 | 不能做什麼／限制 |
|---|---|---|---|
| **PixelLab MCP** | `trial`，`credits=$0`，`generations_used=64/40`、`remaining=0`，**無 `generations_today`** | `create_character(v3,128,8dir)` 3 次／角色；`animate_character(pixminimax)` 1 次／方向；`image_to_pixelart` 1 次 | 目前無法呼叫任何生成；每日 +5（北京 08:00，上限 20）恢復後可持續 5 次／天；並發 1；music/SFX 需 tier 2 |
| **ImageGen（Hy Image 3.5 等 5 模型）** | **可用**，按張計費（約 5–10 credits／張） | 每主題 1 張高張力英雄概念設定圖／立繪，作為 8 向像素化的造型錨點 | 非原生透明、非像素畫，不可直接進 `assets/sprites/`；生成前須告知用戶額度消耗 |
| **retrodiffusion MCP** | 已寫入 `mcp.json` 並完成 OAuth；**本會話工具表已凍結，未在當前工具列可見**；11:31 實測本機 OAuth `accessToken` 已於 10:55:09 過期且無 refresh token，端點無授權回 401 | 55 個像素／復古生成工具，可作為 8 向原畫的並行渠道 | 需**新開對話**才會熱載入 `mcp__retrodiffusion__*`；401 時須重新 OAuth 或改填靜態 `rdpk-api-key`；H1 開跑包見 `design/heroes/modern_street/block_patrol/retrodiffusion-brief.md` |
| **spritecook MCP** | `mcp.json` 中 `disabled: true` | 待評估 | 需先啟用並授權 |
| **game-asset-studio MCP** | Dashboard `127.0.0.1:8190` 拒絕連線 | Docker +  models 就緒後可做本地批量後處理／重繪 | 需先啟動 `Start-Studio.cmd` 或 `docker compose up -d` 並安裝模型 |
| **本地工具鏈（免費）** | **可用** | `tools/build_pixellab_hero_a0.py`（48 表組裝）、`tools/derive_a0_sw_walk.py`（運動場派生）、`tools/review_*.py`（量化 QA）、`tools/audit_project.py`（引用體檢） | 只做組裝／派生／驗收，不產出新的原畫造型 |

**結論**：短期主力 = **ImageGen Concept → PixelLab 8 向原畫（等每日額度）→ 本地組裝與 QA**；retrodiffusion 在下一個對話加入後做並行加速。任何「工具已配置」都不等於「現在有額度」，每次執行前必查 `get_balance()`。

---

## 三、十大主題英雄名冊（一主題一英雄）

全員共用：8 向原畫（S/SE/E/NE/N/NW/W/SW，**禁鏡像補向**）、128×128 原生像素格、≤72 色、真透明 RGBA、左上 315° 冷主光、深藍灰選擇性輪廓、1–2px 貼地陰影、6 層眼睛。每位只用**一個主題辨識色**做局部焦點，其餘落於全域色票（夜幕藍灰 `#17212B`、石板藍 `#34434B`、苔蘚綠 `#52624E`、冷青 `#4D8280`、水晶冰藍 `#A5D7D8`、舊金 `#B79A60`、英雄暖棕紅 `#A9654E`）。

| # | 版本／主題 | 英雄代號 | 定位／武器 | 剪影與造型要點 | 辨識色 | 現況 |
|---|---|---|---|---|---|---|
| **H0** | 1.0 現代·森林 | **赤瞳戰猴／暗影猴王**（Shadow Monkey King） | 近戰／兩端刻紋長棍 | 尖刺黑鬃與額冠、雙條紅披帛、舊金肩甲／腰甲、深紅破布戰裙、猴尾、赤紅銳眼 | 英雄暖棕紅 + 舊金 | **已入庫並接入**（A0，8/8 向 walk；SW 為本地派生幀，待 PixelLab 原生覆蓋；idle 呼吸／attack 專用動畫待補） |
| **H1** | 1.1 現代·街道 | **街區巡防員／霓虹盾衛**（Block Patrol） | 坦克近戰／防暴盾 + 電擊警棍 | 深藍巡防夾克、反光條、肩燈、半面防暴盔、重型盾牌；斷電街角的秩序象徵 | 警示琥珀 | 待辦（原 B1） |
| **H2** | 1.2 現代·公司 | **資料獵手／企業清道夫**（Data Reaper） | 敏捷遠程／資料刃 + 伴飛無人機 | 白灰企業外骨骼西裝、領口冷青終端、單側義臂、攜帶資料切片刃 | 訊號冷青白 | 待辦（原 C2 升格） |
| **H3** | 2.0 古代 | **龍脈戍衛／城防長兵甲士**（Ancient Halberdier） | 長兵控制／戟 + 軍陣小盾 | 青銅札甲、赤纓頭盔、護肩獸面、旗鼓元素背飾 | 舊金 + 朱砂點綴 | 待辦（原 C4） |
| **H4** | 3.0 玄幻 | **護山弟子／劍冢行者**（Sect Disciple） | 劍氣／符陣法器 | 青白道袍、束袖、靈玉腰佩、背負劍匣、符火卷雲紋 | 翡翠青 + 符火金 | 待辦（原 C6） |
| **H5** | 4.0 魔法 | **星隕詠者／奧術法師**（Arcane Magus） | 元素陣／星紋法杖 | 深靛紫星紋長袍、寬檐尖帽、冰藍法核肩飾、浮空符文書 | 冰藍 + 靛紫 | 待辦（原 C8） |
| **H6** | 5.0 科技 | **焊火技師／機甲維修官**（Mech Tech） | 護盾支援／脈衝焊槍 | 橙黃耐磨工裝、外骨骼鎧臂、背載維修機械臂、護目鏡 | 警示暖橙 + 電光青 | 待辦（原 C9） |
| **H7** | 6.0 魔界 | **赤契劍士／深淵契約者**（Abyss Warlock） | 高風險輸出／邪刃 + 契約代價 | 骨甲肩刺、暗紅契約烙紋、破碎披風、雙色異瞳 | 暗紅 + 紫黑 | 待辦（原 C10 升格） |
| **H8** | 7.0 神界 | **天界聖裁騎士**（Celestial Paladin） | 聖裁／祝福復生 | 白金聖鎧、象牙白披風、光翼碎片、聖印巨劍 | 柔金 + 象牙白 | 待辦（原 C11） |
| **H9** | 8.0 混亂界 | **多相守晶者／裂隙混種戰士**（Rift Chimera Warrior） | 複合元素／變異雙武器 | 跨主題拼合鎧甲（old-gold + 骨甲 + 機械臂）、裂縫發光紋、不對稱雙肩 | 冰藍 + 暗紅（複合） | 待辦（原 C12 升格） |

> 命名／造型可在該主題 Concept 階段微調，但**每個主題最多 1 名可玩英雄**這條不變；其餘人形角色（守軍弓手／槍兵、人形小怪、首領）仍按 `pixellab-daily-plan.md` 的 A/B/C 佇列排在英雄之後。

---

## 四、單名英雄交付規格（H0 已驗證的既定口徑）

每個英雄一個資料夾 `design/heroes/<theme_id>/<slug>/`：

| 檔案 | 規格 | 用途 |
|---|---|---|
| `concept.png` | ImageGen 2K，低角度高張力全身設定圖，不透明 | 造型錨點／立繪母版，不進 `assets/sprites/` |
| `prompt.md` | 英文提示詞 + 通用正向護欄 + 反向詞（`art-prompt-guardrails.md`） | 可重跑／換工具復現 |
| `rotations/<dir>.png` ×8 | 128×128，8 向全原畫，真透明 RGBA，≤72 色 | 8 向靜幀 |
| `anim/<slug>_walk_<dir>/f1..f8.png` ×8 | pixminimax 8 幀，與 rotations 同畫布 | 原生行走 |
| `metadata.json` | 工具、生成 ID、成本、額度前後、授權／來源 | 溯源與授權表 |
| `QA.json` + `contact_8dir.png` | 色數、透明率、8 向姿態各異、眼睛層數、無棋盤／角標／大陰影 | 入庫門檻 |

**入庫產物**（`tools/build_pixellab_hero_a0.py` 泛化後一鍵生成）：`assets/sprites/hero_<action>_<FACING>.png`，6 動作 × 8 向 = **48 張**，每張 4096×576（8 幀 @ 512×576、4× NEAREST、基線 y=518）。`walk` 為原生 8 向；`idle / attack / attack_wave / hurt / dead` 先由靜幀＋運動場派生（與 H0 同口徑），額度充裕時逐項換原生。

**QA 硬門檻**（任一不過只留候選，不進 `assets/`）：
1. 色數 ≤72、真透明、無半透明抗鋸齒邊、無棋盤假透明／角標／水印。
2. 8 向全原畫且剪影／姿態各異；不得鏡像補向（與 `art-direction.md` §「骨架與輸出規格」舊句衝突時以本條為準）。
3. 武器持握與慣用手在 8 向一致；腳底基線對齊；陰影 1–2px。
4. 128px 原生格下眼睛可辨 6 層（眼眶／眼白／深淺虹膜／瞳孔／冷白高光／下瞼反光）。
5. 合成進 Godot 實機畫面，與地形／敵人／水晶像素密度一致，無叠影。

---

## 五、工具路由與額度排程

### 5.1 單名英雄成本（以 PixelLab 為例）

| 階段 | 呼叫 | 次數 |
|---|---|---:|
| 8 向原畫 | `create_character(mode="v3", size=128, n_directions=8)` | 3 |
| 8 向原生 walk | `animate_character(mode="pixminimax", directions=8)` | 8 |
| **全原生合計** | | **11 次 ≈ 2.2 天**（每日 +5） |
| **精簡版（S/SE 原生 walk + 6 向派生）** | 3 + 2 | **5 次 = 1 天** |

> 每日 09:30 定時任務（ID `0b8bccc8-3e10-4619-979d-5ef4188d2a79`）在 08:00 補額後執行。建議節奏：**第 1 天 3 次出 8 向原畫並立即組裝 48 表入庫（可玩）→ 第 2 天 5 次補 walk（S/SE/E/W）→ 第 3 天 3 次補斜向 walk**，讓「每 1–2 天就有一名可玩主題英雄」而不是等 11 次才交貨。

### 5.2 每次執行 SOP

1. `get_balance()`：若無可用池 → 不呼叫生成，改做本地組裝／QA／文件，並記日誌。
2. 依第六節佇列取第一個「待辦」英雄；先確認 `design/heroes/<theme_id>/` 尚無同等候選。
3. 若 ImageGen 可用且該英雄尚無 `concept.png`：先告知用戶額度消耗，生成 1 張概念圖（1 張即可，不反覆抽卡）。
4. 組英文提示詞：主體描述 + `art-direction.md` 色票／光向 + `art-prompt-guardrails.md` 通用正向／反向 + `art-gen-defect-ledger.md` 未解缺陷；呼叫 `create_character`。
5. `wait_for_jobs` → `get_character` → 下載 rotations／preview → 跑量化 QA。
6. 合格：跑 `tools/build_pixellab_hero_a0.py`（泛化版）輸出 48 表 → 更新 `design/art-asset-register.md`、`design/assets-inventory.md`、本檔佇列狀態與 `design/pixellab-daily-log.md`。
7. 不合格：只留 `design/heroes/...` 候選，不進 `assets/`，記缺陷後重抽下一次。

---

## 六、優先佇列與進度

| 順序 | 英雄 | 前置依賴 | 狀態 | 下一步 |
|---:|---|---|---|---|
| 1 | **H0 森林 · 赤瞳戰猴** | 已完成 | **入庫接入** | 額度恢復後補 SW 原生 walk（覆蓋 `derive_a0_sw_walk.py` 派生幀）、idle 呼吸、attack 專用 |
| 2 | **H1 街道 · 街區巡防員** | H0 驗收口徑 | **概念 PASS**（`design/heroes/modern_street/block_patrol/H1_block_patrol.png`） | 額度恢復後以 `concept_image_url` 做 8 向 128px 原畫 → 48 表入庫 |
| 3 | **H2 公司 · 資料獵手** | H1 | 待辦 | 同上 |
| 4 | **H3 古代 · 龍脈戍衛** | 2.0 主題資料 | 待辦 | 同上 |
| 5 | **H4 玄幻 · 護山弟子** | H3 | 待辦 | 同上 |
| 6 | **H5 魔法 · 星隕詠者** | H4 | 待辦 | 同上 |
| 7 | **H6 科技 · 焊火技師** | H5 | 待辦 | 同上 |
| 8 | **H7 魔界 · 赤契劍士** | H6 | 待辦 | 同上 |
| 9 | **H8 神界 · 天界聖裁騎士** | H7 | 待辦 | 同上 |
| 10 | **H9 混亂界 · 多相守晶者** | H8 | 待辦 | 同上 |

> 森林以外主題的地形／敵人／水晶／兵營尚未資料化（`theme-roadmap.md` §程式落地進度），英雄素材可**先行製作入庫**，待各主題版本啟用時直接掛載；不提前改寫戰鬥程式。

---

## 七、舊素材退役與文件同步

- 歸檔：`_archive/2026-12-24_hero_v1_retire/MANIFEST.md`（含 `.gdignore`，`export_presets.cfg` 已排除 `_archive/*`）。
- 保留：`assets/sprites/hero_*`（48 張 A0 現行表）、`body_*`／`weapon_r_*`（78 張分件回退，避免新英雄圖集不全時崩潰）、全部敵人表。
- 驗證：`python tools/audit_project.py` 重跑完成；`godot --headless --path . --quit` 匯入零錯誤。
- 同步文件：`design/assets-inventory.md`（§1 `assets/sprites` 行、§5 退役）、`design/art-asset-register.md`、`design/README.md`（新增本檔索引）、`README.md`（英雄素材入口）、`design/pixellab-daily-plan.md`（佇列對齊本名冊）。

---

## 八、日誌與覆核

- 英雄逐名生成紀錄追加至 `design/pixellab-daily-log.md`（append-only）。
- 额度／工具能力變動時更新本檔第二節，不覆寫歷史實測。
- 每完成 1 名英雄，在 `design/art-asset-register.md` 補「來源／工具／生成 ID／授權／接入狀態」一行。
