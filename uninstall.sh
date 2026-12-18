#! /usr/bin/env bash

SRC_DIR="$(cd "$(dirname "$0")" && pwd)"

ROOT_UID=0

# Destination directory
if [[ "$UID" -eq "$ROOT_UID" ]]; then
  AURORAE_DIR="/usr/share/aurorae/themes"
  SCHEMES_DIR="/usr/share/color-schemes"
  PLASMA_DIR="/usr/share/plasma/desktoptheme"
  LAYOUT_DIR="/usr/share/plasma/layout-templates"
  LOOKFEEL_DIR="/usr/share/plasma/look-and-feel"
  KVANTUM_DIR="/usr/share/Kvantum"
  WALLPAPER_DIR="/usr/share/wallpapers"
else
  AURORAE_DIR="$HOME/.local/share/aurorae/themes"
  SCHEMES_DIR="$HOME/.local/share/color-schemes"
  PLASMA_DIR="$HOME/.local/share/plasma/desktoptheme"
  LAYOUT_DIR="$HOME/.local/share/plasma/layout-templates"
  LOOKFEEL_DIR="$HOME/.local/share/plasma/look-and-feel"
  KVANTUM_DIR="$HOME/.config/Kvantum"
  WALLPAPER_DIR="$HOME/.local/share/wallpapers"
fi

THEME_NAME=GoldenGate

COLOR_VARIANTS=('-Light' '-Dark')

