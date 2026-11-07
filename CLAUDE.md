# TyFPCode

A Pascal-first IDE for Free Pascal and Lazarus, written in Object Pascal against the LCL.

Read [`docs/status/current.md`](docs/status/current.md) first: it says what is true now, the
findings still open and which stage the work is in. [`docs/README.md`](docs/README.md) maps questions
to the product spec. History lives in `docs/archive/`; do not treat it as instructions.

## Build and test

The Lazarus project files are the build. Nothing in `tools/` is needed to compile.

```text
lazbuild --bm=Debug ide/tyfpcode.lpi        or open tyfpcode.lpg in the IDE
```

The Workbench finds its workers beside its own executable and the suite drives it, so build the
application and workers before the tests.

```powershell
tools\build.ps1 [-BuildMode Release]   # all nine programs, stamped with revision and fingerprint
tools\test.ps1                         # compile and run the FPCUnit suite
tools\gate.ps1                         # both modes, the suite, the script suites, every boundary
tests\scripts\test-build.ps1           # also test-gate.ps1; the gate runs both
```

Invoke scripts as `powershell.exe -NoProfile -ExecutionPolicy Bypass -File <script>`. The shell is
Windows PowerShell 5.1; `pwsh` is not installed and must not become a dependency.

Output goes under `build/<Debug|Release>/`, in `bin`, `lib/<cpu>-<os>/<project>` and
`packages/<cpu>-<os>-<ws>/<package>`. Each mode owns its own, so switching recompiles nothing. The build
matrix in every project file sets this, and it never writes into the Lazarus installation or `deps/`.

The version lives in `VersionInfo` in every `.lpi`, which must all agree; `Build` changes only when an
Artifact is cut (`VERSIONING.md`). `Patch` advances only when product code changed.

Projects name external packages (TyControls, ATSynEdit and what they need) and never say where they live:
users install them as they prefer, usually through the Online Package Manager. Only TyFPCode's own three
packages carry `DefaultFilename`. The submodules under `deps/` exist for the tools, which register them in
their own configuration directory so the gate proves one set of revisions; run `git submodule update --init`
before using `tools/`, never `--recursive`. After changing a pin, run `tools\generate-license-manifest.ps1`.
Never edit `deps/` in place; `docs/status/customer-decisions.md` CD-2 says how a dependency changes.

## Layout

```text
ide/          the GUI program and TMainForm
src/core      documents, session, journal, workspace, toolchain, process seams, settings, version
src/build     diagnostics parser, build planners, output model
src/lazarus   .lpi/.lpk/.lpg providers (original bytes plus DOM, never a writer)
src/lang      the language protocol and client
src/app       TAppController and the models: all policy, no LCL, not the GUI program
src/ui        LCL views and designer frames
src/...       term vcs create doc design debug test diag ext ops run multiview: feature domains
worker/<name> eight helper programs, one directory each
packages/     tyfpcode_core (every LCL-free directory), tyfpcode_app, tyfpcode_ui
tests/        unit, integration, support, fixtures, scripts
languages/    translation catalogs
deps/         pinned dependencies, for the tools and the gate
```

Project and package files are owned by the IDE and match what it writes; session state goes to the
ignored `.lps`. A new unit under `src/` is added to its package in the IDE. A new test suite must be registered in both
`tests/tyfpcode.tests.lpr` and `.lpi`, or it never runs and the suite stays green: watch the test count.

## Boundaries that are enforced

- **CodeTools appears only under `worker/`.** It is plain GPL with no linking exception, so this is a
  licence boundary as well as an architectural one. The application project never sees `worker/`.
- **`src/core` names only `src/core`.** `tyfpcode_app` does not require the LCL, so `TAppController`
  stays headlessly testable. OS units such as `Windows` go in `implementation`.
- **Nothing waits for a worker.** Requests carry a correlation id and the Document version, are answered
  on the poll tick, and are dropped when superseded. A response carries the kind that asked for it.
- **Three `TATSynEdit` hosts, the split Code Views, however many Documents are open.** Documents share them
  rather than each owning an editor. Changing that test is a Gate 0 event.

## Conventions that break things

- Test methods must be `published`; FPCUnit finds them by RTTI, and a `public` one silently stops running.
- Append to enums, never insert: declaration order is a persisted-data contract nothing tests.
- Exception and error text is contractual, in Pascal and in PowerShell `throw`: tests and scripts match it.
- Stateful resources raise; query and parse units return typed results and never raise. Do not mix them.
- Unit name equals filename, `tyfpcode.<layer>.<thing>`, except the main form, `tyfpcode.mainform`.
- Record fields are bare and public; class fields are `F`-prefixed and private. `{$mode objfpc}{$H+}` is
  on line 3. Interface `uses` stay minimal.
