#! /usr/bin/env bash

SRC_DIR="$(cd "$(dirname "$0")" && pwd)"

ROOT_UID=0
DEST_DIR=

# Destination directory
if [ "$UID" -eq "$ROOT_UID" ]; then
  DEST_DIR="/usr"
else
  DEST_DIR="$HOME"
fi

THEME_NAME=GoldenGate

COLOR_VARIANTS=('-Light' '-Dark')
SCALE_VARIANTS=('' '-1.25x' '-1.5x')

usage() {
  cat << EOF
Usage: $0 [OPTION]...

OPTIONS:
  -d, --dest DIR          Specify destination directory (Default: $DEST_DIR)
  -n, --name NAME         Specify theme name (Default: $THEME_NAME)
  -c, --color VARIANT     Specify color variant(s) [light|dark] (Default: All variants)
  -k, --klassy-import-only
                          Import the GoldenGate Klassy preset but do not apply it
                          (by default it is applied; your old klassyrc is backed up)

Extras. Not needed for the theme; each adds a helper to your user account
(uninstall.sh --extras removes them again):
  --accent                Accent colour follows the wallpaper in Kvantum (python3, systemd)
  --gtk                   GTK 3/4 theme in the same accent (adds --accent; needs sassc). Also lets
                          installed GNOME Flatpak apps read the theme
  --gtk-blur on|off       Translucent GTK windows (default: on if a force-blur effect is enabled)
  --switches              The same switches and progress bars in System Settings and other
                          Qt Quick apps (needs qml6)
  --extras                All of the above
  -h, --help              Show help
EOF
}

