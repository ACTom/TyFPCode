# Workbench shell, phase 4 part B (the remaining views) — acceptance record

**Version:** `0.9.397.0`. **Branch:** `feature/0.9-remaining-views`.
**Plan:** [`2026-11-09-tyfpcode-workbench-shell-phase-4.md`](../plans/2026-11-09-tyfpcode-workbench-shell-phase-4.md),
part B, plus task B7b below.
**Design:** [`2026-11-06-tyfpcode-workbench-shell-design.md`](../specs/2026-11-06-tyfpcode-workbench-shell-design.md),
"Editor area", "Panel" and "Tool windows".
**Gate:** `tools/gate.ps1` passed at git `183d830`, 0.9.397.0, 3408 tests, 0 errors, 0 failures, on its
fourth run; the three before it are under "Found while doing it".
**Window check:** passed by the customer on 2026-11-11. **Accepted** 2026-11-11.

## What part B promised, and what it delivered

| Plan task | Outcome |
| --- | --- |
| B1. The tab-body contract | Each tab kind shows and hides its own body through `ITyTabBody`, so `ShowActiveTabBody` names no kind. Welcome moved from View to Help. File › Settings opens the settings file as a tab, writing it first on a fresh profile. |
| B2. Text tabs | API Explorer opens as a text tab and reopens the same tab. Help and FPDoc have no window (ruling 1); their views stay for the work that gives them content. A saved layout that names a removed window still loads. |
| B3. The merge tab | Source Control's Merge Changes opens a conflicted file in a merge tab with the existing merge view. Accept stages the result; it is refused while conflict markers remain. An edited merge tab asks before it closes, as a modified Code tab does, and so does closing the window. |
| B4. Flow tabs | New Item and Export to Lazarus are flow tabs. New Item lists the templates by kind in a `TTyTreeView`, says why an unavailable one cannot be chosen, asks for its inputs, previews the plan with its conflicts, and creates. Browse picks the target folder. Export previews and then writes. |
| B5. The deploy flow | Deploy copies the startup project's recorded build to a folder through the local folder provider (ruling 2). It does not launch the copy. It refuses the build output's own folder, resolves a relative folder against the project, shows a failure once, in the flow, and resumes waiting when the tab reopens while a hook still runs. |
| B6. Tasks as a list | A `TTyListView` of the declared tasks with state, last result and origin, an icon per state, a `TTySplitter`, and a `TTyTreeView` of the picked task's details. The workspace's `.tyfpcode\tasks.json` is bound on adoption without a dialog; no file or a broken one shows a `TTyEmpty` with the reason or how to add one (Review Focus 4). A row menu and a caption-row More menu (`TTyMenuButton`) hold what the 13 buttons did, and Stop stops only the picked task. |
| B7. Recovery | Unsaved work from an earlier session shows in a Recover section at the top of Welcome, one row per Document with its reason and line delta, and Recover and Discard links each acting on that row. Welcome opens at start when recovery is pending, and a notification says how many files; invoking it shows Welcome, and acknowledging it keeps the journal. The overlay and `RecoveryMemo` are gone. |
| B7b. Output channels | Added by a controller ruling: the design's Panel table promises a channel chooser and no task traced it. A `TTyComboBox` in the Output tab chooses Build, Run, Language, Documentation or TyFPCode. Each producer writes into its own channel; Problems keeps reading Build whatever is shown; a run clears only Run; a command the user starts shows its channel at its first line. |
| B8. Acceptance | This record. |

Six TyControls controls are new to the product or back in it: `TTyComboBox` (the Output channel chooser;
part A had removed it), `TTyEmpty`, `TTyGearActivityIndicator`, `TTyListGroupPanel`, `TTyMenuButton` and
`TTySteps`. `TTyListBox`, which part A's record promised a place in part B, still has none: every part B
list needed icons, columns or groups, which `TTyListView`, `TTyTreeView` and `TTyListGroupPanel` give. One
request was filed: R17 in [`tycontrols-requests.md`](../tycontrols-requests.md).

## Measurements

