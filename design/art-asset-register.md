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
| P0 | 英雄戰士身體 | 12 分件 × 5 原畫方向；其餘 3 向翻轉/特製 | HeroRig 128px 基準；需補 `NE/SE` 錨點 | 8 向 idle、walk、近戰、劍氣、受擊、格擋、倒地 | `assets/sprites/body_*`、`assets/anim/hero_*.tres` | 現有 3 向，待補 8 向並統一美術 |
| P0 | 守軍劍士 | 共用 12 分件；藍色陣營識別 | HeroRig，同錨點 | idle、walk、攻擊、受擊、倒地 | `scripts/guard_soldier.gd` | 佔位，現以英雄骨架著色 |
| P0 | 水晶/基座 | 核心 1、基座 1、修復圈 1 | 像素貼圖/mesh；統一像素密度與色階 | 常態脈動、碎裂、修復、復原 | `scripts/crystal.gd` | 佔位 mesh |
| P0 | 箭塔 | 主體 1、塔箭 1、模組圖示 7+4 | 靜態結構；模組以材質/掛件分層 | 待機、瞄準、射擊、癱瘓、復原 | `scripts/tower.gd`、`assets/sprites/tower_arrow.png` | 佔位 |
| P0 | 兵營 | 建築 1、旗幟/徽記 1 | 靜態結構；守軍沿用 HeroRig | 待機、受損、解鎖提示 | `scripts/barracks.gd` | mesh 佔位 |
| P0 | 森林敵人 | 8 種 + 巨角鹿王 | 每種按物種 Skeleton3D；共享行走/攻擊/受擊狀態規則 | idle、move、attack、special、hurt、death；首領另有登場/階段 | `scripts/enemy.gd`、`assets/sprites/enemy_*.png` | 佔位全身圖 |
| P0 | 核心戰鬥 VFX | Slash、Wind blades、Hit、Muzzle flash、Shatter、Explosion | 透明像素逐格 PNG；Sprite3D billboard；nearest | 一次性，首尾幀/播放速度資料齊全 | `scripts/fx.gd` | 程式 fallback；待素材匯出 |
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

## 接收/驗收欄

每一組素材交付時補上：檔案路徑、像素尺寸、方向、幀數/FPS、palette 色票、骨架錨點、生成/繪製來源、授權、引擎內截圖。正式替換需確認動畫不抖位、縮放不糊、像素密度/鏡頭/光源一致，且碰撞與攻擊判定仍獨立於視覺素材。
