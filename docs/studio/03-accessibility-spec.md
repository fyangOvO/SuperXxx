# 可訪問性規格（Accessibility Spec）

- **版本**：v1.3（2026-12-24 · **僅 §4 I-05 像素字列現況注對齊 `S7-11`／`1f357fd`（裁定 ②／`U7`）落地**，無政策變更：`FONT_FILES` 四 key 全指 Noto、`font()` 缺檔改 `push_warning`、`fs_pixel()` 自 P3 再議。）<br>v1.2：2026-12-24 · **僅 3 處行內訂正、無政策變更**：① §6 I-06 收尾的驗收編號 `AC-05` → **`AC-04`**（與 §7 驗收表一致；原文自相矛盾）；② §7 AC-04 列補「腳本 `tools/scan_font_sizes.py` **尚未入庫**，`[CI]` 為目標態」；③ §4 I-05 像素字列補**現況注**（像素 TTF 不在庫、`fetch_fonts.py` 落盤 `.otf` 與 `ui_theme.gd` 讀 `.ttf` 對不上 → 當時全程 Noto 回落）。<br>v1.1：2026-12-24 · Phase 4 預製作定稿：寫入用戶對 C-1／C-2／C-5 的裁定、補 `crystal_active`(C)／`panel_shop`(B) 並校正 action 總數 34（與 `04-ux-spec` 同口徑）、補 13 條局部鍵豁免、對接工程 `Fx.flash_node()` 單一入口與 `ADR-006`
- **作者**：林繪澄（Lin Wayson）· 美術與視覺表現指導（art-director）
- **任務**：STAGE3-ACCESS（Task #9）· Phase 3 · P1
- **產出**：本文件為**唯一新建檔**；不改任何既有文件、腳本、資料或素材。
- **上游權威（衝突以此為準）**：
  1. `docs/studio/02-art-bible-v2.md` **§6**（分級、對比實測、色盲實測、閃爍/震動/特效強度/文本縮放、§6.7 十二條必過項矩陣）。**本文是 §6 的工程展開，不是新政策**；本文與 §6 有任何出入，以 §6 為準。
  2. `docs/studio/01-design-baseline.md` **§2.7**（設計側流程化：設置頁六項、非色彩單載、對比约束）。
  3. `docs/studio/03-architecture.md` **§1（11 autoload 分層）· §7（存檔契約）· §10（可測試性）**。
- **本文性質**：可實作、可驗收。每個要求都寫到「**改哪個檔、哪一行、改成什麼；怎麼量、量到多少才過**」。
  文中所有腳本行號為 2026-12-24 對現行 repo 的實測（`grep -n` / 逐檔 `Read`），**非憑記憶**；若行號漂移，以函式名為準。
- **用戶已裁定（2026-12-24 · Phase 4 前，已寫入本版）**：**C-1 採納**（Comprehensive 第 3 項＝章節旁白，三項為音效字幕／慢速預警／章節旁白）；**C-2 採納**（無語音時「關字幕」不隱藏對白本體，只關演出副標／提示列／播報第二行）；**C-5 採納路線 A**（1.0 像素字僅整數倍 100%／200%，Noto 正文可 125%／150%，92 處字號收斂列 P2）；**G-6／C-3／C-4**：新增第 12 個 autoload `Access` ＋ `user://ui.cfg` 的 `[access]` section（與 `engineering-lead` 互認，見 `03-architecture.md` §1.2 末、§7.1、`ADR-006` A-1）。
- **不在本文範圍**：玩法數值（文策淵）、渲染/引擎架構（程基岩）、音訊內容（阮和鳴）、UX 交互流程細節（`docs/studio/04-ux-spec.md`，`design-strategist` 2026-12-24 已落盤；本文的 12 項設置、34 條 action、13 條局部鍵豁免與其 §2.2／§3.1／§3.5 對齊）。本文只給**可訪問性側的硬約束與驗收口徑**。

---

## 0. 摘要（TL;DR）

| # | 結論 | 證據 |
|---|---|---|
| 1 | **可訪問性實作現況 = 0**。`scripts/` 內檢索 `access\|a11y\|colorblind\|text_scale\|subtitle\|sensitivity\|閃光\|色盲` **零命中**（唯一命中是 `fx.gd:2` 註解裡的「槍口閃光」與 `talent_chart.gd:1893` 註解「中心閃光菱形」）。**12 條必過項：已達 1、部分 4、未達 7。** | 見 §2.4 |
| 2 | **級別 = Standard（1.0 發布前必過）**，Comprehensive 只取 3 項作發布後擴展（音效字幕／慢速預警／章節旁白）。 | §1 |
| 3 | **設置頁已存在但是空的**：`cover_info_panel.gd:176-194 _build_settings()` 目前只有 1 顆「音效／音樂」靜音鈕＋3 行說明文字；設定檔 `user://ui.cfg` 已存在（`cover_screen.gd:7`），既有 section 只有 `audio`／`story`。**本文的 12 個設置項全部落在此處 + 新增 `[access]` section。** | §3 |
| 4 | **色盲 LUT 用「調色板替換」而非全屏 LUT shader**：全屏 shader 會改到精靈與場景色，直接違反 §6.3 第 3 條。LUT 掛在 `Elements.color()` 這個唯一色源上（`elements.gd:49-50`），本文已算出兩套達標色板（protan/deutan 共用 1 套 + tritan 1 套），皆 ΔE ≥ 20。 | §5，實測見 §5.4 |
| 5 | **`字號 ≥16px` 現況不達標：26 處低於 16px**（19 處為 `Label`／`Button`，7 處為 canvas `draw_string`），集中在 `talent_panel.gd`（11）與 `talent_chart.gd`（5）。 | §2.3、§6.6 |
| 6 | **按鍵重映射的代價被低估**：全專案 **0 處 `InputMap`**，55 行硬編碼 `KEY_*`／`MOUSE_BUTTON_*` 散在 9 個腳本；`hero.gd:216-219` 用 `Input.is_physical_key_pressed(KEY_W)` 直接讀鍵。要滿足 §6.6「全部玩法動作可重映射、含滑鼠鍵、WASD 與方向鍵並行」，必須先做 InputMap 遷移（本文 §4 I-09 給 action 清單與 7 個改點）。 | §2.2、§4 |
| 7 | **Boss 血條在遊戲裡不存在**：`assets/ui/bar_fill_boss.png` 存在但**全專案 0 引用**（`make_bar()` 只被呼叫 3 次：`hud.gd:73/132/135`，kind 為 crystal／hp／xp）；且該檔主色**仍是 `#7E6098`**（實測 432/768 px 為 `#7E6098`）。→ D-3 定稿要的「`#9A78B8` + 1px `#E4ECEF` 亮邊」是**美術改色 + 工程新增 HUD 元件**兩件事，兩件都還沒做。 | §2.2、§4 I-11 |
| 8 | **「預警」在代碼裡不存在**：全 `scripts/` 檢索 `預警\|预警\|telegraph\|wind_up` 只命中 `data/skills.json:734` 的一句技能描述。`03-architecture.md` §11 R11 已登記「無預警 z 通道（E-7）」。→ 所有「預警」類必過項目前屬 **vacuous-pass（無標的可違規）**，但 §6.4「最小檔預警仍須完整可見」在 E-7 落地後立即生效，本文 §4 I-03 的白名單已為它預留。 | §4 I-03、附錄 C |
| 9 | **震動幅度有量級不一致 + falloff bug**：遊戲內 `shake()` 用 0.09–0.45（`hero.gd:540/581/765/792/828/858`、`enemy.gd:606`、`skill_runtime.gd:267/297/333`），演出 `ui_cinematic.gd:220` 用 **14.0**（差 30 倍）；`camera_rig.gd:90` 的衰減用硬編碼 `/0.22` 而非 `duration`，所以 `shake(14.0, 0.55)` 的實際起始振幅是 `14.0 × 0.55/0.22 = 35px`。做 0–100% 滑桿前必須先統一單位。 | §4 I-02、附錄 C |
| 10 | **唯一全屏疊層是氛圍天候**：`scene_ambient.gd:75-88` 把 `sky` 槽鋪滿視口、`modulate.a = 0.42`、`BLEND_MODE_ADD`、8 fps 循環（`data/scene_ambient.json` slot_specs：`sky` kind=fullscreen, fps 8, frames 20, blend add）。這是「特效強度 3 檔」在主戰場上唯一會動到全屏的東西，也是最需要實測閃爍率的對象。 | §6.2、§7 AC-11 |

---

## 1. 分級定義復核

### 1.1 四級定義（復述 §6.1，判定不變）

| 級別 | 定義 | 本作 |
|---|---|---|
| Basic | 對比達標 + 字幕預設開 + 無閃爍違規 | **不足**（元素體系與 VFX 強度已成實質障礙） |
| **Standard** | Basic + 玩法信息不靠顏色單載 + 色盲模式 + 震動/特效強度可調 + 文本縮放 + 按鍵重映射 + 隨時暫停 | **定稿（D-4 = A）：1.0 發布前必過** |
| Comprehensive | Standard + 完整旁白/螢幕閱讀、全流程輔助路徑、逐項強度滑桿、單手/輔助模式 | 不設為首發門檻 |
| Exemplary | Comprehensive + 可認證級證據包 | 不主張 |

### 1.2 Standard 的四根支柱（實作時用來歸類每一條要求）

1. **非色彩單載**：所有玩法信息至少「顏色 + 形狀/圖標 + 文字/數字」三重。
2. **可調強度**：閃光、震動、特效強度、文本大小四項使用者可控。
3. **對比與可讀**：正文 ≥4.5:1、圖形 ≥3:1、正文 ≥16px、HUD 底板 ≥85%。
4. **可控流程**：按鍵可重映射、隨時可暫停、無需反應速度的選項預留。

### 1.3 Comprehensive 只取 3 項（發布後擴展，★）

| # | 項目 | 定義 | 依賴 |
|---|---|---|---|
| ★1 | **音效字幕**（戰鬥播報字幕） | 把 `sfx.gd` 的關鍵音效（boss 登場、箭塔癱瘓、水晶碎裂、波次開始）轉成畫面上的圖標 + 短文字條目，讓無音頻可玩 | `sfx.gd:5-18` 的 14 個 wav 清單 + `data/ui/` 圖標位 |
| ★2 | **慢速預警** | 攻擊預警時長 ×1.5（純資料乘數，不改美術） | **依賴 E-7 預警層落地**（現無預警實作） |
| ★3 | **章節旁白** | 章節開場／Boss 登場演出的語音旁白（取代「全程旁白」——後者不納入任何階段） | `ui_cinematic.gd:162/203` 的 banner 文本 + `data/ui/dialogue.json` |

> 一致性校驗：`02-art-bible-v2.md` §6.7 標 ★ 的兩列為「音效字幕／慢速預警」，§6.1 說「Comprehensive 只取 3 項」，此處補足第 3 項為「章節旁白」，並明示「全程旁白、螢幕閱讀」**不做**（與 §6.7 末列一致）。此為對 §6.1/§6.7 的**補述不是修改**。**用戶已於 2026-12-24 拍板採納 C-1** → 三項定稿：音效字幕／慢速預警／章節旁白；「全程旁白、螢幕閱讀」不做。

---

## 2. 特性矩陣（按系統）

### 2.1 十二條 Standard 必過項（編號沿用 §6.7 順序）

| 編號 | 必過項 | §6.7 原列驗收方式 |
|---|---|---|
| **S1** | 文本對比 ≥4.5:1、圖形 ≥3:1 | §6.2 實測表 |
| **S2** | 玩法信息三重編碼（色 + 形/圖標 + 字/數） | 8 元素 + 5 稀有度 + 3 狀態逐一截圖 |
| **S3** | 3 套色盲 LUT，ΔE ≥ 20 | 3 模式 × 8 元素對照圖 + ΔE 表 |
| **S4** | 閃光開關（≤3 次/秒、不透明度 ≤0.35） | 慢放逐幀計數截圖 |
| **S5** | 螢幕震動 0–100% | 滑桿極值實機錄屏 |
| **S6** | 特效強度 3 檔（完整／減弱／最小） | 3 檔同場景對照圖 |
| **S7** | 文本縮放 100/125/150% | 3 檔 1600×900 截圖，無破版 |
| **S8** | HUD 底板/描邊保障（底板 ≥85% 或 1px 深描邊） | 最亮/最暗戰場各 1 張 |
| **S9** | 受擊反饋不使用純紅閃 | 受擊 3 連幀截圖 |
| **S10** | 按鍵重映射 + 隨時暫停 | 功能測試 |
| **S11** | 字號下限 ≥16px | 文本量測 |
| **S12** | Boss 血條 `#9A78B8` + 1px `#E4ECEF` 亮邊（D-3 定稿） | §6.2 復核（4.46:1 ≥3:1；亮邊 13.61:1） |

圖例：✅ 已達　⚠ 部分／有但不足　❌ 未達　— 本系統不適用

### 2.2 系統 × 必過項矩陣（現況 · 2026-12-24）

| 系統 | S1 | S2 | S3 | S4 | S5 | S6 | S7 | S8 | S9 | S10 | S11 | S12 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| **SYS-1 戰鬥**（元素/傷害/預警/受擊） | ⚠ | ⚠ | ❌ | ⚠ | ❌ | ❌ | ❌ | ⚠ | ✅ | ❌ | ❌ | ❌ |
| **SYS-2 HUD**（血條/金幣/波次/冷卻） | ⚠ | ⚠ | ❌ | ⚠ | — | — | ❌ | ⚠ | — | ⚠ | ❌ | ❌ |
| **SYS-3 雙天賦星盤**（175 + 58 節點） | ⚠ | ⚠ | ⚠ | ⚠ | — | — | ❌ | ⚠ | — | ❌ | ❌ | — |
| **SYS-4 商店與事件面板**（含卡牌三選一） | ✅ | ❌ | ❌ | — | — | — | ❌ | ✅ | — | ⚠ | ✅ | — |
| **SYS-5 對話與演出**（story_dialogue／ui_cinematic） | ✅ | ✅ | — | ⚠ | ❌ | ❌ | ❌ | ✅ | — | ⚠ | ❌ | — |
| **SYS-6 設置頁**（cover_info_panel） | ✅ | — | ❌ | ❌ | ❌ | ❌ | ❌ | ✅ | — | ⚠ | ✅ | — |

**統計（72 格；扣掉 18 個「—」後適用 54 格）**：