- Window creation, median of seven runs of `SideBarsExistWithVscodePlacement`, alternating the two
  binaries: `main` (`1b60e43`) 0.822 s, this branch (`eee1bb1`) 0.649 s, −21 %. The process's wall time
  was 1540 ms against 1333 ms, −13 %. Part B removed five tool windows (Help, FPDoc, API Explorer, Merge
  and Template) and the recovery overlay, which the window no longer builds at start.
- The suite went from 3308 tests to 3408: 18 removed (below) and 118 added.

## Tests removed

Deleted with their views (ruling 8), 18 in all:

- `TMainFormToolWindowTests`: `HelpViewLivesInsideHelpWin`, `HelpSelectionFollowsActivePage`,
  `FpdocViewLivesInsideFpdocWin`, `FpdocSelectionFollowsActivePage` (B2); `MergeSelectionFollowsActivePage`
  (B3); `TemplateHeaderLivesInsideTemplateWin`, `TemplateSelectionFollowsActivePage` (B4).
- `TMainFormCommandCenterTests`: `OpenedHelpFiltersToOneRow`, `InvokingHelpRevealsTheHelpPageAndDismisses`,
  `SourceIdQueryMatchesHelpRow`, `FpdocFiltersToOneLayoutRow` (B2).
- `TTemplateViewTests`: `EmptyCatalogRendersItsEmptyLine`, `CatalogListsEveryManifestWithSourceAndState`,
  `CatalogNamesConflictsAndThePinnedId`, `IdleSnippetRendersItsIdleLine`, `ActiveSnippetNamesItsPlaceholder`
  (B4).
- `TMainFormViewsTests`: `ExportPreviewButtonIsWired`, `ExportCommitButtonIsWired` (B4).

Merged or rewritten under a new name for the view that replaced the old one:

- B2: `ExplorerViewLivesInsideExplorerWin` and `ExplorerSelectionFollowsActivePage` became tests of the API
  Explorer tab in `TMainFormTabKindsTests`.
- B3: `MergeViewLivesInsideMergeWin` → `MergeViewLivesInsideTheMergeTab`; `MergeCaptionFiltersToOneLayoutRow`
  → `MergeHasNoLayoutRow`.
- B4: `PlanPreviewNamesTreeConflictsAndPostActions` → `ThePlanListsFilesThenActions`. Four export tests
  became two in `TMainFormFlowTabsTests`: `ExportPreviewsThenWrites` and `ExportWithoutAProjectWritesNothing`.
- B6: `TTasksViewTests` kept its 178 tests; 21 render tests were rewritten for the list and the details tree,
  seven under new names (`RenderOfNoTasksAddsNoRow`, `RenderNamesUserOriginForUserTask`,
  `RenderNamesWorkspaceOriginForSharedTask`, `RenderLeavesTheColumnsAloneWhateverTheTrust`,
  `EachTaskIsARowWithItsState`, `StateChoosesTheIcon`, `TaskNameForRowNamesTheTaskOfEachRow`,
  `RenderKeepsTheDeclaredRowOrder`). The eleven `Tasks…ButtonIsWired` tests became `…ItemIsWired` or
  `…MenuIsWired`; `TasksMemoLivesInsideTasksWin` → `TasksListLivesInsideTasksWin`;
  `TasksHeaderLivesInsideTasksWin` → `TasksActionsLiveOnTheCaptionRow`.
- B7: `TRecoveryViewTests` became `TRecoverySectionTests` with its seven tests; the recovery tests of
  `TMainFormSessionTests` kept their count, moving from the overlay to the Welcome links.

## Found while doing it

- **F140, open.** Whole-suite runs still leave empty `fpctestN.tmp` files in `tests/fixtures/lpi`, one a
  run; this branch's runs left 33. They stay unignored as the finding's evidence, and every commit staged
  files by name.
- **The gate's first run failed two tests.** On the loaded machine `AFailedPreHookIsShownInTheFlow` could
  not remove its project folder within two seconds, because the language worker was still probing in it
  (F140). The two suites of `test_mainform_tabkinds.pas` restored the tests' settings file only after that
  check, so the test's project stayed in the recent list and `DeployHasNoPanelWindow` failed on every run
  after it. Both suites now restore first and check last, as the older suites do (`183d830`); with the
  check forced to fail, the settings file came through a whole run unchanged. The tests keep their
  settings under `tyfpcode.tests`, so the IDE's own were never touched.
