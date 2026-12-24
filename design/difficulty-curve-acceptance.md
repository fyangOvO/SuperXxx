# 難度曲線量測與承壓驗收報告（2026-12-23）

> 閉合 [desktop-campaign-acceptance.md](desktop-campaign-acceptance.md) §6 邊界 2「半血保底長跑未評估難度曲線」，
> 並對應 [dev-plan.md](dev-plan.md) 風險表「第一局從零開始太硬」的驗證需求。

## 1. 量測口徑

| 項 | 做法 |
|---|---|
| 引擎 | Godot 4.7.2.stable，`--headless`，`Engine.time_scale=16` 加速刷怪計時 |
| 理論曲線 | 直接讀 `data/themes/modern_forest/campaign.json`＋`scripts/enemy.gd` `_stats` 數值，套用 `WaveManager._spawn_wave` 的 `hp_mult = run_hp_multipliers[run] × (1 + 0.08 × wave)` 與 `0.32s/隻` 刷怪間隔；`tools/build_difficulty_report.py` 自動校核探針常數與 `enemy.gd` 一致（`enemy_stat_sync=true`） |
| 實測三檔 | `tools/difficulty_curve_probe.gd/.tscn`，`--mode=passive|active|assisted`，每波採樣水晶／英雄 HP、峰值同屏敵人、波次耗時、强制清場標記 |
| `passive` | 無保底、不驅動英雄主動攻擊（純塔＋水晶＋自動選第一張卡） |
| `active` | 無保底、英雄每幀自動瞄準最近敵人並按原冷卻觸發 `_wave()`／`_melee()`（不走位、不改數值） |
| `assisted` | 半血保底（與 `full_campaign_probe` 同口徑），作為流程上限對照 |
| 隨機性 | 波次出生點、裝備、選卡、事件沿用引擎既有 `randomize()`；**單次隨機種子實測，非多樣本勝率統計** |
| 清場 | 45 幀僵持超時才清場並記 `forced_clear`；本輪三檔全部 `forced_clear=0`，即均為自然清波 |

## 2. 理論威脅曲線（48 波）

| 指標 | 首波 R1W01 | 末波 R4W12 | 倍率 |
|---|---:|---:|---:|
| 敵人數 | 4 | 52 | 13.0× |
| 血量倍率 `hp_mult` | 1.000 | 3.948 | 3.95× |
| 波次總血量 | 200 | 31,663 | **158.3×** |
| 潛在 DPS 總和 | 36 | 697 | 19.4× |
| 刷怪時長 | 1.28 s | 16.64 s | 13.0× |
| 波次總經驗 | 40 | 958 | 24.0× |

- 全戰役共 **944 隻**敵人，自然刷怪總時長 302.08 遊戲秒。
- 曲線並非線性：第 1 局水準 200→4,260 HP；第 2 局 520→9,213 HP；第 3 局 1,156→17,546 HP；第 4 局 1,386→31,663 HP。主要陡坡在**每局第 12 波**與**第 4 局第 10–12 波**（54 / 32 / 52 隻）。
- 完整逐波數值見 [difficulty-curve.json](difficulty-curve.json) 的 `theory_waves`，曲線圖見 [difficulty-curve.svg](difficulty-curve.svg)。

## 3. 三檔實測承壓結果

**0 個 SCRIPT ERROR / Parse Error；三檔均無强制清場。**

| 模式 | 實測波數 | 結果 | 終局水晶 HP | 終局英雄 HP | 選卡 | 事件 | 局間結算 |
|---|---:|---|---:|---:|---:|---:|---:|
| `passive`（零操作） | 36 | 失敗（崩盤 detection R3W12；水晶自 R3W10 起為 0%） | 0.0% | 100.0% | 33 | 8 | 2 |
| `active`（基礎自動操作） | 48 | **通關** | 76.0% | 100.0% | 44 | 13 | 3 |
| `assisted`（半血保底） | 48 | 通關 | 59.5% | 100.0% | 44 | 16 | 3 |

### 關鍵波次水晶 HP 對照（`start → end`）

| 波次 | `passive` | `active` | `assisted` |
|---|---:|---:|---:|
| R1W01 | 100 → 100% | 100 → 100% | 100 → 100% |
| R1W06 | 84 → 84% | 100 → 100% | 100 → 100% |
| R1W12（39 隻） | 76 → 76% | 92 → 92% | 100 → 99.3% |
| R2W12（40 隻） | 77.5 → 40% | 100 → 86.5% | 53.5 → 66.3% |
| R3W06（24 隻） | 18.3 → 3.3% | 85 → 85% | 81.3 → 70% |
| R3W10（17 隻） | 0 → 0%（已歸零） | 85 → 85% | 70 → 70% |
| R3W12（41 隻） | 0 → 0%（END） | 85 → 85% | 70 → 70% |
| R4W10（54 隻） | — | 76 → 76% | 61 → 59.5% |
| R4W12（52 隻含 Boss） | — | 76 → 76% | 59.5 → 59.5% |

