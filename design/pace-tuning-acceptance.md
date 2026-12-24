# 手感節奏調校驗收報告 v2（2026-12-24）

> 依據兩輪試玩回饋重構視角縮放、移速上限、攻擊冷卻與成長通道。本版取代 2026-12-23 的 v1（3.2→6.0 等級攻速曲線）。
> 對應 [difficulty-curve-acceptance.md](difficulty-curve-acceptance.md)、[desktop-campaign-acceptance.md](desktop-campaign-acceptance.md) 與 [tools/README.md](../tools/README.md)。

## 1. 需求收斂表

| 類別 | 內容 |
|---|---|
| 已明確 | ① 地圖與人物還要再放大；② 英雄初始移速只比小怪快一點點；③ 後續有卡片能升移速；④ 等級成長只給天賦點，不直接給攻速／移速；⑤ 天賦樹可加移速，但 1 秒不能衝出半個螢幕；⑥ 初始 2 秒攻擊一次，左鍵按住／右鍵按住／連續點擊都是這個頻率；⑦ 攻速可局內升級也可局外升級；⑧ 屬性能成長，驗收目標是「前 12 波＋精英」，**不要求 2 秒一擊的火力直接閉合 48 波** |
| 按假設補 | **【假設 H1】**「精英」指第 2 局第 6 波（R2W06）**清場後**觸發的「巨角鹿王」**首領突襲**（`boss_ambush` 不算波次；工程無獨立「精英」怪種，僅 `Enemy.BOSS=8` 一個首領類，另第 4 局第 12 波 R4W12 常規波次內含 `boss×1` 終局首領）；**【假設 H2】**「等級成長只給天賦點」指移除等級對攻速／移速／傷害的直接加成，局外等級經 `Meta.award_hero_xp()` 只發 `hero_points`，局內等級只回血；**【假設 H3】**不移速硬上限以 1024×768 視口、zoom 2.15 為保守基準，確保所有常見視口都不越半屏 |

## 2. 改前診斷（v1 交付值）

| 項 | v1 值 | 問題 |
|---|---|---|
| 開局／跟隨縮放 | `1.15` / `1.65` | 人物與地圖仍偏小 |
| 英雄移速 | `5.4` | 比最快小怪蜂群 `3.808` 快 41.8%，走位仍飄 |
| 英雄攻速 | `3.2 + 0.30×(Lv−1)`，上限 `6.0` | 等級直接給攻速；左右鍵冷卻倍率不同（`1.36×`）且各自獨立，連點／左右交替可變相提高頻率 |
| 單發傷害 | `22.0` | 為支撐 48 波閉合而反覆上調補償 |

## 3. 改後數值與可複算公式

| 項 | v2 值 | 公式／驗算 |
|---|---|---|
| 全景／跟隨縮放 | **`1.45` / `2.15`** | `CameraRig` 常數與 `forest_map.json` 同步；configure clamp 上限放寬至 `2.5` |
| 英雄初始移速 | **`4.0`** | 最快小怪蜂群 `5.6 × 0.68 = 3.808`，英雄快 `+5.0%`（「快一點點」），狼 `2.992` |
| 移速硬上限 | **`5.2`** | `Balance.value("hero_speed")` 一律 `minf(..., 5.2)`；卡片／天賦／裝備全疊也不突破 |
| 英雄初始攻速 | **`0.5` 發/秒** | 初始冷卻 `1 / 0.5 = 2.000` s；左右鍵共用 `_attack_cd` |
| 攻速硬上限 | **`3.0` 發/秒** | 最快 `0.333` s/次，需局內卡片＋局外天賦疊加才達得到 |
| 單發傷害 | **`48.0`** | 初始 `0.5 × 48 = 24` DPS（元素彈）／`38.4` DPS（近戰 ×1.6）；**刻意不為 48 波補償**，靠雙通道成長 |
| 等級屬性 | **無直接加成** | 移除 `Balance.hero_level`、`set_hero_level()`、`hero_fire_rate_base()`、`MELEE_CD_RATIO` 與 `hero.gd` 的 `+(level−1)×4/5`；`Meta.award_hero_xp()` 仍只給天賦點 |

### 3.1 「1 秒不衝出半屏」幾何驗算

