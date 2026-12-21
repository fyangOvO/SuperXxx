# wolf move 纯提示词完整卡（下一项素材 · 复制即用）

- 编号：规格卡 #WOLF-002（wolf idle 之后下一个待出素材）
- 位置：`art-gen-spec-v2-hires.md` 生成顺序第 3 步「wolf 的 idle + move 两态」→ idle 之后即 **move**。
- 依据：`art-gen-spec-v2-hires.md` §3 敌人决策（D7）/ §6.2 门槛、`art-style-handpainted-spec.md`（手绘上位规范）、`art-prompt-guardrails.md`（通用护栏）、`art-gen-defect-ledger.md`（D-01~D-13）。
- 用法：中文工具贴「中文部分」，英文工具贴「英文部分」；两套均含 硬约束 + 正向 + 反向 + 交付。

---

## 一、任务说明（给生成方看，可保留）

生成**森林狼（wolf）的 move（奔跑/移动）4 帧循环精灵**。这是「wolf 样片两态」的第二态，排在上一个 `wolf idle` 之后；它是敌人整套素材能否放量的同一道关。

- 同一物种、同一套设计：森林狼，四足低伏前倾剪影，深蓝灰/冷青/苔藓绿为主色，旧金与水晶冰蓝仅作局部焦点；颈鬃、背脊亮带、腹部白毛、尾根粗尾尖细，与 idle 保持同一造型与配色。
- 视角：侧向等角 3/4（能同时看到一侧身与少许正面），不是纯正侧视俯视；游戏内由引擎水平翻转处理左右朝向，**本图只出一向**。
- 4 帧必须是**可读的奔跑步态循环**（对角肢成对交替），不能是 4 张 idle 微动，不能整图平移。

---

## 二、本项专属踩坑（禁止重现，硬性）

### 2.0 v1（Nano Banana 直出）实测新增踩坑（D-14~D-16，本次加严）

```text
【v1 实测不合格项，本次绝对禁止（已在反向词与自查表写死）】
- D-14 工具角标/星形水印被烘焙进画面右下角（48×48 灰白四角星）→ 画面里除狼与 1–2px 接触阴影外不得有任何东西；交付前不得带角标（不是裁切了事，生成时就不能出现）。
- D-15 帧位漂移：质心纵向漂 24px、底边漂 20px、主体宽差 38px → 4 帧必须同一 512 坐标系居中，脚底落同一 y 基线（漂移 ≤2px），质心漂移 ≤8px，宽高差 ≤3%。
- D-16 只有 2 个关键姿态交替（F0≈F2、F1≈F3）→ 4 帧必须是 4 个不同关键姿态：第 1 帧左前伸、第 2 帧收腿腾空、第 3 帧右前伸（新画，非镜像）、第 4 帧再收腿腾空，四帧轮廓两两不同（IoU 不得 >0.72）。
```

### 2.1 全素材历史坑（必避，详见 `art-gen-defect-ledger.md`）

```text
【必须避免（已实测踩过，逐条）】
1. 禁止把灰白棋盘格画进图里当"透明背景"——必须真正的 RGBA 透明底（alpha=0）。
   工具无法透明时用纯 #FF00FF 或纯黑底并注明，我方抠图。
2. 禁止像素级噪声/抖动：同一平涂区颜色必须完全一致；色数 40–72，同色相邻率 ≥55%。
3. 原生 1:1 像素格交付；禁止 ~60px 小图放大/重采样冒充高精度。
4. 禁止 4 帧复制粘贴同一姿态：每帧姿态差异肉眼可辨，但画布与脚底基线固定、不整体位移。
5. 眼睛 6 层：深色眼眶 / 暖白眼白 / 带深浅的虹膜 / 深色瞳孔 / 冷白高光点 / 下睑反光；禁白方块或单色点。
6. 禁烘焙整块椭圆大阴影：最多 1–2px 贴地接触阴影，光影用色阶表达。
7. 视角为侧向等角 3/4，不是纯正侧视。
```

