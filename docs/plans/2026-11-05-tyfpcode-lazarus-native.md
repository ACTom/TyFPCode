# TyFPCode — a project Lazarus can open and build

Date: 2026-11-05. Customer decision of the same date. Extends Stage 1; it adds no product
features and comes before the Stage 2 plan.

**Goal:** a fresh clone opens in the Lazarus IDE and compiles with no custom script. Scripts
may wrap the projects; they are never required to build them.

**The test that decides it**, run in a fresh `git clone` with `git submodule update --init`, an empty Lazarus
configuration directory and nothing from `tools/`:

```text
lazbuild --pcp=<empty> --bm=Debug   ide/tyfpcode.lpi   (and every other project)
lazbuild --pcp=<empty> --bm=Release ide/tyfpcode.lpi
```

Evidence for the plan, from a probe on 2026-11-05: at `main`, this fails at once with
`Broken dependency: tyfpcode_core`; with `DefaultFilename` on each dependency and a version
include it builds.

## Decisions

- **Debug and Release are isolated.** Each mode owns `build/<mode>/bin`, `build/<mode>/lib` and
  `build/<mode>/packages`, for the projects and for every package they require, so switching mode
  recompiles nothing. A project-level build matrix carries the package output directory and the
  package options per mode, which also closes F106: Release package code is now optimised.
- **External packages are named, not located.** Customer decision, 2026-11-05: most people install from the
  Online Package Manager and the rest have their own habits, so a project must not dictate a path. Only
  TyFPCode's own packages carry `DefaultFilename`. The submodules under `deps/` serve the tools, which register
  them in their own configuration directory so the gate proves one set of revisions. This replaces the first
  version of this plan, which gave every dependency a `DefaultFilename`.
- **The version lives in the project files** (`VersionInfo`), and the binary reads it from its own
  resource. `Build` is raised when an artifact is cut, not on each compile, so the Build counter,
  `config/version.json`, `tools/prepare-version.ps1` and the generated include all go. This is
  SCR-8.
- **Git revision and dependency fingerprint arrive through the environment.** `{$I %VAR%}` compiles
  to an empty string when the variable is unset, so a plain IDE build reports `unknown` and needs
  no generated file; release tooling sets the variables.
- **Projects and packages are owned by the IDE.** `tools/make-packages.ps1` goes. A `.lpg` groups
  the application, the workers and the tests. The test binary moves beside the workers in
  `build/<mode>/bin`, so it finds them with no copy step.

## Tasks, in order

1. **Project files.** Both modes in all ten projects, per-mode output, package matrix, complete
   metadata, `DefaultFilename` on every dependency, no pinned widgetset. Packages gain version,
   author and dependency paths. A placeholder icon until the customer supplies one.
2. **Version.** Read from the resource; drop the generated include and the counter. SCR-8 applied.
3. **Tests.** Resolve fixtures independent of the binary's directory; drop the worker copy.
4. **Tooling.** `build.ps1`, `test.ps1` and `gate.ps1` become thin wrappers over `lazbuild`.
   Retire the scripts and suites whose subject is gone. Licence manifest fingerprints the submodule
   pins. The depth guard moves from the configuration path to the checkout path.
5. **Verification.** The test above; Debug, Release, Debug recompiles nothing; the gate; the real
   IDE, opened and compiled by hand, and the customer's confirmation.
6. **`CLAUDE.md`** rewritten around what is now true: about 100 lines.
7. **Directory cleanup**, on the evidence in the 2026-11-05 review: `app/`, `src/app`, `src/ui` and
   `app/ui` naming; `worker/` per program; `tests/core`; `docs/superpowers`; `samples`.

Each task ends with the whole gate, per the rule F115 produced.

## Commitments traced from the customer's request

| Request | Task |
| --- | --- |
| Opens and compiles in Lazarus with no custom script | 1, 2, 3, verified in 5 |
| Icon, version number and project options in the `.lpi` | 1, 2 |
| Debug and Release with separate intermediate and output directories | 1, verified in 5 |
| Switching mode does not recompile everything | 1, verified in 5 |
| `CLAUDE.md` fit for purpose | 6 |
| A reasonable directory and code structure | 7; `TMainForm` is split during Stage 2 |

## Evidence

**The customer opened and ran it in Lazarus on 2026-11-05.** The first look found two things nothing else
could: the icon failed in Project Options (F130), and the project file picked up session state (F131). The
customer then required that external packages not be given a location, and with those changes reported
nothing further.

At `28873d0`, from a plain `git clone`, using nothing from `tools/`:

| Situation | Result |
| --- | --- |
| Nothing installed | `Broken dependency: atsynedit_package`, which says what to install |
| A copy of the customer's configuration, no submodules: all ten projects, Debug | exit 0, 1199 units, 197 s |
| Then Release | exit 0, 1199 units, 175 s |
| Back to Debug | exit 0, 10 units (the program files), 30 s |
| Back to Release | exit 0, 10 units (the program files), 28 s |

Nothing was written into the Online Package Manager's directory, `C:\lazarus` or the TyControls checkout, and
the tree stayed clean. The gate then passed in a clean clone with the submodules, at the same commit: 3114 tests
with Debug's runtime checks on, the Release build, and `--version` carrying the real revision and fingerprint.

Turning runtime checks on found one defect, a `Succ` past the end of an enum in a test, and five hashes whose
overflow is deliberate. `-CR` was tried and dropped: it rejects the protected-access idiom.

**Known limit.** `build/<mode>/packages` is shared by the IDE and `tools/`. An IDE whose registered packages differ
from the submodules, as this machine's do, compiles different sources into the same place, so alternating between
the two in one checkout recompiles those packages each time. The gate is meant for a clean clone, where this does
not arise.
