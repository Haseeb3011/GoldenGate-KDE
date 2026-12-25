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
  --apply                 Select GoldenGate as the global theme, dark or light like your desktop
                          is now (uninstall.sh puts your previous one back)
  --deps                  Offer to install the missing packages first. Asks before it does anything
  --no-apply, --no-deps   Leave these two out (get.sh turns them on)
  --force                 Install even if Plasma 6 is not found

Extras. Not needed for the theme; each adds a helper to your user account
(uninstall.sh --extras removes them again):
  --accent                Accent colour follows the wallpaper in Kvantum (python3)
  --gtk                   GTK 3/4 theme in the same accent (adds --accent; needs sassc). Also lets
                          installed GNOME Flatpak apps read the theme
  --gtk-blur on|off       Translucent GTK windows (default: on if a force-blur effect is enabled)
  --switches              The same switches, progress bars and menus in System Settings and
                          other Qt Quick apps
  --extras                All of the above
  -h, --help              Show help
EOF
}

# Where Plasma and Kvantum look in a home folder. XDG_DATA_HOME and XDG_CONFIG_HOME describe the
# user's own home, so they do not apply to another folder given with --dest.
user_data_dir() {
  [[ "${1}" == "${HOME}" ]] && echo "${XDG_DATA_HOME:-$HOME/.local/share}" || echo "${1}/.local/share"
}
user_config_dir() {
  [[ "${1}" == "${HOME}" ]] && echo "${XDG_CONFIG_HOME:-$HOME/.config}" || echo "${1}/.config"
}

# The installed Plasma's major version, from its login session file. Running "plasmashell --version"
# would do too, but it crashes without a display on some distributions.
plasma_major() {
  local dir file
  local -a dirs
  IFS=: read -r -a dirs <<< "${XDG_DATA_DIRS:-/usr/local/share:/usr/share}"
  for dir in "${dirs[@]}" /run/current-system/sw/share; do
    for file in "${dir}"/wayland-sessions/plasma*.desktop "${dir}"/xsessions/plasma*.desktop; do
      [[ -f "${file}" ]] && sed -n 's/^X-KDE-PluginInfo-Version=\([0-9][0-9]*\)\..*/\1/p' "${file}"
    done
  done | sort -n | tail -n 1
}

# GoldenGate is for Plasma 6. On Plasma 5 (Debian 12, Ubuntu 24.04, ...) or another desktop it would
# install files that do nothing and offer packages nobody needs, so stop before anything is changed.
require_plasma6() {
  local major
  major="$(plasma_major)"
  if [[ -n "${major}" ]]; then
    [[ "${major}" -ge 6 ]] && return 0
    echo "ERROR: GoldenGate needs KDE Plasma 6, and this is Plasma ${major}. Nothing was changed."
  else
    # no version to read: KDE Frameworks 6 is enough to go on
    command -v kwriteconfig6 >/dev/null 2>&1 && return 0
    echo "ERROR: KDE Plasma 6 was not found. Nothing was changed."
  fi
  echo "       To copy the files anyway, run install.sh with --force."
  exit 1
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
    local data config
    data="$(user_data_dir "${dest}")" config="$(user_config_dir "${dest}")"
    SCHEMES_DIR="${data}/color-schemes"
    PLASMA_DIR="${data}/plasma/desktoptheme"
    PLASMOIDS_DIR="${data}/plasma/plasmoids"
    LAYOUT_DIR="${data}/plasma/layout-templates"
    LOOKFEEL_DIR="${data}/plasma/look-and-feel"
    KVANTUM_DIR="${config}/Kvantum"
    WALLPAPER_DIR="${data}/wallpapers"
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
  use_aurorae_without_klassy "${LOOKFEEL_DIR}/org.goldengate.${name}${color}/contents/defaults" "${name}${color}"
  cp -r "${SRC_DIR}/wallpapers/${name}" "${WALLPAPER_DIR}"
  cp -r "${SRC_DIR}/wallpapers/${name}${color}" "${WALLPAPER_DIR}"
}