### 2.2 move 态专属新增禁止项

```text
【move 态专属禁止】
8. 禁 4 帧同姿或只做呼吸起伏——必须能读出奔跑步态（四肢交替、身体起伏、尾/鬃随动）。
9. 禁四腿同相位（同时离地或同时触地）、禁多于或少于 4 条腿、禁关节反折。
10. 禁把整只狼水平平移/旋转充当动画（帧间差异必须集中在四肢/尾/鬃）。
11. 禁镜像翻转生成"另一侧步态"（会把受光、毛流、配色镜像弄错），必须重新画左右肢互换的姿态。
12. 禁帧间脚底基线漂移 / 整体上下弹跳超过 2px；爪触地处必须落回基线 y=660。
13. 禁帧间比例/头身大小跳变、尾或鬃穿模、轮廓互相粘连变一团。
```

---

## 三、输出硬约束（中文，贴在正向词前）

```text
【输出硬约束 — 全部满足，缺一即退】
1. 背景：真正的透明底 RGBA（alpha=0），不要把棋盘格画进图。
2. 有限色板：成品像素级色数 40–72；同一平涂区颜色完全一致（同色相邻率 ≥55%），禁止像素噪声抖动。
3. 原生 1:1 像素格交付（1px=1px）；禁止小图放大、重采样、抗锯齿。
4. 画法：手绘像素，不是 3D 渲染。离散色阶块按形体走向铺色、分段关节、选择性深蓝灰轮廓（禁纯黑粗边）、左上 315° 冷主光 + 底部环境反光。
5. 眼睛必须 6 层：深色眼眶 / 暖白眼白 / 带深浅的虹膜 / 深色瞳孔 / 冷白高光点 / 下睑反光。
6. 多帧：每帧姿态差异肉眼可辨；每帧画布 768×768 对齐、脚底基线固定 y=660（漂移 ≤2px）、质心漂移 ≤8px、帧间主体宽/高差 ≤3%；不得翻转复制；4 帧必须是 4 个不同关键姿态（F0 与 F2 不得近似同姿、F1 与 F3 不得近似同姿）。
7. 投影：最多 1–2px 贴地阴影，禁止烘焙整块椭圆大阴影。
8. 视角：侧向等角 3/4，非纯正侧视/正视/俯视。
9. 画面内禁一切非素材元素：工具水印、角标、四角星标、文字、Logo 一律不得出现（不是后期裁，是生成时就不出现）。
```

## 四、输出硬约束（英文，贴英文正向词前）

```text
[OUTPUT HARD CONSTRAINTS — all required, any miss = reject]
1. Background: true transparent RGBA (alpha=0); never paint a checkerboard into the image.
2. Limited palette: 40-72 colors; identical flat fills exactly uniform (same-color adjacency >=55%); no pixel noise or dithering.
3. Native 1:1 pixel grid (1px=1px); never upscale, resample or anti-alias a small sprite.
4. Technique: hand-drawn pixel art, NOT a 3D render. Discrete color bands following anatomy, segmented joints, selective dark blue-grey outline (no thick pure black), cold key light from upper-left 315 degrees with warm ambient bounce below.
5. Eyes: six layers — dark socket, warm sclera, shaded iris, dark pupil, cool white highlight dot, lower-lid bounce light.
6. Multi-frame: each frame visibly distinct in pose; aligned 768x768 canvas, fixed foot baseline y=660 (drift <=2px), centroid drift <=8px, subject width/height variation <=3%; never mirror-flip frames; 4 frames = 4 distinct key poses (F0 must not approximate F2, F1 must not approximate F3).
7. Shadow: 1-2px contact shadow only; no baked large elliptical ground shadow.
8. Viewpoint: side isometric 3/4, not a flat pure side, front or top view.
9. No non-asset elements anywhere: no tool watermark, corner badge, 4-point star mark, text or logo (prevent at generation, not crop afterwards).
```

---

## 五、正向提示词（中文，整段贴）

