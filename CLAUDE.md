# TyFPCode — working notes for Claude

> **This file changed hands on 2026-10-26 and has not been rewritten yet.**
>
> Read [`docs/status/current.md`](docs/status/current.md) first — it is the only
> document that says what is true now. Then
> [`docs/superpowers/specs/2026-10-27-tyfpcode-takeover-restructure-design.md`](docs/superpowers/specs/2026-10-27-tyfpcode-takeover-restructure-design.md)
> for where the work is going.
>
> The milestone narratives below describe the project as of `0.1.4`. The tree is at
> `0.9.388`: 406 further milestones arrived without their git history, the per-milestone
> records now live under `docs/archive/`, and the branch is
> `feature/0.9-takeover-restructure`. The **conventions, traps and house style below are
> still current and still load-bearing** — those are why this file is kept rather than
> replaced. Corrected at the end of Stage 1: the source is three Lazarus packages under
> `packages/`, the gate is the single `tools/gate.ps1` and runs all four script suites,
> `src/app` is enforced LCL-free by `tyfpcode_app.lpk`, durable state lives in
> `docs/status/current.md`, and work is planned per stage. Sections that still narrate
> `0.1.x` milestones are history, not instructions.


TyFPCode is a Pascal-first IDE for Free Pascal/Lazarus, written in Object Pascal
against the LCL, with all developer tooling in PowerShell on Windows. The approved
design baseline is `docs/superpowers/specs/2026-08-21-tyfpcode-product-design.md`
(5336 lines; sections 13–36 are normative). Read `docs/README.md` first — it maps
questions to sections so you do not have to read the spec end to end.

`0.1.0.x` is **complete and merged**: open one `.lpr/.pas`, edit it, save, build with real
FPC, navigate a diagnostic, run and stop. Its acceptance record is `docs/archive/acceptance/0.1.0.md`
and its full history — 47 rulings, findings F1–F32 — is `docs/archive/status/0.1.0-progress.md`.

`0.1.4.x` is **complete and merged**, and is Golden Journey 3 — the daily Pascal code loop:
an Outline of the active unit, completion at the caret, go to definition across units, find
references across the Project, and diagnostics from unsaved text, all computed by CodeTools in a
**separate `tyfpcode-langworker.exe` process** that the Workbench restarts if it dies. Its plan is
`docs/archive/plans/2026-08-26-tyfpcode-0.1.4-language-worker.md` (14 tasks), its acceptance
record is `docs/archive/acceptance/0.1.4.md` (accepted artifact `0.1.4.10`, 452 tests), and its durable
record is `docs/archive/status/0.1.4-progress.md` — rulings 86a-88, findings F80-F97. **Three artifacts were
rejected by their own manual passes, and `0.1.4.5` was green at 450 tests while not one of the five
capabilities reached the user** — the mirror that feeds all of them was never sent, because a fresh
Document's version is `0` and so is an unused cache slot. Read that record before starting anything.

`0.1.3.x` is **complete and merged**, and is Golden Journey 2: open a real Lazarus `.lpi`
losslessly, list the files it declares, build it with `lazbuild`, navigate a diagnostic into
whichever unit produced it, and hand the project file back byte for byte. Its plan is
`docs/archive/plans/2026-08-26-tyfpcode-0.1.3-lazarus-project.md` (14 tasks), its acceptance
record is `docs/archive/acceptance/0.1.3.md` (accepted artifact `0.1.3.5`, 382 tests), and its durable
record is `docs/archive/status/0.1.3-progress.md` — rulings 70-77, findings F67-F79. **Four artifact
numbers were spent before one was accepted, and `0.1.3.4` was rejected by its own manual pass with
a green 380-test gate** — including a defect that made the headline feature unreachable from the
Open button. Read that record before starting anything.

`0.1.2.x` is **complete and merged** (`033b3ac`), and is the Documents half of
Golden Journey 9: several Documents open at once behind a Document strip, a folder Workspace with
its own Toolchain binding, recent files, a restored session, a debounced recovery journal and the
Recovery Center that reads it, and literal Find/Replace. Its plan is
`docs/archive/plans/2026-08-25-tyfpcode-0.1.2-editor-session.md` (14 tasks) and its durable
record is `docs/archive/status/0.1.2-progress.md` — rulings 60-69, findings F36-F66. Its acceptance record
is `docs/archive/acceptance/0.1.2.md`, accepted artifact `0.1.2.8`, 316 tests. **Read the finding triage in
the progress record before starting anything**: nine of those findings were found by driving the
real window after a green gate, not by the suite.

