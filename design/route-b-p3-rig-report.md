# 路线 B · P3 阶段报告：HeroRig 2D 化（B-rig-1 单动画原型）

- 日期：2026-12-16
- 分支：`route-b-iso2d`
- 引擎：Godot 4.7.2.stable（本机 WinGet 安装）
- 状态：**单动画原型成功，B-rig-1 路线可行性已验证**
- 本轮范围：只新增 `tools/p3_*` 原型与本报告；未改任何被跟踪源码

---

## S1 结论摘要

1. **B-rig-1 可行，且比预估简单得多。** 关键发现：现有 8 个 3D 动画资源**全部是绕 Z 轴旋转 + 纯 XY 平面位移**（实测 176 个四元数 key，x/y 分量全为 0，Z 位移全为 0）。它们本质是"用 3D 容器存的 2D 骨骼动画"，转换是**机械格式映射**，不是重做动画。
2. **单动画原型 8/8 数值自检通过 + 视觉通过**：`hero_walk.tres` 转成 Skeleton2D VALUE 轨道后，16 骨骼 + 12 真实贴图部件完整驱动，四帧截图显示腿部前后交替、手臂反向摆动、躯干起伏正确，无倒退/散架/扭曲。
3. **转换公式已实测锁定**（见 S3），全量 8 动画共 **44 条轨道 / 1141 个 float**，同一转换器可一次处理。
4. **两个必须写进全量施工的坑**：① AnimationPlayer 的 `root_node` 默认是 `..`，轨道路径要按相对父节点写；② 骨骼在 Skeleton2D 下是嵌套的，轨道路径必须从骨架根逐级拼全（如 `root/thigh_l/shin_l`），不能用骨名直取。
5. 未改任何被跟踪源码，无残留进程，窗口离屏运行。

## S2 为什么要先推翻一个假设

方案 `route-b-plan.md` 曾把 P3 列为"最大回退风险：26×Sprite3D + 3D 四元数动画重做"。本轮实测把这个判断**修正**了：

| 项 | 方案原估 | 实测 |
|---|---|---|
| 动画性质 | 真 3D 四元数动画，需重做 | **伪 3D**：全部绕 Z 轴 + XY 位移，机械转换 |
| 非 Z 轴四元数 | 未知（风险） | 0 个（176 key 全检验） |
| 转换难度 | 高（重画 8 动画） | 低（写 1 个转换器 + 1 次批量） |

这是本阶段最有价值的发现：风险从"重做美术动画"降级为"写转换脚本"。

## S3 转换公式（实测验证，非文档推算）

源：`assets/anim/hero_walk.tres` 的 `position_3d` / `rotation_3d` 轨道 → 目标：Skeleton2D/Bone2D 的 VALUE 轨道。

```
① 位移：3D world → 2D 像素（y 取反，因为 3D y-up / 2D y-down）
   v2 = Vector2(v3.x, -v3.y) / 0.018 * 0.5
   验证：root t=0 源 (0.054,0.792,0) → 目标 (1.5,-22.0)，实测 ✓

② 旋转：绕 Z 四元数 → 2D 角，且取反（3D 逆时针+ → 2D 顺时针+）
   angle3 = 2 * atan2(q.z, q.w)
   angle2 = -angle3
   验证：thigh_l k=2 源 q=(0,0,-0.1395,0.9902) → angle2=+0.28 rad，实测 ✓

③ 轨道路径：Skeleton2D 下骨骼是嵌套节点，必须拼全路径
   "Skeleton3D:thigh_l" → "Skeleton2D/root/thigh_l:rotation"
   验证：Skeleton2D/root/thigh_l/shin_l 逐级可达，实测 ✓

④ AnimationPlayer.root_node 默认 ".." → 轨道路径相对其父写
   验证：track0="Skeleton2D/root:position" 能驱动，实测 ✓
```

倍数说明：`1/0.018` 是 3D world→128px 图坐标；`*0.5` 是 P1/P2 已定的"128px 原图缩到 64px"口径，两者都沿用项目既定值，未新发明。

## S4 数值 + 视觉双证

