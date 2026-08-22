# TyFPCode

TyFPCode is a Free Pascal development environment built as usable vertical releases. Its `0.1.x` journey is deliberately simple: open one Free Pascal source file, edit it, build it with the real toolchain, and run the result.

The [product design specification](docs/superpowers/specs/2026-08-21-tyfpcode-product-design.md) defines the product boundaries. The [versioned delivery roadmap](docs/superpowers/plans/2026-08-22-tyfpcode-versioned-delivery-roadmap.md) records the planned milestones. The visual Designer begins on the `0.2.x` line, not `0.1.x`.

## Commands

From the repository root, use PowerShell:

```powershell
.\scripts\bootstrap.ps1
.\scripts\build.ps1
.\scripts\test.ps1
```

The bootstrap command prepares checkout-local dependencies. Build products, compiler intermediates, local dependency state, and machine-local dependency configuration are generated artifacts and are excluded by `.gitignore`; source version metadata remains tracked in `config/version.json`.
