# Matching macOS Golden Gate

The current work: bring GoldenGate closer to macOS Golden Gate (macOS 27), one component at a time.
This page holds the goal, the rules, where each component stands and what has been measured. Update it in
the same sitting as any decision, measurement or change.

## Goal

A KDE Plasma theme that looks and feels like Golden Gate where a theme can, and stays at home in KDE where it
cannot. One-to-one is not required.

## Rules

- **One component at a time**, each judged on its own. A tint or blur chosen for one surface does not have to
  match another.
- **Every review shows three things side by side:** as it is now, as suggested, and macOS. Nothing changes in
  the project until the suggestion is approved.
- **Stay a theme.** No scripts or services that run on the user's system to fake a macOS behaviour.
- **Readability is never traded for looks.** Check every see-through surface over plain white, plain black
  and a busy picture, with no blur effect. Aim for 4.5:1 for text.
- **Light and Dark together.**
- **Apple's pictures stay out of the repository** (captures and wallpapers). See [publishing.md](publishing.md).

## Where each component stands

Last updated: 2026-12-25.

| Component | State | Notes |
| --- | --- | --- |
| Corners (windows, menus, pop-ups, dock) | **applied** | [D-25](design-decisions.md), [GG-048](issues.md#gg-048) |
| Dock edge lighting | **applied** | like macOS, [D-28](design-decisions.md#d-28) |
| Dock glass tint | **applied** | 35% in Dark and Light, dots ringed, [D-28](design-decisions.md#d-28) |
| Menu bar size | **applied** | 32 px, attached (30 asked for, Plasma's floor for this shape is 32); reaches a desktop only with the layout, [D-28](design-decisions.md#d-28) |
| Menu bar background | **applied** | shaded 70% Dark / 55% Light, dock's shape and edge, [D-29](design-decisions.md#d-29), [GG-049](issues.md#gg-049) |
| Blur and glass effect | **decided** | tuned "edge" at strength 1 ([D-26](design-decisions.md#d-26)); used in all comparisons from now on |
| Buttons and text fields | **applied** | 26 px, [D-27](design-decisions.md#d-27), [GG-050](issues.md#gg-050), [GG-051](issues.md#gg-051) |
| Toolbar and segmented buttons | **applied** | capsules in Qt and GTK, grey selection (a pill in GTK, square inside a Qt capsule), [D-30](design-decisions.md#d-30), [GG-052](issues.md#gg-052) |
| Checkboxes, radio buttons and switches | **applied** | 16 px boxes, 36 by 16 switches, [D-32](design-decisions.md#d-32), [GG-053](issues.md#gg-053) to [GG-055](issues.md#gg-055) |
| Menus and drop-down lists | **applied** | macOS rows, highlight and ticks, 80% fill in Qt apps, [D-33](design-decisions.md#d-33), [GG-056](issues.md#gg-056) |
| Sliders | **applied** | 20 by 16 knob, 6 px track, dot tick marks, [D-34](design-decisions.md#d-34), [GG-057](issues.md#gg-057), [GG-058](issues.md#gg-058) |
| Tabs | **applied** | a round pill in a 24 px capsule with round ends in Qt apps, normal label colour in GTK apps, [D-35](design-decisions.md#d-35), [GG-059](issues.md#gg-059), [GG-060](issues.md#gg-060); in GTK apps the capsule ends with the tabs |
| Lists, trees and sidebars | **applied** | accent on the selected row in Qt and GTK apps, chevrons in trees, [D-36](design-decisions.md#d-36), [D-37](design-decisions.md#d-37), [GG-061](issues.md#gg-061), [GG-062](issues.md#gg-062) |
| Scrollbars | **applied** | a grey pill, 7 px at rest and 11 px under the pointer, [D-38](design-decisions.md#d-38), [GG-063](issues.md#gg-063) |
| Inactive windows | **applied** | text at full strength, grey instead of the accent, [D-39](design-decisions.md#d-39), [GG-064](issues.md#gg-064); Qt Quick apps and Dolphin's sidebar keep the accent, [GG-065](issues.md#gg-065) |
| Progress bars, combo boxes, spin boxes | **applied** | 6 px bars, chevrons, stacked stepper, [D-40](design-decisions.md#d-40), [GG-066](issues.md#gg-066) to [GG-069](issues.md#gg-069); the busy spinner is done ([D-20](design-decisions.md)) |
| Pop-ups: tray, notifications, volume, tooltips, calendar | **applied** | floating, 75% / 65% fill, small tooltips, [D-41](design-decisions.md#d-41), [GG-070](issues.md#gg-070), [GG-071](issues.md#gg-071) |
| Window buttons | **applied** | Golden Gate colours, grey behind, dark symbols, 32 px title bar, [D-42](design-decisions.md#d-42), [GG-072](issues.md#gg-072), [GG-073](issues.md#gg-073) |
| Menu bar in a window, dialogs, group boxes, header bars | not reviewed | |
| Launcher, splash, GTK window frame, fallback window buttons, colours, status icons | not reviewed | |

## What has been measured in macOS

Measured from 2x captures; "pt" is a logical pixel. Accurate to about 1 pt.

| Thing | macOS Golden Gate |
| --- | --- |
| Corner radius (as an equivalent circle) | window 16, menu 12, pop-up 20, dock 22; all continuous curves, not circles |
| Menu bar | 30 pt tall, no background, 20 pt at each end; text turns dark or light to suit the wallpaper |
| Dock | about 76 pt tall, icons 46 pt, one every 60 pt |
| Dock rim | light line along top and bottom, thin dark line down the sides, faint at the corners, no shadow |
| Dock blur | Gaussian, sigma about 1.7 pt (3.3 screen px at 2x): very light |
| Menu blur | heavy: nothing behind stays readable |
| Dock colour | colours behind are about 1.7 times more vivid; 55% of the brightness passes in Dark, 61 to 67% in Light |
| Dock lensing | barely measurable: a line behind shifts by 1.5 pt at most, only in the first few points inside the edge |
| Push button | 24 pt tall (20 in alerts, 27 and pill-shaped for a large default button), radius about 6; light grey fill, no border; default: solid blue, white text |
| Text field | 24 to 26 pt tall, radius about 7; white with a thin light border (a darker fill in Dark, from Apple's macOS 26 art) |
| Focus ring | about 3 pt, the accent at half strength |
| Toolbar capsule | 36 pt tall, fully round; single buttons are circles; 8 pt between groups |
| Selected pill in a capsule | 28 pt tall, 4 pt inside; light grey, normal text; separators 1 by 20 pt between the others |
| Checkbox | 16 pt, corner radius 5; unchecked flat grey, no border; checked solid blue, white tick about 2 pt thick |
| Radio button | 16 pt; white dot about 5 pt |
| Switch in a list | 36 by 16 pt, knob a 21 by 13 pt pill, soft shadow; off track light grey |
| Switch at the top of a settings pane | 44 by 20 pt (no Dark capture of either size) |
| Space before a checkbox label | about 5.5 pt |
| Menu row | 24 pt; separators 1 pt, inset 16 pt, in an 11 pt gap |
| Menu highlight | solid blue, 5 pt inside the menu, corner radius 7; text 16 pt from the menu edge |
| Menu items that are on or off | a tick on the left when on, nothing when off; submenus marked by a thin chevron |
| Slider | knob 20 by 16 pt, track 6 pt; filled part in the accent, empty part light grey (about 1.4 : 1 in Light) |
| Slider tick marks | dots 2 by 2 pt, 3 pt below the track; black at about 25% in Light, white at about 24% in Dark |
| Control Center slider | a thin white bar with no knob |
| Tab view | one round capsule, 26 to 30 pt tall, a grey pill on the selected tab, normal text on all, thin lines between the others |
| Window tabs | a 28 pt capsule across the window, the selected tab white and 24 pt, tabs share the width |
| List rows | 22 pt in plain lists and column view, 24 pt in tables (header about 28), 32 pt in sidebars |
| List selection | solid blue, white text; corner radius about 8 in column view and sidebars, square in boxed lists and tables; grey in an inactive window (#dfdfdf) |
| Sidebar selection | 10 pt inside the sidebar; accent in System Settings; grey #d7d7d6 with bold text in Finder |
| Every other row | #f7f7f7 and #efefef (Light table) |
| Trees | thin chevrons, no branch lines |
| Scrollbar, always shown (macOS 26, Light) | 11 pt round thumb #7a7a7a in a 15 pt track with an #f3f3f3 pill; Apple gives 15 pt, or 11 pt small |
| Scrollbar, default | shown while scrolling, thinner (about 7 pt); not measured from a capture |
| Window behind: content text | unchanged (14.5 : 1 in Light, 9.9 : 1 in Dark) |
| Window behind: title and toolbar | faded to about 2 : 1 (Light) and 2 to 3 : 1 (Dark); window buttons grey |
| Window buttons | 14 pt, 23 pt apart, centre 16 pt from the corner (26 with a toolbar); title bar 32 pt; softly shaded, thin darker rim |
| Window button colours | Light red #f87a71, yellow #fdc632, green #7ed356; Dark red #f25a50, yellow #fdbd01; behind #d1d0cc (Light), #4f4e4e (Dark) |
| Notification (Light) | about 48% of the background shows through, blurred by about 24 px at 2x (fitted against the same desktop without it) |
| Tooltip | small, one line, corners about 5 pt, nearly opaque (Apple’s macOS 26 art) |
| Progress bar | 6 pt (Apple’s macOS 26 art), 8 pt in the Golden Gate copy window; solid blue; the busy bar fades towards its tail |
| Pop-up button | 24 pt, radius about 7, grey fill, chevrons up and down about 7.5 by 10.5 pt, 10 pt from the end; in settings lists a 20 pt grey disc |
| Editable drop-down | a field with a small grey button (23 by 17 pt) holding a down chevron |
| Stepper | 20 by 24 pt, up and down halves with a line between, 5 pt beside its field (inside it in macOS 26 art) |

## Inactive windows

Applied 2026-12-24 ([D-39](design-decisions.md#d-39), [GG-064](issues.md#gg-064), [GG-065](issues.md#gg-065)). The
user chose grey, as in macOS, over keeping the accent.

| In a window behind | Before | Now | macOS |
| --- | --- | --- | --- |
| Text in Qt apps (Light) | 2.4 to 2.6 : 1 | 10 : 1 or better | unchanged |
| Selected row, checkboxes, sliders (Qt, GTK) | accent or mixed | grey | grey |
| Title, GTK apps (Light) | 3.3 : 1 | 4.6 : 1 | about 2 : 1 |
| Title, Qt apps | full strength | full strength | about 2 : 1 |
| Qt Quick apps: selection, checkboxes, sliders | accent | accent (not reachable) | grey |

The colour schemes give the inactive title a faded colour, but `plasma-apply-colorscheme` writes the active one into
`kdeglobals`, so Qt window titles stay at full strength. `[ColorEffects:Inactive]` was tried for Qt Quick selections
and made no difference.

## Progress bars, drop-downs and spin boxes

Applied 2026-12-25 ([D-40](design-decisions.md#d-40)). The user chose stacked arrows for the spin boxes of Qt apps.

| | Before: Qt / GTK 4 / Qt Quick / Plasma | Now | macOS |
| --- | --- | --- | --- |
| Progress bar (px) | 6 / 4 / 6 / 6 | 6 | 6, or 8 in the copy window |
| Empty part in Plasma, Dark | 1.05 : 1 | 1.54 : 1 | clearly visible |
| Pop-up button | chevrons in a disc / no arrow / disc / down chevron | chevrons; Plasma as before | chevrons |
| Editable drop-down | filled triangle / split button / triangle / chevron | down chevron | down chevron on a grey button |
| Spin box | − + / − + / stacked − + / − + | stacked chevrons in Qt and Qt Quick | stepper, 20 by 24 pt |
| Click area of each arrow in Qt apps (px) | 24 by 26 | 16 by 13 | about 20 by 12 |

What the toolkits allow ([D-40](design-decisions.md#d-40)):

- **Kvantum** puts stacked arrows inside the field only, and then pads the number by 3 px at most.
- **Kvantum** draws the arrow of an editable drop-down with the general down arrow, so it cannot get a button of its own.
- **GTK** and **Plasma** spin boxes cannot stack their buttons in a theme.
- **Plasma** drop-downs share their arrow with every down arrow in the shell.

## Pop-ups

Applied 2026-12-25 ([D-41](design-decisions.md#d-41)). The user chose a fill between macOS and the most readable one.

| | Before | Now | macOS |
| --- | --- | --- | --- |
| Light: background that shows through | 45% (fill 55%) | 35% (65%) | about 48% |
| Dark fill | 50% | 75% | no capture to measure |
| Under the menu bar | attached | floating, four round corners | floating |
| Tooltip corners / space around the text (px) | about 22 / 12 | 10 / 8 | about 5, tight |
| Line under the title | yes | no | no |

| Worst contrast, no blur | Before | Now |
| --- | --- | --- |
| Dark over white, main text | 2.4 to 2.8 : 1 | 5.5 to 6.4 : 1 |
| Light over black, main text | 4.6 to 6.2 : 1 | 6.3 to 8.5 : 1 |
| Small grey text, and the highlighted tray row | 2.0 to 3.4 : 1 | 3.8 to 4.6 : 1 |

A blur effect does not change the worst case: a plain white or black stays plain. Over a busy picture with blur 3, the
new fill takes notification text from 4.1 to 7.5 : 1 (Dark) and 5.0 to 6.7 (Light).

What Plasma allows: no Control Center tiles, its own notification layout and volume pop-up, and one drawing for today's
date and every hovered row.

## What KWin can do

- **Blur strength is one setting for every surface.** The dock cannot be lightly blurred while menus are
  heavily blurred.
- **It works in screen pixels,** so the same strength looks twice as strong on a 100% screen as on a 200% one.
- Measured blur width (sigma, screen px), the same for KWin's Blur and Better Blur DX:

| Strength | 1 | 2 | 3 | 4 | 5 |
| --- | --- | --- | --- | --- | --- |
| Sigma | 3 | 5.5 | 12.5 | 19.5 | 29.5 |

  Strength 1 equals the macOS dock on a 200% screen, and is stronger than it on a 100% screen.
- From 2026-12-25 the user runs strength 3 (and may try 4), and pop-up comparisons are drawn with their settings. The
  macOS notification's blur is nearer strength 4.
- **Better Blur DX 2.6.0 refraction** has two modes. "Concave (Lens)" shifts what is behind sideways, more towards the
  ends of a wide surface (20 to over 100 px at strength 14). "Basic (Bulge)" stays at the edge. A negative strength
  does nothing.
- KWin's own Blur already makes colours 1.5 times more vivid.
- The blur and glass effect belong to the user's desktop, not to the theme: the installer does not set them.

## Buttons and text fields

| | Before: Qt / GTK / Plasma | Now | macOS |
| --- | --- | --- | --- |
| Button height (px) | 26 / 28 / 30 | 26 | 24 |
| Field height (px) | 30 / 28 / 29 | 26 | 24 to 26 |
| Field at rest | grey fill, like a button | white (Dark: darker), 1 px border | white, thin border |
| Focus ring | thin | 3 px, accent at half strength | about 3 pt |
| Default button | Qt Light: only a corner mark | Qt Light: tint and outline; Qt Dark and GTK: solid | solid blue |

What the toolkits allow:

- **Kvantum** draws the default button over the normal button and under the normal text, so Light cannot have white text.
- **Kvantum** rounds a frame up to `frame.expansion` only if the theme has `expand-<element>-normal`; drawings must be
  the size of that radius (6), or borders come out thicker than drawn.
- **The Plasma style** has no drawing for a default button, and one drawing for both pressed and checked.
- **Kvantum joins only toolbar buttons that touch**, so toolbar item spacing would break the capsules, and the theme
  adds no gap beside a widget such as Dolphin's location bar. A gap seen before that bar is Dolphin lining it up with
  the file view. For one after it, the user adds a separator in *Configure Toolbars*.
- **Arrows on buttons with a hidden menu** (Back, Forward, the view button) stay for now
  ([D-31](design-decisions.md#d-31)). macOS has none. `indicator.size=0` in `[PanelButtonTool]` and `[ToolbarButton]`
  removes them; tried in a scratch Dolphin (Dark), where press-and-hold is then the only sign of the menu.
- The Plasma focus ring is placed outward by its own margins, so they must be near zero for it to sit on the field.

## Checkboxes, radio buttons and switches

| | Before: Qt / GTK / Plasma / System Settings | Now | macOS |
| --- | --- | --- | --- |
| Box (px) | 16 (Plasma radio button 18) | 16 | 16 |
| Switch in a list (px) | none / 42 by 18 / 38 by 17 / 38 by 18 | 36 by 16 | 36 by 16 |
| Space before the label (px) | 12 / 4 / 5 / 7 | 6 (Plasma 5, System Settings 7) | about 5.5 |

What the toolkits allow:

- **Kvantum** puts 6 px between box and label itself; `text.margin.left` adds to it, so it is 0.
- **GTK** takes the space from the box's own right margin, not from the label.
- **Plasma** draws the unchecked box with the button's drawing, shows partly checked as a faded tick, and sizes a radio
  button from `hint-size`.
- **Qt widget apps** have no switches.

## Menus

| | Before: Qt / GTK / Qt Quick | Now | macOS |
| --- | --- | --- | --- |
| Row (px) | 26 to 28 / 25 to 26 / 30 | 26 / 24 / 24 | 24 |
| Highlight inside the menu (px) | 10.5 / 6 / 11 | 10.5 / 5 / 5 | 5 |
| Highlight | corner about 3, pale in Light / solid / pale with an outline | solid accent, radius 7 | solid blue, radius 7 |
| On and off | boxes and circles | tick and nothing | tick and nothing |
| Menu fill (Light / Dark) | Qt 55% / 50% | Qt 80% | glass with heavy blur |

What the toolkits allow ([D-33](design-decisions.md#d-33)):

- **Kvantum** keeps items at least a corner radius from the menu edge, greys the text of a window that is not active,
  and draws the highlight with the `menuitem-normal` pieces.
- **GTK 4** passes hover on to the tick, so a menu rule has to name `:hover` and `:checked:hover` too.
- **Qt Quick** menus come from KDE's style; the extras style replaces the menu, its items and separators.

## Sliders

| | Before: Qt / GTK / Plasma | Now | macOS |
| --- | --- | --- | --- |
| Knob (px) | 28 by 18 / 26 by 16 / 30 by 20 | 20 by 16 | 20 by 16 |
| Track (px) | 6, but 4 in Light / 6 / 6 | 6 | 6 |
| Tick marks | lines / lines / none | dots, 1 by 2 (Qt) and 2 by 2 (GTK) | dots, 2 by 2 |
| Glass while held (px) | 34 by 22 / 36 by 24 / 30 by 20 | 30 by 22, Plasma 20 by 16 | no capture |

What the toolkits allow ([D-34](design-decisions.md#d-34)):

- **Kvantum** draws a tick into a box 1 px wide, so a round one comes out as a small oval, and it leaves a short stub
  of track beside the knob at 0% and 100%.
- **Plasma** cannot enlarge the knob while it is held, and cannot show a knob only during a drag, so there is no
  Control Center style.

## Tabs

| | Before: Qt / GTK / Plasma | Now | macOS |
| --- | --- | --- | --- |
| Around the tabs | none / capsule / none | capsule (Qt, GTK), round ends | capsule, round ends |
| Selected tab | box, corners about 6 / pill / box, small corners | round pill | round pill |
| Height in Qt apps (px) | 30 | 24 | 26 to 30 |
| Unselected label, contrast | normal / 2.6 : 1 / normal | 9.4 : 1 or better in Qt | normal text |
| Lines between the others | none | none | thin |

What the toolkits allow ([D-35](design-decisions.md#d-35)):

- **Kvantum** draws each tab by itself. A capsule is possible only by joining the unselected tabs and sliding them
  under the selected one; with separator lines it joins the selected tab too, which then gets square sides.
- **Plasma** draws only the highlight of the selected tab.
- **System Settings** adds its own space around tabs, so they are taller there.
- **GTK** makes a notebook's tab strip as wide as its page, so each tab paints its own part of the capsule, and the
  round pill is an image.

## Lists

| | Before: Qt / GTK 3 / GTK 4 | Now | macOS |
| --- | --- | --- | --- |
| Selected row | grey / accent in tables / grey | accent, corners about 7 | accent, corners about 8 or square |
| Selected text, worst contrast (Light) | 1.6 : 1 / readable / readable | 5 : 1 on the theme's blue | white on blue |
| Trees | branch lines | thin chevrons | thin chevrons |
| Every other row (Light, Qt) | #efefef | #f5f5f5 | #f7f7f7 and #efefef |

What the toolkits allow ([D-36](design-decisions.md#d-36)):

- **Kvantum** draws each row by itself, so neighbouring selected rows cannot merge, and its text colours beat the
  colour scheme's.
- One style draws every list: a sidebar cannot be told from a table.
- Kvantum and GTK do not follow the accent on their own; the accent script re-tints them, and picks black or white
  text ([D-37](design-decisions.md#d-37)).

## Scrollbars

| | Before: Qt / GTK / Plasma | Now | macOS |
| --- | --- | --- | --- |
| Thumb at rest (px) | about 8 / 4 to 5 / 6 | 7 | about 7 while scrolling, 11 when always shown |
| Under the pointer | 8 / 10 to 11 / 6 | 11 | 11 |
| Contrast at rest, Light | 1.2 : 1 / 2.1 / 3.1 | 3.1 to 3.4 : 1 | 4.3 : 1 when always shown |
| Contrast at rest, Dark | 1.4 : 1 / 2.8 / 4.0 | 4.0 to 4.3 : 1 | not measured |
| Track under the pointer | none / yes / yes, with a line beside it | none / yes / yes | yes |

The macOS values come from macOS 26 captures; no Golden Gate capture here shows a scrollbar.

What the toolkits allow ([D-38](design-decisions.md#d-38)):

- **Kvantum** draws the groove always or never, so a bar that hides has no track. It widens the thumb only for the
  state the thumb itself is in.
- **Plasma** and **GTK** show the track under the pointer.

## Glass settings that measure like macOS

Better Blur DX 2.6.0, on a 200% screen. Within the accuracy of the captures: blur 3.4 px (macOS 3.3), colour 1.69
and 1.71 times in Dark and Light (macOS 1.66 and 1.72), edge shift 0 to 2 px (macOS 0 to 3).

| Setting | Value |
| --- | --- |
| Blur strength | 1 |
| Noise | 0 |
| Brightness, Contrast | 100% |
| Saturation | 170% |
| Refraction mode | Basic (Bulge) |
| Refraction strength, edge size, falloff | 8, 2, 3 |
| Refraction corner radius | 18 |
| RGB fringing | 2 |
| Corner radius | 16 |

For the dock tint (35% was chosen for both): macOS in Dark is between "now" (50% of the brightness passes) and "middle" (65%), so a 45%
tint would be closest. In Light, "middle" matches, though macOS tints grey rather than white.

## How comparisons are made

See [testing.md](testing.md#comparing-with-macos-golden-gate).

## Window buttons

Applied 2026-12-25 ([D-42](design-decisions.md#d-42)): the user took the suggestion with the taller title bar. The
right-hand side stays ([D-11](design-decisions.md)).

| | Before | Now | macOS |
| --- | --- | --- | --- |
| Size / spacing (pt) | 15 / 23 | the same | 14 / 23 |
| Qt: red, yellow, green | #ff5f57 #febc2e #28c840 | #f56a61 #fdc11a #5ecb42, darker rim | see the table above |
| Behind, Light / Dark (contrast with the title bar) | 1.16 / 1.2 : 1 | 1.5 / 1.8 : 1 | 1.4 / 1.7 : 1 |
| Symbols under the pointer | black in Light, white in Dark | dark shade of the button | dark shade (not captured) |
| Title bar; centre from top / side | 26; 14 / 18 | 32; 17 / 16 | 32; 16 / 16 |

- Klassy has one set of colours for Light and Dark and cannot shade a button, so GTK stays flat too.
- GTK draws its buttons from pictures (`tools/make-window-buttons.py`), now in the same colours as Qt apps.
- The Aurorae fallback is its own item.
