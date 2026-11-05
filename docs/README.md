# TyFPCode documents

**Start at [`status/current.md`](status/current.md).** It says what is true right now:
the version line, the test floor, which stage the work is in, and what is still open.

## What TyFPCode is

A Pascal-first IDE for Free Pascal and Lazarus, written in Object Pascal against the LCL.
It exists for two reasons at once.

The first is an IDE its author will use every day. Lazarus is unstable — one bad library
and the IDE will not start — its split-window UI is awkward, its docking solutions lose
the layout, and it has stayed at the Delphi 6/7 shape while Delphi moved on. TyFPCode
answers the first two structurally: language analysis, the form designer, debugging and
extensions all run in **separate processes**, so a crash takes down a child and not the
Workbench; and a layout is persisted as a logical graph of stable Contribution IDs rather
than as a control hierarchy, so it cannot be scrambled by a resize.

The second is that TyFPCode is the flagship application for
[TyControls](https://github.com/ACTom/TyControls), by the same author. Problems a real
application hits are not the problems users report. [`tycontrols-requests.md`](tycontrols-requests.md)
is that channel, and it has already produced a terminal renderer and docking controls.

Licence: GPLv2-or-later. CodeTools is named only under `worker/`, and the gate fails the
build if any unit under `src/` or `ide/` names it — that is a licence boundary as much as
an architectural one.

## Building it

FPC 3.2.2 and Lazarus 4.4. **The Lazarus project files are the build**: nothing in `tools/` is needed to
compile. External packages are named, not located, so install them however you prefer; the Online Package
Manager has TyControls, ATSynEdit and BGRABitmap, and ATSynEdit brings EncConv and ATFlatControls.

```text
lazbuild --bm=Debug ide/tyfpcode.lpi       (or open tyfpcode.lpg in the IDE and build all)
```

`tyfpcode.lpg` groups the application, the eight workers and the tests. The workers matter: the
Workbench finds them beside its own executable, so language features need them built.

### Build modes and where the output goes

Every project has a Debug and a Release mode, and each mode owns everything it produces:

```text
build/<mode>/bin/                                   executables, including the tests
build/<mode>/lib/<cpu>-<os>/<project>/              the project's own compiled units
build/<mode>/packages/<cpu>-<os>-<ws>/<package>/    every package, the LCL included
```

Switching mode therefore recompiles nothing, and the Lazarus installation and the submodules are never
written to. Debug compiles TyFPCode's own code with range, overflow and stack checks. Release compiles
at `-O2` with smart linking, except `tycontrols`, which stays at `-O1` because `-O2` raises an internal
error in FPC 3.2.2; see [`tycontrols-requests.md`](tycontrols-requests.md). Both are set by the build
matrix in each project file, under Project Options, Compiler Options, Additions and Overrides.

**The IDE asks once.** The first compile in each mode shows a confirmation that the project overrides
the output directory of its packages. That is expected: answer OK and Lazarus remembers it for good,
for that checkout and mode. The override is what keeps the installation unwritten and the modes apart.

**Keep the checkout shallow.** FPC 3.2.2's internal linker cannot open an object file once its directory
and unit name together pass about 240 characters, and it says only `Can't open object file`. Packages
compile about 65 characters below the checkout and some unit names are 40 long, so `tools/build.ps1`
refuses a checkout path over 110 characters. The IDE has no such check.

### Dependencies

Projects name their external packages and say nothing about where they live, which is the Lazarus way:
whatever your Lazarus has registered is what gets built against. TyFPCode is the flagship application for
TyControls and is meant to be built against TyControls `main`, which is how its regressions are found, so
a contributor to both registers their checkout's `tycontrols.lpk`.

The submodules under `deps/` serve **the gate**, not the build. `tools/build.ps1` and `tools/test.ps1` use
their own configuration directory and register the submodules there, so a gate run proves one known set of
revisions regardless of what is installed. Skip them if you only use the IDE: a plain `git clone` is enough.
Run `git submodule update --init` before using `tools/`, and do not clone with `--recursive`: BGRABitmap
carries submodules of its own, fpGUI and lape, that nothing here uses, and one ships executables that
antivirus software removes.

Advancing a pin is routine: `git -C deps/tycontrols pull`, run the gate, commit. **Run
`tools/generate-license-manifest.ps1` after changing any pin**, because the manifest records a fingerprint
of the pins and the gate refuses a stale one: a dependency revision that changed without its licence
record being refreshed is a compliance defect, and `G0-G` has to sign for it.

### The version

The four fields live in `VersionInfo` in each project file, and every project must declare the same
version, which the suite asserts. The binary reads it from its own resource. `Build` is raised when an
Artifact is cut; compiling never changes it (SCR-8). `--version` also reports the Git revision and
dependency fingerprint, which `tools/build.ps1` passes through the environment; a build made in the IDE
reports them as `unknown`.

### Translations

English is the source language and Simplified Chinese the first translation (spec 32.15). Strings are
`resourcestring`, designer captions live in the `.lfm`, and each unit has its own catalog in `languages/`:
Lazarus regenerates `<unit>.pot` when it compiles, and a translator adds `<unit>.zh_CN.po` beside it. Run with
`--lang=zh_CN` to see a locale. The window does not follow the system locale yet, because most strings still
await the Stage 5 sweep and a half-translated window is worse than an English one.

### The tools

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools\build.ps1 [-BuildMode Release]
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools\test.ps1
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools\gate.ps1
```

`build.ps1` compiles the application and workers and stamps them. `test.ps1` compiles and runs the suite.
`gate.ps1` runs everything: both modes, the suite, the script suites, and every architectural assertion.
They use `build/lazarus-config` with only the submodules registered; set `TYFPCODE_LAZARUS_CONFIG` to your
own Lazarus configuration directory to run them against your registered packages instead.

## The four kinds of document

| Path | What it is | Who may change it |
| --- | --- | --- |
| [`status/current.md`](status/current.md) | Where the work stands **now**. | Updated whenever it stops being true. |
| `specs/` | The approved baselines. Customer decision only; every change is recorded in [`status/spec-change-requests.md`](status/spec-change-requests.md). A spec edit not recorded there is not approved. | Customer |
| `plans/` | Implementation plans derived from the specs. | Correctable — plan defects found during execution are fixed in place. |
| `archive/` | Per-milestone plans, progress records and acceptance records from `0.1.0` to `0.9.388`. History, not status. | Append only; see [`archive/README.md`](archive/README.md) before trusting anything in it. |

`.superpowers/sdd/` is gitignored working scratch. A decision that lives only there does
not exist.

## Current documents

- **[`specs/2026-08-21-tyfpcode-product-design.md`](specs/2026-08-21-tyfpcode-product-design.md)**
  — 5336 lines, 38 sections. Sections 1–12 are discovery and research; **sections 13–36
  are the normative baseline**. This is what the product *is*.
- **[`specs/2026-10-27-tyfpcode-takeover-restructure-design.md`](specs/2026-10-27-tyfpcode-takeover-restructure-design.md)**
  — the takeover design: what was inherited, the release ladder that replaces the old
  roadmap tail, and the structural decisions. This is what happens *next*.
- **[`plans/2026-11-06-tyfpcode-stage-2-self-hosting.md`](plans/2026-11-06-tyfpcode-stage-2-self-hosting.md)**
  — the current plan.
- **[`status/customer-decisions.md`](status/customer-decisions.md)** — CD-1..CD-3, governing
  licensing and how upstream dependencies may be changed. Read before touching `NOTICE.md`
  or a dependency pin.
- **[`status/spec-change-requests.md`](status/spec-change-requests.md)** — SCR-1..SCR-7, all
  applied. Each retains its full text, because that text is the record of what changed.

## Reading the spec without reading the spec

Every normative section from §16 onward closes with an invariant blockquote — a
compressed statement of who owns what, usually ending in an absolute negative. That
blockquote is the contract the section is judged against; read it first and go up into the
body only if you need the reasoning. What varies is the heading above it: §23–§36 use
`### N.x Invariant`, §18/§20/§21/§22 use a compound heading (`### 21.15 Initial scope and
invariant`), and §16/§17/§19 sit under an ordinary topic heading
(`### 16.9 Eventing boundary`). Grep for `^> ` rather than for the word "Invariant", and
take the **last** hit in a section rather than the first: 23 blockquotes cover 21
sections, because §24.1 (product stance) and §31.19 (north-star metric) each carry an
extra, non-invariant one. §13, §14, §15 and §28A have no blockquote at all — read those in
full; the whole §28 invariant sits in §28B's `### 28.22 Invariant`.

Non-promises are less systematic. Only §19.13 (`Deliberate initial exclusions`) and §33.13
(`Explicitly deferred product areas`) carry a dedicated list; elsewhere they sit in a
closing scope-or-boundary subsection whose name varies (`21.15 Initial scope and invariant`,
`27.14 Initial delivery boundary`, `29.19 First professional capability-delivery boundary`).
Do not read the absence of an exclusions list as an absence of exclusions.

Prohibitions are absolute, not RFC-2119. "shall" appears zero times; the voice is
"never", "cannot", "sole authority". Softening one changes what the product may do.
Capitalized terms are governed vocabulary; lowercase means the ordinary English word. The
definitions are scattered: §35.2 defines the nine process and component names (Platform
Kernel, Provider, Worker, Designer Host, Extension Host, Debug Adapter, Instance Broker,
TyFPCode Core, Workbench process); state-authority terms such as Document and Artifact are
fixed in §35.3; Operation is defined in §16 (`- **Operation:**`, line 579); Golden Journey
is enumerated across §30.2–§30.10 rather than formally defined. Build Context is used from
§14 onward with no definition table at all.

| Question | Section |
| --- | --- |
| What is this product, and what is it deliberately not? | §2, §13 |
| What was rejected outright? | §9 |
| Why not just fork Lazarus? | §31, §34.10 |
| Overall architecture and the process/deployment split | §5 |
| Why design-time packages never load into the main process | §6, §7 |
| Workspace and project system | §14 |
| Document platform — the sole content authority | §15 |
| Command, context, operation, and diagnostics kernel | §16 |
| Pascal language platform and the Language Worker | §17 |
| Build, run, deploy | §18 |
| Debug platform | §19 |
| Test platform | §20 |
| Source control | §21 |
| Packages, components, extensions | §22, §23 |
| Workbench information architecture and windowing | §24 |
| Code editing, navigation, refactoring | §25 |
| Designer platform and the full RAD interaction model | §26 |
| Terminal, Tasks, external tools | §27 |
| Creation (§28A) and Documentation (§28B) platforms | §28 |
| Performance and runtime diagnostics | §29 |
| The nine Golden Journeys that define "complete" | §30 |
| Gate 0 (G0-A…G0-G), slices S1–S7, quality gates | §31 |
| Application lifecycle, distribution, product operations | §32 |
| Lazarus / Delphi / Visual Studio feature audit | §33 |
| Per-file Lazarus reuse and license ledger | §34 |
| Canonical decisions and governed vocabulary | §35 |
| Naming, repository layout, version policy | §36 |

Two cautions. **§36.1 declares itself controlling over §31 for sequencing** — where the
two disagree about order, §36 wins, and nothing maps S1–S7 onto the `0.1.0.x`–`0.9.0.x`
version lines. And §28A/§28B share one numbering run; that is an acknowledged awkwardness,
not a pattern to copy.

## Writing new documents

Match what is there: `## N. Title` / `### N.M Title` in sentence case, section numbers that
other sections cite, ASCII diagrams in unlabeled ```` ```text ```` fences, backticks on every
path and identifier, evidence attributed to an inspected file or an executable probe
(§12 defines a Fact as verified from code, documentation, or a probe — unattributed claims
violate the document's own discipline). English only, including when the conversation that
produced the document was not; no first or second person; no emoji.

Record a deviation in the form the project already uses:
`Ruling: <decision> — <justification> — cost if wrong: <consequence>.` The "cost if wrong"
clause is not decoration; it is what makes the deviation reviewable.

**One plan and one acceptance record per stage**, not per version. The per-milestone
triple — a plan, a progress record and an acceptance record for every patch increment —
produced 1,234 documents for 406 milestones, a quarter of which changed no product code.
That convention is retired; `archive/` is where it went.
