#!/bin/bash
V=$1; OUT=$2; cd $HOME; C=$HOME/.config
mkdir -p $C
printf '[KDE]\nLookAndFeelPackage=org.goldengate.GoldenGate-%s\n' $V > $C/kdeglobals
export QT_QPA_PLATFORM=wayland; unset DISPLAY
kwin_wayland --virtual --width 1376 --height 840 --no-lockscreen --socket pv > $OUT.kwin.log 2>&1 & KW=$!
for i in $(seq 50); do [ -S $XDG_RUNTIME_DIR/pv ] && break; sleep 0.2; done
export WAYLAND_DISPLAY=pv
ksplashqml --test org.goldengate.GoldenGate-$V > $OUT.ks.log 2>&1 & KS=$!
for t in 1 3 5 7; do sleep 2; spectacle -b -n -f -o $OUT-$t.png >/dev/null 2>&1; done
kill $KS $KW 2>/dev/null; wait 2>/dev/null
