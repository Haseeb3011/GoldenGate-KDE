GoldenGate KDE Theme
======

**GoldenGate** is a KDE Plasma 6 theme in the style of macOS Golden Gate: one glass material shared by
the menu bar, dock, popups and window chrome, rounded windows, and traffic-light window buttons, in
light and dark.

It is a fork of [MacTahoe KDE](https://github.com/vinceliuice/MacTahoe-kde) by
[Vince Liuice](https://github.com/vinceliuice). MacTahoe's artwork and structure are the starting
point; GoldenGate reworks how the pieces fit together so that Plasma, Qt apps, System Settings and GTK
apps look like one system.

## Preview

![GoldenGate Dark](plasma/look-and-feel/org.goldengate.GoldenGate-Dark/contents/previews/fullscreenpreview.jpg)
![GoldenGate Light](plasma/look-and-feel/org.goldengate.GoldenGate-Light/contents/previews/fullscreenpreview.jpg)

## How it differs from MacTahoe KDE

- **One glass material.** Popups, tooltips and windows share one outline and see-through look. The dock is clearer,
  with a light rim along its top and bottom like the macOS dock. The dark black outlines of the original are gone.
- **A slim menu bar.** A top panel has the dock's shape and light edge with a stronger shade, so its text stays
  readable on any wallpaper. The theme's desktop layout makes it 32 px high.
- **Rounded windows with traffic lights.** A Klassy preset gives rounded corners on all four sides and
  close, minimize and maximize buttons in Golden Gate's colours, on the right, grey in a window you are not
  using. GTK apps get the same buttons. Dolphin gets a Kvantum-only look with a glass sidebar and toolbar over
  an opaque file area.
- **Consistent controls.** Switches, progress bars, sliders, checkboxes and radio buttons share one
  design in Plasma popups, Kvantum apps and System Settings. MacTahoe had three different switches. Sliders
  have macOS sizes, dot tick marks and white squircle handles that turn into a clear glass lens while you drag
  them.
- **One button and field design.** Buttons and text fields are the same height and shape in Qt apps, GTK apps
  and Plasma widgets, with white (in Dark: dark) bordered fields and a soft focus ring.
- **macOS-style menus.** A solid accent highlight with rounded corners, a tick for what is on, a thin arrow for
  submenus, and a menu fill that stays readable over white or black windows.
- **macOS-style pop-ups.** Those of the menu bar float below it with four rounded corners; tooltips are small; text
  stays readable over white or black windows.
- **Toolbar buttons in capsules.** As on macOS, neighbouring toolbar buttons in Qt and GTK apps share one
  round-ended shape, and the selected one is marked in grey.
- **Tabs like macOS.** The tabs of a Qt or GTK app sit in one grey capsule that ends with them, with a round pill
  on the selected one, and Plasma widgets mark it the same way.
- **Lists and sidebars.** In Qt and GTK apps the selected row is filled with the accent and rounded, as on macOS,
  and trees have thin chevrons instead of branch lines.
- **macOS-style scrollbars.** A grey pill that widens under the pointer, the same in Qt apps, GTK apps and Plasma.
- **macOS-style drop-downs and spin boxes.** Chevrons on drop-downs, small stacked arrows in spin boxes, and the same
  slim progress bar everywhere.
- **Windows behind stay readable.** Their text keeps its full strength, and selections and controls turn grey, as in
  macOS. Selections in System Settings and in Dolphin's sidebar keep the accent; a theme cannot change them.
- **One loading spinner.** Eight grey spokes, as on macOS, in the Plasma panel and popups and on the login
  splash. With the extras, GTK apps and Qt Quick apps such as System Settings use it too.
- **Optional extras.** The theme itself is plain files. If you want, the accent can follow your wallpaper
  in Plasma, Kvantum and GTK, and a GTK 3 / GTK 4 theme (built from the MacTahoe GTK theme, including
  libadwaita apps) and the same switches and menus in System Settings can be added. See [Extras](#extras).
- **Readable dark mode.** Secondary text, links, visited links and error colours meet a 4.5:1 contrast
  in both colour schemes.
- **Safe to install.** It never switches you to icon or cursor themes you do not have, backs up your
  Klassy settings, and `./uninstall.sh` puts back what it replaced.

## What's included

**Core** (installed by default):

| Component | Installed as |
| --- | --- |
| Plasma style (panels, dock, popups, tooltips) | `GoldenGate-Light`, `GoldenGate-Dark` |
| Global theme (look-and-feel) | `org.goldengate.GoldenGate-Light`, `org.goldengate.GoldenGate-Dark` |
| Color schemes | `GoldenGateLight`, `GoldenGateDark` |
| Kvantum application style | `GoldenGate`, `GoldenGateDark` |
| Window decoration | Klassy preset `GoldenGate` (recommended), or Aurorae `GoldenGate-Light/Dark` (fallback, also at 1.25x and 1.5x) |
| Panel layouts | `GoldenGate Dock`, `GoldenGate Panel` |
| Wallpapers | `GoldenGate`, `GoldenGate-Light`, `GoldenGate-Dark` |

**Separate:** a [login theme for SDDM](sddm/README.md). It does not work with Plasma's new login screen (Plasma Login
Manager), or with SDDM on Plasma 6.8. See [Login screen](#login-screen).

**Extras** (only with the options below): accent colour from the wallpaper, a GTK 3 / GTK 4 style
(`GoldenGate-Light`, `GoldenGate-Dark`), and switches, progress bars, spinners and menus for System Settings and other
Qt Quick apps (`org.goldengate.controls`).

## Requirements

Core:

- KDE Plasma 6 (not Plasma 5). The theme is made for Wayland.
- [Kvantum](https://github.com/tsujan/Kvantum/blob/master/Kvantum/INSTALL.md#distributions), for the application style
- [Klassy](https://github.com/paulmcauley/klassy), for the window decoration. See [which distributions have it](#which-distributions)

Klassy is needed for rounded corners at the bottom of windows. An Aurorae decoration cannot clip
a window's contents, so with the Aurorae fallback the bottom corners of most windows stay square.

Extras, only if you ask for them: `python3` for the accent colour and `sassc` for GTK. The Qt 6 `qml` tool is optional;
it checks the switches after Plasma updates. The installer itself is a `bash` script.

The one-line install offers to install what is missing. Klassy is the exception outside Arch: install it from
[its own page](https://github.com/paulmcauley/klassy#installation).

## Which distributions

Any Linux distribution with Plasma 6. On Plasma 5 (Debian 12, Ubuntu 24.04, Linux Mint) or without Plasma the installer
says so and changes nothing.

| Distribution | Offers missing packages | Klassy (rounded window corners) | Installer tested |
| --- | --- | --- | --- |
| Arch, CachyOS, EndeavourOS, Manjaro | yes | AUR | yes (Arch-based) |
| Fedora and relatives | yes | [Klassy's repository](https://software.opensuse.org/download.html?project=home%3Apaulmcauley&package=klassy) | container (Fedora 45) |
| Ubuntu 26.04 and later | yes | Klassy's repository | container (26.04) |
| Debian testing and unstable | yes | Klassy's repository | |
| Debian 13, Ubuntu 25.04 and 25.10 | yes | no package: simpler window frame | container (Debian 13) |
| openSUSE | yes | Klassy's repository | container (Tumbleweed) |
| Void | yes | build it yourself | container |
| Alpine, postmarketOS | yes | build it yourself | container (edge) |
| NixOS, Gentoo | no: install them yourself | nixpkgs, Gentoo's GURU | no |
| Fedora Atomic (Kinoite, Bazzite), SteamOS, MicroOS | no: install them your system's way | | no |

- **Without Klassy** you get the whole theme with a simpler window frame: the bottom corners of most windows stay square.
  The current Klassy needs Plasma 6.6 or later. Klassy's packages change; check its page for your version.
- **"Container"** means install, extras and uninstall were run and compared there. How the desktop *looks* has only been
  checked on an Arch-based system.
- **Without systemd** (Void, Alpine, Artix, Devuan) the accent follows the wallpaper from your next login.
- **Alpine** needs `bash` first: `apk add bash`.
- **Read-only systems** can use the normal install, not the system-wide one for the login screen.

## Installation

### One line

```sh
curl -fsSL https://raw.githubusercontent.com/Haseeb3011/GoldenGate-KDE/main/get.sh | bash
```

It needs `bash`, `tar` and `curl` or `wget`. It installs the theme **and the [extras](#extras)** (accent colour from the wallpaper, the GTK theme and
the System Settings switches and menus). It also:

- **offers to install missing packages.** It shows the command and asks once, then uses `pacman`, `dnf`, `apt`,
  `zypper`, `xbps` or `apk`; on Arch, Klassy comes from the AUR through `paru` or `yay`. If you say no, it goes on without them.
- **selects the GoldenGate global theme,** dark or light like your desktop is now. Your panels and wallpaper stay as they
  are. Your icons and cursor change only if the MacTahoe ones are installed. Uninstalling puts your previous theme back.

Log out and in once afterwards. Add `--no-deps` or `--no-apply` to leave either out. For the theme only, without extras:

```sh
curl -fsSL https://raw.githubusercontent.com/Haseeb3011/GoldenGate-KDE/main/get.sh | bash -s -- --core
```

Other options go after `bash -s --`. If you pick extras yourself (`--accent`, `--gtk`, `--switches`), only
those are installed. To remove it again: `... | bash -s -- --uninstall`, or `--uninstall --extras` to
remove only the extras.

The script downloads this repository to a temporary folder, runs `install.sh` from there and deletes the
folder; it changes nothing else. To pin a version, set `GG_REF=<release tag>` for `bash`, as in `curl ... | GG_REF=v1.0.0 bash`, and add
`GG_SHA256=<checksum of the tarball>` to have the download verified. If you would rather read it first,
download `get.sh` and open it, or use the clone method below.

### From a clone

A clone installs only the core unless you ask for more. `./install.sh --extras --deps --apply` does the same as the one
line above.

```sh
git clone https://github.com/Haseeb3011/GoldenGate-KDE.git
cd GoldenGate-KDE
./install.sh
```

Run it as your normal user. It copies the theme files, and also:

1. imports the `GoldenGate` Klassy preset (when Klassy is installed);
2. saves your current Klassy settings once, as `~/.config/klassy/klassyrc.before-goldengate-<date>`
   (running the installer again does not replace them), then applies the preset;
3. adds one Klassy window exception that gives an opaque title bar to the apps Kvantum keeps
   opaque (Kate, KWrite, VLC, digiKam and others), so their title bar matches the window;
4. selects the Kvantum theme (`kvantum` and `kvantum-dark` then follow light and dark mode);
5. sets the window button layout once for GTK apps and Chromium browsers such as Brave, so their title
   bars match.

It installs no script and no service. Then select the global theme in **System Settings → Colors &
Themes → Global Theme**, or let the installer do it with `--apply`.

| Option | Meaning |
| --- | --- |
| `-c, --color light\|dark` | Install only one variant (default: both) |
| `-n, --name NAME` | Install under another name (default: `GoldenGate`) |
| `-d, --dest DIR` | Install to another directory |
| `-k, --klassy-import-only` | Import the Klassy preset without applying it |
| `--apply` | Select the global theme, dark or light like your desktop is now |
| `--deps` | Offer to install missing packages first |
| `--force` | Install even if Plasma 6 is not found |
| `--no-apply`, `--no-deps` | Leave these out of the one-line install |
| `--accent` | Extra: the accent follows the wallpaper in Plasma and Kvantum |
| `--gtk` | Extra: a GTK 3 / GTK 4 theme in the same accent (includes `--accent`) |
| `--gtk-blur on\|off` | Translucent GTK windows (default: on if a force-blur effect is enabled) |
| `--switches` | Extra: switches, progress bars, spinners and menus in System Settings and other Qt Quick apps |
| `--extras` | All three extras |

## Extras

Without extras the accent is the Golden Gate blue from the colour scheme. (If you turned on *accent colour
from wallpaper* in System Settings yourself, Plasma follows it but Kvantum stays blue, which is what `--accent` fixes.) The extras are helpers that live in your
user account, so they are off unless you ask for them. `./uninstall.sh --extras` removes them again and
leaves the theme.

- **`--accent`** turns on *accent colour from wallpaper* and installs `~/.local/bin/goldengate-sync` with a
  user systemd path unit (without systemd: an autostart entry). When the accent changes it re-tints the Kvantum theme
  to match. On a light accent, such as yellow or orange, it writes black text on the highlight.
- **`--gtk`** also builds the GTK theme with `sassc` in the same accent, selects it, and links it for
  libadwaita apps. The sync script rebuilds it when the accent or light/dark mode changes.
  Running apps pick the change up when restarted. It also lets your
  installed GNOME Flatpak apps read the theme; see [GTK apps and blur](#gtk-apps-and-blur).
- **`--switches`** adds the macOS switch, progress bar, spinner and menus for Qt Quick apps through
  `~/.config/plasma-workspace/env/goldengate.sh`. Log out and in once. Delete that file to go back to
  KDE's. The switches and menus are KDE's own with new indicators and backgrounds; the style copies
  no KDE code and uses no private API. As a safety net, the login script loads the style once, headless, after each qqc2-desktop-style or Kirigami update, and switches itself off if that
  fails, so a Plasma update can't leave System Settings broken. The check needs the Qt 6 `qml` tool; without it the
  style is used unchecked, and the installer says so.

To remove everything:

```sh
./uninstall.sh
```

This removes the theme, the extras if you installed them, and the Klassy preset and window exception,
and puts back what the installer changed: your previous global theme (if the installer selected GoldenGate), Kvantum and
GTK theme, accent setting, window buttons and Klassy settings. Packages it installed stay. Installed icon and cursor themes, and anything you installed yourself, are
left alone.

## Recommendations

- **Blur.** The glass needs a blur effect. KWin's built-in blur works for apps that ask for blur. To also
  blur GTK and other apps that do not ask, use a force-blur effect such as
  [Better Blur DX](https://github.com/xarblu/kwin-effects-better-blur-dx):

  **System Settings → Window Management → Desktop Effects → Better Blur DX**, then in its settings, under
  **Force blur**, choose `Blur all except matching` and leave the list of window classes empty. Set **Corner
  Radius** to 16 so the blur follows the rounded corners of GTK windows.

- **Icons and cursors.** The global theme expects the MacTahoe [icon theme](https://github.com/vinceliuice/MacTahoe-icon-theme)
  and [cursor theme](https://github.com/vinceliuice/MacTahoe-icon-theme/tree/main/cursors) by Vince Liuice.
  If one is missing, the installer leaves it out of the global theme, so your current icons or cursor stay.
  Install them first if you want the full macOS look.

## Login screen

Which one you have depends on your system; both need root.

**Plasma's own login screen** (Plasma Login Manager, used by newer Plasma versions) has no login themes. It can only take
over your wallpaper, colours, Plasma style, fonts and cursor, and only from themes that are installed for the
whole system:

1. Install and select GoldenGate for your user as above.
2. From a clone, run `sudo ./install.sh`. This puts a second copy of the theme files in `/usr/share`.
3. Open **System Settings → Login Screen**, press **Apply Plasma Settings…** and confirm.
4. Choose the wallpaper there under **Configure Appearance…**.

Run step 2 again after updating the theme, or the login screen keeps the old version. To undo it, use the reset option in
the same dialog and run `sudo ./uninstall.sh`. The system-wide install and uninstall are tested; the look of the login
screen itself is not yet, so reports are welcome.

**SDDM** can use the theme in [sddm/](sddm/README.md), but not on Plasma 6.8: that version removed a part the theme
needs ([GG-035](docs/issues.md#gg-035)).

## GTK apps and blur

This applies to the `--gtk` extra. GTK apps do not ask the compositor for blur, so the glass look needs an effect that blurs windows by
itself, such as [Better Blur DX](https://github.com/xarblu/kwin-effects-better-blur-dx) with *Blur all except
matching*. With such an effect enabled, the installer builds the translucent GTK variant. Without one,
GTK windows stay nearly opaque.

- **Corners.** GTK apps don't tell the compositor how round they are, so the blur can show as a square behind each
  corner. To fix it, set the corner radius in your blur effect to **16**, the radius of the theme's GTK windows. In
  Better Blur DX: **System Settings → Window Management → Desktop Effects → Better Blur DX → Corner Radius**. The
  installer leaves this to you because it belongs to the effect, not the theme. Other force-blur effects have their
  own setting, if they support it.
- **Flatpak apps** can't see your theme files. The installer gives the installed apps that use the GNOME runtime
  read-only access to `~/.config/gtk-4.0` and `~/.local/share/themes`. For an app you install later, run
  `./install.sh --gtk` again, or:

  ```sh
  flatpak override --user --filesystem=xdg-config/gtk-4.0:ro --filesystem=xdg-data/themes:ro <app id>
  ```

`./uninstall.sh --extras` takes the access given by the installer back.

## Known limits

- A toolbar button with a hidden menu, such as Back and Forward in Dolphin, has a small arrow. Press and hold the
  button to open the menu.
- Toolbar capsules touch the widget next to them, such as Dolphin's location bar, and the installer does not change
  any app's toolbar. To add space after the location bar: **Settings → Configure Toolbars…**, add
  **--- separator ---**, move it just below **Location Bar**, then open Dolphin again.
- The SDDM login theme does not work on Plasma 6.8. See [Login screen](#login-screen).
- The blur has one corner radius for all GTK windows. Apps that don't use the theme have smaller corners, so a
  translucent one can have a sliver without blur at each corner.
- The dock's unread badge and its progress track are drawn by Plasma's Task Manager, not by the theme; the
  progress bar uses the accent colour. Third-party docks draw their own.
- A partially checked box in a Plasma popup shows a faded check; apps show a dash. Plasma decides that.
- Without a blur effect, Plasma popups are plain see-through tint.

## Panel layout used in the previews

Add the two panels from **Add Panel**, then use the settings shown. The layouts set the same themselves.

![panel_settings](panel_settings.jpg)

## Documentation

How it is built, every bug found and how it was fixed, how to test it and how to release it are in
[docs/](docs/README.md). Start with [architecture](docs/architecture.md) and
[install and uninstall](docs/install-and-uninstall.md). To report a problem or contribute, see
[docs/contributing.md](docs/contributing.md).

## Credits and license

The SDDM login theme in `sddm/` is derived from MacTahoe's, which builds on KDE's Breeze login theme
(LGPL-2.0-or-later; see the copyright headers in its files).

The wallpapers are original artwork, drawn by `tools/make-wallpapers.py` (CC-BY-SA-4.0).

The GTK styles in `gtk/` come from [MacTahoe GTK theme](https://github.com/vinceliuice/MacTahoe-gtk-theme) (MIT, see `gtk/COPYING`).

GoldenGate KDE is maintained by [Haseeb Karim](https://github.com/Haseeb3011). It is a fork of
[MacTahoe KDE](https://github.com/vinceliuice/MacTahoe-kde) by
[Vince Liuice](https://github.com/vinceliuice). If you like the original work, you can support its
author at [paypal.me/vinceliuice](https://www.paypal.me/vinceliuice).

Licensed under the GNU LGPL v3, as is the original. See [LICENSE](LICENSE). The GTK styles keep their MIT license, and the
wallpapers are CC-BY-SA-4.0.