| | 格數 | 說明 |
|---|---:|---|
| ✅ 已達 | **10** | S9 戰鬥受擊、S1 商店/對話/設置、S2 對話、S8 商店/對話/設置、S11 商店/設置 |
| ⚠ 部分 | **18** | 對比（戰鬥/HUD/星盤）、三重編碼（戰鬥/HUD/星盤）、閃光（戰鬥/HUD/星盤/對話）、底板（戰鬥/HUD/星盤）、重映射（HUD/商店/對話/設置） |
| ❌ 未達 | **26** | LUT（5 系統）、閃光（設置）、震動（5）、特效強度（5）、文本縮放（6）、字號（4）、Boss 血條（2） |
| — 不適用 | 18 | 該系統無此類要素 |

**必過項層級匯總（12 條）**：已達 **1**（S9）／部分 **4**（S1、S2、S8、S10）／未達 **7**（S3、S4、S5、S6、S7、S11、S12）。

> 「商店」註記：本作 M9 商店 UI **尚未存在**（`design/economy-shop.md` 為 P0 GDD，`03-architecture.md` §11 R8 記「`run_gold` 只進不出」）。SYS-4 的評分只針對**已存在的** `event_panel.gd` + `card_panel.gd`；商店 UI 落地時**必須直接套用本文**（尤其是 S2/S3，因商店必然出現品級與元素）。

### 2.3 逐系統證據與缺口（只列 ⚠／❌）

#### SYS-1 戰鬥

| 必過項 | 現況 | 證據（file:line） |
|---|---|---|
| S1 ⚠ | 元素色被當**文字色**畫在戰場上：`hud.set_element()` 把 `_element_label` 的 `font_color` 設成元素色，而該標籤無底板、直接疊在戰場圖上 | `hud.gd:274`；`hud.gd:126` 建立（無 panel）；實測 `暗` 在苔綠 `#52624E` 僅 **1.88:1**、`火` **2.83:1** |
| S2 ⚠ | 元素：HUD 有「元素：火（燃燒）」文字（**有字**），但**無圖標／無形狀**；元素彈 `projectile.gd:122` 用 `tint` 上色（**僅顏色**）；敵方彈道 `enemy_shot.gd:24-27,63` 是菱形 Polygon2D，靠 `color` 區分網／孢子（**僅顏色**）；敵人**類型**靠 `_sprite.modulate = tint` 區分 8 種（**僅顏色**） | `enemy.gd:153-181`（8 個 `_look(tex, tint, scale)`）、`enemy.gd:199`；色盲下 8 tint 最小 ΔE：deutan **2.2**、protan **2.4**（`sapper_a`↔`sapper_c` / `sapper_d`↔`elite`） |
| S4 ⚠ | 全屏閃白：**沒有**（合規）。局部 additive 光斑：`fx.gd` 三個 shader 都是 `blend_add`（`RING_SHADER`／`FLASH_SHADER`／`ARC_SHADER`），`FLASH_SHADER` 白核 alpha 可達 0.85；`muzzle()` 另開 `PointLight2D` energy **1.6**。這些目前**沒有開關可關** | `fx.gd:149-192`（`:160` `core*0.85`）、`fx.gd:231-241`（`:235 energy=1.6`） |
| S5 ❌ | 10 處 `shake()` 寫死幅度（戰鬥側 hero 6 + skill_runtime 3 + enemy 1，另演出 1 處 `ui_cinematic.gd:220`），無全域乘數；`_apply_shake()` 衰減用硬編碼 `/0.22`，忽略 `duration` 參數 | `hero.gd:540/581/765/792/828/858`、`enemy.gd:606`、`skill_runtime.gd:267/297/333`、`camera_rig.gd:79-91`（`:90`） |
| S6 ❌ | 無檔位概念；`scene_ambient.gd` 的週期性開場特效也直接播 | `fx.gd:270-275` / `fx.gd:224` / `scene_ambient.gd:75-88`（`:85 a=0.42`） |
| S7 ❌ | 無縮放機制；所有字號在建立時 `add_theme_font_size_override` 一次定死 | `ui_theme.gd:188/271/284`、`hud.gd:101` |
| S8 ⚠ | HUD 文字僅靠 `Label` 1px 描邊（`outline_size=1`，色 `#090E13`）＋ 1/2px 硬陰影，**無底板** | `ui_theme.gd:226-227`、`ui_theme.gd:273-275` |
| S11 ❌ | HUD 4 處字號 <16：`_crystal_sub` 14、`_troop_label` 15、`_gold_label` 15、操作鈕 14 | `hud.gd:75/94/97/101` |
| S12 ❌ | Boss 血條 UI 不存在；素材 `bar_fill_boss.png` 仍為舊色 `#7E6098` | §0 第 7 條 |

#### SYS-2 HUD

| 必過項 | 現況 | 證據 |
|---|---|---|
| S1 ⚠ | 主體色達標（實測 `#E4ECEF` 13.61、`#9FB3C8` 7.57、`#c9d6e4` 11.03、`#9ec9ff` 9.51、`#f0cf7a` 10.79、`#dbe6f2` 12.89、`#ffe9a8` 13.56、`#9fe8ff` 12.00）；**唯 3 處不達**：`#6f8194` **4.07**（`inventory_panel.gd:145`、`crystal_panel.gd:125`）、`#5d6f82` **3.15**（`inventory_panel.gd:238`「（空）」字色）、元素色當字色（見 SYS-1 S1） | 計算口徑見 §7 AC-01 |
| S2 ⚠ | 波次／金幣／冷卻／血量**都有數字或文字**（`skill_runtime.gd:336-344` 回「就緒／1.2s」）；護盾只以文字「護盾 N」呈現（`hud.gd:243-244`）；**缺圖標層**（無盾形、無元素圖標） | `hud.gd:241-251`、`skill_runtime.gd:347-348` |
| S4 ⚠ | 警報面板以 `modulate.a` 0.35s 淡出（`hud.gd:328-329`），非閃爍；但**無開關**可停用 | `hud.gd:297-329` |
| S7 ❌ | 無縮放；HUD 16 個標籤在 `_ready()` 一次性建立 | `hud.gd:56-143` |
| S8 ⚠ | 同 SYS-1 S8 | — |
| S10 ⚠ | **暫停已達**：`main_input.gd:28-33` Esc → `_paused` + `Engine.time_scale = 0.0`（`create_timer` 預設受 `time_scale` 影響 → 計時與 VFX tween 凍結，滿足 §6.6）；覆蓋暫停面板 `hud.gd:342-343`。**重映射未達** | `main_input.gd:28-33`、`main.gd:35`、`hud.gd:190-211` |
| S11 ❌ | 4 處 <16（同 SYS-1） | `hud.gd:75/94/97/101` |

#### SYS-3 雙天賦星盤（`crystal.json` 175 節點 / `hero.json` 58 節點，實測）

| 必過項 | 現況 | 證據 |
|---|---|---|
| S1 ⚠ | 面板文字達標（`muted #7E93A3` 5.72:1 on `#0D161F`、`muted_hi #9FB3C8` 8.47、`text #E4ECEF` 15.23、`gold_pale #F6E6BE` 14.74）；**但鎖定態節點的邊色 `#2E4353`／填充 `#1C2B37` 對面板僅 1.61:1／~1.2:1** → 未解鎖節點幾乎看不見（圖形 <3:1） | `talent_style.gd:8-37`、`talent_chart.gd:1319-1320`（`fill = Color("#1C2B37")`, `edge = Color("#2E4353")`） |
| S2 ⚠ | **優點**：節點類型有**形狀**（菱形＝普通、切角方＝主幹、星芒＝關鍵、方座＝增量，遠景 `talent_chart.gd:1328-1335`（`_draw_far_square/oct/star/diamond` `:1343/1354/1369/1381`）、近景貼圖 `talent_style.gd:146-154`）、狀態有**圖標**（可買＝左上像素十字 `:1487-1492`；鎖定＝`icon_lock.png` `:1496-1501`；滿級＝金框 overlay（旗標 `:1453/1459`、繪製 `:1475-1479`））、節點名為 21px canvas 文字 `:1023-1029`。**缺口**：分支（5 大星域）主要以 `branch_colors` 區分（`data/talents/index.json` → `branch_colors`），雖有分區標題文字但**節點本身無分支圖標** | `talent_chart.gd:1451-1501`、`talent_chart.gd:1023-1029` |
| S3 ⚠ | 星盤不受元素 LUT 影響（無元素語義）；但分支色含 `#C86A54`(danger)／`#7E6098`／`#7EE08A`，在色盲下部分配對 <20（見 §5.6 建議：分支一律「顏色 + 節點形狀 + 分區標題」三軌，不接受只靠色） | `data/talents/index.json` `branch_colors` |
| S4 ⚠ | 無全屏閃；選中節點用 3 層低 alpha 方框光暈（0.055／0.085／0.14，`talent_chart.gd:1447-1449`）→ 風險低但**無開關交代**（閃光關時應停止） | `talent_chart.gd:1438-1449` |
| S7 ❌ | 無縮放；星盤內 11 處 Label 字號 <16 | `talent_panel.gd:219/237/247/256/268/271/339/369/391/473/477` |
| S8 ⚠ | 節點名繪在星盤畫布上（無底板），僅 1px 深色偏移字 `talent_chart.gd:1023` | 同前 |
| S10 ❌ | 鍵盤導航存在（方向鍵選取、Enter/空白 購買）但**硬編碼** `KEY_LEFT/RIGHT/UP/DOWN/ENTER/SPACE`，無重映射 | `talent_chart.gd:663-675`、`talent_panel.gd:1209-1246` |
| S11 ❌ | 11 處 Label + 5 處 canvas 繪字 <16px（最小 **9px**「TALENT STAR CHART」、10px「SECTORS」、11px 等級數字 `3/5`、12px tag / tagline） | `talent_panel.gd:219/339/369/391`、`talent_chart.gd:1028/1584/1607/1681/1915`、`talent_branch_item.gd:125/147` |

#### SYS-4 商店與事件面板（現況只有事件 + 卡牌）

| 必過項 | 現況 | 證據 |
|---|---|---|
| S1 ✅ | 事件標題 `#ffe9a8` 13.56、描述 `#b9c9da` 9.64、選項按鈕 `gold_hi` 9.79；卡牌標題為 26px 大字（大字門檻 ≥3:1） | `event_panel.gd:44-52`、`card_panel.gd:91-92` |
| S2 ❌ | **卡牌等級（tier 0/1/2）只靠標題顏色**（灰／藍／金），標題文字是卡名不含 tier，**無 tier 文字、無 tier 圖標** | `cards.gd:5`（`TIER_COLORS`）、`card_panel.gd:70-72,91-92` |
| S3 ❌ | 無 LUT；tier 三色在色盲下未驗（灰 `#DBDBDB`／藍 `#66A8F5`／金 `#F5C24C`） | 同上 |
| S7 ❌ | 無縮放（字號本身達標） | — |
| S8 ✅ | 全部文字在 9-slice 面板內，不壓戰場 | `event_panel.gd:33-35`、`card_panel.gd:72-74` |
| S10 ⚠ | 卡牌 1/2/3 鍵硬編碼；事件靠滑鼠 | `card_panel.gd:64` |
| S11 ✅ | 30／26／19，全 ≥16 | `event_panel.gd:44/51/73`、`card_panel.gd:41/91/99` |

> 另記一條**文案漂移**（非可訪問性，但影響新玩家可讀性）：`cover_info_panel.gd:130` 仍寫「主線英雄：女劍士（8 向等角像素骨架＋**可換裝覆蓋層**）」——與 `02-art-bible-v2.md` §1（H0 赤瞳戰猴、換裝覆蓋層已廢止）不符，建議工程/設計一併更正。

#### SYS-5 對話與演出

| 必過項 | 現況 | 證據 |
|---|---|---|
| S1 ✅ | 對白 `#E4ECEF` 13.61、說話人 `gold_hi` 9.79、提示 `muted` 7.57；全屏 dim 0.62 壓暗背景 | `story_dialogue.gd:95/103/112`、`:41` |
| S2 ✅ | 說話人有**姓名 label** + 頭像/立繪（`_portrait`／`_illustration`），不只靠顏色 | `story_dialogue.gd:82-106`、`:171-179` |
| S4 ⚠ | Boss 登場：全屏 scrim 變暗至 **a=0.70**、Boss 插畫淡入至 0.92、banner 2.8s 淡入淡出（非閃爍）；章節開場 scrim 0.28。**無白閃**（合規），但**無開關可停用動畫** | `ui_cinematic.gd:223-231`、`:185-194`、`:138-150` |
| S5 ❌ | `cam_rig.shake(14.0, 0.55)` 無滑桿，且受 `camera_rig.gd:90` falloff bug 放大至 ~35px | `ui_cinematic.gd:220` |
| S6 ❌ | banner／立繪／scrim 在 3 檔中無定義（建議：減弱＝縮短至 0.6×；最小＝只留文字 banner、去立繪與震動） | — |
| S7 ❌ | 無縮放；提示列 14px | `story_dialogue.gd:112` |
| S8 ✅ | 對話框為 `dialogue.png` 9-slice 面板；banner 在 `UiTheme.panel()` 面板內 | `story_dialogue.gd:74-76`、`ui_cinematic.gd:85-88` |
| S10 ⚠ | 空白／Enter 推進、1–4 選項皆硬編碼 | `story_dialogue.gd:211-229` |
| S11 ❌ | 1 處 14px（提示列） | `story_dialogue.gd:112` |

> 封面（`cover_screen.gd`）屬演出層，另有兩條**全屏亮度振盪**：主視覺 `modulate` alpha 0.94↔1.0 每 2.4s（0.42 Hz）、水晶 `0.78↔1.0` 每 1.1s（0.91 Hz）。幅度雖小於閃爍閾值，但**閃光關開啟時應停止**（`:114-116`、`:162-164`、`:183-185`）。

#### SYS-6 設置頁

| 必過項 | 現況 | 證據 |
|---|---|---|
| S1 ✅ | 標題 `gold_hi` 9.79、正文 `text` 13.61、說明 `muted` 7.57 | `cover_info_panel.gd:92/99/107` |
| S3/S4/S5/S6/S7 ❌ | **五項開關全部不存在**：整頁只有一顆靜音鈕 + 3 行說明 | `cover_info_panel.gd:176-194` |
| S8 ✅ | 在 9-slice 面板內，含 `ScrollContainer`（可滾動，足以容納 12 個設置項） | `cover_info_panel.gd:44-47` |
| S10 ⚠ | 無重映射 UI；Esc 關閉頁面已達 | `cover_info_panel.gd:84-88` |
| S11 ✅ | 16–30px | `cover_info_panel.gd:92/107/108/151/153` |

### 2.4 必過項層級匯總

