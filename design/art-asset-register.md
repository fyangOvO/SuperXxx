# 美術素材總表

> ## ⚠【部分條目已廢止／已改寫 — 2026-12-24】
> **本表的現行美術基準以 `docs/studio/02-art-bible-v2.md`（美术圣经 v2.1）為唯一權威。** 本表仍為「素材來源／授權登記」的**單點真源**（此職能不變），但下列條目已失效，不得再據以施工：
> - **「統一角色骨架規格」表 `部件` 行**：「裝備使用 `gear_*` 覆蓋分件」→ **已廢止**。8 槽 gear 覆蓋層已退役歸檔 `_archive/2026-12-24_hero_v1_retire/`；`body_*`／`weapon_r_*` 僅作缺表回落。
> - **同表 `方向` 行**：「`SW/W/NW` 可由 `SE/E/NE` 翻轉」→ **已廢止：8 向全原畫、禁鏡像補向**（唯一例外：單朝向側視 billboard 敵人用 `flip_h`）。
> - **同表 `基準圖` 行**：128×128 僅為**原生像素格口徑**；英雄出表為 6 動作 × 8 向 = 48 張 / 名（4096×576，8 幀 @512×576，基線 y=518）。
> - **英雄素材現行只有一名在役：H0 A0 赤瞳戰猴**（見下方「素材來源與授權登記」新增的 H0 獨立行，G-9）。此前登記於「英雄 8 向 walk 2K / SE 四動作 / 全 8 向 32 表」三包名下的 `assets/sprites/hero_*.png` 已於 2026-12-24 被 H0 的 48 表取代 → 那三行請視為 **【歷史快照】**（對應檔案在 `_archive/`），**不得**再作為現役 `hero_*` 的授權依據。
> - 眼睛層級、二值 alpha、色數預算、入庫三件套等現行門檻見 v2 §1.3、§3.2.1。

本表是正式素材製作與替換的單一追蹤清單。先補足玩法已使用的素材，再按戰役解鎖順序補內容；新素材完成後在此標記路徑、方向、動畫、規格與授權。

全類別統一美術基準見 [art-direction.md](art-direction.md)；像素工具選型與清稿流程見 [pixel-art-tooling.md](pixel-art-tooling.md)；主題素材方向與版本順序見 [theme-roadmap.md](theme-roadmap.md)。

> **2026-12-24 方向更新**：英雄素材改為「**每個主題一個英雄**」，名冊、規格與優先佇列以 [theme-hero-asset-plan.md](theme-hero-asset-plan.md) 為準。舊主線英雄 v1 與 8 槽裝扮／武器覆蓋層（共 2,067 PNG）已退役歸檔於 `_archive/2026-12-24_hero_v1_retire/`；本表 P1「英雄裝備外觀」列的歷史驗收記錄保留作證據，但已非現行運行時素材。森林 H0 赤瞳戰猴已入庫（`design/pixellab-daily-plan.md` A0）。

## 統一角色骨架規格

| 規則 | 統一值 |
|---|---|
| 人形共用骨架 | `scenes/hero_rig.tscn` + `scripts/hero_rig.gd` 的 Skeleton3D；英雄與守軍共用同一骨架、部件命名、動畫庫和方向錨點 |
| 部件 | `body_*` 12 個身體分件 ~~；裝備使用 `gear_*` 覆蓋分件~~ → **【已廢止 2026-12-24】** 裝備覆蓋層退役歸檔；分件僅作缺表回落（v2 §2.2）；武器掛 `wield` |
| 方向 | ~~目標 8 向：原畫 `S/SE/E/NE/N`；`SW/W/NW` 可由 `SE/E/NE` 翻轉~~ → **【已廢止 2026-12-24 · 禁鏡像補向】** 8 向全原畫 `S/SE/E/NE/N/NW/W/SW`；唯一例外是單朝向側視 billboard 敵人用引擎 `flip_h`。目前程式僅有 `S/N/E` 錨點，屬回落鏈遺留，不排期補 `SE/NE`（v2 §1.5、§2.2） |
| 基準圖 | 每個部件 128×128 像素透明 PNG，關節點對齊 `HeroRig.ANCHORS`；禁止裁切掉空白畫布造成錨點漂移 |
| 畫面呈現 | 高精度像素畫、等角斜角 2.5D、角色 8 向；nearest filter、整數倍率優先，保持全素材相同像素密度 |
| 動畫 | `idle`、`walk`、`attack_melee`、`attack_wave`、`hurt`、`guard`、`dead`；新增動作需命名一致並補進 Skeleton/AnimationLibrary |
| 骨架例外 | 四足、節肢、植物等非人形生物可以有物種專用 Skeleton3D，但仍用逐部件骨骼動畫；不可為了省事再新增整張精靈圖角色動畫作正式素材 |
| 色彩角色 | 全域深藍灰/冷青/苔綠；英雄、守軍、敵人靠剪影/徽記/明度和受控輔助色識別；特效與 UI 色票依 [art-direction.md](art-direction.md) |

## 待補素材清單

狀態：`現有` = 專案已有可用素材；`佔位` = 可玩但待正式替換；`待製作` = 尚無遊戲素材。

