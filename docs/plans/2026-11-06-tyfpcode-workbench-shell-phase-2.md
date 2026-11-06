# Workbench shell, phase 2 — the editor area — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or
> superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for
> tracking.

**Goal:** The editor area becomes a tab strip whose tabs can hold different kinds of content: Welcome, code,
and a Pascal unit with its form; Pascal and the other common file formats are coloured; navigation opens
preview tabs; a breadcrumb shows where the caret is.

**Architecture:** A pure tab model in `src/app` owns the tabs and their kinds and reconciles with the
controller's open Documents, which stay the one authority for content. The form draws that model in a
`TTyTabSet` and shows the active tab's body: the Welcome frame or the shared code editors. A small line lexer
per file format in `src/core`, chosen by file extension, feeds one ATSynEdit highlight adapter in `src/ui`.

**Tech Stack:** FPC 3.2.2, Lazarus 4.4, LCL, TyControls, ATSynEdit, FPCUnit.

**Spec:** [`2026-11-06-tyfpcode-workbench-shell-design.md`](../specs/2026-11-06-tyfpcode-workbench-shell-design.md),
"Editor area", "Look" and phase 2 under "Order". Phase 1's record:
[`workbench-shell-phase-1.md`](../acceptance/workbench-shell-phase-1.md).

## Global Constraints

- Everything in `CLAUDE.md`. In particular: the three `TATSynEdit` hosts stay three and Documents share them;
  `src/core` names only `src/core`; `src/app` has no LCL; new views are designer-authored frames with a real
  `.lfm`; new user-visible strings are `resourcestring`; enums are appended, never inserted.
- The tab strip never tests a tab's kind to decide how to draw or close it; the kind decides through the
  model (design, "Left to the builder").
- Tab kinds this phase delivers: Welcome, Code, Module. Rich text, HTML, Settings and Merge are later; the
  enum leaves room by being appended.
- The Module switcher reads `Code | LFM` this phase; Design joins in Stage 3 (design, Module row).
- F12 switches Code and LFM in a Module tab until Design exists, then Code and Design as in Lazarus.
- Closing a tab is Ctrl+F4 (Lazarus); Ctrl+Tab and Ctrl+Shift+Tab move between tabs. Ctrl+W stays free
  because Lazarus uses it for word completion.
- Until TyControls request R4 lands, an unsaved tab's caption starts with `● ` and a preview tab looks
  like any other; nothing else waits on R4.
- Syntax colour is our own: line lexers in `src/core`, one per format, no new dependency. The customer
  ruled on 2026-11-06 that the common formats are coloured, not only Pascal; the design's "Look" is amended
  to match. The formats are those in Task 3 and Task 4; anything else stays plain until it is asked for.
- Nothing in `deps/` changes. Commits single-line, no trailers, `git diff --check` first; the gate and the
  customer's window check before merge.

## Review Focus

1. **Closing a tab whose Document is unsaved**: the existing save prompt appears; Cancel keeps the tab and
   the Document. Pinned in Task 6.
2. **A preview tab that the user edits** is promoted and survives the next navigation, which opens a new
   preview instead of replacing the edited one. Pinned in Task 5.
3. **A comment or string that spans lines** (`{ … }`, `(* … *)`, a `'` left open) colours every line it
   covers, and editing it recolours the lines after it; the same holds for XML comments and CDATA.
   Pinned in Tasks 1 to 3.
4. **A Module whose `.lfm` was edited**: switching back to Code keeps the edit, and closing the Module tab
   prompts for the `.lfm` as well. Pinned in Task 8.
5. **Closing the last tab** shows Welcome rather than an empty editor that still accepts typing. Pinned in
   Task 7.

---

### Task 1: The line lexer framework and Pascal

**Files:**
- Create: `src/core/tyfpcode.core.lexer.pas` (types and the registry) and `src/core/tyfpcode.core.lexpascal.pas`
  (add both to `packages/tyfpcode_core.lpk` in the IDE)
