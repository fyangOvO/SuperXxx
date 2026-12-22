# 森林敵人 40 張精靈表 — 放量交付說明

日期：2026-12-22 ｜ 性質：**素材包交付＋本端驗收通過**（未改遊戲代碼、未接入 `assets/sprites/`、未跑 Godot reimport、未改戰鬥數值）
依據：`design/spec-card-forest-enemies.md`（§三 部位、§四 L1、§五 多幀紀律／S 3/4＝與 wolf 同向朝右、§六 路線 2 程序化畫師直畫、§七 manifest、§九 驗收）｜ 前件：`design/forest-enemies-sample-gate.md`（boar_idle 樣片有條件通過，准放量其餘 39 張；§五 放量條件與停止條件）

---

## 一、結論

| 項目 | 結果 |
|---|---|
| 素材包 | `art_delivery/forest_enemies/`：8 kind × 各狀態 = **40 張橫排精靈表**（8 幀／張）＋ 320 張逐幀 PNG ＋ `manifest.json`（40 筆）＋ `QA_<kind>.json` × 8 ＋ `SELF_REPORT_<kind>.md` × 8 ＋ `README.md` |
| 生成端 L1（`QA_<kind>.json`） | **40/40 態 all_pass**、0 錯誤 |
| 獨立審計（`tools/verify_forest_pack.py` → `design/forest_enemies_pack_audit.json`） | **`ok = true`、`total_errs = 0`**；40 張逐張 L1＋多幀＋逐幀 PNG↔表切片逐像素一致；warns 25 條全為一次性動作態的姿態位移（informational，非錯誤） |
| manifest 對帳 | **40/40 逐欄精確一致**；key 逐字等於 `ENEMY_KIND_BY_ID`（`boss` 寫作 `boss`，無 `boss_stag`、無表外 ID）；`manifest_errs = []` |
| boss.phase2 vs boss.idle 專項 | **PASS**：min diff_frac = 0.378（≥0.05）、min changed d(R−B) = 12.2（≥12）、max unchanged_frac = 0.626（≥0.10）；8/8 幀皆與 idle 可區分，且身體色不換、只換鹿角冰焰→暗紫緋紅＋胸／側腹／肩／頸／面裂痕折線 |
| 停止條件 | 全部未觸發：無遊戲尺度可見蜂巢／低模切面（`game_scale_contact.png`、`game_scale_small_zoom3x.png` 並排覆核）、無 L1 超標、無基線漂移 >2px、無近重複幀、無表外 key、無換向、swarm 每幀覆蓋率 ≥45.25% |
| 閘門 §五 放量條件 | 4 條全落地（見第四節） |

---

## 二、交付物清單

### 2.1 素材包（交付根 `C:\Users\11265\Doubao\chats\2026-12-16\new-chat-0\art_delivery\forest_enemies\`）

| 類別 | 數量 | 說明 |
|---|---|---|
| `<kind>_<state>.png` | 40 | 橫排 8 幀精靈表，RGBA 透明底，alpha 只 {0,255} |
| `frames/<kind>_<state>_f0..f7.png` | 320 | 逐幀 PNG，與表切片逐像素一致（生成端 40/40 核對、獨立審計再核） |
| `manifest.json` | 1 | 40 筆：`frame_w/frame_h/cols=8/rows=1/frames=8/fps/loop/foot_baseline/world_size` |
| `QA_<kind>.json` | 8 | 每態 8 幀 L1、基線、質心、寬高變異、兩兩最小差異、all_pass |
| `SELF_REPORT_<kind>.md` | 8 | 路線、seed、色階表（模組常數自傾印）、L2 部位逐條、L1 數據、多幀紀律、偏差備註、提示詞存檔 |
| `README.md` | 1 | 總表（尺寸／L1 40 態／獨立審計／閘門條件落地／偏差備註） |
| 樣片時期沿用的 contact 圖與 `SELF_REPORT_boar_idle.md`、`README_boar_idle_v2.md` | 6 png + 2 md | 歷史存檔，未更動 |

### 2.2 規格／判定／審計（`D:\超級混亂\design\`）

