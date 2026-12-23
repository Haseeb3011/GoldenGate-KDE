#!/usr/bin/env python3
"""Draw the slider handles for Kvantum, the Plasma style and GTK from one design.

The design follows Apple's slider (see docs/design-decisions.md, D-15): a white knob that turns into a clear
glass lens while it is held. The track stays visible through the lens, softened, and bends a little where it
enters the glass. The outline is a soft squircle: a superellipse with exponent 2.3, measured from Apple's own
slider, between a pill (2.0) and a hard squircle.

How each toolkit uses it:
  Kvantum  One element per state, "slidercursor-*". There are no "slidercursor-tickless-*" elements on purpose:
           without them, and with a handle box that is not square, Kvantum uses the same element for every
           slider and turns it along the track. Elements are stored upright (the track runs down), so they are
           drawn lying down here and transposed.
  Plasma   No "held" element exists, but "shadow" is hidden while the handle is held and lies under "handle".
           So the white knob is the shadow element and the clear lens is the handle element.
  GTK      Only the bend is an image, recoloured by GTK to the accent; the rest is CSS (_common-3.0/4.0.scss).

usage: make-slider-handles.py [theme folder]     (default: this repository; running it again is safe)
"""
import gzip
import math
import re
import sys
from pathlib import Path

LENGTH, WIDTH = 34, 26             # Kvantum handle box, along and across the track
KNOB = (7, 5, 20, 16)              # x, y, width, height of the knob in that box: macOS has 20 by 16 (D-34)
LENS = (2, 2, 30, 22)              # the held lens; with its glow it must fit the box, or Kvantum squeezes it
P_LENGTH, P_WIDTH = 26, 22         # Plasma handle box; knob and lens must have the same size there
P_KNOB = (3, 3, 20, 16)
EXPONENT, REACH = 2.3, 1.25        # the corner curve, and its length relative to half the height
BEGIN, END = '<!-- gg-slider-handles -->', '<!-- /gg-slider-handles -->'


# ---- geometry -------------------------------------------------------------------------------------------

def outline(x, y, w, h, n=EXPONENT, reach=REACH):
    r = h / 2
    rx = min(r * reach, w / 2)
    points = []
    for cx, side in ((x + w - rx, 1), (x + rx, -1)):
        for i in range(33):
            a = -math.pi / 2 + math.pi * i / 32
            points.append((cx + side * rx * abs(math.cos(a)) ** (2 / n),
                           y + r + side * r * math.copysign(abs(math.sin(a)) ** (2 / n), math.sin(a))))
    return points


def path(shape, **attributes):
    d = shape if isinstance(shape, str) else 'M' + ' L'.join(f'{a:.2f},{b:.2f}' for a, b in shape) + ' Z'
    return f'<path d="{d}" ' + ' '.join(f'{k.rstrip("_").replace("_", "-")}="{v}"' for k, v in attributes.items()) + '/>'


def grown(box, by):
    x, y, w, h = box
    return outline(x - by, y - by, w + 2 * by, h + 2 * by)


def bend(box, half_track, far_end=False, spread=.36, **shape):
    """The track entering the glass: it widens along the edge, then runs to the middle of the lens."""
    x, y, w, h = box
    cy = y + h / 2
    up = h * spread                                # how far the track climbs along the edge
    edge = [p for p in outline(*box, **shape) if p[0] < x + w / 2 and abs(p[1] - cy) <= up]
    start, stop = edge[0], edge[-1]
    flip = (lambda a: 2 * x + w - a) if far_end else (lambda a: a)
    q = lambda a, b: f'{flip(a):.2f},{b:.2f}'
    t = half_track
    d = 'M' + ' L'.join(q(*p) for p in edge)
    d += f' C{q(stop[0] + .9, stop[1] + h * .10)} {q(x + w * .07, cy - t - h * .05)} {q(x + w * .20, cy - t)}'
    if far_end:                                    # just a hint of the empty track, not the whole run
        d += f' L{q(x + w * .20, cy + t)}'
    else:
        mid = x + w / 2 + t                        # the cap covers the square end of the real track
        d += f' L{q(mid - t, cy - t)} A{t},{t} 0 0 1 {q(mid - t, cy + t)} L{q(x + w * .20, cy + t)}'
    return d + f' C{q(x + w * .07, cy + t + h * .05)} {q(start[0] + .9, start[1] - h * .10)} {q(*start)} Z'


# ---- parts ----------------------------------------------------------------------------------------------