等角水平方向（D/A 鍵）`Iso.wasd_to_world(false,false,false,true).normalized()` 經 `Iso.to_screen()` 得 **45.2548 場景 px / world 單位**。上限 `5.2` 對應 1 秒 **235.3 場景 px**：

| 視口寬 | zoom 2.15 半屏 | 1s 位移／半屏 | 1s 位移／全屏 |
|---:|---:|---:|---:|
| 1024 px | 238.1 px | 98.8%（未越界） | 49.4% |
| 1280 px | 297.7 px | 79.0% | 39.6% |

取 1024 為保守基準，常見桌面視口下 1 秒都不會衝出半個螢幕。

### 3.2 雙通道屬性成長

| 通道 | 移速 | 攻速 | 傷害 |
|---|---|---|---|
| 局內（卡片／事件／裝備） | `fleet` +10%、`gale`（新增 tier 1）+15%；事件 `hero_speed` +6%~8%；裝備 `move_speed` 詞條 | `swift` +12%、`storm` +20%；事件 `hero_fire_rate` +15%；裝備 `attack_speed` 詞條 | `sharp` +15%、`vigor` +25%、`berserk` +45%；技能升級卡 |
| 局外（天賦點） | `pass_swift_1..3` 各 +6%、`stat_agi_1..3` 各 +1%、`mast_mastery` +5% 全屬性／天賦效果 +10% | `pass_fury_1..3` 各 +8%、`stat_agi_1..3` 各 +1.5%、`mast_mastery` 同上 | `stat_str_1..3` 各 +2% 等全部英雄星盤節點 |

局外天賦點來源：`Meta.finish_run()` → `award_hero_xp()` → 每升一級 `hero_points += 1`（等級只兌換天賦點，不加數值）。

## 4. 程式碼改動

| 檔案 | 改動 |
|---|---|
| `scripts/camera_rig.gd` | `FOLLOW_ZOOM` 1.65→2.15、`OVERVIEW_ZOOM` 1.15→1.45，configure clamp 上限 2.0→2.5 |
| `data/forest/forest_map.json` | `camera` 同步 1.45 / 2.15 |
| `scripts/balance.gd` | 新增 `HERO_SPEED_MAX=5.2`、`HERO_FIRE_RATE_MAX=3.0`；`BASE.hero_speed` 5.4→4.0、`hero_fire_rate` 3.2→0.5、`hero_damage` 22→48；移除等級攻速曲線與 `hero_level`，`value()` 對移速／攻速加硬上限 |
| `scripts/hero.gd` | 新增 `_attack_cd` 並由 `_melee()`／`_wave()` 共用（`_melee_cd`／`_wave_cd` 保留為同步鏡像）；`_physics_process` 共享冷卻判定，左鍵優先近戰、其餘右鍵元素彈；移除 `MELEE_CD_RATIO`、`Balance.set_hero_level()` 與等級傷害加成 |
| `scripts/cards.gd` | 新增 tier 1 移速卡 `gale`（疾馳，+15%），與既有 `fleet`／`swift`／`storm` 構成局內雙通道 |
| `tools/pace_probe.gd` | 重寫為 38 項：放大縮放、移速略快於最快小怪、5.2 硬上限與半屏幾何、左右鍵 2.0s 共享冷卻、Lv1–60 不給自動屬性、局內卡片／局外天賦升速、9 怪種移速 |
| `tools/forest_smoke_probe.gd`／`aim_probe.gd`／`talent_probe.gd` | 同步縮放、反投影與傷害期望值 |
| `tools/difficulty_curve_probe.gd` | 新增 `--max-wave=N`、首領突襲與擊倒統計 `_ambush_seen`／`_elite_cleared`、終局成長後屬性採樣；`_drive_hero` 改用共享冷卻並把首領納入目標 |

## 5. 回歸驗證

