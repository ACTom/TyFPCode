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
- Command Center, Context Bar, Operation Center, notification routing.