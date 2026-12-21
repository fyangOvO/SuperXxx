# 英雄 8 向 2K · S / E 向 idle / attack / hurt / dead 完整提示詞（可直接複製）

- 日期：2026-12-18
- 來源：`design/spec-card-hero-actions.md`（由 `tools/gen_hero_prompt_doc.py` 自動拼裝，改規格卡後重跑即可同步）
- 適用：`hero_swordswoman_8dir_walk_2K_64colors`（512×576 / 幀、64 色鎖定色板、基線 y=518、右手持劍）
- 已過審樣張：SE 向 idle/attack/dead 在 `design/reference/hero_se_actions/sheets/`、8 幀 hurt 在 `design/reference/hero_se_actions_8f/sheets/`（僅作姿態節奏與質量基準，**方向不可照抄**）

## 用法（每組 4 段，一次只出 1 向 × 1 動作）

1. 工具掛參考圖：`design/reference/hero_ref_frames/hero_walk_<DIR>_f0.png`（512×576，walk 第 0 幀）；重繪幅度低，只改姿態不改頭臉/髮型/服裝/配色/機位。
2. 中文：整段複製「① 中文正向」+「② 中文反向」（正向已含 11 條公共硬約束 + 動作內容段 + 方向校正；反向已含通用反向 + 動作專屬反向）。
3. English: copy「③ English positive」+「④ English negative」as whole blocks (positive includes 11 hard constraints + action content + facing correction; negative includes general + action-specific).
4. 產出逐幀 512×576 或橫表後，先跑量化再談接入：

```bash
python tools/review_hero_actions.py <橫表或幀目錄> design/reference/hero_se_actions_8f/combat_actions_manifest.json
```

| 動作 | 幀數 | fps | 橫表 | 樣張（SE 已過審） |
|---|---|---|---|---|
| idle | 8 幀 | 6 fps 循環 ≈1.33s | 4096×576 | `design/reference/hero_se_actions/sheets/hero_idle_se_4096x576.png` |
| attack | 8 幀 | 18 fps 單次 ≈0.44s，F4 命中 | 4096×576 | `design/reference/hero_se_actions/sheets/hero_attack_se_4096x576.png` |
| hurt | 8 幀 | 12 fps 單次 ≈0.667s | 4096×576 | `design/reference/hero_se_actions_8f/sheets/hero_hurt_se_4096x576.png` |
| dead | 8 幀 | 10 fps 單次 ≈0.8s，F7 保持 | 4096×576 | `design/reference/hero_se_actions/sheets/hero_dead_se_4096x576.png` |

> 驗收門檻見規格卡 §九（色數 40–64 且全在 64 色板內、同色相鄰 ≥55%、孤立 ≤5%、基線 518、幀唯一性、IoU、質心漂移等）。

## 目錄

