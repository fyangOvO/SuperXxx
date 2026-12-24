# Sprint-2 · Wave 1「解阻与治理债」（主理人汇编 · 冲刺计划）

- 日期：2026-12-24 夜（用户已签字「开工 Sprint-2」；承接 `05-sprint-01-exit.md` §7 Wave 1）
- 性质：Phase 5 第二个冲刺。Story 明细与 DoD 以 `04-epics-stories.md` 为准，跑法与「绿」以 `tools/probes/README.md` 与 `05-sprint-01-qa.md` §1 为准。
- 冲刺纪律不变：**一 Story 一提交 ＋ 提交前该 Story 探针必须绿 ＋ 独立双签（QA 复跑 ＋ 设计评审）**；不夹带行为改动（I-26）；探针**逐支串行**、禁止并发。

---

## 1. 冲刺目标（一句话）

**解掉挡住 H1 素材入库的 BLK-2，并把治理地基留下的 5 笔技术债一次清掉，让「重跑素材」变成幂等、安全、顺序无关的操作。**

**出口条件**：BLK-2 关闭（`S1-01`＋`S1-03`，四项判据全过）；`S2-07`／`S7-11`／`DEBT-det0`／`probe_hud_pointer` 轮询化／`assets/terrain/manifest.json` objects 补齐 全部落地；回归链全绿；双签 PASS；工作区干净。

## 2. Sprint-2 Wave 1 范围（7 项，按派发顺序）

| 顺序 | 项 | 类型 | 估时 | 负责 | 守门 / 验收要点 |
|---:|---|---|---:|---|---|
| 1 | `S1-01` `hero_roster[theme_id] → hero_id` 落地 | 数据+代码 | 0.5 | engineering | `data/themes/index.json` 加 `format_version: 2` ＋ `hero_roster`（10 对，见 §3.1）；`ThemeCatalog.hero_roster()`／`hero_id_for()`；**10 主题可解析、未知主题回落 `h0_forest_monkey`**（BLK-2 判据 1/3） |
| 2 | `S1-03` `hero.gd::_atlas_path()` 改走 `hero_id` | 代码 | 0.5 | engineering | `hero_<hero_id>_<action>_<DIR>.png` 存在则用；缺档回落 H0 兼容别名 `hero_<action>_<DIR>.png`（保留 `nosword` 武器层逻辑）；`grep` 无 `return "res://assets/sprites/hero_%s_%s.png"` 直回（判据 2/3）；`probe_hero_anim` H0 别名回落 PASS 且 48 条路径等于拆前集合（判据 3/3）→ **BLK-2 关闭** |
| 3 | `S2-07` `gen_pixel_ui.py` 合并式 manifest ＋ 覆盖守卫 | 工具 | 0.25 | engineering | 连续跑两次 `python tools/gen_pixel_ui.py` → `git diff` 为空（manifest 36 条、键序不变）＋ `bar_fill_boss.png` md5 不变；`gen_ui_icons.py`／`recolor_boss_bar.py` 均幂等；docstring 首段加重跑提示；落地后 art-director 把四处重跑顺序注改为「顺序无关」 |
| 4 | `S7-11` 字体档对齐（已裁定 ②） | 代码 | 0.25 | engineering + design | `FONT_FILES` 不再指不存在的 `.ttf`（改指 `NotoSansTC-Variable.ttf`，或在 `font()` 对缺档 `push_warning`，工程择一并注明）；`grep "FusionPixel"`／`grep "ArkPixel"` 在 `scripts/` 只剩注释；`probe_boot` 35/0（autoload 仍 11，禁加第 12 个）；`probe_face_snapshot` 2/0；design 在 `01a-design-decisions.md` 落决策编号 |
| 5 | `DEBT-det0`：`det == 0` ×16（W1 噪声）清查 | 代码 | 0.25 | engineering | 定位零缩放 Transform2D 来源并消除；载入 `main.tscn` 后 `det == 0` 计数归 **0**；若确为引擎内部不可消除，须写明来源与最小白名单，并同步 `tools/probes/README.md` W1 条 |
| 6 | `probe_hud_pointer` 对照组断言轮询化 | 探针 | 0.1 | engineering | 对照组（指针移出后应挥刀）改为有界轮询物理帧，不再依赖单帧时序；断言仍 **15/0**、单跑 3 次稳定；README §3 第 7 条同步 |
| 7 | `assets/terrain/manifest.json` objects 21 → 36 | 数据 | 0.1 | art-director | 补 pixel-grove 15 件（`barrel`／`campfire`／`crate`／`glowing_mushroom`／`gravestone`／`mossy_wall`／`rock`／`signpost`／`stone_arch`／`stone_bridge`／`stone_column`／`stonelantern`／`stump`／`torch`／`well`）；既有 21 条**一字不动**；`object_count: 36`；schema 同旧条目（含 anchor/bbox/content_px/metrics）；纯 python 校验，**不跑 Godot 探针** |

