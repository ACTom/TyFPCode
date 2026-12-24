# Spec change requests

The product-design spec is the approved baseline and is changed by customer decision, not
during implementation. The 2026-08-23 review
([`2026-08-23-spec-plan-review.md`](2026-08-23-spec-plan-review.md)) produced five findings
that cannot be resolved in the plan layer because they are defects in the spec itself.

| Request | Status |
| --- | --- |
| SCR-1 | **Applied** 2026-08-24, commit `215a40c` |
| SCR-2 | **Applied** 2026-08-25, commit `36e3041` |
| SCR-3 | **Applied** 2026-08-24, commit `215a40c` |
| SCR-4 | **Applied** 2026-08-25, commit `36e3041` |
| SCR-5 | **Applied** 2026-08-25, commit `36e3041` |
| SCR-6 | **Applied** 2026-10-27, commit `df48040` |
| SCR-7 | **Applied** 2026-10-27, commit `df48040` |
| SCR-8 | **Applied** 2026-11-05, in the commit that moved the version into the project files |
| SCR-11 | **Applied** 2026-11-06, in the commit that approved the workbench shell design; SCR-9 and SCR-10 are skipped because the takeover design cites them for changes never made |
| SCR-12 | **Applied** 2026-12-24, in the commit that recorded the customer's decision |

**All eight are now discharged.** SCR-6 and SCR-7 come from the 2026-10-27 takeover and
are a separate round; they are not part of the 2026-08-23 review.

**The approving decisions.** On 2026-08-24 the customer approved SCR-1 and SCR-3
specifically, and only those two, as a named exception to the standing rule that the spec is not
edited during implementation. **On 2026-08-25 the customer approved the remaining three** — SCR-2,
SCR-4 and SCR-5 — in the same terms.

**On 2026-10-27 the customer approved
[`2026-10-27-tyfpcode-takeover-restructure-design.md`](../specs/2026-10-27-tyfpcode-takeover-restructure-design.md),
and that approval is itself the decision authorising the spec changes that design names.**
It authorises SCR-6 and SCR-7 and nothing beyond them. That design first proposed five
changes; reading the spec before editing it reduced them to two, because three were
already in the spec or belonged to the plan layer. Those three are recorded in the
design's own "Decided here, requiring no spec change" section rather than filed here —
an SCR that changes no spec text would make this file useless as a record of what was
changed. SCR-6 and SCR-7 have been applied, so the standing rule has resumed, and no
further spec edit may be made without a new decision recorded here.

Each request below gives the exact current text, the proposed replacement, and why. An
applied request is retained in full rather than deleted: its text is the record of what was
changed and why. Findings 1–7 and 10 needed no spec change and are already in the plan
and roadmap. Finding 11 is resolved in the roadmap layer only: Deploy and `tyfpcode-cli` now
have owning version lines, but neither has an owning §31 slice in the spec — raised below as
SCR-5.

---

## SCR-1 — §7.4 and §25.4 record a verified fact that is false

**Status: applied 2026-08-24, commit `215a40c`.** The finding was independently re-verified
against `D:\Projects\atSynedit` at `f7d0a98f1c21dbb06b132171cf760db9995028f1` before the spec
was touched: `FOnChangeDetailed` fires at `atsynedit/atsynedit_carets.inc:1296` inside
`TATSynEdit.UpdateCaretsAndMarkersOnEditing`, which has thirteen callers — `atsynedit.pas:9436`
plus twelve in `atsynedit_cmd_editing.inc` — and the event type at `atsynedit.pas:479` carries
four `TPoint` values and no text.

**Re-derivation, as recorded in the spec.** Both patch items survive. The four-`TPoint` payload
plus a pre-read of the affected range is **not** sufficient: every call site mutates `TATStrings`
*before* calling `UpdateCaretsAndMarkersOnEditing` — `atsynedit_cmd_editing.inc:406` runs
`St.TextDeleteLeft` first, `:143` runs `St.TextInsert`/`St.TextReplaceRange` first — so a handler
has no pre-edit moment in which to read the range it is later told about, and exact deleted text
is still required. Item 1 survives on a second ground the false absence had masked:
`OnChangeDetailed` is a single-subscriber property with no attach/detach lifetime handling, and
has no buffer-level equivalent on `TATStrings`. The §15.8 gate item was kept and re-pointed at
measuring the real payload rather than at discovering whether an event exists.

