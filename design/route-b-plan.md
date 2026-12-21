# 路线 B 完整方案：2D 等角 TileMapLayer 重构

> 状态：**已全数完工（2026-12-21）**。P0–P6 全部完成，主场景已切换为 2D 等角 TileMapLayer，验收 29 PASS / 0 FAIL / 2 SKIP。见 `design/route-b-final-report.md`。
> （以下为原始方案稿内容，保留作设计依据；施工以各阶段报告与最终报告为准。）
> 前置：沿用已确认的 `art-direction.md`（高精度像素 + 等角 2.5D + 8 向），不推翻美术方向；本方案改变的是「地形渲染实现」，不是美术风格。
> 目标：把 3D 透视战场换成真正的 2D 等角地图，让「精致像素地图素材」能直接落地，同时**保证战斗逻辑零改动**。

---

## 0. 先说最重要的判断

路线 B 能真正实现等角 2.5D，但它的代价**不是「换一张地图贴图」**，而是换掉整个战斗渲染层。实测改动面：

| 指标 | 实测值 | 来源 |
|---|---|---|
| 需改 `extends` 的脚本 | **12 个**（Node3D/CharacterBody3D/StaticBody3D 等） | `scripts/*.gd` |
| `Vector3` 引用 | **140 处** | 静态统计 |
| 英雄骨架节点 | **26 × Sprite3D + 26 × BoneAttachment3D + 1 × Skeleton3D** | `scenes/hero_rig.tscn` (407 行) |
| 动画资源 | **8 个 `.tres`**，轨道类型 `position_3d` / `rotation_3d` | `assets/anim/` |
| 3D 特效 shader | **3 个** `shader_type spatial`（FLASH / RING / ARC） | `scripts/fx.gd` |
| **完全不用改** | `hud.gd` 及全部面板、`meta/balance/cards/events/equipment/theme_catalog`、波次数值与存档 | 实测 `hud.gd` 为纯 CanvasLayer/Control，无 3D 依赖 |

**结论**：可控的原因是「逻辑层可以完全不动」。不可控的唯一大项是 **HeroRig 的 2D 化**——它同时也是你美术规范里「补 NE/SE 形成 8 向」的天然入口。方案把它单独隔离成一个阶段，失败可回退，不牵连其他模块。

---

## 1. 核心设计决策：双坐标约定（本方案的基石）

这是让路线 B 从「全面重写」降级为「可分批迁移」的关键。

```
world_pos : Vector2   ← 逻辑坐标，语义 = 现有 (x, z)，所有战斗逻辑只用这个
position  : Vector2   ← 显示坐标，= iso(world_pos)，只用于渲染与 y-sort
```

**规则：**
1. 每个单位根节点是 `Node2D`/`CharacterBody2D`，`position` 存**屏幕坐标** `iso(world_pos)`。
2. 脚本内增加 `world_pos: Vector2`，AI、索敌、近战扇形、拾取、修复、击退全部改用 `world_pos`。
3. 鼠标输入：`get_global_mouse_position()` → `uniso()` → 得到逻辑方向。
4. 因为 y-sort 直接读根节点 `position.y`，深度排序自动正确，不需要额外排序代码。
5. 距离判定仍用手写 `distance_to`（现有代码本来就是手写），`Vector3(x,0,z)` 改 `Vector2(x,z)` 即可，**数值完全不变**。

这套约定的收益：波次、掉落点、塔位、兵营位、`ARENA_HALF=24` 等数值**一个数都不用改**；改动集中在「类型替换 + 投影函数调用」。

---

## 2. 目标节点树

沿用「单场景代码搭树」现状（不拆场景，降低回退成本），`main.gd` 由 `extends Node3D` 改为 `extends Node2D`：

