#!/usr/bin/env python3
"""Draw the window buttons of the GTK theme.

GTK apps cannot use the Klassy decoration, so the GTK theme draws close, minimize and maximize from pictures.
Their colours are read from the Klassy preset (klassy/GoldenGate.klpw), so that Qt and GTK windows cannot
drift apart. A window behind has grey buttons; Klassy makes that grey from the title text colour, which a
picture cannot follow, so it is written out here.

Needs python3 with Pillow. Run it after changing the button colours; the result is the same on every run.

usage: make-window-buttons.py [theme folder]     (default: this repository)
"""
import json
import re
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter

ROOT = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).resolve().parent.parent
SCALE = 8  # drawn this much larger, then scaled down for smooth edges

# name: (fill, outline) of a button in a window behind, and its symbol while the pointer is on it
BEHIND = {"": ((209, 209, 209), (202, 202, 202), (110, 110, 110)),
          "-dark": ((75, 75, 75), (81, 81, 81), (190, 190, 190))}

# Symbols on a 32 px canvas, the @2 size
LINES = {"close": [((11.7, 11.7), (20.3, 20.3)), ((20.3, 11.7), (11.7, 20.3))]}
BARS = {"minimize": (8, 14, 24, 18)}
TRIANGLES = {"maximize": [[(12, 10), (22, 10), (22, 20)], [(10, 12), (10, 22), (20, 22)]],
             "restore": [[(16.5, 6.5), (16.5, 15.5), (25.5, 15.5)], [(15.5, 16.5), (15.5, 25.5), (6.5, 16.5)]]}


def colours(preset, button):
    """The colours of one button in the Klassy preset."""
    key = "ButtonOverrideColorsActive" + button
    return json.loads(re.search(rf"(?m)^{key}=(.*)$", preset).group(1))


def picture(size, fill, outline, symbol=None, name=None):
    big = size * SCALE
    unit = big / 32
    image = Image.new("RGBA", (big, big), (0, 0, 0, 0))
    draw = ImageDraw.Draw(image)

    def disc(inset, colour):
        draw.ellipse([inset * unit, inset * unit, big - inset * unit - 1, big - inset * unit - 1], fill=colour)

    disc(2, tuple(outline))
    disc(4, tuple(fill))
    if symbol:
        ink = tuple(symbol)
        width = 3.4 * unit
        for start, end in LINES.get(name, []):
            ends = [(x * unit, y * unit) for x, y in (start, end)]
            draw.line(ends, fill=ink, width=round(width))
            for x, y in ends:
                draw.ellipse([x - width / 2, y - width / 2, x + width / 2, y + width / 2], fill=ink)
        if name in BARS:
            draw.rounded_rectangle([v * unit for v in BARS[name]], radius=unit, fill=ink)
        if name in TRIANGLES:
            shape = Image.new("L", (big, big), 0)
            for triangle in TRIANGLES[name]:
                ImageDraw.Draw(shape).polygon([(x * unit, y * unit) for x, y in triangle], fill=255)
            # blurring and cutting at half rounds the corners and leaves the sides where they were
            shape = shape.filter(ImageFilter.GaussianBlur(0.4 * unit)).point(lambda v: 255 if v > 127 else 0)
            image.paste(ink + (255,), (0, 0), shape)
    return image.resize((size, size), Image.LANCZOS)


def main():
    preset = (ROOT / "klassy/GoldenGate.klpw").read_text()
    out = ROOT / "gtk/assets/titlebutton"
    sources = {"close": "Close", "minimize": "Minimize", "maximize": "Maximize", "restore": "Maximize"}
    for name, button in sources.items():
        c = colours(preset, button)
        for dark, (grey, grey_outline, grey_symbol) in BEHIND.items():
            states = {"": (c["BackgroundNormal"], c["OutlineNormal"], None),
                      "-hover": (c["BackgroundHover"], c["OutlineHover"], c["IconHover"]),
                      "-active": (c["BackgroundPress"], c["OutlinePress"], c["IconPress"]),
                      "-backdrop": (grey, grey_outline, None),
                      "-backdrop-hover": (grey, grey_outline, grey_symbol)}
            for state, (fill, outline, symbol) in states.items():
                for at, size in (("", 16), ("@2", 32)):
                    picture(size, fill, outline, symbol, name).save(out / f"titlebutton-{name}{state}{dark}{at}.png")
    print(f"window buttons: {len(sources) * len(BEHIND) * 5 * 2} pictures in {out}")


if __name__ == "__main__":
    main()
