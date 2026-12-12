#!/usr/bin/env python3
"""Build the Mero Focus collage identity assets.

The app used a single flat artwork (assets/images/timer/timer_background.jpg) as
a timer backdrop. The identity now treats that artwork as a *collage*: a set of
independent pieces (torn paper, stripes, dots, brush marks, squiggles, speckles)
that can be assembled, separated and re-assembled by the Flutter motion layer.

This script is the single source of truth for those pieces. Every layer is
described once, as a list of draw operations, and emitted twice:

  * assets/images/collage/<layer>.svg   design source / preview sheet
  * lib/core/widgets/collage/collage_art.dart   the same ops as const Dart data

Because both come from the same IR the SVG preview and the app can never drift.

It also writes:
  * assets/images/collage/grain.png      tileable paper noise
  * assets/images/collage/collage_layers.json   order + exploded-view offsets
  * assets/preview-collage.html          side-by-side review sheet

Run:  python tool/collage/build_collage.py
"""

from __future__ import annotations

import json
import math
import random
from dataclasses import dataclass, field
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
SVG_DIR = ROOT / "assets" / "images" / "collage"
DART_OUT = ROOT / "lib" / "core" / "widgets" / "collage" / "collage_art.dart"
# The preview is a dev artefact, so it lives directly under assets/ and is not
# bundled: Flutter only ships the folders declared in pubspec.yaml. It must sit
# above the folders it reads, because a page cannot load a parent folder.
PREVIEW_PATH = ROOT / "assets" / "preview-collage.html"

W, H = 1440, 2160
TAU = math.tau

# Palette measured from the source artwork.
CHARCOAL_TOP = "#343330"
CHARCOAL_MID = "#312F2D"
CHARCOAL_BOTTOM = "#2A2927"
PAPER = "#F4EFE7"
SALMON = "#FF9E8D"
SALMON_DEEP = "#D9836F"
RED = "#C63A2E"
INK = "#0A0A0A"


# ---------------------------------------------------------------------------
# geometry helpers
# ---------------------------------------------------------------------------
def n(v: float) -> str:
    """Compact number formatting for path data."""
    s = f"{v:.1f}"
    return s[:-2] if s.endswith(".0") else s


def poly_d(points: list[tuple[float, float]], close: bool = True) -> str:
    d = "M " + " L ".join(f"{n(x)} {n(y)}" for x, y in points)
    return d + " Z" if close else d


def rect_d(x: float, y: float, w: float, h: float) -> str:
    return (
        f"M {n(x)} {n(y)} L {n(x + w)} {n(y)} "
        f"L {n(x + w)} {n(y + h)} L {n(x)} {n(y + h)} Z"
    )


def torn(
    p0: tuple[float, float],
    p1: tuple[float, float],
    seed: int,
    amp: tuple[float, float] = (30.0, 9.0),
    freq: tuple[float, float] = (1.3, 4.6),
    fine: float = 3.4,
    seg: float = 9.0,
) -> list[tuple[float, float]]:
    """A torn paper edge: two low-frequency waves plus a fine sawtooth."""
    rnd = random.Random(seed)
    (x0, y0), (x1, y1) = p0, p1
    dx, dy = x1 - x0, y1 - y0
    length = math.hypot(dx, dy) or 1.0
    nx, ny = -dy / length, dx / length
    phases = [rnd.uniform(0, TAU) for _ in range(3)]
    steps = max(2, int(length / seg))
    pts: list[tuple[float, float]] = []
    for i in range(steps + 1):
        t = i / steps
        wave = (
            amp[0] * math.sin(t * TAU * freq[0] + phases[0])
            + amp[1] * math.sin(t * TAU * freq[1] + phases[1])
            + (fine if i % 2 else -fine) * rnd.uniform(0.35, 1.0)
        )
        weight = math.sin(math.pi * min(1.0, max(0.0, t))) ** 0.4
        pts.append((x0 + dx * t + nx * wave * weight, y0 + dy * t + ny * wave * weight))
    pts[0] = (x0, y0)
    pts[-1] = (x1, y1)
    return pts


