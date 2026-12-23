# 27 變體全量復測（gear_batch_variants 二次独立复测）

日期：2026-12-22 · 范围：`gear_batch_variants` 的 **27 个唯一變體代碼 / 1296 张覆盖层 / 1536 逻辑张**（8 槽 × v2–v5 × 6 動作 × 8 向）。
上一轮已有 `tools/verify_variants.py` 1296/1296 与引擎探针 13/13；本轮按「也全复测一遍」追加**代码级差异、交付三目录/zip、27 代码全量合成视觉、引擎代码表交叉核对**，不采信生成方 QA。

## 1. 硬门复测（1296/1296 PASS，0 失败）

工具 `tools/retest_27_variants.py`，原始数据 `design/variants_retest_27.json`。

| 检查 | 结果 |
|---|---|
| 尺寸 4096×576 RGBA / 8 帧 | 1296/1296 |
| alpha 仅 0/255；色板 ⊂ 从 48 张底表实提的 64 色 | 1296/1296 |
| 内容 y∈[60,518]；覆盖率 ≤20%（最大 8.60%） | 1296/1296 |
| 3×3 美术格 0 破碎 | 1296/1296 |
| 空帧 ⊆ v1 同 (槽,动作,方向) 实算集合 | 96/96 全在内 |
| manifest sha1_12 / painted_px / px_per_frame / colours / n_colours / variants / base_indices / vtable | 逐张一致 |
| 磁盘 ↔ manifest 文件集合 | 1:1，无多余无缺失 |
| 共用别名（leg v5、shin v4/5、foot v5、cape v5） | 0 问题 |
| 上色像素合计 | 48,643,281（与生成方 README 一致） |

## 2. 交付包完整性（新增）

- sheets / previews / gif 各 **1296** 档，与 manifest 1:1；预览尺寸结构（4×2 拼图、2× 缩放）与文件大小全部合格。
- zip `gear_batch_variants_sheets_1296.zip`：**1296 成员、`testzip=None`、逐成员字节 sha1 与磁盘一致**。
- GIF 帧数：**全部合格**。20+ 张 `dead/S` GIF 为 7 帧并非缺帧——生成端对重复帧去重；本轮按「底表+覆盖层合成后的唯一帧数」独立重建期望值后逐个比对，0 不符（例：`head_beret_dead_S` 覆盖层 F6/F7 完全相同，唯一帧 7）。

## 3. 27 代码级差异（新增）

- 27 代码各 48 张、动作/方向组合齐全、无全空代码；代码总表与 manifest `vtable` 对齐。
- 同槽不同代码两两逐像素比对共 **34 对**，聚合差异像素最小 **16,569 px**——每个变体代码整体上确实是不同的图，没有“换了代码却复用同一张”。
- **27 组零差异帧（WARN，非 FAIL）**：全部集中在 `neck` 的窄身/遮挡帧——`necklace / pendant / sigil` 在 `walk E/NE/N`、`idle N/NW/W`、`attack_wave N/NW/W` 各 3 对相同（9 组 × 3 对）。每处仅数百像素，正面 S 与其余方向仍有区分；与 README §7「窄身帧项链仅 162–216px」的已知限制同源，属美术现状，如实记录不掩饰。

## 4. 27 代码全量视觉核验（新增）

生成 `design/variants_retest_contact/`：

- `contact_idle_S_1..3.png`：27 代码 × idle/S **8 帧**合成接触表（9 代码/张）。
- `contact_overview_27.png`：27 代码单帧总览。

逐张目视结论：27 代码全部有可见贴图；8 帧随身体移动稳定，无错位/裁切/穿模；body 四套配色、cape 三种披挂、head 四帽饰、leg/shin/foot 护甲、hand/neck 小件均可辨认；已知限制（hood 侧背偏露马尾、头盔 S attack F1 只盖小钢帽、窄身帧颈饰极细）与上一轮一致。

## 5. 引擎接入交叉核对（新增）

- 脚本解析 `scripts/hero.gd::GEAR_VARIANT_CODES` 与 manifest `vtable` 的 8 槽 × 5 基底代码逐一比对：**0 差异**。
- 1296 张入库贴图 + 1296 个 `.import` **全部存在**（integrated 1296 / missing 0）。
- 重跑 `tools/gear_variants_probe.tscn`：**13/13 PASS**（1920 逻辑路径、4 组共用别名、换装 grade 重选、attack_wave 无剑底板/武器层、48 武器层路径、帧同步）。
- `--headless --editor --quit` 编译扫描：**0 SCRIPT ERROR / Parse Error**。

## 6. 结论

27 个变体全部复测通过：**硬门 1296/1296、交付包 3888 档 + zip 全一致、27 代码全量视觉与引擎路径全通过**。
唯一新增记录是 neck 窄身帧 27 组同图（WARN，不影响可玩性）；其余已知限制沿用 `variants-acceptance.md`。本轮未改动素材与战斗数值，仅新增复测脚本、JSON、接触表与本报告。

## 7. 后续更新（同日）：WARN 已修复

生成端已按 `design/prompts-variants-neck-narrow-fix.md` 重出 27 张 neck 覆盖层，本端复测与接入见 `design/neck-narrow-fix-acceptance.md`：

- 上述 27 组零差异 WARN **已归零**；9 组 × 3 对全部 360 px 差异。
- 变更范围精确：27 张 sheet / 27 条 manifest / 27 个 zip member 改动，其余 1269 张逐字节不变；总像素与空帧数不变。
- 全量硬门重跑仍 1296/1296 PASS；27 张已入库，引擎探针 13/13、64/64、75/75 全过。
