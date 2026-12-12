"""Builds the Mero Focus launcher icon from the collage language.

Design rules shared with the in-app artwork:

* salmon paper field (``#FF9E8D``),
* charcoal cut-outs (``#121211``) with a hard, blur-free under-print
  (``#D9836F``) offset by a few pixels,
* torn / hand-cut edges instead of perfect geometry,
* no gradients, no glow, no "app store" gloss.

Three concepts are rendered as review sheets; one of them is written into the
Android resources. Everything is generated, so the icon can be re-tuned by
editing the numbers below and re-running the script.

    python tool/icon/build_icons.py              # previews + installs variant b
    python tool/icon/build_icons.py --variant a  # another concept
    python tool/icon/build_icons.py --preview-only

Preview sheets land in ``tool/icon/preview/``.
"""

from __future__ import annotations

import argparse
import math
import random
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[2]
RES = ROOT / "android" / "app" / "src" / "main" / "res"
PREVIEW = Path(__file__).resolve().parent / "preview"

# --------------------------------------------------------------------------
# Palette (kept in sync with lib/core/theme/app_colors.dart)
# --------------------------------------------------------------------------
SALMON = (0xFF, 0x9E, 0x8D)
SALMON_DEEP = (0xD9, 0x83, 0x6F)
CHARCOAL = (0x12, 0x12, 0x11)
INK = (0xF4, 0xEF, 0xE7)
RED = (0xC6, 0x3A, 0x2E)
PAPER = (0xF4, 0xEF, 0xE7)

SIZE = 1024  # final pixel size of a preview
SS = 4  # supersampling factor
CANVAS = SIZE * SS
CENTER = CANVAS / 2
TAU = math.tau

# Art radius as a fraction of the canvas half-width.
# A launcher icon has to survive two very different crops, so each concept is
# rendered twice: tight for the classic icon, smaller for the adaptive one
# (which keeps only the central 66 of 108 dp inside a round mask).
PREVIEW_RATIO = {"a": 0.84, "b": 0.95, "c": 0.84}
ADAPTIVE_RATIO = {"a": 0.545, "b": 0.50, "c": 0.545}
LEGACY_RATIO = {"a": 0.72, "b": 0.75, "c": 0.72}

# What the adaptive background layer paints behind the foreground.
BACKGROUND = {"a": SALMON, "b": CHARCOAL, "c": CHARCOAL}


# --------------------------------------------------------------------------
# Hand-cut geometry
# --------------------------------------------------------------------------
def _harmonics(seed: int, count: int = 4) -> list[tuple[float, float, float]]:
    rnd = random.Random(seed)
    return [
        (i + 1.0, rnd.uniform(0, TAU), rnd.uniform(0.55, 1.0))
        for i in range(count)
    ]


def _wobble(t: float, harmonics: list[tuple[float, float, float]], amp: float) -> float:
    total = sum(w * math.sin(f * t + p) for f, p, w in harmonics)
    norm = sum(w for _, _, w in harmonics)
    return amp * total / norm


def _torn_ring(
    start: float,
    end: float,
    r_out: float,
    r_in: float,
    seed: int,
    stroke: float,
) -> list[tuple[float, float]]:
    """A ring segment whose two edges and both ends are hand-cut."""

    outer_h = _harmonics(seed)
    inner_h = _harmonics(seed + 7)
    end_h = _harmonics(seed + 13, 2)
    steps = 300

    def point(a: float, r: float) -> tuple[float, float]:
        return (r * math.cos(a), r * math.sin(a))

    def taper(t: float) -> float:
        # the cut gets rougher towards the ends, like a torn strip
        return 0.55 + 1.2 * (abs(t - 0.5) * 2) ** 2.4

    outer = []
    for i in range(steps + 1):
        t = i / steps
        a = start + (end - start) * t
        r = r_out + _wobble(a * 3.0, outer_h, stroke * 0.09 * taper(t))
        outer.append(point(a, r))

    inner = []
    for i in range(steps + 1):
        t = i / steps
        a = end - (end - start) * t
        r = r_in + _wobble(a * 3.0, inner_h, stroke * 0.085 * taper(t))
        inner.append(point(a, r))

    def cap(a: float, n: int = 9) -> list[tuple[float, float]]:
        pts = []
        for i in range(1, n):
            s = i / n
            r = r_out + (r_in - r_out) * s
            # lateral jitter, expressed as an angle so it scales with the radius
            a2 = a + _wobble(s * 4.0, end_h, 0.045) * (stroke / max(r, 1.0))
            pts.append(point(a2, r))
        return pts

    return outer + cap(end) + inner + cap(start)


