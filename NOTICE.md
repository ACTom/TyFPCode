# Third-party notices

This file is the `0.1.0.x` portion of the notice obligation in section 35.10 of the
[product design specification](docs/specs/2026-08-21-tyfpcode-product-design.md).
It lists every separately licensed work that is linked into the delivered binary
`build/Release/bin/tyfpcode.exe`, together with its upstream, the revision this milestone pins, the
licence it declares, and where that licence text lives inside the upstream project.

`0.1.0.x` imports no Lazarus source into this repository. The per-file import ledger required
by section 34.11 therefore has nothing to record for this milestone. Linking is a different
question from importing, and the works below are linked.

TyFPCode's own source is licensed under the GNU General Public License, **version 2 or, at your
option, any later version**. The full text of version 2 is in [`LICENSE`](LICENSE).

The "or later" is deliberate and is recorded as CD-1 in
[`docs/status/customer-decisions.md`](docs/status/customer-decisions.md). Two of the linked works
below are LGPL **3**-based; under a version-2-only grant they would be reachable only through
their linking exception, because LGPL-3 converts to GPL-3 and GPL-3 is incompatible with
GPL-2-only. The "or later" gives every linked work a second, independent route.

## Works linked into `build/Release/bin/tyfpcode.exe`

The five pinned dependencies are git submodules under `deps/`, declared in
[`.gitmodules`](.gitmodules), and each submodule pin is the revision. Anyone may build against the
packages registered in their own Lazarus; the revisions below describe the binaries the release tooling
produces, which is what is delivered.

| Work | Upstream | Pinned revision | Declared licence | Licence text |
| --- | --- | --- | --- | --- |
| TyControls | https://github.com/ACTom/TyControls.git | `0e2f475802c83a6d2f3b1e484d45cfdce12e390d` | Modified LGPL — LGPL-2.1-or-later with the static-linking exception, stated explicitly in `COPYING.modifiedLGPL.txt` | `COPYING.modifiedLGPL.txt` and `COPYING.LGPL.txt` at the repository root; stated in `README.en.md` |
| ATSynEdit | https://github.com/Alexey-T/ATSynEdit.git | `09d35b25e5d737f48c50e63ae0ab53bd7d6f58f5` | MPL-2.0 or LGPL, at the recipient's choice | `license.txt` at the repository root; repeated in the header of each unit |
| BGRABitmap | https://github.com/bgrabitmap/bgrabitmap.git | `44a65262e214feb89605d4bb555771f1a3f2df29` | Modified LGPL — **LGPL-3** with the static-linking exception; see open question 3 | `COPYING.modifiedLGPL.txt` and `COPYING.LGPL.txt` at the repository root; `<License>` in `bgrabitmap/bgrabitmappack.lpk` |
| EncConv | https://github.com/Alexey-T/EncConv.git | `8caaa6b9838b2587d1d0a007dbc4a728a1306a72` | "same as for Lazarus" — see the open question below | `readme.txt` at the repository root |
| ATFlatControls | https://github.com/Alexey-T/ATFlatControls.git | `a11815006f884f20625ba3aacedf18ef1f72ecf7` | MPL-2.0 or LGPL, at the recipient's choice | `license.txt` at the repository root |
| Free Pascal RTL, FCL and packages | https://www.freepascal.org/ — FPC 3.2.2, x86_64-win64 | released compiler 3.2.2, installed at `C:\lazarus\fpc\3.2.2` | LGPL-2.1-or-later with the FPC static-linking exception | `source/rtl/COPYING.FPC` and `source/rtl/COPYING.txt` in the FPC source tree |
| Lazarus LCL, LCLBase, LazUtils and `freetypelaz` | https://gitlab.com/freepascal.org/lazarus/lazarus — Lazarus 4.4 | released IDE 4.4, installed at `C:\lazarus` | Modified LGPL — LGPL-2-or-later with the linking exception, per `<lazarus>/COPYING.txt`. `freetypelaz` declares "Modified LGPL-2 or FreeType License" | `COPYING.modifiedLGPL.txt`, `COPYING.LGPL.txt` and `COPYING.txt` at the Lazarus installation root |

The package closure that produces this list is checkable from the project files rather than
asserted: `ide/tyfpcode.lpi` requires `atsynedit_package`, `tycontrols` and `LCL`;
`atsynedit_package.lpk` requires `BGRABitmapPack`, `encconv_package`, `atflatcontrols_package`,
`LCL` and `FCL`; `tycontrols.lpk` requires `BGRABitmapPack` and `LCL`; `bgrabitmappack.lpk`
requires `LCL` and `FCL`; and `lclbase.lpk` requires `freetypelaz` and `chm`. The Lazarus IDE
itself, which is GPLv2, is not linked into `tyfpcode.exe` — only the LCL and its supporting
packages are. **CodeTools, which is also GPLv2, is linked into the second delivered binary**; see
the section below.

