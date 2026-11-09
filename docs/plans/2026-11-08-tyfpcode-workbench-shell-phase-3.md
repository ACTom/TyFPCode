# Workbench shell, phase 3 — structured views — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or
> superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for
> tracking.

**Goal:** Explorer, Outline, Projects, Search, Source Control and Problems show their content in trees the
user can click, instead of lines of text in a memo; the Projects window holds a whole project group with an
active project and a startup project that differ.

**Architecture:** One tree surface interface in `src/core` replaces the views' memo surfaces: a view adds
nodes with a parent, a text, an icon name and an expanded flag, and maps the node ids it gets back to its own
rows. One implementation draws it in a `TTyTreeView`; tests use a recording double. Each rebuilt view becomes
a designer-authored frame. The controller learns to load every target of a group and to keep the active
project (what Build acts on) apart from the startup project (what Run launches).

**Tech Stack:** FPC 3.2.2, Lazarus 4.4, LCL, TyControls (`TTyTreeView`, `TTyShellTreeView`, `TTyPopover`,
`TTyPopupMenu`), FPCUnit.

**Spec:** [`2026-11-06-tyfpcode-workbench-shell-design.md`](../specs/2026-11-06-tyfpcode-workbench-shell-design.md):
"Activity bar and side bars", "Project groups", "Panel" (Problems), "Constraints", phase 3 under "Order".
Phase 2's record: [`workbench-shell-phase-2.md`](../acceptance/workbench-shell-phase-2.md).

## Global Constraints

- Everything in `CLAUDE.md`: `src/core` names only `src/core`; `src/app` has no LCL; new views are
  designer-authored frames with a real `.lfm` (touch the `.pas` after an `.lfm`-only edit); new user-visible
  strings are `resourcestring`; enums are appended; nothing waits for a worker or a process.
- "A window whose feature does not work yet is not shown" (design): a menu item or action appears only when
  something real stands behind it.
- Until TyControls request R3 lands, Explorer and Outline stay two tool windows (design).
- `TTyTreeView` has no per-node bold. Until request R9 (filed in Task 7) lands, the active project's caption
  ends with ` (active)`; the startup project carries the `play` icon as its run marker.
- Tests stop reading memo text for the rebuilt views; they assert through the tree surface or the tree's
  items. The memo count the window tests assert lives in one constant, `ExpectedMemoCount`, which each task
  that removes a memo lowers.
- The gate gains the memo boundary (Task 8); its exception list only shrinks.
- Window creation may not grow noticeably; Task 9 measures it against `main`.
- Nothing in `deps/` changes. Commits single-line, no trailers, `git diff --check` first; the gate and the
  customer's window check before merge to `main` with `--no-ff`. Branch `feature/0.9-structured-views`.

## Review Focus

1. **A group whose target is missing or does not parse**: the rest of the group loads, the bad target shows
   in the Projects tree with a warning icon and its reason as a child, and nothing raises. Pinned in Tasks 6
   and 7.
2. **Active and startup differ**: F5 runs the startup project's own last build, never the active project's;
   with no build of the startup project it says so. Pinned in Task 6.
3. **A Problems group collapsed in the model** stays collapsed when the tree is rebuilt, the row-based
   activation the existing tests use still lands on the same entry, and a text filter keeps a file's header
   while any of its entries matches. Pinned in Task 5.
4. **Explorer on a large folder with `.git`**: nothing is read until a folder is expanded, `.git`, `.svn` and
   `.hg` never appear, and opening a file from Explorer gives a pinned tab, not a preview. Pinned in Task 2.
5. **A search hit in a Document edited since the search**: activating it lands on the nearest existing line
   and never raises. Pinned in Task 3.

---

### Task 1: The tree surface, and Outline as a tree

**Files:**
- Create: `src/core/tyfpcode.core.treesurface.pas` (add to `tyfpcode_core.lpk`), `src/ui/tyfpcode.ui.treesurface.pas`
  (add to `tyfpcode_ui.lpk`), `tests/support/test_tree_support.pas`
