# Sprint-1「治理地基」· 冲刺出口记录（EXIT）

- 日期：2026-12-24　·　主理人（team-lead）汇编　·　冲刺周期：1 天（原估 1 周，12 支 Story ≈ 5.0 人日）
- 范围：`05-sprint-01-plan.md` §2 的 12 支 Story（`S0-03`~`S0-14`）＋ 并行美术 P0 卡 A-1／A-2
- 本文件是 Sprint-1 的**唯一关闭记录**：门控判定、交付清单、遗留、过程回顾、Sprint-2 派发建议。
- 证据源：`05-sprint-01-qa.md`（QA 独立复跑，判定 PASS）、`05-sprint-01-design-review.md` v2.2（设计评审，终值 PASS）、`tools/probes/README.md`（跑法与「绿」的定义）。

---

## 1. 判定

> **Sprint-1 EXIT = PASS（无条件）**　·　**BLK-1（测试基线为零）关闭**　·　红项 0、未关闭阻断 0、设计/QA 双签 PASS。

| 维度 | 结论 | 依据 |
|---|---|---|
| 12 支 Story | **12/12 完成**，每支一提交 | `05-sprint-01-plan.md` §2 状态表（逐列挂 hash） |
| 13 支探针 | **全绿**：exit 0 ＋ `RESULT fail=0`，合计 **194 条断言** | QA §10.5（`HEAD=5d0d627`）＋ §10.7（`e0d9330` 后 `probe_modal_gate` 24/0）；主理人独立串行复跑 13/13 一致 |
| 回归链 | `acceptance_probe` 34/0/2、`forest_smoke` 64/0、`skill_cast_probe` q/e/r=true、`--quit` exit 0 且 `SCRIPT ERROR` 0 | QA §10.5；主理人 `--quit` 复跑 0 错 |
| 静态审计 | `audit_project.py`：脚本 64，**孤立 1（仅 `scripts/sprite_stack.gd`，既有裁定保留）** | 主理人实跑；QA §10.5 #18 |
| 双签 | QA = **PASS（C-1 已关闭）**；设计 = **PASS（终值，无条件）** | `05-sprint-01-qa.md` §10.6／§10.7（锚点 `HEAD=3862b0f`，`ceb4651`→`3862b0f`→`12e6cf8`）；`05-sprint-01-design-review.md` v2.2 §1／§6 |

> **QA 独立复跑结论（原文口径）**：13 支探针 194 条断言 ＋ 回归链 `acceptance_probe 34/0/2`、`forest_smoke 64/0`、`skill_cast q/e/r=true`、`--quit` 0 错，全绿；判定 **PASS**，`C-1` 已关闭；锚点 `HEAD=3862b0f`。
>
> **〔勘誤 2026-12-24 · Sprint-2 QA 複跑發現 · Q-14〕** 本節「194 條斷言」為記帳筆誤，按逐支相加實為 **196**（35+5+2+16+10+12+6+3+24+29+32+15+7）；原文數字不改，詳見 `05-sprint-01-qa.md` v1.4 勘誤注（4 行純新增、0 刪改，`c0604ac`）與 `06-sprint-02-qa.md` Q-14。Sprint-1 結論（13 支全綠、判定 PASS）不變；Sprint-2 同口徑重算 **196 + 20 + 6 = 222**（`06-sprint-02-qa.md` §6.1，錨點 `0b7741d`）。

---

## 2. 出口门控 5 条（`05-sprint-01-plan.md` §4）

