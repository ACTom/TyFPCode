# Welcome as a page, and the web and data formats — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or
> superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for
> tracking.

**Goal:** Welcome becomes an HTML page drawn by `TTyHtmlLabel`s, laid out like VS Code's, instead of cards of
labels and a text dump; and CSS (with `.tycss`), JavaScript, TypeScript, HTML, YAML, SQL, C and C++, diff and
patch, `Makefile.fpc` and TOML are coloured.

**Architecture:** A pure producer in `src/app` turns the Start Center model's facts into one HTML string per
Welcome section; the Welcome frame shows each in a `TTyHtmlLabel` and turns `tyfpcode:` links into actions on
the poll tick. When the HTML tab kind gets a real viewer, the producer feeds it and the frame's columns go.
The new formats are line lexers in `src/core` on the phase 2 framework; HTML hands the inside of `<style>` and
`<script>` to the CSS and JavaScript lexers and carries their state in its own.

**Tech Stack:** FPC 3.2.2, Lazarus 4.4, LCL, TyControls (`TTyHtmlLabel`), ATSynEdit, FPCUnit.

**Spec:** [`2026-11-06-tyfpcode-workbench-shell-design.md`](../specs/2026-11-06-tyfpcode-workbench-shell-design.md):
the Welcome row and the paragraph "Welcome is an HTML page" under "Editor area", and "Syntax colour" under
"Look", both amended by the customer on 2026-11-06. Phase 2's record:
[`workbench-shell-phase-2.md`](../acceptance/workbench-shell-phase-2.md).

## Global Constraints

- Everything in `CLAUDE.md`: `src/core` names only `src/core`; `src/app` has no LCL; the Welcome frame stays
  designer-authored with a real `.lfm`; new user-visible strings are `resourcestring`; enums are appended.
- Never free a control or hide its parent from inside its own event: a Welcome link sets a pending action
  that the poll tick runs, as phase 2's fix does now.
- `TTyHtmlLabel` renders `<b> <i> <u> <s>`, `<font color=#rrggbb size=N>`, `<a href>`, `<br>` and the entities
  `&lt; &gt; &amp; &quot; &nbsp;` only. The producer emits nothing else, and escapes every piece of text it did
  not write itself.
- Welcome's colours come from the theme: `--welcome-muted`, `--welcome-ready`, `--welcome-warning`,
  `--welcome-error`, as `#RRGGBB` in both theme files. Links take the theme accent from `TTyHtmlLabel` itself.
- Every lexer's tokens tile the line exactly; state `0` is the start of a file.
- Nothing in `deps/` changes. Commits single-line, no trailers, `git diff --check` first; the gate and the
  customer's window check before merge to `main` with `--no-ff`.
- Branch `feature/0.9-welcome-and-formats`; `Patch` advances once, in Task 8.

## Review Focus

1. **A recent file whose path holds `&`, `<`, `>` or `"`** shows literally on Welcome, and its link opens that
   exact file. Pinned in Tasks 6 and 7.
2. **`</script>` or `</style>` on the same line as code**, and a JavaScript string containing `</div>`: HTML
   takes back over exactly at the closing tag, and markup inside a script string stays script. Pinned in
   Task 3.
3. **A comment or template that spans lines inside an embedded `<style>` or `<script>`** colours every line
   it covers and leaves the HTML state intact after it. Pinned in Task 3.
4. **Division and regular expressions in JavaScript**: `a / b / c` is division and `x = /a+b/g` is one
   string-coloured regex. Pinned in Task 2.
5. **Switching the theme while Welcome shows** recolours the page's status words. Pinned in Task 7.

---

### Task 1: CSS, `.tycss` among it

**Files:**
- Create: `src/core/tyfpcode.core.lexcss.pas` (add to `packages/tyfpcode_core.lpk` in the IDE)
- Test: `tests/unit/test_lexweb.pas`, registered in `tests/tyfpcode.tests.lpr` and `.lpi`

**Interfaces:**
- Consumes: phase 2's `TTyLineLexer`, `RegisterLineLexer`, `LineLexerForFile`, `TTyTokenBuilder`, and
  `AssertTiles`, `KindAt`, `TokenText` from `tests/unit/test_lexer.pas`.
- Produces: `TTyCssLexer` (`Name = 'CSS'`), registered for `.css .tycss`. Its states stay below `2^20`
  (Task 3 packs them).