def _torn_disc(r: float, seed: int, amp: float, steps: int = 420) -> list[tuple[float, float]]:
    h = _harmonics(seed)
    pts = []
    for i in range(steps):
        a = TAU * i / steps
        rr = r + _wobble(a, h, amp)
        pts.append((rr * math.cos(a), rr * math.sin(a)))
    return pts


def _place(points, dx: float = 0.0, dy: float = 0.0):
    return [(CENTER + x + dx, CENTER + y + dy) for x, y in points]


def _canvas() -> tuple[Image.Image, ImageDraw.ImageDraw]:
    img = Image.new("RGBA", (CANVAS, CANVAS), (0, 0, 0, 0))
    return img, ImageDraw.Draw(img)


# --------------------------------------------------------------------------
# Concept A: the timer ring, as a torn strip of charcoal paper on salmon paper
# --------------------------------------------------------------------------
def draw_ring(art: float, *, monochrome: bool = False, background: bool = True) -> Image.Image:
    img, d = _canvas()
    if not monochrome and background:
        d.rectangle([0, 0, CANVAS, CANVAS], fill=SALMON)

    stroke = art * 0.30
    r_out, r_in = art, art - stroke

    # 300 degrees, open at the top like a clock that is still running rather
    # than a closed "loading" ring. Image space has y pointing down, so 270 is
    # straight up.
    start, end = math.radians(-59), math.radians(239)

    if not monochrome:
        shadow = _torn_ring(start, end, r_out, r_in, 21, stroke)
        d.polygon(_place(shadow, art * 0.012, art * 0.026), fill=SALMON_DEEP)

    body = _torn_ring(start, end, r_out, r_in, 5, stroke)
    d.polygon(_place(body), fill=(255, 255, 255, 255) if monochrome else CHARCOAL)

    return img


# --------------------------------------------------------------------------
# Concept B: a paper-cut M over a torn salmon band
# --------------------------------------------------------------------------
def draw_letter(art: float, *, monochrome: bool = False, background: bool = True) -> Image.Image:
    img, d = _canvas()

    if not monochrome:
        if background:
            d.rectangle([0, 0, CANVAS, CANVAS], fill=CHARCOAL)

        # Torn salmon band, printed behind the letter at a slight angle. It has
        # to stay thin: the M covers its middle, so the band is only read from
        # the two counters and the four corners.
        band = _torn_band(art * 2.55, art * 0.155, seed=61)
        band = _rotate(band, math.radians(-17))
        ox, oy = art * 0.020, art * 0.040
        d.polygon(_place(_shift(band, ox, oy)), fill=SALMON_DEEP)
        d.polygon(_place(band), fill=SALMON)

    parts = _m_parts(art)
    if not monochrome:
        ox, oy = art * 0.028, art * 0.042
        for pts in parts:
            d.polygon(_shift(pts, ox, oy), fill=SALMON_DEEP)

    ink = (255, 255, 255, 255) if monochrome else INK
    for pts in parts:
        d.polygon(pts, fill=ink)

    return img