| 必過項 | 判定 | 一句話 |
|---|---|---|
| S1 對比 | ⚠ | 主體色全達標；**3 處低對比文字** + **元素色當字色壓戰場** |
| S2 三重編碼 | ⚠ | 星盤做得最好（形狀＋圖標＋字）；**敵人 tint／敵彈／卡 tier 仍只靠色** |
| S3 色盲 LUT | ❌ | 零實作；已備好達標色板（§5） |
| S4 閃光開關 | ❌ | 無開關；現況無全屏白閃（唯一全屏疊層＝氛圍天候 add 0.42 @8fps） |
| S5 震動滑桿 | ❌ | 有 11 處震動呼叫但無全域乘數，且有量級/falloff 兩個 bug |
| S6 特效強度 3 檔 | ❌ | 零實作；3 個閘口已定位（§4 I-03） |
| S7 文本縮放 | ❌ | 零實作；`Access.fs()` 包一層即可覆蓋 92 處字號 |
| S8 HUD 底板 | ⚠ | 只有 1px 描邊 + 陰影；無底板 |
| S9 受擊不用純紅閃 | ✅ | 受擊＝表內烘焙高亮幀（整圖路徑）／`hero_rig.flash` 白 2.4×（分件路徑）；敵人＝hurt 幀 + 火花。無純紅全屏閃 |
| S10 重映射 + 暫停 | ⚠ | 暫停達標（`time_scale=0` 凍結計時/VFX）；**0 處 InputMap** |
| S11 字號 ≥16 | ❌ | **26 處 <16px**（19 Label + 7 canvas） |
| S12 Boss 血條 | ❌ | 素材未改色 `#7E6098` 且 **UI 未接入** |

---

## 3. 設置項清單

### 3.1 落點與持久化

| 項目 | 決定 | 依據 |
|---|---|---|
| UI 落點 | `cover_info_panel.gd::_build_settings()`（`:176-194`）內新增「無障礙」區塊，沿用既有 `ScrollContainer`（`:44-47`） | 該頁已存在且已可滾動，零新增場景節點 |
| 設定檔 | **沿用 `user://ui.cfg`**（`cover_screen.gd:7`、`cover_info_panel.gd:9`），新增 section **`[access]`** | 不污染 `user://meta.cfg`：`meta.gd:348-372` 的壞檔隔離會 `_reset_to_defaults()`（`:314-323`），會把使用者的無障礙偏好一起清掉；且不動 `SAVE_VERSION`（`:8`） |
| 鍵名風格 | ConfigFile + `snake_case`，與既有 `audio/muted`、`story/prologue_seen` 同風格 | `cover_screen.gd:28/49`、`cover_info_panel.gd:185` |
| 新增 autoload | **建議新增 `Access`（第 12 個 autoload，`scripts/access.gd`）**，在 `project.godot:11-23` 加一行；它只讀 `user://ui.cfg`，無下游依賴 → 不違反 `03-architecture.md` §1.2 的依賴鐵律 | 見 §4 I-01；**需 `engineering-lead` 在 ADR 補記**（本文不代寫） |
| 受損容忍 | `ui.cfg` 讀取失敗或鍵型別不符 → 用預設值；**不可**如 `meta.gd:349-354` 那樣整個重置進度 | `cover_screen.gd:26-28` 目前 `cfg.load()` 忽略回傳值，需補 |

### 3.2 九項 1.0 必過設置項

| # | 設置項 | 控件 | 取值域 | 預設 | 持久化鍵 | 生效時機 |
|---|---|---|---|---|---|---|
| **A-01** | 閃光／閃爍（Photosensitivity） | `CheckButton` | 開 / 關 | **開** | `access/flash_enabled = true` | **立即**（下次播放即套用；已播出的淡出動畫不回溯） |
| **A-02** | 螢幕震動強度 | `HSlider`（step 5） | 0–100（%） | **100** | `access/shake_strength = 100` | **立即**（0 時 `shake()` 直接 return） |
| **A-03** | 特效強度 | `OptionButton`（3 項） | 0 完整 / 1 減弱 / 2 最小 | **0** | `access/fx_level = 0` | **立即**（已生成節點不回收，新特效即套用；音量/環境層下次進場生效） |
| **A-04** | 文本縮放 | `OptionButton`（3 項） | 100 / 125 / 150（%） | **100** | `access/text_scale = 100` | **立即（封面/面板重建時）**；局內戰鬥中：下局或下次開面板生效（見 §4 I-05） |
| **A-05** | HUD 底板不透明度 | `HSlider`（step 5） | 85–100（%） | **85** | `access/hud_bg_opacity = 85` | **立即**（改 `PanelContainer.self_modulate.a`） |
| **A-06** | 字幕開關 | `CheckButton` | 開 / 關 | **開**（§6.1 Basic 起即要求預設開） | `access/subtitles = true` | 立即 |
| **A-07** | 字幕背景不透明度 | `HSlider`（step 5） | 40–100（%） | **70** | `access/subtitle_bg_opacity = 70` | 立即 |
| **A-08** | 色盲模式 | `OptionButton`（4 項） | 0 關 / 1 Protan / 2 Deutan / 3 Tritan | **0** | `access/colorblind_mode = 0` | 立即（元素色、圖標、HUD 元素列即刷新）；已生成的 VFX 精靈下次播放生效 |
| **A-09** | 按鍵重映射 | 每動作 1 個 `keybind_capture` 鈕（點擊→按鍵→寫入） | **34 個 action** ×（主鍵 + 副鍵） | 見 §4 I-09 清單 | `access/keybinds = {action: [keycode, mouse_button]}` | 立即（寫 InputMap；局內即生效） |

> **A-06 的語義裁定（重要 · 已定稿）**：本作**沒有語音配音**，對白是唯一載體。因此 `subtitles` 開關**只作用於**：(a) 章節開場／Boss 登場的**演出副標**（`ui_cinematic.gd:113` `_banner_sub`）；(b) 對話框底部的**操作提示列**（`story_dialogue.gd:112`）；(c) 戰鬥播報字幕的第二行（`hud.gd:163` `_alert_body`）。**對白本體（`_body`／選項按鈕）永不因字幕開關被隱藏**（無語音時隱藏＝刪內容）。**用戶已於 2026-12-24 拍板採納 C-2** → 本裁定定稿，工程可照 (a)(b)(c) 三點實作；對白本體永不被字幕開關隱藏。

### 3.3 三項 ★（發布後擴展，先預留鍵）

| # | 設置項 | 控件 | 取值域 | 預設 | 鍵 | 生效 |
|---|---|---|---|---|---|---|
| **A-10** ★ | 慢速預警（預警時長 ×1.5） | `CheckButton` | 開 / 關 | **關** | `access/slow_telegraph = false` | 立即（純資料乘數；**依賴 E-7 預警層**，現階段控件可先隱藏或標「即將推出」） |
| **A-11** ★ | 音效字幕 | `CheckButton` | 開 / 關 | **關** | `access/sfx_captions = false` | 立即 |
| **A-12** ★ | 章節旁白 | `OptionButton` | 關 / 僅章節 / 章節＋首領 | **關** | `access/chapter_narration = 0` | 立即（下次演出生效） |

**合計 12 項**：1.0 必過 9 項 + ★ 預留 3 項。

### 3.4 `user://ui.cfg` 完整鍵表（執行後應長成這樣）

```ini
[audio]
muted=false                     ; 既有（cover_screen.gd:28 / cover_info_panel.gd:185），不動

[story]
prologue_seen=true              ; 既有（cover_screen.gd:49-51），不動

[access]                        ; 本規格新增
flash_enabled=true
shake_strength=100
fx_level=0
text_scale=100
hud_bg_opacity=85
subtitles=true
subtitle_bg_opacity=70
colorblind_mode=0
keybinds={"move_up":[87,0],"move_down":[83,0], ... }
slow_telegraph=false            ; ★
sfx_captions=false              ; ★
chapter_narration=0             ; ★
```

> `keybinds` 存 `Dictionary[String, Array[int,int]]`（`[keycode, mouse_button_index]`，0＝未綁）。Godot `ConfigFile` 可直接存 Dictionary（`meta.gd:307` 的 `talents/ranks` 已是同型做法）。

### 3.5 設置頁驗收要點

- 樣式一律走 `UiTheme`：`UiTheme.make_label()` 標籤、`UiTheme.style_button()` 按鈕、`UiTheme.panel_inset()` 分區；**不得**自造顏色或字體（保持 §1.2 色票一致）。
- 每個控件**必須有文字說明**（不只靠開關狀態的顏色）。
- `OptionButton` 3 個選項與 `HSlider` 的數值需在右側即時顯示（如「125%」「85%」），字號 ≥16。
- 底部一顆「還原預設值」鈕（把 `[access]` 整段寫回預設並即時套用）。

---

## 4. 實現位映射（E-6）

> 對應 `02-art-bible-v2.md` §7.4 / §8.8 的 **E-6「可訪問性實作位」**。以下每條都是「現有檔案 + 現有函式 + 必要改動」。

### I-01　`Access` 服務（新 autoload）

| 項 | 內容 |
|---|---|
| 新檔 | `scripts/access.gd`（`extends Node`） |
| 註冊 | `project.godot` 的 `[autoload]`（現 `:11-23`，11 行）加一行 `Access="*res://scripts/access.gd"`，順序建議放 `UiTheme` 之後 |
| 依賴 | **只讀 `user://ui.cfg` 與 `project.godot` 常數**；不依賴 `Meta`／`Balance`／任何 L1 類 → 符合 `03-architecture.md` §1.2 鐵律 |
| 對外 API（最小集） | `flash_on() -> bool`、`flash_scale() -> float`（= `1.0` 或 `0.0`，供 `Fx.flash_scale` 直接賦值）、`shake_scale() -> float`、`fx_level() -> int`、`text_scale() -> float`、`hud_bg_alpha() -> float`、`subtitles_on() -> bool`、`subtitle_bg_alpha() -> float`、`cb_mode() -> int`、`element_color(zh: String) -> Color`、`fs(base: int) -> int`、`fs_pixel(base: int) -> int`、`bind(action: String) -> int`、`set_value(key: String, value) -> void`、`reset_access() -> void`、訊號 `changed(key: String)` |
| 載入 | `_ready()`：`ConfigFile.load("user://ui.cfg")` → 缺鍵補預設 → 寫回（只在缺鍵時寫，避免每次啟動寫檔） |
| 寫入 | 任一設定變更 → `set_value()` → 立即 `cfg.save()`（與 `cover_info_panel.gd:186` 既有行為一致，不引入延遲寫入） |
| 工程對接（`ADR-006` D-7，2026-12-24） | `_ready()` 的**最後一行**寫 `Fx.flash_scale = flash_scale()`（0..1；`flash_on()==false` → 0.0，否則 `1.0`）；`changed("flash_enabled")` 時再寫一次。`Fx.flash_scale` 是工程既定的受擊閃光唯一峰值來源（`Fx.flash_node()` 單一入口）；**`Access` 不在時 `Fx.flash_scale` 預設 1.0，工程可獨立上線**。 |
| 依賴補充 | 因此 §1.2「零下游依賴」的**唯一例外**是 `.gd` 資料欄位 `Fx.flash_scale`（不呼叫 `Fx` 任何方法、不建立節點）；若工程最終把欄位改名，以 `ADR-006` D-7 為準 |

### I-02　螢幕震動（A-02 / S5）

| 改點 | 現況 | 改法 |
|---|---|---|
| `camera_rig.gd:79-81 shake(power, duration)` | 直接 `_shake_power = maxf(...)` | 進入時 `power *= Access.shake_scale()`；`Access.shake_scale() <= 0.0` → **return（不設 `_shake_left`）** |
| `camera_rig.gd:84-91 _apply_shake()` | `:90` `falloff := _shake_left / 0.22` **忽略 duration** | 新增 `var _shake_dur := 0.22`；`shake()` 內 `_shake_dur = maxf(duration, 0.05)`；改用 `falloff := clampf(_shake_left / _shake_dur, 0.0, 1.0)`。**這條同時修掉 `ui_cinematic.gd:220` 的 35px 爆炸振幅** |
| 單位統一 | 遊戲內 0.09–0.45 vs 演出 14.0 | 以 `camera.offset` 的**像素**為單位：把遊戲內 11 處呼叫值改為既有比例 ×（建議基準 `1.0`→1px 級），或反向把演出值除以 30。**建議**：保留現值，把 `ui_cinematic.gd:220` 的 `14.0` 降到 `0.5`（≈ 原設計的 ~15px 觀感），並在 `camera_rig.gd` 常數註解寫明「power 單位＝像素」。此改動屬 `hero.gd`/`enemy.gd`/`skill_runtime.gd` 之外的單點校正 |
| 呼叫端 | `hero.gd:540/581/765/792/828/858`、`enemy.gd:606`、`skill_runtime.gd:267/297/333`、`ui_cinematic.gd:220` | **不需改**（乘數在 `shake()` 內） |

### I-03　特效強度 3 檔（A-03 / S6）

全部收斂在**三個閘口**，不需要逐個呼叫端改：

| 閘口 | 位置 | 完整(0) | 減弱(1) | 最小(2) |
|---|---|---|---|---|
| **G-1 精靈特效** | `fx.gd:113-145 play_sprite_effect()` | 原樣 | `scale *= 0.85`、`modulate.a *= 0.75` | 只放行**白名單**，其餘 `return null`（呼叫端已具備 fallback 行為） |
| **G-2 程序化回饋** | `fx.gd:224-241 muzzle()`／`fx.gd:244-249 impact()`／`fx.gd:252-267 spark()` | 原樣 | `spark` 的 `amount` ×0.5（`:254`）；`muzzle` 的 `PointLight2D.energy` 1.6→0.8（`:235`） | `impact`/`muzzle`/`spark` 仍播（**命中確認不可省**），但 `spark` 上限 3 粒、`PointLight2D` 不生成 |
| **G-3 氛圍天候層** | `scene_ambient.gd:75-88 _place_sky()`（`:85 a=0.42`、`:87 ADD`） | 鋪 | **不鋪**（`return`） | 不鋪 |
| **G-4 場景氛圍落地件** | `scene_ambient.gd:91-97 _place_prop()` | 鋪 | 鋪（alpha ×0.6） | 不鋪 |

**最小檔白名單（G-1）**：允許播放的 key 由 `data/vfx/manifest.json` 派生，條件為
`name ∈ {hit, muzzle_flash, slash, critical_hit}` **或** `owner ∈ {boss, mob}` 的攻擊前搖類 **或** 未來的 `group == "telegraph"`（E-7）。其餘（`ambient` 35 件、`theme_units` 84 件、`skill`/`tier` 等）一律不播。
> 這條同時滿足 §6.4「最小檔下預警仍須完整可見」：配額是「預警 + 命中確認」，不是「數量比例」。