- Two known timing flakes struck the next gate runs, each in teardown, and each passed alone three times:
  `EmptyPathEntrySearchesCurrentDirectory`, as in phase 3's record, and
  `ProjectUnitFiltersThroughTheProject` (F140), as in part A's.
- During the third gate run a `ppcx64 -iTO` probe stayed blocked for more than fifteen minutes after its
  parent had gone, evidence for F140.
- **F141, new and open.** Both editor-tabs suites, from phase 2, create a folder in `%TEMP%` for every test
  and never remove it: `TMainFormEditorTabsTests` and `TEditorTabsTests` have left 5773 folders holding
  8074 files there.
- **A locked or disconnected desktop fails one test.** `ADoubleClickedRowInsertsAndRefocusesTheEditor`
  sends raw mouse messages and failed while the Windows session was locked, with and without part B's
  changes; the gate ran on a connected desktop.
- The window never reported a task crash ledger, and binding the workspace's tasks file does not either:
  a crashed session's still-running task processes go unreported until a notification carries them.

## Review

Each task had its own review, with fix rounds. A fresh reviewer then read the whole branch and answered
"with fixes": no critical findings and two important ones. Five more were re-graded to important for what
a user would get. The seven were fixed in nine commits, each with a test seen failing first and a mutation
that turns it red, except the change to resource strings, which has no behaviour to turn red. A scoped
re-review found all seven addressed.

- With a Code view split, the split editors were shown and hidden again on every poll tick while API
  Explorer, a flow or a merge tab was active, so the tab's body was laid out twice a tick in an idle
  window. They now stay hidden while the active tab shows no code.
- Stop on a task whose plan was still running its dependencies did nothing, and the task started when they
  finished. Stop now stops that plan, and the task never starts.
- Fixing that showed an older fault: parallel plan nodes that exited on the same tick wedged the plan,
  because a tick settled only one of them. Every node that exits on a tick is now settled on it.
- Every task run's first line took the Output view, on-save runs and later nodes of a plan included. Only a
  command the user starts shows its channel now, and a hook's lines never take the view.
- Copy Path on API Explorer or a flow tab emptied the clipboard. A merge tab copies its file's path, and a
  tab with no file leaves the clipboard alone; the item stays enabled, as no tab-menu item is disabled per
  kind.
- The Recover section's Discard link deleted the only copy of unsaved work without asking. It now asks
  first and names the file.
- The Command Center's settings rows still failed on a fresh profile. Every way into the settings file now
  writes it first when it is missing.
- New user-visible texts were constants, not resource strings.

The minor findings are deferred and listed in the final report to the customer.

## Decisions taken while building

- The template list groups by kind, Projects then Items, because the manifests carry no category.
- Export keeps staging in its sibling `export-staging` folder, as before.
- A deploy failure shows once, in the flow's alert, not also in a dialog.
- A merge result starts as the conflicted file, markers included; Ours when the file cannot be read.
- The Tasks caption-row Stop stops only the picked task; the row menu selects the row under the mouse when
  it pops up, because `TTyListView` has no `RightClickSelect` (R17).
- The recovery notification is re-rendered at once if the bell's list is open.

## Window check

Passed by the customer on 2026-11-11, in both themes:

- [x] Help › Welcome, and API Explorer as a tab.
- [x] A conflict merged in its tab, then committed from Source Control.
- [x] New Item creating a unit (try Browse), and Export to Lazarus.
- [x] Deploy to a scratch folder, and its refusal of the build output's own folder.
- [x] Tasks from a sample `tasks.json`: the list, a right-click on a row that is not selected, the details,
  Run and Stop, the More menu; then the empty state with no file and with a broken one.
- [x] Recovery after killing the IDE with an edited file: Welcome on top, the notification, Recover and
  Discard.
- [x] The Output channel chooser: a build, then a run, then back to Build; Problems unchanged by the run.
- [x] With a Code view split, open API Explorer, New Item and a merge tab: no flicker, no CPU while idle.
- [x] Type into a merge result while the upper view is scrolled down: the upper view stays where it is.
- [x] Stop on a task whose plan is still running its dependencies; a `tasks.json` that declares no tasks.
