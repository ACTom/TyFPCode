# TyControls 4.0, part A (the pin and the workarounds) — acceptance record

**Version:** `0.9.400.0`. **Branch:** `feature/0.9-tycontrols-4`.
**Plan:** [`2026-11-12-tyfpcode-tycontrols-4.md`](../plans/2026-11-12-tyfpcode-tycontrols-4.md), part A.
**Design:** [`2026-11-06-tyfpcode-workbench-shell-design.md`](../specs/2026-11-06-tyfpcode-workbench-shell-design.md),
"Activity bar and side bars", "Editor area", "Status bar", "Overlays", "Look" and "Constraints".
**Gate:** `tools/gate.ps1` passed at git `826255b`, 0.9.400.0, 3427 tests, 0 errors, 0 failures, on its
first run, on an interactive desktop.
**Window check:** passed by the customer on 2026-11-12. **Accepted** 2026-11-12.

## What part A promised, and what it delivered

| Plan task | Outcome |
| --- | --- |
| A1. Move the pin | TyControls moved from `34903c0b` to `57f78e35`; all nine programs compiled against it unchanged. The licence manifest was regenerated. Release builds `tycontrols` at `-O2`, closing F129. The requests document keeps only what TyControls has not delivered. Two tests turned red; one exposed R21 (below), the other had clicked a disabled row. |
| A2. Frames are `TTyFrame` (R19) | All 18 frames descend from `TTyFrame`; their `ITyThemedBackground` copies are gone. `EveryFrameIsATyFrame` pins it, by class and for every frame the open window owns. |
| A3. Icons take their row's ink (R20) | `TTyThemedLucideImageList` is gone; the surfaces use a plain `TTyLucideImageList` with `GlyphColor` at `TyGlyphColorDefault`. `ADarkTreeDrawsItsIconInItsTextColour` checks the drawn pixels. |
| A4. The status bar (R10, R14) | Clicks arrive through `OnPanelClick`, positions come from `PanelRect`, the operations spinner is its panel's `Control`, and the bell draws with `PanelTextStyle` and `DrawPanelText`. The copied padding and the `CurrentStyle` subclass are gone. |
| A5. Popovers know their opener (R11, R12) | Each popover's `Target` is whatever opened it; the six press flags and the title box's mouse handlers are gone. The focus hand-back after a list click is gone. A list a status item opens takes the status bar as its `Target` whichever path opened it, so its item closes it. R16 could not go: see R22. |
| A6. Rows say what they are (R9, R13, R17) | A done notification is dimmed with `ItemEnabled` and keeps its icon; the active project is bold instead of ending in ` (active)`; a right press selects the task under it. |
| A7. Tabs, the change bar and toasts (R4, R15, R8) | The document strip shows unsaved, preview, the full path and changed-on-disk through `OnGetTabState`, read from a cache rebuilt where the captions are; middle click closes through the save prompt. The change bar's choices are `TTyAlert` actions bound by `Tag`, and `Reload from Disk`, `Keep Mine` and `Merge Changes from Disk` are Command Center commands, the first retitled `Discard and Reload from Disk` while there are edits. Toasts stay inside the window, above the status bar. |
| A8. Acceptance | This record. |

## Measurements

- The document strip with 30 Code tabs, Debug build, 96 PPI: 100 repaints take about 60 s with or without
  the `OnGetTabState` handler, so one repaint takes about half a second; 30 000 calls of the handler take
  161.00 ms against 164.21 ms without it. The handler costs nothing measurable; the strip's own layout does,
  and that is R23. Review Focus 7 therefore **fails**, on R23. Release was not measured.

## Tests removed

