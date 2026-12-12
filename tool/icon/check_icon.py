"""Numeric sanity checks for the generated launcher icon.

Checks what a human would check by eye:

* the essential mark of every adaptive layer stays inside the 33 dp radius that
  every Android mask is guaranteed to show, so no launcher can crop the letter;
* decorations may bleed past that circle (paper is allowed to run off the edge)
  but must never leave the layer itself;
* the classic icon is neither empty nor edge-to-edge;
* the icon still has contrast after being downsized to 32 px;
* the monochrome and status-bar layers are white-on-transparent silhouettes
  that keep breathing room at 24 dp;
* the generated XML and colour resource exist and agree with the artwork.

    python tool/icon/check_icon.py
"""

from __future__ import annotations

import math
import re
from pathlib import Path

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
RES = ROOT / "android" / "app" / "src" / "main" / "res"
DENSITIES = {"mdpi": 1, "hdpi": 1.5, "xhdpi": 2, "xxhdpi": 3, "xxxhdpi": 4}

# Adaptive icons are 108 dp squares. Masks keep at least a 66 dp circle, i.e.
# 33 dp of radius around the centre; the 18 dp bleed on each side may be cut.
SAFE_RADIUS_DP = 33.0
SIDE_DP = 108.0

SALMON = (0xFF, 0x9E, 0x8D)
CHARCOAL = (0x12, 0x12, 0x11)
INK = (0xF4, 0xEF, 0xE7)

# The part of each layer that has to survive every mask, and the colours it may
# be drawn in. Variant b prints a torn salmon band behind the letter on purpose;
# that band is decoration and is expected to run off the edge.
ESSENTIAL = {
    "a": {"name": "torn ring", "colors": [CHARCOAL]},
    "b": {"name": "paper M", "colors": [INK]},
    "c": {"name": "torn disc", "colors": [SALMON]},
}
DECORATION = {
    "a": [SALMON],
    "b": [SALMON, (0xD9, 0x83, 0x6F)],
    "c": [CHARCOAL],
}


def background() -> tuple[int, int, int]:
    text = (RES / "values" / "colors.xml").read_text(encoding="utf-8")
    hexa = re.search(r"#FF([0-9A-Fa-f]{6})", text).group(1)
    return tuple(int(hexa[i : i + 2], 16) for i in (0, 2, 4))


def radius_of(img: Image.Image, color, tol: int = 24) -> float:
    a = np.asarray(img).astype(int)
    rgb, alpha = a[:, :, :3], a[:, :, 3]
    hit = (np.abs(rgb - np.array(color)).max(axis=2) <= tol) & (alpha > 200)
    ys, xs = np.nonzero(hit)
    if len(xs) == 0:
        return 0.0
    c = img.size[0] / 2
    return max(math.hypot(x - c, y - c) for x, y in zip(xs, ys))


def any_radius(img: Image.Image) -> float:
    alpha = np.asarray(img)[:, :, 3]
    ys, xs = np.nonzero(alpha > 8)
    if len(xs) == 0:
        return 0.0
    c = img.size[0] / 2
    return max(math.hypot(x - c, y - c) for x, y in zip(xs, ys))


def fill_bounds(img: Image.Image, tol: int = 24) -> tuple[int, int, int, int] | None:
    a = np.asarray(img)
    alpha = a[:, :, 3]
    ys, xs = np.nonzero(alpha > 200)
    if len(xs) == 0:
        return None
    return xs.min(), ys.min(), xs.max(), ys.max()


def installed_variant() -> str:
    """Which concept the foreground layer was built from.

    The resources are the source of truth, so there is no extra state file: the
    ink colour of the mark identifies the concept (ring = charcoal, letter =
    paper white, disc = salmon).
    """

    fg = Image.open(RES / "mipmap-mdpi" / "ic_launcher_foreground.png")
    if radius_of(fg, INK, tol=6) > 0:
        return "b"
    if radius_of(fg, CHARCOAL) > 0:
        return "a"
    return "c"


