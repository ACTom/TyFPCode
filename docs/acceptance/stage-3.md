# TyFPCode Stage 3 — acceptance record

Plan: [`2026-12-20-tyfpcode-stage-3-designer.md`](../plans/2026-12-20-tyfpcode-stage-3-designer.md).
Stage 3 started with its designer on 2026-12-20, at the customer's request, while Stage 2's Task 8 ("live
in it") stays open.

## Phase 1 — real forms open and draw

Branch `feature/0.9-designer-real-forms`, 0.9.412.0.

Before it, the designer host knew `TTyForm` and `TATButton`, answered frames with a descriptor that said
`"pixels":false`, and its inspector made up its values; the Design view was a memo of status rows, started
whenever a unit whose lfm mentions `TTyForm` was opened. Every real form was "unresolved".

| Task | What changed | Tests |
| --- | --- | --- |
| 1. A default Designer Profile | The host links TyControls' design-time registration through a minimal IDE bridge and registers the LCL's standard classes: 200 TyControls classes from their palette groups. | `AFormOfTyControlsLoadsInTheHost` |
| 2. Custom roots | The root's ancestor is read from the unit beside the lfm; the host reads the lfm into a design-mode instance of that base class and streams the declared class back. A missing unit, an unknown ancestor and a missing child class each say so. | `TheMainFormLoadsAsItsAncestor`, `AFrameLoadsAsItsAncestor`, `AFormWithoutItsUnitSaysWhy`, `AnAncestorTheProfileLacksIsNamed`, `AMissingChildIsNamedNotTheRoot`, `AChangeKeepsTheDeclaredRootClass` |
| 3. Real pixels, full scene | The root lives in a stage window off-screen; a frame is a BGRA file of the real controls; the scene gives every control its parent, its place in the picture, visibility and z-order. The inspector reads real properties. | `TheFrameIsRealPixels`, `TheSceneGivesEveryControlItsPlaceInTheImage`, `TheFormNeverShowsOnTheScreen`, `TheInspectorReadsTheRealProperties` |
| 4. The Design canvas | `TTyDesignCanvasFrame`: a `TTyPaintPanel` in a `TTyScrollBox` draws the frame with selection handles; a `TTyAlert` carries Preparing, Degraded, Unresolved and stale notices. The scene is decoded and hit-tested in `tyfpcode.design.scene`. | `TDesignSceneTests` (6), `TDesignCanvasTests` (4) |
| 5. Design in the Module tab | `Code \| Design \| LFM`; F12 toggles Code and Design; the designer starts when Design is chosen; a click selects through the host and fills a read-only `TTyValueListEditor` inspector. | `TMainFormDesignTests` (5), three switcher tests in `TMainFormEditorTabsTests` updated to the spec |
| 6. Prove it on TyFPCode | The main form and all 21 frames under `src/ui` open and draw. | `EveryFormOfTyFPCodeOpensAndDraws` |

Mutations, each failing the named test: no default profile (`AFormOfTyControlsLoadsInTheHost`, its RED);
the declared class left unset (`AChangeKeepsTheDeclaredRootClass`, `TheMainFormLoadsAsItsAncestor`); the
stage at 0,0 (`TheFormNeverShowsOnTheScreen`); a hidden control still hit, the shallowest control preferred
(`TDesignSceneTests`); a click that does not select (`AClickSelectsTheControlUnderIt`); Design that does
not start the designer (`ChoosingDesignDrawsTheRealForm`).

Found while doing it: the old host put the form it loaded on the user's screen (F155), and its inspector
answered with placeholders (F156). Measured: loading the main form takes about 0.4 s and painting it 0.1 s
in the Debug host; the host starts on demand, so window creation is untouched.

Tests: 27 new, three switcher tests rewritten for `Code | Design | LFM`; 3589 in all.

**Window check for Phase 1**, in TyFPCode built from `feature/0.9-designer-real-forms`:
1. Open `ide/tyfpcode.mainform.pas`: the tab opens on Code and no designer starts; the switch at the
   bottom left reads `Code | Design | LFM`.
2. Choose Design (or press F12): after a moment the real main form appears, title bar and buttons drawn
   by TyControls; nothing flashes on the desktop or the taskbar. F12 goes back to Code.
3. In Design, click the Search button in the form's title bar: it gets selection handles and the panel on
   the right lists its real properties (Width, Height, Caption...).
4. Open `src/ui/tyfpcode.ui.problemsframe.pas` and choose Design: the Problems frame is drawn, filter box,
   check boxes and all.
