# Issues and fixes

Every bug, problem and fix so far. Newest ideas go at the bottom of their section. Use
[templates/issue-entry.md](templates/issue-entry.md) for a new entry and add a row to the index.

`GG-` entries are problems in the theme or its installer. `DEV-` entries are problems met while testing,
which will bite the next person who tests. Status: **fixed**, **open**, or **not a theme bug**.

## Index

| ID | Area | Summary | Status |
| --- | --- | --- | --- |
| [GG-001](#gg-001) | look | Dock and panel lighter than popups; dark black outlines | fixed |
| [GG-002](#gg-002) | decoration | Square bottom corners; which way to round windows | fixed |
| [GG-003](#gg-003) | project | Still called MacTahoe everywhere | fixed |
| [GG-004](#gg-004) | controls | Three different switches and progress bars | fixed |
| [GG-005](#gg-005) | scope | A custom dock's progress bar looked wrong | not a theme bug |
| [GG-006](#gg-006) | gtk | GTK apps unthemed, no blur | fixed |
| [GG-007](#gg-007) | accent | Kvantum and GTK ignored the wallpaper accent | fixed |
| [GG-008](#gg-008) | accent | Re-tinting turned link colours into the accent | fixed |
| [GG-009](#gg-009) | contrast | Dark-mode text below 4.5:1 | fixed |
| [GG-010](#gg-010) | installer | Applying the global theme removed the user's icons and cursor | fixed |
| [GG-011](#gg-011) | installer | Saved "previous GTK theme" was GoldenGate itself | fixed |
| [GG-012](#gg-012) | decoration | Window buttons wanted on the right | fixed |
| [GG-013](#gg-013) | decoration | Brave kept the buttons on the left | fixed |
| [GG-014](#gg-014) | decoration | Window buttons too big | fixed |
| [GG-015](#gg-015) | scope | Frosted blurry box on the desktop | not a theme bug |
| [GG-016](#gg-016) | splash | Apple logo on the splash; spinner on top of the new logo | fixed |
| [GG-017](#gg-017) | icons | Blank built-in icons in the system tray | not a theme bug |
| [GG-018](#gg-018) | layout | Typo in the Dock layout script | fixed |
| [GG-019](#gg-019) | kvantum | Duplicate key in a kvconfig | fixed |
| [GG-020](#gg-020) | docs | README claims that were wrong | fixed |
| [GG-021](#gg-021) | installer | Uninstall left settings behind | fixed |
| [GG-022](#gg-022) | installer | Reinstall overwrote the Klassy backup | fixed |
| [GG-023](#gg-023) | docs | README said GPL, the licence is LGPL | fixed |
| [GG-024](#gg-024) | installer | The helpers could not be turned off | fixed |
| [GG-025](#gg-025) | installer | Uninstall wrote the wrong button layout into GTK | fixed |
| [GG-026](#gg-026) | publishing | The original author's email in the metadata | fixed |
| [GG-027](#gg-027) | publishing | The wallpapers were Apple's | fixed |
| [GG-028](#gg-028) | publishing | Legacy `metadata.desktop` files | fixed |
| [GG-029](#gg-029) | controls | Slider handle squashed and flat; no glass effect | fixed |
| [GG-030](#gg-030) | look | Right-click menus and tooltips lighter and more opaque than the dock | fixed |
| [GG-031](#gg-031) | menus | Second border around menus and tooltips | fixed |
| [GG-032](#gg-032) | controls | Plasma popup sliders duller than sliders in apps | fixed |
| [GG-033](#gg-033) | gtk | Square blur behind the rounded corners of GTK windows | not a theme bug |
| [GG-034](#gg-034) | gtk | Flatpak GTK apps ignore the theme (Bottles) | fixed |
| [GG-035](#gg-035) | sddm | The login theme uses a component that current Plasma no longer has | won't fix |
| [GG-036](#gg-036) | installer | The one-line install left the theme unselected and skipped GTK without `sassc` | fixed |
| [GG-037](#gg-037) | installer | `kwriteconfig6 --delete` hid the defaults; a half-written colour file gave a white title bar | fixed |
| [GG-038](#gg-038) | installer | Wrong advice when `sudo` is missing | fixed |
| [GG-039](#gg-039) | look | Loading spinners did not look like macOS, and differed from app to app | fixed |
| [GG-040](#gg-040) | installer | Installed on Plasma 5 and on systems without Plasma | fixed |
| [GG-041](#gg-041) | accent | Without systemd the accent never reached Kvantum or GTK | fixed |
| [GG-042](#gg-042) | installer | GTK theme not selected and KWin not reloaded where `qdbus` has another name | fixed |
| [GG-043](#gg-043) | controls | Switch safety check skipped on most distributions | fixed |
| [GG-044](#gg-044) | installer | Custom data and config folders half ignored; `--dest` wrote into the home folder | fixed |
| [GG-045](#gg-045) | installer | Uninstall needed `cmp` and left two contrast settings behind | fixed |
| [GG-046](#gg-046) | look | Dark notch at the top-right and bottom-left corners of panels and the dock | fixed |
| [GG-047](#gg-047) | icons | The Plasma style still drew the Apple logo as its launcher icon | fixed |
| [GG-048](#gg-048) | look | Window, menu, pop-up and dock corners did not match Golden Gate | fixed |
| [GG-049](#gg-049) | look | Menu bar text can disappear into the wallpaper | fixed |
| [GG-050](#gg-050) | look | Light: the default button in Qt apps was barely marked | fixed |
| [GG-051](#gg-051) | look | GTK 3 apps showed orange placeholder text | fixed |
| [GG-052](#gg-052) | contrast | Light: a selected tool button in Qt apps could not be read | fixed |
| [GG-053](#gg-053) | gtk | GTK 4 apps drew the tick, dash and radio dot in black | fixed |
| [GG-054](#gg-054) | contrast | Light: checked boxes in Qt apps were pale once the accent helper had run | fixed |
| [GG-055](#gg-055) | controls | A grey sliver beside the knob of a switched-on Plasma switch | fixed |
| [GG-056](#gg-056) | contrast | Qt and Plasma right-click menus are hard to read over a white or black window | fixed |
| [GG-057](#gg-057) | contrast | The empty part of a slider was almost invisible in Dark GTK apps | fixed |
| [GG-058](#gg-058) | controls | Light: the slider track in Qt apps was thinner than in the rest | fixed |
| [GG-059](#gg-059) | gtk | Unselected tabs in GTK apps looked disabled | fixed |
| [GG-060](#gg-060) | gtk | The tab capsule in GTK apps ran the width of the page | fixed |
| [GG-061](#gg-061) | contrast | Light: selected rows in Qt apps could not be read | fixed |
| [GG-062](#gg-062) | contrast | White text on a light accent could not be read | fixed |
| [GG-063](#gg-063) | contrast | The scrollbar thumb in Qt apps was almost invisible | fixed |
| [GG-064](#gg-064) | contrast | Qt apps drew their text very pale in a window behind | fixed |
| [GG-065](#gg-065) | contrast | Light: Dolphin's sidebar has dark text on the accent in a window behind | not a theme bug |
| [GG-066](#gg-066) | GTK | GTK 4 drop-downs had no arrow | fixed |
| [GG-067](#gg-067) | Qt Quick | The number in a spin box touched the edge of the field | fixed |
| [GG-068](#gg-068) | contrast | Dark: the empty part of a Plasma progress bar was invisible | fixed |
| [GG-069](#gg-069) | GTK | A switched-off progress bar looked like a working one | fixed |
| [GG-070](#gg-070) | Plasma | A stripe ran across the highlight of the open menu bar item | fixed |
| [GG-071](#gg-071) | contrast | Pop-up and tooltip text was hard to read over a white window | fixed |
| [GG-072](#gg-072) | decoration | Window buttons almost vanished in a window behind | fixed |
| [GG-073](#gg-073) | decoration | White symbols on the window buttons in Dark | fixed |
| [DEV-01](#dev-01) | testing | A scratch HOME alone still reaches the real session | fixed (rule) |
| [DEV-02](#dev-02) | testing | plasmashell black desktop, 0 panels | fixed |
| [DEV-03](#dev-03) | testing | Screen size and scale ignored | fixed |
| [DEV-04](#dev-04) | testing | plasmashell read the repo instead of the installed theme | fixed (rule) |
| [DEV-05](#dev-05) | testing | Colours fell back to Breeze | fixed (rule) |
| [DEV-06](#dev-06) | testing | Klassy preset import failed | fixed (rule) |
| [DEV-07](#dev-07) | testing | Variables not split in zsh | fixed (rule) |
| [DEV-08](#dev-08) | testing | Screenshots with grey buttons or a hidden dock | not a bug |
| [DEV-09](#dev-09) | testing | Test scripts broke on a path with spaces | fixed |
| [DEV-10](#dev-10) | testing | Scratch folder wiped on reboot | fixed (rule) |
| [DEV-11](#dev-11) | testing | Misc. tool gotchas | notes |
| [DEV-12](#dev-12) | testing | Kvantum handle sizes; popups and held buttons cannot be scripted in the nested session | notes |
| [DEV-13](#dev-13) | testing | Testing other distributions in containers | notes |
| [DEV-14](#dev-14) | testing | The first render in a new scratch home ran at 100% instead of 200% | fixed |
| [DEV-15](#dev-15) | testing | GTK 4 renders for Dark came out light in an installed scratch home | fixed |

## Theme and installer

<a id="gg-001"></a>
### GG-001 Dock and panel lighter than popups; dark black outlines

- **Found:** 2026-12-17, first review of the inherited theme, side by side with screenshots.
- **Symptom:** the dock and panels had a lighter tint than Plasma's popups, and dark black outlines showed
  in several places.
- **Cause:** several SVGZ files used different tint and stroke values for what should be the same glass.
- **Fix:** one tint and outline across the panel, dock, popup and tooltip SVGZ files and their `solid/`
  variants, in both styles ([D-01](design-decisions.md#d-01-one-glass-material-2026-12-17)).
- **Verified:** before/after renders in a nested session with the user's real blur configuration.

<a id="gg-002"></a>
### GG-002 Square bottom corners; which way to round windows

- **Found:** 2026-12-17, while comparing against the Glass theme.
- **Cause:** an Aurorae decoration cannot clip a window's contents, so the bottom corners of most windows
  stay square. KWin's rounded-corners effect would work but is a separate install.
- **Fix:** Klassy preset `klassy/GoldenGate.klpw` for all four corners, and a Kvantum-only Dolphin look
  ([D-02](design-decisions.md#d-02-klassy-for-the-window-decoration-kvantum-only-dolphin-2026-12-17)).
  Aurorae stays as a fallback.
- **Related:** [GG-020](#gg-020), [DEV-06](#dev-06).

<a id="gg-003"></a>
### GG-003 Still called MacTahoe everywhere

- **Fix:** renamed folders, files, ids, colour schemes, Kvantum themes, the Klassy preset and the install
  scripts to GoldenGate (`org.goldengate.*`). Credits to MacTahoe KDE were kept.
- **Later:** the metadata still named the original author, which is correct as credit
  ([GG-026](#gg-026)).

<a id="gg-004"></a>
### GG-004 Three different switches and progress bars

- **Found:** 2026-12-18, from a screenshot and a review of settings pages.
- **Symptom:** toggles, progress bars, sliders and checkboxes looked different in Plasma popups, Kvantum
  apps and System Settings.
- **Cause:** System Settings and Plasma popups are Qt Quick, which Kvantum cannot style.
- **Fix:** the Qt Quick style `org.goldengate.controls`. The first version reached into private
  qqc2-desktop-style API; it was rebuilt as thin wrappers of KDE's own `Switch` and `SwitchDelegate` that
  replace only the indicator, plus a login-time probe that switches the style off if it ever fails to load.
- **Verified:** renders of System Settings pages; headless probe.
- **Lesson:** anything global that a Plasma update can break needs a self-test that fails safe.

<a id="gg-005"></a>
### GG-005 A custom dock's progress bar looked wrong

- **Status:** not a theme bug. The dock draws its own progress bar. The README's "Known limits" lists
  what Plasma's Task Manager draws itself. See [D-07](design-decisions.md#d-07-third-party-docks-are-not-the-themes-job-2026-12-18).

<a id="gg-006"></a>
### GG-006 GTK apps unthemed, no blur

- **Fix:** the GTK 3/4 theme from MacTahoe GTK's sass sources, compiled by `goldengate-sync` with
  `sassc`, with a translucent variant (`$blur: 'true'`) when a force-blur effect is enabled, and a link into
  `~/.config/gtk-4.0/gtk.css` because libadwaita apps ignore the GTK theme name.
- **Note:** GTK apps do not ask the compositor for blur; they only look glass with an effect that blurs
  windows by itself (Better Blur DX, "Blur all except matching").

<a id="gg-007"></a>
### GG-007 Kvantum and GTK ignored the wallpaper accent

- **Cause:** Kvantum draws from SVG and GTK is compiled CSS, so neither can follow a colour Plasma changes.
- **Fix:** `goldengate-sync` plus a systemd path unit on `kdeglobals`. It re-tints every shade of the drawn
  blue to the matching shade of the accent ([D-05](design-decisions.md#d-05-accent-follows-the-wallpaper-user-decision-2026-12-18)).
  Made optional by [GG-024](#gg-024).

<a id="gg-008"></a>
### GG-008 Re-tinting turned link colours into the accent

- **Symptom:** links and visited links in Kvantum took the accent colour and lost their distinct colours.
- **Cause:** the re-tint matched any blue-ish hex value, including `link.color` and `link.visited.color`.
- **Fix:** `sync_kvantum` skips lines starting with those two keys.

<a id="gg-009"></a>
### GG-009 Dark-mode text below 4.5:1

- **Found:** 2026-12-18, the user saw "visual problems" in dark-mode text.
- **Cause:** several secondary, disabled, link and error colours in the colour schemes and in Kvantum were
  too dark on the dark surface.
- **Fix:** lightness of the failing colours nudged in `GoldenGateDark.colors` and `GoldenGateLight.colors`;
  Kvantum dark: `link.color=#5ea5f7`, `link.visited.color=#b39ddb`, `disabled.text.color=#8a8a8a`; Kvantum
  light: `link.color=#1a66c8`, `link.visited.color=#6f42c1`.
- **Verified:** contrast recomputed for the changed colours; renders of Dolphin and System Settings in both
  modes.

<a id="gg-010"></a>
### GG-010 Applying the global theme removed the user's icons and cursor

- **Found:** 2026-12-18, on the first real install. The user's custom `code` icon vanished and many icons
  looked wrong.
- **Cause:** the global theme's `contents/defaults` named the icon and cursor theme `MacTahoe-dark` and
  `MacTahoe-light`. They are separate downloads and were not installed, so Qt fell back to default icons.
  The README claim that Plasma keeps your icons was wrong ([GG-020](#gg-020)).
- **Fix:** `prune_missing_icon_defaults` in `install.sh` deletes the `[kdeglobals][Icons]` and
  `[kcminputrc][Mouse]` blocks from the *installed* copy when those themes are missing. The repo keeps the
  names so the intended look is clear. The user's icons and cursor were restored by hand.
- **Lesson:** never assume a named icon or cursor theme exists. See [D-09](design-decisions.md#d-09-never-switch-the-user-to-icons-or-cursors-they-do-not-have-2026-12-18).

<a id="gg-011"></a>
### GG-011 Saved "previous GTK theme" was GoldenGate itself

- **Cause:** not found. `previous` held `gtk=GoldenGate-Dark` instead of the original `Breeze`.
- **Fix:** corrected by hand, and `uninstall.sh` now falls back to Breeze when the saved value is empty or
  starts with `GoldenGate-`. `remember` now writes each value only once, before anything is changed.

<a id="gg-012"></a>
### GG-012 Window buttons wanted on the right

- **Fix:** `ButtonsOnRight=IAX` (minimize, maximize, close) in the global themes' `defaults`, in
  `klassy/GoldenGate.klpw` (`KwinButtonsOnRight`), and in `aurorae/Darkrc` and `Lightrc`. All four must agree.

<a id="gg-013"></a>
### GG-013 Brave kept the buttons on the left

- **Found:** 2026-12-18.
- **Cause:** Chromium-based browsers draw their own title bar and read the GNOME setting
  `org.gnome.desktop.wm.preferences button-layout`, not KWin. GTK apps read `gtk-decoration-layout`.
- **Fix:** the installer writes both once from KWin's layout (`set_window_buttons_once`); the sync extra
  keeps them in step. Both previous values are saved and restored ([GG-025](#gg-025)). The browser must be
  restarted.

<a id="gg-014"></a>
### GG-014 Window buttons too big

- **Found:** 2026-12-18. "Way too big. They look very invasive."
- **Tried:** renders of eight variants of the Klassy preset. Button circle and title bar heights:

  | Variant | Settings | Circle | Bar |
  | --- | --- | --- | --- |
  | A (before) | Medium icons, margins 6, spacing 8 | 36 px | 65 px |
  | B | `IconSize=Small` | 28 px | 60 px |
  | C | `ScaleBackgroundPercent=75` | 36 px | no change |
  | D | Small, scale 80, margins 4, spacing 6 | 28 px | 52 px |
  | E | scale 70, margins 4, spacing 6 | 36 px | 56 px |
  | G | `IconSize=Tiny` | about 16 px | too small to click |
  | H (chosen) | Small, margins 4, spacing 7 | 28 px | about 52 px |

- **Fix:** variant H in `klassy/GoldenGate.klpw`. `ScaleBackgroundPercent` has no visible effect.
- **Verified:** Dark and Light, and by the user.

<a id="gg-015"></a>
### GG-015 Frosted blurry box on the desktop

- **Status:** not a theme bug. An empty Picture Frame widget (`org.kde.plasma.mediaframe`) is drawn as a
  glass panel. The user deleted the widget.

<a id="gg-016"></a>
### GG-016 Apple logo on the splash; spinner on top of the new logo

- **Found:** 2026-12-18. The user asked to remove the Apple logo.
- **Fix:** `contents/splash/images/logo.svg` (Dark and Light) is a generated suspension-bridge mark in
  translucent white and gold. An SVG gradient with `objectBoundingBox` units hid the straight lines (zero
  height boxes); it uses `userSpaceOnUse`.
- **Follow-up:** the busy indicator's position was computed for the old small logo and landed inside the
  new one. `Splash.qml` now sizes the logo at 16 grid units and places the spinner below it.
- **Related:** the MacTahoe icon theme maps `start-here-kde` to an Apple logo, so a menu bar rendered with
  it shows one. The previews override the launcher icon to `plasma-symbolic`
  ([D-10](design-decisions.md#d-10-no-apple-branding-2026-12-18)).

<a id="gg-017"></a>
### GG-017 Blank built-in icons in the system tray

- **Found:** 2026-12-18. Notifications, Clipboard, Disks & Devices, Display Configuration and Power
  Management had no icon; apps' own icons were fine.
- **Cause:** not the theme. The running plasmashell had started while the icon theme setting named the
  missing `MacTahoe-dark` ([GG-010](#gg-010)), and kept that after the setting was restored.
  A scratch session with the same icon theme rendered them correctly.
- **Fix:** tell the running shell to reload icons:
  `dbus-send --session --type=signal /KIconLoader org.kde.KIconLoader.iconChanged int32:0` (repeat for
  groups 1 to 6), or restart plasmashell.
- **Lesson:** after changing icon settings by hand, running processes keep the old theme.

<a id="gg-018"></a>
### GG-018 Typo in the Dock layout script

- **Fix:** `panel.minimumLength = maximumWidth;` in `layout-templates/org.goldengate.desktop.Dock/contents/layout.js`.

<a id="gg-019"></a>
### GG-019 Duplicate key in a kvconfig

- **Fix:** a duplicate `link.visited.color` in `GoldenGate.kvconfig` removed. Two harmless duplicates remain
  from upstream with identical values (`[GroupBox] text.shadow` in the dark config, `[IndicatorSpinBox]
  inherits` in the light one).

<a id="gg-020"></a>
### GG-020 README claims that were wrong

- "Plasma keeps your icons": false, see [GG-010](#gg-010). Rewritten.
- "Set the corner radius to 14": a render test at radius 0 and 14 showed identical corners. Removed.
- Blur instructions: rewritten for Better Blur DX (Force blur tab, "Blur all except matching", empty class
  list); the `blur_settings.png` screenshot of the old effect was deleted.
- Preview images regenerated with GoldenGate screenshots.

<a id="gg-021"></a>
### GG-021 Uninstall left settings behind

- **Found:** 2026-12-18, in the final review, by installing into a throwaway home and diffing.
- **Symptoms:** `accentColorFromWallpaper=true` stayed when it had not been set before; empty
  `kvantum.kvconfig` and `gtk-4.0/gtk.css`; the Klassy settings and KWin buttons stayed as GoldenGate set them.
- **Fix:** uninstall now deletes the accent key when it was unset, removes empty files and folders it
  created, restores `klassyrc` from its backup, and restores `kwinrc` buttons and borders from `previous`
  (an empty value is a real value, so presence is tested, not content).
- **Verified:** round trip in [testing.md](testing.md#install-round-trip-test).

<a id="gg-022"></a>
### GG-022 Reinstall overwrote the Klassy backup

- **Cause:** every run made a new `klassyrc.before-goldengate-*` copy, so a second install backed up
  GoldenGate's own settings and the original was no longer the oldest meaningful copy.
- **Fix:** back up once. If there was no `klassyrc`, an empty `klassyrc.before-goldengate-none` marker is
  written so uninstall knows to delete the file.

<a id="gg-023"></a>
### GG-023 README said GPL, the licence is LGPL

- **Fix:** README now says GNU LGPL v3, matching `LICENSE`, and notes the MIT GTK parts.

<a id="gg-024"></a>
### GG-024 The helpers could not be turned off

- **Symptom:** even with `--no-gtk --no-switches`, the sync script, a systemd unit and a login hook were
  installed, and the message "log out and in to get the new switches" still printed.
- **Fix:** restructured into core and extras ([D-08](design-decisions.md#d-08-core-is-plain-files-extras-are-opt-in-2026-12-18)).
  `--no-gtk` and `--no-switches` were removed; `--accent`, `--gtk`, `--switches` and `--extras` replace them.
  `uninstall.sh --extras` removes only the extras.
- **Verified:** three round trips: core only, `--extras`, and `--extras` then `uninstall.sh --extras`.

<a id="gg-025"></a>
### GG-025 Uninstall wrote the wrong button layout into GTK

- **Cause:** one saved value (from gsettings) was written back into both GTK `settings.ini` files, even when
  they had a different value or none.
- **Fix:** each `settings.ini` value is saved and restored on its own (`gtkbuttons3.0`, `gtkbuttons4.0`).

<a id="gg-026"></a>
### GG-026 The original author's email in the metadata

- **Symptom:** Vince Liuice's address was in the metadata of a fork they do not maintain, so people could write to them
  about our bugs.
- **Fix (2026-12-18):** every `metadata.json` and `metadata.desktop` names Haseeb Karim as the contact and keeps Vince
  Liuice as an author, by name. The wallpapers name only Haseeb Karim, because the pictures are new
  ([GG-027](#gg-027)). `AUTHORS` has the same.

<a id="gg-027"></a>
### GG-027 The wallpapers were Apple's

- **Found:** 2026-12-18, when checking where the inherited pictures came from.
- **Cause:** MacTahoe KDE shipped them labelled CC-BY-SA-4.0 (and CC BY-NC-SA 3.0 in the `.desktop` files). They are the
  centre crop of the light and dark macOS Tahoe wallpapers: correlation 0.997 and 0.999, with the crop exactly in the
  middle. We found nothing that shows Apple allows this.
- **Fix:** new pictures, drawn by `tools/make-wallpapers.py` ([D-18](design-decisions.md#d-18)). Replaced in the
  wallpapers, the splash, the login theme and every preview. The accent colour in the wallpaper metadata, which Plasma
  uses for "accent from wallpaper", is now the theme's blue, `#315bef`.
- **Also:** the bridge on the Light splash is now orange. White could not be seen on the pale fog.
- **Verified:** renders of the desktop, the splash and the login screen in Dark and Light.
- **History:** on 2026-12-19 the old pictures, the screenshots showing them and two Apple logo files (25 files) were
  removed from every commit ([D-21](design-decisions.md#d-21)).
- **Lesson:** check the source of inherited artwork before the first release, not its label.

<a id="gg-028"></a>
### GG-028 Legacy `metadata.desktop` files

- **Status:** fixed 2026-12-18.
- **Symptom:** every part of the theme carried a Plasma 5 `metadata.desktop` next to its `metadata.json`. They had to be
  kept in step by hand, and `desktop-file-validate` complained about them.
- **Fix:** deleted the nine copies in `plasma/desktoptheme`, `plasma/look-and-feel`, `plasma/layout-templates` and
  `wallpapers`. The JSON files already had the same information, and the Plasma styles keep their blur and wallpaper
  settings in `plasmarc`.
- **Still needed, do not delete:** `aurorae/metadata.desktop` (KWin's Aurorae engine looks for it) and
  `sddm/GoldenGate-*/metadata.desktop` (SDDM reads it). An earlier version of this entry said all of them could go.
- **Verified:** Plasma lists and applies the styles, global themes and layouts as before; Dark and Light renders before and
  after differ only in the clock; the install round trips pass.

<a id="gg-029"></a>
### GG-029 Slider handle squashed and flat; no glass effect

- **Found:** 2026-12-18, user report with a screenshot of a Qt Widgets slider ("Icon size" in Dolphin). Reopened the
  same day: the first fix looked bad ("weird ellipses", glass that hid the track).
- **Symptom:** the handle was a squashed white oval, and nothing happened to it while dragging. macOS turns it into
  clear glass while it is held.
- **Cause:** the handle was one graphic that Kvantum stretched into different boxes. The first fix drew it lying
  down, but Kvantum expects it upright and turns it ([DEV-12](#dev-12)), so it was squashed again on most sliders.
  Its lens was an almost opaque tint. Kvantum also squeezed the held lens by about 8%, because its glow was larger
  than the handle box, so the track inside the glass did not line up with the real one.
- **Fix:** a new design measured from Apple's slider ([D-15](design-decisions.md#d-15)), written to all toolkits by
  `tools/make-slider-handles.py`:
  - Kvantum: four `slidercursor-*` elements stored upright, no `slidercursor-tickless-*` ones, and a handle box of
    40x28 (`slider_handle_length`, `slider_handle_width`) that holds the lens with its glow.
  - Plasma style: the white knob is the `shadow` element, which Plasma hides while the slider is held; the clear lens
    is the `handle` element below it; the accent rim is `hover`.
  - GTK 3 and 4: one handle in `_common-3.0.scss` / `_common-4.0.scss` for sliders with and without marks. Before,
    sliders with marks used old images, and the GTK 3 lens was a fixed blue picture that ignored the accent. Those
    images (`gtk/assets/common/slider-*.png`) are gone. The GTK 3 fill also ran 12 px past the middle of the handle.
- **Verified:** in Dark and Light with `widgets-test sliders` (every tick position, rest, held, disabled, vertical),
  `plasma-slider.sh` (a real press, focus, disabled, vertical) and `gtk-slider.sh` (marks, inverted, right-to-left, no
  fill, disabled, vertical). Known limits are listed in D-15.
- **Related:** [D-15](design-decisions.md#d-15), [DEV-12](#dev-12).

<a id="gg-030"></a>
### GG-030 Right-click menus and tooltips lighter and more opaque than the dock

- **Found:** 2026-12-18, user report: the desktop right-click menu did not match the dock in blur, opacity
  and tint.
- **Symptom:** the menu looked lighter and denser than the dock, panel and Plasma popups.
- **Cause:** the Kvantum `menu-normal` fill was `#333333` at opacity 1 with `reduce_menu_opacity=25` in Dark
  (about 0.75 alpha), and white at 0.6 with `reduce_menu_opacity=15` in Light. The Kvantum tooltip was
  `#333333` at 0.75 (Dark) and opaque `#f5f5f5` (Light). The Plasma glass elements use `#1c1c1c` at 0.5
  (Dark) and `#ffffff` at 0.55 (Light), with a 1 px white edge.
- **Fix:** menu and tooltip fills set to the same values, `reduce_menu_opacity=0` in both configs, and a
  1 px edge (white at 0.15 Dark, 0.35 Light) added to the menu frame pieces. Blur strength is not set by the
  theme: Kvantum only asks for blur, and KWin's blur effect decides how strong it is, so menus follow the
  dock as long as the effect blurs menus (Better Blur DX: "Blur menus"). Decision: [D-16](design-decisions.md#d-16).
- **Verified:** `widgets-test menugrab` paints the menu with Kvantum on a transparent pixmap, which was
  composited over the blurred wallpaper beside the dock, in Dark and Light. A real popup could not be shown
  in the nested session ([DEV-12](#dev-12)), so the tint was compared by numbers and by that composite.
- **Correction:** this fix was incomplete. The frame pieces that Kvantum uses for menus and tooltips with a shadow
  were missed, see [GG-031](#gg-031).
- **Related:** [GG-001](#gg-001), [D-16](design-decisions.md#d-16).

<a id="gg-031"></a>
### GG-031 Second border around menus and tooltips

- **Found:** 2026-12-18, user report with a screenshot of Dolphin's right-click menu.
- **Symptom:** a lighter band, 9 px wide, around a darker middle, which looks like a second border. Strongest in Dark.
- **Cause:** our own change for [GG-030](#gg-030). Kvantum has two sets of frame pieces: `menu-normal-*` /
  `tooltip-normal-*` without a shadow, and `menu-shadow-*` / `tooltip-shadow-*` with one. Real popups use the second
  set, which still had the old opaque fill (`#333333` in Dark; white at 0.6 and `#f5f5f5` in Light) around the new
  translucent middle. `widgets-test menugrab` draws a menu without a shadow, so the check did not see it.
- **Fix:** the `*-shadow-*` pieces have the same fill, opacity and edge as the middle. The shadow itself is unchanged.
- **Verified:** `tools/preview/popups.sh` shows both as real windows in Dark and Light and compares frame and middle;
  it fails on the version before this fix.
- **Related:** [GG-030](#gg-030), [D-16](design-decisions.md#d-16).

<a id="gg-032"></a>
### GG-032 Plasma popup sliders duller than sliders in apps

- **Found:** 2026-12-18, user report comparing the volume slider with one in Dolphin.
- **Symptom:** the filled track and the rim of the glass were a darker shade of the accent, and the white light along
  the bottom of the glass was missing.
- **Cause:** `widgets/slider.svgz` used the class `ColorScheme-Highlight`, the selection colour, which KDE mixes with
  the window background (70% accent). Kvantum uses the accent itself. Tests used the default blue, where both are the
  same colour. The rim was drawn in one colour.
- **Fix:** `ColorScheme-ButtonFocus`, which is the accent, and the same white light on the rim as in Kvantum. A disabled
  slider now also shows a faded fill. Glass size and bend cannot match, see [D-15](design-decisions.md#d-15).
- **Verified:** `plasma-slider.sh` with an accent (third argument), in Dark and Light.
- **Related:** [GG-029](#gg-029), [D-15](design-decisions.md#d-15).

<a id="gg-033"></a>
### GG-033 Square blur behind the rounded corners of GTK windows

- **Found:** 2026-12-18, user report with screenshots of Mission Center and Bottles.
- **Symptom:** a blurred square shows behind each rounded corner of the window.
- **Cause:** GTK apps round their own corners and do not tell KWin, so a force-blur effect blurs the whole rectangle.
  Better Blur DX has a setting for this, `CornerRadius` in `kwinrc [Effect-better-blur-dx]`, which is 0 by default.
- **Fix:** set Corner Radius to 24, the window radius in `gtk/`, in the effect's settings (16 since
  [GG-048](#gg-048)). The README says so, and
  `install.sh --gtk` prints a tip if Better Blur DX is enabled and has no radius. The installer does not set it: it is
  another project's setting ([D-17](design-decisions.md#d-17)). Other force-blur effects need their own corner setting.
- **Verified:** Mission Center in the isolated session with 0 and 24, Dark and Light. Dolphin is pixel-identical with
  both: windows that report their own radius (Klassy) are not affected.
- **Limits:** it is one radius for all such windows. Apps without this theme have corners of about 15 px, so the blur
  ends slightly inside them; that only shows if the window is translucent.
- **Related:** [GG-034](#gg-034), [D-17](design-decisions.md#d-17).

<a id="gg-034"></a>
### GG-034 Flatpak GTK apps ignore the theme

- **Found:** 2026-12-18, user report: grey GNOME window buttons in Bottles.
- **Symptom:** stock libadwaita look (buttons, blue accent, solid background) in a Flatpak app, while the same kind of
  app from a package has the theme.
- **Cause:** the sandbox cannot read `~/.config/gtk-4.0` or `~/.local/share/themes`.
- **Fix:** `install.sh --gtk` gives each installed app on the GNOME runtime read-only access to those two folders with
  `flatpak override --user` (`share_theme_with_flatpaks`). Uninstall removes exactly the entries it added and leaves
  the rest of the override file alone.
- **Verified:** the real Bottles in the isolated session, before and after, Dark and Light; round trips with and
  without an existing override, with a refused folder, and with entries added later by the user.
- **Limits:** an app installed later needs `./install.sh --gtk` again. Windows programs that Bottles runs draw
  themselves.
- **Related:** [GG-033](#gg-033), [D-17](design-decisions.md#d-17).

<a id="gg-035"></a>
### GG-035 The login theme uses a component that current Plasma no longer has

- **Status:** won't fix (2026-12-19). Found 2026-12-18 while drawing the login preview.
- **Symptom:** `sddm/GoldenGate-6.0/Main.qml` does not load with plasma-workspace 6.8.4: "VirtualKeyboardLoader is not a
  type". SDDM itself is not installed on the development machine, so this was seen with a test host, not in SDDM.
- **Cause:** the theme takes `VirtualKeyboardLoader` from `org.kde.breeze.components`, and that module no longer has it.
- **Note:** the preview was drawn from the real `Main.qml` with an empty stand-in for that component.
- **Not only us:** Manjaro's Breath login theme [broke the same way](https://forum.manjaro.org/t/sddm-theming-broken-in-unstable-following-update-to-plasma-6-8/190649).
- **For now:** both READMEs say it is for SDDM only and does not work on Plasma 6.8. Plasma Login Manager has no login
  themes ([KDE bug 503287](https://bugs.kde.org/show_bug.cgi?id=503287)); the root README lists what it can take over.
- **Decided (user, 2026-12-19):** not repaired; the user does not use SDDM. The READMEs say where it does not work. A fix
  would mean shipping our own copy of the component or dropping the virtual keyboard, then testing in SDDM.

<a id="gg-036"></a>
### GG-036 The one-line install left the theme unselected and skipped GTK without `sassc`

- **Status:** fixed 2026-12-18 (1.0.1). Reported by the user.
- **Symptom:** after the one-line install nothing looked different until the user selected the global theme by hand. Without
  `sassc` the GTK theme was left out with only a warning.
- **Fix:** `--apply` and `--deps` in `install.sh`, which `get.sh` turns on ([D-19](design-decisions.md#d-19)).
- **Found on the way:** Kvantum has to be selected **before** the global theme. The other way round, running apps load
  Kvantum's own dark theme: black buttons and an invisible menu in Light.
- **Verified:** `tools/preview/live-install.sh` in Dark and Light, with and without Klassy; `apply-roundtrip.sh` in all
  cases; the package step in Arch, Debian, Fedora, openSUSE and Ubuntu containers.

<a id="gg-037"></a>
### GG-037 `kwriteconfig6 --delete` hid the defaults; a half-written colour file gave a white title bar

- **Status:** fixed 2026-12-18, before release.
- **Symptom:** after uninstalling, the window decoration and widget style were empty. In Dark, the title bar turned white.
- **Cause:** (1) if a default exists underneath, as in every real session through `~/.config/kdedefaults`, `--delete` writes
  a `key[$d]` mark that hides it. (2) KWin reads `kdeglobals` the moment it changes, even half written.
- **Fix:** `restore_look` prepares each file completely (`edit_value`) and swaps it in with one move (`swap_in`).
- **Lesson:** test settings with `XDG_CONFIG_DIRS` set as in a real session, and look at a running desktop. Comparing files
  alone missed the second one.

<a id="gg-038"></a>
### GG-038 Wrong advice when `sudo` is missing

- **Status:** fixed 2026-12-18 (1.0.2).
- **Symptom:** on a system without `sudo`, `--deps` asked, failed with "command not found" and said "Update your system first".
- **Fix:** `offer_packages` looks for `sudo` before it asks. If it is missing, it says so and shows the command to run as root.
- **Verified:** Debian container without and with `sudo`.

<a id="gg-039"></a>
### GG-039 Loading spinners did not look like macOS, and differed from app to app

- **Found:** 2026-12-19, user question.
- **Symptom:** a thin accent-coloured ring in Plasma, thin spokes from the icon theme in Qt Quick and GTK 3 apps, a ring
  in GTK 4 apps and 12 spokes on the splash.
- **Cause:** the Plasma style and splash kept MacTahoe's art, and the other places took the icon theme's or GTK's own.
- **Fix:** one spinner everywhere ([D-20](design-decisions.md#d-20)): `widgets/busywidget.svgz`, the splash,
  `gtk/assets/scalable/process-working-symbolic.svg` with the GTK `spinner` rules, and `BusyIndicator.qml`.
- **Verified:** renders in Dark and Light of Plasma, Qt Quick, GTK 3, GTK 4 (16, 32 and 64 px) and the splash; screenshots
  taken one after another show the spokes moving.
- **Not covered:** web pages, Electron and browser apps, Qt Widgets apps that animate the icon theme's spinner, and
  libadwaita's `AdwSpinner` (not tested).
- **Lesson:** GTK 4.20 and later draw the spinner themselves and ignore `-gtk-icon-source`. In QML, `Window.visibility`
  works only on an Item; read on a `Timer` it stops the whole binding, so check a new animation with several screenshots.

<a id="gg-040"></a>
### GG-040 Installed on Plasma 5 and on systems without Plasma

- **Found:** 2026-12-20, review for other distributions.
- **Symptom:** on Plasma 5 (Debian 12, Ubuntu 24.04, Linux Mint) or another desktop, the one-line install ran to "Install
  finished", offered packages and copied files that cannot work there.
- **Cause:** nothing checked the Plasma version.
- **Fix:** `require_plasma6` in `install.sh`, before anything is changed; `--force` skips it. The version is read from the
  login session file, because `plasmashell --version` can crash ([DEV-13](#dev-13)). A root install where `/usr` is
  read-only now stops too. `sddm/install.sh` reads the same file instead of running `plasmashell -v` as root.
- **Verified:** isolated session with a Plasma 5 session file and with no Plasma: exit 1, no files.
- **Related:** [D-22](design-decisions.md#d-22).

<a id="gg-041"></a>
### GG-041 Without systemd the accent never reached Kvantum or GTK

- **Found:** 2026-12-20, review for other distributions.
- **Symptom:** on Void, Alpine, Artix or Devuan, `--accent` printed "could not enable goldengate-sync.path" and the accent
  stayed as it was at install.
- **Cause:** the systemd path unit was the only thing that ran `goldengate-sync`.
- **Fix:** `goldengate-sync --watch`, started by an autostart entry where `/run/systemd/system` does not exist
  ([D-23](design-decisions.md#d-23)).
- **Verified:** Debian, Ubuntu, Fedora, openSUSE, Alpine and Void containers (none runs systemd): a new accent re-tinted Kvantum,
  and the watcher ended after uninstall. Not yet tried on a real desktop without systemd.

<a id="gg-042"></a>
### GG-042 GTK theme not selected and KWin not reloaded where `qdbus` has another name

- **Found:** 2026-12-20, review for other distributions.
- **Cause:** the scripts looked for `qdbus6` and `qdbus`. Fedora calls it `qdbus-qt6`, and minimal Fedora, Alpine and
  Void installs have neither.
- **Fix:** `dbus_call` in `install.sh` and `uninstall.sh`, and `set_gtk_theme` in `goldengate-sync`, use `dbus-send`,
  which has one name everywhere, and fall back to `qdbus6`, `qdbus-qt6` or `qdbus`.
- **Verified:** against a real `kded6` with `kde-gtk-config` in an isolated session: the GTK theme changed and read back.

<a id="gg-043"></a>
### GG-043 Switch safety check skipped on most distributions

- **Found:** 2026-12-20, review for other distributions.
- **Symptom:** with `--switches` on Debian, Ubuntu, Fedora or Alpine the style was switched on without ever being loaded
  once, so a Plasma update that broke it could keep System Settings from opening.
- **Cause:** the login script and the docs assumed `qml6`. It is not installed by default there, and Fedora calls it
  `qml-qt6`. The script also enabled the style when it found no `qqc2-desktop-style` at all.
- **Fix:** the login script tries every name and place and stays off without `qqc2-desktop-style`; `--deps` offers the
  package with the `qml` tool; without it the installer says the style is unchecked and how to turn it off.
- **Verified:** the check passes on Arch-based, Debian 13 (Qt 6.8), Ubuntu 26.04, Fedora 45, openSUSE Tumbleweed, Alpine
  and Void, with the `qml` package `--deps` names for each.

<a id="gg-044"></a>
### GG-044 Custom data and config folders half ignored; `--dest` wrote into the home folder

- **Found:** 2026-12-20, review.
- **Symptom:** with `XDG_CONFIG_HOME` set, the Kvantum theme was copied to `~/.config` but selected in the other folder,
  where Kvantum looks. `-d DIR` put the panel layouts into the real home.
- **Fix:** `user_data_dir` and `user_config_dir` in `install.sh`, `set_dirs` in `uninstall.sh`. Uninstall also clears the
  default folders, where releases up to 1.0.3 put the files.
- **Verified:** isolated session with both folders set to paths containing a space: everything lands there, nothing in
  the defaults, nothing left after uninstall. `-d DIR` writes only into `DIR`.

<a id="gg-045"></a>
### GG-045 Uninstall needed `cmp` and left two contrast settings behind

- **Found:** 2026-12-20, round trips on Fedora and on the development machine.
- **Symptom:** "cmp: command not found" on a minimal Fedora. After `--apply` and uninstall, `kdeglobals` could gain
  `contrast` and `frameContrast` lines that were not there before.
- **Fix:** `swap_in` compares in bash; the two keys are in `LOOK_KEYS`.
- **Verified:** round trips on Fedora and here.

<a id="gg-046"></a>
### GG-046 Dark notch at the top-right and bottom-left corners of panels and the dock

- **Found:** 2026-12-21, reported by the user; confirmed with a 4x zoom of the dock in the nested session.
- **Symptom:** the light rim along the edge of a panel or the dock broke off at two opposite corners, top-right and
  bottom-left, where a dark patch showed.
- **Cause:** `widgets/panel-background.svgz` (and `solid/`) draws the corners twice: a default set and a `south-` set
  (panels on the bottom edge, which includes the floating dock). In each set the rim of `topleft` and `bottomright`
  is a gradient (`radialGradient2`, `12`, `18`) and the rim of `topright` and `bottomleft` was a flat fill. MacTahoe had
  it already (flat white); GG-001 made the flat fill dark (`#1c1c1c`) in Dark.
- **Fix:** the rim is rebuilt as one continuous diagonal sheen in both sets, Dark and Light, `widgets/` and `solid/`:
  white at 0.50 at the top-right and bottom-left corners, 0.15 at the top-left and bottom-right corners, each corner
  one value, and every straight edge a linear gradient between the values of its two ends, so every join matches and
  nothing steps. (First attempts: swapping only the flat fills for the old gradients left a step where each bright
  straight edge met a dim corner arc, because the old arcs faded to nothing and the old edges faded along their length.
  Version 1.1.1 fixed only the default set, which a bottom panel does not use, so the notch stayed. A top-to-bottom
  fade was tried next and the user asked for the diagonal. Released as 1.1.2.) In the default set the bottom and side
  edges were rotated copies of the top edge; they are now separate pieces. `tools/` has no script for this; the rim
  is plain SVG.
- **How to tell which set a panel uses:** paint one rim in a scratch copy of the theme (a different solid colour per
  set) and render; the colour that shows on the panel is its set. The dock showed the `south-` colour.
- **Verified:** renders of the Dark theme as installed in 1.1.1 and with the fix, dock zoomed (one even rim around the
  whole outline), and of Light; the artwork sheet of both sets.

<a id="gg-047"></a>
### GG-047 The Plasma style still drew the Apple logo as its launcher icon

- **Found:** 2026-12-23, while making a review sheet of every component.
- **Symptom:** `plasma/desktoptheme/icons/start.svgz` drew the Apple logo (three sizes of `start-here-kde`), against
  [D-10](design-decisions.md#d-10-no-apple-branding-2026-12-18).
- **Cause:** inherited from MacTahoe. The earlier cleanup ([GG-016](#gg-016)) covered the splash and the previews only.
- **Fix:** the file is deleted (it held nothing else), so Plasma takes `start-here-kde` from the icon theme. An upgrade
  drops the old copy, because `install.sh` removes the installed style before copying it again.
- **Verified:** no tracked file names `start.svgz`; the installer copies the icon folder as a whole.

<a id="gg-048"></a>
### GG-048 Window, menu, pop-up and dock corners did not match Golden Gate

- **Found:** 2026-12-23, comparing each corner with macOS 27 captures.
- **Symptom:** GTK windows were much rounder than macOS and than Qt windows (24 against 14 px), menus were sharper
  (9 px), and the pop-up and dock corners were circle arcs where macOS uses a softer, continuous curve.
- **Cause:** every toolkit had its own radius, inherited from MacTahoe.
- **Fix:** radii from the captures, per [D-25](design-decisions.md#d-25): Klassy 16, GTK windows 16, menus 12, and
  superellipse corners for pop-ups and the dock, drawn by `tools/make-corners.py`. The Light menu's blur radius was
  6 for a 9 px corner; both themes now blur with 12. The blur tip in `README.md` and `install.sh` says 16.
- **Verified:** renders at 200% in Dark and Light, shown to the user beside the macOS captures before the change.
- **For users who upgrade:** a blur effect set to 24 for [GG-033](#gg-033) should now be set to 16.
- **Related:** [GG-033](#gg-033), [D-25](design-decisions.md#d-25).

<a id="gg-049"></a>
### GG-049 Menu bar text can disappear into the wallpaper

- **Found:** 2026-12-23, review renders over plain white, plain black and the Golden Gate wallpaper with no blur effect.
- **Symptom:** in Dark mode the menu bar text and icons are invisible on a white wallpaper, in Light mode on a black one.
  Light mode on the Golden Gate wallpaper is already weak (about 1.9:1).
- **Cause:** the top panel draws no background (every `north-*` part of `widgets/panel-background.svgz` is
  `fill:none`). macOS also has none, but changes its text colour to suit the wallpaper; a theme cannot.
- **Fix:** a shade on the top panel, 70% in Dark and 55% in Light (4.6 : 1 in the worst case), drawn by
  `tools/make-menubar.py` with the dock's shape and light edge ([D-29](design-decisions.md#d-29)).
- **Verified:** renders in Dark and Light: attached, attached and solid, a dock moved to the top, and attached over
  plain white (Dark) and black (Light).
- **Related:** [golden-gate-matching.md](golden-gate-matching.md).

<a id="gg-050"></a>
### GG-050 Light: the default button in Qt apps was barely marked

- **Found:** 2026-12-23, control review (and the review sheet before it).
- **Symptom:** in Light, the button that Enter presses looked like the others except for a small triangle in its corner.
- **Cause:** `GoldenGate.svg` had no `button-default` drawing, only the indicator. It also lacked
  `expand-button-default` and `expand-lineedit-normal`, so Kvantum rounded Light fields to 4 px and Dark ones to 6.
- **Fix:** a blue tint with an outline, the triangle made invisible, and the two markers added
  (`tools/make-controls.py`). Solid blue is not possible: the text on it would stay dark.
- **Verified:** renders in Dark and Light, and the whole Qt widget gallery before and after.
- **Related:** [D-27](design-decisions.md#d-27).

<a id="gg-051"></a>
### GG-051 GTK 3 apps showed orange placeholder text

- **Found:** 2026-12-23, rendering the new text fields in GTK 3.
- **Symptom:** "Search" and other placeholders were orange, in Light and Dark.
- **Cause:** `gtk/sass/gtk/_colors-public.scss` set `placeholder_text_color` to the drag-and-drop target colour,
  inherited from the MacTahoe GTK theme.
- **Fix:** a solid grey (GTK 3 ignores transparency in this colour).
- **Verified:** GTK 3 renders in Dark and Light.

<a id="gg-052"></a>
### GG-052 Light: a selected tool button in Qt apps could not be read

- **Found:** 2026-12-23, the toolbar and segmented button review.
- **Symptom:** in Light, a selected tool button with text had white letters on a pale fill, 1.7 : 1.
- **Cause:** `[PanelButtonTool]` in `GoldenGate.kvconfig` had `text.toggle.color=#ffffff`, written for a solid fill,
  over a `tbutton-toggled` drawing that was only a light tint.
- **Fix:** normal text on a grey pill in Light and Dark ([D-30](design-decisions.md#d-30)).
- **Verified:** renders in Dark and Light on the Golden Gate wallpaper, and with no blur over plain white (Dark,
  4.6 : 1) and plain black (Light, 6.7 : 1).

<a id="gg-053"></a>
### GG-053 GTK 4 apps drew the tick, dash and radio dot in black

- **Found:** 2026-12-23, the checkbox and switch review.
- **Symptom:** checked boxes and radio buttons in GTK 4 apps had a black mark on the accent, in Light and Dark.
- **Cause:** the theme gave `-gtk-icon-source` as `-gtk-scaled(-gtk-recolor(..), -gtk-recolor(..))`. GTK 4.24 does not
  recolour the pictures inside `-gtk-scaled`, so they stayed black. A plain `-gtk-recolor(url(..))` comes out white.
- **Fix:** the four rules in `gtk/sass/gtk/_common-4.0.scss` use `-gtk-recolor` alone. The pictures are SVG, so they
  stay sharp at 200%.
- **Verified:** both forms tried in a small GTK 4 window, then renders of the theme in Dark and Light.
- **Related:** [D-32](design-decisions.md#d-32).

<a id="gg-054"></a>
### GG-054 Light: checked boxes in Qt apps were pale once the accent helper had run

- **Found:** 2026-12-23, the checkbox and switch review.
- **Symptom:** in Light, checked boxes and radio buttons in Qt apps and System Settings were a pale blue, with the white
  tick at 3.9 : 1. Only with the accent helper (extras).
- **Cause:** `bin/goldengate-sync` recolours each Kvantum file from its base blue, `#0860f2` in Light. These drawings
  used `#315bef`, the Dark file's blue, so they were shifted past the accent.
- **Fix:** drawn in `#0860f2` by `tools/make-controls.py`. The tick is now at 5.4 : 1 with the default accent.
- **Verified:** renders in Dark and Light.
- **Lesson:** a new blue in a Kvantum file must be that file's base blue (`KVANTUM_BASE`). The menu
  highlight, which used `#315bef` in the Light file, was redrawn in `#0860f2` with the menus
  ([D-33](design-decisions.md#d-33)).

<a id="gg-055"></a>
### GG-055 A grey sliver beside the knob of a switched-on Plasma switch

- **Found:** 2026-12-23, a close-up comparing switches.
- **Symptom:** a thin grey edge of the off track showed around the right end of a switch that was on.
- **Cause:** Plasma's `SwitchIndicator` draws the accent fill 1 px inside the track.
- **Fix:** the track ends in `widgets/switch.svgz` are drawn 1 px in, so both cover the same area.
- **Verified:** renders in Dark and Light.
- **Related:** [D-32](design-decisions.md#d-32).

<a id="gg-056"></a>
### GG-056 Qt and Plasma right-click menus are hard to read over a white or black window

- **Found:** 2026-12-23, the menu review, rendered over plain white and black with no blur effect.
- **Symptom:** a Dark menu over a white window has its text at 2.5 : 1, a Light one over a black window at 3.7 : 1,
  and greyed-out items nearly vanish. GTK menus are not affected.
- **Cause:** the Kvantum menu fill is only 50% opaque in Dark and 55% in Light.
- **Fix:** the fill of the menu drawings is 80% opaque in both modes (`MENU_TINT` in `tools/make-controls.py`).
- **Verified:** renders over white, black and the wallpaper, no blur: 6.7 : 1 (Dark over white) and 7.8 : 1 (Light
  over black); greyed-out items 2.2 to 2.6 : 1, from 1.1 to 1.8.
- **Lesson:** judge a translucent fill on plain white and black without the blur effect, not on the wallpaper.
- **Related:** [D-33](design-decisions.md#d-33).

<a id="gg-057"></a>
### GG-057 The empty part of a slider was almost invisible in Dark GTK apps

- **Found:** 2026-12-23, the slider review.
- **Symptom:** in GTK apps in Dark, only the filled part of a slider could be seen (1.1 : 1 for the rest).
- **Cause:** `scale` in the GTK theme used a 20% black track in Light and Dark, inherited from MacTahoe.
- **Fix:** 14% black in Light, 15% white in Dark (1.4 : 1 and 1.6 : 1, like Qt and Plasma).
- **Verified:** GTK 3 and GTK 4 renders in Dark and Light.
- **Related:** [D-34](design-decisions.md#d-34).

<a id="gg-058"></a>
### GG-058 Light: the slider track in Qt apps was thinner than in the rest

- **Found:** 2026-12-23, the slider review.
- **Symptom:** the track was 4 px in Qt apps in Light, and 6 px in Dark, GTK and Plasma.
- **Cause:** the Light track drawings in `GoldenGate.svg` had 2 px of transparent padding.
- **Fix:** both Kvantum tracks are drawn by `tools/make-controls.py`, and `[Slider]` in `GoldenGateDark.kvconfig`
  has the same frame as Light so the ends stay round.
- **Verified:** renders in Dark and Light.
- **Related:** [D-34](design-decisions.md#d-34).

<a id="gg-059"></a>
### GG-059 Unselected tabs in GTK apps looked disabled

- **Found:** 2026-12-23, the tab review.
- **Symptom:** in GTK 3, GTK 4 and libadwaita apps the labels of the tabs that are not selected were faint (2.6 : 1).
- **Cause:** the tab rules inherited from MacTahoe used the disabled text colour for them.
- **Fix:** they use the normal text colour, and only disabled tabs use the disabled one (`%tabs_tab` in
  `_common-3.0.scss` and `_common-4.0.scss`, `%tabbar_tab` in `_libadwaita.scss`).
- **Verified:** GTK 3 and GTK 4 renders in Dark and Light.
- **Related:** [D-35](design-decisions.md#d-35).

<a id="gg-060"></a>
### GG-060 The tab capsule in GTK apps ran the width of the page

- **Found:** 2026-12-23, user report in the tab review.
- **Symptom:** in GTK 3 and GTK 4 notebooks the grey capsule went on past the last tab to the end of the page, while Qt
  apps end it with the tabs.
- **Cause:** the theme painted it on the notebook's header. GTK makes the header, and the `tabs` node inside it, as wide
  as the page, so neither can be shrunk from CSS.
- **Fix:** each tab paints its own part, and the selected and hovered pills come from nine-slice images. Scroll arrows
  carry the round ends when there are any. The LibreOffice toolbar rule in `apps/_misc.scss` is taken off it.
  Gradients were tried first and drew a soft, lumpy pill in GTK 3.
- **Verified:** GTK 3 and GTK 4 renders in Dark and Light: top and bottom tabs, first, middle, last and single tab,
  scroll arrows and hover (GTK 4). A plain window that is one notebook looks as before (Light).
- **Related:** [D-35](design-decisions.md#d-35).

<a id="gg-061"></a>
### GG-061 Light: selected rows in Qt apps could not be read

- **Found:** 2026-12-24, list review.
- **Symptom:** the selected row in Qt apps had white text on a pale grey fill, 1.6 : 1 in System Settings and 2.4 : 1
  in Dolphin.
- **Cause:** Kvantum drew the selection as black at 10 to 35% opacity, while its text colours told apps to write white
  on it.
- **Fix:** the selection is filled with the accent.
- **Verified:** Qt test window, Dolphin details view, System Settings, GTK 3 and GTK 4 in Dark and Light; hovered,
  focused and inactive states drawn offscreen.
- **Related:** [D-36](design-decisions.md#d-36).

<a id="gg-062"></a>
### GG-062 White text on a light accent could not be read

- **Found:** 2026-12-24, after the user asked whether the selection follows the accent.
- **Symptom:** with a yellow or orange accent, white text on selected rows and menu highlights read at 1.7 to 2.6 : 1.
- **Cause:** the accent script re-tinted the fills and left the text on them white.
- **Fix:** below 4.5 : 1 it writes black. Kvantum calls a highlighted menu item "toggled", and widgets inherit the
  colour of a checked button, so those sections are set one by one.
- **Verified:** yellow accent, Dark and Light: rows, sidebars, menus, menu bar, checked and default buttons, checkbox,
  radio and group labels. With the default blue and a mid accent the text stays white.
- **Related:** [D-37](design-decisions.md#d-37).

<a id="gg-063"></a>
### GG-063 The scrollbar thumb in Qt apps was almost invisible

- **Found:** 2026-12-24, scrollbar review.
- **Symptom:** in Qt apps the thumb read at 1.2 : 1 against the window in Light and 1.4 : 1 in Dark, and GTK apps and
  Plasma drew other thumbs.
- **Cause:** the Kvantum drawing was a few percent of black or white; each toolkit had its own sizes and greys.
- **Fix:** one pill in all three. In GTK 4 the colour has to be set in both branches of `$gnome_version`, or the old
  grey stays under the pointer. In Plasma the pieces have to be whole pixels, or a line shows across the thumb.
- **Verified:** Qt, GTK 3, GTK 4 and Plasma test windows in Dark and Light, at rest and under the pointer; Qt Quick,
  Dolphin and System Settings; the never-hiding Qt bar drawn offscreen.
- **Related:** [D-38](design-decisions.md#d-38).

## Development and testing

<a id="dev-01"></a>
### DEV-01 A scratch HOME alone still reaches the real session

- **Found:** 2026-12-18. A test install with only `HOME` pointed at a scratch folder reset the real
  `~/.config/klassy/klassyrc`.
- **Cause:** `klassy-settings`, `qdbus`, `gsettings` and `systemctl` talk to the real session bus and
  `XDG_RUNTIME_DIR`, whatever `HOME` says.
- **Rule:** run every test through `env -i` with scratch `HOME`, `XDG_*`, its **own** `XDG_RUNTIME_DIR`, and
  `dbus-run-session`. `tools/preview/env.sh` does this. Never run the installers with only `HOME` set.

<a id="dev-02"></a>
### DEV-02 plasmashell black desktop, 0 panels

- **Cause:** `kactivitymanagerd` crashed (signal 6) when `QT_QPA_PLATFORM` and `WAYLAND_DISPLAY` were not in
  the D-Bus activation environment, so plasmashell started with no desktops.
- **Fix:** `dbus-update-activation-environment WAYLAND_DISPLAY QT_QPA_PLATFORM XDG_CURRENT_DESKTOP
  KDE_FULL_SESSION` before starting plasmashell (done in `render.sh`).

<a id="dev-03"></a>
### DEV-03 Screen size and scale ignored

- `kwin_wayland --virtual --scale 2` is ignored; `kwinoutputconfig.json` in the config dir overrides the
  command-line size and scale. `render.sh` patches that file (scale 2, mode from `OW` and `OH`).
- `--width` and `--height` are pixel sizes. A logical canvas that is too small gives cramped windows; the
  1.638:1 canvas 3200x1953 is used for the 688x420 `preview.png`.

<a id="dev-04"></a>
### DEV-04 plasmashell read the repo instead of the installed theme

- plasmashell 6.8 tries `plasma/desktoptheme/<name>/...` as a relative path first, so if the working
  directory is the repo root it uses the repo's files. Always start it from the scratch home.

<a id="dev-05"></a>
### DEV-05 Colours fell back to Breeze

- Colour schemes must be applied with `plasma-apply-colorscheme` (switch to another scheme first if it is
  already the named one), or the session ignores them.

<a id="dev-06"></a>
### DEV-06 Klassy preset import failed

- `klassy-settings -i` needs an **absolute** path (a relative one says "Invalid Klassy Preset file"); `-f`
  forces a preset from another Klassy version. Run with `QT_QPA_PLATFORM=offscreen`. Apply with `-w <Name>`.

<a id="dev-07"></a>
### DEV-07 Variables not split in zsh

- A zsh shell (common for interactive use) does not word-split an unquoted `$VARS`. `env $E ./install.sh` then
  installs nowhere useful. Pass variables inline or use arrays. Scripts in this repo are bash.

<a id="dev-08"></a>
### DEV-08 Screenshots with grey buttons or a hidden dock

- Grey traffic lights and a flat sidebar are the inactive-window state. The dock uses "Dodge windows", so it
  hides when a window overlaps it; place windows clear of the bottom edge (`place.js`, `place-small.js`).
- A window screenshot includes its shadow margin.

<a id="dev-09"></a>
### DEV-09 Test scripts broke on a path with spaces

- **Found:** 2026-12-18, while packaging `tools/preview`. The project folder name contains spaces, and an
  unquoted `$TOOLS` made the window placement script and the blur config silently fail to load, so the
  screenshot had no blur and no dock.
- **Fix:** quote every path variable in `render.sh`. Test scripts in a folder with spaces.

<a id="dev-10"></a>
### DEV-10 Scratch folder wiped on reboot

- The temporary scratch directory is cleared by a reboot, and with it the first copy of the harness. The
  harness now lives in `tools/preview/` in the repository.

<a id="dev-11"></a>
### DEV-11 Misc. tool gotchas

- `kcmshell6 kwin_better_blur_dx_config` is not found; use `kcmshell6 kwin/effects/configs/kwin_better_blur_dx_config`.
- `/usr/bin/time` and `bc` may be absent; use bash builtins or Python.
- `qml6` test scripts take their output path from the environment, not argv.
- Opening the system-tray popup in a headless session: set `globalShortcut` on the `org.kde.plasma.systemtray`
  widget through plasmashell's `evaluateScript`, then call
  `org.kde.kglobalaccel.Component.invokeShortcut "activate widget <id>"`. `evaluateScript` returns output
  only through `print()`.
- A Flatpak app in the isolated session needs a short `GG_SCRATCH`: with a long one it stops with `bwrap: Can't find
  source path .../.flatpak-helper/pkcs11-flatpak-...` (a socket path can have 107 characters at most).
- Closing `flatpak run` does not always end the app at once. A second start then only wakes the first one and exits.
  Wait until its D-Bus name is gone.
- Sample pixels with `magick img -format '%[pixel:p{x,y}]' info:`.
- A `qml6` script started without a terminal logs to the journal; set `QT_FORCE_STDERR_LOGGING=1` to see its messages.
- A copied scratch home keeps absolute paths to the old one (`gtk-4.0/goldengate.css`). Run `setup.sh` for a new one.

<a id="dev-12"></a>
### DEV-12 How Kvantum turns slider handles; popups and held buttons in the nested session

- **Kvantum turns slider handles.** If the handle box is not square (`slider_handle_length` differs from
  `slider_handle_width`), a `slidercursor-*` element is stored **upright**, with the track running down, and Kvantum
  turns it for horizontal sliders and flips it when the ticks are above. `slidercursor-tickless-*` elements are never
  turned. Leave them out, and Kvantum uses the `slidercursor-*` ones for every slider. Found with a handle that had a
  different colour on each side; an earlier version of this entry was wrong.
- **An element larger than its box is squeezed into it**, glow and shadow included. Keep everything inside the box.
- **QtSvg draws group opacity and blur filters at low resolution.** Use stacked outlines for a soft shadow and solid
  colours for disabled.
- **GTK 3 puts `slider` before `highlight`** in its CSS tree (the opposite of GTK 4), so `highlight ~ slider` never
  matches. Print the tree with `get_style_context().to_string(RECURSE)`.
- **Menus and tooltips have two sets of frame pieces** in a Kvantum SVG: `*-normal-*` and, for popups with a shadow,
  `*-shadow-*`. Change both ([GG-031](#gg-031)). Only a real window shows the second set: use `popups.sh`.
- **No popups on Wayland without input.** A `QMenu::popup()` needs an input serial, which a script cannot
  produce in the nested session, so the menu never appears. GTK is easier: a GTK 4 popover with `autohide` off
  pops up anyway, and a GTK 3 `popup_at_rect` does if it is called while its window is active (activating another
  window closes it). Kvantum greys a menu whose window is not active. A frameless window is not translucent, so it is
  not representative either. Check menus with `widgets-test menugrab` (paints the menu offscreen with
  Kvantum on a transparent pixmap) and composite it over a blurred wallpaper crop. Tooltips do work
  (`widgets-test tip`).
- **A held mouse button** can be tested by sending the press event from inside the test app: `widgets-test sliders`
  (Qt Widgets), `widgets-test/plasma-slider.cpp` (Qt Quick) and `gtk-slider.py` (GTK 3, on the slider's own input
  window). For GTK 4 the script sets the CSS state. An external script cannot do it.
- **Generator scripts must be re-runnable.** `tools/make-slider-handles.py` wraps its output in marker comments
  so running it again replaces the previous output instead of failing or duplicating it.
- `QT_STYLE_OVERRIDE=kvantum[-dark]` plus a `kvantum.kvconfig` in the scratch home is enough to draw Qt
  Widgets with the theme offscreen (`QT_QPA_PLATFORM=offscreen`).

<a id="dev-13"></a>
### DEV-13 Testing other distributions in containers

- **`plasmashell --version` segfaults** with `QT_QPA_PLATFORM=offscreen` on Ubuntu 26.04 (Plasma 6.6.7) in a container;
  `minimal` works. Never start a Plasma program just to read a version.
- **Containers have no systemd,** so they test the no-systemd path. The systemd path is tested on the development machine.
- **The user `nobody` has no fixed number** (99 on Void, 65534 elsewhere). `dbus-daemon` needs a user that exists.
- **Some images lack common tools:** Void has no `bash`, Fedora no `cmp` or `diff`, openSUSE no `awk` or
  `dbus-run-session`.
- **Mirrors drop connections;** retry before reading an error as a missing package.
- **Full desktop installs are 1 to 2 GB each.** `tools/distro-test.sh` installs only what the installer uses.

<a id="dev-14"></a>
### DEV-14 The first render in a new scratch home ran at 100% instead of 200%

- **Found:** 2026-12-23. Desktop shots read at 200% showed every size at about half its real value.
- **Cause:** `render.sh` sets the scale in `kwinoutputconfig.json`, which KWin only writes on its first start. In a
  new scratch home the file was missing, the patch failed, and the script carried on at KWin's default of 100%.
- **Fix:** `render.sh` starts KWin once when the file is missing, and stops if the patch fails.

<a id="dev-15"></a>
### DEV-15 GTK 4 renders for Dark came out light in an installed scratch home

- **Found:** 2026-12-23, comparing the slider renders: the "Dark" GTK 4 picture was light.
- **Cause:** a full test install puts `gtk-4.0/gtk.css` in the scratch home, and a user stylesheet overrides
  `GTK_THEME`.
- **Fix:** `tools/preview/gtk-slider.sh` draws with an empty config folder.

<a id="gg-064"></a>
### GG-064 Qt apps drew their text very pale in a window behind

- **Seen:** lists, checkboxes, tabs, tool bars and menu bars at 2.4 to 2.6 : 1 in Light once the window lost focus; the
  Dark menu bar at 3.6 : 1.
- **Cause:** `text.normal.inactive.color` and `text.toggle.inactive.color` in the `.kvconfig` files were the text
  colours at 45 to 60% opacity.
- **Fix:** they are the normal text colours now ([D-39](design-decisions.md#d-39)); 9.4 : 1 or better in the test window.

<a id="gg-065"></a>
### GG-065 Light: Dolphin's sidebar has dark text on the accent in a window behind

- **Seen:** the selected place stays filled with the accent and its label turns dark: 2.3 : 1 in Light on the default
  blue (4.0 : 1 in Dark). Older than D-39, which did not change it.
- **Cause:** the Places delegate in KIO (`kfileplacesview.cpp`) calls `drawPrimitive(PE_PanelItemViewItem, &opt,
  painter)` without the widget. Kvantum (1.1.9) picks its `-inactive` drawings only when it has one, so it draws the
  same selection, while the delegate, which reads `State_Active`, switches to the plain text colour.
- **Why not fixed here:** no setting or drawing of a theme is told apart between the two cases. Either KIO would pass
  `opt.widget`, or Kvantum would read `State_Active` when it has no widget.

<a id="gg-066"></a>
### GG-066 GTK 4 drop-downs had no arrow

- **Seen:** a `GtkDropDown` showed its text and nothing to say that it opens.
- **Cause:** the theme styled the arrow of the older combo box only (`button.combo arrow`); a GTK 4 drop-down is
  `dropdown > button > box > arrow`, which had no icon.
- **Fix:** that node gets the two chevrons, in `gtk/sass/gtk/_pickers.scss` ([D-40](design-decisions.md#d-40)).

<a id="gg-067"></a>
### GG-067 The number in a spin box touched the edge of the field

- **Seen:** in Qt Quick apps (System Settings), with − + stacked at the other end.
- **Cause:** Kvantum gives Qt Quick the stacked arrows and no margin beside the text.
- **Fix:** `SpinBox.qml` in the extras style pads the side away from the arrows by 9 px. Core installs keep the old
  look.

<a id="gg-068"></a>
### GG-068 Dark: the empty part of a Plasma progress bar was invisible

- **Seen:** 1.05 : 1 against the window.
- **Cause:** `bar_meter_horizontal.svgz` and `bar_meter_vertical.svgz` of the Dark style drew it in black.
- **Fix:** white at 14% (1.54 : 1), written by `tools/make-controls.py`.

<a id="gg-069"></a>
### GG-069 A switched-off progress bar looked like a working one

- **Seen:** GTK apps drew it in the full accent.
- **Fix:** grey, in `gtk/sass/gtk/_pickers.scss`.

<a id="gg-070"></a>
### GG-070 A stripe ran across the highlight of the open menu bar item

- **Found:** 2026-12-25, the pop-up review.
- **Symptom:** while a pop-up was open, the highlight behind its panel item had a darker band through the middle.
- **Cause:** the selection pill of the tabs change ([D-35](design-decisions.md#d-35)) was built from 19 px pieces, so it
  needs 38 px of height. Plasma marks the open panel item with the same drawing, and the menu bar is 32 px: the top and
  bottom pieces overlapped.
- **Fix:** `PLASMA_TAB_RADIUS` is 16 in `tools/make-controls.py`. Plasma's tab pills are slightly less round.
- **Verified:** renders with the pop-ups open, Dark and Light.
- **Related:** [D-35](design-decisions.md#d-35), [D-41](design-decisions.md#d-41).

<a id="gg-071"></a>
### GG-071 Pop-up and tooltip text was hard to read over a white window

- **Found:** 2026-12-25, the pop-up review.
- **Symptom:** with no blur, Dark pop-ups and tooltips over a white window turned mid grey: text at 2.0 to 2.8 : 1. In
  Light over black, small grey text was 3.1 : 1.
- **Cause:** the fill was 50% (Dark) and 55% (Light).
- **Fix:** 75% and 65% ([D-41](design-decisions.md#d-41)). Main text is now 5.5 : 1 or better; small grey text 3.9 to
  4.0.
- **Verified:** renders over plain white and black with the blur off.
- **Related:** [D-13](design-decisions.md#d-13-readable-text-451-2026-12-18), [D-41](design-decisions.md#d-41).

<a id="gg-072"></a>
### GG-072 Window buttons almost vanished in a window behind

- **Found:** 2026-12-25, the window button review.
- **Symptom:** in a window behind, the buttons of Qt and KDE apps were 1.16 : 1 against a Light title bar and 1.2 : 1
  against a Dark one.
- **Cause:** the preset filled them with 8% of the title text colour.
- **Fix:** 21%, with a 5% outline on top ([D-42](design-decisions.md#d-42)): 1.5 : 1 in Light, 1.8 : 1 in Dark.
- **Verified:** renders with a window behind, Dark and Light.
- **Related:** [D-39](design-decisions.md#d-39).

<a id="gg-073"></a>
### GG-073 White symbols on the window buttons in Dark

- **Found:** 2026-12-25, the window button review.
- **Symptom:** under the pointer, the close, minimize and maximize symbols of Qt and KDE apps were white in Dark and
  near black in Light. macOS uses a dark shade of the button's colour in both, as the GTK theme did.
- **Cause:** the preset gave the symbols no colour, so Klassy used the title text colour.
- **Fix:** `IconNormal`, `IconHover` and `IconPress` for each button in the preset.
- **Verified:** renders with the symbols switched on (the test desktop has no pointer).
- **Related:** [D-42](design-decisions.md#d-42).