- New windows, dialogs and tool views are designer-authored frames with a real `.lfm`.
- User-visible strings in new code are `resourcestring`, and designer captions live in the `.lfm`; the unit
  name plus identifier is the stable resource ID (spec 32.15). Catalogs are per unit in `languages/`, as
  `<unit>.<locale>.po`. Existing strings move during Stage 5; a unit that has moved joins the list in the
  gate that refuses literals. `--lang=zh_CN` applies a locale; the system locale is not followed yet, because
  a half-translated window is worse than an English one.

## House style

Pascal sources contain no comments: put intent in identifiers, assertion messages and exception strings.
`Ty` infix on product types, `A`-prefixed parameters, unprefixed PascalCase locals, two-space indent, about
80 columns. Tests use real resources, and doubles are hand-written and few; no mocking framework.

PowerShell: `$ErrorActionPreference = 'Stop'` in every entry point, `Join-Path` and `-LiteralPath` always
(paths with spaces are asserted), full cmdlet names, full-word camelCase locals, `Verb-TyFPCodeNoun` for
shared functions, hand-rolled `Assert-Equal`/`Assert-Throws`, never Pester.

Authored text is English, even when the conversation is not.

## Traps

**In the window**

- A green suite is not evidence the product works: drive the real window before accepting anything. It
  has repeatedly found what the suite could not.
- Never free a control, or hide its parent, from inside its own event; the LCL returns into it. Defer to
  the poll tick. `Click` in a test does not run that path.
- A named control with no caption shows its own name.
- `TMainForm.OpenDocument` has a path overload the tests drive and a no-argument overload the button drives.
  Both must reach the `.lpi` branch.
- `TMainForm.Destroy` order matters: stop the timer, save the session before freeing the controller, and
  free the Workspace last. Getting it wrong is an intermittent crash on exit.
- A Build that will be refused still saves the Document first. Pascal analysis needs a Project.

**In the tests**

- `tests/tyfpcode.tests.lpr` impersonates a fake FPC when `TYFPCODE_FAKE_FPC_LOG` is set. `TYFPCODE_FPC`
  and `TYFPCODE_LAZBUILD` are read before `PATH`; suites that use them restore them.
- Protected access through a local descendant (`TTyControlAccess = class(TControl)`) only works in the unit
  that declares it. It looks like duplication and is not.
- Text files are stored with LF, and only byte-pinned fixtures carry CRLF. Code that searches text read from
  disk for `LineEnding` fails without `core.autocrlf=true`: normalise with `AdjustLineBreaks`.
- Runtime checks are on in Debug: deliberate overflow, such as a hash, needs `{$PUSH}{$Q-}{$R-}`.

**In the compiler**

- `lazbuild -B` is not a clean rebuild: the unit output directory is searched, so a stale `.ppu` still links.
  Delete it before concluding a mutation failed to redden.
- A change to an `.lfm` alone does not recompile its unit, so the old form still loads: touch the `.pas`
  before judging an `.lfm` edit.
- A restored file older than its `.ppu` is not recompiled, so undo a mutation with `git checkout`, never
  `Copy-Item`. Commit before mutating, because `git checkout` restores the last commit.
- FPC 3.2.2's linker fails with a bare `Can't open object file` once directory plus unit name pass about
  240 characters. Keep checkouts short.
- `lazbuild` output here is Chinese-locale; FPC's diagnostics are not. Do not parse lazbuild's prose.
- Check a binary with `--version` before judging it.
- FPCUnit's per-suite `Time:` overstates badly; add up the case times, or measure the wall clock, before
  drawing conclusions about what is slow.

**In the shell**

- A native command through `2>&1 |` under `$ErrorActionPreference = 'Stop'` aborts PowerShell 5.1 on the first
  stderr line. Drop to `Continue` around it and capture `$LASTEXITCODE` first.
- Never put `$PSScriptRoot` in a `param()` default. `Set-Content -Encoding utf8` writes a BOM, and no file here
  has one. `.NET` Core-only APIs do not exist on 5.1.
- From Git Bash, count line endings with `tr -cd '\r' | wc -c`; `grep -c $'\r'` matches every line.

## How we work

- Work is planned per stage of the release ladder in the takeover design, one plan and one acceptance
  record each, under `docs/plans` and `docs/acceptance`. Trace every commitment in the design into a task.
- TDD is literal: quote the failing assertion, tell a fixture error from a valid RED, and prove a regression
  test by mutation.
- Durable state goes in `docs/status/current.md`. Record deviations as
  `Ruling: <decision> — <justification> — cost if wrong: <consequence>.`
- The spec changes only by customer decision, recorded in `docs/status/spec-change-requests.md`.
- A milestone lives on a `feature/` branch and merges to `main` with `--no-ff` once its acceptance is signed.
- Commits are single-line Conventional Commits, lowercase imperative, no body. **Zero trailers: never add
  `Co-Authored-By`.** Run `git diff --check` first; each review finding gets its own narrow commit.
