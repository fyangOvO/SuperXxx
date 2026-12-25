"""產生 H2 資料獵手 8 向 × 6 動作 = 48 條 RD Flow 64 專用英文提示詞。

輸出：
  prompts_rdflow/<action>_<DIR>.txt  （每條 120–200 詞，可直接貼進 run.bat / generate.py）
  prompts_rdflow/all_prompts.md      （48 條總表，方便整份複製）
  prompts_pixellab.md                （128×128 原生 8 向 + 6 動作提示詞，供 PixelLab / retrodiffusion）

方向公約：角色右手持資料刃、左肩伴飛無人機；8 向以真實 3D 轉向描述畫面位置，禁鏡像補向。
"""

from __future__ import annotations

from pathlib import Path

HERE = Path(__file__).resolve().parent
OUT = HERE / "prompts_rdflow"

# 與 candidates_rdflow 同一色票（全域 + H2 訊號冷青白）
PALETTE = "#17212B,#24333F,#34434B,#52624E,#4D8280,#A5D7D8,#9CE8EC,#B79A60,#A9654E,#8FA3A8,#D8E2E4"

CHARACTER = (
    "A lone corporate data hunter stands in the centre of the frame, a slim figure in a white and "
    "pale grey corporate exosuit. Short dark bob hair, a narrow glowing cyan collar terminal, and "
    "a thin cold-cyan visor over the eyes. The tailored jacket has dark navy seams and a slate-blue "
    "chest harness, with one angular silver cybernetic right forearm. Dark navy trousers and short "
    "boots. A small dark grey diamond drone hovers above the left shoulder with one ice-blue "
    "sensor dot."
)

RENDERING = (
    "Centred in the frame with a clear margin on every side and nothing cut off. The background is "
    "transparent. A dark blue-grey outline, flat two-tone shading, cool upper-left light, and a "
    "limited palette of white, pale grey, slate blue, deep navy and cold cyan."
)

# 8 向：以畫面座標明確刃（右手）與無人機（左肩）的相對位置，避免模型鏡像
DIRECTIONS = {
    "S":  "The view is a straight front full-body angle, the figure facing directly toward the viewer. The flat data blade is held low on the viewer's left, and the hovering drone sits on the viewer's right.",
    "SE": "The view is a three-quarter full-body angle facing down-right on the screen. The flat data blade is held low in the viewer's lower-left foreground, and the hovering drone sits in the upper-right background.",
    "E":  "The view is a direct right-side profile full-body angle, the figure facing the viewer's right. The cybernetic right arm and flat data blade sit in front of the body toward the viewer, with the hovering drone behind the left shoulder.",
    "NE": "The view is a three-quarter full-body angle facing up-right on the screen. The flat data blade is held in the viewer's lower-right foreground, and the hovering drone sits in the upper-left background.",
    "N":  "The view is a straight back full-body angle, the figure facing directly away from the viewer. The back of the collar terminal and shoulder harness are visible, with the flat blade on the viewer's right and the hovering drone on the viewer's left.",
    "NW": "The view is a three-quarter full-body angle facing up-left on the screen. The flat data blade is held in the viewer's upper-right background, and the hovering drone sits in the lower-left foreground.",
    "W":  "The view is a direct left-side profile full-body angle, the figure facing the viewer's left. The natural left arm and coat panel sit in front, while the cybernetic right arm and flat blade trail behind the body with the hovering drone.",
    "SW": "The view is a three-quarter full-body angle facing down-left on the screen. The flat data blade is held in the viewer's upper-left background, and the hovering drone sits in the lower-right foreground.",
}

ACTIONS = {
    "idle": (
        "The figure stands calmly in a neutral resting pose, shoulders squared, one foot slightly "
        "ahead, the flat data-slice blade with a pale cyan edge held low in the right hand."
    ),
    "walk": (
        "The figure strides forward with the left leg stepping ahead and the right arm swinging "
        "slightly, the flat data-slice blade with a pale cyan edge held low in the right hand."
    ),
    "attack": (
        "The figure lunges forward and swings the short flat data-slice blade down and across the "
        "front of the body, its pale cyan edge cutting a crisp diagonal line through the air."
    ),
    "attack_wave": (
        "The figure raises the cybernetic right arm and releases a straight horizontal band of "
        "pale cyan data light from the blade toward the front, standing braced with feet apart."
    ),
    "hurt": (
        "The figure recoils backward with the shoulders turned and the chin lifted, the left arm "
        "raised defensively while the flat blade drops toward the ground."
    ),
    "dead": (
        "The figure lies flat on the ground on its back, arms spread loosely, the flat blade "
        "resting beside the right hand and the small diamond drone tilted low nearby."
    ),
}