| 優先 | 素材組 | 數量/變體 | 骨架/規格 | 必要動畫/狀態 | 對應場景或檔案 | 狀態 |
|---|---|---|---|---|---|---|
| P0 | 英雄戰士身體 | **8 向整圖 walk 2K + 全 8 向 idle/attack/hurt/dead 32 表已接入**（`hero_<action>_<DIR>.png` 4096×576×8幀，64 色，基線 y=518）；12 分件骨架僅作無表時回落 | 整圖：`pixel_size=0.004816`、`offset.y=13.2`、`flip=false`；8 向原名查找 | 8 向 walk + 8 向 × 4 動作（全 32 表）已接入（2026-12-18 17:41）；hurt 全向 8 幀 4096×576；整圖不疊 gear 分件；授權待補 | `assets/sprites/hero_walk_*.png`、`hero_{idle,attack,hurt,dead}_{S,SE,E,NE,N,NW,W,SW}.png`、`design/reference/hero_8dir_actions/`、`design/reference/hero_8dir_walk/`、`design/spec-card-hero-actions.md`、`design/art-review-hero-se-actions-v1.md` | 8 向 walk 與全向動作已上線（見驗收欄）；略過骨架 gear 疊圖 |
| P0 | 守軍劍士 | 共用 12 分件；藍色陣營識別 | HeroRig，同錨點 | idle、walk、攻擊、受擊、倒地 | `scripts/guard_soldier.gd` | 佔位，現以英雄骨架著色 |
| P0 | 水晶/基座 | 核心 1、基座 1、修復圈 1 | 像素貼圖/mesh；統一像素密度與色階 | 常態脈動、碎裂、修復、復原 | `scripts/crystal.gd`、`assets/crystal/*.png` | **已接入**（2026-12-21 P0：pulse 4 幀 / broken 8 幀 / 基座 / 符文圈 / 修復層；見 p0 驗收報告） |
| P0 | 箭塔 | 主體 1、塔箭 1、模組圖示 7+4 | 靜態結構；模組以材質/掛件分層 | 待機、瞄準、射擊、癱瘓、復原 | `scripts/tower.gd`、`assets/tower/*.png`、`scripts/projectile.gd` | **已接入**（2026-12-21 P0：主體 + 4 向塔頂 + 癱瘓態 + 11 模組圖示；同日補接塔箭 3 幀發射物，無元素塔用貼圖、元素塔優先 P1 元素 shot） |
| P0 | 兵營 | 建築 1、旗幟/徽記 1 | 靜態結構；守軍沿用 HeroRig | 待機、受損、解鎖提示 | `scripts/barracks.gd`、`assets/barracks/*.png`、`assets/fx/barracks_*.png` | **已接入**（2026-12-21：主體 128×160 / 受損態 / 4 幀旗幟 / 解鎖光環；manifest 31 effects；獨立複測 19/19 + 探針 18/18；見 barracks-acceptance.md） |
| P0 | 森林敵人 | 8 種 + 巨角鹿王 | 每種按物種 Skeleton3D；共享行走/攻擊/受擊狀態規則（森林狼目前為整圖逐幀過渡稿，見下方接收記錄） | idle、move、attack、special、hurt、death；首領另有登場/階段 | `scripts/enemy.gd`、`assets/sprites/enemy_*.png`、`assets/sprites/wolf_idle.png`、`assets/sprites/wolf_walk.png`、`design/spec-card-forest-enemies.md`、`design/prompts-forest-enemies.md` | 佔位全身圖；**森林狼已接入正式整圖精靈表（pixellab v3 過渡稿）**，其餘 7 種 + 首領仍佔位。2026-12-22 已出 8 kind（boar/bison/swarm/spider/centipede/flower/vine/boss）規格卡 + 可直接發生產的提示詞（40 張橫排表，ID 對齊 wave_manager）；**40 張橫排表（8 kind × 各態）已交付、獨立復測 40/40 PASS、入庫 `assets/sprites/{kind}_{state}.png` 並接入 `scripts/enemy.gd`（缺表回退佔位，戰鬥數值零改動）；見 `design/forest-enemies-pack-acceptance.md`**。wolf 三態 attack/hurt/death 缺口另案：**已補齊並入庫**（`design/wolf-three-states-plan.md`，#WOLF-003：`assets/sprites/wolf_{attack,hurt,death}.png` 3 張 6144×768／24 幀、沿用 wolf idle/walk 26 色鎖色板；`tools/wolf_three_states_gen.py` 生成、`tools/verify_wolf_three_states.py` 獨立復測 24/24 PASS／0 錯誤，見 `design/wolf_three_states_audit.json`；A0 接入調 `WOLF_ATTACK_TIME`/`WOLF_HURT_TIME` 為 0.667s） |
| P0 | 核心戰鬥 VFX | Slash、Wind blades、Hit、Hit暴擊、Muzzle flash、Shatter、Explosion、大爆炸、Gem burst；2026-12-22 擴充 64 個技能/首領/怪物特效 | 透明像素逐格 PNG；AnimatedSprite2D；nearest | 一次性，首尾幀/播放速度資料齊全 | `scripts/fx.gd`、`scripts/skill_fx.gd`、`data/vfx/manifest.json`、`assets/fx/*.png`、`assets/fx/skills/*.png`、`assets/mob/*.png` | **已接入**（2026-12-21 P0：8 核心 VFX + 6 小怪攻擊特效＝14 key 全部註冊；程式特效降為 fallback）；2026-12-22 新增 64 key（manifest 共 96），技能視覺鉤子已接、技能數值尚未實作，見 `design/skill-vfx-expansion-plan.md` |
| P1 | 元素 VFX | Fire、Ice、Lightning、Poison、Wind、Holy、Dark | 每元素 1 彈道 + 1 命中；共享尺寸/幀速 | 火焰、冰碎、雷擊、毒霧、風刃、聖光、暗影 | `scripts/projectile.gd`、`scripts/fx.gd`、`scripts/elements.gd` | **已接入（14 套，2026-12-21）**：`assets/fx/`，manifest 32 effects（28 P0/P1 + 塔箭 + 兵營旗幟/解鎖 + 飛行劍氣 sword_wave） |
| P1 | 飛行劍氣本體 | sword_wave（銀白新月氣刃） | 64×32×4 幀橫表，向右飛、引擎旋轉 | 無元素英雄彈道取代程序菱形 | `scripts/hero.gd`、`scripts/projectile.gd`、`assets/fx/sword_wave.png` | **已接入（2026-12-21）**：閉合規格卡 §十缺口；獨立複測 42/42 + 探針 15/15；manifest 32 effects；見 sword_wave-acceptance.md |
| P1 | 守軍職業 | 劍士、弓手、槍兵各 1 套外觀 | 同 HeroRig；弓/槍武器掛 `wield` | 共用基礎動作；弓加拉弓/射擊，槍加突刺 | barrack tree unlocks | 待製作；目前只實作劍士玩法 |
| P1 | 英雄裝備外觀 | 9 欄位 × 已解鎖品級；頭、身、頸、手、腿、護腿、鞋、披風、武器 | `gear_<slot>_<direction>.png` 覆蓋骨架掛點 | 待機時輪廓不穿插；武器依手部錨點 | `scripts/equipment.gd`、`scripts/hero_rig.gd` | **全 1920 邏輯張接入（2026-12-22）**：v1 384 張 `hero_gear_*_0118.png` + v2–v5 1296 檔（27 代碼，1536 邏輯張）`gear_{slot}_{code}_{action}_{DIR}.png`，按 grade 0..4 選基底。復測 192/192 + 192/192 + 1296/1296 PASS；探針 63/63、75/75、13/13。武器層 6 種含 attack_wave 48 + 無劍底板 8，復測 56/56 PASS（shortsword 合成恆等式精確成立）。已知取捨：attack_wave F7 收勢幀 6 武器共用短劍外觀（1 幀） |
| P1 | 掉落/成長 VFX | Gem burst、Level up、Heal、稀有掉落光柱 | 透明像素逐格 PNG；一次性或 loop 標記 | 撿取、升級、治療、稀有掉落 | `scripts/pickup.gd`、HUD | 待素材匯出 |
| P1 | 森林環境 | 草地、林石、灌木、路徑、出生點提示 | 16/32px tile；環境物件按模組拼接 | 風動/發光素材選做 | `scripts/main.gd`、`assets/sprites/terrain_grass.png` | 佔位地板與石柱 |
| P2 | 街道敵人/首領 | 8 種 + 黑幫老大 | 人形使用共用人形骨架；車/炸物分開 rig | 遠程、衝撞、自爆、召援等行為動作 | 街道主題待加入 | 待製作 |
| P2 | 公司敵人/首領 | 8 種 + 機械 CEO | 人形共用骨架；無人機/砲台用獨立機械骨架 | 駭入、護盾、EMP、飛行、階段轉換 | 公司主題待加入 | 待製作 |
| P2 | 古代敵人/首領 | 弓兵、騎兵、投石車與首領陣容 | 人形共用骨架；坐騎/攻城器材專用 rig | 拉弓、衝鋒、投石、陣型攻擊 | 古代主題待設計 | 待製作 |
| P2 | UI 圖示與肖像 | 7 元素、卡片/事件/裝備/技能/敵人圖鑑 | 32/64px 透明 PNG，同一像素密度和像素邊框 | 靜態；hover/選取用色版切換 | `scripts/*_panel.gd` | 文字/色塊佔位 |
| P2 | 背景音樂與音效 | 主題 BGM；近戰、技能、守軍、敵人、首領、UI | WAV/OGG 命名表；一致響度 | 一次性 SFX；BGM loop | `scripts/sfx.gd`、`scripts/music.gd` | 核心有素材，待守軍與新玩法補齊 |

## 怪物風格參考圖（僅供造型借鑑，不入遊戲素材）

> 2026-12-22 用戶提供 7 張怪物陣容風格圖，原檔歸檔於 `design/reference/monster_style_sets/`。只作剪影分級、配色角色、武器/火焰/披掛處理的造型語言參考；**不得裁切、描圖或直接匯入 `assets/`**。來源與權利人未說明，授權狀態記為「僅內部參考」。

| 檔案 | 主題 | 可借鑑重點 |
|---|---|---|
| `01_fire_candle_knights.jpg` | 火焰／燭火 | 盾與旗幟的陣營識別；火焰作局部焦點；重甲＋破布披掛的層次 |
| `02_void_purple_cult.jpg` | 虛空紫影 | 兜帽／長袍剪影；紫色火焰與法器；觸手與鏈條的危險感 |
| `03_sunfire_crimson_host.jpg` | 日輪／血金 | 頭冠光輪、巨型盾牌、火焰獸與雕像式 Boss 的體量差 |
| `04_frost_ice_blue.jpg` | 冰霜藍焰 | 冰藍火焰的色階；鈴、鹿角、鎖鏈、巨盾的道具辨識度 |
| `05_frost_ice_blue_duplicate.jpg` | 冰霜藍焰（重複） | 與 04 逐位元組相同，保留以還原用戶提供順序 |
| `06_blood_moon_crimson.jpg` | 血月／緋紅 | 紅月背景光、彎刀／鐮刀、雕像化首領的壓迫感 |
| `07_poison_forest_green.jpg` | 毒綠／森林 | 苔綠與毒焰；蛙人、藤蔓、樹精等非人形剪影 |

**使用規則**：① 必須轉譯為 [art-direction.md](art-direction.md) 的高精度像素畫、等角 2.5D、8 向角色，不複製白底、平滑筆觸與橢圓落地影；② 元素色只作局部焦點，火焰/靈光改為離散像素色帶；③ 每隻怪物仍要過 [art-gen-defect-ledger.md](art-gen-defect-ledger.md) 的剪影/色階/噪點門檻，驗收後才進 `assets/`。

## 低精度原型佔位備選來源（不進正式素材）

> 用途邊界：以下來源**只作開發期的低精度原型佔位**，用於先跑通動畫/方向/拼表等工程邏輯；**正式素材一律走 [art-direction.md](art-direction.md) + [art-style-handpainted-spec.md](art-style-handpainted-spec.md) 的高精度手繪路線，不得用本節來源頂替**。

