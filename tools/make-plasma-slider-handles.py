#!/usr/bin/env python3
"""Rewrite the slider handle elements of a Plasma style's widgets/slider.svgz as a liquid-glass capsule.

Same look as the Kvantum handles (see make-slider-handles.py), for sliders in Plasma popups and widgets
such as the volume and brightness sliders. Plasma draws the handle, a shadow under it, and a hover overlay
on top, so: the handle is the white capsule, the shadow is the soft shadow, and the hover overlay (shown on
hover and while dragging) is a larger translucent glass lens in the accent colour. The focus ring keeps
Plasma's own highlight colour. Vertical sliders get their own drawn-upright versions.

usage: make-plasma-slider-handles.py plasma/desktoptheme/GoldenGate-Dark/widgets/slider.svgz dark
"""
import gzip
import re
import sys

W, H = 36, 26          # horizontal handle box (vertical is the transpose); also hint-handle-size
NAMES = ("handle", "shadow", "hover", "focus")


def group_span(text, element_id):
    m = re.search(r'<g\b[^>]*?\bid="%s"[^>]*?>' % re.escape(element_id), text, re.S)
    if not m:
        raise SystemExit(f"element {element_id} not found")
    depth, pos = 1, m.end()
    for t in re.finditer(r'<g\b[^>]*?(/?)>|</g>', text[pos:], re.S):
        if t.group(0) == "</g>":
            depth -= 1
        elif t.group(1) != "/":
            depth += 1
        if depth == 0:
            return m.start(), pos + t.end()
    raise SystemExit(f"element {element_id} is not closed")


def shapes(w, h, dark, x0, y0):
    """The four elements for a w x h box whose top-left is (x0, y0)."""
    rw, rh = w - 4, h - 4
    r = min(rw, rh) / 2 - 1.2              # a soft capsule, close to the Kvantum handle
    edge = "0.30"
    sh = "0.55" if dark else "0.62"
    box = f'<rect x="{x0}" y="{y0}" width="{w}" height="{h}" style="fill:none"/>'
    vert = h > w
    grad = "gg-p-fill-v" if vert else "gg-p-fill"
    gloss = ""
    if not vert:
        gloss = (f'<rect x="{x0 + 5}" y="{y0 + 2.5}" width="{rw - 6}" height="{rh * 0.36}" rx="{rh * 0.18}" '
                 f'fill="url(#gg-p-gloss)" opacity="0.7"/>')
    else:
        gloss = (f'<rect x="{x0 + 2.5}" y="{y0 + 5}" width="{rw * 0.36}" height="{rh - 6}" rx="{rw * 0.18}" '
                 f'fill="url(#gg-p-gloss-v)" opacity="0.7"/>')
    handle = (f'<g id="{{id}}">{box}'
              f'<rect x="{x0 + 2}" y="{y0 + 1.4}" width="{rw}" height="{rh}" rx="{r}" fill="url(#{grad})"/>'
              f'<rect x="{x0 + 2.25}" y="{y0 + 1.65}" width="{rw - 0.5}" height="{rh - 0.5}" rx="{r - 0.25}" '
              f'fill="none" stroke="#000000" stroke-opacity="{edge}" stroke-width="0.5"/>{gloss}</g>')
    shadow = (f'<g id="{{id}}">{box}'
              f'<rect x="{x0 + 3.5}" y="{y0 + 4.6}" width="{w - 7}" height="{h - 8.4}" rx="{r - 1}" '
              f'fill="url(#gg-p-shadow)" filter="url(#gg-p-blur)"/></g>')
    hover = (f'<g id="{{id}}">{box}'
             f'<rect x="{x0 + 0.6}" y="{y0 + 0.6}" width="{w - 1.2}" height="{h - 1.2}" rx="{min(w, h) / 2 - 0.6}" '
             f'fill="url(#gg-p-lens)"/>'
             f'<rect x="{x0 + 0.6}" y="{y0 + 0.6}" width="{w - 1.2}" height="{h - 1.2}" rx="{min(w, h) / 2 - 0.6}" '
             f'style="fill:currentColor;opacity:0.2" class="ColorScheme-Highlight"/>'
             f'<rect x="{x0 + 0.9}" y="{y0 + 0.9}" width="{w - 1.8}" height="{h - 1.8}" rx="{min(w, h) / 2 - 0.9}" '
             f'fill="none" stroke="url(#gg-p-rim)" stroke-width="1.2"/></g>')
    focus = (f'<g id="{{id}}">{box}'
             f'<rect x="{x0 + 0.5}" y="{y0 + 0.5}" width="{w - 1}" height="{h - 1}" rx="{min(w, h) / 2 - 0.5}" '
             f'style="opacity:0.55" class="ColorScheme-Highlight" fill="currentColor"/>'
             f'<rect x="{x0 + 2}" y="{y0 + 1.4}" width="{rw}" height="{rh}" rx="{r}" fill="url(#{grad})"/></g>')
    return {"handle": handle, "shadow": shadow, "hover": hover, "focus": focus}


