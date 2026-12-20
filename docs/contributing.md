# Contributing

Thanks for helping. This project is a theme: the bar for adding scripts, services or dependencies is high
([D-08](design-decisions.md#d-08-core-is-plain-files-extras-are-opt-in-2026-12-18)).

## Before you change something

1. Read [architecture.md](architecture.md) and [design-decisions.md](design-decisions.md).
2. If you touch what the installer changes, read [install-and-uninstall.md](install-and-uninstall.md).
3. Test in an isolated session only ([testing.md](testing.md)). Never run the installers against your own
   desktop with a scratch `HOME`.

## Rules

- **Core stays plain files.** Anything that runs a script, starts a service, sets an environment variable
  or needs another package belongs behind an extras flag, and `uninstall.sh --extras` must remove it.
- **Everything the installer changes is saved and restored.** New setting: add it to the saved-settings
  table, restore it in `uninstall.sh`, and run the round-trip test.
- **Never assume an icon theme, cursor theme or package exists.** Check and degrade.
- **Never assume one distribution's layout.** Command names, library paths and the init system differ; test installer
  changes with [`tools/distro-test.sh`](../tools/distro-test.sh).
- **Same material everywhere.** New surfaces reuse the glass tint and outline.
- **Light and Dark together.** A visual change is not done until both are rendered.
- **No Apple logos or other trademarked artwork.**
- **Keep credits.** Do not remove the original author's credit.
- **Scripts are bash** with `bash -n` clean, quote every path (the project folder may contain spaces,
  [DEV-09](issues.md#dev-09)), and the Python helper must run on the system Python 3 with no packages.

## Docs go with the change

- Fixed a bug or hit a problem: add an entry to [issues.md](issues.md) in the same commit, using
  [templates/issue-entry.md](templates/issue-entry.md), and add its row to the index.
- Made or reversed a decision: update [design-decisions.md](design-decisions.md).
- Changed install, uninstall or `get.sh`: update [install-and-uninstall.md](install-and-uninstall.md).
- Changed what users see or run: update the root `README.md`.

## Commits and pull requests

- One logical change per commit. Subject in the imperative, under 72 characters, saying what and why:
  `Restore Klassy settings on uninstall`, not `fixes`.
- Mention the issue id in the body (`Fixes GG-021`).
- A pull request says what changed, how it was checked (renders, round trips), and attaches before/after
  images for visual changes.
- Do not commit generated scratch output, `__pycache__`, or screenshots other than the shipped previews.

## Reporting a bug

Open an issue with: Plasma and Kvantum versions, whether you installed with extras, what you expected, what
you saw, and a screenshot. If the installer or uninstaller is involved, say whether `~/.config/goldengate/`
exists and attach `previous`.
