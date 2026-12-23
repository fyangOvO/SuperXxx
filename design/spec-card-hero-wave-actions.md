# 英雄劍氣（attack_wave）獨立動作表 · 規格與提示詞卡

> 建立：2026-12-18 18:02；定稿：2026-12-18 18:04（發射時機拍板為 **模式 A／F0 即時發射**）。
> 狀態：**規格定稿／待素材／待接入**。模式 B 留作附錄對照，不再作為候選。
> 本卡只定義「角色揮劍放出劍氣」的 8 向動作表；**飛行中的劍氣彈體視覺**（目前是 `projectile.gd` 的發光球體）不在本卡範圍，列為 §十 獨立缺口。
> 公共硬約束、色板、角色設計鎖、方向表沿用 `design/spec-card-hero-actions.md`（單一真源），本卡為便於直接複製而重列。

---

## 一、現況與拆分理由（引擎實查）

| 項 | 現況 | 拆分後 |
|---|---|---|
| 觸發 | 右鍵 `_wave()`；左鍵 `_melee()` | 右鍵改播 `attack_wave` 表 |
| 動畫 | 兩者都 `_play_action("attack")`，共用 `hero_attack_<DIR>.png` 8f@18fps | 新增 `hero_attack_wave_<DIR>.png` 8 向 |
| 命中/發射 | `_wave()` 在**呼叫當幀**建立 `Projectile` 並 launch； attack 表 F4 是近戰命中幀，兩者本就不同步 | **定案：維持 F0 即時發射（模式 A）**；F3 僅作美術上的劍氣脫手視覺 |
| 冷卻 | `_wave_cd = 1.0 / fire_rate`；`fire_rate=4.0` → **0.25s** | 劍氣表 0.444s > 0.25s，連發會重啟動畫（與近战 `MELEE_COOLDOWN=0.34s < 0.444s` 現況同類） |
| 傷害 | `base_damage + (level-1)*4`，`Projectile` 距離判定、可穿透 | **不改**；本卡只換視覺 |
| 回落 | 缺表時 `_rig.play("attack_wave")`（舊 12 分件骨架動畫 `assets/anim/hero_attack_wave.tres` 0.3s） | 缺表行為保留，不影響現有構建 |

**結論**：拆分是純素材＋少量狀態機改動，不觸及傷害、冷卻、彈道數值。

---

## 二、鎖死參數（每張都必須滿足）

| 項 | 值 |
|---|---|
| 單幀畫布 | 512×576 px，RGBA 真透明 PNG |
| 角色內容區 | y 60..518；腳底基線 **y=518**（8 幀零漂移）；頭頂與劍尖不出畫 |
| 橫表 | 幀寬固定 512，**8 幀 → 4096×576**（與現有 32 表同規格） |
| 幀率/時長 | **18 fps，8 幀 ≈ 0.444s，單次非循環**；末幀 F7 = idle F0（像素相同亦可，與 attack 表一致） |
| 引擎檔名 | `assets/sprites/hero_attack_wave_<DIR>.png`（`_atlas_path("attack_wave", DIR)` 直接拼出，無需改命名函式） |
| 色板 | 鎖定 64 色（8 向 walk 並集，§4 第 11 條全列）；成品色數 40–64 且為其子集，**禁止新增色** |
| 畫法 | 手繪像素、離散色階、分段關節、選擇性深藍灰輪廓（禁純黑粗邊）、左上 315° 冷主光 + 底部暖反光；非 3D、非平滑漸層 |
| 視角 | 與 walk／attack 同一 8 向等角斜角 2.5D 機位，不得改成正側視重畫 |
| 方向 | 8 向全原畫（S/SE/E/NE/N/NW/W/SW），**禁止鏡像翻轉**；右手持劍，禁止換手 |
| 陰影 | ≤2px 貼地接觸陰影，禁止大橢圓 |
| 其他 | 無文字／Logo／水印／角標／星標／背景元素 |

### 2.1 與近戰 attack 表的差異（避免畫成同一套）

