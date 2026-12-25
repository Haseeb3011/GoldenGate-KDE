#!/usr/bin/env python3
"""Draw the controls of the Kvantum theme and the Plasma style: buttons and text fields (D-27), tool buttons
(D-30), checkboxes, radio buttons and switches (D-32), menus (D-33), the track and tick marks of sliders
(D-34; the handles are make-slider-handles.py), tabs (D-35), and the selection, tree arrows and Light table
header of lists (D-36), scrollbars (D-38), the look of a window behind (D-39), and progress bars, pop-up buttons
and steppers (D-40). The GTK tick, radio dot, chevron and tab images are written too.

Only those elements are replaced, found by id; everything else in the drawings stays as it is. Heights and
margins are not set here: see [PanelButtonCommand], [PanelButtonTool], [ToolbarButton], [LineEdit], [CheckBox],
[RadioButton], [MenuItem], [Tab], [ItemView], [HeaderSection], scroll_width and vertical_spin_indicators in the
kvconfig files. The GTK theme
has its other values in gtk/sass/, and the Qt
Quick switch and menus are in qml/org/goldengate/controls/.

Kvantum colours that are blue are recoloured with the accent by bin/goldengate-sync, which expects each
file's own base blue (KVANTUM_BASE there). The Plasma style uses colour scheme classes instead.

usage: make-controls.py [theme folder]     (default: this repository; running it again is safe)
"""
import gzip
import math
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

# Checkboxes, radio buttons and switches, as measured in macOS: a 16 px box with a 5 px corner, a 2 px tick,
# a 5 px dot, and a 36 by 16 switch with a 21 by 13 knob.
CHECK_RADIUS = 5
TICK = [(4.25, 8.5), (6.9, 12), (11.75, 4.5)]
DOT = 5

# Menus: a fill thick enough to read text over a white or black window, a solid rounded highlight, a plain tick
# for what is on and a thin chevron for a submenu.
MENU_TINT = 0.8
MENU_HIGHLIGHT_RADIUS = 7       # frame.expansion in [MenuItem] is twice this

# Lists and trees: a solid rounded selection, as for menu items.
LIST_RADIUS = 7                 # frame.expansion in [ItemView] is twice this

# Sliders: a 6 px track with round ends (frame.top and the other sides in [Slider] are this), and round tick marks.
TRACK_RADIUS = 3

# Scrollbars, as in macOS: a grey pill that widens under the pointer, and a faint track of the wider size.
SCROLL_THUMB, SCROLL_WIDE = 7, 11
SCROLL_TRACK = 0.06
KVANTUM_SCROLL = 7      # half of scroll_width in the kvconfig files: the pieces have to fill it
PLASMA_SCROLL = 6       # half of a 12 px bar; 1.5 px more on each side make the 15 px of macOS

# A window behind: the selected row turns grey, and so do the filled parts of sliders and progress bars.
INACTIVE_SELECTION = {"Light": "#dcdcdc", "Dark": "#464646"}
INACTIVE_FILL = 0.34    # of black in Light, of white in Dark

# Tabs: a solid capsule around them and a pill on the selected one, 24 px high with round ends. Kvantum slides the
# neighbours of the selected tab under it (active_tab_overlap, never more than frame.left in [Tab]) and ends them
# round. The two curves leave a notch unless the overlap is nearly the height: hence the 20 px sides in [Tab].
TAB_RADIUS = 12     # half the height, and half of frame.expansion in [Tab]
TAB_INSET = 3       # from the edge of the capsule to the pill
PLASMA_TAB_RADIUS = 19
# GTK cannot make a tab strip as wide as its tabs, so each tab paints its own part of the capsule, and where there is a
# round pill it is an image cut in nine: 36 px with 17 px corners, written at twice the size so that it stays sharp.
GTK_TAB = 36
GTK_TAB_RADIUS = 17

# Pop-up buttons and steppers, as in macOS: chevrons up and down with no disc, and a small grey capsule holding an
# arrow up over an arrow down. The general arrows up and down are chevrons too, in the colours they had.
CHEVRON_INK = {"Light": "#262626", "Dark": "#ececec"}
ARROW_INK = {"Light": {"normal": "#424242", "focused": "#424242", "pressed": "#333333", "toggled": "#ffffff",
                       "disabled": "#424242"},
             "Dark": dict.fromkeys(("normal", "focused", "pressed", "toggled", "disabled"), "#dfdfdf")}
STEPPER_FILL = {"Light": 0.08, "Dark": 0.13}    # of black in Light, of white in Dark
PROGRESS_TRACK = 0.14                           # of white, the empty part of a Plasma progress bar in Dark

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
        "button-toggled-inactive": [(None, ink, pressed)],      # no accent in a window behind (D-39)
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