def _m_parts(art: float) -> list[list[tuple[float, float]]]:
    """Two stems and two diagonals, cut as separate pieces of paper."""

    half = art * 0.135  # half the thickness of every stroke
    top, bottom = -art * 0.78, art * 0.78
    left, right = -art * 0.60, art * 0.60
    apex = (0.0, art * 0.55)

    def rect(x: float) -> list[tuple[float, float]]:
        return [
            (CENTER + x - half, CENTER + top),
            (CENTER + x + half, CENTER + top),
            (CENTER + x + half, CENTER + bottom),
            (CENTER + x - half, CENTER + bottom),
        ]

    def stroke(p, q, into: float, out: float) -> list[tuple[float, float]]:
        dx, dy = q[0] - p[0], q[1] - p[1]
        length = math.hypot(dx, dy)
        ux, uy = dx / length, dy / length
        nx, ny = -uy * half, ux * half
        sx, sy = p[0] - ux * into, p[1] - uy * into
        ex, ey = q[0] + ux * out, q[1] + uy * out
        return [
            (CENTER + sx + nx, CENTER + sy + ny),
            (CENTER + ex + nx, CENTER + ey + ny),
            (CENTER + ex - nx, CENTER + ey - ny),
            (CENTER + sx - nx, CENTER + sy - ny),
        ]

    # The diagonals start inside the stems and finish just past the apex, so
    # the joints read as folded paper instead of leaving notches.
    return [
        rect(left),
        rect(right),
        stroke((left, top), apex, into=half * 1.1, out=half * 0.55),
        stroke((right, top), apex, into=half * 1.1, out=half * 0.55),
    ]


def _torn_band(half_len: float, half_thick: float, seed: int) -> list[tuple[float, float]]:
    """A horizontal strip with torn long edges, centred on the origin."""

    top_h = _harmonics(seed)
    bot_h = _harmonics(seed + 5)
    steps = 90
    top, bottom = [], []
    for i in range(steps + 1):
        t = i / steps
        x = -half_len + 2 * half_len * t
        edge = min(t, 1 - t) * 6
        top.append((x, -half_thick + _wobble(t * 9.0, top_h, half_thick * 0.22 * edge)))
        bottom.append((x, half_thick + _wobble(t * 9.0, bot_h, half_thick * 0.22 * edge)))
    return top + bottom[::-1]


def _rotate(points, angle: float) -> list[tuple[float, float]]:
    c, s = math.cos(angle), math.sin(angle)
    return [(x * c - y * s, x * s + y * c) for x, y in points]


def _shift(points, dx: float, dy: float) -> list[tuple[float, float]]:
    return [(x + dx, y + dy) for x, y in points]


# --------------------------------------------------------------------------
# Concept C: a cut salmon disc carrying one red squiggle
# --------------------------------------------------------------------------
def draw_squiggle(art: float, *, monochrome: bool = False, background: bool = True) -> Image.Image:
    img, d = _canvas()

    if monochrome:
        d.polygon(_place(_torn_disc(art, 31, art * 0.022)), fill=(255, 255, 255, 255))
        return img

    if background:
        d.rectangle([0, 0, CANVAS, CANVAS], fill=CHARCOAL)
    disc = _torn_disc(art, 31, art * 0.022)
    d.polygon(_place(disc, art * 0.012, art * 0.026), fill=SALMON_DEEP)
    d.polygon(_place(disc), fill=SALMON)

    pts = []
    turns, n = 2.1, 260
    for i in range(n + 1):
        t = i / n
        a = -math.pi / 2 + TAU * turns * t + 0.10 * math.sin(t * TAU * 1.7)
        r = art * (0.78 - 0.58 * t)
        pts.append((CENTER + r * math.cos(a), CENTER + r * math.sin(a)))

    width = max(2, int(art * 0.095))
    d.line(pts, fill=RED, width=width, joint="curve")
    tip = art * 0.075
    d.ellipse([pts[-1][0] - tip, pts[-1][1] - tip, pts[-1][0] + tip, pts[-1][1] + tip], fill=RED)
    return img


VARIANTS = {
    "a": ("A · torn ring", draw_ring),
    "b": ("B · paper M", draw_letter),
    "c": ("C · squiggle disc", draw_squiggle),
}


