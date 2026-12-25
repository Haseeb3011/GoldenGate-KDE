#!/usr/bin/env python3
"""Draw the surfaces of the Plasma style: pop-ups, tooltips and panels (with the dock).

macOS corners are not circle arcs: the curve starts earlier and bends more gently. A superellipse does the
same (see docs/design-decisions.md, D-25). "n" is its exponent: 2 is a circle, higher is squarer. Only the
corner paths are rewritten, found by element id; colours, rim opacity and transforms stay as they are.

Pop-ups and tooltips also get their fill here (D-41), tooltips a small plain round corner and less space
around the text, and the line under a pop-up's title is hidden.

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

# between macOS (about half the background shows through) and text that stays readable without a blur
POPUP_FILL = {"Dark": ("#1c1c1c", 0.75), "Light": ("#ffffff", 0.65)}
TOOLTIP_RADIUS = 5      # drawing units; the corner pieces are scaled by 2, so 10 px
TOOLTIP_MARGIN = 8      # px between a tooltip's edge and its content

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


def tooltip_paths():
    """A circle arc of TOOLTIP_RADIUS in each corner piece, which keeps its size of 12 drawing units."""
    r = TOOLTIP_RADIUS

    def arc(x, y, radius):
        """From the right end of the top edge, round the corner at (x, y), down to the left edge."""
        return f"H {x + radius:g} A {radius:g},{radius:g} 0 0 0 {x:g},{y + radius:.5f}"

    left, top = -16.54202, 938.36215                            # where the shadow's cut-out starts
    return {
        "topleft": [f"M 25,{Y} {arc(13, Y, r)} V {Y + 12:.5f} H 25 Z",
                    f"M 25,{Y} {arc(13, Y, r)} V {Y + 12:.5f} H 13.5 V {Y + r:.5f} "
                    f"A {r - 0.5:g},{r - 0.5:g} 0 0 1 {13 + r:g},{Y + 0.5:.5f} H 25 Z"],
        "mask-topleft": [f"M 25,{Y + 0.5:.5f} {arc(13.5, Y + 0.5, r)} V {Y + 12:.5f} H 25 Z", None],
        "shadow-topleft": [
            f"M {left - 12:.5f},{top - 12} V {top + 12} H {left} V {top + r} A {r},{r} 0 0 1 {left + r:.5f},{top} "
            f"H {left + 12:.5f} V {top - 12} Z",
            f"M {left + 12:.5f},{top - 0.5} H {left + r:.5f} A {r + 0.5},{r + 0.5} 0 0 0 {left - 0.5:.5f},{top + r} "
            f"V {top + 12} H {left} V {top + r} A {r},{r} 0 0 1 {left + r:.5f},{top} H {left + 12:.5f} Z"],
    }


def edit(path, change):
    """Apply "change" to the text of a drawing, compressed or not, and write it only if it differs."""
    raw = path.read_bytes()
    packed = raw[:2] == b"\x1f\x8b"
    svg = (gzip.decompress(raw) if packed else raw).decode()
    new = change(svg)
    if new != svg:
        data = new.encode()
        path.write_bytes(gzip.compress(data, mtime=0) if packed else data)


def set_fill(path, colour, opacity):
    """Set the opacity of the surface of a pop-up or tooltip, not of its edge lines or shadow."""
    def change(svg):
        svg, done = re.subn(rf"(?<![-\w])opacity:[\d.]+(?=;fill:{colour};fill-opacity:1)", f"opacity:{opacity:g}", svg)
        if not done:
            sys.exit(f"{path}: no surface of colour {colour}")
        return svg

    edit(path, change)


def margins(path):
    """The long side of each margin hint of a tooltip is the margin."""
    def resize(match):
        return re.sub(rf'(?<![\w-])(width|height)="(?:12|{TOOLTIP_MARGIN})"', rf'\1="{TOOLTIP_MARGIN}"', match[0])

    edit(path, lambda svg: re.sub(r'<rect\b[^<>]*?\sid="hint-(?:top|bottom|left|right)-margin"[^<>]*>', resize, svg))


def hide_title_line(path):
    """macOS draws no line under the title of a pop-up."""
    edit(path, lambda svg: re.sub(r"(fill:#(?:ffffff|000000);opacity:)[\d.]+", r"\g<1>0", svg))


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
                                   ("widgets/panel-background.svgz", panel_paths()),
                                   ("widgets/tooltip.svgz", tooltip_paths())):
                path = folder / name
                if path.exists():
                    print(f"{rewrite(path, elements):2d} corner elements  {path.relative_to(root)}")
            if (folder / "widgets/tooltip.svgz").exists():
                margins(folder / "widgets/tooltip.svgz")
        colour, opacity = POPUP_FILL[theme.name.rsplit("-", 1)[1]]
        for name in ("dialogs/background.svgz", "widgets/tooltip.svgz"):    # "solid" stays opaque
            set_fill(theme / name, colour, opacity)
        hide_title_line(theme / "widgets/plasmoidheading.svgz")


if __name__ == "__main__":
    main()
