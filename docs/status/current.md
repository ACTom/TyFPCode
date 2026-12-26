# TyFPCode — where the work stands

This is the one document that says what is true right now. Everything under
`docs/archive/` is history.

Version: declared in the project files, currently `0.9.433.0`
Test count: 4764

The gate parses the `Test count:` line above and refuses to pass if the suite reports
fewer. Keep it current as tasks add or remove suites — it is a floor, not a note.

## Stage

The three code editor hosts use TyControls scrollbars through the ATSynEdit
adapter API at `09d35b25`. Their shared style controller keeps the track and
thumb square in both themes without changing other controls.
The gate passed at `48e0dcc` (0.9.401.0, 3430 tests) on 2026-12-13, and the branch
`feature/0.9-editor-scrollbars` merged that day on the customer's instruction.

**Stage 1 — a base worth building on** is complete and accepted
([`stage-1.md`](../acceptance/stage-1.md)); the project is now entering **Stage 2 — self-hosting**, of
the release ladder in
[`2026-10-27-tyfpcode-takeover-restructure-design.md`](../specs/2026-10-27-tyfpcode-takeover-restructure-design.md).
Stage 1's plan is
[`2026-10-27-tyfpcode-stage-1-base.md`](../plans/2026-10-27-tyfpcode-stage-1-base.md).
[`2026-11-05-tyfpcode-lazarus-native.md`](../plans/2026-11-05-tyfpcode-lazarus-native.md) extended
it: the project now builds in Lazarus with no script. Stage 2's plan is [`2026-11-06-tyfpcode-stage-2-self-hosting.md`](../plans/2026-11-06-tyfpcode-stage-2-self-hosting.md).
Decisions D1 to D3 from the Stage 1 acceptance record were taken on 2026-11-06 and are done: F135, F136 and F134.

**Stage 2 resumes.** On 2026-11-06 the customer rejected the window itself, so Stage 2 paused while the
workbench shell was rebuilt: [`2026-11-06-tyfpcode-workbench-shell-design.md`](../specs/2026-11-06-tyfpcode-workbench-shell-design.md),
approved with SCR-11 on 2026-11-06. Phase 1 (theme and shell) is accepted
([`workbench-shell-phase-1.md`](../acceptance/workbench-shell-phase-1.md)); its plan is
[`2026-11-06-tyfpcode-workbench-shell-phase-1.md`](../plans/2026-11-06-tyfpcode-workbench-shell-phase-1.md).
Phase 2 (the editor area) is accepted
([`workbench-shell-phase-2.md`](../acceptance/workbench-shell-phase-2.md)); its plan is
[`2026-11-06-tyfpcode-workbench-shell-phase-2.md`](../plans/2026-11-06-tyfpcode-workbench-shell-phase-2.md).
Welcome as an HTML page and the web and data formats, which the customer asked for after phase 2, are
accepted ([`welcome-and-formats.md`](../acceptance/welcome-and-formats.md)); their plan is
[`2026-11-06-tyfpcode-welcome-and-formats.md`](../plans/2026-11-06-tyfpcode-welcome-and-formats.md).
Phase 3 (structured views) is accepted
([`workbench-shell-phase-3.md`](../acceptance/workbench-shell-phase-3.md)); its plan is
[`2026-11-08-tyfpcode-workbench-shell-phase-3.md`](../plans/2026-11-08-tyfpcode-workbench-shell-phase-3.md).
Phase 4 (overlays and the rest) runs in two parts; its plan is
[`2026-11-09-tyfpcode-workbench-shell-phase-4.md`](../plans/2026-11-09-tyfpcode-workbench-shell-phase-4.md).
Part A (the overlays) is accepted
([`workbench-shell-phase-4a.md`](../acceptance/workbench-shell-phase-4a.md)); part B (the remaining
views) is accepted ([`workbench-shell-phase-4b.md`](../acceptance/workbench-shell-phase-4b.md)).
The four phases have merged, so Stage 2 resumes from its plan once the TyControls pin has moved:
[`2026-11-12-tyfpcode-tycontrols-4.md`](../plans/2026-11-12-tyfpcode-tycontrols-4.md) runs in two parts,
the pin and the workarounds on `feature/0.9-tycontrols-4`, then the Explorer sections and the activity
bar's gear. Part A is accepted ([`tycontrols-4a.md`](../acceptance/tycontrols-4a.md)), and so is part B
([`tycontrols-4b.md`](../acceptance/tycontrols-4b.md)): Explorer holds Folders and Outline as sections of a
`TTyAccordion` and the Outline tool window is gone; the activity bar has a Manage gear at its foot and
takes the keyboard. Both parts have merged, so Stage 2 resumes from its plan.

On 2026-12-14, after the merge, the customer found two defects in the window, and both are fixed on
`fix/0.9-explorer-section-header`: the Folders refresh action came up slowly and on a block of the wrong
colour (F145, worked around until TyControls delivers R27 and R28), and the Outline kept the previous
file's symbols after a switch to a file that has none (F144). Its gate passed at `af3a29f` (0.9.403.0,
3455 tests) on 2026-12-14, on its second run: the first ran while the remote desktop session was
disconnected and lost seven tests that read the cursor. The customer passed the window check that day
and the branch merged ([`tycontrols-4b.md`](../acceptance/tycontrols-4b.md), "After acceptance").

Stage 2 has resumed with its first task on `feature/0.9-restore-project`: a restart reopens the session's
Project Groups and active Project before its Documents (F124). Its record is
[`stage-2.md`](../acceptance/stage-2.md). Its gate passed at `467dff1` (0.9.404.0, 3464 tests) on
2026-12-18; the customer passed the window check that day and the branch merged.
The second task is on `feature/0.9-lone-file-navigation`: a Pascal file opened without a project is
analysed from its own folder (F125), the worker no longer runs in the folder it analyses (F140), and a
worker started by a context switch is told about every open document (F147). Its gate passed at
`a35207a` (0.9.405.0, 3476 tests) on 2026-12-19, on its second run; the first lost one cursor test to
something outside it. The customer passed the window check that day and the branch merged.
The third task is on `feature/0.9-self-host-trial`: TyFPCode opened and built in TyFPCode. Opening
`tyfpcode.lpg` and `ide/tyfpcode.lpi` now loads the packages they name, so definition and references work
across the tree (F148); the language worker reads and writes UTF-8 on any locale (F149); a file reopened
after a restart rejoins the workspace whose session listed it (F146, partly); and a build from the window,
which never finished, now takes about as long as lazbuild alone (F150). Find-references needs no index
(the S9 ruling below).
The fourth task is on `feature/0.9-rebuild-while-running`, stacked on the third: a build moves a running
artifact aside to `<name>.old` before linking and puts it back if the build leaves nothing, so TyFPCode
can rebuild itself and its workers while they run; after a build that replaced its own executable, the
window offers Relaunch, which reopens the workspace in the new build.
The fifth task is on `feature/0.9-real-debugger`, stacked on the fourth: `worker/debugadapter` debugs with
FpDebug behind the adapter protocol (launch, breakpoints, stop events, step, stack, locals, evaluate,
pause, terminate), proved against a small program and against TyFPCode's own Debug build; the stub stays
behind `--backend=stub`.
The sixth task is on `feature/0.9-debug-in-window`, stacked on the fifth: breakpoints set in the gutter or
with F5, Shift+F9 to debug the startup project's build, a marked current line, F7, F8 and Shift+F8 to
step, and a Run and Debug view in the side bar with the stack, the locals and an evaluation box. The
shortcuts the workbench lists now reach their commands (F151).
The seventh task is on `feature/0.9-unreachable-methods`, stacked on the sixth: every `TMainForm` method
no window path reached is wired, deleted or moved to its stage (rulings below), and `CLAUDE.md` now holds
that such a method does not count as delivered.
The gate for the five stacked branches passed at `dd2c8af` (0.9.410.0, 3548 tests) on 2026-12-19, on its
second run; the first lost two Command Center tests to a recent file a stopped probe left behind (F137).
The customer passed the window check that day and the five branches merged in order.
After the merge the customer reported three problems from that check: no Ctrl+click to a definition
(F152), a design view action naming an empty class (F153), and a window that stalled while building
TyFPCode and when opening its problems (F154). They are fixed on `feature/0.9-window-check-fixes`, recorded
under "After acceptance" in [`stage-2.md`](../acceptance/stage-2.md). Their gate passed at `f37a7fe`
(0.9.411.0, 3562 tests) on 2026-12-20, on its second run; the first lost the toolchain flake of F142. The
customer passed the window check that day and the branch merged.
Stage 3 has begun with its designer, before Stage 2's Task 8, at the customer's request of 2026-12-20; its
plan is [`2026-12-20-tyfpcode-stage-3-designer.md`](../plans/2026-12-20-tyfpcode-stage-3-designer.md) and its
record [`stage-3.md`](../acceptance/stage-3.md). Phase 1 is on `feature/0.9-designer-real-forms`: the host
loads TyControls' and the LCL's classes, opens custom forms and frames as their base class, draws them for
real off-screen, and a form unit's Module tab reads `Code | Design | LFM`, with the picture, selection and a
read-only inspector in Design (F153, F155, F156).
The TyControls pin moved from `57f78e35` to `f472b1080`, TyControls `main` after 4.0.0-alpha1, on
`feature/0.9-tycontrols-4-alpha`, stacked on the designer branch, at the customer's request of
2026-12-21; every workaround for a TyControls request went with it. Its record is
[`tycontrols-4c.md`](../acceptance/tycontrols-4c.md).
On 2026-12-22 the customer asked for TyControls' latest `main` again (`0e2f47580`), without a gate, and
for an analysis of a window that felt slow everywhere and opened a design unbearably slowly. The pin and
the performance work are on the same branch; every operation measured, what it should take, what it took
before and after and why is in [`workbench-performance.md`](../acceptance/workbench-performance.md).
The same day they asked for the waits in every operation but the editor, whose speed is enough and whose
ATSynEdit stays as it is. The second round is 0.9.415.0 on the same branch, recorded at the end of the same
document. Their gate is the one
of the branch above them, below, and they were accepted with it.
The same evening the customer asked for a form designer as usable as Lazarus's and Delphi's, with design,
implementation and tests left to the implementer. It is on `feature/0.9-designer-editing` (0.9.416.0),
stacked on the pin branch: the palette, the Object Inspector, editing on the canvas, menus, the unit that
follows the form, new forms that join the project, and designers built with the user's own component
packages. Its design is
[`2026-12-23-tyfpcode-designer-editing-design.md`](../specs/2026-12-23-tyfpcode-designer-editing-design.md),
its plan [`2026-12-23-tyfpcode-stage-3-designer-editing.md`](../plans/2026-12-23-tyfpcode-stage-3-designer-editing.md),
its record "Phase 2" in [`stage-3.md`](../acceptance/stage-3.md). The gate passed at `fae9b1c` (3810 tests)
on 2026-12-23 and covers the three stacked branches.
In the window check that day the customer found six things: an empty designer window on the taskbar, new
TyControls forms without title bar and style controller, no build and run buttons in the title bar, new
projects that copy Lazarus's values, no target platforms in the project tree, and an Object Inspector without
colours. The first two and the last are fixed on the same branch (F188 to F190); the others are on
`feature/0.9-run-and-targets` (0.9.417.0), stacked on it. Their design is
[`2026-12-23-tyfpcode-projects-targets-run-design.md`](../specs/2026-12-23-tyfpcode-projects-targets-run-design.md),
their record "After the window check" in [`stage-3.md`](../acceptance/stage-3.md). The gate passed at `031d958`
(3856 tests) on 2026-12-23 and covers the four stacked branches. The customer passed the second window check
that day and the four branches merged in order.
Within the hour the customer ran a project of TyControls' examples from the title bar and was told to build it
first, after it had been built (F196), and found the button of the right side left of Run (F197). Both are fixed
on `feature/0.9-run-fixes` (0.9.418.0), recorded under "After the merge" in
[`stage-3.md`](../acceptance/stage-3.md).
The customer then asked for the TyControls upgrade. It is on `feature/0.9-tycontrols-performance` (0.9.419.0),
stacked on the fixes: the pin `9556e311d` answers eleven of the twelve performance requests, and the workarounds
for them are gone. Its record is [`tycontrols-4d.md`](../acceptance/tycontrols-4d.md). The gate for both passed at
`2a61886` (3855 tests) that night, on its second run; the customer passed the window check and the two branches
merged in order.
On 2026-12-24 the customer asked for the menu bar, the project's properties, the IDE's settings and the code
hints, designed and built without stopping for questions. They are on four stacked branches,
`feature/0.9-commands-and-menus` (0.9.420.0), `feature/0.9-settings` (0.9.421.0),
`feature/0.9-project-options` (0.9.422.0) and `feature/0.9-code-hints` (0.9.423.0). Their design is
[`2026-12-24-tyfpcode-menus-options-settings-hints-design.md`](../specs/2026-12-24-tyfpcode-menus-options-settings-hints-design.md),
their plan [`2026-12-24-tyfpcode-menus-options-settings-hints.md`](../plans/2026-12-24-tyfpcode-menus-options-settings-hints.md),
their record "Menus, settings, project options and code hints" in [`stage-3.md`](../acceptance/stage-3.md).
Two reviewers read them, and what they found is fixed there. Their gate passed at
`bc3bfc0` (4160 tests) on 2026-12-24, on its second run. The customer's window check of 0.9.423.0
found a red title bar, new items in the wrong folder and without numbers, and options that wasted their rows, and
decided that Settings, Project Options, New, Export and Deploy are dialogs (SCR-12). All of it is changed in
0.9.424.0 on the last branch, recorded under "The first window check" there. The gate passed on it at
`e074c5f` (4173 tests) the same day and covers the four stacked branches. The customer passed the second window
check that day and the four branches merged in order.
With that approval the customer said that the icons of the title bar and the menus look too big. They are resized on
`feature/0.9-icon-sizes` (0.9.425.0), recorded under "After the merge: icon sizes" in
[`stage-3.md`](../acceptance/stage-3.md). The customer passed them with the daily gaps on
2026-12-25.

On 2026-12-25 the customer asked what TyFPCode lacks against Delphi and Lazarus, and then for all of its daily gaps
and high priorities, sixteen items, without questions in between: encodings, folding, bookmarks, patterns and
replacing in files, adding a unit, going to a symbol, a difference view, daily work with Git, breakpoints with
conditions, watches, running to the cursor, changing values, ignored exceptions, editing project groups and
packages, and a test runner. They are on five branches stacked on `feature/0.9-icon-sizes`:
`feature/0.9-editor-essentials` (0.9.426.0), `feature/0.9-symbols-and-uses` (0.9.427.0),
`feature/0.9-git-daily` (0.9.428.0), `feature/0.9-debugger-daily` (0.9.429.0) and
`feature/0.9-groups-packages-tests` (0.9.430.0, with the fixes of the review 0.9.431.0). Design
[`2026-12-25-tyfpcode-daily-gaps-design.md`](../specs/2026-12-25-tyfpcode-daily-gaps-design.md), plan
[`2026-12-25-tyfpcode-daily-gaps.md`](../plans/2026-12-25-tyfpcode-daily-gaps.md), record "The daily gaps to Delphi
and Lazarus" in [`stage-3.md`](../acceptance/stage-3.md). Two
reviewers read them and their findings are fixed there. The gate passed at `a2e4c15` (4489 tests) on 2026-12-25
and covers the icon sizes too. The customer did not pass the window check of 0.9.431.0. What they named, and a new
debugger they approved, is on `feature/0.9-daily-use-fixes` (0.9.432.0), stacked on the six: see "The first window
check", "A debugger that opens values" and "The gate of 0.9.432.0" in [`stage-3.md`](../acceptance/stage-3.md). Its
gate failed in 19 tests by faults of the tests; they are corrected and pass, and the customer decided that the gate runs
again with the next features and not before. The customer passed the second window check that day and the seven
branches merged in order.

