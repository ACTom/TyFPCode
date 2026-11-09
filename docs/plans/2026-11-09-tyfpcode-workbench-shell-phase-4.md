# Workbench shell, phase 4 — overlays and the rest — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or
> superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for
> tracking.

**Goal:** Transient things become overlays: a quick pick that drops from the title bar, completion beside
the caret, rename at the identifier, a notification list from the status bar's bell, and a bar above the
editor when a file changes on disk. Every view still left from the old window moves to its place in the
design: a flow or document in an editor tab, structure in a list or tree, nothing written into a memo but
Output and the named exceptions.

**Architecture:** One list surface in `src/core` joins phase 3's tree surface. A view adds rows, each made of
column texts, an icon name and an enabled flag. One implementation draws the rows in a `TTyListView`, another
in a `TTyAdvancedListBox`, and tests use a recording double. Every overlay is a designer-authored frame,
hosted by a `TTyPopover` or placed in the editor area. Part B builds the tab-body contract that phase 2 left
out, so the editor area can host text, merge and flow tabs without the tab strip testing a kind.

**Tech Stack:** FPC 3.2.2, Lazarus 4.4, LCL, FPCUnit, and TyControls. New to TyFPCode in this plan:
`TTyListView`, `TTyActivityIndicator`, `TTyAdvancedListBox`, `TTyAlert`, `TTySteps`, `TTyListGroupPanel` and
`TTyEmpty`. Used further: `TTyPopover`, `TTyNotification` and `tyControls.Terminal`.

**Spec:** [`2026-11-06-tyfpcode-workbench-shell-design.md`](../specs/2026-11-06-tyfpcode-workbench-shell-design.md),
in these sections:
- "Title bar"
- "Project groups" (the status bar items)
- "Editor area" (the tab kinds)
- "Panel"
- "Status bar"
- "Overlays"
- "The rest of today's views"
- "Constraints"
- phase 4 under "Order"

Phase 3's record is [`workbench-shell-phase-3.md`](../acceptance/workbench-shell-phase-3.md).

## Two merges

This phase is larger than any before it, so it lands in two parts. Each part has its own branch, its own
gate, its own window check, and its own `--no-ff` merge:
- **Part A, the overlays**, on `feature/0.9-overlays`.
- **Part B, the rest**, on `feature/0.9-remaining-views`, cut from `main` after A merges.

Stage 2 resumes after B merges.

## Rulings this plan makes

Each ruling settles a point where the design's own rules meet a view with nothing real behind it. All of
them go to `docs/status/current.md` in the format `CLAUDE.md` gives.

1. **Help and FPDoc get no window.** The product can only ever show `No help session is open.` and
   `No FPDoc document is open.`: no window path calls `StartHelpSession` or `OpenFpdocDocument`, and the
   doc worker has no content. The design's "a window whose feature does not work yet is not shown" outranks
   its "their current text in a tab". Their views and models stay for the work that gives them content.
   API Explorer, which is fed by real outline replies, becomes the first text tab.
2. **Deploy becomes real rather than going.** The local folder provider and the pipeline work end to end in
   their tests. So the flow tab registers that provider by default and deploys the startup project's
   recorded build.
3. **Merge moves to a tab with its existing view,** as the design's tab table says ("existing merge view,
   moved from the panel"), so `MergeMemo` and `MergeResultMemo` stay on the gate's list. The tab gets the
   product path it never had: Source Control's Merge Changes. It resolves by staging the result, not by
   committing, because a merge commit must include every file.
4. **Tasks get their source.** On workspace adoption the workspace's `.tyfpcode\tasks.json` is bound when it
   exists. Until now nothing in the product declared a task.
5. **Ops, Diagnostics, Extensions, Extension SDK, Debug and Testing get no window.** No real feature stands
   behind any of them. Their views still render into `OutputMemo` from tests only; Stage 2 task 7 wires or
   deletes them. The keybindings list moves into the quick pick, but nothing opens it until keys are
   dispatched through the registry: it lists `F9` and `Ctrl+F9`, which nothing handles. The designer's
   status panel (`DesignHost`, `DesignMemo`) stays until Stage 3's designer draws real forms.
6. **The Settings, Keybindings, Rich text and HTML tab kinds wait for content.** `TTyEditorTabKind` is
   append-only, so adding them later costs nothing.
7. **A clean Document changed on disk asks before it reloads.** It is not reloaded silently, as the
   reconciler's tested contract (`CleanDocumentKeepsExplicitReload`) requires.
8. **Tests of a deleted view go with it.** This covers the dead legacy terminal view, the reconcile view and
   the windows ruling 1 removes. The floor in `current.md` falls by exactly the number removed, and each
   acceptance record lists them. Every other rewritten suite keeps its count.

## Global Constraints

- **Everything in `CLAUDE.md`:**
  - `src/core` names only `src/core`, and `src/app` has no LCL.
  - New views are designer-authored frames with a real `.lfm`; after an `.lfm`-only edit, touch the `.pas`.
  - New user-visible strings are `resourcestring`.
  - Enums are appended to, never inserted into.
  - Nothing waits for a worker or a process.
  - Never free a control, or hide its parent, inside the control's own event; defer to the poll tick.
- **Real features only.** A window, menu item or action appears only when something real stands behind it.
- **TyControls first.** Every new control is a TyControls control; the native-control boundary is
  unchanged. A TyControls defect or gap met on the way is recorded in `docs/tycontrols-requests.md` (steps,
  expected, actual, and a measurement for performance) before any workaround. `deps/` is never edited.
- **Tests read surfaces, not controls.** They read rows through the list surface, the tree surface, or a
  `…ForTest` accessor that returns texts, never a memo's lines.
  - `ExpectedMemoCount` (13 today) falls with each memo removed.
  - The gate's `$memoExceptions` in `tools/gate.ps1` loses each name in the task that removes it, and only
    ever shrinks.
- **Window creation may not grow noticeably.** Each part's acceptance measures it against `main`.
- **Commits and merges.**
  - Commits are single-line, with no trailers; run `git diff --check` first.
  - The gate and the customer's window check come before each merge to `main` with `--no-ff`.
  - `Patch` advances once per part.

**Known TyControls facts** (surveyed at `deps/tycontrols` `34903c0b`; they spare each task a rediscovery):

- **`TTyPopover`**
  - It is its own top-level form. It takes activation from the main form, so the main form's `KeyPreview`
    does not see keys typed in it.
  - `CloseOnEscape` handles Escape before the focused child.
  - Losing activation closes it.
  - `OnHide` arrives after `Hide` returns unless `AnimationsEnabled := False`.
  - `ShowAt(AScreenRect)` places it within the primary monitor's work area.
  - The content's bounds are restored on hide.
- **`TTyListView`**
  - `lvsReport` draws nothing without a column.
  - `KeyDown` is protected, so a host edit moves the selection with `ItemIndex` plus `ScrollIntoView`
    (`ItemIndex` alone does not scroll).
  - `OnItemActivate` fires on Enter and double-click.
  - `SmallImages` takes the `TTyLucideImageList`.
- **`TTyStatusBar`**
  - There is no panel-click event and no public panel rect. `PanelAtPos(X, Y)` and
    `TyStatusPanelRects(...)` with `MulDiv(6, PPI, 96)` padding stand in.
  - A panel cannot host a control.
  - `psOwnerDraw` panels paint through `OnDrawPanel` with a `TTyPainter`.
- **`TTyAlert`** is a graphic control, so its buttons sit beside it in a container.
- **`TTyNotification`** stacks in a corner of the screen; request R8 asks for the window's corner instead.
- **`tyControls.Terminal.TTyTerminalView`** swallows almost every key unless `OnShortcutQuery` passes it.
  `Core.WindowsPty` should be set before the first ConPTY byte.