def stroke_polygon(
    spine: list[tuple[float, float]],
    width: float,
    seed: int,
    taper: float = 0.55,
    wobble: float = 0.18,
) -> list[tuple[float, float]]:
    """Turn a spine into a closed polygon with a pressure-like width profile."""
    rnd = random.Random(seed)
    count = len(spine)
    left: list[tuple[float, float]] = []
    right: list[tuple[float, float]] = []
    for i, (x, y) in enumerate(spine):
        if i == 0:
            tx, ty = spine[1][0] - x, spine[1][1] - y
        elif i == count - 1:
            tx, ty = x - spine[i - 1][0], y - spine[i - 1][1]
        else:
            tx, ty = spine[i + 1][0] - spine[i - 1][0], spine[i + 1][1] - spine[i - 1][1]
        length = math.hypot(tx, ty) or 1.0
        ux, uy = -ty / length, tx / length
        t = i / max(1, count - 1)
        profile = math.sin(math.pi * t) ** taper
        w = width * (0.35 + 0.65 * profile) * (1.0 + rnd.uniform(-wobble, wobble))
        w = max(0.8, w) / 2
        left.append((x + ux * w, y + uy * w))
        right.append((x - ux * w, y - uy * w))
    return left + right[::-1]


def brush_spine(
    start: tuple[float, float],
    end: tuple[float, float],
    seed: int,
    bow: float = 18.0,
    steps: int = 34,
) -> list[tuple[float, float]]:
    rnd = random.Random(seed)
    (x0, y0), (x1, y1) = start, end
    dx, dy = x1 - x0, y1 - y0
    length = math.hypot(dx, dy) or 1.0
    nx, ny = -dy / length, dx / length
    phase = rnd.uniform(0, TAU)
    out = []
    for i in range(steps + 1):
        t = i / steps
        offset = bow * math.sin(math.pi * t) * math.sin(t * TAU * 0.9 + phase)
        out.append((x0 + dx * t + nx * offset, y0 + dy * t + ny * offset))
    return out


# ---------------------------------------------------------------------------
# draw operations: the only representation of the artwork
# ---------------------------------------------------------------------------
@dataclass
class Op:
    color: str
    d: str = ""
    circle: tuple[float, float, float] | None = None
    opacity: float = 1.0
    stroke: float = 0.0
    clip: str = ""
    round: bool = False


@dataclass
class Layer:
    slug: str
    label: str
    explode: tuple[float, float]
    rotate: float
    # Where this piece belongs: the point of the artwork (`anchor`, in artwork
    # pixels) that must land on the point of the *screen* given by `at`, as a
    # fraction of the viewport. This is what keeps the collage composed on any
    # aspect ratio instead of cropping the 2:3 artwork to a phone.
    anchor: tuple[float, float] = (720.0, 1080.0)
    at: tuple[float, float] = (0.5, 0.5)
    fit: str = "cover"  # cover | width | height
    ops: list[Op] = field(default_factory=list)


def backdrop_ops() -> list[Op]:
    """The charcoal field is a token in Flutter, not artwork: no ops."""
    return []


def torn_paper_ops() -> list[Op]:
    # Silhouette measured from the source: the sheet rises at the left edge,
    # bends twice, and its torn edge flattens out near the bottom-right.
    spine = [
        (0, 1656),
        (72, 1728),
        (140, 1782),
        (205, 1838),
        (300, 1892),
        (400, 1956),
        (404, 2036),
        (452, 2062),
        (486, 2098),
        (446, H),
    ]
    edge: list[tuple[float, float]] = []
    for i, (a, b) in enumerate(zip(spine, spine[1:])):
        seg = torn(a, b, seed=7 + i, amp=(26, 9), freq=(1.2, 4.2), fine=4.0)
        edge.extend(seg if i == 0 else seg[1:])
    outline = poly_d([(0, 1656)] + edge + [(0, H)])
    tear = poly_d(edge, close=False)
    return [
        Op(color=SALMON, d=outline),
        # fibre shadow inside the tear: what makes it read as paper, not vector
        Op(color=SALMON_DEEP, d=tear, stroke=22, opacity=0.55, clip=outline, round=True),
        Op(color=SALMON_DEEP, d=tear, stroke=9, clip=outline, round=True),
    ]


def stripes_tl_ops() -> list[Op]:
    x0, y0, w, h = 0, 0, 296, 286
    period, duty, angle = 46, 33, -42
    clip = rect_d(x0, y0, w, h)
    cx, cy = x0 + w / 2, y0 + h / 2
    rad = math.radians(angle)
    reach = abs(w * math.cos(rad)) + abs(h * math.sin(rad))
    span = int(reach / period) + 2
    ops = [Op(color=INK, d=clip)]
    for k in range(-span, span + 1):
        bx = cx + k * period - duty / 2
        ops.append(_rotated_bar(bx, cy, duty, angle, 4000.0, PAPER, clip))
    return ops