install() {
  local dest=${1}
  local name=${2}
  local color=${3}

  # Destination directory
  if [[ "$UID" -eq "$ROOT_UID" ]]; then
    SCHEMES_DIR="${dest}/share/color-schemes"
    PLASMA_DIR="${dest}/share/plasma/desktoptheme"
    PLASMOIDS_DIR="${dest}/share/plasma/plasmoids"
    LAYOUT_DIR="/usr/share/plasma/layout-templates"
    LOOKFEEL_DIR="${dest}/share/plasma/look-and-feel"
    KVANTUM_DIR="${dest}/share/Kvantum"
    WALLPAPER_DIR="${dest}/share/wallpapers"
  else
    SCHEMES_DIR="${dest}/.local/share/color-schemes"
    PLASMA_DIR="${dest}/.local/share/plasma/desktoptheme"
    PLASMOIDS_DIR="${dest}/.local/share/plasma/plasmoids"
    LAYOUT_DIR="$HOME/.local/share/plasma/layout-templates"
    LOOKFEEL_DIR="${dest}/.local/share/plasma/look-and-feel"
    KVANTUM_DIR="${dest}/.config/Kvantum"
    WALLPAPER_DIR="${dest}/.local/share/wallpapers"
  fi

  [[ ! -d "${SCHEMES_DIR}" ]] && mkdir -p "${SCHEMES_DIR}"
  [[ ! -d "${PLASMA_DIR}" ]] && mkdir -p "${PLASMA_DIR}"
  #[[ ! -d "${PLASMOIDS_DIR}" ]] && mkdir -p "${PLASMOIDS_DIR}"
  [[ ! -d "${LAYOUT_DIR}" ]] && mkdir -p "${LAYOUT_DIR}"
  [[ ! -d "${LOOKFEEL_DIR}" ]] && mkdir -p "${LOOKFEEL_DIR}"
  [[ ! -d "${KVANTUM_DIR}" ]] && mkdir -p "${KVANTUM_DIR}"
  [[ ! -d "${WALLPAPER_DIR}" ]] && mkdir -p "${WALLPAPER_DIR}"

  [[ ${color} == '-Dark' ]] && local ELSE_COLOR='Dark'
  [[ ${color} == '-Light' ]] && local ELSE_COLOR='Light'

  [[ -d "${PLASMA_DIR}/${name}${color}" ]] && rm -rf "${PLASMA_DIR}/${name}${color}"
  [[ -d "${LAYOUT_DIR}/org.goldengate.desktop.Dock" ]] && rm -rf "${LAYOUT_DIR}/org.goldengate.desktop.Dock"
  [[ -d "${LAYOUT_DIR}/org.goldengate.desktop.Panel" ]] && rm -rf "${LAYOUT_DIR}/org.goldengate.desktop.Panel"
  [[ -f "${SCHEMES_DIR}/${name}${ELSE_COLOR}".colors ]] && rm -rf "${SCHEMES_DIR}/${name}${ELSE_COLOR}.colors"
  [[ -d "${LOOKFEEL_DIR}/org.goldengate.${name}${color}" ]] && rm -rf "${LOOKFEEL_DIR}/org.goldengate.${name}${color}"
  [[ -d "${KVANTUM_DIR}/${name}" ]] && rm -rf "${KVANTUM_DIR}/${name}"
  [[ -d "${WALLPAPER_DIR}/${name}" ]] && rm -rf "${WALLPAPER_DIR}/${name}"
  [[ -d "${WALLPAPER_DIR}/${name}${color}" ]] && rm -rf "${WALLPAPER_DIR}/${name}${color}"

  cp -r "${SRC_DIR}/Kvantum/${name}" "${KVANTUM_DIR}"
  cp -r "${SRC_DIR}/color-schemes/${name}${ELSE_COLOR}.colors" "${SCHEMES_DIR}"
  cp -r "${SRC_DIR}/plasma/desktoptheme/${name}${color}" "${PLASMA_DIR}"
  cp -r "${SRC_DIR}/plasma/desktoptheme/icons" "${PLASMA_DIR}/${name}${color}"
  cp -r "${SRC_DIR}/plasma/layout-templates/org.goldengate.desktop."* "${LAYOUT_DIR}"
  cp -r "${SRC_DIR}/plasma/look-and-feel/org.goldengate.${name}${color}" "${LOOKFEEL_DIR}"
  prune_missing_icon_defaults "${LOOKFEEL_DIR}/org.goldengate.${name}${color}/contents/defaults"
  cp -r "${SRC_DIR}/wallpapers/${name}" "${WALLPAPER_DIR}"
  cp -r "${SRC_DIR}/wallpapers/${name}${color}" "${WALLPAPER_DIR}"
}

# Does an icon or cursor theme exist in any of the places Qt and GTK look?
icon_theme_exists() {
  local t="$1" d
  local -a dirs=("${HOME}/.local/share/icons" "${HOME}/.icons" /usr/share/icons /usr/local/share/icons
                 "${dest:-}/share/icons" "${dest:-}/.local/share/icons")
  IFS=: read -r -a xdg <<< "${XDG_DATA_DIRS:-}"
  for d in "${xdg[@]}"; do [[ -n "$d" ]] && dirs+=("$d/icons"); done
  for d in "${dirs[@]}"; do [[ -f "$d/$t/index.theme" ]] && return 0; done
  return 1
}

# The global theme names the MacTahoe icon and cursor themes. They are separate downloads.
# If one is missing, applying the global theme would switch you to Plasma's fallback icons or
# cursor and drop your own, so leave that setting out of the installed copy.
prune_missing_icon_defaults() {
  local file="$1" icons cursor
  [[ -f "$file" ]] || return 0
  icons="$(sed -n '/^\[kdeglobals\]\[Icons\]$/{n;s/^Theme=//p}' "$file")"
  cursor="$(sed -n '/^\[kcminputrc\]\[Mouse\]$/{n;s/^cursorTheme=//p}' "$file")"
  if [[ -n "$icons" ]] && ! icon_theme_exists "$icons"; then
    sed -i '/^\[kdeglobals\]\[Icons\]$/,/^$/d' "$file"
    echo "Note: icon theme '${icons}' is not installed, so the global theme keeps your current icons."
  fi
  if [[ -n "$cursor" ]] && ! icon_theme_exists "$cursor"; then
    sed -i '/^\[kcminputrc\]\[Mouse\]$/,/^$/d' "$file"
    echo "Note: cursor theme '${cursor}' is not installed, so the global theme keeps your current cursor."
  fi
}

