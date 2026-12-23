# 兵營素材驗收與接入報告（主體 / 旗幟 / 受損態 / 解鎖光環）

- 日期：2026-12-21
- 素材來源：`C:\Users\11265\Doubao\chats\2026-12-18\new-chat-2\art_delivery\barracks`
- 對應提示詞：`design/prompts-barracks.md`
- 結論：**驗收 PASS。5 張 PNG 全部落地並接入；獨立複測 19/19 PASS，引擎探針全數通過。**

---

## 1. 交付清單與落地位置

| 素材 | 交付源 | 工程落地 | 規格 |
|---|---|---|---|
| 主體 | `barracks_body.png` | `assets/barracks/barracks_body.png` | 128×160 單張，腳底錨點 (64,144) |
| 受損態 | `barracks_damaged.png` | `assets/barracks/barracks_damaged.png` | 128×160 單張，與主體同 mask |
| 旗幟（靜態） | `barracks_banner.png` | `assets/barracks/barracks_banner.png` | 48×96 單張，杆底錨點 (8,88) |
| 旗幟（4 幀） | `barracks_banner_wave.png` | `assets/fx/barracks_banner.png` | 48×96 × 4 幀 loop，manifest `barracks_banner` |
| 解鎖光環 | `barracks_unlock.png` | `assets/fx/barracks_unlock.png` | 192×96 × 4 幀 loop，manifest `barracks_unlock` |

manifest effects：29 → **31**（新增 2 個 animated key）；靜態主體/受損態/旗幟不走 manifest，直接由 `barracks.gd` 載入。

## 2. 獨立複測（不採信生成方 QA_REPORT / manifest 自報）

腳本：`tools/verify_barracks_assets.py`（可重跑），原始數據 `design/barracks_assets_verify.json`。做法：逐幀等格切幀，逐幀重算色數/同色相鄰率/孤立像素/alpha 二值，以 `verify_p1_assets.py` 的 `BASE_RAMPS` + `EXTRA_RAMPS` + WINE + base tokens 重建 ALLOWED，加兵營新增 ally 8 階（主色 `#9EC9FF` 由 `scripts/barracks.gd` 的 `GUARD_TINT` 獨立核對）查越界；另查錨點、受損態 mask/裂縫、旗幟杆列固定/幀差/質心漂移、光環等角比例/中心透明/幀差。

| 素材 | 尺寸 | 色數（預算） | 同色相鄰率 | 孤立像素 | alpha | 越界色 |
|---|---|---|---|---|---|---|
| body | 128×160 | 27 (≤56) | 0.689 | 0.89% | 二值 | 0 |
| damaged | 128×160 | 28 (≤56) | 0.677 | 1.03% | 二值 | 0 |
| banner | 48×96 | 19 (≤24) | 0.617 | 4.11% | 二值 | 0 |
| banner_wave | 192×96 / 4 幀 | 19 (≤24) | 0.593 | 4.11% | 二值 | 0 |
| unlock | 768×96 / 4 幀 | 17 (≤40) | 0.685 | 3.68% | 二值 | 0 |

補充檢查（全 PASS）：
- body 腳底 (64,144) 與 banner 杆底 (8,88) 皆有不透明像素
- 受損態 alpha mask 與主體完全一致（各 6517 px），變化比例 22.34%（6–40% 門檻內），night 843→1175 / teal 0→163（裂縫/缺角可辨，非只換色），舊金均亮下降
- 旗幟杆列 x=0..10 四幀逐像素一致（錨點固定）；幀間最小差異 0.443，質心漂移 7.37px（≤8），寬高差 0%
- 解鎖環等角比 1.945（1.85–2.25），中心 (96,48) 周圍全透明，幀間最小差異 0.701，中心漂移 0px

**19/19 PASS，0 表外色，與生成方自報一致。**

### 複測踩坑（已修正）
初版腳本把解鎖環中心透明檢查寫成 `y=84:92`（誤把 192×96 幀中心當成 96×88），誤報 1 FAIL；經原始像素核實中心應為 (96,48)，修正坐標後全過。屬腳本座標錯誤，非素材問題。

## 3. 引擎內接入

改動的源文件：

| 檔案 | 改動 |
|---|---|
| `scripts/barracks.gd` | `_build_visual()` 的 Polygon2D 底座/屋頂/旗幟三件 → `Sprite2D`（body/damaged，offset 使 (64,144) 對齊 world 點）+ `AnimatedSprite2D`（旗幟 4 幀 loop，杆底 (8,88) 對齊 body (47,57)）；新增 `set_damaged(bool)` 換圖；`GUARD_TINT` / `configure()` / 補兵 / 信號 API 全不變 |
| `data/vfx/manifest.json` | 29 → 31 effects（新增 `barracks_banner` / `barracks_unlock`） |

**戰鬥數值、補兵倒數、容量、守軍升級邏輯零改動。**

## 4. 引擎驗證

```
[BAR] manifest effects=31 / 2 barracks key 註冊 / 4+4 幀 / unlock loop :: PASS
[BAR] body texture / 腳底錨點 offset(-64,-144) / 旗幟 offset(-25,-175) / 4 幀播放 :: PASS
[BAR] set_damaged 換圖+復原 / configure+補兵 alive=2 / reset 復原 :: PASS
[BAR] unlock effect play :: PASS
[BAR] === 結果: PASS=18 FAIL=0 ===
```

- 編譯檢查（`--headless --editor --quit`）：0 SCRIPT ERROR / Parse Error
- 主場景 headless 冒煙（`--quit-after 180`）：0 腳本錯誤（僅退出時 `3 resources still in use` 無害警告）
- 獨立素材複測：`tools/verify_barracks_assets.py` **19/19 PASS**（原始數據 `design/barracks_assets_verify.json`）

## 5. 回退

- 靜態新增檔（`assets/barracks/`、`assets/fx/barracks_*`）；邏輯僅改 `scripts/barracks.gd` + manifest 2 key。
- 回退時移除新增 PNG + manifest 2 key + 還原 `barracks.gd` 即可。

## 6. 已知邊界

- 目前引擎尚無兵營 HP / 受損事件，`set_damaged()` 為預留 API，待 M5 或守軍受損玩法接入時呼叫。
- 解鎖光環目前僅註冊與播放路徑就緒，實際觸發點待水晶樹解鎖事件對接（可選）。
- 實機手感/UI 項目依用戶要求往後，本報告只做頭像素材與引擎數值驗證，未做桌面實機操作。