| # | 门控 | 结果 | 证据 |
|---:|---|---|---|
| 1 | `S0-01`~`S0-13` 探针全绿、`forest_golden.json`／`face_snapshot.txt` 入库、`tools/probes/README.md` 写明跑法与「绿」的定义 → **BLK-1 关闭** | ✅ | 13 支探针；`forest_golden.json`（5 seed×6 数组 SHA-256）、`face_snapshot.txt`（64 档 · 1308 行）、`talent_panel_golden.json`、`probe_perf.json`；README `5d0d627`（速查表、绿 5 条、W1~W5 噪声白名单、`--write` 注意、§5 素材重跑顺序、禁止并发跑） |
| 2 | `S0-03`／`S0-04`／`S0-05`／`S0-06`／`S0-14` 五个代码 Story 各有探针守门且绿 | ✅ 5/5 | `probe_reset_run_state` 32/0（`51af9c1`）、`probe_hero_anim` 16/0（`f54a7d2`）、`probe_flash` 29/0（`8caabe1`）、`probe_modal_gate` 24/0（`194e60b`＋`e0d9330`）、`probe_hud_pointer` 15/0（`6a82e63`） |
| 3 | quality-lead 独立复跑 PASS ＋ design-strategist 设计评审 PASS | ✅ | QA §10.6「PASS（C-1 已关闭，最终）」；设计评审 v2.2 §6.1「PASS（最终）· 无遗留」；唯一 CONCERNS `C-1` 已由 `e0d9330` 在 Sprint-1 内关闭 |
| 4 | `godot --headless --path . --quit` 无新增 `SCRIPT ERROR`；`audit_project.py` 无新增孤立脚本 | ✅ | `--quit` exit 0、`SCRIPT ERROR` 0、连 `det == 0` 也为 0；审计孤立恒为 1（`scripts/sprite_stack.gd`，`fc27ebc` 恢复后的既有裁定） |
| 5 | Git 工作区干净（除明确标注的未纳入项） | ✅ | 最终 HEAD 下工作区无未提交改动；边界外批次（美术 P0 `ac32ea9`、pixel-grove `a5c28dc`）均已登记并单独提交；10 个 `.uid` 随 `49e43ca` 入库 |

---

## 3. 交付清单（按 Story 顺序；一 Story 一提交）

| # | Story | commit | 探针 / 守门 | 关键结果 |
|---:|---|---|---|---|
| 1 | `S0-07` 公开面快照 | `0fd82bc` | `probe_face_snapshot` | `pass=2 fail=0`；`face_snapshot.txt` 64 档 · 1308 行（后经 S0-05 `+7/−0`、S0-14 `+3/−0`） |
| 2 | `S0-08` `probe_hero_anim` | `8ff0d03` | 自身 | `pass=16 fail=0` |
| 3 | `S0-09` `probe_enemy_sheets` | `21bca2a` | 自身 | `pass=10 fail=0` |
| 4 | `S0-10` `probe_talent_panel` | `73cd0b7` | 自身 | `pass=12 fail=0`；连跑 2 次输出 diff 为空 |
| 5 | `S0-11` `probe_perf` | `56c75a9` | 自身 | `pass=6 fail=0`；median 6.88~6.90ms vs 黄金 6.89ms（偏离 ≤0.2%） |
| 6 | `S0-12` `probe_draw`（**G-1 结案**） | `998d95f` | 自身 | `DRAW_CALLED · HELPER_OK`（`_draw calls=2 · helper calls=2`）→ ADR-005 方案 A 成立；**此提交曾误删 `scripts/sprite_stack.gd`，已由 `fc27ebc` 恢复（D-07）** |
| 7 | `S0-13` 50 seed 覆盖度（**G-11**） | `b86452e` | 自身 | `pass=7 fail=0`；50 seeds → unique=50 / fallback=0 / invalid=0 |
| 8 | `S0-06` 模态锁唯一判定点 ＋ L4 全封（债-09 第二半／R-UX-3） | `194e60b` | `probe_modal_gate` | 22 → **24**/0：`modal_lock_layer()` 唯一层名、`skill_runtime.cast()` 吃闸且不扣充能、`Q/E/R/F/G/V/I/K/H` 全封、白名单 6 键（`1`~`4`／空格／Esc）实打放行、`shop_panel` 预接 |
| 9 | `S0-04` E-9（dead 截可播帧数，**不改 `hframes`**） | `f54a7d2` | `probe_hero_anim` | `ACTION_PLAY_FRAMES dead=4`，16/0 |
| 10 | `S0-05` E-10（闪光收敛） | `8caabe1` | `probe_flash` | 29/0：峰值只看 `Fx.flash_scale`、`flash_scale=0` 不建 tween、0.33s 同节点节流、`hero.gd` hurt 期间短路防二次提亮、`HeroRig.flash()` 签名保留薄转发；face_snapshot `+7/−0` |
| 11 | `S0-03` `_reset_run_state()` | `51af9c1` | `probe_reset_run_state` | 32/0：`begin_run()`／`on_theme_chosen()` 只调它；M7 `cd_left`／M9 `run_boost` 留具名 TODO 钩子（D-02） |
| 12 | `S0-14` HUD 指标守卫（U-1／U-9 前半） | `6a82e63` | `probe_hud_pointer` | 15/0：headless 真打左键（`Input.parse_input_event`）验证「指针在 HUD 上不挥刀、移出后照打」；`hud.is_pointer_over_ui()`／`set_pointer_override()`；face_snapshot `+3/−0` |