class Theme:
    def __init__(self, dark, prefix='gg'):
        self.dark, self.p = dark, prefix
        # the blues Kvantum was drawn with; goldengate-sync re-tints them to the accent
        self.accent = '#315bef' if dark else '#0860f2'
        self.half_track = 3                    # the track is 6 px
        self.empty = '#8c8c90' if dark else '#a9a9ae'

    def gradients(self, box):
        x, y, w, h = box
        def down(name, stops):
            return (f'<linearGradient id="{self.p}-{name}" gradientUnits="userSpaceOnUse" x1="0" y1="{y}" x2="0" y2="{y + h}">'
                    + ''.join(f'<stop offset="{o}" stop-color="{c}" stop-opacity="{a}"/>' for o, c, a in stops) + '</linearGradient>')
        white, blue, d = '#ffffff', self.accent, self.dark
        return (down('glass', [(0, white, .07 if d else .25), (.45, white, .13 if d else .30), (1, white, .20 if d else .60)])
                + down('rim', [(0, blue, .95), (.55, blue, .75), (.80, white, .70), (1, white, .95)])
                + down('light', [(0, white, 0), (.55, white, 0), (.80, white, .75), (1, white, .95)])
                + down('glow', [(0, blue, 0), (.5, blue, .02), (1, blue, .07)])
                + f'<linearGradient id="{self.p}-far" gradientUnits="userSpaceOnUse" x1="{x + w * .80}" y1="0" x2="{x + w}" y2="0">'
                  f'<stop offset="0" stop-color="{self.empty}" stop-opacity="0"/><stop offset="1" stop-color="{self.empty}" stop-opacity=".55"/></linearGradient>')

    def soft_shadow(self, box, alpha, hollow=False):
        x, y, w, h = box
        out = ''
        for i in range(6):                         # stacked outlines: SVG blur is drawn at low resolution by Qt
            e = .3 + i * .36
            if hollow:
                out += path(grown(box, e / 2), fill='none', stroke='#000000', stroke_opacity=alpha, stroke_width=f'{e:.2f}')
            else:
                out += path(outline(x - e, y - e + .7, w + 2 * e, h + 2 * e), fill='#000000', fill_opacity=alpha)
        return out

    def knob(self, box, shadow=True, ring=False):
        out = self.soft_shadow(box, '.075' if self.dark else '.05') if shadow else ''
        if ring:
            out += path(grown(box, 1.1), fill='none', stroke=self.accent, stroke_opacity='.75', stroke_width='1.8')
        return (out + path(outline(*box), fill='#ffffff')
                + path(grown(box, .2), fill='none', stroke='#000000', stroke_opacity='.10' if self.dark else '.16', stroke_width='.5'))

    def knob_disabled(self, box):
        return (path(outline(*box), fill='#858585' if self.dark else '#fbfbfb')
                + path(grown(box, -.25), fill='none', stroke='#000000', stroke_opacity='.12', stroke_width='.5'))

    def lens(self, box, coloured=True):
        p = self.p
        out = self.soft_shadow(box, '.05' if self.dark else '.03', hollow=True)
        if coloured:
            for e in (1, 2, 3):                    # light through the glass tints the shadow under it
                out += path(grown(box, e / 2), fill='none', stroke=f'url(#{p}-glow)', stroke_width=e)
            out += path(bend(box, self.half_track), fill=self.accent)
            out += path(bend(box, self.half_track, far_end=True), fill=f'url(#{p}-far)')
        out += path(outline(*box), fill=f'url(#{p}-glass)')
        out += path(grown(box, .15), fill='none', stroke='#000000', stroke_opacity='.30' if self.dark else '.16', stroke_width='.4')
        out += path(grown(box, -1.1), fill='none', stroke='#ffffff', stroke_opacity='.12' if self.dark else '.5', stroke_width='.5')
        if coloured:
            out += path(grown(box, -.4), fill='none', stroke=f'url(#{p}-rim)', stroke_width='.8')
        else:
            out += path(grown(box, -.4), fill='none', stroke='#ffffff', stroke_opacity='.45' if self.dark else '.9', stroke_width='.7')
        return out


# ---- output ---------------------------------------------------------------------------------------------

def group_span(text, element_id):
    """Start and end of the <g id=...> element, counting nested groups; None if there is none."""
    m = re.search(r'<g\b[^>]*?\bid="%s"[^>]*?>' % re.escape(element_id), text, re.S)
    if not m:
        return None
    if m.group(0).endswith('/>'):
        return m.start(), m.end()
    depth, pos = 1, m.end()
    for t in re.finditer(r'<g\b[^>]*?(/?)>|</g>', text[pos:], re.S):
        depth += -1 if t.group(0) == '</g>' else (t.group(1) != '/')
        if depth == 0:
            return m.start(), pos + t.end()
    raise SystemExit(f'element {element_id} is not closed')


def without_block(text):
    return re.sub(r'\s*%s.*?%s' % (re.escape(BEGIN), re.escape(END)), '', text, flags=re.S)


def transposed(body):
    return f'<g transform="matrix(0 1 1 0 0 0)">{body}</g>'


