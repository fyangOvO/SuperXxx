# 街道 1.1 其餘 6 怪 — attack 大幅度 RD Flow 64 提示詞（v1）

- 對齊 `design/mobs/modern_street/street_roster.md` 正典名冊與 `design/crystal-tree.md` 街道 8 種敵人
- 沿用與 `barricade_bruiser`／`rooftop_thrower` 相同的 15 色鎖定街道色票（深藍灰／石板藍／冷青／警示琥珀／皮革），零新色
- 512² 幀、斜角 2.5D 3/4 側視面朝右、基線 y=440、世界尺寸 120；全部 attack 採「急向後蓄力 → 猛然前撲爆發 → 過衝」的極端輪廓
- 每條 120–200 詞、0 禁用詞、正向描述；`run_all.py` 讀取本檔

## 鎖定色票（15 色）

```text
#0C101C,#17212B,#24323C,#34434B,#4A5C66,#52624E,#4D8280,#A5D7D8,#1C2A36,#3A2E2C,#5C4438,#A9654E,#B79A60,#E0A458,#DCE4E6
```

## street_punk

```text
A scrawny street punk in a dark navy hooded jacket unleashes a wild lunging pipe strike, facing three-quarters to the right in a side view, caught at maximum forward swing after coiling back. Two thin warning amber reflective stripes run along his sleeves, a moss green bandana hangs loose at his neck, and worn dark brown leather gloves grip a short bent slate steel pipe. His torso hurls far forward off his back boot, one arm whips the pipe ahead and downward, the hood flares back from his head, and a cold teal cloth mask shows a pale ice cyan glint at the eye slit. Small amber sparks and pale slate chips burst outward ahead of the swinging pipe, and the bandana tail snaps straight behind him. The silhouette becomes dramatically longer, lower and more open than a idle stance, forming a bold diagonal attack line. The whole figure is centred with a clear margin on every side and nothing cut off. The background is transparent. A bold dark navy outline surrounds the silhouette, with flat two-tone shading, a cool upper-left light, and a limited palette of midnight blue, slate blue, cold teal, dark leather and warning amber.
```

## street_racer

```text
A stocky street racer in a cracked cold teal crash helmet and a dark navy spiked windbreaker unleashes a violent shoulder-first charging ram, facing three-quarters to the right in a side view, caught at maximum forward drive. Broad warning amber stripes cross his chest and sleeves, his heavy dark brown leather biker jacket has a slate blue shoulder plate, and one gloved hand swings a short iron wrench back for balance while the other arm drives forward. His whole body lunges low and far right, the helmet ducks ahead of his shoulders, his front boot skids forward and his back leg stretches behind, with a moss green scarf streaming like a flag. Amber sparks and pale slate debris spray from the skidding boot, and the windbreaker flares wide. The silhouette becomes longer, lower and more extended than a resting stance, forming a sweeping horizontal charge. The whole figure is centred with a clear margin on every side and nothing cut off. The background is transparent. A bold dark navy outline surrounds the silhouette, with flat two-tone shading, a cool upper-left light, and a limited palette of midnight blue, slate blue, cold teal, dark leather and warning amber.
```

## street_bomber

```text
A hooded street bomber unleashes a desperate forward explosive lunge, facing three-quarters to the right in a side view, caught at maximum reach after winding his arm far back. He wears a dark navy padded hood and worn slate blue trousers, a moss green bandana over his mouth, and dark brown leather gloves; warning amber stripes band both sleeves and a pale old-gold buckle glints at his belt. Both hands thrust a compact amber-glass fire canister far ahead and downward to the right, its dark cap knocked off and a bright warning amber flame bursting out behind it, with a pale ice cyan spark ring around the blast. His coat tails snap backward, his front boot drives forward, and his back leg kicks high. The silhouette becomes longer, higher and more open than a resting stance, forming a bold diagonal lunge with the blazing canister leading ahead. The whole figure is centred with a clear margin on every side and nothing cut off. The background is transparent. A bold dark navy outline surrounds the silhouette, with flat two-tone shading, a cool upper-left light, and a limited palette of midnight blue, slate blue, cold teal, dark leather and warning amber.
```

## street_sniper

```text
A lean street sniper unleashes a high-powered shot from a long slate blue rifle, facing three-quarters to the right in a side view, caught at maximum recoil kick. He wears a dark navy hooded trench coat with warning amber cuff stripes, a cold teal cloth mask and a pale ice cyan eye slit, a moss green scarf whipping behind, and dark brown leather gloves braced around the rifle stock. The long rifle thrusts far forward and upward right, a sharp ice cyan muzzle flare and warning amber tracer streaking ahead, while the butt kicks into his shoulder and his coat flares backward. His front knee bends low, his back boot digs in, and one elbow lifts high from recoil. The silhouette becomes longer, higher and more angular than a resting stance, forming a bold diagonal firing line far wider than a idle pose. The whole figure is centred with a clear margin on every side and nothing cut off. The background is transparent. A bold dark navy outline surrounds the silhouette, with flat two-tone shading, a cool upper-left light, and a limited palette of midnight blue, slate blue, cold teal, dark leather and warning amber.
```

## street_lieutenant

```text
A broad street lieutenant in a long dark navy trench coat unleashes a commanding overhead baton slam, facing three-quarters to the right in a side view, caught at maximum forward crush after raising both arms high. Thick warning amber reflective bands cross his shoulders and coat hem, a cold teal visor gleams with a pale ice cyan edge, and heavy dark brown leather gloves grip an electrified slate steel baton arcing far forward and downward to the right. A jagged warning amber and ice cyan energy pulse spreads outward around the baton tip, his long coat flares wide behind him like wings, and a moss green scarf whips up over his shoulder. His torso twists hard into the strike, front boot planted forward and back leg braced, making the silhouette dramatically taller, wider and more open than a resting stance. The whole figure is centred with a clear margin on every side and nothing cut off. The background is transparent. A bold dark navy outline surrounds the silhouette, with flat two-tone shading, a cool upper-left light, and a limited palette of midnight blue, slate blue, cold teal, dark leather and warning amber.
```

## street_riot_mob

```text
A ragged street riot mob member in a torn dark navy hoodie unleashes a wild leaping brick swing, facing three-quarters to the right in a side view, caught at maximum airborne lunge. A frayed moss green bandana and thin warning amber armband mark his rough clothes, his cold teal cloth mask shows a pale ice cyan eye glint, and his dark brown leather boots kick out behind him. Both arms fling forward and upward to the right, one fist gripping a jagged pale slate brick while the other hand claws outward, his hoodie sleeves and hem flaring wide in the rush. Small amber dust flecks and pale slate chips scatter around the leaping figure, and the loose bandana tail streams straight back. His whole body leaves the ground in a bold diagonal arc, making the silhouette dramatically longer, higher and more spread out than a crouching stance. The whole figure is centred with a clear margin on every side and nothing cut off. The background is transparent. A bold dark navy outline surrounds the silhouette, with flat two-tone shading, a cool upper-left light, and a limited palette of midnight blue, slate blue, cold teal, dark leather and warning amber.
```
