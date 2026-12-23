# 手感節奏調校驗收報告（2026-12-23）

> 依據試玩回饋調整英雄移速、小怪移速與英雄攻擊頻率成長，並以 Godot 4.7.2 探針回歸核對。
> 對應 [difficulty-curve-acceptance.md](difficulty-curve-acceptance.md) 與 [tools/README.md](../tools/README.md)。

## 1. 需求收斂表

| 類別 | 內容 |
|---|---|
| 已明確 | ① 人物移動太快；② 小怪速度也快；③ 人物初始攻擊速度太快；④ 攻擊頻率要「初始慢、升到後期能快」 |
| 按假設補 | **【假設 H1】**「升到最後能快」指隨英雄等級（局內擊殺升級）遞增攻速，而非改技能冷卻；**【假設 H2】**「人物攻擊速度」同時涵蓋左鍵近戰與右鍵元素彈，兩者冷卻同步缩放；**【假設 H3】**為維持低頻起手的總輸出，單發傷害由 16 補償至 22（低頻高傷 → 高頻連擊） |
| 待確認 | Q1 初始攻速 3.2/s（較原 4.0 慢 20%）是否仍偏快；Q2 單發傷害 +37.5% 是否接受；Q3 英雄移速 5.4 與怪速 0.68× 的相對比例是否合手感（見 §7） |

## 2. 現狀診斷（改前）

| 項 | 原值 | 位置 |
|---|---|---|
| 英雄移速 | `9.0` world 單位/秒 | `scripts/balance.gd` `BASE.hero_speed` |
| 英雄攻速 | `4.0` 發/秒（元素彈 0.25 s/發），**不隨等級成長** | `scripts/balance.gd` `BASE.hero_fire_rate`、`scripts/hero.gd` `_wave()` |
| 英雄近戰冷卻 | 固定 `0.34` s，短於 8 幀 / 18 fps = `0.444` s 的攻擊動畫，動作被截斷 | `scripts/hero.gd` `MELEE_COOLDOWN`、`ACTION_FPS` |
| 英雄單發傷害 | `16.0` | `scripts/balance.gd` `BASE.hero_damage` |
| 敵人移速 | 狼 4.4、蜂群 5.6、野豬 2.9、蜘蛛 3.0、蜈蚣 2.6、野牛 1.9、首領 2.1（花／藤 0） | `scripts/enemy.gd` `setup()` → `_stats()` |

根因：視角放大（1.15 / 1.65）後，同一 world 位移在螢幕上的像素速度提高；疊加固定 4.0 發/秒的初始高頻射擊，形成「走位飄、出手抖」的體感。攻速沒有任何局內成長維度，後期爽感只能靠卡片／天賦百分比疊加。

## 3. 改後數值與可複算公式

| 項 | 改後 | 公式／驗算 |
|---|---|---|
| 英雄移速 | `5.4` | `9.0 × 0.60`，−40% |
| 英雄單發傷害 | `22.0` | `+37.5%`；初始 DPS `3.2 × 22 = 70.4` > 原 `4.0 × 16 = 64.0`（+10.0%） |
| 英雄初始攻速 | `3.2` 發/秒 | 元素彈冷卻 `1 / 3.2 = 0.3125` s（原 0.25 s，+25%） |
| 攻速等級曲線 | `clamp(3.2 + 0.30 × (level - 1), 3.2, 6.0)` | Lv1 `3.20`、Lv5 `4.40`、Lv10 `5.90`、Lv11+ `6.00` 封頂（初始的 **1.875×**、原基線的 **1.5×**） |
| 近戰冷卻 | `1 / fire_rate × 1.36` | Lv1 `0.425` s（原 0.34 s，+25%，且 ≥ 0.444 s 動畫時長，動作可播完整）；Lv11+ `0.227` s |
| 全怪種移速 | `move_speed × 0.68` | 統一 −32%，保留怪種相對快慢；衝鋒速度 `CHARGE_SPEED × speed` 同步下降 |

英雄各等級攻速／冷卻對照（無卡片、無天賦）：

| 等級 | 攻速（發/秒） | 元素彈間隔 | 近戰間隔 | 單發 DPS 上限 |
|---:|---:|---:|---:|---:|
| Lv1 | 3.20 | 0.313 s | 0.425 s | 70.4 |
| Lv5 | 4.40 | 0.227 s | 0.309 s | 96.8 |
| Lv10 | 5.90 | 0.169 s | 0.230 s | 129.8 |
| Lv11+ | 6.00 | 0.167 s | 0.227 s | 132.0 |

極值驗算：下界 Lv1 = `clamp(3.2, 3.2, 6.0) = 3.2`；上界 Lv≥11 = `clamp(3.2 + 0.30×10, 3.2, 6.0) = 6.0`；卡片／天賦／裝備百分比仍以 `hero_fire_rate_base()` 為基底相乘（例：Lv2 +20% 卡片 = `3.5 × 1.2 = 4.2`）。`Balance.reset_run()` 重置 `hero_level = 1`，新局回到初始節奏。