```text
高精度手绘像素画，非 3D 渲染。用离散色阶块塑造体积，按形体走向铺色，禁止平滑渐层。
毛发分束，每束 3 阶明暗、3–8 像素有方向的笔触簇，方向顺毛流，禁止随机噪点。
眼睛 6 层：深色眼眶、暖白眼白、带深浅的虹膜、深色瞳孔、冷白高光点、下睑反光。
选择性深蓝灰(#17212B)外轮廓，受光侧细、背光侧粗，禁纯黑粗边。
左上角 315 度冷色主光，底部暖色环境反光。深蓝灰、冷青、苔藓绿为主色，旧金与水晶冰蓝仅作局部焦点。
清晰阶梯边缘，像素簇尺寸一致，透明背景，每帧 768×768 画布对齐，脚底基线固定在 y=660。

主体：森林狼（wolf），四足低伏前倾剪影，侧向等角 3/4 视角，move 奔跑循环 4 帧。
逐部位要求（与 idle 同一套设计，不得改款）：
- 头骨：额/颊/吻/下颚四区转折，吻部上宽下窄；头在帧间保持稳定，不上下乱甩。
- 眼：上述 6 层，奔跑中不眯成一条线、不消失。
- 耳：外耳 3 阶 + 内耳 2 阶 + 耳根绒毛簇，奔跑时略向后贴。
- 颈/肩：颈鬃分束顺向下并因奔跑略后扬，肩胛有明确转折色阶。
- 吻/鼻：鼻镜 2 阶 + 冷高光点，嘴裂一条深线，奔跑时微张露 2 阶牙齿（珐琅白/阴影）。
- 身/背：背脊亮带、侧腹中间调、腹线暗带三阶顺体长走，奔跑时随起伏拉伸但不断开。
- 四肢：肩→上臂→肘→前臂→腕→爪分段，每关节 1 个过渡色阶；爪抓地/离地各有明确形变。
- 尾：尾根粗尾尖细，毛束 3 阶顺尾势，奔跑中上下反向摆动做平衡。
- 腹部白毛：分束、有暖反光，不糊成一片纯白椭圆。
- 脚底接触阴影：1–2px，贴地固定 y=660，不随帧飘。

4 帧步态要求（对角肢成对，左右必须重新画，禁翻转复制）：
- 帧 0：左前爪前伸触地、右后爪蹬地，身体压低，头略前探。
- 帧 1：四肢向腹下收拢，身体略抬起（前半腾空感），尾上扬。
- 帧 2：右前爪前伸触地、左后爪蹬地，身体压低，尾回落（左右肢互换是新画的，不是镜像）。
- 帧 3：四肢再收，身体略抬，尾下压、鬃毛后扬；动作顺接回帧 0，形成无缝循环。

四帧交付附加：4 帧各自画布 768×768 对齐，脚爪触地处落在同一基线 y=660；画面内不出现任何水印/角标/星标/文字；四帧轮廓两两不同，不得只画两个姿态来回交替。
```

## 六、正向提示词（英文，整段贴）

