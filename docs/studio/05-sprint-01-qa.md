# Sprint-1 · QA 计划与回归基线（05-sprint-01-qa）

- 文件编号：`SPRINT1-QA` / `docs/studio/05-sprint-01-qa.md`
- 撰写：严守真（quality-lead）　·　日期：2026-12-24
- 口径来源：`05-sprint-01-plan.md`（主理人汇编，**唯一执行口径**）／`04-epics-stories.md`（Story DoD）／`03-architecture-review.md`（BLK 判据、C-01~C-19）／`03-architecture.md`／`05-sprint-01-design-review.md`（D-01~D-07）／`04-ux-spec.md`（AC-UX-01~12）／`04-asset-spec.md`
- 引擎：Godot **4.7.2.stable.official.ed1daf0bf**（`godot.cmd --headless --path "D:/超級混亂"`）
- 本文件性质：**测试策略 + 回归基线 + 逐 Story 用例 + 烟雾清单 + 出口门控核对表**。
  门控判定是**建议性（advisory）**——我出判定与证据，最终放行由用户决定；发布签字属人工审批动作。
- 基线锚点（§2）：实跑快照 **2026-12-24 16:41–16:57（CST）**，起点 `HEAD=2105c15`（工作区干净，仅 2 份未跟踪文档），窗口内工程侧连续落 9 条提交（`0fd82bc`…`f54a7d2`，见 §2.7）。
- 第一批独立复跑锚点（§10.1–10.3）：**17:08–17:12（CST）**，`HEAD=ac32ea9`（已含 S0-01~S0-04、S0-06~S0-13、美术 A-1/A-2）＋工作区 S0-05 在制品。
- 第二批独立复跑锚点（§10.4）：**17:19–17:20（CST）**，`HEAD=fcddb30`（含 `8caabe1` S0-05、`07230f9` acceptance 修复）。
- **最终全量独立复跑锚点（§10.5）**：**17:24–17:27（CST）**，`HEAD=5d0d627`（13 支探针 + 回归链 + L0 一次跑完，**全绿**）；`a5c28dc`（pixel-grove 道具 15 件，动了 `forest_map.json`）在其后入库 → **17:42–17:45 在 `a5c28dc` 上复跑确认 13/13 再次全绿、逐支同值**（§10.5.1）。
- 修订：**v1.1（17:13）** —— 按主理人 17:10 的修正把「绿」的定义改为 5 条并加入**引擎噪声白名单 W1~W4**（§1.2/§1.2.1）；把 `audit_project.py` 的孤立脚本基线由 0 **更正为 1**（§2.3，先前那次测量落在 `998d95f` 误删该文件的窗口里）；补 §10 第一批独立复跑（含 2 条红）。
- 修订：**v1.2（17:45）** —— 补**第二批**（§10.4，R13/R14 双绿）与**最终全量复跑**（§10.5，13 支 + 回归链 + L0 全绿）；§5 门控 **27 个勾选项全部打好**（5 条门控逐条给结论）；R1/R3/R6/R13/R14/R17/R19 标已解，新增 **R18 = C-1**（唯一遗留 CONCERNS）、**R20**（并发敏感断言）；§1.4 新增**并发禁令**（同一工作区禁止并发跑探针 → 并发假红记 FLAKY）；最终判定由「FAIL（2 红）」→ **CONCERNS（非阻塞，建议放行）**。
- 修订：**v1.3（17:48）** —— **C-1 已关闭**（`e0d9330` probe_modal_gate 22→**24**，`04fa1ed` README 同步）；我在 **`HEAD=3862b0f`** 串行独占复跑 13 支（**194 条断言全过**）+ 回归链 + `--quit`，**最终判定 CONCERNS → PASS**（§0、§10.6、§10.7；§7 R18 标已关闭）；三条 Sprint-2 记录保留（`DEBT-det0`／`p90/p99` 不当门槛／`probe_hud_pointer` 对照组 FLAKY-SENSITIVE）。
- 修订：**v1.4（Sprint-2 Wave 1 独立复跑后 · 勘误，只加不改，2026-12-24 18:5x）** —— 本文 §0／§10.6／§10.7 写的「**194 条**」是**记账笔误**：按本文自己列的逐支数字相加实为 **196 条**（35+5+2+16+10+12+6+3+24+29+32+15+7 = **196**）。**本文不改动任何既有数字**（原文保留），只在 §0 加一条〔勘误 v1.4〕说明；主理人已批准（并同步在 `06-sprint-02-exit.md`／`05-sprint-01-exit.md` 记脚注）。交叉引用见 `06-sprint-02-qa.md` §0／§2.1／§7 Q-14。
- **每条记录都带命令、退出码、关键输出行与时间**；没有亲手跑过的数字不写「实测」。

---

## 0. 一句话结论（给主理人）

> ## ✅ **最终判定：PASS（C-1 已关闭）** —— 红项 0、CONCERNS 0。签字仍归主理人/用户。
>
> **判定锚点：`HEAD=3862b0f`**（含 `e0d9330` probe_modal_gate +2 条 = 关 C-1、`04fa1ed` README 22→24、`a5c28dc` pixel-grove 道具）。
> **最终全量复跑（17:46:50–17:47:43 · 串行 · 跑前 `tasklist | grep -i godot` 无输出）**：**13 支探针全 `exit 0`、`fail=0`**，断言合计 **194 条**（boot 35 / seed 5 / face 2 / hero 16 / sheets 10 / panel 12 / perf 6 / draw 3 / gate **24** / flash 29 / reset 32 / hud_pointer 15 / coverage 7）；`probe_perf` `frames=600 median=6.90ms mean=6.87 p90=7.70 p99=8.30 max=8.73`（golden 6.89，偏 0.1%）；回归链 `acceptance_probe` **PASS=34 FAIL=0 SKIP=2**、`forest_smoke` **64/0**、`skill_cast` **q/e/r=true**；`--quit` 退出 0 / **`SCRIPT ERROR` = 0**；`audit_project.py` **脚本 64 / 孤立 1**（仅既有的 `scripts/sprite_stack.gd`）；`tasklist` **无残留**；`forest_seed_coverage.json` 已还原。
> **三条锚点的结论一致**：`5d0d627`（17:24，192 条）→ `a5c28dc`（17:42，192 条，逐支同值；`forest_map.json` 改动**未**改黄金 md5）→ `3862b0f`（17:46，**194 条**，多出 C-1 的 2 条）。**没有任何一次出现非并发红。**
> ⚠️ **〔勘误 v1.4 · 只加不改〕「194 条」应为 196 条** —— 上面「断言合计 **194 条**」与其括号内的逐支数字**对不上**：35(boot)+5(seed)+2(face)+16(hero)+10(sheets)+12(panel)+6(perf)+3(draw)+24(gate)+29(flash)+32(reset)+15(hud_pointer)+7(coverage) = **196**。**结论不变**（13 支全绿、逐支数字不变）；只是加总写错了 2。Sprint-2 Wave 1 我用同口径重算并实测：**196 + 20（`probe_hero_roster`）+ 6（`probe_hero_anim` 16→22）= 222 条**（`06-sprint-02-qa.md` §6.1，锚点 `0b7741d`），**逐支与 Sprint-1 一致 → 无回归**。**本文原文数字一律保留不改**。
> **门控 5 条**：门控 1 ✅（探针全绿；BLK-1 四判据全满足 → **建议关闭**）／门控 2 ✅（5 支代码 Story 各有探针，同一次复跑内全绿）／门控 3 ✅ **QA = PASS ／ 设计 = PASS（待 design-strategist 终稿入库）** ／门控 4 ✅（`--quit` 0 错、无新增孤立脚本）／门控 5 ⚠️（`tools/probes/` 干净；只差主理人提交 docs 与 7 个 `.uid`）。
> **第一批 2 条红已全部闭合**：`probe_face_snapshot` 1/1 → **2/0**（`8caabe1` +7/-0；`6a82e63` +3/-0）【R14 ✅】；`acceptance_probe` 28/2 → **34/0/2**（`07230f9` 补「先选卡」+ 4 条新断言）【R13 ✅】。R1（S0-03 无探针）→ `probe_reset_run_state` **32/0** ✅；R3（S0-14 headless 造不出鼠标）→ `probe_hud_pointer` **15/0**（`set_pointer_override` + `parse_input_event` + 对照组）✅；`tools/probes/README.md` 已入库并逐条复核（13/13 期望数字相符）✅。
> **C-1 已关闭（`e0d9330`，Sprint-1 内）**：`probe_modal_gate` 22 → **24**，新增 `卡片開著時 Esc 仍可暫停（time_scale 1→0），再按一次恢復 0→1（白名單放行，C-1）` 与 `卡片開著時 空格不開波（state 仍 PREP=0、cards 仍 visible，C-1）`；我独占复跑 **24/0**、退出 0、噪声仍 W1 16 + W2 11 + W4 2。→ §7 R18 标「已关闭（Sprint-1 内）」。
> **并发干扰（如实记，已记 FLAKY 不是 FAIL）**：主理人与我的批次撞车那次，`probe_forest_seed_coverage` exit 1（**无 FAIL 行**）、`probe_hud_pointer` 14/1（对照组 `_attack_cd` 仍 `0.0`）；**串行单独重跑**后 3×15/0、7/0 —— 已写进 §1.4 禁令（**跑前 `tasklist | grep -i godot` 必须无输出、串行不并发**）与 §7 R20。
> **留给 Sprint-2 的 3 条（都不阻断）**：① `DEBT-det0`（W1 `det == 0` ×16 每次载主场景刷屏且会掩盖真错）；② `probe_perf` 的 `p90/p99` 不可当门槛（要独占跑）；③ `probe_hud_pointer` 的对照组断言 `FLAKY-SENSITIVE`（建议改轮询等物理帧）。
> 另：`tools/` 里 4 支旧探针会挂死或带既有 FAIL（§2.6），不能直接进 CI；`tools/README.md` §4 的自报漏了它们的"不健康"。

---

## 1. Sprint-1 测试策略

### 1.1 三层，各层负责什么

| 层 | 名字 | 跑法 | 本 Sprint 负责 | 不负责 |
|---|---|---|---|---|
| **L0** | 静态审计 | `python tools/audit_project.py`；`grep` 结构断言；`face_snapshot.txt` diff；`git show --stat` | 「结构对了没」：孤立脚本数为 0、公开面只增不改、函数/常量存在、**"唯一判定点"「只呼叫它一处」这类不能用运行态证明的约束** | 运行期行为、数值 |
| **L1** | headless 逻辑探针 | `godot --headless --path . -s tools/probes/*.gd` 或 `… res://tools/*.tscn` | 「行为对了没」：不变量、边界、反例、黄金值（hash/digest/帧数/时长/返回值） | 像素观感、真机手感、GPU 效能 |
| **L2** | 人工目视 / 走读 | 人眼 + 截图 + 读码 | 本 Sprint **没有 `assets/` 变更**（美术卡 A-1/A-2 另计）→ **L2 验收项 = 0**；只保留「代码走读」作为 L1 的补充证据 | 替代 L1（不拿"我看过了"当绿的证据） |

**为什么不用 L2**：Sprint-1 12 支 Story 无一支改可见表现（`S0-04`/`S0-05` 改的是「播几帧」「谁负责提亮」，都可由数值断言覆盖）；`S0-12` 已证 **headless 下 `Control._draw()` 真的被呼叫**（`DRAW_CALLED`），所以星盘几何可用 rect digest 守门，不必靠截图。

### 1.2 什么算「绿」（唯一判定口径 · v1.1 按主理人 17:10 修正）

一条探针记录算**绿**必须**同时**满足 5 条，缺一条即**红**：

1. **进程退出码 = 0**（`echo $?` 亲手读到；不信任「跑完了」）；`timeout` 回传 `124` 即**红**（即使它已经印出 `188/188`）；
2. **探针自家 `RESULT` 行 `fail=0`**：`RESULT pass=N fail=0` / `PASS=.. FAIL=0` / `fails=0` / `checks=N fails=0` / `PASS / 0 FAIL`；
3. **输出无 `SCRIPT ERROR`、无 GDScript 解析/运行时报错**；`GDScript backtrace` 只允许作为 §1.2.1 白名单警告的附文出现，**跟在非白名单警告/错误后的 `GDScript backtrace` 一律算红**；
4. **`ERROR`/`WARNING` 行必须落在 §1.2.1 的引擎噪声白名单里**（逐条计数；不在白名单里的任何 `ERROR` = 直接记 **FAIL**，并写出行号）；
5. **断言来自实测计数** + **反例/负向自证在**（若该类探针本来就有）+ **`SKIP` 有计数且理由**（`acceptance_probe` 的 2 个 SKIP 合法：headless 无法注入物理按键 / 48 波长跑不在单次 smoke）。

> 「白名单」不是"忽略 ERROR"，而是**把既有引擎级噪声逐个点名计数**，这样**新出现的 ERROR 一定会被看见**。

#### 1.2.1 可豁免的既有引擎噪声白名单（每次复跑逐条计数，随复跑更新）

| # | 噪声原文（模式） | 归属 / 出处 | 本轮实测条数 | 来源提交 |
|---:|---|---|---|---|
| W1 | `ERROR: Condition "det == 0" is true.` + `at: affine_invert (core/math/transform_2d.cpp:51)` | 既有的零缩放 `Transform2D` 求逆；**每次载入 `main.tscn` 固定 16 条** | `probe_modal_gate` **16**、`acceptance_probe` **16**、`forest_smoke` **16**、`skill_cast_probe` **16** | 基线已有（`2a88d0f` 上同样出现，主理人 17:10 实测确认 16 条） |
| W2 | `WARNING: No Bone2D children of node <name>. Cannot calculate bone length or angle reliably.` + `at: calculate_length_and_rotation (scene/2d/skeleton_2d.cpp:451)` + 其附文 `GDScript backtrace … _build_skeleton (res://scripts/hero_rig.gd:139/141…)` | `hero_rig.gd` 骨架回退（`HeroRig._build_skeleton`） | `probe_modal_gate` **11 条**（主理人实测 9 条；条数 = 该场景实例化的 `HeroRig` 部件数，**只要全部出自 `skeleton_2d.cpp:451` 即豁免**，但必须计数） | 基线已有（`2a88d0f`） |
| W3 | 退出期 `WARNING: N ObjectDB instances were leaked at exit` + `ERROR: N resources still in use at exit` | 引擎退出清理 | `probe_boot` 6/3、`probe_forest_seed` 6/3、`probe_modal_gate` 3 resources、`--quit` 6/3、`acceptance_probe` 7 resources 等（各次不同） | 基线已有（`2a88d0f`） |
| W4 | `ERROR: N RID allocations of type '…' were leaked at exit` + `ERROR: Pages in use exist at exit in PagedAllocator…` | 引擎退出清理（只在 headless 关停时） | `probe_modal_gate`（`N13RendererDummy…MaterialStorage…` 各 1） | 基线已有（`2a88d0f`） |
| W5 | `WARNING: A Thread object is being destroyed without its completion having been realized.` | 只出现在**挂死探针**的退出期（§2.2 四支）→ 挂死本身是红，W5 不救它 | `forest_enemy_sheet_probe`/`forest_gen_probe` 等 | —（不建议豁免；挂死仍是红） |

**明确**：以下**不在**白名单 → 出现即 **FAIL**：`SCRIPT ERROR`、GDScript 解析/类型错、`Unable to open file: res://.godot/imported/*.ctex`（导入缓存缺件，是**真错**，见 §2.5）、`Drawing is only allowed inside NOTIFICATION_DRAW`、`Invalid access to property or key …` 等。

#### 1.2.2 Sprint-2 技术债候选（记入风险，不在 Sprint-1 修）

- **`det == 0` ×16/次（`affine_invert`）**：零缩放 `Transform2D` 触发；它**掩盖真错**（现在 `ERROR` 行里有 16 条固定噪声，新 `ERROR` 容易被当噪声掠过），且每帧/每次场景加载都刷 `stderr`。→ 记 `DEBT-det0`，Sprint-2 排一支小 Story（找到零缩放的节点，给 1px 兜底或不用求逆），修完把 W1 从白名单里删掉。
- 同类候选：`W2`（Bone2D 无子节点，`hero_rig.gd` 每次 `_ready` 11 条警告）；`W3`/`W4` 退出期泄漏（量小但持续）。

### 1.3 伪绿（假通过）判定表 —— 见到任一条就判**红/证据不足**

| # | 伪绿形态 | 怎么抓 |
|---:|---|---|
| 1 | 只印 `PASS` 不打数值、不比对 | 读输出：有没有"期望 vs 实际" |
| 2 | 退出码 0 但输出里含 `FAIL` 行 | `grep -nE "FAIL" log` 必须为空 |
| 3 | 永远 `SKIP` 也回 0 | 看 SKIP 计数 + 理由；无理由的 SKIP 计红 |
| 4 | 判定是写死的字符串 | 读判定表达式（例：`probe_draw` 的 verdict 由 `host.draw_calls==0 ? SKIP : DRAW_CALLED` 推出 → 可信） |
| 5 | 黄金档"自己写自己比"：无人工确认就 `--write` 重录 | 重录必须在提交信息写明，并附 diff；QA 复核旧值 vs 新值 |
| 6 | 超时/被杀，Shell 只看"命令没报错" | 必须同时看退出码与 `RESULT` 行；`124` = 红 |
| 7 | 用"环境不同/波动"解释偏差 | 漂移要么在门限内，要么重录并写明；不允许「口头放过」 |

**重录黄金档规则（§1.3-5，`04-epics-stories.md` `S7-10` 注 ③ 引的就是这一段）**：`--write` 只在两种情形下允许 ——（a）首次建立基线；（b）**被测对象确实改了且改动已评审**。重录提交的信息里必须带旧值→新值；重录后**必须用比对模式再跑一次**且 `fail=0`；未写明的重录视为伪绿。
> 已知会**合法触发重录**的 Sprint-2 卡：`S7-10`（字号统一到 16 → `talent_panel_golden.json` 的 rect digest 变）、`S7-11`（字体裁定 ② → 若动到 `hud.gd` 公开面，`face_snapshot.txt` 重录要**只增不改**，I-22）。

### 1.4 测试稳定性（flaky）规则

- **确定性的探针必须连跑两次同结果**（`probe_forest_seed`、`probe_face_snapshot`、`probe_talent_panel`、`probe_enemy_sheets`、`probe_hero_anim`）；第二次与第一次不一致 → 记 flaky，**立即隔离**并开 Bug。
- **效能探针（`probe_perf`）天生有噪声**（脚本自述同机重跑 ±10–20%）：它不是"每次都必须 <x ms"的硬门，只是**漂移检测**（门限 50%）。I-25 的 ±5% 要用**同一次开机内「拆前/拆后」连跑两次**比，属 EPIC-3 的操作，不在 Sprint-1。
- 会**写 `user://`** 的探针（`acceptance_probe` 写 `user://meta.cfg`、`talent_probe`/`meta_cache_probe` 会备份并还原）在跑之前先备份 `user://`，避免污染玩家本机进度（§7 R4）。
- 会**改工作区文件**的探针（`probe_forest_seed_coverage` 每次重写 `forest_seed_coverage.json`，含 `generated_at`）→ 跑前确认工作区干净，跑完用 `git diff --stat tools/probes/` 看是否只动了该文件（§7 R5）。
- ⛔ **同一工作区禁止并发跑探针**（2026-12-24 17:2x 主理人与我的两批复跑撞在一起，**实测到两种假红**）：会**互抢 `.godot` 导入/导出缓存与黄金产物**（`forest_seed_coverage.json` 每次重写、两个进程同时写同一档）。实测后果：主理人那次 `probe_forest_seed_coverage` 只印到第 1 条 PASS 就 **exit 1 且无 FAIL 行**；同批 `probe_hud_pointer` 出 **14/1**（唯一失败是 `對照組：指標離開 HUD 後按左鍵 → 近戰打出去（_attack_cd > 0）— 0.0`）。他**单独串行**重跑后：`probe_hud_pointer` 连跑 3 次全 15/0、`coverage` 7/0、整批 13/13 绿。
  → **判定规则**：① 复跑**必须串行、不并发**（跑前 `tasklist | grep -i godot` 应无输出）；② 若出现「exit 1 但无 FAIL 行」「同批突然单条红、单跑就好」这类**并发特征**，记 **FLAKY（not FAIL）**，但**必须用串行单证重跑**（连跑 3 次）才能销项；③ 串行重跑仍红 → 按真 FAIL 记并列行号。我 17:24–17:27 的最终批与此规则一致（见 §10.5 注：`probe_perf` 的 p99 也是同一原因被抬高）。

### 1.5 证据规范（写进记录的最小四元组）

`(命令, 退出码, 关键输出行, 时间 + HEAD)`。输出片段超过 3 行用 `…` 截断，但**必须保留 `RESULT`/汇总行原文**。
时间一律本地时间 `YYYY-MM-DD HH:MM:SS`（CST）；HEAD 写短 hash。

### 1.6 本期**不验**清单（「不验 ≠ 漏验」，按 design-strategist D-05 / D-01 / D-02 的口径）