```
Main (Node2D)                       ← main.gd
├── GroundLayer (TileMapLayer)      ← z_index = -10，只铺地面，不参与 y-sort
├── ActorLayer (Node2D)             ← y_sort_enabled = true
│   ├── Crystal / Tower / Barracks  ← 静态单位，Sprite2D 脚底原点
│   ├── Hero / Enemy / Guard        ← 动态单位
│   └── Pickup / 石柱 / 边界装饰    ← 装饰物必须进这一层才能正确遮挡
├── FxLayer (Node2D)                ← y_sort_enabled = true，特效与 Actor 同层排序
├── CameraRig (Node2D)              ← Camera2D + zoom
└── UI (CanvasLayer)                ← Hud / 面板，原样保留
```

**易踩坑**：`TileMapLayer` 是一个整体节点，不能参与单位级 y-sort。所以地面单独一层，所有「有高度的装饰物」（石柱、矮墙、水晶、建筑）必须拆到 `ActorLayer` 里当独立 sprite，否则角色走到石柱后面时遮挡关系会错。

---

## 3. 投影规格与数值验算

> **⚠ P0 实测修正（2026-12-16）**：以下 §3.1–§3.4 的公式在 P0 前写就，**其中投影公式已被 Godot 4.7.2 实测推翻**。
> 真实 API 与公式见 `design/route-b-p0-report.md`。摘要：
> - 枚举是 `TileSet.TILE_SHAPE_ISOMETRIC`（值 1），**不存在** `TILE_ORIENTATION_ISOMETRIC`；属性是 `tile_shape` 不是 `tile_orientation`。
> - 实测 `map_to_local(col,row)` = `(32 + 64·col + 32·(row%2), 16 + 16·row)`（半格偏移菱形网格 + tile 中心偏移），**不是**下方 `(col-row, col+row)` 方格旋转。
> - 清格用 `erase_cell()`、查格用 `get_cell_source_id()`（返回 -1 为空）；**不存在** `clear_cell()` / `has_cell()`。
> - **✅ P1 已校准（2026-12-16）**：角色定位用 **S 公式** `sx=(x-z)*32, sy=(x+z)*16`（4/4 实测命中 tile 中心）；铺砖用 **G**（`map_to_local`，离散半格偏移）；点击拾取用 S 逆变换。见 `design/route-b-p1-report.md`。下方 §3.1 的数值口径与 S 一致，**施工以 P1 报告为准**。
> - 场地铺设须按 world 菱形映射 col/row，不能铺 48×48 矩形，详见 P1 报告 S5.2。

### 3.1 投影公式（设计意图；实测见上方修正）

```
设计意图（2:1 等角方格旋转）：
sx = (x - z) * 32
sy = (x + z) * 16

逆变换：
a  = sx / 32
b  = sy / 16
x  = (a + b) / 2
z  = (b - a) / 2
```

含义（设计意图）：`+x` 投影为 `(+32,+16)` px，`+z` 投影为 `(-32,+16)` px。1 个等角 tile（64×32）对应 1×1 世界单位。

往返验算（5 组样本）误差均为 0：

| 世界 (x,z) | 屏幕 (sx,sy) | 逆回 | 误差 |
|---|---|---|---|
| (0,0) | (0,0) | (0,0) | 0 |
| (6.5,0) | (208,104) | (6.5,0) | 0 |
| (-13,-11) | (-64,-384) | (-13,-11) | 0 |
| (24,24) | (0,768) | (24,24) | 0 |
| (-17,4) | (-672,-208) | (-17,4) | 0 |

### 3.2 相机 zoom

48×48 竞技场四角投影后的屏幕包围盒 = **3072 × 1536 px**。

```
1600×900 全图适配 zoom = min(1600/3072, 900/1536) = 0.521
→ OVERVIEW_ZOOM = 0.5（留边，与现 overview 观感接近）
→ FOLLOW_ZOOM   = 1.0（战斗拉近，与现 follow 观感接近）
```

现 `CameraRig` 的 `FOLLOW_OFFSET=(0,15,14)` / `OVERVIEW_OFFSET=(0,40,23)` 换成 zoom 插值；景深（DOF）在 2D 无对应物，直接去掉——反而更符合 `art-direction.md`「禁止柔焦」的要求。

