# 接手审计报告（Crystal Survivors）

> （2026-12-16）**歷史快照**：本文記錄當時狀態；文中「Kenney／佔位素材」「manifest 空表」「3D 地形」等其中已被後續交付取代的部分不再更新。現況見 [ai-handoff.md](ai-handoff.md) 與 [audit-2026-12-23.md](audit-2026-12-23.md)。


审计日期：2026-12-16　｜　审计对象：`D:\超級混亂`（分支 `main`，基线提交 `34c9f32`，ahead origin/main 6，未推送）
接手状态：**已接手**。本轮完成工程通读 + headless 实测 + 一项阻塞修复；未改动任何被 Git 跟踪的源码。

---

## S1 结论摘要

1. **项目真实可加载，但交接文档的"headless 无解析错误"结论在接手瞬间已失效**：实测报 `Could not find type "Barracks"`，主脚本解析失败。动作：已定位为全局类缓存陈旧并用引擎重建，复测通过。
2. **根因不是代码，是缓存与源码不同步**：`barracks.gd` 有 `class_name Barracks`，但 `.godot/global_script_class_cache.cfg`（12-15 生成）里没有它。动作：以后每次新增 `class_name` 脚本，先跑一次 `--headless --editor --quit` 再跑冒烟。
3. **架构现状是"单场景 + 代码搭树"**：`main.tscn` 只有 `Main` 根节点，其余全部由 `main.gd::_ready()` 动态 `new()`。这是历史选择，属难回退项，本轮不动。
4. **信号接线基本干净**：20 条信号声明，跨脚本主链路全部接通；仅 `Barracks.troop_count_changed` 是死信号（HUD 改用轮询）。
5. **交接文档列的四个技术缺口，代码层全部核验属实**：8 向锚点缺 `NE/SE`、VFX 清单空表、Pilot `ref1.png` 未生成、桌面实机验收 5 项全未勾选。

## S2 适用口径声明

| 项 | 口径 | 状态 |
|---|---|---|
| 引擎版本 | 本机 WinGet 安装 `4.7.2.stable.official.ed1daf0bf`；不在 PATH，需绝对路径调用 | 已核验 |
| 依据文档 | `README.md`、`design/ai-handoff.md`、`design/dev-plan.md` 及 8 份 design 文档 | 已核验 |
| 工程文件 | `project.godot`（6 个 Autoload）、`scripts/*.gd`（32 个）、`scenes/*.tscn`（2 个）、`data/*.json`（3 份） | 已核验 |
| 验证方式 | headless 冒烟 + 静态 grep；**未做桌面实机/视觉/完整战役** | 已核验 |
| Godot 4.7 API | 仅使用工程内已在用的 API，未引入新版本接口 | 已核验 |

### 需求收敛表

| 类别 | 内容 |
|---|---|
| 已明确 | 项目为 Crystal Survivors，Godot 4.7.2 / GDScript，路径 `D:\超級混亂`；已有 `design/ai-handoff.md` 交接文档；用户诉求是"先过项目、正式接手"；交接文档列出的 7 条已确认美术决策继续有效 |
| 按假设补的 | **【假设 H1】**："接受项目"= 完成核验并接手，不等于立即改代码/动美术/推送远端。据此本轮只出诊断，不改被跟踪源码；若你期望马上动手改某一项，请指出，结论随之调整。<br>**【假设 H2】**：Godot 以本机 WinGet 4.7.2 为准，不在 PATH；若实际开发环境不同，下方命令的路径需替换。<br>**【假设 H3】**：已确认美术选择（8 向、128×128、女剑士母版、高精度像素）不重新提案，直接沿用。 |
| 待确认 | 见文末 Q1–Q6。假设不成立时，S1 第 2/3/5 条与整改清单 P1 顺序会调整。 |

## S3 依据与推导

### 节点树现状诊断

| 节点/组 | 生成来源 | 职责 | 诊断 |
|---|---|---|---|
| `Main (Node3D)` | `scenes/main.tscn` | 唯一根节点 | 场景文件仅 6 行，只挂 `main.gd` |
| `WorldEnvironment` + `DirectionalLight3D` | `main.gd::_build_environment` | 光、雾、色调映射 | 已接，无异常 |
| ground / platform / walls / pillars | `main.gd::_build_arena` | 竞技场几何 | 占位素材，未统一为高精度像素 |
| `Crystal` | `Crystal.new()` | 血量/碎裂/修复 | 3 条信号已接 |
| `Hero` | `Hero.new()` | 玩家控制/成长 | 已接 |
| `CameraRig` | `CameraRig.new()` | 跟随 + 总览切换 | 已接 |
| `Hud` | `Hud.new()` | 状态显示 | 已接 |
| `WaveManager` | `WaveManager.new()` | 波次状态机 | 战役路径来自 `ThemeCatalog`，数据驱动已落地 |
| `ArrowTower × N` | `_spawn_towers()` | 自动环绕防守 | `destroyed/revived` 已接 |
| `LoadoutPanel` | `_spawn_towers()` | 开局元素/强化配置 | 依赖 `Balance.value("tower_limit")` |
| `InventoryPanel` / `CardPanel` / `EventPanel` / `CrystalPanel` / `RunSummaryPanel` | `main.gd::_ready` | 局内 UI | 信号已接 |
| `Barracks × 0..2` | `_sync_barracks()`（仅 PREP） | 兵营与守军 | **本轮阻塞根因所在类** |
| `hero_rig.tscn` | 独立场景 | 人形骨架（407 行） | 全工程唯一独立场景 |

