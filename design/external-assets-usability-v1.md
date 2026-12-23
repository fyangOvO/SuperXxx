# 外部产物可用性评估 — Pixelbolt 营火 / Glasshouse 温室

> （2026-12-17）外部產物可用性評估紀錄，非現況。


日期：2026-12-17　来源：`C:/Users/11265/WorkBuddy/2026-12-17-10-42-47/`（另一会话产物）　评估对象：截图「产物 (12)」所列文件

## S1 结论

**两类产物可用性完全不同，不能一概回答「能用」：**
- **营火（campfire）✅ 能用，且质量高**：Pixelbolt 导出，原生带 Godot 4 `SpriteFrames`/法线贴图/光照版资源，24 帧干净像素画，画风与项目冷暗奇幻场景匹配。headless 实测全部加载成功、可播放。**但有一个必须修的坑**：`.tres` 没写每帧时长，默认 1s/帧，播放会比预期慢 14 倍（需改成 70ms）。
- **玻璃温室（glasshouse）⚠️ 不能直接当游戏素材**：是 JS 引擎渲染输出的 480×270 横版 GIF 场景（暖金色调、16:9），不是等角项目要的可拼接贴图/序列帧，画风与色调也和项目（冷暗奇幻、等角）不符。它的价值是**参考**——尤其是 gobo 光斑穿过玻璃格投射到地面的光影思路，可作为后续地面光照特效的灵感，不是搬进来的素材。

## S2 适用口径

- 依据：实际产物文件 + README + DECISIONS.md + HANDOVER.txt 实读；headless Godot 4.7.2 加载验证（非看图猜测）。
- 工程现状：等角 2D（路线 B），英雄走整图/分件双路径；当前无火堆类道具挂点，营火接入需要一个承载节点。
- 假设 H1：用户问「能用嘛」指能否把截图这批产物用于当前 Godot 游戏。若实际是别的用途（如网页、演示），结论需重估——见 Q1。

## S3 依据与推导（核验状态）

| 判断 | 依据 | 状态 |
|---|---|---|
| 营火是 Godot-ready | `README.txt` 明写 Pixelbolt 导出；`.tres` 用相对路径 `path="campfire.png"` | 已核验 |
| 24 帧干净像素画 | `look.png` 目视：橙黄离散色阶、黑烟、木柴、透明底 | 已核验 |
| 引擎能加载 | headless 探针：5 文件存在、SpriteFrames 动画 `campfire` 24 帧、CanvasTexture diffuse/normal 齐、lit 版 24 帧、`play()` 调用成功 | 已核验 |
| 帧时长缺失 | 探针量出 `get_frame_duration` 总和 24.00s（=24 帧×1s），而 README 声明 70ms/帧 → 总 1.68s | 已核验 |
| 温室是 JS 渲染场景 | `DECISIONS.md`：480×270、words-only、gobo 光影；产物是 GIF + sheet.png，无 `.tres`/atlas 等引擎资源 | 已核验 |
| 温室画风不符 | `contact-sheet.png`：暖金横版室内，与项目冷暗等角不同路 | 已核验（主观风格判断） |

## S4 实测证据（headless 探针输出）

```
存在 campfire.tres / campfire.canvas.tres / campfire.lit.tres / campfire.png / campfire.normal_y_up.png : true
SpriteFrames 动画: ["campfire"]
  campfire: 24 帧, 总时长 24.00s (期望 1.68s → 时长缺失)
CanvasTexture diffuse=true normal=true
lit SpriteFrames 帧数=24 OK
AnimatedSprite2D.play(campfire) 成功
```

探针与临时资源已删除，工程 assets 无残留；`git status` 确认 hero_walk 正向图干净。

## S5 实操动作（若要接营火）

1. 复制 5 件套到工程目录（同目录放一起，相对路径才生效）：`campfire.png`、`campfire.normal_y_up.png`、`campfire.tres`、`campfire.canvas.tres`、`campfire.lit.tres`。
2. **修帧时长**：给 `campfire.tres` 每个 `AtlasTexture` 后补 `duration = 0.07`，或在场景里设 `AnimatedSprite2D.sprite_frames` 后逐帧 `set_frame_duration`——**不修就会慢 14 倍**。
3. 建 `AnimatedSprite2D`，`Sprite Frames` 设为 `campfire.tres`，`Texture Filter = Nearest`，`play("campfire")`。
4. 要受灯光：改用 `campfire.lit.tres`，场景里放 `PointLight2D` / `DirectionalLight2D`；只要自发光就用 `campfire.tres`。
5. 尺寸：单帧 32×48，工程英雄帧 512×1152（比 16:1），火堆按场景比例可能需要放大若干整数倍（用 NEAREST，别用线性）。

## S6 边界与待核实

| 事项 | 影响 | 提供方 | 闭合方式 | 不闭合后果 | 状态 |
|---|---|---|---|---|---|
| 帧时长 70ms 未写进 .tres | 播放慢 14 倍 | 资源本身 | 按 S5 第 2 步补 duration | 动画像定格 | 已发现，待决定是否接入时修 |
| 火堆在游戏里的挂点 | 决定放哪、多大 | 用户/关卡设计 | 指定场景位置 | 无法落地 | 待确认 |
| 温室 gobo 光影是否要做进等角场景 | 决定要不要投入实现 | 用户 | 确认后我另出规格 | 只当参考图 | 待确认 |
| 帧尺寸 32×48 与项目尺度 | 可能过小/过大 | 实测 | 进场景后截图校准 | 比例失调 | 待接入时验 |

## 本轮产出 / 未完成 / 建议下一步

- **本轮产出**：本评估文档 + headless 实测证据（营火 24 帧/法线/灯照版全部加载成功）；临时资源与探针已清理。
- **未完成**：营火未正式接入工程（缺挂点决策 + 帧时长修正）；温室场景未做任何引擎侧处理。
- **建议下一步**：Q1 你要把营火接进游戏吗？要的话告诉我放哪（场景/坐标/放大倍数），我一次做完接入+修帧时长+离屏截图验证；温室的 gobo 光影若要模仿，我另出等角版特效规格。

Q1（能用嘛的真实意图）：你要的是「营火接进工程」还是「温室场景能用」还是「评估这批素材值不值得继续生成」？这决定下一步方向。

银橙AI出品，官网 https://yinchengai.cn/，反馈邮箱：yincheng@yinchengai.cn，微信公众号：银橙AI。
