# Welcome as a page, and the web and data formats — acceptance record

**Version:** `0.9.394.0`. **Branch:** `feature/0.9-welcome-and-formats`.
**Plan:** [`2026-11-06-tyfpcode-welcome-and-formats.md`](../plans/2026-11-06-tyfpcode-welcome-and-formats.md).
**Design:** [`2026-11-06-tyfpcode-workbench-shell-design.md`](../specs/2026-11-06-tyfpcode-workbench-shell-design.md), the Welcome
paragraph and "Syntax colour", as the customer amended them on 2026-11-06.
**Gate:** `tools/gate.ps1` passed at git `985ebee`, 0.9.394.0, 3095 tests, 0 errors, 0 failures.
**Window check:** passed by the customer on 2026-11-08. **Accepted** 2026-11-08.

## What the work promised, and what it delivered

| Plan task | Outcome |
| --- | --- |
| 1. CSS | One lexer for `.css` and TyControls' `.tycss`: selectors, properties, `--tokens`, at-rules, numbers with units, comments across lines. |
| 2. JavaScript and TypeScript | Keywords, strings, templates across lines, comments; a `/` is a regex only where a value cannot stand. TypeScript adds its own keywords. |
| 3. HTML | Tags, attributes, values, entities and comments; `<style>` and `<script>` are coloured as CSS and JavaScript, and a closing tag ends them even inside a string, as browsers do. |
| 4. YAML and SQL | YAML keys, anchors, tags and block scalars across lines; SQL keywords in any case, doubled quotes, quoted names, parameters, comments across lines. |
| 5. C/C++, diff, `Makefile.fpc`, TOML | C and C++ with preprocessor lines that continue after `\`; diff and patch lines coloured as added and removed with two new theme colours; `Makefile.fpc` and `.toml` coloured as INI. |
| 6. The page producer | `src/app` turns the Start Center's facts into HTML, one string per section; every piece of text it did not write is escaped, and links carry an index, never a path. |
| 7. Welcome drawn by HTML labels | Five `TTyHtmlLabel`s replace the cards: a header, then Start and Recent on the left and Toolchain and Shortcuts on the right, at most 960 px wide and centred, one column below 640 px. Status words take the theme's colours and change with the theme. Links act on the poll tick. |
| 8. Acceptance | This record. |

## Review

A fresh reviewer read the whole branch and answered "with fixes": no critical finding, and the lexers'
tiling, termination and state guarantees and all five Review Focus items held. Three findings were fixed,
each with a test seen failing first:

- Welcome's columns took their height from sections measured at the old width, and nothing laid the page
  out again when a section re-wrapped, so a section could be cut off after a resize.
- Inside a diff hunk, a removed line starting with `--` (a SQL comment, a YAML `---`) or an added one
  starting with `++` was coloured as a file header; the lexer now counts the hunk's lines.
- An HTML attribute value that spans lines left the tag open into the next line.

The minor findings are deferred and listed in the final report.

## Found in the window check

Each fixed with a test seen failing first:

- Welcome's scroll box, content panel and columns drew the theme's panel frame, which the labels partly
  covered, so broken lines showed around the page. They now take a `plain` class with no frame or padding.
  An `.lfm` edit alone did not recompile its unit; `CLAUDE.md` now says so.
- The Build and Run toast never went away: it was drawn only when posted, so its timeout never ran, and its
  list took no clicks. The Command Center did not take focus, ignored Escape from the form and a second
  click on its button, and stayed open when focus left it. Both are fixed.
- The customer then asked for the toast to be a real one: it is now a `TTyNotification` card in the
  bottom right corner with its own close button and countdown. The bell, the notification list and the
  operation center stay with phase 4. TyControls request R8 asks for cards placed in a window's corner
  rather than the screen's.

## Window check

Passed by the customer on 2026-11-08:

- [x] Welcome in the dark and the light theme: header, Start, Recent, Toolchain and Shortcuts, no boxes
  around the columns, and the status words recolour when the theme changes.
- [x] Welcome wide (two columns) and narrow (one column), resized both ways: nothing is cut off, and the
  page scrolls when it is taller than the editor area.
- [x] Open File..., New from Template... and a recent file open from Welcome; a recent file in a folder
  whose name holds `&` shows that name and opens.
- [x] Colour in a `.tycss`, an `.html` with `<style>` and `<script>`, a `.ts`, a `.yml`, a `.sql`, a `.h`,
  a `.patch` and `Makefile.fpc`.