# --------------------------------------------------------------------------
# Rendering helpers
# --------------------------------------------------------------------------
def render(
    key: str,
    ratio: float,
    side: int = SIZE,
    monochrome: bool = False,
    background: bool = True,
) -> Image.Image:
    _, draw = VARIANTS[key]
    art = CANVAS / 2 * ratio  # ratio is of the canvas half-width
    return draw(art, monochrome=monochrome, background=background).resize(
        (side, side), Image.LANCZOS
    )


def _mask_round(size: int) -> Image.Image:
    m = Image.new("L", (size * 4, size * 4), 0)
    ImageDraw.Draw(m).ellipse([0, 0, size * 4 - 1, size * 4 - 1], fill=255)
    return m.resize((size, size), Image.LANCZOS)


def _mask_squircle(size: int) -> Image.Image:
    m = Image.new("L", (size * 4, size * 4), 0)
    ImageDraw.Draw(m).rounded_rectangle(
        [0, 0, size * 4 - 1, size * 4 - 1], radius=size * 4 * 0.24, fill=255
    )
    return m.resize((size, size), Image.LANCZOS)


def _font(px: int, bold: bool = False) -> ImageFont.FreeTypeFont:
    name = "IBMPlexSans-Bold.ttf" if bold else "IBMPlexSans-Regular.ttf"
    return ImageFont.truetype(str(ROOT / "assets" / "fonts" / name), px)


