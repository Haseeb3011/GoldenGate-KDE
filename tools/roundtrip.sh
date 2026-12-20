#!/usr/bin/env bash
# tools/roundtrip.sh <core|extras|only-extras> [install options]
#
# Install round trip: seeds realistic settings, installs twice, uninstalls, and checks that the settings are
# back as they were and nothing is left over. only-extras also runs "uninstall.sh --extras" in between.
#
# It installs and uninstalls for real, so it only runs in a throwaway session with an empty HOME:
#   GG_SCRATCH=/tmp/gg/rt tools/preview/env.sh tools/roundtrip.sh extras --apply
# (use a new GG_SCRATCH every time), or in a container with tools/distro-test.sh.
repo="$(cd "$(dirname "$0")/.." && pwd)"
mode="${1:-}"
case "${mode}" in core|extras|only-extras) shift ;; *) echo "Usage: $0 <core|extras|only-extras> [install options]"; exit 2 ;; esac

case "${XDG_RUNTIME_DIR:-}" in
  /run/user/*|"") echo "Refusing to run: this looks like your real session. Use tools/preview/env.sh."; exit 2 ;;
esac
if [[ -n "$(ls -A "${HOME}" 2>/dev/null)" ]]; then
  echo "Refusing to run: HOME (${HOME}) is not empty. Use a new GG_SCRATCH."; exit 2
fi

unset WAYLAND_DISPLAY DISPLAY
export QT_QPA_PLATFORM=offscreen
c="${XDG_CONFIG_HOME:-$HOME/.config}" d="${XDG_DATA_HOME:-$HOME/.local/share}"
mkdir -p "$c/Kvantum" "$c/klassy" "$c/gtk-3.0" "$c/gtk-4.0" "$d"
printf '[General]\ntheme=KvArc\n' > "$c/Kvantum/kvantum.kvconfig"
printf '[General]\naccentColorFromWallpaper=false\nColorScheme=BreezeDark\n\n[KDE]\nLookAndFeelPackage=org.kde.breezedark.desktop\n\n[Colors:Window]\nBackgroundNormal=32,35,38\n' > "$c/kdeglobals"
printf '[org.kde.kdecoration2]\nButtonsOnLeft=XIA\nButtonsOnRight=\nlibrary=org.kde.breeze\ntheme=Breeze\n' > "$c/kwinrc"
printf '[Global]\nMine=1\n' > "$c/klassy/klassyrc"
printf '[Settings]\ngtk-theme-name=Adwaita\ngtk-decoration-layout=close,minimize,maximize:\n' > "$c/gtk-3.0/settings.ini"
printf '/* mine */\n' > "$c/gtk-4.0/gtk.css"
orig="$(mktemp -d)"; cp -a "$c" "$orig/config"

fail=0
say() { echo "   $*"; }
bad() { echo "FAIL: $*"; fail=1; }
extra=()
[[ "$mode" != core ]] && extra=(--extras)
for n in 1 2; do
  bash "$repo/install.sh" ${extra[@]+"${extra[@]}"} "$@" > "$HOME/install$n.log" 2>&1 || bad "install $n exit $?"
done
sed 's/^/   | /' "$HOME/install1.log"
grep -E 'command not found|No such file|syntax error|Traceback|Error' "$HOME/install1.log" "$HOME/install2.log" && bad "errors in the install log"

say "look-and-feel: $(ls "$d/plasma/look-and-feel" | tr '\n' ' ')"
say "kvantum theme: $(sed -n 's/^theme=//p' "$c/Kvantum/kvantum.kvconfig")"
say "decoration: $(grep -E '^(library|theme)=' "$d/plasma/look-and-feel/org.goldengate.GoldenGate-Dark/contents/defaults" | tr '\n' ' ')"
say "global theme: $(sed -n 's/^LookAndFeelPackage=//p' "$c/kdeglobals")"
if [[ "$mode" != core ]]; then
  say "gtk themes: $(ls "$d/themes" 2>/dev/null | tr '\n' ' ')"
  say "sync units: $(ls "$c/systemd/user" 2>/dev/null | tr '\n' ' ') autostart: $(ls "$c/autostart" 2>/dev/null | tr '\n' ' ')"
  # the login hook, with the system's own sh, as Plasma sources it
  QT_FORCE_STDERR_LOGGING=1 sh -c '. "$1"; echo "   switches: style=${QT_QUICK_CONTROLS_STYLE:-off}"' sh "$c/plasma-workspace/env/goldengate.sh"
  say "switches check: $(head -n1 "$HOME/.local/state/goldengate/style-check" 2>/dev/null || echo 'not run (no qml tool)')"
  grep -qs '^broken' "$HOME/.local/state/goldengate/style-check" && bad "the Qt Quick style does not load"
  if [[ -f "$c/autostart/goldengate-sync.desktop" ]]; then
    # without systemd the watcher must carry a new accent into Kvantum, and end by itself
    before="$(cksum "$c/Kvantum/GoldenGate/GoldenGate.kvconfig")"
    "$HOME/.local/bin/goldengate-sync" --watch > "$HOME/watch.log" 2>&1 &
    watcher=$!; sleep 4
    kwriteconfig6 --file kdeglobals --group General --key AccentColor 200,60,60; sleep 8
    [[ "$before" != "$(cksum "$c/Kvantum/GoldenGate/GoldenGate.kvconfig")" ]] \
      && say "watcher: re-tinted Kvantum after an accent change" || bad "watcher did not re-tint"
    kill -0 "$watcher" 2>/dev/null || bad "watcher ended early: $(cat "$HOME/watch.log")"
    kwriteconfig6 --file kdeglobals --group General --key AccentColor --delete
  fi
fi

if [[ "$mode" == only-extras ]]; then
  bash "$repo/uninstall.sh" --extras > "$HOME/uninstall-extras.log" 2>&1 || bad "uninstall --extras exit $?"
  [[ -d "$d/plasma/look-and-feel/org.goldengate.GoldenGate-Dark" ]] || bad "theme gone after --extras"
  [[ -e "$HOME/.local/bin/goldengate-sync" ]] && bad "sync script left after --extras"
fi
bash "$repo/uninstall.sh" > "$HOME/uninstall.log" 2>&1 || bad "uninstall exit $?"
grep -E 'command not found|No such file|syntax error|Traceback|Error' "$HOME"/uninstall*.log && bad "errors in the uninstall log"
if [[ -n "${watcher:-}" ]]; then sleep 4; kill -0 "$watcher" 2>/dev/null && { bad "watcher still running"; kill "$watcher"; }; fi

# the settings the installer promises to restore (line order aside)
for f in Kvantum/kvantum.kvconfig kdeglobals kwinrc klassy/klassyrc gtk-3.0/settings.ini gtk-4.0/gtk.css; do
  was="$(sort "$orig/config/$f" | grep .)" now="$(sort "$c/$f" 2>/dev/null | grep .)"
  if [[ "$was" != "$now" ]]; then
    bad "differs: $f"
    echo "$now" | grep -vxF -f <(echo "$was") | sed 's/^/     now: /' | head -6
    echo "$was" | grep -vxF -f <(echo "$now") | sed 's/^/     was: /' | head -6
  fi
done
left="$(find "$d" "$c" "$HOME/.local" -iname '*goldengate*' 2>/dev/null | sort -u)"
[[ -n "$left" ]] && bad "left over: $left"
grep -rliI goldengate "$c" 2>/dev/null | head -5
rm -rf "${orig:?}"
[[ $fail == 0 ]] && echo "   result: ok" || echo "   result: FAILED"
exit "$fail"
