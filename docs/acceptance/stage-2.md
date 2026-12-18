# TyFPCode Stage 2 acceptance record — self-hosting

**Plan:** [`2026-11-06-tyfpcode-stage-2-self-hosting.md`](../plans/2026-11-06-tyfpcode-stage-2-self-hosting.md).
**Design:** [`2026-10-27-tyfpcode-takeover-restructure-design.md`](../specs/2026-10-27-tyfpcode-takeover-restructure-design.md),
Stage 2 and S9.

Stage 2 is judged by the implementer, using TyFPCode on TyFPCode. Each task lands on its own branch and
merges when green; this one record collects them. Findings are numbered in
[`docs/status/current.md`](../status/current.md), which carries their full text.

## Task 1 — restore the Project on restart (F124)

**Version:** `0.9.404.0`. **Branch:** `feature/0.9-restore-project`, cut from `main` at `ab37189`.

The session file named the open Documents and the active one, never a Project, so after a restart the
Documents came back and Pascal navigation asked for a project. Now the session also names the open
Project Groups and the active Project, and a window that adopts the workspace opens them before it
restores the Documents.

- `TTySession` saves `group.N` and `project` beside `open.N`; a session written before them loads and
  names none.
- `TAppController.RestoreProject` makes a project active without opening its main unit, so a main unit
  the user had closed stays closed; `OpenProject` still opens it.
- The window saves the session as soon as a project or group opens, not only on close.
- Nothing is restored over a project or group the user has just opened.
- A group or project that has gone is named in a notification, and the Documents still open.

Tests: two in `TSessionTests`, one in `TControllerTests`, six in `TMainFormSessionTests`; the
suite's floor moves from 3455 to 3464.
Mutations: each was made on its own, rebuilt, and run against the tests listed; every one failed for
the reason given, and the tree was restored from git after each.

| Mutation | Caught by |
| --- | --- |
| `Save` writes an empty `project` | `TheProjectAndItsGroupsSurviveARestart`, `ARestartReopensTheProjectBeforeItsDocuments`, `OpeningAProjectNamesItInTheSessionAtOnce` |
| `Load` skips the groups | `TheProjectAndItsGroupsSurviveARestart`, `ARestartReopensTheGroupAndItsActiveProject` |
| `RestoreProject` opens the main unit | `RestoringAProjectMakesItActiveAndOpensNoDocument`, `ARestoredProjectLeavesItsClosedMainUnitClosed` |
| The window never restores the project | `ARestartReopensTheProjectBeforeItsDocuments`, `ARestartReopensTheGroupAndItsActiveProject` |
| No save when a project opens | `OpeningAProjectNamesItInTheSessionAtOnce` |
| No notification for a project that has gone | `AProjectThatHasGoneIsNamedAndItsDocumentsStillOpen` |
| No Projects view refresh after the restore | `ARestartReopensTheProjectBeforeItsDocuments` |
| No guard for a project opened on purpose | `AProjectOpenedOnPurposeWinsOverTheSessionsProject` |

`ASessionSavedBeforeProjectsWereNamedNamesNone` passed before the change too: it keeps older session
files loading, and no mutation of this change breaks it. `AProjectOpenedOnPurposeWinsOverTheSessionsProject`
was added after the guard it pins, when the guard turned out to have no test; the last mutation shows it
fails without the guard.

Found while doing it: the workspace is the folder of the first file opened, so a restart restores the
session only when the first thing opened is in that same folder; the Start Center lists recent files, not
recent workspaces (F146).

**Gate:** `tools/gate.ps1` passed at git `467dff1`, 0.9.404.0, 3464 tests, 0 errors, 0 failures, on its
first run, on 2026-12-18. The untracked `fpctest*.tmp` files in `tests/fixtures/lpi` now number 73 (F140).
**Window check:** passed by the customer on 2026-12-18. **Accepted** 2026-12-18. Looked at:
1. Open `ide/tyfpcode.lpi`, open a unit beside it, close the window. Start again and open that unit from
   Welcome's recent list: the Projects view shows the project, the Outline fills, and the Documents are
   the ones left open.
2. Close the main unit's tab before closing the window: after the restart it stays closed.
3. Open `tyfpcode.lpg`, make another project in it active, close the window. Start again and open a file
   from the repository root: the group is back with that project active.
4. Rename the `.lpi` while the window is closed, start again and open the unit: a notification names the
   missing project and the Documents still open.
