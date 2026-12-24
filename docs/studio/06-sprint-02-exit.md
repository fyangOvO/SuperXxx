# Sprint-2 · Wave 1「解阻与治理债」· 冲刺出口记录（EXIT）

- 日期：2026-12-24　·　主理人（team-lead）汇编　·　冲刺周期：约 1 小时（原估 ≈ 1.95 人日，4 人并行）
- 范围：`06-sprint-02-plan.md` §2 的 **7 项**（`S1-01`／`S1-03`／`S2-07`／`S7-11`／`DEBT-det0`／`probe_hud_pointer` 轮询化／`assets/terrain/manifest.json` 补齐）
- 本文件是 Sprint-2 Wave 1 的**唯一关闭记录**：门控判定、交付清单、关闭事项、遗留、过程回顾、Sprint-3 派发建议、签字点。
- 证据源：`06-sprint-02-qa.md`（QA 独立复跑，判定 **PASS**，锚点 `HEAD=0b7741d`）、`06-sprint-02-design-review.md` **v2.3**（设计评审，7 项 PASS + 总结判定 PASS，建议放行；v2.3 `9162f3a` 仅订正 v2.2 `2463282` 的 §1⑥ 提交计数，判定不变）、`tools/probes/README.md`（跑法与「绿」的定义，白名单已收紧）。

---

## 1. 判定

> **Sprint-2 Wave 1 EXIT = PASS（无条件）**　·　**BLK-2 关闭**（4 条 BLK 现全部关闭）　·　7/7 项完成　·　红项 0、未闭合阻断 0、QA / 设计双签 PASS。

| 维度 | 结论 | 依据 |
|---|---|---|
| 7 项 | **7/7 完成**，每项一提交（工程 6 支 + 美术数据 1 项） | §3 交付清单（逐项挂 hash） |
| 14 支探针 | **全绿**：exit 0 ＋ `RESULT fail=0`，合计 **222 条断言** | QA §6.1（锚点 `0b7741d`）；主理人抽核逐支数字与 Sprint-1 一致（196 + 20 + 6 = 222，无回归） |
| 回归链 | `acceptance_probe 34/0/2`、`forest_smoke 64/0`、`skill_cast_probe q/e/r=true`、`--quit` exit 0 且 `SCRIPT ERROR` 0 / `det == 0` 0、`audit_project.py` 脚本 64 / 孤立 1（仅 `scripts/sprite_stack.gd`，既有） | QA §6.2 |
| 噪声白名单（**单边收紧**） | **W1（`det == 0`）与 W2（`No Bone2D children`）已从白名单移除**，整轮 20 份日志实测全 0；残余只剩 W3／W4（退出期）＋ `probe_hero_anim` 的 W6×1 | QA §1.2／§6.2；`tools/probes/README.md` §2.1 |
| 双签 | QA = **PASS**（锚点 `0b7741d`；锚点后仅 docs 提交，结论对 HEAD 成立）；设计 = **PASS（v2.3，无条件，建议放行）** | `06-sprint-02-qa.md` §6.3；`06-sprint-02-design-review.md` §1／§11 |

> **QA 独立复跑结论（原文口径）**：14 支探针 222 条断言全过（`exit 0` + `fail=0`）；回归链 `acceptance_probe PASS=34 FAIL=0 SKIP=2`、`forest_smoke checks=64 fails=0`、`skill_cast_probe q=e=r=true`、`--quit` exit 0 且 `SCRIPT ERROR` 0、`audit_project.py` 孤立 1；`det == 0` 与 `No Bone2D children` 全 0；`S2-07` 连跑两次 0 diff；terrain 36 条 + `build_props --verify` 15/15；判定 **PASS**，锚点 `HEAD=0b7741d`。

> **〔记账订正 Q-14〕** Sprint-1 文档写「13 支 = 194 条」为记账笔误，按逐支相加实为 **196**（35+5+2+16+10+12+6+3+24+29+32+15+7）；Sprint-2 为 **196 + 20（`probe_hero_roster`）+ 6（`probe_hero_anim`）= 222**，逐支数字与 Sprint-1 完全一致、无回归。`05-sprint-01-qa.md` **原文数字与 Sprint-1 结论冻结不改**，另加 v1.4 勘误注（4 行纯新增、0 删改，`c0604ac`，主理人批准）；`05-sprint-01-exit.md` §1 加同口径勘误脚注。主理人裁定已批准（Q-14）。