def stacked_corner(layers, size):
    """A round corner with each inner layer lying on the outer one, so that no seam shows between them."""
    corner, at = [], 0
    for width, colour, opacity in layers:
        radius = size - at
        corner.append(f'<path d="M {at},{size} A {radius} {radius} 0 0 1 {size},{at} L {size},{size} Z" '
                      f'{paint(colour, opacity)}/>')
        at += width or 0
    return corner


def box(name, x, y, width, height):
    return f'<rect id="{name}" x="{x}" y="{y}" width="{width}" height="{height}" style="fill:#000000;fill-opacity:0"/>'


def frame(name, layers, size, x, y, middle_suffix, corner=None):
    """The nine elements of one shape, placed out of the way at (x, y). "corner" replaces the drawing of the four
    corners."""
    drawn, edge, middle = pieces(layers, size)
    return nine(name, corner or drawn, edge, middle, size, x, y, middle_suffix)


def nine(name, corner, edge, middle, size, x, y, middle_suffix):
    """The nine elements from the drawing of a corner, an edge and the middle."""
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


def span(svg, name):
    """Where the element with this id starts and ends, with whatever it holds."""
    match = re.search(rf'<([\w:]+)(?=\s)[^<>]*?\sid="{re.escape(name)}"[^<>]*?(/?)>', svg)
    if not match:
        raise SystemExit(f"no element {name}")
    end = match.end()
    if not match[2]:
        depth = 1
        for tag in re.finditer(rf'<(/?){re.escape(match[1])}(?=[\s/>])[^<>]*?(/?)>', svg[end:]):
            depth += -1 if tag[1] else (0 if tag[2] else 1)
            if not depth:
                end += tag.end()
                break
    return match.start(), end


def redraw(path, elements):
    """Replace elements where they stand: other elements point at some of them with <use>."""
    raw = path.read_bytes()
    packed = raw[:2] == b"\x1f\x8b"
    svg = (gzip.decompress(raw) if packed else raw).decode()
    for name, markup in elements.items():
        start, end = span(svg, name)
        svg = svg[:start] + markup + svg[end:]
    data = svg.encode()
    path.write_bytes(gzip.compress(data, mtime=0) if packed else data)
    print(f"{len(elements):3d} elements  {path}")


def rounded(x, y, width, height, radius, look):
    return f'<rect x="{x:g}" y="{y:g}" width="{width:g}" height="{height:g}" rx="{radius:g}" ry="{radius:g}" {look}/>'


def stroke(points, width, colour=WHITE):
    path = "M " + " L ".join(f"{x:g},{y:g}" for x, y in points)
    return (f'<path d="{path}" stroke="{colour}" stroke-width="{width:g}" stroke-linecap="round" '
            f'stroke-linejoin="round" style="fill:none"/>')


def kvantum_checks(mode):
    """Checkboxes and radio buttons on a 16 px square. The menu- ones are for menu items: a tick or nothing."""
    light = mode == "Light"
    accent = "#0860f2" if light else "#315bef"
    ink = BLACK if light else WHITE

    def box(colour, opacity):
        return rounded(0, 0, 16, 16, CHECK_RADIUS, paint(colour, opacity))

    def disc(colour, opacity):
        return rounded(0, 0, 16, 16, 8, paint(colour, opacity))

    def shaded(x, y, width, height, radius, blur):
        """A white mark over its faint shadow."""
        shadow = f'style="fill:{BLACK};fill-opacity:0.15;filter:url(#{blur})"'
        return rounded(x, y + 0.5, width, height, radius, shadow) + rounded(x, y, width, height, radius, paint(WHITE, 1))

    tick = stroke(TICK, 2)
    dash = shaded(4, 7, 8, 2, 1, "filter4")
    dot = shaded(8 - DOT / 2, 8 - DOT / 2, DOT, DOT, DOT / 2, "filter24")
    shapes = {
        "checkbox-normal": [box(ink, 0.1)],
        "checkbox-focused": [box(ink, 0.2)],
        "radio-normal": [disc(ink, 0.1)],
        "radio-focused": [disc(ink, 0.2)],
        "checkbox-checked-normal": [box(accent, 1), tick],
        "checkbox-tristate-normal": [box(accent, 1), dash],
        "radio-checked-normal": [disc(accent, 1), dot],
    }
    # in a window behind: a grey box with a dark mark, as on macOS (D-39)
    grey_dot = rounded(8 - DOT / 2, 8 - DOT / 2, DOT, DOT, DOT / 2, paint(ink, 1))
    for kind, on, parts in (("checkbox", "checked", [box(ink, 0.12), stroke(TICK, 2, ink)]),
                            ("checkbox", "tristate", [box(ink, 0.12), rounded(4, 7, 8, 2, 1, paint(ink, 1))]),
                            ("radio", "checked", [disc(ink, 0.12), grey_dot])):
        shapes[f"{kind}-{on}-normal-inactive"] = parts
        if kind == "checkbox":      # the boxes in lists and trees have names of their own
            shapes[f"item-{kind}-{on}-normal-inactive"] = parts
    # in menus, a choice of one (radio) is marked like any other item that is on
    for kind in ("checkbox", "radio"):
        shapes[f"menu-{kind}-normal"] = []
        shapes[f"menu-{kind}-focused"] = []
        shapes[f"menu-{kind}-checked-normal"] = [stroke(TICK, 1.8, ink)]
        shapes[f"menu-{kind}-checked-focused"] = [stroke(TICK, 1.8, WHITE)]
    return shapes


