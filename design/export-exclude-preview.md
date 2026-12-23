# 导出预设排除清单（审阅用，未删除任何文件）

> 日期：2026-12-23 · 分支：`cleanup/2026-12` · 只读盘点  
> **本清单已确认采用 A–G 全范围，规则已写入根目录 `export_presets.cfg`；仓库文件一个都未删除。** `assets/_source`、`assets/_standby`、`tools`、`design` 按工作区基准保留。  
> 运行时核查：`scripts/`、`data/`、`scenes/`、`project.godot` 中对 A–F 各目录的 `res://` 引用均为 **0**（仅注释提及设计文档）。



## 汇总

| 组 | 路径 | 文件数 | 体积 | 类别 | 内容 |
|---|---|---:|---:|---|---|
| A | `assets/_source` | 965 | 19.36 MB | 主排除 | 来源母版／未加工素材（945 png + 5 txt + 4 zip + 4 url + tmx/tsx） |
| B | `assets/_standby` | 121 | 39.00 MB | 主排除 | 备用素材（96 wav + 4 ttf + 1 zip + txt／无扩展名） |
| C | `_archive` | 66 | 0.22 MB | 主排除 | 历史归档（55 孤儿 .import + 8 png + 1 miora + 1 md） |
| D | `design` | 2639 | 129.86 MB | 主排除 | 设计与规划文档、验收附图、提示词、导入缓存（97 md + 1238 png + 1250 import + 24 json + 12 miora + 10 jpg 等） |
| E | `tools` | 623 | 3.55 MB | 可选追加 | 离线工具链（281 js + 100 uid + 98 gd + 54 tscn + 52 py + 17 mjs 等），按基准保留，仅发布包可排除 |
| F | `pixel_chars` | 67 | 1.09 MB | 可选追加 | 角色像素原型（30 png + 33 import + 3 jpg + 1 md），非运行时资源 |
| G | 根目录杂项（6 `.miora` + `capture_rig.*` + 个人文件） | 10 | 23.6 KB | 可选追加 | 见下方逐条 |
| **主排除合计** | A+B+C+D | **3791** | **188.44 MB** | | 对应待办「排除 `_source/_standby/_archive/design`」 |

> 说明：Godot 导出本身不会打包 `.import` 导入缓存，此处仍按目录整体列示，方便核对。


## A. `assets/_source` — 965 files / 19.36 MB（主排除）

```text
assets/_source/.gdignore
assets/_source/_contact-battle.png
assets/_source/_contact-terrain.png
assets/_source/_contact-units.png
assets/_source/_zoom-tinybattle.png
assets/_source/kenney-td-topdown.zip
assets/_source/kenney-tinybattle.zip
assets/_source/kenney-tinydungeon.zip
assets/_source/rpg_sound_pack.zip
assets/_source/kenney-td-topdown/License.txt
assets/_source/kenney-td-topdown/Preview.png
assets/_source/kenney-td-topdown/Preview_KenneyNL.png
assets/_source/kenney-td-topdown/Sample.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile001.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile002.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile003.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile004.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile005.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile006.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile007.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile008.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile009.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile010.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile011.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile012.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile013.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile014.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile015.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile016.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile017.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile018.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile019.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile020.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile021.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile022.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile023.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile024.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile025.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile026.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile027.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile028.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile029.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile030.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile031.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile032.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile033.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile034.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile035.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile036.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile037.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile038.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile039.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile040.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile041.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile042.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile043.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile044.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile045.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile046.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile047.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile048.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile049.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile050.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile051.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile052.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile053.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile054.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile055.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile056.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile057.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile058.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile059.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile060.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile061.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile062.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile063.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile064.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile065.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile066.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile067.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile068.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile069.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile070.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile071.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile072.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile073.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile074.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile075.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile076.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile077.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile078.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile079.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile080.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile081.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile082.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile083.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile084.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile085.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile086.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile087.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile088.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile089.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile090.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile091.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile092.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile093.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile094.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile095.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile096.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile097.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile098.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile099.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile100.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile101.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile102.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile103.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile104.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile105.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile106.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile107.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile108.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile109.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile110.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile111.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile112.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile113.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile114.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile115.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile116.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile117.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile118.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile119.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile120.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile121.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile122.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile123.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile124.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile125.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile126.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile127.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile128.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile129.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile130.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile131.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile132.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile133.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile134.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile135.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile136.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile137.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile138.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile139.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile140.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile141.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile142.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile143.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile144.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile145.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile146.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile147.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile148.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile149.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile150.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile151.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile152.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile153.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile154.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile155.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile156.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile157.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile158.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile159.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile160.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile161.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile162.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile163.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile164.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile165.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile166.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile167.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile168.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile169.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile170.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile171.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile172.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile173.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile174.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile175.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile176.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile177.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile178.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile179.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile180.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile181.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile182.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile183.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile184.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile185.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile186.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile187.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile188.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile189.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile190.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile191.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile192.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile193.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile194.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile195.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile196.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile197.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile198.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile199.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile200.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile201.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile202.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile203.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile204.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile205.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile206.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile207.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile208.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile209.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile210.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile211.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile212.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile213.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile214.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile215.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile216.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile217.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile218.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile219.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile220.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile221.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile222.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile223.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile224.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile225.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile226.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile227.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile228.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile229.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile230.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile231.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile232.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile233.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile234.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile235.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile236.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile237.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile238.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile239.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile240.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile241.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile242.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile243.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile244.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile245.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile246.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile247.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile248.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile249.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile250.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile251.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile252.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile253.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile254.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile255.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile256.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile257.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile258.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile259.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile260.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile261.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile262.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile263.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile264.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile265.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile266.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile267.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile268.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile269.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile270.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile271.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile272.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile273.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile274.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile275.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile276.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile277.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile278.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile279.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile280.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile281.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile282.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile283.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile284.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile285.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile286.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile287.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile288.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile289.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile290.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile291.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile292.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile293.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile294.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile295.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile296.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile297.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile298.png
assets/_source/kenney-td-topdown/PNG/Default size/towerDefense_tile299.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile001.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile002.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile003.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile004.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile005.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile006.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile007.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile008.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile009.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile010.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile011.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile012.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile013.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile014.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile015.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile016.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile017.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile018.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile019.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile020.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile021.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile022.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile023.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile024.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile025.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile026.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile027.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile028.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile029.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile030.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile031.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile032.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile033.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile034.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile035.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile036.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile037.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile038.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile039.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile040.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile041.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile042.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile043.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile044.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile045.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile046.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile047.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile048.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile049.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile050.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile051.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile052.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile053.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile054.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile055.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile056.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile057.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile058.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile059.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile060.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile061.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile062.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile063.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile064.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile065.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile066.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile067.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile068.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile069.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile070.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile071.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile072.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile073.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile074.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile075.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile076.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile077.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile078.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile079.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile080.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile081.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile082.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile083.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile084.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile085.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile086.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile087.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile088.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile089.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile090.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile091.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile092.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile093.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile094.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile095.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile096.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile097.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile098.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile099.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile100.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile101.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile102.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile103.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile104.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile105.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile106.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile107.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile108.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile109.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile110.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile111.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile112.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile113.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile114.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile115.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile116.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile117.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile118.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile119.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile120.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile121.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile122.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile123.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile124.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile125.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile126.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile127.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile128.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile129.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile130.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile131.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile132.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile133.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile134.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile135.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile136.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile137.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile138.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile139.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile140.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile141.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile142.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile143.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile144.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile145.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile146.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile147.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile148.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile149.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile150.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile151.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile152.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile153.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile154.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile155.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile156.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile157.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile158.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile159.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile160.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile161.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile162.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile163.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile164.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile165.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile166.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile167.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile168.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile169.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile170.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile171.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile172.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile173.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile174.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile175.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile176.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile177.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile178.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile179.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile180.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile181.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile182.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile183.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile184.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile185.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile186.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile187.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile188.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile189.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile190.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile191.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile192.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile193.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile194.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile195.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile196.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile197.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile198.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile199.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile200.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile201.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile202.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile203.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile204.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile205.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile206.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile207.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile208.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile209.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile210.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile211.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile212.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile213.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile214.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile215.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile216.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile217.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile218.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile219.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile220.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile221.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile222.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile223.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile224.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile225.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile226.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile227.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile228.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile229.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile230.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile231.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile232.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile233.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile234.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile235.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile236.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile237.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile238.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile239.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile240.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile241.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile242.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile243.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile244.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile245.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile246.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile247.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile248.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile249.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile250.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile251.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile252.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile253.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile254.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile255.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile256.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile257.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile258.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile259.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile260.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile261.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile262.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile263.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile264.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile265.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile266.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile267.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile268.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile269.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile270.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile271.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile272.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile273.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile274.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile275.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile276.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile277.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile278.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile279.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile280.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile281.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile282.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile283.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile284.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile285.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile286.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile287.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile288.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile289.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile290.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile291.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile292.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile293.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile294.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile295.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile296.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile297.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile298.png
assets/_source/kenney-td-topdown/PNG/Retina/towerDefense_tile299.png
assets/_source/kenney-td-topdown/Tilesheet/towerDefense_tilesheet.png
assets/_source/kenney-td-topdown/Tilesheet/towerDefense_tilesheet@2.png
assets/_source/kenney-td-topdown/Vector/towerDefense_vector.svg
assets/_source/kenney-td-topdown/Vector/towerDefense_vector.swf
assets/_source/kenney-tinybattle/License.txt
assets/_source/kenney-tinybattle/Preview.png
assets/_source/kenney-tinybattle/Sample.png
assets/_source/kenney-tinybattle/Tilesheet.txt
assets/_source/kenney-tinybattle/Visit Kenney.url
assets/_source/kenney-tinybattle/Visit Patreon.url
assets/_source/kenney-tinybattle/Tiled/sampleMap.tmx
assets/_source/kenney-tinybattle/Tiled/sampleSheet.tsx
assets/_source/kenney-tinybattle/Tilemap/tilemap.png
assets/_source/kenney-tinybattle/Tilemap/tilemap_packed.png
assets/_source/kenney-tinybattle/Tiles/tile_0000.png
assets/_source/kenney-tinybattle/Tiles/tile_0001.png
assets/_source/kenney-tinybattle/Tiles/tile_0002.png
assets/_source/kenney-tinybattle/Tiles/tile_0003.png
assets/_source/kenney-tinybattle/Tiles/tile_0004.png
assets/_source/kenney-tinybattle/Tiles/tile_0005.png
assets/_source/kenney-tinybattle/Tiles/tile_0006.png
assets/_source/kenney-tinybattle/Tiles/tile_0007.png
assets/_source/kenney-tinybattle/Tiles/tile_0008.png
assets/_source/kenney-tinybattle/Tiles/tile_0009.png
assets/_source/kenney-tinybattle/Tiles/tile_0010.png
assets/_source/kenney-tinybattle/Tiles/tile_0011.png
assets/_source/kenney-tinybattle/Tiles/tile_0012.png
assets/_source/kenney-tinybattle/Tiles/tile_0013.png
assets/_source/kenney-tinybattle/Tiles/tile_0014.png
assets/_source/kenney-tinybattle/Tiles/tile_0015.png
assets/_source/kenney-tinybattle/Tiles/tile_0016.png
assets/_source/kenney-tinybattle/Tiles/tile_0017.png
assets/_source/kenney-tinybattle/Tiles/tile_0018.png
assets/_source/kenney-tinybattle/Tiles/tile_0019.png
assets/_source/kenney-tinybattle/Tiles/tile_0020.png
assets/_source/kenney-tinybattle/Tiles/tile_0021.png
assets/_source/kenney-tinybattle/Tiles/tile_0022.png
assets/_source/kenney-tinybattle/Tiles/tile_0023.png
assets/_source/kenney-tinybattle/Tiles/tile_0024.png
assets/_source/kenney-tinybattle/Tiles/tile_0025.png
assets/_source/kenney-tinybattle/Tiles/tile_0026.png
assets/_source/kenney-tinybattle/Tiles/tile_0027.png
assets/_source/kenney-tinybattle/Tiles/tile_0028.png
assets/_source/kenney-tinybattle/Tiles/tile_0029.png
assets/_source/kenney-tinybattle/Tiles/tile_0030.png
assets/_source/kenney-tinybattle/Tiles/tile_0031.png
assets/_source/kenney-tinybattle/Tiles/tile_0032.png
assets/_source/kenney-tinybattle/Tiles/tile_0033.png
assets/_source/kenney-tinybattle/Tiles/tile_0034.png
assets/_source/kenney-tinybattle/Tiles/tile_0035.png
assets/_source/kenney-tinybattle/Tiles/tile_0036.png
assets/_source/kenney-tinybattle/Tiles/tile_0037.png
assets/_source/kenney-tinybattle/Tiles/tile_0038.png
assets/_source/kenney-tinybattle/Tiles/tile_0039.png
assets/_source/kenney-tinybattle/Tiles/tile_0040.png
assets/_source/kenney-tinybattle/Tiles/tile_0041.png
assets/_source/kenney-tinybattle/Tiles/tile_0042.png
assets/_source/kenney-tinybattle/Tiles/tile_0043.png
assets/_source/kenney-tinybattle/Tiles/tile_0044.png
assets/_source/kenney-tinybattle/Tiles/tile_0045.png
assets/_source/kenney-tinybattle/Tiles/tile_0046.png
assets/_source/kenney-tinybattle/Tiles/tile_0047.png
assets/_source/kenney-tinybattle/Tiles/tile_0048.png
assets/_source/kenney-tinybattle/Tiles/tile_0049.png
assets/_source/kenney-tinybattle/Tiles/tile_0050.png
assets/_source/kenney-tinybattle/Tiles/tile_0051.png
assets/_source/kenney-tinybattle/Tiles/tile_0052.png
assets/_source/kenney-tinybattle/Tiles/tile_0053.png
assets/_source/kenney-tinybattle/Tiles/tile_0054.png
assets/_source/kenney-tinybattle/Tiles/tile_0055.png
assets/_source/kenney-tinybattle/Tiles/tile_0056.png
assets/_source/kenney-tinybattle/Tiles/tile_0057.png
assets/_source/kenney-tinybattle/Tiles/tile_0058.png
assets/_source/kenney-tinybattle/Tiles/tile_0059.png
assets/_source/kenney-tinybattle/Tiles/tile_0060.png
assets/_source/kenney-tinybattle/Tiles/tile_0061.png
assets/_source/kenney-tinybattle/Tiles/tile_0062.png
assets/_source/kenney-tinybattle/Tiles/tile_0063.png
assets/_source/kenney-tinybattle/Tiles/tile_0064.png
assets/_source/kenney-tinybattle/Tiles/tile_0065.png
assets/_source/kenney-tinybattle/Tiles/tile_0066.png
assets/_source/kenney-tinybattle/Tiles/tile_0067.png
assets/_source/kenney-tinybattle/Tiles/tile_0068.png
assets/_source/kenney-tinybattle/Tiles/tile_0069.png
assets/_source/kenney-tinybattle/Tiles/tile_0070.png
assets/_source/kenney-tinybattle/Tiles/tile_0071.png
assets/_source/kenney-tinybattle/Tiles/tile_0072.png
assets/_source/kenney-tinybattle/Tiles/tile_0073.png
assets/_source/kenney-tinybattle/Tiles/tile_0074.png
assets/_source/kenney-tinybattle/Tiles/tile_0075.png
assets/_source/kenney-tinybattle/Tiles/tile_0076.png
assets/_source/kenney-tinybattle/Tiles/tile_0077.png
assets/_source/kenney-tinybattle/Tiles/tile_0078.png
assets/_source/kenney-tinybattle/Tiles/tile_0079.png
assets/_source/kenney-tinybattle/Tiles/tile_0080.png
assets/_source/kenney-tinybattle/Tiles/tile_0081.png
assets/_source/kenney-tinybattle/Tiles/tile_0082.png
assets/_source/kenney-tinybattle/Tiles/tile_0083.png
assets/_source/kenney-tinybattle/Tiles/tile_0084.png
assets/_source/kenney-tinybattle/Tiles/tile_0085.png
assets/_source/kenney-tinybattle/Tiles/tile_0086.png
assets/_source/kenney-tinybattle/Tiles/tile_0087.png
assets/_source/kenney-tinybattle/Tiles/tile_0088.png
assets/_source/kenney-tinybattle/Tiles/tile_0089.png
assets/_source/kenney-tinybattle/Tiles/tile_0090.png
assets/_source/kenney-tinybattle/Tiles/tile_0091.png
assets/_source/kenney-tinybattle/Tiles/tile_0092.png
assets/_source/kenney-tinybattle/Tiles/tile_0093.png
assets/_source/kenney-tinybattle/Tiles/tile_0094.png
assets/_source/kenney-tinybattle/Tiles/tile_0095.png
assets/_source/kenney-tinybattle/Tiles/tile_0096.png
assets/_source/kenney-tinybattle/Tiles/tile_0097.png
assets/_source/kenney-tinybattle/Tiles/tile_0098.png
assets/_source/kenney-tinybattle/Tiles/tile_0099.png
assets/_source/kenney-tinybattle/Tiles/tile_0100.png
assets/_source/kenney-tinybattle/Tiles/tile_0101.png
assets/_source/kenney-tinybattle/Tiles/tile_0102.png
assets/_source/kenney-tinybattle/Tiles/tile_0103.png
assets/_source/kenney-tinybattle/Tiles/tile_0104.png
assets/_source/kenney-tinybattle/Tiles/tile_0105.png
assets/_source/kenney-tinybattle/Tiles/tile_0106.png
assets/_source/kenney-tinybattle/Tiles/tile_0107.png
assets/_source/kenney-tinybattle/Tiles/tile_0108.png
assets/_source/kenney-tinybattle/Tiles/tile_0109.png
assets/_source/kenney-tinybattle/Tiles/tile_0110.png
assets/_source/kenney-tinybattle/Tiles/tile_0111.png
assets/_source/kenney-tinybattle/Tiles/tile_0112.png
assets/_source/kenney-tinybattle/Tiles/tile_0113.png
assets/_source/kenney-tinybattle/Tiles/tile_0114.png
assets/_source/kenney-tinybattle/Tiles/tile_0115.png
assets/_source/kenney-tinybattle/Tiles/tile_0116.png
assets/_source/kenney-tinybattle/Tiles/tile_0117.png
assets/_source/kenney-tinybattle/Tiles/tile_0118.png
assets/_source/kenney-tinybattle/Tiles/tile_0119.png
assets/_source/kenney-tinybattle/Tiles/tile_0120.png
assets/_source/kenney-tinybattle/Tiles/tile_0121.png
assets/_source/kenney-tinybattle/Tiles/tile_0122.png
assets/_source/kenney-tinybattle/Tiles/tile_0123.png
assets/_source/kenney-tinybattle/Tiles/tile_0124.png
assets/_source/kenney-tinybattle/Tiles/tile_0125.png
assets/_source/kenney-tinybattle/Tiles/tile_0126.png
assets/_source/kenney-tinybattle/Tiles/tile_0127.png
assets/_source/kenney-tinybattle/Tiles/tile_0128.png
assets/_source/kenney-tinybattle/Tiles/tile_0129.png
assets/_source/kenney-tinybattle/Tiles/tile_0130.png
assets/_source/kenney-tinybattle/Tiles/tile_0131.png
assets/_source/kenney-tinybattle/Tiles/tile_0132.png
assets/_source/kenney-tinybattle/Tiles/tile_0133.png
assets/_source/kenney-tinybattle/Tiles/tile_0134.png
assets/_source/kenney-tinybattle/Tiles/tile_0135.png
assets/_source/kenney-tinybattle/Tiles/tile_0136.png
assets/_source/kenney-tinybattle/Tiles/tile_0137.png
assets/_source/kenney-tinybattle/Tiles/tile_0138.png
assets/_source/kenney-tinybattle/Tiles/tile_0139.png
assets/_source/kenney-tinybattle/Tiles/tile_0140.png
assets/_source/kenney-tinybattle/Tiles/tile_0141.png
assets/_source/kenney-tinybattle/Tiles/tile_0142.png
assets/_source/kenney-tinybattle/Tiles/tile_0143.png
assets/_source/kenney-tinybattle/Tiles/tile_0144.png
assets/_source/kenney-tinybattle/Tiles/tile_0145.png
assets/_source/kenney-tinybattle/Tiles/tile_0146.png
assets/_source/kenney-tinybattle/Tiles/tile_0147.png
assets/_source/kenney-tinybattle/Tiles/tile_0148.png
assets/_source/kenney-tinybattle/Tiles/tile_0149.png
assets/_source/kenney-tinybattle/Tiles/tile_0150.png
assets/_source/kenney-tinybattle/Tiles/tile_0151.png
assets/_source/kenney-tinybattle/Tiles/tile_0152.png
assets/_source/kenney-tinybattle/Tiles/tile_0153.png
assets/_source/kenney-tinybattle/Tiles/tile_0154.png
assets/_source/kenney-tinybattle/Tiles/tile_0155.png
assets/_source/kenney-tinybattle/Tiles/tile_0156.png
assets/_source/kenney-tinybattle/Tiles/tile_0157.png
assets/_source/kenney-tinybattle/Tiles/tile_0158.png
assets/_source/kenney-tinybattle/Tiles/tile_0159.png
assets/_source/kenney-tinybattle/Tiles/tile_0160.png
assets/_source/kenney-tinybattle/Tiles/tile_0161.png
assets/_source/kenney-tinybattle/Tiles/tile_0162.png
assets/_source/kenney-tinybattle/Tiles/tile_0163.png
assets/_source/kenney-tinybattle/Tiles/tile_0164.png
assets/_source/kenney-tinybattle/Tiles/tile_0165.png
assets/_source/kenney-tinybattle/Tiles/tile_0166.png
assets/_source/kenney-tinybattle/Tiles/tile_0167.png
assets/_source/kenney-tinybattle/Tiles/tile_0168.png
assets/_source/kenney-tinybattle/Tiles/tile_0169.png
assets/_source/kenney-tinybattle/Tiles/tile_0170.png
assets/_source/kenney-tinybattle/Tiles/tile_0171.png
assets/_source/kenney-tinybattle/Tiles/tile_0172.png
assets/_source/kenney-tinybattle/Tiles/tile_0173.png
assets/_source/kenney-tinybattle/Tiles/tile_0174.png
assets/_source/kenney-tinybattle/Tiles/tile_0175.png
assets/_source/kenney-tinybattle/Tiles/tile_0176.png
assets/_source/kenney-tinybattle/Tiles/tile_0177.png
assets/_source/kenney-tinybattle/Tiles/tile_0178.png
assets/_source/kenney-tinybattle/Tiles/tile_0179.png
assets/_source/kenney-tinybattle/Tiles/tile_0180.png
assets/_source/kenney-tinybattle/Tiles/tile_0181.png
assets/_source/kenney-tinybattle/Tiles/tile_0182.png
assets/_source/kenney-tinybattle/Tiles/tile_0183.png
assets/_source/kenney-tinybattle/Tiles/tile_0184.png
assets/_source/kenney-tinybattle/Tiles/tile_0185.png
assets/_source/kenney-tinybattle/Tiles/tile_0186.png
assets/_source/kenney-tinybattle/Tiles/tile_0187.png
assets/_source/kenney-tinybattle/Tiles/tile_0188.png
assets/_source/kenney-tinybattle/Tiles/tile_0189.png
assets/_source/kenney-tinybattle/Tiles/tile_0190.png
assets/_source/kenney-tinybattle/Tiles/tile_0191.png
assets/_source/kenney-tinybattle/Tiles/tile_0192.png
assets/_source/kenney-tinybattle/Tiles/tile_0193.png
assets/_source/kenney-tinybattle/Tiles/tile_0194.png
assets/_source/kenney-tinybattle/Tiles/tile_0195.png
assets/_source/kenney-tinybattle/Tiles/tile_0196.png
assets/_source/kenney-tinybattle/Tiles/tile_0197.png
assets/_source/kenney-tinydungeon/License.txt
assets/_source/kenney-tinydungeon/Preview.png
assets/_source/kenney-tinydungeon/Sample.png
assets/_source/kenney-tinydungeon/Tilesheet.txt
assets/_source/kenney-tinydungeon/Visit Kenney.url
assets/_source/kenney-tinydungeon/Visit Patreon.url
assets/_source/kenney-tinydungeon/Tiled/sampleMap.tmx
assets/_source/kenney-tinydungeon/Tiled/sampleSheet.tsx
assets/_source/kenney-tinydungeon/Tilemap/tilemap.png
assets/_source/kenney-tinydungeon/Tilemap/tilemap_packed.png
assets/_source/kenney-tinydungeon/Tiles/tile_0000.png
assets/_source/kenney-tinydungeon/Tiles/tile_0001.png
assets/_source/kenney-tinydungeon/Tiles/tile_0002.png
assets/_source/kenney-tinydungeon/Tiles/tile_0003.png
assets/_source/kenney-tinydungeon/Tiles/tile_0004.png
assets/_source/kenney-tinydungeon/Tiles/tile_0005.png
assets/_source/kenney-tinydungeon/Tiles/tile_0006.png
assets/_source/kenney-tinydungeon/Tiles/tile_0007.png
assets/_source/kenney-tinydungeon/Tiles/tile_0008.png
assets/_source/kenney-tinydungeon/Tiles/tile_0009.png
assets/_source/kenney-tinydungeon/Tiles/tile_0010.png
assets/_source/kenney-tinydungeon/Tiles/tile_0011.png
assets/_source/kenney-tinydungeon/Tiles/tile_0012.png
assets/_source/kenney-tinydungeon/Tiles/tile_0013.png
assets/_source/kenney-tinydungeon/Tiles/tile_0014.png
assets/_source/kenney-tinydungeon/Tiles/tile_0015.png
assets/_source/kenney-tinydungeon/Tiles/tile_0016.png
assets/_source/kenney-tinydungeon/Tiles/tile_0017.png
assets/_source/kenney-tinydungeon/Tiles/tile_0018.png
assets/_source/kenney-tinydungeon/Tiles/tile_0019.png
assets/_source/kenney-tinydungeon/Tiles/tile_0020.png
assets/_source/kenney-tinydungeon/Tiles/tile_0021.png
assets/_source/kenney-tinydungeon/Tiles/tile_0022.png
assets/_source/kenney-tinydungeon/Tiles/tile_0023.png
assets/_source/kenney-tinydungeon/Tiles/tile_0024.png
assets/_source/kenney-tinydungeon/Tiles/tile_0025.png
assets/_source/kenney-tinydungeon/Tiles/tile_0026.png
assets/_source/kenney-tinydungeon/Tiles/tile_0027.png
assets/_source/kenney-tinydungeon/Tiles/tile_0028.png
assets/_source/kenney-tinydungeon/Tiles/tile_0029.png
assets/_source/kenney-tinydungeon/Tiles/tile_0030.png
assets/_source/kenney-tinydungeon/Tiles/tile_0031.png
assets/_source/kenney-tinydungeon/Tiles/tile_0032.png
assets/_source/kenney-tinydungeon/Tiles/tile_0033.png
assets/_source/kenney-tinydungeon/Tiles/tile_0034.png
assets/_source/kenney-tinydungeon/Tiles/tile_0035.png
assets/_source/kenney-tinydungeon/Tiles/tile_0036.png
assets/_source/kenney-tinydungeon/Tiles/tile_0037.png
assets/_source/kenney-tinydungeon/Tiles/tile_0038.png
assets/_source/kenney-tinydungeon/Tiles/tile_0039.png
assets/_source/kenney-tinydungeon/Tiles/tile_0040.png
assets/_source/kenney-tinydungeon/Tiles/tile_0041.png
assets/_source/kenney-tinydungeon/Tiles/tile_0042.png
assets/_source/kenney-tinydungeon/Tiles/tile_0043.png
assets/_source/kenney-tinydungeon/Tiles/tile_0044.png
assets/_source/kenney-tinydungeon/Tiles/tile_0045.png
assets/_source/kenney-tinydungeon/Tiles/tile_0046.png
assets/_source/kenney-tinydungeon/Tiles/tile_0047.png
assets/_source/kenney-tinydungeon/Tiles/tile_0048.png
assets/_source/kenney-tinydungeon/Tiles/tile_0049.png
assets/_source/kenney-tinydungeon/Tiles/tile_0050.png
assets/_source/kenney-tinydungeon/Tiles/tile_0051.png
assets/_source/kenney-tinydungeon/Tiles/tile_0052.png
assets/_source/kenney-tinydungeon/Tiles/tile_0053.png
assets/_source/kenney-tinydungeon/Tiles/tile_0054.png
assets/_source/kenney-tinydungeon/Tiles/tile_0055.png
assets/_source/kenney-tinydungeon/Tiles/tile_0056.png
assets/_source/kenney-tinydungeon/Tiles/tile_0057.png
assets/_source/kenney-tinydungeon/Tiles/tile_0058.png
assets/_source/kenney-tinydungeon/Tiles/tile_0059.png
assets/_source/kenney-tinydungeon/Tiles/tile_0060.png
assets/_source/kenney-tinydungeon/Tiles/tile_0061.png
assets/_source/kenney-tinydungeon/Tiles/tile_0062.png
assets/_source/kenney-tinydungeon/Tiles/tile_0063.png
assets/_source/kenney-tinydungeon/Tiles/tile_0064.png
assets/_source/kenney-tinydungeon/Tiles/tile_0065.png
assets/_source/kenney-tinydungeon/Tiles/tile_0066.png
assets/_source/kenney-tinydungeon/Tiles/tile_0067.png
assets/_source/kenney-tinydungeon/Tiles/tile_0068.png
assets/_source/kenney-tinydungeon/Tiles/tile_0069.png
assets/_source/kenney-tinydungeon/Tiles/tile_0070.png
assets/_source/kenney-tinydungeon/Tiles/tile_0071.png
assets/_source/kenney-tinydungeon/Tiles/tile_0072.png
assets/_source/kenney-tinydungeon/Tiles/tile_0073.png
assets/_source/kenney-tinydungeon/Tiles/tile_0074.png
assets/_source/kenney-tinydungeon/Tiles/tile_0075.png
assets/_source/kenney-tinydungeon/Tiles/tile_0076.png
assets/_source/kenney-tinydungeon/Tiles/tile_0077.png
assets/_source/kenney-tinydungeon/Tiles/tile_0078.png
assets/_source/kenney-tinydungeon/Tiles/tile_0079.png
assets/_source/kenney-tinydungeon/Tiles/tile_0080.png
assets/_source/kenney-tinydungeon/Tiles/tile_0081.png
assets/_source/kenney-tinydungeon/Tiles/tile_0082.png
assets/_source/kenney-tinydungeon/Tiles/tile_0083.png
assets/_source/kenney-tinydungeon/Tiles/tile_0084.png
assets/_source/kenney-tinydungeon/Tiles/tile_0085.png
assets/_source/kenney-tinydungeon/Tiles/tile_0086.png
assets/_source/kenney-tinydungeon/Tiles/tile_0087.png
assets/_source/kenney-tinydungeon/Tiles/tile_0088.png
assets/_source/kenney-tinydungeon/Tiles/tile_0089.png
assets/_source/kenney-tinydungeon/Tiles/tile_0090.png
assets/_source/kenney-tinydungeon/Tiles/tile_0091.png
assets/_source/kenney-tinydungeon/Tiles/tile_0092.png
assets/_source/kenney-tinydungeon/Tiles/tile_0093.png
assets/_source/kenney-tinydungeon/Tiles/tile_0094.png
assets/_source/kenney-tinydungeon/Tiles/tile_0095.png
assets/_source/kenney-tinydungeon/Tiles/tile_0096.png
assets/_source/kenney-tinydungeon/Tiles/tile_0097.png
assets/_source/kenney-tinydungeon/Tiles/tile_0098.png
assets/_source/kenney-tinydungeon/Tiles/tile_0099.png
assets/_source/kenney-tinydungeon/Tiles/tile_0100.png
assets/_source/kenney-tinydungeon/Tiles/tile_0101.png
assets/_source/kenney-tinydungeon/Tiles/tile_0102.png
assets/_source/kenney-tinydungeon/Tiles/tile_0103.png
assets/_source/kenney-tinydungeon/Tiles/tile_0104.png
assets/_source/kenney-tinydungeon/Tiles/tile_0105.png
assets/_source/kenney-tinydungeon/Tiles/tile_0106.png
assets/_source/kenney-tinydungeon/Tiles/tile_0107.png
assets/_source/kenney-tinydungeon/Tiles/tile_0108.png
assets/_source/kenney-tinydungeon/Tiles/tile_0109.png
assets/_source/kenney-tinydungeon/Tiles/tile_0110.png
assets/_source/kenney-tinydungeon/Tiles/tile_0111.png
assets/_source/kenney-tinydungeon/Tiles/tile_0112.png
assets/_source/kenney-tinydungeon/Tiles/tile_0113.png
assets/_source/kenney-tinydungeon/Tiles/tile_0114.png
assets/_source/kenney-tinydungeon/Tiles/tile_0115.png
assets/_source/kenney-tinydungeon/Tiles/tile_0116.png
assets/_source/kenney-tinydungeon/Tiles/tile_0117.png
assets/_source/kenney-tinydungeon/Tiles/tile_0118.png
assets/_source/kenney-tinydungeon/Tiles/tile_0119.png
assets/_source/kenney-tinydungeon/Tiles/tile_0120.png
assets/_source/kenney-tinydungeon/Tiles/tile_0121.png
assets/_source/kenney-tinydungeon/Tiles/tile_0122.png
assets/_source/kenney-tinydungeon/Tiles/tile_0123.png
assets/_source/kenney-tinydungeon/Tiles/tile_0124.png
assets/_source/kenney-tinydungeon/Tiles/tile_0125.png
assets/_source/kenney-tinydungeon/Tiles/tile_0126.png
assets/_source/kenney-tinydungeon/Tiles/tile_0127.png
assets/_source/kenney-tinydungeon/Tiles/tile_0128.png
assets/_source/kenney-tinydungeon/Tiles/tile_0129.png
assets/_source/kenney-tinydungeon/Tiles/tile_0130.png
assets/_source/kenney-tinydungeon/Tiles/tile_0131.png
```


## B. `assets/_standby` — 121 files / 39.00 MB（主排除）

```text
assets/_standby/.gdignore
assets/_standby/MANIFEST.txt
assets/_standby/fonts/google/cinzel/Cinzel-Variable.ttf
assets/_standby/fonts/google/cinzel/OFL.txt
assets/_standby/fonts/google/notosanstc/NotoSansTC-Variable.ttf
assets/_standby/fonts/google/notosanstc/OFL.txt
assets/_standby/fonts/google/pressstart2p/OFL.txt
assets/_standby/fonts/google/pressstart2p/PressStart2P-Regular.ttf
assets/_standby/fonts/google/silkscreen/OFL.txt
assets/_standby/fonts/google/silkscreen/Silkscreen-Regular.ttf
assets/_standby/sfx/rpg_sound_pack.zip
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/.DS_Store
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/NPC/.DS_Store
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/NPC/beetle/.DS_Store
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/NPC/beetle/bite-small.wav
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/NPC/beetle/bite-small2.wav
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/NPC/beetle/bite-small3.wav
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/NPC/giant/.DS_Store
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/NPC/giant/giant1.wav
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/NPC/giant/giant2.wav
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/NPC/giant/giant3.wav
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/NPC/giant/giant4.wav
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/NPC/giant/giant5.wav
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/NPC/gutteral beast/.DS_Store
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/NPC/gutteral beast/mnstr1.wav
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/NPC/gutteral beast/mnstr10.wav
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/NPC/gutteral beast/mnstr11.wav
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/NPC/gutteral beast/mnstr12.wav
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/NPC/gutteral beast/mnstr13.wav
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/NPC/gutteral beast/mnstr14.wav
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/NPC/gutteral beast/mnstr15.wav
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/NPC/gutteral beast/mnstr2.wav
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/NPC/gutteral beast/mnstr3.wav
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/NPC/gutteral beast/mnstr4.wav
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/NPC/gutteral beast/mnstr5.wav
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/NPC/gutteral beast/mnstr6.wav
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/NPC/gutteral beast/mnstr7.wav
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/NPC/gutteral beast/mnstr8.wav
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/NPC/gutteral beast/mnstr9.wav
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/NPC/misc/.DS_Store
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/NPC/misc/wolfman.wav
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/NPC/ogre/.DS_Store
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/NPC/ogre/ogre1.wav
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/NPC/ogre/ogre2.wav
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/NPC/ogre/ogre3.wav
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/NPC/ogre/ogre4.wav
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/NPC/ogre/ogre5.wav
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/NPC/shade/.DS_Store
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/NPC/shade/shade1.wav
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/NPC/shade/shade10.wav
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/NPC/shade/shade11.wav
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/NPC/shade/shade12.wav
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/NPC/shade/shade13.wav
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/NPC/shade/shade14.wav
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/NPC/shade/shade15.wav
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/NPC/shade/shade2.wav
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/NPC/shade/shade3.wav
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/NPC/shade/shade4.wav
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/NPC/shade/shade5.wav
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/NPC/shade/shade6.wav
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/NPC/shade/shade7.wav
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/NPC/shade/shade8.wav
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/NPC/shade/shade9.wav
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/NPC/slime/.DS_Store
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/NPC/slime/slime1.wav
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/NPC/slime/slime10.wav
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/NPC/slime/slime2.wav
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/NPC/slime/slime3.wav
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/NPC/slime/slime4.wav
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/NPC/slime/slime5.wav
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/NPC/slime/slime6.wav
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/NPC/slime/slime7.wav
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/NPC/slime/slime8.wav
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/NPC/slime/slime9.wav
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/battle/.DS_Store
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/battle/magic1.wav
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/battle/spell.wav
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/battle/swing.wav
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/battle/swing2.wav
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/battle/swing3.wav
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/battle/sword-unsheathe.wav
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/battle/sword-unsheathe2.wav
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/battle/sword-unsheathe3.wav
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/battle/sword-unsheathe4.wav
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/battle/sword-unsheathe5.wav
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/interface/.DS_Store
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/interface/interface1.wav
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/interface/interface2.wav
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/interface/interface3.wav
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/interface/interface4.wav
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/interface/interface5.wav
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/interface/interface6.wav
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/inventory/.DS_Store
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/inventory/armor-light.wav
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/inventory/beads.wav
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/inventory/bottle.wav
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/inventory/bubble.wav
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/inventory/bubble2.wav
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/inventory/bubble3.wav
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/inventory/chainmail1.wav
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/inventory/chainmail2.wav
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/inventory/cloth-heavy.wav
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/inventory/cloth.wav
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/inventory/coin.wav
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/inventory/coin2.wav
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/inventory/coin3.wav
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/inventory/metal-ringing.wav
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/inventory/metal-small1.wav
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/inventory/metal-small2.wav
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/inventory/metal-small3.wav
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/inventory/wood-small.wav
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/misc/.DS_Store
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/misc/burp.wav
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/misc/random1.wav
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/misc/random2.wav
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/misc/random3.wav
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/misc/random4.wav
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/misc/random5.wav
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/misc/random6.wav
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/world/.DS_Store
assets/_standby/sfx/rpg_sound_pack/RPG Sound Pack/world/door.wav
```


