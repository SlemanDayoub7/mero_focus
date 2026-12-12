#!/usr/bin/env python3
"""Check the collage's *framing* on real screens, not just its geometry.

`check_composite.py` proves the pieces rebuild the source artwork. This script
proves the other half: that the pieces still compose once the viewport is a
phone instead of the artwork's 2:3 poster. It applies exactly the placement the
Flutter painter uses (see `CollageLayerPainter`):

    scale  = w / W  (fit=width) | h / H (height) | max(w/W, h/H) (cover)
    origin = (w * at.x - anchor.x * scale, h * at.y - anchor.y * scale)

and reports what ends up on screen: palette shares, luminance and how many
pieces survive. Run after any change to LAYERS in build_collage.py.

Run:  python tool/collage/check_framing.py
"""

from __future__ import annotations

import io
import json
from pathlib import Path

import resvg_py
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
SVG_DIR = ROOT / "assets" / "images" / "collage"
W, H = 1440, 2160

SCREENS = {
    "poster 2:3": (720, 1080),
    "phone 9:19.5": (1080, 2340),
    "small phone 9:16": (1080, 1920),
    "tablet 3:4": (1600, 2133),
}


def render(svg_id: str, width: int, height: int) -> Image.Image:
    raw = resvg_py.svg_to_bytes(
        svg_path=str(SVG_DIR / f"{svg_id}.svg"), width=width, height=height
    )
    return Image.open(io.BytesIO(bytes(raw))).convert("RGBA")


def frame(layers: list[dict], size: tuple[int, int]) -> tuple[Image.Image, list[str]]:
    w, h = size
    out = Image.new("RGBA", size, (0, 0, 0, 255))
    on_screen: list[str] = []
    for layer in sorted(layers, key=lambda l: l["z"]):
        fit = layer["fit"]
        scale = (
            w / W
            if fit == "width"
            else h / H
            if fit == "height"
            else max(w / W, h / H)
        )
        aw, ah = round(W * scale), round(H * scale)
        ox = round(w * layer["at"][0] - layer["anchor"][0] * scale)
        oy = round(h * layer["at"][1] - layer["anchor"][1] * scale)
        art = render(layer["id"], aw, ah)

        # Is any painted pixel of this piece inside the screen?
        visible = art.crop(
            (
                max(0, -ox),
                max(0, -oy),
                min(aw, w - ox),
                min(ah, h - oy),
            )
        )
        if visible.size[0] > 0 and visible.size[1] > 0:
            if visible.getchannel("A").getextrema()[1] > 0:
                on_screen.append(layer["id"])
        out.alpha_composite(art, (ox, oy))
    return out.convert("RGB"), on_screen


def shares(img: Image.Image) -> tuple[float, float, float]:
    small = img.resize((120, 260), Image.LANCZOS).convert("RGB")
    salmon = paper = field = 0
    data = small.tobytes()
    for i in range(0, len(data), 3):
        r, g, b = data[i], data[i + 1], data[i + 2]
        if r > 150 and r - b > 40:  # salmon paper
            salmon += 1
        elif r > 190 and g > 185 and b > 175:  # printed paper white
            paper += 1
        else:
            field += 1
    total = salmon + paper + field
    return 100 * salmon / total, 100 * paper / total, 100 * field / total


def main() -> None:
    manifest = json.loads((SVG_DIR / "collage_layers.json").read_text(encoding="utf-8"))
    layers = manifest["layers"]
    expected = {l["id"] for l in layers if l["id"] != "00_backdrop"}

    for name, size in SCREENS.items():
        img, on_screen = frame(layers, size)
        salmon, paper, field = shares(img)
        missing = sorted(expected - set(on_screen))
        status = "all pieces visible" if not missing else f"MISSING: {', '.join(missing)}"
        print(
            f"{name:>17}  salmon {salmon:4.1f}%  paper {paper:4.1f}%  "
            f"field {field:4.1f}%  {status}"
        )


if __name__ == "__main__":
    main()
