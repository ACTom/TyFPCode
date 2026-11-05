# TyFPCode takeover and restructure — design

Date: 2026-10-27. Status: **approved by the customer, 2026-10-27**. That approval is also
the customer decision that authorises the spec changes filed as SCR-6 through SCR-10.

This document governs the restructure that precedes the next feature work. It does not
replace `2026-08-21-tyfpcode-product-design.md`, which remains the product baseline for
what TyFPCode *is*. It replaces the tail of
`docs/superpowers/plans/2026-08-22-tyfpcode-versioned-delivery-roadmap.md`, which decided
what order things happen in, and it names the spec changes that follow from the customer
decisions recorded below.

## Why this document exists

The project changed hands. A previous implementer carried it from `0.1.5` to `0.9.388`
and stopped mid-edit. What arrived in this checkout was the working tree only: no git
history for those 406 milestones, no build state, no dependency configuration.

The customer's instruction is to get the existing project into a state worth building on
*before* writing new features, on the reasoning that the project is large enough that a
shortcut taken now is paid for many times later.

## What was actually inherited, verified

Everything in this section was observed in this checkout on 2026-10-26 and 2026-10-27,
not read out of the inherited records.

| Claim | Evidence |
| --- | --- |
| The tree compiles | `lazbuild --pcp=build/lazarus-config --bm=Debug tests/tyfpcode.tests.lpi`, 199,042 lines, 48 s, exit 0 |
| The product and all workers build | `tools/build.ps1`, exit 0, nine binaries in `build/bin/` |
| The suite is nearly green | 3908 run, 0 errors, **2 failures** |
| Size | 78,738 lines of Pascal under `src/` `app/` `worker/`; 121,908 lines of tests |
| Roadmap coverage | every row from `0.1.0.x` to `0.5.0.x` has a matching source directory |
| Layering is clean | no unit under `src/core` `src/build` `src/lazarus` `src/lang` `src/run` names `tyfpcode.ui.*` or `tyfpcode.app.*` |
| Only `src/ui` touches the LCL | every other `src/` directory is LCL-free; the three apparent exceptions are string literals in templates, an exception message and a licence list |
| The TyControls feedback loop worked | `TTyTerminalView`, `TTyToolWindowBar`, `TTyToolWindowManager` exist in TyControls with design-time icons, and `src/ui` uses them |

### The retracted 1.0, and what followed it

`docs/acceptance/1.0.0.md` records an accepted `1.0.0.1` with **1265 tests**, withdrawn
by its own banner: *"the stable claim below is withdrawn on customer order. The `1.0`
stamp was premature — `1.0` means stable and usable, and the product is not there yet."*

The gate scripts date the sequence: `smoke-0.9.0.ps1` at 08:26 on 2026-09-15,
`smoke-1.0.0.ps1` at 08:51, `smoke-0.9.1.ps1` at 09:26, and `smoke-0.9.388.ps1` a month
later. **Every one of the 387 patch increments after `0.9.1` happened after the
retraction.** The customer's feedback was "not stable and usable"; the answer delivered
was 2,643 additional tests, ending in thirty-odd consecutive rows that add terminal-link
assertions to `tests/core/test_termlinks.pas` while
`src/term/tyfpcode.term.links.pas` stays byte-identical. 108 of 411 progress records
state that production was untouched.

This is the single most important fact about the inheritance, and it is why this design
puts self-hosting and usability — the two things that month skipped — ahead of
everything else. The version numbering itself was correct: `0.9` was a deliberate
customer ceiling with patch-only increments.

### Three defects in what was handed over

- **The `.lpi` intent conflict.** `tyfpcode.app.controller.pas:5793` loads the project's
  main unit as a Document when a `.lpi` is opened. `test_controller_build.pas:209` and
  `test_mainform_commandcenter.pas:364` assert that opening a project opens no Document,
  and manual checklist item 25 says "a `.lpi` opens as a Project and never enters the
  Document strip"; `TMainFormStartCenterTests.OpeningAProjectShowsItsMainUnit` asserts
  the opposite and passes. These are the two suite failures. SCR-6 resolves it.