On 2026-12-25 the customer asked for the four things the new debugger lacked against Visual Studio, all together:
threads, restarting, moving the next statement and changing strings. They are on `feature/0.9-debugger-control`
(0.9.433.0), from `main` at `1890d60`. Design
[`2026-12-25-tyfpcode-debugger-control-design.md`](../specs/2026-12-25-tyfpcode-debugger-control-design.md), approved that
day, plan [`2026-12-25-tyfpcode-debugger-control.md`](../plans/2026-12-25-tyfpcode-debugger-control.md), record "Steering a
stopped program" in [`stage-3.md`](../acceptance/stage-3.md). On 2026-12-26 the customer asked for the merge while its gate
was still running; the result of the gate and the window check are recorded after the merge.

| Stage | Ends when | Judged by |
| --- | --- | --- |
| 1 — a base worth building on | a clean clone reaches green with one command | the implementer |
| 2 — self-hosting | TyFPCode opens, builds, navigates, debugs and relaunches TyFPCode | the implementer |
| 3 — usability | the progressive-disclosure rule holds across the product | the implementer |
| 4 — first public release, Windows-only | it is fit to put in front of strangers | **the customer** |
| 5 — three platforms, then 1.0 | public use stops producing significant reports | **the customer** |

Versions stay `0.9.x.y` throughout stages 1 to 4. `Patch` advances only when product code
changed (SCR-6); a round that only adds tests or documents is carried by `Build` alone.

## Open findings

