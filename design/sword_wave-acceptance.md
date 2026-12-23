# 飞行剑气弹体（sword_wave）素材验收报告

> 日期：2026-12-21 · 交付目录：`C:/Users/11265/Doubao/chats/2026-12-18/new-chat-2/art_delivery/sword_wave`
> 对应提示词：`design/prompts-sword-energy-projectile.md`；规格来源：`design/spec-card-hero-wave-actions.md` §十
> 结论：**PASS，已入库并接入英雄弹道**。这是补上 §十「飞行剑气本体视觉」独立缺口——此前英雄射出的是 `projectile.gd` 程序菱形色块。

## 1. 独立复测（不采信生成方 QA 自报）

用 `tools/verify_sword_wave_assets.py` 硬编码 8 色板（不读生成方 manifest 的色票），重读交付 PNG 逐项核，结果 **42/42 PASS**，原始数据 `design/sword_wave_assets_verify.json`。

中途一处 FAIL 是**脚本坐标写错**：把尖端亮色取在画布最右列（x=60–63），但素材 bbox 最右只到 x=55，实际尖端亮色在 x=52–55。改为按 bbox 右端 4 列取值后全过——脚本错，非素材问题。

| 检查组 | 结果 |
|---|---|
| 尺寸 256×32 RGBA、alpha 二值 0/255 | PASS |
| 色数 6（≤16）、全部在 8 色板子集、0 表外色 | PASS |
| 同色相邻率 0.672–0.749（≥0.55）、孤立像素 0（≤0.05） | PASS |
| 每帧宽 50–52、高 23、宽高比 2.17–2.26（40–56 / 18–26 / 2–2.5） | PASS |
| 左右留白 ≥4px（左 min 4、右 min 8） | PASS |
| 4 帧哈希唯一、pose diff min 0.337、无 2 姿态交替（F0≠F2、F1≠F3） | PASS |
| 质心漂移 1.52px（≤4）、宽高漂移 4.0%/0%（≤5%） | PASS |
| 尖端亮色在右、尾迹冷青在左、4 帧方向一致不反转 | PASS |

**目视复核**：单帧主图为银白新月气刃（非能量球/火焰），4 帧刃身厚度与尾迹条数差异肉眼可辨，灰蓝/林绿/夜幕三种实战底色下均清晰可读。

## 2. 入库

- `assets/fx/sword_wave.png`（64×32×4 帧横表，879 B）+ Godot `.import`
- `data/vfx/manifest.json` 增加 `sword_wave`：`frame_size=[64,32]`、`frame_count=4`、`fps=16`、`loop=true`、`anchor=[0.5,0.5]`、`colours_max=16`。effects **31 → 32**
- 色调 `#E5EBEE` 主银白、`#4D8280/#A5D7D8` 冷青尾迹，与已验收地砖/P0/P1 同一色板体系

## 3. 接入（战斗数值零改动）

`scripts/hero.gd` 的 `_wave()` 传入 `visual_effect_name="sword_wave"`：

```gdscript
shot.launch(world_pos, dir, PROJECTILE_SPEED, _damage(base_damage + (level - 1) * 4.0), true, null, element, 0, false, "sword_wave")
```

`projectile.gd` 现有 `visual_effect_name` 参数与优先级逻辑直接复用，弹道类零改动：
- **无元素**英雄弹道 → 播 `sword_wave` 贴图，取代程序菱形色块
- **有元素**英雄弹道 → 仍优先播 `{element}_shot`（P1 元素特效不浪费）
- 命中特效：有元素 `{element}_impact`，无元素保持 `Fx.impact` 程序命中
- `_face_velocity()` 按等角投影后的屏幕速度方向旋转，素材 baked 水平向右，方向正确

## 4. 引擎验证

- **剑气专项探针 `tools/sword_wave_probe.tscn` 15/15 PASS**：manifest 32 effects、sword_wave 注册/路径/64×32/4 帧/loop、Fx 取 4 帧循环、无元素弹用 4 帧剑气贴图且无程序菱形回落、屏幕方向旋转正确、有元素仍优先 6 帧 `{element}_shot`、无 visual_effect 的纯回落菱形路径未变、英雄 `_wave()` 实测传 `visual_effect=sword_wave` 且走 4 帧剑气。
- 回归塔箭探针 **13/13 PASS**、P1 元素探针 **59/59 PASS**（修正了写死 29 effects 的过期断言，改为 ≥28 下限）、编辑器编译 0 错误、主场景无头冒烟 0 脚本错误（仅退出时 3 resources 占用无害警告）。

## 5. 预留 / 可选

- 剑气命中特效（`sword_wave_impact`）未做：无元素命中仍是程序 `Fx.impact`，不影响可玩性，属可选优化
- `attack_wave` 8 向角色动作表本身合格（独立审查全过），保留使用；其剑尖高光与本飞行弹体互补，不冲突
- 所有实机手感类事项按用户要求继续往后