---

## 2. 出口门控 5 条（`06-sprint-02-plan.md` §4）

| # | 门控 | 结果 | 证据 |
|---:|---|---|---|
| 1 | 7 项全部落地，**BLK-2 关闭**（计划 §3.2 四项判据） | ✅ | ① `data/themes/index.json` `format_version: 2` + `hero_roster` 10 对（`4087580`）；② `ThemeCatalog.hero_roster()`／`hero_id_for()`／`current_hero_id()` 可用（`probe_hero_roster 20/0`）；③ `grep -c 'return "res://assets/sprites/hero_%s_%s.png"' scripts/hero.gd` == **0**（`187c05b`）；④ `probe_hero_anim 22/0` 且 48 条路径与拆前同一集合（`ls assets/sprites \| grep -c '^hero_h0'` == 0）。QA 独立复跑通过 + 主理人签字 |
| 2 | 本波 4 条硬验收 | ✅ | `S2-07` 幂等（QA 亲手连跑两次 `gen_pixel_ui.py`，`assets/ui` 与 `design/ui-export` 零 diff，manifest 36 条键序不变，md5 `f6a9f270…`／`309d57ce…`／`abb91c80…` 全同）；`S7-11` grep `FusionPixel`／`ArkPixel` 只剩 1 行注释、`probe_boot 35/0 warn=0`（autoload 仍 11）、`face_snapshot.txt` 无 diff；`DEBT-det0` 逐支 `det == 0` **16 → 0**（W2 11 → 0）；`probe_hud_pointer` **15/0 ×3**，三次 INFO 逐字相同（`guard fired=false frames=8/8`、`control hit=true frames=2/30`） |
| 3 | QA 独立复跑 PASS ＋ 设计评审 PASS | ✅ | QA §6.3「PASS（锚点 `0b7741d`；CONCERNS-1 已由主理人裁定接受为例外 → 关闭，未闭合项 0）」；设计评审 v2.3 §11「PASS——7 项全 PASS + QA PASS，建议放行」 |
| 4 | 无新增 `SCRIPT ERROR`／无新增孤立脚本／噪声口径 | ✅ | 整轮 20 份日志 `SCRIPT ERROR` 0、`det == 0` 0、`No Bone2D children` 0；`--quit` 只剩 W3（`6 ObjectDB instances were leaked` + `3 resources still in use`，与 Sprint-1 同值）；`audit_project.py` 脚本 64 / 孤立 1 / 数据 17 孤立 0 |
| 5 | Git 工作区干净 | ✅ | 全部 Story 与配套 docs 均已提交；`forest_seed_coverage.json` 探针写出的 `generated_at` 已 `git checkout --` 还原；`.tmp_eval/` 为 gitignored 本机临时目录（不影响工作区干净；含诊断脚本与 QA `--verify` 重建输出 `pixel_grove_rebuild/`，未入库） |

**白名单收紧门控句（定稿，后续 Sprint 沿用）**：所有探针／回归链／`--quit` 的 `det == 0` 与 `No Bone2D children` 计数必须为 0；白名单只剩 W3／W4 ＋ `probe_hero_anim` 的 W6×1；出现 W1／W2／W5 任一行即红。

---

## 3. 交付清单（按计划顺序；一 Story 一提交）