## C. `_archive` — 66 files / 0.22 MB（主排除）

```text
_archive/cleanup-2026-12-23/.gdignore
_archive/cleanup-2026-12-23/MANIFEST.md
_archive/cleanup-2026-12-23/processed_image_1439661065-ProcessImageAsync-0225174529b474e6b22d2c07251df937t_1.png.import
_archive/cleanup-2026-12-23/processed_image_1439661065-ProcessImageAsync-7ba36dc65e8487ec5b6de382bcb6ab0dt_1.png.import
_archive/cleanup-2026-12-23/shot.png.import
_archive/cleanup-2026-12-23/tmp_hero_overview.png.import
_archive/cleanup-2026-12-23/assets/fx/sword_wave.miora
_archive/cleanup-2026-12-23/assets/fx/check4x/big_explosion_4x.png
_archive/cleanup-2026-12-23/assets/fx/check4x/big_explosion_4x.png.import
_archive/cleanup-2026-12-23/assets/fx/check4x/critical_hit_4x.png
_archive/cleanup-2026-12-23/assets/fx/check4x/critical_hit_4x.png.import
_archive/cleanup-2026-12-23/assets/fx/check4x/explosion_4x.png
_archive/cleanup-2026-12-23/assets/fx/check4x/explosion_4x.png.import
_archive/cleanup-2026-12-23/assets/fx/check4x/gem_burst_4x.png
_archive/cleanup-2026-12-23/assets/fx/check4x/gem_burst_4x.png.import
_archive/cleanup-2026-12-23/assets/fx/check4x/hit_4x.png
_archive/cleanup-2026-12-23/assets/fx/check4x/hit_4x.png.import
_archive/cleanup-2026-12-23/assets/fx/check4x/muzzle_flash_4x.png
_archive/cleanup-2026-12-23/assets/fx/check4x/muzzle_flash_4x.png.import
_archive/cleanup-2026-12-23/assets/fx/check4x/shatter_4x.png
_archive/cleanup-2026-12-23/assets/fx/check4x/shatter_4x.png.import
_archive/cleanup-2026-12-23/assets/fx/check4x/slash_4x.png
_archive/cleanup-2026-12-23/assets/fx/check4x/slash_4x.png.import
_archive/cleanup-2026-12-23/assets/fx/skills/element_attack_风.png.import
_archive/cleanup-2026-12-23/design/forest/shots/_crop_09_overview_1920x1080.png.import
_archive/cleanup-2026-12-23/design/forest/shots/_crop_11_controls_1280x720.png.import
_archive/cleanup-2026-12-23/design/reference/hero_se_actions/_walk_SE_f0.png.import
_archive/cleanup-2026-12-23/design/reference/hero_se_actions/_zoom_attack_1_3_4_5.png.import
_archive/cleanup-2026-12-23/design/reference/hero_se_actions/_zoom_dead_1_4.png.import
_archive/cleanup-2026-12-23/design/reference/hero_se_actions/_zoom_hurt.png.import
_archive/cleanup-2026-12-23/design/reference/hero_se_actions/_zoom_idle_0_3.png.import
_archive/cleanup-2026-12-23/design/ui-export/btn_zoom.png.import
_archive/cleanup-2026-12-23/design/ui-export/dlg_button_zoom.png.import
_archive/cleanup-2026-12-23/design/ui-export/fontbold_18_100.png.import
_archive/cleanup-2026-12-23/design/ui-export/fontbold_18_40.png.import
_archive/cleanup-2026-12-23/design/ui-export/fontbold_18_70.png.import
_archive/cleanup-2026-12-23/design/ui-export/fontbold_24_100.png.import
_archive/cleanup-2026-12-23/design/ui-export/fontbold_24_40.png.import
_archive/cleanup-2026-12-23/design/ui-export/fontbold_24_70.png.import
_archive/cleanup-2026-12-23/design/ui-export/fontsans_16_Black.png.import
_archive/cleanup-2026-12-23/design/ui-export/fontsans_16_Bold.png.import
_archive/cleanup-2026-12-23/design/ui-export/fontsans_20_Black.png.import
_archive/cleanup-2026-12-23/design/ui-export/fontsans_20_Bold.png.import
_archive/cleanup-2026-12-23/design/ui-export/fontsans_24_Black.png.import
_archive/cleanup-2026-12-23/design/ui-export/fontsans_24_Bold.png.import
_archive/cleanup-2026-12-23/design/ui-export/fontserif_16.png.import
_archive/cleanup-2026-12-23/design/ui-export/fontserif_20.png.import
_archive/cleanup-2026-12-23/design/ui-export/fontserif_24.png.import
_archive/cleanup-2026-12-23/design/ui-export/fontsim_12.png.import
_archive/cleanup-2026-12-23/design/ui-export/fontsim_16.png.import
_archive/cleanup-2026-12-23/design/ui-export/fontsim_24.png.import
_archive/cleanup-2026-12-23/design/ui-export/fonttest_16_LANCZOS.png.import
_archive/cleanup-2026-12-23/design/ui-export/fonttest_16_NEAREST.png.import
_archive/cleanup-2026-12-23/design/ui-export/fonttest_20_LANCZOS.png.import
_archive/cleanup-2026-12-23/design/ui-export/fonttest_20_NEAREST.png.import
_archive/cleanup-2026-12-23/design/ui-export/fonttest_24_LANCZOS.png.import
_archive/cleanup-2026-12-23/design/ui-export/fonttest_24_NEAREST.png.import
_archive/cleanup-2026-12-23/design/ui-export/fonttest_36_LANCZOS.png.import
_archive/cleanup-2026-12-23/design/ui-export/fonttest_36_NEAREST.png.import
_archive/cleanup-2026-12-23/design/ui-export/title24_24_120.png.import
_archive/cleanup-2026-12-23/design/ui-export/title24_24_80.png.import
_archive/cleanup-2026-12-23/design/ui-export/title24_28_120.png.import
_archive/cleanup-2026-12-23/design/ui-export/title24_28_80.png.import
_archive/cleanup-2026-12-23/design/ui-export/zoom_btn_normal.png.import
_archive/cleanup-2026-12-23/design/ui-export/zoom_dialogue.png.import
_archive/cleanup-2026-12-23/design/ui-export/zoom_panel.png.import
```


## D. `design` — 2639 files / 129.86 MB（主排除）