| 維度 | attack（近戰） | attack_wave（劍氣，本卡） |
|---|---|---|
| 力道方向 | 自上而下前劈，命中後前衝弓步 | **水平前推／橫斬**，劍尖導引一道氣勁出手 |
| 水平質心 | 可前移 ≤20px（弓步） | **≤12px**（站樁式推送，不前衝） |
| 末段姿勢 | F5 餘勢到左前最低點 | F5 手臂前伸定的姿勢，F6 收劍，F7 回站 |
| 劍弧 | 大弧（頭頂→前下 45°） | **短促直線／小弧**，強調「推出去」而非「劈下去」 |
| 劍氣表現 | 無 | 僅 F3–F4 可在劍尖前 1–4 格畫**極窄銀白氣刃**（見 §三）；飛行本體另做 |

---

## 三、8 幀分幀表與發射幀定義

### 3.1 分幀（18fps，幀間隔 55.6ms）

| 幀 | 時間 | 關鍵姿態 |
|---|---|---|
| F0 | 0.000s | 起手：右腳微向後踏實，劍收至右胸前、劍身近乎水平，左手向後平衡，重心在後腳 |
| F1 | 0.056s | 蓄勢：髖部微擰、劍往後收 2–4px，肩膀壓低，發束向後蓄 |
| F2 | 0.111s | 推送起：前腳掌踩實不前衝，右臂由胸前往前直推，劍身轉水平、劍尖朝向 `{DIR_CN}` 前方 |
| **F3** | **0.167s** | **劍氣脫手幀（視覺）**：右臂推至七分滿，劍尖前 1–4 格出現一抹極窄銀白氣刃（`#E5EBEE #F6F9FA #C9D9DC`），手腕有明顯推送停頓；**此幀是美術定義的發射點，不是引擎命中判定點** |
| F4 | 0.222s | 推送定格：右臂全伸、劍尖最遠，氣刃延伸到最長（仍 ≤4 格），上身微前傾但不弓步，髮束甩到最前 |
| F5 | 0.278s | 餘勁：手腕微沉、劍尖下垂 10–15°，氣刃消散（本幀起不得再有氣刃），衣襬開始回落 |
| F6 | 0.333s | 收劍：劍沿原路線拉回右側，重心回中，髮束回落 |
| F7 | 0.389s | 回站：回到 idle F0 站姿，可無縫銜接待機；與 idle F0 像素相同允許 |

### 3.2 發射幀（已定案：模式 A／F0 即時發射）

引擎現在是 `_wave()` **呼叫當幀** 建立 `Projectile`；也就是 F0 就發射，比美術上的 F3 早 3 幀（≈0.167s）。這與近戰「F4 命中、傷害即時結算」是同類不同步，**不是 bug**。

**定案（2026-12-18 18:04，用戶拍板）：模式 A —— 保留 F0 即時發射。**

- 傷害、冷卻（0.25s）、彈道、後座、震屏全部不改；`_wave()` 內的 `Projectile.new()/launch()` 區塊原樣保留。
- F3 只是**美術上的劍氣脫手視覺幀**，不承擔任何引擎邏輯；接受畫面上劍氣先出、劍尖後到 ≈0.167s 的偏差（與近戰 F4 命中／傷害即時結算同類）。
- 素材不必因這個決定做任何調整；§三、§五的分幀與氣刃限制照原樣生成。

<details><summary>附錄：模式 B（嚴格同步，未採納）</summary>

把 `Projectile.new()/launch()` 延後到 F3 觸發（計時器 ≈0.167s，或由 `_advance_action()` 在 frame==3 時觸發一次）。手感會變慢、且受 hit-stop／頓幀影響，需重新試玩確認。若日後改採，素材不用重做，只改接入時機。

</details>

### 3.3 氣刃限制（硬性）

