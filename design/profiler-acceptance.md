# Godot Profiler 效能量測報告（2026-12-23）

> 閉合 [ai-handoff.md](ai-handoff.md) P2「Godot profiler 量測高波次成本後再決定更新降頻／批次／物件池」
> 與 [desktop-campaign-acceptance.md](desktop-campaign-acceptance.md) §6 邊界 3。

## 1. 量測口徑與合規

| 項 | 做法 |
|---|---|
| 引擎 | Godot 4.7.2.stable，`gl_compatibility`，1600×900 |
| 主量測 | 非 headless `--position -3000,-3000`（視窗移出螢幕、真實 Windows DisplayServer，跑完即 `quit()`） |
| 對照組 | `--headless` 同腳本，用以分離渲染與邏輯成本 |
| 採樣 | `tools/profiler_probe.gd/.tscn`，每檔 30 幀 warmup + 90 幀採樣；主指標為相鄰 `get_tree().process_frame` 的 `Time.get_ticks_usec()` 牆鐘差 `wall_ms` |
| 引擎監視器 | `Performance.get_monitor()`（`RENDER_TOTAL_DRAW_CALLS_IN_FRAME`、`RENDER_TOTAL_OBJECTS_IN_FRAME`、`RENDER_TOTAL_PRIMITIVES_IN_FRAME`、`RENDER_VIDEO_MEM_USED`、`MEMORY_STATIC`、`OBJECT_COUNT`、`TIME_PROCESS`、`TIME_PHYSICS_PROCESS`）＋`Engine.get_frames_per_second()` |
| 壓力檔 | 0 / 20 / 60 / 120 隻（`counted=false`、混合第 4 局後期 11 類敵群、`hp=1e9`、`damage=0`，純量測更新與渲染成本），以及真實第 4 局第 12 波 52 隻（含 Boss，4× 加速刷完後 1× 採樣，英雄／塔為開局配置） |
| 合規 | 不開 CDP／除錯埠、不推 localhost 預覽、不抓桌面、無殘留行程 |

## 2. 離屏真實渲染結果（90 幀／檔，0 SCRIPT ERROR）

| 場景 | 敵人 | 節點數 | wall p50 | wall p95 | wall max | Physics p50 | Draw Calls p50 | VRAM MB p50 | Object Count p50 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| `prep_0_enemies` | 0 | 1,178 | 8.62 ms | 15.67 ms | 22.05 ms | 1.16 ms | 219 | 511.0 | 7,335 |
| `stress_20_enemies` | 20 | 1,218 | 8.54 ms | 10.95 ms | 12.40 ms | 1.85 ms | 219 | 1,068.3 | 7,411 |
| `stress_60_enemies` | 60 | 1,298 | 8.37 ms | 13.71 ms | 21.34 ms | 2.90 ms | 219 | 1,068.3 | 7,491 |
| `stress_120_enemies` | 120 | 1,418 | 8.06 ms | 14.87 ms | 22.19 ms | 4.91 ms | 219 | 1,068.3 | 7,611 |
| `real_run4_wave12` | 52（採樣時存活） | 1,282 | 8.23 ms | 11.62 ms | 12.29 ms | 5.73 ms | 97 | 1,644.5 | 7,404 |

### headless 對照（分離渲染成本）

| 場景 | 敵人 | wall p50 | wall p95 | Physics p50 |
|---|---:|---:|---:|---:|
| `prep_0_enemies` | 0 | 6.92 ms | 7.43 ms | 0.29 ms |
| `stress_20_enemies` | 20 | 6.92 ms | 9.45 ms | 1.43 ms |
| `stress_60_enemies` | 60 | 6.91 ms | 11.01 ms | 4.23 ms |
| `stress_120_enemies` | 120 | 6.94 ms | 12.67 ms | 5.19 ms |
| `real_run4_wave12` | 52 | 6.90 ms | 12.06 ms | 8.49 ms |

