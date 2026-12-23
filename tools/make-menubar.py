#!/usr/bin/env python3
"""Draw the top panel of the Plasma style (the menu bar) with the dock's shape and light rim (D-29).

A theme can only tell panels apart by screen edge, so a menu bar and a dock at the top share one drawing. It is a
copy of the unprefixed panel (same shape and rim as the dock) with a stronger tint, which keeps menu text
readable. The north-* elements are replaced; nothing else changes. The south- (dock) pieces are not used: they
are taller, and Plasma would then make the menu bar about 39 px high instead of 32.

Run it again after changing the panel's drawing.

usage: make-menubar.py [theme folder]     (default: this repository; running it again is safe)
"""
import gzip
import re
import sys
from pathlib import Path

TINT = {"Dark": "0.7", "Light": "0.55"}     # 4.6 : 1 or better for menu text over plain white or black
PIECES = ("center", "top", "bottom", "left", "right", "topleft", "topright", "bottomleft", "bottomright")
HINTS = [f"hint-{side}-{kind}" for side in ("top", "bottom", "left", "right") for kind in ("margin", "inset")]
HINTS += ["hint-stretch-borders", "hint-tile-center"]


def span(svg, name):
    """(start, end) of the element with this id, or None."""
    start = re.search(rf'<([\w:]+)\b[^<>]*?\sid="{name}"[^<>]*?(/?)>', svg)
    if not start:
        return None
    tag, depth, end = start[1], 0 if start[2] else 1, start.end()
    for match in re.compile(rf"<{tag}\b[^<>]*?(/?)>|</{tag}\s*>").finditer(svg, start.end()):
        if depth == 0:
            break
        if match[0].startswith("</"):
            depth, end = depth - 1, match.end()
        elif not match[1]:
            depth += 1
    return start.start(), end


def copy(element, name, tint):
    """The element under a new id, without inner ids, its glass at "tint"."""
    element = re.sub(r'\sid="[^"]*"', "", element)
    element = re.sub(r"^<([\w:]+)", rf'<\1 id="{name}"', element)
    # two corners only <use> the other two: point them at the copies
    element = re.sub(rf'href="#({"|".join(PIECES)})"', r'href="#north-\1"', element)

    def stronger(match):
        if "ColorScheme-Background" not in match[0]:
            return match[0]
        return re.sub(r'(?<=style="opacity:)[\d.]+', tint, match[0])

    return re.sub(r"<[^<>]+>", stronger, element) if tint else element


def redraw(path, tint):
    svg = gzip.decompress(path.read_bytes()).decode()
    for name in re.findall(r'\sid="(north-[\w-]+)"', svg):
        found = span(svg, name)
        if found:
            svg = svg[:found[0]] + svg[found[1]:]

    wanted = [(p, f"north-{p}", tint) for p in PIECES]
    wanted += [(f"mask-{p}", f"north-mask-{p}", None) for p in PIECES]
    wanted += [(h, f"north-{h}", None) for h in HINTS]
    for source, name, alpha in wanted:
        found = span(svg, source)
        if not found:
            sys.exit(f"{path}: no element {source}")
        # next to the original, so that it keeps the same parent transforms
        svg = svg[:found[1]] + copy(svg[found[0]:found[1]], name, alpha) + svg[found[1]:]

    path.write_bytes(gzip.compress(svg.encode(), mtime=0))
    return len(wanted)


def main():
    root = Path(sys.argv[1] if len(sys.argv) > 1 else Path(__file__).resolve().parent.parent)
    themes = sorted((root / "plasma" / "desktoptheme").glob("GoldenGate-*"))
    if not themes:
        sys.exit(f"no GoldenGate Plasma styles under {root}")
    for theme in themes:
        mode = theme.name.rsplit("-", 1)[1]
        for folder, tint in ((theme, TINT[mode]), (theme / "solid", None)):
            path = folder / "widgets" / "panel-background.svgz"
            print(f"{redraw(path, tint)} elements  {path.relative_to(root)}")


if __name__ == "__main__":
    main()
