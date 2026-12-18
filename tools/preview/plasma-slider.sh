#!/bin/bash
# plasma-slider.sh <Dark|Light> <out.png>   (run through env.sh)
# Shows Plasma components sliders in the Plasma style and screenshots them.
V=$1; OUT=$2; C=$HOME/.config
printf '[General]\nColorScheme=GoldenGate%s\n[KDE]\nwidgetStyle=kvantum%s\n' "$V" "$([ "$V" = Dark ] && echo -dark)" > $C/kdeglobals
printf '[Theme]\nname=GoldenGate-%s\n' "$V" > $C/plasmarc
export QT_QPA_PLATFORM=wayland; unset DISPLAY
kwin_wayland --virtual --width 1200 --height 760 --no-lockscreen --socket pv > "$OUT.kwin.log" 2>&1 & KW=$!
for i in $(seq 50); do [ -S $XDG_RUNTIME_DIR/pv ] && break; sleep 0.2; done
export WAYLAND_DISPLAY=pv
plasma-apply-colorscheme GoldenGate$V >/dev/null 2>&1
cd "$HOME"; qml6 "$TOOLS/plasma-slider.qml" > "$OUT.qml.log" 2>&1 & QR=$!
sleep 6; spectacle -b -n -f -o "$OUT" >/dev/null 2>&1
kill $QR $KW 2>/dev/null; wait 2>/dev/null
