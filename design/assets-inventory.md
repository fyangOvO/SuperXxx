# 素材四类清单（运行时 / 来源 / 备用 / 可重建）

整理日期：2026-12-23（2026-12-24 更新退役条目）　｜　依据：本地 `cleanup/2026-12` 工作区实测（`tools/audit_project.py` 重跑）+ 目录清点
统计口径：**文件数不含 `.import` / `.uid`**；体积为原始文件字节数。授权单点登记表仍是 [art-asset-register.md](art-asset-register.md)，本文只做**分类、来源、动态路径与缺口盘点**。

## 0. 分类规则与总览

| 类别 | 定义 | 位置 | 是否进 Godot 导入 | 是否进发布包 | 处置规则 |
|---|---|---|---|---|---|
| A 运行时必要 | 游戏加载或动态路径会用到；**无法由仓库内工具重建** | `assets/`（除 `_source`/`_standby`） | 是 | **是** | 删除前必须同时满足：无静态/动态引用 + 有授权清晰的替代或登记为可重建 |
| B 可重建产物 | 运行时会用，但可由仓库内脚本 + 数据/源素材重新生成 | `assets/` 子集（见 §2） | 是 | 可移出（需构建时重生成） | 可重建且已登记；**重跑生成器前先 diff**，避免无意改画面 |
| C 来源素材 | 交付包解压原档、第三方参考包，供离线制作/重新导出 | `assets/_source/` | 否（`.gdignore`） | 否 | 保留在仓库，不进导出包 |
| D 备用素材 | 已下载但尚未接线的字体/音效/音乐 | `assets/_standby/`（另见 §4 的运行时内备用项） | 否（`.gdignore`） | 否 | 保留；需要时复制到对应运行时目录再引用 |
| E 归档 | 已确认移出 `res://` 的残留/验证产物 | `_archive/` | 否（`.gdignore`） | 否 | 可随时删除；可追溯清单在 `_archive/*/MANIFEST.md` |

| 类别 | 文件数 | 体积 |
|---|---|---|
| A 运行时必要（含 B） | 2,676 | 154.80 MB |
| ├ 其中 B 可重建产物 | 407 | 23.88 MB |
| C 来源素材 `assets/_source` | 965 | 19.36 MB |
| D 备用素材 `assets/_standby` | 121 | 39.00 MB |
| E 归档 `_archive` | 11 | 0.17 MB |

> `design/` 下的参考图、提示词汇总、导出联系表（约 138 MB：`reference/` 44.7 MB、`ui-export/` 29.7 MB、`forest/` 23.0 MB、`hero-key-visual/` 17.7 MB）属于**离线制作资料**，不属于上述四类，也不进发布包。

## 1. A 运行时必要素材（按目录）