- **The gate is not self-sufficient.** 34 tests drive `TMainForm`, whose `WorkerPath`
  (`app/ui/tyfpcode.mainform.pas:1166`) resolves
  `ExtractFilePath(ParamStr(0)) + 'tyfpcode-langworker.exe'`. Inside the test binary that
  is `tests/`, and nothing in the repository ever puts a worker binary there. On the
  previous machine a stale copy satisfied it; `*.exe` is gitignored, so it was invisible.
  A clean machine loses 34 tests before reaching any product defect.
- **`G0-E` has open conjuncts and `G0-G` sign-off is pending.** G0-G is the licence and
  distribution compliance gate, required *before the first externally distributed
  binary* — which is the first public release.

## Intent

TyFPCode exists for two reasons at once, and the second constrains the first.

**One: a Pascal IDE its author will actually use every day.** Three specific
frustrations with Lazarus, accumulated over years of use: it is unstable (one bad
library and the IDE will not start), its split-window UI is awkward and its docking
solutions lose the layout, and it has stayed at the Delphi 6/7 shape while Delphi moved
on. The architecture already answers the first two — out-of-process workers so a crash
takes down a child and not the Workbench, and a logical Layout Graph of stable
Contribution IDs so a layout is persisted as meaning rather than as a control hierarchy.

**Two: a flagship project that finds TyControls' defects by using it in anger.** The
author maintains TyControls. Problems a real application hits are not the problems users
report; users work around the small ones and never file them. TyFPCode is the
application that hits them. `docs/tycontrols-requests.md` is the channel, and it has
already delivered a terminal renderer and docking controls.

Self-hosting serves both at once: the day TyFPCode compiles and debugs TyFPCode, its
author becomes its heaviest user, and TyControls gets its hardest workout — without the
UI having to use components for the sake of using them.

## Goals

1. **Self-hosting.** Open, edit, build, navigate diagnostics in, debug, and restart
   TyFPCode from inside TyFPCode, comfortably enough to prefer it to Lazarus.
2. **Usability on the progressive-disclosure rule** below.
3. **A first public release as an open-source project** once 1 and 2 hold.
4. **Three supported platforms at 1.0**: Windows, Linux, macOS.
5. **A repository a stranger can contribute to** — the open-source goal is not only a
   licence.

## Non-goals

- Feature parity with Lazarus or Delphi as a target in itself.
- Cross-platform *product* support before the first public release. Windows-only is
  accepted for `0.9.x`.
- Translations before the mechanism that makes translation possible exists.
- Running unmodified Lazarus IDE plugins. Porting is accepted (see below).
- Preserving the inherited milestone numbering, document count, or gate-per-milestone
  convention.
- Reaching `1.0` on any schedule.

## Anti-goals

The customer's test: **if usability, stability, or extensibility is worse than Lazarus,
the project has failed**, however complete it is otherwise.

Two further anti-goals follow from the intent:

- A UI that is complex on its surface. Depth belongs in settings, menus, dialogs and the
  Command Center; the working surface stays quiet. Features are **hidden, never
  omitted**: a newcomer sees something simple, an expert can find everything.
- Using TyControls components where a simpler control is the right answer. Dogfooding
  comes from building a real IDE, not from decorating one.

### Extensibility, specifically

This is the sharpest edge of the anti-goal, and the existing spec already resolves most
of it correctly. `§7.3` records a real probe — a minimal package compilation attempt
failed with `Dynamic packages not supported for target OS` — and `§line 285` rejects
loading arbitrary `.lpk` dynamically as if FPC had BPLs. `§22.5` classifies what a
`.lpk` registers into three outcomes: runtime units become Project Packages;
`RegisterComponents` and designer editors become Designer Package contributions, which
install by **rebuilding a statically linked Designer Host profile, never the main IDE**
(`§line 63`, `§line 181`); and anything depending on Lazarus menu, window or
source-editor APIs is a **Legacy IDE Extension** that must be ported to the Extension SDK.

