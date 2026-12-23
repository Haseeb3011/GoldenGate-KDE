#!/bin/bash
# render.sh <Dark|Light> <outprefix> [full|pages|panels|tray]   (run through env.sh, see tools/preview/README.md)
V=$1; OUT=$2; MODE=${3:-full}; S=$PREV; H=$HOME; C=$H/.config
D=$([ $V = Dark ] && echo dark || echo "")
cd "$H" || exit 1
rm -rf $H/.cache $C/plasma-org.kde.plasma.desktop-appletsrc $C/plasmashellrc $C/dolphinrc $C/systemsettingsrc
mkdir -p $C/Kvantum
printf '[General]\nColorScheme=GoldenGate%s\n\n[Icons]\nTheme=%s\n\n[KDE]\nLookAndFeelPackage=org.goldengate.GoldenGate-%s\nwidgetStyle=kvantum%s\nAnimationDurationFactor=0\n' $V "${ICONS:-breeze${D:+-dark}}" $V "${D:+-dark}" > $C/kdeglobals
printf '[Theme]\nname=GoldenGate-%s\n' $V > $C/plasmarc
printf '[General]\ntheme=GoldenGate%s\n' $([ $V = Dark ] && echo Dark) > $C/Kvantum/kvantum.kvconfig
printf '[Daemon]\nAutolock=false\nLockOnResume=false\n' > $C/kscreenlockerrc
{ printf '[org.kde.kdecoration2]\nBorderSize=None\nBorderSizeAuto=false\nButtonsOnLeft=\nButtonsOnRight=IAX\nlibrary=org.kde.klassy\ntheme=Klassy\n\n'
  printf '[Plugins]\nblurEnabled=false\ncontrastEnabled=false\n'; cat "$TOOLS/blur.ini"; } > $C/kwinrc
# KWin writes the output file on its first start, and the scale below is set in it (DEV-14)
if [ ! -f "$C/kwinoutputconfig.json" ]; then
  QT_QPA_PLATFORM=wayland kwin_wayland --virtual --no-lockscreen --socket pv >/dev/null 2>&1 & KW=$!
  for i in $(seq 100); do [ -f "$C/kwinoutputconfig.json" ] && break; sleep 0.2; done
  sleep 1; kill $KW; wait $KW 2>/dev/null
fi
python3 - <<PY || exit 1
import json
f="$C/kwinoutputconfig.json"
d=json.load(open(f))
for b in d:
    if b["name"]=="outputs":
        for o in b["data"]:
            o["scale"]=2; o["mode"]["basic"].update(width=${OW:-3840},height=${OH:-2160})
json.dump(d,open(f,"w"),indent=4)
PY
export QT_QPA_PLATFORM=wayland; unset DISPLAY
[ -f $C/plasma-workspace/env/goldengate.sh ] && . $C/plasma-workspace/env/goldengate.sh
kwin_wayland --virtual --width ${OW:-3840} --height ${OH:-2160} --no-lockscreen --socket pv > $OUT.kwin.log 2>&1 & KW=$!
for i in $(seq 50); do [ -S $XDG_RUNTIME_DIR/pv ] && break; sleep 0.2; done
export WAYLAND_DISPLAY=pv; dbus-update-activation-environment WAYLAND_DISPLAY QT_QPA_PLATFORM XDG_CURRENT_DESKTOP KDE_FULL_SESSION
plasmashell > $OUT.plasma.log 2>&1 & PS=$!
sleep 8
plasma-apply-colorscheme BreezeClassic >/dev/null 2>&1; plasma-apply-colorscheme GoldenGate$V >/dev/null 2>&1; sleep 3
Q(){ qdbus6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript "$1" >/dev/null 2>&1; }
WP=$H/.local/share/wallpapers/GoldenGate-$V/contents/images/3840x2160.jpeg
Q "desktops().forEach(function(d){d.wallpaperPlugin='org.kde.image'; d.currentConfigGroup=['Wallpaper','org.kde.image','General']; d.writeConfig('Image','file://$WP'); d.reloadConfig();})"
Q 'panels().forEach(function(p){p.widgets().forEach(function(w){ if(w.type=="org.kde.plasma.icontasks"){ w.currentConfigGroup=["General"]; w.writeConfig("launchers",["applications:org.kde.dolphin.desktop","applications:brave-browser.desktop","applications:org.kde.kate.desktop","applications:org.kde.konsole.desktop","applications:org.kde.plasma-systemmonitor.desktop","applications:org.kde.kcalc.desktop","applications:org.kde.gwenview.desktop","applications:org.kde.haruna.desktop","applications:systemsettings.desktop","applications:org.kde.spectacle.desktop"]); w.reloadConfig(); }})})'
Q 'panels().forEach(function(p){p.widgets().forEach(function(w){ if(w.type=="org.kde.plasma.kickoff"){ w.currentConfigGroup=["General"]; w.writeConfig("icon","plasma-symbolic"); w.reloadConfig(); }})})'
sleep 3
case $MODE in
 tray)
  TID=$(qdbus6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript 'var out=""; panels().forEach(function(p){p.widgets().forEach(function(w){ out+=w.type+":"+w.id+";"; if(w.type=="org.kde.plasma.systemtray"){ w.globalShortcut="Meta+Ctrl+Alt+F10"; }})}); print(out)' 2>&1)
  echo "tray id=$TID" > $OUT.tid
  sleep 2; qdbus6 org.kde.kglobalaccel /component/plasmashell org.kde.kglobalaccel.Component.invokeShortcut "activate widget $(echo $TID | tr ";" "\n" | grep systemtray | head -1 | cut -d: -f2)" >/dev/null 2>&1; sleep 3
  spectacle -b -n -f -o $OUT-tray.png >/dev/null 2>&1 ;;
 panels)
  for i in 0 1; do
    Q "var p=panels()[$i]; print(p.location); p.showConfigurationInterface()"
    sleep 4; spectacle -b -n -f -o $OUT-panel$i.png >/dev/null 2>&1
    Q "panels()[$i].hiding='none'" ; qdbus6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript "editMode=false" >/dev/null 2>&1; sleep 2
  done ;;
 pages)
  for pg in $PAGES; do systemsettings $pg >/dev/null 2>&1 & SP=$!; sleep 7; spectacle -b -n -a -o $OUT-$pg.png >/dev/null 2>&1; kill $SP; sleep 1; done ;;
 menu)
  # a right-click style menu and a tooltip next to the dock, to compare tint and blur
  "$PREV/bin/widgets-test" menu >/dev/null 2>&1 & WT=$!
  sleep 4; spectacle -b -n -f -o $OUT-menu.png >/dev/null 2>&1; kill $WT
  "$PREV/bin/widgets-test" tip >/dev/null 2>&1 & WT=$!
  sleep 4; spectacle -b -n -f -o $OUT-tip.png >/dev/null 2>&1; kill $WT ;;
 full)
  dolphin --new-window $H >/dev/null 2>&1 & sleep 3
  systemsettings ${PAGE:-kcm_mouse} >/dev/null 2>&1 & sleep 7
  qdbus6 org.kde.KWin /Scripting org.kde.kwin.Scripting.loadScript "$TOOLS/${PLACE:-place}.js" place >/dev/null; qdbus6 org.kde.KWin /Scripting/Script0 org.kde.kwin.Script.run >/dev/null 2>&1
  sleep 3; spectacle -b -n -f -o $OUT-full.png >/dev/null 2>&1 ;;
esac
kill $PS; sleep 1; kill $KW; wait 2>/dev/null