## Review Focus

1. **A worker answer that arrives too late.** If completion or rename answers after the Document changed,
   the caret moved off the line, or the user pressed Escape, nothing is shown and nothing is applied. If the
   Document changed between preview and Apply, the commit refuses with its reason. Pinned in Tasks A1 and A4.
2. **The quick pick is its own window.** Escape and a click outside close it and return focus to the editor.
   Ctrl+Shift+P typed in it closes it. Typing goes to its edit, and Up and Down move the list from there. The
   poll tick never closes it on its own. Pinned in Task A2.
3. **A file changed, changed again, or deleted behind the editor.** The bar follows the active tab only.
   Keep Mine holds until the file changes again. A deleted file offers no Reload. The disk is not read on
   every tick. Pinned in Task A6.
4. **A broken or missing tasks file.** Tasks shows its reason, or an empty state that says how to add one,
   and no dialog appears at workspace adoption. Pinned in Task B6.
5. **Workbench chords in the terminal.** Ctrl+Shift+P, Ctrl+B and the side-bar chords reach the workbench,
   while Ctrl+C and every other key reach the shell. Pinned in Task A7.

---

# Part A — the overlays (`feature/0.9-overlays`)

### Task A1: The list surface, and completion as a list beside the caret

**Files:**
- Create:
  - `src/core/tyfpcode.core.listsurface.pas` (add to `tyfpcode_core.lpk`)
  - `src/ui/tyfpcode.ui.listsurface.pas` and `src/ui/tyfpcode.ui.completionview.pas` (add to `tyfpcode_ui.lpk`)
  - `tests/support/test_list_support.pas`
  - `tests/unit/test_completion_view.pas` and `tests/integration/test_mainform_overlays.pas`, both
    registered in `.lpr` and `.lpi`
- Modify:
  - `worker/langworker/tyfpcode.worker.engine.pas` (`AnswerCompletion`)
  - `src/app/tyfpcode.app.controller.pas`
  - `ide/tyfpcode.mainform.pas` (`FCompletionHost` and `FCompletionList` go)
- Test: those suites, `tests/integration/test_langworker.pas` and `tests/unit/test_controller.pas`

**Interfaces:**
- Produces in `tyfpcode.core.listsurface`:
  ```pascal
  type
    TTyListRowId = Integer;   { dense from 0 in the order rows are added; -1 is "none" }
    ITyListSurface = interface
      ['{3E5A9C47-1D2B-4F86-A0C3-7B9E2D4F6A18}']
      procedure BeginUpdate;
      procedure Clear;
      function AddRow(const ATexts: array of string; const AIcon: string;
        AEnabled: Boolean): TTyListRowId;
      procedure EndUpdate;
      function SelectedRow: TTyListRowId;
      procedure SelectRow(ARow: TTyListRowId);
      procedure MoveSelection(ADelta: Integer);   { clamped to the rows; no wrap }
    end;
  ```
- Produces in `tyfpcode.ui.listsurface`: `TTyListViewSurface = class(TInterfacedObject, ITyListSurface)` with
  `constructor Create(AList: TTyListView)` and `OnRowActivate: procedure(ARow: TTyListRowId) of object`.
  - It runs the list in `lvsReport` with headers hidden, one column per text, and column 0 filling the width.
  - It adds an icon name to the list's `TTyLucideImageList` the first time it sees it.
  - A disabled row gets `lisDisabled`.
  - `SelectRow` scrolls the row into view.
- Produces in `test_list_support`: `TRecordingListSurface` with `Count`, `TextOf(ARow, AColumn)`,
  `IconOf(ARow)`, `EnabledOf(ARow)`, `Selected` and `UpdateDepth`.
- Produces: `TTyCompletionView.Create(const ASurface: ITyListSurface)` with these members:
  - `function Render(const AItems: TTyLangItems; const APrefix: string): Integer` shows, in answer order,
    the items whose `Text` starts with `APrefix`, ignoring case. Each row's columns are `Text` and `Detail`,
    and its icon is `OutlineIconName(Detail, False)`. The first row is selected. It returns the row count.
  - `function TrySelectedText(out AText: string): Boolean`.
- Produces on `TAppController`: a completion answer is kept only when the active Document's version and the
  caret line equal those of its request; otherwise `TakeCompletion` gives nothing.

The worker sets each completion item's `Detail` to `NodeDescriptionAsString` of its identifier's node, the
strings the Outline already maps; keywords give no node and draw the default icon.

The form's `CompletionList: TTyListView` sits in `FCodeHost` below the caret (+18 px, as today), 360 × 200,
and the editor keeps focus:
- Up, Down, PgUp and PgDn move the selection.
- Enter and Tab insert the selected item; Escape closes the list.
- After the editor applies an identifier character, the view re-renders with the longer prefix. No rows
  closes the list.
- Any other character, leaving the line, or focus leaving the editor closes it.

- [ ] **Step 1: Write the failing tests**
  - Unit (`TCompletionViewTests`):
    - `RowsFollowThePrefix`: `Foo`, `FooBar` and `Bar` with prefix `fo` give two rows, `Foo` then
      `FooBar`.
    - `KindPicksTheIcon`: `Procedure` gives `square-function`, and `Var` gives `variable`.
    - `TheFirstRowIsSelected`.
    - `NoMatchRendersNothing`: `Render` returns 0, and `Count` is 0.
  - Worker: `CompletionItemsCarryTheirKind`. A unit declaring `procedure DoThing` and `var DoValue:
    Integer`, completed with prefix `Do`, gives `DoThing` with `Procedure` and `DoValue` with `Var`.
  - Controller: `ACompletionForAnOlderVersionIsDropped` (Review Focus 1): edit the Document after the
    request, then deliver the answer; `TakeCompletion` gives nothing.
  - Form (`TMainFormOverlaysTests`), each fed through the staged language answers the Outline tests use:
    - `CompletionIsAListViewBesideTheCaret`: `CompletionList` is a visible `TTyListView` inside
      `FCodeHost`, and no `CompletionHost` exists.
    - `TypingNarrowsTheCompletion`: prefix `F` gives 2 rows; typing `o`, `o`, `B` leaves 1.
    - `EnterInsertsTheSelectedItem`.
    - `EscapeClosesAndKeepsTheText`.
    - `TheEditorKeepsFocusWhileTheListIsOpen`.
- [ ] **Step 2: Run; they fail.**
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run the whole suite; green. Commit** `feat: show completion as a list with kind icons`.

---

### Task A2: The quick pick, and the Command Center in it

**Files:**
- Create:
  - `src/app/tyfpcode.app.quickpick.pas` (add to `tyfpcode_app.lpk`)
  - `src/ui/tyfpcode.ui.quickpickframe.pas` and `.lfm`, and `src/ui/tyfpcode.ui.quickpickview.pas`
  - `tests/unit/test_quickpick.pas`, registered
- Modify: `ide/tyfpcode.mainform.pas`
- Delete: `src/ui/tyfpcode.ui.commandcenter.pas`. Its row texts move into `CenterPickItems`, and the
  operation and keybinding row helpers move with their lists.
- Test:
  - `tests/integration/test_mainform_commandcenter.pas`, `test_mainform_operations.pas`,
    `test_mainform_keybindings.pas` and `test_mainform_shell.pas`, all rewritten through the accessor below,
    with the same counts
  - `test_mainform_overlays.pas`