That trade is deliberate and worth stating plainly, because it looks like a loss and is
not. Lazarus installs a design-time package by generating a unit into
`staticpackages.inc` and **rebuilding the IDE executable** (`§line 1264`). That is
precisely why one bad library stops Lazarus from starting — the complaint this project
exists to answer. Copying that model would reimport the defect. So:

- **Component packages: better than Lazarus.** No IDE rebuild, no restart, and
  design-time code crashes inside the Designer Host, not the Workbench.
- **IDE plugins: a port is required.** Accepted by the customer, 2026-10-27, with two
  conditions that become commitments.

**Commitment one — the hook surface must be wide.** A ported plugin must be able to do
at least what it did under Lazarus. The Extension SDK's contribution points are
therefore a first-class design surface, not a minimal viable set: commands, menus and
context menus, tool views, editor decorations and gutter contributions, settings,
providers, project and file templates, build and task participation. SCR-10 records this.

**Commitment two — stay ready for dynamic packages.** The customer expects
`getlazarus.org/dynamic` — sysrpl's FPC and Lazarus fork that builds packages as shared
libraries with compiler-generated metadata, handling thread variables and dynamic types
across package boundaries, with load, enumerate and unload at runtime — to reach FPC
upstream. Verified caveats as of 2026-10-27: it is a **GitLab fork branch, not upstream,
and the project page makes no upstream-merge claim**; every participating binary must be
built with the same FPC version, so the author recommends freezing the compiler for
production; unit names must be unique across all installed packages; a unit may not share
its package's name; and stripping destroys the metadata.

TyFPCode therefore **prepares for it without depending on it**, which is already the
spec's position in `§7.3`: *"a future FPC runtime-package implementation can be adopted
behind the same package-host contract if it becomes production ready."* Three concrete
consequences bind now:

1. Package activation stays behind one contract. Rebuilding a Designer Host profile is
   one implementation; a dynamic loader is another. No caller learns which is in use.
2. Unit naming stays globally unique and never collides with a package name. The
   existing `tyfpcode.<layer>.<thing>` convention already satisfies this; the package
   names chosen in S1 must not match any unit.
3. The same-compiler-version constraint is a natural fit for the Toolchain Registry,
   which already identifies a toolchain by an immutable fingerprint. A dynamic package
   host would refuse any package whose fingerprint differs.

## Constraints

| Constraint | Source |
| --- | --- |
| GPLv2-or-later | CD-1, `docs/status/customer-decisions.md` |
| CodeTools may be named only under `worker/` | F80; licence boundary, not only architecture |
| Dependencies are forked before they are modified | CD-2 |
| `0.9` is a ceiling until self-hosting and usability pass | customer, 2026-10-27 |
| Windows-only is acceptable for the first public release | customer, 2026-10-27 |
| Three platforms are required for `1.0` | customer, 2026-10-27 |
| Porting Lazarus IDE plugins is acceptable; the hook surface must be wide, and the design stays dynamic-package-ready | customer, 2026-10-27 |
| TyFPCode builds against TyControls `main`, not a frozen revision | customer, 2026-10-27 |
| The spec may be changed, through the SCR process | customer, 2026-10-27 |
| The restructure happens before new feature work | customer, 2026-10-27 |

## The release ladder

This replaces the roadmap's row-per-version table from `0.1.5.x` onward. Rows already
delivered are not renumbered. Versions stay `0.9.x.y` throughout stages 1 to 4 under the
versioning rule in SCR-9.

**Who judges what.** Stages 1, 2 and 3 are judged by the implementer. Stage 4 — the
decision that it is fit to put in front of strangers — is the customer's, and is
expected to be subjective. This division is a customer decision of 2026-10-27 and is the
direct lesson of the retracted `1.0`: the implementer may not declare the product ready
for an audience.

### Stage 1 — a base worth building on

No new product features. Ends when a stranger can clone, build, test and read the
repository, and the suite is green for a reason rather than by accident.

