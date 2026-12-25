# PixelLab 每日額度開發日誌（append-only）

## 2026-12-24 · 額度盤點與任務建立

- `get_balance()` 實測：`subscription=trial`，`credits=$0.00`，`generations_total=40`、`generations_used=44`、`generations_remaining=0`（試用額度已用盡且不補充）；`generations_today=20`（每日免費獎勵，UTC 00:00／北京 08:00 補 `+5`、上限 20）；`concurrent_jobs=0 of 1`。
- `search_help` 確認：兩個 generation 池不可合併支付單次呼叫；MCP 工具可用 `generations_today`；`create_character(mode=v3)` 91–128px = 3 次、16–90px = 2 次；`animate_character(pixminimax)` 1 次／方向。
- 建立 `design/pixellab-daily-plan.md`（額度預算、美術硬約束、A0–X4 輪替佇列、SOP），歸檔用戶參考圖 `design/reference/hero_concepts/08_shadow_monkey_king.jpg`。
- 建立每日 09:30（北京時間）定時任務（ID `0b8bccc8-3e10-4619-979d-5ef4188d2a79`），使用每日補充的 5 次額度開發英雄／反面小怪候選。

## 2026-12-24 · A0 赤瞳戰猴／暗影猴王（首日試跑）

- 額度：`generations_today` 20 → 16（共消耗 4 次：`create_character` v3 128px 8dir = 3；`animate_character` pixminimax south walk 8 幀 = 1）。
- PixelLab ID：`91079600-206e-472a-a4ce-df09cc9e82c2`（ShadowMonkeyKing_A0），動畫組 `af1bd400-51e1-4004-9378-357001618b96`。
- 產出：`design/reference/pixellab_daily/2026-12-24_shadow_monkey_king_a0/`（8 向 rotations、contact_8dir.png、walk 9 幀與 walk_strip.png、metadata.json）。
- 量化評審：每向 65 色（≤72）、真透明 59.1%–71.5%、8 向原畫姿態各異、長棍在手中、無棋盤／角標／大陰影；目視缺口：128px 下眼睛未達 6 層可辨（D-12 風險）、黑色尖刺鬃毛較參考圖簡化、僅 south 向 walk。判定「候選合格，待精修」，**未寫入 `assets/`**。
- 下次（09:30 定時任務）從 A1 守軍弓手接續；若累積額度 ≥15 可回頭用 `mode="pro" + concept_image_url` 重做 A0 的概念轉譯版。

## 2026-12-24 · 用戶確認入庫：A0 猴王接入 + 狼／野豬素材換新

- 用戶確認 A0「候選合格可以入庫」，並要求替換遊戲目前的人物與狼／豬素材。
- 額度：當日 `generations_today` 20 → 3（實測 `generations_used` 44 → 61，共計費 17 次）。
- A0 補齊行走方向：在既有 group `af1bd400-51e1-4004-9378-357001618b96` 追加 SE/E/NE/N/NW/W 共 6 向（pixminimax 9 幀，1 次／方向），SW 尚缺、暫以旋轉靜幀填充，待明日補。
- `tools/build_pixellab_hero_a0.py`：將 8 向 rotations＋7 向 walk 幀按 `(画布-128)/2` 裁切對齊，4× NEAREST 放大到 512×512、基線 y=518，輸出 48 張 `assets/sprites/hero_<walk|idle|attack|attack_wave|hurt|dead>_<S..SW>.png`（4096×576、8 幀）；attack/hurt/dead 由靜幀派生（前衝／受擊泛紅／90° 倒地壓暗）；idle 目前為 8 幀靜態，待生成 breathing-idle。舊英雄 48 張備份至 `assets/sprites/_backup_hero_v1/`。
- `scripts/hero.gd` 新增 `const PIXELLAB_HERO_SKIN := true`，停用舊武器／8 槽裝扮覆蓋層避免叠影；回退只需改 false 並還原備份。
- 狼／野豬換新（`design/reference/pixellab_daily/2026-12-24_monster_refresh/`）：`create_image_pixflux` 144×112 真透明底圖各 1 次，`animate_image` walk 8 幀／attack 4 幀／idle 4 幀各 1 次／隻；`tools/build_pixellab_monster_v2.py` 組為 768×768/幀 8 幀橫表，並修正 wolf 的 move → `wolf_walk.png` 檔名映射（原誤輸出 `wolf_move.png` 導致遊戲仍讀舊走圖）。`scripts/enemy.gd` `WOLF_SCALE` 0.22 → 0.20、`WOLF_OFFSET_Y` 保持 -55 以對齊新腳底基線。
- 評審預覽移至 `design/reference/pixellab_daily/2026-12-24_review/`（`_check_hero_a0.png`、`_check_wolf_v2.png`、`_check_boar_v2.png` 等），避免污染 Godot 匯入目錄。
- 遺留：A0 SW 向 walk、idle 呼吸、attack 專用動畫；狼／豬僅面右單向（引擎按既有單向表播放）；A0 眼睛 6 層與鬃毛細節仍待精修。
- 額度收尾：10:11 查 `generations_today=3`、`generations_used=61`；10:20 再查 `generations_used=64` 且 `generations_today` 已歸零（期間被其他程序／帳號會話消耗 3 次，非本輪 A0 生成），故 SW 向 walk 未生成，留待明日 08:00 補額後由定時任務接續。

