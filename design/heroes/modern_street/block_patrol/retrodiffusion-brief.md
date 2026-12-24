# H1 街區巡防員｜8 向原畫開跑包（retrodiffusion）

- 建立：2026-12-24 11:30
- 目的：在**新開對話**熱載入 `mcp__retrodiffusion__*` 後，零 friction 直接產出 H1 的 8 向 128px 原生像素原畫。
- **授權實測（11:31）**：本機 OAuth `accessToken` 的 `expiresAt=2026-12-24 10:55:09 +08:00`（已過期），且無 refresh token 欄位；端點無授權回 `401 {"error":"unauthorized","error_description":"Authentication required. Complete OAuth sign-in or send Authorization: Bearer <rdpk-api-key>"}`。若新對話首呼 401，請重新完成 OAuth 或提供 `rdpk-api-key`（可寫入 `mcp.json` 的 `headers.Authorization: Bearer <rdpk-api-key>`）。
- 造型錨點：`design/heroes/modern_street/block_patrol/H1_block_patrol.png`（ImageGen 2K，概念 PASS；**不進 `assets/sprites/`**）
- 權威規格：`design/theme-hero-asset-plan.md` §四、`design/art-direction.md`、`design/art-prompt-guardrails.md`

## 一、新對話第一句（直接複製）

```text
本專案 D:/超級混亂 已為 retrodiffusion MCP 完成 OAuth。請先列出 mcp__retrodiffusion__* 工具並選出能做「8 方向角色像素原畫 / image-to-pixel-art」的工具，然後按 design/heroes/modern_street/block_patrol/retrodiffusion-brief.md 產出 H1 街區巡防員的 8 向原畫到 rotations/，逐張跑 QA 後回報。若回 401，請改用 reconnect_plugin 重新授權 retrodiffusion。
```

## 二、8 向定義與輸出命名

方向順序與 `assets/sprites/hero_<action>_<FACING>.png` 一致，**8 向全原畫、禁鏡像補向**：

| 方向 | 檔名 | 視角說明 |
|---|---|---|
| S | `H1_S.png` | 正面面向鏡頭，盾在畫面右、電擊棍在畫面左 |
| SE | `H1_SE.png` | 右前 3/4，盾偏前景 |
| E | `H1_E.png` | 右側面，盾朝前、棍在身後 |
| NE | `H1_NE.png` | 右後 3/4，可見肩燈與盾背帶 |
| N | `H1_N.png` | 背面，防暴盔後腦＋背上盾帶 |
| NW | `H1_NW.png` | 左後 3/4，棍在身後 |
| W | `H1_W.png` | 左側面，電擊棍朝前 |
| SW | `H1_SW.png` | 左前 3/4，棍偏前景 |

- 輸出目錄：`D:/超級混亂/design/heroes/modern_street/block_patrol/rotations/`
- 尺寸：**128×128 原生像素格**，RGBA 真透明，≤72 色，無半透明抗鋸齒邊
- 腳底基線一致、1–2px 貼地陰影、左上 315° 冷主光、深藍灰選擇性輪廓

## 三、造型與色票（8 向一致性鎖）

- 單人全身、中立站姿、低角度 3/4 等距視角（與 H0 赤瞳戰猴同一鏡頭語言）
- 深藍灰戰術夾克＋反光琥珀警示條＋肩燈；半面防暴盔、冷青面罩
- **左手重型矩形防暴盾**（盾邊冷青離散像素光帶）、**右手電擊警棍**；舊化腰帶、結實靴、短髮
- 辨識色：警示琥珀 `#E0A458`；全域色票：夜幕藍灰 `#17212B`、石板藍 `#34434B`、苔蘚綠 `#52624E`、冷青 `#4D8280`、水晶冰藍 `#A5D7D8`、舊金 `#B79A60`
- 盾牌冷青光須為**離散像素色帶**，禁柔光／平滑漸層；琥珀反光條縮為 1–2px 像素簇；眼睛補 6 層（眼眶／眼白／深淺虹膜／瞳孔／冷白高光／下瞼反光）

## 四、英文提示詞主體（可配合工具參數調整）

```text
128x128 native pixel-art character sprite, full body, neutral standing pose, isometric 3/4 camera angle, dark-fantasy isometric 2D tower-defense survival game hero: 'Block Patrol / Neon Shield', a city district patrol officer. Dark navy-blue tactical jacket with reflective amber warning stripes, small shoulder beacon lamp, half-face riot helmet with cold cyan visor, heavy rectangular riot shield in LEFT hand, electrified baton in RIGHT hand, worn utility belt, sturdy boots, short practical hair. Cool top-left 315-degree key light, selective deep blue-grey outlines, crisp discrete pixel clusters, no anti-aliasing, no dithering, transparent background, discrete color bands only, palette: #17212B #34434B #52624E #4D8280 #A5D7D8 #B79A60 #E0A458, max 72 colors, 6-layer readable eyes, 1-2px grounded shadow, feet aligned on baseline.
```

負面：`no text, no watermark, no checkerboard, no UI, no multiple characters, no floating weapons, no smooth gradient, no soft glow, no mirrored directions, no half-transparent edges, no floor plane`

## 五、QA 硬門檻（逐張量測，寫入 `QA.json`）

1. 8 張皆存在、皆 128×128、RGBA、真透明；色數 ≤72；無半透明抗鋸齒邊。
2. 無棋盤假透明／角標／水印／大面積陰影；貼地陰影 1–2px。
3. 8 向剪影與姿態各異（非鏡像）；盾固定在左手、警棍固定在右手，8 向一致。
4. 腳底基線對齊；眼睛 6 層可辨（在 128px 下放大 4× 目視）。
5. 合成進 Godot 實機畫面，與 H0 赤瞳戰猴像素密度一致。

## 六、通過後接續（不需新工具）

- 8 向原畫 PASS → 用 `tools/build_pixellab_hero_a0.py` 泛化版組裝 48 張 `hero_<action>_<FACING>.png` 入 `assets/sprites/`（6 動作 × 8 向，4096×576 / 8 幀 @ 512×576 / 基線 y=518），`walk` 為靜幀＋運動場派生、後續換原生；
- 更新 `design/art-asset-register.md`（來源／工具／生成 ID／授權／接入狀態）、`design/assets-inventory.md`、`design/theme-hero-asset-plan.md` §六、`design/pixellab-daily-log.md`。
- 生成紀錄寫入 `metadata.json`（工具、生成 ID、成本、額度／授權來源）。
