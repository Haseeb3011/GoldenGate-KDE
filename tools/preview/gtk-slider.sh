#!/bin/bash
# gtk-slider.sh <out prefix> [r,g,b]   (run through env.sh)
# Builds the GTK themes from this working tree with the given accent and draws GTK 3 and GTK 4 sliders:
# <prefix>-gtk4-Dark.png (all held at once) and <prefix>-gtk3-Dark-<index>.png (one held each), and Light.
OUT=$1; ACCENT=${2:-8,96,242}; REPO="$(cd "$TOOLS/../.." && pwd)"
cd "$HOME"; D=$HOME/.local/share/goldengate; mkdir -p "$D"; rm -rf "$D/gtk"; cp -r "$REPO/gtk" "$D/gtk"
python3 -B - "$REPO" "$ACCENT" <<'PY' || exit 1
import sys, importlib.machinery as m, importlib.util as u
l = m.SourceFileLoader('sync', sys.argv[1] + '/bin/goldengate-sync'); g = u.module_from_spec(u.spec_from_loader('sync', l)); l.exec_module(g)
sys.exit(0 if g.build_gtk(tuple(map(int, sys.argv[2].split(','))), False) else 'the GTK theme did not build')
PY
# an installed gtk.css in the scratch home would override GTK_THEME (DEV-15)
export XDG_CONFIG_HOME="$D/render-config"; rm -rf "$XDG_CONFIG_HOME"; mkdir -p "$XDG_CONFIG_HOME"
rm -f "$XDG_RUNTIME_DIR"/ggk*; kwin_wayland --virtual --width 1600 --height 900 --no-lockscreen --socket ggk > "$OUT-kwin.log" 2>&1 & KW=$!
until [ -S "$XDG_RUNTIME_DIR/ggk" ]; do kill -0 $KW || exit 1; sleep .05; done
export WAYLAND_DISPLAY=ggk GDK_BACKEND=wayland GSK_RENDERER=cairo; P=(); FAIL=0
for T in Dark Light; do
  GTK_THEME=GoldenGate-$T timeout 60 python3 "$TOOLS/gtk-slider.py" 4 "$OUT-gtk4-$T.png" 0 1 2 3 4 5 8 9 > "$OUT-gtk4-$T.log" 2>&1 & P+=($!)
  for i in 0 1 3 4 5 8 9; do
    GTK_THEME=GoldenGate-$T timeout 60 python3 "$TOOLS/gtk-slider.py" 3 "$OUT-gtk3-$T-$i.png" $i > "$OUT-gtk3-$T-$i.log" 2>&1 & P+=($!)
  done
done
for p in "${P[@]}"; do wait "$p" || FAIL=1; done
kill $KW; exit $FAIL
