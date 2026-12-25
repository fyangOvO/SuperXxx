# 森林蟲群 `swarm` — 四動作 RD Flow 64 提示詞（v1）

- 對齊現役 `swarm_idle.png`：512² 幀、側身朝右 3/4 視角、**約十隻深青藍甲殼小蟲組成的密集蟲群**、每隻有淺青白斜條紋＋苔綠前胸＋橙黃小眼＋黑色細足觸角、基線 y=440、顯示約 120px
- 鎖定 15 色色票（取自現役 42 色按像素佔比前段＋輪廓黑／高光／眼色）
- 四動作皆 120–200 詞、0 禁用詞；`run_mob.py` 讀取本檔

## 鎖定色票（15 色）

```text
#0A1214,#0C101C,#141E1E,#16303C,#1B3A47,#204452,#2E5866,#B0D8D2,#22302C,#26302C,#36463A,#425442,#50644C,#A8B828,#D49230
```

## walk

```text
A tight cluster of ten small armoured forest beetles crawls together in profile facing right, a compact swarm of oval dark teal-blue shells packed closely in an irregular mound. Each beetle has a rounded deep slate-blue carapace with a bright pale blue-white diagonal stripe across its back, a darker moss-green thorax, a tiny glowing amber-orange eye near the front, thin black segmented legs and two short dark antennae. The beetles overlap in two uneven rows, the upper ones stepping forward while the lower ones push from behind, their legs alternating in a busy crawling rhythm, several antennae reaching ahead toward the right. The cluster is viewed from a centred side three-quarter full-body angle, filling almost the entire frame with a clear margin on every side and nothing cut off. The background is transparent. A bold thick dark charcoal outline surrounds every beetle, with flat two-tone shading, cool upper-left light, and a limited deep teal, slate blue, moss green, pale blue-white and amber palette.
```

## attack

```text
A tight cluster of ten small armoured forest beetles surges forward in profile facing right, a compact swarm of oval dark teal-blue shells packed closely in an irregular mound. Each beetle has a rounded deep slate-blue carapace with a bright pale blue-white diagonal stripe across its back, a darker moss-green thorax, a tiny glowing amber-orange eye near the front, thin black segmented legs and two short dark antennae. The front beetles lunge ahead with raised forelegs and open dark mandibles, their bright amber eyes fixed forward, while the rear beetles crouch and drive the swarm onward, antennae thrust straight out to the right, several bodies tilting up in the rush. The cluster is viewed from a centred side three-quarter full-body angle, filling almost the entire frame with a clear margin on every side and nothing cut off. The background is transparent. A bold thick dark charcoal outline surrounds every beetle, with flat two-tone shading, cool upper-left light, and a limited deep teal, slate blue, moss green, pale blue-white and amber palette.
```

## hurt

```text
A tight cluster of ten small armoured forest beetles recoils backward in profile facing right, a compact swarm of oval dark teal-blue shells packed closely in an irregular mound. Each beetle has a rounded deep slate-blue carapace with a bright pale blue-white diagonal stripe across its back, a darker moss-green thorax, a tiny glowing amber-orange eye near the front, thin black segmented legs and two short dark antennae. The beetles jerk back and hunch low, several front runners scrambling to the left with legs splayed and antennae bent sharply backward, a few shells tilting upward from the impact, their pale stripes catching the light as the whole cluster braces together. The cluster is viewed from a centred side three-quarter full-body angle, filling almost the entire frame with a clear margin on every side and nothing cut off. The background is transparent. A bold thick dark charcoal outline surrounds every beetle, with flat two-tone shading, cool upper-left light, and a limited deep teal, slate blue, moss green, pale blue-white and amber palette.
```

## dead（倒地關鍵姿態；末段淡出由組裝時 alpha 漸隱補足）

```text
A tight cluster of ten small armoured forest beetles lies collapsed in profile facing right, a compact swarm of oval dark teal-blue shells scattered low along the ground, motionless. Each beetle has a rounded deep slate-blue carapace with a dim pale blue-white diagonal stripe across its back, a darker moss-green thorax, a small closed dark eye near the front, thin black segmented legs curled inward and two short dark antennae drooping limp. Most beetles rest flipped onto their sides or backs with their pale striped shells tilted upward, a few lying flat with legs splayed, the whole motionless cluster forming a low horizontal heap across the lower frame. The cluster is viewed from a centred side three-quarter full-body angle, filling almost the entire frame with a clear margin on every side and nothing cut off. The background is transparent. A bold thick dark charcoal outline surrounds every beetle, with flat two-tone shading, cool upper-left light, and a limited deep teal, slate blue, moss green, pale blue-white and amber palette.
```