### 3.1 配套提交（不占 Story 编号）

| commit | 内容 |
|---|---|
| `2105c15` | `.gitignore` 加 `.tmp_eval/` |
| `fc27ebc` | 恢复 `scripts/sprite_stack.gd`（`998d95f` 误删；D-07） |
| `07230f9` | `acceptance_probe` 适应 L4 白名单：先选卡再开面板 ＋ 卡片开启时 `I`/`K` 无效、按 `1` 选卡 —— 30/0/2 → **34/0/2**（闭合 QA R13） |
| `e0d9330` | `probe_modal_gate` ＋2 条：卡片开着时 `Esc` 仍可暂停（且再按恢复）、`空格` 不開波 —— **关闭 C-1**（22 → 24） |
| `04fa1ed`／`5d0d627` | `tools/probes/README.md`（速查表含 22→24、绿 5 条、W1~W5、`--write`、§5 素材重跑顺序） |
| `ac32ea9` | **美术 P0（A-1／A-2）**：元素图标 14 档（底板 7 ＋ `_glyph` 7，72×72、alpha 二值、≤3 色）、`bar_fill_boss.png` 改色（`#9A78B8`／`#5B466F`／保留 `#E89E7C`）、`tools/gen_ui_icons.py`／`recolor_boss_bar.py` |
| `a5c28dc` | **边界外批次**：pixel-grove 补充道具 15 件（CC0 1.0，15/15 已接线；`stone_bridge` 安全边 = 主理人裁定①书面例外）＋ `tools/pixel_grove_props/` 可重建管线（`--verify` 15/15 byte-identical）＋ 登记／清单 |
| `de55e47`／`fcddb30`／`31ae6ab`／`ceb4651`／`3862b0f`／`12e6cf8` | `05-sprint-01-qa.md`（QA 计划、92 条用例、第一批复跑、最终复跑 PASS、C-1 核验、S0-14 落地实况 §3.12） |
| `120f8e8`／`fbef808` | 设计／美术／架构文档定稿；EXIT 双签通过（QA PASS、设计 PASS、新卡 S7-10／S7-11／S2-07）；`300abd6` 设计评审 v2.2（引 QA §10.6／§10.7 锚点 `3862b0f`）＋ 本 EXIT 记录；G-1 写入 `ADR-005` §8 与 `03-architecture.md` §10／§13 |
| `49e43ca` | 10 个脚本 `.uid`（3 新探针 ＋ 7 旧工具） |

---

## 4. 本冲刺关闭／推进的既有事项

