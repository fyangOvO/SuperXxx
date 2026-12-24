# tools/probes — Sprint-1 探針（headless 邏輯層 L1）

本目錄是 Sprint-1「治理地基」那一批**只讀不寫遊戲狀態**的 headless 探針：它們釘住不變量、
黃金值與「唯一判定點」這類用讀碼證明不了的東西。跑法全部一樣，只有 -s 後面換檔名：

```bash
godot --headless --path . -s tools/probes/<probe>.gd ; echo "exit=$?"
# Windows（本機）：
godot.cmd --headless --path "D:/超級混亂" -s tools/probes/<probe>.gd ; echo "exit=$?"
```

> 一次跑全部（bash）：
> ```bash
> for p in boot forest_seed face_snapshot hero_anim enemy_sheets talent_panel \
>          perf draw forest_seed_coverage modal_gate flash reset_run_state hud_pointer; do
>   godot --headless --path . -s tools/probes/probe_$p.gd > /tmp/probe_$p.log 2>&1
>   echo "$p exit=$? $(grep -h 'RESULT' /tmp/probe_$p.log | tail -1)"
> done
> ```

---

## 1. 一頁速查表（跑法 / 期望 RESULT / 黃金檔）

全部退出碼規則一致：**0 = 綠、1 = 有 FAIL、124（timeout）= 紅**。

| 探針 | 對應 Story | 期望輸出尾行 | 黃金檔 / 產物 | `-- --write` |
|---|---|---|---|---|
| `probe_boot.gd` | S0-01 | `[BOOT] RESULT pass=35 fail=0 warn=0` | — | — |
| `probe_hero_roster.gd` | S1-01（BLK-2 1/3） | `[ROSTER] RESULT pass=20 fail=0` | — | — |
| `probe_forest_seed.gd` | S0-02 | `[SEED] RESULT pass=5 fail=0` | `forest_golden.json`（5 seed × 6 張陣列 SHA-256） | ✅ 有 |
| `probe_face_snapshot.gd` | S0-07 | `[FACE] RESULT pass=2 fail=0` | `face_snapshot.txt`（64 檔 · 1308 行公開面） | ✅ 有 |
| `probe_hero_anim.gd` | S0-08（+S0-04 E-9、+S1-03 hero_id 回落） | `[HERO] RESULT pass=22 fail=0` | —（含 8 向 duplicate 的 INFO 行；刻意触发 1 行 W6 警告） | — |
| `probe_enemy_sheets.gd` | S0-09 | `[SHEETS] RESULT pass=10 fail=0` | —（含 `WOLF_ATTACK_TIME` 漂移 INFO，debt-05） | — |
| `probe_talent_panel.gd` | S0-10 | `[PANEL] RESULT pass=12 fail=0` | `talent_panel_golden.json`（2 tree × 3 state 的 rect digest） | ✅ 有 |
| `probe_perf.gd` | S0-11 | `[PERF] RESULT pass=6 fail=0` | `probe_perf.json`（median/mean/p90/p99/max ms、物件數、記憶體） | ✅ 有 |
| `probe_draw.gd` | S0-12（G-1） | `[DRAW] VERDICT DRAW_CALLED · HELPER_OK …` + `[DRAW] RESULT pass=3 fail=0` | —（**自報判定**：`DRAW_CALLED` / `SKIP` / `HELPER_OK` / `HELPER_ERR`，不許偽綠） | — |
| `probe_forest_seed_coverage.gd` | S0-13（G-11） | `[COV] RESULT pass=7 fail=0` | `forest_seed_coverage.json`（**每次重寫**，見 §4） | ❌（無條件寫） |
| `probe_modal_gate.gd` | S0-06（+C-1：AC-UX-04 白名單 6 鍵） | `[GATE] RESULT pass=24 fail=0` | — | — |
| `probe_flash.gd` | S0-05（E-10） | `[FLASH] RESULT pass=29 fail=0` | — | — |
| `probe_reset_run_state.gd` | S0-03 | `[RESET] RESULT pass=32 fail=0` | — | — |
| `probe_hud_pointer.gd` | S0-14（U-1） | `[HUD-PTR] RESULT pass=15 fail=0` | — | — |