uninstall() {
  local name=${1}
  local color=${2}
  local ELSE_COLOR=${color#-}

  for scale in '' '-1.25x' '-1.5x'; do
    [[ -d "${AURORAE_DIR}/${name}${color}${scale}" ]] && rm -rf "${AURORAE_DIR}/${name}${color}${scale}"
  done
  [[ -d "${PLASMA_DIR}/${name}${color}" ]] && rm -rf "${PLASMA_DIR}/${name}${color}"
  [[ -f "${SCHEMES_DIR}/${name}${ELSE_COLOR}.colors" ]] && rm -f "${SCHEMES_DIR}/${name}${ELSE_COLOR}.colors"
  [[ -d "${LOOKFEEL_DIR}/org.goldengate.${name}${color}" ]] && rm -rf "${LOOKFEEL_DIR}/org.goldengate.${name}${color}"
  [[ -d "${WALLPAPER_DIR}/${name}${color}" ]] && rm -rf "${WALLPAPER_DIR}/${name}${color}"
}

uninstall_shared() {
  local name=${1}

  [[ -d "${KVANTUM_DIR}/${name}" ]] && rm -rf "${KVANTUM_DIR}/${name}"
  [[ -d "${WALLPAPER_DIR}/${name}" ]] && rm -rf "${WALLPAPER_DIR}/${name}"
  [[ -d "${LAYOUT_DIR}/org.goldengate.desktop.Dock" ]] && rm -rf "${LAYOUT_DIR}/org.goldengate.desktop.Dock"
  [[ -d "${LAYOUT_DIR}/org.goldengate.desktop.Panel" ]] && rm -rf "${LAYOUT_DIR}/org.goldengate.desktop.Panel"

  # Remove the imported Klassy preset (your active klassyrc is left alone;
  # install.sh saved a copy as klassyrc.before-goldengate-* if it replaced it)
  local presets="${XDG_CONFIG_HOME:-$HOME/.config}/klassy/windecopresetsrc"
  if [[ "$UID" -ne "$ROOT_UID" && -f "${presets}" ]]; then
    awk -v grp="[Windeco Preset ${name}]" '
      /^\[/ { skip = ($0 == grp) }
      !skip
    ' "${presets}" > "${presets}.tmp" && mv "${presets}.tmp" "${presets}"
    [[ -s "${presets}" ]] || rm -f "${presets}"
  fi

  # Remove the opaque-title-bar exception install.sh added (same pattern as in install.sh).
  # Klassy stops reading exceptions at the first missing index, so an exception that is
  # not the last one is only disabled.
  local rc="${XDG_CONFIG_HOME:-$HOME/.config}/klassy/klassyrc" i=0 last=-1 ours=-1 key
  local pattern='(?i)(^|[ .])(kate|kwrite|kaffeine|kmplayer|subtitlecomposer|kdenlive|vlc|smplayer2?|avidemux[0-9a-z_]*|kamoso|qtcreator|virtualbox|trojita|dragon|digikam|lyx|qbittorrent)($| )'
  if [[ "$UID" -ne "$ROOT_UID" && -f "${rc}" ]] && command -v kwriteconfig6 >/dev/null 2>&1; then
    while grep -qF "[Windeco Exception ${i}]" "${rc}"; do
      [[ "$(kreadconfig6 --file "${rc}" --group "Windeco Exception ${i}" --key ExceptionWindowPropertyPattern)" == "${pattern}" ]] && ours=${i}
      last=${i}; i=$((i + 1))
    done
    if [[ "${ours}" -ge 0 && "${ours}" -eq "${last}" ]]; then
      for key in Enabled ExceptionWindowPropertyType ExceptionWindowPropertyPattern OpaqueTitleBar; do
        kwriteconfig6 --file "${rc}" --group "Windeco Exception ${ours}" --key "${key}" --delete
      done
    elif [[ "${ours}" -ge 0 ]]; then
      kwriteconfig6 --file "${rc}" --group "Windeco Exception ${ours}" --key Enabled false
    fi
  fi

  # Put back the Klassy settings from before the first install (install.sh keeps them once).
  # "-none" means there was no klassyrc then.
  local backup
  backup="$(compgen -G "${XDG_CONFIG_HOME:-$HOME/.config}/klassy/klassyrc.before-goldengate-*" | sort | head -n 1)"
  if [[ "$UID" -ne "$ROOT_UID" && -n "${backup}" ]]; then
    if [[ "${backup}" == *-none ]]; then
      rm -f "${rc}"
    else
      cp "${backup}" "${rc}"
    fi
    rm -f "${backup}"
  fi
}

# Value of a setting install.sh saved before it changed it. Prints nothing if it was not saved.
saved_value() { sed -n "s/^${2}=//p" "${1}" 2>/dev/null | head -n 1; }
was_saved() { grep -qs "^${2}=" "${1}"; }

# Take back only the folder access install.sh gave to Flatpak apps. The file is edited because
# "flatpak override" can refuse a folder but not forget it.
remove_flatpak_access() {
  local data="${1}" saved="${2}" line app entry file
  [[ -f "${saved}" ]] || return 0
  while IFS= read -r line; do
    app="${line%%=*}"; app="${app#flatpak.}"
    file="${data}/flatpak/overrides/${app}"
    [[ -f "${file}" ]] || continue
    for entry in ${line#*=}; do
      sed -i -E "/^filesystems=/s#(=|;)${entry}(;|\$)#\1#" "${file}"
    done
    sed -i '/^filesystems=$/d' "${file}"
    # nothing but an empty [Context] left: install.sh created the file
    grep -qvE '^(\[Context\])?$' "${file}" || rm -f "${file}"
  done < <(grep '^flatpak\.' "${saved}")
  # a later install starts from the settings at that time
  sed -i '/^flatpak\./d' "${saved}"
}

# Undo the extras (install.sh --extras): the accent sync, the GTK theme, the Qt Quick switches.
uninstall_extras() {
  local config="${XDG_CONFIG_HOME:-$HOME/.config}"
  local data="${XDG_DATA_HOME:-$HOME/.local/share}"
  local state="${XDG_STATE_HOME:-$HOME/.local/state}"
  local saved="${config}/goldengate/previous"
  [[ "$UID" -eq "$ROOT_UID" ]] && return

  systemctl --user disable --now goldengate-sync.path >/dev/null 2>&1
  rm -f "${config}/systemd/user/goldengate-sync.path" "${config}/systemd/user/goldengate-sync.service"
  systemctl --user daemon-reload >/dev/null 2>&1

  rm -f "${config}/plasma-workspace/env/goldengate.sh" "$HOME/.local/bin/goldengate-sync"
  rmdir "${config}/systemd/user" "${config}/systemd" "${config}/plasma-workspace/env" "${config}/plasma-workspace" 2>/dev/null

  if command -v kwriteconfig6 >/dev/null 2>&1 && was_saved "${saved}" accentFromWallpaper; then
    local prev_accent
    prev_accent="$(saved_value "${saved}" accentFromWallpaper)"
    if [[ -n "${prev_accent}" ]]; then
      kwriteconfig6 --file kdeglobals --group General --key accentColorFromWallpaper --type bool "${prev_accent}"
    else
      kwriteconfig6 --file kdeglobals --group General --key accentColorFromWallpaper --delete
    fi
  fi

  if [[ -f "${config}/gtk-4.0/gtk.css" ]]; then
    sed -i "/^@import 'goldengate.css';$/d" "${config}/gtk-4.0/gtk.css"
    [[ -s "${config}/gtk-4.0/gtk.css" ]] || rm -f "${config}/gtk-4.0/gtk.css"
  fi
  rm -f "${config}/gtk-4.0/goldengate.css"

  if grep -q "^gtk-theme-name=${THEME_NAME}-" "${config}/gtk-3.0/settings.ini" 2>/dev/null; then
    local prev_gtk qdbus
    prev_gtk="$(saved_value "${saved}" gtk)"
    [[ -z "${prev_gtk}" || "${prev_gtk}" == "${THEME_NAME}-"* ]] && prev_gtk="Breeze"
    qdbus="$(command -v qdbus6 || command -v qdbus)"
    [[ -n "${qdbus}" ]] && "${qdbus}" org.kde.GtkConfig /GtkConfig org.kde.GtkConfig.setGtkTheme "${prev_gtk}" >/dev/null 2>&1
  fi

  remove_flatpak_access "${data}" "${saved}"

  # Kvantum was re-tinted to the accent; put the original blue back (a full uninstall removes it anyway)
  if [[ -d "${KVANTUM_DIR}/${THEME_NAME}" && -d "${SRC_DIR}/Kvantum/${THEME_NAME}" ]]; then
    cp -r "${SRC_DIR}/Kvantum/${THEME_NAME}/." "${KVANTUM_DIR}/${THEME_NAME}/"
  fi

  rm -rf "${data}/goldengate" "${data}/themes/${THEME_NAME}-Light" "${data}/themes/${THEME_NAME}-Dark" \
         "${config}/goldengate/sync.conf" "${state}/goldengate"
}

# Undo what install.sh set up in the user's own configuration, outside the theme folders.
uninstall_core_config() {
  local config="${XDG_CONFIG_HOME:-$HOME/.config}"
  local saved="${config}/goldengate/previous"
  [[ "$UID" -eq "$ROOT_UID" ]] && return

  if command -v kwriteconfig6 >/dev/null 2>&1; then
    local kv="${config}/Kvantum/kvantum.kvconfig" prev_kvantum
    prev_kvantum="$(saved_value "${saved}" kvantum)"
    if [[ "$(kreadconfig6 --file "${kv}" --group General --key theme)" == "${THEME_NAME}" ]]; then
      if [[ -n "${prev_kvantum}" && "${prev_kvantum}" != "${THEME_NAME}" ]]; then
        kwriteconfig6 --file "${kv}" --group General --key theme "${prev_kvantum}"
      else
        kwriteconfig6 --file "${kv}" --group General --key theme --delete
      fi
    fi
    # leave no empty file behind where install.sh created the setting
    [[ -f "${kv}" && ! -s "${kv}" ]] && rm -f "${kv}"

    # window buttons and borders as KWin had them (an empty value is a real value)
    local key val
    for key in ButtonsOnLeft ButtonsOnRight BorderSize BorderSizeAuto; do
      was_saved "${saved}" "kwin.${key}" || continue
      val="$(saved_value "${saved}" "kwin.${key}")"
      if [[ "${val}" == unset ]]; then
        kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key "${key}" --delete
      else
        kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key "${key}" "${val}"
      fi
    done
  fi

  # window button layout for Chromium browsers, and for GTK apps (each file as it was)
  local prev_buttons ver val
  prev_buttons="$(saved_value "${saved}" buttonlayout)"
  if [[ -n "${prev_buttons}" ]] && command -v gsettings >/dev/null 2>&1; then
    gsettings set org.gnome.desktop.wm.preferences button-layout "${prev_buttons}" >/dev/null 2>&1
  fi
  for ver in 3.0 4.0; do
    [[ -f "${config}/gtk-${ver}/settings.ini" ]] || continue
    if was_saved "${saved}" "gtkbuttons${ver}"; then
      val="$(saved_value "${saved}" "gtkbuttons${ver}")"
      if [[ "${val}" == unset ]]; then
        kwriteconfig6 --file "${config}/gtk-${ver}/settings.ini" --group Settings --key gtk-decoration-layout --delete
      else
        kwriteconfig6 --file "${config}/gtk-${ver}/settings.ini" --group Settings --key gtk-decoration-layout "${val}"
      fi
    elif [[ -n "${prev_buttons}" ]]; then
      kwriteconfig6 --file "${config}/gtk-${ver}/settings.ini" --group Settings --key gtk-decoration-layout "${prev_buttons}"
    fi
  done

  rm -rf "${config}/goldengate"

  # let a running KWin read the restored window decoration settings
  local q
  q="$(command -v qdbus6 || command -v qdbus)"
  [[ -n "${q}" ]] && "${q}" org.kde.KWin /KWin reconfigure >/dev/null 2>&1
}

usage() {
  cat << EOF
Usage: $0 [--extras]

  (no option)   Remove GoldenGate completely and put back what install.sh changed
  --extras      Remove only the extras (accent sync, GTK theme, Qt Quick switches)
EOF
}

case "${1:-}" in
  "") ;;
  --extras) extras_only="true" ;;
  -h|--help) usage; exit 0 ;;
  *) echo "ERROR: Unrecognized option '${1}'."; usage; exit 1 ;;
esac

if [[ "${extras_only}" == "true" ]]; then
  echo "Removing the GoldenGate extras..."
  uninstall_extras
  echo "Uninstall finished..."
  exit 0
fi

echo "Uninstalling '${THEME_NAME} kde themes'..."

# the extras first: they need the saved settings that uninstall_core_config deletes
uninstall_extras
for color in "${colors[@]:-${COLOR_VARIANTS[@]}}"; do
  uninstall "${name:-${THEME_NAME}}" "${color}"
done
uninstall_shared "${name:-${THEME_NAME}}"
if [[ "${name:-${THEME_NAME}}" == "${THEME_NAME}" && ${#colors[@]} -eq 0 ]]; then
  uninstall_core_config
fi

echo "Uninstall finished..."