1. **BLK-1 关闭**：从「0/6 探针」到「**13 支探针 · 194 条断言** ＋ 公开面快照 ＋ 3 份黄金档 ＋ README（跑法与绿的定义）」，验收第一次真正可跑、可复现。
2. **债-09 第二半 ＋ R-UX-3**（S0-06）：模态锁收成唯一判定点 `modal_lock_layer()`；L4 白名单 6 键（含 `Esc`／空格被 `e0d9330` 实测锁住）。
3. **E-9／E-10／U-1／`_reset_run_state`** 四支代码债落地；E-10 顺带把 3 份闪光实现收敛成 1 个入口 `Fx.flash_node()`，为 S7-02（`Fx.flash_scale = Access.flash_scale()`）预埋 choke point。
4. **G-1 验证**：`probe_draw` 实测 `DRAW_CALLED · HELPER_OK` → ADR-005 方案 A 成立、退路方案 B 不启用；`S3-09` 可按 D-2 拆 4 档并只重绘变动层（已写入 ADR-005 §8 G-1／G-3、`03-architecture.md` §10／§13）。
5. **G-11**：50 seed 覆盖度钉死（唯一 50／fallback 0／invalid 0）。
6. **美术 P0**：14 档元素图标与 Boss 血条改色入库（A-1／A-2 关闭；实机合成图待 S2／S3／S12 挂载后补）。
7. **文档收口**：可访问性规格 v1.2（AC-04/05 编号纠正、I-05 现况注）、美术圣经 v2.3（G-8 对齐裁定②）、资产规格 v1.1、UX 规格 1.1、史诗 72 支（含 Sprint-2 新卡 3 张）。

---

## 5. 遗留（全部不阻断，逐条有去向）

| # | 项 | 性质 | 去向 |
|---:|---|---|---|
| 1 | `det == 0` ×16 每次载入 `main.tscn`（W1 噪声，**会掩盖真错**） | 技术债 `DEBT-det0` | Sprint-2 小卡（零缩放 `Transform2D` 源头清查） |
| 2 | `probe_hud_pointer` 对照断言对时序／负载敏感（并发时偶发 14/1，单跑 3/3 绿） | 探针健壮性 | Sprint-2 改「轮询等物理帧」；README §3 第 7 条已记 |
| 3 | `probe_perf` 的 p90／p99／max 受并发影响，不当门槛（median 稳） | 口径 | QA §1.4／§10.5 注已写 |
| 4 | 字体档：`FONT_FILES` 指 `.ttf`、`assets/fonts/` 只有 Noto、`fetch_fonts.py` 落 `.otf` → 长期静默降级 Noto | **已裁定 ②**（不启用像素 UI 文字、把降级写明） | Sprint-2 `S7-11`（先于 `S7-10`） |
| 5 | `AC-UX-08`／`AC-04`（HUD 字号 ≥16）零 Story 承接 | 已出卡 | Sprint-2 `S7-10`（前置 `S7-11` ＋ `S3-05/06/09`；`tools/scan_font_sizes.py` 待补，归工程/CI） |
| 6 | `gen_pixel_ui.py` 重跑会整体重写 manifest 并还原 Boss 血条旧色 | 已知坑 | Sprint-2 `S2-07`；之前重跑顺序见 README §5 |
| 7 | `assets/terrain/manifest.json` 的 `objects` 仍 21 件（新增 15 件只活在 `forest_battlefield.gd` 两张表与 `asset_specs.json`） | 数据口径 | Sprint-2 小项（运行无影响） |
| 8 | 7 条发布红线全开：G-9（H0 凭据）、G-1（森林敌人 40 表等）、G-2（crystal/tower/barracks/mob/fx）、G-7（terrain 原 21 件 Doubao 授权）、G-5（wolf 条款）、G-6（ChatGPT 插画商用条款）、G-10（stacking 仅补登记） | 发布前置，**不阻 Phase 5** | 各归属 Sprint（授权补齐与资产收口） |
| 9 | 设计侧未闭环的验证类项：真人键鼠手感、多种子 N≥20 胜率、R4W12 终局首領可击倒性 VERIFY、可见全屏帧率 | 验证缺口 | Sprint-2／3 随功能落地补 |

---

## 6. 过程回顾（做得好的 / 出过的错）

**做得好的**
- 「一 Story 一提交 ＋ 提交前该 Story 探针必须绿」守住了；12 支 Story 的 hash 能与 `plan §2`、QA §6、设计评审 §6.4 三处逐列对账。
- **独立双签真的抓到了东西**：QA 第一批复跑抓出 2 条真红（`face_snapshot` 未随 S0-05 重录、`acceptance_probe` 被 L4 白名单正确拦下却未改用例），设计评审抓出 D-01／D-02 的 DoD 措辞与 7 键 `=` 误植的 4 处残留——都不是靠自报能发现的。
- G-1 排在第 6 位提前定论，避免了 ADR-005 方案 A/B 的返工风险。
- 「绿」的定义被写成可执行口径（exit 0 ＋ `fail=0` ＋ 无 SCRIPT ERROR ＋ 引擎噪声白名单 W1~W5 逐条计数），并发假红也被实测并纪律化。

