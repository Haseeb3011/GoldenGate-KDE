# Install and uninstall

How the installer works, exactly what it touches, and how uninstall puts it back. This file is the
contract: if the scripts change, this file changes in the same commit.

## Entry points

| Command | What it does |
| --- | --- |
| `./install.sh` | Core only: theme files, Klassy preset, Kvantum selection, window buttons set once |
| `./install.sh --extras` | Core plus the three extras |
| `./install.sh --accent` / `--gtk` / `--switches` | Single extras (`--gtk` includes `--accent`) |
| `./install.sh --apply` | Also selects the global theme |
| `./install.sh --deps` | First offers to install missing packages |
| `./install.sh --force` | Skips the Plasma 6 check |
| `./uninstall.sh` | Everything: theme, extras, and the settings the installer changed |
| `./uninstall.sh --extras` | Only the extras; the theme stays |
| `get.sh` | Downloads the repo as a tarball to a temp folder and runs the above. **Installs the extras, offers missing packages and selects the theme by default**; `--core`, `--no-deps` and `--no-apply` skip these; `--uninstall` removes |

`get.sh` environment: `GG_REF` (branch or tag), `GG_SHA256` (verify the download), `GG_URL` (tarball
mirror or `file://`), `GG_REPO`. Run as root, `install.sh` installs the theme files system-wide (`/usr`) and
nothing else; the user-account parts need a normal user.

## Checks before anything changes

A normal or root install (not `-d DIR`) stops with a message, changing nothing, when:

- **Plasma is older than 6** (Debian 12, Ubuntu 24.04, Linux Mint). The version comes from the login session file
  (`wayland-sessions/plasma*.desktop`); `plasmashell` is not started ([DEV-13](issues.md#dev-13)).
- **no Plasma 6 is found at all:** no session file and no `kwriteconfig6`. `--force` skips both checks.
- **run as root where `/usr` is read-only** (NixOS, Fedora Atomic, SteamOS, MicroOS).

`bash` is required, also for `get.sh`. Alpine does not install it by default.

## What the installer changes

The paths below are the defaults. With `XDG_DATA_HOME` or `XDG_CONFIG_HOME` set, `~/.local/share` and `~/.config` are
those folders instead. `-d DIR` always means `DIR/.local/share` and `DIR/.config`, and nothing outside `DIR`.

### Files it copies (core)

| What | User install | Root install |
| --- | --- | --- |
| Plasma styles | `~/.local/share/plasma/desktoptheme/GoldenGate-*` | `/usr/share/plasma/desktoptheme` |
| Global themes | `~/.local/share/plasma/look-and-feel/org.goldengate.*` | `/usr/share/plasma/look-and-feel` |
| Panel layouts | `~/.local/share/plasma/layout-templates/` | `/usr/share/plasma/layout-templates` |
| Colour schemes | `~/.local/share/color-schemes/` | `/usr/share/color-schemes` |
| Kvantum | `~/.config/Kvantum/GoldenGate/` | `/usr/share/Kvantum` |
| Aurorae | `~/.local/share/aurorae/themes/` | `/usr/share/aurorae/themes` |
| Wallpapers | `~/.local/share/wallpapers/` | `/usr/share/wallpapers` |

`prune_missing_icon_defaults` edits the installed global theme's `defaults` file when the MacTahoe icon or
cursor theme is not installed ([GG-010](issues.md#gg-010)). `use_aurorae_without_klassy` makes it name our Aurorae
frame when Klassy is missing; installing again after Klassy puts Klassy back.

### Settings it changes (core, normal user only)

| Setting | Where | Saved to restore? |
| --- | --- | --- |
| Klassy preset imported, then applied | `~/.config/klassy/windecopresetsrc`, `klassyrc` | yes: `klassyrc.before-goldengate-<date>` or `-none` |
| One Klassy window exception (opaque title bar for apps Kvantum keeps opaque) | `klassyrc` `[Windeco Exception N]` | removed by uninstall |
| KWin buttons and borders | `kwinrc [org.kde.kdecoration2]` (written by Klassy apply) | yes: `previous` `kwin.*` keys |
| Kvantum theme | `~/.config/Kvantum/kvantum.kvconfig` `theme=` | yes: `previous` `kvantum=` |
| Window button layout for Chromium browsers | gsettings `org.gnome.desktop.wm.preferences button-layout` | yes: `previous` `buttonlayout=` |
| Window button layout for GTK apps | `gtk-3.0` and `gtk-4.0` `settings.ini`, only if the file exists | yes: `previous` `gtkbuttons3.0` and `gtkbuttons4.0` |

### Global theme (`--apply`)

Plasma writes `~/.config/kdedefaults/` and **deletes the user's own value** for everything the theme sets. So before the
first time, `save_look` stores in `~/.config/goldengate/look/`:

| File | Holds |
| --- | --- |
| `before` | the user's own value of each key in `LOOK_KEYS` (`=value`, or `-` if it was not set) |
| `after` | the same keys right after applying, to see later what the user changed |
| `colours` | the colour groups of `kdeglobals` |
| `kdedefaults/` | a copy of that folder |

Dark or light comes from the window background colour in use. With automatic light and dark mode on, both sides are set
to GoldenGate and the mode stays on. If GoldenGate is already selected, nothing is applied, so the user's changes stay.
Kvantum is selected first, because running apps load it as soon as the theme changes ([GG-036](issues.md#gg-036)).

### Packages (`--deps`)

| System | Command | Klassy |
| --- | --- | --- |
| Arch family | `sudo pacman -S --needed --noconfirm` | from the repositories if there, else `paru` or `yay` (AUR) |
| Fedora family | `sudo dnf install -y` | link only |
| Debian, Ubuntu, neon | `sudo apt-get install -y` | link only |
| openSUSE | `sudo zypper --non-interactive install` | link only |
| Void | `sudo xbps-install -y` | link only |
| Alpine, postmarketOS | `sudo apk add` | link only |

It looks for Kvantum and Klassy, plus `python3`, `sassc` and the Qt 6 `qml` tool if an extra needs them. It asks once on
`/dev/tty` (with `curl | bash` the standard input is the script). Without `sudo`, without a terminal, after a "no", on an
unknown or read-only system, or if the command fails, the install goes on without them. Uninstall does not remove packages.

Package names that differ:

| | Arch | Fedora | Debian, Ubuntu | openSUSE | Void | Alpine |
| --- | --- | --- | --- | --- | --- | --- |
| Kvantum | `kvantum` | `kvantum` | `qt6-style-kvantum` | `kvantum-qt6` | `kvantum` | `kvantum` |
| `qml` tool (`--switches`) | `qt6-declarative` | `qt6-qtdeclarative-devel` | `qml-qt6` | `qt6-declarative-tools` | `qt6-declarative` | `qt6-qtdeclarative-dev` |
| Python | `python` | `python3` | `python3` | `python3` | `python3` | `python3` |

### Extras

| Extra | Adds |
| --- | --- |
| `--accent` | `~/.local/bin/goldengate-sync`, `~/.local/share/goldengate/` (pristine Kvantum copy), `~/.config/goldengate/sync.conf`, state in `~/.local/state/goldengate/`, and what runs the script (below). Turns on `kdeglobals [General] accentColorFromWallpaper`. Needs python3. |
| `--gtk` | GTK sources in `~/.local/share/goldengate/gtk`, built themes in `~/.local/share/themes/GoldenGate-{Light,Dark}`, `~/.config/gtk-4.0/goldengate.css` and one `@import` line in `~/.config/gtk-4.0/gtk.css`. Selects the GTK theme through kde-gtk-config (`org.kde.GtkConfig`). Needs `sassc`. Also the Flatpak access below. |
| `--switches` | `~/.config/plasma-workspace/env/goldengate.sh`, `~/.local/share/goldengate/qml`, the probe. |

What runs `goldengate-sync` ([D-23](design-decisions.md#d-23)):

| System | Added | When it runs |
| --- | --- | --- |
| with systemd | `~/.config/systemd/user/goldengate-sync.{path,service}` | at once, whenever `kdeglobals` or `kwinrc` changes |
| without (Void, Alpine, Artix, Devuan) | `~/.config/autostart/goldengate-sync.desktop` | from the next login: `goldengate-sync --watch` looks every 2 s and ends with the session |

The login script of `--switches` uses the style only if KDE's `qqc2-desktop-style` is found. It loads it once with the
Qt 6 `qml` tool, whatever the distribution calls it; without that tool the style is used unchecked, and the installer
says so. It checks again whenever one of the KDE files the style builds on changes, the menu files included.

`--gtk` also changes one setting outside the theme ([D-17](design-decisions.md#d-17)), and only if the theme was built:

| Setting | Where | When |
| --- | --- | --- |
| Read-only access to `xdg-config/gtk-4.0` and `xdg-data/themes` | `~/.local/share/flatpak/overrides/<app>`, through `flatpak override --user` | for each installed Flatpak app on `org.gnome.Platform`, unless it has the access or the user refused one of the folders |

## The saved-settings file

`~/.config/goldengate/previous` is written once, the first time each value is seen, and never overwritten
(`remember` in `install.sh`). A second install therefore cannot replace "what you had before" with
GoldenGate's own values ([GG-022](issues.md#gg-022)).

| Key | Written by | Meaning |
| --- | --- | --- |
| `kvantum=` | core | the Kvantum theme before |
| `buttonlayout=` | core | the gsettings button layout before |
| `gtkbuttons3.0=` `gtkbuttons4.0=` | core | the GTK `gtk-decoration-layout` before, or `unset` |
| `kwin.ButtonsOnLeft=` `ButtonsOnRight=` `BorderSize=` `BorderSizeAuto=` | Klassy step, first install only | KWin values before, or `unset` |
| `accentFromWallpaper=` | `--accent` / `--gtk` | the accent-from-wallpaper setting before (empty means it was not set) |
| `accentColor=` | `--accent` / `--gtk` | the user's own accent colour before (`=value`, or `-`) |
| `gtk=` | `--gtk` | the GTK theme before |
| `flatpak.<app>=` | `--gtk` | the folder entries **added** for that app, separated by a space |

The `flatpak.` lines are deleted from the file when the extras are removed, so a later install saves them afresh.

Klassy's own backup is separate: `~/.config/klassy/klassyrc.before-goldengate-<timestamp>`, made once.
The suffix `-none` is an empty marker meaning there was no `klassyrc` before; uninstall then deletes the
file Klassy created.

## Uninstall restore matrix

| Item | Restored to |
| --- | --- |
| Theme folders, Kvantum, Aurorae, wallpapers, layouts, colour schemes | removed |
| Klassy preset and window exception | removed |
| `klassyrc` | the backup (or deleted for `-none`), then the backup is removed |
| `kwinrc` buttons and borders | the saved values, or deleted if they were unset |
| Kvantum theme | the saved theme, or the key deleted |
| Chromium and GTK button layout | the saved values, each file as it was |
| Accent from wallpaper | the saved value, or the key deleted if it was unset |
| Accent colour | the saved colour, or removed if there was none |
| Global theme (after `--apply`) | the previous theme, then the user's own values on top. A value the user changed after installing is kept. If another global theme is selected by now, nothing is touched |
| GTK theme | the saved theme (Breeze if none was saved) |
| Flatpak access | only the entries the installer added are removed; the file too, if nothing else is in it |
| Sync script, systemd units or autostart entry, env hook, GTK themes, `~/.local/share/goldengate`, state | removed |
| Empty files the installer created (`kvantum.kvconfig`, `gtk-4.0/gtk.css`, empty systemd and env folders) | removed |

Not touched: installed packages, icon and cursor themes, anything the user installed, `windecopresetsrc` (Klassy's own file,
which also holds Klassy's factory presets).

`uninstall.sh --extras` runs only the extras part. It also copies the pristine Kvantum files back, because
the sync had re-tinted them.

## Verifying it

[testing.md](testing.md#install-round-trip-test) has the round-trip test: seed a throwaway home with
realistic settings, install twice, uninstall, and compare with the original. The result must be identical
apart from line order. [`tools/distro-test.sh`](../tools/distro-test.sh) runs it on other distributions.
