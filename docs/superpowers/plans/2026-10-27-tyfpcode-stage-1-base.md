# TyFPCode Stage 1 — a base worth building on

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Make the inherited tree something a stranger can clone, build, test and read —
without adding a single product feature.

**Architecture:** Ten independent tasks. The first makes the gate trustworthy, because
every later task is judged by it. The rest are structural: the source becomes three
Lazarus packages, the 407-script tool directory becomes one parameterized gate, the 1,234
documents gain an archive and a front door, the two oversized test units are split, and
one tool area proves the designer-authored frame pattern. Nothing here changes what the
product does, with one deliberate exception: Task 3 reconciles a contradiction the
inherited suite already reports as two failures.

**Tech Stack:** Object Pascal (FPC 3.2.2, `{$mode objfpc}{$H+}`), Lazarus 4.8 / `lazbuild`,
FPCUnit, Windows PowerShell 5.1.

**Spec:** `docs/superpowers/specs/2026-10-27-tyfpcode-takeover-restructure-design.md`

## Global Constraints

- Branch: `feature/0.9-takeover-restructure`. Rename it in Task 1; merge to `main` with
  `--no-ff` only after the Stage 1 gate is green.
- Commits are single-line Conventional Commits: lowercase imperative, no scope, no body,
  no trailing period, roughly 40–60 characters. **Zero trailers. Never add `Co-Authored-By`.**
- `git diff --check` before every commit.
- Pascal sources contain **no comments**. Intent lives in identifiers, assertion messages
  and exception strings.
- `{$mode objfpc}{$H+}` on line 3 of every unit; `{$modeswitch advancedrecords}` on line 4
  only where a record has methods.
- Test methods must be `published` — FPCUnit discovers by RTTI.
- Authored text is English only, including in a Chinese conversation.
- Exception and assertion text is contractual; rewording breaks tests that match on it.
- PowerShell: `$ErrorActionPreference = 'Stop'` at the top of every entry point;
  `Join-Path` always; `-LiteralPath` on `Test-Path`/`Get-Content`/`Remove-Item`; full
  cmdlet names, no aliases; full-word camelCase locals; hand-rolled `Assert-Equal` /
  `Assert-Throws` per script, never Pester. No PowerShell 7 dependency — `pwsh` is not
  installed.
- `[System.IO.File]::Move` 3-argument and `ProcessStartInfo.ArgumentList` do not exist on
  .NET Framework 4.8. Use `[System.IO.File]::Replace` with `[NullString]::Value`, and
  `ConvertTo-ProcessArgumentString`.
- Never restore a file with `Copy-Item` (preserves `LastWriteTime`, so a stale `.ppu`
  wins) or with `Set-Content -Encoding utf8` (writes a BOM; no file in this repository
  has one). Use `git checkout --` or the inverse edit.
- `lazbuild -B` is not a clean rebuild: delete the relevant `.ppu` from `build/lib/`
  before concluding a mutation failed to redden (F76).
- Versioning from SCR-9: `Build` advances on every compile; `Patch` advances only when
  product code changed. Stage 1 lands on **one** version line and produces **one**
  acceptance record at its end.
- `tools/build.ps1` burns a Build number on every run. To check only that something still
  compiles, invoke `lazbuild --pcp=build/lazarus-config --bm=Debug <project>` directly.
- CodeTools may be named only under `worker/`. The gate enforces this by grepping `src/`
  and `app/`; it is a licence boundary as well as an architectural one.

## Review Focus

Five failure modes the design implies that no task's main deliverable exercises. Each
line names the task that carries its test.

1. **A clean clone with no network and no local dependency config.** `bootstrap` must
   name what is missing and which file would supply it, not fail inside a `git clone`.
   Test in Task 10.
2. **A repository path containing spaces.** Every new `.lpk`, every new tooling path.
   The existing script suites already fixture a temp root with spaces and a binary named
   `fake lazbuild.exe`; the new ones must too. Test in Task 1 and Task 6.
3. **A machine with `core.autocrlf=false`.** The byte-fidelity fixtures are pinned by
   `.gitattributes`, but the new package files and the archived documents are not; a
   checkout there must still build and the fixtures must still compare equal.
   Test in Task 4.
4. **A worker binary absent at runtime in the shipped product.** Not the test layout —
   a user whose `tyfpcode-langworker.exe` failed to ship. The capability must report its
   own unavailability with a reason; the Workbench must not crash or hang.
   Test in Task 1.
5. **The gate run twice in a row, and run on a tree with stale `build/lib/` output.**
   A second run must reach the same verdict, and a stale `.ppu` must not let a removed
   search path keep linking. Test in Task 6.

---

### Task 1: Stage the worker binaries so a clean checkout reaches green

