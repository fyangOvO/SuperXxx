# MagicPixel 粒子特效適配評估

參考庫：[MagicPixel 粒子特效](https://magicpixel.art/particles)

## 結論

**適合本專案，建議按戰鬥語義逐項接入。** 專案是 3D 地形 + 像素角色，現有 `Fx` 以 3D mesh、shader quad 與 CPUParticles3D 程式生成效果。MagicPixel 預設庫提供逐格像素動畫，能補足武器揮擊、元素命中、掉落等手繪輪廓；它不會自動成為 Godot 的 GPU/CPU 粒子系統，應作為短生命週期動畫 Sprite3D 使用，環境循環特效再考慮 GPUParticles3D。

網站目前描述約 200 個預設特效，支援調整 palette、size、speed，並標示預設效果需 MagicPixel 帳戶使用。網站另有動畫/精靈表匯出說明。正式放進專案前，需從帳戶匯出實際 PNG/動畫資料，核對該預設效果的使用條款，並保留來源/授權紀錄。本工作區目前沒有這些匯出素材，因此尚未把網頁預覽圖或外部素材複製進遊戲。

## 建議對應

| MagicPixel 效果 | 遊戲用途 | 現有程式入口 | 尺寸/呈現建議 |
|---|---|---|---|
| Slash | 英雄左鍵近戰刀光 | `Hero._melee()` / `Fx.arc()` | 地面斜向扇弧，短播 0.15–0.22 秒；不遮英雄 |
| Wind blades | 右鍵元素劍氣 | `Hero._wave()` / `Projectile` | 沿彈道朝向，逐格動畫與碰撞命中點分離 |
| Muzzle flash | 英雄劍氣與箭塔發射 | `Hero._wave()`、`ArrowTower` 攻擊處 | 小尺寸、0.06–0.12 秒，頻繁觸發需限制光照/粒子數 |
| Hit / Critical hit | 普通命中/暴擊 | `Projectile._physics_process()`、`Hero._melee()` | 命中位置播放一次；暴擊才用較大的星爆，避免每擊過亮 |
| Spiral fireball / Ice / Lightning / Electric | 元素彈道與元素命中 | `Projectile`、`Elements` | 以元素色盤統一色相；只替換視覺，不改傷害/狀態判定 |
| Shatter | 水晶碎裂/破壞 | `Crystal` 破裂訊號 | 大尺寸一次性碎片，碎片飛散方向由水晶中心向外 |
| Gem burst / Level up | 裝備掉落、升級/獎勵提示 | `Pickup`、英雄升級流程 | 金色掉落光點與升級光效分開，避免和傷害數字混淆 |
| Explosion / Big explosion | 小怪死亡、首領死亡 | `Enemy` 死亡流程 | 小怪用低密度小爆點；首領才用大爆炸，保留戰鬥視線 |
| Heal / Sparkle | 水晶修復、稀有裝備標記 | `Crystal` 修復、`Pickup` | 低頻循環，只在修復/稀有掉落期間存在，結束時釋放 |

## Godot 接入規格

1. 匯出透明背景的逐格 PNG Sprite Sheet；保留每格寬高、列數、幀數、FPS 與動畫是否循環的資訊。若匯出 ZIP JSON，先確認其 atlas 格式，再轉成 Godot `SpriteFrames` 或對應區域表。
2. 一次性效果用 `AnimatedSprite3D` 或 `Sprite3D` atlas 播放器，播完自動釋放；在世界座標定位，面向目前相機或固定朝上，避免遮住地面命中資訊。
3. 貼圖使用 nearest filter；縮放採整數像素倍數。維持角色原生像素密度，不用平滑縮放、模糊或過量 Bloom。
4. 元素變色優先選網站 palette 變體或少量離散色調，不把同一張素材拉成連續漸層，避免失去像素邊緣。
5. 做低/高同屏效果壓力檢視；對小怪連續命中限制同位置重播，循環特效以節點數和距離裁切控制成本。

專案 `Fx` 已加上可選的 `register_sprite_sheet()` / `play_sprite_effect()` 接口：逐列等格 PNG 可註冊為 AnimatedSprite3D，採 nearest filter 和相機 billboard，一次性動畫會在播完後釋放。`Fx.arc()`、`Fx.muzzle()`、`Fx.impact()` 會優先播放 `slash`、`muzzle_flash`、`hit`；裝備拾取、敵人死亡、水晶碎裂會優先找 `gem_burst`、`explosion`、`shatter`。素材尚未註冊時，各入口保留原本 shader/CPU 粒子 fallback。若匯出使用非等格或多段 clip，需依匯出 JSON 做 atlas 對應後再播放；此接口不假設未確認的 JSON schema。

## 整合狀態

- 已盤點適配用途，對應到現有戰鬥入口。
- 專案現有程式特效仍保留為即時 fallback；外部素材匯出後逐個替換，避免素材缺失時技能無回饋。
- 待取得素材：Slash、Wind blades、Hit、Element projectile/impact、Shatter、Gem burst、Explosion、Heal/Sparkle。
- 驗收：近戰/劍氣朝向正確、命中點對齊、像素不糊、敵人密集時不遮畫面、播完節點釋放、切換素材不改變戰鬥數值。

## 參考來源

- [粒子特效庫](https://magicpixel.art/particles)：分類與預覽，例如 Slash、Wind blades、Hit、Muzzle flash、Shatter、Explosion。
- [MagicPixel 首頁](https://magicpixel.art/)：說明預設特效庫、編輯與匯出能力。
- [精靈表生成/匯出](https://magicpixel.art/sprite-sheet-generator)：說明精靈表匯出格式與引擎用途。
- [MagicPixel 服務條款](https://magicpixel.art/tos)：實際匯入前需核對帳戶及素材條款。
