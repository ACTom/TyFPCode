# TyControls implementation requests from TyFPCode

Owner of this file: TyFPCode. Each row is a request to the TyControls
maintainer, grounded in one normative spec section. Status values:
`requested` (filed here, not yet acknowledged), `accepted` (maintainer
agreed, link the TyControls change), `delivered` (usable from a pinned
TyControls revision pinned by the `deps/tycontrols` submodule).

The split below is normative spec, not a suggestion: generic presentation
controls live in TyControls as a reusable UI library; IDE architecture
(Layout Graph, View Registry, Window Manager, Document Group Service,
layout persistence and migration, mode overlays, focus history) lives in
TyFPCode and is never requested here. Reference: product spec 24.6.

## R1: docking presentation controls

- Spec: 24.4 (Logical Layout Graph and Window system), 24.6 (two layers).
- Needed classes, provisionally named by the spec: `TTyDockHost`,
  `TTyDockGroup`, `TTyDockOverlay`, `TTyAutoHideStrip`, `TTyViewFrame`,
  plus Document Tab presentation and drag-drop primitives.
- Scope: docked, floating, auto-hidden and pinned tool groups; arbitrary
  horizontal and vertical splits; drag reorder and cross-group movement;
  no layout persistence (TyFPCode stores a versioned logical graph of
  stable Contribution IDs, never control hierarchies).
- Explicitly not dockable per spec: ATSynEdit participates only as hosted
  content of Code Document Views, never as a docking citizen.
- Notes: `tyControls.ControlBar.pas` toolbar band packing is not this.
  No `AnchorDocking` or DockMaster-style manager exists in the TyControls
  tree as of this filing (verified by name search, 2026-09-12).
- Unblocks: Gate G0-D (full Workbench layout), required before its 0.1.x
  increment; hard requirement once 0.2.x hosts Designer views.
- Status: `requested`.

## R2: terminal view renderer

- Spec: 27.4 (Terminal view implementation requirements), provisionally
  named `TTyTerminalView`.
- Needed: a reusable terminal presentation owning the VT/ANSI state
  machine, cells, scrollback rendering, selection (normal and
  rectangular), links including OSC 8, and constrained OSC title updates.
  OSC 52 clipboard writes stay disabled by default. Output sequences must
  never execute IDE commands; unknown sequences stay bounded.
- Quality gates the spec names (all block professional-quality status):
  CJK full-width and ambiguous widths, combining marks and grapheme
  clusters, IME composition and candidate placement, font fallback and
  cell metrics, reflow after resize, mouse-reporting apps with a reliable
  local-selection modifier, high contrast and zoom and focus indication,
  screen-reader-accessible buffer, high-volume output with bounded
  scrollback and rendering latency.
- Notes: TyFPCode currently ships a pipe-backed console session plus a
  memo-line presentation (0.1.6, Ruling 102: ConPTY is unprovable in this
  build environment). The renderer must therefore accept a fed byte
  stream, not only a live PTY handle, so both providers share it.
- Unblocks: terminal graduating from readable console output to a real
  terminal view; no milestone claims it before this control exists.
- Status: `requested`.

## R3: section headers on `TTyExPanel`, and a container that stacks them

- Spec: 24.8 (Navigator). Design: `docs/specs/2026-11-06-tyfpcode-workbench-shell-design.md`, "Activity
  bar and side bars".
- Need: a side bar holds several views as sections, as VS Code's Explorer holds Folders and Outline. Each
  section has a header with a chevron, its name and its own actions; collapsed sections shrink to their
  header; expanded sections share the remaining height and the user drags the boundary between them.
- Asked of `TTyExPanel`, compatible with today's behaviour and `.lfm` files:
  - an actions area at the header's trailing end that hosts child controls, as `TTyToolWindowActions`
    does on a tool window's caption row, with an option to show it only while the header is hovered or the
    section has focus;
  - a click on the actions area does not toggle; a click anywhere else on the header still does;
  - the header takes keyboard focus, and Space or Enter toggles it, Left collapses and Right expands;
  - a borderless look selectable from the theme, so stacked sections read as one surface separated by
    their headers.
- Asked as a new container (or a mode of an existing one): it stacks `TTyExPanel` children top to bottom,
  gives collapsed ones their header height, divides the rest among expanded ones by weight, puts a
  draggable sash between neighbouring expanded sections, honours a minimum body height, and saves and
  restores the weights and collapsed states as a string, as `TTyToolWindowManager` does for its layout.