**存檔切換時間語義**：`SceneAmbient.build()` 只在開局／換主題時跑（`main_arena.gd` 呼叫鏈）→ A-03 改為「減弱/最小」後，**當前場的 sky 圖層需手動清一次**（`scene_ambient.gd:55-59 _clear()` 已存在，直接呼叫後重建或只 `_clear()`）。

### I-04　閃光開關（A-01 / S4）

| 標的 | 位置 | 改法 |
|---|---|---|
| 分件英雄受擊閃白 | `hero_rig.gd:378-385 flash(peak=2.4, 0.16)` | 閃光關時：`peak` 夾到 `(1.0,1.0,1.0)`（即 no-op）或直接 return；**不得**提高到 `>1.0` 的 modulate（>1.0 是 overbright 白閃） |
| 精靈閃（軍械庫／掉落物） | `fx.gd:270-275 flash(sprite)`（`:274` modulate → `Color(2.2,2.2,2.2)`） | 同上：閃光關時改為「alpha 0.6→1.0 淡入」不逾白 |
| 裝備受擊 | `hero.gd:650 _rig.flash()` | 不需改（走 `hero_rig.flash`） |
| 封面兩條循環 | `cover_screen.gd:114-116`、`:162-164`、`:183-185` | 閃光關時 **不建立 tween**（`modulate` 固定 1.0） |
| 全屏 additive | `scene_ambient.gd:85-88` | 閃光關時 `a=0.30`（更低）且保留 add；或依 A-03 一併關（建議：閃光關 ⇒ sky `a ≤ 0.30` 且**不隨 8fps 逐幀變動**） |
| 未來新增的全屏閃白 | — | **硬規則**：不透明度 ≤ **0.35**、單次 ≤ **2 幀 @24fps**、每秒 ≤ **3 次**；閃光關時改「局部色階漸變」（成功/失敗反饋用邊框或文字，不用全屏亮化） |
| 不適用 | `ui_transition.gd:46-58` 轉場（深色 0.38–0.48s 溶解） | 非閃爍，保留；但需列入 §7 AC-11 的實測序列 |

### I-05　文本縮放（A-04 / S7）

| 位置 | 現況 | 改法 |
|---|---|---|
| `ui_theme.gd:182-190 panel_label` | `label.add_theme_font_size_override("font_size", size)` | 改 `size` → `Access.fs(size)` |
| `ui_theme.gd:265-276 make_label` | 同上（`:271`） | 同上 → 一改即覆蓋 `hud.gd`、`story_dialogue.gd`、`cover_info_panel.gd`、`ui_cinematic.gd` 等所有 `make_label` 呼叫 |
| `ui_theme.gd:284 make_button` | 硬寫 `24` | `Access.fs(24)` |
| `ui_theme.gd:220 default_font_size = 19` | Theme 預設 | `Access.fs(19)`（影響未顯式覆寫的 Label，如 `card_panel.gd:41/91`、`event_panel.gd:44/51`） |
| 顯式覆寫處 | `hud.gd:101/202/209`、`talent_panel.gd:369/391`、`cover_info_panel.gd:108/159`、`cover_screen.gd:249/264`、`story_dialogue.gd:201`、`pickup.gd:32`、`inventory_panel.gd:87/182/245`、`card_panel.gd:41/91/99`、`event_panel.gd:44/51/73`、`talent_panel.gd:219/237/…`（共 92 個字號值） | 一律改為 `Access.fs(n)`（機械替換） |
| 像素字（12px 設計）| `ui_theme.gd:13-18`：`FONT_FILES` 四 key **全指 Noto**（`hud`／`ui`／`body` 同 `NotoSansTC-Variable.ttf`，`title` 為 `NotoSerifTC-Variable.ttf`；註解註明像素 UI 文字暫不啟用、上游為 `.otf`、P3 再議） | **規則寫死**：`fs_pixel(n)` → 只落 **12 / 24 / 36**（`12 * clamp(round(n*scale/12), 1, 3)`）；即 100% 檔 9–17→12、18–29→24、≥30→36。像素字**只允許整數倍**（§6.5）<br>**⚠ 現況注（v1.3 · 2026-12-24 對齊 `S7-11`／`1f357fd` · 本規則目前無對象）**：主理人**已裁定 ②（`U7`）**——不啟用像素 UI 文字、把降級寫明白——**並已由 `S7-11`（`1f357fd`）落地**：`FONT_FILES` 的 `hud`／`ui` 改指已入庫的 `NotoSansTC-Variable.ttf`（與 `FONT_FALLBACK`／`body` 同檔），`font()`（`ui_theme.gd:202-217`）缺檔時**由靜默降級改為先 `push_warning("[UiTheme] 字體檔缺檔：…")` 再回落**（`:206-208`）；四 key 都在庫 → **今日實跑零警告**。**`fs_pixel()` 規則暫無對象、自 P3 再議**；像素字仍只在 `pixel_label.gd` 的 `pixel_font_atlas`／`pixel_title_atlas` 位圖圖集路徑渲染（**不受影響**、仍守整數倍）。`I-06` 的 **≥16px 仍按 Noto 度量**（`S7-10` 把 HUD 4 處 14/15→16 的目標值成立）。日後若要啟用像素字（P3），須先對齊兩端檔名（上游 12px 產物是 `.otf`，`tools/fetch_fonts.py:22-23`）再重議 `hud`／`ui` 字號 |
| 125%／150% 檔處理 | — | **路線 A（用戶已拍板 2026-12-24，C-5）**：縮放只放大「非像素字」（Noto 系列：`body`／`title`）；**像素字（FusionPixel-12px／ArkPixel-12px）只允許整數倍 100%／200%**——125%／150% 檔像素字**停在 1×（不跟跑）**，由 Noto 正文承擔放大；`fs_pixel(n)` 於 200% 檔才進 2×（12→24、24→48 夾 36）。<br>**路線 B（像素完美但動 ~92 處）**：把所有小字號收斂到 12/24/36 三級 → **列 P2**。 |
| 重繪 | 標籤在建立時定死 | `Access.changed("text_scale")` → `hud.apply_text_scale()`（新增，重跑 `add_theme_font_size_override`）；面板（揹包/星盤/事件/卡牌）**下次開啟重建**即生效；`cover_info_panel` 在 `show_page()` 內重建（`cover_info_panel.gd:62-76`） |
| `PixelLabel` | `pixel_label.gd:25 pixel_scale @export_range(1,8,1)` | 已天然是整數倍縮放；縮放時 `pixel_scale = clamp(base_scale * int(scale), 1, 8)`（封面標題 `:219`、電影 banner `:108/251`） |
| HUD 面板聯動 | `ui_theme.gd:125-126` 已用 `AXIS_STRETCH_MODE_STRETCH` | 文字放大後 9-slice 中段拉伸、角花不變形（已符合 §6.5 的踩坑要求），**不需改** |

### I-06　字號下限清理（S11）

| 檔案 | 行號 | 現值 | 動作 |
|---|---|---|---|
| `hud.gd` | 75 | 14 | → 16 |
| `hud.gd` | 94、97 | 15、15 | → 16 |
| `hud.gd` | 101 | 14（按鈕） | → 16（按鈕高度 34 → 40） |
| `story_dialogue.gd` | 112 | 14（提示列） | → 16 |
| `cover_screen.gd` | 224、249 | 15、15 | → 16 |
| `pickup.gd` | 32 | 15 | → 16 |
| `talent_panel.gd` | 219 | **9** | → 16，或**刪除該英文字樣**（純裝飾，無信息） |
| `talent_panel.gd` | 339 | **10** | 同上（"SECTORS"） |
| `talent_panel.gd` | 237、247、256、268、473、477 | 13×5 | → 16 |
| `talent_panel.gd` | 271 | 14 | → 16 |
| `talent_panel.gd` | 369、391 | 12×2 | → 16（圖例／說明文字承載信息，不可留 12） |
| `talent_chart.gd` | 1028 | 12（分支 tagline） | → 16；若版面放不下，改為**只在放大檔（z ≥ 0.9）顯示**且 ≥16 |
| `talent_chart.gd` | 1584（`fs := 11`，用於 1587/1589） | 11 | → 16（節點等級 `3/5` 是關鍵數值，不可 11px） |
| `talent_chart.gd` | 1607 | 12 | → 16 |
| `talent_chart.gd` | 1681（`fs := 13`） | 13 | → 16 |
| `talent_chart.gd` | 1915 | 15（浮動提示） | → 16 |
| `talent_branch_item.gd` | 125（tagline 12）、147（13） | 12、13 | → 16 |

**合計 26 處**；改完後以 §7 AC-04 的字號掃描腳本複驗（0 筆 <16）。

### I-07　HUD 底板（A-05 / S8）

| 位置 | 改法 |
|---|---|
| `hud.gd:56-59` 主 `column`（頂列＋底列） | 不整體加底板（會蓋掉戰場）；只給**三個 HUD 叢集**各加一個 `PanelContainer`（`UiTheme.panel_inset()`）：① 左上水晶叢集 ② 右上波次叢集 ③ 左下英雄/技能叢集 |
| 底板透明度 | `panel.self_modulate.a = Access.hud_bg_alpha()`（0.85–1.0）；`modulate` 不要動（會連字一起淡） |
| 已用面板者不需改 | `_controls_panel`（`:214-226`）、`_alert`（`:151-155`）、`_end_panel`（`:174-177`）、`_pause_panel`（`:195-198`） |
| 元素標籤 | `hud.gd:126` `_element_label` 必須落在底板內；且 `:274` 的 `font_color` 改為 `UiTheme.COLOR["text"]`（元素語義移到**圖標 + 文字**） |
| 備援（若不接受底板） | `ui_theme.gd:227` `outline_size` 1 → 2，顏色維持 `void #090E13`（等於 2px 深描邊，符 §6.5「1px 深色描邊」以上）。**二選一，不可兩者都不做** |
| 低對比文字 | `inventory_panel.gd:145`（`#6f8194` 4.07）、`crystal_panel.gd:125`（`#6f8194`）、`inventory_panel.gd:238`（`#5d6f82` 3.15）→ 換 `UiTheme.COLOR["muted"]`（`#9FB3C8` 7.57） |

### I-08　色盲 LUT 掛載（A-08 / S3）

| 項 | 內容 |
|---|---|
| **不做**全屏 LUT shader | 會一併改到精靈與場景色，違反 §6.3 第 3 條「色盲模式不得改變精靈色票、場景色」 |
| **唯一色源** | `elements.gd:9-18 COLORS` + `elements.gd:49-50 color()` |
| 改法 | `elements.gd` 增 `static var lut_id: int = 0`（或 `Access` 注入）；`color(zh)` 在 `lut_id != 0` 時查 §5.4 的色板表，否則回原 `COLORS` |
| 連帶自動生效的 14 個呼叫點 | `enemy.gd:786/847`、`hero.gd:531/532/747/810/846`、`projectile.gd:122/180`、`skill_runtime.gd:264/316/330`（共 12 處，全部走 `Elements.color()`，**零改動**） |
| 需手改的 2 處 | `hud.gd:274`（元素色當字色 → 改 `COLOR["text"]`，顏色改由圖標承載）；`loadout_panel.gd:120`（元素切換鈕的 `font_color` → 同改；鈕面補元素圖標） |
| 烘焙的 7 張元素技能表 | `assets/**/element_attack_{火,冰,雷,毒,光,暗,風}.png`（`data/vfx/manifest.json` 的 `element_attack_*` 7 key）與 `tier_*` 39 key 是**已上色的像素圖**，改不了色。**裁定**：不為色盲重出圖。靠 I-08 的「圖標 + 文字 + HUD 元素列」承載語義；若要更強，P2 再由美術生成 2 套 LUT 副本（7×2=14 張）。**LUT 只覆蓋：元素圖標、代碼著色彈道、預警區、UI 狀態色** |
| 切換方式 | `Access.set_value("colorblind_mode", n)` → `Elements.lut_id = n` → 發 `changed` → `hud.set_element(hero.element)` 重畫；`loadout_panel` 下次開面板重畫 |
| 驗收 | 見 §5.5 + §7 AC-07/AC-08 |

### I-09　按鍵重映射（A-09 / S10）

**現況**：全專案 `InputMap` 出現 **0 次**；55 行硬編碼 `KEY_*`／`MOUSE_BUTTON_*`（9 個腳本）。

| 步驟 | 內容 |
|---|---|
| ① 建 action（**34 個** ＝ 玩法與系統 29 ＋ 星盤導航 5） | `move_up/down/left/right`(4)、`attack_melee`(滑鼠左)、`attack_wave`(滑鼠右)、`skill_q/e/r`(3)、**`crystal_active`(C) ← 新增**、`act_charge/act_warcry/act_whirl`(3)、`element_1..element_7`(7)、`panel_inventory/crystal/hero`(3)、**`panel_shop`(B) ← 新增**、`next_wave`(空白)、`pause`(Esc)、`help`(F1)、`restart`(R)、`dialogue_advance`(空白/Enter)、`talent_nav_up/down/left/right`(4)、`talent_buy`(Enter/空白) |
| ② 預設綁定 | 沿用現行硬編碼值（行為零變化）；`move_*` **同時**綁 WASD 與方向鍵（滿足 §6.6「WASD 與方向鍵並行」，現況只有 WASD） |
| ③ 改點（7 處） | `hero.gd:216-219`（`Input.is_physical_key_pressed(KEY_W)` → `Input.is_action_pressed("move_up")`）、`hero.gd:237/239`（滑鼠→ `attack_melee`/`attack_wave`）、`hero.gd:252-253`（moving 判定）、`main_input.gd:19-77`（`key_event.keycode` 的 `match` → `event.is_action_pressed(...)`；注意 F1/Esc 的優先序在 `:24-34` 必須保留）、`story_dialogue.gd:214-229`、`talent_chart.gd:663-675`、`talent_panel.gd:1209-1246`、`card_panel.gd:62-64`、`cover_info_panel.gd:84-88` |
| ④ 重映射 UI | `cover_info_panel` 新子頁（A-09）：每列「動作名 — [目前鍵] — 重設」，點擊進入 capture 狀態（下一次 `InputEventKey`／`InputEventMouseButton` 即綁定、`Esc` 取消）；衝突時交換或提示；「還原預設」一鍵 |
| ⑤ 邊界 | 不可綁到系統保留鍵（Windows 的 Alt+F4 等不需處理，但 UI 需顯示已綁內容）；同一動作可 2 鍵；`pause` 允許改鍵但**不可改為空白** |
| ⑥ 文件同步 | `hud.gd:221` 的操作說明文字、`cover_info_panel.gd:191-192` 的說明文字目前**寫死按鍵名** → 必須改為動態取 `Access.bind_label("move_up")`，否則使用者改鍵後說明會說謊 |