| 檔案 | 說明 |
|---|---|
| `spec-card-forest-enemies.md` | 規格卡（§五 方向口徑、§六 路線 2 已於閘門輪修訂） |
| `prompts-forest-enemies.md` | 提示詞存檔（路線 2 僅作設計意圖存檔） |
| `forest-enemies-sample-gate.md` | boar_idle 樣片閘門判定（有條件通過） |
| `forest_enemy_sample_verify.json` | 樣片獨立復測原始數據 |
| `forest_enemies_pack_audit.json` | **本輪新產**：40 張完整獨立審計（含 boss phase2 vs idle、manifest 40 筆核對） |
| `forest_enemies_gate/game_scale_contact.png` | 遊戲尺度 contact（wolf 169 + boar/bison 200 + 5 小怪 120 + boss 550）**已含 boss** |
| `forest_enemies_gate/game_scale_small_zoom3x.png` | wolf + 120px 小怪 NEAREST ×3 放大 |
| `forest_enemies_gate/pack_overview.png` | **本輪新產**：40 張表總覽（每 kind 取 5 個代表幀） |

### 2.3 腳本

| 檔案 | 說明 |
|---|---|
| `D:\超級混亂\tools\verify_forest_sample.py` | 樣片 L1 獨立復測 |
| `D:\超級混亂\tools\verify_forest_pack.py` | **40 張獨立審計**（`python -X utf8 tools/verify_forest_pack.py` 一次跑 8 kind 才寫 audit json；exit 1 若 errs） |
| `D:\超級混亂\tools\make_forest_pack_contact.py` | 遊戲尺度 contact 圖（boss 用 `boss_attack.png` F4） |
| `D:\超級混亂\tools\make_forest_pack_overview.py` | **本輪新產**：40 張表總覽圖 |
| （build 端）`build\forest_enemies\<kind>_w.py` × 8、`furstyle.py`、`paintlib.py`、`sheetbuild.py`、`_mkmanifest.py`、`_mk_reports.py`、`_mk_readme.py` | 程序化畫師與交付物產生器；在 build 根 `python -X utf8 sheetbuild.py <kind>_w [state...]` 可同 seed 逐位元重建 |

---

## 三、驗收數據摘要

### 3.1 尺寸／基線／狀態（與 manifest 一致）

| kind | 中文 | 單幀 | 表尺寸 | 基線 y | world px | 狀態（fps） |
|---|---|---|---|---|---|---|
| boar | 野豬 | 768² | 6144×768 | 660 | 200 | idle(5)、move(8)、attack(12)、hurt(12)、death(10) |
| bison | 野牛 | 768² | 6144×768 | 660 | 200 | idle(5)、move(8)、attack(12)、hurt(12)、death(10) |
| swarm | 蟲群 | 512² | 4096×512 | 440 | 120 | idle(5)、move(8)、attack(12)、hurt(12)、death(10) |
| spider | 蜘蛛 | 512² | 4096×512 | 440 | 120 | idle(5)、move(8)、attack(12)、hurt(12)、death(10) |
| centipede | 蜈蚣 | 512² | 4096×512 | 440 | 120 | idle(5)、move(8)、attack(12)、hurt(12)、death(10) |
| flower | 食人花／孢子團 | 512² | 4096×512 | 440 | 120 | idle(5)、attack(12)、hurt(12)、death(10) |
| vine | 藤蔓 | 512² | 4096×512 | 440 | 120 | idle(5)、attack(12)、hurt(12)、death(10) |
| boss | 巨角鹿王 | 1536² | 12288×1536 | 1320 | 550 | idle(5)、move(8)、attack(12)、hurt(12)、death(10)、spawn(8)、phase2(8) |

idle／move 為 loop（`loop=true`），其餘一次性（`loop=false`）。方向：全 40 張與 `wolf_idle.png` 同向（側身朝畫面右、略帶 3/4），無鏡像補向、無中途換向。

### 3.2 L1 逐態範圍（40 態全 PASS；完整 40 列表見 `art_delivery/forest_enemies/README.md` §4）

