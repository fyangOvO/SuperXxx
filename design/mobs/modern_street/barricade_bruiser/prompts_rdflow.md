# 街道路障暴徒 `barricade_bruiser` — 四動作 RD Flow 64 提示詞（v1，大幅度攻擊版）

- 對應 `design/pixellab-daily-plan.md` 批次 B2「反面小怪：路障暴徒（Barricade Bruiser），人形小怪」
- 對齊 `art-direction.md` 街道色票與 H1 `block_patrol` 概念（深藍灰、石板藍、冷青、警示琥珀），零新色、零 C21 作廢 ID
- 512² 幀、斜角 2.5D 3/4 側視面朝右、基線 y=440、世界尺寸 120（待街道資料包啟用後接入）
- 本版 attack 以「急向後高舉蓄力 → 猛力前撲砸下路障 → 過衝回彈」拉開與 idle 的 extreme 輪廓差，直接套 flower/vine 同構大幅度運動場
- 四動作皆 120–200 詞、0 禁用詞、正向描述；`run_mob.py` 讀取本檔

## 鎖定色票（15 色，全取自街道色票家族）

```text
#0C101C,#17212B,#24323C,#34434B,#4A5C66,#52624E,#4D8280,#A5D7D8,#1C2A36,#3A2E2C,#5C4438,#A9654E,#B79A60,#E0A458,#DCE4E6
```

## idle

```text
A stocky street thug stands in a wide planted stance, facing three-quarters to the right in a side view. He wears a dark navy hooded jacket with a slate blue chest plate, two thin warning amber reflective stripes across the sleeves, and worn dark brown leather gloves and boots. A cold teal visor covers his eyes, with a pale ice cyan glint on the upper rim, and a moss green scarf hangs loose at his neck. In his right hand he holds a heavy rectangular dark slate concrete road barricade slab at his side, tilted slightly forward, its top edge marked with a warning amber chevron and a short bent steel rebar sticking out. His broad shoulders rise and fall in a slow breathing rhythm, the barricade shifts a little, and the loose scarf end sways. The whole figure is centred with a clear margin on every side and nothing cut off. The background is transparent. A bold dark navy outline surrounds the silhouette, with flat two-tone shading, a cool upper-left light, and a limited palette of midnight blue, slate blue, cold teal, dark leather and warning amber.
```

## attack

```text
A stocky street thug unleashes a violent two-handed barricade slam, facing three-quarters to the right in a side view, caught at maximum forward smash after a hard backward wind-up. His dark navy hooded jacket flares wide behind him, the warning amber reflective stripes on the sleeves stretched taut, and the cold teal visor tilts down with a bright ice cyan glint. Both gloved hands drive the heavy rectangular dark slate concrete road barricade slab far forward and downward to the right, the slab rotating edge-first with its warning amber chevron and bent steel rebar leading the strike. Small broken pale slate and amber chunks burst outward ahead of the impact point, and the moss green scarf whips up behind his shoulders. His torso lunges forward off his back foot, making the silhouette dramatically wider, lower and more extended than a resting stance. The whole figure is centred with a clear margin on every side and nothing cut off. The background is transparent. A bold dark navy outline surrounds the silhouette, with flat two-tone shading, a cool upper-left light, and a limited palette of midnight blue, slate blue, cold teal, dark leather and warning amber.
```

## hurt

```text
A stocky street thug recoils sharply from a hit, facing three-quarters to the right in a side view, jerking backward into a tight defensive hunch. His dark navy hooded jacket bunches around his shoulders, the warning amber reflective stripes bunching with the sleeves, and his cold teal visor dips low under the pulled-up hood. He yanks the heavy rectangular dark slate concrete road barricade slab up across his chest and face, the warning amber chevron turned inward and the bent steel rebar pointing back over his shoulder. His dark brown leather boots dig in, knees bent, and the moss green scarf folds tight against his collar. The whole silhouette pulls visibly shorter, narrower and more compact than at rest, hunched behind the raised slab rather than standing tall. The whole figure is centred with a clear margin on every side and nothing cut off. The background is transparent. A bold dark navy outline surrounds the silhouette, with flat two-tone shading, a cool upper-left light, and a limited palette of midnight blue, slate blue, cold teal, dark leather and warning amber.
```

## dead

```text
A stocky street thug lies collapsed and motionless, facing three-quarters to the right in a side view, flattened on his side after defeat. His dark navy hooded jacket is crumpled and slack, the warning amber reflective stripes bent across the folds, the hood fallen back and the cold teal visor cracked and dark. His arms sprawl loosely apart, one dark brown leather glove open and empty, his boots splayed out flat, and the moss green scarf lies crumpled beside him. The heavy rectangular dark slate concrete road barricade slab has toppled onto its face beside his body, its warning amber chevron half hidden and the bent steel rebar sticking up at a shallow angle. The whole figure forms a low flattened heap with nothing rising above the fallen slab, no broken pieces floating in the air. The whole figure is centred with a clear margin on every side and nothing cut off. The background is transparent. A bold dark navy outline surrounds the silhouette, with flat two-tone shading, a cool upper-left light, and a limited palette of midnight blue, slate blue, cold teal, dark leather and warning amber.
```
