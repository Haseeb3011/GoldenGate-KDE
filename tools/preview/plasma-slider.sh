#!/bin/bash
# plasma-slider.sh <Dark|Light> <out.png> [r,g,b]   (run through env.sh; build widgets-test first)
# Draws Plasma components sliders in the Plasma style of this working tree, one of them really held down, and the
# volume slider's level meter. With an accent, colours are set the way KDE does: the selection colour is the accent
# mixed with the background, so a test without an accent hides mix-ups between the two.
V=$1; OUT=$2; C=$HOME/.config; D=$HOME/.local/share/plasma/desktoptheme; REPO="$(cd "$TOOLS/../.." && pwd)"; mkdir -p "$C" "$D"
rm -rf "$D/GoldenGate-$V"; cp -r "$REPO/plasma/desktoptheme/GoldenGate-$V" "$D/"
python3 - "$REPO/color-schemes/GoldenGate$V.colors" "$3" > "$C/kdeglobals" <<'PY'
import re, sys
text = open(sys.argv[1]).read()
if sys.argv[2]:
    accent = [int(c) for c in sys.argv[2].split(',')]
    text = re.sub(r'(?m)^(Decoration(?:Focus|Hover))=.*', lambda m: f'{m[1]}={sys.argv[2]}', text)
    bg = [int(c) for c in re.search(r'\[Colors:Window\][^\[]*?BackgroundNormal=([\d,]+)', text)[1].split(',')]
    mixed = ','.join(str(round(.7 * a + .3 * b)) for a, b in zip(accent, bg))
    text = re.sub(r'(\[Colors:Selection\][^\[]*?BackgroundNormal=)[\d,]+', lambda m: m[1] + mixed, text)
print(text)
PY
printf '[Theme]\nname=GoldenGate-%s\n' "$V" > "$C/plasmarc"
rm -rf "$HOME"/.cache/plasma* "$HOME"/.cache/ksvg*; S=ggp-$V; rm -f "$XDG_RUNTIME_DIR/$S"*
kwin_wayland --virtual --width 1600 --height 900 --no-lockscreen --socket "$S" > "$OUT.kwin.log" 2>&1 & KW=$!
until [ -S "$XDG_RUNTIME_DIR/$S" ]; do kill -0 $KW || exit 1; sleep .05; done
cd "$HOME"                                  # Plasma themes are also looked up below the current folder (DEV-04)
WAYLAND_DISPLAY=$S QT_QPA_PLATFORM=wayland QT_SCALE_FACTOR=3 QT_FORCE_STDERR_LOGGING=1 \
  timeout 60 "$PREV/bin/plasma-slider" "$TOOLS/plasma-slider.qml" "$OUT" > "$OUT.log" 2>&1; CODE=$?
kill $KW; exit $CODE