> **合计估时 ≈ 1.95 人日**（波内并行后约 1 天）。

## 3. 本期口径（主理人定）

### 3.1 `S1-01` 的 `hero_roster` 形状（裁定）
- `data/themes/index.json` **顶层**新增 `"hero_roster"`：把 `01-design-baseline.md` §3.4.1 冻结的 **10 对** `theme_id → hero_id` 一次写齐（`modern_forest → h0_forest_monkey`、`modern_street → h1_street_block_patrol`、`modern_corp → h2_corp_data_reaper`、`ancient → h3_ancient_halberdier`、`xuanhuan → h4_xuanhuan_sect_disciple`、`magic → h5_magic_arcane_magus`、`tech → h6_tech_mech_tech`、`demon → h7_demon_abyss_warlock`、`divine → h8_divine_celestial_paladin`、`chaos → h9_chaos_rift_chimera`）。
- `ThemeCatalog.hero_roster() -> Dictionary` 返回该表（返回副本，防外部改写）；`ThemeCatalog.hero_id_for(theme_id: String) -> String`：表内有值回值，**未知主题回落 `h0_forest_monkey`**。
- 理由是现况 `themes` 只有 1 项（`modern_forest`），若 roster 只挂在单条 theme 下，无法验收「10 主题皆可解析」；`gdd/theme-pack-contract.md` §3.2 的 `ThemePack.hero_roster` 仍是主题包字段契约，index 顶层表是其**单一事实源**，由 design-strategist 在契约里补一句对齐。
- 既有解析向前兼容：旧代码不认识 `hero_roster`／`format_version` 不报错。

### 3.2 BLK-2 关闭判据（4 项，全过才关）
1. `data/themes/index.json` 有 `format_version: 2` 且有值 `hero_roster`；
2. `ThemeCatalog.hero_roster()`／`hero_id_for()` 可用（10 主题可解析、未知回落 H0）；
3. `hero.gd::_atlas_path()` 不再有硬编码直回（`grep -n 'return "res://assets/sprites/hero_%s_%s.png"' scripts/hero.gd` 为 0）；
4. `probe_hero_anim` H0 别名回落 PASS，且 48 条路径与拆前**同一集合**。
> 关闭后 art-director 才能动 H1 48 表入库（本次 Wave 1 不实际入库，只解锁）。

### 3.3 `S1-03` 的注意点（D-项预警）
- `04-epics-stories.md` 的 `S1-03` 卡写「删 `nosword` 死码（`:353-357`）」——**当前 `scripts/hero.gd:374-376` 的 `nosword` 分支是活代码**（有武器的 body 无剑底板 ＋ 武器层，`WEAPON_ACTIONS` 依赖）。**不得盲删**；工程实查后如确认是活码，保留并在提交信息与回报里写明「卡内旧指已失效，nosword 为活码保留」，由 design 在复盘时修订卡面。

### 3.4 `S2-07` 的修法底线
- manifest：**先读现有 → 只更新/追加自己生成的 22 条键 → 其余条目（14 条 `icon_elem_*`）原样保留**；键序稳定。
- `bar_fill_boss.png`：不再无条件还原；现场已是新色（`#9A78B8`／`#5B466F`／`#E89E7C`）则跳过写入（或从 `tools/recolor_boss_bar.py` 取色常量作单一来源）。
- 验收前先备份现场 `md5`，跑完比对；`git status --short` 必须为空。

### 3.5 其余
- `S7-11` 主理人已裁定 ②：不启用像素 UI 文字、把降级写明白。`fetch_fonts.py` 补丁属选项 ① 的工具，**本期不做**（非阻断、可拖）。
- `S7-10`（字号）不在本波：依赖 `S7-11` ＋ `S3-05/06/09`，留 Sprint-3 开卡；黄金档重录规则以 `05-sprint-01-qa.md` §1.3-5（`0a186dd`）为准。
- 本波**不做**：`S1-02`／`S1-05`／`S1-07`／`S3-*`／`S4-*`／`S5-*`／`S7-01`~`S7-09`／`S2-01`~`S2-06`／`EPIC-6` 旧星盘退役／H1 48 表实际入库。

## 4. 角色分工与门控