34 tests drive `TMainForm`, whose `WorkerPath` (`app/ui/tyfpcode.mainform.pas:1166`)
resolves `ExtractFilePath(ParamStr(0)) + 'tyfpcode-langworker.exe'` — inside the test
binary that is `tests/`, and nothing ever puts a worker there. `TAppController` derives
the documentation worker from the same directory
(`tyfpcode.app.controller.pas:2288`), so both binaries are needed. Suites that resolve
`../build/bin/` themselves (`test_designerhost.pas:56`, `test_fpdoc.pas:162`,
`test_apiexplorer.pas:181`, `test_langworker.pas:86`) are already correct and are not
touched.

Fixed in the tooling, not in the product: the shipped layout puts the workers beside
`tyfpcode.exe` and is right as it stands; adding a second candidate directory to product
code would leave a branch that only tests ever take.

**Files:**
- Create: `tools/lib/TyFPCode.Build.ps1`
- Create: `tests/scripts/test-build.ps1`
- Modify: `tools/build.ps1`, `tools/test.ps1`
- Test: `tests/scripts/test-build.ps1`, `tests/core/test_capability.pas`

**Interfaces:**
- Produces: `Copy-TyFPCodeWorkerBinaries -BinDirectory <string> -DestinationDirectory <string>`
  returning the array of file names copied. Throws `"worker binary is missing: <path>"`
  when a required binary is absent. Required set: `tyfpcode-langworker.exe`,
  `tyfpcode-docworker.exe`.

- [ ] **Step 1: Rename the branch**

```bash
git branch -m feature/0.1.5-professional-workspace feature/0.9-takeover-restructure
```

- [ ] **Step 2: Write the failing script test**

In `tests/scripts/test-build.ps1`, with the file's own `Assert-Equal` / `Assert-Throws`
copied from `tests/scripts/test-bootstrap.ps1`, and a temp root whose path contains
spaces:

- `CopiesBothRequiredWorkers` — a bin directory holding both stub `.exe` files; assert
  the returned array has 2 entries and both files exist at the destination.
- `ThrowsNamingTheMissingBinary` — a bin directory holding only the language worker;
  `Assert-Throws -Contains 'worker binary is missing'`.
- `OverwritesAnOlderCopy` — a destination already holding a stale stub; assert the
  destination content equals the source content after the call.

- [ ] **Step 3: Run it to verify it fails**

Run: `powershell.exe -NoProfile -ExecutionPolicy Bypass -File tests\scripts\test-build.ps1`
Expected: FAIL, the term `Copy-TyFPCodeWorkerBinaries` is not recognised.

- [ ] **Step 4: Implement `Copy-TyFPCodeWorkerBinaries` in `tools/lib/TyFPCode.Build.ps1`**

Dot-sourced the way `tools/lib/TyFPCode.Dependencies.ps1` is, inheriting
`$ErrorActionPreference` from its caller.

- [ ] **Step 5: Run it to verify it passes**

Run: `powershell.exe -NoProfile -ExecutionPolicy Bypass -File tests\scripts\test-build.ps1`
Expected: PASS, all three cases.

- [ ] **Step 6: Call it from the build and test entry points**

`tools/build.ps1`: after the last worker compiles and `$buildExitCode -eq 0`, copy into
`tests/`. `tools/test.ps1`: before running the suite, copy into the directory holding
`tests/tyfpcode.tests.exe`, so `test.ps1` alone is sufficient after a build.

- [ ] **Step 7: Pin review-focus item 4 — a worker absent at runtime**

In `tests/core/test_capability.pas`, add `AbsentLanguageWorkerReportsItsOwnReason`:
construct the controller with a worker path that does not exist, drive it to idle, and
assert the language capability reports unavailable with a non-empty reason and that no
exception escapes. Follow the existing fakes in `tests/core/test_controller.pas`.

- [ ] **Step 8: Run the whole suite**

```bash
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools\build.ps1
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools\test.ps1 -SkipBootstrap
```
Expected: 0 errors, and exactly the 2 failures Task 3 owns
(`RealLazBuildOfABrokenProjectNavigatesIntoTheNamedUnit`,
`InvokingProjectOpensThroughTheProjectPathAndDismisses`). Any other failure is a
regression in this task.

- [ ] **Step 9: Commit**

```bash
git add tools/lib/TyFPCode.Build.ps1 tools/build.ps1 tools/test.ps1 tests/scripts/test-build.ps1 tests/core/test_capability.pas
git commit -m "fix: stage the worker binaries beside the test binary"
```

---

### Task 2: File SCR-6 and SCR-7 and apply the spec edits

`CLAUDE.md`: "A spec edit that is not recorded there is not approved." The approving
decision is the customer's approval of the design document on 2026-10-27; cite it.