- Unblocks: the Explorer window with Folders and Outline as sections; Run and Debug's Variables, Watch,
  Call Stack and Breakpoints. Until delivered, Explorer and Outline stay two tool windows.
- Status: `requested`.

## R4: per-tab states on the tab strip

- Spec: 24.6 (Document Workbench: preview tabs, pinning, explicit unsaved, read-only, external-change and
  conflict states). Design: "Editor area".
- Need, on `TTyTabSet` and `TTyPageControl` through the shared `TTyCustomTabStrip`:
  - **unsaved**: a dot in place of the close glyph, which turns back into the close glyph on hover, as in
    VS Code;
  - **preview**: the caption drawn in italics;
  - **pinned**: a pin glyph in place of the close glyph, and pinned tabs kept at the start;
  - a per-tab hint (the full path) and a per-tab accent for read-only or changed-on-disk;
  - middle click closes through the same `OnTabClose` veto.
- Supplied per tab by an event like `OnGetImageIndex`, so a `TTyTabSet`, whose tabs are strings, can carry it.
- Unblocks: the editor tab strip. Until delivered, an unsaved tab's caption is prefixed with a dot and a
  preview tab looks like any other.
- Status: `requested`.

## R5: command items and keyboard on the tool window strip

- Spec: 24.8 (Capability Rail), and the design's anti-goal that a keyboard user loses nothing.
- Need on `TTyToolWindowBar`'s icon strip:
  - items that run a command or open a menu instead of showing a tool window, placed at the strip's far
    end, as VS Code's Accounts and Manage gear sit at the foot of its Activity Bar;
  - keyboard navigation: the strip takes focus, arrow keys move between items, Enter or Space activates.
- Unblocks: the Settings gear, and a keyboard path to every tool window. Until delivered, Settings is in the
  File menu and the Command Center, and tool windows have shortcuts of their own.
- Status: `requested`.

## R6: `TTyPropertyGrid` fed from rows rather than RTTI

- Spec: 24.8 (Object Inspector), and the Designer Host boundary in section 4.3: the components being
  designed live in another process, and their classes may not be linked into the IDE at all.
- Need: a source for the grid that supplies rows (name, type, value text, enumerated values, sub-rows,
  read-only, category) and receives edits as a callback, without a local `TPersistent`. The existing
  editors, categories, filter and multi-selection should work over it unchanged.
- Unblocks: the Object Inspector in Stage 3.
- Status: `requested`.

## R7: rich text editing control

- Spec: 24.3 (Document Views). Design: the Rich text tab kind.
- The maintainer has said `RichMemo` is coming to TyControls. Recorded here so the tab kind can name the
  delivered class.
- Status: `accepted`.

## R8: a notification placed in a window's corner

- Spec: 24.9 (notifications). Design: "Notifications: `TTyNotification` toasts".
- `TTyNotification` stacks its cards in a corner of the screen's work area. An IDE that is not maximised
  then shows "Build succeeded" far from its own window; VS Code places its toasts in the window. Wanted: an
  optional owner form whose client area is used instead of the work area, keeping today's behaviour when
  none is set. `SlotRectIn` already takes the area as a parameter, so the rule itself is ready.
- Status: `requested`.

## R9: a font style for one node of `TTyTreeView`

- Spec: 14.3 (active and startup projects). Design: "Project groups", the active project is bold.
- `TTyTreeNodeItem` has text, icon, check state and expansion, but no way to draw one node bold or italic
  while its siblings stay regular; in virtual mode no paint event lets the caller change the font per node.
  Wanted: a per-item font style (at least bold), streamed like `ImageName`, or an `OnGetNodeFont` event in
  both item and virtual modes. Until it lands, the active project's caption ends with ` (active)` and the
  startup project carries the `play` icon.
- Status: `requested`.

## R10: a click on a panel of `TTyStatusBar`, its rectangle, and a control in it

- Spec: 24.9 (execution context in the status bar). Design: "Status bar", the items are clickable and the operations item carries a
  spinner at its left edge.