| # | 项 | commit | 守门 / 验收 | 关键结果 |
|---:|---|---|---|---|
| 1 | `S1-01` `hero_roster[theme_id] → hero_id`（BLK-2 判据 1/3） | `4087580` | 新探针 `probe_hero_roster`（20 条） | `index.json` `format_version: 2` + 顶层 `hero_roster` 10 对（逐字 §3.4.1）；`ThemeCatalog.hero_roster()`（JSON 优先、回副本）、`hero_id_for()`（未知回落 `h0_forest_monkey`）、`current_hero_id()`；`format_version > 2` 拒载；旧解析不动；`probe_hero_roster 20/0`；`face_snapshot` +6/−0 |
| 2 | `S1-03` `hero.gd::_atlas_path()` 改走 `hero_id`（判据 2/3、3/3） | `187c05b` | `probe_hero_anim` 16→**22** 条 | 先问 `ThemeCatalog.current_hero_id()`；`hero_id ≠ H0` 且专属档存在 → `hero_<hero_id>_<action>_<DIR>.png`，否则回落 H0 别名；缺表每 hero_id 只 warn 一次（`_roster_warned`）；`_atlas_texture` 缓存键带 hero_id；**`nosword` 活码保留**（卡面旧指已勘误）；判据③ grep 0 命中；`probe_hero_anim 22/0`（48 条路径＝拆前同集合）；`face_snapshot` +1（`HERO_ID_ALIAS_ONLY`）；README 新 **W6**（探针诱发缺表警告恰 1 行） |
| 3 | `S2-07` `gen_pixel_ui.py` 合并式 manifest ＋ 覆盖守卫 | `92e9267` | 工具（QA 亲手连跑 ×2） | `write_manifest()`：先读现有 → 只刷新自己 22 条、14 条 `icon_elem_*` 原样保留、顶层键序不动；`boss_bar_already_recolored()` 色板单一来源 `recolor_boss_bar.SWAP/KEEP`，已改色则跳过写盘；docstring/README §5 改写；`ui_kit_contact.png` 刷新为确定输出（旧入库版停在改色前旧紫）；连跑两次 `assets/ui` 与 `design/ui-export` 零 diff；`gen_ui_icons.py`／`recolor_boss_bar.py` 幂等；audit 孤立仍 1 |
| 4 | `S7-11` 字体档对齐（裁定 ②／U7） | `1f357fd` | `probe_boot` 35/0 warn=0；`probe_face_snapshot` 2/0 | 工程择 **A＋B 互补**：`FONT_FILES` 的 `hud`/`ui` 改指 `NotoSansTC-Variable.ttf`（＝`FONT_FALLBACK`/`body` 同档），`font()` 缺档改 `push_warning` 后回落；注释写明裁定②；未加 autoload（仍 11）、未动 `fetch_fonts.py`／`pixel_label.gd`；grep 只剩 1 行注释；`face_snapshot.txt` 无 diff；渲染零变化 |
| 5 | `DEBT-det0`：`det == 0` ×16 清查（**未走备案，真归零**） | `f13c132` | 逐支 `det == 0` 计数 | 根因（读 `skeleton_2d.cpp`）：`Bone2D.rest` 默认零矩阵、运行时不从 transform 推导 → `Skeleton2D::_update_bone_setup()` 对每根骨 `affine_inverse()` → 16 根骨 16 条。修：`bone.set_rest(Transform2D(0.0, bone.position))`（相对父骨本地 rest，det=1）；另 `Skeleton2D` 改为离树建好最后才 `add_child` → **W2 ×11 一并归零**；不动结构、无视觉变化；无副作用旁证：`probe_perf 6/0`（median 6.90ms vs golden 6.89，偏 0.1%）、`probe_draw 3/0`（`_draw calls=2 · helper calls=2`）、`probe_face_snapshot 2/0`；README W1／W2 移出白名单，改「已清零：再出现即红」 |
| 6 | `probe_hud_pointer` 对照组断言轮询化 | `3df66f2` | 自身 **15/0 ×3** | 新增 `_poll_physics(pred, max_frames)` 有界轮询物理帧；`GUARD_WAIT_FRAMES=8`（8 帧内任一帧 `_attack_cd > 0` 即 FAIL，比旧码更严）、`POLL_MAX_FRAMES=30`（实测 2/30）；对照组断言未删、判据未软化；Sprint-1 的 FLAKY-SENSITIVE 销项 |
| 7 | `assets/terrain/manifest.json` objects 21 → 36 | `1046241`（＋`28229ea` README） | 纯 Python（QA 复核） | 新增 pixel-grove 15 条（末尾追加、schema 一致）；旧 21 条逐条深等；`object_count: 36`；量测口径以旧 21 条反推校准（21/21 精确复现）；`build_props.py --verify` 15/15 byte-identical；`qa_props.py` 14/15（唯一 `stone_bridge` = 既有书面例外，见 §5 第 13 项）；README 更新（21 旧 + 15 新、合成图仍旧 21 件、`scatter_decor` 注意段、`isolated` 门槛说明、`build/write_readme.py` 与 `build/render_objects.py` 覆写警示） |