**Interfaces:**
- Consumes: Task A1's list surface.
- Produces in `tyfpcode.app.quickpick`:
  ```pascal
  type
    TTyQuickPickList = (qplCommands, qplQuickOpen, qplBuildContext, qplLaunch,
      qplToolchain, qplOperations, qplKeybindings);
    TTyPickItem = record
      Id, Title, Detail, Icon: string;
      Enabled, Current: Boolean;
      Tag: Integer;   { index into the source the item was built from }
    end;
    TTyPickItems = array of TTyPickItem;
  function CenterPickItems(const AItems: TTyCenterItems): TTyPickItems;
  function QuickOpenPickItems(const AItems: TTyCenterItems): TTyPickItems;
  function FilterPickItems(const AItems: TTyPickItems; const AQuery: string): TTyPickItems;
  ```
  - `CenterPickItems` copies `Title`. `Detail` is the `Category` plus what `CenterRowText` adds today
    (`:Line`, `(Detail)`, ` - Reason`), without the Id. `Tag` is the item's index, and the icon follows the
    kind.
  - `QuickOpenPickItems` keeps only `cikDocument`, `cikRecent`, `cikProjectFile` and `cikWorkspaceFile`.
  - `FilterPickItems` matches the title or the detail as a case-insensitive substring.
- Produces:
  - `TTyQuickPickView.Create(const ASurface: ITyListSurface)` with
    `procedure Render(const AItems: TTyPickItems)`. The columns are `Title` and `Detail`. The current item
    is selected, else the first enabled one.
  - `function TrySelected(out AItem: TTyPickItem): Boolean`.
  - `TTyQuickPickFrame`, 600 wide, with `QueryEdit: TTyEdit` (its `TextHint` names the list) and
    `ResultsList: TTyListView`, which shows 12 rows.
- Produces on `TMainForm`:
  - `procedure OpenQuickPick(AList: TTyQuickPickList)`, `procedure CloseQuickPick`, and
    `function QuickPickShowing: Boolean`.
  - `function QuickPickTitlesForTest: TStringArray` and `procedure InvokeQuickPickItemForTest(const AId: string)`.
  - `OpenCommandCenter`, `CloseCommandCenter`, `FilterCommandCenter`, `OpenOperations` and `OpenKeybindings`
    keep their names and open their lists.

The popover `FQuickPick: TTyPopover` is configured as `ShowArrow` False, `AnimationsEnabled` False,
`CloseOnEscape` True and `CloseOnClickOutside` True. It is shown with `ShowAt` below
`CommandCenterButton`'s screen rect, and `QueryEdit` takes focus in `OnShow`.
- `QueryEdit.OnKeyDown`: Up and Down move the selection by 1, PgUp and PgDn by 11, and Enter invokes.
  Ctrl+Shift+P closes the popover.
- Typing re-renders. `qplCommands` queries `TTyCommandCenter` as today, and the other lists filter their
  items.
- Ctrl+Shift+P opens `qplCommands`, and Ctrl+P opens `qplQuickOpen`.
- Invoking does what `HandleCenterInvoke` does today, then closes the popover. On close, focus returns to the
  editor.

These go: `CommandCenterHost`, `OperationsHost`, `KeybindingsHost`, their list boxes, the three list-box
surfaces, and `RefreshCommandCenterFocus`.

- [ ] **Step 1: Write the failing tests**
  - Unit (`TQuickPickTests`):
    - `CenterItemsKeepTheirOrder`.
    - `ADisabledItemCarriesItsReason`.
    - `QuickOpenKeepsOnlyFiles`.
    - `TheFilterIgnoresCase`.
    - `TheCurrentItemIsSelected`, through the view and a recording surface.
  - Form:
    - `TheCommandCenterDropsFromTheTitleBar`: after Ctrl+Shift+P, the quick pick is showing, `QueryEdit` is
      focused, and the popover's top is at or below `CommandCenterButton`'s screen bottom.
    - `DownMovesTheSelectionFromTheQuery`.
    - `EnterRunsTheSelectedCommand`.
    - `CtrlPOpensQuickOpen`: only file rows are listed.
    - `EscapeReturnsFocusToTheEditor` (Review Focus 2).
    - `CtrlShiftPInTheQuickPickClosesIt` (Review Focus 2).
    - `TheTitleBoxClosesAnOpenQuickPick`.
    - `ThePollTickLeavesItOpen` (Review Focus 2).
    - `NoOverlayPanelsRemain`: no `CommandCenterHost`, `OperationsHost` or `KeybindingsHost`.
- [ ] **Step 2: Run; they fail.**
- [ ] **Step 3: Implement**, then rewrite the command center, operations and keybindings window tests to
  use `QuickPickTitlesForTest` and `InvokeQuickPickItemForTest`.
- [ ] **Step 4: Run the whole suite; green. Commit** `feat: drop the command center from the title bar`.

---

### Task A3: The status bar: clickable items and their lists

**Files:**
- Modify:
  - `src/app/tyfpcode.app.quickpick.pas`
  - `ide/tyfpcode.mainform.pas` (the `WorkspaceBar` and its nine controls go)
  - `docs/tycontrols-requests.md`
- Test:
  - `tests/unit/test_quickpick.pas` and `test_mainform_overlays.pas`
  - the selector tests in `test_mainform_startcenter.pas`, rewritten with the same count
  - `ProjectsTreeLivesInsideProjectWin`

**Interfaces:**
- Produces in `tyfpcode.app.quickpick`:
  ```pascal
  function BuildContextPickItems(const AProjects: array of string;
    const AActiveProject: string; const AModes: array of string;
    const AActiveMode: string; const ATarget: TTyBuildTarget;
    const AQuery: string): TTyPickItems;
  function LaunchPickItems(const AProjects: array of string; const AStartup: string;
    const AProfiles: array of string; const AActiveProfile: string): TTyPickItems;
  function ToolchainPickItems(const AIds: array of string; const ABound: string): TTyPickItems;
  ```
  - Ids: `project:<path>`, `mode:<name>` (`mode:` alone is the project default), `target:<cpu>-<os>`
    (`target:` alone is the default), `startup:<path>`, `profile:<name>` and `toolchain:<id>`.
  - The details read `Activate`, `Build mode`, `Target`, `Startup project`, `Launch profile` and
    `Toolchain`.
  - The targets offered: the project default, then `x86_64-win64`, `i386-win32`, `x86_64-linux`,
    `i386-linux`, `aarch64-linux`, `arm-linux`, `x86_64-darwin` and `aarch64-darwin`. A query that reads
    `<cpu>-<os>` (`^[a-z0-9_]+-[a-z0-9_]+$`) and is not in that list is offered as well.
- Produces: the command `workbench.runprofile`, titled `Run Active Profile`, which does what
  `RunProfileButton` did.
- Produces: one command per list, so a keyboard user reaches each one, as the anti-goals require:

  | Command | Title | Opens |
  | --- | --- | --- |
  | `workbench.buildcontext` | `Change Build Context...` | `qplBuildContext` |
  | `workbench.launch` | `Change Startup Project or Profile...` | `qplLaunch` |
  | `workbench.toolchain` | `Change Toolchain...` | `qplToolchain` |
  | `workbench.operations` | `Show Running Operations` | `qplOperations` |

Clicks are read through `FStatusBar.OnMouseUp` and `PanelAtPos`, mapped through `FStatusPanelItems`:

| Item | A click |
| --- | --- |
| `siBuildContext` | opens `qplBuildContext` |
| `siLaunch` | opens `qplLaunch` |
| `siToolchain` | opens `qplToolchain` |
| `siOperations` | opens `qplOperations` |
| `siProblems` | shows Problems |
| `siBranch` | shows Source Control |

Invoking an item does one thing:
- A project calls `SetActiveProject`, a mode `SetActiveConfiguration`, and a target `SetActiveTarget`.
- A startup project calls `SetStartupProject`, and a profile `SetActiveProfile`; neither starts a process.
- A toolchain calls `BindDefaultToolchain`.

