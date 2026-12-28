"""街道 1.1 其餘 6 怪 attack 大幅度 RD Flow 64 批次生成腳本。

用法：
  ".../.venv/Scripts/python.exe" run_all.py
  ".../.venv/Scripts/python.exe" run_all.py street_punk street_racer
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
    "#0C101C", "#17212B", "#24323C", "#34434B", "#4A5C66", "#52624E",
    "#4D8280", "#A5D7D8", "#1C2A36", "#3A2E2C", "#5C4438", "#A9654E",
    "#B79A60", "#E0A458", "#DCE4E6",
])
SEEDS = {
    "street_punk": 23000,
    "street_racer": 24000,
    "street_bomber": 25000,
    "street_sniper": 26000,
    "street_lieutenant": 27000,
    "street_riot_mob": 28000,
}


def load_prompts() -> dict[str, str]:
    text = (HERE / "prompts_rdflow.md").read_text(encoding="utf-8")
    return {m.group(1): m.group(2).strip()
            for m in re.finditer(r"^## ([a-z_]+)\b.*?\n\n```text\n(.*?)\n```", text, re.M | re.S)}


def main() -> None:
    prompts = load_prompts()
    mobs = sys.argv[1:] or list(SEEDS)
    for mob in mobs:
        caption = prompts[mob]
        out_dir = OUT / f"{mob}_attack_v1"
        out_dir.mkdir(parents=True, exist_ok=True)
        cmd = [
            str(TOOL / ".venv" / "Scripts" / "python.exe"),
            str(TOOL / "generate.py"), caption,
            "--n", "4", "--seed", str(SEEDS[mob]),
            "--palette", PALETTE, "--scale", "8", "--out", str(out_dir),
        ]
        print(f"=== {mob}: words={len(caption.split())} seed={SEEDS[mob]} ===", flush=True)
        res = subprocess.run(cmd, cwd=str(TOOL), capture_output=True, text=True, encoding="utf-8", errors="replace")
        print(res.stdout.strip(), flush=True)
        if res.returncode != 0:
            print(res.stderr.strip(), file=sys.stderr, flush=True)
            raise RuntimeError(f"generate.py failed for {mob}")


if __name__ == "__main__":
    main()
