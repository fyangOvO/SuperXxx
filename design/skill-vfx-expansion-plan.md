# 技能與攻擊特效擴充規劃

> 狀態：**第一階段（特效素材與接入鉤子）＋ P2 技能分級系統已完成**（2026-12-22）。
> 依據：[art-direction.md](art-direction.md)、[equipment.md](equipment.md)、[crystal-tree.md](crystal-tree.md)、[vfx-integration.md](vfx-integration.md)。
> 工具：`tools/pixelfx/`（patch-gg/pixelfx v0.3.1，MIT）、`tools/export_pixelfx_skills.mjs`。

## 一、目標與邊界

在**不改動任何戰鬥數值**的前提下，先建立可量產的技能特效庫，並把鉤子接進現有玩法：

- 角色：近戰刀光、元素彈、暴擊強化、屏障、大招。
- 裝備／天賦：目錄先給出 id 與觸發點，供後續綁定詞條與水晶樹節點。
- 怪物：依種類替換攻擊／特殊技視覺。
- 首領：輪播多套大招視覺，保留原傷害與冷卻。

第一階段只做視覺；**P2 已補上技能分級與執行層**：等級提升會同時改變數量、體積、配色與傷害倍率，見第三之一節。其餘天賦綁定、首領機制等仍未實作，見第五節。

## 二、已完成素材（103 個）

來源：`data/skills.json`（64 個基礎特效 + 13 線 × 3 級 = 39 個分級特效）；輸出：`assets/fx/skills/*.png`；登记：`data/vfx/manifest.json`（135 effects = 原有 32 + 64 + 39）。
重新生成：`node tools/build_skill_progressions.mjs && node tools/export_pixelfx_skills.mjs`（分組：`shot_tiers` / `ultimate_tiers`）。

| 分組 | 數量 | 主要 owner / 觸發 | 代表特效 |
|---|---:|---|---|
| `hero_melee` | 8 | hero / `hero_melee`, `hero_dash`, `hero_parry` | `skill_slash_crescent`、`skill_slash_double`、`skill_cleave_heavy`、`skill_parry_flash` |
| `element` | 14 | hero / `hero_projectile`, `projectile_hit`, `hero_ultimate` | 火球、水球、冰矛、雷球、毒霧球、聖光彈、虛空球＋對應命中 |
| `defense` | 6 | hero / crystal / `shield_on`, `crystal_ward` | 神聖屏障、力場護盾、咒印結界、符文守衛 |
| `ultimate` | 8 | hero / `hero_ultimate` | 焰潮、冰潮、雷潮、暗潮、隕石、星隕、地裂、旋風 |
| `boss` | 10 | boss / `boss_charge`, `boss_ultimate`, `boss_death` | 碎地、踏地、喚星、雷罰、亡靈潮、終末爆 |
| `monster` | 10 | mob / `mob_attack`, `mob_special`, `mob_charge` | 利爪、連刃、錘擊、纏網、藤鞭、孢子、腐蝕潭 |
| `utility` | 4 | hero / mob / `buff`, `debuff` | 疾行、狂戰、冰封、燃燒 |
| `pickup` | 2 | pickup / `pickup` | 水晶碎片、強化星芒 |
| `ui` | 2 | hud / `level_up`, `crit` | 升級提示、暴擊數字 |
| `shot_tiers` | 24 | hero / `hero_projectile`, Q, E | 8 條彈道/近戰線各 3 級 |
| `ultimate_tiers` | 15 | hero / `hero_ultimate`, R | 5 條大招線各 3 級 |

規格：等格透明 PNG、單行或緊密網格、nearest、frame_size/frame_count/fps/anchor 寫入 manifest。
導出策略：長效果取**alpha 能量峰值附近的 N 幀**（不是前 N 幀），避免災難性空幀；fps 24（狀態/UI 12），單次 6–8 幀，時長 0.25–0.67 秒。

## 三、已接入的呼叫點