> **`crystal_active`（v1.1 新增；依 `gdd/crystal-active-skills.md` §3.4／§4.4 R-2 與 `ADR-006` A-2、BLK-4）**
> - **鍵位**：預設 **`C`**（現行按鍵表未佔用；`main_input.gd` 的 `match key` 尚無 `KEY_C` 分支）。主鍵 `C` ＋ 無副鍵，可重映射，與其他 33 個 action 同一張表、同一個 `keybind_capture` 控件。
> - **不是新管線**：`C` 鍵與 HUD 上新增的「水晶技能」按鈕**走同一支 `crystal_active.cast(selected)` 入口**（`ADR-006` D-3／I-27 原子判定）；HUD 按鈕是 `Control`，吃掉滑鼠事件、不落到戰場 → **不新增 `crystal_active_mouse` action、不在 `main_input.gd` 開第二條滑鼠點擊戰場的管線**（GDD R-2 已撤回「點水晶」手勢）。
> - **③ 改點連帶**：`main_input.gd` 的 `KEY_C` 分支屬於 `ADR-006` D-3 的落地，但它**必須在 I-09 的 InputMap 遷移同批做**（`key_event.keycode` → `event.is_action_pressed("crystal_active")`），否則會多改一次（`ADR-006` A-2 原文）。
> - **三重編碼**（見 §5.6 表）：按鈕 ＝ 圖標（1.0 用既有 `emblem_crystal.png`，5 枚技能專屬圖標列 P2）＋ 技能名文字 ＋ 冷卻秒數／冷卻環；**不得只靠顏色或只靠圖標**。
> - **驗收**：`AC-22` 的 34/34 含 `crystal_active`（另見 I-09a 的 `panel_shop`）；HUD 按鈕需有焦點態、鍵盤可達（`Tab`／方向鍵）、按下與 `C` 鍵等價（探針：連按兩幀只結算一次）。

### I-09a　`panel_shop`（v1.1 新增；依 `04-ux-spec.md` §3.1／§3.3 第 23 行、`gdd/economy-shop.md` §四）

| 項 | 內容 |
|---|---|
| 鍵位 | 預設 **`B`**（現行按鍵表未佔用）；主鍵 `B` ＋ 無副鍵；可重映射 |
| 作用域 | **只在 `State.PREP`（波間）有效**；`BATTLE` 期間無效（`04-ux-spec` §5.1／§3.3 第 23 行） |
| 同入口 | `panel_shop` 與 HUD「商店 [B]」按鈕走同一支開關（toggle）；面板開著時只放行 `panel_shop`／`Esc`／`I`／`K`／`H`（`04-ux-spec` U-2） |
| 命名 | 取 `panel_shop`（與 `panel_inventory`／`panel_crystal`／`panel_hero` 同前綴家族、toggle 語義），**不取 `open_shop`**（`04-ux-spec` §3.1 命名裁定為最終值） |
| 不做的話 | `B` 會變成第 56 行硬編碼 → 直接違反 S10（`04-ux-spec` 原話） |
| 驗收 | 併入 AC-22 的 34/34 |

### I-09b　**13 條面板局部鍵豁免**（與 `04-ux-spec` §3.5 對齊 · 我的裁定：**同意豁免**，附兩個條件）

| 豁免鍵 | 位置 | 作用域 |
|---|---|---|
| 選卡 1–3 | `card_panel.gd:62-64`（`event.keycode - KEY_1`） | 只該面板 |
| 對話選項 1–4 | `story_dialogue.gd:214-229` | 只對話框 |
| 星盤 T／F／R／1–5／Home／± | `talent_panel.gd:1209-1246` | 只星盤 |
| 封面 `Esc` | `cover_info_panel.gd:84-88` | 只封面 |

**裁定：同意不列入 1.0 的 S10 驗收口徑**——S10 的「全部玩法動作可重映射」指的是**戰鬥與系統級 action**；這 13 條都在單一面板上、與 `element_1..7` 同鍵但作用域互斥，硬拉進全局表反而製造語義衝突。**S10 驗收口徑定為 34 條。** 但附兩個條件：

1. **等效替代路徑必須存在**（不可讓這 13 條成為唯一入口）：對話選項是 `Button`（滑鼠可點、有焦點 ✓，`story_dialogue.gd:199-207`）；星盤已有方向鍵＋Enter/空白＋滑鼠（`talent_chart.gd:560-567` + `:663-675` ✓）；封面 Esc 可點「返回」鈕 ✓；**選卡目前是 `PanelContainer` + `gui_input` 滑鼠可點但無焦點、無鍵盤選取**（`card_panel.gd:69-107`）→ 需補「卡牌可聚焦 ＋ `ui_accept` 選取」→ **列 P1，屬 `04-ux-spec`／工程**（`card_panel` 的 1/2/3 仍可用，但鍵盤使用者不該只能靠數字鍵）。
2. **列 P2「全鍵重映射」而非永久豁免**：§7 驗收文件要寫明豁免清單＋理由＋到期日（1.0 後開放）。

> **計數口徑更正（v1.1 終值）**：v1.0 在 A-09／AC-22／附錄 D 三處寫「20 個 action」——那是早期草案粗數；逐條列舉實為 **32**。本版補 `crystal_active`（C）與 `panel_shop`（B）→ **34**（＝ `04-ux-spec` §3.1 的 34 條同口徑）。三處已同步改 34，**以本節 ① 的逐條清單為單一來源**。**

### I-10　字幕（A-06 / A-07）

| 位置 | 改法 |
|---|---|
| `story_dialogue.gd:112 _hint` | `visible = Access.subtitles_on()` |
| `story_dialogue.gd:74-76 _panel` | 背景不透明度：`UiTheme.dialogue()` 是 StyleBoxTexture → 改以 `_panel.self_modulate.a`？**不行**（會連字一起淡）。改法：在 `_panel` 後方加一層 `ColorRect`（`#17212B`，`a = Access.subtitle_bg_alpha()`），或改 `UiTheme.dialogue()` 回傳 `StyleBoxFlat`（會破壞像素角花）。**推薦前者**：`ColorRect` 疊在 `_panel` 之下、`_root` 之上，`show_behind` 不需處理（同層 z 順序即可） |
| `ui_cinematic.gd:113 _banner_sub` | `visible = Access.subtitles_on()` |
| `hud.gd:163 _alert_body` | `visible = Access.subtitles_on()`（標題 `_alert_title` 仍顯示——它是玩法警報不是字幕） |
| 打字機 | `story_dialogue.gd:11 CHAR_PER_SEC = 44.0`（`:184-191`）——與字幕無關，**不改** |

### I-11　Boss 血條（S12）

| 項 | 內容 |
|---|---|
| 美術側（阻塞） | `assets/ui/bar_fill_boss.png`（64×16，實測 768 opaque px）主色 `#7E6098` ×432 → 改 **`#9A78B8`**；暗階 `#46345C`（×208）建議提為 `#5E486F` 以維持層次；亮階 `#E89E7C` 保留 |
| 程式側 | `hud.gd` 新增：`_boss_bar = UiTheme.make_bar("boss", 720.0, 22.0)` + 名稱 Label，置於畫面頂部中央；`set_boss(name, hp, max_hp, visible)`；來源＝`main.gd:_refresh_hud()`（`:103-121`）從 `enemies` 群組找 `kind == Enemy.BOSS` 的個體 |
| 亮邊 | 1px `#E4ECEF`：用 `StyleBoxFlat`（`border_width_* = 1`、`border_color = #E4ECEF`、`bg_color = transparent`）套在 `_boss_bar` 外的 `PanelContainer`。Godot 的 `ProgressBar` 無邊框屬性 → **只能包一層** |
| 對比復核 | 填充 `#9A78B8` on `#17212B` = **4.46**（≥3:1 圖形檔 ✓）；亮邊 `#E4ECEF` on `#17212B` = **13.61** ✓；亮邊對填充 = 3.05 ✓（邊界由亮邊承擔）。**Boss 血條仍只作圖形/大號，禁把 `#9A78B8` 當正文色**（§6.2） |
| 額外可讀性 | Boss 名血量需**數字**（`1234 / 2000`，等寬數字）＋ 血條百分比刻度，避免「只剩一條紫條」 |

### I-12　受擊反饋補強（S9 的加強，P1 體驗，非必過）

| 項 | 現況 | 建議 |
|---|---|---|
| 方向指示 | 無 | `hero.gd:636-659 take_damage()` 內取 `hero.world_pos - source` 方向（**需擴簽名**為 `take_damage(amount: float, source := Vector2.ZERO)`；既有 5 個呼叫點 `enemy.gd:572/584/603/618`、`enemy_shot.gd:86` 不動也能跑，只是 source 預設 0 → 退化成無方向指示）→ `hud.flash_damage_dir(dir8)`（畫面邊緣 4 個方向箭頭，`#C86A54`） |
| 邊緣暗角 | 無 | 全屏 `ColorRect` + 徑向遮罩 shader，`a ≤ 0.25`、時長 ≤ 0.18s（**不受閃光開關約束**，因非閃爍；但需 ≤3 次/秒） |
| 音效 | `Sfx.play("hero_hurt"…)`（`sfx.gd`） | 已有，不需改 |

### I-13　局內觸達（P1，需 UX 對齊）

`hud.gd:209` 的暫停面板目前只寫「Esc 返回遊戲 · F1 操作說明」。建議加一行「無障礙設定（A-01～A-05）」直接開同一份控件，或明確寫「回封面調整閃光／震動／文字大小」。**具體交互屬於 `ux-accessibility.md`（design-strategist）**，本文只標為必須有入口（否則 A-02/A-03 在局內改不了，玩家需先回封面）。

---

## 5. 色盲驗收

### 5.1 模擬方法（口徑寫死，可複跑）

- **色覺模擬**：Machado, Oliveira & Fernandes (2009) 嚴重度 1.0 的 3×3 矩陣（protan／deutan／tritan），套在**線性 sRGB** 上，再轉回 sRGB。
- **色差**：CIELAB（D65 白點）**ΔE\*ab（1976）**。
- **驗收門檻**：**ΔE ≥ 20**（§6.3 定稿）。
- **與 §6.3 原表的口徑差**：§6.3 的 5.1／9.6／4.4 等值來自稍早一版模擬矩陣；本規格用 Machado 复算得 5.4／9.0／3.9，**差異 ±0.5～3.0（同一量級、同一批高危配對、結論完全一致）**。兩套都 < 20 → **判定集合不變**。驗收**以本節的 Machado 复算值為可複跑基準**（腳本見附錄 A），§6.3 的表仍為歷史記錄與依據。
- **只驗「顏色資料」**：不驗截圖壓縮、不驗顯示器。

### 5.2 現役 8 色基準（`elements.gd:9-18` 浮點值實測）

| 相對於 8 元素（無/風/火/冰/雷/毒/光/暗）全配對 | 正常 | protan | deutan | tritan |
|---|---|---|---|---|
| 最小配對 | **21.8**（無–光） | **5.4**（雷–毒） | **9.0**（雷–毒） | **3.9**（無–光） |
| 7 個實元素（不含「無」）最小 | 33.4（雷–光） | 5.4（雷–毒） | 9.0（雷–毒） | 9.9（風–冰） |
| 高危配對（<20） | 無 | 雷–毒 5.4、風–光 8.2、無–風 16.9 | 雷–毒 9.0、無–風 11.3、風–光 17.1 | 無–光 3.9、風–冰 9.9、雷–光 10.6、無–雷 13.0、風–毒 15.2 |

> 與 §6.3 對照：§6.3 列 protan 三對、deutan 兩對、tritan 五對，**集合一致**；本表多出的（deutan 風–光 17.1、tritan 無–雷 13.0）只是同一批配對在四捨五入後的浮現，方向一致（都是 <20 → 都需要 LUT 或圖標兜底）。

### 5.3 LUT 的設計約束（沿用 §6.3）

1. LUT 只作用於**信息層**：元素圖標、代碼著色彈道、預警區、UI 狀態色；**不得**改精靈色票與場景色。
2. 方向性（§6.3 第 2 條）：protan/deutan 把 `毒` 移向**青綠偏藍**；tritan 把 `光` 改**偏暖金**、`風` 改**偏黃綠**。
3. LUT 色板本身要維持對深色面板 `#17212B` 的**圖形對比 ≥3:1**（否則圖標在 HUD 上看不見）。
4. LUT 色板在**正常視覺**下也要 ≥20（防止誤切模式後反而更差）。

### 5.4 已驗算的兩套 LUT 色板（可直接落 `elements.gd`）

**LUT-RB（protan 與 deutan 共用；第 1 與第 2 檔指向同一份）**

| 元素 | 原色（hex） | LUT-RB | 對 `#17212B` 對比 |
|---|---|---|---|
| 無 | `#F2F2DB` | `#F2F2DB`（不動） | 14.4 |
| 風 | `#8CF2B3` | **`#758C54`** | 4.48 |
| 火 | `#FF8C40` | `#FF8C40`（不動） | 7.2 |
| 冰 | `#8CD9FF` | `#8CD9FF`（不動） | 10.7 |
| 雷 | `#FFEB66` | **`#FFD70D`** | 11.9 |
| 毒 | `#B3FF73` | **`#74B298`**（青綠偏藍 ✓） | 6.8 |
| 光 | `#FFFAB8` | `#FFFAB8`（不動） | 15.6 |
| 暗 | `#9E73E6` | `#9E73E6`（不動） | 4.8 |

**LUT-T（tritan）**

| 元素 | LUT-T | 對 `#17212B` 對比 |
|---|---|---|
| 無 | `#F2F2DB`（不動） | 14.4 |
| 風 | **`#3EE60B`**（偏黃綠 ✓） | 9.9 |
| 火 | `#FF8C40`（不動） | 7.2 |
| 冰 | **`#74A3B2`** | 6.1 |
| 雷 | **`#FFEB66`**（不動） | 13.7 |
| 毒 | **`#B2FF73`** | 13.9 |
| 光 | **`#B28647`**（偏暖金 ✓） | 5.1 |
| 暗 | `#9E73E6`（不動） | 4.8 |

**達標驗算（Machado 复算）**

