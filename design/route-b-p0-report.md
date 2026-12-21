# 路线 B · P0 实测报告：基线、分支与等角 API 验证

> 日期：2026-12-16　分支：`route-b-iso2d`（从 `main` @ `34c9f32` 建立）
> 状态：**P0 通过**，但方案文档有 3 处 API 假设被实测推翻，已据实修正。
> 本阶段未改任何被跟踪源码；只新增探针文件。

---

## 1. 基线与分支

| 项 | 结果 |
|---|---|
| 原分支 | `main`，无已跟踪文件改动 |
| 新分支 | `route-b-iso2d`，切换成功 |
| 未跟踪产出 | 15 项（design 报告/截图、探针、3 个 `.uid`、`.miora`）全部保留 |
| 回退方式 | `git checkout main`（分支隔离，丢弃分支即可回退） |

---

## 2. 实测发现的 3 个方案错误（关键）

### 2.1 `TILE_ORIENTATION_ISOMETRIC` 不存在

方案文档写的是 `tile_set.tile_orientation = TileSet.TILE_ORIENTATION_ISOMETRIC`。实测 Godot 4.7.2 报：

```
SCRIPT ERROR: Parse Error: Cannot find member "TILE_ORIENTATION_ISOMETRIC" in base "TileSet".
```

**真实 API**：

- `TileSet.tile_shape = TileSet.TILE_SHAPE_ISOMETRIC`（值 = 1，默认 `TILE_SHAPE_SQUARE = 0`）
- 属性名是 `tile_shape`，不是 `tile_orientation`；枚举前缀是 `TILE_SHAPE_`，不是 `TILE_ORIENTATION_`

### 2.2 等角网格公式不是 `(col-row, col+row)` 方格旋转

实测 `map_to_local` 返回的是**半格偏移菱形网格**，且带 tile 中心偏移：

```
sx = 32 + 64·col + 32·(row % 2)
sy = 16 + 16·row
```

| cell | 实测 map_to_local | 方案原假设 |
|---|---|---|
| (0,0) | (32, 16) | (0, 0) |
| (1,0) | (96, 16) | (32, 16) |
| (0,1) | (64, 32) | (-32, 16) |
| (24,24) | (1568, 400) | (0, 768) |

**影响**：方案的「world (x,z) → screen」双坐标公式必须换成这条实测公式。场地角点也变了：4 角投影不再是 3072×1536 菱形，而是 `x∈[32, 3104]`、`y∈[16, 784]` 的平行四边形（宽约 3072、高约 768）。`OVERVIEW_ZOOM` 需要按新包围盒重算。

### 2.3 Godot 4.7 的常用 API 细节

| 方案/旧习惯 | 实测正确写法 |
|---|---|
| 清格子 `clear_cell()` | `erase_cell()`（不存在 `clear_cell`） |
| 查格子 `has_cell()` | `get_cell_source_id(cell)` 返回 -1 表示空（不存在 `has_cell`） |
| `--script` 下 `quit()` | 不生效，进程常驻；改用「场景 + `--quit-after`」兜底 |
| `FileAccess.put_line()` | `store_line()` |

---

## 3. P0 探针结果

`tools/p0_iso_probe.gd` + `.tscn`，跑法：

```bash
GODOT="/c/Users/11265/AppData/Local/Microsoft/WinGet/Packages/GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe/godot.cmd"
timeout 40 "$GODOT" --headless --path "D:/超級混亂" res://tools/p0_iso_probe.tscn --quit-after 20
```

结果：**15 PASS / 0 FAIL**，无 SCRIPT ERROR，无残留进程。

| 验证项 | 结果 |
|---|---|
| `TILE_SHAPE_ISOMETRIC` 枚举 = 1 | PASS |
| `tile_orientation` 确实不存在 | PASS |
| `tile_shape` 持久化 | PASS |
| 5 组 `map_to_local` 公式（含 48×48 角点） | 全 PASS |
| `set_cell` / `erase_cell` / `get_cell_source_id` | PASS |
| `local_to_map` 往返（3 组） | PASS |
| `Node2D.y_sort_enabled` | PASS |
| `Camera2D.zoom` | PASS |

---

## 3.5 对方案的修正清单（需要同步回主方案）

| 方案章节 | 原内容 | 修正后 |
|---|---|---|
| §3.1 投影公式 | `sx=(x-z)*32, sy=(x+z)*16` | `sx=32+64·col+32·(row%2), sy=16+16·row`；且这是 Godot 的 **tile 网格坐标**，世界→网格需另设映射 |
| 第 0/3.2 节 zoom | OVERVIEW 0.5 | 数值不变（实测包围盒仍约 3072×768，0.5 仍适配） |
| P0 冒烟项 | 「先实测 API，不轻信文档」 | 已完成；结论是**方案需按实测公式改** |
| 新坑 | — | `map_to_local` 返回 tile 中心带半格偏移；清格用 `erase_cell`（无 `clear_cell`）；查询用 `get_cell_source_id`（无 `has_cell`） |

### 一个必须诚实说明的开放问题

实测公式描述的是 **tile 网格坐标** (`col,row`) 到屏幕的映射，而游戏逻辑坐标是连续世界 `(x,z)` ∈ [-24,24]。二者的换算需要确定「1 世界单位 = 1 tile 格」，并确认 `world → tile` 的仿射映射与 `uniso` 逆变换。**这一步要在 P1 用截图实测校准**，不能靠推公式拍板。我把它列为 P1 的第一验收项。

---

## 4. 工具链踩坑（已解决，写入惯例）

| 坑 | 正确做法 |
|---|---|
| `--script res://...gd` 下 `quit()` 不生效，进程常驻 | 用「场景 + `--quit-after N`」兜底退出 |
| `FileAccess.put_line()` 不存在 | 用 `store_line()` |
| 管道 `\| head` 会让 Godot 输出缓冲卡死 | 重定向到文件后再 grep |
| `run().call_deferred("")` 链式调用 void 函数 | 直接调用 `run()` |

---

## 5. P0 结论与下一步

- **P0 通过**：分支已建、基线可回退、等角 API 实测可用。
- **3 处 API 假设已修正**，方案文档中的投影公式需按实测改写。
- 探针：`tools/p0_iso_probe.gd/.tscn`、`tools/p0_api_probe.gd/.tscn`（新增，未跟踪）。
- **下一步 P1**：先按实测公式做最小原型（空等角地图 + Camera2D + 一个占位角色），用截图确认 world↔screen 换算与 y-sort，再动 `main.gd`。
