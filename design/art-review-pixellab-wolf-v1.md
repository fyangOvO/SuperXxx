# Pixellab 路线 wolf 复测评审（create_character / animate_character）

- 日期：2026-12-18
- 路线：用户拍板换 B 路线——Pixellab MCP 原生真透明 + 有限色板
- 角色：`ForestWolf` id `a63d4bb6-7ab4-4e46-a441-9fa7ede44807`（v3 + 参考图，4 向，112×72）
- 动画：`wolf_walk_south`（walking 模板，8 帧）、`wolf_idle_south`（idle breathing 模板，8 帧）
- 产出目录：`design/reference/pixellab_test/wolf_v3/`（含 `game_ready/` 768×768 候选帧 + manifest + preview）

## 结论

**格式关全部过了，路线是对的**：alpha 0..255 真透明、有限色板 18–26 色、无噪点（同色相邻 88–92%、孤立 0%）、walk 8 帧是真四足步态、基线稳定。
**残留差距**：源分辨率只有 112×72（狼高 ~61px，5× NEAREST 放大到 768 后狼高 ~300px，与旧 wolf 296px 相称），眼睛 2–3px 达不到 6 层，细节密度低于 768 手绘目标——是"技术上合格的可上线稿 / 细节仍可升级"，不是之前那种废稿。
**判定：通过技术关，可作为 wolf 正式稿的 v1 接入候选；是否接入工程等你确认。**

## 一、实测数据

### 1. 角色 4 向（v3 + 参考图）

| 方向 | 画布 | alpha | 色数 | bbox |
|---|---|---|---|---|
| south（=侧视朝右） | 112×72 | 0..255 | 26 | x 4..102 y 6..64（99×59） |
| east | 112×72 | 0..255 | 39 | 29..78 × 6..65 |
| north | 112×72 | 0..255 | 39 | 11..109 × 6..64 |
| west | 112×72 | 0..255 | 39 | 27..75 × 6..65 |

### 2. 动画原始帧（148×148，pixminimax 模板 1 gen/向）

| 组 | 帧数 | 色数/帧 | alpha | 基线 y | bbox 范围 |
|---|---|---|---|---|---|
| walk_south | 8 | 18–23 | 0..255 | 102（f4 为 103，1px） | x 20..120，y 43..103 |
| idle_south | 8 | 22–26 | 0..255 | 102 | x 20..120，y 42..102 |

步态：walk 相邻帧轮廓 IoU 0.67–0.76（f0–f4 0.84 / f2–f6 0.86 对应半周期同侧），对角肢交替真实可读。

### 3. 工程候选帧（768×768，5× NEAREST，基线 660）

映射：`(x,y) → (34+5x, 150+5y)`，源基线 102 → 目标 660。

| 指标 | 实测 | 门槛 | 判定 |
|---|---|---|---|
| 真透明 | alpha 0..255 | 真透明 | ✅ |
| 色数 | 18–26 | 40–72 | ⚠ 低于下限（干净平涂，非噪声） |
| 同色相邻率 | 88.5–92.3% | ≥55% | ✅ |
| 相邻色差均值 | 3.45–4.47 | 4.0–8.0 | ⚠ walk 部分略低于 4.0（低对比平涂） |
| 剧变>30 占比 | 4.5–5.5% | ≤12% | ✅ |
| 孤立像素率 | 0.0% | ≤5% | ✅ |
| 主体 bbox | 490–505 × 295–300 | ~旧 wolf 517×296 | ✅ |
| 脚底基线 | 底边 664（像素行 660–664）四帧一致 | 漂移 ≤2px | ✅ |
| 水印/角标 | 无 | 无 | ✅ |
| 烘焙大阴影 | 无 | ≤1–2px | ✅ |

### 4. D-08~D-16 逐项对照

