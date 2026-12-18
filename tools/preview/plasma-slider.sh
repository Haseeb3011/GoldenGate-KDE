#!/bin/bash
# plasma-slider.sh <Dark|Light> <out.png>   (run through env.sh; build widgets-test first)
# Draws Plasma components sliders in the installed Plasma style, one of them really held down.
V=$1; OUT=$2; C=$HOME/.config; mkdir -p "$C"
printf '[General]\nColorScheme=GoldenGate%s\n[KDE]\nwidgetStyle=kvantum%s\n' "$V" "$([ "$V" = Dark ] && echo -dark)" > "$C/kdeglobals"
cat "$HOME/.local/share/color-schemes/GoldenGate$V.colors" >> "$C/kdeglobals"
printf '[Theme]\nname=GoldenGate-%s\n' "$V" > "$C/plasmarc"
rm -rf "$HOME"/.cache/plasma* "$HOME"/.cache/ksvg*; S=ggp-$V; rm -f "$XDG_RUNTIME_DIR/$S"*
kwin_wayland --virtual --width 1600 --height 900 --no-lockscreen --socket "$S" > "$OUT.kwin.log" 2>&1 & KW=$!
until [ -S "$XDG_RUNTIME_DIR/$S" ]; do kill -0 $KW || exit 1; sleep .05; done
cd "$HOME"                                  # Plasma themes are also looked up below the current folder (DEV-04)
WAYLAND_DISPLAY=$S QT_QPA_PLATFORM=wayland QT_SCALE_FACTOR=3 QT_FORCE_STDERR_LOGGING=1 \
  timeout 60 "$PREV/bin/plasma-slider" "$TOOLS/plasma-slider.qml" "$OUT" > "$OUT.log" 2>&1; CODE=$?
kill $KW; exit $CODE
