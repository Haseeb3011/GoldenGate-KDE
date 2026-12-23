#!/usr/bin/env python3
"""Draw the buttons and text fields of the Kvantum theme and the Plasma style (D-27), and their tool buttons (D-30).

Only those elements are replaced, found by id; everything else in the drawings stays as it is. Heights and
margins are not set here: see [PanelButtonCommand], [PanelButtonTool], [ToolbarButton] and [LineEdit] in the
kvconfig files. The GTK theme has its own values in gtk/sass/.

Kvantum colours that are blue are recoloured with the accent by bin/goldengate-sync, which expects each
file's own base blue (KVANTUM_BASE there). The Plasma style uses colour scheme classes instead.

usage: make-controls.py [theme folder]     (default: this repository; running it again is safe)
"""
import gzip
import re
import sys
from pathlib import Path

# Corner radius of buttons and fields. Kvantum stretches a corner to half of frame.expansion (6 px), so the
# drawing has to be this size too, or borders and rings come out thicker than drawn.
RADIUS = 6
EDGE = 32        # length of the stretched pieces

# Tool buttons are round-ended: Kvantum joins neighbours in a toolbar into one capsule (group_toolbar_buttons),
# and frame.expansion in [PanelButtonTool] and [ToolbarButton] is twice this.
TOOL_RADIUS = 15
PLASMA_TOOL_RADIUS = 12

# A shape is a list of layers from the outside in: (width, colour, opacity). The last one, with width None,
# fills the rest. A colour is "#rrggbb" or the name of a colour scheme class.
WHITE, BLACK = "#ffffff", "#000000"


def kvantum_shapes(mode):
    light = mode == "Light"
    accent = "#0860f2" if light else "#315bef"
    ink = BLACK if light else WHITE
    normal, hover, pressed = (0.07, 0.10, 0.17) if light else (0.08, 0.11, 0.20)
    field = WHITE if light else BLACK
    field_alpha = 1 if light else 0.22
    buttons = {
        "button-normal": [(None, ink, normal)],
        "button-focused": [(None, ink, hover)],
        "button-pressed": [(None, ink, pressed)],
        "button-toggled": [(None, "#195edc", 1)],
        "button-toggled-inactive": [(None, "#195edc", 0.45)],
        # drawn over the button and under its text, which stays dark in Light: a tint there, solid in Dark
        "button-default": [(1.5, accent, 0.9), (None, accent, 0.22)] if light else [(None, accent, 1)],
        "button-default-inactive": [(None, ink, normal)],
    }
    fields = {
        "lineedit-normal": [(1, ink, 0.12 if light else 0.10), (None, field, field_alpha)],
        "lineedit-focused": [(3, accent, 0.5 if light else 0.65), (None, field, field_alpha)],
    }
    return buttons, fields


def kvantum_tool_shapes(mode):
    """The capsule a toolbar group sits in, and the pill inside it that marks the selected button."""
    light = mode == "Light"
    ink = BLACK if light else WHITE
    capsule, hover, selected, rim = (0.05, 0.08, 0.11, 0.07) if light else (0.07, 0.10, 0.115, 0.10)
    # Dark cannot take a stronger fill (the label would drop under 4.5:1 over white), so the pill gets an edge
    edge = selected if light else 0.14
    pill = [(1, ink, rim), (2, ink, capsule), (1, ink, edge), (None, ink, selected)]
    return {
        "tbutton-normal": [(1, ink, rim), (None, ink, capsule)],
        "tbutton-normal-inactive": [(1, ink, rim), (None, ink, capsule)],
        "tbutton-focused": [(1, ink, rim), (None, ink, hover)],
        "tbutton-pressed": [(1, ink, rim), (None, ink, selected)],
        "tbutton-toggled": pill,
        "tbutton-toggled-inactive": pill,
    }


def plasma_tool_shapes(mode):
    """Flat tool buttons in widgets. Plasma cannot join them into a capsule."""
    light = mode == "Light"
    text = "ColorScheme-Text"
    return {
        "toolbutton-hover": [(None, text, 0.07 if light else 0.09)],
        "toolbutton-pressed": [(None, text, 0.11 if light else 0.18)],
        "toolbutton-focus": [(None, text, 0.07 if light else 0.09)],
    }


