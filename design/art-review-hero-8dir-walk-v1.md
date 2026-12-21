# 英雄 8 向 walk 2K 素材驗收（hero_swordswoman_8dir_walk_2K_64colors）

日期：2026-12-18　來源：`C:/Users/11265/Downloads/hero_swordswoman_8dir_walk_2K_64colors (1).zip`（用戶提供）

## 一、素材概況

- 72 個檔案：`frames/<s|se|e|ne|n|nw|w|sw>/` 各 8 幀（512×576 PNG）；`sheets/` 8 張 2048×1152（2×4 拼版）。
- 只有 **walk**（8 幀），無 idle／attack／hurt／death。
- 重建為引擎可直接用的 **8 幀橫向整表 4096×576**：`assets/sprites/hero_walk_<S|SE|E|NE|N|NW|W|SW>.png`（`tools/build_hero_8dir.py`，manifest 在 `design/reference/hero_8dir_walk/manifest.json`）。

## 二、量化核對（原始像素態）

| 指標 | 實測 | 門檻 / 判定 |
|---|---|---|
| 真透明 | alpha 0..255，無棋盤格 | ✅ |
| 色數 | 8 向 × 8 幀均 60–64 色（64 色板） | ✅ 落在 40–72 |
| 同色相鄰率 | 83.5–84.6% | ✅ ≥55% |
| 相鄰色差均值 | 6.73–7.52 | ✅ 4.0–8.0 |
| 劇變 >30 占比 | 6.6–7.6% | ✅ ≤12% |
| 孤立像素率 | 0.0% | ✅ ≤5% |
| 腳底基線 | 64 幀全部 y=518（零漂移） | ✅ |
| 幀間差異 | 8 向各 8 幀哈希兩兩不同；S 向相鄰 IoU 0.77–0.91（細長站姿重疊偏高，擺臂邁腿可辨） | ✅ 非複製、非鏡像 |
| 方向獨立性 | S/N、E/W、SE/SW 均不同圖（非翻轉） | ✅ 8 向全原畫（符合 D6） |
| 水平身體軸 | 各向下半身質心 249–264（畫布中心 256），無需平移；union 偏差來自劍伸手 | ✅ |

## 三、引擎接入

| 項目 | 內容 |
|---|---|
| 新增檔案 | `assets/sprites/hero_walk_{S,SE,E,NE,N,NW,W,SW}.png`（4096×576，8 幀橫表）；覆蓋舊 `hero_walk_{S,E,N}.png` |
| 舊素材歸檔 | `hero_idle_{S,E,N}.png`（512×128 舊規格）→ `assets/sprites/_legacy_128/`，避免 idle 時切回舊小角色 |
| `scripts/hero.gd` | ① `_refresh_parts()` 改**整圖優先**：當前方向有 walk 表就直接整圖（不翻轉、不疊分件骨架），其餘回落原邏輯；② `_apply_body_texture()` hires 分支：`pixel_size = HERO_CONTENT_HEIGHT / 456 = 0.004816`，`offset.y=(center_y - 1.044)/px=13.2` 把基線 y=518 對到世界 y=0；③ `_animate()` 動/停切換時重置步態相位 |
| 尺寸口徑 | `(518-62)px × 0.004816 ≈ 2.196` 世界單位＝舊角色 122px×0.018 的視覺身高，不忽大忽小 |
| 朝向 | 8 向原名查找（S/SE/E/NE/N/NW/W/SW），全部 `flip_h=false`，`_apply_facing` 8 扇區不變 |

## 四、驗證

- `tools/hero_probe.tscn`：8 向各一實例 → 8 個方向 `tex=hero_walk_<dir>.png`、`hframes=8`、`flip=false`、`px=0.004816`、`offset=(0,13.2)`；`_apply_facing` 8 向量 → 8 方向全對（all_ok=true）；停走切換 frame 0→0→1 正常；offset 方向比對：+13.2 令角色整體上移 ~5 屏幕 px（正向上），腳底落在 y=0。
- `tools/screenshot_probe.tscn` 主場景實機截圖（1600×900）：英雄站在水晶旁比例正常、腳底貼地帶影子；無腳本錯誤。
- headless 冒煙 `--quit-after 180`：無腳本錯誤。
- 截圖：`design/reference/hero_8dir_walk/ingecheck_8dir.png`（8 向展示）。

## 五、已知差距與待辦

1. **只有 walk**：idle 目前顯示 walk 第 1 幀站立；缺 attack／hurt／death／格擋／倒地等動作（後續補）。
2. **gear 9 欄換裝**：整圖模式不疊分件 gear（原整圖路徑亦如此）；換裝需等分件規格同步或退回骨架路徑。
3. **素材授權**：包由用戶提供，來源／授權待用戶補充記錄。
