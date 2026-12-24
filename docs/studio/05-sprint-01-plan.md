# Sprint-1 · 治理地基（主理人汇编 · 首个冲刺计划）

- 日期：2026-12-24（冲刺周期：约 1 周）
- 性质：**Phase 4 出口汇编 → Phase 5 第一个冲刺**。本文件是主理人整合三方预制作产物的唯一执行口径；Story 明细与 DoD 见 `04-epics-stories.md`，测试项见 `05-sprint-01-qa.md`。
- 用户已拍板：立即开工 Sprint-1；R-UX-2 = A（接受 + 空状态引导）；R-2 = a（attack / attack_wave 併回一套）。

---

## 1. 冲刺目标（一句话）

**让「验收」第一次真正可跑，并顺手清掉 5 个可见缺陷与地基债务**：把 6 支探针 + 公开面快照 + 50 seed 覆盖度全部跑绿，关闭 **BLK-1**；同时落地 E-9、E-10、模态 gate 补锁、`_reset_run_state()` 抽取、HUD 指标守衛。

**出口条件**：`S0-01`~`S0-13` 全绿 + `S0-14` 落地 → **BLK-1 关闭**（Phase 5 的第一把钥匙）。所有 Story 均零 BLK 依赖。

## 2. Sprint-1 范围（12 支，按顺序；**12/12 已完成**）

| 顺序 | Story | 类型 | 估时 | 状态 |
|---:|---|---|---:|---|
| — | `S0-01` `probe_boot`（35 PASS） | 探针 | 0.5 | ✅ Phase 4 |
| — | `S0-02` `probe_forest_seed`＋`forest_golden.json`（5 PASS） | 探针 | 0.5 | ✅ Phase 4 |
| 1 | `S0-07` 公开面快照 `face_snapshot.txt` | 探针 | 0.5 | ✅ `0fd82bc` |
| 2 | `S0-08` `probe_hero_anim` | 探针 | 0.5 | ✅ `8ff0d03` |
| 3 | `S0-09` `probe_enemy_sheets` | 探针 | 0.5 | ✅ `21bca2a` |
| 4 | `S0-10` `probe_talent_panel` | 探针 | 0.5 | ✅ `73cd0b7` |
| 5 | `S0-11` `probe_perf` | 探针 | 0.5 | ✅ `56c75a9` |
| 6 | `S0-12` `probe_draw`（G-1） | 探针 | 0.5 | ✅ `998d95f`（此提交误删 `scripts/sprite_stack.gd`，已由 `fc27ebc` 恢复，D-07） |
| 7 | `S0-13` 50 seed 覆盖度（G-11） | 探针 | 0.25 | ✅ `b86452e` |
| 8 | `S0-06` 模态 gate 补锁（债-09 第二半 + R-UX-3） | 代码 | 0.25 | ✅ `194e60b` |
| 9 | `S0-04` E-9（dead 截可播帧数，**不改 hframes**） | 代码 | 0.25 | ✅ `f54a7d2` |
| 10 | `S0-05` E-10（`Fx.flash_node()` / `Fx.flash_scale`） | 代码 | 0.5 | ✅ `8caabe1`（probe_flash 29/0；face_snapshot +7/−0） |
| 11 | `S0-03` `main_campaign._reset_run_state()` 抽取 | 代码 | 0.5 | ✅ `51af9c1`（probe_reset_run_state 32/0） |
| 12 | `S0-14` HUD 指标守衛（`hud.is_pointer_over_ui()`，U-1） | 代码 | 0.25 | ✅ `6a82e63`（probe_hud_pointer 15/0；face_snapshot +3/−0） |
| | **合计** | | **≈ 5.0 人日** | 留 buffer 到 1 周 |