`0.1.1.x` is **complete**, Golden Journey 1: the Workbench launches into a recoverable Start
Center, discovers FPC and lazbuild in the background without blocking the UI, registers each
Toolchain under a stable ID and immutable fingerprint, binds one as the user-level default, and
lets every capability state its own health. Its plan is
`docs/archive/plans/2026-08-24-tyfpcode-0.1.1-first-launch.md` (14 tasks), its acceptance
record is `docs/archive/acceptance/0.1.1.md`, and the durable record of every ruling and finding is
`docs/archive/status/0.1.1-progress.md` — read the last two before starting anything.

## Where the work is

The repository root **is** the project — open `D:\Projects\TyFPCode` and the code is there.
`main` carries every completed milestone; a milestone under construction lives on its own
`feature/<version>-<name>` branch in this same checkout and merges back with `--no-ff` once
its acceptance record is signed, so `git log --first-parent main` reads as the milestone
history.

This replaced an inherited layout in which one long-lived worktree under `.worktrees/` held
everything while `main` stayed at four files. That hid the code from the repository root and
let `main` fall 73 commits behind. `.worktrees/` remains gitignored and remains available for
genuine parallel work — a hotfix while a milestone is mid-flight — but a worktree is created
for one purpose and removed when that purpose ends. It is not where the project lives.

**Removing a worktree destroys gitignored state unless you migrate it first.**
`.state/build-counter.json` is the monotonic Build counter, and losing it breaks a stated
invariant; `build/logs/` are the retained compile logs the version policy requires;
`build/generated/tyfpcode.version.inc` and `build/lazarus-config/` are what `tools/test.ps1`
and `lazbuild` need in order to run at all; `config/dependencies.local.json` names this
machine's dependency overrides; `.deps/` holds the pinned clone of every dependency that has
no local override. None of them are in git.

`.deps/` is the one that was actually lost, and the reason is worth keeping: verifying *before*
the deletion proves nothing, because the suite and the application were still reading `.deps/`
out of the worktree that was about to be removed. **A pass that runs before the deletion cannot
prove independence from the thing being deleted.** Re-run the gate afterwards. If package links
are dangling, `tools/bootstrap-dependencies.ps1` reclones at the locked revisions and
re-registers all five links; that is the repair, and it costs no Build number. Recorded as F34
in `docs/archive/status/0.1.1-progress.md`.

## Commands

```powershell
tools\bootstrap-dependencies.ps1   # resolve and register pinned dependencies
tools\build.ps1                    # allocate a Build number, build packages, app and workers
tools\test.ps1                     # lazbuild and run the FPCUnit suite
tools\prepare-version.ps1          # allocate a Build number only (build.ps1 calls it)
tools\gate.ps1                     # the whole gate; -Version defaults to config/version.json
tools\make-packages.ps1            # regenerate the three .lpk from the source tree
tools\roundtrip-lpi.ps1            # -Mode Prepare / -Mode Compare: the spec 30.3 no-op round trip
tools\make-lpi-fixtures.ps1        # regenerate the G0-A .lpi corpus byte for byte
```

**Never put `$PSScriptRoot` in a `param()` default.** Under `[CmdletBinding()]`, PowerShell 5.1
binds parameters before `$PSScriptRoot` exists, so a script invoked with `-File` sees an empty
string and dies in its own param block — but only when that parameter is omitted, since a default
is evaluated only when unbound. `bootstrap-dependencies.ps1` had exactly this and it stayed hidden
for the whole `0.1.0` line, because `build.ps1` and `test.ps1` always pass `-PrimaryConfigPath`.
Resolve such defaults in the body instead, after `$repoRoot`. Fixed and regression-tested in
`tests/scripts/test-bootstrap.ps1`; F33.

The four PowerShell suites under `tests/scripts/` — the only coverage for version
allocation, atomic writes, dependency-resolution precedence, the build helpers and the
gate's own parsing — are run by `tools/gate.ps1`. They are not part of `tools/test.ps1`;
run them by hand while working on tooling:

```powershell
tests\scripts\test-version.ps1
tests\scripts\test-bootstrap.ps1
tests\scripts\test-build.ps1
tests\scripts\test-gate.ps1
```

**Developer mode needs bootstrap run first.** With `config/dependencies.local.json`
pointing at a live TyControls checkout, the checkout's revision differs from the lock and
plain bootstrap refuses it. Run `tools\bootstrap-dependencies.ps1 -Dev` once, then
`tools\test.ps1 -SkipBootstrap`; neither `test.ps1` nor `gate.ps1` passes `-Dev` through.
Stage and release gates run in lock mode, never in developer mode.

