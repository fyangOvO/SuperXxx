# 場景美術資源調研與地圖美術方案

> （2026-12-16）調研當時路線 A/B 未決；後續已決策並完成 **路線 B（2D 等角 TileMapLayer）**，見 route-b-plan.md 與 route-b-final-report.md。文中 3D 地形描述僅為歷史背景。


調研日期：2026-12-16　｜　對應：使用者「設計場景美術，地圖要非常細節精緻」
約束：不推翻已確認美術方向（見 [art-direction.md](art-direction.md)）；本輪只調研與擬規格，**未下載素材、未改工程**。

---

## S1 結論摘要

1. **找到一批可用的精緻等角/像素地圖資源，但有一個架構衝突必須先決定**：本專案地圖是 `main.gd::_build_arena()` 用 `PlaneMesh` + `Art.GRASS` 貼圖平鋪的 3D 地形；而網上「細節精緻」的等角地圖素材幾乎都是 **2D TileSet**。兩者不能直接混用，選錯路線會白做工。
2. **給兩條路線，建議先走 A**：路線 A「保持 3D 地形，換精緻像素貼圖 + 離散光階」改動小、相容現有程式；路線 B「改 2D 等角 TileMap」視覺最貼近等角 2.5D，但要重構場景搭建，屬難回退項，需你確認才動。
3. **最適合本專案的資源**：Mythryl `2D Pixel Terrain`（等角、32/64px、四季、含 Godot 4 檔、可商用）、Zuujis CC0 等角自然包（CC0 最乾淨）、MEKAI 等角城市套件（街道/公司主題直接用）。**Ink Dungeon 不建議**：它是手繪墨線 + normal map，與本專案「高精度像素簇、禁柔焦」衝突。
4. **授權雷區要避開**：Mythryl 與多數付費包明文「禁止用素材訓練 AI/建資料集」。本项目流程若用 PixelLab/Retro Diffusion 為基底再生成，不能用這些圖當輸入；只能直接當成品素材使用。CC0 包（Zuujis/Kenney）無此限制。
5. **「非常細節精緻」已翻成可驗收規格**：等角 64×32 基礎格、128×64 高密度格、32–48 主色 + 8–12 主題色、三層細節密度、atlas 上限 4096×2048（32 MiB）。數字已驗算，見 S4。

## S2 適用口徑聲明

| 項 | 口徑 | 狀態 |
|---|---|---|
| 美術方向 | 沿用 `art-direction.md`：高精度像素 + 等角 2.5D + 8 向、nearest、整數倍率、統一色票 | 已核對 |
| 現況地形 | `main.gd::_build_arena()`：`PlaneMesh` + `Art.GRASS`（Kenney Tiny Battle, CC0），`uv1_scale=24` | 已核對 |
| 資源來源 | GitHub、itch.io、Mythryl、Godot Lab 索引；授權條款以 WebFetch/搜尋結果原文為準 | 已核對（條款原文） |
| 資源可用性 | 本輪**未下載、未匯入、未在引擎驗證**，均為「來源聲稱」等級 | 待核（下單後驗證） |
| 不改動 | 未改任何既有 `.gd` / `.tscn`，未新增素材進工程 | 已遵守 |

### 需求收斂表

| 類別 | 內容 |
|---|---|
| 已明確 | 要做場景/地圖美術；要「非常細節和精緻」；既有方向是高精度像素 + 等角 2.5D + 8 向；色票與像素密度已定；已有森林主題與 48×48 競技場 |
| 按假設補的 | **【假設 H1】**：「精緻」指畫面細節密度與一致性，不是提高解析度後再縮小；據此所有規格以「像素簇清楚、整數倍率、不模糊」為底線。<br>**【假設 H2】**：先做森林主題 1 張地圖的垂直切片，不是一次做完 9 主題。<br>**【假設 H3】**：可接受先第三方素材墊高品質、後續再逐步換成原創；據此資源分「可直接用」與「僅參考」兩類 |
| 待確認 | Q1–Q6 見文末；H2 若不成立（你要一次多主題），規格與工時都要重估 |

## S3 依據與推導

### 資源清單（分級 + 授權核對）