Only two of the five changes the design first proposed are genuine spec changes — the
other three are already in the spec or belong to the plan layer, and the design's
"Decided here, requiring no spec change" section records why. **Do not file those three
as SCRs**: the SCR file is the record of spec edits, and entries that change nothing
make it useless.

**Files:**
- Modify: `docs/status/spec-change-requests.md`
- Modify: `docs/superpowers/specs/2026-08-21-tyfpcode-product-design.md`, `VERSIONING.md`

- [ ] **Step 1: Add the two entries**

Match the existing format exactly: the status table gains two rows, the "approving
decisions" paragraph gains the 2026-10-27 decision, and each request gives the exact
current text, the proposed replacement, and why. Status starts as **pending**.

- [ ] **Step 2: Apply the edits**

SCR-6 adds the production-change rule to `§36.7` and to `VERSIONING.md`. SCR-7 adds one
sentence to `§33` (developer tooling is cross-platform by the first public release) and
upgrades `§7.3`'s "can be adopted behind the same package-host contract" from a
possibility to a requirement. Do not touch anything else in the spec.

- [ ] **Step 3: Verify**

Run: `grep -c '^## SCR-' docs/status/spec-change-requests.md`
Expected: `7`.
Run: `grep -n 'changes no product code' VERSIONING.md docs/superpowers/specs/2026-08-21-tyfpcode-product-design.md`
Expected: one match in each.

- [ ] **Step 4: Mark both applied, naming this commit, and commit**

```bash
git add docs/status/spec-change-requests.md docs/superpowers/specs/2026-08-21-tyfpcode-product-design.md
git commit -m "docs: apply the takeover spec change requests"
```

---

### Task 3: Reconcile the `.lpi` invariant

`tyfpcode.app.controller.pas:5793` opens the project's main unit as a Document.
`test_controller_build.pas:209` and `test_mainform_commandcenter.pas:364` assert that no
Document opens; `TMainFormStartCenterTests.OpeningAProjectShowsItsMainUnit` asserts that
one does and passes. The design chooses the second; the spec is silent on it, so this is a plan decision, not an SCR. The two tests are not deleted — they are
restated as the positive form of the new invariant, so the behaviour stays pinned.

**Files:**
- Modify: `tests/integration/test_controller_build.pas:209`,
  `tests/integration/test_mainform_commandcenter.pas:364`
- Modify: `tools/smoke-0.9.388.ps1:5745` (manual checklist item 25)
- Test: the two files above

- [ ] **Step 1: Restate the two assertions**

Each becomes: opening the project opens **exactly one** Document, and its path equals the
project's `MainUnitPath`. In `test_controller_build.pas` the assertion is a precondition
of a build case, so it also asserts that the Document is the main unit and not the broken
unit the build later navigates to.

- [ ] **Step 2: Add the negative half, which nothing currently covers**

In `tests/core/test_controller.pas`, add `OpeningAProjectWithNoMainUnitOpensNoDocument`:
a `.lpi` whose declared main unit does not exist on disk opens the Project and leaves
`Documents.Count` at 0. This is the half of the invariant that decision keeps —
`OpenProject` already guards with `FileExists`, and nothing pins it.

- [ ] **Step 3: Run the three suites**

Run: `tests\tyfpcode.tests.exe --suite=TControllerBuildIntegrationTests --format=plain`,
then `--suite=TMainFormCommandCenterTests`, then `--suite=TControllerTests`.
Expected: 0 failures in each.

- [ ] **Step 4: Update manual checklist item 25**

To: `a .lpi opens as a Project and is not itself a Document; its main unit opens as one`.

- [ ] **Step 5: Prove the assertions are live**

Comment out the `LoadDocument(MainPath)` call at `tyfpcode.app.controller.pas:5793`,
delete `build/lib/x86_64-win64/tyfpcode.app.controller.ppu`, rebuild, and confirm the
restated cases go RED. Restore with `git checkout -- src/app/tyfpcode.app.controller.pas`.

- [ ] **Step 6: Run the whole suite and commit**

Expected: 0 errors, 0 failures, and a total of Task 1's count plus the one case Step 2
adds. Record that number — later tasks are judged against it.

```bash
git add tests/ tools/smoke-0.9.388.ps1
git commit -m "test: pin the project-open invariant the design chose"
```

---

### Task 4a: The LCL-free source becomes one Lazarus package

Both project files hand-maintain a twenty-entry `OtherUnitFiles` and a `<Units Count>`
counted by hand. All three packages are **runtime-only**: TyFPCode publishes nothing to
the Lazarus component palette, so a clean clone needs nothing installed into the
contributor's IDE before `build` works.