| # | Finding | Where |
| --- | --- | --- |
| F100 | The language client started its worker unguarded, so a missing worker binary raised into the UI instead of reporting a capability reason. **Fixed** in `tyfpcode.lang.client.pas`; pinned by `AWorkerThatCannotStartNamesItsReasonInsteadOfRaising`. | Task 1 |
| F101 | Nothing in the repository staged the worker binaries where `TMainForm` resolves them, so a clean checkout lost 34 tests to a stale copy that existed only on the previous machine. **Fixed** in `tools/lib/TyFPCode.Build.ps1`. | Task 1 |
| F102 | `tools/lib/` was silently gitignored by the `lib/` rule, so a new file there never reached git. **Fixed** by `!tools/lib/`. | Task 1 |
| F103 | The suite asserted both that opening a `.lpi` opens no Document and that it opens the main unit. Reconciled in favour of the main unit. | Task 3 |
| F104 | Task 1 broke `tests/scripts/test-version.ps1` and nothing caught it for two tasks, because the three PowerShell suites are wired into nothing. **Fixed**, and the Stage 1 gate now runs all three. | Task 4a |
| F105 | `src/app` and `src/ui` depended on each other, so no package boundary could separate them. The cause was three seam interfaces sharing a unit with their LCL implementations. **Fixed** by moving the interfaces and view classes into `src/core`. One of the three, the output view, parses compiler diagnostics and so made `src/core` depend on `src/build` for the first time — see F117. | Task 4b |
| F106 | A Lazarus package cannot vary by build mode: `$(BuildMode)` resolves inside a `.lpk`, but to the constant `default`. **Fixed** from the other side: the project's build matrix does see the mode, and sets each package's output directory and options per mode. Release package code is now optimised. | Task 5 |
| F107 | Moving `tyfpcode.core.version` into `tyfpcode_core` broke version stamping: `lazbuild` does not rebuild a package because an include file it consumes changed, so the application relinked and still reported the previous build's version, git revision and dependency fingerprint. Silent — the binary looked fine. Caught by the gate's own stamp assertion on its first run. **Fixed** by `Clear-TyFPCodeVersionUnitCache`, which removes both the compiled unit and `tyfpcode_core.compiled`; removing only the unit makes `lazbuild` skip the package and the unit then cannot be found at all. Called from `tools/build.ps1` immediately after the version is allocated. | Task 6 |
| F108 | A large share of the gate's assertions read a **named source file** and match a **token** in it, so any move of a declaration breaks the gate for reasons unrelated to behaviour. Task 4b's seam move broke two. The padding mirrored itself: **776 of the gate's assertions existed only to name one padded test method each** (`the <x> case never ran: <MethodName>`), matched against the **runner's output**, so collapsing 801 methods broke 776 assertions at once. They were replaced by two assertions that the collapsed cases ran plus a row-count floor on the tables, because the named cases genuinely no longer exist as separate tests. The coupling is still structural for the rest: every later refactor pays this tax, and an assertion repointed rather than rethought is evidence that a token survived, not that behaviour did. **Closed by F135.** | Tasks 6, 7 |
| F114 | FPC 3.2.2's internal linker cannot open an object file once its directory and unit name together pass about 240 characters, and says only `Can't open object file`. A clone 150 characters deep failed this way on a stranger's-path run. **Fixed** by refusing a Lazarus configuration path over 120 characters before anything compiles; see the section below. | Stage exit |
| F115 | Task 9's frame conversion broke a gate assertion that matched `FOutlineMemo.Parent := FOutlineWin` in the main form, and the gate stayed red until the stage-exit run, because tasks after it ran the suite rather than the gate. An instance of F108. **Fixed** by pointing the assertion at the frame; the rule to run the whole gate after a code move is now in `CLAUDE.md`. | Task 9, found at stage exit |
| F116 | `tests/scripts/test-gate.ps1` was added in Task 6 and wired into nothing — F104's defect, recurring in the fix for it. **Fixed**: the gate runs it, and it asserts that it is run. | Task 6, found in review |
| F117 | The seam move in Task 4b made `src/core` depend on `src/build` for the first time (`tyfpcode.core.outputsurface` names `tyfpcode.build.diagnostics`), where at the baseline the dependency ran only the other way. It compiled because both live in one package. **Fixed** by moving the unit to `src/build` as `tyfpcode.build.outputsurface` — it is the model of build and run output, and parses compiler diagnostics — and pinned by a gate boundary that fails if any unit under `src/core` names a `tyfpcode.*` unit outside `src/core`, proved against the tree before the move. | Task 4b, found in review |
| F118 | The root `README.md` — the first thing a stranger reads — still described `0.1.4`, told readers to run the deleted `smoke-0.1.4.ps1`, and linked documents that Task 8 had moved into the archive. Task 8 rewrote `docs/README.md` and missed it. **Fixed** by a rewrite. | Task 8, found in review |
| F119 | The takeover design commits Stage 1 to deleting `src/ops/tyfpcode.ops.locale.pas`; the Stage 1 plan has no task for it, so it was not done. The design's i18n rule ("binds on new code from Stage 1") has no mechanism behind it either: no package enables i18n and `resourcestring` occurs nowhere. **The deletion is done**; the mechanism is a decision for the customer, recorded in the Stage 1 acceptance record. | Plan, found in review |
| F120 | A stranger's-path gate run on a heavily loaded machine — a second suite, two other Lazarus builds and the customer's own TyControls sessions all running — lost two of the 223 terminal-link integration cases to `EOSError` OS code 5, access denied, on a file the case had just written. The same cases passed on the uncontended run before it, and fixture directories are unique per process, so it is not a name collision; another process briefly holding a fresh file is the likely cause. **Open**: the acceptance run is made on a quiet machine, and the cases should retry the open the way `RemoveTestTree` already retries the delete. | Stage exit |
| F121 | `AGENTS.md` was a second copy of `CLAUDE.md` under another title, so every correction to one left the other stale. **Fixed** by making it a pointer to `CLAUDE.md`. | Found in review |
| F122 | `DiagnosticsReportASyntaxErrorFromTheMirror` injected its syntax error by deleting `LineEnding + 'end.' + LineEnding` from a corpus file read from disk. Text files are stored with LF, so the test passed only where git converts them to CRLF on checkout: a Windows checkout with `core.autocrlf=false` failed it, and so would every Linux or macOS checkout. Found by the plan's Review Focus item 3, which no task had tested. **Fixed** by normalising the text with `AdjustLineBreaks` first; red before and green after in the same `autocrlf=false` clone. | Review Focus, found at stage exit |
| F123 | The first window pass followed a checklist that opened a lone `.pas`, and steps 1, 2 and 4 failed. `TAppController.LanguageAvailable` refuses Pascal analysis without a Project, unchanged since the baseline, so the premise was wrong, not the frame. It exposed a real gap: `test_langworker` drives the worker directly and the form tests feed the Outline staged responses, so nothing covered `.lpi` to real worker to Outline to navigation, the shape of the `0.1.4.5` defect. **Fixed** by `OpeningAProjectFillsTheOutlineFromTheRealWorker`, proved by two mutations (unwired double-click: access violation; no outline request: `nothing to show`), and by a run with the worker binary moved aside, which reports `Pascal analysis is unavailable: Could not start process ...`. | Found by the window pass |
| F124 | The session restores Documents and never a Project: `tyfpcode.core.session` does not name one. After a restart the main unit's tab is back and the Outline says `Open a Lazarus project before using Pascal navigation.` Inherited. **Fixed** by Stage 2's first task: the session also names the open Project Groups and the active Project, and the window opens them before it restores the Documents, without reopening a main unit the user had closed. A group or project that has gone is named in a notification and the Documents still open. Pinned by `TSessionTests`, `RestoringAProjectMakesItActiveAndOpensNoDocument` and six `TMainFormSessionTests`. | Found by the window pass |
| F125 | A lone Pascal file gets no Outline, completion, definition or references. Lazarus offers those without a project, so this sits under the anti-goal. The refusal text is also cut off by the narrow panel, and every tool window repeats its own title in a second header (`Outline` over `Outline`). Inherited. The first is **fixed** by Stage 2's second task: with no project owning the active document, a Pascal file (`.pas`, `.pp`, `.p`, `.lpr`, `.dpr`, `.inc`) is analysed from its own folder with the compiler's defaults, and references and rename search the Pascal units in that folder. The refusal now stands only for a file that is not Pascal. The doubled title went with the Explorer sections; the cut-off refusal is still for Stage 3. | Found by the window pass |
| F126 | The README, the documents index and the Stage 1 plan said Lazarus 4.8; `lazbuild --version` on the only machine that has ever built this says 4.4. **Fixed**: 4.4 is what the evidence covers. | Found by the window pass |
| F127 | The project could not be built without its scripts: a fresh clone gave `Broken dependency: tyfpcode_core` under plain `lazbuild`, because every dependency and the generated version include came from PowerShell. The customer asked for Lazarus idiom on the first day, and Stage 1 kept the scripts. **Fixed**: own packages through `DefaultFilename`, external ones by name, the version in the project files (SCR-8), `.lpg`, and thin wrappers. See `2026-11-05-tyfpcode-lazarus-native.md`. | Customer review |
| F128 | Debug and Release shared package output, so changing mode rebuilt everything. **Fixed** with a per-mode build matrix: Debug, Release, Debug recompiles only the program file on the way back. | Customer review |
| F129 | FPC 3.2.2 raises internal error 2012081306 on `tyControls.AdvanceChart.MarkerView.pas(3114)` at `-O2` and above, found the first time package code was actually optimised. `tycontrols` stayed at `-O1` in Release. **Fixed** by the pin `57f78e35`: the unit left TyControls with AdvanceChart, which TyFPCode never used, and Release now builds `tycontrols` at `-O2` with every program linking. | Release mode |
| F130 | The placeholder icon stored every size as PNG, which the Windows resource compiler and Explorer accept and the LCL does not: it reads a PNG below 256 pixels as a bitmap header and raises `Bitmap with unknown compression (268435456)`, the bytes of the PNG width. Project Options failed on it, found by the customer in the real IDE. Only the IDE and the LCL showed it; `lazbuild` embeds the file untouched. **Fixed**: bitmaps below 256, PNG at 256, pinned by `TheApplicationIconLoadsInTheLcl`, red before and green after with only the file changed. | Customer, in the IDE |
| F131 | Opening the project in the IDE showed three things only the IDE reveals. Session state (open tabs, jump history, the active mode) went into the tracked `.lpi`, because Lazarus defaults to that; every project now sets `SessionStorage=InProjectDir`, so it goes to the ignored `.lps`. The IDE also omits fields equal to their default, which `test_version` had assumed were present, and it asked for DWARF 3, which F111 had forbidden only because the stock LCL carries no debug info; the LCL is now compiled here, so every project and package uses it. All ten project files now match what the IDE writes, so opening one produces no diff. | Customer, in the IDE |
| F132 | The directory layout confused its readers. `app/` held the GUI program and `src/app` the headless controller; `worker/` held eight programs in one flat directory; `tests/core` tested every layer; `docs/superpowers` named a tool; `samples/` was referenced by nothing. **Fixed**: `ide/`, `worker/<name>/`, `tests/unit`, `docs/plans` and `docs/specs`, and `samples/` is gone. Not done: `tyfpcode_core` still holds sixteen directories, because a package boundary should follow a need, such as the Extension SDK's, rather than a guess; and `TMainForm` is split during Stage 2. The customer opened, compiled and ran `ide/tyfpcode.lpi` on 2026-11-06, and the tree showed no change afterwards. | Customer review |
| F133 | Every background `git` query ran without `--no-optional-locks`. `git status` and `git diff` refresh the index when they can and hold `.git/index.lock` to do it, so a refresh killed on close left the lock behind, after which every git command in that repository fails until someone deletes it. It happened twice in this project's own checkouts during this work, each time after the suite ran, and was first taken for leftovers from a killed build. Nothing in the suite looked at it. **Fixed**: all three places that start git go through `GitSpawnArguments`; pinned by the snapshot refresh tests, and the gate run after the fix left no lock. Read-only queries no longer write to the user's repository at all. | Found during the layout move |
| F134 | Every launch ran the compiler on the UI thread: the controller's constructor resolved a toolchain, and when that was removed `ActiveBuildContext`, a query, did the same on its first call. A slow or hanging FPC would have held the window back, against Golden Journey 1's promise, and background discovery was already running beside it. **Fixed**: `Known` answers from what is already known and starts nothing, `Locate` may probe and is used when something is about to compile, and the form hands discovery's result to the controller. The status says `Checking FPC` until then. Creating the window fell from about 680 ms to about 270 ms. The rest is mostly `TTyLucideImageList` rendering fifteen icons, which is in TyControls. | Measuring the suite |
| F135 | The gate was 5,200 lines: 1,164 assertions matching text in named source files, 1,002 confirming that a named test ran, and about 150 that judged behaviour. It broke on every refactor (F108, F115) while proving little that the suite's floor did not. **Fixed**: under 400 lines that build both modes, run the suite and script suites, run every program's self-test, and check boundaries, the version stamp and the licence manifest. The manual checklist moved to `docs/acceptance/manual-checklist.md`. F108 is closed by this. | Decision D1 |
| F136 | The design's i18n rule had no mechanism behind it (F119). **Fixed**: `resourcestring` plus per-unit catalogs in `languages/`, loaded by `tyfpcode.ui.language`, proved on the Outline in Simplified Chinese, and the gate refuses a literal in a unit that has moved. The window does not follow the system locale until the Stage 5 sweep. | Decision D2 |
| F137 | Integration tests share state through the test program's own data directory (`%LOCALAPPDATA%\tyfpcode.tests`): a test that opens a file in `%TEMP%` adopts `%TEMP%` as its workspace and restores whatever session an earlier test left there, eleven stale Documents in one run. The developer's real IDE data is untouched. Tests that care now close or activate what they check. By 2026-12-19 the directory held 27,749 workspace state folders, one of them for `%TEMP%` itself listing 53 test files and naming a project; that is why F146's fix follows only sessions that list the file. On 2026-12-19 the gate of Stage 2's stacked tasks lost `StagedFormFiltersToOneRow` and `InvokingFormSelectsThroughTheSelectionPathAndDismisses` to it: a window probe the implementer had stopped by force never restored the settings, so `ide\tyfpcode.mainform.pas` stayed among the recent files and matched the Command Center's `mainform`; putting that path back reproduced the failure exactly. The Command Center suite now starts every test with no recent files. **Open**: each test should start from an empty session. | Workbench shell phase 2 |
| F138 | Opening a file whose folder restores a session made the session's remembered Document active instead of the file just opened. **Fixed**: the opened file stays active; `OpeningAFileThatRestoresASessionKeepsThatFileActive`. An inherited test asserted the old behaviour as a side remark; its editor-consistency check stays. Confirmed by the customer on 2026-11-06. | Workbench shell phase 2 |
| F139 | Source Control can show `No repository is open.` for a real repository. With git's global `core.autocrlf=true`, the Windows default and this machine's setting, and no `core.autocrlf=false` in the repository, `TTySnapshotRefresh` either stays running without an error while an untracked file exists or fails with `git.exe returned a diff the snapshot cannot map`. Inherited: the memo used the same refresh. The phase 3 window tests set `core.autocrlf=false` in their repositories, as the views suite already did, so they do not show it. **Open**: a scratch repository for the window check needs `git config core.autocrlf false` until it is fixed. | Workbench shell phase 3 |
| F140 | The language worker runs FPC's probes in the project's own folder. Stopped mid-probe, as when the window closes, it leaves an empty `fpctestN.tmp` there, and on a loaded machine the folder stays busy for more than ten seconds after the window has gone. The Outline window tests littered `tests/fixtures/lpi` this way and once failed teardown; they now use a folder no teardown removes. Phase 4 part A's new tests open copies in `%TEMP%` too, yet a whole-suite run still leaves an `fpctestN.tmp` in `tests/fixtures/lpi`, which no suite run alone does; `TMainFormStartCenterTests` still opens `build_modes.lpi` there, as on `main`. Phase 4 part B's gate failed three times before it passed, each time on a teardown that could not remove a folder within two seconds, and once a `ppcx64 -iTO` probe stayed blocked for more than fifteen minutes after its parent had gone. **Fixed** at its cause by Stage 2's second task: CodeTools names its probe `fpctest.pas` relative to the working directory, and the worker now runs in `%TEMP%\tyfpcode-langworker` instead of the analysed folder, so no project or file folder is held or littered. Pinned by `TheWorkerRunsInAFolderOfItsOwn`. The gate run of `0d58a89` left the 76 files already in `tests/fixtures/lpi` at 76, untracked and untouched, and its 14 abandoned probes in the scratch folder. A blocked probe was seen again in that run: a real `ppcx64 -iTP` started during the suite, its parent gone, idle at 520 MB with a child of its own; what started it is not known. | Workbench shell phase 3 |
| F141 | Both editor-tabs suites create a folder in `%TEMP%` for every test and never remove it: `TMainFormEditorTabsTests` (`tyfpcode-edtabs-*`) and `TEditorTabsTests` (`tyfpcode-tabs-*`). By 2026-11-11 they had left 5773 folders holding 8074 files, 7.9 MB. Inherited from phase 2. **Open**: their TearDowns should remove the tree, restoring the settings file first, as the other suites do. | Workbench shell phase 4 |
| F142 | `TToolchainTests.TimedOutProbeReturnsTypedFailureAndStops` allows 100 ms beyond the 5000 ms probe timeout for starting, stopping and cleaning up the slow fake compiler. On 2026-11-11 it passed at 4.83 s in two gate runs of `168e0a9`, failed at 5125 ms in the third, and failed in every run alone at 5.12 to 5.44 s. The runs alone were a fixture defect: the timer started before the first `FakeCompilerPath` call, which copies the 151 MB test program four times. **Fixed** for them: the copy happens before the timer starts, and the test passes alone three times out of three. The whole-suite overrun is not explained: the suite had already made the copies, terminating the fake takes 12 to 33 ms, 15.7 GB of memory was free and the 31 left-over `ppcx64.exe` processes hold 6 MB, so it does not reproduce. The assertion now carries the probe's error reason, which says whether the owned process outlived the 200 ms cleanup reserve. The same day two teardown flakes of F140 struck the first two runs: `AFailedPreHookIsShownInTheFlow` and `TheCaseButtonNarrowsTheSearch`, each passing alone three times. On 2026-12-14 two other probe tests overran in gate runs of `b8e8347` while other sessions were compiling TyControls worktrees on the machine: `QuotedPathEntryIsDiscoveredWhenEnvironmentIsUnset` at 6.2 s and `EmptyPathEntrySearchesCurrentDirectory` at 4.99 s, each 1.5 s alone; the third run, on a quiet machine, passed. So the overruns follow machine load, and every probe test shares the 5 s budget. **Open**: read the reason when it next fails, before widening the margin; run the gate on a quiet machine. | R20 icon ink |
| F144 | The Outline kept the previous file's symbols after a switch to a file with none, such as a `.lpr` holding only `begin` and `end`. The language worker answers an empty outline with `loEmpty`, and `TAppController.HandleLanguageResponse` had no branch for it; nor did a switch of Documents drop the old items, so the breadcrumb read them too. A late answer for the previous file could also land under the new one. **Fixed**: `NoteOutlineResponse` takes `loEmpty`, a switch empties the outline before the request goes out, and an answer counts only for the request last sent; `AnEmptyOutlineAnswerClearsTheOutline`, `SwitchingDocumentsDropsTheOtherFilesOutline` and `AnOutlineAnswerToAnEarlierRequestIsIgnored`, each red under its own mutation. | Found by the customer in the window, 2026-12-14 |
| F145 | The Folders section's refresh action came up slowly and on a dark block. Both causes are in TyControls. A change of the header's hover re-lays out the action area and repaints the whole section with the tree in its body: 45 to 180 ms per change on an idle machine and 230 to 390 ms under load, Debug, 400 files (R27). A `ghost` button in the action area fills with the panel's body colour, `#1F1F1F`, on a band that is `#313131` under the pointer (R28). **Worked around**: the action always shows, its `section` style names the band's colour, and the section headers no longer tint under the pointer; `TheRefreshActionSitsOnTheHeaderBand`, red under six mutations. **Fixed** by the pin `f472b1080`: the action shows on hover or focus as a `ghost` button on a band that tints under the pointer (`TheRefreshActionShowsOnTheHeaderBandUnderAHover`). | Found by the customer in the window, 2026-12-14 |
| F143 | While a Code tab is dragged, the poll's `RefreshDocumentStrip` finds the strip's live order differing from the editor tabs and reassigns `Tabs`, so the strip snaps back to its old order on every 50 ms tick until the drop. Found by reading, in the review of the TyControls 4.0 plan's task A7; nothing drags a tab in the suite. The per-tab state the strip now asks for is kept in the editor tabs' order, so whatever stops the snap-back must key that state to the tab, not to its index. **Open**: confirm in the window check, then fix. | TyControls 4.0, A7 review |
| F146 | The workspace is the folder of the first file opened, and its session is restored only by opening something in that folder first. Opening `tyfpcode.lpg` makes the repository root the workspace; after a restart, opening a recent `.pas` from `ide/` adopts `ide/` and restores nothing. The Start Center and Welcome list recent files, where the product design (Start Center) promises recent Workspaces. Found while fixing F124. **Partly fixed** in Stage 2's third task: a file opened while no workspace is open joins the workspace whose saved session lists it, the latest saved if several do, and otherwise its own folder as before; `AFileJoinsTheWorkspaceWhoseSessionLastListedIt`. **Open**: the Start Center and Welcome still list recent files, not recent Workspaces. | Stage 2, task 1 |
| F147 | A worker started by a switch of analysis context was told about no open document. `SetContext` marked the client as never started, so the new worker was not sent the mirrors, while the client still listed them and so sent nothing else either; every request then met `the worker holds no mirror for`. Any switch of build mode, target or active project did this, and lone files switch context with their folder. Found by reading, while fixing F125. **Fixed**: a worker started after a switch is sent every open mirror; `AWorkerStartedByAContextSwitchIsSentEveryOpenMirror`. | Stage 2, task 2 |
| F148 | A project's required packages never reached the analysis or the graph. `.lpi` `RequiredPackages` were read as names only, their `DefaultFilename` ignored, and a package's own search paths never read, so from the main form a unit of `tyfpcode_core` was `unit not found`, and `tyfpcode.lpg` loaded ten projects and no packages. Found opening TyFPCode in TyFPCode. **Fixed**: a project loads the packages its `.lpi` gives a default file for, and theirs in turn; the analysis gets the unit, include and file folders of every package the project needs, resolved through the graph, the default file, then Lazarus's package links, user links first; `OpeningAProjectLoadsThePackagesItSaysWhereToFind`, `APackagesFoldersReachTheWorker`, `AProjectReachesTheFoldersOfEveryPackageItNeeds`, `PackageLinksPreferTheUserLinkThenTheLazarusOne`. | Stage 2, task 3 |
| F149 | The language worker read its standard input in the system code page. On this machine's Chinese locale (code page 936) a request holding a non-ASCII character, such as the `…` in a `resourcestring`, reached CodeTools mangled, and the main form's Outline failed with `expected ;, but AfterIt found`. **Fixed** for the language worker: its standard streams are UTF-8; `ANonAsciiLiteralDoesNotBreakTheOutline`. The debug adapter was fixed in Stage 2's fifth task, where a program in a folder with a Chinese name could not even be launched: its streams and its system and file-system code pages are UTF-8 (`AProgramInAFolderWithAChineseNameRuns`). The designer host reads its input as bytes and answers in UTF-8 since its editing phase; Chinese captions, unit names and folders were tried. **Open**: the other workers that read requests as text (docworker, testadapter, diagcollector, extdemo, cli) have the same exposure and the same remedy. | Stage 2, task 3 |
| F150 | A build of TyFPCode from the window never finished: after 23 minutes it had shown 1601 of the 7213 lines lazbuild prints in 118 s on its own. Every poll re-rendered the Problems tree, and the render asked the projection for each group and row separately, each answer regrouping every problem and checking it against every project unit: about P²·U work, seconds per poll with two thousand hints and four hundred units, while lazbuild waited on a full pipe. Behind it, two TyControls costs grow with the content: an append to `TTyMemo` (R29) and a rebuild of `TTyTreeView`'s items (R30). **Fixed**: the projection groups once per render (`HundredsOfProblemsInABigProjectRenderInsideAPoll`: 17.3 s before, 0.16 s after); build output reaches the output pane at most every 250 ms and the Problems tree re-renders at most once a second while a build runs (`ChunksInsideOnePaceReachTheOutputTogether`, `ProblemsRenderAtMostOnceASecondWhileBuilding`). From the window, Debug and Release builds of `ide/tyfpcode.lpi` that recompile every package now take 124 s and 141 s. | Stage 2, task 3 |
| F151 | Shortcuts the workbench registers were never dispatched. The key-binding registry fed only the key-bindings overlay, and the form's key handler knew a few chords by hand, so F9, Ctrl+F9, Ctrl+F2, Ctrl+S, Ctrl+O and Ctrl+F did nothing in the window. Found adding debug keys. **Fixed**: a dispatcher at the end of the form's key handler sends these chords and the debug keys to their commands; `F5TogglesABreakpointOnTheCaretLine`, `CtrlSSavesTheActiveDocument`, `DebuggingInTheWindowShowsTheLineStackAndLocals` (Shift+F9). The dispatcher was a table beside the registry until 2026-12-24; now every key is looked up in the registry, the menu shows it and the Keyboard page changes it (`AKeyOfTheUserReplacesTheOldOne`). | Stage 2, task 6 |
| F152 | Go to definition had no mouse path. Ctrl+click added a caret, ATSynEdit's default, and Ctrl over an identifier showed nothing, where Lazarus and VS Code underline it and jump to its declaration on the click; only Edit > Definition and the Command Center reached it. The Stage 2 window check told the customer to press F12, which by the spec switches code and form as in Lazarus (workbench shell design, Anti-goals): the check was wrong, not F12. **Fixed**: with Ctrl held, the identifier under the mouse is underlined in the link colour and the pointer becomes a hand; clicking it asks for its definition; Ctrl+click is a plain click. Pinned by `CtrlOverAnIdentifierUnderlinesIt`, `ReleasingCtrlTakesTheUnderlineAway`, `CtrlClickMovesTheCaretInsteadOfAddingOne` and `CtrlClickGoesToTheDefinition`. **Open**: only the main code view; the split views keep ATSynEdit's Ctrl+click. | Stage 2 window check |
| F153 | Opening `ide/tyfpcode.mainform.pas` opens its design view, which says the lfm names a missing component class `TMainForm` and offers `Add "" to the palette catalog`. The designer host names the class only in its reason, and the window looked for it in an lfm header. Drawing real forms is Stage 3 (workbench shell design, Out of scope) and the palette catalog holds two demonstration classes, so the main form stays unresolved until then. **Fixed**: the action names the class the host named (`TheHostsRefusalNamesTheMissingClassInItsAction`). The rest is **fixed** by Stage 3's first phase: the designer starts only when Design is chosen, and the main form and every frame of TyFPCode open and draw (`OpeningAFormUnitStaysOnCode`, `EveryFormOfTyFPCodeOpensAndDraws`). | Stage 2 window check |
| F154 | Building TyFPCode from the window kept the window busy, dragging it included, and opening a problem afterwards took seconds. Replaying TyFPCode's real lazbuild output (6928 lines, 5774 hints and notes) through the window found three causes. The Problems tree was rebuilt whole for each render, 1.5 s at 2500 rows and 1.9 s at 3100 (R30), and the once-a-second pace counted from the start of a render, so renders ran back to back. Every 50 ms poll regrouped every problem to learn that nothing had changed, 30 to 47 ms each, also after the build. Finding the problem behind a row collected the files again for each group, 2.7 to 9 s a double-click. **Fixed**: a row is found in one pass (`OpeningTheLastProblemOfABigBuildTakesOnePass`: 266 s before, 0.05 s after, for 2000 problems in 200 files); the projection keeps a revision and the window regroups only when it or the filter changes (`TheRevisionMovesOnlyWhenTheProblemsChange`, `AnIdlePollLeavesTheProblemsUngrouped`); the tree renders through `TTyTreeView`'s virtual mode and keeps its nodes by position (`FourThousandProblemsRerenderInsideAPoll`: 1188 ms before, under 250 ms after). The same replay now runs 296 polls in 30 s, the slowest 297 ms plus 203 ms of painting and none over a second, where it ran 87 with six over a second and one of 17 s; an idle poll takes 0 ms, where it took 125 to 860; opening a problem takes 47 to 78 ms. **Fixed** with the pin `f472b1080`: appending to a long output costs little (R29, `AppendingToALongOutputStaysFast`), and a filter that drops thousands of rows changes the tree in one batch (R30, `DroppingThousandsOfRowsTakesOneLayout`). | Stage 2 window check |
| F155 | The designer host showed the form it loaded on the user's screen. A form read by the host became a top-level window at its own `Left` and `Top`, with a taskbar button, so opening a unit put a stray copy of the form on the desktop. Found by a test of Stage 3's first phase that enumerates the host's windows. **Fixed**: the host parents every root into a stage window it shows off-screen at -32000 with `WS_EX_NOACTIVATE` and `WS_EX_TOOLWINDOW`, after reading, so the form's own position is kept for the lfm (`TheFormNeverShowsOnTheScreen`). | Stage 3, phase 1 |
| F156 | The host's inspector answered with placeholders: `Caption` was the component's name and `Left` was always 24. **Fixed**: the snapshot reads `Name` and the published `Caption`, `Text`, `Left`, `Top`, `Width`, `Height`, `Enabled`, `Visible`, `TabOrder` and `TabStop` through RTTI (`TheInspectorReadsTheRealProperties`). | Stage 3, phase 1 |
| F157 | The window hung for good while the language worker was busy. The UI thread wrote a request into the worker's input pipe while the worker, not reading, wrote an answer nobody read; both pipes filled and each side waited for the other. **Fixed**: a thread per child writes its input (`WritingToAChildThatDoesNotReadReturnsAtOnce`). | Performance, 2026-12-22 |
| F158 | Undo kept two whole copies of the text for each step, about 100 MB after 40 edits of a 13,000-line unit. **Fixed**: a step holds the lines that differ, under 8 MB for the same edits (`TypingIntoALargeDocumentKeepsTheHistorySmall`). | Performance, 2026-12-22 |
| F159 | The first Design froze the window for 0.8 to 2.9 s in Debug. The host was a 203 MB executable with its debug symbols inside, and `CreateProcess` on the UI thread waits until Windows and the virus scanner have read a file they have not seen. **Fixed**: symbols go into a file beside each executable (18.6 MB left), the host starts on a thread, and it starts when a form unit's code is shown (`StartReturnsWhileTheChildIsStillBeingCreated`, `AFormUnitStartsTheDesignerHostWhileItsCodeIsShown`). | Performance, 2026-12-22 |
| F160 | The designer host's design-time registration stopped half way since the pin moved to TyControls 4.0, whose rich edit registers actions: the host had no `RegisterActionsProc`, so property and component editors were never registered and a form with a rich edit action did not open. The host reported the reason at start and nothing read it. **Fixed** (`ARichEditActionLoadsInTheHost`). | Performance, 2026-12-22 |
| F161 | A designed form that crashes the host is opened again in a new host without end: the client restarts a host that dies at work and the window reopens the form each time. **Fixed**: a host that dies at work is replaced once, with the work kept; when it dies again on the same form the canvas says so and offers a restart and the text (`AHostThatDiesAgainIsLeftAlone`, `AKilledHostComesBackWithTheWork`). | Performance, 2026-12-22 |
| F162 | `TDebugWorkerTests.StepsAndContinueRunTheProgramToItsEnd` failed once with `EFOpenError` on its own output file while the machine was loaded, and passed when run again. Open. | Performance, 2026-12-22 |
| F163 | ATSynEdit repaints its whole surface for each caret step and keystroke, about 30 ms of CPU for a maximised editor (2243x861) after ligatures went, against the 16 ms of spec 31.17. Open: it needs an upstream change that repaints only the changed lines. | Performance, 2026-12-22 |
| F164 | The code editor came back for one poll at a time under an open design tab, and drew over it. **Fixed** (`ADesignTabLeavesTheCodeEditorAloneBetweenPolls`). | Performance, 2026-12-22 |
| F165 | Closing the window could leave `.git/index.lock` in the user's repository, and every later commit failed until it was deleted by hand. The Source Control refresh ran `git write-tree`, and `git diff` after a file's time changed, and both write the index whatever `--no-optional-locks` says; closing the window ends a running Git. Found when a commit in this repository met a lock left by a probe that had just closed. The defect is older than this work. **Fixed**: the refresh reads the cached diff instead and turns the automatic index refresh off (`ARefreshWritesNothingIntoTheRepository`, in both refresh suites). | Performance, 2026-12-22 |
| F166 | With `core.autocrlf` on, Source Control showed "git.exe returned a diff the snapshot cannot map" as soon as a file with LF endings was edited: Git's warning on stderr was read as part of the diff. **Fixed** (`AWarningFromGitIsNotPartOfTheDiff`). | Performance, 2026-12-22 |
| F167 | Three tests fail when the whole machine is busy and pass alone: `SpewFixtureLeavesAFilledPipeAfterOneBoundedPoll` needs the child to fill its pipe within one interval, `FourThousandProblemsRerenderInsideAPoll` and `AppendingToALongOutputStaysFast` hold elapsed time to 250 and 100 ms. Open: count work or CPU instead of elapsed time. | Performance, 2026-12-22 |
| F168 | Reading the high-resolution clock took 8 to 11.5 us in the development virtual machine, because Windows ran under its own Hyper-V inside the KVM machine and that inner Hyper-V offered no reference clock page; window calls took 7 to 90 times as long as they do now. **Fixed** outside the program: the customer turned the inner Hyper-V off (`hypervisorlaunchtype off`) and restarted on 2026-12-22 at 22:20. Timings taken before that are not comparable with later ones. | Performance, 2026-12-22 |
| F169 | A workspace search held the window for 1.2 to 1.5 s, and missed a hit that touches the one before it. **Fixed**: it runs on a thread in one pass over each file (`StartingReturnsBeforeTheFilesAreRead`, `HitsThatTouchEachOtherAreAllFound`). | Performance, 2026-12-22 |
| F170 | Answers of workers and threads, and a command chosen in the Command Center, waited for the next 50 ms tick. **Fixed**: a 10 ms timer runs while an answer is due (`ADefinitionArrivesWithoutTheTick`, `ASearchAnswersWithoutTheTick`, `AChosenCommandDoesNotWaitForTheTick`). | Performance, 2026-12-22 |
| F171 | Showing a bar, resizing and changing tabs painted containers their children cover, framed hosts as whole pictures, the tab strip nine times and the editor twice. **Fixed** (`NothingButTheirStyleIsDrawnOnTheHosts`, for TyControls leaves such hosts alone itself since `9556e311d`; `TheEditorHostsHaveNoFrameToDraw`, `SwitchingTabsPaintsTheEditorOnce`, `SwitchingToAFileWithABreakpointPaintsItOnce`). | Performance, 2026-12-22 |
| F172 | The Command Center, the rename box and the notifications built all their windows at each opening, and a page did on the click that first shows it. **Fixed**: popovers keep their windows, and both are built while nobody acts (`ThePopoversKeepTheirWindowsBetweenShows`, `HiddenPagesAreBuiltWhileNobodyActs`). | Performance, 2026-12-22 |
| F173 | Each change of tab emptied the Outline and asked the worker for it again. **Fixed** (`ReturningToAFileShowsItsOutlineAtOnce`). | Performance, 2026-12-22 |
| F174 | Opening the settings always showed "changed on disk": the file was noted among the recent files, which are kept in that same file. **Fixed** (`TheSettingsDocumentIsNotARecentFile`, `FileSettingsWritesThePendingLayoutFirst`). Open: changing a bar while the settings are on screen still shows it, because the workbench does write its layout there. | Performance, 2026-12-22 |
| F175 | An answer of a background worker could be lost for good, and the window then waited for it without end. A process session keeps at most 1 MB of output; the first time a worker had said more than that, the session put its own line about discarded output into the middle of an answer, which was then no valid JSON. The designer reached it after some twenty changes to a large form, the language worker and the debug adapter whenever their answers added up to 1 MB. Older than the designer. **Fixed**: a session that carries a protocol passes its output on and keeps none (`APassingSessionHandsOnEveryByte`). | Stage 3, phase 2 |
| F176 | A project, group or package file that names another file by an absolute path was read as if the path were relative, so the file was never found. **Fixed** (`TheProjectOfTheDesignerRequiresThePackages`). | Stage 3, phase 2 |
| F177 | The palette stayed empty when a form was shown in Design before its designer had started: the request for the catalog went out with the one that opens the form, and the host refused it as stale. **Fixed** (`OpeningAndTheCatalogNeedNoRevision`). | Stage 3, phase 2 |
| F178 | While an editor of the designer that stays open, such as the collection editor, was on screen, the inspector kept the old rows: the host took any window of its own for a dialog and answered busy. **Fixed**: only a modal dialog keeps it busy, what it refused is asked again, and a component selected meanwhile stays selected (`ACollectionIsEditedInItsOwnWindow`, `ADialogOfTheDesignerIsPointedAt`, `RowsABusyHostRefusedAreAskedForAgain`, `WhatWasSelectedMeanwhileStaysSelected`). | Stage 3, phase 2 |
| F179 | Opening every form of Lazarus's and TyControls' examples found 167 that were refused because they name an `ActiveControl`, which the LCL checks against the top window, and two data modules that refer to each other and raised an access violation. **Fixed** (`AFormThatNamesItsActiveControlOpens`, `FormsThatReferToEachOtherOpen`). What is still refused needs a package the standard designer lacks. | Stage 3, phase 2 |
| F180 | A component that writes to the console wrote into the designer's answers. **Fixed**: what components print goes to the error stream (the component of `AChosenPackageBringsItsComponents` prints). | Stage 3, phase 2 |
| F181 | Opening a form of 446 components took 4 s and each change of it a second: the LCL asks for a global component by each name it reads, and the host searched the units on disk each time; the off-screen window was painted for real before the picture was; and the window shrank 640 icons on its own thread at every opening. **Fixed**: 0.3 s and 0.2 s, and the switch to Design blocks the window for 94 ms instead of 670. | Stage 3, phase 2 |
| F182 | Every designer host that was ended rather than closed left its last pictures and the palette's icons in the temporary folder, some 2 MB a run. **Fixed**: each host writes to a folder of its own, and the next one clears the folders of processes that are gone (`PicturesOfEndedDesignersAreCleared`). | Stage 3, phase 2 |
| F183 | A designed form did not look like its window: standard controls were drawn without the system theme, and of two controls that overlap the lower one was on top, which also hid the arrows of a spin edit. The host had no theme manifest, and the way it took its picture (`WM_PRINT` with children) reverses the order; with the theme on, the LCL also leaves out panels and group boxes there. **Fixed**: the host carries the manifest and paints window by window, from the bottom up (`StandardControlsFollowTheSystemTheme`, `APanelDrawsItsOwnCaption`, `TheUpperControlCoversTheLower`). | Stage 3, phase 2 |
| F184 | A merge went on as if both sides had added the file whenever git could not give the version before them, for example because it took more than 15 s on a busy machine; the merge of a conflict without its base can lose or repeat lines, and Merge saves its result. Older than the designer, found by a test that failed under load. **Fixed**: the index says which versions exist, and one that exists and cannot be read refuses the merge with git's error (`ABaseThatCannotBeReadIsNotTakenForNone`, `AFileBothSidesAddedHasNoBase`). | Gate, 2026-12-23 |
| F185 | A window closed while it still asked the compiler for its version left that compiler behind: only `fpc.exe` was ended, not the `ppcx64.exe` it had started, which then crashed on the closed pipe, and Windows' error reporting kept a processor core busy for minutes. Each gate run left four such pairs and slowed itself down. **Fixed**: the compiler's questions, the refresh of Source Control and the build of a designer end with everything they started (`ClosingTheWindowEndsTheCompilerItAsked`, `ARunnerOfTheTreeFactoryTakesTheTreeAlong`). | Gate, 2026-12-23 |
| F186 | The same held for everything else the window starts: stopping a build or a task ended `lazbuild` and not its compiler, and a closed window left the compiler that the language worker was asking. In a gate run such a compiler held the output pipe of the test program, and the gate waited for it without end. **Fixed**: every process of the window is started as a tree, and one that is let go on purpose, as by Relaunch, lives on with what it started (`ADetachedTreeLivesOn`). | Gate, 2026-12-23 |
| F187 | A TyControls button placed in the designer carried the least size it had computed from its theme into the `.lfm`; the rule that leaves such values out held only for controls that were there before. Copied text carried them too. **Fixed**: they are left out unless somebody wrote them (`WhatAControlComputesIsNotWritten`). Found by walking the window check from end to end in one window, which is now a test (`TheChecklistIsWalkedInOneGo`). | Stage 3, phase 2 |
| F188 | The designer's process showed an empty window on the taskbar that did nothing when clicked: without a main form the LCL shows its application window. The test for windows on the screen missed it, because it has no size. **Fixed** (`TheDesignerHasNoButtonOnTheTaskbar`). | Customer, window check of 2026-12-23 |
| F189 | The forms and the application TyFPCode created for TyControls were bare: no title bar, no style controller, no built-in themes; dialogs were missing and frames were plain `TFrame`s. TyControls registers its own in Lazarus. **Fixed**: the same text, compared with TyControls' own template unit so that a new pin cannot part them (`TheTyControlsItemsAreTheOnesItRegisters`). | Customer, window check of 2026-12-23 |
| F190 | A component added by a double click in the palette was put at 8, 8, on the title bar of a TyControls form, and the next one on top of it. **Fixed**: below whatever is aligned to the top, beside what is there (`AnAddedComponentFindsAFreePlace`). | Walking the checklist |
| F191 | A target platform chosen in the status bar was shown, given to the analysis and not to the build. **Fixed** (`AChosenPlatformIsBuilt`). | Projects and targets |
| F192 | The program's path was taken from the project as written: with `$(BuildMode)` or `$(TargetOS)` in it, as in TyFPCode's own project, Run found no file, and `my.app` was looked for as `my.exe`. **Fixed**: the macros are filled in and the name follows Lazarus's rules (`TheProgramFollowsTheModeAndThePlatform`, `ProgramsAreNamedLikeTheirSystem`). | Projects and targets |
| F193 | Run and Debug refused before the first build of a session, and after a saved change they started the old program without a word. **Fixed**: they build first when nothing was built for this mode and platform or a source changed since (`LaunchingBuildsAgainWhenASourceChanged` and the five tests beside it). | Projects and targets |
| F194 | Console, Library, Test and Empty projects were created without a project file, the package file could not be read by Lazarus, and a new project was written into the folder of the open one. **Fixed**: `TNewProjectsTests` creates every kind, builds it in both modes and runs it. | Projects and targets |
| F195 | A library for Linux x64 cannot be linked with the libraries fpcupdeluxe installed on the development machine: their `libc.so` names `/lib64/ld-linux-x86-64.so.2`, which Windows does not have. `fpc` alone fails the same way; programs link. Outside TyFPCode. | Projects and targets |
| F196 | Run built a project and then said to build it first, when the project file names no program. Lazarus then puts the program into the unit output folder under the main unit's name; TyFPCode looked nowhere. A mode of its own was also given the project's program name, platform and kind, and a name that takes no ending got one. Of 656 build modes in the 527 projects that come with Lazarus and TyControls, 273 had a wrong path or none. **Fixed** with Lazarus's own rule: all 656 agree with `lazbuild --get-expand-text=$(TargetFile)` (`ThePathIsTheOneLazarusUses` asks it for ten modes, `AProjectThatNamesNoProgramRuns` presses Run). A build that leaves no program now says where it looked. The launch tests had written the program to the path the controller named, so they could not see it. | Customer, after the merge |
| F197 | The title bar's button for the right side stood left of the run bar. It is hidden while nothing is on the right, keeps the place it had in a narrower window, and the row orders its buttons by place when it shows. **Fixed**: it is put beside the panel's button first (`TheLayoutButtonsStandTogether`). | Customer, after the merge |
| F198 | Going to another tab and back lost the caret, the place in the text and the undo of a file: the shared editor read the text again each time. **Fixed**: each document keeps its editor text while it is not shown (`UndoComesBackWithTheTab`). | Menus and settings, while giving Undo a menu entry |
| F199 | The language worker counts the bytes of a line and the window its characters. After Chinese text on a line, Go to Definition found nothing, and Rename replaced the characters beside the name without a word. **Fixed**: the worker is asked and answers in characters (`ColumnsCountCharacters`), Rename refuses a place that does not hold the name (`BuildRefusesAPlaceThatHoldsAnotherText`), and a message of the compiler leads to its character (`TheColumnOfTheCompilerCountsBytes`). | Code hints |
| F200 | A language worker that restarts, as it does when the packages of a project become known, forgot the questions it had not answered; nothing happened after Ctrl+click or F2 then. **Fixed**: the client asks them once more (`AQuestionSurvivesAContextSwitch`, `AQuestionSurvivesAWorkerThatDiesOnlyOnce`). | Code hints |
| F201 | Complete Code in a class that is declared in an include file leaves the change CodeTools made to that file in the worker's memory, so later answers about it are off until the worker restarts. The file and the editor are not touched. Open. | Review of the code hints |
| F202 | Language workers that started at the same moment could disturb each other: CodeTools takes the first free `fpctestN.tmp` of the current folder to try the compiler on, and all workers share a folder. The loser did not know the system unit, answered `identifier not found: TObject` and stayed so until it was started again. Two windows, or a project whose packages become known while its worker starts, could meet it. **Fixed**: each worker tries the compiler on a file of its own (`WorkersThatStartTogetherDoNotDisturbEachOther`), and the `fpctest*.tmp` files no longer pile up. | Code hints, from one failure in a whole run |
| F203 | The texts and icons of the title bar were red in both themes: the rule for red labels stood in the middle of the selector list that gives controls on the title bar their ink. Pictures of the whole window did not show it, because `PaintTo` lays the caption of Windows over the title bar. **Fixed**: the rule stands by itself, and a test compares the ink of everything on the title bar in both themes (`WhatStandsOnTheTitleBarHasItsInk`). | Customer, window check 2026-12-24 |
| F204 | A New page that was open before a project was opened kept the user's folder and the names it had proposed, and plain units were never numbered. **Fixed**: New is a dialog that starts afresh each time (`NewStartsAfreshEachTime`), and units are numbered like forms (`ANewUnitOfAnOpenProjectIsNumbered`). | Customer, window check 2026-12-24 |
| F205 | The filter of a file option was written through an address taken before the list of options grew, so into freed memory. It did no visible harm while the icon was the third option of its page and crashed when it became the second. **Fixed** (`EveryFileOptionKeepsItsFilter`). | Reordering the options, 2026-12-24 |
| F206 | A change of the settings file that the window met while saving its own settings was kept in the file but acted only after a restart, and a file that another program held at that moment was not looked at again. **Fixed**: what is met while saving is told like any other change, and a file that cannot be read is read later (`ChangesFoundWhileSavingAreTold`, `AFileThatIsHeldIsReadLater`, `AChangeMetWhileSavingActsToo`). | Gate at `3be33ef`, 2026-12-24 |
| F207 | Icons had no size of their own, so TyControls fitted each into the height of its button: 21 px of ink on the title bar beside an activity bar of 16, and by the same rule 10 to 16 px on the tool buttons. Menu icons of 16 px stood in rows of 20, 1 to 2 px from the text (R51, R52). **Fixed**: 16 px on the title bar, 14 px on tool buttons and in menus, menu rows of 22 px with room beside the icon (`EveryDesignedIconNamesItsSize`, `IconsHaveOneSizeForTheirPlace`, `AMenuLeavesRoomAroundItsIcons`). | Customer, 2026-12-24 |
| F208 | One start of `tyfpcode.exe --version` in the gate ended with code 217, an exception nobody caught, right after 4176 passing tests; 626 starts afterwards did not repeat it. Neither the Windows log nor the gate kept the message. The gate prints it from now on. Open: the cause. | Gate, 2026-12-25 |
| F209 | An edit of several files at once (rename, replace, add a unit) wrote LF into files whose lines end in CR LF, and a file that could not be written left the others changed. **Fixed**: files keep their ends, and all are changed or none (`AnEditTakesTheLineEndsOfItsFile`, `AFileThatCannotBeWrittenTakesAllTheOthersBack`). | Daily gaps, 2026-12-25 |
| F210 | When an exception stopped the program, the debug view showed the frame of the run time library that raises it, which has no source and no variables. **Fixed**: the first frame with a source is chosen (`AnExceptionIsIgnoredFromItsBanner`). | Daily gaps, 2026-12-25 |
| F211 | `for X in ['a', 'longer']` cuts every string to the length of the first in FPC 3.2.2, so several tests compared cut names and could not fail. **Fixed**: they loop over `TStringArray.Create(...)`. | Daily gaps, 2026-12-25 |
| F212 | Debugging a 32-bit program stopped once at its start, at no line, because the loader's own break was taken for a breakpoint, and exceptions had no class or message. **Fixed** and checked once with the suite of the adapter and a 32-bit compiler; no permanent test, since not every machine has one. | Review, 2026-12-25 |
| F213 | Replacing in many closed files runs in the window's own thread: 300 files hold it up for about 1.3 s. Open. | Review, 2026-12-25 |
| F214 | A regular expression that backtracks without end cannot be stopped inside one match. The window stays usable, but a thread of the lowest priority stays busy until it closes, one more for each change of the text while it is searched. Open. | Review, 2026-12-25 |
| F215 | On the development machine, a virtual one, any program that works on several threads stands still now and then for 0.5 to 1.5 s, one of fifty lines too, more often when it allocates memory. The processor stays on one instruction while its clock goes on, so the host holds it up. Opening a project makes it likelier now, because the index is read beside the window. Open: the host (memory ballooning, page sharing, NUMA balancing and overcommitted processors are what to look at). | Measured, 2026-12-25 |
| F216 | Completion offered hundreds of names of the run time library and not the local variables and the members of the class, until the worker had read everything. **Fixed**: the window reads the names near the caret itself, at once and before all others (`NearNamesComeBeforeAllOthers`). | Window check, 2026-12-25 |
| F217 | Opening or making another project left the files, the marks and the Git history of the old one. **Fixed**: the old project is left first, with a question when files are unsaved or something runs (`TMainFormSwitchingTests`). | Window check, 2026-12-25 |
| F218 | The Terminal showed an error until a second one was opened by hand. **Fixed**: the first shell starts when the view is shown, and the arrow beside New lists the shells of the machine (`AClickOnTheTabStartsAShell`, `TShellTests`). | Window check, 2026-12-25 |
| F219 | Two splitters of an earlier layout stood beside the edges the bars are dragged by, one of them above the status bar. **Fixed**: they are gone (`ABarHasNoSecondEdgeToDrag`). | Window check, 2026-12-25 |
| F220 | The debugger showed objects as addresses that could not be opened, in lists without columns, and watches took variables only. **Fixed** by the design of 2026-12-25: objects, records and arrays open, properties are read, values are viewed as another type (`TMainFormValuesTests`, `TDebugValueTests`). | Window check, 2026-12-25 |
| F221 | A project whose kind of debug information is left to the system gets the older format, in which a string is a pointer to a character: it was shown as an address, and functions that return a string broke off. **Fixed** (`TDebugOldFormatTests`). | Building the debugger, 2026-12-25 |
| F222 | A call in the debugged program stops at the first exception, also when the function would have handled it itself: the value reads "raised an exception", and what its `finally` parts release stays held. Open. | Review, 2026-12-25 |
| F223 | A property of a 32-bit program that a function returns as a floating point number cannot be read, because FpDebug does not give out the registers of the coprocessor. Open. | Building the debugger, 2026-12-25 |
| F224 | FpDebug finds a class by its name alone. When two units have a class of one name, as an interposer class has, the fields of the other one may be shown. Open. | Review, 2026-12-25 |
| F225 | In the older format of debug information the names of variables, fields and types are stored in capitals and shown so. The option Kind of debug information, set to Dwarf 3, keeps their spelling; new projects have it. Open. | Building the debugger, 2026-12-25 |
| F226 | The debugger of 0.9.432.0 showed values outside ASCII garbled, because its answers were written by a thread whose output was still in the code page of Windows. **Fixed** (`203cc48`). | Building the debugger, 2026-12-25 |
| F227 | Dwarf 3 as FPC 3.2.2 writes it does not tell how long a `string[N]` may be. Such a variable can be changed to a text no longer than the present one; a longer one is refused. Open. | Building the debugger, 2026-12-25 |
| F228 | F2 in Locals and Watch did nothing after a click on a name: `TTyTreeView` takes the key and edits the column that was clicked last (R60). **Fixed**: the view handles F2 itself and edits the value (`TMainFormChangeTests`). | Building the debugger, 2026-12-25 |
| F229 | Step Over passed `finally` blocks without stopping, went back to `begin` at the end of a routine with strings, and after an exception the program ran on instead of stopping in its handler. **Fixed**: the debugger reads from the program where it goes on (`TDebugStepTests`, 64 and 32 bit). FpDebug also took a `finally` block for part of another routine and missed its variables; the owner is found by its place now. | Building the debugger, 2026-12-26 |