`FStatusIndicator: TTyActivityIndicator` is 14 × 14 and parented to the status bar. It sits at the left edge
of the `siOperations` panel, whose rect comes from `TyStatusPanelRects`. It is visible and `Active` only
while `FOperations.ActiveCount > 0`.

Add **R10** to `docs/tycontrols-requests.md`: `TTyStatusBar` should offer a panel-click event, a public
`PanelRect(AIndex)`, and a control placed in a panel. The caller has to duplicate the bar's private padding
to find a panel.

- [ ] **Step 1: Write the failing tests**
  - Unit:
    - `ContextItemsListProjectsModesAndTargets`: two projects, modes `Debug` and `Release`, with `Release`
      active, mark `mode:Release` as current.
    - `ATypedTargetIsOffered`: `riscv64-linux` gives `target:riscv64-linux`, and `hello` adds nothing.
    - `LaunchItemsListStartupAndProfiles`.
  - Form:
    - `ClickingTheBuildContextOpensItsList`.
    - `ChoosingAModeFromTheListSwitchesIt`: the status item then names `Release`.
    - `ClickingProblemsShowsTheProblemsPanel`.
    - `TheIndicatorSpinsOnlyWhileAnOperationRuns`.
    - `TheProjectsWindowHasNoSelectors`: no `WorkspaceBar`, `ConfigCombo`, `StartupCombo`,
      `ToolchainCombo`, `ProfileCombo` or `TargetButton`.
    - `EveryStatusListHasACommand`: each of the four commands opens its list.
- [ ] **Step 2: Run; they fail.**
- [ ] **Step 3: Implement**, then rewrite the six selector tests through `InvokeQuickPickItemForTest`,
  keeping `SelectingAProfileNeverStartsAProcess`, and file R10.
- [ ] **Step 4: Run the whole suite; green. Commit** `feat: change the build context from the status bar`.

---

### Task A4: Inline rename, and Refactor Preview while a rename is pending

**Files:**
- Create: `src/ui/tyfpcode.ui.renameframe.pas` and `.lfm`, and `src/ui/tyfpcode.ui.refactorpreview.pas`
- Delete: `src/ui/tyfpcode.ui.renameview.pas`
- Modify:
  - `src/app/tyfpcode.app.controller.pas`
  - `src/core/tyfpcode.core.settings.pas` (`UserSettingsLayoutToolWindowKey = 'layout.shell.v3'`, because
    Refactor Preview leaves the default layout)
  - `ide/tyfpcode.mainform.pas`
  - `tools/gate.ps1` (`RenameMemo` leaves the list)
- Test:
  - `tests/unit/test_rename.pas` (`PreviewListsEveryFileAndSpan`, rewritten) and `test_controller.pas`
  - `test_mainform_overlays.pas`
  - the window tests that name `RenameMemo` or `RenameWin`, rewritten with the same count

**Interfaces:**
- Consumes: phase 3's `ITyTreeSurface`, `TTyTreeViewSurface` and `TRecordingTreeSurface`.
- Produces: `TTyOffsetLineFunc = function(const APath: string; AOffset: Integer): Integer of object`, a
  1-based line. The form's implementation counts line breaks in the store's text.
- Produces: `TTyRefactorPreviewView.Create(const ASurface: ITyTreeSurface)` with these members:
  - `procedure Render(const AEdit: TTyWorkspaceEdit; const ANewName: UnicodeString;
    ALineOf: TTyOffsetLineFunc)`. It gives one expanded node per file, `name  folder  N` with N the span
    count. Under it, one node per span reads `line: expected -> replacement`.
  - `function TryLocationForNode(ANode: TTyTreeNodeId; out APath: string; out AOffset: Integer): Boolean`.
- Produces: `TTyRenameFrame` with `NameEdit: TTyEdit` and `StatusLabel: TTyLabel`, hosted by
  `FRenamePopover: TTyPopover`. Its settings are `CloseOnEscape` False, `ShowArrow` True, `Placement`
  `ppBottomLeft` and `AnimationsEnabled` False. `ShowAt` uses the identifier's rect on the screen.
- Produces on `TAppController`:
  - a rename answer to a request made before `CancelRename` is dropped;
  - `property RenameRequestPending: Boolean`.
- Produces on `TMainForm`:
  - `procedure StartRename`, bound to F2, Edit › Rename Symbol and the command `workbench.rename`;
  - `FRefactorPreviewWin`, which exists only while a preview is pending, with `ApplyRenameButton` and
    `DiscardRenameButton` on its caption row.

F2 on an identifier opens the popover with the identifier selected; elsewhere it does nothing. Then:

| Input | What happens |
| --- | --- |
| Enter, same name | closes the popover |
| Enter, new name | requests the rename; `StatusLabel` reads `Finding occurrences...`. A valid answer is committed and the popover closes. A refused answer, or a refused commit, shows its reason in `StatusLabel` and the popover stays. |
| Shift+Enter | requests the rename; a valid answer adds `FRefactorPreviewWin` to the panel and activates it, and the popover closes |
| Escape, or a click outside | `CancelRename` |

Double-clicking a span node navigates to it. Apply commits, and Discard cancels. Either way, the window is
freed on the next poll tick, never inside its own event.

- [ ] **Step 1: Write the failing tests**
  - Unit:
    - `ThePreviewGroupsSpansByFile`.
    - `ASpanShowsItsLineAndBothNames`.
    - `ASpanNodeLeadsToItsLocation`.
  - Controller:
    - `AnAnswerAfterCancelIsDropped` (Review Focus 1).
    - `ACommitAgainstAnEditedDocumentRefusesWithItsReason` (Review Focus 1).
  - Form:
    - `F2OpensTheRenameBoxAtTheIdentifier`: the popover is showing, and `NameEdit` holds the identifier
      under the caret, all selected.
    - `EnterAppliesARenameThatNeedsNoReview`: with a staged answer, both occurrences change and no Refactor
      Preview window exists.
    - `ShiftEnterOpensRefactorPreview`.
    - `ApplyFromThePreviewCommitsAndClosesIt`: after a poll, no `RefactorPreviewWin` exists.
    - `ARefusedRenameKeepsTheBoxWithItsReason`: `1x` shows the controller's reason.
    - `EscapeCancelsTheRename`.
    - `NoRenameWindowOrMemoRemains`.
- [ ] **Step 2: Run; they fail.**
- [ ] **Step 3: Implement**; lower `ExpectedMemoCount`; take `RenameMemo` off the gate's list.
- [ ] **Step 4: Run the whole suite; green. Commit** `feat: rename at the identifier with an optional preview`.

---

### Task A5: The bell and the notification list

**Files:**
- Create: `src/ui/tyfpcode.ui.notificationsframe.pas` and `.lfm`, and `src/ui/tyfpcode.ui.advlistsurface.pas`
- Modify:
  - `src/ui/tyfpcode.ui.notifications.pas`
  - `src/app/tyfpcode.app.controller.pas` (append `siNotifications` to `TTyStatusItem`)
  - `ide/tyfpcode.mainform.pas`
- Test: `tests/unit/test_notifications.pas`, `tests/integration/test_mainform_notifications.pas` (rewritten
  with the same count) and `test_mainform_overlays.pas`

