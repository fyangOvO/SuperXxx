# 森林狼 attack / hurt / death 三態缺口方案（另案）

> **执行进度（2026-12-23 16:05，分支 `cleanup/2026-12`）**：**3 张主表已按本文规格补齐并入库** `assets/sprites/wolf_{attack,hurt,death}.png`（各 6144×768 / 8 帧 / 24 帧，Godot 已生成 `.import`）；按 A0 接入将 `WOLF_ATTACK_TIME`/`WOLF_HURT_TIME` 调为 `8.0/12.0`（0.667s），未触碰战斗数值。因方案 §5 提及的 `build/forest_enemies/` 不在本机，生成路线改为本地重建等价程序化画师 `tools/wolf_three_states_gen.py`：从 `wolf_idle.png` F0 分解部位、沿用 26 色锁色板与眼睛/颈圈/毛流做姿态重组（零新色、原生 1:1 像素格、二值 alpha）。独立验收 `tools/verify_wolf_three_states.py` → `design/wolf_three_states_audit.json`：**24/24 帧 L1 全过、total_errs=0**（攻击/受击严格质心 ≤26px、宽高 ≤12%；死亡侧倒质心 24.3px ≤26，宽高变化按 §3「一次性动作放宽」记信息性警告）。回归探针全过。2026-12-23 16:12 补齐 §2 配套 **24 张逐帧 PNG**（`design/wolf_three_states_delivery/frames/wolf_{attack,hurt,death}_f0..f7.png`，24/24 与主表切片逐像素一致）与 **`QA_wolf.json`**（与森林敌人包 `QA_<kind>.json` 同构，wolf 专属 L1 门，3 态 `all_pass=true`、0 错误；生成器 `tools/build_wolf_delivery.py`）。2026-12-23 16:20 补齐 §2 的 `manifest.json`（3 笔，逐栏实测精确）与 `SELF_REPORT_wolf.md`（seed／26 色锁色板／每部位处理／工具名／完整提示词）。2026-12-23 16:25 补齐 §2 的三张对照图（实为 5 张 PNG）：`wolf_{attack,hurt,death}_contact.png`（4×2，1536×768）、`wolf_three_states_overview.png`（idle 基线 vs 三态，4×8）、`game_scale_wolf_three_states.png`（169px 游戏尺度 4×8 + 4× 放大重点帧），由 `tools/make_wolf_contact_sheets.py` 从入库主表最近邻生成，24/24 contact 格逐像素复算精确、目视确认同一只狼。2026-12-23 16:32 修复 §8 第 4 条：`tools/wolf_probe.gd`（27 PASS）、`tools/wolf_actions_probe.gd`（28 PASS）、`tools/wolf_showcase.gd`/`.tscn`（8 PASS，同步改写为 Node2D）全部脱离 3D 遗留 `Vector3`/`Sprite3D`，覆盖五态切换、8 帧 hframes、基线偏移与死亡后 `queue_free`；回归 `forest_enemy_sheet_probe` 188/188、`acceptance_probe` 30 PASS/2 SKIP、`p3_full_probe` 11/11。§8 1–4 条全部完成，验收汇总见 `design/wolf-three-states-acceptance.md`。

- 編號：規格卡 #WOLF-003（承接 #WOLF-001 idle、#WOLF-002 move）
- 日期：2026-12-23
- 性質：**素材缺口方案**，只管素材與其接入路徑；技能線與實機手感不在範圍內
- 上位依據：`spec-card-wolf-actions.md`（舊 Pixellab 路線，已過時）、`spec-card-forest-enemies.md`、`forest-enemies-sample-gate.md`、`forest-enemies-pack-acceptance.md`、`art-style-handpainted-spec.md`
- 結論：**缺口 = 3 張 6144×768 橫排表（24 幀）**；沿用已入库 wolf 的 26 色鎖色板與程序化畫師路線，**不套森林敵人 40 張表的 L1 門檻**，改按下表 wolf 專屬基線派生門驗收。