**Keep the Lazarus configuration path short.** Every package compiles into the
configuration directory (`build/lazarus-config`, or `TYFPCODE_LAZARUS_CONFIG`), and FPC
3.2.2's internal linker cannot open an object file once its directory and unit name pass
about 240 characters. The helper refuses a configuration path over 120 characters. This
checkout uses `D:\Conf\TyFPCode`. F114.

### The shell is Windows PowerShell 5.1 — keep it that way

**`pwsh` (PowerShell 7) is not installed on this machine.** Verified: no
`C:\Program Files\PowerShell`, no `PowerShellCore` registry key, `where.exe pwsh`
returns nothing. The available shell is Windows PowerShell 5.1 (Desktop, .NET Framework
4.8). Invoke everything as
`powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools\<script>.ps1`.

This used to block the build. It no longer does: rulings 15 and 16 in
`docs/archive/status/0.1.0-progress.md` made the scripts 5.1-compatible, and `tools/build.ps1`,
`tools/test.ps1`, `tests/scripts/test-version.ps1` and `tests/scripts/test-bootstrap.ps1`
all run to completion here. Do not reintroduce a PowerShell 7 dependency — nothing
declares `#requires -Version 7`, so such a dependency fails at the call site, deep in a
run, rather than at the top of the script. Two APIs are the known traps, both already
removed:

- `[System.IO.File]::Move($source, $destination, $overwrite)` — the 3-argument overload is
  .NET Core 3.0+ only. `tools/prepare-version.ps1` uses `[System.IO.File]::Replace` with
  `[NullString]::Value` when the destination exists and 2-argument `Move` when it does not.
  A bare `$null` in place of `[NullString]::Value` fails: PowerShell converts it to an
  empty string and `Replace` rejects the path.
- `ProcessStartInfo.ArgumentList` — does not exist on .NET Framework. `tests/scripts/`
  builds the child command line with a local `ConvertTo-ProcessArgumentString` helper that
  applies the `CommandLineToArgvW` quoting rules, so the spaced-path mandate still holds.

Builds `0.1.0.1`–`0.1.0.6` were produced while `pwsh` was present; those logs are genuine.
Build `0.1.0.7` is the first produced under 5.1.

One thing bootstrap can still hide: it runs lazbuild five times to register packages
before the application compile at `tools/build.ps1:29` — **seeing lazbuild output does not
mean the application itself compiled**.

`lazbuild.exe` is present at `C:\lazarus\lazbuild.exe`; FPC is 3.2.2 for x86_64-win64.

## Layout

The units under `src/` are compiled through three runtime-only Lazarus packages in
`packages/`, regenerated from the tree by `tools/make-packages.ps1`: `tyfpcode_core`
(every LCL-free directory), `tyfpcode_app` (`src/app`, requires only core, **no LCL**) and
`tyfpcode_ui` (`src/ui`). A new unit in an existing directory needs a package
regeneration, not a search-path edit.

```
packages/     tyfpcode_core.lpk, tyfpcode_app.lpk, tyfpcode_ui.lpk (generated)
app/          GUI program: tyfpcode.lpr, ui/tyfpcode.mainform.{pas,lfm}
src/core/     document, document store, workspace identity, session, recovery journal,
              literal find/replace, toolchain locator + identity/fingerprint, toolchain
              registry, async discovery, capability health, user settings, process session,
              version
src/build/    compiler diagnostics parser, direct-FPC build planner, lazbuild planner
src/lazarus/  .lpi reader (original bytes + DOM, never a writer) and its projection into a Project
src/lang/     Analysis Context record and its builder, the line protocol, the language client
worker/       tyfpcode-langworker.lpr and its engine + mirror set — the ONLY place CodeTools is named
src/run/      local run planner (consumed by TAppController.Run since Task 10)
src/ui/       editor view (ATSynEdit <-> document), output view, Start Center view,
              Recovery Center view, Project Explorer and Outline view (TTyMemo)
src/app/      TAppController — Open/Save/Build orchestration and its seams; Start Center model;
              Recovery Center model
tests/core/   FPCUnit suites          tests/scripts/  PowerShell suites
tests/support/  shared FPCUnit helpers  tests/integration/  suites needing real FPC
tools/        build, test, bootstrap, version allocation
config/       version.json, dependencies.lock.json (tracked)
build/        all generated output (ignored)
docs/         spec, plans, status
```