Selectors are `tkTag` (elements, `.class`, `#id`, `:pseudo`, TyControls' `TyPanel:disabled`); inside a block,
a property name is `tkKey`, `--name` anywhere is `tkVariable`, `@media`-style at-rules and `!important` are
`tkKeyword`, numbers with their unit or `%` and `#rgb`/`#rrggbb` colours are `tkNumber`, quoted strings are
`tkString`, `/* … */` is `tkComment` across lines. Whether the line starts inside a block, a value or a comment
is the state.

- [ ] **Step 1: Write the failing tests** (`TWebLexerTests`)
  - `CssAndTycssShareTheLexer`: `LineLexerForFile('a.tycss').Name = 'CSS'`, and `a.CSS` too.
  - `ASelectorLineAndADeclarationLine`: `a.b:hover {` has `tkTag` at 1; then `  color: #fff; --x: 1px;` with
    the first line's state has `tkKey` at 3, `tkNumber` at 10, `tkVariable` at 16, `tkNumber` at 21.
  - `TycssFunctionsNameVariables`: after `:root {`, in `  --surface-hover: lighten(--surface, 8%);`,
    characters 3 and 28 are `tkVariable` and `8%` is `tkNumber`.
  - `ACssCommentCarriesOverLines`: `/* a` then `b */ p {`; the second line is comment to character 4, then
    `tkTag`.
  - `AtRulesAndImportant`: `@media (max-width: 600px) {` starts with `tkKeyword`; `color: red !important;`
    inside a block has `!important` as `tkKeyword`.
- [ ] **Step 2: Run; the unit is missing.** `lazbuild --bm=Debug tests/tyfpcode.tests.lpi`, then
  `build\Debug\bin\tyfpcode.tests.exe --suite=TWebLexerTests --format=plain`.
- [ ] **Step 3: Implement.** One pass over the characters, as phase 2's lexers.
- [ ] **Step 4: Run the suite; green.**
- [ ] **Step 5: Commit** `feat: colour css and tycss`

---

### Task 2: JavaScript and TypeScript

**Files:**
- Create: `src/core/tyfpcode.core.lexjs.pas`
- Test: `tests/unit/test_lexweb.pas`

**Interfaces:**
- Produces: `TTyJavaScriptLexer` (`Name = 'JavaScript'`) for `.js .mjs .cjs`, and the same class with
  TypeScript's extra keywords (`Name = 'TypeScript'`) for `.ts .mts .cts`; a constructor flag chooses.
  States below `2^20`.

Keywords are ECMAScript's reserved words plus `let static async await yield of get set`; TypeScript adds
`interface type enum implements declare readonly namespace abstract private public protected keyof as
satisfies`. `'…'` and `"…"` end at the line end if open; `` `…` `` spans lines and is `tkString` throughout,
`${…}` included. `//` and `/* … */` are comments. A `/` starts a regular expression (`tkString`, flags
included) when nothing significant precedes it on the line, or the previous token is one of
`( , = : [ ! & | ? { } ; + - * % < > ~ ^` or the keyword `return typeof case do else in of new delete void
throw yield await`; otherwise it is division.

- [ ] **Step 1: Write the failing tests**
  - `TheScriptFormatsHaveTheirLexers`: `.js .mjs .cjs` give `JavaScript`; `.ts .mts .cts` give `TypeScript`;
    `interface` is `tkKeyword` in TypeScript and `tkIdentifier` in JavaScript.
  - `DivisionIsNotARegex`: `a / b / c` has `tkSymbol` at 3 and 7.
  - `ARegexIsOneString`: `x = /a+b/g;` has one `tkString` token, characters 5 to 10.
  - `ATemplateLiteralCarriesOverLines`: `` s = `a ${b} `` then `` c` + 1 ``; the second line is `tkString` to
    character 2, then code, with state `0` after it.
  - `ABlockCommentCarriesOverLines`.
- [ ] **Step 2: Run; they fail.**
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run the suite; green.**
- [ ] **Step 5: Commit** `feat: colour javascript and typescript`

---

### Task 3: HTML with the CSS and JavaScript it holds

**Files:**
- Create: `src/core/tyfpcode.core.lexhtml.pas`
- Modify: `src/core/tyfpcode.core.lexer.pas` (one builder method)
- Test: `tests/unit/test_lexweb.pas`

**Interfaces:**
- Consumes: Task 1's `TTyCssLexer`, Task 2's `TTyJavaScriptLexer`, found with `LineLexerForFile('x.css')` and
  `LineLexerForFile('x.js')`.
- Produces in `tyfpcode.core.lexer`:
  `procedure TTyTokenBuilder.AddLexed(ALexer: TTyLineLexer; const ALine: UnicodeString; AFrom, ALength,
  AStateIn: Integer; out AStateOut: Integer);` — tokenizes characters `AFrom .. AFrom + ALength - 1` of
  `ALine` with `ALexer` and adds its tokens shifted to their place in the line.
- Produces: `TTyHtmlLexer` (`Name = 'HTML'`) for `.html .htm .xhtml`.

Tags and their names are `tkTag`, attribute names `tkAttribute`, attribute values `tkString`, `&name;` and
`&#…;` entities `tkVariable`, `<!DOCTYPE …>` `tkDirective`, `<!-- … -->` a comment across lines. After the `>`
of an opening `<style …>` the line goes to the CSS lexer, and after `<script …>` to the JavaScript lexer,
until a case-insensitive `</style` or `</script` (that search comes first, so a closing tag inside a script
string still ends the script, as browsers do). HTML's own state sits in bits 0–3 and the inner lexer's state
in bits 4 and up; a tag that spans lines remembers whether it is `style`, `script` or another.

- [ ] **Step 1: Write the failing tests**
  - `HtmlTagsAttributesAndEntities`: `<a href="x">T&amp;C</a>` has `tkTag` at 1, `tkAttribute` at 4,
    `tkString` at 9, `tkVariable` at 14, `tkTag` at 20.
  - `StyleContentIsCss`: `<style>p { color: red }</style> x` has `tkTag` at 8 and `tkKey` at 12, and `x` is
    `tkText`.
  - `ScriptEndsAtItsClosingTagEvenInAString` (Review Focus 2): in `<script>s = "</script>";`, character 14
    is `tkTag`; in `<script>s = "</div>";</script>`, character 14 is `tkString`.
  - `AnEmbeddedCommentCarriesOverLines` (Review Focus 3): `<style>/* a`, then `b */ p {}`, then
    `</style><p>`; line 2 is comment to character 4, and line 3 starts with `tkTag` and ends in state `0`.
  - `AnHtmlCommentCarriesOverLines`.
- [ ] **Step 2: Run; they fail.**
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run the suite; green.**
- [ ] **Step 5: Commit** `feat: colour html and the css and javascript inside it`

---

### Task 4: YAML and SQL

**Files:**
- Create: `src/core/tyfpcode.core.lexyaml.pas`, `src/core/tyfpcode.core.lexsql.pas`
- Test: `tests/unit/test_lexdata.pas`, registered in `tests/tyfpcode.tests.lpr` and `.lpi`

**Interfaces:**
- Produces: `TTyYamlLexer` (`Name = 'YAML'`) for `.yaml .yml`; `TTySqlLexer` (`Name = 'SQL'`) for `.sql`.

YAML: a key before `:` is `tkKey`; `#` to the end of the line is a comment (not inside quotes); quoted
scalars are `tkString`; `&anchor` and `*alias` are `tkVariable`; `!tag` and `!!tag` are `tkDirective`; `---`
and `...` are `tkKeyword`; numbers, `true false null ~` are `tkNumber` and `tkKeyword`; `-` before a list item
is `tkSymbol`. After `|` or `>` (with optional chomping and indent indicators) at a key indented `N`, every
following line indented more than `N`, and every blank line, is `tkString`; the state records `N`.

SQL: keywords case-insensitive — SQL-92's reserved words plus `LIMIT OFFSET RETURNING AUTOINCREMENT
IF REPLACE RETURNS BLOB TEXT INTEGER VARCHAR BOOLEAN` and the PSQL words Firebird uses
(`DECLARE VARIABLE SUSPEND EXECUTE BLOCK RETURNS DO`); `'…'` with `''` inside is `tkString`; `"…"`, `[…]` and
`` `…` `` are `tkIdentifier`; `--` comments to the line end and `/* … */` across lines; `:name`, `@name` and
`?` are `tkVariable`.

- [ ] **Step 1: Write the failing tests** (`TDataLexerTests`)
  - `YamlKeysCommentsAndAnchors`: `base: &b # note` has `tkKey` at 1, `tkVariable` at 7, `tkComment` at 10.
  - `AYamlBlockScalarCarriesOverLines`: `run: |`, `  echo a: b`, `next: 1`; line 2 is one `tkString` token,
    line 3 starts with `tkKey`.
  - `SqlKeywordsAreCaseInsensitive`: `select Name from T where id = :id` has `tkKeyword` at 1 and 13 and
    `tkVariable` at 31.
  - `ASqlStringDoublesItsQuote`: `'it''s'` is one `tkString`.
  - `ASqlBlockCommentCarriesOverLines`.
- [ ] **Step 2: Run; they fail.**
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run the suite; green.**
- [ ] **Step 5: Commit** `feat: colour yaml and sql`

---

### Task 5: C and C++, diff and patch, `Makefile.fpc` and TOML

**Files:**
- Create: `src/core/tyfpcode.core.lexc.pas`, `src/core/tyfpcode.core.lexdiff.pas`
- Modify: `src/core/tyfpcode.core.lexer.pas` (two token kinds), `src/core/tyfpcode.core.lexini.pas` (two
  extensions), `src/ui/tyfpcode.ui.highlight.pas` (their colours), `ide/themes/tyfpcode-dark.tycss` and
  `tyfpcode-light.tycss`
- Test: `tests/unit/test_lexdata.pas`, `tests/integration/test_highlight.pas`

**Interfaces:**
- Produces: `TTyTokenKind` gains `tkInserted, tkDeleted`, appended after `tkVariable`; the highlighter maps
  them to `--code-inserted` and `--code-deleted`: dark `#81B88B` and `#C74E39`, light `#587C0C` and
  `#AD0707`.
- Produces: `TTyCLexer` (`Name = 'C/C++'`) for `.c .h .cpp .hpp .cc .cxx .hh`; `TTyDiffLexer`
  (`Name = 'Diff'`) for `.diff .patch`; the INI lexer also claims `.fpc` (so `Makefile.fpc`) and `.toml`.

C/C++: C11 and C++17 keywords; a line whose first non-blank is `#` is `tkDirective` to its end and continues
on the next line after a trailing `\`; `//` and `/* … */` comments; `"…"` and `'…'` with backslash escapes;
numbers with `0x`, `.`, exponents and `u l f` suffixes. Diff: `diff …` and `index …` lines `tkKeyword`,
`---`/`+++` lines `tkHeading`, `@@ … @@` `tkDirective`, then `+` lines `tkInserted` and `-` lines `tkDeleted`;
anything else `tkText`.

- [ ] **Step 1: Write the failing tests**
  - `CPreprocessorContinuesAfterABackslash`: `#define X(a) \` then `  (a + 1)`; both lines are
    `tkDirective`, and the state after line 2 is `0`.
  - `CKeywordsStringsAndComments`: `int x = 0x1Fu; /* c` has `tkKeyword` at 1, `tkNumber` at 9,
    `tkComment` at 16, and a non-zero state.
  - `DiffLinesByTheirFirstCharacter`: `+++ b/a.pas` is `tkHeading`, `@@ -1 +1 @@` `tkDirective`, `+x`
    `tkInserted`, `-y` `tkDeleted`, ` z` `tkText`.
  - `MakefileFpcAndTomlAreIni`: `LineLexerForFile('Makefile.fpc').Name` and `'a.toml'` are `'INI'`.
  - Integration `InsertedAndDeletedLinesTakeTheirThemeColours`: a `.diff` opened in the code editor colours
    a `+` line with `ThemeTokenColor('--code-inserted')`.
- [ ] **Step 2: Run; they fail.**
- [ ] **Step 3: Implement**, and add the two tokens to both theme files beside the other `--code-*` tokens.
- [ ] **Step 4: Run the whole suite; green.**
- [ ] **Step 5: Commit** `feat: colour c, diffs, makefile.fpc and toml`

---

### Task 6: The Welcome page producer

**Files:**
- Create: `src/app/tyfpcode.app.welcomepage.pas` (add to `packages/tyfpcode_app.lpk`)
- Test: `tests/unit/test_welcomepage.pas`, registered in `.lpr` and `.lpi`

**Interfaces:**
- Consumes: `TTyCapabilityId`, `TTyCapabilityHealth`, `TTyCapabilityReport`, `CapabilityDisplayName` from
  `tyfpcode.core.capability`.
- Produces:
  ```pascal
  type
    TTyWelcomeAction = (waNone, waOpenFile, waNewFromTemplate, waOpenRecent);
    TTyWelcomePalette = record
      Muted, Ready, Warning, Error: string;   { '#RRGGBB' }
    end;
    TTyWelcomeFacts = record
      Version: string;
      RecentPaths: array of string;           { newest first }
      Capabilities: array[TTyCapabilityId] of TTyCapabilityReport;
      ToolchainDetail: string;
    end;
    TTyWelcomeSections = record
      Header, Start, Recent, Toolchain, Shortcuts: string;
    end;
  function BuildWelcomePage(const AFacts: TTyWelcomeFacts;
    const APalette: TTyWelcomePalette): TTyWelcomeSections;
  function WelcomeHtmlEscape(const AText: string): string;
  function ParseWelcomeLink(const AHref: string; out AAction: TTyWelcomeAction;
    out AIndex: Integer): Boolean;
  ```
  `TTyWelcomeAction` moves here from `tyfpcode.ui.welcomeframe`.

What each section holds, every caption a `resourcestring`:
- **Header:** `TyFPCode` at size 20, bold; under it, muted, `A Pascal-first IDE for Free Pascal and Lazarus`
  and the version.
- **Start:** a bold `Start` heading, then the links `Open File...` (`tyfpcode:open-file`) and
  `New from Template...` (`tyfpcode:new-from-template`).
- **Recent:** a bold `Recent` heading, then for each of at most ten paths a link with the file name
  (`tyfpcode:recent:<index>`) followed by its folder, muted; with no paths, muted
  `Files you open appear here.` Links carry the index, never the path.
- **Toolchain:** a bold `Toolchain` heading, the toolchain detail muted, then one line per capability: the
  status word in its colour, then `CapabilityDisplayName` and the report's reason; when the capability is not
  available and has a repair hint, the hint follows on its own line, muted. Status words: Ready (ready),
  Limited for degraded (warning), Needs setup (warning), Missing (error), Incompatible (error), Unsupported
  (muted).
- **Shortcuts:** a bold `Shortcuts` heading, then muted keys and their meaning: `Ctrl+Shift+P` Command Center,
  `Ctrl+B` Side bar, `Ctrl+Shift+J` Panel, `Ctrl+Tab` Next tab, `F12` Code and form.

`WelcomeHtmlEscape` replaces `& < > "` with their entities. `ParseWelcomeLink` accepts exactly the three
addresses above and `tyfpcode:recent:<n>` with `n >= 0`, and returns `False` for anything else.

- [ ] **Step 1: Write the failing tests** (`TWelcomePageTests`)
  - `ARecentPathIsEscapedAndLinkedByIndex` (Review Focus 1): with `D:\a&b\<x>.pas` first, `Recent` contains
    `&lt;x&gt;.pas`, `D:\a&amp;b` and `href="tyfpcode:recent:0"`, and no raw `<x>`.
  - `AtMostTenRecentFiles`: twelve paths give `tyfpcode:recent:9` and no `tyfpcode:recent:10`.
  - `NoRecentFilesSaysSo`.
  - `EachCapabilityShowsItsStatusInItsColour`: a Build report with `tchMissing` and a repair hint puts
    `<font color=` + the palette's Error + `>Missing` and the hint into `Toolchain`; a ready Run report uses
    Ready.
  - `LinksParseOnlyWhenTheyAreOurs`: `tyfpcode:recent:3` gives `waOpenRecent` and 3; `tyfpcode:open-file`
    gives `waOpenFile`; `http://x`, `tyfpcode:recent:-1` and `tyfpcode:recent:x` give `False`.
  - `TheHeaderNamesTheVersion`.
- [ ] **Step 2: Run; the unit is missing.**
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run the suite; green.**
- [ ] **Step 5: Commit** `feat: produce the welcome page as html`

---

### Task 7: Welcome drawn by HTML labels

**Files:**
- Modify: `src/ui/tyfpcode.ui.welcomeframe.pas` and `.lfm` (in the designer), `ide/tyfpcode.mainform.pas`,
  `ide/themes/tyfpcode-dark.tycss` and `tyfpcode-light.tycss`
- Test: `tests/integration/test_mainform_editortabs.pas`

**Interfaces:**
- Consumes: Task 6's producer, types and `ParseWelcomeLink`; `ThemeTokenColor` from `tyfpcode.ui.theme`;
  `TTyStartCenterModel.CapabilityReportFor` and `EntryDetail(tseToolchainHealth)`; `TyFPCodeVersion`.
- Produces on `TTyWelcomeFrame`: `procedure ShowPage(const ASections: TTyWelcomeSections;
  const ARecentPaths: array of string);`, `procedure ClickLinkForTest(const AHref: string);` (the same path a
  click takes), `RecentCount`, `OpenRecentForTest(AIndex)` (now `ClickLinkForTest` of `tyfpcode:recent:<n>`),
  `RunPendingAction`, and the events `OnOpenFile`, `OnNewFromTemplate`, `OnOpenRecent` as before.
  `ShowRecent` goes; `MakeWelcomeHealthSurface` and `HealthRows` stay, collecting the Start Center's text rows
  that no control paints any more.

The frame, in the designer: a `TTyScrollBox` `WelcomeBody` holding a content panel at most 960 px wide,
centred, with 32 px above and 24 px at the sides; in it `HeaderLabel` across the top, then two columns 32 px
apart, the left holding `StartLabel` over `RecentLabel` and the right `ToolchainLabel` over
`ShortcutsLabel`, 20 px between sections. All five are `TTyHtmlLabel` with `WordWrap` and `AutoSize`, sharing
one `OnLinkClick` that parses the address and sets the pending action. Below 640 px of content width the
right column moves under the left. The cards and `TTyLinkLabel`s go.

The form keeps a key of the Start Center model's `Revision`, the recent list and `ActiveProductTheme`, and
rebuilds the page on the poll tick when it changes; `SelectTheme` rebuilds at once. The palette is
`--welcome-muted`, `--welcome-ready`, `--welcome-warning`, `--welcome-error`: dark `#9D9D9D #89D185 #CCA700
#F14C4C`, light `#6E6E6E #388A34 #BF8803 #E51400`, added to both theme files' TyFPCode `:root`.

- [ ] **Step 1: Write the failing tests**, and move the existing Welcome tests to the new surface
  (`TheOpenFileLinkAsksOnTheNextTick` clicks `tyfpcode:open-file`; `TheHealthCardShowsTheCapabilities`
  becomes `TheToolchainSectionNamesEachCapability`, reading `ToolchainLabel.Html`):
  - `WelcomeIsDrawnByHtmlLabels`: the five labels exist as `TTyHtmlLabel` and the frame owns no `TTyCard`.
  - `ARecentPathWithAnAmpersandOpens` (Review Focus 1): a file in a folder named `a&b` opened and closed
    appears in `RecentLabel.Html` as `a&amp;b`; `ClickLinkForTest('tyfpcode:recent:0')` opens nothing until
    `Poll`, and then opens that file.
  - `SwitchingTheThemeRecoloursWelcome` (Review Focus 5): `ToolchainLabel.Html` contains the dark ready
    colour; after `SelectTheme(ptLight)` it contains `#388A34`; the test puts the dark theme back in a
    `finally`.
  - `AForeignLinkDoesNothing`: `ClickLinkForTest('http://example.com')` then `Poll` opens nothing and
    raises nothing.
- [ ] **Step 2: Run; they fail.**
- [ ] **Step 3: Implement**: the frame in the designer, the wiring in the form, the tokens in both themes.
- [ ] **Step 4: Run the whole suite; green.**
- [ ] **Step 5: Commit** `feat: draw welcome as an html page`

---

### Task 8: Acceptance

- [ ] **Step 1:** Advance `Patch` in every `.lpi`; `Test count` in `docs/status/current.md`.
- [ ] **Step 2:** `tools\gate.ps1`; green.
- [ ] **Step 3:** Fresh whole-branch review; each fix with a test seen failing first.
- [ ] **Step 4:** `docs/acceptance/welcome-and-formats.md`, and the customer's window check: Welcome in both
  themes, wide and narrow, its links, a recent file under a path with `&`; colour in a `.tycss`, an `.html`
  with `<style>` and `<script>`, a `.ts`, a `.yml`, a `.sql`, a `.h`, a `.patch` and `Makefile.fpc`.
- [ ] **Step 5: Commit** `docs: accept welcome as a page and the new formats`, then merge with `--no-ff` after the
  customer signs.
