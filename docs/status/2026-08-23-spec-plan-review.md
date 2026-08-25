# Spec and plan review — 2026-08-23

Review of `docs/superpowers/specs/2026-08-21-tyfpcode-product-design.md`, the delivery
roadmap, and the 0.1.0 plan, for the engineer continuing the work.

Method: six independent review lenses (internal consistency, feasibility, spec-to-plan
traceability, task-level defects, roadmap realism, requirements quality), then an
adversarial refutation pass in which each finding's cited lines were reopened and checked
against nearby qualifiers and against the §35/§36 reconciliation sections. **Eighteen of
thirty-one candidate defects were refuted by text the reviewers had not read closely
enough** — that ratio is itself evidence of an unusually well-reconciled document set.
Only survivors are listed.

Findings 1, 3, 4, 6, 7 and 8 were additionally re-verified by hand against the repository
and the pinned ATSynEdit checkout before this file was written.

Path aliases: **SPEC** = the product-design spec, **ROADMAP** = the versioned delivery
roadmap, **PLAN** = the 0.1.0 usable-editor plan, **WT** = this worktree.

Counts: 2 blocking, 7 high, 4 medium.

> **Status, 2026-08-23:** findings 1–7 and 10 have been applied to the plan and the
> roadmap. Findings 8, 9, 12 and 13 require spec edits and are held for customer approval;
> finding 11 is applied in the roadmap, but its missing §31 slice allocation is held too —
> see `spec-change-requests.md` (SCR-1..SCR-5). **Line numbers cited below refer to the documents as they
> were before those fixes**; the roadmap in particular renumbered `0.1.1.x`–`0.1.5.x` to
> make room for a Golden Journey 1 row. Do not use these citations to navigate the current
> documents.

---

## Tier 1 — fix before Task 8 is executed (cheapest now, most expensive later)

### 1. BLOCKING — Tasks 8/9/10 declare no project files, so new units and tests cannot be registered or found

**What is wrong.** `tests/tyfpcode.tests.lpr` is the only registration point for test suites (each suite self-registers in its own `initialization`), and `OtherUnitFiles` in `tests/tyfpcode.tests.lpi` / `app/tyfpcode.lpi` is the only search-path mechanism. Neither file appears in the Files list or `git add` list of Tasks 8, 9, 10 or 11. Grepping the whole plan for `.lpi`/`.lpr` returns hits only at PLAN:37 (structure table), :229/:232 (scripts), :245 (Task 4 creates the app project), :294/:347 (Task 5 creates the tests project) — nothing after Task 5.

**Citation.** PLAN:455, :517 (Task 8 Files / git add), :524, :557 (Task 9), :564, :587 (Task 10), :595 (Task 11) — none names a project file. Against `WT\tests\tyfpcode.tests.lpr:5-13` (`uses ... test_document, test_editor_binding, test_toolchain, test_diagnostics;`), `WT\tests\tyfpcode.tests.lpi:54` `<OtherUnitFiles Value="core;../src/core;../src/build;../src/ui"/>` (no `../src/run` for Task 8, no `../src/app` for Task 9, no path for the `tests/integration` directory Task 8 commits), and `WT\app\tyfpcode.lpi:49` `<OtherUnitFiles Value="ui;../src/core;../src/ui;../build/generated"/>` (no `../src/build`, `../src/run`, `../src/app`, all reached through the Task 9 controller).

**Consequence.** RED fails for the wrong reason (unit-not-found, not missing implementation), and GREEN requires edits no step authorizes. Following the `git add` lists literally commits new test units while leaving the registration edits unstaged — HEAD then contains suites that never link and never run, and `tools/test.ps1` reports green while executing zero new cases. That false green survives into Task 11's "all tests pass" smoke assertion (PLAN:601). Mitigating fact: Tasks 5-7 had the same omission and the implementers committed the project-file edits anyway (`git log --name-only -- tests/tyfpcode.tests.lpr tests/tyfpcode.tests.lpi` → 5ddacce, cf20ec2, 0589abf, a16bf60), so the failure is probable rather than certain.

**Resolution.** Add `tests/tyfpcode.tests.lpr` and `tests/tyfpcode.tests.lpi` to the Files and git-add lists of Tasks 8, 9, 10; add `app/tyfpcode.lpi` to Tasks 9 and 10. State the required additions explicitly: tests `OtherUnitFiles` += `../src/run;../src/app;integration`; app `OtherUnitFiles` += `../src/build;../src/run;../src/app`. Add a one-line GREEN check to Task 8 Step 4 asserting the reported test count rose, so an unregistered unit cannot pass as green.

---

### 2. BLOCKING — Task 8's bounded-output and Stop tests have no child process capable of exhibiting the behaviour

**What is wrong.** Step 1 requires tests for "bounded stdout/stderr, prompt `Poll`, observed Stop" and Step 3 fixes the numbers (64 KiB per stream per Poll; "remains non-idle until exit is observed"). The only declared fixtures are `hello.lpr` (prints one line, exits immediately) and `broken.lpr` (never compiles). `TProcessSession` as declared takes only a `TProcessSpec` — no injectable reader seam that would let the 64 KiB bound be exercised without a real child.

