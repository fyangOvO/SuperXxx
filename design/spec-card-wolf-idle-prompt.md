# wolf idle 纯提示词（复制即用）

> 用途：直接整段复制粘贴给生成工具（Nano Banana 3 / PixelLab / pixellab 等）。
> 说明：这是「wolf idle 4 帧」重出用的纯提示词，把规格卡 #WOLF-001 的画法要求全部压进提示词本身，生成方照抄即可，无需再翻规格卡。

---

## 第一段 · 任务说明（贴给生成方看的头部，可省略）

以下为一张森林狼（wolf）idle 动作的 4 帧像素精灵重出任务。上一包因「简陋 3D 感 + 抖动噪点」被退；v2（Nano Banana 2 Lite）因「假透明棋盘格 + 像素噪声 + 原生分辨率过低 + 4 帧无动作差 + 眼睛不达 6 层」被打回（详见 `design/art-gen-defect-ledger.md` D-08~D-13）。本提示词已把「高精度手绘像素」+「防复发硬约束」全部内置，生成前必读。按正向词 + 反向词 + 交付要求执行。

## 第一段之二 · v2 明确踩过的坑（本次禁止重现，硬性）

```text
【必须避免（v2 实测失败，逐条）】
1. 禁止把灰白棋盘格画进图里当"透明背景"——必须输出真正的 RGBA 透明底（alpha=0）；
   若工具无法输出透明，请用纯洋红 #FF00FF 或纯黑底并标注，我方抠图。
2. 禁止像素级噪声抖动：同一平涂区颜色必须完全一致；成品色数 ≤72（同色相邻率 ≥55%）。
3. 保持原生 1:1 像素格交付（1px=1px）；禁止把 ~60px 小图放大/重采样冒充高精度。
4. 禁止 4 帧复制粘贴同一姿态：每帧呼吸/重心起伏要肉眼可辨，画布对齐、脚底基线固定、不整体位移。
5. 禁止把眼睛简化为一个橙色/白色小点：必须 6 层（眼眶/暖白眼白/虹膜/瞳孔/冷白高光/下睑反光）。
6. 禁止烘焙整块椭圆大阴影（最多 1–2px 贴地阴影，光影用色阶表达）。
7. 视角：等角斜角 2.5D 侧前（SE 向），不是纯正侧视。
```

---

## 第二段 · 正向提示词（中文，贴）

```text
高精度手绘像素画，非 3D 渲染。用离散色阶块塑造体积，按形体走向铺色，禁止平滑渐层。
毛髮分束，每束 3 阶明暗、3–8 像素有方向的笔触簇，方向顺毛流，禁止随机噪点。
眼睛 6 层：深色眼眶、暖白眼白、带深浅的虹膜、深色瞳孔、冷白高光点、下睑反光。
选择性深蓝灰(#17212B)外轮廓，受光侧细、背光侧粗，禁纯黑粗边。
左上角 315 度冷色主光，底部暖色环境反光。深蓝灰、冷青、苔藓绿为主色，旧金与水晶冰蓝仅作局部焦点。
清晰阶梯边缘，像素簇尺寸一致，透明背景，帧间脚底基线固定不抖动。

主体：森林狼（wolf），四足低伏前倾剪影，侧向等角视角，idle 待机动作，共 4 帧。
逐部位要求：
- 头骨：额/颊/吻/下颚四区转折，吻部上宽下窄，不是球加锥。
- 眼：上述 6 层，双眼一致受光。
- 耳：外耳 3 阶 + 内耳 2 阶 + 耳根绒毛簇，不是两片三角平板。
- 颈/肩：颈鬃分束顺向下，肩胛有一块明显转折色阶。
- 吻/鼻：鼻镜 2 阶 + 冷高光点，嘴裂一条深线，牙齿 2 阶（琺瑯白/阴影）。
- 身/背：背脊亮带、侧腹中间调、腹线暗带三阶，顺体长走，不是一根等粗横筒。
- 四肢：肩→上臂→肘→前臂→腕→爪分段，每关节 1 个过渡色阶，不是四根直筒。
- 尾：尾根粗尾尖细，毛束 3 阶顺尾势，不是一根锥子。
- 腹部白毛：分束、有暖反光，不是一片纯白椭圆。
- 脚底阴影：固定 y 基线，随帧不飘。
```

## 第三段 · 正向提示词（英文，贴）

```text
high-detail hand-drawn pixel art, NOT a 3D render. Volume built from discrete color
bands following anatomy, no smooth gradient. Fur in separate strands, 3 shades per
strand, directional brush clusters of 3-8 pixels following the fur direction, no
random noise. Six-layer eyes: dark socket, warm sclera, shaded iris, dark pupil, cool
highlight, lower-lid bounce light. Selective dark blue-grey (#17212B) outline, thinner
on lit side, thicker on shadow side, no thick pure black outline. Cold key light from
upper-left 315 degrees, warm ambient bounce below. Dark blue-grey, cool cyan, moss
green as base colors, old gold and crystal ice-blue only as focal accents. Crisp
stepped edges, consistent pixel cluster size, transparent background, fixed foot
baseline across frames, no jitter.

Subject: forest wolf, low crouched quadruped silhouette, isometric side view, idle
animation, 4 frames.
Per-part detail: skull with forehead/cheek/muzzle/jaw transitions, muzzle wider at top
narrower at bottom; six-layer eyes with matched lighting on both; ears with 3-tone
outer + 2-tone inner + ear-root fur tufts; neck/shoulder mane strands flowing down,
visible shoulder-blade color band; muzzle with 2-tone nose + cool highlight, one deep
mouth line, 2-tone teeth; body with back highlight band, flank mid-tone, belly shadow
band following body length; limbs segmented shoulder-upper arm-elbow-forearm-wrist-paw,
one transition shade per joint; tail thick at root thin at tip, 3-tone fur following
tail; belly fur in strands with warm bounce; foot shadow on fixed y baseline.
```