def plasma_shapes(mode):
    light = mode == "Light"
    text = "ColorScheme-ButtonText"
    # "hover" and "pressed" lie on top of "normal", so they only add to it
    buttons = {
        "normal": [(None, text, 0.07 if light else 0.08)],
        "hover": [(None, text, 0.04)],
        "pressed": [(None, text, 0.12 if light else 0.13)],
    }
    fill = (None, "ColorScheme-ViewBackground", 1) if light else (None, BLACK, 0.22)
    fields = {
        "base": [(1, "ColorScheme-Text", 0.12 if light else 0.10), fill],
        "focus": [(3, "ColorScheme-Highlight", 0.5 if light else 0.65), (None, BLACK, 0)],
        "hover": [(None, BLACK, 0)],
    }
    return buttons, fields


def paint(colour, opacity):
    if colour.startswith("#"):
        return f'style="fill:{colour};fill-opacity:{opacity};stroke:none"'
    return f'class="{colour}" style="fill:currentColor;fill-opacity:{opacity};stroke:none"'


def pieces(layers, size):
    """The top-left corner, the top edge and the middle of a shape whose corner radius is "size"."""
    corner, edge, middle, at = [], [], [], 0
    for width, colour, opacity in layers:
        look = paint(colour, opacity)
        outer = size - at
        arc = f"M {size},{at} A {outer} {outer} 0 0 0 {at},{size}"
        if width is None:
            corner.append(f'<path d="{arc} L {size},{size} Z" {look}/>')
            edge.append(f'<rect x="0" y="{at}" width="{EDGE}" height="{size - at}" {look}/>')
            middle.append(f'<rect x="0" y="0" width="{EDGE}" height="{EDGE}" {look}/>')
        else:
            inner = outer - width
            corner.append(f'<path d="{arc} L {at + width},{size} A {inner} {inner} 0 0 1 {size},{at + width} Z" {look}/>')
            edge.append(f'<rect x="0" y="{at}" width="{EDGE}" height="{width}" {look}/>')
            at += width
    return corner, edge, middle


def box(name, x, y, width, height):
    return f'<rect id="{name}" x="{x}" y="{y}" width="{width}" height="{height}" style="fill:#000000;fill-opacity:0"/>'


def frame(name, layers, size, x, y, middle_suffix):
    """The nine elements of one shape, placed out of the way at (x, y)."""
    corner, edge, middle = pieces(layers, size)
    far = EDGE + 2 * size
    parts = (
        (middle_suffix, middle, f"translate({x + size},{y + size})", EDGE, EDGE),
        ("-top", edge, f"translate({x + size},{y})", EDGE, size),
        ("-bottom", edge, f"matrix(1,0,0,-1,{x + size},{y + far})", EDGE, size),
        ("-left", edge, f"matrix(0,1,1,0,{x},{y + size})", EDGE, size),
        ("-right", edge, f"matrix(0,1,-1,0,{x + far},{y + size})", EDGE, size),
        ("-topleft", corner, f"translate({x},{y})", size, size),
        ("-topright", corner, f"matrix(-1,0,0,1,{x + far},{y})", size, size),
        ("-bottomleft", corner, f"matrix(1,0,0,-1,{x},{y + far})", size, size),
        ("-bottomright", corner, f"matrix(-1,0,0,-1,{x + far},{y + far})", size, size),
    )
    return [f'<g id="{name}{suffix}" transform="{move}">'
            f'<rect width="{w}" height="{h}" style="fill:#000000;fill-opacity:0"/>{"".join(shapes)}</g>'
            for suffix, shapes, move, w, h in parts]


def remove(svg, names):
    """Cut out the elements with these ids, with whatever they hold."""
    ids = "|".join(re.escape(n) for n in sorted(names, key=len, reverse=True))
    start = re.compile(rf'\s*<([\w:]+)(?=\s)[^<>]*?\sid="(?:{ids})"[^<>]*?(/?)>')
    while match := start.search(svg):
        end = match.end()
        if not match[2]:
            depth = 1
            for tag in re.finditer(rf'<(/?){re.escape(match[1])}(?=[\s/>])[^<>]*?(/?)>', svg[end:]):
                depth += -1 if tag[1] else (0 if tag[2] else 1)
                if not depth:
                    end += tag.end()
                    break
        svg = svg[:match.start()] + svg[end:]
    return svg