### 3.3 y-sort 正确性

`sy = (x+z)*16` 对 `z` 的偏导为 `16 > 0`：`z` 越大，屏幕 y 越大、越靠近观察者。Godot 的 `y_sort_enabled` 按 y 从小到大绘制，**深度关系天然正确**。

环位屏幕尺寸（供摆放与截图验收）：

| 对象 | 世界半径 | 屏幕椭圆半轴 (sx / sy) |
|---|---|---|
| 塔环 | 6.5 | 294 / 147 px |
| 兵营环 | 9.5 | 430 / 215 px |
| 水晶修复圈 | 3.6 | 163 / 81 px |

### 3.4 8 向输入映射（最容易翻车的一处）

若沿用现有 `W → z-1`，等角下角色会往**屏幕右上**走，手感错乱。必须按屏幕方向反解：

| 按键 | world (dx,dz) | 屏幕位移 |
|---|---|---|
| W 上 | (-1,-1) | (0, -32) |
| S 下 | (+1,+1) | (0, +32) |
| A 左 | (-1,+1) | (-64, 0) |
| D 右 | (+1,-1) | (+64, 0) |
| NW | (-1,0) | (-32,-16) |
| NE | (0,-1) | (+32,-16) |
| SW | (0,+1) | (-32,+16) |
| SE | (+1,0) | (+32,+16) |

现有 `_apply_facing()` 按 `|x| vs |z|` 只判 N/S/E/W，路线 B 必须改成 8 向判定，才能喂给 8 向锚点。**这一步同时解决项目原有的「缺 NE/SE 锚点」欠账**。

### 3.5 像素密度与 tile 预算

| 项 | 规格 |
|---|---|
| 等角 tile | 64×32 px（基础），128×64 px（焦点区） |
| 1 tile | 1×1 世界单位 |
| 48×48 场地 | **2304 tile** |
| atlas 4096×2048 @64×32 | 容量 4096 tile，余量 **1.78×**，RGBA8 显存 **32 MiB** |
| 角色原图 | 128×128，建议 scale **0.5 → 64px 高 = 2×tile 高**（2:1 整数下采样，像素簇干净） |
| 备选 | scale 0.75 → 96px（3×tile 高）；scale 1.0 → 128px（4×tile 高，需 tile 同步放大到 128×64） |

现有 3D 英雄高 `128×0.018 = 2.304` world unit；2D 下高度概念变为屏幕像素，不再与 world unit 绑定，因此以「tile 高的整数倍」为准更可靠。

---

## 4. 逐文件迁移清单