| 檔案 | 改動 | 行為 |
|---|---|---|
| `scripts/fx.gd` | 新增 `has_effect()` / `get_effect_anchor()`；manifest 讀取 anchor | 供技能目錄查詢與錨點對齊 |
| `scripts/skill_fx.gd`（新 autoload `SkillFx`） | 讀 `data/skills.json`，提供 `has/info/ids/pick/play/pick_and_play` | 統一播放入口；素材缺失回 `null`，保留 fallback |
| `scripts/projectile.gd` | 新增 `skill_visual` 優先於元素 shot；新增 `SKILL_HIT` 命中疊層 | 英雄元素彈改用技能貼圖；命中多一層小尺寸技能特效 |
| `scripts/hero.gd` | `SKILL_SHOT` 元素映射；`_wave()` 傳入技能貼圖；暴擊加 `skill_cleave_heavy` | 6 元素彈道升級；暴擊更明顯 |
| `scripts/enemy.gd` | `BOSS_SKILLS` 輪播；衝撞/死亡與各類攻擊改播新 mob/boss 特效 | 首領六套大招視覺輪播；怪物依種類區分 |
| `scripts/main.gd` | 卡片選取後播 `ui_level_up` | 升級反饋 |

**未改變**：傷害公式、掉落、冷卻、敵人血量、元素狀態判定、存檔。

## 三之一、技能分級系統（P2，已完成）

`data/skills.json::progressions` 定義 **13 條技能線 × 3 級**，每級有獨立 PNG（不同配色）、`count`（同時發射/斬擊/釋放數）、`scale`（體積）、`damage`（傷害倍率）、`spread`（扇形角度）。

| 線 | Lv.1 → Lv.2 → Lv.3（配色） | 數量 | 體積 | 傷害 |
|---|---|---|---|---|
| `slash` 劍斬 | 冰白 → 風青 → 焰白 | 1→2→3 段 | 1.00→1.26→1.56 | 1.00→1.25→1.55 |
| `fire` 火球術 | 橙 → 赤金 → 白熾 | 1→2→3 發 | 1.00→1.20→1.42 | 1.00→1.18→1.42 |
| `water` 水球術 | 藍 → 青 → 深淵藍 | 1→2→3 發 | 1.00→1.22→1.46 | 1.00→1.18→1.44 |
| `ice` 寒冰槍 | 冰藍 → 霜青 → 冰川白 | 1→2→3 發 | 1.00→1.18→1.38 | 1.00→1.16→1.40 |
| `lightning` 雷球 | 黃 → 蒼藍 → 紫白 | 1→2→3 發 | 1.00→1.20→1.42 | 1.00→1.18→1.45 |
| `poison` 毒霧球 | 綠 → 酸黃 → 紫瘴 | 1→2→3 發 | 1.00→1.22→1.44 | 1.00→1.18→1.42 |
| `holy` 聖光彈 | 金 → 白金 → 聖裁白 | 1→2→3 發 | 1.00→1.20→1.42 | 1.00→1.18→1.44 |
| `shadow` 虛空球 | 紫 → 深淵紫 → 亮紫 | 1→2→3 發 | 1.00→1.22→1.46 | 1.00→1.18→1.46 |
| `tornado` 龍卷 | 風綠 → 暴風青 → 虛空紫 | 1→2→3 座 | 1.00→1.30→1.62 | 1.00→1.25→1.55 |
| `tide_fire/ice/storm/shadow` 潮汐 | 各元素原色 → 中階 → 巔峰色 | 1→2→3 波 | 1.00→1.30→1.62 | 1.00→1.25→1.55 |

執行與接入：

- `scripts/skill_runtime.gd`：持有等級狀態，提供 `tier_info / upgrade / effect_id / shot_info / hud_text`；`Q` 近戰、`E` 元素彈、`R` 大招全部讀分級參數；`reset()` 開新局清空。
- `scripts/hero.gd`：右键普通彈道也吃分級（多發散射 + 放大 + 倍率），由 main.gd 注入 runtime。
- `scripts/projectile.gd`：新增 `visual_scale` 與 `hit_visual`，Lv.2/3 彈丸更大、命中特效同步升級。
- `scripts/cards.gd` / `main.gd`：波間抽卡**保證至少一張技能升級卡**，卡片寫明「Lv.1→Lv.2、幾發、幾倍體積、傷害 +%」；選取後即時生效。
- `main.gd`：`R` 在非結算畫面施放元素大招（火/冰/雷/暗潮，風/毒/光轉龍卷）。
- 並未改動怪物數值、掉落、冷卻公式或原有左鍵近戰基礎公式。