### 3.1 配套提交（不占 Story 编号）

| commit | 内容 |
|---|---|
| `a7469a6` | 设计开卡文档：`S7-10` 注③ 软引用改硬引用（`§1.3-5，0a186dd`）；`S7-11` 裁定落 **U7**（`01a-design-decisions.md`）；`gdd/theme-pack-contract.md` §3.2/§3.3/§4.1 对齐顶层 `hero_roster` 单一事实源；`adr/ADR-002-theme-pack-hero-roster.md` D-11 加对齐注（`hero_id_for` 未知回 `h0_forest_monkey`） |
| `b57a09d` | 新建 `06-sprint-02-design-review.md`；`S1-01`／`S1-03`／terrain 评审 PASS；卡面勘误三处（`S1-01` 守门改 `probe_hero_roster`、`S1-02` 注明 `format_version=2` 已由 `S1-01` 完成、`S1-03` nosword 改「保留活码」）；BLK-2 记 🟡「证据齐·待 QA」 |
| `7cadb59` | 四处「重跑顺序注」改「顺序无关 · S2-07 后」（3 个受控文件：`design/assets-inventory.md`、`docs/studio/04-asset-spec.md` §5.3、`design/reference/2026-12-24_elem-icons/README.md`；第四处 `_archive/2026-12-25_boss-bar/MANIFEST.md` 按 `.gitignore` 策略不入库，仅本地盘更新——主理人裁定①）；art 自验两套顺序 278 档 md5 全等 |
| `f6302ea`／`67b2e7c` | 设计评审 v1.1（`S2-07`／`S7-11` 双 PASS；U7 记落地 A+B；补记 `7cadb59` 与 archive 档口径） |
| `6a2fb05` | V-7：`03-accessibility-spec.md` v1.2→**v1.3**（`I-05` 现况注对齐 `S7-11`）；`02-art-bible-v2.md` G-8 补「已落地 `S7-11`/`1f357fd`」；`assets-inventory.md` 补 contact 次序声明（以 `assets/ui/` 为准） |
| `208a496`／`3f6f739`／`0a0484a` | 评审 v1.2（V-7 闭合）；`assets-inventory.md:75` 生成器归属更正（V-8）；评审 v1.4（V-8 闭合 + 订正 vfx 四支非六支） |
| `de2679c`／`682e8d2`／`d306d38` | 评审 v1.5／v1.6／v1.7（`DEBT-det0` PASS、`probe_hud_pointer` PASS → 7 PASS／0 待审；V-9~V-11 → Sprint-3 文件清扫；白名单门控句定稿） |
| `92b44fb`／`feea7e8`／`e920b5f`／`2463282` | 评审 **v2.0 终稿**（QA 复跑回填、**BLK-2 ✅ 已关闭**、总结判定 PASS；同步 `04-epics-stories.md` §10 与 `03-architecture-review.md` §7/§8.2/§11）；**v2.1** 措辞订正（`05-sprint-01-qa.md`「原文冻结 + 已加 v1.4 勘误注 `c0604ac`」；`04-epics` BLK-1 列改 ✅ 已关闭、BLK 汇总行改「4 条全关」）；v2.1 措辞 nit（「对当前 HEAD」改「对 `92b44fb` 及其后 docs-only 提交（至 `feea7e8`）」）；**v2.2** 补挂账与出处引用（§8 补 Q-16；CONCERNS-1 出处改引 `art-asset-register.md:325-326` 并括注 QA Q-13；锚点后 9 档＝7 docs + 2 README 的字面订正；判定不变）；**v2.3** `9162f3a` 订正 §1⑥ 提交计数（钉住 EXIT 落盘 `d4fe2c8`＝12 条，不再写 `..HEAD`；判定不变） |
| `c3a23c6`／`bf73815`／`39cb02a`／`a645414`／`0b7741d` | `06-sprint-02-qa.md`：QA 计划（14 支 220→222 口径、白名单变化、TC-01~TC-07 用例、门控 5 条、串行纪律）；在途口径（W1/W2 退出、文档判据放宽、`--quit` 实测计数） |
| `c5144b7`／`c0604ac`／`8a2929d`／`af5eaf5` | QA 独立复跑回填（**PASS @ `0b7741d`**，14 支 222 条、20 份日志全 0、`S2-07` ×2、terrain 校验、BLK-2 四判据齐）；两裁定落地（CONCERNS-1 关闭；Q-14 勘误 `05-sprint-01-qa.md` +4/−0）；CONCERNS-1 出处改引 `art-asset-register.md:325-326` + 新增 Q-15／Q-16（`8a2929d`）；Q-15 关闭（`af5eaf5`） |
| `28229ea`／`d40c8b7` | `assets/terrain/README.md` 口径修正 + §4.1/§4.2（21 旧 + 15 新、注意段、`isolated` 说明、两张覆写警示）；`stone_bridge` 两处 README 字面对齐主理人裁定 ①（`design/reference/pixel_grove_props/README.md:51`、`tools/pixel_grove_props/README.md:70`，「处置待主理人裁定」→「已裁定①接受为书面例外、不重生」，2 档 2+/2−） |