**Severity:** high. This one is a factual error in the section whose entire purpose is to
hold verified facts, and two work items are scoped against it.

**Current — spec line 224 (§7.4):**

> Existing change callbacks are primarily line-level (`OnChangeEx`) or special
> multi-line/column block callbacks (`OnChangeBlock`). `OnChangeDetailed` is declared on
> `TATSynEdit` but no invocation was found in the inspected source.

**Current — spec line 1832 (§25.4):**

> `OnChangeDetailed` is declared on `TATSynEdit` but is not invoked by the inspected source.

**Verified against the pinned checkout.** At `D:\Projects\atSynedit` commit
`f7d0a98f1c21dbb06b132171cf760db9995028f1` — the exact commit §7.4 line 219 pins —
`FOnChangeDetailed` is invoked at `atsynedit/atsynedit_carets.inc:1296`, inside
`TATSynEdit.UpdateCaretsAndMarkersOnEditing`, which is reached from thirteen editing paths
across `atsynedit.pas` and `atsynedit_cmd_editing.inc`. The event fires.

**Proposed replacement for line 224:**

> Existing change callbacks are primarily line-level (`OnChangeEx`) or special
> multi-line/column block callbacks (`OnChangeBlock`). `OnChangeDetailed` is declared on
> `TATSynEdit` and is invoked from thirteen editing paths through
> `UpdateCaretsAndMarkersOnEditing`, but it carries only four `TPoint` values and no
> deleted or inserted text, and it is a view-level event on `TATSynEdit` rather than a
> buffer-level event on `TATStrings`, so it does not fire for edits applied directly to a
> shared buffer.

**Proposed replacement for line 1832:** the same correction, in the shorter §25.4 voice.

**Why it matters.** §25.4 patch items 1–2 and the §15.8 gate item at line 523 are justified
by an absence that does not exist. A prototype can report PASS the moment it discovers the
working event, while the two properties §25.2 actually needs — exact deleted and inserted
text, and notification for platform-applied buffer edits — stay unimplemented and
unscheduled. The patch estimate is wrong in both directions.

**Also requested:** re-derive §25.4 items 1–2 and the §15.8 gate item against the corrected
inventory, and record in one line whether the four-point payload plus a pre-read of the
affected range is sufficient (which would shrink the patch) or not.

---

## SCR-2 — §25.4 patch item 4 is priced as a small patch and is not one

**Status: applied 2026-08-25.** Both halves were applied as requested. (a) §25.4 item 4 now carries
its own sizing note citing `atstrings.pas:95-121`, the three render-loop reads, and the silent-
degradation accessors, and **requires a measured memory-per-line and frame-time result against the
§25.14 large-file corpus before the item is planned**; the blanket sizing sentences in §31.3's G0-B
Exit and in §31.14 each now exclude item 4 by name, so neither can be read as covering it.
(b) The same note requires the Code View Adapter to **fail loudly on a fold-client index above 1**
rather than inheriting the silent accessors.

The note states the measurement as a requirement rather than supplying a number: no measurement
has been taken, and writing one into the spec would have manufactured the very false precision the
request objects to.

**Severity:** high for estimation; low for shipping risk, because G0-B gates it.

**Current — spec line 1846 (§25.4):**

> 4. per-View folding/hidden-state storage rather than a two-client cache limit;

covered by the blanket sizing language at lines 3972 and 4116, both of which classify any
remaining ATSynEdit gap as "a small Adapter change, an upstream contribution, or a
maintained patch".

