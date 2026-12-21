# 森林狼 attack / hurt / death 动作规格与生成参数

- 日期：2026-12-18
- 角色：Pixellab `ForestWolf` `a63d4bb6-7ab4-4e46-a441-9fa7ede44807`（v3 + 参考图，4 向，112×72）
- 现有动画：`wolf_idle_south`（8f）、`wolf_walk_south`（8f），均已接入工程
- 目标：补 **attack / hurt / death** 三个整图逐帧动作，保持同一设计、同一 52 色锁色板、真透明

## 一、额度现状（阻塞点）

- 2026-12-18 11:30 查账：`generations_remaining = 0`、`generations_used = 44 / total = 40`、`credits = $0.00`、`subscription = trial`。
- 需要 **3 gen**（pixminimax 4–8 帧每向 1 gen）：attack 1 + hurt 1 + death 1。
- 额度恢复（或升级方案）后，直接按下面第三节的参数发三次 `animate_character` 即可。

## 二、三个动作的设计（接入口径）

| 动作 | 帧数 | fps | loop | 播放规则 |
|---|---|---|---|---|
| attack | 8 | 12 | 否 | 进行近战命中（`_hit_target` / `_tick_hero_contact` 造成伤害）时触发，播 0.45s 后回 idle/walk |
| hurt | 4 | 12 | 否 | 单次受伤（伤害量 ≥1，排除燃烧/中毒每帧小跳）时触发，播 0.25s 后回 idle/walk；期间打断 attack |
| death | 8 | 10 | 否 | 血量归零触发：停碰撞、离组，播完（0.8s + 0.15s 缓冲）后 `queue_free`；替代旧爆炸占位特效 |

- 均为单向 `south`（侧视朝右），引擎用 `flip_h` 处理左右。
- 色板：沿用 52 色并集，`max_colors=52`；画布/放大沿用 768×768、5× NEAREST、基线 y=660。
- 姿势要求：attack = 压低身体向前扑咬（张口、前爪蹬地、尾巴平衡）；hurt = 向后缩身、闭眼/眯眼、耳朵后贴；death = 侧倒趴地、四肢松软、尾巴垂地（最后帧稳定不抖动）。
- 必须延续同一设计：深蓝灰毛、冷青/苔绿阴影、旧金颈圈、冰蓝眼；禁止换色/换形。

## 三、三次调用参数（额度恢复后照发）

公共参数：

```json
{
  "character_id": "a63d4bb6-7ab4-4e46-a441-9fa7ede44807",
  "mode": "pixminimax",
  "directions": ["south"],
  "max_colors": 52,
  "palette": ["#040215","#08041B","#0A1A29","#0C1123","#0C416C","#0D0B1C","#0D1F2D","#132330","#1A2B37","#241A21","#24363D","#283A40","#2B4D5E","#3090A4","#314349","#36251E","#362D28","#369CB7","#3A6070","#3D5154","#434154","#475C61","#4D3415","#506D6F","#55787B","#588080","#5C3422","#5E6067","#5F8686","#623D1B","#68A1A1","#6B9291","#6C7677","#71604C","#73461F","#7A4D21","#7C9A97","#7EA9A7","#885A23","#8DBCB8","#9CC7C5","#9F6831","#A7D6D2","#B27732","#B78236","#BF8429","#C99633","#CF9E43","#D9A23B","#E7B650","#F1C550","#FBDC6C"]
}
```

### 1) attack

```json
{
  "animation_name": "wolf_attack_south",
  "template_action": null,
  "frame_count": 8,
  "keep_first_frame": false,
  "subject_description": "forest wolf with dark blue-grey fur, moss green and cyan shading, old gold collar, standing on all four legs in side profile facing right",
  "initial_pose": "crouched low on all four legs, side profile facing right, ready to lunge",
  "action_description": "lunging forward and biting with open jaws, front paws pushing off the ground, body stretched forward, tail balancing behind, then snapping back to the crouched ready pose; quadruped wolf attack on all four legs"
}
```

### 2) hurt

```json
{
  "animation_name": "wolf_hurt_south",
  "template_action": null,
  "frame_count": 4,
  "keep_first_frame": false,
  "subject_description": "forest wolf with dark blue-grey fur, moss green and cyan shading, old gold collar, standing on all four legs in side profile facing right",
  "initial_pose": "standing on all four legs, side profile facing right",
  "action_description": "flinch backward in pain, body recoils, head pulled back, ears flattened, eyes squinting, then recovering toward the standing pose; quadruped wolf hit reaction"
}
```

### 3) death

```json
{
  "animation_name": "wolf_death_south",
  "template_action": null,
  "frame_count": 8,
  "keep_first_frame": false,
  "subject_description": "forest wolf with dark blue-grey fur, moss green and cyan shading, old gold collar, standing on all four legs in side profile facing right",
  "initial_pose": "standing on all four legs, side profile facing right",
  "action_description": "collapsing and falling onto its side, legs giving way and sliding out, head dropping to the ground, staying motionless lying flat on the ground by the last frame; quadruped wolf death collapse"
}
```

> 注意：`template_action` 与 `subject_description`/`initial_pose` 不能同时传（上次实测会报错，重试不扣费）。三条都用自定义 pixminimax，不传 `template_action`。

## 四、拿到帧后怎么落盘与接入

1. 下载到 `design/reference/pixellab_test/wolf_v3/{attack_south,hurt_south,death_south}/f0..N.png`。
2. 跑 `python tools/build_wolf_pixellab_pack.py`：自动识别存在的动作目录，5× NEAREST 映射 `(34+5x, 150+5y)`、基线 102→660，输出 768×768 分帧与横向精灵表 `wolf_attack_sheet.png` / `wolf_hurt_sheet.png` / `wolf_death_sheet.png`。
3. 把三张表复制到 `assets/sprites/wolf_attack.png`、`wolf_hurt.png`、`wolf_death.png`，跑 `godot --headless --path . --import`。
4. `scripts/enemy.gd` 已预接状态机（见下）：检测到对应表即自动启用；缺表时回落到现有 idle/walk 行为，不会报错。
5. 复测：`tools/wolf_probe.tscn` 扩展检查 attack/hurt/death 切换、帧数、死亡后对象回收。

## 五、enemy.gd 预接状态机（本次已落地）

- 可选表：`res://assets/sprites/{wolf_attack,wolf_hurt,wolf_death}.png`；`ResourceLoader.exists` 检测，缺则 `null`。
- 帧数按表宽/表高自动推算（方帧）。
- 触发：
  - attack：`_hit_target` / `_tick_hero_contact` 实际命中时 `_attack_left = 0.45`
  - hurt：`take_damage` 中 `amount ≥ 1.0` 且当前未处于 hurt → `_hurt_left = 0.25`，同时清零 `_attack_left`
  - death：`hp <= 0` 且有 death 表 → 停碰撞、退出 `enemies` 组、播死亡帧、`0.8+0.15s` 后 `queue_free`；无 death 表则维持旧的爆炸特效 + 立即 `queue_free`
- 死亡期间 `_physics_process` 只推进死亡帧，不再走 AI。
