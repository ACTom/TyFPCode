# TyControls 4.0 — the pin moves, the workarounds go, the sections arrive — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or
> superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for
> tracking.

**Goal:** TyFPCode builds against TyControls `main` at `57f78e35`, which delivers every request TyFPCode had
filed except R7. Each workaround the shell carries for a request is replaced by what TyControls now offers,
and the views those requests unlocked are built: Explorer holds Folders and Outline as sections, and the
activity bar has its gear.

**Architecture:** Nothing in the application's structure changes. The submodule pin moves, and each task
removes one workaround in the unit that owns it, with the tests that pinned the workaround rewritten to pin
the library's behaviour in our window instead. Part B adds one container, `TTyAccordion`, inside the Explorer
tool window, and command items on the left `TTyToolWindowBar`.

**Tech Stack:** FPC 3.2.2, Lazarus 4.4, LCL, FPCUnit, and TyControls at `57f78e35` (package version 3.99).
New to TyFPCode in this plan: `TTyFrame`, `TTyAccordion`, `TTyExPanel`, `TTyExPanelActions`, `TTyAlert`'s
`Actions`, `TTyStatusPanel.Control`, `TTyToolWindowBar.Commands`, `TTyTabState`, `TTyNotification.HostForm`
and `TTyAdvancedListBox.ItemEnabled`.

**Spec:** [`2026-11-06-tyfpcode-workbench-shell-design.md`](../specs/2026-11-06-tyfpcode-workbench-shell-design.md),
in these sections: "Activity bar and side bars", "Editor area", "Status bar", "Overlays", "Look",
"Constraints". The requests themselves are in [`tycontrols-requests.md`](../tycontrols-requests.md) as of
`be29aeb`. TyControls' account of what it delivered and where it narrowed a request is
`D:\Projects\ty-controls\docs\superpowers\reports\2026-11-12-tyfpcode-requests.md`; the parts that bind
this plan are copied into the tasks below.

## Two merges

Each part has its own branch, gate, window check and `--no-ff` merge:
- **Part A, the pin and the workarounds**, on `feature/0.9-tycontrols-4`. It changes how the window looks
  in many places at once (icon ink, container colours, popover clicks), so it is checked in the window
  before anything new is built on it.
- **Part B, the sections and the gear**, on `feature/0.9-tycontrols-4-sections`, cut from `main` after A
  merges.

## Rulings this plan makes

All of them go to `docs/status/current.md` in the format `CLAUDE.md` gives.

1. **R15's actions take no keyboard focus, so each gets a command.** The change bar's three sibling
   `TTyButton`s become `ChangeAlert.Actions`, and the Command Center gains `Reload from Disk`,
   `Keep Mine` and `Merge Changes from Disk`, each available only while the active Code tab's bar offers
   it. The design's anti-goal (no feature lost to the keyboard) outranks keeping focusable buttons, and the
   project's goal prefers the library's own feature — cost if wrong: the buttons come back as siblings.