**What the change actually is.** Fold and hidden state live in `TATStringItemEx`, a
bitpacked record inlined into every line item (`atsynedit/atstrings.pas:95-121`), with
exactly two client slots (`FoldFrom_0/_1`, `Hidden_0/_1`). Removing the two-client limit
means either widening a per-line bitpacked record — a memory and cache-locality change on
the hottest structure in the editor — or relocating fold state to per-View side storage and
rewriting three render-loop reads (`atsynedit.pas:2894, 2909, 4629`), carried out of tree
against a package at version 2.27.

**Second defect, independent of sizing.** The accessors degrade silently rather than
failing. `GetLineFoldFrom` returns `0` and `GetLineHidden` returns `false` for a third
client (`atstrings.pas:1046-1062`); `SetLineFoldFrom` and `SetLineHidden` discard the write
with no `else` branch at all (`:1234-1260`); `SetEditorIndex` performs no range check
(`atsynedit.pas:6611-6616`). A partial or regressed patch produces silently unfoldable
views, which §25.14 line 2030 and the §25.17 invariant both rule out.

**Requested.** (a) Exempt item 4 from the "small patch" language at lines 3972 and 4116 and
give it a sizing note citing `atstrings.pas:95-109` and the render-loop reads, with a
measured memory-per-line and frame-time result against the large-file corpus §25.14 already
requires. (b) Require the Code View Adapter to fail loudly on a fold-client index above 1
rather than inheriting the silent accessors.

---

## SCR-3 — the license obligation is assigned to Gate 0 but is not one of its gates

**Status: applied 2026-08-24, commit `215a40c`.** G0-G was added to §31.3 after G0-F and before
the closing "Gate 0 failure is a design signal" paragraph; that paragraph is set-level, so it
still reads correctly for the whole set and G0-F was left exactly as it was. §34.11 and §35.10
now both cite Gate G0-G by letter and both fire it before the first externally distributed
binary, replacing §34.11's weaker "before a large fork is imported" trigger. `docs/README.md`'s
gate index was widened to G0-A…G0-G. The spec spells it "license" throughout, so the gate
heading does too.

**§36.6 was deliberately left alone.** Its list is the first increment's prerequisites, and
`0.1.0.x` is not externally distributed; naming G0-G there would contradict the trigger this
same edit just harmonized. G0-G is owned by §31.18's 1.0 blocker, not by the first increment.

**Still unresolved, still worth a customer answer:** the spec records neither TyControls' nor
ATSynEdit's own license. G0-G requires that they be determined; it does not supply them.

**Severity:** high. It is a stated 1.0 blocker with no gradable exit criterion.

**The gap.** §31.3 decomposes Gate 0 exhaustively into G0-A (lossless formats), G0-B
(ATSynEdit bridge), G0-C (Designer Host), G0-D (TyControls Workbench), G0-E (Language
Worker) and G0-F (process substrate). Each has a Validate clause and an Exit clause. None is
a licensing gate. Yet §35.10 line 5201 states Gate 0 "must generate a complete
license/SPDX/notice manifest, verify compatible combination and distribution obligations for
every delivered binary", and §34.11 line 5056 assigns the per-file manifest to Gate 0 "before
a large fork is imported" — a different trigger. §36.6's first-increment prerequisite list
omits it entirely, and line 4170 makes unmet third-party license obligations a hard 1.0
blocker.

The existing roadmap License gate does not close this: it is scoped to *imported* source, and
`0.1.0.x` imports none. It nonetheless links TyControls, ATSynEdit, BGRABitmap, EncConv and
ATFlatControls under a GPLv2 Core (§34.11 line 5044), and §36.2 line 5223 classifies
TyControls and ATSynEdit as pinned external dependencies rather than imported source. The
first externally distributed binary can therefore ship with no notice file and no
combined-work determination.

**Requested.** Add a seventh lettered gate to §31.3 in the same Validate/Exit shape as its
siblings:

> **G0-G: license and distribution compliance.**
> *Validate:* per-file SPDX for every work imported **or linked** into a delivered binary,
> including TyControls, ATSynEdit, BGRABitmap, EncConv, ATFlatControls and the FPC/LCL
> runtime; the compatibility of each with the GPLv2 Core; and the distribution obligations
> each imposes.
> *Exit:* a generated manifest covering 100% of the files in the delivered binary, a written
> combined-work conclusion per delivered artifact, and a named qualified reviewer's sign-off.

Have §35.10 and §34.11 cite it by letter and converge on the stricter trigger — before the
first externally distributed binary, not before the first large fork.

**Already done in the plan layer, pending this:** the roadmap's License gate section now
covers linked works as well as imported ones, and 0.1.0 plan Task 11 gained a `NOTICE.md`
deliverable and an acceptance item. Those are the `0.1.0.x` slice of the obligation; they do
not substitute for the gate.

**Unresolved and worth a customer answer regardless:** the spec never states TyControls' or
ATSynEdit's own licenses, despite both being mandatory for the very first increment. The
checkouts carry LGPL/modified-LGPL (TyControls) and MPL 2.0 / LGPL (ATSynEdit), but the spec
records neither, and neither appears in the §34.11 licensing decision.

---

## SCR-4 — two governed-looking Profile names sit outside the canonical namespace

**Status: applied 2026-08-25, first option.** The request offered two ways to close the gap. The
first was taken — Shell Profile and Automation Profile were added to the §35.4 table with explicit
scopes — because it is the smaller change and it preserves §35.12's invariant that every Profile
name identifies one explicit scope; the alternative would have renamed §27 concepts that four
separate passages already use. The boundary sentence was extended so the table still polices
itself: Automation Profile is recorded as a specialization of Shell Profile, not a peer authority,
in the same shape as the two Development names. §27.3's `TerminalSession` field is now
`ShellProfileId`, so it no longer resolves to Launch Profile or User Profile by default.

**Recorded so the choice is reviewable:** taking the first option means terminal shell selection is
now *inside* the governed namespace, and a later increment that wants it outside must undo this
rather than merely add to it.

**Severity:** medium. A settings-schema implementer will bind the wrong type.

**The gap.** §35.4 is headed "Canonical Profile namespace", contains exactly seven rows, and
polices its own boundary — it downgrades the two Development names to specializations and
excludes Build Configuration and Toolchain by name. §35.12 raises this to an invariant:
every Profile name identifies one explicit scope. But §27 uses two capitalized Profile names
that are absent from the table:

- line 2948 — "detected and configured Shell Profiles plus a separate Automation Profile"
- line 2925 — `ExecutionTarget` capability list, "Shell profiles"
- line 2676 — "the selected shell profile defines the interpreter and command-mode arguments"
- line 4064 (§31.9) — Slice 5 ships "Terminal profiles"

and the normative `TerminalSession` layout at line 2707 carries a bare `ProfileId` field
whose target type is not in the namespace. Resolved against §35.4, it binds to Launch Profile
or User Profile, and shell selection then inherits §32.14's User Profile import/export and
Temporary Profile semantics, which were never designed for it.

**Requested.** Either add Shell Profile and Automation Profile rows to the §35.4 table with
their explicit scopes — interpreter plus command-mode argument policy for a terminal or
Execution Target; the non-interactive variant used by Task and Debug — or state that terminal
shell selection is deliberately outside the Profile namespace and rename the §27 concepts.
Either way, qualify line 2707's field as `ShellProfileId`.

---

## SCR-5 — Deploy and `tyfpcode-cli` have owning version lines but no owning §31 slice

**Status: applied 2026-08-25, with one correction to the request's own premise.** Deploy went into
§31.9 Slice 5 as asked, cross-referencing §18.10.

The request then says to add `tyfpcode-cli` to "the slice that owns product operations". **No such
slice exists.** §31.5 to §31.11 are Open-Edit-Build-Run, Create-Design-Run, Component Ecosystem,
Professional Code and Workspace, Debug/Test/daily tools, Extension and self-hosting, and 1.0
hardening; product operations is a §32 and §35.5 subject with no §31 slice of its own. Applying the
request literally was therefore impossible.