```text
high-detail hand-drawn pixel art, NOT a 3D render. Volume built from discrete color
bands following anatomy, no smooth gradient. Fur in separate strands, 3 shades per
strand, directional brush clusters of 3-8 pixels following the fur direction, no
random noise. Six-layer eyes: dark socket, warm sclera, shaded iris, dark pupil, cool
white highlight, lower-lid bounce. Selective dark blue-grey (#17212B) outline, thinner
on lit side, thicker on shadow side, no thick pure black outline. Cold key light from
upper-left 315 degrees, warm ambient bounce below. Dark blue-grey, cool cyan, moss
green as base colors, old gold and crystal ice-blue only as focal accents. Crisp
stepped edges, consistent pixel cluster size, transparent background, aligned 768x768
canvas, foot baseline fixed at y=660.

Subject: forest wolf, low crouched quadruped silhouette, side isometric 3/4 view,
move (run) loop, 4 frames. Same design as the idle wolf, do not redesign.
Per-part detail: skull with forehead/cheek/muzzle/jaw transitions, muzzle wider at top,
narrower at bottom, head stable across frames; six-layer eyes stay open while running;
ears 3-tone outer + 2-tone inner + ear-root fur tufts, slightly swept back; neck/shoulder
mane strands flowing down and swept back by motion, visible shoulder-blade color band;
muzzle 2-tone nose + cool highlight, one deep mouth line, mouth slightly open showing
2-tone teeth; body with back highlight band, flank mid-tone, belly shadow band following
body length; limbs segmented shoulder-upper arm-elbow-forearm-wrist-paw, one transition
shade per joint, clear claw-on-ground vs lifted shapes; tail thick at root, thin at tip,
3-tone fur, swings up and down counter to the stride; belly fur in strands with warm
bounce; 1-2px contact shadow fixed at y=660.

4-frame gait (diagonal pairs alternating; redraw left/right legs, never mirror-flip):
- Frame 0: left forepaw reaching forward planted, right hind leg pushing off, body low, head slightly forward.
- Frame 1: legs gathered under the belly, body slightly raised, tail lifted.
- Frame 2: right forepaw reaching forward planted, left hind leg pushing off, body low, tail dropping (left/right swapped, freshly drawn not mirrored).
- Frame 3: legs gathered again, body slightly raised, tail down, mane trailing; loops seamlessly back into frame 0.

Delivery notes: all 4 frames aligned on the same 768x768 canvas, planted paws hit y=660;
no watermark, corner badge, star mark or text anywhere; all four silhouettes pairwise
distinct, never two alternating poses.
```

---

## 七、反向提示词（中文，必须整段贴）

> 与 `art-prompt-guardrails.md` §2 中文反向词一致，并含敌人 / 动画类附加禁止与 move 专属项。

```text
禁止：3D 渲染、平滑打光、smooth shading、球体高光、空气笔、柔焦、抗锯齿、
抖动噪点、高频噪声、随机散点、照片质感、写实材质、向量图、赛璐璐动漫风、
体素方块拼贴、等粗圆柱四肢、白方块眼睛、纯黑粗描边、每个零件独立描边、
模糊、光晕、过曝、文字、水印、Logo、混合像素尺寸、
灰白棋盘格画进图里（假透明）、小图放大的糊感、整块烘焙椭圆阴影、
4 帧复制粘贴同一姿态、帧间整体位移、镜像翻转代替原画、纯正侧视、
圆筒四肢、楔形头锥、大块平涂冒充体积、
四腿同相位（同时离地或同时触地）、腿数错（多于或少于 4 条）、关节反折、
整个狼水平平移或旋转充当动画、脚底基线漂移超过 2px、帧间比例/头身大小跳变、
尾或鬃穿模、四帧轮廓粘连成一团、帧间色板漂移或亮度跳变、
两姿态交替充当四帧、F0 与 F2 近似同姿、F1 与 F3 近似同姿、右下角星形角标、工具水印。
```

## 八、反向提示词（英文，必须整段贴）

> 与 `art-prompt-guardrails.md` §2 英文反向词一致，并含敌人 / 动画类附加禁止与 move 专属项。

```text
NEGATIVE: 3d render, smooth shading, airbrush, soft gradient, spherical highlight,
depth of field, blurry, antialiasing, dithering noise, film grain, high-frequency
noise, random speckles, photorealistic, vector art, cel-shaded anime, voxel blocky
body, cylinder limbs, single white square eye, thick pure black outline, uniform
outline, glow, bloom, overexposed, text, watermark, logo, mixed pixel scale,
fake checkerboard transparency baked into image, upscaled low-res blur,
baked large ellipse shadow, copied identical frames, global frame-to-frame drift,
mirror-flipped directions, pure flat side view, wedge head cone, flat blob posing as volume,
all four legs in phase (all airborne or all planted), wrong leg count, reversed joints,
whole wolf sliding or rotating as animation, foot baseline drift over 2px,
frame-to-frame scale or head-size jump, tail or mane clipping, fused silhouette across frames,
palette shift or brightness flicker between frames, two alternating poses posing as four frames,
F0 approximating F2, F1 approximating F3, corner star badge, tool watermark.
```

