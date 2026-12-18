# popups.py ready <shot> <previous shot> | check <shot> <colour> <Dark|Light>    (used by popups.sh)
import sys
from PIL import Image, ImageChops

try:
    shot = Image.open(sys.argv[2]).convert('RGB')
    other = Image.open(sys.argv[3]).convert('RGB') if sys.argv[1] == 'ready' else Image.new('RGB', shot.size, sys.argv[3])
except OSError:
    sys.exit(1)
areas = {'menu': (30, 20, 270, 290), 'tooltip': (290, 20, 550, 290)}      # where widgets-test puts them
# pixels from the left side: past shadow and edge, across the line between frame and middle, before the text
columns = {'menu': range(10, 17), 'tooltip': range(6, 14 if sys.argv[-1] == 'Light' else 11)}
if sys.argv[1] == 'ready':
    shown = all(len(set(shot.crop(a).getdata())) > 60 for a in areas.values())
    sys.exit(0 if shown and not ImageChops.difference(shot, other).getbbox() else 1)
bad = 0
for name, a in areas.items():
    part = shot.crop(a)
    left, top, right, bottom = ImageChops.difference(part, other.crop(a)).getbbox()
    rows = [[part.getpixel((left + x, y)) for x in columns[name]] for y in range(top + 16, bottom - 16)]
    # some rows hit a separator or an icon; the quietest one must be a single colour
    best = min(rows, key=lambda r: sum(max(c[i] for c in r) - min(c[i] for c in r) for i in range(3)))
    off = max(max(c[i] for c in best) - min(c[i] for c in best) for i in range(3))
    print(f'{name}: frame #%02x%02x%02x, middle #%02x%02x%02x, {"ok" if off <= 2 else "DIFFERENT"}' % (best[0] + best[-1]))
    bad |= off > 2
sys.exit(bad)
