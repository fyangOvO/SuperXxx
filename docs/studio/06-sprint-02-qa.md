# Sprint-2 · Wave 1「解阻与治理债」QA 计划（06-sprint-02-qa）

- 文件编号：`SPRINT2-W1-QA` / `docs/studio/06-sprint-02-qa.md`
- 撰写：严守真（quality-lead）　·　日期：2026-12-24 夜
- 口径来源：`06-sprint-02-plan.md`（主理人汇编，**唯一执行口径**）／`04-epics-stories.md`（Story DoD 与卡内注）／`05-sprint-01-qa.md`（**§1.2 绿的 5 条、§1.2.1 白名单 W1~W5、§1.3-5 黄金档重录规则** —— 本文**不重抄**，只写「本波改了什么」）／`tools/probes/README.md`（跑法、期望 `RESULT` 行、W1~W6 —— **不抄**）
- 引擎：Godot **4.7.2.stable.official.ed1daf0bf**（`godot.cmd --headless --path "D:/超級混亂"`）；本波另有 4 处**纯 Python** 校验（S2-07 幂等、terrain manifest 36 条），**不启 Godot**
- 性质：**测试计划 + 门控 + 待填的独立复跑记录**。门控判定是**建议性（advisory）**——我出判定与证据，最终放行由主理人/用户决定。
- 基线锚点：**`d2eb83f`**（`docs(studio): Sprint-2 Wave 1 计划`）——此时 Sprint-1 EXIT 已完成、工作区干净；Sprint-1 的终值是 **14 项全绿**（§2）。
- ✅ **本文当前 = 复跑完成态**（2026-12-24 18:41–18:45，串行独占，跑前 `tasklist | grep -i godot` 无输出、无并发）：**锚点 `HEAD=0b7741d`**。§6 的「QA 独立复跑」列、§5 的勾选、§0 的结论**已全部回填**；计划态阶段的所有「工程自报」数字都已在 §6 逐条**实测复核**（一致 / 差异逐条注明）。

---

## 0. 一句话结论（**已复跑**）

> ✅ **判定：PASS（CONCERNS-1 已由主理人裁定「接受为例外」→ 关闭；未闭合项 0）**　·　**锚点 `HEAD=0b7741d`**　·　2026-12-24 18:41–18:45 串行独占复跑（跑前 `tasklist | grep -i godot` 无输出；全程**未并发**）
>
> **14 支探针 222 条断言全过**（`exit 0` + `fail=0`，含 `probe_hud_pointer` 串行 ×3 同值、`probe_talent_panel` 连跑 2 次同值、`probe_perf` 独占）；**回归链** `acceptance_probe 34/0/2`、`forest_smoke 64/0`、`skill_cast q=e=r=true`；`--quit` exit 0 / `SCRIPT ERROR` 0；`audit_project.py` 脚本 64 / 孤立 1（仅既有 `scripts/sprite_stack.gd`）/ 数据 17 孤立 0；`tasklist` 无残留、工作区干净（`forest_seed_coverage.json` 已还原）。
>
> **本波要证的 5 件事，逐条有命令 + 输出**：
> - **BLK-2 四项判据齐 → 建议关闭**：① `format_version: 2` + `hero_roster` 10 对（`data/themes/index.json` 实测）；② `probe_hero_roster 20/0`（`hero_roster()`／`hero_id_for()` 10 主题 + 未知回 `h0_forest_monkey`）；③ `grep -c 'return "res://assets/sprites/hero_%s_%s.png"' scripts/hero.gd` == **0**；④ `probe_hero_anim 22/0` 且 **48 条 `_atlas_path` 结果全为 `hero_<action>_<DIR>.png`、互不重复、48 张图集全存在**（= 拆前同一集合；`ls assets/sprites | grep -c '^hero_h0'` == **0** 证明 H0 只有别名档）。
> - **`S2-07` 幂等**（我亲手连跑 2 次 `gen_pixel_ui.py`）：两次后 `git status --short assets/ui design/ui-export` **全空**；md5 `manifest f6a9f270…`／`bar_fill_boss 309d57ce…`／`ui_kit_contact abb91c80…` **一字未变**；manifest **36 条 / 14 条 `icon_elem_*` / 键序逐项相同**；旁证两支（`gen_ui_icons.py` `files=14 bad=0 manifest_textures=36`、`recolor_boss_bar.py` `alpha identical: True`）跑完也 **0 改动**。
> - **`DEBT-det0` 真归零（未走备案）**：载 `main.tscn` 的 4 支（`probe_modal_gate`／`probe_perf`／`probe_reset_run_state`／`probe_hud_pointer`）+ `acceptance_probe`／`forest_smoke`／`skill_cast_probe` + `--quit` 的 `det == 0` **全部 0**（Sprint-1 各 16）→ **W1 从白名单删除**；**连 W2 (`No Bone2D children` ×11) 也 0** → **W2 一并删除**。整轮 20 份日志里 `det == 0` / `No Bone2D` 计数**全为 0**。
> - **`probe_hud_pointer` 串行 ×3 稳定 `15/0`**：三次 INFO 完全一致（`guard fired=false frames=8/8`、`control hit=true frames=2/30`）；读码确认对照组**未删、未变松**（`_poll_physics` 有界 30 帧、命中即 PASS，不是「固定帧数赌运气」）。
> - **terrain manifest 36 条**：`objects` 36、旧 21 条**逐条 `==`**、新 15 条**恰为计划那 15 件**、`object_count == 36`、36 条 entry keyset 一致、顶层除 `object_count` 21→36 外其余 11 键相等；`build_props.py --verify` → **15/15 byte-identical**；`qa_props.py` → **14/15**（唯一 FAIL `stone_bridge` 的 `border_clear=false`／`ground_sits=null` 是 **Sprint-1 art 批已记录并已报「待主理人裁定」的既有例外**，非本波引入 → 见 §6.3 CONCERNS-1）。
>
> **残余噪声** = **W3／W4（退出期）+ `probe_hero_anim` 的 W6 ×1**（`hero_id=h1_street_block_patrol`，恰 1 行，证明「每 hero_id 只 warn 一次」）；其余 13 支 + 回归链的 W6 计数 **0**。
>
> **CONCERNS-1（非阻断）→ ✅ 已关闭（主理人 18:5x 裁定「接受为例外，不重生、不动任何数据」）**：`assets/terrain/objects/stone_bridge.png` `border_clear=false`、`ground_sits=null`（340×206 恰为 bbox、四边无 1px 透明留白）→ `qa_props.py` **14/15**；`design/reference/pixel_grove_props/README.md:51` 已写明「处置待主理人裁定（接受为例外 or 加 1px 留白重生 342×208 并改 anchor 171,101 → 需同步 `forest_battlefield.gd`／`asset_specs.json`）」。**本波未引入、不影响本波四条硬验收**。**裁定出处（引这条，别引旧 README）**：`design/art-asset-register.md:325-326`「主理人裁定（2026-12-24）= ① 接受為書面例外（不重生）…改 342×208 需連動 `forest_battlefield.gd`／`asset_specs.json`／anchor，收益為零」。**不走「重生」分支** → §3.7 + `acceptance_probe` + `forest_smoke` 无需为本条重跑。（`design/reference/pixel_grove_props/README.md:51`／`tools/pixel_grove_props/README.md:70` 仍写着「處置待主理人裁定」= **裁定前的旧话**，art-director 已申请 2 行微修 → 见 §7 **Q-15**，**放行前别引那两句当现状**。）
>
> **另 1 条记账更正**：Sprint-1 文档写「13 支 = 194 条」，但按它自己列的逐支数字相加实为 **196**（35+5+2+16+10+12+6+3+24+29+32+15+7）。本文 §2.1 原写的「194 → 220」是按前者推的；**实测本波 222 条 = 196 + 20（`probe_hero_roster`）+ 6（`probe_hero_anim`）** → 逐支数字与 Sprint-1 **完全一致、无回归**（§6.1）。请主理人把 Sprint-1 的「194」按 196 订正（我未改 `05-sprint-01-qa.md` 的既有数字）。

---

## 1. 本波判定口径（在 Sprint-1 之上**只改 3 处**）

### 1.1 「绿」= `05-sprint-01-qa.md` §1.2 的 5 条（原样沿用，不重抄）

退出码 0 ／ 探针自家 `RESULT ... fail=0` ／ 无 `SCRIPT ERROR` 与 GDScript 报错 ／ `ERROR`/`WARNING` 全落白名单 ／ 断言来自实测计数 + SKIP 有理由。
**`timeout` 回 124 = 红**（即使已印出 `N/N`）。

### 1.2 白名单变化（**这是本波最容易踩的口径点**）

| # | Sprint-1 | **Sprint-2 Wave 1** | 复跑时怎么判 |
|---|---|---|---|
| **W1** `det == 0` ×16 | 豁免（每次载 `main.tscn` 固定 16 条） | **已删除**（既成事实：`DEBT-det0` = **`f13c132`** 真归零、**未走备案**） | **任何探针／回归链／`--quit` 出现 `det == 0` = 红**（不再豁免）。原「不可消除 → 最小白名单」备案条款**作废**（工程没走） |
| **W2** `No Bone2D children` | 豁免（`skeleton_2d.cpp:451`，实测 11 条） | **已删除**（`f13c132` 一并归零：`Skeleton2D` 离树建好再 `add_child`） | **出现即红**（0 容忍）。这两个根因都写在 `tools/probes/README.md:71-72`（W1 = `Bone2D.rest` 零矩阵；W2 = 边建边入树） |
| **W3** 退出期 `ObjectDB leaked` / `resources still in use` | 豁免 | 不变 | 计数记录即可 |
| **W4** 退出期 `RID allocations` / `PagedAllocator` | 豁免 | 不变 | 计数记录即可 |
| **W5** Thread destroy | 不豁免（挂死仍红） | 不变 | 出现 = 红 |
| **W6** `hero 專屬圖集缺表 → 回落 H0 相容別名` | —（Sprint-1 无） | **新增，窄豁免**：**只允许 `probe_hero_anim` 出现、且恰 1 行**（证明「每个 `hero_id` 只 warn 一次」） | 我逐支 `grep -c "專屬圖集缺表"`：`probe_hero_anim` == **1**，**其他 13 支 + 回归链 == 0**；别的探针出现 W6 → **红**（那是真 warn，不是豁免） |

> **白名单现状（`f13c132` 之后）**：残余噪声只应有 **W3／W4（退出期）+ `probe_hero_anim` 的 W6 ×1**。W1／W2／W5 出现 = 红。
> **W1 文档同步怎么判（主理人 18:5x **已确认**，写死，复核时不得改判）**：`grep -c "固定 16 條" tools/probes/README.md` 现在 **= 1**（`README.md:71` 的「修前每次載入 `main.tscn` 固定 16 條」是**修前历史值**，合法；engineering 不必改写 README 历史叙述）→ 判据 =「**该 16 只是历史叙述、不是现行豁免**」：**报出该串的行必须同时含「已清零／修前／不再豁免」之一**（当前 `:71` 三者全中 → 过）；若它仍以**现行豁免**形式出现（同行无上述措辞且语境是白名单条款）→ CONCERNS（非阻断）。
> **`--quit` 的 W3 行数按实际计数记**（主理人 18:5x 确认）：W3 是豁免项，行数差异**只记事实、不判红**；不预设「两行」，也不与 Sprint-1 的 `6 leaked / 3 resources` 逐行比对。

### 1.3 重录规则（引 `05-sprint-01-qa.md` §1.3-5，`0a186dd`，不重抄）

