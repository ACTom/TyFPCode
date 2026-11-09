# Workbench shell, phase 3 — acceptance record

**Version:** `0.9.395.0`. **Branch:** `feature/0.9-structured-views`.
**Plan:** [`2026-11-08-tyfpcode-workbench-shell-phase-3.md`](../plans/2026-11-08-tyfpcode-workbench-shell-phase-3.md).
**Design:** [`2026-11-06-tyfpcode-workbench-shell-design.md`](../specs/2026-11-06-tyfpcode-workbench-shell-design.md),
"Activity bar and side bars", "Project groups" and "Panel".
**Gate:** `tools/gate.ps1` passed at git `ed6aa4f`, 0.9.395.0, 3162 tests, 0 errors, 0 failures.
**Window check:** passed by the customer on 2026-11-09. **Accepted** 2026-11-09.

## What the phase promised, and what it delivered

| Plan task | Outcome |
| --- | --- |
| 1. The tree surface, and Outline as a tree | `ITyTreeSurface` in `src/core` replaces the views' memo surfaces: a view adds nodes with a parent, a text, an icon and an expanded flag. `TTyTreeViewSurface` draws it in a `TTyTreeView`, and tests use a recording double. Outline nests items by depth, with an icon per kind, and is redrawn only when its items change. |
| 2. Explorer | A new left window, Explorer, shows the Workspace folder in a `TTyShellTreeView` that reads a folder only when it is expanded. `.git`, `.svn` and `.hg` never appear. Opening a file gives a pinned tab. There is a Refresh action and Ctrl+Shift+E, and with no folder open a hint shows instead of the machine's drives. |
| 3. Search | Results are grouped by file in a tree, each hit with its line. Enter searches; Match Case and Match Whole Word are toggles. A hit opens as a navigation (a preview). A hit past the end of a Document edited since the search lands on its last line. Ctrl+Shift+F takes a one-line selection as the query. |
| 4. Source Control | Moved to the left bar, after Search, as a tree: Staged Changes, Changes and Merge Changes, each file with its status letter and an icon. Stage and Unstage are in the context menu, with a message box and Commit. Ctrl+Shift+G. A saved layout that pointed at the old panel page falls back to Output. |
| 5. Problems | A tree grouped by file, with severity icons, a filter box and a funnel that opens a popover. The popover holds Errors, Warnings, Hints and notes, Project files only, Current build context only, FPC only and Build only. Rows match the memo's, so row activation and the 140 projection tests are unchanged. A collapsed group keeps its entries as collapsed children, so its chevron can open it. |
| 6. Active and startup projects | Opening a group loads every target; a missing or unparsable one keeps its reason, and the rest load. The active project is what Build acts on, and the startup project is what F5 runs, from its own recorded build. Compile and Build act on any loaded project, and Build All runs the group in order and stops at a failure. |
| 7. The Projects window | The tree runs group → projects and packages → Build Modes, Files and Required Packages. A broken target shows a warning and its reason, and a lone `.lpi` is a group of one. The active project's caption ends with " (active)" and the startup project has the `play` icon, pending TyControls request R9 for bold. The context menu offers Activate, Set as Startup, Compile, Build and Open. Build All and Collapse All are on the caption row. |
| 8. The memo boundary | The gate refuses a `TTyMemo` in `ide/` or `src/ui/` outside an exception list, which may only shrink. The list holds Output, Tasks, Merge, Merge Result, Template, Help, API Explorer, FPDoc, Rename, Design, Reconcile, Recovery, the legacy terminal memo, and Source Control's message box, which is an input. |
| 9. Acceptance | This record. |

## Measurements

- Window creation, median of seven runs of `SideBarsExistWithVscodePlacement`, alternating the two
  binaries: `main` 1.086 s, this branch 1.123 s, +3 %. A first pair taken one after the other read
  0.725 s and 0.843 s; the machine was noisy, so the alternating pair is the one that counts.

## Found while doing it