def write_kvantum(svg, config, dark):
    theme = Theme(dark)
    states = {'normal': theme.knob(KNOB), 'focused': theme.knob(KNOB, ring=True),
              'pressed': theme.lens(LENS), 'disabled': theme.knob_disabled(KNOB)}
    text = without_block(svg.read_text(encoding='utf-8'))
    for kind in ('slidercursor', 'slidercursor-tickless'):
        for state in states:
            found = group_span(text, f'{kind}-{state}')
            if found:
                text = text[:found[0]] + text[found[1]:]
    parts = [BEGIN, f'<defs>{theme.gradients(LENS)}</defs>']
    for i, (state, body) in enumerate(states.items()):
        area = f'<rect width="{LENGTH}" height="{WIDTH}" fill="none"/>'      # fixes the box Kvantum scales
        parts.append(f'<g id="slidercursor-{state}" transform="translate({1000 + 60 * i},2000)">{transposed(area + body)}</g>')
    parts.append(END)
    end = text.rindex('</svg>')
    svg.write_text(text[:end].rstrip() + '\n  ' + '\n  '.join(parts) + '\n' + text[end:], encoding='utf-8')

    text = config.read_text(encoding='utf-8')
    for key, value in (('slider_handle_width', WIDTH), ('slider_handle_length', LENGTH)):
        text, n = re.subn(rf'(?m)^{key}=.*$', f'{key}={value}', text)
        if n != 1:
            raise SystemExit(f'{config}: expected one {key} line, found {n}')
    config.write_text(text, encoding='utf-8')


def write_plasma(svgz, dark):
    theme = Theme(dark, 'gg-p')
    # ButtonFocus is the accent itself; Highlight is the selection colour, which KDE mixes with the background
    accent = {'fill': 'none', 'stroke': 'currentColor', 'class_': 'ColorScheme-ButtonFocus'}
    light = {'fill': 'none', 'stroke': f'url(#{theme.p}-light)'}
    elements = {'shadow': theme.knob(P_KNOB, shadow=False),
                'handle': theme.lens(P_KNOB, coloured=False),
                'hover': path(grown(P_KNOB, -.3), stroke_width='.9', **accent) + path(grown(P_KNOB, -.3), stroke_width='.9', **light),
                'focus': path(grown(P_KNOB, 1.4), stroke_width='1.8', **accent)}
    text = without_block(gzip.decompress(svgz.read_bytes()).decode('utf-8'))
    text = text.replace('</defs>', f'{BEGIN}{theme.gradients(P_KNOB)}{END}</defs>', 1)
    for row, direction in enumerate(('horizontal', 'vertical')):
        w, h = (P_LENGTH, P_WIDTH) if direction == 'horizontal' else (P_WIDTH, P_LENGTH)
        for i, (name, body) in enumerate(elements.items()):
            element_id = f'{direction}-slider-{name}'
            found = group_span(text, element_id)
            if not found:
                raise SystemExit(f'{svgz}: element {element_id} not found')
            body = transposed(body) if direction == 'vertical' else body
            text = (text[:found[0]] + f'<g id="{element_id}" transform="translate({-300 + 50 * i},{30 + 50 * row})">'
                    f'<rect width="{w}" height="{h}" style="fill:none"/>{body}</g>' + text[found[1]:])
    text = text.replace('class="ColorScheme-Highlight"', 'class="ColorScheme-ButtonFocus"')      # the filled track
    text, n = re.subn(r'(<rect id="hint-handle-size" x="-300" y="0" )width="\d+" height="\d+"',
                      rf'\1width="{P_LENGTH}" height="{P_WIDTH}"', text)
    if n != 1:
        raise SystemExit(f'{svgz}: hint-handle-size not found')
    svgz.write_bytes(gzip.compress(text.encode('utf-8'), mtime=0))


def write_gtk(folder):
    """The bend only. The name must end in -symbolic, or GTK 3 does not recolour it."""
    w, h = 32, 24                                  # the held slider in the CSS, with its border
    body = path(bend((0, 0, w, h), 3, spread=.30, n=2, reach=1), fill='#000000')       # CSS corners are round
    mirrored = f'<g transform="matrix(-1 0 0 1 {w} 0)">{body}</g>'
    for side, iw, ih, b in (('left', w, h, body), ('right', w, h, mirrored),           # where the fill comes from
                            ('top', h, w, transposed(body)), ('bottom', h, w, transposed(mirrored))):
        (folder / f'slider-glass-{side}-symbolic.svg').write_text(
            f'<svg xmlns="http://www.w3.org/2000/svg" width="{iw}" height="{ih}" viewBox="0 0 {iw} {ih}">{b}</svg>\n', encoding='utf-8')


def main(root):
    for name, dark in (('GoldenGate', False), ('GoldenGateDark', True)):
        kv = root / 'Kvantum/GoldenGate'
        write_kvantum(kv / f'{name}.svg', kv / f'{name}.kvconfig', dark)
    for name, dark in (('GoldenGate-Light', False), ('GoldenGate-Dark', True)):
        write_plasma(root / 'plasma/desktoptheme' / name / 'widgets/slider.svgz', dark)
    write_gtk(root / 'gtk/assets/scalable')
    print(f'slider handles written in {root}')


if __name__ == '__main__':
    if len(sys.argv) > 2 or sys.argv[1:2] in (['-h'], ['--help']):
        raise SystemExit(__doc__)
    main(Path(sys.argv[1]) if len(sys.argv) == 2 else Path(__file__).resolve().parent.parent)