---

## 一、缺口現狀（實測，非自報）

`assets/sprites/` 目前只有 `wolf_idle.png`、`wolf_walk.png` 兩張狼表；`wolf_attack.png` / `wolf_hurt.png` / `wolf_death.png` 均不存在。

| 項 | `wolf_idle.png` | `wolf_walk.png` | 森林敵人 40 表（對照） |
|---|---|---|---|
| 尺寸 / 幀 | 6144×768，8 幀 × 768² | 同左 | 768²×8 / 512²×8 / 1536²×8 |
| alpha | `{0,255}` 二值 | `{0,255}` | `{0,255}` |
| 主體覆蓋率 | 10.89–10.99% | 10.52–11.07% | **≥45%**（swarm 最低 45.25%） |
| 色數 | 22–26 | 18–23 | 40–72（boss 80–120） |
| 相鄰色差均值 | 4.13–4.47 | 3.45–3.91 | 4.0–8.0 |
| 劇變 >30 | 5.46–5.49% | 4.74–5.17% | ≤12% |
| 同色相鄰 | 88.47–89.85% | 90.51–92.15% | ≥55% |
| 孤立像素 | 0.0% | 0.0% | ≤5% |
| 最大同色方塊 | **≥40** | ≥40 | ≤24 |
| 腳底基線 | 全 8 幀 y=660（部分 664/669 為爪尖） | y=660（F4 爪尖 669） | base 660/440/1320，漂移 ≤2px |
| 8 幀最小差異 | 6.94% 主體像素 | 26.68% | ≥2.26% |
| 朝向 | 側身朝右 3/4 | 同左 | 全批與 wolf 同向 |

**視覺核對**：`design/wolf_gap_plan/wolf_vs_boar_gamescale.png` 與 `_source.png` 並排顯示，wolf @169px 與 boar @200px 同族（深藍灰輪廓、冷青／苔灰離散色階、舊金頸圈），wolf 只是體型更細小、平塗更多。**不是「太简陋」，是不同口徑**——所以三態不要為了湊 ≥45% 覆蓋率或 40 色去改畫風，會把狼畫成另一隻怪。

### 程式碼現狀

`scripts/enemy.gd` 中 wolf 仍走獨立分支：

- `_look_wolf()` 載入 `Art.WOLF_IDLE` / `Art.WOLF_WALK`，可選載入 `WOLF_ATTACK_PATH` / `WOLF_HURT_PATH` / `WOLF_DEATH_PATH`；`WOLF_SCALE=0.22`（768×0.22≈169px）、`WOLF_OFFSET_Y=-55.0`、`_collide_radius=0.32`。
- FPS：`WOLF_IDLE_FPS=5`、`WOLF_WALK_FPS=8`、`WOLF_ATTACK_FPS=12`、`WOLF_HURT_FPS=12`、`WOLF_DEATH_FPS=10` —— **與 `SHEET_FPS` 逐項完全一致**。
- 觸發點已接好：`_wolf_trigger_attack()`（近戰命中）、`take_damage()` 中 `has_hurt`（`amount ≥ 1.0` 才觸發）、`hp <= 0` 時 `_begin_wolf_death()`（停碰撞、離 `enemies` 組、`0.8+0.15s` 後 `queue_free`）。
- 其餘 8 kind 已走統一 `SHEET_INFO` + `_animate_sheet()`（`tools/forest_enemy_sheet_probe.gd` 188/188 PASS）。
- 舊探針 `tools/wolf_probe.gd`、`tools/wolf_actions_probe.gd`、`tools/wolf_showcase.gd` 已於 2026-12-23 改寫為 2D 等角接口（27 / 28 / 8 PASS），解析器錯誤已清除；測試期間移出 `enemies` 組以隔離主場景箭塔／守衛自動選敵。

---

## 二、交付範圍（三張表）