- 只出現在 **F3、F4 兩幀**，其餘幀禁止任何氣刃／拖影／粒子。
- 寬度 ≤4px，長度 ≤32px（約 4 格），輪廓跟劍尖方向；只用色板 `#C9D9DC #E5EBEE #F6F9FA #9FA9B5`。
- **禁止**發光、光暈、過曝、彩虹、藍紫火焰、能量球、文字或符號；氣刃不是獨立飛行物，不得畫到離劍尖太遠（>4 格）。
  - 註（2026-12-21 澄清）：此限制**只約束本動作表**——特定含義是「別把飛行劍氣塞進角色幀」。飛行中的劍氣彈體**允許且應該做為獨立精靈素材**，見 §十「飛行劍氣本體視覺」與 `design/prompts-sword-energy-projectile.md`（`sword_wave`）。也就是說：動作表盡量只到劍尖反光，飛行物拆成單獨一張 sprite sheet，引擎按速度方向旋轉。

---

## 四、公共提示詞塊（正向 = 公共 + §五；反向 = §七）

### 4.1 中文正向 · 通用硬約束

```text
【输出硬约束 — 全部满足，缺一即退】
1. 真透明底 RGBA（alpha=0），不要把棋盘格画进图；若无法透明，改用纯洋红 #FF00FF 纯色底并在交付说明注明。
2. 锁定 64 色色板（见第 11 条），成品像素级颜色必须是这 64 色的子集，禁止新增色；同一平涂区域颜色完全一致（同色相邻率 ≥55%），禁止像素噪声抖动。
3. 原生像素格 1:1 交付，禁止小图放大、重采样、抗锯齿。
4. 手绘像素画，非 3D 渲染：离散色阶块按形体走向铺色、分段关节、选择性深蓝灰轮廓（禁纯黑粗边）、左上 315° 冷主光 + 底部环境反光。
5. 眼睛 6 层：深色眼眶 / 暖白眼白 / 带深浅的虹膜 / 深色瞳孔 / 冷白高光点 / 下睑反光。
6. 画布 512×576 / 帧，脚底基线 y=518 固定（±2px），角色内容区 y 60..518；水平质心漂移 ≤12px（剑气是站桩推送，不是前冲弓步）；头顶与剑尖不得出画，左右留白 ≥12px。
7. 每帧都是不同关键姿态，禁止复制同一帧、禁止 2 姿态交替充数（F0 与 F2、F1 与 F3 不得同姿）。
8. 最多 1–2px 贴地阴影，禁止整块椭圆大阴影。
9. 与参考帧同一角色同一设计：靛紫色头发高发髻+金色发圈、齐刘海、琥珀棕眼、绿色运动夹克（白色立领内衬+白色拉链）、深靛蓝长裤、红橙白底运动鞋、右手银色直剑金色十字护手；禁止换色/换装/换脸/换手。
10. 8 向全原画，禁止镜像翻转；画面内禁任何文字、Logo、水印、角标、星标或背景元素。
11. 色板（64 色）：#0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2
```

### 4.2 English positive · shared hard constraints