| 來源 | 許可 | 可取用的部分 | 本專案定位 | 備註 |
|---|---|---|---|---|
| [nb3-pixel-character-craft](https://github.com/cayden970207/nb3-pixel-character-craft)（`starters/`、`mannequins/`、`samples/`） | CC0 1.0（可商用、無署名）；`tools/`、`viewer/`、`*.md` 為 MIT | 12 張像素母版、28 套 2-Bone IK 素體（1,184 幀）、14 套 NPC 通用動作、展示樣例 | **低精度原型佔位備選**：僅在需要快速起佔位動畫/方向預覽時借用，替換現有 Kenney/程式佔位圖的候選之一 | 畫風（1px 純黑描邊、點狀嘴）與尺寸（32–128px）不符高精度規範；**不採用**其「鏡像補 8 向」——本專案 D6 已定 8 向全原畫，禁止用鏡像頂替 |

**採用規則（與主流程不衝突）**：本節素材只進 `assets/` 的佔位區並在狀態欄標 `佔位(低精度來源)`；一旦正式素材交付即替換，不與高精度素材混用同一批次；不因「有 CC0 可用」而回退任何已凍結的精度/方向/換裝決策。

## 素材來源與授權登記（集中）

> 單一真源：所有正式素材的來源/授權在此登記；各驗收欄只寫「授權見本節」。
> 四類清單、動態路徑與 8 項授權缺口見 [assets-inventory.md](assets-inventory.md)（2026-12-23）；缺口關閉後請在本節逐包補行。
> 狀態口徑：`已登記` = 權利人已聲明授權範圍；`憑證待補` = 尚無書面/截圖證據。**三個英雄包目前只有用戶文字聲明、無憑證檔**——對外發布前建議先留存該聲明截圖或補委託/生成紀錄，降低舉證風險。

| 素材組 | 檔案/目錄 | 來源 | 授權類型 | 憑證 | 商用/改作/再分發 | 狀態 |
|---|---|---|---|---|---|---|
| **H0 A0 赤瞳戰猴／暗影猴王 48 表（現役唯一英雄）**〔G-9〕 | `assets/sprites/hero_<action>_<DIR>.png` ×48（6 動作 × 8 向，4096×576，8 幀 @512×576，基線 y=518，≤72 色）；產出記錄 `design/reference/pixellab_daily/2026-12-24_shadow_monkey_king_a0/`（`rotations/`、`anim/`、`metadata.json`、`contact_8dir.png`） | PixelLab MCP：`create_character`（mode `v3`，128×128，8 dir）+ `animate_character`（pixminimax）；角色 `91079600-206e-472a-a4ce-df09cc9e82c2`，動畫組 `af1bd400-51e1-4004-9378-357001618b96`；2026-12-24 執行，成本 10 次；SW 向 walk 為本地運動場派生（`tools/derive_a0_sw_walk.py`）待原生覆蓋 | Pixellab 額度產出（**免費額度產出可否商用待核**） | **憑證待補** → 待存 `design/reference/asset_licenses/hero_h0_pixellab_terms.<ext>` | **待條款確認**（metadata 記「輸出可用於遊戲，原始角色依 Pixellab 生成條款」） | **已登記（憑證待補）** · 2026-12-24 補行（原缺 G-9） |
| **H0 造型錨點（僅內部參考，不發布）**〔G-11〕 | `design/reference/hero_concepts/08_shadow_monkey_king.jpg` | 用戶提供之參考圖 | **未說明**（僅內部造型參考） | 無 | **不得裁切、描圖、直接入 `assets/`** | **已歸檔（僅參考，非遊戲素材）**；自有 `concept.png`／立繪待做 |
| 森林狼 idle/walk | `assets/sprites/wolf_idle.png`、`wolf_walk.png` | Pixellab MCP `ForestWolf`（v3 參考圖 → `animate_character` pixminimax） | Pixellab 付費生成產出 | 帳號/生成紀錄 `a63d4bb6-7ab4-4e46-a441-9fa7ede44807` | 輸出可用於遊戲；原始角色依 Pixellab 生成條款 | **已登記**（條款原文待存檔） |
| 森林狼 attack/hurt/death | `assets/sprites/wolf_{attack,hurt,death}.png` | 本地程序化畫師 `tools/wolf_three_states_gen.py`：由 `wolf_idle.png` F0 部位與 26 色鎖色板衍生重繪 | 既有素材衍生（無新增第三方來源） | 生成器 + `design/wolf_three_states_audit.json` | 衍生自已登記的 wolf 素材；無新增授權依賴 | **已登記** |
| 【歷史快照·v1 已退役】英雄 8 向 walk 2K | `assets/sprites/hero_walk_<DIR>.png`、`design/reference/hero_8dir_walk/` | 用戶聲明：**委託生成**（取得檔 `hero_swordswoman_8dir_walk_2K_64colors (1).zip`） | **AI 生成服務產出 / 其他**（用戶聲明） | **無憑證檔**（本輪未提供；待補委託/生成紀錄或條款截圖） | **允許商用、改作、再分發**（用戶聲明） | **已登記（依用戶聲明；憑證待補）** |
| 【歷史快照·v1 已退役】英雄 SE idle/attack/hurt/dead（含 8 幀版） | `design/reference/hero_se_actions/`、`hero_se_actions_8f/` | 用戶聲明：**委託生成**（取得檔 `hero_se_combat_actions_4pack_64color_512x576.zip`、`...(1).zip`） | **AI 生成服務產出 / 其他**（用戶聲明） | **無憑證檔**（本輪未提供；待補委託/生成紀錄或條款截圖） | **允許商用、改作、再分發**（用戶聲明） | **已登記（依用戶聲明；憑證待補）** |
| 【歷史快照·v1 已退役】英雄全 8 向 idle/attack/hurt/dead 32 表 | `assets/sprites/hero_{idle,attack,hurt,dead}_{DIR}.png`、`design/reference/hero_8dir_actions/` | 用戶聲明：**委託生成**（取得檔 `hero_8dir_combat_actions_32sheets_64color_512x576.zip`） | **AI 生成服務產出 / 其他**（用戶聲明） | **無憑證檔**（本輪未提供；待補委託/生成紀錄或條款截圖） | **允許商用、改作、再分發**（用戶聲明） | **已登記（依用戶聲明；憑證待補）** |
| 低精度原型佔位 | 見上節 | nb3-pixel-character-craft（GitHub） | CC0 1.0（工具/MIT） | 開源授權頁 | 可商用、無署名 | **已登記** |
| 怪物風格參考圖（7 張） | `design/reference/monster_style_sets/*.jpg` | 用戶提供（來源/權利人未說明） | 未說明／僅內部造型參考 | 無 | 不得直接複用、改作或商用；只借用造型語言 | **已歸檔（僅參考，非遊戲素材）** |
| 技能特效 103 張（64 基礎 + 39 分級） | `assets/fx/skills/*.png`、`data/skills.json`、`design/vfx-export/pixelfx-skills.json`、`tiers_contact.png` | patch-gg/pixelfx v0.3.1（本地 `tools/pixelfx/`）＋專案色票重繪 | MIT（含 Hugo Duprez / Hollow Crown 的 MIT 改編） | `tools/pixelfx/LICENSE`、`tools/pixelfx/NOTICE.md` | 可商用、改作、再分發 | **已登記**（2026-12-22，103/103 導出成功；分級 13 線 × 3 級） |
| 主題戰鬥特效 84 張（7 主題 × 11 槽位 + 7 元素） | `assets/fx/skills/unit_*.png`、`element_attack_*.png`、`data/themes_combat.json`、`design/vfx-export/theme_units_contact.png` | patch-gg/pixelfx v0.3.1＋專案色票重繪 | MIT（同上） | `tools/pixelfx/LICENSE`、`tools/pixelfx/NOTICE.md` | 可商用、改作、再分發 | **已登記**（2026-12-22，84/84 導出成功；6 主題為框架預置、英雄素材未做） |
| 場景氛圍特效 35 張（7 主題 × 5 槽） | `assets/fx/skills/amb_*.png`、`data/scene_ambient.json`、`design/vfx-export/ambient_contact.png` | patch-gg/pixelfx v0.3.1 weather/fire/spawn/arcane/nature 類＋專案色票重繪 | MIT（同上） | `tools/pixelfx/LICENSE`、`tools/pixelfx/NOTICE.md` | 可商用、改作、再分發 | **已登記**（2026-12-22，35/35 導出成功；天候層 add 混合 0.42 透明度，不遮擋戰鬥） |
| 運行時音效 14 個 wav | `assets/audio/*.wav` | RPG Sound Pack（Artistic Dude），由 `assets/_standby/sfx/rpg_sound_pack/` 複製並改名 | **CC0 1.0**（免署名） | `assets/_standby/MANIFEST.txt`；14/14 SHA-256 逐字節比對見 `design/ludo-toolbox-audit.md` | 可商用、改作、再分發 | **已登記（憑證齊）**（2026-12-24，關閉 `assets-inventory.md` §6 缺口 3） |

**登记时间**：2026-12-18 18:00（用戶統一回覆三包，來源/授權類型/範圍相同；憑證欄空白）。
**仍待補**：三包的委託/生成紀錄或服務條款截圖，存到 `design/reference/asset_licenses/`，把對應列憑證欄改成檔名、狀態改為「已登記（憑證齊）」。 wolf 的 Pixellab 條款原文亦待存檔。

## 接收/驗收欄

每一組素材交付時補上：檔案路徑、像素尺寸、方向、幀數/FPS、palette 色票、骨架錨點、生成/繪製來源、授權（見上節）、引擎內截圖。正式替換需確認動畫不抖位、縮放不糊、像素密度/鏡頭/光源一致，且碰撞與攻擊判定仍獨立於視覺素材。

### 2026-12-18 · 森林狼（wolf）整圖精靈表接入

| 項目 | 內容 |
|---|---|
| 檔案路徑 | `assets/sprites/wolf_idle.png`、`assets/sprites/wolf_walk.png`（6144×768 橫向 8 幀精靈表；分幀候選留在 `design/reference/pixellab_test/wolf_v3/game_ready/`） |
| 像素尺寸/規格 | 每幀 768×768，主體 bbox ~500×296，腳底基線 y=660；`hframes=8`、`vframes=1` |
| 方向 | 側視朝右；遊戲內用 `Sprite3D.flip_h` 處理左右（billboard） |
| 幀數/FPS | idle 8 幀 @5fps loop；walk 8 幀 @8fps loop |
| 色票 | pixellab 52 色並集鎖定，實際每幀 18–26 色；`modulate=Color.WHITE`（不染色） |
| 錨點/落點 | `pixel_size=1.0/296≈0.003378`（狼身 ~1.0 世界單位）；`offset=(0,276)` 讓 y=660 基線對齊地面 y=0 |
| 生成來源 | Pixellab MCP `ForestWolf` `a63d4bb6-7ab4-4e46-a441-9fa7ede44807`（v3 參考圖 112×72）→ `animate_character` pixminimax walking / idle breathing |
| 授權 | Pixellab 付費生成產出（輸出可用於遊戲）；原始角色歸 Pixellab 生成條款 |
| 引擎接入 | `scripts/art.gd` 新增 `WOLF_IDLE`/`WOLF_WALK`；`scripts/enemy.gd` 新增 `_look_wolf()` + `_animate_wolf()`（walking 依 `velocity.length()>0.1` 切表，暈眩/停步自動回 idle） |
| 引擎內驗收 | `tools/wolf_probe.tscn` / `tools/wolf_showcase.tscn`：真透明、hframes=8、idle↔walk 切換與逐幀推進、boar 等佔位圖不受影響；截圖 `design/reference/pixellab_test/wolf_v3/inengine_check.png`（主場景）與 `inengine_showcase.png`（乾淨展示） |
| 暫存偏離 | 目前是**整圖逐幀**（非 Skeleton3D 逐部件）；屬已拍板「雙軌」中整圖軌，待後續高精度分件或攻擊/受擊/死亡態再升級 |
| 已知差距 | 源 112×72 → 5× NEAREST：細節密度低於 768 原生手繪；眼睛僅 2–3px 未達 6 層；尚缺 attack / hurt / death 動作 |

### 2026-12-18 · 英雄 8 向 walk 2K 整圖接入（hero_swordswoman_8dir_walk_2K_64colors）

| 項目 | 內容 |
|---|---|
| 檔案路徑 | `assets/sprites/hero_walk_{S,SE,E,NE,N,NW,W,SW}.png`（4096×576 橫向 8 幀整表，每幀 512×576）；manifest `design/reference/hero_8dir_walk/manifest.json`；舊 idle 512×128 歸檔 `assets/sprites/_legacy_128/` |
| 像素尺寸/規格 | 每幀 512×576，角色內容 y 62..518（456px 高），腳底基線 y=518（64 幀全一致）；64 色板；`hframes=8`、`vframes=1` |
| 方向 | 8 向全原畫（S/SE/E/NE/N/NW/W/SW），無翻轉、非鏡像；8 扇區 `_apply_facing` 不變 |
| 幀數/FPS | walk 8 幀 @11fps loop（`WALK_FPS`）；idle 無表 → 顯示 walk 第 1 幀 |
| 色票 | 8 向 × 8 幀 60–64 色；同色相鄰 83.5–84.6%、相鄰色差 6.7–7.5、孤立 0% |
| 錨點/落點 | `pixel_size=0.004816`（角色視覺高 2.196 世界單位＝舊 122px×0.018）；`offset=(0,13.2)` 基線 y=518 對世界 y=0；幀中心水平在 256（身體軸 249–264） |
| 生成來源 | 用戶提供之 `hero_swordswoman_8dir_walk_2K_64colors` 素材包（逐幀 512×576 ×64 重拼為引擎橫表，`tools/build_hero_8dir.py`） |
| 授權 | 用戶提供；來源/授權待補記（統一見「素材來源與授權登記」節） |
| 引擎接入 | `scripts/hero.gd`：`_refresh_parts()` 整圖優先（有 walk 表走整圖、不翻轉、不疊骨架，否則回落原骨架/整圖路徑）；`_apply_body_texture()` 新增 hires 尺寸與基線 offset；`_animate()` 停/走切換重置步態相位 |
| 引擎內驗收 | `tools/hero_probe.tscn`：8 向貼圖/hframes=8/flip=false/offset 方向比對/8 扇區 facing 全對/停走切換；`tools/screenshot_probe.tscn` 主場景截圖（1600×900）；headless 冒煙無腳本錯；截圖 `design/reference/hero_8dir_walk/ingecheck_8dir.png` |
| 已知差距 | 仅 walk（缺 idle/attack/hurt/death 等）；整圖模式不疊骨架 gear 分件（換裝需分件或後續補） |


### 2026-12-18 · 英雄 SE 向 idle/attack/hurt/dead 四動作接入（hero_se_combat_actions_4pack_64color_512x576）

| 項目 | 內容 |
|---|---|
| 檔案路徑 | `assets/sprites/hero_idle_SE.png`（4096×576×8）、`hero_attack_SE.png`（4096×576×8）、`hero_hurt_SE.png`（**4096×576×8，15:55 替換**；舊 2048×576×4 版保存在 `design/reference/hero_se_actions/`）、`hero_dead_SE.png`（4096×576×8）；來源 `design/reference/hero_se_actions/`（frames/sheets/manifest） |
| 像素尺寸/規格 | 單幀 512×576、基線 y=518（28 幀全 518）、64 色板（色板外像素 0）、真透明無半透明；橫表與逐幀逐像素一致 |
| 動作/FPS | idle 8f@6fps loop；attack 8f@18fps 單次 0.444s（F4 命中、F7=idle F0）；hurt **8f@12fps 單次 0.667s（後補）**；dead 8f@10fps 0.8s（F6=F7 保持） |
| 量化 | 同色相鄰 83.7–85.1%、相鄰色差 6.0–7.95、>30 5.5–6.8%、孤立 0%；包內 manifest 自報 adjacency 49–53% 為口徑差異，依 walk 同口徑不成立 |
| 偏差記錄 | idle 輪廓高 4.3%（馬尾上揚 15px）與質心 y 9.9px；attack 水平質心 55.3px（前衝弓步，F7 回位 0px）；hurt 寬 25.4%（姿態展開）；均判可接受 |
| 引擎接入 | `scripts/hero.gd`：`ACTION_FPS` + `_action/_action_time/_action_fps`；`_play_action()`（dead>hurt>attack，缺表回落舊 `_rig.play`）；`_advance_action/_tick_dead`；`_animate()` 播完落回 walk/idle；`_refresh_parts()` 轉向保動作/缺表清動作；`_melee()/_wave()` 觸發 attack；`take_damage` 存活且 amount≥1 → hurt、hp≤0 → dead；`revive()` 清狀態回 idle SE F0 |
| 引擎內驗收 | `tools/hero_actions_probe.tscn` 36 項全過（fails=0）；主場景 headless 冒煙無腳本錯；`tools/review_hero_actions.py` 可重跑全部量化 |
| 已知差距（2026-12-18 15:55 當時；**8 向已於 17:41 全數補齊，見本節末記錄**） | 僅 SE 向；其餘 7 向四動作待生成；整圖不疊 gear；劍氣共用 attack 表；dead 自 F2 劍脫手；授權待補 |

### 2026-12-18 15:55 · 英雄 SE 向 hurt 補幀至 8 幀（hero_se_combat_actions_4pack_64color_512x576 (1).zip）

| 項目 | 內容 |
|---|---|
| 檔案路徑 | `assets/sprites/hero_hurt_SE.png`（4096×576×8）；新包 `design/reference/hero_se_actions_8f/` |
| 與舊包差異 | idle/attack/dead 三表 SHA-256 與引擎舊檔完全相同；只有 hurt 由 2048×576×4 換成 4096×576×8，且 F0–F3 整段重畫（非舊幀後補） |
| 量化 | 色數 57–62、色板外 0、半透明 0、同色相鄰 83.7–85.5%、相鄰色差 6.90–7.95、>30 6.0–6.8%、孤立 0%、8/8 幀基線 y=518、8/8 哈希唯一、橫表==逐幀 |
| 偏差 | bbox W 27.0% / H 16.7%、質心 x 15.9 / y 54.9（受擊後退、護胸起身）；基線零漂移，判可接受 |
| 引擎 | 資源已替換並 `--import`；`scripts/hero.gd` 註記改 hurt 8f@12fps（0.667s，由幀數自動算）；`tools/hero_actions_probe.gd` hframes=8、清除 ~0.67s，36 項全過；主場景 headless 冒煙無腳本錯 |
| 已知差距（15:55 當時；**8 向已於 17:41 全數接入**） | 新 hurt F6/F7 近似（IoU 0.97，哈希不同）；全向 hurt 已統一 8 幀口徑，S/E 提示詞已重生成，其餘 5 向待生成 |

### 2026-12-18 17:41 · 英雄全 8 向 idle/attack/hurt/dead 32 表接入（hero_8dir_combat_actions_32sheets_64color_512x576.zip）

| 項目 | 內容 |
|---|---|
| 檔案路徑 | `assets/sprites/hero_{idle,attack,hurt,dead}_{S,SE,E,NE,N,NW,W,SW}.png`（32 表，各 4096×576×8 幀）；來源 `design/reference/hero_8dir_actions/`；授權見「素材來源與授權登記」節 |
| 與既有差異 | 包內 SE 四表 SHA-256 與引擎現用完全相同（跳過）；其餘 28 表新增複製入庫並 `--import` |
| 量化 | `tools/review_hero_8dir_batch.py`：32 表 / 256 幀全過、FAIL=0；色數 52–64、色板外 0、半透明 0、同色相鄰 83.1–86.6%、劇變 >30 為 4.3–7.1%、孤立 0%、腳底 y 全 518、橫表==逐幀 |
| 幀唯一性 | idle/attack/hurt 8/8 唯一；dead 7 唯一（F6=F7 保持幀，規格內允許） |
| 引擎 | `scripts/hero.gd` 無需改動（`_atlas_path()` 命名對應、`_play_action()` 按 `_facing` 取表）；新增 `tools/hero_8dir_actions_probe.gd/.tscn` `fails=0`；原 `hero_actions_probe.tscn` 第 7 步轉向假設更新後 `fails=0`；主場景 headless 冒煙無腳本錯 |
| 已知差距 | 整圖不疊 gear 分件；劍氣共用 attack 表；素材授權待補 |

### 2026-12-18 19:12 · 英雄 gear 疊加方案定稿與提示詞規格（未產素材、未改碼）

| 項目 | 內容 |
|---|---|
| 定案 | 用戶試玩後拍板：路線 **A 覆蓋層整圖表** + 武器 **W1 重出無劍底板** + 範圍 **全 8 槽 × 全 6 動作**（每槽 1 變體起步） |
| 文檔 | `design/hero-gear-overlay-plan.md` 定稿（§3.3 W1、§4.4 工作量、§七 定案與待辦）；新建 `design/spec-card-hero-gear-overlay-prompt.md`（中英正反公共塊、8 槽外觀、6 動作對位、8 方向、W1 專用、驗收門檻） |
| 提示詞 | `tools/gen_hero_gear_prompt.py` 抽取規格卡自動拼裝；產 `design/prompts-gear-<slots>.md`（head / weapon / nosword / all）。全量 480 組、零 `{SLOT_*}/{ACT_*}/{DIR_*}` 殘留、段落順序 480/480 正確、中英各自成塊不穿插 |
| 工作量 | 1 變體：8 覆蓋槽 384 + 無劍底板 48 + 武器層 48 = **480 張 4096×576 表**；每多 1 變體 +384（覆蓋）/ +48（武器） |
| 前置依賴 | `attack_wave` body 表 0 張（劍氣素材未提供），相關 10 組 × 8 向 = 80 張覆蓋/底板標「⛔ 待底圖」，禁止產圖；本波先做 5 動作 400 張 |
| 現況 | 待用户定各槽變體（預設每槽第 1 項）、提供素材與授權、劍氣 8 表到齊；引擎接入（`hero.gd` gear 層/幀同步/W1 切換）排隊中，本輪未改程式 |

### 2026-12-21 · 現代森林地形素材驗收與落地（terrain v1）

| 項目 | 內容 |
|---|---|
| 來源 | `C:\Users\11265\Doubao\chats\2026-12-18\new-chat-2`（Doubao seedream 源圖 + Python 確定性後處理）；無付費素材、無 AI 訓練條款衝突 |
| 內容 | 24 格 64×32 等角地磚圖集（440×168、gutter/margin=8）+ 7 類×3 變體=21 件地表物件 + 符文石圈 256×128 + 出生口 128×64 + manifest/README |
| 落地 | `assets/terrain/`（27 檔 228 KiB），Godot 4.7.2 `--editor --quit` 匯入完成 |
| 驗收 | `tools/verify_map_assets.py` 獨立複測 9 項全 PASS（色數 16–21、相鄰色差 3.92–6.92、同色率 66–74%、孤立 0%、破洞 0、alpha 二值）；原始數據 `design/map_assets_verify.json`；報告 `design/map-terrain-acceptance.md` |
| 引擎驗證 | `tools/terrain_probe.tscn/.gd` 離屏實機：atlas 24 格、29×29 菱形 841 格、21 物件全落位、四角投影命中、無腳本錯；截圖 `design/reference/map_terrain_v1/ingame_{overview,focus}.png` |
| 主線接入 | **路線 B 已完成（2026-12-21）**：`main.gd` 已改 Node2D + TileMapLayer，24 格圖集鋪 2401 格菱形場地、40 件裝飾、焦點層全部接入；29 PASS / 0 FAIL，見 `design/route-b-final-report.md`。回退點 git tag `route-b-pre-refactor` |
| 狀態 | **已驗收、已落地、引擎驗證通過；主線已接入路線 B 2D 等角 TileMapLayer** |

### 2026-12-21 · P0 核心素材驗收與接入（水晶塔 / 箭塔 / 戰鬥 VFX / 小怪攻擊）

| 項目 | 內容 |
|---|---|
| 來源 | `C:\Users\11265\Doubao\chats\2026-12-18\new-chat-2\art_delivery\p0`（程序化高精度像素流水線，與地磚 v1 同一色票/畫風基線）；對應提示詞 `design/prompts-p0-core-assets.md` |
| 內容 | 水晶 6 圖（idle/pulse 4 幀/基座/符文圈/broken 8 幀/repair 4 幀）+ 箭塔 5 圖（主體/4 向塔頂/塔箭/11 模組圖示/癱瘓）+ 核心 VFX 8 套（slash/muzzle/hit/crit/explosion/big/shatter/gem）+ 小怪攻擊 6 套（claw/charge/web/spit/root/stomp）= 25 張 |
| 落地 | `assets/{crystal,tower,fx,mob}/`（25 檔 397 KiB）；VFX 清單合併進 `data/vfx/manifest.json`（14 effects）；Godot 4.7.2 匯入完成 |
| 驗收 | `tools/verify_p0_assets.py` 獨立複測（逐幀重算 + 重建色票集合查越界）25/25 PASS：色數水晶 16–23/塔 10–19/VFX 4–9/小怪 5–13 全在預算內，同色率最低 0.617、孤立最高 3.01%、alpha 二值、**0 表外色**；原始數據 `design/p0_assets_verify.json`；報告 `design/p0-core-assets-acceptance.md` |
| 引擎驗證 | `tools/p0_assets_probe.tscn/.gd` 25/25 PASS（14 key 註冊/播放、水晶 pulse↔broken 切換、塔 4 向+癱瘓）；主場景 0 SCRIPT ERROR；戰鬥閉環探針 29 PASS/0 FAIL 未退化；離屏截圖 `design/reference/p0_core_assets/` |
| 主線接入 | `crystal.gd`/`tower.gd`/`enemy.gd`/`hero.gd` 換成真貼圖；`fx.gd` 無需改動、開機自動註冊；戰鬥數值零改動。回退點 git tag `route-b-p0-pre-assets` |
| 狀態 | **已驗收、已落地、已接入主線、引擎驗證通過** |

### 2026-12-21 · P1 元素 VFX 驗收與接入（七元素 · 彈道 + 命中 14 套）

| 項目 | 內容 |
|---|---|
| 來源 | `C:/Users/11265/Doubao/chats/2026-12-18/new-chat-2/art_delivery/p1`（程序化高精度像素流水線）；對應提示詞 `design/prompts-p1-elemental-vfx.md` |
| 內容 | 7 元素（風火冰雷毒光暗）× (彈道 `_shot` 64×64×6 幀 loop + 命中 `_impact` 96×96×6 幀) = 14 套；主色由 `elements.gd` COLORS 換算 HEX |
| 落地 | `assets/fx/`（14 檔）；VFX 清單合併進 `data/vfx/manifest.json`（14→28 effects）；Godot 4.7.2 匯入完成 |
| 驗收 | `tools/verify_p1_assets.py` 獨立複測（從 elements.gd 換算主色 + 重建 9 階色票查越界、RGBA 幀姿態比較）14/14 PASS：色數 5–9 (≤40)、同色率最低 0.594、孤立最高 0.61%、alpha 二值、**0 表外色**、7/7 主色與 elements.gd 一致；2 處設計豁免（holy 地面錨定、ice 慢自轉）已獨立核實。原始數據 `design/p1_assets_verify.json`；報告 `design/p1-elemental-vfx-acceptance.md` |
| 引擎驗證 | `tools/p1_vfx_probe.tscn/.gd` **59/59 PASS**（28 effects 註冊、14 key 播放/6 幀、7 彈道 AnimatedSprite2D+旋轉、holy 地面錨點補償 34.6px）；主場景 0 SCRIPT ERROR；戰鬥閉環 27 PASS（2 項 UI 面板 FAIL 為 pre-P1 既有問題、與本包無關，見報告 §4） |
| 主線接入 | `projectile.gd` 彈道換 AnimatedSprite2D 按螢幕速度方向旋轉、命中優先 `{element}_impact`；`fx.gd` 加 `get_effect_frames()` + anchor 支援；戰鬥數值零改動。回退點 git tag `route-b-p1-pre-assets` |
| 狀態 | **已驗收、已落地、已接入主線、引擎驗證通過** |

### 2026-12-21 · 補接塔箭 3 幀發射物（P0 遺留項）

| 項目 | 內容 |
|---|---|
| 內容 | `assets/tower/tower_arrow.png`（32×32 × 3 幀）註冊為 manifest `tower_arrow`（12 fps / loop），effects 28 → 29 |
| 主線接入 | `projectile.gd` 的 `launch()` 加可選 `visual_effect_name`；`_ensure_visual()` 優先順序「元素 shot → 指定貼圖 → 程序菱形」；`tower.gd` 開火傳 `tower_arrow`。無元素塔箭播 3 幀貼圖，帶元素塔仍用 P1 元素 shot，英雄/敵人彈道路徑不變；戰鬥數值零改動 |
| 引擎驗證 | `tools/tower_arrow_probe.tscn/.gd` **13/13 PASS**（註冊/幀數/loop/旋轉/元素優先/英雄 fallback/塔實際傳參）；P1 探針 59/59 未退化；editor 編譯 0 錯誤；戰鬥閉環 27 PASS / 2 FAIL（既有 UI 時序）/ 2 SKIP |
| 狀態 | **已接入；所有實機手感問題（含 2 項 UI 面板 FAIL）依約定往後** |

### 2026-12-22 · 主題像素 UI 套件（封面／選單／對話／演出／轉場）

| 項目 | 內容 |
|---|---|
| 來源 | **本專案原創**，工具 `tools/gen_pixel_ui.py`（固定種子、可重跑）；無外部素材／字型／程式碼引入，無第三方授權風險 |
| 內容 | `assets/ui/` 22 張 PNG：九宮格面板／內嵌槽／卡片框／對話框／四態按鈕／血條外框＋5 色填充／分割線／6 個選單圖示／水晶徽記／封面背景；清冊 `assets/ui/manifest.json`（margin 與烘焙倍率） |
| 風格 | 承接 `design/art-direction.md` 深藍灰／冷青綠／舊金；按用戶回饋對照 `design/vfx-export/skills_contact.png` 改為碎裂像素簇、斷續角花、散落晶塵，**無大直線**。亮色裝飾只落在九宮格角塊，邊緣中段與中心為暗噪點；Godot 端 `AXIS_STRETCH_MODE_STRETCH`，拉開不生金線 |
| 主線接入 | `scripts/ui_theme.gd`（UiTheme autoload）統一 Theme；`hud.gd` 等既有 UI 腳本改為委派同一主題（6 個面板的 `_style()`／`_theme()`／`_label()` 薄封裝已於 2026-12-23 移除），signal／API 不變、戰鬥數值零改動；`project.godot` 啟動場景改為 `scenes/cover.tscn` |
| 新系統 | `scripts/cover_screen.gd`（封面＋主選單）、`scripts/cover_info_panel.gd`（英雄／裝備／水晶樹／設定）、`scripts/story_dialogue.gd` + `data/ui/dialogue.json`（逐字對話／選項分支）、`scripts/ui_transition.gd`（UiTrans，碎塊溶解／像素擦拭／淡入淡出）、`scripts/ui_cinematic.gd`（AnimationPlayer 章節開場／Boss 登場／通關戰績＋獎勵卡） |
| 驗證 | `tools/ui_probe.tscn/.gd` **31/31 PASS**（22 貼圖載入、九宮格 margin、四態按鈕、5 色血條、封面選單 6 鍵、4 個子面板、對話分支信號、演出與主場景冒煙）；Godot 4.7.2 headless 匯入 0 剖析錯誤、主場景 180 幀 0 SCRIPT ERROR；離屏截圖 `design/ui-export/shot_*.png`（封面／對話／水晶樹／主 HUD／章節開場／Boss 登場／通關） |
| 狀態 | **已生成、已接入、引擎驗證通過**；`design/ui-spec.md` 為規格與參考專案授權備註 |

### 2026-12-22 · 字體分層與點陣標題

| 項目 | 內容 |
|---|---|
| 首選字體 | Fusion Pixel 12px proportional（HUD）、Ark Pixel 12px proportional（選單／數值），皆為 TakWolf 的 SIL OFL 1.1；`tools/fetch_fonts.py` 可從 GitHub releases 下載並自動寫入 `assets/fonts/`，本機代理 502 時保留了可重跑腳本 |
| 降級字體 | `assets/fonts/NotoSansTC-Variable.ttf`（長篇內文，既有 OFL）＋ `NotoSerifTC-Variable.ttf`（24px 標題點陣母體，附 `OFL-NotoSerifTC.txt`） |
| 衍生字集 | `assets/ui/pixel_font_atlas.png/.json`（12px）與 `pixel_title_atlas.png/.json`（24px、1304 字）；由 `tools/gen_pixel_font_atlas.py` 可重跑，二值 alpha，非外部商用素材 |
| 接入 | `UiTheme.font(kind)` 四層（hud/ui/body/title）自動偵測檔案、缺檔降級；`scripts/pixel_label.gd` 以整數倍繪製標題，舊金＋冰藍光＋暗影 |
| 驗證 | UI 探針 39/39 PASS（含字體層、24px 標題圖集）；離屏截圖目視封面、章節、Boss、通關標題可讀 |

### 2026-12-23 · 高張力英雄立繪（精緻插畫，非像素）

| 項目 | 內容 |
|---|---|
| 來源／工具 | 用戶以 **ChatGPT Images** 生成，角色身份參考 `pixel_chars/hero_swordswoman/upload/1_character.jpg`；提示詞見 `design/hero-key-visual/prompts.md`，母版歸檔 `design/hero-key-visual/hero_promo_chatgpt.jpg`（960×1440） |
| 授權狀態 | **商用條款待逐項核對**：ChatGPT Images 輸出權利與風格條款需依當時服務條款確認後，方可進入正式商用發布包；目前僅作專案內部主視覺與母版 |
| 風格定位 | 立繪／宣傳插畫例外（見 `design/art-direction.md`）：精緻幻想插畫、張力滿滿，不做像素化、不降採樣；遊戲內精靈／地圖／UI 仍走像素與 `HeroRig` |
| 內容 | `assets/ui/hero_promo.jpg`（由母版複製，Godot 已匯入為 CompressedTexture2D）；線性濾波、KEEP_ASPECT_CENTERED |
| 主線接入 | `cover_screen.gd`（右側 720×900 全高主視覺＋左側重排開放式選單，缺檔降級像素英雄＋水晶）；`story_dialogue.gd`（`portrait == "hero"` 時右側 512×675 立繪）；`cover_info_panel.gd`（英雄頁 230×320 縮略）；`ui_cinematic.gd`（章節開場淡入 0.88、通關 0.36，Boss 登場不用英雄立繪） |
| 驗證 | Godot 4.7.2 headless 匯入 0 剖析錯誤；控件 rect 探針：封面 `(880,0) 720×900`、對話 `(1056,27) 512×675`、演出 `(880,0) 720×900` 全部可見；UI 探針 28 PASS / 0 FAIL / 0 SCRIPT ERROR |
| 狀態 | **已接入、引擎驗證通過；授權核對待辦** |

### 2026-12-23 · 三張高張力插畫（封面／劇情半身／Boss 登場）

| 項目 | 內容 |
|---|---|
| 來源／工具 | 用戶以 **ChatGPT Images** 生成，角色身份參考 `design/hero-key-visual/hero_promo_chatgpt.jpg` 與 `pixel_chars/hero_swordswoman/upload/1_character.jpg`；提示詞見 `design/hero-key-visual/prompts.md` |
| 母版歸檔 | `design/hero-key-visual/cover_key_visual.png`（2688×1536）、`hero_portrait_story.png`（1664×2496）、`boss_intro_key_visual.png`（2688×1536） |
| 遊戲資源 | `assets/ui/cover_key_visual.jpg`（1.01 MB）、`assets/ui/hero_portrait_story.jpg`（0.89 MB）、`assets/ui/boss_intro_visual.jpg`（1.09 MB）；線性濾波、不像素化、不降採樣 |
| 接入 | `cover_screen.gd`：全屏 16:9 森林主視覺＋左側五段壓暗＋左上點陣標題＋左下浮動按鈕列（280×417、底邊 869 < 900，不遮英雄）；`story_dialogue.gd` 與 `cover_info_panel.gd`：改用 2:3 半身立繪（對話 `(1118,27) 450×675`、檔案縮略 230×320）；`ui_cinematic.play_boss_intro()`：全屏 Boss 插畫淡入 0.92＋警示標題＋震屏，不中斷戰鬥；章節／通關仍用 `hero_promo.jpg` |
| 授權狀態 | **商用條款待逐項核對**：ChatGPT Images 輸出權利與風格條款須依當時服務條款確認後，方可進入正式商用發布包 |
| 驗證 | Godot 4.7.2 headless 匯入 0 剖析錯誤；控件 rect 探針全數可見；UI 探針 28 PASS / 0 FAIL / 0 SCRIPT ERROR；無可見視窗、無殘留進程 |

### 2026-12-23 · 高精度像素 UI 重繪＋人物摳圖（實機回饋修正）

| 項目 | 內容 |
|---|---|
| 觸發回饋 | 實機截圖指出：UI「毛毛太多」、對話框底色不好看、人物重複、血條需重繪、章節開場不應直接貼帶背景整圖 |
| UI 重繪 | `tools/gen_pixel_ui.py` 改為 `high-precision-pixel`：1px 描邊＋雙層階梯斜角＋對稱舊金角花＋對稱中心晶鑽；可拉伸區純色無隨機碎屑；血條改實心深槽＋舊金端帽＋無縫分段填充；`hud.gd` 水晶／英雄血條升至 24px、經驗 14px。原創可重跑，無第三方授權 |
| 人物摳圖 | 以 WorkBuddy 內建摳圖（`buddy-image-processing` matting）為 `hero_promo.jpg`、`hero_portrait_story.jpg` 去背，補齊右腿水晶帶造成的缺口後輸出 `assets/ui/hero_promo_cutout.png`（960×1440 RGBA）與 `assets/ui/hero_portrait_cutout.png`（832×1248 RGBA）；**摳圖衍生自上述 ChatGPT Images 母版，商用條款同樣待核對** |
| 去重與接入 | `cover_screen.gd` 對話時切換 `cover_bg.png` 像素底並隱藏選單，避免封面英雄與對話立繪重複；`story_dialogue.gd`／`cover_info_panel.gd` 改用透明半身摳圖；`ui_cinematic.gd` 章節／通關改用透明全身摳圖 `(800,0) 680×900`，直接疊於像素戰場；`tools/ui_probe.gd` 同步「天賦星盤」選單名 |
| 驗證 | Godot 4.7.2 headless 匯入 0 剖析錯誤；UI 探針 28 PASS / 0 FAIL / 0 SCRIPT ERROR；離屏四張實機圖 `design/ui-export/v2_*.png` 目視確認；窗口看門狗全程釘在 `-3000,-3000`、無殘留進程 |

### 2026-12-24 · Sprint-1 P0 元素圖標 14 檔 ＋ Boss 血條改色（自繪程序生成）

> 規格：`docs/studio/04-asset-spec.md` **v1.1** §1（圖標 16 枚 ＝ 23 檔）／§2（`bar_fill_boss.png` 三色替換）。
> 裁定：**R-4 ＝ A 案**（符號固定 `#E4ECEF`，不跟 LUT）、**R-8 ＝ 兩層 14 檔**（底板 ＋ `_glyph`）。

| 項目 | 內容 |
|---|---|
| 來源／工具 | **本工作室自繪程序生成**（無第三方素材）：`tools/gen_ui_icons.py`（14 檔圖標）、`tools/recolor_boss_bar.py`（血條三色替換）。兩支腳本皆可重跑，無 RNG、無外部輸入 |
| 生成 ID | 無（程序化，非生成式工具）；逐檔指紋見 `design/reference/2026-12-24_elem-icons/QA.json` |
| 授權／憑證 | **本工作室自有（原創，可重跑）** → 不新增發布紅線（`02-art-bible-v2.md` §5.3 的 7 條紅線不因本批變動） |
| 產出（新增 14 檔） | `assets/ui/icon_elem_{wind,fire,ice,thunder,poison,light,dark}.png`（底板 7）＋ 同名 `_glyph.png`（符號 7）；72×72（24×24 邏輯格 ×3 NEAREST）、RGBA8、**alpha 二值（semi 0）**、**3 色（底板）／1–2 色（符號）**、最外 1px 安全邊、`baked_scale 3` |
| 產出（替換 1 檔） | `assets/ui/bar_fill_boss.png`：`#7E6098`→`#9A78B8`（432 px）、`#46345C`→`#5B466F`（208 px）、`#E89E7C`（128 px）不動；opaque 768／semi 0／3 色不變、alpha 逐像素相同；改前原版備份 `_archive/2026-12-25_boss-bar/`（含 `MANIFEST.md`＋`.gdignore`） |
| 色票與對比 | 符號 `#E4ECEF` on 底板 `#17212B` **13.61**；板緣 `#9FB3C8` vs 苔綠 `#52624E` **3.03**／vs 面板 `#0D161F` **8.47**／vs `#34434B` **4.76**；Boss 主體 `#9A78B8` vs `#17212B` **4.46**（改前 `#7E6098` 3.11） |
| 掛載點（工程，未接） | `hud.gd:126`（元素列）、`hud.gd:274`（元素字色改 `COLOR["text"]`）、`loadout_panel.gd:120`、`inventory_panel.gd:190-191`（品級）、`card_panel.gd:88-93`（tier）、`enemy.gd:132-135`+`:197-201`（危險度）、`hud.gd` 新增 `_boss_bar`（`make_bar("boss", 720, 22)` ＋ `StyleBoxFlat` 1px `#E4ECEF` 亮邊）→ 見 `04-asset-spec.md` §1.7／§2.3 |
| 三件套 | ① 量化 QA：`design/reference/2026-12-24_elem-icons/QA.json`（14 檔逐項）、`design/reference/2026-12-25_boss-bar/QA.json`；② 對照圖：`design/ui-export/icon_elem_contact.png`（底板／符號／三背景疊合）、`design/reference/2026-12-25_boss-bar/palette_before_after.png`；③ **實機合成圖：待工程掛載後補**（`inengine_*.png`，1600×900） |
| 狀態 | **圖標 14 檔已入庫、量化 QA 全過；`bar_fill_boss.png` 已改色。實機合成圖與引擎掛載待工程（S2／S3／S12）** |

### 2026-12-24 · pixel-grove 補充道具 15 件（CC0 1.0，調色版）

> 規格：`docs/studio/02-art-bible-v2.md` §3.2.1（地表物件：二值 alpha／≤24 色／最外 1px 安全邊／地面線）；畫布與錨點沿用 `assets/terrain/manifest.json` 既有兩檔（128 小物／192 遺跡結構）。
> 目的：補足森林地圖散佈物與 7 個地標的專屬道具（原本只有 21 件通用地表物）。

| 項目 | 內容 |
|---|---|
| 上游來源 | <https://github.com/goemon-labs/pixel-grove>（**CC0 1.0** — 可商用、免署名、可再分發） |
| 生成 ID | **無**（非生成式工具；是上游手繪等角精靈的**程式調色衍生**） |
| 授權／憑證 | **CC0 1.0**，來源與許可記於 `design/reference/pixel_grove_props/README.md`；15 張上游匯出中間檔隨倉入庫於 `assets/_source/pixel_grove_iso/`（C 類，`.gdignore` 下）→ 授權鏈可自倉內追溯至上游 repo 名與檔名。**⚠ 與 `assets/terrain/objects/` 其餘 21 件（Doubao `seedream_5.0_flash` ＋ 離線 `build/obj3.py`）來源不同，兩者授權狀態必須分開讀**：本 15 件＝**CC0 已清**；原 21 件＝**未登記待補**（`design/assets-inventory.md` §6 第 7 項維持不變、`02-art-bible-v2.md` §5.3 亦不改） |
| 匯出方式 | ① 上游 `collection/*.js` → `tools/pixel_grove_props/runner.js`（Node + `@napi-rs/canvas`）→ `*_iso.png`（440 張，其中 15 張入倉）；② `tools/pixel_grove_props/build_props.py`（Pillow + numpy）：裁 bbox → 調色 → `MEDIANCUT` ≤24 色無抖色 → 2x 最近鄰 → 貼畫布 → `alpha>127→255` 硬邊 |
| 調色參數 | `tools/pixel_grove_props/recolor_lib.py`：降飽和 `sat 0.34–0.52`、亮度 `val 0.80–0.86`、冷青偏移 `tint_a 0.12–0.22`（`tint (52,80,90)` 石系／`(40,56,66)` 木系）、暖色保留 `warm_keep 0.40–0.78`、近黑像素（lum<42）統一 `#17212B`、限色 24、全程無 RNG（可重現）。四組預設 `STONE_RUIN / STONE / WOOD / FIRE` 見 `build_props.py` |
| 尺寸與錨點 | **小物 10 件**：128×128、1x、地面線 y=123（最低不透明列 122）、anchor `(64,120)`；**遺跡結構 4 件**：192×192、2x 最近鄰、地面線 y=187（最低不透明列 186）、anchor `(96,184)`；**`stone_bridge.png`：340×206**（2x sprite bbox 120×94 沿橋軸 `stretch_along_axis(c0=60, band=4, k=56)` 接長，覆蓋 5 格木橋地磚）、anchor `(170,100)` |
| 產出 | `assets/terrain/objects/` 新增 **15 PNG**（0.026 MiB）＋ **15 `.import`**（uid 由 Godot 首次匯入指派，**勿用腳本覆寫**：`build_props.py` 原地重寫時須加 `--skip-import`） |
| 接入（實測 **15/15 已接線**） | `scripts/forest_battlefield.gd`：`SCATTER_OBJECTS`（:25 起）＋ `LANDMARK_PROPS`（:49 起）；地標資料 `data/forest/forest_map.json` 的 `settlement_well`／`creek_bridge`；規格 `data/forest/asset_specs.json` `ground_scatter.{added_files,landmark_props,added_source}`。**逐檔見下表**。原先回報的「13 接入／2 備用（well、stone_bridge）」**已更正為 15/15 已接**：`LANDMARK_PROPS.settlement` 與 `.bridge` 均已存在、兩筆地標都在 `forest_map.json`，且 `probe_perf` 的 `landmarks: 16` ＝ 7 個地標 × 各類道具數之和（grove 3×2＋ruin 4＋plateau 2×2＋settlement 1＋bridge 1＝16，全數落位） |
| 可重建性 | **B（有邊界）**：步驟 ② `python tools/pixel_grove_props/build_props.py --verify` → **15/15 byte-identical**（只需 Pillow + numpy，輸入 15 張 `*_iso.png` 已在倉）；步驟 ①（上游匯出）需自備上游 `collection/` + node，**不在倉內可跑**。邊界與用法見 `tools/pixel_grove_props/README.md` |
| 三件套 | ① 量化 QA：`design/reference/pixel_grove_props/QA.json`（**14/15 pass**，逐档明细见下）② 對照圖：`design/reference/pixel_grove_props/{props_sheet.png, diorama_preview.png, well_placement.png, bridge_placement.png}` ③ 實機：`probe_perf` PASS（`scatter: 629, landmarks: 16`；median 6.90ms vs golden 6.89ms）、`probe_boot` 35/0；**實機截圖待工程補** |
| 對發布紅線影響 | **不新增紅線**（CC0 已清，可直接進商用發布包）。7 條紅線（`02-art-bible-v2.md` §5.3）不因本批變動；§6 授權缺口第 7 項（`assets/terrain` Doubao 21 件）**仍待補**，不因本批 15 件已清而消失 |
| 已知不達標（如實列） | **`stone_bridge.png` 唯一不合規項**：`border_clear=false`（340×206 恰為 sprite bbox，四邊無 1px 透明留白）＋ `ground_sits=null`（非標準 128/192 畫布，不落地）。其餘（二值 alpha、10 色、`.import`、重建一致）全過。技術評估：`default_texture_filter=0`（最近鄰）＋ `.import` `mipmaps/generate=false` ＋ 不進 tile atlas → 無取樣溢色風險；屬「統一規格」合規項而非可見缺陷。**主理人裁定（2026-12-24）= ① 接受為書面例外（不重生）**：`stone_bridge` 是疊在 5 格橋面地磚上的 overlay，bbox 貼邊是設計使然；最近鄰 + 無 mipmap + 不進 atlas → 無溢色風險，屬規格統一項而非可見缺陷。改 342×208 需連動 `forest_battlefield.gd`／`asset_specs.json`／anchor，收益為零。本例外僅限此 1 檔，其餘 14 檔仍按「最外 1px 透明」規格執行；若日後該圖進入 atlas 或改用線性過濾，再按 ② 重生 |
| 狀態 | **15 檔已入庫、已接線、引擎探針 PASS；可重建性 = B（有邊界）；1 項例外（`stone_bridge` 安全邊）已由主理人裁定接受（書面例外，見「已知不達標」列）** |

**15 檔清單與接線**

| 檔案（`assets/terrain/objects/`） | 畫布 / anchor | 調色組 | 接線位置 | 狀態 |
|---|---|---|---|---|
| `glowing_mushroom.png` | 128 / (64,120) | WOOD | `SCATTER_OBJECTS` tag `wood` w5 | 已接線 |
| `stump.png` | 128 / (64,120) | WOOD | `SCATTER_OBJECTS` tag `wood` w4 | 已接線 |
| `rock.png` | 128 / (64,120) | STONE | `SCATTER_OBJECTS` tag `any` w4 | 已接線 |
| `signpost.png` | 128 / (64,120) | WOOD | `SCATTER_OBJECTS` tag `any` w2 ＋ `LANDMARK_PROPS.plateau` | 已接線 |
| `stonelantern.png` | 128 / (64,120) | STONE | `SCATTER_OBJECTS` tag `ruin` w2 ＋ `LANDMARK_PROPS.grove` | 已接線 |
| `torch.png` | 128 / (64,120) | FIRE | `SCATTER_OBJECTS` tag `ruin` w2 | 已接線 |
| `crate.png` | 128 / (64,120) | WOOD | `SCATTER_OBJECTS` tag `ruin` w3 | 已接線 |
| `barrel.png` | 128 / (64,120) | WOOD | `SCATTER_OBJECTS` tag `ruin` w3 | 已接線 |
| `gravestone.png` | 128 / (64,120) | STONE | `SCATTER_OBJECTS` tag `ruin` w2 | 已接線 |
| `campfire.png` | 128 / (64,120) | FIRE | `LANDMARK_PROPS.grove` | 已接線 |
| `mossy_wall.png` | 192 / (96,184) | STONE_RUIN | `LANDMARK_PROPS.ruin` | 已接線 |
| `stone_arch.png` | 192 / (96,184) | STONE_RUIN | `LANDMARK_PROPS.ruin` | 已接線 |
| `stone_column.png` | 192 / (96,184) | STONE_RUIN | `LANDMARK_PROPS.ruin` | 已接線 |
| `well.png` | 192 / (96,184) | WOOD | `LANDMARK_PROPS.settlement` ＋ 地標 `settlement_well`（`[4,14]`） | 已接線 |
| `stone_bridge.png` | **340×206** / (170,100) | STONE_RUIN | `LANDMARK_PROPS.bridge` ＋ 地標 `creek_bridge`（`[48,2]`） | 已接線（QA 一項例外） |

> 附註（不在本批、未混入）：`assets/_standby/pixel_grove_hi_bit/`（53 檔 / 0.70 MiB，50 張 Hi-Bit 原圖 + `catalog.json` + `hi_bit_sheet.png`）屬 Sprint-2+ 主題備料，受 `_standby/.gdignore` 保護、不進匯入、不計入 A/B 類；其產生腳本 `build_hi_pack.py` 仍在 `.tmp_eval/pixel_grove/`（gitignored），**未搬入 `tools/`**，如要保留可重建性須另立卡。
> 另一已知小缺口（本輪不動）：`assets/terrain/manifest.json` 的 `objects` 仍只列原 21 件（`object_count: 21`），新增 15 件只靠 `forest_battlefield.gd` 的兩張表 ＋ `asset_specs.json` 登記；`iso_terrain.gd:95` 雖讀該 manifest 但只用 palette/tile_ref/light/outline/shadow/variants，**運行時無影響**。要補須同步 `object_count` 與 `variants`，屬工程側改動。
