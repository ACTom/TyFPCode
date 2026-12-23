# TyFPCode Stage 3 — the designer

**Goal:** a unit with a form opens in a Design view that shows the real form, drawn by real components,
and lets the user change it through Document transactions. Judged by the implementer, using it on
TyFPCode's own form and frames.

**Design:** product spec §6 and §26 (Designer Platform), §15.6 (LFM concurrency), §22.8 (Designer Host
profiles), §24.7 (RAD Module); the workbench shell design's Module tab and Design work mode. §26.25 is the
delivery boundary this plan traces. **Order:** the customer asked on 2026-12-20 for the designer before
Stage 2's Task 8 ("live in it"), which stays open and runs alongside.

## What is already known

Measured on 2026-12-20.

| Fact | Evidence |
| --- | --- |
| The host knows two classes, `TTyForm` and `TATButton`, so every real form is "unresolved". Its frames are a descriptor with `"pixels":false`. | `worker/designerhost/tyfpcode.designerhost.engine.pas` |
| The Design view is a memo of status rows, not a canvas. Opening any unit whose lfm mentions `TTyForm` starts it. | `tyfpcode.ui.designerview`, `TryAutoOpenDesigner`; F153 |
| A form's root class is never registered: `TMainForm` is only declared in its unit, as `class(TTyForm)`. | `ide/tyfpcode.mainform.lfm` |
| TyControls' design-time `Register` runs outside the IDE once two IDE registries exist: its component groups register 200 classes, and only `RegisterNewItems` fails, on Lazarus's nil `ProjectFileDescriptors`. | probe linking `deps/tycontrols/designtime` with IDEIntf, SynEdit and `tycontrols_db` |
| A form or frame read into a design-mode instance of its ancestor class, with its events bound to a stub, loads: `TMainForm` with 6 components in 0.47 s, the Problems frame with 13 in 0.25 s. | same probe |
| `PaintTo` draws nothing for a hidden window (Win32 sends `WM_PRINT` with `PRF_CHECKVISIBLE`). Shown off-screen without activation it draws the real controls: 1100×760 in 0.3 s. | same probe |
| TyFPCode's own forms use 33 classes: TyControls ones, plus LCL `TMenuItem`. | the 21 `.lfm` files |

## Phase 1 — real forms open and draw

1. **A default Designer Profile with real classes** (§22.8, §26.8, §26.15). The host links TyControls'
   design-time registration and calls it through a minimal IDE bridge: `RegisterComponentsProc` and
   `RegisterNoIconProc` collect the catalog and register each class, and empty project-descriptor
   registries stand in for the IDE's. LCL's standard component classes are registered too. The window's
   catalog, still two hard-coded entries, gives way to the profile's in Phase 2 with the Palette.
2. **Custom roots, frames and missing classes** (§26.19, §26.20). The open request names the unit; the
   host reads the root's ancestor from its class declaration, creates a design-mode instance of that
   designer base class (`TForm`, `TTyForm`, `TTyDialog`, `TFrame`, `TTyFrame`, `TDataModule`), reads the
   lfm into it and binds every event to a stub. A class the profile lacks leaves the view unresolved,
   naming the class and the line that uses it; the root itself never counts as missing.
3. **Real pixels and a full scene** (§26.4, §26.5). The host shows the root off-screen without
   activation, paints it, and writes the BGRA frame to a file named in `FrameReady`, the spec's bounded
   copy fallback; shared memory waits until a frame copy measures too slow. The scene lists every
   component with owner path, visual parent path, bounds relative to the root, visibility and z-order.
4. **The Design canvas** (§26.4, §26.5, §26.7, §26.13 read-only). A TyControls canvas shows the latest
   frame, with Preparing, Ready, Degraded and Unresolved overlays and an old frame kept, marked stale,
   while a new one is pending. A click hit-tests the scene, draws selection handles at once and asks the
   host to confirm; the Object Inspector shows the confirmed component's properties, read-only.
5. **Design in the Module tab** (§24.7; shell design). The switch reads `Code | Design | LFM`; F12
   toggles Code and Design; choosing Design applies the Design work mode. The designer starts when Design
   is chosen, no longer whenever a form unit opens.
6. **Prove it on TyFPCode.** The main form and every frame under `src/ui` open and draw; record what does
   not. Records, gate, window check.

## Phase 2 — changing a form

Gestures for move and resize with one prepared change each (§26.6); creation from the profile's catalog
through a Palette (§26.8); delete; rename and event creation through the Language Platform as one
Pascal + LFM transaction (§26.16); design undo in the Document history (§26.17); raw LFM edits rebuilding
the design (§26.18).

## Phase 3 — the rest of the first delivery

Inspector editing with the host's property editors (§26.13, §26.14), component editors and verbs
(§26.15), Structure (§26.12), layout commands, grid and guidelines (§26.10, §26.11), the component
clipboard (§26.9), inherited forms and data modules (§26.20), profile restart and Safe Designer Mode
(§26.22), the accessibility tree and keyboard operation (§26.23). The Preview Matrix is P2 (§26.21).

## Global rules

- Everything in `CLAUDE.md`. The host stays in `worker/`; the window never links a component package.
- Each phase lands on its own branch and merges after its gate and window check; one acceptance record
  for the stage.
- No Design action writes the lfm except an accepted transaction (§26.18); opening, switching and
  restarting never do.
- The licence manifest the gate checks covers what the host links: a new pinned work is added to it.

## Review focus

- A form whose unit is unsaved or whose class declaration the host cannot find: the view says why.
- A component that raises in its constructor or `Loaded` at design time: the host survives and names it.
- Frames whose design position overlaps their parent's client area, like popover contents.
- Two Design views of the same unit, and Design while the LFM view has invalid text.
- Host start-up time with the larger profile, measured against the 270 ms window creation budget, which
  it must not touch because the host starts on demand.