- **F139, open.** Source Control under git's default `core.autocrlf=true` on Windows: see
  `docs/status/current.md`. Inherited; for the window check, set `git config core.autocrlf false` in the
  scratch repository.
- The gate's rule that localized units carry no literal string refused the icon and CodeTools names in
  the Outline view. They moved to `tyfpcode.ui.outlineicons`.
- **F140, open.** The language worker runs FPC's probes in the project's own folder. Stopped mid-probe,
  it leaves an `fpctestN.tmp` there, and on a loaded machine it keeps the folder busy for a while. The
  Outline window tests littered `tests/fixtures/lpi` this way and once failed teardown during a gate run;
  they now open a copy in a folder no teardown removes.
- The known toolchain flake `EmptyPathEntrySearchesCurrentDirectory` struck twice in full runs and passed
  alone each time, as in the 0.9.353, 0.9.381 and 0.9.383 records.

## Review

A fresh reviewer read the whole branch and answered "with fixes". One critical and seven important
findings were fixed, each with a test seen failing first:

- **A group project that needs LCL could not build.** Once a group or package was open, every required
  package had to be one of the workspace's, so Compile, Build All and F5 failed on any real group. Only a
  package a group lists as a `.lpk` target that did not load is now refused, and listed as unresolved;
  lazbuild resolves the rest.
- Opening a group member's `.lpi` freed the active member, and opening a group or package again loaded it
  twice. A member now activates, groups and packages load once, and a missing target that has come back
  loads on the next open. A lone project opened beside a group is shown.
- Open on a package node re-added the package instead of showing its file.
- Build All's later steps had no operation, so a failure after the first step was silent.
- A build of another project was stamped with the active project's context.
- Pascal analysis followed the active project; the design says it follows the project that owns the
  Document.
- A new untracked file did not redraw Source Control.
- The decisions below lived only in the ignored ledger.

The minor findings are deferred and listed in the final report to the customer.

## Decisions taken while building

- Search has no Replace; Clean, Build From Here and Project Options are left out until something real
  stands behind them. The status bar's Command Center lists are phase 4, so the workspace selectors stay
  at the foot of the Projects window.
- Severity is three check boxes, all on by default, so "all" stays reachable. "FPC only" and "Build only"
  keep the nesting the combos had: they imply the full build context.
- Projects are named by file; the active project ends with " (active)" and the startup project has the
  `play` icon until R9.
- The tree keeps what the memo showed beyond the group: packages opened on their own, unresolved packages,
  Package Health only when it has findings, and Designer Generations.
- Opening a lone `.lpi` makes it both active and startup. Opening a group makes its first project both.
  Build All compiles each project in group order and counts the running build as remaining.
- Each tree is redrawn only when what it shows changes: Outline by an outline revision, Problems by its
  row signature, Source Control by its key, which now includes the file list. A chevron or a header's
  activation in Problems defers the redraw to the poll tick.
- `TAppController` gained `NavigateToLocation`, `StagePath`, `UnstagePath`, `BuildProject`, `BuildAll`
  and `SetActiveProject`; staging runs git synchronously, as committing already did.

## Window check

Passed by the customer on 2026-11-09, in both themes:

- [x] Explorer on this repository: folders open on demand, no `.git`, a file opens as a pinned tab,
  Ctrl+Shift+E.
- [x] Outline of `ide/tyfpcode.mainform.pas` with `ide/tyfpcode.lpi` open: nested, with icons; a
  double-click jumps.
- [x] `tyfpcode.lpg` in Projects: Activate another project, Set as Startup, Compile, Build All, and F5 runs
  the startup project.
- [x] Search with Match Case and Match Whole Word; Ctrl+Shift+F with a word selected.
- [x] Staging, unstaging and committing in a scratch repository (`git config core.autocrlf false` first,
  F139); Ctrl+Shift+G.
- [x] Problems after a failing build: the filter box, the popover and a collapsed group.
- [x] Ctrl+Shift+E, F and G pressed with the editor focused.
