# TyFPCode Versioned Delivery Roadmap

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement each referenced increment plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Deliver TyFPCode as a sequence of runnable Free Pascal development environments, each with one large user-verifiable outcome, culminating in the complete stable `1.0.0.0` product.

**Architecture:** Product capabilities are added through usability-first vertical increments. Each capability keeps the authority and isolation boundaries in the approved design, but only the gates required by the next usable increment run before that increment. Large capability families receive their own implementation plan.

**Tech Stack:** Free Pascal 3.2.2 or newer compatible toolchains, Lazarus 4.4 or newer compatible toolchains, TyControls, ATSynEdit, Lazarus/FPC reusable sources, FPCUnit, PowerShell build entry points on Windows, shell-equivalent entry points when Unix Tier-1 work begins.

**Spec:** `docs/superpowers/specs/2026-08-21-tyfpcode-product-design.md`

## Global Constraints

- Official product, repository, executable prefix, and UI identity: `TyFPCode` / `tyfpcode`.
- Existing Lazarus/FPC authority files open without mandatory conversion; TyFPCode additions use ignorable `.tyfpcode/` sidecars.
- Visible Workbench UI uses TyControls; Code Views use ATSynEdit.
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
| `0.1.1.x` | Work with multiple Documents, Find/Replace, recent files, dirty recovery, and restored session | Multi-view Document and recovery tests | Separate editor-session plan |
| `0.1.2.x` | Open a real `.lpi`, show Project files, build with lazbuild, retain unknown Project XML | G0-A lossless Project corpus for represented changes | Separate Lazarus-project plan |
| `0.1.3.x` | Obtain Pascal outline, completion, definition, references, and live diagnostics without blocking editing | G0-E isolated Language Worker prototype | Separate language-worker plan |
| `0.1.4.x` | Use Project Groups, Packages, configurations, targets, Launch Profiles, Workspace search, and safe Rename | Multi-context Project/Language transaction corpus | Separate professional-workspace plan |
| `0.1.5.x` | Use Terminal, Tasks, external tools, Git status/diff/stage/commit, and Package health in one daily loop | Process-tree, PTY, repository, and external-write tests | Separate daily-engineering plan |
| `0.2.0.x` | Open a real `TTyForm` in an isolated Designer Host with matching Frame/Scene and recover from Host failure | G0-C decisive Designer Host prototype | Separate Designer-foundation plan; Minor bump for process/RAD architecture |
| `0.2.1.x` | Create/move/resize/delete components and edit common properties with platform Undo | LFM transaction and real-component interaction corpus | Separate Designer-interaction plan |
| `0.2.2.x` | Create events atomically across Pascal/LFM, use Palette/Structure/Inspector, and handle missing components safely | Cross-document transaction and missing-component corpus | Separate complete-RAD plan |
| `0.2.3.x` | Install a design-time `.lpk`, build/activate a new Designer Profile, use the component, and roll back failure without restarting Core | Profile build/health/activation gate | Separate component-ecosystem plan |
| `0.3.0.x` | Debug a built Pascal program through an isolated adapter with breakpoints, threads, stack, locals, watches, and exact source mapping | Debug Adapter/backend contract prototype | Separate debug-platform plan; Minor bump for adapter family |
| `0.3.1.x` | Discover, run, filter, and debug FPCUnit tests; retain Test results and basic Coverage artifacts | Test Adapter and Artifact correlation tests | Separate test-platform plan |
| `0.3.2.x` | Diagnose heap/crash/performance evidence and correlate it with exact Build sources | Collector/Artifact/analysis bounded-data proof | Separate diagnostics plan |
| `0.4.0.x` | Install and self-host an out-of-process Extension contributing commands, views, settings, and providers | Extension protocol negotiation/crash/update gate | Separate extension-platform plan; Minor bump for public extensibility architecture |
| `0.4.1.x` | Develop TyFPCode Extensions and Designer Packages inside TyFPCode with protocol/profile debugging | Self-host Golden Journeys | Separate SDK-authoring plan |
| `0.5.0.x` | Install, update, roll back, run portable, select User Profiles, and manage side-by-side Toolchains | Product update/migration/recovery gate | Separate product-operations plan; Minor bump for distribution architecture |
| `0.9.0.x` | Complete all approved professional journeys on Windows x86-64 and one Unix-like Tier-1 platform | Full compatibility, soak, accessibility, localization, license, and failure-injection suites | Dedicated 1.0 hardening plan |
| `1.0.0.0` | All approved requirements and release-blocking gates pass as a stable supported product | Signed release evidence and complete compliance manifest | Stable release |

## Gate scheduling

### Text and shell gates

The `0.1.0.x` plan proves only the ATSynEdit operations it uses: text assignment/change notification, caret navigation, dirty state, and exact save ownership. It proves a TyControls `TTyForm` shell with a toolbar, Code View, Output/Problems area, and Status surface. It proves nonblocking FPC/program execution and bounded cancellation on Windows.

The full multiple-view/platform-Undo G0-B and full Workbench layout G0-D remain required before their corresponding `0.1.x` increments; the initial binary does not pretend those capabilities already exist.

### Lazarus format and language gates

G0-A is required before TyFPCode writes represented `.lpi/.lpk/.lpg/.lfm` fields. Opening one `.lpr/.pas` file in `0.1.0.x` does not require a Project-format writer.

G0-E is required before semantic CodeTools results become production features. The editor remains useful if the Worker is absent or restarting.

### Designer gate

G0-C may be investigated early, but production Designer implementation begins only when the roadmap reaches `0.2.0.x`. Failure changes the Designer design or schedule; it does not roll back usable editor/Project/language releases.

### License gate

Every imported Lazarus file enters the per-file reuse ledger before its first commit. Release compliance review is required before distributing binaries containing substantial imported GPL/LGPL/MPL/Apache/component-specific source.

## Version mechanics

- `config/version.json` owns Major, Minor, and Patch.
- The build entry point allocates Build before invoking lazbuild/FPC.
- Checkout-local Build state lives under ignored `.state/`; official Build state comes from the release pipeline.
- Generated Pascal version includes live under `build/generated/` and are never hand-edited.
- A failed compilation consumes the allocated Build number and preserves its log.
- A Major/Minor/Patch change resets Build to zero and requires an explicit version-policy check.
- Every binary reports the four-part version, Git revision, dirty-state marker, and dependency-lock fingerprint.

## Increment plan policy

Before work begins on a milestone beyond `0.1.0.x`, create one dated, version-named plan; for example `docs/superpowers/plans/2026-09-01-tyfpcode-0.1.1-editor-session.md`. It must:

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