---

## 4. 本冲刺关闭／推进的既有事项

1. **BLK-2 关闭**：`hero_roster`（10 对单一事实源）＋ `_atlas_path` 走 `hero_id` ＋ H0 别名回落 ＋ 探针守门；**H1 48 表解禁**（本波不入库，见 §5 第 8 项）。至此 **4 条 BLK 全部关闭**（BLK-1 Sprint-1、BLK-2 Sprint-2 Wave 1、BLK-3、BLK-4）。
2. **`DEBT-det0` 清零，并顺带清掉 W2**：`det == 0` 16 → 0、`No Bone2D children` 11 → 0；白名单单边收紧为「W3／W4 ＋ `probe_hero_anim` W6×1」，噪声不再掩盖真错。
3. **`S2-07` 重跑顺序无关**：三支素材生成器（`gen_pixel_ui.py`／`gen_ui_icons.py`／`recolor_boss_bar.py`）任意顺序重跑逐字节不变（art 278 档 md5 全等、QA 亲手 ×2）；`ui_kit_contact.png` 刷新为确定输出。
4. **`S7-11` 裁定②落地**：字体档不再「写着像素字、跑着 Noto」的静默不一致——`FONT_FILES` 四 key 全指实存档，缺档 `push_warning`；`I-05` v1.3／G-8 v2.3／U7 三处同口径。
5. **`probe_hud_pointer` FLAKY-SENSITIVE 销项**：有界轮询物理帧，×3 逐字一致，判据反而更严（守卫 8 帧逐帧取样）。
6. **terrain manifest 口径补齐**：objects 36 条与运行表／`asset_specs.json` 对齐；README 同步（含 `scatter_decor` 潜伏点与两张覆写警示）。
7. **治理文档对齐**：卡面勘误三处（`S1-01` 守门探针、`S1-02` 前置、`S1-03` nosword 活码）；契约 §3.3／ADR-002 D-11 对齐 `hero_id_for` 未知回 `h0_forest_monkey`；`03-architecture-review.md` 与 `04-epics-stories.md` BLK 状态全部收口（BLK-1／BLK-2 ✅、4 条全关）；Sprint-1 断言记账订正 **194 → 196 → 222**（Q-14）。

---

## 5. 遗留（全部不阻断，逐条有去向）

