#!/usr/bin/env python3
"""Rewrite the slider handle elements of a Kvantum theme SVG as a liquid-glass capsule.

Kvantum cannot animate or resize a handle per state, but it stretches each element's bounding box into
the handle rectangle (36x26 with ticks, 26x26 without; see slider_handle_length and slider_handle_width
in the kvconfig). So every state of a kind draws into the same box: the normal handle is a white capsule
(a circle without ticks) inset by 2, leaving room for its shadow, and the held-down handle fills the whole
box as a translucent glass lens tinted with the accent, so it reads as grown and lets the track show through.
It is drawn nearly square-cornered enough that vertical sliders, where Kvantum stretches the same graphic
into a tall rectangle, keep a clean shape.

usage: make-slider-handles.py Kvantum/GoldenGate/GoldenGateDark.svg dark
       make-slider-handles.py Kvantum/GoldenGate/GoldenGate.svg light
"""
import re
import sys

W, H = 36, 26        # ticked handles: along the slider x across it
TW = TH = 26         # tickless handles: Kvantum draws these in a square
STATES = ("normal", "focused", "pressed", "disabled")
IDS = [f"slidercursor-{s}" for s in STATES] + [f"slidercursor-tickless-{s}" for s in STATES]


def span(text, element_id):
    """Start and end of the <g id=...> element, counting nested groups; None if there is none."""
    m = re.search(r'<g\b[^>]*?\bid="%s"[^>]*?>' % re.escape(element_id), text, re.S)
    if not m:
        return None
    if m.group(0).endswith("/>"):
        return m.start(), m.end()
    depth, pos = 1, m.end()
    for t in re.finditer(r'<g\b[^>]*?(/?)>|</g>', text[pos:], re.S):
        if t.group(0) == "</g>":
            depth -= 1
        elif t.group(1) != "/":
            depth += 1
        if depth == 0:
            return m.start(), pos + t.end()
    raise SystemExit(f"element {element_id} is not closed")


