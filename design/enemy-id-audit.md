# 敵人 ID 對帳：`enemy.gd` / `wave_manager.gd` vs 美術包

- 日期：2026-12-16
- 緣由：英雄水晶評審 S6 遗留項「4 種敵人 ID 是否與 enemy.gd 一致」。
- 口徑：工程權威映射 = `scripts/wave_manager.gd` 的 `ENEMY_KIND_BY_ID`（字符串 ID → 整數 kind）；美術包 = `.tmp_art_review/art_delivery/enemies/manifest.json` 的 9 個 key。

---

## S1 結論：對不上，9 個只中 4 個。

**但先釐清嚴重性等級**：當前 `enemy.gd::_look()` 用的是 3 張佔位圖（`Art.GRUNT/SAPPER/ELITE`）+ `modulate` 染色，**完全沒有按 ID 載入美術**。所以 ID 不匹配現在**不會報錯、不影響目前遊戲**——它是「將來正式接入時會全部對不上」的隱患，不是線上 bug。

風險分級：接圖前必須先建立映射，否則要用時會出現「圖有了但找不到對應敵人」或「敵人在但沒圖」。這是在浪費那批（已退貨的）圖之前就该锁死的對帳，因为重出指令也要带正确 ID。

---

## S2 權威口徑（工程側）

`wave_manager.gd` 定義 9 個字符串 ID → 整數 kind，`campaign.json` 實際全部用到：

| 字符串 ID | kind 常量 | 數值 | 行為類 | 抗性等值（enemy.gd） | campaign.json 出現次數 |
|---|---|---|---|---|---|
| `wolf` | WOLF | 0 | walker | 雷弱/毒抗 | 25 |
| `boar` | BOAR | 1 | charger | 火弱/風抗 | 23 |
| `bison` | BISON | 2 | walker(打塔) | 毒弱/冰抗 | 15 |
| `swarm` | SWARM | 3 | walker | 火弱/毒免疫 | 18 |
| `spider` | SPIDER | 4 | spider(吐網) | 光弱/毒抗 | 14 |
| `centipede` | CENTIPEDE | 5 | walker(血少加速) | 冰弱/雷抗 | 13 |
| `flower` | FLOWER | 6 | siege(遠程) | 火弱/毒抗 | 16 |
| `vine` | VINE | 7 | siege(拉人) | 火弱/冰抗 | 10 |
| `boss` | BOSS | 8 | charger(召狼) | 毒暗弱/火冰抗 | 1(突襲)+1 |

**這 9 個就是工程唯一認識的 ID。** 任何其他字符串在 `ENEMY_KIND_BY_ID` 裡查不到 → `int(null)` 會出錯或被忽略。

---

## S3 逐項對帳

| 美術包 ID | 工程是否有 | 判定 | 處理 |
|---|---|---|---|
| `wolf` | ✅ WOLF | 匹配 | 直接用 |
| `boar` | ✅ BOAR | 匹配 | 直接用 |
| `swarm` | ✅ SWARM | 匹配 | 直接用 |
| `flower` | ✅ FLOWER | 匹配 | 直接用 |
| `boss_stag` | ⚠️ 工程是 `boss` | **名稱不符，語義相符**（鹿王=BOSS，取決於主题；工程 BOSS 是「巨角鹿王」，語義其實對） | 重新出圖時改名 `boss`，或加別名映射 |
| `thorn_stalker` | ❌ 無 | 陌生 ID | 需確認對應工程哪種；目前工程無此敵人 |
| `moss_golem` | ❌ 無 | 陌生 ID | 同上 |
| `blight_wisp` | ❌ 無 | 陌生 ID | 同上 |
| `bark_beetle` | ❌ 無 | 陌生 ID | 同上 |

### 雙向缺口

**美術有、工程沒有（4 個）**：`thorn_stalker`、`moss_golem`、`blight_wisp`、`bark_beetle` —— 工程 9 種敵人裡沒有這 4 個名字。生成方可能是按「森林主题自由發揮」另造了 4 種，而非照工程的 9 種出圖。

**工程有、美術沒有（5 個）**：`bison`、`spider`、`centipede`、`vine`、`boss`（後者以 `boss_stag` 名義存在但名字不符）—— 這 5 種正式上線時無圖可用。

---

## S4 根因與建議

**根因**：目前 `art-gen-spec-v2-hires.md` D7 只寫了「敵人 8 種 + 首領，全態逐幀」，**沒有把 9 個精確 ID 寫死**，也沒說「manifest key 必須等於 `ENEMY_KIND_BY_ID` 的 key」。生成方於是自由命名了 4 個。這和之前噪點問題同源——**規格沒寫死的東西，生成方就會自由發揮**。

**建議（三選一，需你拍板）**：

| 方案 | 做法 | 代價 | 適用 |
|---|---|---|---|
| A. 圖就工程 ID（推薦） | 重出指令把 9 個 ID 寫死，去掉 4 個陌生 ID，補齊 bison/spider/centipede/vine/boss | 4 張陌生圖作廢，要重出 5 種 | 想讓美術和現有玩法一一對應，不多不少 |
| B. 工程就圖 | 把 4 個陌生 ID 加進 `ENEMY_KIND_BY_ID` + 新增敌人 kind + campaign 配置 | 要改 GDScript/數據、加 4 種敵人行為 | 你想要 4 種新敵人（題材更豐富） |
| C. 混合 | 保留 4 張陌生圖當「新敵人候補」，同時補 5 種缺失的 | 工作量最大，但題材最全 | 全量複雜路線、來者不拒 |

**我的建議是 A**：因為 mested 4 種（thorn_stalker 等）和工程 9 種的行為/抗性/波次配置都沒對上，等於凭空多出 4 個沒有邏輯的殼；而工程真正缺的 5 種才是波次裡天天出現的。把 ID 寫死進規格，一勞永逸。

---

## S5 已做的防呆（不需你操作）

已在 `art-gen-spec-v2-hires.md` 的 D7 補上「ID 必須精确等於 `ENEMY_KIND_BY_ID` 的 9 個 key」的條文，並要求 manifest key 逐字匹配——下一包重出就不會再自由命名。（見同文件更新記錄）

---

銀橙AI出品，官網 https://yinchengai.cn/，回饋郵箱：yincheng@yinchengai.cn，微信公眾號：銀橙AI。