## Rulings in force

Phase 4's plan made eight rulings. Part A acted on rulings 7 and 8, part B on rulings 1 to 6; part B's own
rulings follow them.

- Ruling: Help and FPDoc get no window — no window path calls `StartHelpSession` or `OpenFpdocDocument` and
  the doc worker has no content, and the design's "a window whose feature does not work yet is not shown"
  outranks its "their current text in a tab"; their views and models stay for the work that gives them
  content, and API Explorer, fed by real outline replies, is the first text tab — cost if wrong: two text tabs
  to add once they have content.
- Ruling: Deploy becomes real rather than going: the flow tab registers the local folder provider and copies
  the startup project's recorded build to a folder. It does not launch the copy, because spec 18.10 has a
  deploy provider return the deployed location and 18.9 puts Launch after Deploy as a separate step; it
  refuses the build output's own folder, and a failure shows once, in the flow — cost if wrong: the customer
  wanted deploy-and-run, one launch after the copy.
- Ruling: Merge moves to a tab with its existing view, reached from Source Control's Merge Changes, so
  `MergeMemo` and `MergeResultMemo` stay on the gate's list. It resolves by staging the result, not by
  committing, because a merge commit must include every file. The result starts as the conflicted file,
  markers included, so Accept stays refused until they are gone, and an edited merge tab asks before it
  closes, as a modified Code tab does — cost if wrong: one pre-fill or one prompt to change.
