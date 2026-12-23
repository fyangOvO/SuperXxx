# 归档清单 · cleanup-2026-12-23

本目录位于 `res://` 扫描范围外（含 `.gdignore`），Godot 不会导入。**所有文件均为可逆移动，不是删除**；
如需恢复，按「原路径」列把文件移回即可。

## 处理原因汇总

| 类别 | 数量 | 原因 | 是否被代码/数据引用 |
|---|---|---|---|
| 孤儿 `*.import` | 47 | 对应的 `.png` 早已删除或改名，属 Godot 导入缓存残留 | 否 |
| `assets/fx/check4x/` | 16 张 PNG | 特效 4× 放大检查图，仅用于人工审稿 | 否（代码/数据/设计文档全无引用） |
| `assets/fx/sword_wave.miora` | 1 | 特效制作过程文件，非运行时资源 | 否 |

> 注：原根目录的 `.tmp_hero_overview.png.import` 归档后文件名首点被去掉，记为 `tmp_hero_overview.png.import`。

## 逐项原路径

### A. 根目录残留（4）

- `./.tmp_hero_overview.png.import` → `tmp_hero_overview.png.import`
- `./processed_image_1439661065-ProcessImageAsync-0225174529b474e6b22d2c07251df937t_1.png.import`
- `./processed_image_1439661065-ProcessImageAsync-7ba36dc65e8487ec5b6de382bcb6ab0dt_1.png.import`
- `./shot.png.import`

### B. assets/（2）

- `./assets/fx/skills/element_attack_风.png.import`（简体 `风` 的残留；实际使用的是繁体 `風`）
- `./assets/fx/sword_wave.miora`

### C. design/（41）

- `./design/forest/shots/_crop_09_overview_1920x1080.png.import`
- `./design/forest/shots/_crop_11_controls_1280x720.png.import`
- `./design/reference/hero_se_actions/_walk_SE_f0.png.import`
- `./design/reference/hero_se_actions/_zoom_attack_1_3_4_5.png.import`
- `./design/reference/hero_se_actions/_zoom_dead_1_4.png.import`
- `./design/reference/hero_se_actions/_zoom_hurt.png.import`
- `./design/reference/hero_se_actions/_zoom_idle_0_3.png.import`
- `./design/ui-export/` 下 29 个 `*.png.import`（btn_zoom / dlg_button_zoom / fontbold_* / fontsans_* / fontserif_* / fontsim_* / fonttest_* / title24_* / zoom_*，原图已不存在）

### D. assets/fx/check4x/（整目录，16 文件）

`big_explosion_4x.png`、`critical_hit_4x.png`、`explosion_4x.png`、`gem_burst_4x.png`、
`hit_4x.png`、`muzzle_flash_4x.png`、`shatter_4x.png`、`slash_4x.png` 及各自 `.import`。