def _rotated_bar(
    x: float, pivot_y: float, width: float, angle: float, length: float, color: str, clip: str
) -> Op:
    """A vertical bar of [width] rotated about (x, pivot_y) as a path op."""
    rad = math.radians(angle)
    cos_a, sin_a = math.cos(rad), math.sin(rad)
    x1 = x
    x2 = x + width
    y1 = pivot_y - length / 2
    y2 = pivot_y + length / 2
    corners = [(x1, y1), (x2, y1), (x2, y2), (x1, y2)]
    pts = [
        (px * cos_a - (py - pivot_y) * sin_a, px * sin_a + (py - pivot_y) * cos_a + pivot_y)
        for px, py in corners
    ]
    return Op(color=color, d=poly_d(pts), clip=clip)


def stripes_tr_ops() -> list[Op]:
    clip_pts = [(1058, 0), (W, 0), (W, 202), (1252, 346), (1058, 346)]
    clip = poly_d(clip_pts)
    period, duty, angle = 48, 30, 41
    cx, cy = 1240, 150
    rad = math.radians(angle)
    reach = abs(430 * math.cos(rad)) + abs(346 * math.sin(rad))
    span = int(reach / period) + 2
    ops = [Op(color=INK, d=clip, opacity=0.82)]
    for k in range(-span, span + 1):
        bx = cx + k * period - duty / 2
        ops.append(_rotated_bar(bx, cy, duty, angle, 4000.0, SALMON, clip))
    return ops


def polka_right_ops() -> list[Op]:
    x0, y0, w, h = 1216, 252, W - 1216, 404
    clip = rect_d(x0, y0, w, h)
    rnd = random.Random(23)
    ops = [Op(color=INK, d=clip)]
    step = 33.0
    row = 0
    y = y0 + 12
    while y < y0 + h:
        offset = (step / 2) if row % 2 else 0
        x = x0 + 10 + offset
        while x < x0 + w:
            r = rnd.uniform(6.2, 8.6)
            ops.append(
                Op(
                    color=PAPER,
                    circle=(x + rnd.uniform(-2.2, 2.2), y + rnd.uniform(-2.2, 2.2), r),
                    clip=clip,
                )
            )
            x += step
        y += step
        row += 1
    return ops


def brush_left_ops() -> list[Op]:
    strokes = [
        stroke_polygon(brush_spine((58, 312), (34, 642), seed=3, bow=24), width=42, seed=31, taper=0.5),
        stroke_polygon(brush_spine((116, 386), (88, 610), seed=5, bow=16), width=21, seed=37, taper=0.6),
        stroke_polygon(brush_spine((22, 466), (12, 596), seed=9, bow=8), width=11, seed=41, taper=0.7),
    ]
    return [Op(color=PAPER, d=poly_d(s)) for s in strokes]


def brush_br_ops() -> list[Op]:
    strokes = [
        stroke_polygon(brush_spine((1232, 1996), (1436, 1962), seed=13, bow=16), width=40, seed=51, taper=0.45),
        stroke_polygon(brush_spine((1240, 2072), (1438, 2020), seed=17, bow=20), width=44, seed=53, taper=0.5),
        stroke_polygon(brush_spine((1250, 2140), (1434, 2086), seed=19, bow=14), width=38, seed=59, taper=0.5),
        stroke_polygon(brush_spine((1300, 2160), (1424, 2130), seed=23, bow=8), width=18, seed=61, taper=0.65),
    ]
    return [Op(color=PAPER, d=poly_d(s)) for s in strokes]


def squiggle_wave(
    x_base: float,
    y_from: float,
    y_to: float,
    amp: float,
    period: float,
    phase: float,
    seed: int,
) -> list[Op]:
    """One hand-drawn vertical squiggle, as a stroked path."""
    rnd = random.Random(seed)
    pts = []
    steps = 260
    for i in range(steps + 1):
        t = i / steps
        y = y_from + (y_to - y_from) * t
        x = (
            x_base
            + amp * math.sin(y / period * TAU + phase)
            + amp * 0.34 * math.sin(y / (period * 0.37) * TAU + phase * 1.7)
            + rnd.uniform(-1.4, 1.4)
        )
        pts.append((x, y))
    return [Op(color=RED, d=poly_d(pts, close=False), stroke=3.4, round=True)]


def squiggle_left_ops() -> list[Op]:
    return squiggle_wave(26, 96, H - 64, 17, 300, 0.4, 61)


def squiggle_right_ops() -> list[Op]:
    ops = squiggle_wave(1412, 44, H - 148, 14, 268, 2.1, 67)
    ops[0].stroke = 3.0
    return ops


def speckles_ops() -> list[Op]:
    rnd = random.Random(97)
    ops: list[Op] = []
    for _ in range(74):
        x = rnd.uniform(40, W - 40)
        y = rnd.uniform(120, H - 100)
        # keep the timer's centre calm: thin the middle band out
        if 0.18 * W < x < 0.82 * W and 0.22 * H < y < 0.78 * H and rnd.random() < 0.82:
            continue
        r = rnd.choice([1.3, 1.7, 2.2, 2.8, 3.4])
        ops.append(
            Op(
                color=PAPER,
                circle=(x, y, r),
                opacity=round(rnd.uniform(0.32, 0.78), 2),
            )
        )
    return ops


