#!/bin/bash
# env.sh <command...>
# Runs a command inside a fully isolated session: its own HOME, runtime dir and D-Bus.
# Never run install.sh, klassy-settings, qdbus or systemctl with only a scratch HOME: they reach
# your real session bus and change your real settings. This is what keeps them away.
TOOLS="$(cd "$(dirname "$0")" && pwd)"
S="${GG_SCRATCH:-${TMPDIR:-/tmp}/goldengate-preview}"
H="$S/home"
mkdir -p "$H" "$S/run" "$S/out"; chmod 700 "$S/run"
exec env -i PATH="$PATH" HOME="$H" XDG_CONFIG_HOME="$H/.config" XDG_DATA_HOME="$H/.local/share" \
  XDG_CACHE_HOME="$H/.cache" XDG_STATE_HOME="$H/.local/state" XDG_RUNTIME_DIR="$S/run" \
  XDG_CURRENT_DESKTOP=KDE KDE_FULL_SESSION=true KDE_SESSION_VERSION=6 LANG=C.UTF-8 \
  QT_QPA_PLATFORM=wayland WAYLAND_DISPLAY=pv PREV="$S" TOOLS="$TOOLS" \
  PAGES="$PAGES" PAGE="$PAGE" OW="$OW" OH="$OH" PLACE="$PLACE" ICONS="$ICONS" \
  dbus-run-session -- "$@"