Three of five dependencies currently resolve from developer-local checkouts named in
the ignored `config/dependencies.local.json` (`D:\Projects\ty-controls`,
`D:\Projects\atSynedit`, `D:\fpcupdeluxe\ccr\bgrabitmap`) rather than pinned `.deps/`
clones. Revisions are still verified. Those external checkouts are read-only inputs —
never modify them.

## Conventions that break things if you change them

**The process seams live in `tyfpcode.core.process`, not in the controller.** `ITyProcessRunner`,
`ITyProcessFactory` and `TProcessSessionFactory` moved there in `0.1.1.x` so `src/core` units —
discovery, above all — can reach a real runner without depending on `src/app`. `tyfpcode.core.process`
names no other `tyfpcode.*` unit at all; keep it that way.

**CodeTools is named only under `worker/`, and the gate enforces it.** `tools/gate.ps1`
greps `src/` and `app/` and fails the build if any unit there names a CodeTools unit. This is an
architectural boundary — it is what makes the worker replaceable and the Workbench headlessly
testable — **and a licence boundary**: CodeTools is plain GPL-2-or-later with no linking exception,
unlike every other Lazarus work here, so it must stay out of `tyfpcode.exe`. F80. `src/lang/`
carries the protocol and the client and knows nothing about CodeTools; `TTyAnalysisContext` is a
plain record in its own unit precisely so the worker can link it without linking `src/core`.

**Nothing waits for the worker.** Every request is issued with a correlation id and the Document
version, answered on the poll tick, and dropped if a newer version has superseded it. A response
carries the kind that asked for it — remembering the last kind sent misroutes the moment two
requests are in flight, which the outline refresh guarantees. F90.

**Pascal**

- Unit name equals filename, dotted lowercase mirroring the directory:
  `tyfpcode.<layer>.<thing>`. `tests/tyfpcode.tests.lpi` pins each `<UnitName>`, so a
  rename means editing the `.lpi` too.
- One deliberate exception: the main form is `tyfpcode.mainform`, not
  `tyfpcode.ui.mainform`, despite living in `app/ui/`. Named in `app/tyfpcode.lpr` and
  `app/tyfpcode.lpi`. Leave it.
- Test methods must be `published` — FPCUnit discovers by RTTI. Moving one to `public`
  silently stops running it while the suite still reports green.
- Append to enums, never insert — and note that **nothing will catch you if you don't**.
  `Ord()` is used two ways in tests: to build byte fixtures
  (`RawBytes([Ord('s'), Ord('o'), …, $0A])`, 110 of 132 occurrences) and to satisfy
  FPCUnit's `AssertEquals` overload. In the latter case both sides are enum ordinals
  (`test_diagnostics.pas:40`, `test_document.pas:313`), so no test compares an ordinal to
  a literal. Declaration order is a persisted-data contract with no test coverage.
- Exception and error text is contractual. `tests/core/test_toolchain.pas` asserts
  `Pos('timed out', ...)` and `Pos('not found', ...)` against `ErrorReason`. Rewording
  a message breaks tests.
- Two error idioms, never mixed: stateful resources raise (`ETyDocumentError`,
  `RaiseLastOSError`); query and parse units never raise and return typed results
  (`TFpcToolchain.IsValid` + `ErrorReason`, `TryParse(...; out ...): Boolean`).
- Record fields are bare and public; class fields are `F`-prefixed and private. Tests
  read `Toolchain.Executable` directly. This split is a contract, not taste.
- `{$mode objfpc}{$H+}` on line 3 of every file; `{$modeswitch advancedrecords}` on
  line 4 only where records have methods.
- Keep interface `uses` minimal. In `src/core` and `src/build` it is `Classes`/`SysUtils`
  only, plus `Process` in the toolchain unit. The UI layer necessarily exposes more —
  `ATSynEdit`/`ATSynEdit_Carets` and — from Task 9's output view — `tyControls.Memo` in `src/ui`; the LCL and the wider `tyControls.*` set in `app/ui`.
  `src/app` names `Classes`/`SysUtils` plus the `tyfpcode.*` units it orchestrates and
  **nothing from the LCL** — `TAppController` must stay drivable headlessly, which is what
  lets `tests/core/test_controller.pas` cover the whole Open/Save/Build policy.
  `Windows`, `BaseUnix`, and other OS units always go in `implementation`; that is what
  keeps `{$IFDEF WINDOWS}` out of consumers.