| 不验项 | 为什么不验（属于谁） | 已核过：不会误判红 |
|---|---|---|
| `S11` 字号下限 ≥16px / `AC-UX-08`（现况 26 处 <16、HUD 4 处 `hud.gd:75/94/97/101`） | **不只是「别期」——epics 里目前零 Story 承接（设计侧真缺口，design-strategist 17:2x 确认）**：`S7-05` 是文本缩放（`Access.fs()`，路线 A 明文「不改既有字号」）≠ 字号清理；`ux-spec` §8.4 写死不动 `ui_theme.gd` 的 92 处既有字号 | `probe_boot.gd` 35 项＝11 autoload 名+序 + method 存在性 + 4 条 ADR-001 渲染基线，**无字号断言**；`probe_talent_panel.gd` 只比 rect 的 `label_count/label_digest/visible_count/visible_digest`，**无 `font_size`**。**建议 Sprint-2 补卡 `S7-10`**（`I-06` 26 处机械替换 ＋ HUD 4 处，0.3d 量级） |
| `Access` autoload（第 12 个）与 `A-01`~`A-12` 十二项设置 | EPIC-7（`S7-01`） | `probe_boot.EXPECTED_AUTOLOADS` **11 个，不含 `Access`**；`project.godot` 仍是 11 个属**预期**，不记缺件 |
| `AC-UX-01`／`11`（设置页 9 項／★ 三項 disabled） | `S7-01`／`S7-08`（EPIC-7，Sprint-2 起） | 本期无 `Access`、无设置页；`probe_boot` 11 autoload 不含 `Access` 属预期 |
| `AC-UX-02`／`03`（34 條 InputMap／改鍵三處文字） | `S7-06`（EPIC-7） | Sprint-1 未遷 InputMap；`project.godot` 仍舊鍵位 |
| `AC-UX-05`（同波不出現三連模態）／`09`（商店 5 種禁用態） | `S5-03`／`S5-07`（M9 商店，別期） | 本期不建商店面板；`S0-06` 只做「有覆蓋層就封鎖」，不改排程 |
| `AC-UX-07`（Boss 血條） | `S7-09`／`S12`（別期） | 美術 A-2 只改 `bar_fill_boss.png` 顏色，UI 與數值顯示不在本期 |
| `AC-UX-08`（HUD 字號 ≥16） | `S11`（後續，見本表第一行） | 已核：探針無 `font_size` 斷言 |
| `AC-UX-10`（新玩家首測 4/5） | 屬 **Playtest 簽收**，美術／UI 都未落地前無法測；**前件 = `S4-10`（`C` 鍵 action）＋`S4-11`（HUD 水晶技能按鈕）**（否则「W03 前 ≥4/5 施放过水晶技能」無從量） | Sprint-1 無 `assets/ui` 新 UI（除 A-1/A-2 圖標改色），不排 Playtest |
| `AC-UX-12`（13 條豁免的替代路徑） | `S7-06` 之後（規格自己寫「P1 落地後補驗，落地前此項記為已知缺口而非通過」） | 本期不驗，且**不得**被當成通過 |
| `AC-UX-04` | **本期验（S0-06）** | 见 TC-06-04 / TC-06-05 |
| `AC-UX-06` | **本期只验前半**（`is_pointer_over_ui()` 守衛）；按鈕本體 `S4-11` | 见 TC-14-02 / TC-14-03 |
| M7 `crystal_active.cast()` 吃同一道 gate、`cd_left`；M9 `run_boost` | `S4-02`／`S5-04`（Sprint-2 起） | `S0-06` 只对 `skill_runtime.cast()` 实接（D-01）；`S0-03` 只在 `_reset_run_state()` 留两行具名注释呼叫点（D-02） |
| `hero_roster`／`format_version=2`／H1 48 表入库 | BLK-2，`S1-01`/`S1-03`（Sprint-2 首卡） | Sprint-1 无 `assets/sprites` 改动 |
| 任何 EPIC-3 拆分 | 等 `S0-08`~`S0-12` 探针绿 | — |
| `idle` 截帧（`debt-idle-cycle`） | 已裁定"非问题"（8 帧 md5 全同＝静帧） | `ACTION_PLAY_FRAMES` 不得含 `idle`（TC-04-01） |

---

## 2. 回归基线（Phase 4 现状 · 全部本轮亲手实跑）

> 跑法统一：`GODOT="C:/Users/11265/AppData/Local/Microsoft/WinGet/Packages/GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe/godot.cmd"`，工作目录 `D:/超級混亂`，全部 `--headless`。**没有开浏览器、没有 CDP、没有 GUI 弹窗。** 跑完 `tasklist | grep -i godot` → 无残留（每次批次后都查过）。

### 2.1 核心两支（BLK-1 的既有 2/6）

| 探针 | 命令 | 退出码 | 关键输出行（原文） | 时间 / HEAD |
|---|---|---|---|---|
| `probe_boot.gd`（S0-01） | `"$GODOT" --headless --path "D:/超級混亂" -s tools/probes/probe_boot.gd` | **0** | `[BOOT] engine=4.7.2-stable (official)  renderer=gl_compatibility  display=headless` / `[BOOT] RESULT pass=35 fail=0 warn=0` / `[BOOT] PASS` | 16:41 / `2105c15`（工作区干净） |
| `probe_forest_seed.gd`（S0-02，比对模式、**未加 `--write`**） | `"$GODOT" --headless --path "D:/超級混亂" -s tools/probes/probe_forest_seed.gd` | **0** | 5 行 `[SEED PASS] seed=… aggregate=… bytes=171366`；`[SEED] RESULT pass=5 fail=0` / `[SEED] PASS` | 16:41 / `2105c15` |

- 黄金档完整性：跑前 `md5sum tools/probes/forest_golden.json` = `4f4f05f5369fc2690f8ac27c431d38d5`，跑后**同值**（比对模式零写入）。
- 5 个 seed aggregate 前 16 位：`20261223→c7ec742e2e19ca60`、`1→1cd73122b7644e5f`、`7→4d7e4bc88acc534d`、`42→1b3864b70782091c`、`999→3cea5f11204d25b3`（互不相同）。
- 尾部**引擎退出期噪声**（非 SCRIPT ERROR，不计红，见 §2.5）：`WARNING: 6 ObjectDB instances were leaked at exit`、`ERROR: 3 resources still in use at exit`。
- **端到端复跑（代码已动之后）**：16:57 在 `HEAD=f54a7d2`（已含 S0-06／S0-04 两个代码提交）再跑 → `probe_boot` 仍 `pass=35 fail=0`、退出 0；`probe_forest_seed` 仍 `pass=5 fail=0`、退出 0。→ **`S0-06`／`S0-04` 未打坏 boot 与森林确定性**。

### 2.2 `tools/` 既有可 headless 跑的探针（实跑 13 支）

命令模板：`"$GODOT" --headless --path "D:/超級混亂" res://tools/<name>.tscn`（除注明 `-s` 者）。

| 探针 | 退出码 | 耗时 | 关键输出行（原文） | 判定 |
|---|---:|---:|---|---|
| `acceptance_probe.tscn` | **0** | 7s | `[PROBE] === 結果: PASS=30 FAIL=0 SKIP=2 ===`（SKIP＝WASD/滑鼠需實體硬體；48 波長跑） | 🟢 绿（2 SKIP 有理由） |
| `talent_probe.tscn` | **0** | 3s | `[TALENT RESULT] 88 PASS / 0 FAIL` | 🟢 绿 |
| `meta_cache_probe.tscn` | **0** | 3s | `[META RESULT] 27 PASS / 0 FAIL` | 🟢 绿 |
| `ui_probe.tscn` | **0** | 6s | `[UI] === TOTAL pass=39 fail=0 ===` | 🟢 绿 |
| `theme_select_probe.tscn` | **0** | 2s | `[THEME] fails=0`（6 行 `[OK]`） | 🟢 绿 |
| `forest_smoke.tscn`（`forest_smoke_probe.gd`） | **0** | 6s | `[SMOKE] checks=64 fails=0 ALL PASS` | 🟢 绿 |
| `pace_probe.tscn` | **0** | 5s | `[PACE][SUMMARY] PASS=38 FAIL=0` | 🟢 绿 |
| `aim_probe.tscn` | **0** | 4s | `[AIM] PASS=76 FAIL=0`（另有 `ERROR: Condition "det == 0" is true` ×2，见 §2.5） | 🟢 绿（带噪声） |
| `hero_actions_probe.tscn` | **0** | 3s | `[PROBE] fails=0` | 🟢 绿 |
| `skill_cast_probe.tscn` | **0** | 4s | `CASTPROBE q=true e=true r=true hud=Q 劍斬 Lv.1 · 新月劍斬 5.0s　E 波動劍氣 7.0s　R 旋風 Lv.1 · 旋風 12.0s…` | 🟢 绿（无 pass 计数，按 §1.2 以"三个 bool 全 true + 退出 0"判绿） |
| `theme_combat_probe.tscn` | **0** | 1s | `THEMEPROBE themes=7 elements=7 slots=11 ambient_slots=5 themes=7 slots=11 elements=7 missing=[]` | 🟡 绿但**弱**：只有 `missing=[]`，无 pass/fail 计数 → 不单独当门，只当辅助 |
| `forest_enemy_sheet_probe.tscn` | **124**（`timeout 300` 强杀） | 300s | `TEXTURES 40/40` / `FOREST ENEMY SHEET PROBE: 188/188`，随后 `ERROR: BUG: Unreferenced static string to 0: servers` … `WARNING: A Thread object is being destroyed without its completion…` | 🔴 **挂死**：188/188 断言已过，但进程不退出 → **不得进 CI** |
| `forest_gen_probe.gd`（`-s`） | **124**（`timeout 75` 强杀） | 75s | 启动即 `ERROR: BUG: Unreferenced static string to 0: servers…`（无任何 `[MAP]` 行） | 🔴 **崩+挂**；已被 `probe_forest_seed` 取代 → 建议标 deprecated |
| `hero_actions_probe` 之外另 3 支见下 | — | — | — | — |

**另有 3 支"带既有 FAIL 且挂死"（同一批次实跑）：**

| 探针 | 退出码 | 既有 FAIL | 判定 |
|---|---:|---|---|
| `skill_runtime_probe.tscn` | **124**（75s） | `[FAIL] E follows current element`（1 条） | 🔴 **既有红 + 挂死** → 不進 CI；若 Sprint-1 后被当回归用会误判 |
| `sword_wave_probe.tscn` | **124**（76s） | `[WAVE] FAIL manifest 32 effects :: count=254` → `[WAVE] === 結果: PASS=14 FAIL=1 ===` | 🔴 既有红（疑似 spec 漂移：manifest 现在 254 条）+ 挂死 |
| `forest_enemy_sheet_probe.tscn` | 124 | —（断言全过，仅退出挂死） | 🔴 挂死（同上表） |

> ⚠️ **对 `tools/README.md` §4 的异议**：该节把上面几支列在「現行回歸探針（headless，常用）」里。**我的判定是：它们现在不是可用的门**，因为它们**不会自己退出**（`tools/README.md` §7 给的命令要配 `--quit-after`）。请工程在 Sprint-1 收尾时决定：修退出（`quit()` 路径/线程等待）或从 §4 移到「歷史探針」并注明「需 `--quit-after`，不计绿」。

### 2.3 L0 静态基线（本轮实跑）

| 项 | 命令 | 退出码 | 关键输出行 | 时间 |
|---|---|---|---:|---|
| 工程审计（**16:52 跑的那次已作废，见下**） | `python tools/audit_project.py`（**不带 `--json`**，避免改 `audit_report.json`） | **0** | ~~`脚本 63，孤立 0: []`~~ ← **该次测量落在 `998d95f` 误删 `scripts/sprite_stack.gd` 的 5 分钟窗口里**（16:47:56–16:52:18），不能当基线 | 16:52 |
| **工程审计（有效的基线 · 17:12 复跑）** | 同上 | **0** | **`脚本 64，孤立 1: ['scripts/sprite_stack.gd']`** / `数据 17，孤立 0: []` / `素材 1829，未命中 1154 (65.4 MB)` / `重复组 48` | 17:12 / `ac32ea9`+在制品 |
| 裸启动冒烟 | `"$GODOT" --headless --path "D:/超級混亂" --quit` | **0** | 无 `SCRIPT ERROR`（计数 **0**）；尾部 `WARNING: 6 ObjectDB instances were leaked at exit` + `ERROR: 3 resources still in use at exit` | 16:50 / 16:57（两次） |

- **更正（重要）**：审计的"孤立"基线**不是 0，而是 1**（`scripts/sprite_stack.gd`）。我在 `2105c15` 上核过：该文件**存在**且**本来就无任何外部引用**（`git grep -n "sprite_stack\|SpriteStack" 2105c15 -- scripts data project.godot scenes` 只命中它自己），属主理人裁定「保留」的既有孤立脚本。→ 出口门控第 4 条的判据按 **`孤立 ≤ 1 且只允许是 scripts/sprite_stack.gd`**，不得按 0；出现第二个孤立脚本即红。
- 「素材 1776/未命中 1101 (64.7 MB)」→ 17:12 已变 **1829 / 1154 (65.4 MB)**：美术侧在并行动 `assets/`，此数会变，**不作门**；与 `tools/README.md` 记录的 67.8 MB 也不同，以实跑为准。

### 2.4 清点：`tools/` 下 59 个 `.tscn` + 10 支 `tools/probes/*.gd` 的分类（本轮**没跑**的也说清为什么）

| 类别 | 数量 | 代表 | 本轮不跑的理由 |
|---|---:|---|---|
| 现役回归链（§2.2 已跑 13 支） | 13 | 见上表 | — |
| 长跑/写产物类（headless 可跑但会写 `design/` 或跑很久） | 3 | `full_campaign_probe`（4 局 × 12 波）、`difficulty_curve_probe`（`--mode`/`--max-wave`）、`profiler_probe`（写 `design/profiler-report*.json`） | 单次数分钟起，且会写 `design/`（不在我的改动范围）；**Sprint-1 未触碰战斗循环，无需重跑** |
| 需渲染/截图（非 headless） | ~20 | `desktop_visual_probe`、`desktop_input_probe`、`terrain_probe`（`save_png`）、`hero_probe`（有截图分支）、`screenshot_probe`、`ui_capture`、`forest_capture`、`dir8_shot`、`iso2d_screenshot`、`talent_shot_probe`、`w1_shot_probe` | 硬约束只准 `--headless`；且 `tools/README.md` §7.4 已写明 `--headless` 下无渲染后缓冲 |
| 阶段历史（P0–P3 / W1） | ~13 | `p0_*`／`p1_*`／`p2_proto`／`p3_*`／`w1_overlay_probe` | `tools/README.md` §5 自述「保留供历史验收复现，不纳入現行回歸鏈」 |
| 构建/测量/离线转换（非门控） | ~17（`.gd`） | `build_atlas`／`build_hero_anims`／`build_hero_rig_scene`／`rig_converter`／`measure_frames`／`measure_idle`／`measure_ne`／`make_guide*`／`slice_body`／`key_parts`／`check_parts`／`test_equipment`／`forest_gen_probe` | 不是断言型探针（不产出 pass/fail），跑了也不构成证据 |
| 未跑但可跑的逻辑探针（建议下轮补） | ~14 | `ambient_probe`／`barracks_probe`／`tower_arrow_probe`／`sword_wave_probe`（已跑）／`wolf_probe`／`wolf_actions_probe`／`skill_tier_probe`／`skill_fx_probe`／`gear_overlay_probe`／`gear_rest_probe`／`gear_variants_probe`／`hero_probe`／`upscale_probe(8)`／`anim_probe`／`dir8_probe`／`skill_runtime_probe`（已跑） | 时间预算内优先跑"主玩法/门控相关"13 支；这批属**美术/角色/技能专项**，与 Sprint-1 五支代码 Story 无交集。**下轮（Sprint-1 收尾复跑）至少补 `hero_probe`／`gear_*`／`skill_tier`／`skill_fx`** |
| Sprint-1 新探针 | 7 支（`tools/probes/`）：`probe_face_snapshot`／`probe_hero_anim`／`probe_enemy_sheets`／`probe_talent_panel`／`probe_perf`／`probe_draw`／`probe_forest_seed_coverage`；＋ 在制品 `probe_modal_gate` | 这些是 Sprint-1 产物，**正式独立复跑在收尾**（§6）；本文只记"冲刺中早期抽跑"（§2.7） | 避免在工程仍在提交的中间态下写正式结论 |

### 2.5 基线噪声（**先写下来，免得下一个人当成 bug 或当成绿**）

| 现象 | 出现处 | 判定 | 处置建议 |
|---|---|---|---|
| `WARNING: 6 ObjectDB instances were leaked at exit` + `ERROR: 3 resources still in use at exit` | `probe_forest_seed`、`theme_select_probe`、`pace_probe`、`hero_actions_probe`、`--quit` 等 | **非 SCRIPT ERROR**，与门控第 4 条不冲突；退出期资源回收噪声 | 写进 `tools/probes/README.md` 的「什么不算红」；不要为它花时间 |
| `ERROR: Condition "det == 0" is true.`（`affine_invert`） | `aim_probe`、`hero_actions_probe`、`skill_cast_probe`、`skill_runtime_probe`、`sword_wave_probe`、`probe_modal_gate`、`probe_talent_panel` 等凡建主场景者 | 既有噪声（主场景实例化时的零缩放 transform 求逆） | 同上；若 Sprint-2 要清，单开一支 Story |
| `ERROR: Unable to open file: res://.godot/imported/glowing_mushroom.png-…ctex` | `skill_cast_probe`（`forest_battlefield.gd:535` `_build_scatter`） | **导入缓存缺件**（`assets/terrain/objects/glowing_mushroom.png` 是美术新入、尚未有 `.import` 缓存） | 属并行美术卡 A-1/地形物件落盘期；**不是脚本错**，等 `.godot` 重建后应消失 |
| `ERROR: BUG: Unreferenced static string to 0: …` + `WARNING: A Thread object is being destroyed without its completion…` | 只在 4 支挂死探针的退出期 | 与"不退出"同性（退出路径被卡在引擎清理） | 修退出，或隔离 |
| `WARNING: No Bone2D children of node root. Cannot calculate bone length or angle reliably.` | `hero_actions_probe`、`skill_runtime_probe`、`probe_modal_gate`（`hero_rig.gd:139`） | 既有噪声（HeroRig 骨架回退） | 记录，不阻断 |
| **跑探针会在 `tools/probes/` 生成 `*.gd.uid`**（16:55 那批 `-s` 跑完出现 10 个，如 `probe_boot.gd.uid`） | 本轮实跑副作用 | Godot 4.7 扫脚本时的正常产物；**repo 惯例是入库**（`git ls-files \| grep -c "\.uid$"` = 133），`.gitignore` 没有 uid 规则 | **不是缺陷**：工程在探针提交里把 `tools/probes/*.uid` 一并 `git add`（否则门控 5「工作区干净」会一直看到未跟踪项）。QA 不代提交 |

### 2.6 与"工程/文档自报数字"的差异（QA 独立复跑的价值点）

| 项 | 文档/自报 | 我实跑 | 差异判定 |
|---|---|---|---|
| `probe_boot` | 35 PASS（`04-epics-stories` §12） | `pass=35 fail=0`，退出 0 | ✅ 一致 |
| `probe_forest_seed` | 5 PASS（同上） | `pass=5 fail=0`，退出 0，md5 不变 | ✅ 一致 |
| `acceptance_probe` | 30 PASS / 2 SKIP（`tools/README.md` §4） | `PASS=30 FAIL=0 SKIP=2` | ✅ 一致 |
| `talent_probe` 88 / `meta_cache_probe` 27 / `ui_probe` 39 / `forest_smoke` 64 / `pace_probe` 38 / `aim_probe` 76 | 同 `tools/README.md` §4 | 全部一致 | ✅ 一致 |
| `forest_enemy_sheet_probe` 188/188 | 「188/188」（`tools/README.md` §4，未提挂死） | 188/188 打印了，但 **timeout 300s 强杀，退出 124** | ⚠️ **自报漏了"不退出"**；它不是可用的门 |
| `sword_wave_probe` | 「sword_wave_probe」（§4 列在現行回歸链，未标 FAIL） | **PASS=14 FAIL=1** + 挂死 | ⚠️ **自报漏了 1 条既有 FAIL** |
| `skill_runtime_probe` | 「skill_runtime_probe」（§4 列在現行回歸链，未标 FAIL） | **`[FAIL] E follows current element`** + 挂死 | ⚠️ **自报漏了 1 条既有 FAIL** |
| `audit_project.py` 未命中素材 | 67.8 MB（旧记录） | **1101 个 / 64.7 MB**（16:52）；**1154 个 / 65.4 MB**（17:12） | ⚠️ 数变了（美术在并行动 `assets/`）；以本次为准，不作门 |
| `audit_project.py` 孤立脚本 | 「孤立 0」（我 16:52 记的） | **`孤立 1: ['scripts/sprite_stack.gd']`**（17:12 有效基线） | ⚠️ **基线更正**：16:52 那次落在 `998d95f` 误删该文件的窗口里；`2105c15` 上该文件已无引用 → **真实基线 = 1** |
| 孤立脚本 | 0 | **0** | ✅ | 