| 檔案 | 幀數 | fps | loop | 時長 | 既有程式碼是否需調參 |
|---|---|---|---|---|---|
| `assets/sprites/wolf_attack.png` | 8（6144×768） | 12 | 否 | 0.667s | `WOLF_ATTACK_TIME` 0.45 → 建議 8/12，否则截斷收勢 |
| `assets/sprites/wolf_hurt.png` | 8（6144×768） | 12 | 否 | 0.667s | `WOLF_HURT_TIME` 0.25 → 建議 8/12，否则只播約 3 幀 |
| `assets/sprites/wolf_death.png` | 8（6144×768） | 10 | 否 | 0.800s + 0.15s buffer | **無需調參**，與 `WOLF_DEATH_FPS`/`WOLF_DEATH_BUFFER` 完全一致 |

配套交付（與森林敵人包同構，便於複用驗收腳本）：
- `frames/wolf_{attack,hurt,death}_f0..f7.png`（24 張逐幀，與表切片逐像素一致）
- `manifest.json`（3 筆，欄位比照 `forest_enemies/manifest.json`：`file`、`fw`、`fh`、`frames`、`foot_baseline`、`coverage`、`colors_used`、`bbox_px`、`empty_frames`）
- `QA_wolf.json`、`SELF_REPORT_wolf.md`（含 seed、色階表、每部位處理、工具名、完整提示詞）
- `wolf_{attack,hurt,death}_contact.png`、`wolf_three_states_overview.png`、`game_scale_wolf_three_states.png`

---

## 三、wolf 專屬 L1 / L2 驗收門（不套 40 張表）

由 wolf_idle / wolf_walk 實測基線派生，上下限都卡，避免「湊門檻反而跑偏」：

| 指標 | 門檻 | 依據 |
|---|---|---|
| 尺寸 / alpha | 6144×768 RGBA，8 幀 × 768²，alpha `{0,255}` | 與 idle/walk 完全一致 |
| 鎖色板 | **18–26 色，且每色必須 ∈ 現有 26 色並集（零新色）** | idle/walk 並集 26 色 |
| 主體覆蓋率 | **9.0–14.0%** | idle/walk 10.52–10.99%，留扑伸／伏地餘量 |
| 相鄰色差均值 | **3.0–6.0** | idle/walk 3.45–4.47（40 表 4.0–8.0 下限會誤殺 wolf） |
| 劇變 >30 | ≤8% | idle/walk 4.74–5.49% |
| 同色相鄰 | ≥82% | idle/walk 88.47–92.15% |
| 孤立像素 | ≤2% | idle/walk 0.0% |
| 最大同色方塊 | ≤64 | wolf 平塗為主，idle 實測 ≥40（40 表 ≤24 不適用） |
| 腳底基線 | 8 幀 y=660，漂移 ≤2px；attack 扑躍幀以著地後爪維持 y=660 | 與 `_look_wolf` 的 `WOLF_OFFSET_Y=-55` 對齊 |
| 質心／寬高 | 質心漂移 ≤12px；主體寬差 ≤12%、高差 ≤12%（一次性動作放寬） | 三態為大幅姿態變化，非 idle 循環 |
| 多幀紀律 | 8 幀 = 8 個不同關鍵姿態；兩兩最小差異 ≥5% 主體像素；禁 2 姿態交替、禁複製貼上 | idle 最小 6.94% |
| 方向 | **側身朝右 3/4，與 `wolf_idle.png` F0 同向**；引擎用 `flip_h` 補左向，禁鏡像補向 | 40 表閘門已統一方向 |

**L2 技法**：沿用 `#WOLF-001` 的毛髮分束、分段四肢關節、選擇性深藍灰輪廓、左上 315° 冷主光 + 底部環境反光、眼睛與頸圈細節；**不要求重畫眼睛為 6 層**（若 26 色不足以同時容納 6 層，維持與 `wolf_idle.png` F0 完全一致的畫法，避免三態與兩態打架）。

---