`--write` 只在（a）首次建基线、（b）**被测对象确实改了且改动已评审** 时允许；提交信息带**旧值→新值**；重录后**必须用比对模式再跑一次**且 `fail=0`；未写明的重录 = 伪绿。
**本波可能触发重录的三处（先写死，免得事后补理由）**：

| 处 | 预期 | 若真的发生 |
|---|---|---|
| `face_snapshot.txt`（S1-01 +6、S1-03 +1） | **已随提交入库**：`git show --numstat 4087580` = `6 0`、`187c05b` = `1 0`（**全 `+`，0 删**，符合 I-22 只增不改） | 我已核过 numstat；复跑只需 `probe_face_snapshot 2/0` |
| `face_snapshot.txt`（S7-11 改 `FONT_FILES` **值**） | **不应变**——快照只记**声明行（名字）不记值**（`## res://scripts/ui_theme.gd` 段只有 `const FONT_FILES` 一行、无取值） | 若 `face_snapshot` 红了 → 说明动了**公开面**（增删 const/函数），要审不是重录 |
| `talent_panel_golden.json` / `probe_perf.json` | **本波不应变**（无字号/布局改动；`S7-10` 不在本波） | 变了 → 先当红看（属未申报改动） |

### 1.4 串行纪律（硬规则，Sprint-1 已踩）

- **同一工作区禁止并发跑探针**（互抢 `.godot` 缓存与 `forest_seed_coverage.json`）；并发假红记 **FLAKY**，必须**串行单证重跑 3 次**才销项（Sprint-1 §1.4）。
- 我全量复跑在**工程宣告停手之后**才开始；跑前 `tasklist | grep -i godot` **必须无输出**。
- 会重写 `tools/probes/forest_seed_coverage.json`（只 `generated_at`）→ 跑完 `git checkout -- tools/probes/forest_seed_coverage.json`。
- 本波**唯一**写仓库文件的验收是 `S2-07` 的 `python tools/gen_pixel_ui.py`（幂等测试）→ **跑前记 md5、跑后 `git diff --exit-code assets/ui`**（§3.3）；其它 Python 校验只读。

### 1.5 本波**不验**（免得被当漏验）

- **不验「H1 48 表已入库」**：BLK-2 只解锁，本波不落表（`06-sprint-02-plan.md` §2 末行 / §3.2）。
- **不验 `S7-10` 字号 ≥16**（不在本波；黄金档重录规则备用于 Sprint-3）。
- **不验 `fetch_fonts.py` 补丁**（属选项 ① 工具，**非阻断、可拖**，`S7-11` 卡内明文）。
- **不跑 Godot 地形探针** `tools/terrain_probe.gd`（它头注释写「manifest(21物件)」已过时；本波 terrain manifest 只做**纯 Python** 校验；该探针不在回归链、本波不跑 → 记一条「Sprint-3 可顺手同步其注释」，不阻断）。
- **不验 `S1-02`／`S1-05`／`S1-07`／`S3-*`／`S4-*`／`S5-*`／`S2-01~06`**（不在本波）。

---

## 2. 基线（锚点 `d2eb83f` = Sprint-1 EXIT 后，工作区干净）

### 2.1 Sprint-1 终值（**14 项 / 194 条断言** —— 本波往这上面加）

| # | 探针 | Sprint-1 终值（`3862b0f`） | Sprint-2 期望 | 本波变化 |
|---:|---|---|---|---|
| 1 | `probe_boot` | `pass=35 fail=0` | **35/0**（**autoload 仍 11，禁第 12 个**） | 不变 |
| 2 | `probe_forest_seed` | `pass=5 fail=0` | 5/0（比对模式，**不加 `--write`**） | 不变 |
| 3 | `probe_face_snapshot` | `pass=2 fail=0` | 2/0 | 快照已 +6（S1-01）+1（S1-03）入库 |
| 4 | `probe_hero_anim` | `pass=16 fail=0` | **22/0** | **+6 条**（S1-03：`current_hero_id`／H1 回落／`_roster_warned` 恰一键／`_roster_path_cache` 48 条／还原主题）＋**刻意触发 1 行 W6** |
| 5 | `probe_enemy_sheets` | `pass=10 fail=0` | 10/0 | 不变 |
| 6 | `probe_talent_panel` | `pass=12 fail=0`（连跑 2 次同值） | 12/0 | 不变（本波无字号改动） |
| 7 | `probe_perf` | `pass=6 fail=0`（median 6.90） | 6/0 | 不变；**独占跑**（p90/p99 不当门槛） |
| 8 | `probe_draw` | `pass=3 fail=0`（`DRAW_CALLED · HELPER_OK`） | 3/0 | 不变 |
| 9 | `probe_modal_gate` | `pass=24 fail=0` | 24/0 | 不变 |
| 10 | `probe_flash` | `pass=29 fail=0` | 29/0 | 不变 |
| 11 | `probe_reset_run_state` | `pass=32 fail=0` | 32/0 | 不变 |
| 12 | `probe_hud_pointer` | `pass=15 fail=0` | **15/0，串行 3 次稳定** | S2 第 6 项：对照组轮询化 |
| 13 | `probe_forest_seed_coverage` | `pass=7 fail=0`（50/50/0） | 7/0 | 不变（跑完还原本地产物） |
| **14** | **`probe_hero_roster`（新，S1-01）** | — | **20/0** | **+20 条**（`[ROSTER] RESULT pass=20 fail=0`） |

**断言总数：实测 222 条**（复跑后订正；原按 Sprint-1 文档写的「194 → 220」有 2 条记账差 —— 按 Sprint-1 自己的逐支数字相加实为 **194+2=196**：35+5+2+16+10+12+6+3+24+29+32+15+7=196；本波 **196 + 20 + 6 = 222**，逐支与 Sprint-1 完全一致、无回归。**订正建议**：`05-sprint-01-qa.md` 的「194」应作 196）。
**回归链（不变）**：`acceptance_probe` **34/0/2**、`forest_smoke` **64/0**、`skill_cast_probe` **q/e/r=true**、`--quit` 退出 0 / `SCRIPT ERROR` 0 / `det == 0` **0**（本波仍应为 0）、`audit_project.py` **脚本 64 / 孤立 1（仅既有 `scripts/sprite_stack.gd`）/ 数据 17 孤立 0**。
**`--quit` 注意**：Sprint-1 时 `--quit` 的 `det == 0` 本就是 **0**（16 条只在探针载 `main.tscn` 时出现）→ `DEBT-det0` 的计数要看**载 `main.tscn` 的 4 支探针 + `acceptance_probe` + `forest_smoke` + `skill_cast_probe`**，不是 `--quit`。

### 2.2 本波已入库的工程/设计提交（我在计划阶段**只读**过，未跑）

| 提交 | 内容 | 我核过的静态事实（**非探针实测**） |
|---|---|---|
| `4087580` | S1-01 `hero_roster` + `probe_hero_roster.gd`（20 条） | `git show --numstat … face_snapshot.txt` = **6 0**；`grep -c '^\t_check(' probe_hero_roster.gd` = **20**；`data/themes/index.json` 已 `format_version: 2` + `hero_roster` 10 对 |
| `187c05b` | S1-03 `_atlas_path` 走 `hero_id` + `probe_hero_anim` 16→22 + README **W6** | `face_snapshot` numstat = **1 0**（`HERO_ID_ALIAS_ONLY`）；`README.md:33` 期望行已写 `pass=22`；`README.md:75` W6 条已写「恰 1 行」 |
| `a7469a6` | 设计开卡：`S7-10` 注③ 硬引用 `§1.3-5`；`S7-11` 裁定落 `U7`；契约按 `hero_id_for` 未知回 `h0_forest_monkey` 对齐 | `docs` only |
| `1046241` | terrain manifest `objects` 21→36（art-director，纯 python） | `git show --stat` = **+631 / −1**；**我只读预检**（python，未启 Godot）：`old['objects'] == new['objects'][:21]` **True**、15 个新名字恰为 `barrel/campfire/crate/glowing_mushroom/gravestone/mossy_wall/rock/signpost/stone_arch/stone_bridge/stone_column/stonelantern/stump/torch/well`、`object_count==len==36`、36 条 keyset 与旧 12 键一致、顶层其余 12 键逐键相等 → **预检过（正式复跑再跑一遍 `qa_props.py` / `build_props.py --verify`）** |
| `28229ea` | terrain `README` 跟随 objects 21→36（口径修正） | docs only |
| `b57a09d` | 设计评审开卷 `06-sprint-02-design-review.md` v1.0：`S1-01`／`S1-03`／terrain manifest 记 **PASS**；BLK-2 记「证据齐·待 QA 复跑」 | 定稿条件写成「**QA 独立复跑通过**」→ BLK-2 的关闭签字在我这边（§6） |
| `92e9267` | S2-07 `gen_pixel_ui.py` manifest 改**合并式** ＋ boss 血条**已改色则跳过**；`tools/probes/README.md` §5 同步改写；导出图 `design/ui-export/ui_kit_contact.png` 重画为新色 | `git show --stat` = `gen_pixel_ui.py` +116/−…、`README.md` 31 行、`ui_kit_contact.png` 31603→31605（**设计导出图变了 = 我自己复跑时也会重画它 → 复跑前后要看它 diff 是否为空，§3.3 TC-07-11**）；提交信息自报「连跑两次 diff 为空 / manifest md5 `f6a9f27…` / boss `309d57c…` / 36 条键序不变」= **工程自报，未采信**；**我还没读 92e9267 后的 `gen_pixel_ui.py` 正文**（只读 git show 摘要） |
| `1f357fd` | S7-11 `UiTheme.FONT_FILES` 的 `hud`/`ui` 改指已入库 `NotoSansTC-Variable.ttf`（裁定②：不启像素 UI 文字）＋ 缺档 `push_warning` 不静默降级 | `scripts/ui_theme.gd` **+9/−4（只此一档）**；提交信息自报「`grep -rn 'FusionPixel\|ArkPixel' scripts/` 只剩 `ui_theme.gd:9` 一行注释；`probe_boot 35/0`；`probe_face_snapshot 2/0` 且 `face_snapshot.txt` **无 diff**；`--quit` exit 0、SCRIPT ERROR 0、只剩 W3」= **工程自报，未采信**（复跑时我不只看 grep，还要看 `FONT_FILES` 四个值全指向**存在的**档 + `probe_boot` autoload 仍 11） |
| `7cadb59` | art-director：三处重跑顺序注改「顺序无关」（`design/assets-inventory.md`、`docs/studio/04-asset-spec.md`、`design/reference/2026-12-24_elem-icons/README.md`） | **我 18:5x 只读 `grep` 预检**：`grep -cE "整體重寫｜整体重写" tools/probes/README.md` = **0**；三处主口径均已写「顺序无关／重复跑幂等／验收法 `git status --short` 无 diff」，旧说法只以「已作廢／已失效」括注留档 → **TC-07-09 预检过**（正式复跑再引一次） |
| `f6302ea`＋`67b2e7c` | design-strategist：`06-sprint-02-design-review.md` **v1.1** —— `S2-07`（`92e9267`）、`S7-11`（`1f357fd`）**双 PASS**；U7 记落地 A+B；补记 art 顺序注 | 他**独立实跑**了三支生成器（纯 python，无 Godot）：`gen_pixel_ui.py` ×2 后 `assets/ui`／`design/ui-export` 无 diff；md5 `manifest f6a9f270…`／`bar_fill_boss 309d57ce…`／`ui_kit_contact abb91c80…`；`gen_ui_icons.py`（`files=14 bad=0 manifest_textures=36`）＋`recolor_boss_bar.py`（`alpha identical: True`）。**我 18:5x 只读 `md5sum` 复核三值全中**（未跑生成器）→ 采信为**旁证**，我的独立复跑仍要做（§6） |
| `f13c132` | `DEBT-det0`：`scripts/hero_rig.gd` 每根骨 `set_rest(Transform2D(0.0, bone.position))` ＋ `Skeleton2D` 离树建好最后 `add_child` → **`det == 0` ×16 与 W2 ×11 双清零**；`tools/probes/README.md` W1/W2 改「已清零·再出现即红」 | **我 18:5x 只读复核**：`README.md:71-72` 两条已写「已清零／不再豁免」＋根因（`hero_rig.gd::_build_skeleton`）；`:45`/`:85` 复述；`grep -c "固定 16 條"` = **1**（仅 `:71` 修前历史值 → 合法，判据已按此放宽）；工程自报 `probe_boot 35/0`／`probe_hero_roster 20/0`／`probe_hero_anim 22/0`／`probe_face_snapshot 2/0`／`acceptance_probe 34/0/2`／`forest_smoke 64/0`／`skill_cast q=e=r=true`／`--quit` 只剩 W3 两行 = **工程自报，未采信**（真要我自己逐支 grep 计数，§3.5 TC-D01/D07） |
| **在路上** | `probe_hud_pointer` 轮询化（engineering 最后一支） | 18:5x `git status` 空 → **仍不启 Godot**，等「停手」信号 |

