# neck 窄身帧同图修复验收（27 张）

日期：2026-12-22 · 交付：`gear_batch_variants` 修复包（覆盖原目录）· 依据提示词 `design/prompts-variants-neck-narrow-fix.md`

## 1. 修复范围与做法

- 范围：`neck × {necklace(v2), pendant(v4), sigil(v5)} × 9 组 (action, DIR) = 27 张`，即 `walk/E,NE,N`、`idle/N,NW,W`、`attack_wave/N,NW,W`。
- 修法：**形状不变**，沿用颈后扣 5 格，只换 5 格条纹色：
  - `necklace`：银灰链 + 浅青珠 `#8E9BA8 #B5C9CD #81C8B2 #B5C9CD #8E9BA8`
  - `pendant`：暗绳 + 金棕链 + 红宝石 `#1E1632 #9D5E2C #9F2A34 #9D5E2C #1E1632`
  - `sigil`：暗金边 + 亮金心 `#9D5E2C #D8A84C #F2CA65 #D8A84C #9D5E2C`
- `v3 armlet` 与其他「部分帧相同」组合**未在白名单内，完全未动**。

## 2. 独立复测（不采信生成方 QA）

工具：`tools/verify_neck_fix.py`（原始数据 `design/neck_fix_verify.json`）+ 重跑 `tools/retest_27_variants.py`（`design/variants_retest_27.json`）。

| 项 | 结果 |
|---|---|
| 全量硬门（尺寸/alpha/色板/y 带/覆盖率/3×3 网格/manifest/空帧/别名） | **1296/1296 PASS，0 FAIL** |
| 变更集合（对照修前 `manifest_pre_neckfix.json`） | manifest 条目 27、磁盘 sha1 27、zip member 27，**三者完全一致且等于白名单**；其余 **1269 张逐字节不变**，0 意外改动 |
| 交付包 | 27 张 sheet + 27 preview + 27 gif 重出；zip 1296 members、`testzip=None`、逐成员字节与磁盘/manifest 一致 |
| 逐格核验 | 27 张 × 8 帧 = **216 帧全过**：每帧恰好 5 格、每格颜色按序精确匹配、每格落在从底表重算的允许格掩码内 |
| 单张数字 | 每张 360 px / 40 格；总像素 48,643,281 不变；空帧 96 不变 |
| 三代码差异 | 9 组 × 3 对 = **27 对全部 360 px 差异**（门槛 ≥60）；上一轮的 27 组零差异 WARN **已归零**（现为 0 组） |
| 全量最小配对差异 | 由 16,569 px 提升至 **19,809 px** |

> 允许格不是简单取 v1 已绘制格：生成端规则为 `_V_restricted | nape_clasp_cells`，部分帧（如 `walk/E`）颈后扣 5 格与 v1 实际绘制格不同。本轮直接调用规则模块**从底表重算**允许掩码后逐格核对，216/216 全在允许区内；没有采信生成方 QA 的结论。

## 3. 视觉核验

- 修复前/后诊断拼图：`design/variants_retest_contact/neck_identical_before.png` → `neck_identical_after.png`。
- 修复前：三代码在问题帧全是同一条金色横杠；修复后：`necklace` 银青链、`pendant` 红点暗链、`sigil` 金条，9 组全部可区分；格位与形状完全一致，无错位、无遮脸。
- 重生成的 27 代码 8 帧接触表 `contact_idle_S_1..3.png` 与总览 `contact_overview_27.png` 已复看，`armlet` 及其他槽无变化。

## 4. 入库与引擎验证

- 27 张 PNG 已覆盖 `assets/sprites/` 对应文件，库内 sha1 与交付 **27/27 一致**；原 `.import` 保留，路径未变，`hero.gd` 与战斗数值零改动。
- `--headless --editor --quit` 重导入：**0 SCRIPT ERROR / Parse Error**。
- 探针：`gear_variants_probe` **13/13**、`gear_rest_probe` **64/64**、`gear_overlay_probe` **75/75**，全 PASS。
- 主场景 headless 冒烟：无脚本解析错误；出现若干引擎级 `Condition "det == 0" is true.` 报错（与贴图内容无关，属既有渲染/变换问题）。本轮未改动相关代码，未擅自处理，另行记录。

## 5. 结论与剩余限制

neck 窄身帧三代码同图问题**已修复并验收**：变更范围精确、逐格用色正确、全量硬门与引擎探针全通过，WARN 已消除。

仍未处理（范围外，沿用旧限制）：`hood` 侧背偏露马尾、`helmet` 的 `attack/S` F1 只盖小钢帽、`attack_wave` F7 六武器收势统一短剑、主场景 `det == 0` 引擎报错。需要修复可另出提示词/另行授权。
