# TyFPCode Stage 2 acceptance record — self-hosting

**Plan:** [`2026-11-06-tyfpcode-stage-2-self-hosting.md`](../plans/2026-11-06-tyfpcode-stage-2-self-hosting.md).
**Design:** [`2026-10-27-tyfpcode-takeover-restructure-design.md`](../specs/2026-10-27-tyfpcode-takeover-restructure-design.md),
Stage 2 and S9.

Stage 2 is judged by the implementer, using TyFPCode on TyFPCode. Each task lands on its own branch and
merges when green; this one record collects them. Findings are numbered in
[`docs/status/current.md`](../status/current.md), which carries their full text.

## Task 1 — restore the Project on restart (F124)

**Version:** `0.9.404.0`. **Branch:** `feature/0.9-restore-project`, cut from `main` at `ab37189`.

The session file named the open Documents and the active one, never a Project, so after a restart the
Documents came back and Pascal navigation asked for a project. Now the session also names the open
Project Groups and the active Project, and a window that adopts the workspace opens them before it
restores the Documents.

- `TTySession` saves `group.N` and `project` beside `open.N`; a session written before them loads and
  names none.
- `TAppController.RestoreProject` makes a project active without opening its main unit, so a main unit
  the user had closed stays closed; `OpenProject` still opens it.
- The window saves the session as soon as a project or group opens, not only on close.
- Nothing is restored over a project or group the user has just opened.
- A group or project that has gone is named in a notification, and the Documents still open.

Tests: two in `TSessionTests`, one in `TControllerTests`, six in `TMainFormSessionTests`; the
suite's floor moves from 3455 to 3464.
Mutations: each was made on its own, rebuilt, and run against the tests listed; every one failed for
the reason given, and the tree was restored from git after each.

| Mutation | Caught by |
| --- | --- |
| `Save` writes an empty `project` | `TheProjectAndItsGroupsSurviveARestart`, `ARestartReopensTheProjectBeforeItsDocuments`, `OpeningAProjectNamesItInTheSessionAtOnce` |
| `Load` skips the groups | `TheProjectAndItsGroupsSurviveARestart`, `ARestartReopensTheGroupAndItsActiveProject` |
| `RestoreProject` opens the main unit | `RestoringAProjectMakesItActiveAndOpensNoDocument`, `ARestoredProjectLeavesItsClosedMainUnitClosed` |
| The window never restores the project | `ARestartReopensTheProjectBeforeItsDocuments`, `ARestartReopensTheGroupAndItsActiveProject` |
| No save when a project opens | `OpeningAProjectNamesItInTheSessionAtOnce` |
| No notification for a project that has gone | `AProjectThatHasGoneIsNamedAndItsDocumentsStillOpen` |
| No Projects view refresh after the restore | `ARestartReopensTheProjectBeforeItsDocuments` |
| No guard for a project opened on purpose | `AProjectOpenedOnPurposeWinsOverTheSessionsProject` |

`ASessionSavedBeforeProjectsWereNamedNamesNone` passed before the change too: it keeps older session
files loading, and no mutation of this change breaks it. `AProjectOpenedOnPurposeWinsOverTheSessionsProject`
was added after the guard it pins, when the guard turned out to have no test; the last mutation shows it
fails without the guard.

Found while doing it: the workspace is the folder of the first file opened, so a restart restores the
session only when the first thing opened is in that same folder; the Start Center lists recent files, not
recent workspaces (F146).

**Gate:** `tools/gate.ps1` passed at git `467dff1`, 0.9.404.0, 3464 tests, 0 errors, 0 failures, on its
first run, on 2026-12-18. The untracked `fpctest*.tmp` files in `tests/fixtures/lpi` now number 73 (F140).
**Window check:** passed by the customer on 2026-12-18. **Accepted** 2026-12-18. Looked at:
1. Open `ide/tyfpcode.lpi`, open a unit beside it, close the window. Start again and open that unit from
   Welcome's recent list: the Projects view shows the project, the Outline fills, and the Documents are
   the ones left open.
2. Close the main unit's tab before closing the window: after the restart it stays closed.
3. Open `tyfpcode.lpg`, make another project in it active, close the window. Start again and open a file
   from the repository root: the group is back with that project active.
