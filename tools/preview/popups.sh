#!/bin/bash
# popups.sh <Dark|Light> <out.png> [colour|image]   (run through env.sh; build widgets-test first)
# Shows a menu and a tooltip of this working tree as real windows and takes a screenshot. Over a plain colour
# (the default) it also checks that frame and middle have the same colour, and fails if they do not (GG-031).
V=$1; OUT=$2; REPO="$(cd "$TOOLS/../.." && pwd)"; C=$HOME/.config; BG=${3:-$([ "$V" = Dark ] && echo '#503060' || echo '#b0d0e8')}
mkdir -p "$C/Kvantum/GoldenGate"; cp "$REPO"/Kvantum/GoldenGate/* "$C/Kvantum/GoldenGate/"
printf '[General]\ntheme=GoldenGate\n' > "$C/Kvantum/kvantum.kvconfig"
{ printf '[KDE]\nwidgetStyle=kvantum%s\nAnimationDurationFactor=0\n' "$([ "$V" = Dark ] && echo -dark)"; cat "$REPO/color-schemes/GoldenGate$V.colors"; } > "$C/kdeglobals"
{ printf '[Plugins]\nblurEnabled=false\ncontrastEnabled=false\n'; cat "$TOOLS/blur.ini"; } > "$C/kwinrc"
S=ggm; rm -f "$XDG_RUNTIME_DIR/$S"*; export QT_QPA_PLATFORM=wayland
kwin_wayland --virtual --width 560 --height 300 --no-lockscreen --socket $S > "$OUT.kwin.log" 2>&1 & KW=$!
until [ -S "$XDG_RUNTIME_DIR/$S" ]; do kill -0 $KW || exit 1; sleep .05; done
export WAYLAND_DISPLAY=$S; dbus-update-activation-environment WAYLAND_DISPLAY QT_QPA_PLATFORM XDG_CURRENT_DESKTOP KDE_FULL_SESSION
QT_STYLE_OVERRIDE=kvantum$([ "$V" = Dark ] && echo -dark) "$PREV/bin/widgets-test" popups "$BG" > "$OUT.log" 2>&1 & WT=$!
CODE=1; rm -f "$OUT" "$OUT.last.png"
for i in $(seq 40); do                      # ready when both popups show and two screenshots are the same
  spectacle -b -n -f -o "$OUT" >/dev/null 2>&1
  python3 "$TOOLS/popups.py" ready "$OUT" "$OUT.last.png" && CODE=0 && break
  mv "$OUT" "$OUT.last.png" 2>/dev/null
done
rm -f "$OUT.last.png"; kill $WT $KW
[ $CODE = 0 ] || { echo "the popups did not show"; exit 1; }
case $BG in '#'*) python3 "$TOOLS/popups.py" check "$OUT" "$BG" "$V" ;; esac