- `TTyStatusBar` reports no panel click and offers no public panel rectangle, and a panel cannot host a
  control. A host that wants clickable items and an indicator inside a panel has to
  - read `OnMouseUp` and ask `PanelAtPos(X, Y)` which panel it was, and
  - rebuild the panel's rectangle with `TyStatusPanelRects(widths, ClientWidth, padding)` using
    `MulDiv(6, PixelsPerInch, 96)`, which is `CStatusBarPadX`, a constant private to the unit
    (`source/tyControls.StatusBar.pas`, `implementation` section), so the host copies the number and drifts
    when the bar's padding changes.
  - Steps: put three panels in a `TTyStatusBar`; try to run code when the second is clicked, and to place a
    `TTyActivityIndicator` at the second panel's left edge.
  - Expected: an `OnPanelClick(Sender, AIndex)` (LCL's `TStatusBar` has `OnPanelClick` too), a public
    `PanelRect(AIndex)` in client coordinates, and either a control placed in a panel or a `psOwnerDraw`
    panel that can host a child.
  - Actual: none of the three; the host duplicates the padding and maps the click itself.
- Until then: TyFPCode reads `OnMouseUp` and `PanelAtPos`, keeps its own list of the item behind each panel,
  and places the indicator from `TyStatusPanelRects` with the copied padding. On Windows the bottom few
  pixels of the bar and the size grip go to the operating system, so a click there never arrives.
- Status: `requested`.

## R11: a popover that spares a click on the control that toggles it

- Spec: 24.9 (Command Center). Design: "Title bar", the Command Center box is a button that opens the
  Command Center overlay; "Overlays", the quick pick drops from it.
- `CloseOnClickOutside` hides the popover from its window's `OnDeactivate` (`TTyPopoverWindow.DoDeactivate`,
  `source/tyControls.Popover.pas` lines 1149-1154 at `34903c0b`). A click on the button that toggles the
  popover is also a click outside: the popover's window loses focus before the button sees the press, so
  when the button's `OnClick` runs, `Showing` is already `False` and the toggle shows the popover again.
  - Steps: a `TTyPopover` with `CloseOnClickOutside = True`, shown below a button whose `OnClick` is
    `if Popover.Showing then Popover.Hide else Popover.ShowAt(<the button's screen rect>)`; click the button,
    then click it again while the popover shows.
  - Expected: the second click closes it and it stays closed, as VS Code's title-bar Command Center does.
  - Actual: the popover closes on the deactivation and the same click opens it again. Reproduced in
    TyFPCode's test runner with the sequence the window goes through: the popover's window gets
    `CM_DEACTIVATE` (what LCL sends a form when focus moves to another form), then the button gets
    `WM_LBUTTONDOWN` and `WM_LBUTTONUP`. With TyFPCode's workaround removed the quick pick is open again
    afterwards (`AClickOnTheTitleBoxThatClosesItDoesNotReopenIt`). Not reproduced with a physical mouse.
- Wanted: a way to say which controls' clicks are not outside (by default `Target`), or the reason for the
  last hide (click outside, Escape, `Hide`) passed to `OnHide`, so a toggle can tell that the popover
  closed on the very press it is handling.
- Until then: TyFPCode's `OnHide` notes that the popover closed itself, a press on the title box that
  begins before the next poll tick takes the note, and that press's click does nothing.
- Status: `requested`.

## R12: `TTyListView` takes keyboard focus on any mouse click

- Spec: 25.8 (completion), 24.9 (Command Center). Design: "Overlays", completion sits beside the caret and the quick
  pick keeps typing in its query.
- `TTyCustomListView.MouseDown` calls `SetFocus` whenever `CanFocus` is true
  (`source/tyControls.ListView.pas` lines 3965-3975 at `34903c0b`). `TabStop = False` does not stop it, so
  a list that is only a picker beside an editor takes the caret's focus on the first click, and typing
  then goes to the list.
  - Steps: a `TTyListView` with `TabStop = False` next to an edit or an editor; click a row.
  - Expected: with `TabStop = False` (or a `FocusOnClick` flag, as `TTyButton`-like controls offer) the
    click selects the row and leaves the focus where it was.
  - Actual: the list becomes the focused control, the edit loses the caret, and the next key goes to the
    list.
- Until then: TyFPCode returns the focus by hand. Completion (Task A1) hands it back to the editor on the
  next poll tick, and the quick pick (Task A2) hands it back to its query on mouse-up.
- Status: `requested`.

## R13: `TTyAdvancedListBox` has no per-row disabled look

