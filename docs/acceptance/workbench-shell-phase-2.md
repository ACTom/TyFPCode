# Workbench shell, phase 2 — acceptance record

**Version:** `0.9.393.0`. **Branch:** `feature/0.9-editor-area`.
**Plan:** [`2026-11-06-tyfpcode-workbench-shell-phase-2.md`](../plans/2026-11-06-tyfpcode-workbench-shell-phase-2.md).
**Design:** [`2026-11-06-tyfpcode-workbench-shell-design.md`](../specs/2026-11-06-tyfpcode-workbench-shell-design.md), "Editor area", with the
customer's amendment to "Syntax colour".
**Gate:** `tools/gate.ps1` passed at git `a6ad1d8`, 0.9.393.0, 3051 tests, 0 errors, 0 failures.
**Window check:** passed by the customer on 2026-11-06. **Accepted** 2026-11-06.

## What the phase promised, and what it delivered

| Plan task | Outcome |
| --- | --- |
| 1. Line lexer framework and Pascal | `src/core` holds one line lexer per format, chosen by extension; a line carries an integer state, and tokens tile it exactly. The Pascal lexer handles the three comment forms across lines, directives, strings, `#` characters and numbers in every base. |
| 2. Colour in the editors | The three editors colour through one adapter per editor, which caches each line's start state and recolours from the edited line down. Colours are theme tokens (`--code-*`), so View › Theme recolours code too. A mutation that emptied the change handler turned `EditingAnOpeningBraceRecolorsTheLinesBelow` red. |
| 3. Lazarus formats | LFM, XML (`.lpi`, `.lpk`, `.lpg`, `.lps` and the usual XML extensions), INI and gettext `.po`. |
| 4. Common formats | JSON, Markdown, shell, batch and PowerShell. |
| 5. Editor tab model | A pure model in `src/app`: Welcome, Code and Module tabs, preview tabs, close, close others, close to the right, the unsaved mark. A navigation opens a preview; opening from the user's own action opens a pinned tab. |
| 6. The tab strip | One `TTyTabSet` replaces the page control; it follows the controller's Documents on every refresh. Context menu, Ctrl+F4, Ctrl+Tab and Ctrl+Shift+Tab. Closing a tab whose Document is unsaved asks first, and Cancel keeps both. |
| 7. Welcome as a tab | A designer-authored frame with Start, Recent and Toolchain cards replaces the text Start Center. It closes when a file opens and returns when the last tab closes, and from View › Welcome. |
| 8. The Module switcher | A unit with a sibling form opens as one Module tab; a Code | LFM switch and F12 move between them. Closing the Module asks about both files. |
| 9. Breadcrumb and editor toolbar | Folder, file and the enclosing outline items, clickable; a Split Editor button that adds a view, up to three. |
| 10. Acceptance | This record. |

## Measurements

- Window creation, median of seven runs of the shell suite's set-up: `main` 0.647 s, this branch
  0.679 s, +5 %.
- A 10,000-line unit: open and first poll 172 ms, against 140 ms for the same text as `.txt`.
- Colouring every line of that unit: 235 ms, about 23 µs a line.

## Found while doing it

- **F137, open.** Tests share state through the test program's own data directory: a new form restores
  the previous test's session, so the active Document is not always the one the test just opened. The
  developer's real IDE data is not touched. Tests that depend on the active Document now activate it.
- **F138, fixed, confirmed by the customer.** Opening a file whose folder restores a session used to make the
  session's remembered file active instead of the one just opened. The opened file now stays active.

## Review

A fresh reviewer read the whole branch and answered "no" until fixed. Nine findings were fixed, each with
a test seen failing first:

- A Recent link was freed, and the Open File link hidden, inside its own click; both now run on the poll
  tick.
- A second definition jump left the first preview's Document open, so it came back as a pinned tab; the
  displaced preview now closes, and opening a previewed file pins it.
- With Welcome showing, opening or navigating to the active Document left Welcome on top.
- Split code views were shown and hidden again on every poll under Welcome.
- The reason a Document opened was kept from the last jump, so File › Open after a jump opened a preview.
- Pascal comments did not nest; FPC nests `{ }` and `(* *)` in the FPC and ObjFPC modes, and the lexer
  now does too, unless a `{$mode}` directive names Delphi or TP.
- Split Editor did nothing past the third view without saying so; it is now disabled there, with a hint
  that says why.
- View › Welcome closed Welcome when it was active; it now opens or activates it.
- A stray TAB in F137's path.

The finding that the "Syntax colour" amendment needed an SCR was ruled out: the amended text is this
design, and the product spec asks only for an in-process Pascal lexer. The minor findings are deferred and
listed in the final report.

## Window check

Passed by the customer on 2026-11-06:

- [x] Opening files gives tabs; a definition jump opens a preview tab (italic) that the next jump replaces,
  and editing it pins it.
- [x] Closing an unsaved tab asks; Cancel keeps it. Close Others and Close to the Right from the tab menu.
- [x] Welcome at launch; it closes when a file opens and comes back when the last tab closes.
- [x] A unit with a form opens as one tab; Code | LFM and F12 switch, and an edit in the LFM survives.
- [x] Colour in Pascal, LFM, `.lpi`, JSON and Markdown, in the dark and the light theme.
- [x] The breadcrumb follows the caret and jumps on click; Split Editor adds a view, and is disabled at
  three.
- [x] After clicking a tab, typing goes into the editor; Ctrl+Tab moves between tabs from inside the editor.
- [x] Clicking a Recent entry on Welcome other than the first opens it without an error.

The customer also confirmed F138 and Ctrl+Shift+J for the panel, which leaves Ctrl+J to completion.