| 目录 | 文件数 | 体积 | 内容 | 运行时引用方式 | 授权 / 来源状态 |
|---|---|---|---|---|---|
| `assets/sprites/` | 138 | 32.11 MiB | 现行 PixelLab A0 赤瞳战猴 48 表（`hero_<action>_<FACING>.png`）、骨架分件回退 78（`body_*`/`weapon_r_*`）、敌人表与占位 | 静态 + **动态路径**（§1.1） | A0：PixelLab 生成（ID `91079600-...`）；wolf/boar：Pixellab 生成；8 kind 40 表：已交付（**未在授权表登记，待补**）；`body_*`/`weapon_*` 来源待补登记。**2026-12-24 退役**：旧英雄 v1 整图/无剑底板/装备与武器 overlay 共 2,067 PNG（43.20 MiB）已归档 `_archive/2026-12-24_hero_v1_retire/`，见该目录 `MANIFEST.md` |
| `assets/fonts/` | 4 | 27.47 MB | `NotoSansTC-Variable.ttf`、`NotoSerifTC-Variable.ttf` + 两份 OFL 文本 | `UiTheme.font()` 分层字体，缺席 Fusion/Ark 时回落 Noto | **SIL OFL 1.1**（授权文本随附） |
| `assets/fx/skills/` | 222 | 23.33 MB | 技能/分级/主题战斗/氛围特效（`skill_*` 40、`tier_*` 39、`unit_*` 77、`amb_*` 35、`boss_*` 10、`mob_*` 10、`element_*` 7、`pickup_*` 2） | `SkillFx` / `Fx` 读 `data/*.json` 按 id 加载 | **MIT**（pixelfx，`tools/pixelfx/LICENSE`、`NOTICE.md`）；**属 B 可重建**，见 §2 |
| `assets/audio/` | 19 | 19.61 MB | 14 个音效 wav + 4 首音乐（2 首已接线：`crystal_cave.mp3`/`creepy_forest.ogg`；2 首备用：`cave_theme.ogg`/`field_of_dreams.mp3`）+ `music/CREDITS.txt` | `Sfx` / `Music` 按 key 播放 | 音乐：**CC0 1.0**（CREDITS.txt，OpenGameArt）；14 个 wav：**已核实登记**（2026-12-24：14/14 SHA-256 逐字节匹配 `_standby/sfx/rpg_sound_pack`，CC0 1.0，映射见 `design/ludo-toolbox-audit.md`） |
| `assets/ui/` | 52 | 9.26 MiB | 主题像素 UI 套件 22 张 + manifest、**元素图标 14 档**（`icon_elem_{wind,fire,ice,thunder,poison,light,dark}[_glyph].png`，2026-12-24）、点阵标题/字体图集、4 张高张力插画 jpg、2 张透明抠图人物、`hero_promo.miora` | `UiTheme` 读 `assets/ui/manifest.json`；封面/剧情/演出读 jpg 与 cutout；图标 → `hud.gd:126` / `loadout_panel.gd:120`（**挂载待工程，见 §2 注**） | 套件与图集：`tools/gen_pixel_ui.py`、`gen_pixel_font_atlas.py` 原创生成（**属 B**）；**元素图标：`tools/gen_ui_icons.py` 原创生成（属 B，2026-12-24 新增）**；`bar_fill_boss.png` 改色：`tools/recolor_boss_bar.py`；插画与抠图：用户以 ChatGPT Images 生成（商用条款待逐条核对） |
| `assets/ui/talent/` | 129 | 0.13 MB | 星盘节点/分支/徽章/进度条等像素素材 + `manifest.json` | `TalentStyle` / `TalentChart` 读取 | 原创，`tools/gen_talent_assets.py` 生成（**属 B**） |
| `assets/forest/` | 21 | 0.21 MB | 森林地形装饰、树、崖、围栏、遗迹等 20 张 + 说明 | `ForestBattlefield` / `gen_forest_assets.py` 产物 | 原创，`tools/gen_forest_assets.py` 生成（**属 B**） |
| `assets/terrain/` | 27 | 0.16 MB | 等角地形图集、21 件地表物件、符文圈、出生点、`manifest.json`、`README.md` | `ForestBattlefield` / `IsoTerrain` 按 `manifest.json` 的 `file` 动态加载 | 用户以 Doubao `seedream_5.0_flash` 生成 + 离线 `build/obj3.py` 后处理（**该脚本不在仓库，不可在仓库内重建**）；授权**未登记，待补** |
| `assets/anim/` | 8 | 0.01 MB | 3D 骨架动画 `.tres`（`hero_{idle,walk,attack,...}`） | 不被运行时读取，仅作 `tools/rig_converter.gd` 的输入 | 项目自制；**工具链源文件，保留**（审计记为「未引用」，非垃圾） |
| `assets/anim_iso/` | 8 | 0.02 MB | 2D Skeleton VALUE 轨道动画 `.tres` | `HeroRig` 动态加载 `res://assets/anim_iso/hero_%s.tres` | 项目自制，由 `tools/rig_converter.gd` 从 `assets/anim/` 转换（**属 B**） |
| `assets/barracks/` | 3 | 0.01 MB | `barracks_body/damaged/banner.png` | `barracks.gd` 读 body/damaged；**`barracks_banner.png` 未被引用**（实际用 `assets/fx/barracks_banner.png`） | 交付素材，登记待补；未引用项见 §5 |
| `assets/tower/` | 5 | 0.01 MB | `tower_body`、`tower_top_4dir`、`tower_disabled`、`tower_arrow`、`module_icons.png` | 前四者被 `tower.gd`/manifest 使用；**`module_icons.png` 未被引用** | 交付素材，登记待补；未引用项见 §5 |
| `assets/crystal/` | 6 | 0.03 MB | 水晶 pulse/broken 帧、基座、符文圈、修复层 | `crystal.gd` | 交付素材，P0 验收已记录，授权表待补 |
| `assets/mob/` | 6 | 0.03 MB | 小怪攻击特效 6 张 | `Fx` 读 manifest | 交付素材，登记待补 |
| `assets/fx/`（顶层） | 25 | 0.12 MB | 核心 VFX、7 元素弹道/命中、`tower_arrow`、`barracks_banner/unlock`、`sword_wave`、`gem_burst` 等 | `Fx` 读 `data/vfx/manifest.json` | 交付素材；`pixelfx` 系列已登记，其余（核心/元素/兵营/剑气）**待补登记** |