`tyfpcode-cli` was placed in §31.11 Slice 7, whose stated subject matter already includes
installation, update, rollback, uninstall and schema migration — which is what the headless
commands operate on. The slice opens with "No new large capability platform enters this slice", so
the placement carries an explicit sentence saying why it does not contradict that rule: the CLI is
a headless *surface* over capabilities earlier slices already deliver, not a new capability.

**Worth a customer answer, though nothing waits on it:** the absence of a product-operations slice
in §31 is a real gap, not just a citation error, and this placement works around it rather than
closing it.

**Severity:** medium. Roadmap-side is closed; the spec-side allocation is not.

**The gap.** §18.10 makes Deploy "a first-class capability rather than an opaque debugger
side effect" and §13.3 lists it as a required end-to-end loop; §32.6 defines the headless
command set and §36.2 fixes the executable name `tyfpcode-cli`. Neither appears in any §31
slice — verified absent from §31.5 through §31.11 (spec lines 4026–4080). §31 is the
document's own decomposition of what each slice delivers, and line 4076 forbids a new large
capability platform entering the hardening slice, so a capability with no slice has nowhere
legitimate to be built.

**Already done in the plan layer:** the roadmap now names Deploy in the `0.1.6.x` row and
`tyfpcode-cli` in the `0.5.0.x` row, each with a gate cell. That gives both an owning
version line, which is what the roadmap completion rule tests against.

**Requested.** Add a Deploy clause to the §31 slice that owns the daily engineering loop
(§31.9, Slice 5) and a `tyfpcode-cli` clause to the slice that owns product operations, so
the two documents agree on which slice builds each. This is bookkeeping, not a design
decision — but §36.1 scopes §36's authority to delivery *order* only, so it cannot supply
the missing slice allocation on its own.

---

## SCR-6 — §36.7 says what advances `Patch` but never what may not

**Status: applied 2026-10-27, commit `df48040`.** From the 2026-10-27 takeover.

The inherited line spent 387 `Patch` increments after the retracted `1.0.0`, and 108 of
the 411 progress records state that production was untouched in that row. The last thirty
or so added terminal-link assertions to `tests/core/test_termlinks.pas` while
`src/term/tyfpcode.term.links.pas` stayed byte-identical. None of that broke the stated
policy, because the policy never said it was forbidden.

**Current text**, §36.7 and the matching bullet in `VERSIONING.md`:

> - Ordinary features, compatible improvements, and fixes increase `Patch`.

**Requested.** Add one bullet after it in both documents:

> - A round that changes no product code does not increase `Patch`. Adding only tests,
>   documents, or build tooling leaves the line where it is and is carried by `Build`
>   alone.

This is mechanically checkable, and the Stage 1 gate checks it. It is the one rule that
would have made the shape of the inherited month visible while it was happening.

---

## SCR-7 — tooling platform timing, and dynamic-package readiness as a requirement

**Status: applied 2026-10-27, commit `df48040`.** From the 2026-10-27 takeover. Two unrelated sentences in one
request because both are one-line consequences of the same customer decisions.

**7a — developer tooling crosses platforms before the product does.**
§31.11 places "at least Windows x86-64 and one Unix-like Tier-1 platform" in the 1.0
hardening slice. The customer accepted a Windows-only *product* for the first public
release but requires three platforms at 1.0. Between those two points contributors
arrive, and all 416 tooling files are Windows PowerShell, so a contributor on Linux
cannot run the build — which is exactly the group best placed to help with the port.

**Requested.** Add to §31.11, before the "Hardening may cut or defer" paragraph:

> The developer tooling — build, test, dependency bootstrap, and gate — is cross-platform
> by the first externally distributed release, ahead of the product itself. Contributors
> arrive while the product is still single-platform, and the people best placed to help
> with the port are the ones who cannot otherwise run the build.

