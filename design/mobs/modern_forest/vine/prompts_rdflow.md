# 森林藤妖 `vine` — 四動作 RD Flow 64 提示詞（v1，大幅度強化版）

- 對齊現役 `vine_idle.png`：512² 幀、斜角 2.5D 側視、粗壯深苔綠盤繞藤鞭從左下褐色樹樁升起，向右上斜伸並以**舊金褐色粗鉤狀藤尖**收尾；藤身帶深綠葉片與節紋，周圍飄浮**粉紫圓球孢子囊**（黑心亮粉），基線 y=440、世界尺寸 120、靜態藤妖無 move 表
- 現役問題：四態 F0 輪廓幾乎一致、attack 幅度過小；本版 attack 以「急向後蓄力盤緊 → 猛然抽鞭前撲 → 金鉤藤尖狠狠前頂上揚」拉開與 idle 的极端輪廓差
- 鎖定 15 色色票（全取自現役 41 色，零新色）
- 四動作皆 120–200 詞、0 禁用詞、正向描述；`run_mob.py` 讀取本檔

## 鎖定色票（15 色）

```text
#0C101C,#0E1616,#16221E,#203026,#2C3E2E,#3A4E38,#4C6244,#647A54,#1C1A1C,#3A302A,#625040,#C4AC80,#F6C8F0,#E6AADC,#BE70B6
```

## idle

```text
A thick carnivorous forest vine stands rooted in a gnarled dark brown stump at the lower left in a three-quarter side view, resting between strikes. A heavy dark moss-green coiling whip rises from the stump and arcs diagonally up to the right, ending in a broad curved old-gold hooked tip, with dark striped ridges and small olive leaves along the coils. Several round lilac-pink spore pods with dark centres float close around the vine, and a low flat earth mound anchors the base. The vine sways gently in a slow breathing rhythm, the coils loosening a little and settling back, the hooked tip dipping slightly, the leaves rustling, and the spore pods bobbing softly in place. The whole creature is centred with a clear margin on every side and nothing cut off, its base resting on an even ground line. The background is transparent. A bold thick dark blue-grey outline surrounds the silhouette, with flat two-tone shading, a cool upper-left light, and a limited palette of deep moss green, dark bark, old gold and lilac pink.
```

## attack

```text
A thick carnivorous forest vine unleashes a violent whip strike in a three-quarter side view, caught at maximum forward lash after coiling tight and snapping open. The gnarled dark brown stump at the lower left braces hard as the heavy dark moss-green vine uncoils and hurls its entire length forward and upward to the right, stretching into a long taut arc. The broad old-gold hooked tip thrusts far ahead and curls downward like a striking claw, small olive leaves bristle backward along the taut stem, and the dark striped ridges stretch tight. The round lilac-pink spore pods with dark centres burst outward in a wide spray around the lash, flung ahead of the striking tip. The silhouette becomes dramatically longer, higher and more open than a resting coil, forming a sweeping diagonal strike far wider than the idle pose. The whole creature is centred with a clear margin on every side and nothing cut off, its base planted on an even ground line. The background is transparent. A bold thick dark blue-grey outline surrounds the silhouette, with flat two-tone shading, a cool upper-left light, and a limited palette of deep moss green, dark bark, old gold and lilac pink.
```

## hurt

```text
A thick carnivorous forest vine recoils sharply in a three-quarter side view, jerking backward into a tight defensive knot. The gnarled dark brown stump at the lower left presses low as the heavy dark moss-green whip snaps back, coiling into a compact tight spiral pulled close over the base. The broad old-gold hooked tip tucks inward and down, the small olive leaves fold flat against the stem, and the dark striped ridges bunch up tightly. The round lilac-pink spore pods with dark centres shrink inward and cluster close to the coiled body, several pulled low behind the stump. The whole silhouette pulls visibly shorter, narrower and lower than at rest, huddled defensively rather than reaching out. The whole creature is centred with a clear margin on every side and nothing cut off, its base planted on an even ground line. The background is transparent. A bold thick dark blue-grey outline surrounds the silhouette, with flat two-tone shading, a cool upper-left light, and a limited palette of deep moss green, dark bark, old gold and lilac pink.
```

## dead

```text
A thick carnivorous forest vine lies collapsed and withered in a three-quarter side view, completely limp and motionless. The gnarled dark brown stump at the lower left has toppled onto its side, and the heavy dark moss-green whip has fallen flat along the ground in a loose broken curl, its coils sagging low with no lifted sections. The broad old-gold hooked tip rests slack and bent against the soil, the small olive leaves are crushed and scattered flat, and the dark striped ridges droop without tension. The round lilac-pink spore pods with dark centres have dropped to the ground around the fallen vine, dimmed and sunken. The whole creature forms a low flattened heap rather than an upright reaching coil, with nothing rising above the stump. The whole creature is centred with a clear margin on every side and nothing cut off, its base resting on an even ground line. The background is transparent. A bold thick dark blue-grey outline surrounds the silhouette, with flat two-tone shading, a cool upper-left light, and a limited palette of deep moss green, dark bark, old gold and lilac pink.
```