| 文件 | 改动 | 风险 | 可脚本辅助 |
|---|---|---|---|
| `scripts/main.gd` | `Node3D→Node2D`；删 `_build_environment()`（WorldEnvironment/DirectionalLight3D）；`_build_arena()` 改 TileMapLayer 铺图 + 装饰进 y-sort 层；`_spawn_enemy` 签名 Vector3→Vector2；`hero.global_position` 赋值改 `world_pos` | 中 | 部分 |
| `scripts/hero.gd` | `CharacterBody3D→CharacterBody2D`；CapsuleShape3D→CircleShape2D；WASD 改 8 向映射；`_update_aim()` 从 ray-plane 改 `uniso(mouse)`；近战 `angle_to` 用 Vector2；`Fx`/`Projectile` 参数 Vector2 | **高**（输入+瞄准） | 否 |
| `scripts/hero_rig.gd` + `scenes/hero_rig.tscn` | 见第 5 节专项 | **最高** | 部分 |
| `scripts/enemy.gd` | `CharacterBody3D→CharacterBody2D`；9 种行为的方向/距离 Vector3→Vector2；Sprite3D→Sprite2D；`summon_requested` 签名；`Fx` 调用 | 中 | 大部分 |
| `scripts/guard_soldier.gd` | 同上；沿用 HERO_RIG 2D 版 | 中 | 大部分 |
| `scripts/tower.gd` | `StaticBody3D→StaticBody2D`；`dir.rotated(Vector3.UP, spread)` → `Vector2.rotated(spread)` | 低 | 是 |
| `scripts/projectile.gd` / `enemy_shot.gd` | `Node3D→Node2D`；SphereMesh→Sprite2D/Polygon2D；命中距离改 `world_pos` | 低 | 是 |
| `scripts/crystal.gd` | `StaticBody3D→StaticBody2D`；CylinderShape3D→CircleShape2D；OmniLight3D→PointLight2D 或颜色叠加；TorusMesh 修复圈→`Line2D` 画圆 | 中 | 部分 |
| `scripts/barracks.gd` | `Node3D→Node2D`；5 个 BoxMesh 视觉→Sprite2D/Polygon2D | 低 | 是 |
| `scripts/pickup.gd` | `Node3D→Node2D`；Label3D→Label；删 `camera.unproject_position`，鼠标直接比屏幕距离 | 低 | 是 |
| `scripts/camera_rig.gd` | `Node3D→Node2D`；Camera3D→Camera2D；offset 插值→zoom 插值；h/v_offset→Camera2D.offset 抖动 | 中 | 否 |
| `scripts/wave_manager.gd` | 仅 `spawn_requested` 与 `edge_position()` 的 Vector3→Vector2；**波次表、倍率、伏击逻辑全不动** | 低 | 是 |
| `scripts/fx.gd` | 3 个 `shader_type spatial` → `canvas_item`；CPUParticles3D→CPUParticles2D；AnimatedSprite3D→AnimatedSprite2D；`flash(Sprite3D)`→`flash(Sprite2D)`；删 billboard/look_at | **高**（视觉手感） | 部分 |
| `scripts/art.gd` | 贴图路径不变；`GRASS` 从「平铺地面」改为 tile atlas | 低 | 否 |
| `scripts/hud.gd` + 全部面板 | **不改**（实测无 3D 依赖） | 无 | — |
| `Meta/Balance/Cards/Events/Equipment/ThemeCatalog/Sfx/Music` | **不改** | 无 | — |
| `project.godot` | `default_clear_color` 可保留；`msaa_3d=2` 对 2D 无效可删；新增 tile 相关渲染设置 | 低 | 否 |

---

## 5. 最大风险专项：HeroRig 2D 化

现状（实测）：

- `scenes/hero_rig.tscn` 407 行：`Skeleton3D` + 16 根骨骼 + **26 × BoneAttachment3D** + **26 × Sprite3D** + `AnimationPlayer`。
- `ANCHORS` 只有 **S / N / E** 三向（与你已知的技术欠账一致），W 靠 E 翻转，NE/SE 缺失。
- 8 个动画 `.tres` 轨道：`tracks/N/type = "position_3d" | "rotation_3d"`，`path = NodePath("Skeleton3D:bone_name")`，关键帧含 Quaternion 四元数与 Vector3。

### 5.1 两种策略（需要你选）

| 策略 | 做法 | 优点 | 代价 |
|---|---|---|---|
| **B-rig-1：完整 2D 骨架（推荐）** | `Skeleton3D→Skeleton2D`、`BoneAttachment3D→Node2D 挂点`、`Sprite3D→Sprite2D`；写一次性脚本批量转 8 个 `.tres`：`position_3d→position_2d`、`rotation_3d→rotation_2d`、`Skeleton3D:→Skeleton2D:`、四元数→绕 Z 轴角度、Vector3→Vector2 | 真正的 2D 等角，分件换装能力保留，与 8 向锚点一并解决 | 转换脚本 + 26 部件遮挡顺序人工复核；四元数→角度需逐动画验证 |
| **B-rig-2：混合渲染（兜底）** | 保留现有 3D HeroRig，用 `SubViewport` 单独渲染角色（透明背景）贴到 2D 场景 | 骨架/动画/换装**零改动**，风险最低 | 每个角色一个 SubViewport，性能与排序复杂；本质不是纯 2D |

