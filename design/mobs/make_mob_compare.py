#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""通用小怪 RD Flow 候選對比圖（contact / ingame / picks）。

用法（以 swarm 為例）：
  python make_mob_compare.py --mob swarm contact walk attack hurt dead
  python make_mob_compare.py --mob swarm ingame attack 8101
  python make_mob_compare.py --mob swarm picks --picks walk=8000,attack=8101,hurt=8200,dead=8300
"""

from __future__ import annotations

import argparse
import ast
import re
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFont

ROOT = Path("D:/超級混亂")
BG = (18, 30, 41)
CHECK_A = (24, 38, 50)
CHECK_B = (30, 46, 59)
ACTIONS = ["idle", "walk", "attack", "hurt", "dead"]
SHEET_ACTIONS = {"idle": "idle", "walk": "move", "attack": "attack", "hurt": "hurt", "dead": "death"}


def font(size: int) -> ImageFont.FreeTypeFont:
    for p in ["C:/Windows/Fonts/arial.ttf", "C:/Windows/Fonts/msyh.ttc"]:
        if Path(p).exists():
            return ImageFont.truetype(p, size)
    return ImageFont.load_default()


def checker(w: int, h: int, cell: int = 12) -> Image.Image:
    im = Image.new("RGBA", (w, h), BG + (255,))
    d = ImageDraw.Draw(im)
    for y in range(0, h, cell):
        for x in range(0, w, cell):
            if ((x // cell) + (y // cell)) % 2 == 0:
                d.rectangle([x, y, x + cell - 1, y + cell - 1], fill=CHECK_A + (255,))
    return im


def fit_crop(im: Image.Image, box: tuple[int, int]) -> Image.Image:
    im = im.convert("RGBA")
    a = np.asarray(im)[:, :, 3]
    ys, xs = np.where(a > 0)
    if len(xs) == 0:
        return Image.new("RGBA", box, (0, 0, 0, 0))
    im = im.crop((int(xs.min()), int(ys.min()), int(xs.max()) + 1, int(ys.max()) + 1))
    bw, bh = box
    scale = min(bw / im.width, bh / im.height)
    return im.resize((max(1, round(im.width * scale)), max(1, round(im.height * scale))), Image.NEAREST)


def paste_centered(canvas: Image.Image, im: Image.Image, cx: int, cy: int) -> None:
    canvas.alpha_composite(im, (cx - im.width // 2, cy - im.height // 2))


class MobCtx:
    def __init__(self, mob: str, frame: int, baseline: int):
        self.mob = mob
        self.frame = frame
        self.baseline = baseline
        self.here = ROOT / "design/mobs/modern_forest" / mob
        self.cand = self.here / "candidates_rdflow"
        self.sprites = ROOT / "assets/sprites"
        run = (self.here / "run_mob.py").read_text(encoding="utf-8")
        tree = ast.parse(run)
        self.seeds = {}
        for node in tree.body:
            if isinstance(node, ast.Assign) and any(getattr(t, "id", "") == "SEEDS" for t in node.targets):
                raw = ast.literal_eval(node.value)
                self.seeds = {k: (list(v) if isinstance(v, (list, tuple)) else list(range(v, v + 4)))
                              for k, v in raw.items()}
        suffix = "_v1"
        for node in tree.body:
            if isinstance(node, ast.Assign) and any(getattr(t, "id", "") == "OUT_SUFFIX" for t in node.targets):
                suffix = ast.literal_eval(node.value)
        self.suffix = suffix

    def folder(self, action: str) -> Path:
        return self.cand / f"{action}{self.suffix}"

    def candidate(self, action: str, seed: int) -> Image.Image:
        matches = list(self.folder(action).glob(f"*-{seed}-x8.png"))
        if not matches:
            raise FileNotFoundError(f"missing candidate {action} {seed} in {self.folder(action)}")
        return Image.open(matches[0]).convert("RGBA")

    def ref_frame(self, action: str) -> Image.Image:
        target = SHEET_ACTIONS[action]
        path = self.sprites / f"{self.mob}_{target}.png"
        if not path.exists():
            path = self.sprites / f"{self.mob}_idle.png"
        sheet = Image.open(path).convert("RGBA")
        return sheet.crop((0, 0, self.frame, self.frame))

    def ref_label(self, action: str) -> str:
        target = SHEET_ACTIONS[action]
        if (self.sprites / f"{self.mob}_{target}.png").exists():
            return f"existing {self.mob} {target} F0"
        return f"existing {self.mob} idle F0"

    def contact(self, action: str) -> Path:
        cw, ch, head = 240, 232, 28
        out = Image.new("RGBA", (cw * 5, ch + head), BG + (255,))
        d = ImageDraw.Draw(out)
        f = font(15)
        items = [(self.ref_label(action), self.ref_frame(action))]
        for s in self.seeds[action]:
            items.append((f"{action} seed {s}", self.candidate(action, s)))
        for i, (label, im) in enumerate(items):
            x0 = i * cw
            out.paste(checker(cw, ch), (x0, head))
            d.rectangle([x0, head, x0 + cw - 1, head + ch - 1], outline=(48, 70, 86), width=1)
            d.text((x0 + 8, 6), label, fill=(225, 236, 240), font=f)
            fit = fit_crop(im, (cw - 24, ch - 24))
            paste_centered(out, fit, x0 + cw // 2, head + ch // 2)
        dst = self.folder(action) / f"contact_{action}{self.suffix}_vs_existing.png"
        out.convert("RGB").save(dst)
        print("contact ->", dst, flush=True)
        return dst

    def ingame(self, action: str, seed: int) -> Path:
        pad, head = 12, 26
        pw, ph = 360, 360
        w, h = pw * 2 + pad * 3, (ph + head) * 2 + pad * 3
        out = Image.new("RGBA", (w, h), BG + (255,))
        d = ImageDraw.Draw(out)
        f = font(15)
        bg = checker(w, h)
        for col, (label, im) in enumerate([(self.ref_label(action), self.ref_frame(action)),
                                           (f"RD {action} {seed}", self.candidate(action, seed))]):
            x0, y0 = pad + col * (pw + pad), pad + head
            y1 = pad + (ph + head + pad) + head
            d.text((x0 + 4, y0 - 21), label, fill=(225, 236, 240), font=f)
            d.text((x0 + 4, y1 - 21), "2x detail zoom (same scale)", fill=(225, 236, 240), font=f)
            cell = bg.crop((x0, y0, x0 + pw, y0 + ph))
            fit = fit_crop(im, (pw - 20, ph - 40))
            scale = min(1.0, 200 / fit.height)
            fit = fit.resize((max(1, round(fit.width * scale)), max(1, round(fit.height * scale))), Image.NEAREST)
            paste_centered(cell, fit, pw // 2, ph // 2)
            out.paste(cell, (x0, y0))
            zoom = cell.crop((90, 90, 270, 270)).resize((pw, ph), Image.NEAREST)
            out.paste(zoom, (x0, y1))
        for r in range(2):
            for c in range(2):
                x0 = pad + c * (pw + pad)
                y0 = pad + r * (ph + head + pad) + head
                d.rectangle([x0, y0, x0 + pw - 1, y0 + ph - 1], outline=(48, 70, 86), width=1)
        dst = self.folder(action) / f"{self.mob}_{action}_ingame_{seed}.png"
        out.convert("RGB").save(dst)
        print("ingame ->", dst, flush=True)
        return dst

    def picks(self, picks: dict[str, int]) -> Path:
        cw, ch, head = 250, 250, 30
        out = Image.new("RGBA", (cw * 4, ch + head), BG + (255,))
        d = ImageDraw.Draw(out)
        f = font(16)
        for i, action in enumerate(ACTIONS):
            x0 = i * cw
            out.paste(checker(cw, ch), (x0, head))
            d.rectangle([x0, head, x0 + cw - 1, head + ch - 1], outline=(48, 70, 86), width=1)
            d.text((x0 + 10, 6), f"{action}  seed {picks[action]}", fill=(225, 236, 240), font=f)
            fit = fit_crop(self.candidate(action, picks[action]), (cw - 20, ch - 20))
            paste_centered(out, fit, x0 + cw // 2, head + ch // 2)
        dst = self.cand / f"{self.mob}{self.suffix}_four_actions_picks.png"
        out.convert("RGB").save(dst)
        print("picks ->", dst, flush=True)
        return dst


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--mob", required=True)
    ap.add_argument("--frame", type=int, required=True)
    ap.add_argument("--baseline", type=int, required=True)
    ap.add_argument("--picks", default="", help="walk=8000,attack=8101,hurt=8200,dead=8300")
    ap.add_argument("mode", choices=["contact", "ingame", "picks"])
    ap.add_argument("args", nargs="*")
    ns = ap.parse_args()
    ctx = MobCtx(ns.mob, ns.frame, ns.baseline)
    if ns.mode == "contact":
        for a in ns.args:
            ctx.contact(a)
    elif ns.mode == "ingame":
        ctx.ingame(ns.args[0], int(ns.args[1]))
    elif ns.mode == "picks":
        picks = dict((k, int(v)) for k, v in (p.split("=") for p in ns.picks.split(",")))
        ctx.picks(picks)


if __name__ == "__main__":
    main()