```text
[OUTPUT HARD CONSTRAINTS — all required]
1. True transparent RGBA (alpha=0). Never paint a checkerboard; if transparency is impossible use solid magenta #FF00FF and note it.
2. Locked 64-color palette (listed in item 11): every final pixel must be a subset of these 64 colors, no extra colors. Uniform flat fills (same-color adjacency >=55%), no dithering or pixel noise.
3. Native pixel grid 1:1, no upscaling, resampling or antialiasing.
4. Hand-drawn pixel art, NOT 3D render: discrete color bands following anatomy, segmented joints, selective dark blue-grey outline (no thick pure black), cold key light from upper-left 315 degrees with warm bounce at the bottom.
5. Six-layer eyes: dark socket, warm sclera, shaded iris, dark pupil, cool white highlight, lower-lid bounce light.
6. Canvas 512x576 per frame, foot baseline fixed at y=518 (+-2px), character content within y 60..518; horizontal centroid drift <=12 px (this is a planted push, NOT a lunging slash); head top and sword tip stay inside the canvas (>=12 px margin left and right).
7. Every frame is a distinct key pose; no copied frames, no 2-pose alternation (F0 must differ from F2, F1 from F3).
8. At most a 1-2px contact shadow; no large elliptical ground shadow.
9. Same character as the reference frame: indigo-violet hair in a high bun with a gold hair tie, straight bangs, amber-brown eyes, green track jacket with white collar lining and white zipper, dark indigo trousers, red-orange sneakers with white soles, silver straight sword with gold crossguard held in her RIGHT hand; no recoloring, no costume change, no face change, no sword-hand swap.
10. All 8 directions hand-drawn originally; never mirror-flip. No text, logo, watermark, corner badge, star mark or background elements inside the frame.
11. Palette (64 colors): #0D111F #136F5A #1B9A6F #1C3437 #1E1632 #2F1036 #317C69 #329977 #352751 #3B545D #3B8373 #3E2E4E #3F1445 #433F62 #451522 #473976 #4D407E #4E417E #4E4B78 #551D65 #56537B #5E152E #60193D #616479 #628C88 #641920 #6550A0 #6AB09B #70667B #7D7A85 #81C8B2 #834B2E #842732 #84849D #8C4F50 #8E9BA8 #934928 #94A6AF #9D5E2C #9D6571 #9F2A34 #9FA9B5 #A0D1C5 #AE4C4D #AF7A7D #B26856 #B5ADB8 #B5C9CD #C9D9DC #CA6D61 #CF7F7A #D68E52 #D88B7A #D8A84C #DB9183 #E5EBEE #E79D8A #F0A98E #F1D1CD #F2B09C #F2CA65 #F6F9FA #FAB79D #FABDA2
```

---

## 五、劍氣動作內容段（正向，貼在公共塊後面）

### 5.1 中文內容段

```text
任务：同一角色的 attack_wave 剑气推送动作像素精灵表，8 帧单次（18 fps，约 0.444 秒，非循环，剑气脱手视觉帧 F3）。角色设计、配色、机位、像素密度与参考帧完全一致；参考帧只提供人物设计与画法，姿态按下列分帧重画。这是水平推送剑气，不是近战下劈；禁止照抄 attack 表的挥砍弧线。

【方向】{DIR_CN}
【画布】单帧 512×576 透明 PNG；横排 8 帧 → 4096×576；支撑脚脚底 y=518；角色内容 y 60..518；头顶、剑尖与剑气不出画（左右留白 ≥12px）。
【分帧关键姿态】
F0 起手：右脚微向后踏实，剑收至右胸前、剑身近乎水平，左手向后平衡，重心在后脚。
F1 蓄势：髋部微拧，剑向后收 2–4px，肩膀压低，发束向后蓄。
F2 推送起：前脚掌踩实但不前冲，右臂由胸前往前直推，剑身转水平、剑尖朝向画面前方，夹克下摆起动。
F3 剑气脱手：右臂推至七分满，剑尖前 1–4 格出现一抹极窄银白气刃（只用 #C9D9DC / #E5EBEE / #F6F9FA），手腕有明显推送停顿。
F4 推送定格：右臂全伸、剑尖最远，气刃延伸到最长（≤4 格），上身微前倾但不弓步，发束甩到最前。
F5 余劲：手腕微沉、剑尖下垂 10–15°，气刃消散（本帧起不得再有气刃），衣摆开始回落。
F6 收剑：剑沿原路线拉回右侧，重心回中，发束回落。
F7 回站：回到与 idle F0 一致的站姿，剑归右侧下垂，可无缝衔接待机。

【硬性要求】
- 这是站桩式水平推送：水平质心偏移 ≤12px，禁止前冲弓步、禁止跳起；支撑脚始终 y=518。
- 气刃只出现在 F3 与 F4 两帧，宽 ≤4px、长 ≤32px，紧扣剑尖方向，不得画成独立飞行的剑气弹；其余 6 帧禁止任何气刃、拖影或粒子。
- 禁止发光、光晕、过曝、彩虹、蓝紫火焰、能量球、文字或符号。
- 剑全程握在右手；不得换手、双手握持、多把剑或脱手；剑身不得出画、弯曲、断裂。
- 8 帧为 8 个不同关键姿态（F7 与 idle F0 同姿允许，其余 7 个互不相同），禁止 2 姿态交替。
- F2–F4 剑尖轨迹是一条短促直线或小弧，强调推出去，不是从上往下的大弧劈砍。
```