**PowerShell**

- `$ErrorActionPreference = 'Stop'` near the top of every entry-point script; the
  dot-sourced `tools/lib/TyFPCode.Dependencies.ps1` inherits it from its caller. No
  per-call `-ErrorAction Stop` exists anywhere, so that line is the only thing making
  cmdlet failures terminate.
- `throw` message text is control flow. `bootstrap-dependencies.ps1` branches on
  `-like '*unavailable while offline*'`; the script suites assert on
  `'revision mismatch'`, `'nonnegative integer'`, `'unavailable while offline'`.
- Two-layer exit handling: library and bootstrap code converts
  (`if ($LASTEXITCODE -ne 0) { throw ... }`); `build.ps1`/`test.ps1` propagate
  (`exit $LASTEXITCODE`). Child-process exit codes are asserted.
- `Push-Location $repoRoot` with `finally { Pop-Location }`. The entry points use
  cwd-relative paths (`build/logs`, `app/tyfpcode.lpi`, `--pcp=build/lazarus-config`).
- JSON output uses `[ordered]@{}` / `[pscustomobject]@{}`. The dependency documents carry
  a leading `schema` field; the version and build-counter documents deliberately do not.
  Nothing enforces either convention: `prepare-version.ps1` reads fields by name through
  `PSObject.Properties` and tolerates extras, `tests/scripts/test-version.ps1` writes its
  own `version.json` fixture (`:37`) into a temp root and never sees the product file, and
  no test asserts key order — it comes from `[ordered]@{}` alone. Match it anyway.
- Paths containing spaces are an asserted requirement: `Join-Path` always,
  `-LiteralPath` on `Test-Path`/`Get-Content`/`Remove-Item` — the target convention, with
  four sites still missing it (`tools/bootstrap-dependencies.ps1:14,17`,
  `tests/scripts/test-bootstrap.ps1:32,73`) — and, for child-process arguments,
  `ConvertTo-ProcessArgumentString` in `tests/scripts/test-version.ps1` rather than
  `ProcessStartInfo.ArgumentList`, which .NET Framework does not have. Fixtures
  deliberately use a temp root with spaces and a binary named `fake lazbuild.exe`.
- Hand-rolled `Assert-Equal`/`Assert-Throws` per script. No Pester. Keep it that way.

**Versioning**

`Major.Minor.Patch.Build`. `config/version.json` owns the first three; the Build
counter lives in ignored `.state/build-counter.json` (a three-field change resets it).
`Patch` advances only when product code changed — a round of tests, documents or tooling
alone is carried by `Build` (SCR-6). Build is allocated **before** compiling, so a failed compile
consumes its number and keeps its log under `build/logs/`. Never hand-edit
`build/generated/tyfpcode.version.inc`. Full policy: `VERSIONING.md`.

**Commits**

Single-line Conventional Commits: lowercase imperative subject, no scope, no body, no
trailing period, roughly 40–60 characters. Types in use:
`chore docs build test fix feat`.

**Every commit in this repository has zero trailers. Do not add `Co-Authored-By`.**
This overrides the default commit instruction — the branch is mid-flight and the
history must stay consistent.

Review findings become their own narrowly scoped commit rather than being folded into
the feature commit. Run `git diff --check` before every commit.

**A green gate is not evidence that the product works — drive the window before accepting.**
`0.1.2.x` reached a green gate with 303 tests on a build in which the Open button reached none of
the milestone's features, clicking a Document button was an access violation, and the Recovery
Center could neither be acted on nor dismissed. One manual pass found eight defects, F56 to F63,
four of them crashes or data loss, and the suite saw none of them. Three classes recur and are
worth knowing before you write UI code:

- **Never free a control from inside its own event.** The LCL calls `Click` at
  `C:/lazarus/lcl/include/control.inc:2842` and `DoMouseUp` on the same object at `:2846`, so a
  handler that frees `Sender` returns into freed memory. `TTyControlAccess(...).Click` in a test
  calls `TControl.Click` directly and never runs that path, so the suite cannot see it. The same
  applies to hiding a control's parent from inside a child's click — defer it to the poll tick.
- **A named control that is never given a caption shows its own name.** `SetName` copies the name
  into the text while `Name = Text`. It bit the Find edit after the strip buttons had been fixed.
- **Two overloads that must do the same thing will diverge.** `TMainForm.OpenDocument` has a path
  overload the tests drive and a no-argument overload the button drives; a feature added to one
  and not the other is invisible and total. They share one tail now.