- Test: `tests/unit/test_lexer.pas`, `tests/unit/test_lexpascal.pas`, registered in `tests/tyfpcode.tests.lpr`
  and `.lpi`

**Interfaces:**
- Produces in `tyfpcode.core.lexer`:
  ```pascal
  type
    TTyTokenKind = (tkText, tkKeyword, tkIdentifier, tkNumber, tkString, tkComment,
      tkDirective, tkSymbol, tkTag, tkAttribute, tkKey, tkHeading, tkEmphasis,
      tkLink, tkCode, tkVariable);
    TTyToken = record
      Kind: TTyTokenKind;
      Start: Integer;   { 1-based character index in the line }
      Length: Integer;  { in characters }
    end;
    TTyTokens = array of TTyToken;
    TTyLineLexer = class
    public
      function Name: string; virtual; abstract;
      function Tokenize(const ALine: UnicodeString; AStateIn: Integer;
        out AStateOut: Integer): TTyTokens; virtual; abstract;
    end;
  procedure RegisterLineLexer(ALexer: TTyLineLexer; const AExtensions: array of string);
  function LineLexerForFile(const APath: string): TTyLineLexer;  { nil when no format claims it }
  ```
  The state is an `Integer` each lexer defines for itself; `0` always means "start of a file". Registered
  lexers are owned by the registry and freed at finalization. Extensions match case-insensitively.
- Produces in `tyfpcode.core.lexpascal`: `TTyPascalLexer`, registered for `.pas .pp .p .lpr .dpr .inc`.

Pascal: keywords are Free Pascal's reserved words for `{$mode objfpc}` plus the modifiers Lazarus colours
(`property`, `published`, `override`, `virtual`, `abstract`, `out`, `on`, …), case-insensitive. `//` runs to
the end of the line; `{$` and `(*$` start a directive; a string is `'…'` with `''` inside; `#13` and `#$0D`
are strings. An unterminated `'` ends at the end of the line and returns to code, as FPC does. Identifiers
are ASCII, as FPC requires; other characters are text.

Every lexer, in every task, keeps one rule: its tokens tile the line exactly, with no gaps or overlaps.

- [ ] **Step 1: Write the failing tests**
  - Framework: `LexersAreChosenByExtension` (`a.PAS` gets Pascal, `a.txt` gets nil), `TheStartStateIsZero`.
  - Pascal: `KeywordsAreCaseInsensitive` (`Begin`, `END`, `procedure` keywords; `beginner` an identifier),
    `ALineIsTiledExactly` (`x := 'a''b' + 12; // done`), `ABraceCommentCarriesOverLines` (`a { b` then
    `c } d`: the second line starts with a comment token up to `}` and returns to code),
    `AParenCommentCarriesOverLines`, `ADirectiveIsNotAComment` (`{$mode objfpc}` is `tkDirective`),
    `AnUnterminatedStringEndsAtTheLineEnd`, `CharacterLiteralsAreStrings` (`#13#$0A` is one string),
    `NonAsciiTextKeepsCharacterIndices` (in `s := 'Größe'; x := 1;` the second `:=` starts at character 18).
- [ ] **Step 2: Run; compile fails on the missing units.**
- [ ] **Step 3: Implement.** One pass over the characters; no regular expressions.
- [ ] **Step 4: Run the suite; green.**
- [ ] **Step 5: Commit** `feat: lex pascal lines through a lexer registry`

---

### Task 2: Colour in the editors

**Files:**
- Create: `src/ui/tyfpcode.ui.highlight.pas` (add to `packages/tyfpcode_ui.lpk`)
- Modify: `ide/themes/tyfpcode-dark.tycss`, `ide/themes/tyfpcode-light.tycss`, `ide/tyfpcode.mainform.pas`
- Test: `tests/integration/test_highlight.pas`, registered in both test project files