- [S · idle 待機](#s-idle)
- [S · attack 攻擊](#s-attack)
- [S · hurt 受擊](#s-hurt)
- [S · dead 倒地](#s-dead)
- [E · idle 待機](#e-idle)
- [E · attack 攻擊](#e-attack)
- [E · hurt 受擊](#e-hurt)
- [E · dead 倒地](#e-dead)

---

<a id="s-idle"></a>

## 1. S · idle 待機 — 待機（呼吸循環）

| 項 | 值 |
|---|---|
| 參考幀（機位 / 設計 / 畫法） | `design/reference/hero_ref_frames/hero_walk_S_f0.png` |
| 已過審同動作樣張（僅姿態節奏參考） | `design/reference/hero_se_actions/sheets/hero_idle_se_4096x576.png` |
| 輸出 | 8 幀；6 fps 循環 ≈1.33s；角色內容 y 60..518、基線 y=518、64 色鎖定 |
| 工具設定 | 輸出 8 幀 4096×576 橫表（或 8 張 512×576 逐幀）；循環動畫；參考圖重繪幅度低；一次只出 1 向 × 1 動作 |

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【输出硬约束 — 全部满足，缺一即退】
1. 真透明底 RGBA（alpha=0），不要把棋盘格画进图；若无法透明，改用纯洋红 #FF00FF 纯色底并在交付说明注明。
2. 锁定 64 色色板（见文末），成品像素级颜色必须是这 64 色的子集，禁止新增色；同一平涂区域颜色完全一致（同色相邻率 ≥55%），禁止像素噪声抖动。
3. 原生像素格 1:1 交付，禁止小图放大、重采样、抗锯齿。
4. 手绘像素画，非 3D 渲染：离散色阶块按形体走向铺色、分段关节、选择性深蓝灰轮廓（禁纯黑粗边）、左上 315° 冷主光 + 底部环境反光。
5. 眼睛 6 层：深色眼眶 / 暖白眼白 / 带深浅的虹膜 / 深色瞳孔 / 冷白高光点 / 下睑反光（闭眼帧用眼睑弧线与眉形表达，不画白块黑块）。
6. 画布 512×576 / 帧，脚底基线 y=518 固定（±2px），角色内容区 y 60..518；每帧主体宽/高差 ≤3%（idle）；质心漂移按动作区分：idle ≤4px、attack ≤20px、hurt 水平 ≤20px 且垂直 ≤60px（最大后仰到起身）、dead 水平 ≤30px。
7. 每帧都是不同关键姿态，禁止复制同一帧、禁止 2 姿态交替充数（F0 与 F2、F1 与 F3 不得同姿）。
8. 最多 1–2px 贴地阴影，禁止整块椭圆大阴影。
9. 与参考帧同一角色同一设计：靛紫色头发高发髻+金色发圈、齐刘海、琥珀棕眼、绿色运动夹克（白色立领内衬+白色拉链）、深靛蓝长裤、红橙白底运动鞋、右手银色直剑金色十字护手；禁止换色/换装/换脸/换手。
10. 8 向全原画，禁止镜像翻转；画面内禁任何文字、Logo、水印、角标、星标或背景元素。
11. 色板（64 色）：#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

任务：同一角色的 idle 待机动作像素精灵表，8 帧循环（6 fps，约 1.33 秒一圈）。仅做呼吸与微小惯性摆动，角色设计、配色、机位、像素密度与参考帧完全一致。

【方向】正面朝向镜头（南向），全身正面
【画布】单帧 512×576 透明 PNG；横排 8 帧 → 4096×576；脚底基线 y=518（8 帧零漂移）；角色内容 y 60..518。
【分帧关键姿态】
F0 基准站姿：双脚与肩同宽站稳，肩放松，右手持剑斜垂于身侧、剑尖靠近地面但不穿地，左手自然下垂。
F1 吸气起：胸廓上提 1–2px，双肩微抬，握剑手腕上提、剑尖离地 2px，刘海与鬓发开始外摆。
F2 吸气峰：发髻顶部与发尾向外摆 1–2px，夹克下摆微鼓，剑身随呼吸轻斜 1°。
F3 呼气初：双肩下沉 1px，重心微向一侧移 1px，刘海回落。
F4 呼气末：胸廓回落，剑尖回摆 1px，衣摆贴回，发尾开始回摆。
F5 反向余摆：重心回正，发束反方向补摆 1px，夹克下摆回弹 1px。
F6 收束：姿态接近 F0，剑尖比 F0 高 1px，发梢尚未完全静止。
F7 循环收口：与 F0 无缝衔接，只保留发尾/衣摆 1px 余摆，不得与 F0 像素完全相同。

【硬性要求】
- 脚底 8 帧固定在 y=518；质心漂移 ≤4px；不得整体平移或上下弹跳。
- 8 帧必须是 8 个不同画面（像素哈希全不同），至少 4 个肉眼可辨的关键姿态（F0/F2/F4/F6 的胸廓、肩线、发束、剑尖位置有差异）。
- 动作幅度靠轮廓 1–2px 级位移与明暗色阶 1 档变化表达，禁止像素抖动噪点冒充呼吸。
- 剑始终在右手，不得换手、离手；剑尖与剑身全程完整在画面内。
- 不添加任何光晕、粒子、文字、符号或地面大阴影。

【方向校正·正面】機位為正面朝鏡頭：前衝是朝畫面下方的縱深位移（前腳略靠下、後腳略靠上），不要畫成左右劈腿的側弓箭步；劍握在她的右手 → 畫面左側，禁止鏡像成劍在畫面右側；臉與胸口正對鏡頭，不要轉成 3/4 或側面。
```

**② 中文反向（整段複製）**

```text
禁止：3D 渲染、平滑打光、球体高光、空气笔、柔焦、抗锯齿、抖动噪点、高频噪声、随机散点、写实材质、向量图、赛璐璐动漫风、体素方块拼贴、白方块眼、纯黑粗描边、每个零件独立描边、模糊、光晕、过曝、文字、水印、Logo、混合像素尺寸、灰白棋盘格假透明、小图放大糊感、整块烘焙阴影、多帧复制粘贴、2 姿态交替冒充多帧、帧间上下弹跳/忽大忽小、镜像翻转代替原画、换发色/换服装/换脸、左手持剑/双手持剑/多把剑、剑身出画/断裂/弯曲/发光、色板外的新颜色、血迹/断肢、角标星标。
禁止整帧平移/上下浮动、禁止头发像大风乱飞、禁止剑尖插地或离手、禁止胸廓夸张起伏（呼吸幅度 ≤2px）、禁止把 8 帧做成 8 张一模一样的站姿。
```

### English

**③ English positive (copy whole block)**

```text
[OUTPUT HARD CONSTRAINTS — all required]
1. True transparent RGBA (alpha=0). Never paint a checkerboard; if transparency is impossible use solid magenta #FF00FF and note it.
2. Locked 64-color palette (listed at the end): every final pixel must be a subset of these 64 colors, no extra colors. Uniform flat fills (same-color adjacency >=55%), no dithering or pixel noise.
3. Native pixel grid 1:1, no upscaling, resampling or antialiasing.
4. Hand-drawn pixel art, NOT 3D render: discrete color bands following anatomy, segmented joints, selective dark blue-grey outline (no thick pure black), cold key light from upper-left 315 degrees with warm bounce at the bottom.
5. Six-layer eyes: dark socket, warm sclera, shaded iris, dark pupil, cool white highlight, lower-lid bounce light (closed-eye frames use eyelid arcs and brow shape, never white or black blobs).
6. Canvas 512x576 per frame, foot baseline fixed at y=518 (+-2px), character content within y 60..518; per-frame width/height variation <=3% (idle); centroid drift by action: idle <=4 px, attack <=20 px, hurt <=20 px horizontal and <=60 px vertical (max recoil to standing), dead <=30 px horizontal.
7. Every frame is a distinct key pose; no copied frames, no 2-pose alternation (F0 must differ from F2, F1 from F3).
8. At most a 1-2px contact shadow; no large elliptical ground shadow.
9. Same character as the reference frame: indigo-violet hair in a high bun with a gold hair tie, straight bangs, amber-brown eyes, green track jacket with white collar lining and white zipper, dark indigo trousers, red-orange sneakers with white soles, silver straight sword with gold crossguard held in her RIGHT hand; no recoloring, no costume change, no face change, no sword-hand swap.
10. All 8 directions hand-drawn originally; never mirror-flip. No text, logo, watermark, corner badge, star mark or background elements inside the frame.
11. Palette (64 colors): #0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

Task: idle animation sprite sheet of the SAME character, 8 frames looping (6 fps, about 1.33 s per loop). Only breathing and small inertia sway; character design, palette, camera and pixel density must match the reference frame exactly.

[FACING] facing south, front view toward the viewer
[CANVAS] 512x576 transparent PNG per frame; 8 frames in a horizontal strip -> 4096x576; foot baseline fixed at y=518 (zero drift across all 8 frames); character content within y 60..518.
[KEY POSES PER FRAME]
F0 base stance: feet shoulder-width apart, relaxed shoulders, sword held in her right hand angled down beside her, tip near the ground but not crossing it, left arm hanging naturally.
F1 inhale: chest rises 1-2 px, shoulders lift slightly, sword wrist lifts so the tip is 2 px off the ground, bangs and side locks start to sway out.
F2 inhale peak: top bun and hair tips sway out 1-2 px, jacket hem puffs slightly, blade tilts 1 degree with the breath.
F3 exhale start: shoulders drop 1 px, weight shifts 1 px to one side, bangs fall back.
F4 exhale end: chest settles, sword tip swings back 1 px, jacket hem rests back, hair tips start returning.
F5 counter-sway: weight re-centers, hair strands overshoot 1 px the other way, jacket hem bounces 1 px.
F6 settle: pose close to F0, sword tip 1 px higher than F0, hair ends not fully still.
F7 loop closure: seamless lead-in to F0, only 1 px residual sway in hair tips and hem; must NOT be pixel-identical to F0.

[HARD REQUIREMENTS]
- Feet locked at y=518 for all 8 frames; centroid drift <=4 px; no whole-body translation or vertical bounce.
- All 8 frames must be different images (unique pixel hashes) with at least 4 clearly readable key poses (chest, shoulder line, hair strands and sword tip differ between F0/F2/F4/F6).
- Motion expressed through 1-2 px silhouette shifts and 1-step shading band changes; no pixel noise faking breath.
- The sword stays in her right hand the whole time, never swapped, never dropped; tip and blade fully inside the canvas.
- No glow, particles, text, symbols or large ground shadow.

[FACING CORRECTION - front view] Front view toward the viewer: the lunge moves in depth toward the bottom of the canvas (front foot lower, back foot higher), never a sideways split stance; the sword is in her RIGHT hand which appears on the LEFT side of the image, never mirror it to the right; face and chest squarely face the viewer, never turn into a 3/4 or profile view.
```

**④ English negative (copy whole block)**

```text
NEGATIVE: 3d render, smooth shading, airbrush, soft gradient, spherical highlight, depth of field, blurry, antialiasing, dithering noise, film grain, high-frequency noise, random speckles, photorealistic, vector art, cel-shaded anime, voxel blocky body, single white square eye, thick pure black outline, uniform outline, glow, bloom, overexposed, text, watermark, logo, mixed pixel scale, fake checkerboard transparency, upscaled low-res blur, baked large ellipse shadow, copied identical frames, two alternating poses for multiple frames, vertical bounce or size flicker between frames, mirror-flipped directions, recolored hair, changed outfit, changed face, sword in left hand, two-handed grip, multiple swords, sword leaving canvas, bent or glowing blade, colors outside the 64-color palette, blood, gore, extra corner badge or star watermark.
no whole-frame translation or vertical floating, no hair flying like strong wind, no sword tip stabbing the ground or leaving the hand, no exaggerated chest heave (breathing amplitude <=2px), no 8 identical standing frames.
```

---

<a id="s-attack"></a>

## 2. S · attack 攻擊 — 攻擊（揮劍單次）

| 項 | 值 |
|---|---|
| 參考幀（機位 / 設計 / 畫法） | `design/reference/hero_ref_frames/hero_walk_S_f0.png` |
| 已過審同動作樣張（僅姿態節奏參考） | `design/reference/hero_se_actions/sheets/hero_attack_se_4096x576.png` |
| 輸出 | 8 幀；18 fps 單次 ≈0.44s，F4 命中；角色內容 y 60..518、基線 y=518、64 色鎖定 |
| 工具設定 | 輸出 8 幀 4096×576 橫表（或 8 張 512×576 逐幀）；非循環；參考圖重繪幅度低；一次只出 1 向 × 1 動作 |

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【输出硬约束 — 全部满足，缺一即退】
1. 真透明底 RGBA（alpha=0），不要把棋盘格画进图；若无法透明，改用纯洋红 #FF00FF 纯色底并在交付说明注明。
2. 锁定 64 色色板（见文末），成品像素级颜色必须是这 64 色的子集，禁止新增色；同一平涂区域颜色完全一致（同色相邻率 ≥55%），禁止像素噪声抖动。
3. 原生像素格 1:1 交付，禁止小图放大、重采样、抗锯齿。
4. 手绘像素画，非 3D 渲染：离散色阶块按形体走向铺色、分段关节、选择性深蓝灰轮廓（禁纯黑粗边）、左上 315° 冷主光 + 底部环境反光。
5. 眼睛 6 层：深色眼眶 / 暖白眼白 / 带深浅的虹膜 / 深色瞳孔 / 冷白高光点 / 下睑反光（闭眼帧用眼睑弧线与眉形表达，不画白块黑块）。
6. 画布 512×576 / 帧，脚底基线 y=518 固定（±2px），角色内容区 y 60..518；每帧主体宽/高差 ≤3%（idle）；质心漂移按动作区分：idle ≤4px、attack ≤20px、hurt 水平 ≤20px 且垂直 ≤60px（最大后仰到起身）、dead 水平 ≤30px。
7. 每帧都是不同关键姿态，禁止复制同一帧、禁止 2 姿态交替充数（F0 与 F2、F1 与 F3 不得同姿）。
8. 最多 1–2px 贴地阴影，禁止整块椭圆大阴影。
9. 与参考帧同一角色同一设计：靛紫色头发高发髻+金色发圈、齐刘海、琥珀棕眼、绿色运动夹克（白色立领内衬+白色拉链）、深靛蓝长裤、红橙白底运动鞋、右手银色直剑金色十字护手；禁止换色/换装/换脸/换手。
10. 8 向全原画，禁止镜像翻转；画面内禁任何文字、Logo、水印、角标、星标或背景元素。
11. 色板（64 色）：#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

任务：同一角色的 attack 挥剑攻击像素精灵表，8 帧单次（18 fps，约 0.44 秒，命中帧 F4，非循环）。角色设计、配色、机位、像素密度与参考帧完全一致；参考帧只提供人物设计与画法，姿态按下列分帧重画。

【方向】正面朝向镜头（南向），全身正面
【画布】单帧 512×576 透明 PNG；横排 8 帧 → 4096×576；支撑脚脚底 y=518；角色内容 y 60..518，头顶与剑尖不得出画（左右留白 ≥12px）。
【分帧关键姿态】
F0 起手蓄力：右脚后撤半步，剑收至右肩后上方，躯干微右转，左臂前伸保持平衡，重心在后脚。
F1 蓄满：剑举至头顶后方最高点，上身略后倾，前脚脚跟微抬，发束向后蓄势。
F2 启动上步：前脚向前迈出踩实，髋部左旋带动躯干，剑开始自上向前划弧（约 45°），夹克下摆起动。
F3 挥至中段：剑身斜向前下方约 120°，躯干前倾，夹克下摆与发束向后甩，后腿蹬直。
F4 命中定格：剑身伸至身前最远处（前下约 45°），前膝弯曲、后腿蹬直，发束甩到最前，左臂后摆，重心压在前脚。
F5 余势：剑到达左前最低点，上身继续前压，夹克下摆回落。
F6 收势：重心回撤，剑沿弧线拉回右侧，发束回落，双腿收回。
F7 回站：回到与 idle F0 一致的站姿，剑归右侧下垂，可无缝衔接待机。

【硬性要求】
- 剑全程握在右手；不得换手、双手握持、多把剑或剑脱手；剑身不得出画、弯曲、断裂。
- 允许 F4 或 F5 带 1 帧极窄浅银剑弧（≤3px 宽，只用现有色板 #C9D9DC / #E5EBEE / #9FA9B5），禁止发光、光晕或大面积拖影。
- 支撑脚贴地 y=518；前冲靠髋部与躯干位移（水平质心偏移 ≤20px），F7 回到起始质心 ±3px。
- 8 帧为 8 个不同关键姿态（F7 与 idle F0 同姿，其余 7 个互不相同），禁止 2 姿态交替。
- 挥剑弧线连贯：F1–F4 相邻帧轮廓必须明显变化，剑尖轨迹是一条平滑连续的弧。
- 不添加任何文字、特效符号、地面大阴影、血迹。

【方向校正·正面】機位為正面朝鏡頭：前衝是朝畫面下方的縱深位移（前腳略靠下、後腳略靠上），不要畫成左右劈腿的側弓箭步；劍握在她的右手 → 畫面左側，禁止鏡像成劍在畫面右側；臉與胸口正對鏡頭，不要轉成 3/4 或側面。
```

**② 中文反向（整段複製）**

```text
禁止：3D 渲染、平滑打光、球体高光、空气笔、柔焦、抗锯齿、抖动噪点、高频噪声、随机散点、写实材质、向量图、赛璐璐动漫风、体素方块拼贴、白方块眼、纯黑粗描边、每个零件独立描边、模糊、光晕、过曝、文字、水印、Logo、混合像素尺寸、灰白棋盘格假透明、小图放大糊感、整块烘焙阴影、多帧复制粘贴、2 姿态交替冒充多帧、帧间上下弹跳/忽大忽小、镜像翻转代替原画、换发色/换服装/换脸、左手持剑/双手持剑/多把剑、剑身出画/断裂/弯曲/发光、色板外的新颜色、血迹/断肢、角标星标。
禁止剑离开右手/换手/双手握持、禁止多余剑影或发光拖尾、禁止剑出画或剑尖触边被裁、禁止身体腾空飞起、禁止站姿不动只挥剑、禁止 8 帧只做 2 个姿势来回。
```

### English

**③ English positive (copy whole block)**

```text
[OUTPUT HARD CONSTRAINTS — all required]
1. True transparent RGBA (alpha=0). Never paint a checkerboard; if transparency is impossible use solid magenta #FF00FF and note it.
2. Locked 64-color palette (listed at the end): every final pixel must be a subset of these 64 colors, no extra colors. Uniform flat fills (same-color adjacency >=55%), no dithering or pixel noise.
3. Native pixel grid 1:1, no upscaling, resampling or antialiasing.
4. Hand-drawn pixel art, NOT 3D render: discrete color bands following anatomy, segmented joints, selective dark blue-grey outline (no thick pure black), cold key light from upper-left 315 degrees with warm bounce at the bottom.
5. Six-layer eyes: dark socket, warm sclera, shaded iris, dark pupil, cool white highlight, lower-lid bounce light (closed-eye frames use eyelid arcs and brow shape, never white or black blobs).
6. Canvas 512x576 per frame, foot baseline fixed at y=518 (+-2px), character content within y 60..518; per-frame width/height variation <=3% (idle); centroid drift by action: idle <=4 px, attack <=20 px, hurt <=20 px horizontal and <=60 px vertical (max recoil to standing), dead <=30 px horizontal.
7. Every frame is a distinct key pose; no copied frames, no 2-pose alternation (F0 must differ from F2, F1 from F3).
8. At most a 1-2px contact shadow; no large elliptical ground shadow.
9. Same character as the reference frame: indigo-violet hair in a high bun with a gold hair tie, straight bangs, amber-brown eyes, green track jacket with white collar lining and white zipper, dark indigo trousers, red-orange sneakers with white soles, silver straight sword with gold crossguard held in her RIGHT hand; no recoloring, no costume change, no face change, no sword-hand swap.
10. All 8 directions hand-drawn originally; never mirror-flip. No text, logo, watermark, corner badge, star mark or background elements inside the frame.
11. Palette (64 colors): #0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

Task: attack sword-swing sprite sheet of the SAME character, 8 frames one-shot (18 fps, about 0.44 s, impact frame F4, non-looping). Character design, palette, camera and pixel density must match the reference frame exactly; the reference only supplies identity and rendering style, redraw the poses as listed below.

[FACING] facing south, front view toward the viewer
[CANVAS] 512x576 transparent PNG per frame; 8 frames in a horizontal strip -> 4096x576; supporting foot at baseline y=518; character content within y 60..518; head top and sword tip must stay inside the canvas (>=12 px margin left and right).
[KEY POSES PER FRAME]
F0 wind-up start: right foot steps half a pace back, sword drawn behind the right shoulder, torso turns slightly right, left arm reaches forward for balance, weight on the back foot.
F1 full wind-up: blade raised to the highest point behind the head, upper body leans back slightly, front heel lifts, hair gathers back.
F2 launch step: front foot steps forward and plants, hips rotate left driving the torso, blade starts sweeping forward-down in an arc (about 45 degrees), jacket hem starts trailing.
F3 mid-swing: blade points forward-down at about 120 degrees, torso leans forward, jacket hem and hair stream backward, back leg straightens.
F4 impact freeze: blade fully extended forward at the furthest reach (front-down about 45 degrees), front knee bent, back leg straight, hair thrown forward, left arm swings back, weight over the front foot.
F5 follow-through: blade reaches its lowest forward-left point, torso presses forward, jacket hem falls back.
F6 recovery: weight pulls back, blade draws back along the arc to the right side, hair drops, feet recover.
F7 return to stance: exact idle F0 standing pose, sword hanging at her right side, seamless lead into idle.

[HARD REQUIREMENTS]
- Sword stays in her right hand for the whole action; no hand swap, no two-handed grip, no multiple swords, no dropping; blade must not leave the canvas, bend or break.
- F4 or F5 may include one frame of a very thin pale silver arc trail (<=3 px wide, only existing palette colors #C9D9DC / #E5EBEE / #9FA9B5); no glow, bloom or large smear.
- Supporting foot stays on y=518; lunge comes from hips and torso (horizontal centroid shift <=20 px), F7 returns to the starting centroid within 3 px.
- 8 frames are 8 distinct key poses (F7 equals idle F0; the other 7 all differ); no 2-pose alternation.
- Swing arc must be continuous: silhouettes change clearly between F1-F4; the blade tip traces one smooth continuous arc.
- No text, effect symbols, large ground shadow or blood.

[FACING CORRECTION - front view] Front view toward the viewer: the lunge moves in depth toward the bottom of the canvas (front foot lower, back foot higher), never a sideways split stance; the sword is in her RIGHT hand which appears on the LEFT side of the image, never mirror it to the right; face and chest squarely face the viewer, never turn into a 3/4 or profile view.
```

**④ English negative (copy whole block)**

```text
NEGATIVE: 3d render, smooth shading, airbrush, soft gradient, spherical highlight, depth of field, blurry, antialiasing, dithering noise, film grain, high-frequency noise, random speckles, photorealistic, vector art, cel-shaded anime, voxel blocky body, single white square eye, thick pure black outline, uniform outline, glow, bloom, overexposed, text, watermark, logo, mixed pixel scale, fake checkerboard transparency, upscaled low-res blur, baked large ellipse shadow, copied identical frames, two alternating poses for multiple frames, vertical bounce or size flicker between frames, mirror-flipped directions, recolored hair, changed outfit, changed face, sword in left hand, two-handed grip, multiple swords, sword leaving canvas, bent or glowing blade, colors outside the 64-color palette, blood, gore, extra corner badge or star watermark.
no sword in left hand, hand swap or two-handed grip, no extra sword copies or glowing trail, no blade clipped by the canvas edge, no jumping or flying body, no standing-still-with-waving-sword, no 2-pose alternation across 8 frames.
```

---

<a id="s-hurt"></a>

## 3. S · hurt 受擊 — 受擊（後仰→回正→起身）

| 項 | 值 |
|---|---|
| 參考幀（機位 / 設計 / 畫法） | `design/reference/hero_ref_frames/hero_walk_S_f0.png` |
| 已過審同動作樣張（僅姿態節奏參考） | `design/reference/hero_se_actions_8f/sheets/hero_hurt_se_4096x576.png` |
| 輸出 | 8 幀；12 fps 單次 ≈0.667s；角色內容 y 60..518、基線 y=518、64 色鎖定 |
| 工具設定 | 輸出 8 幀 4096×576 橫表（或 8 張 512×576 逐幀）；非循環，F7 與 idle F0 相同；參考圖重繪幅度低；一次只出 1 向 × 1 動作 |

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【输出硬约束 — 全部满足，缺一即退】
1. 真透明底 RGBA（alpha=0），不要把棋盘格画进图；若无法透明，改用纯洋红 #FF00FF 纯色底并在交付说明注明。
2. 锁定 64 色色板（见文末），成品像素级颜色必须是这 64 色的子集，禁止新增色；同一平涂区域颜色完全一致（同色相邻率 ≥55%），禁止像素噪声抖动。
3. 原生像素格 1:1 交付，禁止小图放大、重采样、抗锯齿。
4. 手绘像素画，非 3D 渲染：离散色阶块按形体走向铺色、分段关节、选择性深蓝灰轮廓（禁纯黑粗边）、左上 315° 冷主光 + 底部环境反光。
5. 眼睛 6 层：深色眼眶 / 暖白眼白 / 带深浅的虹膜 / 深色瞳孔 / 冷白高光点 / 下睑反光（闭眼帧用眼睑弧线与眉形表达，不画白块黑块）。
6. 画布 512×576 / 帧，脚底基线 y=518 固定（±2px），角色内容区 y 60..518；每帧主体宽/高差 ≤3%（idle）；质心漂移按动作区分：idle ≤4px、attack ≤20px、hurt 水平 ≤20px 且垂直 ≤60px（最大后仰到起身）、dead 水平 ≤30px。
7. 每帧都是不同关键姿态，禁止复制同一帧、禁止 2 姿态交替充数（F0 与 F2、F1 与 F3 不得同姿）。
8. 最多 1–2px 贴地阴影，禁止整块椭圆大阴影。
9. 与参考帧同一角色同一设计：靛紫色头发高发髻+金色发圈、齐刘海、琥珀棕眼、绿色运动夹克（白色立领内衬+白色拉链）、深靛蓝长裤、红橙白底运动鞋、右手银色直剑金色十字护手；禁止换色/换装/换脸/换手。
10. 8 向全原画，禁止镜像翻转；画面内禁任何文字、Logo、水印、角标、星标或背景元素。
11. 色板（64 色）：#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

任务：同一角色的 hurt 受击动作像素精灵表，8 帧单次（12 fps，约 0.667 秒，非循环；末帧 F7 与 idle F0 像素一致，可无缝回站姿）。角色设计、配色、机位、像素密度与参考帧完全一致；以 SE 已过审的 8 帧重画版为姿态基准，不是旧 4 帧补尾。

【方向】正面朝向镜头（南向），全身正面
【画布】单帧 512×576 透明 PNG；横排 8 帧 → 4096×576；脚底基线 y=518；角色内容 y 60..518。
【分帧关键姿态】
F0 受击瞬间：上身向后折，头后仰，双眼紧闭，眉头皱起，剑臂下垂，左臂抬起护在胸前，后脚开始后撤。
F1 后仰加深：脊背后弓加剧，后脚向后迈出，发髻与刘海向前甩，夹克胸口压缩出褶皱，剑尖随手臂后摆。
F2 后仰峰：后弓接近最大，重心压在后脚，头发前甩至最前，左臂护胸抬高。
F3 最大后仰：脊背后弓达最大、上身向后折至极限，后脚踩实，双眼紧闭，剑身向后斜垂。
F4 回正起：上身开始收回直立，睁眼、眉头紧锁、琥珀眼目光坚定，右手重新握紧剑柄，发束开始回落。
F5 护胸站起：左臂仍护在胸前，后脚回收半步，重心回到双脚之间，剑尖下垂。
F6 接近归位：基本回到站姿，只留发尾与衣摆极小余摆。
F7 归位：与 idle F0 像素一致的站姿（实测两帧哈希相同），可无缝衔接待机。

【硬性要求】
- 8 帧必须为 8 个不同画面（像素哈希全不同；F7 允许与 idle F0 相同，但不得与本表其他帧相同），至少 5 个肉眼可辨的关键姿态（F0/F1/F3/F4/F5 的后仰角度、护胸手臂、发束位置、剑尖方向明显不同）；禁止 2 姿态交替，禁止复制帧。
- 受击是上半身与重心的反应，不得整帧平移；支撑脚 y=518 固定，后撤脚落点仍在 y=518；水平质心偏移 ≤20px、垂直质心变化 ≤60px（后仰到起身的高度差），F7 回到 idle F0 起始质心 ±2px。
- 剑不得离手、不得换手；剑尖不出画。
- 眼睛：F0–F3 紧闭（用眼睑线与眉压表达，不画白块黑块），F4–F7 睁开并按 6 层眼结构画（眼眶/眼白/虹膜/瞳孔/冷白高光/下睑反光）。
- 不加闪白、受击星标、红闪、数字、文字或地面大阴影（受击闪白由引擎叠加）。

【方向校正·正面】機位為正面朝鏡頭：前衝是朝畫面下方的縱深位移（前腳略靠下、後腳略靠上），不要畫成左右劈腿的側弓箭步；劍握在她的右手 → 畫面左側，禁止鏡像成劍在畫面右側；臉與胸口正對鏡頭，不要轉成 3/4 或側面。
```

**② 中文反向（整段複製）**

```text
禁止：3D 渲染、平滑打光、球体高光、空气笔、柔焦、抗锯齿、抖动噪点、高频噪声、随机散点、写实材质、向量图、赛璐璐动漫风、体素方块拼贴、白方块眼、纯黑粗描边、每个零件独立描边、模糊、光晕、过曝、文字、水印、Logo、混合像素尺寸、灰白棋盘格假透明、小图放大糊感、整块烘焙阴影、多帧复制粘贴、2 姿态交替冒充多帧、帧间上下弹跳/忽大忽小、镜像翻转代替原画、换发色/换服装/换脸、左手持剑/双手持剑/多把剑、剑身出画/断裂/弯曲/发光、色板外的新颜色、血迹/断肢、角标星标。
禁止整帧后移或闪现、禁止剑脱手、禁止闭眼画成白块或黑块、禁止受击星标/红闪/数字、禁止人物缩小或消失、禁止在旧 4 帧后补 4 帧冒充重画、禁止 8 帧只做 2 个姿势来回。
```

### English

**③ English positive (copy whole block)**

```text
[OUTPUT HARD CONSTRAINTS — all required]
1. True transparent RGBA (alpha=0). Never paint a checkerboard; if transparency is impossible use solid magenta #FF00FF and note it.
2. Locked 64-color palette (listed at the end): every final pixel must be a subset of these 64 colors, no extra colors. Uniform flat fills (same-color adjacency >=55%), no dithering or pixel noise.
3. Native pixel grid 1:1, no upscaling, resampling or antialiasing.
4. Hand-drawn pixel art, NOT 3D render: discrete color bands following anatomy, segmented joints, selective dark blue-grey outline (no thick pure black), cold key light from upper-left 315 degrees with warm bounce at the bottom.
5. Six-layer eyes: dark socket, warm sclera, shaded iris, dark pupil, cool white highlight, lower-lid bounce light (closed-eye frames use eyelid arcs and brow shape, never white or black blobs).
6. Canvas 512x576 per frame, foot baseline fixed at y=518 (+-2px), character content within y 60..518; per-frame width/height variation <=3% (idle); centroid drift by action: idle <=4 px, attack <=20 px, hurt <=20 px horizontal and <=60 px vertical (max recoil to standing), dead <=30 px horizontal.
7. Every frame is a distinct key pose; no copied frames, no 2-pose alternation (F0 must differ from F2, F1 from F3).
8. At most a 1-2px contact shadow; no large elliptical ground shadow.
9. Same character as the reference frame: indigo-violet hair in a high bun with a gold hair tie, straight bangs, amber-brown eyes, green track jacket with white collar lining and white zipper, dark indigo trousers, red-orange sneakers with white soles, silver straight sword with gold crossguard held in her RIGHT hand; no recoloring, no costume change, no face change, no sword-hand swap.
10. All 8 directions hand-drawn originally; never mirror-flip. No text, logo, watermark, corner badge, star mark or background elements inside the frame.
11. Palette (64 colors): #0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

Task: hurt hit-reaction sprite sheet of the SAME character, 8 frames one-shot (12 fps, about 0.667 s, non-looping; final frame F7 is pixel-identical to idle F0 for a seamless return to stance). Character design, palette, camera and pixel density must match the reference frame exactly; follow the SE-approved 8-frame redraw as the pose basis, NOT the old 4-frame set with four frames appended.

[FACING] facing south, front view toward the viewer
[CANVAS] 512x576 transparent PNG per frame; 8 frames in a horizontal strip -> 4096x576; foot baseline y=518; character content within y 60..518.
[KEY POSES PER FRAME]
F0 impact: upper body folds backward, head snaps back, eyes squeezed shut, brows knitted, sword arm drops, left arm rises to guard the chest, back foot begins to step back.
F1 recoil deepens: spine arches back further, back foot steps behind, bun and bangs whip forward, jacket chest compresses into folds, sword tip swings back with the arm.
F2 recoil peak: arch near maximum, weight over the back foot, hair thrown furthest forward, left arm guards higher across the chest.
F3 max recoil: spine fully arched and upper body folded to its limit, back foot plants, eyes shut tight, blade angled back and downward.
F4 recover start: torso pulls upright, eyes open with knitted brows and determined amber gaze, right hand re-grips the hilt, hair starts falling back.
F5 rise guarding: left arm still guards the chest, back foot recovers half a pace, weight recenters between both feet, sword tip hangs down.
F6 near settle: essentially back to standing pose, only minimal residual sway in hair tips and hem.
F7 settle: pixel-identical standing pose to idle F0 (verified identical hashes in the approved set), seamless lead into idle.

[HARD REQUIREMENTS]
- All 8 frames must be different images (unique pixel hashes; F7 may equal idle F0 but must not equal any other frame in this sheet), with at least 5 clearly readable key poses (recoil angle, guarding arm, hair position and sword-tip direction differ clearly across F0/F1/F3/F4/F5); no 2-pose alternation, no duplicated frames.
- Hit reaction is in the torso and weight shift, never a whole-frame translation; supporting foot fixed at y=518, the stepped-back foot still lands at y=518; horizontal centroid shift <=20 px, vertical centroid change <=60 px (height difference between max recoil and standing), F7 returns to idle F0 start within 2 px.
- Sword never leaves her hand, never swapped; sword tip stays inside the canvas.
- Eyes: F0-F3 shut (expressed with eyelid line and brow pressure, no white or black blobs); F4-F7 open with the six-layer eye structure (socket, sclera, iris, pupil, cool highlight, lower-lid bounce).
- No white flash, hit star, red flash, numbers, text or large ground shadow (engine adds the damage flash).

[FACING CORRECTION - front view] Front view toward the viewer: the lunge moves in depth toward the bottom of the canvas (front foot lower, back foot higher), never a sideways split stance; the sword is in her RIGHT hand which appears on the LEFT side of the image, never mirror it to the right; face and chest squarely face the viewer, never turn into a 3/4 or profile view.
```

**④ English negative (copy whole block)**

```text
NEGATIVE: 3d render, smooth shading, airbrush, soft gradient, spherical highlight, depth of field, blurry, antialiasing, dithering noise, film grain, high-frequency noise, random speckles, photorealistic, vector art, cel-shaded anime, voxel blocky body, single white square eye, thick pure black outline, uniform outline, glow, bloom, overexposed, text, watermark, logo, mixed pixel scale, fake checkerboard transparency, upscaled low-res blur, baked large ellipse shadow, copied identical frames, two alternating poses for multiple frames, vertical bounce or size flicker between frames, mirror-flipped directions, recolored hair, changed outfit, changed face, sword in left hand, two-handed grip, multiple swords, sword leaving canvas, bent or glowing blade, colors outside the 64-color palette, blood, gore, extra corner badge or star watermark.
no whole-frame shift or teleport, no dropped sword, no closed eyes drawn as white or black blobs, no hit star or red flash or numbers, no shrinking or vanishing character, no appending four frames to the old four-frame set instead of redrawing, no 2-pose alternation across 8 frames.
```

---

<a id="s-dead"></a>

## 4. S · dead 倒地 — 倒地死亡（末幀保持）

| 項 | 值 |
|---|---|
| 參考幀（機位 / 設計 / 畫法） | `design/reference/hero_ref_frames/hero_walk_S_f0.png` |
| 已過審同動作樣張（僅姿態節奏參考） | `design/reference/hero_se_actions/sheets/hero_dead_se_4096x576.png` |
| 輸出 | 8 幀；10 fps 單次 ≈0.8s，F7 保持；角色內容 y 60..518、基線 y=518、64 色鎖定 |
| 工具設定 | 輸出 8 幀 4096×576 橫表（或 8 張 512×576 逐幀）；F6=F7 為允許的保持幀；參考圖重繪幅度低；一次只出 1 向 × 1 動作 |

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【输出硬约束 — 全部满足，缺一即退】
1. 真透明底 RGBA（alpha=0），不要把棋盘格画进图；若无法透明，改用纯洋红 #FF00FF 纯色底并在交付说明注明。
2. 锁定 64 色色板（见文末），成品像素级颜色必须是这 64 色的子集，禁止新增色；同一平涂区域颜色完全一致（同色相邻率 ≥55%），禁止像素噪声抖动。
3. 原生像素格 1:1 交付，禁止小图放大、重采样、抗锯齿。
4. 手绘像素画，非 3D 渲染：离散色阶块按形体走向铺色、分段关节、选择性深蓝灰轮廓（禁纯黑粗边）、左上 315° 冷主光 + 底部环境反光。
5. 眼睛 6 层：深色眼眶 / 暖白眼白 / 带深浅的虹膜 / 深色瞳孔 / 冷白高光点 / 下睑反光（闭眼帧用眼睑弧线与眉形表达，不画白块黑块）。
6. 画布 512×576 / 帧，脚底基线 y=518 固定（±2px），角色内容区 y 60..518；每帧主体宽/高差 ≤3%（idle）；质心漂移按动作区分：idle ≤4px、attack ≤20px、hurt 水平 ≤20px 且垂直 ≤60px（最大后仰到起身）、dead 水平 ≤30px。
7. 每帧都是不同关键姿态，禁止复制同一帧、禁止 2 姿态交替充数（F0 与 F2、F1 与 F3 不得同姿）。
8. 最多 1–2px 贴地阴影，禁止整块椭圆大阴影。
9. 与参考帧同一角色同一设计：靛紫色头发高发髻+金色发圈、齐刘海、琥珀棕眼、绿色运动夹克（白色立领内衬+白色拉链）、深靛蓝长裤、红橙白底运动鞋、右手银色直剑金色十字护手；禁止换色/换装/换脸/换手。
10. 8 向全原画，禁止镜像翻转；画面内禁任何文字、Logo、水印、角标、星标或背景元素。
11. 色板（64 色）：#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

任务：同一角色的 dead 倒地死亡像素精灵表，8 帧单次（10 fps，约 0.8 秒，非循环，末两帧保持静止）。角色设计、配色、机位、像素密度与参考帧完全一致；参考帧只提供人物设计与画法，姿态按下列分帧重画。

【方向】正面朝向镜头（南向），全身正面
【画布】单帧 512×576 透明 PNG；横排 8 帧 → 4096×576；接地线 y=518（身体最终落在地面处）；角色与剑必须完整在画布内。
【分帧关键姿态】
F0 中招：身体一震，双膝发软下沉，剑尖触地，眼神失焦，头微低。
F1 跪倒：双膝着地，上身前倾，头发垂落，剑仍握在右手、剑尖撑地。
F2 侧倒：髋部向右侧落地，躯干随之侧倾，右臂松开，剑脱手离手。
F3 着地：肩背触地，发髻松开贴地，剑落在身侧地面、紧邻右手。
F4 躺平：仰面偏侧躺，双腿微屈，左臂摊开，头侧向一边。
F5 余势：发尾与夹克下摆落地铺开，双腿落定，剑身平放。
F6 静止：闭眼，身体与剑完全静止，无任何抖动。
F7 保持：与 F6 同姿的静止保持帧（引擎停在末帧）。

【硬性要求】
- F0–F6 为 7 个不同关键姿态；F7 是有意的静止保持帧，与 F6 同姿、轮廓零漂移。
- 倒地过程连贯：身体高度逐帧下降，水平质心偏移 ≤30px；接地线 y=518，不得穿地或浮空。
- 剑：F0–F1 仍在右手，F2 脱手，F3 起落在身侧地面，全程完整在画布内，不得出画、断裂、发光。
- 姿势为倒地/躺卧，不出现血迹、断肢、伤口特写；允许 ≤4px 的 1–2 粒尘土碎屑（用 #616479 / #3B545D 色板色），可不加。
- 闭眼用眼睑弧线与眉形表达，不得画成白块/黑块；头发、夹克、长裤、鞋的 64 色配色逐帧保持一致，不得因躺倒变暗或变色。
- 不加任何文字、图标、大阴影、灵魂/幽灵特效。

【方向校正·正面】機位為正面朝鏡頭：前衝是朝畫面下方的縱深位移（前腳略靠下、後腳略靠上），不要畫成左右劈腿的側弓箭步；劍握在她的右手 → 畫面左側，禁止鏡像成劍在畫面右側；臉與胸口正對鏡頭，不要轉成 3/4 或側面。
```

**② 中文反向（整段複製）**

```text
禁止：3D 渲染、平滑打光、球体高光、空气笔、柔焦、抗锯齿、抖动噪点、高频噪声、随机散点、写实材质、向量图、赛璐璐动漫风、体素方块拼贴、白方块眼、纯黑粗描边、每个零件独立描边、模糊、光晕、过曝、文字、水印、Logo、混合像素尺寸、灰白棋盘格假透明、小图放大糊感、整块烘焙阴影、多帧复制粘贴、2 姿态交替冒充多帧、帧间上下弹跳/忽大忽小、镜像翻转代替原画、换发色/换服装/换脸、左手持剑/双手持剑/多把剑、剑身出画/断裂/弯曲/发光、色板外的新颜色、血迹/断肢、角标星标。
禁止悬浮或穿地、禁止弹起或回弹、禁止身体或剑出画被裁、禁止血迹/断肢/伤口、禁止躺倒后整体变灰变暗、禁止剑凭空消失或飞出画面、禁止表情变成夸张卡通晕眩符号。
```

### English

**③ English positive (copy whole block)**

```text
[OUTPUT HARD CONSTRAINTS — all required]
1. True transparent RGBA (alpha=0). Never paint a checkerboard; if transparency is impossible use solid magenta #FF00FF and note it.
2. Locked 64-color palette (listed at the end): every final pixel must be a subset of these 64 colors, no extra colors. Uniform flat fills (same-color adjacency >=55%), no dithering or pixel noise.
3. Native pixel grid 1:1, no upscaling, resampling or antialiasing.
4. Hand-drawn pixel art, NOT 3D render: discrete color bands following anatomy, segmented joints, selective dark blue-grey outline (no thick pure black), cold key light from upper-left 315 degrees with warm bounce at the bottom.
5. Six-layer eyes: dark socket, warm sclera, shaded iris, dark pupil, cool white highlight, lower-lid bounce light (closed-eye frames use eyelid arcs and brow shape, never white or black blobs).
6. Canvas 512x576 per frame, foot baseline fixed at y=518 (+-2px), character content within y 60..518; per-frame width/height variation <=3% (idle); centroid drift by action: idle <=4 px, attack <=20 px, hurt <=20 px horizontal and <=60 px vertical (max recoil to standing), dead <=30 px horizontal.
7. Every frame is a distinct key pose; no copied frames, no 2-pose alternation (F0 must differ from F2, F1 from F3).
8. At most a 1-2px contact shadow; no large elliptical ground shadow.
9. Same character as the reference frame: indigo-violet hair in a high bun with a gold hair tie, straight bangs, amber-brown eyes, green track jacket with white collar lining and white zipper, dark indigo trousers, red-orange sneakers with white soles, silver straight sword with gold crossguard held in her RIGHT hand; no recoloring, no costume change, no face change, no sword-hand swap.
10. All 8 directions hand-drawn originally; never mirror-flip. No text, logo, watermark, corner badge, star mark or background elements inside the frame.
11. Palette (64 colors): #0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

Task: dead collapse sprite sheet of the SAME character, 8 frames one-shot (10 fps, about 0.8 s, non-looping, last two frames hold still). Character design, palette, camera and pixel density must match the reference frame exactly; the reference only supplies identity and rendering style, redraw the poses as listed below.

[FACING] facing south, front view toward the viewer
[CANVAS] 512x576 transparent PNG per frame; 8 frames in a horizontal strip -> 4096x576; ground contact line y=518; character and sword fully inside the canvas.
[KEY POSES PER FRAME]
F0 hit: body jolts, knees buckle and sink, sword tip touches the ground, gaze goes unfocused, head dips slightly.
F1 kneel: both knees hit the ground, torso pitches forward, hair hangs down, sword still in her right hand with the tip propping on the ground.
F2 side fall: hips drop onto her right side, torso tilts sideways, right arm lets go, sword slips out of her hand.
F3 touchdown: shoulder and back hit the ground, bun loosens and spreads on the floor, sword lands beside her right hand.
F4 lying flat: lying on her back turned slightly to one side, legs slightly bent, left arm spread open, head tilted aside.
F5 settle: hair tips and jacket hem spread out on the ground, legs come to rest, blade lies flat.
F6 still: eyes closed, body and sword completely motionless, no jitter.
F7 hold: identical still pose to F6 (engine holds the last frame).

[HARD REQUIREMENTS]
- F0-F6 are 7 distinct key poses; F7 is an intentional hold frame matching F6 with zero outline drift.
- The fall is continuous: body height drops frame by frame, horizontal centroid shift <=30 px; ground line y=518, never sinking below or floating above it.
- Sword: still in her right hand in F0-F1, released in F2, resting on the ground beside her from F3 on; fully inside the canvas the whole time, never clipped, bent or glowing.
- Pose is collapse / lying down; no blood, gore or wound close-ups; at most 1-2 tiny dust specks (<=4 px, palette colors #616479 / #3B545D), optional.
- Closed eyes drawn with eyelid arcs and brow shape, never white or black blobs; hair, jacket, trousers and shoes keep the same 64-color palette every frame, no darkening or color shift from lying down.
- No text, icons, large shadow, soul or ghost effects.

[FACING CORRECTION - front view] Front view toward the viewer: the lunge moves in depth toward the bottom of the canvas (front foot lower, back foot higher), never a sideways split stance; the sword is in her RIGHT hand which appears on the LEFT side of the image, never mirror it to the right; face and chest squarely face the viewer, never turn into a 3/4 or profile view.
```

**④ English negative (copy whole block)**

```text
NEGATIVE: 3d render, smooth shading, airbrush, soft gradient, spherical highlight, depth of field, blurry, antialiasing, dithering noise, film grain, high-frequency noise, random speckles, photorealistic, vector art, cel-shaded anime, voxel blocky body, single white square eye, thick pure black outline, uniform outline, glow, bloom, overexposed, text, watermark, logo, mixed pixel scale, fake checkerboard transparency, upscaled low-res blur, baked large ellipse shadow, copied identical frames, two alternating poses for multiple frames, vertical bounce or size flicker between frames, mirror-flipped directions, recolored hair, changed outfit, changed face, sword in left hand, two-handed grip, multiple swords, sword leaving canvas, bent or glowing blade, colors outside the 64-color palette, blood, gore, extra corner badge or star watermark.
no floating or sinking into the ground, no bounce-back, no body or sword clipped by the canvas edge, no blood or gore or wounds, no grayed-out or darkened body after falling, no sword vanishing or flying off screen, no cartoon dizzy symbols on the face.
```

---

<a id="e-idle"></a>

## 5. E · idle 待機 — 待機（呼吸循環）

| 項 | 值 |
|---|---|
| 參考幀（機位 / 設計 / 畫法） | `design/reference/hero_ref_frames/hero_walk_E_f0.png` |
| 已過審同動作樣張（僅姿態節奏參考） | `design/reference/hero_se_actions/sheets/hero_idle_se_4096x576.png` |
| 輸出 | 8 幀；6 fps 循環 ≈1.33s；角色內容 y 60..518、基線 y=518、64 色鎖定 |
| 工具設定 | 輸出 8 幀 4096×576 橫表（或 8 張 512×576 逐幀）；循環動畫；參考圖重繪幅度低；一次只出 1 向 × 1 動作 |

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【输出硬约束 — 全部满足，缺一即退】
1. 真透明底 RGBA（alpha=0），不要把棋盘格画进图；若无法透明，改用纯洋红 #FF00FF 纯色底并在交付说明注明。
2. 锁定 64 色色板（见文末），成品像素级颜色必须是这 64 色的子集，禁止新增色；同一平涂区域颜色完全一致（同色相邻率 ≥55%），禁止像素噪声抖动。
3. 原生像素格 1:1 交付，禁止小图放大、重采样、抗锯齿。
4. 手绘像素画，非 3D 渲染：离散色阶块按形体走向铺色、分段关节、选择性深蓝灰轮廓（禁纯黑粗边）、左上 315° 冷主光 + 底部环境反光。
5. 眼睛 6 层：深色眼眶 / 暖白眼白 / 带深浅的虹膜 / 深色瞳孔 / 冷白高光点 / 下睑反光（闭眼帧用眼睑弧线与眉形表达，不画白块黑块）。
6. 画布 512×576 / 帧，脚底基线 y=518 固定（±2px），角色内容区 y 60..518；每帧主体宽/高差 ≤3%（idle）；质心漂移按动作区分：idle ≤4px、attack ≤20px、hurt 水平 ≤20px 且垂直 ≤60px（最大后仰到起身）、dead 水平 ≤30px。
7. 每帧都是不同关键姿态，禁止复制同一帧、禁止 2 姿态交替充数（F0 与 F2、F1 与 F3 不得同姿）。
8. 最多 1–2px 贴地阴影，禁止整块椭圆大阴影。
9. 与参考帧同一角色同一设计：靛紫色头发高发髻+金色发圈、齐刘海、琥珀棕眼、绿色运动夹克（白色立领内衬+白色拉链）、深靛蓝长裤、红橙白底运动鞋、右手银色直剑金色十字护手；禁止换色/换装/换脸/换手。
10. 8 向全原画，禁止镜像翻转；画面内禁任何文字、Logo、水印、角标、星标或背景元素。
11. 色板（64 色）：#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

任务：同一角色的 idle 待机动作像素精灵表，8 帧循环（6 fps，约 1.33 秒一圈）。仅做呼吸与微小惯性摆动，角色设计、配色、机位、像素密度与参考帧完全一致。

【方向】畫面右側的正側面（朝右，東向）
【画布】单帧 512×576 透明 PNG；横排 8 帧 → 4096×576；脚底基线 y=518（8 帧零漂移）；角色内容 y 60..518。
【分帧关键姿态】
F0 基准站姿：双脚与肩同宽站稳，肩放松，右手持剑斜垂于身侧、剑尖靠近地面但不穿地，左手自然下垂。
F1 吸气起：胸廓上提 1–2px，双肩微抬，握剑手腕上提、剑尖离地 2px，刘海与鬓发开始外摆。
F2 吸气峰：发髻顶部与发尾向外摆 1–2px，夹克下摆微鼓，剑身随呼吸轻斜 1°。
F3 呼气初：双肩下沉 1px，重心微向一侧移 1px，刘海回落。
F4 呼气末：胸廓回落，剑尖回摆 1px，衣摆贴回，发尾开始回摆。
F5 反向余摆：重心回正，发束反方向补摆 1px，夹克下摆回弹 1px。
F6 收束：姿态接近 F0，剑尖比 F0 高 1px，发梢尚未完全静止。
F7 循环收口：与 F0 无缝衔接，只保留发尾/衣摆 1px 余摆，不得与 F0 像素完全相同。

【硬性要求】
- 脚底 8 帧固定在 y=518；质心漂移 ≤4px；不得整体平移或上下弹跳。
- 8 帧必须是 8 个不同画面（像素哈希全不同），至少 4 个肉眼可辨的关键姿态（F0/F2/F4/F6 的胸廓、肩线、发束、剑尖位置有差异）。
- 动作幅度靠轮廓 1–2px 级位移与明暗色阶 1 档变化表达，禁止像素抖动噪点冒充呼吸。
- 剑始终在右手，不得换手、离手；剑尖与剑身全程完整在画面内。
- 不添加任何光晕、粒子、文字、符号或地面大阴影。

【方向校正·右側面】全程右側面朝畫面右：鼻尖、胸口、劍尖一律朝右；前衝沿畫面右方水平位移；只露一側眼睛，不要轉成 3/4 朝鏡頭；背側手臂被軀幹遮住屬正常。
```

**② 中文反向（整段複製）**

```text
禁止：3D 渲染、平滑打光、球体高光、空气笔、柔焦、抗锯齿、抖动噪点、高频噪声、随机散点、写实材质、向量图、赛璐璐动漫风、体素方块拼贴、白方块眼、纯黑粗描边、每个零件独立描边、模糊、光晕、过曝、文字、水印、Logo、混合像素尺寸、灰白棋盘格假透明、小图放大糊感、整块烘焙阴影、多帧复制粘贴、2 姿态交替冒充多帧、帧间上下弹跳/忽大忽小、镜像翻转代替原画、换发色/换服装/换脸、左手持剑/双手持剑/多把剑、剑身出画/断裂/弯曲/发光、色板外的新颜色、血迹/断肢、角标星标。
禁止整帧平移/上下浮动、禁止头发像大风乱飞、禁止剑尖插地或离手、禁止胸廓夸张起伏（呼吸幅度 ≤2px）、禁止把 8 帧做成 8 张一模一样的站姿。
```

### English

**③ English positive (copy whole block)**

```text
[OUTPUT HARD CONSTRAINTS — all required]
1. True transparent RGBA (alpha=0). Never paint a checkerboard; if transparency is impossible use solid magenta #FF00FF and note it.
2. Locked 64-color palette (listed at the end): every final pixel must be a subset of these 64 colors, no extra colors. Uniform flat fills (same-color adjacency >=55%), no dithering or pixel noise.
3. Native pixel grid 1:1, no upscaling, resampling or antialiasing.
4. Hand-drawn pixel art, NOT 3D render: discrete color bands following anatomy, segmented joints, selective dark blue-grey outline (no thick pure black), cold key light from upper-left 315 degrees with warm bounce at the bottom.
5. Six-layer eyes: dark socket, warm sclera, shaded iris, dark pupil, cool white highlight, lower-lid bounce light (closed-eye frames use eyelid arcs and brow shape, never white or black blobs).
6. Canvas 512x576 per frame, foot baseline fixed at y=518 (+-2px), character content within y 60..518; per-frame width/height variation <=3% (idle); centroid drift by action: idle <=4 px, attack <=20 px, hurt <=20 px horizontal and <=60 px vertical (max recoil to standing), dead <=30 px horizontal.
7. Every frame is a distinct key pose; no copied frames, no 2-pose alternation (F0 must differ from F2, F1 from F3).
8. At most a 1-2px contact shadow; no large elliptical ground shadow.
9. Same character as the reference frame: indigo-violet hair in a high bun with a gold hair tie, straight bangs, amber-brown eyes, green track jacket with white collar lining and white zipper, dark indigo trousers, red-orange sneakers with white soles, silver straight sword with gold crossguard held in her RIGHT hand; no recoloring, no costume change, no face change, no sword-hand swap.
10. All 8 directions hand-drawn originally; never mirror-flip. No text, logo, watermark, corner badge, star mark or background elements inside the frame.
11. Palette (64 colors): #0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

Task: idle animation sprite sheet of the SAME character, 8 frames looping (6 fps, about 1.33 s per loop). Only breathing and small inertia sway; character design, palette, camera and pixel density must match the reference frame exactly.

[FACING] right-side profile facing right (east)
[CANVAS] 512x576 transparent PNG per frame; 8 frames in a horizontal strip -> 4096x576; foot baseline fixed at y=518 (zero drift across all 8 frames); character content within y 60..518.
[KEY POSES PER FRAME]
F0 base stance: feet shoulder-width apart, relaxed shoulders, sword held in her right hand angled down beside her, tip near the ground but not crossing it, left arm hanging naturally.
F1 inhale: chest rises 1-2 px, shoulders lift slightly, sword wrist lifts so the tip is 2 px off the ground, bangs and side locks start to sway out.
F2 inhale peak: top bun and hair tips sway out 1-2 px, jacket hem puffs slightly, blade tilts 1 degree with the breath.
F3 exhale start: shoulders drop 1 px, weight shifts 1 px to one side, bangs fall back.
F4 exhale end: chest settles, sword tip swings back 1 px, jacket hem rests back, hair tips start returning.
F5 counter-sway: weight re-centers, hair strands overshoot 1 px the other way, jacket hem bounces 1 px.
F6 settle: pose close to F0, sword tip 1 px higher than F0, hair ends not fully still.
F7 loop closure: seamless lead-in to F0, only 1 px residual sway in hair tips and hem; must NOT be pixel-identical to F0.

[HARD REQUIREMENTS]
- Feet locked at y=518 for all 8 frames; centroid drift <=4 px; no whole-body translation or vertical bounce.
- All 8 frames must be different images (unique pixel hashes) with at least 4 clearly readable key poses (chest, shoulder line, hair strands and sword tip differ between F0/F2/F4/F6).
- Motion expressed through 1-2 px silhouette shifts and 1-step shading band changes; no pixel noise faking breath.
- The sword stays in her right hand the whole time, never swapped, never dropped; tip and blade fully inside the canvas.
- No glow, particles, text, symbols or large ground shadow.

[FACING CORRECTION - right profile] Right-side profile facing right the whole time: nose, chest and sword tip all point right; the lunge moves horizontally to the right; only one eye is visible, never turn toward a 3/4 view; the far arm being hidden behind the torso is expected.
```

**④ English negative (copy whole block)**

```text
NEGATIVE: 3d render, smooth shading, airbrush, soft gradient, spherical highlight, depth of field, blurry, antialiasing, dithering noise, film grain, high-frequency noise, random speckles, photorealistic, vector art, cel-shaded anime, voxel blocky body, single white square eye, thick pure black outline, uniform outline, glow, bloom, overexposed, text, watermark, logo, mixed pixel scale, fake checkerboard transparency, upscaled low-res blur, baked large ellipse shadow, copied identical frames, two alternating poses for multiple frames, vertical bounce or size flicker between frames, mirror-flipped directions, recolored hair, changed outfit, changed face, sword in left hand, two-handed grip, multiple swords, sword leaving canvas, bent or glowing blade, colors outside the 64-color palette, blood, gore, extra corner badge or star watermark.
no whole-frame translation or vertical floating, no hair flying like strong wind, no sword tip stabbing the ground or leaving the hand, no exaggerated chest heave (breathing amplitude <=2px), no 8 identical standing frames.
```

---

<a id="e-attack"></a>

## 6. E · attack 攻擊 — 攻擊（揮劍單次）

| 項 | 值 |
|---|---|
| 參考幀（機位 / 設計 / 畫法） | `design/reference/hero_ref_frames/hero_walk_E_f0.png` |
| 已過審同動作樣張（僅姿態節奏參考） | `design/reference/hero_se_actions/sheets/hero_attack_se_4096x576.png` |
| 輸出 | 8 幀；18 fps 單次 ≈0.44s，F4 命中；角色內容 y 60..518、基線 y=518、64 色鎖定 |
| 工具設定 | 輸出 8 幀 4096×576 橫表（或 8 張 512×576 逐幀）；非循環；參考圖重繪幅度低；一次只出 1 向 × 1 動作 |

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【输出硬约束 — 全部满足，缺一即退】
1. 真透明底 RGBA（alpha=0），不要把棋盘格画进图；若无法透明，改用纯洋红 #FF00FF 纯色底并在交付说明注明。
2. 锁定 64 色色板（见文末），成品像素级颜色必须是这 64 色的子集，禁止新增色；同一平涂区域颜色完全一致（同色相邻率 ≥55%），禁止像素噪声抖动。
3. 原生像素格 1:1 交付，禁止小图放大、重采样、抗锯齿。
4. 手绘像素画，非 3D 渲染：离散色阶块按形体走向铺色、分段关节、选择性深蓝灰轮廓（禁纯黑粗边）、左上 315° 冷主光 + 底部环境反光。
5. 眼睛 6 层：深色眼眶 / 暖白眼白 / 带深浅的虹膜 / 深色瞳孔 / 冷白高光点 / 下睑反光（闭眼帧用眼睑弧线与眉形表达，不画白块黑块）。
6. 画布 512×576 / 帧，脚底基线 y=518 固定（±2px），角色内容区 y 60..518；每帧主体宽/高差 ≤3%（idle）；质心漂移按动作区分：idle ≤4px、attack ≤20px、hurt 水平 ≤20px 且垂直 ≤60px（最大后仰到起身）、dead 水平 ≤30px。
7. 每帧都是不同关键姿态，禁止复制同一帧、禁止 2 姿态交替充数（F0 与 F2、F1 与 F3 不得同姿）。
8. 最多 1–2px 贴地阴影，禁止整块椭圆大阴影。
9. 与参考帧同一角色同一设计：靛紫色头发高发髻+金色发圈、齐刘海、琥珀棕眼、绿色运动夹克（白色立领内衬+白色拉链）、深靛蓝长裤、红橙白底运动鞋、右手银色直剑金色十字护手；禁止换色/换装/换脸/换手。
10. 8 向全原画，禁止镜像翻转；画面内禁任何文字、Logo、水印、角标、星标或背景元素。
11. 色板（64 色）：#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

任务：同一角色的 attack 挥剑攻击像素精灵表，8 帧单次（18 fps，约 0.44 秒，命中帧 F4，非循环）。角色设计、配色、机位、像素密度与参考帧完全一致；参考帧只提供人物设计与画法，姿态按下列分帧重画。

【方向】畫面右側的正側面（朝右，東向）
【画布】单帧 512×576 透明 PNG；横排 8 帧 → 4096×576；支撑脚脚底 y=518；角色内容 y 60..518，头顶与剑尖不得出画（左右留白 ≥12px）。
【分帧关键姿态】
F0 起手蓄力：右脚后撤半步，剑收至右肩后上方，躯干微右转，左臂前伸保持平衡，重心在后脚。
F1 蓄满：剑举至头顶后方最高点，上身略后倾，前脚脚跟微抬，发束向后蓄势。
F2 启动上步：前脚向前迈出踩实，髋部左旋带动躯干，剑开始自上向前划弧（约 45°），夹克下摆起动。
F3 挥至中段：剑身斜向前下方约 120°，躯干前倾，夹克下摆与发束向后甩，后腿蹬直。
F4 命中定格：剑身伸至身前最远处（前下约 45°），前膝弯曲、后腿蹬直，发束甩到最前，左臂后摆，重心压在前脚。
F5 余势：剑到达左前最低点，上身继续前压，夹克下摆回落。
F6 收势：重心回撤，剑沿弧线拉回右侧，发束回落，双腿收回。
F7 回站：回到与 idle F0 一致的站姿，剑归右侧下垂，可无缝衔接待机。

【硬性要求】
- 剑全程握在右手；不得换手、双手握持、多把剑或剑脱手；剑身不得出画、弯曲、断裂。
- 允许 F4 或 F5 带 1 帧极窄浅银剑弧（≤3px 宽，只用现有色板 #C9D9DC / #E5EBEE / #9FA9B5），禁止发光、光晕或大面积拖影。
- 支撑脚贴地 y=518；前冲靠髋部与躯干位移（水平质心偏移 ≤20px），F7 回到起始质心 ±3px。
- 8 帧为 8 个不同关键姿态（F7 与 idle F0 同姿，其余 7 个互不相同），禁止 2 姿态交替。
- 挥剑弧线连贯：F1–F4 相邻帧轮廓必须明显变化，剑尖轨迹是一条平滑连续的弧。
- 不添加任何文字、特效符号、地面大阴影、血迹。

【方向校正·右側面】全程右側面朝畫面右：鼻尖、胸口、劍尖一律朝右；前衝沿畫面右方水平位移；只露一側眼睛，不要轉成 3/4 朝鏡頭；背側手臂被軀幹遮住屬正常。
```

**② 中文反向（整段複製）**

```text
禁止：3D 渲染、平滑打光、球体高光、空气笔、柔焦、抗锯齿、抖动噪点、高频噪声、随机散点、写实材质、向量图、赛璐璐动漫风、体素方块拼贴、白方块眼、纯黑粗描边、每个零件独立描边、模糊、光晕、过曝、文字、水印、Logo、混合像素尺寸、灰白棋盘格假透明、小图放大糊感、整块烘焙阴影、多帧复制粘贴、2 姿态交替冒充多帧、帧间上下弹跳/忽大忽小、镜像翻转代替原画、换发色/换服装/换脸、左手持剑/双手持剑/多把剑、剑身出画/断裂/弯曲/发光、色板外的新颜色、血迹/断肢、角标星标。
禁止剑离开右手/换手/双手握持、禁止多余剑影或发光拖尾、禁止剑出画或剑尖触边被裁、禁止身体腾空飞起、禁止站姿不动只挥剑、禁止 8 帧只做 2 个姿势来回。
```

### English

**③ English positive (copy whole block)**

```text
[OUTPUT HARD CONSTRAINTS — all required]
1. True transparent RGBA (alpha=0). Never paint a checkerboard; if transparency is impossible use solid magenta #FF00FF and note it.
2. Locked 64-color palette (listed at the end): every final pixel must be a subset of these 64 colors, no extra colors. Uniform flat fills (same-color adjacency >=55%), no dithering or pixel noise.
3. Native pixel grid 1:1, no upscaling, resampling or antialiasing.
4. Hand-drawn pixel art, NOT 3D render: discrete color bands following anatomy, segmented joints, selective dark blue-grey outline (no thick pure black), cold key light from upper-left 315 degrees with warm bounce at the bottom.
5. Six-layer eyes: dark socket, warm sclera, shaded iris, dark pupil, cool white highlight, lower-lid bounce light (closed-eye frames use eyelid arcs and brow shape, never white or black blobs).
6. Canvas 512x576 per frame, foot baseline fixed at y=518 (+-2px), character content within y 60..518; per-frame width/height variation <=3% (idle); centroid drift by action: idle <=4 px, attack <=20 px, hurt <=20 px horizontal and <=60 px vertical (max recoil to standing), dead <=30 px horizontal.
7. Every frame is a distinct key pose; no copied frames, no 2-pose alternation (F0 must differ from F2, F1 from F3).
8. At most a 1-2px contact shadow; no large elliptical ground shadow.
9. Same character as the reference frame: indigo-violet hair in a high bun with a gold hair tie, straight bangs, amber-brown eyes, green track jacket with white collar lining and white zipper, dark indigo trousers, red-orange sneakers with white soles, silver straight sword with gold crossguard held in her RIGHT hand; no recoloring, no costume change, no face change, no sword-hand swap.
10. All 8 directions hand-drawn originally; never mirror-flip. No text, logo, watermark, corner badge, star mark or background elements inside the frame.
11. Palette (64 colors): #0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

Task: attack sword-swing sprite sheet of the SAME character, 8 frames one-shot (18 fps, about 0.44 s, impact frame F4, non-looping). Character design, palette, camera and pixel density must match the reference frame exactly; the reference only supplies identity and rendering style, redraw the poses as listed below.

[FACING] right-side profile facing right (east)
[CANVAS] 512x576 transparent PNG per frame; 8 frames in a horizontal strip -> 4096x576; supporting foot at baseline y=518; character content within y 60..518; head top and sword tip must stay inside the canvas (>=12 px margin left and right).
[KEY POSES PER FRAME]
F0 wind-up start: right foot steps half a pace back, sword drawn behind the right shoulder, torso turns slightly right, left arm reaches forward for balance, weight on the back foot.
F1 full wind-up: blade raised to the highest point behind the head, upper body leans back slightly, front heel lifts, hair gathers back.
F2 launch step: front foot steps forward and plants, hips rotate left driving the torso, blade starts sweeping forward-down in an arc (about 45 degrees), jacket hem starts trailing.
F3 mid-swing: blade points forward-down at about 120 degrees, torso leans forward, jacket hem and hair stream backward, back leg straightens.
F4 impact freeze: blade fully extended forward at the furthest reach (front-down about 45 degrees), front knee bent, back leg straight, hair thrown forward, left arm swings back, weight over the front foot.
F5 follow-through: blade reaches its lowest forward-left point, torso presses forward, jacket hem falls back.
F6 recovery: weight pulls back, blade draws back along the arc to the right side, hair drops, feet recover.
F7 return to stance: exact idle F0 standing pose, sword hanging at her right side, seamless lead into idle.

[HARD REQUIREMENTS]
- Sword stays in her right hand for the whole action; no hand swap, no two-handed grip, no multiple swords, no dropping; blade must not leave the canvas, bend or break.
- F4 or F5 may include one frame of a very thin pale silver arc trail (<=3 px wide, only existing palette colors #C9D9DC / #E5EBEE / #9FA9B5); no glow, bloom or large smear.
- Supporting foot stays on y=518; lunge comes from hips and torso (horizontal centroid shift <=20 px), F7 returns to the starting centroid within 3 px.
- 8 frames are 8 distinct key poses (F7 equals idle F0; the other 7 all differ); no 2-pose alternation.
- Swing arc must be continuous: silhouettes change clearly between F1-F4; the blade tip traces one smooth continuous arc.
- No text, effect symbols, large ground shadow or blood.

[FACING CORRECTION - right profile] Right-side profile facing right the whole time: nose, chest and sword tip all point right; the lunge moves horizontally to the right; only one eye is visible, never turn toward a 3/4 view; the far arm being hidden behind the torso is expected.
```

**④ English negative (copy whole block)**

```text
NEGATIVE: 3d render, smooth shading, airbrush, soft gradient, spherical highlight, depth of field, blurry, antialiasing, dithering noise, film grain, high-frequency noise, random speckles, photorealistic, vector art, cel-shaded anime, voxel blocky body, single white square eye, thick pure black outline, uniform outline, glow, bloom, overexposed, text, watermark, logo, mixed pixel scale, fake checkerboard transparency, upscaled low-res blur, baked large ellipse shadow, copied identical frames, two alternating poses for multiple frames, vertical bounce or size flicker between frames, mirror-flipped directions, recolored hair, changed outfit, changed face, sword in left hand, two-handed grip, multiple swords, sword leaving canvas, bent or glowing blade, colors outside the 64-color palette, blood, gore, extra corner badge or star watermark.
no sword in left hand, hand swap or two-handed grip, no extra sword copies or glowing trail, no blade clipped by the canvas edge, no jumping or flying body, no standing-still-with-waving-sword, no 2-pose alternation across 8 frames.
```

---

<a id="e-hurt"></a>

## 7. E · hurt 受擊 — 受擊（後仰→回正→起身）

| 項 | 值 |
|---|---|
| 參考幀（機位 / 設計 / 畫法） | `design/reference/hero_ref_frames/hero_walk_E_f0.png` |
| 已過審同動作樣張（僅姿態節奏參考） | `design/reference/hero_se_actions_8f/sheets/hero_hurt_se_4096x576.png` |
| 輸出 | 8 幀；12 fps 單次 ≈0.667s；角色內容 y 60..518、基線 y=518、64 色鎖定 |
| 工具設定 | 輸出 8 幀 4096×576 橫表（或 8 張 512×576 逐幀）；非循環，F7 與 idle F0 相同；參考圖重繪幅度低；一次只出 1 向 × 1 動作 |

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【输出硬约束 — 全部满足，缺一即退】
1. 真透明底 RGBA（alpha=0），不要把棋盘格画进图；若无法透明，改用纯洋红 #FF00FF 纯色底并在交付说明注明。
2. 锁定 64 色色板（见文末），成品像素级颜色必须是这 64 色的子集，禁止新增色；同一平涂区域颜色完全一致（同色相邻率 ≥55%），禁止像素噪声抖动。
3. 原生像素格 1:1 交付，禁止小图放大、重采样、抗锯齿。
4. 手绘像素画，非 3D 渲染：离散色阶块按形体走向铺色、分段关节、选择性深蓝灰轮廓（禁纯黑粗边）、左上 315° 冷主光 + 底部环境反光。
5. 眼睛 6 层：深色眼眶 / 暖白眼白 / 带深浅的虹膜 / 深色瞳孔 / 冷白高光点 / 下睑反光（闭眼帧用眼睑弧线与眉形表达，不画白块黑块）。
6. 画布 512×576 / 帧，脚底基线 y=518 固定（±2px），角色内容区 y 60..518；每帧主体宽/高差 ≤3%（idle）；质心漂移按动作区分：idle ≤4px、attack ≤20px、hurt 水平 ≤20px 且垂直 ≤60px（最大后仰到起身）、dead 水平 ≤30px。
7. 每帧都是不同关键姿态，禁止复制同一帧、禁止 2 姿态交替充数（F0 与 F2、F1 与 F3 不得同姿）。
8. 最多 1–2px 贴地阴影，禁止整块椭圆大阴影。
9. 与参考帧同一角色同一设计：靛紫色头发高发髻+金色发圈、齐刘海、琥珀棕眼、绿色运动夹克（白色立领内衬+白色拉链）、深靛蓝长裤、红橙白底运动鞋、右手银色直剑金色十字护手；禁止换色/换装/换脸/换手。
10. 8 向全原画，禁止镜像翻转；画面内禁任何文字、Logo、水印、角标、星标或背景元素。
11. 色板（64 色）：#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

任务：同一角色的 hurt 受击动作像素精灵表，8 帧单次（12 fps，约 0.667 秒，非循环；末帧 F7 与 idle F0 像素一致，可无缝回站姿）。角色设计、配色、机位、像素密度与参考帧完全一致；以 SE 已过审的 8 帧重画版为姿态基准，不是旧 4 帧补尾。

【方向】畫面右側的正側面（朝右，東向）
【画布】单帧 512×576 透明 PNG；横排 8 帧 → 4096×576；脚底基线 y=518；角色内容 y 60..518。
【分帧关键姿态】
F0 受击瞬间：上身向后折，头后仰，双眼紧闭，眉头皱起，剑臂下垂，左臂抬起护在胸前，后脚开始后撤。
F1 后仰加深：脊背后弓加剧，后脚向后迈出，发髻与刘海向前甩，夹克胸口压缩出褶皱，剑尖随手臂后摆。
F2 后仰峰：后弓接近最大，重心压在后脚，头发前甩至最前，左臂护胸抬高。
F3 最大后仰：脊背后弓达最大、上身向后折至极限，后脚踩实，双眼紧闭，剑身向后斜垂。
F4 回正起：上身开始收回直立，睁眼、眉头紧锁、琥珀眼目光坚定，右手重新握紧剑柄，发束开始回落。
F5 护胸站起：左臂仍护在胸前，后脚回收半步，重心回到双脚之间，剑尖下垂。
F6 接近归位：基本回到站姿，只留发尾与衣摆极小余摆。
F7 归位：与 idle F0 像素一致的站姿（实测两帧哈希相同），可无缝衔接待机。

【硬性要求】
- 8 帧必须为 8 个不同画面（像素哈希全不同；F7 允许与 idle F0 相同，但不得与本表其他帧相同），至少 5 个肉眼可辨的关键姿态（F0/F1/F3/F4/F5 的后仰角度、护胸手臂、发束位置、剑尖方向明显不同）；禁止 2 姿态交替，禁止复制帧。
- 受击是上半身与重心的反应，不得整帧平移；支撑脚 y=518 固定，后撤脚落点仍在 y=518；水平质心偏移 ≤20px、垂直质心变化 ≤60px（后仰到起身的高度差），F7 回到 idle F0 起始质心 ±2px。
- 剑不得离手、不得换手；剑尖不出画。
- 眼睛：F0–F3 紧闭（用眼睑线与眉压表达，不画白块黑块），F4–F7 睁开并按 6 层眼结构画（眼眶/眼白/虹膜/瞳孔/冷白高光/下睑反光）。
- 不加闪白、受击星标、红闪、数字、文字或地面大阴影（受击闪白由引擎叠加）。

【方向校正·右側面】全程右側面朝畫面右：鼻尖、胸口、劍尖一律朝右；前衝沿畫面右方水平位移；只露一側眼睛，不要轉成 3/4 朝鏡頭；背側手臂被軀幹遮住屬正常。
```

**② 中文反向（整段複製）**

```text
禁止：3D 渲染、平滑打光、球体高光、空气笔、柔焦、抗锯齿、抖动噪点、高频噪声、随机散点、写实材质、向量图、赛璐璐动漫风、体素方块拼贴、白方块眼、纯黑粗描边、每个零件独立描边、模糊、光晕、过曝、文字、水印、Logo、混合像素尺寸、灰白棋盘格假透明、小图放大糊感、整块烘焙阴影、多帧复制粘贴、2 姿态交替冒充多帧、帧间上下弹跳/忽大忽小、镜像翻转代替原画、换发色/换服装/换脸、左手持剑/双手持剑/多把剑、剑身出画/断裂/弯曲/发光、色板外的新颜色、血迹/断肢、角标星标。
禁止整帧后移或闪现、禁止剑脱手、禁止闭眼画成白块或黑块、禁止受击星标/红闪/数字、禁止人物缩小或消失、禁止在旧 4 帧后补 4 帧冒充重画、禁止 8 帧只做 2 个姿势来回。
```

### English

**③ English positive (copy whole block)**

```text
[OUTPUT HARD CONSTRAINTS — all required]
1. True transparent RGBA (alpha=0). Never paint a checkerboard; if transparency is impossible use solid magenta #FF00FF and note it.
2. Locked 64-color palette (listed at the end): every final pixel must be a subset of these 64 colors, no extra colors. Uniform flat fills (same-color adjacency >=55%), no dithering or pixel noise.
3. Native pixel grid 1:1, no upscaling, resampling or antialiasing.
4. Hand-drawn pixel art, NOT 3D render: discrete color bands following anatomy, segmented joints, selective dark blue-grey outline (no thick pure black), cold key light from upper-left 315 degrees with warm bounce at the bottom.
5. Six-layer eyes: dark socket, warm sclera, shaded iris, dark pupil, cool white highlight, lower-lid bounce light (closed-eye frames use eyelid arcs and brow shape, never white or black blobs).
6. Canvas 512x576 per frame, foot baseline fixed at y=518 (+-2px), character content within y 60..518; per-frame width/height variation <=3% (idle); centroid drift by action: idle <=4 px, attack <=20 px, hurt <=20 px horizontal and <=60 px vertical (max recoil to standing), dead <=30 px horizontal.
7. Every frame is a distinct key pose; no copied frames, no 2-pose alternation (F0 must differ from F2, F1 from F3).
8. At most a 1-2px contact shadow; no large elliptical ground shadow.
9. Same character as the reference frame: indigo-violet hair in a high bun with a gold hair tie, straight bangs, amber-brown eyes, green track jacket with white collar lining and white zipper, dark indigo trousers, red-orange sneakers with white soles, silver straight sword with gold crossguard held in her RIGHT hand; no recoloring, no costume change, no face change, no sword-hand swap.
10. All 8 directions hand-drawn originally; never mirror-flip. No text, logo, watermark, corner badge, star mark or background elements inside the frame.
11. Palette (64 colors): #0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

Task: hurt hit-reaction sprite sheet of the SAME character, 8 frames one-shot (12 fps, about 0.667 s, non-looping; final frame F7 is pixel-identical to idle F0 for a seamless return to stance). Character design, palette, camera and pixel density must match the reference frame exactly; follow the SE-approved 8-frame redraw as the pose basis, NOT the old 4-frame set with four frames appended.

[FACING] right-side profile facing right (east)
[CANVAS] 512x576 transparent PNG per frame; 8 frames in a horizontal strip -> 4096x576; foot baseline y=518; character content within y 60..518.
[KEY POSES PER FRAME]
F0 impact: upper body folds backward, head snaps back, eyes squeezed shut, brows knitted, sword arm drops, left arm rises to guard the chest, back foot begins to step back.
F1 recoil deepens: spine arches back further, back foot steps behind, bun and bangs whip forward, jacket chest compresses into folds, sword tip swings back with the arm.
F2 recoil peak: arch near maximum, weight over the back foot, hair thrown furthest forward, left arm guards higher across the chest.
F3 max recoil: spine fully arched and upper body folded to its limit, back foot plants, eyes shut tight, blade angled back and downward.
F4 recover start: torso pulls upright, eyes open with knitted brows and determined amber gaze, right hand re-grips the hilt, hair starts falling back.
F5 rise guarding: left arm still guards the chest, back foot recovers half a pace, weight recenters between both feet, sword tip hangs down.
F6 near settle: essentially back to standing pose, only minimal residual sway in hair tips and hem.
F7 settle: pixel-identical standing pose to idle F0 (verified identical hashes in the approved set), seamless lead into idle.

[HARD REQUIREMENTS]
- All 8 frames must be different images (unique pixel hashes; F7 may equal idle F0 but must not equal any other frame in this sheet), with at least 5 clearly readable key poses (recoil angle, guarding arm, hair position and sword-tip direction differ clearly across F0/F1/F3/F4/F5); no 2-pose alternation, no duplicated frames.
- Hit reaction is in the torso and weight shift, never a whole-frame translation; supporting foot fixed at y=518, the stepped-back foot still lands at y=518; horizontal centroid shift <=20 px, vertical centroid change <=60 px (height difference between max recoil and standing), F7 returns to idle F0 start within 2 px.
- Sword never leaves her hand, never swapped; sword tip stays inside the canvas.
- Eyes: F0-F3 shut (expressed with eyelid line and brow pressure, no white or black blobs); F4-F7 open with the six-layer eye structure (socket, sclera, iris, pupil, cool highlight, lower-lid bounce).
- No white flash, hit star, red flash, numbers, text or large ground shadow (engine adds the damage flash).

[FACING CORRECTION - right profile] Right-side profile facing right the whole time: nose, chest and sword tip all point right; the lunge moves horizontally to the right; only one eye is visible, never turn toward a 3/4 view; the far arm being hidden behind the torso is expected.
```

**④ English negative (copy whole block)**

```text
NEGATIVE: 3d render, smooth shading, airbrush, soft gradient, spherical highlight, depth of field, blurry, antialiasing, dithering noise, film grain, high-frequency noise, random speckles, photorealistic, vector art, cel-shaded anime, voxel blocky body, single white square eye, thick pure black outline, uniform outline, glow, bloom, overexposed, text, watermark, logo, mixed pixel scale, fake checkerboard transparency, upscaled low-res blur, baked large ellipse shadow, copied identical frames, two alternating poses for multiple frames, vertical bounce or size flicker between frames, mirror-flipped directions, recolored hair, changed outfit, changed face, sword in left hand, two-handed grip, multiple swords, sword leaving canvas, bent or glowing blade, colors outside the 64-color palette, blood, gore, extra corner badge or star watermark.
no whole-frame shift or teleport, no dropped sword, no closed eyes drawn as white or black blobs, no hit star or red flash or numbers, no shrinking or vanishing character, no appending four frames to the old four-frame set instead of redrawing, no 2-pose alternation across 8 frames.
```

---

<a id="e-dead"></a>

## 8. E · dead 倒地 — 倒地死亡（末幀保持）

| 項 | 值 |
|---|---|
| 參考幀（機位 / 設計 / 畫法） | `design/reference/hero_ref_frames/hero_walk_E_f0.png` |
| 已過審同動作樣張（僅姿態節奏參考） | `design/reference/hero_se_actions/sheets/hero_dead_se_4096x576.png` |
| 輸出 | 8 幀；10 fps 單次 ≈0.8s，F7 保持；角色內容 y 60..518、基線 y=518、64 色鎖定 |
| 工具設定 | 輸出 8 幀 4096×576 橫表（或 8 張 512×576 逐幀）；F6=F7 為允許的保持幀；參考圖重繪幅度低；一次只出 1 向 × 1 動作 |

### 中文（Chinese）

**① 中文正向（整段複製）**

```text
【输出硬约束 — 全部满足，缺一即退】
1. 真透明底 RGBA（alpha=0），不要把棋盘格画进图；若无法透明，改用纯洋红 #FF00FF 纯色底并在交付说明注明。
2. 锁定 64 色色板（见文末），成品像素级颜色必须是这 64 色的子集，禁止新增色；同一平涂区域颜色完全一致（同色相邻率 ≥55%），禁止像素噪声抖动。
3. 原生像素格 1:1 交付，禁止小图放大、重采样、抗锯齿。
4. 手绘像素画，非 3D 渲染：离散色阶块按形体走向铺色、分段关节、选择性深蓝灰轮廓（禁纯黑粗边）、左上 315° 冷主光 + 底部环境反光。
5. 眼睛 6 层：深色眼眶 / 暖白眼白 / 带深浅的虹膜 / 深色瞳孔 / 冷白高光点 / 下睑反光（闭眼帧用眼睑弧线与眉形表达，不画白块黑块）。
6. 画布 512×576 / 帧，脚底基线 y=518 固定（±2px），角色内容区 y 60..518；每帧主体宽/高差 ≤3%（idle）；质心漂移按动作区分：idle ≤4px、attack ≤20px、hurt 水平 ≤20px 且垂直 ≤60px（最大后仰到起身）、dead 水平 ≤30px。
7. 每帧都是不同关键姿态，禁止复制同一帧、禁止 2 姿态交替充数（F0 与 F2、F1 与 F3 不得同姿）。
8. 最多 1–2px 贴地阴影，禁止整块椭圆大阴影。
9. 与参考帧同一角色同一设计：靛紫色头发高发髻+金色发圈、齐刘海、琥珀棕眼、绿色运动夹克（白色立领内衬+白色拉链）、深靛蓝长裤、红橙白底运动鞋、右手银色直剑金色十字护手；禁止换色/换装/换脸/换手。
10. 8 向全原画，禁止镜像翻转；画面内禁任何文字、Logo、水印、角标、星标或背景元素。
11. 色板（64 色）：#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

任务：同一角色的 dead 倒地死亡像素精灵表，8 帧单次（10 fps，约 0.8 秒，非循环，末两帧保持静止）。角色设计、配色、机位、像素密度与参考帧完全一致；参考帧只提供人物设计与画法，姿态按下列分帧重画。

【方向】畫面右側的正側面（朝右，東向）
【画布】单帧 512×576 透明 PNG；横排 8 帧 → 4096×576；接地线 y=518（身体最终落在地面处）；角色与剑必须完整在画布内。
【分帧关键姿态】
F0 中招：身体一震，双膝发软下沉，剑尖触地，眼神失焦，头微低。
F1 跪倒：双膝着地，上身前倾，头发垂落，剑仍握在右手、剑尖撑地。
F2 侧倒：髋部向右侧落地，躯干随之侧倾，右臂松开，剑脱手离手。
F3 着地：肩背触地，发髻松开贴地，剑落在身侧地面、紧邻右手。
F4 躺平：仰面偏侧躺，双腿微屈，左臂摊开，头侧向一边。
F5 余势：发尾与夹克下摆落地铺开，双腿落定，剑身平放。
F6 静止：闭眼，身体与剑完全静止，无任何抖动。
F7 保持：与 F6 同姿的静止保持帧（引擎停在末帧）。

【硬性要求】
- F0–F6 为 7 个不同关键姿态；F7 是有意的静止保持帧，与 F6 同姿、轮廓零漂移。
- 倒地过程连贯：身体高度逐帧下降，水平质心偏移 ≤30px；接地线 y=518，不得穿地或浮空。
- 剑：F0–F1 仍在右手，F2 脱手，F3 起落在身侧地面，全程完整在画布内，不得出画、断裂、发光。
- 姿势为倒地/躺卧，不出现血迹、断肢、伤口特写；允许 ≤4px 的 1–2 粒尘土碎屑（用 #616479 / #3B545D 色板色），可不加。
- 闭眼用眼睑弧线与眉形表达，不得画成白块/黑块；头发、夹克、长裤、鞋的 64 色配色逐帧保持一致，不得因躺倒变暗或变色。
- 不加任何文字、图标、大阴影、灵魂/幽灵特效。

【方向校正·右側面】全程右側面朝畫面右：鼻尖、胸口、劍尖一律朝右；前衝沿畫面右方水平位移；只露一側眼睛，不要轉成 3/4 朝鏡頭；背側手臂被軀幹遮住屬正常。
```

**② 中文反向（整段複製）**

```text
禁止：3D 渲染、平滑打光、球体高光、空气笔、柔焦、抗锯齿、抖动噪点、高频噪声、随机散点、写实材质、向量图、赛璐璐动漫风、体素方块拼贴、白方块眼、纯黑粗描边、每个零件独立描边、模糊、光晕、过曝、文字、水印、Logo、混合像素尺寸、灰白棋盘格假透明、小图放大糊感、整块烘焙阴影、多帧复制粘贴、2 姿态交替冒充多帧、帧间上下弹跳/忽大忽小、镜像翻转代替原画、换发色/换服装/换脸、左手持剑/双手持剑/多把剑、剑身出画/断裂/弯曲/发光、色板外的新颜色、血迹/断肢、角标星标。
禁止悬浮或穿地、禁止弹起或回弹、禁止身体或剑出画被裁、禁止血迹/断肢/伤口、禁止躺倒后整体变灰变暗、禁止剑凭空消失或飞出画面、禁止表情变成夸张卡通晕眩符号。
```

### English

**③ English positive (copy whole block)**

```text
[OUTPUT HARD CONSTRAINTS — all required]
1. True transparent RGBA (alpha=0). Never paint a checkerboard; if transparency is impossible use solid magenta #FF00FF and note it.
2. Locked 64-color palette (listed at the end): every final pixel must be a subset of these 64 colors, no extra colors. Uniform flat fills (same-color adjacency >=55%), no dithering or pixel noise.
3. Native pixel grid 1:1, no upscaling, resampling or antialiasing.
4. Hand-drawn pixel art, NOT 3D render: discrete color bands following anatomy, segmented joints, selective dark blue-grey outline (no thick pure black), cold key light from upper-left 315 degrees with warm bounce at the bottom.
5. Six-layer eyes: dark socket, warm sclera, shaded iris, dark pupil, cool white highlight, lower-lid bounce light (closed-eye frames use eyelid arcs and brow shape, never white or black blobs).
6. Canvas 512x576 per frame, foot baseline fixed at y=518 (+-2px), character content within y 60..518; per-frame width/height variation <=3% (idle); centroid drift by action: idle <=4 px, attack <=20 px, hurt <=20 px horizontal and <=60 px vertical (max recoil to standing), dead <=30 px horizontal.
7. Every frame is a distinct key pose; no copied frames, no 2-pose alternation (F0 must differ from F2, F1 from F3).
8. At most a 1-2px contact shadow; no large elliptical ground shadow.
9. Same character as the reference frame: indigo-violet hair in a high bun with a gold hair tie, straight bangs, amber-brown eyes, green track jacket with white collar lining and white zipper, dark indigo trousers, red-orange sneakers with white soles, silver straight sword with gold crossguard held in her RIGHT hand; no recoloring, no costume change, no face change, no sword-hand swap.
10. All 8 directions hand-drawn originally; never mirror-flip. No text, logo, watermark, corner badge, star mark or background elements inside the frame.
11. Palette (64 colors): #0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2

Task: dead collapse sprite sheet of the SAME character, 8 frames one-shot (10 fps, about 0.8 s, non-looping, last two frames hold still). Character design, palette, camera and pixel density must match the reference frame exactly; the reference only supplies identity and rendering style, redraw the poses as listed below.

[FACING] right-side profile facing right (east)
[CANVAS] 512x576 transparent PNG per frame; 8 frames in a horizontal strip -> 4096x576; ground contact line y=518; character and sword fully inside the canvas.
[KEY POSES PER FRAME]
F0 hit: body jolts, knees buckle and sink, sword tip touches the ground, gaze goes unfocused, head dips slightly.
F1 kneel: both knees hit the ground, torso pitches forward, hair hangs down, sword still in her right hand with the tip propping on the ground.
F2 side fall: hips drop onto her right side, torso tilts sideways, right arm lets go, sword slips out of her hand.
F3 touchdown: shoulder and back hit the ground, bun loosens and spreads on the floor, sword lands beside her right hand.
F4 lying flat: lying on her back turned slightly to one side, legs slightly bent, left arm spread open, head tilted aside.
F5 settle: hair tips and jacket hem spread out on the ground, legs come to rest, blade lies flat.
F6 still: eyes closed, body and sword completely motionless, no jitter.
F7 hold: identical still pose to F6 (engine holds the last frame).

[HARD REQUIREMENTS]
- F0-F6 are 7 distinct key poses; F7 is an intentional hold frame matching F6 with zero outline drift.
- The fall is continuous: body height drops frame by frame, horizontal centroid shift <=30 px; ground line y=518, never sinking below or floating above it.
- Sword: still in her right hand in F0-F1, released in F2, resting on the ground beside her from F3 on; fully inside the canvas the whole time, never clipped, bent or glowing.
- Pose is collapse / lying down; no blood, gore or wound close-ups; at most 1-2 tiny dust specks (<=4 px, palette colors #616479 / #3B545D), optional.
- Closed eyes drawn with eyelid arcs and brow shape, never white or black blobs; hair, jacket, trousers and shoes keep the same 64-color palette every frame, no darkening or color shift from lying down.
- No text, icons, large shadow, soul or ghost effects.

[FACING CORRECTION - right profile] Right-side profile facing right the whole time: nose, chest and sword tip all point right; the lunge moves horizontally to the right; only one eye is visible, never turn toward a 3/4 view; the far arm being hidden behind the torso is expected.
```

**④ English negative (copy whole block)**

```text
NEGATIVE: 3d render, smooth shading, airbrush, soft gradient, spherical highlight, depth of field, blurry, antialiasing, dithering noise, film grain, high-frequency noise, random speckles, photorealistic, vector art, cel-shaded anime, voxel blocky body, single white square eye, thick pure black outline, uniform outline, glow, bloom, overexposed, text, watermark, logo, mixed pixel scale, fake checkerboard transparency, upscaled low-res blur, baked large ellipse shadow, copied identical frames, two alternating poses for multiple frames, vertical bounce or size flicker between frames, mirror-flipped directions, recolored hair, changed outfit, changed face, sword in left hand, two-handed grip, multiple swords, sword leaving canvas, bent or glowing blade, colors outside the 64-color palette, blood, gore, extra corner badge or star watermark.
no floating or sinking into the ground, no bounce-back, no body or sword clipped by the canvas edge, no blood or gore or wounds, no grayed-out or darkened body after falling, no sword vanishing or flying off screen, no cartoon dizzy symbols on the face.
```

---

銀橙AI出品，官網 https://yinchengai.cn/，反饋郵箱：yincheng@yinchengai.cn，微信公眾號：銀橙AI。