**會載入 `main.tscn` 的探針**：`probe_modal_gate`、`probe_reset_run_state`、`probe_hud_pointer`
（需要真的節點在場景樹裡）。**Sprint-2 `DEBT-det0` 之後 W1／W2 已清零**（原 W1 ×16、W2 ×11），
這些探針現在只餘退出期噪聲 W3／W4。

**只讀腳本／資源、不進場景樹的探針**：其餘全部。其中 `probe_flash` 例外地會 `load("res://scripts/hero.gd").new()`
（執行期載入、不進樹）——刻意避開 W1／W2，才能把閃光路徑的訊號看清楚。

---

## 2. 「綠」的定義（與 `docs/studio/05-sprint-01-qa.md` §1.2 同一口徑）

一條探針紀錄要算**綠**，必須**同時**滿足 5 條，缺一條即**紅**：

1. **進程退出碼 = 0**（親手讀 `echo $?`；`timeout` 回 `124` 就是紅，即使它已印出 `RESULT pass=N fail=0`）；
2. **探針自家 `RESULT` 行 `fail=0`**（本目錄格式：`[...] RESULT pass=N fail=0`）；
3. **輸出無 `SCRIPT ERROR`、無 GDScript 解析／執行期報錯**；`GDScript backtrace` 只能當白名單警告（W6）的附文出現，
   掛在非白名單訊息後的 backtrace 一律算紅；
4. **所有 `ERROR` / `WARNING` 行都落在 §2.1 的白名單裡**（逐條計數；不在白名單的任何 `ERROR` → 直接 FAIL，並記行號）；
5. **斷言來自實測計數**＋**反例／負向自證在**（例如 `probe_draw` 的 `SKIP` 路徑、`probe_hud_pointer` 的對照組、
   `probe_flash` 的「閃光關不建 tween」）＋ **`SKIP` 有計數且寫明理由**。

> 白名單不是「忽略 ERROR」，而是**把既有引擎級噪聲逐條點名計數**——這樣新出現的 ERROR 一定會被看見。

### 2.1 引擎噪聲白名單（W1~W6，逐條抄自 QA 文件 §1.2.1；**W1／W2 已由 `DEBT-det0` 清零**）

| # | 噪聲原文（模式） | 出處 | 本輪實測 | 備註 |
|---:|---|---|---|---|
| **W1** | `ERROR: Condition "det == 0" is true.` + `at: affine_invert (core/math/transform_2d.cpp:51)` | 零縮放 `Transform2D` 求逆 | **已清零：`DEBT-det0` 修完後全部探針 0 條**（修前每次載入 `main.tscn` 固定 16 條） | **不再豁免**：再出現即紅。根因：`hero_rig.gd::_build_skeleton()` 用 `Bone2D.new()` 造骨，`Bone2D.rest` 預設是**零矩陣**（只有編輯器存檔會寫），`Skeleton2D::_update_bone_setup()` 對 `get_skeleton_rest()` 求 `affine_inverse()` → 16 根骨各報一次。修法：每根骨 `bone.set_rest(Transform2D(0.0, bone.position))` |
| **W2** | `WARNING: No Bone2D children of node <name>. Cannot calculate bone length or angle reliably.` + `at: calculate_length_and_rotation (scene/2d/skeleton_2d.cpp:451)` + 附文 `GDScript backtrace … _build_skeleton (res://scripts/hero_rig.gd:139/141…)` | `HeroRig._build_skeleton` 骨架回退 | **已清零：0 條**（修前 11 條） | **不再豁免**：再出現即紅。根因：骨架邊建邊入樹，每根骨 `NOTIFICATION_READY` 當下還看不到自己的 Bone2D 子骨。修法：整棵 `Skeleton2D` 先離樹建好，最後才 `add_child(_skeleton)` |
| **W3** | 退出期 `WARNING: N ObjectDB instances were leaked at exit` + `ERROR: N resources still in use at exit` | 引擎退出清理（本專案主要是 `Music` autoload 的 `crystal_cave.mp3` / `creepy_forest.ogg` 串流） | 幾乎每一支都有，常見 **6 leaked / 3 resources**（`probe_boot`、`--quit`、本目錄多數探針）；`probe_modal_gate` 3 resources | 既有基線 |
| **W4** | `ERROR: N RID allocations of type '…' were leaked at exit` + `ERROR: Pages in use exist at exit in PagedAllocator…` | 引擎退出清理（只在 headless 關停時） | `probe_modal_gate`（`N13RendererDummy…MaterialStorage…` 各 1） | 既有基線 |
| **W5** | `WARNING: A Thread object is being destroyed without its completion having been realized.` | **掛死探針**的退出期 | 本目錄探針不應出現 | **不豁免**：掛死本身是紅 |
| **W6** | `WARNING: hero 專屬圖集缺表：hero_id=<id>（例：res://assets/sprites/hero_<id>_<action>_<DIR>.png 不存在）→ 回落 H0 相容別名` | `hero.gd::_warn_missing_roster`（S1-03）——**只由 `probe_hero_anim` 刻意觸發**（把目錄切到 H1 驗回落路徑） | `probe_hero_anim` 每次恰 **1 行**（證明「每個 hero_id 只 warn 一次」，48 次查詢也只 1 行） | 探針誘發、非引擎噪聲；其他探針不應出現 |