**结构性判断**：所有实体与 UI 都由代码 `new()` 后 `add_child()`，没有按职责拆成 `.tscn`。这违反"一个场景一个职责"的 Godot 组装心智，但改动根节点结构属难回退项（能力边界：未冻结设计不动 Autoload 划分与根节点），列为 P2，需你确认后再提案。

### 信号清单

| 发出方 | 信号 | 接收方 | 接线位置 | 状态 |
|---|---|---|---|---|
| `Crystal` | `broken` / `repaired` / `collapse_failed` | Main | `_wire()` | 已接 |
| `WaveManager` | `spawn_requested` / `wave_started` / `wave_cleared` / `all_cleared` / `ambush_requested` | Main | `_wire()` | 已接 |
| `ArrowTower` | `destroyed` / `revived` | Main | `_spawn_towers()` | 已接 |
| `Enemy` | `died` / `summon_requested` | Main | `_spawn_enemy()` | 已接 |
| `CardPanel` | `picked` | Main | `_ready()` | 已接 |
| `EventPanel` | `chosen` | Main | `_ready()` | 已接 |
| `RunSummaryPanel` | `continue_requested` | Main | `_ready()` | 已接 |
| `Hero` | `loadout_changed` | InventoryPanel | `inventory_panel.gd:95` | 已接 |
| `GuardSoldier` | `died` | Barracks | `barracks.gd:91` | 已接 |
| `Barracks` | `troop_count_changed` | 无 | — | **死信号**：HUD 走 `_refresh_hud()` 轮询 `alive_count()` |

附带核验：`Meta.run_gain()` 只返回明细字典不写盘，`Meta.finish_run()` 才入账；`_on_all_cleared()` 的连续调用**不是双结算**，此项排除。

### 交接文档缺口核验结果

| 交接文档断言 | 实测 | 状态 |
|---|---|---|
| Godot 4.7.2 | `4.7.2.stable.official.ed1daf0bf` | 已核验，属实 |
| `ANCHORS` 只有 S/N/E，缺 NE/SE | `hero_rig.gd:71-96` 确认仅三个方向，`set_direction` 缺向回退 S | 已核验，属实 |
| VFX `effects` 空表 | `data/vfx/manifest.json` 为 `{"format_version":1,"effects":{}}` | 已核验，属实 |
| `ref1.png` 待提供 | `pixel_chars/hero_swordswoman_hq_iso8/raw/` 为空目录 | 已核验，属实 |
| headless 加载无解析错误 | **否**：实测 `Barracks` 类型缺失，主脚本解析失败 | 已推翻，已修复 |
| 工作区干净 | 广义干净，但重建缓存后多出 3 个未跟踪 `.uid` | 部分偏差，见 Q3 |

## S4 判断与操作链条

```
现象   headless 启动报 3 条 SCRIPT ERROR，main.gd 加载失败
取证   grep class_name → barracks.gd:1 有 class_name Barracks
取证   grep cache      → global_script_class_cache.cfg 无 Barracks
根因   缓存生成于 12-15，兵营脚本晚于缓存加入 → 全局类名未注册
修复   godot --headless --path D:\超級混亂 --editor --quit   （引擎重建，未手改 .godot）
复测   godot --headless --path D:\超級混亂 --quit-after 3
结果   SCRIPT ERROR 清零，只剩退出期 6 ObjectDB / 3 resources 清理提示
```
退出期提示属引擎清理警告，不影响加载；本次复测**未复现**交接文档所述 `user://logs` 权限拒绝，该项按"环境相关、待实机确认"处理。

## S5 实操动作

### 按优先级整改清单