## 2026-12-24 · A0 SW 向行走補位（本地派生，10:30）

- 用戶要求補上 SW 向行走；以其指定 key `pixl_0d202...7ba6` 直連 `https://api.pixellab.ai/mcp` 實測 `get_balance`：`credits=$0.00`、`generations_remaining=0`、`generations_used=64/40`、`subscription=trial`，且**無 `generations_today` 欄位**；`search_help` 確認 trial 每日 UTC 00:00（北京 08:00）補 +5、上限 20，目前每日獎勵池已為 0，故無法呼叫 Pixellab 生成原生 SW 幀。
- 臨時補位：`tools/derive_a0_sw_walk.py` 以 SE 向靜幀→SE 行走幀的 8×8 區塊整數位移場，施加到 SW 原畫（不鏡像、不改色板、保持 128×128 1:1 像素格），產出 `anim/A0_walk_south-west/f0..f8.png` 與 `check_south-west_walk_derived.png`。
- 重跑 `tools/build_pixellab_hero_a0.py` 重建 48 張表；`hero_walk_SW.png` 4096×576 實測 8 幀各異，8 向行走首幀總覽 `design/reference/pixellab_daily/2026-12-24_review/_check_hero_walk_8dir.png`。
- 替換方式：額度恢復後呼叫 `animate_character(mode="pixminimax", directions=["south-west"], animation_name="A0_walk_south", animation_group_id="af1bd400-51e1-4004-9378-357001618b96")` 下載 9 幀覆蓋 `anim/A0_walk_south-west/`，再重跑 `tools/build_pixellab_hero_a0.py` 即可。

## 2026-12-24 · 方向切換「每主題一英雄」＋ H1 概念設定（11:00–11:30）

- `get_balance()` 實測（新 key）：`credits=$0.00`、`generations_used=64/40`、`remaining=0`、`subscription=trial`，無 `generations_today` → PixelLab 仍不可生成；`game-asset-studio` dashboard `127.0.0.1:8190` 拒絕連線；`retrodiffusion` 已授權但本會話工具表凍結需新開對話；ImageGen 5 模型可用。
- 舊英雄 v1 與 8 槽裝扮／武器覆蓋層退役歸檔：`_archive/2026-12-24_hero_v1_retire/`（2,067 PNG / 43.20 MiB，含 `.import` 4,086 檔 / 45.12 MiB），附 `.gdignore` 與 `MANIFEST.md`；`tools/audit_project.py` 重跑、`godot --headless --quit` 匯入零錯誤。
- 建立 `design/theme-hero-asset-plan.md`：10 主題各 1 英雄名冊（H0–H9）、統一交付規格、工具路由與額度排程、優先佇列；同步 `design/README.md`、`README.md`、`design/assets-inventory.md`、`design/art-asset-register.md`、`design/pixellab-daily-plan.md`。
- H1 街道「街區巡防員／霓虹盾衛」概念設定圖完成：`design/heroes/modern_street/block_patrol/H1_block_patrol.png`（ImageGen 2K，單張，PASS），附 `prompt.md`、`metadata.json` 與本地 `_pixel_preview_*.png`（僅剪影參考、不入 `assets/`）。下一步待 PixelLab 或 retrodiffusion 額度恢復後轉譯為 8 向 128px 原畫。

## 2026-12-25 · A1 守軍弓手（Forest Guard Archer，09:47 定時任務）

