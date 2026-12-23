# MagicPixel 粒子特效適配評估

> **歷史評估（路線 B 重構前）**：文中「3D mesh / Sprite3D / CPUParticles3D」描述已不適用於現行 2D 等角戰場。已落地的特效清單與接入點見 [skill-vfx-expansion-plan.md](skill-vfx-expansion-plan.md)、`data/vfx/manifest.json` 與 `assets/fx/skills/`。

參考庫：[MagicPixel 粒子特效](https://magicpixel.art/particles)

程序化特效工作台：[AlanUncommon/anormal-vfx-pix](https://github.com/AlanUncommon/anormal-vfx-pix)

## 結論

**適合本專案，建議按戰鬥用途逐項接入。** 正式方向是高精度像素畫、等角斜角 2.5D、角色 8 向；MagicPixel 的像素特效可作為技能、武器、命中與掉落效果來源，前提是實際素材的像素密度、色票和輪廓簇符合 [統一美術方向](art-direction.md)。現有 `Fx` 以 3D mesh、shader quad 與 CPUParticles3D 程式生成效果。逐格序列適合作短生命週期的 Sprite3D；環境循環特效再考慮 GPUParticles3D。

**Anormal VFX Pix 適合製作可控的大招與複合技能。** 它提供色板、元素粒子、動態修飾、形態白模分層，並能輸出透明 PNG 精靈表；對本專案建議先把它當離線/本機美術工作台，不把整個 React/Electron 工作台或 JS SDK 當 Godot 執行時依賴。曲線和時間軸可用來設計起手、聚集、爆發等節奏；需要依玩家方向/目標即時計算的彈道仍由 Godot 戰鬥程式控制，避免把命中判定烘焙在美術動畫裡。README 標示主倉庫採 MIT，並另列第三方 NOTICE；若移植任何 SDK 程式碼，需一併核對該檔的來源註記和第三方授權。

網站目前描述提供多種預設特效與調整/匯出能力。正式放進專案前，需從帳戶匯出實際 PNG/動畫資料，核對素材授權，並在遊戲畫面確認像素密度、palette、縮放和可讀性。本工作區目前沒有這些匯出素材，因此尚未把網頁預覽圖或外部素材複製進遊戲。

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

1. 匯出透明背景的逐格 PNG Sprite Sheet；為符合目前播放器，先用等寬等高影格、單行或緊密無間距列排，不裁切單格、不留影格間距；記錄單格寬高、列數、幀數、FPS 和是否循環。若使用自訂網格/裁邊/間距，須先轉成緊密等格圖或擴充播放器讀取 atlas 資料。
2. 一次性效果用 `AnimatedSprite3D` 或 `Sprite3D` atlas 播放器，播完自動釋放；在世界座標定位，面向目前相機或固定朝上，避免遮住地面命中資訊。
3. 貼圖使用 nearest filter；縮放優先整數倍率，維持角色原生像素密度；不要加模糊或過量 Bloom。
4. 元素特效優先用同一素材的 palette 變體或少量離散色調，保持像素簇輪廓和全域色票。
5. 做低/高同屏效果壓力檢視；對小怪連續命中限制同位置重播，循環特效以節點數和距離裁切控制成本。

目前 `Fx` 有 `register_sprite_sheet()` / `play_sprite_effect()` 播放接口，並載入 `data/vfx/manifest.json`。每個效果在 manifest 記錄 PNG 路徑、單格寬高、影格數、FPS、Godot `pixel_size` 和是否循環；素材缺少、關閉或格式不符時沿用 shader/CPU fallback。逐列等格 PNG 會註冊為 AnimatedSprite3D，採 nearest filter 和相機 billboard；一次性動畫播完後釋放。`Fx.arc()`、`Fx.muzzle()`、`Fx.impact()` 會優先播放 `slash`、`muzzle_flash`、`hit`；拾取、敵人死亡、水晶碎裂會找 `gem_burst`、`explosion`、`shatter`。目前 manifest 是空表，等待第一批匯出素材。

```json
{
  "effects": {
    "slash": {
      "enabled": true,
      "path": "res://assets/fx/slash.png",
      "frame_size": [128, 128],
      "frame_count": 8,
      "fps": 24,
      "pixel_size": 0.018,
      "loop": false
    }
  }
}
```

以上尺寸只是欄位示例；填入時要使用實際匯出格尺寸和畫面比例。Anormal 若輸出音效 WAV，可獨立放進 `assets/audio` 並由 `Sfx` 登記，不將音效播放綁死在視覺節點生命週期。

## 整合狀態

- 已盤點適配用途，對應到現有戰鬥入口。
- Anormal VFX Pix 已納入大招/複合技能製作候選；建議第一個試做「蓄力聚劍 → 劍陣收束 → 巨劍斬落」，再擴成可重用的元素變體。
- Godot 的 sprite-sheet manifest 載入入口已接好，實際特效 PNG/WAV 尚未匯入。
- 專案現有程式特效仍保留為即時 fallback；外部素材匯出後逐個替換，避免素材缺失時技能無回饋。
- 待取得素材：Slash、Wind blades、Hit、Element projectile/impact、Shatter、Gem burst、Explosion、Heal/Sparkle。
- 驗收：近戰/劍氣朝向正確、命中點對齊、像素簇與色票符合全域美術、敵人密集時不遮畫面、播完節點釋放、切換素材不改變戰鬥數值。

## 參考來源

- [粒子特效庫](https://magicpixel.art/particles)：分類與預覽，例如 Slash、Wind blades、Hit、Muzzle flash、Shatter、Explosion。
- [MagicPixel 首頁](https://magicpixel.art/)：說明預設特效庫、編輯與匯出能力。
- [精靈表生成/匯出](https://magicpixel.art/sprite-sheet-generator)：說明精靈表匯出格式與引擎用途。
- [MagicPixel 服務條款](https://magicpixel.art/tos)：實際匯入前需核對帳戶及素材條款。
- [Anormal VFX Pix](https://github.com/AlanUncommon/anormal-vfx-pix)：README 說明 PNG 精靈表/WAV 匯出；倉庫標示 MIT，第三方內容另見其 `NOTICE.md`。
