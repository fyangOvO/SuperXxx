# 森林狼 `wolf` — v2 修正版（深藍青主毛／收窄舊金頸圈／加厚輪廓）

- 修正來源：`candidates_rdflow/walk/wolf_ingame_compare.png`（v1 4000 主毛偏中性灰、頸圈偏亮橙、輪廓比現役薄）
- 對齊現役 26 色鎖：主毛 `#24363D`／`#283A40`／`#314349`、暗部 `#0D1F2D`／`#132330`、冷青中調 `#588080`、舊金 `#B79A60`、紅眼 `#A9654E`
- 色票移除亮橙 `#E7B650`／`#9F6831`，避免模型把頸圈畫成橘黃
- 四動作皆 120–200 詞、0 禁用詞；`run_mob.py` 已指向本檔

## 鎖定色票（15 色）

```text
#0D1F2D,#132330,#1A2B37,#24363D,#283A40,#314349,#475C61,#588080,#A7D6D2,#17212B,#34434B,#52624E,#4D8280,#B79A60,#A9654E
```

## walk

```text
A single forest wolf walks in profile facing right, a lean medium-sized quadruped with a long bushy tail. Pointed upright ears with darker inner shadow, a narrow wedge-shaped muzzle in pale silver-grey, one small bright red eye, and a slim muted antique-gold collar around the neck with a small pale cyan tag hanging beneath it. Deep blue-teal fur covers the back, shoulders and tail, with darker navy legs and paws, a pale grey chest and muzzle, and muted cool teal highlights along the upper spine. The right foreleg is lifted forward mid-stride, the left hind leg pushes off behind, the other two paws stay near the ground, and the bushy tail streams back slightly raised. The head is held level facing right, the body horizontal and balanced. The view is a side three-quarter full-body angle, centred, filling roughly two-thirds of the frame. The whole wolf is visible with a clear margin on every side. The background is transparent. A bold thick dark midnight blue-grey outline surrounds the silhouette and separates the limbs, with flat two-tone shading, cool upper-left light, and a limited palette dominated by deep blue-teal and navy with only small antique-gold, cool teal and one red eye accent.
```

## attack

```text
A single forest wolf lunges forward in profile facing right, a lean medium-sized quadruped with a long bushy tail. Pointed ears pitched forward, a narrow wedge-shaped muzzle in pale silver-grey open wide to show dark gums and small sharp white teeth, one small bright red eye, and a slim muted antique-gold collar around the neck with a small pale cyan tag swinging beneath it. Deep blue-teal fur covers the back, shoulders and tail, with darker navy legs and paws, a pale grey chest and muzzle, and muted cool teal highlights along the upper spine. Both forelegs stretch forward and slightly upward toward the right, the hind legs push off behind, the body is tilted upward in a forward leap, and the bushy tail streams straight back. The view is a side three-quarter full-body angle, centred, filling roughly two-thirds of the frame. The whole wolf is visible with a clear margin on every side. The background is transparent. A bold thick dark midnight blue-grey outline surrounds the silhouette and separates the limbs, with flat two-tone shading, cool upper-left light, and a limited palette dominated by deep blue-teal and navy with only small antique-gold, cool teal and one red eye accent.
```

## hurt

```text
A single forest wolf recoils backward in profile facing right, a lean medium-sized quadruped with a long bushy tail. Pointed ears flattened back, a narrow wedge-shaped muzzle in pale silver-grey tilted upward, mouth slightly open, one small bright red eye narrowed, and a slim muted antique-gold collar askew around the neck with its small pale cyan tag. Deep blue-teal fur covers the back, shoulders and tail, with darker navy legs and paws, a pale grey chest and muzzle, and muted cool teal highlights along the upper spine. The forelegs are drawn back and tucked under the chest, the hind legs brace wide, the shoulders hunch, and the bushy tail drops low and tight against the body. The head jerks up and back while the body stays braced. The view is a side three-quarter full-body angle, centred, filling roughly two-thirds of the frame. The whole wolf is visible with a clear margin on every side. The background is transparent. A bold thick dark midnight blue-grey outline surrounds the silhouette and separates the limbs, with flat two-tone shading, cool upper-left light, and a limited palette dominated by deep blue-teal and navy with only small antique-gold, cool teal and one red eye accent.
```

## dead（倒地關鍵姿態；末段淡出由組裝時 alpha 漸隱補足）

```text
A single forest wolf lies collapsed on its side in profile facing right, a lean medium-sized quadruped with a long bushy tail, motionless. Ears limp, a narrow wedge-shaped muzzle in pale silver-grey resting flat on the ground, mouth closed, the small red eye shut as a dark line, and a slim muted antique-gold collar slack around the neck with a small pale cyan tag nearby. Deep blue-teal fur covers the back, shoulders and tail, with darker navy legs, a pale grey chest, and muted cool teal spine highlights. All four legs sprawl loosely outward, the head lies low near the front paws, the spine curves gently, and the bushy tail lies limp and stretched behind. The body rests horizontally along the lower frame. The view is a side three-quarter full-body angle, centred, filling roughly two-thirds of the frame. The whole wolf is visible with a clear margin on every side. The background is transparent. A bold thick dark midnight blue-grey outline surrounds the silhouette and separates the limbs, with flat two-tone shading, cool upper-left light, and a limited palette dominated by deep blue-teal and navy with only small antique-gold, cool teal and one red eye accent.
```
