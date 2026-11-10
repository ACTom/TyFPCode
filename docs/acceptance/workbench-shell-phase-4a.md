# Workbench shell, phase 4 part A (the overlays) — acceptance record

**Version:** `0.9.396.0`. **Branch:** `feature/0.9-overlays`.
**Plan:** [`2026-11-09-tyfpcode-workbench-shell-phase-4.md`](../plans/2026-11-09-tyfpcode-workbench-shell-phase-4.md),
part A.
**Design:** [`2026-11-06-tyfpcode-workbench-shell-design.md`](../specs/2026-11-06-tyfpcode-workbench-shell-design.md),
"Overlays", "Status bar" and "Panel".
**Gate:** `tools/gate.ps1` passed at git `f19756f`, 0.9.396.0, 3308 tests, 0 errors, 0 failures.
**Window check:** passed by the customer on 2026-11-10. **Accepted** 2026-11-10.

## What part A promised, and what it delivered

| Plan task | Outcome |
| --- | --- |
| A1. The list surface, and completion as a list | `ITyListSurface` in `src/core`, drawn by `TTyListViewSurface`, with a recording double for tests. Completion is a `TTyListView` beside the caret, with an icon per kind, and it narrows as you type. The editor keeps focus while the list is open. The list opens above the caret when there is no room below. A double-clicked row is inserted on the poll tick and the editor gets focus back. An answer is shown only for the Document, version and line that asked. |
| A2. The quick pick and the Command Center in it | One `TTyPopover` with a `TTyEdit` query and a `TTyListView` serves Commands (Ctrl+Shift+P), Quick Open (Ctrl+P), the operations list and the keybindings list. The Command Center's own window and its three list-box surfaces are gone. Escape returns focus to the control the pick was opened from. A click on the title box that closed the pick does not reopen it (R11). |
| A3. The status bar | The `WorkspaceBar` and its nine selectors are gone. The build context, launch and toolchain items open their lists in the quick pick, and every list has a command; the problems item shows Problems, and the branch item shows Source Control. A `TTyActivityIndicator` spins on the operations item only while an operation runs. Clicks are routed through `PanelAtPos` because the bar has no panel-click event (R10). |
| A4. Inline rename and Refactor Preview | F2 opens a rename box in a popover at the identifier: Enter applies a rename that needs no review, and Shift+Enter opens Refactor Preview, a `TTyTreeView` of files and spans in a transient tool window in the panel, with Apply and Discard. A refused rename keeps the box and gives its reason. The caret and the top line stay where they were. `RenameMemo` and `RenameWin` are gone; the saved layout key is now `layout.shell.v3`. |
| A5. The bell and the notification list | A bell on the status bar with the active count opens a `TTyAdvancedListBox` in a popover. Active notifications come first, repeats show their count, an icon per kind, and acknowledged rows stay listed with a check icon (R13). Invoking a row or Clear acknowledges. |
| A6. The external-change bar | A `TTyAlert` above the editor with Reload, Keep Mine and Merge buttons (R15) reports a file changed or deleted on disk. A clean Document asks before it reloads (ruling 7). Merge is a line-aligned three-way merge that conflicts rather than guesses, and names the conflicting line in your text. Keep Mine on a deleted file writes it back on the next save. The reconcile view and `ReconcileMemo` are gone. |
| A7. The terminal | The workbench chords (Ctrl+Shift+P, Ctrl+P, Ctrl+B and the rest of `TerminalPassesShortcut`) pass through the terminal, and every other key stays with the shell. The terminal is told it runs behind ConPTY, with the Windows build number, and takes its colours from the theme. The legacy terminal view, `TerminalMemo` and `TerminalInput` are gone. |
| A8. Acceptance | This record. |

Two TyControls controls are new to the product: `TTyAdvancedListBox` and `TTyActivityIndicator`.
`TTyComboBox` and `TTyListBox` left with the selectors and the Command Center; part B gives them a place
again. Seven requests were filed: R10 to R16 in [`tycontrols-requests.md`](../tycontrols-requests.md).

