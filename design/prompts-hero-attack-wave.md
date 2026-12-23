# 英雄 attack_wave（劍氣）8 向動作表 · 完整生成提示詞（可直接複製）
> 日期：2026-12-21 · 來源：`design/spec-card-hero-wave-actions.md`（`tools/gen_hero_attack_wave_prompt.py` 自動拼裝，改規格卡後重跑同步）
> 用途：補缺口清單第 1 項——劍氣獨立動作表。一次只出 1 向 × 8 幀橫表 `hero_attack_wave_<DIR>.png`（4096×576），過了再出下一向。
> 中英分段：每個方向內「中文兩塊（正向＋反向）」與「English 兩塊（positive＋negative）」各自成塊、不穿插；複製時整段貼。
> 命名/落地：`assets/sprites/hero_attack_wave_<DIR>.png`；驗收 `python tools/review_hero_actions.py <橫表> design/reference/hero_se_actions/combat_actions_manifest.json`。
> 硬提醒：氣刃只 F3/F4 兩幀、寬 ≤4px 長 ≤32px；F7 回 idle F0；8 向全原畫禁鏡像；F0 即時發射已定案，素材不必為此調整。

## 方向索引
| # | DIR | 方向 | 參考幀（底圖） | 引擎檔名 |
|---|---|---|---|---|
| 1 | `S` | 正面朝向镜头（南向），全身正面 | `hero_walk_S.png` 第 1 幀 | `hero_attack_wave_S.png` |
| 2 | `SE` | 斜向畫面右下的 3/4 前視（東南向） | `hero_walk_SE.png` 第 1 幀 | `hero_attack_wave_SE.png` |
| 3 | `E` | 畫面右側的正側面（朝右，東向） | `hero_walk_E.png` 第 1 幀 | `hero_attack_wave_E.png` |
| 4 | `NE` | 斜向畫面右上的 3/4 背面（東北向） | `hero_walk_NE.png` 第 1 幀 | `hero_attack_wave_NE.png` |
| 5 | `N` | 正背面，背對鏡頭（北向） | `hero_walk_N.png` 第 1 幀 | `hero_attack_wave_N.png` |
| 6 | `NW` | 斜向畫面左上的 3/4 背面（西北向） | `hero_walk_NW.png` 第 1 幀 | `hero_attack_wave_NW.png` |
| 7 | `W` | 畫面左側的正側面（朝左，西向） | `hero_walk_W.png` 第 1 幀 | `hero_attack_wave_W.png` |
| 8 | `SW` | 斜向畫面左下的 3/4 前視（西南向） | `hero_walk_SW.png` 第 1 幀 | `hero_attack_wave_SW.png` |

---

## 1. attack_wave · `S` · 正面朝向镜头（南向），全身正面
> 底圖/參考：`hero_walk_S.png` 第 1 幀（裁自 `assets/sprites/hero_walk_S.png` 第 1 幀，僅供人物設計與畫法，姿勢按分幀重畫）

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【输出硬约束 — 全部满足，缺一即退】
1. 真透明底 RGBA（alpha=0），不要把棋盘格画进图；若无法透明，改用纯洋红 #FF00FF 纯色底并在交付说明注明。
2. 锁定 64 色色板（见第 11 条），成品像素级颜色必须是这 64 色的子集，禁止新增色；同一平涂区域颜色完全一致（同色相邻率 ≥55%），禁止像素噪声抖动。
3. 原生像素格 1:1 交付，禁止小图放大、重采样、抗锯齿。
4. 手绘像素画，非 3D 渲染：离散色阶块按形体走向铺色、分段关节、选择性深蓝灰轮廓（禁纯黑粗边）、左上 315° 冷主光 + 底部环境反光。
5. 眼睛 6 层：深色眼眶 / 暖白眼白 / 带深浅的虹膜 / 深色瞳孔 / 冷白高光点 / 下睑反光。
6. 画布 512×576 / 帧，脚底基线 y=518 固定（±2px），角色内容区 y 60..518；水平质心漂移 ≤12px（剑气是站桩推送，不是前冲弓步）；头顶与剑尖不得出画，左右留白 ≥12px。
7. 每帧都是不同关键姿态，禁止复制同一帧、禁止 2 姿态交替充数（F0 与 F2、F1 与 F3 不得同姿）。
8. 最多 1–2px 贴地阴影，禁止整块椭圆大阴影。
9. 与参考帧同一角色同一设计：靛紫色头发高发髻+金色发圈、齐刘海、琥珀棕眼、绿色运动夹克（白色立领内衬+白色拉链）、深靛蓝长裤、红橙白底运动鞋、右手银色直剑金色十字护手；禁止换色/换装/换脸/换手。
10. 8 向全原画，禁止镜像翻转；画面内禁任何文字、Logo、水印、角标、星标或背景元素。
11. 色板（64 色）：#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

任务：同一角色的 attack_wave 剑气推送动作像素精灵表，8 帧单次（18 fps，约 0.444 秒，非循环，剑气脱手视觉帧 F3）。角色设计、配色、机位、像素密度与参考帧完全一致；参考帧只提供人物设计与画法，姿态按下列分帧重画。这是水平推送剑气，不是近战下劈；禁止照抄 attack 表的挥砍弧线。

【方向】正面朝向镜头（南向），全身正面
【画布】单帧 512×576 透明 PNG；横排 8 帧 → 4096×576；支撑脚脚底 y=518；角色内容 y 60..518；头顶、剑尖与剑气不出画（左右留白 ≥12px）。
【分帧关键姿态】
F0 起手：右脚微向后踏实，剑收至右胸前、剑身近乎水平，左手向后平衡，重心在后脚。
F1 蓄势：髋部微拧，剑向后收 2–4px，肩膀压低，发束向后蓄。
F2 推送起：前脚掌踩实但不前冲，右臂由胸前往前直推，剑身转水平、剑尖朝向画面前方，夹克下摆起动。
F3 剑气脱手：右臂推至七分满，剑尖前 1–4 格出现一抹极窄银白气刃（只用 #C9D9DC / #E5EBEE / #F6F9FA），手腕有明显推送停顿。
F4 推送定格：右臂全伸、剑尖最远，气刃延伸到最长（≤4 格），上身微前倾但不弓步，发束甩到最前。
F5 余劲：手腕微沉、剑尖下垂 10–15°，气刃消散（本帧起不得再有气刃），衣摆开始回落。
F6 收剑：剑沿原路线拉回右侧，重心回中，发束回落。
F7 回站：回到与 idle F0 一致的站姿，剑归右侧下垂，可无缝衔接待机。

【硬性要求】
- 这是站桩式水平推送：水平质心偏移 ≤12px，禁止前冲弓步、禁止跳起；支撑脚始终 y=518。
- 气刃只出现在 F3 与 F4 两帧，宽 ≤4px、长 ≤32px，紧扣剑尖方向，不得画成独立飞行的剑气弹；其余 6 帧禁止任何气刃、拖影或粒子。
- 禁止发光、光晕、过曝、彩虹、蓝紫火焰、能量球、文字或符号。
- 剑全程握在右手；不得换手、双手握持、多把剑或脱手；剑身不得出画、弯曲、断裂。
- 8 帧为 8 个不同关键姿态（F7 与 idle F0 同姿允许，其余 7 个互不相同），禁止 2 姿态交替。
- F2–F4 剑尖轨迹是一条短促直线或小弧，强调推出去，不是从上往下的大弧劈砍。
```

**② 中文反向（整段複製）**

```text
禁止：3D 渲染、平滑打光、球体高光、空气笔、柔焦、抗锯齿、抖动噪点、高频噪声、随机散点、写实材质、向量图、赛璐璐动漫风、体素方块拼贴、白方块眼、纯黑粗描边、每个零件独立描边、模糊、光晕、过曝、文字、水印、Logo、混合像素尺寸、灰白棋盘格假透明、小图放大糊感、整块烘焙阴影、多帧复制粘贴、2 姿态交替冒充多帧、帧间上下弹跳/忽大忽小、镜像翻转代替原画、换发色/换服装/换脸、左手持剑/双手持剑/多把剑、剑身出画/断裂/弯曲/发光、色板外的新颜色、血迹/断肢、角标星标。
禁止：从上往下的近战大劈砍、前冲弓步、跳起发力、剑气只出现在单帧以外的帧、画成独立飞行弹体或能量球、蓝紫火焰、彩虹光、发光拖尾、粗大气刃、剑尖离开角色超过 4 格、F5 之后仍有气刃。
```

### English

**③ English positive (copy whole block)**

```text
[OUTPUT HARD CONSTRAINTS — all required]
1. True transparent RGBA (alpha=0). Never paint a checkerboard; if transparency is impossible use solid magenta #FF00FF and note it.
2. Locked 64-color palette (listed in item 11): every final pixel must be a subset of these 64 colors, no extra colors. Uniform flat fills (same-color adjacency >=55%), no dithering or pixel noise.
3. Native pixel grid 1:1, no upscaling, resampling or antialiasing.
4. Hand-drawn pixel art, NOT 3D render: discrete color bands following anatomy, segmented joints, selective dark blue-grey outline (no thick pure black), cold key light from upper-left 315 degrees with warm bounce at the bottom.
5. Six-layer eyes: dark socket, warm sclera, shaded iris, dark pupil, cool white highlight, lower-lid bounce light.
6. Canvas 512x576 per frame, foot baseline fixed at y=518 (+-2px), character content within y 60..518; horizontal centroid drift <=12 px (this is a planted push, NOT a lunging slash); head top and sword tip stay inside the canvas (>=12 px margin left and right).
7. Every frame is a distinct key pose; no copied frames, no 2-pose alternation (F0 must differ from F2, F1 from F3).
8. At most a 1-2px contact shadow; no large elliptical ground shadow.
9. Same character as the reference frame: indigo-violet hair in a high bun with a gold hair tie, straight bangs, amber-brown eyes, green track jacket with white collar lining and white zipper, dark indigo trousers, red-orange sneakers with white soles, silver straight sword with gold crossguard held in her RIGHT hand; no recoloring, no costume change, no face change, no sword-hand swap.
10. All 8 directions hand-drawn originally; never mirror-flip. No text, logo, watermark, corner badge, star mark or background elements inside the frame.
11. Palette (64 colors): #0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

Task: attack_wave sword-energy push sprite sheet of the SAME character, 8 frames one-shot (18 fps, about 0.444 s, non-looping, visual release frame F3). Character design, palette, camera and pixel density must match the reference frame exactly; the reference only supplies identity and rendering style, redraw the poses as listed below. This is a HORIZONTAL PUSH releasing sword energy, NOT a downward melee chop — do not copy the attack sheet's big overhead arc.