## 四、26 色鎖色板（逐字，從 wolf_idle ∪ wolf_walk 實測）

按角色分組，三態**只能用這 26 色**，不得新增、不得微調：

```text
輪廓 / 最暗（8）：#040215 #08041B #0D0B1C #0C1123 #0A1A29 #0D1F2D #132330 #1A2B37
深藍灰主毛（6）：#24363D #283A40 #314349 #3D5154 #475C61 #506D6F
冷青 / 苔灰中調（6）：#55787B #588080 #5F8686 #6B9291 #7EA9A7 #A7D6D2
冰藍眼焦點（1）：#369CB7
舊金頸圈（5）：#4D3415 #9F6831 #B27732 #E7B650 #FBDC6C
```

色頻最高的主色依序為 `#24363D`、`#0D1F2D`、`#08041B`、`#475C61`、`#588080`；`#369CB7` 在兩態合計僅 25px，只用於眼睛焦點，**不要拿它大面積鋪毛**。

---

## 五、生成路線（已完成可行性核實）

**不重走 Pixellab**：`#WOLF-001` 的 44 次額度已用盡（`credits=$0.00`），且舊路線 112×72→5× 放大有精度瓶頸。

**推薦路線： reuse 已驗證的程序化畫師（`build/forest_enemies/`）**，與 40 張表同工具鏈，已由 `forest-enemies-sample-gate.md` 判定為等價合規路線：

- `paintlib.py`（SDF／高度場分階＋選擇性輪廓＋二值 alpha）
- `furstyle.py`（模組名即 "Wolf-style fur rendering"：flat stepped bands + flow-aligned strands + crisp rim light）
- `_wolf_pal.py`（已存在的 wolf 26 色提取腳本，可直接拿鎖色板）
- 三態各自固定 seed，交付時把 seed 寫進 `SELF_REPORT_wolf.md`，保證可重現。
- 先出 `wolf_attack` F0 單幀樣片核對色板／眼神／頸圈／朝向，再放量 24 幀（與上次 `boar_idle` 閘門同紀律）。

---

## 六、可直接發去生成的提示詞

> 依專案七段式拼：**① 通用正向護欄 → ② 通用反向詞 → ③ 分類禁止 → ④ wolf 公共前綴 → ⑤ 動作狀態段 → ⑥ 交付尾巴**。
> 與 `prompts-forest-enemies.md` 的差異已全部改為 wolf 專屬口徑（26 色／覆蓋 9–14%／同向／基線 660／無 45% 要求）。

### ① 通用正向護欄

```text
【輸出硬約束 — 全部滿足，缺一即退】
1. 背景：必須是真正透明底 RGBA（alpha=0），不可把棋盤格畫進圖。
2. 有限色板：成品只能用指定 26 色，色數 18–26，色值逐字一致；同色平塗區完全一致（同色相鄰率 ≥82%），禁像素級噪聲抖動。
3. 原生 1:1 像素格交付（1px=1px），禁止小圖放大、重采樣、抗鋸齒後冒充高精度。
4. 畫法：高精度手繪像素畫，非 3D 渲染。離散色階塊按形體走向鋪色；毛髮分束、順毛流 3–8px 筆觸簇；四肢分肩／上臂／肘／前臂／腕／爪分段關節；選擇性深藍灰輪廓，受光側細、背光側粗，禁純黑粗邊；左上 315° 冷主光 + 底部環境反光。
5. 多幀紀律：8 幀 = 8 個不同關鍵姿態（禁 2 姿態交替、禁複製貼上）；同一 768×768 畫布、同一腳底基線 y=660（漂移 ≤2px）；幀間無上下彈跳、無大小閃動、無色板漂移；8 幀兩兩最小差異 ≥5% 主體像素。
6. 貼地陰影最多 1–2px，禁烘焙大橢圓陰影；畫面裡除主體外不得有任何非素材元素、水印、角標或文字。
7. 視角：側身朝畫面右、3/4 等角，與已入庫 wolf_idle.png F0 完全一致；引擎自行 flip_h 補左向，禁鏡像補向。

[OUTPUT HARD CONSTRAINTS]
1. True transparent RGBA (alpha=0); never bake a checkerboard into the image.
2. Strict 26-colour locked palette, 18-26 colours per frame; flat fills exactly uniform (same-colour adjacency >=82%); no pixel noise or dithering.
3. Native 1:1 pixel grid; no upscaling, resampling or anti-aliasing.
4. Hand-drawn pixel art, NOT a 3D render: discrete colour bands following anatomy, directional 3-8px fur tufts, segmented quadruped joints, selective dark blue-grey outline (no thick pure black), cold key light from upper-left 315 degrees with bottom ambient bounce.
5. Eight distinct key poses (no 2-pose alternation, no duplicate frames); fixed 768x768 canvas, foot baseline y=660 (drift <=2px), no vertical bounce, size flicker or palette shift; minimum pairwise frame difference >=5% of subject pixels.
6. Contact shadow at most 1-2px; no large baked ellipse, watermark, badge or text.
7. Side profile facing right, 3/4 isometric, matching the ingested wolf_idle.png frame 0; engine flips horizontally for left, no mirrored directions.
```