| # | 项 | 性质 | 去向 |
|---:|---|---|---|
| 1 | V-5：`_atlas_cache` 换主题不清旧 hero 项（10 英雄时累积） | 缓存上界 | Sprint-3 与 `on_theme_chosen()`／G-7 上界一起定 |
| 2 | V-6：`gen_pixel_ui.py` `keep_on_disk` 分支尺寸/边距写成字面值 | 低·可选 | Sprint-3 文件清扫（抽常量） |
| 3 | V-9：`hero_rig.gd` `set_rest(Transform2D(0.0, bone.position))` 硬写「只有位移」 | 低·可选（日后 BONES 加角度/缩放会静默失真） | Sprint-3 首个小卡改 `set_rest(bone.transform)` 或加注 |
| 4 | V-10：`probe_reset_run_state.gd:18`／`probe_flash.gd:143` 注释仍写「会有 16 行既有 det==0」 | 低·文档 | Sprint-3 文件清扫 |
| 5 | V-11：`tools/probes/README.md` 标题「六条硬规矩」但已有第 7 条 | 极低 | Sprint-3 文件清扫 |
| 6 | Q-12：`iso_terrain.gd:94 scatter_decor()` 消费 `objects` 全表（无 cls/size 过滤） | 潜伏缺陷（今日仅 `modern_forest` enabled → 零影响） | **Sprint-3 优先卡**（启用任何非森林主题前必须加过滤，挡第二主题） |
| 7 | `audit_project.py` 对 hero 零规则（`theme-pack-contract.md:210` 的 CI 检查尚未存在） | 守门缺口 | Sprint-3 工程小卡（守 E-1：禁止无 `hero_id` 的新 48 表） |
| 8 | H1 48 表入库前置包（已解禁，**本波不入库**；QA Q-16 同记）：B1 `probe_hero_anim` 的 S1-03 那 6 条须随入库同批复查：其中 **2 条立即转红**（`:152` 48 条全回落别名、`:155` `_roster_warned` 恰一键 h1）、1 条待实跑复核（`:158` `_roster_path_cache` == 48）、3 条不受影响（`:137`／`:143`／`:161`）；改法＝双分支（H1 有表→走 `hero_h1_*`、warn 0；负向改用尚未有表的 hero_id 如 `h2_corp_data_reaper`/`modern_corp` 保留回落/warn-once/cache 验证）；B2 `tools/build_pixellab_hero_a0.py` 加 `--hero-id` + 拒绝写别名的 guard；B3 原始素材尚未生成（等 PixelLab/retrodiffusion 额度）；B4 `art-asset-register.md` H1 登记行 + PixelLab 凭据（与 G-9 同批补）；B5 规格按 art-bible §2.1；B6 `assets-inventory.md`／`theme-hero-asset-plan.md`／`pixellab-daily-log.md` 入账 | 阻塞 H1 入库 | Sprint-3 开卡（art 主责 B2/B4/B6，工程 B1，B3 等素材） |
| 9 | 7 条发布红线全开：G-9（H0 凭据）、G-1（森林敌人 40 表等）、G-2（crystal/tower/barracks/mob/fx）、G-7（terrain 原 21 件 Doubao 授权）、G-5（wolf 条款）、G-6（ChatGPT 插画商用条款）、G-10（stacking 仅补登记） | 发布前置，**不阻 Phase 5** | 各归属 Sprint（授权补齐与资产收口） |
| 10 | 设计侧未闭环验证类：真人键鼠手感、多种子 N≥20 胜率、R4W12 终局首領可击倒性 VERIFY、可见全屏帧率 | 验证缺口 | Sprint-3+ 随功能落地补 |
| 11 | `tools/fetch_fonts.py` `.otf` 补丁 | 选项①工具、非阻断可拖 | 留待日后启用像素字时再做 |
| 12 | `tools/scan_font_sizes.py`（`AC-04` 扫描脚本未入库） | 归工程/CI | `S7-10` 开卡时一并（`S7-10` 依赖 `S7-11` 已解 + `S3-05/06/09`） |
| 13 | `stone_bridge` qa_props 14/15 | 既有书面例外 | 主理人裁定接受（CONCERNS-1 关闭，QA 文档编号 Q-13；裁定原文见 `design/art-asset-register.md:325-326`「接受為書面例外（不重生）」）；两处 README 字面已对齐（`d40c8b7`，见 §3.1）；QA Q-15 已关闭 |

---

## 6. 过程回顾

**做得好的**
- 一 Story 一提交、探针守门、独立双签在 1 小时内跑完 7 项；每项 hash 能在 plan／QA §6.1／设计评审 §1 三处对账。
- **白名单单边收紧且被实测兑现**：`DEBT-det0` 没有走「最小白名单」备案，工程读引擎源码定死根因（`Bone2D.rest` 零矩阵）并顺带清掉 W2；QA 整轮 20 份日志实测全 0。
- **独立验证真的抓到了东西**：art 用两套顺序跑三支生成器（278 档 md5 全等）；design 独立实跑 `S2-07` 三支并逐色核对 contact 导出图；QA 亲手连跑两次 `gen_pixel_ui.py` 并把 `S2-07` 幂等从「自报」变成「被独立验证」。
- **卡面过时如实回报而非盲从**：`S1-03` nosword 是活码不删、`S1-02` 前半已由 `S1-01` 完成、`S1-01` 守门探针改 `probe_hero_roster`——都由工程查实、设计勘误落档。
- **不自掩**：design 自查订正 v1.3 误记（vfx 导出产出者四支非六支）；QA 自查 §5 2.6 口径笔误（`qa_props` 14/15）；Sprint-1「194」记账订正为 196 并只加不改补勘误；design v2.1 明写「v2.0 原写『不改』与 `c0604ac` 事实不符，已改」。
- **H1 解锁核对没有停在「BLK-2 关了」**：art 只读核出 B1~B6（其中 B1 探针会被入库动作打红 2 条），提前拦在 Sprint-3 入口，避免「解禁即踩雷」。

