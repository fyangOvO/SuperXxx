# 全素材通用防复发护栏（每次生成任何素材必贴）

- 建立：2026-12-17
- 适用范围：**全部素材**——英雄/守军/敌人/首領/水晶/箭塔/兵营/地砖/物件/VFX/UI/肖像，不限 wolf。
- 用法：**每次写提示词时，把「一、通用正向护栏」+「二、通用反向词」整段贴在最前；再按素材类型从「三、分类附加禁止」挑对应条目贴上；最后接规格卡的内容段。**
- 配套：缺陷编号与证据见 `art-gen-defect-ledger.md`；每批交付后必须跑评审脚本并回填台账。

---

## 一、通用正向护栏（贴最前，全素材适用）

### 1-A 中文版

```text
【输出硬约束 — 全部满足，缺一即退】
1. 背景：必须是真正的透明底 RGBA（alpha=0），不要把棋盘格画进图；无法透明则用纯洋红 #FF00FF 或纯黑底并在交付时注明。
2. 有限色板：成品像素级色数达标（角色/敌人 ≤72，Boss 80–120，建筑 ≤56，地砖 ≤28，VFX ≤40，UI 按规格）。
   同一平涂区颜色必须完全一致（同色相邻率 ≥55%），禁止像素级噪声抖动。
3. 原生 1:1 像素格交付（1px=1px）；禁止小图放大、重采样、抗锯齿后冒充高精度。
4. 画法：手绘像素，不是 3D 渲染。离散色阶块按形体走向铺色、分段关节、选择性深蓝灰轮廓（禁纯黑粗边）、
   左上 315° 冷主光 + 底部环境反光。
5. 眼睛（有眼部的素材）：必须 6 层——深色眼眶 / 暖白眼白 / 带深浅的虹膜 / 深色瞳孔 / 冷白高光点 / 下睑反光。
6. 多帧/多向：每帧/每向姿态差异肉眼可辨；每帧画布对齐（脚底基线漂移 ≤2px、质心漂移 ≤8px、帧间主体宽/高差 ≤3%）；4 帧 = 4 个不同关键姿态（禁 2 姿态交替重复）；多向不得翻转复制。
7. 投影：最多 1–2px 贴地阴影，禁止烘焙整块椭圆大阴影。
8. 视角按规格卡（等角斜角 2.5D / 8 向），不擅自改为纯侧视/正视/俯视。
9. 禁工具水印/角标/星标（如右下角 48×48 星形标）烘焙进画面；画面里除主体外不得有任何非素材元素。
```

### 1-B 英文版（与中文版逐条等价）

```text
[OUTPUT HARD CONSTRAINTS — all must be satisfied]
1. Background: true transparent RGBA (alpha=0). Never paint a checkerboard into the image. If the tool cannot output transparency, use solid magenta #FF00FF or solid black and note it.
2. Limited palette: final pixel-level color count within budget (characters/enemies <=72, boss 80-120, buildings <=56, tiles <=28, VFX <=40, UI per spec). Identical flat-fill colors must be exactly uniform (same-color adjacency >=55%); no pixel-level noise or dithering.
3. Native 1:1 pixel grid (1px = 1px). Never upscale, resample or anti-alias a small sprite to fake high resolution.
4. Technique: hand-drawn pixel art, NOT a 3D render. Discrete color bands following anatomy, segmented joints, selective dark blue-grey outline (no thick pure black), cold key light from upper-left 315 degrees with warm ambient bounce at bottom.
5. Eyes (for any asset with eyes): six distinct layers — dark socket, warm sclera, shaded iris, dark pupil, cool white highlight dot, lower-lid bounce light.
6. Multi-frame / multi-direction: every frame/direction visibly different in pose; aligned canvas (foot baseline drift <=2px, centroid drift <=8px, subject width/height variation <=3%); 4 frames = 4 distinct key poses (no 2-pose alternation); never mirror-flip to fill directions.
7. Shadows: at most a 1-2px contact shadow; never bake a large elliptical ground shadow.
8. Viewpoint per spec card (isometric 2.5D / 8-direction); do not change to pure side, front or top view.
9. No tool watermark, corner badge or star mark (e.g. 48x48 star at bottom-right) baked into the image; nothing non-asset allowed inside the frame.
```

## 二、通用反向词（整段贴，中英各一份）

```text
禁止：3D 渲染、平滑打光、smooth shading、球体高光、空气笔、柔焦、抗锯齿、抖动噪点、
高頻噪声、随机散点、照片質感、寫實材質、向量圖、赛璐璐动漫风、体素方块拼贴、等粗圆柱四肢、
白方块眼睛、纯黑粗描边、每个零件独立描边、模糊、光晕、过曝、文字、水印、Logo、混合像素尺寸、
灰白棋盘格画进图里（假透明）、小图放大的糊感、整块烘焙阴影、多帧复制粘贴、镜像翻转代替原画。
```

```text
NEGATIVE: 3d render, smooth shading, airbrush, soft gradient, spherical highlight, depth of field,
blurry, antialiasing, dithering noise, film grain, high-frequency noise, random speckles,
photorealistic, vector art, cel-shaded anime, voxel blocky body, cylinder limbs, single white square eye,
thick pure black outline, uniform outline, glow, bloom, overexposed, text, watermark, logo,
mixed pixel scale, fake checkerboard transparency baked into image, upscaled low-res blur,
baked large ellipse shadow, copied identical frames, two alternating key poses as four frames,
frame-to-frame vertical bounce or size flicker, corner badge / star watermark, mirror-flipped directions.
```