4. Rename the `.lpi` while the window is closed, start again and open the unit: a notification names the
   missing project and the Documents still open.

## Task 2 — Pascal navigation without a Project (F125)

**Version:** `0.9.405.0`. **Branch:** `feature/0.9-lone-file-navigation`, cut from `main` at `f66b5a9`.

A Pascal file opened without a project got no Outline, completion, definition or references: the
controller refused anything without a project, and an analysis context without a project path counted
as incomplete. Now, when no project owns the active document and it is Pascal, it is analysed from its
own folder with the compiler's defaults.

- `TTyAnalysisContextBuilder.FromLoneFile` makes the file's folder the root, the unit and include path
  and the one source directory, and names no project. Two files in one folder share a context, so a
  switch between them keeps the worker.
- `TTyAnalysisContext.IsComplete` accepts a context that names no project but has a root.
- References and rename in a lone file search the Pascal units beside it (`LoneFileScope`), not
  subfolders and not include files.
- A tab that is not Pascal keeps the lone context and its worker; a text file with no project is still
  refused with the old message.
- Closing a project asks for its main unit's outline again, now as a lone file.

Two defects found on the way are fixed in their own commits:
- F147: a worker started by a switch of analysis context was sent none of the open documents, so every
  request met `the worker holds no mirror for`. Lone files switch context with their folder, which made
  it common; any switch of build mode, target or active project already did it.
- F140: the worker ran in the folder it analyses, where CodeTools writes its `fpctestN.tmp` probes and
  where Windows then refuses to delete the folder. With lone files that would be any folder a `.pas`
  was opened from; the whole-suite run lost `TheWorkbenchStillConstructsExactlyOneCodeEditor` to it. The
  worker now runs in `%TEMP%\tyfpcode-langworker`.

Inherited tests changed, each named in a ruling in `docs/status/current.md`:
`NoLanguageRequestIsIssuedWithoutAProject` (a lone `.pas` refused) became
`NoLanguageRequestIsIssuedForAFileThatIsNotPascal`; `ClosingAProjectStopsAnalysing` became
`ClosingAProjectLeavesItsMainUnitAnalysedAlone`; twenty-one controller tests that counted every process
now count those beside the language worker; `PreBuildHookRunsBeforeTheCompilerStarts` now queues the
hook's exit on the hook's runner rather than the last one created, which had become the worker.

Tests: four in `TLangContextTests`, five new and two rewritten in `TControllerTests`, two in
`TLangClientTests`, one against the real worker in `TLangWorkerTests`; the suite's floor moves from 3464
to 3476. The real-worker test failed first on the worker built before the change, which refused a
context without a project, and passed once the worker was rebuilt.

Mutations, each made alone, rebuilt (the worker too where it shares the unit), run against the tests
listed, and restored from git:

| Mutation | Caught by |
| --- | --- |
| `IsComplete` requires a project path again (worker rebuilt) | `ALoneFileIsAnalysedFromItsOwnFolder`, `ALoneFileContextResolvesADefinitionBesideIt` |
| `FromLoneFile` sets no unit path | `ALoneFileIsAnalysedFromItsOwnFolder` |
| `LoneFileScope` takes include files | `ALoneFilesScopeIsThePascalUnitsBesideIt` |
| `.pas` is not Pascal | `PascalSourcesAreKnownByTheirExtension`, `ALonePascalFileIsAnalysedFromItsOwnFolder` |
| `LanguageAvailable` requires a project again | `ALonePascalFileIsAnalysedFromItsOwnFolder`, `GoToDefinitionInALoneFileAsksTheWorker` |
| A text tab rebuilds the context | `ATabThatIsNotPascalKeepsTheWorkerRunning` |
| The controller never builds a lone context | `ALonePascalFileIsAnalysedFromItsOwnFolder` |
| References get no lone scope | `ReferencesInALoneFileSearchTheUnitsBesideIt` |
| Mirrors are sent only with a project | `ALonePascalFileIsAnalysedFromItsOwnFolder` |
| Closing a project keeps the outline's bookkeeping | `ClosingAProjectLeavesItsMainUnitAnalysedAlone` |
| No resend after a context switch | `AWorkerStartedByAContextSwitchIsSentEveryOpenMirror` |
| A text file counts as Pascal | `NoLanguageRequestIsIssuedForAFileThatIsNotPascal` |
| A switch of folder is ignored | `ALoneFileInAnotherFolderMovesTheAnalysisThere` |
| The worker runs in the analysed folder | `TheWorkerRunsInAFolderOfItsOwn`, `TheWorkbenchStillConstructsExactlyOneCodeEditor` |