# Does an icon or cursor theme exist in any of the places Qt and GTK look?
icon_theme_exists() {
  local t="$1" d
  local -a dirs=("${XDG_DATA_HOME:-$HOME/.local/share}/icons" "${HOME}/.icons" /usr/share/icons /usr/local/share/icons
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

# Is a Qt 6 plugin installed? Distributions keep them in different places.
has_qt_plugin() {
  local dir
  for dir in /usr/lib*/qt6/plugins /usr/lib/*/qt6/plugins /run/current-system/sw/lib/qt-6/plugins; do
    [[ -e "${dir}/${1}" ]] && return 0
  done
  return 1
}

# KWin's plugin for SVG window frames. Newer Plasma 6 versions have a separate "v2" plugin for them.
aurorae_plugin() {
  if has_qt_plugin org.kde.kdecoration3/org.kde.kwin.aurorae.v2.so; then
    echo org.kde.kwin.aurorae.v2
  else
    echo org.kde.kwin.aurorae
  fi
}

# The global theme names Klassy for the window frame. Without Klassy KWin would fall back to Breeze, so let
# the installed copy name GoldenGate's own Aurorae frame instead. Installing again after Klassy undoes this.
use_aurorae_without_klassy() {
  local file="$1" theme="$2"
  [[ -f "$file" ]] || return 0
  command -v klassy-settings >/dev/null 2>&1 && return 0
  sed -i -e "s/^library=org\.kde\.klassy\$/library=$(aurorae_plugin)/" \
         -e "s/^theme=Klassy\$/theme=__aurorae__svg__${theme}/" "$file"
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
    AURORAE_DIR="$(user_data_dir "${dest}")/aurorae/themes"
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
    echo "Note: Klassy is not installed, so the global theme uses GoldenGate's simpler window frame (no round"
    echo "      corners at the bottom). For the full look install Klassy, then run this installer again:"
    echo "      https://github.com/paulmcauley/klassy#installation"
    echo "      (the current Klassy needs Plasma 6.6 or later, so some distributions have no package)"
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

# Save the settings the core replaces. Runs before anything is changed: Klassy and Plasma pass a new window
# button layout on to GTK by themselves.
save_core_config() {
  local config="${XDG_CONFIG_HOME:-$HOME/.config}"
  local saved="${config}/goldengate/previous"

  command -v kwriteconfig6 >/dev/null 2>&1 || return 0
  mkdir -p "${config}/goldengate"
  remember "${saved}" kvantum "$(kreadconfig6 --file "${config}/Kvantum/kvantum.kvconfig" --group General --key theme)"
  command -v gsettings >/dev/null 2>&1 \
    && remember "${saved}" buttonlayout "$(gsettings get org.gnome.desktop.wm.preferences button-layout 2>/dev/null | tr -d "'")"

  local ver
  for ver in 3.0 4.0; do
    [[ -f "${config}/gtk-${ver}/settings.ini" ]] \
      && remember "${saved}" "gtkbuttons${ver}" "$(kreadconfig6 --file "${config}/gtk-${ver}/settings.ini" --group Settings --key gtk-decoration-layout --default __unset__ | sed 's/__unset__/unset/')"
  done
}

# Select the Kvantum theme (the global theme's widgetStyle kvantum / kvantum-dark then picks light / dark).
# Before the global theme: running apps load Kvantum the moment that is selected.
select_kvantum() {
  local config="${XDG_CONFIG_HOME:-$HOME/.config}"
  command -v kwriteconfig6 >/dev/null 2>&1 || return 0
  mkdir -p "${config}/Kvantum"
  kwriteconfig6 --file "${config}/Kvantum/kvantum.kvconfig" --group General --key theme "${THEME_NAME}"
}

setup_core_config() {
  local config="${XDG_CONFIG_HOME:-$HOME/.config}"

  if ! command -v kwriteconfig6 >/dev/null 2>&1; then
    echo "Warning: kwriteconfig6 not found; select the Kvantum theme 'GoldenGate' with kvantummanager."
    return
  fi

  set_window_buttons_once "${config}"
}

# ---------------------------------------------------------------------------------------------
# --apply: select the global theme.
# Plasma then writes ~/.config/kdedefaults and deletes the user's own value for everything the theme sets.
# Both are saved first, so uninstall.sh can put back exactly what was there.
# ---------------------------------------------------------------------------------------------

# The settings a global theme replaces: file|group|key. uninstall.sh reads them from the saved copy.
LOOK_KEYS=(
  "kdeglobals|KDE|LookAndFeelPackage" "kdeglobals|KDE|AutomaticLookAndFeel"
  "kdeglobals|KDE|DefaultLightLookAndFeel" "kdeglobals|KDE|DefaultDarkLookAndFeel"
  "kdeglobals|KDE|widgetStyle" "kdeglobals|General|ColorScheme" "kdeglobals|General|ColorSchemeHash"
  "kdeglobals|Icons|Theme" "kcminputrc|Mouse|cursorTheme" "plasmarc|Theme|name"
  "kdeglobals|KDE|contrast" "kdeglobals|KDE|frameContrast"
  "ksplashrc|KSplash|Theme" "ksplashrc|KSplash|Engine" "kwinrc|TabBox|LayoutName"
  "kwinrc|org.kde.kdecoration2|library" "kwinrc|org.kde.kdecoration2|theme" "kwinrc|org.kde.kdecoration2|NoPlugin"
  "kwinrc|org.kde.kdecoration2|BorderSize" "kwinrc|org.kde.kdecoration2|BorderSizeAuto"
  "kwinrc|org.kde.kdecoration2|ButtonsOnLeft" "kwinrc|org.kde.kdecoration2|ButtonsOnRight"
)

# A value from the user's own file: "=value", or "-" if it is not in there. kreadconfig6 would also
# return system defaults and what the current global theme sets.
own_value() {
  [[ -f "${1}" ]] || { echo "-"; return; }
  awk -v g="[${2}]" -v k="${3}=" '
    /^\[/ { ours = ($0 == g) }
    ours && index($0, k) == 1 { print "=" substr($0, length(k) + 1); found = 1; exit }
    END { if (!found) print "-" }' "${1}"
}

write_look() {
  local config="${1}" item file group key
  for item in "${LOOK_KEYS[@]}"; do
    IFS='|' read -r file group key <<< "${item}"
    printf '%s|%s\n' "${item}" "$(own_value "${config}/${file}" "${group}" "${key}")"
  done
}

save_look() {
  local config="${XDG_CONFIG_HOME:-$HOME/.config}"
  local look="${config}/goldengate/look"
  [[ -d "${look}" ]] && return 0
  # selected before we could save anything: there is no earlier state to keep
  [[ "$(own_value "${config}/kdeglobals" KDE LookAndFeelPackage)" == "=org.goldengate."* ]] && return 0
  mkdir -p "${look}"
  write_look "${config}" > "${look}/before"
  [[ -f "${config}/kdeglobals" ]] \
    && awk '/^\[/ { colours = ($0 ~ /^\[(Colors:|ColorEffects:|WM\])/) } colours' "${config}/kdeglobals" > "${look}/colours"
  [[ -d "${config}/kdedefaults" ]] && cp -r "${config}/kdedefaults" "${look}/kdedefaults"
  return 0
}

# Is the desktop dark now? Judged by the window background Plasma wrote for the current colour scheme.
desktop_is_dark() {
  local rgb r g b
  rgb="$(kreadconfig6 --file kdeglobals --group Colors:Window --key BackgroundNormal)"
  if [[ "${rgb}" =~ ^([0-9]+),([0-9]+),([0-9]+) ]]; then
    r="${BASH_REMATCH[1]}" g="${BASH_REMATCH[2]}" b="${BASH_REMATCH[3]}"
    (( (2126 * r + 7152 * g + 722 * b) / 10000 < 128 ))
  else
    { kreadconfig6 --file kdeglobals --group General --key ColorScheme
      kreadconfig6 --file kdeglobals --group KDE --key LookAndFeelPackage; } | grep -qi dark
  fi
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

# Plasma's command line tools need no window, but they do need a Qt platform (there is none over SSH).
plasma_tool() {
  if [[ -z "${WAYLAND_DISPLAY:-}${DISPLAY:-}" ]]; then
    QT_QPA_PLATFORM=offscreen "$@" >/dev/null 2>&1 </dev/null
  else
    "$@" >/dev/null 2>&1 </dev/null
  fi
}

apply_look() {
  local config="${XDG_CONFIG_HOME:-$HOME/.config}"
  local look="${config}/goldengate/look" variant="Light" id="org.goldengate.${THEME_NAME}"
  local -a opts=()

  if ! command -v plasma-apply-lookandfeel >/dev/null 2>&1; then
    echo "Note: select ${THEME_NAME} in System Settings > Colors & Themes > Global Theme."
    return
  fi

  if [[ "$(own_value "${config}/kdeglobals" KDE LookAndFeelPackage)" == "=${id}-"* ]]; then
    # Already selected: selecting it again would drop changes the user made on top. Only move from the
    # fallback window frame to Klassy when that has been installed since.
    if command -v klassy-settings >/dev/null 2>&1 \
      && [[ "$(own_value "${config}/kdedefaults/kwinrc" org.kde.kdecoration2 theme)" == "=__aurorae__svg__${THEME_NAME}-"* ]]; then
      kwriteconfig6 --file "${config}/kdedefaults/kwinrc" --group org.kde.kdecoration2 --key library org.kde.klassy
      kwriteconfig6 --file "${config}/kdedefaults/kwinrc" --group org.kde.kdecoration2 --key theme Klassy
      dbus_call org.kde.KWin /KWin org.kde.KWin.reconfigure
    fi
    echo "${THEME_NAME} is already your global theme."
    return
  fi

  if [[ "${#colors[@]}" -eq 1 ]]; then
    variant="${colors[0]#-}"
  else
    desktop_is_dark && variant="Dark"
    # automatic light and dark: keep it, with GoldenGate on both sides
    [[ "$(kreadconfig6 --file kdeglobals --group KDE --key AutomaticLookAndFeel)" == "true" ]] && opts=(--keep-auto)
  fi

  plasma_tool plasma-apply-lookandfeel ${opts[@]+"${opts[@]}"} --apply "${id}-${variant}"
  if [[ "$(own_value "${config}/kdeglobals" KDE LookAndFeelPackage)" != "=${id}-${variant}" ]]; then
    echo "Note: could not select the global theme; choose ${THEME_NAME} in System Settings > Colors & Themes > Global Theme."
    return
  fi
  if [[ "${#opts[@]}" -gt 0 ]]; then
    kwriteconfig6 --file kdeglobals --group KDE --key DefaultLightLookAndFeel "${id}-Light"
    kwriteconfig6 --file kdeglobals --group KDE --key DefaultDarkLookAndFeel "${id}-Dark"
  fi
  [[ -d "${look}" ]] && write_look "${config}" > "${look}/after"
  echo "Selected the global theme '${THEME_NAME}-${variant}'."
}

# ---------------------------------------------------------------------------------------------
# --deps: offer to install what is missing. Nothing is installed without a "yes" from the user.
# ---------------------------------------------------------------------------------------------

has_kvantum() {
  has_qt_plugin styles/libkvantum.so || command -v kvantummanager >/dev/null 2>&1
}

# The Qt 6 "qml" tool, which checks the switches after Plasma updates. Its name and place differ between
# distributions (the login script below looks in the same places).
has_qml_tool() {
  local tool
  for tool in qml6 qml-qt6 /usr/lib/qt6/bin/qml /usr/lib64/qt6/bin/qml /usr/lib/*/qt6/bin/qml /run/current-system/sw/bin/qml; do
    command -v "${tool}" >/dev/null 2>&1 && return 0
  done
  return 1
}

missing_packages() {
  has_kvantum || echo kvantum
  command -v klassy-settings >/dev/null 2>&1 || echo klassy
  if [[ "${want_accent}" == "true" || "${want_gtk}" == "true" || "${want_switches}" == "true" ]]; then
    command -v python3 >/dev/null 2>&1 || echo python3
  fi
  if [[ "${want_gtk}" == "true" ]]; then
    command -v sassc >/dev/null 2>&1 || echo sassc
  fi
  if [[ "${want_switches}" == "true" ]]; then
    has_qml_tool || echo qml-tool
  fi
}

offer_packages() {
  local family="" pkg helper="" answer
  local -a need repo=() cmd=() aur=()
  mapfile -t need < <(missing_packages)
  [[ "${#need[@]}" -eq 0 ]] && return 0

  # systems with a read-only base install packages in their own way
  if [[ ! -e /run/ostree-booted ]] && ! command -v transactional-update steamos-readonly >/dev/null 2>&1; then
    local release=/etc/os-release
    [[ -f "${release}" ]] || release=/usr/lib/os-release
    case " $(. "${release}" 2>/dev/null; echo "${ID:-} ${ID_LIKE:-}") " in
      *" arch "*) family=arch ;;
      *" fedora "*|*" rhel "*) family=fedora ;;
      *" debian "*|*" ubuntu "*) family=debian ;;
      *" suse "*|*" opensuse"*) family=suse ;;
      *" void "*) family=void ;;
      *" alpine "*|*" postmarketos "*) family=alpine ;;
    esac
  fi

  for pkg in "${need[@]}"; do
    case "${family}:${pkg}" in
      arch:klassy)
        if pacman -Si klassy >/dev/null 2>&1; then
          repo+=(klassy)
        else
          helper="$(command -v paru || command -v yay)"
          [[ -n "${helper}" ]] && aur=("${helper##*/}" -S --needed --noconfirm klassy)
        fi
        ;;
      *:klassy) ;;  # not in the other distributions' own repositories; install_klassy says where to get it
      arch:python3) repo+=(python) ;;
      arch:qml-tool|void:qml-tool) repo+=(qt6-declarative) ;;
      debian:qml-tool) repo+=(qml-qt6) ;;
      fedora:qml-tool) repo+=(qt6-qtdeclarative-devel) ;;
      suse:qml-tool) repo+=(qt6-declarative-tools) ;;
      alpine:qml-tool) repo+=(qt6-qtdeclarative-dev) ;;
      *:qml-tool) ;;  # unknown system: install_extras says what this means
      debian:kvantum) repo+=(qt6-style-kvantum) ;;
      suse:kvantum) repo+=(kvantum-qt6) ;;
      *) repo+=("${pkg}") ;;
    esac
  done
  if [[ "${#repo[@]}" -gt 0 ]]; then
    case "${family}" in
      arch) cmd=(sudo pacman -S --needed --noconfirm "${repo[@]}") ;;
      fedora) cmd=(sudo dnf install -y "${repo[@]}") ;;
      debian) cmd=(sudo apt-get install -y "${repo[@]}") ;;
      suse) cmd=(sudo zypper --non-interactive install "${repo[@]}") ;;
      void) cmd=(sudo xbps-install -y "${repo[@]}") ;;
      alpine) cmd=(sudo apk add "${repo[@]}") ;;
    esac
  fi

  if [[ "${#cmd[@]}" -eq 0 && "${#aur[@]}" -eq 0 ]]; then
    [[ "${#repo[@]}" -gt 0 ]] && echo "Note: not installed: ${repo[*]}. Install them with your package manager, then run this again."
    return 0
  fi

  # every command above needs sudo, the AUR helpers included
  if ! command -v sudo >/dev/null 2>&1; then
    echo "Note: 'sudo' is not installed, so this installer cannot install packages. Continuing without them."
    if [[ "${#cmd[@]}" -gt 0 ]]; then
      echo "      To add them, run this as root, then run this installer again as your normal user:"
      echo "      ${cmd[*]:1}"
    fi
    return 0
  fi

  echo "GoldenGate needs some packages that are not installed. This would run:"
  [[ "${#cmd[@]}" -gt 0 ]] && echo "  ${cmd[*]}"
  [[ "${#aur[@]}" -gt 0 ]] && echo "  ${aur[*]}   (from the AUR, built on this computer)"
  # with "curl | bash" the standard input is the script itself, so ask on the terminal
  if ! { : < /dev/tty; } 2>/dev/null; then
    echo "There is no terminal to ask on, so nothing was installed. Continuing without them."
    return 0
  fi
  read -r -p "Install them now? [Y/n] " answer < /dev/tty
  if [[ ! "${answer}" =~ ^([yY]([eE][sS])?)?$ ]]; then
    echo "Continuing without them."
    return 0
  fi
  # a failure is not fatal: the steps below leave out what is missing and say so
  if [[ "${#cmd[@]}" -gt 0 ]]; then
    "${cmd[@]}" < /dev/tty || echo "Warning: the packages were not installed. Update your system first, then try again."
  fi
  if [[ "${#aur[@]}" -gt 0 ]]; then
    "${aur[@]}" < /dev/tty || echo "Warning: Klassy was not installed."
  fi
  hash -r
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
    0|0.0) echo "Tip: for round corners on GTK windows, set Corner Radius to 16 in the settings of Better Blur DX." ;;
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

  mkdir -p "${config}/goldengate" "$HOME/.local/bin"

  # accent colour and GTK: goldengate-sync, run by a systemd user path unit
  if [[ "${want_accent}" == "true" || "${want_gtk}" == "true" ]]; then
    rm -rf "${share}/kvantum" "${share}/gtk"
    mkdir -p "${share}/kvantum"
    cp -r "${SRC_DIR}/Kvantum/${THEME_NAME}" "${share}/kvantum/"
    cp "${SRC_DIR}/bin/goldengate-sync" "$HOME/.local/bin/goldengate-sync"
    chmod +x "$HOME/.local/bin/goldengate-sync"

    remember "${saved}" accentFromWallpaper "$(kreadconfig6 --file kdeglobals --group General --key accentColorFromWallpaper)"
    # Plasma puts the wallpaper's colour here, over one the user picked
    remember "${saved}" accentColor "$(own_value "${config}/kdeglobals" General AccentColor)"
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
      local variant="Light"
      desktop_is_dark && variant="Dark"
      if dbus_call org.kde.GtkConfig /GtkConfig org.kde.GtkConfig.setGtkTheme "string:${THEME_NAME}-${variant}"; then
        echo "Selected GTK theme '${THEME_NAME}-${variant}' (translucent windows: ${blur})."
      else
        echo "Note: choose '${THEME_NAME}-${variant}' under System Settings > Colors & Themes > GNOME/GTK Style."
      fi
      hint_blur_corners "${config}"
      share_theme_with_flatpaks "${data}" "${saved}"
    fi

    local autostart="${config}/autostart/goldengate-sync.desktop"
    local what="Kvantum$([[ "${use_gtk}" == true ]] && echo " and GTK")"
    if [[ -d /run/systemd/system ]]; then
      rm -f "${autostart}"
      mkdir -p "${config}/systemd/user"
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
        echo "The accent colour now follows your wallpaper in ${what}."
      else
        echo "Note: could not enable goldengate-sync.path; run ~/.local/bin/goldengate-sync after changing colours."
      fi
    else
      # no systemd (Void, Alpine, Artix, Devuan, ...): Plasma starts the watcher with the session
      mkdir -p "${config}/autostart"
      cat > "${autostart}" << AUTOEOF