### 1.1 动态路径（审计脚本无法静态确认，导出/清理前必查）

| 文件:行 | 拼接模式 | 覆盖素材 |
|---|---|---|
| `scripts/enemy.gd`（`sheet_name` + `state`） | `res://assets/sprites/<kind>_<state>.png`，`<kind>_idle.png` 存在性探测 | 8 kind + boss 的 40 张精灵表 + `enemy_*` 占位 + `wolf_*` |
| `scripts/hero.gd` | `hero_<action>_<FACING>.png`、`hero_<action>_nosword_<FACING>.png` | 英雄 8 向整图 480 张 |
| `scripts/hero.gd` | `gear_weapon_<variant>_<action>_<FACING>.png` | 武器 overlay（6 种 × 动作 × 方向） |
| `scripts/hero.gd` | `hero_gear_<slot>_<action>_<FACING>_0118.png`、`gear_<slot>_<code>_<action>_<FACING>.png` | 装备 overlay 1,584 张 |
| `scripts/hero_rig.gd` | `assets/anim_iso/hero_<action>.tres`、`assets/sprites/<part>_<DIR>.png`、`body_<part>_<DIR>.png`、`weapon_r_<DIR>.png` | 2D 骨架动画与分件（回落路径） |
| `scripts/forest_battlefield.gd`、`scripts/iso_terrain.gd` | `"res://assets/terrain/" + obj["file"]` / `prop["file"]` | 地形物件（清单在 `assets/terrain/manifest.json`） |
| 数据驱动间接引用 | `data/vfx/manifest.json` → `assets/fx/*`、`assets/fx/skills/*`、`assets/mob/*`；`data/skills.json` → `assets/fx/skills/*`；`assets/ui/manifest.json` → `assets/ui/*`；`data/talents/*.json` + `assets/ui/talent/manifest.json` | 特效、UI、星盘素材 |

> 任何「按目录批量删素材」前，先跑 `python tools/audit_project.py` 并核对本表；`enemy.gd` 对缺失精灵表会静默回退占位（如 wolf 三态），**缺图不会报错，只会观感退化**。

## 2. B 可重建产物（运行时会用，但可重新生成）

| 产物 | 文件数 / 体积 | 生成器（仓库内） | 输入 | 重建说明 |
|---|---|---|---|---|
| `assets/fx/skills/*.png` | 222 / 23.33 MB | `tools/build_skill_progressions.mjs`、`build_theme_combat.mjs`、`build_scene_ambient.mjs` → `tools/export_pixelfx_skills.mjs` | `data/skills.json`、`data/theme_units.json`、`data/scene_ambient.json`、`tools/pixelfx/`（MIT） | **完全可重建**；重跑后与旧图 diff，确认仅预期差异 |
| `assets/ui/*.png`（22 张套件，像素小图）+ `assets/ui/manifest.json` | 23 / 0.02 MB | `tools/gen_pixel_ui.py` | 脚本内色票/尺寸常量 | 原创；可重跑，`manifest.json` 同步生成 |
| **`assets/ui/icon_elem_*.png`（元素图标 14 档 = 底板 7 + `_glyph` 7）** | 14 / 0.017 MB | `tools/gen_ui_icons.py` | 脚本内 24×24 逐像素定义 | 原创、可重跑；A 案（符号 `#E4ECEF`）／两层 14 档。规格 `docs/studio/04-asset-spec.md` §1（v1.1）；QA `design/reference/2026-12-24_elem-icons/QA.json` |
| `assets/ui/pixel_font_atlas.*`、`pixel_title_atlas.*` | 4 / 0.17 MB | `tools/gen_pixel_font_atlas.py` | 脚本内字形表 | 原创；可重跑 |
| `assets/ui/talent/*` | 129 / 0.13 MB | `tools/gen_talent_assets.py` | `data/talents/*.json` + 脚本内绘制 | 原创；可重跑 |
| `assets/forest/*`（含 `ramps/ramps.json`） | 21 / 0.21 MB | `tools/gen_forest_assets.py` | 脚本内程序绘制 | 原创；可重跑 |
| `assets/anim_iso/*.tres` | 8 / 0.02 MB | `tools/rig_converter.gd`（headless） | `assets/anim/*.tres`（由 `tools/build_hero_anims.gd` 生成） | 可重跑；需 Godot headless |
| `design/vfx-export/*`、`design/ui-export/*` 联系表 | — | `tools/make_*_contact.py`、`make_ambient_contact.py` 等 | 上述产物 | 仅离线预览，不进发布包 |

