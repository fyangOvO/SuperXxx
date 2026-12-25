# 森林野豬 `boar` — 四動作 RD Flow 64 提示詞（v1）

- 對齊現役 `boar_idle.png`：768² 幀、側身朝右 3/4 視角、深苔蘚綠＋石板藍背鬃、骨白上翹獠牙、粉褐吻部與偶蹄、橙黃眼、加厚深色輪廓、基線 y=660、顯示約 200px
- 鎖定 15 色色票（取自現役 boar 主色階＋專案森林色票）
- 四動作皆 120–200 詞、0 禁用詞；`run_mob.py` 讀取本檔

## 鎖定色票（15 色）

```text
#0D1F2D,#182931,#123026,#15332A,#1E3D36,#254742,#274A46,#466661,#3A1D27,#664144,#915C5C,#BE8888,#E5DBC4,#F2B84B,#52624E
```

## walk

```text
A single forest boar walks in profile facing right, a heavy stocky quadruped with a broad shoulder hump and a short thin tail. A blunt dusty rose-brown snout, two prominent bone-white upward-curving tusks beside the mouth, one small glowing amber eye, small pointed ears with dark rose inner shadow, and a ridge of stiff dark teal-green dorsal bristles sweeping back from the neck to the spine. Deep moss green and slate blue-green hide covers the thick body and shoulders, with darker charcoal navy legs, belly and cloven hooves, muted teal highlights along the upper back, and a few rose-brown marks on the snout and hooves. The right foreleg steps forward mid-stride, the left hind leg pushes off behind, the other two hooves stay near the ground, the head is held low and level facing right, and the dorsal bristles lean slightly back. The view is a centred side three-quarter full-body angle, filling almost the entire frame with nothing cut off. The background is transparent. A bold thick dark midnight blue-grey outline surrounds the silhouette, with flat two-tone shading, cool upper-left light, and a limited moss green, slate blue-green, bone-white, rose-brown and amber palette.
```

## attack

```text
A single forest boar charges forward in profile facing right, a heavy stocky quadruped with a broad shoulder hump and a short thin tail. The head is lowered and thrust forward, a blunt dusty rose-brown snout aimed right, two prominent bone-white upward-curving tusks flaring forward and up, one small glowing amber eye narrowed with aggression, ears pinned back, and a ridge of stiff dark teal-green dorsal bristles laid flat along the back by the rush. Deep moss green and slate blue-green hide covers the thick body and shoulders, with darker charcoal navy legs, belly and cloven hooves, muted teal highlights along the upper back, and rose-brown marks on the snout and hooves. Both forelegs drive forward and downward, the hind legs stretch back pushing off, the body tilts slightly forward with weight on the shoulders, and the short tail flicks up behind. The view is a centred side three-quarter full-body angle, filling almost the entire frame with nothing cut off. The background is transparent. A bold thick dark midnight blue-grey outline surrounds the silhouette, with flat two-tone shading, cool upper-left light, and a limited moss green, slate blue-green, bone-white, rose-brown and amber palette.
```

## hurt

```text
A single forest boar recoils backward in profile facing right, a heavy stocky quadruped with a broad shoulder hump and a short thin tail. The head jerks up and back, a blunt dusty rose-brown snout tilted upward with the mouth slightly open, two prominent bone-white upward-curving tusks still visible, one small amber eye squeezed narrow, ears flattened back, and a ridge of stiff dark teal-green dorsal bristles bristling upright along the neck. Deep moss green and slate blue-green hide covers the thick body and shoulders, with darker charcoal navy legs, belly and cloven hooves, muted teal highlights along the upper back, and rose-brown marks on the snout and hooves. The forelegs pull back and brace under the chest, the hind legs spread wide to absorb the blow, the shoulders hunch, and the body shifts slightly backward while staying on its feet. The view is a centred side three-quarter full-body angle, filling almost the entire frame with nothing cut off. The background is transparent. A bold thick dark midnight blue-grey outline surrounds the silhouette, with flat two-tone shading, cool upper-left light, and a limited moss green, slate blue-green, bone-white, rose-brown and amber palette.
```

## dead（倒地關鍵姿態；末段淡出由組裝時 alpha 漸隱補足）

```text
A single forest boar lies collapsed on its side in profile facing right, a heavy stocky quadruped with a broad shoulder hump and a short thin tail, motionless. The blunt dusty rose-brown snout rests flat on the ground, two prominent bone-white upward-curving tusks still visible beside the mouth, the small amber eye shut as a dark line, ears limp, and a ridge of dark teal-green dorsal bristles lying flat along the fallen neck. Deep moss green and slate blue-green hide covers the thick body and shoulders, with darker charcoal navy legs, belly and cloven hooves, muted teal highlights along the upper flank, and rose-brown marks on the snout and hooves. All four legs sprawl loosely outward, the heavy head lies low near the front hooves, the belly rests on the ground, and the short tail lies limp behind. The whole body rests horizontally along the lower frame. The view is a centred side three-quarter full-body angle, filling almost the entire frame with nothing cut off. The background is transparent. A bold thick dark midnight blue-grey outline surrounds the silhouette, with flat two-tone shading, cool upper-left light, and a limited moss green, slate blue-green, bone-white, rose-brown and amber palette.
```