**Interfaces:**
- Consumes: Task 1; `ThemeTokenColor` from `tyfpcode.ui.theme`.
- Produces: `TTyLexerHighlighter = class(TATAdapterHilite)` created with a `TTyLineLexer`, with
  `procedure RefreshColours;`. It overrides `OnEditorCalcHilite` and `OnEditorChangeEx`, caches each line's
  starting state, and drops the cache from the first changed line down.
- Theme tokens added to both themes, one per token kind that has a colour: `--code-keyword`, `--code-string`,
  `--code-number`, `--code-comment`, `--code-directive`, `--code-tag`, `--code-attribute`, `--code-key`,
  `--code-heading`, `--code-emphasis`, `--code-link`, `--code-inline-code`, `--code-variable`. Dark after VS
  Code Dark Modern (keyword `#569CD6`, string `#CE9178`, number `#B5CEA8`, comment `#6A9955`, directive
  `#C586C0`, tag `#569CD6`, attribute `#9CDCFE`, key `#9CDCFE`, heading `#569CD6`, emphasis `#CCCCCC`, link
  `#3794FF`, inline code `#CE9178`, variable `#9CDCFE`); light after Light Modern (`#0000FF`, `#A31515`,
  `#098658`, `#008000`, `#AF00DB`, `#800000`, `#E50000`, `#0451A5`, `#0000FF`, `#3B3B3B`, `#005FB8`,
  `#A31515`, `#001080`). Keywords and headings are bold, emphasis italic.

The form attaches a highlighter to each editor for the Document it shows when `LineLexerForFile` returns a
lexer, and detaches it otherwise. `SelectTheme` calls `RefreshColours`.

- [ ] **Step 1: Write the failing tests**
  - `ABeginIsColouredAsAKeyword`: an editor showing `begin x := 1; end;` with a Pascal highlighter attached;
    `OnEditorCalcHilite` for line 0 yields a part at offset 0, length 5, `ColorFont` =
    `ThemeTokenColor('--code-keyword')`.
  - `EditingAnOpeningBraceRecolorsTheLinesBelow`: three lines `a`, `b`, `c`; insert `{` at the start of
    line 0 through the editor's strings; line 2's first part is now the comment colour (Review Focus 3).
  - `AnUnknownFileIsNotColoured`: opening a `.txt` Document leaves `AdapterForHilite` nil.
  - `SwitchingThemeRecoloursKeywords`.
  - `ALongLineStaysWithinTheAdapterLimit`: a 5,000-character line of alternating tokens produces at most
    ATSynEdit's `cMaxLineParts` parts, the rest merged into the last.
- [ ] **Step 2: Run; they fail.**
- [ ] **Step 3: Implement the adapter, the tokens and the attachment.**
- [ ] **Step 4: Run the suite; green.**
- [ ] **Step 5: Commit** `feat: colour files in the editors from their lexer`

---

### Task 3: Lexers for the Lazarus formats

**Files:**
- Create in `src/core` (each added to `tyfpcode_core.lpk`): `tyfpcode.core.lexlfm.pas`,
  `tyfpcode.core.lexxml.pas`, `tyfpcode.core.lexini.pas`, `tyfpcode.core.lexpo.pas`
- Test: `tests/unit/test_lexformats.pas`, registered in both test project files

**Interfaces:**
- Consumes: Task 1's types and `RegisterLineLexer`.
- Produces, with the extensions each registers:
  - `TTyLfmLexer` — `.lfm .dfm`. `object`/`inherited`/`inline`/`end`/`item` keywords,
    property names `tkKey`, strings, numbers, `#nn` characters, and `{ … }` binary blocks as `tkString`
    across lines.
  - `TTyXmlLexer` — `.xml .lpi .lpk .lpg .lps .xsd .svg .manifest`. Tag names `tkTag`, attribute names
    `tkAttribute`, quoted values `tkString`, `<!-- … -->` comments and `<![CDATA[ … ]]>` across lines,
    `<?xml … ?>` as `tkDirective`, entities `&…;` as `tkKeyword`.
  - `TTyIniLexer` — `.ini .cfg .conf .desktop .editorconfig`. `[section]` `tkHeading`, `key` `tkKey`, the
    value `tkString`, `;` and `#` comments.
  - `TTyPoLexer` — `.po .pot`. `msgid`/`msgstr`/`msgctxt`/`msgid_plural` keywords, strings with escapes,
    `#` comments, `#,` flags as `tkDirective`.