[FACING] facing south, front view toward the viewer
[CANVAS] 512x576 transparent PNG per frame; 8 frames in a horizontal strip -> 4096x576; supporting foot at baseline y=518; character content within y 60..518; head top, sword tip and energy edge must stay inside the canvas (>=12 px margin left and right).
[KEY POSES PER FRAME]
F0 wind-up: right foot steps slightly back and plants, sword drawn to the right chest almost horizontal, left arm counterbalances behind, weight on the back foot.
F1 gather: hips twist slightly, sword draws back 2-4 px, shoulders lower, hair gathers backward.
F2 push start: front foot plants without lunging, right arm drives forward from the chest, blade turns horizontal with the tip pointing in the facing direction, jacket hem starts trailing.
F3 energy release: right arm at seven-tenths extension, a very narrow pale silver energy edge appears 1-4 pixels ahead of the sword tip (only #C9D9DC / #E5EBEE / #F6F9FA), visible pause at the wrist.
F4 push freeze: right arm fully extended, sword tip at its furthest point, energy edge at maximum length (<=4 px grid cells), torso leans slightly forward but no lunge, hair thrown forward.
F5 follow-through: wrist dips, sword tip drops 10-15 degrees, energy edge dissipates (no energy edge from this frame onward), jacket hem falls back.
F6 recover: blade draws back along the same path to the right side, weight recenters, hair drops.
F7 return to stance: exact idle F0 standing pose, sword hanging at her right side, seamless lead into idle.

[HARD REQUIREMENTS]
- Planted horizontal push: horizontal centroid drift <=12 px; no lunging, no jump; supporting foot fixed at y=518.
- Energy edge ONLY on F3 and F4, at most 4 px wide and 32 px long, hugging the sword-tip direction, never a separate flying projectile; no energy edge, trail or particle on the other 6 frames.
- No glow, bloom, overexposure, rainbow, blue-purple flame, energy orb, text or symbols.
- Sword stays in her right hand; no hand swap, no two-handed grip, no multiple swords, no dropping; blade must not leave the canvas, bend or break.
- 8 frames are 8 distinct key poses (F7 equals idle F0; the other 7 all differ); no 2-pose alternation.
- F2-F4 blade tip traces a short straight line or small arc — a push, not a big overhead downward slash.
```

**④ English negative (copy whole block)**

```text
NEGATIVE: 3d render, smooth shading, airbrush, soft gradient, spherical highlight, depth of field, blurry, antialiasing, dithering noise, film grain, high-frequency noise, random speckles, photorealistic, vector art, cel-shaded anime, voxel blocky body, single white square eye, thick pure black outline, uniform outline, glow, bloom, overexposed, text, watermark, logo, mixed pixel scale, fake checkerboard transparency, upscaled low-res blur, baked large ellipse shadow, copied identical frames, two alternating poses for multiple frames, vertical bounce or size flicker between frames, mirror-flipped directions, recolored hair, changed outfit, changed face, sword in left hand, two-handed grip, multiple swords, sword leaving canvas, bent or glowing blade, colors outside the 64-color palette, blood, gore, extra corner badge or star watermark.
NEGATIVE: overhead downward melee chop, lunging step, jumping takeoff, energy edge on any frame other than F3 and F4, separate flying projectile or energy orb, blue-purple flame, rainbow light, glowing trail, thick energy blade, sword tip more than 4 cells away from the character, any energy edge remaining from F5 onward.
```

---

## 2. attack_wave · `SE` · 斜向畫面右下的 3/4 前視（東南向）
> 底圖/參考：`hero_walk_SE.png` 第 1 幀（裁自 `assets/sprites/hero_walk_SE.png` 第 1 幀，僅供人物設計與畫法，姿勢按分幀重畫）

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【输出硬约束 — 全部满足，缺一即退】
1. 真透明底 RGBA（alpha=0），不要把棋盘格画进图；若无法透明，改用纯洋红 #FF00FF 纯色底并在交付说明注明。
2. 锁定 64 色色板（见第 11 条），成品像素级颜色必须是这 64 色的子集，禁止新增色；同一平涂区域颜色完全一致（同色相邻率 ≥55%），禁止像素噪声抖动。
3. 原生像素格 1:1 交付，禁止小图放大、重采样、抗锯齿。
4. 手绘像素画，非 3D 渲染：离散色阶块按形体走向铺色、分段关节、选择性深蓝灰轮廓（禁纯黑粗边）、左上 315° 冷主光 + 底部环境反光。
5. 眼睛 6 层：深色眼眶 / 暖白眼白 / 带深浅的虹膜 / 深色瞳孔 / 冷白高光点 / 下睑反光。
6. 画布 512×576 / 帧，脚底基线 y=518 固定（±2px），角色内容区 y 60..518；水平质心漂移 ≤12px（剑气是站桩推送，不是前冲弓步）；头顶与剑尖不得出画，左右留白 ≥12px。
7. 每帧都是不同关键姿态，禁止复制同一帧、禁止 2 姿态交替充数（F0 与 F2、F1 与 F3 不得同姿）。
8. 最多 1–2px 贴地阴影，禁止整块椭圆大阴影。
9. 与参考帧同一角色同一设计：靛紫色头发高发髻+金色发圈、齐刘海、琥珀棕眼、绿色运动夹克（白色立领内衬+白色拉链）、深靛蓝长裤、红橙白底运动鞋、右手银色直剑金色十字护手；禁止换色/换装/换脸/换手。
10. 8 向全原画，禁止镜像翻转；画面内禁任何文字、Logo、水印、角标、星标或背景元素。
11. 色板（64 色）：#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

任务：同一角色的 attack_wave 剑气推送动作像素精灵表，8 帧单次（18 fps，约 0.444 秒，非循环，剑气脱手视觉帧 F3）。角色设计、配色、机位、像素密度与参考帧完全一致；参考帧只提供人物设计与画法，姿态按下列分帧重画。这是水平推送剑气，不是近战下劈；禁止照抄 attack 表的挥砍弧线。

【方向】斜向畫面右下的 3/4 前視（東南向）
【画布】单帧 512×576 透明 PNG；横排 8 帧 → 4096×576；支撑脚脚底 y=518；角色内容 y 60..518；头顶、剑尖与剑气不出画（左右留白 ≥12px）。
【分帧关键姿态】
F0 起手：右脚微向后踏实，剑收至右胸前、剑身近乎水平，左手向后平衡，重心在后脚。
F1 蓄势：髋部微拧，剑向后收 2–4px，肩膀压低，发束向后蓄。
F2 推送起：前脚掌踩实但不前冲，右臂由胸前往前直推，剑身转水平、剑尖朝向画面前方，夹克下摆起动。
F3 剑气脱手：右臂推至七分满，剑尖前 1–4 格出现一抹极窄银白气刃（只用 #C9D9DC / #E5EBEE / #F6F9FA），手腕有明显推送停顿。
F4 推送定格：右臂全伸、剑尖最远，气刃延伸到最长（≤4 格），上身微前倾但不弓步，发束甩到最前。
F5 余劲：手腕微沉、剑尖下垂 10–15°，气刃消散（本帧起不得再有气刃），衣摆开始回落。
F6 收剑：剑沿原路线拉回右侧，重心回中，发束回落。
F7 回站：回到与 idle F0 一致的站姿，剑归右侧下垂，可无缝衔接待机。

【硬性要求】
- 这是站桩式水平推送：水平质心偏移 ≤12px，禁止前冲弓步、禁止跳起；支撑脚始终 y=518。
- 气刃只出现在 F3 与 F4 两帧，宽 ≤4px、长 ≤32px，紧扣剑尖方向，不得画成独立飞行的剑气弹；其余 6 帧禁止任何气刃、拖影或粒子。
- 禁止发光、光晕、过曝、彩虹、蓝紫火焰、能量球、文字或符号。
- 剑全程握在右手；不得换手、双手握持、多把剑或脱手；剑身不得出画、弯曲、断裂。
- 8 帧为 8 个不同关键姿态（F7 与 idle F0 同姿允许，其余 7 个互不相同），禁止 2 姿态交替。
- F2–F4 剑尖轨迹是一条短促直线或小弧，强调推出去，不是从上往下的大弧劈砍。
```

**② 中文反向（整段複製）**

```text
禁止：3D 渲染、平滑打光、球体高光、空气笔、柔焦、抗锯齿、抖动噪点、高频噪声、随机散点、写实材质、向量图、赛璐璐动漫风、体素方块拼贴、白方块眼、纯黑粗描边、每个零件独立描边、模糊、光晕、过曝、文字、水印、Logo、混合像素尺寸、灰白棋盘格假透明、小图放大糊感、整块烘焙阴影、多帧复制粘贴、2 姿态交替冒充多帧、帧间上下弹跳/忽大忽小、镜像翻转代替原画、换发色/换服装/换脸、左手持剑/双手持剑/多把剑、剑身出画/断裂/弯曲/发光、色板外的新颜色、血迹/断肢、角标星标。
禁止：从上往下的近战大劈砍、前冲弓步、跳起发力、剑气只出现在单帧以外的帧、画成独立飞行弹体或能量球、蓝紫火焰、彩虹光、发光拖尾、粗大气刃、剑尖离开角色超过 4 格、F5 之后仍有气刃。
```

### English

**③ English positive (copy whole block)**

```text
[OUTPUT HARD CONSTRAINTS — all required]
1. True transparent RGBA (alpha=0). Never paint a checkerboard; if transparency is impossible use solid magenta #FF00FF and note it.
2. Locked 64-color palette (listed in item 11): every final pixel must be a subset of these 64 colors, no extra colors. Uniform flat fills (same-color adjacency >=55%), no dithering or pixel noise.
3. Native pixel grid 1:1, no upscaling, resampling or antialiasing.
4. Hand-drawn pixel art, NOT 3D render: discrete color bands following anatomy, segmented joints, selective dark blue-grey outline (no thick pure black), cold key light from upper-left 315 degrees with warm bounce at the bottom.
5. Six-layer eyes: dark socket, warm sclera, shaded iris, dark pupil, cool white highlight, lower-lid bounce light.
6. Canvas 512x576 per frame, foot baseline fixed at y=518 (+-2px), character content within y 60..518; horizontal centroid drift <=12 px (this is a planted push, NOT a lunging slash); head top and sword tip stay inside the canvas (>=12 px margin left and right).
7. Every frame is a distinct key pose; no copied frames, no 2-pose alternation (F0 must differ from F2, F1 from F3).
8. At most a 1-2px contact shadow; no large elliptical ground shadow.
9. Same character as the reference frame: indigo-violet hair in a high bun with a gold hair tie, straight bangs, amber-brown eyes, green track jacket with white collar lining and white zipper, dark indigo trousers, red-orange sneakers with white soles, silver straight sword with gold crossguard held in her RIGHT hand; no recoloring, no costume change, no face change, no sword-hand swap.
10. All 8 directions hand-drawn originally; never mirror-flip. No text, logo, watermark, corner badge, star mark or background elements inside the frame.
11. Palette (64 colors): #0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

Task: attack_wave sword-energy push sprite sheet of the SAME character, 8 frames one-shot (18 fps, about 0.444 s, non-looping, visual release frame F3). Character design, palette, camera and pixel density must match the reference frame exactly; the reference only supplies identity and rendering style, redraw the poses as listed below. This is a HORIZONTAL PUSH releasing sword energy, NOT a downward melee chop — do not copy the attack sheet's big overhead arc.

[FACING] three-quarter front view facing bottom-right (south-east)
[CANVAS] 512x576 transparent PNG per frame; 8 frames in a horizontal strip -> 4096x576; supporting foot at baseline y=518; character content within y 60..518; head top, sword tip and energy edge must stay inside the canvas (>=12 px margin left and right).
[KEY POSES PER FRAME]
F0 wind-up: right foot steps slightly back and plants, sword drawn to the right chest almost horizontal, left arm counterbalances behind, weight on the back foot.
F1 gather: hips twist slightly, sword draws back 2-4 px, shoulders lower, hair gathers backward.
F2 push start: front foot plants without lunging, right arm drives forward from the chest, blade turns horizontal with the tip pointing in the facing direction, jacket hem starts trailing.
F3 energy release: right arm at seven-tenths extension, a very narrow pale silver energy edge appears 1-4 pixels ahead of the sword tip (only #C9D9DC / #E5EBEE / #F6F9FA), visible pause at the wrist.
F4 push freeze: right arm fully extended, sword tip at its furthest point, energy edge at maximum length (<=4 px grid cells), torso leans slightly forward but no lunge, hair thrown forward.
F5 follow-through: wrist dips, sword tip drops 10-15 degrees, energy edge dissipates (no energy edge from this frame onward), jacket hem falls back.
F6 recover: blade draws back along the same path to the right side, weight recenters, hair drops.
F7 return to stance: exact idle F0 standing pose, sword hanging at her right side, seamless lead into idle.

[HARD REQUIREMENTS]
- Planted horizontal push: horizontal centroid drift <=12 px; no lunging, no jump; supporting foot fixed at y=518.
- Energy edge ONLY on F3 and F4, at most 4 px wide and 32 px long, hugging the sword-tip direction, never a separate flying projectile; no energy edge, trail or particle on the other 6 frames.
- No glow, bloom, overexposure, rainbow, blue-purple flame, energy orb, text or symbols.
- Sword stays in her right hand; no hand swap, no two-handed grip, no multiple swords, no dropping; blade must not leave the canvas, bend or break.
- 8 frames are 8 distinct key poses (F7 equals idle F0; the other 7 all differ); no 2-pose alternation.
- F2-F4 blade tip traces a short straight line or small arc — a push, not a big overhead downward slash.
```

**④ English negative (copy whole block)**

```text
NEGATIVE: 3d render, smooth shading, airbrush, soft gradient, spherical highlight, depth of field, blurry, antialiasing, dithering noise, film grain, high-frequency noise, random speckles, photorealistic, vector art, cel-shaded anime, voxel blocky body, single white square eye, thick pure black outline, uniform outline, glow, bloom, overexposed, text, watermark, logo, mixed pixel scale, fake checkerboard transparency, upscaled low-res blur, baked large ellipse shadow, copied identical frames, two alternating poses for multiple frames, vertical bounce or size flicker between frames, mirror-flipped directions, recolored hair, changed outfit, changed face, sword in left hand, two-handed grip, multiple swords, sword leaving canvas, bent or glowing blade, colors outside the 64-color palette, blood, gore, extra corner badge or star watermark.
NEGATIVE: overhead downward melee chop, lunging step, jumping takeoff, energy edge on any frame other than F3 and F4, separate flying projectile or energy orb, blue-purple flame, rainbow light, glowing trail, thick energy blade, sword tip more than 4 cells away from the character, any energy edge remaining from F5 onward.
```

---

## 3. attack_wave · `E` · 畫面右側的正側面（朝右，東向）
> 底圖/參考：`hero_walk_E.png` 第 1 幀（裁自 `assets/sprites/hero_walk_E.png` 第 1 幀，僅供人物設計與畫法，姿勢按分幀重畫）

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【输出硬约束 — 全部满足，缺一即退】
1. 真透明底 RGBA（alpha=0），不要把棋盘格画进图；若无法透明，改用纯洋红 #FF00FF 纯色底并在交付说明注明。
2. 锁定 64 色色板（见第 11 条），成品像素级颜色必须是这 64 色的子集，禁止新增色；同一平涂区域颜色完全一致（同色相邻率 ≥55%），禁止像素噪声抖动。
3. 原生像素格 1:1 交付，禁止小图放大、重采样、抗锯齿。
4. 手绘像素画，非 3D 渲染：离散色阶块按形体走向铺色、分段关节、选择性深蓝灰轮廓（禁纯黑粗边）、左上 315° 冷主光 + 底部环境反光。
5. 眼睛 6 层：深色眼眶 / 暖白眼白 / 带深浅的虹膜 / 深色瞳孔 / 冷白高光点 / 下睑反光。
6. 画布 512×576 / 帧，脚底基线 y=518 固定（±2px），角色内容区 y 60..518；水平质心漂移 ≤12px（剑气是站桩推送，不是前冲弓步）；头顶与剑尖不得出画，左右留白 ≥12px。
7. 每帧都是不同关键姿态，禁止复制同一帧、禁止 2 姿态交替充数（F0 与 F2、F1 与 F3 不得同姿）。
8. 最多 1–2px 贴地阴影，禁止整块椭圆大阴影。
9. 与参考帧同一角色同一设计：靛紫色头发高发髻+金色发圈、齐刘海、琥珀棕眼、绿色运动夹克（白色立领内衬+白色拉链）、深靛蓝长裤、红橙白底运动鞋、右手银色直剑金色十字护手；禁止换色/换装/换脸/换手。
10. 8 向全原画，禁止镜像翻转；画面内禁任何文字、Logo、水印、角标、星标或背景元素。
11. 色板（64 色）：#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

任务：同一角色的 attack_wave 剑气推送动作像素精灵表，8 帧单次（18 fps，约 0.444 秒，非循环，剑气脱手视觉帧 F3）。角色设计、配色、机位、像素密度与参考帧完全一致；参考帧只提供人物设计与画法，姿态按下列分帧重画。这是水平推送剑气，不是近战下劈；禁止照抄 attack 表的挥砍弧线。

【方向】畫面右側的正側面（朝右，東向）
【画布】单帧 512×576 透明 PNG；横排 8 帧 → 4096×576；支撑脚脚底 y=518；角色内容 y 60..518；头顶、剑尖与剑气不出画（左右留白 ≥12px）。
【分帧关键姿态】
F0 起手：右脚微向后踏实，剑收至右胸前、剑身近乎水平，左手向后平衡，重心在后脚。
F1 蓄势：髋部微拧，剑向后收 2–4px，肩膀压低，发束向后蓄。
F2 推送起：前脚掌踩实但不前冲，右臂由胸前往前直推，剑身转水平、剑尖朝向画面前方，夹克下摆起动。
F3 剑气脱手：右臂推至七分满，剑尖前 1–4 格出现一抹极窄银白气刃（只用 #C9D9DC / #E5EBEE / #F6F9FA），手腕有明显推送停顿。
F4 推送定格：右臂全伸、剑尖最远，气刃延伸到最长（≤4 格），上身微前倾但不弓步，发束甩到最前。
F5 余劲：手腕微沉、剑尖下垂 10–15°，气刃消散（本帧起不得再有气刃），衣摆开始回落。
F6 收剑：剑沿原路线拉回右侧，重心回中，发束回落。
F7 回站：回到与 idle F0 一致的站姿，剑归右侧下垂，可无缝衔接待机。

【硬性要求】
- 这是站桩式水平推送：水平质心偏移 ≤12px，禁止前冲弓步、禁止跳起；支撑脚始终 y=518。
- 气刃只出现在 F3 与 F4 两帧，宽 ≤4px、长 ≤32px，紧扣剑尖方向，不得画成独立飞行的剑气弹；其余 6 帧禁止任何气刃、拖影或粒子。
- 禁止发光、光晕、过曝、彩虹、蓝紫火焰、能量球、文字或符号。
- 剑全程握在右手；不得换手、双手握持、多把剑或脱手；剑身不得出画、弯曲、断裂。
- 8 帧为 8 个不同关键姿态（F7 与 idle F0 同姿允许，其余 7 个互不相同），禁止 2 姿态交替。
- F2–F4 剑尖轨迹是一条短促直线或小弧，强调推出去，不是从上往下的大弧劈砍。
```

**② 中文反向（整段複製）**

```text
禁止：3D 渲染、平滑打光、球体高光、空气笔、柔焦、抗锯齿、抖动噪点、高频噪声、随机散点、写实材质、向量图、赛璐璐动漫风、体素方块拼贴、白方块眼、纯黑粗描边、每个零件独立描边、模糊、光晕、过曝、文字、水印、Logo、混合像素尺寸、灰白棋盘格假透明、小图放大糊感、整块烘焙阴影、多帧复制粘贴、2 姿态交替冒充多帧、帧间上下弹跳/忽大忽小、镜像翻转代替原画、换发色/换服装/换脸、左手持剑/双手持剑/多把剑、剑身出画/断裂/弯曲/发光、色板外的新颜色、血迹/断肢、角标星标。
禁止：从上往下的近战大劈砍、前冲弓步、跳起发力、剑气只出现在单帧以外的帧、画成独立飞行弹体或能量球、蓝紫火焰、彩虹光、发光拖尾、粗大气刃、剑尖离开角色超过 4 格、F5 之后仍有气刃。
```

### English

**③ English positive (copy whole block)**

```text
[OUTPUT HARD CONSTRAINTS — all required]
1. True transparent RGBA (alpha=0). Never paint a checkerboard; if transparency is impossible use solid magenta #FF00FF and note it.
2. Locked 64-color palette (listed in item 11): every final pixel must be a subset of these 64 colors, no extra colors. Uniform flat fills (same-color adjacency >=55%), no dithering or pixel noise.
3. Native pixel grid 1:1, no upscaling, resampling or antialiasing.
4. Hand-drawn pixel art, NOT 3D render: discrete color bands following anatomy, segmented joints, selective dark blue-grey outline (no thick pure black), cold key light from upper-left 315 degrees with warm bounce at the bottom.
5. Six-layer eyes: dark socket, warm sclera, shaded iris, dark pupil, cool white highlight, lower-lid bounce light.
6. Canvas 512x576 per frame, foot baseline fixed at y=518 (+-2px), character content within y 60..518; horizontal centroid drift <=12 px (this is a planted push, NOT a lunging slash); head top and sword tip stay inside the canvas (>=12 px margin left and right).
7. Every frame is a distinct key pose; no copied frames, no 2-pose alternation (F0 must differ from F2, F1 from F3).
8. At most a 1-2px contact shadow; no large elliptical ground shadow.
9. Same character as the reference frame: indigo-violet hair in a high bun with a gold hair tie, straight bangs, amber-brown eyes, green track jacket with white collar lining and white zipper, dark indigo trousers, red-orange sneakers with white soles, silver straight sword with gold crossguard held in her RIGHT hand; no recoloring, no costume change, no face change, no sword-hand swap.
10. All 8 directions hand-drawn originally; never mirror-flip. No text, logo, watermark, corner badge, star mark or background elements inside the frame.
11. Palette (64 colors): #0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

Task: attack_wave sword-energy push sprite sheet of the SAME character, 8 frames one-shot (18 fps, about 0.444 s, non-looping, visual release frame F3). Character design, palette, camera and pixel density must match the reference frame exactly; the reference only supplies identity and rendering style, redraw the poses as listed below. This is a HORIZONTAL PUSH releasing sword energy, NOT a downward melee chop — do not copy the attack sheet's big overhead arc.

[FACING] right-side profile facing right (east)
[CANVAS] 512x576 transparent PNG per frame; 8 frames in a horizontal strip -> 4096x576; supporting foot at baseline y=518; character content within y 60..518; head top, sword tip and energy edge must stay inside the canvas (>=12 px margin left and right).
[KEY POSES PER FRAME]
F0 wind-up: right foot steps slightly back and plants, sword drawn to the right chest almost horizontal, left arm counterbalances behind, weight on the back foot.
F1 gather: hips twist slightly, sword draws back 2-4 px, shoulders lower, hair gathers backward.
F2 push start: front foot plants without lunging, right arm drives forward from the chest, blade turns horizontal with the tip pointing in the facing direction, jacket hem starts trailing.
F3 energy release: right arm at seven-tenths extension, a very narrow pale silver energy edge appears 1-4 pixels ahead of the sword tip (only #C9D9DC / #E5EBEE / #F6F9FA), visible pause at the wrist.
F4 push freeze: right arm fully extended, sword tip at its furthest point, energy edge at maximum length (<=4 px grid cells), torso leans slightly forward but no lunge, hair thrown forward.
F5 follow-through: wrist dips, sword tip drops 10-15 degrees, energy edge dissipates (no energy edge from this frame onward), jacket hem falls back.
F6 recover: blade draws back along the same path to the right side, weight recenters, hair drops.
F7 return to stance: exact idle F0 standing pose, sword hanging at her right side, seamless lead into idle.

[HARD REQUIREMENTS]
- Planted horizontal push: horizontal centroid drift <=12 px; no lunging, no jump; supporting foot fixed at y=518.
- Energy edge ONLY on F3 and F4, at most 4 px wide and 32 px long, hugging the sword-tip direction, never a separate flying projectile; no energy edge, trail or particle on the other 6 frames.
- No glow, bloom, overexposure, rainbow, blue-purple flame, energy orb, text or symbols.
- Sword stays in her right hand; no hand swap, no two-handed grip, no multiple swords, no dropping; blade must not leave the canvas, bend or break.
- 8 frames are 8 distinct key poses (F7 equals idle F0; the other 7 all differ); no 2-pose alternation.
- F2-F4 blade tip traces a short straight line or small arc — a push, not a big overhead downward slash.
```

**④ English negative (copy whole block)**

```text
NEGATIVE: 3d render, smooth shading, airbrush, soft gradient, spherical highlight, depth of field, blurry, antialiasing, dithering noise, film grain, high-frequency noise, random speckles, photorealistic, vector art, cel-shaded anime, voxel blocky body, single white square eye, thick pure black outline, uniform outline, glow, bloom, overexposed, text, watermark, logo, mixed pixel scale, fake checkerboard transparency, upscaled low-res blur, baked large ellipse shadow, copied identical frames, two alternating poses for multiple frames, vertical bounce or size flicker between frames, mirror-flipped directions, recolored hair, changed outfit, changed face, sword in left hand, two-handed grip, multiple swords, sword leaving canvas, bent or glowing blade, colors outside the 64-color palette, blood, gore, extra corner badge or star watermark.
NEGATIVE: overhead downward melee chop, lunging step, jumping takeoff, energy edge on any frame other than F3 and F4, separate flying projectile or energy orb, blue-purple flame, rainbow light, glowing trail, thick energy blade, sword tip more than 4 cells away from the character, any energy edge remaining from F5 onward.
```

---

## 4. attack_wave · `NE` · 斜向畫面右上的 3/4 背面（東北向）
> 底圖/參考：`hero_walk_NE.png` 第 1 幀（裁自 `assets/sprites/hero_walk_NE.png` 第 1 幀，僅供人物設計與畫法，姿勢按分幀重畫）

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【输出硬约束 — 全部满足，缺一即退】
1. 真透明底 RGBA（alpha=0），不要把棋盘格画进图；若无法透明，改用纯洋红 #FF00FF 纯色底并在交付说明注明。
2. 锁定 64 色色板（见第 11 条），成品像素级颜色必须是这 64 色的子集，禁止新增色；同一平涂区域颜色完全一致（同色相邻率 ≥55%），禁止像素噪声抖动。
3. 原生像素格 1:1 交付，禁止小图放大、重采样、抗锯齿。
4. 手绘像素画，非 3D 渲染：离散色阶块按形体走向铺色、分段关节、选择性深蓝灰轮廓（禁纯黑粗边）、左上 315° 冷主光 + 底部环境反光。
5. 眼睛 6 层：深色眼眶 / 暖白眼白 / 带深浅的虹膜 / 深色瞳孔 / 冷白高光点 / 下睑反光。
6. 画布 512×576 / 帧，脚底基线 y=518 固定（±2px），角色内容区 y 60..518；水平质心漂移 ≤12px（剑气是站桩推送，不是前冲弓步）；头顶与剑尖不得出画，左右留白 ≥12px。
7. 每帧都是不同关键姿态，禁止复制同一帧、禁止 2 姿态交替充数（F0 与 F2、F1 与 F3 不得同姿）。
8. 最多 1–2px 贴地阴影，禁止整块椭圆大阴影。
9. 与参考帧同一角色同一设计：靛紫色头发高发髻+金色发圈、齐刘海、琥珀棕眼、绿色运动夹克（白色立领内衬+白色拉链）、深靛蓝长裤、红橙白底运动鞋、右手银色直剑金色十字护手；禁止换色/换装/换脸/换手。
10. 8 向全原画，禁止镜像翻转；画面内禁任何文字、Logo、水印、角标、星标或背景元素。
11. 色板（64 色）：#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

任务：同一角色的 attack_wave 剑气推送动作像素精灵表，8 帧单次（18 fps，约 0.444 秒，非循环，剑气脱手视觉帧 F3）。角色设计、配色、机位、像素密度与参考帧完全一致；参考帧只提供人物设计与画法，姿态按下列分帧重画。这是水平推送剑气，不是近战下劈；禁止照抄 attack 表的挥砍弧线。

【方向】斜向畫面右上的 3/4 背面（東北向）
【画布】单帧 512×576 透明 PNG；横排 8 帧 → 4096×576；支撑脚脚底 y=518；角色内容 y 60..518；头顶、剑尖与剑气不出画（左右留白 ≥12px）。
【分帧关键姿态】
F0 起手：右脚微向后踏实，剑收至右胸前、剑身近乎水平，左手向后平衡，重心在后脚。
F1 蓄势：髋部微拧，剑向后收 2–4px，肩膀压低，发束向后蓄。
F2 推送起：前脚掌踩实但不前冲，右臂由胸前往前直推，剑身转水平、剑尖朝向画面前方，夹克下摆起动。
F3 剑气脱手：右臂推至七分满，剑尖前 1–4 格出现一抹极窄银白气刃（只用 #C9D9DC / #E5EBEE / #F6F9FA），手腕有明显推送停顿。
F4 推送定格：右臂全伸、剑尖最远，气刃延伸到最长（≤4 格），上身微前倾但不弓步，发束甩到最前。
F5 余劲：手腕微沉、剑尖下垂 10–15°，气刃消散（本帧起不得再有气刃），衣摆开始回落。
F6 收剑：剑沿原路线拉回右侧，重心回中，发束回落。
F7 回站：回到与 idle F0 一致的站姿，剑归右侧下垂，可无缝衔接待机。

【硬性要求】
- 这是站桩式水平推送：水平质心偏移 ≤12px，禁止前冲弓步、禁止跳起；支撑脚始终 y=518。
- 气刃只出现在 F3 与 F4 两帧，宽 ≤4px、长 ≤32px，紧扣剑尖方向，不得画成独立飞行的剑气弹；其余 6 帧禁止任何气刃、拖影或粒子。
- 禁止发光、光晕、过曝、彩虹、蓝紫火焰、能量球、文字或符号。
- 剑全程握在右手；不得换手、双手握持、多把剑或脱手；剑身不得出画、弯曲、断裂。
- 8 帧为 8 个不同关键姿态（F7 与 idle F0 同姿允许，其余 7 个互不相同），禁止 2 姿态交替。
- F2–F4 剑尖轨迹是一条短促直线或小弧，强调推出去，不是从上往下的大弧劈砍。
```

**② 中文反向（整段複製）**

```text
禁止：3D 渲染、平滑打光、球体高光、空气笔、柔焦、抗锯齿、抖动噪点、高频噪声、随机散点、写实材质、向量图、赛璐璐动漫风、体素方块拼贴、白方块眼、纯黑粗描边、每个零件独立描边、模糊、光晕、过曝、文字、水印、Logo、混合像素尺寸、灰白棋盘格假透明、小图放大糊感、整块烘焙阴影、多帧复制粘贴、2 姿态交替冒充多帧、帧间上下弹跳/忽大忽小、镜像翻转代替原画、换发色/换服装/换脸、左手持剑/双手持剑/多把剑、剑身出画/断裂/弯曲/发光、色板外的新颜色、血迹/断肢、角标星标。
禁止：从上往下的近战大劈砍、前冲弓步、跳起发力、剑气只出现在单帧以外的帧、画成独立飞行弹体或能量球、蓝紫火焰、彩虹光、发光拖尾、粗大气刃、剑尖离开角色超过 4 格、F5 之后仍有气刃。
```

### English

**③ English positive (copy whole block)**

```text
[OUTPUT HARD CONSTRAINTS — all required]
1. True transparent RGBA (alpha=0). Never paint a checkerboard; if transparency is impossible use solid magenta #FF00FF and note it.
2. Locked 64-color palette (listed in item 11): every final pixel must be a subset of these 64 colors, no extra colors. Uniform flat fills (same-color adjacency >=55%), no dithering or pixel noise.
3. Native pixel grid 1:1, no upscaling, resampling or antialiasing.
4. Hand-drawn pixel art, NOT 3D render: discrete color bands following anatomy, segmented joints, selective dark blue-grey outline (no thick pure black), cold key light from upper-left 315 degrees with warm bounce at the bottom.
5. Six-layer eyes: dark socket, warm sclera, shaded iris, dark pupil, cool white highlight, lower-lid bounce light.
6. Canvas 512x576 per frame, foot baseline fixed at y=518 (+-2px), character content within y 60..518; horizontal centroid drift <=12 px (this is a planted push, NOT a lunging slash); head top and sword tip stay inside the canvas (>=12 px margin left and right).
7. Every frame is a distinct key pose; no copied frames, no 2-pose alternation (F0 must differ from F2, F1 from F3).
8. At most a 1-2px contact shadow; no large elliptical ground shadow.
9. Same character as the reference frame: indigo-violet hair in a high bun with a gold hair tie, straight bangs, amber-brown eyes, green track jacket with white collar lining and white zipper, dark indigo trousers, red-orange sneakers with white soles, silver straight sword with gold crossguard held in her RIGHT hand; no recoloring, no costume change, no face change, no sword-hand swap.
10. All 8 directions hand-drawn originally; never mirror-flip. No text, logo, watermark, corner badge, star mark or background elements inside the frame.
11. Palette (64 colors): #0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

Task: attack_wave sword-energy push sprite sheet of the SAME character, 8 frames one-shot (18 fps, about 0.444 s, non-looping, visual release frame F3). Character design, palette, camera and pixel density must match the reference frame exactly; the reference only supplies identity and rendering style, redraw the poses as listed below. This is a HORIZONTAL PUSH releasing sword energy, NOT a downward melee chop — do not copy the attack sheet's big overhead arc.

[FACING] three-quarter back view facing upper-right (north-east)
[CANVAS] 512x576 transparent PNG per frame; 8 frames in a horizontal strip -> 4096x576; supporting foot at baseline y=518; character content within y 60..518; head top, sword tip and energy edge must stay inside the canvas (>=12 px margin left and right).
[KEY POSES PER FRAME]
F0 wind-up: right foot steps slightly back and plants, sword drawn to the right chest almost horizontal, left arm counterbalances behind, weight on the back foot.
F1 gather: hips twist slightly, sword draws back 2-4 px, shoulders lower, hair gathers backward.
F2 push start: front foot plants without lunging, right arm drives forward from the chest, blade turns horizontal with the tip pointing in the facing direction, jacket hem starts trailing.
F3 energy release: right arm at seven-tenths extension, a very narrow pale silver energy edge appears 1-4 pixels ahead of the sword tip (only #C9D9DC / #E5EBEE / #F6F9FA), visible pause at the wrist.
F4 push freeze: right arm fully extended, sword tip at its furthest point, energy edge at maximum length (<=4 px grid cells), torso leans slightly forward but no lunge, hair thrown forward.
F5 follow-through: wrist dips, sword tip drops 10-15 degrees, energy edge dissipates (no energy edge from this frame onward), jacket hem falls back.
F6 recover: blade draws back along the same path to the right side, weight recenters, hair drops.
F7 return to stance: exact idle F0 standing pose, sword hanging at her right side, seamless lead into idle.

[HARD REQUIREMENTS]
- Planted horizontal push: horizontal centroid drift <=12 px; no lunging, no jump; supporting foot fixed at y=518.
- Energy edge ONLY on F3 and F4, at most 4 px wide and 32 px long, hugging the sword-tip direction, never a separate flying projectile; no energy edge, trail or particle on the other 6 frames.
- No glow, bloom, overexposure, rainbow, blue-purple flame, energy orb, text or symbols.
- Sword stays in her right hand; no hand swap, no two-handed grip, no multiple swords, no dropping; blade must not leave the canvas, bend or break.
- 8 frames are 8 distinct key poses (F7 equals idle F0; the other 7 all differ); no 2-pose alternation.
- F2-F4 blade tip traces a short straight line or small arc — a push, not a big overhead downward slash.
```

**④ English negative (copy whole block)**

```text
NEGATIVE: 3d render, smooth shading, airbrush, soft gradient, spherical highlight, depth of field, blurry, antialiasing, dithering noise, film grain, high-frequency noise, random speckles, photorealistic, vector art, cel-shaded anime, voxel blocky body, single white square eye, thick pure black outline, uniform outline, glow, bloom, overexposed, text, watermark, logo, mixed pixel scale, fake checkerboard transparency, upscaled low-res blur, baked large ellipse shadow, copied identical frames, two alternating poses for multiple frames, vertical bounce or size flicker between frames, mirror-flipped directions, recolored hair, changed outfit, changed face, sword in left hand, two-handed grip, multiple swords, sword leaving canvas, bent or glowing blade, colors outside the 64-color palette, blood, gore, extra corner badge or star watermark.
NEGATIVE: overhead downward melee chop, lunging step, jumping takeoff, energy edge on any frame other than F3 and F4, separate flying projectile or energy orb, blue-purple flame, rainbow light, glowing trail, thick energy blade, sword tip more than 4 cells away from the character, any energy edge remaining from F5 onward.
```

---

## 5. attack_wave · `N` · 正背面，背對鏡頭（北向）
> 底圖/參考：`hero_walk_N.png` 第 1 幀（裁自 `assets/sprites/hero_walk_N.png` 第 1 幀，僅供人物設計與畫法，姿勢按分幀重畫）

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【输出硬约束 — 全部满足，缺一即退】
1. 真透明底 RGBA（alpha=0），不要把棋盘格画进图；若无法透明，改用纯洋红 #FF00FF 纯色底并在交付说明注明。
2. 锁定 64 色色板（见第 11 条），成品像素级颜色必须是这 64 色的子集，禁止新增色；同一平涂区域颜色完全一致（同色相邻率 ≥55%），禁止像素噪声抖动。
3. 原生像素格 1:1 交付，禁止小图放大、重采样、抗锯齿。
4. 手绘像素画，非 3D 渲染：离散色阶块按形体走向铺色、分段关节、选择性深蓝灰轮廓（禁纯黑粗边）、左上 315° 冷主光 + 底部环境反光。
5. 眼睛 6 层：深色眼眶 / 暖白眼白 / 带深浅的虹膜 / 深色瞳孔 / 冷白高光点 / 下睑反光。
6. 画布 512×576 / 帧，脚底基线 y=518 固定（±2px），角色内容区 y 60..518；水平质心漂移 ≤12px（剑气是站桩推送，不是前冲弓步）；头顶与剑尖不得出画，左右留白 ≥12px。
7. 每帧都是不同关键姿态，禁止复制同一帧、禁止 2 姿态交替充数（F0 与 F2、F1 与 F3 不得同姿）。
8. 最多 1–2px 贴地阴影，禁止整块椭圆大阴影。
9. 与参考帧同一角色同一设计：靛紫色头发高发髻+金色发圈、齐刘海、琥珀棕眼、绿色运动夹克（白色立领内衬+白色拉链）、深靛蓝长裤、红橙白底运动鞋、右手银色直剑金色十字护手；禁止换色/换装/换脸/换手。
10. 8 向全原画，禁止镜像翻转；画面内禁任何文字、Logo、水印、角标、星标或背景元素。
11. 色板（64 色）：#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

任务：同一角色的 attack_wave 剑气推送动作像素精灵表，8 帧单次（18 fps，约 0.444 秒，非循环，剑气脱手视觉帧 F3）。角色设计、配色、机位、像素密度与参考帧完全一致；参考帧只提供人物设计与画法，姿态按下列分帧重画。这是水平推送剑气，不是近战下劈；禁止照抄 attack 表的挥砍弧线。

【方向】正背面，背對鏡頭（北向）
【画布】单帧 512×576 透明 PNG；横排 8 帧 → 4096×576；支撑脚脚底 y=518；角色内容 y 60..518；头顶、剑尖与剑气不出画（左右留白 ≥12px）。
【分帧关键姿态】
F0 起手：右脚微向后踏实，剑收至右胸前、剑身近乎水平，左手向后平衡，重心在后脚。
F1 蓄势：髋部微拧，剑向后收 2–4px，肩膀压低，发束向后蓄。
F2 推送起：前脚掌踩实但不前冲，右臂由胸前往前直推，剑身转水平、剑尖朝向画面前方，夹克下摆起动。
F3 剑气脱手：右臂推至七分满，剑尖前 1–4 格出现一抹极窄银白气刃（只用 #C9D9DC / #E5EBEE / #F6F9FA），手腕有明显推送停顿。
F4 推送定格：右臂全伸、剑尖最远，气刃延伸到最长（≤4 格），上身微前倾但不弓步，发束甩到最前。
F5 余劲：手腕微沉、剑尖下垂 10–15°，气刃消散（本帧起不得再有气刃），衣摆开始回落。
F6 收剑：剑沿原路线拉回右侧，重心回中，发束回落。
F7 回站：回到与 idle F0 一致的站姿，剑归右侧下垂，可无缝衔接待机。

【硬性要求】
- 这是站桩式水平推送：水平质心偏移 ≤12px，禁止前冲弓步、禁止跳起；支撑脚始终 y=518。
- 气刃只出现在 F3 与 F4 两帧，宽 ≤4px、长 ≤32px，紧扣剑尖方向，不得画成独立飞行的剑气弹；其余 6 帧禁止任何气刃、拖影或粒子。
- 禁止发光、光晕、过曝、彩虹、蓝紫火焰、能量球、文字或符号。
- 剑全程握在右手；不得换手、双手握持、多把剑或脱手；剑身不得出画、弯曲、断裂。
- 8 帧为 8 个不同关键姿态（F7 与 idle F0 同姿允许，其余 7 个互不相同），禁止 2 姿态交替。
- F2–F4 剑尖轨迹是一条短促直线或小弧，强调推出去，不是从上往下的大弧劈砍。
```

**② 中文反向（整段複製）**

```text
禁止：3D 渲染、平滑打光、球体高光、空气笔、柔焦、抗锯齿、抖动噪点、高频噪声、随机散点、写实材质、向量图、赛璐璐动漫风、体素方块拼贴、白方块眼、纯黑粗描边、每个零件独立描边、模糊、光晕、过曝、文字、水印、Logo、混合像素尺寸、灰白棋盘格假透明、小图放大糊感、整块烘焙阴影、多帧复制粘贴、2 姿态交替冒充多帧、帧间上下弹跳/忽大忽小、镜像翻转代替原画、换发色/换服装/换脸、左手持剑/双手持剑/多把剑、剑身出画/断裂/弯曲/发光、色板外的新颜色、血迹/断肢、角标星标。
禁止：从上往下的近战大劈砍、前冲弓步、跳起发力、剑气只出现在单帧以外的帧、画成独立飞行弹体或能量球、蓝紫火焰、彩虹光、发光拖尾、粗大气刃、剑尖离开角色超过 4 格、F5 之后仍有气刃。
```

### English

**③ English positive (copy whole block)**

```text
[OUTPUT HARD CONSTRAINTS — all required]
1. True transparent RGBA (alpha=0). Never paint a checkerboard; if transparency is impossible use solid magenta #FF00FF and note it.
2. Locked 64-color palette (listed in item 11): every final pixel must be a subset of these 64 colors, no extra colors. Uniform flat fills (same-color adjacency >=55%), no dithering or pixel noise.
3. Native pixel grid 1:1, no upscaling, resampling or antialiasing.
4. Hand-drawn pixel art, NOT 3D render: discrete color bands following anatomy, segmented joints, selective dark blue-grey outline (no thick pure black), cold key light from upper-left 315 degrees with warm bounce at the bottom.
5. Six-layer eyes: dark socket, warm sclera, shaded iris, dark pupil, cool white highlight, lower-lid bounce light.
6. Canvas 512x576 per frame, foot baseline fixed at y=518 (+-2px), character content within y 60..518; horizontal centroid drift <=12 px (this is a planted push, NOT a lunging slash); head top and sword tip stay inside the canvas (>=12 px margin left and right).
7. Every frame is a distinct key pose; no copied frames, no 2-pose alternation (F0 must differ from F2, F1 from F3).
8. At most a 1-2px contact shadow; no large elliptical ground shadow.
9. Same character as the reference frame: indigo-violet hair in a high bun with a gold hair tie, straight bangs, amber-brown eyes, green track jacket with white collar lining and white zipper, dark indigo trousers, red-orange sneakers with white soles, silver straight sword with gold crossguard held in her RIGHT hand; no recoloring, no costume change, no face change, no sword-hand swap.
10. All 8 directions hand-drawn originally; never mirror-flip. No text, logo, watermark, corner badge, star mark or background elements inside the frame.
11. Palette (64 colors): #0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

Task: attack_wave sword-energy push sprite sheet of the SAME character, 8 frames one-shot (18 fps, about 0.444 s, non-looping, visual release frame F3). Character design, palette, camera and pixel density must match the reference frame exactly; the reference only supplies identity and rendering style, redraw the poses as listed below. This is a HORIZONTAL PUSH releasing sword energy, NOT a downward melee chop — do not copy the attack sheet's big overhead arc.

[FACING] back view facing away from the viewer (north)
[CANVAS] 512x576 transparent PNG per frame; 8 frames in a horizontal strip -> 4096x576; supporting foot at baseline y=518; character content within y 60..518; head top, sword tip and energy edge must stay inside the canvas (>=12 px margin left and right).
[KEY POSES PER FRAME]
F0 wind-up: right foot steps slightly back and plants, sword drawn to the right chest almost horizontal, left arm counterbalances behind, weight on the back foot.
F1 gather: hips twist slightly, sword draws back 2-4 px, shoulders lower, hair gathers backward.
F2 push start: front foot plants without lunging, right arm drives forward from the chest, blade turns horizontal with the tip pointing in the facing direction, jacket hem starts trailing.
F3 energy release: right arm at seven-tenths extension, a very narrow pale silver energy edge appears 1-4 pixels ahead of the sword tip (only #C9D9DC / #E5EBEE / #F6F9FA), visible pause at the wrist.
F4 push freeze: right arm fully extended, sword tip at its furthest point, energy edge at maximum length (<=4 px grid cells), torso leans slightly forward but no lunge, hair thrown forward.
F5 follow-through: wrist dips, sword tip drops 10-15 degrees, energy edge dissipates (no energy edge from this frame onward), jacket hem falls back.
F6 recover: blade draws back along the same path to the right side, weight recenters, hair drops.
F7 return to stance: exact idle F0 standing pose, sword hanging at her right side, seamless lead into idle.

[HARD REQUIREMENTS]
- Planted horizontal push: horizontal centroid drift <=12 px; no lunging, no jump; supporting foot fixed at y=518.
- Energy edge ONLY on F3 and F4, at most 4 px wide and 32 px long, hugging the sword-tip direction, never a separate flying projectile; no energy edge, trail or particle on the other 6 frames.
- No glow, bloom, overexposure, rainbow, blue-purple flame, energy orb, text or symbols.
- Sword stays in her right hand; no hand swap, no two-handed grip, no multiple swords, no dropping; blade must not leave the canvas, bend or break.
- 8 frames are 8 distinct key poses (F7 equals idle F0; the other 7 all differ); no 2-pose alternation.
- F2-F4 blade tip traces a short straight line or small arc — a push, not a big overhead downward slash.
```

**④ English negative (copy whole block)**

```text
NEGATIVE: 3d render, smooth shading, airbrush, soft gradient, spherical highlight, depth of field, blurry, antialiasing, dithering noise, film grain, high-frequency noise, random speckles, photorealistic, vector art, cel-shaded anime, voxel blocky body, single white square eye, thick pure black outline, uniform outline, glow, bloom, overexposed, text, watermark, logo, mixed pixel scale, fake checkerboard transparency, upscaled low-res blur, baked large ellipse shadow, copied identical frames, two alternating poses for multiple frames, vertical bounce or size flicker between frames, mirror-flipped directions, recolored hair, changed outfit, changed face, sword in left hand, two-handed grip, multiple swords, sword leaving canvas, bent or glowing blade, colors outside the 64-color palette, blood, gore, extra corner badge or star watermark.
NEGATIVE: overhead downward melee chop, lunging step, jumping takeoff, energy edge on any frame other than F3 and F4, separate flying projectile or energy orb, blue-purple flame, rainbow light, glowing trail, thick energy blade, sword tip more than 4 cells away from the character, any energy edge remaining from F5 onward.
```

---

## 6. attack_wave · `NW` · 斜向畫面左上的 3/4 背面（西北向）
> 底圖/參考：`hero_walk_NW.png` 第 1 幀（裁自 `assets/sprites/hero_walk_NW.png` 第 1 幀，僅供人物設計與畫法，姿勢按分幀重畫）

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【输出硬约束 — 全部满足，缺一即退】
1. 真透明底 RGBA（alpha=0），不要把棋盘格画进图；若无法透明，改用纯洋红 #FF00FF 纯色底并在交付说明注明。
2. 锁定 64 色色板（见第 11 条），成品像素级颜色必须是这 64 色的子集，禁止新增色；同一平涂区域颜色完全一致（同色相邻率 ≥55%），禁止像素噪声抖动。
3. 原生像素格 1:1 交付，禁止小图放大、重采样、抗锯齿。
4. 手绘像素画，非 3D 渲染：离散色阶块按形体走向铺色、分段关节、选择性深蓝灰轮廓（禁纯黑粗边）、左上 315° 冷主光 + 底部环境反光。
5. 眼睛 6 层：深色眼眶 / 暖白眼白 / 带深浅的虹膜 / 深色瞳孔 / 冷白高光点 / 下睑反光。
6. 画布 512×576 / 帧，脚底基线 y=518 固定（±2px），角色内容区 y 60..518；水平质心漂移 ≤12px（剑气是站桩推送，不是前冲弓步）；头顶与剑尖不得出画，左右留白 ≥12px。
7. 每帧都是不同关键姿态，禁止复制同一帧、禁止 2 姿态交替充数（F0 与 F2、F1 与 F3 不得同姿）。
8. 最多 1–2px 贴地阴影，禁止整块椭圆大阴影。
9. 与参考帧同一角色同一设计：靛紫色头发高发髻+金色发圈、齐刘海、琥珀棕眼、绿色运动夹克（白色立领内衬+白色拉链）、深靛蓝长裤、红橙白底运动鞋、右手银色直剑金色十字护手；禁止换色/换装/换脸/换手。
10. 8 向全原画，禁止镜像翻转；画面内禁任何文字、Logo、水印、角标、星标或背景元素。
11. 色板（64 色）：#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

任务：同一角色的 attack_wave 剑气推送动作像素精灵表，8 帧单次（18 fps，约 0.444 秒，非循环，剑气脱手视觉帧 F3）。角色设计、配色、机位、像素密度与参考帧完全一致；参考帧只提供人物设计与画法，姿态按下列分帧重画。这是水平推送剑气，不是近战下劈；禁止照抄 attack 表的挥砍弧线。

【方向】斜向畫面左上的 3/4 背面（西北向）
【画布】单帧 512×576 透明 PNG；横排 8 帧 → 4096×576；支撑脚脚底 y=518；角色内容 y 60..518；头顶、剑尖与剑气不出画（左右留白 ≥12px）。
【分帧关键姿态】
F0 起手：右脚微向后踏实，剑收至右胸前、剑身近乎水平，左手向后平衡，重心在后脚。
F1 蓄势：髋部微拧，剑向后收 2–4px，肩膀压低，发束向后蓄。
F2 推送起：前脚掌踩实但不前冲，右臂由胸前往前直推，剑身转水平、剑尖朝向画面前方，夹克下摆起动。
F3 剑气脱手：右臂推至七分满，剑尖前 1–4 格出现一抹极窄银白气刃（只用 #C9D9DC / #E5EBEE / #F6F9FA），手腕有明显推送停顿。
F4 推送定格：右臂全伸、剑尖最远，气刃延伸到最长（≤4 格），上身微前倾但不弓步，发束甩到最前。
F5 余劲：手腕微沉、剑尖下垂 10–15°，气刃消散（本帧起不得再有气刃），衣摆开始回落。
F6 收剑：剑沿原路线拉回右侧，重心回中，发束回落。
F7 回站：回到与 idle F0 一致的站姿，剑归右侧下垂，可无缝衔接待机。

【硬性要求】
- 这是站桩式水平推送：水平质心偏移 ≤12px，禁止前冲弓步、禁止跳起；支撑脚始终 y=518。
- 气刃只出现在 F3 与 F4 两帧，宽 ≤4px、长 ≤32px，紧扣剑尖方向，不得画成独立飞行的剑气弹；其余 6 帧禁止任何气刃、拖影或粒子。
- 禁止发光、光晕、过曝、彩虹、蓝紫火焰、能量球、文字或符号。
- 剑全程握在右手；不得换手、双手握持、多把剑或脱手；剑身不得出画、弯曲、断裂。
- 8 帧为 8 个不同关键姿态（F7 与 idle F0 同姿允许，其余 7 个互不相同），禁止 2 姿态交替。
- F2–F4 剑尖轨迹是一条短促直线或小弧，强调推出去，不是从上往下的大弧劈砍。
```

**② 中文反向（整段複製）**

```text
禁止：3D 渲染、平滑打光、球体高光、空气笔、柔焦、抗锯齿、抖动噪点、高频噪声、随机散点、写实材质、向量图、赛璐璐动漫风、体素方块拼贴、白方块眼、纯黑粗描边、每个零件独立描边、模糊、光晕、过曝、文字、水印、Logo、混合像素尺寸、灰白棋盘格假透明、小图放大糊感、整块烘焙阴影、多帧复制粘贴、2 姿态交替冒充多帧、帧间上下弹跳/忽大忽小、镜像翻转代替原画、换发色/换服装/换脸、左手持剑/双手持剑/多把剑、剑身出画/断裂/弯曲/发光、色板外的新颜色、血迹/断肢、角标星标。
禁止：从上往下的近战大劈砍、前冲弓步、跳起发力、剑气只出现在单帧以外的帧、画成独立飞行弹体或能量球、蓝紫火焰、彩虹光、发光拖尾、粗大气刃、剑尖离开角色超过 4 格、F5 之后仍有气刃。
```

### English

**③ English positive (copy whole block)**

```text
[OUTPUT HARD CONSTRAINTS — all required]
1. True transparent RGBA (alpha=0). Never paint a checkerboard; if transparency is impossible use solid magenta #FF00FF and note it.
2. Locked 64-color palette (listed in item 11): every final pixel must be a subset of these 64 colors, no extra colors. Uniform flat fills (same-color adjacency >=55%), no dithering or pixel noise.
3. Native pixel grid 1:1, no upscaling, resampling or antialiasing.
4. Hand-drawn pixel art, NOT 3D render: discrete color bands following anatomy, segmented joints, selective dark blue-grey outline (no thick pure black), cold key light from upper-left 315 degrees with warm bounce at the bottom.
5. Six-layer eyes: dark socket, warm sclera, shaded iris, dark pupil, cool white highlight, lower-lid bounce light.
6. Canvas 512x576 per frame, foot baseline fixed at y=518 (+-2px), character content within y 60..518; horizontal centroid drift <=12 px (this is a planted push, NOT a lunging slash); head top and sword tip stay inside the canvas (>=12 px margin left and right).
7. Every frame is a distinct key pose; no copied frames, no 2-pose alternation (F0 must differ from F2, F1 from F3).
8. At most a 1-2px contact shadow; no large elliptical ground shadow.
9. Same character as the reference frame: indigo-violet hair in a high bun with a gold hair tie, straight bangs, amber-brown eyes, green track jacket with white collar lining and white zipper, dark indigo trousers, red-orange sneakers with white soles, silver straight sword with gold crossguard held in her RIGHT hand; no recoloring, no costume change, no face change, no sword-hand swap.
10. All 8 directions hand-drawn originally; never mirror-flip. No text, logo, watermark, corner badge, star mark or background elements inside the frame.
11. Palette (64 colors): #0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

Task: attack_wave sword-energy push sprite sheet of the SAME character, 8 frames one-shot (18 fps, about 0.444 s, non-looping, visual release frame F3). Character design, palette, camera and pixel density must match the reference frame exactly; the reference only supplies identity and rendering style, redraw the poses as listed below. This is a HORIZONTAL PUSH releasing sword energy, NOT a downward melee chop — do not copy the attack sheet's big overhead arc.

[FACING] three-quarter back view facing upper-left (north-west)
[CANVAS] 512x576 transparent PNG per frame; 8 frames in a horizontal strip -> 4096x576; supporting foot at baseline y=518; character content within y 60..518; head top, sword tip and energy edge must stay inside the canvas (>=12 px margin left and right).
[KEY POSES PER FRAME]
F0 wind-up: right foot steps slightly back and plants, sword drawn to the right chest almost horizontal, left arm counterbalances behind, weight on the back foot.
F1 gather: hips twist slightly, sword draws back 2-4 px, shoulders lower, hair gathers backward.
F2 push start: front foot plants without lunging, right arm drives forward from the chest, blade turns horizontal with the tip pointing in the facing direction, jacket hem starts trailing.
F3 energy release: right arm at seven-tenths extension, a very narrow pale silver energy edge appears 1-4 pixels ahead of the sword tip (only #C9D9DC / #E5EBEE / #F6F9FA), visible pause at the wrist.
F4 push freeze: right arm fully extended, sword tip at its furthest point, energy edge at maximum length (<=4 px grid cells), torso leans slightly forward but no lunge, hair thrown forward.
F5 follow-through: wrist dips, sword tip drops 10-15 degrees, energy edge dissipates (no energy edge from this frame onward), jacket hem falls back.
F6 recover: blade draws back along the same path to the right side, weight recenters, hair drops.
F7 return to stance: exact idle F0 standing pose, sword hanging at her right side, seamless lead into idle.

[HARD REQUIREMENTS]
- Planted horizontal push: horizontal centroid drift <=12 px; no lunging, no jump; supporting foot fixed at y=518.
- Energy edge ONLY on F3 and F4, at most 4 px wide and 32 px long, hugging the sword-tip direction, never a separate flying projectile; no energy edge, trail or particle on the other 6 frames.
- No glow, bloom, overexposure, rainbow, blue-purple flame, energy orb, text or symbols.
- Sword stays in her right hand; no hand swap, no two-handed grip, no multiple swords, no dropping; blade must not leave the canvas, bend or break.
- 8 frames are 8 distinct key poses (F7 equals idle F0; the other 7 all differ); no 2-pose alternation.
- F2-F4 blade tip traces a short straight line or small arc — a push, not a big overhead downward slash.
```

**④ English negative (copy whole block)**

```text
NEGATIVE: 3d render, smooth shading, airbrush, soft gradient, spherical highlight, depth of field, blurry, antialiasing, dithering noise, film grain, high-frequency noise, random speckles, photorealistic, vector art, cel-shaded anime, voxel blocky body, single white square eye, thick pure black outline, uniform outline, glow, bloom, overexposed, text, watermark, logo, mixed pixel scale, fake checkerboard transparency, upscaled low-res blur, baked large ellipse shadow, copied identical frames, two alternating poses for multiple frames, vertical bounce or size flicker between frames, mirror-flipped directions, recolored hair, changed outfit, changed face, sword in left hand, two-handed grip, multiple swords, sword leaving canvas, bent or glowing blade, colors outside the 64-color palette, blood, gore, extra corner badge or star watermark.
NEGATIVE: overhead downward melee chop, lunging step, jumping takeoff, energy edge on any frame other than F3 and F4, separate flying projectile or energy orb, blue-purple flame, rainbow light, glowing trail, thick energy blade, sword tip more than 4 cells away from the character, any energy edge remaining from F5 onward.
```

---

## 7. attack_wave · `W` · 畫面左側的正側面（朝左，西向）
> 底圖/參考：`hero_walk_W.png` 第 1 幀（裁自 `assets/sprites/hero_walk_W.png` 第 1 幀，僅供人物設計與畫法，姿勢按分幀重畫）

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【输出硬约束 — 全部满足，缺一即退】
1. 真透明底 RGBA（alpha=0），不要把棋盘格画进图；若无法透明，改用纯洋红 #FF00FF 纯色底并在交付说明注明。
2. 锁定 64 色色板（见第 11 条），成品像素级颜色必须是这 64 色的子集，禁止新增色；同一平涂区域颜色完全一致（同色相邻率 ≥55%），禁止像素噪声抖动。
3. 原生像素格 1:1 交付，禁止小图放大、重采样、抗锯齿。
4. 手绘像素画，非 3D 渲染：离散色阶块按形体走向铺色、分段关节、选择性深蓝灰轮廓（禁纯黑粗边）、左上 315° 冷主光 + 底部环境反光。
5. 眼睛 6 层：深色眼眶 / 暖白眼白 / 带深浅的虹膜 / 深色瞳孔 / 冷白高光点 / 下睑反光。
6. 画布 512×576 / 帧，脚底基线 y=518 固定（±2px），角色内容区 y 60..518；水平质心漂移 ≤12px（剑气是站桩推送，不是前冲弓步）；头顶与剑尖不得出画，左右留白 ≥12px。
7. 每帧都是不同关键姿态，禁止复制同一帧、禁止 2 姿态交替充数（F0 与 F2、F1 与 F3 不得同姿）。
8. 最多 1–2px 贴地阴影，禁止整块椭圆大阴影。
9. 与参考帧同一角色同一设计：靛紫色头发高发髻+金色发圈、齐刘海、琥珀棕眼、绿色运动夹克（白色立领内衬+白色拉链）、深靛蓝长裤、红橙白底运动鞋、右手银色直剑金色十字护手；禁止换色/换装/换脸/换手。
10. 8 向全原画，禁止镜像翻转；画面内禁任何文字、Logo、水印、角标、星标或背景元素。
11. 色板（64 色）：#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

任务：同一角色的 attack_wave 剑气推送动作像素精灵表，8 帧单次（18 fps，约 0.444 秒，非循环，剑气脱手视觉帧 F3）。角色设计、配色、机位、像素密度与参考帧完全一致；参考帧只提供人物设计与画法，姿态按下列分帧重画。这是水平推送剑气，不是近战下劈；禁止照抄 attack 表的挥砍弧线。

【方向】畫面左側的正側面（朝左，西向）
【画布】单帧 512×576 透明 PNG；横排 8 帧 → 4096×576；支撑脚脚底 y=518；角色内容 y 60..518；头顶、剑尖与剑气不出画（左右留白 ≥12px）。
【分帧关键姿态】
F0 起手：右脚微向后踏实，剑收至右胸前、剑身近乎水平，左手向后平衡，重心在后脚。
F1 蓄势：髋部微拧，剑向后收 2–4px，肩膀压低，发束向后蓄。
F2 推送起：前脚掌踩实但不前冲，右臂由胸前往前直推，剑身转水平、剑尖朝向画面前方，夹克下摆起动。
F3 剑气脱手：右臂推至七分满，剑尖前 1–4 格出现一抹极窄银白气刃（只用 #C9D9DC / #E5EBEE / #F6F9FA），手腕有明显推送停顿。
F4 推送定格：右臂全伸、剑尖最远，气刃延伸到最长（≤4 格），上身微前倾但不弓步，发束甩到最前。
F5 余劲：手腕微沉、剑尖下垂 10–15°，气刃消散（本帧起不得再有气刃），衣摆开始回落。
F6 收剑：剑沿原路线拉回右侧，重心回中，发束回落。
F7 回站：回到与 idle F0 一致的站姿，剑归右侧下垂，可无缝衔接待机。

【硬性要求】
- 这是站桩式水平推送：水平质心偏移 ≤12px，禁止前冲弓步、禁止跳起；支撑脚始终 y=518。
- 气刃只出现在 F3 与 F4 两帧，宽 ≤4px、长 ≤32px，紧扣剑尖方向，不得画成独立飞行的剑气弹；其余 6 帧禁止任何气刃、拖影或粒子。
- 禁止发光、光晕、过曝、彩虹、蓝紫火焰、能量球、文字或符号。
- 剑全程握在右手；不得换手、双手握持、多把剑或脱手；剑身不得出画、弯曲、断裂。
- 8 帧为 8 个不同关键姿态（F7 与 idle F0 同姿允许，其余 7 个互不相同），禁止 2 姿态交替。
- F2–F4 剑尖轨迹是一条短促直线或小弧，强调推出去，不是从上往下的大弧劈砍。
```

**② 中文反向（整段複製）**

```text
禁止：3D 渲染、平滑打光、球体高光、空气笔、柔焦、抗锯齿、抖动噪点、高频噪声、随机散点、写实材质、向量图、赛璐璐动漫风、体素方块拼贴、白方块眼、纯黑粗描边、每个零件独立描边、模糊、光晕、过曝、文字、水印、Logo、混合像素尺寸、灰白棋盘格假透明、小图放大糊感、整块烘焙阴影、多帧复制粘贴、2 姿态交替冒充多帧、帧间上下弹跳/忽大忽小、镜像翻转代替原画、换发色/换服装/换脸、左手持剑/双手持剑/多把剑、剑身出画/断裂/弯曲/发光、色板外的新颜色、血迹/断肢、角标星标。
禁止：从上往下的近战大劈砍、前冲弓步、跳起发力、剑气只出现在单帧以外的帧、画成独立飞行弹体或能量球、蓝紫火焰、彩虹光、发光拖尾、粗大气刃、剑尖离开角色超过 4 格、F5 之后仍有气刃。
```

### English

**③ English positive (copy whole block)**

```text
[OUTPUT HARD CONSTRAINTS — all required]
1. True transparent RGBA (alpha=0). Never paint a checkerboard; if transparency is impossible use solid magenta #FF00FF and note it.
2. Locked 64-color palette (listed in item 11): every final pixel must be a subset of these 64 colors, no extra colors. Uniform flat fills (same-color adjacency >=55%), no dithering or pixel noise.
3. Native pixel grid 1:1, no upscaling, resampling or antialiasing.
4. Hand-drawn pixel art, NOT 3D render: discrete color bands following anatomy, segmented joints, selective dark blue-grey outline (no thick pure black), cold key light from upper-left 315 degrees with warm bounce at the bottom.
5. Six-layer eyes: dark socket, warm sclera, shaded iris, dark pupil, cool white highlight, lower-lid bounce light.
6. Canvas 512x576 per frame, foot baseline fixed at y=518 (+-2px), character content within y 60..518; horizontal centroid drift <=12 px (this is a planted push, NOT a lunging slash); head top and sword tip stay inside the canvas (>=12 px margin left and right).
7. Every frame is a distinct key pose; no copied frames, no 2-pose alternation (F0 must differ from F2, F1 from F3).
8. At most a 1-2px contact shadow; no large elliptical ground shadow.
9. Same character as the reference frame: indigo-violet hair in a high bun with a gold hair tie, straight bangs, amber-brown eyes, green track jacket with white collar lining and white zipper, dark indigo trousers, red-orange sneakers with white soles, silver straight sword with gold crossguard held in her RIGHT hand; no recoloring, no costume change, no face change, no sword-hand swap.
10. All 8 directions hand-drawn originally; never mirror-flip. No text, logo, watermark, corner badge, star mark or background elements inside the frame.
11. Palette (64 colors): #0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

Task: attack_wave sword-energy push sprite sheet of the SAME character, 8 frames one-shot (18 fps, about 0.444 s, non-looping, visual release frame F3). Character design, palette, camera and pixel density must match the reference frame exactly; the reference only supplies identity and rendering style, redraw the poses as listed below. This is a HORIZONTAL PUSH releasing sword energy, NOT a downward melee chop — do not copy the attack sheet's big overhead arc.

[FACING] left-side profile facing left (west)
[CANVAS] 512x576 transparent PNG per frame; 8 frames in a horizontal strip -> 4096x576; supporting foot at baseline y=518; character content within y 60..518; head top, sword tip and energy edge must stay inside the canvas (>=12 px margin left and right).
[KEY POSES PER FRAME]
F0 wind-up: right foot steps slightly back and plants, sword drawn to the right chest almost horizontal, left arm counterbalances behind, weight on the back foot.
F1 gather: hips twist slightly, sword draws back 2-4 px, shoulders lower, hair gathers backward.
F2 push start: front foot plants without lunging, right arm drives forward from the chest, blade turns horizontal with the tip pointing in the facing direction, jacket hem starts trailing.
F3 energy release: right arm at seven-tenths extension, a very narrow pale silver energy edge appears 1-4 pixels ahead of the sword tip (only #C9D9DC / #E5EBEE / #F6F9FA), visible pause at the wrist.
F4 push freeze: right arm fully extended, sword tip at its furthest point, energy edge at maximum length (<=4 px grid cells), torso leans slightly forward but no lunge, hair thrown forward.
F5 follow-through: wrist dips, sword tip drops 10-15 degrees, energy edge dissipates (no energy edge from this frame onward), jacket hem falls back.
F6 recover: blade draws back along the same path to the right side, weight recenters, hair drops.
F7 return to stance: exact idle F0 standing pose, sword hanging at her right side, seamless lead into idle.

[HARD REQUIREMENTS]
- Planted horizontal push: horizontal centroid drift <=12 px; no lunging, no jump; supporting foot fixed at y=518.
- Energy edge ONLY on F3 and F4, at most 4 px wide and 32 px long, hugging the sword-tip direction, never a separate flying projectile; no energy edge, trail or particle on the other 6 frames.
- No glow, bloom, overexposure, rainbow, blue-purple flame, energy orb, text or symbols.
- Sword stays in her right hand; no hand swap, no two-handed grip, no multiple swords, no dropping; blade must not leave the canvas, bend or break.
- 8 frames are 8 distinct key poses (F7 equals idle F0; the other 7 all differ); no 2-pose alternation.
- F2-F4 blade tip traces a short straight line or small arc — a push, not a big overhead downward slash.
```

**④ English negative (copy whole block)**

```text
NEGATIVE: 3d render, smooth shading, airbrush, soft gradient, spherical highlight, depth of field, blurry, antialiasing, dithering noise, film grain, high-frequency noise, random speckles, photorealistic, vector art, cel-shaded anime, voxel blocky body, single white square eye, thick pure black outline, uniform outline, glow, bloom, overexposed, text, watermark, logo, mixed pixel scale, fake checkerboard transparency, upscaled low-res blur, baked large ellipse shadow, copied identical frames, two alternating poses for multiple frames, vertical bounce or size flicker between frames, mirror-flipped directions, recolored hair, changed outfit, changed face, sword in left hand, two-handed grip, multiple swords, sword leaving canvas, bent or glowing blade, colors outside the 64-color palette, blood, gore, extra corner badge or star watermark.
NEGATIVE: overhead downward melee chop, lunging step, jumping takeoff, energy edge on any frame other than F3 and F4, separate flying projectile or energy orb, blue-purple flame, rainbow light, glowing trail, thick energy blade, sword tip more than 4 cells away from the character, any energy edge remaining from F5 onward.
```

---

## 8. attack_wave · `SW` · 斜向畫面左下的 3/4 前視（西南向）
> 底圖/參考：`hero_walk_SW.png` 第 1 幀（裁自 `assets/sprites/hero_walk_SW.png` 第 1 幀，僅供人物設計與畫法，姿勢按分幀重畫）

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【输出硬约束 — 全部满足，缺一即退】
1. 真透明底 RGBA（alpha=0），不要把棋盘格画进图；若无法透明，改用纯洋红 #FF00FF 纯色底并在交付说明注明。
2. 锁定 64 色色板（见第 11 条），成品像素级颜色必须是这 64 色的子集，禁止新增色；同一平涂区域颜色完全一致（同色相邻率 ≥55%），禁止像素噪声抖动。
3. 原生像素格 1:1 交付，禁止小图放大、重采样、抗锯齿。
4. 手绘像素画，非 3D 渲染：离散色阶块按形体走向铺色、分段关节、选择性深蓝灰轮廓（禁纯黑粗边）、左上 315° 冷主光 + 底部环境反光。
5. 眼睛 6 层：深色眼眶 / 暖白眼白 / 带深浅的虹膜 / 深色瞳孔 / 冷白高光点 / 下睑反光。
6. 画布 512×576 / 帧，脚底基线 y=518 固定（±2px），角色内容区 y 60..518；水平质心漂移 ≤12px（剑气是站桩推送，不是前冲弓步）；头顶与剑尖不得出画，左右留白 ≥12px。
7. 每帧都是不同关键姿态，禁止复制同一帧、禁止 2 姿态交替充数（F0 与 F2、F1 与 F3 不得同姿）。
8. 最多 1–2px 贴地阴影，禁止整块椭圆大阴影。
9. 与参考帧同一角色同一设计：靛紫色头发高发髻+金色发圈、齐刘海、琥珀棕眼、绿色运动夹克（白色立领内衬+白色拉链）、深靛蓝长裤、红橙白底运动鞋、右手银色直剑金色十字护手；禁止换色/换装/换脸/换手。
10. 8 向全原画，禁止镜像翻转；画面内禁任何文字、Logo、水印、角标、星标或背景元素。
11. 色板（64 色）：#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

任务：同一角色的 attack_wave 剑气推送动作像素精灵表，8 帧单次（18 fps，约 0.444 秒，非循环，剑气脱手视觉帧 F3）。角色设计、配色、机位、像素密度与参考帧完全一致；参考帧只提供人物设计与画法，姿态按下列分帧重画。这是水平推送剑气，不是近战下劈；禁止照抄 attack 表的挥砍弧线。

【方向】斜向畫面左下的 3/4 前視（西南向）
【画布】单帧 512×576 透明 PNG；横排 8 帧 → 4096×576；支撑脚脚底 y=518；角色内容 y 60..518；头顶、剑尖与剑气不出画（左右留白 ≥12px）。
【分帧关键姿态】
F0 起手：右脚微向后踏实，剑收至右胸前、剑身近乎水平，左手向后平衡，重心在后脚。
F1 蓄势：髋部微拧，剑向后收 2–4px，肩膀压低，发束向后蓄。
F2 推送起：前脚掌踩实但不前冲，右臂由胸前往前直推，剑身转水平、剑尖朝向画面前方，夹克下摆起动。
F3 剑气脱手：右臂推至七分满，剑尖前 1–4 格出现一抹极窄银白气刃（只用 #C9D9DC / #E5EBEE / #F6F9FA），手腕有明显推送停顿。
F4 推送定格：右臂全伸、剑尖最远，气刃延伸到最长（≤4 格），上身微前倾但不弓步，发束甩到最前。
F5 余劲：手腕微沉、剑尖下垂 10–15°，气刃消散（本帧起不得再有气刃），衣摆开始回落。
F6 收剑：剑沿原路线拉回右侧，重心回中，发束回落。
F7 回站：回到与 idle F0 一致的站姿，剑归右侧下垂，可无缝衔接待机。

【硬性要求】
- 这是站桩式水平推送：水平质心偏移 ≤12px，禁止前冲弓步、禁止跳起；支撑脚始终 y=518。
- 气刃只出现在 F3 与 F4 两帧，宽 ≤4px、长 ≤32px，紧扣剑尖方向，不得画成独立飞行的剑气弹；其余 6 帧禁止任何气刃、拖影或粒子。
- 禁止发光、光晕、过曝、彩虹、蓝紫火焰、能量球、文字或符号。
- 剑全程握在右手；不得换手、双手握持、多把剑或脱手；剑身不得出画、弯曲、断裂。
- 8 帧为 8 个不同关键姿态（F7 与 idle F0 同姿允许，其余 7 个互不相同），禁止 2 姿态交替。
- F2–F4 剑尖轨迹是一条短促直线或小弧，强调推出去，不是从上往下的大弧劈砍。
```

**② 中文反向（整段複製）**

```text
禁止：3D 渲染、平滑打光、球体高光、空气笔、柔焦、抗锯齿、抖动噪点、高频噪声、随机散点、写实材质、向量图、赛璐璐动漫风、体素方块拼贴、白方块眼、纯黑粗描边、每个零件独立描边、模糊、光晕、过曝、文字、水印、Logo、混合像素尺寸、灰白棋盘格假透明、小图放大糊感、整块烘焙阴影、多帧复制粘贴、2 姿态交替冒充多帧、帧间上下弹跳/忽大忽小、镜像翻转代替原画、换发色/换服装/换脸、左手持剑/双手持剑/多把剑、剑身出画/断裂/弯曲/发光、色板外的新颜色、血迹/断肢、角标星标。
禁止：从上往下的近战大劈砍、前冲弓步、跳起发力、剑气只出现在单帧以外的帧、画成独立飞行弹体或能量球、蓝紫火焰、彩虹光、发光拖尾、粗大气刃、剑尖离开角色超过 4 格、F5 之后仍有气刃。
```

### English

**③ English positive (copy whole block)**

```text
[OUTPUT HARD CONSTRAINTS — all required]
1. True transparent RGBA (alpha=0). Never paint a checkerboard; if transparency is impossible use solid magenta #FF00FF and note it.
2. Locked 64-color palette (listed in item 11): every final pixel must be a subset of these 64 colors, no extra colors. Uniform flat fills (same-color adjacency >=55%), no dithering or pixel noise.
3. Native pixel grid 1:1, no upscaling, resampling or antialiasing.
4. Hand-drawn pixel art, NOT 3D render: discrete color bands following anatomy, segmented joints, selective dark blue-grey outline (no thick pure black), cold key light from upper-left 315 degrees with warm bounce at the bottom.
5. Six-layer eyes: dark socket, warm sclera, shaded iris, dark pupil, cool white highlight, lower-lid bounce light.
6. Canvas 512x576 per frame, foot baseline fixed at y=518 (+-2px), character content within y 60..518; horizontal centroid drift <=12 px (this is a planted push, NOT a lunging slash); head top and sword tip stay inside the canvas (>=12 px margin left and right).
7. Every frame is a distinct key pose; no copied frames, no 2-pose alternation (F0 must differ from F2, F1 from F3).
8. At most a 1-2px contact shadow; no large elliptical ground shadow.
9. Same character as the reference frame: indigo-violet hair in a high bun with a gold hair tie, straight bangs, amber-brown eyes, green track jacket with white collar lining and white zipper, dark indigo trousers, red-orange sneakers with white soles, silver straight sword with gold crossguard held in her RIGHT hand; no recoloring, no costume change, no face change, no sword-hand swap.
10. All 8 directions hand-drawn originally; never mirror-flip. No text, logo, watermark, corner badge, star mark or background elements inside the frame.
11. Palette (64 colors): #0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

Task: attack_wave sword-energy push sprite sheet of the SAME character, 8 frames one-shot (18 fps, about 0.444 s, non-looping, visual release frame F3). Character design, palette, camera and pixel density must match the reference frame exactly; the reference only supplies identity and rendering style, redraw the poses as listed below. This is a HORIZONTAL PUSH releasing sword energy, NOT a downward melee chop — do not copy the attack sheet's big overhead arc.

[FACING] three-quarter front view facing bottom-left (south-west)
[CANVAS] 512x576 transparent PNG per frame; 8 frames in a horizontal strip -> 4096x576; supporting foot at baseline y=518; character content within y 60..518; head top, sword tip and energy edge must stay inside the canvas (>=12 px margin left and right).
[KEY POSES PER FRAME]
F0 wind-up: right foot steps slightly back and plants, sword drawn to the right chest almost horizontal, left arm counterbalances behind, weight on the back foot.
F1 gather: hips twist slightly, sword draws back 2-4 px, shoulders lower, hair gathers backward.
F2 push start: front foot plants without lunging, right arm drives forward from the chest, blade turns horizontal with the tip pointing in the facing direction, jacket hem starts trailing.
F3 energy release: right arm at seven-tenths extension, a very narrow pale silver energy edge appears 1-4 pixels ahead of the sword tip (only #C9D9DC / #E5EBEE / #F6F9FA), visible pause at the wrist.
F4 push freeze: right arm fully extended, sword tip at its furthest point, energy edge at maximum length (<=4 px grid cells), torso leans slightly forward but no lunge, hair thrown forward.
F5 follow-through: wrist dips, sword tip drops 10-15 degrees, energy edge dissipates (no energy edge from this frame onward), jacket hem falls back.
F6 recover: blade draws back along the same path to the right side, weight recenters, hair drops.
F7 return to stance: exact idle F0 standing pose, sword hanging at her right side, seamless lead into idle.

[HARD REQUIREMENTS]
- Planted horizontal push: horizontal centroid drift <=12 px; no lunging, no jump; supporting foot fixed at y=518.
- Energy edge ONLY on F3 and F4, at most 4 px wide and 32 px long, hugging the sword-tip direction, never a separate flying projectile; no energy edge, trail or particle on the other 6 frames.
- No glow, bloom, overexposure, rainbow, blue-purple flame, energy orb, text or symbols.
- Sword stays in her right hand; no hand swap, no two-handed grip, no multiple swords, no dropping; blade must not leave the canvas, bend or break.
- 8 frames are 8 distinct key poses (F7 equals idle F0; the other 7 all differ); no 2-pose alternation.
- F2-F4 blade tip traces a short straight line or small arc — a push, not a big overhead downward slash.
```

**④ English negative (copy whole block)**

```text
NEGATIVE: 3d render, smooth shading, airbrush, soft gradient, spherical highlight, depth of field, blurry, antialiasing, dithering noise, film grain, high-frequency noise, random speckles, photorealistic, vector art, cel-shaded anime, voxel blocky body, single white square eye, thick pure black outline, uniform outline, glow, bloom, overexposed, text, watermark, logo, mixed pixel scale, fake checkerboard transparency, upscaled low-res blur, baked large ellipse shadow, copied identical frames, two alternating poses for multiple frames, vertical bounce or size flicker between frames, mirror-flipped directions, recolored hair, changed outfit, changed face, sword in left hand, two-handed grip, multiple swords, sword leaving canvas, bent or glowing blade, colors outside the 64-color palette, blood, gore, extra corner badge or star watermark.
NEGATIVE: overhead downward melee chop, lunging step, jumping takeoff, energy edge on any frame other than F3 and F4, separate flying projectile or energy orb, blue-purple flame, rainbow light, glowing trail, thick energy blade, sword tip more than 4 cells away from the character, any energy edge remaining from F5 onward.
```

---

銀橙AI出品，官網 https://yinchengai.cn/，反饋郵箱：yincheng@yinchengai.cn，微信公眾號：銀橙AI。