## Measurements

- Window creation, median of seven runs of `SideBarsExistWithVscodePlacement`, alternating the two
  binaries: `main` (`25ae25a`) 0.848 s, this branch (`87b04d3`) 0.860 s, +1.4 %. The process's wall time
  was 1523 ms against 1565 ms, +2.8 %.
- The suite went from 3162 tests to 3308: 19 removed (below) and 165 added.

## Tests removed

Deleted with their views (ruling 8), 11:

- `TReconcileViewTests`: `CancelledReconciliationRendersItsIdleLine`,
  `MergedResultRendersBaseLocalRemoteWithoutMarkers`, `OverlappingEditRendersTheM17ConflictShape`.
- `TTerminalViewTests`: `RenderBracketsEveryUpdate`, `RenderCapsRowsAtTheViewLimit`,
  `RenderEndsWithThePromptPrefix`, `RenderFromARealSessionTranscript`, `RenderOfAClosedSessionNamesItsLabel`,
  `RenderSplitsNewlineSeparatedTranscriptIntoRows`, `RenderStripsCarriageReturnsFromEveryRow`,
  `RowsAreReadableWithoutASurface`.

Rewritten under a new name for the control that replaced the old one, 8:

- `TMainFormStartCenterTests.TheStartupComboListsGroupTargetsWithTheFirstSelected` →
  `TheLaunchListShowsGroupTargetsWithTheFirstSelected`;
  `TheToolchainComboNamesTheBoundIdWhileOneChoiceStaysInspectable` →
  `TheToolchainListNamesTheBoundIdWhileOneChoiceStaysInspectable` (A3).
- `TMainFormShellTests.SearchIsOnTheLeftAndRefactorPreviewInThePanel` →
  `SearchIsOnTheLeftAndRefactorPreviewIsTransient`;
  `TMainFormToolWindowTests.RenameMemoLivesInsideRenameWin` → `TheRenameBoxIsAFrameInAPopover`;
  `RenameSelectionStaysAddressable` → `RefactorPreviewLeavesTheDefaultLayout` (A4).
- `TMainFormNotificationsTests.TheOverlayListsThePostedNotification`, `InvokingAcknowledgesThroughTheButton`
  and `DismissingKeepsTheNotificationAlive`: the suite was rewritten for the bell, starting with
  `TheBellOpensTheNotificationList`, `InvokingARowAcknowledgesIt` and `ClearAcknowledgesEveryActiveRow` (A5).

## Found while doing it

- **F140, open.** Whole-suite runs still leave an empty `fpctestN.tmp` in `tests/fixtures/lpi`; no suite
  run alone does. The branch adds no test that opens a fixture project in place: its new tests open
  copies in `%TEMP%`, and so does the one shell test that did not. `main` has 51 such calls in four files and
  the branch 50 in three. So the litter is inherited. A whole-suite run of `main` was not made to confirm it.
- **A toast takes activation (R16).** `TTyNotification` shows its window with `SW_SHOWNORMAL`, so a build
  or run toast became the active form and closed an open quick pick, rename box or bell list. Toasts
  existed on `main` (`9bbe4a4`). They are now held while a popover is showing and posted when it closes.
  Outside a popover a toast still takes the keyboard from the editor or the terminal until you click back;
  that waits on R16.
- An A6 flake, `MergeAppliesBothSidesAndSaves`, was a real defect. After the product's own save of the same
  size, the watcher reused bytes it had cached under an unchanged stamp. It now re-reads when the
  Document's base bytes change, and the tests restore the file time instead of racing the clock.
- Two known timing flakes struck in full runs and passed alone:
  - `TMainFormCommandCenterTests.ProjectUnitFiltersThroughTheProject`, in teardown (F140).
  - `TBuildRunIntegrationTests.SpewFixtureLeavesAFilledPipeAfterOneBoundedPoll`.