Each was replaced by a test of the library's behaviour in the window:
- `TAdvancedListBoxSurfaceTests.ADisabledRowShowsTheDoneIcon`, by `ADisabledRowKeepsItsIconAndIsDimmed`.
- `TEditorTabsTests.TheCaptionMarksAnUnsavedTab`, by `ACodeTabIsCalledByItsFileName`.
- `TMainFormEditorTabsTests.AnUnsavedTabShowsTheDot`, by `AModifiedTabShowsTheDotNotAMark`.

## Found while doing it

- **R21**, filed: a selection set between `BeginUpdate` and `EndUpdate` on a `TTyListView` is lost. The
  Command Center ran nothing on Enter after a query narrowed it, and completion lost its selection the same
  way. `TTyListViewSurface` applies such a selection when the batch ends.
- **R22**, filed: showing a toast still activates its window (`TyShowPassive` shows with
  `SW_SHOWNORMAL`), so an open popover closes. TyControls had closed R16 on the focus coming back. The
  held toasts stay.
- **R23**, filed: the tab strip lays itself out once per tab on every paint.
- **R24**, filed: `TTyAlert`'s actions have no per-action style, so Merge lost its `primary` look.
- **F143**, open: while a tab is dragged, the poll snaps the strip back to its old order every tick. Found
  by reading.
- A plain `lazbuild` reads the machine's default Lazarus configuration, whose `tycontrols` is the
  developer's TyControls checkout, not the pin, and both build into the same package directory. One
  diagnosis was misled by it. Every build in this plan passes `--pcp=build/lazarus-config`; `CLAUDE.md`
  records the trap.
- The licence manifest was generated before the pin was committed, and the generator reads the pin from
  `HEAD`, so it still named `34903c0b` until the final review caught it. `CLAUDE.md` and the plan now say to
  commit the pin first.
- The popover tests move the real cursor, because TyControls judges a press on `Target` by the pointer's
  position. The remote desktop session disconnected during the work and the cursor then reads 0,0, so the
  suite and the gate need an interactive desktop; so does every double-click test, because LCL's Win32
  widgetset reads `GetCursorPos` to recognise a double click. `CLAUDE.md` records it.

## Review

Each task was reviewed for spec compliance and quality by a fresh reviewer. A2, A3, A4 and A6 were
approved as they came; A7 was approved and a fix round still made six changes it suggested. A5's review
asked for two fixes, both made and re-reviewed:
1. A status list opened by a command reopened when its own status item was clicked: such a list now takes
   the status bar as its `Target` (`AStatusPressClosesTheListItsCommandOpened`, red before).
2. The click-away assertions for the notifications list and the lists opened from the status bar had been
   lost: restored, and proven by pointing the `Target` at the status bar's parent.

The whole branch was reviewed on the most capable model at `434eab0`: ready to merge with fixes. Its one
Important finding was the licence manifest; it and four minor ones are fixed (`e392421` to `70d6d1f`).

## Decisions taken while building

The plan's six rulings and the one added during the work are in `docs/status/current.md`. Ruling 2 was
corrected on the way: the product does have preview tabs.

## Window check

To look at, in both themes:
1. Every view: no white corners, no black icons, no seam between a frame and its tool window. A selected
   tree row's icon.
2. The Command Center box, each clickable status item, the spinner and the bell: the second click closes
   their popover and it stays closed; a click elsewhere closes it.
3. A modified tab shows the dot, which turns into the close glyph under the pointer; a preview tab after
   F12 is drawn as a preview; the hint names the full path; a tab changed on disk takes the warning ink
   (its contrast in the light theme); middle click on a modified tab asks first.
4. The change bar's Merge, Reload and Keep Mine; the same three in the Command Center by keyboard.
5. A toast while the window is not maximised: inside it, above the status bar.
6. The status bar's spinner and the operations text while a build runs, at 100% and at 150%.
7. Thirty open tabs: hovering across the strip (R23). Dragging a tab (F143).
8. A popover open while another application is clicked: if it stays open, it is filed as R25.
9. Opening one of the frames in the Lazarus designer: it loads as a `TTyFrame` descendant.
