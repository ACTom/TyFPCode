# TyFPCode Versioned Delivery Roadmap

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement each referenced increment plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Deliver TyFPCode as a sequence of runnable Free Pascal development environments, each with one large user-verifiable outcome, culminating in the complete stable `1.0.0.0` product.

**Architecture:** Product capabilities are added through usability-first vertical increments. Each capability keeps the authority and isolation boundaries in the approved design, but only the gates required by the next usable increment run before that increment. Large capability families receive their own implementation plan.

**Tech Stack:** Free Pascal 3.2.2 or newer compatible toolchains, Lazarus 4.4 or newer compatible toolchains, TyControls, ATSynEdit, Lazarus/FPC reusable sources, FPCUnit, PowerShell build entry points on Windows, shell-equivalent entry points when Unix Tier-1 work begins.

**Spec:** `docs/superpowers/specs/2026-08-21-tyfpcode-product-design.md`

## Global Constraints

- Official product, repository, executable prefix, and UI identity: `TyFPCode` / `tyfpcode`.
- Existing Lazarus/FPC authority files open without mandatory conversion; TyFPCode additions use ignorable `.tyfpcode/` sidecars.
- Visible Workbench UI uses TyControls; ATSynEdit is hosted only by Code Views. Output, Problems, and every other Tool View are TyControls presentations (spec Sections 24.12 and 16.8).
- TyControls and ATSynEdit remain ordinary pinned dependencies, not architecture subsystems.
- Third-party native design-time Pascal code never loads into the Workbench process.
- The Document/Workspace transaction layer remains the sole IDE-internal commit authority.
- Original TyFPCode IDE/Core code uses GPLv2; imported files retain their original per-file licenses and notices.
- Versions use `Major.Minor.Patch.Build`; Major stays `0` until all approved stable requirements pass.
- While Major is `0`, ordinary capabilities increment Patch; only a particularly significant capability or architecture change increments Minor.
- Every accepted increment has automated tests, a runnable binary, a manual Golden Journey, exact build evidence, and a rollback-safe dependency identity.
- No milestone below is a calendar promise; estimates follow capacity and dependency-gate evidence.

---

## Delivery principles

1. A thin working product precedes broad framework construction.
2. Each increment begins from the previous runnable binary and preserves its Golden Journeys.
3. A feasibility gate runs immediately before the production capability that depends on it, not as a monolithic pre-product phase.
4. A version is accepted only when its named journey works end to end; partial panels and disconnected services do not count.
5. Patch increments may be inserted, combined, or skipped when the resulting outcome stays coherent. Minor thresholds require a Decision Record.
6. Designer research may run beside editor work, but Designer cannot delay the first useful edit/build/run release.

## Versioned milestone map

