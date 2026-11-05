# TyFPCode Stage 2 — self-hosting

**Goal:** TyFPCode opens, builds, navigates, debugs and relaunches TyFPCode, comfortably enough for its
author to prefer it to Lazarus for this one project. Judged by the implementer, using it.

**Design:** [`2026-10-27-tyfpcode-takeover-restructure-design.md`](../specs/2026-10-27-tyfpcode-takeover-restructure-design.md),
Stage 2 and S9. **Method:** "what breaks when you try", not which roadmap rows are unbuilt. Findings from
trying reorder this plan freely; record each in `docs/status/current.md`.

## What is already known

Measured on 2026-11-06, not inherited claims.

| Fact | Evidence |
| --- | --- |
| **There is no debugger.** `worker/debugadapter` is a 73-line stub that answers "the stub backend stopped on the breakpoint". The design's "verify the adapter stops on a real breakpoint" understates this. | `tyfpcode.debugadapter.engine.pas` |
| The test adapter is a stub too. | `tyfpcode.testadapter.engine.pas`, 61 lines |
| 73 feature-shaped `TMainForm` methods have no caller in the product: 26 `Designer*`, 12 `Ops*`, 7 `Diag*`, 5 `Sdk*`, 5 `Open*`, 5 `Test*`, 3 `Debug*`, 3 `Ext*`, others. | scan of `ide/tyfpcode.mainform.pas` |
| A restart restores Documents but not the Project. | F124 |
| A lone Pascal file gets no Outline, completion, definition or references. | F125 |
| A running `.exe` cannot be overwritten on Windows, so the IDE cannot rebuild its own binary in `build/Debug/bin` while it runs from there. | Windows; not yet tried here |

FpDebug is GPL, which suits a separate adapter process under this GPL-2-or-later product, and Lazarus's own
`fpdserver` proves it runs in a child process. Spec section 19 already places it there.

## Tasks, in order

1. **Restore the Project on restart (F124).** The session names the Project; reopening restores it before its
   Documents. Self-hosting restarts constantly, so this comes first.
2. **Pascal navigation without a Project (F125).** A lone file gets an Analysis Context built from its own
   directory and the compiler's defaults. The refusal text becomes the exception rather than the rule.
3. **Try it: open and build TyFPCode in TyFPCode.** Open `tyfpcode.lpg` and `ide/tyfpcode.lpi`, build Debug and
   Release, navigate a diagnostic from a package unit. Record everything that breaks and fix what blocks the rest.
   Includes measuring find-references over all 180 units, which decides S9: if it is usable without an index,
   `G0-E` conjuncts 4 and 5 are retired by a narrowing ruling; if not, the index becomes a task here.
4. **Rebuild while running.** Decide and implement how the IDE replaces itself: run from a stable copy, or move the
   running binary aside before linking. A spike first, because either choice shapes the relaunch.
5. **A real debugger.** Replace the stub in `worker/debugadapter` with FpDebug behind the existing adapter protocol:
   launch, breakpoints, stop, step, stack, locals, evaluate, on a real TyFPCode Debug build. Starts with a spike
   against a small program, then TyFPCode itself. The largest task in the stage. The stub stays available for tests.
6. **Debugging in the window.** Breakpoints in the gutter, the current line, stack and locals, run and step commands.
   This is where the three `Debug*` methods get real callers. Uses the Command Center and tool windows already there.
7. **Decide the remaining unreachable methods.** Each group is wired, deleted or moved to its stage, and the choice
   recorded: `Test*` and `Diag*` where self-hosting needs them; `Designer*` to Stage 3 with the design-time package
   work; `Ops*`, `Sdk*`, `Ext*` by whether anything real sits behind them. The rule from now on: **a method no
   window path reaches does not count as delivered.**
8. **Live in it.** Make a real change to TyFPCode using only TyFPCode, and keep doing so until it stops hurting.
   Every TyControls defect met goes to its maintainer through `docs/tycontrols-requests.md`. Stage 2 ends here.

## Global rules

- Everything in `CLAUDE.md` applies. The whole gate runs before a merge; a real window check before accepting.
- Each task lands on its own branch and merges when green; the stage gets one acceptance record.
- `Patch` advances with product changes. Nothing here changes the version policy.
- New windows, dialogs and tool views are designer-authored frames; new strings are `resourcestring`.

## Review focus

The failure modes most likely to bite and easiest to miss, each to be pinned where its task touches it:

1. The debugged program crashing, hanging or being killed while stopped: the adapter reports it and the window recovers.
2. The adapter process dying mid-session: the Workbench survives and says so, as it does for the language worker.
3. A Project restored whose `.lpi` has moved or been deleted: a stated refusal, and the Documents still open.
4. Rebuilding while a debug session or a running child holds the binary.
5. A lone file in a directory with thousands of units: navigation stays responsive, because nothing waits for a worker.