LAYERS = [
    Layer(
        "00_backdrop",
        "الورق الفحمي",
        (0.000, 0.000),
        0.0,
        anchor=(720, 1080),
        at=(0.5, 0.5),
        fit="cover",
    ),
    # Bottom-left: the torn sheet is glued to the bottom corner and its width
    # follows the screen width, so the tear keeps the artwork's proportion.
    Layer(
        "01_torn_paper",
        "الورق الممزق",
        (-0.030, 0.042),
        -2.6,
        anchor=(0, H),
        at=(0.0, 1.0),
        fit="width",
    ),
    # The three corner pieces always touch their corner.
    Layer(
        "02_stripes_tl",
        "خطوط أعلى اليسار",
        (-0.036, -0.030),
        2.1,
        anchor=(0, 0),
        at=(0.0, 0.0),
        fit="width",
    ),
    Layer(
        "03_stripes_tr",
        "خطوط أعلى اليمين",
        (0.040, -0.026),
        -2.0,
        anchor=(W, 0),
        at=(1.0, 0.0),
        fit="width",
    ),
    # Edge pieces ride their edge at a fixed share of the screen height.
    Layer(
        "04_polka_right",
        "نقاط الحافة اليمنى",
        (0.046, 0.014),
        1.6,
        anchor=(W, 454),
        at=(1.0, 0.185),
        fit="width",
    ),
    Layer(
        "05_brush_left",
        "ضربة فرشاة يسرى",
        (-0.026, -0.008),
        -3.1,
        anchor=(0, 476),
        at=(0.0, 0.105),
        fit="width",
    ),
    Layer(
        "06_brush_br",
        "ضربة فرشاة سفلية",
        (0.030, 0.034),
        2.4,
        anchor=(W, 2070),
        at=(1.0, 0.965),
        fit="width",
    ),
    # The two squiggles are separated on purpose: each one belongs to one edge
    # of the screen, so they cannot share a single transform.
    Layer(
        "07_squiggle_left",
        "الخربشة اليسرى",
        (-0.013, 0.006),
        -1.1,
        anchor=(0, 0),
        at=(0.0, 0.0),
        fit="height",
    ),
    Layer(
        "08_squiggle_right",
        "الخربشة اليمنى",
        (0.013, 0.006),
        1.1,
        anchor=(W, 0),
        at=(1.0, 0.0),
        fit="height",
    ),
    Layer(
        "09_speckles",
        "الغبار الأبيض",
        (0.000, -0.017),
        0.0,
        anchor=(720, 1080),
        at=(0.5, 0.5),
        fit="cover",
    ),
]

BUILDERS = {
    "00_backdrop": backdrop_ops,
    "01_torn_paper": torn_paper_ops,
    "02_stripes_tl": stripes_tl_ops,
    "03_stripes_tr": stripes_tr_ops,
    "04_polka_right": polka_right_ops,
    "05_brush_left": brush_left_ops,
    "06_brush_br": brush_br_ops,
    "07_squiggle_left": squiggle_left_ops,
    "08_squiggle_right": squiggle_right_ops,
    "09_speckles": speckles_ops,
}


# ---------------------------------------------------------------------------
# emitters
# ---------------------------------------------------------------------------
def svg_for(slug: str, ops: list[Op]) -> str:
    if slug == "00_backdrop":
        return (
            f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {W} {H}" '
            f'width="{W}" height="{H}">\n'
            f'<defs><linearGradient id="g" x1="0" y1="0" x2="0.85" y2="1">'
            f'<stop offset="0" stop-color="{CHARCOAL_TOP}"/>'
            f'<stop offset="0.55" stop-color="{CHARCOAL_MID}"/>'
            f'<stop offset="1" stop-color="{CHARCOAL_BOTTOM}"/>'
            f"</linearGradient></defs>\n"
            f'<rect width="{W}" height="{H}" fill="url(#g)"/>\n</svg>\n'
        )

    clip_ids: dict[str, str] = {}
    body: list[str] = []
    for op in ops:
        if op.d:
            inner = f'<path d="{op.d}"'
        else:
            cx, cy, r = op.circle
            inner = f'<circle cx="{n(cx)}" cy="{n(cy)}" r="{n(r)}"'
        if op.stroke:
            inner += f' fill="none" stroke="{op.color}" stroke-width="{n(op.stroke)}"'
            if op.round:
                inner += ' stroke-linecap="round" stroke-linejoin="round"'
        else:
            inner += f' fill="{op.color}"'
        if op.opacity < 1:
            inner += f' fill-opacity="{op.opacity}"' if not op.stroke else f' stroke-opacity="{op.opacity}"'
        inner += "/>"
        if op.clip:
            cid = clip_ids.get(op.clip)
            if cid is None:
                cid = f"c{len(clip_ids)}"
                clip_ids[op.clip] = cid
            inner = f'<g clip-path="url(#{cid})">{inner}</g>'
        body.append(inner)

    defs = "".join(
        f'<clipPath id="{cid}"><path d="{d}"/></clipPath>' for d, cid in clip_ids.items()
    )
    defs = f"<defs>{defs}</defs>" if defs else ""
    return (
        f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {W} {H}" '
        f'width="{W}" height="{H}" fill="none">\n{defs}\n' + "\n".join(body) + "\n</svg>\n"
    )