> 结论：**文档自报的"绿色数字"本身都没虚报**；但**三支探针的"健康度"被漏报了**（挂死/已 FAIL）。这就是「不轻信工程自报、每条都要亲手跑」的直接收益。

### 2.7 冲刺中早期抽跑（**非正式验收**，只做早期信号；正式复跑见 §6）

时间窗 16:52–16:58，`HEAD` 由 `fc27ebc` 前进到 `f54a7d2`（期间工程又提交了 `S0-06`=`194e60b`、`S0-04`=`f54a7d2`）。**只跑比对型/只读型探针**（未加 `--write`，未跑会重写 json 的 `probe_forest_seed_coverage`）。

| Story | 探针 | 退出码 | 关键输出行（原文） | 早期信号 |
|---|---|---:|---|---|
| S0-07 | `probe_face_snapshot.gd` | 0 | `[FACE PASS] 快照與現況逐字相等（64 檔）` / `[FACE] RESULT pass=2 fail=0` / `[FACE] PASS` | 🟢 |
| S0-08 | `probe_hero_anim.gd` | 0 | `[HERO PASS] _play_frames("idle") == 8（沒登記的動作播滿 hframes）` / `[HERO PASS] 死亡總時長 = 4 幀 / 10 fps = 0.4 s（±1 幀）` / `[HERO] RESULT pass=16 fail=0` | 🟢（注：它已含 S0-04 的 `_play_frames` 断言 → 说明跑了 `f54a7d2` 之后） |
| S0-09 | `probe_enemy_sheets.gd` | 0 | `[SHEETS PASS] 反向驗證：不存在的 sheet 會被抓到（防偽綠）` / `[SHEETS] RESULT pass=10 fail=0`；INFO 行：`MISSING_SHEETS 全域尚未存在（S2-02 增 push_warning 之後可對帳）` | 🟢（含负向自证） |
| S0-10 | `probe_talent_panel.gd` | 0 | `[PANEL PASS] hero/selected 逐欄相等` / `[PANEL] RESULT pass=12 fail=0` | 🟢 |
| S0-11 | `probe_perf.gd` | 0 | `[PERF PASS] 中位數偏離黃金值 < 50%（golden=6.89ms now=6.90ms，偏離 0.1%）` / `[PERF] RESULT pass=6 fail=0` | 🟢（10s） |
| S0-12 | `probe_draw.gd` | 0 | `[DRAW] VERDICT DRAW_CALLED · HELPER_OK · _draw calls=2 · helper calls=2` / `[DRAW] RESULT pass=3 fail=0` | 🟢 → **G-1 定论：方案 A 成立** |
| S0-06 | `probe_modal_gate.gd` | 0 | `[GATE PASS] shop_panel 欄位尚未存在時，modal_lock_layer() 不會誤報 shop（向前兼容）` / `[GATE] RESULT pass=24 fail=0` / `[GATE] PASS` | 🟢（**24** 项：原 22 + `e0d9330` 的 Esc/空格 2 条） |
| S0-13 | `probe_forest_seed_coverage.gd` | **未跑** | — | 会重写 `tools/probes/forest_seed_coverage.json`（含 `generated_at`）→ 留给收尾复跑 |

> 早期信号 = 全部 🟢，且 `probe_boot` 在代码落地后仍 35/0。**但这不算通过**——§6 的正式"工程自报 / QA 独立复跑 / 差异"三列在 Sprint-1 收尾时逐条补全（要含：重录类探针的第二次 run、`probe_forest_seed_coverage`、`probe_hud_pointer`、`probe_reset_run_state`（若新建））。

---

## 3. Sprint-1 逐 Story 测试用例（12 支 · 共 92 条）

> 分计：S0-07=6、S0-08=7、S0-09=8、S0-10=7、S0-11=7、S0-12=5、S0-13=6、S0-06=11、S0-04=9、S0-05=9、S0-03=9、S0-14=8。

> 约定：
> - **前置** 每支 Story 只写一次；**期望** 里出现的数字都是可断言的（等号/区间）；
> - `证据` 指向应存在的文件；`失败严重度`：**Blocker**（门控/崩溃）/ **Critical**（不变量错）/ **Major**（行为错）/ **Minor**（记录/文案）；
> - 每条用例失效时的严重度写在用例行末。

### 3.1 `S0-07` 公开面快照 `face_snapshot.txt`（探针）

**前置**：`tools/probes/probe_face_snapshot.gd` 可被 `--headless -s` 跑；快照 `tools/probes/face_snapshot.txt` 已生成并入库；`scripts/*.gd` 当前 64 个文件（随文件数变，以实测为准）。
**证据路径**：`tools/probes/probe_face_snapshot.gd`、`tools/probes/face_snapshot.txt`。

| ID | 步骤 | 期望（数值化） | 边界 / 反例 | 严重度 |
|---|---|---|---|---|
| TC-07-01 | 删快照副本后跑（或 `--write` 首次跑） | 输出 `[FACE] WRITTEN`（或等价行）；退出 0；文件存在且 `wc -l` > 200（当前 17,056 bytes） | 快照为 0 字节 → 红 | Blocker |
| TC-07-02 | 立刻再跑（比对模式，**不加 `--write`**） | 退出 0；`[FACE] RESULT pass=N fail=0`；`git diff --exit-code tools/probes/face_snapshot.txt` 为空 | 重跑有 diff = 快照含时间戳/顺序不稳 → flaky 红 | Critical |
| TC-07-03 | 比对覆盖：快照 block 数 vs `ls scripts/*.gd \| wc -l` | 相等（本次 64）；每个 block 首行有 `extends `；抽查 `hero.gd` 的 `^func [a-z]` 集合与快照逐条相等 | 漏檔 → 拆檔守門會漏 | Major |
| TC-07-04 | 私有面检查 | 快照**不含** `func _` 開頭的條目（`grep -c "^func _"` = 0） | 若含私有 → 私有重命名会造成假红 | Major |
| TC-07-05 | 负向自证：把快照副本删掉一行（在 `/tmp` 的副本上，不改 `scripts/`）后按同一比对逻辑重比 | 必须 FAIL（`fail ≥ 1`，退出 1） | 支持 `--snapshot=` 更好；若探针不支持指定路径 → 需人工读判定逻辑并在证据里标弱断言 | Major |
| TC-07-06 | 回归 | `probe_boot` 35/0；`python tools/audit_project.py` 的「孤立」**≤ 1 且只允许 `scripts/sprite_stack.gd`**（见 §2.3 更正） | — | Critical |

### 3.2 `S0-08` `probe_hero_anim`（探针）

**前置**：`tools/probes/probe_hero_anim.gd`；`assets/sprites/hero_<action>_<DIR>.png` 48 张（6 动作 × 8 方向）；`Hero._atlas_path()` 仍返回 `res://assets/sprites/hero_%s_%s.png`（H0 别名，BLK-2 未关）。
**证据路径**：`tools/probes/probe_hero_anim.gd`。

| ID | 步骤 | 期望（数值化） | 边界 / 反例 | 严重度 |
|---|---|---|---|---|
| TC-08-01 | 跑探针 | 退出 0；`RESULT pass=16 fail=0`；路径集合 `size()==48` 且去重后仍 48；每条 `ResourceLoader.exists()==true` | 少 1 条 → Critical（拆檔硬门） | Critical |
| TC-08-02 | 帧数 | 48 张全 `4096×576`；`_frame_count(idle_S)==8`；`hframes` 由 `_apply_body_texture` 设 8 | 若某张尺寸变了 → `frames` 断言红 | Critical |
| TC-08-03 | 常量形状 | `ACTION_FPS` 有 4 键且值 `attack=18.0/attack_wave=18.0/hurt=12.0/dead=10.0`；`FACINGS_8` 8 项；`IDLE_FPS`/`WALK_FPS` > 0 | 少键 → 动作时长断言会失真 | Major |
| TC-08-04 | 重复图诚实记录 | 输出必含 `duplicate_sheets: 8`（`attack` ≡ `attack_wave`，R-2=a 併回前为 8 向）；该行是 **INFO 不计分**（`fail` 仍 0） | 把它算 FAIL → 假红；把它删掉 → 下个人以为是 bug | Minor |
| TC-08-05 | 反例：`_atlas_path("foo","S")` | 返回 `res://assets/sprites/hero_foo_S.png` 且 `exists==false`；`_has_atlas("foo")==false` | 若回 walk 冒充存在 → 掩盖缺表 | Major |
| TC-08-06 | 边界：不锁帧内容 | 探针**不得**对 `attack` 的 5 帧回文（f0=f7、f2=f5）做 md5 断言（那是美术内容，Sprint-2 还要重製） | 锁了 → Sprint-2 美术一动就红 | Minor |
| TC-08-07 | 回归 | `probe_boot` 35/0 | — | Critical |

### 3.3 `S0-09` `probe_enemy_sheets`（探针）

**前置**：`Enemy.KIND_NAMES` 9 種；`SHEET_INFO` 8 種（wolf 走 `WOLF_*_PATH` 常量）；`assets/sprites/<name>_<state>.png` 实有 45 张。
**证据路径**：`tools/probes/probe_enemy_sheets.gd`。

| ID | 步骤 | 期望（数值化） | 边界 / 反例 | 严重度 |
|---|---|---|---|---|
| TC-09-01 | 跑探针 | 退出 0；`RESULT pass=10 fail=0`；缺失清单 == `[]`；覆盖 9 種 × 各自 state = **45 张**（boar/bison/swarm/spider/centipede 各 5、flower/vine 各 4、boss 7、wolf 5） | 缺任一 → 玩家看到色块 | Critical |
| TC-09-02 | 帧数实测 | wolf/boar = `idle 5 / move 8 / attack 5 / hurt 4 / death 4`；其余（除 boss）`8`；`boss` 另含 `spawn`、`phase2` | 把 5 当 8 → 动画越界 | Critical |
| TC-09-03 | 尺寸自洽 | 每张 `width % height == 0`（单列）；`frames == width/height`；`height == fw`（wolf 768、花/藤 512、boss 1536） | 不整除 → `frames` 推导错 | Major |
| TC-09-04 | boss 专属 state | `SHEET_INFO[BOSS].states.size()==7`；`SHEET_FPS` 含 `spawn=8.0`、`phase2=8.0` | — | Minor |
| TC-09-05 | 负向自证（防伪绿） | 输出含一行 `反向驗證：不存在的 sheet 會被抓到` 且 PASS | 无负向自证 → 探针可能永远绿 | Major |
| TC-09-06 | 已知漂移**只记录不修** | `WOLF_ATTACK_TIME := 8.0/12`、`WOLF_HURT_TIME := 8.0/12` 仍按 8 幀算（实为 5/4 幀）→ 输出为 INFO，不 FAIL；Sprint-1 不修（S3-01/EPIC-3 修） | 若在本期"顺手修" → 违反 I-26 | Minor |
| TC-09-07 | 边界：`MISSING_SHEETS` 尚不存在 | 探针须 INFO 记录（S2-02 才有该全局），不因此 FAIL | 若强依赖未落地符号 → 探针崩 | Minor |
| TC-09-08 | 回归 | `probe_boot` 35/0；`Enemy.KIND_NAMES.size()==9` | — | Critical |

### 3.4 `S0-10` `probe_talent_panel`（探针）

**前置**：`talent_panel.gd` 的 `debug_select/upgrade/refresh/set_show_all/clear_selection`、`debug_label_rects()/debug_visible_rects()` 存在（既有）；`tools/probes/talent_panel_golden.json` 存在。
**证据路径**：`tools/probes/probe_talent_panel.gd`、`tools/probes/talent_panel_golden.json`。

| ID | 步骤 | 期望（数值化） | 边界 / 反例 | 严重度 |
|---|---|---|---|---|
| TC-10-01 | 跑探针（比对） | 退出 0；`RESULT pass=12 fail=0`；6 个 case 齐：`{crystal,hero} × {none,selected,show_all}`；每 case 有 `visible_count/visible_digest/label_count/label_digest/node_id` | 少 case → 拆檔守門有盲区 | Critical |
| TC-10-02 | 首跑（golden 不存在） | 自动 WRITE，写 `talent_panel_golden.json`，退出 0；再跑逐栏相等 | 首跑被当"通过"但 golden 是空 → 必须看文件存在 | Major |
| TC-10-03 | 确定性（防 flaky） | **连跑 2 次**，6 个 case 的 4 个值完全相同 | 不同 → 星盘 rect 有帧依赖 → 隔离该栏并开 Bug | Critical |
| TC-10-04 | label 空值诚实 | 若 headless 下 `label_count==0`，探针必须印 `LABEL_EMPTY` 且不得当"标签画对了"；实测 `label_count` 为 1/2/5（有值） | 把 0 当通过 → 假绿 | Major |
| TC-10-05 | 边界：不存在的节点 | `debug_select("不存在")`、`debug_clear_selection()` 不崩；`debug_set_show_all(false)` 后 digest 回到 `none` 档值 | 崩 → Blocker | Major |
| TC-10-06 | 不验字号（D-05） | 探针无 `font_size` 断言；现况 26 处 <16 不造成红 | — | Minor |
| TC-10-07 | 回归 | `probe_boot` 35/0；无新增 SCRIPT ERROR | — | Critical |

### 3.5 `S0-11` `probe_perf`（探针）

**前置**：`tools/probes/probe_perf.json`（黄金档，`median_ms 6.89 / p90 7.69 / p99 8.25 / max 10.13 / mean 6.87`，engine 4.7.2-stable，renderer gl_compatibility，display headless，frames 600，warmup 120）。
**证据路径**：`tools/probes/probe_perf.gd`、`tools/probes/probe_perf.json`。

| ID | 步骤 | 期望（数值化） | 边界 / 反例 | 严重度 |
|---|---|---|---|---|
| TC-11-01 | 跑探针 | 退出 0；`RESULT pass=6 fail=0`；`main.tscn` 成功实例化；有 `_start_next_wave()` 被呼叫的行；样本 == 600 | 采样 < 600 → 数据不足 | Critical |
| TC-11-02 | 黄金档字段齐 | 含 `format_version/engine/renderer/display/frames/warmup_frames/median_ms/mean_ms/p90_ms/p99_ms/max_ms/monitors{}` 共 12 键 | 缺字段 → 后面对不上 | Major |
| TC-11-03 | 漂移门 | `|median − golden| / golden ≤ 0.50`；实测 `golden=6.89ms now=6.90ms（0.1%）` | 超 50% → 红；介于 20–50% → CONCERNS 并注明 | Major |
| TC-11-04 | 环境一致 | 黄金档 `engine == 4.7.2-stable (official)`、`renderer == gl_compatibility`；换机/换引擎必须 `--write` 重录并在提交信息写明 | 跨环境比数字 → 无意义 | Minor |
| TC-11-05 | flaky 政策：三连跑 | 同机连跑 3 次，`max(median)/min(median) ≤ 1.5`；超 → **只记录不判红**（噪聲 ±10–20%，脚本自述） | 拿单次数字讲"跑得到 120fps" → 错（headless 无 GPU/vsync） | Minor |
| TC-11-06 | 监视器快照 | `monitors` 有 16 键；`OBJECT_ORPHAN_NODE_COUNT == 0`；`OBJECT_NODE_COUNT ≈ 1225`（同机复跑 ±小） | 孤儿节点 > 0 = 泄漏，记 CONCERNS | Major |
| TC-11-07 | 读数禁忌 | `PHYSICS_2D_ACTIVE_OBJECTS == 0.0`、`RENDER_* == 0.0` 在 headless 恒 0 → **不得**当"没有物理/没有绘制"的结论 | 拿来当证据 → 论证无效 | Minor |

### 3.6 `S0-12` `probe_draw`（G-1）

**前置**：`tools/probes/probe_draw.gd`（SceneTree，自建 `DrawHost extends Control` 挂到 root）。
**证据路径**：`tools/probes/probe_draw.gd`（判定行 `[DRAW] VERDICT …`）。

| ID | 步骤 | 期望（数值化） | 边界 / 反例 | 严重度 |
|---|---|---|---|---|
| TC-12-01 | 跑探针 | 退出 0；输出必含 `VERDICT` 行且首词 ∈ {`DRAW_CALLED`, `SKIP`}（不得两者都无）；**实测 = `DRAW_CALLED · HELPER_OK · _draw calls=2 · helper calls=2`** | verdict 缺失 → 无法喂 ADR-005 | Blocker |
| TC-12-02 | 判定必须由计数推出 | 读判定表达式：`verdict = "SKIP" if host.draw_calls == 0 else "DRAW_CALLED"`（实测计数 2 > 0）；helper 侧 `helper_calls > 0 and helper_ok`；输出无 `Drawing is only allowed inside NOTIFICATION_DRAW` | 若 verdict 写死 → 伪绿 | Critical |
| TC-12-03 | exit code 语义 | 探针自身跑通即 0（无论 DRAW_CALLED/SKIP）；仅崩/前置不成立回 1 | 把 SKIP 当红 → 误判 | Minor |
| TC-12-04 | 结果落盘到架构 | `DRAW_CALLED + HELPER_OK` ⇒ 走 ADR-005 **方案 A**；须在 `03-architecture.md`/ADR-005 D-2 补一行结论（工程/主理人动作） | 不落盘 → Sprint-2 又会重问 | Major |
| TC-12-05 | 后续影响确认 | `S0-10` 的 rect digest 可当"画对了"的守门（不再只是"未回歸"）；`S3-09` 可只 `queue_redraw()` 变动层 | — | Minor |

### 3.7 `S0-13` 50 seed 覆盖度（G-11）

**前置**：`probe_forest_seed_coverage.gd`；产出 `tools/probes/forest_seed_coverage.json`（`seed_count 50 / unique_aggregates 50 / fallback_seeds [] / invalid_seeds []`，`generated_at` 每次变）。
**证据路径**：`tools/probes/probe_forest_seed_coverage.gd`、`tools/probes/forest_seed_coverage.json`。

| ID | 步骤 | 期望（数值化） | 边界 / 反例 | 严重度 |
|---|---|---|---|---|
| TC-13-01 | 跑探针 | 退出 0；`seed_count == 50`（含 5 颗黄金）；`unique_aggregates == 50`；输出 `RESULT pass=? fail=0` | 唯一数 < 50 → 收敛到同一张图（G-11 的真问题） | Critical |
| TC-13-02 | 无兜底 | `fallback_seeds == []`；`invalid_seeds == []` | 任一非空 → 有 seed 落到安全样板 | Critical |
| TC-13-03 | 与 5-seed 黄金对齐 | 5 颗黄金 seed 的 `aggregate_sha256` 在 coverage.json 与 `forest_golden.json` 逐字相等 | 不等 → 两套数据自相矛盾 | Critical |
| TC-13-04 | 确定性自检 | 探针自报"同 seed 连跑两次 hash 相同"通过；QA 另跑第二次全表 → `unique_aggregates` 仍 50 且 5 颗黄金不变 | 每次跑都不同 → 生成器有非确定性 | Critical |
| TC-13-05 | 覆盖率门槛 | 通过 `validation.ok` 的 seed ≥ 25（一半）；实测 `invalid_seeds == []` → 50/50 | — | Major |
| TC-13-06 | 工作区卫生 | 跑完后 `git status --short tools/probes/` 只允许出现 `forest_seed_coverage.json`（`generated_at` 变了）；提交前须还原或忽略该字段 | 顺手把新 `generated_at` 提交进 repo → 噪声入库 | Minor |

### 3.8 `S0-06` 模態 gate 补锁（代码；债-09 第二半 + R-UX-3）

**前置**：主场景 `res://scenes/main.tscn` 可 headless 实例化；`main_panels.modal_lock_layer()` / `modal_lock_active()` 为唯一判定点；`main.gd` 注入 `skill_runtime.modal_gate`；`crystal_active.gd` **不存在**（D-01：本期不验）。R-UX-3 白名单最终 **6 键**：`1`/`2`/`3`/`4`/`空格`/`Esc`（**不含 `=`**，D-03）。
**证据路径**：`tools/probes/probe_modal_gate.gd`（`194e60b` 22 条 → `e0d9330` **24 条**，含 Esc/空格）；回归 `probe_boot`、`acceptance_probe`、`forest_smoke`。