| 色板 | 檢驗視覺 | 7 元素最小 ΔE | 8 元素最小 ΔE | 結論 |
|---|---|---|---|---|
| 原役 | protan | 5.4 | 5.4 | ❌ |
| 原役 | deutan | 9.0 | 9.0 | ❌ |
| 原役 | tritan | 9.9 | 3.9 | ❌ |
| **LUT-RB** | **protan** | **24.0**（風–火） | 21.9 | ✅ ≥20 |
| **LUT-RB** | **deutan** | **24.0**（風–毒） | 20.7 | ✅ ≥20 |
| **LUT-RB** | normal | 25.0 | 21.8 | ✅（不因切模式變差） |
| **LUT-T** | **tritan** | **28.6**（風–毒） | 12.8（無–雷） | ✅（7 元素） |
| **LUT-T** | normal | 35.3 | 35.3 | ✅ |

**注意兩點**：
- LUT-RB 的 protan 與 deutan 最小 ΔE 相同（24.0），因為紅綠色盲共用同一條混淆軸 → **一份色板同時滿足兩種模式**。這讓美術少做一套，但 `A-08` 仍保留 3 個選項（protan／deutan 選同一份，tritan 用第二份）。
- LUT-T 的 **8 元素**最小是 12.8（無–雷）。`無` 只是 `Elements.color()` 的 fallback，**HUD 元素列只會出現 `Elements.LIST` 7 色**（`elements.gd:7`）。若未來要顯示「無」的色塊，需另調（已列附錄 C）。

### 5.5 針對 5 個高危配對的「LUT 後」逐對複驗

| 配對 | 原役該模式 ΔE | LUT 後 ΔE | 另外的兜底 |
|---|---|---|---|
| 雷–毒（protan） | 5.4 | **75.8** | 雷＝鋸齒符 ⚡、毒＝三角滴；文字「麻痺／中毒」 |
| 雷–毒（deutan） | 9.0 | **81.0** | 同上 |
| 風–光（protan） | 8.2 | **40.6** | 風＝旋紋、光＝星芒 + 光暈像素簇邊界 |
| 無–風（protan／deutan） | 16.9／11.3 | **43.4／42.7** | 「無」不顯示色塊（見上） |
| 無–光（tritan） | 3.9 | **45.3** | 同上 |
| 風–冰（tritan） | 9.9 | **32.5** | 風＝旋紋、冰＝六角結晶 |
| 雷–光（tritan） | 10.6 | **35.8** | 雷＝鋸齒、光＝星芒 |
| 風–毒（tritan） | 15.2 | **28.6** | 風＝旋紋、毒＝滴 |

### 5.6 三重編碼落點（S2，顏色之外的兩個通道）

| 語義 | 顏色（LUT 可換） | 形狀／圖標（**不可換**） | 文字／數字（**不可換**） | 現況 | 動作 |
|---|---|---|---|---|---|
| 7 元素 | `Elements.color()` | **需要 7 枚 24×24 元素圖標**（`assets/ui/icon_elem_*.png`，≤32 色、二值 alpha、§2.7 契約） | HUD「元素：火（燃燒）」；`loadout_panel` 鈕面 | 只有字，無圖標 | **新增 7 枚圖標**（美術）+ 接進 `hud.gd:126`、`loadout_panel.gd` |
| 元素彈道 | `projectile.gd:122` tint | 已有 `projectile.gd` 的幾何 + 7 張 `element_attack_*` 表 | 無 | 依賴圖標（見上） | 用元素圖標做主體，`tint` 降為輔助 |
| 敵方彈道（網／孢子） | `enemy_shot.gd:27/63` color | **需要 2 種不同輪廓**（網＝十字纏繞、孢子＝三角） | 可省 | 兩者都是同一個菱形 Polygon2D，只差色 | **改形狀**（工程 3 行：依 `visual_effect` 換 polygon 頂點） |
| 敵人類型（8 種 tint） | `enemy.gd:153-181` `_look(tex, tint, scale)` | 已有 3 種基礎貼圖（GRUNT／SAPPER／ELITE）+ `scale` 差異 | 無 | 8 tint 在 deutan 下最小 ΔE **2.2**，**顏色完全不可靠** | **至少給「危險度圖標」**：精英＝頭頂紅菱、Sapper＝尖角標、一般＝無（1 個 `Sprite2D` + 3 張 12×12 圖標） |
| 稀有度（裝備 5 品級） | `equipment.gd:8-12` 5 色 | **需要 5 枚品級角標**（1–5 個菱形刻度） | 已有品級名「普通…神話」（`equipment.gd:7`，`inventory_panel.gd:190-191` RichText 上色） | 有字無圖標；deutan 下 `稀有↔史詩` ΔE **3.0** | 加 5 枚角標（或 1 枚 + 數字 1–5） |
| 卡牌 tier（3 級） | `cards.gd:5` + `card_panel.gd:70-72` | **需要 tier 圖標**（★ ×1/2/3） | **卡名不含 tier** → 需在標題旁加「★×N」或「Ⅰ/Ⅱ/Ⅲ」 | **只靠顏色** | `card_panel.gd:88-93` 標題列加 tier 前綴文字 + 1 枚圖標 |
| 狀態（燃燒/減速/麻痺/中毒/回復/吸血/擊退） | 元素色 | 需要 7 枚狀態小圖（可復用元素圖標） | HUD 有 `STATUS` 文字（`elements.gd:21-29`） | 只有字 | 目標頭上掛狀態圖標（P1） |
| 護盾／治療 | `#72B2AC` | 盾形圖標 | HUD「護盾 N」（`hud.gd:243-244`） | 有字無圖標 | 加 1 枚盾形圖標（P1） |
| **水晶主動技能（BLK-4）** | 技能系（5 技能，純冷卻） | 按鈕框 + 技能名；**5 枚技能專屬圖標不在本輪 16 枚內** → 1.0 用既有 `emblem_crystal.png`（132×132）＋文字；5 枚技能圖標列 P2（工程 `ADR-006` 也明文要求：在此之前**不得**把「圖標可區分技能」寫進驗收） | ★必填：**技能名 + 冷卻秒數**（等寬數字，「0.8s」／「就緒」）＋冷卻環 | 尚未實作（M7 未上線） | 見 §4 I-09 `crystal_active`；1.0 以「水晶徽記 ＋ 文字 ＋ 秒數」達三重編碼 |
| 星盤：節點類型 | 分支色 | ✅ **已達**：菱形/切角方/星芒/方座（`talent_chart.gd:1328-1335`） | ✅ 節點名 21px（`:1023-1024`） | 達標 | — |
| 星盤：節點狀態 | 填色/亮度 | ✅ **已達**：可買＝像素十字（`:1487-1492`）、鎖定＝鎖圖標（`:1496-1501`）、滿級＝金框（旗標 `:1453/1459`、繪製 `:1475-1479`） | 等級數字 `3/5`（`:1587`，但 11px ❌） | 狀態達標、等級字太小 | 等級 → 16px（I-06） |
| 星盤：分支（5 星域） | `branch_colors` | ⚠ 節點無分支形狀 | ⚠ 有分區標題文字但節點本身無 | 部分 | 節點邊框加分支徽記（P2） |

> 這張表是「美術要出什麼圖標」的唯一清單：**7 元素 + 5 品級 + 3 卡 tier = 15 枚新圖標**（皆 24×24、≤32 色、二值 alpha、走 `assets/ui/` 契約），外加 2 敵方彈道形狀（工程）與 1 危險度圖標（美術）。**全部列入 P1 美術 backlog**，並依 `02-art-bible-v2.md` §5.2 入库三件套（登記 + inventory + 憑證）辦理。

---

## 6. 動效安全

### 6.1 數值門檻（§6.4／§6.5 實作化）

| 規則 | 門檻 | 量測口徑 |
|---|---|---|
| 全屏閃爍 | ≤ **3 次／秒**（WCAG 2.3.1） | 60 fps 取樣全屏平均亮度，任一相鄰幀亮度變動 > 10% 記 1 次「轉變」，1 秒窗口內 ≤3 |
| 閃白不透明度 | ≤ **0.35** | 檢 `ColorRect.color.a` / `modulate.a` 峰值 |
| 單次閃白時長 | ≤ **2 幀 @24fps**（≈83ms） | 逐幀 |
| 全屏亮化 | **不得**在眩光色帶外抬升整屏亮度 | 與 baseline 比對平均亮度 |
| 受擊反饋 | **不用純紅全屏閃**；用「方向指示 + 邊緣暗角 + 音效」 | 受擊 3 連幀 |
| 白核面積 | 爆炸類單幀白核 ≤ 幀面積 **15%** | Pillow 逐幀統計（素材側，已寫入 §6.4） |
| 震動 | 0–100% 滑桿，**0 = 完全關閉** | 滑桿極值錄屏 |
| 特效強度 | 3 檔；**最小檔仍完整保留預警 + 命中確認** | 3 檔同場景對照 |
| HUD 底板 | 不透明度 ≥ **85%** 或 1px 深描邊 | `self_modulate.a` 讀值 + 截圖 |
| 正文 | ≥ **16px** | 掃腳本 + 實測渲染尺寸 |
| 文本縮放 | 100／125／150%；像素字**只允許整數倍** | 3 檔截圖 + `fs_pixel()` 單測 |
| 連續強光 | 連發技能不得疊成持續高亮底 | 取 5s 序列測背景平均亮度上限 |

### 6.2 現況逐項對照

| 規則 | 現況 | 判定 |
|---|---|---|
| 全屏閃爍 ≤3/s | 唯一全屏疊層＝`scene_ambient.gd:75-88` 的 sky（add 0.42，**8 fps 循環**）。風險在「某些主題的 sky 內容本身是亮暗循環（如 aurora／god-rays）」 | **待實測**（AC-11）；若任一主題超標 → 該主題 sky 預設降到「減弱」 |
| 閃白 ≤0.35 | 現況**沒有全屏白閃**（`ui_cinematic` 只有 scrim 變暗 0.70／0.28，`ui_transition` 是深色溶解） | ✅ 值域合規 |
| 單次 ≤2 幀 | 同上（不存在） | ✅ |
| 受擊不用純紅 | 受擊＝表內烘焙高亮幀（`hero.gd:650` 呼叫 `_rig.flash()` 只作用於分件；整圖路徑靠 hurt 表，見 v2.1 §8.5）+ `Fx.impact` 暖色環 | ✅ |
| 震動 0–100% | 無滑桿；11 處硬編碼；falloff bug（`camera_rig.gd:90`） | ❌ |
| 特效強度 3 檔 | 無 | ❌ |
| HUD 底板 ≥85% | 無底板（僅 1px 描邊 + 陰影） | ⚠ |
| 正文 ≥16px | **26 處 <16px** | ❌ |
| 文本縮放 | 無 | ❌ |
| 連續強光 | `fx.gd` 的 additive 環/閃在 0.22s 內衰減（`tween ... duration` 見 `fx.gd:299-303`），不疊加成長亮；`muzzle` 的 PointLight2D 0.12s 衰減（`:239-240`） | ✅ 目前合規 |
| 白核 ≤15% | 屬素材側，v2.1 §6.4 已寫；`FLASH_SHADER` 是程序化（`fx.gd:153-161`），核心半徑 0.34 → 面積比 ~11.5% | ✅ 合規（程式化路徑） |

### 6.3 「閃光關」開啟後的完整清單（工程照這張表打勾）

| # | 標的 | 檔案:行 | 動作 |
|---|---|---|---|
| 1 | 分件受擊白閃 | `hero_rig.gd:378-385` | peak 夾回 1.0 / 跳過 |
| 2 | 精靈閃白 | `fx.gd:270-275` | 改 alpha 淡入，不逾白 |
| 3 | 封面主視覺呼吸 | `cover_screen.gd:114-116`、`:162-164` | 不建立 tween |
| 4 | 封面水晶脈動 | `cover_screen.gd:183-185` | 不建立 tween |
| 5 | 氛圍天候全屏 add | `scene_ambient.gd:75-88` | `a` 降到 ≤0.30 且停逐幀變動（或直接不鋪，依 A-03） |
| 6 | 未來任何全屏閃白 | — | 規則：≤0.35、≤2 幀、≤3 次/秒；關閉時改局部漸變 |
| 7 | 局部 additive 環/閃 | `fx.gd:149-192` | 保留（非全屏、≤0.85 且 0.22s 內衰減），但**閃光關時白核係數 0.85 → 0.45** |
| 8 | **UI 週期性提示高亮**（M9 商店鈕 1.5s 呼吸、封面呼吸同族） | `04-ux-spec` §4.7 | 閃光關時**改靜態 2px 亮框、不做循環**（同意 `design-strategist` 的保守處理）→ 升級為通則：**閃光關 = 停一切「週期性亮度動畫」**，且提示不得只靠動畫傳達（文字／角標保留） |

> **工程對接口（`ADR-006` D-7／I-32，2026-12-24）**：全專案受擊閃光收斂到 **`Fx.flash_node()` 單一入口**，峰值唯一來源 **`Fx.flash_scale`**（0..1，0 = 閃光關，預設 1.0）。上表第 1 列（`hero_rig.gd:378-385`）與第 2 列（`fx.gd:270-275`）**以 `ADR-006` 的實作為準**：`hero_rig.flash()` 保留簽名改為薄轉發、`Fx.flash()` 收斂進 `flash_node()`、`hero.gd:650`／`enemy.gd:861`／`guard_soldier.gd:124` 三處呼叫統一（`guard_soldier.gd:124` 的 1.7–2.0 峰值一併收回）。
>
> **疊加關係（美術側要求）**：`hurt` 表內烘焙提亮（峰值 +85%，實測見 `04-asset-spec.md` §3.2）與 `Fx.flash_node()` **不得同時全開**——否則 `modulate` × 烘焙 = 二次提亮。定稿：**表內烘焙提亮歸零（重烘 hurt 表）**，受擊高亮只由 `Fx.flash_node()` 承擔，峰值讀 `Fx.flash_scale`；重烘完成前，`Fx.flash_node()` 對 `hurt` 動作期間**跳過**（工程以 `hero._action == "hurt"` 短路即可）。

---

## 7. 驗收測試清單

標記：**[CI]** 可由腳本全自動（離線 Python 或 headless probe）；**[半]** 需人跑一次並存證；**[目視]** 需人眼+截圖。
建議新增的探針命名沿用 `tools/` 慣例：`tools/a11y_probe.gd` + `.tscn`（headless）、`tools/check_a11y_palette.py`（離線），呼叫方式同 `03-architecture.md` §10：
`<Godot 4.7> --headless --path . res://tools/a11y_probe.tscn --quit-after 600`。

### 7.1 靜態／資料類（可全自動）