---

## 九、交付要求（贴）

```text
两阶段交付，AI 直出不算成品：
1. 阶段 A 起稿：用上述提示词生成 4 帧，确认造型、配色、剪影、侧向等角 3/4 视角正确，且 4 帧能读出奔跑步态。
2. 阶段 B 像素化后处理（必须做）：
   - 减色到每材质 3–5 档；
   - 把平滑渐层手修成离散色阶断层；
   - 重画有方向的笔触簇，删掉所有随机噪点；
   - 重描选择性深蓝灰轮廓；
   - 补全眼睛 6 层；
   - 把 4 帧脚底基线统一对齐 y=660；
   - nearest 放大 4 倍自查：看到「色阶簇」= 过，看到「平滑/噪点」= 回步骤 1。

交付物（缺一不可）：
- wolf_move_0.png ~ wolf_move_3.png（4 帧，每帧 768×768，真 RGBA 透明底 alpha=0，脚底基线 y=660 对齐，原生 1:1 像素格）
- manifest.json：
  {
    "name": "wolf",
    "state": "move",
    "frame_w": 768, "frame_h": 768,
    "frames": 4, "cols": 4, "rows": 1,
    "fps": 8, "loop": true,
    "foot_baseline": 660,
    "world_size": 200
  }
- 反向词（中英）与本次所用正向词
- 工具名（生成 + 后处理分别注明）
- 自述：4 帧各自的四肢位置/身体起伏/尾位，分别怎么画；用了哪些色阶
- 自查表：alpha 是否真透明、色数、同色相邻率、4 帧脚底基线实测 y、相邻帧差异集中在哪些部位、
  画面内有无水印/角标/星标、四帧轮廓两两是否不同（不得两姿态交替）

量化门槛（我方复测，任一超限整批退）：
- 色数 40–72；相邻色差 4.0–8.0；剧变>30 相邻对占比 ≤12%；同色相邻率 ≥55%；
- 孤立像素率 ≤5%；单色平涂块 ≤24×24px；主体非透明像素占比 ≥45%；
- 真透明：背景区 alpha<32 像素占比 >0，且不含灰白棋盘格像素；
- 原生格：交付画布像素格为 1px（不得是大图里有 5px 色块）；
- 脚底基线：4 帧触地脚爪都落在 y=660，帧间漂移 ≤2px；帧间质心漂移 ≤8px、主体宽/高差 ≤3%；
- 无水印：画面内无工具角标/星标/文字（四角像素不得含 (207,207,207) 之类角标）；
- 4 个关键姿态：轮廓 IoU 两两 ≤0.72，F0 与 F2、F1 与 F3 不得近似同姿；
- 4 帧差异：相邻帧主体像素变化 ≥8%，且差异集中在四肢/尾/鬃，而非整体位移（质心水平漂移 ≤8px）。
- 必须用原始像素态交付，不要先放大再交（4x NEAREST 会洗白数值）。
```

---

## 十、验收顺序（我方执行）

1. 跑量化门槛（L1）：色数/色差/同色率/孤立率/基线 y/相邻帧差异分布，脚本复测。
2. 技法逐条对照（L2，放大 4 倍人工看）：手绘 7 技法 + 本项 4 帧步态逐帧核对。
3. 通过后交你肉眼比对参考图（L3）。
4. 三关全过 → wolf 两态样片成立，才按顺序继续：其余 8 种敌人 → 水晶四态 → 合成缩放对照图 → 全量放量。
5. 任一关不过 → 整批退，附失败项截图与具体条号。

---

银橙AI出品，官网 https://yinchengai.cn/，反馈邮箱：yincheng@yinchengai.cn，微信公众号：银橙AI。
