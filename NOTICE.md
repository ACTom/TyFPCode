# Third-party notices

This file is the `0.1.0.x` portion of the notice obligation in section 35.10 of the
[product design specification](docs/superpowers/specs/2026-08-21-tyfpcode-product-design.md).
It lists every separately licensed work that is linked into the delivered binary
`build/bin/tyfpcode.exe`, together with its upstream, the revision this milestone pins, the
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

## Works linked into `build/bin/tyfpcode.exe`

The five pinned dependencies are declared in [`config/dependencies.lock.json`](config/dependencies.lock.json)
and resolved by `tools/bootstrap-dependencies.ps1`, which verifies each revision. A developer
may point a dependency at a local checkout through the ignored `config/dependencies.local.json`;
the revision is verified either way, so the revisions below describe the delivered binary
regardless of where the sources were read from.

| Work | Upstream | Pinned revision | Declared licence | Licence text |
| --- | --- | --- | --- | --- |
| TyControls | https://github.com/ACTom/TyControls.git | `be8996230989b2e37bfcb1522ccd8b7ac8bcb745` | Modified LGPL — **LGPL-3** with the static-linking exception **at this revision**; see open question 3 | `COPYING.modifiedLGPL.txt` and `COPYING.LGPL.txt` at the repository root; stated in `README.en.md` |
| ATSynEdit | https://github.com/Alexey-T/ATSynEdit.git | `f7d0a98f1c21dbb06b132171cf760db9995028f1` | MPL-2.0 or LGPL, at the recipient's choice | `license.txt` at the repository root; repeated in the header of each unit |
| BGRABitmap | https://github.com/bgrabitmap/bgrabitmap.git | `44a65262e214feb89605d4bb555771f1a3f2df29` | Modified LGPL — **LGPL-3** with the static-linking exception; see open question 3 | `COPYING.modifiedLGPL.txt` and `COPYING.LGPL.txt` at the repository root; `<License>` in `bgrabitmap/bgrabitmappack.lpk` |
| EncConv | https://github.com/Alexey-T/EncConv.git | `8caaa6b9838b2587d1d0a007dbc4a728a1306a72` | "same as for Lazarus" — see the open question below | `readme.txt` at the repository root |
| ATFlatControls | https://github.com/Alexey-T/ATFlatControls.git | `a11815006f884f20625ba3aacedf18ef1f72ecf7` | MPL-2.0 or LGPL, at the recipient's choice | `license.txt` at the repository root |
| Free Pascal RTL, FCL and packages | https://www.freepascal.org/ — FPC 3.2.2, x86_64-win64 | released compiler 3.2.2, installed at `C:\lazarus\fpc\3.2.2` | LGPL-2.1-or-later with the FPC static-linking exception | `source/rtl/COPYING.FPC` and `source/rtl/COPYING.txt` in the FPC source tree |
| Lazarus LCL, LCLBase, LazUtils and `freetypelaz` | https://gitlab.com/freepascal.org/lazarus/lazarus — Lazarus 4.4 | released IDE 4.4, installed at `C:\lazarus` | Modified LGPL — LGPL-2-or-later with the linking exception, per `<lazarus>/COPYING.txt`. `freetypelaz` declares "Modified LGPL-2 or FreeType License" | `COPYING.modifiedLGPL.txt`, `COPYING.LGPL.txt` and `COPYING.txt` at the Lazarus installation root |

The package closure that produces this list is checkable from the project files rather than
asserted: `app/tyfpcode.lpi` requires `atsynedit_package`, `tycontrols` and `LCL`;
`atsynedit_package.lpk` requires `BGRABitmapPack`, `encconv_package`, `atflatcontrols_package`,
`LCL` and `FCL`; `tycontrols.lpk` requires `BGRABitmapPack` and `LCL`; `bgrabitmappack.lpk`
requires `LCL` and `FCL`; and `lclbase.lpk` requires `freetypelaz` and `chm`. The Lazarus IDE
itself, which is GPLv2, is not linked — only the LCL and its supporting packages are.

## Bundled material inside a linked work

TyControls carries its own `THIRD-PARTY-NOTICES.md` for the Lucide icon font embedded in
`source/tyControls.Icons.Lucide.pas`, licensed ISC with an MIT subset. That unit is optional by
construction and `0.1.0.x` never names it: no source file under `app/` or `src/` mentions
`Lucide`, so the font is not linked into `build/bin/tyfpcode.exe` and its notice is not
triggered by this release. A later milestone that uses the icon set must carry TyControls'
notice file forward.

## Combined-work conclusion

`build/bin/tyfpcode.exe` is a single statically linked executable that combines TyFPCode's own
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
3. **~~TyControls'~~ and BGRABitmap's `COPYING.LGPL.txt` are the LGPL-3.0 text**, while the FPC
   and Lazarus trees ship LGPL-2. Found by reading all four files: each
   `COPYING.modifiedLGPL.txt` grants the linking exception "under the GNU Lesser General Public
   License (see the file COPYING.LGPL)", and in these two projects that file was version 3 — the
   exception text itself word-for-word identical to the Lazarus one, which is paired with
   version 2.

   **TyControls: fixed upstream, but after the revision this binary links.** Raised with the
   TyControls maintainers on 2026-08-25; they traced the version-3 text to a wholesale copy of
   BGRABitmap's licence files and corrected it in `2c7d835` on `main`. TyControls' base licence is
   now **LGPL-2.1 or, at your option, any later version**, with the linking exception, and
   `COPYING.modifiedLGPL.txt` states the version explicitly instead of relying on the
   "see the file COPYING.LGPL" indirection.

   **This manifest still describes `be8996230989b2e37bfcb1522ccd8b7ac8bcb745`**, which is three
   commits behind that fix, so the LGPL-3 text is what the delivered binary's TyControls actually
   carries. The row above says so. Picking up the correction means bumping the pin, which changes
   the dependency fingerprint and needs its own gate run; it is recommended for the next increment
   rather than back-fitted here. The published `v3.0.0-Beta` tag also still carries the old text —
   the maintainers took the fix onto `main` only.

   **BGRABitmap is genuinely LGPL-3** and is not an error: its own licence files are internally
   consistent. It stays as recorded.

   **CD-1 makes none of this load-bearing for us.** Since TyFPCode's grant is GPLv2-or-later, both
   base versions are reachable by two paths. The incoherence mattered, and was worth fixing, for
   the projects' other users — a GPLv2-only consumer relying on the plain LGPL arm could not use
   TyControls at all.