### 5.2 English content

```text
Task: attack_wave sword-energy push sprite sheet of the SAME character, 8 frames one-shot (18 fps, about 0.444 s, non-looping, visual release frame F3). Character design, palette, camera and pixel density must match the reference frame exactly; the reference only supplies identity and rendering style, redraw the poses as listed below. This is a HORIZONTAL PUSH releasing sword energy, NOT a downward melee chop — do not copy the attack sheet's big overhead arc.

[FACING] {DIR_EN}
[CANVAS] 512x576 transparent PNG per frame; 8 frames in a horizontal strip -> 4096x576; supporting foot at baseline y=518; character content within y 60..518; head top, sword tip and energy edge must stay inside the canvas (>=12 px margin left and right).
[KEY POSES PER FRAME]
F0 wind-up: right foot steps slightly back and plants, sword drawn to the right chest almost horizontal, left arm counterbalances behind, weight on the back foot.
F1 gather: hips twist slightly, sword draws back 2-4 px, shoulders lower, hair gathers backward.
F2 push start: front foot plants without lunging, right arm drives forward from the chest, blade turns horizontal with the tip pointing in the facing direction, jacket hem starts trailing.
F3 energy release: right arm at seven-tenths extension, a very narrow pale silver energy edge appears 1-4 pixels ahead of the sword tip (only #C9D9DC / #E5EBEE / #F6F9FA), visible pause at the wrist.
F4 push freeze: right arm fully extended, sword tip at its furthest point, energy edge at maximum length (<=4 px grid cells), torso leans slightly forward but no lunge, hair thrown forward.
F5 follow-through: wrist dips, sword tip drops 10-15 degrees, energy edge dissipates (no energy edge from this frame onward), jacket hem falls back.
F6 recover: blade draws back along the same path to the right side, weight recenters, hair drops.
F7 return to stance: exact idle F0 standing pose, sword hanging at her right side, seamless lead into idle.

[HARD REQUIREMENTS]
- Planted horizontal push: horizontal centroid drift <=12 px; no lunging, no jump; supporting foot fixed at y=518.
- Energy edge ONLY on F3 and F4, at most 4 px wide and 32 px long, hugging the sword-tip direction, never a separate flying projectile; no energy edge, trail or particle on the other 6 frames.
- No glow, bloom, overexposure, rainbow, blue-purple flame, energy orb, text or symbols.
- Sword stays in her right hand; no hand swap, no two-handed grip, no multiple swords, no dropping; blade must not leave the canvas, bend or break.
- 8 frames are 8 distinct key poses (F7 equals idle F0; the other 7 all differ); no 2-pose alternation.
- F2-F4 blade tip traces a short straight line or small arc — a push, not a big overhead downward slash.
```

---

## 六、8 方向替換表

| DIR | `{DIR_CN}` | `{DIR_EN}` | 參考幀（裁自 `assets/sprites/hero_walk_<DIR>.png` x=0..511） |
|---|---|---|---|
| S | 正面朝向镜头（南向），全身正面 | facing south, front view toward the viewer | `hero_walk_S.png` 第 1 幀 |
| SE | 斜向畫面右下的 3/4 前視（東南向） | three-quarter front view facing bottom-right (south-east) | `hero_walk_SE.png` 第 1 幀 |
| E | 畫面右側的正側面（朝右，東向） | right-side profile facing right (east) | `hero_walk_E.png` 第 1 幀 |
| NE | 斜向畫面右上的 3/4 背面（東北向） | three-quarter back view facing upper-right (north-east) | `hero_walk_NE.png` 第 1 幀 |
| N | 正背面，背對鏡頭（北向） | back view facing away from the viewer (north) | `hero_walk_N.png` 第 1 幀 |
| NW | 斜向畫面左上的 3/4 背面（西北向） | three-quarter back view facing upper-left (north-west) | `hero_walk_NW.png` 第 1 幀 |
| W | 畫面左側的正側面（朝左，西向） | left-side profile facing left (west) | `hero_walk_W.png` 第 1 幀 |
| SW | 斜向畫面左下的 3/4 前視（西南向） | three-quarter front view facing bottom-left (south-west) | `hero_walk_SW.png` 第 1 幀 |

