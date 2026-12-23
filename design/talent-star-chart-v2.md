# 水晶星盤 v2：HD Pixel Art 重構（設計、實作與驗收）

> 範圍：`scripts/talent_panel.gd` 全面重寫為分層像素星盤 UI，資料數值／前置／成本／存檔全部沿用。
> 素材與佈局皆為可重跑腳本生成，遊戲內不再動態重排。

## 1. 分層架構

| 層 | 檔案 | 職責 |
|---|---|---|
| 資料 | `scripts/talent_tree.gd` | 讀 `data/talents/*.json`；套用 layout（扇區、叢集、視覺分支、節點類型）；成本階梯、可負擔等級、阻斷原因、效果文字格式化 |
| 存檔／貨幣 | `scripts/meta.gd` | 既有 API 不變；新增 `rank_up_many()`、`buy_affordable()`、`reset_refund()`（退款不含起點） |
| 佈局 | `data/talents/crystal_layout.json`、`hero_layout.json` | 一次算好的放射座標（175／58 節點），購買不會改變位置 |
| 佈局生成 | `tools/gen_crystal_layout.py`、`tools/gen_hero_layout.py` | 扇區 → 叢集 → 徑向鏈 → 增量外環；自檢重疊／越界／前置內外側／交叉數 |
| 視覺資源 | `tools/gen_talent_assets.py` → `assets/ui/talent/`（87 PNG＋manifest） | 像素素材：核心水晶、五徽章、四類節點 × 五色 × 暗/亮/滿級、可購/滿級/選中覆蓋框、鎖、刻度 pip、九宮格面板、按鈕四態、線段、精華 |
| 主題 | `scripts/talent_style.gd` | 色票、9-slice、按鈕四態、節點貼圖命名、尺寸表 |
| 繪製／相機 | `scripts/talent_chart.gd` | 星盤背景（扇區、刻度環、星塵）、連線折線、節點遠近 LOD、標籤防遮擋、路徑高亮、Tip、特效、鏡頭 |
| 控件 | `talent_rank_ticks.gd`、`talent_progress_bar.gd`、`talent_branch_item.gd` | 等級刻度、分段進度條、左側分支項目 |
| 面板 | `scripts/talent_panel.gd` | 頂欄、左導航、右詳情、底欄、Toast、重設確認彈窗、鍵盤 |

## 2. 佈局（放射式五扇區）

- 畫布 2400×2300（英雄 1700×1700），中心為水晶核心；環半徑 `300 + k×68`（9 環），增量樞紐外環 `r = 932`。
- 扇區（度，-90 為正上方，順時針）：晶核 −110.5~−72.5、箭塔 −67.5~4.5、防線 9.5~49.5、共振 54.5~171.5、收穫 176.5~244.5。
- 同一升級鏈（去尾碼數字）為一叢集：沿固定射線由內向外依前置深度排環；同深度多節點小角度錯開。
- 跨叢集依賴以拓撲排序（長鏈優先）決定先後，子叢集起始環 ≥ 前置半徑 + 44。
- 30 個增量樞紐放在**其前置叢集的射線方向外環**（而非均分整圈），連線因此短且呈徑向；自檢：`min_pair 66.7`、`issues 0`、估計交叉 75 → 65。
- 英雄星盤同樣產生放射佈局（四扇區 四維／主動／被動／質變），`issues 0`、`min_pair 73.9`。
- 生成指令：`python tools/gen_crystal_layout.py --preview`、`python tools/gen_hero_layout.py --preview`，預覽圖 `design/talent-tree-layout-{crystal,hero}-v2.png`。

## 3. 縮放 LOD（解決全圖擁擠的關鍵）

佈局世界間距 66px 在 1600×900 的星盤區（984×780）全圖時縮放僅 0.32，若照常畫 48px 節點＋外框＋`+N` 徽章必然糊成一團。因此：

| 縮放 | 節點表現 | 連線 | 文字 |
|---|---|---|---|
| `< 0.52`（全圖） | 精簡像素星石：普通＝菱形、主幹＝切角方、關鍵＝星芒、增量＝方座；已購＝分支亮色實心、可購＝暗青填＋亮青邊、鎖定＝暗板岩 | 已購路徑 1.5px 60%、引導線 1.2px 42%、其餘 1px 30% 暗色 | 僅核心名＋五大分支標題（可強制顯示選中/懸停節點名） |
| `0.52 ~ 0.60` | 完整像素貼圖（無 `+N` 徽章） | 全彩 | 依 LOD 門檻 |
| `≥ 0.60` | 完整貼圖＋外框＋鎖＋刻度＋`+N` 展開徽章 | 全彩＋路徑高亮 | 主幹 ≥0.56、增量 ≥0.50、普通 ≥0.80；放大後增量顯示 `n/max` 數字 |