**出过的错／坑（都已修或已记去向）**
1. `S1-03` 卡面「删 nosword 死码 `:353-357`」过时（现 `:388-391` 是活码）→ 工程保留、design 勘误（V-3）。
2. ADR-002 D-11 写 `hero_id_for` 未知回 `""`，与卡面「未知主题回落 H0」冲突 → 主理人裁回 `h0_forest_monkey`，design 对齐 contract §3.3／ADR D-11／§4.1。
3. `_archive/2026-12-25_boss-bar/MANIFEST.md` 被 `.gitignore` 忽略 → 裁定①保持 ignored、不 `-f`、仅本地盘更新。
4. Sprint-1 断言总数记账笔误（194 应为 196）→ Q-14 勘误，原文冻结只加注。
5. `design/ui-export/ui_kit_contact.png` 入库版停在 boss 血条改色前旧紫 → 随 `S2-07` 刷新为确定输出（`abb91c80…`）。
6. 判据③ grep 字面陷阱：工程第一版把 `return "res://assets/sprites/hero_%s_%s.png"` 写进注释导致 grep 命中 1 → 改注释措辞后 0 命中。
7. 新噪声 W6：`probe_hero_anim` 刻意触发 H1 缺表警告 → 白名单窄豁免「恰 1 行、仅此一家」，QA 核验其他 13 支 0 行。
8. 设计评审 v2.0 写「`05-sprint-01-qa.md` 不改」与 QA 已加 v1.4 勘误注（`c0604ac`）不符 → v2.1 订正。

---

## 7. Sprint-3 派发建议（待用户签字后开工）

**Wave 2 主体（建议）**
1. **治理收尾小包（先做，半天内）**：Q-12 `scatter_decor` 过滤（挡第二主题，优先）；`audit_project.py` hero 规则（守 E-1）；文件清扫 V-6／V-9／V-10／V-11；`stone_bridge` 两处 README 字面（见 §3.1 微修）。
2. **`EPIC-3` 步 1–4（`S3-01`~`S3-04`：`enemy`／`hero`／`talent_panel` 拆分，受 14 支探针守门）**；`S3-05`／`S3-06`／`S3-09` 视余量接续 → 解锁 `S7-10`（字号清理，前置 `S7-11` 已关）。
3. **`EPIC-4` `S4-01`~`S4-03`**（`crystal_active` 数据与状态机）；**`EPIC-5` `S5-01`~`S5-03`**（商店面板 ＋ gate）。
4. **`EPIC-7` `S7-01`（`Access` autoload）→ `S7-02`~`S7-09`**（注意：autoload 现为 11，`S7-01` 加 `Access` 后为 12，需同步 `probe_boot` 的 autoload 断言口径——Sprint-2 的「autoload 仍 11」约束只属 `S7-11`）。
5. **`EPIC-2` `S2-01`~`S2-06`**（素材清单校验链）。

**并行美术**
- H1 48 表入库前置包（B1~B6）：素材（B3）到位前先做 B2 工具泛化与 B4 登记/凭据；B1 探针改写与入库同批。
- P1／P2 backlog；实机合成图（待 S2／S3／S12 挂载）。

---

## 8. 签字点

- Sprint-2 Wave 1 EXIT：**PASS**（本文件 §1）。QA 与设计评审判定均为 advisory，最终放行由用户确认。
- Sprint-3 是否按 §7 开工（建议先做 Wave 2 的治理收尾小包 + `EPIC-3` 步 1–4）；仍沿用「一 Story 一提交 ＋ 探针守门 ＋ 独立双签」纪律与 §2 的白名单收紧门控句。