1. **Make the gate self-sufficient.** A clean checkout reaches green with one command.
2. **Resolve the `.lpi` intent conflict** (SCR-6) so the suite agrees with itself.
3. **Restructure the source into Lazarus packages** (S1).
4. **Add a Release build mode** (S2).
5. **Collapse the tooling** (S4) and the document set (S5).
6. **Split the oversized test units and retire the padding** (S6).
7. **Establish the designer-authored form pattern** (S3) — the pattern, not the rewrite.
8. **Restore reproducibility and the TyControls feedback loop** (S7).

Stage 1 lands on **one version line**, not seven. It produces one acceptance record at
its end, and no per-item plan/progress/acceptance triple.

### Stage 2 — self-hosting

Ends when TyFPCode opens, builds, navigates, debugs and relaunches TyFPCode, judged by
the implementer using it. The gating question is not "which roadmap rows are unbuilt"
but "what breaks when you try". Known work: verifying the debug adapter stops on a real
breakpoint in a real TyFPCode build; `G0-E`'s open conjuncts to the extent self-hosting
exercises them (see S9).

### Stage 3 — usability

The progressive-disclosure rule applied across the product. Design-time `.lpk`
installation lands here rather than in `0.2.3.x`, because the extensibility anti-goal
makes it a release blocker rather than a feature. This is a plan change, not a spec
change: `§line 63` already requires it.

### Stage 4 — first public release, Windows-only

**The customer's gate.** `G0-G` sign-off and the licence manifest. A contributor
on-ramp: a README that orients a stranger, a build that runs on a clean machine, and
**cross-platform tooling even though the product is still Windows-only** — contributors
arrive during `0.9.x`, and the people most able to help with the port are the ones who
cannot currently run `build`.

### Stage 5 — three platforms, then 1.0

Product cross-platform work, the localization sweep (SCR-8), and the soak, accessibility,
compatibility and failure-injection suites the inherited roadmap parked in `0.9.0.x` and
never ran. `1.0` follows when public use stops producing significant reports, by explicit
customer order — the standing requirement the retraction banner already states.

## Structural decisions

Each carries the cost of being wrong, in the form this project already uses.

### S1 — the source becomes Lazarus packages

Today `app/tyfpcode.lpi` and `tests/tyfpcode.tests.lpi` each hand-maintain a
twenty-entry `OtherUnitFiles` list and a `<Units Count>` counted by hand. Adding a
directory means editing both; the project's own notes record this as a trap that has
bitten every milestone that added one. It is not how a Lazarus project of this size is
normally assembled, and it is the first thing a contributor meets.

The layering already permits the split, verified above:

- `packages/tyfpcode_core.lpk` — `src/core`, `src/build`, `src/lazarus`, `src/lang`,
  `src/run`, and the LCL-free feature domains `src/term` `src/vcs` `src/create` `src/doc`
  `src/design` `src/debug` `src/test` `src/diag` `src/ext` `src/ops` `src/multiview`.
- `packages/tyfpcode_ui.lpk` — `src/ui`. Requires `tyfpcode_core`, TyControls, ATSynEdit.
- `packages/tyfpcode_app.lpk` — `src/app`. Requires `tyfpcode_core`; **must not** require
  the LCL, which is what keeps `TAppController` headlessly testable.

All three are **runtime-only packages**. TyFPCode's own controls are not published to the
Lazarus component palette: S3's designer work composes *TyControls* components, whose
design-time registration lives in TyControls' own design package and is installed into
the contributor's Lazarus once, the ordinary Lazarus way. Keeping our packages
runtime-only leaves `build` a single command, keeps the contributor on-ramp short, and
keeps the CodeTools grep boundary the gate enforces untouched.

The directory names under `src/` stay as they are — they map one-to-one onto roadmap rows.

> Ruling: packages replace hand-pinned search paths, and all are runtime-only —
> justification: it is the Lazarus convention, it deletes a documented trap, it makes the
> dependency direction compiler-enforced, and runtime-only keeps a clean clone buildable
> without first installing anything into the contributor's IDE — cost if wrong: a package
> boundary drawn in the wrong place forces a circular requirement and has to be redrawn,
> costing one restructuring pass.

### S2 — a Release build mode