def draw_kvantum_checks(path, mode):
    elements = {}
    for column, (name, parts) in enumerate(kvantum_checks(mode).items()):
        elements[name] = (f'<g id="{name}" transform="matrix(2,0,0,2,{1000 + 40 * column},2200)">'
                          f'<rect width="16" height="16" style="fill:#000000;fill-opacity:0"/>{"".join(parts)}</g>')
    svg = path.read_text()      # redraw() replaces in place, so a new name needs somewhere to go
    missing = "".join(f'<g id="{name}"/>' for name in elements if f'id="{name}"' not in svg)
    end = svg.rindex("</svg>")
    path.write_text(svg[:end] + missing + svg[end:])
    redraw(path, elements)


def draw_kvantum_menus(path, mode):
    """The menu's fill, the highlight of an item and the submenu arrows."""
    light = mode == "Light"
    accent = "#0860f2" if light else "#315bef"
    ink = BLACK if light else WHITE

    # the surface of the menu drawings, in the middle, edges, corners and shadow set alike; not its edge lines
    fill, was = (WHITE, "0.55") if light else ("#1c1c1c", "0.5")
    surface = re.compile(rf"(?<![-\w])opacity:(?:{re.escape(was)}|{MENU_TINT:g})(?![\d.])")

    def thicker(match):
        return surface.sub(f"opacity:{MENU_TINT:g}", match[0]) if f"fill:{fill}" in match[0] else match[0]

    svg = path.read_text()
    for name in re.findall(r'id="(menu-(?:normal|shadow)[a-z0-9-]*)"', svg):
        start, end = span(svg, name)
        svg = svg[:start] + re.sub(r'style="[^"]*"', thicker, svg[start:end]) + svg[end:]
    path.write_text(svg)

    # Kvantum draws the highlighted item with the "normal" drawing
    elements = frame("menuitem-normal", [(None, accent, 1)], MENU_HIGHLIGHT_RADIUS, 1000, 1800, "")
    elements.append(box("expand-menuitem-normal", 2000, 200, 10, 10))
    names = names_of(["menuitem-normal"], "") + ["expand-menuitem-normal"]
    # state -> colour, opacity of the chevron
    states = {"normal": (ink, 0.85), "focused": (WHITE, 1), "pressed": (WHITE, 1), "toggled": (ink, 1),
              "disabled": (ink, 0.35)}
    for row, (side, d) in enumerate((("right", "M 3,1.5 L 7,5 L 3,8.5"), ("left", "M 7,1.5 L 3,5 L 7,8.5"))):
        for column, (state, (colour, opacity)) in enumerate(states.items()):
            name = f"menuitem-{side}-{state}"
            names.append(name)
            elements.append(
                f'<g id="{name}" transform="translate({1000 + 20 * column},{1900 + 20 * row})">'
                '<rect width="10" height="10" style="fill:#000000;fill-opacity:0"/>'
                f'<path d="{d}" style="fill:none;stroke:{colour};stroke-width:1.4;stroke-linecap:round;'
                f'stroke-linejoin:round;stroke-opacity:{opacity}"/></g>')
    rewrite(path, names, elements)


def draw_kvantum_lists(path, mode):
    """The selection and hover of a row, the arrows of a tree, and in Light the flat table header of the Dark theme."""
    light = mode == "Light"
    accent = "#0860f2" if light else "#315bef"
    ink = BLACK if light else WHITE

    grey = INACTIVE_SELECTION[mode]
    states = {"toggled": (accent, 1), "pressed": (accent, 1), "focused": (ink, 0.06),
              "toggled-inactive": (grey, 1), "pressed-inactive": (grey, 1)}
    elements = []
    for row, (state, (colour, opacity)) in enumerate(states.items()):
        elements += frame(f"itemview-{state}", [(None, colour, opacity)], LIST_RADIUS, 1000 + 80 * row, 3200, "")
    elements.append(box("expand-itemview-normal", 2000, 240, 10, 10))
    names = names_of([f"itemview-{state}" for state in states], "") + ["expand-itemview-normal"]

    # thin chevrons, closed (plus) and open (minus)
    looks = {"normal": 0.55, "focused": 0.85, "pressed": 0.85, "toggled": 0.55, "disabled": 0.25}
    for row, (kind, d) in enumerate((("plus", "M 3,1.5 L 7,5 L 3,8.5"), ("minus", "M 1.5,3 L 5,7 L 8.5,3"))):
        for column, (state, opacity) in enumerate(looks.items()):
            name = f"tree-{kind}-{state}"
            names.append(name)
            elements.append(
                f'<g id="{name}" transform="translate({1000 + 20 * column},{3500 + 20 * row})">'
                '<rect width="10" height="10" style="fill:#000000;fill-opacity:0"/>'
                f'<path d="{d}" style="fill:none;stroke:{ink};stroke-width:1.4;stroke-linecap:round;'
                f'stroke-linejoin:round;stroke-opacity:{opacity}"/></g>')

    if light:
        dark = path.with_name("GoldenGateDark.svg").read_text()
        for name in re.findall(r'id="(header-[a-z-]+)"', dark):
            start, end = span(dark, name)
            header = dark[start:end].strip()
            # the white line between two columns turns black; the surface white and the line under it grey
            header = header.replace("fill:#ffffff", "fill:#000000")
            elements.append(header.replace("fill:#242424", "fill:#ffffff").replace("fill:#4f4f4f", "fill:#dcdcdc"))
            names.append(name)
    rewrite(path, names, elements)


