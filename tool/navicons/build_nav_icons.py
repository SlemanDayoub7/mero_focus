"""Draws the navigation marks of Mero Focus and emits them twice.

The marks are drawn in the same language as the rest of the identity: a
monoline stroke, hand-cut, never a perfect circle or a perfect rectangle. They
are authored as geometry in a 24 x 24 box, then written out as

* ``svg/``  the SVG sources - the design source, openable in any browser;
* ``lib/core/widgets/nav/paper_nav_icons.dart``  the same paths as const Dart
  data, painted by a ``CustomPainter`` (no ``flutter_svg`` dependency, exactly
  like the collage backdrop).

Every mark is a list of sub-paths in M/L/Z form, which is all the shared
parser in ``lib/core/widgets/collage/path_data.dart`` understands.

    python tool/navicons/build_nav_icons.py

Previews land in ``tool/navicons/preview/``.
"""

from __future__ import annotations

import math
import random
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
HERE = Path(__file__).resolve().parent
SVG_DIR = HERE / "svg"
PREVIEW = HERE / "preview"
DART_OUT = ROOT / "lib" / "core" / "widgets" / "nav" / "paper_nav_icons.dart"

BOX = 24.0
STROKE = 1.9
INK = "#0A0A0A"

TAU = math.tau


# --------------------------------------------------------------------------
# Hand-cut geometry
# --------------------------------------------------------------------------
def _harmonics(seed: int, count: int = 3) -> list[tuple[float, float, float]]:
    rnd = random.Random(seed)
    return [
        (i + 1.0, rnd.uniform(0, TAU), rnd.uniform(0.5, 1.0)) for i in range(count)
    ]


def _wobble(t: float, hs: list[tuple[float, float, float]], amp: float) -> float:
    total = sum(w * math.sin(f * t + p) for f, p, w in hs)
    norm = sum(w for _, _, w in hs)
    return amp * total / norm


def hand_line(
    p: tuple[float, float],
    q: tuple[float, float],
    seed: int,
    amp: float = 0.16,
    steps: int | None = None,
) -> list[tuple[float, float]]:
    """A straight line drawn by hand: it drifts, but both ends stay exact so
    neighbouring strokes still meet."""

    x0, y0 = p
    x1, y1 = q
    dx, dy = x1 - x0, y1 - y0
    length = math.hypot(dx, dy)
    if length < 1e-6:
        return [p, q]
    nx, ny = -dy / length, dx / length
    hs = _harmonics(seed)
    if steps is None:
        steps = max(3, round(length / 2.0))
    out = []
    for i in range(steps + 1):
        t = i / steps
        drift = _wobble(t * 4.0, hs, amp) * math.sin(math.pi * t)
        out.append((x0 + dx * t + nx * drift, y0 + dy * t + ny * drift))
    return out


def hand_polyline(
    points: list[tuple[float, float]], seed: int, amp: float = 0.14
) -> list[tuple[float, float]]:
    """Several hand-drawn segments joined without breaking at the corners."""

    out: list[tuple[float, float]] = []
    for i in range(len(points) - 1):
        segment = hand_line(points[i], points[i + 1], seed + i * 5, amp=amp)
        out.extend(segment if i == 0 else segment[1:])
    return out


def hand_arc(
    cx: float,
    cy: float,
    r: float,
    a0: float,
    a1: float,
    seed: int,
    amp: float = 0.2,
    steps: int | None = None,
) -> list[tuple[float, float]]:
    """An arc whose radius breathes, like a ring drawn with a loaded pen."""

    sweep = a1 - a0
    if steps is None:
        steps = max(12, round(abs(sweep) * r / 1.1))
    hs = _harmonics(seed)
    out = []
    for i in range(steps + 1):
        t = i / steps
        a = a0 + sweep * t
        rr = r + _wobble(a * 3.0, hs, amp)
        out.append((cx + rr * math.cos(a), cy + rr * math.sin(a)))
    return out


