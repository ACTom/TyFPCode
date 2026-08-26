# TyFPCode

TyFPCode is a Free Pascal development environment built as usable vertical releases. Its first milestone, `0.1.0.x`, is delivered and deliberately simple: open one Free Pascal source file, edit it, build it with the real toolchain, and run the result. `0.1.4.x` is delivered: Pascal outline, completion, go-to-definition, find references and live diagnostics, computed by CodeTools in an isolated Language Worker process that never makes the caret wait.

The [product design specification](docs/superpowers/specs/2026-08-21-tyfpcode-product-design.md) defines the product boundaries. The [versioned delivery roadmap](docs/superpowers/plans/2026-08-22-tyfpcode-versioned-delivery-roadmap.md) records the planned milestones. The visual Designer begins on the `0.2.x` line, not `0.1.x`.

The [document index](docs/README.md) explains how to navigate the specification. The [0.1.4 progress record](docs/status/0.1.4-progress.md) states which rulings govern the latest milestone and how every finding was disposed of; the [0.1.3](docs/status/0.1.3-progress.md), [0.1.2](docs/status/0.1.2-progress.md), [0.1.1](docs/status/0.1.1-progress.md) and [0.1.0](docs/status/0.1.0-progress.md) progress records are the completed history of the earlier milestones. [`NOTICE.md`](NOTICE.md) lists every third-party work linked into the delivered binary and states the combined-work conclusion. The [0.1.4 acceptance record](docs/acceptance/0.1.4.md) holds the latest milestone's evidence and is explicit about which items are automated and which were observed by a person at the running window; the [0.1.3](docs/acceptance/0.1.3.md), [0.1.2](docs/acceptance/0.1.2.md), [0.1.1](docs/acceptance/0.1.1.md) and [0.1.0](docs/acceptance/0.1.0.md) acceptance records are the earlier milestones'.

## Commands

From the repository root, use Windows PowerShell 5.1:

```powershell
tools\bootstrap-dependencies.ps1
tools\build.ps1
tools\test.ps1
tools\smoke-0.1.4.ps1
```

The bootstrap command prepares checkout-local dependencies. Build products, compiler intermediates, and local dependency state are generated artifacts and are excluded by `.gitignore`, as is the machine-local dependency configuration a developer copies from `config/dependencies.local.json.example`; source version metadata remains tracked in `config/version.json`.

Every command runs on Windows PowerShell 5.1 and none requires PowerShell 7. Scripts are invoked as `powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools\<script>.ps1`.

The smoke command is the `0.1.4.x` acceptance gate. It bootstraps dependencies, builds the application, runs the FPCUnit suite and both tooling suites, checks the four-field version the binary reports against `config/version.json`, asserts that `--version` writes neither user settings nor Workspace state and that the notice manifest still covers every locked work, compiles and runs the `hello` fixture, requires the `broken` fixture to produce a located diagnostic, requires the Language Worker binary to be present, and fails the build if any unit under `src/` or `app/` names CodeTools. It refuses to pass if the suite reports fewer tests than the count recorded in the progress record:

```powershell
tools\smoke-0.1.4.ps1 -LazBuild C:\lazarus\lazbuild.exe -Fpc C:\lazarus\fpc\3.2.2\bin\x86_64-win64\fpc.exe
```

Each smoke run allocates a Build number, because it performs a real application build. The tooling suites are not part of `tools\test.ps1` and can also be invoked directly:

```powershell
tests\scripts\test-version.ps1
tests\scripts\test-bootstrap.ps1
```

## License

TyFPCode is free software: you can redistribute it and/or modify it under the terms of the GNU
General Public License as published by the Free Software Foundation, **either version 2 of the
License, or (at your option) any later version**. The full text of version 2 is in
[`LICENSE`](LICENSE).

[`NOTICE.md`](NOTICE.md) lists every third-party work linked into the delivered binary, the
licence each declares, and the combined-work conclusion. The "or later" is a recorded decision,
CD-1 in [`docs/status/customer-decisions.md`](docs/status/customer-decisions.md); it exists
because two linked works are LGPL-3-based, which a version-2-only grant could reach only through
their linking exception.

The Pascal sources carry no per-file licence headers, because the house style admits no comments
in Pascal sources. The grant above is therefore the authoritative statement for every file in
`src/`, `app/` and `tests/`.
