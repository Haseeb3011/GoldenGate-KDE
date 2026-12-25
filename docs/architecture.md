# Architecture

GoldenGate is a KDE Plasma 6 theme in the style of macOS Golden Gate. It is a fork of
[MacTahoe KDE](https://github.com/vinceliuice/MacTahoe-kde) by Vince Liuice, reworked so that Plasma, Qt
apps, System Settings and GTK apps look like one system.

The design has three layers. Each layer is optional on top of the one before it.

```
 Core     plain files Plasma, KWin, Kvantum and Klassy read.     No script runs. No service.
 Klassy   one preset for the window decoration.                  Needs Klassy installed.
 Extras   helpers in the user's account: accent sync, GTK, Qt Quick switches. Opt-in.
```

## Repository layout

```
install.sh  uninstall.sh  get.sh   the entry points (see install-and-uninstall.md)
plasma/
  desktoptheme/GoldenGate-{Dark,Light}/   Plasma style: panel, dock, popups, tooltips (SVGZ)
  desktoptheme/icons/                     76 Plasma status icons, copied into each style at install
  look-and-feel/org.goldengate.GoldenGate-{Dark,Light}/   global themes (see below)
  layout-templates/org.goldengate.desktop.{Dock,Panel}/   the two panels
color-schemes/GoldenGate{Dark,Light}.colors
Kvantum/GoldenGate/        GoldenGate (light) and GoldenGateDark: SVG + kvconfig
klassy/GoldenGate.klpw     Klassy window-decoration preset
aurorae/                   fallback decoration, at 1x, 1.25x and 1.5x
wallpapers/                GoldenGate, GoldenGate-Light, GoldenGate-Dark
sddm/                      login theme for SDDM 5 and 6 (its own install.sh, needs root)
gtk/                       sources of the GTK 3/4 theme (sass + assets), built on the user's machine
qml/                       the Qt Quick style org.goldengate.controls and a login-time probe
bin/goldengate-sync        the accent/GTK/button sync script (extras)
tools/make-slider-handles.py       draws the slider handles for Kvantum, the Plasma style and GTK (re-runnable)
tools/make-corners.py      draws the continuous corners of the Plasma pop-ups and panels, the pop-up and tooltip fill and the tooltip shape (re-runnable)
tools/make-window-buttons.py  draws the GTK window buttons in the colours of the Klassy preset (re-runnable, needs Pillow)
tools/make-controls.py     draws buttons, fields, tool buttons, checkboxes, radios, switches, menus, list rows and tree chevrons, scrollbars, slider tracks, tabs, the drawings of a window behind, progress bars, pop-up and stepper arrows, and the GTK tab images (re-runnable)
tools/make-menubar.py      draws the Plasma top panel from the panel drawing, with a stronger tint (re-runnable)
tools/make-wallpapers.py   draws the wallpapers and the splash and login backgrounds (re-runnable)
tools/roundtrip.sh         install and uninstall round trip, in a throwaway home (dev only)
tools/distro-test.sh       the round trip in containers of other distributions (dev only)
tools/preview/             screenshot harness for checking changes (dev only, never installed)
docs/                      this documentation
```

## The pieces

### Plasma style, `GoldenGate-{Dark,Light}`

SVGZ files in `widgets/`, `dialogs/` and `solid/`. This is the glass material: one tint and one outline
shared by the panel, the dock, popups and tooltips. `solid/` is the variant Plasma uses when blur is off
or translucency is disabled. The `icons/` folder inside each installed style comes from
`plasma/desktoptheme/icons/`; those are the monochrome status icons Plasma draws in the system tray.

### Global theme (look-and-feel)

`org.goldengate.GoldenGate-{Dark,Light}` is what the user picks under *Global Theme*. Its
`contents/defaults` decides what applying it sets:

- colour scheme `GoldenGateDark` or `GoldenGateLight`;
- Plasma style `GoldenGate-Dark` or `GoldenGate-Light`;
- widget style `kvantum-dark` or `kvantum` (`kvantum-dark` makes Kvantum use its dark variant);
- window decoration: Klassy, buttons on the right (`ButtonsOnRight=IAX`: minimize, maximize, close);
- icon theme and cursor theme `MacTahoe-dark` / `MacTahoe-light`. These are separate downloads, so
  `install.sh` deletes those two blocks from the installed copy when the themes are missing
  ([GG-010](issues.md#gg-010)).

`contents/layouts/` builds the default panels. `contents/splash/` is the login splash. `contents/previews/`
holds the images System Settings shows.

### Kvantum

`Kvantum/GoldenGate/GoldenGate{,Dark}.{kvconfig,svg}`. Kvantum draws controls from the SVG, so its blue is
fixed in the file. The sync extra re-tints it ([GG-007](issues.md#gg-007)). Dolphin gets a Kvantum-only
look: glass sidebar and toolbar over an opaque file area.

### Window decoration

Klassy does the rounded corners on all four sides and the traffic-light buttons. An Aurorae decoration
cannot clip a window's contents, so with the Aurorae fallback the bottom corners of most windows stay
square ([GG-002](issues.md#gg-002)). The preset is `klassy/GoldenGate.klpw`; the installer imports it and
applies it. Button size: `IconSize=Small`, button spacing 7 ([GG-014](issues.md#gg-014)); title bar margins 7
(32 px) and 8 at each side ([D-42](design-decisions.md#d-42)). GTK apps draw their own buttons from
`gtk/assets/titlebutton`, made by `tools/make-window-buttons.py` from the preset's colours.

### Qt Quick style `org.goldengate.controls` (extra)

System Settings and Plasma popups are Qt Quick, so Kvantum cannot style them. `qml/org/goldengate/controls`
is a style whose `Switch` and `SwitchDelegate` wrap KDE's own `qqc2-desktop-style` ones and replace only the
indicator; `ProgressBar` and `BusyIndicator` are drawn from the Qt templates; `Menu`, `MenuItem` and `MenuSeparator`
wrap KDE's and replace the panel, the highlight and the tick ([D-33](design-decisions.md#d-33)); `SpinBox` wraps KDE's
to keep the number off the edge ([D-40](design-decisions.md#d-40)). It copies no KDE code and uses no private API. It is switched on by
`~/.config/plasma-workspace/env/goldengate.sh`, which sets `QT_QUICK_CONTROLS_STYLE`. Before doing so, that
script loads the style once, headless (`qml goldengate-probe.qml`), after every change to
qqc2-desktop-style or Kirigami, and stays off if the probe fails. A Plasma update therefore cannot leave
System Settings unable to start ([GG-004](issues.md#gg-004)).

### `goldengate-sync` (extra)

A Python script in `~/.local/bin`, run by the user systemd path unit `goldengate-sync.path` whenever
`kdeglobals` or `kwinrc` changes; without systemd, Plasma autostarts it with `--watch` ([D-23](design-decisions.md#d-23)). It:

1. reads the Plasma accent colour and whether the colour scheme is dark;
2. re-tints the Kvantum theme to that accent (every shade of the drawn blue becomes the matching shade of
   the accent; link colours are left alone). Where white on the accent would read below 4.5 : 1 it writes black
   text there, and in Dark makes the default button a tint ([D-37](design-decisions.md#d-37));
3. with the GTK extra, builds the GTK 3 and GTK 4 themes with `sassc` into `~/.local/share/themes`,
   switches the GTK theme between `GoldenGate-Light` and `GoldenGate-Dark` with the colour scheme, and links
   the GTK 4 theme into `~/.config/gtk-4.0/gtk.css` for libadwaita apps;
4. copies the KWin window-button layout to GTK `settings.ini` and to the GNOME `button-layout` setting
   that Brave and other Chromium browsers read ([GG-013](issues.md#gg-013)).

It keeps a state file (`~/.local/state/goldengate/sync.json`) and does nothing when nothing changed.

### GTK theme (extra)

`gtk/` holds the sass sources and assets from the MacTahoe GTK theme (MIT, see `gtk/COPYING`, commit noted
in `gtk/README.md`). They are compiled on the user's machine so the accent colour can be applied.

### SDDM

`sddm/GoldenGate-5.0` and `GoldenGate-6.0` are login themes. They need root and are installed separately
with `sddm/install.sh`. They do not work on Plasma 6.8 ([GG-035](issues.md#gg-035)). Plasma Login Manager cannot load
login themes; it takes over the Plasma style, colours and wallpaper from a system-wide install
([README](../README.md#login-screen)).

## Where state lives on a user's system

See [install-and-uninstall.md](install-and-uninstall.md#what-the-installer-changes).