> **口径（12 支 Story ↔ 13 支探针）**：`probe_flash`／`probe_reset_run_state`／`probe_hud_pointer` 分别是 `S0-05`／`S0-03`／`S0-14` 随 Story 一起交付的探针（各含于该 Story 的提交里）；`probe_boot`／`probe_forest_seed` 是 Phase 4 既有 2 支；S0-06 由 `probe_modal_gate` 守门（`e0d9330` 后 24 条断言）。合计 **13 支 · 194 条断言**。
>
> **本期追加（Sprint-1 内，独立提交）**：`07230f9` `acceptance_probe` 适应 L4 白名单（先选卡再开面板 + 卡片开启时 I/K 无效断言，30/0/2 → 34/0/2）；`5d0d627` `tools/probes/README.md`（13 支速查表、绿的定义、噪声白名单、素材重跑顺序）；`ac32ea9` 美术 P0 批次（14 档元素图标 + Boss 血条改色）；`a5c28dc` pixel-grove 补充道具 15 件（边界外批次，已另行登记，不属 12 支）；`de55e47`／`fcddb30`／`31ae6ab` QA 文档；`120f8e8` 设计/美术/架构文档定稿；`fc27ebc` 恢复 `scripts/sprite_stack.gd`（D-07）。

**Sprint-1 明确不做**：任何 EPIC-3 拆分；任何 M7 结账（Sprint-2 起）；`hero_roster`（Sprint-2 首卡，BLK-2）；任何 `assets/` 像素替换（美术侧并行 P0 卡见 §5）。

**每支 Story 的硬规则**：一 Story 一提交；提交前该 Story 对应的探针必须绿；不得顺手夹带行为改动（I-26）。

## 3. 本期裁定汇总（已定稿，写入各文档）

| # | 裁定 | 结论 | 落点 |
|---:|---|---|---|
| R-UX-2 | 前两波金币不足最低价商品 | **A：接受 + 空状态文案引导**（不改任何数值） | `04-ux-spec.md` §6.6、`economy-shop.md`（R-UX-5 授权改 2 句措辞） |
| R-UX-3 | L4（卡/事件/结算）期间战斗输入 | **全封**（白名单 6 键：`1`–`4` / 空格 / Esc；v1.1 已删去误植的 `=`，D-03） | `04-ux-spec.md` §1.5 → `S0-06` |
| R-UX-4 | 商店单击即买 | **维持**不设二次确认 | `04-ux-spec.md` §6 |
| R-UX-5 | `economy-shop.md` 两句模态措辞 | **授权 design-strategist 改** | 同文件 |
| A-3 | idle 重复半幅截 4 帧 | **否决**：8 帧 md5 全同＝静帧；截帧零变化。`debt-idle-cycle` 关为「非问题」，真解 = P2 重製 4 帧呼吸 | `04-asset-spec.md` §3；工程改记债 |
| R-2 | attack / attack_wave 逐字节相同 | **a：併回一套**（0.25d，省 8 档）；attack_wave 专属动作列 P2 | `04-asset-spec.md` §3/§4 |
| R-8 | 元素图标两层 vs 单层 | **两层 14 档**（底板 + glyph，符号固定 `#E4ECEF`） | `04-asset-spec.md` §1 |
| R-1 / R-3 | `02-art-bible-v2.md` 两处旧句 | **授权回改**：E-9 改为「截可播帧数、hframes 留 8」；撤销「walk SW 派生」backlog | `02-art-bible-v2.md` §8.5/§8.8 |
| R-4 | 元素图标签号色 | 采 **A 案**（`#E4ECEF` 固定，LUT 不必为图标另出图） | `03-accessibility-spec.md` v1.1 已写 |

## 4. 角色分工与门控（Phase 5 冲刺循环）

| 角色 | Sprint-1 职责 | 交付 |
|---|---|---|
| **engineering-lead** | 按 §2 顺序执行 12 支 Story；一 Story 一提交；每步跑探针 | 11 支新 Story 提交 + 探针实跑输出 + BLK-1 关闭证据（6 探针齐 + `face_snapshot` + `tools/probes/README.md`） |
| **quality-lead** | 写 Sprint-1 QA 计划与烟雾测试；独立复跑 6 支探针并存证；维护回归基线 | `docs/studio/05-sprint-01-qa.md`、烟雾测试清单、独立复跑记录 |
| **design-strategist** | 设计评审与范围检查：R-UX-2 空状态文案、R-UX-5 措辞对齐、`04-ux-spec.md` 定稿 | 文档更新 + 设计评审签署（PASS/CONCERNS） |
| **art-director** | 文档收尾（R-1/R-3/R-8/R-2）＋ **P0 美术卡并行**：A-1 元素图标 14 档（程序化自绘，2.0d）、A-2 boss 血条改色（0.25d） | `assets/ui/icon_elem_*` 14 档 + `bar_fill_boss.png` 改色 + 登记/验收 |
| **主理人** | 汇编本节计划、门控判定、跨成员一致性检查、向用户汇报 | 本文件 + 冲刺收尾回顾 |