def pill(width, size, look, extra=""):
    """The corner, edge and middle of a round-ended bar "width" wide, centred in two pieces "size" wide, half a
    pixel short of each end."""
    radius, end = width / 2, 0.5
    inset = size - radius
    corner = (f'<path {extra}d="M {size},{end} A {radius} {radius} 0 0 0 {inset},{end + radius} L {inset},{size} '
              f'L {size},{size} Z" {look}/>')
    edge = f'<rect {extra}x="0" y="{inset}" width="{EDGE}" height="{radius}" {look}/>'
    middle = f'<rect {extra}width="{EDGE}" height="{EDGE}" {look}/>'
    return [corner], [edge], [middle]


def grey_kvantum_progress(path, mode):
    """The fill of a progress bar in a window behind: the drawing stays, its colour turns grey."""
    ink = BLACK if mode == "Light" else WHITE
    svg = path.read_text()
    for name in re.findall(r'id="(progress-pattern-normal-inactive(?:-[a-z]+)?)"', svg):
        start, end = span(svg, name)
        look = paint(ink, INACTIVE_FILL)
        svg = svg[:start] + re.sub(r'style="[^"]*"', look, svg[start:end]) + svg[end:]
    path.write_text(svg)


def chevron(points, width, colour, opacity=1):
    path = "M " + " L ".join(f"{x:g},{y:g}" for x, y in points)
    return (f'<path d="{path}" stroke="{colour}" stroke-width="{width:g}" stroke-opacity="{opacity:g}" '
            f'stroke-linecap="round" stroke-linejoin="round" style="fill:none"/>')


def draw_kvantum_pickers(path, mode):
    """The chevrons of a pop-up button, the general arrows up and down, the stepper of a spin box, and in Light a
    progress bar filled with the whole accent."""
    ink = CHEVRON_INK[mode]
    tint = BLACK if mode == "Light" else WHITE
    svg = path.read_text()
    elements = {}

    def put(name, column, row, size, body):
        elements[name] = (f'<g id="{name}" transform="matrix(2,0,0,2,{1000 + 50 * column},{2500 + 50 * row})">'
                          f'<rect width="{size}" height="{size}" style="fill:#000000;fill-opacity:0"/>{body}</g>')

    states = ("normal", "focused", "pressed", "toggled", "disabled")
    for column, state in enumerate(("normal", "pressed", "toggled", "disabled")):
        opacity = 0.35 if state == "disabled" else 1
        put(f"comboarrow-{state}", column, 0, 20,
            chevron([(6.5, 8), (10, 4.5), (13.5, 8)], 1.8, ink, opacity)
            + chevron([(6.5, 12), (10, 15.5), (13.5, 12)], 1.8, ink, opacity))

    # Kvantum draws these at 9 px in an editable combo box, so the chevron fills its box
    for row, (direction, points) in enumerate((("up", [(2, 11), (8, 5), (14, 11)]),
                                               ("down", [(2, 5), (8, 11), (14, 5)])), 1):
        for flat in ("", "flat-"):
            for column, state in enumerate(states):
                name = f"{flat}arrow-{direction}-{state}"
                if f'id="{name}"' in svg:
                    put(name, column + (5 if flat else 0), row, 16,
                        chevron(points, 2.4, ARROW_INK[mode][state], 0.35 if state == "disabled" else 0.85))

    # The stepper: each arrow is one half of the capsule. "plus" and "minus" are what Qt Quick asks for.
    upper = "M 1,16 L 1,7 Q 1,2 6,2 L 10,2 Q 15,2 15,7 L 15,16 Z"
    lower = "M 1,0 L 15,0 L 15,9 Q 15,14 10,14 L 6,14 Q 1,14 1,9 Z"
    line = f'<rect x="3" y="15" width="10" height="1" style="fill:{tint};fill-opacity:0.18"/>'
    up = (upper, [(4.5, 11), (8, 7.5), (11.5, 11)], line)
    down = (lower, [(4.5, 5), (8, 8.5), (11.5, 5)], "")
    for row, (kind, (shape, points, divider)) in enumerate((("up", up), ("down", down), ("plus", up),
                                                            ("minus", down)), 3):
        for first, prefix in enumerate(("spin", "arrow") if kind in ("plus", "minus") else ("spin",)):
            for column, state in enumerate(states):
                for behind, tail in enumerate(("", "-inactive")):
                    name = f"{prefix}-{kind}-{state}{tail}"
                    if state == "toggled" and f'id="{name}"' not in svg:
                        continue
                    fill = STEPPER_FILL[mode] * {"pressed": 2, "focused": 1.4}.get(state, 1)
                    put(name, column + 5 * first, row + 4 * behind, 16,
                        f'<path d="{shape}" style="fill:{tint};fill-opacity:{fill:g}"/>{divider}'
                        + chevron(points, 1.6, ink, 0.3 if state == "disabled" else 1))

    if mode == "Light":
        svg = re.sub(r'(<path\s+style=")opacity:0\.8;(fill:#[0-9a-f]{6};[^"]*"\s+id="progress-pattern-(?:normal|disabled))',
                     r"\1opacity:1;\2", svg)
    missing = "".join(f'<g id="{name}"/>' for name in elements if f'id="{name}"' not in svg)
    end = svg.rindex("</svg>")
    path.write_text(svg[:end] + missing + svg[end:])
    redraw(path, elements)


