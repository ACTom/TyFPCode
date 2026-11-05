# Customer decisions

Decisions the customer made that are not spec changes, and that outlive the milestone in which
they were taken. Spec changes live in [`spec-change-requests.md`](spec-change-requests.md);
per-milestone rulings live in the milestone's own progress record. This file exists because those
two homes leave cross-cutting decisions — licensing, dependency policy — with nowhere to be found
later.

Each entry records what was decided, when, what it replaces, and what it obliges.

---

## CD-1 — TyFPCode is licensed GPLv2 **or later**

**Decided 2026-08-25.** Replaces the previous "version 2" wording in `NOTICE.md` and `README.md`.

**Why it was raised.** Two of the five linked dependencies — TyControls and BGRABitmap — ship
`COPYING.LGPL.txt` at **LGPL version 3**, while FPC's RTL is LGPL-2.1 and the Lazarus LCL is
LGPL-2. Under a GPLv2-**only** grant, LGPL-3 code cannot be combined through the ordinary licence
path at all: LGPL-3 converts to GPL-3, and GPL-3 is incompatible with GPL-2-only.

The `0.1.0.x` combined-work conclusion in `NOTICE.md` survives that only because every
modified-LGPL work carries a **static linking exception** whose text says the resulting executable
may be distributed "under terms of your choice". That single clause was carrying the entire
conclusion for two dependencies.

**What the decision buys.** Under GPLv2-or-later every dependency is reachable by **two**
independent paths rather than one:

| Work | Base | Ordinary path to our grant | Exception path |
| --- | --- | --- | --- |
| TyControls | LGPL-3 | LGPL-3 → GPL-3 | linking exception |
| BGRABitmap | LGPL-3 | LGPL-3 → GPL-3 | linking exception |
| FPC RTL | LGPL-2.1 | §3 → GPL-2-or-later | static linking exception |
| Lazarus LCL | LGPL-2 | §3 → GPL-2-or-later | modified LGPL |
| ATSynEdit, ATFlatControls | MPL-2.0 or LGPL | MPL §3.3 Secondary License includes GPL 2.0+ | — |

A dependency that later drops or narrows its linking exception no longer breaks the conclusion.

**Cost, accepted knowingly.** A recipient may take the combination under GPLv3, whose patent and
anti-tivoization terms are stronger than GPLv2's. That is a policy consequence, not an oversight.

**Known weakness, not addressed.** The Pascal sources carry **no per-file licence headers**,
because `CLAUDE.md`'s house style forbids comments in Pascal sources. The grant therefore lives
only in `LICENSE`, `NOTICE.md` and `README.md`. A single file copied out of the repository carries
no notice with it. Standard practice would add a header to every unit; doing so would break the
zero-comments convention across every file in `src/` and `ide/`. Recorded here rather than
resolved — it is a real if minor weakness and the next person to consider per-file headers should
know it was seen and left.

**This is not a legal opinion.** G0-G still requires a named qualified reviewer's sign-off, which
remains unperformed.

---

## CD-2 — dependencies are forked before they are modified

**Decided 2026-08-25.** Establishes what happens when TyFPCode needs a change in an upstream
library.

**The policy.** Fork first, under the customer's own account — for ATSynEdit, that is
`https://github.com/ACTom/ATSynEdit`. Contributing the change back upstream is a separate,
later decision. **Upstream's willingness to accept a change never gates TyFPCode's development.**

**What this replaces.** `CLAUDE.md` said the developer-local dependency checkouts "are read-only
inputs — never modify them", with no provision for a case where a change is genuinely required.
That rule still holds for *unforked* upstreams; a fork we maintain is a different kind of input
and is modified deliberately, through its own repository, never in place.

**What it obliges, and this is the part that is easy to miss.** `NOTICE.md` currently states:

> TyFPCode modifies none of these libraries, so no library-side reciprocal obligation is
> triggered

**Shipping a modified library makes that sentence false**, and triggers obligations we do not have
today:

- **ATSynEdit / ATFlatControls under the MPL-2.0 arm** — §3.1 requires the modified source to be
  available under MPL-2.0 and §3.2 requires the licence notices retained. In practice: the fork
  must be published, which the customer has already accepted.
- **Under the LGPL arm instead** — the modified library source must be conveyed.
- **TyControls and BGRABitmap (LGPL-3 + exception)** — modified library source under LGPL-3.

**One clause that must not be lost by accident.** The modified-LGPL exception text says:

> If you modify this library, you may extend this exception to your version of the library, but
> you are not obligated to do so.

A fork therefore **loses the linking exception unless the fork deliberately keeps it**. Since
CD-1's second path for TyControls and BGRABitmap is exactly that exception, a fork of either that
silently drops it would remove one of the two paths. Any fork of a modified-LGPL work must carry
`COPYING.modifiedLGPL.txt` forward unchanged.

**Mechanical consequences in this repository, to be applied when the first fork happens.**

1. `.gitmodules` and the submodule pin under `deps/` — the `url` and `revision` move to the fork.
2. `NOTICE.md` — the upstream row gains the fork's URL, and the "modifies none of these
   libraries" sentence must be rewritten for the works that are forked.
3. `CLAUDE.md` — the read-only-inputs rule gains the fork exception.
4. `tools/smoke-0.1.1.ps1`'s licensing assertion counts five locked works; a fork replaces an
   entry rather than adding one, so the count is unchanged, but the assertion should be re-read
   when it happens.

**No fork exists yet.** `0.1.1.x` modified no dependency, and `NOTICE.md`'s sentence is still
true as written.

---

## CD-3 — SCR-2, SCR-4 and SCR-5 approved

**Decided 2026-08-25.** See [`spec-change-requests.md`](spec-change-requests.md) for the text of
each and the commit that applied it. With SCR-1 and SCR-3 applied on 2026-08-24, all five requests
from the 2026-08-23 review are now discharged.