**不在白名單 → 出現即 FAIL**：`SCRIPT ERROR`、GDScript 解析／型別錯、`Unable to open file: res://.godot/imported/*.ctex`
（匯入快取缺件是真錯 → 跑 `godot --headless --path . --import`）、`Drawing is only allowed inside NOTIFICATION_DRAW`、
`Invalid access to property or key …`、`Invalid call. Nonexistent function …`。

### 2.2 「什麼不算紅」（別誤判）

- **W3／W4／W6 的任何一條都不算紅**，只要條數與上表同級且出處列（退出期／RID／`hero_anim` 誘發）對得上。
  **W1／W2 已由 `DEBT-det0` 清零 → 再出現即紅**（不是白名單）。
- **探針自報的 INFO / DBG 行不算紅**：`[HERO] INFO duplicate_sheets: 8 / 8 向`（R-2 待併回）、
  `[SHEETS] INFO WOLF_ATTACK_TIME=0.6667s → 多停 0.250s`（debt-05）、
  `[PROBE][DBG] cards raw visible=…`（`acceptance_probe`）都是**資訊列舉**，不計分。
- **`probe_perf` 的絕對毫秒數會隨機器浮動**：判準是「與 `probe_perf.json` 的 median 偏離 < 50%（`DRIFT_FAIL_RATIO`）」
  ＋ engine/renderer 名稱相同，不是比大小。
- **`probe_forest_seed_coverage` 每次重寫 `forest_seed_coverage.json` 的 `generated_at`**：不是回歸漂移（見 §4）。
- **`acceptance_probe` 的 2 個 `SKIP`**：headless 無法注入物理按鍵、48 波長跑不在單次 smoke 範圍，已附理由 → 合法。
- **⚠ 禁止並發跑探針**：同一工作區同時跑兩支以上（或同一支跑兩份）會互搶 `.godot` 快取與 `forest_seed_coverage.json` 等會被重寫的產物。2026-12-24 實測：並發時 `probe_forest_seed_coverage` 只印到第 1 條 PASS 就 `exit 1`（無 FAIL 行）、`probe_hud_pointer` 的「對照組按左鍵」時序斷言偶發 14/1；**單獨串行**重跑（hud_pointer ×3、coverage ×1、整批 13 支 ×1）全綠。→ 一律**逐支串行**跑；並發造成的紅記 `FLAKY` 並以單跑復證，不得當成代碼回歸。

---

## 3. 寫探針的六條硬規矩（踩過才知道）

