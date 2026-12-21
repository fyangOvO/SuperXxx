# 美術素材總表

本表是正式素材製作與替換的單一追蹤清單。先補足玩法已使用的素材，再按戰役解鎖順序補內容；新素材完成後在此標記路徑、方向、動畫、規格與授權。

全類別統一美術基準見 [art-direction.md](art-direction.md)；像素工具選型與清稿流程見 [pixel-art-tooling.md](pixel-art-tooling.md)；主題素材方向與版本順序見 [theme-roadmap.md](theme-roadmap.md)。

## 統一角色骨架規格

| 規則 | 統一值 |
|---|---|
| 人形共用骨架 | `scenes/hero_rig.tscn` + `scripts/hero_rig.gd` 的 Skeleton3D；英雄與守軍共用同一骨架、部件命名、動畫庫和方向錨點 |
| 部件 | `body_*` 12 個身體分件；裝備使用 `gear_*` 覆蓋分件；武器掛 `wield` |
| 方向 | 目標 8 向：原畫 `S/SE/E/NE/N`；`SW/W/NW` 可由 `SE/E/NE` 翻轉，逐項檢查裝備/武器方向；目前程式僅有 `S/N/E` 錨點，需補 `SE/NE` |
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
| P0 | 箭塔 | 主體 1、塔箭 1、模組圖示 7+4 | 靜態結構；模組以材質/掛件分層 | 待機、瞄準、射擊、癱瘓、復原 | `scripts/tower.gd`、`assets/tower/*.png` | **已接入**（2026-12-21 P0：主體 + 4 向塔頂 + 癱瘓態 + 11 模組圖示；塔箭發射物仍程序色塊） |
| P0 | 兵營 | 建築 1、旗幟/徽記 1 | 靜態結構；守軍沿用 HeroRig | 待機、受損、解鎖提示 | `scripts/barracks.gd` | mesh 佔位 |
| P0 | 森林敵人 | 8 種 + 巨角鹿王 | 每種按物種 Skeleton3D；共享行走/攻擊/受擊狀態規則（森林狼目前為整圖逐幀過渡稿，見下方接收記錄） | idle、move、attack、special、hurt、death；首領另有登場/階段 | `scripts/enemy.gd`、`assets/sprites/enemy_*.png`、`assets/sprites/wolf_idle.png`、`assets/sprites/wolf_walk.png` | 佔位全身圖；**森林狼已接入正式整圖精靈表（pixellab v3 過渡稿）**，其餘 7 種 + 首領仍佔位 |
| P0 | 核心戰鬥 VFX | Slash、Wind blades、Hit、Hit暴擊、Muzzle flash、Shatter、Explosion、大爆炸、Gem burst | 透明像素逐格 PNG；AnimatedSprite2D；nearest | 一次性，首尾幀/播放速度資料齊全 | `scripts/fx.gd`、`data/vfx/manifest.json`、`assets/fx/*.png`、`assets/mob/*.png` | **已接入**（2026-12-21 P0：8 核心 VFX + 6 小怪攻擊特效＝14 key 全部註冊；程式特效降為 fallback）；Wind blades 元素彈道仍佔位 |
| P1 | 元素 VFX | Fire、Ice、Lightning、Poison、Wind、Holy、Dark | 每元素 1 彈道 + 1 命中；共享尺寸/幀速 | 火焰、冰碎、雷擊、毒霧、風刃、聖光、暗影 | `scripts/projectile.gd`、`scripts/elements.gd` | 程式色彩佔位 |
| P1 | 守軍職業 | 劍士、弓手、槍兵各 1 套外觀 | 同 HeroRig；弓/槍武器掛 `wield` | 共用基礎動作；弓加拉弓/射擊，槍加突刺 | barrack tree unlocks | 待製作；目前只實作劍士玩法 |
| P1 | 英雄裝備外觀 | 9 欄位 × 已解鎖品級；頭、身、頸、手、腿、護腿、鞋、披風、武器 | `gear_<slot>_<direction>.png` 覆蓋骨架掛點 | 待機時輪廓不穿插；武器依手部錨點 | `scripts/equipment.gd`、`scripts/hero_rig.gd` | 部分佔位/缺圖隱藏 |
| P1 | 掉落/成長 VFX | Gem burst、Level up、Heal、稀有掉落光柱 | 透明像素逐格 PNG；一次性或 loop 標記 | 撿取、升級、治療、稀有掉落 | `scripts/pickup.gd`、HUD | 待素材匯出 |
| P1 | 森林環境 | 草地、林石、灌木、路徑、出生點提示 | 16/32px tile；環境物件按模組拼接 | 風動/發光素材選做 | `scripts/main.gd`、`assets/sprites/terrain_grass.png` | 佔位地板與石柱 |
| P2 | 街道敵人/首領 | 8 種 + 黑幫老大 | 人形使用共用人形骨架；車/炸物分開 rig | 遠程、衝撞、自爆、召援等行為動作 | 街道主題待加入 | 待製作 |
| P2 | 公司敵人/首領 | 8 種 + 機械 CEO | 人形共用骨架；無人機/砲台用獨立機械骨架 | 駭入、護盾、EMP、飛行、階段轉換 | 公司主題待加入 | 待製作 |
| P2 | 古代敵人/首領 | 弓兵、騎兵、投石車與首領陣容 | 人形共用骨架；坐騎/攻城器材專用 rig | 拉弓、衝鋒、投石、陣型攻擊 | 古代主題待設計 | 待製作 |
| P2 | UI 圖示與肖像 | 7 元素、卡片/事件/裝備/技能/敵人圖鑑 | 32/64px 透明 PNG，同一像素密度和像素邊框 | 靜態；hover/選取用色版切換 | `scripts/*_panel.gd` | 文字/色塊佔位 |
| P2 | 背景音樂與音效 | 主題 BGM；近戰、技能、守軍、敵人、首領、UI | WAV/OGG 命名表；一致響度 | 一次性 SFX；BGM loop | `scripts/sfx.gd`、`scripts/music.gd` | 核心有素材，待守軍與新玩法補齊 |