install_aurorae() {
  local dest=${1}
  local name=${2}
  local color=${3}
  local scale=${4}

  # Destination directory
  if [[ "$UID" -eq "$ROOT_UID" ]]; then
    AURORAE_DIR="${dest}/share/aurorae/themes"
  else
    AURORAE_DIR="${dest}/.local/share/aurorae/themes"
  fi

  AURORA_INSTALL_DIR="${AURORAE_DIR}/${name}${color}${scale}"

  [[ ${color} == '-Dark' ]] && local ELSE_COLOR='Dark'
  [[ ${color} == '-Light' ]] && local ELSE_COLOR='Light'

  [[ -d "${AURORA_INSTALL_DIR}" ]] && rm -rf "${AURORA_INSTALL_DIR}"

  mkdir -p                                                                                 "${AURORA_INSTALL_DIR}"
  cp -r "${SRC_DIR}/aurorae/${name}${color}${scale}"/*.svg "${AURORA_INSTALL_DIR}"
  cp -r "${SRC_DIR}/aurorae/${ELSE_COLOR}rc" "${AURORA_INSTALL_DIR}/${name}${color}${scale}rc"
  cp -r "${SRC_DIR}/aurorae/icons${color}"/*.svg "${AURORA_INSTALL_DIR}"
  cp -r "${SRC_DIR}/aurorae"/{metadata.desktop,metadata.json} "${AURORA_INSTALL_DIR}"
  sed -i "s/theme_name/${name}${color}${scale}/g" "${AURORA_INSTALL_DIR}/metadata.desktop" "${AURORA_INSTALL_DIR}/metadata.json"
}

# Apps that Kvantum draws opaque (the "opaque=" list in Kvantum/GoldenGate/*.kvconfig)
# get an opaque Klassy title bar too, so it does not show as a glass strip over a solid window.
KLASSY_OPAQUE_PATTERN='(?i)(^|[ .])(kate|kwrite|kaffeine|kmplayer|subtitlecomposer|kdenlive|vlc|smplayer2?|avidemux[0-9a-z_]*|kamoso|qtcreator|virtualbox|trojita|dragon|digikam|lyx|qbittorrent)($| )'

install_klassy_opaque_exception() {
  local rc="${1}" i=0 group
  command -v kwriteconfig6 >/dev/null 2>&1 || return
  mkdir -p "$(dirname "${rc}")"
  while [[ -f "${rc}" ]] && grep -qF "[Windeco Exception ${i}]" "${rc}"; do
    # already added by an earlier install
    [[ "$(kreadconfig6 --file "${rc}" --group "Windeco Exception ${i}" --key ExceptionWindowPropertyPattern)" == "${KLASSY_OPAQUE_PATTERN}" ]] && return
    i=$((i + 1))
  done
  group="Windeco Exception ${i}"
  kwriteconfig6 --file "${rc}" --group "${group}" --key Enabled true
  kwriteconfig6 --file "${rc}" --group "${group}" --key ExceptionWindowPropertyType ExceptionWindowClassName
  kwriteconfig6 --file "${rc}" --group "${group}" --key ExceptionWindowPropertyPattern "${KLASSY_OPAQUE_PATTERN}"
  kwriteconfig6 --file "${rc}" --group "${group}" --key OpaqueTitleBar true
}

install_klassy() {
  local preset="${SRC_DIR}/klassy/GoldenGate.klpw"
  local klassy_dir="${XDG_CONFIG_HOME:-$HOME/.config}/klassy"

  if [[ "$UID" -eq "$ROOT_UID" ]]; then
    echo "Note: run ./install.sh as your normal user to set up the Klassy window decoration."
    return
  fi
  if ! command -v klassy-settings >/dev/null 2>&1; then
    echo "Warning: Klassy is not installed. GoldenGate uses Klassy for rounded window corners and"
    echo "         traffic-light buttons; until it is installed, pick the 'GoldenGate' Aurorae"
    echo "         decoration in System Settings > Colors & Themes > Window Decorations."
    return
  fi

  # import (retry with --force-import-invalid-version for other Klassy releases)
  QT_QPA_PLATFORM=offscreen klassy-settings -i "${preset}" >/dev/null 2>&1 \
    || QT_QPA_PLATFORM=offscreen klassy-settings -f -i "${preset}" >/dev/null 2>&1 \
    || { echo "Warning: could not import the Klassy preset (${preset})."; return; }
  echo "Imported Klassy preset 'GoldenGate'."

  if [[ "${klassy_import_only}" != "true" ]]; then
    # Keep the settings from before the first install, once. Running the installer again must not
    # replace them with GoldenGate's own. "-none" means there was no klassyrc; uninstall.sh uses it.
    if ! compgen -G "${klassy_dir}/klassyrc.before-goldengate-*" >/dev/null; then
      if [[ -f "${klassy_dir}/klassyrc" ]]; then
        local backup="${klassy_dir}/klassyrc.before-goldengate-$(date +%Y%m%d-%H%M%S)"
        cp "${klassy_dir}/klassyrc" "${backup}" && echo "Backed up your Klassy settings to ${backup}"
      else
        : > "${klassy_dir}/klassyrc.before-goldengate-none"
      fi
      # window buttons and borders as KWin has them now, for uninstall.sh
      if command -v kreadconfig6 >/dev/null 2>&1; then
        local config="${XDG_CONFIG_HOME:-$HOME/.config}" key val
        mkdir -p "${config}/goldengate"
        for key in ButtonsOnLeft ButtonsOnRight BorderSize BorderSizeAuto; do
          val="$(kreadconfig6 --file kwinrc --group org.kde.kdecoration2 --key "${key}" --default __unset__)"
          echo "kwin.${key}=${val/__unset__/unset}" >> "${config}/goldengate/previous"
        done
      fi
    fi
    install_klassy_opaque_exception "${klassy_dir}/klassyrc"
    QT_QPA_PLATFORM=offscreen klassy-settings -w GoldenGate >/dev/null 2>&1 \
      && echo "Applied Klassy preset 'GoldenGate'." \
      || echo "Warning: could not apply the Klassy preset; load 'GoldenGate' in Klassy settings."
  fi
}

# ---------------------------------------------------------------------------------------------
# Core: the little that has to live in the user's own configuration. No script, no service.
# uninstall.sh puts back what it replaces.
# ---------------------------------------------------------------------------------------------

# KWin's ButtonsOnLeft/ButtonsOnRight letters as a GTK layout, e.g. ":minimize,maximize,close"
buttons_as_gtk_layout() {
  local side letters name out
  for side in Left Right; do
    letters="$(kreadconfig6 --file kwinrc --group org.kde.kdecoration2 --key "ButtonsOn${side}")"
    out=""
    for ((i = 0; i < ${#letters}; i++)); do
      case "${letters:i:1}" in
        X) name=close ;;
        I) name=minimize ;;
        A) name=maximize ;;
        M) name=icon ;;
        *) continue ;;
      esac
      out+="${out:+,}${name}"
    done
    [[ "${side}" == Left ]] && printf '%s:' "${out}" || printf '%s' "${out}"
  done
}

# Brave, Chrome and other Chromium browsers read the GNOME setting for their own title bar, and
# GTK apps read gtk-decoration-layout. Set both once, to match the KWin buttons.
set_window_buttons_once() {
  local config="${1}" layout ver
  layout="$(buttons_as_gtk_layout)"
  [[ -z "${layout}" || "${layout}" == ":" ]] && return
  for ver in 3.0 4.0; do
    [[ -f "${config}/gtk-${ver}/settings.ini" ]] \
      && kwriteconfig6 --file "${config}/gtk-${ver}/settings.ini" --group Settings --key gtk-decoration-layout "${layout}"
  done
  command -v gsettings >/dev/null 2>&1 \
    && gsettings set org.gnome.desktop.wm.preferences button-layout "${layout}" >/dev/null 2>&1
  return 0
}

# Remember a setting from before the first install. Never overwritten.
remember() {
  local saved="${1}" key="${2}" value="${3}"
  grep -qs "^${key}=" "${saved}" || echo "${key}=${value}" >> "${saved}"
}

setup_core_config() {
  local config="${XDG_CONFIG_HOME:-$HOME/.config}"
  local saved="${config}/goldengate/previous"

  if ! command -v kwriteconfig6 >/dev/null 2>&1; then
    echo "Warning: kwriteconfig6 not found; select the Kvantum theme 'GoldenGate' with kvantummanager."
    return
  fi
  mkdir -p "${config}/goldengate" "${config}/Kvantum"

  remember "${saved}" kvantum "$(kreadconfig6 --file "${config}/Kvantum/kvantum.kvconfig" --group General --key theme)"
  command -v gsettings >/dev/null 2>&1 \
    && remember "${saved}" buttonlayout "$(gsettings get org.gnome.desktop.wm.preferences button-layout 2>/dev/null | tr -d "'")"

  local ver
  for ver in 3.0 4.0; do
    [[ -f "${config}/gtk-${ver}/settings.ini" ]] \
      && remember "${saved}" "gtkbuttons${ver}" "$(kreadconfig6 --file "${config}/gtk-${ver}/settings.ini" --group Settings --key gtk-decoration-layout --default __unset__ | sed 's/__unset__/unset/')"
  done

  # Kvantum: select the theme (the global theme's widgetStyle kvantum / kvantum-dark then picks light / dark)
  kwriteconfig6 --file "${config}/Kvantum/kvantum.kvconfig" --group General --key theme "${THEME_NAME}"
  set_window_buttons_once "${config}"
}

# ---------------------------------------------------------------------------------------------
# Extras: helpers that are not part of a theme. Only installed when asked for.
# ---------------------------------------------------------------------------------------------

# GTK apps round their own corners and do not tell KWin, so a force-blur effect blurs a square behind
# them. The effect's own corner radius fixes that. It is the user's setting: only say what to do.
hint_blur_corners() {
  local config="${1}"
  grep -qsE '^better_blur_dx[a-z_]*Enabled=true' "${config}/kwinrc" || return 0
  case "$(kreadconfig6 --file kwinrc --group Effect-better-blur-dx --key CornerRadius --default 0)" in
    0|0.0) echo "Tip: for round corners on GTK windows, set Corner Radius to 24 in the settings of Better Blur DX." ;;
  esac
}

# A Flatpak app cannot see the GTK theme from inside its sandbox. Give the installed apps that use the
# GNOME runtime read-only access to the two folders the theme is in, and nothing else.
share_theme_with_flatpaks() {
  local data="${1}" saved="${2}" app runtime entry file
  local -a entries added
  command -v flatpak >/dev/null 2>&1 || return 0
  while IFS=$'\t' read -r app runtime; do
    [[ "${runtime}" == org.gnome.Platform/* ]] || continue
    file="${data}/flatpak/overrides/${app}"
    # the user refused one of the folders ("!"): leave that app alone
    grep -qsE '^filesystems=(.*;)?!(xdg-config/gtk-4\.0|xdg-data/themes)(:[a-z]+)?(;|$)' "${file}" && continue
    entries=() added=()
    for entry in xdg-config/gtk-4.0 xdg-data/themes; do
      grep -qsE "^filesystems=(.*;)?${entry}(:[a-z]+)?(;|$)" "${file}" "${data}/flatpak/overrides/global" && continue
      entries+=("--filesystem=${entry}:ro"); added+=("${entry}:ro")
    done
    [[ "${#entries[@]}" -eq 0 ]] && continue
    if flatpak override --user "${entries[@]}" "${app}" >/dev/null 2>&1; then
      remember "${saved}" "flatpak.${app}" "${added[*]}"
      echo "Flatpak app ${app} can now read the GTK theme (restart it to see it)."
    else
      echo "Note: could not give the Flatpak app ${app} access to the GTK theme."
    fi
  done < <(flatpak list --app --columns=application,runtime 2>/dev/null </dev/null)
}

install_extras() {
  local config="${XDG_CONFIG_HOME:-$HOME/.config}"
  local data="${XDG_DATA_HOME:-$HOME/.local/share}"
  local share="${data}/goldengate"
  local saved="${config}/goldengate/previous"

  if ! command -v python3 >/dev/null 2>&1 || ! command -v kwriteconfig6 >/dev/null 2>&1; then
    echo "Warning: python3 and kwriteconfig6 are needed for the extras; skipped."
    return
  fi

  mkdir -p "${config}/goldengate" "${config}/systemd/user" "$HOME/.local/bin"

  # accent colour and GTK: goldengate-sync, run by a systemd user path unit
  if [[ "${want_accent}" == "true" || "${want_gtk}" == "true" ]]; then
    rm -rf "${share}/kvantum" "${share}/gtk"
    mkdir -p "${share}/kvantum"
    cp -r "${SRC_DIR}/Kvantum/${THEME_NAME}" "${share}/kvantum/"
    cp "${SRC_DIR}/bin/goldengate-sync" "$HOME/.local/bin/goldengate-sync"
    chmod +x "$HOME/.local/bin/goldengate-sync"

    remember "${saved}" accentFromWallpaper "$(kreadconfig6 --file kdeglobals --group General --key accentColorFromWallpaper)"
    kwriteconfig6 --file kdeglobals --group General --key accentColorFromWallpaper --type bool true

    local use_gtk="false" blur="false"
    if [[ "${want_gtk}" == "true" ]]; then
      if ! command -v sassc >/dev/null 2>&1; then
        echo "Warning: sassc is not installed, so the GTK theme is skipped. Install it and run ./install.sh --gtk again."
      else
        use_gtk="true"
        cp -r "${SRC_DIR}/gtk" "${share}/gtk"
        remember "${saved}" gtk "$(sed -n 's/^gtk-theme-name=//p' "${config}/gtk-3.0/settings.ini" 2>/dev/null | head -1)"
        if [[ -n "${gtk_blur}" ]]; then
          [[ "${gtk_blur}" == "on" ]] && blur="true"
        elif grep -qE '^(better_blur[a-z_]*|forceblur)Enabled=true' "${config}/kwinrc" 2>/dev/null; then
          blur="true"
        fi
      fi
    fi
    printf '[sync]\ngtk=%s\ngtk4=%s\nblur=%s\n' "${use_gtk}" "${use_gtk}" "${blur}" > "${config}/goldengate/sync.conf"

    "$HOME/.local/bin/goldengate-sync" --force

    if [[ "${use_gtk}" == "true" ]]; then
      local variant="Light" qdbus
      kreadconfig6 --file kdeglobals --group General --key ColorScheme | grep -qi dark && variant="Dark"
      qdbus="$(command -v qdbus6 || command -v qdbus)"
      if [[ -n "${qdbus}" ]] && "${qdbus}" org.kde.GtkConfig /GtkConfig org.kde.GtkConfig.setGtkTheme "${THEME_NAME}-${variant}" >/dev/null 2>&1; then
        echo "Selected GTK theme '${THEME_NAME}-${variant}' (translucent windows: ${blur})."
      else
        echo "Note: choose '${THEME_NAME}-${variant}' under System Settings > Colors & Themes > GNOME/GTK Style."
      fi
      hint_blur_corners "${config}"
      share_theme_with_flatpaks "${data}" "${saved}"
    fi

    cat > "${config}/systemd/user/goldengate-sync.service" << 'UNITEOF'
[Unit]
Description=Carry the Plasma accent colour into Kvantum and GTK (GoldenGate)
StartLimitIntervalSec=0

[Service]
Type=oneshot
ExecStart=%h/.local/bin/goldengate-sync
UNITEOF
    cat > "${config}/systemd/user/goldengate-sync.path" << 'UNITEOF'
[Unit]
Description=Watch Plasma colours (GoldenGate)

[Path]
PathChanged=%E/kdeglobals
PathChanged=%E/kwinrc

[Install]
WantedBy=default.target
UNITEOF
    if systemctl --user daemon-reload >/dev/null 2>&1 && systemctl --user enable --now goldengate-sync.path >/dev/null 2>&1; then
      echo "The accent colour now follows your wallpaper in Kvantum$([[ "${use_gtk}" == true ]] && echo " and GTK")."
    else
      echo "Note: could not enable goldengate-sync.path; run ~/.local/bin/goldengate-sync after changing colours."
    fi
  fi

  # macOS switches and progress bars for System Settings and other Qt Quick apps
  local envfile="${config}/plasma-workspace/env/goldengate.sh"
  if [[ "${want_switches}" == "true" ]]; then
    mkdir -p "${share}/qml" "$(dirname "${envfile}")"
    cp -r "${SRC_DIR}/qml/org" "${share}/qml/"
    cp "${SRC_DIR}/qml/goldengate-probe.qml" "${share}/goldengate-probe.qml"
    cat > "${envfile}" << 'ENVEOF'
# GoldenGate switches and progress bars for Qt Quick apps. Delete this file to get KDE's back.
#
# The style builds on KDE's qqc2-desktop-style. If an update changes that in a way that breaks
# it, Qt Quick apps (System Settings among them) would fail to load. So after every change to
# qqc2-desktop-style or Kirigami, the style is loaded once, headless, at login. If that fails,
# it stays off until the next change and KDE's own style is used.
gg_data="${XDG_DATA_HOME:-$HOME/.local/share}/goldengate"
gg_state="${XDG_STATE_HOME:-$HOME/.local/state}/goldengate"
if [ -f "$gg_data/qml/org/goldengate/controls/qmldir" ]; then
  gg_key=""
  for gg_d in /usr/lib/qt6/qml /usr/lib64/qt6/qml /usr/lib/*/qt6/qml; do
    for gg_f in "$gg_d/org/kde/desktop/qmldir" "$gg_d/org/kde/desktop/Switch.qml" "$gg_d/org/kde/desktop/SwitchDelegate.qml" "$gg_d/org/kde/kirigami/qmldir"; do
      [ -e "$gg_f" ] && gg_key="$gg_key $gg_f:$(stat -c %Y "$gg_f" 2>/dev/null)"
    done
  done
  gg_ok=yes
  if [ -n "$gg_key" ] && command -v qml6 >/dev/null 2>&1; then
    if [ "$(cat "$gg_state/style-check" 2>/dev/null | sed 1d)" = "$gg_key" ]; then
      [ "$(head -n 1 "$gg_state/style-check")" = ok ] || gg_ok=no
    else
      if QT_QPA_PLATFORM=offscreen QT_QUICK_BACKEND=software \
         QT_QUICK_CONTROLS_STYLE=org.goldengate.controls \
         QML_IMPORT_PATH="$gg_data/qml" \
         timeout 20 qml6 "$gg_data/goldengate-probe.qml" >/dev/null 2>&1; then
        gg_res=ok
      else
        gg_res=broken; gg_ok=no
      fi
      mkdir -p "$gg_state"
      printf '%s\n%s\n' "$gg_res" "$gg_key" > "$gg_state/style-check"
    fi
  fi
  if [ "$gg_ok" = yes ]; then
    export QT_QUICK_CONTROLS_STYLE=org.goldengate.controls
    export QML_IMPORT_PATH="$gg_data/qml${QML_IMPORT_PATH:+:$QML_IMPORT_PATH}"
  fi
fi
unset gg_data gg_state gg_key gg_d gg_f gg_ok gg_res
ENVEOF
    echo "Log out and in again to get the new switches and controls everywhere."
  fi
}