- Ruling: Tasks get their source: on workspace adoption `.tyfpcode\tasks.json` is bound when it exists, with
  no dialog; a broken file shows its reason in the Tasks empty state. A task crash ledger left by a crashed
  session is not reported at adoption, which the window never did before — cost if wrong: still-alive task
  processes of a crashed session go unreported until a notification carries them.
- Ruling: Ops, Diagnostics, Extensions, Extension SDK, Debug and Testing get no window — no real feature
  stands behind any of them. Their six views still render into `OutputMemo`, from tests only, until Stage 2
  task 7 wires or deletes them. The keybindings list lives in the quick pick, but nothing opens it until keys
  are dispatched through the registry. The designer's status panel (`DesignHost`, `DesignMemo`) went with
  Stage 3's editing phase. The gate's memo list is exactly `OutputMemo`, `ExplorerMemo`,
  `MergeMemo`, `MergeResultMemo` and `MessageMemo` — cost if wrong: a window to bring back
  for a feature that turns out to be wanted before Stage 2 task 7.
- Ruling: the Settings, Keybindings, Rich text and HTML tab kinds wait for content —
  `TTyEditorTabKind` is append-only, so adding them later costs nothing — cost if wrong: none.
- Ruling: Output has five channels, Build, Run, Language, Documentation and TyFPCode, chosen in the Output
  tab — the design's Panel table promises a channel chooser and no plan task traced it. Build carries every
  operation whose output is parsed for diagnostics (builds, plans, tasks, deploy and their hooks), so
  Problems reads one view whatever is shown; a run clears only Run; a command the user starts shows its
  channel at its first line, and output with no command behind it never takes the view — cost if wrong: one
  `Clear` or one `Show` to restore.

- Ruling: a clean Document changed on disk asks before it reloads, through the external-change bar — the reconciler's tested contract (`CleanDocumentKeepsExplicitReload`) requires an explicit reload — cost if wrong: one click per outside change to a file the user had not touched.
- Ruling: the tests of a deleted view go with it, and each acceptance record lists them by name — a test of a view that no window shows proves nothing about the product — cost if wrong: a behaviour the view's tests pinned is lost unnoticed; part A removed 11 (`workbench-shell-phase-4a.md`).
- Ruling: Merge is a line-aligned three-way merge, and a side with more than 1000 changed lines is a conflict — a positional merge lost edits after an insert or delete and Merge saves its result; a bound keeps the diff's cost known — cost if wrong: a large disjoint rewrite on disk must be resolved by Reload or Keep Mine.
- Ruling: in the terminal the form acts only on the chords `TerminalPassesShortcut` passes — the design says the shell keeps its keys, and one predicate decides whichever path a key arrives by — cost if wrong: Ctrl+F4 and F12 from the terminal are asked for back.
- Ruling: undo of a rename, merge or reload is not offered in part A — the rename applies to files, not as edits in the editor — cost if wrong: Ctrl+Z cannot undo a rename until a follow-up.