- `AUTO_EXPAND_ZOOM 0.72`：放大到 0.72 以上自動展開子組；也可點 `+N` 徽章或右側「展開此組」。
- 全圖（`F`／頂欄「全圖」）＝ 展開全部子組＋顯示未解鎖節點＋鏡頭適應整棵星盤。
- 標籤：候選依優先序（懸停 > 選中 > 焦點 > 核心 > 增量 > 主幹 > 關鍵 > 普通）逐一做矩形碰撞檢測，與其他標籤或節點重疊即跳過（強制標籤例外）。
- 分支標題貼邊時收回可視區內；星盤 `clip_contents` 防止繪製越界壓到頂欄／底欄。

## 4. 節點視覺

- 核心：72px 藝術像素多面水晶（`core_crystal.png`，2× 輸出 144px）。
- 主幹：八角金框徽章；關鍵：金冠星芒寶珠（更大、獨立輪廓）；普通：小晶石；增量：晶石底座＋金環＋5 槽刻度。
- 狀態：鎖定＝低飽和＋鎖圖示；可購買＝冷青角框＋左上十字；已購買＝分支亮色＋點亮刻紋；滿級＝金色滿框＋完成標記；選中＝獨立角框＋四角像素箭頭；增量等級＝底部 pip（滿級轉金）＋放大時 `n/max`。
- 五彩：晶核 `#8FD8F2`、箭塔 `#6FC7A8`、防線 `#D9B36C`、共振 `#B08CE0`、收穫 `#7EDB8F`。

## 5. 介面與互動

- 頂欄：標題、水晶／英雄頁籤、水晶精華（大數字）、已投入、已解鎖節點、星盤進度條＋百分比、全圖、重置視角、重設、關閉。
- 左導航：五大星域列表（徽章、名稱、標語、10 格完成度、unlocked/total），點擊平滑聚焦並選取該分支主幹；可折疊「圖例與操作」。
- 中央星盤：拖曳平移、滾輪／`+` `-` 縮放（0.20–1.85）、點選、雙擊聚焦、方向鍵移動選取、Enter 升級一級、Shift+Enter 買可負擔等級。
- 右詳情：圖示框、名稱、分支‧類型、等級刻度、描述、每級收益／點亮效果／當前累計／下一級收益、增量成本階梯、前置條件（可點擊跳轉）、下一級消耗、不可購買原因、升級按鈕×2、叢集操作（收起／展開／聚焦）、可折疊「目前累計加成」。
- 重置：彈窗顯示可返還數量（不含起點），確認才執行；重設後保留核心、返還精華/天賦點、鏡頭回全圖。
- 鍵盤：`F` 全圖、`R` 重置視角、`Shift+R` 重設、`1–5` 分支聚焦、`Home/0` 重置視角、`+/-` 縮放、`Esc/T` 關閉、方向鍵／Enter／Shift+Enter。
- 回饋：懸停 Tip；選中高亮前置祖先與後續子樹路徑；升級像素閃光；滿級一次性完成動效；餘額／前置不足 Toast＋節點錯誤特效＋低音提示；無持續閃爍動畫。

## 6. 檔案清單

新增：
- `scripts/talent_style.gd`、`talent_chart.gd`、`talent_rank_ticks.gd`、`talent_progress_bar.gd`、`talent_branch_item.gd`
- `data/talents/crystal_layout.json`、`data/talents/hero_layout.json`
- `tools/gen_crystal_layout.py`、`tools/gen_hero_layout.py`、`tools/gen_talent_assets.py`
- `assets/ui/talent/`（87 PNG＋`manifest.json`）、`design/talent-asset-sheet.png`、`design/talent-tree-layout-{crystal,hero}-v2.png`
- `design/talent-star-chart-v2.md`（本文件）

修改：
- `scripts/talent_panel.gd`（整檔重寫）、`scripts/talent_tree.gd`（layout 覆寫＋新 API）、`scripts/meta.gd`（`rank_up_many`／`buy_affordable`／`reset_refund`、reset 跳過 root）
- `tools/talent_probe.gd`（43 項檢查）、`tools/talent_shot_probe.gd`（截圖＋自動檢測）
- `README.md`（操作說明與檔案入口）

