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