---

## 3. 逐 Story 测试用例（7 项）

> 通用约定：`GODOT` 路径、命令前缀、每支的期望 `RESULT` 尾行**一律引 `tools/probes/README.md` §1**（不在此重抄，免得版本漂）。每条实跑都记 **退出码 + 关键输出行 + 时间 + HEAD**。

### 3.1 `S1-01` `hero_roster[theme_id] → hero_id`（`4087580`，BLK-2 判据 1/3、2/3 的一半）

**前置**：`data/themes/index.json` 顶层有 `"format_version": 2` 与 `"hero_roster"`（10 对）；`theme_catalog.gd` 有 `DEFAULT_HERO_ROSTER` / `HERO_ROSTER_FALLBACK` / `CATALOG_FORMAT_SUPPORTED`；新探针 `tools/probes/probe_hero_roster.gd`。

| ID | 步骤 | 期望（数值化） | 边界 / 反例 | 严重度 |
|---|---|---|---|---|
| TC-01-01 | 读 `data/themes/index.json`（python 只读） | `format_version == 2`；`len(hero_roster) == 10`；**10 对逐字**与 `01-design-baseline.md §3.4.1` 一致：`modern_forest→h0_forest_monkey`、`modern_street→h1_street_block_patrol`、`modern_corp→h2_corp_data_reaper`、`ancient→h3_ancient_halberdier`、`xuanhuan→h4_xuanhuan_sect_disciple`、`magic→h5_magic_arcane_magus`、`tech→h6_tech_mech_tech`、`demon→h7_demon_abyss_warlock`、`divine→h8_divine_celestial_paladin`、`chaos→h9_chaos_rift_chimera` | 键写成 `theme_id` 拼错／只写 9 对 → Critical（BLK-2 判据 1 不成立） | Critical |
| TC-01-02 | 跑新探针 | 退出 0；`[ROSTER] RESULT pass=20 fail=0` | `fail>0` → 红 | Critical |
| TC-01-03 | `hero_id_for` 十主题 | 10/10 回值正确；**未知主题（`"zzz_unknown"`）与空串 → `h0_forest_monkey`**（`HERO_ROSTER_FALLBACK`），**不回 `""`、不崩** | 回空串 → Critical（这是 Sprint-2 主理人口径，覆盖 ADR-002 D-11 旧 `""` 约定） | Critical |
| TC-01-04 | `hero_roster()` 回副本 | 拿到返回值后 `dict["modern_forest"] = "tamper"`，再调一次 `hero_roster()` → 仍是 `h0_forest_monkey` | 回同一个字典引用 → Major（外部能改坏单一事实源） | Major |
| TC-01-05 | 「JSON 优先、不一致要 `push_error`」 | 读码 `theme_catalog.gd`：`DEFAULT_HERO_ROSTER[theme] != json` 时 `push_error` 且 `_roster[theme] = roster_hero`（以 JSON 为准）；**当前数据 10 对与内建表一致 → 复跑时不应出现该 `push_error`** | 复跑日志出现 `hero_roster[...] 與 DEFAULT_HERO_ROSTER 不一致` → **红**（数据/内建表漂了） | Major |
| TC-01-06 | `format_version > 2` 显式拒载（D-6） | `CATALOG_FORMAT_SUPPORTED == 2`；`theme_catalog.gd` 有 `format_version > CATALOG_FORMAT_SUPPORTED` → `_catalog_error(...)` 的分支 | **判定口径**：本波**只做读码证据**（不改 repo 的 `index.json` 去测）；要自动化得用临时目录 → 留 Sprint-3，不阻断 | Minor |
| TC-01-07 | 公开面快照 | `probe_face_snapshot 2/0`；`git show --numstat 4087580 -- tools/probes/face_snapshot.txt` == `6 0`（**全新增**，3 const + 3 func） | 若出现 `-` 行 → I-22 违规，审 | Major |
| TC-01-08 | 回归 | `probe_boot 35/0`（**autoload 仍 11**、`EXPECTED_AUTOLOADS` 未加 `Access`）；`acceptance_probe 34/0/2`；`audit_project.py` 孤立 1（仅 `sprite_stack.gd`） | 加第 12 个 autoload → `probe_boot` 直接红 | Blocker |
| TC-01-09 | 提交面（I-26） | `git show --stat 4087580` 只含：`data/themes/index.json`、`scripts/theme_catalog.gd`、`tools/probes/probe_hero_roster.gd`（+`.uid`）、`tools/probes/face_snapshot.txt`、`tools/probes/README.md` | 夹带别的 `scripts/` 行为改动 → 审 | Major |

### 3.2 `S1-03` `hero.gd::_atlas_path()` 改走 `hero_id`（`187c05b`）＋ **BLK-2 四项判据逐条**

**前置**：`hero.gd` 的 `_atlas_path()` 先问 `ThemeCatalog.current_hero_id()`；`hero_id != H0` 且 `hero_<hero_id>_<action>_<DIR>.png` 存在则用；否则回落 **H0 兼容别名** `hero_<action>_<DIR>.png`；`nosword` 活码分支**保留**（`hero.gd:373-377`）。

| ID | 步骤 | 期望（数值化） | 边界 / 反例 | 严重度 |
|---|---|---|---|---|
| **BLK2-1** | **判据 ①**：`data/themes/index.json` 有 `format_version: 2` 且有值 `hero_roster` | 同 TC-01-01（python 只读，`== 2` 且 10 对） | 无 → BLK-2 不关闭 | Blocker |
| **BLK2-2** | **判据 ②**：`ThemeCatalog.hero_roster()`／`hero_id_for()` 可用、10 主题可解析、未知回落 H0 | 同 TC-01-02/03（`probe_hero_roster 20/0`） | 不可用 → BLK-2 不关闭 | Blocker |
| **BLK2-3** | **判据 ③**：`_atlas_path()` 不再有硬编码直回 | `grep -c 'return "res://assets/sprites/hero_%s_%s.png"' scripts/hero.gd` == **0**（**整串、含引号与 `%s_%s`**）；`grep -n "_atlas_path" scripts/hero.gd` 仍只有 1 个定义 + 调用点 | 命中 ≥1 → BLK-2 不关闭（哪怕探针绿，也说明留了直回口） | Blocker |
| **BLK2-4** | **判据 ④**：`probe_hero_anim` 对 H0 别名回落 PASS、**且 48 条路径 == 拆前同一集合** | `probe_hero_anim` 退出 0、`RESULT pass=22 fail=0`；其中 `48 條結果全為 res://assets/sprites/hero_<action>_<DIR>.png` / `48 條圖集檔案全部存在於磁碟` / `48 條路徑互不重複（6×8 無摺疊）` 全 PASS；另**我独立核**：`ls assets/sprites \| grep -c '^hero_h0'` == **0**（H0 只有别名档，所以 48 条必须仍是 `hero_<action>_<DIR>.png`） | 48 条里出现任一条 `hero_h0_forest_monkey_*`（盘上没有）→ 红；任一 `_atlas_path` 结果变了 → 红 | Blocker |
| TC-03-01 | 别名回落行为（H1 缺表） | `[HERO]` 行含：`切到 modern_street 後 current_hero_id() == h1_street_block_patrol`；`H1 缺表時 48 條全回落 H0 相容別名（hero_<action>_<DIR>.png，不覆蓋 H0 檔）`；`H1 缺表警告只記一次（_roster_warned 恰一鍵 h1_street_block_patrol）`；`H1 的 48 個存在性查詢都進了 _roster_path_cache（不重敲 exists）`；`還原主題後 _atlas_path 仍走 H0 別名（不殘留 H1 狀態）` | 缺任一条 → 判 `fail>0`，红 | Critical |
| TC-03-02 | **W6 警告只此一家** | 我逐支 `grep -c "專屬圖集缺表"`：`probe_hero_anim` == **1**；其余 13 支探针 + `acceptance_probe`/`forest_smoke`/`skill_cast_probe`/`--quit` == **0** | 别支出现 W6 → **红**（不是豁免）；`probe_hero_anim` 出现 ≥2 行 → 红（说明「只 warn 一次」坏了） | Major |
| TC-03-03 | `HERO_ID_ALIAS_ONLY` 常量 | `grep -c "HERO_ID_ALIAS_ONLY" scripts/hero.gd` ≥ **2**（声明+使用）；值 `"h0_forest_monkey"`；`face_snapshot` numstat `187c05b` == `1 0` | — | Minor |
| TC-03-04 | `nosword` 活码**保留**（`06-sprint-02-plan.md` §3.3 备案） | `grep -n "nosword" scripts/hero.gd` 仍有（`hero.gd:373-377` 附近）；提交信息里写明「卡面『删 nosword 死码 :353-357』已过时，不删」；设计侧在复盘修订卡面 | 被盲删 → **红**（`WEAPON_ACTIONS` 依赖） | Critical |
| TC-03-05 | `PIXELLAB_HERO_SKIN` 短路已删 | `grep -n "PIXELLAB_HERO_SKIN" scripts/hero.gd` → **`_atlas_path` 内不再出现**（该旗标仍用于 `_refresh_weapon_overlay`/`_refresh_gear_overlays`，允许存在） | `_atlas_path` 里仍短路 → 判据③不成立 | Major |
| TC-03-06 | 缓存键带 `hero_id` | 读码：`_atlas_texture` 缓存键含 hero_id（换主题不沿用上一个英雄图集） | 换主题后图片串档 → Major | Major |
| TC-03-07 | 回归（S1-03 自报跑过的） | `probe_boot 35/0`；`probe_face_snapshot 2/0`；`acceptance_probe 34/0/2`；`probe_perf 6/0`（独占）；`probe_modal_gate 24/0` | — | Critical |

> **BLK-2 关闭结论**由我写在 §6：**仅当 BLK2-1~4 四条都有命令 + 输出** 才写「建议关闭」，缺一条写「不关闭」。
> 关闭后**解锁**的是 art-director 的 H1 48 表入库（**本波不入库**，别把「已解锁」当「已入库」）。

### 3.3 `S2-07` `gen_pixel_ui.py` 合并式 manifest ＋ 覆盖守卫（工具，无探针）

