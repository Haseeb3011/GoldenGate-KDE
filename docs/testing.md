# Testing

Two kinds of check: **renders** (does it look right) and **install round trips** (does the installer leave
the system as it found it). Both run in an isolated session so your real desktop is never touched.

## The one rule

Never run `install.sh`, `uninstall.sh`, `klassy-settings`, `qdbus`, `gsettings` or `systemctl` with only
`HOME` changed. They reach your real session bus and change real settings ([DEV-01](issues.md#dev-01)).
Run them through `env -i` with a scratch `HOME`, scratch `XDG_*` folders, **its own `XDG_RUNTIME_DIR`**,
inside `dbus-run-session`. [`tools/preview/env.sh`](../tools/preview/env.sh) does exactly that.

Needs: Plasma 6 with `kwin_wayland`, `plasmashell`, `spectacle`, `qdbus6`, Kvantum, Klassy, python3 with
Pillow (for image work), `sassc` for the GTK extra.

## Renders

Full instructions: [../tools/preview/README.md](../tools/preview/README.md). In short:

```sh
tools/preview/setup.sh                                                # install into the scratch home
tools/preview/env.sh tools/preview/render.sh Dark out/dark full       # desktop with Dolphin + System Settings
tools/preview/env.sh tools/preview/splash.sh Dark out/splash          # the login splash
```

What a render does: starts `kwin_wayland --virtual`, then `plasmashell`, with the user's blur configuration
(`blur.ini`), applies the colour scheme and wallpaper, opens windows, places them with a KWin script, and
takes a screenshot with `spectacle`.

Widget checks that need no session, only a Kvantum theme in the scratch home (build once with
`tools/preview/widgets-test/build.sh`; see [DEV-12](issues.md#dev-12) for why these exist):

```sh
tools/preview/env.sh bash -c 'QT_QPA_PLATFORM=offscreen QT_STYLE_OVERRIDE=kvantum-dark "$PREV/bin/widgets-test" sliders /tmp/kv.png'
                                                                    # Qt Widgets sliders: rest, held, disabled
tools/preview/env.sh tools/preview/render.sh Dark out/dark menu    # a menu next to the dock, and a tooltip
tools/preview/env.sh tools/preview/plasma-slider.sh Dark /tmp/pl.png 168,84,141   # Plasma sliders, with an accent
tools/preview/env.sh tools/preview/popups.sh Dark /tmp/popups.png   # a real menu and tooltip; fails on a double border
tools/preview/env.sh tools/preview/gtk-slider.sh /tmp/gtk 168,84,141   # GTK 3 and 4 sliders, with an accent
```

The `menugrab` mode paints a Kvantum menu onto a transparent pixmap for compositing over a blurred
wallpaper; a real popup cannot be opened in the nested session.

### What to look at

Check these in **both Dark and Light** after any visual change:

- the dock: clearer than the pop-ups, a light rim along top and bottom, no dark outlines
  ([D-28](design-decisions.md#d-28)); a top panel: the same shape with a stronger shade, its text readable on white
  and black ([D-29](design-decisions.md#d-29));
- Dolphin: glass sidebar and toolbar over an opaque file area, rounded on all four corners, buttons on the
  right and about 28 px;
- sliders (same handle shape everywhere, clear lens when held, disabled) and right-click menus and tooltips next to
  a pop-up (same edge; each has its own fill, [D-41](design-decisions.md#d-41));
- System Settings: switches, sliders, checkboxes, progress bars and menus match the Kvantum ones;
- the system-tray popup: built-in icons present (see [DEV-11](issues.md#dev-11) for opening it);
- text contrast: secondary text, disabled text and links readable in dark mode;
- the splash: bridge mark, spinner below it, no overlap.

Compare against the previous images in `plasma/look-and-feel/*/contents/previews/`. A change that is
meant to be invisible must produce an identical image.

### Previews that ship

| File | Size | How |
| --- | --- | --- |
| `contents/previews/fullscreenpreview.jpg` | 3840x2160, JPEG q90 | `PAGE=kcm_animations render.sh ... full` at the default size |
| `contents/previews/preview.png` | 688x420 | `render.sh` with `OW=3200 OH=1953 PLACE=place-small PAGE=kcm_animations`, resized to 688x420 |
| `contents/previews/splash.png` | 688x420 | `splash.sh`, the frame at 3 s, resized |
| `panel_settings.jpg` | 3840x2160 | the project's Dark wallpaper, the menu bar and dock of a full render, the two dialogs of a `panels` render, captions in Inter Medium |
| `sddm/images/Preview-*.jpeg` | 1920x1080 | the real `Main.qml` in a small test host that supplies SDDM's data |

Before rendering, give the scratch home the usual folders (Desktop, Documents, ...) and hide removable drives in
`user-places.xbel` (`GroupState-RemovableDevices-IsHidden`), or your own drives show in Dolphin. Run `splash.sh` after
`render.sh`, so that it uses the same screen scale. After changing the wallpaper, run `tools/make-wallpapers.py`, then
`setup.sh`, then redo every preview.

`tools/preview/blur.ini` is the glass the previews are drawn with. Shipped pictures use the project's own wallpapers:
Apple's stay out of the repository, so renders over a Golden Gate wallpaper are for comparison only.

The previews use the Animations page because its speed slider is enabled; the Mouse page's sliders are disabled in
the nested session (no mouse device), so they would not show the handle. They show the **MacTahoe icon theme** on purpose (the intended look). Install it only into the
scratch home, never your real one:
`env.sh bash -c 'cd /path/to/MacTahoe-icon-theme && ./install.sh -d $HOME/.local/share/icons -t default'`,
then render with `ICONS=MacTahoe-dark` or `MacTahoe-light`. The previews also override the menu-bar launcher
icon to `plasma-symbolic` so no Apple logo shows ([GG-016](issues.md#gg-016)).

## Comparing with macOS Golden Gate

For [golden-gate-matching.md](golden-gate-matching.md). Everything here stays in a temporary folder, never in the repo.

- **Screen:** 2816x1762 at 200%, the size of the macOS captures used as reference, so sizes compare pixel for pixel.
- **Wallpaper:** the Golden Gate wallpaper, fetched for testing only. Scaled to the screen width and lined up with the
  captures, so the same picture lies behind our dock as behind theirs.
- **Icons:** MacTahoe, installed into a throwaway home only (see the [preview harness](../tools/preview/README.md)).
- **Windows:** keep them away from the dock. Their shadow darkens what is behind it and spoils the comparison.
- **Worst cases:** plain white, plain black and a busy picture, with the blur effect off.
- **Check every render** shows the intended wallpaper: setting it has failed once without an error.
- **Blur width:** compare a sharp line just outside a surface with the same line inside it, and fit a Gaussian.

## Install round trip test

Proves the installer and uninstaller leave the system as they found it ([GG-021](issues.md#gg-021),
[GG-022](issues.md#gg-022), [GG-024](issues.md#gg-024), [GG-025](issues.md#gg-025)).

[`tools/roundtrip.sh`](../tools/roundtrip.sh) does it. Use a new `GG_SCRATCH` for every run:

```sh
for m in core extras only-extras; do
  GG_SCRATCH=/tmp/gg/rt-$m tools/preview/env.sh tools/roundtrip.sh $m --apply    # each must end "result: ok"
done
```

It does not check the Flatpak overrides or what a Klassy preset writes. Do those by hand when that code changes:

1. Make a throwaway `HOME` seeded with realistic settings, so uninstall has something to restore:
   - `.config/Kvantum/kvantum.kvconfig` with another theme;
   - `.config/kdeglobals` with `accentColorFromWallpaper=false`;
   - `.config/kwinrc` with `ButtonsOnLeft=XIA`, `ButtonsOnRight=` and another decoration;
   - `.config/klassy/klassyrc` with a key of your own;
   - `.config/gtk-3.0/settings.ini` with a theme and `gtk-decoration-layout`;
   - `.config/gtk-4.0/gtk.css` with a line of your own;
   - `.local/share/flatpak/overrides/<an installed GNOME app>` with a `filesystems=` entry of your own.
2. Copy it aside as `orig`.
3. In an isolated session (`env -i`, own `XDG_RUNTIME_DIR`, `dbus-run-session`), set the gsettings button
   layout to the same value, then run, in order: `./install.sh`, `./install.sh` again, `./uninstall.sh`.
4. `diff -r orig/.config home/.config`, ignoring `dconf` and Klassy's `windecopresetsrc`, and the same for the Flatpak
   `overrides` folder.

**Expected:** no differences except line order in `gtk-3.0/settings.ini`; no file with "goldengate" in its
name or contents; no leftover systemd or `plasma-workspace` folders.

Run it three times: core only (`./install.sh`), with extras (`./install.sh --extras`), and
`./install.sh --extras` followed by `./uninstall.sh --extras` (the theme and its Kvantum, accent and Klassy
settings must remain, and Kvantum must be back to the pristine blue), then `./uninstall.sh`.

Also check core really is core: after `./install.sh` there must be no `goldengate-sync`, no
`~/.config/systemd`, and `accentColorFromWallpaper` and the Flatpak overrides unchanged.

For the overrides, also check: an app where you refused a folder (`!xdg-data/themes`) is skipped, and a folder added
after the install survives the uninstall.

### Selecting the theme (`--apply`)

Use a fresh `GG_SCRATCH` for every run ([GG-036](issues.md#gg-036), [GG-037](issues.md#gg-037)):

```sh
for c in own plain auto later other already fresh; do
  GG_SCRATCH=/tmp/gg/$c tools/preview/env.sh tools/preview/apply-roundtrip.sh $c    # the header says what each must give
done
GG_SCRATCH=/tmp/gg/live tools/preview/env.sh tools/preview/live-install.sh Light /tmp/gg/light   # and Dark
```

`live-install.sh` writes pictures of a running desktop before, installed and uninstalled. Look at them. To test without
Klassy, set `PATH` to a folder of links to everything in `/usr/bin` except `klassy-settings`.

### Packages (`--deps`)

Run `install.sh --extras --deps` as a normal user with `sudo` in throwaway containers (`docker run --rm -it`) of Arch,
Debian or Ubuntu, Fedora and openSUSE. Start it with `setpriv`, not `su -c`, which takes the terminal away. Try "yes", "no" and
no terminal (`setsid -w`).

## Other distributions

[`tools/distro-test.sh`](../tools/distro-test.sh) runs the same round trip in a container of Arch, Debian, Ubuntu,
Fedora, openSUSE, Alpine or Void (needs docker). The first run of each installs its packages, which takes a while.

```sh
for d in debian ubuntu fedora opensuse arch alpine void; do tools/distro-test.sh $d extras --apply; done
```

Run it after any change to `install.sh`, `uninstall.sh`, `get.sh` or `bin/goldengate-sync`. Alpine and Void cover what
this computer cannot: no systemd, `busybox` or `dash` as `sh`. The containers have no desktop, so `--apply` only
works where `plasma-workspace` is installed (Debian, Ubuntu, Arch), and nothing is rendered.

A new distribution family needs a look at: the package names (`offer_packages`), where Qt 6 keeps plugins and QML
modules, what the `qml` tool is called, and whether there is systemd.

## `get.sh` test

`get.sh` takes its tarball from `GG_URL`, so test it without the network: make a tarball of the working
tree with a top-level folder (`tar --exclude=.git -czf t.tar.gz --transform 's|^\./|repo-main/|' .`), then
`GG_URL=file:///path/t.tar.gz` and pipe it: `cat get.sh | bash -s -- --core`. Check: the checksum check
(`GG_SHA256=bad` must stop), no `/tmp/goldengate.*` left behind, and the argument rules (no argument gives
`--extras`; `--core` gives none; `--gtk` alone gives only `--gtk`; `--deps --apply` always come first, so `--no-deps` and
`--no-apply` win; a release without these options still installs).

## Static checks

```sh
for f in install.sh uninstall.sh get.sh sddm/install.sh tools/*.sh tools/preview/*.sh; do bash -n "$f"; done
python3 -m py_compile bin/goldengate-sync && rm -rf bin/__pycache__
for f in $(find . -name '*.json' -not -path './.git/*'); do python3 -c "import json;json.load(open('$f'))"; done
xmllint --noout $(find . -name '*.svg' -not -path './.git/*')
```

`shellcheck` is not installed on the development machine; run it if you have it.
