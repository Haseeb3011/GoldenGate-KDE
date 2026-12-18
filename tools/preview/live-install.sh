#!/bin/bash
# live-install.sh <Dark|Light> <outprefix> [repo]   (run through env.sh, with a fresh GG_SCRATCH)
# Installs and uninstalls on a running desktop that starts as Breeze, with an open window. Writes
# <outprefix>-0-before.png, -1-installed.png and -2-removed.png: the last must look like the first.
V=$1; OUT=$2; SRC=${3:-$TOOLS/../..}; H=$HOME; C=$H/.config; mkdir -p $C; cd $H
export XDG_CONFIG_DIRS="$C/kdedefaults:/etc/xdg" QT_QPA_PLATFORM=offscreen
D=$([ $V = Dark ] && echo dark)
plasma-apply-lookandfeel -a org.kde.breeze$D.desktop >/dev/null 2>&1
kwriteconfig6 --file kdeglobals --group KDE --key AnimationDurationFactor 0; kwriteconfig6 --file kscreenlockerrc --group Daemon --key Autolock false
kwriteconfig6 --file kcminputrc --group Mouse --key cursorTheme breeze_cursors
shot(){ spectacle -b -n -f -o "$1" >/dev/null 2>&1; }
K=0; settle(){ local p=none ok=0 i; for i in $(seq 40); do K=$((K+1)); shot $OUT-w$K.png; if python3 - $OUT-w$K.png $p <<'P'
import sys
from PIL import Image, ImageChops
try: a,b=(Image.open(p).convert('RGB').resize((960,540)) for p in sys.argv[1:3])
except Exception: sys.exit(2)
sys.exit(0 if sum(ImageChops.difference(a,b).convert('L').histogram()[9:])<=100 else 1)
P
then ok=$((ok+1)); else ok=0; fi; p=$OUT-w$K.png; [ $ok = 3 ] && break; done; cp $p $OUT-$1.png; rm -f $OUT-w*.png; [ $ok = 3 ] || echo "$1 did not settle"; }
export QT_QPA_PLATFORM=wayland; unset DISPLAY
kwin_wayland --virtual --width 1920 --height 1080 --no-lockscreen --socket pv > $OUT.kwin.log 2>&1 & KW=$!
for i in $(seq 100); do [ -S $XDG_RUNTIME_DIR/pv ] && break; sleep .1; done
export WAYLAND_DISPLAY=pv; dbus-update-activation-environment WAYLAND_DISPLAY QT_QPA_PLATFORM XDG_CURRENT_DESKTOP KDE_FULL_SESSION XDG_CONFIG_DIRS >/dev/null 2>&1
plasmashell > $OUT.plasma.log 2>&1 & PS=$!
for i in $(seq 150); do qdbus6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript "print(panels().length)" 2>/dev/null | grep -q "[1-9]" && break; sleep .2; done
kcalc >/dev/null 2>&1 & A=$!
settle 0-before
(cd "$SRC" && ./install.sh --extras --apply) 2>&1 | grep -vE 'icon theme|cursor theme|dbus-daemon'
st(){ echo "[$1] $(kreadconfig6 --file kwinrc --group org.kde.kdecoration2 --key library) $(kreadconfig6 --file kwinrc --group org.kde.kdecoration2 --key theme) $(kreadconfig6 --file plasmarc --group Theme --key name)"; }
st installed; settle 1-installed
(cd "$SRC" && ./uninstall.sh) 2>&1 | grep -v dbus-daemon; st removed; settle 2-removed
kill $A $PS; sleep .5; kill $KW; wait 2>/dev/null; echo DONE