**7b — the package-host contract becomes a requirement, not a note.**
§7.3 records a real probe (`Dynamic packages not supported for target OS`) and concludes
that static Designer Host rebuilding is the feasible design today. The customer expects
`getlazarus.org/dynamic` — currently a GitLab fork branch of FPC and Lazarus, with no
upstream-merge claim on its own page — to reach FPC. Preparing for it costs nothing now
and is expensive to retrofit.

**Current text**, §7.3 final bullet:

> - Consequently, static Designer Host rebuilding is the current feasible design; a future
>   FPC runtime-package implementation can be adopted behind the same package-host
>   contract if it becomes production ready.

**Requested.** Replace with:

> - Consequently, static Designer Host rebuilding is the current feasible design. Package
>   activation is therefore required to sit behind one package-host contract, with no
>   caller aware of which implementation is active, so that a future FPC runtime-package
>   implementation can be adopted without changing any caller. Readiness for that adoption
>   is a design requirement, not a possibility noted in passing.

---

## Not requested, recorded for completeness

The review also raised, and the refutation pass dismissed, alleged defects in platform-Undo
ownership, the §16 kernel shape, the TyRemote rendering backend, the §25.15/§25.17 invariant
pair, §36.5-versus-§36.8 ordering, the 0.9.0.x Minor bump, missing-component behaviour, and
TyControls/ATSynEdit patch governance. In each case the documents already answer the
objection, usually in §35 or §36. They are listed here so the same ground is not re-covered.

---

## SCR-8 — `Build` is cut, not counted, and the project file owns the version

**Status: applied 2026-11-05.** The customer required that the project open and compile in
Lazarus with no custom script and that the version number live in the `.lpi`, and approved
recording an IDE build as Build `0`, with a number assigned only when an artifact is cut.

A per-compile counter cannot survive that requirement. It needs a script before every compile, and
it is what made a generated include mandatory, which is half of why a fresh clone could not build.
The alternative, the IDE's own auto-increment, rewrites a tracked `.lpi` on every compile.

**Current text**, §36.7 and `VERSIONING.md`:

> - `Build` is the monotonically increasing compile count for the current
>   `Major.Minor.Patch` line. A build identity is allocated before compilation, so a failed
>   attempt is not silently reused.
> - Changing Major, Minor, or Patch resets Build to `0`; the first produced binary on that line
>   is normally Build `1`.

> Local builds may maintain a checkout-local counter, while official builds use a persistent
> release counter. Every binary also records its Git revision and dependency fingerprints so
> equal local Build fields cannot be mistaken for identical Artifacts.

**Requested.**

> - The four fields are declared in the Lazarus project files, which are their only source.
> - `Build` identifies a cut Artifact. It is raised in the project files when an Artifact is cut
>   and is `0` until then; compiling does not change it, and an ordinary development build
>   therefore reports Build `0`.
> - Changing Major, Minor, or Patch resets Build to `0`.

> Release tooling records the Git revision and dependency fingerprints in every binary it
> produces. A build made directly in the IDE reports them as `unknown`, so it cannot be mistaken
> for a cut Artifact.

The `Patch` rule from SCR-6 is unchanged except that "carried by `Build` alone" becomes "leaves the
version where it is".

---

## SCR-11 — the workbench follows VS Code, with project groups and the designer

**Status: applied 2026-11-06.** The customer approved the design on 2026-11-06. On 2026-11-06 the customer rejected the running window and directed that
the workbench be laid out like VS Code, keeping project groups (Delphi) and the form designer (Lazarus),
with tool windows on the left and in the panel by default and movable to the right. The decisions are in
[`2026-11-06-tyfpcode-workbench-shell-design.md`](../specs/2026-11-06-tyfpcode-workbench-shell-design.md);
approving that design applies this request.

**Current text**, §24.1:

> The Workbench is a professional hybrid rather than either a classic RAD desktop copied unchanged or a VS
> Code shell with a form designer attached.

> The default preserves the discoverability and spatial stability of a desktop IDE while adding complete
> docking, multi-window document groups, contextual work modes, and a unified Command Center. A Ribbon is
> available as a possible optional layout/contribution but is not the default; the default uses a compact
> menu, Command Center, and one-row Context Bar to preserve vertical space for code and designers.

