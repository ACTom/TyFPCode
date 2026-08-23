# TyFPCode

TyFPCode is a Free Pascal development environment built as usable vertical releases. Its first milestone, `0.1.0.x`, is deliberately simple: open one Free Pascal source file, edit it, build it with the real toolchain, and run the result.

The [product design specification](docs/superpowers/specs/2026-08-21-tyfpcode-product-design.md) defines the product boundaries. The [versioned delivery roadmap](docs/superpowers/plans/2026-08-22-tyfpcode-versioned-delivery-roadmap.md) records the planned milestones. The visual Designer begins on the `0.2.x` line, not `0.1.x`.

The [document index](docs/README.md) explains how to navigate the specification. The [0.1.0 progress record](docs/status/0.1.0-progress.md) states what is built, what is in flight, and which findings are still open.

## Commands

From the repository root, use PowerShell:

```powershell
tools\bootstrap-dependencies.ps1
tools\build.ps1
tools\test.ps1
```

The bootstrap command prepares checkout-local dependencies. Build products, compiler intermediates, and local dependency state are generated artifacts and are excluded by `.gitignore`, as is the machine-local dependency configuration a developer copies from `config/dependencies.local.json.example`; source version metadata remains tracked in `config/version.json`.

The build command requires PowerShell 7, because `tools\prepare-version.ps1` uses a .NET Core file API that Windows PowerShell 5.1 does not provide. The test command runs on either. The tooling suites are not part of `tools\test.ps1` and are invoked directly:

```powershell
tests\scripts\test-version.ps1
tests\scripts\test-bootstrap.ps1
```
