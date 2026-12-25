"""森林食人花 flower 四動作 RD Flow 64 生成腳本。

用法：
  ".../.venv/Scripts/python.exe" run_mob.py idle attack hurt dead
"""

from __future__ import annotations

import re
import subprocess
import sys
from pathlib import Path

TOOL = Path("D:/ui工具/Retro-Diffusionrd-flow-64")
HERE = Path(__file__).resolve().parent
OUT = HERE / "candidates_rdflow"
PALETTE = ",".join([
    "#0C101C", "#24362C", "#324636", "#445842", "#5C7050",
    "#2C0C1A", "#461022", "#66162C", "#8C2038", "#B83048",
    "#E05664", "#E2DABE", "#ECEE8C", "#D898E4", "#F2C8F4",
])
SEEDS = {"idle": 11000, "attack": 11100, "hurt": 11200, "dead": 11300}
PROMPTS_FILE = "prompts_rdflow.md"
OUT_SUFFIX = "_v1"


def load_prompts() -> dict[str, str]:
    text = (HERE / PROMPTS_FILE).read_text(encoding="utf-8")
    result = {}
    for m in re.finditer(r"^## (idle|attack|hurt|dead)\b.*?\n\n```text\n(.*?)\n```", text, re.M | re.S):
        result[m.group(1)] = m.group(2).strip()
    return result


def main() -> None:
    actions = sys.argv[1:] or ["idle"]
    prompts = load_prompts()
    for action in actions:
        caption = prompts[action]
        out_dir = OUT / f"{action}{OUT_SUFFIX}"
        out_dir.mkdir(parents=True, exist_ok=True)
        cmd = [
            str(TOOL / ".venv" / "Scripts" / "python.exe"),
            str(TOOL / "generate.py"), caption,
            "--n", "4", "--seed", str(SEEDS[action]),
            "--palette", PALETTE, "--scale", "8", "--out", str(out_dir),
        ]
        print(f"=== {action}: words={len(caption.split())} seed={SEEDS[action]} ===", flush=True)
        res = subprocess.run(cmd, cwd=str(TOOL), capture_output=True, text=True, encoding="utf-8", errors="replace")
        print(res.stdout.strip(), flush=True)
        if res.returncode != 0:
            print(res.stderr.strip(), file=sys.stderr, flush=True)
            raise RuntimeError(f"generate.py failed for {action}")


if __name__ == "__main__":
    main()