def contact_sheet(path: Path) -> None:
    """One row per concept: the shape at 200 px, then at launcher sizes."""

    cell, label_w = 200, 330
    row_h = cell + 54
    sizes = (96, 64, 48, 32)
    width = label_w + cell + 14 + cell + 14 + sum(s + 16 for s in sizes) + 20
    height = 78 + row_h * len(VARIANTS) + 18

    sheet = Image.new("RGB", (width, height), PAPER)
    d = ImageDraw.Draw(sheet)
    d.text((24, 20), "Mero Focus — app icon candidates", font=_font(28, True), fill=CHARCOAL)
    d.text(
        (24, 52),
        "200 px · round mask · real launcher sizes (96 / 64 / 48 / 32)",
        font=_font(17),
        fill=(0x71, 0x6C, 0x64),
    )

    for row, key in enumerate(sorted(VARIANTS)):
        title, _ = VARIANTS[key]
        y = 78 + row * row_h
        art = render(key, PREVIEW_RATIO[key], cell)

        d.text((24, y + cell // 2 - 16), title, font=_font(22, True), fill=CHARCOAL)

        # square with the launcher squircle crop
        card = Image.new("RGB", (cell, cell), PAPER)
        crop = Image.new("RGBA", (cell, cell), (0, 0, 0, 0))
        crop.paste(art, (0, 0))
        crop.putalpha(_mask_squircle(cell))
        card.paste(crop, (0, 0), crop)
        sheet.paste(card, (label_w, y))

        # round mask on a neutral wall
        x = label_w + cell + 14
        wall = Image.new("RGB", (cell, cell), (0xE7, 0xDF, 0xD3))
        disc = art.copy()
        disc.putalpha(_mask_round(cell))
        wall.paste(disc, (0, 0), disc)
        sheet.paste(wall, (x, y))

        x += cell + 16
        for px in sizes:
            small = render(key, PREVIEW_RATIO[key], px)
            small.putalpha(_mask_round(px))
            sheet.paste(small, (x, y + (cell - px) // 2), small)
            x += px + 16

    sheet.save(path)


# --------------------------------------------------------------------------
# Android resources
# --------------------------------------------------------------------------
DENSITIES = {"mdpi": 1, "hdpi": 1.5, "xhdpi": 2, "xxhdpi": 3, "xxxhdpi": 4}

# Status-bar/notification icons are 24 dp white-on-transparent silhouettes.
# 0.80 keeps the mark at roughly 18 dp so Android has its 3 dp of air.
NOTIFICATION_DP = 24
NOTIFICATION_RATIO = 0.80

# Launch window: the mark alone, centred on the app's charcoal, so the app does
# not flash white before the first Flutter frame.
SPLASH_DP = 112

# Large icon for the reminder notifications: the app tile, cropped like a
# launcher icon. Rendered at 64 dp; Android scales it down for the content view.
NOTIFICATION_LARGE_DP = 64

ADAPTIVE_XML = """<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@color/ic_launcher_background" />
    <foreground android:drawable="@mipmap/ic_launcher_foreground" />{monochrome}
</adaptive-icon>
"""

COLORS_XML = """<?xml version="1.0" encoding="utf-8"?>
<resources>
    <!-- Paper field behind the launcher icon (see tool/icon). -->
    <color name="ic_launcher_background">{field}</color>
    <!-- Window background before the first Flutter frame. -->
    <color name="launch_background">{launch}</color>
</resources>
"""


def install(key: str = "a") -> None:
    for name, factor in DENSITIES.items():
        folder = RES / f"mipmap-{name}"
        folder.mkdir(parents=True, exist_ok=True)

        legacy = int(round(48 * factor))
        render(key, LEGACY_RATIO[key], legacy).save(
            folder / "ic_launcher.png", optimize=True
        )

        side = int(round(108 * factor))
        render(key, ADAPTIVE_RATIO[key], side, background=False).save(
            folder / "ic_launcher_foreground.png", optimize=True
        )
        render(key, ADAPTIVE_RATIO[key], side, monochrome=True, background=False).save(
            folder / "ic_launcher_monochrome.png", optimize=True
        )

        # The same silhouette at status-bar size. Android tints it, so the
        # foreground service and the reminder notifications stop showing a
        # white square where the app icon should be.
        drawable = RES / f"drawable-{name}"
        drawable.mkdir(parents=True, exist_ok=True)
        render(
            key,
            NOTIFICATION_RATIO,
            int(round(NOTIFICATION_DP * factor)),
            monochrome=True,
            background=False,
        ).save(drawable / "ic_notification.png", optimize=True)

        # Launch mark: the artwork without its field, so it sits directly on the
        # launch window colour.
        render(
            key,
            LEGACY_RATIO[key],
            int(round(SPLASH_DP * factor)),
            background=False,
        ).save(drawable / "launch_mark.png", optimize=True)

        # Reminder notifications show the app tile beside the text. Squircle
        # cropped so it sits in the notification like a launcher icon.
        large = int(round(NOTIFICATION_LARGE_DP * factor))
        tile = render(key, LEGACY_RATIO[key], large).convert("RGBA")
        tile.putalpha(_mask_squircle(large))
        tile.save(drawable / "ic_notification_large.png", optimize=True)

    (RES / "mipmap-anydpi-v26").mkdir(parents=True, exist_ok=True)
    (RES / "mipmap-anydpi-v26" / "ic_launcher.xml").write_text(
        ADAPTIVE_XML.format(monochrome=""), encoding="utf-8"
    )
    (RES / "mipmap-anydpi-v33").mkdir(parents=True, exist_ok=True)
    (RES / "mipmap-anydpi-v33" / "ic_launcher.xml").write_text(
        ADAPTIVE_XML.format(
            monochrome=(
                '\n    <monochrome android:drawable="@mipmap/ic_launcher_monochrome" />'
            )
        ),
        encoding="utf-8",
    )
    (RES / "values" / "colors.xml").write_text(
        COLORS_XML.format(field=_hex(BACKGROUND[key]), launch=_hex(CHARCOAL)),
        encoding="utf-8",
    )


def _hex(rgb: tuple[int, int, int]) -> str:
    return "#FF%02X%02X%02X" % rgb


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--variant", default="b", choices=sorted(VARIANTS))
    parser.add_argument("--preview-only", action="store_true")
    args = parser.parse_args()

    PREVIEW.mkdir(parents=True, exist_ok=True)
    for key in sorted(VARIANTS):
        render(key, PREVIEW_RATIO[key]).convert("RGB").save(
            PREVIEW / f"variant_{key}_1024.png"
        )
    contact_sheet(PREVIEW / "sheet_all.png")

    if not args.preview_only:
        install(args.variant)
        print("installed variant", args.variant, "->", RES)

    print("previews ->", PREVIEW)


if __name__ == "__main__":
    main()
