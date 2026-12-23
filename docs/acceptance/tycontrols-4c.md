# TyControls after 4.0.0-alpha1 (the pin moves, the last workarounds go) — acceptance record

**Version:** `0.9.413.0`; the branch has since moved to `0.9.414.0` (below). **Branch:** `feature/0.9-tycontrols-4-alpha`, stacked on
`feature/0.9-designer-real-forms`.
**Asked for:** by the customer on 2026-12-21: move TyControls to its latest `main`.
**Plan:** none of its own (ruling in `docs/status/current.md`); the work repeats part A of
[`2026-11-12-tyfpcode-tycontrols-4.md`](../plans/2026-11-12-tyfpcode-tycontrols-4.md).
**Gate:** not run for this branch; covered by the one at `031d958` (0.9.417.0). The full suite passed at git `5041bff`, 0.9.413.0: 3592 tests, 0 errors, 0
failures, on an interactive desktop.
**Window check:** passed with the one of 0.9.417.0. **Accepted** 2026-12-23 ([`stage-3.md`](stage-3.md)).

## What the move delivered

| Item | Outcome |
| --- | --- |
| The pin | `57f78e35` to `f472b1080`, 1362 commits: first to `0d791c741`, TyControls' `main` when the work began, then to `f472b1080` when TyControls pushed two more fixes the same night (#628, #629). The licence manifest was regenerated after each. All nine programs and the test program compiled without a change; the run-time package now also needs `Printer4Lazarus`, which comes with Lazarus. The first full run turned five tests red, the second two; each is below. |
| R21 | `TTyListViewSurface` sets a selection inside a batch at once. `EnterRunsTheSelectedCommand` and `TypingNarrowsTheCompletion` pass without the held selection, which TyControls had only checked by reading. |
| R22 | A toast shows while a popover is open and the popover stays open. `AToastShowsWhileTheQuickPickStaysOpen` replaces `AToastWaitsForTheQuickPickToClose`; red with the hold, green without. |
| R23 | Nothing to remove. |
| R24 | Merge is the change bar's `primary` action. `MergeIsDrawnAsTheRecommendedAction` checks the drawn ring; red with a plain Merge. |
| R25 | The Focus Activity Bar command no longer picks the strip's keyboard stop; `FocusActivityBarFromTheEditor` and `FocusActivityBarFromExplorerAfterASwitch` pass. |
| R26 | A press on the strip no longer takes the focus, so `AClickOnAStripIconFocusesItsWindow` and `AClickOnAnyStripIconLeavesTheStrip` turned red: the poll-tick move into the shown window ran only when the strip held the focus. It now follows every click on a window icon. Moving the guard alone turned `EscapeFromACommandCenterOpenedByTheGearReturnsToTheEditor` red, because a click on the gear left a pending move behind; a click counts only on a window icon. |
| R27, R28 | The Folders actions show on hover or focus, the refresh action is a `ghost` button and the band tints under the pointer; the `section` style is gone from both themes. `TheRefreshActionShowsOnTheHeaderBandUnderAHover` replaces `TheRefreshActionSitsOnTheHeaderBand`; red with the hover rule taken out. `ExplorerHoldsFoldersAndOutlineAsSections` had pinned `eavAlways` and was missed until the second full run. |
| R29 | Build output already appends at the end through `Lines`, the path TyControls made fast. `AppendingToALongOutputStaysFast` (new suite `TOutputSurfaceTests`) pins it. |
| R30 | The virtual tree surface makes its structural changes inside `TTyTreeView.BeginUpdate` and `EndUpdate`. `DroppingThousandsOfRowsTakesOneLayout` is new; `FourThousandProblemsRerenderInsideAPoll` had turned red at 656 ms. |
| R7 | `TTyRichEdit` is there; the Rich text tab kind still waits for content. |
| 4.0's title bar | An unset title height follows the theme, 32 px here, so `TheCommandCenterButtonSitsInTheTitleBar` turned red; the main form sets `TitleHeight = 35`. |

## Measurements

Debug build, 96 PPI, read through each test's own clock:
- Dropping 4780 of 4800 Problems rows: 1265 ms on the new pin without the batch, 0 to 31 ms with it.
- Rendering 4800 Problems rows after 400 more arrive, with a repaint: 656 ms without the batch, 172 to
  203 ms with it (the bound is 250 ms; at `57f78e35` it was under 250 ms too).

## Tests removed or renamed

- `TMainFormOverlaysTests.AToastWaitsForTheQuickPickToClose`, renamed `AToastShowsWhileTheQuickPickStaysOpen`
  and turned round.
- `TMainFormStructuredTests.TheRefreshActionSitsOnTheHeaderBand`, renamed
  `TheRefreshActionShowsOnTheHeaderBandUnderAHover` and turned round.

## Found while doing it

- `TSetAsideTests.ASecondSetAsideWhileTheFirstStillRunsTakesTheNextName` failed in its teardown in both
  full runs and once alone: the 182 MB running copy of the test program could not be deleted within the
  shared 2 s. The suite now gives it 30 s (ruling).
- The new pin tracks `languages/tyControls.Print.StrConsts.pot`, which the old pin's build only generated
  and which used to be deleted after a build; deleting it now changes the submodule. After a build, check
  `git -C deps/tycontrols status` instead.
- The main form's `TTyFormSurface` is deprecated in 4.0 and gives one compiler warning; it stays (ruling).
- TyControls #629 moves the focus into a tool window when its header is clicked; TyFPCode had no code of
  its own for that, so nothing went.

## The second move, and the performance work

On 2026-12-22 the customer asked for TyControls' latest `main` again, for some performance changes, and
for no gate. The pin went from `f472b1080` to `0e2f47580`, five commits: the clipboard while another
program holds it, the focus state (two), a combo box's tab stop, and a document. Nothing in TyFPCode had to change. The same
branch then took the performance work, 0.9.414.0; its record is
[`workbench-performance.md`](workbench-performance.md), with its own window check. One gate and one window
check, those of 0.9.417.0, cover both.

## Window check

To look at, in both themes:
1. Every view, against 0.9.412.0: anything drawn differently. 4.0 changed the window frame on Windows 10
   (no system frame; the outer 6 px resize the window), the ghost button's look in the built-in themes and
   a top-level form's size; check that the window keeps its size across a restart.
2. With the Command Center open, a toast (finish a build): the toast shows and the Command Center stays
   open with the focus in its query (R22).
3. With the focus in the editor, a click on each activity bar icon: the window shows with the focus
   inside; a click on the active icon collapses the side bar and returns to the editor (R26). Focus
   Activity Bar from Explorer, and Shift+Tab from Explorer's content back to the strip, land on Explorer's
   icon (R25).
4. The Folders header under the pointer: the band tints and the refresh action appears in the band's
   colour; off the header it goes; Tab onto the header shows it (R27, R28).
5. A file changed on disk under edits that do not overlap: Merge is drawn as the recommended action (R24).
6. Thirty open tabs, the pointer moved across the strip (R23).
7. A build of TyFPCode from the window: the output and the Problems tree keep up, and filtering Problems
   to errors and back is quick (R29, R30).
8. The Design tab of `ide/tyfpcode.mainform.pas` still draws the form.
