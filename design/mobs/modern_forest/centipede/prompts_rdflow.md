# 森林蜈蚣 `centipede` — 四動作 RD Flow 64 提示詞（v1）

- 對齊現役 `centipede_idle.png`：512² 幀、側身朝右、拱形多節軀幹、**苔綠背甲帶黑色尖刺**＋**冰藍腹甲帶淺冰白尖刺**＋下方一排深灰綠粗短足＋右端黃綠頭部與黑亮大眼、基線 y=440、顯示約 120px
- 鎖定 15 色色票（取自現役 41 色主色佔比＋黃綠頭部／冰白高光）
- 四動作皆 120–200 詞、0 禁用詞；`run_mob.py` 讀取本檔

## 鎖定色票（15 色）

```text
#0C101C,#10161A,#263030,#2C382E,#34403C,#3A4838,#4E5E46,#667856,#224452,#325E6C,#487C86,#6CA0A4,#A0CCC8,#A8B828,#E2D4B4
```

## walk

```text
A huge armoured forest centipede crawls in profile facing right, its long segmented body arched in a low hump with overlapping olive-moss dorsal plates topped by rows of short black spines. The lower flank shows bright ice-blue and teal segmented plates edged with pale icy-white triangular spikes, and a single row of thick dark grey-green stubby legs runs beneath the body. A small vivid yellow-green head at the right end carries two large glossy black eyes with cream highlights and short orange-yellow antennae. The legs step in a rippling wave along the body, several lifting while the others stay planted, the arched back rises and dips gently, and the antennae twitch forward. The view is a centred side three-quarter full-body angle, filling almost the entire frame with a clear margin on every side and nothing cut off. The background is transparent. A bold thick dark charcoal outline surrounds the silhouette, with flat two-tone shading, cool upper-left light, and a limited olive green, moss, dark teal, ice blue, pale ice and yellow-green palette.
```

## attack

```text
A huge armoured forest centipede lunges forward in profile facing right, its long segmented body coiling tighter with overlapping olive-moss dorsal plates topped by rows of short black spines. The lower flank shows bright ice-blue and teal segmented plates edged with pale icy-white triangular spikes bristling forward, and a single row of thick dark grey-green stubby legs grips the ground. The vivid yellow-green head at the right end rears up and snaps ahead, two large glossy black eyes with cream highlights glaring forward, short orange-yellow antennae thrusting out and mandibles spread wide. The front legs claw upward toward the target while the middle and rear legs brace and drive the body ahead, the dorsal hump pitches forward and the black spines flare up along the back. The view is a centred side three-quarter full-body angle, filling almost the entire frame with a clear margin on every side and nothing cut off. The background is transparent. A bold thick dark charcoal outline surrounds the silhouette, with flat two-tone shading, cool upper-left light, and a limited olive green, moss, dark teal, ice blue, pale ice and yellow-green palette.
```

## hurt

```text
A huge armoured forest centipede recoils backward in profile facing right, its long segmented body hunching up sharply with overlapping olive-moss dorsal plates topped by rows of short black spines. The lower flank shows bright ice-blue and teal segmented plates edged with pale icy-white triangular spikes, and a single row of thick dark grey-green stubby legs splays outward beneath the body. The vivid yellow-green head at the right end jerks back and tucks low, two large glossy black eyes with cream highlights narrowing, short orange-yellow antennae bending backward. The front legs lift and pull away from the ground, the middle legs stagger outward, the rear legs brace hard, and the arched back humps higher as the whole body shifts backward. The view is a centred side three-quarter full-body angle, filling almost the entire frame with a clear margin on every side and nothing cut off. The background is transparent. A bold thick dark charcoal outline surrounds the silhouette, with flat two-tone shading, cool upper-left light, and a limited olive green, moss, dark teal, ice blue, pale ice and yellow-green palette.
```

## dead（倒地關鍵姿態；末段淡出由組裝時 alpha 漸隱補足）

```text
A huge armoured forest centipede lies collapsed on its side in profile facing right, its long segmented body slumped flat along the ground with overlapping olive-moss dorsal plates and bent broken black spines. The lower flank shows dimmed ice-blue and teal segmented plates with pale icy-white triangular spikes tilted sideways, and a single row of thick dark grey-green stubby legs curls inward limp and motionless. The vivid yellow-green head at the right end rests on the ground, two large glossy black eyes shut as dark slits, short orange-yellow antennae drooping and mandibles slack. The dorsal hump has flattened out, the segments sag unevenly low in the frame, and the whole motionless body stretches horizontally with no lifted legs. The view is a centred side three-quarter full-body angle, filling almost the entire frame with a clear margin on every side and nothing cut off. The background is transparent. A bold thick dark charcoal outline surrounds the silhouette, with flat two-tone shading, cool upper-left light, and a limited olive green, moss, dark teal, ice blue, pale ice and yellow-green palette.
```