**Citation.** PLAN:489-491 ("`hello.lpr` prints `TYFPCODE_HELLO` and exits zero. `broken.lpr` omits `begin`."), :455 (Files list — no other executable fixture), :510 ("reads at most 64 KiB per stream per Poll ... remains non-idle until exit is observed"), :471-480 (`TProcessSession` declaration). Task 10 inherits the same hole: PLAN:591 expects the manual journey to "run a loop, Stop, observe termination without UI freeze" while PLAN:564's Files list is only "Modify controller, main form, controller tests". The only existing self-spawn harness is undeclared and hostile: `WT\tests\tyfpcode.tests.lpr:49-56` and :91-92 intercept any re-spawn of the test binary with exactly one argument while `TYFPCODE_FAKE_FPC_LOG` is set — which `WT\tests\core\test_toolchain.pas:147` sets during the suite (captured at :132, restored at :158, so the collision is conditional, not permanent).

**Consequence.** The implementer either writes assertions that never cross 64 KiB and never observe a real termination — an unobservable GREEN for the plan's headline non-blocking guarantee — or invents an undeclared third fixture that must first be compiled by a real FPC, silently coupling unit-level process tests to the toolchain and to the fake-FPC hijack.

**Resolution.** Declare the harness in Task 8 Files: `tests/fixtures/spew/spew.lpr` (emits >64 KiB on both streams, exits) and `tests/fixtures/loop/loop.lpr` (runs until terminated); or add an explicit second self-execution mode in `tests/tyfpcode.tests.lpr` gated on a distinct variable *and* argument shape that cannot collide with `TYFPCODE_FAKE_FPC_LOG` + `ParamCount=1`. Name in Step 1 which fixture each of the bounded / prompt-Poll / observed-Stop assertions uses, and add the loop fixture to Task 10's Files.

---

### 3. HIGH — Roadmap row `0.1.0.x` claims "bounded cancellation" as its gate evidence; the plan it points to specifies an unbounded wait

**What is wrong.** The gate cell asserts evidence the referenced plan does not produce. Grepping PLAN for `timeout|deadline|bounded` returns four hits — :23 (build output), :441 (five-second toolchain probe), :491 (stdout/stderr), :546 (raw output). None bounds Stop. The only Stop specification and the only Stop assertion both say "remains non-idle until exit is observed", with no deadline and no escalation.