**前置**：跑前先记现场 md5（**这两个值就是本节的黄金基准**）：
- `assets/ui/manifest.json` → `f6a9f2707245100017ff572d45685d9a`
- `assets/ui/bar_fill_boss.png` → `309d57ce97bd2b6fb117467acd1e4cd8`

| ID | 步骤 | 期望（数值化） | 边界 / 反例 | 严重度 |
|---|---|---|---|---|
| TC-07-01 | 跑前基线 | `md5sum assets/ui/manifest.json assets/ui/bar_fill_boss.png` 与上面两个值相等；`git status --short assets/ui` 空 | 现场已被改过 → 停手问工程，不要往下跑 | Blocker |
| TC-07-02 | **第一次** `python tools/gen_pixel_ui.py` | 退出 0；**`git diff --exit-code assets/ui` 为空**（`git status --short assets/ui` 空） | 有任何 ` M` → 不幂等，红 | Blocker |
| TC-07-03 | **第二次** `python tools/gen_pixel_ui.py`（**连跑两次都要空**） | 同上：`git status --short assets/ui` 空 | 第一次空、第二次不空 → 红 | Blocker |
| TC-07-04 | manifest 结构 | `python -c`：`textures` **36** 条；其中键名含 `elem` 的 **14** 条（`icon_elem_*`）**一条不少**；`list(textures.keys())` **键序**与跑前快照逐项相同 | 36→22（丢 14 条 elem）或 36→32 → **红**（这就是 S2-07 要防的那件事） | Blocker |
| TC-07-05 | boss 血条 | `md5sum assets/ui/bar_fill_boss.png` **仍 `309d57ce97bd2b6fb117467acd1e4cd8`**（不再被还原成 `#7E6098`/`#46345C`） | md5 变 → 红 | Blocker |
| TC-07-06 | 另外两支也幂等 | `python tools/gen_ui_icons.py` → `git status --short assets/ui` 空；`python tools/recolor_boss_bar.py` → 空 | 任一支改了文件 → 红 | Critical |
| TC-07-07 | 读码：合并式写入 | `gen_pixel_ui.py` 不再有 `json.dumps(MANIFEST…)` 直接**整体覆盖** `assets/ui/manifest.json`：`grep -n "write_text(json.dumps" tools/gen_pixel_ui.py` 的那处已改为「先读现有 → 只更新/追加自己的 22 条 → 其余原样保留」 | 仍是整写 → 即使两次跑恰好空（因为现场本来就只有 22 条？不，现场 36 条）→ 早红 | Critical |
| TC-07-08 | docstring | `tools/gen_pixel_ui.py` 首段有重跑提示（「重跑前先读 `design/assets-inventory.md` / `docs/studio/04-asset-spec.md` 的重跑顺序注」或「已顺序无关」——两种写法都接受）；`python -c "import ast,sys;print(ast.get_docstring(ast.parse(open('tools/gen_pixel_ui.py').read())))"` 里能找到 | 无 → Major（不做硬门） | Major |
| TC-07-09 | 四处顺序注已改「顺序无关」（art-director 做） | `grep -cE "整體重寫\|整体重写" tools/probes/README.md` == **0**；`design/assets-inventory.md` / `docs/studio/04-asset-spec.md` / `design/reference/2026-12-24_elem-icons/README.md` 三处旧文案已标「已作廢／已失效」（**允许保留在「已作废」括注里**，只要主口径写明「顺序无关、重复跑幂等、验收法 `git status --short` 无 diff」） | 仍有「必须先跑 / 不能单跑」式**现行**文案（未标作废）→ CONCERNS（非阻断） | Major |
| TC-07-10 | 回归 | `audit_project.py` 孤立仍 **1**（仅 `sprite_stack.gd`）、`数据 17 孤立 0`；素材计数不含新增未命中（跑完 `git status` 除 `tools/probes/forest_seed_coverage.json` 外应无改动） | — | Major |
| TC-07-11 | 导出图确定性 | `design/ui-export/ui_kit_contact.png` 在 `92e9267` 里已被重画（31603→31605 字节，boss 血条新色），**参照 md5 `abb91c80d630c9b75ec63688c7085bdb`**（我在 `67b2e7c` 现场只读 `md5sum` 核过 = 一致；design-strategist 独立实跑也给同值）；**我连跑两次 `gen_pixel_ui.py` 后 `git status --short design/ui-export` 必须为空**、md5 仍 `abb91c80…`。若两次后它又变 → 导出非确定（时间戳/顺序），记 **Major（不阻断 assets）** 并上报工程 | 非空 → Major（写入 §7 风险并回报） | Major |

> ⚠ **风险控制**：TC-07-02 前把 `assets/ui/manifest.json` 与 `bar_fill_boss.png` `cp` 到 `/tmp` 备份；若跑出非空 diff → 立刻 `git checkout -- assets/ui` 还原并**记为红**上报（不要留着污染工作区）。

### 3.4 `S7-11` 字体档对齐（裁定 ②：不启用像素 UI 文字）

**前置**：`scripts/ui_theme.gd:10-11` 现值 `FONT_FILES = {"hud": ".../FusionPixel-12px-proportional.ttf", "ui": ".../ArkPixel-12px-proportional.ttf", "body": ".../NotoSansTC-Variable.ttf", "title": ".../NotoSerifTC-Variable.ttf"}`；`assets/fonts/` 只有两档 Noto。

| ID | 步骤 | 期望（数值化） | 边界 / 反例 | 严重度 |
|---|---|---|---|---|
| TC-11-01 | grep 只剩注释 | 对 `grep -rnE "FusionPixel\|ArkPixel" scripts/` 的**每一行**：去掉 `file:line:` 前缀后 `strip().startswith("#")` 为真（**我写一句 python 判定，不靠眼看**）；且命中行数 ≥1（说明是「留注释说明」而不是全删） | 任一命中行的**代码部分**含 FusionPixel/ArkPixel（如 `FONT_FILES` 里还指着 `.ttf`）→ **红** | Critical |
| TC-11-02 | `FONT_FILES` 不再指不存在的 `.ttf` | 二选一（工程在提交信息写明选了哪个）：**(a)** `FONT_FILES["hud"]`／`["ui"]` 指向磁盘上**存在**的文件（`python -c` 检查 `os.path.exists`）；**(b)** 保留表但 `UiTheme.font()` 对缺档 `push_warning`（读码 + 复跑日志里出现该 warning 的次数 = 每次取字体 1 次？只需「能看见」） | 既不指存在文件、也无 `push_warning` → 红（仍是「写着像素字跑着 Noto」） | Critical |
| TC-11-03 | `probe_boot` 35/0 | `RESULT pass=35 fail=0`；**autoload 仍 11**（不许为字体加第 12 个） | 加 autoload → 红 | Blocker |
| TC-11-04 | `probe_face_snapshot` 2/0 **且不该重录** | `pass=2 fail=0`；`git diff` 里 `face_snapshot.txt` **无改动**（快照只记声明行名、不记 `FONT_FILES` 的值 → 改值不该动快照） | 若红了 / 需重录 → 说明动了公开面（增删 const 或改签名）→ 审，不是「重录就好」 | Critical |
| TC-11-05 | 只改常量与注释（I-26） | `git show --stat <S7-11 commit>`：只 `scripts/ui_theme.gd`（+ 可能 `docs`）；`git show <commit> -- scripts/ui_theme.gd` 的删除行只应是 `FONT_FILES` 两行与相关注释 | 顺手改 `font()` 的 kind/色票/`default_font_size` → **红**（这是 `S7-10` 的地盘） | Critical |
| TC-11-06 | 决策落盘 | `docs/studio/01a-design-decisions.md` 有新编号（design 说落 `U7`）；`grep -n "U7" docs/studio/01a-design-decisions.md` 命中且内容含「S7-11／裁定 ②／放弃像素 UI 文字」 | 无 → CONCERNS（设计侧） | Minor |
| TC-11-07 | 回归 | `acceptance_probe 34/0/2`；`probe_modal_gate 24/0`；`probe_hud_pointer 15/0`（载 `main.tscn`，字体改常量不涉 layout → 不应变） | 变了 → 看是不是 `F1` 钮 rect 挪了（真回归信号） | Critical |

### 3.5 `DEBT-det0`：`det == 0` ×16（W1 噪声）清查

**前置**：Sprint-1 实测 16 条只在**载 `main.tscn`** 时出现：`probe_modal_gate`／`probe_hud_pointer`／`probe_reset_run_state`／`probe_perf`（各 16）；`acceptance_probe`／`forest_smoke`／`skill_cast_probe` 也各 16；`--quit` 为 **0**。

| ID | 步骤 | 期望（数值化） | 边界 / 反例 | 严重度 |
|---|---|---|---|---|
| TC-D01 | 逐支计数 | 我逐支 `grep -c 'det == 0'`：**4 支载 `main.tscn` 的探针 + `acceptance_probe` + `forest_smoke` + `skill_cast_probe` 全部 == 0**（Sprint-1 是 16） | 任一支仍 >0 → 按 §1.2 的 W1 新规则判**红** | Critical |
| TC-D02 | `--quit` | `det == 0` == 0（本来就 0）；`SCRIPT ERROR` == 0 | — | Critical |
| TC-D03 | 白名单文档同步 | `tools/probes/README.md:71-72` W1／W2 两条已写「**已清零／不再豁免／再出現即紅**」＋根因；全文 `grep -c "固定 16 條"` == **1**（仅 `:71` 的修前历史值，合法）；`README.md:45`/`:85` 也复述「W1／W2 已清零」；`05-sprint-01-qa.md` §1.2.1 由我在本文 §1.2 记「W1／W2 失效」 | 代码归零但 README 仍当现行豁免 → CONCERNS（文档滞后，不阻断） | Major |
| TC-D04 | 「不可消除」备案下限 | **本条作废**：`f13c132` 未走备案（det 真归零）→ 仅当复跑发现 det 仍 >0 时才回看本条（那时 = FAIL） | — | — |
| TC-D05 | 行为回归（零缩放改动可能改渲染/命中） | `probe_modal_gate 24/0`、`probe_hud_pointer 15/0`、`probe_reset_run_state 32/0`、`probe_perf 6/0`（median 对 golden 6.89 的偏离 ≤50%）、`probe_draw 3/0`（`DRAW_CALLED · HELPER_OK`，`_draw calls=2 · helper calls=2`）、`acceptance_probe 34/0/2`、`forest_smoke 64/0` | 任一支掉 → 红；特别看 `_draw calls` 是否变了（把某个 `scale=0` 的节点改掉可能又触发 `_draw`） | Critical |
| TC-D06 | 只动必要的 `scripts/` | `git show --stat <DEBT-det0 commit>`：应只 1~2 个脚本（给零缩放节点兜底的）＋探针/README；`git show` 里不出现玩法数值改动 | 夹带行为改动 → 审（I-26） | Major |
| TC-D07 | **W2 一并归零** | 逐支 `grep -c "No Bone2D children"`：**全部探针 + 回归链 + `--quit` == 0**（Sprint-1 是 11 条，`skeleton_2d.cpp:451`） | 任一支 >0 → **红**（W2 已不在白名单） | Critical |
| TC-D08 | 骨架修复无副作用 | `probe_hero_anim 22/0`（W6 恰 1 行）、`probe_face_snapshot 2/0`、`probe_draw 3/0`、`probe_perf 6/0`、「`_draw calls`」与 Sprint-1 相同 → 说明 `set_rest` / 离树建骨架**没改渲染与命中** | 任一掉 → 红（`rest` 影响骨长计算 → 可能挪骨架） | Critical |

### 3.6 `probe_hud_pointer` 对照组断言轮询化（探针，无产品代码）

