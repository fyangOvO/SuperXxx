# -*- coding: utf-8 -*-
"""A1 守軍弓手（Forest Guard Archer）PixelLab v3 提示詞組裝與字數檢查。
用法: python tools/pixellab_a1_prompt.py
"""

GUARD_POS = (
    "[OUTPUT HARD CONSTRAINTS - all required] "
    "1. True transparent RGBA background (alpha=0); never paint a checkerboard. "
    "2. Limited palette <=72 colors; flat fills uniform (same-color adjacency >=55%), no pixel noise or dithering. "
    "3. Native 1:1 pixel grid; no upscale, resample or anti-alias. "
    "4. Hand-drawn pixel art, NOT a 3D render: discrete color bands, segmented joints, selective dark blue-grey outline "
    "(no thick pure black), cold key light from upper-left 315 deg, ambient bounce at bottom. "
    "5. Eyes 6 layers: dark socket, warm-white sclera, shaded iris, dark pupil, cool white highlight, lower-lid bounce. "
    "6. 8 directions all original drawings, never mirror-flipped; each direction a distinct pose. "
    "7. At most a 1-2px contact shadow, no baked ellipse shadow. 8. Isometric low top-down 2.5D view. "
    "9. No watermark, corner badge, star mark or text. "
)

NEG = (
    "NEGATIVE: 3d render, smooth shading, airbrush, soft gradient, blurry, antialiasing, dithering noise, grain, "
    "photorealistic, vector art, cel-shaded anime, cylinder limbs, single white square eye, "
    "thick pure black outline, glow, bloom, overexposed, text, watermark, logo, fake checkerboard transparency, "
    "upscaled low-res blur, baked large shadow, duplicated frames, corner badge, star watermark, mirror-flipped. "
)

EXTRA = (
    "GUARD/HERO: no mirror-flipped directions; weapon must be inside the hand, no floating bow; "
    "no gear layers clipping through each other. "
)

SUBJECT = (
    "SUBJECT: Forest Guard Archer, friendly allied hero of a dark-fantasy pixel RPG. Athletic ranger: "
    "hooded moss-green (#52624E) travel cloak over slate-blue (#34434B) padded leather brigandine, night-blue "
    "(#17212B) trousers and boots; crystal ice-blue (#A5D7D8) and cold teal (#4D8280) faction crest on chest and "
    "shoulder reading clearly as friendly ally; old gold (#B79A60) buckles and bracers; warm brown-red (#A9654E) "
    "scarf as hero accent; leather quiver with feathered arrows at right hip; left hand firmly grips a wooden "
    "recurve longbow, right hand at the string. High detail, clean silhouette."
)

PROMPT = GUARD_POS + NEG + EXTRA + SUBJECT

if __name__ == "__main__":
    for name, part in [("GUARD_POS", GUARD_POS), ("NEG", NEG), ("EXTRA", EXTRA), ("SUBJECT", SUBJECT), ("TOTAL", PROMPT)]:
        print(name, len(part))