- [ ] **Step 1: Write the failing tests**, one group per lexer, each with a tiling check and its
  multi-line case: `AnXmlCommentCarriesOverLines`, `CdataCarriesOverLines` (Review Focus 3),
  `AnLfmBinaryBlockCarriesOverLines`, `AnLpiFileIsXml`, `AnIniSectionIsAHeading`,
  `APoFlagIsADirective`.
- [ ] **Step 2: Run; they fail.**
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run the suite; green.**
- [ ] **Step 5: Commit** `feat: colour the lazarus project and form formats`

---

### Task 4: Lexers for the common formats

**Files:**
- Create in `src/core` (each added to `tyfpcode_core.lpk`): `tyfpcode.core.lexjson.pas`,
  `tyfpcode.core.lexmarkdown.pas`, `tyfpcode.core.lexshell.pas`, `tyfpcode.core.lexbatch.pas`,
  `tyfpcode.core.lexpowershell.pas`
- Test: `tests/unit/test_lexformats.pas`

**Interfaces:**
- Consumes: Task 1.
- Produces, with their extensions:
  - `TTyJsonLexer` — `.json .jsonc`. Object keys `tkKey`, string values `tkString`, numbers, `true false
    null` keywords; `//` and `/* … */` comments are accepted, since JSONC files exist.
  - `TTyMarkdownLexer` — `.md .markdown`. `#` headings, `*`/`_` emphasis, `` ` `` inline code, fenced code
    blocks across lines as `tkCode`, `[text](url)` links, `>` quotes as `tkComment`.
  - `TTyShellLexer` — `.sh .bash`. Keywords (`if then else fi for do done case esac function`), `$name` and
    `${…}` variables, single- and double-quoted strings, `#` comments.
  - `TTyBatchLexer` — `.bat .cmd`. Keywords case-insensitive (`echo if else for goto call set rem exit`),
    `%name%` and `%1` variables, `rem` and `::` comments, labels `:name` as `tkHeading`.
  - `TTyPowerShellLexer` — `.ps1 .psm1 .psd1`. Keywords case-insensitive, `$name` variables, strings with
    here-strings `@' … '@` and `@" … "@` across lines, `#` and `<# … #>` comments across lines, cmdlet
    names `Verb-Noun` as `tkIdentifier`.

- [ ] **Step 1: Write the failing tests**, one group per lexer with a tiling check and its multi-line case:
  `AJsonKeyIsNotAValue`, `AFencedCodeBlockCarriesOverLines`, `AShellVariableInsideDoubleQuotes`,
  `ABatchLabelIsAHeading`, `APowerShellHereStringCarriesOverLines`, `APowerShellBlockCommentCarriesOverLines`.
- [ ] **Step 2: Run; they fail.**
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run the suite; green.**
- [ ] **Step 5: Commit** `feat: colour json, markdown and script files`

---

### Task 5: The editor tab model

**Files:**
- Create: `src/app/tyfpcode.app.editortabs.pas` (add to `packages/tyfpcode_app.lpk`)
- Modify: `src/app/tyfpcode.app.controller.pas` (the open reason)
- Test: `tests/unit/test_editortabs.pas`, registered in both test project files