TyControls is pinned at `9556e311d` since 2026-12-23 (below). Before it, `57f78e35` was pinned from 2026-11-12, moved from `34903c0b` by
[`2026-11-12-tyfpcode-tycontrols-4.md`](../plans/2026-11-12-tyfpcode-tycontrols-4.md). That commit
delivers every request TyFPCode had filed except R7 (rich text, `accepted`). R21 to R24 were found while
moving to it, R25 and R26 while building part B, R27 and R28 by the customer in the window on
2026-12-14, and R29 and R30 in Stage 2's builds; [`tycontrols-requests.md`](../tycontrols-requests.md)
is in Chinese at the customer's request and keeps only what TyControls has not delivered. TyControls tracked the requests as
its issues #208 to #219 and verified them without a window. Three were met in another form:
- R18 (a control on a plain `TFrame` filled its corners with `clBtnFace`): themed containers now hand
  their background to the LCL `Color` at runtime, instead of plain containers being treated as
  transparent.
- R6 (a row source for `TTyPropertyGrid`): `TTyValueListEditor`, the grid's base, was completed instead.
- R20 (icons in trees and lists ignore the theme): only icon-font glyphs are tinted, and `GlyphColor`'s new
  default, `TyGlyphColorDefault`, follows the ink of whichever control draws the icon.

TyControls declined some parts outright, and TyFPCode accepts them as they stand: the tab strip does not
sort pinned tabs (the host moves them); `TTyAlert`'s actions are drawn, take no keyboard focus and never
wrap the message; `OnDrawPanel` keeps its signature; on Windows the status bar's bottom pixels and size grip
report no click; `TTyToolWindowBar.TabStop` stays `False` by default, the panel's tab row takes only the
mouse, and command items are not saved in the layout; `TTyAccordion` clips rather than scrolls when its
sections do not fit; colour images are never tinted; `ItemEnabled` changes only the look; a toast stays
where it was when its host is minimised. One behaviour TyControls left as it was may need a request: a
popover stays open when another application is clicked (the plan's Review Focus 6).

TyControls moved again on 2026-12-22, to `f472b1080`, on `feature/0.9-tycontrols-4-alpha`
([`tycontrols-4c.md`](../acceptance/tycontrols-4c.md)). TyControls had reviewed R21 to R30 against its
`main` at `d8a3faf58` on 2026-12-20, and its `main` at `7ab36cdab` held every request TyFPCode had filed
on 2026-12-21; `f472b1080` is that `main` two fixes later, 1362 commits past `57f78e35` and carrying
4.0's breaking changes. It moved once more the same day, to `0e2f47580`, five commits later (the clipboard,
the focus state and a combo box), with no theme rule changed.
[`tycontrols-requests.md`](../tycontrols-requests.md) holds R31 to R36, all performance, filed that day, and R37 to R42 from the second round of the performance work. Every workaround the shell carried for a request is gone:
- R21 (`a608affbe`): `TTyListViewSurface` sets a selection inside a batch at once; TyControls had only
  read TyFPCode's case, and `EnterRunsTheSelectedCommand` and `TypingNarrowsTheCompletion` pass without
  the held selection.
