# Stage 3 — designer editing, implementation plan

**Goal, architecture, rulings:** [`2026-12-23-tyfpcode-designer-editing-design.md`](../specs/2026-12-23-tyfpcode-designer-editing-design.md).
It carries out Phases 2 and 3 of [`2026-12-20-tyfpcode-stage-3-designer.md`](2026-12-20-tyfpcode-stage-3-designer.md).
Branch `feature/0.9-designer-editing`, stacked on `feature/0.9-tycontrols-4-alpha`. Executed inline by the
implementer; the ledger is the commits and the acceptance record. All twelve tasks are done; the evidence is
in "Phase 2" of [`stage-3.md`](../acceptance/stage-3.md). The gate has passed; the customer's window check
follows.

## Tasks

| # | Task | Done when |
| --- | --- | --- |
| 1 | The host reads and writes like Lazarus: run-time classes, events by name, LRS text | Every form of TyFPCode and a set of Lazarus example forms comes back with the same text; events survive a change |
| 2 | The host as a design-time environment: message loop and reader thread, hook, designer, form editor, registration by package, catalog with icons | The catalog holds every class the linked packages register, each with its unit; every class can be created on a form without an exception reaching the client |
| 3 | `inspect`, `set`, `reset`, `edit` over IDEIntf's property editors | For every registered class the rows equal the ones `GetPersistentProperties` gives; several components merge; a refused value says why |
| 4 | `change` operations, `press`, `copy`, `verbs` | Each operation has a test on the text it leaves |
| 5 | `formunit`: the unit follows the form | Token-level tests, among them comments, directives, conditional code, nested classes and mixed line ends |
| 6 | `TTyDesigner` and the Documents: queue, commit, undo, save, close, reload, crash limit (F161) | The window's tests go through it; nothing writes the disk before Save |
| 7 | Object Inspector window | Used through the window: tree, properties, events, filter, several components |
| 8 | Components window | Used through the window: search, place by click, drawing and double click |
| 9 | Canvas editing | Used through the window: every gesture and key of the design |
| 10 | Menu editing, tab order, and what the sweep over component editors shows missing | Each editor opens, changes the form and closes |
| 11 | New form, frames, inherited forms, data modules | Created or opened, changed, saved and compiled |
| 12 | Proof, performance, records | The design's ten points, each with its evidence |

## Rules

- `CLAUDE.md` in full. The host stays in `worker/`, and the window links no component package.
- Each task lands in narrow commits with its tests seen to fail first.
- The licence manifest covers what the host links.
- No request waits: the window never blocks on the host.

## Review focus

- Text typed in the LFM or Code view between two design changes.
- A component whose constructor, setter or editor raises, or that frees itself.
- A dialog left open in the host while the user goes on in the window, or closes it.
- Two form units open at once, and switching between them during a change.
- A unit whose class declaration the scanner cannot place: the form still changes, and the user is told.
