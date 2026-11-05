# TyFPCode

TyFPCode is a Pascal-first IDE for Free Pascal and Lazarus, written in Object Pascal against
the LCL. Language analysis, the form designer, debugging and extensions run in separate
processes, so a crash takes down a child rather than the IDE, and a window layout is stored
as meaning rather than as a control hierarchy, so it cannot be scrambled.

It is also the flagship application for [TyControls](https://github.com/ACTom/TyControls):
problems a real IDE meets are fed back into that library.

## Status

Pre-release, Windows only, version line `0.9.x`. The project is working through the release
ladder in
[`docs/superpowers/specs/2026-10-27-tyfpcode-takeover-restructure-design.md`](docs/superpowers/specs/2026-10-27-tyfpcode-takeover-restructure-design.md):
first a base worth building on, then an IDE that builds and debugs itself, then usability,
and only then a first public release. [`docs/status/current.md`](docs/status/current.md)
says where the work stands today.

## Building

Requirements: Windows, Windows PowerShell 5.1, FPC 3.2.2, Lazarus 4.4 with `lazbuild`, git,
and network access to GitHub for the first build.

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools\build.ps1
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools\test.ps1 -SkipBootstrap
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools\gate.ps1
```

`build.ps1` clones the pinned dependencies into `.deps/`, allocates a build number and
compiles the IDE and its workers into `build/bin/`. `test.ps1` runs the FPCUnit suite.
`gate.ps1` is the whole acceptance gate. The build never writes into the Lazarus
installation; [`docs/README.md`](docs/README.md) explains where it does write, how to keep
that path short enough for FPC, and how to build against a live TyControls checkout.

## Documents

Start at [`docs/README.md`](docs/README.md). The product specification is
[`docs/superpowers/specs/2026-08-21-tyfpcode-product-design.md`](docs/superpowers/specs/2026-08-21-tyfpcode-product-design.md).
Records from the `0.1.0` to `0.9.388` milestones are under [`docs/archive/`](docs/archive/README.md).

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