**Citation.** ROADMAP:42 (row gate "local process/cancellation proof") and :65 ("It proves nonblocking FPC/program execution and **bounded cancellation** on Windows") against PLAN:510 and PLAN:570/:580. Spec makes tree termination part of Stop, not a later feature: SPEC:838 (§18.9 "Stop requests graceful termination first and then applies the configured process-tree termination policy"), SPEC:860 (§18.13 "terminates the verified process tree after policy timeout"), SPEC:4324 (§32.8 "bounded graceful deadlines"). The tree is not hypothetical: `C:\lazarus\fpc\3.2.2\bin\x86_64-win64\` contains both `fpc.exe` (a driver) and `ppcx64.exe` (the real compiler it spawns), and PLAN:437 points the plan at `fpc.exe`.

**Consequence.** Stop during a Build kills `fpc.exe` while `ppcx64.exe` keeps writing into the `-FU` unit-output directory (PLAN:506); the next Build starts against a directory an orphan is still mutating. PLAN:570 codifies the unbounded wait as expected behaviour, so no test will ever fail. Note the deferral itself is *not* silent — PLAN:510 says "full process-tree escalation remains a later G0-F increment" and ROADMAP:47 gates `0.1.5.x` on "Process-tree, PTY, repository, and external-write tests" — so this is a false gate claim plus an orphan-grandchild bug, not an unowned capability.

**Resolution.** Pick one. **Narrow:** change ROADMAP:65 to state what the plan implements (nonblocking execution and direct-child termination), and add orphan/child termination to PLAN:26's deliberate-exclusion list. **Widen:** add a Stop deadline to PLAN:510/:580 (request termination, then after N seconds terminate the verified tree via a Windows Job Object) and add the corresponding failing test — a fixture that spawns a child outliving its parent.

---

### 4. HIGH — Output/Problems are rendered with ATSynEdit, widening a Global Constraint the spec states with an explicit "only"

**What is wrong.** The roadmap's Global Constraint scopes ATSynEdit to Code Views. The plan restates it with the Output surface added, with no Decision Record. The spec is stricter still and uses the word *only*, and separately assigns Output/Problems presentation to TyControls. The widening is already materialized in code.

**Citation.** ROADMAP:17 "Visible Workbench UI uses TyControls; Code Views use ATSynEdit." vs PLAN:16 "Visible product UI uses TyControls; the Code **and Output** text surfaces use ATSynEdit." and PLAN:280 (bottom Output/Problems host with a second `TATSynEdit`). Against SPEC:1729 (§24.12) "ATSynEdit is hosted **only** by Code Document Views and does not participate in docking, window identity, or persistence."; SPEC:615 (§16.8) "TyControls is selected and used normally to render Workbench presentations for commands, context, the Operation Center, **Output, Problems**, and notifications."; SPEC:1603 (§24.3) classifies Output/Problems as Tool Views, not Document Views. Already built: `WT\app\ui\tyfpcode.mainform.pas:32` `FOutputEditor: TATSynEdit;` constructed at :94-101. §36.3's first-increment permissions cover *omissions* only and license nothing here.

**Consequence.** The Output surface inherits editor semantics in a place the spec reserved for a TyControls presentation. §24.12's boundary sentence exists so ATSynEdit stays out of the docking/window-identity/persistence graph that G0-D will build at `0.1.4.x`; every Output feature added before then compounds the retrofit.

**Resolution.** Decide and record. If ATSynEdit-for-Output is intended, add it to ROADMAP:17's Global Constraints with a Decision Record reconciling SPEC:1729 and SPEC:615. Otherwise change PLAN:16 and PLAN:280 to a TyControls output surface now, while it is ~40 lines in one file (`mainform.pas:32`, :94-101) rather than a docking-era migration.

---

### 5. MEDIUM — Task 8's implementation sketch contradicts the record it declares 20 lines earlier and writes past the end of an empty dynamic array

**What is wrong.** `TBuildPlan` is declared with a `ProcessSpec` field and no `Arguments` member; the sketch assigns to `Result.Arguments[0..3]` on the value returned by `TDirectFpcBuildPlanner.Plan`. `Arguments` is a dynamic array and no `SetLength` appears anywhere in Task 8. A stray bare `-B` line sits above the assignment that sets the same flag.

**Citation.** PLAN:481-486 (`TBuildPlan = record / ProcessSpec: TProcessSpec; / ArtifactPath: string; / UnitOutputPath: string; / DisplayCommand: string; / end;`), PLAN:464 (`Arguments: array of string;`), PLAN:457 (`Plan` signature), PLAN:502-508 (the sketch). Precedent that abbreviated plan type blocks are copied literally: PLAN:403-409 vs `WT\src\core\tyfpcode.core.toolchain.pas:10-18`, reproduced field-for-field. Mitigation: the block is fenced ```` ```text ```` (PLAN:502), not ```` ```pascal ```` like the type block at :460, so it reads as illustrative.

**Consequence.** Copied verbatim it does not compile; corrected to `Result.ProcessSpec.Arguments[i]` it compiles and writes four strings past the end of a zero-length dynamic array — outside `{$R+}` that is silent heap corruption surfacing as intermittent failures in exactly the process tests Task 8 exists to make trustworthy.

**Resolution.** Replace PLAN:502-508 with a ```` ```pascal ```` block: `SetLength(Result.ProcessSpec.Arguments, 4);` then `Result.ProcessSpec.Arguments[0] := '-B';` etc. Delete the stray bare `-B` at PLAN:503.

---

### 6. MEDIUM — `TYFPCODE_TEST_FPC` is a name no declared code reads

**What is wrong.** Task 8 Step 4 exports `TYFPCODE_TEST_FPC`; the shipped locator reads `TYFPCODE_FPC`, which is the name Task 7 Step 4 used. A repo-wide grep finds `TYFPCODE_TEST_FPC` only in the plan and the copied task brief.

**Citation.** PLAN:515 (`$env:TYFPCODE_TEST_FPC=...`) vs PLAN:446 (`$env:TYFPCODE_FPC=...`); `WT\src\core\tyfpcode.core.toolchain.pas:254` `Candidate := GetEnvironmentVariable('TYFPCODE_FPC');`; the only other occurrence is `WT\.superpowers\sdd\2026-08-22-tyfpcode-0.1.0-usable-editor\task-8-brief.md:63`.

**Consequence.** Task 8 Step 4's GREEN (PLAN:520 — "hello emits TYFPCODE_HELLO; broken source yields a locatable fatal/error") is not produced by the command preceding it: the integration tests find no compiler through the variable that was set, so they fail environmentally or skip and report green.

**Resolution.** Use `TYFPCODE_FPC` at PLAN:515 (or name the unit that reads the `_TEST_` variant). Note that `WT\tests\core\test_toolchain.pas:132/:158` saves and restores `TYFPCODE_FPC` per case, so an integration test must not read it while a toolchain case is running. (Earlier drafts also claimed `tools/test.ps1` cannot carry `-Fpc` into the run — that is wrong; environment variables propagate to the child, and the plan already uses that channel at :446-447 and :515-516.)

---

### 7. MEDIUM — The Build command in 0.1.0 is actually a Rebuild, and no row owns the difference

**What is wrong.** `TDirectFpcBuildPlanner.Plan` takes no intent parameter and emits `-B` unconditionally, so every user-triggered Build is a full recompile. The spec defines Build and Rebuild as distinct intents and makes intent a Build Request field.