> 8 向各自原畫；禁止拿 S 翻成 W、拿 SE 翻成 SW。劍氣推送方向必須與 `hero_attack_<DIR>.png` 的朝向一致；W 向劍在人物右手的畫面位置以 `hero_walk_W.png` 為準。

---

## 七、反向詞（通用 + 劍氣專屬）

```text
禁止：3D 渲染、平滑打光、球体高光、空气笔、柔焦、抗锯齿、抖动噪点、高频噪声、随机散点、写实材质、向量图、赛璐璐动漫风、体素方块拼贴、白方块眼、纯黑粗描边、每个零件独立描边、模糊、光晕、过曝、文字、水印、Logo、混合像素尺寸、灰白棋盘格假透明、小图放大糊感、整块烘焙阴影、多帧复制粘贴、2 姿态交替冒充多帧、帧间上下弹跳/忽大忽小、镜像翻转代替原画、换发色/换服装/换脸、左手持剑/双手持剑/多把剑、剑身出画/断裂/弯曲/发光、色板外的新颜色、血迹/断肢、角标星标。
禁止：从上往下的近战大劈砍、前冲弓步、跳起发力、剑气只出现在单帧以外的帧、画成独立飞行弹体或能量球、蓝紫火焰、彩虹光、发光拖尾、粗大气刃、剑尖离开角色超过 4 格、F5 之后仍有气刃。
```

```text
NEGATIVE: 3d render, smooth shading, airbrush, soft gradient, spherical highlight, depth of field, blurry, antialiasing, dithering noise, film grain, high-frequency noise, random speckles, photorealistic, vector art, cel-shaded anime, voxel blocky body, single white square eye, thick pure black outline, uniform outline, glow, bloom, overexposed, text, watermark, logo, mixed pixel scale, fake checkerboard transparency, upscaled low-res blur, baked large ellipse shadow, copied identical frames, two alternating poses for multiple frames, vertical bounce or size flicker between frames, mirror-flipped directions, recolored hair, changed outfit, changed face, sword in left hand, two-handed grip, multiple swords, sword leaving canvas, bent or glowing blade, colors outside the 64-color palette, blood, gore, extra corner badge or star watermark.
NEGATIVE: overhead downward melee chop, lunging step, jumping takeoff, energy edge on any frame other than F3 and F4, separate flying projectile or energy orb, blue-purple flame, rainbow light, glowing trail, thick energy blade, sword tip more than 4 cells away from the character, any energy edge remaining from F5 onward.
```

---

## 八、驗收門檻（與 walk／8 向動作表同口徑）

使用 `python tools/review_hero_actions.py <橫表或幀目錄> design/reference/hero_se_actions/combat_actions_manifest.json`（palette64 用既有 64 色 manifest）。