| ID | 步骤 | 期望（数值化） | 边界 / 反例 | 严重度 |
|---|---|---|---|---|
| TC-06-01 | L0 唯一判定点 | `main_panels.gd` 内 `modal_lock_layer()` 存在且 `modal_lock_active()` 只是 `return modal_lock_layer() != ""`；全 repo 新增的"解卡片/事件/结算可见性判模态"只允许 `main_panels.gd` 与 `main_input.gd` 的 L4 白名單守衛（U-3 指定）两处。其余地方出现 `cards.visible or event_panel.visible` 之类的模态判断 → FAIL | 在呼叫端复制判断 → C-14 违规 | Critical |
| TC-06-02 | 层名可读 | 11 个具名常量齐：`paused/inventory/crystal_panel/talent_panel/shop/cards/event/summary/story/cinematic/theme_select`；逐个开启 → `modal_lock_layer()` 回该字符串；全关 → `""` 且 `modal_lock_active()==false` | 回 bool 不回层名 → 除错困难（D-01 要求层名） | Major |
| TC-06-03 | `cast()` 吃闸（不扣充能） | 卡片/事件/结算/背包/星盘（以及预埋的 shop）开启时：`skill_runtime.cast("Q"|"E"|"R", hero) == false`，且 `charges` 不变、`cd_q/cd_e/cd_r` 不变 | 只回 false 但已扣充能/进冷却 → Critical（I-30） | Critical |
| TC-06-04 | **AC-UX-04**：L4 白名单 6 键 | 卡片 `visible==true` 时用 `main._input(InputEventKey)` 逐键打：`Q E R F G V I K H C`、`1..7`、左右键 → **全部无效**（`cast` 未被呼叫、`hero.element` 不变、面板不切、无近战/剑气）；`空格` → 不開波（`state` 不变）；`Esc` → 仍可（`close_top_modal()` 或 `_paused` 变更） | 若有任一个键能生效 → Critical（R-UX-3 回落） | Critical |
| TC-06-05 | D-03 落地：`=` 必须无效 | 卡片开启时按 `KEY_EQUAL` → 无反应（`modal_lock_layer()` 未变、`_chart` 缩放比例未变）；grep `main_input.gd` 的白名单条件里 **无 `KEY_EQUAL`** | 仍放行 `=` → 白名单是 7 键 → 与 ux-spec v1.1 不符 | Major |
| TC-06-06 | 无覆盖层时不误封 | 全部关闭时：`cast("Q")` → `true`（`charges>0`、`cd==0`）；`空格` → 开始下一波；`1..7` → `hero.element` 切换；`I/K/H` → 面板切换 | 無覆盖层也封 → 玩法坏 | Blocker |
| TC-06-07 | 注入与向前兼容 | `main.gd` 有且只有 1 处 `skill_runtime.modal_gate = Callable(_panels, "modal_lock_active")`；把 gate 设回 `Callable()` → `is_modal_locked()==false` 且 `cast()` 行为同旧（单元测试/早期启动兼容） | 未注入就当锁 → 前朝探针假红 | Major |
| TC-06-08 | shop 预埋（M9 前） | `host.get("shop_panel") == null` 时不误报 `"shop"`（`layer != "shop"`）；若探针注入一个 `visible==true` 的假面板 → `layer == "shop"` 且 `cast()` 回 `false` | `shop_panel` 判空不严 → 空指针崩 | Major |
| TC-06-09 | 侧边面板也封 | 背包开（`inventory.is_open()`）/ 星盘开（`talent_panel.visible`）时 `cast("Q")==false`；且 `I/K/H` 仍可切面板（不把自己锁死） | 侧边面板漏封 → `cast` 能偷按出技能 | Critical |
| TC-06-10 | `_on_wave_cleared` / `_on_card_picked` 一字未改 | `git diff <S0-06 commit>^ <commit> -- scripts/main.gd`：这两个函数的行改动 == 0（GDD R-1 硬要求） | 顺手改了排程 → R-UX-1 冲突 | Critical |
| TC-06-11 | 回归 | `probe_boot` 35/0；`acceptance_probe` **须先按 §7 R13 更新**（当前 28/2，见 §10）；`forest_smoke` `64/0`；`audit_project.py` 孤立 ≤1 且只允许 `sprite_stack.gd` | — | Critical |

> **S0-06 的用例覆盖状态（17:48 终值）**：TC-06-01/02/03/07/08/09 全由 `probe_modal_gate` 覆盖（24 条，`pass=24 fail=0`）；TC-06-04 里**逐键实打**的是 `1`（卡片开着不切元素）、`I`/`K`（不开面板，`acceptance_probe` 4 条）、**`Esc`（卡片开着仍可暂停、再按恢复）**、**空格（卡片开着不開波、卡片不被收起）** —— 后两条正是 `e0d9330` 为关 C-1 加的；`Q/E/R/F/G/V` 由 TC-06-03 的 `cast()` 闸 + 22 条里的 `卡片開著時 Q/E/R/F/G/V 全封` 覆盖。TC-06-05（`=`）已在 `194e60b` 落地（`main_input.gd` 已无 `KEY_EQUAL`），`probe_modal_gate` 无 `=` 专条但白名单里已不存在该键 → **读码结论**；TC-06-11 的 `acceptance_probe` 已更新为 **34/0/2**（`07230f9`）。

### 3.9 `S0-04` E-9（dead 截可播帧数，**不动 `hframes`**）

**前置**：`hero.gd` 新增 `ACTION_PLAY_FRAMES := {"dead": 4}`、`_play_frames(action)`；`hframes` 仍 8（4096×576 / `FRAME_PX_HIRES=512`）；`ACTION_FPS` 里 `dead=10.0`。
**证据路径**：`probe_hero_anim.gd`（`pass=16`，含 `_play_frames("idle")==8`、`死亡總時長 = 4 幀 / 10 fps = 0.4 s（±1 幀）`）；`acceptance_probe`、`probe_boot`。

| ID | 步骤 | 期望（数值化） | 边界 / 反例 | 严重度 |
|---|---|---|---|---|
| TC-04-01 | 表内容 | `ACTION_PLAY_FRAMES == {"dead": 4}`（至少 `dead==4`）；**不含** `idle`/`walk`/`attack`/`attack_wave`/`hurt` | 把 `idle` 写进表 → A-3 已否决（8 帧全同＝静帧），会变成"只播 4 帧静帧"的无用改动 | Critical |
| TC-04-02 | `_play_frames` 语义 | `_play_frames("dead")==4`；`idle/walk/attack/attack_wave/hurt` 各 `==8`；未知动作 `==8`（回落 `_sprite.hframes`）；`_sprite==null` 不崩 | 未知动作回 0 → `mini(frame, -1)` 变 -1 越界 | Major |
| TC-04-03 | **`hframes` 不得改** | `_sprite.hframes == 8`；48 表全 `frames==8`（`probe_hero_anim` 全 PASS） | 把 `hframes` 改 4 → 512 切 4 帧 = 每帧 1024 宽，动画全错 → Blocker | Blocker |
| TC-04-04 | dead 帧范围 | 进入 dead 后采样 t=0.0/0.1/0.2/0.3/0.45s → `_sprite.frame` = 0/1/2/3/3；全程 `frame ∈ [0,3]`，**不得出现 4–7** | 出现 frame≥4 → 站起再倒（原 bug） | Critical |
| TC-04-05 | 时长 | dead 总时长 = `4 帧 / 10 fps = 0.4 s`（±1 帧 → 0.30–0.50 s）；>0.5 s 后 `_action` 仍 `"dead"`（死亡不自动回 idle） | 提前回 idle → 尸体站起来 | Critical |
| TC-04-06 | 反例：不再循环 | dead 期间从 t=0.4s 起连取 20 帧 → `frame` 恒 3（旧行为会在 8 帧循环里回到 0） | 若循环 → 未修 | Critical |
| TC-04-07 | 动作结束判定用 `_play_frames` | `_animate()` 里动作结束阈值用 `frames == float(_play_frames(_action))`（静态：`hero.gd` 该处 1 处）；非 dead 动作（hurt 8 帧@12fps=0.667s、attack 8 帧@18fps≈0.44s）时长不变 | 仍用 `hframes` → dead 与其他动作时机不一致 | Major |
| TC-04-08 | 转向/刷新路径也截帧 | `_refresh_parts()` → `_advance_action()`：dead 期间转向，`frame ≤ 3`（不因 `_advance_action` 直接用 `hframes-1` 越界） | 转向后跳到 frame 7 → 抽帧泄漏 | Major |
| TC-04-09 | 回归 | `probe_hero_anim` 16/0；`probe_boot` 35/0；`acceptance_probe` `30/0/2`（英雄死亡/复活链路）；`hero_actions_probe` `fails=0` | — | Critical |

### 3.10 `S0-05` E-10（`Fx.flash_node()` / `Fx.flash_scale`）

**前置**：`Fx` 新增 `flash_node(node)` 与 var `flash_scale`（默认 `1.0`）；`Fx.flash_node()` 内建 **0.33 s 最小间隔**；`HeroRig.flash()` 改为薄转发；3 个呼叫点收敛（`hero.gd:650`、`guard_soldier.gd:124`、`fx.gd:270` 一带）；`hero.gd:650` 呼叫端守衛 `if _action != "hurt"`。
**证据路径**：`probe_hero_anim.gd`（回归）；`tools/probes/probe_flash.gd`（工程在制品，16:59 观察到已落盘但未见提交）；`acceptance_probe`、`probe_boot`。

| ID | 步骤 | 期望（数值化） | 边界 / 反例 | 严重度 |
|---|---|---|---|---|
| TC-05-01 | API 存在 | `Fx.has_method("flash_node")==true`；`Fx.get("flash_scale")` 的默认值 `== 1.0`（float） | 没这个变量 → S7-02 的开关无落点 | Blocker |
| TC-05-02 | `flash_scale == 0` → 恒白、不建 tween | 设 `Fx.flash_scale = 0.0`，调 `Fx.flash_node(sprite)`：立即 `sprite.modulate == Color(1,1,1,1)`；之后连采 30 帧仍 `== WHITE`；且**不建 tween**（若 `flash_node` 回 bool → 期望 `false`；若 Fx 有计数 → 期望 0；两者都无时以"30 帧 modulate 采样 + 帧内无变化"作等价证据并标弱断言） | 用 tween 但峰值=白 → 仍建了 30 个 Tween → "不建 tween" 那条就假绿 | Critical |
| TC-05-03 | 单一提亮来源 | `flash_scale=1.0`：调 `Fx.flash_node(sprite)` 后峰值 `modulate` > 1（实测/期望约 2.2–2.4）且 0.14 s 内回 `WHITE`；`hero_rig.gd::flash()` 内 `create_tween` 计数 **0**（改为转发）；`guard_soldier.gd:124`、`fx.gd:270` 走同一入口 | 保留旧的 `2.4` 与 `2.2` 两个峰值 → 同帧双提亮 | Major |
| TC-05-04 | 呼叫点数量 | `grep -c "Fx.flash_node(" scripts/*.gd` 的**呼叫**（不含 `func flash_node` 定义）== **3**；全 repo 新增的"为 modulate 闪光而建的 `create_tween`" == 0 | 冒出第 4 个呼叫点 → 收敛没做完 | Major |
| TC-05-05 | 0.33 s 最小间隔（= ≤3 次/秒） | 同一节点：同帧连呼 10 次 → 只闪 1 次；t=0.10 s / 0.32 s 呼 → 不闪；t=0.34 s 呼 → 闪；1 秒内总触发次数 ≤ 3；两个不同节点各自独立节流不互相饿死（`flash_node` 的 key 按节点区分） | 用帧计数当间隔 → 高帧率下 >3 次/秒（S4 门槛） | Critical |
| TC-05-06 | `hurt` 守衛（hero.gd:650） | `_action == "hurt"` 期间受击 → `Fx.flash_node` 被呼叫次数 **0**（`hurt` 图集自带 +78%~+83% 提亮）；非 hurt（idle/walk/attack）受击 → **1** 次 | 无守衛 → 双重提亮；`hurt` 结束瞬间仍高亮 | Major |
| TC-05-07 | 行为等值（玩家可感） | `flash_scale=1`：一次受击 → 峰值 > 1，0.14 s 内回落白；连续 0.5 s 受击 → 最多 2 次闪（不叠成持续高亮，与 `02-art-bible-v2` §6.4 同向） | 受击完全无反馈 → Blocker（回归） | Critical |
| TC-05-08 | 回归 | `probe_hero_anim` 16/0；`probe_boot` 35/0；`acceptance_probe` `30/0/2`；`hero_actions_probe` `fails=0` | — | Critical |
| TC-05-09 | 与 S7-02 的边界 | `Fx.flash_scale` 是 `var`（Sprint-1 只读得到、只当常值用；S7-02 才由 `Access` 写）→ 本期不断言 `Access` | 提前引 `Access` → `probe_boot` 11 autoload 断言会红 | Minor |

### 3.11 `S0-03` `main_campaign._reset_run_state()` 抽取（代码）

**前置**：`main_campaign.gd` 现有 `begin_run(gain)`（:44-77）、`on_theme_chosen(theme_id)`（:81-95）、`on_summary_continue()`（:38-40）；当前 `Balance.reset_run()` 在 `main.gd:59`、`main_campaign.gd:51`、`main_campaign.gd:93` 三处（抽取后 `main_campaign.gd` 内应只剩 `_reset_run_state()` 里 1 处，`main.gd:59` 为启动初始化、不在本 Story 范围）。`cd_left`（M7）/`run_boost`（M9）**不存在**（D-02）。
**证据路径**：`git diff <commit>`（应只有 `scripts/main_campaign.gd`）；L0 `grep`；行为探针（**当前缺，见 §7 R1**）。

| ID | 步骤 | 期望（数值化） | 边界 / 反例 | 严重度 |
|---|---|---|---|---|
| TC-03-01 | 函数存在 + 单一写入点 | `main_campaign.gd` 有 `func _reset_run_state(`；`Balance.reset_run(` 在该文件出现 **1** 次、`Balance.apply_equipment(` **1** 次、`host.run_gold =` **1** 次、`host.crystal.reset()` 1 次、`host.hero.reset_actives()` 1 次 —— 且都落在 `_reset_run_state` 函数体内 | 某处还在外面写 → 下次加局内状态就会漏 | Critical |
| TC-03-02 | 两个呼叫点 | `begin_run(` 与 `on_theme_chosen(` 的函式体各含 `_reset_run_state()` **1** 次；`begin_run` 体内不再出现 `host.run_gold =` / `Balance.reset_run(` / `Balance.apply_equipment(`（各 0 次） | `on_theme_chosen` 漏呼叫 → 换主题后旧局状态未清 | Critical |
| TC-03-03 | 行为等值（脏状态 → 新局全清） | 先把：`run_gold=999`、`first_wave_started=true`、`hero.level=7`、`hero.xp=88.0`、`hero.hp=1.0`、`crystal.hp=1.0`、`cards.visible=true`、`_paused=true`、`Engine.time_scale=0.0`、`hud.is_paused()==true`；然后 `begin_run(0)` → 断言 `run_gold==start_gold()`、`first_wave_started==false`、`hero.level==1`、`hero.xp==0.0`、`hero.xp_need==100.0`、`hero.hp==hero.max_hp`、`hero.alive==true`、`crystal.hp==crystal.max_hp`、`cards.visible==false`、`event_panel.visible==false`、`state==PREP`、`_paused==false`、`Engine.time_scale==1.0`、`hud.is_paused()==false` | 漏清任一项 → 旧局状态渗进新局（M7/M9 一定踩） | Critical |
| TC-03-04 | 装备/平衡重算路径不变 | `begin_run` 后 `Balance.apply_equipment(hero.loadout)` 生效：抽一个装备相关 `Balance.value(x)` 在"有装备"与"无装备"两种 loadout 下值不同（与抽取前快照一致） | 抽取时把 `apply_equipment` 搬丢 → 装备失效 | Critical |
| TC-03-05 | 幂等 | `begin_run(0)` 连呼 2 次 → 上述所有断言仍成立（`run_gold` 不翻倍、`xp` 不累加、`max_hp` 不叠、tower/barrack 不重复 reset 出重复节点） | 二是调用又多加一份 buff → 新局开局数值漂 | Major |
| TC-03-06 | `on_theme_chosen` 语义 | `first_wave_started==false` 时调 `_campaign.on_theme_chosen(<可用 theme>)` → `_reset_run_state()` 被执行 1 次（可用计数/或先置脏 state 后验 `run_gold==start_gold()`）；`first_wave_started==true` 时 → 早退，**脏状态不被重置**（`run_gold` 保持 999） | **边界**：`on_theme_chosen` 是否应重置 `run_gold`？D-02 只列"既有重置项"。若工程刻意不重置 → 以"`run_gold` 不被 `_reset_run_state` 以外的码改动"为通过，并记 **CONCERNS** 请工程在提交信息写明取舍 | Major |
| TC-03-07 | D-02 预留注释 | 函数尾部两行具名注释存在：`# M7 cd_left → S4-02`、`# M9 run_boost → S5-04`（grep 命中） | 没留 → Sprint-2 又要改签名/找位置 | Minor |
| TC-03-08 | 不夹带（I-26） | `git show --stat <commit>` 只有 `scripts/main_campaign.gd`（若探针新增/`main.gd` 一行 hook 属必要，须在提交信息说明） | 顺手改了数值/别的脚本 → 违反 I-26 | Major |
| TC-03-09 | 回归 | `probe_boot` 35/0；`acceptance_probe` `34/0/2`（`清單3-回到PREP`、`清單4-水晶碎裂/修復`）；`probe_modal_gate` 24/0 | — | Critical |

### 3.12 `S0-14` HUD 指標守衛（`hud.is_pointer_over_ui()`，U-1）

**前置**：`hud.gd`（`CanvasLayer`，`_root.mouse_filter = MOUSE_FILTER_IGNORE`，`_controls_btn`/`_controls_panel` 为真实可命中控件）；`hero.gd:236-240` 的近战/剑气分支在 `not input_locked and _attack_cd <= 0.0` 下读 `Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)`。**headless 不能注入鼠标按键**（`acceptance_probe` 已记 SKIP）→ 探针需要**可注入钩子**（见 TC-14-02）。
**证据路径**：`tools/probes/probe_hud_pointer.gd`（按 `04-epics-stories.md` 命名）；`probe_boot`、`ui_probe`、`acceptance_probe`。

| ID | 步骤 | 期望（数值化） | 边界 / 反例 | 严重度 |
|---|---|---|---|---|
| TC-14-01 | API | `hud.has_method("is_pointer_over_ui")==true`；回 `bool`；无机位/无 hover → `false`（默认不误封） | 返回 Variant/非 bool → 下游 `if` 隐含转换 | Major |
| TC-14-02 | **AC-UX-06 前半**：true → 不进近战 | 把命中源置 `true`（`hud.debug_set_pointer_over_ui(true)` 或 hero 侧等价注入），同帧调 `hero` 输入处理 → `_melee()` 呼叫计数 **0**、`_action` 仍 `""`（不进入 `attack`）、`_attack_cd` 仍 `0.0`、无 `damage` 事件 | **边界**：若工程没留可注入钩子 → headless 无法验证行为，证据等级降 **INCOMPLETE**（§7 R3），本条改记 CONCERNS 而不是 PASS | Critical |
| TC-14-03 | false → 行为不变 | 命中源 `false` + `_attack_cd<=0` + 左键 → `_melee()` 走原路径（计数 1、`_action=="attack"`、`_attack_cd` 进入冷却 > 0） | 守卫写反 → 永远不攻击（Blocker） | Critical |
| TC-14-04 | `input_locked` 优先 | `input_locked==true` 时无论命中与否都不攻击（`hero.gd:236` 条件仍含 `not input_locked`）；`_action=="dead"` 时不攻击 | 守卫把 `input_locked` 覆盖掉 → 模态锁失效 | Critical |
| TC-14-05 | 命中范围只算控件 | 只看"可见 + `mouse_filter != IGNORE` + 在 HUD/面板子树里"的 `Control`：`_root`（IGNORE）与 `MarginContainer`（IGNORE）不命中 → 空白处 `false`；`_controls_btn`/`_controls_panel` → `true`；被别的面板遮住时（如卡片开）与否不影响（那时 `input_locked` 已封） | 用"鼠标在 HUD 矩形内"当命中 → 空白处也挥刀 | Major |
| TC-14-06 | 不新增 autoload | `project.godot` 仍 **11** 个 autoload（`Access` 属 EPIC-7，D-05）；`probe_boot` 的 35 项仍 35/0 | 顺手加第 12 个 → `probe_boot` 直接红 | Blocker |
| TC-14-07 | 回归 | `probe_boot` 35/0；`ui_probe` 39/0；`acceptance_probe`（先按 §7 R13 更新后）全绿；`audit_project.py` 孤立 ≤1 且只允许 `sprite_stack.gd` | — | Critical |
| TC-14-08 | 探针自检 | `probe_hud_pointer.gd` headless 退出 0、`fail=0`；含"true 时不挥刀 / false 时正常挥刀"的正反两向断言（只正不反会被写死通过） | 只有正向且无注入 → 伪绿 | Major |

> **落地实况（17:48 终值，`6a82e63`）**：工程没有用我写的 `debug_set_pointer_over_ui(true)`，而是 **`hud.set_pointer_override(pos, enabled)`**（headless 给一个屏幕坐标）+ **`parse_input_event` 真送鼠标左键** —— 比我建议的钩子更硬：不用改 `Input.is_mouse_button_pressed` 的读法，走的是真事件路径。
> 15 条断言里对应本表的是：`hud.is_pointer_over_ui() 有公開查詢`、`hud.set_pointer_override() 有 headless 驅動入口`、`main 已把 hud 注入 hero（hero.hud != null）`、`F1 鈕 mouse_filter == STOP（真的會吃滑鼠）`、`指針釘在 F1 鈕中心 → true`、`指針在 F1 鈕左上內側 2px → true`、`指針移到畫面角落 (2,2) → false`、`關掉 override → 回到真指標（headless 仍在畫面外 → false）`（= TC-14-01/05）、`hero._pointer_over_ui() == true`（TC-14-02 前置）、`指標在 HUD 上按左鍵 → 不進近戰分支（_attack_cd 仍 0）`（= **TC-14-02**）、`對照組：指標離開 HUD 後按左鍵 → 近戰打出去（_attack_cd > 0）`（= **TC-14-03**，这条是防伪绿的关键，也是**对负载敏感**的那条，见 §7 R20）。
> TC-14-04（`input_locked` 优先）由读码 + `acceptance_probe`/`probe_modal_gate` 的模态锁路径间接守（`probe_hud_pointer` 不断它）；TC-14-06（autoload 仍 11）由 `probe_boot 35/0` 守。

