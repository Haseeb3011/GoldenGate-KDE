#!/bin/bash
# apply-roundtrip.sh <case> [repo]   (run through env.sh, with a fresh GG_SCRATCH for each case)
# Installs with --extras --apply twice, uninstalls, and compares every setting with the start.
# Cases: own    the user's own settings on top of Breeze Dark   -> IDENTICAL
#        plain  Breeze Dark as it comes                         -> IDENTICAL
#        auto   automatic light and dark mode                   -> IDENTICAL
#        later  the user changes icons and colours afterwards   -> only those changes are left
#        other  the user picks another global theme afterwards  -> that one stays
#        already  GoldenGate was selected by hand before        -> a note, nothing is guessed
#        fresh  a new account                                   -> only Plasma's own two [KDE] lines
# every setting as "file [group] line", so that order and blank lines do not matter
snap() { python3 -I - "$1" <<'PY' | sort
import sys,os
r=sys.argv[1]
for d,_,fs in os.walk(r):
    for f in sorted(fs):
        p=os.path.join(d,f); n=os.path.relpath(p,r)
        if n.startswith('dconf/') or n.endswith('windecopresetsrc'): continue
        g=''; lines=open(p,errors='replace').read().split('\n'); print(n,'(file)')
        for l in lines:
            if l.startswith('['): g=l
            elif l.strip(): print(n,g,l)
PY
}
export QT_QPA_PLATFORM=offscreen XDG_CONFIG_DIRS="$HOME/.config/kdedefaults:/etc/xdg"; K=$1; cd "${2:-$TOOLS/../..}" || exit 9; C=$HOME/.config
w() { kwriteconfig6 --file "$1" --group "$2" --key "$3" "$4"; }
if [ $K != fresh ]; then
  plasma-apply-lookandfeel -a org.kde.breezedark.desktop >/dev/null 2>&1
  w kdeglobals Icons Theme Adwaita; w kcminputrc Mouse cursorTheme Adwaita; w kcminputrc Mouse cursorSize 32; w kwinrc Plugins blurEnabled true
  w kdeglobals General accentColorFromWallpaper false
fi
case $K in own|later|other)
  plasma-apply-colorscheme BreezeClassic >/dev/null 2>&1; w kdeglobals General AccentColor 200,30,30
  w plasmarc Theme name breeze-light; w kdeglobals KDE widgetStyle Fusion; w ksplashrc KSplash Theme None; w kwinrc org.kde.kdecoration2 theme Breeze; w kwinrc org.kde.kdecoration2 library org.kde.breeze; w kwinrc org.kde.kdecoration2 ButtonsOnLeft XIA; w kwinrc org.kde.kdecoration2 ButtonsOnRight '';;
 auto) w kdeglobals KDE AutomaticLookAndFeel true;;
 already) ./install.sh >/dev/null 2>&1; plasma-apply-lookandfeel -a org.goldengate.GoldenGate-Dark >/dev/null 2>&1;;
esac
mkdir -p "$C"; snap "$C" > "$PREV/a"
state() { echo "[$1] laf=$(kreadconfig6 --file kdeglobals --group KDE --key LookAndFeelPackage) scheme=$(kreadconfig6 --file kdeglobals --group General --key ColorScheme) style=$(kreadconfig6 --file kdeglobals --group KDE --key widgetStyle) plasma=$(kreadconfig6 --file plasmarc --group Theme --key name) deco=$(kreadconfig6 --file kwinrc --group org.kde.kdecoration2 --key theme) icons=$(kreadconfig6 --file kdeglobals --group Icons --key Theme) cursor=$(kreadconfig6 --file kcminputrc --group Mouse --key cursorTheme) auto=$(kreadconfig6 --file kdeglobals --group KDE --key AutomaticLookAndFeel)/$(kreadconfig6 --file kdeglobals --group KDE --key DefaultLightLookAndFeel) accent=$(kreadconfig6 --file kdeglobals --group General --key AccentColor) gtk=$(ls ~/.local/share/themes 2>/dev/null | wc -l)"; }
state before
./install.sh --extras --apply 2>&1 | grep -iE 'select|global|warn|error|could not'; state installed
cp -r "$C/goldengate/look" "$PREV/look1" 2>/dev/null; ./install.sh --extras --apply 2>&1 | grep -iE 'already|warn'; diff -r "$PREV/look1" "$C/goldengate/look" 2>&1 | head -3
case $K in later) w kdeglobals Icons Theme hicolor; plasma-apply-colorscheme BreezeDark >/dev/null 2>&1; w kwinrc Plugins wobblywindowsEnabled true; state user-changed;;
 other) plasma-apply-lookandfeel -a org.kde.breeze.desktop >/dev/null 2>&1; state user-changed;; esac
./uninstall.sh 2>&1 | grep -v '^Uninstall'; state removed
snap "$C" > "$PREV/b"; diff "$PREV/a" "$PREV/b" && echo "IDENTICAL"
find "$HOME" -iname '*goldengate*' | head; grep -rl -i goldengate "$C" | grep -v dconf