| Version line | User-verifiable outcome | Required gate/evidence | Follow-up plan boundary |
| --- | --- | --- | --- |
| `0.1.0.x` | Open one `.lpr/.pas`, edit in ATSynEdit, save, compile with FPC, navigate a diagnostic, run/stop | Minimum ATSynEdit bridge, TyControls shell proof, local process/cancellation proof | Detailed in `2026-08-22-tyfpcode-0.1.0-usable-editor.md` |
| `0.1.1.x` | Launch into a Start Center, discover Toolchains in the background, bind one as the user-level default, and see each capability state its own availability or reason for absence | Toolchain Registry identity/fingerprint tests; the six capability-health states from spec Section 30.2 | Separate first-launch plan; first delivers Golden Journey 1 — the Start Center frame, background Toolchain discovery, and per-capability health. The remaining Start Center entries and discovery targets arrive with their owning rows (`0.1.2.x`, `0.1.3.x`, `0.1.5.x`, `0.1.6.x`, `0.2.0.x`, `0.3.0.x`), and side-by-side Toolchain management at `0.5.0.x` |
| `0.1.2.x` | Work with several Documents open at once, Find/Replace, recent files, a restored session, and crash recovery through a Recovery Center; and give each Workspace its own Toolchain binding, inheriting the 0.1.1.x user-level default | Several-open-Documents, session-restore and crash-recovery tests; per-Workspace Toolchain binding tests | Separate editor-session plan. **Several Documents open at once, not several Views over one Document** — the latter needs G0-B and is `0.1.8.x`. Recovery is the journal, the crash comparison and explicit reload for clean Documents; §15.4's base/local/remote three-way merge for dirty Documents is deferred to `0.1.8.x` alongside the multi-View work it shares a Document model with |
| `0.1.3.x` | Open a real `.lpi`, show Project files, build with lazbuild, retain unknown Project XML | G0-A lossless Project corpus for represented changes | Separate Lazarus-project plan |
| `0.1.4.x` | Obtain Pascal outline, completion, definition, references, and live diagnostics without blocking editing | G0-E isolated Language Worker prototype | Separate language-worker plan |
| `0.1.5.x` | Use Project Groups, Packages, configurations, targets, Launch Profiles, Workspace search, and safe Rename | Multi-context Project/Language transaction corpus | Separate professional-workspace plan |
| `0.1.6.x` | Use Terminal, Tasks, external tools, Git status/diff/stage/commit/pull/push with LFM conflict resolution, and Package health in one daily loop; Deploy a built Artifact through a declared provider | Process-tree, PTY, repository, external-write, and deploy-provider tests | Separate daily-engineering plan |
| `0.1.7.x` | Create a Project or unit from a Template, and get F1 help and API Explorer results for a symbol under the caret | Generation Plan staging/rollback tests; Symbol-ID resolution tests | Separate creation-and-documentation plan; delivers the Creation and Documentation Platforms |
| `0.1.8.x` | Split one Document into more than two Views, each with its own caret, selection, folding and viewport, every edit converging on one Document Version and one platform Undo history; and reconcile an externally changed dirty Document by base/local/remote comparison instead of a destructive prompt | G0-B exit in full, plus the measured memory-per-line and frame-time result 25.4 item 4 requires | Separate multi-View plan. **Retires G0-B, the last Gate 0 item the `0.1.x` line owns.** It carries the ATSynEdit fold-client change of 25.4 item 4: `TATStringItemEx` bitpacks exactly two fold clients (`FoldFrom_0/_1`, `Hidden_0/_1`) into every line item, reads for a third client return `0`/`false` and writes are silently discarded, so "more than two Views" with independent fold state is unreachable against upstream. Done under the fork policy of CD-2. **Must be retired before `0.2.0.x`**, where a RAD Module's code, design and LFM-text views of one module need it |
| `0.2.0.x` | Create a TyControls application from the TyControls GUI Application Project Template (built on the `0.1.7.x` Creation Platform), then open its `TTyForm` in an isolated Designer Host with matching Frame/Scene and recover from Host failure | G0-C decisive Designer Host prototype | Separate Designer-foundation plan; Minor bump for process/RAD architecture |
| `0.2.1.x` | Create/move/resize/delete components and edit common properties with platform Undo | LFM transaction and real-component interaction corpus | Separate Designer-interaction plan |
| `0.2.2.x` | Create events atomically across Pascal/LFM, use Palette/Structure/Inspector, and handle missing components safely | Cross-document transaction and missing-component corpus | Separate complete-RAD plan |
| `0.2.3.x` | Install a design-time `.lpk`, build/activate a new Designer Profile, use the component, and roll back failure without restarting Core | Profile build/health/activation gate | Separate component-ecosystem plan |
| `0.3.0.x` | Debug a built Pascal program through an isolated adapter with breakpoints, threads, stack, locals, watches, and exact source mapping | Debug Adapter/backend contract prototype | Separate debug-platform plan; Minor bump for adapter family |
| `0.3.1.x` | Discover, run, filter, and debug FPCUnit tests; retain Test results and basic Coverage artifacts | Test Adapter and Artifact correlation tests | Separate test-platform plan |
| `0.3.2.x` | Diagnose heap/crash/performance evidence and correlate it with exact Build sources | Collector/Artifact/analysis bounded-data proof | Separate diagnostics plan |
| `0.4.0.x` | Install and self-host an out-of-process Extension contributing commands, views, settings, and providers | Extension protocol negotiation/crash/update gate | Separate extension-platform plan; Minor bump for public extensibility architecture |
| `0.4.1.x` | Develop TyFPCode Extensions and Designer Packages inside TyFPCode with protocol/profile debugging | Self-host Golden Journeys | Separate SDK-authoring plan |
| `0.5.0.x` | Install, update, roll back, run portable, select User Profiles, manage side-by-side Toolchains, and drive the same operations headlessly through `tyfpcode-cli` | Product update/migration/recovery gate | Separate product-operations plan; Minor bump for distribution architecture |
| `0.9.0.x` | Complete all approved professional journeys on Windows x86-64 and one Unix-like Tier-1 platform | Full compatibility, soak, accessibility, localization, license, and failure-injection suites | Dedicated 1.0 hardening plan |
| `1.0.0.0` | All approved requirements and release-blocking gates pass as a stable supported product | Signed release evidence and complete compliance manifest | Stable release |

## Golden Journey allocation