[Desktop Entry]
Type=Application
Name=GoldenGate accent sync
Exec="${HOME}/.local/bin/goldengate-sync" --watch
OnlyShowIn=KDE;
NoDisplay=true
AUTOEOF
      echo "After you log in again, the accent colour follows your wallpaper in ${what}."
    fi
  fi

  # macOS switches, progress bars and menus for System Settings and other Qt Quick apps
  local envfile="${config}/plasma-workspace/env/goldengate.sh"
  if [[ "${want_switches}" == "true" ]]; then
    mkdir -p "${share}/qml" "$(dirname "${envfile}")"
    cp -r "${SRC_DIR}/qml/org" "${share}/qml/"
    cp "${SRC_DIR}/qml/goldengate-probe.qml" "${share}/goldengate-probe.qml"
    cat > "${envfile}" << 'ENVEOF'
# GoldenGate switches, progress bars and menus for Qt Quick apps. Delete this file to get KDE's back.
#
# The style builds on KDE's qqc2-desktop-style. If an update changes that in a way that breaks
# it, Qt Quick apps (System Settings among them) would fail to load. So after every change to
# qqc2-desktop-style or Kirigami, the style is loaded once, headless, at login. If that fails,
# it stays off until the next change and KDE's own style is used.
gg_data="${XDG_DATA_HOME:-$HOME/.local/share}/goldengate"
gg_state="${XDG_STATE_HOME:-$HOME/.local/state}/goldengate"
if [ -f "$gg_data/qml/org/goldengate/controls/qmldir" ]; then
  gg_key=""
  gg_base=""
  for gg_d in /usr/lib/qt6/qml /usr/lib64/qt6/qml /usr/lib/*/qt6/qml /run/current-system/sw/lib/qt-6/qml; do
    [ -e "$gg_d/org/kde/desktop/qmldir" ] && gg_base=yes
    for gg_f in "$gg_d/org/kde/desktop/qmldir" "$gg_d/org/kde/desktop/Switch.qml" "$gg_d/org/kde/desktop/SwitchDelegate.qml" "$gg_d/org/kde/desktop/Menu.qml" "$gg_d/org/kde/desktop/MenuItem.qml" "$gg_d/org/kde/desktop/MenuSeparator.qml" "$gg_d/org/kde/desktop/SpinBox.qml" "$gg_d/org/kde/kirigami/qmldir"; do
      [ -e "$gg_f" ] && gg_key="$gg_key $gg_f:$(stat -c %Y "$gg_f" 2>/dev/null)"
    done
  done
  # without KDE's own style there is nothing to build on
  gg_ok=yes
  [ -n "$gg_base" ] || gg_ok=no
  # the Qt 6 "qml" tool has another name on every distribution
  gg_qml=""
  for gg_f in qml6 qml-qt6 /usr/lib/qt6/bin/qml /usr/lib64/qt6/bin/qml /usr/lib/*/qt6/bin/qml /run/current-system/sw/bin/qml; do
    command -v "$gg_f" >/dev/null 2>&1 && { gg_qml=$gg_f; break; }
  done
  if [ "$gg_ok" = yes ] && [ -n "$gg_qml" ]; then
    if [ "$(cat "$gg_state/style-check" 2>/dev/null | sed 1d)" = "$gg_key" ]; then
      [ "$(head -n 1 "$gg_state/style-check")" = ok ] || gg_ok=no
    else
      if QT_QPA_PLATFORM=offscreen QT_QUICK_BACKEND=software \
         QT_QUICK_CONTROLS_STYLE=org.goldengate.controls \
         QML_IMPORT_PATH="$gg_data/qml" \
         timeout 20 "$gg_qml" "$gg_data/goldengate-probe.qml" >/dev/null 2>&1; then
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
unset gg_data gg_state gg_key gg_base gg_qml gg_d gg_f gg_ok gg_res
ENVEOF
    if ! has_qml_tool; then
      echo "Note: no Qt 6 'qml' tool found, so the switches are not checked after Plasma updates. If System"
      echo "      Settings ever stops opening, delete ${envfile}."
    fi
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
    --apply)
      want_apply="true"
      shift
      ;;
    --no-apply)
      want_apply="false"
      shift
      ;;
    --deps)
      want_deps="true"
      shift
      ;;
    --no-deps)
      want_deps="false"
      shift
      ;;
    --force)
      force="true"
      shift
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

if [[ -z "${dest}" ]]; then
  [[ "${force}" == "true" ]] || require_plasma6
  # immutable distributions and NixOS: the system folders cannot be written
  if [[ "$UID" -eq "$ROOT_UID" ]] \
    && ! { mkdir -p /usr/share/color-schemes && [[ -w /usr/share/color-schemes ]]; } 2>/dev/null; then
    echo "ERROR: /usr is read-only on this system, so there is no system-wide install."
    echo "       Run ./install.sh as your normal user. Nothing was changed."
    exit 1
  fi
fi

# the parts outside the theme folders: only in a normal install, under the usual name, as a normal user
full_setup="false"
[[ -z "${dest}" && "${name:-${THEME_NAME}}" == "${THEME_NAME}" && "$UID" -ne "$ROOT_UID" ]] && full_setup="true"

if [[ "${full_setup}" == "true" ]]; then
  [[ "${want_deps}" == "true" ]] && offer_packages
  save_core_config
  [[ "${want_apply}" == "true" ]] && command -v kwriteconfig6 >/dev/null 2>&1 && save_look
fi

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
    select_kvantum
    [[ "${want_apply}" == "true" ]] && command -v kwriteconfig6 >/dev/null 2>&1 && apply_look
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