**冲刺中门控**：每个工程 Story 提交后，quality-lead 独立复跑对应探针（不得只看工程自报）；每支探针产出必须写进 QA 记录。

**冲刺出口门控（Sprint-1 EXIT，全部满足才进 Sprint-2）**：
1. `S0-01`~`S0-13` 探针全部 `--headless` 退出 0、`fail=0`；`forest_golden.json` 与 `face_snapshot.txt` 已入库；`tools/probes/README.md` 写明跑法与「绿」的定义 → **BLK-1 关闭**；
2. `S0-03` / `S0-04` / `S0-05` / `S0-06` / `S0-14` 五个代码 Story 各有探针守门且绿；
3. quality-lead 独立复跑与 design-strategist 设计评审双双 PASS（或 CONCERNS 经用户书面豁免）；
4. `godot --headless --path . --quit` 无新增 SCRIPT ERROR；`python tools/audit_project.py` 无新增孤立脚本；
5. Git 工作区干净（除明确标注的未纳入项）。

## 5. 并行美术 P0 卡（不占工程 Story，独立提交）

| 卡 | 内容 | 估时 | 阻塞关系 | 门禁 |
|---|---|---:|---|---|
| A-1 | 7 元素图标 14 档（`icon_elem_*.png` + `_glyph`）：72×72、≤32 色、alpha 二值、符号 `#E4ECEF`、底板 `#17212B`、描边 `#9FB3C8`；建议 `tools/gen_ui_icons.py` 程序化自绘（授权自有，不新增红线） | 2.0d | 阻断 S2/S3（色盲三重编码） | 三件套 + 登记行 + `assets/ui/manifest.json` 条目 |
| A-2 | `bar_fill_boss.png` 改色（`#9A78B8` / `#5B466F` / 保留 `#E89E7C`，位置 alpha 不动），备份入 `_archive/2026-12-25_boss-bar/` | 0.25d | S12/AC-27 硬依赖（工程侧另建 `_boss_bar`） | 改前改后色票图；引用待工程接上后补实机图 |

## 6. 已知风险与缓解

| 风险 | 影响 | 缓解 |
|---|---|---|
| 探针在 headless 下行为未知（G-1：`Control._draw()` 是否被呼叫） | 可能改写 ADR-005 D-2 的实现方案（方案 A vs B 工作量差 ~50%） | `S0-12` 排在第 6 位，尽早定论；探针必须自报 `DRAW_CALLED`/`SKIP`，不许伪绿 |
| `S0-05` E-10 改 3 处闪光实现时有回归风险 | 受击反馈失效 | 探针断言 `flash_scale=0` 时 modulate 恒白且不建 tween；`probe_hero_anim` 守门 |
| 工程与美术并行改 `assets/` 与 `scripts/` | 互相覆盖 | 本期工程 Story 不改 `assets/`；美术卡不改 `scripts/`；冲突文件清单在冲刺评审逐项对 |
| 工作区出现新的本机临时目录（`.tmp_eval/`） | 误入版本控制 | 工程在 Sprint-1 首个提交补 `.gitignore` 规则 |
| BLK-2（`hero_roster`）仍开 → H1 48 表继续禁入 `assets/sprites/` | H1 素材完工后无处可放 | Sprint-2 首卡 `S1-01`/`S1-03`；Sprint-1 内 art-director 只做 H0 图标与血条，不做 H1 |

## 7. 下一步（Sprint-2 预告，不在本期执行）

1. `S1-01` + `S1-03` → 关闭 BLK-2（`hero_roster`、`format_version=2`、`_atlas_path` 去硬编）；
2. `EPIC-3` 步 1–4（enemy / hero / talent_panel 拆分，受 Sprint-1 探针守门）；
3. `EPIC-4` 的 `S4-01`~`S4-03`（`crystal_active` 数据与状态机，Sprint-1 已解锁）；
4. `S2-01` 素材清单生成器（EPIC-2，与 EPIC-1 并行）。