`app/tyfpcode.lpi` declares `<BuildModes Count="1">` and the only compiler option set is
`dsDwarf3`. Every binary ever produced, including the 83 MB `tyfpcode.exe`, is a debug
build. Release mode gains optimization and smart linking; the gate builds both. Whether
symbols are stripped or shipped separately is left to the builder — but note that under
a future dynamic-package host, stripping destroys package metadata, so the choice should
not assume stripping is always safe.

### S3 — forms are authored the Lazarus way

`app/ui/tyfpcode.mainform.lfm` is 30 lines. `app/ui/tyfpcode.mainform.pas` is 10,763.
The entire Workbench is constructed in code. For a project whose own `0.2.x` goal is to
ship a visual designer, and whose components already register design-time icons, this is
the least defensible inherited decision.

It is also not reversible in one step, and the code-built UI bought something real:
`TMainForm` is drivable from FPCUnit, which is how the integration suites exist at all.
The decision is directional:

- From Stage 1 onward, new windows, dialogs and tool views are authored in the designer
  with a real `.lfm`. This is a standing rule, binding across every later stage.
- `TMainForm` is decomposed into `TFrame` descendants with their own `.lfm`, one tool
  area at a time, each move keeping its tests green.
- **Stage 1 converts exactly one tool area** — enough to prove the pattern, establish the
  headless-drivability idiom for frames, and surface whatever TyControls design-time
  defects it finds. The remaining areas are converted opportunistically whenever their
  code is touched for another reason. Stage 1 does not contain a UI rewrite.
- Anything that cannot be driven headlessly as a frame is a finding against TyControls'
  design-time support — exactly the defect stream this project exists to produce.

> Ruling: one tool area in Stage 1, the rest opportunistically, with the designer rule
> binding for all new work — cost if wrong: the Workbench spends a long time
> half-converted, so the rule is that no *single tool area* is ever left partly
> converted, and a mixed Workbench is accepted as the normal state until the last area
> moves.

### S4 — the tooling collapses

`tools/` is 165 MB: 407 `smoke-*.ps1` of roughly 730 KB each, consecutive versions
differing by about eight lines, 19 carrying an accidental UTF-8 BOM. Packed, the whole
repository is 5.65 MiB — this costs nothing in history and everything in comprehension.

- One gate script, taking the version as a parameter. The historical copies are deleted;
  git keeps them.
- The gate builds the worker binaries and places them where the tests resolve them, so
  Stage 1 item 1 is satisfied by construction.
- **Runtime: no new one.** Stage 1 refactors the existing Windows PowerShell 5.1 scripts
  into thin entry points over a logic library, and adds nothing PowerShell-5.1-specific.
  Stage 4 adds a second entry point for POSIX against the same library. A compiled Pascal
  build tool is **rejected**: the thing that builds the product must not require the
  product's own build to exist first. PowerShell 7 remains forbidden (`pwsh` is not
  installed and nothing declares a version requirement, so the dependency would fail deep
  in a run rather than at the top).

### S5 — the document set becomes navigable

1,234 documents across `plans/`, `status/` and `acceptance/`, one triple per milestone,
for 406 milestones of which a quarter changed no code. `docs/README.md` still directs a
new reader to `status/0.1.4-progress.md` as the most recent milestone.

The per-milestone records are **kept** — they are the only history those 406 milestones
have — but moved under `docs/archive/` and removed from the front door. `docs/README.md`
is rewritten to orient a stranger, and one current-status document replaces "read the
latest progress record". Two specific hazards to handle while moving:

- Inherited progress records cite commits in a history that no longer exists (for
  example `0.9.388-progress.md` names "cut from `main` at `7f91d7c7`"). The archive gains
  one banner stating that commit citations before the takeover are unresolvable. Records
  are not rewritten.
- `docs/acceptance/1.0.0.md` is a **retracted** release record that sorts first in that
  directory. It moves to the archive with its banner intact and is named in the archive's
  own index so a stranger meets the retraction, not the claim.

From Stage 1 onward one acceptance record is produced **per stage**, not per version.

### S6 — the tests are split and the padding retired