| 优先级 | 事项 | 为什么 | 怎么验 | 状态 |
|---|---|---|---|---|
| P0-1 | 全局类缓存陈旧致主场景无法加载 | 直接阻塞启动 | 冒烟命令无 `SCRIPT ERROR` | **已闭合** |
| P0-2 | 桌面实机验收 5 项全未勾选 | 交接明确未做视觉/操作/战役验收 | 按 `dev-plan.md` 清单逐项跑并记证据 | 待办 |
| P1-1 | `HeroRig.ANCHORS` 缺 NE/SE，8 向未落地 | 阻塞 Pilot 后段与换装方向一致性 | 8 个方向逐一 `set_direction()` 看锚点与持剑手 | 待办 |
| P1-2 | VFX `effects` 空表，`Fx` 走 fallback | 像素特效未接入 | 登记一条等格图集后看是否播 `AnimatedSprite3D` | 待办 |
| P1-3 | Pilot `ref1.png` 未生成 | 角色流程卡在第一步 | `raw/ref1.png` 存在并通过剪影/色票评审 | 待办 |
| P2-1 | `main.tscn` 仅根节点，全部代码搭树 | 单文件 524 行，职责过载 | 冻结设计后给拆分方案，未确认不动 | 待确认 |
| P2-2 | `Barracks.troop_count_changed` 死信号 | 接口与实现不一致 | 接 HUD 或删声明，二选一 | 待办 |
| P2-3 | Meta 存档无版本迁移/坏档回退 | 换版本可能丢进度 | 造坏档测试回退路径 | 待办 |
| P2-4 | 3 个 `.uid` 未跟踪 | `.godot` 重建副产物，版本管理策略未定 | 决定 `git add` 或忽略 | 待确认 |

### 可直接执行的自检命令

```bash
GODOT="/c/Users/11265/AppData/Local/Microsoft/WinGet/Packages/GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe/godot.cmd"

# 1) 版本核对 —— 预期：4.7.2.stable.official.ed1daf0bf
"$GODOT" --version

# 2) 新增 class_name 脚本后先重建缓存（本轮修复所用）
"$GODOT" --headless --path "D:/超級混亂" --editor --quit

# 3) 冒烟 —— 预期：无 SCRIPT ERROR，仅退出期清理提示
"$GODOT" --headless --path "D:/超級混亂" --quit-after 3
```

## S6 边界与待核实

| 事项 | 影响 | 提供方 | 闭合方式 | 不闭合后果 | 当前状态 |
|---|---|---|---|---|---|
| 桌面实机/视觉验收 | 玩法反馈与可读性未经人眼确认 | 用户本机 Godot 编辑器 | 按 dev-plan 清单逐项跑 | 只能声称"可加载"，不能声称"可玩已验" | 未闭合 |
| 主场景是否拆场景 | 决定后续所有节点改动落点 | 用户 + 设计冻结清单 | 冻结后给拆分方案再动手 | 继续单文件堆逻辑 | 未闭合 |
| P0-1 缓存修复的跨机复现 | 换机器/换缓存可能重现 | 工程使用方 | 纳入"新增脚本先重建缓存"惯例 | 偶发解析失败被误判为代码 bug | 已闭合（本机） |
| `.uid` 版本管理 | 影响他人首次导入的类解析 | 用户 | `git add` 或写忽略说明 | 他人 clone 后重现 P0-1 | 未闭合 |
| `user://logs` 权限拒绝 | 仅日志，不影响玩法 | 桌面环境 | 实机确认 | 误报为加载失败 | 待核验 |

---

## 编号待确认清单

- **Q1**：接手后第一优先做哪一项？我需要你指定 P0-2 实机验收 / P1-1 8 向锚点 / P1-3 Pilot / 其他之一；拿到后我会重排 `design/dev-plan.md` 顺序并改对应脚本或素材。
- **Q2**：是否允许我在本机 Godot 编辑器做桌面实机验收？我需要你确认可开编辑器（或给可执行路径与窗口环境）；拿到后我会按清单逐项跑并记录证据，不把未跑的写成通过。
- **Q3**：重建缓存生成的 3 个 `.uid`（`barracks` / `guard_soldier` / `theme_catalog`）是否纳入 Git？我需要你的版本管理偏好；拿到后我会 `git add` 或写忽略说明。
- **Q4**：是否要把 `main.gd` 拆成多个 `.tscn`？我需要设计冻结清单确认（改根节点属难回退项）；拿到后我先给拆分与信号迁移方案，不直接动手。
- **Q5**：Pilot 的 `ref1.png` 由谁生成？我需要 NB3 接口或你提供图片；拿到后我评审剪影/服装/武器/色票，再推进 `walk_SE` h0 四帧。
- **Q6**：是否需要我推送远端？我需要明确授权；未授权前绝不 `git push`。

---

## 本轮产出 / 未完成 / 建议下一步

- **本轮产出**：`design/intake-audit.md`（本文件）；实测定位并修复 P0-1 加载阻塞；节点树与信号清单现状诊断；9 项优先级整改清单；Q1–Q6 待确认。
- **未完成**：P0-2 桌面实机验收、P1-1～P1-3 三项技术缺口、P2 全部；未推送远端；未改任何被跟踪源码。
- **建议下一步**：先回 Q1 与 Q2 —— 这两项决定后面是按"可玩性验收"走还是按"美术/8 向落地"走。在拿到答复前，我只做不改源码的诊断与准备。

银橙AI出品，官网 https://yinchengai.cn/，反馈邮箱：yincheng@yinchengai.cn，微信公众号：银橙AI。