| # | 對應 | 用例 | 方法 | 通過門檻 | 級別 |
|---|---|---|---|---|---|
| **AC-01** | S1 | 全部指定前景/背景配對的對比 | `tools/check_a11y_palette.py` 讀 `scripts/ui_theme.gd:17-36`、`talent_style.gd:8-37`、`elements.gd:9-18` 的 hex，按 WCAG 2.2 公式算 | 正文清單（`text/muted/gold_hi/ice` 等）全部 ≥4.5；圖形色 ≥3 | [CI] |
| **AC-02** | S1 | 掃出「<4.5 的正文色」 | 同上腳本，輸入「文字位點 → 前景色 + 背景色」表（本文 §2.3 列出 3 筆 + 元素色當字色 1 筆） | 0 筆未修前允許列白名單；修後必須 0 | [CI] |
| **AC-03** | S9 | 受擊/死亡路徑不含純紅全屏閃 | `grep -n "ColorRect" scripts/*.gd` 逐一核 + 人讀；再以 probe 觸發 `hero.take_damage()` 後抽 3 幀 `get_viewport().get_texture().get_image()` | 無 fullscreen `ColorRect` 在受擊路徑；3 幀平均亮度不呈紅移 | [半] |
| **AC-04** | S11 | 字號掃描 | AST 級掃描 `make_label/panel_label/centered_label/make_label/make_button/draw_string` 的第 2/尺寸參數 | **0 筆 <16**（改前為 26 筆，基準值寫在此）<br>**腳本尚未入庫**：`tools/scan_font_sizes.py` 待補（純 Python 即可，不需 Godot；`[CI]` 目前是目標態，補齊前只能人工複核） | [CI] |
| **AC-05** | S7 | `fs()`／`fs_pixel()` 純函式單測 | probe 直接呼叫 `Access.fs(16)` 等 | `fs(16)`@100/125/150 = 16/20/24；`fs_pixel(n)` 恆 ∈{12,24,36} | [CI] |
| **AC-06** | S3 | 8 元素在三種模拟下的 ΔE | 附錄 A 腳本 | 原役最小值 = 5.4/9.0/3.9（記錄用）；**LUT 開啟後 7 元素最小 ≥20** | [CI] |
| **AC-07** | S3 | LUT 三檔各 8 元素截圖 | `tools/ui_capture.gd`（既有）或新 probe 切 4 個模式截 `hud` 元素列 | 每檔 8 張，ΔE 表落 `tools/a11y_report.json` | [半] |
| **AC-08** | S2 | 三重編碼逐項截圖 | 8 元素 ×（HUD 元素列 + 彈道 + 目標頭上圖標）；5 品級 × 揹包列；3 卡 tier | 每張都能「去掉顏色仍可辨」 | [目視] |
| **AC-09** | S4 | 全屏閃爍頻率 | 60 fps 錄 10 s（含 1 次 Boss 登場 + 1 次 wave 開始），逐幀平均亮度序列 | ≤3 次/秒；且閃光關時 0 次 | [半] |
| **AC-10** | S4 | 閃白 alpha 峰值 | probe 里 `Access.set_value("flash_enabled", false)` 後觸發受擊/擊殺 20 次，讀所有 `ColorRect.color.a` 與 `modulate.a` 峰值 | ≤0.35（且關閉時應為 0） | [CI] |
| **AC-11** | S4/S6 | 氛圍天候 sky 的亮度序列 | 7 主題逐個進場錄 5 s（`--forest-seed` 固定），量 sky 層平均亮度峰值與頻率 | 亮度變動頻率 ≤3/s；「閃光關」時 sky `a ≤ 0.30` | [半] |
| **AC-12** | S5 | 震動滑桿極值 | 設 0 → 觸發 `hero._shake(0.3)`，讀 `camera.offset` 10 幀；設 100 → 同 | 0 時 `offset == Vector2.ZERO`；100 時非零且 ≤ 原值 | [CI] |
| **AC-13** | S5 | `shake(power, duration)` falloff 正確性 | probe：`shake(10.0, 0.55)` 後逐幀讀 `camera.offset.length()` | 起始振幅 ≤ `10.0`（修前為 25.0 級），且單調衰減至 0.55s 歸零 | [CI] |
| **AC-14** | S6 | 三檔同場景對照 | 同 seed 同波次，分別 `fx_level = 0/1/2` 截圖 | 最小檔仍能看見：預警（若已實作）+ `hit` + `muzzle_flash`；氛圍層消失 | [目視] |
| **AC-15** | S6 | 最小檔白名單 | probe：`fx_level=2` 後對 `data/vfx/manifest.json` 全部 254 key 逐一 `Fx.has_effect`/`play_sprite_effect` | 白名單外全部 `null`（不建立節點） | [CI] |
| **AC-16** | S6 | 特效節點數預算 | 同場景 10 s，統計 `current_scene` 子節點峰值 | `fx_level=2` 時 ≤ `fx_level=0` 的 40% | [CI] |
| **AC-17** | S7 | 3 檔 1600×900 無破版 | 分別在封面、HUD、星盤、卡牌、事件、對話 6 個面截 3 檔 | 無文字溢出/被裁；`ScrollContainer` 可滾到最後一行 | [目視] |
| **AC-18** | S7 | 縮放後 9-slice 不破角 | 取 `panel()`／`card()` 在 150% 的文字最大的面板 | 角花未拉伸（比對四角像素） | [CI] |
| **AC-19** | S8 | HUD 底板不透明度 | probe 讀 `PanelContainer.self_modulate.a` | ∈[0.85, 1.0] | [CI] |
| **AC-20** | S8 | 最亮／最暗戰場各 1 張 | 挑 moss 苔綠地磚與 void 暗底各一 | HUD 文字 4.5:1 判定用取樣（Pillow 取「底板色→字色」最亮/最暗像素） | [目視] |
| **AC-21** | S8 | 低對比色全數移除 | grep `#6f8194`、`#5d6f82` | 0 筆 | [CI] |
| **AC-22** | S10 | **34 個 action** 均在 InputMap 且可重綁（含 `crystal_active`=C、`panel_shop`=B）；**13 條面板局部鍵豁免**（I-09b）不計入 | probe 讀 `InputMap.action_get_events()`；逐個重綁到冷門鍵再 `is_action_pressed` | 34/34 有主鍵；`move_*` 各 2 鍵（WASD + 方向鍵）；`crystal_active`=C、`panel_shop`=B 且可改 | [CI] |
| **AC-23** | S10 | 重綁後行為不變／可改鍵 | 對 `move_up` 改綁 `KEY_I` → 檢查 `hero` 位移方向 | 行為跟新鍵 | [半] |
| **AC-24** | S10 | 隨時暫停凍結 | 戰鬥中按 Esc → 取 2 s 內 `Engine.time_scale` 與 `waves.current_wave`／`skill_runtime` 冷卻、VFX tween 值 | 全凍結；再按 Esc 恢復 | [CI] |
| **AC-25** | S10 | HUD 說明文字隨鍵位更新 | 改鍵後讀 `hud.gd:221` 的字串 | 字串為新鍵名 | [CI] |
| **AC-26** | S12 | Boss 血條顏色與亮邊 | 進 Boss 波；Pillow 取血條填充色與 1px 邊 | 填充 `#9A78B8`；邊 `#E4ECEF`；對比 4.46／13.61 | [半] |
| **AC-27** | S12 | Boss 血條素材主色 | Pillow 統計 `bar_fill_boss.png` 众數色 | `#9A78B8`（改前 `#7E6098`） | [CI] |
| **AC-28** | S8/S1 | 星盤鎖定態可見性 | 進星盤、截「未解鎖」節點；Pillow 取節點邊 vs 面板 | 邊色對面板 ≥3:1（現 1.61 ❌） | [CI] |
| **AC-29** | 全 | `ui.cfg` 持久化 | 設定 8 項 → 重啟 → 讀回 | 值一致；缺鍵回落預設；壞檔不影響 `meta.cfg` | [CI] |
| **AC-30** | 全 | 無回歸 | 既有 probe：`acceptance_probe`／`ui_probe`／`talent_probe`／`meta_cache_probe` | PASS 數不下降（30/39/88/27） | [CI] |

### 7.2 覆蓋度自查

| 必過項 | 對應測試 |
|---|---|
| S1 | AC-01、AC-02、AC-20、AC-28 |
| S2 | AC-08 |
| S3 | AC-06、AC-07 |
| S4 | AC-09、AC-10、AC-11 |
| S5 | AC-12、AC-13 |
| S6 | AC-11、AC-14、AC-15、AC-16 |
| S7 | AC-05、AC-17、AC-18 |
| S8 | AC-19、AC-20、AC-21 |
| S9 | AC-03 |
| S10 | AC-22、AC-23、AC-24、AC-25 |
| S11 | AC-04 |
| S12 | AC-26、AC-27 |
| 持久化 | AC-29、AC-30 |

**12/12 有覆蓋**；[CI] 20 條、[半] 6 條、[目視] 4 條。

---

## 8. 發布後擴展（★ 三項範圍）

這三項**不阻塞 1.0**，但鍵位（A-10~A-12）與實作位先預留，避免日後改存檔結構。

### ★1 音效字幕（`sfx_captions`）

- **範圍**：只做**事件級**字幕（不是逐個音效）。初始 6 條：`boss 登場`、`波次開始`、`箭塔癱瘓`、`水晶碎裂`、`英雄倒下`、`擊殺首領`。
- **呈現**：畫面右下角固定區 2 行（圖標 24×24 + ≤12 字短句），`a` 跟 A-07 同源；不出現就消失，不相取代 `hud._hint`。
- **來源**：`sfx.gd:5-18` 已 preload 的 14 個 wav（無需新音訊）；文字取自 `hud.flash_alert` 既有的標題字串 → **零新文案**。
- **成本**：2 個圖標（首領/警報）＋ 1 個 HUD 小元件。

### ★2 慢速預警（`slow_telegraph`）

- **範圍**：`預警時長 × 1.5`，**純資料乘數**（不改美術、不改傷害）。只作用在「前搖/預警」窗口，不含命中後僵直。
- **前置**：**E-7 預警層必須先做**（現況 `scripts/` 無預警實作，見 §0 第 8 條；`03-architecture.md` §11 R11 已登記無預警 z 通道）。
- **驗收**：預警幀數由「N」變「ceil(N×1.5)」；命中時刻同步後移；傷害值與 DPS 不變（需 1 個 probe 讀 `telegraph_duration` 與 `hit_time`）。

### ★3 章節旁白（`chapter_narration`）

- **範圍**：**只做章節開場與 Boss 登場**（`ui_cinematic.gd:162/203` 兩個入口），用預錄語音或 TTS 讀 `_banner_sub` 的文字。
- **不做**：全程旁白、螢幕閱讀（與 §6.1/§6.7 一致）。
- **依賴**：音訊授權（`assets/audio` 目前為 CC0，見 v2.1 G-3 已閉）；新增語音素材需重新走授權登記（G-1 類）。
- **字數**：旁白只讀 `waves.run_name()` / `act_name()` / `boss_ambush_label()` 這三段既有字串（`wave_manager.gd:168`、`main.gd:111`），**不新增文案**。

---

## 附錄 A · 參考實作（可複跑，離線）

> 建議落地為 `tools/check_a11y_palette.py`（工程擁有）。以下為完整可執行版本，**ΔE／對比數字以它為準**。

```python
# tools/check_a11y_palette.py  (Py 3.11, 無第三方依賴)
import itertools, numpy as np

def _s2l(c):  return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4

# Machado, Oliveira & Fernandes (2009), severity 1.0，作用於線性 sRGB
SIM = {
 "protan": np.array([[0.152286, 1.052583, -0.204868],
                     [0.114503, 0.786281,  0.099216],
                     [-0.003882, -0.048116, 1.051998]]),
 "deutan": np.array([[0.367322, 0.860646, -0.227968],
                     [0.280085, 0.672501,  0.047413],
                     [-0.011820, 0.042940, 0.968881]]),
 "tritan": np.array([[1.255528, -0.076749, -0.178779],
                     [-0.078411, 0.930809, 0.147602],
                     [0.004733, 0.691367,  0.303900]]),
}
M_RGB2XYZ = np.array([[0.4124564, 0.3575761, 0.1804375],
                      [0.2126729, 0.7151522, 0.0721750],
                      [0.0193339, 0.1191920, 0.9503041]])
WHITE = np.array([0.95047, 1.0, 1.08883])

def _lin(rgb): return np.array([_s2l(v) for v in rgb])

def simulate(rgb, mode):
    if mode == "normal": return rgb
    v = SIM[mode] @ _lin(rgb)
    v = np.clip(v, 0.0, 1.0)
    return tuple(12.92*c if c <= 0.0031308 else 1.055*c**(1/2.4)-0.055 for c in v)

def lab(rgb):
    xyz = (M_RGB2XYZ @ _lin(rgb)) / WHITE
    f = np.where(xyz > 216/24389, np.cbrt(xyz), (841/108)*xyz + 4/29)
    return np.array([116*f[1]-16, 500*(f[0]-f[1]), 200*(f[1]-f[2])])

def delta_e(a, b): return float(np.linalg.norm(lab(a) - lab(b)))

def rel_lum(rgb):
    v = _lin(rgb); return 0.2126*v[0] + 0.7152*v[1] + 0.0722*v[2]

def contrast(a, b):
    la, lb = rel_lum(a), rel_lum(b)
    hi, lo = max(la, lb), min(la, lb)
    return (hi + 0.05) / (lo + 0.05)

def hex2rgb(h): return tuple(int(h[i:i+2], 16) / 255 for i in (1, 3, 5))

def audit(palette_hex, mode, threshold=20.0):
    """回傳 (最小ΔE, 該配對, 全部 < threshold 的配對)"""
    pal = {k: hex2rgb(v) for k, v in palette_hex.items()}
    sim = {k: simulate(v, mode) for k, v in pal.items()}
    pairs = sorted((delta_e(sim[a], sim[b]), a, b) for a, b in itertools.combinations(pal, 2))
    bad = [(round(d, 1), a, b) for d, a, b in pairs if d < threshold]
    return round(pairs[0][0], 1), (pairs[0][1], pairs[0][2]), bad
```

**使用**：把 `02-art-bible-v2.md` §6.3 的 8 色與本文 §5.4 兩套 LUT 代入 `audit()`，對 4 個 mode 各跑一次；`bad` 必須為空（或只剩 §5.4 已註明的「無」相關豁免）。

---

## 附錄 B · 本文新增的實測數據（供交叉引用）

### B.1 對比度（WCAG 2.2 相對亮度公式）

