# TyFPCode Product Design

**Status:** Approved product-design baseline — implementation planning authorized
**Date:** 2026-08-21
**Last reviewed:** 2026-08-22
**Product name:** TyFPCode
**Scope:** A modern professional IDE for Free Pascal and the Lazarus ecosystem

## 1. Document purpose

This document is the authoritative record of information already established during product discovery. It deliberately separates:

1. confirmed customer requirements;
2. verified technical facts;
3. approved product and architecture decisions;
4. superseded proposals;
5. finalization gates and work deliberately deferred beyond product design.

Sections 13 through 36 form the approved product-design baseline. Repository-level implementation planning was authorized on 2026-08-22; implementation evidence must still pass the stated dependency gates and slice exit criteria.

## 2. Product thesis

Build a modern, native, cross-platform, RAD-first professional IDE for Free Pascal. Preserve the useful assets and compatibility of the Lazarus/FPC ecosystem without inheriting the current Lazarus IDE's architectural coupling or dated interaction model.

The product is not a reskin of Lazarus and is not a clone of Delphi or Visual Studio. It should:

- preserve Lazarus/FPC project and component compatibility;
- achieve modern professional IDE parity where that improves Pascal development;
- retain first-class visual RAD development;
- make explicit product choices rather than accumulate competitor features without a coherent model;
- establish stable platform contracts so the product can evolve independently of individual UI and editor libraries.

## 3. Product-design authority

Customer statements are requirements, constraints, priorities, and acceptance criteria. They do not automatically define the architecture.

The product design must:

- integrate customer requirements into a coherent product model;
- distinguish libraries from architecture;
- challenge requirements that would damage consistency, reliability, performance, or evolvability;
- make routine design choices without repeatedly delegating them back to the customer;
- ask for customer direction only when a decision materially changes product direction or scope.

## 4. Confirmed customer requirements

### 4.1 Compatibility

- Existing Lazarus `.lpi`, `.lpr`, `.lpk`, `.lpg`, `.lfm`, `.pas`, `.pp`, and `.inc` files must open without conversion.
- The new IDE may add features through sidecar metadata that Lazarus can ignore.
- When Lazarus opens a project containing new-IDE metadata it does not understand, ignoring or not loading that metadata is acceptable.
- Existing Lazarus file formats must not be replaced by a private mandatory project format.

### 4.2 UI implementation requirements

- The visible IDE user interface will be implemented with the customer's TyControls library located at `D:\Projects\ty-controls`.
- New default visual projects will use TyControls' `TTyForm` rather than a plain Lazarus `TForm`.
- The main code editor will use ATSynEdit rather than Lazarus SynEdit.
- TyControls and ATSynEdit are implementation choices. They are not top-level architectural modules and must remain behind workbench and text-view abstractions.

### 4.3 Visual designer requirements

- Installing a design-time component package must not require recompiling or restarting the main IDE.
- A separate Designer Host process is acceptable and preferred when it provides that isolation.
- Third-party controls must be instantiated and rendered for real at design time, not represented only by generic placeholders.
- The user accepts responsibility for packages they choose to install. The product is not required to sandbox installed packages as hostile code.
- Crash containment and recovery remain required even though malicious-code isolation is not.

## 5. Approved architecture direction

### 5.1 Logical architecture

The top-level architecture is organized as:

```text
Presentation / Workbench
        ↓ commands and view models
IDE Platform Kernel
        ↓ capability contracts
IDE Capabilities
        ↓ provider interfaces
Compatibility and Toolchain Adapters
```

Concrete library selections and legacy implementations sit behind the appropriate implementation or provider boundaries:

```text
Workbench view implementation  ← TyControls
Text view implementation       ← ATSynEdit
Pascal language provider       ← Lazarus CodeTools adapter
Lazarus project provider       ← .lpi/.lpk/.lpg adapters
Visual designer provider       ← reused Lazarus designer engine
Build provider                 ← FPC/lazbuild
Debug adapters                 ← FpDebug/GDB/LLDB as applicable
```

### 5.2 Platform kernel responsibilities

The platform kernel, not the UI toolkit, will define these stable product concepts:

- Workspace and resource model
- Project and package dependency graph
- Configuration, target, toolchain, and launch context
- Document, version/snapshot, edit transaction, save, and recovery model
- View and document-editor registry
- Global selection and current-context model
- Command registry, enablement, routing, menus, and keybindings
- Long-running operation, progress, cancellation, logging, and resource locking
- Unified diagnostics and output channels
- Settings scopes, session state, and layout persistence
- Capability/provider and extension contribution registry

### 5.3 Capability areas

The complete product covers these vertical capabilities:

- Pascal language intelligence and refactoring
- Source editing and navigation
- Visual form and data-module design
- Project/package/workspace management
- Build, clean, run, deploy, and toolchains
- Debugging
- Testing and coverage
- Search and replace
- Source control
- Package/component management
- Terminal and external tasks
- Help and source documentation
- Profiling and diagnostics where supported by the target platform
- Extension and template ecosystem

Each capability consumes platform contracts instead of directly manipulating the main window or other capability UIs.

### 5.4 Deployment is a separate architecture view

Process boundaries are derived from trust, failure risk, CPU/memory cost, native-code loading, and lifecycle. They are not the logical architecture itself.

The currently approved deployment direction is:

- Main process: platform kernel, workbench, built-in presentation, and orchestration.
- Supervised isolated processes where justified: Language Workers, Designer Hosts, and lazily activated Extension Hosts.
- Capability-owned child processes with explicit lifetimes: one Debug Adapter per Debug Session by default, plus compiler/build tools, user programs, tests, Git commands, terminal shells, and external tools.
- Third-party native design-time Pascal packages are never loaded into the main IDE process.

## 6. Designer subsystem decisions already approved

Designer Host is one capability deployment, not the center of the IDE architecture.

### 6.1 Reuse rather than reimplementation

- Reuse Lazarus' existing LFM Reader/Writer and component streaming semantics.
- Reuse the existing designer interaction engine where practical, including `TDesigner`, `TCustomFormEditor`, JIT form loading, component registration, property editors, and component editors.
- Do not invent a new lossless LFM abstract syntax tree merely to preserve unknown properties.
- Adapt existing designer dependencies through an explicit IDE bridge and IPC instead of copying the entire Lazarus IDE process model.

### 6.2 Runtime ownership

- Designer Host owns the live design-time component graph and real component instances.
- The Document/Workspace transaction layer is the sole internal commit authority for project source and `.lfm` files. A process that writes through ordinary operating-system APIs is treated as an external file change.
- Designer Host returns serialized LFM snapshots or transactional changes to the main IDE.
- Operations use monotonically increasing document/design revisions.
- A host crash discards only the in-flight operation; the main IDE restores the last committed revision.

### 6.3 Rendering

- Remote rendering into a workbench design canvas is approved.
- Default path: a TyRemote-style widget backend, BGRA frame transport, and workbench-owned selection/adornment overlays.
- Native rendering remains available through widgetset-specific Native Designer Hosts when exact Win32, Qt, GTK, or Cocoa appearance is required.
- Both rendering modes share the same document, transaction, selection, and IPC contracts.
- Switching backend serializes the current state and reopens it in the selected host.

### 6.4 Design-time editor compatibility

- Standard properties and common editors can be presented by the main workbench through serialized property metadata.
- Arbitrary third-party custom property/component editors may fall back to a Designer-Host-owned native modal window.
- This preserves compatibility without requiring the main IDE to load third-party design-time code.

### 6.5 Package installation

- FPC's current target runtime does not provide a usable Delphi-BPL-equivalent dynamic Pascal package mechanism.
- Installing an `.lpk` therefore rebuilds a statically linked Designer Host profile, not the main IDE.
- A successful new host build is switched in atomically; on failure the previous working host remains active.
- The first release uses one user-level default desired Designer Package set. Each Workspace session resolves a compatible Designer Profile generation for its Toolchain/platform/widgetset context; independently persisted Workspace-specific package sets are deferred.

## 7. Verified local technical facts

### 7.1 TyControls

Repository inspected: `D:\Projects\ty-controls`

- `TTyForm` is defined in `source\tyControls.Form.pas` and descends from `TForm`.
- TyControls already contains design-time registration in `designtime\tyControls.Design.pas`.
- The design-time package registers `TTyForm` as a form base and registers a large control set, property editors, and project/file templates.
- Existing project templates already demonstrate creation of a `TTyForm` with TyControls-specific title bar, surface, and style-controller composition.
- TyControls currently has Lazarus `IDEIntf` and SynEdit-related design-time dependencies; these must not be mistaken for the desired new IDE platform boundary.
- No ATSynEdit integration layer was found in the TyControls repository during discovery.

### 7.2 Lazarus designer and IDE

Repository inspected: `D:\fpcupdeluxe\lazarus`

- `designer\designer.pp` is linked directly into the Lazarus IDE rather than delivered as an independently loadable design package.
- The designer currently imports concrete IDE units such as Object Inspector, Source Editor, environment/editor options, menus, dialogs, and IDE globals.
- `components\ideintf\unitresources.pas` already abstracts LFM resource Reader/Writer creation.
- Lazarus creates actual registered component instances while loading/designing forms.
- Lazarus packages generate a static package include and link installed design packages into the IDE executable.
- Existing IDE capabilities include project/package management, build modes, CodeTools-based navigation and refactoring, code explorer, component palette, object inspector, form designer, build/run, and debugger integration.
- Direct reuse of GPL Lazarus IDE designer code in a distributed Designer Host requires GPL compliance for that host and its distribution.

### 7.3 FPC dynamic packages

- FPC source contains dormant `.pcp/.ppl` package compiler work, but the inspected current target configuration does not enable usable runtime package support.
- A local minimal package compilation probe failed with `Dynamic packages not supported for target OS`.
- A plain DLL is not equivalent to a Delphi BPL because separate RTL/VMT/global state prevents safe arbitrary Pascal object sharing unless the RTL and framework are themselves organized as compatible runtime packages.
- Consequently, static Designer Host rebuilding is the current feasible design. Package activation is therefore required to sit behind one package-host contract, with no caller aware of which implementation is active, so that a future FPC runtime-package implementation can be adopted without changing any caller. Readiness for that adoption is a design requirement, not a possibility noted in passing.

### 7.4 ATSynEdit

- Local source is available at `D:\Projects\atSynedit`. The inspected checkout was commit `f7d0a98f1c21dbb06b132171cf760db9995028f1` dated 2026-08-18, with Lazarus package version 2.27.
- ATSynEdit is independent from SynEdit and provides multi-carets, multiple selections, word wrap, minimap/micromap, folding, markers, bookmarks, gutter decoration, and inter-line gaps.
- `TATSynEdit.Strings` accepts an external `TATStrings`, so multiple editor controls can share the same mutable text source while retaining separate caret, selection, wrap, and scrolling state.
- Current shared folding storage has two explicit client slots (`FoldFrom_0/1` and `Hidden_0/1`). The documentation also states that sibling views must be explicitly refreshed after another shared view edits the text. The product architecture must not inherit either limitation.
- `TATStrings` owns mutable line storage, encoding/endings, modified version, internal undo/redo, bookmarks, gaps, gutter decorations, and change callbacks.
- Existing change callbacks are primarily line-level (`OnChangeEx`) or special multi-line/column block callbacks (`OnChangeBlock`). `OnChangeDetailed` is declared on `TATSynEdit` and is invoked from thirteen editing paths through `UpdateCaretsAndMarkersOnEditing` in `atsynedit/atsynedit_carets.inc`, but it carries only four `TPoint` values and no deleted or inserted text, and it is a view-level event on `TATSynEdit` rather than a buffer-level event on `TATStrings`, so it does not fire for edits applied directly to a shared buffer.
- `TATSynEdit.DoCommand` is virtual and exposes before/after command events, providing a practical boundary for a workbench text-view adapter.
- Highlight adapters and line-part composition support font/background/border styling, including wave borders suitable for diagnostic underlines. Gutter, bookmark, marker, gap, and drawing callbacks provide presentation integration points.
- ATSynEdit coordinates are based on `UnicodeString`/UTF-16 code units. A language adapter must explicitly map these positions to CodeTools/FPC source coordinates.
- The package is dual-licensed MPL 2.0/LGPL and currently depends on LCL, FCL, BGRABitmapPack, EncConv, and ATFlatControls.
- ATSynEdit must not own workspace, language semantics, diagnostics, file persistence, or cross-service protocol state. It implements the text-view/editing edge of the document platform.

## 8. Competitive capability baseline

### 8.1 Lazarus assets to preserve

- Native cross-platform Free Pascal workflow
- LCL visual designer and LFM compatibility
- Component palette, object inspector, property/component editors
- CodeTools navigation, completion, code exploration, and refactoring
- Project, package, build-mode, macro, and toolchain knowledge
- FPC build/run integration
- Existing debugger backends and debugger UI semantics
- Open package/component ecosystem

### 8.2 Delphi capabilities to learn from

- Project groups and multi-project configuration management
- Configuration inheritance, target platforms, and reusable option sets
- Unified module/editor/creator/notifier/service extension object model
- Code/Design/History views of a module
- LSP-based Code Insight
- Class and block completion, SyncEdit, live templates, structural highlighting
- Integrated form designer, object inspector, component palette, and design-time packages
- Stable RAD workflow rather than treating the designer as an optional generic preview

### 8.3 Visual Studio capabilities to learn from

- Solution/project/folder separation and explicit hierarchy model
- Versioned text buffers, immutable snapshots, transactions, and multiple text views
- Selection context and context-sensitive command routing
- Composable editor classification, tagging, adornment, margins, and language capabilities
- Solution configuration and build graph
- Adapter-driven debugging and testing
- Test Explorer grouping, filtering, playlists, debug, and coverage workflow
- Integrated Git changes/repository and multi-repository workflow
- Unified diagnostics, output, tasks, and progress
- Extension contributions, lazy activation, asynchronous APIs, and out-of-process reliability model

### 8.4 Product position

The new IDE should reach parity where those features form the expected professional development loop, while differentiating through:

- first-class Free Pascal and Lazarus compatibility;
- modern RAD development without main-IDE recompilation for design packages;
- native and cross-platform execution;
- open, versioned capability protocols;
- explicit isolation and recovery boundaries;
- a coherent Pascal-first experience instead of a general editor with Pascal plugins.

## 9. Superseded or rejected directions

- **Rejected:** treating Designer Host as the architecture of the whole IDE. It is one capability and one deployment boundary.
- **Rejected:** placing TyControls or ATSynEdit at the top of the architecture. They are ordinary selected implementation libraries behind stable product interfaces.
- **Rejected:** designing the product by mechanically converting every customer-mentioned library or feature into a subsystem.
- **Rejected:** building a new lossless LFM AST before exhausting Lazarus' existing streaming and designer semantics.
- **Rejected for current FPC:** loading arbitrary `.lpk` packages dynamically as if FPC already supported Delphi-compatible BPLs.
- **Rejected:** loading third-party design-time Pascal code into the stable main IDE process.
- **Superseded:** an architecture diagram centered primarily on process names. Logical platform and capability architecture comes first; deployment follows failure and lifecycle analysis.

## 10. Design completion status

The product design now covers product scope, platform architecture, every initial professional capability, end-to-end Golden Journeys, delivery slices, application lifecycle and distribution, competitor feature decisions, Lazarus source reuse, licensing direction, and final cross-section consistency.

No product-direction or architecture decision remains intentionally open in this document. The remaining work is procedural and evidence-producing:

1. maintain a versioned delivery roadmap and a separate executable implementation plan for each large capability increment;
2. execute dependency-scoped feasibility gates, compatibility tests, per-file license manifesting, and qualified release-compliance review before the affected large-scale source import;
3. add calendar and staffing commitments only after team capacity and relevant gate evidence exist.

## 11. Primary research sources

- [Lazarus features](https://www.lazarus-ide.org/index.php?page=features)
- [Lazarus source repository](https://gitlab.com/freepascal.org/lazarus/lazarus)
- [RAD Studio Code Editor](https://docwiki.embarcadero.com/RADStudio/Florence/en/Code_Editor)
- [RAD Studio Code Insight Reference](https://docwiki.embarcadero.com/RADStudio/Florence/en/Code_Insight_Reference)
- [RAD Studio Configuration Manager](https://docwiki.embarcadero.com/RADStudio/Florence/en/Configuration_Manager)
- [RAD Studio Form Designer](https://docwiki.embarcadero.com/RADStudio/Florence/en/Form_Designer)
- [RAD Studio Tools API](https://docwiki.embarcadero.com/RADStudio/Alexandria/en/Extending_the_IDE_Using_the_Tools_API)
- [Visual Studio Solutions and Projects](https://learn.microsoft.com/en-us/visualstudio/ide/solutions-and-projects-in-visual-studio?view=vs-2022)
- [Visual Studio Inside the Editor](https://learn.microsoft.com/en-us/visualstudio/extensibility/inside-the-editor?view=visualstudio)
- [Visual Studio Command Design](https://learn.microsoft.com/en-us/visualstudio/extensibility/internals/command-design?view=visualstudio)
- [Visual Studio Test Explorer](https://learn.microsoft.com/en-us/visualstudio/test/run-unit-tests-with-test-explorer?view=visualstudio)
- [Visual Studio Git integration](https://learn.microsoft.com/en-gb/visualstudio/version-control/git-with-visual-studio?view=vs-2022)
- [Visual Studio Extensibility](https://learn.microsoft.com/en-us/visualstudio/extensibility/visualstudio.extensibility/visualstudio-extensibility?view=visualstudio)
- [Visual Studio Code Terminal Basics](https://code.visualstudio.com/docs/terminal/basics)
- [Visual Studio Code Terminal Profiles](https://code.visualstudio.com/docs/terminal/profiles)
- [Visual Studio Code Terminal Shell Integration](https://code.visualstudio.com/docs/terminal/shell-integration)
- [Visual Studio Code Tasks](https://code.visualstudio.com/docs/debugtest/tasks)
- [Visual Studio Code Tasks schema](https://code.visualstudio.com/docs/reference/tasks-appendix)
- [Visual Studio Code Variables Reference](https://code.visualstudio.com/docs/reference/variables-reference)
- [Visual Studio External Tools](https://learn.microsoft.com/en-us/visualstudio/ide/managing-external-tools?view=visualstudio)
- [.NET custom templates](https://learn.microsoft.com/en-us/dotnet/core/tools/custom-templates)
- [Visual Studio project and item templates](https://learn.microsoft.com/en-us/visualstudio/ide/creating-project-and-item-templates?view=visualstudio)
- [Visual Studio code snippets](https://learn.microsoft.com/en-us/visualstudio/ide/code-snippets?view=visualstudio)
- [RAD Studio Live Templates](https://docwiki.embarcadero.com/RADStudio/Florence/en/Live_Templates)
- [RAD Studio context-sensitive F1 and Help Insight](https://docwiki.embarcadero.com/RADStudio/Florence/en/Code_Editor)
- [Visual Studio code-structure tools](https://learn.microsoft.com/en-us/visualstudio/ide/viewing-the-structure-of-code?view=visualstudio)
- [Free Pascal FPDoc overview](https://www.freepascal.org/docs-html/user/userse39.html)
- [Free Pascal FPDoc description format](https://www.freepascal.org/docs-html/current/fpdoc/fpdocse12.html)
- [Visual Studio profiling tools overview](https://learn.microsoft.com/en-us/visualstudio/profiling/profiling-feature-tour?view=visualstudio)
- [Visual Studio CPU profiling](https://learn.microsoft.com/en-us/visualstudio/profiling/cpu-usage?view=visualstudio)
- [Visual Studio flame graph](https://learn.microsoft.com/en-us/visualstudio/profiling/flame-graph?view=visualstudio)
- [Visual Studio memory-usage analysis](https://learn.microsoft.com/en-us/visualstudio/profiling/memory-usage?view=visualstudio)
- [GNU gprof manual](https://sourceware.org/binutils/docs/gprof.html)
- [Valgrind core manual](https://valgrind.org/docs/manual/manual-core.html)
- [Valgrind Memcheck manual](https://valgrind.org/docs/manual/mc-manual.html/manual-core-adv.html)
- [Windows Performance Toolkit](https://learn.microsoft.com/en-us/windows-hardware/test/wpt/)
- [Free Pascal User's Guide](https://downloads.freepascal.org/fpc/docs-pdf/user.pdf)
- [Free Pascal Programmer's Guide](https://downloads.freepascal.org/fpc/docs-pdf/prog.pdf)
- [ATSynEdit official repository](https://github.com/alexey-t/atSynedit)

## 12. Change discipline

Future design changes must be recorded with one of these labels:

- **Requirement:** customer-mandated behavior or constraint.
- **Decision:** approved product or architecture choice.
- **Fact:** verified from code, documentation, or an executable probe.
- **Assumption:** temporary basis for continued design, requiring validation.
- **Open:** unresolved product or technical question.
- **Superseded:** no longer current, retained to prevent accidental repetition.

## 13. Approved product scope and target users

**Decision status:** Approved by the customer on 2026-08-21.

### 13.1 Product definition

The product is a professional Pascal application-engineering environment covering code, visual RAD design, build, run, debug, test, package development, and delivery. It is not merely a modernized Lazarus shell.

The product is Pascal-first. Provider contracts may support additional languages and tools later, but general-purpose multi-language breadth must not reduce the depth or coherence of the Pascal experience.

### 13.2 User priority

1. **Professional Free Pascal application developers** are the primary users.
2. **Component, framework, and package authors** are also first-class users because the health of the RAD ecosystem depends on them.
3. **Delphi migration or dual-stack developers** are an important secondary segment, but direct `.dproj/.dfm` compatibility is not part of the initial commitment.
4. **Beginners and education users** receive templates and safe defaults, but the product is not designed by hiding professional capabilities.

The initial product is explicitly not a general multi-language IDE, a cloud-account-dependent environment, an educational toy, or a replacement for the FPC compiler and Lazarus ecosystem.

### 13.3 Required end-to-end loops

The product is organized around seven development loops rather than a collection of windows:

1. Enter and understand an existing workspace.
2. Write, navigate, generate, and refactor Pascal code.
3. Design forms and data modules with synchronized source and component models.
4. Configure, build, run, deploy, and inspect exact tool invocations.
5. Debug and diagnose applications, tools, and design-time packages.
6. Discover, run, debug, organize, and measure tests.
7. Manage packages, source control, versions, and delivery artifacts.

### 13.4 Priority model

- **P0 — capability preservation:** existing Lazarus compatibility, project/package management, CodeTools capability, form design, build/run, basic debugging, tools, help, templates, and settings.
- **P1 — professional IDE parity:** workspace/project graph, multi-project configurations and targets, command/context platform, versioned documents and recovery, unified diagnostics and operations, structured refactoring, Test Explorer, Git, diff, terminal, tasks, command search, background work, and fault-isolated extensions.
- **P2 — product differentiation:** design-time component installation without rebuilding the main IDE, design-package debugging, package-health diagnostics, multi-version/toolchain/widgetset build matrices, unified source/LFM/component transactions, Pascal API/ABI analysis, reproducible toolchain descriptions, and Pascal ecosystem discovery.
- **P3 — later enhancement:** deep profiling and coverage, remote development, Delphi migration assistance, AI assistance, collaboration, and cloud features.

AI assistance, if added, is a consumer of workspace, symbol, diagnostic, build, and edit-transaction services. It must not own documents or become a mandatory platform dependency.

### 13.5 Quality constraints

- A workspace becomes editable before full indexing completes.
- Typing and basic editing never synchronously invoke a language service.
- The UI thread never performs build, indexing, Git, package compilation, or design-time component execution.
- Long operations support cancellation, progress, and structured output.
- Background-host failure cannot discard committed document changes.
- Cross-document changes are previewed and committed transactionally.
- Merely opening a Lazarus project cannot silently rewrite its files.
- Unsupported or degraded capabilities are visible; the IDE must not silently return misleading results.

## 14. Approved workspace and project-system design

**Decision status:** Approved by the customer on 2026-08-21.

### 14.1 Federated workspace graph

The IDE uses a provider-backed internal Workspace/Project Graph instead of extending Lazarus' global-current-project model or requiring conversion to a new project format.

Native providers map `.lpi`, `.lpk`, and `.lpg` files into the common graph. Folder and future external-project providers can participate without changing the kernel. Existing files remain authoritative.

Workspace entry modes are:

1. implicit single-project workspace from `.lpi`;
2. native multi-project workspace from `.lpg`;
3. package-focused workspace from `.lpk`;
4. folder workspace with non-destructive project discovery;
5. an optional saved multi-root workspace descriptor, with `.tyworkspace` as the working extension.

The optional descriptor is required only for relationships that native Lazarus formats cannot express. It is never required merely to open an existing project.

### 14.2 Unified project nodes and typed dependencies

Applications, libraries, packages, tests, aggregate nodes, and external tools are all project-graph nodes with identity, kind, capabilities, resources, dependencies, configurations, outputs, and toolchain requirements.

Dependency edges are typed: build, package, runtime, design-time, test, tool, and optional. Runtime and design-time packages therefore participate in the same graph used by Build, Test Explorer, Package Manager, and Designer Host provisioning.

Physical file hierarchy and logical project hierarchy remain separate projections. A resource may participate in multiple projects.

### 14.3 Context instead of one global current project

The kernel distinguishes active project, startup project, requested build roots, debug target, and configuration owner. Editing a package does not implicitly change what F5 launches. Navigation and property presentation use the active selection context; run and debug use an explicit Launch Profile.

### 14.4 Build context

Configuration, target, and toolchain are separate concepts:

```text
BuildContext = Project × Configuration × Target × Toolchain
```

Configurations compose toolchain defaults, project base options, named build mode, target overrides, shared workspace overrides, and user-local overrides. Effective values retain provenance so the UI can show the origin and differences rather than only the flattened compiler switch list.

Targets describe OS, CPU, ABI, widgetset, and optional subtarget. Toolchains describe the FPC installation and version, supported targets, RTL/FCL/LCL locations, lazbuild, linker/binutils, platform SDK, debugger adapters, and environment.

The Toolchain Registry supports discovery, manual registration, multiple side-by-side versions, workspace binding, and structured health diagnostics.

### 14.5 Launch profiles

A Launch Profile selects the project/artifact and Build Context, then defines executable, arguments, working directory, environment, console behavior, pre-launch task, deployment, debug adapter, and launch/attach mode. F5 executes the selected Launch Profile rather than an ambiguous current project.

Compound profiles may start coordinated targets such as a server and client.

### 14.6 Build planning and partial failure

The Project Graph describes dependencies; Build Planner resolves requested roots and contexts into an executable operation graph. Build providers such as FPC/lazbuild execute steps while the kernel owns progress, cancellation, concurrency, output, and structured diagnostics.

Missing projects, packages, SDKs, or dependencies appear as unresolved graph nodes with repair information. The workspace remains editable and unaffected graph branches remain usable.

### 14.7 Persistence

Native `.lpi`, `.lpk`, and `.lpg` files remain authoritative for data they can express. Shared enhancements may use the optional workspace descriptor and `.tyfpcode` sidecars for tasks, launch profiles, settings, and workspace metadata.

Machine paths, private environment variables, layout, open documents, caret/fold state, breakpoints, recent searches, temporary launch edits, and recovery data are user-private by default and keyed by stable Workspace identity outside the repository.

## 15. Approved document-platform design

**Decision status:** Approved by the customer on 2026-08-21.

### 15.1 Authority and identity

The main-process, versioned Document Store is the sole authority for open document content. Editors, language services, Designer Hosts, source-control views, and search systems are views, mirrors, or consumers.

Resources have normalized provider-aware identities rather than being passed through the platform as raw filesystem strings. A live Document holds content type, current and saved versions, encoding, BOM, line-ending policy, dirty/read-only state, undo metadata, recovery journal, and external-file identity.

Each successful edit produces a monotonically increasing Document version and an immutable Snapshot. Snapshot storage must share structure and support incremental changes rather than copying complete large files.

### 15.2 Documents, views, and modules

A Document may have multiple independent Views with their own caret, selection, scrolling, folding, viewport, and other presentation state. Closing a View does not necessarily close its Document.

A Pascal RAD Module groups related resources and views, for example `.pas`, `.lfm`, code view, design view, LFM text view, and history/diff view. Code, Design, and History are views of one logical module rather than unrelated windows.

### 15.3 Transactional edits

All content and resource mutations use version-preconditioned Edit Transactions. A Workspace Edit Transaction may atomically modify multiple documents and create, rename, or delete resources. Validation occurs before commit; partial application is forbidden.

Typing uses immediate small transactions grouped for user-facing undo. Refactoring and designer operations use previewable cross-document transactions. Generating an event handler, for example, commits LFM event assignment, Pascal declaration/implementation, and any `uses` change as one operation.

Designer Host can maintain temporary gesture state, but authoritative undo history belongs to the Document Platform after commit.

### 15.4 Save, external change, and recovery

Dirty state is defined by current version versus saved version. Saving captures a specific Snapshot, preserves original encoding/BOM/line-ending behavior, uses safe atomic replacement, and marks only the actually written version as saved.

Opening or saving an existing project does not implicitly format, normalize line endings, upgrade formats, or remove unknown content.

Recovery journals are user-private and separate from optional Auto Save. After a crash the IDE compares the journal baseline with disk and performs direct recovery or three-way merge without silently overwriting files.

Clean documents reload external changes explicitly. Dirty documents use base/local/remote comparison and merge rather than a destructive reload-or-overwrite prompt.

### 15.5 Versioned service synchronization

Language and other services receive open/change/close messages carrying document and base/new versions. All diagnostics, symbols, edits, folds, and other results carry their source version. Stale results are mapped through tracking spans when safe or discarded when not.

Tracking spans, rather than permanent line/column pairs, anchor diagnostics, breakpoints, bookmarks, source-control change bars, search results, CodeLens-style annotations, and designer-generated-code markers across edits.

### 15.6 LFM text and design concurrency

LFM text and Design Views share one LFM Document. Designer Host mirrors an explicit version and cannot overwrite a newer text version. Invalid in-progress LFM text produces diagnostics while retaining the last valid preview; the design view can resynchronize when the text becomes valid. Switching views does not cause a hidden save.

### 15.7 Implementation boundary

The selected editor library implements or adapts the platform's text-buffer and text-view contracts. An editor-control instance never becomes Document identity and never owns workspace, language semantics, diagnostics, or cross-service protocol state.

### 15.8 ATSynEdit integration assumptions to validate

The current preferred integration is a thin `ITextView` adapter/subclass around `TATSynEdit`, with a Document-owned text-source bridge. ATSynEdit file load/save APIs are not used by the workbench. Internal Undo/Redo commands are intercepted or disabled so authoritative document and workspace transactions remain in the platform.

Before implementation planning, a small prototype must validate:

- structured character-range change capture for typing, multi-caret, paste, column edit, and undo, measured against the existing `OnChangeDetailed` payload, which reports four `TPoint` values after the buffer mutation and never the changed text;
- propagation and repaint across more than one shared view;
- view-owned folding without inheriting the current two-client storage limit;
- UTF-16 editor-coordinate mapping to Pascal-language-service positions;
- composition of lexical, semantic, diagnostic, selection, breakpoint, and source-control decorations;
- large-file cost of maintaining immutable platform snapshots beside mutable `TATStrings` state.

If existing events are insufficient, prefer a small upstreamable observer/change-set extension to ATSynEdit over reimplementing its editing engine or coupling the platform to its private fields.

## 16. Approved command, context, operation, and diagnostics kernel

**Decision status:** Approved by the customer on 2026-08-21.

### 16.1 Semantic commands instead of UI actions

The platform command is a semantic user intent, not a menu item, button callback, `TAction`, or method on the main form. Each command has a stable namespaced ID, title, category, optional icon, typed argument schema, context rule, handler contributions, default keybindings, and zero or more presentations.

Menus, toolbars, context menus, the Command Palette, keyboard shortcuts, automation, and future extension APIs all invoke the same command. UI libraries only render command presentations and trigger commands; they do not own command behavior.

A command invocation returns one of a small set of explicit outcomes: completed, rejected with reason and possible repair actions, started an Operation, requested an Edit Transaction, or deferred pending another capability. Commands never hide a long-running task behind a synchronous UI callback.

### 16.2 Immutable context snapshots

Every invocation is evaluated against an immutable Context Snapshot. It may contain Workspace, active Project, Configuration, Target, Toolchain, Pascal Module, Document and version, View, focus owner, typed selection, Launch Profile, debug session/thread/frame, test session, and derived context keys.

Focused context, active context, selected context, and explicitly pinned context are distinct concepts. For example, a pinned Problems view must not silently redirect a build merely because focus moved to another editor. Selections use stable typed handles rather than raw object references or control pointers.

Declarative context keys support visibility, enablement, keybinding `when` clauses, and lightweight UI composition. They are derived caches over authoritative platform state, not an alternative global state store.

### 16.3 Deterministic command routing

Handlers are resolved from the most specific valid scope to the broadest:

```text
Focused Overlay
  -> Focused View
  -> Document Editor
  -> Module
  -> Project
  -> Workspace
  -> Capability Provider
  -> Global
```

The first handler that both matches the command and accepts the immutable Context Snapshot handles it. Routing is observable for diagnostics and extension development so users can understand why a command is unavailable or which contribution won.

Keybindings are records containing command ID, chord, `when` expression, platform, priority, and source. The IDE provides a conflict viewer that shows shadowing and the effective binding for a concrete context.

The Command Palette is a registry/provider surface over commands and searchable domain items, not a second command system. Providers may contribute projects, symbols, files, launch profiles, tasks, settings, and other typed results.

### 16.4 Commands, tasks, and operations

The kernel distinguishes three concepts:

- **Command:** a user or API intent evaluated in a Context Snapshot;
- **Task:** a named, persistent recipe that can be selected, configured, shared, and invoked;
- **Operation:** one observable execution instance created by a command, task, or service.

An Operation records stable identity, kind, owner, captured context, state, progress, child operations, cancellation capability, output, diagnostics, artifacts, resource claims, and timing. Its lifecycle is:

```text
Created -> Queued -> Running -> Succeeded | Failed | Cancelled
```

`CancellationRequested` is tracked separately from `Cancelled`, because compilers, debuggers, and external tools may not stop immediately. Parent/child operation trees support compound work such as Build -> Compile Packages -> Link -> Deploy, with weighted aggregate progress.

The Operation Scheduler arbitrates declared resources such as writable Documents, build-output directories, Toolchains, project-graph nodes, debugger sessions, and Designer profiles. This prevents conflicting work without serializing unrelated projects or tools.

An Operation Center presents active and recent operations, hierarchy, progress, cancellation, elapsed time, output, failures, and produced artifacts. Closing a panel never terminates the underlying operation.

### 16.5 Structured output

Operation output is a stream of structured events with an optional raw-text representation. Events carry timestamp, source/provider, severity or stream kind, project/build context, optional resource location, and related operation. This preserves exact compiler and tool output while enabling filtering, navigation, grouping, and machine-readable diagnostics.

Output channels belong to providers or operation families rather than UI controls. Views subscribe to them and may be recreated without losing the operation history retained under policy.

### 16.6 Unified Diagnostic Store

All locatable problems enter one Diagnostic Store. A diagnostic contains stable or batch identity, producer, severity, code, message, resource, versioned range, related locations, Project/Configuration/Target context, tags, fixes, and owning operation or live session.

Producers include the Pascal language service, FPC and linker, Designer Host, package and Toolchain health checks, tests, source-control integrations, and extensions. Lifetimes are explicit: live diagnostics belong to a Document version or analysis batch; build diagnostics belong to an Operation; designer diagnostics belong to a designer revision/session; environment diagnostics belong to a Toolchain health generation.

The Problems view is only a projection of this store. It supports filtering by project, build context, producer, severity, and lifecycle, plus navigation and grouping. Quick fixes never edit files directly; they return version-preconditioned Workspace Edit Transactions for preview and atomic commit.

### 16.7 Diagnostics, operations, and notifications are different

A Diagnostic describes an actionable problem at a resource or environment location. An Operation describes work and its lifecycle. A Notification is a transient request for human attention. A failed build therefore updates its Operation and diagnostics first; it does not generate a cascade of duplicate modal dialogs and toasts.

Notifications are reserved for decisions, security or data-loss risk, background outcomes that otherwise lack a visible surface, and explicit user-configured alerts. Repeated events are coalesced.

### 16.8 UI and editor projection

TyControls is selected and used normally to render Workbench presentations for commands, context, the Operation Center, Output, Problems, and notifications. Stable view interfaces keep concrete controls out of Kernel contracts; they do not turn TyControls into a product capability or architecture layer.

ATSynEdit is selected and used normally for Code Views. A thin view bridge translates editing, navigation, caret, and selection events into platform Commands, Document transactions, and Context changes. High-frequency input may execute locally for responsiveness, but the editor control does not become a second command registry or state authority.

### 16.9 Eventing boundary

The Event Hub broadcasts immutable facts that have already occurred, such as `DocumentVersionChanged`, `OperationStarted`, or `ActiveContextChanged`. It is not used to request services, perform edits, coordinate transactions, or implement hidden request/response flows. Direct capability contracts handle calls; Edit Transactions handle mutation; the Operation system handles work.

The kernel invariant is therefore:

> UI declares and triggers Commands; Commands route from immutable Context Snapshots; long-running work becomes Operations; locatable problems enter the Diagnostic Store; the Event Hub broadcasts facts but never replaces services or transactions.

## 17. Approved Pascal language-platform design

**Decision status:** Approved by the customer on 2026-08-21.

### 17.1 Chosen direction and reuse boundary

The product provides an out-of-process Pascal Language Service. The kernel consumes it through the general `ILanguageProvider` capability; the initial implementation reuses Lazarus CodeTools behind an adapter without exposing CodeTools classes, buffers, globals, or mutation APIs across the boundary.

The service protocol uses LSP-compatible concepts where they are sufficient and Pascal-specific extensions for FPC build context, conditional compilation, LFM relationships, class completion, component events, and Pascal refactorings. The design is not merely CodeTools wrapped in an LSP server, and standard LSP is not the product capability ceiling.

Local Lazarus-source inspection confirms that CodeTools already provides valuable declaration, overload, reference, rename, class/method completion, abstract-method implementation, event generation, `uses` management, extract-procedure, include/define, unit-search, and LFM-reference functionality. It also confirms that `TCodeToolManager` aggregates mutable current-tool and error state, DefineTree, SourceCache, SourceChangeCache, directory caches, and a global write lock. It is therefore reused deeply but isolated from the main process and never treated as a freely concurrent kernel service.

### 17.2 Authority and data flow

```text
ATSynEdit View
      |
      v
Versioned Document Store --------+
                                 | snapshots
IDE Kernel -- ILanguageProvider -+-- Pascal Language Service
                                 |             |
                                 |      CodeTools Adapter
                                 |             |
                                 +---- results/WorkspaceEdits
```

ATSynEdit renders and edits text through its adapter. The Document Store remains the sole content authority. The language service holds versioned mirrors and may read unopened dependency sources through the authorized resource layer, but it never owns unsaved content or saves project files.

CodeTools mutation APIs may operate on service-local cloned buffers to calculate a transformation. The service then derives a version-preconditioned Workspace Edit and returns it to the main process. Only the Document Platform validates, previews, atomically commits, journals, and undoes that edit.

### 17.3 Language capability contract

General capabilities include lexical and semantic classification, Document and Workspace symbols, Outline and Breadcrumb data, completion, signature help, hover, declaration/definition/implementation/type-definition navigation, references, call and type hierarchy, folds, semantic tokens, inlay hints, diagnostics, code actions, formatting, rename, and refactoring.

Pascal-specific capabilities include:

- declaration/implementation navigation and signature synchronization;
- Class Completion and implementation of interfaces or abstract methods;
- generation of procedures, functions, methods, local variables, fields, and properties from context;
- Pascal-aware `uses` addition, removal, organization, and dependency analysis;
- Extract Procedure and other Pascal structural refactorings;
- explanation of conditional-compilation state and define provenance;
- joint `.pas`/`.lfm` references and rename;
- component fields, Form inheritance, event methods, and RAD-module relationships.

These are language/product capabilities exposed through stable contracts, not editor-control commands.

### 17.4 Exact analysis contexts

Language analysis is never based on a global current project. Each request carries an immutable Analysis Context:

```text
AnalysisContext =
  Project
  + Configuration
  + Target
  + ToolchainFingerprint
  + CompilerMode
  + Defines
  + Unit/Include Paths
  + Package Graph
  + Widgetset
```

The Project System and Toolchain Registry produce this context from the effective Build Context, including value provenance. The language service must not guess compiler switches, search paths, package visibility, or defines from directory layout.

One Document may participate in multiple Analysis Contexts. Interactive completion, hover, navigation, and editor diagnostics default to the active Build Context. Other contexts may be analyzed in the background or selected for comparison. Symbols and diagnostics always retain their context identity and are not merged into a fictitious universal Pascal program.

### 17.5 CodeTools execution and scaling

CodeTools initially executes through serialized engine lanes; the product does not attempt fine-grained concurrent calls against one mutable manager. Logically the kernel sees one Pascal Language Provider. Its deployment may supervise isolated CodeTools worker processes: a hot engine for the active Analysis Context and budgeted workers for secondary contexts.

This deployment can scale without changing IDE contracts. Inactive workers may be suspended or recycled under memory pressure. Crashes, cache corruption, or incompatible CodeTools/Toolchain combinations remain confined to a worker or language-service process.

### 17.6 Scheduling and indexing

Language work is prioritized in user-perceived order: current input/completion/signature help; visible-document semantic data; explicit navigation/refactoring; recently used files; active-project dependencies; Workspace indexing; inactive contexts.

The hot index layer provides incremental analysis for open Documents. A cold persistent Workspace symbol index is keyed by content hash, Analysis Context, provider version, and Toolchain Fingerprint. RTL, FCL, LCL, and package-source indexes may be shared for identical Toolchain Fingerprints instead of rebuilt per Workspace.

Background work is cancellable, memory-budgeted, and able to return partial results. A newer interactive request preempts obsolete work; stale results never block typing or replace newer semantic state.

### 17.7 Lexical, semantic, and positional model

ATSynEdit-side lexical classification supplies immediate highlighting without an IPC round trip. The language service asynchronously supplies semantic tokens. The workbench decoration compositor combines lexical classification, semantic classification, diagnostics, selection, breakpoints, source-control changes, and other adornments by explicit precedence.

Protocol positions use Resource identity, Document version, zero-based line, and UTF-16 code-unit column. One snapshot-specific Position Mapper converts these positions to CodeTools coordinates and UTF-8 byte offsets. Individual features are forbidden from implementing ad-hoc coordinate conversion.

### 17.8 Completion, navigation, and transformations

Completion requests carry Document version, caret position, Analysis Context, trigger reason, and cancellation identity. Results may include typed candidates, insertion text or snippets, commit characters, additional `uses` edits, symbol origin/visibility, and lazily resolved documentation.

Every semantic result carries its source version. A stale result is mapped through tracking data only when the operation remains provably safe; otherwise it is discarded.

Rename, Class Completion, interface/abstract implementation, event-method generation, `uses` changes, and all other transformations return version-preconditioned Workspace Edits. Cross-document and `.pas`/`.lfm` changes use the same preview and atomic-commit path as every other platform mutation.

### 17.9 Diagnostics and conditional compilation

CodeTools provides tolerant parsing, editing-time structural analysis, and fast advisory diagnostics. FPC compiler and linker output remains authoritative for compilation and type-check results. Designer Host produces component and LFM diagnostics. The Diagnostic Store retains producer, confidence/authority, Analysis Context, and Document version so these sources are not misrepresented or duplicated.

Conditional-compilation state is context-specific. The editor may dim inactive branches and explain the deciding define and its provenance. Users can select or compare contexts; diagnostics from an inactive target do not pollute the active editor by default.

### 17.10 Failure recovery and licensing

If the language service fails, the Document Store and unsaved content remain intact. ATSynEdit continues editing, search, and lexical highlighting while semantic features explicitly report recovery/degraded state. A restarted service receives the Workspace model, Analysis Contexts, and latest open snapshots, then reuses only compatible persistent index data.

An uncommitted transformation cannot leave half-modified files because the service never writes them.

CodeTools source files inspected locally declare GPL terms. Distribution of CodeTools-based binaries must comply with those terms; the product's overall licensing and the legal effect of the IPC boundary require an explicit release decision and cannot be assumed away merely because the service is separate.

The platform invariant is:

> CodeTools is the first replaceable Pascal semantic engine, not the platform; LSP is a protocol foundation, not the product ceiling; the editor does not own language state; the language service does not write files; every result is bound to a Document version and an exact FPC Analysis Context.

## 18. Approved build, run, and deploy platform

**Decision status:** Approved by the customer on 2026-08-22.

### 18.1 Chosen direction

The main IDE never invokes compilers directly and the product does not invent a replacement for the Lazarus/FPC build ecosystem. The kernel creates and schedules immutable Build Plans; Build Providers translate existing project semantics into executable steps; isolated processes run `lazbuild`, `fpc`, and related tools.

Local Lazarus-source inspection shows that `TMainIDE.DoBuildProject` currently combines abort handling, editor saves, trust and filesystem dialogs, Package dependency compilation, output-directory creation, build-all heuristics, before/after commands, compiler execution, state/PO updates, Messages View, and global IDE state. Parameter, Package-graph, macro, compiler, and output-parser logic may be reused behind adapters, but this monolithic UI-driven orchestration is not reused as the new platform boundary.

Existing `.lpi`, `.lpk`, and `.lpg` projects are not converted to a new build format.

### 18.2 Build requests and immutable plans

```text
Build Request
      |
      v
Build Planner
      |
      v
Immutable Build Plan
      |
      v
Operation Scheduler
      |
      v
Build Provider / Process Executor
      |
      v
Output + Diagnostics + Artifacts + Build Record
```

A Build Request specifies roots, one or more Build Contexts, Build/Rebuild/Clean/Check intent, input policy, dependency policy, request origin, and user Context Snapshot.

A Build Plan is an immutable directed operation graph. Each step declares provider and kind, inputs and expected outputs, dependencies, executable and argument vector, working directory, environment snapshot, Toolchain Fingerprint, resource claims, cancellation policy, diagnostic parser, and expected Artifact types.

Executables and arguments remain separate values and are never passed internally as a pre-concatenated shell command. Display strings are derived safely for the target shell only when needed.

### 18.3 Initial Build Providers

The Lazarus Compatibility Build Provider is the default for `.lpi`, `.lpk`, and `.lpg`. It preserves Lazarus Project, Package Graph, macro, Build Mode, widgetset, target, and before/after tool semantics and may execute the matching Toolchain's `lazbuild`. It does not rewrite native project files.

The Direct FPC Build Provider supports simple FPC applications, libraries, test executables, and projects that explicitly select direct compiler invocation. It resolves exact arguments from the Build Context without depending on a global Lazarus installation.

Future fpmake, custom build-system, or external-tool providers must return the same plan, output, Diagnostic, Artifact, and Operation models. Existing Lazarus projects prioritize faithful behavior over a premature native reimplementation of all Lazarus build semantics.

### 18.4 Dirty-input policy

Because FPC and lazbuild normally read the filesystem, the IDE must never imply that it is building the current editor state while silently compiling older disk content.

The recommended default is **Save Affected Inputs and Build**. Only dirty Documents that are inputs to the requested graph are safely saved through the Document Platform; unrelated Documents are untouched. Saving does not format, normalize, or upgrade project formats. The build does not start if a required save fails.

The user may explicitly choose **Build Last Saved State**, in which case the Operation prominently records stale dirty inputs, or cancel. The first conflict may establish a Project or Workspace policy. A future staged-snapshot build can be added after path, include, resource, generated-file, and reproducibility semantics are proven; it is not a superficial copy-to-temp feature.

### 18.5 Incrementality, concurrency, and resource safety

The initial product does not replace FPC's PPU incrementality or claim cache hits without a complete Pascal dependency and compiler-option fingerprint. FPC/lazbuild handles compilation within a project; the IDE handles Project-Graph skipping, dependency ordering, and parallel execution of independent roots and contexts.

Steps may run concurrently only when their output directories, Toolchains, Package outputs, Designer profiles, and other declared resources do not conflict. Shared Unit Output directories and mutable profiles use exclusive resource claims.

Build means incremental compilation. Rebuild applies the provider's full-recompile semantics to the requested roots and required dependencies. Remote/content-addressed build caching is deferred until its input model is demonstrably sound.

### 18.6 Safe Clean

Every successful build produces an Artifact Manifest containing executables, libraries, Packages, PPUs, objects, resources, debug symbols, maps, bundles, and other provider-confirmed outputs for the exact Build Context.

Clean deletes only validated Manifest entries by default. Any provider-supplied extra pattern is first expanded to concrete paths, checked to remain under declared output roots, and made previewable. Clean never recursively deletes a guessed output directory merely because its path resembles a build folder.

### 18.7 Structured output and Diagnostics

Executors retain exact stdout/stderr while Toolchain-specific parsers emit structured events with severity, code, resource and range, Project, Build Context, Package, and compilation phase. Machine-readable compiler output is preferred when supported; otherwise version-aware text parsers are used and raw output remains available.

Build Diagnostics belong to the producing Operation and Context. Rebuilding that Context replaces its batch without erasing live language, Designer, environment, or other-target diagnostics.

### 18.8 Typed Artifacts

Build success returns typed Artifacts rather than requiring Run, Deploy, Test, or Debug to guess output paths. Initial types include executable, library, Package, test binary, debug symbols, map file, application bundle, and deployable directory.

An Artifact records producing Project, Build Context, Operation, location, target architecture, debug-information state, and related Manifest. Launch Profiles reference stable Artifact IDs or typed selection rules rather than fragile path strings.

### 18.9 Run pipeline

Run Without Debugging is an Operation pipeline:

```text
Validate Launch Profile
  -> Pre-launch Task
  -> Optional Build
  -> Resolve Artifact
  -> Optional Deploy
  -> Launch Process
  -> Attach Terminal/Output
  -> Track Exit and Artifacts
```

Console programs can use an integrated terminal with stdin or an explicitly selected external terminal. GUI programs are not forced through a terminal. Stop requests graceful termination first and then applies the configured process-tree termination policy. Launch Profiles control multiple-instance behavior, IDE-exit behavior, and Compound launches.

### 18.10 Deploy capability

Deploy is a first-class capability rather than an opaque debugger side effect or after-build script. `IDeployProvider` accepts an Artifact and target environment and returns a deployment Operation plus the resolved deployed Artifact/location.

The initial implementation supports local execution, copying to a selected local destination, and Toolchain-supported local packaging such as application bundles. SSH, devices, containers, and remote targets can extend the contract later.

When an Artifact targets a platform that cannot execute locally and no Deploy Provider exists, the IDE reports **buildable but not runnable in the current environment** before launch.

### 18.11 Build Matrix

Users can execute multiple immutable Build Contexts as a matrix without repeatedly mutating an active Build Mode. Results form a context table containing success/failure/cancel/skip status, duration, warning/error counts, Artifacts, and Toolchain health. This is first-class support for cross-platform projects and component/framework authors testing multiple FPC versions, targets, and widgetsets.

### 18.12 Reproducible Build Records

Every invocation retains a Build Record containing Project Graph version, exact Build Context, Toolchain Fingerprint, executable/arguments, working directory, environment values and provenance, input Document versions, Operation tree and timing, Diagnostics, and Artifacts. Secrets record only safe names or hashes and are redacted from output.

The record answers which FPC, Package set, defines, paths, and arguments produced an Artifact and can seed an equivalent future Build Request.

### 18.13 Isolation and invariant

Compilers, lazbuild, and external tools run as ephemeral child processes. Their crash does not affect the main IDE. Cancellation first requests graceful termination, then terminates the verified process tree after policy timeout. Partial outputs are not registered as valid Artifacts, but failed Build Records retain output and failure stage. Independent graph branches may continue when policy permits.

The platform invariant is:

> Project System describes what can be built; Build Planner decides the required steps; Providers define how FPC/lazbuild are invoked; Scheduler executes them; Document Platform controls saves; Diagnostic Store and Artifact Registry own the results. No UI control, main form, or compiler process assumes more than one of these responsibilities.

## 19. Approved debug-platform design

**Decision status:** Approved by the customer on 2026-08-22.

### 19.1 Chosen direction and existing assets

The main IDE implements a generic Debug Session Manager. Every debug session uses an isolated Debug Adapter process. The protocol follows Debug Adapter Protocol semantics and remains DAP-compatible where practical, with explicit Pascal/FPC extensions where the standard model is insufficient. FpDebug, GDB-MI, LLDB, and RSP Remote are replaceable backends rather than IDE architecture.

Official DAP overview and specification: <https://microsoft.github.io/debug-adapter-protocol/overview> and <https://microsoft.github.io/debug-adapter-protocol/>.

Local Lazarus source provides valuable native and external debugger backends, run/pause/stop and source/instruction stepping, launch/attach/detach, process/thread/stack models, multiple breakpoint kinds, watches/locals/registers/memory/disassembly, exceptions/signals/runtime errors, Pascal value conversion, asynchronous FpDebug work queues, and a substantial debugger test suite.

`lazdebuggerfpdserver` also proves that FpDebug can run in a child process and exchange JSON commands for execution, breakpoints, evaluation, call stack, locals, registers, and disassembly. However, current interfaces still expose mutable Pascal objects and a global current debugger; some engine code references Forms, Dialogs, and `Application.QueueAsyncCall`; existing JSON coverage is incomplete. The engine, value logic, and tests are reused behind a headless adapter, while the current in-process object graph and FPD protocol are not declared as the new public boundary.

### 19.2 Process and contract topology

```text
Workbench Debug UI
        |
        v
Debug Session Manager
        |
        +-- Breakpoint Registry
        +-- Watch Registry
        +-- Source/Snapshot Mapper
        +-- IDebugProvider
                 | DAP-compatible protocol
                 v
        Debug Adapter Process
                 |
          +------+------+
          |      |      |
          v      v      v
       FpDebug  GDB-MI  LLDB/RSP
                 |
                 v
              Debuggee
```

One adapter process per session is the default deployment. This isolates crashes, permits concurrent sessions using different Toolchains and backends, separates attach and launch lifecycles, contains GPL backend code in an explicit binary, and enables future third-party DAP adapters without loading them into the main process.

### 19.3 Session and state model

A Debug Session records Session ID and owning Operation, Launch Profile, Artifact and Build Record, Build Context and Toolchain Fingerprint, adapter identity/capabilities, processes, selected process/thread/frame, breakpoint bindings, source mapping, terminals/logs, state, and Stop Epoch.

```text
Created -> Initializing -> Configuring -> Running <-> Stopped
                                            |
                                            v
                                      Terminating
                                            |
                                   Terminated | Failed
```

Adapter connection state and Debuggee execution state are modeled separately. An adapter that remains alive after a Debuggee exits and an adapter that crashes while the Debuggee may remain alive are different outcomes.

The kernel supports multiple concurrent sessions and Compound Launches. Active Session, selected Process, selected Thread, selected Frame, stopped Thread, and top Frame are distinct Context values rather than one global debugger selection.

### 19.4 Stop Epoch and ephemeral handles

Every transition into Stopped increments a session Stop Epoch. Stack-frame handles, scopes, variable references, locals, watches, registers, memory, disassembly, and evaluation results are valid only for their Session and Stop Epoch. Continuing invalidates them immediately.

All asynchronous debug results carry Session, Stop Epoch, Process, Thread, and Frame identity as applicable. Late results from an earlier stop are discarded and cannot repaint the UI after execution resumes.

### 19.5 Capability negotiation

Adapters negotiate launch/attach/detach/restart/terminate, conditional/hit/log breakpoints, function/instruction/data breakpoints, exception filters, set-next-statement, thread-specific execution, function evaluation, set-variable, memory access, registers, disassembly, source retrieval/mapping, reverse execution, multi-process, terminal, and stdin capabilities.

Workbench presentations and commands derive availability from the selected Session and its negotiated capabilities. Unsupported actions show an explanation rather than failing only after invocation.

### 19.6 Authoritative Breakpoint Registry

The main IDE persists user Breakpoint definitions independently of any session. Initial kinds include source, function, exception, data/watchpoint, instruction, and ephemeral run-to-cursor breakpoints. Definitions may include enablement, condition, hit condition, log message, group, Project/Launch Profile/Build Context filters, process/thread filters, and a Tracking Span or symbolic identity.

Each Session maintains its own binding results: pending, verified, moved, rejected, or unsupported, with resolved address/location and backend message. One persistent Breakpoint can have different bindings in several Sessions. Editor gutter shows an aggregate state while the Breakpoints view exposes per-session detail.

Run to Cursor uses an ephemeral binding and never pollutes persistent Breakpoints.

### 19.7 Exact source-to-Artifact mapping

The Debuggee executes a Build Artifact, which may not correspond to the current editor text. The Session obtains build-time Document versions, source paths and hashes, Artifact/debug-symbol identity, target, and source-mapping rules from the Build Record. Required source Snapshots are pinned for the active Session.

When source changes after build, the IDE maps execution locations through Tracking Spans only when safe and visibly marks the source as changed. If mapping is unreliable, it opens the read-only Build Source Snapshot. New Breakpoints may remain pending until rebuild. Restart proposes a rebuild according to Launch Profile policy.

The IDE never silently paints an old binary's instruction location onto materially different source.

### 19.8 Processes, threads, frames, and lazy data

A Session may contain multiple Processes and each Process multiple Threads. The frontend does not assume that every stop pauses all threads. Locals, watches, evaluation, DataTips, registers, memory, and disassembly bind to explicit Session/Process/Thread/Frame/Stop Epoch context.

On stop, the UI first requests location/reason, stopped thread and shallow frames, then current-frame locals and visible watches; deeper stacks, other threads, and expanded values load on demand.

Variables use a lazy, paged tree. Large arrays and object graphs are never eagerly transferred. Adapter results contain display/type data, address where available, child reference, paging metadata, and mutability.

### 19.9 Pascal values and visualizers

The stable value model supports Pascal strings, sets, dynamic/open arrays, records, objects, classes, interfaces, pointers, variants, enums, RTTI, and provider-specific metadata. Lazarus value converters, formatters, and their tests are candidates for reuse behind this model.

Optional visualizers can present common FPC, LCL, and TyControls types without requiring the Workbench to hold backend objects. Visualizers are presentation extensions and do not redefine debugger evaluation semantics.

Watch definitions are persistent main-process data; evaluated values remain ephemeral Session/Stop Epoch data.

### 19.10 Evaluation and side-effect policy

Evaluation context is explicit: hover, watch, locals/autos, breakpoint condition, Debug Console, or explicit evaluate. Hover, Inline Values, and Autos prohibit function calls and other side effects by default. An explicit Debug Console evaluation may enable calls when supported, while clearly warning that it can modify program state or run other threads.

Property getters are not assumed to be side-effect free. Set Variable and Evaluate/Modify are explicit Commands and generate Debug Event Log entries.

### 19.11 Debug Workbench surfaces

The stopped-state loading order is current location/reason, thread and shallow stack, current-frame locals, visible watches, inline values, then secondary threads/deep data. This minimizes time to useful stop information.

Workbench surfaces include Debug Toolbar with Session selector, Autos/Locals/Arguments, Watches, Call Stack, Threads/Processes, Breakpoints, Debug Console, Modules, Registers, Memory, Disassembly, and Debug Event Log. They are projections over Session state, not owners of backend objects.

Program Terminal, Debug Console, and Adapter Log are separate channels. Program stdin cannot be confused with expression evaluation or debugger diagnostics.

### 19.12 Launch, attach, remote, and health

```text
Validate
  -> Optional Build
  -> Resolve Debuggable Artifact
  -> Verify Debug Symbols
  -> Optional Deploy
  -> Start Adapter
  -> Launch or Attach
  -> Configure Breakpoints/Exceptions
  -> Run
```

Attach uses a Process Provider and reports permission, architecture, and adapter compatibility before attempting the session. Remote debugging composes Deploy Provider, source mapping, and a remote-capable adapter rather than embedding SSH/container/device logic in Debug Session.

Toolchain Registry records adapter executable/version, OS/CPU/bitness support, FPC debug-info compatibility, attach permission, required compiler options, capabilities, and known limitations. Default adapter selection uses health and compatibility results rather than a permanent OS-to-backend table. Missing debug information produces a preflight Diagnostic and a configuration repair action.

### 19.13 Deliberate initial exclusions

The initial product does not promise Edit and Continue, Hot Reload, time-travel/reverse debugging, unsupported remote targets, or universally safe function evaluation. Users may edit while stopped, but changed code requires rebuild/restart before execution. Advanced behavior is added through explicit adapter capabilities, not assumed by the frontend.

### 19.14 Failure and licensing

Adapter failure cannot affect Documents or the main IDE. The Session enters Failed and retains events, output, and binding status. It reports whether the Debuggee exited, remains alive, or is unknown. Reconnect is offered only when the backend supports it and the process remains attachable.

Lazarus DebuggerIntf and locally inspected FpDebug adapter sources declare GPL terms. Reused code in a separate adapter binary must comply; isolation does not remove licensing obligations.

The platform invariant is:

> Debug Session Manager owns sessions and user intent; Breakpoint and Watch Registries own persistent definitions; an Adapter owns transient protocol state; a Backend controls the Debuggee; Document Platform owns source; Build Record identifies the exact source version being executed. No backend becomes the IDE's global Debugger object.

## 20. Approved test-platform design

**Decision status:** Approved by the customer on 2026-08-22.

### 20.1 Chosen direction and existing assets

The product provides a framework-neutral Test Catalog, Test Adapter contract, and Test Run model. FPCUnit is the first deeply integrated framework but is not the platform. User test code is discovered and executed only in isolated processes; the main IDE and language service never load test units or framework runtime state.

Visual Studio Test Explorer's adapter, discovery, grouping/filtering, playlist, debug, and coverage concepts provide a competitive reference: <https://learn.microsoft.com/en-us/visualstudio/test/run-unit-tests-with-test-explorer?view=visualstudio>.

Local Lazarus/FPC source confirms FPCUnit GUI and console templates, an `ITestListener` event model, a Console Runner that can list the registry, emit XML/plain output, run all or named suites, and report failures/errors/ignored tests/timing, plus a TestInsight client that streams the test tree and results. These assets enable zero-change compatibility and inform the native bridge design, but they do not themselves form a unified Workspace test platform.

### 20.2 Topology and authority

```text
Language Service -- static discovery --+
                                       v
Project Graph -- Test Containers -- Test Catalog
                                       |
                                       v
                                ITestProvider
                                       |
                          +------------+------------+
                          |                         |
                          v                         v
                  FPCUnit Adapter          Future Adapters
                          |                 DUnit/JUnit/TAP/...
                          v
                   Test Executable
                          |
                          v
             Result Events / Output / Coverage
```

The Test Catalog is authoritative for Workspace test identity, variants, source mapping, and last known result. Test Explorer and editor decorations are projections.

### 20.3 Containers, stable identity, and variants

A Test Container is normally a typed Build Artifact and records Project, Build Context, Provider, Artifact/Build Record, environment requirements, and discovery/filter/debug/coverage capabilities.

Each Test has an opaque provider-stable ID plus Project, Container, Build Context, hierarchy, display and fully qualified names, suite/class/method, source Resource/Tracking Span, traits/tags/kind, runnable/debuggable state, and discovery provenance.

The same logical test under different FPC, target, widgetset, or Configuration is represented by distinct Test Variants. UI may aggregate them but one variant never overwrites another's result.

### 20.4 Two-layer discovery

Static discovery from the Pascal Language Service recognizes `TTestCase` descendants, published test methods, common `RegisterTest` patterns, and test-project/package dependencies. It supplies fast navigable Provisional entries before build but does not execute initialization code or claim completeness for dynamic suites and decorators.

Runtime discovery executes the built Test Container in isolation and reads the actual framework registry. It is authoritative and may confirm, augment, correct, or remove static candidates.

### 20.5 FPCUnit compatibility and native bridge

Existing FPCUnit Console Runner projects require no source modification. The compatibility Adapter invokes list mode, parses the XML test tree, uses supported suite/test selection, parses standard XML results, and retains exact stdout/stderr.

New IDE FPCUnit templates include a small headless `TyTestBridge` linked into the test executable. Through versioned local pipe, stdio, or local-socket messages it streams discovery, start/finish, failure/error/skip, output, attachment, cancellation, exact selection, and current Test ID. It adapts FPCUnit rather than replacing it.

Existing TestInsight listener/event conversion is candidate reuse material, but its HTTP protocol is not the new platform contract. Legacy GUI runners remain runnable applications; optimal IDE integration uses the Console Adapter or bridge.

### 20.6 Results and Test Run operations

Per-attempt states are NotRun, Queued, Running, Passed, Failed, Error, Skipped, Cancelled, and Timeout. Flaky is history-derived metadata, not a single-run state.

A result records Test ID/Variant, Run and Build Context/Artifact, timing and attempt, failure/error type, message, expected/actual/diff, source location, stack, stdout/stderr, attachments, random seed, host, and environment summary. Assertion failure, unhandled error, skip, cancellation, crash, and timeout remain distinguishable.

A Test Run is an Operation tree containing optional build, discovery, Test Host, suite, and test children. Commands include all, selected, current symbol/file/class/project, failed, not-run, last selection, Playlist, debug, coverage, and future affected tests. Cancellation retains all completed and partial results.

### 20.7 Conservative parallelism

The default runs one FPCUnit Container serially and permits parallel independent Containers with non-conflicting resources. A Provider may shard selected tests into separate processes only when it can preserve isolation and stable selection. UI/database/network/exclusive/fixed-port tests may declare scheduler resources.

The platform does not concurrently invoke arbitrary test methods inside one global FPCUnit registry process merely to increase a progress number.

### 20.8 Test Profiles and retry policy

A Test Profile defines Project/Build Context, Provider, build policy, working directory, arguments/environment, selection filter, timeout, concurrency/sharding, repeat/random seed, retry, pre/post tasks, Coverage Provider, and terminal/output behavior.

Retry is off by default because automatic success-after-retry can hide a real regression. When enabled, every attempt remains independently visible and stored.

### 20.9 Test Explorer, Playlists, and editor integration

Test Explorer supports composable grouping and filtering by Project, suite/class, state, duration, traits/tags, kind, Build Context, target, Provider, and history-derived Flaky state. It provides run/debug, navigation, failure diff/stack, per-test output/attachments/history, and context comparison.

Playlists may contain explicit Test IDs or dynamic queries. Shared Playlists use optional Workspace sidecars; personal ones remain user-private.

Language Service maps test symbols to Catalog entries so ATSynEdit can present run/debug CodeLens or gutter commands, last result, running state, failure location, and coverage. Source changes mark prior results Stale rather than erasing useful history. The editor does not discover or execute FPCUnit itself.

### 20.10 Debugging tests

Debug Selected Test resolves the selection, builds a debug Test Artifact, creates a Test Launch Profile, starts the Test Adapter/bridge and Debug Adapter, then links the Debug Session to the Test Run. The Test Explorer retains the currently running Test while stopped.

When a compatibility runner can select only a larger suite, the UI states the actual debug scope instead of pretending to isolate one method.

### 20.11 Diagnostics and history

Test Result is the domain record. A locatable failure/error also emits a `testFailure` Diagnostic bound to its Test Run. Test Explorer shows it by default; Problems may include or hide it. No failure is reduced to console text or multiplied into toast notifications.

User-private history is keyed by stable Test ID, Build Context, and Toolchain Fingerprint and stores recent results, pass rate, duration trend, first/recent failure, consecutive failures, and outcome transitions. Flaky classification requires sufficient repeated evidence; one pass after retry is not proof.

Externally imported CI/JUnit/XML runs use the same result model but retain external provenance.

### 20.12 Coverage capability

Coverage is a separate provider capability:

```text
ICoverageProvider
  -> instrument/build
  -> run selected tests
  -> collect
  -> map to Build Source Snapshot
  -> Coverage Store
```

Coverage binds to Test Run, Artifact/Build Record, Build Context, source Snapshot, and provider/version. Line, function, and branch detail is reported only when the provider supports it. Data from incompatible Artifacts or Contexts is never naively merged. Editor/project/report surfaces consume the Coverage Store instead of a tool-specific result object.

### 20.13 Continuous and affected testing

Affected/continuous testing is a P2 differentiator, not a disguised Run All after every save. Future selection combines Pascal dependency graph, prior coverage, modified symbols, historical test-to-code relationships, and Build Context, conservatively widening the set when uncertain.

Continuous runs default to save/idle triggers under CPU, concurrency, and power budgets; they do not launch an FPC build on each keystroke.

### 20.14 Crash, timeout, and invariant

When a Test Host exits abnormally, completed results remain. Bridge mode identifies the last started unfinished test; compatibility mode reports a Container crash when exact attribution is impossible. Unstarted tests remain NotRun. Timeout requests graceful stop and then terminates the verified process tree. User test crashes never propagate to the main IDE.

The platform invariant is:

> Test Catalog owns identity; Test Adapters translate frameworks; Build Platform produces Test Artifacts; Operations execute Test Runs; Debug Platform debugs tests; Coverage Store owns coverage; Language Service supplies only static candidates and source mapping. FPCUnit is the first Provider, not the Test architecture.

## 21. Approved source-control platform design

**Decision status:** Approved by the customer on 2026-08-22.

### 21.1 Chosen direction and baseline

Git is the first-class initial Source Control Provider and executes through the user's system Git CLI. The kernel owns repository, Diff/Merge, status, and Document-coordination models but does not implement a competing Git engine. SVN and other systems can later implement the same provider contract.

Competitive references include Visual Studio multi-repository support, line staging, and conflict resolution: <https://learn.microsoft.com/en-us/visualstudio/version-control/git-multi-repository-support?view=visualstudio>, <https://learn.microsoft.com/en-us/visualstudio/version-control/git-line-staging?view=visualstudio>, and <https://learn.microsoft.com/en-gb/visualstudio/version-control/git-resolve-conflicts?view=vs-2022>.

Local Lazarus source mainly supplies an optional SVN Package, external `svn` execution, modal status/update/commit/log/diff/revert forms, and basic text/disk Diff code tied to Active Project, Active Source Editor, and SynEdit. Command parsing and Diff algorithms are candidate assets, but VCS-specific UI and active-project coupling are not reused as platform boundaries.

### 21.2 Repository Registry

Repository Registry discovers repositories under every Workspace Root, including nested repositories, Git Worktrees, and Submodules. A Repository records Provider, working-tree and common directories, HEAD/branch/detached state, upstream/ahead/behind, Index identity, operation state, remotes, worktree/submodule relationships, capabilities/health, and Repository Generation.

A file maps to the nearest valid containing Repository. Multiple Repositories remain concurrently active; focus selects command context but does not create a global current Repository.

### 21.3 Four content layers

Git integration explicitly distinguishes:

| Layer | Meaning |
|---|---|
| HEAD | Blob in the current commit |
| Index | Content intended for the next commit |
| Working Tree | Saved content on disk |
| Live Document | Possibly unsaved IDE Snapshot |

Conflicts may additionally have Base, Ours, Theirs, and editable Working Result. The platform supports Live-vs-Disk, Disk-vs-Index, Index-vs-HEAD, Live-vs-HEAD, and arbitrary revision comparisons. Unsaved changes are never counted as Git Unstaged changes.

### 21.4 Provider contract and Git execution

`ISourceControlProvider` covers discovery/validation, status snapshots, revision content, Diff/history, Stage/Unstage, Commit, branches/tags/remotes, fetch/pull/push, stash, merge/rebase/cherry-pick/revert, conflict state, Blame, and Worktree/Submodule data.

System Git is preferred initially over an embedded Git library because it honors the user's existing configuration, credential helpers, SSH agent, signing, hooks, attributes, filters, LFS, and current Git feature set. Commands use executable plus argument vectors and parse stable machine-oriented formats such as porcelain v2 and NUL-delimited output, never localized human status text.

### 21.5 Immutable status and concurrency

Every refresh produces an immutable Repository Snapshot containing HEAD OID, branch/detached state, Index checksum/generation, working-tree scan generation, path states, ahead/behind, in-progress operation, conflict stages, and provider timestamp.

Read operations can run concurrently and be cancelled. Mutations of Index, Refs, or Working Tree acquire a Repository Write Lease and carry expected HEAD, Index, and Repository Generation. A stale precondition causes recomputation or rejection rather than applying an old Diff to new state.

Refresh is triggered by Workspace and Git-metadata events, IDE operations, external clients, and explicit requests, then debounced/coalesced. Large repositories prioritize visible Projects and open Documents while retaining the last Snapshot during background refresh.

### 21.6 Diff Platform

A Diff Session is a Document Platform object containing left/right Resources and Snapshots, optional Base/Result, content type, encoding/EOL metadata, algorithm/options, hunks/line mapping, and available actions. It supports side-by-side, inline, Peek, navigation, Hunk/Line selection, syntax classification, synchronized scrolling, editable Result, and binary/large-file degradation.

ATSynEdit may implement text Diff Views but does not own Diff identity or algorithms. Lazarus Diff code is reusable only after validation against large files, repeated lines, Unicode, EOL differences, and incremental updates; algorithms remain replaceable.

### 21.7 Precise staging

Stage operates on saved Working Tree versus Index, never directly on an unsaved Live Document. Whole-file staging stages the disk version and explicitly reports excluded unsaved changes.

Hunk/line staging captures expected Index identity and Working Tree hash, builds a patch, and asks Git to apply it to the Index so attributes/filters and Git semantics remain authoritative. Unstage mirrors the process against HEAD. Any changed precondition invalidates the UI selection and forces refresh.

The initial product deliberately does not place editor-only content into the Index because Build, hooks, external tools, and disk would then observe different source without an explicit save.

### 21.8 Commit model

Commit surfaces simultaneously show Staged (Index vs HEAD), Unstaged (Disk vs Index), Unsaved (Live vs Disk), Untracked, Repository/branch, author/signing, and hook state. Commit defaults to Index only; Commit Staged, Stage Saved Changes and Commit, Amend, Sign-off, and signed commit are explicit commands.

Existing unsaved Documents do not block an Index-only commit but are clearly reported as excluded. Successful commit records the OID and refreshes the Repository Snapshot. Hooks execute under Git configuration, stream output through the Operation, and any resulting filesystem changes enter normal Document external-change handling.

### 21.9 Working-tree-changing preflight

Switch/checkout, pull, merge/rebase, cherry-pick, reset/restore, and stash apply/pop use one Preflight that checks unsaved Documents, staged/unstaged changes, in-progress operations, target Repository/files, and available save/stash/continue/cancel choices.

The default blocks branch switch or pull when related unsaved Documents exist. If the user saves and continues, Document Platform performs safe saves first. After Git mutation, clean Documents reload; Documents retaining local changes enter Base/Local/Remote merge; deletes, renames, and encoding changes are Resource events. Reopening the Workspace is never used to conceal coordination failure.

### 21.10 Merge Editor and RAD modules

The Merge Editor consumes provider-supplied Base/Ours/Theirs and exposes an editable Result. Accept operations and manual changes are Document Transactions. Completion validates unresolved regions, safely saves Result, stages it through the Provider, refreshes conflict state, and continues the parent Git Operation.

The platform does not infer the complete conflict model by reparsing marker text when Git Index stages already provide authoritative inputs.

Related `.pas` and `.lfm` conflicts are grouped as a RAD Module. The initial merge remains a verifiable text three-way merge followed by Pascal/LFM parsing and Designer validation; the IDE does not silently apply an unproven semantic LFM merge or reorder components.

### 21.11 Destructive operations

Commands use exact names such as Discard Unstaged Changes, Restore from Index, Restore from HEAD, Delete Untracked File, and Reset Branch rather than an ambiguous Revert.

Open text restoration preferably becomes a previewable Document Edit Transaction followed by safe save, preserving recovery/undo information. Closed/binary paths use exact provider restore. Untracked deletion is separate from Discard All and defaults to a recoverable system trash/location. Reset, Clean, and bulk discard show Repository, revision, and concrete paths.

### 21.12 History, Blame, and decorations

Repository views expose branches/tags, Commit graph/detail, comparisons, file history, Blame, incoming/outgoing, stash, and in-progress operations. Blame binds to a revision/Snapshot; mapped unsaved/new lines remain visibly Uncommitted rather than inheriting a nearby author.

Git history and IDE Document local history may share a Timeline projection but retain distinct provenance.

Editor decoration layers separately represent Live-vs-Disk unsaved edits, Disk-vs-Index unstaged edits, Index-vs-HEAD staged edits, conflicts, Blame, and Diff selection. Project/folder status uses Repository Snapshot aggregation without flattening rename/delete/conflict semantics.

### 21.13 Multi-repository operations

Workspace Fetch/Pull/Push or branch creation is a parent Operation with per-Repository children. The preflight shows targets, current/target branches, execution order, network work, and partial-success policy.

There is no atomic multi-repository commit or branch switch. Failure retains every Repository's actual state and never presents partial completion as a rollback.

### 21.14 Credentials, configuration, and forges

The IDE does not store Git passwords, tokens, or SSH keys. Git uses configured Credential Helpers, SSH agents, system keychains, and a controlled AskPass UI. Logs redact credentials in URLs, environment, and arguments.

System/global/repository/worktree Git settings are shown with effective value and provenance rather than copied into a conflicting IDE configuration database.

GitHub, GitLab, Azure DevOps, and similar pull-request/issue/CI functions belong to a separate Forge Provider associated with Repositories, not to core Git semantics.

### 21.15 Initial scope and invariant

Initial first-class Git support includes multi-repository discovery/status, Diff, file/hunk/line Stage/Unstage, Commit/Amend, basic branch/tag operations, fetch/pull/push, history/compare/Blame, stash, merge/rebase/cherry-pick state and conflict resolution, plus Worktree/Submodule recognition. Advanced interactive rebase, Bisect, rich Submodule management, and Forge integration can follow.

SVN can reuse the provider model and Lazarus CLI experience later without retaining Active Project or modal-form architecture.

The platform invariant is:

> Repository Registry owns repository identity; Provider executes VCS semantics; Document Platform owns Live content and write coordination; Diff/Merge Platform compares and merges Snapshots; Operations own processes and locks. Stage changes only the Index, Commit commits only the Index, and no VCS command silently overwrites an unsaved Document.

## 22. Approved package, component, and extension platform design

### 22.1 Verified Lazarus baseline

Lazarus already distinguishes `RunTime`, `DesignTime`, `RunAndDesignTime`, and `RunTimeOnly` packages in `components/buildintf/packageintf.pas`. For a design-time package, its package system generates a Pascal unit that calls `RegisterUnit` for eligible units and `RegisterPackage` for the package. Installation adds the generated package unit to `staticpackages.inc`, which participates in the Lazarus executable's uses list, and the package manager then offers to call `DoBuildLazarus`.

The Online Package Manager follows the same model: it downloads and opens packages, compiles them, marks design-time packages for installation, and reports that the IDE must be rebuilt. Global, online, and user package links locate `.lpk` files but do not provide an ABI-stable dynamic module boundary.

Therefore the rebuild is a consequence of Lazarus's static registration and linking model, not merely an installer UI decision. A general Delphi-BPL equivalent would additionally require the product to own FPC compiler-version compatibility, RTTI and class identity, exception and memory-manager boundaries, initialization/finalization order, widgetset ABI, and cross-platform unloading behavior. The initial product will not make that brittle ABI commitment.

### 22.2 Chosen strategy

The product retains the proven Lazarus static package and registration mechanism where real native design-time code is required, but changes the static link target from the entire IDE to a replaceable Designer Host profile.

The alternatives are rejected as follows:

- Statically linking packages into the main IDE preserves Lazarus behavior but retains whole-IDE rebuilds, restarts, and failure coupling.
- A universal native dynamic-package ABI makes installation fast but creates a permanent compiler, RTL, LCL, memory, and widgetset compatibility burden.
- Separating project, designer, and extension lifecycles preserves native control compatibility while keeping executable third-party code outside the main IDE. This is the selected design.

The separation is internal architecture, not three separate user-facing package managers. Users operate one Package Center.

### 22.3 One Package Center, three contribution lifecycles

Within package/component/extension management, the platform distinguishes three independently activated contribution types. This is narrower than the five product-operation asset classes defined in Section 32.1, which additionally include TyFPCode Core and Toolchains.

| Contribution | Activation scope | Execution location | Installation effect |
| --- | --- | --- | --- |
| Project Package | Project and `BuildContext` | compiler and resulting user program | changes the project's compile/link dependency graph |
| Designer Package | user-level default desired Designer Package set in the initial release | Designer Host profile | builds and atomically activates a new Host generation |
| IDE Extension | user or Workspace policy | isolated Extension Host, except declarative data | restarts or upgrades only the affected Extension Host |

A distribution may publish all three. For example, a component suite may contain a runtime `.lpk`, a design-time `.lpk` that registers controls and property editors, and an optional IDE extension providing commands or a wizard. Sharing a distribution and dependency metadata does not merge their process or activation lifecycles.

The initial user-level default Designer Package set is desired state, not a single universal binary. Each Workspace session resolves a compatible Designer Profile generation from it for the effective host OS/CPU/widgetset/toolchain context. Persisting a different desired package set per Workspace is a later capability.

### 22.4 Package identity, authority, and sources

An existing `.lpk` remains authoritative for its package name/version, files, dependencies, package type, compiler options, and other Lazarus-defined content. The IDE must preserve unknown XML fields and must not rewrite the file merely by opening or resolving it.

Resolved identity additionally records source identity, immutable revision or archive identity when available, content hash, toolchain compatibility, supported targets and widgetsets, license metadata, and declared contribution types. Declared dependencies and a particular resolved graph remain distinct concepts.

Initial acquisition providers are:

- local path and Lazarus global/user package links;
- Lazarus Online Package Manager metadata and archives;
- Git repository plus revision;
- local or remote ZIP/TAR archive;
- a future package registry through the same acquisition contract.

Downloaded and compiled artifacts live in content-addressed caches. A source checkout is not modified as an incidental result of inspection or installation.

### 22.5 Existing Lazarus package compatibility

The Lazarus `DesignTime` classification is broader than the new platform boundary: a package can register controls, property editors, project descriptors, menus, source editor features, or arbitrary IDE behavior. Package type alone is therefore insufficient to choose a process.

The Package Center derives and previews contributions using `.lpk` metadata, unit dependencies, registration metadata, compatibility manifests when supplied, and isolated compile/registration validation:

- Runtime packages become Project Packages.
- `RegisterComponents`, designer property/component editors, and supported designer registration APIs become Designer Package contributions.
- Code that depends on Lazarus menu, window, source-editor, or other IDE APIs is classified as a Legacy IDE Extension.
- A legacy IDE extension runs only when the required compatibility facade is implemented; otherwise installation reports the unsupported APIs and requires a port to the new Extension SDK.

The product promises unchanged Lazarus project/package files and strong Lazarus component/designer compatibility. It does not promise that every package written to modify the old Lazarus IDE can control the new Workbench without adaptation.

### 22.6 Resolution and reproducibility

The Package Registry maintains available sources and artifacts, while the Package Resolver produces a dependency graph for a specified toolchain, target, widgetset, and activation scope. Every resolved node includes provenance and explains why it was selected.

Opening an existing Lazarus project never creates or changes a lock file. The explicit **Resolve and Lock Dependencies** command may create `.tyfpcode/packages.lock.json`; new IDE templates create it by default. The lock file pins source revision/archive hash, content hash, resolved versions, and relevant toolchain/target context. It supplements rather than replaces `.lpk`, and Lazarus can ignore it.

Dependency changes are previewable Document Transactions where project/package files must change. No acquisition, update, or resolver operation silently mutates a Workspace.

### 22.7 Transactional installation and activation

Package installation is an Operation with durable phases:

```text
Acquire
-> verify provenance and content hash
-> unpack into content-addressed cache
-> inspect manifests and .lpk files
-> resolve the scoped dependency graph
-> compile and validate in isolated processes
-> build required runtime artifacts, Designer profiles, or Extension artifacts
-> health-check registrations and capabilities
-> atomically activate the new generation
-> refresh catalogs, diagnostics, and component inventory
```

Before confirmation, the UI shows packages added/updated/removed, transitive dependencies, contribution types, toolchain/target/widgetset compatibility, source, license, content hash, and phases that execute local code.

Failure before activation leaves the current package state and active processes unchanged. Failure after activation triggers generation rollback. Partially copied files or a partially updated desired package graph are never presented as an installed state.

Updates are explicit, previewable operations. They never automatically mutate a Workspace. Previous source and artifact generations remain available for rollback according to cache retention policy.

### 22.8 Designer Host profiles

A Designer Host profile is identified by a deterministic fingerprint over:

```text
host OS + CPU + widgetset + FPC/Lazarus toolchain
+ desired Designer Package dependency graph
+ package source/content hashes + effective build options
```

Installing or removing a design-time component compiles only a new Designer Host profile. It never recompiles or restarts the main IDE.

Activation starts the new Host generation, executes package registration, obtains the component/property-editor inventory, validates real component instantiation and rendering, and performs an LFM read/write smoke check. The main process then restores designer sessions from its authoritative versioned LFM snapshots and switches rendering to the new Host. The previous Host drains only after successful acknowledgement; otherwise it remains active and the new generation is rejected.

The user-level default desired package set chosen for the initial product does not prevent several cached profile binaries from existing for different compatible contexts.

### 22.9 IDE Extension model

Legacy design-time registration is not the new extension API. The Extension SDK is a versioned capability protocol built on the IDE's Command, Context, Workspace, Document, Diagnostics, Operation, Project, and View contribution contracts.

The main process may directly consume data-only declarations for commands, keybinding defaults, menu and toolbar placement, settings schemas, file types, templates, and view-container metadata. Executable Pascal or other native extension logic runs in an Extension Host and communicates through negotiated protocol versions. It cannot receive main-process object pointers or depend on the Workbench's concrete TyControls classes.

Extension activation is lazy and contribution-driven. A crash disables or restarts the affected host and preserves the main IDE and committed Document state. An IDE upgrade requires extension recompilation only when the negotiated SDK/protocol contract changes, not merely because the Workbench implementation or UI library changed.

The exact grouping policy for extensions may evolve from a shared host toward isolated hosts for unstable or conflicting extensions without changing the SDK contract.

### 22.10 Health, authoring, and diagnostics

Package Health reports at least missing sources, dependency cycles, duplicate unit names, incompatible PPU/compiler options, toolchain or ABI mismatch, unsupported target/widgetset, registration exceptions, component creation/render failures, extension protocol incompatibility, and stale/missing cached artifacts.

Package authors receive Workspace package nodes and an editor that preserves native `.lpk` XML, templates that separate runtime/design-time/test/docs/examples concerns, and a Package Matrix operation across selected toolchain/OS/CPU/widgetset contexts. Later product differentiation can add semantic-version assistance, Pascal API/ABI comparison, publish pipelines, and compatibility history without placing them in the initial critical path.

Component inventory is reported by the validated Designer Host generation rather than guessed from source text. Errors link to the exact package, dependency path, build record, registration phase, and host logs.

### 22.11 Trust and licensing boundary

The user decides whether an acquired package is trustworthy and accepts responsibility for code they install. The product does not promise a malicious-code sandbox for Pascal design packages, build scripts, tests, or extensions.

It still records and displays provenance, hashes, licenses, executable phases, and requested capabilities. Process isolation is required for crash containment, recovery, upgrade independence, and keeping native third-party code out of the main IDE, not as a claim that hostile code cannot affect the user's account or files.

GPL/LGPL and package-specific license obligations are tracked per reused source and distributed artifact. Reused Lazarus package/designer code must remain behind deliberate source and distribution boundaries reviewed before release.

### 22.12 Initial scope and invariant

The initial package platform includes native `.lpk` inspection and preservation, local/global/user/OPM/Git/archive acquisition, dependency preview and resolution, optional reproducibility lock files, project runtime dependencies, a user-level default desired Designer Package set, cached Designer Host profiles with atomic activation and rollback, declarative and out-of-process Extension SDK contributions, and actionable Package Health.

A public binary registry, general FPC BPL ABI, automatic semantic LFM migration, fully compatible emulation of arbitrary Lazarus IDEIntf plugins, and malicious-package sandboxing are not initial commitments.

The platform invariant is:

> Project packages, Designer packages, and IDE extensions share one discovery and management experience but retain separate activation scopes and execution lifecycles. Installing a component may rebuild a Designer Host profile, but it never rebuilds or loads native third-party code into the main IDE.

## 23. Approved Extension SDK, isolation, and compatibility-protocol design

### 23.1 Capability protocol rather than remote IDE objects

The Extension SDK does not expose Workbench controls, mutable IDE singletons, or remote proxies for Lazarus/Delphi-style IDE objects. Direct object access would recreate process coupling; transparent remote proxies would turn property access and callbacks into chatty RPC, obscure latency and cancellation, leak lifetimes, and invite distributed reentrancy deadlocks.

The selected design combines declarative contributions, immutable snapshots, asynchronous capability requests, provider endpoints, and version-preconditioned transactions.

This deliberately differs from Delphi's Native Tools API, which provides direct access to IDE objects and ties native package extensions to IDE versions. It adopts the reliability direction of modern out-of-process Visual Studio extensibility and the useful declarative-contribution/lazy-activation properties demonstrated by VS Code without copying either product's UI or language runtime.

Primary references:

- <https://docwiki.embarcadero.com/RADStudio/Florence/en/Extending_the_IDE_Using_the_Tools_API>
- <https://learn.microsoft.com/en-us/visualstudio/extensibility/visualstudio.extensibility/extensibility-models?view=visualstudio>
- <https://learn.microsoft.com/en-us/visualstudio/extensibility/visualstudio.extensibility/inside-the-sdk/remote-ui?view=visualstudio>
- <https://code.visualstudio.com/api/advanced-topics/extension-host>

### 23.2 Pascal extensions are independent executables

An executable Pascal IDE extension is compiled as a standalone program linked statically with the Pascal Extension SDK runtime. The IDE launches it with an authenticated local endpoint and negotiates only a wire protocol. It is not a DLL/BPL loaded by a shared native process.

| Extension form | Runtime deployment |
| --- | --- |
| theme, template, syntax, menu, or other data-only declaration | no extension process |
| Pascal extension logic | one dedicated process per activated extension |
| Designer Package | statically linked into a generated Designer Host profile |
| Language, Debug, Test, Build, or similar specialized Provider | dedicated service/adapter process behind its capability-specific protocol |

This avoids sharing FPC object layout, RTL, memory manager, exception machinery, initialization/finalization state, or concrete TyControls classes across a binary boundary. A compatible IDE update therefore does not require an extension rebuild merely because the main executable or UI implementation changed.

Dedicated processes cost more memory than a shared native host but give deterministic crash attribution, native-dependency isolation, simple teardown, and no unsafe dynamic unload. Declarative contributions and lazy activation control that cost. Future runtimes may group extensions only when their own runtime provides a safe module boundary; the Pascal ABI is not assumed to do so.

### 23.3 Manifest, contributions, and activation

An Extension Manifest declares at least Extension ID, publisher, version, supported SDK/protocol range, OS/CPU/toolchain constraints, platform-specific executable entry points, static contributions, activation rules, requested platform capabilities, extension dependencies, and state-schema version.

Static contributions include commands, menu and toolbar placement, default keybindings, settings schemas, project/file templates, file types, icons/themes, View Containers and tool-window declarations, and entry points for specialized Providers. The main IDE can validate and present these contributions without starting executable logic.

Activation rules use semantic conditions such as `onCommand`, `onView`, `onProjectKind`, `onLanguage`, `onDebugType`, and `workspaceContains`. Unconditional startup activation is rejected unless no narrower product event can express the requirement. Manifest declarations cannot execute code during IDE startup.

Contribution IDs are globally namespaced by Extension ID. Context expressions use the platform Context contract rather than executable callbacks, allowing the main process to evaluate visibility, enablement, and activation without synchronous extension calls.

### 23.4 Transport, handshake, and compatibility

The control plane uses schema-defined, framed asynchronous requests, responses, notifications, and streams over local IPC: Named Pipes on Windows and Unix Domain Sockets on Unix-like hosts. The initial control encoding is inspectable JSON. Large document snapshots, binaries, images, and high-volume streams use resource/snapshot handles, shared memory where justified, or separate data channels rather than base64 payloads in the control plane.

Activation performs:

```text
Hello
-> transport and Protocol Major/Minor negotiation
-> independent Capability-version negotiation
-> manifest/entry-point/session validation
-> Capability Lease grant
-> Activate
```

Every message carries Extension and Host Session identity, Request/Stream identity, Trace identity, cancellation/deadline data where applicable, and the relevant resource/version/epoch identity. Responses from an old Host Session or obsolete Document/Workspace/Debug epoch are discarded.

Compatibility is based on Protocol and Capability versions rather than IDE product versions. Within one stable Capability Major, changes are additive and fields are optional unless negotiated; unknown optional fields are ignored. Breaking semantics receive a new Major and the IDE may expose several Major adapters concurrently.

After SDK 1.0, the IDE supports at least the current and immediately previous stable SDK Major. Removal requires a diagnostic deprecation period covering at least one stable IDE release. Experimental capabilities have separate names/versions and require explicit opt-in; they cannot silently become requirements of an otherwise stable extension.

This follows the useful API-version compatibility direction documented for current Visual Studio extensions: <https://learn.microsoft.com/en-us/visualstudio/extensibility/migration/extension-compatibility?view=visualstudio>.

### 23.5 Platform ownership and capability access

Extensions consume or provide platform contracts; they do not receive mutable implementation objects:

- Document reads return a requested immutable version Snapshot. Writes are Edit/Workspace Transactions with expected versions and optional preview.
- Workspace and Project queries return immutable graph/configuration projections with provenance, not mutable project instances.
- Commands are selected and enabled by the main Context system, then handled asynchronously by an extension endpoint.
- Diagnostics carry Owner, Resource, Document/Build/Test version as applicable, severity, provenance, and explicit lifetime.
- Extension work is represented by Operations with progress, structured output, cancellation, parent/child relationships, and declared ownership of child processes.
- Build, Debug, Test, Language, Project, Filesystem, Source Control, or other Providers register typed endpoints and capabilities, not pointers to provider objects.

Hot document events are subscribed to explicitly, versioned, coalesced, and subject to backpressure. The platform does not broadcast every keystroke to arbitrary extensions. Dedicated language or debug protocols remain optimized boundaries rather than being flattened into one universal extension RPC API.

Extensions should use platform transactions for Workspace writes. If trusted extension code independently writes through OS APIs, the Document Platform treats the result as an external filesystem change and applies normal conflict/reload rules; it does not fabricate an internal transaction after the fact.

### 23.6 Remote View rather than remote TyControls

Extension-owned tool windows use a semantic Remote View consisting of a View Schema, serializable ViewModel, commands, validation, and observable model patches. The main Workbench renders the schema using its current Presentation implementation.

Initial semantic primitives cover layout, text, buttons, inputs, selection, list/tree/table, tabs, toolbar, progress, status, validation, and resource links. The protocol describes intent and state; it never contains `TTyForm`, `TTyButton`, handles to the Workbench widget tree, or extension-supplied native widget classes.

This preserves theme/DPI behavior, keyboard navigation, accessibility, docking/layout persistence, main-process context routing, and a recoverable unavailable/restarting placeholder when the extension fails. TyControls implements the Workbench renderer but is not part of the public Extension ABI.

Commands and ViewModel updates are asynchronous. Updates include expected model generation so an old result cannot overwrite newer user input. Large collections use paging/virtualization and stable item identity.

A future explicit Remote Canvas contribution may serve profilers, emulators, or other arbitrary visualizations, with clear accessibility, input, and performance trade-offs. It is not the default escape hatch for initial extension UI.

### 23.7 Lifecycle, health, and fault recovery

Executable extension state is modeled explicitly:

```text
Installed -> Resolved -> Enabled -> Activated
                     \-> Incompatible
Activated -> Deactivated / Updating / Crashed
Crashed -> Restarting -> Activated / Quarantined
```

The supervisor uses the OS process handle, transport state, request deadlines, and bounded health checks to distinguish exit, disconnect, overload, and hang. The UI thread never synchronously waits for activation or a capability response.

Registrations and resources created after activation are leased to Host Session/Generation. On disconnect:

- session-scoped dynamic registrations are revoked;
- uncommitted Edit Transactions have no effect;
- session-scoped diagnostics, decorations, and Remote View state are removed or replaced with an explicit unavailable state;
- extension-owned Operations follow their declared cancellation or durable-main-process handoff policy;
- static contributions remain discoverable but executable commands report that the extension is unavailable;
- Document, Workspace, layout, and committed platform state remain intact.

Automatic restart is bounded and uses backoff. A crash loop quarantines the executable contribution rather than repeatedly destabilizing CPU, memory, or the user workflow. Package Health shows extension generation, activation phase, exit/hang cause, recent logs, resource observations, restart attempts, and explicit Restart/Disable actions.

CPU, memory, IPC queue depth, request latency, startup time, and event backlog are observable. Resource limits first generate diagnostics and throttle/coalesce optional work; sustained failure can terminate and quarantine the process without blocking the main IDE.

Capability Leases document and negotiate platform access, aid compatibility and observability, and inform the user. They are not an OS security sandbox: trusted extension processes still execute with the user's account and may access resources outside platform APIs.

### 23.8 Atomic update and extension state

Executable updates use side-by-side Generations:

```text
start new Generation
-> negotiate and health-check
-> validate static and dynamic contributions
-> atomically route new commands/providers to it
-> stop routing new work to the old Generation
-> drain, transfer, or explicitly cancel old Operations
-> deactivate old Generation
```

If the new Generation cannot activate, routing remains on the old version. Update never leaves half of the extension's command/provider registrations active.

Extensions receive namespaced user and Workspace state stores with size/retention policy and explicit state-schema migration. Secrets use an OS-backed Secret Storage service and are never placed in normal settings, logs, traces, manifests, or Workspace state. Updating, disabling, and uninstalling define whether each state scope is retained or removed and preview any destructive removal.

### 23.9 Extension development and verification

The IDE must be a professional environment for developing its own ecosystem. The SDK includes an Extension project template, Manifest editor/schema, generated Pascal protocol bindings, an **Extension Development User Profile** isolated from the user's normal package/extension set, self-host launch/attach debugging, Remote View preview, Protocol Inspector/RPC trace, activation and resource timing, a mock Platform Broker, and contract-test fixtures.

Compatibility verification covers schema conformance, current/previous SDK Major, unknown optional fields, downgrade negotiation, activation cancellation, stale responses, disconnect during transactions, crash/hang/overload, update rollback, Remote View generation races, secret redaction, and provider-specific contract suites.

Initial stable SDK scope includes commands/context declarations, menu/toolbar placement, settings, templates, Document snapshot/read and transactional edit, Workspace/Project queries, Diagnostics, Output, Operations, basic Remote Views, and registration of specialized Provider endpoints. Arbitrary editor-control replacement, main-window object access, custom in-process UI, and native extension loading are outside the contract.

### 23.10 Invariant

The Extension Platform invariant is:

> The Manifest declares what an extension contributes and when it may activate; versioned Capability Protocols define how it cooperates with the platform; an independent process defines where executable extension logic runs. No extension receives main-IDE objects, shares an FPC binary ABI with the Workbench, synchronously blocks the UI, or bypasses Document Transactions when asking the IDE to change owned content.

## 24. Approved Workbench information architecture and window-system design

### 24.1 Product direction

The Workbench takes VS Code's layout and conventions, which most of its users already know, and adds what Pascal developers rely on and VS Code lacks: project groups as in Delphi's Project Manager, and the form designer as one Module tab with Code, Design and LFM views. It is not a VS Code clone: Lazarus behaviour wins where the two differ on Pascal work, such as F12 between code and form. Its product stance is:

> A Workspace-centric, document-first, RAD-aware professional Pascal workbench.

The default uses a title bar with menu and Command Center, an Activity Bar, a side bar, a tabbed editor area, a panel and a status bar. A Ribbon is available as a possible optional layout/contribution but is not the default.

The Workbench consumes Kernel and capability contracts. It does not become the owner of Workspace, Document, Build, Debug, Designer, or extension state.

### 24.2 Default spatial model

The default layout is:

```text
+- Title bar -----------------------------------------------------------------+
| [Ty] File Edit Build Run View Help   [ Search everything... ]  [][][]  - o x |
+--+-------------+-------------------------------------------+---+-------------+
|A |  Side bar   |  tab  tab* [tab]  tab              [|] ...| R |  Right side |
|c |  EXPLORER   |  ide > mainform.pas > TMainForm > Poll    | i |  bar        |
|t |  > section  |                                           | g |  (empty by  |
|i |  > section  |  editor, designer, welcome, rich text...  | h |  default;   |
|v |             |                                           | t |  Components |
|i |             +-------------------------------------------+   |  and        |
|t |             | Problems 2  Output  Terminal  [filter][x] |   |  Inspector  |
|y |             | panel content                             |   |  in Design) |
+--+-------------+-------------------------------------------+---+-------------+
| main  x1 !1  tyfpcode . Debug . x86_64-win64  FPC 3.2.2 | Ln 4, Col 6  UTF-8 |
+------------------------------------------------------------------------------+
```

This is a recoverable default, not a fixed product screenshot. Major regions can be resized, hidden, pinned, auto-hidden, floated, or moved to another Window. Narrow displays may collapse side regions without altering their logical placement.

The main title area contains product/window identity, the Command Center, layout and Operation access, and window controls. The status bar presents execution context; high-frequency commands are in the menu and the Command Center. Customizable command bars may use band layout but third-party packages do not automatically obtain permanent toolbar space merely by registering commands.

### 24.3 Four Workbench surface kinds

The Workbench distinguishes four surface semantics:

1. **Document View:** code, designer, LFM, Diff/Merge, package manifest, and other content with navigation, version, or editing semantics.
2. **Tool View:** Workspace, Search, Problems, Output, Terminal, Tests, Git, Call Stack, Inspector, and other projections/control surfaces over services.
3. **Overlay:** Command Center, Quick Open, completion, DataTip, Peek, notifications, and contextual menus. An Overlay does not enter the durable docking graph.
4. **Flow:** settings, project configuration, project creation, dependency installation, deploy, credentials, or hazardous-operation confirmation. A Flow is a dialog that waits for its answer, and Cancel leaves everything as it was. Work that runs on after the answer is an Operation and does not need the dialog.

Contribution metadata declares the surface kind. A tool window cannot masquerade as a Document simply to gain persistence or editor-space behavior, and a transient popup does not acquire layout identity.

### 24.4 Logical Layout Graph and Window system

The durable layout is a versioned logical graph:

```text
Window
`- Dock Root
   |- Document Split Tree
   |  `- Document Groups
   |     `- Document Views
   |- Tool Dock Regions
   |  `- Tool Groups
   |- Auto-hide Strips
   `- Floating Groups
```

A View is identified by stable Contribution ID, Instance ID, scope, placement constraints, and serializable view state. Layout persistence never serializes Pascal object addresses or a concrete control hierarchy.

The layout supports arbitrary horizontal/vertical document groups, several Views of one Document, docked/floating/auto-hidden/pinned tool groups, whole document groups detached into auxiliary top-level Windows, multi-monitor placement, per-monitor DPI, named layouts, import/export, and focus/navigation history per Window and group.

Every top-level Workbench Window participates in one Window Manager and Context system. Closing an auxiliary Window moves or closes its groups according to an explicit policy; it never implicitly closes owned Documents simply because a presentation container disappeared.

Private layout state is stored outside the repository under stable Workspace/User identity. Exported/shared layouts are explicit artifacts and contain logical placement rather than machine-specific absolute coordinates. Monitor topology is normalized, and missing monitors recover Windows into a visible work area.

Competitive references for document/tool windows, preview tabs, tab groups, named layouts, split editors, floating groups, and multi-monitor layouts:

- <https://learn.microsoft.com/en-us/visualstudio/ide/customizing-window-layouts-in-visual-studio?view=visualstudio>
- <https://docwiki.embarcadero.com/RADStudio/Florence/en/Split_Editor>
- <https://docwiki.embarcadero.com/RADStudio/Florence/en/Desktop_and_Layout>

### 24.5 Work Modes are reversible overlays

Built-in Work Modes are Code, Design, Debug, Test, Package, and Analyze. A Mode is a reversible overlay over the user's base Layout rather than a destructive Eclipse-style perspective or an unrelated replacement desktop.

For example, Design reveals Component Palette, Object Inspector, and Structure; a stopped Debug session reveals Locals, Call Stack, Watches, and Debug Console; Test reveals Test Explorer and Results. Leaving the Mode restores the exact pre-overlay base state. Views may be pinned as mode-independent, and users may save a named custom overlay for a Mode.

Automatic reveal never steals keyboard focus from the active Document. A mode transition reports which views it revealed and offers a direct restore when a user manually modifies the overlay. Mode state is derived from capability/session Context, not from which menu command last ran.

### 24.6 Document Workbench

Document Groups support Preview Tabs, pinning, close-others/right/saved operations, restore-closed, drag reorder and cross-group movement, top/left/right/multiline tab layouts, subtle project/file-type color identity, explicit unsaved/read-only/external-change/conflict states, tab search, and most-recently-used navigation.

Navigation results open in a Preview Tab unless the command or user requests a durable View. Editing, pinning, or explicitly opening promotes Preview to normal. A Group has at most one replaceable Preview View, preventing navigation from creating uncontrolled tab piles.

One Document may have several Views in one or several Groups. They share Document content, versions, save state, and platform undo history while retaining independent caret, selection, folding, viewport, zoom, and transient view state.

Closing a View is distinct from closing a Document. The final View close consults dirty/recovery state and may leave a headless live Document when an Operation or transaction still owns it.

### 24.7 RAD Module as a compound Document presentation

A `.pas` unit, related `.lfm`, and live Designer are presented by default as one RAD Module rather than three unrelated tabs. The Module offers:

```text
Code | Design | LFM
```

Code is an ATSynEdit-backed View, Design is a Designer Host remote-canvas View, and LFM is an expert raw-text View. Code and Design can appear side by side or above/below within the Module or in separate Document Groups while preserving one Module identity.

Creating an event through Object Inspector navigates or creates the method in Code without hiding Design. Component selection, property/event selection, Pascal declarations, and navigation are connected through typed Selection and Tracking identities. The user may still explicitly open `.lfm` as ordinary text.

Closing the Module evaluates both Pascal and LFM document/transaction state. A successful design edit is never treated as saved merely because the visible canvas has changed; the main Document Platform remains the authority.

This retains the useful Delphi unit/designer relationship while supporting simultaneous designer and code Views: <https://docwiki.embarcadero.com/RADStudio/Florence/en/Code_Editor>.

### 24.8 Navigator, Capability Rail, and Context Sidebar

The left Navigator initially provides Workspace Explorer, Physical Files/Logical Projects projection, Open Editors, Structure/Outline, Dependencies/References, and Favorites. The adjacent Capability Rail selects larger work areas such as Search, Source Control, Tests, and Packages instead of forcing every capability into the project tree.

The right side bar starts empty. Design mode reveals Object Inspector, Component Palette and Structure there, and the user may move any side view to either side. Views can be docked elsewhere, and the Inspector can pin its target so incidental editor focus changes do not discard a component investigation.

Component Palette is search-first and supports categories, favorites, recent controls, package provenance, and compatibility/health state, while retaining drag/drop and double-click creation.

`Active Window`, `Active View`, `Active Document`, `Selected Resource`, `Designer Selection`, `Debug Frame`, and `Inspector Target` are distinct Context values. The Workbench must not recreate a single global Current Object or Active Project through UI convenience.

Selection Service publishes typed, versioned selections and their provenance. Inspector providers choose applicable projections; they do not poll controls or infer semantic selection from keyboard focus.

### 24.9 Command Center and execution context

Command Center federates providers for commands, open/recent/Workspace files, current and Workspace symbols, Projects, Forms, components, tests, settings, templates/New Item, packages, help, and layouts. It ranks by typed query, active Context, recency, and explicit category without hiding disabled commands or their reason.

Query prefixes may accelerate expert use, but ordinary text search remains useful without memorizing a syntax. Durable Workspace text/reference search remains a Search capability with result identity and history, not a transient Command Center list.

The design extends the context-sensitive breadth of Delphi IDE Insight rather than merely copying a command palette: <https://docwiki.embarcadero.com/RADStudio/Florence/en/IDE_Insight>.

The status bar always shows the effective Startup Project, Configuration, Target, Toolchain and Launch Profile, as items that open the Command Center to change them. Current/active editor content never implicitly changes Build or Run targets. When only one choice exists the selector can collapse, but its effective value remains inspectable.

### 24.10 Results Shelf and Operation Center

The bottom Results Shelf contains Problems, Build, Output, Terminal, Search Results, Test Results, Debug Console, and Package/Extension logs. It is a collapsible Tool region, not a permanently consuming message pane.

Ordinary success does not auto-focus it. Build failure may reveal Problems without stealing editor keyboard focus. Debug-stop and Test-run reveal behavior is user/mode policy. Background and nested work appears in Operation Center with progress, cancellation, structured output, duration, and completed history.

Toasts communicate short-lived outcomes only. An issue requiring action belongs to Problems or Notification Center with stable identity. Blocking progress dialogs are prohibited except where the user must make a decision before the Operation can continue.

Status Bar projects branch/repository, diagnostics count, active Operations, language/designer/debug health, caret/selection, encoding, line endings, insert/overwrite/read-only state, and contextual actions. It is not a second output log.

### 24.11 Settings, keybindings, and Start Center

Settings use one searchable dialog rather than a deeply nested modal tree. A change acts at once so that it can be judged, and Cancel takes all of them back. Every value shows effective value, User/Workspace/Project/Configuration source and provenance, override relationships, the persistence target a change will affect, reset, and difference from defaults.

Keybindings are a page of the settings showing Command, key sequence, `when` expression, source, conflict, and override order. Toolchains, project/build configuration, package manifests, and Launch Profiles use the same provider-aware configuration-editor pattern rather than unrelated implementations.

Start Center offers recent Workspaces, open `.lpi/.lpg/.lpk` or Folder, clone Repository, create from Template, Toolchain status, Package Health, and Recovery Sessions. Opening an existing Lazarus project enters the editable Workspace immediately; indexing, dependency resolution, and Designer Host preparation continue in the background with explicit degraded state.

### 24.12 TyControls implementation feasibility and boundary

TyControls already provides appropriate Presentation primitives: `TTyForm` with title bar/content surface and cross-platform window/DPI behavior; TabStrip with close, reorder, scroll, keyboard, icon, multiline, and four-edge behavior; themed Tree/List/Grid/Menu/Toolbar/Status/Splitter controls; runtime theme/mode/density support; RTL; and a large vector icon set.

Relevant local implementation evidence:

- `D:\Projects\ty-controls\source\tyControls.Form.pas` defines `TTyForm` and its title/menu/surface integration.
- `D:\Projects\ty-controls\source\tyControls.TabStrip.pas` defines a page-independent tab-header engine with close, drag reorder, scrolling, keyboard, images, orientation, and multiline support.
- `D:\Projects\ty-controls\source\tyControls.CoolBar.pas` provides designable and draggable command-bar bands.
- `D:\Projects\ty-controls\source\tyControls.ControlBar.pas` explicitly implements toolbar band packing; its "dockable" terminology does not mean a professional IDE Docking/Document Well manager.

The source tree has no existing complete AnchorDocking/DockMaster-style IDE layout subsystem. The product therefore adds two deliberately separate layers:

- **Generic TyControls Presentation controls:** `TTyDockHost`, `TTyDockGroup`, `TTyDockOverlay`, `TTyAutoHideStrip`, `TTyViewFrame`, and enhanced Document Tab presentation/drag-drop primitives.
- **TyFPCode Workbench services:** logical Layout Graph, View Registry, Window Manager, Document Group Service, layout persistence/migration, mode overlays, selection/focus history, and Command/Context integration.

The first layer remains a reusable UI library. The second is IDE architecture. ATSynEdit is hosted only by Code Document Views and does not participate in docking, window identity, or persistence.

### 24.13 Invariant

The Workbench invariant is:

> Workbench layout stores and manipulates logical Window, Group, View, and Document identity rather than TyControls objects. Work Modes project reversible layout state and never destroy the user's desktop. Code, Designer, and LFM are views of one RAD Module. Active content never implicitly changes BuildContext or Launch Profile.

## 25. Approved code-editing, navigation, and refactoring design

### 25.1 Product and architectural decision

The code editor must feel like a native, high-performance professional Pascal editor, but the editor control must not become the architecture of the IDE. Three integration directions were considered:

1. **ATSynEdit-centric:** allow ATSynEdit to own the buffer, undo, search, completion, and editing commands. This is quick to integrate but cannot cleanly support cross-file refactoring, Pascal/LFM transactions, arbitrary multi-view state, or independent Search, Diff, Debug, and Source Control capabilities.
2. **Custom editor implementation:** build a complete text editor specifically for TyFPCode. This offers maximum control but spends years recreating input, selection, wrapping, folding, scrolling, IME, and large-file behavior that ATSynEdit already provides.
3. **Document Platform with an ATSynEdit Code View Adapter:** ATSynEdit owns immediate input and rendering while platform capabilities own durable and semantic state.

The third direction is selected:

```text
Keyboard / Mouse / IME
          |
          v
ATSynEdit Code View
  - pixels
  - carets and selections
  - viewport and local view state
  - immediate editing interaction
          |
          v
Code View Adapter
  - exact edit bridge
  - command bridge
  - coordinate conversion
  - decoration bridge
          |
          v
Document Platform
  - text and version
  - dirty/save/recovery
  - undo/redo
  - edit transactions
          |
          +------> Language Platform
          +------> Search / Diff / Source Control
          +------> Debug / Test / Designer
```

ATSynEdit remains the real interactive code control. It is not reduced to a screenshot surface, but none of its concrete Pascal objects appear in platform contracts.

### 25.2 Live text buffer and input path

The Document Platform owns every open text Document. An initial in-process text-buffer implementation may use one `TATStrings` instance behind the Document buffer interface, but the instance is created, versioned, observed, and disposed by the Document Platform rather than by an individual View. This is an implementation choice and is replaceable for specialized Documents or future buffer engines.

Local editing remains entirely in the main process and on the UI thread:

```text
ATSynEdit begins an editing command
-> Document begins a Local Edit Group
-> the platform-owned live buffer is changed
-> the edit bridge emits exact TextEdit records
-> DocumentVersion advances synchronously
-> attached Views are invalidated in the same UI dispatch cycle
-> language/search/diff/source-control consumers receive asynchronous change events
```

No IPC, parse, symbol lookup, or language-provider request participates in the typing critical path. A slow or failed Language Service can reduce semantic features but cannot delay input.

Edits initiated outside the active View use the reverse path:

```text
provider returns WorkspaceEdit
-> Document Platform validates versions, permissions, and affected resources
-> transaction commits atomically
-> the live buffer is updated with an Origin token
-> all ATSynEdit Views refresh without re-emitting the edit as local input
```

The Origin token and a reentrancy guard distinguish local editor input, transaction application, disk reload, recovery, and undo. Providers never receive mutable `TATStrings`, ATSynEdit, View, or Workbench objects.

An editing command has explicit begin/apply/end boundaries. The bridge records the pre-change range, deleted text, inserted text, originating View, command identity, caret state, and grouping metadata. An event that reports only changed line numbers is insufficient for the Document contract.

### 25.3 Platform undo and redo

ATSynEdit's built-in undo cannot be the authoritative IDE undo system because it cannot represent file creation/rename/delete, cross-file Rename, `.pas` plus `.lfm` changes, Designer event generation, project/package edits, or Replace in Files as one operation.

The Document Platform records forward and inverse Text Edits. The Workspace Transaction layer composes document edits and resource operations into one atomic undo unit. An undo unit may also capture initiating-View caret, selection, and viewport mementos without making those transient values part of shared Document content.

`Undo` and `Redo` are Command Platform commands resolved against the active editable Context. A cross-file undo either restores every resource or has no effect. It never succeeds on only the currently visible file.

ATSynEdit runs in an External Undo mode for platform-owned Documents. Its editing algorithms and caret calculations remain usable, but it does not keep a second authoritative history or intercept platform Undo commands. Read-only viewers and isolated non-platform use may continue to use native ATSynEdit undo where appropriate.

Undo grouping considers typed-character cadence, command kind, explicit transaction scope, IME composition, paste, snippet session, multi-caret action, formatting, refactoring, and Designer operation. Saving does not destroy undo history; it records a save point associated with DocumentVersion and content identity.

### 25.4 Required ATSynEdit adapter work

The current local ATSynEdit source is a strong rendering and editing base but exposes implementation limits that the TyFPCode adapter must not turn into product constraints:

- `TATStrings` has only `OnChangeEx` and `OnChangeEx2` ordinary change-listener slots, plus one block-change listener.
- assigning external `Strings` only stores `FStringsExternal`; it does not attach/detach editor event handling or create a multi-view notification relationship.
- fold caches are stored as hard-coded `Hidden_0`, `Hidden_1`, `FoldFrom_0`, and `FoldFrom_1` fields.
- the ATSynEdit documentation requires a host to call `Update(true)` on other editors after a shared buffer changes.
- `OnChangeDetailed` is declared on `TATSynEdit` and is invoked from thirteen editing paths through `UpdateCaretsAndMarkersOnEditing`, but it carries only four `TPoint` values and no deleted or inserted text, and it is a view-level event rather than a `TATStrings` event, so it does not fire for edits applied directly to a shared buffer.
- block-change notifications exist for several bulk operations, but some ordinary join/delete paths contain commented-out block notification calls.

Relevant local evidence includes:

- `D:\Projects\atSynedit\atsynedit\atstrings.pas`, `TATStringItemEx`, `TATStrings` change events, and block-edit operations;
- `D:\Projects\atSynedit\atsynedit\atsynedit.pas`, external `Strings`, `OnChangeDetailed`, and `EditorIndex`;
- `D:\Projects\atSynedit\doc\atsynedit.wiki`, shared-string, coordinate, editor-client, feature, and limitation documentation.

TyFPCode therefore maintains a deliberately contained ATSynEdit integration patch, with the intent to upstream generally useful changes:

1. a subscription-based, multicast exact-change observer with attach/detach lifetime handling;
2. begin/apply/end edit notifications carrying pre-change range, deleted/inserted content, Origin, command, and grouping identity;
3. reliable invalidation of every View attached to an external buffer;
4. per-View folding/hidden-state storage rather than a two-client cache limit. **This item is
   exempt from the blanket "small Adapter change, upstream contribution, or maintained patch"
   sizing in 31.3 and 31.14, and is not to be planned against it.** Fold and hidden state live in
   `TATStringItemEx`, a bitpacked record inlined into every line item
   (`atsynedit/atstrings.pas:95-121`) with exactly two client slots (`FoldFrom_0/_1`,
   `Hidden_0/_1`). Removing the two-client limit means either widening a per-line bitpacked record
   — a memory and cache-locality change to the hottest structure in the editor — or relocating fold
   state to per-View side storage and rewriting the render-loop reads at `atsynedit.pas:2894`,
   `:2909` and `:4629`. Sizing this item requires a measured memory-per-line and frame-time result
   against the large-file corpus 25.14 already mandates; an estimate without that measurement is
   not a sizing. Independently of sizing, the existing accessors **degrade silently rather than
   failing**: `GetLineFoldFrom` returns `0` and `GetLineHidden` returns `false` for a third client
   (`atstrings.pas:1046-1062`), `SetLineFoldFrom` and `SetLineHidden` discard the write with no
   `else` branch (`:1234-1260`), and `SetEditorIndex` performs no range check
   (`atsynedit.pas:6611-6616`). **The Code View Adapter must therefore fail loudly on a fold-client
   index above 1 rather than inheriting those accessors**, because a partial or regressed patch
   otherwise produces silently unfoldable Views, which 25.14 and the 25.17 invariant both exclude;
5. External Undo mode;
6. batched decorations with layer and generation identity;
7. the text, selection, caret, geometry, and change-query surface required by accessibility adapters.

The corrected `OnChangeDetailed` inventory does not retire items 1 and 2. Item 1 is still required because `OnChangeDetailed` is a single-subscriber property slot on one `TATSynEdit`, with no attach/detach lifetime handling and no buffer-level equivalent on `TATStrings`. Item 2 is still required because the event fires after `TATStrings` has already been mutated and carries no text, so a pre-read of the affected range from the handler cannot recover the deleted content; the four `TPoint` values reduce the range-tracking part of item 2 but never supply the changed text.

This patch does not contain Pascal completion, semantic navigation, refactoring, Workspace search, Git logic, or TyFPCode commands. Those remain capability providers above the Code View Adapter.

Before implementation commits to the buffer integration, a prototype must verify exact change coverage for typing, backspace/delete across line endings, paste, drag/drop, multi-caret, column edit, case conversion, line operations, snippets, IME composition, undo bypass, and externally applied transactions.

### 25.5 Multiple Views of one Document

One Document may have any number of simultaneous Code Views across Document Groups and top-level Workbench Windows. They share content, version, dirty/save/recovery state, and platform undo history while retaining independent:

- carets, selections, and multi-caret sets;
- folding and manually collapsed ranges;
- viewport, wrap mode, minimap, zoom, and visible margins;
- transient Peek, hover, search, and selection highlights;
- view-specific navigation and focus state.

A local edit is visible in all attached Views within the same UI dispatch cycle. View refresh does not create a second Document edit. A disposed View releases subscriptions and view state without closing the Document.

Diff/Merge panes, Peek editors, reference previews, and ordinary Code Views use the same adapter family but declare different editing permissions and navigation behavior. TyFPCode does not impose ATSynEdit's current two-client folding representation as a two-View product limit.

### 25.6 Coordinates, Unicode, and tracking

ATSynEdit caret positions use line plus an offset in `UnicodeString`; its documentation defines each `WideChar`, including a tab, as one text offset. The already-approved TyFPCode Document and Language contracts also use UTF-16 code-unit positions as their canonical line-relative coordinate.

The adapter provides explicit conversions among:

- UTF-16 Document positions;
- UTF-8 byte offsets used by source files and some FPC tooling;
- code points and grapheme clusters used by user-facing movement and deletion;
- logical character, tab-expanded visual column, and pixel coordinates;
- original, normalized, and encoded line-ending representations.

Carets, selections, and Text Edits cannot split a surrogate pair. User-visible left/right movement, deletion, and selection expansion are grapheme-aware where the widgetset permits. Tabs retain a UTF-16 length of one but map through the active tab policy for visual columns.

Tracking Points and Tracking Ranges carry gravity and DocumentVersion. They preserve bookmarks, diagnostics, breakpoints, search results, selections, folding, and navigation targets across edits or explicitly become invalid when a safe mapping is impossible. A consumer cannot treat a raw line/column from an old version as a current position.

### 25.7 Syntax, semantic styling, and decorations

A lightweight Pascal lexer runs in-process for immediate syntax color, bracket information, comments/strings, and basic folds. Versioned semantic tokens and inactive conditional-code ranges arrive asynchronously from the Language Platform.

Rendering uses a layered Decoration model rather than allowing providers to paint directly:

```text
lexical syntax
-> semantic classification and modifiers
-> inactive conditional code
-> references and search matches
-> diagnostics
-> source-control changes
-> breakpoint/current execution/coverage
-> selections and carets
```

Every decoration belongs to a provider, DocumentVersion or Tracking Range, layer, priority, and generation. Replacing one provider generation removes stale data without disturbing other layers.

The Code View Adapter maps generic decoration forms to ATSynEdit primitives:

- text attributes and range styling for lexical/semantic categories;
- gutter lanes for line numbers, folds, breakpoints, diagnostics, source changes, bookmarks, and coverage;
- micromap/minimap marks for search, diagnostics, changes, and execution;
- gaps and overlays for Peek, CodeLens-style information, and line-level annotations;
- hotspots for navigable symbols, URLs, diagnostics, and contextual actions.

Inline hints, CodeLens, and inter-line annotations never modify Document text. Features whose visual expression cannot be represented reliably by the initial ATSynEdit adapter may be deferred, but the provider-neutral Decoration contract exists from the first release.

### 25.8 Completion, signature help, and Quick Info

TyFPCode does not adopt the separate ATSynEdit completion component as the product completion platform. Completion is a Language capability rendered by a native Workbench Overlay.

A request includes Document identity and version, caret position, AnalysisContext, trigger kind/character, and cancellation identity. The UI may show Pascal keywords, snippets, and safe lexical candidates immediately, then merge version-matching semantic results from the Language Service.

Completion supports symbol category and provenance, icons, type and declaration unit, overloads, detail/documentation, filtering, fuzzy ranking, recent-choice weighting, commit characters, additional Text Edits such as adding a unit, and snippet tab stops. Ranking remains deterministic and explainable; telemetry or recency cannot hide an exact semantic match.

Responses for an old DocumentVersion, caret, or AnalysisContext are cancelled or discarded. A multi-caret completion is offered only when the same logically compatible edit can be applied at every caret; otherwise the UI explains why the action is limited to the primary caret.

Signature Help, Quick Info/Hover, diagnostic explanation, debugger DataTip, and F1 documentation use related Overlay infrastructure but distinct capability contracts and lifetimes. A Language Service outage preserves typing, lexical highlighting, keyword/snippet completion, and basic local search while clearing or marking stale semantic projections.

### 25.9 Navigation model

The initial professional navigation set includes:

- Go to Declaration, Definition, Implementation, Base, and Descendant;
- Find References and reference highlighting;
- Call Hierarchy and Type Hierarchy;
- Navigate Back/Forward and Recent Edit Locations;
- Workspace Symbol, Unit, Type, Form, Method, and Field search;
- Breadcrumb and optional Pascal Navigation Bar;
- Structure/Outline synchronized through typed Selection;
- method/section hopping and next/previous diagnostic/change/reference.

Navigation results carry target Document/resource identity, range, originating snapshot, semantic kind, provider, and optional relationship information. Opening a result normally uses the current Group's Preview View policy. Navigation history records semantic locations and Tracking Points rather than only raw file paths and line numbers.

Peek Definition, Implementation, and References display an embedded Code View without replacing the current editing context. A Peek result can be navigated, edited when permitted, or promoted into an ordinary Document View. Nested Peek behavior is bounded to avoid creating an invisible window hierarchy.

Visual Studio provides a useful competitive baseline for unified navigation history, navigation bar, references, Go To variants, Peek, hierarchies, enhanced scrolling, and CodeLens:

- <https://learn.microsoft.com/en-us/visualstudio/ide/navigating-code?view=visualstudio>

TyFPCode adopts the continuous-context principle but implements it through Pascal Language and Workbench contracts rather than editor-specific commands.

### 25.10 Code Actions and Pascal refactoring

Quick Actions is the unified contextual surface for fixes, code generation, refactoring, and relevant configuration actions. A lightbulb/gutter indicator is a projection of available actions, not ownership by ATSynEdit.

The target P1 Pascal set includes:

- semantic Rename Symbol;
- Extract Method and Extract Variable;
- Inline Variable and eligible methods;
- Change Signature;
- Introduce Constant, Field, Property, and local variable;
- add a missing unit and organize `uses` sections;
- implement inherited, abstract, interface, or forward-declared methods;
- complete class and method declarations/implementations;
- synchronize interface/implementation prototypes;
- create fields/properties/accessors from usage;
- create, repair, or navigate Designer event handlers;
- remove or repair stale LFM event references;
- Pascal-aware format selection, declaration, method, or unit.

Every action returns a versioned `WorkspaceEdit` or launches a typed Flow. It cannot modify a buffer or disk path directly. The preview shows textual edits, file/resource operations, Pascal/LFM coupling, warnings, and conflicts. A stale action is recomputed or rejected; it is not partly applied against newer source.

Visual Studio's Quick Actions demonstrate a useful common entry point for fixes, generation, and refactoring, including previewed rename/move operations:

- <https://learn.microsoft.com/en-us/visualstudio/ide/quick-actions?view=vs-2022>
- <https://learn.microsoft.com/en-us/visualstudio/ide/reference/refactoring-rename-move?view=visualstudio>

RAD Studio's editor establishes important Pascal/RAD expectations beyond generic Rename and completion: Code Insight, Class and Block Completion, code browsing, Live Templates, SyncEdit, To-Do Lists, bookmark stacks, prototype synchronization, structural highlighting, smart keys, and selection expansion:

- <https://docwiki.embarcadero.com/RADStudio/Florence/en/Code_Editor>

TyFPCode preserves these productive Pascal workflows while placing their semantics behind capability and transaction contracts.

### 25.11 Find, Workspace Search, and Replace

Find in the active Document is a lightweight Overlay with literal/regular-expression search, case and whole-word modes, selection scope, wrap, previous/next, replace one/all, highlight-all, search history, and selection of next/all matches as multiple carets.

Workspace Search is a separate platform capability. It searches the effective content of all live Documents, including unsaved edits, plus eligible disk resources. Scopes include Workspace, Project, folder, open Documents, file glob, resource set, and current selection. Include/exclude rules, ignore policy, symlink policy, encoding failures, binary detection, cancellation, and result limits are explicit.

Search results have stable result-set identity and store resource identity, matched snapshot/version, range, preview, and match kind. They remain in the Results Shelf, can be compared across searches, and track changes where safe.

Replace in Files first constructs a previewable Workspace Transaction. The user can include/exclude individual matches, review conflicts and read-only resources, and commit all selected replacements atomically. Unsaved Documents are never silently replaced from stale disk content.

ATSynEdit's Finder may be evaluated as an internal algorithm for single-View Find, but it does not define Workspace Search or Replace semantics.

Visual Studio similarly separates current-file find/replace from persistent Find/Replace in Files and a Results window:

- <https://learn.microsoft.com/en-us/visualstudio/ide/finding-and-replacing-text?view=vs-2022>
- <https://learn.microsoft.com/en-us/visualstudio/ide/find-in-files?view=visualstudio>

### 25.12 Professional Pascal editing behaviors

The initial editor experience includes multi-carets, column selections, smart Home/End, matching pairs, auto-pairs and surround, indentation, move/duplicate/delete/sort lines, case conversion, line and block comments, expand/shrink selection, linked editing, snippets with tab stops, SyncEdit, method/class/block completion, and configurable format-on-type/paste/save.

Language-neutral low-level actions use ATSynEdit algorithms through the Command Adapter. Pascal-sensitive actions are supplied by the Language Platform. Key sequences are resolved by the Command/Context platform; ATSynEdit's internal keymap is populated as a low-level execution map and is not the authority for shortcuts or `when` conditions.

Conditional compilation is evaluated against the exact AnalysisContext. Inactive regions are dimmed without deleting their lexical structure, and the user can inspect why a branch is inactive. A future alternate-context comparison may show how symbols and conditional regions differ across Target, Mode, widgetset, or defines without changing the active BuildContext.

Formatting returns Text Edits. Small selection/document formatting may apply directly under user policy; large or cross-document formatting presents a change preview. Formatting failure never leaves a partially formatted buffer.

### 25.13 Folding, bookmarks, tasks, and location history

The Language Platform supplies structural fold ranges for unit sections, types/classes/records, methods, nested blocks, exception blocks, conditional compilation, regions, and comments. Manual ranges and user-defined regions are also supported. Fold state belongs to a View and is stored as Tracking Ranges so ordinary edits preserve it where possible.

Bookmarks include quick numbered bookmarks, named persistent bookmarks, transient stack bookmarks, and Workspace-level bookmark navigation. A Bookmark tool can project current Document, open Documents, Project, or Workspace scope. Persistent bookmarks store resource identity and tracked semantic/location context rather than only a fragile line number.

TODO, FIXME, NOTE, HACK, and configured patterns feed a Task Catalog with label, priority, owner, project, context, completion state, and filters. Task comments are not compiler diagnostics and do not inflate error/warning counts.

Recent Navigate and Recent Edit stacks are distinct. Navigation history records deliberate semantic jumps; edit history records changed locations and coalesces nearby typing. Both survive View changes, and bounded persistent history may survive a clean restart under privacy settings.

RAD Studio provides a useful baseline for numbered and stack bookmarks and an editable/filterable To-Do workflow:

- <https://docwiki.embarcadero.com/RADStudio/Florence/en/Editor_Bookmarks>
- <https://docwiki.embarcadero.com/RADStudio/Florence/en/Code_Editor>

### 25.14 Large files and explicit degradation

ATSynEdit documentation reports fast large-text editing and testing with a 10M log, but this does not justify enabling every semantic and visual feature without limits. TyFPCode defines measured thresholds based on file bytes, line count, longest line, decoration count, language-analysis cost, and memory pressure.

Degradation may progressively limit word wrap, minimap, whole-file decorations, semantic analysis, reference highlighting, CodeLens/inlay information, expensive regex, and background indexing. Extremely large log-like content may open in a read-only or streaming Viewer mode.

The active level and reason are visible in the status area and Document information, with actions to retry or override within safe bounds. Degradation preserves responsive input, scrolling, local find, copying, and saving where editing remains enabled. The IDE never silently presents stale semantic results as current merely to avoid reporting degraded mode.

Representative repositories and generated sources are benchmarked for typing latency, frame time, initial display, search throughput, memory per View, and edit propagation. Product thresholds are based on those measurements rather than the existence of a nominal large-file feature.

### 25.15 IME, accessibility, bidi, and presentation limitations

ATSynEdit contains separate Windows, Qt, GTK2, and Cocoa IME adapters, but its local source and documentation reveal known risk: the Qt adapter comments that composition caret position is not reliable, and the Wiki records a GTK2 IME error. CJK composition, overwrite, cancellation, candidate-window placement, surrogate pairs, and multi-caret interaction therefore form an implementation prototype gate.

The ATSynEdit documentation also states that all lines have the same height, different fonts cannot be assigned to syntax parts, full right-to-left mode is unsupported, and Arabic support is limited. The initial Pascal source editor is consequently defined as an LTR code surface. Workbench UI RTL remains supported, but TyControls RTL capability does not imply editor bidi capability.

Accessibility cannot be assumed from the presence of an LCL control. The Code View requires adapters for Windows UI Automation, Linux AT-SPI, and macOS Accessibility that expose text ranges, Document version/change notifications, caret, selections, read-only state, visible lines, geometry, diagnostics, and supported editing actions without serializing the entire Document on every query.

Pre-release verification covers screen-reader navigation, high contrast, keyboard-only operation, focus and Overlay behavior, zoom, per-monitor DPI, CJK IME on supported widgetsets, emoji and surrogate pairs, combining characters, long lines, and accessibility behavior during completion, Peek, diagnostics, and refactoring previews.

Limitations that cannot be solved for the first release are documented as product constraints with a defined follow-up path, not hidden behind the fact that the editor renders ordinary Pascal source correctly.

### 25.16 Initial delivery boundary and failure behavior

The first professional Code Editing delivery includes:

- responsive editing, multi-caret, column selection, split and multiple Views;
- lexical and semantic Pascal styling;
- completion, signature help, Quick Info, and diagnostics;
- Go To variants, references, Outline/Breadcrumb, navigation history, and Peek;
- Rename and the common Pascal/RAD Code Actions listed above;
- formatting, snippets, SyncEdit, structural folding, bookmarks, and Task Catalog;
- Document Find plus Workspace Search and transactional Replace preview;
- source-control, breakpoint, execution, and diagnostic decorations;
- ATSynEdit-backed text sides for Diff/Merge;
- lexical degraded mode when the Language Service is unavailable.

CodeLens, richer inline hints, semantic/structural search, semantic Diff, alternate-AnalysisContext comparison, and advanced API-usage insight may follow, but their tracking, decoration, command, and provider contracts must not require an architectural rewrite.

If the Language Service exits, the editor keeps Document content and local editing intact, removes or marks stale semantic projections, reports degraded state, and reconnects to a new service generation. If a Code View Adapter fails, the View can be reconstructed from the Document snapshot and saved view state. No editor or language failure is allowed to corrupt the platform-owned buffer or silently lose a committed edit.

### 25.17 Invariant

The Code Editing invariant is:

> ATSynEdit owns code-view input, pixels, carets, selections, and viewport state; the Document Platform owns text, versions, save/recovery, and undo; the Language Platform owns Pascal meaning; Command/Context owns actions; Search, Diff, Debug, and Source Control own their domain results. No provider mutates `TATStrings`, no editor event synchronously waits for a language service, and no current ATSynEdit implementation limit becomes a TyFPCode product contract.

## 26. Approved Designer Platform and complete RAD interaction design

### 26.1 Product and architectural decision

The visual designer must present one coherent TyFPCode experience while retaining real Lazarus/FPC design-time behavior and third-party component compatibility. Three ownership models were considered:

1. **Designer Host owns all UI:** the Host renders the form, selection adornments, Object Inspector, component tree, and dialogs while the main IDE embeds a remote window. This maximizes direct reuse but produces a remote legacy IDE inside the Workbench, complicates focus/DPI/docking/accessibility, and makes ordinary selection feedback dependent on remote frames.
2. **Main IDE reimplements all design semantics:** the Host supplies only control images while the main process owns hit testing, layout, property rules, creation, and component actions. This gives a modern surface but recreates the Lazarus designer and cannot faithfully execute arbitrary third-party property/component editors.
3. **Host owns real design semantics; Workbench owns interaction presentation:** the Host contains real component instances, streaming, RTTI, layout validation, and design-time plugins, while the main IDE presents the canvas, adornments, tools, commands, and transactions.

The third model is selected:

```text
Main IDE / Workbench
  - TyControls Design Canvas
  - selection adornments and layout overlays
  - Object Inspector presentation
  - Component Palette and Structure
  - commands, keybindings, and typed Selection
  - Document transactions and undo
  - Pascal/LFM coordination
              |
              | versioned Designer Protocol
              |
Designer Host
  - real component instances
  - LFM Reader/Writer and streaming semantics
  - adapted TDesigner interaction algorithms
  - RTTI and property editors
  - component editors and designer mediators
  - parent/layout validation
  - actual design-time rendering
```

This is not a remote-desktop stream and not a distributed Pascal object model. Typed snapshots, opaque handles, prepared changes, and shared surfaces cross the boundary; `TComponent`, `TControl`, `TDesigner`, and property-editor instances do not.

The current Visual Studio Windows Forms architecture provides useful external validation: its out-of-process Designer runs real controls in a process matching the target runtime/platform and communicates with the IDE through a purpose-built design-time model rather than loading target controls directly into the IDE:

- <https://learn.microsoft.com/en-us/dotnet/desktop/winforms/controls-design/designer-overview?view=netdesktop-7.0>
- <https://learn.microsoft.com/en-us/visualstudio/ide/configure-windows-forms-designer-options?view=visualstudio>

TyFPCode retains existing Lazarus design-time compatibility inside the Host instead of requiring third-party control vendors to adopt a new main-process ABI.

### 26.2 Designer Session and revision model

Each logical Design View has a `DesignerSession`:

```text
DesignerSessionId
SessionGeneration
RADModuleId
LfmDocumentId
LfmDocumentVersion
DesignRevision
DesignerProfileId
Backend and Widgetset
Target DPI, theme/style, locale, and scale
```

`DesignerSessionId` survives a recoverable Host restart, while `SessionGeneration` changes whenever the backing process/session is recreated. No opaque object handle from an old Generation remains valid.

The lifecycle is:

```text
Closed
  -> Provisioning Host
  -> Loading
  -> Ready
       |- Gesture
       |- Property Edit
       |- Custom Editor
       |- Resynchronizing
       `- Degraded
  -> Disconnected
  -> Restarting
  -> Ready / Failed
```

Three revisions have distinct meanings:

- `LfmDocumentVersion` is the authoritative main-process version of the LFM text Document.
- `DesignRevision` identifies the Host's instantiated component graph and design metadata.
- `FrameGeneration` identifies the rendered visual output for a particular DesignRevision and surface configuration.

Every mutating request carries the expected Session Generation and DesignRevision. Every prepared change carries the base LfmDocumentVersion. Old frames may remain visible during refresh, but stale selections, properties, hit-test results, or prepared mutations cannot commit.

Session requests are asynchronous and cancellable. Provisioning or loading never blocks the Workbench UI thread. A Design View presents explicit Preparing, Ready, Degraded, Restarting, and Failed states instead of freezing a blank canvas.

### 26.3 Design object identity

Cross-process APIs never transmit native object addresses. The Host exposes an opaque, versioned reference:

```text
DesignObjectRef
  DesignerSessionId
  SessionGeneration
  DesignObjectHandle
  ComponentName
  ClassName
  OwnerPath
  VisualParentPath
  DesignRevision
```

The opaque Handle is valid only for one Session Generation. `OwnerPath` models `TComponent.Owner`, while `VisualParentPath` separately models the layout parent such as `TControl.Parent`; tools do not collapse these different relationships into one tree by accident.

Name, class, owner path, visual path, and operation-provided identity remapping allow selection and Inspector targets to rebind after serialization/reload or a normal rename. A Rename operation returns old-to-new mappings before the old handles are retired.

An optional TyFPCode sidecar may assign a durable stable design ID only to features that genuinely require persistence through ambiguous rename/reparent operations. Existing Lazarus projects remain fully designable without that sidecar, and the LFM format is not extended with hidden identity properties.

### 26.4 Rendering control plane and frame plane

Large BGRA frames are not serialized through ordinary JSON requests. The Designer connection has two coordinated data planes:

```text
Control plane
  schema messages
  revisions and acknowledgements
  scene and selection state
  property metadata
  commands, transactions, diagnostics

Frame plane
  shared-memory surfaces
  dirty rectangles
  frame fences and generations
  bounded compressed-copy fallback
```

The Host renders real controls into a shared surface. The main-process TyControls Design Canvas composites that surface with Workbench-owned background, pan/zoom/scroll, rulers, grid, selection handles, guidelines, measurements, drop preview, diagnostics, and lifecycle overlays.

Every `FrameReady` includes surface identity, FrameGeneration, DesignRevision, scale/DPI, dirty rectangles, and completion fence. Frames may be dropped or coalesced; mutation acknowledgements cannot. A frame older than the last accepted design commit is discarded or explicitly presented only as a stale last-known image while the next frame is pending.

The local target is 60-FPS Workbench-owned cursor/adornment interaction even if expensive third-party control rendering produces fewer frames. Pointer movement and resize previews must remain responsive under frame loss; the final bounds and committed image remain Host-authoritative.

TyRemote-style off-screen rendering is the default backend. Native widgetset-specific Designer Hosts remain a fallback when native child windows, controls, or widgetset behavior cannot be captured faithfully. Off-screen child-window composition, popups, transparency, custom painting, native handles, DPI, and input focus form a prototype gate before a backend is declared supported.

### 26.5 Semantic Design Scene and hit testing

In addition to pixels, the Host publishes a lightweight semantic scene:

```text
DesignScene
  root and client bounds
  component bounds and hit regions
  owner and visual-parent relationships
  z-order
  visibility and design-time availability
  selectable/movable/resizable/reparentable capabilities
  constrained axes and layout-control reasons
  anchor, margin, padding, and layout metadata
  nonvisual component positions
```

Scene snapshots and deltas carry DesignRevision and SceneGeneration. The Workbench uses the most recent matching Scene for immediate hover, provisional hit testing, drop targeting, accessible navigation, and adornment geometry. The Host validates any hit that results in a command.

Pointer-down behavior is therefore:

```text
Canvas performs local provisional hit test
-> selection feedback appears immediately
-> Host validates hit against the real designer graph
-> Host returns authoritative target and capabilities
-> Canvas confirms or corrects the provisional result
```

This avoids a synchronous IPC round-trip for every pointer motion without copying third-party designer logic into the main process. A custom designer may publish additional hit regions and semantic adornment anchors. Arbitrary Host-only decoration may also be supplied as a separate transparent rendered layer, but standard TyFPCode selection handles remain Workbench-owned.

### 26.6 Prepared design gestures

Move, resize, reparent, drag/drop create, continuous property changes, and other interactive changes use one gesture protocol:

```text
BeginGesture
  base DesignRevision
  selected objects and primary object
  operation kind
  pointer/keyboard origin

UpdateGesture
  ordered/coalescible sequence
  proposed delta

GesturePreview
  canonical transient bounds
  snap target and guidelines
  constraints and explanation
  transient frame revision

PrepareCommit
  base LfmDocumentVersion
  before/after serialized LFM
  semantic operation summary
  selection/identity mapping
  diagnostics and dependencies

AcceptCommit / AbortCommit
```

The Host changes real component instances in an isolated Working Revision so custom layout and rendering remain correct during the gesture. That Working Revision is not authoritative project state.

At gesture completion, the Host returns a `PreparedDesignChange`. The main Document Platform validates LFM/Pascal versions and commits the relevant Document/Workspace Transaction. Only then does the Host promote the Working Revision. If validation or commit fails, the Host aborts the prepared state and reloads the last accepted LFM snapshot if a local rollback is insufficient.

Every gesture has an idempotent Request ID. Pointer updates may coalesce, but begin/prepare/accept/abort are reliable and ordered. One drag produces one user-facing undo unit rather than one unit per pixel or Host `Modified` notification.

### 26.7 Designer Selection

Designer Selection is a typed platform selection rather than a `TList` stored in an IDE global:

```text
DesignerSelection
  SessionId / Generation / DesignRevision
  PrimaryObject
  SelectedObjects[]
  SelectionOrigin
```

The primary object is explicit and supplies the reference edge/size for commands whose meaning depends on one selected component. The Canvas, Structure, Object Inspector, Context Sidebar, and Command platform observe the same typed selection instead of polling focus or concrete controls.

Selection interaction includes click, modifier multi-select, rubber-band selection, overlap/depth cycling, `Esc` to parent, Tab/Shift+Tab traversal, selection from Structure, and selection of object-reference values from the Inspector. Host validation supplies the legal selection set for custom/nonvisual designers.

Optional design-only Lock and Hide states do not change runtime `Enabled`, `Visible`, or other LFM properties. Their default persistence is user-private session/Workspace state; promoting them to shared sidecar metadata is explicit.

Selection adornments communicate primary versus secondary object, inherited/read-only/locked state, constrained dimensions, unavailable components, and invalid or mixed DesignRevision. High-contrast and keyboard-focus forms do not rely on color alone.

### 26.8 Component Palette and creation

The current Designer Profile publishes a component catalog:

```text
ComponentDescriptor
  component type/class and registration name
  category/page and search keywords
  package/version/provenance
  icon and documentation identity
  visual/nonvisual kind
  allowed roots/parents and restrictions
  default bounds and default action/event
  widgetset/profile compatibility
  health/availability state
```

The Workbench renders the Palette with search, categories, favorites, recent components, provenance, package health, Drag/Drop, double-click creation, keyboard creation, optional repeated-create mode, and an immediately reachable Pointer tool. An unavailable component remains discoverable with an exact reason and Package Center action.

Creation itself remains Host-authoritative:

```text
drop/double-click component
-> Host validates root and proposed parent
-> Host constructs the real registered class
-> applies design defaults and registration hooks
-> obtains actual bounds/layout behavior
-> serializes a PreparedDesignChange
-> main process commits LFM transaction
```

A constructor, property setter, registration hook, or custom designer exception aborts the Working Revision, leaves no half-created component in the LFM, and produces a Designer Diagnostic tied to package, class, operation, and Host generation.

### 26.9 Structured component clipboard

The Host serializes selected components; the main process owns system clipboard integration. TyFPCode places a structured component format such as `application/x-tyfpcode-lfm-components`, a readable LFM-text representation, relative layout/parent metadata, package/class dependencies, and eligible resource references on the clipboard.

Paste asks the target Host to validate registered classes, legal parent, naming, cross-form references, widgetset restrictions, and required packages before it prepares the change. A conflict offers explicit remapping or installation rather than silently omitting components.

Cross-form copy/paste uses the normal LFM transaction path. Top-level component limitations and reference rewrites are reported before commit. The clipboard payload never contains process pointers or requires the source DesignerSession to remain alive.

### 26.10 Canvas and layout tools

Local Lazarus source confirms that `designer\controlselection.pp` already implements valuable grid/snap, dynamic guidelines, rubber-band and multi-selection bounds, move/resize, parent/child validation, relative coordinates, and `TDesignerMediator` support. `designer\designer.pp` and its dialogs provide alignment, sizing, scaling, mirroring, z-order, tab order, copy/paste, and design commands. TyFPCode reuses these semantics and algorithms inside the Host while replacing their presentation and transaction ownership.

The initial layout command set includes:

- align left/center/right and top/middle/bottom;
- distribute horizontally/vertically and equal spacing;
- equal width/height/both and center in parent;
- align/snap to grid and smart guidelines;
- bring/send forward/backward/front/back;
- reparent and change visual/ownership placement where legal;
- scale and mirror;
- Tab Order and nonvisual Creation Order;
- anchor/align editing and property reset/revert.

Guidelines cover component edges and centers, parent/container edges, equal spacing, margins/padding, standard spacing values, and baseline alignment when the control/designer can report a reliable text baseline. Overlays show the actual distance and snap reason rather than an unexplained colored line.

The Host remains the canonical snap/layout calculator. The Workbench may interpolate the last accepted preview for frame-rate smoothness but does not independently decide final bounds.

RAD Studio and the Windows Forms Designer provide useful behavior baselines for grids, guidelines/snaplines, margins, parent/container alignment, and keyboard positioning:

- <https://docwiki.embarcadero.com/RADStudio/Florence/en/Form_Designer_Options>
- <https://docwiki.embarcadero.com/RADStudio/Florence/en/Using_Design_Guidelines_with_VCL_Components>
- <https://learn.microsoft.com/en-us/dotnet/desktop/winforms/controls/walkthrough-arranging-controls-on-windows-forms-using-snaplines>

### 26.11 Layout Inspector and constrained geometry

The legacy Anchor Editor remains available through compatibility, but the primary TyFPCode surface is a nonmodal Layout Inspector that combines Position/Size, Align, Anchors, Anchor Sides, BorderSpacing, Margins/Padding, AutoSize, Constraints, Tab Stop/Order, and Z Order.

Anchors use a four-edge visual model and show whether each edge is related to the parent or a sibling, which sibling/edge is referenced, and the effective spacing. Multiple selection shows common, mixed, and inapplicable values explicitly.

When `Align`, AutoSize, container layout, constraints, or a custom designer controls an axis, the corresponding resize handle is constrained or disabled and exposes the cause, for example:

```text
Width is controlled by Align=alClient and the parent client area.
```

The designer must not accept a drag and then mysteriously snap the component back without explaining which property owns the layout result. A direct action can navigate from the explanation to the responsible property.

### 26.12 Structure and component hierarchy

The Structure tool defaults to visual-parent hierarchy and can show or switch to component ownership. It supports search by Name, Class, Caption/Text, and package; synchronized multi-selection and primary selection; in-place Pascal-aware rename; drag reparent; z-order; navigation to covered/nonvisible components; nonvisual groups; and inherited, modified, locked, unavailable, and package-provenance states.

Reparent and rename are commands with Host validation and Document transactions, not immediate tree-model mutation. The Structure tree displays provisional operation state and rolls it back if the Host rejects the target.

Visual Studio's Document Outline provides an appropriate baseline for navigating container hierarchy, selecting controls, and performing in-place component rename in a complex form:

- <https://learn.microsoft.com/en-us/visualstudio/designers/walkthrough-windows-forms-designer?view=visualstudio>

### 26.13 Object Inspector contract and experience

The Object Inspector is rendered with TyControls but consumes a Host-generated batch `InspectorSnapshot`:

```text
selected object identities
property path and display name
category, type, and semantic kind
typed current value
common/mixed/unavailable state
default/inherited/overridden/modified state
read-only or constrained reason
property-editor attributes
standard values and subproperties
editor kind and validation information
documentation/help identity
snapshot DesignRevision
```

The Inspector provides Properties/Events, categorized/alphabetical views, search, Modified Only, Favorites, default/inherited/overridden indications, Reset/Revert, multi-selection intersection, typed Mixed Value, property source/restriction explanations, and a pinnable Inspector Target distinct from keyboard focus.

Common values use native Workbench editors: text, number, Boolean, enum/set, color/font, component reference, path/file, multiline text/string list, collection summary, anchors/margins/border spacing, and image/icon resource summary. Presentation does not relocate parsing or validation authority into the main process.

Inspector snapshots and standard-value lists are batched, revisioned, cancellable, and cacheable. Scrolling an Inspector cannot generate one synchronous cross-process call per visible row. Expensive dynamic values are lazy with an explicit loading state.

### 26.14 Property-editor compatibility

Local `components\ideintf\propedits.pp` confirms the existing property-editor contract around `GetAttributes`, `GetValue`, `SetValue`, `GetValues`, `GetProperties`, `Edit`, multi-selection, value lists, subproperties, dialogs, and auto-update. These behaviors are adapted in the Host rather than reimplemented from raw RTTI in the Workbench.

For a common editor, the Host serializes editor attributes and typed values while the main Inspector presents a native TyControls editor. The final parse, validation, `SetValue`, and `Modified` behavior executes in the real Host property editor.

Continuous editors such as numeric scrub, color preview, or size adjustment use a Property Gesture: transient Host changes are throttled and previewed, but accepting the editor creates one prepared transaction. Cancel restores the before state.

For arbitrary third-party `Edit` implementations:

1. the Host captures a before LFM/component snapshot;
2. it invokes the real registered property editor;
3. a TyRemote Host may export an auxiliary remote window surface;
4. a Native Host may own a native top-level/modal window or system dialog;
5. completion is compared against the before state and wrapped as one PreparedDesignChange;
6. Cancel or main-process commit rejection restores/reloads the before snapshot.

Host-owned custom UI is a compatibility fallback, not the preferred Inspector experience. It never loads editor code into the main IDE and never gains direct access to Workbench objects.

### 26.15 Component editors and designer actions

Existing `TComponentEditor` default Edit behavior and verbs continue to execute inside the Host. The Host projects verbs as typed Designer Actions with stable ID, caption, group, enabled state/reason, default status, and danger level. The Workbench may present them in the Canvas context menu, Inspector action area, a component Smart Action badge, or Command Center.

Executing Edit or a verb is bracketed by a before snapshot and a prepared transaction. Multiple legacy `Modified` calls during one invocation do not create fragmented platform undo history.

Double-click behavior remains declared by the component/designer: default event, property editor, component editor, or no action. `F2` or Enter can invoke a declared inline edit property such as Caption/Text without redefining a component's double-click contract.

Custom form editors, `TDesignerMediator`, frames, and non-control designers remain Host extension points. Where the current implementation expects concrete Lazarus IDE globals, the Designer compatibility bridge provides the minimum capability adapter or records an explicit unsupported dependency rather than importing the whole legacy IDE.

### 26.16 Properties, events, and Pascal/LFM transactions

Ordinary properties may be LFM-only. Component Name, root Form/Class identity, event assignment, component-field declarations, inherited-form relationships, and design operations that add units or source code require coordinated Pascal/LFM changes.

Creating an event handler uses an atomic preparation flow:

```text
Inspector invokes an empty event
-> Host reports event property, type, and proposed assignment
-> Language Service resolves the owning Pascal class
-> Language Service proposes a unique compatible method and WorkspaceEdit
-> Host prepares the corresponding LFM revision
-> Document Platform atomically commits Pascal + LFM
-> Host accepts the new DesignRevision
-> Code View navigates to the method while Design remains visible
```

Selecting an existing handler uses Language Platform candidates, including signature compatibility and source location, followed by Host validation and the same transaction path. Clearing or renaming a handler likewise accounts for Pascal references and does not blindly delete a method that has other uses.

Renaming a component through Canvas, Structure, or Inspector is one semantic command. The Host validates the new component name and LFM state; the Language Platform prepares field/reference edits; the Document Platform commits them together. The same rule applies to root class and inherited-form changes.

Any failed or stale participant aborts the whole prepared operation. The product never leaves an LFM event pointing to a nonexistent method or an orphan Pascal method caused by a partially completed Designer command.

### 26.17 Platform undo for design work

Local Lazarus `TDesigner` contains grouped undo support, but its concrete history is bounded and tied to Host object/property operations. It may be retained only as an internal aid for transient rollback while adapting legacy algorithms; it is not the user-visible authority.

The main Document/Workspace transaction history owns design undo:

- one move/resize gesture is one unit;
- one multi-object property edit is one unit;
- one custom property/component-editor invocation is one unit;
- one multi-component paste is one unit;
- Name changes contain Pascal and LFM edits in one unit;
- event creation/assignment contains Pascal and LFM edits in one unit.

Undo first restores authoritative Documents/resources and then synchronizes the Host to the resulting LFM version. TyFPCode never calls Host-local Undo and then guesses what text should be written to disk.

Host operation summaries improve Undo labels such as `Move 3 controls`, `Set Anchors`, or `Create Button1.OnClick`, but summaries do not substitute for stored inverse Document/Workspace edits.

### 26.18 Concurrent raw LFM editing

Design and LFM text Views share the same main-process LFM Document. A valid newer LFM version causes the Host to load/rebuild a new DesignRevision and rebind selection where possible. The reload does not create a save or an undo entry of its own.

When in-progress LFM text is invalid, the Design View retains the last valid frame with an explicit stale-version overlay and Designer diagnostics. Mutating designer commands become unavailable because they would overwrite a newer invalid text version. Once the text becomes valid, synchronization resumes automatically or through an explicit retry.

Opening, viewing, switching Code/Design/LFM, provisioning a Host, or restarting a Host never rewrites or saves LFM. Only an accepted user design transaction changes the LFM Document.

If the Host's normal serializer produces a broader textual rewrite than the semantic operation suggests, the change preview and undo store the exact before/after text. Formatting stability is a verification target, but preservation is not achieved by silently bypassing Lazarus streaming semantics.

### 26.19 Missing components and data preservation

If an LFM references a component class unavailable in the active Designer Profile, TyFPCode does not skip the object and then save a reduced component graph. It also does not silently discard unknown properties, replace the form with an empty root, or claim the form is editable.

Code and raw LFM remain available. The Design View enters Unresolved/Read-only state with the missing Class/Unit/package information, relevant load error, candidate installed profiles, and Package Center actions. Switching/installing a profile may resolve and reopen the session.

The first release prefers refusing destructive visual editing over pretending to preserve an unknown subtree. A Missing Component Placeholder is introduced only after a prototype proves complete lossless preservation and round-trip of the entire unknown component subtree. This follows the approved decision not to invent a speculative lossless LFM AST before exhausting Lazarus streaming behavior.

### 26.20 Forms, frames, data modules, and inheritance

P1 design compatibility includes ordinary `TForm`, the default new-project `TTyForm`, existing custom Lazarus form bases, `TFrame`, `TDataModule`, nonvisual component design, inherited forms/frames, and designers mediated through existing Lazarus design-time abstractions.

New TyFPCode visual templates use `TTyForm`, but opening an existing `TForm` or third-party form does not migrate or replace its root class.

Inherited components expose origin, inherited/overridden state, edit/delete restrictions, and Revert to Inherited. Overrides remain normal LFM inheritance semantics. A user can navigate to the ancestor form or declaration through the RAD Module/Language Platform.

Data modules and nonvisual designers use dedicated surfaces. Nonvisual components may be shown in a component tray/lane with names, classes, creation order, and selection/Inspector behavior; they are not positioned as fake runtime controls on an ordinary form.

### 26.21 Design Target and preview matrix

A Designer Session always exposes its effective Design Target:

```text
Widgetset
OS and architecture
Designer Profile
DPI
theme/style
locale
scale
```

The Design toolbar/status projection keeps the target inspectable. A Win32 rendering is never presented as if it proves Qt, GTK, or Cocoa layout fidelity.

P1 permits one editable primary target at a time. Switching target/profile first commits or cancels the active Working Revision, provisions the matching Host, and reopens the same authoritative LFM.

P2 adds a read-only Preview Matrix, for example:

```text
Win32 100% | Qt6 100% | GTK 125% | Cocoa Retina
```

Several profile-specific Hosts may render the same LFM, but only one Primary Design Target may prepare mutations. Preview sessions report component-load, font, DPI, widgetset, and layout differences without racing to update the Document.

### 26.22 Host failure, profile update, and Safe Designer Mode

On Host exit, disconnect, timeout, or crash, the last frame may remain visible under a disconnected overlay. Code and LFM editing remain available; the uncommitted Working Revision is discarded; the latest accepted Documents remain untouched.

The supervisor reprovisions the same Profile, loads the latest committed LFM, and attempts to restore target, selection locator, viewport, and zoom. Repeated failure quarantines the Profile/session instead of restarting indefinitely.

Installing or updating a design package creates a new Designer Profile generation side by side. Existing sessions commit/cancel transient work, a new Host is health-checked, and sessions reopen against the new generation. Failure leaves the prior working generation active. The main IDE is neither rebuilt nor restarted.

Safe Designer Mode uses a minimal known-good profile, omits suspected third-party packages, exposes class/package/load diagnostics and logs, and retains Code/LFM access. It does not allow a missing-component form to be destructively resaved.

Design-time packages execute with the user's authority and trust. Process isolation provides lifecycle and failure containment, not a malicious-code security sandbox.

### 26.23 Accessibility and keyboard operation

Remote pixels have no inherent accessibility semantics. The main Design Canvas therefore exposes an accessibility tree derived from the version-matching DesignScene: form/frame/data-module identity, component role/name/class, bounds, selection/lock/inherited/unavailable state, parent/owner, applicable commands, and linked Inspector/diagnostic information.

Every core designer action is available through Commands and keyboard operation: traverse/select/parent selection, create/delete/copy/paste, move/resize, align/distribute, reparent, z-order, open Inspector/Event, Code/Design/LFM switching, and platform Undo/Redo.

Custom native Host windows use their widgetset accessibility. An auxiliary remote editor surface must expose at least window title, focus state, modal relationship, standard controls when available, and a reliable return/cancel path. An inaccessible third-party editor is reported as a component-editor limitation rather than attributed to the main Workbench.

High contrast, zoom, focus indicators, selection handles, touch/pen hit size, and color-independent inherited/locked/error states are verified independently from the form's runtime theme.

### 26.24 Designer Protocol surface

The initial protocol groups operations rather than exposing chatty object methods:

```text
Session
  Open / Close / Restart / SyncDocument
  Ready / Degraded / Disconnected

Rendering
  SurfaceCreated / FrameReady / DirtyRects
  SceneSnapshot / SceneDelta

Selection
  HitTest / SetSelection / SelectionChanged
  GetBounds / GetCapabilities

Gestures
  Begin / Update / PrepareCommit / Accept / Abort

Components
  Catalog / Create / Delete / Copy / Paste
  Reparent / ZOrder / InvokeAction

Inspector
  GetSnapshot / GetStandardValues
  SetProperty / Reset / InvokeEditor

Events
  GetCompatibleHandlers
  PrepareAssign / PrepareCreate

Diagnostics and health
  LoadFailure / ComponentException
  Logs / resource/performance observations
```

Inspector and Scene reads are snapshots/deltas, not one RPC per object/property. Pointer move, hover, intermediate frame, and transient preview traffic may be coalesced or discarded by sequence. Commit, delete, property set, event assignment, profile switch, and document synchronization are reliable, ordered, revision-checked, and idempotent.

Protocol schemas negotiate Designer capability versions independently from concrete Lazarus/FPC product versions. Unknown optional fields are ignored; unsupported required capabilities produce an explicit session compatibility error before a component graph is modified.

### 26.25 Initial delivery boundary

The first professional Designer delivery includes:

- `TForm`, `TTyForm`, custom form roots, `TFrame`, `TDataModule`, and inherited forms/frames;
- real third-party component construction and rendering in Designer Host profiles;
- TyControls remote Design Canvas with shared surfaces and semantic Scene;
- selection, move, resize, create, delete, copy, paste, reparent, and z-order;
- grid, guidelines, align, size, distribute, scale, and keyboard layout commands;
- Structure and nonvisual component presentation;
- native Workbench Object Inspector and Events surface;
- mapping of common property editors and Host fallback for arbitrary property/component editors;
- atomic Pascal/LFM event creation, assignment, and component rename;
- platform undo/redo and prepared design changes;
- raw LFM concurrency, invalid-text protection, and non-destructive missing-component behavior;
- Designer Profile activation, restart, health, logs, crash recovery, and Safe Designer Mode;
- semantic accessibility tree and complete keyboard command access.

Later delivery may add multi-widgetset Preview Matrix, richer Anchor/Layout visualization, design-time accessibility audits, explicit interaction preview, runtime UI capture, responsive-layout comparison, data-binding designers, and automated design-rule/layout suggestions. These additions use the same Session, Scene, Gesture, Inspector, and transaction contracts.

### 26.26 Invariant

The Designer invariant is:

> Designer Host owns real components, LFM streaming, RTTI, layout validation, property/component editors, and actual rendering; the main IDE owns Documents, typed Selection, Commands, Workbench presentation, transactions, Undo, and Pascal/LFM coordination. A Host may prepare a mutation but cannot write project files; the Workbench may present design semantics but cannot simulate third-party component behavior. Every mutation commits against explicit revisions, and no Host or package failure may damage the last accepted LFM Document.

## 27. Approved Terminal, Task, and External Tools Platform design

### 27.1 Product and architectural decision

TyFPCode requires a modern integrated terminal and repeatable automation, but those features must not collapse every development operation into an untyped shell command. Three models were considered:

1. **Everything is a terminal command:** builds, tools, tests, and automation all write command lines into terminal sessions. This is easy to expose, but execution is difficult to reproduce, dependencies are implicit, output is unstructured, and diagnostics and cancellation become terminal-screen heuristics.
2. **Everything is a Task:** even ordinary interactive shells and REPLs are modeled as task runs. This produces one configuration model but constrains long-lived interactive behavior and confuses a user's terminal session with repeatable automation.
3. **A shared Process Execution substrate with distinct domain concepts:** Terminal Sessions, Task Definitions and Runs, and External Tools share reliable process primitives while retaining different product semantics. Build, Test, Debug, Deploy, Git, and other domain capabilities may use the substrate but retain ownership of their domain models.

The third model is selected. The dependency direction is:

```text
Build / Test / Debug / Deploy / Git / Extensions
                         |
                         v
              Process Execution substrate
                  ^          ^          ^
                  |          |          |
              Terminal      Task    External Tool
```

The concepts have non-interchangeable meanings:

- **Process Execution** starts and supervises operating-system processes; it does not understand compilation, tests, debugging, or deployment.
- **Terminal Session** is a long-lived interactive PTY and shell experience owned by a user or an explicitly interactive operation.
- **Task Definition** is a declarative, repeatable, dependency-aware automation recipe.
- **Task Run** is an immutable, resolved execution plan and an Operation instance.
- **External Tool** is a user- or extension-contributed IDE Command backed by Process Execution or Task Platform behavior.
- **Build, Test, Debug, Deploy, and Git** own their domain semantics even when they reuse the same launch, stream, cancellation, and target infrastructure.

### 27.2 Process Execution substrate

The common execution request is a structured `ProcessSpec`, not a shell command string:

```text
ProcessSpec
  Executable
  Arguments[]
  WorkingDirectory
  EnvironmentDiff
  StandardInputMode
  StandardOutputMode
  StandardErrorMode
  Encoding
  TerminalMode
  ExecutionTargetId
  CancellationPolicy
  ResourcePolicy
  SecurityContext
```

`Executable` and `Arguments[]` are the default representation. TyFPCode never reconstructs or reparses an argument array as a shell string. A request uses a command interpreter only when its type explicitly declares `shell`, in which case the selected shell profile defines the interpreter and command-mode arguments.

The service returns a `ProcessHandle` and ordered lifecycle events:

```text
Prepared -> Starting -> Running -> Exited
                         |   |
                         |   +-> Cancelling -> Terminated
                         +------> Failed
```

The handle exposes process identity, process-tree identity, start time, state, output-stream state, requested and effective cancellation, exit code or signal, and target-specific failure details. Closing an Output or Terminal view does not imply that the process has exited.

Windows implementations use ConPTY for interactive sessions and Job Objects or equivalent verified process-tree tracking for owned child processes. Unix-like implementations use PTYs, process groups, sessions, and signals. Cancellation is a declared escalation policy rather than a single ambiguous Stop operation:

1. send an interactive interrupt when the process and terminal support it;
2. request graceful termination and wait for the configured interval;
3. terminate the owned process tree;
4. report children that could not be verified or terminated.

Standard output and error remain typed streams even when presented together. Chunks carry stream identity, sequence, timestamp, byte and decoded-text information, operation identity, and truncation state. The broker applies bounded buffering and backpressure so a runaway process cannot exhaust IDE memory. Consumers may request raw bytes when a tool emits a machine-readable protocol.

Resource policies may declare concurrency keys, output directories, ports, exclusive devices, memory or elapsed-time limits, and whether detached descendants are allowed. The Operation scheduler uses declared resources to avoid known conflicts without trying to infer arbitrary side effects from command text.

### 27.3 Terminal Session model

A `TerminalSession` owns interactive state distinct from an Operation's textual output:

```text
TerminalSession
  SessionId
  ShellProfileId
  ExecutionTargetId
  PtyHandle
  CurrentDirectory observation
  Environment origin
  Title / Icon / Color
  TerminalBuffer
  ShellIntegrationState
  Lifecycle and ownership
```

The initial product provides:

- detected and manually configured shell profiles for PowerShell, cmd, Git Bash, WSL, bash, zsh, and other installed shells;
- a user default profile and a separate Automation Profile for Task and Debug use, so personal startup scripts do not make automation slow or non-reproducible;
- multiple terminal tabs, horizontal and vertical split groups, reorder, rename, icon, color, and status;
- movement between the bottom panel, normal Workbench document groups, and secondary Windows;
- configurable new-session and split-session working-directory inheritance;
- bounded scrollback, search, command and buffer navigation, normal and rectangular selection, copy/paste, and safe drag-and-drop path insertion;
- URL, verified file, directory, and source-location links, including common `file:line:column` forms;
- keyboard-accessible link discovery and navigation;
- optional Shell Integration for current-directory detection, command boundaries, exit status, recent commands, command navigation, and contextual quick fixes.

Shell Integration is an optional capability with visible health state. Its injection mechanism, supported shells, and limitations are inspectable and it can be disabled per profile. Features fall back safely when command or current-directory detection is unavailable; the IDE does not scrape an arbitrary prompt and present the result as authoritative.

Running selected editor text in a terminal is an explicit command. Before transmission, the Flow shows or makes available the exact text, destination session, and shell-specific escaping. Dragging a file path inserts a correctly quoted path for the active shell rather than copying an unescaped filesystem string.

Workspace restoration records layout, profile, title, and last known working directory. It does not fabricate a live session after its process has died. Persistent sessions are a later explicit provider capability, such as a tmux-like or remote-session provider, and have an independently observable lifetime.

### 27.4 Terminal view implementation requirements

The Terminal Platform owns buffers, escape-sequence semantics, shell integration, session state, links, and PTY interaction. The Workbench implements a reusable terminal view with TyControls, provisionally named `TTyTerminalView`; a small bridge is used only where the terminal model needs a stable view boundary. TyControls is an ordinary presentation dependency, not the terminal architecture.

The terminal renderer must support the relevant VT/ANSI state machine without allowing output sequences to execute IDE commands. OSC 8 hyperlinks are parsed into link candidates. OSC title updates are constrained to terminal presentation. OSC 52 clipboard writes are disabled by default or require an explicit policy and user confirmation. Unknown and malformed escape sequences are bounded and cannot create unbounded parser state.

Prototype quality gates explicitly cover:

- CJK full-width and ambiguous-width characters;
- combining marks, grapheme clusters, surrogate pairs, and emoji sequences;
- IME composition and candidate-window placement;
- font fallback, ligatures where enabled, cursor shapes, and cell metrics;
- reflow after resize and correct full-screen terminal behavior;
- mouse-reporting applications and a reliable modifier for local selection;
- high contrast, color-independent statuses, zoom, and focus indication;
- a screen-reader-accessible terminal buffer, command navigation, links, and status announcements;
- high-volume output, bounded scrollback, and rendering latency.

Failure of any of these gates blocks declaring the terminal professional-quality even if ordinary ASCII command lines appear correct.

### 27.5 Task definition and configuration

Workspace tasks live in an optional sidecar such as `.tyfpcode/tasks.json`; user-level tasks live in user configuration. No Lazarus or FPC file is converted, and Lazarus can ignore the sidecar.

The schema is versioned and supports:

```text
TaskDefinition
  Id / Label / Description
  Type: process | shell | contributed
  Command / Arguments[]
  WorkingDirectory / EnvironmentDiff
  ContextExpression
  ExecutionTargetId
  Group and default-group role
  DependsOn[] / DependencyOrder
  Inputs[]
  PresentationPolicy
  ProblemMatchers[]
  Background and Readiness rules
  CancellationPolicy
  RestartPolicy
  DeclaredResources[]
```

`process` invokes an executable directly and keeps argument boundaries. `shell` sends a declared command through an explicit shell profile. `contributed` is resolved by an Extension or domain provider into a typed executable plan and must disclose its provider identity and permissions.

Task discovery may suggest definitions from `Makefile`, `fpmake`, package scripts, project metadata, or Extension providers. Discovery never executes a candidate and does not silently persist it into the Workspace.

Task groups such as build, test, run, clean, and deploy improve discovery and default shortcuts. They do not replace the semantic IDE commands. For example, `Build Project` invokes Build Platform; a task labeled as build remains a user automation unless a Build Provider explicitly contributes it as a build operation.

### 27.6 Dependency graph and resolved run plan

Tasks form an explicit directed acyclic graph. Dependencies may run sequentially or in parallel. Validation detects missing tasks, cycles, incompatible Execution Targets, resource conflicts, and unsupported contributed task types before launching the first process.

At invocation time, Task Platform creates an immutable `ResolvedTaskPlan` containing the exact definition revisions, variables, inputs, commands, arguments, directories, environment differences, targets, dependencies, presentation, matchers, and cancellation rules. Later configuration edits affect future runs only.

Failure policies include fail-fast, continue-independent-branches, and always-run cleanup nodes. Each node retains independent status, timing, output, diagnostics, artifacts, and cancellation result. A parent summary distinguishes failure, cancellation, skipped dependency, readiness timeout, and process-launch failure.

Tasks may invoke registered semantic IDE Commands through a typed command-task provider. Command invocation carries the Operation ancestry, and graph construction rejects cycles such as:

```text
Task A -> Build Project -> preBuildTask A
```

### 27.7 Variables, inputs, and secrets

TyFPCode supports typed, late-bound variables including:

```text
${workspaceFolder}
${projectDir}
${activeFile}
${selection}
${configuration}
${target}
${buildArtifact}
${toolchain:FPC}
${env:NAME}
${input:name}
```

Variable resolution produces a value plus type, origin, sensitivity, and target-path semantics. Path values are not treated as already-quoted strings. Before execution, users can inspect a resolved-plan preview containing the effective executable, argument boundaries, directory, environment differences, target, variable provenance, and hidden Secret positions.

Inputs support text, password, single or multiple choice, file/directory selection, project, Target, Build Configuration, and Extension-contributed structured pickers. Input collection uses Workbench Flow rather than nested blocking dialogs. Each input is evaluated once per resolved plan unless explicitly scoped per graph node, preventing order-dependent repeated prompts.

Secrets are obtained from a secret-storage capability, are not written into task files or ordinary history, and are redacted from rendered plans and logs. A provider cannot mark an arbitrary non-secret command field as hidden merely to conceal what will execute; executable identity and structural argument boundaries remain inspectable.

### 27.8 Task runs, Output, and diagnostics

Every task invocation is an Operation:

```text
TaskRun
  TaskDefinitionRevision
  ResolvedTaskPlan
  Node and ProcessHandles
  OutputStreams
  Diagnostics
  Artifacts
  Start / End time
  ExitResult
  CancellationResult
```

Noninteractive tasks normally render to an Output channel. Tasks requiring standard input, cursor addressing, full-screen applications, or an explicitly requested shell use a Terminal Session. Presentation policy controls reveal behavior, focus, clear or append, shared/dedicated/new surfaces, and panel or editor placement. Presentation changes visibility, not execution or result semantics.

Problem Matchers parse typed output and publish into the Unified Diagnostic Store with explicit owner, source, severity, file and range, message and code, related information, Task Run generation, and lifetime. A matcher retains the link back to the source output and supports target-to-local path mapping. Diagnostics from a completed or restarted background task are retired according to owner and generation rather than accumulated indefinitely.

Initial built-in parsers cover FPC, lazbuild, fpmake, GNU Make, common GCC/Clang location formats, generic regular expressions, and basic heaptrc locations. Multiline matchers have bounded state and time. A malformed regular expression or parser failure degrades only that matcher and is reported as a configuration diagnostic.

A background task has explicit readiness state:

```text
Starting -> Watching -> Ready -> Degraded -> Stopped
```

Readiness may be signaled by structured provider events, a bounded output matcher, a port/resource observation, or an explicit timeout rule. A running process is not automatically considered ready. Build and Debug hooks waiting on a background task wait for `Ready`, not merely for process creation.

Task Explorer shows definitions, origin, group, trust, last result, active runs, dependency graph, and commands to configure, run, rerun the same resolved plan when safe, terminate, reveal output, or inspect history. History records structure and result while respecting secret redaction and retention settings.

### 27.9 External Tools model

An `ExternalToolContribution` is a Command contribution backed by a ProcessSpec, a Task reference, or a provider:

```text
ExternalToolContribution
  Id / Title / Icon
  Origin: user | workspace | extension | imported
  Command / Arguments[] / WorkingDirectory
  EnvironmentDiff
  ContextExpression
  Input policy
  Output policy
  Presentation and terminal policy
  Menu / command-palette / shortcut placement
  Trust and permission requirements
```

Inputs may include the active file, selection, cursor location, Project, Build artifact, structured selection, or standard input. Outputs may be displayed, copied, stored as an Artifact, or proposed as a Document Edit. No external process may directly replace an open Document buffer through an editor-control reference. Applying generated text uses a previewable, version-checked Document Transaction and participates in platform Undo.

Detached tools are explicit. When a user selects detached execution, TyFPCode reports that it no longer owns reliable lifecycle or output and does not show a false cancellable Operation.

TyFPCode imports compatible existing Lazarus external-tool configuration into user-scoped settings. The importer maps macros, command, parameters, working directory, output behavior, and before/after relationships where semantics are unambiguous, and reports values requiring manual review. The runtime does not reuse Lazarus IDE global objects or window-coupled execution state.

Verified reusable behavior exists in Lazarus `ide/exttoolside.pas`, `ide/exttooleditdlg.pas`, `ide/exttooldialog.pas`, `ide/packages/ideconfig/exttools.pas`, and `ide/packages/ideconfig/exttoolsconsole.pas`: external-tool threads, before/after relationships, stdout/stderr distinction, registered output parsers, macros, running-tool enumeration, termination, waiting, and IDE/console presentation. These are compatibility and implementation references rather than TyFPCode architecture.

### 27.10 Domain hooks without semantic collapse

Build and Launch Profiles may reference explicit lifecycle hooks:

```text
preBuildTask
postBuildTask
preLaunchTask
postRunTask
postDebugTask
preDeployTask
postDeployTask
```

The owning domain controls when the hook is resolved and what happens on failure. Build Platform still creates the Build Plan and owns build diagnostics and artifacts. Debug Platform still owns process attach, breakpoints, stepping, and session lifetime. Test Platform still owns discovery and test results. A Task hook adds automation around the domain operation; it does not redefine that operation as a shell command.

The shared Operation ancestry makes hook activity visible as part of the parent build, run, debug, test, or deploy flow. Cancellation propagates according to the resolved plan and domain policy instead of abandoning unseen child processes.

### 27.11 Workspace execution trust

The customer accepts responsibility for packages and tools they choose to introduce, but TyFPCode must make execution authority transparent:

- opening a Workspace never executes its tasks or starts a shell;
- a shared task's first manual invocation presents its resolved command, origin, target, and relevant permissions;
- background auto-run requires an explicit grant tied to the task definition and invalidates or requires review after material changes;
- arbitrary `onOpen` execution is not supported by default;
- `onSave` automation must be explicit and declares debounce, reentrancy, concurrency, maximum-duration, and cancellation behavior;
- Extension-contributed types and variable/input providers show their Extension origin;
- detected tasks, terminal profiles in unsafe writable locations, and imported configurations remain suggestions until accepted;
- permission prompts describe the actual process, filesystem/target scope, and whether an interactive shell will execute.

Trust is not presented as a claim that native processes are sandboxed. Process isolation and job control provide lifecycle and failure containment; an authorized process normally has the user's operating-system authority.

### 27.12 Execution Target abstraction

P1 executes locally, but all execution contracts carry an `ExecutionTargetId`. An Execution Target supplies:

```text
ExecutionTarget
  Identity and capabilities
  Filesystem and path mapping
  Process launcher
  Shell profiles
  PTY provider
  Environment discovery
  Signal and cancellation semantics
  Port/resource mapping
  Artifact transfer
```

This boundary permits later WSL, SSH, container, remote-build, and CI-agent providers without giving Task, Build, Test, Debug, and Terminal separate remote-execution models. Unsupported capabilities fail during plan resolution; for example, a target without PTY support cannot silently turn an interactive task into redirected pipes.

### 27.13 Reliability, recovery, and observability

Execution infrastructure exposes logs and health independently from task output: process launch errors, PTY negotiation, encoding changes, output truncation, backpressure, signal delivery, process-tree cleanup, matcher failures, and orphan detection. User output is never polluted with internal debug chatter unless the diagnostic channel is requested.

On orderly IDE shutdown, owned interactive and task processes follow their declared close policies. The user sees active operations and can cancel shutdown, terminate owned processes, or explicitly leave detached processes. After an IDE crash, recovery reports processes that can still be verified but does not claim control without a valid provider handle and identity check.

A session or task output view may be recreated independently from its process. Conversely, losing a view does not lose the Operation record. Output retention and terminal scrollback are bounded separately.

### 27.14 Initial delivery boundary

The first professional Terminal, Task, and External Tools delivery includes:

- local Windows ConPTY and Unix-like PTY providers with reliable process-tree control;
- detected and configured Shell Profiles plus a separate Automation Profile;
- multiple terminals, split groups, panel/editor placement, search, links, working-directory behavior, and basic Shell Integration;
- Unicode/CJK/IME, resize/reflow, accessibility, and high-volume terminal quality gates;
- `process`, `shell`, and initial contributed tasks;
- sequential and parallel dependency graphs, cycle detection, frozen resolved plans, inputs, variables, and secret redaction;
- typed stdout/stderr, presentation policies, FPC/lazbuild/fpmake/Make parsers, generic Problem Matchers, and background readiness;
- Task Explorer, active operations, history, rerun, and exact termination state;
- user and Workspace External Tools plus compatible Lazarus external-tool import;
- Build and Launch Profile hooks with Operation ancestry and cycle guards;
- explicit local Execution Target contracts suitable for later remote providers.

Later delivery may add built-in WSL/SSH/container targets, persistent terminal providers, richer terminal quick fixes and command intelligence, a task-template marketplace, distributed execution, and CI-agent integration. These additions use the same ProcessSpec, TerminalSession, TaskDefinition, ResolvedTaskPlan, Operation, Diagnostic, and ExecutionTarget contracts.

### 27.15 Invariant

The Terminal, Task, and External Tools invariant is:

> Process Execution owns reliable operating-system process launch and lifecycle; Terminal owns interactive PTY sessions and their presentation; Task Platform owns repeatable dependency-aware automation; External Tools contribute explicit Commands; Build, Test, Debug, Deploy, Git, and other domain capabilities retain their semantics. TyFPCode never infers a shell command when an executable and argument vector exist, never auto-runs shared Workspace tasks merely because a Workspace opened, and never allows process output to mutate a Document except through a version-checked Document Transaction.

## 28. Approved Creation and Documentation Platform design

### 28.1 Product grouping without architectural conflation

Creating a project, adding an item, expanding a code snippet, generating a feature, reading symbol documentation, and learning how to use the IDE form one continuous product journey. They do not form one technical subsystem.

TyFPCode therefore defines two independent capability families in this section:

- **Creation Platform:** Project Templates, Item Templates, Snippets, Scaffolds, and code-generation plans.
- **Documentation Platform:** documentation sources and identities, contextual F1, API exploration, FPDoc workflows, search, rendering, and offline/version resolution.

They may share Catalog, Search, provenance, localization, trust presentation, and Extension contribution conventions. Neither platform depends on the other's implementation. A documentation example may request Creation Platform to prepare an example project, and a Template may link to Documentation, but those are typed Commands across capability contracts.

## 28A. Creation Platform

### 28.2 Creation architecture decision

Three creation models were considered:

1. **Directory copy and textual token substitution:** this resembles the current Lazarus Project Templates package and is easy to author. It cannot reliably express typed names, project-graph mutations, conflicts, provenance, upgrades, validation, or transactional rollback.
2. **Arbitrary native or script Wizard per template:** this provides unlimited flexibility but makes preview incomplete, makes installation equivalent to running code, and allows generators to mutate files and IDE state outside a common transaction.
3. **Declarative creation assets resolved to a Generation Plan, with isolated Provider extensions for complex cases:** ordinary templates are data; a complex Provider may calculate a plan in an Extension Host, but all effects are still disclosed and committed by platform-owned transactions.

The third model is selected. A template is input to planning; it is not itself authority to write the Workspace or execute a process.

### 28.3 Four distinct creation assets

Creation Platform exposes four related but non-interchangeable asset types.

#### Project Template

A Project Template creates a complete Project or Workspace starting point. Initial built-in families include TyControls GUI Application, Console Application, Pascal Library, Lazarus Package, Test Project, and Empty Lazarus-compatible Project.

It may generate standard `.lpi`, `.lpr`, `.lpk`, `.pas`, `.pp`, `.inc`, `.lfm`, resource, and user-selected auxiliary files. TyFPCode metadata remains optional sidecar data.

#### Item Template

An Item Template adds one or more semantically related project items. Initial types include Pascal Unit, `TTyForm`, LCL `TForm`, Frame, DataModule, Test Unit, Include File, Resource, and Package Unit.

Adding a form is a coordinated operation rather than a file copy:

```text
Create unit source
Create matching LFM
Insert the correct resource directive
Update Project Graph membership
Add required Package dependency when needed
Validate the LFM and root class through Designer Host
Open the Code/Design RAD Module views
```

#### Code Snippet

A Code Snippet expands within one Document. It supports expansion, Surround With, placeholders, linked placeholders, defaults, choices, Tab/Shift+Tab navigation, and Pascal-context filtering. It never writes arbitrary files or edits a Project Graph.

#### Scaffold or Recipe

A Scaffold applies a feature-sized, multi-file change to an existing Workspace, such as adding an interface/implementation/test set, a service module, a form workflow, a component-package skeleton, or serialization support. It expresses modifications as `WorkspaceEdit`, Project Graph transactions, and new-file operations. It does not receive direct editor-control or unrestricted filesystem mutation access.

### 28.4 Template package and manifest

A distributable template package contains a versioned manifest and ordinary source content:

```text
TemplatePackage
  manifest.json
  content/
  icons/
  previews/
  localization/
  README and license
  optional tests/
```

The manifest declares:

- stable Template ID, type, display name, description, author, license, and Template version;
- required TyFPCode Template API version;
- supported FPC/Lazarus versions, Pascal modes, operating systems, CPU Targets, and UI frameworks;
- typed parameters, defaults, validation, visibility, and localization;
- source selection, target naming, content transformations, and binary-copy rules;
- Project Graph edits, Package dependencies, and validation requirements;
- declared Post Actions;
- optional Extension Provider identity and requested permissions;
- icons, preview images, documentation, and source provenance;
- package signature and content hashes where available.

Sources are built-in TyFPCode assets, user-local packages, Workspace-local packages, installed Package/Extension contributions, Package Center sources, and imported Lazarus templates. Catalog identity includes source and version. A same-named template cannot silently replace another source; conflicts are visible and stable IDs, not display names, control selection and pinning.

### 28.5 Generation Plan

Every Project Template, Item Template, and Scaffold resolves to an immutable `GenerationPlan` before it can write:

```text
GenerationPlan
  TemplateId / Version / Origin
  ResolvedParameters
  CreateDirectories[]
  CreateFiles[]
  CopyBinaryFiles[]
  WorkspaceEdits[]
  ProjectGraphEdits[]
  PackageDependencies[]
  PostActions[]
  Conflicts[]
  Diagnostics[]
  ValidationSteps[]
```

Creation proceeds as a Workbench Flow:

1. select or search for a creation asset;
2. collect typed parameters with immediate validation;
3. resolve a Generation Plan against explicit Workspace and Project revisions;
4. preview the target tree, text diffs, dependency changes, conflicts, and Post Actions;
5. materialize the plan in a staging directory;
6. validate Pascal, LFM, Project Graph, filenames, paths, and declared provider rules;
7. commit files, Documents, and Project Graph changes through a transaction journal;
8. open the requested Project, Documents, or Designer views;
9. offer separately authorized restore, build, or run operations.

Template input types include Pascal identifier, unit name, class name, filesystem name, path, directory, choice, boolean, numeric value, Target, Package reference, and Secret reference. Values retain types through planning. A class name is not considered valid merely because it is representable as a string.

### 28.6 Conflict, path, and file safety

Plan validation prevents:

- `..` or absolute-path escape from the declared destination;
- symlink or junction escape during staging or commit;
- collisions on case-insensitive filesystems;
- operating-system reserved names and illegal characters;
- two operations resolving to the same target;
- textual substitution in binary content;
- silent overwrite of an existing file;
- partial Project Graph or Pascal/LFM pair creation;
- unbounded expansion, archive bombs, or unexpectedly large output.

Existing targets are classified as create, modify, identical, path conflict, graph conflict, or binary conflict. The user receives a file tree and diff before accepting modifications. A cancelled or invalid plan discards staging. Commit uses a journal and rolls back completed steps when a later step fails; any non-recoverable effect is reported precisely rather than hidden behind a generic creation error.

Generated text has declared encoding and line-ending policy. Existing-file edits preserve Document Platform encoding and line-ending semantics unless the preview explicitly changes them.

### 28.7 Post Actions and custom Providers

Post Actions declare intent rather than embedding arbitrary command strings:

```text
InstallPackage
RestoreDependencies
RunTask
BuildProject
OpenDocument
OpenDesigner
ShowDocumentation
```

Presentation-only actions such as opening a generated Document or Designer may follow a successful commit. Installing a package, restoring, running a Task, building, or launching requires separate authorization with a resolved operation preview. A template cannot label an opaque shell script as initialization and cause it to execute during creation.

A complex Extension Provider may contribute parameter schemas, validators, and plan calculation from an isolated Extension Host. It receives a constrained Workspace snapshot and returns a Generation Plan. It does not receive a TyControls control, ATSynEdit buffer, Project object, or unrestricted target-directory handle. Any later Process Execution follows the normal Task and trust contracts.

### 28.8 Default TyControls application

The first-party default GUI template creates a normal Lazarus/FPC project:

```text
TyControls Application
  project1.lpi
  project1.lpr
  unit1.pas
  unit1.lfm
```

The root form is `TTyForm`; the Project has the required TyControls Package dependency; `.lpi`, `.lpr`, `.pas`, and `.lfm` remain standard Lazarus-readable assets; and optional TyFPCode state lives only under `.tyfpcode/` sidecars. The generated Project is reloaded by Project Provider, and Designer Host using the selected Designer Profile must construct the real root component and validate the LFM before the creation transaction is considered healthy.

TyControls determines the content and dependency of this first-party template. It does not define Creation Platform architecture.

### 28.9 Lazarus creation compatibility and reuse

Local Lazarus source shows two different creation mechanisms:

- code-defined `TProjectDescriptor` and `TProjectFileDescriptor` implementations create projects, forms, frames, data modules, and start files;
- the optional `components/projecttemplates` package copies directory trees and substitutes `__VARNAME__` in text and filenames using `project.ini`, built-in `ProjName`/`ProjDir`, custom variables, recursion, and excluded extensions.

The directory-template engine in `components/projecttemplates/projecttemplates.pp` is sufficiently separable to preserve as a legacy compatibility behavior. TyFPCode wraps it behind `LazarusTemplateCompatibilityProvider`, redirects all output into staging, adds path, encoding, binary, size, and conflict validation, and emits a Generation Plan before commit. Imported templates retain their Lazarus origin and legacy substitution warnings.

Built-in project and item behavior in `ide/projectdescriptortypes.pas`, `ide/mainintf.pas`, and related descriptor units is useful generation knowledge, but much of the implementation directly calls `LazarusIDE`, `SourceEditorManager`, concrete dialogs, and global Project objects. TyFPCode reuses suitable source-generation logic and standard file content behind capability adapters; it does not load that global IDE object model into the stable main process.

A general bridge for arbitrary third-party code-defined Lazarus descriptors is deferred until the required legacy IDE API can be safely hosted, all writes can be captured, and modal/custom UI can be reconciled with the Extension isolation model. Descriptor execution is not silently treated as a declarative template.

### 28.10 Export, origin, and later upgrades

TyFPCode can export a working Project or selected subtree as a template without modifying the source Project. The export Flow chooses included files, derives safe replacement and rename rules, identifies generated/build artifacts to exclude, records Package dependencies, previews the produced template, and can instantiate it into a temporary location for validation.

An optional `.tyfpcode/template-origin.json` records Template ID, source, version, resolved non-secret parameters, generated paths, and initial content hashes. It does not make the template owner of future handwritten edits. Later template upgrades are explicit Recipes with three-way diff and conflict handling; installing a newer template package never rewrites existing Projects automatically.

### 28.11 Snippet Session and editor integration

Snippet insertion creates a platform-owned `SnippetSession`:

```text
SnippetSession
  DocumentVersion
  InsertedRange
  PlaceholderGroups[]
  ActivePlaceholder
  Defaults and Choices
  PascalContext
  CompletionState
```

Language Platform identifies the syntactic and semantic context and offers applicable snippets. Snippet Provider returns a declarative expansion. Document Platform applies the initial edit, owns all text and Undo, and maintains tracked placeholder ranges. The ATSynEdit adapter renders placeholders and translates Tab, Shift+Tab, selection, and typing into session commands. ATSynEdit does not own the durable snippet model.

Linked placeholder edits are controlled Document Edits. Escape, final acceptance, navigation outside the range, conflicting external edits, or an invalid Document version ends or degrades the session predictably. Multi-caret expansion is supported only when all target contexts resolve consistently; otherwise the preview reports the incompatible carets.

Allowed dynamic functions come from a typed registry, for example current Unit/Class/Method, filename-to-unit-name, Pascal identifier transformation, current selection, semantic Completion Picker, or unique-local-name generation. Snippets cannot embed arbitrary scripts. Semantic functions execute through Language Platform and remain subject to Document versioning.

Common Lazarus code templates and macros may be imported from the existing configuration, but TyFPCode does not preserve `TSynEditAutoComplete` as the owner. RAD Studio-style expansion, Surround With, jump points, context filtering, and optional completion at a placeholder form the interaction baseline.

### 28.12 Code-generation ownership

Creation Platform distinguishes:

- **Creation:** produces new files and graph nodes;
- **Workspace Transformation:** modifies existing Documents and Project Graph through explicit edits;
- **Generated Artifact:** writes declared build or tool output outside handwritten source ownership.

A generator cannot claim a whole existing source file through an ambiguous Regenerate command. Repeatable update support must use at least one controlled strategy: stable generated-region IDs, prior-content hashes, a three-way candidate diff, or semantic Pascal edits against identified syntax/symbol nodes. User-modified generated regions produce conflicts instead of silent replacement.

Designer event generation and component rename remain prepared Designer/Language transactions. Refactoring remains a Language Platform capability. Build-time generation remains part of Build Plan and declared artifacts. Creation Platform coordinates these capabilities but does not absorb their semantics.

## 28B. Documentation Platform

### 28.13 Documentation architecture decision

Three Help models were considered:

1. **F1 opens an online search or browser page:** inexpensive, but ambiguous, version-blind, dependent on network availability, and disconnected from Pascal symbols.
2. **Embed a general web browser:** improves presentation but still lacks authoritative symbol identity, Package/version selection, offline indexing, and structured IDE integration.
3. **Documentation Source Providers resolved through a versioned Documentation Graph:** Language Platform supplies exact Pascal identity; Documentation Platform selects matching sources and versions; a native viewer presents structured content and safe compatibility formats.

The third model is selected. A URL or display string is a possible result, not the identity of a help query.

### 28.14 Documentation identity and resolution

Documentation lookup uses a structured identity:

```text
DocumentationIdentity
  SymbolId
  QualifiedPascalName
  SymbolKind
  Signature / Overload
  PackageId / Version
  Unit
  FPC / Lazarus version
  LanguageMode
  Target
  Locale
```

F1 at a code position asks Language Platform to resolve the actual symbol and candidates under the active BuildContext. Documentation Platform queries exact identities and compatible versions. A unique result opens directly. Multiple valid packages, overloads, or sources produce a compact qualified choice. If no documentation exists, the Flow offers declaration, source, inherited-member documentation, related API results, or textual search.

The platform never merges unrelated `Create`, `Clear`, or other common identifiers merely because their display text matches. Remembered disambiguation is scoped to symbol/package/version context rather than a last raw keyword.

### 28.15 Documentation sources and manifests

Initial sources include:

- FPC RTL and FCL official documentation;
- Lazarus and LCL documentation;
- TyControls documentation;
- installed Package FPDoc or source documentation;
- Workspace Project documentation and Pascal comments;
- TyFPCode user and Extension documentation;
- compiler diagnostic and directive help;
- CHM, LHelp, HTML, and Markdown compatibility sources;
- optional version-matched official online sources.

A `DocumentationSourceManifest` declares Provider, Package identity and version, locale, symbol mapping, format, local or online location, content hash, license, trust/origin, update policy, and compatibility range.

Sources remain attributed. Workspace docs, installed Package docs, FPC/Lazarus docs, cached official docs, and online pages are not silently concatenated into an apparently authoritative answer. The viewer displays source, version, target applicability, and fallback reason and allows switching among valid sources.

### 28.16 Help surfaces

One Documentation Platform supplies:

- short summaries in editor Hover and Quick Info;
- full context-sensitive F1 help;
- Documentation Search and Command Palette results;
- API Explorer;
- extended Completion and Signature Help detail;
- Explain Diagnostic from Problems and build output;
- component and property help from Designer and Object Inspector;
- Settings, Commands, shortcuts, Workbench views, and Extension help;
- Package Center API and migration documentation.

API Explorer projects Language Platform's Symbol Graph as Package -> Unit -> Type -> Member with signatures, visibility, inheritance, declaration/source, documentation, examples, and navigation/referral commands. It does not create a second Pascal parser or independent type index.

Compiler diagnostic help first uses stable diagnostic code and toolchain version when available. For legacy text-only messages it uses a normalized, version-aware matcher and shows the matching basis. Failure to find an explanation does not rewrite the compiler's original diagnostic.

### 28.17 Native documentation viewer and content safety

The TyControls Workbench presents structured documentation with contents, headings, anchors, signatures, parameters, return values, errors, inheritance, related symbols, examples, provenance, history, pinned tabs, side-by-side editor placement, zoom, theme/high-contrast support, and a semantic accessibility tree.

HTML compatibility content is parsed and sanitized in an isolated Documentation Worker. JavaScript is disabled by default; content cannot access arbitrary local files, invoke IDE Commands, write Documents, or start processes. External links disclose their destination and open according to user policy. Internal `symbol:`, `source:`, `command:`, or package links are capability-checked structured actions rather than browser protocol escape hatches.

The built-in viewer is not a general-purpose browser. Pages that require a full browser open in the configured system or in-app browser with a clear origin transition.

### 28.18 Offline-first and version policy

Documentation resolution prefers:

1. exact Workspace or Package documentation for the resolved symbol;
2. exact local Toolchain and installed-Package documentation;
3. version-matched cached official documentation;
4. version-matched online official documentation;
5. newer or older online documentation with a visible mismatch warning;
6. declaration and source fallback.

This order is especially important for FPC, Lazarus, widgetsets, and third-party components whose APIs differ by installed version. A user may change the preference, but the viewer never hides version mismatch.

Index construction, CHM/HTML/XML parsing, and full-text extraction run in an isolated Documentation Worker with bounded resources and content hashes. Index generations are switched atomically. A malformed documentation package degrades its source and produces a health diagnostic without corrupting other sources or blocking the main IDE.

Search combines exact qualified-symbol lookup, prefix/fuzzy symbol search, and full-text document search. Code identifiers remain language-invariant while titles and descriptions can be localized. Results show symbol kind, Package, version, locale, and source.

### 28.19 FPDoc as a first-class workflow

FPDoc combines Pascal unit interfaces with package-oriented XML description files and produces cross-referenced output. TyFPCode treats that model as a native Pascal documentation workflow rather than only exposing an external command.

The platform provides:

- bidirectional navigation between a Pascal symbol and its FPDoc element;
- structured editing for short description, description, errors, topics, and related references;
- diagnostics for missing documentation, orphaned elements, stale signatures, broken cross-references, and duplicate mappings;
- skeleton creation or update for selected Units and Packages;
- local preview using the active Document revisions;
- documentation coverage views by Package, Unit, type, and public member;
- Package/Project Documentation Profiles;
- formal `fpdoc` builds through Process Execution with logs, diagnostics, and Documentation Artifacts;
- validation of cross-Package references and target/version context.

An optional `.tyfpcode/docs.json` records documentation profiles, inputs, cross-reference sources, output formats, and preview settings without changing existing FPDoc XML or Lazarus Project files.

The local Lazarus Help system already maps source positions through CodeTools to Pascal help contexts, finds FPDoc files, supplies RTL/FCL/LCL databases, handles compiler-message and keyword help, and registers Help Databases and Viewers. TyFPCode reuses compatible formats, lookup knowledge, and parsers where separable. It replaces the global `HelpBoss`/IDE-control chain with Language Platform Symbol IDs, Documentation Source Providers, and capability-routed presentation.

### 28.20 Documentation examples and creation handoff

Examples can be copied, inserted into the active Document, opened as a Scratch Document, or requested as a new example Project. Insert uses a Document Transaction; example-project creation uses a Generation Plan; running an example uses Build/Run Platform and explicit execution authorization.

Documentation content itself has no execution or Workspace-write authority. A malicious example or imported document cannot convert a rendered code block into an automatic command.

### 28.21 Initial delivery boundary

The first professional Creation delivery includes:

- first-party TyControls GUI, Console, Library, Package, Test, and Empty Project templates;
- `TTyForm`, `TForm`, Frame, DataModule, Unit, Test Unit, Include, Resource, and Package Unit item templates;
- Template Package manifest, Catalog, search/filter, version, origin, and localization;
- typed parameters, immediate validation, resolved Generation Plan, tree/diff preview, staging, validation, transactional commit, and rollback;
- Package dependency and Project Graph edits;
- compatible Lazarus directory-template import and export of a working Project as a template;
- expansion and Surround snippets, placeholders, choices, context filtering, and common Lazarus code-template import;
- a declarative Scaffold Provider API and isolated plan calculation.

The first professional Documentation delivery includes:

- FPC RTL/FCL, Lazarus/LCL, TyControls, installed Package, and Workspace sources;
- Symbol-ID-based Hover, F1, documentation search, and native Viewer;
- API Explorer backed by the Language Symbol Graph;
- compiler diagnostic, Object Inspector, Designer, Settings, and IDE context help;
- FPDoc symbol mapping, structured editing, skeleton update, diagnostics, preview, coverage, and formal build;
- offline index, version selection and mismatch warnings, source fallback, and safe CHM/LHelp/HTML/Markdown adapters.

Later delivery may add private/team template feeds, a broader template marketplace, explicit template-upgrade Recipes, advanced semantic Scaffolds, multi-version remote documentation repositories, documentation quality policies, API change reports, and shareable interactive tutorials. These additions use the same Creation Asset, Generation Plan, Documentation Identity, Source Manifest, Symbol Graph, Document Transaction, Project Graph, and Operation contracts.

### 28.22 Invariant

The Creation and Documentation invariant is:

> Project Templates, Item Templates, Snippets, and Scaffolds are distinct creation assets. Every filesystem or Project mutation is first represented as a reviewable Generation Plan, validated in staging, and committed through platform transactions; a Post Action never hides automatic execution. Snippets edit through Document Platform rather than an editor control. Documentation resolves exact Language Platform Symbol IDs, Packages, and versions rather than guessing from cursor text, and documentation content has no authority to execute processes or bypass transactions to modify a Workspace.

## 29. Approved Performance and Runtime Diagnostics Platform design

### 29.1 Product and architectural decision

Debugging and performance diagnosis are related but answer different questions. Debug Platform explains why execution stopped and exposes current program state. Performance and Runtime Diagnostics explains where time, CPU, memory, allocations, waits, and other resources were consumed and how they changed over time. The latter must support optimized builds, launch, attach, imported production traces, and offline postmortem analysis without requiring a live Debug Session.

Three architectures were considered:

1. **Place all diagnostics inside Debug Platform:** this gives one launch surface but couples collection to a debugger, poorly supports Release profiling and imported traces, and confuses breakpoint state with statistical observations.
2. **Build one proprietary cross-platform profiler:** this offers a uniform implementation only by recreating ETW/WPR, Linux perf, Instruments, heap tracking, platform permissions, symbol formats, and years of native analysis behavior.
3. **Own a common Diagnostic Session, artifact, symbolization, query, and analysis experience while using replaceable platform Collectors and Importers:** FPC-native and operating-system tools collect data; TyFPCode coordinates, preserves, correlates, and presents it through stable contracts.

The third model is selected. Diagnostic Session is independent from Debug Session. The two may correlate through typed events and shared Artifacts, Build Records, and Source/Snapshot mapping, but neither owns the other's lifecycle or domain state.

### 29.2 Diagnostic Session model

```text
DiagnosticSession
  SessionId
  Mode: Launch | Attach | Import | Analyze
  DiagnosticProfile
  ExecutionTargetId
  Artifact and BuildRecord
  ProcessTree
  Collectors[]
  TimeDomain
  SymbolizationContext
  LiveSummaries
  DiagnosticArtifacts[]
  Marks[]
  Lifecycle and health
```

The lifecycle is:

```text
Created
  -> Validating
  -> Preparing
  -> Running <-> CollectionPaused
  -> Finalizing
  -> Analyzing
  -> Completed
```

Collector failure, Target loss, process exit, truncation, incomplete analysis, incomplete symbolization, and cancellation are separate outcomes. A Session may contain valid partial data after a Collector fails or a process exits.

`Stop Collection` and `Terminate Program` are distinct Commands. Stopping an Attach-mode collection never kills the target by default. A Launch-mode Profile may declare what happens to the launched process after collection stops. A Collector crash does not imply that the target process exited, and target exit does not imply that every Collector successfully finalized its trace.

### 29.3 Diagnostic Profile and build overlay

An optional `.tyfpcode/diagnostics.json` sidecar stores Profiles without changing `.lpi` or other Lazarus files:

```text
DiagnosticProfile
  LaunchProfile or AttachSelector
  BuildContext / DiagnosticsBuildOverlay
  Collectors[]
  SamplingInterval
  Process and child-process policy
  StartPaused
  Duration and data-size limits
  Module and thread filters
  Symbol paths
  ExecutionTargetId
  Output and retention policy
  Stop policy
```

The default recommendation is an optimized build with adequate debug information, not an unoptimized Debug build whose behavior may be unrepresentative. A `DiagnosticsBuildOverlay` asks Build Platform to derive an immutable Build Context with provider-required compiler/linker flags. It does not permanently toggle Project options.

The preparation Flow explains expected perturbation and limitations: optimization and inlining may reshape a call tree; instrumentation changes the program; heap tracing and Valgrind may be very expensive; several simultaneous Collectors may conflict or distort one another. The resolved collection plan records all build changes, sample periods, privileges, target tools, and estimated overhead.

### 29.4 Collector and Importer capability protocol

Each `IDiagnosticsProvider` describes:

```text
Supported OS / CPU / Execution Targets
Supported Launch / Attach / Import modes
Required build flags and debug-information formats
Required tools, versions, and privileges
Compatible and incompatible Collectors
Expected overhead and data volume
Native output formats
Live and offline query capabilities
```

The control surface is grouped:

```text
Describe / Validate / PrepareCollection
Start / Pause / Resume / Mark / Stop
Finalize / Import
QuerySummary / QueryTimeRange / QueryCallTree
Dispose
```

Initial provider families are FPC HeapTrc, GNU gprof/gprofng, Valgrind Memcheck, Valgrind Callgrind, Windows ETW/WPR, Linux perf, macOS Instruments, cross-platform Process Metrics, and Debug/Crash Artifact importers.

Toolchain Registry performs health checks for executable availability, version, architecture, debug-format compatibility, privilege, and Target support. When a tool is unavailable the UI names the missing requirement and valid alternatives; it never silently substitutes a Collector with different measurement semantics.

### 29.5 High-throughput trace data plane

Raw stack samples, allocation events, ETW/perf events, and snapshots are too large and frequent for per-event RPC into the main IDE. Diagnostics uses separate planes:

```text
Control Plane
  Commands, state, health, progress, summaries, errors

Trace Data Plane
  Chunked files, shared buffers, or provider-native trace streams
```

Collector processes write bounded trace storage and send only live CPU/memory summaries, data volume, dropped-event counts, health, marks, and provisional hot spots through the control protocol. When collection ends, an isolated Analysis Worker indexes raw data. Workbench requests paged call trees, functions, time ranges, stacks, allocation groups, and events rather than loading the entire trace.

IPC backpressure, parser failure, memory pressure, or an Analysis Worker crash cannot block typing or terminate the main IDE. Analysis indexes are disposable derivatives of preserved raw Artifacts and may be rebuilt.

### 29.6 Diagnostic Artifact and preservation

A `DiagnosticArtifact` preserves provider-native evidence and enough identity to reanalyze it:

```text
DiagnosticArtifact
  Provider raw files
  Manifest and content hashes
  Collector and tool versions
  BuildRecord reference
  Executable and module identities
  Debug-symbol identities
  Source-snapshot references
  Time calibration
  Normalized indexes
  Analysis state
  Privacy metadata
```

Native inputs may include HeapTrc logs, `gmon.out`, Callgrind output, Valgrind XML, ETL, `perf.data`, Instruments traces, Minidumps, Core Dumps, and TyFPCode indexes. Normalization never discards the original file. An optional `.tydiag` bundle is a portable manifest/container, not a lossy replacement format.

Trace content may disclose user paths, symbol/module names, process command lines, host and environment information, thread names, logs, or memory. Export and sharing show a content inventory and redaction choices. Diagnostic Artifacts are not added to Source Control by default and follow explicit size and retention policies.

### 29.7 Unified time domain and timeline

Collector time is mapped to a Session monotonic time domain. The unified Timeline may contain:

- process and thread lifetime;
- CPU utilization and weighted samples;
- process-memory metrics;
- allocation, leak, and snapshot events;
- module loads;
- exceptions, signals, and runtime errors;
- logs;
- debugger stop/resume events;
- Test, Task, and Build milestones;
- user-defined Marks.

Remote targets record clock conversion and error bounds. When clocks cannot be synchronized reliably, cross-machine events are not presented as precisely ordered causality.

Selecting a time range filters all compatible analysis views. Users can mark a scenario, inspect CPU/memory/events for that interval, navigate from a hot stack to source, and query Trace data from a source symbol. Debugger-paused time is visibly marked and excluded from normal execution-time interpretation where appropriate.

### 29.8 CPU sampling analysis

CPU sampling is the preferred first investigation method because it normally perturbs execution less than function instrumentation. The normalized analysis surface includes Summary, Functions, Modules, Threads, Call Tree, Caller/Callee, Hot Path, Flame Graph, Source/Line, and Timeline views.

Nodes retain:

- sample count and statistical weight;
- inclusive/total and exclusive/self time;
- percentage and selected time range;
- Process and Thread;
- Module and Symbol;
- source location and Symbolization confidence;
- Collector and sampling method.

`Just My Code` derives ownership from Build Artifacts, Project Graph, and Package identities, not path substrings. Filters can include the active Project, Workspace Packages, FPC/Lazarus/TyControls, third-party Packages, system/external code, or all frames. Folding external frames changes presentation but never deletes evidence from the Artifact.

Reports retain actual sample interval, effective sample count, lost samples, Collector overhead, duration, optimization/inlining limitations, and statistical uncertainty. A function shorter than the sampling resolution is not assigned fabricated nanosecond precision.

### 29.9 Instrumentation and gprof

Instrumentation Providers may supply function entry/exit, inclusive/exclusive duration, invocation count, call arcs, and explicit user trace points. Instrumented builds are separate Artifacts with disclosed compiler/linker changes.

FPC supports GNU profiler generation through `-pg`. GNU gprof interprets `gmon.out` as flat profile, call graph, execution-count, and in supported cases annotated-source information. TyFPCode treats gprof and the more modern gprofng as Provider formats, not as the platform model.

If a gprof trace lacks reliable thread identity, full timeline, line mapping, or call data, those capabilities remain unavailable. Sampling and instrumentation results retain their different provenance and precision rather than being blended into an apparently homogeneous number.

### 29.10 Memory concepts and analysis

The platform distinguishes four measurement classes:

1. **Process Memory:** RSS, private bytes, virtual size, working set, and similar operating-system metrics over time.
2. **Allocation Trace:** allocation counts, allocated bytes, and allocation call stacks.
3. **Leak Report:** blocks unfreed or classified reachable/unreachable according to the provider.
4. **Heap Snapshot/Object Graph:** point-in-time instances/types/references and, where available, retention paths.

A Provider that supplies one class cannot label it as another. HeapTrc unfreed blocks are not a full object graph. Process memory growth is not by itself proof of a leak.

Compatible analysis surfaces include Memory Timeline, Allocation Call Tree, Allocation Functions, Leak Groups, Stack Trace, Snapshot List and Diff, and, only when genuinely supported, Instances and Retention Paths. Snapshot comparison reports object/allocation count and byte differences with provider semantics and capture overhead.

### 29.11 FPC HeapTrc integration and Lazarus reuse

FPC `heaptrc`, enabled by `-gh` or explicit use, traces heap allocation/deallocation and captures stacks. The local `rtl/inc/heaptrc.pp` also contains diagnostics for invalid or duplicate frees, incorrect sizes, and freed-memory modification, plus configurable trace output.

The integrated Flow is:

1. enable the HeapTrc Collector in a Diagnostic Profile;
2. derive a Build Context with Toolchain-appropriate heap tracing and line/debug information;
3. direct trace output into the Session Artifact;
4. run the requested scenario;
5. parse summaries, errors, leak groups, and raw frames;
6. resolve addresses using the exact executable, modules, and debug symbols;
7. map locations to the Build Source Snapshot;
8. group and filter by stack, allocation size, count, Package, and source;
9. publish invalid-free, duplicate-free, freed-memory-change, and similar locatable results as Runtime Diagnostics.

Lazarus `components/leakview/leakinfo.pas` and `heaptrcview.pas` already parse HeapTrc and Valgrind-style output, summarize leak bytes/counts, merge equal stack traces, preserve raw presentation, resolve addresses against an executable, and jump to source. TyFPCode extracts separable parser and address-resolution behavior into headless Collector/Importer code and tests. It does not reuse the `TForm`, `TTreeView`, dialogs, or `LazarusIDE.DoOpenFileAndJumpToPos` coupling as architecture.

The Raw Trace remains accessible to verify parser interpretation. HeapTrc's exit-time unfreed-block report is never described as an arbitrary Pascal-object snapshot or retention graph.

### 29.12 Valgrind and platform-native providers

Valgrind capabilities remain distinct: Memcheck for memory access, initialization, and leaks; Callgrind for call graph/cache/execution information; Massif for heap usage; and Helgrind/DRD for threading issues. Each maps to a separate Collector capability and result type. There is no semantically ambiguous `Run Valgrind` operation.

Platform Provider families include:

- Windows ETW/WPR for sampled CPU, scheduling, I/O, and system events;
- Linux perf for sampling and supported system/hardware events;
- macOS Instruments/Time Profiler or Processor Trace;
- remote Collectors exposed by an Execution Target, with Artifact transfer and path mapping.

TyFPCode normalizes the supported data needed for its professional core views while retaining an `Open in WPA`, perf-compatible export, Instruments handoff, or other native-tool action. It does not claim to replace every advanced view of those ecosystems.

### 29.13 Exact symbol and source mapping

Every analysis is associated with a `SymbolizationContext`:

```text
SymbolizationContext
  Executable identity
  Module build identities and load addresses
  Debug-information formats and files
  BuildRecord
  Build-time source hashes and snapshots
  Target-to-local path mappings
```

Raw addresses are always preserved. Symbolization may be retried and improve after symbols become available. Locations carry Exact, SymbolOnly, Approximate, SourceChanged, SymbolMismatch, or Unknown state.

If source changed after the build, safe Tracking Span mapping is visible; otherwise the IDE opens a read-only Build Source Snapshot. It never silently paints a historic binary address on a materially different current source line.

Debug, Crash, HeapTrc, and Profiler capabilities share Artifact Registry and Source/Snapshot Mapper. They do not implement independent filename/address guesses.

### 29.14 Crash and postmortem handoff

Diagnostics Platform owns collection, import, and initial analysis of Crash Artifacts: exception/signal/runtime error, process and thread list, stacks, modules, logs, Minidump/Core Dump, Build/Symbol identity, and a redacted environment summary.

When a backend supports dump debugging, `Open in Debugger` starts a read-only Debug Session over the Artifact. Diagnostics continues to own the Artifact and report; Debug Platform owns frames, variables, memory, and disassembly queries. The dump Session never exposes Continue, Set Variable, or other actions that imply a live process.

Dumps may contain sensitive process memory. Their export and upload require stronger privacy warnings than ordinary stack-only traces.

### 29.15 Optional Debug Session correlation

A live Diagnostic Session may correlate with Debug Platform:

- debugger stop and continue enter the Timeline;
- CPU collection may cover a marked interval between breakpoints;
- supported Providers may take snapshots while paused;
- runtime exceptions link Diagnostic and Debug events;
- Debug Session termination does not delete the Trace;
- Collector failure does not terminate the Debug Adapter or debuggee.

Profiler overhead and debugger-paused intervals are recorded. Wall-clock pause time is not charged to normal function execution as if the application had been running.

### 29.16 Session comparison and regression evidence

Compatible Sessions may compare CPU functions/call trees, allocation count and bytes, leak count and bytes, process memory, duration, and provider-defined metrics. Comparison requires compatible metric semantics, Collector, Build/source identity, and aligned time range or named Marks.

Rows show baseline, candidate, absolute and percentage delta, sample count, and confidence/noise warning. Symbol comparison uses stable Symbol identities where available. If sampling noise, unmatched symbols, scenario differences, or insufficient repetitions make a regression claim unreliable, TyFPCode reports an observed difference rather than asserting causality.

Test Platform continues to own Benchmark/Test cases and results. It can link their runs, metrics, marks, and Artifacts into Diagnostics for deeper analysis.

### 29.17 Performance Hub and analysis Workbench

Performance Hub offers Profile Launch Profile, Attach to Process, Import Trace, Recent Sessions, Diagnostic Profiles, Collector/Tool Health, and Compare Sessions.

Session views include Summary, Timeline, CPU, Flame Graph, Call Tree, Functions, Modules, Threads, Memory, Allocations, Leaks, Snapshots, Events, Artifacts, and Collector Log. They share selected Session, Process, Thread, time range, Symbol, `Just My Code`, filters, and optional baseline.

Editor heat maps, CPU/allocation line annotations, and navigation markers are Diagnostics-owned Decorations over exact or qualified source mappings. They never change a Document. Flame Graph and Timeline have equivalent table/tree, screen-reader, and keyboard paths; a custom canvas is not the only access to the information.

### 29.18 Profiling TyFPCode itself

The same platform may analyze a user program, Designer Host, Language Service, Extension Host, Debug Adapter, or TyFPCode main process. `Profile TyFPCode` uses an external Collector attachment rather than making the process being investigated the sole owner of collection; a main-process hang must not erase the most relevant trace.

Local diagnostics and product telemetry are separate policies. Diagnostic sessions are local and are not uploaded by default.

### 29.19 First professional capability-delivery boundary

This subsection defines the minimum coherent delivery when Performance and Runtime Diagnostics itself is scheduled. It does not assert that the full capability belongs in the first overall TyFPCode product milestone; final release sequencing is decided in the roadmap section.

The first professional capability delivery includes:

- Diagnostic Session, Profile, Collector/Importer protocol, and health model;
- Launch, Attach, Import, and offline analysis;
- high-throughput trace data plane and isolated Analysis Worker;
- basic process CPU, memory, thread, and event timeline;
- CPU Functions, Modules, Threads, Call Tree, Caller/Callee, Hot Path, and Flame Graph;
- exact Artifact, Symbol, and Build Source Snapshot mapping;
- deep FPC HeapTrc integration and reuse of suitable Lazarus LeakView parsing behavior;
- gprof/gprofng and basic Valgrind Memcheck/Callgrind Providers;
- a platform adapter framework for Windows ETW/WPR, Linux perf, and macOS Instruments, with at least one usable modern sampling Collector on the primary development platform;
- import of Crash/Stack Trace, HeapTrc, `gmon.out`, Callgrind, and other supported Artifacts;
- Summary, Timeline, Memory, Leak, and source-navigation views;
- explicit overhead, lost-event, truncation, symbol-confidence, privacy, data-limit, and Collector-health presentation;
- safe export of a Diagnostic Bundle.

It does not promise identical Collectors across every OS, an object-retention graph for every FPC memory manager, zero-overhead instrumentation, nanosecond line-level truth, automatic proof that every observed difference is a regression, or complete replacement of WPA, perf, Instruments, and Valgrind.

### 29.20 Invariant

The Performance and Runtime Diagnostics invariant is:

> Diagnostic Session is independent from Debug Session. TyFPCode owns collection planning, Sessions, Artifacts, symbol/source correlation, and the common analysis experience; Collectors own platform-specific evidence capture. High-frequency trace events do not pass individually through the main IDE, and normalized indexes never replace provider-native evidence. Every performance number retains its collection method, time range, sample population, overhead, loss state, and symbol confidence, and the Workbench never infers or fabricates a data dimension that its Provider did not measure.

## 30. Approved end-to-end product journeys and priority convergence

### 30.1 Product completion is measured by journeys

TyFPCode is not considered coherent because it has a long feature list or many Tool Views. It is measured by whether a developer can complete stable end-to-end Golden Journeys.

All long-running or multi-resource journeys use one product grammar:

```text
User intent
  -> capture immutable Context
  -> resolve a Plan
  -> execute an Operation or Transaction
  -> produce Diagnostics, Results, and Artifacts
  -> retain inspectable History
```

Build produces a Build Plan, Operation, Diagnostics, and Artifacts. Rename produces a WorkspaceEdit, preview, transaction, and Undo. Installing a component produces a Package Plan, Designer Profile generation, health result, and atomic activation. Creating a Project produces a Generation Plan and file/Project Graph transaction. Profiling produces a Diagnostic Session and Trace Artifacts.

Capabilities do not invent unrelated progress, cancellation, logging, error, and history systems. Workbench surfaces project the common models with domain-specific results.

### 30.2 Golden Journey 1: first launch and Toolchain onboarding

First launch enters Start Center with Recent Workspaces, Open Lazarus Project/Group/Package, Open Folder, Create TyControls Project, Clone Repository, Toolchain Health, Package Health, and Recovery Sessions.

Background discovery covers FPC, Lazarus/lazbuild, RTL/FCL/LCL sources, debugger adapters, linker/binutils, Git, optional diagnostics tools, TyControls, ATSynEdit, and the base Designer Host Profile. Results use capability health rather than one global success flag:

```text
Ready
Degraded
Missing
Incompatible
NeedsConfiguration
UnsupportedOnTarget
```

A user can open, read, and edit Pascal without a working compiler. Build, Designer, Debug, Test, and other capabilities independently explain why they are unavailable and provide repair actions. The Workspace is not blocked by an unrelated optional tool.

Toolchain Registry supports several side-by-side Toolchains and an explicit Workspace default. A first-run wizard is a recoverable Flow, not a mandatory sequence that prevents entering the Workbench.

### 30.3 Golden Journey 2: lossless opening of an existing Lazarus Project

```text
Open .lpi / .lpg / .lpk
  -> Native Provider reads authoritative assets
  -> construct Workspace and Project Graph
  -> make Documents editable immediately
  -> resolve dependencies, index, and prepare Designer Profile in background
  -> each capability becomes Ready or visibly Degraded
```

Opening never converts or writes Project files. Saving without semantic Project changes produces no Project-file diff and preserves unknown fields and Lazarus Extension data. TyFPCode does not take ownership of `.lps` or other Lazarus user-state files. TyFPCode-specific state uses private user storage or optional `.tyfpcode` sidecars.

Projects saved by TyFPCode remain openable by Lazarus. Lazarus can ignore TyFPCode sidecars. External Lazarus changes enter the Document external-change/merge Flow and cannot be silently overwritten.

A missing Package leaves affected Project Graph nodes unresolved with provenance and repair information. Unaffected branches and code editing remain usable.

Compatibility has a mandatory no-op round-trip suite:

```text
Copy a fixture Project
-> open in TyFPCode
-> make no changes
-> Save All and close
-> compare every Project asset with the original
```

Except for explicitly excluded private TyFPCode state, the comparison must be identical.

### 30.4 Golden Journey 3: daily Pascal code loop

```text
Quick Open / Navigate
-> Edit
-> Completion / Signature / Hover
-> Diagnostics / Code Action
-> Refactor
-> Build
-> Problems
-> Run
```

The Workspace becomes editable before complete indexing. ATSynEdit input does not wait for Language Service. Completion, navigation, diagnostics, and refactoring use explicit Analysis Context. Current editor focus never changes Startup Project implicitly.

The status bar continuously exposes effective Startup Project, Configuration, Target, Toolchain, and Launch Profile. Build failure publishes Problems and structured output without cascading modal dialogs. Build commands, exact tool invocations, Artifacts, timing, and diagnostics remain inspectable in Operation history. F5 always runs the visible Launch Profile.

Terminal, Output, Problems, and domain results remain semantically distinct. Generation, formatting, Quick Fixes, and Refactoring use versioned Document Transactions with preview, conflict detection, and Undo.

### 30.5 Golden Journey 4: create a TyControls RAD application

```text
Create Project
-> choose TyControls Application
-> enter name and location
-> preview Generation Plan
-> create standard Lazarus/FPC assets
-> open real TTyForm Designer
-> add components
-> edit properties and events
-> Build
-> Run
```

The root is a real `TTyForm`; Designer Host constructs real TyControls components; Component Palette, Canvas, Structure, Inspector, and Events share typed selection; event creation commits Pascal/LFM atomically; Code and Design can remain side by side; standard FPC/Lazarus tools build the Project; Lazarus can reopen it; and the application has no TyFPCode-private runtime dependency merely because TyFPCode created it.

This journey is an early vertical slice. Without it the product is a modern Pascal editor, not a modern RAD IDE.

### 30.6 Golden Journey 5: maintain existing forms under success and degradation

The normal path selects a compatible Designer Profile, loads real component instances, publishes versioned Scene and Frame data, accepts Workbench interaction, and commits Pascal/LFM transactions.

Missing components preserve the original LFM and identify class, Package, and origin. Code and raw LFM remain editable. Designer retains a last valid or constrained view and ordinary Save cannot drop unknown components.

Invalid in-progress LFM publishes syntax diagnostics, retains the last valid preview, pauses design mutations, and resynchronizes after text becomes valid.

Designer Host failure does not terminate the Workbench or lose Documents. The Session reports implicated Package/Profile and logs, recovers to the last accepted LFM revision, and offers Restart, Previous Profile, or Safe Designer Mode.

### 30.7 Golden Journey 6: component and Package authoring

```text
Open .lpk
-> edit runtime/design-time code
-> build Package
-> run tests
-> install design-time Package
-> build a new Designer Host Profile generation
-> health check
-> atomically activate
-> refresh component catalog
-> reopen existing form
```

The main IDE is neither rebuilt nor restarted. Profile generations coexist and failed activation returns to the previous healthy generation. Third-party components are actually constructed and rendered inside Designer Host. Package failure is confined to the Host/Profile. Compilation, dependency, registration, load, and crash evidence remain inspectable. A **Designer Package Development Profile** can debug a design-time Package without changing the user's active Designer Profile.

The main IDE never loads third-party design-time native Pascal code. This journey is TyFPCode's signature product distinction and must be complete before a professional 1.0, even though the earlier capability taxonomy called differentiation P2.

### 30.8 Golden Journey 7: Run, Debug, Test, and Diagnose

Users invoke separate intentions from a shared Build/Launch/Test Context:

```text
Run
Debug
Run Tests
Debug Test
Profile
Analyze Artifact
```

They share Build Context, Artifact, Source Snapshot, Execution Target, Operations, and Diagnostics where appropriate, while retaining domain results: Process/Launch Result, Debug Session, Test Run/Results, or Diagnostic Session/Trace.

Debug stop activates a reversible Debug Mode; Test execution activates Test Mode policy; profiling analysis activates Analyze Mode. Work Modes reveal appropriate views without replacing the user's desktop or stealing active-document focus.

Reliable Debug and Test belong in the initial professional product. Full cross-platform deep profiling may be scheduled later, but HeapTrc, Crash/Trace import, and basic runtime diagnostics remain part of the Pascal application-engineering loop.

### 30.9 Golden Journey 8: Git and team workflow

```text
Inspect Changes
-> open Diff
-> stage selected files or hunks
-> commit
-> pull/push
-> resolve conflicts
```

`.pas`, `.lfm`, `.lpi`, and related changes remain ordinary real file changes. Completed Designer Transactions appear as the corresponding Pascal/LFM file set. Source Control does not own another Document copy. Diff, stage, and commit check Repository Snapshot and Document versions. An unsaved Document is not presented as committed content.

An LFM conflict uses text Diff/Merge first and keeps Designer read-only or unavailable until conflict markers and syntax are resolved. Pre-commit Build/Test Tasks are explicit. Shared `.tyfpcode` files are separated from private layouts, secrets, histories, caches, and machine paths.

### 30.10 Golden Journey 9: failure and recovery

Recovery Center lists unsaved Documents with disk version, snapshot time, owning Workspace/Project, previewable diff, and whether the content participated in a Pascal/LFM transaction. Users can recover, compare, save elsewhere, or discard each item.

Background failures have bounded effects:

| Failed process | Product outcome |
|---|---|
| Language Worker | editing continues; index restarts; stale semantic results expire |
| Designer Host | Documents survive; last accepted LFM remains authoritative |
| Debug Adapter | Session fails and reports whether the debuggee exited, survives, or is unknown |
| Extension Host | affected Extension is isolated; main IDE continues |
| Build/Task process | Operation fails and owned process tree is cleaned |
| Analysis Worker | raw Trace remains; normalized index can rebuild |
| Git process | Repository Snapshot is not falsely updated |

No disconnected or crashed provider leaves old data presented as current truth.

### 30.11 Single authorities across journeys

| Product concept | Authority |
|---|---|
| Workspace, Project, Package | Workspace and Project Graph |
| Text, version, save, recovery, Undo | Document Platform |
| Pascal symbols and meaning | Language Platform |
| UI intent | Command and Context |
| Long-running work | Operation |
| Locatable problems | Diagnostic Store |
| Build/run products | Artifact Registry |
| Design-time components | Designer Session and Profile |
| Debug state | Debug Session |
| Test result | Test Run |
| Performance evidence | Diagnostic Session |
| Git state | Repository Snapshot |

Tool Views are projections. None maintains an independent current Project, current error list, current Document content, current debugger, or current selection merely for convenience.

One user intent maps to one Command regardless of menu, toolbar, shortcut, Command Center, or contextual entry. Long work enters Operation Center; locatable issues enter Problems; raw streams enter Output or Terminal; durable domain results enter their capability View. Ordinary success is quiet, auto-reveal does not steal editor focus, unsupported actions explain their reason, hazardous actions preview effect, and Degraded is a first-class state rather than a generic error.

### 30.12 Lazarus coexistence

TyFPCode adoption does not require an immediate irreversible migration:

- TyFPCode and Lazarus can alternately open the same Project assets;
- TyFPCode does not own or rewrite Lazarus user-state files;
- deleting optional TyFPCode sidecars leaves a buildable Lazarus/FPC Project;
- `Open current Project/Form in Lazarus` may be configured as an External Tool;
- filesystem observation and Document Merge handle external edits;
- concurrent modification by both IDEs is discouraged but not prevented by a proprietary Project lock;
- a form with unsupported components can return to Lazarus while TyFPCode preserves it non-destructively.

Migration means progressively adopting TyFPCode capabilities, not converting the Project format.

### 30.13 Priority taxonomy and chronology reconciliation

The approved P0/P1/P2/P3 labels describe capability roles, not a rule to finish every capability in numerical order:

| Category | Product meaning |
|---|---|
| P0 Preservation | do not lose production Lazarus/FPC capability |
| P1 Professional | provide modern professional efficiency and reliability |
| P2 Differentiation | demonstrate why TyFPCode should exist |
| P3 Expansion | advanced scope that does not block the core product thesis |

Milestones combine vertical slices from several categories. A product containing only P0 is a visually improved but architecturally familiar Lazarus. A product containing only P1 is a Pascal-oriented VS Code-like environment without genuine RAD differentiation. A professional 1.0 requires the preservation floor, the professional daily loop, and the signature isolated Designer Host/component-install journey.

Professional 1.0 does not require direct `.dproj/.dfm` compatibility, a general multi-language IDE, complete remote development, AI/cloud/collaboration, Edit and Continue or Hot Reload, time-travel debugging, identical deep Profilers on every OS, arbitrary unmodified Lazarus IDE plugins, a universal Delphi BPL ABI, live multi-target Designer Preview Matrix, or Workspace-specific Designer Package sets.

### 30.14 Professional 1.0 product gates

TyFPCode cannot be called 1.0 merely because it launches and edits Pascal. It must demonstrate:

1. lossless real-world Lazarus Project opening and no-op round trips;
2. creation, design, build, and run of a new `TTyForm` application;
3. real third-party component loading and rendering in Designer Host;
4. design-package installation without rebuilding or restarting the main IDE;
5. Pascal/Design/LFM transactions without lost updates;
6. visible and exact Build/Run/Debug Context;
7. Language, Designer, Debug, Extension, and other host failures without Document loss;
8. usable Test, Git, Terminal, Task, and Package daily loops;
9. complete core journeys on Windows and at least one Unix-like platform;
10. verified keyboard, IME, CJK, DPI/zoom, high-contrast, and core accessibility behavior;
11. no Toolchain, Package, provider, or service failure silently represented as success;
12. continued Lazarus ability to open the user's Projects.

### 30.15 Invariant

The product-coherence invariant is:

> TyFPCode measures completeness by end-to-end developer journeys rather than feature count. Every user intent participates in common Context, Plan, Operation/Transaction, and result semantics, and every domain fact has one authority. Lazarus compatibility lets developers enter without conversion, modern professional workflows make them willing to remain, and isolated Designer Host installation without rebuilding the main IDE proves why the product deserves to exist.

## 31. Approved vertical-slice roadmap, reuse strategy, and quality gates

### 31.1 Outcome-based roadmap decision

This roadmap is dependency- and outcome-based. Team size, roles, and sustained capacity are not yet known, so it does not invent calendar dates or person-month commitments. Calendar estimation follows the complete design, Lazarus reuse ledger, risk gates, and repository-level implementation plan.

Three delivery strategies were considered:

1. **Complete horizontal platforms before product UI:** write Kernel, protocols, services, and persistence first, then integrate a Workbench. This can spend years without a usable IDE and discovers invalid interaction boundaries late.
2. **Fork Lazarus IDE and progressively replace its UI:** this demonstrates visible functionality quickly but lets global IDE objects, static Package loading, SynEdit, window coupling, and single-current-project assumptions continue defining the product.
3. **Risk-first Walking Skeleton followed by continuous vertical slices:** each slice connects presentation, contracts, process isolation, persistence, failure recovery, and tests for an actual Golden Journey. Platform implementations grow only as required by a working slice.

The third strategy is selected. Contracts may stabilize before all implementations, but unused framework breadth is not built merely because it may be useful later.

### 31.2 Current roadmap state

| Roadmap item | Status |
|---|---|
| Product and architecture design baseline | In progress; core platforms approved, final product-layer and audit work remains |
| Feasibility prototypes | Not started |
| Production implementation | Not started |
| Compatibility Corpus | Not started |
| CI, packaging, and release system | Not started |
| Professional 1.0 dates and staffing | Unscheduled pending capacity and risk evidence |

The immediate objective after design approval is not a release-date promise. It is retirement of risks capable of invalidating the selected architecture.

### 31.3 Gate 0: architecture feasibility and risk retirement

Gate 0 permits disposable prototypes, but each investigation leaves measurements, a minimal reproduction, automated checks where applicable, a Decision Record, explicit failure criteria, and changes required in formal contracts.

#### G0-A: lossless Lazarus formats

Validate `.lpi`, `.lpg`, `.lpk`, and `.lfm` across unknown XML fields, Build Modes, Package dependencies, inherited Forms, nonstandard resources, encoding/line-ending variants, and missing Packages/components.

Exit requires no differences after open/no-op save across the authority files of the compatibility fixtures; intentional changes affect only the represented fields; unknown content is preserved; and a missing-component form cannot be destructively saved.

#### G0-B: ATSynEdit Document bridge

Validate platform-owned text and Undo, external Undo behavior, more than two Views over one Document, exact incremental changes, independent caret/selection/fold/viewport state, IME/CJK/emoji/combining input, large files, recovery, and external-file change.

Exit requires every edit to converge all Views on one Document Version, one platform Undo history, View close independent from Document lifetime, and no synchronous Language dependency in input. If an ATSynEdit API gap remains, it becomes a small Adapter change, an upstream contribution, or a maintained patch; it is not promoted to a TyFPCode product limitation. This sizing does not extend to 25.4 item 4, per-View fold and hidden state, which carries its own sizing requirement there.

#### G0-C: decisive Designer Host prototype

The prototype must start a separate Host, load a real `TTyForm`, load a non-built-in third-party component, produce real Frame and DesignScene data, accept Workbench selection/move/property interaction, prepare an LFM commit, recover from a Host crash, build another Profile, and switch without restarting the main IDE.

Exit requires real component construction/rendering; acceptable DPI, focus, coordinate, and input behavior; matching Frame/Scene revisions; no Host authority to save Project files; activation rollback; and no third-party design-time native code in the main IDE.

This is the highest-risk gate. Failure changes the Designer deployment design before broad Workbench implementation continues.

#### G0-D: TyControls Workbench prototype

Validate docking, Document and Tool Groups, floating/secondary Windows, multi-monitor DPI, logical Layout persistence, Mode overlays, keyboard navigation, accessibility tree, theme/high contrast, and RTL.

Exit requires logical View IDs rather than control objects in persisted layout, recoverable cross-DPI geometry, keyboard access to core docking, missing-monitor recovery, and a demonstrated boundary in which reusable generic docking controls belong to TyControls while Layout Graph and IDE Context remain TyFPCode services.

#### G0-E: Language Worker prototype

Validate CodeTools in a separate process, one source in two Build/Analysis Contexts, versioned open/change/close, completion/navigation/symbols/diagnostics, cancellation, stale responses, restart, and indexing on a medium real Lazarus Workspace.

Exit requires Worker failure without editing loss, prevention of old results replacing newer results, multi-context behavior that does not mutate one global compiler-option set, cancellable indexing, and atomic index-generation replacement.

#### G0-F: process and protocol substrate

Validate Windows Job Object/ConPTY, Unix process groups/PTY, process-tree termination, stdout/stderr backpressure, RPC disconnect/timeouts/version negotiation, and shared-file/shared-memory paths for large payloads.

#### G0-G: license and distribution compliance

Validate per-file SPDX identification for every work imported or linked into a delivered binary, including TyControls, ATSynEdit, BGRABitmap, EncConv, ATFlatControls, and the FPC/LCL runtime, the compatibility of each with the GPLv2 Core, and the distribution obligations each imposes.

Exit requires a generated manifest covering 100% of the files in the delivered binary, a written combined-work conclusion per delivered artifact, and a named qualified reviewer's sign-off.

Gate 0 failure is a design signal, not permission to hide the issue behind UI. A downstream slice becomes committed only after its dependent gate passes.

### 31.4 Vertical-slice dependency graph

```text
Gate 0
  |
  v
S1 Open-Edit-Build-Run
  |-----------------------|
  v                       v
S2 Create-Design-Run     S4 Professional Code/Workspace
  |                       |
  v                       v
S3 Component Ecosystem  S5 Debug/Test/Engineering
  |-----------------------|
              v
S6 Extension and Self-hosting
              |
              v
S7 Professional 1.0 Hardening
              |
              v
Post-1.0 Expansion
```

After S1, S2/S3 and S4 may progress in parallel when capacity allows. S6 and S7 reintegrate the paths and validate complete journeys rather than treating parallel workstreams as independently shippable products.

### 31.5 Slice 1: Open-Edit-Build-Run

The first dogfoodable TyFPCode delivers a minimal TyControls Workbench, Start Center and Toolchain discovery, a single `.lpi` Workspace Provider, Document/save/external-change/recovery, ATSynEdit Code View, Workspace Explorer, minimum Command/Context, Operations/Problems/Output/Status, FPC/lazbuild Build Provider, one Launch Profile, immediate Pascal lexical highlighting, minimum Language Worker, and basic Settings.

The journey is:

```text
Open a real Lazarus Project
-> edit immediately
-> save
-> build
-> navigate from a Problem to source
-> run
-> close and restore the Workspace
```

It also passes no-op round-trip and main-process recovery checks. Using `lazbuild` initially is preferred to prematurely rewriting all Lazarus build semantics.

### 31.6 Slice 2: Create-Design-Run

Deliver TyControls Application and `TTyForm` Item Templates, Designer Host Session, real LFM streaming, Frame and DesignScene transport, Canvas selection/move/resize/delete/create, basic Component Palette and Structure, common Object Inspector properties, basic Events, Pascal/LFM prepared transaction, compound Code/Design/LFM RAD Module, and Host crash/restart.

The journey creates a TyControls application, opens a real `TTyForm`, adds controls, edits properties, creates an event, keeps Code and Design side by side, builds, and runs. Crash injection verifies that Host failure cannot damage Document or LFM state.

### 31.7 Slice 3: Component Ecosystem

Deliver `.lpk` Package Graph, runtime/design-time dependency distinction, Component Catalog, Designer Profile fingerprints and builder, design-package install/update/remove, parallel Profile generation, health check, atomic activation and rollback, Missing Component workflow, Safe Designer Mode, Package/Component Health, and a design-time Package Development Profile.

The signature journey installs a third-party design-time Package while TyFPCode runs, compiles only a new Designer Host Profile, keeps the main IDE alive, exposes the component in Palette, uses it on a real `TTyForm`, saves, builds, and runs. Failure cases include compile error, initialization exception, Host crash, and rollback.

### 31.8 Slice 4: Professional Code and Workspace

Deliver the full Workspace/Project Graph, `.lpg`, `.lpk`, Folder and optional Multi-root Workspace, Configuration/Target/Toolchain/Launch Profile, full Pascal Language Worker, completion/signature/hover, Outline/Breadcrumb, definition/implementation/references, call/type hierarchy, Workspace search, rename/Quick Fix/formatting/refactoring, multiple Views, Diff/Merge, initial Documentation/F1/API Explorer, Project/Item Templates and Snippets, Settings, Keybindings, Command Center, multi-window, and full Layout behavior.

Exit requires a real multi-project workday: contexts do not mix Diagnostics, cross-file refactoring previews and undoes atomically, indexing does not block editing, and restart restores Workspace, Views, and execution Context.

### 31.9 Slice 5: Debug, Test, and daily engineering tools

Deliver Debug Adapter management; the first usable FpDebug/GDB adapter; breakpoints, threads, stack, locals, watches, and evaluate; exact Artifact/Source Snapshot mapping; Test Adapter and Test Explorer with Run/Debug Test; basic Coverage Artifact; Git status/diff/stage/commit/branch; Terminal profiles; Tasks and Problem Matchers; External Tools; daily Package Manager entry points; Build/Test hooks; Deploy as a first-class capability with its own Artifact and Operation identity rather than an opaque debugger side effect, as 18.10 requires; and basic HeapTrc and Crash Artifact analysis.

Exit scenarios debug real Artifacts without false source mapping, debug a selected test while preserving Test Explorer identity, modify/diff/stage/commit files, run a background task that emits Problems and then terminate its process tree, and navigate a HeapTrc result to exact build source.

### 31.10 Slice 6: Extension and self-hosting

Deliver Extension Manifest and versioned Capability Protocol, Extension Host, Command/View/Settings/Template/Provider contributions, permissions and Trust, Secret Storage, basic Remote Views, Extension update/crash isolation/rollback, SDK and Project template, generated protocol bindings, Extension Development User Profile, Protocol Inspector, Contract Test Kit, design-time Package development, and TyFPCode Extension development inside TyFPCode.

Exit requires installation of a third-party Extension without native code entering the main IDE; survival of Extension crash/hang; update rollback; and self-hosted edit/build/test/debug loops for Extensions and Designer Packages.

### 31.11 Slice 7: professional 1.0 hardening

No new large capability platform enters this slice. Work covers at least Windows x86-64 and one Unix-like Tier-1 platform; installation/update/rollback/uninstall; state/config schema migration; Lazarus Project and third-party Package/component corpora; soak and resource growth; input/index/Designer/Build performance; IME/CJK/Unicode/RTL; keyboard/screen-reader/high-contrast; high DPI/multi-monitor; permissions/read-only/network paths/interrupted writes; crash/disconnect/timeout/process-leak injection; Secret redaction and Workspace Trust; licensing/notices; the `tyfpcode-cli` headless command set of 32.6; user and migration documentation; and automated Golden Journeys.

`tyfpcode-cli` is placed here deliberately and does not contradict this slice's own rule against a new large capability platform: it is a headless *surface* over capabilities the earlier slices already deliver, not a new capability. It sits in this slice because the operations it exposes — installation, update, rollback, schema migration, environment diagnosis — are this slice's own subject matter.

The developer tooling — build, test, dependency bootstrap, and gate — is cross-platform by the first externally distributed release, ahead of the product itself. Contributors arrive while the product is still single-platform, and the people best placed to help with the port are the ones who cannot otherwise run the build.

Hardening may cut or defer non-core breadth. It cannot lower data integrity, lossless Lazarus compatibility, real component rendering, or Designer Host isolation gates.

### 31.12 Post-1.0 expansion

Later scope includes the full Performance Hub and deeper cross-platform Profilers, remote/SSH/container development, Designer Preview Matrix, Workspace-specific Designer Profiles, advanced Coverage and affected testing, Pascal API/ABI analysis, Delphi migration assistance, broader Template/Extension marketplaces, Hot Reload research, and optional AI/collaboration/cloud features.

Basic HeapTrc, Crash Artifact, and Trace import exist before 1.0; later Diagnostics work deepens a foundation rather than inventing it from zero.

### 31.13 Lazarus/FPC reuse strategy

Lazarus/FPC assets are classified by modernization treatment.

#### External tools retained at their native boundary

FPC, lazbuild, linker/binutils, Git, fpdoc/makeskel, gprof/Valgrind, and platform profilers are invoked and parsed rather than copied into the IDE.

#### Code reused or extracted inside isolated processes

Likely families are CodeTools in Language Worker; Lazarus Designer, IDEIntf design semantics, component/property editors, and LFM streaming in Designer Host; FpDebug and Pascal value logic in Debug Adapter; LeakView parsing/address resolution in Diagnostics Worker; and compatible Help/FPDoc parsers in Documentation Worker.

The detailed decision is made by the later Lazarus-source reuse ledger. Existing source is favored where it preserves proven Pascal/FPC/LFM/design-time semantics. Coupling to global IDE objects, Forms, windows, and main-process lifecycle is removed or replaced.

#### Formats and behavior retained behind new contracts

Examples are `.lpi/.lpk/.lpg/.lfm`, Lazarus Templates, External Tools configuration, Code Templates, Help databases, Build/Debug output formats, and Package registration conventions.

#### Legacy IDE architecture not adopted

The new architecture does not reuse Lazarus MainIDE global-object ownership, SourceEditorManager, SynEdit UI, old desktop/docking ownership, a single Current Project or Debugger, main-process static IDE Package registration, Tool Window direct calls, or Form/Control-pointer Extension APIs.

This classification is deliberately reuse-friendly: it preserves valuable Lazarus code and behavior while rejecting the couplings that caused the modernization project.

### 31.14 Ordinary treatment of TyControls and ATSynEdit

TyControls and ATSynEdit are selected foundation libraries, not subjects of a product-architecture migration ledger. Implementation selects and uses their controls normally.

TyControls receives a reusable control addition only when TyFPCode needs a genuinely general-purpose Presentation primitive, such as professional docking or a terminal view. TyFPCode-specific Layout Graph, Context, Commands, and capability state remain in TyFPCode.

ATSynEdit is hosted through the Code View adapter. If implementation exposes a missing API for platform Undo, exact changes, or multi-view behavior, the team uses a thin Adapter, contributes an upstream change, or carries a small documented patch. One gap is excluded from that sizing by name: 25.4 item 4, per-View fold and hidden state, which requires the measurement stated there before it is planned. There is no separate chapter mapping the TyControls and ATSynEdit repositories into IDE architecture.

### 31.15 Upstream dependency governance

Production builds cannot depend on developer-local paths such as `D:\fpcupdeluxe`. Each release pins FPC, Lazarus, TyControls, and ATSynEdit versions or commits. Local development may map to sibling source trees; CI resolves a reproducible Dependency Manifest.

Lazarus changes use a minimal, explicit Patch Queue where extraction/adaptation cannot avoid patches. Each patch is tagged upstreamed, accepted, pending, or TyFPCode-specific. Upgrades run compatibility and protocol suites. TyFPCode does not copy an untracked full Lazarus tree and let it silently diverge.

General TyControls or ATSynEdit improvements should be upstreamed where practical. TyFPCode product contracts and process orchestration remain TyFPCode code.

Every reused/copied Lazarus/FpDebug unit receives a licensing review. Process isolation does not change license obligations.

### 31.16 Test architecture

Unit and property tests cover Document versions/transactions/Undo, Project Graph, Context Expressions, Command routing, Layout Graph, protocol serialization, Generation Plan/path safety, Diagnostic lifetime, and Artifact identity.

Golden-file tests cover `.lpi/.lpg/.lpk/.lfm`, Pascal refactoring, FPC/lazbuild output, HeapTrc/Valgrind, Git porcelain, Templates/FPDoc, and Layout/config migration.

Every Language, Designer, Debug, Extension, and Diagnostics Provider runs contract tests for version negotiation, unknown fields, cancellation, duplicate requests, stale revisions, disconnect, restart, large data, and injected error.

UI tests cover TyControls semantic accessibility and keyboard behavior, Dock/drag/focus, ATSynEdit input and IME, Designer Scene/Canvas consistency, DPI, themes, and high contrast. Visual references supplement semantic assertions but pixel screenshots are not the sole correctness criterion.

Every slice has a successful end-to-end path and at least one failure/recovery path. The final nine Golden Journeys are the professional release suite.

The Compatibility Corpus spans several Lazarus/FPC versions, widgetsets, third-party components, large Project Groups, nonstandard Project XML, inherited Forms, missing components, Unicode paths, read-only/network directories, and historical Projects, subject to legal permission to retain and execute fixtures.

### 31.17 Initial performance and reliability budgets

Gate 0 establishes named benchmark hardware and corpora. These initial objectives require a Decision Record to change; they are not silently weakened to make a test pass.

| Metric | Initial objective |
|---|---|
| No-op Lazarus round trip | 100% authority files unchanged in the curated Corpus |
| Accepted Document Revision loss | zero |
| Main IDE exit caused by Host/Worker crash | zero |
| Main IDE restart caused by design-package installation | zero |
| Editing input-to-paint | p95 <= 16 ms; p99 <= 50 ms |
| Medium Workspace warm time-to-editable | p95 <= 2 s |
| Medium Workspace cold time-to-editable | p95 <= 5 s |
| Warm completion | p95 <= 150 ms |
| Local Designer immediate gesture feedback | p95 <= 33 ms |
| Designer commit acceptance | p95 <= 200 ms |
| IDE build-wrapper overhead | <= 5% over direct tool invocation, excluding compilation |
| Quiescent background CPU | sustained below 1% on the benchmark Workspace |
| Eight-hour soak | no unbounded memory, handle, or process growth |
| Core-journey keyboard access | 100% |
| Tier-1 Golden Journeys | 100% pass |

Remote Designer frames and semantic queries remain asynchronous; the input budget measures immediate feedback rather than requiring all remote results within one frame.

### 31.18 Security, licensing, and release gates

Each slice's Definition of Done includes successful and failure/recovery journeys, no Document/Project corruption, contract tests, explained performance changes, keyboard/basic accessibility, Secret/log redaction, dependency licensing, user-visible documentation, and state/config upgrade and rollback tests.

Professional 1.0 is blocked by known data loss or Project corruption; third-party native code loaded into the main IDE; unrecoverable Designer Profile update; no-op Project drift; uncontained Host crash; unauthorized Workspace auto-execution; Secrets in logs/traces/sidecars; Tier-1 Golden Journey failure; severe keyboard/IME/DPI/accessibility blockers; or unmet third-party license obligations.

### 31.19 Success metrics

Evaluation combines automated corpora, local benchmarks, optional privacy-respecting telemetry, user research, and issue data. It does not depend on mandatory cloud telemetry.

Metrics include successful existing-Project open rate, no-op round-trip rate, time to first successful Build/Run, Form-load rate, non-destructive missing-component recovery, design-package install/activation, main-process crash-free sessions, recovery and confirmed data-loss incidents, Language/Designer/Build latency distributions, Host/Worker auto-recovery, Tier-1 Package/component compatibility, and the proportion of users able to finish a full workday without returning to Lazarus plus classified reasons when they must.

The early north-star outcome is:

> The number and proportion of real Lazarus/FPC Projects for which a developer completes an Edit-Design-Build-Debug-or-Test-Commit loop in TyFPCode without conversion or data loss.

### 31.20 Roadmap change discipline

Adding a major initiative names what moves later. Gate failure changes or narrows design instead of being concealed by presentation. Slices become committed only after dependent gates pass. No large platform enters 1.0 hardening. Upstream upgrades are accepted through Compatibility Corpus evidence. Without team capacity the roadmap does not promise dates. Formal estimates include tests, upstream maintenance, documentation, cross-platform work, reliability, and licensing rather than only feature code.

### 31.21 Invariant

The delivery invariant is:

> TyFPCode ships through risk-first vertical slices, each producing a runnable, failure-aware, recoverable, and testable user loop. Valuable Lazarus/FPC assets are retained as external tools, isolated reusable code, or compatible formats while obsolete IDE-wide coupling is removed. TyControls and ATSynEdit remain ordinary selected foundation libraries. Data integrity, lossless compatibility, Host isolation, and the real RAD journey are release gates rather than cleanup work after features are declared complete.

## 32. Approved IDE application lifecycle, distribution, and product operations

This part defines TyFPCode as an installable, maintainable professional product rather than only a collection of editor and designer capabilities. It covers product and Toolchain distribution, process instances, GUI and headless entry points, startup and shutdown, configuration, recovery, updates, localization, diagnostics, privacy, and the first professional operational baseline.

### 32.1 Product-lifecycle boundary

Five asset classes have independent identities, versions, compatibility rules, installation locations, and update transactions:

1. **TyFPCode Core** contains the Workbench, Platform Kernel, core Providers, protocols, and first-party product assets.
2. **Toolchains** contain FPC, RTL/FCL, target utilities, applicable LCL and Lazarus build assets, debuggers, SDK bindings, and target-specific tools.
3. **Extensions** add IDE-facing capabilities without loading third-party native Pascal code into the Workbench process.
4. **Designer Profiles** are independently built and activated design-time component environments loaded only by Designer Hosts.
5. **Project Packages** are Project dependencies used to compile the user's program; they are not automatically IDE extensions or installed Designer components.

Installing a component may produce or activate a Designer Profile but cannot rebuild TyFPCode Core. Installing a Project dependency cannot invoke the Core updater. Updating a Toolchain cannot silently rebind an existing Workspace. Updating Core cannot silently rebuild, enable, disable, or replace third-party design packages.

The installer, package manager, Designer Profile manager, Extension manager, and Toolchain manager may share transaction infrastructure and Presentation patterns. They remain distinct product operations with distinct authority.

### 32.2 Toolchain distribution decision

TyFPCode adopts a hybrid Toolchain model. A product release can offer tested Toolchain Bundles for a predictable first experience while also discovering and registering existing FPC, Lazarus, fpcupdeluxe, cross-compilation, CI, and manually configured installations.

TyFPCode Core is not compiled around one mutable local FPC/Lazarus installation. A Toolchain Registry records each available Toolchain using a stable ID and an immutable resolved fingerprint that includes at least:

- FPC version, compiler executable, target triples, and compiler configuration;
- RTL, FCL, LCL, Lazarus, and other source/package roots when present;
- lazbuild and relevant FPC/Lazarus utilities;
- linker, assembler, resource compiler, debugger, SDK, and target utilities;
- Package database and environment overlay;
- origin, trust/provenance, managed/unmanaged status, supported Providers, and content fingerprint.

A Workspace explicitly binds a Toolchain ID or an explicit resolution policy. A resolved binding is visible in the status and build surfaces. Side-by-side Toolchains are normal. Installing or updating one creates a new identity when its effective fingerprint changes; it does not mutate the meaning of another ID or silently change a Workspace binding.

Recommended Bundles are immutable, signed, and reproducible. Existing fpcupdeluxe or manual installations are registered as externally managed Toolchains and are never modified without a separate explicit operation. A failed or incomplete discovery remains visible as a repairable Toolchain candidate rather than corrupting global configuration.

### 32.3 Instance and Workspace ownership

A small per-user **Instance Broker** receives file-association, shell, and GUI-command-line requests and routes them to an appropriate Workbench process. It can activate a window, launch a process, implement a wait token, and expire stale registrations. It does not own Documents, Projects, Workspace Graphs, commands, or authoritative user state.

The default ownership rule is:

- one Workbench process owns one Workspace;
- one Workspace can contain many directories, `.lpi` Projects, `.lpk` Packages, and Project Groups;
- one Workbench process can render multiple top-level windows and editor groups for that Workspace;
- different Workspaces normally use different Workbench processes;
- explicit invocation can request reuse, a new top-level window, or a new process.

This boundary isolates Workspace-specific environment, Extension set, Toolchain binding, trust, crash impact, and resource lifetime without degenerating into one process per file. A Document that is already owned is routed to its owner rather than independently opened for writing in a conflicting process. Read-only comparison remains possible through an explicit Document mode.

The Broker uses authenticated per-user local IPC, version negotiation, request IDs, bounded timeouts, and stale-process detection. It stores only ephemeral routing metadata. If it fails, a Workbench can still start in isolated mode and later register; Broker failure cannot make Project data unavailable.

### 32.4 Lazarus behavior retained, implementation replaced

The current Lazarus source already demonstrates useful compatibility behavior: primary and secondary configuration paths, command-line expansion, language and logging options, force-new-instance and skip-last-project switches, PID-based remote control, and `AdvancedIPC` file/project routing. Relevant starting points include `ide/packages/ideconfig/idecmdline.pas`, `ide/packages/ideconfig/ideguicmdline.pas`, and `ide/ideinstances.pas`.

TyFPCode retains and tests useful user-visible semantics and accepts selected compatible Lazarus invocation forms where valuable. It does not copy the current implementation boundary in which GUI types, timers, PID files, XML messages, global configuration, modal decisions, and IDE-instance policy are interwoven. Instance routing becomes a Kernel-adjacent product service with no dependency on Workbench controls.

### 32.5 GUI command line

`tyfpcode` is the graphical entry point. It accepts a Workspace, Project, Package, directory, or one or more files. Its initial stable surface includes:

```text
tyfpcode [workspace | project | package | directory | file...]

--goto <file:line[:column]>
--line <number>
--column <number>
--wait
--workspace <path>
--new-window
--reuse-window
--new-process
--user-profile <name-or-id>
--temporary-profile
--safe-mode
--disable-extensions
--designer-safe-mode
--reset-layout
--user-data-dir <path>
--extensions-dir <path>
--locale <locale>
--log-level <level>
--log-file <path>
--version
--help
```

The exact spelling is versioned before public release; conflicting switches fail with a useful diagnostic instead of being resolved silently. Paths after `--` are never parsed as switches. `--wait` returns when the routed Document or Workspace lease is closed and reports routing/startup failure through the process exit code.

File association covers `.lpi`, `.lpg`, `.lpk`, `.lpr`, `.pas`, `.pp`, `.inc`, `.lfm`, and the TyFPCode Workspace sidecar. Opening an `.lfm` searches for its related Pascal module and prefers the compound RAD Module surface. It falls back to a lossless text/resource view when the module cannot be resolved; association never converts the file.

### 32.6 Headless command line

`tyfpcode-cli` is a separate console executable from the same source and Provider ecosystem. It does not initialize TyControls, ATSynEdit, the Workbench, a GUI message loop, or any visual Designer surface. It uses the same Project, Toolchain, Build, Test, Package, Template, Documentation, and diagnostic contracts wherever those contracts are headless-capable.

The initial command set is:

```text
tyfpcode-cli doctor
tyfpcode-cli workspace validate
tyfpcode-cli project list
tyfpcode-cli build
tyfpcode-cli test
tyfpcode-cli package health
tyfpcode-cli template instantiate
```

Every automation command defines human output, stable versioned JSON output, meaningful exit codes, cancellation behavior, and `--no-interactive`. Headless execution cannot raise dialogs or wait for invisible UI. Secrets are never printed by default. Diagnostics and file paths use the same stable identity and source-mapping conventions as the Workbench.

CI does not automate a hidden GUI. Direct FPC/lazbuild invocation remains supported, while `tyfpcode-cli` adds Workspace resolution, Provider orchestration, validation, and consistent structured results.

### 32.7 Bootstrap and time-to-editable

Startup is staged around time-to-editable rather than completion of every background service:

1. Bootstrap resolves executable version, release channel, platform, data root, User Profile, locale, and launch intent.
2. It reads the previous-exit marker, validates the minimum state catalog, and selects normal or requested recovery behavior.
3. Configuration migrations run transactionally before incompatible state is consumed.
4. The Broker routes the request or grants a new Workspace ownership registration.
5. The Workbench displays a minimal usable shell.
6. Workspace identity, editor layout, recovery snapshots, and text Documents restore to an editable state.
7. Language, Extension, Debug, Designer, source-control, and other Workers start by demand or background priority.
8. Indexes and nonessential views hydrate without blocking editing.

The splash screen, if used, reports real stages and never masks an indefinite synchronous load. A Worker may be degraded or unavailable while text editing remains usable. A malformed settings fragment is quarantined and explained; it cannot prevent the product from opening. Unknown optional configuration fields are preserved where possible.

Workspace Tasks, external programs, package scripts, and design-time packages are never automatically executed merely because a recovery session or Workspace was opened. Trust and explicit run policy still apply.

### 32.8 Shutdown and ownership release

Closing a top-level window, closing a Workspace, and exiting a Workbench process are distinct operations. The shutdown coordinator summarizes dirty Documents, pending prepared transactions, active builds/tests/debug sessions, terminals, and detached operations. It uses each capability's declared close policy rather than asking every Tool Window to improvise a prompt.

Shutdown first persists recovery snapshots and transaction journals, then obtains or rejects close decisions, atomically saves eligible configuration/layout state, releases Workspace ownership, and stops child processes with bounded graceful deadlines. Explicitly detached user processes can remain; owned infrastructure processes cannot keep the Workbench hanging indefinitely. Forced operating-system termination leaves enough journal information for the next launch to distinguish accepted Document revisions from uncommitted operations.

No shutdown or updater path may discard dirty state because a timeout elapsed. When graceful completion is impossible, the product preserves recovery data, reports what could not complete, and makes termination an explicit user or operating-system decision.

### 32.9 Safe and recovery modes

Recovery is granular and non-destructive:

- **Core Safe Mode** uses validated default settings and layout, disables third-party Extensions, selects the base Designer Profile, and suppresses automatic background Tasks.
- **Extension Safe Mode** disables third-party Extensions without changing the selected Toolchain or ordinary settings.
- **Designer Safe Mode** uses the base Designer Profile and can still open Forms with missing-component placeholders.
- **Reset Layout** ignores or repairs Workbench layout without resetting unrelated settings.
- **Temporary User Profile** creates an isolated, disposable configuration environment.
- **Recovery Session** restores accepted Document contents but omits runtime state implicated in the prior failure.

A recovery banner makes the current mode and omitted capabilities visible. Exiting a mode does not overwrite the normal profile. Repair operations preview their scope and create backups. Repeated crash attribution can suggest disabling a specific Extension, Designer Profile, Provider, or restored view, but does not silently delete it.

### 32.10 User Profile and configuration scopes

A **User Profile** is a product-personalization collection. It is distinct from Designer Profiles, Launch Profiles, Build Configurations, Toolchain definitions, and Diagnostic Profiles.

An Extension Development User Profile is a purpose-built User Profile for an isolated self-host Workbench. A Designer Package Development Profile is instead a purpose-built Designer Profile generation. Neither introduces a new peer-level Profile category.

Effective configuration resolves through:

```text
Product Defaults
  -> Product Policy
  -> User Profile
  -> Workspace
  -> Project
  -> Configuration / Target
  -> Session / CLI Override
```

Every setting schema declares its allowed scopes, type, constraints, default, migration owner, secret classification, export/sync eligibility, and activation impact: immediate, view reload, Worker restart, Designer Profile rebuild/switch, or Workbench restart. The Settings UI shows the effective value, provenance, overridden values, validation, and activation impact.

User Profiles may include settings, keybindings, layouts, themes, locale, selected Extension set, and selected Task/template/documentation sources. Machine-specific absolute paths, credentials, signing material, tokens, and Secrets are excluded from ordinary export and future synchronization by default. Toolchain selection can be expressed as a portable constraint, but a resolved machine Toolchain path is not silently synchronized.

Profile import/export shows a diff and conflict preview. A temporary profile is first-class and requires no destructive reset of the normal profile.

### 32.11 Configuration storage and migration

Product-owned state uses versioned, schema-validated storage with atomic replace. Configuration, layout, cache, recovery, history, and Secrets have separate stores and retention policies; they are not one monolithic file. Secrets use an operating-system credential facility or a replaceable secure store rather than plain Workspace sidecars.

A migration runs as a transaction:

1. identify source and target schema versions;
2. make a bounded backup/snapshot;
3. migrate into staging while retaining unknown compatible fields;
4. validate semantic invariants;
5. atomically activate the result;
6. retain migration provenance and rollback eligibility.

Failure leaves the old state intact and starts with a diagnostic recovery choice. A Core rollback either reads compatible state or selects a pre-migration snapshot; an old binary is never pointed blindly at a newer destructive schema. Cache formats can be discarded and rebuilt, but authoritative configuration, layouts with user meaning, and recovery Documents cannot be treated as disposable caches.

### 32.12 Portable distribution

Portable mode is an explicit supported distribution, not an accidental copy of an installed directory. A portable marker or `--user-data-dir` places user configuration, Extensions, managed Toolchains, caches, logs, and recovery state beneath the selected root. Optional file associations remain an operating-system integration and are not required for operation.

Portable configuration supports relative references to content within its root. It does not rely on a Windows registry configuration root. Updates are explicit by default so a removable or replicated installation is not mutated unexpectedly. The same configuration schemas, process contracts, security checks, recovery behavior, and compatibility tests apply in installed and portable modes.

### 32.13 Installer, update channels, and rollback

The default desktop installation is per-user and does not require administrative rights. Per-machine and managed/offline layouts are optional modes. File associations, shell integration, shortcuts, and PATH integration are separately selectable and reversible.

Core update packages and manifests are signed and content-addressed. Stable, Beta, and Nightly installations use isolated product roots and User Profile namespaces unless the user explicitly imports configuration. An update is staged side by side, verified, launched through a health check, and activated through an atomic current-version switch. The immediately previous healthy Core and the relevant configuration snapshot remain available for rollback.

The product can download while idle only under the selected update policy. Activation never forces a restart while Documents are dirty or a user-visible operation is active. A Core update can request a Workbench restart; Extension, Toolchain, Project Package, and Designer Profile operations cannot masquerade as a Core update.

Preflight checks protocol compatibility, Extension compatibility declarations, state migration, disk space, running processes, rollback readability, and package signatures. Failure leaves the active installation unchanged. The updater itself is small, independently recoverable, and never trusts search-path DLLs or libraries ahead of its signed product content.

Uninstall preserves User Profiles, Projects, external Toolchains, managed Toolchains, Extensions, and caches by default according to a visible retention plan. Removing user data or Toolchains is a separate destructive choice with exact targets and recoverability explained.

### 32.14 Product update versus development package operations

The UI and commands must use unambiguous terms:

- **Update TyFPCode** changes Core product bits.
- **Install/Update Toolchain** adds a new compiler/platform environment.
- **Install/Update Extension** changes IDE extension content.
- **Build/Activate Designer Profile** changes the design-time component environment.
- **Add/Update Project Package** changes Project dependencies and authority files only through an explicit Project transaction.

No Package installation invokes a Core recompile. No Designer Profile activation edits Project dependencies unless the user requested a combined transaction and accepted its prepared diff. No Toolchain update changes Project authority files or Workspace binding as a side effect.

### 32.15 Localization

English and Simplified Chinese are first-class initial locales. User-visible strings use stable resource IDs and UTF-8 resources. Command IDs, setting keys, protocol fields, file-format identifiers, Diagnostic codes, and telemetry event names are invariant and never localized.

Locale fallback is explicit. Extensions, Templates, Help sources, and documentation declare their available locales and fallback. Missing translations do not remove commands or corrupt layouts. Initial locale switching may require a Workbench restart, but the required impact is displayed before applying the change.

Localization quality gates include pseudolocalization, expansion/truncation, accelerator conflicts, Unicode paths and input, font fallback, bidirectional-layout readiness, accessibility names, and high-DPI rendering. Existing Lazarus PO resources and loading code are reuse candidates after licensing and semantic review; translated text is never reused as a logic key.

### 32.16 Crash, support, logging, and privacy

Local diagnostics are always available; product telemetry and report upload are off by default. A crash or explicit support command can build a local previewable Support Bundle containing product and process versions, Toolchain fingerprints, protocol negotiation, redacted stacks, service health, bounded rotating logs, Operation IDs, and structured summaries of recent failures.

By default it excludes Document/source contents, credentials, tokens, signing material, the complete environment, arbitrary Project files, and unrelated path contents. The user previews, includes, excludes, and redacts data before any per-report submission. Optional anonymous product telemetry, if later enabled, is a separate consent and configuration surface from diagnostics.

Logs are bounded, rotated, categorized, correlated, and redacted at production. A failure in Language, Designer, Debug, Extension, Build, or update infrastructure is attributable without requiring the user to find several unrelated log files. `tyfpcode-cli doctor` and Workbench support export use the same diagnostic model and emit a manifest of included data.

Executable provenance, signature/trust status, search paths, loaded design packages, Toolchain origins, and protocol versions are visible in diagnostics. Reporting remains useful when offline.

### 32.17 Initial professional delivery

The first professional operational baseline includes:

- Core installer, uninstaller, signed update, and rollback;
- Stable and Beta channels with isolated installations;
- recommended managed Toolchains plus existing FPC/Lazarus/fpcupdeluxe discovery;
- explicit Workspace-to-Toolchain binding and side-by-side Toolchains;
- Instance Broker and one-Workspace-per-Workbench default ownership;
- the stable GUI command-line surface;
- headless doctor, validate, build, test, Project listing, and Package health;
- User Profiles, configuration scopes/provenance, transactional migration, and import/export preview;
- portable, Core Safe, Extension Safe, Designer Safe, Reset Layout, Temporary Profile, and Recovery modes;
- local Crash/Support Bundles with opt-in per-report submission;
- English, Simplified Chinese, and the localization framework.

Cloud settings synchronization, enterprise policy servers, fleet update orchestration, hosted crash analytics, and remote Toolchain provisioning are later capabilities. Their future possibility shapes stable IDs and configuration classifications, but they do not add cloud dependencies to the first professional product.

### 32.18 Evidence and product decision

The decision combines useful parts of current products without adopting their architectural limitations:

- Lazarus provides compatible configuration-path, command-line, startup-check, and instance-routing behaviors, but the implementation is too entangled with legacy GUI/global ownership to become the new Kernel boundary.
- VS Code demonstrates practical window routing, `--wait`, isolated user-data roots, named/temporary Profiles, and a supported portable data root.
- Visual Studio demonstrates a distinct installer, update channels, deferred activation, side-by-side instances, dedicated build tooling, and rollback to the previously installed version.
- RAD Studio demonstrates alternate configuration roots and setting migration for component-development isolation, but registry-root duplication is not a sufficient cross-platform Profile model.

TyFPCode therefore uses an independent Broker, explicit User Profiles, a hybrid immutable Toolchain Registry, separate GUI/headless executables, atomic state migration, side-by-side Core update, and independent Core/Toolchain/Extension/Designer/Package transactions.

### 32.19 Invariant

The product-operations invariant is:

> TyFPCode Core, Toolchains, Extensions, Designer Profiles, and Project Packages are independently identified, versioned, installed, and updated. One Workspace belongs to one Workbench process by default; the Instance Broker routes but owns no Project state. Headless commands use the same capability contracts without loading the Workbench. Startup, shutdown, configuration migration, and version activation preserve accepted state and are recoverable. Updates never force dirty-state loss, Toolchain changes never silently alter Workspace binding, and crash/support data remains local and user-reviewed unless the user explicitly submits it.

## 33. Approved Lazarus, Delphi, and Visual Studio feature audit and TyFPCode decisions

This audit is not a count of menus or a request to clone another IDE. Lazarus already contains substantial Pascal, RAD, Package, Build, Debug, documentation, and tooling capability; its main weakness is that those capabilities are fragmented across legacy windows, menus, global current-state objects, and static IDE Packages. Delphi is the closest interaction benchmark for a Pascal-first RAD workflow. Visual Studio is the engineering-workflow benchmark for Workspace/Solution navigation, search, language intelligence, debugging, testing, diagnostics, and source control.

TyFPCode retains Lazarus/FPC semantics and source assets where they are sound, reaches Delphi-level RAD continuity and Visual-Studio-level engineering coherence, and rejects the architectural liabilities of all three products.

### 33.1 Audit decisions

Each audited capability receives one of six product decisions:

| Decision | Meaning |
|---|---|
| Retain | Preserve a proven Lazarus/FPC format, semantic rule, behavior, or code asset |
| Modernize | Preserve the capability while replacing its entry point, state ownership, interaction, or process boundary |
| Match | Reach the normal professional-IDE baseline |
| Differentiate | Make the capability a reason to choose TyFPCode rather than only a parity item |
| Defer | Preserve the architectural entry point but exclude it from professional 1.0 |
| Reject | Explicitly exclude the legacy behavior or product direction |

A capability can combine these decisions at different layers. For example, TyFPCode retains LFM semantics, modernizes the design interaction, matches professional selection/layout tooling, and differentiates through process isolation and lossless missing-component recovery.

### 33.2 Workbench and capability discovery

| Capability | Lazarus evidence | Delphi / Visual Studio benchmark | TyFPCode decision |
|---|---|---|---|
| Unified search | Core entries plus add-ons such as IDE Scout; multiple separate windows | RAD Studio IDE Insight searches commands, components, Forms, settings, layouts, Files, and Templates; Visual Studio search spans commands, settings, files, types, and members | One Search/Command Center with typed Provider results |
| Command discovery | Menu- and shortcut-first | Search-driven invocation and shortcut/location hints | Every Command is searchable, keyboard invokable, context-filtered, and identifiable by stable ID |
| Contextual commands | Current window and global IDE state | Better editor/designer/inspector and selection context | Context Engine computes applicability; UI does not invent authority |
| Layout | Independent Forms and optional Docking packages | Docking, saved layouts, multi-display work | Layout Graph rather than a snapshot of control coordinates |
| Product state | Distributed across dialogs and windows | Status, notifications, output, and tool surfaces | Unified Status, Notification, Operation Center, and service health |
| Settings discovery | Large hierarchical options tree | Search can locate individual preferences/options | Searchable schemas with effective value, provenance, scope, and activation impact |
| Recent work | Files and Projects | Recent Files, Projects, solutions, clones, and layouts | Separate recent Workspace, Project, Document, Task, and Template identities |

TyFPCode does not create unrelated quick-open, command-palette, component-search, settings-search, and window-search implementations. One entry surface queries several capability Providers and clearly groups results while retaining specialized focused searches where their interaction requires it.

### 33.3 Workspace, Project, and Package

| Capability | Lazarus | Delphi | Visual Studio | TyFPCode decision |
|---|---|---|---|---|
| Single Project | Mature `.lpi` Project | Mature Project | Mature Project | Open/save unchanged through Project Provider |
| Multi-Project | `.lpg` and bundled Project Groups | Project Group | Solution | Federated Workspace Graph |
| Open directory | Secondary workflow | Secondary workflow | Folder view with background indexing | First-class mixed directory/Project/Package Workspace |
| Packages | `.lpk` is deeply integrated with IDE package installation | Runtime and design-time Packages | Project references, package dependencies, VSIX, and workloads are distinct | Project Package, Extension, Designer Profile, and Toolchain remain distinct |
| Dependency view | Project Inspector and Package Graph | Project Manager and dependencies | Solution dependencies, references, and packages | One queryable multi-layer graph with several projections |
| Multiple Toolchains | Primarily current Lazarus/FPC configuration | Platforms and SDKs | Workloads, SDKs, and platforms | Explicit Workspace binding to immutable Toolchain identity |
| Active item | Global Current Project dominates | Active Project | Startup Project and multiple startup Projects | Selection, active Project, Build Target, and Launch Target are independent concepts |
| Files and symbols | Project Inspector, Code Explorer, and Code Browser are separate | Project Manager and Structure | Solution Explorer can project files and symbols | Explorer switches among logical, physical, Package, dependency, and symbol projections |
| Active-Document sync | Fragmented | Basic synchronization | Track/Sync Active Document | Optional two-way synchronization without changing authority |
| Project upgrade | Usually retains Lazarus format | New releases can upgrade Projects | Some Project systems migrate formats | Never silently convert; Sidecars extend without taking authority |

Opening a directory is important for Pascal scripts, historical trees, utilities, generated source, and repositories that contain several Lazarus Projects. Background indexing can begin without manufacturing or rewriting a Project. When real `.lpi`, `.lpk`, or `.lpg` files are discovered they enter the same Workspace Graph without conversion.

### 33.4 Code editing and Pascal Language Platform

The Lazarus command and source implementations demonstrate significant Pascal-specific capability: interface/implementation/initialization navigation, include and `uses` navigation, declaration lookup, identifier references, procedure lists, completion, class completion, Use Unit, syntax checks, Unit Dependencies, Code Explorer, FPDoc, and several refactorings. These semantics are assets, not evidence that the new product should retain the old menu/window ownership.

Professional 1.0 includes:

| Capability | TyFPCode decision |
|---|---|
| Completion, parameter help, and hover | Structured results with origin, symbol identity, type, documentation, and confidence |
| Declaration, implementation, and type navigation | Direct navigation plus Peek without disturbing the current editing flow |
| Find References | Structured, grouped, filterable, cancellable, and revision-aware result set |
| Workspace Symbol | Units, types, routines, members, Packages, Forms, and resources |
| Breadcrumbs/navigation bar | Unit section, nested type/routine, and conditional-compilation context |
| Semantic highlighting | Language result independent of lexical text highlighting |
| Inline Diagnostics | FPC, syntax, semantic, style, and analysis results with stable codes and Quick Actions |
| Rename | Transactional preview, conflict checks, cross-unit edits, and one platform Undo entry |
| Class Completion | Retain CodeTools behavior behind a prepared multi-edit preview |
| Extract Procedure/Method | A reliable, well-tested initial Pascal subset |
| Add/Use Unit | First-class Pascal Quick Action with correct interface/implementation placement |
| Event-handler generation | Designer and Language Workers prepare one atomic cross-document transaction |
| Formatting | Replaceable Formatter Provider; JCF and Lazarus formatting assets are candidates |
| Call/type/unit hierarchy | One stable query/result model rather than unrelated windows |
| CodeLens | Optional references, tests, overrides/implementations, and other deterministic information |
| Inlay hints | Optional Provider-produced parameter/type and framework information |
| Conditional compilation | Active/inactive branches explain the selected Toolchain, target, defines, and include context |
| Macro recording/automation | Retained as user automation without bypassing Document transactions |

Delphi's refactoring-preview model and Visual Studio's combination of Quick Actions, generation, fixes, references, and navigation are the interaction benchmarks. TyFPCode does not compete by advertising the largest refactoring menu. Every shipped multi-file operation must be safe for Pascal syntax, conditional compilation, source encodings, authority files, accepted Document Revisions, preview, cancellation, and Undo.

### 33.5 RAD Designer and component workflow

RAD is the most important differentiated product area.

| Capability | Lazarus | Delphi | Visual Studio | TyFPCode decision |
|---|---|---|---|---|
| Real component instances | Design packages load into the IDE | BPL design packages load into the IDE | Varies by Project designer | Real rendering in isolated Designer Host |
| Code/Design relationship | Separate Forms or optional Docked Form Editor | Strong Code/Design/History continuity | Integrated per supported Project type | One RAD Module with Code, Design, Resource, and History surfaces |
| Object Inspector | Properties and Events | Filtering, Events, Quick Actions | Designer-specific property surfaces | Stable Property Model with specialized Property Editors |
| Component Palette | Mature but tied to installed IDE packages | Contextual Tool Palette | Toolbox | Searchable by Profile, framework, category, compatibility, and recent/favorite use |
| Component hierarchy | Several designer/inspector views | Structure View | Document Outline | One Component Outline synchronized with canvas and Inspector |
| Selection and layout | Grid, anchors, alignment, tab order | Mature RAD gestures | Mature in individual visual designers | Complete selection, drag, resize, align, distribute, anchors/constraints, tab order, and keyboard editing |
| Event generation | Double-click and Events page | Strong code linkage | Designer-specific | Atomic Designer-plus-Language operation |
| Form inheritance | LFM behavior | Mature | Framework-specific | Retain Lazarus semantics and make inherited/local state explicit |
| Frame and Data Module | Supported | Mature | Framework-specific | First-class RAD Module kinds |
| Third-party designer code | Static package in IDE process | Native BPL in IDE process | Varies | Only in Designer Host and selected Designer Profile |
| Multi-device preview | Widgetset/target differences without one coherent surface | FireMonkey multi-device preview | Device preview in selected frameworks | Deferred Provider-driven multi-target preview; never a fake generic skin |
| Data binding design | Dataset and component-specific editors | LiveBindings Designer | Framework-specific binding designers | Deferred framework Provider capability, not a Kernel-wide abstraction |
| Missing components | Often blocks full design load | Missing package obstructs design | Varies | Placeholder retains class, hierarchy, raw values, and source data; later repair/rebind |
| Designer crash | Can terminate/corrupt the IDE session | BPL can terminate the IDE | Some designers are isolated | Workbench remains alive; Host, Scene, selection, and prepared-state recovery are explicit |
| Component installation | Rebuild Lazarus IDE | Install/load design package | VSIX/Toolbox/designer-specific | Build, validate, and atomically activate a new Designer Profile only |

The Designer reuses Lazarus LFM streaming, IDEIntf design semantics, component/property editor behavior, form inheritance, and other proven source as far as isolation and licensing allow. Delphi's RAD continuity is an interaction reference. TyFPCode does not copy LiveBindings into a universal product model: data binding, reports, database schemas, Web UI, and specialized visual editors enter through framework-specific Designer Capabilities.

### 33.6 Build, Run, and Deploy

Professional 1.0 includes Compile, Build, Clean, Rebuild, current-file compilation where meaningful, Lazarus Build Modes, multi-Project graph builds, cancellable parallel scheduling where Providers declare safety, Toolchain/Target/Configuration matrices, structured and raw build output, FPC Diagnostics, Artifact Explorer, Launch Profiles, Compound Launch, and target-specific Deploy Providers.

Lazarus Build Modes, macros, lazbuild behavior, compiler invocation, package-order resolution, and FPC message parsing are primary reuse candidates. Delphi and Visual Studio provide the interaction reference for configuration/platform selection, dependency visualization, output grouping, and multiple launch targets.

Build state never exists only as console text. Each run records the resolved Toolchain fingerprint, target, Configuration, parameters, environment overlay, inputs, Diagnostics, duration, termination, and produced Artifact identities. Remote deployment is architecturally supported but target Providers enter incrementally after the core local journey.

### 33.7 Debugger

Lazarus already exposes Watches, Locals, Breakpoints, Call Stack, Threads, Registers, Assembler, Memory, Debug Output, Debug Events, Evaluate/Modify, Attach/Detach, and several FpDebug/GDB/LLDB families. TyFPCode extracts and adapts these backends and Pascal value semantics instead of replacing them with a minimal stepper.

Professional 1.0 includes:

- multiple Debug Sessions and explicit active-session selection;
- Launch and Attach, pause/continue/stop/detach, source stepping, and run/step to cursor;
- source, function, address, condition, hit-count, log/trace, and supported data breakpoints;
- Locals, Autos, Watches, Evaluate/Modify, and editor data tips;
- Call Stack, Threads, Modules, Memory, Registers, Disassembly, Debug Console, and raw adapter output;
- exception/signal policy and break-on-condition rules;
- Pascal-aware rendering for strings, arrays, sets, classes, interfaces, variants, properties, and nested values;
- breakpoint grouping, persistence, verification, and source mapping;
- Adapter crash containment, attribution, restart, and degraded text-editing continuation.

Visual Studio is the interaction and diagnostics benchmark. Custom Debug Visualizers, profiler-timeline correlation, and advanced remote/embedded debugging follow through Provider SDKs. Edit and Continue or Hot Reload is not promised until a specific FPC/runtime/target combination can implement it safely and contract tests prove it.

### 33.8 Test and quality workflow

Lazarus/FPC includes FPCUnit and runner assets, but testing is not a unified core IDE workflow. TyFPCode uses a Test Provider/Adapter model so FPCUnit, DUnitX-compatible tools, command-line test programs, and future frameworks share discovery, execution, debug, cancellation, navigation, and results without being forced into one framework.

Professional 1.0 includes background or explicit discovery, Workspace/Project/Suite/Test hierarchy, filters and traits, run/debug at any node, status glyphs near source, failure Diagnostics and stack navigation, output and attachments, duration, cancellation, rerun failed, and bounded local result history. Test identity survives rediscovery where the Provider can produce a stable identity.

Coverage follows in 1.x through a Coverage Provider with source-revision identity, result import/export, line/branch presentation where available, and historical comparison. Coverage cannot paint current source using a result from a different revision without a warning and explicit mapping.

### 33.9 Performance and runtime diagnostics

Lazarus assets such as HeapTrc integration, LeakView, message/address parsing, and external gprof/Valgrind flows are useful starting points, but they do not yet form one session/result experience.

The delivery sequence is:

1. professional 1.0: HeapTrc/leak navigation, process crash/exception results, raw output, address-to-source resolution, and reproducible Diagnostic Sessions;
2. 1.x: CPU sampling, call tree, flame graph, memory snapshots, allocation/leak hotspots, comparison, and export/import;
3. later: debugger event timeline, remote collection, target-specific instruments, and richer cross-run regression analysis.

Collection is performed by external tools or isolated Diagnostics Workers. The Workbench consumes a common Profile Session, sample/event, stack-frame, module, source-location, and Artifact model. A single platform profiler is never hard-coded into the Kernel.

### 33.10 Source control and collaboration

Professional 1.0 includes Repository discovery, multi-Repository Workspace state, stage/unstage, commit/amend, branch/checkout, fetch/pull/push, safe merge/rebase fundamentals, diff, three-way merge, conflicts, file/line history, blame, cancellation, prepared-operation previews where destructive risk exists, and access to the underlying Git command/result.

One Source Control model feeds Explorer decorations, editor gutters, Change Review, Status, Commands, Diagnostics, and notifications. Tool Windows do not run their own unrelated Git status polling.

Commit graphs, advanced stash/worktree flows, Pull Request Providers, inline review, remote checks, and Issue integration follow in 1.x. GitHub, GitLab, Gitea, Forgejo, Azure DevOps, and other hosting services are Provider integrations rather than a Kernel dependency. Lazarus SVN and other bundled version-control packages remain behavioral/source references for non-Git extension points, but they do not determine the new model.

### 33.11 Package, Extension, and component ecosystem

The Lazarus tree already bundles valuable IDE-related Packages such as CodeTools/Cody, FpDebug and debugger adapters, Project Groups, Online Package Manager, LeakView, Docking, FPCUnit, JCF, CHM/external Help, Project Templates, macro scripting, and IDE inspection tools. Their existence demonstrates reusable behavior and code; their static IDE-Package deployment is not retained.

TyFPCode presents separate product surfaces:

- Package Explorer for Project `.lpk` dependencies;
- Component Catalog for runtime/design-time controls;
- Designer Profile Manager for building, testing, activating, and rolling back design environments;
- Extension Manager for IDE capabilities;
- Toolchain Manager for FPC/Lazarus/SDK environments;
- Update Center for TyFPCode Core only.

A catalog item may contain several Artifacts, but its prepared installation plan itemizes runtime Package, design-time Package, Designer Profile change, optional Extension, Toolchain constraints, licenses, executable code, and Project-file changes. The user owns the trust decision for code they select. TyFPCode still owns process isolation, attribution, Profile rollback, exact target preview, and authority-file transaction safety.

### 33.12 Documentation and Help

Lazarus FPC documentation lookup, FPDoc editing/search, CHM/LHelp control, external Help, context identifiers, compiler-message Help, and Pascal binding documentation are reuse candidates.

Professional 1.0 provides cursor-context F1, version-aligned Pascal/FPC/LCL/Package API indexing, stable symbol-to-document links, local and online sources, Workspace documentation search, example/template linkage, compiler Diagnostic explanations, a Documentation Source Manager, locale fallback, and offline operation.

Documentation is bound to Toolchain and Package versions where possible. An AI explanation is not a substitute for deterministic symbol, compiler, and version identity. Future Assistant Providers use explicit permissions and cannot become a dependency of Language, Build, Test, or Documentation contracts.

### 33.13 Explicitly deferred product areas

The architecture preserves entries for these valuable areas but they do not displace professional 1.0 work:

- cloud User Profile synchronization and enterprise fleet policy;
- real-time collaborative editing and hosted review;
- deep Pull Request and CI-host integration;
- container/remote Workspace ownership;
- complete embedded-device fleet management;
- UML and general modeling;
- a universal database Schema Explorer;
- a universal LiveBindings clone;
- report designers;
- AI programming assistants;
- Hot Reload/Edit and Continue;
- commercial Marketplace infrastructure.

They enter through existing Capability, Provider, Document, Designer, Toolchain, Task, and Extension contracts. Their future presence does not justify speculative Kernel abstractions beyond stable identities and capability negotiation.

### 33.14 Explicitly rejected legacy behavior

TyFPCode rejects:

- third-party native design packages in the Workbench process;
- rebuilding TyFPCode Core after installing a component;
- one global Current Project driving every window;
- menu handlers directly calling specific Forms;
- Tool Windows holding control or domain-object pointers to one another;
- one monolithic Options dialog owning every Provider's state;
- treating compiler output text as the authoritative Build model;
- automatic Project conversion or authority-file rewriting on open;
- discarding unknown LFM/component data when a class cannot be loaded;
- promising runtime features that FPC and a target cannot safely implement;
- turning TyControls or ATSynEdit into artificial product-architecture layers;
- forcing every framework's binding, deployment, preview, or design semantics into one universal implementation.

### 33.15 Product differentiation

Professional 1.0 must be more than a modern Lazarus surface. Five testable differentiators define the product:

1. **Lossless ecosystem inheritance:** real Lazarus/FPC Projects open and save without conversion, and unknown data remains intact.
2. **Real RAD components without Core rebuild:** third-party controls execute and render for real only inside recoverable Designer Hosts and independently activated Designer Profiles.
3. **A Pascal-native engineering graph:** Workspace understands Projects, Packages, Units, Includes, LFM resources, Toolchains, targets, and conditional compilation as related identities.
4. **One recoverable professional loop:** Edit, Design, Build, Debug/Test, and Commit share Document, Operation, Diagnostic, Artifact, history, and transaction semantics.
5. **Multi-Toolchain cross-platform reproducibility:** Workspace environment is explicit and fingerprinted; an update cannot silently change the effective build.

### 33.16 Invariant

The competitive-feature invariant is:

> TyFPCode does not pursue parity by counting menus. It retains the proven Pascal, Package, LFM, CodeTools, Build, Debug, and documentation semantics of Lazarus/FPC; adopts the coherent RAD interaction lessons of Delphi; and reaches the engineering baseline demonstrated by Visual Studio in Workspace navigation, language intelligence, debugging, testing, diagnostics, and source control. Every capability participates in the common product model and obeys lossless data handling, process isolation, prepared transactions, cancellation, and failure recovery instead of accumulating as another window that directly calls the rest of the IDE.

## 34. Approved Lazarus source reuse and modernization ledger

This audit examined the local Lazarus `main` tree at `D:\fpcupdeluxe\lazarus`, commit `81064da2037f`, whose current source version constants report `4.99.0.0`. It establishes how TyFPCode will actually copy, modify, execute, wrap, test, and maintain Lazarus source. It replaces the vague instruction to "reuse Lazarus" with process ownership, source families, prohibited dependencies, compatibility responsibilities, licensing gates, and upgrade discipline.

### 34.1 Selected reuse strategy

Three broad strategies were considered:

1. Reimplement everything. This produces a clean initial namespace but discards decades of FPC, Pascal, LFM, Package, Designer, and Debug behavior and creates a large compatibility risk.
2. Fork the Lazarus IDE and replace its visible controls. This can produce an early screenshot, but retains MainIDE, SourceEditor, static IDE Packages, global current-state ownership, window coupling, and restart/rebuild behavior.
3. Selectively fork and extract proven code into isolated capability processes behind TyFPCode contracts.

TyFPCode selects the third strategy. It is not a clean-room rewrite based only on observations: substantial Lazarus code is expected to be copied, modified, tested, pinned, and synchronized. The unit and process boundaries are new even where the algorithms and semantics are retained.

### 34.2 Reuse levels

| Level | Treatment |
|---|---|
| R0 External execution | Do not copy an implementation; invoke its stable executable or command-line surface |
| R1 Direct/lightly patched reuse | Pin upstream files, preserve their structure, and carry only small compatibility/build patches |
| R2 Fork and extraction | Copy source and change dependency, lifecycle, state, threading, error, or interface boundaries |
| R3 Format/behavior compatibility | Treat current behavior and files as a compatibility specification while implementing a TyFPCode-owned model |
| R4 Reject | Do not include the code in the product architecture; consult it only for historical behavior or migration tests |

Every imported file has an authoritative ledger row. A row records upstream repository and commit, original path, destination, license, reuse level, process owner, retained behavior, prohibited dependencies, adapter contract, local patches, tests, last upstream comparison, and upstream-contribution status.

### 34.3 CodeTools in Language Worker

CodeTools is one of the highest-value source families. The inspected tree contains approximately 76 non-test Pascal units; a broad UI/global-dependency scan identifies roughly 19 with obvious UI or IDE-state references, while much of the parsing, cache, graph, query, and change machinery is comparatively independent.

The initial R1/R2 source set includes:

```text
codecache.pas
sourcelog.pas
linkscanner.pas
pascalreadertool.pas
pascalparsertool.pas
codetree.pas
codeatom.pas
basiccodetools.pas
customcodetool.pas
stdcodetools.pas
finddeclarationtool.pas
finddeclarationcache.pas
identcompletiontool.pas
codecompletiontool.pas
eventcodetool.pas
resourcecodetool.pas
directivestree.pas
expreval.pas
ctunitgraph.pas
ctunitgroupgraph.pas
ppucodetools.pas
ppuparser.pas
ppugraph.pas
sourcechanger.pas
extractproctool.pas
changedeclarationtool.pas
codebeautifier.pas
codetoolmanager.pas
```

Retained behavior includes Pascal scanning/parsing and Code Trees, FPC configuration and macros, Includes and conditional compilation, unit lookup and Uses Graphs, declaration/implementation/reference/overload queries, completion and class completion, event-handler generation, existing source-change/refactoring algorithms, and PPU information.

The fork removes or replaces the global `CodeToolBoss`, direct disk-buffer ownership, SourceEditor callbacks, modal error interaction, IDE Options globals, direct source-file writes, results without Document Revision, and unbounded synchronous calls.

The new boundary is:

```text
Document Snapshot + Revision
        -> CodeTools compatibility layer
        -> Workspace/Toolchain-scoped CodeToolManager
        -> versioned Language Result or Prepared Text Edits
```

Each Workspace/Toolchain Context receives isolated CodeTools state and caches. A Language Worker can return prepared edits; it cannot save an authority file. Cancellation checks are introduced at query/traversal boundaries and results are rejected when their input Revision is stale.

Cody dialogs, Docking examples, IDE registration, and CodeTools configuration Forms are not reused. Useful nonvisual algorithms within those files can be extracted separately under their own ledger entries.

### 34.4 Project, Package, Project Group, and compiler configuration

Initial source candidates include:

```text
ide/packages/ideproject/
  projectdefs.pas
  projectresources.pas
  runparamoptions.pas
  projecticon.pas

ide/packages/idepackager/
  packagedefs.pas
  packagesystem.pas
  packagelinks.pas
  lpkcache.pas
  interpkgconflictfiles.pas

ide/packages/ideconfig/
  compileroptions.pp
  parsedcompileropts.pas
  compoptsmodes.pas
  projectbuildmode.pas
  modematrixopts.pas
  searchpathprocs.pas
  projpackcommon.pas
  findprojpackunit.pas

components/projectgroups/
  projectgroup.pp
  lazprojectgroups.pas
```

`project.pp` and `packagedefs.pas` contain valuable file-version compatibility, path, Build Mode, Package-dependency, option, resource, and default-value behavior. They also depend on IDE interfaces, CodeTools globals, Environment Options, message services, modal result types, debugger links, and Package-manager callbacks. The complete Lazarus `TProject` cannot therefore become the TyFPCode Kernel Project object.

The implementation extracts format parsers, historical-version rules, compiler/build option value objects, dependency rules, and selected algorithms. A TyFPCode Project Graph owns the product domain. A Lazarus Project Provider projects `.lpi`, `.lpk`, and `.lpg` content into that graph and prepares authority-file mutations.

Current Lazarus Project saving modifies known paths in the already loaded `TXMLConfig` DOM and therefore preserves some unknown content. It also advances versions, deletes default-valued nodes, rewrites lists, and normalizes paths. TyFPCode cannot equate this with the required lossless behavior.

The compatibility representation is:

```text
Original XML DOM
  + known semantic projection
  + mutation overlay
  + unknown-node/attribute preservation map
  + exact prepared diff
```

Opening without a Project mutation writes zero bytes. A known-field mutation changes only the accepted semantic region. Unknown nodes, attributes, extensions, and ordering are retained as far as the format permits. Format upgrade is an explicit command. Every writer is tested against the Compatibility Corpus and the original Lazarus loader/writer behavior.

### 34.5 LFM streaming and Designer Host

This area maximizes real source reuse but all native design-time execution remains inside Designer Host.

#### LFM streaming: R1/R2

```text
lcl/lresources.pp
components/ideintf/unitresources.pas
components/lazutils/projresconvert.pas
components/lazutils/compwriterpas.pas
components/lazutils/lazpasreadutil.pas
```

TyFPCode retains text/binary LFM conversion, `TReader`/`TWriter`, `DefineProperties`, inherited/object/inline semantics, component-class lookup, custom-property handling, LFM header parsing, and resource-directive behavior.

#### Component and resource registration: R1/R2

```text
components/buildintf/componentreg.pas
components/buildintf/unitresourceintf.pas
components/buildintf/projpackintf.pas
```

These units provide useful component categories/priorities, registered component classes, resource-format registration, and designer-base-class concepts. In-memory class and RTTI pointers never cross the Host protocol.

#### Designer semantics: R2

```text
components/ideintf/formeditingintf.pas
components/ideintf/componenteditors.pas
components/ideintf/propedits.pp

designer/designer.pp
designer/designerprocs.pas
designer/controlselection.pp
designer/framedesigner.pas
designer/noncontroldesigner.pas
designer/customnonformdesigner.pas
designer/jitforms.pp
designer/menudesignerbase.pas
designer/menueditor.pp
```

`designer.pp` directly depends on SourceEditor, LazIDEIntf, IDE commands, menus, Object Inspector, global `Application`, and existing window behavior. It cannot cross into Workbench or define the new process contract. It nevertheless contains mature component creation/deletion/paste/rename, parenting, selection and grabbers, alignment/scaling/movement, inherited Forms, Frames/Data Modules, Designer Undo, Component/Property Editor invocation, non-LCL Designer Mediators, event handling/method creation, and menu design.

The first extraction stage deliberately avoids an up-front rewrite:

```text
forked existing Lazarus Designer in Designer Host
        -> intercept component mutations, selection, commands, and errors
        -> produce Remote Scene / Frame / Property Snapshot
        -> TyFPCode Workbench renders and orchestrates
```

After the decisive prototype, the Host interior separates incrementally into Designer Runtime, Designer Semantic Model, LFM Persistence, Legacy Editor Compatibility, Remote Scene Adapter, and Designer Protocol Adapter. The protocol boundary is stable even while legacy interior code is gradually untangled.

#### Legacy Component and Property Editors

Existing third-party behavior is preserved:

- property `GetValue`, `SetValue`, enumeration, attributes, and subproperty logic executes inside Host;
- Object Inspector receives serialized descriptors and values rather than RTTI pointers;
- Component Editor verbs become remotely invokable command descriptors;
- `ExecuteVerb` runs inside Host;
- legacy custom Property/Component Editor dialogs may initially open as Host-owned native modal windows;
- a future declarative Remote Property Editor API improves integration without requiring old packages to be rewritten.

This preserves real third-party rendering and the established design-time editor ecosystem. Lazarus Object Inspector windows, Designer Docking, old Tool Palette controls, toolbars, and menus are not reused in Workbench; their semantics are projected through new contracts.

### 34.6 Build system

The first compatibility path uses R0 execution for:

```text
fpc
lazbuild
make / fpmake
fpcres / windres
linker / assembler
pas2js
```

`lazbuild` is an early behavioral baseline so TyFPCode does not immediately reimplement every Lazarus build decision. TyFPCode still owns Workspace scheduling, Operation state, cancellation, Diagnostics, Artifact identity, and presentation.

R1/R2 source candidates are:

```text
components/buildintf/ideexterntoolintf.pas

ide/packages/ideconfig/
  exttools.pas
  etfpcmsgparser.pas
  etfpcmsgfilepool.pas
  etmakemsgparser.pas
  etpas2jsmsgparser.pas
  transfermacros.pp
  idetransfermacros.pas
  parsedcompileropts.pas
  compileroptions.pp
  searchpathprocs.pas
  findprojpackunit.pas
```

TyFPCode retains FPC message IDs/severity, file/line/column and missing-unit interpretation, Make/Pas2JS parsing, macro/path expansion, and selected mature process-pipe/cancellation/exit handling. Messages Window, `LazMessageWorker`, Active Project, IDE Tool Status, GUI dialogs, and direct Lazarus global objects are replaced by Process, Build Event, Diagnostic, Artifact, and Operation contracts.

`IDEBuildManager` and current Project BuildManager remain behavior and extraction references. Only independently testable scheduling/option algorithms enter the Build Provider; the legacy manager never becomes Kernel authority.

### 34.7 Debug system

The inspected `components/fpdebug` family contains approximately 64 primary units and is predominantly nonvisual. It is a strong R1/R2 candidate for an isolated Debug Adapter process.

The core set includes:

```text
components/fpdebug/
  fpdbgclasses.pp
  fpdbgcontroller.pas
  fpdbgdwarf*.pas
  fpdbgsymtable*.pas
  fpdbgloader.pp
  fpdbgcpu*.pas
  fpdbgwin*.pas
  fpdbglinux*.pas
  fpdbgdarwinclasses.pas
  fpdbgrsp*.pas
  fpimgreader*.pas
  fpwatchresultdata.pas
  debuginoutputprocessor.pas
```

Backend candidates include:

```text
components/lazdebuggers/
  lazdebuggerintf/*
  lazdebuggerfp/*
  lazdebuggerfpgdbmi/*
  lazdebuggerfplldb/*
  lazdebuggerlldb/*
  lazdebuggerfprspremote/*
  cmdlinedebuggerbase/*
```

Pascal result/formatting candidates include:

```text
ide/packages/idedebugger/
  idedebuggerwatchresult.pas
  idedebuggerwatchresultjson.pas
  idedebuggerwatchresutils.pas
  idedebuggerwatchresprinter.pas
  idedebuggervalueformatter.pas
  idedebuggerdisplayformats.pas
  idedebuggerbackendvalueconv.pas
  idedebuggerexcludedroutines.pas
```

TyFPCode retains Pascal types, Watch results, arrays/sets/strings/objects, DWARF/symbol/loading behavior, target CPU/OS implementations, and backend conversion where contract tests prove compatibility. Watches, Locals, Threads, Registers, Memory, Breakpoint, and other Lazarus Forms are rejected; Workbench renders Debug Protocol state. DebugManager/BaseDebugManager and GUI dialogs remain workflow/edge-case references rather than product authority.

### 34.8 Other reusable Lazarus assets

| Capability | Candidate source | Decision |
|---|---|---|
| Documentation | `idehelputils`, CHM content/data Providers, LHelp control/core, FPDoc parsers | Extract nonvisual parsers/providers into Documentation Worker; replace windows |
| Leak diagnostics | `components/leakview/dbginforeader.pas`, `leakinfo.pas` | Extract parsing, module/address/source mapping; replace LeakView UI |
| Tests | FPCUnit runtime, discovery conventions, result formats | Test Adapter; do not bind product to GUI runner |
| Project Templates | `components/projecttemplates` | Retain compatible template/generation behavior; replace IDE registration/UI |
| Project Groups | `components/projectgroups/projectgroup.pp` | `.lpg` compatibility Provider and graph projection |
| Package catalog | Online Package Manager manifests/dependency experience | Behavior/security input; installation transaction and UI are new |
| Help | FPC/FPDoc/CHM/LHelp | Reuse indexing/control protocols where appropriate; unify Documentation Platform |
| Delphi conversion | `resourceconvertproc.pas`, `projresconvert.pas`, other conversion tools | Isolated explicit Import Tool; never part of ordinary open |
| Macros/external tools | `transfermacros.pp`, External Tools | Compatibility import and execution Adapter |
| SVN and other VCS add-ons | `lazsvnpkg` | Reference for non-Git extension cases; do not reuse legacy UI/model |
| IDE inspection | IdeInspector | Useful while studying/forking Lazarus internals; not a product subsystem |

Every row remains subject to per-file dependency and license review. A directory name is not a license conclusion.

### 34.9 LazUtils and LCL foundation reuse

Likely R1 LazUtils candidates include `LazFileUtils`, `LazUTF8`, `LazStringUtils`, `Laz2_XMLRead`, `Laz2_XMLWrite`, `Laz2_DOM`, `Laz2_XMLCfg`, `LazConfigStorage`, `UTF8Process`, `LazLoggerBase`, `LazFileCache`, `AvgLvlTree`, and `LazMethodList`.

Compatibility Providers, Workers, and Hosts can reuse them when their per-file licenses and behavior fit. Workbench/Core imports only genuinely general utilities; convenience cannot reintroduce Lazarus global caches, XML configuration ownership, logging globals, or IDE objects as Kernel state. Global caches are wrapped and scoped or replaced where concurrent Workspaces/process lifecycles require it.

LCL belongs in Designer Host, third-party design packages, user Lazarus applications, and legacy design-time editors. The visible TyFPCode Workbench continues to use TyControls. LCL window ownership does not enter the Workbench merely because LCL streaming or controls are used inside a Host.

### 34.10 Explicitly rejected Lazarus IDE skeleton

The following are R4 architecture assets, although small independently testable algorithms can receive separate extraction rows:

```text
ide/main.pp and MainIDE lifecycle/ownership
ide/mainbar.pas
ide/sourceeditor.pp and SourceEditorManager
SynEdit-based IDE editor UI
MenuIntf menu ownership
ToolbarIntf
IDEWindowIntf window ownership
LazIDEIntf pointer-based Extension surface
ObjectInspector visual implementation
AnchorDocking IDE layout ownership
Environment/IDE Options dialog hierarchy
static IDE Package installation
Build Lazarus after installing a component
Debugger GUI dialogs
global Current Project / Current Designer / Current Debugger
```

Their behavior is useful for feature audit and compatibility edge cases. Their class ownership and cross-window relationships are not modernization inputs.

### 34.11 License decision and compliance gate

The Lazarus repository license overview states that `ide`, `designer`, `debugger`, `packager`, and CodeTools are principally GPLv2, while LCL is principally modified LGPL with a linking exception and Components vary. Each file's header is authoritative. The local evidence begins at `COPYING.txt`, `COPYING.modifiedLGPL.txt`, and the headers of every candidate file.

The customer confirmed on 2026-08-22 that TyFPCode is an open-source project and will adopt the same layered licensing strategy as Lazarus. The product decision is therefore:

- original TyFPCode Workbench/Core and original code forming GPL-coupled IDE capability works use the GNU General Public License, version 2 (GPLv2), matching the Lazarus IDE license direction;
- imported or modified Lazarus files retain their original copyright notices and per-file licenses rather than being indiscriminately relicensed;
- LCL and applicable exception files retain the modified LGPL and linking exception where their headers permit it; MPL, Apache, and component-specific sources retain their applicable licenses;
- delivered binaries and corresponding-source distribution comply with every included work's effective obligations, and the most restrictive applicable combined-work terms are respected.

Consequently:

- maximum direct reuse/modification of Lazarus IDE, Designer, CodeTools, FpDebug, and related GPL source requires a GPL-compatible distribution strategy for the affected delivered works;
- process isolation is a reliability and lifecycle boundary, not a mechanism that changes or evades license obligations;
- an incompatible proprietary product direction is outside the approved design and would invalidate the assumed direct-copy strategy absent additional permission;
- the final combined-license conclusion is a per-file legal review and is not inferred from directory or process topology.

The product-license direction is closed. Gate G0-G still creates the per-file license manifest, verifies notices and source-offer/distribution obligations, and obtains qualified release-compliance review before the first externally distributed binary, whether or not a large fork has been imported. That review validates execution of the chosen direction; it does not reopen whether TyFPCode is open source.

### 34.12 Upstream synchronization and Patch Queue

The repository cannot contain an untracked copy of Lazarus that silently diverges. Every imported source record contains:

```text
upstream repository and commit
original path and destination package/process
license/SPDX and retained notices
reuse level and retained behavior
local patch IDs and prohibited dependencies
contract adapter and compatibility tests
last upstream comparison
upstreamed / accepted / pending / TyFPCode-specific status
```

Vendored files preserve original headers and history metadata. TyFPCode adapters normally live outside upstream source. Drive-by formatting is forbidden. Each Patch addresses one explicit extraction or compatibility issue. General improvements are proposed upstream where practical. An upstream refresh reapplies the Patch Queue and runs upstream tests, contract tests, Golden Journeys, and the Compatibility Corpus before acceptance.

No implementation edits `D:\fpcupdeluxe\lazarus` in place. Implementation imports from a pinned revision into controlled TyFPCode dependency/source locations. Release builds cannot depend on the developer's local path.

### 34.13 Extraction order

The reuse work proceeds in this dependency/risk order:

1. build the format corpus and prove `.lpi/.lpk/.lpg/.lfm` no-mutation round trips;
2. host CodeTools behind Document Snapshot/Revision and Language contracts;
3. run the existing Designer fork inside Designer Host and prove real third-party controls plus legacy editors;
4. establish lazbuild/FPC compatibility execution and structured message parsing;
5. host FpDebug/GDB/LLDB families behind Debug Adapter contracts;
6. extract Documentation, Leak, Test, Template, converter, and supporting Providers;
7. progressively eliminate remaining global IDE interfaces inside Designer, Project, and Build forks;
8. continuously reduce patches and synchronize with upstream evidence.

This is a strangler extraction: stable TyFPCode process contracts surround working Lazarus code first, then legacy interior coupling is removed incrementally. A rewrite is required only when reuse cannot satisfy isolation, losslessness, license, performance, or maintainability gates.

### 34.14 Invariant

The source-reuse invariant is:

> TyFPCode will directly reuse and modify substantial Lazarus source, but the reuse boundary follows format semantics, proven algorithms, and isolated capability processes rather than the old Lazarus IDE's class and window boundaries. CodeTools belongs in Language Worker, Lazarus Designer and design-time packages in Designer Host, FpDebug/backends in Debug Adapter, and compiler/build tools remain external processes. Project, Package, Project Group, and LFM formats enter new product models through unknown-data-preserving compatibility layers. MainIDE, SourceEditor, legacy window ownership, and static IDE Package lifecycle cannot become TyFPCode architecture. Every imported file remains pinned, attributed, licensed, tested, and traceable to upstream.

## 35. Approved final consistency review and canonical decisions

### 35.1 Review outcome

The final cross-section review covered architecture, process lifecycle, state authority, mutation and Undo, protocol planes, failure containment, Package and Profile terminology, initial scope, foundation-library roles, and open decisions across Sections 1 through 34.

No fundamental contradiction requires an architecture change. The reviewed design consistently describes one Pascal-first product built around platform-owned state, capability contracts, lossless Lazarus compatibility, real isolated design-time execution, and recoverable external processes. Earlier shorthand is superseded by the canonical decisions in this section wherever wording differs.

### 35.2 Canonical architecture and process vocabulary

| Term | Canonical meaning |
| --- | --- |
| TyFPCode Core | Versioned product distribution containing the Platform Kernel, Workbench implementation, core Providers, protocols, and first-party assets; it is not a synonym for every child process |
| Workbench process | The visible main IDE process; by default it owns one Workspace and may render multiple top-level Windows |
| Platform Kernel | Product-domain contracts and authorities used by the Workbench and capabilities; it is not a UI toolkit or a collection of global Lazarus objects |
| Provider | A logical implementation of a capability contract; it may be in-process or backed by a Worker, Host, Adapter, or external tool |
| Worker | A supervised service process for isolated or expensive product work, such as Pascal analysis or documentation indexing |
| Designer Host | A process that loads one compatible Designer Profile generation, constructs real design-time components, and owns live designer runtime state |
| Extension Host | A lazily activated process for executable IDE Extensions; declarative contributions may be consumed without starting it |
| Debug Adapter | A per-Debug-Session process by default, translating the stable Debug contract to FpDebug, GDB, LLDB, RSP, or another backend |
| Instance Broker | A small per-user routing service; it can find and activate Workbench processes but owns no Workspace, Document, or Project state |

The default deployment is one Workspace per Workbench process. Language Workers are supervised according to Analysis Context and resource policy. Designer Hosts are versioned by Profile generation and can be switched atomically. Extension Hosts activate by contribution demand. Debug Adapters follow Debug Session lifetime. Compiler processes, build tools, tests, programs, VCS commands, terminal shells, and external tools follow their owning Operation or Terminal Session rather than being described globally as either permanent or ephemeral.

### 35.3 Canonical state and mutation authority

| State or resource | Authority | What other processes may do |
| --- | --- | --- |
| Open text/LFM content, versions, save state, recovery, user-visible Undo | Document Platform | Views render/input; Language and Designer processes mirror revisions and prepare changes |
| Multi-file and Project resource mutation | Workspace Transaction layer | Providers and Extensions return version-preconditioned plans/edits for validation and commit |
| Project/Package/Group semantics | Project Graph plus native-format Provider | Native files remain authority for representable data; Provider projects and prepares minimal mutations |
| Live design-time component graph, RTTI, layout validation, real rendering | Designer Host for one Design Revision | Workbench owns Commands, typed Selection presentation, accepted LFM Document, transactions, and Undo |
| Build outputs and provenance | Artifact Registry and Build Records | Compiler/tool processes produce candidates; failed or partial output is not registered as a valid Artifact |
| User settings and layouts | Configuration transaction layer | Views and Extensions propose scoped changes; Secrets remain in the Secret Store |

"Sole writer" means sole **IDE-internal commit authority**. A trusted Package, Extension, Task, compiler, or external program can still use operating-system APIs under the user's authority. Such an uncoordinated write is detected and reconciled as an external filesystem change; it is never retroactively presented as an atomic IDE transaction.

Designer Host may retain transient gesture state and Host-local rollback needed by reused Lazarus algorithms. It cannot save authority files or own the user-visible Undo history. Accepting one Prepared Design Change creates one version-checked Document/Workspace transaction; Undo restores authoritative resources first and then resynchronizes the Host.

### 35.4 Canonical Profile namespace

| Profile | Purpose and scope |
| --- | --- |
| User Profile | Product personalization: settings, keybindings, layouts, themes, locale, selected Extension set, and eligible content sources |
| Designer Profile | Deterministically built design-time component environment for a Toolchain/platform/widgetset and desired Designer Package graph |
| Launch Profile | Explicit Run/Debug target, Artifact selection, arguments, environment, deployment, terminal, and adapter policy |
| Test Profile | Test discovery/execution selection, build policy, filters, concurrency, retries, Coverage, and output behavior |
| Diagnostic Profile | Performance/runtime evidence collection plan, target, Collectors, build overlay, limits, and retention |
| Extension Development User Profile | Isolated User Profile used to self-host and test IDE Extensions without disturbing the normal environment |
| Designer Package Development Profile | Isolated Designer Profile generation built for developing/debugging design-time Packages without replacing the active healthy generation |
| Shell Profile | Interpreter selection plus command-mode argument policy for a Terminal Session or Execution Target: the executable, its command-mode switches, startup behavior, and working-directory and environment origin |
| Automation Profile | The non-interactive Shell Profile variant used by Task and Debug, so personal interactive startup scripts do not make automation slow or non-deterministic |

The two Development names are specializations of existing Profile types, not additional peer authorities. Automation Profile is likewise a specialization of Shell Profile rather than a peer authority. Build Configuration and Toolchain are not called Profiles.

### 35.5 Lifecycle taxonomy

Product operations manage five independently versioned asset classes: TyFPCode Core, Toolchains, Extensions, Designer Profiles, and Project Packages. Package Center presents three contribution lifecycles inside that larger model: Project Package, Designer Package, and IDE Extension. A single catalog distribution can contain all three contributions, but installation never merges their activation scope or process ownership.

The UI uses distinct verbs: Update TyFPCode, Install/Update Toolchain, Install/Update Extension, Build/Activate Designer Profile, and Add/Update Project Package. None is allowed to masquerade as another or silently mutate another asset class.

### 35.6 Initial Designer Package scope

The professional 1.0 baseline stores one user-level default desired Designer Package set. A Workspace session combines that desired state with its resolved Toolchain, host OS/CPU, widgetset, content hashes, and build options to select or build a compatible Designer Profile generation. Multiple cached generations and side-by-side healthy/previous generations are expected.

The initial limitation is only that different Workspaces do not persist independently curated desired Designer Package sets. It does not imply one universal Host binary, one mutable global process, silent Toolchain rebinding, or inability to recover a previous Profile. Workspace-specific desired sets remain a later compatible extension.

### 35.7 Foundation-library boundary

TyControls and ATSynEdit are ordinary selected foundation libraries, not architecture layers and not source-migration programs. Product development uses their controls and APIs normally.

TyControls implements visible Workbench Views. ATSynEdit implements Code Views. Stable Workbench and `ITextView` boundaries exist because Kernel, Document, Command, Undo, and capability contracts must not become concrete-control APIs. If a required API is missing, the implementation uses a small bridge, contributes an upstream improvement, or carries a narrowly documented patch. This does not create a TyControls or ATSynEdit subsystem.

Lazarus source has a different role: substantial proven format, language, Designer, Package, Build, Debug, Test, Documentation, and diagnostic behavior is deliberately imported, forked, modified, or invoked externally according to the Section 34 ledger.

### 35.8 Canonical protocol and rendering planes

Local capability control protocols use schema-defined framed asynchronous messages, explicit request identity, cancellation, timeouts, version/capability negotiation, revision preconditions, and bounded queues. Inspectable JSON is the initial control encoding; the schema and semantics, not JSON object layout accidents, form the compatibility contract.

Large snapshots, binaries, traces, and frames use resource handles, shared files, shared memory, or separate bounded data channels. Designer rendering has three coordinated representations:

1. the control plane carries reliable commands, mutations, acknowledgements, selection, focus, and lifecycle;
2. the Frame plane carries droppable/coalescible BGRA surfaces with Frame and Design revisions;
3. the Design Scene carries versioned semantic geometry, hierarchy, accessibility, hit-test, and adornment information.

A dropped Frame is recoverable; a dropped accepted mutation is not. Scene or Frame data never becomes Document authority, and the Workbench validates mutating interactions against the Host and explicit revisions.

### 35.9 Canonical failure outcomes

| Failure | Required outcome |
| --- | --- |
| Language Worker crash/hang | Text editing and saving continue; stale semantic results expire; Worker restarts within bounded policy |
| Designer Host/Profile failure | Last accepted LFM remains intact; Design View degrades; restart, previous Profile, or Safe Designer Mode is offered |
| Debug Adapter failure | Debug Session fails with Debuggee state reported as exited, alive, or unknown; Documents remain unaffected |
| Extension Host failure | Affected executable contributions degrade or quarantine; Workbench and committed state continue |
| Compiler/build/tool failure | Operation and Diagnostics retain evidence; partial output is not promoted to a valid Artifact |
| Workbench/OS termination | Accepted Documents and transaction journals remain recoverable; no child process may become the only owner of user data |
| Update or migration failure | Previous healthy generation/state remains active or is explicitly recoverable; dirty Documents are never sacrificed to complete activation |

Crash containment is not a malicious-code sandbox. User-selected native code normally executes with the user's operating-system authority; provenance, exact execution phases, recovery, and state protection remain product responsibilities.

### 35.10 Licensing decision

TyFPCode is an open-source project and follows Lazarus' layered license strategy. Original TyFPCode IDE/Core code uses GPLv2 in line with the Lazarus IDE. Imported and modified files retain their per-file licenses and notices, including modified LGPL linking exceptions, MPL, Apache, and component-specific terms where applicable. A source file's header and the per-file import ledger are authoritative over directory-level shorthand.

The architecture does not use process isolation to evade licensing. Gate G0-G must generate a complete license/SPDX/notice manifest, verify compatible combination and distribution obligations for every delivered binary, preserve corresponding source as required, and obtain qualified release-compliance review before the first externally distributed binary. The open-source direction is decided; only compliance evidence remains.

### 35.11 Finalization state

All requested product-design areas are covered, internally reconciled, and approved. No additional major platform is required before implementation planning. Features explicitly classified Later or Rejected remain outside professional 1.0 unless a later product decision names what moves out to make room.

Implementation planning is authorized. It uses one versioned delivery roadmap plus separate executable plans for large capability increments. Each increment must end in a runnable, user-verifiable product capability; it must not create a decorative Workbench shell without an edit/build/run outcome. Compatibility, Document authority, and Designer isolation remain dependency gates, but Designer is not required in the first usable increment.

### 35.12 Invariant

> TyFPCode has one coherent product model: one Workbench owns one Workspace by default; platform authorities own durable state; Views and external processes project or prepare changes through versioned contracts; five product asset classes retain independent lifecycles; every Profile name identifies one explicit scope; TyControls and ATSynEdit remain ordinary foundation libraries; Lazarus source is reused substantially behind modern boundaries; real third-party components execute only in recoverable Designer Hosts; and GPLv2-compatible open-source distribution plus per-file license preservation is a release gate rather than an architectural afterthought.

## 36. Approved implementation sequencing, naming, repository, and version policy

### 36.1 Decision authority

The customer approved the complete product design and authorized implementation planning on 2026-08-22. This section records post-review delivery decisions. Where the chronological implication of Section 31 differs, this section controls delivery order without changing the approved capability architecture or professional 1.0 scope.

### 36.2 Official name and repository

The official product and repository name is **TyFPCode**. Executables use `tyfpcode` and `tyfpcode-cli`; product-owned Workspace sidecars use `.tyfpcode/`. The repository at `D:\Projects\TyFPCode` was initialized on the `main` branch on 2026-08-22.

TyControls at `D:\Projects\ty-controls` and ATSynEdit at `D:\Projects\atSynedit` remain external foundation-library checkouts. Development uses pinned dependency identities plus local-path overrides; TyFPCode does not edit either checkout as an incidental build step.

### 36.3 Usability-first implementation rule

Implementation begins with the smallest genuine developer loop, not the simultaneous construction of every architecture process. Every accepted increment must produce a runnable application and one large, directly verifiable user outcome.

The first product increment may intentionally omit Designer, `.lpi` mutation, CodeTools/Language Worker, Debug Adapter, Extension Host, docking, package installation, and most professional Tool Views. Omitting them is sequencing, not rejection. A later capability starts only after the feasibility gate on which it depends.

### 36.4 First usable increment

The `0.1.0.x` line delivers one coherent outcome:

```text
launch TyFPCode
-> open one .lpr or .pas program
-> edit it in ATSynEdit
-> save without changing unsupported content
-> compile asynchronously with a selected local FPC
-> inspect exact output and basic file/line diagnostics
-> navigate to an error
-> run or stop the produced executable
-> close without losing dirty content
```

Its visible shell is implemented with TyControls. It uses a focused Document model and service objects rather than putting file ownership, compiler processes, and version policy into the main form. The UI remains responsive while compilation or the program is running.

### 36.5 Increment order

The default delivery order is:

1. single-file edit/build/run;
2. multiple Documents, search, session restore, and ordinary editor usability;
3. lossless Lazarus `.lpi` Project opening, lazbuild, Project Explorer, and explicit build/run context;
4. Pascal lexical and semantic language intelligence through the isolated Language Worker;
5. professional Workspace, refactoring, task, source-control, test, debug, and diagnostic loops;
6. Designer Host feasibility gate followed by `TTyForm` Create-Design-Run;
7. component Palette/Inspector/events and Designer Package installation without rebuilding Core;
8. Extension SDK/self-hosting, product operations, cross-platform hardening, and complete 1.0 acceptance.

Items 3 through 5 may be regrouped when dependencies make another usable increment smaller. Designer may begin earlier as an isolated feasibility prototype, but it is not allowed to delay delivery of the first useful editor/build/run product.

### 36.6 Dependency-scoped gates

Gate 0 is not one monolithic prerequisite. The first increment requires only the minimum ATSynEdit view bridge, TyControls shell proof, local FPC process/cancellation path, and dependency bootstrap. Lossless Lazarus-format work gates Project mutation. The Language Worker gate gates semantic features. The Designer Host gate gates Designer production code and the Component Ecosystem.

A failed gate changes or narrows only the dependent plan. It does not justify weakening Document authority, loading third-party native design code into the Workbench, or hiding an unfinished process behind a nonfunctional UI.

### 36.7 Version-number policy

TyFPCode versions contain four numeric fields:

```text
Major.Minor.Patch.Build
```

- `Major` remains `0` until the first stable release satisfying the approved professional product requirements.
- While `Major = 0`, `Minor` increases only for a particularly significant capability or architecture change.
- Ordinary features, compatible improvements, and fixes increase `Patch`.
- A round that changes no product code does not increase `Patch`. Adding only tests, documents, or build tooling leaves the version where it is.
- The four fields are declared in the Lazarus project files, which are their only source.
- `Build` identifies a cut Artifact. It is raised in the project files when an Artifact is cut and is `0` until then; compiling does not change it, and an ordinary development build therefore reports Build `0`.
- Changing Major, Minor, or Patch resets Build to `0`.
- The initial source baseline is `0.1.0.0`.
- The first complete stable release is `1.0.0.0`.

Release tooling records the Git revision and dependency fingerprints in every binary it produces. A build made directly in the IDE reports them as `unknown`, so it cannot be mistaken for a cut Artifact.

### 36.8 Versioned milestone policy

The roadmap uses Patch releases for ordinary increments inside an established architecture line. The initial planned lines are:

| Version line | Verifiable product outcome | Bump reason |
| --- | --- | --- |
| `0.1.0.x` | Single-file Free Pascal edit/build/run | First usable baseline |
| `0.1.1.x` onward | Multi-document, Project, language, and daily-workflow increments | Ordinary compatible capabilities |
| `0.2.0.x` | Isolated real-rendering Designer Host architecture enters production | Particularly significant capability and process architecture |
| `0.2.1.x` onward | RAD interactions and component ecosystem breadth | Ordinary capabilities on the Designer architecture |
| `0.3.0.x` | Professional debug/test/diagnostic adapter family becomes a coherent product platform | Particularly significant engineering capability |
| `0.4.0.x` | Versioned out-of-process Extension SDK and self-hosting | Particularly significant extensibility architecture |
| `0.5.0.x` | Install/update/portable/cross-platform product operations reach release-grade form | Particularly significant distribution architecture |
| `0.9.0.x` | Feature-complete 1.0 candidate and hardening line | Major release-readiness transition |
| `1.0.0.0` | All approved professional requirements pass stable-release gates | First stable complete release |

The table fixes semantic thresholds, not a promise that every listed Patch number must be consumed. A new ordinary function increments Patch; a Minor bump requires an explicit Decision Record explaining the major capability or architecture change.

### 36.9 Invariant

> TyFPCode grows through usable vertical outcomes. The first release edits, compiles, and runs real Free Pascal code; later releases add Project, language, engineering, RAD, extension, and product-operation depth behind their approved boundaries. No capability is implemented merely to complete a layer diagram, no high-risk capability is productionized before its own gate, and no future completeness goal is allowed to prevent a smaller honest version from being useful today.
