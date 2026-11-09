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