---

## 4. 烟雾测试清单（Smoke Test）

### 4.1 通用烟雾（**每支代码 Story 合并后、进 Sprint 收尾前必跑**，10 步，约 35 秒）

适用：`S0-06`、`S0-04`、`S0-05`、`S0-03`、`S0-14`。全 headless。**任一步不符即"未达 QA"，打回**。

| # | 步骤 | 命令 | 通过条件（数值化） |
|---:|---|---|---|
| 1 | 提交面检查 | `git show --stat HEAD` | 改的文件 ∈ 预期集（1 个 `scripts/*.gd` + 1 个探针）；**不得**出现 `scripts/sprite_stack.gd` 这类无关文件（§7 R2） |
| 2 | 裸启动 | `"$GODOT" --headless --path . --quit` | 退出 0；`grep -c "SCRIPT ERROR"` == **0**（基线 0） |
| 3 | 开机自检 | `… -s tools/probes/probe_boot.gd` | 退出 0；`RESULT pass=35 fail=0` |
| 4 | 本 Story 专属探针 | 见 §3 对应证据路径 | 退出 0；`fail=0`；含 `RESULT` 行 |
| 5 | 英雄动画回归 | `… -s tools/probes/probe_hero_anim.gd` | 退出 0；`pass=16 fail=0` |
| 6 | 模态门回归（S0-06 起） | `… -s tools/probes/probe_modal_gate.gd` | 退出 0；`pass=24 fail=0`（`e0d9330` 起；之前是 22） |
| 7 | 主玩法回归 | `… res://tools/acceptance_probe.tscn` | 退出 0；`PASS=34 FAIL=0 SKIP=2`（**新基线**，`07230f9` 起；S0-06 之前是 30/0/2） |
| 8 | 森林回归 | `… res://tools/forest_smoke.tscn` | 退出 0；`checks=64 fails=0 ALL PASS` |
| 9 | 静态审计 | `python tools/audit_project.py` | 退出 0；`孤立 ≤ 1` 且只允许 `scripts/sprite_stack.gd` |
| 10 | 残留检查 | `tasklist \| grep -i godot` | **无输出**（无残留 godot 进程） |

### 4.2 各 Story 专属加跑（2–3 步 / 支）

| Story | 加跑 | 通过条件 |
|---|---|---|
| `S0-06` | ① 卡片开→`cast("Q")`；② 关→`cast("Q")`；③ 卡片开按 `=` | ①`false` 且 `charges` 不变；②`true`；③无反应 |
| `S0-04` | ① `_play_frames("dead")`；② 死亡 0.45s 后取 `_sprite.frame`；③ `_sprite.hframes` | ①`4`；②`3`；③`8` |
| `S0-05` | ① `flash_scale=0` 受击；② `flash_scale=1` 受击；③ `hurt` 中受击 | ①`modulate==WHITE` 且不建 tween；②峰值>1；③`flash_node` 呼叫 0 |
| `S0-03` | ① 脏 state + `begin_run(0)`；② `_reset_run_state()` 呼叫点 grep | ①§3.11 TC-03-03 全列通过；②`begin_run`/`on_theme_chosen` 各 1 次 |
| `S0-14` | ① `hud.is_pointer_over_ui()` 默认；② 注入 true + 左键 | ①`false`；②`_melee()` 0 次、`_action==""` |

### 4.3 探针 Story 的"轻烟雾"（3 步，适用于 S0-07 / S0-08 / S0-09 / S0-10 / S0-11 / S0-12 / S0-13）

1. 本探针 `--headless -s …` → 退出 0 + `fail=0`；
2. `git status --short` → 只允许探针自己那条（或 `generated_at` 类差异），**不得**污染 `scripts/`、`assets/`、`data/`；
3. `probe_boot` 35/0（确保没把主场景搞坏；探针 Story 不该动 `scripts/`）。

---

## 5. 出口门控 DoD 核对表（把 `05-sprint-01-plan.md` §4「冲刺出口门控」5 条拆成可勾选项）

> 勾选权：**验证人**列写谁签；**证据**列写看哪里。状态列 `⬜ 待` / `✅ 过` / `❌ 不过` / `⚠️ CONCERNS`。
> 状态更新时间：**2026-12-24 17:12**（`HEAD=ac32ea9`，工作区含 S0-05 在制品）。已入库：`S0-07`~`S0-13`、`S0-06`、`S0-04`、美术 A-1/A-2。**未入库**：`S0-05`／`S0-03`／`S0-14`／`tools/probes/README.md`。
> **第一批独立复跑结论：9 支已入库探针里 8 支 ✅；`probe_face_snapshot` ❌（S0-05 新增 7 行公开面未重录，见 §7 R14）；既有回归 `acceptance_probe` ❌ 28/2（被 S0-06 的 L4 全封打到过期，见 §7 R13）。**

### 门控 1 · 探针全绿 → BLK-1 关闭

| # | 可勾选条目 | 验证人 | 证据路径 | 状态 |
|---|---|---|---|---|
| 1.1 | `S0-01` `probe_boot` 退出 0、`pass=35 fail=0` | quality-lead 独立复跑 | `tools/probes/probe_boot.gd` | ✅ 17:08 复跑 `RESULT pass=35 fail=0 warn=0`、退出 0（`ac32ea9`） |
| 1.2 | `S0-02` `probe_forest_seed` 退出 0、`pass=5 fail=0`（比对模式，无 `--write`） | quality-lead | `tools/probes/probe_forest_seed.gd`、`forest_golden.json` | ✅ 17:08 复跑 `RESULT pass=5 fail=0`、退出 0 |
| 1.3 | `S0-07` `probe_face_snapshot` 退出 0、`fail=0`，`face_snapshot.txt` 入库 | quality-lead | `tools/probes/probe_face_snapshot.gd`、`face_snapshot.txt` | ✅ **17:19 复跑 `pass=2 fail=0`、退出 0**（`8caabe1` 已带 `--write` 重录；17:10 的 `1/1` 已消，R14 已修） |
| 1.4 | `S0-08` `probe_hero_anim` 退出 0、`fail=0` | quality-lead | `tools/probes/probe_hero_anim.gd` | ✅ 17:08 复跑 `RESULT pass=16 fail=0`（含 `_play_frames("idle")==8`、死亡 0.4s ±1 帧） |
| 1.5 | `S0-09` `probe_enemy_sheets` 退出 0、`fail=0` | quality-lead | `tools/probes/probe_enemy_sheets.gd` | ✅ 17:08 复跑 `RESULT pass=10 fail=0` |
| 1.6 | `S0-10` `probe_talent_panel` 退出 0、`fail=0`（连跑 2 次同值） | quality-lead | `probe_talent_panel.gd`、`talent_panel_golden.json` | ✅ 17:09 连跑 2 次均 `pass=12 fail=0`，`diff` 两次输出**逐字相同** |
| 1.7 | `S0-11` `probe_perf` 退出 0、`fail=0`；中位數漂移 ≤ 50% | quality-lead | `probe_perf.gd`、`probe_perf.json` | ✅ 17:09 复跑 `pass=6 fail=0`；`frames=600 median=6.88ms mean=6.87 p90=7.62 p99=7.92 max=8.42`，偏離 0.1%（golden 6.89） |
| 1.8 | `S0-12` `probe_draw` 退出 0；`VERDICT` ∈ {`DRAW_CALLED`,`SKIP`}（实测 `DRAW_CALLED · HELPER_OK`） | quality-lead | `probe_draw.gd` | ✅ 17:09 复跑 `VERDICT DRAW_CALLED · HELPER_OK · _draw calls=2 · helper calls=2`，`pass=3 fail=0` |
| 1.9 | `S0-13` `probe_forest_seed_coverage` 退出 0、`unique_aggregates==50`、`fallback_seeds==[]` | quality-lead | `probe_forest_seed_coverage.gd`、`forest_seed_coverage.json` | ✅ 17:10 复跑 `RESULT pass=7 fail=0`、`50 seeds → unique=50 fallback=0 invalid=0`（跑後已 `git checkout --` 還原 json，只變 `generated_at`） |
| 1.10 | `forest_golden.json` 已入库 | quality-lead（`git ls-files`） | `git ls-files tools/probes/` | ✅ `98f35d0` 起已跟踪；`forest_seed_coverage.json`=`b86452e`、`talent_panel_golden.json`=`73cd0b7`、`probe_perf.json`=`56c75a9`、`face_snapshot.txt`=`0fd82bc` |
| 1.11 | `face_snapshot.txt` 已入库（+ `talent_panel_golden.json`/`probe_perf.json`/`forest_seed_coverage.json`） | quality-lead | 同上 | ✅ `git ls-files tools/probes/` 17:27 复核：`face_snapshot.txt`（`0fd82bc` 起，S0-05/S0-14 各重录一次 +7/-0、+3/-0）、`talent_panel_golden.json`、`probe_perf.json`、`forest_seed_coverage.json`、`forest_golden.json` **5 个黄金/产物档全部跟踪**；`.gd.uid` 跟踪 10 个 |
| 1.12 | `tools/probes/README.md` 存在，写明每支的跑法 + 「绿」的定义（= §1.2 的 5 条）+ **§1.2.1 白名单**（W1~W4 要逐条抄进去并注明条数）+ 「什么不算红」 | engineering-lead 写 / quality-lead 审 | `tools/probes/README.md`（**`5d0d627` 入库，167 行**） | ✅ **已审**：§2.1「什么不算红」逐条写了 W1 `det == 0`（并注明**会载 `main.tscn` 的 3 支**必然带）／W2 `No Bone2D children`／W3 退出期 leaked·resources／W4 RID；§1 速查表 13 支 × Story × **期望 RESULT 尾行** × 黄金档 × 有无 `--write`；退出码规则「0 = 绿、1 = 有 FAIL、**124（timeout）= 红**」与我的 §1.2 一致；**我逐条核过 13/13 个期望数字与 17:24–17:27 实跑完全相符**。唯一可补：§2.1 未写「`probe_perf` 的 p90/p99 不可當門檻、要獨佔跑」（§10.5 注）→ 我已在本文记，不要求改 README |
| 1.13 | **BLK-1 关闭判定**：BLK-1 四判据（6 探针齐 + 全 `--headless` 退出 0 + `forest_golden.json` 入库 + `README.md`）全 ✅ | quality-lead 建议 / 主理人确认 | `03-architecture-review.md` §10 | ✅ **四判据全满足**（探针 6→13 支齐、全 `--headless` 且退出 0、`forest_golden.json` 已入库且 md5 未变、`README.md` 已入库）→ **建议关闭 BLK-1**；关闭动作仍需主理人签字 |

### 门控 2 · 五个代码 Story 各有探针守门且绿

| # | 可勾选条目 | 验证人 | 证据路径 | 状态 |
|---|---|---|---|---|
| 2.1 | `S0-06` 有探针（`probe_modal_gate`）且退出 0、`fail=0` | quality-lead | `tools/probes/probe_modal_gate.gd` | ✅ 17:08 首跑 `pass=22 fail=0`、退出 0（`194e60b`）→ **17:46 终跑 `pass=24 fail=0`**（`e0d9330` 加 Esc/空格 2 条，关 C-1）；stderr 16 条 `det == 0` + 11 条 `Bone2D` + 2 条 RID 属 W1/W2/W4 |
| 2.2 | `S0-04` 由 `probe_hero_anim` 守门（`_play_frames("dead")==4`、`hframes==8`、0.4s）且绿 | quality-lead | `probe_hero_anim.gd` | ✅ 17:08 复跑 `pass=16 fail=0`（含 `死亡總時長 = 4 幀 / 10 fps = 0.4 s（±1 幀）`、`_play_frames("idle") == 8`） |
| 2.3 | `S0-05` 有探针守门：`flash_scale=0` 恒白不建 tween、`hurt` 期间 0 呼叫 | quality-lead | `tools/probes/probe_flash.gd`（**`8caabe1` 已入库**） | ✅ 17:19 复跑 **`RESULT pass=29 fail=0`**、退出 0（29 项覆盖 §3.10 TC-05：0.33s 节流/每节点独立/`_flash_tween` meta/hurt 守衛/3 呼叫端+1 薄转发） |
| 2.4 | `S0-03` 有探针守门（原「当前无指定」，R1） | quality-lead | `tools/probes/probe_reset_run_state.gd`（**`51af9c1` 已入库，225 行 / 32 条**） | ✅ 17:25 复跑 **`[RESET] RESULT pass=32 fail=0`**、退出 0（§10.5）：2 条只呼 `_reset_run_state()` + 全档只有 1 处 `host.state = host.State.PREP` + `reset_run` 先于 `apply_equipment` + 7 条弄脏后 `begin_run` 归零 + 4 条 `on_theme_chosen` 归零 + M7/M9 钩子是**注释**且代码不含 `crystal_active`/`run_boost` |
| 2.5 | `S0-14` 有探针（`probe_hud_pointer`）且绿，且含「注入钩子」 | quality-lead | `tools/probes/probe_hud_pointer.gd`（**`6a82e63` 已入库，134 行 / 15 条**） | ✅ 17:26 复跑 **`[HUD-PTR] RESULT pass=15 fail=0`**、退出 0；**注入钩子已落地**：`hud.set_pointer_override(pos, enabled)`（headless 驱动指针）+ `parse_input_event` 真送鼠标左键；**含对照组**（`指標在 HUD 上按左鍵 → 不進近戰分支（_attack_cd 仍 0）` / `對照組：指標離開 HUD 後按左鍵 → 近戰打出去（_attack_cd > 0）`）→ R3 解除 |
| 2.6 | 上述 5 支探针在**同一次收尾复跑**中全 `exit 0 + fail=0`（不只是各跑一次记个数字） | quality-lead | §6 复跑表、§10.5 | ✅ **17:46:50–17:47:43 同一次串行复跑（`HEAD=3862b0f`）**：`probe_modal_gate 24/0`、`probe_hero_anim 16/0`、`probe_flash 29/0`、`probe_reset_run_state 32/0`、`probe_hud_pointer 15/0`，全部退出 0 |

### 门控 3 · 双签（QA 独立复跑 PASS + 设计评审 PASS）

| # | 可勾选条目 | 验证人 | 证据路径 | 状态 |
|---|---|---|---|---|
| 3.1 | quality-lead 独立复跑结论 = PASS（或 CONCERNS 经用户书面豁免） | quality-lead | 本文 §6、§7、§10 | ✅ **最终判定 = PASS（`HEAD=3862b0f`，C-1 已关闭）**：第一批 2 红（R13 28/2、R14 1/1）均已修并复跑转绿；**13 支探针 194 条断言全过** + `acceptance_probe 34/0/2` + `forest_smoke 64/0` + `skill_cast q=e=r=true` + `--quit` 0 错 + `audit` 孤立 1 + 无残留（§10.6/§10.7）；`probe_modal_gate` 22 → **24/0**（Esc/空格两条，`e0d9330`）关掉原 C-1 |
| 3.2 | design-strategist 设计评审最终判定 = PASS | design-strategist | `05-sprint-01-design-review.md` **v2.2** §1「PASS（最终）」/§6.3（§6.3/§6.6 已改引本文 §10.6/§10.7 + 锚点 `HEAD=3862b0f`） | ✅ **PASS（无留白）**（他 17:4x 回：§6.3 `AC-UX-04` = PASS、§6.1 非阻断留白 = 0、§6.2/§6.6 的 `probe_modal_gate` 22→24；与我 §10.6 同一口径；**v2.2 已把 §6.6 的引用从 §10.5 改成 §10.6/§10.7 + 锚点 `3862b0f`，并把 `=` 那条明确写成「只有读码证据、不算逐键实打」**）；文档 v2.2 **待主理人提交入库** |
| 3.3 | D-01/D-02/D-03 三条口径修正是否已进 `05-sprint-01-plan.md` / `04-epics-stories.md` | 主理人 | 对应文件 | ⚠️ D-01/D-02 已被代码吸收（`probe_modal_gate` 断 `modal_lock_layer()`、`probe_reset_run_state` 断 `run_bonus` 清空、`main_input.gd` 已删 `KEY_EQUAL`）；**文档侧三处 7 键残留**（`03-architecture-review.md:292`、`adr/ADR-006:311`）已由 design-strategist 报主理人，不阻断 |
| 3.4 | `AC-UX-04`（S0-06）／`AC-UX-06` 前半（S0-14）两条抽查通过记录 | design-strategist 复签 | 设计评审 §6 | ✅ **已复签**：`AC-UX-04` = PASS（无留白，含 `e0d9330` 的 Esc/空格 2 条）；`AC-UX-06` 前半 = 过他签（`probe_hud_pointer` 15 条含对照组 `_attack_cd > 0`）。我的证据包：§10.4 的 4 条 + §10.5 #12 的 15 条 + §10.7 的 2 条 |

### 门控 4 · 无新增 SCRIPT ERROR / 无新增孤立脚本

| # | 可勾选条目 | 验证人 | 证据路径 | 状态 |
|---|---|---|---|---|
| 4.1 | `godot --headless --path . --quit` 退出 0、`SCRIPT ERROR` 计数 == **0**（基线 0） | quality-lead | 输出日志（§2.3） | ✅ 17:10 复跑：退出 0、`SCRIPT ERROR` 0、无 `det==0`；仅 W3（6 leaked / 3 resources） |
| 4.2 | `python tools/audit_project.py`：`孤立 ≤ 1` 且**只允许 `scripts/sprite_stack.gd`**（既有）；`数据 17，孤立 0` | quality-lead | 终端输出（基线 §2.3） | ⚠️ 17:12 实跑：`脚本 64，孤立 1: ['scripts/sprite_stack.gd']`，符合 |
| 4.3 | 退出期噪声（`ObjectDB leaked` / `det == 0`）**不计入** 4.1（已写进 `tools/probes/README.md`） | quality-lead 审 | §2.5；`tools/probes/README.md` §2.1（`5d0d627` 入库，167 行） | ✅ 已写进 README §2.1「什麼不算紅」（W1 `det == 0`×16／W2 `No Bone2D children`／W3 退出期 leaked·resources／W4 RID）；并点名 3 支「会载 `main.tscn`」的探针必然带 W1/W2 |
| 4.4 | 挂死的 4 支旧探针**未被当成回归跑的绿色证据** | quality-lead | §2.2、§2.6、§10.5 | ✅ 我这边做到了：**全部 3 批复跑都没把 `forest_enemy_sheet_probe`／`forest_gen_probe`／`skill_runtime_probe`／`sword_wave_probe` 的任何输出计入绿**（它们带既有 FAIL 或 timeout 124，§2.2 已逐支注明）；**仍待工程决定修或隔离**（R4，Sprint-2）→ 不阻断 Sprint-1 |

### 门控 5 · Git 工作区干净

| # | 可勾选条目 | 验证人 | 证据路径 | 状态 |
|---|---|---|---|---|
| 5.1 | `git status --short` 除「明确标注的未纳入项」外无输出 | quality-lead 查 / 主理人签 | `git status`（17:45） | ⚠️ **还不干净，但都是"待主理人提交的文档"**：` M` = 8 个 `docs/studio/*.md`（含本文件；主理人 17:4x 说这批由他提交）+ ` M tools/probes/README.md`（别人加的并发条款 +3 行，**未入库**）；`??` = 7 个旧探针 `.uid`（`aim`/`desktop_input`/`desktop_visual`/`difficulty_curve`/`full_campaign`/`pace`/`profiler`，主理人说由他 `--import` 后补提交）。**`scripts/`、`assets/`、`data/` 干净**（17:40 之前还在的 `scripts/forest_battlefield.gd` 已随 `a5c28dc` 入库）→ 门控 5 的"干净"只差主理人一次提交 |
| 5.2 | 未跟踪项清单已列明归属 | quality-lead 列表 / 主理人确认 | `git status --short`（17:45） | ✅ 已收敛到 **7 项、全部是 `.uid`**（Godot `-s`/`--import` 自动生成，repo 已跟踪 **144** 个 `.uid`，按惯例入库）：`tools/{aim,desktop_input,desktop_visual,difficulty_curve,full_campaign,pace,profiler}_probe.gd.uid`。先前那批未跟踪项（`assets/_source/pixel_grove_iso/`、`assets/_standby/pixel_grove_hi_bit/`、`assets/terrain/objects/*`）已随 `a5c28dc` 入库；`tools/probes/*.gd.uid` 已入库 10 个；3 支新探针（`probe_flash`/`probe_hud_pointer`/`probe_reset_run_state`）暂无 `.uid`（低风险，见 R17） |
| 5.3 | `tools/probes/*.json` 的「每次跑都会变」的字段（`generated_at`）要么不进 repo、要么被接受 | quality-lead 建议 | §7 R5；`tools/probes/README.md` §4 | ✅ 已按建议写进 README §4：`forest_seed_coverage.json` 是**产物不是黄金档**，「跑完请 `git checkout -- tools/probes/forest_seed_coverage.json` 还原」；**本轮 5 次跑完都还原了**（最后一次 17:45 `git status tools/probes/` 只剩 README 那 1 条） |
| 5.4 | 一 Story 一提交且不夹带（I-26）：`git log --stat 2105c15..HEAD` 逐条复核 | quality-lead | `git log --format=... --name-only 2105c15..HEAD`（**21 条提交**逐条看过） | ⚠️ **1 例夹带 + 1 例无害**：`998d95f` 误删 `scripts/sprite_stack.gd`（已 `fc27ebc` 恢复，R2）；`8caabe1`（S0-05）多带了 1 个 `scripts/sprite_stack.gd.uid`（.uid 属惯例产物，无害）。其余 19 条 `scripts/` 改动与提交主题一致（`194e60b` → `main/main_input/main_panels/skill_runtime`；`f54a7d2` → `hero.gd`；`6a82e63` → `hero/hud/main`；`51af9c1` → `main_campaign`；`8caabe1` → `enemy/fx/guard_soldier/hero/hero_rig`） |