## House style — cosmetic, but match it

- **The Pascal sources contain zero comments.** Not one `//`, `{ }`, or `(* *)` across
  ~6700 lines; every brace is a compiler directive. Intent lives in long identifiers,
  assertion messages, and exception strings. Follow this. If a line needs a comment to
  be understood, rename something instead.
- `Ty` infix on product-owned types (`TTyDocument`, `ITyTextSurface`,
  `ETyDocumentError`); domain-vocabulary types go without (`TFpcToolchain`,
  `TCompilerDiagnostic`).
- `A`-prefixed parameters, unprefixed PascalCase locals, 2-space indent, ~80 columns.
- Tests use real resources — real temp directories, real threads, real child processes,
  real Win32 handles. Doubles are hand-written and few: `TFakeTextSurface`
  (`tests/core/test_editor_binding.pas`), `TUnstoppableProcessSession`
  (`tests/integration/test_build_run.pas`), and the fakes in
  `tests/core/test_controller.pas` that stand in for dialogs, the output surface, the toolchain
  locator, and the process factory — declared in that unit's *interface* so
  `tests/integration/test_controller_build.pas` can reuse them while driving a real FPC. Do not
  introduce a mocking framework.
- PowerShell: full cmdlet names, no aliases, full-word camelCase locals
  (`$temporaryPath`, not `$tmp`), approved-verb `Verb-TyFPCodeNoun` for shared library
  functions.
- Authored text is English only — the 5336-line spec contains no CJK. Keep it English
  even when the conversation is in Chinese.

## Traps

- **Product units reach the projects through the three packages; test units still do not.**
  A new unit under `src/` needs `tools/make-packages.ps1`, not a search-path edit. The test
  project still lists its own suites: **a suite registered in neither `tests/tyfpcode.tests.lpr`
  nor `tests/tyfpcode.tests.lpi` never links, never runs, and the suite still reports green.**
  Watch the reported test count across a task: an unchanged count after adding a suite means it
  was never registered. Entry numbering in the `.lpi` is contiguous — `Count="161"` covers
  `Unit0`..`Unit160` — so removing a suite means renumbering the entries after it. The tests
  project alone sees `worker/`; the application must **never** see it, which is what keeps
  CodeTools out of `tyfpcode.exe`.
- **`TAppController` does not own a Document; it reads the active one through
`TTyDocumentStore`.** `FStore` replaced `FDocument` in `0.1.2.x`, the `Document` property became a
getter over `FStore.Active`, and `Documents` exposes the store. **Open adds rather than replaces** —
the open-time "discard your changes?" prompt is gone, and that decision now lives in
`CloseDocument`/`ConfirmClose`. Ruling 62.

**The Workbench's destruction order is load-bearing and is written down because getting it wrong
is an intermittent crash on exit.** `TMainForm.Destroy` stops the timer, **captures and saves the
session before freeing the controller** — the session reads the store the controller owns — then
frees the Start Center model and view, the recovery view and model, the journal, the session, the
finder, the settings, the registry, and the Workspace last, because the session and the journal
were constructed from its state directory.

**Eleven command buttons are live.** The form owns a `TAppController` and a
  `TTyStartCenterModel`, and one 50 ms `TTimer` drives both `Poll`s plus the recovery journal.
  Open/Save/Build/Run/Stop/Start Center/Bind Toolchain/Find and, since `0.1.4.x`,
  Complete/Definition/References all delegate. `Run` needs a build that
  succeeded, and then **two different staleness rules**: with no Project open it needs
  `Document.Version = BuiltVersion`; with a Project open it needs no declared unit to be modified,
  because the build is of files on disk rather than of the active Document. `Stop` is offered
  during a Build as well as a Run, because `aosBuilding` is otherwise left only by an observed exit.
  The first seven were driven by hand against a real window for `0.1.1.x` and are recorded in
  `docs/archive/acceptance/0.1.1.md`.
  The form constructs exactly one `TATSynEdit` (the Code View) and exactly **five** `TTyMemo`s —
  Output/Problems, the Start Center, the Recovery Center, the Project Explorer and, since
  `0.1.4.x`, the Outline — which `tests/integration/test_mainform_startcenter.pas` asserts. The
  completion popup is a `TListBox` on a `TTyPanel`, deliberately not an editor. **One `TATSynEdit`
  with several Documents open is this increment's standing evidence that G0-B has not quietly been
  retired; changing that assertion is a Gate 0 event, not a test update.**
