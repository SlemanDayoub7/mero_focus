#!/usr/bin/env python3
"""Rasterise the collage layers and compare them with the source artwork.

A blind check: the model writing the SVGs cannot see them, so the composite is
compared with the original as numbers -- per-region mean colour, luminance and
saturation on the same grid used to read the source image.

Run:  python tool/collage/check_composite.py
"""

from __future__ import annotations

import colorsys
import io
import json
from pathlib import Path

import resvg_py
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
SVG_DIR = ROOT / "assets" / "images" / "collage"
SOURCE = ROOT / "assets" / "images" / "timer" / "timer_background.jpg"

GX, GY = 12, 18


def render(svg_id: str, w: int, h: int) -> Image.Image:
    raw = resvg_py.svg_to_bytes(svg_path=str(SVG_DIR / f"{svg_id}.svg"), width=w, height=h)
    return Image.open(io.BytesIO(bytes(raw))).convert("RGBA")


def composite(size: tuple[int, int]) -> Image.Image:
    manifest = json.loads((SVG_DIR / "collage_layers.json").read_text(encoding="utf-8"))
    out = Image.new("RGBA", size, (0, 0, 0, 255))
    for layer in sorted(manifest["layers"], key=lambda l: l["z"]):
        out.alpha_composite(render(layer["id"], *size))
    return out.convert("RGB")


def grid(img: Image.Image) -> list[tuple[int, int, int]]:
    small = img.resize((GX, GY), Image.LANCZOS).convert("RGB")
    data = small.tobytes()
    return [(data[i], data[i + 1], data[i + 2]) for i in range(0, len(data), 3)]


def describe(name: str, img: Image.Image) -> list[str]:
    cells = grid(img)
    lum, sat = [], []
    for r, g, b in cells:
        h, l, s = colorsys.rgb_to_hls(r / 255, g / 255, b / 255)
        lum.append(l)
        sat.append(s)
    rows = []
    for y in range(GY):
        row = ""
        for x in range(GX):
            v = lum[y * GX + x]
            row += str(min(9, int(v * 10)))
        rows.append(row)
    print(f"\n--- {name}: luminance grid ---")
    print("\n".join(rows))
    print(f"{name}: mean L={sum(lum) / len(lum):.3f} mean S={sum(sat) / len(sat):.3f}")
    return rows


def closest_palette(img: Image.Image) -> list[tuple[str, float]]:
    q = img.quantize(colors=8, method=Image.MEDIANCUT)
    palette = q.getpalette()
    out = []
    total = img.size[0] * img.size[1]
    for count, index in sorted(q.getcolors(), reverse=True):
        r, g, b = palette[index * 3 : index * 3 + 3]
        out.append((f"#{r:02X}{g:02X}{b:02X}", 100 * count / total))
    return out


def main() -> None:
    original = Image.open(SOURCE).convert("RGB")
    built = composite((1440, 2160))

    describe("original", original)
    describe("composite", built)

    print("\n--- palette: original ---")
    for hexv, pct in closest_palette(original):
        print(f"{pct:5.1f}%  {hexv}")
    print("--- palette: composite ---")
    for hexv, pct in closest_palette(built):
        print(f"{pct:5.1f}%  {hexv}")

    # distance per grid cell
    a, b = grid(original), grid(built)
    deltas = []
    for (r1, g1, b1), (r2, g2, b2) in zip(a, b):
        deltas.append(((r1 - r2) ** 2 + (g1 - g2) ** 2 + (b1 - b2) ** 2) ** 0.5)
    mean = sum(deltas) / len(deltas)
    print(f"\nmean per-cell RGB distance: {mean:.1f} / 441")
    worst = sorted(range(len(deltas)), key=lambda i: -deltas[i])[:6]
    print("worst cells (x,y: original -> composite, delta):")
    for i in worst:
        x, y = i % GX, i // GX
        print(f"  ({x:2d},{y:2d}) {a[i]} -> {b[i]}  {deltas[i]:.0f}")

    built.save(ROOT / "tool" / "collage" / "composite-check.png")


if __name__ == "__main__":
    main()