**Interfaces:**
- Consumes: Task A1's `ITyListSurface` and `TRecordingListSurface`.
- Produces:
  - `TTyAdvancedListBoxSurface = class(TInterfacedObject, ITyListSurface)` with
    `constructor Create(AList: TTyAdvancedListBox)`. Text 0 is the title, text 1 the subtitle, and the icon
    becomes an image index in the list's Lucide image list.
  - `TTyNotificationView.Create(const ASurface: ITyListSurface)` with `Render(const ACenter:
    TTyNotificationCenter)`. Rows follow `ListNotifications`. Each row is `Title`, plus ` (xN)` when it
    occurred N > 1 times, then `Detail`, with an icon per kind. Acknowledged rows are disabled.
  - `TTyNotificationsFrame` with `NotificationsList: TTyAdvancedListBox` and `ClearButton: TTySpeedButton`,
    which acknowledges every active row. It is hosted by `FNotificationsPopover: TTyPopover`, shown at the
    bell panel's rect with `Placement` `ppTopRight`.

`siNotifications` is the rightmost panel. It is owner-drawn: the Lucide `bell`, or `bell-dot` while any
notification is active, then the active count. A click toggles the popover, as does the command
`workbench.notifications` (`Show Notifications`), and invoking a row acknowledges it. The active notification count leaves the `siOperations` text. Toasts stay as they are, and R8 stays open.
`NotificationsHost` and `NotificationsList`, the list box, go.

- [ ] **Step 1: Write the failing tests**
  - Unit: `ActiveNotificationsComeFirst`, `RepeatsShowTheirCount`, `AcknowledgedRowsAreDimmed`,
    `KindPicksTheIcon`.
  - Form: `TheBellOpensTheNotificationList`, `InvokingARowAcknowledgesIt`,
    `ClearAcknowledgesEveryActiveRow`, `TheBellShowsTheActiveCount`, `NoNotificationsHostRemains`.
- [ ] **Step 2: Run; they fail.**
- [ ] **Step 3: Implement**, then rewrite `StatusSuffixNamesCountsAfterFailureAndMatchesControllerWhenQuiet`
  against the bell.
- [ ] **Step 4: Run the whole suite; green. Commit** `feat: list notifications from the status bar bell`.

---

### Task A6: The external-change bar

**Files:**
- Create: `src/ui/tyfpcode.ui.changebarframe.pas` and `.lfm`
- Delete: `src/ui/tyfpcode.ui.reconcileview.pas`, and `tests/unit/test_reconcileview.pas` with its
  registration (3 tests, ruling 8)
- Modify:
  - `src/app/tyfpcode.app.controller.pas`
  - `ide/tyfpcode.mainform.pas` (`ReconcileHost` goes)
  - `tools/gate.ps1` (`ReconcileMemo` leaves the list)
- Test: `tests/unit/test_controller.pas` and `test_mainform_overlays.pas`

**Interfaces:**
- Produces in `src/app/tyfpcode.app.externalchange.pas` (add to `tyfpcode_app.lpk`):
  ```pascal
  type
    TTyExternalChangeKind = (eckNone, eckChanged, eckMergeable, eckConflict, eckDeleted);
    TTyExternalChange = record
      Kind: TTyExternalChangeKind;
      Path: string;
      ConflictLine: Integer;   { first conflicting line, 1-based; 0 unless eckConflict }
    end;
    TTyDiskStamp = record
      Exists: Boolean;
      Size: Int64;
      Modified: Int64;
    end;
  function DiskStampChanged(const AOld, ANew: TTyDiskStamp): Boolean;
  ```
- Produces on `TAppController`:
  - `function ActiveExternalChange: TTyExternalChange`. It reads the file only when its stamp changed since
    the last call for that path.
    - `eckChanged`: a clean Document whose disk bytes differ.
    - `eckMergeable` or `eckConflict`: the reconciler's result for a modified Document.
    - `eckDeleted`: the file is gone.
  - `function ReloadActiveDocument(out AError: string): Boolean`.
  - `procedure KeepActiveDocument`, which hides the change until the stamp changes again and lets the next
    save overwrite.
  - `function MergeActiveExternalChange(out AError: string): Boolean`, which commits the reconciliation and
    saves.

`TTyChangeBarFrame` is 32 high, aligned to the top of the editor area under the breadcrumb, and visible only
for an active Code or Module tab whose change is not `eckNone`. It holds `ChangeAlert: TTyAlert` (alClient)
and three `TTyButton`s aligned right: `MergeButton`, `ReloadButton` and `KeepButton` (`Keep Mine`).

| Kind | Message (`resourcestring`) | Buttons | `AlertType` |
| --- | --- | --- | --- |
| `eckChanged` | `%s changed on disk.` | Reload, Keep Mine | `atWarning` |
| `eckMergeable` | `%s changed on disk. Your edits do not overlap the changes.` | Merge, Discard and Reload, Keep Mine | `atWarning` |
| `eckConflict` | `%s changed on disk and conflicts with your edits at line %d.` | Discard and Reload, Keep Mine | `atError` |
| `eckDeleted` | `%s was deleted on disk.` | Keep Mine (saving writes it back) | `atError` |

`ReloadButton`'s caption is `Reload` for a clean Document and `Discard and Reload` for a modified one.

- [ ] **Step 1: Write the failing tests**
  - Controller:
    - `ACleanDocumentChangedOnDiskIsChanged`.
    - `NonOverlappingEditsAreMergeable`.
    - `OverlappingEditsConflictAtTheirLine`.
    - `ADeletedFileIsDeleted` (Review Focus 3).
    - `KeepHidesTheChangeUntilTheFileChangesAgain` (Review Focus 3).
    - `MergeAppliesBothSidesAndSaves`.
    - `AnUnchangedStampIsNotAChange`, on `DiskStampChanged` (Review Focus 3).
  - Form:
    - `TheBarAppearsAboveTheEditor`: write behind a clean Document and poll. The bar's top is above
      `FCodeEditor`'s top, Reload is visible, and Merge is hidden.
    - `ReloadFromTheBarLoadsTheDiskText`.
    - `TheBarFollowsTheActiveTab` (Review Focus 3).
    - `NoReconcileMemoRemains`.
- [ ] **Step 2: Run; they fail.**
- [ ] **Step 3: Implement**; lower `ExpectedMemoCount`; lower `Test count` by the 3 reconcile-view tests.
- [ ] **Step 4: Run the whole suite; green. Commit** `feat: show external changes in a bar above the editor`.

---

### Task A7: The terminal: workbench chords, ConPTY, and the legacy view goes

**Files:**
- Create: `src/ui/tyfpcode.ui.terminalkeys.pas`
- Delete: `src/ui/tyfpcode.ui.terminalview.pas`
- Modify:
  - `ide/tyfpcode.mainform.pas` (`TerminalMemo`, `TerminalInput` and `FTerminalView` go)
  - `tools/gate.ps1` (`TerminalMemo` leaves the list)
  - `tests/unit/test_terminal_view.pas` (`TTerminalViewTests` goes, 8 tests, ruling 8; `TTasksViewTests`
    stays)
- Test: `tests/unit/test_terminal_keys.pas` (new, registered), `test_mainform_overlays.pas` and the
  terminal window tests

**Interfaces:**
- Produces: `function TerminalPassesShortcut(AKey: Word; AShift: TShiftState): Boolean`. It is true
  exactly for:
  - Ctrl+Shift+P, Ctrl+P and Ctrl+B
  - Ctrl+Shift+J, Ctrl+Shift+E, Ctrl+Shift+F and Ctrl+Shift+G
  - Ctrl+Tab and Ctrl+Shift+Tab

The terminal's `OnShortcutQuery` passes those chords, and the form routes each one to the handler the editor
uses for it. When the provider is ConPTY, `Core.WindowsPty` is set to `twpConPty` with the Windows build
number before the session opens. The terminal takes its colours from the theme (`tsrcTheme`).

- [ ] **Step 1: Write the failing tests**
  - Unit:
    - `TheWorkbenchChordsPass`.
    - `CtrlCStaysWithTheShell` (Review Focus 5): Ctrl+C, Ctrl+V, Ctrl+Space, Tab and Escape are refused.
  - Form:
    - `CtrlShiftPInTheTerminalOpensTheCommandCenter`.
    - `TheTerminalKnowsItRunsUnderConPty`.
    - `NoLegacyTerminalRemains`.