**Files:**
- Create: `packages/tyfpcode_core.lpk`
- Modify: `app/tyfpcode.lpi`, `tests/tyfpcode.tests.lpi`
- Modify: `tools/bootstrap-dependencies.ps1` (register the package link)
- Test: `tests/scripts/test-bootstrap.ps1`

**Interfaces:**
- `tyfpcode_core` — `src/core` `src/build` `src/lazarus` `src/lang` `src/run` `src/term`
  `src/vcs` `src/create` `src/doc` `src/design` `src/debug` `src/test` `src/diag`
  `src/ext` `src/ops` `src/multiview`. Requires: FCL only.
- `tyfpcode_ui` — `src/ui`. Requires: `tyfpcode_core`, `tycontrols`, `atsynedit_package`, LCL.
- `tyfpcode_app` — `src/app`. Requires: `tyfpcode_core`. **Must not require the LCL** —
  that is what keeps `TAppController` headlessly testable.
- No package name may equal any unit name (a dynamic-package constraint the design
  commits to staying ready for).
- **The workers are not touched.** Each `worker/*.lpi` names at most one narrow `src/`
  directory, and `tyfpcode.langworker.lpi` names only `../src/lang`. Giving a worker
  `tyfpcode_core` would drag 123 units into it and destroy the isolation that keeps
  `TTyAnalysisContext` linkable without `src/core` — the reason it is a plain record in
  its own unit.

**Ruling: Task 4 splits into 4a and 4b — justification: `src/app` and `src/ui` depend on
each other, so they cannot become two packages until that is broken, and breaking it is a
refactor with its own test cycle — cost if wrong: 4a ships a half-packaged tree, which is
still strictly better than the hand-pinned paths it replaces and leaves 4b free to fail
without reverting it.**

`src/app/tyfpcode.app.controller.pas:33` names `tyfpcode.ui.editorview` and
`tyfpcode.ui.outputview`; `src/app/tyfpcode.app.startcenter.pas:11` names
`tyfpcode.ui.startcenterview`. In the other direction six units under `src/ui` name
`tyfpcode.app.*`. What `src/app` actually uses is three **view classes** — `TTyEditorView`,
`TTyOutputView`, `TTyStartCenterView` — three references each, and none of the seam
interfaces. The interfaces themselves (`ITyTextSurface`, `ITyOutputSurface`,
`ITyStartCenterSurface`) are already free of the LCL and of ATSynEdit in their own
signatures; only the concrete adapters and one convenience constructor each are not.
4b moves the seam halves below both layers; 4a does not need it.

- [ ] **Step 1: Write the three `.lpk` files**

Lazarus package XML, `<Type Value="RunTimeOnly"/>`, each listing its directories in
`<CompilerOptions><SearchPaths><OtherUnitFiles>` and its units in `<Files>`.

- [ ] **Step 2: Register them and verify each compiles alone**

```bash
lazbuild --pcp=build/lazarus-config --add-package-link packages/tyfpcode_core.lpk
lazbuild --pcp=build/lazarus-config --add-package-link packages/tyfpcode_app.lpk
lazbuild --pcp=build/lazarus-config --add-package-link packages/tyfpcode_ui.lpk
lazbuild --pcp=build/lazarus-config --bm=Debug packages/tyfpcode_core.lpk
```
Expected: exit 0. Compiling `tyfpcode_app.lpk` must also succeed **without** the LCL in
its requirements; if it does not, a unit under `src/app` has acquired an LCL dependency
and that is the finding, not the package.

- [ ] **Step 3: Switch the consumers**

In `app/tyfpcode.lpi`, `tests/tyfpcode.tests.lpi` and each `worker/*.lpi`, replace the
hand-pinned `OtherUnitFiles` with `<RequiredPackages>` entries. `app/tyfpcode.lpi` keeps
only `ui` and `../build/generated`; `tests/tyfpcode.tests.lpi` keeps only `core`,
`support`, `integration`, `../app/ui`, `../worker`. The application must still **not**
reach `worker/`.

- [ ] **Step 4: Pin review-focus item 3 — a checkout with `core.autocrlf=false`**

In `tests/scripts/test-bootstrap.ps1`, add `RegistersPackageLinksFromAPathWithSpaces`:
a temp repository root containing spaces, with the three `.lpk` copied in, and assert all
three links register. The line-ending half is covered by running the byte-fidelity suites
in Step 5 after a fresh checkout with `core.autocrlf` unset.

- [ ] **Step 5: Full build and suite**

```bash
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools\build.ps1
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools\test.ps1 -SkipBootstrap
```
Expected: exit 0, 0 errors, 0 failures, and the reported count **unchanged from Task 3**
— a package restructure that changes the test count has dropped a suite.

