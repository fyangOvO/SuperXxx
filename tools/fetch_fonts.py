"""從 GitHub releases 下載 Fusion Pixel / Ark Pixel 的 12px 比例字體（OFL）。

需要可連外網的環境；本機代理 502 時可稍後重跑。
完成後會寫入 assets/fonts/FusionPixel-12px-proportional.otf 等檔，
UiTheme 會自動偵測並優先使用，不需再改程式。
"""

from __future__ import annotations

import base64
import json
import shutil
import sys
import urllib.request
import zipfile
from io import BytesIO
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "assets" / "fonts"
REPOS = [
    ("TakWolf", "fusion-pixel-font", "FusionPixel-12px-proportional.otf"),
    ("TakWolf", "ark-pixel-font", "ArkPixel-12px-proportional.otf"),
]
UA = {"User-Agent": "crystal-survivors-font-fetch/1.0"}


def get_json(url: str) -> dict:
    req = urllib.request.Request(url, headers=UA)
    with urllib.request.urlopen(req, timeout=45) as res:
        return json.loads(res.read().decode("utf-8"))


def pick_asset(release: dict) -> str | None:
    names = [a["name"] for a in release.get("assets", [])]
    prefers = [
        lambda n: "12px-proportional-otf" in n and n.endswith(".zip"),
        lambda n: "12px-proportional" in n and n.endswith(".zip"),
        lambda n: "12px" in n and n.endswith(".zip"),
    ]
    for pref in prefers:
        for name in names:
            if pref(name):
                return name
    return None


def download_zip(url: str) -> bytes:
    req = urllib.request.Request(url, headers=UA)
    with urllib.request.urlopen(req, timeout=180) as res:
        return res.read()


def choose_font(names: list[str]) -> str | None:
    candidates = [n for n in names if n.lower().endswith((".otf", ".ttf"))]
    for needle in ("zh_hant", "zh-hant", "traditional"):
        for n in candidates:
            if needle in n.lower():
                return n
    return candidates[0] if candidates else None


def fetch_license(owner: str, repo: str, path: str, dest: Path) -> None:
    try:
        data = get_json(f"https://api.github.com/repos/{owner}/{repo}/contents/{path}")
        content = data.get("content", "")
        dest.write_bytes(base64.b64decode(content))
        print(f"[FONT] license -> {dest.name}")
    except Exception as exc:
        print(f"[FONT] license skipped ({path}): {exc}", file=sys.stderr)


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    for owner, repo, target_name in REPOS:
        try:
            release = get_json(f"https://api.github.com/repos/{owner}/{repo}/releases/latest")
            asset = pick_asset(release)
            if asset is None:
                print(f"[FONT] {repo}: no 12px asset", file=sys.stderr)
                continue
            asset_obj = next(a for a in release["assets"] if a["name"] == asset)
            print(f"[FONT] {repo} {release['tag_name']} -> {asset} ({asset_obj['size']} bytes)")
            blob = download_zip(asset_obj["browser_download_url"])
            with zipfile.ZipFile(BytesIO(blob)) as zf:
                font_name = choose_font(zf.namelist())
                if font_name is None:
                    print(f"[FONT] {repo}: zip has no otf/ttf", file=sys.stderr)
                    continue
                target = OUT / target_name
                with zf.open(font_name) as src, target.open("wb") as dst:
                    shutil.copyfileobj(src, dst)
                print(f"[FONT] wrote {target.name} from {font_name}")
            fetch_license(owner, repo, "LICENSE-OFL", OUT / f"OFL-{repo}.txt")
        except Exception as exc:
            print(f"[FONT] {repo} failed: {exc}", file=sys.stderr)
    print("[FONT] done; rerun python tools/gen_pixel_font_atlas.py to refresh the pixel atlas")


if __name__ == "__main__":
    main()
