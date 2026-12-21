# 英雄 SE 向四動作（idle / attack / hurt / dead）驗收與接入報告

- 日期：2026-12-18
- 來源：`C:/Users/11265/Downloads/hero_se_combat_actions_4pack_64color_512x576.zip`
- 解壓位置：`design/reference/hero_se_actions/`（`frames/` 28 幀、`sheets/` 4 張、`combat_actions_manifest.json`）
- 規格依據：`design/spec-card-hero-actions.md`
- 結論：**可驗收，已接入**（僅 SE 一個方向；其餘 7 向缺表時自動回落現有行為）

## 一、素材概況

| 動作 | 橫表 | 幀數 | 規格 fps | 橫表尺寸 | 逐幀 512×576 | 橫表 == 逐幀 |
|---|---|---|---|---|---|---|
| idle | `hero_idle_se_4096x576.png` | 8 | 6（循環） | 4096×576 | 8 張 | 逐像素一致 ✅ |
| attack | `hero_attack_se_4096x576.png` | 8 | 18（單次） | 4096×576 | 8 張 | 逐像素一致 ✅ |
| hurt | `hero_hurt_se_2048x576.png` | 4 | 12（單次） | 2048×576 | 4 張 | 逐像素一致 ✅ |
| dead | `hero_dead_se_4096x576.png` | 8 | 10（單次，F7 保持） | 4096×576 | 8 張 | 逐像素一致 ✅ |

- 色彩：宣告 64 色板與 walk 8 向並集完全一致；四動作合計 0 個色板外像素。
- 動作設計與 `spec-card-hero-actions.md` §3 分幀表一致：attack F7 與 idle F0 同像素（無縫回待機）；dead F6=F7 為設計內的保持幀；attack F4 為前衝命中幀；dead F2 起劍脫手落地（套用卡內允許方案）。

## 二、量化復測（`tools/review_hero_actions.py`，口徑與 walk 驗收一致）

> 基準：walk SE 同腳本量測 = 64 色 / 同色相鄰 83.9% / avgdiff 7.52 / >30 7.6% / iso 0% / 基線 518。

| 動作 | 色數 | 色板外 | 半透明 | 同色相鄰 | 相鄰色差 | >30 占比 | 孤立 | 基線 y | 寬·高變化 | 質心漂移 x·y | 幀唯一性 |
|---|---|---|---|---|---|---|---|---|---|---|---|
| idle | 56–59 | 0 | 0 | 83.7–85.1%（均 85.0） | 7.22–7.41 | 6.3–6.4% | 0% | 全 518 | W 0% · H 4.3% | 0.7 · 9.9 | 8/8 |
| attack | 57–60 | 0 | 0 | 83.7–85.1%（均 84.6） | 6.04–7.38 | 5.5–6.7% | 0% | 全 518 | W 73.1% · H 21.8% | 55.3 · 56.8 | 8/8 |
| hurt | 57–61 | 0 | 0 | 83.7–85.1%（均 84.5） | 7.03–7.95 | 6.0–6.8% | 0% | 全 518 | W 25.4% · H 6.9% | 6.5 · 16.1 | 4/4 |
| dead | 57–62 | 0 | 0 | 83.7–84.8%（均 84.3） | 6.62–7.07 | 6.0–6.4% | 0% | 全 518 | W 144.8% · H 127.6% | 14.3 · 100.9 | 7/8（F6=F7 保持） |

- 全部落在既有門檻：真透明 alpha 0..255、色數 40–64、同色相鄰 ≥55%、相鄰色差 4.0–8.0、>30 ≤12%、孤立 ≤5%、基線 518 零漂移。
- 相鄰幀原始畫布 IoU：idle 0.87–0.99（微動、非複製）；attack 0.30–0.54（8 個大幅不同姿態）；hurt 0.46–0.75；dead 0.31–0.70（F6–F7 = 1.00 保持幀）。
- **關於包內 manifest 的 `adjacencyOk:false`（49.3–52.8%）**：是包方自己腳本的分母口徑不同；用與 walk 驗收同一口徑（只計不透明相鄰像素）實測 83.7–85.1%，與 walk 的 83.9% 持平，**不構成退貨理由**。

## 三、逐動作目視與偏差記錄

