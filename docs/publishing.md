# Publishing

## Where it lives

- Repository: <https://github.com/Haseeb3011/GoldenGate-KDE> (public).
- One-line install: `curl -fsSL https://raw.githubusercontent.com/Haseeb3011/GoldenGate-KDE/main/get.sh | bash`
- Licence: GNU LGPL v3 (`LICENSE`), inherited from MacTahoe KDE. The GTK sources in `gtk/` are MIT
  (`gtk/COPYING`). The wallpapers declare CC-BY-SA-4.0 in their metadata.

## Credits

GoldenGate KDE is a fork of [MacTahoe KDE](https://github.com/vinceliuice/MacTahoe-kde) by
[Vince Liuice](https://github.com/vinceliuice). Their artwork and structure are the starting point; the
repository keeps their commit history. The GTK styles come from the MacTahoe GTK theme by Vince Liuice and
the WhiteSur developers. Keep these credits in `README.md`, `AUTHORS`, and the `Authors` fields of the
metadata files.

## Release checklist

Before tagging a release:

1. `git status` clean on `main`; `docs/issues.md` has an entry for every fix since the last release.
2. Static checks pass ([testing.md](testing.md#static-checks)).
3. The three install round trips pass ([testing.md](testing.md#install-round-trip-test)).
4. `get.sh` test passes, then run it for real once against the published repository in a throwaway home.
5. Renders checked in Dark and Light; previews regenerated if the look changed.
6. `README.md` and `docs/` still describe what the scripts do.
7. Tag with a version (`vX.Y.Z`), push the tag, and create the GitHub release with short notes.
   Recommend pinned installs for people who want stability: `GG_REF=vX.Y.Z`, plus `GG_SHA256` of the tarball.

## Open risks

- **Wallpaper provenance ([GG-027](issues.md#gg-027)).** The images are declared CC-BY-SA-4.0 upstream, but
  their original source is not recorded and they resemble macOS wallpapers. If they are Apple's, they are
  not Vince's or ours to license. Verify, or replace them with images of known origin, and record the
  source here.
- **Author email in metadata ([GG-026](issues.md#gg-026)).**
- **Trademarks.** "macOS" and "Golden Gate" describe a style; no Apple logo ships. Do not add one
  ([D-10](design-decisions.md#d-10-no-apple-branding-2026-12-18)).
- **Icons and cursors.** The global theme expects the MacTahoe icon and cursor themes, a separate download
  by the original author. The installer handles their absence. We do not redistribute them.
- **`curl | bash`.** It asks users to trust `get.sh`. The README offers the clone route and a pinned,
  checksummed install. Keep `get.sh` small and readable.
- **Plasma updates.** Plasma 6 minor releases can change SVG element names and qqc2-desktop-style. The Qt
  Quick style has a safety probe; the SVGZ files do not, so re-render after Plasma updates.

## Not done

- A pre-built static GTK theme (no `sassc`): see [D-06](design-decisions.md#d-06-gtk-from-mactahoe-gtk-built-locally-user-decision-2026-12-18).
- Removing the legacy `metadata.desktop` files ([GG-028](issues.md#gg-028)).
- Packaging (AUR, Flatpak-style stores, KDE Store listing).
