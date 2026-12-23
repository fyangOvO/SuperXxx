# attack_wave 武器層驗收（gear_batch_wave_weapon：48 武器 + 8 無劍底板）

日期：2026-12-22 · 交付：`C:\Users\11265\Doubao\chats\2026-12-16\new-chat-0\art_delivery\gear_batch_wave_weapon`

## 1. 範圍

48 張 attack_wave 武器覆蓋層（6 武器 × 8 向）+ 8 張無劍底板（8 向），每張 4096×576 RGBA × 8 幀。
補上上一輪留下的缺口：attack_wave 原先沒有武器層素材，有武器變體時只能沿用 attack 動作。

## 2. 獨立復測（不採信生成方 QA）

工具 `tools/verify_wave_weapon.py`，原始數據 `design/wave_weapon_verify.json`：

- **nosword 8/8、weapons 48/48 PASS**，0 失敗。
- 無劍底板：尺寸/alpha 二值/色板（從 48 底表實提 64 色）/y∈[60,518]/F7 == `hero_idle_nosword_{DIR}.png` F0 全部成立。
- **shortsword 8/8 合成恆等式精確成立**：`alpha_composite(無劍底板A, 武器層L) == 含劍底表B` 逐像素相等；L 只落在 B≠A 的 delta 像素內。這證明了 A⊕L 分解管線的正確性。
- 其餘 5 武器（tachi/rapier/waraxe/mace/scimitar）：合成真值幀（各自 rig 渲染幀）**未交付**，我無法獨立逐像素核 A⊕L==真值；只核了規格/色板/幀非空/y範圍/manifest 各欄位，合成真值部分采信生成方 QA + 2× 合成預覽目視（tachi_S 8 幀刀身替換正確、揮劍軌跡合理）。此限制如實記錄，不偽裝成已獨立核。

## 3. 已知限制（生成方 README §4 明說，復測證實）

- **F7 收勢幀 6 武器完全相同**：8 向全部，6 種武器的 F7 覆蓋層逐位元組相同（皆為「含劍 idle F0 ⊕ 無劍 idle F0」的整塊 diff）。即收勢那一瞬間，太刀/長劍/戰斧等會統一顯示成短劍外觀。僅 1 幀，不影響可玩性。

## 4. 入庫

- `assets/sprites/gear_weapon_{code}_attack_wave_{DIR}.png` × 48 + import。
- `assets/sprites/hero_attack_wave_nosword_{DIR}.png` × 8 + import。

## 5. 引擎接入

- `scripts/hero.gd`：`WEAPON_ACTIONS` 由 5 動作扩為 6（加入 attack_wave）。`_atlas_path()` 自動為有武器變體的 attack_wave 切到 `hero_attack_wave_nosword_{DIR}.png`（無劍底板），`_weapon_path()` 取 `gear_weapon_{code}_attack_wave_{DIR}.png`；無武器變體則回落含劍底表 `hero_attack_wave_{DIR}.png`。
- `_wave()` 統一播 attack_wave 專表（上一輪的「有武器沿用 attack」權宜分叉已撤掉）；8 槽裝扮層照常疊加。戰鬥數值零改動。
- `tools/gear_rest_probe.gd`：舊「with weapon keeps attack」斷言更新為「播 attack_wave + 用無劍底板」。

## 6. 引擎驗證

| 項 | 結果 |
|---|---|
| 裝扮補齊探針 `gear_rest_probe` | 64/64 PASS（更新後） |
| 變體探針 `gear_variants_probe` | 13/13 PASS（含 attack_wave 無劍底板/武器層路徑） |
| 武器層 `w1_overlay_probe` | 1213 OK / 0 FAIL |
| 劍氣 / 塔箭 / 元素 | 15/15、13/13、59/59 |
| 編輯器編譯 / 主場景冒煙 | 0 SCRIPT ERROR |