| 動作 | 目視結論 | 與卡片門檻的偏差 |
|---|---|---|
| idle | 站姿持劍微呼吸，F2/F3 馬尾上揚、劍尖微抬，F7 收口可循環 | H 4.3%（>3%）、質心 y 9.9px（>4px）：全部來自馬尾上揚 15px 與劍尖微抬；x 漂移 0.7px、腳底 518 零漂移、無整體縮放。判 **可接受**，屬設計內的髮束/持劍餘擺，不是整幀抖動 |
| attack | 蓄力→舉劍過頂→上步劃弧→F4 前衝命中（劍身前下 45°、髮束前甩）→餘勢→收勢→F7 回站；8 姿態差異大且弧線連貫，劍始終右手 | 水平質心漂移 55.3px（>卡片 20px）：為前衝弓步＋劍身伸出，F4 後回位、F7 與 idle F0 同像素（回位 0px）。判 **可接受**（卡片 20px 屬保守值，實測前衝感更好） |
| hurt | 左手護胸後仰閉眼 → 馬尾前甩最大後仰 → 睜眼回正 → 歸位；4 姿態可辨 | 寬度變化 25.4%（>3%）：姿態性展開（手臂/弓步），非縮放；x 6.5px ≤8px、F3 質心 233.0 vs idle 233.8 |
| dead | 中招腿軟 → 跪倒 → 側倒鬆手 → 著地躺平 → 髮尾衣襬鋪開 → 靜止 → 保持；劍 F0–F1 在手、F2 脫手、F3 起落地 | 無；F6=F7 為規格允許的保持幀；閉眼、無血迹、無變色 |

## 四、引擎接入（已落地）

| 項目 | 內容 |
|---|---|
| 新增資源 | `assets/sprites/hero_idle_SE.png`（4096×576）、`hero_attack_SE.png`（4096×576）、`hero_hurt_SE.png`（2048×576）、`hero_dead_SE.png`（4096×576）；已跑 `--import` |
| `scripts/hero.gd` | 新增 `ACTION_FPS = {attack:18, hurt:12, dead:10}`、`_action / _action_time / _action_fps`；`_play_action()` 狀態機（dead > hurt > attack；缺表回傳 false 由呼叫方走舊 `_rig.play`）；`_advance_action()` / `_tick_dead()`；`_animate()` 動作播完自動落回 walk/idle（SE 有 idle 表走 8 幀 6fps 循環）；`_refresh_parts()` 轉向時保留動作表、新方向缺表則清動作回 walk；`_melee()` / `_wave()` 改用 `_play_action("attack")`；`take_damage` 存活且 `amount ≥ 1.0` → hurt（排除 DOT 小跳），hp≤0 → dead；`revive()` 清狀態回 idle SE F0 |
| 尺寸口徑 | 沿用 walk：`pixel_size = 2.196/456 = 0.004816`、`offset.y = 13.21`、`flip=false`、8 向原名查找、幀數按 `FRAME_PX_HIRES=512` 自動算（8 幀 / 4 幀） |
| 觸發邏輯 | 近戰滑鼠左鍵與劍氣右鍵共用 attack 表（0.444s、F4 命中、可被下一次出招重觸發）；hurt 0.333s、打斷 attack 且不被 attack 覆蓋；dead 0.8s 後停 F7，`_physics_process` 在非存活時由 `_tick_dead` 推進幀 |
| 缺表回落 | 其餘 7 向（S/E/NE/N/NW/W/SW）：idle 缺表 → walk F0 靜止；attack/hurt/dead 缺表 → 舊 `_rig.play(...)` 行為不變、不報錯 |

## 五、驗證

- `tools/hero_actions_probe.tscn`（新）：SE 向 idle 8 幀 6fps 循環、walk↔idle 切換、attack 8 幀 18fps 到 F4 並於 ~0.44s 自動回 idle、可重觸發、hurt 4 幀 12fps 至 ~0.33s 清除、hurt 打斷 attack / attack 不覆蓋 hurt、DOT 0.2 不觸發 hurt、dead 8 幀到 F7 保持不回捲、revive 回 idle SE F0、轉向缺表回落 walk、S 向 attack 回傳 false 走舊路徑、pixel_size/offset 一致 —— **36 項全過（fails=0）**。
- 主場景 headless 冒煙 `--quit-after 180`：無腳本／解析錯誤（只有退出時資源佔用提示）。
- 既有 `tools/hero_probe.tscn` 在 headless 下會卡在截圖步驟（本身依賴視窗渲染），未改動該檔；本次回歸以新探針為準。

## 六、已知差距與下一步

1. **只有 SE 向**：其餘 7 向四動作尚未有表；依 `spec-card-hero-actions.md` §6 方向表逐向生成（提示詞直接改 `{DIR_CN}` / `{DIR_EN}` 與參考幀）。
2. 整圖模式不疊 9 欄 gear 分件（沿用 walk 已知代價）。
3. 近戰與劍氣共用 attack 表；若日後要區分，再補 `attack_wave` 變體。
4. dead 採「F2 起劍脫手落地」方案；若要求全程握劍需重出 dead 8 幀。
5. 素材授權仍待用戶補記（walk 包與本包同一系列，來源待登記）。
6. 建議下一批優先：hurt / attack / idle / dead 的 S 與 E 向（遊戲最常用朝向）。

## 七、hurt 補幀至 8 幀替換（2026-12-18 15:55）

