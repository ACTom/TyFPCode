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
build if any unit under `src/` or `app/` names it — that is a licence boundary as much as
an architectural one.

## Building it

Windows, Windows PowerShell 5.1, FPC 3.2.2, Lazarus 4.4. `pwsh` is not required and must
not become required.

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools\build.ps1
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools\test.ps1 -SkipBootstrap
```

`build.ps1` resolves dependencies, allocates a Build number, and compiles the three
packages, the application and the eight workers into `build/bin/`. `test.ps1` compiles
and runs the FPCUnit suite. `gate.ps1` runs everything: both build modes, the suite, the
four PowerShell suites, and every architectural assertion.

### Where the build writes

The build never writes outside the checkout and one Lazarus configuration directory.
Every package — the LCL, LazUtils, TyControls, ATSynEdit and TyFPCode's own — is compiled
into that configuration directory, not into its own source tree, so neither the Lazarus
installation nor any dependency checkout is modified. The directory is
`build/lazarus-config` by default; set `TYFPCODE_LAZARUS_CONFIG` to put it elsewhere, for
example to share already-compiled packages between several clones:

```powershell
$env:TYFPCODE_LAZARUS_CONFIG = 'D:\Conf\TyFPCode'
```

The first build into an empty configuration directory compiles the LCL from source and
takes a few minutes; later builds are incremental.

**Keep that directory shallow.** FPC 3.2.2's internal linker cannot open an object file
once its directory and unit name together pass about 240 characters, and it says only
`Can't open object file`. Packages sit about 50 characters below the configuration
directory and some unit names are 40 long, so the build refuses a configuration path
longer than 120 characters before compiling anything. With the default location that
means a checkout path of at most 99 characters; a deeper checkout builds fine once
`TYFPCODE_LAZARUS_CONFIG` points somewhere short.

### Two dependency modes

A **clean clone** needs nothing but network access, FPC and `lazbuild`. Every dependency
is cloned into `.deps/` at the revision `config/dependencies.lock.json` pins, and that
pin is always a revision the gate has passed against.

**Developer mode** points a dependency at a live local checkout through the ignored
`config/dependencies.local.json` — copy `config/dependencies.local.json.example` and edit
it. TyFPCode is the flagship application for TyControls, so it is meant to be built
against TyControls `main` rather than a frozen revision: that is how TyControls'
regressions are found. Pass `-Dev` to `bootstrap-dependencies.ps1` to permit a checkout
whose revision differs from the lock; it then warns loudly on every build, naming both
revisions, and never resolves a mismatch silently.

Advancing the TyControls pin in the lock whenever the gate passes against a newer `main`
is routine work, not a ceremony. **Run `tools/generate-license-manifest.ps1` after
changing any pin** — the manifest records a fingerprint of the lock, and the gate refuses
a stale one, because a dependency revision that changed without its licence record being
refreshed is a compliance defect and `G0-G` has to sign for it.

A gate failure after advancing a pin is the signal this arrangement exists to produce —
record it in [`status/current.md`](status/current.md) rather than pinning back and
forgetting.

`tools/build.ps1` burns a Build number on every run. To check only that something still
compiles, call `lazbuild --pcp=build/lazarus-config --bm=Debug <project>` directly.

## The four kinds of document

| Path | What it is | Who may change it |
| --- | --- | --- |
| [`status/current.md`](status/current.md) | Where the work stands **now**. | Updated whenever it stops being true. |
| `superpowers/specs/` | The approved baselines. Customer decision only; every change is recorded in [`status/spec-change-requests.md`](status/spec-change-requests.md). A spec edit not recorded there is not approved. | Customer |
| `superpowers/plans/` | Implementation plans derived from the specs. | Correctable — plan defects found during execution are fixed in place. |
| `archive/` | Per-milestone plans, progress records and acceptance records from `0.1.0` to `0.9.388`. History, not status. | Append only; see [`archive/README.md`](archive/README.md) before trusting anything in it. |

`.superpowers/sdd/` is gitignored working scratch. A decision that lives only there does
not exist.

## Current documents

- **[`superpowers/specs/2026-08-21-tyfpcode-product-design.md`](superpowers/specs/2026-08-21-tyfpcode-product-design.md)**
  — 5336 lines, 38 sections. Sections 1–12 are discovery and research; **sections 13–36
  are the normative baseline**. This is what the product *is*.
- **[`superpowers/specs/2026-10-27-tyfpcode-takeover-restructure-design.md`](superpowers/specs/2026-10-27-tyfpcode-takeover-restructure-design.md)**
  — the takeover design: what was inherited, the release ladder that replaces the old
  roadmap tail, and the structural decisions. This is what happens *next*.
- **[`superpowers/plans/2026-10-27-tyfpcode-stage-1-base.md`](superpowers/plans/2026-10-27-tyfpcode-stage-1-base.md)**
  — the current plan, ten tasks.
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