- [ ] **Step 2: Run; they fail.**
- [ ] **Step 3: Implement**; lower `Test count` by 8. `ExpectedMemoCount` does not change, because the
  legacy memo was already freed during creation.
- [ ] **Step 4: Run the whole suite; green. Commit** `feat: let workbench chords through the terminal`.

---

### Task A8: Acceptance of part A

- [ ] **Step 1:** Measure window creation against `main`: the median of seven runs of
  `SideBarsExistWithVscodePlacement`, alternating the two binaries. Advance `Patch`, and set `Test count`.
- [ ] **Step 2:** Run `tools\gate.ps1`; it must be green.
- [ ] **Step 3:** Have a fresh reviewer read the whole branch; fix each finding with a test seen failing
  first.
- [ ] **Step 4:** Write `docs/acceptance/workbench-shell-phase-4a.md`, with the rulings, the removed tests by
  name, and the window checklist. The customer then checks the window, in both themes:
  - Ctrl+Shift+P and Ctrl+P, driven from the keyboard alone.
  - Each status item's list, and the spinner during a build.
  - Completion that narrows while you type.
  - F2 with Enter, and F2 with Shift+Enter then Apply.
  - The bell after a failed build.
  - A file changed in another editor, clean and modified, and a file deleted.
  - Ctrl+Shift+P from the terminal while `ping -t` runs, and Ctrl+C stopping it.
- [ ] **Step 5: Commit** `docs: accept part a of phase 4 of the workbench shell`; merge with `--no-ff` once
  the customer signs.

---

# Part B — the rest (`feature/0.9-remaining-views`)

### Task B1: The tab-body contract, and Help › Welcome

**Files:**
- Create: `src/ui/tyfpcode.ui.tabbody.pas`, and `tests/unit/test_tabbodies.pas` (registered)
- Modify: `ide/tyfpcode.mainform.pas` (`ShowActiveTabBody` and the menus)
- Test: that suite, and `tests/integration/test_mainform_editortabs.pas`

**Interfaces:**
- Produces:
  ```pascal
  type
    ITyTabBody = interface
      ['{8B1D4E62-5A3C-4C79-9E10-2F6B7A3D5C84}']
      procedure ShowTab(const ATab: TTyEditorTab);
      procedure HideBody;
    end;
    TTyTabBodies = class
    public
      procedure Register(AKind: TTyEditorTabKind; const ABody: ITyTabBody);
      procedure Show(const ATab: TTyEditorTab);
      procedure HideAll;
    end;
  ```
  - `Show` hides the shown body when its kind differs, then shows the tab's body.
  - It raises `ETyTabBodyError` with `No body is registered for this tab kind.` when none is registered.
- The Welcome, Code and Module bodies wrap what `ShowActiveTabBody` does today. `ShowActiveTabBody` becomes
  `FTabBodies.Show(...)` and names no `etk` value.
- Welcome moves from View to Help, as the design says.
- File › Settings opens the user settings file as a Code tab, until a Settings kind has content (ruling 6).
  The design asks for Settings to be reached from the File menu and the Command Center, and the Command
  Center's setting rows already open it.

- [ ] **Step 1: Write the failing tests**
  - Unit:
    - `ShowingAKindHidesTheOtherKind`.
    - `ShowingTheSameKindKeepsItsBody`: `HideBody` is not called.
    - `AnUnregisteredKindRaises`.
  - Form: `HelpWelcomeReopensTheWelcomeTab`, `FileSettingsOpensTheSettingsFile`. The phase 2 tab tests
    stay unchanged.
- [ ] **Step 2: Run; they fail.**
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run the whole suite; green. Commit** `refactor: let each tab kind show its own body`.

---

### Task B2: Text tabs: API Explorer, and Help and FPDoc go

**Files:**
- Create: `src/ui/tyfpcode.ui.apiexplorerframe.pas` and `.lfm`, and
  `tests/integration/test_mainform_tabkinds.pas` (registered)
- Modify:
  - `src/app/tyfpcode.app.editortabs.pas`
  - `src/ui/tyfpcode.ui.layout.pas` (the page ids `help`, `fpdoc` and `explorer` go)
  - `ide/tyfpcode.mainform.pas`
  - `tools/gate.ps1` (`HelpMemo` and `FpdocMemo` leave the list)
- Test: `tests/unit/test_editortabs.pas`, `test_mainform_tabkinds.pas`, the toolwindow, command center and
  views tests for those windows, and `test_layout.pas`

**Interfaces:**
- Consumes: Task B1.
- Produces:
  - `etkText` is appended to `TTyEditorTabKind`, and `Id, Title: string` are appended to `TTyEditorTab`.
  - `function TTyEditorTabs.OpenText(const AId, ATitle: string): Integer` reuses a tab with the same `Id`.
    `Caption` gives its `Title`.
  - `TTyApiExplorerFrame` with a read-only `ExplorerMemo`, the `etkText` body for the id `api-explorer`.
- View › API Explorer and the Command Center's `Explorer` layout row open it.
- These go: `HelpWin`, `FpdocWin`, `ExplorerWin`, the Help and FPDoc layout rows and help rows, and
  `RefreshHelp` and `RefreshFpdoc`. A saved layout that names a removed window loads, and its panel falls
  back to Output.

- [ ] **Step 1: Write the failing tests**
  - Unit: `ATextTabIsReusedById`, `ATextTabShowsItsTitle`.
  - Form:
    - `ApiExplorerOpensAsATab`: `ExplorerMemo` sits in the editor area, not in `BottomBar`.
    - `HelpAndFpdocHaveNoWindow`.
    - `ALayoutNamingARemovedWindowStillLoads`.
- [ ] **Step 2: Run; they fail.**
- [ ] **Step 3: Implement.**
  - Move the Explorer placement tests to the tab.
  - Delete the tests of the removed windows (ruling 8): `HelpViewLivesInsideHelpWin`,
    `HelpSelectionFollowsActivePage`, `FpdocViewLivesInsideFpdocWin`, `FpdocSelectionFollowsActivePage`,
    `OpenedHelpFiltersToOneRow`, `InvokingHelpRevealsTheHelpPageAndDismisses`,
    `SourceIdQueryMatchesHelpRow` and `FpdocFiltersToOneLayoutRow`.
  - Lower `ExpectedMemoCount` and `Test count`.
- [ ] **Step 4: Run the whole suite; green. Commit** `feat: open the api explorer as a tab`.

---

### Task B3: The merge tab

**Files:**
- Create: `src/ui/tyfpcode.ui.mergeframe.pas` and `.lfm`
- Modify:
  - `src/vcs/tyfpcode.vcs.merge.pas`
  - `src/app/tyfpcode.app.editortabs.pas`
  - `src/app/tyfpcode.app.controller.pas`
  - `src/ui/tyfpcode.ui.layout.pas` (the page id `merge` goes)
  - `ide/tyfpcode.mainform.pas`
- Test: `tests/unit/test_merge.pas`, `test_controller.pas`, `test_mainform_tabkinds.pas`, and the merge
  window tests, rewritten

**Interfaces:**
- Produces:
  - `etkMerge` is appended, with `function TTyEditorTabs.OpenMerge(const APath: string): Integer`.
  - `function TTyMergeSession.ResolveAndStage(out AError: string): Boolean` writes the result and stages
    it, without committing.
  - `function TAppController.OpenMerge(const ASnapshot: TTyRepositorySnapshot; const APath: UTF8String;
    out AIndex: Integer; out AError: string): Boolean` calls `ConflictInputs`, then `BeginMerge`.