## 第三段之二 · 输出硬约束（英文，与中文「第一段之二」等价，贴）

```text
[OUTPUT HARD CONSTRAINTS — all required, any miss = reject]
1. True transparent RGBA (alpha=0) background; never paint a checkerboard into the image.
2. Limited palette <=72 colors; identical flat fills exactly uniform (same-color adjacency >=55%); no pixel noise, no dithering.
3. Native 1:1 pixel grid; never upscale/resample a small sprite.
4. Four idle frames must be visibly different in breathing / weight shift; aligned canvas, fixed foot baseline, no global drift.
5. Eyes: six layers (socket, warm sclera, shaded iris, pupil, cool highlight, lower-lid bounce).
6. Shadow: 1-2px contact shadow only; no baked elliptical ground shadow.
7. Viewpoint: isometric side-front (SE), not a flat pure side view.
```

## 第四段 · 反向提示词（中文，必须整段贴）

> 与 `art-prompt-guardrails.md` 第二节中文反向词一致，并含 wolf v2 踩坑项。

```text
禁止：3D 渲染、平滑打光、smooth shading、球体高光、空气笔、柔焦、抗锯齿、
抖动噪点、高频噪声、随机散点、照片质感、写实材质、向量图、赛璐璐动漫风、
体素方块拼贴、等粗圆柱四肢、白方块眼睛、纯黑粗描边、每个零件独立描边、
模糊、光晕、过曝、文字、水印、Logo、混合像素尺寸、
灰白棋盘格画进图里（假透明）、小图放大的糊感、整块烘焙椭圆阴影、
4 帧复制粘贴同一姿态、帧间整体位移、镜像翻转代替原画、纯正侧视。
```

## 第五段 · 反向提示词（英文，必须整段贴）

> 与 `art-prompt-guardrails.md` 第二节英文反向词一致，并含 wolf v2 踩坑项。

```text
NEGATIVE: 3d render, smooth shading, airbrush, soft gradient, spherical highlight,
depth of field, blurry, antialiasing, dithering noise, film grain, high-frequency
noise, random speckles, photorealistic, vector art, cel-shaded anime, voxel blocky
body, cylinder limbs, single white square eye, thick pure black outline, uniform
outline, glow, bloom, overexposed, text, watermark, logo, mixed pixel scale,
fake checkerboard transparency baked into image, upscaled low-res blur,
baked large ellipse shadow, copied identical frames, global frame-to-frame drift,
mirror-flipped directions, pure flat side view.
```

## 第六段 · 交付要求（贴）

```text
两阶段交付，AI 直出不算成品：
1. 阶段 A 起稿：用上述提示词生成，确认造型、构图、配色正确，剪影为低伏前倾四足。
2. 阶段 B 像素化后处理（必须做）：
   - 减色到每材质 3–5 档；
   - 把所有平滑渐层手修成离散色阶断层；
   - 重画有方向的笔触簇，删掉所有随机噪点；
   - 重描选择性深蓝灰轮廓；
   - 补全眼睛 6 层；
   - nearest 放大 4 倍自查：看到「色阶簇」= 过，看到「平滑/噪点」= 回步骤 1。

交付物（缺一不可）：
- wolf_idle_0.png ~ wolf_idle_3.png（4 帧，**真 RGBA 透明底（alpha=0）**，同一脚底基线，**原生 1:1 像素格**）
- manifest.json：{ name, frame_w, frame_h, cols, rows, frames, fps, loop, foot_baseline, world_size }
- 本提示词（含反向词）
- 工具名（生成 + 后处理分别注明）
- 自述：用了哪些色阶、每个部位（头骨/眼/耳/颈鬃/鼻镜/四肢/尾/腹部）分别怎么处理
- 自查表：alpha 是否为真透明、色数、同色相邻率、4 帧各自与第 0 帧的差异说明

量化门槛（我方复测，任一超限整批退）：
- 色数 40–72；相邻色差 4.0–8.0；剧变>30 占比 ≤12%；同色相邻率 ≥55%；
- 孤立像素率 ≤5%；单色平涂块 ≤24×24px；主体非透明像素占比 ≥45%。
- 必须用原始像素态交付，不要先放大再交（4x NEAREST 会洗白数值）。
- 真透明：alpha<32 的像素占比 >0（背景区），且不含灰白棋盘格像素。
- 4 帧差异：相邻两帧在主体区域有可辨的姿态差异（非复制粘贴）。
- 原生格：交付画像的像素格必须是 1px（不得是大图里有 5px 色块）。
```

---

银橙AI出品，官网 https://yinchengai.cn/，反馈邮箱：yincheng@yinchengai.cn，微信公众号：银橙AI。