def draw_plasma_progress(path):
    """The empty part of a progress bar, which in Dark was black on a dark window."""
    svg = gzip.decompress(path.read_bytes()).decode()

    def lighten(match):
        return (match[0].replace("fill:#000000;opacity:0.1", f"fill:{WHITE};opacity:{PROGRESS_TRACK}")
                .replace("opacity:0.1;fill:#000000", f"opacity:{PROGRESS_TRACK};fill:{WHITE}"))

    svg = re.sub(r'<[\w:]+\s[^<>]*id="bar-inactive[^"]*"[^<>]*>', lighten, svg)
    path.write_bytes(gzip.compress(svg.encode(), mtime=0))


def draw_kvantum_scrollbars(path, mode):
    ink = BLACK if mode == "Light" else WHITE
    states = (("normal", SCROLL_THUMB, 0.45), ("focused", SCROLL_WIDE, 0.55), ("pressed", SCROLL_WIDE, 0.65))
    shapes = [(f"scrollbarslider-{state}", width, alpha, 4200) for state, width, alpha in states]
    shapes.append(("scrollbargroove-normal", SCROLL_WIDE, SCROLL_TRACK, 4280))     # where the bar never hides
    elements = []
    for column, (name, width, alpha, y) in enumerate(shapes):
        corner, edge, middle = pill(width, KVANTUM_SCROLL, paint(ink, alpha))
        elements += nine(name, corner, edge, middle, KVANTUM_SCROLL, 1000 + 80 * column, y, "")
    old = [f"{prefix}scrollbarslider-{state}{suffix}" for prefix in ("", "expand-") for state, _, _ in states
           for suffix in ("", "-inactive")]
    old += ["scrollbargroove-normal", "scrollbargroove-normal-inactive"]
    rewrite(path, names_of(old, "") + names_of(old, "-center"), elements)


def draw_plasma_scrollbars(path):
    """The thumb, the thumb under the pointer and the track, without the line Plasma draws beside a bar."""
    shapes = (("slider", SCROLL_THUMB, 0.5), ("mouseover-slider", SCROLL_WIDE, 0.6),
              ("background-vertical", SCROLL_WIDE, SCROLL_TRACK), ("background-horizontal", SCROLL_WIDE, SCROLL_TRACK))
    sides = ("left", "right", "top", "bottom")
    elements = []
    for row, (name, width, alpha) in enumerate(shapes):
        look = f'style="fill:currentColor;opacity:{alpha}"'
        corner, edge, middle = pill(width, PLASMA_SCROLL, look, 'class="ColorScheme-Text" ')
        elements += nine(name, corner, edge, middle, PLASMA_SCROLL, 200 + 80 * row, 200, "-center")
        for column, side in enumerate(sides):
            across, along = (1.5, 3) if side in ("left", "right") else (3, 1.5)
            elements.append(f'<rect id="{name}-hint-{side}-inset" x="{200 + 10 * column}" y="{300 + 10 * row}" '
                            f'width="{across}" height="{along}" style="fill:#ff00ff;opacity:0.5"/>')
    elements.append(box("hint-scrollbar-size", 200, 360, 2 * PLASMA_SCROLL, 2 * PLASMA_SCROLL))
    bases = [name for name, _, _ in shapes]
    old = names_of(bases, "-center") + [f"{name}-hint-{side}-inset" for name in bases for side in sides]
    rewrite(path, old + ["hint-scrollbar-size", "private-hint-show-separator"], elements)