```text
design/README.md
design/acceptance-report-gear-weapon.md
design/acceptance-report-hero-nosword.md
design/acceptance-report.md
design/acceptance_prep.png
design/acceptance_prep.png.import
design/acceptance_wave.png
design/acceptance_wave.png.import
design/ai-handoff.md
design/art-asset-register.md
design/art-direction.md
design/art-gen-defect-ledger.md
design/art-gen-spec-v2-hires.md
design/art-generation-brief.md
design/art-pilot-review.md
design/art-precision-rework-brief.md
design/art-prompt-guardrails.md
design/art-review-enemies-v1.md
design/art-review-hero-8dir-walk-v1.md
design/art-review-hero-crystal-v1.md
design/art-review-hero-idle-SE-v1.md
design/art-review-hero-se-actions-v1.md
design/art-review-hero-v2-pass.md
design/art-review-pixellab-8dir.md
design/art-review-pixellab-anim-v1.md
design/art-review-pixellab-mcp-v1.md
design/art-review-pixellab-v2-fix.md
design/art-review-pixellab-wolf-v1.md
design/art-review-wolf-move-v1.md
design/art-style-handpainted-spec.md
design/art-upgrade-plan.md
design/art-upscale-pipeline-verify.md
design/assets-inventory.md
design/audit-2026-12-23.md
design/barracks-acceptance.md
design/barracks_assets_verify.json
design/crystal-tree-ui-prototype-preview.png
design/crystal-tree-ui-prototype-preview.png.import
design/crystal-tree-ui-prototype.html
design/crystal-tree-ui-prototype.md
design/crystal-tree.md
design/dev-plan.md
design/enemy-id-audit.md
design/equipment.md
design/external-assets-usability-v1.md
design/forest-enemies-pack-acceptance.md
design/forest-enemies-pack-delivery.md
design/forest-enemies-sample-gate.md
design/forest_enemies_pack_audit.json
design/forest_enemy_pack_independent.json
design/forest_enemy_sample_verify.json
design/gear-batch-acceptance.md
design/gear-batch-rest-acceptance.md
design/gear_batch_rest_verify.json
design/gear_batch_verify.json
design/gear_head_walk_S_verify.json
design/hero-8dir-art-spec.md
design/hero-gear-overlay-plan.md
design/hero-meta.md
design/hero-sheet-animation-decision.md
design/intake-audit.md
design/integration-report-w1-weapon-overlay.md
design/map-art-research.md
design/map-terrain-acceptance.md
design/map_assets_verify.json
design/master-plan-bible.md
design/neck-narrow-fix-acceptance.md
design/neck_fix_verify.json
design/p0-core-assets-acceptance.md
design/p0_assets_verify.json
design/p1-elemental-vfx-acceptance.md
design/p1_assets_verify.json
design/pixel-art-tooling.md
design/progress-tracker.html
design/prompts-barracks.md
design/prompts-forest-enemies.md
design/prompts-gear-head-body-neck-hand-leg-shin-foot-cape-weapon-nosword.md
design/prompts-gear-head.md
design/prompts-gear-nosword.md
design/prompts-gear-weapon.md
design/prompts-hero-actions-S-E.md
design/prompts-hero-attack-wave.md
design/prompts-p0-core-assets.md
design/prompts-p1-elemental-vfx.md
design/prompts-sword-energy-projectile.md
design/prompts-variants-neck-narrow-fix.md
design/route-b-final-report.md
design/route-b-p0-report.md
design/route-b-p1-calibration.png
design/route-b-p1-calibration.png.import
design/route-b-p1-report.md
design/route-b-p2-occlusion.png
design/route-b-p2-occlusion.png.import
design/route-b-p2-overview.png
design/route-b-p2-overview.png.import
design/route-b-p2-report.md
design/route-b-p3-rig-report.md
design/route-b-plan.md
design/scale-up-prototype-report.md
design/skill-vfx-expansion-plan.md
design/spec-card-forest-enemies.md
design/spec-card-hero-actions.md
design/spec-card-hero-gear-overlay-prompt.md
design/spec-card-hero-wave-actions.md
design/spec-card-wolf-actions.md
design/spec-card-wolf-idle-prompt.md
design/spec-card-wolf-idle.md
design/spec-card-wolf-move-prompt.md
design/sword_wave-acceptance.md
design/sword_wave_assets_verify.json
design/talent-asset-sheet-hero.png
design/talent-asset-sheet-hero.png.import
design/talent-asset-sheet.png
design/talent-asset-sheet.png.import
design/talent-star-chart-v2.md
design/talent-tree-layout-crystal-v2.png
design/talent-tree-layout-crystal-v2.png.import
design/talent-tree-layout-crystal.svg
design/talent-tree-layout-crystal.svg.import
design/talent-tree-layout-hero-v2.png
design/talent-tree-layout-hero-v2.png.import
design/talent-tree-layout-hero.svg
design/talent-tree-layout-hero.svg.import
design/talent-tree-spec.md
design/theme-combat-framework.md
design/theme-roadmap.md
design/ui-spec.md
design/variants-acceptance.md
design/variants-retest-27.md
design/variants_retest_27.json
design/variants_verify.json
design/vfx-integration.md
design/wave-weapon-acceptance.md
design/wave_weapon_verify.json
design/wolf-three-states-plan.md
design/forest/vertical-slice.md
design/forest/shots/01_overview_1600x900.png
design/forest/shots/01_overview_1600x900.png.import
design/forest/shots/02_follow_bridge_valley.png
design/forest/shots/02_follow_bridge_valley.png.import
design/forest/shots/03_plateau_high_ground.png
design/forest/shots/03_plateau_high_ground.png.import
design/forest/shots/04_ramp_slope.png
design/forest/shots/04_ramp_slope.png.import
design/forest/shots/05_shed_before.png
design/forest/shots/05_shed_before.png.import
design/forest/shots/06_shed_damaged.png
design/forest/shots/06_shed_damaged.png.import
design/forest/shots/07_shed_destroyed.png
design/forest/shots/07_shed_destroyed.png.import
design/forest/shots/08_overview_1280x720.png
design/forest/shots/08_overview_1280x720.png.import
design/forest/shots/09_overview_1920x1080.png
design/forest/shots/09_overview_1920x1080.png.import
design/forest/shots/10_overview_1024x768_4x3.png
design/forest/shots/10_overview_1024x768_4x3.png.import
design/forest/shots/11_controls_1280x720.png
design/forest/shots/11_controls_1280x720.png.import
design/forest/shots/12_overview_1720x720_ultrawide.png
design/forest/shots/12_overview_1720x720_ultrawide.png.import
design/forest/shots/13_dialogue_portrait_A.png
design/forest/shots/13_dialogue_portrait_A.png.import
design/forest/shots/14_chapter_fullbody_A.png
design/forest/shots/14_chapter_fullbody_A.png.import
design/forest_enemies_gate/game_scale_compare.png
design/forest_enemies_gate/game_scale_compare.png.import
design/forest_enemies_gate/game_scale_contact.png
design/forest_enemies_gate/game_scale_contact.png.import
design/forest_enemies_gate/game_scale_small_zoom3x.png
design/forest_enemies_gate/game_scale_small_zoom3x.png.import
design/forest_enemies_gate/game_scale_zoom4x.png
design/forest_enemies_gate/game_scale_zoom4x.png.import
design/forest_enemies_gate/pack_overview.png
design/forest_enemies_gate/pack_overview.png.import
design/hero-key-visual/boss_intro_key_visual.miora
design/hero-key-visual/boss_intro_key_visual.png
design/hero-key-visual/boss_intro_key_visual.png.import
design/hero-key-visual/cover_key_visual.miora
design/hero-key-visual/cover_key_visual.png
design/hero-key-visual/cover_key_visual.png.import
design/hero-key-visual/hero_portrait_story.png
design/hero-key-visual/hero_portrait_story.png.import
design/hero-key-visual/hero_promo_chatgpt.jpg
design/hero-key-visual/hero_promo_chatgpt.jpg.import
design/hero-key-visual/prompts.md
design/reference/dir8-integration-regression.png
design/reference/dir8-integration-regression.png.import
design/reference/game-scale-reality-check.miora
design/reference/game-scale-reality-check.png
design/reference/game-scale-reality-check.png.import
design/reference/highdetail-pixel-reference.jpg
design/reference/highdetail-pixel-reference.jpg.import
design/reference/preview_hero_hires.png
design/reference/preview_hero_hires.png.import
design/reference/scale-config-compare.png
design/reference/scale-config-compare.png.import
design/reference/scale_A_orig.png
design/reference/scale_A_orig.png.import
design/reference/scale_B_bigcanvas.png
design/reference/scale_B_bigcanvas.png.import
design/reference/scale_C_big_zoom.png
design/reference/scale_C_big_zoom.png.import
design/reference/scale_D_zoom_only.png
design/reference/scale_D_zoom_only.png.import
design/reference/asset_licenses/README.md
design/reference/hero_8dir_actions/combat_actions_8dir_manifest.json
design/reference/hero_8dir_actions/overview_attack_8dir.miora
design/reference/hero_8dir_actions/overview_attack_8dir.png
design/reference/hero_8dir_actions/overview_attack_8dir.png.import
design/reference/hero_8dir_actions/overview_dead_8dir.png
design/reference/hero_8dir_actions/overview_dead_8dir.png.import
design/reference/hero_8dir_actions/overview_idle_8dir.png
design/reference/hero_8dir_actions/overview_idle_8dir.png.import
design/reference/hero_8dir_actions/review_8dir_result.json
design/reference/hero_8dir_actions/assets/sprites/hero_attack_E.png
design/reference/hero_8dir_actions/assets/sprites/hero_attack_E.png.import
design/reference/hero_8dir_actions/assets/sprites/hero_attack_N.png
design/reference/hero_8dir_actions/assets/sprites/hero_attack_N.png.import
design/reference/hero_8dir_actions/assets/sprites/hero_attack_NE.png
design/reference/hero_8dir_actions/assets/sprites/hero_attack_NE.png.import
design/reference/hero_8dir_actions/assets/sprites/hero_attack_NW.png
design/reference/hero_8dir_actions/assets/sprites/hero_attack_NW.png.import
design/reference/hero_8dir_actions/assets/sprites/hero_attack_S.png
design/reference/hero_8dir_actions/assets/sprites/hero_attack_S.png.import
design/reference/hero_8dir_actions/assets/sprites/hero_attack_SE.png
design/reference/hero_8dir_actions/assets/sprites/hero_attack_SE.png.import
design/reference/hero_8dir_actions/assets/sprites/hero_attack_SW.png
design/reference/hero_8dir_actions/assets/sprites/hero_attack_SW.png.import
design/reference/hero_8dir_actions/assets/sprites/hero_attack_W.png
design/reference/hero_8dir_actions/assets/sprites/hero_attack_W.png.import
design/reference/hero_8dir_actions/assets/sprites/hero_dead_E.png
design/reference/hero_8dir_actions/assets/sprites/hero_dead_E.png.import
design/reference/hero_8dir_actions/assets/sprites/hero_dead_N.png
design/reference/hero_8dir_actions/assets/sprites/hero_dead_N.png.import
design/reference/hero_8dir_actions/assets/sprites/hero_dead_NE.png
design/reference/hero_8dir_actions/assets/sprites/hero_dead_NE.png.import
design/reference/hero_8dir_actions/assets/sprites/hero_dead_NW.png
design/reference/hero_8dir_actions/assets/sprites/hero_dead_NW.png.import
design/reference/hero_8dir_actions/assets/sprites/hero_dead_S.png
design/reference/hero_8dir_actions/assets/sprites/hero_dead_S.png.import
design/reference/hero_8dir_actions/assets/sprites/hero_dead_SE.png
design/reference/hero_8dir_actions/assets/sprites/hero_dead_SE.png.import
design/reference/hero_8dir_actions/assets/sprites/hero_dead_SW.png
design/reference/hero_8dir_actions/assets/sprites/hero_dead_SW.png.import
design/reference/hero_8dir_actions/assets/sprites/hero_dead_W.png
design/reference/hero_8dir_actions/assets/sprites/hero_dead_W.png.import
design/reference/hero_8dir_actions/assets/sprites/hero_hurt_E.png
design/reference/hero_8dir_actions/assets/sprites/hero_hurt_E.png.import
design/reference/hero_8dir_actions/assets/sprites/hero_hurt_N.png
design/reference/hero_8dir_actions/assets/sprites/hero_hurt_N.png.import
design/reference/hero_8dir_actions/assets/sprites/hero_hurt_NE.png
design/reference/hero_8dir_actions/assets/sprites/hero_hurt_NE.png.import
design/reference/hero_8dir_actions/assets/sprites/hero_hurt_NW.png
design/reference/hero_8dir_actions/assets/sprites/hero_hurt_NW.png.import
design/reference/hero_8dir_actions/assets/sprites/hero_hurt_S.png
design/reference/hero_8dir_actions/assets/sprites/hero_hurt_S.png.import
design/reference/hero_8dir_actions/assets/sprites/hero_hurt_SE.png
design/reference/hero_8dir_actions/assets/sprites/hero_hurt_SE.png.import
design/reference/hero_8dir_actions/assets/sprites/hero_hurt_SW.png
design/reference/hero_8dir_actions/assets/sprites/hero_hurt_SW.png.import
design/reference/hero_8dir_actions/assets/sprites/hero_hurt_W.png
design/reference/hero_8dir_actions/assets/sprites/hero_hurt_W.png.import
design/reference/hero_8dir_actions/assets/sprites/hero_idle_E.png
design/reference/hero_8dir_actions/assets/sprites/hero_idle_E.png.import
design/reference/hero_8dir_actions/assets/sprites/hero_idle_N.png
design/reference/hero_8dir_actions/assets/sprites/hero_idle_N.png.import
design/reference/hero_8dir_actions/assets/sprites/hero_idle_NE.png
design/reference/hero_8dir_actions/assets/sprites/hero_idle_NE.png.import
design/reference/hero_8dir_actions/assets/sprites/hero_idle_NW.png
design/reference/hero_8dir_actions/assets/sprites/hero_idle_NW.png.import
design/reference/hero_8dir_actions/assets/sprites/hero_idle_S.png
design/reference/hero_8dir_actions/assets/sprites/hero_idle_S.png.import
design/reference/hero_8dir_actions/assets/sprites/hero_idle_SE.png
design/reference/hero_8dir_actions/assets/sprites/hero_idle_SE.png.import
design/reference/hero_8dir_actions/assets/sprites/hero_idle_SW.png
design/reference/hero_8dir_actions/assets/sprites/hero_idle_SW.png.import
design/reference/hero_8dir_actions/assets/sprites/hero_idle_W.png
design/reference/hero_8dir_actions/assets/sprites/hero_idle_W.png.import
design/reference/hero_8dir_actions/frames/E/attack/hero_attack_E_f0.png
design/reference/hero_8dir_actions/frames/E/attack/hero_attack_E_f0.png.import
design/reference/hero_8dir_actions/frames/E/attack/hero_attack_E_f1.png
design/reference/hero_8dir_actions/frames/E/attack/hero_attack_E_f1.png.import
design/reference/hero_8dir_actions/frames/E/attack/hero_attack_E_f2.png
design/reference/hero_8dir_actions/frames/E/attack/hero_attack_E_f2.png.import
design/reference/hero_8dir_actions/frames/E/attack/hero_attack_E_f3.png
design/reference/hero_8dir_actions/frames/E/attack/hero_attack_E_f3.png.import
design/reference/hero_8dir_actions/frames/E/attack/hero_attack_E_f4.png
design/reference/hero_8dir_actions/frames/E/attack/hero_attack_E_f4.png.import
design/reference/hero_8dir_actions/frames/E/attack/hero_attack_E_f5.png
design/reference/hero_8dir_actions/frames/E/attack/hero_attack_E_f5.png.import
design/reference/hero_8dir_actions/frames/E/attack/hero_attack_E_f6.png
design/reference/hero_8dir_actions/frames/E/attack/hero_attack_E_f6.png.import
design/reference/hero_8dir_actions/frames/E/attack/hero_attack_E_f7.png
design/reference/hero_8dir_actions/frames/E/attack/hero_attack_E_f7.png.import
design/reference/hero_8dir_actions/frames/E/dead/hero_dead_E_f0.png
design/reference/hero_8dir_actions/frames/E/dead/hero_dead_E_f0.png.import
design/reference/hero_8dir_actions/frames/E/dead/hero_dead_E_f1.png
design/reference/hero_8dir_actions/frames/E/dead/hero_dead_E_f1.png.import
design/reference/hero_8dir_actions/frames/E/dead/hero_dead_E_f2.png
design/reference/hero_8dir_actions/frames/E/dead/hero_dead_E_f2.png.import
design/reference/hero_8dir_actions/frames/E/dead/hero_dead_E_f3.png
design/reference/hero_8dir_actions/frames/E/dead/hero_dead_E_f3.png.import
design/reference/hero_8dir_actions/frames/E/dead/hero_dead_E_f4.png
design/reference/hero_8dir_actions/frames/E/dead/hero_dead_E_f4.png.import
design/reference/hero_8dir_actions/frames/E/dead/hero_dead_E_f5.png
design/reference/hero_8dir_actions/frames/E/dead/hero_dead_E_f5.png.import
design/reference/hero_8dir_actions/frames/E/dead/hero_dead_E_f6.png
design/reference/hero_8dir_actions/frames/E/dead/hero_dead_E_f6.png.import
design/reference/hero_8dir_actions/frames/E/dead/hero_dead_E_f7.png
design/reference/hero_8dir_actions/frames/E/dead/hero_dead_E_f7.png.import
design/reference/hero_8dir_actions/frames/E/hurt/hero_hurt_E_f0.png
design/reference/hero_8dir_actions/frames/E/hurt/hero_hurt_E_f0.png.import
design/reference/hero_8dir_actions/frames/E/hurt/hero_hurt_E_f1.png
design/reference/hero_8dir_actions/frames/E/hurt/hero_hurt_E_f1.png.import
design/reference/hero_8dir_actions/frames/E/hurt/hero_hurt_E_f2.png
design/reference/hero_8dir_actions/frames/E/hurt/hero_hurt_E_f2.png.import
design/reference/hero_8dir_actions/frames/E/hurt/hero_hurt_E_f3.png
design/reference/hero_8dir_actions/frames/E/hurt/hero_hurt_E_f3.png.import
design/reference/hero_8dir_actions/frames/E/hurt/hero_hurt_E_f4.png
design/reference/hero_8dir_actions/frames/E/hurt/hero_hurt_E_f4.png.import
design/reference/hero_8dir_actions/frames/E/hurt/hero_hurt_E_f5.png
design/reference/hero_8dir_actions/frames/E/hurt/hero_hurt_E_f5.png.import
design/reference/hero_8dir_actions/frames/E/hurt/hero_hurt_E_f6.png
design/reference/hero_8dir_actions/frames/E/hurt/hero_hurt_E_f6.png.import
design/reference/hero_8dir_actions/frames/E/hurt/hero_hurt_E_f7.png
design/reference/hero_8dir_actions/frames/E/hurt/hero_hurt_E_f7.png.import
design/reference/hero_8dir_actions/frames/E/idle/hero_idle_E_f0.png
design/reference/hero_8dir_actions/frames/E/idle/hero_idle_E_f0.png.import
design/reference/hero_8dir_actions/frames/E/idle/hero_idle_E_f1.png
design/reference/hero_8dir_actions/frames/E/idle/hero_idle_E_f1.png.import
design/reference/hero_8dir_actions/frames/E/idle/hero_idle_E_f2.png
design/reference/hero_8dir_actions/frames/E/idle/hero_idle_E_f2.png.import
design/reference/hero_8dir_actions/frames/E/idle/hero_idle_E_f3.png
design/reference/hero_8dir_actions/frames/E/idle/hero_idle_E_f3.png.import
design/reference/hero_8dir_actions/frames/E/idle/hero_idle_E_f4.png
design/reference/hero_8dir_actions/frames/E/idle/hero_idle_E_f4.png.import
design/reference/hero_8dir_actions/frames/E/idle/hero_idle_E_f5.png
design/reference/hero_8dir_actions/frames/E/idle/hero_idle_E_f5.png.import
design/reference/hero_8dir_actions/frames/E/idle/hero_idle_E_f6.png
design/reference/hero_8dir_actions/frames/E/idle/hero_idle_E_f6.png.import
design/reference/hero_8dir_actions/frames/E/idle/hero_idle_E_f7.png
design/reference/hero_8dir_actions/frames/E/idle/hero_idle_E_f7.png.import
design/reference/hero_8dir_actions/frames/N/attack/hero_attack_N_f0.png
design/reference/hero_8dir_actions/frames/N/attack/hero_attack_N_f0.png.import
design/reference/hero_8dir_actions/frames/N/attack/hero_attack_N_f1.png
design/reference/hero_8dir_actions/frames/N/attack/hero_attack_N_f1.png.import
design/reference/hero_8dir_actions/frames/N/attack/hero_attack_N_f2.png
design/reference/hero_8dir_actions/frames/N/attack/hero_attack_N_f2.png.import
design/reference/hero_8dir_actions/frames/N/attack/hero_attack_N_f3.png
design/reference/hero_8dir_actions/frames/N/attack/hero_attack_N_f3.png.import
design/reference/hero_8dir_actions/frames/N/attack/hero_attack_N_f4.png
design/reference/hero_8dir_actions/frames/N/attack/hero_attack_N_f4.png.import
design/reference/hero_8dir_actions/frames/N/attack/hero_attack_N_f5.png
design/reference/hero_8dir_actions/frames/N/attack/hero_attack_N_f5.png.import
design/reference/hero_8dir_actions/frames/N/attack/hero_attack_N_f6.png
design/reference/hero_8dir_actions/frames/N/attack/hero_attack_N_f6.png.import
design/reference/hero_8dir_actions/frames/N/attack/hero_attack_N_f7.png
design/reference/hero_8dir_actions/frames/N/attack/hero_attack_N_f7.png.import
design/reference/hero_8dir_actions/frames/N/dead/hero_dead_N_f0.png
design/reference/hero_8dir_actions/frames/N/dead/hero_dead_N_f0.png.import
design/reference/hero_8dir_actions/frames/N/dead/hero_dead_N_f1.png
design/reference/hero_8dir_actions/frames/N/dead/hero_dead_N_f1.png.import
design/reference/hero_8dir_actions/frames/N/dead/hero_dead_N_f2.png
design/reference/hero_8dir_actions/frames/N/dead/hero_dead_N_f2.png.import
design/reference/hero_8dir_actions/frames/N/dead/hero_dead_N_f3.png
design/reference/hero_8dir_actions/frames/N/dead/hero_dead_N_f3.png.import
design/reference/hero_8dir_actions/frames/N/dead/hero_dead_N_f4.png
design/reference/hero_8dir_actions/frames/N/dead/hero_dead_N_f4.png.import
design/reference/hero_8dir_actions/frames/N/dead/hero_dead_N_f5.png
design/reference/hero_8dir_actions/frames/N/dead/hero_dead_N_f5.png.import
design/reference/hero_8dir_actions/frames/N/dead/hero_dead_N_f6.png
design/reference/hero_8dir_actions/frames/N/dead/hero_dead_N_f6.png.import
design/reference/hero_8dir_actions/frames/N/dead/hero_dead_N_f7.png
design/reference/hero_8dir_actions/frames/N/dead/hero_dead_N_f7.png.import
design/reference/hero_8dir_actions/frames/N/hurt/hero_hurt_N_f0.png
design/reference/hero_8dir_actions/frames/N/hurt/hero_hurt_N_f0.png.import
design/reference/hero_8dir_actions/frames/N/hurt/hero_hurt_N_f1.png
design/reference/hero_8dir_actions/frames/N/hurt/hero_hurt_N_f1.png.import
design/reference/hero_8dir_actions/frames/N/hurt/hero_hurt_N_f2.png
design/reference/hero_8dir_actions/frames/N/hurt/hero_hurt_N_f2.png.import
design/reference/hero_8dir_actions/frames/N/hurt/hero_hurt_N_f3.png
design/reference/hero_8dir_actions/frames/N/hurt/hero_hurt_N_f3.png.import
design/reference/hero_8dir_actions/frames/N/hurt/hero_hurt_N_f4.png
design/reference/hero_8dir_actions/frames/N/hurt/hero_hurt_N_f4.png.import
design/reference/hero_8dir_actions/frames/N/hurt/hero_hurt_N_f5.png
design/reference/hero_8dir_actions/frames/N/hurt/hero_hurt_N_f5.png.import
design/reference/hero_8dir_actions/frames/N/hurt/hero_hurt_N_f6.png
design/reference/hero_8dir_actions/frames/N/hurt/hero_hurt_N_f6.png.import
design/reference/hero_8dir_actions/frames/N/hurt/hero_hurt_N_f7.png
design/reference/hero_8dir_actions/frames/N/hurt/hero_hurt_N_f7.png.import
design/reference/hero_8dir_actions/frames/N/idle/hero_idle_N_f0.png
design/reference/hero_8dir_actions/frames/N/idle/hero_idle_N_f0.png.import
design/reference/hero_8dir_actions/frames/N/idle/hero_idle_N_f1.png
design/reference/hero_8dir_actions/frames/N/idle/hero_idle_N_f1.png.import
design/reference/hero_8dir_actions/frames/N/idle/hero_idle_N_f2.png
design/reference/hero_8dir_actions/frames/N/idle/hero_idle_N_f2.png.import
design/reference/hero_8dir_actions/frames/N/idle/hero_idle_N_f3.png
design/reference/hero_8dir_actions/frames/N/idle/hero_idle_N_f3.png.import
design/reference/hero_8dir_actions/frames/N/idle/hero_idle_N_f4.png
design/reference/hero_8dir_actions/frames/N/idle/hero_idle_N_f4.png.import
design/reference/hero_8dir_actions/frames/N/idle/hero_idle_N_f5.png
design/reference/hero_8dir_actions/frames/N/idle/hero_idle_N_f5.png.import
design/reference/hero_8dir_actions/frames/N/idle/hero_idle_N_f6.png
design/reference/hero_8dir_actions/frames/N/idle/hero_idle_N_f6.png.import
design/reference/hero_8dir_actions/frames/N/idle/hero_idle_N_f7.png
design/reference/hero_8dir_actions/frames/N/idle/hero_idle_N_f7.png.import
design/reference/hero_8dir_actions/frames/NE/attack/hero_attack_NE_f0.png
design/reference/hero_8dir_actions/frames/NE/attack/hero_attack_NE_f0.png.import
design/reference/hero_8dir_actions/frames/NE/attack/hero_attack_NE_f1.png
design/reference/hero_8dir_actions/frames/NE/attack/hero_attack_NE_f1.png.import
design/reference/hero_8dir_actions/frames/NE/attack/hero_attack_NE_f2.png
design/reference/hero_8dir_actions/frames/NE/attack/hero_attack_NE_f2.png.import
design/reference/hero_8dir_actions/frames/NE/attack/hero_attack_NE_f3.png
design/reference/hero_8dir_actions/frames/NE/attack/hero_attack_NE_f3.png.import
design/reference/hero_8dir_actions/frames/NE/attack/hero_attack_NE_f4.png
design/reference/hero_8dir_actions/frames/NE/attack/hero_attack_NE_f4.png.import
design/reference/hero_8dir_actions/frames/NE/attack/hero_attack_NE_f5.png
design/reference/hero_8dir_actions/frames/NE/attack/hero_attack_NE_f5.png.import
design/reference/hero_8dir_actions/frames/NE/attack/hero_attack_NE_f6.png
design/reference/hero_8dir_actions/frames/NE/attack/hero_attack_NE_f6.png.import
design/reference/hero_8dir_actions/frames/NE/attack/hero_attack_NE_f7.png
design/reference/hero_8dir_actions/frames/NE/attack/hero_attack_NE_f7.png.import
design/reference/hero_8dir_actions/frames/NE/dead/hero_dead_NE_f0.png
design/reference/hero_8dir_actions/frames/NE/dead/hero_dead_NE_f0.png.import
design/reference/hero_8dir_actions/frames/NE/dead/hero_dead_NE_f1.png
design/reference/hero_8dir_actions/frames/NE/dead/hero_dead_NE_f1.png.import
design/reference/hero_8dir_actions/frames/NE/dead/hero_dead_NE_f2.png
design/reference/hero_8dir_actions/frames/NE/dead/hero_dead_NE_f2.png.import
design/reference/hero_8dir_actions/frames/NE/dead/hero_dead_NE_f3.png
design/reference/hero_8dir_actions/frames/NE/dead/hero_dead_NE_f3.png.import
design/reference/hero_8dir_actions/frames/NE/dead/hero_dead_NE_f4.png
design/reference/hero_8dir_actions/frames/NE/dead/hero_dead_NE_f4.png.import
design/reference/hero_8dir_actions/frames/NE/dead/hero_dead_NE_f5.png
design/reference/hero_8dir_actions/frames/NE/dead/hero_dead_NE_f5.png.import
design/reference/hero_8dir_actions/frames/NE/dead/hero_dead_NE_f6.png
design/reference/hero_8dir_actions/frames/NE/dead/hero_dead_NE_f6.png.import
design/reference/hero_8dir_actions/frames/NE/dead/hero_dead_NE_f7.png
design/reference/hero_8dir_actions/frames/NE/dead/hero_dead_NE_f7.png.import
design/reference/hero_8dir_actions/frames/NE/hurt/hero_hurt_NE_f0.png
design/reference/hero_8dir_actions/frames/NE/hurt/hero_hurt_NE_f0.png.import
design/reference/hero_8dir_actions/frames/NE/hurt/hero_hurt_NE_f1.png
design/reference/hero_8dir_actions/frames/NE/hurt/hero_hurt_NE_f1.png.import
design/reference/hero_8dir_actions/frames/NE/hurt/hero_hurt_NE_f2.png
design/reference/hero_8dir_actions/frames/NE/hurt/hero_hurt_NE_f2.png.import
design/reference/hero_8dir_actions/frames/NE/hurt/hero_hurt_NE_f3.png
design/reference/hero_8dir_actions/frames/NE/hurt/hero_hurt_NE_f3.png.import
design/reference/hero_8dir_actions/frames/NE/hurt/hero_hurt_NE_f4.png
design/reference/hero_8dir_actions/frames/NE/hurt/hero_hurt_NE_f4.png.import
design/reference/hero_8dir_actions/frames/NE/hurt/hero_hurt_NE_f5.png
design/reference/hero_8dir_actions/frames/NE/hurt/hero_hurt_NE_f5.png.import
design/reference/hero_8dir_actions/frames/NE/hurt/hero_hurt_NE_f6.png
design/reference/hero_8dir_actions/frames/NE/hurt/hero_hurt_NE_f6.png.import
design/reference/hero_8dir_actions/frames/NE/hurt/hero_hurt_NE_f7.png
design/reference/hero_8dir_actions/frames/NE/hurt/hero_hurt_NE_f7.png.import
design/reference/hero_8dir_actions/frames/NE/idle/hero_idle_NE_f0.png
design/reference/hero_8dir_actions/frames/NE/idle/hero_idle_NE_f0.png.import
design/reference/hero_8dir_actions/frames/NE/idle/hero_idle_NE_f1.png
design/reference/hero_8dir_actions/frames/NE/idle/hero_idle_NE_f1.png.import
design/reference/hero_8dir_actions/frames/NE/idle/hero_idle_NE_f2.png
design/reference/hero_8dir_actions/frames/NE/idle/hero_idle_NE_f2.png.import
design/reference/hero_8dir_actions/frames/NE/idle/hero_idle_NE_f3.png
design/reference/hero_8dir_actions/frames/NE/idle/hero_idle_NE_f3.png.import
design/reference/hero_8dir_actions/frames/NE/idle/hero_idle_NE_f4.png
design/reference/hero_8dir_actions/frames/NE/idle/hero_idle_NE_f4.png.import
design/reference/hero_8dir_actions/frames/NE/idle/hero_idle_NE_f5.png
design/reference/hero_8dir_actions/frames/NE/idle/hero_idle_NE_f5.png.import
design/reference/hero_8dir_actions/frames/NE/idle/hero_idle_NE_f6.png
design/reference/hero_8dir_actions/frames/NE/idle/hero_idle_NE_f6.png.import
design/reference/hero_8dir_actions/frames/NE/idle/hero_idle_NE_f7.png
design/reference/hero_8dir_actions/frames/NE/idle/hero_idle_NE_f7.png.import
design/reference/hero_8dir_actions/frames/NW/attack/hero_attack_NW_f0.png
design/reference/hero_8dir_actions/frames/NW/attack/hero_attack_NW_f0.png.import
design/reference/hero_8dir_actions/frames/NW/attack/hero_attack_NW_f1.png
design/reference/hero_8dir_actions/frames/NW/attack/hero_attack_NW_f1.png.import
design/reference/hero_8dir_actions/frames/NW/attack/hero_attack_NW_f2.png
design/reference/hero_8dir_actions/frames/NW/attack/hero_attack_NW_f2.png.import
design/reference/hero_8dir_actions/frames/NW/attack/hero_attack_NW_f3.png
design/reference/hero_8dir_actions/frames/NW/attack/hero_attack_NW_f3.png.import
design/reference/hero_8dir_actions/frames/NW/attack/hero_attack_NW_f4.png
design/reference/hero_8dir_actions/frames/NW/attack/hero_attack_NW_f4.png.import
design/reference/hero_8dir_actions/frames/NW/attack/hero_attack_NW_f5.png
design/reference/hero_8dir_actions/frames/NW/attack/hero_attack_NW_f5.png.import
design/reference/hero_8dir_actions/frames/NW/attack/hero_attack_NW_f6.png
design/reference/hero_8dir_actions/frames/NW/attack/hero_attack_NW_f6.png.import
design/reference/hero_8dir_actions/frames/NW/attack/hero_attack_NW_f7.png
design/reference/hero_8dir_actions/frames/NW/attack/hero_attack_NW_f7.png.import
design/reference/hero_8dir_actions/frames/NW/dead/hero_dead_NW_f0.png
design/reference/hero_8dir_actions/frames/NW/dead/hero_dead_NW_f0.png.import
design/reference/hero_8dir_actions/frames/NW/dead/hero_dead_NW_f1.png
design/reference/hero_8dir_actions/frames/NW/dead/hero_dead_NW_f1.png.import
design/reference/hero_8dir_actions/frames/NW/dead/hero_dead_NW_f2.png
design/reference/hero_8dir_actions/frames/NW/dead/hero_dead_NW_f2.png.import
design/reference/hero_8dir_actions/frames/NW/dead/hero_dead_NW_f3.png
design/reference/hero_8dir_actions/frames/NW/dead/hero_dead_NW_f3.png.import
design/reference/hero_8dir_actions/frames/NW/dead/hero_dead_NW_f4.png
design/reference/hero_8dir_actions/frames/NW/dead/hero_dead_NW_f4.png.import
design/reference/hero_8dir_actions/frames/NW/dead/hero_dead_NW_f5.png
design/reference/hero_8dir_actions/frames/NW/dead/hero_dead_NW_f5.png.import
design/reference/hero_8dir_actions/frames/NW/dead/hero_dead_NW_f6.png
design/reference/hero_8dir_actions/frames/NW/dead/hero_dead_NW_f6.png.import
design/reference/hero_8dir_actions/frames/NW/dead/hero_dead_NW_f7.png
design/reference/hero_8dir_actions/frames/NW/dead/hero_dead_NW_f7.png.import
design/reference/hero_8dir_actions/frames/NW/hurt/hero_hurt_NW_f0.png
design/reference/hero_8dir_actions/frames/NW/hurt/hero_hurt_NW_f0.png.import
design/reference/hero_8dir_actions/frames/NW/hurt/hero_hurt_NW_f1.png
design/reference/hero_8dir_actions/frames/NW/hurt/hero_hurt_NW_f1.png.import
design/reference/hero_8dir_actions/frames/NW/hurt/hero_hurt_NW_f2.png
design/reference/hero_8dir_actions/frames/NW/hurt/hero_hurt_NW_f2.png.import
design/reference/hero_8dir_actions/frames/NW/hurt/hero_hurt_NW_f3.png
design/reference/hero_8dir_actions/frames/NW/hurt/hero_hurt_NW_f3.png.import
design/reference/hero_8dir_actions/frames/NW/hurt/hero_hurt_NW_f4.png
design/reference/hero_8dir_actions/frames/NW/hurt/hero_hurt_NW_f4.png.import
design/reference/hero_8dir_actions/frames/NW/hurt/hero_hurt_NW_f5.png
design/reference/hero_8dir_actions/frames/NW/hurt/hero_hurt_NW_f5.png.import
design/reference/hero_8dir_actions/frames/NW/hurt/hero_hurt_NW_f6.png
design/reference/hero_8dir_actions/frames/NW/hurt/hero_hurt_NW_f6.png.import
design/reference/hero_8dir_actions/frames/NW/hurt/hero_hurt_NW_f7.png
design/reference/hero_8dir_actions/frames/NW/hurt/hero_hurt_NW_f7.png.import
design/reference/hero_8dir_actions/frames/NW/idle/hero_idle_NW_f0.png
design/reference/hero_8dir_actions/frames/NW/idle/hero_idle_NW_f0.png.import
design/reference/hero_8dir_actions/frames/NW/idle/hero_idle_NW_f1.png
design/reference/hero_8dir_actions/frames/NW/idle/hero_idle_NW_f1.png.import
design/reference/hero_8dir_actions/frames/NW/idle/hero_idle_NW_f2.png
design/reference/hero_8dir_actions/frames/NW/idle/hero_idle_NW_f2.png.import
design/reference/hero_8dir_actions/frames/NW/idle/hero_idle_NW_f3.png
design/reference/hero_8dir_actions/frames/NW/idle/hero_idle_NW_f3.png.import
design/reference/hero_8dir_actions/frames/NW/idle/hero_idle_NW_f4.png
design/reference/hero_8dir_actions/frames/NW/idle/hero_idle_NW_f4.png.import
design/reference/hero_8dir_actions/frames/NW/idle/hero_idle_NW_f5.png
design/reference/hero_8dir_actions/frames/NW/idle/hero_idle_NW_f5.png.import
design/reference/hero_8dir_actions/frames/NW/idle/hero_idle_NW_f6.png
design/reference/hero_8dir_actions/frames/NW/idle/hero_idle_NW_f6.png.import
design/reference/hero_8dir_actions/frames/NW/idle/hero_idle_NW_f7.png
design/reference/hero_8dir_actions/frames/NW/idle/hero_idle_NW_f7.png.import
design/reference/hero_8dir_actions/frames/S/attack/hero_attack_S_f0.png
design/reference/hero_8dir_actions/frames/S/attack/hero_attack_S_f0.png.import
design/reference/hero_8dir_actions/frames/S/attack/hero_attack_S_f1.png
design/reference/hero_8dir_actions/frames/S/attack/hero_attack_S_f1.png.import
design/reference/hero_8dir_actions/frames/S/attack/hero_attack_S_f2.png
design/reference/hero_8dir_actions/frames/S/attack/hero_attack_S_f2.png.import
design/reference/hero_8dir_actions/frames/S/attack/hero_attack_S_f3.png
design/reference/hero_8dir_actions/frames/S/attack/hero_attack_S_f3.png.import
design/reference/hero_8dir_actions/frames/S/attack/hero_attack_S_f4.png
design/reference/hero_8dir_actions/frames/S/attack/hero_attack_S_f4.png.import
design/reference/hero_8dir_actions/frames/S/attack/hero_attack_S_f5.png
design/reference/hero_8dir_actions/frames/S/attack/hero_attack_S_f5.png.import
design/reference/hero_8dir_actions/frames/S/attack/hero_attack_S_f6.png
design/reference/hero_8dir_actions/frames/S/attack/hero_attack_S_f6.png.import
design/reference/hero_8dir_actions/frames/S/attack/hero_attack_S_f7.png
design/reference/hero_8dir_actions/frames/S/attack/hero_attack_S_f7.png.import
design/reference/hero_8dir_actions/frames/S/dead/hero_dead_S_f0.png
design/reference/hero_8dir_actions/frames/S/dead/hero_dead_S_f0.png.import
design/reference/hero_8dir_actions/frames/S/dead/hero_dead_S_f1.png
design/reference/hero_8dir_actions/frames/S/dead/hero_dead_S_f1.png.import
design/reference/hero_8dir_actions/frames/S/dead/hero_dead_S_f2.png
design/reference/hero_8dir_actions/frames/S/dead/hero_dead_S_f2.png.import
design/reference/hero_8dir_actions/frames/S/dead/hero_dead_S_f3.png
design/reference/hero_8dir_actions/frames/S/dead/hero_dead_S_f3.png.import
design/reference/hero_8dir_actions/frames/S/dead/hero_dead_S_f4.png
design/reference/hero_8dir_actions/frames/S/dead/hero_dead_S_f4.png.import
design/reference/hero_8dir_actions/frames/S/dead/hero_dead_S_f5.png
design/reference/hero_8dir_actions/frames/S/dead/hero_dead_S_f5.png.import
design/reference/hero_8dir_actions/frames/S/dead/hero_dead_S_f6.png
design/reference/hero_8dir_actions/frames/S/dead/hero_dead_S_f6.png.import
design/reference/hero_8dir_actions/frames/S/dead/hero_dead_S_f7.png
design/reference/hero_8dir_actions/frames/S/dead/hero_dead_S_f7.png.import
design/reference/hero_8dir_actions/frames/S/hurt/hero_hurt_S_f0.png
design/reference/hero_8dir_actions/frames/S/hurt/hero_hurt_S_f0.png.import
design/reference/hero_8dir_actions/frames/S/hurt/hero_hurt_S_f1.png
design/reference/hero_8dir_actions/frames/S/hurt/hero_hurt_S_f1.png.import
design/reference/hero_8dir_actions/frames/S/hurt/hero_hurt_S_f2.png
design/reference/hero_8dir_actions/frames/S/hurt/hero_hurt_S_f2.png.import
design/reference/hero_8dir_actions/frames/S/hurt/hero_hurt_S_f3.png
design/reference/hero_8dir_actions/frames/S/hurt/hero_hurt_S_f3.png.import
design/reference/hero_8dir_actions/frames/S/hurt/hero_hurt_S_f4.png
design/reference/hero_8dir_actions/frames/S/hurt/hero_hurt_S_f4.png.import
design/reference/hero_8dir_actions/frames/S/hurt/hero_hurt_S_f5.png
design/reference/hero_8dir_actions/frames/S/hurt/hero_hurt_S_f5.png.import
design/reference/hero_8dir_actions/frames/S/hurt/hero_hurt_S_f6.png
design/reference/hero_8dir_actions/frames/S/hurt/hero_hurt_S_f6.png.import
design/reference/hero_8dir_actions/frames/S/hurt/hero_hurt_S_f7.png
design/reference/hero_8dir_actions/frames/S/hurt/hero_hurt_S_f7.png.import
design/reference/hero_8dir_actions/frames/S/idle/hero_idle_S_f0.png
design/reference/hero_8dir_actions/frames/S/idle/hero_idle_S_f0.png.import
design/reference/hero_8dir_actions/frames/S/idle/hero_idle_S_f1.png
design/reference/hero_8dir_actions/frames/S/idle/hero_idle_S_f1.png.import
design/reference/hero_8dir_actions/frames/S/idle/hero_idle_S_f2.png
design/reference/hero_8dir_actions/frames/S/idle/hero_idle_S_f2.png.import
design/reference/hero_8dir_actions/frames/S/idle/hero_idle_S_f3.png
design/reference/hero_8dir_actions/frames/S/idle/hero_idle_S_f3.png.import
design/reference/hero_8dir_actions/frames/S/idle/hero_idle_S_f4.png
design/reference/hero_8dir_actions/frames/S/idle/hero_idle_S_f4.png.import
design/reference/hero_8dir_actions/frames/S/idle/hero_idle_S_f5.png
design/reference/hero_8dir_actions/frames/S/idle/hero_idle_S_f5.png.import
design/reference/hero_8dir_actions/frames/S/idle/hero_idle_S_f6.png
design/reference/hero_8dir_actions/frames/S/idle/hero_idle_S_f6.png.import
design/reference/hero_8dir_actions/frames/S/idle/hero_idle_S_f7.png
design/reference/hero_8dir_actions/frames/S/idle/hero_idle_S_f7.png.import
design/reference/hero_8dir_actions/frames/SE/attack/hero_attack_SE_f0.png
design/reference/hero_8dir_actions/frames/SE/attack/hero_attack_SE_f0.png.import
design/reference/hero_8dir_actions/frames/SE/attack/hero_attack_SE_f1.png
design/reference/hero_8dir_actions/frames/SE/attack/hero_attack_SE_f1.png.import
design/reference/hero_8dir_actions/frames/SE/attack/hero_attack_SE_f2.png
design/reference/hero_8dir_actions/frames/SE/attack/hero_attack_SE_f2.png.import
design/reference/hero_8dir_actions/frames/SE/attack/hero_attack_SE_f3.png
design/reference/hero_8dir_actions/frames/SE/attack/hero_attack_SE_f3.png.import
design/reference/hero_8dir_actions/frames/SE/attack/hero_attack_SE_f4.png
design/reference/hero_8dir_actions/frames/SE/attack/hero_attack_SE_f4.png.import
design/reference/hero_8dir_actions/frames/SE/attack/hero_attack_SE_f5.png
design/reference/hero_8dir_actions/frames/SE/attack/hero_attack_SE_f5.png.import
design/reference/hero_8dir_actions/frames/SE/attack/hero_attack_SE_f6.png
design/reference/hero_8dir_actions/frames/SE/attack/hero_attack_SE_f6.png.import
design/reference/hero_8dir_actions/frames/SE/attack/hero_attack_SE_f7.png
design/reference/hero_8dir_actions/frames/SE/attack/hero_attack_SE_f7.png.import
design/reference/hero_8dir_actions/frames/SE/dead/hero_dead_SE_f0.png
design/reference/hero_8dir_actions/frames/SE/dead/hero_dead_SE_f0.png.import
design/reference/hero_8dir_actions/frames/SE/dead/hero_dead_SE_f1.png
design/reference/hero_8dir_actions/frames/SE/dead/hero_dead_SE_f1.png.import
design/reference/hero_8dir_actions/frames/SE/dead/hero_dead_SE_f2.png
design/reference/hero_8dir_actions/frames/SE/dead/hero_dead_SE_f2.png.import
design/reference/hero_8dir_actions/frames/SE/dead/hero_dead_SE_f3.png
design/reference/hero_8dir_actions/frames/SE/dead/hero_dead_SE_f3.png.import
design/reference/hero_8dir_actions/frames/SE/dead/hero_dead_SE_f4.png
design/reference/hero_8dir_actions/frames/SE/dead/hero_dead_SE_f4.png.import
design/reference/hero_8dir_actions/frames/SE/dead/hero_dead_SE_f5.png
design/reference/hero_8dir_actions/frames/SE/dead/hero_dead_SE_f5.png.import
design/reference/hero_8dir_actions/frames/SE/dead/hero_dead_SE_f6.png
design/reference/hero_8dir_actions/frames/SE/dead/hero_dead_SE_f6.png.import
design/reference/hero_8dir_actions/frames/SE/dead/hero_dead_SE_f7.png
design/reference/hero_8dir_actions/frames/SE/dead/hero_dead_SE_f7.png.import
design/reference/hero_8dir_actions/frames/SE/hurt/hero_hurt_SE_f0.png
design/reference/hero_8dir_actions/frames/SE/hurt/hero_hurt_SE_f0.png.import
design/reference/hero_8dir_actions/frames/SE/hurt/hero_hurt_SE_f1.png
design/reference/hero_8dir_actions/frames/SE/hurt/hero_hurt_SE_f1.png.import
design/reference/hero_8dir_actions/frames/SE/hurt/hero_hurt_SE_f2.png
design/reference/hero_8dir_actions/frames/SE/hurt/hero_hurt_SE_f2.png.import
design/reference/hero_8dir_actions/frames/SE/hurt/hero_hurt_SE_f3.png
design/reference/hero_8dir_actions/frames/SE/hurt/hero_hurt_SE_f3.png.import
design/reference/hero_8dir_actions/frames/SE/hurt/hero_hurt_SE_f4.png
design/reference/hero_8dir_actions/frames/SE/hurt/hero_hurt_SE_f4.png.import
design/reference/hero_8dir_actions/frames/SE/hurt/hero_hurt_SE_f5.png
design/reference/hero_8dir_actions/frames/SE/hurt/hero_hurt_SE_f5.png.import
design/reference/hero_8dir_actions/frames/SE/hurt/hero_hurt_SE_f6.png
design/reference/hero_8dir_actions/frames/SE/hurt/hero_hurt_SE_f6.png.import
design/reference/hero_8dir_actions/frames/SE/hurt/hero_hurt_SE_f7.png
design/reference/hero_8dir_actions/frames/SE/hurt/hero_hurt_SE_f7.png.import
design/reference/hero_8dir_actions/frames/SE/idle/hero_idle_SE_f0.png
design/reference/hero_8dir_actions/frames/SE/idle/hero_idle_SE_f0.png.import
design/reference/hero_8dir_actions/frames/SE/idle/hero_idle_SE_f1.png
design/reference/hero_8dir_actions/frames/SE/idle/hero_idle_SE_f1.png.import
design/reference/hero_8dir_actions/frames/SE/idle/hero_idle_SE_f2.png
design/reference/hero_8dir_actions/frames/SE/idle/hero_idle_SE_f2.png.import
design/reference/hero_8dir_actions/frames/SE/idle/hero_idle_SE_f3.png
design/reference/hero_8dir_actions/frames/SE/idle/hero_idle_SE_f3.png.import
design/reference/hero_8dir_actions/frames/SE/idle/hero_idle_SE_f4.png
design/reference/hero_8dir_actions/frames/SE/idle/hero_idle_SE_f4.png.import
design/reference/hero_8dir_actions/frames/SE/idle/hero_idle_SE_f5.png
design/reference/hero_8dir_actions/frames/SE/idle/hero_idle_SE_f5.png.import
design/reference/hero_8dir_actions/frames/SE/idle/hero_idle_SE_f6.png
design/reference/hero_8dir_actions/frames/SE/idle/hero_idle_SE_f6.png.import
design/reference/hero_8dir_actions/frames/SE/idle/hero_idle_SE_f7.png
design/reference/hero_8dir_actions/frames/SE/idle/hero_idle_SE_f7.png.import
design/reference/hero_8dir_actions/frames/SW/attack/hero_attack_SW_f0.png
design/reference/hero_8dir_actions/frames/SW/attack/hero_attack_SW_f0.png.import
design/reference/hero_8dir_actions/frames/SW/attack/hero_attack_SW_f1.png
design/reference/hero_8dir_actions/frames/SW/attack/hero_attack_SW_f1.png.import
design/reference/hero_8dir_actions/frames/SW/attack/hero_attack_SW_f2.png
design/reference/hero_8dir_actions/frames/SW/attack/hero_attack_SW_f2.png.import
design/reference/hero_8dir_actions/frames/SW/attack/hero_attack_SW_f3.png
design/reference/hero_8dir_actions/frames/SW/attack/hero_attack_SW_f3.png.import
design/reference/hero_8dir_actions/frames/SW/attack/hero_attack_SW_f4.png
design/reference/hero_8dir_actions/frames/SW/attack/hero_attack_SW_f4.png.import
design/reference/hero_8dir_actions/frames/SW/attack/hero_attack_SW_f5.png
design/reference/hero_8dir_actions/frames/SW/attack/hero_attack_SW_f5.png.import
design/reference/hero_8dir_actions/frames/SW/attack/hero_attack_SW_f6.png
design/reference/hero_8dir_actions/frames/SW/attack/hero_attack_SW_f6.png.import
design/reference/hero_8dir_actions/frames/SW/attack/hero_attack_SW_f7.png
design/reference/hero_8dir_actions/frames/SW/attack/hero_attack_SW_f7.png.import
design/reference/hero_8dir_actions/frames/SW/dead/hero_dead_SW_f0.png
design/reference/hero_8dir_actions/frames/SW/dead/hero_dead_SW_f0.png.import
design/reference/hero_8dir_actions/frames/SW/dead/hero_dead_SW_f1.png
design/reference/hero_8dir_actions/frames/SW/dead/hero_dead_SW_f1.png.import
design/reference/hero_8dir_actions/frames/SW/dead/hero_dead_SW_f2.png
design/reference/hero_8dir_actions/frames/SW/dead/hero_dead_SW_f2.png.import
design/reference/hero_8dir_actions/frames/SW/dead/hero_dead_SW_f3.png
design/reference/hero_8dir_actions/frames/SW/dead/hero_dead_SW_f3.png.import
design/reference/hero_8dir_actions/frames/SW/dead/hero_dead_SW_f4.png
design/reference/hero_8dir_actions/frames/SW/dead/hero_dead_SW_f4.png.import
design/reference/hero_8dir_actions/frames/SW/dead/hero_dead_SW_f5.png
design/reference/hero_8dir_actions/frames/SW/dead/hero_dead_SW_f5.png.import
design/reference/hero_8dir_actions/frames/SW/dead/hero_dead_SW_f6.png
design/reference/hero_8dir_actions/frames/SW/dead/hero_dead_SW_f6.png.import
design/reference/hero_8dir_actions/frames/SW/dead/hero_dead_SW_f7.png
design/reference/hero_8dir_actions/frames/SW/dead/hero_dead_SW_f7.png.import
design/reference/hero_8dir_actions/frames/SW/hurt/hero_hurt_SW_f0.png
design/reference/hero_8dir_actions/frames/SW/hurt/hero_hurt_SW_f0.png.import
design/reference/hero_8dir_actions/frames/SW/hurt/hero_hurt_SW_f1.png
design/reference/hero_8dir_actions/frames/SW/hurt/hero_hurt_SW_f1.png.import
design/reference/hero_8dir_actions/frames/SW/hurt/hero_hurt_SW_f2.png
design/reference/hero_8dir_actions/frames/SW/hurt/hero_hurt_SW_f2.png.import
design/reference/hero_8dir_actions/frames/SW/hurt/hero_hurt_SW_f3.png
design/reference/hero_8dir_actions/frames/SW/hurt/hero_hurt_SW_f3.png.import
design/reference/hero_8dir_actions/frames/SW/hurt/hero_hurt_SW_f4.png
design/reference/hero_8dir_actions/frames/SW/hurt/hero_hurt_SW_f4.png.import
design/reference/hero_8dir_actions/frames/SW/hurt/hero_hurt_SW_f5.png
design/reference/hero_8dir_actions/frames/SW/hurt/hero_hurt_SW_f5.png.import
design/reference/hero_8dir_actions/frames/SW/hurt/hero_hurt_SW_f6.png
design/reference/hero_8dir_actions/frames/SW/hurt/hero_hurt_SW_f6.png.import
design/reference/hero_8dir_actions/frames/SW/hurt/hero_hurt_SW_f7.png
design/reference/hero_8dir_actions/frames/SW/hurt/hero_hurt_SW_f7.png.import
design/reference/hero_8dir_actions/frames/SW/idle/hero_idle_SW_f0.png
design/reference/hero_8dir_actions/frames/SW/idle/hero_idle_SW_f0.png.import
design/reference/hero_8dir_actions/frames/SW/idle/hero_idle_SW_f1.png
design/reference/hero_8dir_actions/frames/SW/idle/hero_idle_SW_f1.png.import
design/reference/hero_8dir_actions/frames/SW/idle/hero_idle_SW_f2.png
design/reference/hero_8dir_actions/frames/SW/idle/hero_idle_SW_f2.png.import
design/reference/hero_8dir_actions/frames/SW/idle/hero_idle_SW_f3.png
design/reference/hero_8dir_actions/frames/SW/idle/hero_idle_SW_f3.png.import
design/reference/hero_8dir_actions/frames/SW/idle/hero_idle_SW_f4.png
design/reference/hero_8dir_actions/frames/SW/idle/hero_idle_SW_f4.png.import
design/reference/hero_8dir_actions/frames/SW/idle/hero_idle_SW_f5.png
design/reference/hero_8dir_actions/frames/SW/idle/hero_idle_SW_f5.png.import
design/reference/hero_8dir_actions/frames/SW/idle/hero_idle_SW_f6.png
design/reference/hero_8dir_actions/frames/SW/idle/hero_idle_SW_f6.png.import
design/reference/hero_8dir_actions/frames/SW/idle/hero_idle_SW_f7.png
design/reference/hero_8dir_actions/frames/SW/idle/hero_idle_SW_f7.png.import
design/reference/hero_8dir_actions/frames/W/attack/hero_attack_W_f0.png
design/reference/hero_8dir_actions/frames/W/attack/hero_attack_W_f0.png.import
design/reference/hero_8dir_actions/frames/W/attack/hero_attack_W_f1.png
design/reference/hero_8dir_actions/frames/W/attack/hero_attack_W_f1.png.import
design/reference/hero_8dir_actions/frames/W/attack/hero_attack_W_f2.png
design/reference/hero_8dir_actions/frames/W/attack/hero_attack_W_f2.png.import
design/reference/hero_8dir_actions/frames/W/attack/hero_attack_W_f3.png
design/reference/hero_8dir_actions/frames/W/attack/hero_attack_W_f3.png.import
design/reference/hero_8dir_actions/frames/W/attack/hero_attack_W_f4.png
design/reference/hero_8dir_actions/frames/W/attack/hero_attack_W_f4.png.import
design/reference/hero_8dir_actions/frames/W/attack/hero_attack_W_f5.png
design/reference/hero_8dir_actions/frames/W/attack/hero_attack_W_f5.png.import
design/reference/hero_8dir_actions/frames/W/attack/hero_attack_W_f6.png
design/reference/hero_8dir_actions/frames/W/attack/hero_attack_W_f6.png.import
design/reference/hero_8dir_actions/frames/W/attack/hero_attack_W_f7.png
design/reference/hero_8dir_actions/frames/W/attack/hero_attack_W_f7.png.import
design/reference/hero_8dir_actions/frames/W/dead/hero_dead_W_f0.png
design/reference/hero_8dir_actions/frames/W/dead/hero_dead_W_f0.png.import
design/reference/hero_8dir_actions/frames/W/dead/hero_dead_W_f1.png
design/reference/hero_8dir_actions/frames/W/dead/hero_dead_W_f1.png.import
design/reference/hero_8dir_actions/frames/W/dead/hero_dead_W_f2.png
design/reference/hero_8dir_actions/frames/W/dead/hero_dead_W_f2.png.import
design/reference/hero_8dir_actions/frames/W/dead/hero_dead_W_f3.png
design/reference/hero_8dir_actions/frames/W/dead/hero_dead_W_f3.png.import
design/reference/hero_8dir_actions/frames/W/dead/hero_dead_W_f4.png
design/reference/hero_8dir_actions/frames/W/dead/hero_dead_W_f4.png.import
design/reference/hero_8dir_actions/frames/W/dead/hero_dead_W_f5.png
design/reference/hero_8dir_actions/frames/W/dead/hero_dead_W_f5.png.import
design/reference/hero_8dir_actions/frames/W/dead/hero_dead_W_f6.png
design/reference/hero_8dir_actions/frames/W/dead/hero_dead_W_f6.png.import
design/reference/hero_8dir_actions/frames/W/dead/hero_dead_W_f7.png
design/reference/hero_8dir_actions/frames/W/dead/hero_dead_W_f7.png.import
design/reference/hero_8dir_actions/frames/W/hurt/hero_hurt_W_f0.png
design/reference/hero_8dir_actions/frames/W/hurt/hero_hurt_W_f0.png.import
design/reference/hero_8dir_actions/frames/W/hurt/hero_hurt_W_f1.png
design/reference/hero_8dir_actions/frames/W/hurt/hero_hurt_W_f1.png.import
design/reference/hero_8dir_actions/frames/W/hurt/hero_hurt_W_f2.png
design/reference/hero_8dir_actions/frames/W/hurt/hero_hurt_W_f2.png.import
design/reference/hero_8dir_actions/frames/W/hurt/hero_hurt_W_f3.png
design/reference/hero_8dir_actions/frames/W/hurt/hero_hurt_W_f3.png.import
design/reference/hero_8dir_actions/frames/W/hurt/hero_hurt_W_f4.png
design/reference/hero_8dir_actions/frames/W/hurt/hero_hurt_W_f4.png.import
design/reference/hero_8dir_actions/frames/W/hurt/hero_hurt_W_f5.png
design/reference/hero_8dir_actions/frames/W/hurt/hero_hurt_W_f5.png.import
design/reference/hero_8dir_actions/frames/W/hurt/hero_hurt_W_f6.png
design/reference/hero_8dir_actions/frames/W/hurt/hero_hurt_W_f6.png.import
design/reference/hero_8dir_actions/frames/W/hurt/hero_hurt_W_f7.png
design/reference/hero_8dir_actions/frames/W/hurt/hero_hurt_W_f7.png.import
design/reference/hero_8dir_actions/frames/W/idle/hero_idle_W_f0.png
design/reference/hero_8dir_actions/frames/W/idle/hero_idle_W_f0.png.import
design/reference/hero_8dir_actions/frames/W/idle/hero_idle_W_f1.png
design/reference/hero_8dir_actions/frames/W/idle/hero_idle_W_f1.png.import
design/reference/hero_8dir_actions/frames/W/idle/hero_idle_W_f2.png
design/reference/hero_8dir_actions/frames/W/idle/hero_idle_W_f2.png.import
design/reference/hero_8dir_actions/frames/W/idle/hero_idle_W_f3.png
design/reference/hero_8dir_actions/frames/W/idle/hero_idle_W_f3.png.import
design/reference/hero_8dir_actions/frames/W/idle/hero_idle_W_f4.png
design/reference/hero_8dir_actions/frames/W/idle/hero_idle_W_f4.png.import
design/reference/hero_8dir_actions/frames/W/idle/hero_idle_W_f5.png
design/reference/hero_8dir_actions/frames/W/idle/hero_idle_W_f5.png.import
design/reference/hero_8dir_actions/frames/W/idle/hero_idle_W_f6.png
design/reference/hero_8dir_actions/frames/W/idle/hero_idle_W_f6.png.import
design/reference/hero_8dir_actions/frames/W/idle/hero_idle_W_f7.png
design/reference/hero_8dir_actions/frames/W/idle/hero_idle_W_f7.png.import
design/reference/hero_8dir_nosword/hero_8dir_nosword_40sheets_manifest.json
design/reference/hero_8dir_nosword/assets/sprites/hero_attack_nosword_E.png
design/reference/hero_8dir_nosword/assets/sprites/hero_attack_nosword_E.png.import
design/reference/hero_8dir_nosword/assets/sprites/hero_attack_nosword_N.png
design/reference/hero_8dir_nosword/assets/sprites/hero_attack_nosword_N.png.import
design/reference/hero_8dir_nosword/assets/sprites/hero_attack_nosword_NE.png
design/reference/hero_8dir_nosword/assets/sprites/hero_attack_nosword_NE.png.import
design/reference/hero_8dir_nosword/assets/sprites/hero_attack_nosword_NW.png
design/reference/hero_8dir_nosword/assets/sprites/hero_attack_nosword_NW.png.import
design/reference/hero_8dir_nosword/assets/sprites/hero_attack_nosword_S.png
design/reference/hero_8dir_nosword/assets/sprites/hero_attack_nosword_S.png.import
design/reference/hero_8dir_nosword/assets/sprites/hero_attack_nosword_SE.png
design/reference/hero_8dir_nosword/assets/sprites/hero_attack_nosword_SE.png.import
design/reference/hero_8dir_nosword/assets/sprites/hero_attack_nosword_SW.png
design/reference/hero_8dir_nosword/assets/sprites/hero_attack_nosword_SW.png.import
design/reference/hero_8dir_nosword/assets/sprites/hero_attack_nosword_W.png
design/reference/hero_8dir_nosword/assets/sprites/hero_attack_nosword_W.png.import
design/reference/hero_8dir_nosword/assets/sprites/hero_dead_nosword_E.png
design/reference/hero_8dir_nosword/assets/sprites/hero_dead_nosword_E.png.import
design/reference/hero_8dir_nosword/assets/sprites/hero_dead_nosword_N.png
design/reference/hero_8dir_nosword/assets/sprites/hero_dead_nosword_N.png.import
design/reference/hero_8dir_nosword/assets/sprites/hero_dead_nosword_NE.png
design/reference/hero_8dir_nosword/assets/sprites/hero_dead_nosword_NE.png.import
design/reference/hero_8dir_nosword/assets/sprites/hero_dead_nosword_NW.png
design/reference/hero_8dir_nosword/assets/sprites/hero_dead_nosword_NW.png.import
design/reference/hero_8dir_nosword/assets/sprites/hero_dead_nosword_S.png
design/reference/hero_8dir_nosword/assets/sprites/hero_dead_nosword_S.png.import
design/reference/hero_8dir_nosword/assets/sprites/hero_dead_nosword_SE.png
design/reference/hero_8dir_nosword/assets/sprites/hero_dead_nosword_SE.png.import
design/reference/hero_8dir_nosword/assets/sprites/hero_dead_nosword_SW.png
design/reference/hero_8dir_nosword/assets/sprites/hero_dead_nosword_SW.png.import
design/reference/hero_8dir_nosword/assets/sprites/hero_dead_nosword_W.png
design/reference/hero_8dir_nosword/assets/sprites/hero_dead_nosword_W.png.import
design/reference/hero_8dir_nosword/assets/sprites/hero_hurt_nosword_E.png
design/reference/hero_8dir_nosword/assets/sprites/hero_hurt_nosword_E.png.import
design/reference/hero_8dir_nosword/assets/sprites/hero_hurt_nosword_N.png
design/reference/hero_8dir_nosword/assets/sprites/hero_hurt_nosword_N.png.import
design/reference/hero_8dir_nosword/assets/sprites/hero_hurt_nosword_NE.png
design/reference/hero_8dir_nosword/assets/sprites/hero_hurt_nosword_NE.png.import
design/reference/hero_8dir_nosword/assets/sprites/hero_hurt_nosword_NW.png
design/reference/hero_8dir_nosword/assets/sprites/hero_hurt_nosword_NW.png.import
design/reference/hero_8dir_nosword/assets/sprites/hero_hurt_nosword_S.png
design/reference/hero_8dir_nosword/assets/sprites/hero_hurt_nosword_S.png.import
design/reference/hero_8dir_nosword/assets/sprites/hero_hurt_nosword_SE.png
design/reference/hero_8dir_nosword/assets/sprites/hero_hurt_nosword_SE.png.import
design/reference/hero_8dir_nosword/assets/sprites/hero_hurt_nosword_SW.png
design/reference/hero_8dir_nosword/assets/sprites/hero_hurt_nosword_SW.png.import
design/reference/hero_8dir_nosword/assets/sprites/hero_hurt_nosword_W.png
design/reference/hero_8dir_nosword/assets/sprites/hero_hurt_nosword_W.png.import
design/reference/hero_8dir_nosword/assets/sprites/hero_idle_nosword_E.png
design/reference/hero_8dir_nosword/assets/sprites/hero_idle_nosword_E.png.import
design/reference/hero_8dir_nosword/assets/sprites/hero_idle_nosword_N.png
design/reference/hero_8dir_nosword/assets/sprites/hero_idle_nosword_N.png.import
design/reference/hero_8dir_nosword/assets/sprites/hero_idle_nosword_NE.png
design/reference/hero_8dir_nosword/assets/sprites/hero_idle_nosword_NE.png.import
design/reference/hero_8dir_nosword/assets/sprites/hero_idle_nosword_NW.png
design/reference/hero_8dir_nosword/assets/sprites/hero_idle_nosword_NW.png.import
design/reference/hero_8dir_nosword/assets/sprites/hero_idle_nosword_S.png
design/reference/hero_8dir_nosword/assets/sprites/hero_idle_nosword_S.png.import
design/reference/hero_8dir_nosword/assets/sprites/hero_idle_nosword_SE.png
design/reference/hero_8dir_nosword/assets/sprites/hero_idle_nosword_SE.png.import
design/reference/hero_8dir_nosword/assets/sprites/hero_idle_nosword_SW.png
design/reference/hero_8dir_nosword/assets/sprites/hero_idle_nosword_SW.png.import
design/reference/hero_8dir_nosword/assets/sprites/hero_idle_nosword_W.png
design/reference/hero_8dir_nosword/assets/sprites/hero_idle_nosword_W.png.import
design/reference/hero_8dir_nosword/assets/sprites/hero_walk_nosword_E.png
design/reference/hero_8dir_nosword/assets/sprites/hero_walk_nosword_E.png.import
design/reference/hero_8dir_nosword/assets/sprites/hero_walk_nosword_N.png
design/reference/hero_8dir_nosword/assets/sprites/hero_walk_nosword_N.png.import
design/reference/hero_8dir_nosword/assets/sprites/hero_walk_nosword_NE.png
design/reference/hero_8dir_nosword/assets/sprites/hero_walk_nosword_NE.png.import
design/reference/hero_8dir_nosword/assets/sprites/hero_walk_nosword_NW.png
design/reference/hero_8dir_nosword/assets/sprites/hero_walk_nosword_NW.png.import
design/reference/hero_8dir_nosword/assets/sprites/hero_walk_nosword_S.png
design/reference/hero_8dir_nosword/assets/sprites/hero_walk_nosword_S.png.import
design/reference/hero_8dir_nosword/assets/sprites/hero_walk_nosword_SE.png
design/reference/hero_8dir_nosword/assets/sprites/hero_walk_nosword_SE.png.import
design/reference/hero_8dir_nosword/assets/sprites/hero_walk_nosword_SW.png
design/reference/hero_8dir_nosword/assets/sprites/hero_walk_nosword_SW.png.import
design/reference/hero_8dir_nosword/assets/sprites/hero_walk_nosword_W.png
design/reference/hero_8dir_nosword/assets/sprites/hero_walk_nosword_W.png.import
design/reference/hero_8dir_nosword/frames/E/attack/hero_attack_nosword_E_f0.png
design/reference/hero_8dir_nosword/frames/E/attack/hero_attack_nosword_E_f0.png.import
design/reference/hero_8dir_nosword/frames/E/attack/hero_attack_nosword_E_f1.png
design/reference/hero_8dir_nosword/frames/E/attack/hero_attack_nosword_E_f1.png.import
design/reference/hero_8dir_nosword/frames/E/attack/hero_attack_nosword_E_f2.png
design/reference/hero_8dir_nosword/frames/E/attack/hero_attack_nosword_E_f2.png.import
design/reference/hero_8dir_nosword/frames/E/attack/hero_attack_nosword_E_f3.png
design/reference/hero_8dir_nosword/frames/E/attack/hero_attack_nosword_E_f3.png.import
design/reference/hero_8dir_nosword/frames/E/attack/hero_attack_nosword_E_f4.png
design/reference/hero_8dir_nosword/frames/E/attack/hero_attack_nosword_E_f4.png.import
design/reference/hero_8dir_nosword/frames/E/attack/hero_attack_nosword_E_f5.png
design/reference/hero_8dir_nosword/frames/E/attack/hero_attack_nosword_E_f5.png.import
design/reference/hero_8dir_nosword/frames/E/attack/hero_attack_nosword_E_f6.png
design/reference/hero_8dir_nosword/frames/E/attack/hero_attack_nosword_E_f6.png.import
design/reference/hero_8dir_nosword/frames/E/attack/hero_attack_nosword_E_f7.png
design/reference/hero_8dir_nosword/frames/E/attack/hero_attack_nosword_E_f7.png.import
design/reference/hero_8dir_nosword/frames/E/dead/hero_dead_nosword_E_f0.png
design/reference/hero_8dir_nosword/frames/E/dead/hero_dead_nosword_E_f0.png.import
design/reference/hero_8dir_nosword/frames/E/dead/hero_dead_nosword_E_f1.png
design/reference/hero_8dir_nosword/frames/E/dead/hero_dead_nosword_E_f1.png.import
design/reference/hero_8dir_nosword/frames/E/dead/hero_dead_nosword_E_f2.png
design/reference/hero_8dir_nosword/frames/E/dead/hero_dead_nosword_E_f2.png.import
design/reference/hero_8dir_nosword/frames/E/dead/hero_dead_nosword_E_f3.png
design/reference/hero_8dir_nosword/frames/E/dead/hero_dead_nosword_E_f3.png.import
design/reference/hero_8dir_nosword/frames/E/dead/hero_dead_nosword_E_f4.png
design/reference/hero_8dir_nosword/frames/E/dead/hero_dead_nosword_E_f4.png.import
design/reference/hero_8dir_nosword/frames/E/dead/hero_dead_nosword_E_f5.png
design/reference/hero_8dir_nosword/frames/E/dead/hero_dead_nosword_E_f5.png.import
design/reference/hero_8dir_nosword/frames/E/dead/hero_dead_nosword_E_f6.png
design/reference/hero_8dir_nosword/frames/E/dead/hero_dead_nosword_E_f6.png.import
design/reference/hero_8dir_nosword/frames/E/dead/hero_dead_nosword_E_f7.png
design/reference/hero_8dir_nosword/frames/E/dead/hero_dead_nosword_E_f7.png.import
design/reference/hero_8dir_nosword/frames/E/hurt/hero_hurt_nosword_E_f0.png
design/reference/hero_8dir_nosword/frames/E/hurt/hero_hurt_nosword_E_f0.png.import
design/reference/hero_8dir_nosword/frames/E/hurt/hero_hurt_nosword_E_f1.png
design/reference/hero_8dir_nosword/frames/E/hurt/hero_hurt_nosword_E_f1.png.import
design/reference/hero_8dir_nosword/frames/E/hurt/hero_hurt_nosword_E_f2.png
design/reference/hero_8dir_nosword/frames/E/hurt/hero_hurt_nosword_E_f2.png.import
design/reference/hero_8dir_nosword/frames/E/hurt/hero_hurt_nosword_E_f3.png
design/reference/hero_8dir_nosword/frames/E/hurt/hero_hurt_nosword_E_f3.png.import
design/reference/hero_8dir_nosword/frames/E/hurt/hero_hurt_nosword_E_f4.png
design/reference/hero_8dir_nosword/frames/E/hurt/hero_hurt_nosword_E_f4.png.import
design/reference/hero_8dir_nosword/frames/E/hurt/hero_hurt_nosword_E_f5.png
design/reference/hero_8dir_nosword/frames/E/hurt/hero_hurt_nosword_E_f5.png.import
design/reference/hero_8dir_nosword/frames/E/hurt/hero_hurt_nosword_E_f6.png
design/reference/hero_8dir_nosword/frames/E/hurt/hero_hurt_nosword_E_f6.png.import
design/reference/hero_8dir_nosword/frames/E/hurt/hero_hurt_nosword_E_f7.png
design/reference/hero_8dir_nosword/frames/E/hurt/hero_hurt_nosword_E_f7.png.import
design/reference/hero_8dir_nosword/frames/E/idle/hero_idle_nosword_E_f0.png
design/reference/hero_8dir_nosword/frames/E/idle/hero_idle_nosword_E_f0.png.import
design/reference/hero_8dir_nosword/frames/E/idle/hero_idle_nosword_E_f1.png
design/reference/hero_8dir_nosword/frames/E/idle/hero_idle_nosword_E_f1.png.import
design/reference/hero_8dir_nosword/frames/E/idle/hero_idle_nosword_E_f2.png
design/reference/hero_8dir_nosword/frames/E/idle/hero_idle_nosword_E_f2.png.import
design/reference/hero_8dir_nosword/frames/E/idle/hero_idle_nosword_E_f3.png
design/reference/hero_8dir_nosword/frames/E/idle/hero_idle_nosword_E_f3.png.import
design/reference/hero_8dir_nosword/frames/E/idle/hero_idle_nosword_E_f4.png
design/reference/hero_8dir_nosword/frames/E/idle/hero_idle_nosword_E_f4.png.import
design/reference/hero_8dir_nosword/frames/E/idle/hero_idle_nosword_E_f5.png
design/reference/hero_8dir_nosword/frames/E/idle/hero_idle_nosword_E_f5.png.import
design/reference/hero_8dir_nosword/frames/E/idle/hero_idle_nosword_E_f6.png
design/reference/hero_8dir_nosword/frames/E/idle/hero_idle_nosword_E_f6.png.import
design/reference/hero_8dir_nosword/frames/E/idle/hero_idle_nosword_E_f7.png
design/reference/hero_8dir_nosword/frames/E/idle/hero_idle_nosword_E_f7.png.import
design/reference/hero_8dir_nosword/frames/E/walk/hero_walk_nosword_E_f0.png
design/reference/hero_8dir_nosword/frames/E/walk/hero_walk_nosword_E_f0.png.import
design/reference/hero_8dir_nosword/frames/E/walk/hero_walk_nosword_E_f1.png
design/reference/hero_8dir_nosword/frames/E/walk/hero_walk_nosword_E_f1.png.import
design/reference/hero_8dir_nosword/frames/E/walk/hero_walk_nosword_E_f2.png
design/reference/hero_8dir_nosword/frames/E/walk/hero_walk_nosword_E_f2.png.import
design/reference/hero_8dir_nosword/frames/E/walk/hero_walk_nosword_E_f3.png
design/reference/hero_8dir_nosword/frames/E/walk/hero_walk_nosword_E_f3.png.import
design/reference/hero_8dir_nosword/frames/E/walk/hero_walk_nosword_E_f4.png
design/reference/hero_8dir_nosword/frames/E/walk/hero_walk_nosword_E_f4.png.import
design/reference/hero_8dir_nosword/frames/E/walk/hero_walk_nosword_E_f5.png
design/reference/hero_8dir_nosword/frames/E/walk/hero_walk_nosword_E_f5.png.import
design/reference/hero_8dir_nosword/frames/E/walk/hero_walk_nosword_E_f6.png
design/reference/hero_8dir_nosword/frames/E/walk/hero_walk_nosword_E_f6.png.import
design/reference/hero_8dir_nosword/frames/E/walk/hero_walk_nosword_E_f7.png
design/reference/hero_8dir_nosword/frames/E/walk/hero_walk_nosword_E_f7.png.import
design/reference/hero_8dir_nosword/frames/N/attack/hero_attack_nosword_N_f0.png
design/reference/hero_8dir_nosword/frames/N/attack/hero_attack_nosword_N_f0.png.import
design/reference/hero_8dir_nosword/frames/N/attack/hero_attack_nosword_N_f1.png
design/reference/hero_8dir_nosword/frames/N/attack/hero_attack_nosword_N_f1.png.import
design/reference/hero_8dir_nosword/frames/N/attack/hero_attack_nosword_N_f2.png
design/reference/hero_8dir_nosword/frames/N/attack/hero_attack_nosword_N_f2.png.import
design/reference/hero_8dir_nosword/frames/N/attack/hero_attack_nosword_N_f3.png
design/reference/hero_8dir_nosword/frames/N/attack/hero_attack_nosword_N_f3.png.import
design/reference/hero_8dir_nosword/frames/N/attack/hero_attack_nosword_N_f4.png
design/reference/hero_8dir_nosword/frames/N/attack/hero_attack_nosword_N_f4.png.import
design/reference/hero_8dir_nosword/frames/N/attack/hero_attack_nosword_N_f5.png
design/reference/hero_8dir_nosword/frames/N/attack/hero_attack_nosword_N_f5.png.import
design/reference/hero_8dir_nosword/frames/N/attack/hero_attack_nosword_N_f6.png
design/reference/hero_8dir_nosword/frames/N/attack/hero_attack_nosword_N_f6.png.import
design/reference/hero_8dir_nosword/frames/N/attack/hero_attack_nosword_N_f7.png
design/reference/hero_8dir_nosword/frames/N/attack/hero_attack_nosword_N_f7.png.import
design/reference/hero_8dir_nosword/frames/N/dead/hero_dead_nosword_N_f0.png
design/reference/hero_8dir_nosword/frames/N/dead/hero_dead_nosword_N_f0.png.import
design/reference/hero_8dir_nosword/frames/N/dead/hero_dead_nosword_N_f1.png
design/reference/hero_8dir_nosword/frames/N/dead/hero_dead_nosword_N_f1.png.import
design/reference/hero_8dir_nosword/frames/N/dead/hero_dead_nosword_N_f2.png
design/reference/hero_8dir_nosword/frames/N/dead/hero_dead_nosword_N_f2.png.import
design/reference/hero_8dir_nosword/frames/N/dead/hero_dead_nosword_N_f3.png
design/reference/hero_8dir_nosword/frames/N/dead/hero_dead_nosword_N_f3.png.import
design/reference/hero_8dir_nosword/frames/N/dead/hero_dead_nosword_N_f4.png
design/reference/hero_8dir_nosword/frames/N/dead/hero_dead_nosword_N_f4.png.import
design/reference/hero_8dir_nosword/frames/N/dead/hero_dead_nosword_N_f5.png
design/reference/hero_8dir_nosword/frames/N/dead/hero_dead_nosword_N_f5.png.import
design/reference/hero_8dir_nosword/frames/N/dead/hero_dead_nosword_N_f6.png
design/reference/hero_8dir_nosword/frames/N/dead/hero_dead_nosword_N_f6.png.import
design/reference/hero_8dir_nosword/frames/N/dead/hero_dead_nosword_N_f7.png
design/reference/hero_8dir_nosword/frames/N/dead/hero_dead_nosword_N_f7.png.import
design/reference/hero_8dir_nosword/frames/N/hurt/hero_hurt_nosword_N_f0.png
design/reference/hero_8dir_nosword/frames/N/hurt/hero_hurt_nosword_N_f0.png.import
design/reference/hero_8dir_nosword/frames/N/hurt/hero_hurt_nosword_N_f1.png
design/reference/hero_8dir_nosword/frames/N/hurt/hero_hurt_nosword_N_f1.png.import
design/reference/hero_8dir_nosword/frames/N/hurt/hero_hurt_nosword_N_f2.png
design/reference/hero_8dir_nosword/frames/N/hurt/hero_hurt_nosword_N_f2.png.import
design/reference/hero_8dir_nosword/frames/N/hurt/hero_hurt_nosword_N_f3.png
design/reference/hero_8dir_nosword/frames/N/hurt/hero_hurt_nosword_N_f3.png.import
design/reference/hero_8dir_nosword/frames/N/hurt/hero_hurt_nosword_N_f4.png
design/reference/hero_8dir_nosword/frames/N/hurt/hero_hurt_nosword_N_f4.png.import
design/reference/hero_8dir_nosword/frames/N/hurt/hero_hurt_nosword_N_f5.png
design/reference/hero_8dir_nosword/frames/N/hurt/hero_hurt_nosword_N_f5.png.import
design/reference/hero_8dir_nosword/frames/N/hurt/hero_hurt_nosword_N_f6.png
design/reference/hero_8dir_nosword/frames/N/hurt/hero_hurt_nosword_N_f6.png.import
design/reference/hero_8dir_nosword/frames/N/hurt/hero_hurt_nosword_N_f7.png
design/reference/hero_8dir_nosword/frames/N/hurt/hero_hurt_nosword_N_f7.png.import
design/reference/hero_8dir_nosword/frames/N/idle/hero_idle_nosword_N_f0.png
design/reference/hero_8dir_nosword/frames/N/idle/hero_idle_nosword_N_f0.png.import
design/reference/hero_8dir_nosword/frames/N/idle/hero_idle_nosword_N_f1.png
design/reference/hero_8dir_nosword/frames/N/idle/hero_idle_nosword_N_f1.png.import
design/reference/hero_8dir_nosword/frames/N/idle/hero_idle_nosword_N_f2.png
design/reference/hero_8dir_nosword/frames/N/idle/hero_idle_nosword_N_f2.png.import
design/reference/hero_8dir_nosword/frames/N/idle/hero_idle_nosword_N_f3.png
design/reference/hero_8dir_nosword/frames/N/idle/hero_idle_nosword_N_f3.png.import
design/reference/hero_8dir_nosword/frames/N/idle/hero_idle_nosword_N_f4.png
design/reference/hero_8dir_nosword/frames/N/idle/hero_idle_nosword_N_f4.png.import
design/reference/hero_8dir_nosword/frames/N/idle/hero_idle_nosword_N_f5.png
design/reference/hero_8dir_nosword/frames/N/idle/hero_idle_nosword_N_f5.png.import
design/reference/hero_8dir_nosword/frames/N/idle/hero_idle_nosword_N_f6.png
design/reference/hero_8dir_nosword/frames/N/idle/hero_idle_nosword_N_f6.png.import
design/reference/hero_8dir_nosword/frames/N/idle/hero_idle_nosword_N_f7.png
design/reference/hero_8dir_nosword/frames/N/idle/hero_idle_nosword_N_f7.png.import
design/reference/hero_8dir_nosword/frames/N/walk/hero_walk_nosword_N_f0.png
design/reference/hero_8dir_nosword/frames/N/walk/hero_walk_nosword_N_f0.png.import
design/reference/hero_8dir_nosword/frames/N/walk/hero_walk_nosword_N_f1.png
design/reference/hero_8dir_nosword/frames/N/walk/hero_walk_nosword_N_f1.png.import
design/reference/hero_8dir_nosword/frames/N/walk/hero_walk_nosword_N_f2.png
design/reference/hero_8dir_nosword/frames/N/walk/hero_walk_nosword_N_f2.png.import
design/reference/hero_8dir_nosword/frames/N/walk/hero_walk_nosword_N_f3.png
design/reference/hero_8dir_nosword/frames/N/walk/hero_walk_nosword_N_f3.png.import
design/reference/hero_8dir_nosword/frames/N/walk/hero_walk_nosword_N_f4.png
design/reference/hero_8dir_nosword/frames/N/walk/hero_walk_nosword_N_f4.png.import
design/reference/hero_8dir_nosword/frames/N/walk/hero_walk_nosword_N_f5.png
design/reference/hero_8dir_nosword/frames/N/walk/hero_walk_nosword_N_f5.png.import
design/reference/hero_8dir_nosword/frames/N/walk/hero_walk_nosword_N_f6.png
design/reference/hero_8dir_nosword/frames/N/walk/hero_walk_nosword_N_f6.png.import
design/reference/hero_8dir_nosword/frames/N/walk/hero_walk_nosword_N_f7.png
design/reference/hero_8dir_nosword/frames/N/walk/hero_walk_nosword_N_f7.png.import
design/reference/hero_8dir_nosword/frames/NE/attack/hero_attack_nosword_NE_f0.png
design/reference/hero_8dir_nosword/frames/NE/attack/hero_attack_nosword_NE_f0.png.import
design/reference/hero_8dir_nosword/frames/NE/attack/hero_attack_nosword_NE_f1.png
design/reference/hero_8dir_nosword/frames/NE/attack/hero_attack_nosword_NE_f1.png.import
design/reference/hero_8dir_nosword/frames/NE/attack/hero_attack_nosword_NE_f2.png
design/reference/hero_8dir_nosword/frames/NE/attack/hero_attack_nosword_NE_f2.png.import
design/reference/hero_8dir_nosword/frames/NE/attack/hero_attack_nosword_NE_f3.png
design/reference/hero_8dir_nosword/frames/NE/attack/hero_attack_nosword_NE_f3.png.import
design/reference/hero_8dir_nosword/frames/NE/attack/hero_attack_nosword_NE_f4.png
design/reference/hero_8dir_nosword/frames/NE/attack/hero_attack_nosword_NE_f4.png.import
design/reference/hero_8dir_nosword/frames/NE/attack/hero_attack_nosword_NE_f5.png
design/reference/hero_8dir_nosword/frames/NE/attack/hero_attack_nosword_NE_f5.png.import
design/reference/hero_8dir_nosword/frames/NE/attack/hero_attack_nosword_NE_f6.png
design/reference/hero_8dir_nosword/frames/NE/attack/hero_attack_nosword_NE_f6.png.import
design/reference/hero_8dir_nosword/frames/NE/attack/hero_attack_nosword_NE_f7.png
design/reference/hero_8dir_nosword/frames/NE/attack/hero_attack_nosword_NE_f7.png.import
design/reference/hero_8dir_nosword/frames/NE/dead/hero_dead_nosword_NE_f0.png
design/reference/hero_8dir_nosword/frames/NE/dead/hero_dead_nosword_NE_f0.png.import
design/reference/hero_8dir_nosword/frames/NE/dead/hero_dead_nosword_NE_f1.png
design/reference/hero_8dir_nosword/frames/NE/dead/hero_dead_nosword_NE_f1.png.import
design/reference/hero_8dir_nosword/frames/NE/dead/hero_dead_nosword_NE_f2.png
design/reference/hero_8dir_nosword/frames/NE/dead/hero_dead_nosword_NE_f2.png.import
design/reference/hero_8dir_nosword/frames/NE/dead/hero_dead_nosword_NE_f3.png
design/reference/hero_8dir_nosword/frames/NE/dead/hero_dead_nosword_NE_f3.png.import
design/reference/hero_8dir_nosword/frames/NE/dead/hero_dead_nosword_NE_f4.png
design/reference/hero_8dir_nosword/frames/NE/dead/hero_dead_nosword_NE_f4.png.import
design/reference/hero_8dir_nosword/frames/NE/dead/hero_dead_nosword_NE_f5.png
design/reference/hero_8dir_nosword/frames/NE/dead/hero_dead_nosword_NE_f5.png.import
design/reference/hero_8dir_nosword/frames/NE/dead/hero_dead_nosword_NE_f6.png
design/reference/hero_8dir_nosword/frames/NE/dead/hero_dead_nosword_NE_f6.png.import
design/reference/hero_8dir_nosword/frames/NE/dead/hero_dead_nosword_NE_f7.png
design/reference/hero_8dir_nosword/frames/NE/dead/hero_dead_nosword_NE_f7.png.import
design/reference/hero_8dir_nosword/frames/NE/hurt/hero_hurt_nosword_NE_f0.png
design/reference/hero_8dir_nosword/frames/NE/hurt/hero_hurt_nosword_NE_f0.png.import
design/reference/hero_8dir_nosword/frames/NE/hurt/hero_hurt_nosword_NE_f1.png
design/reference/hero_8dir_nosword/frames/NE/hurt/hero_hurt_nosword_NE_f1.png.import
design/reference/hero_8dir_nosword/frames/NE/hurt/hero_hurt_nosword_NE_f2.png
design/reference/hero_8dir_nosword/frames/NE/hurt/hero_hurt_nosword_NE_f2.png.import
design/reference/hero_8dir_nosword/frames/NE/hurt/hero_hurt_nosword_NE_f3.png
design/reference/hero_8dir_nosword/frames/NE/hurt/hero_hurt_nosword_NE_f3.png.import
design/reference/hero_8dir_nosword/frames/NE/hurt/hero_hurt_nosword_NE_f4.png
design/reference/hero_8dir_nosword/frames/NE/hurt/hero_hurt_nosword_NE_f4.png.import
design/reference/hero_8dir_nosword/frames/NE/hurt/hero_hurt_nosword_NE_f5.png
design/reference/hero_8dir_nosword/frames/NE/hurt/hero_hurt_nosword_NE_f5.png.import
design/reference/hero_8dir_nosword/frames/NE/hurt/hero_hurt_nosword_NE_f6.png
design/reference/hero_8dir_nosword/frames/NE/hurt/hero_hurt_nosword_NE_f6.png.import
design/reference/hero_8dir_nosword/frames/NE/hurt/hero_hurt_nosword_NE_f7.png
design/reference/hero_8dir_nosword/frames/NE/hurt/hero_hurt_nosword_NE_f7.png.import
design/reference/hero_8dir_nosword/frames/NE/idle/hero_idle_nosword_NE_f0.png
design/reference/hero_8dir_nosword/frames/NE/idle/hero_idle_nosword_NE_f0.png.import
design/reference/hero_8dir_nosword/frames/NE/idle/hero_idle_nosword_NE_f1.png
design/reference/hero_8dir_nosword/frames/NE/idle/hero_idle_nosword_NE_f1.png.import
design/reference/hero_8dir_nosword/frames/NE/idle/hero_idle_nosword_NE_f2.png
design/reference/hero_8dir_nosword/frames/NE/idle/hero_idle_nosword_NE_f2.png.import
design/reference/hero_8dir_nosword/frames/NE/idle/hero_idle_nosword_NE_f3.png
design/reference/hero_8dir_nosword/frames/NE/idle/hero_idle_nosword_NE_f3.png.import
design/reference/hero_8dir_nosword/frames/NE/idle/hero_idle_nosword_NE_f4.png
design/reference/hero_8dir_nosword/frames/NE/idle/hero_idle_nosword_NE_f4.png.import
design/reference/hero_8dir_nosword/frames/NE/idle/hero_idle_nosword_NE_f5.png
design/reference/hero_8dir_nosword/frames/NE/idle/hero_idle_nosword_NE_f5.png.import
design/reference/hero_8dir_nosword/frames/NE/idle/hero_idle_nosword_NE_f6.png
design/reference/hero_8dir_nosword/frames/NE/idle/hero_idle_nosword_NE_f6.png.import
design/reference/hero_8dir_nosword/frames/NE/idle/hero_idle_nosword_NE_f7.png
design/reference/hero_8dir_nosword/frames/NE/idle/hero_idle_nosword_NE_f7.png.import
design/reference/hero_8dir_nosword/frames/NE/walk/hero_walk_nosword_NE_f0.png
design/reference/hero_8dir_nosword/frames/NE/walk/hero_walk_nosword_NE_f0.png.import
design/reference/hero_8dir_nosword/frames/NE/walk/hero_walk_nosword_NE_f1.png
design/reference/hero_8dir_nosword/frames/NE/walk/hero_walk_nosword_NE_f1.png.import
design/reference/hero_8dir_nosword/frames/NE/walk/hero_walk_nosword_NE_f2.png
design/reference/hero_8dir_nosword/frames/NE/walk/hero_walk_nosword_NE_f2.png.import
design/reference/hero_8dir_nosword/frames/NE/walk/hero_walk_nosword_NE_f3.png
design/reference/hero_8dir_nosword/frames/NE/walk/hero_walk_nosword_NE_f3.png.import
design/reference/hero_8dir_nosword/frames/NE/walk/hero_walk_nosword_NE_f4.png
design/reference/hero_8dir_nosword/frames/NE/walk/hero_walk_nosword_NE_f4.png.import
design/reference/hero_8dir_nosword/frames/NE/walk/hero_walk_nosword_NE_f5.png
design/reference/hero_8dir_nosword/frames/NE/walk/hero_walk_nosword_NE_f5.png.import
design/reference/hero_8dir_nosword/frames/NE/walk/hero_walk_nosword_NE_f6.png
design/reference/hero_8dir_nosword/frames/NE/walk/hero_walk_nosword_NE_f6.png.import
design/reference/hero_8dir_nosword/frames/NE/walk/hero_walk_nosword_NE_f7.png
design/reference/hero_8dir_nosword/frames/NE/walk/hero_walk_nosword_NE_f7.png.import
design/reference/hero_8dir_nosword/frames/NW/attack/hero_attack_nosword_NW_f0.png
design/reference/hero_8dir_nosword/frames/NW/attack/hero_attack_nosword_NW_f0.png.import
design/reference/hero_8dir_nosword/frames/NW/attack/hero_attack_nosword_NW_f1.png
design/reference/hero_8dir_nosword/frames/NW/attack/hero_attack_nosword_NW_f1.png.import
design/reference/hero_8dir_nosword/frames/NW/attack/hero_attack_nosword_NW_f2.png
design/reference/hero_8dir_nosword/frames/NW/attack/hero_attack_nosword_NW_f2.png.import
design/reference/hero_8dir_nosword/frames/NW/attack/hero_attack_nosword_NW_f3.png
design/reference/hero_8dir_nosword/frames/NW/attack/hero_attack_nosword_NW_f3.png.import
design/reference/hero_8dir_nosword/frames/NW/attack/hero_attack_nosword_NW_f4.png
design/reference/hero_8dir_nosword/frames/NW/attack/hero_attack_nosword_NW_f4.png.import
design/reference/hero_8dir_nosword/frames/NW/attack/hero_attack_nosword_NW_f5.png
design/reference/hero_8dir_nosword/frames/NW/attack/hero_attack_nosword_NW_f5.png.import
design/reference/hero_8dir_nosword/frames/NW/attack/hero_attack_nosword_NW_f6.png
design/reference/hero_8dir_nosword/frames/NW/attack/hero_attack_nosword_NW_f6.png.import
design/reference/hero_8dir_nosword/frames/NW/attack/hero_attack_nosword_NW_f7.png
design/reference/hero_8dir_nosword/frames/NW/attack/hero_attack_nosword_NW_f7.png.import
design/reference/hero_8dir_nosword/frames/NW/dead/hero_dead_nosword_NW_f0.png
design/reference/hero_8dir_nosword/frames/NW/dead/hero_dead_nosword_NW_f0.png.import
design/reference/hero_8dir_nosword/frames/NW/dead/hero_dead_nosword_NW_f1.png
design/reference/hero_8dir_nosword/frames/NW/dead/hero_dead_nosword_NW_f1.png.import
design/reference/hero_8dir_nosword/frames/NW/dead/hero_dead_nosword_NW_f2.png
design/reference/hero_8dir_nosword/frames/NW/dead/hero_dead_nosword_NW_f2.png.import
design/reference/hero_8dir_nosword/frames/NW/dead/hero_dead_nosword_NW_f3.png
design/reference/hero_8dir_nosword/frames/NW/dead/hero_dead_nosword_NW_f3.png.import
design/reference/hero_8dir_nosword/frames/NW/dead/hero_dead_nosword_NW_f4.png
design/reference/hero_8dir_nosword/frames/NW/dead/hero_dead_nosword_NW_f4.png.import
design/reference/hero_8dir_nosword/frames/NW/dead/hero_dead_nosword_NW_f5.png
design/reference/hero_8dir_nosword/frames/NW/dead/hero_dead_nosword_NW_f5.png.import
design/reference/hero_8dir_nosword/frames/NW/dead/hero_dead_nosword_NW_f6.png
design/reference/hero_8dir_nosword/frames/NW/dead/hero_dead_nosword_NW_f6.png.import
design/reference/hero_8dir_nosword/frames/NW/dead/hero_dead_nosword_NW_f7.png
design/reference/hero_8dir_nosword/frames/NW/dead/hero_dead_nosword_NW_f7.png.import
design/reference/hero_8dir_nosword/frames/NW/hurt/hero_hurt_nosword_NW_f0.png
design/reference/hero_8dir_nosword/frames/NW/hurt/hero_hurt_nosword_NW_f0.png.import
design/reference/hero_8dir_nosword/frames/NW/hurt/hero_hurt_nosword_NW_f1.png
design/reference/hero_8dir_nosword/frames/NW/hurt/hero_hurt_nosword_NW_f1.png.import
design/reference/hero_8dir_nosword/frames/NW/hurt/hero_hurt_nosword_NW_f2.png
design/reference/hero_8dir_nosword/frames/NW/hurt/hero_hurt_nosword_NW_f2.png.import
design/reference/hero_8dir_nosword/frames/NW/hurt/hero_hurt_nosword_NW_f3.png
design/reference/hero_8dir_nosword/frames/NW/hurt/hero_hurt_nosword_NW_f3.png.import
design/reference/hero_8dir_nosword/frames/NW/hurt/hero_hurt_nosword_NW_f4.png
design/reference/hero_8dir_nosword/frames/NW/hurt/hero_hurt_nosword_NW_f4.png.import
design/reference/hero_8dir_nosword/frames/NW/hurt/hero_hurt_nosword_NW_f5.png
design/reference/hero_8dir_nosword/frames/NW/hurt/hero_hurt_nosword_NW_f5.png.import
design/reference/hero_8dir_nosword/frames/NW/hurt/hero_hurt_nosword_NW_f6.png
design/reference/hero_8dir_nosword/frames/NW/hurt/hero_hurt_nosword_NW_f6.png.import
design/reference/hero_8dir_nosword/frames/NW/hurt/hero_hurt_nosword_NW_f7.png
design/reference/hero_8dir_nosword/frames/NW/hurt/hero_hurt_nosword_NW_f7.png.import
design/reference/hero_8dir_nosword/frames/NW/idle/hero_idle_nosword_NW_f0.png
design/reference/hero_8dir_nosword/frames/NW/idle/hero_idle_nosword_NW_f0.png.import
design/reference/hero_8dir_nosword/frames/NW/idle/hero_idle_nosword_NW_f1.png
design/reference/hero_8dir_nosword/frames/NW/idle/hero_idle_nosword_NW_f1.png.import
design/reference/hero_8dir_nosword/frames/NW/idle/hero_idle_nosword_NW_f2.png
design/reference/hero_8dir_nosword/frames/NW/idle/hero_idle_nosword_NW_f2.png.import
design/reference/hero_8dir_nosword/frames/NW/idle/hero_idle_nosword_NW_f3.png
design/reference/hero_8dir_nosword/frames/NW/idle/hero_idle_nosword_NW_f3.png.import
design/reference/hero_8dir_nosword/frames/NW/idle/hero_idle_nosword_NW_f4.png
design/reference/hero_8dir_nosword/frames/NW/idle/hero_idle_nosword_NW_f4.png.import
design/reference/hero_8dir_nosword/frames/NW/idle/hero_idle_nosword_NW_f5.png
design/reference/hero_8dir_nosword/frames/NW/idle/hero_idle_nosword_NW_f5.png.import
design/reference/hero_8dir_nosword/frames/NW/idle/hero_idle_nosword_NW_f6.png
design/reference/hero_8dir_nosword/frames/NW/idle/hero_idle_nosword_NW_f6.png.import
design/reference/hero_8dir_nosword/frames/NW/idle/hero_idle_nosword_NW_f7.png
design/reference/hero_8dir_nosword/frames/NW/idle/hero_idle_nosword_NW_f7.png.import
design/reference/hero_8dir_nosword/frames/NW/walk/hero_walk_nosword_NW_f0.png
design/reference/hero_8dir_nosword/frames/NW/walk/hero_walk_nosword_NW_f0.png.import
design/reference/hero_8dir_nosword/frames/NW/walk/hero_walk_nosword_NW_f1.png
design/reference/hero_8dir_nosword/frames/NW/walk/hero_walk_nosword_NW_f1.png.import
design/reference/hero_8dir_nosword/frames/NW/walk/hero_walk_nosword_NW_f2.png
design/reference/hero_8dir_nosword/frames/NW/walk/hero_walk_nosword_NW_f2.png.import
design/reference/hero_8dir_nosword/frames/NW/walk/hero_walk_nosword_NW_f3.png
design/reference/hero_8dir_nosword/frames/NW/walk/hero_walk_nosword_NW_f3.png.import
design/reference/hero_8dir_nosword/frames/NW/walk/hero_walk_nosword_NW_f4.png
design/reference/hero_8dir_nosword/frames/NW/walk/hero_walk_nosword_NW_f4.png.import
design/reference/hero_8dir_nosword/frames/NW/walk/hero_walk_nosword_NW_f5.png
design/reference/hero_8dir_nosword/frames/NW/walk/hero_walk_nosword_NW_f5.png.import
design/reference/hero_8dir_nosword/frames/NW/walk/hero_walk_nosword_NW_f6.png
design/reference/hero_8dir_nosword/frames/NW/walk/hero_walk_nosword_NW_f6.png.import
design/reference/hero_8dir_nosword/frames/NW/walk/hero_walk_nosword_NW_f7.png
design/reference/hero_8dir_nosword/frames/NW/walk/hero_walk_nosword_NW_f7.png.import
design/reference/hero_8dir_nosword/frames/S/attack/hero_attack_nosword_S_f0.png
design/reference/hero_8dir_nosword/frames/S/attack/hero_attack_nosword_S_f0.png.import
design/reference/hero_8dir_nosword/frames/S/attack/hero_attack_nosword_S_f1.png
design/reference/hero_8dir_nosword/frames/S/attack/hero_attack_nosword_S_f1.png.import
design/reference/hero_8dir_nosword/frames/S/attack/hero_attack_nosword_S_f2.png
design/reference/hero_8dir_nosword/frames/S/attack/hero_attack_nosword_S_f2.png.import
design/reference/hero_8dir_nosword/frames/S/attack/hero_attack_nosword_S_f3.png
design/reference/hero_8dir_nosword/frames/S/attack/hero_attack_nosword_S_f3.png.import
design/reference/hero_8dir_nosword/frames/S/attack/hero_attack_nosword_S_f4.png
design/reference/hero_8dir_nosword/frames/S/attack/hero_attack_nosword_S_f4.png.import
design/reference/hero_8dir_nosword/frames/S/attack/hero_attack_nosword_S_f5.png
design/reference/hero_8dir_nosword/frames/S/attack/hero_attack_nosword_S_f5.png.import
design/reference/hero_8dir_nosword/frames/S/attack/hero_attack_nosword_S_f6.png
design/reference/hero_8dir_nosword/frames/S/attack/hero_attack_nosword_S_f6.png.import
design/reference/hero_8dir_nosword/frames/S/attack/hero_attack_nosword_S_f7.png
design/reference/hero_8dir_nosword/frames/S/attack/hero_attack_nosword_S_f7.png.import
design/reference/hero_8dir_nosword/frames/S/dead/hero_dead_nosword_S_f0.png
design/reference/hero_8dir_nosword/frames/S/dead/hero_dead_nosword_S_f0.png.import
design/reference/hero_8dir_nosword/frames/S/dead/hero_dead_nosword_S_f1.png
design/reference/hero_8dir_nosword/frames/S/dead/hero_dead_nosword_S_f1.png.import
design/reference/hero_8dir_nosword/frames/S/dead/hero_dead_nosword_S_f2.png
design/reference/hero_8dir_nosword/frames/S/dead/hero_dead_nosword_S_f2.png.import
design/reference/hero_8dir_nosword/frames/S/dead/hero_dead_nosword_S_f3.png
design/reference/hero_8dir_nosword/frames/S/dead/hero_dead_nosword_S_f3.png.import
design/reference/hero_8dir_nosword/frames/S/dead/hero_dead_nosword_S_f4.png
design/reference/hero_8dir_nosword/frames/S/dead/hero_dead_nosword_S_f4.png.import
design/reference/hero_8dir_nosword/frames/S/dead/hero_dead_nosword_S_f5.png
design/reference/hero_8dir_nosword/frames/S/dead/hero_dead_nosword_S_f5.png.import
design/reference/hero_8dir_nosword/frames/S/dead/hero_dead_nosword_S_f6.png
design/reference/hero_8dir_nosword/frames/S/dead/hero_dead_nosword_S_f6.png.import
design/reference/hero_8dir_nosword/frames/S/dead/hero_dead_nosword_S_f7.png
design/reference/hero_8dir_nosword/frames/S/dead/hero_dead_nosword_S_f7.png.import
design/reference/hero_8dir_nosword/frames/S/hurt/hero_hurt_nosword_S_f0.png
design/reference/hero_8dir_nosword/frames/S/hurt/hero_hurt_nosword_S_f0.png.import
design/reference/hero_8dir_nosword/frames/S/hurt/hero_hurt_nosword_S_f1.png
design/reference/hero_8dir_nosword/frames/S/hurt/hero_hurt_nosword_S_f1.png.import
design/reference/hero_8dir_nosword/frames/S/hurt/hero_hurt_nosword_S_f2.png
design/reference/hero_8dir_nosword/frames/S/hurt/hero_hurt_nosword_S_f2.png.import
design/reference/hero_8dir_nosword/frames/S/hurt/hero_hurt_nosword_S_f3.png
design/reference/hero_8dir_nosword/frames/S/hurt/hero_hurt_nosword_S_f3.png.import
design/reference/hero_8dir_nosword/frames/S/hurt/hero_hurt_nosword_S_f4.png
design/reference/hero_8dir_nosword/frames/S/hurt/hero_hurt_nosword_S_f4.png.import
design/reference/hero_8dir_nosword/frames/S/hurt/hero_hurt_nosword_S_f5.png
design/reference/hero_8dir_nosword/frames/S/hurt/hero_hurt_nosword_S_f5.png.import
design/reference/hero_8dir_nosword/frames/S/hurt/hero_hurt_nosword_S_f6.png
design/reference/hero_8dir_nosword/frames/S/hurt/hero_hurt_nosword_S_f6.png.import
design/reference/hero_8dir_nosword/frames/S/hurt/hero_hurt_nosword_S_f7.png
design/reference/hero_8dir_nosword/frames/S/hurt/hero_hurt_nosword_S_f7.png.import
design/reference/hero_8dir_nosword/frames/S/idle/hero_idle_nosword_S_f0.png
design/reference/hero_8dir_nosword/frames/S/idle/hero_idle_nosword_S_f0.png.import
design/reference/hero_8dir_nosword/frames/S/idle/hero_idle_nosword_S_f1.png
design/reference/hero_8dir_nosword/frames/S/idle/hero_idle_nosword_S_f1.png.import
design/reference/hero_8dir_nosword/frames/S/idle/hero_idle_nosword_S_f2.png
design/reference/hero_8dir_nosword/frames/S/idle/hero_idle_nosword_S_f2.png.import
design/reference/hero_8dir_nosword/frames/S/idle/hero_idle_nosword_S_f3.png
design/reference/hero_8dir_nosword/frames/S/idle/hero_idle_nosword_S_f3.png.import
design/reference/hero_8dir_nosword/frames/S/idle/hero_idle_nosword_S_f4.png
design/reference/hero_8dir_nosword/frames/S/idle/hero_idle_nosword_S_f4.png.import
design/reference/hero_8dir_nosword/frames/S/idle/hero_idle_nosword_S_f5.png
design/reference/hero_8dir_nosword/frames/S/idle/hero_idle_nosword_S_f5.png.import
design/reference/hero_8dir_nosword/frames/S/idle/hero_idle_nosword_S_f6.png
design/reference/hero_8dir_nosword/frames/S/idle/hero_idle_nosword_S_f6.png.import
design/reference/hero_8dir_nosword/frames/S/idle/hero_idle_nosword_S_f7.png
design/reference/hero_8dir_nosword/frames/S/idle/hero_idle_nosword_S_f7.png.import
design/reference/hero_8dir_nosword/frames/S/walk/hero_walk_nosword_S_f0.png
design/reference/hero_8dir_nosword/frames/S/walk/hero_walk_nosword_S_f0.png.import
design/reference/hero_8dir_nosword/frames/S/walk/hero_walk_nosword_S_f1.png
design/reference/hero_8dir_nosword/frames/S/walk/hero_walk_nosword_S_f1.png.import
design/reference/hero_8dir_nosword/frames/S/walk/hero_walk_nosword_S_f2.png
design/reference/hero_8dir_nosword/frames/S/walk/hero_walk_nosword_S_f2.png.import
design/reference/hero_8dir_nosword/frames/S/walk/hero_walk_nosword_S_f3.png
design/reference/hero_8dir_nosword/frames/S/walk/hero_walk_nosword_S_f3.png.import
design/reference/hero_8dir_nosword/frames/S/walk/hero_walk_nosword_S_f4.png
design/reference/hero_8dir_nosword/frames/S/walk/hero_walk_nosword_S_f4.png.import
design/reference/hero_8dir_nosword/frames/S/walk/hero_walk_nosword_S_f5.png
design/reference/hero_8dir_nosword/frames/S/walk/hero_walk_nosword_S_f5.png.import
design/reference/hero_8dir_nosword/frames/S/walk/hero_walk_nosword_S_f6.png
design/reference/hero_8dir_nosword/frames/S/walk/hero_walk_nosword_S_f6.png.import
design/reference/hero_8dir_nosword/frames/S/walk/hero_walk_nosword_S_f7.png
design/reference/hero_8dir_nosword/frames/S/walk/hero_walk_nosword_S_f7.png.import
design/reference/hero_8dir_nosword/frames/SE/attack/hero_attack_nosword_SE_f0.png
design/reference/hero_8dir_nosword/frames/SE/attack/hero_attack_nosword_SE_f0.png.import
design/reference/hero_8dir_nosword/frames/SE/attack/hero_attack_nosword_SE_f1.png
design/reference/hero_8dir_nosword/frames/SE/attack/hero_attack_nosword_SE_f1.png.import
design/reference/hero_8dir_nosword/frames/SE/attack/hero_attack_nosword_SE_f2.png
design/reference/hero_8dir_nosword/frames/SE/attack/hero_attack_nosword_SE_f2.png.import
design/reference/hero_8dir_nosword/frames/SE/attack/hero_attack_nosword_SE_f3.png
design/reference/hero_8dir_nosword/frames/SE/attack/hero_attack_nosword_SE_f3.png.import
design/reference/hero_8dir_nosword/frames/SE/attack/hero_attack_nosword_SE_f4.png
design/reference/hero_8dir_nosword/frames/SE/attack/hero_attack_nosword_SE_f4.png.import
design/reference/hero_8dir_nosword/frames/SE/attack/hero_attack_nosword_SE_f5.png
design/reference/hero_8dir_nosword/frames/SE/attack/hero_attack_nosword_SE_f5.png.import
design/reference/hero_8dir_nosword/frames/SE/attack/hero_attack_nosword_SE_f6.png
design/reference/hero_8dir_nosword/frames/SE/attack/hero_attack_nosword_SE_f6.png.import
design/reference/hero_8dir_nosword/frames/SE/attack/hero_attack_nosword_SE_f7.png
design/reference/hero_8dir_nosword/frames/SE/attack/hero_attack_nosword_SE_f7.png.import
design/reference/hero_8dir_nosword/frames/SE/dead/hero_dead_nosword_SE_f0.png
design/reference/hero_8dir_nosword/frames/SE/dead/hero_dead_nosword_SE_f0.png.import
design/reference/hero_8dir_nosword/frames/SE/dead/hero_dead_nosword_SE_f1.png
design/reference/hero_8dir_nosword/frames/SE/dead/hero_dead_nosword_SE_f1.png.import
design/reference/hero_8dir_nosword/frames/SE/dead/hero_dead_nosword_SE_f2.png
design/reference/hero_8dir_nosword/frames/SE/dead/hero_dead_nosword_SE_f2.png.import
design/reference/hero_8dir_nosword/frames/SE/dead/hero_dead_nosword_SE_f3.png
design/reference/hero_8dir_nosword/frames/SE/dead/hero_dead_nosword_SE_f3.png.import
design/reference/hero_8dir_nosword/frames/SE/dead/hero_dead_nosword_SE_f4.png
design/reference/hero_8dir_nosword/frames/SE/dead/hero_dead_nosword_SE_f4.png.import
design/reference/hero_8dir_nosword/frames/SE/dead/hero_dead_nosword_SE_f5.png
design/reference/hero_8dir_nosword/frames/SE/dead/hero_dead_nosword_SE_f5.png.import
design/reference/hero_8dir_nosword/frames/SE/dead/hero_dead_nosword_SE_f6.png
design/reference/hero_8dir_nosword/frames/SE/dead/hero_dead_nosword_SE_f6.png.import
design/reference/hero_8dir_nosword/frames/SE/dead/hero_dead_nosword_SE_f7.png
design/reference/hero_8dir_nosword/frames/SE/dead/hero_dead_nosword_SE_f7.png.import
design/reference/hero_8dir_nosword/frames/SE/hurt/hero_hurt_nosword_SE_f0.png
design/reference/hero_8dir_nosword/frames/SE/hurt/hero_hurt_nosword_SE_f0.png.import
design/reference/hero_8dir_nosword/frames/SE/hurt/hero_hurt_nosword_SE_f1.png
design/reference/hero_8dir_nosword/frames/SE/hurt/hero_hurt_nosword_SE_f1.png.import
design/reference/hero_8dir_nosword/frames/SE/hurt/hero_hurt_nosword_SE_f2.png
design/reference/hero_8dir_nosword/frames/SE/hurt/hero_hurt_nosword_SE_f2.png.import
design/reference/hero_8dir_nosword/frames/SE/hurt/hero_hurt_nosword_SE_f3.png
design/reference/hero_8dir_nosword/frames/SE/hurt/hero_hurt_nosword_SE_f3.png.import
design/reference/hero_8dir_nosword/frames/SE/hurt/hero_hurt_nosword_SE_f4.png
design/reference/hero_8dir_nosword/frames/SE/hurt/hero_hurt_nosword_SE_f4.png.import
design/reference/hero_8dir_nosword/frames/SE/hurt/hero_hurt_nosword_SE_f5.png
design/reference/hero_8dir_nosword/frames/SE/hurt/hero_hurt_nosword_SE_f5.png.import
design/reference/hero_8dir_nosword/frames/SE/hurt/hero_hurt_nosword_SE_f6.png
design/reference/hero_8dir_nosword/frames/SE/hurt/hero_hurt_nosword_SE_f6.png.import
design/reference/hero_8dir_nosword/frames/SE/hurt/hero_hurt_nosword_SE_f7.png
design/reference/hero_8dir_nosword/frames/SE/hurt/hero_hurt_nosword_SE_f7.png.import
design/reference/hero_8dir_nosword/frames/SE/idle/hero_idle_nosword_SE_f0.png
design/reference/hero_8dir_nosword/frames/SE/idle/hero_idle_nosword_SE_f0.png.import
design/reference/hero_8dir_nosword/frames/SE/idle/hero_idle_nosword_SE_f1.png
design/reference/hero_8dir_nosword/frames/SE/idle/hero_idle_nosword_SE_f1.png.import
design/reference/hero_8dir_nosword/frames/SE/idle/hero_idle_nosword_SE_f2.png
design/reference/hero_8dir_nosword/frames/SE/idle/hero_idle_nosword_SE_f2.png.import
design/reference/hero_8dir_nosword/frames/SE/idle/hero_idle_nosword_SE_f3.png
design/reference/hero_8dir_nosword/frames/SE/idle/hero_idle_nosword_SE_f3.png.import
design/reference/hero_8dir_nosword/frames/SE/idle/hero_idle_nosword_SE_f4.png
design/reference/hero_8dir_nosword/frames/SE/idle/hero_idle_nosword_SE_f4.png.import
design/reference/hero_8dir_nosword/frames/SE/idle/hero_idle_nosword_SE_f5.png
design/reference/hero_8dir_nosword/frames/SE/idle/hero_idle_nosword_SE_f5.png.import
design/reference/hero_8dir_nosword/frames/SE/idle/hero_idle_nosword_SE_f6.png
design/reference/hero_8dir_nosword/frames/SE/idle/hero_idle_nosword_SE_f6.png.import
design/reference/hero_8dir_nosword/frames/SE/idle/hero_idle_nosword_SE_f7.png
design/reference/hero_8dir_nosword/frames/SE/idle/hero_idle_nosword_SE_f7.png.import
design/reference/hero_8dir_nosword/frames/SE/walk/hero_walk_nosword_SE_f0.png
design/reference/hero_8dir_nosword/frames/SE/walk/hero_walk_nosword_SE_f0.png.import
design/reference/hero_8dir_nosword/frames/SE/walk/hero_walk_nosword_SE_f1.png
design/reference/hero_8dir_nosword/frames/SE/walk/hero_walk_nosword_SE_f1.png.import
design/reference/hero_8dir_nosword/frames/SE/walk/hero_walk_nosword_SE_f2.png
design/reference/hero_8dir_nosword/frames/SE/walk/hero_walk_nosword_SE_f2.png.import
design/reference/hero_8dir_nosword/frames/SE/walk/hero_walk_nosword_SE_f3.png
design/reference/hero_8dir_nosword/frames/SE/walk/hero_walk_nosword_SE_f3.png.import
design/reference/hero_8dir_nosword/frames/SE/walk/hero_walk_nosword_SE_f4.png
design/reference/hero_8dir_nosword/frames/SE/walk/hero_walk_nosword_SE_f4.png.import
design/reference/hero_8dir_nosword/frames/SE/walk/hero_walk_nosword_SE_f5.png
design/reference/hero_8dir_nosword/frames/SE/walk/hero_walk_nosword_SE_f5.png.import
design/reference/hero_8dir_nosword/frames/SE/walk/hero_walk_nosword_SE_f6.png
design/reference/hero_8dir_nosword/frames/SE/walk/hero_walk_nosword_SE_f6.png.import
design/reference/hero_8dir_nosword/frames/SE/walk/hero_walk_nosword_SE_f7.png
design/reference/hero_8dir_nosword/frames/SE/walk/hero_walk_nosword_SE_f7.png.import
design/reference/hero_8dir_nosword/frames/SW/attack/hero_attack_nosword_SW_f0.png
design/reference/hero_8dir_nosword/frames/SW/attack/hero_attack_nosword_SW_f0.png.import
design/reference/hero_8dir_nosword/frames/SW/attack/hero_attack_nosword_SW_f1.png
design/reference/hero_8dir_nosword/frames/SW/attack/hero_attack_nosword_SW_f1.png.import
design/reference/hero_8dir_nosword/frames/SW/attack/hero_attack_nosword_SW_f2.png
design/reference/hero_8dir_nosword/frames/SW/attack/hero_attack_nosword_SW_f2.png.import
design/reference/hero_8dir_nosword/frames/SW/attack/hero_attack_nosword_SW_f3.png
design/reference/hero_8dir_nosword/frames/SW/attack/hero_attack_nosword_SW_f3.png.import
design/reference/hero_8dir_nosword/frames/SW/attack/hero_attack_nosword_SW_f4.png
design/reference/hero_8dir_nosword/frames/SW/attack/hero_attack_nosword_SW_f4.png.import
design/reference/hero_8dir_nosword/frames/SW/attack/hero_attack_nosword_SW_f5.png
design/reference/hero_8dir_nosword/frames/SW/attack/hero_attack_nosword_SW_f5.png.import
design/reference/hero_8dir_nosword/frames/SW/attack/hero_attack_nosword_SW_f6.png
design/reference/hero_8dir_nosword/frames/SW/attack/hero_attack_nosword_SW_f6.png.import
design/reference/hero_8dir_nosword/frames/SW/attack/hero_attack_nosword_SW_f7.png
design/reference/hero_8dir_nosword/frames/SW/attack/hero_attack_nosword_SW_f7.png.import
design/reference/hero_8dir_nosword/frames/SW/dead/hero_dead_nosword_SW_f0.png
design/reference/hero_8dir_nosword/frames/SW/dead/hero_dead_nosword_SW_f0.png.import
design/reference/hero_8dir_nosword/frames/SW/dead/hero_dead_nosword_SW_f1.png
design/reference/hero_8dir_nosword/frames/SW/dead/hero_dead_nosword_SW_f1.png.import
design/reference/hero_8dir_nosword/frames/SW/dead/hero_dead_nosword_SW_f2.png
design/reference/hero_8dir_nosword/frames/SW/dead/hero_dead_nosword_SW_f2.png.import
design/reference/hero_8dir_nosword/frames/SW/dead/hero_dead_nosword_SW_f3.png
design/reference/hero_8dir_nosword/frames/SW/dead/hero_dead_nosword_SW_f3.png.import
design/reference/hero_8dir_nosword/frames/SW/dead/hero_dead_nosword_SW_f4.png
design/reference/hero_8dir_nosword/frames/SW/dead/hero_dead_nosword_SW_f4.png.import
design/reference/hero_8dir_nosword/frames/SW/dead/hero_dead_nosword_SW_f5.png
design/reference/hero_8dir_nosword/frames/SW/dead/hero_dead_nosword_SW_f5.png.import
design/reference/hero_8dir_nosword/frames/SW/dead/hero_dead_nosword_SW_f6.png
design/reference/hero_8dir_nosword/frames/SW/dead/hero_dead_nosword_SW_f6.png.import
design/reference/hero_8dir_nosword/frames/SW/dead/hero_dead_nosword_SW_f7.png
design/reference/hero_8dir_nosword/frames/SW/dead/hero_dead_nosword_SW_f7.png.import
design/reference/hero_8dir_nosword/frames/SW/hurt/hero_hurt_nosword_SW_f0.png
design/reference/hero_8dir_nosword/frames/SW/hurt/hero_hurt_nosword_SW_f0.png.import
design/reference/hero_8dir_nosword/frames/SW/hurt/hero_hurt_nosword_SW_f1.png
design/reference/hero_8dir_nosword/frames/SW/hurt/hero_hurt_nosword_SW_f1.png.import
design/reference/hero_8dir_nosword/frames/SW/hurt/hero_hurt_nosword_SW_f2.png
design/reference/hero_8dir_nosword/frames/SW/hurt/hero_hurt_nosword_SW_f2.png.import
design/reference/hero_8dir_nosword/frames/SW/hurt/hero_hurt_nosword_SW_f3.png
design/reference/hero_8dir_nosword/frames/SW/hurt/hero_hurt_nosword_SW_f3.png.import
design/reference/hero_8dir_nosword/frames/SW/hurt/hero_hurt_nosword_SW_f4.png
design/reference/hero_8dir_nosword/frames/SW/hurt/hero_hurt_nosword_SW_f4.png.import
design/reference/hero_8dir_nosword/frames/SW/hurt/hero_hurt_nosword_SW_f5.png
design/reference/hero_8dir_nosword/frames/SW/hurt/hero_hurt_nosword_SW_f5.png.import
design/reference/hero_8dir_nosword/frames/SW/hurt/hero_hurt_nosword_SW_f6.png
design/reference/hero_8dir_nosword/frames/SW/hurt/hero_hurt_nosword_SW_f6.png.import
design/reference/hero_8dir_nosword/frames/SW/hurt/hero_hurt_nosword_SW_f7.png
design/reference/hero_8dir_nosword/frames/SW/hurt/hero_hurt_nosword_SW_f7.png.import
design/reference/hero_8dir_nosword/frames/SW/idle/hero_idle_nosword_SW_f0.png
design/reference/hero_8dir_nosword/frames/SW/idle/hero_idle_nosword_SW_f0.png.import
design/reference/hero_8dir_nosword/frames/SW/idle/hero_idle_nosword_SW_f1.png
design/reference/hero_8dir_nosword/frames/SW/idle/hero_idle_nosword_SW_f1.png.import
design/reference/hero_8dir_nosword/frames/SW/idle/hero_idle_nosword_SW_f2.png
design/reference/hero_8dir_nosword/frames/SW/idle/hero_idle_nosword_SW_f2.png.import
design/reference/hero_8dir_nosword/frames/SW/idle/hero_idle_nosword_SW_f3.png
design/reference/hero_8dir_nosword/frames/SW/idle/hero_idle_nosword_SW_f3.png.import
design/reference/hero_8dir_nosword/frames/SW/idle/hero_idle_nosword_SW_f4.png
design/reference/hero_8dir_nosword/frames/SW/idle/hero_idle_nosword_SW_f4.png.import
design/reference/hero_8dir_nosword/frames/SW/idle/hero_idle_nosword_SW_f5.png
design/reference/hero_8dir_nosword/frames/SW/idle/hero_idle_nosword_SW_f5.png.import
design/reference/hero_8dir_nosword/frames/SW/idle/hero_idle_nosword_SW_f6.png
design/reference/hero_8dir_nosword/frames/SW/idle/hero_idle_nosword_SW_f6.png.import
design/reference/hero_8dir_nosword/frames/SW/idle/hero_idle_nosword_SW_f7.png
design/reference/hero_8dir_nosword/frames/SW/idle/hero_idle_nosword_SW_f7.png.import
design/reference/hero_8dir_nosword/frames/SW/walk/hero_walk_nosword_SW_f0.png
design/reference/hero_8dir_nosword/frames/SW/walk/hero_walk_nosword_SW_f0.png.import
design/reference/hero_8dir_nosword/frames/SW/walk/hero_walk_nosword_SW_f1.png
design/reference/hero_8dir_nosword/frames/SW/walk/hero_walk_nosword_SW_f1.png.import
design/reference/hero_8dir_nosword/frames/SW/walk/hero_walk_nosword_SW_f2.png
design/reference/hero_8dir_nosword/frames/SW/walk/hero_walk_nosword_SW_f2.png.import
design/reference/hero_8dir_nosword/frames/SW/walk/hero_walk_nosword_SW_f3.png
design/reference/hero_8dir_nosword/frames/SW/walk/hero_walk_nosword_SW_f3.png.import
design/reference/hero_8dir_nosword/frames/SW/walk/hero_walk_nosword_SW_f4.png
design/reference/hero_8dir_nosword/frames/SW/walk/hero_walk_nosword_SW_f4.png.import
design/reference/hero_8dir_nosword/frames/SW/walk/hero_walk_nosword_SW_f5.png
design/reference/hero_8dir_nosword/frames/SW/walk/hero_walk_nosword_SW_f5.png.import
design/reference/hero_8dir_nosword/frames/SW/walk/hero_walk_nosword_SW_f6.png
design/reference/hero_8dir_nosword/frames/SW/walk/hero_walk_nosword_SW_f6.png.import
design/reference/hero_8dir_nosword/frames/SW/walk/hero_walk_nosword_SW_f7.png
design/reference/hero_8dir_nosword/frames/SW/walk/hero_walk_nosword_SW_f7.png.import
design/reference/hero_8dir_nosword/frames/W/attack/hero_attack_nosword_W_f0.png
design/reference/hero_8dir_nosword/frames/W/attack/hero_attack_nosword_W_f0.png.import
design/reference/hero_8dir_nosword/frames/W/attack/hero_attack_nosword_W_f1.png
design/reference/hero_8dir_nosword/frames/W/attack/hero_attack_nosword_W_f1.png.import
design/reference/hero_8dir_nosword/frames/W/attack/hero_attack_nosword_W_f2.png
design/reference/hero_8dir_nosword/frames/W/attack/hero_attack_nosword_W_f2.png.import
design/reference/hero_8dir_nosword/frames/W/attack/hero_attack_nosword_W_f3.png
design/reference/hero_8dir_nosword/frames/W/attack/hero_attack_nosword_W_f3.png.import
design/reference/hero_8dir_nosword/frames/W/attack/hero_attack_nosword_W_f4.png
design/reference/hero_8dir_nosword/frames/W/attack/hero_attack_nosword_W_f4.png.import
design/reference/hero_8dir_nosword/frames/W/attack/hero_attack_nosword_W_f5.png
design/reference/hero_8dir_nosword/frames/W/attack/hero_attack_nosword_W_f5.png.import
design/reference/hero_8dir_nosword/frames/W/attack/hero_attack_nosword_W_f6.png
design/reference/hero_8dir_nosword/frames/W/attack/hero_attack_nosword_W_f6.png.import
design/reference/hero_8dir_nosword/frames/W/attack/hero_attack_nosword_W_f7.png
design/reference/hero_8dir_nosword/frames/W/attack/hero_attack_nosword_W_f7.png.import
design/reference/hero_8dir_nosword/frames/W/dead/hero_dead_nosword_W_f0.png
design/reference/hero_8dir_nosword/frames/W/dead/hero_dead_nosword_W_f0.png.import
design/reference/hero_8dir_nosword/frames/W/dead/hero_dead_nosword_W_f1.png
design/reference/hero_8dir_nosword/frames/W/dead/hero_dead_nosword_W_f1.png.import
design/reference/hero_8dir_nosword/frames/W/dead/hero_dead_nosword_W_f2.png
design/reference/hero_8dir_nosword/frames/W/dead/hero_dead_nosword_W_f2.png.import
design/reference/hero_8dir_nosword/frames/W/dead/hero_dead_nosword_W_f3.png
design/reference/hero_8dir_nosword/frames/W/dead/hero_dead_nosword_W_f3.png.import
design/reference/hero_8dir_nosword/frames/W/dead/hero_dead_nosword_W_f4.png
design/reference/hero_8dir_nosword/frames/W/dead/hero_dead_nosword_W_f4.png.import
design/reference/hero_8dir_nosword/frames/W/dead/hero_dead_nosword_W_f5.png
design/reference/hero_8dir_nosword/frames/W/dead/hero_dead_nosword_W_f5.png.import
design/reference/hero_8dir_nosword/frames/W/dead/hero_dead_nosword_W_f6.png
design/reference/hero_8dir_nosword/frames/W/dead/hero_dead_nosword_W_f6.png.import
design/reference/hero_8dir_nosword/frames/W/dead/hero_dead_nosword_W_f7.png
design/reference/hero_8dir_nosword/frames/W/dead/hero_dead_nosword_W_f7.png.import
design/reference/hero_8dir_nosword/frames/W/hurt/hero_hurt_nosword_W_f0.png
design/reference/hero_8dir_nosword/frames/W/hurt/hero_hurt_nosword_W_f0.png.import
design/reference/hero_8dir_nosword/frames/W/hurt/hero_hurt_nosword_W_f1.png
design/reference/hero_8dir_nosword/frames/W/hurt/hero_hurt_nosword_W_f1.png.import
design/reference/hero_8dir_nosword/frames/W/hurt/hero_hurt_nosword_W_f2.png
design/reference/hero_8dir_nosword/frames/W/hurt/hero_hurt_nosword_W_f2.png.import
design/reference/hero_8dir_nosword/frames/W/hurt/hero_hurt_nosword_W_f3.png
design/reference/hero_8dir_nosword/frames/W/hurt/hero_hurt_nosword_W_f3.png.import
design/reference/hero_8dir_nosword/frames/W/hurt/hero_hurt_nosword_W_f4.png
design/reference/hero_8dir_nosword/frames/W/hurt/hero_hurt_nosword_W_f4.png.import
design/reference/hero_8dir_nosword/frames/W/hurt/hero_hurt_nosword_W_f5.png
design/reference/hero_8dir_nosword/frames/W/hurt/hero_hurt_nosword_W_f5.png.import
design/reference/hero_8dir_nosword/frames/W/hurt/hero_hurt_nosword_W_f6.png
design/reference/hero_8dir_nosword/frames/W/hurt/hero_hurt_nosword_W_f6.png.import
design/reference/hero_8dir_nosword/frames/W/hurt/hero_hurt_nosword_W_f7.png
design/reference/hero_8dir_nosword/frames/W/hurt/hero_hurt_nosword_W_f7.png.import
design/reference/hero_8dir_nosword/frames/W/idle/hero_idle_nosword_W_f0.png
design/reference/hero_8dir_nosword/frames/W/idle/hero_idle_nosword_W_f0.png.import
design/reference/hero_8dir_nosword/frames/W/idle/hero_idle_nosword_W_f1.png
design/reference/hero_8dir_nosword/frames/W/idle/hero_idle_nosword_W_f1.png.import
design/reference/hero_8dir_nosword/frames/W/idle/hero_idle_nosword_W_f2.png
design/reference/hero_8dir_nosword/frames/W/idle/hero_idle_nosword_W_f2.png.import
design/reference/hero_8dir_nosword/frames/W/idle/hero_idle_nosword_W_f3.png
design/reference/hero_8dir_nosword/frames/W/idle/hero_idle_nosword_W_f3.png.import
design/reference/hero_8dir_nosword/frames/W/idle/hero_idle_nosword_W_f4.png
design/reference/hero_8dir_nosword/frames/W/idle/hero_idle_nosword_W_f4.png.import
design/reference/hero_8dir_nosword/frames/W/idle/hero_idle_nosword_W_f5.png
design/reference/hero_8dir_nosword/frames/W/idle/hero_idle_nosword_W_f5.png.import
design/reference/hero_8dir_nosword/frames/W/idle/hero_idle_nosword_W_f6.png
design/reference/hero_8dir_nosword/frames/W/idle/hero_idle_nosword_W_f6.png.import
design/reference/hero_8dir_nosword/frames/W/idle/hero_idle_nosword_W_f7.png
design/reference/hero_8dir_nosword/frames/W/idle/hero_idle_nosword_W_f7.png.import
design/reference/hero_8dir_nosword/frames/W/walk/hero_walk_nosword_W_f0.png
design/reference/hero_8dir_nosword/frames/W/walk/hero_walk_nosword_W_f0.png.import
design/reference/hero_8dir_nosword/frames/W/walk/hero_walk_nosword_W_f1.png
design/reference/hero_8dir_nosword/frames/W/walk/hero_walk_nosword_W_f1.png.import
design/reference/hero_8dir_nosword/frames/W/walk/hero_walk_nosword_W_f2.png
design/reference/hero_8dir_nosword/frames/W/walk/hero_walk_nosword_W_f2.png.import
design/reference/hero_8dir_nosword/frames/W/walk/hero_walk_nosword_W_f3.png
design/reference/hero_8dir_nosword/frames/W/walk/hero_walk_nosword_W_f3.png.import
design/reference/hero_8dir_nosword/frames/W/walk/hero_walk_nosword_W_f4.png
design/reference/hero_8dir_nosword/frames/W/walk/hero_walk_nosword_W_f4.png.import
design/reference/hero_8dir_nosword/frames/W/walk/hero_walk_nosword_W_f5.png
design/reference/hero_8dir_nosword/frames/W/walk/hero_walk_nosword_W_f5.png.import
design/reference/hero_8dir_nosword/frames/W/walk/hero_walk_nosword_W_f6.png
design/reference/hero_8dir_nosword/frames/W/walk/hero_walk_nosword_W_f6.png.import
design/reference/hero_8dir_nosword/frames/W/walk/hero_walk_nosword_W_f7.png
design/reference/hero_8dir_nosword/frames/W/walk/hero_walk_nosword_W_f7.png.import
design/reference/hero_8dir_walk/ingecheck_8dir.miora
design/reference/hero_8dir_walk/ingecheck_8dir.png
design/reference/hero_8dir_walk/ingecheck_8dir.png.import
design/reference/hero_8dir_walk/manifest.json
design/reference/hero_8dir_walk/overview_8x8.png
design/reference/hero_8dir_walk/overview_8x8.png.import
design/reference/hero_8dir_walk/preview_sheet.png
design/reference/hero_8dir_walk/preview_sheet.png.import
design/reference/hero_actions/ref_fig2_1024.png
design/reference/hero_actions/ref_fig2_1024.png.import
design/reference/hero_actions/candidates/hero_idle_SE_cand_v1_raw.jpg
design/reference/hero_actions/candidates/hero_idle_SE_cand_v1_raw.jpg.import
design/reference/hero_gear_weapon/manifest.json
design/reference/hero_gear_weapon/mace/gear_weapon_mace_attack_E.png
design/reference/hero_gear_weapon/mace/gear_weapon_mace_attack_E.png.import
design/reference/hero_gear_weapon/mace/gear_weapon_mace_attack_N.png
design/reference/hero_gear_weapon/mace/gear_weapon_mace_attack_N.png.import
design/reference/hero_gear_weapon/mace/gear_weapon_mace_attack_NE.png
design/reference/hero_gear_weapon/mace/gear_weapon_mace_attack_NE.png.import
design/reference/hero_gear_weapon/mace/gear_weapon_mace_attack_NW.png
design/reference/hero_gear_weapon/mace/gear_weapon_mace_attack_NW.png.import
design/reference/hero_gear_weapon/mace/gear_weapon_mace_attack_S.png
design/reference/hero_gear_weapon/mace/gear_weapon_mace_attack_S.png.import
design/reference/hero_gear_weapon/mace/gear_weapon_mace_attack_SE.png
design/reference/hero_gear_weapon/mace/gear_weapon_mace_attack_SE.png.import
design/reference/hero_gear_weapon/mace/gear_weapon_mace_attack_SW.png
design/reference/hero_gear_weapon/mace/gear_weapon_mace_attack_SW.png.import
design/reference/hero_gear_weapon/mace/gear_weapon_mace_attack_W.png
design/reference/hero_gear_weapon/mace/gear_weapon_mace_attack_W.png.import
design/reference/hero_gear_weapon/mace/gear_weapon_mace_dead_E.png
design/reference/hero_gear_weapon/mace/gear_weapon_mace_dead_E.png.import
design/reference/hero_gear_weapon/mace/gear_weapon_mace_dead_N.png
design/reference/hero_gear_weapon/mace/gear_weapon_mace_dead_N.png.import
design/reference/hero_gear_weapon/mace/gear_weapon_mace_dead_NE.png
design/reference/hero_gear_weapon/mace/gear_weapon_mace_dead_NE.png.import
design/reference/hero_gear_weapon/mace/gear_weapon_mace_dead_NW.png
design/reference/hero_gear_weapon/mace/gear_weapon_mace_dead_NW.png.import
design/reference/hero_gear_weapon/mace/gear_weapon_mace_dead_S.png
design/reference/hero_gear_weapon/mace/gear_weapon_mace_dead_S.png.import
design/reference/hero_gear_weapon/mace/gear_weapon_mace_dead_SE.png
design/reference/hero_gear_weapon/mace/gear_weapon_mace_dead_SE.png.import
design/reference/hero_gear_weapon/mace/gear_weapon_mace_dead_SW.png
design/reference/hero_gear_weapon/mace/gear_weapon_mace_dead_SW.png.import
design/reference/hero_gear_weapon/mace/gear_weapon_mace_dead_W.png
design/reference/hero_gear_weapon/mace/gear_weapon_mace_dead_W.png.import
design/reference/hero_gear_weapon/mace/gear_weapon_mace_hurt_E.png
design/reference/hero_gear_weapon/mace/gear_weapon_mace_hurt_E.png.import
design/reference/hero_gear_weapon/mace/gear_weapon_mace_hurt_N.png
design/reference/hero_gear_weapon/mace/gear_weapon_mace_hurt_N.png.import
design/reference/hero_gear_weapon/mace/gear_weapon_mace_hurt_NE.png
design/reference/hero_gear_weapon/mace/gear_weapon_mace_hurt_NE.png.import
design/reference/hero_gear_weapon/mace/gear_weapon_mace_hurt_NW.png
design/reference/hero_gear_weapon/mace/gear_weapon_mace_hurt_NW.png.import
design/reference/hero_gear_weapon/mace/gear_weapon_mace_hurt_S.png
design/reference/hero_gear_weapon/mace/gear_weapon_mace_hurt_S.png.import
design/reference/hero_gear_weapon/mace/gear_weapon_mace_hurt_SE.png
design/reference/hero_gear_weapon/mace/gear_weapon_mace_hurt_SE.png.import
design/reference/hero_gear_weapon/mace/gear_weapon_mace_hurt_SW.png
design/reference/hero_gear_weapon/mace/gear_weapon_mace_hurt_SW.png.import
design/reference/hero_gear_weapon/mace/gear_weapon_mace_hurt_W.png
design/reference/hero_gear_weapon/mace/gear_weapon_mace_hurt_W.png.import
design/reference/hero_gear_weapon/mace/gear_weapon_mace_idle_E.png
design/reference/hero_gear_weapon/mace/gear_weapon_mace_idle_E.png.import
design/reference/hero_gear_weapon/mace/gear_weapon_mace_idle_N.png
design/reference/hero_gear_weapon/mace/gear_weapon_mace_idle_N.png.import
design/reference/hero_gear_weapon/mace/gear_weapon_mace_idle_NE.png
design/reference/hero_gear_weapon/mace/gear_weapon_mace_idle_NE.png.import
design/reference/hero_gear_weapon/mace/gear_weapon_mace_idle_NW.png
design/reference/hero_gear_weapon/mace/gear_weapon_mace_idle_NW.png.import
design/reference/hero_gear_weapon/mace/gear_weapon_mace_idle_S.png
design/reference/hero_gear_weapon/mace/gear_weapon_mace_idle_S.png.import
design/reference/hero_gear_weapon/mace/gear_weapon_mace_idle_SE.png
design/reference/hero_gear_weapon/mace/gear_weapon_mace_idle_SE.png.import
design/reference/hero_gear_weapon/mace/gear_weapon_mace_idle_SW.png
design/reference/hero_gear_weapon/mace/gear_weapon_mace_idle_SW.png.import
design/reference/hero_gear_weapon/mace/gear_weapon_mace_idle_W.png
design/reference/hero_gear_weapon/mace/gear_weapon_mace_idle_W.png.import
design/reference/hero_gear_weapon/mace/gear_weapon_mace_walk_E.png
design/reference/hero_gear_weapon/mace/gear_weapon_mace_walk_E.png.import
design/reference/hero_gear_weapon/mace/gear_weapon_mace_walk_N.png
design/reference/hero_gear_weapon/mace/gear_weapon_mace_walk_N.png.import
design/reference/hero_gear_weapon/mace/gear_weapon_mace_walk_NE.png
design/reference/hero_gear_weapon/mace/gear_weapon_mace_walk_NE.png.import
design/reference/hero_gear_weapon/mace/gear_weapon_mace_walk_NW.png
design/reference/hero_gear_weapon/mace/gear_weapon_mace_walk_NW.png.import
design/reference/hero_gear_weapon/mace/gear_weapon_mace_walk_S.png
design/reference/hero_gear_weapon/mace/gear_weapon_mace_walk_S.png.import
design/reference/hero_gear_weapon/mace/gear_weapon_mace_walk_SE.png
design/reference/hero_gear_weapon/mace/gear_weapon_mace_walk_SE.png.import
design/reference/hero_gear_weapon/mace/gear_weapon_mace_walk_SW.png
design/reference/hero_gear_weapon/mace/gear_weapon_mace_walk_SW.png.import
design/reference/hero_gear_weapon/mace/gear_weapon_mace_walk_W.png
design/reference/hero_gear_weapon/mace/gear_weapon_mace_walk_W.png.import
design/reference/hero_gear_weapon/rapier/gear_weapon_rapier_attack_E.png
design/reference/hero_gear_weapon/rapier/gear_weapon_rapier_attack_E.png.import
design/reference/hero_gear_weapon/rapier/gear_weapon_rapier_attack_N.png
design/reference/hero_gear_weapon/rapier/gear_weapon_rapier_attack_N.png.import
design/reference/hero_gear_weapon/rapier/gear_weapon_rapier_attack_NE.png
design/reference/hero_gear_weapon/rapier/gear_weapon_rapier_attack_NE.png.import
design/reference/hero_gear_weapon/rapier/gear_weapon_rapier_attack_NW.png
design/reference/hero_gear_weapon/rapier/gear_weapon_rapier_attack_NW.png.import
design/reference/hero_gear_weapon/rapier/gear_weapon_rapier_attack_S.png
design/reference/hero_gear_weapon/rapier/gear_weapon_rapier_attack_S.png.import
design/reference/hero_gear_weapon/rapier/gear_weapon_rapier_attack_SE.png
design/reference/hero_gear_weapon/rapier/gear_weapon_rapier_attack_SE.png.import
design/reference/hero_gear_weapon/rapier/gear_weapon_rapier_attack_SW.png
design/reference/hero_gear_weapon/rapier/gear_weapon_rapier_attack_SW.png.import
design/reference/hero_gear_weapon/rapier/gear_weapon_rapier_attack_W.png
design/reference/hero_gear_weapon/rapier/gear_weapon_rapier_attack_W.png.import
design/reference/hero_gear_weapon/rapier/gear_weapon_rapier_dead_E.png
design/reference/hero_gear_weapon/rapier/gear_weapon_rapier_dead_E.png.import
design/reference/hero_gear_weapon/rapier/gear_weapon_rapier_dead_N.png
design/reference/hero_gear_weapon/rapier/gear_weapon_rapier_dead_N.png.import
design/reference/hero_gear_weapon/rapier/gear_weapon_rapier_dead_NE.png
design/reference/hero_gear_weapon/rapier/gear_weapon_rapier_dead_NE.png.import
design/reference/hero_gear_weapon/rapier/gear_weapon_rapier_dead_NW.png
design/reference/hero_gear_weapon/rapier/gear_weapon_rapier_dead_NW.png.import
design/reference/hero_gear_weapon/rapier/gear_weapon_rapier_dead_S.png
design/reference/hero_gear_weapon/rapier/gear_weapon_rapier_dead_S.png.import
design/reference/hero_gear_weapon/rapier/gear_weapon_rapier_dead_SE.png
design/reference/hero_gear_weapon/rapier/gear_weapon_rapier_dead_SE.png.import
design/reference/hero_gear_weapon/rapier/gear_weapon_rapier_dead_SW.png
design/reference/hero_gear_weapon/rapier/gear_weapon_rapier_dead_SW.png.import
design/reference/hero_gear_weapon/rapier/gear_weapon_rapier_dead_W.png
design/reference/hero_gear_weapon/rapier/gear_weapon_rapier_dead_W.png.import
design/reference/hero_gear_weapon/rapier/gear_weapon_rapier_hurt_E.png
design/reference/hero_gear_weapon/rapier/gear_weapon_rapier_hurt_E.png.import
design/reference/hero_gear_weapon/rapier/gear_weapon_rapier_hurt_N.png
design/reference/hero_gear_weapon/rapier/gear_weapon_rapier_hurt_N.png.import
design/reference/hero_gear_weapon/rapier/gear_weapon_rapier_hurt_NE.png
design/reference/hero_gear_weapon/rapier/gear_weapon_rapier_hurt_NE.png.import
design/reference/hero_gear_weapon/rapier/gear_weapon_rapier_hurt_NW.png
design/reference/hero_gear_weapon/rapier/gear_weapon_rapier_hurt_NW.png.import
design/reference/hero_gear_weapon/rapier/gear_weapon_rapier_hurt_S.png
design/reference/hero_gear_weapon/rapier/gear_weapon_rapier_hurt_S.png.import
design/reference/hero_gear_weapon/rapier/gear_weapon_rapier_hurt_SE.png
design/reference/hero_gear_weapon/rapier/gear_weapon_rapier_hurt_SE.png.import
design/reference/hero_gear_weapon/rapier/gear_weapon_rapier_hurt_SW.png
design/reference/hero_gear_weapon/rapier/gear_weapon_rapier_hurt_SW.png.import
design/reference/hero_gear_weapon/rapier/gear_weapon_rapier_hurt_W.png
design/reference/hero_gear_weapon/rapier/gear_weapon_rapier_hurt_W.png.import
design/reference/hero_gear_weapon/rapier/gear_weapon_rapier_idle_E.png
design/reference/hero_gear_weapon/rapier/gear_weapon_rapier_idle_E.png.import
design/reference/hero_gear_weapon/rapier/gear_weapon_rapier_idle_N.png
design/reference/hero_gear_weapon/rapier/gear_weapon_rapier_idle_N.png.import
design/reference/hero_gear_weapon/rapier/gear_weapon_rapier_idle_NE.png
design/reference/hero_gear_weapon/rapier/gear_weapon_rapier_idle_NE.png.import
design/reference/hero_gear_weapon/rapier/gear_weapon_rapier_idle_NW.png
design/reference/hero_gear_weapon/rapier/gear_weapon_rapier_idle_NW.png.import
design/reference/hero_gear_weapon/rapier/gear_weapon_rapier_idle_S.png
design/reference/hero_gear_weapon/rapier/gear_weapon_rapier_idle_S.png.import
design/reference/hero_gear_weapon/rapier/gear_weapon_rapier_idle_SE.png
design/reference/hero_gear_weapon/rapier/gear_weapon_rapier_idle_SE.png.import
design/reference/hero_gear_weapon/rapier/gear_weapon_rapier_idle_SW.png
design/reference/hero_gear_weapon/rapier/gear_weapon_rapier_idle_SW.png.import
design/reference/hero_gear_weapon/rapier/gear_weapon_rapier_idle_W.png
design/reference/hero_gear_weapon/rapier/gear_weapon_rapier_idle_W.png.import
design/reference/hero_gear_weapon/rapier/gear_weapon_rapier_walk_E.png
design/reference/hero_gear_weapon/rapier/gear_weapon_rapier_walk_E.png.import
design/reference/hero_gear_weapon/rapier/gear_weapon_rapier_walk_N.png
design/reference/hero_gear_weapon/rapier/gear_weapon_rapier_walk_N.png.import
design/reference/hero_gear_weapon/rapier/gear_weapon_rapier_walk_NE.png
design/reference/hero_gear_weapon/rapier/gear_weapon_rapier_walk_NE.png.import
design/reference/hero_gear_weapon/rapier/gear_weapon_rapier_walk_NW.png
design/reference/hero_gear_weapon/rapier/gear_weapon_rapier_walk_NW.png.import
design/reference/hero_gear_weapon/rapier/gear_weapon_rapier_walk_S.png
design/reference/hero_gear_weapon/rapier/gear_weapon_rapier_walk_S.png.import
design/reference/hero_gear_weapon/rapier/gear_weapon_rapier_walk_SE.png
design/reference/hero_gear_weapon/rapier/gear_weapon_rapier_walk_SE.png.import
design/reference/hero_gear_weapon/rapier/gear_weapon_rapier_walk_SW.png
design/reference/hero_gear_weapon/rapier/gear_weapon_rapier_walk_SW.png.import
design/reference/hero_gear_weapon/rapier/gear_weapon_rapier_walk_W.png
design/reference/hero_gear_weapon/rapier/gear_weapon_rapier_walk_W.png.import
design/reference/hero_gear_weapon/scimitar/gear_weapon_scimitar_attack_E.png
design/reference/hero_gear_weapon/scimitar/gear_weapon_scimitar_attack_E.png.import
design/reference/hero_gear_weapon/scimitar/gear_weapon_scimitar_attack_N.png
design/reference/hero_gear_weapon/scimitar/gear_weapon_scimitar_attack_N.png.import
design/reference/hero_gear_weapon/scimitar/gear_weapon_scimitar_attack_NE.png
design/reference/hero_gear_weapon/scimitar/gear_weapon_scimitar_attack_NE.png.import
design/reference/hero_gear_weapon/scimitar/gear_weapon_scimitar_attack_NW.png
design/reference/hero_gear_weapon/scimitar/gear_weapon_scimitar_attack_NW.png.import
design/reference/hero_gear_weapon/scimitar/gear_weapon_scimitar_attack_S.png
design/reference/hero_gear_weapon/scimitar/gear_weapon_scimitar_attack_S.png.import
design/reference/hero_gear_weapon/scimitar/gear_weapon_scimitar_attack_SE.png
design/reference/hero_gear_weapon/scimitar/gear_weapon_scimitar_attack_SE.png.import
design/reference/hero_gear_weapon/scimitar/gear_weapon_scimitar_attack_SW.png
design/reference/hero_gear_weapon/scimitar/gear_weapon_scimitar_attack_SW.png.import
design/reference/hero_gear_weapon/scimitar/gear_weapon_scimitar_attack_W.png
design/reference/hero_gear_weapon/scimitar/gear_weapon_scimitar_attack_W.png.import
design/reference/hero_gear_weapon/scimitar/gear_weapon_scimitar_dead_E.png
design/reference/hero_gear_weapon/scimitar/gear_weapon_scimitar_dead_E.png.import
design/reference/hero_gear_weapon/scimitar/gear_weapon_scimitar_dead_N.png
design/reference/hero_gear_weapon/scimitar/gear_weapon_scimitar_dead_N.png.import
design/reference/hero_gear_weapon/scimitar/gear_weapon_scimitar_dead_NE.png
design/reference/hero_gear_weapon/scimitar/gear_weapon_scimitar_dead_NE.png.import
design/reference/hero_gear_weapon/scimitar/gear_weapon_scimitar_dead_NW.png
design/reference/hero_gear_weapon/scimitar/gear_weapon_scimitar_dead_NW.png.import
design/reference/hero_gear_weapon/scimitar/gear_weapon_scimitar_dead_S.png
design/reference/hero_gear_weapon/scimitar/gear_weapon_scimitar_dead_S.png.import
design/reference/hero_gear_weapon/scimitar/gear_weapon_scimitar_dead_SE.png
design/reference/hero_gear_weapon/scimitar/gear_weapon_scimitar_dead_SE.png.import
design/reference/hero_gear_weapon/scimitar/gear_weapon_scimitar_dead_SW.png
design/reference/hero_gear_weapon/scimitar/gear_weapon_scimitar_dead_SW.png.import
design/reference/hero_gear_weapon/scimitar/gear_weapon_scimitar_dead_W.png
design/reference/hero_gear_weapon/scimitar/gear_weapon_scimitar_dead_W.png.import
design/reference/hero_gear_weapon/scimitar/gear_weapon_scimitar_hurt_E.png
design/reference/hero_gear_weapon/scimitar/gear_weapon_scimitar_hurt_E.png.import
design/reference/hero_gear_weapon/scimitar/gear_weapon_scimitar_hurt_N.png
design/reference/hero_gear_weapon/scimitar/gear_weapon_scimitar_hurt_N.png.import
design/reference/hero_gear_weapon/scimitar/gear_weapon_scimitar_hurt_NE.png
design/reference/hero_gear_weapon/scimitar/gear_weapon_scimitar_hurt_NE.png.import
design/reference/hero_gear_weapon/scimitar/gear_weapon_scimitar_hurt_NW.png
design/reference/hero_gear_weapon/scimitar/gear_weapon_scimitar_hurt_NW.png.import
design/reference/hero_gear_weapon/scimitar/gear_weapon_scimitar_hurt_S.png
design/reference/hero_gear_weapon/scimitar/gear_weapon_scimitar_hurt_S.png.import
design/reference/hero_gear_weapon/scimitar/gear_weapon_scimitar_hurt_SE.png
design/reference/hero_gear_weapon/scimitar/gear_weapon_scimitar_hurt_SE.png.import
design/reference/hero_gear_weapon/scimitar/gear_weapon_scimitar_hurt_SW.png
design/reference/hero_gear_weapon/scimitar/gear_weapon_scimitar_hurt_SW.png.import
design/reference/hero_gear_weapon/scimitar/gear_weapon_scimitar_hurt_W.png
design/reference/hero_gear_weapon/scimitar/gear_weapon_scimitar_hurt_W.png.import
design/reference/hero_gear_weapon/scimitar/gear_weapon_scimitar_idle_E.png
design/reference/hero_gear_weapon/scimitar/gear_weapon_scimitar_idle_E.png.import
design/reference/hero_gear_weapon/scimitar/gear_weapon_scimitar_idle_N.png
design/reference/hero_gear_weapon/scimitar/gear_weapon_scimitar_idle_N.png.import
design/reference/hero_gear_weapon/scimitar/gear_weapon_scimitar_idle_NE.png
design/reference/hero_gear_weapon/scimitar/gear_weapon_scimitar_idle_NE.png.import
design/reference/hero_gear_weapon/scimitar/gear_weapon_scimitar_idle_NW.png
design/reference/hero_gear_weapon/scimitar/gear_weapon_scimitar_idle_NW.png.import
design/reference/hero_gear_weapon/scimitar/gear_weapon_scimitar_idle_S.png
design/reference/hero_gear_weapon/scimitar/gear_weapon_scimitar_idle_S.png.import
design/reference/hero_gear_weapon/scimitar/gear_weapon_scimitar_idle_SE.png
design/reference/hero_gear_weapon/scimitar/gear_weapon_scimitar_idle_SE.png.import
design/reference/hero_gear_weapon/scimitar/gear_weapon_scimitar_idle_SW.png
design/reference/hero_gear_weapon/scimitar/gear_weapon_scimitar_idle_SW.png.import
design/reference/hero_gear_weapon/scimitar/gear_weapon_scimitar_idle_W.png
design/reference/hero_gear_weapon/scimitar/gear_weapon_scimitar_idle_W.png.import
design/reference/hero_gear_weapon/scimitar/gear_weapon_scimitar_walk_E.png
design/reference/hero_gear_weapon/scimitar/gear_weapon_scimitar_walk_E.png.import
design/reference/hero_gear_weapon/scimitar/gear_weapon_scimitar_walk_N.png
design/reference/hero_gear_weapon/scimitar/gear_weapon_scimitar_walk_N.png.import
design/reference/hero_gear_weapon/scimitar/gear_weapon_scimitar_walk_NE.png
design/reference/hero_gear_weapon/scimitar/gear_weapon_scimitar_walk_NE.png.import
design/reference/hero_gear_weapon/scimitar/gear_weapon_scimitar_walk_NW.png
design/reference/hero_gear_weapon/scimitar/gear_weapon_scimitar_walk_NW.png.import
design/reference/hero_gear_weapon/scimitar/gear_weapon_scimitar_walk_S.png
design/reference/hero_gear_weapon/scimitar/gear_weapon_scimitar_walk_S.png.import
design/reference/hero_gear_weapon/scimitar/gear_weapon_scimitar_walk_SE.png
design/reference/hero_gear_weapon/scimitar/gear_weapon_scimitar_walk_SE.png.import
design/reference/hero_gear_weapon/scimitar/gear_weapon_scimitar_walk_SW.png
design/reference/hero_gear_weapon/scimitar/gear_weapon_scimitar_walk_SW.png.import
design/reference/hero_gear_weapon/scimitar/gear_weapon_scimitar_walk_W.png
design/reference/hero_gear_weapon/scimitar/gear_weapon_scimitar_walk_W.png.import
design/reference/hero_gear_weapon/shortsword/gear_weapon_shortsword_attack_E.png
design/reference/hero_gear_weapon/shortsword/gear_weapon_shortsword_attack_E.png.import
design/reference/hero_gear_weapon/shortsword/gear_weapon_shortsword_attack_N.png
design/reference/hero_gear_weapon/shortsword/gear_weapon_shortsword_attack_N.png.import
design/reference/hero_gear_weapon/shortsword/gear_weapon_shortsword_attack_NE.png
design/reference/hero_gear_weapon/shortsword/gear_weapon_shortsword_attack_NE.png.import
design/reference/hero_gear_weapon/shortsword/gear_weapon_shortsword_attack_NW.png
design/reference/hero_gear_weapon/shortsword/gear_weapon_shortsword_attack_NW.png.import
design/reference/hero_gear_weapon/shortsword/gear_weapon_shortsword_attack_S.png
design/reference/hero_gear_weapon/shortsword/gear_weapon_shortsword_attack_S.png.import
design/reference/hero_gear_weapon/shortsword/gear_weapon_shortsword_attack_SE.png
design/reference/hero_gear_weapon/shortsword/gear_weapon_shortsword_attack_SE.png.import
design/reference/hero_gear_weapon/shortsword/gear_weapon_shortsword_attack_SW.png
design/reference/hero_gear_weapon/shortsword/gear_weapon_shortsword_attack_SW.png.import
design/reference/hero_gear_weapon/shortsword/gear_weapon_shortsword_attack_W.png
design/reference/hero_gear_weapon/shortsword/gear_weapon_shortsword_attack_W.png.import
design/reference/hero_gear_weapon/shortsword/gear_weapon_shortsword_dead_E.png
design/reference/hero_gear_weapon/shortsword/gear_weapon_shortsword_dead_E.png.import
design/reference/hero_gear_weapon/shortsword/gear_weapon_shortsword_dead_N.png
design/reference/hero_gear_weapon/shortsword/gear_weapon_shortsword_dead_N.png.import
design/reference/hero_gear_weapon/shortsword/gear_weapon_shortsword_dead_NE.png
design/reference/hero_gear_weapon/shortsword/gear_weapon_shortsword_dead_NE.png.import
design/reference/hero_gear_weapon/shortsword/gear_weapon_shortsword_dead_NW.png
design/reference/hero_gear_weapon/shortsword/gear_weapon_shortsword_dead_NW.png.import
design/reference/hero_gear_weapon/shortsword/gear_weapon_shortsword_dead_S.png
design/reference/hero_gear_weapon/shortsword/gear_weapon_shortsword_dead_S.png.import
design/reference/hero_gear_weapon/shortsword/gear_weapon_shortsword_dead_SE.png
design/reference/hero_gear_weapon/shortsword/gear_weapon_shortsword_dead_SE.png.import
design/reference/hero_gear_weapon/shortsword/gear_weapon_shortsword_dead_SW.png
design/reference/hero_gear_weapon/shortsword/gear_weapon_shortsword_dead_SW.png.import
design/reference/hero_gear_weapon/shortsword/gear_weapon_shortsword_dead_W.png
design/reference/hero_gear_weapon/shortsword/gear_weapon_shortsword_dead_W.png.import
design/reference/hero_gear_weapon/shortsword/gear_weapon_shortsword_hurt_E.png
design/reference/hero_gear_weapon/shortsword/gear_weapon_shortsword_hurt_E.png.import
design/reference/hero_gear_weapon/shortsword/gear_weapon_shortsword_hurt_N.png
design/reference/hero_gear_weapon/shortsword/gear_weapon_shortsword_hurt_N.png.import
design/reference/hero_gear_weapon/shortsword/gear_weapon_shortsword_hurt_NE.png
design/reference/hero_gear_weapon/shortsword/gear_weapon_shortsword_hurt_NE.png.import
design/reference/hero_gear_weapon/shortsword/gear_weapon_shortsword_hurt_NW.png
design/reference/hero_gear_weapon/shortsword/gear_weapon_shortsword_hurt_NW.png.import
design/reference/hero_gear_weapon/shortsword/gear_weapon_shortsword_hurt_S.png
design/reference/hero_gear_weapon/shortsword/gear_weapon_shortsword_hurt_S.png.import
design/reference/hero_gear_weapon/shortsword/gear_weapon_shortsword_hurt_SE.png
design/reference/hero_gear_weapon/shortsword/gear_weapon_shortsword_hurt_SE.png.import
design/reference/hero_gear_weapon/shortsword/gear_weapon_shortsword_hurt_SW.png
design/reference/hero_gear_weapon/shortsword/gear_weapon_shortsword_hurt_SW.png.import
design/reference/hero_gear_weapon/shortsword/gear_weapon_shortsword_hurt_W.png
design/reference/hero_gear_weapon/shortsword/gear_weapon_shortsword_hurt_W.png.import
design/reference/hero_gear_weapon/shortsword/gear_weapon_shortsword_idle_E.png
design/reference/hero_gear_weapon/shortsword/gear_weapon_shortsword_idle_E.png.import
design/reference/hero_gear_weapon/shortsword/gear_weapon_shortsword_idle_N.png
design/reference/hero_gear_weapon/shortsword/gear_weapon_shortsword_idle_N.png.import
design/reference/hero_gear_weapon/shortsword/gear_weapon_shortsword_idle_NE.png
design/reference/hero_gear_weapon/shortsword/gear_weapon_shortsword_idle_NE.png.import
design/reference/hero_gear_weapon/shortsword/gear_weapon_shortsword_idle_NW.png
design/reference/hero_gear_weapon/shortsword/gear_weapon_shortsword_idle_NW.png.import
design/reference/hero_gear_weapon/shortsword/gear_weapon_shortsword_idle_S.png
design/reference/hero_gear_weapon/shortsword/gear_weapon_shortsword_idle_S.png.import
design/reference/hero_gear_weapon/shortsword/gear_weapon_shortsword_idle_SE.png
design/reference/hero_gear_weapon/shortsword/gear_weapon_shortsword_idle_SE.png.import
design/reference/hero_gear_weapon/shortsword/gear_weapon_shortsword_idle_SW.png
design/reference/hero_gear_weapon/shortsword/gear_weapon_shortsword_idle_SW.png.import
design/reference/hero_gear_weapon/shortsword/gear_weapon_shortsword_idle_W.png
design/reference/hero_gear_weapon/shortsword/gear_weapon_shortsword_idle_W.png.import
design/reference/hero_gear_weapon/shortsword/gear_weapon_shortsword_walk_E.png
design/reference/hero_gear_weapon/shortsword/gear_weapon_shortsword_walk_E.png.import
design/reference/hero_gear_weapon/shortsword/gear_weapon_shortsword_walk_N.png
design/reference/hero_gear_weapon/shortsword/gear_weapon_shortsword_walk_N.png.import
design/reference/hero_gear_weapon/shortsword/gear_weapon_shortsword_walk_NE.png
design/reference/hero_gear_weapon/shortsword/gear_weapon_shortsword_walk_NE.png.import
design/reference/hero_gear_weapon/shortsword/gear_weapon_shortsword_walk_NW.png
design/reference/hero_gear_weapon/shortsword/gear_weapon_shortsword_walk_NW.png.import
design/reference/hero_gear_weapon/shortsword/gear_weapon_shortsword_walk_S.png
design/reference/hero_gear_weapon/shortsword/gear_weapon_shortsword_walk_S.png.import
design/reference/hero_gear_weapon/shortsword/gear_weapon_shortsword_walk_SE.png
design/reference/hero_gear_weapon/shortsword/gear_weapon_shortsword_walk_SE.png.import
design/reference/hero_gear_weapon/shortsword/gear_weapon_shortsword_walk_SW.png
design/reference/hero_gear_weapon/shortsword/gear_weapon_shortsword_walk_SW.png.import
design/reference/hero_gear_weapon/shortsword/gear_weapon_shortsword_walk_W.png
design/reference/hero_gear_weapon/shortsword/gear_weapon_shortsword_walk_W.png.import
design/reference/hero_gear_weapon/tachi/gear_weapon_tachi_attack_E.png
design/reference/hero_gear_weapon/tachi/gear_weapon_tachi_attack_E.png.import
design/reference/hero_gear_weapon/tachi/gear_weapon_tachi_attack_N.png
design/reference/hero_gear_weapon/tachi/gear_weapon_tachi_attack_N.png.import
design/reference/hero_gear_weapon/tachi/gear_weapon_tachi_attack_NE.png
design/reference/hero_gear_weapon/tachi/gear_weapon_tachi_attack_NE.png.import
design/reference/hero_gear_weapon/tachi/gear_weapon_tachi_attack_NW.png
design/reference/hero_gear_weapon/tachi/gear_weapon_tachi_attack_NW.png.import
design/reference/hero_gear_weapon/tachi/gear_weapon_tachi_attack_S.png
design/reference/hero_gear_weapon/tachi/gear_weapon_tachi_attack_S.png.import
design/reference/hero_gear_weapon/tachi/gear_weapon_tachi_attack_SE.png
design/reference/hero_gear_weapon/tachi/gear_weapon_tachi_attack_SE.png.import
design/reference/hero_gear_weapon/tachi/gear_weapon_tachi_attack_SW.png
design/reference/hero_gear_weapon/tachi/gear_weapon_tachi_attack_SW.png.import
design/reference/hero_gear_weapon/tachi/gear_weapon_tachi_attack_W.png
design/reference/hero_gear_weapon/tachi/gear_weapon_tachi_attack_W.png.import
design/reference/hero_gear_weapon/tachi/gear_weapon_tachi_dead_E.png
design/reference/hero_gear_weapon/tachi/gear_weapon_tachi_dead_E.png.import
design/reference/hero_gear_weapon/tachi/gear_weapon_tachi_dead_N.png
design/reference/hero_gear_weapon/tachi/gear_weapon_tachi_dead_N.png.import
design/reference/hero_gear_weapon/tachi/gear_weapon_tachi_dead_NE.png
design/reference/hero_gear_weapon/tachi/gear_weapon_tachi_dead_NE.png.import
design/reference/hero_gear_weapon/tachi/gear_weapon_tachi_dead_NW.png
design/reference/hero_gear_weapon/tachi/gear_weapon_tachi_dead_NW.png.import
design/reference/hero_gear_weapon/tachi/gear_weapon_tachi_dead_S.png
design/reference/hero_gear_weapon/tachi/gear_weapon_tachi_dead_S.png.import
design/reference/hero_gear_weapon/tachi/gear_weapon_tachi_dead_SE.png
design/reference/hero_gear_weapon/tachi/gear_weapon_tachi_dead_SE.png.import
design/reference/hero_gear_weapon/tachi/gear_weapon_tachi_dead_SW.png
design/reference/hero_gear_weapon/tachi/gear_weapon_tachi_dead_SW.png.import
design/reference/hero_gear_weapon/tachi/gear_weapon_tachi_dead_W.png
design/reference/hero_gear_weapon/tachi/gear_weapon_tachi_dead_W.png.import
design/reference/hero_gear_weapon/tachi/gear_weapon_tachi_hurt_E.png
design/reference/hero_gear_weapon/tachi/gear_weapon_tachi_hurt_E.png.import
design/reference/hero_gear_weapon/tachi/gear_weapon_tachi_hurt_N.png
design/reference/hero_gear_weapon/tachi/gear_weapon_tachi_hurt_N.png.import
design/reference/hero_gear_weapon/tachi/gear_weapon_tachi_hurt_NE.png
design/reference/hero_gear_weapon/tachi/gear_weapon_tachi_hurt_NE.png.import
design/reference/hero_gear_weapon/tachi/gear_weapon_tachi_hurt_NW.png
design/reference/hero_gear_weapon/tachi/gear_weapon_tachi_hurt_NW.png.import
design/reference/hero_gear_weapon/tachi/gear_weapon_tachi_hurt_S.png
design/reference/hero_gear_weapon/tachi/gear_weapon_tachi_hurt_S.png.import
design/reference/hero_gear_weapon/tachi/gear_weapon_tachi_hurt_SE.png
design/reference/hero_gear_weapon/tachi/gear_weapon_tachi_hurt_SE.png.import
design/reference/hero_gear_weapon/tachi/gear_weapon_tachi_hurt_SW.png
design/reference/hero_gear_weapon/tachi/gear_weapon_tachi_hurt_SW.png.import
design/reference/hero_gear_weapon/tachi/gear_weapon_tachi_hurt_W.png
design/reference/hero_gear_weapon/tachi/gear_weapon_tachi_hurt_W.png.import
design/reference/hero_gear_weapon/tachi/gear_weapon_tachi_idle_E.png
design/reference/hero_gear_weapon/tachi/gear_weapon_tachi_idle_E.png.import
design/reference/hero_gear_weapon/tachi/gear_weapon_tachi_idle_N.png
design/reference/hero_gear_weapon/tachi/gear_weapon_tachi_idle_N.png.import
design/reference/hero_gear_weapon/tachi/gear_weapon_tachi_idle_NE.png
design/reference/hero_gear_weapon/tachi/gear_weapon_tachi_idle_NE.png.import
design/reference/hero_gear_weapon/tachi/gear_weapon_tachi_idle_NW.png
design/reference/hero_gear_weapon/tachi/gear_weapon_tachi_idle_NW.png.import
design/reference/hero_gear_weapon/tachi/gear_weapon_tachi_idle_S.png
design/reference/hero_gear_weapon/tachi/gear_weapon_tachi_idle_S.png.import
design/reference/hero_gear_weapon/tachi/gear_weapon_tachi_idle_SE.png
design/reference/hero_gear_weapon/tachi/gear_weapon_tachi_idle_SE.png.import
design/reference/hero_gear_weapon/tachi/gear_weapon_tachi_idle_SW.png
design/reference/hero_gear_weapon/tachi/gear_weapon_tachi_idle_SW.png.import
design/reference/hero_gear_weapon/tachi/gear_weapon_tachi_idle_W.png
design/reference/hero_gear_weapon/tachi/gear_weapon_tachi_idle_W.png.import
design/reference/hero_gear_weapon/tachi/gear_weapon_tachi_walk_E.png
design/reference/hero_gear_weapon/tachi/gear_weapon_tachi_walk_E.png.import
design/reference/hero_gear_weapon/tachi/gear_weapon_tachi_walk_N.png
design/reference/hero_gear_weapon/tachi/gear_weapon_tachi_walk_N.png.import
design/reference/hero_gear_weapon/tachi/gear_weapon_tachi_walk_NE.png
design/reference/hero_gear_weapon/tachi/gear_weapon_tachi_walk_NE.png.import
design/reference/hero_gear_weapon/tachi/gear_weapon_tachi_walk_NW.png
design/reference/hero_gear_weapon/tachi/gear_weapon_tachi_walk_NW.png.import
design/reference/hero_gear_weapon/tachi/gear_weapon_tachi_walk_S.png
design/reference/hero_gear_weapon/tachi/gear_weapon_tachi_walk_S.png.import
design/reference/hero_gear_weapon/tachi/gear_weapon_tachi_walk_SE.png
design/reference/hero_gear_weapon/tachi/gear_weapon_tachi_walk_SE.png.import
design/reference/hero_gear_weapon/tachi/gear_weapon_tachi_walk_SW.png
design/reference/hero_gear_weapon/tachi/gear_weapon_tachi_walk_SW.png.import
design/reference/hero_gear_weapon/tachi/gear_weapon_tachi_walk_W.png
design/reference/hero_gear_weapon/tachi/gear_weapon_tachi_walk_W.png.import
design/reference/hero_gear_weapon/waraxe/gear_weapon_waraxe_attack_E.png
design/reference/hero_gear_weapon/waraxe/gear_weapon_waraxe_attack_E.png.import
design/reference/hero_gear_weapon/waraxe/gear_weapon_waraxe_attack_N.png
design/reference/hero_gear_weapon/waraxe/gear_weapon_waraxe_attack_N.png.import
design/reference/hero_gear_weapon/waraxe/gear_weapon_waraxe_attack_NE.png
design/reference/hero_gear_weapon/waraxe/gear_weapon_waraxe_attack_NE.png.import
design/reference/hero_gear_weapon/waraxe/gear_weapon_waraxe_attack_NW.png
design/reference/hero_gear_weapon/waraxe/gear_weapon_waraxe_attack_NW.png.import
design/reference/hero_gear_weapon/waraxe/gear_weapon_waraxe_attack_S.png
design/reference/hero_gear_weapon/waraxe/gear_weapon_waraxe_attack_S.png.import
design/reference/hero_gear_weapon/waraxe/gear_weapon_waraxe_attack_SE.png
design/reference/hero_gear_weapon/waraxe/gear_weapon_waraxe_attack_SE.png.import
design/reference/hero_gear_weapon/waraxe/gear_weapon_waraxe_attack_SW.png
design/reference/hero_gear_weapon/waraxe/gear_weapon_waraxe_attack_SW.png.import
design/reference/hero_gear_weapon/waraxe/gear_weapon_waraxe_attack_W.png
design/reference/hero_gear_weapon/waraxe/gear_weapon_waraxe_attack_W.png.import
design/reference/hero_gear_weapon/waraxe/gear_weapon_waraxe_dead_E.png
design/reference/hero_gear_weapon/waraxe/gear_weapon_waraxe_dead_E.png.import
design/reference/hero_gear_weapon/waraxe/gear_weapon_waraxe_dead_N.png
design/reference/hero_gear_weapon/waraxe/gear_weapon_waraxe_dead_N.png.import
design/reference/hero_gear_weapon/waraxe/gear_weapon_waraxe_dead_NE.png
design/reference/hero_gear_weapon/waraxe/gear_weapon_waraxe_dead_NE.png.import
design/reference/hero_gear_weapon/waraxe/gear_weapon_waraxe_dead_NW.png
design/reference/hero_gear_weapon/waraxe/gear_weapon_waraxe_dead_NW.png.import
design/reference/hero_gear_weapon/waraxe/gear_weapon_waraxe_dead_S.png
design/reference/hero_gear_weapon/waraxe/gear_weapon_waraxe_dead_S.png.import
design/reference/hero_gear_weapon/waraxe/gear_weapon_waraxe_dead_SE.png
design/reference/hero_gear_weapon/waraxe/gear_weapon_waraxe_dead_SE.png.import
design/reference/hero_gear_weapon/waraxe/gear_weapon_waraxe_dead_SW.png
design/reference/hero_gear_weapon/waraxe/gear_weapon_waraxe_dead_SW.png.import
design/reference/hero_gear_weapon/waraxe/gear_weapon_waraxe_dead_W.png
design/reference/hero_gear_weapon/waraxe/gear_weapon_waraxe_dead_W.png.import
design/reference/hero_gear_weapon/waraxe/gear_weapon_waraxe_hurt_E.png
design/reference/hero_gear_weapon/waraxe/gear_weapon_waraxe_hurt_E.png.import
design/reference/hero_gear_weapon/waraxe/gear_weapon_waraxe_hurt_N.png
design/reference/hero_gear_weapon/waraxe/gear_weapon_waraxe_hurt_N.png.import
design/reference/hero_gear_weapon/waraxe/gear_weapon_waraxe_hurt_NE.png
design/reference/hero_gear_weapon/waraxe/gear_weapon_waraxe_hurt_NE.png.import
design/reference/hero_gear_weapon/waraxe/gear_weapon_waraxe_hurt_NW.png
design/reference/hero_gear_weapon/waraxe/gear_weapon_waraxe_hurt_NW.png.import
design/reference/hero_gear_weapon/waraxe/gear_weapon_waraxe_hurt_S.png
design/reference/hero_gear_weapon/waraxe/gear_weapon_waraxe_hurt_S.png.import
design/reference/hero_gear_weapon/waraxe/gear_weapon_waraxe_hurt_SE.png
design/reference/hero_gear_weapon/waraxe/gear_weapon_waraxe_hurt_SE.png.import
design/reference/hero_gear_weapon/waraxe/gear_weapon_waraxe_hurt_SW.png
design/reference/hero_gear_weapon/waraxe/gear_weapon_waraxe_hurt_SW.png.import
design/reference/hero_gear_weapon/waraxe/gear_weapon_waraxe_hurt_W.png
design/reference/hero_gear_weapon/waraxe/gear_weapon_waraxe_hurt_W.png.import
design/reference/hero_gear_weapon/waraxe/gear_weapon_waraxe_idle_E.png
design/reference/hero_gear_weapon/waraxe/gear_weapon_waraxe_idle_E.png.import
design/reference/hero_gear_weapon/waraxe/gear_weapon_waraxe_idle_N.png
design/reference/hero_gear_weapon/waraxe/gear_weapon_waraxe_idle_N.png.import
design/reference/hero_gear_weapon/waraxe/gear_weapon_waraxe_idle_NE.png
design/reference/hero_gear_weapon/waraxe/gear_weapon_waraxe_idle_NE.png.import
design/reference/hero_gear_weapon/waraxe/gear_weapon_waraxe_idle_NW.png
design/reference/hero_gear_weapon/waraxe/gear_weapon_waraxe_idle_NW.png.import
design/reference/hero_gear_weapon/waraxe/gear_weapon_waraxe_idle_S.png
design/reference/hero_gear_weapon/waraxe/gear_weapon_waraxe_idle_S.png.import
design/reference/hero_gear_weapon/waraxe/gear_weapon_waraxe_idle_SE.png
design/reference/hero_gear_weapon/waraxe/gear_weapon_waraxe_idle_SE.png.import
design/reference/hero_gear_weapon/waraxe/gear_weapon_waraxe_idle_SW.png
design/reference/hero_gear_weapon/waraxe/gear_weapon_waraxe_idle_SW.png.import
design/reference/hero_gear_weapon/waraxe/gear_weapon_waraxe_idle_W.png
design/reference/hero_gear_weapon/waraxe/gear_weapon_waraxe_idle_W.png.import
design/reference/hero_gear_weapon/waraxe/gear_weapon_waraxe_walk_E.png
design/reference/hero_gear_weapon/waraxe/gear_weapon_waraxe_walk_E.png.import
design/reference/hero_gear_weapon/waraxe/gear_weapon_waraxe_walk_N.png
design/reference/hero_gear_weapon/waraxe/gear_weapon_waraxe_walk_N.png.import
design/reference/hero_gear_weapon/waraxe/gear_weapon_waraxe_walk_NE.png
design/reference/hero_gear_weapon/waraxe/gear_weapon_waraxe_walk_NE.png.import
design/reference/hero_gear_weapon/waraxe/gear_weapon_waraxe_walk_NW.png
design/reference/hero_gear_weapon/waraxe/gear_weapon_waraxe_walk_NW.png.import
design/reference/hero_gear_weapon/waraxe/gear_weapon_waraxe_walk_S.png
design/reference/hero_gear_weapon/waraxe/gear_weapon_waraxe_walk_S.png.import
design/reference/hero_gear_weapon/waraxe/gear_weapon_waraxe_walk_SE.png
design/reference/hero_gear_weapon/waraxe/gear_weapon_waraxe_walk_SE.png.import
design/reference/hero_gear_weapon/waraxe/gear_weapon_waraxe_walk_SW.png
design/reference/hero_gear_weapon/waraxe/gear_weapon_waraxe_walk_SW.png.import
design/reference/hero_gear_weapon/waraxe/gear_weapon_waraxe_walk_W.png
design/reference/hero_gear_weapon/waraxe/gear_weapon_waraxe_walk_W.png.import
design/reference/hero_ref_frames/hero_walk_E_f0.png
design/reference/hero_ref_frames/hero_walk_E_f0.png.import
design/reference/hero_ref_frames/hero_walk_S_f0.png
design/reference/hero_ref_frames/hero_walk_S_f0.png.import
design/reference/hero_se_actions/_walk_SE_f1.png
design/reference/hero_se_actions/_walk_SE_f1.png.import
design/reference/hero_se_actions/combat_actions_manifest.json
design/reference/hero_se_actions/preview_attack.png
design/reference/hero_se_actions/preview_attack.png.import
design/reference/hero_se_actions/preview_dead.png
design/reference/hero_se_actions/preview_dead.png.import
design/reference/hero_se_actions/preview_hurt.png
design/reference/hero_se_actions/preview_hurt.png.import
design/reference/hero_se_actions/preview_idle.png
design/reference/hero_se_actions/preview_idle.png.import
design/reference/hero_se_actions/frames/attack/hero_attack_se_f0.png
design/reference/hero_se_actions/frames/attack/hero_attack_se_f0.png.import
design/reference/hero_se_actions/frames/attack/hero_attack_se_f1.png
design/reference/hero_se_actions/frames/attack/hero_attack_se_f1.png.import
design/reference/hero_se_actions/frames/attack/hero_attack_se_f2.png
design/reference/hero_se_actions/frames/attack/hero_attack_se_f2.png.import
design/reference/hero_se_actions/frames/attack/hero_attack_se_f3.png
design/reference/hero_se_actions/frames/attack/hero_attack_se_f3.png.import
design/reference/hero_se_actions/frames/attack/hero_attack_se_f4.png
design/reference/hero_se_actions/frames/attack/hero_attack_se_f4.png.import
design/reference/hero_se_actions/frames/attack/hero_attack_se_f5.png
design/reference/hero_se_actions/frames/attack/hero_attack_se_f5.png.import
design/reference/hero_se_actions/frames/attack/hero_attack_se_f6.png
design/reference/hero_se_actions/frames/attack/hero_attack_se_f6.png.import
design/reference/hero_se_actions/frames/attack/hero_attack_se_f7.png
design/reference/hero_se_actions/frames/attack/hero_attack_se_f7.png.import
design/reference/hero_se_actions/frames/dead/hero_dead_se_f0.png
design/reference/hero_se_actions/frames/dead/hero_dead_se_f0.png.import
design/reference/hero_se_actions/frames/dead/hero_dead_se_f1.png
design/reference/hero_se_actions/frames/dead/hero_dead_se_f1.png.import
design/reference/hero_se_actions/frames/dead/hero_dead_se_f2.png
design/reference/hero_se_actions/frames/dead/hero_dead_se_f2.png.import
design/reference/hero_se_actions/frames/dead/hero_dead_se_f3.png
design/reference/hero_se_actions/frames/dead/hero_dead_se_f3.png.import
design/reference/hero_se_actions/frames/dead/hero_dead_se_f4.png
design/reference/hero_se_actions/frames/dead/hero_dead_se_f4.png.import
design/reference/hero_se_actions/frames/dead/hero_dead_se_f5.png
design/reference/hero_se_actions/frames/dead/hero_dead_se_f5.png.import
design/reference/hero_se_actions/frames/dead/hero_dead_se_f6.png
design/reference/hero_se_actions/frames/dead/hero_dead_se_f6.png.import
design/reference/hero_se_actions/frames/dead/hero_dead_se_f7.png
design/reference/hero_se_actions/frames/dead/hero_dead_se_f7.png.import
design/reference/hero_se_actions/frames/hurt/hero_hurt_se_f0.png
design/reference/hero_se_actions/frames/hurt/hero_hurt_se_f0.png.import
design/reference/hero_se_actions/frames/hurt/hero_hurt_se_f1.png
design/reference/hero_se_actions/frames/hurt/hero_hurt_se_f1.png.import
design/reference/hero_se_actions/frames/hurt/hero_hurt_se_f2.png
design/reference/hero_se_actions/frames/hurt/hero_hurt_se_f2.png.import
design/reference/hero_se_actions/frames/hurt/hero_hurt_se_f3.png
design/reference/hero_se_actions/frames/hurt/hero_hurt_se_f3.png.import
design/reference/hero_se_actions/frames/idle/hero_idle_se_f0.png
design/reference/hero_se_actions/frames/idle/hero_idle_se_f0.png.import
design/reference/hero_se_actions/frames/idle/hero_idle_se_f1.png
design/reference/hero_se_actions/frames/idle/hero_idle_se_f1.png.import
design/reference/hero_se_actions/frames/idle/hero_idle_se_f2.png
design/reference/hero_se_actions/frames/idle/hero_idle_se_f2.png.import
design/reference/hero_se_actions/frames/idle/hero_idle_se_f3.png
design/reference/hero_se_actions/frames/idle/hero_idle_se_f3.png.import
design/reference/hero_se_actions/frames/idle/hero_idle_se_f4.png
design/reference/hero_se_actions/frames/idle/hero_idle_se_f4.png.import
design/reference/hero_se_actions/frames/idle/hero_idle_se_f5.png
design/reference/hero_se_actions/frames/idle/hero_idle_se_f5.png.import
design/reference/hero_se_actions/frames/idle/hero_idle_se_f6.png
design/reference/hero_se_actions/frames/idle/hero_idle_se_f6.png.import
design/reference/hero_se_actions/frames/idle/hero_idle_se_f7.png
design/reference/hero_se_actions/frames/idle/hero_idle_se_f7.png.import
design/reference/hero_se_actions/sheets/hero_attack_se_4096x576.png
design/reference/hero_se_actions/sheets/hero_attack_se_4096x576.png.import
design/reference/hero_se_actions/sheets/hero_dead_se_4096x576.png
design/reference/hero_se_actions/sheets/hero_dead_se_4096x576.png.import
design/reference/hero_se_actions/sheets/hero_hurt_se_2048x576.png
design/reference/hero_se_actions/sheets/hero_hurt_se_2048x576.png.import
design/reference/hero_se_actions/sheets/hero_idle_se_4096x576.png
design/reference/hero_se_actions/sheets/hero_idle_se_4096x576.png.import
design/reference/hero_se_actions_8f/combat_actions_manifest.json
design/reference/hero_se_actions_8f/preview_hurt_8f.miora
design/reference/hero_se_actions_8f/preview_hurt_8f.png
design/reference/hero_se_actions_8f/preview_hurt_8f.png.import
design/reference/hero_se_actions_8f/frames/attack/hero_attack_se_f0.png
design/reference/hero_se_actions_8f/frames/attack/hero_attack_se_f0.png.import
design/reference/hero_se_actions_8f/frames/attack/hero_attack_se_f1.png
design/reference/hero_se_actions_8f/frames/attack/hero_attack_se_f1.png.import
design/reference/hero_se_actions_8f/frames/attack/hero_attack_se_f2.png
design/reference/hero_se_actions_8f/frames/attack/hero_attack_se_f2.png.import
design/reference/hero_se_actions_8f/frames/attack/hero_attack_se_f3.png
design/reference/hero_se_actions_8f/frames/attack/hero_attack_se_f3.png.import
design/reference/hero_se_actions_8f/frames/attack/hero_attack_se_f4.png
design/reference/hero_se_actions_8f/frames/attack/hero_attack_se_f4.png.import
design/reference/hero_se_actions_8f/frames/attack/hero_attack_se_f5.png
design/reference/hero_se_actions_8f/frames/attack/hero_attack_se_f5.png.import
design/reference/hero_se_actions_8f/frames/attack/hero_attack_se_f6.png
design/reference/hero_se_actions_8f/frames/attack/hero_attack_se_f6.png.import
design/reference/hero_se_actions_8f/frames/attack/hero_attack_se_f7.png
design/reference/hero_se_actions_8f/frames/attack/hero_attack_se_f7.png.import
design/reference/hero_se_actions_8f/frames/dead/hero_dead_se_f0.png
design/reference/hero_se_actions_8f/frames/dead/hero_dead_se_f0.png.import
design/reference/hero_se_actions_8f/frames/dead/hero_dead_se_f1.png
design/reference/hero_se_actions_8f/frames/dead/hero_dead_se_f1.png.import
design/reference/hero_se_actions_8f/frames/dead/hero_dead_se_f2.png
design/reference/hero_se_actions_8f/frames/dead/hero_dead_se_f2.png.import
design/reference/hero_se_actions_8f/frames/dead/hero_dead_se_f3.png
design/reference/hero_se_actions_8f/frames/dead/hero_dead_se_f3.png.import
design/reference/hero_se_actions_8f/frames/dead/hero_dead_se_f4.png
design/reference/hero_se_actions_8f/frames/dead/hero_dead_se_f4.png.import
design/reference/hero_se_actions_8f/frames/dead/hero_dead_se_f5.png
design/reference/hero_se_actions_8f/frames/dead/hero_dead_se_f5.png.import
design/reference/hero_se_actions_8f/frames/dead/hero_dead_se_f6.png
design/reference/hero_se_actions_8f/frames/dead/hero_dead_se_f6.png.import
design/reference/hero_se_actions_8f/frames/dead/hero_dead_se_f7.png
design/reference/hero_se_actions_8f/frames/dead/hero_dead_se_f7.png.import
design/reference/hero_se_actions_8f/frames/hurt/hero_hurt_se_f0.png
design/reference/hero_se_actions_8f/frames/hurt/hero_hurt_se_f0.png.import
design/reference/hero_se_actions_8f/frames/hurt/hero_hurt_se_f1.png
design/reference/hero_se_actions_8f/frames/hurt/hero_hurt_se_f1.png.import
design/reference/hero_se_actions_8f/frames/hurt/hero_hurt_se_f2.png
design/reference/hero_se_actions_8f/frames/hurt/hero_hurt_se_f2.png.import
design/reference/hero_se_actions_8f/frames/hurt/hero_hurt_se_f3.png
design/reference/hero_se_actions_8f/frames/hurt/hero_hurt_se_f3.png.import
design/reference/hero_se_actions_8f/frames/hurt/hero_hurt_se_f4.png
design/reference/hero_se_actions_8f/frames/hurt/hero_hurt_se_f4.png.import
design/reference/hero_se_actions_8f/frames/hurt/hero_hurt_se_f5.png
design/reference/hero_se_actions_8f/frames/hurt/hero_hurt_se_f5.png.import
design/reference/hero_se_actions_8f/frames/hurt/hero_hurt_se_f6.png
design/reference/hero_se_actions_8f/frames/hurt/hero_hurt_se_f6.png.import
design/reference/hero_se_actions_8f/frames/hurt/hero_hurt_se_f7.png
design/reference/hero_se_actions_8f/frames/hurt/hero_hurt_se_f7.png.import
design/reference/hero_se_actions_8f/frames/idle/hero_idle_se_f0.png
design/reference/hero_se_actions_8f/frames/idle/hero_idle_se_f0.png.import
design/reference/hero_se_actions_8f/frames/idle/hero_idle_se_f1.png
design/reference/hero_se_actions_8f/frames/idle/hero_idle_se_f1.png.import
design/reference/hero_se_actions_8f/frames/idle/hero_idle_se_f2.png
design/reference/hero_se_actions_8f/frames/idle/hero_idle_se_f2.png.import
design/reference/hero_se_actions_8f/frames/idle/hero_idle_se_f3.png
design/reference/hero_se_actions_8f/frames/idle/hero_idle_se_f3.png.import
design/reference/hero_se_actions_8f/frames/idle/hero_idle_se_f4.png
design/reference/hero_se_actions_8f/frames/idle/hero_idle_se_f4.png.import
design/reference/hero_se_actions_8f/frames/idle/hero_idle_se_f5.png
design/reference/hero_se_actions_8f/frames/idle/hero_idle_se_f5.png.import
design/reference/hero_se_actions_8f/frames/idle/hero_idle_se_f6.png
design/reference/hero_se_actions_8f/frames/idle/hero_idle_se_f6.png.import
design/reference/hero_se_actions_8f/frames/idle/hero_idle_se_f7.png
design/reference/hero_se_actions_8f/frames/idle/hero_idle_se_f7.png.import
design/reference/hero_se_actions_8f/sheets/hero_attack_se_4096x576.png
design/reference/hero_se_actions_8f/sheets/hero_attack_se_4096x576.png.import
design/reference/hero_se_actions_8f/sheets/hero_dead_se_4096x576.png
design/reference/hero_se_actions_8f/sheets/hero_dead_se_4096x576.png.import
design/reference/hero_se_actions_8f/sheets/hero_hurt_se_4096x576.png
design/reference/hero_se_actions_8f/sheets/hero_hurt_se_4096x576.png.import
design/reference/hero_se_actions_8f/sheets/hero_idle_se_4096x576.png
design/reference/hero_se_actions_8f/sheets/hero_idle_se_4096x576.png.import
design/reference/map_terrain_v1/ingame_focus.png
design/reference/map_terrain_v1/ingame_focus.png.import
design/reference/map_terrain_v1/ingame_overview.png
design/reference/map_terrain_v1/ingame_overview.png.import
design/reference/map_terrain_v1/objects_on_tiles@2x.png
design/reference/map_terrain_v1/objects_on_tiles@2x.png.import
design/reference/map_terrain_v1/seam_check@4x.png
design/reference/map_terrain_v1/seam_check@4x.png.import
design/reference/monster_style_sets/01_fire_candle_knights.jpg
design/reference/monster_style_sets/01_fire_candle_knights.jpg.import
design/reference/monster_style_sets/01_fire_candle_knights.miora
design/reference/monster_style_sets/02_void_purple_cult.jpg
design/reference/monster_style_sets/02_void_purple_cult.jpg.import
design/reference/monster_style_sets/03_sunfire_crimson_host.jpg
design/reference/monster_style_sets/03_sunfire_crimson_host.jpg.import
design/reference/monster_style_sets/04_frost_ice_blue.jpg
design/reference/monster_style_sets/04_frost_ice_blue.jpg.import
design/reference/monster_style_sets/05_frost_ice_blue_duplicate.jpg
design/reference/monster_style_sets/05_frost_ice_blue_duplicate.jpg.import
design/reference/monster_style_sets/06_blood_moon_crimson.jpg
design/reference/monster_style_sets/06_blood_moon_crimson.jpg.import
design/reference/monster_style_sets/07_poison_forest_green.jpg
design/reference/monster_style_sets/07_poison_forest_green.jpg.import
design/reference/p0_core_assets/crystal_on_tiles@2x.png
design/reference/p0_core_assets/crystal_on_tiles@2x.png.import
design/reference/p0_core_assets/ingame_broken.png
design/reference/p0_core_assets/ingame_broken.png.import
design/reference/p0_core_assets/ingame_scene.png
design/reference/p0_core_assets/ingame_scene.png.import
design/reference/p0_core_assets/ingame_vfx.png
design/reference/p0_core_assets/ingame_vfx.png.import
design/reference/p0_core_assets/mob_readability@2x.png
design/reference/p0_core_assets/mob_readability@2x.png.import
design/reference/p0_core_assets/tower_on_tiles@2x.png
design/reference/p0_core_assets/tower_on_tiles@2x.png.import
design/reference/p0_core_assets/vfx_on_tiles@2x.png
design/reference/p0_core_assets/vfx_on_tiles@2x.png.import
design/reference/p1_elemental_vfx/dark_impact_4x.png
design/reference/p1_elemental_vfx/dark_impact_4x.png.import
design/reference/p1_elemental_vfx/elements_impact_contact.png
design/reference/p1_elemental_vfx/elements_impact_contact.png.import
design/reference/p1_elemental_vfx/elements_on_tiles@2x.png
design/reference/p1_elemental_vfx/elements_on_tiles@2x.png.import
design/reference/p1_elemental_vfx/elements_shot_contact.png
design/reference/p1_elemental_vfx/elements_shot_contact.png.import
design/reference/p1_elemental_vfx/wind_shot_4x.png
design/reference/p1_elemental_vfx/wind_shot_4x.png.import
design/reference/pixellab_test/east_west_compare.png
design/reference/pixellab_test/east_west_compare.png.import
design/reference/pixellab_test/hand_hero_SE_idle_pro256_x6.png
design/reference/pixellab_test/hand_hero_SE_idle_pro256_x6.png.import
design/reference/pixellab_test/hand_south_x6.png
design/reference/pixellab_test/hand_south_x6.png.import
design/reference/pixellab_test/hero_8dir_sheet.png
design/reference/pixellab_test/hero_8dir_sheet.png.import
design/reference/pixellab_test/hero_SE_idle_pro256.png
design/reference/pixellab_test/hero_SE_idle_pro256.png.import
design/reference/pixellab_test/hero_SE_idle_pro256_zoom3.miora
design/reference/pixellab_test/hero_SE_idle_pro256_zoom3.png
design/reference/pixellab_test/hero_SE_idle_pro256_zoom3.png.import
design/reference/pixellab_test/hero_v2_8dir_sheet.png
design/reference/pixellab_test/hero_v2_8dir_sheet.png.import
design/reference/pixellab_test/measure.py
design/reference/pixellab_test/measure_pipeline.py
design/reference/pixellab_test/anchor_fix/south_gripfix_128.png
design/reference/pixellab_test/anchor_fix/south_gripfix_128.png.import
design/reference/pixellab_test/anchor_fix/south_gripfix_full_x3.png
design/reference/pixellab_test/anchor_fix/south_gripfix_full_x3.png.import
design/reference/pixellab_test/anchor_fix/south_gripfix_hand_x8.png
design/reference/pixellab_test/anchor_fix/south_gripfix_hand_x8.png.import
design/reference/pixellab_test/anchor_fix/south_gripfix_v1.png
design/reference/pixellab_test/anchor_fix/south_gripfix_v1.png.import
design/reference/pixellab_test/anim_v1/grip_compare.png
design/reference/pixellab_test/anim_v1/grip_compare.png.import
design/reference/pixellab_test/anim_v1/hand_f0_x8.png
design/reference/pixellab_test/anim_v1/hand_f0_x8.png.import
design/reference/pixellab_test/anim_v1/hand_f3_x8.png
design/reference/pixellab_test/anim_v1/hand_f3_x8.png.import
design/reference/pixellab_test/anim_v1/hand_f7_x8.png
design/reference/pixellab_test/anim_v1/hand_f7_x8.png.import
design/reference/pixellab_test/anim_v1/measure.py
design/reference/pixellab_test/anim_v1/walk_S_8f_sheet.png
design/reference/pixellab_test/anim_v1/walk_S_8f_sheet.png.import
design/reference/pixellab_test/anim_v1/south/0.png
design/reference/pixellab_test/anim_v1/south/0.png.import
design/reference/pixellab_test/anim_v1/south/1.png
design/reference/pixellab_test/anim_v1/south/1.png.import
design/reference/pixellab_test/anim_v1/south/2.png
design/reference/pixellab_test/anim_v1/south/2.png.import
design/reference/pixellab_test/anim_v1/south/3.png
design/reference/pixellab_test/anim_v1/south/3.png.import
design/reference/pixellab_test/anim_v1/south/4.png
design/reference/pixellab_test/anim_v1/south/4.png.import
design/reference/pixellab_test/anim_v1/south/5.png
design/reference/pixellab_test/anim_v1/south/5.png.import
design/reference/pixellab_test/anim_v1/south/6.png
design/reference/pixellab_test/anim_v1/south/6.png.import
design/reference/pixellab_test/anim_v1/south/7.png
design/reference/pixellab_test/anim_v1/south/7.png.import
design/reference/pixellab_test/anim_v1/upscale/hero_walk_S_8f.png
design/reference/pixellab_test/anim_v1/upscale/hero_walk_S_8f.png.import
design/reference/pixellab_test/rotations/east.png
design/reference/pixellab_test/rotations/east.png.import
design/reference/pixellab_test/rotations/north-east.png
design/reference/pixellab_test/rotations/north-east.png.import
design/reference/pixellab_test/rotations/north-west.png
design/reference/pixellab_test/rotations/north-west.png.import
design/reference/pixellab_test/rotations/north.png
design/reference/pixellab_test/rotations/north.png.import
design/reference/pixellab_test/rotations/south-east.png
design/reference/pixellab_test/rotations/south-east.png.import
design/reference/pixellab_test/rotations/south-west.png
design/reference/pixellab_test/rotations/south-west.png.import
design/reference/pixellab_test/rotations/south.png
design/reference/pixellab_test/rotations/south.png.import
design/reference/pixellab_test/rotations/west.png
design/reference/pixellab_test/rotations/west.png.import
design/reference/pixellab_test/upscale/hero_idle_SE_pipelineA.png
design/reference/pixellab_test/upscale/hero_idle_SE_pipelineA.png.import
design/reference/pixellab_test/upscale/hero_idle_SE_pipelineB_wrong.png
design/reference/pixellab_test/upscale/hero_idle_SE_pipelineB_wrong.png.import
design/reference/pixellab_test/upscale/v2/hero_walk_E.png
design/reference/pixellab_test/upscale/v2/hero_walk_E.png.import
design/reference/pixellab_test/upscale/v2/hero_walk_N.png
design/reference/pixellab_test/upscale/v2/hero_walk_N.png.import
design/reference/pixellab_test/upscale/v2/hero_walk_NE.png
design/reference/pixellab_test/upscale/v2/hero_walk_NE.png.import
design/reference/pixellab_test/upscale/v2/hero_walk_NW.png
design/reference/pixellab_test/upscale/v2/hero_walk_NW.png.import
design/reference/pixellab_test/upscale/v2/hero_walk_S.png
design/reference/pixellab_test/upscale/v2/hero_walk_S.png.import
design/reference/pixellab_test/upscale/v2/hero_walk_SE.png
design/reference/pixellab_test/upscale/v2/hero_walk_SE.png.import
design/reference/pixellab_test/upscale/v2/hero_walk_SW.png
design/reference/pixellab_test/upscale/v2/hero_walk_SW.png.import
design/reference/pixellab_test/upscale/v2/hero_walk_W.png
design/reference/pixellab_test/upscale/v2/hero_walk_W.png.import
design/reference/pixellab_test/v2_rotations/east.png
design/reference/pixellab_test/v2_rotations/east.png.import
design/reference/pixellab_test/v2_rotations/grip_east_x7.png
design/reference/pixellab_test/v2_rotations/grip_east_x7.png.import
design/reference/pixellab_test/v2_rotations/grip_south_x7.png
design/reference/pixellab_test/v2_rotations/grip_south_x7.png.import
design/reference/pixellab_test/v2_rotations/grip_west_x7.png
design/reference/pixellab_test/v2_rotations/grip_west_x7.png.import
design/reference/pixellab_test/v2_rotations/north-east.png
design/reference/pixellab_test/v2_rotations/north-east.png.import
design/reference/pixellab_test/v2_rotations/north-west.png
design/reference/pixellab_test/v2_rotations/north-west.png.import
design/reference/pixellab_test/v2_rotations/north.png
design/reference/pixellab_test/v2_rotations/north.png.import
design/reference/pixellab_test/v2_rotations/south-east.png
design/reference/pixellab_test/v2_rotations/south-east.png.import
design/reference/pixellab_test/v2_rotations/south-west.png
design/reference/pixellab_test/v2_rotations/south-west.png.import
design/reference/pixellab_test/v2_rotations/south.png
design/reference/pixellab_test/v2_rotations/south.png.import
design/reference/pixellab_test/v2_rotations/west.png
design/reference/pixellab_test/v2_rotations/west.png.import
design/reference/pixellab_test/wolf_ref/wolf_ref_side_pixflux_112x72.png
design/reference/pixellab_test/wolf_ref/wolf_ref_side_pixflux_112x72.png.import
design/reference/pixellab_test/wolf_ref/wolf_ref_side_pixflux_112x72_x4.png
design/reference/pixellab_test/wolf_ref/wolf_ref_side_pixflux_112x72_x4.png.import
design/reference/pixellab_test/wolf_v3/east.png
design/reference/pixellab_test/wolf_v3/east.png.import
design/reference/pixellab_test/wolf_v3/inengine_check.png
design/reference/pixellab_test/wolf_v3/inengine_check.png.import
design/reference/pixellab_test/wolf_v3/inengine_showcase.png
design/reference/pixellab_test/wolf_v3/inengine_showcase.png.import
design/reference/pixellab_test/wolf_v3/north.png
design/reference/pixellab_test/wolf_v3/north.png.import
design/reference/pixellab_test/wolf_v3/south.png
design/reference/pixellab_test/wolf_v3/south.png.import
design/reference/pixellab_test/wolf_v3/west.png
design/reference/pixellab_test/wolf_v3/west.png.import
design/reference/pixellab_test/wolf_v3/wolf_idle_south_sheet_x2.png
design/reference/pixellab_test/wolf_v3/wolf_idle_south_sheet_x2.png.import
design/reference/pixellab_test/wolf_v3/wolf_walk_south_sheet_x2.png
design/reference/pixellab_test/wolf_v3/wolf_walk_south_sheet_x2.png.import
design/reference/pixellab_test/wolf_v3/game_ready/manifest.json
design/reference/pixellab_test/wolf_v3/game_ready/preview_sheet.png
design/reference/pixellab_test/wolf_v3/game_ready/preview_sheet.png.import
design/reference/pixellab_test/wolf_v3/game_ready/wolf_idle_0.png
design/reference/pixellab_test/wolf_v3/game_ready/wolf_idle_0.png.import
design/reference/pixellab_test/wolf_v3/game_ready/wolf_idle_1.png
design/reference/pixellab_test/wolf_v3/game_ready/wolf_idle_1.png.import
design/reference/pixellab_test/wolf_v3/game_ready/wolf_idle_2.png
design/reference/pixellab_test/wolf_v3/game_ready/wolf_idle_2.png.import
design/reference/pixellab_test/wolf_v3/game_ready/wolf_idle_3.png
design/reference/pixellab_test/wolf_v3/game_ready/wolf_idle_3.png.import
design/reference/pixellab_test/wolf_v3/game_ready/wolf_idle_4.png
design/reference/pixellab_test/wolf_v3/game_ready/wolf_idle_4.png.import
design/reference/pixellab_test/wolf_v3/game_ready/wolf_idle_5.png
design/reference/pixellab_test/wolf_v3/game_ready/wolf_idle_5.png.import
design/reference/pixellab_test/wolf_v3/game_ready/wolf_idle_6.png
design/reference/pixellab_test/wolf_v3/game_ready/wolf_idle_6.png.import
design/reference/pixellab_test/wolf_v3/game_ready/wolf_idle_7.png
design/reference/pixellab_test/wolf_v3/game_ready/wolf_idle_7.png.import
design/reference/pixellab_test/wolf_v3/game_ready/wolf_idle_sheet.png
design/reference/pixellab_test/wolf_v3/game_ready/wolf_idle_sheet.png.import
design/reference/pixellab_test/wolf_v3/game_ready/wolf_walk_0.png
design/reference/pixellab_test/wolf_v3/game_ready/wolf_walk_0.png.import
design/reference/pixellab_test/wolf_v3/game_ready/wolf_walk_1.png
design/reference/pixellab_test/wolf_v3/game_ready/wolf_walk_1.png.import
design/reference/pixellab_test/wolf_v3/game_ready/wolf_walk_2.png
design/reference/pixellab_test/wolf_v3/game_ready/wolf_walk_2.png.import
design/reference/pixellab_test/wolf_v3/game_ready/wolf_walk_3.png
design/reference/pixellab_test/wolf_v3/game_ready/wolf_walk_3.png.import
design/reference/pixellab_test/wolf_v3/game_ready/wolf_walk_4.png
design/reference/pixellab_test/wolf_v3/game_ready/wolf_walk_4.png.import
design/reference/pixellab_test/wolf_v3/game_ready/wolf_walk_5.png
design/reference/pixellab_test/wolf_v3/game_ready/wolf_walk_5.png.import
design/reference/pixellab_test/wolf_v3/game_ready/wolf_walk_6.png
design/reference/pixellab_test/wolf_v3/game_ready/wolf_walk_6.png.import
design/reference/pixellab_test/wolf_v3/game_ready/wolf_walk_7.png
design/reference/pixellab_test/wolf_v3/game_ready/wolf_walk_7.png.import
design/reference/pixellab_test/wolf_v3/game_ready/wolf_walk_sheet.png
design/reference/pixellab_test/wolf_v3/game_ready/wolf_walk_sheet.png.import
design/reference/pixellab_test/wolf_v3/idle_south/f0.png
design/reference/pixellab_test/wolf_v3/idle_south/f0.png.import
design/reference/pixellab_test/wolf_v3/idle_south/f1.png
design/reference/pixellab_test/wolf_v3/idle_south/f1.png.import
design/reference/pixellab_test/wolf_v3/idle_south/f2.png
design/reference/pixellab_test/wolf_v3/idle_south/f2.png.import
design/reference/pixellab_test/wolf_v3/idle_south/f3.png
design/reference/pixellab_test/wolf_v3/idle_south/f3.png.import
design/reference/pixellab_test/wolf_v3/idle_south/f4.png
design/reference/pixellab_test/wolf_v3/idle_south/f4.png.import
design/reference/pixellab_test/wolf_v3/idle_south/f5.png
design/reference/pixellab_test/wolf_v3/idle_south/f5.png.import
design/reference/pixellab_test/wolf_v3/idle_south/f6.png
design/reference/pixellab_test/wolf_v3/idle_south/f6.png.import
design/reference/pixellab_test/wolf_v3/idle_south/f7.png
design/reference/pixellab_test/wolf_v3/idle_south/f7.png.import
design/reference/pixellab_test/wolf_v3/walk_south/f0.png
design/reference/pixellab_test/wolf_v3/walk_south/f0.png.import
design/reference/pixellab_test/wolf_v3/walk_south/f1.png
design/reference/pixellab_test/wolf_v3/walk_south/f1.png.import
design/reference/pixellab_test/wolf_v3/walk_south/f2.png
design/reference/pixellab_test/wolf_v3/walk_south/f2.png.import
design/reference/pixellab_test/wolf_v3/walk_south/f3.png
design/reference/pixellab_test/wolf_v3/walk_south/f3.png.import
design/reference/pixellab_test/wolf_v3/walk_south/f4.png
design/reference/pixellab_test/wolf_v3/walk_south/f4.png.import
design/reference/pixellab_test/wolf_v3/walk_south/f5.png
design/reference/pixellab_test/wolf_v3/walk_south/f5.png.import
design/reference/pixellab_test/wolf_v3/walk_south/f6.png
design/reference/pixellab_test/wolf_v3/walk_south/f6.png.import
design/reference/pixellab_test/wolf_v3/walk_south/f7.png
design/reference/pixellab_test/wolf_v3/walk_south/f7.png.import
design/reference/route_b_iso2d/hero_closeup.png
design/reference/route_b_iso2d/hero_closeup.png.import
design/reference/route_b_iso2d/ingame_follow.png
design/reference/route_b_iso2d/ingame_follow.png.import
design/reference/route_b_iso2d/ingame_overview.png
design/reference/route_b_iso2d/ingame_overview.png.import
design/rig-frames/walk_00.png
design/rig-frames/walk_00.png.import
design/rig-frames/walk_01.png
design/rig-frames/walk_01.png.import
design/rig-frames/walk_02.png
design/rig-frames/walk_02.png.import
design/rig-frames/walk_03.png
design/rig-frames/walk_03.png.import
design/rig-frames/walk_sheet.png
design/rig-frames/walk_sheet.png.import
design/ui-export/capture.log
design/ui-export/cover_bg_preview.png
design/ui-export/cover_bg_preview.png.import
design/ui-export/crystal_2x_preview.png
design/ui-export/crystal_2x_preview.png.import
design/ui-export/font_boss.png
design/ui-export/font_boss.png.import
design/ui-export/font_chapter.png
design/ui-export/font_chapter.png.import
design/ui-export/font_cover.png
design/ui-export/font_cover.png.import
design/ui-export/font_hud.png
design/ui-export/font_hud.png.import
design/ui-export/font_victory.png
design/ui-export/font_victory.png.import
design/ui-export/hero_frame_preview.png
design/ui-export/hero_frame_preview.png.import
design/ui-export/hero_portrait_cutout_styles_compare.miora
design/ui-export/hero_portrait_cutout_styles_compare.png
design/ui-export/hero_portrait_cutout_styles_compare.png.import
design/ui-export/hero_promo_cutout_styles_compare.png
design/ui-export/hero_promo_cutout_styles_compare.png.import
design/ui-export/pixel_font_preview.png
design/ui-export/pixel_font_preview.png.import
design/ui-export/pixel_title_preview.png
design/ui-export/pixel_title_preview.png.import
design/ui-export/review_cover.png
design/ui-export/review_cover.png.import
design/ui-export/review_dialogue.png
design/ui-export/review_dialogue.png.import
design/ui-export/review_wave1_chapter.png
design/ui-export/review_wave1_chapter.png.import
design/ui-export/review_wave1_hud.png
design/ui-export/review_wave1_hud.png.import
design/ui-export/shot_boss_intro.png
design/ui-export/shot_boss_intro.png.import
design/ui-export/shot_chapter_intro.png
design/ui-export/shot_chapter_intro.png.import
design/ui-export/shot_cover.png
design/ui-export/shot_cover.png.import
design/ui-export/shot_dialogue.png
design/ui-export/shot_dialogue.png.import
design/ui-export/shot_info_tree.png
design/ui-export/shot_info_tree.png.import
design/ui-export/shot_main_hud.png
design/ui-export/shot_main_hud.png.import
design/ui-export/shot_victory.png
design/ui-export/shot_victory.png.import
design/ui-export/ui_kit_contact.png
design/ui-export/ui_kit_contact.png.import
design/ui-export/v2_chapter.png
design/ui-export/v2_chapter.png.import
design/ui-export/v2_cover.miora
design/ui-export/v2_cover.png
design/ui-export/v2_cover.png.import
design/ui-export/v2_dialogue.png
design/ui-export/v2_dialogue.png.import
design/ui-export/v2_hud.png
design/ui-export/v2_hud.png.import
design/ui-export/talent/after_01_full.png
design/ui-export/talent/after_01_full.png.import
design/ui-export/talent/after_02_zoom.png
design/ui-export/talent/after_02_zoom.png.import
design/ui-export/talent/after_03_before_upgrade.png
design/ui-export/talent/after_03_before_upgrade.png.import
design/ui-export/talent/after_04_upgrade_flash.png
design/ui-export/talent/after_04_upgrade_flash.png.import
design/ui-export/talent/after_05_after_upgrade.png
design/ui-export/talent/after_05_after_upgrade.png.import
design/ui-export/talent/after_06_max_rank.png
design/ui-export/talent/after_06_max_rank.png.import
design/ui-export/talent/after_07_reset_confirm.png
design/ui-export/talent/after_07_reset_confirm.png.import
design/ui-export/talent/after_08_show_all.png
design/ui-export/talent/after_08_show_all.png.import
design/ui-export/talent/after_09_hero.miora
design/ui-export/talent/after_09_hero.png
design/ui-export/talent/after_09_hero.png.import
design/ui-export/talent/after_10_hero_zoom.png
design/ui-export/talent/after_10_hero_zoom.png.import
design/ui-export/talent/after_11_hero_all.png
design/ui-export/talent/after_11_hero_all.png.import
design/ui-export/talent/after_12_hero_confirm.png
design/ui-export/talent/after_12_hero_confirm.png.import
design/ui-export/talent/after_13_hero_legend.png
design/ui-export/talent/after_13_hero_legend.png.import
design/ui-export/talent/before_01_full.png
design/ui-export/talent/before_01_full.png.import
design/ui-export/talent/before_02_zoom.png
design/ui-export/talent/before_02_zoom.png.import
design/ui-export/talent/before_03_before_upgrade.png
design/ui-export/talent/before_03_before_upgrade.png.import
design/ui-export/talent/before_04_upgrade_flash.png
design/ui-export/talent/before_04_upgrade_flash.png.import
design/ui-export/talent/before_05_after_upgrade.png
design/ui-export/talent/before_05_after_upgrade.png.import
design/ui-export/talent/before_06_max_rank.png
design/ui-export/talent/before_06_max_rank.png.import
design/ui-export/talent/before_07_reset_confirm.png
design/ui-export/talent/before_07_reset_confirm.png.import
design/ui-export/talent/before_08_show_all.png
design/ui-export/talent/before_08_show_all.png.import
design/ui-export/talent/before_09_hero.png
design/ui-export/talent/before_09_hero.png.import
design/ui-export/talent/r1080_01_full.png
design/ui-export/talent/r1080_01_full.png.import
design/ui-export/talent/r1080_02_zoom.png
design/ui-export/talent/r1080_02_zoom.png.import
design/ui-export/talent/r1080_03_before_upgrade.png
design/ui-export/talent/r1080_03_before_upgrade.png.import
design/ui-export/talent/r1080_04_upgrade_flash.png
design/ui-export/talent/r1080_04_upgrade_flash.png.import
design/ui-export/talent/r1080_05_after_upgrade.png
design/ui-export/talent/r1080_05_after_upgrade.png.import
design/ui-export/talent/r1080_06_max_rank.png
design/ui-export/talent/r1080_06_max_rank.png.import
design/ui-export/talent/r1080_07_reset_confirm.png
design/ui-export/talent/r1080_07_reset_confirm.png.import
design/ui-export/talent/r1080_08_show_all.png
design/ui-export/talent/r1080_08_show_all.png.import
design/ui-export/talent/r1080_09_hero.png
design/ui-export/talent/r1080_09_hero.png.import
design/ui-export/talent/r1080_10_hero_all.png
design/ui-export/talent/r1080_10_hero_all.png.import
design/ui-export/talent/r1080_10_hero_zoom.png
design/ui-export/talent/r1080_10_hero_zoom.png.import
design/ui-export/talent/r1080_11_hero_all.png
design/ui-export/talent/r1080_11_hero_all.png.import
design/ui-export/talent/r1080_12_hero_confirm.png
design/ui-export/talent/r1080_12_hero_confirm.png.import
design/ui-export/talent/r1080_13_hero_legend.png
design/ui-export/talent/r1080_13_hero_legend.png.import
design/ui-export/talent/r1440_01_full.png
design/ui-export/talent/r1440_01_full.png.import
design/ui-export/talent/r1440_02_zoom.png
design/ui-export/talent/r1440_02_zoom.png.import
design/ui-export/talent/r1440_03_before_upgrade.png
design/ui-export/talent/r1440_03_before_upgrade.png.import
design/ui-export/talent/r1440_04_upgrade_flash.png
design/ui-export/talent/r1440_04_upgrade_flash.png.import
design/ui-export/talent/r1440_05_after_upgrade.png
design/ui-export/talent/r1440_05_after_upgrade.png.import
design/ui-export/talent/r1440_06_max_rank.png
design/ui-export/talent/r1440_06_max_rank.png.import
design/ui-export/talent/r1440_07_reset_confirm.png
design/ui-export/talent/r1440_07_reset_confirm.png.import
design/ui-export/talent/r1440_08_show_all.png
design/ui-export/talent/r1440_08_show_all.png.import
design/ui-export/talent/r1440_09_hero.png
design/ui-export/talent/r1440_09_hero.png.import
design/ui-export/talent/r1440_10_hero_all.png
design/ui-export/talent/r1440_10_hero_all.png.import
design/ui-export/talent/r1440_10_hero_zoom.png
design/ui-export/talent/r1440_10_hero_zoom.png.import
design/ui-export/talent/r1440_11_hero_all.png
design/ui-export/talent/r1440_11_hero_all.png.import
design/ui-export/talent/r1440_12_hero_confirm.png
design/ui-export/talent/r1440_12_hero_confirm.png.import
design/ui-export/talent/r1440_13_hero_legend.png
design/ui-export/talent/r1440_13_hero_legend.png.import
design/ui-export/talent/r720_01_full.png
design/ui-export/talent/r720_01_full.png.import
design/ui-export/talent/r720_02_zoom.png
design/ui-export/talent/r720_02_zoom.png.import
design/ui-export/talent/r720_03_before_upgrade.png
design/ui-export/talent/r720_03_before_upgrade.png.import
design/ui-export/talent/r720_04_upgrade_flash.png
design/ui-export/talent/r720_04_upgrade_flash.png.import
design/ui-export/talent/r720_05_after_upgrade.png
design/ui-export/talent/r720_05_after_upgrade.png.import
design/ui-export/talent/r720_06_max_rank.png
design/ui-export/talent/r720_06_max_rank.png.import
design/ui-export/talent/r720_07_reset_confirm.png
design/ui-export/talent/r720_07_reset_confirm.png.import
design/ui-export/talent/r720_08_show_all.png
design/ui-export/talent/r720_08_show_all.png.import
design/ui-export/talent/r720_09_hero.png
design/ui-export/talent/r720_09_hero.png.import
design/ui-export/talent/r720_10_hero_all.png
design/ui-export/talent/r720_10_hero_all.png.import
design/ui-export/talent/r720_10_hero_zoom.png
design/ui-export/talent/r720_10_hero_zoom.png.import
design/ui-export/talent/r720_11_hero_all.png
design/ui-export/talent/r720_11_hero_all.png.import
design/ui-export/talent/r720_12_hero_confirm.png
design/ui-export/talent/r720_12_hero_confirm.png.import
design/ui-export/talent/r720_13_hero_legend.png
design/ui-export/talent/r720_13_hero_legend.png.import
design/variants_retest_contact/contact_idle_S_1.png
design/variants_retest_contact/contact_idle_S_1.png.import
design/variants_retest_contact/contact_idle_S_2.png
design/variants_retest_contact/contact_idle_S_2.png.import
design/variants_retest_contact/contact_idle_S_3.png
design/variants_retest_contact/contact_idle_S_3.png.import
design/variants_retest_contact/contact_overview_27.png
design/variants_retest_contact/contact_overview_27.png.import
design/variants_retest_contact/neck_identical_after.png
design/variants_retest_contact/neck_identical_after.png.import
design/variants_retest_contact/neck_identical_before.png
design/variants_retest_contact/neck_identical_before.png.import
design/vfx-export/ambient_contact.png
design/vfx-export/ambient_contact.png.import
design/vfx-export/pixelfx-skills.json
design/vfx-export/skills_contact.png
design/vfx-export/skills_contact.png.import
design/vfx-export/theme_units_contact.png
design/vfx-export/theme_units_contact.png.import
design/vfx-export/tiers_contact.miora
design/vfx-export/tiers_contact.png
design/vfx-export/tiers_contact.png.import
design/wolf_gap_plan/wolf_vs_boar_gamescale.png
design/wolf_gap_plan/wolf_vs_boar_gamescale.png.import
design/wolf_gap_plan/wolf_vs_boar_source.png
design/wolf_gap_plan/wolf_vs_boar_source.png.import
```


