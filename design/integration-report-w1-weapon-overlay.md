# W1 武器外型双层合成 · 引擎接入报告

日期：2026-12-21
范围：无剑底板 + 武器覆盖层接入引擎，6 种武器全部可掉出/显示。
前置验收：`acceptance-report-hero-nosword.md`（40/40）、`acceptance-report-gear-weapon.md`（240/240）。

## 一、结论

**接入完成并验证通过。** 6 武器 × 5 动作 × 8 向双层合成在引擎内正确对位；无武器时回落含剑版（向后兼容）；换装即时换外观；主场景实机冒烟无脚本错误。

## 二、改动文件

| 文件 | 改动 |
|---|---|
| `scripts/hero_rig.gd` | 新增 `Sprite_weapon_overlay`（与 body 同级挂 rig 根，z=6，复用 `_apply_flat_body` 对齐）；新增 `set_weapon_overlay()` / `sync_weapon_frame()`；`hide_character_parts()` 一并隐藏武器层 |
| `scripts/hero.gd` | body 贴图在「有武器 variant 且动作∈5」时走无剑底板，否则回落含剑版；新增 variant 加载/武器层路径/缓存/刷新逻辑；`_set_frame()` 统一同步 body+武器层 frame；换装/转向/动作/复活/动作结束全刷新；variant 变化时清 body+武器层缓存 |
| `scripts/equipment.gd` | 新增 `WEAPON_VARIANTS`（6 code→中文名）；`roll()` 里武器外型与品级解耦、随机选 variant 写入 `item["variant"]`，`base` 用外型中文名；战斧/钉锤/弯刀入掉落池 |
| `assets/sprites/` | 新增 40 张 `hero_*_nosword_*.png` + 240 张 `gear_weapon_*.png`（含剑 40 表未动） |
| `tools/w1_overlay_probe.gd/.tscn` | 引擎内逻辑探针 |
| `tools/w1_shot_probe.gd/.tscn` | 引擎内 6 武器视觉截图探针 |

## 三、设计决策

1. **不复用 `wield`**：`wield` 是挂在 hand_r 骨骼上的分件锚点体系（128px 锚点 + scale 0.5），而武器层是 4096×576 整图。两者坐标系不同，复用会错位。改为新增与 body 同级的整图 sprite，复用 `_apply_flat_body` 的 scale/offset（两张图同尺寸 8 帧、baseline 518，天然一致）。
2. **外型与品级解耦**：品级（grade）只决定词条数/伤害，外型（variant）独立随机。这样 6 种武器在任意品级都能掉出，不破坏数值平衡。
3. **向后兼容**：无 variant（旧存档/未装备）→ 含剑版，角色不会空手；`attack_wave` 等无武器层动作也回落含剑版。
4. **剑气缺素材不影响**：运行时 `_wave()` 播放的是 `attack`（与近战共用表），根本没有 `attack_wave` 动作表，故 8 组剑气武器层未产不阻断接入。

## 四、验证结果

| 项 | 方法 | 结果 |
|---|---|---|
| 脚本编译 | Godot headless 重建类缓存 | 3 脚本注册成功、无 Parse Error |
| 素材导入 | `--editor --quit` | 280 张新图生成 .import |
| 双层合成逻辑 | `w1_overlay_probe` | 6×5×8=240 组全过，fails=0 |
| — body 走无剑底板 | 同上 | 240/240 |
| — 武器层路径正确 | 同上 | 240/240 |
| — frame/hframes 同步 | 同上 | 240/240 |
| — scale/offset 对齐 | 同上 | 240/240 |
| — 换装/回落 | 同上 | 通过 |
| 引擎视觉 | `w1_shot_probe` 6 武器截图 | 对位正确、无双剑/空手 |
| 主场景冒烟 | headless --quit-after 180 | 退出码 0，无脚本错误 |
| 可见窗口实机 | 窗口 --quit-after 240 | 退出码 0，无脚本错误 |

## 五、修复的真 BUG

- **`_atlas_cache` 未随 variant 失效**：换装后 body 贴图缓存仍返回旧的含剑版，导致装备武器后身体仍带剑。已在 `_load_weapon_variant()` 中清 `_atlas_cache`。
- **无武器时空手**：`_atlas_path` 初版无条件优先无剑底板，导致无武器装备时角色空手。已改为「有 variant 才用无剑底板」。

## 六、边界

| 事项 | 状态 |
|---|---|
| attack_wave 剑气武器层 | 规格锁定禁产（缺剑气 body 表）；运行时无此动作，不影响 |
| 其余 8 装扮槽（head/body/neck/hand/leg/shin/foot/cape）覆盖层 | 提示词已备（全量包 720 组），素材未产，未接入 |
| 存档兼容 | 旧武器 item 无 variant → 回落含剑版，安全 |

---

银橙AI出品，官网 https://yinchengai.cn/，反馈邮箱：yincheng@yinchengai.cn，微信公众号：银橙AI。