**Citation.** PLAN:503-507 (`Result.Arguments[0] := '-B';`, unconditional), PLAN:457 (no intent parameter), PLAN:526 (controller exposes only `Build`). Against SPEC:803 (§18.5) "Build means incremental compilation. Rebuild applies the provider's full-recompile semantics..." and SPEC:775 (§18.2) "A Build Request specifies roots, one or more Build Contexts, **Build/Rebuild/Clean/Check intent**, ...". `grep -ni rebuild` over both plan files returns zero hits. ROADMAP:44 (`0.1.2.x`, "build with lazbuild") is where the semantics silently flip to incremental. §36 authorizes omitting capabilities, not redefining an approved term.

**Consequence.** The same button means Rebuild in `0.1.0.x` and incremental Build in `0.1.2.x`, with no Decision Record and no owning row. `-B` also maximizes compile duration, widening the window in which finding #3's orphaned `ppcx64.exe` is live.

**Resolution.** Give `Plan` a Build/Rebuild intent argument in Task 8, emit `-B` only for Rebuild, and assert the argument vectors differ. If Rebuild-only is deliberate for a single file with no dependency graph (defensible), say so at PLAN:26 and name "incremental Build vs. Rebuild intent" in ROADMAP:44's outcome cell.

---

## Tier 2 — spec facts and scoping that will misprice the next increment

### 8. HIGH — §7's "verified local technical facts" contains a false claim about ATSynEdit, and two work items are scoped against it

**What is wrong.** The spec states twice that `OnChangeDetailed` is declared but never invoked. At the exact pinned commit it fires from 13 editing paths. The real gap is different and stated nowhere: the callback carries four `TPoint`s and no deleted/inserted text, and it hangs off `TATSynEdit` (the view) rather than `TATStrings` (the buffer the Document Platform owns per §25.2), so it does not fire for edits the platform applies to a shared buffer.

**Citation.** SPEC:219 pins `f7d0a98f1c21dbb06b132171cf760db9995028f1`; SPEC:224 "`OnChangeDetailed` is declared on `TATSynEdit` but no invocation was found in the inspected source."; SPEC:1832 repeats it inside the §25.4 patch list. Code at that exact commit (`git log -1` in `D:\Projects\atSynedit` confirms it): `atsynedit/atsynedit_carets.inc:1279` declares `TATSynEdit.UpdateCaretsAndMarkersOnEditing` and :1295-1296 fires `FOnChangeDetailed`; the include is compiled at `atsynedit/atsynedit.pas:11946`; 13 callers — `atsynedit.pas:9436` plus `atsynedit_cmd_editing.inc:143, 194, 406, 512, 591, 686, 743, 841, 1033, 1133, 1503, 1572`. The real gap: `atsynedit.pas:479` `TATSynEditChangeDetailedEvent = procedure(Sender: TObject; APos, APosEnd, AShift, APosAfter: TPoint) of object;` (no text payload) and `atsynedit.pas:2036` (property on the view); `TATStrings.DoEventChange` at `atstrings.pas:3036-3056` fires only `OnChangeEx`/`OnChangeEx2`. `grep -rn OnChangeDetailed docs/superpowers/` returns only :224, :1832, :1838 — nothing in §35/§36 revisits it. Related and true: all four `TATStrings` listener slots (`atstrings.pas:475-478`) are single-cast `of object` properties, so the Document Platform consumes one of two general slots — which is what makes multicast (§25.4 item 1) load-bearing.

**Consequence.** §25.4 item 2 and the §15.8 gate item at SPEC:523 are justified by an absence that does not exist. A prototype can report PASS the moment it discovers the working event, while the two properties §25.2 actually requires — exact deleted/inserted text, and notification for platform-applied buffer edits — remain unimplemented and unscheduled. The ATSynEdit patch estimate is wrong in both directions.