**前置**：现 `probe_hud_pointer.gd:99-104` 是「按左键 → `await process_frame` ×2 → 断 `_attack_cd > 0.0`」（**固定帧**，并发/负载下会 14/1，Sprint-1 §7 R20）；Sprint-1 串行 3 次全 15/0。

| ID | 步骤 | 期望（数值化） | 边界 / 反例 | 严重度 |
|---|---|---|---|---|
| TC-H01 | 跑一次 | 退出 0；`[HUD-PTR] RESULT pass=15 fail=0` | 断言条数变了（15→别的）→ 审（应只改等待方式，不改断言集合） | Critical |
| TC-H02 | **串行连跑 3 次** | 3 次全 `15/0`、退出 0；3 次的 `PASS` 行集合 `diff` 为空 | 任一次不是 15/0 → 红（不是 FLAKY，因为修复目的就是让它稳） | Blocker |
| TC-H03 | 轮询有界（读码） | `grep -nE "physics_frame\|await" tools/probes/probe_hud_pointer.gd` 的对照组段是**循环 + 上限**（如 `for _i in range(N): await physics_frame; if _attack_cd > 0: break`），`N` 是常量、不是无穷循环 | `while true` 无上限 → 挂死风险，红 | Critical |
| TC-H04 | 断言**语义**没变软 | 仍是「`_attack_cd > 0`」判据（不是改成「`_action == "attack"` 或 未报错就算」）；`grep -c "對照組：指標離開 HUD 後按左鍵" == 1`（**防伪绿那条不许删**） | 把对照组删了/放宽成恒真 → **红**（等于把唯一的反向自证去了） | Critical |
| TC-H05 | 另一条（HUD 上按左键不攻击）仍严 | `指標在 HUD 上按左鍵 → 不進近戰分支（_attack_cd 仍 0）` 仍在且 PASS | 同上 | Critical |
| TC-H06 | README 同步 | `tools/probes/README.md` §3 的第 7 条（计时类断言要容忍负载）已更新为「已在 `probe_hud_pointer` 落地轮询化」；`grep -c "Sprint-2 建議改寫" tools/probes/README.md` == 0 | 未同步 → CONCERNS（非阻断） | Minor |

### 3.7 `assets/terrain/manifest.json` objects 21 → 36（art-director，**纯 Python，不启 Godot**）

**状态**：**已入库 `1046241`**（+631 / −1）＋ `28229ea`（`assets/terrain/README` 跟随改口径）。我在**计划阶段做过一次只读预检**（python，不启 Godot，**不是正式复跑**）：`old['objects'] == new['objects'][:21]` **True**、15 个新名字恰为 `barrel`/`campfire`/`crate`/`glowing_mushroom`/`gravestone`/`mossy_wall`/`rock`/`signpost`/`stone_arch`/`stone_bridge`/`stone_column`/`stonelantern`/`stump`/`torch`/`well`、`object_count == len == 36`、36 条 keyset 与旧 12 键一致、顶层其余 12 键逐键相等 → 预检过；**正式复跑仍要跑 `qa_props.py` / `build_props.py --verify`（TC-T05/T06）**。

**前置**（改动前）：`objects` 21 条（`grass_a/b/c`、`bush_a/b/c`、`vine_a/b/c`、`mushroom_a/b/c`、`pillar_a/b/c`、`log_a/b/c`、`flower_a/b/c`）、`object_count: 21`；顶层 13 键（`palette/tile_ref/light/outline/shadow/objects/object_count/variants/tileset/seam_check/focus_overlays/composites/palette_notes`）；条目 **12 键** `name/cls/cls_cn/file/size/canvas/anchor/anchor_space/anchor_hint/bbox/content_px/metrics`；文件缩进 1 空格。

| ID | 步骤 | 期望（数值化） | 边界 / 反例 | 严重度 |
|---|---|---|---|---|
| TC-T01 | 条数 | `object_count == 36` **且** `len(objects) == 36`；`len(set(names)) == 36`（无重名） | `object_count` 与 `len(objects)` 不一致 → 红（下游读哪個都可能踩） | Critical |
| TC-T02 | 新增名字恰 15 个 | 新 15 = `barrel`/`campfire`/`crate`/`glowing_mushroom`/`gravestone`/`mossy_wall`/`rock`/`signpost`/`stone_arch`/`stone_bridge`/`stone_column`/`stonelantern`/`stump`/`torch`/`well`；`set(old21) 与 set(new15) 的并集 == set(36)` 且两集合**无交集** | 少／多／重名 → 红 | Critical |
| TC-T03 | **旧 21 条一字不动** | 用 `git show <commit>^:assets/terrain/manifest.json` 取旧版 → **旧 21 条逐条 `old[i] == new[i]`**（同序、同字、同字段、无键重排）；顶层其余 12 键逐键相等（`variants` 7 条也在内） | 任一旧条被改了一个字 → **红**（卡面写「一字不动」）；重排也算红 | Critical |
| TC-T04 | 新 15 条 schema | 每条 `set(keys) == ` 那 12 个键**完全相等**（不多不少）；`file` 指向的 `assets/terrain/objects/<file>` 存在；`anchor`/`bbox`/`size`/`canvas` 全是 [int,int]；`anchor` 在 canvas 内（`0<=ax<=W`、`0<=ay<=H`）；`content_px` 为正；`metrics` 非空（dict/list） | 缺 `anchor`/`bbox`/`metrics` → 红（卡面点名这三个） | Critical |
| TC-T05 | 纯 python 校验 | `python tools/pixel_grove_props/qa_props.py` → 全过（15 件：尺寸/alpha 二值/≤24 色/安全边/接地/.import/rebuild） | 有 FAIL → 红 | Critical |
| TC-T06 | 重建同源 | `python tools/pixel_grove_props/build_props.py --verify` → `verify: 15/15 byte-identical with assets/terrain/objects` | <15 → 红（来源与产物漂了） | Major |
| TC-T07 | **不该启 Godot** | 本节全程只用 python；`tools/terrain_probe.gd`（头注释写「manifest(21物件)」已过时）**本波不跑**；记一条「Sprint-3 可顺手同步它」 | 若有人为它跑了 Godot 并报绿 → 我不采信 | Minor |
| TC-T08 | 文件风格 | 缩进仍 1 空格（`git diff` 不出现整文件重排：`git diff --stat <commit>^ <commit> -- assets/terrain/manifest.json` 的 `-` 行数应为 **0** 或极小） | 整文件重排（几百 `+/-`）→ 审（旧 21 条「一字不动」名存实亡） | Major |

---

## 4. 烟雾清单（本波用，替代 Sprint-1 §4.1 的 10 步）

**每支 Story 合并后、工程自跑的最小冒烟（4 步）**：① `probe_boot` 35/0；② 本 Story 的探针/脚本过；③ `acceptance_probe` 34/0/2；④ `git show --stat` 提交面只该是预期文件。

**我这边（停手后）的全量冒烟见 §8 顺序**；**不含**任何非 headless / 截图 / 交互动作。

---

## 5. 出口门控核对表（对齐 `06-sprint-02-plan.md` §4 的 5 条 → 拆成可勾选）

> 状态列：`⬜ 待` / `✅ 过` / `❌ 不过` / `⚠️ CONCERNS`。**已按 18:41–18:45 复跑结果回填（锚点 `0b7741d`）**。

### 门控 1 · 7 项全部落地、**BLK-2 关闭**（§3.2 四项判据）

| # | 可勾选条目 | 验证人 | 证据路径 | 状态 |
|---|---|---|---|---|
| 1.1 | `S1-01` 落地：`index.json` `format_version:2` + `hero_roster` 10 对；`probe_hero_roster 20/0` | quality-lead | `4087580`、§3.1 | ✅ |
| 1.2 | `S1-03` 落地：`_atlas_path` 走 `hero_id`、H0 别名回落、`nosword` 活码保留 | quality-lead | `187c05b`、§3.2 | ✅ |
| 1.3 | **BLK2-1**（判据①）：`format_version:2` + 有值 `hero_roster` | quality-lead | §3.2 TC-01-01 | ✅ |
| 1.4 | **BLK2-2**（判据②）：`hero_roster()`/`hero_id_for()` 可用、10 主题可解析、未知回 `h0_forest_monkey` | quality-lead | §3.2 TC-01-02/03 | ✅ |
| 1.5 | **BLK2-3**（判据③）：`grep -c 'return "res://assets/sprites/hero_%s_%s.png"' scripts/hero.gd` == 0 | quality-lead | §3.2 | ✅ |
| 1.6 | **BLK2-4**（判据④）：`probe_hero_anim 22/0` 且 **48 条路径 == 拆前同一集合** | quality-lead | §3.2 | ✅ |
| 1.7 | `S2-07`／`S7-11`／`DEBT-det0`／`probe_hud_pointer` 轮询化 各自提交入库 | quality-lead | `git log` | ✅ |
| 1.8 | `assets/terrain/manifest.json` objects 36 条入库（art-director） | quality-lead | §3.7 | ✅ |
| 1.9 | **BLK-2 关闭结论**（四条齐 → 建议关闭；缺一 → 不关） | quality-lead 建议 / 主理人签 | §6 | ✅ 建议关闭 |

### 门控 2 · 本波 4 条硬验收（`S2-07` 幂等 / `S7-11` grep / `DEBT-det0` 归零 / `hud_pointer` 稳定）

| # | 可勾选条目 | 验证人 | 证据路径 | 状态 |
|---|---|---|---|---|
| 2.1 | `S2-07`：**连跑两次** `gen_pixel_ui.py` → `git status --short assets/ui` **两次都空**（manifest 36 条、14 elem 在、键序不变、boss md5 `309d57…` 不变） | quality-lead（亲手跑） | §3.3 TC-07-01~05 | ✅ |
| 2.2 | `S2-07` 旁证：`gen_ui_icons.py`／`recolor_boss_bar.py` 幂等（0 改动） | quality-lead | §3.3 TC-07-06 | ✅ |
| 2.3 | `S7-11`：`grep FusionPixel`/`ArkPixel` 在 `scripts/` **只剩注释**；`FONT_FILES` 不再指不存在的 `.ttf`（或 `font()` 对缺档 `push_warning`） | quality-lead | §3.4 TC-11-01/02 | ✅ |
| 2.4 | `DEBT-det0`：载 `main.tscn` 的 4 支 + 3 支回归链 **`det == 0` 全为 0**（16 → 0）；README W1 条同步 | quality-lead | §3.5 TC-D01~D04 | ✅ |
| 2.5 | `probe_hud_pointer`：**串行 3 次全 15/0**，对照组仍是 `_attack_cd > 0` 且轮询有上限 | quality-lead | §3.6 TC-H01~H05 | ✅ |
| 2.6 | `assets/terrain/manifest.json`：36 条 / 旧 21 一字不动 / 15 条 schema 一致 / `build_props --verify` **15/15**（**纯 python**）；`qa_props` **允许既有 1 例例外**（`stone_bridge`，Sprint-1 art 已报待裁定） | quality-lead | §3.7 | ✅（**判据更正**：我原写「`qa_props` 15/15」是笔误；实测 14/15 → **主理人 18:5x 裁定「接受为例外」→ 关闭**（裁定原文 `design/art-asset-register.md:325`）） |

### 门控 3 · 双签（QA 独立复跑 PASS ＋ design-strategist 设计评审 PASS）