def main(path, theme):
    dark = theme == "dark"
    text = gzip.open(path).read().decode("utf-8")
    text = re.sub(r'\s*<!-- gg-slider-handles -->.*?<!-- /gg-slider-handles -->', '', text, flags=re.S)
    defs = f'''<!-- gg-slider-handles -->
    <linearGradient id="gg-p-fill" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#ffffff"/><stop offset="1" stop-color="#eceef4"/></linearGradient>
    <linearGradient id="gg-p-fill-v" x1="0" y1="0" x2="1" y2="0"><stop offset="0" stop-color="#ffffff"/><stop offset="1" stop-color="#eceef4"/></linearGradient>
    <linearGradient id="gg-p-gloss" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#ffffff" stop-opacity="0.95"/><stop offset="1" stop-color="#ffffff" stop-opacity="0"/></linearGradient>
    <linearGradient id="gg-p-gloss-v" x1="0" y1="0" x2="1" y2="0"><stop offset="0" stop-color="#ffffff" stop-opacity="0.95"/><stop offset="1" stop-color="#ffffff" stop-opacity="0"/></linearGradient>
    <linearGradient id="gg-p-lens" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#ffffff" stop-opacity="0.9"/><stop offset="0.5" stop-color="#ffffff" stop-opacity="0.6"/><stop offset="1" stop-color="#ffffff" stop-opacity="0.8"/></linearGradient>
    <linearGradient id="gg-p-rim" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#ffffff" stop-opacity="1"/><stop offset="0.5" stop-color="#ffffff" stop-opacity="0.55"/><stop offset="1" stop-color="#ffffff" stop-opacity="0.9"/></linearGradient>
    <linearGradient id="gg-p-shadow" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#000000" stop-opacity="{'0.55' if dark else '0.62'}"/><stop offset="1" stop-color="#000000" stop-opacity="0"/></linearGradient>
    <filter id="gg-p-blur" x="-20%" y="-60%" width="140%" height="220%"><feGaussianBlur stdDeviation="1.2"/></filter>
    <!-- /gg-slider-handles -->'''
    text = text.replace("</defs>", defs + "\n  </defs>", 1)
    for orient, (w, h), x0, y0 in (("horizontal", (W, H), -300, 30), ("vertical", (H, W), -300, 80)):
        for i, name in enumerate(NAMES):
            eid = f"{orient}-slider-{name}"
            a, b = group_span(text, eid)
            made = shapes(w, h, dark, x0 + 50 * i, y0)[name].replace("{id}", eid)
            text = text[:a] + made + text[b:]
    text = re.sub(r'(<rect id="hint-handle-size" x="-300" y="0" )width="\d+" height="\d+"',
                  rf'\1width="{W}" height="{H}"', text)
    with gzip.open(path, "wb") as f:
        f.write(text.encode("utf-8"))
    print(f"{path}: rewrote 8 slider elements ({theme})")


if __name__ == "__main__":
    if len(sys.argv) != 3 or sys.argv[2] not in ("dark", "light"):
        raise SystemExit(__doc__)
    main(sys.argv[1], sys.argv[2])