**Resolution.** Correct SPEC:224 and :1832 to state what is true at `f7d0a98`: the event exists and fires from 13 editing paths, but carries no text payload and is view-scoped rather than buffer-scoped. Re-derive §25.4 items 1-2 and the §15.8 gate item against the corrected inventory, and record in one line whether the four-point payload plus a pre-read of the affected range suffices (shrinking the patch) or not (citing `atsynedit.pas:479`). *(Do not repeat the earlier draft's claim that SPEC:1828 under-counts the `TATStrings` slots — `OnChangeLog` at `atstrings.pas:175`/:3031 is a line-touch log event, not an ordinary change listener, so :1828 is defensible.)*

### 9. HIGH — §25.4 patch item 4 (per-View fold storage) is filed under "small patch" but touches ATSynEdit's hottest inlined data structure, and the underlying accessors degrade silently

**What is wrong.** Two separate defects. (a) Sizing: patch item 4 is covered by blanket language calling every ATSynEdit gap "a small Adapter change, an upstream contribution, or a maintained patch". The actual change is either widening a bitpacked record inlined into every line item or relocating fold state to per-View side storage plus rewriting three render-loop reads, carried out of tree against a package at version 2.27. (b) Guard rail: the accessors do not raise on a third client — they return "not folded" on read and discard on write, and `SetEditorIndex` performs no range check. Nothing surfaces the degraded state.

**Citation.** SPEC:1846 (patch item 4), :1857/:1867 (§25.5 any number of Views; two-client limit is not a product limit), :2050 (§25.16 split and multiple Views in the first delivery), :2030 (§25.14 "The active level and reason are visible in the status area"), :2069 (§25.17 invariant), :3972 and :4116 (the "small patch" language). Code at `f7d0a98`: storage `atsynedit/atstrings.pas:95-109` (`TATStringItemEx` bitpacked, `FoldFrom_0/_1`, `Hidden_0/_1`) inlined at :111-121; silent read fallbacks `GetLineFoldFrom` :1046-1053 (`else Result:= 0;` at :1051) and `GetLineHidden` :1055-1062 (`else Result:= false;` at :1060); silent write loss `SetLineFoldFrom` :1234-1245 and `SetLineHidden` :1251-1260 (no `else` branch at all); no index validation `atsynedit/atsynedit.pas:6611-6616`; hot-path reads `atsynedit.pas:2894, 2909, 4629`.

**Consequence.** The user-facing scenario is mostly guarded — SPEC:3970 makes "more than two Views over one Document" a G0-B exit criterion and SPEC:3998 forbids committing a downstream slice before its gate passes — so this is not a shipping bug in waiting. What is unguarded is the estimate and the failure mode: the largest ATSynEdit change in the queue is priced as trivial, and any regression or partial patch degrades to silently-unfoldable views instead of failing loudly, which is precisely what :2030 and :2069 rule out.

**Resolution.** (1) Reclassify item 4 out of the "small patch" language at SPEC:3972/:4116 and give it a sizing note citing `atstrings.pas:95-109` and the render-loop reads, with a measured memory-per-line and frame-time result against the large-file corpus §25.14 already requires. (2) Require the Code View Adapter to fail loudly on a fold-client index above 1 rather than inheriting the silent accessors.

---

## Tier 3 — roadmap/spec allocation gaps (cheap paper fixes now, unreachable 1.0 later)

### 10. HIGH — Golden Journey 1 (first launch, Start Center, Toolchain onboarding) has no delivery slot before the hardening line

**What is wrong.** §30.2 is one of the nine Golden Journeys designated the professional release suite, and §31.5 places it in the *first* slice. Grepping ROADMAP: "Start Center" → zero hits in the whole file; "Toolchain" → exactly one hit, line 57 (`0.5.0.x`, side-by-side management, not first existence). None of the six capability-health states appears in any milestone row.

**Citation.** SPEC:3691 (§30.2 title "first launch and Toolchain onboarding"), :3697-3704 (capability-health states), :3706 ("A user can open, read, and edit Pascal without a working compiler. Build, Designer, Debug, Test... independently explain why they are unavailable"), :3708, :4028 (§31.5 "the first dogfoodable TyFPCode delivers a minimal TyControls Workbench, **Start Center and Toolchain discovery**..."), :4138 (§31.16 release suite). §36 does not rescue it: SPEC:5217 limits §36 to delivery order "without changing the approved capability architecture or professional 1.0 scope", and §36.3's omission list (SPEC:5229) does not include Start Center or Toolchain onboarding. Downstream risk verified: PLAN:403-409's `TFpcToolchain` carries `Executable`, `Version`, `TargetCpu`, `TargetOs` — no stable ID, no fingerprint — against SPEC:4223 (§32.2) "A Workspace explicitly binds a Toolchain ID or an explicit resolution policy... Installing or updating one creates a new identity when its effective fingerprint changes; it does not mutate the meaning of another ID or silently change a Workspace binding."

**Consequence.** ROADMAP:108's regression rule ("A roadmap row is complete only when its named journey works in the built TyFPCode application and earlier journeys still pass") never begins protecting first-launch or degraded-capability explanation. The only rows formally covering Journey 1 are `0.9.0.x` and `1.0.0.0` — the hardening line, where SPEC:4076 bars new capability work, so it cannot legitimately be *built* there. Meanwhile every intervening row hard-wires its own ad-hoc compiler resolution and `0.5.0.x` must retrofit stable Toolchain IDs under every shipped Build/Language/Debug/Test surface.

**Resolution.** Add a row (or fold into `0.1.1.x`/`0.1.2.x`) whose named journey is Golden Journey 1: Start Center, background discovery with the six capability-health states, Toolchain Registry with stable ID and fingerprint, Workspace default binding. Retitle ROADMAP:57 to what actually remains there (install/update/rollback/portable/User Profiles). Add a Golden-Journey-to-row column so all nine journeys of SPEC:4138 are visibly allocated. Partial mitigation to acknowledge: ROADMAP:43 delivers recent files/session restore and PLAN:398 delivers `TFpcToolchainLocator.Find`, so the primitives exist — what is unallocated is the surface, the health states, and the Registry identity model.

### 11. HIGH — Creation (Templates), Documentation/F1/API Explorer, Deploy, and `tyfpcode-cli` are named in no roadmap row

**What is wrong.** Grepping the entire 108-line roadmap for `template|deploy|documentation|cli` returns **zero hits**. Two of the four are outright translation losses from §31's slices; two are unassigned in the spec's own sequencing as well.

**Citation.** Templates: SPEC:4046 (§31.6, Slice 2) "Deliver TyControls Application and `TTyForm` Item Templates, Designer Host Session, real LFM streaming..." → ROADMAP:48 (`0.2.0.x`) says only "Open a real `TTyForm` in an isolated Designer Host". Golden Journey 4 (SPEC:3758) begins "Create Project → choose TyControls Application" — no row delivers the creation half. Documentation: SPEC:4058 (§31.8, Slice 4) "initial Documentation/F1/API Explorer, Project/Item Templates and Snippets" → ROADMAP:46 lists none of it; initial delivery list at SPEC:3330-3337. Deploy: SPEC:842 (§18.10 "Deploy is a first-class capability rather than an opaque debugger side effect"), SPEC:378 (§13.3 required loop 4) — absent from ROADMAP *and* from §31.5-§31.12. Headless: SPEC:4289-4296 (§32.6 command set), SPEC:4461 (§32.19 invariant), SPEC:5221 (§36.2 "Executables use `tyfpcode` and `tyfpcode-cli`") — likewise absent from both. The catch-all is closed: SPEC:4076 "No new large capability platform enters this slice"; SPEC:4184 "No large platform enters 1.0 hardening"; ROADMAP:108 makes the named journey the acceptance test, so an unnamed capability cannot be smuggled into a row and still be verified.

**Consequence.** Each row can be signed off complete with none of the four implemented, and `1.0.0.0` ("All approved requirements and release-blocking gates pass") then becomes unreachable because four families must be invented during a line that forbids new platforms. Concretely, `0.2.x` cannot demonstrate Golden Journey 4 at all — there is no way to create the TyControls application the journey starts from — and §31.18's release-gate list (SPEC:4170) requires "user-visible documentation" with no row that builds the Documentation Platform.

**Resolution.** Name the owners: extend ROADMAP:48 to "create a TyControls application from a template and open its `TTyForm`" (or add a `0.1.6.x` row for Templates/Generation Plan); add "Documentation/F1/API Explorer" to ROADMAP:46 or a new row; add a Deploy clause to ROADMAP:47 or :57 **and** to a §31 slice, since Deploy has no home in either document; add `tyfpcode-cli` to ROADMAP:57's outcome and to a §31 slice. Each needs a gate cell — Generation Plan staging/rollback tests, Symbol-ID resolution tests, deploy-provider tests, headless-contract tests.

### 12. HIGH — The license/compliance obligation is assigned to "Gate 0" but is the only Gate 0 obligation with no lettered subsection, no Validate/Exit pair, and no owner

**What is wrong.** §31.3 decomposes Gate 0 exhaustively into G0-A through G0-F; none is a licensing gate. Two other sections nonetheless assign the per-file manifest and qualified release-compliance review *to Gate 0*, with two different trigger conditions, and §36.6's first-increment prerequisite list omits it.

**Citation.** SPEC:3958-3998 (§31.3, exactly G0-A lossless formats, G0-B ATSynEdit bridge, G0-C Designer Host, G0-D TyControls Workbench, G0-E Language Worker, G0-F process substrate — no licensing item, no license exit criterion). Against SPEC:5201 (§35.10) "Gate 0 **must** generate a complete license/SPDX/notice manifest, verify compatible combination and distribution obligations for **every delivered binary**..." and SPEC:5056 (§34.11) "Gate 0 still creates the per-file license manifest... **before a large fork is imported**." Blocker: SPEC:4170 "Professional 1.0 is blocked by ... unmet third-party license obligations." First-increment list: SPEC:5266. Existing partial mitigations the review must acknowledge: SPEC:4168 puts "dependency licensing" in every slice's Definition of Done, and ROADMAP:79-83 has a License gate section — but that gate is scoped to *imported* source ("Every imported Lazarus file enters the per-file reuse ledger before its first commit"), and `0.1.0.x` imports none. It *links* TyControls, ATSynEdit, BGRABitmap, EncConv and ATFlatControls under a GPLv2 Core (SPEC:5044), and §36.2 (SPEC:5223) classifies TyControls/ATSynEdit as pinned external dependencies, never "imported source". PLAN:46-111 (Task 1) creates LICENSE by copying Lazarus' `COPYING.GPL.txt` and asserts only that 'GNU GENERAL PUBLIC LICENSE' is present; there is no third-party NOTICE, SPDX manifest, or combined-work conclusion anywhere in the plan or its acceptance list at PLAN:612-623.

**Consequence.** A hard 1.0 blocker has no gradable exit criterion and no trigger that reaches the actual `0.1.0.x` combination. The first externally distributed binary can ship with no notice file and no combined-work determination, and the defect surfaces at the 1.0 blocker check when the fix is relicensing or re-architecture rather than a manifest.

**Resolution.** Add a seventh lettered gate to §31.3 in the same Validate/Exit shape as its siblings — **G0-G: license and distribution compliance.** Validate: per-file SPDX for every imported *or linked* work, including TyControls, ATSynEdit, BGRABitmap, EncConv, ATFlatControls. Exit: a generated manifest covering 100% of files in the delivered binary, a written combined-work conclusion per delivered artifact, and a named reviewer's sign-off. Have SPEC:5201 and SPEC:5056 cite it by letter and converge on the stricter trigger ("before the first externally distributed binary"). Add a NOTICE/manifest artifact to PLAN Task 1 and to the Task 11 acceptance list.

### 13. MEDIUM — Shell Profile and Automation Profile are governed-looking names outside the canonical Profile namespace

**What is wrong.** §35.4 is headed "Canonical Profile namespace", contains exactly seven rows, and actively polices its boundary — downgrading two names to specializations and excluding two others by name. §35.12 raises this to an invariant ("every Profile name identifies one explicit scope"). Two capitalized Profile names in §27 are simply absent from the table, including inside a normative record layout.

**Citation.** SPEC:5137-5149 (table: User, Designer, Launch, Test, Diagnostic, Extension Development User, Designer Package Development; then "The two Development names are specializations of existing Profile types, not additional peer authorities. Build Configuration and Toolchain are not called Profiles."), SPEC:5211 (invariant). Violating uses: SPEC:2948 "detected and configured Shell Profiles plus a separate Automation Profile"; SPEC:2925 (`ExecutionTarget` capability list, "Shell profiles"); SPEC:2707 (`TerminalSession` layout carries a bare `ProfileId` field); SPEC:2676 (§27.2 "the selected shell profile defines the interpreter and command-mode arguments"); SPEC:4064 (§31.9 ships "Terminal profiles" in Slice 5).

**Consequence.** `TerminalSession.ProfileId` is an unqualified Profile reference in a normative structure whose target type is not in the canonical namespace; a settings-schema implementer resolving it against §35.4 binds it to Launch Profile or User Profile, and shell selection then inherits §32.14's User Profile import/export and Temporary Profile semantics, which were never designed for it. *(The "user default profile" phrasing at SPEC:2721 is a lesser concern than earlier drafts suggested — the preceding bullet at :2720 enumerates detected shell profiles, so local context resolves it.)*

**Resolution.** Add Shell Profile and Automation Profile rows to the §35.4 table with their explicit scopes (interpreter + command-mode argument policy for a terminal/Execution Target; the non-interactive variant used by Task and Debug) — or state that terminal shell selection is deliberately outside the Profile namespace and rename the §27 concepts. Either way, qualify SPEC:2707's field as `ShellProfileId`.

---

## What is healthy — and genuinely well done

This matters as much as the list above: **eighteen of the thirty-one candidate defects raised across six independent review lenses were refuted**, and almost all of them were refuted by text the reviewers had not read closely enough. That ratio is itself evidence of an unusually well-reconciled document set.

**The reconciliation sections do real work.** §35 (canonical decisions) and §36 (post-review delivery decisions) are not ceremonial. They resolved, on their own text, alleged contradictions about first-increment omissions (SPEC:5227/§36.3 — "Omitting them is sequencing, not rejection" — with an explicit enumerated list), about the controller-vs-command-kernel shape (SPEC:5247/§36.4 explicitly asks for "a focused Document model and service objects rather than putting file ownership, compiler processes, and version policy into the main form"), about ATSynEdit patch governance (SPEC:5167/§35.7 names three permitted responses, echoed at SPEC:4116), and about Minor-version thresholds (SPEC:5288-5304's approved table plus "The table fixes semantic thresholds, not a promise that every listed Patch number must be consumed"). §36.1's authority clause is scoped correctly — delivery order only, not scope — and that scoping is what correctly let one finding (Golden Journey 1) survive while others fell.

**Gate 0 is well-formed.** Six lettered gates, each with a Validate clause and an Exit clause, and a preamble at SPEC:3960 that is doing more work than it appears to: "each investigation leaves measurements, a minimal reproduction, automated checks where applicable, a Decision Record, explicit failure criteria, and changes required in formal contracts." That sentence is what makes Validate items gating and defeated an entire "accessibility/IME/RTL are ungated" finding. SPEC:3998 ("A downstream slice becomes committed only after its dependent gate passes") plus ROADMAP:33 ("A feasibility gate runs immediately before the production capability that depends on it, not as a monolithic pre-product phase") is a coherent, defensible sequencing discipline — and it is what makes the two-client fold limit a non-issue in practice.

**The §7 verified-facts ledger is accurate apart from one entry.** Independent re-verification against `D:\Projects\atSynedit` at exactly the pinned commit `f7d0a98` confirmed: `SetStrings` stores only `FStringsExternal` (`atsynedit.pas:6329-6331`); the two-client fold slots; MPL 2.0 / LGPL dual licensing (`license.txt`); package version 2.27. Every Lazarus file path cited by §7.2, §26.14 and §29.11 exists in `D:\fpcupdeluxe` — `designer/designer.pp`, `components/ideintf/unitresources.pas`, `components/ideintf/propedits.pp`, `components/leakview/leakinfo.pas`, `heaptrcview.pas`, `fpcsrc/rtl/inc/heaptrc.pp`. §7.1 also records *negative* findings honestly (SPEC:196, SPEC:1724), which is why the one wrong entry (finding #8) is worth correcting rather than symptomatic.

**The design correctly anticipates its own hardest problems.** The known-absence pattern at SPEC:1724 ("The source tree has no existing complete AnchorDocking/DockMaster-style IDE layout subsystem. The product therefore adds two deliberately separate layers") is exactly the right form. G0-C is labelled "the highest-risk gate" with a defined failure consequence. §26.1's three ownership models are enumerated and one is chosen with reasons. §6.3 defines both the fallback rendering path and the state-transfer mechanism for switching backends. The fourteen Invariant blockquotes are genuine load-bearing constraints, not decoration, and they held up under direct attack.

**The 0.1.0 plan's structure is sound where it is not incomplete.** Strict RED/GREEN per task with a stated failure reason; per-task `git add` lists; explicit "deliberately absent" discipline (PLAN:26, ROADMAP:104) — and it is honoured where it matters most, e.g. PLAN:510 says outright "full process-tree escalation remains a later G0-F increment" rather than pretending. The test project self-registers suites in each unit's `initialization` (a clean pattern), `test_toolchain.pas:132/:158` captures and restores environment state per case, and the Task 6 ATSynEdit bridge's set-text-while-read-only ordering was independently verified safe against `TATSynEdit.SetText` (`atsynedit.pas:3052` ignores `ModeReadOnly`). Tasks 1-7 landed and build.

**The roadmap's acceptance rule is strong.** ROADMAP:34 ("partial panels and disconnected services do not count") and ROADMAP:108 (named journey must work in the built application, and earlier journeys must still pass) are precisely the rules that make findings #10 and #11 diagnosable at all — a weaker roadmap would have hidden them.

---

## What I would do next, in order

1. **Amend PLAN Tasks 8-11 before writing any Task 8 code** — add the project files and search-path additions (#1), declare the `spew`/`loop` process fixtures (#2), fix the `TBuildPlan` sketch with `SetLength` (#5), unify on `TYFPCODE_FPC` (#6). Four small edits; all four become expensive or invisible once Task 8 is committed.
2. **Decide the Stop contract now** (#3): either add a termination deadline plus Job-Object tree kill to Task 8 with a failing test, or narrow ROADMAP:65 and record the exclusion at PLAN:26. Do not leave the roadmap claiming evidence the plan does not produce.
3. **Decide the Output surface** (#4) while it is ~40 lines in `mainform.pas` — TyControls presentation, or a Decision Record widening ROADMAP:17 against SPEC:1729/:615.
4. **Fix SPEC:224 and SPEC:1832** (#8) and re-derive §25.4 items 1-2 and the §15.8 gate item against the corrected ATSynEdit inventory. This is a two-line edit that repriced a work item.
5. **Do the roadmap allocation pass in one sitting** (#10, #11): add the Golden Journey 1 row, add a Golden-Journey-to-row column, and name Templates, Documentation/F1, Deploy, and `tyfpcode-cli` in rows with gate cells — and add Deploy and `tyfpcode-cli` to a §31 slice, since they have no home in either document. Paper-only, and it is the difference between a reachable and an unreachable 1.0.
6. **Add G0-G to §31.3** (#12) with Validate/Exit criteria and a named reviewer, converge SPEC:5201/:5056 on the per-binary trigger, and add a NOTICE/SPDX manifest to PLAN Task 1 and the Task 11 acceptance list.
7. **Reclassify §25.4 patch item 4** out of the "small patch" language and require the Code View Adapter to fail loudly above fold-client index 1 (#9).
8. **Add Shell Profile / Automation Profile to §35.4 and rename `TerminalSession.ProfileId`** (#13) at the next spec revision — lowest urgency, but it is a five-minute edit that prevents a settings-schema mistake.
9. **Then close the coverage gaps no lens reached**: SPEC §28 (Creation/Documentation) and §29 (performance diagnostics) were the largest fully unread blocks and are the most likely remaining home for authority-duplication defects — specifically Documentation identity vs. Language Platform symbol authority, and the "Diagnostic Session" vs. "Diagnostic Store" naming pair, which §35 never reconciles. §17's CodeTools claims (`TCodeToolManager` global state, write lock) were never verified against the Lazarus source, and §7.3's dynamic-package probe was never reproduced.