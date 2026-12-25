# 森林食人花 `flower` — 四動作 RD Flow 64 提示詞（v1，大幅度強化版）

- 對齊現役 `flower_idle.png`：512² 幀、正面略偏右的四分之三視角、**多片深酒紅圓鈴花瓣**圍繞**深紫黑大嘴與米白尖齒花蕊**、一條深苔綠葉片斜橫過花前、**亮黃綠花蜜腺**在左下、**紫粉圓球孢子囊**在右下、基線 y=440、世界尺寸 120、靜態食人花無 move 表
- 現役 attack 缺點：幀間遮罩差異僅 2.5–8.0%，花頭與花瓣幾乎只微晃，攻擊意圖不明顯；本版以「蓄力 → 猛爆 → 張到最大」的極端姿態拉開輪廓差
- 鎖定 15 色色票（取自現役 `flower_idle.png` 主色佔比 75.65%＋深藍灰外輪廓＋黃綠花蜜腺＋紫粉孢子）：花瓣 6 階酒紅、苔綠 4 階、深藍灰輪廓 1、米白蕊 1、黃綠腺 1、紫粉孢子 2
- 四動作皆 120–200 詞、0 禁用詞、正向描述；`run_mob.py` 讀取本檔

## 鎖定色票（15 色）

```text
#0C101C,#24362C,#324636,#445842,#5C7050,#2C0C1A,#461022,#66162C,#8C2038,#B83048,#E05664,#E2DABE,#ECEE8C,#D898E4,#F2C8F4
```

## idle

```text
A carnivorous forest flower stands rooted low to the ground in a front three-quarter view facing slightly right, compact and resting between strikes. Four broad rounded deep wine-red petals cup around a dark purple-black central maw, with a ring of short cream pointed teeth and pale stamens half visible in the narrow opening and tiny cream glints on the upper petals. A long dark moss-green leaf blade cuts diagonally across the front of the bloom, while layered moss and olive leaves fan out flat around the base. A cluster of small lilac-pink round spore sacs rests at the lower right and bright yellow-green nectar glands glow at the lower left. The bloom breathes slowly upward and downward, the petals loosening a little and settling back, the leaves swaying by a slight amount, the spore sacs plump and still. The whole flower is centred with a clear margin on every side and nothing cut off, its base resting on an even ground line. The background is transparent. A bold thick dark blue-grey outline surrounds the silhouette, with flat two-tone shading, a cool upper-left light, and a limited palette of deep wine red, moss green, cream, yellow-green and lilac pink.
```

## attack

```text
A carnivorous forest flower erupts in a violent forward lunge in a front three-quarter view facing slightly right, caught at maximum expansion after coiling low and snapping open. The huge central maw gapes enormously wide, its dark purple-black throat ringed with long cream pointed teeth and pale stamens flaring in a jagged arc. Four broad deep wine-red petals burst outward and thrust forward, the upper pair flung high and back, the lower pair splayed far down and forward. Lilac-pink spore sacs at the lower right swell and bulge forward, and bright yellow-green nectar glands at the lower left flash outward. Dark moss-green leaves press down and back to brace the lunge as the entire bloom rears up, pitches ahead and opens into an enormous star-like silhouette far wider and taller than a resting bloom. The whole flower is centred with a clear margin on every side and nothing cut off, its base planted on an even ground line. The background is transparent. A bold thick dark blue-grey outline surrounds the silhouette, with flat two-tone shading, a cool upper-left light, and a limited palette of deep wine red, moss green, cream, yellow-green and lilac pink.
```

## hurt

```text
A carnivorous forest flower recoils sharply in a front three-quarter view facing slightly right, cringing backward in a tight defensive snap. The bloom jerks back and shrinks inward, the four broad deep wine-red petals clamping shut and folding down over the dark purple-black maw, with the cream pointed teeth and pale stamens clenched in a narrow slit. The long dark moss-green front leaf whips upward to shield the head, while the lower moss leaves splay outward and flatten against the ground. The lilac-pink round spore sacs at the lower right shrink and pull back, and the bright yellow-green nectar glands at the lower left tuck under the leaves. The stem kinks sharply away from the impact, the head drops low and compact, and the silhouette pulls visibly narrower and shorter than at rest. The whole flower is centred with a clear margin on every side and nothing cut off, its base planted on an even ground line. The background is transparent. A bold thick dark blue-grey outline surrounds the silhouette, with flat two-tone shading, a cool upper-left light, and a limited palette of deep wine red, moss green, cream, yellow-green and lilac pink.
```

## dead

```text
A carnivorous forest flower lies collapsed and wilted on the ground in a front three-quarter view facing slightly right, completely limp and motionless. The heavy bloom has flopped sideways onto the soil, the four broad deep wine-red petals splayed flat and crumpled with edges curling downward, the dark purple-black maw slack and shut with cream pointed teeth and pale stamens drooping at a crooked angle. The long dark moss-green front leaf lies bent and tangled across the fallen head, and the lower moss leaves are crushed flat and scattered unevenly around the base. The lilac-pink round spore sacs at the lower right are deflated and sunken, and the bright yellow-green nectar glands at the lower left are dim and pressed into the ground. The whole flower sits very low and flattened, forming a broad heap rather than an upright head. The whole flower is centred with a clear margin on every side and nothing cut off, its base resting on an even ground line. The background is transparent. A bold thick dark blue-grey outline surrounds the silhouette, with flat two-tone shading, a cool upper-left light, and a limited palette of deep wine red, moss green, cream, yellow-green and lilac pink.
```