while [[ "$#" -gt 0 ]]; do
  case "${1}" in
    --extras)
      want_accent="true"; want_gtk="true"; want_switches="true"
      shift
      ;;
    --accent)
      want_accent="true"
      shift
      ;;
    --gtk)
      want_gtk="true"
      shift
      ;;
    --switches)
      want_switches="true"
      shift
      ;;
    --gtk-blur)
      gtk_blur="${2}"
      if [[ "${gtk_blur}" != "on" && "${gtk_blur}" != "off" ]]; then
        echo "ERROR: --gtk-blur takes 'on' or 'off'."
        exit 1
      fi
      shift 2
      ;;
    -d|--dest)
      dest="${2}"
      if [[ ! -d "${dest}" ]]; then
        echo "Destination directory does not exist. Let's make a new one..."
        mkdir -p "${dest}"
      fi
      shift 2
      ;;
    -n|--name)
      name="${2}"
      shift 2
      ;;
    -c|--color)
      shift
      for variant in "$@"; do
        case "$variant" in
          light)
            colors+=("${COLOR_VARIANTS[0]}")
            shift
            ;;
          dark)
            colors+=("${COLOR_VARIANTS[1]}")
            shift
            ;;
          -*)
            break
            ;;
          *)
            echo -e "ERROR: Unrecognized color variant '$1'."
            echo -e "Try '$0 --help' for more information."
            exit 1
            ;;
        esac
      done
      ;;
    -k|--klassy-import-only)
      klassy_import_only="true"
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo -e "ERROR: Unrecognized installation option '$1'."
      echo -e "Try '$0 --help' for more information."
      exit 1
      ;;
  esac