- Modify: `src/ui/tyfpcode.ui.outlineview.pas`, `src/ui/tyfpcode.ui.outlineframe.pas` and `.lfm`,
  `ide/tyfpcode.mainform.pas`, `tests/integration/test_mainform_support.pas` and every test asserting the memo
  count
- Test: `tests/unit/test_outline_view.pas` (rewritten), `tests/integration/test_mainform_structured.pas` (new;
  register in `.lpr` and `.lpi`)

**Interfaces:**
- Produces in `tyfpcode.core.treesurface`:
  ```pascal
  type
    TTyTreeNodeId = Integer;   { dense from 0 in the order nodes are added; -1 is "none" and "root" }
    ITyTreeSurface = interface
      ['{6C1B0F6E-4C7A-4E0F-9C1D-2A6E9B3F7D21}']
      procedure BeginUpdate;
      procedure Clear;
      function AddNode(AParent: TTyTreeNodeId; const AText, AIcon: string;
        AExpanded: Boolean): TTyTreeNodeId;
      procedure EndUpdate;
      function SelectedNode: TTyTreeNodeId;
    end;
  ```
- Produces in `tyfpcode.ui.treesurface`: `TTyTreeViewSurface = class(TInterfacedObject, ITyTreeSurface)` with
  `constructor Create(ATree: TTyTreeView)`, `OnNodeExpandChanged: procedure(ANode: TTyTreeNodeId; AExpanded:
  Boolean) of object`, and `NodeForTest(ANode): TTyTreeNodeItem`. It runs the tree in item mode, stores
  `ANode + 1` in each item's `Data`, and adds an icon name to the tree's `TTyLucideImageList` the first time
  it sees it.
- Produces in `test_tree_support`: `TRecordingTreeSurface` with `Count`, `ParentOf(ANode)`, `TextOf(ANode)`,
  `IconOf(ANode)`, `ExpandedOf(ANode)`, `ChildrenOf(ANode): TTyIntegerArray`, `Select(ANode)`, and
  `UpdateDepth` (0 outside `BeginUpdate`/`EndUpdate`).
- Produces: `TTyOutlineView.Create(const ASurface: ITyTreeSurface)`; `Render(const AItems: TTyLangItems)`
  nests an item under the nearest earlier item of smaller `Depth`; `TryItemForNode(ANode; out AItem:
  TTyLangItem): Boolean`; `RenderUnavailable(const AReason: string)` adds one node with the reason.
- Produces in `test_mainform_support`: `ExpectedMemoCount = 17`, lowered to 16 here.

Icons by the item's `Detail` (CodeTools' node description): classes and records, routines, properties,
variables and constants, types, anything else; the names are the builder's (design, "Left to the builder").

- [ ] **Step 1: Replace the literal 17 in every memo-count assertion by `ExpectedMemoCount`; run the window
  suites; still green. Commit** `test: name the memo count the window tests expect`.