def dart_color(hex_value: str, opacity: float) -> str:
    r, g, b = (int(hex_value[i : i + 2], 16) for i in (1, 3, 5))
    alpha = max(0, min(255, round(opacity * 255)))
    return f"0x{alpha:02X}{r:02X}{g:02X}{b:02X}"


def dart_for(layers: list[Layer]) -> str:
    out: list[str] = [
        "// GENERATED FILE - do not edit by hand.",
        "// Source: tool/collage/build_collage.py  ->  python tool/collage/build_collage.py",
        "//",
        "// The collage identity as const data. Each layer is a list of draw",
        "// operations in a 1440x2160 artwork space; `CollageBackdrop` paints them",
        "// with cover-fit and gives every layer its own transform.",
        "",
        "import 'dart:ui' show Offset;",
        "",
        "/// Width of the artwork coordinate space.",
        "const double kCollageWidth = 1440;",
        "",
        "/// Height of the artwork coordinate space.",
        "const double kCollageHeight = 2160;",
        "",
        "/// One draw operation. `d` holds a path made only of M/L/Z commands;",
        "/// `circle` (cx, cy, r) is used instead for dots.",
        "class CollageOp {",
        "  const CollageOp({",
        "    required this.color,",
        "    this.d = '',",
        "    this.cx = 0,",
        "    this.cy = 0,",
        "    this.r = 0,",
        "    this.strokeWidth = 0,",
        "    this.clip = '',",
        "    this.round = false,",
        "  });",
        "",
        "  final int color;",
        "  final String d;",
        "  final double cx;",
        "  final double cy;",
        "  final double r;",
        "",
        "  /// 0 draws a fill, anything else a stroke of that width.",
        "  final double strokeWidth;",
        "",
        "  /// Optional path data clipped around the operation.",
        "  final String clip;",
        "",
        "  /// Rounded caps/joins for strokes.",
        "  final bool round;",
        "",
        "  bool get isCircle => d.isEmpty;",
        "}",
        "",
        "/// One piece of the collage, movable on its own.",
        "class CollageLayer {",
        "  const CollageLayer({",
        "    required this.id,",
        "    required this.explode,",
        "    required this.rotateDeg,",
        "    required this.anchor,",
        "    required this.at,",
        "    required this.fit,",
        "    required this.ops,",
        "  });",
        "",
        "  final String id;",
        "",
        "  /// Offset at full separation, as a fraction of the viewport width.",
        "  final Offset explode;",
        "",
        "  /// Rotation at full separation, in degrees.",
        "  final double rotateDeg;",
        "",
        "  /// The point of the artwork that sticks to [at].",
        "  final Offset anchor;",
        "",
        "  /// Where [anchor] lands, as a fraction of the viewport.",
        "  final Offset at;",
        "",
        "  /// How the artwork is scaled into the viewport.",
        "  final CollageFit fit;",
        "",
        "  final List<CollageOp> ops;",
        "}",
        "",
        "/// How a layer is scaled into the viewport.",
        "///",
        "/// [cover] scales the whole 2:3 artwork so no gap is left (used by the",
        "/// grain and the field), [width] pins a piece to the screen width and",
        "/// [height] to the screen height. Pieces meant for an edge use the latter",
        "/// two so a tall phone stretches the composition instead of cropping it.",
        "enum CollageFit { cover, width, height }",
        "",
        "",
        "/// Back to front. The first layer is the charcoal field, which is a theme",
        "/// token rather than artwork, so it carries no operations.",
        "const List<CollageLayer> kCollageLayers = <CollageLayer>[",
    ]
    for layer in layers:
        out.append("  CollageLayer(")
        out.append(f"    id: '{layer.slug}',")
        out.append(
            f"    explode: Offset({layer.explode[0]:.3f}, {layer.explode[1]:.3f}),"
        )
        out.append(f"    rotateDeg: {layer.rotate:.1f},")
        out.append(
            f"    anchor: Offset({layer.anchor[0]:.0f}, {layer.anchor[1]:.0f}),"
        )
        out.append(f"    at: Offset({layer.at[0]:.3f}, {layer.at[1]:.3f}),")
        out.append(f"    fit: CollageFit.{layer.fit},")
        if not layer.ops:
            out.append("    ops: <CollageOp>[],")
        else:
            out.append("    ops: <CollageOp>[")
            for op in layer.ops:
                parts = [f"color: {dart_color(op.color, op.opacity)}"]
                if op.d:
                    parts.append(f"d: '{op.d}'")
                else:
                    cx, cy, r = op.circle
                    parts.append(f"cx: {n(cx)}, cy: {n(cy)}, r: {n(r)}")
                if op.stroke:
                    parts.append(f"strokeWidth: {n(op.stroke)}")
                if op.clip:
                    parts.append(f"clip: '{op.clip}'")
                if op.round:
                    parts.append("round: true")
                out.append("      CollageOp(" + ", ".join(parts) + "),")
            out.append("    ],")
        out.append("  ),")
    out.append("];")
    out.append("")
    return "\n".join(out)