## Works linked into `build/Release/bin/tyfpcode-langworker.exe`

Since `0.1.4.x` the product delivers a second binary: the Pascal Language Worker. It exists so that
CodeTools runs in its own process, which keeps a parser crash away from unsaved documents
(spec 17.5) and keeps a 550 ms engine initialisation off the Workbench's startup path. It is also a
licence boundary, and that is not incidental.

| Work | Upstream | Version | Declared licence | Licence text |
| --- | --- | --- | --- | --- |
| Lazarus CodeTools | https://gitlab.com/freepascal.org/lazarus/lazarus — Lazarus 4.4 | released IDE 4.4, installed at `C:\lazarus\components\codetools` | **GNU General Public License, version 2 or later.** Plain GPL — *not* the modified LGPL the LCL carries | the per-unit header of every CodeTools unit, e.g. `codetoolmanager.pas`; `COPYING.txt` at the Lazarus installation root |
| Lazarus LazUtils | as above | as above | Modified LGPL — LGPL-2-or-later with the linking exception | `COPYING.modifiedLGPL.txt`, `COPYING.LGPL.txt` |
| Free Pascal RTL and FCL | https://www.freepascal.org/ — FPC 3.2.2, x86_64-win64 | released compiler 3.2.2 | LGPL-2.1-or-later with the FPC static-linking exception | `source/rtl/COPYING.FPC`, `source/rtl/COPYING.txt` |

The worker links no LCL, no widgetset, and none of the five pinned dependencies. Its own units are
`worker/*/*.pas` and `src/lang/*.pas`.

### Combined-work conclusion for the worker

`build/Release/bin/tyfpcode-langworker.exe` is distributed under the **GNU General Public License, version 2
or later** — the same terms as `tyfpcode.exe`.

**CodeTools differs from every other work this product links, and the difference is worth stating
plainly.** Each entry in the table above this one is LGPL with a linking exception, so the combined
work reaches GPL-2-or-later by two independent paths and could in principle have been distributed
under other terms. CodeTools has **no exception path**: it is ordinary GPL-2-or-later, so any binary
linking it must be GPL-2-or-later. That is satisfied here because TyFPCode is GPL-2-or-later
already.

The consequence is confined by the process boundary. `tyfpcode.exe` links no CodeTools unit, and
`tools/smoke-0.1.4.ps1` fails the build if any unit under `src/` or `ide/` names one. Should the
Workbench's licensing ever need to change, that boundary is what keeps the question answerable
rather than foreclosed.
## Works linked into `build/Release/bin/tyfpcode-designerhost.exe`

The designer host loads the forms a user designs, so it links the components it offers and the
design-time interfaces of Lazarus their editors need. It is a process of its own, and `tools/gate.ps1`
fails if a unit under `src/` or `ide/` names it or one of those interfaces.

| Work | Upstream | Version | Declared licence |
| --- | --- | --- | --- |
| TyControls with its design-time units, BGRABitmap | as above | the pins above | as above |
| Lazarus LCL, LazUtils, LazControls, LazEdit, IDEIntf, BuildIntf, DateTimeCtrls, TAChart, SQLDBLaz | https://gitlab.com/freepascal.org/lazarus/lazarus — Lazarus 4.4 | released IDE 4.4 | Modified LGPL — LGPL-2-or-later with the linking exception. The unit `registersqldb` of SQLDBLaz is **GPL-2-or-later** |
| Lazarus CodeTools and DebuggerIntf, which IDEIntf uses | as above | as above | **GNU General Public License, version 2 or later** |
| Printer4Lazarus, SDFLaz, MemDSLaz, RunTimeTypeInfoControls | as above | as above | LGPL, per each package file |
| tdbf (`DBFLaz`) | as above | as above | LGPL with the linking exception |
| SynEdit | as above | as above | MPL-1.1 **or GPL-2-or-later**, at the recipient's choice; taken under the GPL here |
| Free Pascal RTL, FCL and packages | https://www.freepascal.org/ — FPC 3.2.2 | released compiler 3.2.2 | LGPL-2.1-or-later with the FPC static-linking exception |

The binary is distributed under the **GNU General Public License, version 2 or later**, which every work
in the table permits. TurboPower Internet Professional (`TurboPowerIPro`), whose components Lazarus also
installs, is MPL-1.1 only and cannot be combined with the GPL works above, so the delivered host leaves it
out. A user can add it, like any other package, on the Designer Packages page: that builds a host on the
user's own machine, which TyFPCode does not distribute.