| 項 | 門檻 |
|---|---|
| 尺寸 | 每表 4096×576，8 幀，單幀 512×576；橫表與逐幀逐像素一致 |
| 色數 | 40–64，且色板外像素 = 0；半透明像素 = 0 |
| 同色相鄰 | ≥55%（既有 8 向動作表實測 83–87%，以此為品質基準） |
| 相鄰色差 / 劇變 | 平均 4–8；>30 占比 ≤12%（既有表 4–7%） |
| 孤立像素 | ≤5%（既有表 0%） |
| 基線 | 8/8 幀原始最低不透明像素 y=518（單點接地也算），零漂移 |
| 質心 | 水平漂移 ≤12px；F7 回起始 ±3px |
| 幀唯一性 | 8/8 哈希唯一（F7=idle F0 為跨表銜接，不算表內重複） |
| 輪廓 IoU | F2–F4 相鄰幀 ≤0.88（推送要看得見變化）；F6–F7 可 ≥0.95 |
| 氣刃 | 僅 F3/F4 出現，寬 ≤4px、長 ≤32px、色板內；其餘 6 幀 0 像素 |
| 目視 | 8 向角色一致、右手持劍、無鏡像；推送方向與 attack_<DIR> 一致；不得畫成近戰下劈 |

---

## 九、接入計畫（素材到齊後，預計改動點）

> 現在**不改動任何程式**；以下是到貨後的清單，便於逐項勾對。

1. **常數**：`ACTION_FPS` 加 `"attack_wave": 18.0`（`scripts/hero.gd` L23）。
2. **檔名**：`_atlas_path("attack_wave", _facing)` 自動拼出 `hero_attack_wave_<DIR>.png`，命名函式不改（L290）。
3. **狀態機**（L227–245）：
   - `if _action == "hurt" and action == "attack"` → 加上 `or action == "attack_wave"`（受擊可打斷劍氣）。
   - `if _action == action and action != "attack"` → 改為 `and action != "attack" and action != "attack_wave"`（劍氣冷卻 0.25s < 動畫 0.44s，連發須可重入）。
   - 優先級註記改為 dead > hurt > attack / attack_wave。
4. **觸發**（L392 `_wave()`）：`_play_action("attack")` → `_play_action("attack_wave")`；缺表時保留 `_rig.play("attack_wave")`。
5. **發射時機（已定案 A）**：`_wave()` 的 `Projectile.new()/launch()` 區塊**原樣保留、不改程式**；F3 僅為美術視覺幀。模式 B（延到 F3 觸發）未採納，見 §3.2 附錄。
6. **8 向齊備**：8 張表一次接入；缺任一方向時該方向回落舊骨架，不報錯（沿用 `_play_action` 回傳 false 的路徑）。
7. **驗證**：新增 `tools/hero_wave_actions_probe.gd/.tscn`，覆蓋 8 表存在/尺寸、右鍵觸發、連發重入、受擊打斷、死亡優先、缺表回落、與 attack 表互不覆蓋；跑原 `hero_actions_probe.tscn`、`hero_8dir_actions_probe.tscn` 回歸 + 主場景 headless 冒煙。
8. **文件**：素材登記表加驗收列、評審報告加章節、规格卡 §一 狀態改「已接入」。

---

## 十、待你確認 / 獨立缺口

| 項 | 影響 | 閉合方式 | 不閉合後果 | 狀態 |
|---|---|---|---|---|
| 發射時機（§3.2） | 手感與視覺同步 | 用戶已拍板 | 按 A 做 | **已定案 A（F0 即時發射，不改程式）** |
| 8 向素材 | 拆表能否上線 | 依本卡生成 → 驗收 → 接入 | 維持共用 attack | 待提供 |
| 氣刃是否要更強 | 決定 F3/F4 表現幅度 | 你可要求加宽至 6px／延伸到 6 格 | 按 ≤4px／≤4 格 | 待確認 |
| **飛行劍氣本體視覺** | 目前是 `projectile.gd` 發光球體，與像素風不符 | 另出「劍氣彈體」規格（建議 3 幀橫向 64×32，同 64 色板，8 向可鏡像或全原畫另定） | 角色動作是像素風、飛行物是 3D 球 | 獨立缺口 |
| 素材授權 | 新包需補集中授權表 | 生成後提供來源/授權/憑證 | 新素材無登記 | 待補 |

---

銀橙AI出品，官網 https://yinchengai.cn/，反饋郵箱：yincheng@yinchengai.cn，微信公眾號：銀橙AI。
