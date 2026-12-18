# Preview harness

Scripts that render GoldenGate in an isolated nested Plasma session and take screenshots. For development
only; `install.sh` never copies them. Background and rules: [../../docs/testing.md](../../docs/testing.md).

Everything runs in a scratch folder (default `${TMPDIR:-/tmp}/goldengate-preview`, override with
`GG_SCRATCH`): its own home, runtime dir and D-Bus session. Your real settings are not touched.

| File | Purpose |
| --- | --- |
| `env.sh <command...>` | Runs a command in the isolated session (`env -i`, scratch `HOME` and `XDG_*`, own `XDG_RUNTIME_DIR`, `dbus-run-session`) |
| `setup.sh` | Installs GoldenGate with extras into the scratch home |
| `render.sh <Dark\|Light> <prefix> [mode]` | Starts `kwin_wayland --virtual` and `plasmashell`, takes screenshots |
| `splash.sh <Dark\|Light> <prefix>` | Shows the login splash with `ksplashqml --test` and takes frames at 1, 3, 5 and 7 s (the splash fades out near 7 s) |
| `popups.sh <Dark\|Light> <out.png> [colour\|image]` | Shows a menu and a tooltip as real windows and checks that frame and middle match (`popups.py`); needs `widgets-test/build.sh` |
| `plasma-slider.sh <Dark\|Light> <out.png> [r,g,b]` | Draws Plasma components sliders (`plasma-slider.qml`), one really held down; needs `widgets-test/build.sh` |
| `gtk-slider.sh <out prefix> [r,g,b]` | Builds the GTK themes from this tree and draws GTK 3 and 4 sliders (`gtk-slider.py`), held ones included; needs `sassc` and PyGObject |
| `widgets-test/` | Small Qt Widgets app (`build.sh` builds it and `plasma-slider.cpp`): `sliders` (saved with `grab()`), `menu`, `menugrab` (offscreen menu on a transparent pixmap), `tip`, `popups` |
| `blur.ini` | The force-blur effect settings (Better Blur DX) copied into the session's `kwinrc` |
| `place.js`, `place-small.js` | KWin scripts that put Dolphin and System Settings where the previews have them |

Modes of `render.sh`: `full` (Dolphin and System Settings on the desktop), `pages` (one System Settings
page per name in `PAGES`), `panels` (the Panel Settings dialogs), `tray` (the system-tray popup), `menu` (a menu and a tooltip beside the dock; needs `widgets-test` built).

## Use

```sh
tools/preview/setup.sh
mkdir -p /tmp/gg-out
tools/preview/env.sh tools/preview/render.sh Dark /tmp/gg-out/dark full     # writes /tmp/gg-out/dark-full.png
tools/preview/env.sh tools/preview/splash.sh Light /tmp/gg-out/splash       # splash-1.png ... splash-7.png
```

Run the commands from the repository root. Environment, passed through `env.sh`:

| Variable | Meaning | Default |
| --- | --- | --- |
| `OW`, `OH` | output size in pixels (scale 2 is set in the session) | 3840 x 2160 |
| `PLACE` | window placement script name without `.js` | `place` (use `place-small` with 3200x1953) |
| `PAGE` | System Settings page for `full` | `kcm_mouse` |
| `PAGES` | pages for `pages` mode, space separated | none |
| `ICONS` | icon theme in the scratch session | `breeze` / `breeze-dark` |
| `GG_SCRATCH` | scratch folder | `${TMPDIR:-/tmp}/goldengate-preview` |

To render with the macOS icons, install the MacTahoe icon theme into the scratch home only, then set
`ICONS=MacTahoe-dark` or `MacTahoe-light`:

```sh
tools/preview/env.sh bash -c 'cd /path/to/MacTahoe-icon-theme && ./install.sh -d "$HOME/.local/share/icons" -t default'
```

## Known behaviour

- The dock uses "Dodge windows": it disappears if a window overlaps it. The placement scripts keep windows
  clear of the bottom edge.
- `render.sh` replaces the menu-bar launcher icon with `plasma-symbolic` so previews never show the Apple
  logo that the MacTahoe icon theme maps to `start-here-kde`.
- The wallpaper is read from the scratch home, so run `setup.sh` again after changing wallpapers.
- Needs `kwin_wayland`, `plasmashell`, `spectacle`, `qdbus6`, Kvantum and Klassy.
- A folder name with spaces is fine; every path in the scripts is quoted
  ([DEV-09](../../docs/issues.md#dev-09)).