## 低精度原型佔位備選來源（不進正式素材）

> 用途邊界：以下來源**只作開發期的低精度原型佔位**，用於先跑通動畫/方向/拼表等工程邏輯；**正式素材一律走 [art-direction.md](art-direction.md) + [art-style-handpainted-spec.md](art-style-handpainted-spec.md) 的高精度手繪路線，不得用本節來源頂替**。

| 來源 | 許可 | 可取用的部分 | 本專案定位 | 備註 |
|---|---|---|---|---|
| [nb3-pixel-character-craft](https://github.com/cayden970207/nb3-pixel-character-craft)（`starters/`、`mannequins/`、`samples/`） | CC0 1.0（可商用、無署名）；`tools/`、`viewer/`、`*.md` 為 MIT | 12 張像素母版、28 套 2-Bone IK 素體（1,184 幀）、14 套 NPC 通用動作、展示樣例 | **低精度原型佔位備選**：僅在需要快速起佔位動畫/方向預覽時借用，替換現有 Kenney/程式佔位圖的候選之一 | 畫風（1px 純黑描邊、點狀嘴）與尺寸（32–128px）不符高精度規範；**不採用**其「鏡像補 8 向」——本專案 D6 已定 8 向全原畫，禁止用鏡像頂替 |

**採用規則（與主流程不衝突）**：本節素材只進 `assets/` 的佔位區並在狀態欄標 `佔位(低精度來源)`；一旦正式素材交付即替換，不與高精度素材混用同一批次；不因「有 CC0 可用」而回退任何已凍結的精度/方向/換裝決策。

## 素材來源與授權登記（集中）

> 單一真源：所有正式素材的來源/授權在此登記；各驗收欄只寫「授權見本節」。
> 狀態口徑：`已登記` = 權利人已聲明授權範圍；`憑證待補` = 尚無書面/截圖證據。**三個英雄包目前只有用戶文字聲明、無憑證檔**——對外發布前建議先留存該聲明截圖或補委託/生成紀錄，降低舉證風險。

| 素材組 | 檔案/目錄 | 來源 | 授權類型 | 憑證 | 商用/改作/再分發 | 狀態 |
|---|---|---|---|---|---|---|
| 森林狼 idle/walk | `assets/sprites/wolf_idle.png`、`wolf_walk.png` | Pixellab MCP `ForestWolf`（v3 參考圖 → `animate_character` pixminimax） | Pixellab 付費生成產出 | 帳號/生成紀錄 `a63d4bb6-7ab4-4e46-a441-9fa7ede44807` | 輸出可用於遊戲；原始角色依 Pixellab 生成條款 | **已登記**（條款原文待存檔） |
| 英雄 8 向 walk 2K | `assets/sprites/hero_walk_<DIR>.png`、`design/reference/hero_8dir_walk/` | 用戶聲明：**委託生成**（取得檔 `hero_swordswoman_8dir_walk_2K_64colors (1).zip`） | **AI 生成服務產出 / 其他**（用戶聲明） | **無憑證檔**（本輪未提供；待補委託/生成紀錄或條款截圖） | **允許商用、改作、再分發**（用戶聲明） | **已登記（依用戶聲明；憑證待補）** |
| 英雄 SE idle/attack/hurt/dead（含 8 幀版） | `design/reference/hero_se_actions/`、`hero_se_actions_8f/` | 用戶聲明：**委託生成**（取得檔 `hero_se_combat_actions_4pack_64color_512x576.zip`、`...(1).zip`） | **AI 生成服務產出 / 其他**（用戶聲明） | **無憑證檔**（本輪未提供；待補委託/生成紀錄或條款截圖） | **允許商用、改作、再分發**（用戶聲明） | **已登記（依用戶聲明；憑證待補）** |
| 英雄全 8 向 idle/attack/hurt/dead 32 表 | `assets/sprites/hero_{idle,attack,hurt,dead}_{DIR}.png`、`design/reference/hero_8dir_actions/` | 用戶聲明：**委託生成**（取得檔 `hero_8dir_combat_actions_32sheets_64color_512x576.zip`） | **AI 生成服務產出 / 其他**（用戶聲明） | **無憑證檔**（本輪未提供；待補委託/生成紀錄或條款截圖） | **允許商用、改作、再分發**（用戶聲明） | **已登記（依用戶聲明；憑證待補）** |
| 低精度原型佔位 | 見上節 | nb3-pixel-character-craft（GitHub） | CC0 1.0（工具/MIT） | 開源授權頁 | 可商用、無署名 | **已登記** |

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