- Produces: `TTyMergeFrame` holding:
  - `MergeMemo`, the existing `TTyMergeView`, read-only;
  - `MergeResultMemo`, editable, with today's sync;
  - `AcceptButton`, captioned `Accept Result`.
- Source Control's Merge Changes files get `Open in Merge Editor` in their context menu; double-clicking
  such a file does the same. The tab caption is `<name> (Merge)`. After an accepted result, the tab closes
  on the next poll tick. `MergeWin` goes.

- [ ] **Step 1: Write the failing tests**
  - Unit: `ResolveAndStageStagesWithoutCommitting`. In a repository with a conflict, the file is staged
    afterwards and `HEAD` is unchanged.
  - Controller: `OpenMergeReadsTheThreeSides`.
  - Form, in a temporary repository with `core.autocrlf=false` and a conflict:
    - `AConflictOpensInAMergeTab`.
    - `AcceptingStagesTheResultAndClosesTheTab`.
    - `MergeHasNoPanelWindow`.
- [ ] **Step 2: Run; they fail.**
- [ ] **Step 3: Implement.** `MergeViewLivesInsideMergeWin` becomes `MergeViewLivesInsideTheMergeTab`.
  `MergeSelectionFollowsActivePage` goes; record it.
- [ ] **Step 4: Run the whole suite; green. Commit** `feat: resolve a conflict in a merge tab`.

---

### Task B4: Flow tabs: New Item and Export to Lazarus

**Files:**
- Create:
  - `src/ui/tyfpcode.ui.newitemflow.pas` and `.lfm`
  - `src/ui/tyfpcode.ui.exportflow.pas` and `.lfm`
  - `src/ui/tyfpcode.ui.creationplanview.pas`
- Delete: `src/ui/tyfpcode.ui.templateview.pas`
- Modify:
  - `src/app/tyfpcode.app.editortabs.pas`
  - `src/ui/tyfpcode.ui.layout.pas` (the page id `template` goes)
  - `ide/tyfpcode.mainform.pas`
  - `tools/gate.ps1` (`TemplateMemo` leaves the list)
- Test: `tests/unit/test_creationhelp_views.pas` (`TTemplateViewTests` rewritten for the plan view and the
  grouping) and `test_mainform_tabkinds.pas`, with the export tests moved from `test_mainform_views.pas`

**Interfaces:**
- Produces:
  - `etkFlow` is appended, with `function TTyEditorTabs.OpenFlow(const AId, ATitle: string): Integer`. The
    ids are `new-item` and `export-lazarus`.
  - `TTyCreationPlanView.Create(const ASurface: ITyTreeSurface)` with `Render(const APlan:
    TTyGenerationPlan)`. It gives a `Files` node with one child per target path; a conflicting path has a
    warning icon and its reason as a child. Then a `Then` node holds the post-actions. The texts are those
    `RenderPlan` writes today.
- Produces: `TTyNewItemFlowFrame` holding these controls:
  - `FlowSteps: TTySteps`, horizontal, with the steps `Template`, `Details` and `Preview`.
  - `TemplateGroups: TTyListGroupPanel`, which lists the templates grouped by category.
  - `InputsBox: TTyScrollBox`, with one `TTyLabel` and `TTyEdit` pair per input the selected manifest
    declares, filled with its default.
  - `TargetFolderEdit`, with a browse button that opens TyControls' folder dialog.
  - `PreviewTree: TTyTreeView`.
  - `BackButton`, and `NextButton`, whose caption becomes `Create` on Preview and which is disabled while
    the plan has a conflict.
- Behaviour:
  - Create calls `CommitCreationPlan` with a staging folder under the workspace's state directory. It runs
    the post-actions, and the tab closes on the next poll tick.
  - The flow opens from Welcome's `New from Template...`, from File › New Item..., and from the command
    `workbench.newitem`. A Command Center template row opens it with that template chosen.
- Produces: `TTyExportFlowFrame` with the steps `Review` and `Export`. It makes the calls
  `HandleExportPreviewClick` and `HandleExportCommitClick` make today, with the same arguments, and opens
  from File › Export as Lazarus Template....
- `TemplateWin` goes. `RenderSnippet` has no product caller and goes with its two tests; record them.

- [ ] **Step 1: Write the failing tests**
  - Unit: `ThePlanListsFilesThenActions`, `AConflictCarriesItsReason`, `TemplatesGroupByCategory`.
  - Form:
    - `NewItemOpensAFlowTab`.
    - `NextWaitsForATemplate`.
    - `CreatingWritesTheFilesAndClosesTheTab`, in a temporary target folder.
    - `AConflictingFileDisablesCreate`.
    - `ExportPreviewsThenWrites`, from the moved tests.
    - `TemplatesHaveNoPanelWindow`.
- [ ] **Step 2: Run; they fail.**
- [ ] **Step 3: Implement**; lower `ExpectedMemoCount` and `Test count`.
- [ ] **Step 4: Run the whole suite; green. Commit** `feat: create new items in a flow tab`.

---

### Task B5: The deploy flow

**Files:**
- Create: `src/ui/tyfpcode.ui.deployflow.pas` and `.lfm`
- Modify:
  - `src/app/tyfpcode.app.controller.pas`
  - `src/ui/tyfpcode.ui.layout.pas` (the page id `deploy` goes)
  - `ide/tyfpcode.mainform.pas`
- Test: `tests/unit/test_controller.pas` and `test_mainform_tabkinds.pas`; the deploy window tests are
  rewritten

**Interfaces:**
- Produces on `TAppController`:
  - The controller registers a `TTyLocalDeployProvider` at creation.
  - `function LastArtifact(const AProjectPath: string; out AArtifact: TTyArtifact): Boolean` returns that
    project's recorded build.
- Produces: `TTyDeployFlowFrame` (flow id `deploy`) with the steps `Target`, `Review` and `Deploy`:
  - **Target**: `TargetNameEdit`, and `DestinationEdit` with a browse button.
  - **Review**: a `TTyTreeView` of the artifact (project, primary output, outputs) and the destination.
    Without a recorded build of the startup project, it says so and Next is disabled.
  - **Deploy**: `DeployArtifact` runs with the hooks, and the outcome or its reason is shown.
- It opens from Run › Deploy... and the command `workbench.deploy`. `DeployWin`, `DeployTargetEdit` and
  `DeployTargetButton` go.

- [ ] **Step 1: Write the failing tests**
  - Controller: `TheLocalProviderIsRegistered`, `LastArtifactFollowsTheProjectsBuild`.
  - Form:
    - `DeployCopiesTheStartupBuildToTheFolder`, using the fake FPC from the test runner and a temporary
      destination.
    - `DeployWithoutABuildSaysSo`.
    - `DeployHasNoPanelWindow`.
- [ ] **Step 2: Run; they fail.**
- [ ] **Step 3: Implement**; rewrite `DeployPickerRoutesItsTarget` and the two placement tests through the
  flow.
- [ ] **Step 4: Run the whole suite; green. Commit** `feat: deploy the startup build from a flow tab`.

---

### Task B6: Tasks as a list with state

**Files:**
- Create: `src/ui/tyfpcode.ui.tasksframe.pas` and `.lfm`
- Modify:
  - `src/ui/tyfpcode.ui.tasksview.pas`
  - `src/app/tyfpcode.app.controller.pas`
  - `ide/tyfpcode.mainform.pas` (`TasksNameEdit`, its 13 buttons and `TasksMemo` go)
  - `tools/gate.ps1` (`TasksMemo` leaves the list)
- Test:
  - `tests/unit/test_terminal_view.pas` (`TTasksViewTests`, rewritten with the same count) and
    `test_controller.pas`
  - the task window tests in `test_mainform_views.pas` and `test_mainform_toolwindow.pas`, rewritten with
    the same count

