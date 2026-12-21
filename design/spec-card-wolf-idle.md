# wolf idle 重出规格卡（直接整段贴给生成方）

- 编号：规格卡 #WOLF-001
- 性质：**退货重出指令**，不是新需求。上一包敌人被判定为「简陋 3D」，本卡按上位手绘规范重出 wolf 的 idle 样片，作为重启美术流程的第一关。
- 依据：`art-style-handpainted-spec.md`（手绘上位规范）、`art-gen-spec-v2-hires.md` 第 6.2 节（量化门槛）。

---

## 一、你上包哪里错（逐条，可核对）

1. 身体是等粗圆筒、四条腿是直筒、头是楔形 + 锥鼻 → 这是 3D 模型特征，不是手绘。
2. 眼睛只有一个白方块，没有虹膜 / 瞳孔 / 高光 / 下睑反光 → 不达 6 层标准。
3. 表面是抖动噪点 + 平滑渐层，不是按形体走向铺的离散色阶。
4. 色数 48、2×2 同色块 93.6%：按旧数值门槛反而「干净」，所以别拿数值当及格线。
5. 视觉上像「模型渲染完放大截图」——这是退货运的核心原因。

## 二、画法（照做，不是建议）

1. 用**离散色阶块**塑形，每个材质 3–5 档色，按背脊 → 侧腹 → 腹部的形体走向排。
2. 毛髮**分束**，每束 3 阶、3–8 像素笔触簇，方向顺毛流；删掉所有随机噪点。
3. 眼睛 **6 层**：眼眶深色 / 暖白眼白 / 带深浅的虹膜 / 瞳孔 / 冷白高光点 / 下睑反光。
4. 四肢分「肩 → 上臂 → 肘 → 前臂 → 腕 → 爪」，每个关节 1 个过渡色阶，不是直筒插进圆筒。
5. 鼻镜 2 阶 + 冷高光点；嘴裂一条深线；牙齿 2 阶（琺瑯白 / 阴影）；内耳 2 阶；腹部白毛也分束。
6. 选择性深蓝灰 `#17212B` 轮廓，受光侧细、背光侧粗；左上 315° 冷主光 + 底部环境反光。
7. 透明背景，4 帧 idle 共用同一脚底基线 y（写进 manifest），帧间不爬像素。

## 三、正向提示词（贴前）

```text
高精度手绘像素画，非 3D 渲染。离散色阶块组成体积，按形体走向铺色，不用平滑渐层。
毛髮/皮革用有方向的成组笔触簇，每簇 3–8 像素，每束 3–5 阶明暗。
眼睛 6 层：眼眶、暖白眼白、带深浅的虹膜、瞳孔、冷白高光点、下睑反光。
选择性深蓝灰轮廓，粗细随结构变化，禁纯黑粗边。左上 315° 冷色主光，底部环境反光。
深蓝灰/冷青/苔藓绿主色，旧金与水晶冰蓝作焦点。清晰阶梯边缘，像素簇一致，透明背景，帧间脚底基线固定。
主体：森林狼（wolf），四足低伏前倾剪影，侧向等角视角。
```

```text
EN: high-detail hand-drawn pixel art, NOT a 3D render. Volume built from discrete color
bands following anatomy, no smooth gradient. Directional brush clusters of 3-8 pixels,
3-5 shades per strand. Six-layer eyes: socket, warm sclera, shaded iris, pupil, cool
highlight, lower-lid bounce. Selective dark blue-grey outline with varying weight. Cold
key light from upper-left 315 degrees, ambient bounce below. Subject: forest wolf,
low crouched quadruped silhouette, isometric side view.
```

## 四、反向词（必须整段贴，这是挡 3D 感和噪点的关键）

```text
禁止：3D 渲染、平滑打光、smooth shading、球体高光、空气笔、柔焦、抗锯齿、抖动噪点、
高頻噪声、随机散点、照片质感、写实材质、向量图、赛璐璐动漫风、体素方块拼贴、
等粗圆柱四肢、白方块眼睛、纯黑粗描边、每个零件独立描边、模糊、光晕、过曝、
文字、水印、Logo、混合像素尺寸。

NEGATIVE: 3d render, smooth shading, airbrush, soft gradient, spherical highlight,
depth of field, blurry, antialiasing, dithering noise, film grain, high-frequency noise,
random speckles, photorealistic, vector art, cel-shaded anime, voxel blocky body,
cylinder limbs, single white square eye, thick pure black outline, uniform outline,
glow, bloom, overexposed, text, watermark, logo, mixed pixel scale.
```

## 五、两阶段交付（AI 直出不算成品）

1. **阶段 A 起稿**：用上面的提示词，拿到造型 / 构图 / 配色正确、剪影是「低伏前倾四足」的图。
2. **阶段 B 像素化后处理（必须做）**：
   - 减色到每材质 3–5 档；
   - 把平滑渐层手修成离散色阶断層；
   - 重画笔触簇，删掉所有随机噪点；
   - 重描选择性轮廓；
   - 补眼睛 6 层；
   - nearest 放大 4 倍自查：看到「色阶簇」= 过，看到「平滑 / 噪点」= 回步骤 1。

## 六、交付物（缺一不可）

- `wolf_idle_0.png` ~ `wolf_idle_3.png`（4 帧，透明底，同一脚底基线）
- `manifest.json`：`{ name, frame_w, frame_h, cols, rows, frames, fps, loop, foot_baseline, world_size }`
- 提示词（含反向词）
- 工具名（用了哪家生成 / 后处理）
- 自述：用了哪些色阶、每个部位（头骨 / 眼 / 耳 / 颈鬃 / 鼻镜 / 四肢 / 尾 / 腹部）分别怎么处理

## 七、量化门槛（我会跑脚本复测，任一超限整批退）

| 指标 | 门槛 | 参考图实测 |
|---|---|---|
| 色数（有限色阶） | 40–72 | — |
| 相邻色差 | 4.0 – 8.0 | 5.5 |
| 剧变 >30 相邻对占比 | ≤12% | 7.6% |
| 同色相邻率 | ≥55% | 60.9% |
| 孤立像素率 | ≤5% | 4.1% |
| 单色平涂块 | ≤24×24px | — |
| 主体非透明像素占比 | ≥45% | — |

> ⚠ 量精度必须用**原始像素态**，不要先放大再交（4× NEAREST 会洗白数值）。最终判定以「造型语言」为准，数值只是辅助。

## 八、验收流程

1. 我方跑量化门槛（L1）+ 技法逐条对照（L2，放大 4 倍人工看）。
2. L1+L2 过了，交用户做 L3 肉眼比对参考图。
3. 三关全过 → 才做其余 8 种敌人 → 再做英雄 / Boss / 建筑 / 地砖。顺序只代表先后，不减量。
4. 任一关不过 → 整批退，附失败项截图与具体条号，不接受「差不多」。

---

银橙AI出品，官网 https://yinchengai.cn/，反馈邮箱：yincheng@yinchengai.cn，微信公众号：银橙AI。
