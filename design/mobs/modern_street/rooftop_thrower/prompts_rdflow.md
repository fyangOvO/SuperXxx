# 街道幫派投擲手 `rooftop_thrower` — 四動作 RD Flow 64 提示詞（v1，大幅度攻擊版）

- 對應 `design/pixellab-daily-plan.md` 批次 B3「反面小怪：幫派投擲手（Rooftop Thrower），人形小怪」
- 對齊 `art-direction.md` 街道色票與 H1 `block_patrol` 概念（深藍灰、冷青、警示琥珀），零新色、零 C21 作廢 ID
- 512² 幀、斜角 2.5D 3/4 側視面朝右、基線 y=440、世界尺寸 120（待街道資料包啟用後接入）
- 本版 attack 以「急向後扭腰蓄力 → 猛然前撲過頭投擲 → 手臂抽鞭式過衝」拉開與 idle 的 extreme 輪廓差，直接套 flower/vine 同構大幅度運動場
- 四動作皆 120–200 詞、0 禁用詞、正向描述；`run_mob.py` 讀取本檔

## 鎖定色票（15 色，全取自街道色票家族）

```text
#0C101C,#17212B,#24323C,#34434B,#4A5C66,#52624E,#4D8280,#A5D7D8,#1C2A36,#3A2E2C,#5C4438,#A9654E,#B79A60,#E0A458,#DCE4E6
```

## idle

```text
A lean street gang thrower stands balanced on the balls of his feet, facing three-quarters to the right in a side view. He wears a dark navy hooded windbreaker with a slate blue shoulder strap and two thin warning amber stripes along the cuffs, dark brown leather fingerless gloves, and worn slate blue trousers tucked into dark boots. A cold teal cloth mask covers the lower face, with a pale ice cyan glint on the eye slit, and a moss green bandana knots at the back of his hood. His right hand holds a compact amber-glass fire canister with a dark band and a pale old-gold cap, resting at hip height, while his left arm stays loose for balance. He shifts his weight in a slow ready rhythm, the canister tilts slightly, and the bandana tail sways. The whole figure is centred with a clear margin on every side and nothing cut off. The background is transparent. A bold dark navy outline surrounds the silhouette, with flat two-tone shading, a cool upper-left light, and a limited palette of midnight blue, slate blue, cold teal, dark leather and warning amber.
```

## attack

```text
A lean street gang thrower unleashes a violent overhead throw, facing three-quarters to the right in a side view, caught at maximum forward lash after twisting far back to wind up. His dark navy hooded windbreaker snaps open behind him, the warning amber cuff stripes stretched taut, and the moss green bandana whips straight out in a long tail. His torso lunges hard forward and his right arm extends high and far to the right in a sweeping arc, fingers just releasing a compact amber-glass fire canister that shoots ahead with a bright warning amber flare and a pale ice cyan trail. His left arm flings back for counterbalance, his coat hem flares wide, and his front boot drives forward off the ground. The silhouette becomes dramatically longer, higher and more open than a resting stance, forming a bold diagonal throwing line far wider than the idle pose. The whole figure is centred with a clear margin on every side and nothing cut off. The background is transparent. A bold dark navy outline surrounds the silhouette, with flat two-tone shading, a cool upper-left light, and a limited palette of midnight blue, slate blue, cold teal, dark leather and warning amber.
```

## hurt

```text
A lean street gang thrower recoils sharply from a hit, facing three-quarters to the right in a side view, snapping backward into a tight folded crouch. His dark navy hooded windbreaker bunches across his chest, the warning amber cuff stripes folded tight, and his shoulders hunch high around the cold teal cloth mask, its pale ice cyan eye slit squeezed narrow. Both dark brown leather gloved hands pull inward to guard his head, the compact amber-glass fire canister tucked close under his elbow, and the moss green bandana drops down against his collar. His knees bend deep and his back foot slides behind him, drawing the whole silhouette visibly shorter, narrower and lower than at rest, curled defensively rather than extended. The whole figure is centred with a clear margin on every side and nothing cut off. The background is transparent. A bold dark navy outline surrounds the silhouette, with flat two-tone shading, a cool upper-left light, and a limited palette of midnight blue, slate blue, cold teal, dark leather and warning amber.
```

## dead

```text
A lean street gang thrower lies collapsed and motionless, facing three-quarters to the right in a side view, sprawled flat after defeat. His dark navy hooded windbreaker is crumpled and slack, the warning amber cuff stripes bent across the folds, the hood fallen open and the cold teal cloth mask slipped sideways with its eye slit dark. His arms lie loose at odd angles, one dark brown leather glove open and empty, his slate blue trousers and dark boots splayed out flat, and the moss green bandana trailing limp beside his shoulder. The compact amber-glass fire canister has rolled away to rest on its side near his outstretched hand, unlit and dim, with no flames or smoke. The whole figure forms a low flattened heap with nothing rising above the fallen body, no loose pieces floating in the air. The whole figure is centred with a clear margin on every side and nothing cut off. The background is transparent. A bold dark navy outline surrounds the silhouette, with flat two-tone shading, a cool upper-left light, and a limited palette of midnight blue, slate blue, cold teal, dark leather and warning amber.
```