`NoLanguageRequestIsIssuedForAFileThatIsNotPascal` passed before the change too; it keeps the refusal
for a file that is not Pascal. Not tested: a folder holding thousands of units. `LoneFileScope` lists
the folder once per references or rename request, on the UI thread, and the worker parses units only as
a request needs them.

**Gate:** `tools/gate.ps1` passed at git `a35207a`, 0.9.405.0, 3476 tests, 0 errors, 0 failures, on its
second run, on 2026-12-19. The first, at `0d58a89`, lost only `AClickOnTheTitleBoxThatClosesItDoesNotReopenIt`:
the cursor was found at 1280,1035 after the test had put it at 1146,271, while the session had seen no
input for 56 minutes; the test passed alone three times out of three (F142's pattern). Both runs left
the 76 `fpctest*.tmp` files in `tests/fixtures/lpi` at 76.
**Window check:** passed by the customer on 2026-12-19. **Accepted** 2026-12-19. Looked at:
1. With no project open, open a `.pas` from a folder of units, such as `src/core/tyfpcode.core.session.pas`
   from a fresh start: the Outline fills, F12 on a type from another unit in that folder jumps there,
   completion offers its identifiers, and Find References lists uses in the units beside it.
2. Switch to a `.md` or `.txt` tab and back: the Outline comes back without a pause.
3. Open a project, close it: the main unit left open still has its Outline.
4. Open a `.pas` from a scratch folder, use F12 there, close TyFPCode: the folder holds no
   `fpctestN.tmp` and Explorer deletes it at once.

## Task 3 — open and build TyFPCode in TyFPCode

**Version:** `0.9.406.0`. **Branch:** `feature/0.9-self-host-trial`, cut from `main` at `e465033`.

The task is "what breaks when you try". A probe drove the real `TMainForm` headless: open
`tyfpcode.lpg` and `ide/tyfpcode.lpi`, open the main form, go to a definition in another package, list
references, build Debug and Release, open a diagnostic from a package unit. Four things broke; each is
fixed in its own commits and recorded in `docs/status/current.md`.

- F148: the group loaded ten projects and no packages, and the main form could not see `tyfpcode_core`.
  A project now loads the packages its `.lpi` gives a default file for, and the analysis gets the
  folders of every package it needs, found through Lazarus's package links where there is no default.
- F149: the main form's Outline failed on the `…` in a `resourcestring`, because the language worker
  read its input in code page 936. Its standard streams are UTF-8 now.
- F150: the Debug build had shown 1601 of 7213 lines after 23 minutes. The Problems render was about
  P²·U per poll; it now groups once. Build output and Problems renders are paced while a build streams,
  because `TTyMemo` appends (R29) and `TTyTreeView` rebuilds (R30) cost time in proportion to their
  content.
- F146: a file reopened after a restart rejoins the workspace whose session listed it, the latest saved
  if several do. The Start Center still lists recent files rather than Workspaces; that part stays open.

Measured in the window after the fixes, on TyFPCode's 228 units: the group opens in 0.9–1.0 s; a
definition in another package lands in 0.6–0.7 s; references list 133 rows in 1.0–1.1 s; a Debug build
that recompiles every package takes 124 s and a Release one 141 s (lazbuild alone: 118 s); the first
Problems row from a package opens `src/core/tyfpcode.core.document.pas`. The references measurement
decides S9: no index is needed, and `G0-E` conjuncts 4 and 5 are retired by a ruling.

These timings were taken while a helper process the implementer had left running held one processor
core busy, found and stopped during Task 5; the comparisons stand, and absolute times may be lower.

Two TyControls costs went to `docs/tycontrols-requests.md` with their measurements before the
workarounds: R29 (`TTyMemo`, 13 ms per five-line append at 500 lines, 46 ms at 2000) and R30
(`TTyTreeView`'s items, 598 ms to rebuild 2000 nodes).

Tests: eleven new — one against the real worker in `TLangWorkerTests`, one in `TProjectTests`, two in
`TPackageTests`, one in `TLangContextTests`, four in `TControllerTests`, one in `TWorkspaceTests`, one in
`TProblemsViewTests`; the suite's floor moves from 3476 to 3487. Each failed first: the worker test on
the worker built before the change, the Problems test at 17,281 ms against its 500 ms budget, the
workspace test against the first rule tried, under which `%TEMP%`'s saved session took the file, the
pacing tests on their own assertions.

Mutations, each made alone, rebuilt, run against the tests listed, and restored from git:

| Mutation | Caught by |
| --- | --- |
| The analysis gets no package folders | `APackagesFoldersReachTheWorker` |
| Opening a project loads no default packages | `OpeningAProjectLoadsThePackagesItSaysWhereToFind` |
| A package's own requirements are not followed | `AProjectReachesTheFoldersOfEveryPackageItNeeds` |
| Global package links win over the user's | `PackageLinksPreferTheUserLinkThenTheLazarusOne` |
| A file never joins a workspace above | `AFileJoinsTheWorkspaceWhoseSessionLastListedIt` |
| The farthest listing session wins, not the latest | `AFileJoinsTheWorkspaceWhoseSessionLastListedIt` |
| The Problems grouping ignores the project scope | `OpeningAProjectNarrowsProblemsToProjectFiles`, `ContextPlusProjectScopeCompose`, `FullContextPlusProjectScopePlusProfileCompose` |
| Output is never held back | `ChunksInsideOnePaceReachTheOutputTogether` |
| Held output is never flushed by a poll | `ChunksInsideOnePaceReachTheOutputTogether` |
| Held output is not flushed before the completion line | `ChunksInsideOnePaceReachTheOutputTogether` |
| A new operation inherits the last one's pace | `ARunLeavesTheBuildChannelsRows` |
| The Problems pace is due only after more than a second | `ProblemsRenderAtMostOnceASecondWhileBuilding` |

Not tested in the suite: the main form's use of the Problems pace (a ruling), and the window builds
themselves, which the probe measured and the window check repeats.

## Task 4 — rebuild while running

**Version:** `0.9.407.0`. **Branch:** `feature/0.9-rebuild-while-running`, cut from
`feature/0.9-self-host-trial` at `1a844d6`.

The spike came first, with a small program: linking over the running `.exe` failed with
`Can't create object file: sleeper.exe (error code: 5)`; renaming the running `.exe` aside succeeded, the
next build linked, and the old process kept running. That decided the approach against running from a
stable copy, which would have had to copy every worker as well.

- `tyfpcode.core.setaside`: an artifact a running process holds (it cannot be opened for writing) moves
  to `<artifact>.old`, or `.old2` and on when an earlier copy still runs. A build that leaves no artifact
  gets the old one back. Copies nothing holds are removed, but only beside an artifact that exists, and
  only names of exactly that form.
- Every place the controller starts the compiler goes through `StartCompilerRunner`: it removes idle
  copies, moves the running artifact aside and says so in the build output, then starts the build.
  Finishing or abandoning a build puts the old artifact back when the build left none, and says so.
- The controller knows which executable runs and with which switches. A build that publishes exactly that
  executable makes Relaunch available; `Relaunch` starts it through an ordinary process session, which
  has no job object, and detaches it.
- The window registers `Relaunch TyFPCode` in the Command Center (disabled, with the reason, until a
  self-rebuild), and after a successful self-rebuild shows a toast that stays until closed; clicking it
  asks about unsaved documents, saves the session, relaunches with the active document so the new window
  rejoins the workspace, and closes. Starting TyFPCode removes copies of itself nothing holds any more.

Tests: thirteen new — eight in `TSetAsideTests` (a new suite, registered in the program and the project),
three in `TControllerTests`, two in `TMainFormSessionTests`; the floor moves from 3487 to 3500. The
set-aside and controller tests run a real copy of the test program in its `--ty-tree-sleeper` mode, so
"in use" is the real loader's lock, not a simulation. The core and controller tests failed first on their
own assertions; the two window tests were written with the window code and are proven by the mutations
below, as is `AFileThatOnlyStartsLikeACopyIsLeftAlone`, added when the first round left a mutation alive.

| Mutation | Caught by |
| --- | --- |
| Nothing is ever in use | `ARunningArtifactIsMovedAsideSoANewOneCanBeWritten` and two more |
| Copies are removed with no artifact beside them | `AnOldFileWithNoArtifactBesideItIsLeftAlone` |
| A restore replaces a new build | `ABuildThatWroteANewArtifactKeepsIt` |
| Any name starting with `.old` counts as a copy | `AFileThatOnlyStartsLikeACopyIsLeftAlone` |
| The build does not move the artifact aside | `ABuildMovesTheRunningArtifactAsideAndKeepsTheNewOne` |
| A finished build does not restore | `AFailedBuildPutsTheRunningArtifactBack` |
| A build does not clear idle copies | `ABuildMovesTheRunningArtifactAsideAndKeepsTheNewOne` |
| Any successful build offers a relaunch | `RebuildingTheRunningExecutableOffersARelaunch` |
| The relaunched process is not let go | `RebuildingTheRunningExecutableOffersARelaunch` |
| The Command Center has no Relaunch | `RelaunchWaitsForABuildThatReplacedItself` |
| Relaunch reopens no document | `RelaunchReopensWhatBringsTheWorkspaceBack` |

Not tested in the suite: the real TyFPCode relaunching itself, which would open a second window; the
window check covers it.

## Task 5 — a real debugger

**Version:** `0.9.408.0`. **Branch:** `feature/0.9-real-debugger`, cut from
`feature/0.9-rebuild-while-running` at `e1524d8`.

The spike came before the task: a probe adapter, built against copies of the installed FpDebug units,
exercised launch, breakpoints, stepping, stack, locals, evaluation, pause, kill and Pascal exceptions on
this machine and produced the guide the engine follows. Its main warnings all held: the debug loop must
stay on the thread that started the program, the debuggee inherits the adapter's pipes unless redirected,
breakpoints set before the process exists stay pending, and a Pascal `raise` is invisible unless
`FPC_RAISEEXCEPTION` carries a breakpoint.

- The protocol gained, append-only, the verbs `pause`, `step-over`, `step-into`, `step-out` and
  `breakpoints`, an `event` field for `stopped` and `exited`, and typed payloads in
  `tyfpcode.debug.payload` (launch, stop, frames, variables, breakpoint states, value, exit code). Nothing
  in `src/` names the backend.
- `tyfpcode.debugadapter.fpengine` runs FpDebug in one debug thread; the program reads requests on the main
  thread, which may only pause or stop a running program. Breakpoints are kept per file and applied when
  the process appears, at once when stopped, and through a brief pause while running. Stops report the
  reason, thread, file, line, routine and, for an exception, its class and message.
- `--backend=stub` keeps the old stub for tests. `--selftest` names the linked controller.

Measured on TyFPCode's own Debug build, a 115 MB executable, from a script driving the adapter: the first
breakpoint in `tyfpcode.lpr` stops 1.7 s after launch; continuing to `TMainForm.FormCreate` takes 0.1 s;
its stack, eight frames through the LCL and TyControls with parameters, comes back at once; its locals in
0.17 s; `Self.Name` evaluates to `'MainForm'` and `Self.Width` to `1100` in 0.01 s; step over and
terminate work, and nothing is left running. No window appeared, because the run ended before
`Application.Run`.

Defects found in the new code on the way, each fixed before it was committed or in its own commit:
- Locals were 951 KB with bytes that are not UTF-8, which broke a strict reader: values are cut at 4096
  characters and made valid UTF-8.
- When the client vanished, the next write failed, the debug thread died and the destructor ran the debug
  loop on the wrong thread, spinning for minutes: three independent layers now prevent it.
- A path that is not ASCII reached FpDebug mangled and crashed its loader with an access violation, and so
  did a missing program: the adapter is UTF-8 throughout and refuses a missing program by name.

Tests: twenty-five new — fifteen in `TDebugWorkerTests` (a new suite against the real adapter and a
fixture program the suite compiles with `-gw3`), eight in `TDebugPayloadTests` (new), two in
`TDebugProtocolTests`; the floor moves from 3500 to 3525. All failed first against the stub or the code
before each fix. `TheStubBackendStaysAvailable` passed before the change, as a guard. The worker suite ran
clean six times in a row in about six seconds each, leaving no process behind.

| Mutation (adapter rebuilt each time) | Caught by |
| --- | --- |
| Long values are not cut | `AValueTooLongToShowIsCut` |
| A breakpoint edit while running applies nothing | `ABreakpointSetWhileRunningIsHit` |
| No breakpoint on `FPC_RAISEEXCEPTION` | `ARaisedExceptionStopsWithItsClassAndMessage` |
| The program's output is not redirected | `StepsAndContinueRunTheProgramToItsEnd` |
| The adapter's code pages stay the system's | `AProgramInAFolderWithAChineseNameRuns` |
| No check that the program exists | `ALaunchOfAMissingProgramIsRefusedByName` |
| `Utf8Safe` changes nothing | `TextThatIsNotUtf8IsMadeSafe` |
| The writer raises, the thread frees nothing, the destructor runs the loop | `AClientThatGoesAwayLeavesNothingRunning` |

The last row needed all three at once; each alone left the test green, which is the redundancy a ruling
records. Not tested here: the window, which is Task 6.

## Task 6 — debugging in the window

**Version:** `0.9.409.0`. **Branch:** `feature/0.9-debug-in-window`, cut from `feature/0.9-real-debugger`
at `3daf3bd`.

- `TTyDebugClient` (`src/debug`, no LCL) runs the adapter, sends requests with correlation ids, keeps the
  state (starting, running, stopped, exited, failed), drops answers about an earlier stop, and never waits:
  everything happens on the poll. The adapter now also reports breakpoint states once the program exists,
  through a new `breakpoints` event.
- The controller keeps breakpoints per file, starts debugging the same build Run would launch (the checks
  moved into `ResolveLaunchTarget`), streams the program's output file into the Run channel, and on every
  stop opens the file at its line and asks for the stack and the locals of the top frame. Run waits while
  a program is debugged; an adapter that dies is reported once.
- The window: a Run and Debug tool window in the side bar (`TTyRunDebugFrame`, a designer frame) with a
  `TTyToolBar`, Variables in a `TTyValueListEditor`, the Call Stack in a `TTyDrawGrid` and Evaluate in a
  `TTyMRUComboBox`, all four new to the project; gutter clicks and F5 set breakpoints, shown as red dots;
  the current line gets an arrow and a tint; Command Center commands with reasons when disabled.
- F151, found adding the keys: the shortcuts the workbench lists did nothing in the window. A dispatcher
  now sends them, and Ctrl+S saves.

Proved end to end twice with the real lazbuild and the real adapter: through the controller
(`RealDebuggingStopsAtABreakpointInAProject`, 3.3 s) and through the window
(`DebuggingInTheWindowShowsTheLineStackAndLocals`, 2.5 s), which builds a staged project, presses Shift+F9,
sees the current-line mark, the routine on the stack, the parameter and the local among the variables,
evaluates `ACount * 3` to `12`, steps with the toolbar and stops with it.

Tests: twenty-six new — ten in `TDebugClientTests` (new), eight in `TControllerTests`, one each in
`TDebugWorkerTests` and `TControllerBuildIntegrationTests`, six in `TMainFormDebugTests` (new); the floor
moves from 3525 to 3551. The client tests and `CtrlSSavesTheActiveDocument` failed first on their
assertions; the controller and window tests were written with their code and are proven by the mutations
below. A first draft of the view added two memos and broke the Gate 0 test that counts them; the view was
changed, not the test.

| Mutation | Caught by |
| --- | --- |
| The gutter click is not wired | `AGutterClickTogglesABreakpointAndMarksIt` |
| Breakpoints get no gutter mark | `AGutterClickTogglesABreakpointAndMarksIt` |
| F5 is not dispatched | `F5TogglesABreakpointOnTheCaretLine` |
| Stepping is always enabled | `TheDebugCommandsWaitForASession` |
| The locals are not shown | `DebuggingInTheWindowShowsTheLineStackAndLocals` |
| The current line is not marked | `DebuggingInTheWindowShowsTheLineStackAndLocals` |
| A stop does not move the caret | `AStopOpensTheFileAtItsLineAndAsksForTheStackAndLocals` |
| A stop does not ask for the stack | `AStopOpensTheFileAtItsLineAndAsksForTheStackAndLocals` |
| The program's output is not read | `TheDebuggedProgramsOutputReachesTheRunChannel` |
| Run is allowed while debugging | `RunWaitsWhileAProgramIsDebugged` |
| An adapter failure is not reported | `ADebugAdapterThatDiesIsReported` |
| The breakpoints are not handed to the client | `DebuggingLaunchesTheBuiltProgramWithItsBreakpoints` |
| A toggle never clears | `ToggleBreakpointAddsAndRemovesALine` |

Not tested: breakpoints across a restart (not kept yet), and the look of the marks, which the window check
judges.

## Task 7 — decide the remaining unreachable methods

**Version:** `0.9.410.0`. **Branch:** `feature/0.9-unreachable-methods`, cut from
`feature/0.9-debug-in-window` at `ae935e6`.

A scan of `TMainForm`'s public methods found 150 that nothing in the program calls. 92 are test seams and
one is called from the program file. The other 57, with `DebugEvaluate`, which the scan missed because the
controller has a method of that name, were decided by group; each decision is a
ruling in `docs/status/current.md`, and `CLAUDE.md` now holds the rule that a method no window path
reaches does not count as delivered.

| Group | Methods | Decision |
| --- | --- | --- |
| `Debug*` | 3, and the text debug view | Deleted, with their four tests; Task 6's Run and Debug view replaced them |
| `OpenKeybindings`, `OpenOperations` | 2 | Wired: Keyboard Shortcuts in the Command Center; the Operations command goes through `OpenOperations` |
| `Designer*` | 22, two of them test hooks for the designer | Moved to Stage 3, with design-time packages |
| `Ext*`, `Sdk*` | 8 | Moved to Stage 3, with the extension surface (S8) |
| `Test*`, `Diag*` | 11 | Moved to Stage 3 |
| `Ops*` | 12 | Moved to Stage 4, with the licence manifest and release gates |

The overlay of key bindings now lists the seven debug commands as well; two inherited tests count 28
commands instead of 21.

Tests: one new (`TheCommandCenterOpensTheKeyboardShortcuts`), four deleted with the debug view, two
inherited counts changed; the floor moves from 3551 to 3548. Mutations: removing the command's mapping
fails `TheCommandCenterOpensTheKeyboardShortcuts`; leaving the step-over binding out fails
`TheOverlayListsEveryShippedCommand`.

## Tasks 3 to 7 together

The five tasks sit on five branches stacked in order: `feature/0.9-self-host-trial`,
`feature/0.9-rebuild-while-running`, `feature/0.9-real-debugger`, `feature/0.9-debug-in-window` and
`feature/0.9-unreachable-methods`. Each carries its own version, records and mutations; the gate and the
window check are run once for all of them, at the customer's request, and the branches merge in that order
after sign-off.

Stage 2's goal now holds in the implementer's hands: TyFPCode opens `tyfpcode.lpg`, navigates across its
packages, builds itself in both modes from the window, debugs a program with breakpoints, stepping, the
stack, locals and evaluation, and relaunches itself after rebuilding. Task 8, living in it, is use rather
than a change; what it turns up becomes findings.

**Gate:** `tools/gate.ps1` passed at git `dd2c8af`, 0.9.410.0, 3548 tests, 0 errors, 0 failures, on its
second run, on 2026-12-19, in 20 minutes. The first run, at `87e0153`, lost `StagedFormFiltersToOneRow` and
`InvokingFormSelectsThroughTheSelectionPathAndDismisses` to a recent file that a window probe stopped by
force had left in the test program's settings (F137); `4ff56b2` starts the Command Center suite with no
recent files. The untracked `fpctest*.tmp` files in `tests/fixtures/lpi` stay at 76 (F140).
**Window check:** passed by the customer on 2026-12-19. **Accepted** 2026-12-19; the five branches merge
in order.

**Window check for Tasks 3 to 7**, in TyFPCode built from `feature/0.9-unreachable-methods`:
1. Open `tyfpcode.lpg`, then `ide/tyfpcode.mainform.pas`. F12 on `TAppController` lands in
   `src/app/tyfpcode.app.controller.pas`; Find References on a type lists its uses within a second or two.
2. Ctrl+F9 builds `ide/tyfpcode.lpi`. The Problems view stays responsive while hints arrive; opening a
   problem from a package unit opens that unit. Switch the build mode to Release and build again.
3. Close TyFPCode, start it, and open a recent `.pas` from `ide/` on the Start Center: the group, the
   project and the open files come back.
4. With TyFPCode running from `build/Debug/bin`, build `ide/tyfpcode.lpi` in Debug: the build output says
   the running `tyfpcode.exe` was moved aside, the build succeeds, and a toast offers a relaunch. Clicking
   it closes this window and opens the new build on the same workspace.
5. Debug a small console project: click the gutter (or F5) to set a red breakpoint, press Shift+F9. The
   program stops with an arrow on the line, the Run and Debug view shows the variables and the call stack,
   an expression typed into Evaluate and Enter shows its value, F8 steps, F9 continues, Ctrl+F2 stops.
6. Ctrl+S saves the active file. The Command Center's Keyboard Shortcuts lists the debug keys.

## After acceptance

Step 1 of the check above was wrong: F12 switches code and form, as the spec has it. After the merge the
customer reported three problems from the check; each is fixed on `feature/0.9-window-check-fixes`, one
commit each, at 0.9.411.0.

- **No mouse path to a definition (F152).** With Ctrl held, the identifier under the mouse is underlined in
  the link colour and the pointer is a hand; clicking it asks for its definition, and Ctrl+click no longer
  adds a caret. Four tests pin it; the definition request taken out of the click fails
  `CtrlClickGoesToTheDefinition`, Ctrl+click left as a new caret fails
  `CtrlClickMovesTheCaretInsteadOfAddingOne`, and the underline taken away on Shift instead of Ctrl
  fails `ReleasingCtrlTakesTheUnderlineAway`.
- **The design view offered `Add ""` (F153).** The action names the class the designer host's refusal
  names; without that reading `TheHostsRefusalNamesTheMissingClassInItsAction` fails. The main form stays
  unresolved, since drawing real forms is Stage 3.
- **A stalled window while building TyFPCode (F154).** Measured by replaying TyFPCode's own lazbuild output
  through the window. Three changes: a row is found in one pass over the problems
  (`OpeningTheLastProblemOfABigBuildTakesOnePass`, which fails on the old code after 266 s and on a row
  taken from the wrong place); the window regroups the problems only when they or the filter change
  (`AnIdlePollLeavesTheProblemsUngrouped` fails when the revision is left out of the signature); and the
  tree renders through `TTyTreeView`'s virtual mode with its nodes kept by position
  (`FourThousandProblemsRerenderInsideAPoll` takes 1188 ms with the old surface). The virtual surface has
  five contract tests of its own. R30 now records why the tree is slow: every structural change redoes the
  scroll bars.

Tests: fourteen new, none removed. The figures from the replay are in F154.

**Gate:** `tools/gate.ps1` passed at git `f37a7fe`, 0.9.411.0, 3562 tests, 0 errors, 0 failures, on its
second run, on 2026-12-20, in 17 minutes. The first run lost `EmptyPathEntrySearchesCurrentDirectory` in
teardown, its fake compiler still held by a probe (F142); the suite passed alone three times out of three.
That run left two `ppcx64.exe` probes, `-iTP` and `-iTO`, idle at 520 MB each with their parents gone
(F140); the second run left none.
**Window check:** passed by the customer on 2026-12-20. **Accepted** 2026-12-20; the branch merges.

**Window check after acceptance**, in TyFPCode built from `feature/0.9-window-check-fixes`:
1. Open `tyfpcode.lpg`, then `ide/tyfpcode.mainform.pas`. Hold Ctrl over `TAppController`: it is
   underlined and the pointer is a hand; releasing Ctrl takes both away. Ctrl+click it:
   `src/app/tyfpcode.app.controller.pas` opens at its declaration. F12 still switches code and form.
2. The main form's design view names `TMainForm` in its action.
3. Ctrl+F9 builds `ide/tyfpcode.lpi`. While the Problems view fills, the window can be dragged and typed
   in. After the build, double-click several problems in a row: each opens at once.