| 编号 | 结果 |
|---|---|
| D-08 假透明 | ✅ 解决（alpha 0..255，无棋盘格） |
| D-09 像素噪声 | ✅ 解决（18–26 色，同色 88–92%，孤立 0%） |
| D-10 小图放大 | ⚠ 部分：pixellab 源 112×72，5× 放大；无噪点但细节密度低于 768 原生 |
| D-11 帧同姿 | ✅ 解决（walk 8 帧真步态；idle 8 帧呼吸微动） |
| D-12 眼 6 层 | ❌ 未达（112×72 下眼仅 2–3px；要 6 层需 256+ 或手绘补眼） |
| D-13 纯侧视+大阴影 | ⚠ 侧视符合敌人 billboard 需要（enemy.gd flip_h）；无烘焙大阴影 |
| D-14 工具水印 | ✅ 无 |
| D-15 帧对位漂移 | ✅ 解决（同画布映射，基线恒定） |
| D-16 仅 2 姿态 | ✅ 解决（walk 8 个不同步态姿态） |

## 二、额度账

今日共花 5 次（初始 plan 剩 1 + 今日赠送 5 → 用 5 剩 0，今晚 +5）：

| 用途 | 次数 | 备注 |
|---|---|---|
| 正面参考图（坐姿，废） | 1 | 浪费；pixflux 没画出"站立"，已弃用 |
| 侧视参考图 112×72 | 1 | 真透明 26 色，确认可用 |
| create_character v3+参考图 4 向 | 1 | 按 112×72 计 1 gen |
| animate_character walking（pixminimax） | 1 | 8 帧 |
| animate_character idle breathing | 1 | 8 帧 |

## 三、接入工程需做的事（待你点头）

1. `enemy.gd` 目前是 `Sprite3D` 单图 + `flip_h`，无逐帧。要播 8 帧需改：换 `AnimatedSprite3D`（或 `Sprite3D` 用 `hframes=8` 手动刷 `frame`），按状态机切 idle/walk。
2. `pixel_size` 需按图高重标：旧 `_look(..., 0.078, ...)` 是按 16px 占位图标的；换成 768 帧后 `pixel_size = 1.25 / 768 ≈ 0.001628`。
3. 资源名沿用 `wolf_idle_{i}.png`（8 帧）/`wolf_walk_{i}.png`（8 帧），manifest 已生成于 `game_ready/`。
4. 本次仅出候选帧在 `design/reference/.../game_ready/`，**未动工程 `assets/`**；你确认后我按上面三步接入并 headless 冒烟。

## 四、后续额度建议（今晚 +5 后）

- 补 `attack` / `hurt` / `death` 各 1 向 × 1 gen（共 3 gen）
- 或补 `walk` 其余 3 向（4 向完整，共 3 gen）——敌人是 billboard 其实只需 1 向
- 眼 6 层 / 768 原生细节：Pixellab 128–256 也到不了手绘标准，需另走 256 档或手绘后处理（另议）

## 五、接入結果（2026-12-18，已授權並落地）

- 用戶授權後已把 8 幀橫向精靈表放入 `assets/sprites/wolf_idle.png`、`assets/sprites/wolf_walk.png`（6144×768，各 8 幀）。
- `scripts/art.gd` 新增 `WOLF_IDLE`/`WOLF_WALK`；`scripts/enemy.gd` 新增 `_look_wolf()` 與 `_animate_wolf()`：WOLF 走整圖逐幀（idle 5fps / walk 8fps），其餘 8 種敵人仍走佔位圖。
- `pixel_size=1.0/296≈0.003378`（狼身 ~1.0 世界單位）、`offset=(0,276)`（基線 y=660 → 地面 y=0）、`modulate=WHITE`、`flip_h` 管左右。
- 探針結果（`tools/wolf_probe.tscn`）：`hframes=8`、`idle→walk` 切換成功、`walk→idle`（雷暈眩）成功、幀號逐幀推進；BOAR 佔位圖不受影響；實機截圖 `inengine_check.png`、展示圖 `inengine_showcase.png`。
- headless 冒煙 `--quit-after 180` 無腳本錯誤。接入完成。

---

银橙AI出品，官网 https://yinchengai.cn/，反馈邮箱：yincheng@yinchengai.cn，微信公众号：银橙AI。