**Interfaces:**
- Produces:
  ```pascal
  type
    TTyEditorTabKind = (etkWelcome, etkCode, etkModule);
    TTyModuleView = (mvCode, mvLfm);
    TTyIntegerArray = array of Integer;
    TTyEditorTab = record
      Kind: TTyEditorTabKind;
      Path: string;        { the code file; '' for Welcome }
      FormPath: string;    { the .lfm beside a Module's unit, else '' }
      View: TTyModuleView;
      Preview: Boolean;
    end;
    TTyEditorTabs = class
      function OpenWelcome: Integer;
      function OpenFile(const APath: string; APreview: Boolean): Integer;
      procedure Promote(AIndex: Integer);
      procedure Close(AIndex: Integer);
      function CloseOthers(AIndex: Integer): TTyIntegerArray;   { indices to close, highest first }
      function CloseToTheRight(AIndex: Integer): TTyIntegerArray;
      procedure Move(AFrom, ATo: Integer);
      procedure SetView(AIndex: Integer; AView: TTyModuleView);
      function IndexOfPath(const APath: string): Integer;      { matches Path or FormPath, SameFileName }
      function Caption(AIndex: Integer; AModified: Boolean): string;
      property Count: Integer;
      property Active: Integer;  { read/write, -1 when empty }
      property Tabs[AIndex: Integer]: TTyEditorTab; default;
      property Revision: QWord;  { advances on every change }
    end;
  ```
- Produces in the controller: `TTyOpenReason = (orUser, orNavigation)` and
  `property LastOpenReason: TTyOpenReason`, set to `orNavigation` by the definition jump and the API
  Explorer's jump and to `orUser` by `OpenFile`.

Rules the model holds, whatever the form does:
- `OpenFile` on a path already open activates that tab (and promotes it if `APreview` is False).
- A `.pas`/`.pp` whose sibling `.lfm` exists opens as `etkModule` with `FormPath` set; opening that `.lfm`
  directly activates the Module tab with `View = mvLfm`.
- At most one tab is a preview. A new preview replaces the existing preview tab in place; a non-preview
  open never replaces anything.
- Closing the active tab activates its right neighbour, else its left one; closing the last tab leaves
  `Count = 0` and `Active = -1`.
- `Caption`: `Welcome` (resourcestring) for Welcome, the file name otherwise, prefixed with `● ` when
  `AModified`.

- [ ] **Step 1: Write the failing tests** (pure, no form): `OpeningAnOpenPathActivatesIt`,
  `APreviewReplacesThePreviousPreview`, `APromotedPreviewIsNotReplaced` (Review Focus 2),
  `AUnitWithAFormOpensAsOneModuleTab`, `OpeningTheFormActivatesItsModule`,
  `ClosingTheActiveTabActivatesItsRightNeighbour`, `ClosingTheLastTabLeavesNoActiveTab`,
  `CloseOthersAndCloseToTheRightListIndicesHighestFirst`, `PathsMatchCaseInsensitivelyOnWindows`,
  `TheCaptionMarksAnUnsavedTab`. Controller: `ADefinitionJumpOpensForNavigation` in `test_controller`.
- [ ] **Step 2: Run; compile fails on the missing unit.**
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run the suite; green.**
- [ ] **Step 5: Commit** `feat: model the editor tabs`

---

### Task 6: The tab strip

**Files:**
- Modify: `ide/tyfpcode.mainform.pas`; tests that use `DocumentPages` or `TTyPageControl` for documents
- Test: `tests/integration/test_mainform_editortabs.pas` (new suite, registered in both test project files)

**Interfaces:**
- Consumes: Task 5.
- Produces: `DocumentTabs: TTyTabSet` (named component replacing `DocumentPages`), the form's
  `EditorTabs: TTyEditorTabs` (read-only property for tests), `TMainForm.CloseActiveTab`,
  `TMainForm.ActivateTab(AIndex: Integer)`.

The `TTyPageControl` used as a tab strip goes. The form keeps the model and the controller in step on every
poll: a controller Document with no tab gets one (preview when `LastOpenReason = orNavigation`), a tab whose
Document the controller closed goes, and the strip's captions and active index follow the model. Activating
a tab activates its Document in the controller; closing a tab asks the controller to close its Document(s),
and Cancel at the save prompt keeps the tab. Typing in a preview tab promotes it. The tab strip's context
menu (a `TTyPopupMenu` resolved with `IndexOfTabAt`) offers Close, Close Others, Close to the Right, Close
Saved and Copy Path. Ctrl+F4 closes, Ctrl+Tab and Ctrl+Shift+Tab move. The strip is 35 high.