視覺對照：`design/vfx-export/tiers_contact.png`（12 行 × 3 級，按真實 scale 排列）。

## 四、素材制作流程（可重現）

1. `tools/pixelfx/` 是精簡 vendor（src/tools/skills/docs/LICENSE/NOTICE，約 3.1 MB，不含 gallery/大型 records）。
2. 在 `data/skills.json` 增加条目：`id / name / group / owner / element / source / palette / fps / frames / trigger / desc`。
3. 執行 `node tools/export_pixelfx_skills.mjs [group]`：渲染 → 峰值截幀 → 色票重繪 → 透明精靈圖 → 更新 manifest → 寫 `design/vfx-export/pixelfx-skills.json`。
4. `python tools/make_skill_contact.py` 產生 `design/vfx-export/skills_contact.png` 人工抽檢。
5. 需要全新效果時照 `tools/pixelfx/docs/AUTHORING.md` 的 draft → render → look → refine → check 流程新增 `src/fx/<category>/<name>.js`，再回到第 2 步。

色票沿用 `art-direction.md`：深藍灰／石板藍／苔蘚綠為底，舊金、冰藍、元素色只作局部焦點。

## 五、後續開發（尚未實作）

| 階段 | 內容 | 需要的玩法改動 |
|---|---|---|
| ~~P2 技能執行層~~ | **已完成**：Q/E/R 充能冷卻、範圍傷害、13 線 × 3 級、卡片升級 | `skill_runtime.gd`、`cards.gd`、`hero.gd`、`main.gd` |
| P3 裝備技能 | 神話詞條「連鎖／回響／破界」綁定技能 id | `equipment.gd` 詞條 → `SkillFx` id 對照表 |
| P4 天賦技能 | 水晶樹 `core_shatter_*`、`skill_wall*` 綁定特效與效果 | `crystal_tree.gd` grants → 技能執行層 |
| P5 首領機制 | 預警圈、階段切換、技能間隔與傷害 | `enemy.gd` BOSS 狀態機；目前只有視覺輪播 |
| P6 怪物多樣性 | 每主题 8 種怪物各有專屬技能特效 | 其他主題資料表與 `enemy.gd` kind 擴充 |

## 六、驗收記錄（2026-12-22）

- 導出：全量 **100/100 OK**（64 基礎 + 36 分級），補導 `shot_tiers` **24/24 OK**（含新增 3 級劍斬）；共 **103 張 PNG**，manifest effects 32 → **135**（64 + 39 分級），0 FAIL。
- Godot 無頭重新匯入：0 個剖析/腳本錯誤；既有 `hero_rig.gd:110` 的 `affine_invert det==0` 為頭less 啟動既有警告，與本輪無關。
- 探針 `tools/skill_fx_probe.tscn`：`manifest=135 skills=103`，抽樣 5 個 id 全部 `has=true`，實際實例化 `play=true`，退出碼 0。
- 分級探針 `tools/skill_tier_probe.tscn`：`lines=13 missing=[] upgrade_card=true play=true ok=true`，退出碼 0。
- 施法探針 `tools/skill_cast_probe.tscn`：主場景實例化後 `q=true e=true r=true`，HUD 正確顯示分級名稱與冷卻，退出碼 0。
- 主場景 `--quit-after 180` 冒煙：無新增 SCRIPT ERROR。
- 視覺：`design/vfx-export/skills_contact.png`（64 格峰值幀總覽）已人工抽檢。

## 七、授權

特效原始碼與效果為 MIT（`tools/pixelfx/LICENSE`）；改編自 Hugo Duprez / Hollow Crown 的 MIT 來源見 `tools/pixelfx/NOTICE.md`。Patch Pixel 字型不在授權內，未使用。