敵人移速明細（`0.68×`）：狼 2.992、蜂群 3.808、野豬 1.972、蜘蛛 2.040、蜈蚣 1.768、野牛 1.292、首領 1.428、花／藤 0。相對速度：英雄 5.400 > 蜂群 3.808 > 狼 2.992。

## 4. 程式碼改動

| 檔案 | 改動 |
|---|---|
| `scripts/balance.gd` | `BASE.hero_speed` 9.0→5.4、`hero_fire_rate` 4.0→3.2、`hero_damage` 16.0→22.0；新增 `HERO_FIRE_RATE_MIN/PER_LEVEL/MAX`、`hero_level`、`set_hero_level()`、`hero_fire_rate_base()`；`value("hero_fire_rate")` 改取等級基底；`reset_run()` 重置等級 |
| `scripts/hero.gd` | `MELEE_COOLDOWN` 常數改 `MELEE_CD_RATIO := 1.36`，`_melee()` 由 `1 / fire_rate × 1.36` 計算；`refresh_stats()` 同步 `Balance.set_hero_level(level)`；`add_xp()` 升級後即時 `refresh_stats()` |
| `scripts/enemy.gd` | 新增 `SPEED_SCALE := 0.68`，`_stats()` 內 `speed = move_speed * SPEED_SCALE` |
| `tools/pace_probe.gd/.tscn` | 新增節奏驗收探針（27 項） |
| `tools/talent_probe.gd` | 更新「熟練極意 +5%」對英雄基礎傷害的期望值 16.0→22.0 |

## 5. 回歸驗證

| 探針 | 結果 |
|---|---|
| `pace_probe` | 27 PASS / 0 FAIL（初始移速與攻速、冷卻、Lv1–60 曲線、升級即時刷新、加成疊乘、9 怪種移速） |
| `forest_smoke` | 64/64 PASS |
| `acceptance_probe` | 30 PASS / 0 FAIL / 2 SKIP |
| `talent_probe` | 88 PASS / 0 FAIL |
| `ui_probe` | 39 PASS / 0 FAIL |
| `aim_probe` | 76 PASS / 0 FAIL |
| `wolf_probe` / `wolf_actions_probe` | 27 PASS / 28 PASS |
| `full_campaign_probe` | 10 PASS / 0 FAIL（48 波完整閉環） |

除主場景首幀既有的 `affine_invert det == 0` 警告外，無新增 `SCRIPT ERROR` / Parse Error。

## 6. 難度曲線復測（調參後）

以 `tools/difficulty_curve_probe.gd/.tscn` 重跑三檔，並以 `tools/build_difficulty_report.py` 重建 `design/difficulty-curve.json` 與 `design/difficulty-curve.svg`（`enemy_stat_sync=true`；理論曲線不變：200 → 31,663 HP，158.3×）。

| 模式 | 實測波數 | 結果 | 終局水晶 HP | 選卡 | 事件 |
|---|---:|---|---:|---:|---:|
| `passive` | 35 | 失敗（R3W11） | 0.0% | 32 | — |
| `active` | 35 | 失敗（R3W11） | 0.0% | 32 | — |
| `assisted` | 48 | **通關** | 52.0% | 44 | — |

**隨機性與對照**（不可當固定勝率）：同一組 3.2→6.0 參數下先前另有 3 次 `active` 抽樣為 1 次 R3W12 崩盤、2 次通關（終局水晶 58% / 76%），即 3 次中 2 次通關；本輪第 4 次為 R3W11 崩盤，合計 2/4。作為 A/B 對照，恢復原初始攻速 4.0（固定、等級不成長）並保留本次傷害 22／移速改動時，2 次 `active` 均通關（水晶 30% / 76%）。

推論：初始攻速由 4.0 降至 3.2 後，無保底、不走位的自動操作在前兩局累積的等級／選卡优势收窄，第 3 局陡坡（R3W11–12）成為高方差點；`assisted` 半血保底與 `full_campaign_probe` 完整流程仍穩定通關，真人走位可缓解但需實測確認。若希望把 `active` 無保底波動壓回原水準，可將 `HERO_FIRE_RATE_MIN` 調回 4.0、保留 `+0.30/級` 與 6.0 封頂（見 Q1）。

## 7. 邊界與待核實

| 事項 | 影響 | 提供方 | 閉合方式 | 不閉合後果 | 當前狀態 |
|---|---|---|---|---|---|
| 真人手感（Q1–Q3） | 初始是否仍偏快、單發傷害加重是否接受 | 用戶試玩 | 進遊戲實測後回饋初始值／傷害倍率 | 只能以現有折中值交付 | 待真人覆核 |
| `active` 探針 R3 隨機波動 | 無保底、不走位自動操作 R3 抽樣 2/4 通關 | 本輪量測 | 多種子批次或真人走位覆核 | 不宣稱固定勝率（原報告已有相同邊界） | 已如實記錄 |
| 可見全螢幕 GPU 幀率 | 與離屏／headless 量測可能有差距 | 本機 | 常規視窗 profiler 採樣 | 僅沿用既有離屏量測結論 | 待覆核 |

銀橙AI出品，官網 https://yinchengai.cn/，回饋郵箱：yincheng@yinchengai.cn，微信公眾號：銀橙AI。