def design(theme):
    dark = theme == "dark"
    accent = "#315bef" if dark else "#0860f2"          # the blue Kvantum was drawn with; sync re-tints it
    shadow = "#000000"
    edge_a = "0.30" if dark else "0.30"                  # outer hairline of the resting handle
    shadow_a = "0.55" if dark else "0.62"

    defs = f'''
    <linearGradient id="gg-knob-fill" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0" stop-color="#ffffff"/><stop offset="1" stop-color="#eceef4"/>
    </linearGradient>
    <linearGradient id="gg-knob-gloss" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0" stop-color="#ffffff" stop-opacity="0.95"/><stop offset="1" stop-color="#ffffff" stop-opacity="0"/>
    </linearGradient>
    <linearGradient id="gg-lens-fill" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0" stop-color="#ffffff" stop-opacity="0.92"/>
      <stop offset="0.5" stop-color="#ffffff" stop-opacity="0.62"/>
      <stop offset="1" stop-color="#ffffff" stop-opacity="0.82"/>
    </linearGradient>
    <linearGradient id="gg-lens-rim" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0" stop-color="#ffffff" stop-opacity="1"/><stop offset="0.5" stop-color="#ffffff" stop-opacity="0.55"/>
      <stop offset="1" stop-color="#ffffff" stop-opacity="0.9"/>
    </linearGradient>
    <linearGradient id="gg-shadow" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0" stop-color="{shadow}" stop-opacity="{shadow_a}"/><stop offset="1" stop-color="{shadow}" stop-opacity="0"/>
    </linearGradient>
    <filter id="gg-blur" x="-20%" y="-60%" width="140%" height="220%"><feGaussianBlur stdDeviation="1.2"/></filter>'''

    def box(w, h):      # invisible rectangle: fixes the bounding box Kvantum stretches
        return f'<rect x="0" y="0" width="{w}" height="{h}" fill="none" fill-opacity="0"/>'

    def resting(w, h, opacity="1", ring=False, shadow_on=True):
        rw, rh = w - 4, h - 4                       # the visible capsule, inset by 2 for the shadow
        r = min(rw, rh) / 2 - 0.4 if w == h else 10  # a circle without ticks, a soft capsule with them
        shadow_el = (f'<rect x="3.5" y="4.6" width="{w - 7}" height="{rh - 1.5}" rx="{r - 1}" fill="url(#gg-shadow)" '
                     f'filter="url(#gg-blur)"/>') if shadow_on else ""
        ring_el = (f'<rect x="1.4" y="1.4" width="{w - 2.8}" height="{rh + 1.2}" rx="{r + 0.6}" fill="none" '
                   f'stroke="{accent}" stroke-width="1.6" stroke-opacity="0.95"/>') if ring else ""
        return f'''<g opacity="{opacity}">
      {box(w, h)}
      {shadow_el}
      <rect x="2" y="1.4" width="{rw}" height="{rh}" rx="{r}" fill="url(#gg-knob-fill)"/>
      <rect x="2.25" y="1.65" width="{rw - 0.5}" height="{rh - 0.5}" rx="{r - 0.25}" fill="none" stroke="#000000" stroke-opacity="{edge_a}" stroke-width="0.5"/>
      <rect x="{3.5 + (rw - 14) * 0.12}" y="2.5" width="{rw - 3 - (rw - 14) * 0.24}" height="{rh * 0.36}" rx="{rh * 0.18}" fill="url(#gg-knob-gloss)" opacity="0.7"/>
      {ring_el}
    </g>'''

    def lens(w, h):
        r = 12.6 if w != h else (w - 1.2) / 2
        return f'''<g>
      {box(w, h)}
      <rect x="0.6" y="0.6" width="{w - 1.2}" height="{h - 1.2}" rx="{r}" fill="url(#gg-lens-fill)"/>
      <rect x="0.6" y="0.6" width="{w - 1.2}" height="{h - 1.2}" rx="{r}" fill="{accent}" fill-opacity="0.2"/>
      <rect x="0.9" y="0.9" width="{w - 1.8}" height="{h - 1.8}" rx="{r - 0.3}" fill="none" stroke="url(#gg-lens-rim)" stroke-width="1.2"/>
      <rect x="{w * 0.14}" y="2.2" width="{w * 0.72}" height="{h * 0.33}" rx="{h * 0.16}" fill="url(#gg-knob-gloss)" opacity="0.55"/>
      <rect x="{w * 0.24}" y="{h - 6.4}" width="{w * 0.52}" height="3" rx="1.5" fill="#ffffff" opacity="0.4" filter="url(#gg-blur)"/>
    </g>'''

    def kind(w, h):
        return {"normal": resting(w, h), "focused": resting(w, h, ring=True), "pressed": lens(w, h),
                "disabled": resting(w, h, opacity="0.5", shadow_on=False)}

    return defs, {"slidercursor": kind(W, H), "slidercursor-tickless": kind(TW, TH)}


def main(path, theme):
    text = open(path, encoding="utf-8").read()
    defs, shapes = design(theme)
    # drop an earlier run's definitions, then the old handle groups
    text = re.sub(r'\s*<!-- gg-slider-handles -->.*?<!-- /gg-slider-handles -->', '', text, flags=re.S)
    for element_id in IDS:
        found = span(text, element_id)       # None on a second run: the old groups are already gone
        if found:
            text = text[:found[0]] + text[found[1]:]
    parts = ["<!-- gg-slider-handles -->", f"<defs>{defs}\n  </defs>"]
    for state in STATES:
        for prefix in ("slidercursor", "slidercursor-tickless"):
            parts.append(f'<g id="{prefix}-{state}" transform="translate({1000 + 60 * STATES.index(state)},'
                         f'{2000 + (0 if prefix == "slidercursor" else 60)})">{shapes[prefix][state]}</g>')
    parts.append("<!-- /gg-slider-handles -->")
    end = text.rindex("</svg>")
    text = text[:end] + "\n  " + "\n  ".join(parts) + "\n" + text[end:]
    open(path, "w", encoding="utf-8").write(text)
    print(f"{path}: rewrote {len(IDS)} handle elements ({theme})")


if __name__ == "__main__":
    if len(sys.argv) != 3 or sys.argv[2] not in ("dark", "light"):
        raise SystemExit(__doc__)
    main(sys.argv[1], sys.argv[2])