## Review

Each task had its own review, with fix rounds. A fresh reviewer then read the whole branch and answered
"with fixes". One critical and ten important findings were fixed, each with a test seen failing first and a
mutation that turns it red. A scoped re-review found all eleven addressed.

- **Critical: Merge could silently undo one side's edit.** The reconciler paired line i of the base, your
  text and the disk's text. After an insertion or deletion on either side, a merge it called clean dropped
  an edit, and Merge then saved the result. It is now a line-aligned three-way merge, a Myers diff of each
  side against the base. A side with more than 1000 changed lines is a conflict, never a guess.
- Closing a popover always sent focus to the code editor, so keys typed after Escape from the terminal went
  into the source file. Focus now returns to where the popover was opened from, unless a click moved it.
- A double-clicked completion row left nothing focused, a regression from `main`. The test that the editor
  keeps focus while the list is open could not fail, because its form was never shown.
- Rename, Merge and Reload put the caret back on line 1.
- The completion list was cut off near the bottom of the editor.
- A completion answer could show in another tab, because every freshly opened Document is at version 0.
- Ctrl+Space in the Search box opened the list at the editor's caret and took over Enter and the arrows.
- The caret handler could reach a released controller during shutdown.
- New refusal texts were constants, not resource strings.
- `SaveOverwritingExternalChanges` had started writing an unmodified Document, which Source Control's merge
  also calls. Keep Mine on a deleted file now has its own method.
- A toast closed an open popover (R16, above).

The minor findings are deferred and listed in the final report to the customer.

## Decisions taken while building

- The operations and keybindings lists are built as pick items in their own units, with the row texts the
  window tests already asserted. The keybindings list has no way in until keys go through the registry
  (ruling 5).
- In the terminal the form acts only on the chords `TerminalPassesShortcut` passes; F12, Ctrl+F4 and the
  completion chords stay with the shell.
- An acknowledged notification shows a check icon rather than a dimmed row, until R13.
- Merge: two neighbouring changes from the two sides both apply. An insertion at or inside the other
  side's change, or two insertions at one point, is a conflict, as in diff3. A conflict's line is counted
  in your text, the one in the editor.
- A closed popover never gives focus back to the title-bar Command Center button; the editor is the
  fallback.
- Left out of part A:
  - Completion and F2 in the second and third split editors, and those editors keeping their caret after
    a rename, merge or reload. The design's non-goals keep the split views as they are.
  - Undo of a rename, merge or reload, which would mean applying them as edits in the editor; the window
    check looks at what Ctrl+Z does.

## Window check

Passed by the customer on 2026-11-10, in both themes:

- [x] Ctrl+Shift+P and Ctrl+P, driven from the keyboard alone; a click outside onto another control leaves
  that control focused; Escape returns to where the pick was opened from.
- [x] Each status item's list, and the spinner during a build.
- [x] Completion that narrows while you type; near the bottom of the editor it opens above the caret; a
  double-clicked row is inserted and you can keep typing.
- [x] F2 with Enter, and F2 with Shift+Enter then Apply, from the keyboard and from the menu. The caret
  stays on its line. Note what Ctrl+Z does afterwards.
- [x] The bell after a failed build: its glyph, the count, and a row that is invoked or cleared.
- [x] A file changed in another editor, clean and modified, and a file deleted: the bar's layout, Reload,
  Keep Mine and Merge, and the caret staying where it was.
- [x] Ctrl+Shift+P from the terminal while `ping -t` runs, Escape back to the terminal, and Ctrl+C stopping
  it. Ctrl+Shift+J and Ctrl+Tab from the terminal.
- [x] A build toast while the quick pick is open: the pick stays open and the toast appears after Escape.
  Without a popover, note whether the keyboard stays in the editor (R16).
