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
visible effect. `IconSize=Tiny` was too small to click ([GG-014](issues.md#gg-014)).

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
**How.** `tools/make-slider-handles.py` writes all three toolkits from one design, so they stay in step.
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