- 覆蓋率（≥45%）：全 40 態最低 **45.21%（boar death）**、**45.25%（swarm hurt）**、**45.46%（boss spawn）**；swarm 五態逐幀最低 45.25%。
- 色數：boar 56–57、bison 48–49、swarm 40–42、spider 40–43、centipede 41–42、flower 40–41、vine 41、boss 82–89（首領門 80–120）。
- 相鄰色差（4–8）：boar 6.08–6.36、bison 5.63–5.94、swarm 7.41–7.82、spider 4.77–5.06、centipede 5.58–6.05、flower 6.09–6.45、vine 6.12–6.42、boss 4.54–4.92。
- 劇變 >30（≤12%）：全數 ≤8.90%（最高 centipede death）。
- 同色相鄰（≥55%）：74.3–85.0%；孤立像素（≤5%）：0.19–0.72%。
- 最大同色方塊（≤24）：14–24（flower hurt 24、boss 多態 24，皆在門內）。
- 基線漂移：boar death 660→662、bison death 660→661（|b−nominal| ≤2、drift ≤2）；其餘全 0 漂移；boss 全 8 幀 1320。
- alpha：全 40 張只 {0,255}。

### 3.3 多幀紀律（含審計 warns）

- loop 態（idle／move，16 態）：質心漂移全部 ≤8px、主體寬／高變異全部 ≤3%（如 boar move 2.74%／1.02%、boss move 7.37px／1.24%・2.67%）。
- 一次性動作態（attack／hurt／death／spawn／phase2，24 態）：剪影合法變化，獨立審計按寬鬆上限（質心 26px／寬高 12%）核，留 25 條 informational warn（最大：boar death dy 44.14、swarm hurt dy 25.74、boss spawn dy 29.93、boss attack dx 42.41、boss hurt hv 7.60%），無一超寬鬆上限。
- 近重複幀：無（逐幀兩兩最小差異 ≥2.26% 不透明像素，最低為 boss spawn F6↔F7 24,533px＝2.26%，屬蹲伏→立起的合法末段變化；death F6/F7 豁免條款未用到）。
- 逐幀 PNG ↔ 表切片：40 張 × 8 幀逐像素一致。

---

## 四、閘門 §五「放量條件與停止條件」落地對照

| 條件 | 落地情況 |
|---|---|
| 簇生成參數按畫布比例縮放（768 沿用 g=6–11px；512 → g≈4–7px；1536 boss 不得 >11px） | 768：boar g=4.0–6.0、bison g=3.5–6.0（皆 ≤6，比樣片下緣更細，未放大）；512：swarm 4.3–5.0、spider 3.4–5.0、centipede／flower／vine 4.0–5.0（全在 4–7 內）；boss 6.0–9.0（主體 K_BIG g=9.0、鼻盤 g=6.0、無噪點網格；≤11 上限） |
| boss 偶蹄做真正兩瓣分離 | `boss_w._hoof`：兩瓣各自 ell（中心 ±rx·1.16，外傾 ±5°），自身內側裂溝填 `R_HOOF[0]` 暗角質色；7 態全數沿用（見 `pack_overview.png` boss 列 360px 已可辨兩瓣） |
| 保持與 wolf 同向，禁中途改成正面或 8 向 | 全 40 張同向（側身朝右略帶 3/4）；`game_scale_contact.png` 與 wolf 並排覆核 |
| 每張交完整自述（色階表、部位、工具、提示詞／seed） | `SELF_REPORT_<kind>.md` × 8（boss 87 行含 7 態數據、修訂紀錄） |
| 停止條件：遊戲尺度可見規則蜂巢／低模切面 | 未觸發：v2 重繪全程改為 furstyle 色階帶＋順毛流短筆觸＋噪聲邊界（無 Voronoi 鱗片）；`game_scale_contact.png`／`game_scale_small_zoom3x.png`／`pack_overview.png` 人工覆核通過 |
| 停止條件：L1 任一幀超標、基線漂移 >2px、近重複幀 | 未觸發：QA 40/40 PASS、獨立審計 `total_errs = 0` |
| 停止條件：表外 manifest key、方向換向、swarm 覆蓋率 <45% | 未觸發：manifest 40/40 逐欄一致、無表外 key、swarm 最低 45.25% |