- [ ] **Step 6: Prove the boundary is enforced**

Add `uses Forms;` to a unit in `src/app`, delete that unit's `.ppu` from `build/lib/`, and
confirm `lazbuild packages/tyfpcode_app.lpk` fails. Undo with the inverse edit and
`grep -c 'uses Forms' src/app` returning 0.

- [ ] **Step 7: Commit**

```bash
git add packages/ app/tyfpcode.lpi tests/tyfpcode.tests.lpi worker/ tools/bootstrap-dependencies.ps1 tests/scripts/test-bootstrap.ps1
git commit -m "build: split the source into three runtime packages"
```

---

### Task 5: A Release build mode

`app/tyfpcode.lpi` declares `<BuildModes Count="1">` and sets only `dsDwarf3`. Every
binary ever produced is a debug build.

**Files:**
- Modify: `app/tyfpcode.lpi`, every `worker/*.lpi`, `tools/build.ps1`

- [ ] **Step 1: Add a `Release` mode to the application and every worker**

Optimization level 3, smart linking on, `GenerateDebugInfo` false. Do **not** enable
symbol stripping: under a future dynamic-package host, stripping destroys the package
metadata the design commits to staying ready for.

Release writes to `build/bin/release/` and `build/lib/<target>/release/`, so a Release
build never overwrites the Debug binaries the test staging and the gate's presence checks
expect in `build/bin/`.

**A package cannot vary by build mode.** `$(BuildMode)` resolves inside a `.lpk`, but to
the constant `default`: `--bm` applies to projects, and a package compiles once with its
own options. Package units therefore keep `dsDwarf3`. This costs less than it sounds —
`GenerateDebugInfo False` keeps the linker from emitting any debug info into the Release
executable whatever the `.ppu` carry — but package code is not compiled at `-O3` in
Release. Making that mode-aware is deferred to Stage 4, where shipping is the subject.

> Ruling: Release optimises the application and the workers, not the packages — cost if
> wrong: the shipped binary runs package code unoptimised, which is a performance ceiling
> rather than a defect, and is reopened at Stage 4.

- [ ] **Step 2: Build both modes**

```bash
lazbuild --pcp=build/lazarus-config --bm=Release app/tyfpcode.lpi
```
Expected: exit 0, and `build/bin/tyfpcode.exe` materially smaller than the Debug build.

- [ ] **Step 3: Confirm the Release binary still answers for itself**

Run: `build\bin\tyfpcode.exe --version`
Expected: the current version line, matching `config/version.json`.

- [ ] **Step 4: Commit**

```bash
git add app/tyfpcode.lpi worker/ tools/build.ps1
git commit -m "build: add a release mode to the app and workers"
```

---

### Task 6: One parameterized gate

407 `smoke-*.ps1` of roughly 730 KB each, 19 carrying an accidental UTF-8 BOM, 165 MB in
the working tree and 5.65 MiB packed. The newest, `smoke-0.9.388.ps1`, is the only one
with current content.

**Files:**
- Create: `tools/gate.ps1`, `docs/status/current.md`
- Delete: `tools/smoke-*.ps1` (all 407)
- Modify: `tools/lib/TyFPCode.Build.ps1`
- Test: `tests/scripts/test-gate.ps1`

**Interfaces:**
- `tools/gate.ps1 -Version <string> [-LazBuild <string>] [-Fpc <string>] [-BuildMode <string>] [-SkipBootstrap] [-SkipRelease]`.
  With `-Version` omitted it reads the line from `config/version.json`.
- Produces `Get-TyFPCodeRecordedTestCount -StatusPath <string>` in the build library,
  reading the floor from the single current-status document rather than a per-milestone
  progress file. It returns the **last** `Test count: <n>` line and throws
  `"the status document carries no 'Test count: <n>' line"` when there is none and
  `"the status document is missing"` when the file is absent.

The gate is derived from `smoke-0.9.388.ps1` by six surgical edits, not rewritten: the
inherited script carries thousands of behavioural assertions that are the only record of
what 406 milestones checked, and retyping them would lose that. Only four sites hard-code
the version, and one line carries the 410-entry acceptance list.

- [ ] **Step 1: Derive `tools/gate.ps1` from `smoke-0.9.388.ps1`**

Derive it from the copy **as Task 3 left it**, so the corrected checklist item 25 carries
over. Replace every hard-coded `0.9.388` with the parameter; replace the hard-coded
410-entry acceptance-record list with a check that one acceptance record exists for the
version being gated; point the test floor at `docs/status/current.md`. Keep every
behavioural assertion: the CodeTools boundary grep, the worker-binary presence checks,
the documentation-worker self-test, the `.lpi` round trip, the script suites.

