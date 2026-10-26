# Archive

The per-milestone record of `0.1.0` through `0.9.388`: 412 plans, 412 status records and
411 acceptance records. It is kept because it is the only history those milestones have.

**Read the two warnings below before you trust anything in here.**

## Commit citations before the takeover do not resolve

The project changed hands on 2026-10-26, and what arrived was the working tree only. The
git history for the 406 milestones from `0.1.5` to `0.9.388` is not in this repository;
the whole inherited tree is a single commit, `93f9a63`.

Every record in here that names a commit — `0.9.388-progress.md` opens with "cut from
`main` at `7f91d7c7`" — points into a history that does not exist here. The records are
preserved as written and are **not** rewritten: their text is the record of what was
decided, and editing it to look resolvable would be worse than leaving it broken.

## `acceptance/1.0.0.md` is a retracted release

A `1.0.0` was declared on 2026-09-15 and withdrawn the same day on customer order,
because `1.0` means stable and usable and the product was not there. Its banner says so,
but the file sorts first in `acceptance/` and a reader skimming the directory meets the
claim before the retraction.

Every one of the 387 patch increments after it happened **after** that retraction. 108 of
the 411 status records state that production code was untouched in that row, and the last
thirty-odd add terminal-link assertions while `src/term/tyfpcode.term.links.pas` stays
byte-identical. Read the tail of this archive as a record of what was spent, not of what
was built.

## What replaced it

| Instead of | Read |
| --- | --- |
| the latest `status/*-progress.md` | [`../status/current.md`](../status/current.md) |
| `plans/*-versioned-delivery-roadmap.md` | the release ladder in [`../superpowers/specs/2026-10-27-tyfpcode-takeover-restructure-design.md`](../superpowers/specs/2026-10-27-tyfpcode-takeover-restructure-design.md) |
| a plan and an acceptance record per version | one of each per **stage** |

The convention that produced this directory — a plan, a progress record and an acceptance
record for every patch increment — is retired. SCR-6 now forbids a `Patch` increment that
changes no product code, which is the rule that would have made the shape of the final
month visible while it was happening.