- Spec: 16.7 (notifications). Design: "Overlays", the bell opens a list of notifications; an acknowledged
  notification stays listed but dimmed.
- `TTyCustomAdvancedListBox` paints every row the same way (`PaintItemContent` at `34903c0b`). The base list
  lets a descendant mark a row through the protected virtual `ItemStatesFor`, and `TTyCheckListBox` uses it to
  add `tysDisabled` for a row its `ItemEnabled[]` turns off, but the rich-row box offers neither `ItemEnabled`
  nor a public hook, and a descendant cannot be used from a designer-authored `.lfm` without being installed.
  - Steps: `AddItem('Build failed', 'errors: 1', 0)` twice in a `TTyAdvancedListBox`; look for a way to show
    the second row as unavailable.
  - Expected: an `ItemEnabled[AIndex]` (or `AddItem` flag) that draws the row with the `tysDisabled` style, as
    `TTyCheckListBox` does for its rows.
  - Actual: every row looks the same.
- Until then: `TTyAdvancedListBoxSurface` draws a disabled row with the `check` icon in place of its own, so an
  acknowledged notification reads as done.
- Status: `requested`.

## R14: a status bar owner-draw handler is not given the bar's ink

- Spec: 16.7 (notifications). Design: "Status bar", the bell is drawn in its panel.
- `OnDrawPanel` hands over the cell rectangle and a painter (`TTyDrawPanelEvent`), but not the text colour,
  font name or size the bar resolved for its own panels (`S.TextColor`, `S.FontName`, `fs` in
  `TTyCustomStatusBar.RenderTo`). `CurrentStyle` is protected.
  - Steps: a `TTyStatusPanel` with `Style = psOwnerDraw` whose handler draws text and a Lucide glyph in the
    colour the other panels use.
  - Expected: the resolved style passed to the handler, or a public `PanelStyle`/`CurrentStyle`.
  - Actual: the handler must reach `CurrentStyle` through a local subclass of `TTyStatusBar` to match the other
    panels, and would otherwise draw in a colour that ignores the theme.
- Until then: TyFPCode reads `CurrentStyle` through a local subclass declared in the unit that draws the bell.
- Status: `requested`.

## R15: `TTyAlert` has no place for actions

- Design: "Overlays", a bar above the editor that offers Reload, Merge and Keep Mine.
- `TTyAlert` is a graphic control, so it cannot parent a button, and it draws its message across its whole width.
  The bar's choices therefore have to be sibling `TTyButton`s beside it.
  - Steps: put a `TTyAlert` in a frame and try to give it a `Reload` and a `Keep Mine` button.
  - Expected: an optional actions area on the alert (a slot for buttons at its right edge, or an `Actions`
    collection of captions with an `OnAction` event), so the alert can size its message around them.
  - Actual: the host aligns `alClient` for the alert and `alRight` for each button; a button that is hidden
    gives its width back to the message, but a long message under `alClient` is only cut by the buttons, never
    wrapped, and the host must know every button's width.
- Until then: `TTyChangeBarFrame` keeps `ChangeAlert` at `alClient` with `MergeButton`, `ReloadButton` and
  `KeepButton` at `alRight`.
- Status: `requested`.

## R16: `TTyNotification` takes activation when it shows

- Spec: 24.9 (notifications). Design: "Overlays", a popover stays open until the user closes it; "Notifications:
  `TTyNotification` toasts".
- `TTyCustomNotification.Show` shows its card with `FWin.Show` (`source/tyControls.Notification.pas` line 1013
  at `34903c0b`). `TTyNotificationWindow` is a plain `TForm` (line 178) whose constructor (lines 598-607) sets
  `bsNone`, `fsStayOnTop` and `stNever` but nothing that refuses activation, and it overrides no
  `CreateParams`. On Win32, `TCustomForm.Show` shows a `wsNormal` form with `ShowWindow(Handle, SW_SHOWNORMAL)`
  (`lcl/include/customform.inc` lines 19-20 and 2302-2306, `lcl/interfaces/win32/win32wsforms.pp` lines 764
  and 777-778), and `SW_SHOWNORMAL` activates the window. The toast's own class comment says a toast must sit
  still while the user is busy elsewhere, which its window does not do.
  - Steps: open a `TTyPopover` (it hides when it loses activation) or give an edit the focus in a form; call
    `Show` on a `TTyNotification`.
  - Expected: the card appears without taking activation (`SW_SHOWNOACTIVATE`, `WS_EX_NOACTIVATE`, or
    `SetWindowPos` with `SWP_NOACTIVATE`); the popover stays open and the edit keeps the keyboard.
  - Actual: `Screen.ActiveForm` becomes the `TTyNotificationWindow`; an open popover deactivates and closes, and
    a form whose edit held the keyboard loses it until the user clicks back.