> 第 7 條（2026-12-24 補；Sprint-2 已落地）：**計時類斷言要容忍負載**——不要用固定幀數賭狀態（例如「等 N 幀後
> `_attack_cd > 0`」），改用**有界輪詢物理幀**（`await physics_frame`，最多 N 幀；本目錄寫法見
> `probe_hud_pointer.gd::_poll_physics()`，回 `[是否命中, 用掉幾幀]`）或改斷言最終狀態。
> `probe_hud_pointer` 已改：守衛半 `GUARD_WAIT_FRAMES = 8` 個物理幀內 `_attack_cd` 不准變正、
> 對照組 `POLL_MAX_FRAMES = 30` 幀內輪詢到 `_attack_cd > 0` 為止（實測 2/30 命中）；並印
> `[HUD-PTR] INFO guard fired=… frames=… / control hit=… frames=…` 兩行，讓「實際等了几幀」可查。
> 斷言總數不變仍 **15/0**，串行連跑 3 次全綠。

1. **`_init()` 裡查不到 autoload**：`-s` 模式下 `_init()` 早於引擎把 autoload 掛進 root。
   一律 `func _init(): _run.call_deferred()`，在 `_run()` 裡才 `get_root().get_node_or_null("Fx")`。
2. **`-s` 腳本裡不要靜態引用 autoload 識別字**（`Balance.` / `Fx.` / `Meta.` / `ThemeCatalog.` / `Equipment.`）：
   探針腳本在 autoload 註冊前就被編譯 → `Compile Error: Identifier not found: Balance`，
   連帶整支腳本 `Failed to load script`。改法：`var balance: Variant = get_root().get_node_or_null("Balance")`，
   再 `.get("run_bonus")` / `.call("...")`；需要 class_name 腳本的靜態方法時用 `load("res://scripts/equipment.gd").call("roll", …)`。
3. **同理不要靜態 `extends` 有 autoload 依賴的 `class_name` 腳本**（例：`extends Hero`）→ 一樣是 `Identifier not found`。
   要拿 Hero 的行為又不想載 `main.tscn`（Skeleton2D／大量節點，跑得慢）時，用**執行期** `load("res://scripts/hero.gd").new()`：
   不進樹 → 不觸發 `_ready()`（不會建骨架）。`probe_flash` 就是這樣跑的。
4. **`Object.get_meta(key, null)` 在 key 不存在時會噴 `ERROR: The object does not have any 'meta' values with the key …`**。
   一律先 `has_meta(key)` 再 `get_meta(key)`（`fx.gd` 的 `_flash_tween` 就是這樣修的）。
5. **掃原始碼的斷言要先剝註釋再數**（`probe_flash` §7）：只數縮排 0 的頂層宣告（`probe_face_snapshot`）、
   或逐行剝掉 `#…` 之後再 `find()`。否則文件註釋裡的 `Fx.flash_node(` 會被算成呼叫而假紅。
6. **會改狀態的探針要自己歸零再重跑**：`Fx.reset_flash_throttle()`、`hud.set_pointer_override(pos, false)`、
   `Engine.time_scale = 1.0`；`main.queue_free()` 後 `await process_frame` 再 `quit()`，否則退出期會多噴洩漏。

---

## 4. 黃金檔與 `--write` 注意事項

| 檔 | 誰寫 | 何時寫 | 注意 |
|---|---|---|---|
| `forest_golden.json` | `probe_forest_seed` | 檔不存在、或 `-- --write` | 改了 `forest_map` 生成邏輯 → hash 變 = **回退判據**（ADR-005 I-21）；不是「重錄就好」 |
| `face_snapshot.txt` | `probe_face_snapshot` | 檔不存在、或 `-- --write` | 只在**刻意擴充公開面**時重錄，且 diff 應為純新增（例：S0-05 `+7 / −0`、S0-14 `+3 / −0`）；提交訊息要寫「公開面新增 N 項」 |
| `talent_panel_golden.json` | `probe_talent_panel` | 檔不存在、或 `-- --write` | 星盤 rect/digest；改排版才重錄 |
| `probe_perf.json` | `probe_perf` | 檔不存在、或 `-- --write` | 換機器／換引擎版本後再重錄，並在提交訊息寫實測 median |
| `forest_seed_coverage.json` | `probe_forest_seed_coverage` | **每次執行都寫**（含 `generated_at`） | 它只是**產物**不是黃金檔；跑完請 `git checkout -- tools/probes/forest_seed_coverage.json` 還原，避免把時間戳提交進去 |

