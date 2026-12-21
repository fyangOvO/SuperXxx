# Pixellab 動畫 1 向驗證評審 — walking / south（v1）

日期：2026-12-17　角色：`302739e6-16da-47b6-bd55-cebade86dc46`（v2 修握劍版）　花費：1 gen（餘 1）

## S1 結論

**動畫這一步技術上打通了：walking 模板 8 幀、1 gen/方向、腿部交替是真步態、握劍在動畫中沒有壞、放大後工程能原生接入（hframes=8、世界高 2.304 不變）。** 問題只有一個：畫質降級（用戶已明確先別管）。按 8–16 gen 全量预算规划时，这一向是可行的最小验证单元。

## S2 工具路徑與成本（官方口徑，已核）

| 動畫路徑 | 成本/方向 | 適合度 |
|---|---|---|
| pixminimax + template_action=walking | **1 gen**（8 幀，180² 畫布） | ✅ 本次選用，最省 |
| v3 自訂 action_description | 4 gen（128px 角色生成畫布涨到~172px） | ✗ 餘額不足 |
| skeleton-v3 模板 | 3 gen/方向 | ✗ 餘額不足 |
| template clip（`template_animation_id`） | 一次動全部 8 向，但按每向計費 | 全量時可考慮 |

- 提交：`animate_character(character_id=..., template_action="walking", directions=["south"], mode="pixminimax")`
- job group：`09623778-8cfb-4cea-a730-98b6b92e7da9`，可直接 `animation_group_id` 追加其餘 7 向，保持同一動畫組。

## S3 產出檔案

| 檔案 | 說明 |
|---|---|
| `design/reference/pixellab_test/anim_v1/south/0..7.png` | 8 幀原始圖，180×180 |
| `design/reference/pixellab_test/anim_v1/walk_S_8f_sheet.png` | 8 幀並排對照圖 |
| `design/reference/pixellab_test/anim_v1/grip_compare.png` | 靜態錨點 vs f0/f3/f7 握劍並排特寫 |
| `design/reference/pixellab_test/anim_v1/upscale/hero_walk_S_8f.png` | 放大後工程幀：**4096×1152，hframes=8** |
| `tools/upscale_anim.py` | 動畫序列放大管線（逐幀底對齊 + 統一側擺錨點） |
| `tools/anim_probe.gd/.tscn` | 接入驗證探針（只放斜向，不碰正向追蹤檔） |

## S4 幀品質驗收（原始像素態）

| 項目 | 實測 | 判定 |
|---|---|---|
| 幀數 | 8（0..7） | ✅ |
| 畫布 | 180×180（角色+動作空間） | ✅ |
| 腳底基線 | f0/f1=156、f3/f7=151，漂移 **5px** | 走路輕微抬腳，正常；放大時已逐幀底對齊到 y=940 消除抖動 |
| 幀間差異分佈 | 集中在 y 段 3–4（約 90–150px，腿部），上半身近乎不動 | ✅ 真步態，不是整圖平移 |
| 握劍 | 並排特寫：f0/f3/f7 拳頭包握把、護手貼拳下，與靜態錨點一致 | ✅ 動畫沒有把修好的握劍畫壞 |
| 精度 | 色數 37–41、同色相鄰 52–55%、劇變 31–35%、孤立 38–41% | ⚠️ 降級，與 v2 靜態圖同源（128 小畫布 + 動畫重繪），用戶已決定先別管 |

**一個先前誤判要記住**：我最初看縮略圖以為「手又沒握住劍」，放大 8× 並排後確認是握住的——縮略圖的手/護手重疊造成分離錯覺。**判定握劍必須看放大特寫，不看縮略圖。**

## S5 放大管線（與靜態圖的差異）

pixminimax 動畫幀是 **180×180**（比靜態 128² 大），主體高 125–129px。管線：
- 逐幀裁 bbox → 整數 **5× NEAREST** → 貼入 512×1152，**腳底逐幀對齊 y=940**（消除了 5px 漂移）
- 水平用「目標幀居中 + 相對側擺偏移」：貼入 x=28–84（56px 幅度，保留走路側擺，不是逐幀強制居中）
- 8 幀橫排 → **4096×1152**，`hero.gd` 按圖寬/512 自動識別為 8 幀

**踩坑**：第一版腳本用「源中心×倍數」（103×5=515>512）導致所有幀被擠到右邊界、角色左右晃 140px；已修正為目標幀居中。

## S6 工程接入驗證（headless）

探針只臨時放 `hero_walk_SE.png`（斜向新增檔，避開 git 追蹤的正向 S/E/N/W），強制 SE 觸發整圖路徑：

```
texture=4096x1152 幀寬=512 幀數=8 OK
facing=SE layered=false（整圖路徑）
body tex=4096x1152 hframes=8 pixel_size=0.00200 世界高=2.304
幀數 OK / 世界高 OK
```

臨時圖已精確檔名清理；正向三張 `.import` 被 Godot 重導入改了換行符，已 `git checkout HEAD` 還原，`git status` 確認 assets 完全乾淨、無殘留進程。

## S7 全量 8 向的帳（下一步）

| 項目 | 成本 | 餘額 1 gen 夠嗎 |
|---|---|---|
| 追加其餘 7 向 walking（pixminimax 1 gen/向） | 7 gen | ✗ 需補額度 |
| 其餘動作（idle/attack/hurt/death × 8 向） | 8–16 gen+ | ✗ |

追加用 `animation_group_id=09623778-8cfb-4cea-a730-98b6b92e7da9` + `animation_name="hero_walk_S_validation"`（群組名不會自動繼承，必須重傳），可保持這 8 向是同一動畫組。

**結論**：1 向驗證成功，剩下 7 向 + 其餘動作全部卡在額度（餘 1 gen）。用戶需補額度才能繼續；本次沒有亂燒最後 1 gen。
