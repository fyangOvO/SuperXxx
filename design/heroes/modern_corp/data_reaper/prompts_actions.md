# H2 資料獵手｜動作／方向提示詞包（可直接產出專案可用素材）

- 建立：2026-12-25　·　對應 `modern_corp` / `h2_corp_data_reaper`（第三主題 1.2 現代·公司）
- 造型錨點：`prompt.md`（立繪提示詞）；方向候選：`candidates_rdflow/H2_directions_overview.png`
- 一次產出：**48 條完整英文提示詞**（8 向 × 6 動作，每條 183–200 詞）→ `prompts_rdflow/<action>_<DIR>.txt`，總表 `prompts_rdflow/all_prompts.md`
- 128×128 原生版（PixelLab / retrodiffusion）→ `prompts_pixellab.md`

---

## 一、工具路由（先選對工具，才會「能在項目中使用」）

| 工具 | 解析度 | 適合 | 轉入專案方式 |
|---|---|---|---|
| **本機 RD Flow 64**（`D:/ui工具/Retro-Diffusionrd-flow-64/run.bat`） | 64×64 原生真透明 | 快速試方向／單幀動作姿勢 | 2× NEAREST 放大到 128×128 → 依 `tools/build_pixellab_hero_a0.py` 組 48 表 |
| **PixelLab `create_character(mode=v3, size=128, n_directions=8)`** | 128×128 原生 8 向、RGBA、≤72 色 | **正式入庫首選**（與 H0 口徑一致） | 8 向 rotations + `animate_character(pixminimax)` walk → 48 表 |
| **retrodiffusion `rd_lite__isometric` 128×128 remove_bg** | 128×128 原生 | 需充值 ≥$5 的備援渠道 | 同上 |

> RD Flow 64 提示詞規格（見其 `PROMPTING.md`）：**不要寫** `pixel art` / `sprite` / `64x64` / `image` / `picture`，沒有負面提示詞，只描述想看到的東西；本包已依此寫成完整句，直接整段貼入即可。

---

## 二、指令範例（本機 RD Flow 64）

```bat
run.bat "<貼入 prompts_rdflow/walk_SE.txt 全文>" --n 4 --palette "#17212B,#24333F,#34434B,#52624E,#4D8280,#A5D7D8,#9CE8EC,#B79A60,#A9654E,#8FA3A8,#D8E2E4" --scale 8
```

常用 Parameters：`--n 4` 每次 4 張；`--seed 1000` 固定隨機源便於重跑；`--scale 8` 另存 512×512 預覽（不影響 64×64 原圖）。本機純 CPU 約 5 分鐘／4 張（實測）。

---

## 三、造型鎖（所有提示詞共用，勿改）

> A lone corporate data hunter stands in the centre of the frame, a slim figure in a white and pale grey corporate exosuit. Short dark bob hair, a narrow glowing cyan collar terminal, and a thin cold-cyan visor over the eyes. The tailored jacket has dark navy seams and a slate-blue chest harness, with one angular silver cybernetic right forearm. Dark navy trousers and short boots. A small dark grey diamond drone hovers above the left shoulder with one ice-blue sensor dot.

**剛性一致規則**：右手持短平資料刃（刃口離散冰青色帶）、左肩伴飛鑽石型無人機；8 向以真實轉向描述畫面位置，**禁鏡像補向**；左上 315° 冷主光、深藍灰選擇性輪廓、1–2px 貼地陰影、眼睛 6 層可辨、禁柔光／平滑漸層。

---

## 四、8 向角度句（接在造型鎖＋動作句之後）

| 方向 | 畫面位置（刃／無人機） | 角度句（節錄，全文見 `prompts_rdflow/*.txt`） |
|---|---|---|
| **S** | 左／右 | straight front full-body angle, facing directly toward the viewer |
| **SE** | 左下前景／右上背景 | three-quarter full-body angle facing down-right on the screen |
| **E** | 身前／身後 | direct right-side profile full-body angle, facing the viewer's right |
| **NE** | 右下前景／左上背景 | three-quarter full-body angle facing up-right on the screen |
| **N** | 右／左 | straight back full-body angle, facing directly away from the viewer |
| **NW** | 右上背景／左下前景 | three-quarter full-body angle facing up-left on the screen |
| **W** | 身後／身前 | direct left-side profile full-body angle, facing the viewer's left |
| **SW** | 左上背景／右下前景 | three-quarter full-body angle facing down-left on the screen |

---

## 五、6 動作句（接在造型鎖之後）

