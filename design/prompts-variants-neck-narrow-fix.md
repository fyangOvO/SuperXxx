# 提示词：修复 neck 窄身帧三种颈饰同图（27 张）

用途：交给素材生成端重出这 27 张覆盖层。本文件既是说明也是可直接执行的提示词；**只改这 27 张，其余 1269 张不动**。

## 1. 任务

`gear_batch_variants` -pack 中，`neck` 槽的 `necklace`(v2) / `pendant`(v4) / `sigil`(v5) 在 9 个窄身或遮挡的「动作 × 方向」组合上，覆盖了完全相同的像素（每张 360 px、同样 3 色 `#1E1632/#D8A84C/#F2CA65`），导致换装时三种颈饰看起来一样。

请重新绘制这 27 张**透明覆盖层**，让三种颈饰在这些窄身帧里也能保持各自的外观身份，与正面 `idle/S` 的表现一致。

## 2. 必须修复的 27 个文件

动作 × 方向共 9 组：`walk/E`、`walk/NE`、`walk/N`、`idle/N`、`idle/NW`、`idle/W`、`attack_wave/N`、`attack_wave/NW`、`attack_wave/W`。

每组 3 张，文件名格式 `sheets/gear_neck_{code}_{action}_{DIR}.png`，`code ∈ {necklace, pendant, sigil}`。例如：

- `sheets/gear_neck_necklace_walk_E.png`
- `sheets/gear_neck_pendant_walk_E.png`
- `sheets/gear_neck_sigil_walk_E.png`

其余组合（含 `idle/S`、所有 `armlet` 文件）**逐字节保持原样**。

## 3. 现状参考（先看懂再画）

- 诊断拼图：`D:\超級混亂\design\variants_retest_contact\neck_identical_before.png`
  - 第 1 行是 `idle/S` 参考：三代码明显不同。
  - 第 2–10 行是问题帧：三代码全是同一条黄色横杠。
- 正面 `idle/S` 真值（可放心照抄其 Identity）：
  - `necklace`：青绿/银灰细链 + 小圆珠，用色 `#329977/#6AB09B/#81C8B2/#8E9BA8/#B5C9CD`，约 774 px。
  - `pendant`：金棕链 + 红宝石坠，用色 `#451522/#9D5E2C/#D8A84C/#329977/#6AB09B/#81C8B2/#1E1632`，约 990 px。
  - `sigil`：金色符印圆牌，用色 `#9D5E2C/#D8A84C/#F2CA65`，约 936 px。

## 4. 硬约束（违反即退回）

1. **画布**：每张 4096×576 RGBA，8 帧，每帧 512×576；逐帧与 `assets/sprites/hero_{action}_{DIR}.png` 同坐标对齐叠加，不得跨帧漂移。
2. **网格**：格 (c,r) 色块只落在 x ∈ [1+3c, 3+3c]、y ∈ [3r, 3r+2]；3×3 像素格不得破碎，沿用 v1 `hero_gear_neck_{action}_{DIR}_0118.png` 的允许格与颈/领口锚点。
3. **色板**：只用既有 64 色英雄色板，不新增颜色；alpha 严格 0/255；有内容的 y ∈ [60,518]。
4. **遮挡**：不得遮脸、不得改身体/头发轮廓；只能在颈部可见格内作差异。窄身帧可见区很小（现有 bbox 高度仅 6–18 px，约 360 px 像素），允许每代码像素数不同（目标 360–900 px），**不要为了对齐像素数而画成同一张**。
5. **空帧**：这 27 张当前 `empty_frames=[]`，修复后仍须无空帧。
6. **范围**：只动上述 27 张；不写游戏仓 `D:\超級混亂`，只在交付目录产出。

## 5. 三种身份在窄身帧的画法

先按 v1 颈饰允许格定位可见颈部，再按以下身份上色（即使在 1 行高的极窄帧也要能区分）：

- `necklace` (v2)：青绿/银灰细链 + 一颗小圆珠。窄帧至少保留一段青绿链色，不要用纯金横杠。
- `pendant` (v4)：金棕链 + 红宝石坠。极窄帧无法画整坠时，至少把链色改为金棕并点 1–2 格红宝石色。
- `sigil` (v5)：金色符印圆牌。极窄帧保留金色块 + 深色描边，与 pendant 的红点区分。

关键：**这三个代码在同一 (action, DIR) 上必须逐像素不同**；不要用同一个通用 fallback 再改 manifest 数字蒙混。

## 6. 交付物

1. 27 张重画 PNG，文件名与路径不变，替换原 `sheets/` 文件。
2. 对应的 27 张 `previews/*_8f_composite_2x.png` 与 27 个 `previews/gif/*_loop.gif`（GIF 仍按合成后唯一帧数去重）。
3. 更新 `manifest.json` 中这 27 条记录：`sha1_12`、`bytes`、`painted_px`、`coverage_pct`、`bbox_px`、`px_per_frame`、`colours_used`、`n_colours`、`cells_per_frame`；`empty_frames` 仍为 `[]`；`variants`/`base_indices`/`vtable` 不变。
4. 重打包 `gear_batch_variants_sheets_1296.zip`（仍 1296 成员），重跑生成方 QA。
5. 附 `changed_files` 清单，明确只有 27 张 sheet + 对应 preview/gif + manifest 这 27 条变动。

## 7. 本端验收口径（会实际跑）

- `tools/retest_27_variants.py` 全量 **PASS**，硬门仍 1296/1296。
- 9 组 × 3 代码两两逐像素差异 **>0**（建议每组每对 ≥20 px，理想 ≥60 px）。当前是 27 组零差异，修复后必须为 0 组。
- 27 张的色板、alpha、3×3 网格、y 带、manifest 字段、空帧口径全过；**其余 1269 张逐字节不变**（用 sha1 比对）。
- 引擎 `tools/gear_variants_probe.tscn` 仍 13/13 PASS；不改动 `hero.gd`、不触碰战斗数值。

## 8. 范围外

`hood` 侧背偏露马尾、`helmet` 的 `attack/S` F1 只盖小钢帽、`attack_wave` F7 六武器收势统一短剑等旧限制本轮不处理；如需修正会另出提示词。