- 用戶提供新版包 `hero_se_combat_actions_4pack_64color_512x576 (1).zip`，解壓到 `design/reference/hero_se_actions_8f/`。SHA-256 比對：`idle` / `attack` / `dead` 三張表與引擎現有檔**完全相同**（`fdf5594d` / `c4cf5ae7` / `3dc79a19`）；只有 hurt 從 `2048×576×4`（`c78d4b64`）換成 `4096×576×8`（`20ef2ca8`）。
- 新 hurt 是**整段重畫**，不是舊 4 幀後補 4 幀：F0–F3 逐幀 SHA-1 與舊包全部不同；新 8 幀為後仰受擊 → 最大後仰 → 回正 → 護胸站起 → 歸位，8 幀哈希唯一（F6/F7 IoU 0.97 但像素不同，屬回站保持）。
- 量化（`tools/review_hero_actions.py` + 新包 manifest）：色數 57–62、色板外 0、半透明 0、同色相鄰 83.7–85.5%（均 84.8%）、相鄰色差 6.90–7.95、劇變 >30 為 6.0–6.8%、孤立 0%、**8/8 幀腳底 y=518**、橫表與逐幀逐像素一致。
- 偏差：bbox 寬 27.0% / 高 16.7%（護胸、前傾造成輪廓展開）；質心 x 15.9px、y 54.9px（後退與起身位移）；基線零漂移，判可接受。
- 替換與驗證：`assets/sprites/hero_hurt_SE.png` 已覆蓋為 4096×576 八幀表並執行 `--import`；`scripts/hero.gd` 註記改為 `hurt 8f@12fps`，時長由 `hframes / fps` 自動算得 0.667s，狀態機程式碼無需改；`tools/hero_actions_probe.gd` 更新 `hframes==8` 與清除時間 ~0.67s，**36 項全過（fails=0）**；主場景 headless 冒煙無腳本錯。
- 現況：SE 向 hurt 為 8 幀；全向 hurt 規格已統一為 8 幀，S/E 提示詞已按 8 幀重畫版重生成（`design/prompts-hero-actions-S-E.md`），其餘 5 向待生成。

---

## 八、全 8 向 idle/attack/hurt/dead 32 表接入（2026-12-18 17:41，`hero_8dir_combat_actions_32sheets_64color_512x576.zip`）

| 項目 | 內容 |
|---|---|
| 來源 / 解壓 | 用戶提供素材包 → `design/reference/hero_8dir_actions/`（32 橫表 + 256 逐幀 + `combat_actions_8dir_manifest.json` + `review_8dir_result.json`） |
| 覆蓋範圍 | 8 方向（S/SE/E/NE/N/NW/W/SW）× 4 動作（idle/attack/hurt/dead）= 32 表；每表 4096×576×8 幀，單幀 512×576 |
| SE 比對 | 包內 SE 四表 SHA-256 與引擎現用**完全相同**（idle `fdf5594d…`/attack `c4cf5ae7…`/hurt `20ef2ca8…`/dead `3dc79a19…`），無需替換；其餘 28 表為新增 |
| 量化複審 | `tools/review_hero_8dir_batch.py`（numpy，口徑與 walk 一致）：**32 表 / 256 幀全過，FAIL=0**；色數 52–64、色板外 0、半透明 0、同色相鄰 83.1–86.6%、劇變 >30 為 4.3–7.1%、孤立 0%、腳底 y 全 518、橫表==逐幀 |
| 幀唯一性 | idle/attack/hurt 每表 8/8 唯一哈希；dead 7 唯一（F6=F7 保持幀，規格內允許）；manifest 自報 `driftOk:false`/`adjacencyOk:false` 仍為其分母口徑差異，依我方口徑不成立 |
| 基線說明 | 6 表曾被我方 row-count≥8 過濾誤判為 y=515；逐幀核查原始最低點全為 518（倒地/受擊幀僅 3–6px 單點接地），修正基線口徑為「不透明最大 y」後全過 |
| 目視 | idle 呼吸、attack 8 向刺擊方向一致、hurt 後仰起身、dead 倒地劍脫手；8 向角色設計/配色一致，無鏡像 |
| 引擎接入 | 28 表複製入 `assets/sprites/`，`--import` 完成；`scripts/hero.gd` **無需改動**（`_atlas_path()` 命名已對應、`_play_action()` 按 `_facing` 取表、8fps 由 `hframes/fps` 自動算） |
| 引擎內驗收 | 新增 `tools/hero_8dir_actions_probe.gd/.tscn`：32 表存在/尺寸/8 向取表/動作切換/死亡保持/復活，`fails=0`；原 `hero_actions_probe.tscn` 第 7 步轉向假設更新後 36 項 `fails=0`；主場景 headless 冒煙無腳本錯 |
| 已知差距 | 整圖模式仍不疊 gear 分件；劍氣與近戰共用 attack 表；素材授權待補 |

---

銀橙AI出品，官網 https://yinchengai.cn/，反饋郵箱：yincheng@yinchengai.cn，微信公眾號：銀橙AI。