- **Hiding the Start Center belongs to the form, not to the controller.** `TAppController` knows
  nothing about the panel, which is what keeps it headless and drivable by
  `tests/core/test_controller.pas`. Both the Open button and the integration suite go through
  `TMainForm.OpenDocument`.
- **Both `OpenDocument` overloads must reach the extension branch, and only one of them is
  tested.** `.lpi` routes to `OpenProject` and everything else to `OpenFile`; that decision lives in
  the *path* overload. The no-argument overload — what the Open button calls — must therefore ask
  `FDialogs.AskOpenPath` itself and delegate, **not** call `TAppController.OpenFile`, which asks the
  dialog on the controller's side of the seam and never returns the path to the form. It did exactly
  that for the whole of `0.1.3.x` until the manual pass, and every `.lpi` opened through the button
  became a Document. F77, and F57 before it. The suite drives only the path overload, so nothing but
  clicking catches this.
- **A Build that is going to be refused still saves the document first.**
  `tyfpcode.app.controller.pas:558` saves before `:560` resolves the Toolchain. A user with no
  compiler who clicks Build gets their file written and *then* the refusal. Shipped `0.1.0.x`
  behaviour, covered by `BuildSavesDirtyContentBeforePlanning`; it surprises people who meet it
  head-on, so it is written down.
- **Check the binary's stamp before judging it.** Ask it with `build\bin\tyfpcode.exe --version`
  rather than assuming, and rebuild if HEAD has moved. `tools/build.ps1` burns a
  Build number on every run — to check only that the application still compiles,
  invoke `lazbuild --pcp=build/lazarus-config --bm=Debug app/tyfpcode.lpi`
  directly, which leaves the counter and the generated stamp alone.
- `.gitignore` ignores `*.exe` and `*.res`. Test fixtures and smoke evidence must not
  rely on committing either, and a fresh clone has no `.res` for `{$R *.res}` until
  lazbuild regenerates it.
- `tests/tyfpcode.tests.lpr` impersonates a fake FPC when `TYFPCODE_FAKE_FPC_LOG` is set and
  exactly one argument is passed. **Since `0.1.1.x` it also requires `tyfpcode-fake-fpc.marker`
  beside the log and halts 2 when it is absent**, so a leaked variable can no longer make the
  binary exit 0 having run nothing. `TToolchainTests.SetUp` writes that marker into its own
  per-case fixture directory; delete that line and six toolchain cases redden. The guard halts
  rather than falling through on purpose: FPCUnit's `TTestRunner.DoRun` answers an unrecognised
  option with `Writeln(S); Exit;` and never assigns `ExitCode`, so returning `False` would have
  left the exit status at 0 both before and after the fix. F9.
- **The discovery and identity units read two more environment variables.** `TYFPCODE_FPC` (from
  `0.1.0.x`) and `TYFPCODE_LAZBUILD`, each checked before `PATH`. `tests/core/test_toolchain.pas`,
  `test_toolchain_identity.pas` and `test_toolchain_source.pas` all save and restore them per
  case, so an integration case cannot observe a value a core case installed.
- `lazbuild` output on this machine is Chinese-locale. FPC's own diagnostics stay
  English, so the diagnostics parser is unaffected — but anything parsing lazbuild
  output must not assume English.
- **Piping a native command through `2>&1 |` under `$ErrorActionPreference = 'Stop'` aborts the
  script.** PowerShell 5.1 wraps each stderr line in a `NativeCommandError`, and under `Stop`
  that terminates. `tools/build.ps1` was written that way and is now fixed (F12): it drops to
  `Continue` around the compiler call, restores the previous value in a `finally`, and captures
  `$LASTEXITCODE` before the pipeline can disturb it. `tests/scripts/test-version.ps1` holds the
  regression — a fake compiler that writes to `StdErr` and halts 3 — and reverting the fix still
  turns it RED.
  The trap is only closed *inside `build.ps1`*. It is live for anything you write: a `git clone`
  during Task 2 was killed this way, because clone progress goes to stderr. lazbuild itself
  writes even `Error:` lines to stdout, which is why every log before `build-0.1.1.1.log` looked
  fine — the defect was always in the stderr half, and nothing had exercised it.

## How we work