def draw_kvantum_sliders(path, mode):
    """The track of a slider, empty and filled, and its tick marks."""
    light = mode == "Light"
    ink = BLACK if light else WHITE
    tracks = {
        "slider-normal": [(None, ink, 0.13 if light else 0.14)],
        "slider-toggled": [(None, "#0860f2" if light else "#315bef", 1)],
        "slider-toggled-inactive": [(None, ink, INACTIVE_FILL)],
    }
    elements = []
    for row, (name, layers) in enumerate(tracks.items()):
        elements += frame(name, layers, TRACK_RADIUS, 1000 + 100 * row, 2400, "")
    # Kvantum draws a tick into a box 1 wide and 5 long; a circle that overhangs it comes out as a small dot
    elements.append('<g id="slider-tick-normal" transform="translate(1000,2500)">'
                    '<rect width="5" height="1" style="fill:none"/>'
                    f'<circle cx="1" cy="0.5" r="1" style="fill:{ink};fill-opacity:0.45"/></g>')
    # "slider-focus" was a ring for a 4 px track; the ring round the handle shows keyboard focus
    rewrite(path, names_of([*tracks, "slider-focus"], "") + ["slider-tick-normal"], elements)


def draw_kvantum_tabs(path, mode):
    """The colours are solid: the unselected tabs lie under the selected one, which would show through."""
    track, pill, hover = ("#e9e9e9", "#d9d9d9", "#e2e2e2") if mode == "Light" else ("#333333", "#434343", "#393939")
    plain = [(None, track, 1)]
    selected = [(TAB_INSET, track, 1), (None, pill, 1)]
    shapes = {"tab-normal": plain, "tab-focused": [(None, hover, 1)], "tab-pressed": plain, "tab-toggled": selected,
              "tab-normal-inactive": plain, "tab-toggled-inactive": selected}
    elements = []
    for row, (name, layers) in enumerate(shapes.items()):
        elements += frame(name, layers, TAB_RADIUS, 1000 + 80 * row, 2800, "",
                          corner=stacked_corner(layers, TAB_RADIUS))
    elements.append(box("expand-tab-normal", 2000, 240, 10, 10))
    rewrite(path, names_of(shapes, "") + ["expand-tab-normal"], elements)


def draw_plasma_tabs(path, mode):
    """Plasma can only mark the selected tab: a round pill. The margins are the space around a tab's label."""
    ink, opacity = (BLACK, 0.10) if mode == "Light" else (WHITE, 0.14)
    elements, names = [], []
    for row, (side, upright) in enumerate((("north", 10), ("south", 12))):
        shape = f"{side}-active-tab"
        elements += frame(shape, [(2, ink, 0), (None, ink, opacity)], PLASMA_TAB_RADIUS, 1000, 1200 + 80 * row,
                          "-center")
        names += names_of([shape], "-center")
        for column, (edge, value) in enumerate((("top", upright), ("bottom", upright), ("left", 8), ("right", 8))):
            hint = f"{shape}-hint-{edge}-margin"
            names.append(hint)
            elements.append(box(hint, 2000 + 20 * column, 1200 + 80 * row, value, value))
    rewrite(path, names, elements)


def draw_plasma_checks(widgets, mode):
    ink = BLACK if mode == "Light" else WHITE
    highlight = 'class="ColorScheme-Highlight" fill="currentColor" style="fill:currentColor"'
    # the tick of a check box; a partly checked one is the same drawing at half strength, which Plasma decides
    redraw(widgets / "checkmarks.svgz", {"checkbox": (
        '<g id="checkbox" transform="matrix(2,0,0,2,-198,-22)">'
        '<rect x="99" y="11" width="16" height="16" style="fill:none"/>'
        + rounded(99, 11, 16, 16, CHECK_RADIUS, highlight)
        + rounded(99.25, 11.25, 15.5, 15.5, CHECK_RADIUS - 0.25,
                  'stroke="#000000" stroke-opacity="0.12" stroke-width="0.5" style="fill:none"')
        + f'<g filter="url(#filter0_d)" transform="translate(99,11)">{stroke(TICK, 2)}</g></g>')})

    def disc(name, x, y, look, move=""):
        return f'<g id="{name}"{move}>{rounded(x, y, 16, 16, 8, look)}</g>'

    faint = f'style="fill:{ink};opacity:0.1"'
    redraw(widgets / "radiobutton.svgz", {
        "hint-size": '<circle id="hint-size" cx="11" cy="-10" r="8" style="fill:#ff0000"/>',
        "symbol": f'<circle id="symbol" cx="30" cy="10" r="{DOT / 2:g}" style="fill:{WHITE}"/>',
        "shadow": ('<g id="shadow" transform="translate(28,5)">'
                   '<rect x="40" y="0" width="20" height="20" style="fill:#0000ff;fill-opacity:0.01;opacity:0.001"/></g>'),
        "normal": disc("normal", 2, 2, faint),
        "checked": disc("checked", 2, 22, highlight),
        "hover": disc("hover", 2, 2, faint, ' transform="translate(21,20)"'),
        "focus": disc("focus", 2, 2, faint, ' transform="translate(41,20)"'),
    })