| # | 可勾选条目 | 验证人 | 证据路径 | 状态 |
|---|---|---|---|---|
| 3.1 | quality-lead 独立复跑结论 = PASS（或 CONCERNS 经主理人/用户书面豁免） | quality-lead | §6、§7 | ✅ PASS |
| 3.2 | 全量串行：**14 支探针 220 条断言** + `acceptance_probe 34/0/2` + `forest_smoke 64/0` + `skill_cast q/e/r` + `--quit` 0 错 + `audit` 孤立 1 | quality-lead | §6 | ✅ |
| 3.3 | design-strategist 逐 Story 设计评审 PASS（`S1-01` 已 PASS；`S1-03`／`S7-11` 等） | design-strategist | 设计评审文件 | ✅（design 评审 v1.4：5/7 PASS + 余 2 项待我锚点，已同步） |
| 3.4 | W6 白名单核验：`probe_hero_anim` 恰 1 行、其余 0 行 | quality-lead | §3.2 TC-03-02 | ✅ |

### 门控 4 · 无新增 `SCRIPT ERROR` / 无新增孤立脚本 / 噪声口径

| # | 可勾选条目 | 验证人 | 证据路径 | 状态 |
|---|---|---|---|---|
| 4.1 | `--quit` 退出 0、`SCRIPT ERROR` == 0、`det == 0` == 0 | quality-lead | §6 | ✅ |
| 4.2 | `audit_project.py`：`脚本 64`（若拆档则另议）、**孤立 ≤1 且只允许 `scripts/sprite_stack.gd`**、`数据 17 孤立 0` | quality-lead | §6 | ✅ |
| 4.3 | 白名单只剩 **W3／W4**（W1／W2 已实测清零退出、W6 窄豁免）；白名单外任何 `ERROR` = FAIL 并列行号 | quality-lead | §1.2 | ✅（20 份日志：`det == 0` 0、`No Bone2D` 0、`SCRIPT ERROR` 0；W6 仅 `probe_hero_anim` 1 行） |
| 4.4 | 4 支挂死/带既有 FAIL 的旧探针（R4）**未被计入绿**；本波也未混进回归链 | quality-lead | §1.5 | ✅ |

### 门控 5 · Git 工作区干净

| # | 可勾选条目 | 验证人 | 证据路径 | 状态 |
|---|---|---|---|---|
| 5.1 | `git status --short` 无输出（**我的 `_forest_seed_coverage.json` 还原也要算在内**） | quality-lead 查 / 主理人签 | §8 | ✅ |
| 5.2 | 未跟踪项清单：只剩 `.uid` 类（若有新增探针/脚本的 `.uid` 未 `git add` → 要指出） | quality-lead | `git status` | ✅ |
| 5.3 | 一 Story 一提交、不夹带（`git log --format=… --name-only d2eb83f..HEAD` 逐条看） | quality-lead | §6 | ✅ |

---

## 6. 独立复跑记录表（工程自报 / QA 独立复跑 / 差异）——**已回填**

> **复跑窗口**：2026-12-24 18:41–18:45　·　**锚点 `HEAD=0b7741d`**　·　**串行独占**（跑前 `tasklist | grep -i godot` 无输出；每支跑完才起下一支；`probe_perf` 独占；期间未跑其它 Godot）
> **日志**：`/tmp/qa_<tag>.log`（本次 20 份；`det == 0` / `No Bone2D` / `SCRIPT ERROR` 计数**全为 0**，`專屬圖集缺表` 仅 `qa_hero_anim.log` = 1）

### 6.1 探针（14 支，实测 **222** 条）

| 探针 | 工程自报 | **QA 独立复跑（实测）** | 差异 / 判定 |
|---|---|---|---|
| `probe_boot` | 35/0 | **35/0 warn=0**，`exit 0`；`project.godot 宣告 11 個 autoload` + `名稱與順序與預期一致` | ✅ 一致；autoload 仍 11 |
| `probe_forest_seed` | 5/0 | **5/0**，`exit 0`（比对模式，**未加 `--write`**，`forest_golden.json` 无 diff） | ✅ 一致 |
| `probe_face_snapshot` | 2/0 | **2/0**，`exit 0`（`face_snapshot.txt` **无 diff** → 未触发重录） | ✅ 一致 |
| `probe_hero_anim` | 22/0（+1 行 W6） | **22/0**，`exit 0`；**W6 恰 1 行**（`hero_id=h1_street_block_patrol`，log:22）；含 48 条路径 3 条断言全 PASS | ✅ 一致（W6 口径成立） |
| `probe_enemy_sheets` | 10/0 | **10/0**，`exit 0` | ✅ 一致 |
| `probe_talent_panel` | 12/0 | **12/0 ×2**（连跑 2 次同值），`exit 0`，golden 无 diff | ✅ 一致且稳定 |
| `probe_perf` | 6/0 | **6/0**，`exit 0`；**独占**：`median=6.90ms` vs golden `6.89`（偏 **0.1%**） | ✅ 一致（p90/p99 不当门槛） |
| `probe_draw` | 3/0 | **3/0**，`exit 0`；`VERDICT DRAW_CALLED · HELPER_OK · _draw calls=2 · helper calls=2` | ✅ 一致（Sprint-1 同值） |
| `probe_modal_gate` | 24/0 | **24/0**，`exit 0`；`det == 0` **0**、`No Bone2D` **0**（Sprint-1 各 16/11） | ✅ 一致 + W1/W2 归零 |
| `probe_flash` | 29/0 | **29/0**，`exit 0` | ✅ 一致 |
| `probe_reset_run_state` | 32/0 | **32/0**，`exit 0`；`det == 0` **0**、`No Bone2D` **0** | ✅ 一致 + W1/W2 归零 |
| `probe_hud_pointer` | 15/0（串行 3 次） | **15/0 ×3**，`exit 0`；三次 INFO **完全一致**：`guard fired=false frames=8/8`、`control hit=true frames=2/30`；`det == 0` **0**、`No Bone2D` **0** | ✅ 一致且**稳定**（Sprint-1 的 FLAKY-SENSITIVE 销项） |
| `probe_forest_seed_coverage` | 7/0 | **7/0**，`exit 0`；`50 seeds → unique=50 fallback=0 invalid=0`；产出的 json 只有 `generated_at` 变（records 未动）→ **已 `git checkout --` 还原** | ✅ 一致 |
| **`probe_hero_roster`（新）** | **20/0** | **20/0**，`exit 0` | ✅ 一致（+20 条） |
| **合计** | 220 条 | **222 条** | **+2 = Sprint-1 记账差（见 §0 订正），不是回归** |

### 6.2 回归链 / L0 ／ 本波 4 项硬验收

| 项 | 工程自报 | **QA 独立复跑** | 差异 / 判定 |
|---|---|---|---|
| `acceptance_probe` | 34/0/2 | **PASS=34 FAIL=0 SKIP=2**，`exit 0`；`det == 0` 0、`No Bone2D` 0、`SCRIPT ERROR` 0 | ✅ 一致 |
| `forest_smoke` | 64/0 | **checks=64 fails=0 ALL PASS**，`exit 0`；`det == 0` 0、`No Bone2D` 0 | ✅ 一致 |
| `skill_cast_probe` | q/e/r=true | **`CASTPROBE q=true e=true r=true`**，`exit 0`；`det == 0` 0、`No Bone2D` 0 | ✅ 一致 |
| `--quit` | — | `exit 0`；`SCRIPT ERROR` **0**；`det == 0` **0**；`No Bone2D` **0**；残余 W3 = `6 ObjectDB instances were leaked` + `3 resources still in use`（Sprint-1 实测同值） | ✅ 过（W3 豁免，按实测计数记） |
| `audit_project.py` | — | **脚本 64，孤立 1: `scripts/sprite_stack.gd`；数据 17，孤立 0**（另注 `data/ambient_units.json`／`data/theme_units.json` 仅被 tools/ 引用=保留） | ✅ 一致（既有孤立，非新增） |
| `S2-07` 幂等（×2 连跑） | `92e9267` 提交信息自报「两次 diff 空 / manifest md5 `f6a9f27…` / boss `309d57c…` / 36 条键序不变 / 两支旁支无改动」 | **我自己连跑 2 次**：第 1 次 `22 textures (+14 preserved) -> manifest 36 entries` + `bar_fill_boss.png kept on disk`；第 2 次同输出；两次后 `git status --short assets/ui design/ui-export` **均空** | ✅ 一致（自报被独立验证） |
| `S2-07` 导出图确定性（TC-07-11） | 提交信息称重画后为新色 | 两次跑后 `design/ui-export` 无 diff；md5 **`abb91c80d630c9b75ec63688c7085bdb`**（跑前=跑后） | ✅ 过（导出确定） |
| `S7-11` grep 只剩注释 | （同上） | `grep -rn 'FusionPixel\|ArkPixel' scripts/` → **仅 `scripts/ui_theme.gd:9` 一行注释**；`FONT_FILES` 4 键值：`hud`/`ui`/`body`→`NotoSansTC-Variable.ttf`、`title`→`NotoSerifTC-Variable.ttf`（**4 档都在 `assets/fonts/`**）；`font()` 缺档 `push_warning`（`ui_theme.gd:206-208`）；`probe_boot` 35/0 **warn=0**、autoload **11**；`face_snapshot.txt` **无 diff** | ✅ 过 |
| `DEBT-det0` `det == 0` 16→0 | `f13c132` 自报 det=0、W2=0 | 逐支 `grep -c 'det == 0'`：`probe_modal_gate`／`probe_perf`／`probe_reset_run_state`／`probe_hud_pointer`（×3）、`acceptance_probe`、`forest_smoke`、`skill_cast_probe`、`--quit` **全部 0**；其余探针也 **全 0** | ✅ 一致（16 → 0，**真归零**） |
| `DEBT-det0` W2 `No Bone2D` 11→0 | 同上（顺带清零） | 逐支 `grep -c 'No Bone2D'`：**全部 0**（20 份日志） | ✅ 过（TC-D07） |
| `probe_hud_pointer` 串行 3 次 | `3df66f2` 自报 15/0 ×3 | **15/0 ×3**，`exit 0`，INFO 三次逐字相同（`guard fired=false frames=8/8`／`control hit=true frames=2/30`）；读码：`GUARD_WAIT_FRAMES=8`（任一帧 `_attack_cd > 0` 即 FAIL）、`POLL_MAX_FRAMES=30`（有界轮询等命中）→ **对照组未删、判据未变松** | ✅ 过（TC-H） |
| `terrain manifest` 36 条 | `1046241` 入库（→ `28229ea` README） | `objects` 36 / `object_count` 36（`== len`）；**旧 21 条逐条 `==`**；新 15 名字 **恰为计划那 15 件**；36 条 entry keyset 一致；顶层 13 键：除 `object_count` 21→36 外**其余 11 键相等**；`build_props.py --verify` → **15/15 byte-identical**；`qa_props.py` → **14/15**（唯一 FAIL = `stone_bridge`，既有例外，见 CONCERNS-1） | ✅ 过（附 CONCERNS-1） |

### 6.3 最终判定

**✅ PASS（CONCERNS-1 已关闭 → 未闭合项 0）　·　锚点 `HEAD=0b7741d`　·　2026-12-24 18:41–18:45 串行独占复跑**

**一句话依据**：14 支探针 **222 条断言全过**（exit 0 + `fail=0`，含 `probe_hud_pointer` 串行 ×3 逐字同值、`probe_talent_panel` ×2 同值、`probe_perf` 独占 0.1% 偏差）+ 回归链 `acceptance_probe 34/0/2`／`forest_smoke 64/0`／`skill_cast q=e=r=true` + `--quit` exit 0/`SCRIPT ERROR` 0 + `audit` 脚本 64/孤立 1（既有）+ 无残留进程 + 工作区干净；**W1／W2 实测全 0 → 双双退出白名单**；`S2-07` 我亲手连跑两次 **0 diff**、三档 md5 未变；terrain 36 条结构 + `build_props --verify` 15/15 过。

