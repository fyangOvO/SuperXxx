"""森林野牛 bison 四動作 RD Flow 64 生成腳本。

用法：
  ".../.venv/Scripts/python.exe" run_mob.py walk
  ".../.venv/Scripts/python.exe" run_mob.py attack hurt dead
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
    "#161A1C", "#20282C", "#2C363A", "#3C484A", "#546262",
    "#3A3832", "#4A443A", "#5E5444", "#766852", "#5E3E14",
    "#A47228", "#B2A080", "#568A92", "#98BEBA", "#52624E",
])
SEEDS = {"walk": 7000, "attack": 7100, "hurt": 7200, "dead": 7300}
PROMPTS_FILE = "prompts_rdflow.md"
OUT_SUFFIX = "_v1"


def load_prompts() -> dict[str, str]:
    text = (HERE / PROMPTS_FILE).read_text(encoding="utf-8")
    result = {}
    for m in re.finditer(r"^## (walk|attack|hurt|dead)\b.*?\n\n```text\n(.*?)\n```", text, re.M | re.S):
        result[m.group(1)] = m.group(2).strip()
    return result


def main() -> None:
    actions = sys.argv[1:] or ["walk"]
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
