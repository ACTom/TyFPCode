# Documents

Four kinds of document, and they are not interchangeable.

| Path | What it is | Who may change it |
| --- | --- | --- |
| `superpowers/specs/` | The approved product-design baseline. | Customer decision only. Do not edit while implementing. |
| `superpowers/plans/` | Implementation plans derived from the spec. | Correctable — plan defects found during execution should be fixed in place. |
| `status/` | Durable record of where the work actually stands. | Updated at every task boundary, ruling, and deferred finding. |
| *(worktree)* `.superpowers/sdd/` | Per-task briefs, reports, and review diffs. **Gitignored.** | Working scratch. Lost with the worktree — never the sole home of a decision. |

The `superpowers/` directory name comes from the workflow plugin that generated
those documents. It stays: the roadmap, the repository README, the ledger
header, and `CLAUDE.md` all reference these paths, and renaming buys nothing.

## Current documents

- **`superpowers/specs/2026-08-21-tyfpcode-product-design.md`** — 5336 lines, 38 sections.
  Sections 1–12 are discovery and research; **sections 13–36 are the normative baseline**.
- **`superpowers/plans/2026-08-22-tyfpcode-versioned-delivery-roadmap.md`** — the milestone
  map from `0.1.0.x` to `1.0.0.0`, one row per version line with its user-verifiable outcome
  and required gate.
- **`superpowers/plans/2026-08-26-tyfpcode-0.1.4-language-worker.md`** — 14 tasks, the completed
  `0.1.4.x` plan: the isolated Language Worker and the five interactive capabilities.
- **`superpowers/plans/2026-08-26-tyfpcode-0.1.3-lazarus-project.md`** — 14 tasks, the completed
  `0.1.3.x` plan: lossless `.lpi` opening, the Project Explorer, and lazbuild.
- **`superpowers/plans/2026-08-25-tyfpcode-0.1.2-editor-session.md`** — 14 tasks, the completed
  `0.1.2.x` plan.
- **`superpowers/plans/2026-08-24-tyfpcode-0.1.1-first-launch.md`** — 14 tasks, the completed
  `0.1.1.x` plan.
- **`superpowers/plans/2026-08-22-tyfpcode-0.1.0-usable-editor.md`** — 11 tasks, the completed
  `0.1.0.x` plan.
- **`status/0.1.4-progress.md`** — the most recent milestone: rulings 86a-88, findings F80-F97.
  **Start here.**
- **`status/0.1.3-progress.md`** — the completed `0.1.3.x` milestone: rulings 70-77,
  findings F67-F79.
- **`status/0.1.2-progress.md`** — the completed `0.1.2.x` milestone: rulings 60-69,
  findings F36-F66.
- **`status/0.1.1-progress.md`** — the completed `0.1.1.x` milestone: rulings 48-59, findings
  F33-F36 with dispositions. History, not status.
- **`status/0.1.0-progress.md`** — the completed `0.1.0.x` milestone: 47 rulings, findings F1-F32
  with dispositions. History, not status.
- **`status/customer-decisions.md`** — the customer decisions CD-1..CD-3 that govern licensing
  and how upstream dependencies may be changed. Read before touching `NOTICE.md` or a
  dependency pin.
- **`status/2026-08-23-spec-plan-review.md`** — the 2026-08-23 review of spec, roadmap, and
  plan; 13 findings. Its line citations are pre-fix — see the banner at the top.
- **`status/spec-change-requests.md`** — five spec defects (SCR-1..SCR-5) that could not be
  fixed in the plan layer. **All five are applied**; the file retains each request in full,
  because its text is the record of what changed and why.

## Reading the spec without reading the spec

Every normative section from §16 onward closes with an invariant blockquote — a
compressed statement of who owns what, usually ending in an absolute negative. That
blockquote is the contract the section is judged against; read it first and go up into the
body only if you need the reasoning. What varies is the heading above it: §23–§36 use
`### N.x Invariant`, §18/§20/§21/§22 use a compound heading (`### 21.15 Initial scope and
invariant`), and §16/§17/§19 sit under an ordinary topic heading
(`### 16.9 Eventing boundary`). Grep for `^> ` rather than for the word "Invariant", and take the **last** hit in a section
rather than the first: 23 blockquotes cover 21 sections, because §24.1 (product stance) and
§31.19 (north-star metric) each carry an extra, non-invariant one. §13, §14, §15 and §28A
have no blockquote at all — read those in full; the whole §28 invariant sits in §28B's
`### 28.22 Invariant`.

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
violate the document's own discipline). English only; no first or second person; no emoji.

Before starting a milestone beyond `0.1.0.x`, write one dated, version-named plan —
`superpowers/plans/YYYY-MM-DD-tyfpcode-0.1.4-language-worker.md` — following the
requirements in the roadmap's "Increment plan policy" section. It must name the exact
previous runnable version, every file it creates or modifies, and which later capability is
deliberately absent so the milestone cannot expand silently.