**BLK-2 关闭结论（四条判据逐条，建议主理人签字关闭）**

| 判据 | 结论 | 我的证据（复跑实测） |
|---|---|---|
| ① `index.json` `format_version: 2` + 有值 `hero_roster` | ✅ | `python -c` 读 `data/themes/index.json`：`format_version 2`、`hero_roster` **10 对**（`modern_forest→h0_forest_monkey` …）；`4087580` 只增不改 |
| ② `hero_roster()`／`hero_id_for()` 可用、10 主题可解析、未知回 `h0_forest_monkey` | ✅ | `probe_hero_roster` **20/0**（`[ROSTER] RESULT pass=20 fail=0`）；读码：`HERO_ROSTER_FALLBACK`、`CATALOG_FORMAT_SUPPORTED=2`、`format_version > 2` 拒载、`hero_roster()` 回副本 |
| ③ 硬编 `hero_%s_%s.png` 字面量 `return` 已消除 | ✅ | `grep -c 'return "res://assets/sprites/hero_%s_%s.png"' scripts/hero.gd` == **0**；改法为「别名路径先赋 `alias_path` 变量再 return」（`hero.gd:390-392`） |
| ④ `probe_hero_anim` H0 别名回落 PASS 且 **48 条路径 == 拆前同一集合** | ✅ | `probe_hero_anim` **22/0**：`48 條 _atlas_path 結果全為 res://assets/sprites/hero_<action>_<DIR>.png`（log:7）+ `48 條圖集檔案全部存在`（log:8）+ `48 條路徑互不重複（6×8 無摺疊）`（log:9）+ `48 張圖集全為 4096x576`（log:11）；`ls assets/sprites \| grep -c '^hero_h0'` == **0**（H0 无专属档 → 48 条仍全是别名档 → 集合与拆前同一）；`nosword` 活码仍在（`hero.gd:389-391`） |

**未闭合 / 挂账清单**
- **CONCERNS-1 → ✅ 已关闭（主理人 18:5x 裁定「接受为例外，不重生、不动任何数据」；裁定原文 `design/art-asset-register.md:325-326`）**：`stone_bridge.png` `border_clear=false` / `ground_sits=null` → `qa_props.py` **14/15**。**既有**（Sprint-1 art 批，`design/reference/pixel_grove_props/README.md:51` 已写明「处置待主理人裁定」），**本波未引入、不在本波四条硬验收里**。我 2.6 的原判据写「`qa_props` 15/15」是**我的口径写错**（应写「`build_props --verify` 15/15；`qa_props` 允许既有 1 例例外」）→ 已在 §5 2.6 更正。**建议**：主理人裁「接受为例外」则本条关闭；裁「重生 342×208」则须连带改 `forest_battlefield.gd` 表 + manifest + anchor，并重跑 §3.7 + `acceptance_probe`/`forest_smoke`。
- **记账更正 → ✅ 主理人已批准（18:5x）**：Sprint-1「194 条」应为 **196 条**（逐支相加；见 §0／§2.1）；本波实测 **222** = 196+20+6。**无回归**。**已落**：`05-sprint-01-qa.md` 加 v1.4 修订行 + §0〔勘误 v1.4〕+ §10.6 行内指针（**只加不改，原文数字保留**）。
- **R-1／Q-12（不验证，挂账）**：`iso_terrain.gd:94 scatter_decor()` 消费 `objects` 全表 → 将来启非森林主题前必须加过滤（Sprint-3 开卡）。
- **W1／W2 已退出白名单**：`05-sprint-01-qa.md` §1.2.1 的 W1／W2 条款**自此失效**，以本文 §1.2 为准（我没改 Sprint-1 文档的既有正文，只在此记失效）。

---

## 7. 风险与阻塞（预判，按优先级）

| # | 级别 | 风险 | 证据 / 依据 | 缓解 |
|---|---|---|---|---|
| **Q-1** | 🔴 高 | **并发假红**（Sprint-1 已踩 2 次：`forest_seed_coverage` exit 1 无 FAIL 行、`probe_hud_pointer` 14/1） | `05-sprint-01-qa.md` §1.4 / §7 R20 | 本波硬规则：工程跑探针期间**其他人不启 Godot**；我全量复跑等停手信号；跑前 `tasklist` 检查；并发假红记 FLAKY 并串行 3 次销项 |
| **Q-2** | 🔴 高 | **`DEBT-det0` 硬改零缩放 → 可能改渲染/命中行为**（`_draw calls`、HUD 钮 rect、`probe_draw` 的 `helper calls=2` 可能变） | §3.5 TC-D05 | 改完必须 `probe_draw 3/0` + `probe_hud_pointer 15/0` + `acceptance_probe 34/0/2` 全绿；变了先当**真回归**审 |
| **Q-3** | 🟠 高 | **`S1-03` 改 `_atlas_path` 动到 H0 48 条路径** | `probe_hero_anim 22/0` 里的 48 条断言；盘上 `hero_h0_*` 0 张（只有别名） | 48 条必须仍是 `hero_<action>_<DIR>.png`；`ls assets/sprites \| grep -c '^hero_h0'` == 0 是独立旁证 |
| **Q-4** | 🟠 高 | **`S2-07` 若只做到「同一档不炸」但没真合并**：第一次跑恰好空，第二次跑（或 `gen_ui_icons` 之后再跑）才露 | §3.3 TC-07-02/03/06 | **必须连跑两次 + 另外两支也跑**；且读码确认「先读现有 → 只更新 22 条」而非整写 |
| **Q-5** | 🟠 高 | **`S7-11` 改 `FONT_FILES` 值被误当「要重录快照」** | 快照只记声明行名不记值（§1.3 表） | `probe_face_snapshot` 应**不改**；若红了 → 按「动了公开面」审，不许直接 `--write` |
| **Q-6** | 🟡 中 | **W6 被别的探针触发**（换主题或 `ThemeCatalog` 被别的探针动到） | README W6「只由 `probe_hero_anim` 刻意触发」 | 我逐支计数：别支出现 → 红；`probe_hero_anim` ≥2 行 → 红 |
| **Q-7** | 🟡 中 | **terrain manifest 被整文件重排**（缩进/键序变了）→ 旧 21 条「一字不动」名存实亡 | §3.7 TC-T03/T08 | 用 `git show <commit>^:` 取旧 21 条**逐条 `==`** 比；`git diff --stat` 的 `-` 行应为 0 或极小 |
| **Q-8** | 🟡 中 | `probe_hud_pointer` 轮询写**无上限** → 挂死变 timeout 124 | §3.6 TC-H03 | 读码确认有 `range(N)`/常量上限；真挂死 → `W5` Thread destroy + 124 = 红 |
| **Q-9** | 🟢 低 | `tools/probes/README.md`、`05-sprint-01-qa.md` §1.2.1、4 处重跑顺序注的**文档滞后**（代码改了文档没改） | Sprint-1 的 `R19` 教训 | 记 CONCERNS（非阻断），不阻断判定 |
| **Q-10** | 🟢 低 | `tools/terrain_probe.gd` 头注释「manifest(21物件)」已过时 | 读码 | 本波不跑它；记「Sprint-3 顺手同步」，不阻断 |
| **Q-11** | 🟢 低 | **新增探针 `.uid` 未 `git add`**（`probe_hero_roster.gd.uid` 等） | Sprint-1 R17 同款 | 复跑后 `git status --short` 看有无 `?? tools/probes/*.uid`，有则记一条给工程 |
| **Q-12** | 🟢 低 | **terrain `objects` 变 36 条后的下游消费面**：`iso_terrain.gd:94 scatter_decor()` 消费 `objects` **全表**（不看 `cls`/`size`），只被 `main_arena.gd:70` 的**非森林**分支调用 → 今日只有 `modern_forest` enabled，**运行时零影响** | design 评审 §4.1 R-1（他记的帐）；我**不验证**（现状无触达路径） | 记进本文：**将来启用非森林主题前必须给 `scatter_decor()` 加过滤**（Sprint-3+ 的事）；本波不阻断、不算红 |
| **Q-13** | ✅ 已关闭（原 🟡 中，非阻断） | **`stone_bridge.png` `border_clear=false` / `ground_sits=null`** → `qa_props.py` **14/15** | 复跑实测 + `design/art-asset-register.md:325-326`（**裁定原文**：接受為書面例外、不重生）；`design/reference/pixel_grove_props/README.md:51` 是**裁定前**的旧话（见 Q-15） | **既有、非本波引入**。**主理人 18:5x 裁定：接受为例外、不重生、不动任何数据 → 关闭**；裁「重生 342×208 + anchor 171,101」→ 须同步 `forest_battlefield.gd`／`asset_specs.json`／manifest，并**重跑 §3.7 + `acceptance_probe` + `forest_smoke`** |
| **Q-14** | ✅ 已批准并落盘（原 🟢 低） | Sprint-1 文档「13 支 194 条」与逐支相加 **196** 差 2 | 我在 §6.1 逐支相加（35+5+2+16+10+12+6+3+24+29+32+15+7） | 记账更正（**不是回归**）；本波实测 **222 = 196+20+6**；**主理人已批准**：`05-sprint-01-qa.md` 加 v1.4 修订行 + §0〔勘误 v1.4〕+ §10.6 行内指针（**只加不改**，既有数字保留）；主理人同步在 `06-sprint-02-exit.md`／`05-sprint-01-exit.md` 记脚注 |

| **Q-15** | ✅ 已关闭（`d40c8b7`；原 🟢 低） | 两处 README 仍写「**處置待主理人裁定**」= 裁定前旧话：`design/reference/pixel_grove_props/README.md:51`、`tools/pixel_grove_props/README.md:70`（截至 `feea7e8` 实测仍是旧文） | 我用 `sed` 逐行读原文（art-director 18:5x 告知并已向主理人申请 2 行微修） | 现状已改记在 `design/art-asset-register.md:325`（「主理人裁定 ① 接受為書面例外」）→ **引裁定就引这一条**。**art-director 的 2 行微修已落 `d40c8b7`**：我 18:6x 复读 —— 两处 `grep -c '處置待主理人裁定'` = **0 / 0**，`design/.../README.md:51` 已写「**主理人裁定（2026-12-24）＝ ① 接受為書面例外**」→ 本条关闭 |
| **Q-16** | 🟢 低（**Sprint-3 H1 前置预警**，本波不做） | H1 48 表「解禁但本波不入库」→ H1 原画一入 `assets/sprites/` 会**触发 3 个硬前置**：① `tools/probes/probe_hero_anim.gd:152`（「48 條全回落 H0 別名」）与 `:155`（「`_roster_warned` 恰一键 `h1_street_block_patrol`」）**会转红**——H1 有表后 `_atlas_path` 回 `hero_h1_street_block_patrol_*`、`_roster_warned` 为空；② `tools/build_pixellab_hero_a0.py:157` 仍**硬写** `hero_{action}_{facing}.png` → 会覆盖 H0 别名档（须改成写 `hero_{hero_id}_*`）；③ H1 的 8 向原画尚未生成 | art-director 18:5x 只读核对 + 我读码复核了 `:152`/`:155`/`:157` 三行原文 | **本波不验证**。Sprint-3 开 H1 卡时：探针要改**双分支**（H1 有表 → 走 `hero_h1_street_block_patrol_*`；**负向用 `h2_corp_data_reaper` 验别名回落**），构建脚本先改命名来源。**别等 H1 到货才发现探针变红** |

---

## 8. 我（QA）的复跑顺序（**等停手信号后**；跑法细节一律引 `tools/probes/README.md` §1，不重复抄）