- [ ] **Step 1: Write the failing tests**
  - `OpeningTwoFilesShowsTwoTabs` and `ClickingATabActivatesItsDocument`.
  - `CancelAtTheSavePromptKeepsTheTab` (Review Focus 1): a hand-written `ITyAppDialogs` double whose
    `AskUnsavedChanges` answers `tucCancel`, installed with `TMainForm.SetDialogsForTest`.
  - `ADefinitionJumpOpensAPreviewThatTypingPromotes`.
  - `CtrlF4ClosesAndCtrlTabMoves`, through the form's key handler.
  - `TheContextMenuClosesOthers`.
  - `AnUnsavedTabShowsTheDot`.
- [ ] **Step 2: Run; they fail.**
- [ ] **Step 3: Implement; move every test off `DocumentPages`.**
- [ ] **Step 4: Run the whole suite; green.**
- [ ] **Step 5: Commit** `feat: draw the editor tabs from the tab model`

---

### Task 7: Welcome as a tab

**Files:**
- Create: `src/ui/tyfpcode.ui.welcomeframe.pas` and `.lfm` (designer-authored; add to `tyfpcode_ui.lpk`)
- Modify: `ide/tyfpcode.mainform.pas`; tests that use `StartCenterHost`, `StartCenterButton` or
  `ToggleStartCenterForTest`
- Test: `tests/integration/test_mainform_editortabs.pas`

**Interfaces:**
- Produces: `TTyWelcomeFrame` with `procedure ShowRecent(AFiles: TStrings)`,
  `procedure ShowHealth(const ARows: TStrings)`, and events `OnOpenFile`, `OnOpenFolder`,
  `OnNewFromTemplate: TNotifyEvent`, `OnOpenRecent: TTyWelcomeOpenEvent` (`procedure(Sender: TObject;
  const APath: string) of object`). The Start Center's capability rows reach `ShowHealth` through a new
  `ITyStartCenterSurface` implementation that collects rows instead of writing a memo.

The frame is a column of `TTyCard`s: Start (three `TTyLinkLabel`s), Recent (one `TTyLinkLabel` per recent
file, at most ten, or a `TTyEmpty` when there are none), and Health (the capability rows as `TTyLabel`s).
The Start Center host, its memo and its header go. View › Welcome replaces View › Start Center and opens or
activates the Welcome tab. Welcome opens at start when the session restores nothing, and whenever the last
tab closes.

- [ ] **Step 1: Write the failing tests**
  - `WelcomeOpensWhenNothingElseIs` and `ClosingTheLastTabShowsWelcome` (Review Focus 5): the code editors
    are hidden while Welcome is active.
  - `ARecentFileOpensFromWelcome`: firing `OnOpenRecent` with a file opens it in a new tab.
  - `TheHealthCardShowsTheToolchain`: a Health row contains `StatusItemText(siToolchain)`.
  - `ViewWelcomeReopensIt` after it was closed.
- [ ] **Step 2: Run; they fail.**
- [ ] **Step 3: Author the frame in the designer; wire it; remove the Start Center host.**
- [ ] **Step 4: Run the whole suite; green.**
- [ ] **Step 5: Commit** `feat: open welcome as a tab`

---

### Task 8: The Module switcher

**Files:**
- Modify: `ide/tyfpcode.mainform.pas`, `ide/tyfpcode.mainform.lfm` (the switcher row)
- Test: `tests/integration/test_mainform_editortabs.pas`

**Interfaces:**
- Consumes: Task 5 `SetView`, Task 6 `ActivateTab`.
- Produces: `ModuleSwitch: TTySegmented` in a bottom row of the editor area, items `Code` and `LFM`
  (`.lfm` captions), visible only while a Module tab is active.