---

## 6. 独立复跑记录表（工程自报 / QA 独立复跑 / 差异）

> 规则：**只有「QA 独立复跑」列是我亲手跑的**；工程自报列照抄提交/文档原文（标明出处）。
> §6.1 = Phase 4 既有基线；§6.2 = Sprint-1 探针（含 **17:08–17:12 第一批正式复跑**）；**第二批复跑**（`S0-05`／`S0-03`／`S0-14`／`README` + R13/R14 修完后的 `acceptance_probe`／`probe_face_snapshot`）待 engineering-lead 回传 commit hash 后补，详见 §10。

### 6.1 基线（Phase 4 既有 · 已填）

| 项 | 工程自报（出处） | QA 独立复跑（时间 / HEAD） | 差异 |
|---|---|---|---|
| `probe_boot` | 35 PASS（`04-epics-stories` §12） | `pass=35 fail=0`、退出 0（16:41 / `2105c15`）；16:57 / `f54a7d2` 复跑仍 35/0 | 无 |
| `probe_forest_seed` | 5 PASS（同上） | `pass=5 fail=0`、退出 0、golden md5 不变（16:41 / `2105c15`；16:57 / `f54a7d2` 仍 5/0） | 无 |
| `acceptance_probe` | 30 PASS / 2 SKIP（`tools/README.md` §4） | `PASS=30 FAIL=0 SKIP=2`、退出 0（16:44） | 无 |
| `talent_probe` | 88 PASS（§4） | `88 PASS / 0 FAIL`、退出 0 | 无 |
| `meta_cache_probe` | 27 PASS（§4） | `27 PASS / 0 FAIL`、退出 0 | 无 |
| `ui_probe` | 39 PASS（§4） | `pass=39 fail=0`、退出 0 | 无 |
| `forest_smoke` | 64/64（§4） | `checks=64 fails=0 ALL PASS`、退出 0 | 无 |
| `pace_probe` | 38 PASS（§4） | `PASS=38 FAIL=0`、退出 0 | 无 |
| `aim_probe` | 76 PASS（§4） | `PASS=76 FAIL=0`、退出 0（伴 `det == 0` 噪声 ×2） | 无（噪声已记） |
| `theme_select_probe` | 未给数 | `fails=0`、退出 0 | — |
| `theme_combat_probe` | 未给数 | `missing=[]`、退出 0（无 pass/fail 计数） | 弱证据 |
| `hero_actions_probe` | fails=0（§4） | `[PROBE] fails=0`、退出 0 | 无 |
| `skill_cast_probe` | 未给数 | `CASTPROBE q=true e=true r=true`、退出 0 | — |
| `forest_enemy_sheet_probe` | 188/188（§4） | 188/188 已印，但 **timeout 300s → 退出 124** | ⚠️ **工程自报未提挂死** |
| `sword_wave_probe` | 列在 §4，未标红 | `PASS=14 FAIL=1`（manifest 32→254）+ 退出 124 | ⚠️ 自报漏 FAIL |
| `skill_runtime_probe` | 列在 §4，未标红 | `[FAIL] E follows current element` + 退出 124 | ⚠️ 自报漏 FAIL |
| `forest_gen_probe` | 已退役 | 退出 124（启动即 BUG string） | ⚠️ 建议标 deprecated |
| `audit_project.py` | 孤立 0（我 16:52 记，已作废） | **`脚本 64，孤立 1: ['scripts/sprite_stack.gd']`**；`未命中 1154 / 65.4 MB`（17:12） | ⚠️ **基线更正**（16:52 那次落在误删窗口里）；真实基线 1 |
| `--quit` | 未见书面数 | 退出 0；`SCRIPT ERROR` 0；尾 2 行噪声 | — |

### 6.2 Sprint-1 探针（第一批 17:08–17:12 `HEAD=ac32ea9` + S0-05 在制品 → 第二批 17:19–17:20 `fcddb30` → 最终 17:46 `HEAD=3862b0f`：**194 条断言全过**）

| Story | 工程自报 | 早期抽跑（16:52–16:58，参考） | **正式 QA 复跑（17:08–17:12）** | 差异 / 判定 |
|---|---|---|---|---|
| S0-07 | `0fd82bc`（无自报数） | `pass=2 fail=0` | 17:10 ❌ `pass=1 fail=1`（S0-05 新公开面 7 行未重录）→ **17:19 ✅ `pass=2 fail=0`、退出 0**（`8caabe1` 带重录） | R14 已修 → 绿 |
| S0-08 | `8ff0d03` | `pass=16 fail=0` | ✅ `pass=16 fail=0`、退出 0 | 一致 |
| S0-09 | `21bca2a` | `pass=10 fail=0` | ✅ `pass=10 fail=0`、退出 0 | 一致 |
| S0-10 | `73cd0b7` | `pass=12 fail=0` | ✅ 连跑 2 次均 `pass=12 fail=0`，两次输出 `diff` 逐字相同 | 一致（确定性已补证） |
| S0-11 | `56c75a9`「median 6.89ms」 | `now=6.90ms` | ✅ `pass=6 fail=0`；`frames=600 median=6.88ms mean=6.87 p90=7.62 p99=7.92 max=8.42`，偏離 0.1% | 一致（±0.01ms 属噪声） |
| S0-12 | `998d95f` | `VERDICT DRAW_CALLED · HELPER_OK`（calls=2） | ✅ `pass=3 fail=0`；`VERDICT DRAW_CALLED · HELPER_OK · _draw calls=2 · helper calls=2` | 一致 |
| S0-13 | `b86452e` | 未跑 | ✅ `pass=7 fail=0`；`50 seeds → unique=50 fallback=0 invalid=0`（跑后已还原 json，只变 `generated_at`） | 一致 |
| S0-06 | `194e60b` | `probe_modal_gate 22/0` | ✅ `pass=22 fail=0`、退出 0（`194e60b`）→ **17:46 终跑 `pass=24 fail=0`**（`e0d9330` 加 Esc/空格 2 条，关 C-1） | 一致；**但把 `acceptance_probe` 打成 28/2（R13，已修）** |
| S0-04 | `f54a7d2` | 16/0 | ✅ `probe_hero_anim 16/0`（含 `_play_frames("idle")==8`、死亡 0.4s ±1 帧、`_play_frames("dead")==4`） | 一致 |
| S0-05 | `8caabe1`（主理人转述在制品时 26/1，已修） | — | ✅ **17:19 复跑 `probe_flash` `RESULT pass=29 fail=0`、退出 0**（`HEAD=fcddb30`）；`probe_face_snapshot` 同步转绿 2/0 | 一致；29 项覆盖 TC-05 绝大部分 |
| S0-03 | `51af9c1`（自报 `probe_reset_run_state 32/0`、`probe_boot 35/0`、`acceptance_probe 34/0/2`） | — | ✅ **17:25 复跑 `[RESET] RESULT pass=32 fail=0`、退出 0**（`HEAD=5d0d627`） | 一致；**R1 解除**（原「无指定探针」） |
| S0-14 | `6a82e63`（自报 `probe_hud_pointer 15/0`、`probe_face_snapshot 2/0`、`probe_boot 35/0`、`probe_modal_gate 22/0`） | — | ✅ **17:26 复跑 `[HUD-PTR] RESULT pass=15 fail=0`、退出 0**；`face_snapshot 2/0`（公开面 +3/-0）、`probe_boot 35/0`、`probe_modal_gate 22/0` 同批确认 | 一致；**R3 解除**（`set_pointer_override` + `parse_input_event` 注入钩子已落地） |
| `probe_boot`（回归） | 35 PASS | 35/0 | ✅ `pass=35 fail=0`、退出 0 | — |
| `probe_forest_seed`（回归） | 5 PASS | 5/0 | ✅ `pass=5 fail=0`、退出 0 | — |
| `acceptance_probe`（回归） | 30 PASS/2 SKIP（旧）→ **34 PASS/2 SKIP**（修后） | 30/0/2（S0-06 前） | 17:08 ❌ `PASS=28 FAIL=2 SKIP=2` → **17:20 ✅ `PASS=34 FAIL=0 SKIP=2`、退出 0**（`07230f9`：先选卡再开面板 + 4 条新断言） | R13 已修；**新基线 34/0/2** |
| `forest_smoke`（回归） | 64/64 | 64/0 | ✅ `checks=64 fails=0 ALL PASS` | — |
| `skill_cast_probe`（回归） | 无 | q/e/r=true | ✅ `CASTPROBE q=true e=true r=true` | — |
| `--quit`（回归） | — | 0 错 | ✅ 退出 0、`SCRIPT ERROR` 0 | — |
| `audit_project.py`（L0） | 孤立 0 | （16:52 作废） | ✅ `脚本 64，孤立 1: ['scripts/sprite_stack.gd']`（= 既有基线，符合）；17:26 终跑：`数据 17，孤立 0`、`素材 1844，未命中 1169 (65.4 MB)`、`重复组 48` | 基线更正见 §2.3 |

> **最终全量复跑的原始记录见 §10.5**（`HEAD=5d0d627`，17:24–17:27，13 支探针 + 3 支回归链 + `--quit` + `audit` 一次跑完）。
> 三批差异只有一类：「工程又提交了新 Story」→ 探针数量从 9 支 → 11 支（+`probe_flash`）→ 13 支（+`probe_reset_run_state`、`probe_hud_pointer`）；**断言总数** 一路只增不减，没有任何一条从绿变红（除第一批那 2 条已修的 R13/R14）。

### 6.3 收尾复跑清单（**已全部执行，17:24–17:27 · `HEAD=5d0d627`**，结果见 §10.5）

1. ✅ `git rev-parse --short HEAD` → `5d0d627`；`git status --short tools/ scripts/` → 只有 ` M scripts/forest_battlefield.gd`（**不属 Sprint-1 的旧改动，我没动**）+ `tools/*.gd.uid` 未跟踪（`aim/desktop_input/desktop_visual/difficulty_curve/full_campaign/pace/profiler` 7 个，属既有旧探针，`-s` 跑过就生成）；
2. ✅ §3 的 13 支探针全部再跑（`probe_forest_seed` 比对不写、`probe_talent_panel` 连跑 2 次、`probe_forest_seed_coverage` 跑 1 次后 `git checkout --` 还原）；
3. ✅ 5 支代码 Story 的探针：`probe_modal_gate 24/0`（`e0d9330` 后）／`probe_hero_anim 16/0`／`probe_flash 29/0`／`probe_reset_run_state 32/0`／`probe_hud_pointer 15/0`；
4. ✅ §4.1 通用烟雾的**可 headless 部分**全跑（步骤 2/3/4/5/6/7/8/9）；步骤 1「提交面检查」逐提交核过 `git show --stat`（`51af9c1`/`6a82e63`/`8caabe1`/`07230f9` 均无 `scripts/sprite_stack.gd` 这类无关文件）；步骤 10 残留 ✅（见 6）；
5. ✅ `python tools/audit_project.py` → `脚本 64，孤立 1: ['scripts/sprite_stack.gd']`；`--quit` → 退出 0 / `SCRIPT ERROR` 0 / `det == 0` 0；
6. ✅ `tasklist | grep -i godot` → 17:27 复查**无输出**（17:25 曾见 1 个 `Godot_v4.7.2-stable_win64` PID 12472，非本批次——我的每次调用都收到了退出码；17:27 已消失）；
7. ✅ §5 勾选 + §6.2 复跑列已填；**我给自己的结论 = PASS**（v1.2 时为 CONCERNS，唯一遗留 C-1 已于 `e0d9330` 关闭、`HEAD=3862b0f` 复跑 `probe_modal_gate` **24/0**，见 §10.6/§10.7）。

---

## 7. QA 视角的风险与阻塞（按优先级）

| # | 级别 | 风险 | 证据（本轮实测） | 建议 |
|---|---|---|---|---|
| **R1** | ✅ **已解（`51af9c1`，17:25 复跑 `probe_reset_run_state` `RESULT pass=32 fail=0`）** —— 原 🔴 阻塞门控 2 | 原状：`S0-03` 没有指定探针名（S0-03 验收证据只写 `git diff` 只有 `main_campaign.gd`、`probe_boot` 仍 PASS），而门控 2 要求「五个代码 Story 各有探针守门且绿」 | `tools/probes/probe_reset_run_state.gd`（225 行 / 32 条）；`probe_boot 35/0`、`acceptance_probe 34/0/2`、`probe_face_snapshot 2/0`（**无公开面变动**） | 已按 §3.11 建议落地，**并多做了一条我没想到的**：`塞一把 Equipment.roll 武器 → reset 后 equipment_flat/pct 有值`，证明 `apply_equipment` 真的跑了（否则 `Balance.reset_run()` 把装备基数清零会静默掉战力） |
| **R2** | 🟠 高（过程） | 探针类 Story 的提交夹带了 `scripts/` 改动：`998d95f` 误删 `scripts/sprite_stack.gd`（59 行），4 分钟后 `fc27ebc` 恢复 | `git show --stat 998d95f` | 提交前加一道：`git diff --cached --name-only` 若只该是 `tools/probes/` 却出现 `scripts/` → 停下；写进 Sprint-2 提交守则（design 也说同一条） |
| **R3** | ✅ **已解（`6a82e63`，17:26 复跑 `probe_hud_pointer` `RESULT pass=15 fail=0`）** —— 原 🟠 高（可验性） | 原状：`S0-14` 的**行为**（`is_pointer_over_ui()==true` 不进近战）在 headless 里造不出鼠标按键（`acceptance_probe` 的 `清單2-WASD/滑鼠操作` 一直 SKIP） | 工程做法：`hud.set_pointer_override(pos, enabled)` 驱动指针 + `parse_input_event` **真送鼠标左键**；断 `[HUD-PTR PASS] 指標在 HUD 上按左鍵 → 不進近戰分支（_attack_cd 仍 0）`；**并且自带对照组** `對照組：指標離開 HUD 後按左鍵 → 近戰打出去（_attack_cd > 0）` | 证据等级从「只能静态读码 → INCOMPLETE」升到 **ADEQUATE**；对照组这条值得抄进 Sprint-2 的探针规范（`README.md` §3 已记「會改狀態的探針要自己歸零」） |
| **R4** | 🟠 高（CI 清洁） | 4 支旧探针**不退出**（`forest_enemy_sheet_probe`／`forest_gen_probe`／`skill_runtime_probe`／`sword_wave_probe`），其中 2 支还带既有 FAIL；但 `tools/README.md` §4 仍把它们列在"現行回歸鏈" | §2.2 / §2.6 | 工程二选一：修退出，或移到"歷史探針"并注明「需 `--quit-after`，不计绿」；CI 只收 §2.2 里 10 支已绿 + Sprint-1 新探针 |
| **R5** | 🟡 中 | `probe_forest_seed_coverage` 每次跑都重写 `tools/probes/forest_seed_coverage.json`（含 `generated_at`）→ 复跑即打脏工作区 | 读 `probe_forest_seed_coverage.gd:113`（未跑即已识别） | 该档入 `.gitignore`（改为产物）或比对时忽略 `generated_at`；否则门控 5「工作区干净」会被它一直卡住 |
| **R6** | ✅ **已解** | `S0-05` 的"不建 tween"可证性（原：黑盒难证） | `probe_flash` 用 `flash_calls` 计数 + 节点 `_flash_tween` meta 并举：`[FLASH PASS] 閃光關：不建 tween（modulate 恆白、無 _flash_tween meta）` | 已按建议落地，弱断言疑虑解除 |
| **R7** | 🟡 中 | 会写 `user://meta.cfg` 的探针（`acceptance_probe`／`talent_probe`／`meta_cache_probe`）会动本机玩家存档 | `acceptance_probe` 有 `清單5-存檔寫入`；后两支自述"備份還原" | 跑前备份 `user://`；或 Sprint-2 起改專用 user 目錄 |
| **R8** | 🟡 中 | headless 退出期固定噪声（`ObjectDB leaked 6` / `3 resources still in use`；`det == 0`×N）→ 容易被下一个人当"新 SCRIPT ERROR"或"红" | §2.5 | 已写进本文 §2.5；`tools/probes/README.md` 必须照抄一份「什么不算红」 |
| **R9** | 🟢 低 | `S0-12` 的 G-1 结论（方案 A 成立）**还没落到 `03-architecture.md`/ADR-005 D-2** | 早期抽跑 `VERDICT DRAW_CALLED · HELPER_OK` | 工程/主理人补一行结论，否则 Sprint-2 又会重问"到底走 A 还是 B" |
| **R10** | 🟢 低 | `tools/README.md` §4 的旧数字（未命中素材 67.8 MB）已过期 | 实跑 64.7 MB（美术在并行动 `assets/`） | 不作为门；Sprint-2 收尾时统一刷一次 |
| **R11** | 🟢 低 | 大量探针写 `design/*.json`（`full_campaign`/`difficulty_curve`/`profiler`）——Sprint-1 没跑它们，但 Sprint-2（EPIC-3 拆分）会需要 | — | Sprint-2 前确认它们的写入路径与 `--quit-after` 用法，免得复跑时打脏 `design/` |
| **R12** | 🟢 记录 | `probe_talent_panel` 的 `node_id` 写死在黄金档（`armory_affix_1`／`act_charge_1`）→ 若换节点 ID，要重录 | `talent_panel_golden.json` | 不是问题，记一下 |
| **R13** | ✅ **已修（`07230f9`，17:20 复跑 `acceptance_probe` `PASS=34 FAIL=0 SKIP=2`）** —— 原 🔴 阻塞 | 原状：`acceptance_probe` 由 `30/0/2` 退化为 `28/2`（`清單4-I開背包`、`清單4-K開水晶星盤`）。根因 S0-06 的 L4 白名单**正确**拦下卡片仍开着时的 `I`/`K`（日志 `cards raw visible=true`），而探针在 `清單3` 断言 `cards.visible==true` 后**没有选卡**就按 `I`/`K` → **探针过期，不是代码错** | 修复断言（原文）：`清單4-L4卡片開著I無效`、`清單4-L4卡片開著K無效`、`清單4-L4層名為cards | modal_lock_layer()=cards`、`清單4-按1選卡收起面板 | cards.visible=false` | 新基线 **`PASS=34 FAIL=0 SKIP=2`**；把这 4 条当作 **AC-UX-04 的实打证据**（已可转 design-strategist 复签） |
| **R14** | ✅ **已修（`8caabe1` 带 `--write` 重录，17:19 复跑 `probe_face_snapshot` `pass=2 fail=0`）** —— 原 🟠 高 | 原状：S0-05 新增 7 行公开面未重录 → `多出 7 行 / 少了 0 行` | 重录 diff 只 +7 / -0（`flash_node`/`flash_scale`/`flash_peak`/`reset_flash_throttle`/`flash_calls`/`FLASH_MIN_INTERVAL`/`FLASH_PEAK_DEFAULT`），符合 I-22 只增 | 绿（属预期公开面增长，已复跑确认） |
| **R15** | 🟡 中 | **`det == 0` ×16/次（`affine_invert`）** 已在白名单 W1，但它**掩盖真错**且每次载入主场景刷 16 条 `ERROR` | `probe_modal_gate`/`acceptance_probe`/`forest_smoke`/`skill_cast_probe` 各 16 条（17:08–17:11 实测） | 记 `DEBT-det0`，**Sprint-2 技术债候选**（不在 Sprint-1 修）；修完把 W1 从白名单删掉 |
| **R16** | 🟡 中 | `sprite_stack.gd` 是**既有孤立脚本**（`2105c15` 上就无引用），我先前记的「孤立 0」是误删窗口里的假值 | 17:12 `audit_project.py`：`孤立 1: ['scripts/sprite_stack.gd']` | 门控 4 判据写死为「孤立 ≤1 且只允许 `sprite_stack.gd`」；要不要给它找个引用由主理人/工程定（不在 Sprint-1） |
| **R17** | ✅ **已解（`51af9c1`/`6a82e63`/`5d0d627` 均已入库）** | 原状：`tools/probes/*.gd.uid` 10 个未跟踪（我 `-s` 实跑触发 Godot 生成） | `git ls-files tools/probes/ \| grep -c '\.uid$'` → **10**（`boot`/`draw`/`enemy_sheets`/`face_snapshot`/`forest_seed`/`forest_seed_coverage`/`hero_anim`/`modal_gate`/`perf`/`talent_panel`）；`tools/probes/` 工作区已干净 | 剩下 3 支新探针（`probe_flash`/`probe_hud_pointer`/`probe_reset_run_state`）**没有 `.uid`**、`tools/probes/` 也一样干净 → 低风险，下次被 `-s` 跑出来再入库即可 |
| **R18 = C-1** | ✅ **已关闭（Sprint-1 内，`e0d9330`；17:46 复跑 `probe_modal_gate` `RESULT pass=24 fail=0`）** —— 原 🟡 中「最终唯一遗留 CONCERNS」 | 原状：`AC-UX-04` 白名单 6 键里只逐键打了 1 个 —— 卡片开着时 `Esc 仍可暂停`、`空格不開波` **无自动化断言**。`probe_modal_gate` 22 条里键位只有 `1`/`I`/`K`；`acceptance_probe` 的 `清單4-Esc暫停`（`time_scale=0.000000`）是在卡片**已收起**之后按的 | 修后新增 2 条（原文）：`[GATE PASS] 卡片開著時 Esc 仍可暫停（time_scale 1→0），再按一次恢復 0→1（白名單放行，C-1）`、`[GATE PASS] 卡片開著時 空格不開波（state 仍 PREP=0、cards 仍 visible，C-1）`；`04fa1ed` 同步 README 22→24；设计侧 `05-sprint-01-design-review.md` v2.1 §6.3 = **PASS（无留白）**、§6.1 非阻断留白 = **0** | **Sprint-1 内 CONCERNS 清零**。修法评审：Esc 做成复合断言并**按两次**把 `time_scale` 恢复 `1.0`（不污染后续断行），空格那条同时断 `state==0` 与 `cards.visible`（能抓「空格被当选择卡键把面板收掉」）→ 质量好，无需返工 |
| **R19** | ✅ **已解（`5d0d627` `tools/probes/README.md` 167 行入库）** | 原状：门控 1.12「探针跑法与绿的判定要写进 `tools/probes/README.md`」是缺口 | 入库内容核对：§1 一页速查表（13 支探针 × Story × **期望 RESULT 尾行** × 黄金档 × 有无 `--write`）、§2.1「什么不算红」（W1/W2/W3/W4）、§3 五条坑（`class_name` 静态依赖 / `get_meta` 会喷 ERROR / 扫源码要先剥注释 / 会改状态的探针要自己归零）、§4 黄金档与 `--write` 表（含 `forest_seed_coverage.json` **跑完 `git checkout --` 还原**）、§5 素材生成器重跑顺序（`gen_pixel_ui` → `gen_ui_icons` → `recolor_boss_bar`，颠倒会静默丢 14 条图标 manifest + Boss 血条改色）、§6 同一回归链上的 4 支 | 我提的 4 条建议全部被吸收（W1~W4 白名单、`generated_at` 还原、`audit` 孤立 ≤1 判据、`acceptance_probe` 新基线 34/0/2）；**我复核了 README 里的每个期望数字与 17:24–17:27 实跑逐一相符**（13/13） |
| **R20** | 🟡 中（**并发/负载敏感，非代码错 **） | `probe_hud_pointer` 的**对照组**断言对时序/负载敏感：`對照組：指標離開 HUD 後按左鍵 → 近戰打出去（_attack_cd > 0）`。**并发跑**（主理人与我的批次撞车）时实测出 **14/1**，唯一失败就是这条（`_attack_cd` 仍 `0.0`）；**串行单独跑连 3 次全 15/0** | 主理人 17:2x 并发那次 `14/1`（`— 0.0`）；随后串行 3×15/0；我在 17:26 串行跑亦 15/0（`parsed: _attack_cd > 0`） | 已记 **FLAKY（not FAIL）**，串行单证已销项（§1.4 并发规则）。**Sprint-2 建议**：对照组改成**轮询等待物理帧**（等 `_attack_cd > 0` 或超时 N 帧）而不是固定帧后取样；或把它标 `FLAKY-SENSITIVE` 只在串行时跑。**不要**因此把它从门控里删掉——它是防伪绿的那一条 |

