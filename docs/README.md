# GoldenGate KDE documentation

This folder is the project's memory: how the theme is built, why it is built that way, what went wrong
along the way, and how to test and release it. If you are new here, read the first three in order.

| Read | When |
| --- | --- |
| [architecture.md](architecture.md) | What every folder and file is, and how the pieces fit together |
| [install-and-uninstall.md](install-and-uninstall.md) | What the installer changes on a user's system, and how uninstall puts it back |
| [design-decisions.md](design-decisions.md) | Why it is built this way, and what was tried and dropped |
| [golden-gate-matching.md](golden-gate-matching.md) | **The current goal:** matching macOS component by component. Status, rules and measurements |
| [issues.md](issues.md) | Every bug, problem and fix so far, with IDs. **Add to it whenever something goes wrong.** |
| [testing.md](testing.md) | How to check a change without touching your real desktop, and the round-trip install tests |
| [publishing.md](publishing.md) | Release checklist, credits, licences and the open risks |
| [contributing.md](contributing.md) | Rules for changes, commits and docs |
| [templates/issue-entry.md](templates/issue-entry.md) | The format for a new entry in `issues.md` |

Related, outside this folder:

- [../README.md](../README.md): what users see: previews, install, options.
- [../tools/preview/README.md](../tools/preview/README.md): the screenshot harness.
- [../sddm/README.md](../sddm/README.md): the login theme.
- [../gtk/README.md](../gtk/README.md): where the GTK sources come from.

## Keeping the docs true

- A fix is not done until its entry is in [issues.md](issues.md).
- A change to what the installer touches must update [install-and-uninstall.md](install-and-uninstall.md)
  and its restore table in the same commit.
- A new decision, or a reversal of one, goes in [design-decisions.md](design-decisions.md).
- Progress and measurements in the macOS matching work go in [golden-gate-matching.md](golden-gate-matching.md), as they happen.
- Docs describe the code as it is. If you find a doc that is wrong, fix the doc and say so in the commit.