> 本次**没有重跑任何生成器**（避免无意改写已验收画面）。移出发布包前建议逐个在独立副本重跑并比对哈希；`assets/terrain/*` 因离线后处理脚本未入库，**不算可重建**，仍在 A 类。
>
> **⚠ 重跑顺序（2026-12-24 补）**：`tools/gen_pixel_ui.py` 会**整体重写** `assets/ui/manifest.json`（只含它自己的 22 条），并把 `bar_fill_boss.png` 还原成旧色 `#7E6098`／`#46345C`。正确顺序 ＝ `gen_pixel_ui.py` → **`gen_ui_icons.py`**（补回 14 条 manifest）→ **`recolor_boss_bar.py`**（把 boss 条改回 `#9A78B8`／`#5B466F`，它从 `_archive/2026-12-25_boss-bar/` 读原版、幂等）。

## 3. C 来源素材 `assets/_source/`（965 文件 / 19.36 MB，`.gdignore`）

| 内容 | 体积参考 | 来源 / 授权 | 说明 |
|---|---|---|---|
| `kenney-td-topdown/` + zip、`kenney-tinybattle/` + zip、`kenney-tinydungeon/` + zip | 约 12 MB | **Kenney CC0**（目录内附 `License.txt`；`assets/sprites/LICENSE-kenney-tinybattle.txt` 亦保留） | 早期占位素材原包；当前运行时不引用（Kenney 占位已由正式像素素材替换），仅作对照/重导出 |
| `rpg_sound_pack.zip` | 约 12 MB | CC0（Artistic Dude，见 `_standby/MANIFEST.txt`） | 音效原包，与 `_standby/sfx/` 同内容（审计报 40 组重复多为本包与 `_standby` 同文件） |
| `_contact-battle.png`、`_contact-terrain.png`、`_contact-units.png`、`_zoom-tinybattle.png` | 很小 | 项目自制预览 | 可随时删，不影响运行 |

**运行时不引用、但保留**：按基准「`_source`/`_standby` 可能供离线制作或重新导出使用，不能只凭运行时无引用判为垃圾」。

## 4. D 备用素材（121 文件 / 39.00 MB，`.gdignore`）

`assets/_standby/`（121 / 39.00 MB）：
- `fonts/`：Silkscreen、Press Start 2P、Cinzel、Noto Sans TC 等像素/奇幻字体（**SIL OFL 1.1**）
- `sfx/rpg_sound_pack/`（解压目录）+ zip：RPG Sound Pack（**CC0**，MANIFEST 记 220 个 wav，按 magic/swing/interface/items/monsters/misc 分类）
- `MANIFEST.txt`：分类、许可、建议对应表与待补项

另有两处**物理上仍在运行时目录、但实际处于备用/保留状态**（审计列为「运行时未引用」）：
- `assets/audio/music/cave_theme.ogg`（3.06 MB）、`field_of_dreams.mp3`（3.23 MB）：音乐 CREDITS.txt 明示「備用（尚未接線）」；可择机移入 `_standby/music/`（需同步 CREDITS 路径说明）。
- `assets/anim/*.tres` ×8：工具链源文件（见 §1）。

## 5. 运行时未引用项（15 文件 / 6.31 MB）与处理建议

> **2026-12-24 已执行退役（归类 E 归档）**：旧英雄 v1 整图 `_backup_hero_v1/`（48）、`_legacy_128/`（3）、无剑底板 `hero_*_nosword_*`（48）、v1 装扮 `hero_gear_*`（384）、装扮/武器层 `gear_*`（1,584）共 **2,067 PNG / 43.20 MiB**（含 `.import` 4,086 档 / 45.12 MiB）已移至 `_archive/2026-12-24_hero_v1_retire/` 并附 `.gdignore` 与 `MANIFEST.md`；`scripts/hero.gd` `PIXELLAB_HERO_SKIN=true` 下无运行时引用，`godot --headless --quit` 导入零错误。英雄素材改按 [theme-hero-asset-plan.md](theme-hero-asset-plan.md)「每主题一英雄」推进。