### 4.1 放量過程中修正並重建的項目（供追溯）

- **boar move**：獨立審計首輪報主體寬變異 3.01% > 3% → `boar_w._move_poses` 步幅 A 26→22，重建後 2.74%／1.02%，PASS。
- **boss 全 7 態重建**（首輪 move／attack 未過）：
  - 覆蓋率：torso union 5 個 ell 半徑 ×1.03（belly 同步）、中心右移 6px；move 抬腿量 34→20、bob −7→−3、遠後腿步幅收 24，尾簇收短。
  - 平塗方塊（>24）：偶蹄 dens 0.35→0.66／g 7→6／noise cell 8；鼻盤、下巴 dens 0.62–0.68／g 6–6.5；鹿角環紋帶加 cell 6 噪聲雙色擾動。
  - 姿態：attack 抬蹄改正值（原負值使蹄破 y=1320 基線）、鹿角旋轉改上豎（原右傾頂出畫布右緣）、前探 hdx ≤27；hurt weight_dx −22→−14、抬蹄改正值；death body 下沉 37→25、leg flex 0.14→0.08；spawn body 下沉 60→24、flex 0.30→0.08、antler_s 0.88→1.0、antler_rot 18→0。
  - 重建後 7 態全 PASS（idle 475.6s、move 488.1s、attack 458.2s、hurt 457.2s、death 444.8s、spawn 465.9s、phase2 555.6s）。
- 其餘 6 kind（bison／swarm／spider／centipede／flower／vine）生成端 QA 首輪即全 PASS，獨立審計 33/33 PASS。

---

## 五、已記錄偏差（沿用閘門判定，不返工）

- boar（閘門 §二.2 已接受）：獠牙 7 階、吻部 6 階；鬃簇 8–18px（200px 顯示時約 2–5px）；偶蹄為單蹄＋裂溝示意（boss 已做真兩瓣）。
- 色數貼近 40 下限：swarm 40–42、spider 40–43、flower 40–41、centipede 41–42（門內）。
- swarm 相鄰色差 7.41–7.82 貼近 8.0 上限（門內）。
- boss 覆蓋率最低 45.46（spawn F0）、idle 46.29–46.41，貼近 45 下限（門內）。
- boss phase2 的 changed-pixel 暖移 min d(R−B) = 12.2，貼近 12 門檻但 PASS；unchanged_frac 0.60–0.63 遠高於 0.10（非整圖換色）。
- 審計 warns 25 條：一次性動作態姿態位移（informational），非錯誤。

---

## 六、本輪未做（界線）

- 未改任何遊戲代碼（`enemy.gd`、`wave_manager.gd` 未動）、未寫入 `assets/sprites/`、未跑 Godot reimport、未改戰鬥數值。
- 未動 wolf 既有素材與 720 組覆蓋層。
- 未做 L3 主觀風格返工：boar 簇的 Voronoi 觀感在源圖 4× 下仍存（閘門 §二.3 已接受，以遊戲尺度無蜂巢可見感為準）。

## 七、接入前固定復測（規格卡 §九；本輪已由素材端全部跑完，接入端可重跑）

1. `python -X utf8 tools/verify_forest_pack.py` → `total_errs = 0`、`ok = true`（40 張 L1＋多幀＋manifest）。
2. swarm 非透明像素 ≥45%（最低 45.25%）。
3. boss.phase2 與 boss.idle 逐幀可區分（min diff_frac 0.378、d(R−B) ≥12.2、unchanged ≥0.626）。
4. 全 kind 遊戲尺度 contact 與 wolf 並排（`design/forest_enemies_gate/game_scale_contact.png`、`game_scale_small_zoom3x.png`、`pack_overview.png`）。
5. 全過後才：入庫 `assets/sprites/` → Godot 無頭 reimport → 改 `enemy.gd` 讀表（保留無表回退現有佔位）→ 擴充 enemy 探針。