未改動：`data/talents/crystal.json`、`data/talents/hero.json`（數值／前置／成本原樣）、`user://meta.cfg` 結構。

## 7. 測試結果

- `python tools/validate_talents.py`：`OK: hero=58, crystal=175 (incr=30), GDScript=6 files checked`；class API 全數存在。
- `python tools/gen_crystal_layout.py`：`nodes=175 clusters=118 min_pair=66.7 cross_edges=118 est_crossings=65 issues=0`
- `python tools/gen_hero_layout.py`：`nodes=58 clusters=23 kinds={'core':1,'trunk':14,'normal':30,'key':13} min_pair=81.7 min_slack=5.7 issues=0`（環距 90、關鍵節點額外留白 12、畫布 1920×1920）
- `Godot --headless --editor --quit`：0 剖析／編譯錯誤。
- `Godot --headless res://tools/talent_probe.tscn`：**54 PASS / 0 FAIL**（資料保留、增量疊加、成本階梯 4/6/8/10/12、一次購買直達滿級、阻斷原因、退款預覽＝實際、重設保留起點、舊格式相容、佈局覆蓋與自檢、遠景收合／展開子組、全圖 175 節點可見；新增英雄星盤：核心／關鍵／主幹／普通類型分佈 1/13/14/30、四星域專屬徽章、英雄專屬素材齊全、核心貼圖與水晶不同、節點貼圖不借用晶核家族、子組常駐展開、全圖 58 節點可見）。
- 截圖探針自動檢測（`[TALENT-DIAG]`，1600×900）：
  - `mode=full`：nodes=95 labels=1 node_overlaps=0 node_oob=0 label_on_node=0 label_label_hits=0 label_oob=0 zoom=0.32
  - `mode=show_all`：nodes=175 labels=1 node_overlaps=0 node_oob=0 zoom=0.32
  - `mode=hero_full`（英雄預設）：nodes=49 labels=6 node_overlaps=0 node_oob=0 label_on_node=0 label_label_hits=0 label_oob=0 zoom=0.38
  - `mode=hero_zoom`（質變節點聚焦 1.05×）：nodes=49 labels=16 node_overlaps=0 label_on_node=0 label_label_hits=0 label_oob=0
  - `mode=hero_all`（全圖 58 節點）：nodes=58 labels=7 node_overlaps=0 node_oob=0 zoom=0.38
  - 節點矩形間最大重疊面積 1.3px²（相鄰外擴框相切，視覺無重疊）。
- 多解析度：1280×720、1600×900、1920×1080（實測 1936×1089）皆正常；專案使用固定 1600×900 邏輯視口＋`canvas_items` 等比例縮放，星盤區始終為 984×780，因此 2560×1440 僅是同一佈局放大 1.6×（本機顯示器為 1080p，1440p 視窗被系統鉗制為 1940×1091，已以同比例路徑驗證）。
- 截圖（`design/ui-export/talent/`）：`before_01..09`（升級前舊面板）、`after_01..08`（水晶：全圖／放大／升級前／升級閃光／升級後／滿級／重設確認／全圖展開）、`after_09..13`（英雄：預設／聚焦斬殺／全圖 58 節點／重設確認／圖例與操作）、`r720_*`、`r1080_*`、`r1440_*`。

## 8. 已知取捨

- 英雄星盤（58 節點）沿用既有四分支與數值，另生成放射佈局以消除舊座標重疊；節點無增量類型。
- 舊 `crystal.json` 中部分增量新數值鍵（塔暴擊、碎晶爆傷、兵營攔截數、光環半徑等）僅進入資料與 `Balance` 匯總，戰鬥代碼逐項消費屬另一議題。
- 標籤在極密叢集（≥0.80 縮放）下允許被碰撞檢測跳過，避免文字互相遮擋；選中／懸停節點標籤永遠顯示。

## 9. 英雄星盤重製（v2.1）

英雄星盤沿用同一套分層架構（資料／佈局／主題／繪製／面板），但擁有獨立的美術與佈局，不再借用晶核素材家族。

### 9.1 四星域與專屬素材
| 星域 | 主題 | 顏色 | 徽章 | 節點家族 |
|---|---|---|---|---|
| 四維 `stat` | 基礎屬性 | 冰藍 `#86C2EA` | `badge_stat.png`（六芒星稜晶） | `stat` 符文石 |
| 主動 `act` | 技能強化 | 琥珀橙 `#E99B56` | `badge_act.png`（劍刃徽記） | `act` 符文石 |
| 被動 `pass` | 被動專精 | 青翠 `#74D6A4` | `badge_pass.png`（三葉符印） | `pass` 符文石 |
| 質變 `mast` | 玩法質變 | 紫晶 `#B48CE8` | `badge_mast.png`（八芒星冠） | `mast` 符文石 |

