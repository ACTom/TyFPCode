# Steering a stopped program — plan

**Goal:** threads, restarting, moving the next statement and changing strings, as the customer approved them.

**Spec:** [`2026-12-25-tyfpcode-debugger-control-design.md`](../specs/2026-12-25-tyfpcode-debugger-control-design.md)

**Branch:** `feature/0.9-debugger-control` from `main` at `1890d60`; version 0.9.433.0 when product code is complete.

**How:** carried out in this session, one task after the other, each with its test first. Building and testing happen in
the copy `build/w`, since the customer may run the programs of the checkout at any time. One review by a fresh reader and
one gate at the end.

## Constraints

- Verbs, events and fields of the protocol are appended, never inserted. Every answer carries its Stop Epoch.
- `src/debug` sees neither LCL nor `src/lang`; FpDebug stays in `worker/debugadapter`.
- The window waits for nothing. Three `TATSynEdit` hosts, no new memo, no new native LCL control.
- Functions of the program are called in the thread that stopped, for one second at most.
- User text is a `resourcestring` or stands in an `.lfm`.

## Review focus

Inputs the design implies and that bite soonest:

1. A thread that ends between two stops while it is looked at: the view goes back to the stopped thread.
2. A program that is ended by hand while a restart waits for its end: it starts once and not twice.
3. An arrow dropped on its own line, outside the text, or after the program went on: nothing happens.
4. A new string that is empty, or that replaces an empty one: `nil` and not a pointer to nothing.
5. A property whose write function changes something else than asked: the line shows what the read function says.

## Tasks

### 1. The adapter tells of threads

- `src/debug/tyfpcode.debug.payload.pas`: `TTyDebugThread` (Number, Name, ClassName_, FunctionName, FileName, Line,
  IsOwn, IsStopped), `EncodeDebugThreads`, `DecodeDebugThreads`. `src/debug/tyfpcode.debug.protocol.pas`: `dbgThreads`,
  `dbgMoveTo` at the end of `TTyDebugVerb`.
- `worker/debugadapter/tyfpcode.debugadapter.stacks.pas`: `FillStack(AProcess, AThread)`: with the tables of Windows for
  64 bit, else as FpDebug does it.
- The engine answers `dbgThreads`; `dbgStack`, the verbs of the values, `dbgSetValue` and the steps look at the thread
  of the request, 0 being the one that stopped. A number of the book keeps its thread. Calls stay in the stopped one.
- `tests/fixtures/debug/threads.lpr`; `tests/integration/test_debugthreads.pas`, 64 and 32 bit: `EveryThreadIsTold`,
  `AWaitingThreadIsFoundAtItsLine`, `LocalsOfAnotherThreadAreRead`, `AStepGoesOnInTheThreadThatIsLookedAt`,
  `FunctionsAreCalledInTheStoppedThread`, `AThreadThatIsGoneIsRefused`.

### 2. The client and the model of the call stack

- `TTyDebugClient`: `Threads`, `AskThreads`, `AskStack(AThread)`, `FramesOf(AThread)`, `Thread` (the one looked at, sent
  with each request; the stopped one after each stop).
- `src/debug/tyfpcode.debug.callstack.pas`, `TTyCallStack`: lines of the kinds thread, frame, external code and system
  threads; what is open; what has to be asked. No line for the thread when it is the only one of its own.
- `tests/unit/test_callstack.pas`: `OneThreadShowsOnlyItsFrames`, `ThreadsHaveALineEach`, `TheStoppedOneComesFirst`,
  `FramesOfAThreadAreAskedWhenItOpens`, `ExternalCodeSharesALine`, `SystemThreadsShareALine`, `WhatWasOpenStaysOpen`.

### 3. The call stack in the window

- `StackTree` of `TTyRunDebugFrame` draws the model; a frame of any thread can be chosen; the line of state names the
  thread when it is not the stopped one.
- `tests/integration/test_mainform_values.pas`: a thread is opened by a click, its frame chosen, its locals shown.

### 4. The adapter moves the next statement

- Payload `TTyDebugMove` (FileName, Line, CrossesTry). The engine takes the first address of the line in the routine the
  thread is in and answers with an event `stopped` of reason `dsrMoved`, appended. Refusals as in the design.
- `src/lang/tyfpcode.lang.tryblocks.pas`: `SameTryBlock(AReadLine, AFrom, ATo)`.
- Tests in `test_debugthreads.pas` and `tests/unit/test_tryblocks.pas`.

### 5. Dragging the arrow

- `src/ui/tyfpcode.ui.arrowdrag.pas`: takes the presses in the gutter of the three editors on the line of the arrow.
  `Set Next Statement` in the menus of gutter and editor, command `workbench.debug.setnext`, `Ctrl+Shift+F10`.
- Tests with real mouse messages to the editor: drag, `Esc`, drop on a line without code, drop outside.

### 6. Restart

- `TAppController.RestartDebugging`: ends the program, waits for its end on the poll tick, then starts as before; a
  debugged test as that test. Command `workbench.debug.restart`, `Ctrl+Shift+F5`, a button beside Stop, the Run menu.
- Tests: it starts again after its end; ended by hand meanwhile it starts once; a failed build starts nothing; a changed
  source is built.

### 7. The adapter changes strings and properties

- `worker/debugadapter/tyfpcode.debugadapter.texts.pas`: places a text in the program in the shape of each kind of
  string and lets the program assign it. `ParseTypedText` in `src/debug` reads what was typed.
- Published properties through the write function of the type information, public ones through the name the scanner of
  the source finds: `TTySymbolProperty` and `TTyDebugProperty` get `Writer`.
- `CanChange` for strings, character arrays and properties with a write function.
- Tests, 64 and 32 bit: every kind, shared texts, empty texts, Chinese, too long, a character the code page lacks,
  a write function that raises, one that hangs, a program that ends without lost memory.

### 8. Editing in the window

- The line edits what `CanChange` allows; a long text opens whole. Values of other lines are read again afterwards.
- Tests: `Caption` changed with `F2` in Locals, in Watch and in Evaluate.

### 9. The end of a routine

- Step Over at the end of a routine with strings does not go back to `begin`, if FpDebug allows it.

### 10. The end of the round

- Measures of the design, mutations, a fresh reader, records in `docs/status/current.md` and `docs/acceptance/stage-3.md`
  with the steps of the window check, version 0.9.433.0, the gate, the Release build.