### ② 通用反向詞

```text
禁止：3D 渲染、平滑打光、smooth shading、球體高光、空氣筆、柔焦、抗鋸齒、抖動噪點、高頻噪聲、隨機散點、照片質感、寫實材質、向量圖、賽璐璐動漫風、體素方塊拼貼、等粗圓筒四肢、白方塊眼睛、純黑粗描邊、每個零件獨立描邊、模糊、光暈、過曝、文字、水印、Logo、混合像素尺寸、灰白棋盤格畫進圖（假透明）、小圖放大的糊感、整塊烘焙陰影、多幀複製粘貼、2 姿態交替充當 8 幀、幀間上下彈跳或大小閃動、角標水印、鏡像翻轉補方向、換色／新增色值、把狼畫成更大體型的野豬或狗。

NEGATIVE: 3d render, smooth shading, airbrush, soft gradient, spherical highlight, depth of field, blurry, antialiasing, dithering noise, film grain, high-frequency noise, random speckles, photorealistic, vector art, cel-shaded anime, voxel blocky body, cylinder limbs, single white square eye, thick pure black outline, uniform outline, glow, bloom, overexposed, text, watermark, logo, mixed pixel scale, fake checkerboard transparency, upscaled low-res blur, baked large ellipse shadow, duplicated frames, two alternating poses as eight frames, vertical bounce or size flicker, corner badge, mirror-flipped directions, new or shifted colours, redesigning the wolf into a boar or dog.
```

### ③ 分類附加禁止

```text
【狼專屬】禁把 existing wolf_idle/walk 的 26 色換成 40 張敵人表的 40–72 色；禁把主體覆蓋率拉到 ≥45%（狼是細長小体型，正常 9–14%）；禁改頸圈舊金或冰藍眼位置；禁把撲咬畫成站立抬前腿。
Extra negatives: do not upgrade the wolf to the 40-72 colour enemy palette; do not inflate subject coverage to >=45% (wolf is a slim small quadruped, 9-14%); do not relocate the old-gold collar or ice-blue eye highlight; do not draw the lunge as a standing bipedal pose.
```

### ④ wolf 公共前綴（每條都貼）