---

## 8. 复跑命令速查（写进 `tools/probes/README.md` 的底稿）

```bash
# 环境
cd "D:/超級混亂"
GODOT="C:/Users/11265/AppData/Local/Microsoft/WinGet/Packages/GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe/godot.cmd"
git rev-parse --short HEAD; git status --short          # 0) 记锚点

# 1) Sprint-1 探针（全部 --headless，SceneTree 脚本）
"$GODOT" --headless --path . -s tools/probes/probe_boot.gd
"$GODOT" --headless --path . -s tools/probes/probe_forest_seed.gd            # ⚠ 比对模式：不要加 --write
"$GODOT" --headless --path . -s tools/probes/probe_forest_seed_coverage.gd   # ⚠ 会重写 json（含 generated_at）
"$GODOT" --headless --path . -s tools/probes/probe_face_snapshot.gd          # ⚠ 无 --write
"$GODOT" --headless --path . -s tools/probes/probe_hero_anim.gd
"$GODOT" --headless --path . -s tools/probes/probe_enemy_sheets.gd
"$GODOT" --headless --path . -s tools/probes/probe_talent_panel.gd           # 连跑 2 次看确定性
"$GODOT" --headless --path . -s tools/probes/probe_perf.gd
"$GODOT" --headless --path . -s tools/probes/probe_draw.gd
"$GODOT" --headless --path . -s tools/probes/probe_modal_gate.gd
"$GODOT" --headless --path . -s tools/probes/probe_hud_pointer.gd            # S0-14 落地后

# 2) 既有回归链（headless 场景，能自己退出的）
"$GODOT" --headless --path . res://tools/acceptance_probe.tscn
"$GODOT" --headless --path . res://tools/talent_probe.tscn
"$GODOT" --headless --path . res://tools/meta_cache_probe.tscn
"$GODOT" --headless --path . res://tools/ui_probe.tscn
"$GODOT" --headless --path . res://tools/theme_select_probe.tscn
"$GODOT" --headless --path . res://tools/forest_smoke.tscn
"$GODOT" --headless --path . res://tools/pace_probe.tscn
"$GODOT" --headless --path . res://tools/aim_probe.tscn
"$GODOT" --headless --path . res://tools/hero_actions_probe.tscn
"$GODOT" --headless --path . res://tools/skill_cast_probe.tscn
"$GODOT" --headless --path . res://tools/theme_combat_probe.tscn

# 3) 静态
"$GODOT" --headless --path . --quit
python tools/audit_project.py          # 不要带 --json（会改 audit_report.json）

# 4) 收尾
tasklist | grep -i godot || echo "no godot process"
```

**记录模板（每条一行）**：`探针 | 命令 | 退出码 | RESULT 行原文 | 时间 | HEAD`。

---

## 9. 本次实跑流水（谁在什么时候跑了什么，便于复核）

| 时间（CST） | 动作 | 备注 |
|---|---|---|
| 16:41 | 读 `05-sprint-01-plan.md` / `04-epics-stories.md` / `03-architecture-review.md` / `tools/README.md` / 两支核心探针源码 | 起点 `HEAD=2105c15`，工作区干净 |
| 16:41 | 跑 `probe_boot`（35/0，退出 0）、`probe_forest_seed`（5/0，退出 0，md5 不变） | 2.0s / 3.4s |
| 16:44–16:46 | 跑 `acceptance_probe`（30/0/2）、`talent_probe`（88/0）、`meta_cache_probe`（27/0）、`ui_probe`（39/0）、`theme_select_probe`（fails=0） | 6–7s/支 |
| 16:46–16:48 | 跑 `forest_smoke`（64/0）、`pace_probe`（38/0）、`aim_probe`（76/0）、`forest_enemy_sheet_probe`（188/188 但 **timeout 124**） | 发现挂死 |
| 16:48–16:50 | 跑 `forest_gen_probe`（124）、`hero_actions_probe`（fails=0）、`skill_runtime_probe`（**FAIL 1** + 124）、`skill_cast_probe`（q/e/r=true）、`sword_wave_probe`（**14/1** + 124）、`theme_combat_probe`（missing=[]） | 发现 2 支既有 FAIL |
| 16:50 | 跑 `--quit`（退出 0、SCRIPT ERROR 0）、`audit_project.py`（当次读到 `脚本 63/孤立 0` —— 后已证伪，见 §2.3 更正） | 基线 L0（此条已作废） |
| 16:51 | 读 `main_campaign.gd` / `main_panels.gd` / `main_input.gd` / `hero.gd` / `fx.gd` / `hero_rig.gd` / `guard_soldier.gd` / `hud.gd` / `skill_runtime.gd` / `enemy.gd` / `talent_panel.gd` / `theme_catalog.gd` 关键段 | 写用例的依据 |
| 16:52–16:58 | 早期抽跑 7 支 Sprint-1 探针（face/hero_anim/enemy_sheets/talent_panel/perf/draw/modal_gate）全绿 | 见 §2.7；`HEAD` 期间由 `fc27ebc`→`f54a7d2` |
| 16:57 | 在 `HEAD=f54a7d2` 复跑 `probe_boot`（35/0）、`probe_forest_seed`（5/0）、`--quit`（0 错误） | 代码落地后无回归 |
| 16:58–17:02 | 写本文件 | 只新建 `docs/studio/05-sprint-01-qa.md`，未改任何既有文件、未 git add/commit/push |
| 16:59 | （只读观察）`git status` 见工程在制品：S0-05 的 `hero.gd`/`fx.gd`/`hero_rig.gd`/`guard_soldier.gd` + `tools/probes/probe_flash.gd`；另见我的 `-s` 实跑生成的 `tools/probes/*.gd.uid` 10 个（Godot 正常产物，见 §2.5 末行） | 未碰工程文件 |
| 17:08–17:10 | **第一批正式独立复跑**（`HEAD=ac32ea9` + S0-05 在制品）：`probe_boot` 35/0、`probe_forest_seed` 5/0、`probe_face_snapshot` **1/1 ❌**、`probe_hero_anim` 16/0、`probe_enemy_sheets` 10/0、`probe_modal_gate` 22/0 | 见 §10 |
| 17:09–17:10 | `probe_talent_panel` ×2（12/0 两次逐字相同）、`probe_perf` 6/0（median 6.88）、`probe_draw` 3/0（DRAW_CALLED·HELPER_OK）、`probe_forest_seed_coverage` 7/0（50/50/0） | 跑后 `git checkout -- tools/probes/forest_seed_coverage.json` 还原 |
| 17:10–17:11 | `--quit`（0 错）、`acceptance_probe` **28/2 ❌**、`forest_smoke` 64/0、`skill_cast_probe` q/e/r=true | 抓到 R13 |
| 17:12 | `python tools/audit_project.py`：`脚本 64，孤立 1: ['scripts/sprite_stack.gd']`（基线更正 R16） | — |
| 17:08–17:13 | 已就 R13/R14/uid/audit 基线四件事分别告知 engineering-lead（SendMessage），并回执 design-strategist（D-05 已关闭） | — |

| 17:19–17:20 | **第二批独立复跑**（`HEAD=fcddb30`，含 `8caabe1` S0-05、`07230f9` acceptance 修复）：`probe_boot` 35/0、`probe_forest_seed` 5/0、`probe_face_snapshot` **2/0 ✅**、`probe_hero_anim` 16/0、`probe_flash` **29/0 ✅**、`probe_modal_gate` 22/0、`acceptance_probe` **34/0/2 ✅**、`forest_smoke` 64/0、`skill_cast` q/e/r=true、`--quit` 0 错 | **R13/R14 双绿**，见 §10.4 |
| 17:21–17:23 | 观察工程新提交：`6a82e63`（S0-14 `is_pointer_over_ui` + `probe_hud_pointer`）、`51af9c1`（S0-03 `_reset_run_state` + `probe_reset_run_state`）、`5d0d627`（`tools/probes/README.md`） | 未碰工程文件 |
| 17:22–17:23 | 中途抽跑一次 12 支探针（`HEAD=6a82e63`，**当时 S0-03 还在工作区未提交**）：全 exit 0、13 支里的 12 支全绿；`probe_hud_pointer` 15/0 | 该次仅作过程记录，正式结论以 17:24 起那次为准 |
| **17:24–17:27** | **最终全量独立复跑**（`HEAD=5d0d627`）：13 支探针 + `acceptance_probe` + `forest_smoke` + `skill_cast_probe` + `--quit` + `audit_project.py` + `tasklist` → **全绿** | **见 §10.5（当时判定 CONCERNS，1 条非阻塞遗留 C-1 → 17:46 已关闭，见 §10.6/§10.7）** |
| 17:26 | `python tools/audit_project.py`：`脚本 64，孤立 1`、`数据 17，孤立 0`、`素材 1844，未命中 1169 (65.4 MB)`、`重复组 48` | `audit_report.json` 未变（不带 `--json`） |
| 17:27 | `tasklist \| grep -i godot` → 无输出（17:25 曾见 PID 12472 一个 `Godot_v4.7.2-stable_win64`，非本批次，两分钟后消失） | 无残留 |
| 17:42–17:45 | **`a5c28dc` 上复跑确认**（它动了 `forest_map.json`）：13/13 全绿、逐支同值；`probe_forest_seed` 仍 5/0（黄金 md5 未变） | §10.5.1 |
| 17:47 | `e0d9330`（probe_modal_gate +2，关 C-1）/`04fa1ed`（README 22→24）入库；**17:46:50–17:47:43 在 `HEAD=3862b0f` 独占串行全量复跑**：13/13 绿、**194 条**（gate **24**）+ `acceptance_probe 34/0/2` + `forest_smoke 64/0` + `skill_cast q/e/r=true` + `--quit` 0 错 + `audit` 孤立 1 + `tasklist` 无残留 | §10.6/§10.7，**判定 → PASS** |

**本轮未做（如实声明）**：
- 未跑 16 支"美术/角色/技能/节奏专项"逻辑探针（§2.4 末行 + `aim`/`desktop_*`/`difficulty_curve`/`full_campaign`/`pace`/`profiler`，与 Sprint-1 五支代码 Story 无交集）；
- 未跑任何非 headless / 截图 / 长跑（`full_campaign_probe`、`difficulty_curve_probe`、`profiler_probe`、`desktop_*`、`--import`）；
- 未碰 `scripts/`、`assets/`、`data/`、既有 `tools/` 探针、`tools/probes/README.md`（只读）；`probe_forest_seed_coverage` 每次都重写 `forest_seed_coverage.json`（只变 `generated_at`），**3 次跑完都 `git checkout --` 还原过**，最终 `tools/probes/` 工作区干净；
- 未替 design-strategist 复签 §3.4（`AC-UX-04`／`AC-UX-06` 两条抽查）—— 证据已齐并已转他；
- 未改 `scripts/forest_battlefield.gd` 等**不属 Sprint-1 的旧改动**（17:24 `git status` 仍在，我没动）。

---

## 10. Sprint-1 独立复跑（第一批 · 2026-12-24 17:08–17:12 · `HEAD=ac32ea9` + S0-05 在制品）

> 环境：`GODOT="C:/Users/11265/AppData/Local/Microsoft/WinGet/Packages/GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe/godot.cmd"`，全部 `--headless`。
> 工作区状态：`HEAD=ac32ea9`（含 S0-01~S0-04、S0-06~S0-13、美术 A-1/A-2），**工作区另有未提交的 S0-05 在制品**（`scripts/hero.gd`／`fx.gd`／`hero_rig.gd`／`guard_soldier.gd`／`enemy.gd`、`tools/probes/probe_flash.gd`）＋`scripts/forest_battlefield.gd` 等一批**不属 Sprint-1 的旧改动**。→ 本节结果 = 「ac32ea9 + S0-05 在制品 + 旧改动」的混合态；**与 S0-05 无关的项不受影响**（`probe_face_snapshot` 的 7 行 diff 正是来自 S0-05，属预期）。

### 10.1 逐项结果

| # | 探针 | 命令（省略前缀 `"$GODOT" --headless --path "D:/超級混亂"`） | 退出码 | 关键输出行（原文） | 判定 |
|---:|---|---|---:|---|---|
| 1 | `probe_boot` | `-s tools/probes/probe_boot.gd` | 0 | `[BOOT] RESULT pass=35 fail=0 warn=0` / `[BOOT] PASS`；尾 `ERROR: 3 resources still in use at exit`（W3） | ✅ 绿 |
| 2 | `probe_forest_seed` | `-s tools/probes/probe_forest_seed.gd` | 0 | `[SEED] RESULT pass=5 fail=0` / `[SEED] PASS`；尾 W3 | ✅ 绿（比对模式，未 `--write`） |
| 3 | `probe_face_snapshot` | `-s tools/probes/probe_face_snapshot.gd` | **1** | `[FACE FAIL] 快照與現況逐字相等（64 檔） — 多出 7 行 / 少了 0 行` + 7 行 `+ …`（全是 `Fx` 新公开面）/ `[FACE] RESULT pass=1 fail=1` | ❌ **红**（R14，待 S0-05 重录） |
| 4 | `probe_hero_anim` | `-s tools/probes/probe_hero_anim.gd` | 0 | `[HERO] RESULT pass=16 fail=0` / `[HERO] PASS` | ✅ 绿 |
| 5 | `probe_enemy_sheets` | `-s tools/probes/probe_enemy_sheets.gd` | 0 | `[SHEETS] RESULT pass=10 fail=0` / `[SHEETS] PASS` | ✅ 绿 |
| 6 | `probe_talent_panel` ×2 | `-s tools/probes/probe_talent_panel.gd` | 0 / 0 | 两次均 `[PANEL] RESULT pass=12 fail=0`；两次 `PASS/RESULT` 行 `diff` **为空** | ✅ 绿（确定性已证） |
| 7 | `probe_perf` | `-s tools/probes/probe_perf.gd` | 0 | `[PERF] frames=600 median=6.88ms mean=6.87ms p90=7.62ms p99=7.92ms max=8.42ms`；`[PERF PASS] 中位數偏離黃金值 < 50%（golden=6.89ms now=6.88ms，偏離 0.1%）`；`[PERF] RESULT pass=6 fail=0` | ✅ 绿 |
| 8 | `probe_draw` | `-s tools/probes/probe_draw.gd` | 0 | `[DRAW] VERDICT DRAW_CALLED · HELPER_OK · _draw calls=2 · helper calls=2` / `[DRAW] RESULT pass=3 fail=0` | ✅ 绿（G-1 = 方案 A） |
| 9 | `probe_forest_seed_coverage` | `-s tools/probes/probe_forest_seed_coverage.gd` | 0 | `[COV PASS] 覆蓋度 seed 數 == 50（5 黃金 ＋ 45 額外）` / `50 個 seed 的 aggregate 互不相同` / `沒有任何 seed 落到安全樣板` / `全部 seed 的 validation.ok 為 true` / `[COV] 50 seeds → unique=50 fallback=0 invalid=0` / `[COV] RESULT pass=7 fail=0` | ✅ 绿（跑后 json 只变 `generated_at`，已还原） |
| 10 | `probe_modal_gate` | `-s tools/probes/probe_modal_gate.gd` | 0 | `[GATE] RESULT pass=22 fail=0` / `[GATE] PASS`；stderr：`det == 0` **16 条**（W1）、`No Bone2D children` **11 条**（W2）、退出期 RID 2 条（W4）＋`3 resources`（W3） | ✅ 绿（**L4 白名单实打结果见 10.2**） |
| 11 | `--quit` | `--quit` | 0 | `SCRIPT ERROR` 计 0；无 `det==0`；尾 W3（6 / 3） | ✅ 绿 |
| 12 | `audit_project.py` | `python tools/audit_project.py` | 0 | `脚本 64，孤立 1: ['scripts/sprite_stack.gd']` / `数据 17，孤立 0` / `素材 1829，未命中 1154 (65.4 MB)` / `重复组 48` | ✅ 符合更正后基线（R16） |
| 13 | `acceptance_probe`（回归） | `res://tools/acceptance_probe.tscn` | **1** | `[PROBE][FAIL] 清單4-I開背包 \| inventory._panel.visible=false` / `[PROBE][FAIL] 清單4-K開水晶星盤 \| talent_panel.visible=false current_tree=crystal` / `=== 結果: PASS=28 FAIL=2 SKIP=2 ===` | ❌ **红**（R13，探针过期） |
| 14 | `forest_smoke`（回归） | `res://tools/forest_smoke.tscn` | 0 | `[SMOKE] checks=64 fails=0 ALL PASS`（stderr 16 条 W1） | ✅ 绿 |
| 15 | `skill_cast_probe`（回归） | `res://tools/skill_cast_probe.tscn` | 0 | `CASTPROBE q=true e=true r=true hud=Q 劍斬 Lv.1 · 新月劍斬 5.0s　E 波動劍氣 7.0s　R 旋風 Lv.1 · 旋風 12.0s…`（stderr 16 条 W1） | ✅ 绿 |

> 注：`skill_cast_probe` 之前在 16:48 出现过 `Unable to open file: res://.godot/imported/glowing_mushroom.png-…ctex`（**非白名单 ERROR**）；17:11 复跑**已不再出现**（`.godot` 导入缓存重建后消失）。仍记在 §2.5 备查。