```bash
# 0) 前置：确认没人跑 Godot、记锚点
tasklist | grep -i godot || echo "no godot process"     # 必须无输出，否则等
cd "D:/超級混亂"; git rev-parse --short HEAD; git status --short   # 记锚点
# 1) 备份会被 S2-07 测试写到的文件（记 md5）
md5sum assets/ui/manifest.json assets/ui/bar_fill_boss.png design/ui-export/ui_kit_contact.png   # 前两个期望 f6a9f270… / 309d57ce…
python -c "import json;d=json.load(open('assets/ui/manifest.json'));print(list(d['textures'].keys()))" > /tmp/ui_keys_before.txt
# 2) 14 支探针（逐支串行；README §1 表的顺序 + probe_hero_roster）
#    ⚠ probe_forest_seed 比对模式不要 --write；probe_perf 必须独占（前后无别的 godot）
#    ⚠ probe_forest_seed_coverage 跑完 git checkout -- tools/probes/forest_seed_coverage.json
# 3) 回归链三支（README §6）：acceptance_probe / forest_smoke / skill_cast_probe
# 4) --quit + audit_project.py（不带 --json）
# 5) 逐支统计噪声：grep -c 'det == 0' / 'No Bone2D' / '專屬圖集缺表' / 'SCRIPT ERROR'
# 6) S2-07：python tools/gen_pixel_ui.py  (×2，每次后 git status --short assets/ui design/ui-export)
#           python tools/gen_ui_icons.py ; python tools/recolor_boss_bar.py
#           ⚠ 非空 → 立刻 git checkout -- assets/ui design/ui-export 并记红
# 7) terrain manifest：python tools/pixel_grove_props/qa_props.py ; build_props.py --verify
# 8) 收尾：tasklist | grep -i godot（应无）；git status --short（应无，含 forest_seed_coverage 已还原）
```

**记录模板（每条一行）**：`探针/脚本 | 命令 | 退出码 | RESULT 行原文 | 噪声计数 | 时间 | HEAD`。

---

## 9. 流水（谁在什么时候跑了什么）

| 时间 | 事项 | 备注 |
|---|---|---|
| 18:0x | 主理人派工：Sprint-2 Wave 1 QA（先写计划，**不启 Godot**）；计划入库 `d2eb83f` | 我只读文档/源码 |
| 18:0x–18:2x | 我读 `06-sprint-02-plan.md`、`04-epics-stories.md`（`S1-01`/`S1-03`/`S2-07`/`S7-11`/`S7-10` 卡）、`05-sprint-01-qa.md` §1.2/§1.2.1/§1.3-5、`tools/probes/README.md` W1~W6、`scripts/hero.gd` `_atlas_path`、`theme_catalog.gd`、`ui_theme.gd` `FONT_FILES`、`data/themes/index.json`、`assets/ui/manifest.json`（36 条 / 14 elem）、`assets/terrain/manifest.json`（21 条 / 12 键 / indent 1）、`probe_hero_anim.gd`、`probe_hud_pointer.gd`、`gen_pixel_ui.py`、`recolor_boss_bar.py` | **只用 Read / grep / python 只读**，未启 Godot、未改任何仓库文件 |
| 18:2x | 落盘本文（`docs/studio/06-sprint-02-qa.md`）→ 只 `git add` 该文件提交；**然后待命等「工程停手」** | 提交 hash 见回主理人的消息 |
| 18:4x | `S2-07` 已入库 **`92e9267`**（`gen_pixel_ui.py` 合并式 manifest + boss 血条跳过 + README §5 + `ui_kit_contact.png` 重画）；工作区现 ` M scripts/ui_theme.gd`（工程在做 `S7-11`） | 我只读 `git show --stat`，**未读新 `gen_pixel_ui.py` 正文、未跑**；已加 **TC-07-11**（导出图确定性）、§2.2/§6.2 回填 `92e9267` |
| 18:3x | `DEBT-det0` 落地 **`f13c132`**（`hero_rig.gd` `Bone2D.set_rest` + 骨架离树建好 → **W1 ×16 与 W2 ×11 双清零**；`tools/probes/README.md` W1/W2 改「已清零·再出现即红」）。工程仅剩 `probe_hud_pointer` 轮询化 | 我**只读**复核 README 两条 + 根因，未启 Godot；§1.2 白名单表改为「W1／W2 已删除，出现即红」；§1.2 文档判据放宽为「16 只可作历史叙述」；§3.5 增 TC-D07（W2 归零）/TC-D08（骨架无副作用），TC-D04 备案条款作废 |
| 18:5x | 收到 design v1.1（`f6302ea`／`67b2e7c`：`S2-07`／`S7-11` 双 PASS＋独立实跑 md5）与 art 顺序注 `7cadb59`；**只读预检**：`md5sum` 三值全中（`abb91c80…`／`f6a9f270…`／`309d57ce…`）、`grep -cE "整體重寫｜整体重写" tools/probes/README.md` = **0**、三处顺序注主口径已是「顺序无关」 | 仍**未启 Godot、未跑任何生成器**；design 的实跑记为**旁证**（我的独立复跑仍照 §6 做）；工程剩 `DEBT-det0`／`probe_hud_pointer` 两项→现已只剩 `probe_hud_pointer` |

| 18:40 | 主理人发**「停手」信号**（`3df66f2` `probe_hud_pointer` 轮询化落地；engineering 已停手；`tasklist` 无 godot）。我先把 §1.2 两条主理人确认口径落盘 `0b7741d`，再起跑 | 锚点 = **`0b7741d`** |
| 18:41–18:43 | **串行复跑 14 支探针**（逐支 `timeout 300`，跑前 `tasklist` 无 godot）：boot 35/0 · hero_roster 20/0 · forest_seed 5/0 · face_snapshot 2/0 · hero_anim 22/0（W6 恰 1 行）· enemy_sheets 10/0 · talent_panel 12/0 ×2 · perf 6/0（median 6.90，偏 0.1%）· draw 3/0（`_draw calls=2`）· coverage 7/0 · modal_gate 24/0 · flash 29/0 · reset_run_state 32/0 · hud_pointer 15/0 ×3（INFO 逐字相同） | 全部 `exit 0`；`det == 0` / `No Bone2D` / `SCRIPT ERROR` **全 0**；`forest_seed_coverage.json` 只 `generated_at` 变 → **已还原** |
| 18:43 | **回归链**：`acceptance_probe` **34/0/2**、`forest_smoke` **64/0**、`skill_cast_probe` **q=e=r=true**、`--quit` exit 0（`SCRIPT ERROR` 0，`det == 0` 0，残余 W3 = 6 leaked / 3 resources）、`audit_project.py` **脚本 64 / 孤立 1（`sprite_stack.gd`）/ 数据 17 孤立 0** | 三支回归链 `det == 0` 与 `No Bone2D` 也 **0** |
| 18:44 | **`S2-07`（纯 python）**：`gen_pixel_ui.py` **连跑 2 次**（每次 `22 textures (+14 preserved) -> manifest 36 entries`、`bar_fill_boss.png kept on disk`）→ 两次后 `git status --short assets/ui design/ui-export` **均空**；md5 `f6a9f270…`／`309d57ce…`／`abb91c80…` 未变；我另跑 `gen_ui_icons.py`（`files=14 bad=0 manifest_textures=36`）与 `recolor_boss_bar.py`（`alpha identical: True`）→ **仍 0 改动**；键序对比 `True`、36 条 / 14 elem | 全过；`write_manifest()` 读码确认是**合并式**（`gen_pixel_ui.py:534-565`） |
| 18:44 | **terrain（纯 python）**：`build_props.py --verify` → **15/15 byte-identical**；`qa_props.py` → **14/15**（唯一 FAIL `stone_bridge` = 既有例外 → CONCERNS-1）；manifest 结构复核：旧 21 逐条 `==`、新 15 恰为计划 15 件、`object_count 36 == len`、entry keyset 一致、顶层除 `object_count` 外 11 键相等 | 结构过；例外已记 Q-13 |
| 18:45 | **BLK-2 四判据逐条**：① `format_version 2` + `hero_roster` 10 对；② `probe_hero_roster 20/0`；③ `grep -c 'return "res://assets/sprites/hero_%s_%s.png"' scripts/hero.gd` == **0**；④ `probe_hero_anim 22/0`（48 条路径 3 条断言 + 48 张存在）+ `ls assets/sprites \| grep -c '^hero_h0'` == **0** + `nosword` 活码在（`hero.gd:389`） | 四条齐 → **建议关闭 BLK-2** |
| 18:45 | 回填 §0／§2.1／§5（26 条勾选）／§6.1／§6.2／§6.3／§7（Q-13／Q-14）／§9 → 提交 | **判定 PASS（附 CONCERNS-1）· 锚点 `0b7741d`** |
| 18:5x | 主理人**裁定**：① CONCERNS-1「**接受为例外**，不重生、不动任何数据 → 关闭」；② Q-14 勘误**批准**；③ Q-12 记入 Sprint-2 EXIT 遗留 + Sprint-3 卡 | 我落两笔：`05-sprint-01-qa.md` 加 **v1.4 修订行 + §0〔勘误 v1.4〕+ §10.6 行内指针**（**只加不改**，既有数字一律保留）；本文 §0／§5 2.6／§6.3／§7 Q-13·Q-14 标「已关闭／已批准」。**未改** `05-sprint-01-plan.md` 等其它 Sprint-1 文档 |
| 18:6x | art-director 告知：**CONCERNS-1 不会走「重生」分支**（裁定原文 `design/art-asset-register.md:325-326`）；两处 README（`design/reference/pixel_grove_props/README.md:51`／`tools/pixel_grove_props/README.md:70`）仍写「處置待主理人裁定」= 裁定前旧话（他已申请 2 行微修）；Q-12 与 `assets/terrain/README.md` §4.2 注意条第 1 条已对齐；H1 48 表解禁但有 **3 个硬前置**（探针 `:152`/`:155` 会转红、`build_pixellab_hero_a0.py:157` 硬写别名会覆盖 H0、H1 8 向原画未生成） | 我只读核：`sed` 读两处 README 原文（确认仍是旧话）、读 `art-asset-register.md:325-326`（裁定在册）、读 `probe_hero_anim.gd:152/155` 与 `build_pixellab_hero_a0.py:157` 原文 → CONCERNS-1/Q-13 的**出处改引 `art-asset-register.md:325-326`**；新增 **Q-15**（两处旧话待 art 微修）／**Q-16**（H1 三前置，Sprint-3 预警，本波不验） |
| 18:6x | art-director 的 2 行微修落 **`d40c8b7`**（`design/reference/pixel_grove_props/README.md:51`＋`tools/pixel_grove_props/README.md:70`）→ 我复读：两处 `grep -c '處置待主理人裁定'` = **0 / 0**，新文案写「主理人裁定（2026-12-24）＝ ① 接受為書面例外」 | **Q-15 关闭**；§0／§6.3 的提醒改写为「已修」 |

**本轮未做（如实声明）**：未改 `scripts/`、`data/`、`assets/`、既有 `tools/`；未动设计侧文件；未改 `05-sprint-01-qa.md` 的既有数字（只在本文记订正建议）；未跑任何需要非 headless / 截图的检验；**未并发跑过任何 Godot**。

---

*最后更新：复跑完成（锚点 `HEAD=0b7741d`，判定 PASS），主理人 18:5x 已裁定 CONCERNS-1 = 接受为例外 → 关闭，Q-14 勘误已批准并落盘（`05-sprint-01-qa.md` v1.4 只加不改）。*
