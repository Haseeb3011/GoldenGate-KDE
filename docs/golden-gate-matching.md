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

Last updated: 2026-12-23.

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
| Other controls (checkboxes, switches, sliders, tabs, lists, scrollbars, menus) | not started | |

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

## What KWin can do

- **Blur strength is one setting for every surface.** The dock cannot be lightly blurred while menus are
  heavily blurred.
- **It works in screen pixels,** so the same strength looks twice as strong on a 100% screen as on a 200% one.
- Measured blur width (sigma, screen px), the same for KWin's Blur and Better Blur DX:

| Strength | 1 | 2 | 3 | 4 | 5 |
| --- | --- | --- | --- | --- | --- |
| Sigma | 3 | 5.5 | 12.5 | 19.5 | 29.5 |

  Strength 1 equals the macOS dock on a 200% screen, and is stronger than it on a 100% screen.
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
