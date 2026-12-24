# Ludo Toolbox 素材体检报告

日期：2026-12-24 ｜ 工具：`@ludoai/cli@0.5.0` 的免费离线 `ludo toolbox`（无需账号、无需订阅、不消耗额度）

> **只读声明**：本轮未修改、移动、删除任何素材，未重跑任何生成器，未写入 `ludo-output/`；仅调用只读分析命令（`image info`、`audio info`、`sprite loop`、`sprite metrics`）与本地 SHA-256 比对。
> 结论用于关闭授权缺口与定位质量风险；所有修复动作均需人工确认后再执行。

## 1. 授权缺口 3 已关闭：14 个运行时音效全部来自 CC0 音效包

`assets/audio/*.wav` 的 14 个文件与 `assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/`（CC0，Artistic Dude，见 `assets/_standby/MANIFEST.txt`）**14/14 SHA-256 逐字节完全一致**，且与 MANIFEST 里的「建議對應」表一一吻合。可据此把 `assets-inventory.md` §6 缺口 3 与授权表补登记为 **CC0 1.0（免署名）**。

| 运行时文件 | CC0 包内原文件 |
|---|---|
| `build.wav` | `inventory/wood-small.wav` |
| `crystal_break.wav` | `NPC/giant/giant1.wav` |
| `crystal_hit.wav` | `inventory/metal-ringing.wav` |
| `defeat.wav` | `NPC/giant/giant3.wav` |
| `enemy_die.wav` | `NPC/gutteral beast/mnstr1.wav` |
| `hero_down.wav` | `NPC/ogre/ogre1.wav` |
| `hero_shoot.wav` | `battle/swing2.wav` |
| `hit.wav` | `inventory/metal-small1.wav` |
| `repair_done.wav` | `battle/magic1.wav` |
| `tower_down.wav` | `inventory/cloth-heavy.wav` |
| `tower_shoot.wav` | `battle/swing.wav` |
| `ui_click.wav` | `interface/interface1.wav` |
| `victory.wav` | `inventory/coin2.wav` |
| `wave_start.wav` | `battle/spell.wav` |

## 2. 音效技术体检（`ludo toolbox audio info "assets/audio/*.wav"`）

- 14/14 读取成功；全为 24-bit PCM 立体声，44.1 kHz（8 个）/ 48 kHz（6 个）；`clipped_samples=0`、`loop_clicks=false`，整体质量良好。
- 响度范围 **-9.51 ~ -18.61 LUFS**：最响 `crystal_hit.wav`（-9.51），最轻 `hit.wav`（-18.61），相差约 9 dB，密集战斗中可能听感不均。
- 真峰值超 0 dBFS 的 4 个：`crystal_hit.wav` +0.85、`victory.wav` +0.81、`build.wav` +0.49、`hit.wav` +0.12（播放器/重采样时可能削波，如需收敛需另做增益处理）。
- 首尾静音偏长（`-50 dB` 阈值，可能是刻意留白，暂不裁）：`hit.wav` 尾 0.391s、`wave_start.wav` 尾 0.460s、`defeat.wav` 尾 0.183s、`repair_done.wav` 尾 0.229s、`victory.wav` 尾 0.128s。若确认非节奏需要，可用 `ludo toolbox audio trim <file> --out <dir>` 先在独立目录试裁对比。

## 3. 敌人精灵表规格与循环质量

`ludo toolbox image info` 扫描 `assets/sprites/` 下 43 张敌人表（`*_idle/_walk/_move/_attack/_death/_hurt`），**43/43 成功识别网格**，总计 23.12 MB，全部为水平单行条带，与 `scripts/enemy.gd:266` 的 `hframes = width / height` 加载方式一致：

| 网格 × 帧尺寸 | 张数 | 对应 |
|---|---|---|
| 8 帧 × 4096×512（单帧 512²） | 23 | 8 种森林敌人的多数动作 |
| 8 帧 × 6144×768（单帧 768²） | 7 | bison 全动作等 |
| 8 帧 × 12288×1536（单帧 1536²） | 5 | boss 全动作 |
| 5 帧 × 3840×768（单帧 768²） | 4 | boar/wolf 的 idle/attack |
| 4 帧 × 3072×768（单帧 768²） | 4 | boar/wolf 的 hurt/death |

`ludo toolbox sprite loop` 对 16 张循环动作（idle/walk/move）评分（`quality` 0~1，0.85+ 干净、<0.7 接缝可见）：

| 文件 | quality | seam verdict | 备注 |
|---|---|---|---|
| `wolf_walk.png` | **0.65** | jump（ratio 2.06） | 低于 0.7 阈值，循环跳帧最明显 |
| `wolf_idle.png` | 0.81 | jump（ratio 2.49） | 接缝跳变较大 |
| `flower_idle.png` | 0.88 | jump（ratio 1.51） | 轻度 |
| `boss_idle.png` | 0.92 | jump（ratio 1.58） | 轻度 |
| `bison_idle.png` | 0.94 | smooth | 最佳；第 4 帧有 hold |

其余 11 张均 `smooth`（0.76~0.92）。**注**：`wolf_*` 为 Pixellab 付费生成、`boss_idle`/`flower_idle` 为交付素材，离线工具只做测量，不建议自动裁帧改写已验收画面。

`ludo toolbox sprite metrics` 抽样（wolf_idle / bison_idle / boss_idle）：三张均判定 `character=true`、100% 帧站在同一地线、pivot 为脚底（wolf `(439,665)`、bison `(325,661)`，脚底距画框底边约 103~107 px），`drift` 判定 `in place`。若后续要统一地面线，可先跑 `ludo toolbox sprite compare <同一角色的各表>` 求共享 PPU。

## 4. 关于 toolbox 的 Godot 导出能力

`ludo toolbox sprite export --engine godot` / `sprite pack --engine godot` 会生成 `SpriteFrames` 与 `.tscn`，但本项目 `enemy.gd` / `hero.gd` 是按目录动态加载整张水平条带 PNG、以 `width/height` 推算 `hframes` 并手动驱动 `sprite.frame`，**不需要也不应额外生成 SpriteFrames 文件**。因此本轮没有执行任何 Godot 导出写盘。

## 5. 可选后续（均未执行）

1. 若想改善 `wolf_walk.png` 循环：先用 `ludo toolbox sprite gif assets/sprites/wolf_walk.png --out <临时目录>` 看首尾帧差异，再决定是否用 `ludo toolbox sprite frames --drop 1` 试裁一版对比（不覆盖原图）。
2. 若想统一音效响度/去静音：先 `ludo toolbox audio trim "assets/audio/*.wav" --out <临时目录>` 试裁，对比后再决定是否替换。
3. 若需要全目录素材清单：`ludo toolbox asset manifest <单个运行时子目录>`（对全量 `assets/` 含 `_source`/`_standby` 扫描超过 2 分钟，建议按子目录跑）。

> 授权缺口 1、2、4、5、6、7、8 仍按 `assets-inventory.md` §6 保持不变。