## E. `tools` — 623 files / 3.55 MB（可选追加）

```text
tools/README.md
tools/_enum_probe.gd.uid
tools/_ui_api_probe.gd.uid
tools/acceptance_probe.gd
tools/acceptance_probe.gd.uid
tools/acceptance_probe.tscn
tools/ambient_probe.gd
tools/ambient_probe.gd.uid
tools/ambient_probe.tscn
tools/anim_probe.gd
tools/anim_probe.gd.uid
tools/anim_probe.tscn
tools/audit_project.py
tools/audit_report.json
tools/barracks_probe.gd
tools/barracks_probe.gd.uid
tools/barracks_probe.tscn
tools/build_atlas.gd
tools/build_atlas.gd.uid
tools/build_hero_8dir.py
tools/build_hero_anims.gd
tools/build_hero_anims.gd.uid
tools/build_hero_rig_scene.gd
tools/build_hero_rig_scene.gd.uid
tools/build_scene_ambient.mjs
tools/build_skill_progressions.mjs
tools/build_theme_combat.mjs
tools/build_wolf_pixellab_pack.py
tools/check_parts.gd
tools/check_parts.gd.uid
tools/detect_facing.py
tools/dir8_probe.gd
tools/dir8_probe.gd.uid
tools/dir8_probe.tscn
tools/dir8_shot.gd
tools/dir8_shot.gd.uid
tools/dir8_shot.tscn
tools/export_pixelfx_skills.mjs
tools/fetch_fonts.py
tools/forest_art_kit.py
tools/forest_capture.gd
tools/forest_capture.gd.uid
tools/forest_capture.tscn
tools/forest_enemy_sheet_probe.gd
tools/forest_enemy_sheet_probe.gd.uid
tools/forest_enemy_sheet_probe.tscn
tools/forest_gen_probe.gd
tools/forest_gen_probe.gd.uid
tools/forest_ramp_kit.py
tools/forest_smoke.tscn
tools/forest_smoke_probe.gd
tools/forest_smoke_probe.gd.uid
tools/gear_overlay_probe.gd
tools/gear_overlay_probe.gd.uid
tools/gear_overlay_probe.tscn
tools/gear_rest_probe.gd
tools/gear_rest_probe.gd.uid
tools/gear_rest_probe.tscn
tools/gear_variants_probe.gd
tools/gear_variants_probe.gd.uid
tools/gear_variants_probe.tscn
tools/gen_crystal_layout.py
tools/gen_crystal_prototype.py
tools/gen_forest_assets.py
tools/gen_hero_attack_wave_prompt.py
tools/gen_hero_gear_prompt.py
tools/gen_hero_layout.py
tools/gen_hero_prompt_doc.py
tools/gen_pixel_font_atlas.py
tools/gen_pixel_ui.py
tools/gen_talent_assets.py
tools/gen_talent_data.py
tools/godot_offscreen.py
tools/hero_8dir_actions_probe.gd
tools/hero_8dir_actions_probe.gd.uid
tools/hero_8dir_actions_probe.tscn
tools/hero_actions_probe.gd
tools/hero_actions_probe.gd.uid
tools/hero_actions_probe.tscn
tools/hero_probe.gd
tools/hero_probe.gd.uid
tools/hero_probe.tscn
tools/iso2d_hero.gd
tools/iso2d_hero.gd.uid
tools/iso2d_hero.tscn
tools/iso2d_screenshot.gd
tools/iso2d_screenshot.gd.uid
tools/iso2d_screenshot.tscn
tools/key_parts.gd
tools/key_parts.gd.uid
tools/make_ambient_contact.py
tools/make_cutout_styles.py
tools/make_forest_pack_contact.py
tools/make_forest_pack_overview.py
tools/make_guide.gd
tools/make_guide.gd.uid
tools/make_guide_ne.gd
tools/make_guide_ne.gd.uid
tools/make_skill_contact.py
tools/make_theme_contact.py
tools/make_tier_contact.py
tools/measure_frames.gd
tools/measure_frames.gd.uid
tools/measure_idle.gd
tools/measure_idle.gd.uid
tools/measure_ne.gd
tools/measure_ne.gd.uid
tools/meta_cache_probe.gd
tools/meta_cache_probe.tscn
tools/p0_api_probe.gd
tools/p0_api_probe.gd.uid
tools/p0_api_probe.tscn
tools/p0_assets_probe.gd
tools/p0_assets_probe.gd.uid
tools/p0_assets_probe.tscn
tools/p0_iso_probe.gd
tools/p0_iso_probe.gd.uid
tools/p0_iso_probe.tscn
tools/p0_screenshot.gd
tools/p0_screenshot.gd.uid
tools/p0_screenshot.tscn
tools/p1_proto.gd
tools/p1_proto.gd.uid
tools/p1_proto.tscn
tools/p1_screenshot.gd
tools/p1_screenshot.gd.uid
tools/p1_screenshot.tscn
tools/p1_vfx_probe.gd
tools/p1_vfx_probe.gd.uid
tools/p1_vfx_probe.tscn
tools/p2_proto.gd
tools/p2_proto.gd.uid
tools/p2_proto.tscn
tools/p3_api_probe.gd
tools/p3_api_probe.gd.uid
tools/p3_api_probe.tscn
tools/p3_full_probe.gd
tools/p3_full_probe.gd.uid
tools/p3_full_probe.tscn
tools/p3_rig_proto.gd
tools/p3_rig_proto.gd.uid
tools/p3_rig_proto.tscn
tools/retest_27_variants.py
tools/review_gear_weapon.py
tools/review_hero_8dir_batch.py
tools/review_hero_actions.py
tools/review_hero_nosword.py
tools/review_wolf.py
tools/review_wolf_move.py
tools/rig_converter.gd
tools/rig_converter.gd.uid
tools/rig_converter.tscn
tools/route_b_baseline.tar.gz
tools/scale_probe.gd
tools/scale_probe.gd.uid
tools/scale_probe.tscn
tools/screenshot_probe.gd
tools/screenshot_probe.gd.uid
tools/screenshot_probe.tscn
tools/skill_cast_probe.gd
tools/skill_cast_probe.gd.uid
tools/skill_cast_probe.tscn
tools/skill_fx_probe.gd
tools/skill_fx_probe.gd.uid
tools/skill_fx_probe.tscn
tools/skill_runtime_dummy_enemy.gd
tools/skill_runtime_dummy_enemy.gd.uid
tools/skill_runtime_probe.gd
tools/skill_runtime_probe.gd.uid
tools/skill_runtime_probe.tscn
tools/skill_tier_probe.gd
tools/skill_tier_probe.gd.uid
tools/skill_tier_probe.tscn
tools/slice_body.gd
tools/slice_body.gd.uid
tools/sword_wave_probe.gd
tools/sword_wave_probe.gd.uid
tools/sword_wave_probe.tscn
tools/talent_probe.gd
tools/talent_probe.gd.uid
tools/talent_probe.tscn
tools/talent_shot_probe.gd
tools/talent_shot_probe.gd.uid
tools/talent_shot_probe.tscn
tools/talent_verify_report.json
tools/terrain_probe.gd
tools/terrain_probe.gd.uid
tools/terrain_probe.tscn
tools/test_equipment.gd
tools/test_equipment.gd.uid
tools/theme_combat_probe.gd
tools/theme_combat_probe.gd.uid
tools/theme_combat_probe.tscn
tools/theme_select_probe.gd
tools/theme_select_probe.gd.uid
tools/theme_select_probe.tscn
tools/tower_arrow_probe.gd
tools/tower_arrow_probe.gd.uid
tools/tower_arrow_probe.tscn
tools/ui_capture.gd
tools/ui_capture.gd.uid
tools/ui_capture.tscn
tools/ui_probe.gd
tools/ui_probe.gd.uid
tools/ui_probe.tscn
tools/upscale_anim.py
tools/upscale_pipeline.py
tools/upscale_probe.gd
tools/upscale_probe.gd.uid
tools/upscale_probe.tscn
tools/upscale_probe8.gd
tools/upscale_probe8.gd.uid
tools/upscale_probe8.tscn
tools/upscale_sprite.py
tools/validate_talents.py
tools/verify_barracks_assets.py
tools/verify_forest_pack.py
tools/verify_forest_pack_independent.py
tools/verify_forest_sample.py
tools/verify_gear_batch.py
tools/verify_gear_batch_rest.py
tools/verify_gear_head_walk_S.py
tools/verify_map_assets.py
tools/verify_neck_fix.py
tools/verify_p0_assets.py
tools/verify_p1_assets.py
tools/verify_sword_wave_assets.py
tools/verify_talent_data.py
tools/verify_variants.py
tools/verify_wave_weapon.py
tools/w1_overlay_probe.gd
tools/w1_overlay_probe.gd.uid
tools/w1_overlay_probe.tscn
tools/w1_shot_probe.gd
tools/w1_shot_probe.gd.uid
tools/w1_shot_probe.tscn
tools/wolf_actions_probe.gd
tools/wolf_actions_probe.gd.uid
tools/wolf_actions_probe.tscn
tools/wolf_probe.gd
tools/wolf_probe.gd.uid
tools/wolf_probe.tscn
tools/wolf_showcase.gd
tools/wolf_showcase.gd.uid
tools/wolf_showcase.tscn
tools/__pycache__/fetch_fonts.cpython-313.pyc
tools/__pycache__/gen_pixel_font_atlas.cpython-313.pyc
tools/pixelfx/LICENSE
tools/pixelfx/NOTICE.md
tools/pixelfx/package.json
tools/pixelfx/docs/AUTHORING.md
tools/pixelfx/docs/CATALOG.md
tools/pixelfx/skills/pixelfx/SKILL.md
tools/pixelfx/src/core/act.js
tools/pixelfx/src/core/actor.js
tools/pixelfx/src/core/chain.js
tools/pixelfx/src/core/color.js
tools/pixelfx/src/core/font.js
tools/pixelfx/src/core/fx.js
tools/pixelfx/src/core/index.js
tools/pixelfx/src/core/math.js
tools/pixelfx/src/core/painter.js
tools/pixelfx/src/core/particles.js
tools/pixelfx/src/core/poses.js
tools/pixelfx/src/core/rig.js
tools/pixelfx/src/core/scene.js
tools/pixelfx/src/core/shapes.js
tools/pixelfx/src/core/sim.js
tools/pixelfx/src/fx/categories.js
tools/pixelfx/src/fx/index.js
tools/pixelfx/src/fx/arcane/_lib.js
tools/pixelfx/src/fx/arcane/arcane-beam.js
tools/pixelfx/src/fx/arcane/arcane-missiles.js
tools/pixelfx/src/fx/arcane/arcane-orb.js
tools/pixelfx/src/fx/arcane/blink-in.js
tools/pixelfx/src/fx/arcane/blink-out.js
tools/pixelfx/src/fx/arcane/magic-circle-cast.js
tools/pixelfx/src/fx/arcane/mana-burst.js
tools/pixelfx/src/fx/arcane/portal.js
tools/pixelfx/src/fx/arcane/rune-circle.js
tools/pixelfx/src/fx/arcane/spell-charge.js
tools/pixelfx/src/fx/arcane/star-fall.js
tools/pixelfx/src/fx/arcane/time-stop.js
tools/pixelfx/src/fx/critters/_lib.js
tools/pixelfx/src/fx/critters/bat.js
tools/pixelfx/src/fx/critters/bird.js
tools/pixelfx/src/fx/critters/butterfly.js
tools/pixelfx/src/fx/critters/eyeball.js
tools/pixelfx/src/fx/critters/fish-school.js
tools/pixelfx/src/fx/critters/flying-skull.js
tools/pixelfx/src/fx/critters/frog.js
tools/pixelfx/src/fx/critters/ghost.js
tools/pixelfx/src/fx/critters/jellyfish.js
tools/pixelfx/src/fx/critters/slime.js
tools/pixelfx/src/fx/critters/snake.js
tools/pixelfx/src/fx/critters/wisp.js
tools/pixelfx/src/fx/explosions/_lib.js
tools/pixelfx/src/fx/explosions/barrel-explosion.js
tools/pixelfx/src/fx/explosions/big-explosion.js
tools/pixelfx/src/fx/explosions/cartoon-pow.js
tools/pixelfx/src/fx/explosions/dirt-explosion.js
tools/pixelfx/src/fx/explosions/firework-burst.js
tools/pixelfx/src/fx/explosions/firework-rocket.js
tools/pixelfx/src/fx/explosions/grenade.js
tools/pixelfx/src/fx/explosions/implosion.js
tools/pixelfx/src/fx/explosions/nuke.js
tools/pixelfx/src/fx/explosions/plasma-explosion.js
tools/pixelfx/src/fx/explosions/small-explosion.js
tools/pixelfx/src/fx/explosions/smoke-bomb.js
tools/pixelfx/src/fx/fire/_lib.js
tools/pixelfx/src/fx/fire/brazier.js
tools/pixelfx/src/fx/fire/campfire.js
tools/pixelfx/src/fx/fire/candle.js
tools/pixelfx/src/fx/fire/fire-breath.js
tools/pixelfx/src/fx/fire/fire-ring.js
tools/pixelfx/src/fx/fire/fire-tornado.js
tools/pixelfx/src/fx/fire/fireball.js
tools/pixelfx/src/fx/fire/flame-pillar.js
tools/pixelfx/src/fx/fire/flamethrower.js
tools/pixelfx/src/fx/fire/meteor.js
tools/pixelfx/src/fx/fire/spirit-flame.js
tools/pixelfx/src/fx/fire/torch.js
tools/pixelfx/src/fx/holy/_lib.js
tools/pixelfx/src/fx/holy/blessing.js
tools/pixelfx/src/fx/holy/divine-shield.js
tools/pixelfx/src/fx/holy/feather-burst.js
tools/pixelfx/src/fx/holy/halo.js
tools/pixelfx/src/fx/holy/heal-aoe.js
tools/pixelfx/src/fx/holy/heal.js
tools/pixelfx/src/fx/holy/holy-pillar.js
tools/pixelfx/src/fx/holy/resurrection.js
tools/pixelfx/src/fx/holy/smite.js
tools/pixelfx/src/fx/holy/sunburst.js
tools/pixelfx/src/fx/ice/_lib.js
tools/pixelfx/src/fx/ice/blizzard-vortex.js
tools/pixelfx/src/fx/ice/freeze.js
tools/pixelfx/src/fx/ice/frost-breath.js
tools/pixelfx/src/fx/ice/frost-nova.js
tools/pixelfx/src/fx/ice/ice-crystal.js
tools/pixelfx/src/fx/ice/ice-lance.js
tools/pixelfx/src/fx/ice/ice-shatter.js
tools/pixelfx/src/fx/ice/ice-spikes.js
tools/pixelfx/src/fx/ice/icicle-fall.js
tools/pixelfx/src/fx/ice/snowflake-burst.js
tools/pixelfx/src/fx/impacts/_lib.js
tools/pixelfx/src/fx/impacts/blunt-hit.js
tools/pixelfx/src/fx/impacts/bullet-impact.js
tools/pixelfx/src/fx/impacts/crit-hit.js
tools/pixelfx/src/fx/impacts/ground-slam.js
tools/pixelfx/src/fx/impacts/heavy-landing.js
tools/pixelfx/src/fx/impacts/hit-flash.js
tools/pixelfx/src/fx/impacts/hit-spark.js
tools/pixelfx/src/fx/impacts/impact-frame.js
tools/pixelfx/src/fx/impacts/parry.js
tools/pixelfx/src/fx/impacts/ricochet.js
tools/pixelfx/src/fx/impacts/shield-block.js
tools/pixelfx/src/fx/lightning/_lib.js
tools/pixelfx/src/fx/lightning/ball-lightning.js
tools/pixelfx/src/fx/lightning/chain-lightning.js
tools/pixelfx/src/fx/lightning/charge-up.js
tools/pixelfx/src/fx/lightning/electrified.js
tools/pixelfx/src/fx/lightning/lightning-strike.js
tools/pixelfx/src/fx/lightning/plasma-ball.js
tools/pixelfx/src/fx/lightning/spark-arc.js
tools/pixelfx/src/fx/lightning/storm-cloud.js
tools/pixelfx/src/fx/lightning/tesla-coil.js
tools/pixelfx/src/fx/lightning/thunderclap.js
tools/pixelfx/src/fx/lightning/zap-hit.js
tools/pixelfx/src/fx/melee/_lib.js
tools/pixelfx/src/fx/melee/claw-swipe.js
tools/pixelfx/src/fx/melee/dagger-flurry.js
tools/pixelfx/src/fx/melee/double-slash.js
tools/pixelfx/src/fx/melee/hammer-smash.js
tools/pixelfx/src/fx/melee/heavy-cleave.js
tools/pixelfx/src/fx/melee/scythe-reap.js
tools/pixelfx/src/fx/melee/spear-sweep.js
tools/pixelfx/src/fx/melee/spin-slash.js
tools/pixelfx/src/fx/melee/sword-slash.js
tools/pixelfx/src/fx/melee/thrust.js
tools/pixelfx/src/fx/melee/uppercut.js
tools/pixelfx/src/fx/melee/whip-crack.js
tools/pixelfx/src/fx/moves/arrow-shot.js
tools/pixelfx/src/fx/moves/dash-strike.js
tools/pixelfx/src/fx/moves/earth-stomp.js
tools/pixelfx/src/fx/moves/fireball-throw.js
tools/pixelfx/src/fx/moves/ground-pound.js
tools/pixelfx/src/fx/moves/holy-smite.js
tools/pixelfx/src/fx/moves/ice-lance-throw.js
tools/pixelfx/src/fx/moves/lightning-call.js
tools/pixelfx/src/fx/moves/meteor-call.js
tools/pixelfx/src/fx/moves/pistol-shots.js
tools/pixelfx/src/fx/moves/rocket-launcher.js
tools/pixelfx/src/fx/moves/sword-combo.js
tools/pixelfx/src/fx/nature/_lib.js
tools/pixelfx/src/fx/nature/acid-splash.js
tools/pixelfx/src/fx/nature/boulder.js
tools/pixelfx/src/fx/nature/earth-spike.js
tools/pixelfx/src/fx/nature/healing-bloom.js
tools/pixelfx/src/fx/nature/leaf-storm.js
tools/pixelfx/src/fx/nature/poison-cloud.js
tools/pixelfx/src/fx/nature/quake.js
tools/pixelfx/src/fx/nature/root-snare.js
tools/pixelfx/src/fx/nature/spore-burst.js
tools/pixelfx/src/fx/nature/thorns.js
tools/pixelfx/src/fx/nature/tornado.js
tools/pixelfx/src/fx/nature/toxic-puddle.js
tools/pixelfx/src/fx/nature/vine-whip.js
tools/pixelfx/src/fx/pickups/_lib.js
tools/pixelfx/src/fx/pickups/chest-open.js
tools/pixelfx/src/fx/pickups/coin-spin.js
tools/pixelfx/src/fx/pickups/collect-burst.js
tools/pixelfx/src/fx/pickups/crystal-shard.js
tools/pixelfx/src/fx/pickups/gem-spin.js
tools/pixelfx/src/fx/pickups/heart-pickup.js
tools/pixelfx/src/fx/pickups/key-glint.js
tools/pixelfx/src/fx/pickups/loot-beam.js
tools/pixelfx/src/fx/pickups/potion.js
tools/pixelfx/src/fx/pickups/power-star.js
tools/pixelfx/src/fx/pickups/xp-orb.js
tools/pixelfx/src/fx/projectiles/_lib.js
tools/pixelfx/src/fx/projectiles/arrow.js
tools/pixelfx/src/fx/projectiles/bullet-tracer.js
tools/pixelfx/src/fx/projectiles/cannonball.js
tools/pixelfx/src/fx/projectiles/energy-disc.js
tools/pixelfx/src/fx/projectiles/flare.js
tools/pixelfx/src/fx/projectiles/homing-missile.js
tools/pixelfx/src/fx/projectiles/laser-bolt.js
tools/pixelfx/src/fx/projectiles/magic-missile.js
tools/pixelfx/src/fx/projectiles/muzzle-pistol.js
tools/pixelfx/src/fx/projectiles/muzzle-shotgun.js
tools/pixelfx/src/fx/projectiles/muzzle-smg.js
tools/pixelfx/src/fx/projectiles/plasma-shot.js
tools/pixelfx/src/fx/projectiles/rocket.js
tools/pixelfx/src/fx/scifi/_lib.js
tools/pixelfx/src/fx/scifi/emp-blast.js
tools/pixelfx/src/fx/scifi/energy-core.js
tools/pixelfx/src/fx/scifi/force-field.js
tools/pixelfx/src/fx/scifi/glitch.js
tools/pixelfx/src/fx/scifi/hologram.js
tools/pixelfx/src/fx/scifi/jetpack.js
tools/pixelfx/src/fx/scifi/laser-grid.js
tools/pixelfx/src/fx/scifi/scanner.js
tools/pixelfx/src/fx/scifi/teleporter-pad.js
tools/pixelfx/src/fx/scifi/tractor-beam.js
tools/pixelfx/src/fx/scifi/warp-in.js
tools/pixelfx/src/fx/scifi/warp-out.js
tools/pixelfx/src/fx/shadow/_lib.js
tools/pixelfx/src/fx/shadow/black-hole.js
tools/pixelfx/src/fx/shadow/curse.js
tools/pixelfx/src/fx/shadow/dark-explosion.js
tools/pixelfx/src/fx/shadow/eclipse.js
tools/pixelfx/src/fx/shadow/grasping-hands.js
tools/pixelfx/src/fx/shadow/hex-sigil.js
tools/pixelfx/src/fx/shadow/life-steal.js
tools/pixelfx/src/fx/shadow/necro-skulls.js
tools/pixelfx/src/fx/shadow/shadow-flames.js
tools/pixelfx/src/fx/shadow/shadow-tendrils.js
tools/pixelfx/src/fx/shadow/soul-drain.js
tools/pixelfx/src/fx/shadow/void-orb.js
tools/pixelfx/src/fx/spawn/_lib.js
tools/pixelfx/src/fx/spawn/coin-drop.js
tools/pixelfx/src/fx/spawn/disintegrate.js
tools/pixelfx/src/fx/spawn/dissolve-burn.js
tools/pixelfx/src/fx/spawn/egg-hatch.js
tools/pixelfx/src/fx/spawn/poof.js
tools/pixelfx/src/fx/spawn/respawn-beam.js
tools/pixelfx/src/fx/spawn/shatter-death.js
tools/pixelfx/src/fx/spawn/soul-rise.js
tools/pixelfx/src/fx/spawn/spawn-portal.js
tools/pixelfx/src/fx/spawn/summon-rise.js
tools/pixelfx/src/fx/status/_lib.js
tools/pixelfx/src/fx/status/bleeding.js
tools/pixelfx/src/fx/status/burning.js
tools/pixelfx/src/fx/status/charmed.js
tools/pixelfx/src/fx/status/confused.js
tools/pixelfx/src/fx/status/cursed.js
tools/pixelfx/src/fx/status/frozen.js
tools/pixelfx/src/fx/status/haste.js
tools/pixelfx/src/fx/status/petrified.js
tools/pixelfx/src/fx/status/poisoned.js
tools/pixelfx/src/fx/status/rage.js
tools/pixelfx/src/fx/status/sleep.js
tools/pixelfx/src/fx/status/slowed.js
tools/pixelfx/src/fx/status/stunned.js
tools/pixelfx/src/fx/transitions/_lib.js
tools/pixelfx/src/fx/transitions/blinds.js
tools/pixelfx/src/fx/transitions/burn-away.js
tools/pixelfx/src/fx/transitions/crt-off.js
tools/pixelfx/src/fx/transitions/diamond-wipe.js
tools/pixelfx/src/fx/transitions/glitch-wipe.js
tools/pixelfx/src/fx/transitions/iris.js
tools/pixelfx/src/fx/transitions/pixel-dissolve.js
tools/pixelfx/src/fx/transitions/shatter-wipe.js
tools/pixelfx/src/fx/transitions/slash-wipe.js
tools/pixelfx/src/fx/transitions/star-iris.js
tools/pixelfx/src/fx/ui/_lib.js
tools/pixelfx/src/fx/ui/achievement.js
tools/pixelfx/src/fx/ui/coin-collect.js
tools/pixelfx/src/fx/ui/combo-counter.js
tools/pixelfx/src/fx/ui/confetti.js
tools/pixelfx/src/fx/ui/countdown.js
tools/pixelfx/src/fx/ui/crit-number.js
tools/pixelfx/src/fx/ui/damage-number.js
tools/pixelfx/src/fx/ui/exclamation.js
tools/pixelfx/src/fx/ui/health-bar-hit.js
tools/pixelfx/src/fx/ui/heart-lost.js
tools/pixelfx/src/fx/ui/level-up.js
tools/pixelfx/src/fx/ui/quest-complete.js
tools/pixelfx/src/fx/water/_lib.js
tools/pixelfx/src/fx/water/bubbles.js
tools/pixelfx/src/fx/water/drip.js
tools/pixelfx/src/fx/water/fountain.js
tools/pixelfx/src/fx/water/geyser.js
tools/pixelfx/src/fx/water/rain-splash.js
tools/pixelfx/src/fx/water/ripples.js
tools/pixelfx/src/fx/water/splash.js
tools/pixelfx/src/fx/water/water-jet.js
tools/pixelfx/src/fx/water/water-orb.js
tools/pixelfx/src/fx/water/waterfall.js
tools/pixelfx/src/fx/water/wave-crash.js
tools/pixelfx/src/fx/water/whirlpool.js
tools/pixelfx/src/fx/weather/_lib.js
tools/pixelfx/src/fx/weather/aurora.js
tools/pixelfx/src/fx/weather/blizzard.js
tools/pixelfx/src/fx/weather/cherry-blossoms.js
tools/pixelfx/src/fx/weather/clouds.js
tools/pixelfx/src/fx/weather/falling-leaves.js
tools/pixelfx/src/fx/weather/fireflies.js
tools/pixelfx/src/fx/weather/fog.js
tools/pixelfx/src/fx/weather/god-rays.js
tools/pixelfx/src/fx/weather/rain.js
tools/pixelfx/src/fx/weather/shooting-stars.js
tools/pixelfx/src/fx/weather/snow.js
tools/pixelfx/src/fx/weather/storm.js
tools/pixelfx/tools/act.mjs
tools/pixelfx/tools/build-gallery.mjs
tools/pixelfx/tools/check.mjs
tools/pixelfx/tools/compare.mjs
tools/pixelfx/tools/index.mjs
tools/pixelfx/tools/list.mjs
tools/pixelfx/tools/montage.mjs
tools/pixelfx/tools/new.mjs
tools/pixelfx/tools/render.mjs
tools/pixelfx/tools/serve.mjs
tools/pixelfx/tools/sheets.mjs
tools/pixelfx/tools/lib/fxlib.mjs
tools/pixelfx/tools/lib/png.mjs
tools/route_b_baseline/project.godot
tools/route_b_baseline/anim/hero_attack.tres
tools/route_b_baseline/anim/hero_attack_melee.tres
tools/route_b_baseline/anim/hero_attack_wave.tres
tools/route_b_baseline/anim/hero_dead.tres
tools/route_b_baseline/anim/hero_guard.tres
tools/route_b_baseline/anim/hero_hurt.tres
tools/route_b_baseline/anim/hero_idle.tres
tools/route_b_baseline/anim/hero_walk.tres
tools/route_b_baseline/scenes/hero_rig.tscn
tools/route_b_baseline/scenes/main.tscn
tools/route_b_baseline/scripts/art.gd
tools/route_b_baseline/scripts/art.gd.uid
tools/route_b_baseline/scripts/backdrop.gd.uid
tools/route_b_baseline/scripts/balance.gd
tools/route_b_baseline/scripts/balance.gd.uid
tools/route_b_baseline/scripts/barracks.gd
tools/route_b_baseline/scripts/barracks.gd.uid
tools/route_b_baseline/scripts/camera_rig.gd
tools/route_b_baseline/scripts/camera_rig.gd.uid
tools/route_b_baseline/scripts/card_panel.gd
tools/route_b_baseline/scripts/card_panel.gd.uid
tools/route_b_baseline/scripts/cards.gd
tools/route_b_baseline/scripts/cards.gd.uid
tools/route_b_baseline/scripts/crystal.gd
tools/route_b_baseline/scripts/crystal.gd.uid
tools/route_b_baseline/scripts/crystal_panel.gd
tools/route_b_baseline/scripts/crystal_panel.gd.uid
tools/route_b_baseline/scripts/crystal_tree.gd
tools/route_b_baseline/scripts/crystal_tree.gd.uid
tools/route_b_baseline/scripts/elements.gd
tools/route_b_baseline/scripts/elements.gd.uid
tools/route_b_baseline/scripts/enemy.gd
tools/route_b_baseline/scripts/enemy.gd.uid
tools/route_b_baseline/scripts/enemy_shot.gd
tools/route_b_baseline/scripts/enemy_shot.gd.uid
tools/route_b_baseline/scripts/equipment.gd
tools/route_b_baseline/scripts/equipment.gd.uid
tools/route_b_baseline/scripts/event_panel.gd
tools/route_b_baseline/scripts/event_panel.gd.uid
tools/route_b_baseline/scripts/events.gd
tools/route_b_baseline/scripts/events.gd.uid
tools/route_b_baseline/scripts/fx.gd
tools/route_b_baseline/scripts/fx.gd.uid
tools/route_b_baseline/scripts/guard_soldier.gd
tools/route_b_baseline/scripts/guard_soldier.gd.uid
tools/route_b_baseline/scripts/hero.gd
tools/route_b_baseline/scripts/hero.gd.uid
tools/route_b_baseline/scripts/hero_rig.gd
tools/route_b_baseline/scripts/hero_rig.gd.uid
tools/route_b_baseline/scripts/hud.gd
tools/route_b_baseline/scripts/hud.gd.uid
tools/route_b_baseline/scripts/inventory_panel.gd
tools/route_b_baseline/scripts/inventory_panel.gd.uid
tools/route_b_baseline/scripts/loadout_panel.gd
tools/route_b_baseline/scripts/loadout_panel.gd.uid
tools/route_b_baseline/scripts/main.gd
tools/route_b_baseline/scripts/main.gd.uid
tools/route_b_baseline/scripts/meta.gd
tools/route_b_baseline/scripts/meta.gd.uid
tools/route_b_baseline/scripts/music.gd
tools/route_b_baseline/scripts/music.gd.uid
tools/route_b_baseline/scripts/pickup.gd
tools/route_b_baseline/scripts/pickup.gd.uid
tools/route_b_baseline/scripts/projectile.gd
tools/route_b_baseline/scripts/projectile.gd.uid
tools/route_b_baseline/scripts/run_summary_panel.gd
tools/route_b_baseline/scripts/run_summary_panel.gd.uid
tools/route_b_baseline/scripts/sfx.gd
tools/route_b_baseline/scripts/sfx.gd.uid
tools/route_b_baseline/scripts/theme_catalog.gd
tools/route_b_baseline/scripts/theme_catalog.gd.uid
tools/route_b_baseline/scripts/tower.gd
tools/route_b_baseline/scripts/tower.gd.uid
tools/route_b_baseline/scripts/wave_manager.gd
tools/route_b_baseline/scripts/wave_manager.gd.uid
```