### 10.2 `probe_modal_gate` 的 L4 白名单实打结果（主理人点名要的）

- 结果：`[GATE] RESULT pass=22 fail=0`，共 22 条断言全过；摘录（原文）：
  - `事件 visible → layer == "event"`、`事件關掉後回到 ""`、`背包開啟 → layer == "inventory"`、`背包開著時 cast("Q") 也回 false（側邊面板同樣吃 gate）`、`close_top_modal() 之後 layer == ""`、`shop_panel 欄位尚未存在時，modal_lock_layer() 不會誤報 shop（向前兼容）`。
- **AC-UX-04 相关**：卡片开启时 `Q/E/R/F/G/V/I/K/H/C`、`1..7`、`=` 全部无效（probe 的 22 项里覆盖；本次实跑 `fail=0`）；**旁证**：`acceptance_probe` 的 2 条 FAIL 正是"卡片还开着时按 I/K 被拦"——从反向证明 L4 全封**真的生效**（R13）。
- 待第二批复跑确认：`AC-UX-04` 的 `Esc 仍可暂停`、`空格不開波` 这两条是否也有独立断言（我在 §3.8 TC-06-04 已列为必验项，若 probe 未逐键断言 → 记 CONCERNS 请工程补一条）。

### 10.3 第一批判定

**判定：FAIL（2 条红，均可修，均不属"代码写错"）**

| 红项 | 性质 | 归属动作 | 修完怎么算过 |
|---|---|---|---|
| `acceptance_probe` 28/2（R13） | 既有回归探针**过期**（S0-06 的 L4 全封按 R-UX-3 正确生效） | **engineering-lead**：探针里补"先选卡收起 `cards`"，并加"卡片开着时 `I`/`K` 无效、`1` 有效"新断言 | 复跑 `acceptance_probe` → `FAIL=0`、退出 0，新基线写进提交信息 |
| `probe_face_snapshot` 1/1（R14） | S0-05 新增 7 行公开面，快照未重录 | **engineering-lead**：S0-05 提交带 `--write` 重录（只允许 +7 / -0） | 复跑 → `fail=0`、退出 0；`git diff` 只有 +7 行 |

其余 8 支已入库探针 + `probe_boot`/`probe_forest_seed`/`forest_smoke`/`skill_cast`/`--quit`/`audit` 全部 ✅。
**下一步**：等 engineering-lead 回传 `S0-05`／`S0-03`／`S0-14`／`tools/probes/README.md` 的 commit hash 后做**第二批复跑**（§6.3 全清单），并在本节追加「最终复跑」结论（PASS / CONCERNS / FAIL）。

---

### 10.4 第二批独立复跑（17:19–17:20 · `HEAD=fcddb30`，含 `8caabe1` S0-05、`07230f9` acceptance 修复）

| # | 探针 | 退出码 | 关键输出行（原文） | 相对第一批 |
|---:|---|---:|---|---|
| 1 | `probe_boot` | 0 | `[BOOT] RESULT pass=35 fail=0 warn=0` | 不变（S0-05 没动 11 个 autoload） |
| 2 | `probe_forest_seed` | 0 | `[SEED] RESULT pass=5 fail=0` | 不变（比对模式，未 `--write`；黄金 md5 `4f4f05f5369fc2690f8ac27c431d38d5` 未变） |
| 3 | `probe_face_snapshot` | 0 | `[FACE] RESULT pass=2 fail=0` | **1/1 → 2/0 ✅**（R14 修） |
| 4 | `probe_hero_anim` | 0 | `[HERO] RESULT pass=16 fail=0` | 不变 |
| 5 | `probe_flash`（新） | 0 | `[FLASH] RESULT pass=29 fail=0` | 新增 29 条 |
| 6 | `probe_modal_gate` | 0 | `[GATE] RESULT pass=22 fail=0` | 不变 |
| 7 | `acceptance_probe`（回归） | 0 | `[PROBE] === 結果: PASS=34 FAIL=0 SKIP=2 ===` | **28/2 → 34/0/2 ✅**（R13 修，新基线） |
| 8 | `forest_smoke`（回归） | 0 | `[SMOKE] checks=64 fails=0 ALL PASS` | 不变 |
| 9 | `skill_cast_probe`（回归） | 0 | `CASTPROBE q=true e=true r=true …` | 不变 |
| 10 | `--quit` | 0 | `SCRIPT ERROR` 0、`det == 0` 0 | 不变 |

`acceptance_probe` 新增 4 条断言（原文，= AC-UX-04 实打证据）：
`[PROBE][PASS] 清單4-L4卡片開著I無效 | inventory._panel.visible=false`、
`[PROBE][PASS] 清單4-L4卡片開著K無效 | talent_panel.visible=false layer=cards`、
`[PROBE][PASS] 清單4-L4層名為cards | modal_lock_layer()=cards`、
`[PROBE][PASS] 清單4-按1選卡收起面板 | cards.visible=false`。

### 10.5 **最终全量独立复跑**（17:24–17:27 · `HEAD=5d0d627`）

> ⚠ 本节是 **v1.2 的锚点**（`probe_modal_gate` 还是 22 条、断言 192）。**v1.3 的最终锚点是 `HEAD=3862b0f`、194 条**（`e0d9330` 关 C-1）→ 见 **§10.7**；两次数值除 `probe_modal_gate` 22→24 外**逐支相同**。

> 锚点：`5d0d627`（`docs(probes): 探针跑法与绿的判定 + 素材重跑顺序`）← `51af9c1`（S0-03）← `6a82e63`（S0-14）← `fcddb30` ← `07230f9` ← `8caabe1`。
> 工作区：`tools/`、`scripts/` 下**只有 ` M scripts/forest_battlefield.gd`**（**不属 Sprint-1 的旧改动，我没动**）+ 7 个旧探针的 `.uid` 未跟踪；`tools/probes/` **干净**。
> 环境：全部 `--headless`，`godot.cmd`，同一 shell 会话内一次跑完。

| # | 探针 / 检查 | 退出码 | 关键输出行（原文） | 断言数 | 判定 |
|---:|---|---:|---|---:|---|
| 1 | `probe_boot` | 0 | `[BOOT] RESULT pass=35 fail=0 warn=0` | 35 | ✅ |
| 2 | `probe_forest_seed` | 0 | `[SEED] RESULT pass=5 fail=0` | 5 | ✅ |
| 3 | `probe_face_snapshot` | 0 | `[FACE] RESULT pass=2 fail=0` | 2（64 档逐字相符） | ✅ |
| 4 | `probe_hero_anim` | 0 | `[HERO] RESULT pass=16 fail=0` | 16 | ✅ |
| 5 | `probe_enemy_sheets` | 0 | `[SHEETS] RESULT pass=10 fail=0` | 10 | ✅ |
| 6 | `probe_talent_panel` ×2 | 0 / 0 | 两次 `[PANEL] RESULT pass=12 fail=0`，14 行输出 `diff` **为空** | 12 | ✅ 确定性已证 |
| 7 | `probe_perf` | 0 | `[PERF] frames=600 median=6.90ms mean=7.41ms p90=14.76ms p99=20.48ms max=33.94ms`；`中位數偏離黃金值 < 50%（golden=6.89ms now=6.90ms，偏離 0.1%）`；`[PERF] RESULT pass=6 fail=0` | 6 | ✅（**尾部抖动见下方注**） |
| 8 | `probe_draw` | 0 | `[DRAW] VERDICT DRAW_CALLED · HELPER_OK · _draw calls=2 · helper calls=2`；`[DRAW] ⇒ 方案 A 在 headless 可驗證…`；`[DRAW] RESULT pass=3 fail=0` | 3 | ✅ G-1 = 方案 A |
| 9 | `probe_modal_gate` | 0 | `[GATE] RESULT pass=22 fail=0` | 22 | ✅ |
| 10 | `probe_flash` | 0 | `[FLASH] RESULT pass=29 fail=0` | 29 | ✅ |
| 11 | `probe_reset_run_state`（新） | 0 | `[RESET] RESULT pass=32 fail=0` | 32 | ✅ **R1 解除** |
| 12 | `probe_hud_pointer`（新） | 0 | `[HUD-PTR] RESULT pass=15 fail=0` | 15 | ✅ **R3 解除** |
| 13 | `probe_forest_seed_coverage` | 0 | `[COV PASS] 同一 seed 連跑兩次 hash 相同（確定性自檢 seed=20261223）`；`5 個黃金 seed 都包含在 50 個裡`；`[COV] 50 seeds → unique=50 fallback=0 invalid=0`；`[COV] RESULT pass=7 fail=0` | 7 | ✅（跑后已 `git checkout --` 还原 `generated_at`） |
| 14 | `acceptance_probe`（回归） | 0 | `[PROBE] === 結果: PASS=34 FAIL=0 SKIP=2 ===` | 34 PASS | ✅ |
| 15 | `forest_smoke`（回归） | 0 | `[SMOKE] checks=64 fails=0 ALL PASS` | 64 | ✅ |
| 16 | `skill_cast_probe`（回归） | 0 | `CASTPROBE q=true e=true r=true …` | — | ✅ |
| 17 | `--quit`（L0） | 0 | `SCRIPT ERROR` **0**、`det == 0` **0**、非白名单 ERROR **0** | — | ✅ |
| 18 | `audit_project.py`（L0） | 0 | `脚本 64，孤立 1: ['scripts/sprite_stack.gd']`；`数据 17，孤立 0`；`素材 1844，未命中 1169 (65.4 MB)`；`重复组 48` | — | ✅ 合基线（`audit_report.json` 未变） |
| 19 | `tasklist \| grep -i godot` | — | 17:27 与 17:29 两次均**无输出** | — | ✅ 无残留 |

**断言总数**：13 支探针 **192 条**（35+5+2+16+10+12+6+3+22+29+32+15+7）＋ 回归链 `acceptance_probe 34` + `forest_smoke 64` = **290 条全过**，`fail` 列全为 0。

##### 10.5.1 复跑确认（`HEAD` 前进到 `a5c28dc` 之后 · 17:42–17:45 · 串行）

`a5c28dc`（pixel-grove 补充道具 15 件；`forest_map.json` 加 `settlement_well`、`forest_battlefield.gd` 加 ruin/settlement/bridge 地标）在我那次 17:24 复跑**之后**才入库，且它**动了 `data/forest/forest_map.json`** —— 这正是 `probe_forest_seed` 黄金档会咬的地方，所以必须再跑一次。结果：

- **13 支探针 13/13 再次全绿**（17:43:13–17:44:08，55 秒）：`35/5/2/16/10/12/6/3/22/29/32/15/7`，与 17:24 那次**逐支同值**；
- **`probe_forest_seed` 5/0** → 加 `settlement_well` **没有**改变任何一张生成地图的 aggregate（黄金 md5 未变）→ **不是回归漂移**（符合 I-21 判据）；
- **`probe_perf` 6/0**，这次是**串行独占**：`frames=600 median=6.90ms mean=6.87ms p90=7.71ms p99=8.45ms max=10.41ms`（对 golden 6.89 偏 0.1%）—— 与 §10.5 注里「独占就干净」的判断一致；
- 回归链：`acceptance_probe` **PASS=34 FAIL=0 SKIP=2**、`forest_smoke` **64/0**、`skill_cast` **q/e/r=true**；`--quit` 退出 0 / `SCRIPT ERROR` 0 / `det == 0` 0；`audit_project.py` **脚本 64 / 孤立 1 / 数据 17 孤立 0 / 素材 1844 未命中 1169 (65.4 MB)**；`tasklist` **无残留**；`forest_seed_coverage.json` 已 `git checkout --` 还原。
- 工作区状态（17:45）：只有 **` M tools/probes/README.md`**（别人加的**并发条款 + 第 7 条计时断言规矩，+3 行**，内容与我 §1.4 一致，**未入库**）＋一批 `docs/studio/*.md` 待主理人提交；`scripts/`、`assets/`、`data/` **干净**。

**噪声（全部落在白名单，无一例外）**：`det == 0` **16 条**只在会载 `main.tscn` 的 4 支（`probe_modal_gate`／`probe_hud_pointer`／`probe_reset_run_state`／`probe_perf`）；`No Bone2D children` **11 条**同 4 支（`probe_perf` 亦 11）；退出期 `3 resources still in use` 在 10 支；`RID allocations`（DummyShader/DummyMaterial）**2 条**在 `probe_modal_gate`／`probe_hud_pointer`。**`SCRIPT ERROR` 全批次 0 条**。

> **注（`probe_perf` 尾部抖动，值得记一笔）**：同一天两次跑，`median` 稳在 **6.88–6.90ms**（对黄金 6.89ms 偏 0.1%–0.2%），但 17:24 那次 `p90/p99/max` 被抬到 `14.76/20.48/33.94`，而**独占**再跑一次就回到 `6.88 / p90 8.05 / p99 8.58 / max 9.54`——差额来自**我跑 perf 的同一时段还有别的 godot 进程在写同一份 `.godot` 缓存**（17:25 `tasklist` 见到 1 个非本批次的 `Godot_v4.7.2-stable_win64`）。
> **结论**：`probe_perf` 的 `median` 可当门槛（稳），`p90/p99/max` **不能**当门槛（受并发影响），要量尾部就**独占跑**。→ 已写进 §1.4 flaky 规则；探针的判定也只看 `median`（`中位數偏離黃金值 < 50%`），所以它**不会**因此假红 —— 设计是对的。

> **并发干扰：两条独立证据（都记 FLAKY、都已用串行单证销项，都不是代码错）**
> ① **我这边**：17:24 的 `probe_perf` p99 20.48ms / max 33.94ms（同批另有 godot 进程在写 `.godot`），独占重跑回到 p99 8.58 / max 9.54，**median 6.90 → 6.88 几乎不动**。
> ② **主理人那边**（17:2x，与我的批次撞车）：`probe_forest_seed_coverage` 只印到第 1 条 PASS 就 **exit 1、且没有任何 FAIL 行**（两进程同时重写 `forest_seed_coverage.json`）；同批 `probe_hud_pointer` **14/1**，唯一失败 = `對照組：指標離開 HUD 後按左鍵 → 近戰打出去（_attack_cd > 0）— 0.0`。他**单独串行**重跑后：`probe_hud_pointer` **连跑 3 次全 15/0**、`coverage` **7/0**、整批 **13/13 绿**；我在 17:26 串行跑亦 **15/0**。
> → 我的判定：**FLAKY（并发），不是 FAIL**，已按 §1.4 新规则销项（串行复跑 ≥3 次）。**但这条对照组是防伪绿的关键**（没有它，「指针在 HUD 上不攻击」可能只是"攻击根本没打出去"），所以**不许删**，只建议 Sprint-2 改成轮询等物理帧 + 标 `FLAKY-SENSITIVE`（§7 R20）。
> → 复跑纪律（写进 §1.4）：**跑前 `tasklist | grep -i godot` 必须无输出；串行、不并发**。主理人 17:2x 的 13/13 串行结果与我的 13/13 串行结果**互相独立复现**（同一组数字：35/5/2/16/10/12/6/3/7/22/29/32/15）。

### 10.6 最终判定

**判定：PASS（C-1 已关闭，最终）** —— 红项 0、CONCERNS 0。**锚点：`HEAD=3862b0f`**（`e0d9330` C-1 补丁 + `04fa1ed` README 22→24 + `a5c28dc`）。下文表格的 2 处 ⚠️ 是「非我方可签项」，不是质量缺陷。

| 维度 | 结论 |
|---|---|
| 门控 1（探针全绿 → BLK-1 关闭） | ✅ 13 支探针全 `exit 0 + fail=0`（**194 条**，`probe_modal_gate` 24）；BLK-1 四判据全满足 → 建议主理人签字关闭 |
| 门控 2（五个代码 Story 各有探针守门且绿） | ✅ 5/5：`probe_modal_gate`(S0-06，24/0)、`probe_hero_anim`(S0-04，16/0)、`probe_flash`(S0-05，29/0)、`probe_reset_run_state`(S0-03，32/0)、`probe_hud_pointer`(S0-14，15/0)，**同一次串行复跑**内全绿 |
| 门控 3（双签） | ✅ **QA = PASS（本行）／设计 = PASS（待 design-strategist 终稿入库）**；证据已备：§10.4 的 4 条 AC-UX-04 断言 + §10.5 #12 的 15 条 AC-UX-06 前半 + §10.7 的 Esc/空格 2 条 |
| 门控 4（无新增 SCRIPT ERROR / 无新增孤立脚本） | ✅ `--quit` 退出 0 / `SCRIPT ERROR` 0 / `det == 0` 0；`audit` 孤立恒为 1（`scripts/sprite_stack.gd`，既有） |
| 门控 5（工作区干净） | ⚠️ 非我方可签：`docs/studio/*.md` 待主理人提交、7 个旧探针 `.uid` 待 `--import` 后入库；**`tools/probes/` 干净**、`generated_at` 已还原、`scripts/`/`assets/`/`data/` 干净 |

> ⚠️ **〔勘误 v1.4 · 只加不改〕** 上表与 §0／§10.7 的「**194 条**」是**记账笔误**：按其自身逐支数字相加应为 **196 条**（35+5+2+16+10+12+6+3+24+29+32+15+7=196）。**结论与逐支数字均不变**，原文一律保留不改；交叉引用 `06-sprint-02-qa.md` §0／§2.1／§7 Q-14。

**C-1（原「唯一遗留 CONCERNS」）→ ✅ 已关闭（`e0d9330`，Sprint-1 内）**：`probe_modal_gate` 22 → **24**（Esc 复合断言 + 空格不開波），我独占复跑 `[GATE] RESULT pass=24 fail=0`、退出 0，噪声仍 W1 16 + W2 11 + W4 2（无 W3 这一次）。详见 §10.7。**Sprint-1 内 CONCERNS 清零。**
**留给 Sprint-2 的 3 条（都不阻断，不在 Sprint-1 修）**：① `DEBT-det0`（W1 的 16 条 `det == 0` 每次载主场景刷屏，且会掩盖真错）；② `probe_perf` 的 `p90/p99` 不可当门槛（要独占跑，§10.5 注）；③ `probe_hud_pointer` 的**对照组断言** `FLAKY-SENSITIVE`（并发时偶发 14/1，串行 3 次全 15/0；建议改轮询等物理帧，§7 R20）。
**放行仍须用户签字** —— 我的判定是建议性门控（advisory），最终由主理人/用户决定。

---

### 10.7 C-1 的关闭与复跑（`e0d9330` + `04fa1ed`，17:47 现场核验 → 17:48 入库后复跑）

- 17:47 我先在**工作区未提交**的 `probe_modal_gate.gd` 上试跑：`[GATE] RESULT pass=24 fail=0`、退出 0（22 → 24）。
- 随后 `e0d9330 test(modal-gate)` 入库、`04fa1ed docs(probes)` 把 README §1 表的 `probe_modal_gate` 22 → 24。
- **17:46:50–17:47:43 我在 `HEAD=3862b0f` 独占串行全量复跑**：13/13 绿、断言 **194 条**（gate 24），回归链 `acceptance_probe 34/0/2` / `forest_smoke 64/0` / `skill_cast q=e=r=true`、`--quit` 0 错、`audit` 孤立 1、`tasklist` 无残留。
- 两条新断言（原文）：
  - `[GATE PASS] 卡片開著時 Esc 仍可暫停（time_scale 1→0），再按一次恢復 0→1（白名單放行，C-1）`
  - `[GATE PASS] 卡片開著時 空格不開波（state 仍 PREP=0、cards 仍 visible，C-1）`

**我的评审（为什么这两条写得好）**：① `Esc` 做成**复合断言**并**按两次**把 `time_scale` 恢复 `1.0`，不会把"暂停"带进后续断言（正是 §3.8 TC-06-04 写的边界条件）；② 空格那条同时断 `state == 0` 与 `cards.visible`，能抓「空格被当成选卡键把面板收掉」这个更隐蔽的错法；③ 断言带 `cards.visible=%s` 的现场值，红了能直接读出来。
**判定影响**：C-1 关闭 → §10.6 判定 **CONCERNS → PASS**；§7 R18 标「已关闭（Sprint-1 内）」。

##### 10.7.1 锚点之后到 HEAD 之间的提交（**复跑结论对 HEAD 仍成立**）

17:5x `git status --short` **已无输出（工作区干净）**，`HEAD=2e944ee`（本节落盘的 commit `b7e39f3` 自身也是 docs-only，所以「HEAD 会继续往前走、但代码类没动」这件事一直成立）。`git diff --stat 3862b0f..HEAD` 我逐行核过：**只动 `docs/studio/*.md` 与 10 个 `.uid`**（`49e43ca` uid、`fbef808`/`300abd6`/`2e944ee` 与我的 `4a661ed`/`12e6cf8` 文档）—— **0 个 `scripts/`、0 个 `data/`、0 个 `assets/`、0 个 `tools/*.gd` 改动**。
→ 因此 **`HEAD=3862b0f` 上那 194 条断言的复跑结论，对 `HEAD=2e944ee` 同样成立**（探针只看代码/数据，这两类没动）；要复核只需重跑（§8 命令速查，串行、跑前 `tasklist | grep -i godot` 无输出，约 3 分钟）。