**数值自检（8/8 PASS）**
```
骨骼数=16                chest 嵌套路径正确
部件贴图=12              3D walk 加载成功 (length=0.66)
位移轨道 converted_pos=1  旋转轨道 converted_rot=7
thigh_l 样例 -angle3=0.28  root 位置被动画驱动 (1.5,-22.0)
部件随骨骼移动 global=(0,-29)
动画实测驱动：thigh.rot +0.187→+0.230→-0.089→-0.202；shin 同步反向
```

**视觉验证（4 帧 + 细节放大，均已归档 `design/rig-frames/`）**
```
t=0.00  双腿并立偏右摆    t=0.165 左腿前跨右腿后蹬
t=0.330 双腿回收中        t=0.500 右腿前跨左腿后蹬
细节帧：绿夹克/蓝发/红白鞋完整，肩-臂-腿-脚关节拼接自然，无断裂/错位/镜像错乱
```

## S5 全量转换工作量（已统计）

| 动画 | 轨道数 | 位移 | 旋转 | float 值 |
|---|---|---|---|---|
| hero_attack | 6 | 0 | 6 | 144 |
| hero_attack_melee | 6 | 0 | 6 | 144 |
| hero_attack_wave | 4 | 0 | 4 | 96 |
| hero_dead | 4 | 1 | 3 | 69 |
| hero_guard | 7 | 1 | 6 | 82 |
| hero_hurt | 4 | 0 | 4 | 96 |
| hero_idle | 5 | 1 | 4 | 87 |
| hero_walk | 8 | 1 | 7 | 423 |
| **合计** | **44** | **3** | **41** | **1141** |

8 个动画共用同一转换函数（原型里的 `_convert_walk()` 改成接受 `path` 参数即可），预计一次批量转换完成，无需逐个人工调。

## S6 全量施工仍需处理的 3 个耦合点（原型未覆盖）

| 耦合点 | 现状 | 全量方案 |
|---|---|---|
| `set_direction()` | 3D 用 `set_bone_pose_position` 按 S/N/E 锚点摆骨 | 改成设 Bone2D.position；**仍需补 NE/SE/NW/SW 四向锚点**（原有欠账） |
| `_face_camera()` | `_process` 里用 `Basis.looking_at` 朝 2D 无意义 | 2D 版删掉，改为按英雄朝向切方向贴图（逻辑在 hero.gd，不在 rig） |
| `Sprite3D` API | `set_part` 返回 Sprite3D、`flip_h`、`modulate` 等 | 类型换 Sprite2D；`pixel_size`/`alpha_cut` 等在 2D 不存在，移除 |

另外：原型只挂了 12 个 body 部件，**披风/装备/wield 武器**共 12 片未在原型中验证，但它们是同样的 BoneAttachment→Bone2D 映射，机制相同。

## S7 边界与待确认

- **原型是独立场景**：`tools/p3_rig_proto.gd/.tscn` 与 `tools/p3_api_probe.gd/.tscn`，未接入 `main.gd`。
- **只验证了 walk 一个动画**：其余 7 个规律性极强（同轨道类型、同四元数轴），但未逐个截图。
- **视觉规格**：原型用 64px 角色（scale 0.5）在深色背景上验证姿态，未放进等角地图场景（那是 P5 战斗闭环的事）。
- **未验证真机流畅度**：动画转换正确性已证，运行性能（44 轨道 × VALUE 插值）需在 P5 实机看。

**产出**：`design/route-b-p3-rig-report.md`、`design/rig-frames/`（4 帧 + 拼图）、`tools/p3_rig_proto.gd/.tscn`、`tools/p3_api_probe.gd/.tscn`。

**下一阶段建议**：P3 全量转换——把原型转换器抽成 `tools/rig_converter.gd`，批量转 8 动画 + 搭完整 2D HeroRig 场景（含武器/装备层 + 8 向锚点），跑全部 8 动画截图回归。这一步开始改被跟踪源码前，我会先备份 hero_rig.tscn/hero_rig.gd 并等你授权。

银橙AI出品，官网 https://yinchengai.cn/，反馈邮箱：yincheng@yinchengai.cn，微信公众号：银橙AI。