2. **R4: unsaved, preview, the path hint and changed-on-disk are used.** The product has no pinned tabs
   yet; `Pinned` waits for the work that adds them. (This plan first said it had no preview tabs either; it
   has: a definition jump opens one, as `TTyEditorTab.Preview`.) Middle click closes a tab on both strips
   (the library's default), through the same veto as the close glyph — cost if wrong: one property set to
   `False`.
3. **R11: the popover's `Target` is whatever opened it.** The title box opens the Command Center; a status
   item opens its list; the bell opens notifications. Each open sets `Target` before showing, so a press on
   the opener is not an outside click, and every toggle is `if Showing then Hide else open`. The library
   judges the press by the pointer's position, so the tests that reproduce the message order put the cursor
   over the opener with `SetCursorPos` and restore it — cost if wrong: a toggle that reopens, which the same
   tests catch.
4. **F129 closes with the pin.** The unit that broke `-O2` went out of TyControls with AdvanceChart, which
   TyFPCode never used. Release builds `tycontrols` at `-O2` like every other package; the gate's Release
   build is the proof — cost if wrong: Release falls back to `-O1` for `tycontrols` again.
5. **R6 needs nothing now.** TyControls declined a row source on `TTyPropertyGrid` and completed
   `TTyValueListEditor` instead; Stage 3's Object Inspector is built on it — cost if wrong: Stage 3 files a
   new request.
6. **Explorer keeps its name and window.** Part B moves Outline into the Explorer tool window as a second
   section; the `OutlineWin` tool window goes. A saved tool-window layout that still names `OutlineWin`
   loads without it — cost if wrong: one window position lost once, on the first launch after B.

## Global Constraints

- Never edit `deps/` in place (CD-2). The pin is the submodule commit; after moving it, run
  `tools\generate-license-manifest.ps1`.
- Every workaround that goes takes its tests' assertions with it only where the assertion pinned the
  workaround's mechanism; an assertion about what the user sees stays and must pass on the library's
  behaviour.
- Mutation-prove each new or rewritten test: remove the new library call, watch the test fail, restore with
  `git checkout`.
- Every user-visible string added is a `resourcestring` (spec 32.15); designer captions live in `.lfm`.
- Units keep `{$mode objfpc}{$H+}` on line 3; Pascal has no comments; commit messages are single-line
  lowercase Conventional Commits with no trailer.
- `docs/status/current.md`'s `Test count:` is a floor the gate enforces: lower it in the same commit as a
  task that removes tests, and record which tests went and why.
- One `build: advance the patch version for <name>` commit per part, before its gate.
- Revert catalog churn after every build: `git checkout -- languages` and
  `git clean -fq -- "languages/*.pot"`.

## Review Focus

1. **The dark theme everywhere.** Container colours (R18's root fix), icon ink (R20) and frame backgrounds
   (R19) all change at once. Every view in both themes must look as it did in the 2026-11-11 window check
   or better: no white corners, no black icons, no seam between a frame and its tool window.
2. **A press on an opener while its popover shows.** The Command Center box, each clickable status item and
   the bell must close their popover on the second click and keep it closed, by mouse and by the test's
   message order.
3. **A modified Document's tab** shows the library's dot, not `UnsavedMark` in the caption, and middle click
   on it asks before discarding, exactly as the close glyph does.
4. **Keyboard users** keep every change-bar action (through the Command Center) and reach the gear (part B)
   by Tab and the arrow keys.
5. **Saved layouts from before** (tool windows naming `OutlineWin`, no section layout) load without error and
   without losing the other windows' places.
6. **Clicking another application while a popover shows.** TyControls reports that the LCL sends no
   deactivation then, so `CloseOnClickOutside` leaves the popover open; VS Code closes its quick pick when
   the window loses focus. The window check looks at it, and if the popover stays, it is filed under the next free number before
   any workaround.
7. **Many tabs.** `OnGetTabState` is called on every measure, paint and hit test, quadratic in the tab count
   (about 900 calls for 30 tabs, by TyControls' count). With 30 Code tabs open, hovering across the strip
   must not lag; A7 measures it.

---

# Part A — the pin and the workarounds

### Task A1: Move the pin

**Files:**
- Modify: `deps/tycontrols` (submodule commit `57f78e35`), `docs/licenses/` (regenerated), the ten `.lpi`
  files (the Release optimisation target), `docs/tycontrols-requests.md`, `docs/status/current.md`
- Test: whichever existing tests the library's behaviour changes turn red

- [ ] **Step 1:** Move the submodule to `57f78e35` and commit `build: move the tycontrols pin to 57f78e35`.
  Then run `tools\generate-license-manifest.ps1`, which reads the pin from `HEAD`, and commit the manifest.
- [ ] **Step 2:** Run `tools\test.ps1`. For each red test, decide whether the library changed a behaviour
  the test pinned on purpose (rewrite the assertion to the new behaviour and say so in the commit) or
  exposed a defect in TyFPCode (fix the product). The known behaviour changes: `GlyphColor` defaults to
  `TyGlyphColorDefault`; middle click closes a tab; themed containers set their LCL `Color` at runtime;
  `TTyCheckListBox` dims rows whose `ItemEnabled` is off.
- [ ] **Step 3:** In every `.lpi`, change `Targets="-#project,-tycontrols,*"` to `Targets="-#project,*"`
  for `TyFPCodePackageOptimize` (ruling 4). Run `tools\build.ps1 -BuildMode Release`; expected: all nine
  programs link. Commit `build: optimise tycontrols in release like every package`.
- [ ] **Step 4:** Delete from `docs/tycontrols-requests.md` every request the pin delivers (R3, R4, R5, R6,
  R8, R10, R11, R13, R14, R15, R18, R19, R20) and the compiler-defect section; R7 stays. Update the
  "checked against" line to `main` at `57f78e35` on 2026-11-12. In `docs/status/current.md`, replace the
  workarounds paragraph with one that names the pin, lists each remaining workaround with the task that
  removes it, records rulings 1–6, and marks F129 **Fixed**. Commit `docs: record the requests the new pin
  delivers`.

### Task A2: Frames are `TTyFrame` (R19)

**Files:** the 18 frame units in `src/ui` (`grep -l "class(TFrame, ITyThemedBackground)" src/ui/*.pas`)
and their `.lfm`.

- [ ] Each frame becomes `class(TTyFrame)`; its `ITyThemedBackground` declaration and `ThemedBgColor`
  method go, and `tyControls.Frame` joins its `uses`. The `.lfm` files need no change. Whether the IDE
  opens a `TTyFrame` descendant in the designer is part of the customer's window check, not this task.
- [ ] `ControlsOnAFrameTakeTheHostsBackgroundAtTheirCorners` (`test_mainform_shell`) and the corner check
  in `test_mainform_overlays` stay unchanged and pass. They no longer prove the frames: R18's root fix gives
  a plain `TFrame` the right corners too. So add `EveryFrameIsATyFrame` to `test_mainform_shell`: each of
  the 18 frame classes `InheritsFrom(TTyFrame)`, and every `TCustomFrame` the open main form owns is a
  `TTyFrame`, so a 19th frame added later as a plain `TFrame` is caught once it is in the window.
  Mutation: make one frame `class(TFrame)` again; expected red naming that frame.
- Commit `refactor: make every frame a ttyframe`.

### Task A3: Icons take their row's ink from the library (R20)

**Files:** `src/ui/tyfpcode.ui.theme.pas`, `src/ui/tyfpcode.ui.treesurface.pas`,
`src/ui/tyfpcode.ui.listsurface.pas`, `src/ui/tyfpcode.ui.advlistsurface.pas`,
`tests/integration/test_mainform_shell.pas`

- [ ] Delete `TTyThemedLucideImageList`; the three surfaces create a plain `TTyLucideImageList` and leave
  `GlyphColor` at its default.
- [ ] Rewrite `IconsInTreesAndListsTakeTheirControlsInk` and `ATreeMadeAfterTheThemeTakesItsInkAtOnce` to
  assert `GlyphColor = TyGlyphColorDefault` for every Lucide list in the window and for a new surface.
- [ ] Add `ADarkTreeDrawsItsIconInItsTextColour`: in the dark theme, a `TTyTreeView` with one node whose
  `ImageName = 'file'` is painted into a bitmap; inside the icon's cell, the pixel furthest from the
  background is within 48 per channel of the tree's resting text colour. Mutation: set the list's
  `GlyphColor := $FF000000`; expected red.
- Commit `refactor: let trees and lists ink their own icons`.

### Task A4: The status bar's own clicks, rectangles and ink (R10, R14)

**Files:** `ide/tyfpcode.mainform.pas` (the status bar, `ItemOfPanel`, the spinner placement near
`TyStatusPanelRects`, the bell's drawing and its `CurrentStyle` access), the status bar tests in
`tests/integration/test_mainform_overlays.pas` and `test_mainform_notifications.pas`

- [ ] Clicks arrive through `OnPanelClick(Sender; APanel)`; the `OnMouseUp` plus `PanelAtPos` mapping goes.
  The operations spinner becomes the operations panel's `Control`, and since a press on a panel's control is
  not a panel click, the spinner's `OnClick` goes to the same handler. The copied padding and
  `TyStatusPanelRects` call go.
- [ ] The bell draws with `PanelTextStyle` and `DrawPanelText`/`PanelFontSize`; the local subclass that read
  `CurrentStyle` goes.
- [ ] Tests that find a panel's position use `PanelRect(Index)` instead of scanning with `PanelAtPos`. Add
  `AClickOnTheSpinnerIsAClickOnItsItem`. Existing assertions about what each click opens stay.
- Commit `refactor: take status bar clicks and rectangles from the bar`.

### Task A5: Popovers know their opener (R11, R12, R16)

**Files:** `ide/tyfpcode.mainform.pas` (quick pick, notifications and rename popovers; the title box and
status press flags; the held toasts; the focus hand-back after a list click),
`tests/integration/test_mainform_overlays.pas`, `test_mainform_notifications.pas`

- [ ] Ruling 3: each open sets the popover's `Target` to its opener. The flags `FTitleBoxPressClosedIt`,
  `FQuickPickClosedItself`, `FNotificationsClosedItself`, `FStatusPressClosedIt`,
  `FStatusPressBellClosedIt` and the title box's mouse-down/up handlers go.
- [ ] `AClickOnTheTitleBoxThatClosesItDoesNotReopenIt` and its status-bar and bell equivalents keep their
  assertions; they move the cursor over the opener first (ruling 3). Mutation: leave `Target` unset;
  expected red.
- [ ] R16: toasts no longer take activation, so `FHeldToasts` goes. Add
  `AToastWhileTheQuickPickShowsLeavesItOpen`: the quick pick shows, a notification is posted, and the quick
  pick is still `Showing` and the toast is visible.
- [ ] R12: a click no longer focuses a list whose `TabStop` is off, so the code that hands the focus back to
  the query edit after a click in completion or the quick pick goes; the tests that assert where the focus
  is after such a click stay.
- Commit one each: `refactor: give each popover its opener as target`, `refactor: post toasts while a
  popover shows`, `refactor: drop the focus hand-back after a list click`.

### Task A6: Rows say what they are (R9, R13, R17)

**Files:** `src/ui/tyfpcode.ui.advlistsurface.pas`, `src/ui/tyfpcode.ui.projectview.pas` and the projects
tree surface, `src/ui/tyfpcode.ui.tasksframe.pas`, their tests

- [ ] R13: a disabled row sets `ItemEnabled[Row] := False` and keeps its own icon; `DisabledRowIcon` goes.
  The two tests asserting the `check` icon instead assert the row's own icon and `ItemEnabled = False`.
- [ ] R9: the active project is drawn bold through `OnPaintText`; `ProjectActiveSuffix` goes and the
  tests assert the node's caption is the bare file name and that the tree reports the node as active
  (through whatever the surface exposes for it, added if missing).
- [ ] R17: the Tasks menu no longer selects the row under the pointer in `OnPopup`; a right click selects
  it. The tests that call `OnPopup` directly first send the right click that the window would.
- Commit one each.

### Task A7: The editor tabs, the change bar and the toasts (R4, R15, R8)

**Files:** `ide/tyfpcode.mainform.pas`, `src/app/tyfpcode.app.editortabs.pas`,
`src/ui/tyfpcode.ui.changebarframe.pas/.lfm`, their tests

- [ ] R4 (ruling 2): the document strip's `OnGetTabState` sets `Modified`, `Hint` (the full path) and, while
  the tab's Document has a pending external change, `TextColor` to the theme's warning ink.
  `TTyEditorTabs.Caption` no longer adds `UnsavedMark`. Add `AModifiedTabShowsTheDotNotAMark` and
  `AMiddleClickOnAModifiedTabAsksFirst`. The handler runs on every measure, paint and hit test, so it reads
  only state the form already holds, with no lookup slower than an index, and changes nothing. Measure
  100 repaints of the strip with 30 Code tabs open, with and without the handler, and record both in the
  acceptance record; if the handler adds more than 16 ms to one repaint, file the numbers as a request.
- [ ] R15 (ruling 1): `MergeButton`, `ReloadButton` and `KeepButton` become `ChangeAlert.Actions` with the
  same captions, visibility rules and handlers, through `OnAction`. Register `workbench.reloadfromdisk`,
  `workbench.keepmine` and `workbench.mergefromdisk` in the Command Center, available only while the active
  Code tab's bar offers that action. The existing change-bar tests drive `OnAction`; add
  `EveryChangeBarActionIsACommand`.
- [ ] R8: every toast's `HostForm` is the main form, set when the card is made (cards are made at runtime,
  so there is no `FormCreate` assignment to make), and `OnGetHostArea` keeps it above the status bar; the
  library already keeps it clear of the `TTyForm` title bar. Add
  `AToastStaysInsideTheWindow`: the card's screen rectangle lies inside the form's client area and above
  the status bar.
- Commit one each.

### Task A8: Acceptance of part A

- [ ] Advance the patch version; run the gate; write `docs/acceptance/tycontrols-4a.md` (what changed, the
  tests that went and why, the window-check list from Review Focus 1–4, 6 and 7); hand over for the customer's
  window check. Merge with `--no-ff` only on their sign-off.

---

# Part B — the sections and the gear

### Task B1: Explorer holds Folders and Outline (R3)

**Files:** `ide/tyfpcode.mainform.pas` (the `FilesWin` and `OutlineWin` construction, every
`RevealSideWindow(FOutlineWin, ...)`), `src/core` settings (one new string field for the section layout),
the outline and explorer tests

- [ ] The Explorer tool window holds a `TTyAccordion` with two `TTyExPanel` sections, `Folders` (the files
  frame; its refresh button moves into the section's `TTyExPanelActions`) and `Outline` (the outline frame),
  both `StyleClass = 'embedded'`. `OutlineWin` goes (ruling 6). Revealing the Outline reveals Explorer and
  expands its section. The sections' weights are their `ExpandedHeight`, their order is creation order, and
  a window too short for both minimum heights clips rather than scrolls.
- [ ] The accordion's `SaveLayoutToString` is saved with the tool-window layout and restored after it.
- [ ] Tests: `ExplorerHoldsFoldersAndOutlineAsSections`, `TheSectionLayoutSurvivesARestart`,
  `ALayoutThatNamesTheOldOutlineWindowStillLoads`, and the existing outline navigation tests pass through
  the section.

### Task B2: The gear at the foot of the activity bar (R5)

**Files:** `ide/tyfpcode.mainform.pas` (the left bar), its tests

- [ ] The left bar gets one command item with the Lucide `settings` glyph and a drop-down menu holding
  `Command Center` and `Settings`. `OnCommandClick(Sender; ACommand; var AHandled)` shows the menu only when
  `AHandled` stays `False`, so the item needs no handler. `TabStop` defaults to `False`; set it so the strip
  takes Tab, the arrow keys, Enter and Space. Command items are not saved in the layout, so the form adds
  the item on every start. The panel's tab row still takes only the mouse; its windows are reached from the
  menus and the Command Center.
- [ ] Tests: `TheGearOpensSettingsAndTheCommandCenter`, `TheActivityBarTakesTheKeyboard`.

### Task B3: Acceptance of part B

- [ ] As A8, in `docs/acceptance/tycontrols-4b.md`, with Review Focus 4–5.
