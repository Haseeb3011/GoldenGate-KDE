#!/usr/bin/env python3
"""Draw the continuous corners of the Plasma style: pop-ups and panels (with the dock).

macOS corners are not circle arcs: the curve starts earlier and bends more gently. A superellipse does the
same (see docs/design-decisions.md, D-25). "n" is its exponent: 2 is a circle, higher is squarer. Only the
corner paths are rewritten, found by element id; colours, rim opacity and transforms stay as they are.

Windows and menus are not drawn here: KWin and GTK only round with circle arcs (klassy/GoldenGate.klpw,
gtk/sass/_variables.scss), and Kvantum takes the menu corner from its frame size (the kvconfig files).

usage: make-corners.py [theme folder]     (default: this repository; running it again is safe)
"""
import gzip
import math
import re
import sys
from pathlib import Path

POPUP_N = 2.4   # as round as a 20 px circle, the radius of a macOS notification
DOCK_N = 2.3    # about 18 px on the dock: the macOS dock's proportion of radius to height

Y = 910.36216   # where the drawings of the corner elements start


def curve(x0, y0, ext, n, inset=0.0, steps=24):
    """Points from the top edge down to the left edge of a corner at (x0, y0); inset moves them inward."""
    def point(t):
        return (x0 + ext - ext * math.cos(t) ** (2 / n), y0 + ext - ext * math.sin(t) ** (2 / n))

    points = []
    for i in range(steps + 1):
        t = math.pi / 2 * (1 - i / steps)
        x, y = point(t)
        if inset:
            a, b = point(max(t - 1e-4, 0)), point(min(t + 1e-4, math.pi / 2))
            tx, ty = a[0] - b[0], a[1] - b[1]
            length = math.hypot(tx, ty) or 1
            nx, ny = ty / length, -tx / length
            if nx * (x0 + ext - x) + ny * (y0 + ext - y) < 0:       # point the normal inwards
                nx, ny = -nx, -ny
            x, y = x + nx * inset, y + ny * inset
        points.append((x, y))
    return points


def line(points):
    return "L " + " ".join(f"{x:.4f},{y:.4f}" for x, y in points)


def fill(x0, y0, size, n):
    """The filled corner piece: a size x size square with its top-left corner rounded."""
    return f"M {x0 + size:.4f},{y0:.4f} {line(curve(x0, y0, size, n))} V {y0 + size:.4f} H {x0 + size:.4f} Z"


def rim(x0, y0, size, n, width):
    """The light line along the curve, "width" drawing units thick."""
    outer = curve(x0, y0, size, n)
    inner = curve(x0, y0, size, n, inset=width)[::-1]
    return (f"M {x0 + size:.4f},{y0:.4f} {line(outer)} V {y0 + size:.4f} H {x0 + width:.4f} "
            f"{line(inner)} H {x0 + size:.4f} Z")


def popup_paths():
    """element id -> new "d" for each of its paths, in order (None keeps the path)."""
    cut = line(curve(-16.54202, 938.36215, 12, POPUP_N)[::-1])      # the shadow is cut out along the curve
    return {
        "topleft": [fill(13, Y, 12, POPUP_N), rim(13, Y, 12, POPUP_N, 0.5)],
        "mask-topleft": [fill(13.5, 910.8622, 11.5, POPUP_N), None],
        "shadow-topleft": [f"M -28.54202,926.36215 V 950.36215 H -16.54202 {cut} H -4.54202 V 938.36215 "
                           "H -5.54202 Z", None],
    }


def panel_paths():
    piece = [fill(13, 910.36218, 16, DOCK_N), rim(13, Y, 16, DOCK_N, 0.8)]
    ids = {}
    for side in ("", "south-"):
        for corner in ("topleft", "topright", "bottomright", "bottomleft"):
            ids[side + corner] = piece      # corners that only <use> another one are skipped below
        # the masks have an invisible path first, which sets the element size and stays
        for corner in ("topleft", "bottomright"):
            ids[f"{side}mask-{corner}"] = [None, fill(13.8, 911.1621, 15.2, DOCK_N)]
        for corner in ("topright", "bottomleft"):
            ids[f"{side}mask-{corner}"] = [None, fill(13.798, 911.16016, 15.202, DOCK_N)]
    return ids


def rewrite(path, elements):
    raw = path.read_bytes()
    packed = raw[:2] == b"\x1f\x8b"
    svg = (gzip.decompress(raw) if packed else raw).decode()
    done = 0
    for element, paths in elements.items():
        group = re.search(rf'<g\b[^>]*?\sid="{element}"[^>]*>.*?</g>', svg, re.S)
        if not group:
            continue
        new = iter(paths)

        def swap(match):
            d = next(new, None)
            return match[0] if d is None else f'd="{d}"'

        svg = svg[:group.start()] + re.sub(r'(?<![\w-])d="[^"]*"', swap, group[0]) + svg[group.end():]
        done += 1
    if not done:
        sys.exit(f"{path}: no corner elements found")
    data = svg.encode()
    path.write_bytes(gzip.compress(data, mtime=0) if packed else data)
    return done


def main():
    root = Path(sys.argv[1] if len(sys.argv) > 1 else Path(__file__).resolve().parent.parent)
    themes = sorted((root / "plasma" / "desktoptheme").glob("GoldenGate-*"))
    if not themes:
        sys.exit(f"no GoldenGate Plasma styles under {root}")
    for theme in themes:
        for folder in (theme, theme / "solid"):
            for name, elements in (("dialogs/background.svgz", popup_paths()),
                                   ("widgets/panel-background.svgz", panel_paths())):
                path = folder / name
                if path.exists():
                    print(f"{rewrite(path, elements):2d} corner elements  {path.relative_to(root)}")


if __name__ == "__main__":
    main()