done

echo -e "Installing the ${THEME_NAME} KDE theme (a MacTahoe KDE fork)..."

for color in "${colors[@]:-${COLOR_VARIANTS[@]}}"; do
  install "${dest:-$DEST_DIR}" "${name:-${THEME_NAME}}" "${color}"

  for scale in "${scales[@]:-${SCALE_VARIANTS[@]}}"; do
    install_aurorae "${dest:-$DEST_DIR}" "${name:-${THEME_NAME}}" "${color}" "${scale}"
  done
done

if [[ -z "${dest}" ]]; then
  install_klassy
  if [[ "$UID" -eq "$ROOT_UID" ]]; then
    echo "Note: run ./install.sh as your normal user to select the Kvantum theme and set the window buttons."
  elif [[ "${name:-${THEME_NAME}}" != "${THEME_NAME}" ]]; then
    echo "Note: the Kvantum selection and the extras are only set up under the name '${THEME_NAME}'."
  else
    setup_core_config
    if [[ "${want_accent}" == "true" || "${want_gtk}" == "true" || "${want_switches}" == "true" ]]; then
      install_extras
    elif [[ -x "$HOME/.local/bin/goldengate-sync" ]]; then
      # extras from an earlier run are still installed: keep Kvantum and GTK in step with the accent
      "$HOME/.local/bin/goldengate-sync" --force
    fi
  fi
fi

echo -e "Install finished..."