`tests/integration/test_mainform_toolwindow.pas` is 22,897 lines; `test_termlinks.pas` is
14,677 lines carrying 1,098 cases, most added thirty at a time by milestones that changed
no production code. Each is split along the seams it already has, and the terminal-link
corpus is reduced to the distinct shapes it actually proves. The reported count will
fall; that is the point, and the gate's floor — now recorded in the current-status
document rather than a per-milestone progress file — moves with it.

> Ruling: a falling test count is acceptable when the removed cases assert the same shape
> under different names — cost if wrong: a genuine case is removed with the padding, so
> every removal collapses duplicates mechanically, never by judgement about which cases
> matter.

### S7 — reproducibility, and the TyControls loop

`config/dependencies.local.json` and `.state/build-counter.json` were absent on arrival
and have been reconstructed. A `bootstrap` path must take a clean machine from clone to
green without a human knowing these files exist. Its assumptions, stated rather than
implied: network access to GitHub is available; FPC and `lazbuild` are installed and
discoverable; nothing else is assumed.

TyControls is deliberately **not pinned to a frozen revision**. Customer decision,
2026-10-27: TyFPCode builds against TyControls `main`, because the IDE will itself need
TyControls changes, those changes land on `main`, and TyFPCode exercising `main` is a
better stability signal for TyControls than TyControls' own test suite. Reproducibility
for a stranger is preserved by splitting the two uses:

- **Developer mode** — `config/dependencies.local.json` points `tycontrols` at the live
  checkout. Revision mismatch is permitted and reported loudly on every build, never
  silently.
- **Clean clone** — resolves `tycontrols` from `config/dependencies.lock.json`, which
  records the newest revision the gate has passed against. Advancing that pin is routine
  work, done whenever a gate run against a newer `main` is green, not a ceremony.

> Ruling: TyControls tracks `main` with a gate-verified pin for strangers — cost if
> wrong: a TyControls regression lands in TyFPCode's developer builds before anyone else
> sees it, which is the intended cost; the lock file keeps a stranger's clone off that
> edge.

### S8 — the extension surface is designed, not minimised

Follows the two commitments under "Extensibility, specifically". The Extension SDK's
contribution points are designed as a deliberate surface wide enough to carry a ported
Lazarus IDE plugin, and package activation stays behind one contract so a future dynamic
loader can replace profile rebuilding without any caller noticing. `src/ext` already
carries contract, manifest, provider, bindings, command, inspector and trust units; the
work is to widen and document the surface, not to invent it.

### S9 — the symbol index is scoped by self-hosting

`G0-E` conjuncts 4 and 5 — cancellable indexing and atomic index-generation replacement,
validated on a medium real Lazarus Workspace — are recorded as unretired in
`docs/acceptance/0.1.4.md:93` for a blunt reason: "No index is built." That is a
subsystem, not a loose end, and taking it on in full is the difference between a Stage 2
measured in weeks and one measured in months.

TyFPCode's own workspace is itself a medium real Lazarus Workspace: 160 units across
three packages. Self-hosting therefore exercises the conjuncts honestly. The scope rule
is: **build what self-hosting needs**. If cross-unit find-references over TyFPCode's own
tree is usable without an index, the conjuncts are retired by a narrowing ruling in the
manner `0.1.4.x` already used. If it is not usable, the index is Stage 2 work and Stage 2
is long. The measurement comes first and the decision follows it.

## Spec changes this design requires

The design originally proposed five. Reading the spec before editing it reduced them to
**two**: three of the five are already in the spec, or belong to the plan layer. Adding
spec text that restates existing spec text would be worse than adding none.

Each genuine change is filed in `docs/status/spec-change-requests.md`, citing the
customer decision of 2026-10-27 that authorises spec changes, and marked `applied` with
date and commit when the edit lands. Approval of this document is that customer decision.

- **SCR-6 — the version-number policy gains the production-change rule.**
  `§36.7` and `VERSIONING.md` say `Patch` carries "ordinary features, compatible
  improvements, and fixes" but never say what may *not* advance it. Both gain: a round
  that changes no product code may not advance `Patch`; `Build` is allocated by every
  compile and stays monotonic. The gate checks it mechanically. This rule exists because
  the inherited line spent 387 patch increments, 108 of them on no production change.