def draw_plasma_switch(path):
    elements = {"hint-bar-size": '<rect id="hint-bar-size" x="0" y="4" width="40" height="16" style="fill:none"/>'}
    for prefix, y, colour, opacity in (("inactive", 30, "ColorScheme-Text", 0.22), ("active", 52, "ColorScheme-Highlight", 1)):
        look = f'class="{colour}" fill="currentColor" style="opacity:{opacity}"'

        def end(side, d, pad):
            """A round end. With pad it is drawn 1 px in from the edge of its piece."""
            name = f"{prefix}-{side}"
            if pad is None:
                return f'<path id="{name}" d="{d}" {look}/>'
            return (f'<g id="{name}"><rect x="{pad}" y="{y}" width="9" height="16" style="fill:none"/>'
                    f'<path d="{d}" {look}/></g>')

        # Plasma starts the accent 1 px inside the track, so the track is drawn 1 px in too: no grey beside it
        elements[f"{prefix}-left"] = end("left", f"M 9,{y} A 8,8 0 0 0 9,{y + 16} Z", 0 if prefix == "inactive" else None)
        elements[f"{prefix}-center"] = f'<rect id="{prefix}-center" x="12" y="{y}" width="14" height="16" {look}/>'
        elements[f"{prefix}-right"] = end("right", f"M 30,{y} A 8,8 0 0 1 30,{y + 16} Z", 30)

    def area(x, y):
        return f'<rect x="{x}" y="{y}" width="28" height="16" style="fill:none"/>'

    def knob(x, y, look, width=21, height=13):
        return rounded(x, y, width, height, height / 2, look)

    def soft(x, y):
        shade = 'style="fill:#000000;opacity:{}"'.format
        return (knob(x - 1.2, y - 0.2, shade(0.035), 23.4, 15) + knob(x - 0.6, y + 0.2, shade(0.05), 22.2, 14)
                + knob(x, y + 0.6, shade(0.07)))

    white = f'style="fill:{WHITE}"'
    ring = 'class="ColorScheme-Highlight" fill="currentColor" style="opacity:0.45"'
    handles = {
        "handle": area(0, 80) + knob(3.5, 81.5, white),
        "handle-hover": area(32, 80) + knob(35.5, 81.5, white),
        "handle-pressed": area(64, 80) + knob(67.5, 81.5, 'style="fill:#e8e8e8"'),
        "handle-shadow": area(0, 102) + soft(3.5, 103.5),
        "handle-focus": area(32, 102) + knob(34.5, 102.5, ring, 23, 15) + knob(35.5, 103.5, white),
    }
    elements.update({name: f'<g id="{name}">{shapes}</g>' for name, shapes in handles.items()})
    redraw(path, elements)


def outline(points, radius):
    """A line with round ends as filled shapes: GTK recolours what a symbolic icon fills, not its strokes."""
    parts = []
    for (px, py), (qx, qy) in zip(points, points[1:]):
        length = math.hypot(qx - px, qy - py)
        nx, ny = -(qy - py) / length * radius, (qx - px) / length * radius
        arc = f"A {radius} {radius} 0 0 0"
        parts.append(f"M {px + nx:.3f},{py + ny:.3f} L {qx + nx:.3f},{qy + ny:.3f} {arc} {qx - nx:.3f},{qy - ny:.3f} "
                     f"L {px - nx:.3f},{py - ny:.3f} {arc} {px + nx:.3f},{py + ny:.3f} Z")
    return " ".join(parts)


def draw_gtk_marks(assets):
    """The tick and the radio dot. GTK draws them in a 14 px square inside a 16 px box."""
    dot = f"M {7 - DOT / 2:g},7 a {DOT / 2:g},{DOT / 2:g} 0 1 0 {DOT},0 a {DOT / 2:g},{DOT / 2:g} 0 1 0 -{DOT},0 Z"
    marks = {"checkbox-checked": outline([(x - 1, y - 1) for x, y in TICK], 1), "radio-checked": dot}
    for name, d in marks.items():
        for suffix, scale in (("", 1), ("@2", 2)):
            (assets / f"{name}-symbolic{suffix}.svg").write_text(
                f'<svg xmlns="http://www.w3.org/2000/svg" width="{14 * scale}" height="{14 * scale}" '
                f'viewBox="0 0 14 14"><path d="{d}"/></svg>\n')


def draw_gtk_chevron(assets):
    """The arrow of an editable combo box. The pop-up button uses combobox-arrow-symbolic.svg as it is."""
    (assets / "combobox-chevron-down-symbolic.svg").write_text(
        '<svg xmlns="http://www.w3.org/2000/svg" width="16" height="16" viewBox="0 0 16 16">'
        '<path d="M 3.8,6.9 L 5,5.7 L 8,8.7 L 11,5.7 L 12.2,6.9 L 8,11.1 Z"/></svg>\n')


