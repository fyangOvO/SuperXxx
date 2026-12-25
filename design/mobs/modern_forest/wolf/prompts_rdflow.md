# 森林狼 `wolf`（1.0 現代·森林／第一主题第一隻小怪）— RD Flow 64 四動作提示詞

- 造型錨點：`assets/sprites/wolf_idle.png` F0（側身朝右 3/4、深藍灰主毛、灰白吻部、紅眼、舊金頸圈＋青色吊牌）
- 工具：`D:/ui工具/Retro-Diffusionrd-flow-64/generate.py`（120–200 詞、提案式描述、禁 `pixel art / sprite / 64x64`、預設透明）
- 動作範圍：僅 **walk / attack / hurt / dead（死亡倒地消散）**；不做 idle（沿用現役 idle）、不做精英／Boss／英雄
- 接入門檻：先比對現役 768² 表，確認造型、色票、剪影一致且實機可讀才覆蓋 `assets/sprites/wolf_*.png`
- 現役規格：`wolf_walk` 6144×768（8 幀）、`wolf_attack` 3840×768（5 幀）、`wolf_hurt/death` 3072×768（4 幀）；`scripts/enemy.gd` 用 `WOLF_SCALE=0.20`、`WOLF_OFFSET_Y=-55`、基線 y=660

## 鎖定色票（15 色，森林全域＋狼 26 色鎖代表色）

```text
#0D1F2D,#1A2B37,#24363D,#314349,#475C61,#588080,#A7D6D2,#17212B,#34434B,#52624E,#4D8280,#B79A60,#E7B650,#9F6831,#A9654E
```

## walk（先跑此動作驗造型）

```text
A single forest wolf walks in profile facing right, a lean medium-sized quadruped with a long bushy tail. Pointed upright ears with darker inner shadow, a narrow wedge-shaped muzzle in pale silver-grey, one small bright red eye, and a thick old-gold collar around the neck with a small pale cyan tag hanging beneath it. Dark blue-grey fur covers the back, shoulders and tail, with deeper navy legs and paws, a pale grey chest and muzzle, and cool teal highlights along the upper spine. The right foreleg is lifted forward mid-stride, the left hind leg pushes off behind, the other two paws stay near the ground, and the bushy tail streams back slightly raised. The head is held level facing right, the body horizontal and balanced. The view is a side three-quarter full-body angle, centred, filling roughly two-thirds of the frame. The whole wolf is visible with a clear margin on every side and nothing cut off. The background is transparent. A bold dark midnight blue-grey outline surrounds the silhouette, with flat two-tone shading, cool upper-left light, and a limited palette of deep navy, slate blue-grey, cool teal, pale grey, old gold and one red eye accent.
```

## attack

```text
A single forest wolf lunges forward in profile facing right, a lean medium-sized quadruped with a long bushy tail. Pointed ears pitched forward, a narrow wedge-shaped muzzle in pale silver-grey open wide to show dark gums and small sharp white teeth, one small bright red eye, and a thick old-gold collar around the neck with a small pale cyan tag swinging beneath it. Dark blue-grey fur covers the back, shoulders and tail, with deeper navy legs and paws, a pale grey chest and muzzle, and cool teal highlights along the upper spine. Both forelegs stretch forward and slightly upward toward the right, the hind legs push off behind, the body is tilted upward in a forward leap, and the bushy tail streams straight back. The view is a side three-quarter full-body angle, centred, filling roughly two-thirds of the frame. The whole wolf is visible with a clear margin on every side and nothing cut off. The background is transparent. A bold dark midnight blue-grey outline surrounds the silhouette, with flat two-tone shading, cool upper-left light, and a limited palette of deep navy, slate blue-grey, cool teal, pale grey, old gold and one red eye accent.
```

## hurt

```text
A single forest wolf recoils backward in profile facing right, a lean medium-sized quadruped with a long bushy tail. Pointed ears flattened back, a narrow wedge-shaped muzzle in pale silver-grey tilted upward, mouth slightly open, one small bright red eye narrowed, and a thick old-gold collar askew around the neck with its small pale cyan tag. Dark blue-grey fur covers the back, shoulders and tail, with deeper navy legs and paws, a pale grey chest and muzzle, and cool teal highlights along the upper spine. The forelegs are drawn back and tucked under the chest, the hind legs brace wide, the shoulders hunch, and the bushy tail drops low and tight against the body. The head jerks up and back while the body stays braced. The view is a side three-quarter full-body angle, centred, filling roughly two-thirds of the frame. The whole wolf is visible with a clear margin on every side and nothing cut off. The background is transparent. A bold dark midnight blue-grey outline surrounds the silhouette, with flat two-tone shading, cool upper-left light, and a limited palette of deep navy, slate blue-grey, cool teal, pale grey, old gold and one red eye accent.
```

## dead（倒地消散動作的關鍵姿態；末段淡出由組裝時 alpha 漸隱補足）

```text
A single forest wolf lies collapsed on its side in profile facing right, a lean medium-sized quadruped with a long bushy tail, motionless. Ears limp, a narrow wedge-shaped muzzle in pale silver-grey resting flat on the ground, mouth closed, the small red eye shut as a dark line, and a thick old-gold collar slack around the neck with a small pale cyan tag nearby. Dark blue-grey fur covers the back, shoulders and tail, with deeper navy legs, a pale grey chest, and cool teal spine highlights. All four legs sprawl loosely outward, the head lies low near the front paws, the spine curves gently, and the bushy tail lies limp and stretched behind. The body rests horizontally along the lower frame. The view is a side three-quarter full-body angle, centred, filling roughly two-thirds of the frame. The whole wolf is visible with a clear margin on every side and nothing cut off. The background is transparent. A bold dark midnight blue-grey outline surrounds the silhouette, with flat two-tone shading, cool upper-left light, and a limited palette of deep navy, slate blue-grey, cool teal, pale grey, old gold and one red eye accent.
```