| 角色 | Sprint-2 Wave 1 职责 | 交付 |
|---|---|---|
| **engineering-lead** | 按 §2 顺序 1→6 执行（S1-01 → S1-03 → S2-07 → S7-11 → DEBT-det0 → probe_hud_pointer）；一 Story 一提交；每步跑对应探针 | 6 个 Story 提交 + 各步探针实跑输出 + BLK-2 关闭证据 + 回报（hash／结果／偏差） |
| **design-strategist** | ① 开卡：`04-epics-stories.md` 的 `S7-10` 注③ 软引用改硬引用（引 `§1.3-5，0a186dd`）；② `S7-11` 决策记录落 `01a-design-decisions.md`（新开编号）；③ `gdd/theme-pack-contract.md` 补「index 顶层 `hero_roster` 为单一事实源」一句；④ 各 Story 落地后做设计评审（PASS／CONCERNS） | 文档提交 + 设计评审记录（逐 Story） |
| **quality-lead** | ① 建 `docs/studio/06-sprint-02-qa.md`（Sprint-2 QA 计划：逐 Story 用例、门控清单、回归链、串行纪律）；② 工程全部提交并停手后，独立串行复跑全量（13 支探针 + `acceptance_probe` + `forest_smoke` + `skill_cast_probe` + `--quit` + `audit_project.py`）；③ 独立复核 `S2-07` 幂等与 `DEBT-det0` 归零 | QA 计划文档 + 独立复跑记录（含锚点 hash）+ 判定 |
| **art-director** | ① §2 第 7 项 `assets/terrain/manifest.json` objects 21→36（纯 python，**不跑 Godot 探针**）；② 待主理人通知 `S2-07` 落地后，把四处重跑顺序注改为「顺序无关」；③ 待 BLK-2 关闭后核对 H1 入库解锁（本波不入库） | manifest 提交 + 顺序注更新 + 核验记录 |
| **主理人** | 汇编本计划、派发、跨成员一致性检查、EXIT 汇编与门控判定、向用户汇报 | 本文件 + `06-sprint-02-exit.md` |

**冲刺中门控**：工程每支 Story 提交后回报主理人；**工程跑探针期间其他人不得启动 Godot**（避免并发假红）；工程完成全部 Story 并宣告停手后，quality-lead 才做独立全量复跑。若 QA 抓到红 → 工程续修，同一 worker 上下文。

**冲刺出口门控（Sprint-2 Wave 1 EXIT）**：
1. 7 项全部落地，**BLK-2 关闭**（§3.2 四项判据）；
2. `S2-07` 幂等实跑（两次 `git diff` 为空）、`S7-11` 验收 grep 过、`DEBT-det0` 计数归 0、`probe_hud_pointer` 15/0 稳定；
3. quality-lead 独立复跑 PASS（全量探针 ＋ 回归链 ＋ `--quit` 0 错 ＋ `audit` 无新增孤立）＋ design-strategist 设计评审 PASS；
4. `assets/terrain/manifest.json` 36 条校验通过；
5. Git 工作区干净。

## 5. 已知风险与缓解

| 风险 | 影响 | 缓解 |
|---|---|---|
| 并发跑探针假红（Sprint-1 已踩） | 误判红／重做 | 本波硬规则：工程跑探针时其他人不启 Godot；QA 全量复跑在工程宣告停手后串行 |
| `S1-03` 改 `_atlas_path` 影响 H0 48 路径 | `probe_hero_anim` 红／战斗贴图错 | H0 走兼容别名回落；断言「48 条路径等于拆前集合」；`nosword` 逻辑保留 |
| `S7-11` 改 `FONT_FILES` 触碰公开面快照 | `probe_face_snapshot` 红 | 只改常量值与注释，不改公开签名；若快照因值变动，按 I-22 只增不改重录并在提交信息写明原因 |
| `DEBT-det0` 根因在引擎内部／注定不归零 | 时间黑洞 | 限时排查（先定位来源），若不可消除则写清来源＋最小白名单，如实回报，不硬压 |
| `S2-07` 改 `gen_pixel_ui.py` 时手误重跑覆盖现场 | 素材被还原 | 跑前备份 `assets/ui/manifest.json` 与 `bar_fill_boss.png` 的 md5；每次跑后 `git diff` 检查 |
| `art-director` 跑 Godot 与工程探针冲突 | 假红 | art-director 本波只用 python 校验，不启 Godot |

## 6. 下一步（Wave 2 预告，不在本波执行）

1. `EPIC-3` 步 1–4（`S3-01`~`S3-04` 拆分）；`S3-05`／`S3-06`／`S3-09` 视余量接续 → 解锁 `S7-10`；
2. `EPIC-4` `S4-01`~`S4-03`；`EPIC-5` `S5-01`~`S5-03`；
3. `EPIC-7` `S7-01`（`Access` autoload）→ `S7-02`~`S7-09`；
4. `EPIC-2` `S2-01`~`S2-06` 素材清单校验链；
5. 美术并行：H1 48 表备料（BLK-2 已解禁可入库）；P1/P2 backlog；实机合成图。