def torn_rect(
    rect: tuple[float, float, float, float],
    seed: int,
    notch: float = 0.4,
    step: float = 2.2,
) -> list[tuple[float, float]]:
    """A rectangle cut with a blade: chamfered corners and the occasional
    deeper slip. Returns a closed ring of points."""

    x0, y0, x1, y1 = rect
    rnd = random.Random(seed)
    c = min(1.1, (x1 - x0) / 4, (y1 - y0) / 4)
    pts: list[tuple[float, float]] = []

    def edge(
        fx: float, fy: float, tx: float, ty: float, nx: float, ny: float
    ) -> None:
        length = math.hypot(tx - fx, ty - fy)
        steps = max(3, round(length / step))
        for i in range(1, steps + 1):
            t = i / steps
            bite = (
                notch * (1 + rnd.random())
                if rnd.random() < 0.16
                else notch * rnd.random() * 0.5
            )
            pts.append((fx + (tx - fx) * t + nx * bite, fy + (ty - fy) * t + ny * bite))

    pts.append((x0 + c, y0))
    edge(x0 + c, y0, x1 - c, y0, 0, 1)
    pts.append((x1, y0 + c))
    edge(x1, y0 + c, x1, y1 - c, -1, 0)
    pts.append((x1 - c, y1))
    edge(x1 - c, y1, x0 + c, y1, 0, -1)
    pts.append((x0, y1 - c))
    edge(x0, y1 - c, x0, y0 + c, 1, 0)
    return pts


# --------------------------------------------------------------------------
# The marks
# --------------------------------------------------------------------------
def icon_timer() -> list[tuple[list[tuple[float, float]], bool]]:
    """A stopwatch: the ring is cut where the button is pushed into it."""

    cx, cy, r = 12.0, 13.4, 7.5
    return [
        (hand_arc(cx, cy, r, math.radians(-74), math.radians(254), 3), False),
        (hand_line((12, cy - r), (12, 3.2), 7, amp=0.1), False),
        (hand_line((9.8, 3.2), (14.2, 3.2), 9, amp=0.1), False),
        (hand_line((cx, cy), (12, cy - 4.5), 13, amp=0.1), False),
        (hand_line((cx, cy), (15.9, 15.1), 17, amp=0.1), False),
    ]


def icon_tasks() -> list[tuple[list[tuple[float, float]], bool]]:
    """A ticked box whose tick cuts past the edge, with two written lines."""

    return [
        (torn_rect((3.4, 7.2, 12.4, 19.2), 21, notch=0.4), True),
        (hand_polyline([(5.8, 12.4), (8.6, 15.2), (15.4, 4.8)], 23), False),
        (hand_line((16.6, 11.2), (20.8, 11.0), 27, amp=0.12), False),
        (hand_line((16.6, 16.4), (20.0, 16.2), 29, amp=0.12), False),
    ]


def icon_reports() -> list[tuple[list[tuple[float, float]], bool]]:
    """Three hand-cut bars standing on a hand-drawn rule."""

    return [
        (hand_line((3.4, 19.4), (20.6, 19.2), 31, amp=0.14), False),
        (hand_line((6.6, 19.2), (6.6, 13.0), 33, amp=0.12), False),
        (hand_line((12.0, 19.2), (12.0, 5.0), 35, amp=0.12), False),
        (hand_line((17.4, 19.2), (17.4, 10.0), 37, amp=0.12), False),
    ]


def icon_settings() -> list[tuple[list[tuple[float, float]], bool]]:
    """Three rails with paper-cut knobs: the collage's version of sliders."""

    knobs = (
        (8.4, 5.6, 43),
        (15.4, 12.0, 45),
        (11.0, 18.4, 47),
    )
    out = [
        (hand_line((3.6, 5.6), (20.4, 5.6), 41, amp=0.14), False),
        (hand_line((3.6, 12.0), (20.4, 12.0), 49, amp=0.14), False),
        (hand_line((3.6, 18.4), (20.4, 18.4), 51, amp=0.14), False),
    ]
    # The rails are painted first so a knob covers the line it rides on.
    for cx, cy, seed in knobs:
        half = 2.2
        out.append(
            (torn_rect((cx - half, cy - half, cx + half, cy + half), seed, notch=0.28), True)
        )
    return out


def icon_reminders() -> list[tuple[list[tuple[float, float]], bool]]:
    """A hand-cut bell: domed shoulder, flared lip and a small clapper."""

    return [
        (hand_arc(12.0, 10.8, 5.5, math.radians(180), math.radians(360), 61), False),
        (hand_line((6.5, 10.8), (6.0, 15.8), 63, amp=0.12), False),
        (hand_line((17.5, 10.8), (18.0, 15.8), 65, amp=0.12), False),
        (hand_polyline([(3.8, 17.6), (6.0, 15.8)], 67), False),
        (hand_polyline([(18.0, 15.8), (20.2, 17.6)], 69), False),
        (hand_line((3.8, 17.6), (20.2, 17.6), 71, amp=0.12), False),
        (hand_arc(12.0, 19.4, 1.4, 0, math.tau, 73), False),
        (hand_line((12.0, 5.3), (12.0, 3.8), 75, amp=0.1), False),
    ]