### 曲線判讀

1. **第一局不是「從零開始太硬」**：零操作下 R1W12 水晶仍有 76%，基礎操作下更有 92%；dev-plan 風險表所述「沒有任何塔，只有英雄打 12 波」在實測中未造成首局崩盤，無需據此改動開局贈塔。
2. **英雄主動輸出是通關的關鍵分水嶺**：`passive` 與 `active` 唯一差異是英雄是否按原冷卻瞄准attack，結果由「第 3 局崩盤」變為「48 波全通、終局水晶 76%」。
3. **陡坡落在第 2–3 局交界**：`passive` 在 R2W12 單波掉 37.5 百分點、R3W06 再掉 15 百分點；`assisted` 在 R2W12 也出現 53.5% 低點，是全戰役承壓最重的單波。
4. **英雄 HP 全程 100%**：三檔皆未見英雄陣亡，壓力集中在水晶；後續平衡調整應優先觀察水晶 HP 與塔／英雄清怪效率，而非英雄生存。
5. **隨機性邊界**：先前抽樣曾出現 `passive` 於 R1W01、`active` 於 R3W10 崩盤的極端種子；因此本報告只陳述「單次隨機種子下的曲線與轉折」，**不宣稱固定勝率**。欲得勝率需多種子批次（見重現命令）。

### 3b. 手感調參後復測（2026-12-23 同日新增，詳見 [pace-tuning-acceptance.md](pace-tuning-acceptance.md)）

上方 §3 表格為**調參前**單次採樣；依試玩回饋下調英雄／小怪移速並改為「初始慢、隨等級加快」的攻速曲線後，已重跑三檔並重建 `difficulty-curve.json`／`difficulty-curve.svg`：

| 模式 | 實測波數 | 結果 | 終局水晶 HP |
|---|---:|---|---:|
| `passive` | 35 | 失敗（R3W11） | 0.0% |
| `active` | 35 | 失敗（R3W11） | 0.0% |
| `assisted` | 48 | 通關 | 52.0% |

同一組參數下 `active` 另有 3 次抽樣（2 次通關 58% / 76%、1 次 R3W12 崩），合計 **2/4 通關**；`assisted` 與 `full_campaign_probe` 穩定閉合。理論曲線不變（200 → 31,663 HP，158.3×），`enemy_stat_sync=true`。**目前交付的 `difficulty-curve.json`／SVG 為調參後資料**，§3 的逐波表保留作調參前對照。

### 3c. 2 秒一擊＋雙通道成長復測（2026-12-24，詳見 [pace-tuning-acceptance.md](pace-tuning-acceptance.md)）

改為「初始 2.0s 一擊、左右鍵共享冷卻、等級不直接給屬性、局內卡片／局外天賦雙通道升速」後重跑三檔並重建 `difficulty-curve.json`／`difficulty-curve.svg`；本輪閉合目標為「前 12 波＋第 2 局第 6 波（R2W06）清場後的首領突襲（巨角鹿王）」（已通過，單次抽樣水晶 76%／88%、首領擊倒），48 波結果僅作資料刷新：

| 模式 | 實測波數 | 結果 | 終局水晶 HP |
|---|---:|---|---:|
| `passive` | 35 | 失敗（R3W11） | 0.0% |
| `active` | 48 | 通關 | 82.0% |
| `assisted` | 48 | 通關 | 97.0% |

理論曲線不變，`enemy_stat_sync=true`。**目前交付的 `difficulty-curve.json`／SVG 為 2026-12-24 資料**；§3、§3b 逐波表保留作歷史對照。

## 4. 重現命令

```bash
GODOT="/c/Users/11265/AppData/Local/Microsoft/WinGet/Packages/GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe/Godot_v4.7.2-stable_win64_console.exe"
for m in passive active assisted; do
  "$GODOT" --headless --path "D:/超級混亂" res://tools/difficulty_curve_probe.tscn \
    --mode=$m --out=res://design/difficulty-curve-$m.json --quit-after 70000
done
python tools/build_difficulty_report.py
```

## 5. 交付件

| 檔案 | 內容 |
|---|---|
| `tools/difficulty_curve_probe.gd/.tscn` | 三檔承壓與理論曲線採樣探針 |
| `tools/build_difficulty_report.py` | `enemy.gd` 數值一致性校核、三檔合併、SVG 曲線生成 |
| `design/difficulty-curve.json` | 48 波理論數值＋三檔逐波實測明細 |
| `design/difficulty-curve-passive/active/assisted.json` | 三檔原始量測 |
| `design/difficulty-curve.svg` | 理論總血量與三檔水晶 HP% 對照圖 |

銀橙AI出品，官網 https://yinchengai.cn/，回饋郵箱：yincheng@yinchengai.cn，微信公眾號：銀橙AI。