# ---------------------------------------------------------------------------
# preview sheet
# ---------------------------------------------------------------------------
PREVIEW_TEMPLATE = r"""<!doctype html>
<html lang="ar" dir="rtl">
<head>
<meta charset="utf-8">
<title>هوية ميرو فوكس — تفكيك الكولاج</title>
<style>
  :root{
    --charcoal:#2B2A28; --paper:#F4EFE7; --salmon:#FF9E8D; --red:#C63A2E;
    --muted:#8C877F; --line:#3A3835;
  }
  *{box-sizing:border-box}
  body{
    margin:0; padding:32px 24px 64px; background:#141312; color:var(--paper);
    font-family:"IBM Plex Sans Arabic","Segoe UI",system-ui,sans-serif;
  }
  h1{font-size:20px; font-weight:600; margin:0 0 4px}
  .sub{color:var(--muted); font-size:13px; margin:0 0 28px; line-height:1.7}
  .row{display:flex; gap:36px; flex-wrap:wrap; justify-content:center; align-items:flex-start}
  .stage-col{display:flex; flex-direction:column; gap:10px; align-items:center}
  .cap{font-size:12px; color:var(--muted); letter-spacing:.04em}
  .phone{
    position:relative; width:300px; aspect-ratio:2/3; background:#111;
    border-radius:26px; overflow:hidden; border:1px solid var(--line);
    box-shadow:0 24px 60px rgba(0,0,0,.55);
  }
  .phone.tall{aspect-ratio:9/19.5}
  .phone img.bg{position:absolute; inset:0; width:100%; height:100%; display:block; object-fit:cover}
  .layer{position:absolute; display:block; transform-origin:center center;
    will-change:transform; transition:transform .5s cubic-bezier(.22,.9,.24,1), opacity .3s}
  .grain{position:absolute; inset:0; background-image:url(images/collage/grain.png);
    background-size:160px 160px; opacity:.5; mix-blend-mode:overlay; pointer-events:none}
  .scrim{position:absolute; inset:0; pointer-events:none;
    background:radial-gradient(120% 80% at 50% 45%, transparent 42%, rgba(10,10,10,.55) 100%),
               linear-gradient(to bottom, rgba(10,10,10,.42), transparent 22%, transparent 72%, rgba(10,10,10,.55));}
  .mock{position:absolute; inset:0; display:flex; flex-direction:column; align-items:center;
    justify-content:center; gap:10px; pointer-events:none; text-align:center; padding:0 24px}
  .pill{font-size:10px; letter-spacing:.16em; text-transform:uppercase; color:#1a1917;
    background:var(--salmon); padding:5px 12px; border-radius:2px}
  .time{font-size:66px; font-weight:700; letter-spacing:.01em; color:var(--paper);
    font-variant-numeric:tabular-nums; line-height:1; text-shadow:0 2px 0 rgba(0,0,0,.35)}
  .task{font-size:12px; color:rgba(244,239,231,.72); border-bottom:1px dashed rgba(244,239,231,.28); padding-bottom:3px}
  .cta{margin-top:6px; font-size:13px; font-weight:600; color:#1a1917; background:var(--salmon);
    padding:9px 26px; border-radius:3px; box-shadow:3px 3px 0 rgba(0,0,0,.5)}
  .controls{max-width:760px; margin:34px auto 0; border-top:1px solid var(--line); padding-top:22px}
  .ctrl{display:flex; align-items:center; gap:14px; margin-bottom:14px}
  .ctrl label{font-size:13px; color:var(--muted); min-width:120px}
  input[type=range]{flex:1; accent-color:var(--salmon)}
  .layers{display:grid; grid-template-columns:1fr 1fr; gap:6px 24px; margin-top:8px}
  .layers label{display:flex; gap:9px; align-items:center; font-size:12px; color:#cfc9bf;
    padding:5px 0; border-bottom:1px solid #26241f; cursor:pointer}
  .layers span.sw{width:9px; height:9px; border-radius:50%}
  button{font:inherit; font-size:12px; color:var(--paper); background:#26241f; border:1px solid var(--line);
    padding:7px 14px; border-radius:3px; cursor:pointer}
  button:hover{border-color:var(--muted)}
  .hint{font-size:11px; color:#6f6a63; margin-top:18px; line-height:1.9}
</style>
</head>
<body>
  <h1>تفكيك الكولاج — 10 طبقات</h1>
  <p class="sub">على اليمين الأصل كما هو، وعلى اليسار الطبقات مفصولة. اسحب «التفكيك» لترى الحركة، وأطفئ أي طبقة لترى دورها. اللوحة الوسطى بنسبة الصورة 2:3، واليمنى بنسبة هاتف طويل لتُظهر أن كل قطعة تبقى في حافتها بدل أن تُقصّ.</p>

  <div class="row">
    <div class="stage-col">
      <div class="phone tall"><img class="bg" src="images/timer/timer_background.jpg" alt=""></div>
      <div class="cap">الأصل على هاتف طويل · يُقصّ الجانبان</div>
    </div>
    <div class="stage-col">
      <div class="phone" id="stage">
        <div id="layers"></div>
        <div class="grain"></div>
        <div class="scrim"></div>
        <div class="mock" id="mock">
          <div class="pill">تركيز</div>
          <div class="time">24:36</div>
          <div class="task">مراجعة الفصل الثالث</div>
          <div class="cta">ابدأ</div>
        </div>
      </div>
      <div class="cap">الطبقات · نسبة 2:3</div>
    </div>
    <div class="stage-col">
      <div class="phone tall" id="stageTall">
        <div id="layersTall"></div>
        <div class="grain"></div>
        <div class="scrim"></div>
        <div class="mock">
          <div class="pill">تركيز</div>
          <div class="time">24:36</div>
          <div class="task">مراجعة الفصل الثالث</div>
          <div class="cta">ابدأ</div>
        </div>
      </div>
      <div class="cap">الطبقات على هاتف طويل · كل قطعة في حافتها</div>
    </div>
  </div>

  <div class="controls">
    <div class="ctrl">
      <label for="explode">التفكيك</label>
      <input id="explode" type="range" min="0" max="100" value="0">
      <output id="explodeOut" style="font-size:12px;color:#8C877F;width:40px">0%</output>
    </div>
    <div class="ctrl">
      <label>طبقة الحبيبات</label>
      <input id="grain" type="range" min="0" max="100" value="50">
      <output id="grainOut" style="font-size:12px;color:#8C877F;width:40px">50%</output>
    </div>
    <div class="ctrl">
      <label>الواجهة</label>
      <button id="toggleMock">إظهار/إخفاء المؤقت</button>
    </div>
    <div class="layers" id="layerList"></div>
    <p class="hint">الاتجاه المقترح: «كولاج هادئ» — الكولاج في الحواف فقط، والوسط يبقى نظيفًا للرقم. 80% فحم / 15% ورق وحبر / 5% سالمون.</p>
  </div>

<script>
const MANIFEST = __MANIFEST__;
const BASE = "images/collage/";
const W = 1440, H = 2160;
const list = document.getElementById("layerList");
const explode = document.getElementById("explode");

// Two stages: the artwork's own 2:3 and a real phone. Both are composed with
// the same anchoring the Flutter widget uses, so the sheet shows the truth.
const stages = [
  { host: document.getElementById("layers"), box: document.getElementById("stage") },
  { host: document.getElementById("layersTall"), box: document.getElementById("stageTall") },
];

const colors = {
  "00_backdrop": "#2B2A28", "01_torn_paper": "#FF9E8D", "02_stripes_tl": "#F4EFE7",
  "03_stripes_tr": "#FF9E8D", "04_polka_right": "#0A0A0A", "05_brush_left": "#F4EFE7",
  "06_brush_br": "#F4EFE7", "07_squiggle_left": "#C63A2E", "08_squiggle_right": "#C63A2E",
  "09_speckles": "#F4EFE7"
};

stages.forEach(st => {
  MANIFEST.layers.forEach(l => {
    const img = document.createElement("img");
    img.className = "layer";
    img.src = BASE + l.file;
    img.alt = "";
    img.dataset.id = l.id;
    img.layer = l;
    st.host.appendChild(img);
  });
});

MANIFEST.layers.forEach(l => {
  const wrap = document.createElement("label");
  wrap.innerHTML = '<input type="checkbox" checked> <span class="sw" style="background:'
    + (colors[l.id] || "#888") + '"></span>' + l.label;
  wrap.querySelector("input").addEventListener("change", e => {
    stages.forEach(st => {
      const img = st.host.querySelector('[data-id="' + l.id + '"]');
      img.style.opacity = e.target.checked ? "1" : "0";
    });
  });
  list.appendChild(wrap);
});

// Places every piece for the current box size: scale by fit, then move the
// artwork so `anchor` lands exactly on `at`.
function place() {
  const factor = explode.value / 100;
  stages.forEach(st => {
    const w = st.box.clientWidth, h = st.box.clientHeight;
    st.host.querySelectorAll("img.layer").forEach(img => {
      const l = img.layer;
      const s = l.fit === "width" ? w / W
        : l.fit === "height" ? h / H
        : Math.max(w / W, h / H);
      img.style.width = (W * s) + "px";
      img.style.height = (H * s) + "px";
      img.style.left = (w * l.at[0] - l.anchor[0] * s) + "px";
      img.style.top = (h * l.at[1] - l.anchor[1] * s) + "px";
      const dx = l.explode.dx * w * factor * 1.7;
      const dy = l.explode.dy * w * factor * 1.7;
      img.style.transform = "translate(" + dx + "px," + dy + "px) rotate("
        + (l.explode.rotDeg * factor) + "deg)";
    });
  });
  document.getElementById("explodeOut").value = explode.value + "%";
}
explode.addEventListener("input", place);
window.addEventListener("resize", place);
document.getElementById("grain").addEventListener("input", e => {
  document.querySelectorAll(".grain").forEach(g => {
    g.style.opacity = (e.target.value / 100);
  });
  document.getElementById("grainOut").value = e.target.value + "%";
});
document.getElementById("toggleMock").addEventListener("click", () => {
  document.querySelectorAll(".mock").forEach(m => {
    m.style.display = m.style.display === "none" ? "flex" : "none";
  });
});
place();
</script>
</body>
</html>
"""


