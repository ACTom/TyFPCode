# TyControls 4.0, part B (the sections and the gear) — acceptance record

**Version:** `0.9.402.0`. **Branch:** `feature/0.9-tycontrols-4-sections`, cut from `main` at
`1cd5892`.
**Plan:** [`2026-11-12-tyfpcode-tycontrols-4.md`](../plans/2026-11-12-tyfpcode-tycontrols-4.md), part B.
**Design:** [`2026-11-06-tyfpcode-workbench-shell-design.md`](../specs/2026-11-06-tyfpcode-workbench-shell-design.md),
"Activity bar and side bars".
**Gate:** `tools/gate.ps1` passed at git `b8e8347`, 0.9.402.0, 3451 tests, 0 errors, 0 failures, on its
third run; the two before it are under "Found while doing it".
**Window check:** passed by the customer on 2026-12-14. **Accepted** 2026-12-14.

## What part B promised, and what it delivered

| Plan task | Outcome |
| --- | --- |
| B1. Explorer holds Folders and Outline (R3) | The Explorer tool window holds a new designer-authored frame, `TTyExplorerSectionsFrame`: a `TTyAccordion` with two `TTyExPanel` sections, Folders (its refresh button in the header's `TTyExPanelActions`) and Outline, both `embedded`, both reachable by Tab. The `OutlineWin` tool window is gone. The sections' weights and collapsed states are saved with the tool-window layout, restored after it and reset with it. A layout saved before this still loads: the other windows keep their places, and one that had Outline active opens Explorer. |
| B2. The gear at the foot of the activity bar (R5) | The left bar has a Manage command item whose `TTyPopupMenu` holds Command Center and Settings, and its `TabStop` is on: Tab from the title bar reaches the strip, the arrow keys, Home and End walk it, Enter switches a window or opens the gear's menu. |
| B3. Acceptance | This record. |

Beyond the plan, by rulings recorded in `docs/status/current.md`:
- The Command Center gained `Outline`, which shows Explorer and expands the Outline section. Nothing in the
  product ever revealed the old Outline window.
- The Command Center gained `Focus Activity Bar`, the keyboard route from the editor to the strip.
- A mouse click on a strip icon moves the focus into the window it shows, or to the editor when it
  collapses the side bar (R26).
- Ctrl+Shift+E expands a collapsed Folders section before it focuses the tree.

## Tests removed

Each pinned the old window and was replaced by a test of the section:
- `TMainFormStartCenterTests.TheOutlineIsItsOwnPanelBelowTheProjectExplorer`, by
  `TheOutlineIsASectionOfExplorer`.
- `TMainFormToolWindowTests.OutlineTreeLivesInsideOutlineWin`, by `OutlineTreeLivesInsideTheOutlineSection`.

Twenty-one new tests cover the sections, their persistence, old layouts, the gear, the strip's keyboard and
the focus after a click.

## Found while doing it

- **R25**, filed: the tool window bar keeps a stale keyboard stop when the focus returns to it from its own
  content, because the windows are its children and the LCL does not call its `DoEnter`. Focus Activity Bar
  corrects the stop itself; Shift+Tab back to the strip has no workaround.
- **R26**, filed: the bar's `TabStop` also makes a mouse press on the strip take the focus and keep it. The
  form moves the focus on the next poll tick.
- Both product themes write their own `TyExPanel` rule, which hides the library's `embedded` look; each now
  repeats the library's rules for it. Recorded in `docs/status/current.md`.
- Ctrl+Shift+E focused the files tree while its section was collapsed, so the keys went to a tree nobody
  could see. Found by the whole-branch review, fixed with `CtrlShiftEExpandsCollapsedFolders`.
- The editor scrollbars branch of another session sat unmerged on `main`'s tip when part B was due to
  start. Its gate passed at `48e0dcc` and it merged first, on the customer's instruction; part B was cut
  from the result.
- The gate failed twice before it passed, each time on a machine other sessions were loading: several
  TyControls worktrees were compiling and running their own test programs. The first run lost
  `AStatusPressThatClosesItsListDoesNotReopenIt`, whose cursor was moved 137 pixels after the test had
  placed it, and `TToolchainTests.QuotedPathEntryIsDiscoveredWhenEnvironmentIsUnset`, whose probe took 6.2 s
  against its 5 s budget. The second lost `TToolchainTests.EmptyPathEntrySearchesCurrentDirectory` at
  4.99 s; alone it takes 1.5 s. Each passed alone three times out of three, and the third run, with no
  other build on the machine, passed. Recorded under F142.
- F140 struck twice in full-suite runs: a teardown that could not remove the command center's temporary
  directory. Each test passed alone. The untracked `fpctest*.tmp` files in `tests/fixtures/lpi` have grown
  from about 40 to 66.

## Review

B1 was approved as it came. B2's review and the whole-branch review on the most capable model both asked
for fixes: the collapsed Folders focus, the focus left on the strip after a click, and thin evidence for
the gear's keyboard reach. A fix round made them, with four smaller ones, and its re-review approved it.
That re-review asked what a click does on a window the focus map does not know; the manager refuses to
move a panel window to a side bar, so no such window can reach the strip today, and
`AClickOnAnyStripIconLeavesTheStrip` now clicks every icon so a side window added later without a focus
target fails the suite. One edge stays as it is: with the Command Center open, a click on a strip icon
closes it and the focus returns to the editor, not into the window clicked.

## Window check

To look at, in both themes:
1. Explorer: the Folders and Outline sections, their headers and chevrons, the refresh button appearing on
   hover or focus, no border or seam around the sections. Collapse each; drag the boundary between them.
2. Restart: the sections come back as they were left. View > Reset Layout brings both back open.
3. Open a project: Outline fills and a double click moves the caret, as before.
4. The gear at the foot of the activity bar: its menu opens beside it; Command Center and Settings work,
   and the Command Center opened from it stays open.
5. Keyboard: Tab from the title bar to the strip; arrows, Home and End along it; the focus ring on the
   focused icon; Enter on an icon and on the gear; Command Center > Focus Activity Bar from the editor;
   Command Center > Outline.
6. Mouse: with the caret in the editor, click another icon on the strip, then type: the keys go to that
   window. Click the active icon to collapse the side bar: the keys go to the editor.
7. Section headers by keyboard: Tab to a header, Space or Enter toggles, Left collapses, Right expands.
8. Opening `src/ui/tyfpcode.ui.explorersectionsframe.pas` in the Lazarus designer: the frame loads and
   saving it changes nothing but, at most, the order of properties.

## After acceptance

On 2026-12-14, after the merge, the customer found two defects in the window. Both are fixed on
`fix/0.9-explorer-section-header`, cut from `main` at `c3ef38f`, as `0.9.403.0`.

- **F144.** After a switch to a file that has no outline, such as a `.lpr`, the Outline kept the previous
  file's symbols. The controller had no branch for an empty answer, did not empty the outline on a switch,
  and took a late answer for another file as the current one. Fixed in `TAppController`: a switch empties
  the outline at once, an empty answer empties it, and an answer counts only for the last request. Three
  tests in `TControllerTests`, each red under its own mutation.
- **F145.** The Folders refresh action came up slowly and on a block of the wrong colour. Both causes are
  in TyControls: a hover into or out of a section header lays out and repaints the whole section (R27),
  and a transparent button in the header's action area fills with the panel's body colour, not the band's
  (R28). Worked around until the pin has them: the action always shows, section headers no longer tint
  under the pointer, and the button takes the style class `section`. One test,
  `TheRefreshActionSitsOnTheHeaderBand`, red under six mutations.

This changes item 1 of the window check above: the refresh button is always there, and a header keeps its
colour under the pointer.

**Gate:** `tools/gate.ps1` passed at git `af3a29f`, 0.9.403.0, 3455 tests, 0 errors, 0 failures, on its
second run. The first ran while the remote desktop session was disconnected, so the cursor read 0,0 and
seven tests that need it failed: `AClickOnAnyStripIconLeavesTheStrip` and six of `TMainFormOverlaysTests`
on `the cursor is over ...`. No other test failed, the run stopped at the suite, and the second, with the session connected,
passed. The untracked `fpctest*.tmp` files in `tests/fixtures/lpi` now number 69 (F140).

**Window check:** passed by the customer on 2026-12-14, who accepted the two changes above. **Accepted**
2026-12-14. Looked at, in both themes:
1. Explorer: the refresh button sits on the Folders header all the time, on the header's own colour, and
   answers the pointer at once; neither header changes colour under the pointer.
2. With a unit that has symbols open, switch to a `.lpr` and back: the Outline and the breadcrumb follow
   the active file, and the Outline is empty for the `.lpr`.
