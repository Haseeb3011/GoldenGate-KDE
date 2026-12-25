# Design decisions

Each entry says what was decided, why, and what was tried and dropped. Decisions are settled unless a
newer entry replaces them. Dates are when the decision was made.

<a id="d-01"></a>
## D-01 One glass material (2026-12-17)

**Decided.** The panel, dock, popups, tooltips and windows share one tint and one outline.
**Why.** MacTahoe's dock and panel had a lighter tint than Plasma's popups, and dark black outlines in
places, so the desktop read as several materials. See [GG-001](issues.md#gg-001).
**Consequence.** Any new surface must reuse the glass tint and outline from `widgets/background.svgz`.

## D-02 Klassy for the window decoration, Kvantum-only Dolphin (2026-12-17)

**Decided.** Window decoration is a Klassy preset. Dolphin's look (glass sidebar and toolbar over an
opaque file area) comes from Kvantum alone.
**Why.** The user liked the rounded corners and spacing of the
[Glass](https://github.com/4v3ngR/Glass) theme. Two ways to round windows were compared:
- KWin's rounded-corners effect is a separate effect that clips every window and needs installing;
- an Aurorae decoration cannot clip window contents, so the bottom corners stay square;
- Klassy draws the decoration and rounds all four corners itself.
**Dropped.** Aurorae as the main decoration (kept as a fallback). The README once told users to set a
corner radius to 14; a render test showed no change, so the claim was removed ([GG-020](issues.md#gg-020)).

## D-03 Rename everywhere (2026-12-17)

**Decided.** Every identifier, folder, file and metadata field says GoldenGate (`org.goldengate.*`,
`GoldenGate-Dark`, `GoldenGateDark.colors`).
**Why.** A fork that still installs as `MacTahoe` collides with the original on the same machine.
**Kept.** Credits to MacTahoe KDE and its author, and the references to the MacTahoe icon and cursor
themes, which are not ours.

## D-04 Consistent controls through one Qt Quick style (2026-12-17)

**Decided.** Switches, progress bars, sliders and checkboxes have one design across Plasma popups, Kvantum
apps and System Settings. System Settings and popups get it from the Qt Quick style
`org.goldengate.controls`.
**Why.** MacTahoe had three different switches. Kvantum cannot reach Qt Quick.
**How.** Thin wrappers of KDE's own `Switch`, `SwitchDelegate` and `ProgressBar` that replace only the
indicator. A first version used private qqc2-desktop-style API and was reworked so an update cannot break
it silently; a login-time probe switches it off if it ever fails ([GG-004](issues.md#gg-004)).

## D-05 Accent follows the wallpaper (user decision, 2026-12-18)

**Decided.** Plasma, Kvantum, GTK and System Settings re-tint together when the accent colour changes.
**Why.** The user wanted the accent to come from the wallpaper everywhere, not a fixed blue.
**Cost.** Kvantum is SVG and GTK is compiled CSS, so neither follows Plasma on its own. That needs
`goldengate-sync`. See D-08, which makes this optional.

## D-06 GTK from MacTahoe GTK, built locally (user decision, 2026-12-18)

**Decided.** The GTK theme is the MacTahoe GTK theme's sass sources, compiled on the user's machine with
`sassc`, with GoldenGate's accent and a translucent variant for blur.
**Why.** Compiling locally is what lets the accent follow the wallpaper.
**Open.** A pre-built static GTK theme would need no `sassc` but loses the accent and needs a way to switch
libadwaita between light and dark without the sync script. Not done ([publishing.md](publishing.md)).

## D-07 Third-party docks are not the theme's job (2026-12-18)

**Decided.** If a custom dock draws something badly (a progress bar, a badge), that is the dock's code.
**Why.** A user's own dock showed an inconsistent progress bar; it was not theme-related ([GG-005](issues.md#gg-005)).
The README's "Known limits" lists what Plasma's Task Manager draws itself.

## D-08 Core is plain files; extras are opt-in (2026-12-18)

**Decided.** `./install.sh` installs only files plus a few small settings and installs no script and no
service. The accent sync, the GTK theme and the Qt Quick style are extras behind `--accent`, `--gtk`,
`--switches` and `--extras`.
**Why.** The aim is a theme, not a setup application. Even with every opt-out flag, the first structure
still installed a Python script, a systemd unit and a login hook. Fewer dependencies (python3, sassc, qml6,
systemd) and fewer things running in the user's account make it easier to trust and to remove.
**Exception.** The one-line `get.sh` installs the extras by default, because someone running one command
expects the full look. `--core` opts out.

## D-09 Never switch the user to icons or cursors they do not have (2026-12-18)

**Decided.** The installed global theme drops its icon and cursor settings when the MacTahoe themes are not
installed.
**Why.** Applying it silently switched a user to Plasma's fallback icons and removed their own
([GG-010](issues.md#gg-010)). The previews still show the MacTahoe icons (rendered with them installed in a
scratch home), because that is the intended look.

## D-10 No Apple branding (2026-12-18)

**Decided.** No Apple logo in the splash or the menu-bar launcher in previews. The splash uses a generated
suspension-bridge mark. "macOS" appears only to describe the style.
**Why.** The user did not want the Apple logo, and it avoids trademark trouble in a public repository.
**Note.** The MacTahoe *icon theme* maps `start-here-kde` to an Apple logo. That is the icon theme's
choice; the previews override the launcher icon to `plasma-symbolic` ([GG-016](issues.md#gg-016)).

## D-11 Window buttons on the right (user decision, 2026-12-18)

**Decided.** Close, minimize and maximize sit on the right, as `ButtonsOnRight=IAX`.
**Why.** User preference. It is set in four places that must agree: the global theme `defaults`, the Klassy
preset, the Aurorae `Darkrc`/`Lightrc`, and, for GTK and Chromium, the one-time write in the installer
([GG-012](issues.md#gg-012), [GG-013](issues.md#gg-013)).

## D-12 Smaller window buttons (user decision, 2026-12-18)

**Decided.** `IconSize=Small`, title bar margins 4, button spacing 7: circles about 28 px instead of 36 px.
**Why.** The user found the original buttons "way too big". `ScaleBackgroundPercent` was tried and has no
visible effect. `IconSize=Tiny` was too small to click ([GG-014](issues.md#gg-014)). The margins became 7 and 8 in
[D-42](#d-42); the circles kept their size.

## D-13 Readable text: 4.5:1 (2026-12-18)

**Decided.** Secondary text, links, visited links and error colours meet 4.5:1 contrast in both colour
schemes and both Kvantum themes ([GG-009](issues.md#gg-009)).

## D-14 Keep upstream history; publish as a standalone repository (2026-12-18)

**Decided.** The repository keeps MacTahoe KDE's commit history and is published as a new repository, not a
GitHub fork, under the GNU LGPL v3 that the original uses, with the original author credited in `README.md`,
`AUTHORS` and the metadata files.
**Why.** The history is the attribution. It is a new repository because the theme has diverged from the
original's structure and goals.

<a id="d-15"></a>
## D-15 Slider handles follow Apple's: a white squircle that turns into clear glass while held (user decision, 2026-12-18)

**Decided.** One handle for every slider in Kvantum, the Plasma style and GTK: a white "narrow lozenge" that
turns into a larger, clear glass lens while it is held. The track stays visible through the glass, softened, and
bends a little where it enters it; the rim has the accent and turns white along the bottom.
**Why.** The first version (2026-12-18, a capsule, a circle without ticks, and a bright tinted lens) did not look
like Golden Gate: the glass hid the track and the handles read as ellipses. The user saw MacTahoe's original lens, a
refined pill and a refined squircle next to each other and asked for whichever is closest to Apple's.
**Sources.** Apple describes the thumb as ["a narrow lozenge shape"](https://developer.apple.com/design/human-interface-guidelines/sliders)
and says that the knob ["transforms into Liquid Glass during interaction"](https://developer.apple.com/documentation/technologyoverviews/adopting-liquid-glass).
The shape was measured from Apple's own material: a superellipse with exponent about 2.3 (a pill is 2.0). Nothing of
Apple's is in the repository; the handles are drawn by our script.
**How.** `tools/make-slider-handles.py` writes all three toolkits from one design, so they stay in step. The sizes
were reduced to macOS's in [D-34](#d-34).
**Limits,** all from the toolkits: the Plasma handle cannot grow or bend the track, and a disabled Plasma slider shows
a faint lens instead of a solid knob, because held and disabled share one element; a held vertical Kvantum slider bends the track at the
top although it fills from the bottom; GTK 3 has no bend on vertical sliders, and has it on the wrong side of an
inverted horizontal one. GTK corners are round (CSS has no superellipse).

<a id="d-16"></a>
## D-16 One tint for every glass surface, menus and tooltips included (2026-12-18)

**Decided.** Dock, panel, popups, tooltips, and Kvantum menus use the same fill and edge: Dark `#1c1c1c` at
0.5, Light `#ffffff` at 0.55, edge white at 0.15 (Dark) or 0.35 (Light). `reduce_menu_opacity` is 0, so the
SVG opacity is the real opacity. Blur strength stays with the KWin effect.
**Why.** The menu was lighter and denser than the dock ([GG-030](issues.md#gg-030)), which breaks the "one
glass material" rule of [D-01](#d-01). A theme cannot set blur strength; it can only ask for blur.

<a id="d-17"></a>
## D-17 The GTK extra gives Flatpak apps access to the theme, but leaves the blur effect alone (user decision, 2026-12-18)

**Decided.** `--gtk` lets the installed GNOME Flatpak apps read the theme. It does not set the blur's corner radius; the
README explains that setting and the installer prints a tip.
**Why.** Without the access the GTK theme cannot reach those apps at all ([GG-034](issues.md#gg-034)). The radius
([GG-033](issues.md#gg-033)) belongs to one third-party effect that people may not have or may replace later, and it only
has to be set once. An earlier version set it and was dropped before release.
**How far it goes.** Read-only access to two folders, per app, instead of to every Flatpak. An app where the user refused
one of the folders is skipped. What is added is saved and taken back by uninstall.

<a id="d-18"></a>
## D-18 Our own wallpapers, drawn by a script (user decision, 2026-12-18)

**Decided.** `tools/make-wallpapers.py` draws the Light and Dark wallpaper: sheets of sea fog with lit edges. The user
picked it from three drafts (fog sheets, a bridge in the fog, headlands). Licence: CC-BY-SA-4.0.
**Why.** The inherited pictures were Apple's ([GG-027](issues.md#gg-027)). A script leaves no doubt about the source, gives
the same picture every time, and can draw other sizes.
**How.** Only formulas, no image is read. One run writes all eight copies (wallpapers, splash, login theme), so they stay
the same. The soft areas are in the upper left and the bottom, where windows and the dock are.

<a id="d-19"></a>
## D-19 The one-line install selects the theme and offers missing packages (user decision, 2026-12-18)

**Decided.** `get.sh` passes `--apply` and `--deps`. `./install.sh` from a clone still does neither unless asked.
**Why.** Someone who runs one command expects the finished look ([GG-036](issues.md#gg-036)); someone with a clone wants
control ([D-08](#d-08-core-is-plain-files-extras-are-opt-in-2026-12-18)).
**Limits.** Packages are only installed after a "yes" to the exact commands shown. No third-party repositories are added: on
Fedora, Debian and openSUSE, Klassy stays a link. Plasma panels, the wallpaper and the blur effect are not touched.

<a id="d-20"></a>
## D-20 One spinner: eight spokes that step (user decision, 2026-12-19)

**Decided.** Every spinner the theme can reach is eight rounded spokes, fading evenly, in the text colour, as in the
image in Apple's interface guidelines. It moves one spoke at a time, once round a second.
**Why.** There were four different spinners ([GG-039](issues.md#gg-039)). The user chose this one from before-and-after
renders.
**Limits.** Plasma turns its spinner smoothly at its own speed; a theme can only give it the picture. The speed is our
choice, Apple's was not found. The art is drawn by us from the proportions; no Apple file is in the repo.

<a id="d-21"></a>
## D-21 Apple's pictures removed from the Git history (user decision, 2026-12-19)

**Decided.** Every commit was rewritten without Apple's wallpapers, the screenshots showing them and the Apple logo files.
Authors, dates and messages are kept, and so are the files of the releases. All commit ids changed.
**Why.** The repository is public, and replacing the files ([GG-027](issues.md#gg-027)) left them downloadable.
**Consequence.** The history no longer shares commits with MacTahoe KDE. **Never merge `upstream/main`:** it would bring
the pictures back. Take single upstream changes as patches (`git diff` or `git format-patch`, then `git am -3`).
**Limit.** GitHub still serves an old commit to someone who has its full id, until GitHub purges it.

<a id="d-22"></a>
## D-22 Plasma 6 on any distribution, not "every distribution" (2026-12-20)

**Decided.** The theme supports any Linux distribution with Plasma 6. Where Plasma is older or missing, the installer
stops before it changes anything. Where a part cannot work (no Klassy package, no `qml` tool, unknown package manager),
it installs the rest and says what is missing. It still adds no third-party repositories
([D-19](#d-19-the-one-line-install-selects-the-theme-and-offers-missing-packages-user-decision-2026-12-18)).
**Why.** The user asked for the installer to work on all distributions. Plasma 5 cannot load a Plasma 6 style, and the
current Klassy needs Plasma 6.6, so "works everywhere" can only mean: the core everywhere Plasma 6 runs, the rest where
the distribution has it.
**Checked in containers.** Debian 13, Ubuntu 26.04, Fedora 45, openSUSE Tumbleweed, Alpine edge, Void. Arch-based on the
development machine. **Not checked:** NixOS, Gentoo, immutable systems, KDE neon, openSUSE Leap, and the look of the
desktop on anything but Arch-based.

<a id="d-23"></a>
## D-23 Without systemd, Plasma autostarts a small watcher (2026-12-20)

**Decided.** On a system without systemd, `--accent` adds an autostart entry that runs `goldengate-sync --watch`. It looks
at the modification time of `kdeglobals` and `kwinrc` every 2 seconds and ends when the session does, when a newer one
starts, or when the script is removed.
**Why.** The path unit is the only thing that ran the script, so on Void, Alpine, Artix and Devuan the accent never
reached Kvantum or GTK ([GG-041](issues.md#gg-041)). Polling needs no dependency; `inotify` would.
**Cost.** A Python process stays in memory on those systems. On systemd systems nothing changes.

<a id="d-24"></a>
## D-24 The panel rim is a diagonal sheen: bright top-right and bottom-left (user decision, 2026-12-21)

**Replaced** by [D-28](#d-28) on 2026-12-23.

**Decided.** The light edge of panels and the dock is one continuous line. Each corner has one value: white 0.50 at
the top-right and bottom-left, 0.15 at the top-left and bottom-right. Each straight edge is a linear gradient between
the values of its two ends, so every join matches. It holds in Dark and Light, in `widgets/` and `solid/`, and in the
default and `south-` corner sets of `panel-background.svgz` ([GG-046](issues.md#gg-046)).
**Why.** The old rim had a dark notch at two corners and a step wherever a bright edge met a dim corner arc. Apple's
glass edge catches light on opposite corners rather than along the top only.
**Tried and dropped.** A top-to-bottom fade (0.50 at the top, 0.18 at the bottom): clean, but the bottom edge nearly
vanished against the dark glass.
**Not checked.** The user chose top-right and bottom-left; no Golden Gate reference was at hand, and Apple's own
highlights are usually described as top-left and bottom-right. Change the corner pair here if a reference differs.

<a id="d-25"></a>
## D-25 Corner radii follow Golden Gate, within what each toolkit can draw (user decision, 2026-12-23)

**Decided.** Logical pixels: windows 16 (Klassy and GTK), menus 12, pop-ups a continuous curve as round as a 20 px
circle, the dock the same curve at about 18 px.
**Why.** Measured from macOS 27 captures: windows about 16, menus about 12, notifications and popovers about 20,
the dock 22 on a 76 px dock, all with continuous curves.
**Middle ground.**
- KWin and GTK only round windows with circle arcs, so windows match in size but not in curve.
- Kvantum uses the menu's frame size for both the corner and the padding, so menu items sit 12 px in, further than on
  macOS (about 5 px).
- The GoldenGate dock is 64 px tall, so it keeps the macOS proportion, not the number.

Only the Plasma style's corners can be continuous: `tools/make-corners.py` draws them. Tooltips and the Aurorae
fallback were not part of this round.

<a id="d-26"></a>
## D-26 Comparisons use glass settings that measure like macOS (user decision, 2026-12-23)

- **Decision:** Better Blur DX tuned to "Basic (Bulge)" refraction at blur strength 1, with 170% saturation. The values
  are in [golden-gate-matching.md](golden-gate-matching.md#glass-settings-that-measure-like-macos). Every comparison with
  macOS from here on is rendered with them.
- **Why:** they measure like the macOS dock in blur width, colour strength and edge bend. "Concave (Lens)" shifts what is
  behind sideways, which macOS does not do.
- **Not the theme's job:** blur and glass stay the user's desktop setting. The installer does not set them
  ([D-17](#d-17)), and `CornerRadius` still follows the window corners actually installed ([GG-033](issues.md#gg-033)).


<a id="d-27"></a>
## D-27 Buttons and text fields: one 26 px design in all three toolkits (user decision, 2026-12-23)

- **Decision:** push buttons and text fields are 26 px high with a 6 px corner in Kvantum, the GTK theme and the Plasma
  style. A field is white (darker in Dark) with a 1 px border, so it does not read as a button. The focus ring is 3 px
  of the accent at half strength (65% in Dark). A pressed button is grey.
- **Why:** they were 26 to 30 px, and fields had the same grey fill as buttons. macOS uses 24 px; 26 keeps a little
  more room and was chosen over it.
- **Where:** `tools/make-controls.py` draws the Kvantum and Plasma shapes; sizes are in the kvconfig files
  (`[PanelButtonCommand]`, `[LineEdit]`) and in `gtk/sass/` (`$control_height`, `$field_*`).
- **Kept as it was:** every other Kvantum section that inherited from `[PanelButtonCommand]` now states its old values,
  so menus, checkboxes, tabs and scroll bars do not move. Combo and spin boxes follow the new sizes.
- **Limits:** Kvantum keeps the normal text colour on the default button, so in Light it is a blue tint with an outline,
  not solid blue. The Plasma style has no drawing for a default button, and draws checked and pressed buttons alike, so
  checked buttons in Plasma widgets are grey now, not blue.

<a id="d-28"></a>
## D-28 Dock rim like macOS, a lighter dock, a slim menu bar (user decision, 2026-12-23)

- **Dock and panel rim:** even light along the top and bottom (white 0.28 in Dark, 0.65 in Light), a thin dark line
  down the sides, fading round the corners. This replaces the diagonal sheen of [D-24](#d-24), and was chosen after
  seeing both beside a Golden Gate capture.
- **Dock tint:** 35% in Dark and Light (was 50% and 55%), with a thin ring under each running-app dot so the dot does
  not depend on what is behind the glass. The dock no longer shares one tint with pop-ups ([D-01](#d-01-one-glass-material-2026-12-17)).
  macOS in Dark is nearer 45%; 35% was chosen.
- **Menu bar:** 32 px, attached to the top edge, about 20 px at each end. The layouts ask for 30 px, but Plasma does
  not make a panel lower than its drawing's corners allow (`minimumDrawingHeight` in `Panel.qml`): 32 px here. It is
  panel configuration in the global theme's desktop layout and the *GoldenGate Panel* template, not part of the Plasma
  style: it reaches a desktop only when the layout is applied or the panel is added. The installer does neither, so
  existing panels do not change.
- **Separate drawings:** the Plasma style draws top panels (`north-*`) apart from bottom ones (`south-*`), so the
  menu bar and the dock can differ. It goes by screen edge, not by what the panel holds.
- **Menu bar background:** a shade, 70% in Dark and 55% in Light, chosen over macOS's clear bar because a theme cannot
  change the text colour to suit the wallpaper ([GG-049](issues.md#gg-049)).

<a id="d-29"></a>
## D-29 The top panel has the dock's shape and light edge, with a stronger tint (user decision, 2026-12-23)

- **Decision:** the `north-*` drawing is the dock's shape, rim and blur mask at 70% tint in Dark and 55% in Light (the
  dock is 35%). The layouts keep the menu bar attached, so it shows the shade and a thin light line along its bottom.
- **Why:** a dock moved to the top now looks like the bottom one, only darker. Plasma picks a panel's drawing by screen
  edge alone, floating or not (`Panel.qml`), so a theme cannot tell a top dock from a menu bar.
- **Why not the dock's tint too:** menu text falls to about 2 : 1 over plain white in Dark or plain black in Light; at
  70% and 55% it is 4.6 : 1.
- **Floating** stays a panel setting that anyone can change. The theme only draws what a floating panel looks like.
- **How:** `tools/make-menubar.py` copies the unprefixed pieces; run it again after changing the panel drawing. The
  `south-` pieces are not used: they are taller, and the bar became about 39 px high with them instead of 32.

<a id="d-30"></a>
## D-30 Toolbar and segmented buttons in capsules (user decision, 2026-12-23)

- **Decision:** toolbar buttons that sit together share one round-ended capsule, a single header button in GTK is a
  circle, and the selected button is a grey pill with normal text. Capsules are about 30 px high (macOS: 36 pt).
- **Why:** this is what Golden Gate does, and it was chosen after seeing current, suggested and macOS side by side.
- **Where:** Kvantum `tbutton-*` (`tools/make-controls.py`) with `group_toolbar_buttons`, `frame.expansion=30` and the
  text colours in the kvconfig files; the Plasma style `toolbutton-*`; `gtk/sass/gtk/_capsules-3.0.scss` and
  `_capsules-4.0.scss` for header bars, view switchers and libadwaita toggle groups.
- **Dark:** the pill has a thin edge instead of a stronger fill, so its label stays at 4.5 : 1 or more over plain white.
- **Unchanged:** push buttons that stay selected are still blue, as in macOS settings panes.
- **Limits:** Kvantum joins whatever buttons are neighbours. Inside a capsule it cannot draw a pill: a selected button
  in the middle is a square block, and one at the end is rounded on its outer side only. Plasma widgets cannot join
  buttons; only their hover and selected shapes changed.

<a id="d-31"></a>
## D-31 Menu arrows stay, and toolbars are left to the user (user decision, 2026-12-23)

- **Arrows:** Back, Forward and other buttons that open a menu on press-and-hold keep their small arrow, for now.
  Finder has none. Removing them (`indicator.size=0` for `PanelButtonTool` and `ToolbarButton`) applies to every Qt
  app and leaves no sign that a menu is there.
- **Gap beside Dolphin's location bar:** not set by the theme or the installer. Kvantum joins only buttons that touch,
  so item spacing would break the capsules, and writing an app's toolbar file is more than a theme does. The README
  says how to add a separator by hand.

<a id="d-32"></a>
## D-32 Checkboxes, radio buttons and switches: one macOS design (user decision, 2026-12-23)

- **Decision:** a 16 px box or circle, flat grey with no border when off, solid accent with a white 2 px tick or 5 px
  dot when on, 6 px before the label (5 in Plasma, 7 in System Settings). Switches are 36 by 16 px with a 21 by 13 px
  pill knob and a soft shadow.
- **Why:** this is what Golden Gate does, and it was chosen after seeing current, suggested and macOS side by side.
- **Kept from before:** the off track of a switch stays darker than in macOS, so it can be seen in Light.
- **One switch size:** only the 36 by 16 size of a settings list. macOS also has 44 by 20 at the top of a pane; a theme
  cannot tell those two places apart.
- **Where:** `tools/make-controls.py` (Kvantum boxes, Plasma boxes and switch, the GTK tick and dot), `[CheckBox]` and
  `[RadioButton]` in the kvconfig files, `gtk/sass/gtk/_common-3.0.scss` and `_common-4.0.scss`, and
  `qml/org/goldengate/controls/GGSwitchIndicator.qml`.
- **Limits:** a partly checked box in Plasma is a faded tick, because Plasma draws it that way. The unchecked Plasma box
  is the button's drawing. Qt widget apps have no switch control.
- **Two blues in Light:** the Kvantum file uses `#0860f2`, the colour scheme `#315bef`. The accent helper evens this
  out; without it, Light boxes and menu highlights in Qt apps are `#0860f2` and Plasma's are `#315bef`.

<a id="d-33"></a>
## D-33 Menus: macOS rows and highlight, on a fill that stays readable (user decision, 2026-12-23)

- **Decision:** the highlighted item is a solid accent rectangle with a 7 px corner and white text. An item that is on
  has a tick (a radio item too) and one that is off has nothing. Submenus have a thin chevron. GTK and Qt Quick rows
  are 24 px, 5 px inside the menu. The Qt menu fill is 80% opaque, up from 55% (Light) and 50% (Dark).
- **Why:** macOS does all of this except the opacity. It blurs heavily, which a theme cannot do, so readability over a
  white or black window with no blur comes first ([GG-056](issues.md#gg-056)). Chosen after seeing current, suggested
  and macOS side by side.
- **Where:** `tools/make-controls.py` (Kvantum menu fill, highlight, ticks, chevrons), `[MenuItem]` in the kvconfig
  files, `gtk/sass/gtk/_common-3.0.scss` and `_common-4.0.scss`, and `Menu.qml`, `MenuItem.qml` and
  `MenuSeparator.qml` in `qml/org/goldengate/controls/`.
- **Limits:**
  - Qt apps: the highlight is about 10 px inside the menu, because Kvantum keeps items at least a corner radius from
    the edge and the corner stays at 12 ([D-25](#d-25)). Rows are 26 px at the default font, every item is indented
    once one has an icon or tick, and shortcuts use KDE's key names and are not much greyer than the label.
  - Qt Quick apps: the menu is opaque, and it has this design only with `--switches` ([D-08](#d-08-core-is-plain-files-extras-are-opt-in-2026-12-18)).
  - GTK apps: the menu fill is unchanged; in Dark it is a shade lighter than the Qt one.

<a id="d-34"></a>
## D-34 Sliders at macOS sizes (user decision, 2026-12-23)

- **Decision:** the knob is 20 by 16 px in Qt, GTK and Plasma, the track is 6 px with round ends in all of them, and
  tick marks are dots. The held glass is 30 by 22 px in Qt and GTK and the size of the knob in Plasma. The shape and
  the glass effect of [D-15](#d-15) stay.
- **Why:** the knob was 30 to 50% wider than macOS's and differed between the three toolkits. Chosen after seeing
  current, suggested and macOS side by side.
- **Where:** `tools/make-slider-handles.py` (handles), `tools/make-controls.py` (Kvantum track and ticks),
  `[Slider]` and the handle sizes in the kvconfig files, `scale` in `gtk/sass/gtk/_common-3.0.scss` and
  `_common-4.0.scss`.
- **Limits:**
  - A smaller knob is a smaller thing to grab, and in Plasma the glass is smaller than before.
  - Qt apps: the dots are small ovals, and a short stub of track shows beside the knob at 0% and 100%.
  - Plasma pop-ups keep a knob; macOS Control Center has none.

<a id="d-35"></a>
## D-35 Tabs: a round pill in a capsule (user decision, 2026-12-23)

- **Decision:** in Qt apps the tabs sit in one solid grey capsule, 24 px high with round ends, with a round pill on
  the selected tab. Plasma widgets mark the selected tab with a round pill. GTK apps keep their round pill, their
  capsule ends at the last tab instead of running the width of the page, and the other labels use the normal text
  colour.
- **Why:** chosen after seeing it beside the current tabs, macOS and other designs: a capsule with a square
  selection, a pill alone, a small-corner capsule, a 26 px capsule with 10 px corners, and a 20 px round one. A round
  capsule with 16 px sides showed a small notch on each side of the selected tab.
- **Where:** `tools/make-controls.py` (`draw_kvantum_tabs`, `draw_plasma_tabs`); `[Tab]`, `joined_inactive_tabs` and
  `active_tab_overlap` in the kvconfig files; `%tabs_tab`, `%tabbar_tab` and the block after `notebook` in
  `gtk/sass/gtk/`; the `tab-*.svg` images in `gtk/assets/scalable/` (`draw_gtk_tabs`).
- **How it works:** Kvantum joins only the unselected tabs, ends them round beside the selected one and slides them
  under it, by at most `frame.left`. So the track colours are solid, and the overlap (20 px) is nearly the height of
  the capsule, which keeps the two round ends from leaving a notch. GTK makes a notebook's tab strip as wide as its
  page, so there each tab paints its own part of the capsule, the selected one and the one under the pointer from an
  image. A version drawn with CSS gradients was turned down: its pill was soft and lumpy in GTK 3.
- **Limits:**
  - Tabs are wider than before: about 16 px each in Qt apps and more in System Settings.
  - In a narrow System Settings style window, tabs that fill the width can run past its edge, and the last one is cut
    off.
  - System Settings makes tabs taller, so they end in rounded corners there, not half circles.
  - No thin lines between the unselected tabs, and the capsule is not see-through.
  - A disabled tab makes its part of the capsule slightly lighter.
  - In a very narrow Dolphin window the capsule reaches a few pixels under the + button.
  - Plasma can only mark the selected tab, so there is no capsule.
  - GTK: tabs at the left or right side keep the capsule along the whole side. The libadwaita tab bar stays as wide as
    the window, like macOS window tabs.
  - GTK: the image colours are written in `tools/make-controls.py`, so a change in `_colors.scss` has to be made there
    too.
  - GTK: a few rules for particular apps style tabs their own way (`apps/`). The one for LibreOffice's toolbar is
    taken off the capsule; those for elementary and old GNOME apps are not tested.

<a id="d-36"></a>
## D-36 Lists, trees and sidebars: the accent on the selected row (user decision, 2026-12-24)

- **Decision:** the selected row in a list, tree or sidebar of a Qt or GTK app is filled with the accent, corners
  about 7 px, with white text. Trees have thin chevrons and no branch lines. In Light the column header of Qt apps is
  flat and every other row is #f5f5f5.
- **Why:** in Light the selected text in Qt apps was 1.6 to 2.4 : 1 ([GG-061](issues.md#gg-061)), and macOS marks the
  selection in solid accent.
- **Where:** `tools/make-controls.py` (`draw_kvantum_lists`); `[ItemView]`, `[HeaderSection]` and `tree_branch_line`
  in the kvconfig files; `BackgroundAlternate` in `GoldenGateLight.colors`; `$row_radius` and the row rules in
  `gtk/sass/gtk/_common-3.0.scss` and `_common-4.0.scss`.
- **Limits:**
  - macOS turns the selection grey in an inactive window; here it keeps the accent.
  - macOS has a grey selection with bold text in the Finder sidebar; a theme cannot tell that sidebar from others.
  - Selected rows next to each other are each rounded, not merged into one block.
  - Icon views keep a tile behind icon and name.
  - Small grey file icons stay grey on the selected row.
  - Plasma widgets are not changed.

<a id="d-37"></a>
## D-37 Black text on a light accent (user decision, 2026-12-24)

- **Decision:** when white text on the accent would read below 4.5 : 1, the accent script writes black text on it, in
  Qt and GTK apps: selected rows, menu and menu bar highlights, checked buttons. In Dark Qt apps the default button
  becomes an accent tint.
- **Why:** the accent follows the wallpaper, and white on a yellow one is 1.7 : 1 ([GG-062](issues.md#gg-062)). Black
  reads above 4.5 : 1 wherever white does not.
- **Where:** `bin/goldengate-sync` (`needs_dark_text`, `darken_text`, `ON_ACCENT`, `MARKS_ON_ACCENT`,
  `DEFAULT_BUTTON`, `build_gtk`).
- **Limits:**
  - Extras only: without the script the theme keeps its own blue, where white is right.
  - The white ticks and dots of checkboxes and radio buttons stay white.
  - Plasma and Qt Quick controls that are not Kvantum's follow Plasma's own colours.

<a id="d-38"></a>
## D-38 Scrollbars: one grey pill that widens under the pointer (user decision, 2026-12-24)

- **Decision:** in Qt apps, GTK apps and Plasma widgets the thumb is a round grey pill, 7 px at rest and 11 px under
  the pointer, with no arrows, on a faint track of 11 px where there is one. It does not take the accent.
- **Why:** each toolkit drew its own, and the Qt thumb could hardly be seen ([GG-063](issues.md#gg-063)). macOS uses
  an 11 pt pill in a 15 pt track and a thinner one while scrolling. The thumbs here read at 3 : 1 or better against
  the window.
- **Where:** `tools/make-controls.py` (`draw_kvantum_scrollbars`, `draw_plasma_scrollbars`); `scrollbar` in
  `gtk/sass/gtk/_common-3.0.scss` and `_common-4.0.scss`, sizes in `$scrollbar_thumb` and `$scrollbar_wide`.
- **Limits:**
  - Qt apps: no track under the pointer (Kvantum draws one always or never), and the thumb widens only when the
    pointer is on the thumb itself.
  - A dark thumb over dark content in Light, such as a photo, is hard to see. macOS switches its colour there.
  - The Plasma bar is 15 px wide instead of 12, so lists in pop-ups are 3 px narrower.
  - Browsers and Electron apps draw their own.

<a id="d-39"></a>
## D-39 A window behind: full-strength text, grey instead of the accent (user decision, 2026-12-24)

- **Decision:** in a window without focus, text keeps the colour it has in the window in use. What was filled with the
  accent turns grey: selected rows, text selection, checkboxes, radio buttons, switches, sliders, progress bars, checked
  buttons and the default button. GTK titles fade to a grey that still reads.
- **Why:** macOS fades the window buttons, title and toolbar and leaves the content's text alone, while Qt apps here drew
  their text at about 2.5 : 1 ([GG-064](issues.md#gg-064)). The user chose grey over keeping the accent.
- **Where:** `inactive.*` in both `.kvconfig` files; `tools/make-controls.py` (the `-inactive` drawings,
  `INACTIVE_SELECTION`, `INACTIVE_FILL`); `gtk/sass/gtk/_inactive.scss`; `GGSwitchIndicator.qml` and `ProgressBar.qml`;
  `ON_ACCENT` in `bin/goldengate-sync`, which no longer writes black text on a selection that is grey.
- **Limits:** a theme cannot reach these, and they keep the accent in a window behind.
  - Qt Quick apps (System Settings): selection, checkboxes, radio buttons and sliders. Kvantum is given no widget
    there, so it cannot tell that the window is not in use. Switches and progress bars are our own and do turn grey.
  - Dolphin's Places sidebar, for the same reason ([GG-065](issues.md#gg-065)).
  - Qt's default button: Kvantum has no inactive drawing for it.
  - Qt window titles keep full strength: `plasma-apply-colorscheme` writes the active title colour over the faded one
    in the scheme. Toolbar icons in Qt apps do not fade either.

<a id="d-40"></a>
## D-40 Progress bars, pop-up buttons and steppers as in macOS (user decision, 2026-12-25)

- **Decision:** progress bars are 6 px in the whole accent with a track that shows; a pop-up button has a chevron up
  and one down, without a disc; an editable drop-down has one down chevron (in GTK apps on a small grey button inside
  the field); the arrows of a spin box in Qt apps are stacked in a small grey capsule inside the field. The general
  down and up arrows are chevrons too.
- **Why:** it is what macOS does. On the spin box the user chose the stacked arrows over keeping − +, knowing that each
  arrow is a smaller target (16 by 13 px against 24 by 26) and that the number sits closer to the edge (5 px against
  14).
- **Where:** `vertical_spin_indicators=true` in both `.kvconfig` files; `draw_kvantum_pickers`, `draw_plasma_progress`
  and `draw_gtk_chevron` in `tools/make-controls.py`; `gtk/sass/gtk/_pickers.scss`; `SpinBox.qml` in the extras style,
  which the login check now loads too.
- **Limits:**
  - macOS 27 puts the stepper just outside its field. Kvantum only draws it inside, and then leaves 3 px at most
    beside the number.
  - Kvantum draws the arrow of an editable drop-down with the general down arrow, so it has no button behind it in Qt
    apps.
  - GTK and Plasma spin boxes keep − +; Plasma drop-downs keep their single down chevron. Left and right arrows are
    unchanged.
  - The busy bar is solid: Qt apps draw busy and ordinary bars from one drawing.
  - A switched-off bar is grey in Qt apps in Light and in GTK apps, a faded accent elsewhere.
  - Qt Quick apps fill the bar with the colour scheme's selection colour, which Plasma makes softer than an accent
    chosen in System Settings. So do their switches, as before.

<a id="d-41"></a>
## D-41 Pop-ups and tooltips: a middle fill, floating, small tooltips (user decision, 2026-12-25)

- **Decision:** Plasma pop-ups and tooltips are filled 75% in Dark and 65% in Light (they were 50% and 55%); the pop-ups
  of the theme's menu bar float below it with four round corners; tooltip corners are 10 px with 8 px around the text;
  there is no line under a pop-up's title.
- **Why:** over a white window with no blur, Dark pop-up text was 2.0 to 2.8 : 1. A first suggestion of 80% and 75%
  reached 4.5 : 1 for nearly all text, but the user found it too solid. macOS lets about half the background through its
  Light notification (measured), and the old fill was close to that. The middle keeps main text at 5.5 : 1 or better in
  the worst case and more of the glass.
- **Where:** `tools/make-corners.py` (fill, tooltip shape, title line), `panel.floatingApplets` in both layout scripts.
- **Limits:**
  - Small grey text and the highlighted row are 3.8 to 4.6 : 1 over plain white or black. A blur effect cannot help
    there.
  - This ends the one shared tint of [D-16](#d-16-one-tint-for-every-glass-surface-menus-and-tooltips-included-2026-12-18)
    for pop-ups and tooltips: menus are 80% ([D-33](#d-33-menus-macos-rows-and-highlight-on-a-fill-that-stays-readable-user-decision-2026-12-23))
    and the dock is clearer ([D-28](#d-28)).
  - The app launcher uses the same drawing, so it changes too.
  - Floating reaches a desktop only with the theme's panel layout; otherwise it is a panel setting.
  - Control Center tiles, the notification layout, the volume card and an accent circle on today's date are Plasma's
    to decide, not a theme's.
  - GTK app tooltips keep their 12 px corners.

<a id="d-42"></a>
## D-42 Window buttons: Golden Gate colours, a clear grey behind, a 32 px title bar (user decision, 2026-12-25)

- **Decision:** close, minimize and maximize are #f56a61, #fdc11a and #5ecb42 with a darker outline of each colour; in a
  window behind they are a clear grey; under the pointer the symbol is a dark shade of the button, in Light and Dark;
  the title bar is 32 px high (it was 26) with 8 px at each side. The GTK theme draws the same buttons.
- **Why:** macOS Golden Gate's buttons are softer than the old colours and stay visible in a window behind, where ours
  were 1.2 : 1 against the title bar. At 26 px the buttons sat 14 px from the top and 18 from the side; at 32 they are
  17 and 16, close to Apple's 16 and 16. The user chose this over keeping the shorter bar.
- **Where:** `klassy/GoldenGate.klpw` (colours, margins), `tools/make-window-buttons.py` (the GTK pictures, which reads
  its colours from the preset).
- **Limits:**
  - Klassy has one set of colours for Light and Dark, so ours sit between Apple's two.
  - Klassy fills a button flat; Apple's are softly shaded. GTK stays flat to match.
  - GTK apps keep their own header bar height.
  - The Aurorae fallback is unchanged.
- **Related:** [D-11](#d-11-window-buttons-on-the-right-user-decision-2026-12-18), [D-12](#d-12-smaller-window-buttons-user-decision-2026-12-18): the button size is unchanged.