## F. `pixel_chars` — 67 files / 1.09 MB（可选追加）

```text
pixel_chars/hero_swordswoman/raw/hero_idle_E_h0.png
pixel_chars/hero_swordswoman/raw/hero_idle_E_h0.png.import
pixel_chars/hero_swordswoman/raw/hero_idle_N_h0.png
pixel_chars/hero_swordswoman/raw/hero_idle_N_h0.png.import
pixel_chars/hero_swordswoman/raw/hero_idle_S_h0.png
pixel_chars/hero_swordswoman/raw/hero_idle_S_h0.png.import
pixel_chars/hero_swordswoman/raw/hero_walk_E_h0.png
pixel_chars/hero_swordswoman/raw/hero_walk_E_h0.png.import
pixel_chars/hero_swordswoman/raw/hero_walk_E_h1.png
pixel_chars/hero_swordswoman/raw/hero_walk_E_h1.png.import
pixel_chars/hero_swordswoman/raw/hero_walk_N_h0.png
pixel_chars/hero_swordswoman/raw/hero_walk_N_h0.png.import
pixel_chars/hero_swordswoman/raw/hero_walk_N_h1.png
pixel_chars/hero_swordswoman/raw/hero_walk_N_h1.png.import
pixel_chars/hero_swordswoman/raw/hero_walk_S_h0.png
pixel_chars/hero_swordswoman/raw/hero_walk_S_h0.png.import
pixel_chars/hero_swordswoman/raw/hero_walk_S_h1.png
pixel_chars/hero_swordswoman/raw/hero_walk_S_h1.png.import
pixel_chars/hero_swordswoman/raw/ref1.jpg
pixel_chars/hero_swordswoman/raw/ref1.jpg.import
pixel_chars/hero_swordswoman/raw/ref1_sporty.jpg
pixel_chars/hero_swordswoman/raw/ref1_sporty.jpg.import
pixel_chars/hero_swordswoman/upload/1_character.jpg
pixel_chars/hero_swordswoman/upload/1_character.jpg.import
pixel_chars/hero_swordswoman/upload/2_mannequin_walk_S_h0.png
pixel_chars/hero_swordswoman/upload/2_mannequin_walk_S_h0.png.import
pixel_chars/hero_swordswoman/upload/2_mannequin_walk_S_h1.png
pixel_chars/hero_swordswoman/upload/2_mannequin_walk_S_h1.png.import
pixel_chars/hero_swordswoman/upload/3_mannequin_walk_N_h0.png
pixel_chars/hero_swordswoman/upload/3_mannequin_walk_N_h0.png.import
pixel_chars/hero_swordswoman/upload/3_mannequin_walk_N_h1.png
pixel_chars/hero_swordswoman/upload/3_mannequin_walk_N_h1.png.import
pixel_chars/hero_swordswoman/upload/4_mannequin_walk_E_h0.png
pixel_chars/hero_swordswoman/upload/4_mannequin_walk_E_h0.png.import
pixel_chars/hero_swordswoman/upload/4_mannequin_walk_E_h1.png
pixel_chars/hero_swordswoman/upload/4_mannequin_walk_E_h1.png.import
pixel_chars/hero_swordswoman/upload/5_mannequin_idle_S_h0.png
pixel_chars/hero_swordswoman/upload/5_mannequin_idle_S_h0.png.import
pixel_chars/hero_swordswoman/upload/6_mannequin_idle_N_h0.png
pixel_chars/hero_swordswoman/upload/6_mannequin_idle_N_h0.png.import
pixel_chars/hero_swordswoman/upload/7_mannequin_idle_E_h0.png
pixel_chars/hero_swordswoman/upload/7_mannequin_idle_E_h0.png.import
pixel_chars/hero_swordswoman/upload/body_arm_l_S.png
pixel_chars/hero_swordswoman/upload/body_arm_l_S.png.import
pixel_chars/hero_swordswoman/upload/body_arm_r_S.png
pixel_chars/hero_swordswoman/upload/body_arm_r_S.png.import
pixel_chars/hero_swordswoman/upload/body_foot_l_S.png
pixel_chars/hero_swordswoman/upload/body_foot_l_S.png.import
pixel_chars/hero_swordswoman/upload/body_foot_r_S.png
pixel_chars/hero_swordswoman/upload/body_foot_r_S.png.import
pixel_chars/hero_swordswoman/upload/body_forearm_l_S.png
pixel_chars/hero_swordswoman/upload/body_forearm_l_S.png.import
pixel_chars/hero_swordswoman/upload/body_forearm_r_S.png
pixel_chars/hero_swordswoman/upload/body_forearm_r_S.png.import
pixel_chars/hero_swordswoman/upload/body_head_S.png
pixel_chars/hero_swordswoman/upload/body_head_S.png.import
pixel_chars/hero_swordswoman/upload/body_shin_l_S.png
pixel_chars/hero_swordswoman/upload/body_shin_l_S.png.import
pixel_chars/hero_swordswoman/upload/body_shin_r_S.png
pixel_chars/hero_swordswoman/upload/body_shin_r_S.png.import
pixel_chars/hero_swordswoman/upload/body_thigh_l_S.png
pixel_chars/hero_swordswoman/upload/body_thigh_l_S.png.import
pixel_chars/hero_swordswoman/upload/body_thigh_r_S.png
pixel_chars/hero_swordswoman/upload/body_thigh_r_S.png.import
pixel_chars/hero_swordswoman/upload/body_torso_S.png
pixel_chars/hero_swordswoman/upload/body_torso_S.png.import
pixel_chars/hero_swordswoman_hq_iso8/PILOT.md
```

## G. `(根目录)` — 10 files / 0.02 MB（可选追加）

```text
capture_rig.gd
capture_rig.gd.uid
capture_rig.tscn
为塔防游戏设计像素UI方案.miora
审核项目并查看交接文档.miora
擴充森林戰場與立繪接入.miora
減脂午餐菜單.md
總結地圖素材提示詞.miora
设计并开发天赋树系统.miora
评估 pixelfx 像素特效库可用性.miora
```

## 执行结果（已验证）

- 根目录 `export_presets.cfg`（`Windows Desktop` 预设）已按 **A–G** 写入 `exclude_filter`。
- Godot 4.7.2 headless 实测 `--export-release`：导出 5519 项，A–G 排除命中 **0**；`scenes/cover.tscn`、`scenes/main.tscn`、`data/talents/*.json`、`data/skills.json`、`assets/ui/manifest.json`、各 `.gd.remap` 与 `project.binary` 均正常入包。
- 仓库文件不动，未执行任何删除。