**Interfaces:**
- Consumes: Task A1's list surface, and phase 3's tree surface.
- Produces on `TAppController`:
  - `function BindWorkspaceTasks(const AWorkspaceRoot: string; out AError: string): Boolean` binds
    `TaskSidecarPath(AWorkspaceRoot)` when the file exists and never shows a dialog. With no file it returns
    True and leaves no tasks. Its last error stays in `property TasksError: string`.
  - `BindTaskSidecar` keeps its dialog for its existing callers.
  - `function StopTask(const AName: string): Boolean` stops that task's run only.
- Produces:
  ```pascal
  type
    TTyTaskRow = record
      Task: TTyTask;
      Run: TTyTaskRun;        { nil when it has not run }
      Trusted, LastFound: Boolean;
      Last: TTyTaskHistoryEntry;
    end;
  ```
  - `TTyTasksView.Create(const AList: ITyListSurface; const ADetails: ITyTreeSurface)`.
  - `procedure RenderTasks(const ARows: array of TTyTaskRow)` gives one row per declared task. Its columns
    are the task's name, `StateText` (or `idle`), `LastResultText` and `ProvenanceText`. The icon follows
    the state:

    | State | Icon |
    | --- | --- |
    | running | `loader` |
    | ready | `circle-check` |
    | degraded | `triangle-alert` |
    | exit 0 | `check` |
    | other exit | `circle-x` |
    | idle | `circle` |

  - `function TaskNameForRow(ARow: TTyListRowId): string`.
  - Every existing `Render…` method now renders into `ADetails` with the same texts. A heading row becomes a
    root, and the rows indented under it become its children.
- Produces: `TTyTasksFrame` with:
  - `TasksList: TTyListView`, then a `TTySplitter`, then `TaskDetails: TTyTreeView`;
  - `TasksEmpty: TTyEmpty`, shown when no task is declared. Its description is `TasksError`, or `No tasks
    are defined. Add .tyfpcode\tasks.json to this folder to define them.`;
  - `TaskMenu: TTyPopupMenu` for a row: Run, Rerun, Stop, Trust, Preview, Definition, History and Output;
  - on the caption row, Run and Stop, and a More menu with Hooks, Tools, Groups and Reload Tasks.
- Selecting a row shows its definition in `TaskDetails`. The form calls `BindWorkspaceTasks` on adoption.

- [ ] **Step 1: Write the failing tests**
  - Controller:
    - `TheWorkspaceTasksFileIsBound`: a temporary root whose `.tyfpcode\tasks.json` defines `hello`.
    - `ABrokenTasksFileKeepsItsReasonWithoutADialog` (Review Focus 4): the recording dialogs double sees no
      message.
    - `NoTasksFileMeansNoTasks`.
    - `StopTaskStopsOnlyThatRun`.
  - View: `EachTaskIsARowWithItsState`, `StateChoosesTheIcon`.
  - Form:
    - `TasksIsAListWithDetails`: no `TasksMemo` and no `TasksNameEdit`.
    - `NoTasksShowsTheEmptyState` (Review Focus 4).
    - `RunFromTheMenuRunsTheSelectedTask`.
    - `SelectingATaskShowsItsDefinition`.
- [ ] **Step 2: Run; they fail.**
- [ ] **Step 3: Implement.**
  - Rewrite `TTasksViewTests` through `RenderedTexts(ARecorder): TStringArray`, which gives the tree's texts
    in add order.
  - Rewrite the window tests through `SelectTaskForTest(AName)` and the menu actions.
  - Lower `ExpectedMemoCount`.
- [ ] **Step 4: Run the whole suite; green. Commit** `feat: list tasks with their state`.

---

### Task B7: Recovery in Welcome and a notification

**Files:**
- Modify:
  - `src/app/tyfpcode.app.welcomepage.pas` and `src/app/tyfpcode.app.recovery.pas`
  - `src/ui/tyfpcode.ui.welcomeframe.pas`
  - `ide/tyfpcode.mainform.pas` (`RecoveryHost`, its three buttons and `RecoveryMemo` go)
  - `tools/gate.ps1` (`RecoveryMemo` leaves the list)
- Delete: `src/ui/tyfpcode.ui.recoveryview.pas`
- Test:
  - `tests/unit/test_recovery_view.pas`: its 7 tests are rewritten against the Welcome section and
    `RecoveryDeltaText`, keeping the count
  - `tests/unit/test_welcomepage.pas`
  - the 8 recovery tests in `test_mainform_session.pas`, rewritten with the same count

**Interfaces:**
- Produces:
  - `function RecoveryDeltaText(ALineDelta: Integer): string` in `tyfpcode.app.recovery`, with the
    view's texts for more, fewer and the same number of lines.
  - `TTyWelcomeFacts` gains, appended, `Recoverable: array of TTyWelcomeRecovery`, where
    `TTyWelcomeRecovery = record Path, Reason: string; end`.
  - `TTyWelcomeSections` gains, appended, `Recovery: string`.
  - `TTyWelcomeAction` gains, appended, `waRecover` and `waDiscardRecovery`, with the links
    `tyfpcode:recover/<n>` and `tyfpcode:discard-recovery/<n>`.
- The Welcome page:
  - When rows need action, a `Recover` section comes first in the left column. Each Document shows its
    name, its reason and its delta, with Recover and Discard links.
  - The Welcome tab opens at start when recovery is pending, whatever else is open.
- The notification is `FNotifications.Notify(ntDataLossRisk, 'Unsaved work can be recovered', '<n> files
  from an earlier session', 'recovery')`. Invoking it shows Welcome. Acknowledging it without acting keeps
  the journal, as Not Now did.

- [ ] **Step 1: Write the failing tests**
  - Unit: `TheRecoverySectionListsEachDocument`, `NoRecoverySectionWithoutWork`, `RecoveryLinksParse`.
  - Form: `AnOrphanedJournalShowsInWelcomeAndNotifies`, `NoRecoveryOverlayRemains`.
- [ ] **Step 2: Run; they fail.**
- [ ] **Step 3: Implement**, then rewrite the session tests through the Welcome links; lower
  `ExpectedMemoCount`.
- [ ] **Step 4: Run the whole suite; green. Commit** `feat: offer recovery in welcome and as a notification`.

---

### Task B8: Acceptance of part B

- [ ] **Step 1:** Check that the gate's list reads exactly `OutputMemo`, `ExplorerMemo`, `MergeMemo`,
  `MergeResultMemo`, `DesignMemo` and `MessageMemo`, and that `ExpectedMemoCount` is 6.
  - In `docs/status/current.md`, record rulings 1 to 8, the six views still rendering into `OutputMemo` for
    Stage 2 task 7, and the state of R8 and R10.
- [ ] **Step 2:** Measure window creation against `main`, as in Task A8. Advance `Patch`, and set
  `Test count`.
- [ ] **Step 3:** Run `tools\gate.ps1`, then a fresh whole-branch review, fixing each finding with a test
  seen failing first.
- [ ] **Step 4:** Write `docs/acceptance/workbench-shell-phase-4b.md`, then the customer's window check, in
  both themes:
  - API Explorer as a tab.
  - A conflict merged in its tab, then committed from Source Control.
  - New Item creating a unit, and Export to Lazarus.
  - Deploy to a scratch folder.
  - Tasks from a sample `tasks.json`, plus the empty state.
  - Recovery after killing the IDE with an edited file.
  - Help › Welcome.
- [ ] **Step 5: Commit** `docs: accept phase 4 of the workbench shell`, merge with `--no-ff` once the
  customer signs, and record in `current.md` that Stage 2 resumes.