```text
高精度手繪像素畫，非 3D 渲染；單向側身朝右 3/4、與 wolf_idle.png F0 同設計同朝向；深藍灰毛、冷青／苔灰陰影、舊金頸圈、冰藍眼焦點；左上 315° 冷主光 + 底部環境反光；毛髮分束 3–8px 順毛流筆觸簇，四肢分段關節，選擇性深藍灰輪廓 1–2px；主體覆蓋率 9–14%、相鄰色差 3.0–6.0、劇變 >30 ≤8%、同色相鄰 ≥82%、孤立 ≤2%、最大同色方塊 ≤64；透明 RGBA 底、1:1 原生像素格、8 幀 × 768² 橫排 6144×768、腳底基線 8 幀全 y=660。
色票（26 色鎖定，逐字）：#040215 #08041B #0D0B1C #0C1123 #0A1A29 #0D1F2D #132330 #1A2B37 #24363D #283A40 #314349 #3D5154 #475C61 #506D6F #55787B #588080 #5F8686 #6B9291 #7EA9A7 #A7D6D2 #369CB7 #4D3415 #9F6831 #B27732 #E7B650 #FBDC6C。
眼睛與頸圈維持 wolf_idle.png F0 的既有畫法，不另起新畫法。
```

### ⑤ 三態動作段（每條單獨生成）

**attack（8 幀，12fps，非 loop）**

```text
主體：森林狼（wolf），四足低伏、側身朝右、深藍灰毛＋舊金頸圈＋冰藍眼。
動作：F0 壓低蓄勢、耳後貼；F1–F2 後肢蹬地、重心前移、背脊伸展；F3–F5 向前撲咬、下顎張開露齒、前爪離地、後腿充分伸展、尾巴平伸平衡；F6 咬合收口、前爪落地；F7 回四足低伏預備姿。撲躍幀以著地後爪維持 y=660 基線，不可整隻上移；無人形站立、無旋轉畫面、無瞬間消失。
wolf attack, 8 distinct key poses, lunging forward with open jaws on all four legs, front paws lifting off ground while grounded hind paw holds the foot baseline.
```

**hurt（8 幀，12fps，非 loop）**

```text
主體：森林狼（wolf），四足低伏、側身朝右、深藍灰毛＋舊金頸圈＋冰藍眼。
動作：F0 仍為低伏站姿；F1 受擊瞬間頭頸向後縮、耳貼頭、眼瞼收窄；F2–F3 前肢屈膝、背部弓起、頸圈毛簇短暫炸開；F4–F6 逐步卸力回正、四肢依次踏穩；F7 回到與 wolf_idle F0 相同的低伏站姿。全程不向後跳移、不整圖平移，腳底基線 y=660 不變；不更改頸圈與眼睛配色。
wolf hurt, 8 distinct key poses, flinch and recoil in place, head pulled back, ears flattened, back arched, recovering to the original crouched stance, no horizontal knockback in the sprite.
```

**death（8 幀，10fps，非 loop）**

```text
主體：森林狼（wolf），四足低伏、側身朝右、深藍灰毛＋舊金頸圈＋冰藍眼。
動作：F0 站立受創；F1–F2 四肢失力、膝關節下沉、頭頸下垂；F3–F4 側身倒地、四肢向旁滑出、尾巴垂地；F5–F6 頭貼地、下顎微鬆、眼閉合；F7 完全伏地不動。倒地後身體最低點貼 y=660，不可沉入地面以下；最後 2 幀穩定不抖（唯一允許末段收勢接近的例外），禁瞬間消失、禁整圖旋轉倒下、禁爆炸。
wolf death, 8 key poses, collapsing onto its side with legs sliding out, head dropping to the ground, eyes closing, settling motionless flat on the ground by the final frames; last two frames may hold near-identical settled pose.
```

### ⑥ 交付尾巴

```text
交付：每態 8 張 768×768 逐幀 PNG + 1 張 6144×768 橫排表（wolf_attack.png / wolf_hurt.png / wolf_death.png），另附 contact、4× 頭部放大、與 wolf_idle.png F0 的並排對照、manifest.json（3 筆）、QA_wolf.json、SELF_REPORT_wolf.md（含 seed、26 色色階表、每部位處理、工具名與完整提示詞）。逐幀 PNG 必須與表切片逐像素一致。
```

---

## 七、接入兩案（素材交付後選一）