- 離屏相較 headless 的幀循環增量約 **1.1–1.7 ms／幀**；0→120 敵人的 wall p50 幾乎持平（8.62→8.06 ms），p95 維持在 10.95–15.67 ms，**全部低於 16.67 ms（60 fps 預算）**。
- 場景節點隨敵人數线性增加：1,178 → 1,418（+240，約 2 節點／敵）；`Object Count` 7,335 → 7,611（+276）；`Physics p50` 1.16 → 4.91 ms，是隨敵人數最明顯上升的項目。
- 曲線圖見 [profiler-curve.svg](profiler-curve.svg)，原始逐檔分位數見 [profiler-report.json](profiler-report.json) 與 [profiler-report-headless.json](profiler-report-headless.json)。

### 引擎監視器口徑說明（重要）

Godot 4.7.2 在 `--position -3000,-3000` 離屏視窗下，部分 `Performance` 監視器呈**靜態快照／累計值**，不適合當作逐幀耗時判據：
- `RENDER_TOTAL_DRAW_CALLS_IN_FRAME` 在 0/20/60/120 四檔恆為 219、`RENDER_TOTAL_OBJECTS_IN_FRAME` 恆為 8,806、`RENDER_TOTAL_PRIMITIVES_IN_FRAME` 恆為 19,000（p50=p95=max），且 `real_run4_wave12` 因視口狀態不同為 97／3,877／9,142；此為離屏視窗未逐幀重繪的快照，不代表真實全屏繪製量。
- `TIME_PROCESS` 換算後反常出現 450–820 ms 恆定值，與 8–9 ms 的實際幀牆鐘矛盾；`Engine.get_frames_per_second()` 在離屏下亦劇烈波動（4–44）。兩者僅保留原始值，**不納入決策**。
- 因此本報告以 `wall_ms`（真實幀循環牆鐘）為主判據，輔以節點／物件數與 `Physics` 監視器趋势。

## 3. P2 決策結論

**暫不需要实施更新降頻、批次或物件池。**

1. 120 隻同屏壓力與真實第 4 局第 12 波（52 隻含 Boss）下，幀循環 p95 分別為 14.87 ms 與 11.62 ms，仍在 60 fps 預算內；也沒有隨敵人數上升的 draw calls 瓶頸（快照 219 恆定）。
2. 成本主要隨敵人數线性增長的是**每幀敵人更新與 2D 物理**（Physics p50 1.16 → 4.91 ms、Object Count +276）。若日後在可見全屏視窗、更高同屏密度或低端硬體上量到掉幀，優先順序應為：① 敵人更新降頻／分攤（stagger 更新）→ ② 2D 物理與碰撞查詢 → ③ 物件池（僅在建立／銷毀抖動被證實時）。
3. 本量測為離屏視窗口徑，**不包括可見全屏桌面下的 GPU 合成與顯示器呈現成本**；真實桌上型效能仍建議由使用者在可見視窗以 Godot 編輯器 Profiler 覆核一次。

## 4. 重現命令

```bash
GODOT="/c/Users/11265/AppData/Local/Microsoft/WinGet/Packages/GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe/Godot_v4.7.2-stable_win64_console.exe"
"$GODOT" --position -3000,-3000 --path "D:/超級混亂" res://tools/profiler_probe.tscn \
  --out=res://design/profiler-report.json --quit-after 5000
"$GODOT" --headless --path "D:/超級混亂" res://tools/profiler_probe.tscn \
  --out=res://design/profiler-report-headless.json --quit-after 5000
python tools/build_profiler_report.py
```

## 5. 交付件

| 檔案 | 內容 |
|---|---|
| `tools/profiler_probe.gd/.tscn` | Godot Performance 監視器＋牆鐘採樣探針 |
| `tools/build_profiler_report.py` | 摘要表與 SVG 曲線生成 |
| `design/profiler-report.json` / `profiler-report-headless.json` | 離屏與 headless 逐檔 p50/p95/max 原始量測 |
| `design/profiler-curve.svg` | 幀時與 draw calls 對照圖 |

銀橙AI出品，官網 https://yinchengai.cn/，回饋郵箱：yincheng@yinchengai.cn，微信公眾號：銀橙AI。
