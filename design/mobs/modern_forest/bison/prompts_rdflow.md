# 森林野牛 `bison` — 四動作 RD Flow 64 提示詞（v1）

- 對齊現役 `bison_idle.png`：768² 幀、側身朝右 3/4 視角、巨大石板藍黑肩峰（全剪影最高點）、暖棕厚軀、舊金上彎雙角、冰藍霜斑、琥珀橙眼、粗壯四足與黑蹄、加厚深色輪廓、基線 y=660、顯示約 200px
- 鎖定 15 色色票（取自現役 bison 主色階＋專案森林色票）
- 四動作皆 120–200 詞、0 禁用詞；`run_mob.py` 讀取本檔

## 鎖定色票（15 色）

```text
#161A1C,#20282C,#2C363A,#3C484A,#546262,#3A3832,#4A443A,#5E5444,#766852,#5E3E14,#A47228,#B2A080,#568A92,#98BEBA,#52624E
```

## walk

```text
A single forest bison walks in profile facing right, a massive heavy quadruped with a towering rounded shoulder hump as the highest point of the silhouette and a short tufted tail. Two thick old-gold curved horns sweep outward and upward above the head, a small glowing amber eye sits under a heavy brow, a broad dark brown muzzle with a pale nose band faces right, and a shaggy dark beard hangs beneath the chin. A slate blue-black armoured hump and forearm plates cover the front, scattered ice-blue frost patches mark the upper hump, and a warm brown-grey hide covers the barrel and flanks with a dark belly band and moss green seams. Four thick legs end in dark hooves. The right foreleg steps forward mid-stride, the left hind leg pushes off behind, the other two hooves stay planted, the horned head lowers slightly and the tail swings back. The view is a centred side three-quarter full-body angle, filling almost the entire frame with nothing cut off. The background is transparent. A bold thick dark charcoal outline surrounds the silhouette, with flat two-tone shading, cool upper-left light, and a limited slate blue, warm brown, old-gold, ice-blue and moss green palette.
```

## attack

```text
A single forest bison charges forward in profile facing right, a massive heavy quadruped with a towering rounded shoulder hump as the highest point of the silhouette. The horned head is lowered and thrust forward, two thick old-gold curved horns aimed forward and up, one small glowing amber eye narrowed with aggression, a broad dark brown muzzle with a pale nose band, and a shaggy dark beard swinging beneath the chin. A slate blue-black armoured hump and forearm plates cover the front, scattered ice-blue frost patches glint on the upper hump, and a warm brown-grey hide covers the barrel with a dark belly band and moss green seams. Four thick legs end in dark hooves. Both forelegs drive forward and dig in, the hind legs stretch back pushing off, the shoulders dip low with the weight of the rush, and the short tufted tail flicks up behind. The view is a centred side three-quarter full-body angle, filling almost the entire frame with nothing cut off. The background is transparent. A bold thick dark charcoal outline surrounds the silhouette, with flat two-tone shading, cool upper-left light, and a limited slate blue, warm brown, old-gold, ice-blue and moss green palette.
```

## hurt

```text
A single forest bison recoils backward in profile facing right, a massive heavy quadruped with a towering rounded shoulder hump as the highest point of the silhouette. The horned head jerks up and back, two thick old-gold curved horns tilted upward, one small amber eye squeezed narrow, a broad dark brown muzzle with a pale nose band tilted up, and a shaggy dark beard bristling outward. A slate blue-black armoured hump and forearm plates cover the front, scattered ice-blue frost patches mark the upper hump, and a warm brown-grey hide covers the barrel with a dark belly band. Four thick legs end in dark hooves. The forelegs pull back and brace under the heavy chest, the hind legs spread wide to absorb the blow, the shoulder hump hunches higher, and the body shifts slightly backward while staying on its feet. The view is a centred side three-quarter full-body angle, filling almost the entire frame with nothing cut off. The background is transparent. A bold thick dark charcoal outline surrounds the silhouette, with flat two-tone shading, cool upper-left light, and a limited slate blue, warm brown, old-gold, ice-blue and moss green palette.
```

## dead（倒地關鍵姿態；末段淡出由組裝時 alpha 漸隱補足）

```text
A single forest bison lies collapsed on its side in profile facing right, a massive heavy quadruped with a towering rounded shoulder hump now rolled onto its flank, motionless. Two thick old-gold curved horns rest angled against the ground, the small amber eye shut as a dark line, a broad dark brown muzzle with a pale nose band flat on the ground, and a shaggy dark beard limp beneath the chin. A slate blue-black armoured hump and forearm plates mark the upper flank, scattered ice-blue frost patches fade on the shoulder, and a warm brown-grey hide covers the barrel with a dark belly band and moss green seams. Four thick segmented legs sprawl loosely forward and outward with dark cloven hooves visible, the heavy horned head lies low near the front hooves, and the short tufted tail lies limp behind. The whole body rests horizontally along the lower frame. The view is a centred side three-quarter full-body angle, filling almost the entire frame with nothing cut off. The background is transparent. A bold thick dark charcoal outline surrounds the silhouette, with flat two-tone shading, cool upper-left light, and a limited slate blue, warm brown, old-gold, ice-blue and moss green palette.
```