- 額度（前）：`credits=$0.00`、`generations_remaining=0`、`generations_used=64/40`、`generations_today=5`、`concurrent_jobs=0 of 1`。常態日（5 <12，上限 5 次）。
- 額度（後）：`generations_used=69`、`generations_remaining=0`、`generations_today` 欄位消失（池歸零＝0）；本輪花費 5 次（`create_character` v3 128px = 3、`animate_character` walk south = 1、idle south = 1），無超支。
- 輪替佇列：A0 已入庫 → 取第一個待辦 **A1 守軍弓手**（3 次可負擔）。`list_characters(limit=100)` 回傳 **0 個角色**（帳號層無既有角色可對照，A0 應已清除或不在本 key 名下），無重複風險。
- 提示詞：讀 `art-prompt-guardrails.md`＋`art-gen-defect-ledger.md`（D-08~D-16）＋`art-direction.md` 後組裝，`tools/pixellab_a1_prompt.py` 產出 **1988 字符**（≤2000）：壓縮版通用正向護欄＋NEGATIVE＋GUARD/HERO 附加禁止＋SUBJECT（苔綠兜帽斗篷、石板藍皮甲、夜幕藍褲靴、水晶冰藍／冷青陣營徽記、舊金扣具、暖棕紅圍巾、右腰箭筒、左手握木質反曲弓）。
- 角色 ID：`02458423-f0cd-4078-93c8-18894c21b211`（`ForestGuardArcher_A1`，state group `23336eff-db01-4f95-bd5d-243eaeea5710`），create 39s 完成；動畫組 `A1_walk_south` = `5659c194-3bda-4076-95a7-ed3488e2e9af`、`A1_idle_south` = `2e924466-5d35-4c0b-b579-0ab7d372e20f`（pixminimax 各 9 幀＝1 參考＋8 動畫，168×168，僅 south）。
- 產出：`design/reference/pixellab_daily/2026-12-25_forest_guard_archer_a1/`（`rotations/*.png` 8 向 128×128、`contact_8dir.png`、`_zoom4_check.png`、`walk_strip_south.png`、`idle_strip_south.png`、`_zoom_walk_legs.png`、`_zoom_idle_check.png`、`anim/A1_walk_south/f0..f8.png`、`anim/A1_idle_south/f0..f8.png`、`metadata.json`）；新增工具 `tools/review_pixellab_daily.py`（8 向量化）、`tools/review_pixellab_anim.py`（幀組對齊比較）。
- 量化（8 向）：色數全部 64（＝工具上限，≤72 PASS）；真透明 RGBA 65.7%–70.2%、半透明像素 0、畫布邊緣 2px 無殘留、無角標水印；同色相鄰率 32.5%–59.2%（S 38.8／SE 32.5／SW 35.3 偏低）、孤立像素 9.9%–23.1%、近黑（≤12）占主體 11.7%–21.2%；bbox 底邊 y=117–124（7px 跨向差）、高 114–120。
- 目視：8 向皆獨立原畫、朝向姿態各異；兜帽斗篷、冷藍鋼甲、肩部舊金／冷青圓徽、腰帶皮囊、綁腿、箭筒箭羽可讀，友軍識別清楚；S/SE/E 臉部與眼睛可辨（約 3–4 層，6 層未達，D-12 分級口徑待人工確認）。
- 缺陷（候選待精修，**未寫入 `assets/`**）：① **弓（D-05 風險）**：畫成短小冰藍色彎刃而非木質長弓，S 向握點偏弓臂下端、SE 向半數被身軀遮、W 向似短鐮；walk 幀中弓形較清楚但顏色仍冰藍。② **描邊偏純黑（D-02/D-20 相關）**：近黑像素 12–21%，非選擇性深藍灰；色板打滿 64 色、局部單像素高光抖動。③ **idle 動畫不合格（新 D-20）**：`A1_idle_south` 9 幀目視近乎靜止（f0 與 rotation south 逐像素相同），但幀間 41.1% 主體像素改變、差異均勻分佈全身 → 全身重繪噪點／像素閃爍、無可辨呼吸動作，不建議作 idle。④ **walk 動畫合格候選**：質心對齊後改變 10.8%–59.6%、IoU 81.2%–99.9%，底邊恆 143、質心漂移 x 2.9px／y 0.3px；但步幅偏小、伴隨重繪抖動、寬度 82–87（5.7% >3%），且僅 south 1 向。
- 下一步：A1 待人工驗收（弓改木質長弓＋握把居中、描邊轉深藍灰、idle 重抽或改靜態幀；建表時逐向對齊腳底）；2026-12-26 08:00 補 +5 後由定時任務接 **A2 守軍槍兵**（3 次＋idle 1 次）；未改動 `assets/`、Godot 場景或戰鬥數值。