def rewrite(path, names, elements):
    raw = path.read_bytes()
    packed = raw[:2] == b"\x1f\x8b"
    svg = remove((gzip.decompress(raw) if packed else raw).decode(), names)
    end = svg.rindex("</svg>")
    svg = svg[:end].rstrip() + "\n" + "\n".join(elements) + "\n" + svg[end:]
    data = svg.encode()
    path.write_bytes(gzip.compress(data, mtime=0) if packed else data)
    print(f"{len(elements):3d} elements  {path}")


def names_of(shapes, middle_suffix):
    sides = ("-top", "-bottom", "-left", "-right", "-topleft", "-topright", "-bottomleft", "-bottomright")
    return [shape + suffix for shape in shapes for suffix in (middle_suffix, *sides)]


def draw_kvantum(path, mode):
    buttons, fields = kvantum_shapes(mode)
    elements, row = [], 0
    for name, layers in {**buttons, **fields}.items():
        elements += frame(name, layers, RADIUS, 1000 + 80 * row, 1000, "")
        row += 1
    # the little triangle Kvantum puts in the corner of a default button
    elements.append(box("button-default-indicator", 2000, 0, 12, 12))
    # Kvantum rounds a frame up to frame.expansion only where the theme has this marker
    markers = ["expand-button-normal", "expand-button-default", "expand-lineedit-normal", "expand-tbutton-normal"]
    elements += [box(name, 2000, 20 * (i + 1), 10, 10) for i, name in enumerate(markers)]
    tools = kvantum_tool_shapes(mode)
    for row, (name, layers) in enumerate(tools.items()):
        elements += frame(name, layers, TOOL_RADIUS, 1000 + 80 * row, 1600, "")
    rewrite(path, names_of([*buttons, *fields, *tools], "") + ["button-default-indicator"] + markers, elements)


def draw_plasma(path, shapes, margins):
    """margins: shape -> (top and bottom, left and right), the space the style asks widgets to leave."""
    elements, names = [], names_of(shapes, "-center")
    for row, (name, layers) in enumerate(shapes.items()):
        elements += frame(name, layers, RADIUS, 1000 + 80 * row, 1000, "-center")
        upright, level = margins[name]
        for column, (side, value) in enumerate((("top", upright), ("bottom", upright), ("left", level), ("right", level))):
            hint = f"{name}-hint-{side}-margin"
            names.append(hint)
            elements.append(box(hint, 2000 + 20 * column, 20 * row, value, value))
    rewrite(path, names, elements)


def draw_plasma_tools(path, shapes):
    """Replaces the drawings only; the margin hints of the tool buttons stay as they are."""
    elements = []
    for row, (name, layers) in enumerate(shapes.items()):
        elements += frame(name, layers, PLASMA_TOOL_RADIUS, 1000 + 80 * row, 1600, "-center")
    rewrite(path, names_of(shapes, "-center"), elements)


def main():
    root = Path(sys.argv[1] if len(sys.argv) > 1 else Path(__file__).resolve().parent.parent)
    for mode, name in (("Light", "GoldenGate"), ("Dark", "GoldenGateDark")):
        draw_kvantum(root / "Kvantum" / "GoldenGate" / f"{name}.svg", mode)
        widgets = root / "plasma" / "desktoptheme" / f"GoldenGate-{mode}" / "widgets"
        buttons, fields = plasma_shapes(mode)
        draw_plasma(widgets / "button.svgz", buttons, {n: (4, 10) for n in buttons})
        draw_plasma_tools(widgets / "button.svgz", plasma_tool_shapes(mode))
        # near-zero margins keep the hover and focus drawings on the field instead of around it
        draw_plasma(widgets / "lineedit.svgz", fields, {"base": (4, 8), "focus": (0.1, 0.1), "hover": (0.1, 0.1)})


if __name__ == "__main__":
    main()