**Requested.**

> The Workbench takes VS Code's layout and conventions, which most of its users already know, and adds
> what Pascal developers rely on and VS Code lacks: project groups as in Delphi's Project Manager, and the
> form designer as one Module tab with Code, Design and LFM views. It is not a VS Code clone: Lazarus
> behaviour wins where the two differ on Pascal work, such as F12 between code and form.

> The default uses a title bar with menu and Command Center, an Activity Bar, a side bar, a tabbed editor
> area, a panel and a status bar. A Ribbon is available as a possible optional layout/contribution but is
> not the default.

**Current text**, §24.2: the diagram's second row, `Context Bar`, and the `Context Sidebar` column.

**Requested.** The diagram in the design's "The layout" section replaces §24.2's. The right side bar
starts empty and receives views the user moves there or a work mode reveals; Design mode reveals
Components and Object Inspector there.

**Current text**, §24.8, second paragraph:

> The right Context Sidebar initially hosts Object Inspector, Component Palette, Structure,
> Properties/Events, and contextual help/diagnostics.

**Requested.**

> The right side bar starts empty. Design mode reveals Object Inspector, Component Palette and Structure
> there, and the user may move any side view to either side.

**Current text**, §24.9, second paragraph:

> The Context Bar always exposes the effective Startup Project, Configuration, Target, Toolchain, and
> Launch Profile in compact selectors.

**Requested.**

> The status bar always shows the effective Startup Project, Configuration, Target, Toolchain and Launch
> Profile, as items that open the Command Center to change them.

**Current text**, line 3772 in §30:

> Context Bar continuously exposes effective Startup Project, Configuration, Target, Toolchain, and Launch
> Profile.

**Requested.** "Context Bar" becomes "The status bar"; the rest of the sentence stands.

Two sentences the request did not quote changed with it, because they name the Context Bar: in §24.2,
"The Context Bar presents execution context and high-frequency commands" became "The status bar presents
execution context; high-frequency commands are in the menu and the Command Center", and §24.9's heading
lost "Context Bar". No other mention of the Context Bar remains in the spec.

The rest of §24.8 and §24.9, and all of §24.3 to §24.7 and §24.10, stand: the four surface kinds, the logical layout
graph, work modes, preview tabs and RAD Modules are what the design builds on.

## SCR-12 — settings, project options and the flows are dialogs

**Status: applied 2026-12-24.** During the window check of 0.9.423.0 the customer asked why settings and new items
open in tabs when nobody had ruled dialogs out, and on being shown the two passages below decided: Settings,
Project Options, New Project or Item, Export as Lazarus Template and Deploy all become dialogs.

**Current text**, §24.3:

> 1. **Document View:** code, designer, LFM, Diff/Merge, settings, project configuration, package manifest, and
> other content with navigation, version, or editing semantics.

> 4. **Flow:** project creation, dependency installation, deploy, credentials, or hazardous-operation
> confirmation. Multi-step/recoverable flows prefer a Document page; modal dialogs are reserved for short
> decisions that must block continuation.

and §24.11:

> Settings use a searchable Document View rather than a deeply nested modal tree.

> Keybindings use a Document View showing Command, key sequence, `when` expression, source, conflict, and
> override order. Toolchains, project/build configuration, package manifests, and Launch Profiles use the same
> provider-aware configuration-editor pattern rather than unrelated modal implementations.

**Requested.** Settings and project configuration leave the list of Document Views and join the Flows, and a Flow
is a dialog instead of a Document page. Its members that are not built yet, such as installing a dependency, follow
the same rule until the customer says otherwise.
Settings are one searchable dialog whose changes act at once and are taken back by Cancel, and Keybindings are one
of its pages. The rest of both sections stands, the search and the shared pattern for editors of configuration
included.

This also replaces two rows of the workbench shell design's table of views (New Item and Deploy as tabs) and its
"Settings, Keybindings" tab kind.