```bash
# 重錄（先確認 diff 合理再提交）
godot --headless --path . -s tools/probes/probe_face_snapshot.gd -- --write
git diff --stat tools/probes/face_snapshot.txt
# 重錄後一定要用「比對模式」再跑一次，必須 pass / fail=0
godot --headless --path . -s tools/probes/probe_face_snapshot.gd
```

---

## 5. 素材生成器重跑顺序（S2-07 之后**顺序不再互相破坏**）

三支生成器各自幂等、manifest 都是**合并式**，谁先谁后都不再丢条目：

- `tools/gen_pixel_ui.py`：只刷新自己那 22 条 `textures` 记录，其余 14 条 `icon_elem_*`
  原样保留、键序不变；`assets/ui/bar_fill_boss.png` 若已是改色后色板
  （`#9A78B8`/`#5B466F`/`#E89E7C`，判据取自 `recolor_boss_bar.py` 的 `SWAP`/`KEEP`）
  则跳过写盘、只补 manifest 条目。
- `tools/gen_ui_icons.py`：同样合并式（`update_manifest()`），只写 14 条 `icon_elem_*`。
- `tools/recolor_boss_bar.py`：以 `_archive/2026-12-25_boss-bar/` 为 before 源，重复跑结果一致。

推荐固定顺序（颠倒也安全）：

```bash
python tools/gen_pixel_ui.py      # 1) 22 张 + 合并 manifest；boss 血条已是新色则只跳过不覆盖
python tools/gen_ui_icons.py      # 2) 14 张 icon_elem_* + 合并 manifest
python tools/recolor_boss_bar.py  # 3) boss 血条改色（#9A78B8 / #5B466F / #E89E7C，幂等）
```

判据：连跑两次 `gen_pixel_ui.py` 后 `git diff -- assets/ui` 为空（manifest 仍 36 条、键序不变、
boss 血条 md5 不变）。`design/ui-export/ui_kit_contact.png`、`icon_elem_contact.png` 是两支
生成器的总览图，PNG 变了就会重画——boss 血条改色后那张总览图曾停在旧紫（`#7E6098`），
S2-07 已一并刷新入库。

新增／改动 `assets/**` 之后要跑一次匯入，否則執行期 `load()` 找不到 `.ctex`（見 §2.1 的 ctex 條目）：

```bash
godot --headless --path . --import
```

---

## 6. 不在本目錄、但同一條回歸鏈上的探針

| 探針 | 跑法 | 期望 | 備註 |
|---|---|---|---|
| `acceptance_probe` | `godot --headless --path . res://tools/acceptance_probe.tscn` | `[PROBE] === 結果: PASS=34 FAIL=0 SKIP=2 ===` | 真輸入事件 + 執行期物件狀態；S0-06 之後「卡片開著按 I/K 無效、按 1 選卡」也在裡面（+4 條） |
| `forest_smoke` | `godot --headless --path . res://tools/forest_smoke.tscn` | `[SMOKE] checks=64 fails=0 ALL PASS` | 森林戰場回歸；W1／W2 已清零，只餘 W3 |
| `skill_cast_probe` | `godot --headless --path . res://tools/skill_cast_probe.tscn` | `q=true e=true r=true` | 技能施放回歸；W1／W2 已清零，只餘 W3 |
| 啟動自檢 | `godot --headless --path . --quit` | exit 0、`SCRIPT ERROR` = 0、無 `det == 0` | 只允許 W3（實測 6 leaked / 3 resources） |
| 靜態審計 | `python tools/audit_project.py` | **孤立腳本 ≤ 1 且僅 `scripts/sprite_stack.gd`** | 該檔是主理人裁定保留的既有孤立腳本，不是新問題 |

---

*最後更新：Sprint-1 收尾（S0-03／S0-05／S0-14 落地後）。新增探針請同步更新 §1 表。*