ICONS: dict[str, list[tuple[list[tuple[float, float]], bool]]] = {
    "timer": icon_timer(),
    "tasks": icon_tasks(),
    "reminders": icon_reminders(),
    "reports": icon_reports(),
    "settings": icon_settings(),
}


# --------------------------------------------------------------------------
# Emitters
# --------------------------------------------------------------------------
def _num(value: float) -> str:
    text = f"{value:.2f}".rstrip("0").rstrip(".")
    return "0" if text in ("-0", "") else text


def path_d(points: list[tuple[float, float]], closed: bool) -> str:
    parts = [f"M{_num(points[0][0])} {_num(points[0][1])}"]
    parts += [f"L{_num(x)} {_num(y)}" for x, y in points[1:]]
    if closed:
        parts.append("Z")
    return "".join(parts)


def write_svg(name: str, subpaths: list[tuple[list[tuple[float, float]], bool]]) -> str:
    body = "\n".join(
        f'  <path d="{path_d(points, closed)}" />' for points, closed in subpaths
    )
    return (
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" '
        f'width="24" height="24" fill="none" stroke="{INK}" '
        f'stroke-width="{STROKE}" stroke-linecap="round" stroke-linejoin="round">\n'
        f"  <title>{name}</title>\n"
        f"{body}\n</svg>\n"
    )


def dart_for(icons: dict[str, list[tuple[list[tuple[float, float]], bool]]]) -> str:
    lines = [
        "// GENERATED FILE - do not edit by hand.",
        "// Source: tool/navicons/build_nav_icons.py  ->  python tool/navicons/build_nav_icons.py",
        "//",
        "// The navigation marks as const data. Each mark is a list of",
        "// sub-paths in M/L/Z form inside a 24 x 24 box, painted by",
        "// `PaperNavIcon` through `parsePathData` - no SVG package, and the",
        "// geometry stays in one editable place.",
        "",
        "/// Hand-cut navigation marks.",
        "///",
        "/// Drawn in the collage's language: monoline, never a perfect circle or",
        "/// a perfect rectangle. The paths are data, so a mark can be recoloured,",
        "/// scaled and animated by a `CustomPainter` at any size.",
        "enum PaperNavMark {",
        *[
            f"  {name}{',' if index < len(icons) - 1 else ';'}"
            for index, name in enumerate(icons)
        ],
        "",
        "  /// Side of the square every path is drawn in.",
        "  static const double viewBox = 24;",
        "",
        "  /// Stroke weight of every mark, in [viewBox] units.",
        "  static const double strokeWidth = 1.9;",
        "",
        "  /// Sub-paths of the mark, in paint order.",
        "  static const Map<PaperNavMark, List<String>> pathData =",
        "      <PaperNavMark, List<String>>{",
    ]
    for name, subpaths in icons.items():
        lines.append(f"    PaperNavMark.{name}: <String>[")
        for points, closed in subpaths:
            lines.append(f"      '{path_d(points, closed)}',")
        lines.append("    ],")
    lines += [
        "  };",
        "",
        "  /// Sub-paths of this mark, ready for `parsePathData`.",
        "  List<String> get paths => pathData[this]!;",
        "}",
        "",
    ]
    return "\n".join(lines)


def write_previews(icons: dict[str, list[tuple[list[tuple[float, float]], bool]]]) -> None:
    try:
        import resvg_py  # type: ignore
    except ImportError:
        print("preview  (resvg_py missing, SVGs written only)")
        return

    PREVIEW.mkdir(parents=True, exist_ok=True)
    for name, subpaths in icons.items():
        svg = PREVIEW / f"{name}.svg"
        svg.write_text(write_svg(name, subpaths), encoding="utf-8")
        raw = resvg_py.svg_to_bytes(svg_path=str(svg), width=192, height=192)
        (PREVIEW / f"{name}.png").write_bytes(bytes(raw))
        svg.unlink()
    print(f"preview  -> {PREVIEW}")


def main() -> None:
    SVG_DIR.mkdir(parents=True, exist_ok=True)
    for name, subpaths in ICONS.items():
        (SVG_DIR / f"{name}.svg").write_text(write_svg(name, subpaths), encoding="utf-8")
    print(f"svg      -> {SVG_DIR}")

    DART_OUT.parent.mkdir(parents=True, exist_ok=True)
    DART_OUT.write_text(dart_for(ICONS), encoding="utf-8")
    print(f"dart     -> {DART_OUT}")

    write_previews(ICONS)


if __name__ == "__main__":
    main()