Create `docs/status/current.md` here, carrying at minimum the version line and the
`Test count: <n>` line the gate parses. Task 8 expands it into the full status document;
it must exist before the gate can read it.

Two assertions the inherited gate did not make, both earned during Stage 1:

- **Run all three PowerShell suites** — `test-build`, `test-bootstrap`, `test-version`.
  Task 1 broke `test-version.ps1` and nothing caught it until Task 4a, because those
  suites are wired into nothing.
- **Build Release as well as Debug**, with `lazbuild --bm=Release` directly so no Build
  number is spent, and assert that `build/bin/release/tyfpcode.exe` exists and reports
  the declared version.

- [ ] **Step 2: Write the gate's own test**

`tests/scripts/test-gate.ps1`, temp root with spaces:
- `ReadsTheFloorFromTheStatusDocument` — a fixture status file with `Test count: 7`
  returns 7.
- `RejectsAStatusDocumentWithNoFloor` — `Assert-Throws -Contains 'Test count'`.
- `DefaultsTheVersionToTheDeclaredLine` — a fixture `version.json` of `0.9.388` with no
  `-Version` resolves to `0.9.388`.

- [ ] **Step 3: Run the gate twice in a row — review-focus item 5**

```bash
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools\gate.ps1
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools\gate.ps1 -SkipBootstrap
```
Expected: exit 0 both times, same verdict. Then delete `build/lib/` entirely and run a
third time; expected exit 0, proving the gate does not depend on stale unit output.

- [ ] **Step 4: Delete the historical gates**

```bash
git rm tools/smoke-0.1.4.ps1
git rm $(git ls-files 'tools/smoke-*.ps1')
```
The 19 BOM-carrying files go with them; confirm with
`git ls-files | xargs awk 'FNR==1 && /^\357\273\277/{print FILENAME}'` printing only
`samples/acceptance/bom_crlf.lpr` and `tests/fixtures/lpi/utf8_bom.lpi`, both deliberate.

- [ ] **Step 5: Commit**

```bash
git add tools/gate.ps1 tools/lib/TyFPCode.Build.ps1 tests/scripts/test-gate.ps1
git commit -m "build: replace 407 gate copies with one parameterized gate"
```

---

### Task 7: Split the oversized test units and retire the padding

`tests/integration/test_mainform_toolwindow.pas` is 22,897 lines;
`tests/core/test_termlinks.pas` is 14,677 lines carrying 1,098 cases, most added thirty
at a time by milestones that changed no production code.

**Files:**
- Split: `tests/integration/test_mainform_toolwindow.pas`
- Reduce: `tests/core/test_termlinks.pas`
- Modify: `tests/tyfpcode.tests.lpr`, `tests/tyfpcode.tests.lpi`

- [ ] **Step 1: Split the tool-window suite along its existing seams**

One unit per tool area, each keeping its own `published` methods and registering its own
suite. **Register every new unit in both `tests/tyfpcode.tests.lpr` and
`tests/tyfpcode.tests.lpi`** — a suite registered in neither never links, never runs, and
the suite still reports green.

- [ ] **Step 2: Verify the count is unchanged by the split**

Run: `tests\tyfpcode.tests.exe --all --format=plain`
Expected: the same total as Task 4 left. A lower number means a suite was not registered.

- [ ] **Step 3: Collapse the terminal-link corpus mechanically**

Group the 1,098 cases by the shape they assert, not by name. **Collapse into a table, do
not delete.** 801 of them are named `*StaysVerbatim` and each asserts that one
percent-escape byte value passes through unchanged — which the implementation decides in
a single `else`, because `DecodePercentSequences` decodes a hard-coded list of eleven
escapes and leaves everything else alone. 801 tests for one branch. They fall into
exactly two shapes (406 plain, 395 with a split location), so they become two
table-driven cases carrying every input and expectation. Nothing is lost, and a failure
now names the offending input instead of showing one red method among 1,098.

The remaining 297 named cases are distinct shapes and stay as they are.

**The integration suite is measured, not assumed.** 223 of
`test_mainform_toolwindow.pas`'s 302 methods are named `FileLinkWith*`, which looks like
the same padding. It is not: normalising every literal and number away still leaves **77
distinct bodies** among the 223. They are heavyweight cases that build a real form, a
real terminal provider and a real file each, and collapsing 77 shapes into one loop would
trade a readable file for a flaky one. They are split out, never collapsed.

> Ruling: collapse the unit-level enumeration, split the integration enumeration —
> justification: one is 801 cases over a single branch of a pure function, the other is
> 223 cases over 77 distinct shapes that each drive the LCL and the filesystem — cost if
> wrong: the split file stays large, which is a readability cost and not a correctness
> one.