建议：**Phase 3 先试 B-rig-1，用 `hero_walk` 单动画做原型**；若四元数转换后动作明显错误，切 B-rig-2 兜底，不阻塞其他阶段。

### 5.2 8 向锚点补齐

路线 B 的输入映射天然产出 8 个方向，锚点必须同步补齐：

```
原画：S, SE, E, NE, N（5 向）
翻转：W ← E,  NW ← NE,  SW ← SE（3 向）
人工复核：惯用手、武器持握、披风、装备徽记、受光方向（左上方主光）
```

`ANCHORS` 表从 3 向扩到 5 向原画，翻转向复用对应锚点并置 `flip_h`。这与 `art-direction.md` 第 59–60 行完全一致，不需要你重新拍板方向定义。

### 5.3 动画转换验收

- 8 个动画全部播放不报错；
- `idle/walk` 脚底基线不抖动、不爬像素；
- `attack_melee/attack_wave` 武器握点不脱手；
- 26 部件叠放顺序（披风最底、武器最前）在 2D 下仍正确；
- 8 向切换时受光方向一致。

---

## 6. 分阶段实施（每阶段可跑、可验、可回退）

> 前置动作：先建独立分支并做基线快照；确认现有 6 个新增文件（探针/截图/报告）的 Git 归属后再动工。

| 阶段 | 内容 | 验收方式 | 回退点 |
|---|---|---|---|
| **P0 ✅** | 建分支 + 基线快照 + Godot 4.7.2 等角 API 冒烟（实测推翻 3 处假设：`tile_shape`、半格偏移公式、`erase_cell`） | 15 PASS/0 FAIL，见 `route-b-p0-report.md` | 删分支，回基线 |
| **P1 ✅** | 坐标层 + 投影校准：S 定位 / G 铺砖 / S 逆拾取 | 4/4 S 投影命中 tile 中心 + y-sort 单测通过，见 `route-b-p1-report.md` | 保留 main.gd 旧版副本 |
| **P2 ✅** | 静态单位：水晶 / 4 塔 / 兵营 / 6 石柱进 y-sort 层 + 菱形场地 | 2401 格四角精确 + 遮挡链通过，见 `route-b-p2-report.md`；矮墙未纳入原型 | 回 P1 |
| **P3 原型✅** | HeroRig 2D 化·单动画原型（B-rig-1）：walk 转换 + 16 骨骼 + 12 部件驱动 | 8/8 自检 + 4 帧视觉通过（腿/臂交替、无扭曲），见 `route-b-p3-rig-report.md`。**实测推翻旧风险判断**：8 动画全是绕 Z 伪 3D，转换是机械映射非重做 | 回 P2 或切 B-rig-2 |
| **P3 全量✅** | 8 动画批量转换 + 2D HeroRig 场景（含武器装备层 + 8 向锚点） | 转换器 8/8 PASS（44 轨道）；rig 探针 11/11 PASS；见最终报告 §5.2 | 回 P3 原型 |
| **P4✅** | 动态单位：英雄 / 9 种敌人 / 守军；8 向 WASD + 鼠标瞄准 | 战斗闭环探针含此路径；桌面手感实测待用户确认（R3/R5） | 回 P3 |
| **P5✅** | 战斗闭环：投射物 / 近战扇形 / Fx shader 2D化 / 拾取 | 验收探针 **29 PASS / 0 FAIL / 2 SKIP**；0 SCRIPT ERROR | 回 P4 |
| **P6✅** | 精致地图素材替换 + 性能与清理（删 3D 残留、检查 `class_name` 缓存重建） | 2401 格 TileMapLayer + 40 装饰；离屏截图确认；headless 冒烟 0 SCRIPT ERROR | 回 P5 |

每个阶段结束都跑一次：

```bash
GODOT="/c/Users/11265/AppData/Local/Microsoft/WinGet/Packages/GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe/godot.cmd"
"$GODOT" --headless --path "D:/超級混亂" --editor --quit   # 新增 class_name 后重建缓存
"$GODOT" --headless --path "D:/超級混亂" res://tools/acceptance_probe.tscn --quit-after 1200
```