- [ ] **Step 2: Write the failing tests**
  - Unit, against `TRecordingTreeSurface`: `ItemsNestByDepth` (a depth-0 class, a depth-1 property and a
    depth-0 procedure give two roots, the property under the class), `RenderBracketsOneUpdate`,
    `ANodeLeadsToItsItem` (`TryItemForNode` gives the property's line), `AnUnavailableOutlineSaysWhy`,
    `IconsFollowTheKind` (a class and a procedure get different icons).
  - Form (`TMainFormStructuredTests`): `OutlineIsATree` (`OutlineTree` is a `TTyTreeView` in `OutlineWin`, and
    no `OutlineMemo` exists), `DoubleClickingAnOutlineNodeMovesTheCaret` (selects the node whose item is on
    line 4, fires `OnNodeDblClick`, the caret is on line 4).
- [ ] **Step 3: Run; they fail** (the units are missing, then the assertions).
- [ ] **Step 4: Implement**; the frame's `OutlineMemo` becomes `OutlineTree` in the designer; lower
  `ExpectedMemoCount` to 16.
- [ ] **Step 5: Run the whole suite; green. Commit** `feat: show the outline as a tree`.

---

### Task 2: Explorer, the Workspace folder as a file tree

**Files:**
- Create: `src/ui/tyfpcode.ui.explorerframe.pas` and `.lfm` (add to `tyfpcode_ui.lpk`)
- Modify: `ide/tyfpcode.mainform.pas`, `src/core/tyfpcode.core.settings.pas` (the layout key)
- Test: `tests/integration/test_mainform_structured.pas`

**Interfaces:**
- Produces: `TTyOpenPathEvent = procedure(Sender: TObject; const APath: string) of object` and
  `TTyExplorerFrame` with a published `FilesTree: TTyShellTreeView` (ObjectTypes folders and files,
  `ShowHidden` off), `procedure ShowFolder(const AFolder: string)` (empty clears it), `OnOpenFile:
  TTyOpenPathEvent`, and `procedure OpenSelectedForTest`.
- Produces: a left tool window `FilesWin`, caption `Explorer`, icon `files`, first on the strip; `OutlineWin`
  follows it. `ExplorerWin` stays the API Explorer's name, because saved layouts use it.
- Produces: `UserSettingsLayoutToolWindowKey = 'layout.shell.v2'`, so the new default (Task 2 adds a window,
  Task 4 moves one) applies once.

`OnAddItem` refuses `.git`, `.svn` and `.hg`. Double-click or Enter on a file opens it as the user's own open
(a pinned tab); on a folder it toggles. The folder follows `TAppController`'s Workspace root on the poll tick.
Ctrl+Shift+E shows Explorer and focuses the tree. A refresh action on the caption row re-reads the folder.

- [ ] **Step 1: Write the failing tests**: `ExplorerShowsTheWorkspaceFolder` (open a file in a temporary
  folder holding `a.pas`, `sub\b.pas` and `.git\config`; `FilesWin` exists, caption `Explorer`; its root is
  the folder), `VersionControlFoldersAreHidden` (the `OnAddItem` handler refuses `.git` and accepts `sub`),
  `OpeningFromExplorerPinsTheTab` (select `a.pas`, `OpenSelectedForTest`, the tab exists and is not a
  preview), `CtrlShiftEShowsExplorer`.
- [ ] **Step 2: Run; they fail.**
- [ ] **Step 3: Implement**; the frame in the designer; the layout key moves to `v2`.
- [ ] **Step 4: Run the whole suite; green. Commit** `feat: browse the workspace folder in explorer`.

---

### Task 3: Search with results as a tree

**Files:**
- Create: `src/ui/tyfpcode.ui.searchframe.pas` and `.lfm`
- Modify: `src/core/tyfpcode.core.workspacesearch.pas`, `src/ui/tyfpcode.ui.searchview.pas`,
  `ide/tyfpcode.mainform.pas`
- Test: `tests/unit/test_search_view.pas` (rewritten), the workspace search unit tests,
  `tests/integration/test_mainform_structured.pas`

**Interfaces:**
- Consumes: Task 1's `ITyTreeSurface`, `TTyTreeViewSurface`, `TRecordingTreeSurface`.
- Produces: the search result record gains `Preview: UnicodeString`, appended: the hit's line with leading
  blanks removed, at most 200 characters.
- Produces: `TTySearchView.Create(const ASurface: ITyTreeSurface)`; `Render(const AReport:
  TTyWorkspaceSearchReport; const ANeedle: UnicodeString)` gives one node per file (`name  folder`, expanded)
  with one child per hit (`line: preview`); `TryHitForNode(ANode; out APath: string; out ALine, AColumn:
  Integer): Boolean` (false on a file node); `RenderNothingFound(const ANeedle)`.
- Produces: `TTySearchFrame` with `QueryEdit: TTyEdit` (Enter searches), `CaseButton` and `WordButton`
  (`TTySpeedButton` toggles passing `tfoCaseSensitive` and `tfoWholeWord`), `ResultsTree: TTyTreeView`.

Ctrl+Shift+F shows Search and focuses the query, with the editor's selection as its text when it is one line.
Activating a hit opens the file as a navigation (a preview) at the hit. Replace is not shown: there is no
workspace-wide replace yet (design's own rule).

- [ ] **Step 1: Write the failing tests**
  - Unit: `HitsGroupUnderTheirFile`, `AHitNodeLeadsToItsLocation`, `AFileNodeLeadsNowhere`,
    `NothingFoundSaysTheNeedle`, and in the search tests `AHitCarriesItsLinePreview`.
  - Form: `SearchIsATreeWithOptions` (`QueryEdit`, `CaseButton`, `WordButton`, `ResultsTree`, no `SearchMemo`),
    `EnterInTheQuerySearches`, `TheCaseButtonNarrowsTheSearch` (`Foo` and `foo` in a project unit: two hits,
    then one), `ActivatingAHitNavigates`, `AHitPastTheEndOfAnEditedDocumentStillLands` (Review Focus 5: delete
    the lines after the search; activating the last hit puts the caret on the last line),
    `CtrlShiftFFocusesTheQuery`.
- [ ] **Step 2: Run; they fail.**
- [ ] **Step 3: Implement**; lower `ExpectedMemoCount`.
- [ ] **Step 4: Run the whole suite; green. Commit** `feat: show search results as a tree`.

---

### Task 4: Source Control in the side bar

**Files:**
- Create: `src/ui/tyfpcode.ui.sourcecontrolframe.pas` and `.lfm`
- Modify: `src/ui/tyfpcode.ui.sourcecontrolview.pas`, `src/ui/tyfpcode.ui.layout.pas`, `ide/tyfpcode.mainform.pas`
- Test: `tests/unit/test_sourcecontrol_view.pas` (the source control tests rewritten; the merge view's stay),
  `tests/integration/test_mainform_structured.pas`, the window tests that look for the panel page

**Interfaces:**
- Consumes: Task 1's surface; `TTyRepositorySnapshot`; `TAppController.CommitStaged(ASnapshot, AMessage,
  out AError)`; `TTyGitProvider.Stage` and `Unstage`.
- Produces: `TTySourceControlView.Create(const ASurface: ITyTreeSurface)`; `Render(const ASnapshot:
  TTyRepositorySnapshot)` gives up to three expanded groups in this order, each only when it has entries:
  `Staged Changes`, `Changes` (unstaged and untracked), `Merge Changes` (conflicts); a file node reads
  `name  folder  X` with X the status letter (M, A, D, R, U, C), with an icon per status;
  `TryPathForNode(ANode; out APath: string; out AStaged: Boolean): Boolean`. `StageSelectedLines` and
  `LineSelectionAllowed` stay as they are.
- Produces: `TTySourceControlFrame` with `MessageMemo: TTyMemo` (the commit message; an input, so it joins
  the gate's exception list as such in Task 8), `CommitButton`, `ChangesTree`.
- Produces: `SourceControlWin` moves from the panel to the left bar, after Search; its panel page leaves
  `src/ui/tyfpcode.ui.layout.pas`.

Double-click on a file opens it. The context menu offers Stage on an unstaged or untracked file and Unstage on
a staged one; Commit commits what is staged with the message and clears it, reporting git's error as a
message on failure. Ctrl+Shift+G shows Source Control.

- [ ] **Step 1: Write the failing tests**
  - Unit: `ChangesGroupByStagedUnstagedAndConflict`, `AnEmptyGroupIsLeftOut`, `AFileShowsItsStatusLetter`,
    `ANodeLeadsToItsPathAndSide`.
  - Form, on a temporary git repository (the existing repository fixtures): `SourceControlIsOnTheLeft`,
    `StagingFromTheMenuMovesTheFile`, `CommitCommitsWhatIsStaged`, `CtrlShiftGShowsSourceControl`.
- [ ] **Step 2: Run; they fail.**
- [ ] **Step 3: Implement**; lower `ExpectedMemoCount`; tests that expected the panel page are rewritten.
- [ ] **Step 4: Run the whole suite; green. Commit** `feat: move source control to the side bar as a tree`.

---

### Task 5: Problems as a tree with a filter box and a filter popover

**Files:**
- Create: `src/ui/tyfpcode.ui.problemsview.pas`, `src/ui/tyfpcode.ui.problemsframe.pas` and `.lfm`
- Modify: `ide/tyfpcode.mainform.pas` (`RefreshProblems`, `HandleProblemsActivate`, the five combos go)
- Test: `tests/unit/test_problems_view.pas` (new), `tests/integration/test_mainform_structured.pas`, the three
  tests that name a combo

**Interfaces:**
- Consumes: Task 1's surface; `TTyProblemsProjection` and its grouped accessors for each filter level; its
  memo-line API stays as it is, read as "row in the rendered order".
- Produces:
  ```pascal
  type
    TTyProblemsFilter = record
      Severities: TCompilerDiagnosticSeverities;
      ProjectOnly, BuildContextOnly, ProducerOnly, LifecycleOnly: Boolean;
      ProducerName, LifecycleName: string;
      Text: string;
    end;
    TTyProblemsContext = record
      ProjectUnits: TStrings;
      ProjectPath, ConfigurationName, TargetCpu, TargetOs, WidgetSet, SubTarget,
        ToolchainFingerprint, ProfileName: string;
    end;
  ```
  The context record carries what `TMainForm.CollectProblemsFullContext` gathers today, plus the project's
  unit list `RefreshProblems` passes; the view calls the projection's `GroupCount…`, `GroupFileName…`,
  `GroupEntryCount…`, `GroupHeaderText…` and `GroupedRowText…` family that the filter's deepest level selects,
  exactly as `RefreshProblems` does now. `TTyProblemsView.Create(const ASurface: ITyTreeSurface)`,
  `procedure Render(AProjection: TTyProblemsProjection; const AFilter: TTyProblemsFilter;
  const AContext: TTyProblemsContext)`, `function RowForNode(ANode: TTyTreeNodeId): Integer` and
  `function NodeForRow(ARow: Integer): TTyTreeNodeId`.
- Produces: `TTyProblemsFrame` with `FilterEdit: TTyEdit` (text hint `Filter`), `FilterButton` (a funnel on
  the panel's action row) opening a `TTyPopover` holding `TTyCheckBox`es `Errors`, `Warnings`,
  `Project files only`, `Current build context only`, `FPC only`, `Build only`, and `ProblemsTree`.

The view renders exactly the rows the memo held, in the same order: one node per file header, and under an
expanded header one node per entry with a severity icon; a group the model holds collapsed is a collapsed
node. So `ActivateProblemsRowForTest(ARow)` keeps its meaning: it selects `NodeForRow(ARow)` and activates.
The tree's own chevron sets the model's collapse state through `OnNodeExpandChanged`. The text filter is
applied last: an entry shows when its text or file name contains the filter, ignoring case, and a header when
any of its entries shows. The `SelectProblems…ForTest` helpers set the check boxes and keep their meaning,
including the nesting today's combos have (producer and lifecycle imply the full context).

- [ ] **Step 1: Write the failing tests**
  - Unit: `GroupsAndEntriesFollowTheMemoOrder` (rows 0..n are header, entries, header, …),
    `ACollapsedGroupHasNoEntryRows` (Review Focus 3), `TheTextFilterKeepsAHeaderWithAMatch` (Review Focus 3),
    `SeverityPicksTheIcon`.
  - Form: `ProblemsIsATreeWithFilters` (no combos, no `ProblemsMemo`), `RowActivationStillNavigates`,
    `TheChevronCollapsesTheModelGroup`, `ThePopoverFiltersErrors`.
- [ ] **Step 2: Run; they fail.**
- [ ] **Step 3: Implement**; rewrite the three combo tests through the helpers; lower `ExpectedMemoCount`.
- [ ] **Step 4: Run the whole suite; green**, including the 140 projection tests unchanged. **Commit**
  `feat: show problems as a filtered tree`.

---

### Task 6: A group's projects, the active project and the startup project

**Files:**
- Modify: `src/app/tyfpcode.app.controller.pas`
- Test: `tests/unit/test_controller.pas`, `tests/fixtures/lpi` (a group fixture with two projects, a package
  and a missing target)

**Interfaces:**
- Produces on `TAppController`:
  - `OpenGroup` also opens each target with `TTyLpiProvider.TryOpen` or `TTyLpkProvider.TryOpen` into the
    graph; a target that is missing or fails keeps its path and reason in
    `GroupTargetProblem(const APath: string): string` ('' when it loaded).
  - `property ActiveProjectPath: string` and `function SetActiveProject(const APath: string): Boolean`; the
    active project is what `Build`, `Compile` and the build context use, and what `Project` returns. Opening a
    single `.lpi` makes it both active and startup; opening a group makes its first project target both.
  - `StartupProjectPath` and `SetStartupProject` keep their names and now decide only what Run launches.
  - Each successful build records its artifact against its project's path; `Run` launches the startup
    project's recorded artifact from that project's root, and reports `AppMessageRunNeedsBuild` naming the
    startup project when it has none.
  - `function BuildProject(const AProjectPath: string; AIntent: TBuildIntent): Boolean` builds any loaded
    project without changing the active one (`biBuild` is Compile, `biRebuild` is Build).
  - `function BuildAll: Boolean` builds every loaded project target in group order, one after another on the
    poll tick, and stops at the first failure; `property BuildAllRemaining: Integer`.
  - `StatusItemText(siBuildContext)` names the active project, `siLaunch` the startup project.

- [ ] **Step 1: Write the failing tests**: `AGroupLoadsItsProjectsAndPackages`, `AMissingTargetKeepsItsReason`
  (Review Focus 1), `ActivatingDoesNotChangeTheStartup`, `BuildActsOnTheActiveProject`,
  `RunLaunchesTheStartupProjectsBuild` and `RunWithoutAStartupBuildSaysSo` (Review Focus 2),
  `BuildProjectLeavesTheActiveOne`, `BuildAllRunsInGroupOrderAndStopsAtAFailure` (the fake FPC from the test
  runner), `TheStatusNamesActiveAndStartup`.
- [ ] **Step 2: Run; they fail.**
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run the whole suite; green. Commit** `feat: keep the active project apart from the startup project`.

---

### Task 7: The Projects window

**Files:**
- Create: `src/ui/tyfpcode.ui.projectsframe.pas` and `.lfm`
- Modify: `src/ui/tyfpcode.ui.projectview.pas`, `ide/tyfpcode.mainform.pas`, `docs/tycontrols-requests.md`
- Test: `tests/unit/test_project_view.pas` (rewritten), `tests/integration/test_mainform_structured.pas`

**Interfaces:**
- Consumes: Task 1's surface; Task 6's controller API.
- Produces:
  ```pascal
  type
    TTyProjectTarget = record
      Path: string;
      Problem: string;   { '' when the target loaded; else GroupTargetProblem's reason }
    end;
    TTyProjectGroupFacts = record
      GroupPath: string;  { '' for a lone .lpi }
      Targets: array of TTyProjectTarget;   { group order }
      ActivePath, StartupPath: string;
    end;
  ```
  `TTyProjectView.Create(const ASurface: ITyTreeSurface)`; `procedure Render(const AFacts:
  TTyProjectGroupFacts; AGraph: TTyWorkspaceGraph)` finds each loaded target's `TTyProject` or `TTyPackage`
  in the graph by path; `NodeKind(ANode):
  TTyProjectNodeKind` with `TTyProjectNodeKind = (pnkGroup, pnkProject, pnkPackage, pnkBuildMode, pnkFile,
  pnkRequiredPackage, pnkSection, pnkProblem)`; `TryPathForNode(ANode; out APath: string): Boolean`.
- Produces: `TTyProjectsFrame` with `ProjectsTree: TTyTreeView` and `ProjectMenu: TTyPopupMenu`;
  `ProjectWin`'s caption becomes `Projects`. The workspace selectors already in that window stay below the
  tree until phase 4 gives the status bar its Command Center lists.

The tree: the group (its file name, or `Project Group` for a lone `.lpi`) → each target in group order → for a
project `Build Modes` (the default one marked), `Files`, `Required Packages`; for a package `Files`,
`Required Packages`; a target that did not load has a warning icon and its reason as its only child. The form
builds the facts from `Graph`'s group targets (or the lone project), `GroupTargetProblem`, `ActiveProjectPath`
and `StartupProjectPath`. Captions: the active project's ends with ` (active)`; the startup project has the `play` icon. Context menu on a project:
Activate, Set as Startup, Compile, Build, Open (its main unit); on a package, a file or a resolved required
package: Open. The caption row: Build All, Collapse All. Clean, Build From Here and Project Options are left
out until something real stands behind them. Add request R9 to `docs/tycontrols-requests.md`: per-node font
style on `TTyTreeView`, so the active project can be bold as the design asks.

- [ ] **Step 1: Write the failing tests**
  - Unit: `TheGroupHoldsItsTargetsInOrder`, `AProjectHasModesFilesAndPackages`, `ActiveAndStartupAreMarked`,
    `ABrokenTargetShowsItsReason` (Review Focus 1), `ALoneProjectIsAGroupOfOne`.
  - Form: `ProjectsIsATree` (no `ProjectMemo`), `TheMenuActivatesAProject`, `TheMenuSetsTheStartup`,
    `DoubleClickingAFileOpensIt`, `BuildAllIsOnTheCaptionRow`.
- [ ] **Step 2: Run; they fail.**
- [ ] **Step 3: Implement**; lower `ExpectedMemoCount`; rewrite the window tests that read `ProjectMemo`.
- [ ] **Step 4: Run the whole suite; green. Commit** `feat: show the project group as a tree`.

---

### Task 8: The memo boundary in the gate

**Files:**
- Modify: `tools/lib/TyFPCode.Build.ps1`, `tools/gate.ps1`, `tests/scripts/test-gate.ps1`

**Interfaces:**
- Produces: `Find-TyFPCodeMemoView -Roots <string[]>` returns the name of every `TTyMemo` created in code
  (`TTyMemo.Create` with its `.Name :=`) or declared in an `.lfm` (`object <Name>: TTyMemo`) under `ide/` and
  `src/ui/`; `gate.ps1` fails with `A view writes into a memo outside the exception list: <names>` when one is
  not in the list.
- The list after this phase: `OutputMemo`, `TasksMemo`, `MergeMemo`, `MergeResultMemo`, `TemplateMemo`,
  `HelpMemo`, `ExplorerMemo`, `FpdocMemo`, `RenameMemo`, `DesignMemo`, `ReconcileMemo`, `RecoveryMemo`, and
  `MessageMemo` (an input, not a view).

- [ ] **Step 1: Write the failing script test**: a sample `.pas` creating `StrayMemo` and a sample `.lfm`
  declaring `OtherMemo: TTyMemo` are both found; a sample with `OutputMemo` is not reported by the gate.
- [ ] **Step 2: Run `tests\scripts\test-gate.ps1`; it fails.**
- [ ] **Step 3: Implement**; `gate.ps1` stays at or under 500 lines.
- [ ] **Step 4: Run the script suites and `tools\gate.ps1`; green. Commit** `build: refuse a view that writes
  into a memo`.

---

### Task 9: Acceptance

- [ ] **Step 1:** Window creation against `main`, median of seven runs, as in phase 2; advance `Patch`; set
  `Test count`.
- [ ] **Step 2:** `tools\gate.ps1`; green.
- [ ] **Step 3:** Fresh whole-branch review; each fix with a test seen failing first.
- [ ] **Step 4:** `docs/acceptance/workbench-shell-phase-3.md` and the customer's window check: Explorer on
  this repository, Outline of `tyfpcode.mainform.pas`, `tyfpcode.lpg` in Projects with activate, startup,
  Compile, Build All and F5, a search with both options, staging and committing in a scratch repository,
  Problems after a failing build with the filter box and the popover, in both themes.
- [ ] **Step 5: Commit** `docs: accept phase 3 of the workbench shell`, then merge with `--no-ff` after the
  customer signs.