| 探針 | 結果 |
|---|---|
| `pace_probe` | 38 PASS / 0 FAIL |
| `forest_smoke` | 64/64 PASS |
| `acceptance_probe` | 30 PASS / 0 FAIL / 2 SKIP |
| `talent_probe` | 88 PASS / 0 FAIL |
| `ui_probe` | 39 PASS / 0 FAIL |
| `aim_probe` | 76 PASS / 0 FAIL |
| `wolf_probe` / `wolf_actions_probe` | 27 PASS / 28 PASS |
| `meta_cache_probe` | 27 PASS / 0 FAIL |
| `full_campaign_probe` | 10 PASS / 0 FAIL（48 波流程閉環，半血保底口徑） |
| `desktop_input_probe` | 14 PASS / 0 FAIL / 2 SKIP（真人硬體手感） |

除主場景首幀既有的 `affine_invert det == 0` 警告外，無新增 `SCRIPT ERROR` / Parse Error。

## 6. 前期驗收（前 12 波＋首領突襲，新口徑）

以 `--mode=active --max-wave=18 --out=res://design/early-game-active.json` 執行（`--max-wave=18` 在第 18 波＝R2W06 清場時觸發首領突襲並等待擊倒，等待期間自然續推 6 波，故實際採樣 24 波）：

| 指標 | 實測 |
|---|---|
| 前 12 波（第 1 局 R1W01–R1W12） | 全清，水晶未崩 |
| 首領突襲 | `_ambush_seen=1`：R2W06（蜘蛛×5、藤蔓×4、野狼×10）清場後觸發「巨角鹿王」，`_elite_cleared=true`（探針變數名 `elite` 判定的是 `Enemy.BOSS` 擊倒，非獨立精英怪） |
| 採樣至 | 24 波（R1W01–R2W12，`waiting_elite` 等待期間續推 6 波），`collapse=R0W00` |
| 終局水晶 | 88.0%（同口徑前次抽樣 76.0%，隨機抽卡／事件波動） |
| 局內成長（最終） | 傷害 `48.0 → 86.4`（+80.0%）、攻速 `0.5 → 0.66`（+32%）、移速 `4.0 → 5.0`（+25%） |
| 選卡 / 事件 | 22 次選卡、7 次事件、1 次局間結算 |

對照另一次抽樣（同口徑）：水晶 76.0%，傷害 `48 → 91.8`、攻速 `0.5 → 0.56`、移速 `4.0 → 5.2`；`--max-wave=12`（只跑第 1 局 12 波）另一次抽樣：水晶 58.0%，傷害 `48 → 108`、攻速 `0.5 → 0.72`。所有抽樣都印證「慢起手 → 局內卡片逐步變強」的成長曲線，不宣稱固定終局值。

### 6b. 48 波曲線復測（僅作資料刷新，非本輪閉合條件）

以 `python tools/build_difficulty_report.py` 重建 `design/difficulty-curve.json` 與 `difficulty-curve.svg`（`enemy_stat_sync=true`；理論曲線不變：200 → 31,663 HP，158.3×）：

| 模式 | 實測波數 | 結果 | 終局水晶 HP |
|---|---:|---|---:|
| `passive` | 35 | 失敗（R3W11） | 0.0% |
| `active` | 48 | 通關 | 82.0% |
| `assisted` | 48 | 通關 | 97.0% |

`active` 在近戰優先＋共享冷卻下仍能閉合 48 波，但本輪**不以此為設計目標**，也不再為此抬高基礎傷害；單次隨機抽樣不宣稱固定勝率。

## 7. 邊界與待核實

| 事項 | 影響 | 提供方 | 閉合方式 | 不閉合後果 | 當前狀態 |
|---|---|---|---|---|---|
| 真人手感（初始 2.0s／單發 48／移速 4.0） | 決定最終常數取值 | 用戶試玩 | 反饋後僅改 `balance.gd` 三個 BASE 值與兩個上限 | 以現有折中值交付 | 待真人覆核 |
| 第 4 局終局首領 VERIFY（R4W12 常規波次內 `boss×1`，非突襲） | 本輪只驗 R2W06 突襲 | 本輪量測 | 需要時 `--max-wave=48` 複測 | 不宣稱 R4W12 終局首領可擊倒 | 已標註 |
| 可見全螢幕 GPU 幀率 | 與離屏／headless 量測可能有差距 | 本機 | 常規視窗 profiler 採樣 | 沿用既有離屏結論 | 待覆核 |

銀橙AI出品，官網 https://yinchengai.cn/，回饋郵箱：yincheng@yinchengai.cn，微信公眾號：銀橙AI。
