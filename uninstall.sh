#! /usr/bin/env bash

SRC_DIR="$(cd "$(dirname "$0")" && pwd)"

ROOT_UID=0

# Where the theme folders are: in the user's data and config folders, or in /usr/share for root.
set_dirs() {
  local data="${1}" config="${2}"
  AURORAE_DIR="${data}/aurorae/themes"
  SCHEMES_DIR="${data}/color-schemes"
  PLASMA_DIR="${data}/plasma/desktoptheme"
  LAYOUT_DIR="${data}/plasma/layout-templates"
  LOOKFEEL_DIR="${data}/plasma/look-and-feel"
  KVANTUM_DIR="${config}/Kvantum"
  WALLPAPER_DIR="${data}/wallpapers"
}

if [[ "$UID" -eq "$ROOT_UID" ]]; then
  set_dirs /usr/share /usr/share
else
  set_dirs "${XDG_DATA_HOME:-$HOME/.local/share}" "${XDG_CONFIG_HOME:-$HOME/.config}"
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

# The value in the user's own file: "=value", or "-" if it is not in there (as in install.sh).
own_value() {
  [[ -f "${1}" ]] || { echo "-"; return; }
  awk -v g="[${2}]" -v k="${3}=" '
    /^\[/ { ours = ($0 == g) }
    ours && index($0, k) == 1 { print "=" substr($0, length(k) + 1); found = 1; exit }
    END { if (!found) print "-" }' "${1}"
}

# Put a value from own_value back into a settings file. Not with kwriteconfig6: where the system or the
# global theme has a default, "--delete" leaves a mark that hides it, and an equal value is not written.
edit_value() {
  local file="${1}" group="${2}" key="${3}" state="${4}" text
  text="$(awk -v g="[${group}]" -v k="${key}" -v line="${key}${state}" -v keep="${state%%=*}" '
    /^\[/ { ours = ($0 == g) }
    ours && (index($0, k "=") == 1 || $0 == k "[$d]") { next }
    { print }
    ours && $0 == g && keep == "" && !done { print line; done = 1 }
    END { if (keep == "" && !done) print "\n" g "\n" line }' "${file}")" || return
  printf '%s\n' "${text}" > "${file}"
}

# Swap a finished file in with one move, so that Plasma never reads half of it.
swap_in() {
  local new="${1}" target="${2}" part
  target="$(readlink -f "${target}")"
  [[ -f "${target}" && "$(cat "${new}")" == "$(cat "${target}")" ]] && return
  part="$(mktemp "${target}.XXXXXX")" || return
  [[ -f "${target}" ]] && cp -p "${target}" "${part}"
  cat "${new}" > "${part}" && mv -f "${part}" "${target}"
}

# A method call on the session bus: dbus_call service path method [string:value]. With dbus-send, or one
# of the names distributions give qdbus.
dbus_call() {
  local tool
  if command -v dbus-send >/dev/null 2>&1; then
    dbus-send --session --print-reply --dest="${1}" "${2}" "${3}" ${4+"${4}"} >/dev/null 2>&1
    return
  fi
  tool="$(command -v qdbus6 || command -v qdbus-qt6 || command -v qdbus)" || return
  "${tool}" "${1}" "${2}" "${3}" ${4+"${4#string:}"} >/dev/null 2>&1
}

plasma_tool() {
  if [[ -z "${WAYLAND_DISPLAY:-}${DISPLAY:-}" ]]; then
    QT_QPA_PLATFORM=offscreen "$@" >/dev/null 2>&1 </dev/null
  else
    "$@" >/dev/null 2>&1 </dev/null
  fi
}

# Undo "install.sh --apply": the previous global theme, and the user's own settings on top of it.
# Runs while the theme is still installed, so the desktop is never without one.
restore_look() {
  local config="${XDG_CONFIG_HOME:-$HOME/.config}"
  local look="${config}/goldengate/look"
  local globals="${config}/kdeglobals" line file group key was now after scheme prev f tmp
  local -a final=()
  [[ "$UID" -eq "$ROOT_UID" ]] && return
  command -v kwriteconfig6 >/dev/null 2>&1 || return
  # the user has chosen another global theme since: leave it alone
  [[ "$(own_value "${globals}" KDE LookAndFeelPackage)" == "=org.goldengate."* ]] || return
  if [[ ! -f "${look}/before" ]]; then
    echo "Note: GoldenGate is still your selected global theme. Choose another one in System Settings > Colors & Themes."
    return
  fi

  # the colour scheme in use: the user's own choice, or the global theme's
  scheme="$(own_value "${globals}" General ColorScheme)"
  [[ "${scheme}" == "-" ]] && scheme="$(own_value "${config}/kdedefaults/kdeglobals" General ColorScheme)"
  tmp="$(mktemp -d)" || return
  if [[ "${scheme}" == "=${THEME_NAME}"* ]]; then
    cp "${look}/colours" "${tmp}/colours" 2>/dev/null || : > "${tmp}/colours"
  else
    awk '/^\[/ { colours = ($0 ~ /^\[(Colors:|ColorEffects:|WM\])/) } colours' "${globals}" > "${tmp}/colours"
  fi

  # A setting still as GoldenGate left it goes back; one the user changed since is kept.
  while IFS= read -r line; do
    IFS='|' read -r file group key was <<< "${line}"
    now="$(own_value "${config}/${file}" "${group}" "${key}")"
    after="$(sed -n "s/^${file}|${group}|${key}|//p" "${look}/after" 2>/dev/null)"
    if [[ "${key}" == ColorSchemeHash ]]; then
      [[ "${scheme}" == "=${THEME_NAME}"* ]] || was="${now}"
    elif [[ "${now}" != "${after}" && "${now}" != *[gG]olden[gG]ate* ]]; then
      was="${now}"
    fi
    final+=("${file}|${group}|${key}|${was}")
  done < "${look}/before"

  # Let Plasma switch first, so that running apps follow...
  prev="$(sed -n 's/^kdeglobals|KDE|LookAndFeelPackage|=//p' "${look}/before")"
  plasma_tool plasma-apply-lookandfeel --apply "${prev:-org.kde.breeze.desktop}"
  for line in "${final[@]}"; do
    case "${line}" in
      "kdeglobals|General|ColorScheme|="*) plasma_tool plasma-apply-colorscheme "${line##*|=}" ;;
      "kcminputrc|Mouse|cursorTheme|="*) plasma_tool plasma-apply-cursortheme "${line##*|=}" ;;
    esac
  done

  # ...then put back the exact settings, because a global theme also replaces the user's own.
  mkdir -p "${tmp}/new"
  for file in kdeglobals kcminputrc plasmarc ksplashrc kwinrc; do
    f="${tmp}/new/${file}"
    cat "${config}/${file}" > "${f}" 2>/dev/null
    if [[ "${file}" == kdeglobals ]]; then
      awk '/^\[/ { colours = ($0 ~ /^\[(Colors:|ColorEffects:|WM\])/) } !colours' "${globals}" > "${f}"
      { echo; cat "${tmp}/colours"; } >> "${f}"
    fi
    for line in "${final[@]}"; do
      [[ "${line}" == "${file}|"* ]] || continue
      IFS='|' read -r file group key was <<< "${line}"
      edit_value "${f}" "${group}" "${key}" "${was}"
    done
    if grep -q '=' "${f}"; then
      swap_in "${f}" "${config}/${file}"
    else
      rm -f "${config:?}/${file:?}"
    fi
  done
  if [[ -d "${look}/kdedefaults" ]]; then
    mkdir -p "${config}/kdedefaults"
    for f in "${config}/kdedefaults"/*; do
      [[ -e "${look}/kdedefaults/${f##*/}" ]] || rm -f "${config:?}/kdedefaults/${f##*/}"
    done
    for f in "${look}/kdedefaults"/*; do swap_in "${f}" "${config}/kdedefaults/${f##*/}"; done
  else
    rm -rf "${config:?}/kdedefaults"
  fi
  rm -rf "${tmp:?}"

  # tell running apps to read colours, style and icons again
  if command -v dbus-send >/dev/null 2>&1; then
    dbus-send --session --type=signal /KGlobalSettings org.kde.KGlobalSettings.notifyChange int32:0 int32:0
    dbus-send --session --type=signal /KGlobalSettings org.kde.KGlobalSettings.notifyChange int32:2 int32:0
    dbus-send --session --type=signal /KIconLoader org.kde.KIconLoader.iconChanged int32:0
  fi 2>/dev/null
  echo "Put your previous global theme back."
}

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

  # the watcher used without systemd ends by itself once its script is gone
  rm -f "${config}/plasma-workspace/env/goldengate.sh" "$HOME/.local/bin/goldengate-sync"
  if [[ -f "${config}/autostart/goldengate-sync.desktop" ]]; then
    rm -f "${config}/autostart/goldengate-sync.desktop"
    rmdir "${config}/autostart" 2>/dev/null
  fi
  rmdir "${config}/systemd/user" "${config}/systemd" "${config}/plasma-workspace/env" "${config}/plasma-workspace" 2>/dev/null

  if command -v kwriteconfig6 >/dev/null 2>&1 && was_saved "${saved}" accentFromWallpaper; then
    local prev_accent
    prev_accent="$(saved_value "${saved}" accentFromWallpaper)"
    if [[ -n "${prev_accent}" ]]; then
      kwriteconfig6 --file kdeglobals --group General --key accentColorFromWallpaper --type bool "${prev_accent}"
    else
      kwriteconfig6 --file kdeglobals --group General --key accentColorFromWallpaper --delete
    fi
    if was_saved "${saved}" accentColor && [[ -f "${config}/kdeglobals" ]]; then
      local globals_new
      globals_new="$(mktemp)" && cat "${config}/kdeglobals" > "${globals_new}" \
        && edit_value "${globals_new}" General AccentColor "$(saved_value "${saved}" accentColor)" \
        && swap_in "${globals_new}" "${config}/kdeglobals"
      rm -f "${globals_new:?}"
    fi
  fi

  if [[ -f "${config}/gtk-4.0/gtk.css" ]]; then
    sed -i "/^@import 'goldengate.css';$/d" "${config}/gtk-4.0/gtk.css"
    [[ -s "${config}/gtk-4.0/gtk.css" ]] || rm -f "${config}/gtk-4.0/gtk.css"
  fi
  rm -f "${config}/gtk-4.0/goldengate.css"

  if grep -q "^gtk-theme-name=${THEME_NAME}-" "${config}/gtk-3.0/settings.ini" 2>/dev/null; then
    local prev_gtk
    prev_gtk="$(saved_value "${saved}" gtk)"
    [[ -z "${prev_gtk}" || "${prev_gtk}" == "${THEME_NAME}-"* ]] && prev_gtk="Breeze"
    dbus_call org.kde.GtkConfig /GtkConfig org.kde.GtkConfig.setGtkTheme "string:${prev_gtk}"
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
  dbus_call org.kde.KWin /KWin org.kde.KWin.reconfigure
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

remove_theme() {
  local color
  for color in "${colors[@]:-${COLOR_VARIANTS[@]}}"; do
    uninstall "${name:-${THEME_NAME}}" "${color}"
  done
  uninstall_shared "${name:-${THEME_NAME}}"
}

# the extras first: they need the saved settings that uninstall_core_config deletes
uninstall_extras
restore_look
remove_theme
# releases up to 1.0.3 put most files in the default folders, also with XDG_DATA_HOME or
# XDG_CONFIG_HOME set to something else
if [[ "$UID" -ne "$ROOT_UID" ]] \
  && [[ "${XDG_DATA_HOME:-$HOME/.local/share}" != "$HOME/.local/share" || "${XDG_CONFIG_HOME:-$HOME/.config}" != "$HOME/.config" ]]; then
  set_dirs "$HOME/.local/share" "$HOME/.config"
  remove_theme
fi
if [[ "${name:-${THEME_NAME}}" == "${THEME_NAME}" && ${#colors[@]} -eq 0 ]]; then
  uninstall_core_config
fi

echo "Uninstall finished..."