| 前景 | 背景 `#17212B` | 背景 `#34434B` | 背景 `#52624E`（苔綠） |
|---|---:|---:|---:|
| `#E4ECEF`（text） | 13.61 | — | — |
| `#9FB3C8`（muted） | 7.57 | — | — |
| `#B79A60`（gold） | — | — | — |
| `#C86A54`（danger） | 4.38 | ~3.6 | — |
| `#9A78B8`（Boss 血條，D-3） | 4.46 | — | — |
| `#A98CC8`（替代字色） | 5.64 | — | — |
| `#7E6098`（舊 Boss 色） | 3.11 | — | — |
| 元素 風 | 12.02 | 7.56 | 4.82 |
| 元素 火 | 7.05 | 4.43 | **2.83** |
| 元素 冰 | 10.45 | 6.57 | 4.19 |
| 元素 雷 | 13.41 | 8.43 | 5.37 |
| 元素 毒 | 13.54 | 8.51 | 5.43 |
| 元素 光 | 15.21 | 9.56 | 6.10 |
| 元素 暗 | 4.68 | **2.94** | **1.88** |

**結論**：元素色**只能在深色面板上當圖形**（最小 4.68）；一旦疊在苔綠／石板藍地磚上（1.88–2.83）即失效 → 這就是 `hud.gd:274` 必須改的理由。

### B.2 低對比文字（實測 <4.5）

| 位置 | 顏色 | 對 `#17212B` | 用途 |
|---|---|---:|---|
| `inventory_panel.gd:145` | `#6f8194` | 4.07 | 空揹包提示 17px |
| `crystal_panel.gd:125` | `#6f8194` | 4.07 | 星盤不可購買文本 |
| `inventory_panel.gd:238` | `#5d6f82` | 3.15 | 「（空）」19px 按鈕字 |

### B.3 品級色在色盲下（`equipment.gd:8-12`）

| 視覺 | 最小配對 ΔE | 說明 |
|---|---|---|
| normal | 43.6（稀有–史詩） | 正常視覺可辨 |
| protan | 15.1（稀有–史詩）、15.8（精良–神話） | <20 → 需圖標兜底 |
| deutan | **3.0（稀有–史詩）**、25.5 | 紫↔藍塌陷 → 必加圖標 |
| tritan | 18.9（精良–稀有） | <20 |

### B.4 敵人類型 tint 在色盲下（`enemy.gd:153-181` 的 8 色）

| 視覺 | 最小配對 ΔE |
|---|---|
| protan | **2.4**（sapper_d ↔ elite） |
| deutan | **2.2**（sapper_a ↔ sapper_c） |
| tritan | **6.8**（grunt_b ↔ elite） |

**結論**：敵人 tint 在色盲下完全不可用（三種視覺都 <10）→ §5.6 的「危險度圖標」是**必要**不是加分。

### B.5 字號普查（`scripts/*.gd`，2026-12-24）

- 字號呼叫點：**92 個字號值**，取值集合 `{9,10,12,13,14,15,16,17,18,19,20,21,22,24,26,28,30,32}`
- **< 16px：26 處**（Label/Button **19** + canvas `draw_string` **7**）
  - `hud.gd` 4（75, 94, 97, 101）
  - `talent_panel.gd` 11（219, 237, 247, 256, 268, 271, 339, 369, 391, 473, 477）
  - `talent_chart.gd` 5（1028, 1584→1587/1589, 1607, 1681, 1915）
  - `talent_branch_item.gd` 2（125, 147）
  - `cover_screen.gd` 2（224, 249）
  - `story_dialogue.gd` 1（112）
  - `pickup.gd` 1（32）
- 為 12 整數倍的字號僅 `12` 與 `24`（占極少數）→ 像素字完美顯示目前僅少數標籤。

### B.6 輸入硬編碼

- `InputMap` 出現次數：**0**
- 硬編碼 `KEY_*`／`MOUSE_BUTTON_*`：**55 行 / 9 個腳本**（`hero.gd`、`main_input.gd`、`talent_chart.gd`、`talent_panel.gd`、`talent_branch_item.gd`、`card_panel.gd`、`story_dialogue.gd`、`cover_info_panel.gd`、`cover_screen.gd`）
- `Input.is_physical_key_pressed`：`hero.gd:216-219, 252-253`；`Input.is_mouse_button_pressed`：`hero.gd:237, 239`

---

## 附錄 C · 缺口、風險與待確認

| # | 項 | 說明 | 需要誰決定 |
|---|---|---|---|
| C-1 | **★3 項的定義** | §6.1 寫「Comprehensive 只取 3 項」，§6.7 只標 2 個 ★。本文補第 3 項為「章節旁白」，並明示「全程旁白」不做。 | ✅ **用戶已裁定採納（2026-12-24）** → 三項＝音效字幕／慢速預警／章節旁白 |
| C-2 | **A-06 字幕的語義** | 無語音時，「關字幕」不能隱藏對白本體 → 本文裁定只關演出副標／提示列／播報第二行。 | ✅ **用戶已裁定採納（2026-12-24）** → 定稿，UX 文案照此 |
| C-3 | **新增第 12 個 autoload `Access`** | 已寫入 `03-architecture.md` §1.2 末段與 `ADR-006` 修正 A-1；`ADR-005` I-23 的「維持 11 個」限定為拆分範圍內（控制清單 C-04 已改寫）。 | ✅ **已關閉（工程核可 + 用戶裁定採納，2026-12-24）** |
| C-4 | **`user://ui.cfg` 未進架構文件** | `03-architecture.md` **§7.1 已補記**（路徑／格式／既有 `audio`·`story` section／UI 就地讀寫、無快取、無壞檔隔離／與 `meta.cfg` 隔離的理由），並新增控制項 **C-19**（設定一律寫 `ui.cfg`，不得寫 `meta.cfg`、不得開第三個設定檔）。工程同時記債-16：`SETTINGS_PATH` 兩處各宣告一次（`cover_screen.gd:7`、`cover_info_panel.gd:9`）。 | ✅ **已關閉**（債-16 併入 `Access` 落地時收） |
| C-5 | **像素字完美 vs 工作量** | 路線 A（像素字只整數倍 100%/200%、Noto 正文可 125/150%）vs 路線 B（92 處字號收斂到 12/24/36）。 | ✅ **用戶已裁定採納路線 A（2026-12-24）** → §4 I-05 已依此改寫，B 列 P2 |
| C-6 | **震動單位統一** | 遊戲內 0.09–0.45 vs 演出 14.0，且 `_apply_shake` falloff 誤用 `/0.22`。修法涉及 `camera_rig.gd:79-91` 與 `ui_cinematic.gd:220` 的數值調整（觀感回歸）。 | `engineering-lead`（數值由本文給建議） |
| C-7 | **Boss 血條素材改色未做** | `bar_fill_boss.png` 仍是 `#7E6098`。屬美術交付，需另開工作項（含改前/改後實機圖）。→ **規格已出：`04-asset-spec.md` §2**（三色替換 `#9A78B8`／`#5B466F`／保留 `#E89E7C`；1px `#E4ECEF` 亮邊不烘進 PNG）。 | 主理人派工（美術） |
| C-8 | **預警層（E-7）缺失** | 所有預警類條款目前 vacuous-pass；★2 慢速預警完全依賴它。 | `engineering-lead` |
| C-9 | **15 枚新圖標（7 元素 + 5 品級 + 3 tier）+ 1 危險度圖標** | 美術 backlog；需走 §5.2 入库三件套與 `art-asset-register.md` 登記。其中元素圖標是 S2/S3 的**強依賴**（沒有它，LUT 與三重編碼都只能靠文字）。→ **規格已出：`04-asset-spec.md` §1**（16 枚＝23 檔，含逐枚符號／對比／驗收／掛載點／排期）。 | 主理人派工（美術） |
| C-10 | **`ui.cfg` 壞檔處理** | 現 `cover_screen.gd:26-28` 忽略 `load()` 回傳值；需補「壞檔 → 用預設、不覆寫」。 | `engineering-lead` |
| C-11 | **局內改設定的入口** | A-02/A-03 在戰鬥中無入口（`hud.gd:209` 暫停面板無設定鈕）。 | `design-strategist`（UX 流程）+ `engineering-lead` |
| C-12 | **`cover_info_panel.gd:130` 文案漂移** | 「女劍士…可換裝覆蓋層」與 v2.1 §1 不符。 | `engineering-lead`／設計側 |
| C-13 | **`attack` 與 `attack_wave` 8 向逐字節相同（本輪新發現）** | `hero_attack_*.png` 與 `hero_attack_wave_*.png` 八個方向**位元組完全一致** → 48 表實際只有 **40 張唯一圖**；「48 表」的動作覆蓋數要打折。詳見 `04-asset-spec.md` §3.5。 | 主理人（是否併回 1 套／或重製 `attack_wave`） |
| C-14 | **`art-bible §8.8` 的 E-9 口徑要改（工程指出）** | `hero_dead_*.png` 是 4096×576 → `_frame_count()`（`hero.gd:479-485`）按 512 幀寬導出 **hframes=8**；設 `hframes=4` 會變 1024 寬「半幀＋半幀」。正確修法是「**截可播幀數到 4，hframes 留 8**」（`ADR-006` D-6）。 | 需主理人授權回改 `02-art-bible-v2.md` §8.8 一行（本輪硬約束不改） |
| C-15 | **`art-bible §8.5` 的「walk SW 仍派生幀」被本輪實測否證** | walk 八向共 **64 幀兩兩互異**；`SW` 與鏡像 `SE` 的逐幀平均差 **29.85**（非鏡像、非逐位派生）。→ 該 backlog 條目建議**撤銷**（撤回同批的「SW 原生覆蓋」），但需主理人批准後才回改 `art-bible` §8.5。詳見 `04-asset-spec.md` §3.4。 | 主理人（授權回改 art-bible） |

---

## 附錄 D · 移交 engineering 的實作清單（可直接當 backlog）

| 優先 | 編號 | 內容 | 對應必過項 | 檔案 | 估工 |
|---|---|---|---|---|---|
| **P0** | I-01 | `Access` autoload + `user://ui.cfg [access]` 讀寫 + 預設值 + `changed` 訊號 | 全部 | `scripts/access.gd`（新）、`project.godot:11-23` | 0.5d |
| **P0** | I-06 | 26 處字號 <16 → 16（機械替換） | S11 | 6 個腳本 | 0.3d |
| **P0** | I-07 | HUD 三叢集加底板 + 3 處低對比色 + `hud.gd:274` 改字色 | S8/S1 | `hud.gd`、`inventory_panel.gd`、`crystal_panel.gd` | 0.5d |
| **P0** | I-02 | `shake()` 乘 `Access.shake_scale()` + 修 falloff + 降 `ui_cinematic:220` | S5 | `camera_rig.gd:79-91`、`ui_cinematic.gd:220` | 0.3d |
| **P0** | I-04 | 閃光開關 7 條清單 | S4 | `hero_rig.gd`、`fx.gd`、`cover_screen.gd`、`scene_ambient.gd` | 0.5d |
| **P1** | I-03 | 3 檔特效強度（3 個閘口 + 白名單） | S6 | `fx.gd`、`scene_ambient.gd` | 1d |
| **P1** | I-05 | `Access.fs()` 接 92 處 + `fs_pixel()` + `hud.apply_text_scale()` | S7 | `ui_theme.gd` 主，其餘機械 | 1d（路線 A） |
| **P1** | I-08 | LUT 注入 `Elements.color()` + 兩套色板 + 2 處字色改圖標位 | S3 | `elements.gd`、`hud.gd:274`、`loadout_panel.gd:120` | 0.5d + 美術圖標 |
| **P1** | I-09 | InputMap 遷移（34 action、7 改點、capture UI、說明文字動態化） | S10 | `hero.gd`、`main_input.gd`、5 個面板 | 1.5d |
| **P1** | I-10 | 字幕 3 處 + 背景 `ColorRect` | A-06/A-07 | `story_dialogue.gd`、`ui_cinematic.gd`、`hud.gd` | 0.3d |
| **P1** | I-11 | Boss 血條 HUD 元件 + 亮邊 + 數字（**依賴美術先改色**） | S12 | `hud.gd`、`main.gd:_refresh_hud` | 0.5d |
| **P1** | 探針 | `tools/a11y_probe.gd/.tscn` 覆蓋 AC-05/06/10/12/13/15/16/19/22/24/29 | — | `tools/` | 1d |
| **P2** | I-12 | 受擊方向指示 + 邊緣暗角 | S9 加強 | `hero.gd:636-659`、`hud.gd` | 0.5d |
| **P2** | I-13 | 暫停面板 → 無障礙設定入口 | A-02/A-03 觸達 | `hud.gd:195-211` | 0.3d |
| **P2** | ★ | A-10/11/12 三項（依賴 E-7 / 語音授權） | 擴展 | — | 2d |

**與既有 E 項的關係**：本清單是 `02-art-bible-v2.md` §7.4 / §8.8 的 **E-6** 的展開；不重複 E-1（`hero_roster`）、E-2（按需載入）、E-9/E-10（H0 動作）等項。E-6 的估工合計（P0+P1，不含 P2 與 ★）≈ **8.4 人日**。

---

## 引用清單（本文讀過並引用的檔案）

`docs/studio/02-art-bible-v2.md`（§6.1-§6.8、§7.4、§8.8）· `docs/studio/01-design-baseline.md`（§2.7）· `docs/studio/03-architecture.md`（§1、§7、§10、§11）· `docs/studio/adr/ADR-001..005`（檔名核對）· `scripts/`：`access`(待建)、`camera_rig.gd`、`card_panel.gd`、`cards.gd`、`cover_info_panel.gd`、`cover_screen.gd`、`crystal.gd`、`crystal_panel.gd`、`elements.gd`、`enemy.gd`、`enemy_shot.gd`、`equipment.gd`、`event_panel.gd`、`fx.gd`、`hero.gd`、`hero_rig.gd`、`hud.gd`、`inventory_panel.gd`、`loadout_panel.gd`、`main.gd`、`main_input.gd`、`meta.gd`、`pixel_label.gd`、`pickup.gd`、`projectile.gd`、`run_summary_panel.gd`、`scene_ambient.gd`、`skill_fx.gd`、`skill_runtime.gd`、`story_dialogue.gd`、`talent_branch_item.gd`、`talent_chart.gd`、`talent_panel.gd`、`talent_style.gd`、`ui_cinematic.gd`、`ui_theme.gd`、`ui_transition.gd` · `data/`：`skills.json`、`vfx/manifest.json`、`talents/*.json`、`scene_ambient.json`、`talents/index.json` · `project.godot` · `assets/ui/bar_fill_*.png`（像素採樣） · `tools/README.md`

*本文件為 STAGE3-ACCESS（Task #9）唯一產出，路徑 `docs/studio/03-accessibility-spec.md`。未修改任何既有檔案、未執行任何 git 操作。*
