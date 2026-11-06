# Workbench shell, phase 1 — acceptance record

**Version:** `0.9.392.0`. **Branch:** `feature/0.9-workbench-shell`.
**Plan:** [`2026-11-06-tyfpcode-workbench-shell-phase-1.md`](../plans/2026-11-06-tyfpcode-workbench-shell-phase-1.md).
**Design:** [`2026-11-06-tyfpcode-workbench-shell-design.md`](../specs/2026-11-06-tyfpcode-workbench-shell-design.md), with SCR-11.
**Gate:** `tools/gate.ps1` passed at git `8fbdedd`, 0.9.392.0, 2956 tests, 0 errors, 0 failures.
**Window check:** passed by the customer on 2026-11-06. **Accepted** 2026-11-06.

## What the phase promised, and what it delivered

| Plan task | Outcome |
| --- | --- |
| 1. Themes inside the executable | Dark and light `.tycss` ship as project resources in both `.lpi` files; dark is the default and the choice is stored under `appearance.theme`. A mutation that removed the light resource turned its test red. |
| 2. Editors follow the theme | View › Theme switches live; the three editors recolour together, gutter bands included. |
| 3. Title bar | The title bar draws the program icon; the Command Center button sits in the middle; three layout toggles. Ctrl+B toggles the side bar, Ctrl+Shift+J the panel, Ctrl+Alt+B the right side bar, Ctrl+Shift+P opens the Command Center. |
| 4. Every title said once | Fourteen caption-only header panels and the Outline frame's header are gone; eleven views lost their `<name> - ` heading prefix. A mutation that put the Tasks caption back turned `NoViewRepeatsItsContainersTitle` red. |
| 5. Tool windows left and in the panel | Search is on the left, the rename preview is the panel's last tab as Refactor Preview, the right side bar is empty and hidden. The layout moved to `layout.shell.v1`, so a pre-shell layout is ignored once. |
| 6. TyControls instead of native controls | 11 `TEdit`, 9 `TComboBox`, 6 `TListBox` and the `TImage` icon are gone; the gate refuses a native control in `ide/` or `src/ui/`, code and form files alike. |
| 7. Status bar items | Branch, problems, activity, build context, launch, toolchain on the left; caret, encoding, line ending, language, version on the right. Left items shrink and ellipsise to the room the right items leave. |
| 8. Acceptance | This record. |

## Measurements

Window creation, median of seven runs of `SideBarsExistWithVscodePlacement`, whose set-up builds the
main form: `main` 0.830 s, this branch 0.850 s, +2.4 %, within run-to-run noise.

## Found while doing it

- Reordering a tool window with `WindowIndex` while the form was being built fired `OnWindowMoved`,
  which stored the default layout over the user's before it was loaded. Refactor Preview is now created
  last instead.
- The gate read Pascal sources in the system code page (GBK on this machine). A non-ASCII string
  literal then swallowed its closing quote, string stripping went out of step, and a boundary reported
  a name that was inside a string. Sources are now read as UTF-8, with a script test.
- Test runs that aborted before their tear-down left values in the developer's real
  `user-settings.cfg`. The shell suite now restores it even when a test fails.

## Review

A fresh reviewer read the whole branch and answered "with fixes". Five findings were fixed, each with a
test seen failing first: the theme choice was not saved; status items overflowed a window with a
document open; the Command Center had no keyboard path; the dark gutter kept light bands; a test helper
read a string the window no longer showed. The minor findings are deferred and listed in the final
report.

## Window check

Passed by the customer on 2026-11-06:

- [x] Dark by default; View › Theme switches to Light and back without a restart.
- [x] No title appears twice anywhere.
- [x] The right side bar is hidden until a tool window is dragged there; the drag survives a restart.
- [x] Title bar, icon strip and status bar at 100 % and at 150 % scaling.
- [x] Ctrl+B, Ctrl+Shift+J and Ctrl+Shift+P from the editor.
