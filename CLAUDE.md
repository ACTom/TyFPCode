# TyFPCode — working notes for Claude

TyFPCode is a Pascal-first IDE for Free Pascal/Lazarus, written in Object Pascal
against the LCL, with all developer tooling in PowerShell on Windows. The approved
design baseline is `docs/superpowers/specs/2026-08-21-tyfpcode-product-design.md`
(5308 lines; sections 13–36 are normative). Read `docs/README.md` first — it maps
questions to sections so you do not have to read the spec end to end.

`0.1.0.x` is **complete and merged**: open one `.lpr/.pas`, edit it, save, build with real
FPC, navigate a diagnostic, run and stop. Its acceptance record is `docs/acceptance/0.1.0.md`
and its full history — 47 rulings, findings F1–F32 — is `docs/status/0.1.0-progress.md`.

The current milestone is `0.1.1.x`, Golden Journey 1: first launch, background toolchain
discovery, per-capability health. The plan is
`docs/superpowers/plans/2026-08-24-tyfpcode-0.1.1-first-launch.md` (14 tasks) and the durable
record of where the work stands is `docs/status/0.1.1-progress.md` — read both before
starting anything.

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
in `docs/status/0.1.1-progress.md`.

## Commands

```powershell
tools\bootstrap-dependencies.ps1   # resolve and register pinned dependencies
tools\build.ps1                    # allocate a Build number, then lazbuild the app
tools\test.ps1                     # lazbuild and run the FPCUnit suite
tools\prepare-version.ps1          # allocate a Build number only (build.ps1 calls it)
tools\smoke-0.1.1.ps1              # the whole 0.1.1.x gate; allocates a Build number
```

**Never put `$PSScriptRoot` in a `param()` default.** Under `[CmdletBinding()]`, PowerShell 5.1
binds parameters before `$PSScriptRoot` exists, so a script invoked with `-File` sees an empty
string and dies in its own param block — but only when that parameter is omitted, since a default
is evaluated only when unbound. `bootstrap-dependencies.ps1` had exactly this and it stayed hidden
for the whole `0.1.0` line, because `build.ps1` and `test.ps1` always pass `-PrimaryConfigPath`.
Resolve such defaults in the body instead, after `$repoRoot`. Fixed and regression-tested in
`tests/scripts/test-bootstrap.ps1`; F33.

The two PowerShell suites under `tests/scripts/` — the only coverage for version
allocation, atomic writes, and dependency-resolution precedence — are wired into
nothing. Run them by hand:

```powershell
tests\scripts\test-version.ps1
tests\scripts\test-bootstrap.ps1
```

### The shell is Windows PowerShell 5.1 — keep it that way

**`pwsh` (PowerShell 7) is not installed on this machine.** Verified: no
`C:\Program Files\PowerShell`, no `PowerShellCore` registry key, `where.exe pwsh`
returns nothing. The available shell is Windows PowerShell 5.1 (Desktop, .NET Framework
4.8). Invoke everything as
`powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools\<script>.ps1`.

This used to block the build. It no longer does: rulings 15 and 16 in
`docs/status/0.1.0-progress.md` made the scripts 5.1-compatible, and `tools/build.ps1`,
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

```
app/          GUI program: tyfpcode.lpr, ui/tyfpcode.mainform.{pas,lfm}
src/core/     document, toolchain locator, process session, version
src/build/    compiler diagnostics parser, direct-FPC build planner
src/run/      local run planner (consumed by TAppController.Run since Task 10)
src/ui/       editor view (ATSynEdit <-> document) and output view (TTyMemo)
src/app/      TAppController — Open/Save/Build orchestration and its seams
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
counter lives in ignored `.state/build-counter.json` (currently 9, so the next
allocation is `0.1.0.10`). Build is allocated **before** compiling, so a failed compile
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
- Authored text is English only — the 5308-line spec contains no CJK. Keep it English
  even when the conversation is in Chinese.

## Traps

- **Both project files pin their own unit search paths, and a new directory is invisible
  until they are edited.** Task 9 set `app/tyfpcode.lpi` to
  `ui;../src/core;../src/build;../src/run;../src/app;../src/ui;../build/generated` and
  `tests/tyfpcode.tests.lpi` to
  `core;support;../src/core;../src/build;../src/ui;../src/run;../src/app;integration` (Task 10
  added `support`, which holds the shared `test_support` temp-tree and fixture helpers); the
  tests project also gained the `tycontrols` package, because `src/ui/tyfpcode.ui.outputview.pas`
  names `tyControls.Memo` in its interface. A suite that never links still reports green.
- **All five command buttons are live since Task 10.** The form owns a `TAppController`, a
  50 ms `TTimer` drives `Poll`, and Open/Save/Build/Run/Stop all delegate to it. `Run` needs a
  build that succeeded *and* `Document.Version = BuiltVersion`; `Stop` is offered during a
  Build as well as a Run, because `aosBuilding` is otherwise left only by an observed exit.
  Nobody has clicked Run or Stop in the running window yet, so the plan's post-Task-10 manual
  journey is still owed. The form constructs exactly one `TATSynEdit` (the Code View);
  Output/Problems is a `TTyMemo`.
- **Check the binary's stamp before judging it.** `build/bin/tyfpcode.exe` currently
  reports `0.1.0.9` for git `c1b08bc`; ask it with `build\bin\tyfpcode.exe --version`
  rather than assuming, and rebuild if HEAD has moved. `tools/build.ps1` burns a
  Build number on every run — to check only that the application still compiles,
  invoke `lazbuild --pcp=build/lazarus-config --bm=Debug app/tyfpcode.lpi`
  directly, which leaves the counter and the generated stamp alone.
- `.gitignore` ignores `*.exe` and `*.res`. Test fixtures and smoke evidence must not
  rely on committing either, and a fresh clone has no `.res` for `{$R *.res}` until
  lazbuild regenerates it.
- `tests/tyfpcode.tests.lpr:49-56` impersonates a fake FPC when `TYFPCODE_FAKE_FPC_LOG`
  is set **and exactly one argument** is passed. The project's own invocation passes two
  (`--all --format=plain`), so a leaked variable cannot green the normal run. A
  one-argument invocation exits 2 — except `-iV`, `-iTP` and `-iTO`, which print a fake
  compiler value and **exit 0 having run nothing**. Know the branch exists before you
  debug an odd exit code, and never invoke the suite with a single argument.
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

The plan is `docs/superpowers/plans/2026-08-24-tyfpcode-0.1.1-first-launch.md` —
14 tasks, executed one at a time under `superpowers:subagent-driven-development`.
TDD is literal: quote the exact command, the exact failure text, and the exact failing
assertion; distinguish a fixture error from a valid RED; prove a regression test by
mutation — revert the fix, confirm RED, restore.

That distinction earns its keep. Task 1's first gate run failed on a broken package link, not
on the version line the step was testing — a fixture error wearing a RED's clothes. Taking it
as the RED would have "proved" an assertion that never ran.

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

**Durable state goes in `docs/status/0.1.1-progress.md`, which is tracked.** The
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
SCR-5 are pending, and the spec text they name must not be touched. Applied requests are kept in
that file rather than deleted, because their text is the record of what changed and why.

Corrections to *plan* text are fair game — several plan defects were repaired only by rulings
in the ignored ledger and will otherwise be reintroduced by the next reader.