| 文件 | 大小 | 判定 | 建议 |
|---|---|---|---|
| `assets/audio/music/cave_theme.ogg`、`field_of_dreams.mp3` | 6.29 MB | 备用音乐（CREDITS 已注明未接线） | 保留；可选移入 `_standby/music/`（移动前确认没有按目录扫描音乐的代码） |
| `assets/anim/*.tres` ×8 | 0.01 MB | 离线转换链源文件 | **保留**，勿按未引用清除 |
| `assets/fonts/OFL-*.txt`、`assets/audio/music/CREDITS.txt` | — | 授权文本 | **保留**（发布包也应携带） |
| `assets/tower/module_icons.png` | <0.01 MB | 无引用，旧版塔模块图标（现用 11 个独立图标/贴图） | **待确认后归档**（非可重建，先不删） |
| `assets/barracks/barracks_banner.png` | <0.01 MB | 无引用，重复于 `assets/fx/barracks_banner.png`（manifest 指向后者） | **待确认后归档** |

**可移出发布包（不删仓库）的候选**：§2 中完全可重建的 `assets/fx/skills/`、`assets/ui/` 套件与 `ui/talent/`、`assets/forest/`、`assets/anim_iso/`，以及整个 `assets/_source`、`assets/_standby`、`design/`、`_archive/`。**必须先确认导出预设会排除 `_source/_standby/_archive` 与 `design`**（目前仅靠 `.gdignore` 阻止导入，不等于导出排除；Godot 导出默认会带上 `assets/` 下非忽略文件）。

## 6. 授权缺口（按发布风险排序）

| 缺口 | 涉及素材 | 现状 | 关闭方式 |
|---|---|---|---|
| 1 | 8 kind 森林敌人 40 张精灵表 + `enemy_*` 占位、`body_*`/`weapon_*` 骨架分件 | 运行中，授权表**未登记** | 在 `art-asset-register.md` 补行：来源/工具/凭据 |
| 2 | `assets/terrain/*`、`assets/crystal/*`、`assets/tower/*`、`assets/barracks/*`、`assets/mob/*`、`assets/fx/` 顶层核心/元素/兵营/剑气特效 | 运行中，授权表**未登记**（仅验收记录提到交付包） | 逐包补登记（来源工具/委托声明/凭据） |
| ~~3~~ | ~~14 个音效 wav~~ | **已关闭**（2026-12-24）：14/14 SHA-256 逐字节匹配 `_standby/sfx/rpg_sound_pack`（CC0），已补登记于 `art-asset-register.md` | 映射与技术体检见 `design/ludo-toolbox-audit.md` |
| 4 | 英雄三包（walk / SE 四动作 / 全 8 向 32 表） | 已登记，**凭据待补** | 把委托/生成声明截图存 `design/reference/asset_licenses/` |
| 5 | 森林狼 `wolf_idle/walk` | Pixellab 付费输出，**条款原文待存** | 存条款截图，补记录 ID |
| 6 | 高张力插画（`assets/ui/*.jpg`、cutout） | ChatGPT Images 生成，**商用条款待逐条核对** | 核对条款并留存记录；确认前不进商用发布包 |
| 7 | `assets/terrain`（Doubao `seedream_5.0_flash` + `build/obj3.py`） | 来源已记于 README，未进授权表 | 补行并附提示词/生成记录 |
| 8 | 字体 | Noto OFL 已随附文本；README 首选的 Fusion Pixel / Ark Pixel **未入库**（当前静默降级 Noto） | 要么入库并附 OFL，要么 README 改为「目前仅 Noto」 |

## 7. 移除发布包的判定流程（按此执行）

1. **引用**：`python tools/audit_project.py --json tools/audit_report.json` 中不在 `unused_assets`，且不在 §1.1 动态路径的「运行时未命名」范围内（按代码实际读取情况人工核对一次）。
2. **可重建**：在 §2 表中，且有对应生成器 + 输入数据；重跑后与仓内产物逐字节/diff 一致（或差异可解释）。
3. **登记**：来源/授权在 `art-asset-register.md` 中为已登记或明确标记为内部参考。
4. **记录**：移动/删除先写 `_archive/<日期>/MANIFEST.md`，再改 `.gitignore`/导出预设。
5. 任一条件不满足 → **留在 A 类**，只登记不移动。

> 未执行项：本次未改任何素材、未重跑生成器、未配置导出预设；仅产出清单与下方文档校对。导出预设排除 `_source/_standby/_archive/design` 属待办。
