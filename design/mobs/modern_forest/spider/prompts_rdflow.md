# 森林蜘蛛 `spider` — 四動作 RD Flow 64 提示詞（v1）

- 對齊現役 `spider_idle.png`：512² 幀、側身朝右 3/4 視角、**深紫灰圓鼓腹部帶淺紫斑點**＋**八條高拱黑色分節長腿**＋小頭多隻冰白亮眼＋兩根米白毒牙帶黃綠毒液尖、基線 y=440、顯示約 120px
- 鎖定 15 色色票（取自現役 42 色主色佔比＋眼／毒牙／毒液亮色）
- 四動作皆 120–200 詞、0 禁用詞；`run_mob.py` 讀取本檔

## 鎖定色票（15 色）

```text
#080810,#0E0E1A,#161426,#201C32,#2C2844,#3A3456,#4E446A,#685A84,#807498,#A89CC4,#564684,#E8F4F8,#E4D8BE,#D6E05A,#B080D6
```

## walk

```text
A large purple-black forest spider walks in profile facing right, a heavy rounded bulbous abdomen covered in mottled pale violet-grey speckles rising behind a compact dark head. Eight long jointed black-violet legs arch high above the body in sharp angular bends, four on each side, with thick segmented upper joints and thin tapering tips touching the ground. Several small pale ice-white eyes glint on the front of the head, and two short ivory fangs hang beneath with tiny yellow-green venom drops at their tips. The right front leg steps forward mid-stride while the left hind leg pushes off behind, the other legs stay planted, the abdomen sways slightly and the fangs bob. The view is a centred side three-quarter full-body angle, filling almost the entire frame with a clear margin on every side and nothing cut off. The background is transparent. A bold thick dark charcoal outline surrounds the silhouette, with flat two-tone shading, cool upper-left light, and a limited deep violet, slate purple, pale lavender, ice-white and yellow-green palette.
```

## attack

```text
A large purple-black forest spider lunges forward in profile facing right, a heavy rounded bulbous abdomen covered in mottled pale violet-grey speckles raised behind a compact dark head. Eight long jointed black-violet legs arch high above the body in sharp angular bends, four on each side, with thick segmented upper joints and thin tapering tips. Several small pale ice-white eyes glare forward on the front of the head, and two short ivory fangs spread wide and strike downward with bright yellow-green venom drops at their tips. The two front legs thrust forward and upward to grab, the middle legs crouch low driving the body ahead, the hind legs stretch back pushing off, and the abdomen tilts forward with the lunge. The view is a centred side three-quarter full-body angle, filling almost the entire frame with a clear margin on every side and nothing cut off. The background is transparent. A bold thick dark charcoal outline surrounds the silhouette, with flat two-tone shading, cool upper-left light, and a limited deep violet, slate purple, pale lavender, ice-white and yellow-green palette.
```

## hurt

```text
A large purple-black forest spider recoils backward in profile facing right, a heavy rounded bulbous abdomen covered in mottled pale violet-grey speckles hunching away behind a compact dark head. Eight long jointed black-violet legs arch high above the body in sharp angular bends, four on each side, with thick segmented upper joints and thin tapering tips. Several small pale ice-white eyes narrow on the front of the head, and two short ivory fangs pull back with yellow-green venom drops trembling at their tips. The front legs jerk up and back to shield the head, the middle legs splay outward, the hind legs brace hard against the ground, and the abdomen hunches higher as the whole body shifts backward. The view is a centred side three-quarter full-body angle, filling almost the entire frame with a clear margin on every side and nothing cut off. The background is transparent. A bold thick dark charcoal outline surrounds the silhouette, with flat two-tone shading, cool upper-left light, and a limited deep violet, slate purple, pale lavender, ice-white and yellow-green palette.
```

## dead（倒地關鍵姿態；末段淡出由組裝時 alpha 漸隱補足）

```text
A large purple-black forest spider lies collapsed on its side in profile facing right, a heavy rounded bulbous abdomen covered in dim pale violet-grey speckles resting flat on the ground. Eight long jointed black-violet legs curl inward and sprawl loosely beside the body in broken angular bends, four on each side, their thin tips limp and motionless. The small pale ice-white eyes are shut as dark slits on the compact head, and two short ivory fangs droop sideways with dull yellow-green venom drops at their tips. The bulbous abdomen sags low along the lower frame, the legs fold over the back and forward near the head, and the whole motionless body rests horizontally. The view is a centred side three-quarter full-body angle, filling almost the entire frame with a clear margin on every side and nothing cut off. The background is transparent. A bold thick dark charcoal outline surrounds the silhouette, with flat two-tone shading, cool upper-left light, and a limited deep violet, slate purple, pale lavender, ice-white and yellow-green palette.
```