Work is planned **per stage** of the release ladder, one plan and one acceptance record each,
under `docs/superpowers/plans/`. The current plan is named in `docs/status/current.md`; a stage
needs its own dated plan before any work starts. Trace every commitment in the design into a
task when writing that plan — Stage 1's plan silently dropped two. The archived
`2026-08-26-tyfpcode-0.1.4-language-worker.md` is still worth reading as a method: its Task 2 was
deliberately placed *before* the feature that depends on it, and it overturned a pre-planning
conclusion that had been reached with the wrong instrument.
TDD is literal: quote the exact command, the exact failure text, and the exact failing
assertion; distinguish a fixture error from a valid RED; prove a regression test by
mutation — revert the fix, confirm RED, restore.

That distinction earns its keep. Task 1's first gate run failed on a broken package link, not
on the version line the step was testing — a fixture error wearing a RED's clothes. Taking it
as the RED would have "proved" an assertion that never ran.

**Run the whole gate after every task that moves code, not only the suite.** The gate still
carries over a thousand assertions that match tokens in named source files (F108), so a
refactor the suite accepts can break it. Stage 1's frame conversion did exactly that, and the
gate stayed red unnoticed until the stage-exit run. `tools/gate.ps1 -SkipRelease` in a checkout
whose packages are already compiled is the cheap form.

**Reach green and commit *before* you mutate.** `git checkout -- <path>` restores the last
*committed* content, so running it mid-TDD-cycle — before the implementation under test has been
committed — silently reverts to the previous task's stub and destroys the work. Where a mutation has
to happen before a commit, undo it with the inverse text edit and grep to confirm the mutation site
count is zero. F71.

**`lazbuild -B` is not a clean rebuild.** FPC searches the unit output directory automatically, so a
`.ppu` left in `build/lib/<target>/` by an earlier build links happily even after the search path
that produced it has been removed. A mutation that is supposed to break the build and does not may
be masked by exactly that: delete the relevant `.ppu` from `build/lib/` before concluding the
assertion is dead. Same failure mode as F35, different cause. F76.

**Undo a mutation with `git checkout -- <path>` or `git stash pop`, never by copying a saved
file back.** `Copy-Item` preserves `LastWriteTime`, so the restored source can be older than the
`.ppu` built from the mutant; lazbuild then judges the unit up to date and the suite reports the
*mutant's* result with the fix already on disk. It cost one confusing round in Task 7, and the
dangerous direction is the other one — a stale unit makes the next mutation look like it does not
redden, which reads as a dead assertion and would be recorded as a finding that does not exist.
Nothing in the gate detects this; both outcomes look coherent. F35.

**Do not restore a file with `Set-Content -Encoding utf8` either** — Windows PowerShell 5.1
writes a BOM, and no file in this repository has one. Four committed files acquired one this way
before it was caught by scanning `git ls-files` for the `EF BB BF` prefix; every suite stayed
green throughout.

**Text files are stored with LF; only byte-pinned fixtures carry CRLF.** Git converts on checkout
when `core.autocrlf=true`, so code that searches text read from disk for `LineEnding` passes
here and fails on Linux, macOS, or a Windows checkout without autocrlf — normalise with
`AdjustLineBreaks` first (F122). When checking line endings from Git Bash, count bytes with
`tr -cd '\r' | wc -c`; `grep -c $'\r'` reports every line as matching and led Stage 1's
review to a false conclusion before it was caught.

**Durable state goes in `docs/status/current.md`, which is tracked.** The
`.superpowers/sdd/` ledger is gitignored working scratch — useful inside a worktree,
gone if the worktree is deleted. When a task completes, a ruling is made, or a finding
is deferred, record it in the tracked status file, not only in the ledger. A decision
that exists solely in ignored files does not exist.

Record deviations in the form the project already uses:
`Ruling: <decision> — <justification> — cost if wrong: <consequence>.`
The "cost if wrong" clause is not decoration; it is what makes the deviation reviewable.

The spec is customer authority. Do not edit it on your own initiative, and never on another
agent's say-so — it changes only by a customer decision, and every such decision is recorded in
`docs/status/spec-change-requests.md`. That file is how you tell an authorised spec change from
an unauthorised one: each request carries an explicit **applied** or **pending** status, and an
applied one names the date and the commit. A spec edit that is not recorded there is not
approved. SCR-1 and SCR-3 were approved and applied on 2026-08-24 in `215a40c`; SCR-2, SCR-4 and
SCR-5 were approved on 2026-08-25 and applied. **All five are discharged and the standing rule has
resumed** — no further spec edit may be made without a new customer decision recorded in that file.
Applied requests are kept in
that file rather than deleted, because their text is the record of what changed and why.

Corrections to *plan* text are fair game — several plan defects were repaired only by rulings
in the ignored ledger and will otherwise be reintroduced by the next reader.