def capsule(x, y, width, height, radius, left, right):
    """A box whose left and right ends are round or square."""
    a, b = radius if left else 0, radius if right else 0
    path = f"M {x + a},{y} H {x + width - b} "
    if b:
        path += (f"A {b} {b} 0 0 1 {x + width},{y + b} V {y + height - b} "
                 f"A {b} {b} 0 0 1 {x + width - b},{y + height} ")
    else:
        path += f"V {y + height} "
    path += f"H {x + a} "
    if a:
        return path + f"A {a} {a} 0 0 1 {x},{y + height - a} V {y + a} A {a} {a} 0 0 1 {x + a},{y} Z"
    return path + "Z"


def draw_gtk_tabs(assets):
    """A tab of each kind, selected and under the pointer. The colours are $fill_color, $bg_color, $visit_color and
    $divider_color of gtk/sass/_colors.scss."""
    size, radius = GTK_TAB, GTK_TAB_RADIUS
    head = f'<svg xmlns="http://www.w3.org/2000/svg" width="{2 * size}" height="{2 * size}" viewBox="0 0 {size} {size}">'
    looks = {   # track, pill, hover (colour and opacity), light on the pill's edge, shadow
        "light": (("#242424", 0.06), ("#f5f5f5", 1), ("#242424", 0.12), 0.9, 0.10),
        "dark": (("#dedede", 0.05), ("#dedede", 0.12), ("#dedede", 0.10), 0.08, 0.18),
    }
    places = {"first": (True, False), "middle": (False, False), "last": (False, True), "only": (True, True)}
    pill = capsule(2, 2, size - 4, size - 4, radius - 2, True, True)
    shadow = capsule(2, 3.5, size - 4, size - 4, radius - 2, True, True)
    rim = capsule(2.5, 2.5, size - 5, size - 5, radius - 2.5, True, True)
    for variant, (track, chosen, hover, light, shade) in looks.items():
        for place, (left, right) in places.items():
            under = (f'<path d="{capsule(0, 0, size, size, radius, left, right)}" fill="{track[0]}" '
                     f'fill-opacity="{track[1]}"/>')
            # the mask keeps the shadow from showing through a see-through pill
            selected = (f'<defs><filter id="s" x="-30%" y="-30%" width="160%" height="160%">'
                        f'<feGaussianBlur stdDeviation="1.2"/></filter>'
                        f'<mask id="m"><rect width="{size}" height="{size}" fill="#fff"/>'
                        f'<path d="{pill}" fill="#000"/></mask></defs>{under}'
                        f'<g mask="url(#m)"><path d="{shadow}" fill="#000" fill-opacity="{shade}" filter="url(#s)"/></g>'
                        f'<path d="{pill}" fill="{chosen[0]}" fill-opacity="{chosen[1]}"/>'
                        f'<path d="{rim}" fill="none" stroke="#fff" stroke-opacity="{light}" stroke-width="1"/>')
            hovered = f'{under}<path d="{pill}" fill="{hover[0]}" fill-opacity="{hover[1]}"/>'
            (assets / f"tab-{place}-{variant}.svg").write_text(f"{head}{selected}</svg>\n")
            (assets / f"tab-{place}-hover-{variant}.svg").write_text(f"{head}{hovered}</svg>\n")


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
        draw_kvantum_checks(root / "Kvantum" / "GoldenGate" / f"{name}.svg", mode)
        draw_kvantum_menus(root / "Kvantum" / "GoldenGate" / f"{name}.svg", mode)
        draw_kvantum_sliders(root / "Kvantum" / "GoldenGate" / f"{name}.svg", mode)
        draw_kvantum_tabs(root / "Kvantum" / "GoldenGate" / f"{name}.svg", mode)
        draw_kvantum_lists(root / "Kvantum" / "GoldenGate" / f"{name}.svg", mode)
        draw_kvantum_pickers(root / "Kvantum" / "GoldenGate" / f"{name}.svg", mode)
        grey_kvantum_progress(root / "Kvantum" / "GoldenGate" / f"{name}.svg", mode)
        if mode == "Dark":      # Light draws it dark on light, which shows
            for way in ("horizontal", "vertical"):
                draw_plasma_progress(widgets / f"bar_meter_{way}.svgz")
        draw_kvantum_scrollbars(root / "Kvantum" / "GoldenGate" / f"{name}.svg", mode)
        draw_plasma_scrollbars(widgets / "scrollbar.svgz")
        draw_plasma_tabs(widgets / "tabbar.svgz", mode)
        draw_plasma_checks(widgets, mode)
        draw_plasma_switch(widgets / "switch.svgz")
    draw_gtk_marks(root / "gtk" / "assets" / "scalable")
    draw_gtk_chevron(root / "gtk" / "assets" / "scalable")
    draw_gtk_tabs(root / "gtk" / "assets" / "scalable")


if __name__ == "__main__":
    main()