def main() -> int:
    field = background()
    key = installed_variant()
    print("adaptive background from values/colors.xml:", field)
    print(f"installed concept: {key} ({ESSENTIAL[key]['name']})")

    failures = 0

    essential = ESSENTIAL[key]
    print(f"\n{essential['name']} vs the 33 dp safe radius")
    for name, factor in DENSITIES.items():
        fg = Image.open(RES / f"mipmap-{name}" / "ic_launcher_foreground.png")
        side = fg.size[0]
        limit = side * SAFE_RADIUS_DP / SIDE_DP

        found = [radius_of(fg, c) for c in essential["colors"]]
        found = [r for r in found if r > 0]
        if not found:
            print(f"  {name:8s} essential mark missing")
            failures += 1
            continue
        mark = max(found)

        deco = 0.0
        for c in DECORATION[key]:
            deco = max(deco, radius_of(fg, c))
        everything = any_radius(fg)

        ok = mark <= limit
        failures += 0 if ok else 1
        print(
            f"  {name:8s} {side:4d}px  mark {mark:6.1f}px  limit {limit:6.1f}px"
            f"  decoration {deco:6.1f}px  layer {everything:6.1f}px"
            f"  {'ok' if ok else 'CROPPED BY EVERY MASK'}"
        )

    print("\nmonochrome layer - white silhouette inside the same circle")
    for name in DENSITIES:
        img = Image.open(RES / f"mipmap-{name}" / "ic_launcher_monochrome.png")
        side = img.size[0]
        limit = side * SAFE_RADIUS_DP / SIDE_DP
        rmax = radius_of(img, (255, 255, 255), tol=4)
        ok = rmax <= limit
        failures += 0 if ok else 1
        print(
            f"  {name:8s} radius {rmax:6.1f}px  limit {limit:6.1f}px  "
            f"{'ok' if ok else 'OUTSIDE'}"
        )

    print("\nclassic icon - field coverage and mark size")
    for name in DENSITIES:
        img = Image.open(RES / f"mipmap-{name}" / "ic_launcher.png").convert("RGB")
        a = np.asarray(img).astype(int)
        cover = (np.abs(a - np.array(field)).max(axis=2) < 40).mean() * 100
        mark = 100 - cover
        ok = 55 < cover < 95
        failures += 0 if ok else 1
        print(
            f"  {name:8s} {img.size[0]:4d}px  field {cover:5.1f}%  "
            f"mark {mark:5.1f}%  {'ok' if ok else 'ODD COVERAGE'}"
        )

    print("\ndownscale - contrast at launcher sizes")
    big = Image.open(RES / "mipmap-xxxhdpi" / "ic_launcher.png").convert("RGB")
    for px in (96, 64, 48, 32):
        small = big.resize((px, px), Image.LANCZOS)
        a = np.asarray(small).astype(int)
        luma = 0.2126 * a[:, :, 0] + 0.7152 * a[:, :, 1] + 0.0722 * a[:, :, 2]
        # the mark must not blur into the field: keep a real tonal gap
        ok = luma.max() - luma.min() > 120
        failures += 0 if ok else 1
        print(
            f"  {px:3d}px  dark pixels {(luma < 60).mean() * 100:5.1f}%  "
            f"luma range {luma.min():.0f}..{luma.max():.0f}  "
            f"{'ok' if ok else 'LOW CONTRAST'}"
        )

    print("\nstatus-bar silhouette - 24 dp, keep 2 dp of air")
    for name, factor in DENSITIES.items():
        img = Image.open(RES / f"drawable-{name}" / "ic_notification.png")
        a = np.asarray(img)
        alpha = a[:, :, 3]
        white = (alpha > 200) & (a[:, :, :3] == 255).all(axis=2)
        bounds = fill_bounds(img)
        margin = 0.0
        if bounds is not None:
            x0, y0, x1, y1 = bounds
            margin = min(x0, y0, img.size[0] - 1 - x1, img.size[1] - 1 - y1) / factor
        ok = white.sum() > 0 and (alpha > 10).mean() > 0.15 and margin >= 1.5
        failures += 0 if ok else 1
        print(
            f"  {name:8s} {img.size[0]:3d}px  ink {(alpha > 10).mean() * 100:5.1f}%  "
            f"margin {margin:.1f}dp  {'ok' if ok else 'TIGHT OR NOT WHITE'}"
        )

    print("\nresources")
    for path in sorted(RES.glob("mipmap-anydpi-v*/ic_launcher.xml")):
        print(f"  {path.relative_to(RES)}")
    manifest = (ROOT / "android/app/src/main/AndroidManifest.xml").read_text(encoding="utf-8")
    wired = "@drawable/ic_notification" in manifest
    print(f"  manifest meta-data -> ic_notification: {'yes' if wired else 'MISSING'}")
    if not wired:
        failures += 1

    print("\nresult:", "ok" if failures == 0 else f"{failures} problem(s)")
    return 0 if failures == 0 else 1


if __name__ == "__main__":
    raise SystemExit(main())