| 案 | 做法 | 優點 | 代價 |
|---|---|---|---|
| **A0（推薦先落地）** | 只把三張表放入 `assets/sprites/`，保留 `_look_wolf()` 專用分支；同步把 `WOLF_ATTACK_TIME`/`WOLF_HURT_TIME` 調為 `8.0/12.0` | 零狀態機風險，改動 2 個常數；其餘 8 kind 不受影響 |  wolf 與其他敵人仍是兩套動畫分支 |
| **A1（可選清理）** | 在 `SHEET_INFO` 增加 `WOLF: {"name":"wolf","fw":768,"base":660,"world":168.96,"states":[...5態]}`；`setup()` 令 wolf 走 `_setup_sheet()`，並收回 `_look_wolf()`／`_animate_wolf()` 專用分支（保留缺表回退語義） | 9 kind 一套狀態機與探針；FPS 已完全一致；`world=0.22×768=168.96` 保持原顯示尺寸，`offset=-(660-384)×0.22=-60.72`（比現有 `-55` 更準確對齊基線） | 需重跑全部敵人／戰鬥回歸 |

**兩案共同的硬性前提**：不觸碰 `_stats()` 任何戰鬥數值、`_collide_radius=0.32`、傷害公式與冷卻；缺表時行為不變（不崩、不進表模式）。

---

## 八、驗收與配套清單

1. **獨立復測**（自寫腳本，不引用生成方 QA）：3 表 / 24 幀按第三節 wolf 專屬門逐幀重算；24 張逐幀 PNG 與表切片逐像素一致；manifest 3 筆逐欄精確；色值 ⊆ 26 色並集（零新色）；基線漂移 ≤2px；幀間最小差異 ≥5%。
2. **目視**：`wolf_attack/hurt/death` 與 `wolf_idle F0` 並排 + 169px 遊戲尺度對照，確認同一隻狼（剪影、頸圈、眼、毛流、朝向），無蜂巢／低模切面／變色。
3. **入庫**：3 PNG 覆寫 `assets/sprites/`，sha1 3/3 一致，Godot 無頭重導入生成 `.import`，0 編譯錯誤。
4. **引擎驗證（已完成）**：修復 `tools/wolf_probe.gd`、`tools/wolf_actions_probe.gd`、`tools/wolf_showcase.gd` 的 `Vector3→Vector2` 遺留解析錯誤，檢查 idle/walk/attack/hurt/death 五態切換、8 幀 hframes、基線偏移、死亡後 `queue_free`；回歸 `forest_enemy_sheet_probe` 188/188、`acceptance_probe` 30 PASS/2 SKIP、`p3_full_probe` 11/11。
5. **記錄**：更新 `design/art-asset-register.md` 的 wolf 條目、新增 `design/wolf-three-states-acceptance.md`、追加當日工作日志。

---

## 九、風險與邊界

- **最大風險：三態與兩態不像同一隻狼**。緩解：26 色鎖色板 + F0 樣片先過閘 + 與 `wolf_idle.png` F0 並排核對，放量中途不換畫師/畫法。
- **attack/hurt 時長截斷**：A0 下若不同步調 `WOLF_ATTACK_TIME`/`WOLF_HURT_TIME` 為 0.667s，8 幀只能播到 5 幀／3 幀；這是接入調參，不屬素材缺陷，但驗收時必須核對。
- **death 基線**：側倒後身體最低點貼 y=660，不得沉到地面下；末 2 幀接近靜止是唯一允許的收勢例外。
- **舊文件口徑衝突**：`spec-card-wolf-actions.md` 的 Pixellab 112×72、52 色、hurt 4 幀與本案衝突，**以本案為準**；`design/prompts-forest-enemies.md` §④ 仍殘留「面朝鏡頭下方」舊方向句，與已入庫 40 表同向朝右的閘門結論衝突，建議後續順手統一（本案不改該文件）。
- 實機手感、技能線、戰鬥數值均不在本案範圍。