| 動作 | 用途／項目代號 | 動作描述要點 |
|---|---|---|
| `idle` | 待機／站立 | 中立站姿、單腳略前、刃低垂身側 |
| `walk` | 移動／8 向行走 | 左腿邁前、右臂微擺、刃低垂 |
| `attack` | 近戰斬擊 | 前衝、資料刃斜向下橫斬 |
| `attack_wave` | 遠程劍氣／資料波 | 舉起義臂、刃前放出水平冰青資料光帶 |
| `hurt` | 受擊 | 向後仰、左臂防禦、刃下垂 |
| `dead` | 死亡／倒地 | 仰躺地面、刃置右側、無人機低傾 |

---

## 六、可直接複製的三條範例全文

**`walk_SE.txt`**
```text
A lone corporate data hunter stands in the centre of the frame, a slim figure in a white and pale grey corporate exosuit. Short dark bob hair, a narrow glowing cyan collar terminal, and a thin cold-cyan visor over the eyes. The tailored jacket has dark navy seams and a slate-blue chest harness, with one angular silver cybernetic right forearm. Dark navy trousers and short boots. A small dark grey diamond drone hovers above the left shoulder with one ice-blue sensor dot. The figure strides forward with the left leg stepping ahead and the right arm swinging slightly, the flat data-slice blade with a pale cyan edge held low in the right hand. The view is a three-quarter full-body angle facing down-right on the screen. The flat data blade is held low in the viewer's lower-left foreground, and the hovering drone sits in the upper-right background. Centred in the frame with a clear margin on every side and nothing cut off. The background is transparent. A dark blue-grey outline, flat two-tone shading, cool upper-left light, and a limited palette of white, pale grey, slate blue, deep navy and cold cyan.
```

**`attack_S.txt`**
```text
A lone corporate data hunter stands in the centre of the frame, a slim figure in a white and pale grey corporate exosuit. Short dark bob hair, a narrow glowing cyan collar terminal, and a thin cold-cyan visor over the eyes. The tailored jacket has dark navy seams and a slate-blue chest harness, with one angular silver cybernetic right forearm. Dark navy trousers and short boots. A small dark grey diamond drone hovers above the left shoulder with one ice-blue sensor dot. The figure lunges forward and swings the short flat data-slice blade down and across the front of the body, its pale cyan edge cutting a crisp diagonal line through the air. The view is a straight front full-body angle, the figure facing directly toward the viewer. The flat data blade is held low on the viewer's left, and the hovering drone sits on the viewer's right. Centred in the frame with a clear margin on every side and nothing cut off. The background is transparent. A dark blue-grey outline, flat two-tone shading, cool upper-left light, and a limited palette of white, pale grey, slate blue, deep navy and cold cyan.
```

**`attack_wave_SE.txt`**
```text
A lone corporate data hunter stands in the centre of the frame, a slim figure in a white and pale grey corporate exosuit. Short dark bob hair, a narrow glowing cyan collar terminal, and a thin cold-cyan visor over the eyes. The tailored jacket has dark navy seams and a slate-blue chest harness, with one angular silver cybernetic right forearm. Dark navy trousers and short boots. A small dark grey diamond drone hovers above the left shoulder with one ice-blue sensor dot. The figure raises the cybernetic right arm and releases a straight horizontal band of pale cyan data light from the blade toward the front, standing braced with feet apart. The view is a three-quarter full-body angle facing down-right on the screen. The flat data blade is held low in the viewer's lower-left foreground, and the hovering drone sits in the upper-right background. Centred in the frame with a clear margin on every side and nothing cut off. The background is transparent. A dark blue-grey outline, flat two-tone shading, cool upper-left light, and a limited palette of white, pale grey, slate blue, deep navy and cold cyan.
```

---

## 七、入庫規格與 QA（詳見 `design/theme-hero-asset-plan.md` §四）

- 檔名：`assets/sprites/hero_h2_corp_data_reaper_<action>_<DIR>.png`，6 動作 × 8 向 = 48 張；每張 4096×576（8 幀 @ 512×576，4× NEAREST，腳底基線 y=518）。
- 硬門檻：128px 原生格 ≤72 色、真透明無半透明抗鋸齒邊、8 向全原畫且剪影各異（禁鏡像）、武器持握與慣用手一致、眼睛 6 層可辨、陰影 1–2px、合成進 Godot 與地形像素密度一致。
- 候選先放 `design/heroes/modern_corp/data_reaper/`，**通過 QA 才進 `assets/sprites/`**；不改 `scripts/`，`hero_roster` 已由 `ThemeCatalog` 指向 `h2_corp_data_reaper`。
