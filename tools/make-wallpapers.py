#!/usr/bin/env python3
"""Draw the GoldenGate wallpapers: sheets of sea fog with lit edges, Light and Dark.

    tools/make-wallpapers.py                     write every copy in the repository (3840x2160)
    tools/make-wallpapers.py --preview DIR [W]   only DIR/Light.png and DIR/Dark.png, W pixels wide

Original artwork, made only from the formulas below. No image is read. The result is the same on every
run. Needs python3 with numpy and Pillow. Licence of the pictures: CC-BY-SA-4.0.
"""
import sys
from pathlib import Path

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
SIZE = 3840

# sky: (height, colour) stops; glow: colour, strength; rim: colour, strength of the lit edges
# sheets, back to front: colour in the folds, colour near the edge
LOOK = {
    'Light': {
        'sky': [(0, '5fa8f2'), (.24, 'a3cdf6'), (.46, 'f6e6da'), (.62, 'ffd9b8'), (.8, 'fbcba6')],
        'glow': ('ff9f80', .22), 'rim': ('ffffff', .85),
        'sheets': [('a9cdf5', 'dfe3f4'), ('86b8f3', 'f3cdbb'), ('6a9cf0', 'f5a58c'), ('2f78ee', '93bef8'), ('1450cf', '4f97f6')],
    },
    'Dark': {
        'sky': [(0, '080d33'), (.3, '25267a'), (.52, '6d3a92'), (.7, '8a3f80'), (.85, '6b3a6e')],
        'glow': ('ff6a52', .62), 'rim': ('ffd6c2', .6),
        'sheets': [('1a2468', '41357f'), ('26318a', '7a3f92'), ('2a3796', 'cc5560'), ('12298a', '4450d0'), ('081650', '2140b4')],
    },
}
# shape of each sheet: height, swing, frequency, phase, softness of the edge (far sheets are out of focus)
SHAPE = [(.40, .10, 1.9, .4, .085), (.50, .13, 1.5, 2.1, .040), (.61, .15, 1.25, 3.7, .010),
         (.73, .16, 1.05, 5.2, .0035), (.90, .15, .9, .9, .0018)]


def linear(code):
    return np.array([int(code[i:i + 2], 16) / 255 for i in (0, 2, 4)], np.float32) ** 2.2


def step(a, b, t):
    t = np.clip((t - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def draw(look, width):
    look, height = LOOK[look], width * 9 // 16
    y, x = np.mgrid[0:height, 0:width].astype(np.float32)
    x, y, pixel = (x + .5) / height, (y + .5) / height, 1 / height

    stops = [s[0] for s in look['sky']]
    colours = np.array([linear(s[1]) for s in look['sky']])
    image = np.stack([np.interp(y, stops, colours[:, i]) for i in range(3)], -1).astype(np.float32)
    glow = np.exp(-(((x - 1.28) / .50) ** 2 + ((y - .50) / .25) ** 2))
    image += linear(look['glow'][0]) * (glow * look['glow'][1])[..., None]

    for i, ((base, swing, freq, phase, soft), (deep, lit)) in enumerate(zip(SHAPE, look['sheets'])):
        edge = base - swing * np.sin(freq * 2.1 * x + phase) - swing * .35 * np.sin(freq * 4.7 * x + phase * 1.7) + .05 * (x - .9)
        d = y - edge                                            # distance below the edge of the sheet
        slope = np.gradient(edge, pixel, axis=1)
        below = np.clip(d, 0, None)
        # broad folds that follow the edge and widen with depth, and fine silk inside them
        fold = .5 + .5 * np.sin(13 * np.clip(d + .10 * np.sin(2.3 * x + phase), 0, 1) ** .75 * (1 + .075 * i) + 3.2 * x + phase)
        silk = np.sin(46 * below ** .62 + 5 * x + 2.2 * np.sin(1.7 * x + phase)) * np.exp(-below / .22) * step(0, .05, below)
        # the side of a sheet that faces the glow is brighter
        facing = np.clip(.5 - .55 * slope * np.tanh((1.28 - x) / .4), 0, 1)
        t = .12 + .52 * np.exp(-below / .17) * (.7 + .6 * facing) + .34 * (fold - .5) * np.exp(-below / .5) + .035 * silk
        t = np.clip(t, 0, 1)[..., None]
        sheet = linear(deep) * (1 - t) + linear(lit) * t
        a = (step(-soft - pixel, soft + pixel, d) * (.84 + .03 * i))[..., None]
        image = image * (1 - a) + sheet * a
        if i > 1:                                               # the lit edge: a thin line and a little bloom inside
            across = np.abs(d - .0012) / np.sqrt(1 + slope ** 2)
            line = np.exp(-across / (.0011 + soft * .35)) + .16 * np.exp(-below / .018) * (d > 0)
            image += linear(look['rim'][0]) * (line * look['rim'][1] * (.3 + .7 * step(.05, 1.5, x)))[..., None]

    image = image / (1 + np.maximum(image - .85, 0))            # roll off highlights instead of clipping them
    image = np.clip(image, 0, 1) ** (1 / 2.2)
    image += np.random.default_rng(1).normal(0, .0028, image.shape[:2])[..., None]   # grain, against banding
    return Image.fromarray((np.clip(image, 0, 1) * 255 + .5).astype(np.uint8))


def main():
    if sys.argv[1:2] == ['--preview']:
        for look in LOOK:
            draw(look, int(sys.argv[3]) if len(sys.argv) > 3 else 1600).save(Path(sys.argv[2]) / f'{look}.png')
        return
    for look in LOOK:
        picture = draw(look, SIZE)
        folder = 'images_dark' if look == 'Dark' else 'images'
        for target in (f'wallpapers/GoldenGate/contents/{folder}/3840x2160.jpeg',
                       f'wallpapers/GoldenGate-{look}/contents/images/3840x2160.jpeg',
                       f'plasma/look-and-feel/org.goldengate.GoldenGate-{look}/contents/splash/images/background.jpeg',
                       f'sddm/images/Background-{look}.jpeg'):
            picture.save(ROOT / target, quality=92, subsampling=0, optimize=True)
            print(target)


if __name__ == '__main__':
    main()