- [ ] **Step 4: Prove the reduced corpus still detects the defect class**

Force every candidate to `tlkFile` before the scheme checks in
`src/term/tyfpcode.term.links.pas`, delete that unit's `.ppu`, rebuild, confirm
`TTerminalLinkTests` goes RED, then restore with `git checkout --`.

- [ ] **Step 5: Record the new floor and commit**

Update the `Test count:` line in `docs/status/current.md`, created in Task 6, to the
reduced total. This is the one task in Stage 1 that is expected to lower it.

```bash
git add tests/
git commit -m "test: split the tool window suite and collapse link pins"
```

---

### Task 8: Archive the documents and rewrite the front door

1,234 documents, one triple per milestone, for 406 milestones of which a quarter changed
no code. `docs/README.md` still sends a new reader to `status/0.1.4-progress.md`.

**Files:**
- Create: `docs/archive/README.md`
- Modify: `docs/status/current.md` (created in Task 6)
- Move: `docs/acceptance/*`, `docs/status/*-progress.md`, `docs/superpowers/plans/2026-*`
  into `docs/archive/`, except this plan and the two current specs
- Modify: `docs/README.md`

- [ ] **Step 1: Move the per-milestone records with `git mv`**

`git mv` so the history follows. Keep `docs/status/customer-decisions.md`,
`docs/status/spec-change-requests.md`, `docs/tycontrols-requests.md` and
`docs/superpowers/specs/` where they are.

- [ ] **Step 2: Write `docs/archive/README.md`**

Two warnings a stranger must meet before the records: commit citations before the
takeover reference a history this repository does not contain, and
`docs/archive/acceptance/1.0.0.md` is a **retracted** release record whose claim was
withdrawn on customer order.

- [ ] **Step 3: Expand `docs/status/current.md`**

Task 6 created it with the version line and the `Test count: <n>` line the gate parses.
Keep both lines in the exact form the gate reads and add: the Stage the project is in,
the open findings, and the Gate 0 items still open (`G0-E` conjuncts 4 and 5, `G0-G`
sign-off).

- [ ] **Step 4: Rewrite `docs/README.md`**

Orient a stranger: what TyFPCode is, where the design and the current status live, how to
build and test, and where the archive is. It replaces "read the latest progress record".

- [ ] **Step 5: Verify no path went stale**

Run: `grep -rn 'docs/status/0\.\|docs/acceptance/0\.' --include=*.ps1 --include=*.md tools/ docs/README.md CLAUDE.md AGENTS.md`
Expected: no match outside `docs/archive/`.

- [ ] **Step 6: Commit**

```bash
git add docs/
git commit -m "docs: archive the milestone records and rewrite the entry"
```

---

### Task 9: One tool area becomes a designer-authored frame

`app/ui/tyfpcode.mainform.lfm` is 30 lines against 10,763 lines of code-built UI. This
task converts **exactly one** tool area to prove the pattern and establish the
headless-drivability idiom; it is not a rewrite.

**Files:**
- Create: `src/ui/tyfpcode.ui.outlineframe.pas` + `.lfm`
- Create: `tests/integration/test_mainform_support.pas`
- Modify: `app/ui/tyfpcode.mainform.pas`, `tests/support/test_support.pas`, the ten
  `tests/integration/test_mainform_*.pas` suites

**Interfaces:**
- Produces: `TTyOutlineFrame = class(TFrame)` with published `OutlineHeader: TTyPanel`
  and `OutlineMemo: TTyMemo` loaded from a real `.lfm`, owning its `TTyOutlineView`.
- Produces `CountOwnedComponents`, `FindOwnedComponent`, `FindOwnedComponentOfClass` in
  `test_support` (ownership tree) and `LivesInside` in `test_mainform_support`
  (parent chain).

**Not Problems — Outline.** `Problems` has 971 references in `tyfpcode.mainform.pas`:
twenty fields, five combo boxes, a projection and its filters. That is a milestone, not a
pattern. `Outline` has 53 references, three fields, two methods and fourteen lines of
control construction, and is a real daily-use tool area.

**The precondition the design missed.** Every integration suite finds controls with
`FForm.FindComponent` and counts them over `FForm.Components` — both see only what the
form owns **directly** — and asserts containment with `Child.Parent = ToolWindow`, which
sees only the **immediate** parent. A frame owns its own controls and sits between them
and the tool window, so the first conversion breaks 20 count assertions, every lookup of
a moved control, and 6 containment assertions. Convert the helpers **first** and prove
them behaviour-preserving on the still-flat tree before any frame exists; otherwise a
later failure cannot be told apart from a mistake in the frame.