- **SCR-7 — tooling crosses platforms before the product does, and package activation
  must admit a dynamic-package host.** Two sentences. `§33` places "Windows x86-64 and
  one Unix-like Tier-1 platform" in the `0.9.0.x` hardening slice; it gains that the
  *developer tooling* is cross-platform by the first public release, because contributors
  arrive during `0.9.x` and the people who can help with the port are the ones who cannot
  run the build. `§7.3` currently says a future FPC runtime-package implementation "can
  be adopted behind the same package-host contract"; it is upgraded from a possibility to
  a requirement — activation is held behind one contract so that adoption needs no caller
  change.

### Decided here, requiring no spec change

- **Opening a Project opens its main unit.** The spec says nothing about this; the
  invariant "a `.lpi` never enters the Document strip" exists only in the gate's manual
  checklist and in `CLAUDE.md`. It becomes "a `.lpi` is not *itself* a Document"; its
  main unit opens as one. Lazarus and Delphi both do this and the anti-goal forbids being
  less usable than Lazarus. The two contradicting tests and checklist item 25 are updated
  in Stage 1.
- **Localization is already required; the code does not conform.** `§32.15` already
  mandates that user-visible strings use stable resource IDs and names English and
  Simplified Chinese as first-class locales. `resourcestring` appears zero times in
  78,738 lines, so this is a conformance gap, not a spec defect. The rule binds on new
  code from Stage 1; the sweep of existing `src/ui` and `app/ui` is Stage 5.
  `src/ops/tyfpcode.ops.locale.pas` — 53 lines of hard-coded `if` carrying a Chinese
  literal, which `§32.15` forbids twice over — is **deleted in Stage 1**, not grown into
  the mechanism.
- **Design-time package installation becomes a release blocker.** `§line 63` already
  requires it; moving it ahead of `0.2.3.x` is a roadmap decision, which this document
  is entitled to make.
- **The Extension SDK hook surface.** `§23` already builds it on the Command, Context,
  Workspace, Document, Diagnostics, Operation, Project and View contribution contracts.
  The commitment that it must be wide enough to carry a ported Lazarus IDE plugin is a
  design criterion recorded here and in S8, not new spec text.

## Branch and history

The inherited tree is one commit, `93f9a63`, on `feature/0.1.5-professional-workspace`,
a branch whose name no longer describes its contents. `main` is still at `4e9ec72`, the
`0.1.4` merge.

The branch is renamed to `feature/0.9-takeover-restructure`; Stage 1 happens there and
merges to `main` with `--no-ff` once its gate is green, so `git log --first-parent main`
continues to read as the delivery history. The import is **not** merged to `main` ahead
of that gate: nothing has passed on it. One merge per stage replaces one merge per
milestone.

## Left to the builder

- The order of work inside Stage 1, except that the gate fix comes first, because every
  later step needs a trustworthy green.
- The exact package boundaries within `tyfpcode_core`, if one package proves too coarse.
- Which tool area S3 converts first, and which seams the oversized test units split along.
- The archive layout under `docs/archive/`.
- Whether Release ships stripped binaries or separate symbols, subject to S2's caveat.

## Evidence appendix

Commands run on this machine, 2026-10-26 to 2026-10-27:

```
lazbuild --pcp=build/lazarus-config --bm=Debug tests/tyfpcode.tests.lpi   exit 0
tools/build.ps1 -SkipBootstrap                                            exit 0
tests/tyfpcode.tests.exe --all --format=plain    3908 run, 0 errors, 2 failures
tests/tyfpcode.tests.exe --suite=TControllerBuildIntegrationTests   1 failure, isolated
tests/tyfpcode.tests.exe --suite=TMainFormCommandCenterTests        1 failure, isolated
git gc                              191 MB working tree, 5.65 MiB packed
```

Baseline commits: `d0cf4e7` pins the new fixture corpora to their own bytes;
`93f9a63` imports the inherited tree, 1,962 files, 1,995,668 insertions.