**出过的错（都已修，且写进制度）**
1. `998d95f`（探针提交）误删 `scripts/sprite_stack.gd`（D-07）→ 探针类 Story 提交必须只 `git add` 自己的文件；`fc27ebc` 已恢复。
2. S0-05 首次提交标题带 `@` 前缀 → 已 amend 为 `8caabe1`；**重写历史要通知对账方按当前 `git log` 为准**（QA／设计已按新 hash 对过）。
3. `art-bible` 授权「改 2 处」实改 6 处（同源多处同改）——主理人复核接受，不回滚。
4. `probe_flash` 首版把注释行算成 `Fx.flash_node(` 调用而假红 → 扫源码断言先剥注释（README §3 第 5 条）。
5. `gen_pixel_ui.py` 覆盖 manifest／血条改色的静默坑 → README §5 重跑顺序 ＋ 登记注 ＋ `S2-07` 根治。
6. 字体档 `.ttf`/`.otf` 对不上、长期静默降级 → 纯静态读码发现不了，靠「实测存在性」才抓到；已裁定 ② 并立 `S7-11`。
7. 并发跑探针造成假红（coverage 静默 exit 1、hud_pointer 14/1）→ 「逐支串行、跑前查 `tasklist`」写进 QA §1.4 与 README §2.2。

---

## 7. Sprint-2 派发建议（待用户签字后开工）

**Wave 1 —— 解阻与治理债（推荐作为 Sprint-2 主体）**
1. `S1-01` `hero_roster[theme_id] → hero_id` 落地 → `S1-03` `hero.gd::_atlas_path()` 改走 `hero_id` → **关闭 BLK-2**（H1 48 表解禁入库）。
2. `S2-07` `gen_pixel_ui.py` 合并式 manifest ＋ 覆盖守卫（0.25d，无依赖）。
3. `S7-11` 字体档（已裁定 ②；0.25d，先于 `S7-10`）。
4. 治理债三小项：`DEBT-det0`、`probe_hud_pointer` 轮询化、`assets/terrain/manifest.json` objects 口径补齐。

**Wave 2 —— 拆分与两个功能首个切片**
5. `EPIC-3` 步 1–4（`S3-01`~`S3-04`：`enemy`／`hero`／`talent_panel` 拆分，全部受 13 支探针守门）；`S3-05`／`S3-06`／`S3-09`（`talent_chart` 三档，G-1 已成立）视余量接续。
6. `EPIC-4` `S4-01`~`S4-03`（`crystal_active` 数据与状态机；前置 `S0-03`／`S0-06` 已落地）。
7. `EPIC-5` `S5-01`~`S5-03`（商店面板 ＋ gate；前置 `S0-06`／`S0-14` 已落地）。

**Wave 3 —— 可访问性与退役**
8. `EPIC-7` `S7-01`（`Access` autoload）→ `S7-02`~`S7-09`；`S7-10`（字号清理，需 `S7-11` ＋ `S3-05/06/09`）。
9. `EPIC-6` 旧星盘退役（需 `EPIC-3` 的 `talent_panel` 拆分之后）。
10. `EPIC-2` `S2-01`~`S2-06`（素材清单校验链）。

**并行美术**：H1 的 48 表按 `hero_id` 命名备料（BLK-2 关闭后入库）；P1／P2 backlog；Boss 血条与图标的实机合成图（待 S2／S3／S12 挂载）。

---

## 8. 签字点

- Sprint-1 EXIT：**PASS**（本文件 §1）。QA 与设计评审各自的判定均为 advisory，最终放行由用户确认。
- Sprint-2 是否按 §7 Wave 1 立即开工（推荐）；若同意，仍沿用「一 Story 一提交 ＋ 探针守门 ＋ 独立双签」的冲刺纪律。