Choosing LFM opens the `.lfm` in the controller if it is not open and shows it in the code editor; choosing
Code shows the unit. F12 toggles. Closing the Module tab closes both Documents, each with its own save
prompt.

- [ ] **Step 1: Write the failing tests**
  - `AUnitWithAFormShowsTheSwitcher` (using a fixture pair `module_demo.pas` / `module_demo.lfm` in
    `tests/fixtures/lpi`), and `APlainUnitHidesIt`.
  - `ChoosingLfmShowsTheFormText` and `F12TogglesCodeAndLfm`.
  - `AnLfmEditSurvivesSwitchingBack` (Review Focus 4).
  - `ClosingTheModulePromptsForAnUnsavedLfm` (Review Focus 4), the double answering Cancel keeps the tab.
- [ ] **Step 2: Run; they fail.**
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run the whole suite; green.**
- [ ] **Step 5: Commit** `feat: switch a module between its code and its form`

---

### Task 9: The breadcrumb and the editor toolbar

**Files:**
- Create: `src/app/tyfpcode.app.breadcrumb.pas` (add to `tyfpcode_app.lpk`)
- Modify: `ide/tyfpcode.mainform.pas`
- Test: `tests/unit/test_breadcrumb.pas`, `tests/integration/test_mainform_editortabs.pas`

**Interfaces:**
- Produces: `function BreadcrumbAt(const AOutline: TTyLangItems; ALine: Integer): TTyLangItems;` — the
  chain of outline items enclosing `ALine`: walking items in order, an item whose `Line <= ALine` replaces the
  chain entry at its `Depth` and drops every deeper one.
- Produces: `CodeBreadcrumb: TTyBreadcrumb` under the tab strip, items = the file's folder, the file name,
  then the chain's texts; clicking a symbol crumb navigates to its line. Hidden for Welcome.
- Produces: `SplitEditorButton: TTySpeedButton` (Lucide `columns-2`, hint `Split Editor`) at the right of the
  breadcrumb row. It calls `TAppController.SplitActiveView`, which has had no window path until now, so the
  second and third Code Views become reachable; past the third view it does nothing and says so in the
  status. Hidden for Welcome.

- [ ] **Step 1: Write the failing tests**
  - Unit: `TheChainFollowsDepth` (class at depth 0, method at depth 1, caret inside the method gives both),
    `ALaterSiblingReplacesTheEarlierOne`, `AboveTheFirstItemTheChainIsEmpty`.
  - Form: `TheBreadcrumbNamesTheFileAndTheSymbol` after opening a unit whose outline the real worker
    returns, and `ClickingASymbolCrumbMovesTheCaret`.
  - Form: `SplitEditorShowsTheSecondCodeView` (`VisibleEditorCountForTest` goes from 1 to 2) and
    `ASplitWelcomeHasNoToolbar`.
- [ ] **Step 2: Run; they fail.**
- [ ] **Step 3: Implement; refresh the crumbs when the caret line or the outline changes, not on every tick.**
- [ ] **Step 4: Run the whole suite; green.**
- [ ] **Step 5: Commit** `feat: show where the caret is and split the editor`

---

### Task 10: Acceptance

**Files:**
- Create: `docs/acceptance/workbench-shell-phase-2.md`
- Modify: `docs/status/current.md` (test count, findings), every `.lpi`/`.lpk` version (`Patch` advances)

- [ ] **Step 1: Measure window creation** against `main` as phase 1 did; more than 20 % slower is a finding to
  fix. Also time opening a 10,000-line unit with colour on and off; record both.
- [ ] **Step 2: Run `tools\gate.ps1`**; green.
- [ ] **Step 3: Fresh whole-branch review**, fixes each with a test seen failing first.
- [ ] **Step 4: Customer window check**: tabs, preview, close and reopen, Welcome, a Module switched to LFM and
  back, colour in both themes, the breadcrumb; recorded in the acceptance file.
- [ ] **Step 5: Commit** `docs: accept phase 2 of the workbench shell`, then merge with `--no-ff` after the
  customer signs.