- 核心：`hero_core.png`（金框英雄紋章＋寶珠，與水晶多面晶核不同剪影）；`TalentStyle.core_tex("hero")`、`kind_name("core","hero")="英雄紋章"`。
- 節點素材：`node_{normal,trunk,key}_{stat,act,pass,mast}_{dim,lit,max}.png` 與 `node_normal_*_avail.png`，由 `gen_talent_assets.py` 同一畫布工具生成（統一 2× 高精度像素、硬輪廓、有限色階）。
- 英雄無增量樞紐，素材生成與圖例自動略過 `increment` 類型。

### 9.2 佈局（`tools/gen_hero_layout.py`）
- 58 節點 → 四扇區（上／右／下／左），23 個升級鏈叢集沿射線由內向外；所有星域自環 1（r=262）起排，核心周圍留白。
- 碰撞改以「視覺半徑」計算：普通 24、主幹 32、關鍵 36、核心 66，另加 12px 間隙，關鍵節點再 +12px；環距 90px、8 環、畫布 1920×1920。
- 關鍵節點 13 個（9 個質變 + 四維四條鏈終階），主幹 14、普通 30；自檢 `min_pair=81.7`、`min_slack=5.7`、`issues=0`。
- 位置一次寫入 `data/talents/hero_layout.json`，遊戲內不重排；舊 `hero.json` 座標僅作無 layout 時的後備。

### 9.3 呈現差異
- 不收起子組：`_cluster_open` 對 `hero` 恆為真，58 個節點常駐；不畫 `+N` 展開徽章、詳情面板隱藏「收起／展開此組」。
- 不做遠景星石降級：`_far_lod_zoom()` 對英雄回傳 0，全圖即呈現完整符文石節點；連線亦不降噪壓暗。
- 標籤門檻：主幹／關鍵 0.36、普通 0.52、核心常駐；全圖 0.38× 時即可見關鍵與主幹名稱。
- 核心光環改舊金暖色階梯光量＋冰藍星芒，與四星域配色呼應；背景星塵金色比例提高至 55%。
- 頂欄標題徽章、圖例示例圖示、詳情節點圖示、導航標題（四大星域）皆隨 `current_tree` 切換；切換星盤時清除前一個星盤殘留的 Toast。

### 9.4 新增截圖
`after_09_hero.png`（預設全景）、`after_10_hero_zoom.png`（選中「斬殺」並聚焦，前置路徑高亮）、`after_11_hero_all.png`（全圖 58 節點）、`after_12_hero_confirm.png`（重設返還確認）、`after_13_hero_legend.png`（圖例與操作說明）；各解析度 `r720_ / r1080_ / r1440_` 同步生成。素材拼版 `design/talent-asset-sheet-hero.png`、佈局預覽 `design/talent-tree-layout-hero-v2.png`。

## 10. 戰鬥接入：數值鍵 → 生效點

兩棵星盤不再只是 UI／資料：`Meta.bonus_flat(key)` / `Meta.bonus_pct(key)` / `Balance.value(key)` / `Balance.total_pct(key)` / `Meta.has_feature(flag)` 由下列戰鬥腳本消費，`main.gd` 為總入口。

### 10.1 水晶星盤 30 個增量樞紐
| 分組 | 增量鍵（每級） | 生效點 |
|---|---|---|
| 晶核 | `crystal_hp_flat` / `crystal_shield_flat` / `crystal_repair_per_sec_pct` / `crystal_damage_taken_pct` / `crystal_collapse_time_flat` / `shatter_damage_pct` | `crystal.gd`（`_ready`/`reset`/`take_damage`/`repair_tick`/`_break_down`/碎晶爆） |
| 箭塔 | `tower_damage_pct` / `tower_fire_rate_pct` / `tower_range_flat` / `tower_projectiles_flat` / `tower_crit_chance_pct` / `tower_limit_flat` | `tower.gd`（傷害、攻速、射程、齊射彈數、暴擊）、`main.gd`（塔座數量） |
| 防線 | `barrack_troops_flat` / `barrack_respawn_flat` / `barrack_hp_pct` / `barrack_damage_pct` / `barrack_block_flat` / `barrack_damage_taken_pct` | `main.gd`（容量／補員）、`guard_soldier.gd`（生命、攻擊、嘲諷半徑、減傷） |
| 共振 | `aura_radius_flat` / `aura_power_pct` / `resist_pen_pct` / `reaction_mastery_pct` / `cooldown_pct` / `status_duration_pct` | `aura.gd`、`enemy.gd`（元素穿透／反應傷害／狀態時長）、`skill_runtime.gd`（冷卻） |
| 收穫 | `essence_gain_pct` / `gold_drop_pct` / `start_gold_flat` / `affix_scale_pct` / `drop_grade_pct` / `event_reward_pct` | `meta.gd`（結算精華封頂 30%、`affix_scale()`）、`main.gd`（開局金幣、擊殺金幣、事件獎勵、掉落品級） |