- Until then: TyFPCode holds a toast while its quick pick, rename box or bell list is showing and shows it on
  the first poll tick after the popover closed. A toast still takes activation from the main window.
- Status: `requested`.

## R17: `TTyListView` has no `RightClickSelect`

- Spec: "The rest of today's views", Tasks as a list with state. A row's context menu acts on the row under the
  pointer.
- `TTyCustomListView.MouseDown` (`source/tyControls.ListView.pas` line 3972 at `34903c0b`) returns at
  `if Button <> mbLeft then Exit;`, before it moves `ItemIndex`. `TTyTreeView` has `RightClickSelect`
  (`docs/controls/treeview.md`, default `True`); `TTyListView` has no counterpart.
  - Steps: give a `TTyListView` a `TTyPopupMenu` through `PopupMenu`; select row 0; right-click row 2.
  - Expected: the focus moves to row 2 before the menu opens, as it does in `TTyTreeView`, so the menu acts on
    the row under the pointer.
  - Actual: `ItemIndex` stays 0 and the menu acts on row 0.
- Until then: the Tasks frame's `TaskMenu.OnPopup` reads `PopupPoint`, asks `GetItemAt` for the row under it and
  assigns `ItemIndex`.
- Status: `requested`.

## R18: a control on a plain LCL container fills its corners with `clBtnFace`

- Spec: "Tool windows", and the house rule that every window, dialog and tool view is a designer-authored frame
  inside a TyControls host. The corners outside a rounded control take its host's background in both themes.
- `TyResolveParentBgFill` (`source/tyControls.Base.pas` lines 1559, 1621 and 1639 at `34903c0b`) takes the
  themed background only from a `TTyCustomControl` parent or one that supports `ITyThemedBackground`. For any
  other parent it takes `par.GetColorResolvingParent`. A `TFrame` has `ParentColor = True` and
  `Color = clDefault`, so LCL walks on to the TyControls host, whose LCL `Color` is `clDefault` as well, since
  the theme colours it, and the walk ends at `clBtnFace`.
  - Steps: a `TTyForm` in a dark theme; a `TTyToolWindow` on it; a `TFrame` aligned `alClient` in the tool
    window; a `TTyButton`, `TTyMemo` or `TTyTreeView` on the frame.
  - Expected: `TyResolveParentBg` of the button answers the tool window's background, `$1F1F1F` in
    TyFPCode's dark theme, and the button's four corners show it.
  - Actual: `$F0F0F0` in either theme. In TyFPCode 36 controls on 17 frames had white corners in the dark
    theme and grey corners on white or `$F5F5F5` in the light one.
- Until then: TyFPCode's frames implement `ITyThemedBackground` and answer `TyResolveParentBg` of themselves,
  which reaches the host's themed style. The interface is documented for `TTyForm`; treating a plain container
  whose `ParentColor` is set as transparent, as a TyControls container with no background already is, would
  make that unnecessary.
- Status: `requested`.

## Compiler defect met in TyControls

`source/tyControls.AdvanceChart.MarkerView.pas(3114,10)` at revision `34903c0b` raises
`Fatal: Internal error 2012081306` in FPC 3.2.2 at `-O2` and above; `-O1` compiles it. Switching off
register variables, stack frames, the peephole optimiser, uncertain optimisations or tail recursion
individually does not help. TyFPCode's Release mode therefore keeps `tycontrols` at the package's own
`-O1` while optimising every other package at `-O2`. Status: `requested`: a TyControls consumer who
builds at `-O2` cannot compile this unit.

## Non-requests (staying in TyFPCode, listed so they are not filed twice)

- Logical Layout Graph, View Registry, Window Manager, mode overlays,
  layout import/export and migration, per-monitor recovery.
- Terminal session model, shell profiles, task graph, problem matchers.
- Command Center, the status bar's context items, Operation Center, notification routing.
- Dragging panel tabs into a side bar. The workbench keeps panel tabs in the panel.