`LivesInside` must not live in `test_support`: it needs `Controls`, and putting the LCL
there drags a widgetset into every headless core suite and breaks the build. The test
layer mirrors `src/core` / `src/ui` for the same reason the product does.

- [ ] **Step 1: Create the frame in the Lazarus designer**

Compose it from TyControls components, with a real `.lfm`. Anything that cannot be placed
or edited at design time is a finding for `docs/tycontrols-requests.md` — file it there
and work around it; do not abandon the designer for that area.

- [ ] **Step 2: Move the Problems assertions to the frame**

The existing cases in `tests/integration/test_mainform_views.pas` keep their names and
their assertions; only the object under test changes. Construct the frame directly, the
way the suites construct `TMainForm` today.

- [ ] **Step 3: Run and confirm the count is unchanged**

Expected: the same total as Task 7 left, 0 failures.

- [ ] **Step 4: File whatever the designer could not do**

Append to `docs/tycontrols-requests.md` in its existing row format, status `requested`.
While there, correct R1 and R2 to `delivered` — `TTyTerminalView`, `TTyToolWindowBar`
and `TTyToolWindowManager` exist in TyControls and `src/ui` uses them.

- [ ] **Step 5: Commit**

```bash
git add app/ui/ tests/integration/test_mainform_views.pas docs/tycontrols-requests.md
git commit -m "refactor: author the problems area as a designer frame"
```

---

### Task 10: Reproducibility and the TyControls loop

`config/dependencies.local.json` and `.state/build-counter.json` were absent on arrival.
TyControls is deliberately **not** pinned to a frozen revision: TyFPCode builds against
TyControls `main`, because the IDE will need TyControls changes and TyFPCode exercising
`main` is a better stability signal than TyControls' own suite.

**Files:**
- Modify: `tools/lib/TyFPCode.Dependencies.ps1`, `tools/bootstrap-dependencies.ps1`
- Modify: `config/dependencies.local.json.example`
- Test: `tests/scripts/test-bootstrap.ps1`

**Interfaces:**
- `Resolve-TyFPCodeDependency` gains `-AllowRevisionMismatch [switch]`. With it, a
  mismatch between an override checkout and the lock emits a warning naming both
  revisions and resolves anyway; without it, the existing
  `"revision mismatch"` throw is unchanged — that exact text is asserted by the script
  suite and must not be reworded.
- `tools/bootstrap-dependencies.ps1` gains `-Dev [switch]`, which passes it through.

- [ ] **Step 1: Write the failing cases**

In `tests/scripts/test-bootstrap.ps1`:
- `DevModeResolvesDespiteARevisionMismatch` — an override checkout at a different
  revision resolves when `-AllowRevisionMismatch` is passed.
- `DevModeStillNamesBothRevisions` — the emitted warning contains both the expected and
  the actual revision.
- `WithoutDevModeTheMismatchStillThrows` — `Assert-Throws -Contains 'revision mismatch'`.
- `ReportsWhatACleanCloneIsMissing` (review-focus item 1) — no `.deps`, no local config,
  cloning disabled; `Assert-Throws` whose message names both the dependency and
  `config/dependencies.local.json` as the file that would supply it.

- [ ] **Step 2: Run to verify they fail, implement, run to verify they pass**

Run: `powershell.exe -NoProfile -ExecutionPolicy Bypass -File tests\scripts\test-bootstrap.ps1`

- [ ] **Step 3: Document the two modes**

In `config/dependencies.local.json.example` and in the `docs/README.md` build section:
developer mode points `tycontrols` at the live checkout and warns on mismatch; a clean
clone resolves from `config/dependencies.lock.json`, which records the newest revision
the gate has passed against, and advancing that pin is routine work.

- [ ] **Step 4: Advance the TyControls pin to a gate-verified revision**

Build and gate against the current `D:\Projects\ty-controls` `main`; if green, update
`config/dependencies.lock.json` to that revision. If it is not green, leave the pin where
it is and record the failure in `docs/status/current.md` — that is the signal this
arrangement exists to produce.

- [ ] **Step 5: Commit**

```bash
git add tools/ config/ tests/scripts/test-bootstrap.ps1 docs/README.md
git commit -m "build: support a developer mode against tycontrols main"
```

---

## Stage exit

- [ ] **Run the gate from a clean state**

```bash
git clean -xdf -e .deps -e config/dependencies.local.json
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools\gate.ps1
```
Expected: exit 0. This is the claim Stage 1 exists to make — a checkout with no build
output reaches green with one command.

- [ ] **Write `docs/acceptance/stage-1.md`**

One acceptance record for the whole stage, not one per task: what was observed, on which
artifact, with the commands and their output.

- [ ] **Merge to `main`**

```bash
git checkout main
git merge --no-ff feature/0.9-takeover-restructure
```
