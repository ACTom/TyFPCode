# TyFPCode — where the work stands

This is the one document that says what is true right now. Everything under
`docs/archive/` is history.

Version line: `0.9.388`
Test count: 3113

The gate parses the `Test count:` line above and refuses to pass if the suite reports
fewer. Keep it current as tasks add or remove suites — it is a floor, not a note.

## Stage

The project is in **Stage 1 — a base worth building on**, of the release ladder in
[`2026-10-27-tyfpcode-takeover-restructure-design.md`](../superpowers/specs/2026-10-27-tyfpcode-takeover-restructure-design.md).
Its plan is
[`2026-10-27-tyfpcode-stage-1-base.md`](../superpowers/plans/2026-10-27-tyfpcode-stage-1-base.md).

Stage 1 adds no product features. It ends when a stranger can clone, build, test and
read the repository, and the suite is green for a reason rather than by accident.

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
| F105 | `src/app` and `src/ui` depended on each other, so no package boundary could separate them. The cause was three seam interfaces sharing a unit with their LCL implementations. **Fixed** by moving the interfaces and view classes into `src/core`. | Task 4b |
| F106 | A Lazarus package cannot vary by build mode: `$(BuildMode)` resolves inside a `.lpk`, but to the constant `default`. Package units are therefore compiled once, with `dsDwarf3`. The Release executable still carries no debug info, but package code is not optimised. **Deferred to Stage 4.** | Task 5 |
| F107 | Moving `tyfpcode.core.version` into `tyfpcode_core` broke version stamping: `lazbuild` does not rebuild a package because an include file it consumes changed, so the application relinked and still reported the previous build's version, git revision and dependency fingerprint. Silent — the binary looked fine. Caught by the gate's own stamp assertion on its first run. **Fixed** by `Clear-TyFPCodeVersionUnitCache`, which removes both the compiled unit and `tyfpcode_core.compiled`; removing only the unit makes `lazbuild` skip the package and the unit then cannot be found at all. Called from `tools/build.ps1` immediately after the version is allocated. | Task 6 |
| F108 | A large share of the gate's assertions read a **named source file** and match a **token** in it, so any move of a declaration breaks the gate for reasons unrelated to behaviour. Task 4b's seam move broke two. The padding mirrored itself: **776 of the gate's assertions existed only to name one padded test method each** (`the <x> case never ran: <MethodName>`), matched against the **runner's output**, so collapsing 801 methods broke 776 assertions at once. They were replaced by two assertions that the collapsed cases ran plus a row-count floor on the tables, because the named cases genuinely no longer exist as separate tests. The coupling is still structural for the rest: every later refactor pays this tax, and an assertion repointed rather than rethought is evidence that a token survived, not that behaviour did. **Open**, recorded rather than fixed. | Tasks 6, 7 |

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

## F111 — a fresh checkout must prime the unit cache

Linking a first build in a pristine clone failed with fifty
`Undefined symbol: DEBUGSTART_$DYNQUEUE`-shaped errors. The project asks for
`DebugInfoType dsDwarf3`; the Lazarus installation's own units were built without those
debug sections, and `lazbuild` reuses them rather than rebuilding, so the linker cannot
resolve what the dwarf3 sections reference.

Two parts, both fixed:

- The three `.lpk` carried `dsDwarf3`, copied from the project files they replaced. A
  package's setting reaches the packages it **requires**, so `tyfpcode_core` imposed it
  on `LazUtils`. Removed: a package states what it needs to compile, and the application
  and test projects state the debug format of the binary they produce.
- That left the same failure against the LCL, which the application requires directly.
  `tools/build.ps1` now detects an absent `build/lib` and runs one `lazbuild -B` of the
  application before the normal sequence, so every required package is rebuilt once with
  the settings actually asked for. Subsequent builds are incremental.

**Neither half can appear in a checkout that has already built.** Both appeared on the
first build in a pristine clone, which is why the stage exit clones rather than cleaning
in place — cleaning does not touch the units inside the Lazarus installation. The two
earlier `DEBUGSTART_$...` failures in this checkout, dismissed at the time as transient
because a retry succeeded, were this defect leaking.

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