PIXELLAB_LOCK = (
    "128x128 native pixel-art character sprite, full body, low-angle isometric 3/4 camera, "
    "dark-fantasy isometric 2D tower-defense survival game hero 'Data Reaper / Corporate Cleaner', "
    "a slim corporate data hunter. Off-white and pale grey tailored corporate exosuit jacket with "
    "dark navy seams, slate-blue chest harness, narrow glowing signal-cyan collar terminal, thin "
    "cold-cyan half-visor, short sharp dark bob hair, single angular silver cybernetic right "
    "forearm, dark navy trousers, reinforced short boots. Short flat rectangular data-slice blade "
    "with discrete pale cyan edge in RIGHT hand; small dark grey diamond hovering drone with one "
    "ice-blue sensor above LEFT shoulder. Cool top-left 315-degree key light, selective deep "
    "blue-grey outlines, 1-2px grounded shadow, 6-layer readable eyes, crisp discrete pixel "
    "clusters, no anti-aliasing, no soft glow, no smooth gradient, true transparent background, "
    "max 72 colours, palette: #17212B #34434B #4D8280 #A5D7D8 #9CE8EC #B79A60 #D8E2E4."
)


def caption(action: str, direction: str) -> str:
    return f"{CHARACTER} {ACTIONS[action]} {DIRECTIONS[direction]} {RENDERING}"


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    rows = []
    for action in ACTIONS:
        for direction in DIRECTIONS:
            text = caption(action, direction)
            n = len(text.split())
            assert 120 <= n <= 200, f"{action}_{direction}: {n} words"
            (OUT / f"{action}_{direction}.txt").write_text(text + "\n", encoding="utf-8")
            rows.append((action, direction, n, text))
    (OUT / "all_prompts.md").write_text(
        "# H2 資料獵手｜48 條 RD Flow 64 動作／方向提示詞\n\n"
        f"Lock palette: `{PALETTE}`\n"
        "用法：`run.bat \"<貼入下方全文>\" --n 4 --palette \"<上方色票>\" --scale 8`\n\n"
        + "\n".join(f"## {a}_{d}（{n} words）\n\n```text\n{t}\n```\n" for a, d, n, t in rows),
        encoding="utf-8",
    )

    pixellab = [
        "# H2 資料獵手｜128×128 原生 8 向＋6 動作提示詞（PixelLab / retrodiffusion）\n",
        "## 造型鎖（每段提示詞固定不變）\n\n```text\n" + PIXELLAB_LOCK + "\n```\n",
        "## 8 向原畫（create_character mode=v3, size=128, n_directions=8）\n",
        "| 方向 | 附加視角句（接在造型鎖後） |\n|---|---|\n",
    ]
    for d, desc in DIRECTIONS.items():
        pixellab.append(f"| {d} | {desc} |\n")
    pixellab += [
        "\n> 8 向一次生成時，直接把造型鎖＋「All eight directions are individually drawn, never mirrored: "
        "S, SE, E, NE, N, NW, W, SW, with true three-quarter perspective changes and consistent weapon hand.」"
        " 送給工具；上表用來逐張校驗與補抽。\n",
        "## 6 動作（animate_character mode=pixminimax / create_image_pro）\n",
    ]
    for a, desc in ACTIONS.items():
        pixellab.append(f"### {a}\n\n```text\n{PIXELLAB_LOCK} {desc}\n```\n")
    (HERE / "prompts_pixellab.md").write_text("".join(pixellab), encoding="utf-8")
    print(f"wrote {len(rows)} RD Flow 64 captions + prompts_pixellab.md")
    print("word range:", min(r[2] for r in rows), "-", max(r[2] for r in rows))


if __name__ == "__main__":
    main()