def build() -> None:
    SVG_DIR.mkdir(parents=True, exist_ok=True)
    for layer in LAYERS:
        layer.ops = BUILDERS[layer.slug]()

    manifest = []
    for index, layer in enumerate(LAYERS):
        (SVG_DIR / f"{layer.slug}.svg").write_text(
            svg_for(layer.slug, layer.ops), encoding="utf-8"
        )
        manifest.append(
            {
                "id": layer.slug,
                "label": layer.label,
                "file": f"{layer.slug}.svg",
                "z": index,
                "explode": {
                    "dx": round(layer.explode[0], 4),
                    "dy": round(layer.explode[1], 4),
                    "rotDeg": layer.rotate,
                },
                "anchor": [layer.anchor[0], layer.anchor[1]],
                "at": [round(layer.at[0], 4), round(layer.at[1], 4)],
                "fit": layer.fit,
            }
        )

    (SVG_DIR / "collage_layers.json").write_text(
        json.dumps(
            {
                "canvas": {"width": W, "height": H, "aspect": round(H / W, 6)},
                "layers": manifest,
            },
            ensure_ascii=False,
            indent=2,
        )
        + "\n",
        encoding="utf-8",
    )

    DART_OUT.parent.mkdir(parents=True, exist_ok=True)
    DART_OUT.write_text(dart_for(LAYERS), encoding="utf-8")

    # Tileable paper grain, 160x160, very low alpha.
    rnd = random.Random(5)
    grain = Image.new("RGBA", (160, 160))
    grain.putdata(
        [(255, 255, 255, rnd.choice([0, 0, 0, 4, 6, 8, 10, 12])) for _ in range(160 * 160)]
    )
    grain.save(SVG_DIR / "grain.png", optimize=True)

    PREVIEW_PATH.write_text(
        PREVIEW_TEMPLATE.replace("__MANIFEST__", json.dumps({"layers": manifest}, ensure_ascii=False)),
        encoding="utf-8",
    )

    total_ops = sum(len(layer.ops) for layer in LAYERS)
    print(f"{len(LAYERS)} layers / {total_ops} ops")
    print(f"svg     -> {SVG_DIR}")
    print(f"dart    -> {DART_OUT}")
    print(f"preview -> {PREVIEW_PATH}")


if __name__ == "__main__":
    build()