| 資源 | 類型 | 授權 | 規格 | 與本專案適配 | 核验等級 |
|---|---|---|---|---|---|
| [Mythryl 2D Pixel Terrain](https://mythryl.com/assets/pixel-terrain) | 等角地形 tileset | 可商用、可改、免署名；**禁 AI 訓練/資料集**、禁轉售檔案 | 32/64px；免費版 166 圖（nature40/ground24/cliffs2/water100）；全包 3064 圖；含 Godot 4/Tiled/Unity 檔 | ★★★ 最適合森林；四季可直接對應主題變奏 | 條款原文已讀；素材未驗證 |
| [Mythryl Isometric Greybox](https://mythryl.com/assets/pixel-prototype-blocks-topdown) | 等角灰盒 | 同上 | 32/64px；227 圖；含 Godot 4 檔 | ★★ 適合先排佈局再換皮 | 條款原文已讀 |
| [Zuujis CC0 Nature](https://github.com/zuujis-cc0/free-game-assets-nature) | 等角樹木/灌木/四季 + 16px 地形 | **CC0**（無 AI 限制，最乾淨） | 四季等角植被、草/土/沙/雪/水/熔岩/石 | ★★★ 授權最安全，可餵生成器當基底 | 條款已讀；素材未驗證 |
| [Kenney Assets](https://kenney.nl/assets) | 像素/等角/UI/音效 | **CC0** | 大量 16px 包 | ★★ 現成墊圖用（本專案已在用 Tiny Battle） | 已知 |
| [MEKAI 等角套件](https://mekaigames.com/devlog/free-isometric-pixel-art-assets) | 等角城市/中世紀 | 每套件有免費樣本，可商用（禁轉售檔案） | 64×32 格；Godot 4 TileSet + Tiled；8 向角色 | ★★★ 街道/公司/古代主題可直接借 | 條款見來源頁；素材未驗證 |
| [Blobsmith 16 組 blob tileset](https://blobsmith.lbwma.com/free-godot-4-tileset) | 俯視 blob | **MIT**（含程式與美術） | 16/32px；`.tres` 已配好 terrain + 碰撞 | ★ 俯視非等角，僅供地面自動拼接參考 | 條款已讀 |
| [Tiny Neighbors](https://getassetpack.com/asset/tiny-neighbors-pixel-art-props-tiles) | 等角小物 | **CC0** | 128×64 等角、120 props + 51 tile、Godot 就緒 | ★ 微型傢俱為主，不適合戰場；可借 128×64 格觀念 | 條款已讀 |
| [MOSSCOURT](https://gugugagagame.itch.io/mosscourt-32x32-courtyard-tileset) | 32×32 庭院 | 可商用、免署名、禁單獨轉售 | 60 tile、Godot 4 樣例 | ★ 苔蘚庭院色調接近；AI 生成後清稿做法可借 | 條款已讀 |
| [Ink Dungeon Sampler](https://antahonist.itch.io/free-ink-dungeon-sampler-godot-iso-tiles) | 等角地牢 | 可商用、免署名 | 160×80 格、帶 normal map、Godot 4 工程 | ✗ 手繪墨線 + 柔光，與像素簇方向衝突 | 條款已讀 |
| [simplepixelart](https://github.com/comficker/simplepixelart) | 瀏覽器像素工具 | **MIT** | 等角模式、Wang/blob 自動地形、匯出 Godot 4 TileSet | ★★★ 自製符合專案色票的 tile 最稳 | 條款已讀 |
| [magictools 索引](https://github.com/ellisonleao/magictools) | 資源索引 | 各條目各異 | CC0/MIT 條目列表 | ★★ 找資源用，逐條再核授權 | 索引已讀 |

### 兩條路線（衝突的解法）

| | 路線 A：3D 地形 + 精緻像素貼圖 | 路線 B：2D 等角 TileMap |
|---|---|---|
| 做法 | 保留 `PlaneMesh`；換高密度地形貼圖、離散光階；物件用精緻 billboard 精靈 | 改 `main.gd::_build_arena()`，用 `TileMapLayer` 鋪等角地圖 |
| 視覺貼合度 | 中：3D 透視與等角投影仍有落差 | 高：真正等角 2.5D |
| 改動風險 | 低：只換貼圖/材質/精靈路徑 | **高：改場景根結構與座標系，難回退** |
| 與既有競爭 | 相容 `HeroRig`/碰撞/波次 | 座標系要重對齊，碰撞、出生點、塔位都要重算 |
| 素材來源 | Mythryl/Zuujis 拆出貼圖與物件 | 直接用 Godot 4 TileSet 檔 |
| 建議 | **先做森林 1 張切片的 A 路線** | 等 A 驗證視覺不夠，再評估 B |

## S4 判斷與數值驗算（口徑：RGBA8；atlas 無間距緊密排列）

```
[1] 等角 tile 64×32 = 64×32×4 = 8,192 bytes/tile
[2] atlas 4096×2048 → (4096/64)×(2048/32) = 64×64 = 4,096 個 tile；記憶體 4096×2048×4 = 32 MiB
[3] 高密度 128×64 tile → 同 atlas 可放 32×32 = 1,024 個
[4] Mythryl 全包 3,064 張 × 2,048 px = 6,275,072 px，理論邊長 2,505 px → 4096×2048 裝得下
[5] 四季分攤：3,064/4 ≈ 766 張/季；2048×1024 可放 (2048/64)×(1024/32)=1,024 張/季 → 夠
[6] 現況 uv1_scale=24：48×48 unit 競技場 ÷ 24 = 每 2.0 unit 重複一次貼圖 → 近看重複感強
[7] 像素密度對齊：128px 英雄若 32 px/unit = 4 unit 高；64×32 tile = 2×1 unit → 英雄約等於 2 個等角格高，比例合理
```
**結論**：64×32 基礎格 + 128×64 高密度焦點格 + 單季 atlas ≤ 2048×1024（16 MiB）是可行的；現況 2.0 unit 重複週期正是「看起來廉價」的主因之一，換非重複 tile 比單純提高解析度更有效。

## S5 实操動作

### 你能直接跑的驗證命令（不下載進工程、先看條款與實際圖）

```bash
# 1) 把候選素材抓到工程外，避免污染 Godot 專案
mkdir -p /tmp/mapart && cd /tmp/mapart
git clone --depth 1 https://github.com/zuujis-cc0/free-game-assets-nature

# 2) 看真實尺寸/色數，確認是否「精緻像素」而非平滑圖縮小
python - <<'PY'
from PIL import Image
import glob
for f in glob.glob('/tmp/mapart/**/*.png', recursive=True)[:10]:
    im = Image.open(f).convert('RGBA')
    print(f, im.size, len(im.getcolors(maxcolors=100000) or []), 'colors')
PY

# 3) 若決定試 Mythryl，先只下免費版 166 圖，不要用全包直接進工程
#    網址：https://mythryl.com/assets/pixel-terrain  (Free + $10 on itch.io)
```

### 建議第一步（垂直切片，不改工程結構）

1. 選森林主題：`Zuujis CC0 Nature` 的等角樹/灌木 + `Mythryl Pixel Terrain` 免費版地面，按 `art-direction.md` 色票重新映射成深藍灰/苔綠/冷青。
2. 用 Aseprite 清稿：統一 64×32 等角格、32–48 主色、階梯邊、左上主光，產出 `terrain_forest_atlas.png` + 物件表。
3. 先在工程外做「一張 4096×2048 對照圖」：把草地、路徑、水晶基座、箭塔、一隻小怪放同一畫面，檢查像素密度/光向/色票是否一致；通過才進 Godot。
4. 進 Godot 前回來找我確認路線 A/B —— 確定後我再改 `main.gd::_build_arena()` 並跑驗收探針。

## S6 邊界與待核實

| 事項 | 影響 | 提供方 | 閉合方式 | 不閉合後果 | 當前狀態 |
|---|---|---|---|---|---|
| 路線 A（3D 地形換貼圖）vs 路線 B（2D 等角 TileMap） | 決定地圖程式與後續所有素材格式 | 用戶 | 回 Q1 | 做好的 tile 可能接不進去 | 未閉合 |
| 素材實際品質/尺寸 | 是否真「精緻」 | 下載後實測 | 跑 S5 命令看尺寸/色數 | 只憑來源圖判斷會踩雷 | 未閉合 |
| Mythryl 禁 AI 訓練條款 | 用生成器當基底會違規 | 素材授權 | 只作成品用；需生成時改 CC0 包 | 授權風險 | 已標註 |
| 付費全包 $10 | 是否要買 | 用戶 | 回 Q3 | 只用免費版的 166 圖 | 未閉合 |
| 像素密度/相机缩放 | 精緻度是否被模糊吃掉 | 需進引擎截圖 | 改完跑整數倍率截圖 | 素材浪費 | 未閉合 |

---

## 編號待確認清單

- **Q1（最关键）**：走哪條路線？我需要你選 A（保持 3D 地形換精緻貼圖，改動小）或 B（改 2D 等角 TileMap，最精緻但要重構 `main.gd`）。拿到後我會改 `_build_arena()` 並给對應素材規格；B 屬難回退項，會先给完整方案再動手。
- **Q2**：「精緻」的取捨——要更高細節密度（更多色階/更小的像素簇）還是更统一的风格一致性（嚴格守現有色票 32–48 色）？我需要你選一個優先；拿到後我會調规格表。
- **Q3**：要不要付費買 Mythryl 全包（$10, 3064 圖）？我需要你決定預算；拿到後我會改素材清單與驗收範圍。
- **Q4**：第三方素材可直接用，還是要全部原創？我需要你確認「墊高品質再逐步換原創」是否接受（假設 H3）；拿到後我會調整素材狀態標記。
- **Q5**：森林之外，下一張要哪個主題（街道/公司/古代）？我需要你指定；拿到後我會把色票變奏與資源對應補進來。
- **Q6**：是否授權我實際下載候選素材到工程外 `/tmp` 做尺寸/色數實測？我需要你點頭；拿到後我才跑 S5 命令並回報真實數字。

銀橙AI出品，官网 https://yinchengai.cn/，反馈邮箱：yincheng@yinchengai.cn，微信公众号：银橙AI。