Spec Section 31.16 makes the nine Golden Journeys the professional release suite, and the
roadmap completion rule below makes a row's named journey its acceptance test. Every journey
therefore needs an owning row. A journey is *first delivered* on one row and *preserved* by
every row after it.

| Golden Journey (spec Section 30) | First delivered |
| --- | --- |
| 1 — first launch and Toolchain onboarding | `0.1.1.x` |
| 2 — lossless opening of an existing Lazarus Project | `0.1.3.x` (`.lpi`); `.lpg`/`.lpk` at `0.1.5.x` |
| 3 — daily Pascal code loop | `0.1.4.x` (usable subset from `0.1.0.x`) |
| 4 — create a TyControls RAD application | `0.2.0.x` (template), `0.2.1.x` (interaction), and `0.2.2.x` (events) |
| 5 — maintain existing forms under success and degradation | `0.2.2.x` |
| 6 — component and Package authoring | `0.2.3.x` |
| 7 — Run, Debug, Test, and Diagnose | `0.3.0.x`–`0.3.2.x` |
| 8 — Git and team workflow | `0.1.6.x` |
| 9 — failure and recovery | `0.1.2.x` (Recovery Center for Documents: journal, crash comparison, explicit reload); `0.1.8.x` (base/local/remote reconciliation for dirty Documents); each later row adds its own host-failure path; consolidated at `0.9.0.x` |

## Gate scheduling

### Text and shell gates

The `0.1.0.x` plan proves only the ATSynEdit operations it uses: text assignment/change notification, caret navigation, dirty state, and exact save ownership. It proves a TyControls `TTyForm` shell with a toolbar, Code View, Output/Problems area, and Status surface. It proves nonblocking FPC/program execution on Windows, and cancellation of the owned direct child within a bounded deadline. Verified process-tree termination — a grandchild such as `ppcx64.exe` outliving `fpc.exe` — is not proved here; it belongs to G0-F on the `0.1.6.x` line.

The full multiple-view/platform-Undo G0-B and full Workbench layout G0-D remain required before their corresponding `0.1.x` increments; the initial binary does not pretend those capabilities already exist.

### Lazarus format and language gates

G0-A is required before TyFPCode writes represented `.lpi/.lpk/.lpg/.lfm` fields. Opening one `.lpr/.pas` file in `0.1.0.x` does not require a Project-format writer.

G0-E is required before semantic CodeTools results become production features. The editor remains useful if the Worker is absent or restarting.

### Designer gate

G0-C may be investigated early, but production Designer implementation begins only when the roadmap reaches `0.2.0.x`. Failure changes the Designer design or schedule; it does not roll back usable editor/Project/language releases.

### License gate

Every imported Lazarus file enters the per-file reuse ledger before its first commit.

Importing is not the only trigger. Every work *linked* into a delivered binary — TyControls, ATSynEdit, BGRABitmap, EncConv, ATFlatControls, and the FPC/LCL runtime — enters a third-party notice manifest with its upstream URL, pinned revision, and license identifier, and each delivered binary carries a written combined-work conclusion. This obligation starts at `0.1.0.x`, which imports no Lazarus source but links five pinned third-party works plus the FPC/LCL runtime under a GPLv2 Core. Release compliance review by a qualified reviewer is required before distributing any binary externally.

## Version mechanics

- `config/version.json` owns Major, Minor, and Patch.
- The build entry point allocates Build before invoking lazbuild/FPC.
- Checkout-local Build state lives under ignored `.state/`; official Build state comes from the release pipeline.
- Generated Pascal version includes live under `build/generated/` and are never hand-edited.
- A failed compilation consumes the allocated Build number and preserves its log.
- A Major/Minor/Patch change resets Build to zero and requires an explicit version-policy check.
- Every binary reports the four-part version, Git revision, dirty-state marker, and dependency-lock fingerprint.

## Increment plan policy

Before work begins on a milestone beyond `0.1.0.x`, create one dated, version-named plan; for example `docs/superpowers/plans/2026-09-01-tyfpcode-0.1.2-editor-session.md`. It must:

- identify the exact previous runnable version;
- list every file created/modified and its one responsibility;
- name consumed and produced Pascal interfaces;
- use TDD for behavior and regression work;
- include dependency-gate exit evidence;
- preserve all earlier Golden Journeys;
- end with automated verification, manual acceptance, version allocation, and a review checkpoint;
- state which later capability is deliberately absent so the milestone cannot expand silently.

## Roadmap completion rule

> A roadmap row is complete only when its named journey works in the built TyFPCode application and earlier journeys still pass. Source files, framework layers, or UI surfaces without the journey are progress evidence, not a completed release.