- R22 (#615, `5ed42f838`): a toast shows while a popover is open, and the popover stays open
  (`AToastShowsWhileTheQuickPickStaysOpen`). Windows only; Qt, GTK and macOS still activate.
- R23 (#616, `a32bbf7ce`): nothing to remove; a strip of 30 tabs paints in about 2 ms instead of about
  400, by TyControls' measurement.
- R24 (#617, `dd12794dc`): Merge is the change bar's `primary` action, outlined in the bar's ink
  (`MergeIsDrawnAsTheRecommendedAction`).
- R25 (#618, `623e3b9ae`): the Focus Activity Bar command no longer picks the keyboard stop.
- R26 (#619, `afec7a187`): a press on the strip never takes the focus, so the poll-tick move of the focus
  into the window shown now follows every click on a window icon, not only one that left the strip
  focused; a click on the gear no longer counts as one.
- R27 and R28 (#620, `4b62808f6`; #621, `9aa903c5e`): the Folders actions show on hover or focus again,
  the refresh action is a `ghost` button, and the band tints under the pointer
  (`TheRefreshActionShowsOnTheHeaderBandUnderAHover`); the `section` style is gone from both themes.
- R29 (#622, `7ab36cdab`): build output appends at the end through `Lines`, the path TyControls made fast
  (`AppendingToALongOutputStaysFast`).
- R30 (`0b3f18a99`): the virtual tree surface makes its structural changes inside
  `TTyTreeView.BeginUpdate` and `EndUpdate` (`DroppingThousandsOfRowsTakesOneLayout`: 1265 ms before,
  under 35 ms after).
- R7: rich text is `TTyRichEdit`; the Rich text tab kind still waits for content (ruling above).

It moved on 2026-12-23 from `0e2f47580` to `9556e311d`, its `main` of that day, 49 commits later, on
`feature/0.9-tycontrols-performance` ([`tycontrols-4d.md`](../acceptance/tycontrols-4d.md)). That `main` holds R31
to R35 and R37 to R42, all the performance requests but R36 (a window handle for each small button). R43 to R49
were filed the same day and are not in it; each was looked up in the new source and still holds. What the
shell carried for the others is gone:
- R32 (`c5230b283`): the icon lists keep `MultiResolution`; a size is drawn when it is asked for. All views
  share one list; the menus have their own since 0.9.425.0, because their icons are smaller.
- R37 (#653, `406508981`; #645, `0c736f31b`): `tyfpcode.ui.coveredpaint` is deleted.
- R39 (#657, `2218179d4`): the document tabs follow the system's animation setting, which is off in the
  customer's remote session.
- R41 (#658, `6862bcb37`): the popovers use `KeepContent` and `Prepare`; `TTyReadyPopover` and the main form's
  `AutoAdjustLayout` are deleted.
- R31 and R40 (#651): the square panels and the hosts without a frame stay, as the look of the workbench.

Both product themes write their own `TyExPanel` rule, which hides the library's `embedded` look, so each
repeats the library's `TyExPanel.embedded` rule and the `TyExPanelHeader` focus, embedded and embedded hover
rules, copied from the themes at `57f78e35` and unchanged at `9556e311d`. A later pin that changes those
rules has to be copied again.

Moving the pin turned two tests red, both in the quick pick, and both are recorded here because neither is
in the requests list as delivered:
- `AClickOnARowKeepsTypingInTheQuery` clicked the third Command Center row, `Build`, which is disabled
  without a project. TyControls' #165 makes a press on a disabled list view item do nothing, as LCL's list
  view does. The test now clicks the first enabled row after the first; a disabled command was never meant
  to be the subject.
- `EnterRunsTheSelectedCommand`: after the query narrowed the list, no row was selected, so Enter ran
  nothing. A selection set between `BeginUpdate` and `EndUpdate` is mapped through the rows as they were
  before the batch and lost when the batch cleared them, a defect `6ea39e60` brought in; it is filed as
  R21. Until `f472b1080`, `TTyListViewSurface` held a selection made inside a batch and applied it when
  the batch ended. Completion had the same defect unseen; `TypingNarrowsTheCompletion` now asserts the
  remaining row is selected. Both were red before the fix and red again under the mutation that removes it.

The plan makes six rulings, and its execution four more:
- Ruling: R15's actions take no keyboard focus, so `Reload from Disk`, `Keep Mine` and `Merge Changes from
  Disk` become Command Center commands, available while the active Code tab's bar offers them — the
  design's anti-goal (no feature lost to the keyboard) outranks keeping focusable sibling buttons — cost if
  wrong: the buttons come back as siblings.
- Ruling: of R4's tab states unsaved, preview, the path hint and changed-on-disk are used, and middle
  click closes a tab on both strips through the close veto — the product has no pinned tabs yet (a
  definition jump does open a preview tab, which the plan first missed) — cost if wrong: one property set
  to `False`.
- Ruling: a popover's `Target` is whatever opened it, set on every open, and every toggle is
  `if Showing then Hide else open`; tests of the press order put the cursor over the opener, because the
  library judges the press by the pointer's position — cost if wrong: a toggle that reopens, which those
  tests catch.
- Ruling: F129 closes with the pin, because the unit that broke `-O2` left TyControls with AdvanceChart,
  which TyFPCode never used; Release builds `tycontrols` at `-O2` — cost if wrong: `tycontrols` goes back
  to `-O1` in Release.
- Ruling: R6 needs nothing now; Stage 3's Object Inspector is built on `TTyValueListEditor` — cost if
  wrong: Stage 3 files a new request.
- Ruling: a tab takes the changed-on-disk ink once the form has seen the change, which it checks for the
  active Document only — the change bar works the same way, and checking every open Document on each tick
  costs a disk read per Document — cost if wrong: a file that changes behind an inactive tab is marked
  only when that tab is next shown.
- Ruling: Explorer keeps its name and window, Outline becomes its second section and the `OutlineWin`
  tool window goes; a saved layout that still names `OutlineWin` loads without it — cost if wrong: one
  window position lost once, on the first launch after part B.
- Ruling: the Command Center gains `Outline`, which shows Explorer and expands the Outline section — no
  menu, command or click ever revealed the old Outline window, and a keyboard user needs a way to the
  section — cost if wrong: one command to remove.
- Ruling: a mouse click on an activity bar icon moves the focus into the window it shows, or to the editor
  when it collapses the side bar, while Enter on the strip leaves the focus there — VS Code does the same;
  since `f472b1080` a press leaves the focus where it was (R26), so the move follows every click on a
  window icon — cost if wrong: one poll-tick handler to remove.
- Ruling: the Command Center gains `Focus Activity Bar` — the editor takes Tab, so no keyboard route led
  from the editor to the strip — cost if wrong: one command to remove.

Two more were made on 2026-12-14, fixing what the customer found in the window:
- Ruling (replaced on 2026-12-22, below): the Folders refresh action always showed and a section header
  did not tint under the pointer while R27 and R28 were open.
- Ruling: a switch of Documents empties the Outline at once, and an outline answer counts only for the
  request last sent — symbols of another file are wrong under the new tab, and so in the breadcrumb — cost
  if wrong: the Outline is empty for the moment between a tab switch and the worker's answer.

Three more were made on 2026-12-18, in Stage 2's first task:
- Ruling: the session's groups and project are restored only into a window that has none open yet — a
  project the user opens on purpose in the same folder must not be replaced by the one the session names —
  cost if wrong: a restart that should have added the session's project beside another needs it opened
  by hand.
- Ruling: a restored project does not open its main unit — the session restores the Documents it
  captured, and a main unit the user had closed stays closed — cost if wrong: one argument to flip.
- Ruling: a group or project the session names but that has gone is reported as a background-outcome
  notification, not a dialog — the user did not ask for anything at that moment, and the Documents still
  open — cost if wrong: the notification's kind changes.

Four more were made on 2026-12-18, in Stage 2's second task:
- Ruling: a lone file is analysed from its own folder only, with no defines, and its references and
  rename search the Pascal units in that folder but not below it — the folder is the only scope the file
  implies, and a recursive search under a large folder would be slow — cost if wrong: references miss
  units in subfolders until a project is opened.
- Ruling: lone analysis applies only when no project owns the active document; with a project open, a
  file outside it keeps the project's context as before — cost if wrong: a stray file is analysed with
  the project's paths.
- Ruling: a tab that is not Pascal keeps the lone context and its worker — switching between a unit and a
  text file must not restart CodeTools — cost if wrong: the worker for the last folder stays alive while
  a text file is shown.
- Ruling: twenty-four inherited controller tests changed — two asserted the refusal F125 calls a defect and now
  assert a text file's refusal and a closed project's main unit analysed alone; twenty-one counted every
  process and now count those beside the language worker; one queued a hook's exit on the last runner,
  now the worker, and now names the hook's runner — cost if wrong: a process count that should have
  included the worker.

Five more were made on 2026-12-19, in Stage 2's third task:
- Ruling: S9 — find-references over TyFPCode's own tree is usable without an index, so `G0-E` conjuncts 4
  and 5 are retired by narrowing — on 228 units the worker answers 133 references in 281–375 ms cold and
  79–110 ms warm, about 1.0–1.1 s end to end in the window, and a definition in 0.6–0.7 s — cost if wrong:
  an index becomes a task when a larger workspace proves slow.
- Ruling: a file joins the workspace whose saved session lists it, the latest saved if several do, and
  never a folder above merely because that folder has saved state or a project — the tests' data
  directory held a `%TEMP%` session naming a project, which would have taken every file below it — cost
  if wrong: a file never opened in its workspace before still opens in its own folder until that
  workspace has been opened once.
- Ruling: the analysis resolves a needed package from the graph, then the `.lpi` or `.lpk` default file,
  then Lazarus's package links, user links before global ones, in the primary config path if one is set
  and the user's Lazarus config otherwise — the order Lazarus itself resolves in — cost if wrong: a
  package installed some other way resolves to another copy.
- Ruling: build output is paced at 250 ms and Problems renders at most once a second while a build
  runs; the first chunk of each operation shows at once and what waits shows before the completion line —
  a build prints thousands of lines a second, and before `f472b1080` the output pane and the tree also
  cost time in proportion to their content (R29, R30) — cost if wrong: output appears in quarter-second
  steps.
- Ruling: the main form's use of the Problems pace has no window test; the pace is tested as a function
  and its effect measured by building in the window — a real build inside a main-form test costs more than
  the one condition it guards — cost if wrong: a regression in that line shows only as slower window
  builds.

Four more were made on 2026-12-19, in Stage 2's fourth task:
- Ruling: a build moves its running artifact aside rather than TyFPCode running from a stable copy —
  Windows refuses to link over a running image but lets it be renamed, the workers sit beside the
  executable and would all need copying, and the paths the session, the toolchain and the debugger use stay
  as they are — cost if wrong: if TyFPCode itself is killed between the move and the link, its executable
  is left at `tyfpcode.exe.old` until renamed back by hand.
- Ruling: copies are named `<artifact>.old`, `.old2` and so on, and removed at the next build of that
  artifact and when TyFPCode starts, only when nothing holds them and the artifact they came from still
  exists — that keeps a user's own `.old` files — cost if wrong: copies of an artifact since deleted stay
  until removed by hand.
- Ruling: Relaunch is offered only when a build replaced the very executable that runs, and reopens the
  active document, else the first project group, else the active project, with only the switches the
  window was started with — a relaunched TyFPCode otherwise starts on the Start Center, and the document
  brings its workspace back through F146's rule — cost if wrong: a window with nothing open relaunches to
  the Start Center; a Release build made while running Debug offers no relaunch.
- Ruling: the relaunch asks about unsaved documents first, saves the session, starts the new process
  through the ordinary process session (no job object) and lets it go, then closes, all on the poll tick
  rather than in the toast's click — cost if wrong: two windows of one workspace if the old one fails to
  close.

Six more were made on 2026-12-19, in Stage 2's fifth task:
- Ruling: one debug thread owns FpDebug's controller and runs every call to it; the main thread reads
  requests and, while the program runs, calls only `Pause` and `Stop`, and a breakpoint edit then pauses,
  applies and continues; other requests are refused until the program stops — FpDebug's Windows debug loop
  hangs unless the thread that started the program runs it — cost if wrong: a client must pause before it
  can ask for the stack.
- Ruling: the debuggee's standard input is `NUL`, its output goes to a file the client names and its
  error output beside it with `.err` — otherwise it inherits the adapter's pipes and writes into the
  protocol — cost if wrong: a program that reads standard input sees its end under the debugger.
- Ruling: values are printed by FpDebug's Pascal pretty-printer, cut at 4096 characters with a marker,
  and every text from the debuggee is made valid UTF-8 when encoded — `FormCreate`'s locals printed as
  951 KB with stray bytes before; 24.7 KB after — cost if wrong: a long value has to be evaluated in
  parts.
- Ruling: Pascal exceptions stop at `FPC_RAISEEXCEPTION`, every raise whether handled or not —
  separating them needs Lazarus's exception-stepping machinery — cost if wrong: a program that raises and
  handles exceptions often stops often.
- Ruling: FpDebug is named as the `fpdebug` package of the user's Lazarus, like CodeTools, not pinned and
  not in the licence manifest; only the adapter, a separate GPL process, links it, and the gate already
  refuses its names in `src/` and `ide/` — cost if wrong: a different Lazarus may debug differently.
- Ruling: the adapter frees its controller on the debug thread in every case, its writer never raises,
  and its destructor never runs the debug loop — any one of the three prevents the spin found when a
  client vanished, and `AClientThatGoesAwayLeavesNothingRunning` fails only with all three removed — cost
  if wrong: none beyond the redundancy.

Six more were made on 2026-12-19, in Stage 2's sixth task:
- Ruling: debugging lives in a Run and Debug tool window in the side bar, as in VS Code, with Variables,
  Call Stack and Evaluate in an accordion under a toolbar; Breakpoints and Watch sections wait, and the
  gutter is the breakpoint list — cost if wrong: a breakpoint in a file that is not open is removed only by
  opening it.
- Ruling: the keys are Lazarus's, as the workbench's already were — F9 runs or, while stopped, continues;
  Ctrl+F9 builds; Ctrl+F2 stops; F5 toggles a breakpoint; F7, F8 and Shift+F8 step — and Shift+F9 starts
  debugging, because F9 runs without the debugger — cost if wrong: one table to change.
- Ruling: debugging needs a project build; a lone file is built without debug information, so it runs but
  no breakpoint holds, while a project's Debug mode carries DWARF, TyFPCode's included — cost if wrong:
  lone programs need `-gw3` in the direct build.
- Ruling: the stack is a `TTyDrawGrid` and the evaluated value a `TTyLabel`, because `TTyStringGrid` and
  `TTyMemo` each add a memo that the Gate 0 test counts — cost if wrong: none.
- Ruling: breakpoints are kept by the controller for the session and not yet saved with it — cost if
  wrong: they are gone after a restart.
- Ruling: the old text debug view and the three `Debug*` methods are superseded by the Run and Debug view;
  deleting them is decided in Task 7 with the `Test*` group, whose test-debug link calls `DebugNoteStopped`
  — cost if wrong: dead code for one more task.

Seven more were made on 2026-12-19, in Stage 2's seventh task. A scan of `TMainForm`'s public methods
found 150 that nothing in the program calls; 92 of them are test seams (`*ForTest`,
`FilterCommandCenter`, `NoteSourceSnapshot` and the like) and one, `OpenFromCommandLine`, is called from
`tyfpcode.lpr`. The other 57, with `DebugEvaluate`, which the scan missed because the controller has a
method of that name, were decided by group, under the rule that a method no window path reaches is not
delivered:
- Ruling: the three `Debug*` methods and the text debug view behind them are deleted, with the four tests
  that drove them — the Run and Debug view replaced them in Task 6, and keeping both would leave two debug
  views — cost if wrong: the test-debug link loses its only exercised path until the Test group is built.
- Ruling: `OpenKeybindings` is wired to a Command Center command, Keyboard Shortcuts, and the Operations
  command now goes through `OpenOperations` — both open real overlays that only tests reached — cost if
  wrong: none.
- Ruling: the overlay of key bindings lists the seven debug commands, so two inherited tests now count 28
  commands where they counted 21 — the debug commands ship with keys — cost if wrong: two numbers.
- Ruling: the twenty-two `Designer*` methods move to Stage 3 with the design-time package work — the
  takeover design puts design-time `.lpk` installation there — cost if wrong: the designer stays
  unreachable for longer.
- Ruling: the three `Ext*` and five `Sdk*` methods move to Stage 3 with the extension surface (S8) —
  nothing real sits behind them yet; they print text into the output pane — cost if wrong: as above.
- Ruling: the four `Test*` and seven `Diag*` methods move to Stage 3 — self-hosting runs TyFPCode's suite
  through its own executable and needs neither a test explorer nor a leak view, and the test adapter is
  a stub — cost if wrong: a test explorer is missed while living in TyFPCode.
- Ruling: the twelve `Ops*` methods move to Stage 4 with the licence manifest, release gates, bundle and
  command line — real logic sits in `src/ops`, but the views print text into the output pane — cost if
  wrong: release checks are run by script until then.

R1 (docking presentation) and R2 (terminal view) were already in the old pin: `TTyToolWindowBar`,
`TTyToolWindowManager` and `TTyTerminalView`.
- Ruling: R1 counts as delivered although floating windows, auto-hide and arbitrary splits are not — the
  stage 1 plan already called it delivered, and the workbench design makes floating windows a non-goal —
  cost if wrong: a new request is filed when floating windows are planned.

Stage 3's first phase made these, on 2026-12-20:

- Ruling: the designer host compiles TyControls' design-time units from `$PkgDir(tycontrols)/designtime`
  and requires IDEIntf, SynEdit and `tycontrols_db` by name, because Lazarus refuses a design-time package
  as a program's dependency — the project still names packages, never locations — cost if wrong:
  TyControls moving its `designtime` folder breaks the host's build until the path follows it.
- Ruling: the host calls TyControls' `Register` through a minimal IDE bridge, empty project-descriptor and
  new-item registries, as spec §26.15 allows — the registration then runs whole — cost if wrong: a later
  TyControls registration that needs another IDE global fails at host start and its classes go missing,
  which the host reports in its start-up reason.
- Ruling: frames travel as a BGRA file named in the frame answer, the spec's bounded-copy fallback (§26.4),
  keeping the last two; shared memory waits for a measured need — cost if wrong: large forms redraw more
  slowly than the spec's frame plane would.
- Ruling: lazbuild writes `tycontrols_db.pas` into `deps/tycontrols` when it compiles that package, as it
  already does `tycontrols.pas`; both are ignored there — cost if wrong: a stricter reading of "never write
  into `deps/`" needs the package compiled from a copy.
- Ruling: until Phase 2 brings the Components and Object Inspector tool windows, the right-hand design
  panel holds the designer's state rows and a read-only `TTyValueListEditor` inspector, and opening the
  design side switches the Module tab to Design — cost if wrong: the panel moves into tool windows then.
- Ruling: the host's own frames and inherited forms wait for Phase 3; a root whose ancestor is not a
  designer base class stays unresolved, naming the ancestor — cost if wrong: an inherited form is read-only
  until then.
- Ruling: no new pinned work enters the licence manifest: IDEIntf and SynEdit come with Lazarus, and
  `tycontrols_db` and the design-time units are TyControls' — cost if wrong: the manifest under-reports the
  host's binary.

The TyControls move of 2026-12-22 made five more:
- Ruling: the move has no plan of its own — it repeats part A of the 2026-11-12 plan, one commit for the
  pin, one for the manifest and one for each workaround, and its record says what each became — cost if
  wrong: none beyond a thinner record.
- Ruling: the Folders actions show on hover or focus and a section header tints under the pointer — the
  part B plan's design, which R27 and R28 had blocked, and the library's own `embedded` look — cost if
  wrong: one property and one theme line per theme if VS Code's untinted header is preferred.
- Ruling: the main form keeps its `TTyFormSurface`, deprecated in TyControls 4.0 — it loads and runs as
  before until 5.0, and taking it out reparents every control the workbench builds in code — cost if
  wrong: one compiler warning until a follow-up removes it before TyControls 5.0.
- Ruling: the main form sets `TitleHeight = 35` — in 4.0 an unset title height follows the theme's
  density, 32 px here, and the design's title bar is 35 px — cost if wrong: one property.
- Ruling: `TSetAsideTests` gives its tree 30 s to go, not the shared 2 s — a 182 MB running copy of the
  test program could not be deleted within 2 s of its exit, in the full suite and alone — cost if wrong: a
  leaked file is reported 28 s later.

The designer's editing phase of 2026-12-23 made these:
- Ruling: one change per finished gesture, instead of the spec's Begin, Update, Prepare, Accept and Abort —
  the canvas previews from the scene and the last picture — cost if wrong: a control whose layout reacts
  while it is dragged shows it only on release.
- Ruling: the Object Inspector takes the left side, not the right as the shell design says — a side shows one
  window at a time, and both it and Components are needed — cost if wrong: one line of layout.
- Ruling: a new unit is written into the `.lpi` and the `.lpr` at once, line by line, by
  `tyfpcode.lazarus.lpitext`; the providers still only read — a unit no project lists does not compile with
  it, and only the lines it needs change — cost if wrong: two lines to take out when the new form is not
  wanted.
- Ruling: the project follows a renamed form when the form is saved, not when it is renamed — an undone or
  discarded rename then never reaches the `.lpr` — cost if wrong: a build saves first, so none.
- Ruling: the package of a component joins the project when the component is placed, and stays when the
  component goes, as in Lazarus — cost if wrong: one unused requirement.
- Ruling: TurboPower Internet Professional is not in the delivered designer, though Lazarus shows its
  components — it is MPL-1.1 only and the host links GPL code — cost if wrong: its users add it on the
  Designer Packages page.
- Ruling: a designer with the user's packages is built by lazbuild into `%LOCALAPPDATA%\tyfpcode\designers`,
  checks itself before it is used, and is not rebuilt on its own when TyFPCode or a package changed; the
  standard one serves until the user asks — a build takes minutes of the whole machine — cost if wrong: one
  click after an update.
- Ruling: `Constraints.MinWidth` and `Constraints.MinHeight` that TyControls computes are left out of the lfm
  (R43) — they change with the theme and nobody typed them — cost if wrong: a value typed equal to the
  computed one is not written until `Constraints` is edited.
- Ruling: a test that waits until something has happened gives it 60 s, and the refresh of Source Control eight
  refreshes more, because it rests twice as long as the last one took — the gate runs of 2026-12-23 shared the
  machine with other builds, and starting any program took up to 23 s — cost if wrong: a hang is reported a
  minute later. Budgets that are requirements, such as the five seconds of a compiler probe, stay as they are;
  the fake compilers are started once before they are timed, because a program just written starts late.
- Ruling: the units for designer profiles, package sets and generations are gone — nothing used them, and
  `tyfpcode.app.designerpackages` does what they were for — cost if wrong: none.

The performance work of 2026-12-22 made eight more:
- Ruling: each executable's debug symbols are a file beside it (`-Xg`) — a 203 MB Debug designer host took
  seconds to start for the first time — cost if wrong: a crash report needs the `.dbg` file kept with the
  executable.
- Ruling: the designer host starts when a form unit's Module tab is shown, before Design is chosen — the
  first Design then waits only for the form — cost if wrong: one idle process of 5 MB (15 MB working set) for a
  user who never opens Design.
- Ruling: a designer host that dies before anything was asked of it is not started again until the first
  request — cost if wrong: the first Design after such a death waits for the start.
- Ruling: typed text reaches the language worker 250 ms after the last key, and at once when a completion
  or another request needs it — cost if wrong: diagnostics come 250 ms later.
- Ruling: Source Control refreshes after a change on disk or on request, with a 60 s fallback, instead of
  on a fixed clock — cost if wrong: a change the watcher misses shows at the fallback.
- Ruling: all views share one icon list — cost if wrong: none known; the list draws other sizes when an LCL
  consumer asks for them.
- Ruling: the panels that hold the workbench are square, by a `square` style class in both themes — their
  corners were never seen, and until R31 was answered a rounded one cost about 39 ms per repaint at window
  size — cost if wrong: one style class to remove.
- Ruling: Source Control tells one staged state from another by the head commit and the cached diff, not by
  the tree `git write-tree` names — a refresh must only read the user's repository — cost if wrong: a very
  large staged diff is read and hashed for each refresh, which the snapshot already did.

The second round of that work made six more:
- Ruling: the layout is written one second after its last change, and on closing or relaunching, instead of
  during the click — cost if wrong: a crash within that second loses the last change of a bar.
- Ruling: hidden pages and popovers are built after 700 ms without input, one control at a time, with a
  pause of 100 ms or twice the last step — cost if wrong: about 200 window handles more for a user who
  never opens those pages.
- Ruling: a popover keeps its content between showings, and gives it back only while the window changes its
  scale — cost if wrong: a control that looks for its parent form finds the popup window while hidden.
- Ruling: the hosts around the editor have no frame — cost if wrong: one style class to change back.
- Ruling: the document tabs animate where the system does, since R39 was answered; before, they never did —
  cost if wrong: one property.
- Ruling: a file that comes back with the same text and the same project settings shows the outline it had,
  and the worker is not asked again; an edit forgets every remembered outline — cost if wrong: an outline
  that depends on another file changed on disk stays old until the next edit.

The menus, settings, project options and code hints have their rulings in their design. Building them made these:
- Ruling: Save As gives a unit the name of its new file and takes its form along; the project keeps the unit it
  had, and the new one joins with Add File to Project — cost if wrong: Lazarus replaces it in the project, one
  more step here.
- Ruling: a file that saves itself is not tidied on the lines that hold a caret, and a save that fails is told
  once as a notification, never asked about — cost if wrong: such a line keeps its blanks until Ctrl+S.
- Ruling: a key needs Ctrl, Alt or Meta, or is a function key; anything else types — cost if wrong: somebody wants
  Insert or Escape for a command.
- Ruling: options an older Lazarus kept in another way (manifest levels before version 10 of the project file, ansi
  strings and debug information before versions 9 and 11 of the compiler options) are shown as Lazarus reads
  them and cannot be changed until Lazarus has saved the project once — cost if wrong: a converter for each.
- Ruling: run parameters know `$(ProjPath)`, `$(ProjFile)` and `$(TargetFile)`; any other macro stops the run with
  a message that names it — cost if wrong: Lazarus's other macros one by one.
- Ruling: jumps show their target in the first of several views — cost if wrong: the view with the focus takes
  them, one change in the editor view.
- Ruling: a setting acts while its dialog is open and Cancel takes back every setting and key changed since it
  opened, while project options are only written by OK — a theme or a font has to be seen, a build option does
  not — cost if wrong: two sentences of habit to learn, one flag to change.
- Ruling: Cancel and Escape drop changed project options without a question, as in Lazarus and Delphi — cost if
  wrong: one question to add.
- Ruling: the list of packages for the designer stays a tab — the customer named five dialogs, and this list is
  read beside a form — cost if wrong: it moves into the same dialog host.

The daily gaps to Delphi and Lazarus have their rulings in their design. Building them made these:
- Ruling: the branch on the status bar opens the list of branches, and Source Control has its own icon — cost if wrong:
  one command to exchange.
- Ruling: Pull merges or rebases as the user's own Git configuration says, never opens an editor for the message, and
  leaves a conflict to the merge view — cost if wrong: a choice in the settings.
- Ruling: small files are folded at once and large ones after a rest in typing — cost if wrong: one number.
- Ruling: one project group is open at a time, as in Lazarus — cost if wrong: the tree already draws several.
- Ruling: the adapter writes values through the process and reads them back, because FpDebug's own writing reports a
  failure where it succeeds — cost if wrong: one function to exchange.
- Ruling: values that lie across bytes of a packed record cannot be changed here — cost if wrong: reading the byte
  first and changing its bits.
- Ruling: the options of a package leave out its target platform and linking, since a package is compiled with those of
  the project — cost if wrong: two pages that are already described for projects.
- Ruling: variables, watches, the call stack and the breakpoints stand in trees with columns; the value list with watches
  is gone, and so is the rule that a watch never calls a function — a property is expected to only read — cost if wrong:
  the switch in the settings, "Read properties through their functions".
- Ruling: a function written out in a watch runs when it is typed, at Refresh and at a click on its line, not at each
  stop; until then its last value stays, in grey — it may do anything — cost if wrong: one flag of the question.
- Ruling: resting the pointer on a name never calls anything, so a property without a field of its own shows no value
  there — cost if wrong: one flag.
- Ruling: the tip that opens a value is a part of the window over the editor and not a popup, because a popover of
  TyControls takes the focus (R59) — cost if wrong: it cannot reach over the edge of the window.
- Ruling: a type that does not exist is refused in the line and not in the dialog that asks for it, since the answer
  comes from another process and the window waits for none — cost if wrong: the dialog stays open until the answer.
- Ruling: what a class without debug information hides is said in a line of its own, and the fields of the nearest known
  ancestor follow — cost if wrong: one line.
- Ruling: the chosen frame of the call stack is bold and has no arrow — an icon in a tree is only as wide as its indent
  (R45) — cost if wrong: one column with a mark.
- Ruling: a breakpoint counts a hit when its condition held, and names the count of the present session — cost if wrong:
  one counter more.
- Ruling: the debugger keeps its own width of the side bar, 360 at first — its lines are wider than those of the other
  views — cost if wrong: one number.
- Ruling: a project from outside the open group closes the group; one that is made while a group is open joins it — cost
  if wrong: two conditions.
- Ruling: a shell that ends without an error takes its tab along, and terminals stay when the project changes — cost if
  wrong: one condition each.
- Ruling: the completion list opens at once with the names near the caret; what the worker answers for a text that is
  a few keys older still joins it — cost if wrong: a name that has just gone is offered for a moment.
- Ruling: Ignore is offered for exceptions of Pascal only — an access violation that is passed over reaches the program
  as an exception anyway — cost if wrong: a list of system exceptions.
- Ruling: after Replace in Files all remaining hits are unchecked — they were left out, or the replacement made them —
  cost if wrong: one click on the root.
- Ruling: the gate starts as soon as it is due and does not wait for a quiet machine — the customer said so on
  2026-12-25, since sessions that build TyControls run all the time; this replaces the advice of F120 and F142 — cost if
  wrong: a test with a time limit fails now and then and has to be looked at by itself.
- Ruling: a test with a time limit of 250 ms or less is judged by the fastest of up to five runs (`FastestMs`) — other
  programs can only make a run slower, and one that is slow by itself is slow each time — cost if wrong: a delay that
  shows in some runs only is not noticed.
- Ruling: Step Over and Step Into stop in each `finally` block and handler of the program's own source that is reached,
  Step Out passes the `finally` blocks of the routine it leaves — Visual Studio does the same — cost if wrong: one
  condition.
- Ruling: F2 edits the value, and in Watch the expression when the value cannot be changed — the design asks for the
  value, and a watch has no other key — cost if wrong: one condition.
- Ruling: the code editor has a menu of its own with the commands for what stands under the click, in place of the bare
  one of ATSynEdit — the design puts the next statement there — cost if wrong: one list of commands.
- Ruling: a changed string parameter leaves its old text in memory — the debug information does not tell a `const`
  parameter from one passed by value, and releasing the text of a caller breaks the program — cost if wrong: a few bytes
  that the program does not free.
- Ruling: the next statement is not moved in a file that has been changed since the program was built — its lines are no
  longer those of the program — cost if wrong: one restart where a move would have done.

## F109 — the integration suite assumed a flat Workbench

Not a defect in the product; a defect in what the tests can express. Every integration
suite found controls with `FForm.FindComponent(name)` and counted them over
`FForm.Components`, both of which see only components the form **owns directly**, and
asserted containment with `Child.Parent = ToolWindow`, which sees only the **immediate**
parent. A designer-authored `TFrame` owns its own controls and sits between them and the
tool window, so the first tool area converted broke 20 count assertions, every lookup of
a moved control, and 5 containment assertions.

That is a precondition S3 did not anticipate: **the suite was written against a flat
ownership and parenting model, and the designer pattern is incompatible with it**. Every
later conversion would have paid the same price.

Fixed by expressing the claims as they were always meant: `CountOwnedComponents`,
`FindOwnedComponent` and `FindOwnedComponentOfClass` in `test_support` walk the ownership
tree, and `LivesInside` in `test_mainform_support` walks the parent chain. The helper
change was proved behaviour-preserving **before** any frame existed — same 3113 tests,
same counts, on the still-flat tree — so a later failure could not be confused between
the helpers and the frame.

`LivesInside` lives in `tests/integration/`, not `test_support`, because it needs
`Controls`: putting the LCL into `test_support` drags a widgetset into every headless
core suite, which broke the build outright. The test layer now mirrors the product's own
`src/core` / `src/ui` split for the same reason.

## F114 — FPC cannot link from a deep directory

The stage-exit stranger's-path run cloned the repository into a scratch directory 150
characters deep. Every package compiled; the application then failed to link with
`Error: Can't open object file: …\atsynedit_package\atsynedit_adapter`, the message itself
cut at exactly 255 characters. The object files it named were present.

The limit was measured rather than guessed, with a two-unit program compiled into
directories of increasing depth:

| unit name length | last directory length that links | first that fails |
| --- | --- | --- |
| 1 | 236 | 238 |
| 27 | 217 | 219 |
| 42 | 198 | 202 |

So the internal linker of FPC 3.2.2 fails once **output directory plus unit name** passes
roughly 240 characters — below `MAX_PATH`, and without saying why. Under the configuration
directory every package sits 52 characters deep (`lib\3.2.2-x86_64-win64-win32\atflatcontrols_package\`
is the deepest) and the longest unit name in the dependency set is 40 characters
(`tyControls.Dialogs.ImageCollectionEditor`), which puts the hard ceiling for the
configuration path near 146 characters.

`Get-TyFPCodeLazarusConfigPath` now refuses a path over **120** characters, leaving room for
longer unit names, and its error names `TYFPCODE_LAZARUS_CONFIG` as the remedy. With the
default location that allows a checkout up to 99 characters deep. The same clone, moved to
a 35-character path, built and passed its suite unchanged.

The suites that fixture a temp root carried a full GUID in its name and so tripped the new
limit themselves; they now use eight hex digits, which still gives a unique directory and
keeps the fixtures exercising the *default* configuration location rather than relocating it.

## F113 — the build wrote into directories it does not own

`lazbuild` compiles every package into **that package's own directory**. Building
TyFPCode therefore wrote compiled units into the Lazarus installation (145 of the 569
`.ppu` under `C:\lazarus\lcl\units` were rewritten in one day, leaving `menus.ppu`
inconsistent enough to raise FPC internal error 200208151) and into every dependency
checkout — `D:\Projects\ty-controls`, `D:\Projects\atSynedit` and
`D:\fpcupdeluxe\ccr\bgrabitmap`, which the project's own rules declare read-only inputs.
This is the root cause underneath F111: a shared, mutable, third-party directory that
every build wrote to, so the outcome depended on what earlier builds had left there.

Fixed with the mechanism Lazarus provides for exactly this — the project's build-matrix
`OutDir` override ("override output directory -FU of target"). All ten project files
carry one option, `Targets="-#project,*"`, sending every package except the project
itself to `$(ConfDir)/lib/$(FPCVer)-$(TargetCPU)-$(TargetOS)-$(LCLWidgetType)/$(PkgName)`.
`$(ConfDir)` is the `--pcp` directory, so the Lazarus configuration and every compiled
package live together in one directory chosen by one setting: `build/lazarus-config` by
default, or wherever `TYFPCODE_LAZARUS_CONFIG` points — a directory such as
`D:\Conf\TyFPCode` shared across clones. The cache is keyed by compiler, target and
widgetset, not by TyFPCode's version: the compiled LCL does not depend on TyFPCode's
version, and keying by it would rebuild the LCL on every patch increment.

Proved with a timestamp marker and an empty configuration directory: a full build wrote
**zero** files under `C:\lazarus`, `atSynedit` and `bgrabitmap`, and **zero** compiled
artefacts under `ty-controls` (the 38 files that did change there were the author's own
concurrent commits and source edits, no `.ppu` or `.o` among them). The LCL compiled from
source into the configuration directory, so the damaged `menus.ppu` was never read.

**Developer mode builds a moving target.** The same proof's first attempt failed inside
TyControls because its `main` advanced by several commits mid-build. That is the intended
consequence of building against a library under active repair; it is also why stage and
release gates resolve dependencies from the **lock**, never from a developer override.

## F112 — the licence fingerprint could never be portable

The licence manifest recorded a SHA-256 of `config/dependencies.lock.json` (since retired for the submodule pins), and the gate
compares it on every run. Under default text handling the same tracked file hashes
`b43f987a…` in this checkout and `687bc128…` in a fresh clone, because one holds LF and
the other CRLF. The assertion therefore could not pass anywhere except the machine that
last generated the manifest — every contributor would have met it on their first gate
run, and the obvious response, regenerating the manifest, would have broken it for
everyone else.

Fixed by pinning the file's bytes with `-text` in `.gitattributes`, the mechanism the
byte-fidelity fixtures already use. The alternative — hashing a canonical parse of the
JSON rather than the file — is more robust against this whole class and is the better
answer if a second such fingerprint ever appears.

Found by the pristine-clone gate, and only findable there: in a checkout that generated
its own manifest the assertion always passes.

## F111 — the build required a mutated Lazarus installation

A first build in a pristine clone failed to link with fifty
`Undefined symbol: DEBUGSTART_$DYNQUEUE`-shaped errors, then — after a partial fix — the
same against `WSEXTDLGS`, `MASKEDIT`, `INTERFACES`, `WIN32INT`.

The cause: every project asked for `DebugInfoType dsDwarf3`, while the stock Lazarus
units carry **no debug info at all** (`interfaces.o` in the installation contains zero
`debug_info` strings). Linking a dwarf3 binary against them leaves the per-unit debug
section markers unresolved. This checkout built only because months of builds had
progressively rebuilt parts of `C:\lazarus\lcl\units\` with dwarf3 — **the build
depended on a mutated Lazarus installation, and a clean machine could not reproduce it.**

Fixed by asking for `dsAuto` instead of `dsDwarf3` in the Debug mode of the application,
the tests and the eight workers. A pristine clone then links on the first try with no
rebuild of anything inside the Lazarus installation. The three `.lpk` also carried
`dsDwarf3`, copied from the project files they replaced, and a package's setting reaches
the packages it **requires**; that is removed too, because a package states what it needs
to compile and the projects state the debug format of the binary they produce.

A third contributor to the same failure: `tools/build.ps1` compiled the three packages
**standalone** before the application, so they were built with their own settings and the
application with its own, and the two disagreed about debug format. Building the
application alone linked where the same tree built package-first did not. Those explicit
package builds are removed — the application and test projects build the packages as
dependencies, with one consistent setting — and the version stamp still tracks correctly,
which confirms that `Clear-TyFPCodeVersionUnitCache` was the real fix for F107 and the
standalone builds added at the same time were redundant.

Two things this cost, both worth writing down:

- An intermediate "fix" — priming the unit cache with `lazbuild -B` on a first build —
  appeared to work and was committed. It only worked because the failing attempts before
  it had already converted part of the installation. **Validating a fix against state
  that earlier failures produced proves nothing**; it was reverted once a genuinely fresh
  clone rejected it.
- The two earlier `DEBUGSTART_$...` failures in this checkout were dismissed as transient
  because a retry succeeded. The retry succeeded for the same reason. They were this
  defect leaking, and chasing the root cause then would have found it sooner.

The Lazarus installation on this machine was partly converted by these attempts, and it was
not reinstalled afterwards. Since F113 that no longer matters to this build, which was checked
rather than assumed against the `2c54027` gate's compile log: the 9 search paths into the
installation are source directories holding no `.ppu`, the clone compiled its own 145 LCL units
from source, and neither binary names the installation's LCL unit directories. From the
installation the build reads sources, `lazbuild` and FPC with its RTL units, none of which it
rewrites. "Another machine builds this" is still unproved and belongs with Stage 4's contributor
on-ramp.

## F110 — the protected-access helper cannot be shared

`TTyControlAccess = class(TControl);` exists so a test can call `TControl`'s protected
`Click`. Pascal grants that access only to code **in the same unit as the descendant
declaration**, so moving the one-line type into a shared unit silently removes the access
and the compiler reports `identifier idents no member "Click"` at every call site.

It is therefore declared locally in each test unit that needs it, and duplicating it is
correct Pascal rather than a smell. Recorded because the obvious tidy-up — "this type is
declared in several units, share it" — is wrong, and will look right to the next reader.

## What the inherited gate got right

Three of its assertions earned their keep during Stage 1 by catching defects nothing else
would have: the **version-stamp** assertion caught F107 on its first run; the
**licence-manifest fingerprint** assertion caught a pin advanced without its licence
record being refreshed, which is a `G0-G` compliance defect; and the **CodeTools boundary**
grep still holds the licence line that keeps CodeTools out of `tyfpcode.exe`. They are
worth keeping when the brittle token assertions of F108 are eventually replaced.

## Gate 0

| Item | State |
| --- | --- |
| G0-A lossless Lazarus formats | met |
| G0-B ATSynEdit Document bridge | retired |
| G0-C decisive Designer Host prototype | exited |
| G0-D TyControls Workbench prototype | retired |
| G0-E Language Worker prototype | **conjuncts 4 and 5 open** — cancellable indexing and atomic index-generation replacement. `docs/archive/acceptance/0.1.4.md` records the reason: no index is built. Scoped by what self-hosting needs (design S9). |
| G0-F process and protocol substrate | met |
| G0-G licence and distribution compliance | **sign-off pending**, required before the first externally distributed binary — that is, before Stage 4 |

## What this repository inherited

The project changed hands on 2026-10-26. A previous implementer carried it from `0.1.5`
to `0.9.388` and stopped mid-edit; the working tree arrived without the git history for
those 406 milestones, without build state, and without dependency configuration. The
whole tree is one commit, `93f9a63`. Commit citations in the archived records point at a
history this repository does not contain.

`docs/archive/acceptance/1.0.0.md` is a **retracted** release record. A `1.0.0` was
declared on 2026-09-15 and withdrawn on customer order the same day because the product
was not stable and usable. Every one of the 387 patch increments that followed happened
after that retraction.
