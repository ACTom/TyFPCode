# Looking into a stopped program — implementation plan

**Goal:** the debugger of the side bar opens any value, shows objects as what they are, reads properties and takes
real expressions as watches.

**Spec:** `docs/specs/2026-12-25-tyfpcode-debugger-design.md`, approved on 2026-12-25.

**Architecture:** the adapter describes a value in one line and hands out a number for what can be opened. A model
without LCL (`TTyValueTree`) holds the lines of a tree, keeps what is open across stops and says what to ask next.
One presenter (`TTyValueTreeView`) draws that model on a `TTyTreeView`; Locals, Watch, Evaluate and the popover
over the editor all use it.

**Branch:** `feature/0.9-daily-use-fixes`, executed in this session.

## Constraints

- Verbs, kinds and states are appended, never inserted. Nothing waits for the adapter; an answer of an older Stop
  Epoch is dropped.
- FpDebug stays under `worker/`. `src/debug` sees neither LCL nor `src/lang`.
- Resting the pointer, conditions of breakpoints and the first look at a value call nothing in the program.
- The tests of the adapter drive the real one with `tests/fixtures/debug`; the suites of the window use the real
  adapter too. Each regression test is proved by a mutation.
- No `TTyMemo` or `TTyEdit` more on the main form than the pinned counts allow.

## Tasks

| # | What | Files | Proved by |
| --- | --- | --- | --- |
| 1 | Calling a function of the stopped program: a limit of one second, only the stopped thread, breakpoints passed over, the state restored, a second call after one that hung | new `worker/debugadapter/tyfpcode.debugadapter.calls.pas` | a fixture with a property that raises, one that hangs and one that works, 64 and 32 bit |
| 2 | The line of a value: `TTyDebugVariable` gets real type, expression, kind, number, count and flags; verbs `dbgOpen`, `dbgRead`, `dbgDeclared` | `src/debug/tyfpcode.debug.payload.pas`, `.protocol.pas` | round trips |
| 3 | Short descriptions, real classes, opening records, arrays in hundreds, pointers, objects with `inherited`, numbers that end with the stop | new `worker/debugadapter/tyfpcode.debugadapter.values.pas`, engine | one test for each row of the design's table |
| 4 | Properties: published from the program, those that read a field, public ones by the read function's name; read on demand | new `worker/debugadapter/tyfpcode.debugadapter.properties.pas` | published, public, inherited, indexed, raising, hanging |
| 5 | Expressions: properties anywhere, the real class without a cast, formats, written-out calls | `values`, engine | a table of expressions with their answers |
| 6 | Read functions from the source, one unit at a time on a thread | `src/lang/tyfpcode.lang.symbolscan.pas`, new `src/lang/tyfpcode.lang.propertyreaders.pas` | classes with overridden, promoted and indexed properties |
| 7 | The model: lines in place, open nodes kept per routine, changes, what to ask first | new `src/debug/tyfpcode.debug.valuetree.pas`, client | a hand-written source of answers |
| 8 | The controller owns the trees of Locals and Watch and answers for missing classes; the switch in the settings | `src/app/tyfpcode.app.controller.pas`, `src/core/tyfpcode.core.options.pas` | the real adapter through the controller |
| 9 | The presenter: columns, hints for cut text, fitting a column, red and grey, editing, the menu with View As | new `src/ui/tyfpcode.ui.valuetree.pas` | window tests, pictures in both themes |
| 10 | The view: Locals and Watch as trees, Call Stack and Breakpoints with columns, hits, widths kept, the bar's own width for debugging | `src/ui/tyfpcode.ui.debugframe.*`, `.debugdesk.pas`, main form | window tests |
| 11 | Evaluate/Modify on `Ctrl+F7`, the popover over the editor | new `src/ui/tyfpcode.ui.evaluateframe.*`, `.debugtip.pas`, `.codehints.pas` | window tests |
| 12 | The measures of the design, mutations, a review by a fresh reader, the records, 0.9.432.0, every suite, a Release build for the window check | `docs/` | the numbers in `docs/acceptance/stage-3.md` |

## Review focus

- An object whose memory is no object: a freed or never assigned variable must give an error, not a hang.
- A list that is changed by reading it, a property that shows a dialog, a property that needs another thread.
- Two classes of one name, a private field of one name in two ancestors.
- A program without debug information for the LCL.
- Stepping quickly while many nodes are open.