### 10.2 共振光環（`scripts/aura.gd`，以水晶為圓心）
- 六種光環 grant：`aura_heal`（英雄 2 HP/s）、`aura_might`（英雄與塔 +10%）、`aura_frost`（敵人移速 -15%）、`aura_break`（敵人承傷 +10%）、`aura_guard`（塔與兵 -15%）、`aura_focus`（塔攻速 +12%）。
- 精通：`aura_heal_mastery`（回血 4、半徑 +2m）、`aura_might_mastery`（對首領追加 +15%）、`aura_frost_mastery`（-25%）、`aura_break_mastery`（對首領生效）、`aura_guard_mastery`（水晶也減傷）、`aura_focus_mastery`（兵也 +12%）；`aura_resonance` 多光環半徑衰減 25%→15%。
- 消費點：`hero.gd`（治療、傷害、減傷）、`tower.gd`（攻速、傷害、減傷）、`guard_soldier.gd`（攻速、減傷）、`enemy.gd`（減速、承傷、首領判定）、`crystal.gd`（堅壁·精通）。

### 10.3 英雄星盤
| 類型 | 鍵／grant | 生效點 |
|---|---|---|
| 四維／被動數值 | `hero_hp_flat`、`hero_damage_pct`、`hero_fire_rate_pct`、`hero_speed_pct`、`cooldown_pct`、`crit_chance_pct`、`lifesteal_pct`、`armor_pen_pct`、`hero_damage_taken_pct`、`gold_drop_pct`、`equipment_drop_pct` | `balance.gd`（英雄屬性／詞條）、`hero.gd`（吸血、減傷）、`enemy.gd`（破甲併入抗性穿透）、`main.gd`（擊殺吸血、追加掉落） |
| 主動技能 | `charge_damage_pct` + `hero_act_charge`（F）、`warcry_duration_pct` + `hero_act_warcry`（G）、`whirl_damage_pct` + `hero_act_whirl`（V） | `hero.gd`（`cast_charge`／`cast_warcry`／`cast_whirl`、`_whirl_pulse`）、`enemy.gd`（`taunt` 嘲諷）、`main.gd`（按鍵入口、HUD 冷卻列） |
| 質變 | `hero_mast_chain`（連斬第三段範圍斬）、`hero_mast_execute`（<20% 生命 ×2）、`hero_mast_parry`（25% 反震）、`hero_mast_dash`（衝鋒二段充能）、`hero_mast_taunt`（戰吼聚怪）、`hero_mast_storm`（旋風吸附）、`hero_mast_guard`（近水晶英雄與水晶減傷 20%）、`hero_mast_relic`（套裝 1 件生效）、`hero_mast_mastery`（天賦效果 ×1.1、英雄屬性 +5%） | `hero.gd`、`balance.gd`（`_talent_scale`／`_apply_set_bonus`）、`crystal.gd`（守晶護佑：英雄靠近水晶時水晶減傷 20%） |

### 10.4 驗證
- `Godot --headless --editor --quit`：0 錯誤；`res://scenes/main.tscn --quit-after 120`：無 SCRIPT ERROR。
- `tools/talent_probe.tscn`：**88 PASS / 0 FAIL**（新增 34 項：30 增量鍵經 Meta 匯總、光環半徑／強度／精通、英雄鍵入 Balance、衝鋒／戰吼／旋風斬施放、嘲諷、斬殺、減傷、守晶護佑、熟練極意）。
- `python tools/validate_talents.py`：OK（hero=58, crystal=175, incr=30）。
- 回歸：`tower_arrow_probe` 13 PASS / 0 FAIL；`skill_cast_probe` Q/E/R 施放 true；`barracks_probe` 僅既有 manifest 數量斷言過時（31 vs 254），與本輪無關。