截图验收沿用离屏方式（窗口移出屏幕、跑完即退、不推 localhost 预览），不占用对话界面。

---

## 7. 风险登记

| ID | 风险 | 严重度 | 缓解 / 兜底 |
|---|---|---|---|
| R1 | HeroRig 四元数→2D 角度转换后动作错乱 | **最高** | 单动画原型先行；失败切 B-rig-2 混合渲染 |
| R2 | 8 向锚点缺 NE/SE，切换时人物/武器跳位 | 高 | 与 P3 同批补齐；5 原画 + 3 翻转 |
| R3 | 8 向 WASD 手感与预期不符 | 高 | 输入映射是独立模块，可单独回退；必须你桌面实测 |
| R4 | y-sort 抖动（脚底原点不统一） | 中 | 所有 actor sprite 统一脚底原点；P2 用占位块先验证 |
| R5 | 鼠标瞄准偏移（uniso 与 zoom 叠算错） | 中 | zoom 参与逆变换；P4 用准星叠加截图核对 |
| R6 | Fx shader 转 canvas_item 后光感变味 | 中 | 3 个 shader 逐个迁移，保留旧版对照截图 |
| R7 | 波次/存档被误改 | 低 | 逻辑层列禁改清单；每阶段复跑 29 PASS 探针 |
| R8 | 大量 TileMapLayer + y-sort 性能 | 低 | 2304 tile、atlas 32 MiB，预算充足；P6 实测帧时 |

---

## 8. 达成标准（可量化）

1. **功能不回退**：现有验收探针保持 `29 PASS / 0 FAIL`，2 项 SKIP 由桌面实测补齐。
2. **真等角**：tile 中心坐标符合投影公式；地面为 64×32 等角网格，非 3D 平面贴图。
3. **遮挡正确**：角色绕石柱 / 水晶 / 塔前后移动，y-sort 无跳变。
4. **8 向可读**：英雄 8 向动画无抖动、武器不脱手、受光一致。
5. **手感正常**：WASD 屏幕方向、左键近战、右键元素技由你桌面实测确认。
6. **画面精致**：地图细节用可验收数值衡量——64×32 基础格 + 128×64 焦点格、32–48 主色、单季 atlas ≤2048×1024（16 MiB）。
7. **无解析错误**：headless 冒烟 0 SCRIPT ERROR。

---

## 9. 待你确认

| 编号 | 问题 | 我的建议 |
|---|---|---|
| **Q1** | 接受「逻辑坐标 `world_pos` 不动，只换投影」的口径吗？ | 接受。这是把风险从「全面重写」压到「分批迁移」的唯一前提 |
| **Q2** | HeroRig 选 B-rig-1（完整 2D 骨架）还是 B-rig-2（SubViewport 混合兜底）？ | 先试 B-rig-1 单动画原型，失败切 B-rig-2 |
| **Q3** | 是否先在 P3 补齐 NE/SE 锚点再继续？ | 是。与骨架转换同批做，避免二次返工 |
| **Q4** | tile 规格确认 64×32、角色显示 64px（scale 0.5）吗？ | 确认。这决定素材采购规格，不宜中途改 |
| **Q5** | 是否授权我建分支并开始 P0？（本轮不动手） | 等你回复 Q1–Q4 后再动手；未授权不改任何源码 |

---

## 10. 方案边界

- 本轮**只出方案**，未改任何工程源码、场景、资源，也未下载素材。
- 所有 Godot API 行为（尤其 `TileMapLayer` 等角模式）**尚未在本机 4.7.2 实测**，列为 P0 冒烟项，不把文档描述当实测结论。
- `art-direction.md` 第 13 行写有「可保留 3D 地形」；若你确认走路线 B，该句需同步改为「采用 2D 等角 TileMapLayer」，但这属于文档更新，等你点头后再改。
- 路线 B 是难回退项，但通过分支 + 分阶段 tag + 逻辑层禁改清单，可把回退成本压到「丢弃分支」级别。