## Bundled material inside a linked work

TyControls carries its own `THIRD-PARTY-NOTICES.md` for the Lucide icon font embedded in
`source/tyControls.Icons.Lucide.pas`, licensed ISC with an MIT subset. That unit is optional by
construction and `0.1.0.x` never names it: no source file under `ide/` or `src/` mentions
`Lucide`, so the font is not linked into `build/Release/bin/tyfpcode.exe` and its notice is not
triggered by this release. A later milestone that uses the icon set must carry TyControls'
notice file forward.

## Combined-work conclusion

`build/Release/bin/tyfpcode.exe` is a single statically linked executable that combines TyFPCode's own
source with all of the works listed above, and TyFPCode distributes that executable under the
GNU General Public License, **version 2 or later**. Each linked work permits this, and since
CD-1 most of them permit it twice over — once through their linking exception and once through
the ordinary licence path, which the "or later" opens:

| Work | Base licence | Ordinary path | Exception path |
| --- | --- | --- | --- |
| TyControls, BGRABitmap | LGPL-3 | LGPL-3 → GPL-3 | linking exception |
| FPC RTL | LGPL-2.1 | §3 → GPL-2-or-later | static linking exception |
| Lazarus LCL and supporting packages | LGPL-2 | §3 → GPL-2-or-later | modified LGPL |
| ATSynEdit, ATFlatControls | MPL-2.0 or LGPL | MPL §3.3 Secondary License | — |
| EncConv | see open question 2 | as LazUtils, above | as LazUtils, above |

Under the previous version-2-only wording, the two LGPL-3 works had **only** the exception path;
a change upstream that narrowed or removed that clause would have broken this conclusion outright.
The modified-LGPL
works — TyControls, BGRABitmap, the FPC RTL, and the Lazarus LCL and its supporting packages —
each carry the linking exception that lets an independent module link the library and lets the
resulting executable be distributed under terms of the distributor's choice, provided the
library's own terms are met for the library itself; TyFPCode's units are independent modules in
that sense, being neither derived from nor based on those libraries. The dual-licensed works —
ATSynEdit and ATFlatControls — are taken under their MPL-2.0 arm, and no file in either project
carries the "Incompatible With Secondary Licenses" notice, so MPL-2.0 section 3.3 permits the
combination to be distributed under a Secondary License, which the MPL defines to include the
GNU General Public License, version 2 or later. TyFPCode modifies none of these libraries, so no
library-side reciprocal obligation is triggered; anyone redistributing the binary must convey
this file and the licence texts it points at, and remains able to obtain the corresponding
library sources from the pinned upstream revisions named above.

## Open questions

These are recorded rather than resolved, and belong to the licensing escalation already raised
as SCR-3 in [`docs/status/spec-change-requests.md`](docs/status/spec-change-requests.md). The
specification states neither TyControls' nor ATSynEdit's licence anywhere, so this file is the
first place either is written down for the project.

1. **ATSynEdit and ATFlatControls name no LGPL version.** Both say "MPL 2.0 or LGPL" with no
   version number. The conclusion above does not depend on resolving this, because it takes the
   MPL-2.0 arm, but the LGPL arm cannot be evaluated until the version is known.
2. **EncConv states its licence only as "same as for Lazarus".** Lazarus is not one licence:
   `<lazarus>/COPYING.txt` describes a tree in which the IDE is GPLv2, the LCL is modified LGPL,
   and `components/synedit` is MPL. EncConv is simplified `LConvEncoding` code, which lives in
   LazUtils under the modified LGPL, so that is the reading this file uses — but the upstream
   text does not say so.
3. **BGRABitmap's `COPYING.LGPL.txt` is the LGPL-3.0 text**, while the FPC and Lazarus trees ship
   LGPL-2. Its `COPYING.modifiedLGPL.txt` grants the linking exception "under the GNU Lesser
   General Public License (see the file COPYING.LGPL)", and that file is version 3. BGRABitmap is
   internally consistent and this is **not an error**; it is recorded because a consumer relying on
   the plain LGPL arm rather than the exception needs to know the base version.

   **TyControls carried the same incoherence and it is now fixed.** This project's audit found that
   its `COPYING.LGPL.txt` was the LGPL-3 text while its README claimed the FPC/LCL family; the
   maintainers traced it to a wholesale copy of BGRABitmap's licence files and corrected it in
   `2c7d835`. The revision pinned above is past that fix, so TyControls' base licence in the
   delivered binary is **LGPL-2.1 or, at your option, any later version**, stated explicitly rather
   than by indirection.

   **CD-1 makes none of this load-bearing for us.** Since TyFPCode's grant is GPLv2-or-later, both
   base versions are reachable by two paths.