## 三、分类附加禁止（按素材类型挑）

> 中文和英文各贴一份。英文列供英文提示词使用。

| 素材类型 | 附加禁止项（中文） | Extra negatives (English) |
|---|---|---|
| 英雄 / 守军 / 人形敌人 | 禁翻转补方向（D6 8 向全原画）；禁握剑/持武器错位（武器必须在手中）；禁锚点目测重推（分件按 ×4 精确锚点）；禁换装层互相穿插 | no mirror-flipped directions; weapon must be inside the hand, no floating/misplaced sword; no guessed pivot, use exact x4 part anchors; no gear layers clipping through each other |
| 敌人 / 首領（非人形） | 禁圆筒四肢/楔形头锥（D-01）；禁白方块眼（D-03）；禁自适应镜像补向；禁大块平涂冒充体积；首領禁和小怪同剪影只放大 | no cylinder limbs or cone/wedge head; no single white square eye; no auto-mirrored directions; no flat blob posing as volume; boss must not be a scaled-up mob silhouette |
| 地砖 / 物件 | 禁 32×32 正方格（必须 64×32 等角 2:1）；禁平铺接缝错位；物件阴影 ≤2px 不遮单位；每类 ≥3 变体禁同一张复制 | no 32x32 square tiles (must be 64x32 isometric 2:1); no visible tile seams; object shadow <=2px and must not cover units; no duplicated variants (need >=3 distinct) |
| 建筑（水晶/箭塔/兵营） | 受損態禁只换色（必须裂縫/缺角/暗階可辨）；禁与地砖投影/光源不一致 | damaged state must show cracks, missing chunks, darker bands, not just a recolor; shadow direction and light source must match the tiles |
| VFX | 禁全屏柔光/光晕；禁遮住角色/預警/HUD；禁帧间几何跳变（形状/重心连续）；禁把整段动效压成 1 帧 | no full-screen bloom or glow; must not cover characters, warnings or HUD; no frame-to-frame geometric jump (shape and center of mass continuous); no collapsing a whole effect into 1 frame |
| UI / 圖示 / 肖像 | 禁平滑高解析度圖示混入像素格；禁字体内嵌（文字另出）；禁与场景光源/色票不一致；hover 色版必须另附 | no smooth high-res icons mixed with pixel grid; no embedded fonts/text (text delivered separately); palette must match scene lighting/palette; hover variant provided separately |
| 动画面（所有类型） | 禁 4 帧复制同一姿态（D-11）；禁 2 姿态交替冒充 4 帧（D-16）；禁帧间整体位移/上下跳（D-15）；禁帧间色板漂移/亮度跳变；禁角标水印（D-14） | no duplicated identical pose across 4 frames; no 2-pose alternation posing as 4 frames; no vertical bounce or centroid drift between frames (baseline <=2px, centroid <=8px); no palette shift or brightness flicker; no corner badge or star watermark |

## 四、历史踩坑 → 通用禁令索引（D-01~D-13）

| 编号 | 踩过的坑 | 通用禁令（已写入上表） |
|---|---|---|
| D-01 | 简陋 3D 感：圆筒四肢/楔形头/平滑打光 | 通用正向 4 + 反向「3d render」 |
| D-02 | 抖动噪点刷高色差 | 通用正向 2 + 反向「dithering noise」 |
| D-03 | 白方块眼 | 通用正向 5 |
| D-04 | 翻转补方向导致朝向/持握错 | 通用正向 6 + 反向「mirror-flipped」 |
| D-05 | 握剑不在手里 | 分类·英雄 |
| D-06 | 锚点目测重推导致关节断裂 | 分类·英雄 |
| D-07 | 动画放大锚点挤偏 | 分类·动画面 |
| D-08 | 假透明棋盘格 | 通用正向 1 + 反向「fake checkerboard」 |
| D-09 | 像素噪声 / 非有限色板 | 通用正向 2 |
| D-10 | 原生分辨率过低（小图放大） | 通用正向 3 + 反向「upscaled low-res blur」 |
| D-11 | 4 帧同姿态 / 帧间位移 | 通用正向 6 + 分类·动画面 |
| D-12 | 眼睛不达 6 层 | 通用正向 5 |
| D-13 | 纯侧视 / 烘焙大阴影 | 通用正向 7/8 |
| D-14 | 工具角标/星形水印烘焙进画面（48×48 右下角） | 通用正向 9 + 反向「角标水印」 |
| D-15 | 多帧帧位漂移：质心漂 24px / 底边漂 20px / 宽差 38px | 通用正向 6 + 反向「帧间上下弹跳/忽大忽小」 |
| D-16 | 4 帧仅 2 个关键姿态交替（F0≈F2、F1≈F3） | 通用正向 6 + 反向「2 姿态交替充当 4 帧」 |

## 五、执行前自检（三步）

1. 读 `art-gen-defect-ledger.md` 中最新的未解决条目（当前 D-08~D-16）。
2. 本次提示词 = 「通用正向护栏」+「通用反向词」+「分类附加禁止」+ 规格卡内容段。缺任何一段不出图。
3. 出图后跑评审，有新问题→追编号→把新禁令补进本文件与台账。

---

银橙AI出品，官网 https://yinchengai.cn/，反馈邮箱：yincheng@yinchengai.cn，微信公众号：银橙AI。
