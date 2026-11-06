# Workbench shell, phase 1 — theme and shell — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or
> superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for
> tracking.

**Goal:** The window loads a real theme, every title is said once, every control is a TyControls control,
the right side bar starts empty, and the status bar is made of items instead of one string.

**Architecture:** Two `.tycss` themes ship inside the executable as Lazarus project resources and are applied
through `TyDefaultController` before the main form is created. `TMainForm` keeps its structure; this phase
removes header panels and repeated heading text, swaps native controls one for one, moves two tool windows,
and renders a structured status from `TAppController`. Views, models and surfaces are untouched except for
heading strings.

**Tech Stack:** FPC 3.2.2, Lazarus 4.4, LCL, TyControls at the pinned revision, ATSynEdit, FPCUnit.

**Spec:** [`2026-11-06-tyfpcode-workbench-shell-design.md`](../specs/2026-11-06-tyfpcode-workbench-shell-design.md),
phase 1 under "Order", with "The layout", "Look" and "Constraints".

## Global Constraints

- Everything in `CLAUDE.md`: test methods `published`; enums appended, never inserted; contractual error text;
  `{$mode objfpc}{$H+}` on line 3; no comments in Pascal; new user-visible strings are `resourcestring`.
- New windows, views and dialogs are designer-authored frames with a real `.lfm`. This phase adds none.
- Sizes from the design: title bar 35, tab row 35, list row 22, status bar 22, activity bar 48 wide, panel tab
  row 35 (logical pixels at 96 DPI).
- Dark is the default theme; the choice is a setting.
- Shell font is the system UI font; code font stays Consolas.
- No edits under `deps/`. Anything TyControls lacks becomes a row in `docs/tycontrols-requests.md`.
- Commits are single-line Conventional Commits with no trailers; `git diff --check` first.
- The whole gate passes before merge, and the customer checks the window.

## Review Focus

1. **A layout saved before this phase** has Search and Rename on the right. On first start the shell's
   defaults win, once; afterwards the user's own moves persist. Pinned in Task 5.
2. **Switching theme with documents open and the split showing** recolours the shell and all three editors
   at once, without a restart. Pinned in Task 2.
3. **A long project or target name** in the status bar never pushes the right-hand items off the window.
   Pinned in Task 7.
4. **Keyboard only**: Ctrl+B, Ctrl+J and the Command Center work without the mouse after the title bar
   changes. Pinned in Task 3.
5. **150 % scaling**: the title bar's buttons, the icon strip and the status bar keep their proportions,
   because every size is a token or scaled. Checked in the window in Task 8; FPCUnit cannot see DPI.

---

### Task 1: Theme resources and the theme switch

**Files:**
- Create: `ide/themes/tyfpcode-dark.tycss`, `ide/themes/tyfpcode-light.tycss`
- Create: `src/ui/tyfpcode.ui.theme.pas` (add to `packages/tyfpcode_ui.lpk` in the IDE)
- Modify: `ide/tyfpcode.lpi` and `tests/tyfpcode.tests.lpi` (project resources), `ide/tyfpcode.lpr`
- Modify: `src/core/tyfpcode.core.settings.pas` (the stored theme)
- Test: `tests/unit/test_theme.pas`, registered in `tests/tyfpcode.tests.lpr` and `.lpi`

**Interfaces:**
- Produces: `type TTyProductTheme = (ptDark, ptLight);`
- Produces: `function ProductThemeFromName(const AName: string): TTyProductTheme;` (`'light'` gives
  `ptLight`; anything else, including empty, gives `ptDark`)
- Produces: `function ProductThemeName(ATheme: TTyProductTheme): string;` (`'dark'`, `'light'`)
- Produces: `procedure ApplyProductTheme(ATheme: TTyProductTheme);` loads the resource into
  `TyDefaultController` with `LoadThemeCss`; raises `EResNotFound` if the resource is missing, because a
  build without its theme is broken, not degraded.
- Produces: `function ActiveProductTheme: TTyProductTheme;`
- Produces: `TTySettings.Theme: string` stored under key `appearance.theme`.

Each theme file is complete on its own (a copy of the matching TyControls theme as the base, then
TyFPCode's values), defines the shell sizes as tokens, and adds editor tokens TyControls does not have:
`--code-bg`, `--code-ink`, `--code-selection-bg`, `--code-selection-ink`, `--code-gutter-bg`,
`--code-gutter-ink`, `--code-current-line-bg`, `--code-caret`. Resource names: `TYFPCODE_THEME_DARK`,
`TYFPCODE_THEME_LIGHT`, type `RCDATA`, added through Project Options › Resources so the `.lpi` carries them.

- [ ] **Step 1: Write the failing tests**

```pascal
procedure TThemeTests.TheDarkThemeComesFromTheExecutable;
begin
  ApplyProductTheme(ptDark);
  AssertEquals('dark surface', '#1E1E1E',
    UpperCase(TyDefaultController.Model.ResolveToken('--surface')));
  AssertEquals(ptDark, ActiveProductTheme);
end;

procedure TThemeTests.TheShellSizesAreTheThemes;
begin
  ApplyProductTheme(ptDark);
  AssertEquals('48px', TyDefaultController.Model.ResolveToken('--toolwindow-strip-size'));
  AssertEquals('35px', TyDefaultController.Model.ResolveToken('--toolwindow-header-height'));
  AssertEquals('22px', TyDefaultController.Model.ResolveToken('--row-height'));
end;
```

Also: `TheLightThemeComesFromTheExecutable` (a light `--surface`, `ActiveProductTheme = ptLight`),
`AnUnknownOrEmptyThemeNameIsDark` (`''`, `'solarized'` give `ptDark`), `ThemeNamesRoundTrip`, and
`TheStoredThemeSurvivesARestart` (set `Theme := 'light'`, save, reload settings, read `'light'`). Each test
that applies a theme restores `ptDark` in `TearDown`. Choose the dark `--surface` value when writing the
theme and put that value in the assertion.

- [ ] **Step 2: Run and see them fail**

Run: `powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools\test.ps1`
Expected: compile failure, `Identifier not found "ApplyProductTheme"`.

- [ ] **Step 3: Implement the unit, the two themes and the resources**

`ApplyProductTheme` reads `TResourceStream.Create(HInstance, Name, RT_RCDATA)` into a string and calls
`LoadThemeCss`. `ide/tyfpcode.lpr` calls `ApplyProductTheme(ProductThemeFromName(<stored theme>))` before
`Application.CreateForm`, beside `ApplyProductLanguage`.

- [ ] **Step 4: Run the suite; the new tests pass and the count rises by six**

- [ ] **Step 5: Prove the resource is what is loaded**

Delete the light resource entry from `tests/tyfpcode.tests.lpi`, rebuild, see
`TheLightThemeComesFromTheExecutable` fail with `EResNotFound`, then `git checkout` the file.

- [ ] **Step 6: Prove a plain Lazarus build carries the themes**

Run `lazbuild --bm=Release ide/tyfpcode.lpi` on a clean `build/Release` and start the binary from another
directory; it shows the dark theme.

- [ ] **Step 7: Commit** `feat: ship the dark and light themes inside the executable`

---

### Task 2: Editors and the View menu follow the theme

**Files:**
- Modify: `src/ui/tyfpcode.ui.theme.pas`, `ide/tyfpcode.mainform.pas`
- Test: `tests/integration/test_mainform_shell.pas` (new suite, registered in both test project files)

**Interfaces:**
- Consumes: Task 1.
- Produces: `procedure ApplyEditorTheme(AEditor: TATSynEdit);` sets `Colors.TextBG`, `TextFont`,
  `TextSelBG`, `TextSelFont`, `GutterBG`, `GutterFont`, `CurrentLineBG`, `Caret` from the `--code-*` tokens.
- Produces: `TMainForm.SelectTheme(ATheme: TTyProductTheme)`: applies the theme, recolours the three
  editors, stores the setting. Menu: View › Theme › Dark, Light (radio items).

- [ ] **Step 1: Write the failing test** `SwitchingThemeRecoloursEveryEditorAtOnce`: open a Pascal file, show
  the split so all three editors are visible, `SelectTheme(ptLight)`, assert each editor's `Colors.TextBG`
  equals `ResolveColorToken('--code-bg', ...)` converted to `TColor`; then `SelectTheme(ptDark)` and assert
  again. Also `TheThemeMenuShowsTheActiveTheme` (the checked item follows `SelectTheme`).
- [ ] **Step 2: Run; it fails** on the first `Colors.TextBG` assertion.
- [ ] **Step 3: Implement**; the form calls `ApplyEditorTheme` on its three editors at creation and on
  `SelectTheme`.
- [ ] **Step 4: Run; green.**
- [ ] **Step 5: Commit** `feat: colour the editors from the active theme`

---

### Task 3: The title bar

**Files:**
- Modify: `ide/tyfpcode.mainform.pas`, `ide/tyfpcode.mainform.lfm`
- Test: `tests/integration/test_mainform_shell.pas`

**Interfaces:**
- Produces, as published components in `tyfpcode.mainform.lfm` on `AppTitleBar`: `CommandCenterButton:
  TTyButton`, `ToggleSideBarButton`, `TogglePanelButton`, `ToggleRightBarButton: TTySpeedButton`.
- Produces: `TMainForm.ToggleSideBar`, `TMainForm.TogglePanel`, `TMainForm.ToggleRightBar`, bound to
  Ctrl+B, Ctrl+J and Ctrl+Alt+B, and to View menu items of the same names.

The `TImage` app icon goes; `AppTitleBar.ShowIcon := True` draws it. `AppTitleBar.Height` becomes 35. The
Command Center button is centred in the title bar, reads `Search <workspace name>` (resourcestring
`CommandCenterCaptionFormat = 'Search %s'`, `'Search'` with no workspace), and calls `OpenCommandCenter`.
`ToggleRightBarButton` is visible only while the right bar holds a window.

- [ ] **Step 1: Write the failing tests**
  - `TheTitleBarDrawsTheIconItself`: `AppTitleBar.ShowIcon` and no `TImage` anywhere on the form.
  - `TheCommandCenterButtonOpensTheCommandCenter`: `CommandCenterButton.Click` shows the Command Center.
  - `LayoutTogglesCollapseAndRestore`: each toggle flips its bar's `Collapsed` and back.
  - `CtrlBAndCtrlJWorkFromTheEditor`: with focus in the editor, Ctrl+B collapses the left bar and Ctrl+J
    the bottom bar (Review Focus 4).
  - `TheRightToggleShowsOnlyWithARightWindow`.
- [ ] **Step 2: Run; they fail** on the missing components.
- [ ] **Step 3: Implement**, authoring the new components in the `.lfm` through the designer.
- [ ] **Step 4: Run; green.**
- [ ] **Step 5: Commit** `feat: put the command center and layout toggles in the title bar`

---

### Task 4: Every title is said once

**Files:**
- Modify: `ide/tyfpcode.mainform.pas` (header panels), the view units whose headings repeat their
  container: `tyfpcode.ui.outlineview`, `.projectview`, `.tasksview`, `.templateview`, `.helpview`,
  `.fpdocview`, `.apiexplorerview`, `.mergeview`, `.reconcileview`, `.renameview`, `.designerview`;
  `src/ui/tyfpcode.ui.outlineframe.lfm` (its `OutlineHeader`); the `languages/*.po` for strings that moved
- Test: `tests/integration/test_mainform_shell.pas`; every test that asserted a removed header or prefix

Remove these header panels and their fields: `FOutputHeader`, `FProblemsHeader`, `FTerminalHeader`,
`FTasksHeader`, `FSourceControlHeader`, `FMergeHeader`, `FTemplateHeader`, `FHelpHeader`,
`FExplorerHeader`, `FFpdocHeader`, `FProjectHeader`, `FSearchHeader`, `FRenameHeader`, `FDesignHeader`,
`FCodeHeader`, `FReconcileHeader`, `FStartCenterHeader`, and the Outline frame's `OutlineHeader`. Controls
that sat in a header (the Problems filters, the Tasks buttons) move into the window's
`TTyToolWindowActions`. The Terminal header's notice becomes the Terminal window's `StripHint`.

Heading strings lose the leading `<container name> - ` and start with a capital: `'Outline - nothing to
show.'` becomes `'Nothing to show.'`, `'Tasks - %d runs (%d active)'` becomes `'%d runs (%d active)'`,
`'Outline - '` becomes `''`. The rule applies only to the name of the window that hosts the view: `Output -
%s` inside Tasks and `Group - %s` stay. Strings in units that are already `resourcestring` keep their
catalogs current: `languages/tyfpcode.ui.outlineview.zh_CN.po` changes its `msgid` and drops `大纲 - ` from
its `msgstr`, the `.pot` is regenerated by building in Lazarus, and `TheOutlineSpeaksChineseWhenAsked`
asserts the shortened Chinese text.

- [ ] **Step 1: Write the failing test** `NoViewRepeatsItsContainersTitle`: for every `TTyToolWindow` on
  the form, no descendant control has a `Caption` equal to the window's `Caption`, and no descendant
  `TTyMemo` has a first line starting with the window's `Caption + ' - '`. Also `TheEditorAreaHasNoTitle`:
  nothing inside the editor host has the caption `Code` or `Start Center`.
- [ ] **Step 2: Run; it fails** naming `Outline` first.
- [ ] **Step 3: Remove the panels and rename the strings; update the tests that matched them.** A test whose
  only assertion was a removed header is deleted, and the count drop is listed in the commit's acceptance
  note; any other test keeps its assertion with the new text.
- [ ] **Step 4: Prove the test by mutation**: restore one header panel (`FTasksHeader`), commit nothing,
  see `NoViewRepeatsItsContainersTitle` fail naming `Tasks`, `git checkout` the file.
- [ ] **Step 5: Run the whole suite; green.**
- [ ] **Step 6: Commit** `refactor: say each view's title once`

---

### Task 5: Tool windows start on the left and in the panel

**Files:**
- Modify: `ide/tyfpcode.mainform.pas`, `src/core/tyfpcode.core.settings.pas`
- Test: `tests/integration/test_mainform_shell.pas`, `tests/integration/test_mainform_toolwindow.pas`

**Interfaces:**
- Produces: `TTySettings.ShellLayout: string` under key `layout.shell.v1`. The form saves and loads the
  tool window layout there; the old `ToolWindowLayout` value is no longer read, so a layout saved before the
  shell is discarded once (Review Focus 1).

Search moves to the left bar after Explorer and Outline. The Rename window moves to the panel with caption
`Refactor Preview`, its input and buttons unchanged. The right bar keeps `HideWhenEmpty`, so it is hidden.

- [ ] **Step 1: Write the failing tests**
  - `TheRightSideBarStartsEmptyAndHidden`.
  - `SearchIsOnTheLeftAndRefactorPreviewInThePanel`.
  - `ALayoutSavedBeforeTheShellIsIgnored`: settings holding the old `ToolWindowLayout` with Search on the
    right; a new form shows Search on the left.
  - `AWindowMovedRightStaysRightAfterRestart`: `MoveWindow` Outline to the right bar, save, recreate the
    form from the same settings, Outline is on the right and the right bar shows.
- [ ] **Step 2: Run; they fail.**
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run the whole suite; green.**
- [ ] **Step 5: Commit** `feat: start tool windows on the left and in the panel`

---

### Task 6: TyControls instead of native controls

**Files:**
- Modify: `ide/tyfpcode.mainform.pas`, any test that casts to `TEdit`, `TComboBox` or `TListBox`
- Modify: `tools/gate.ps1`, `tests/scripts/test-gate.ps1`

Replace the 11 `TEdit` with `TTyEdit`, the 9 `TComboBox` with `TTyComboBox`, and the 6 `TListBox` with
`TTyListBox`, keeping names and events. The members in use are `Text`, `ItemIndex`, `Items`, `Style`,
`OnChange`, `OnKeyDown`, `OnDblClick`, `OnExit`, `SetFocus`; check each against
`deps/tycontrols/docs/controls/{edit,combobox,listbox}.md` before replacing. A member TyControls lacks becomes a
row in `docs/tycontrols-requests.md` and the control is adapted around it, not left native.

- [ ] **Step 1: Add the gate boundary first and see it red**: in `tools/gate.ps1`, call
  `Assert-TyFPCodeNothingNames -Roots (ide, src/ui) -Pattern
  '\b(TEdit|TComboBox|TListBox|TMemo|TButton|TBitBtn|TSpeedButton|TPanel|TLabel|TImage|TCheckBox|TRadioButton|TSplitter|TPageControl|TTabSheet|TTreeView|TListView|TStatusBar|TToolBar|TScrollBox|TGroupBox|TProgressBar|TShape|TBevel)\b'
  -Rule 'the window uses TyControls, never native LCL controls'`, and extend the function to scan `.lfm` as
  well as `.pas` (`object Name: TEdit`). `tests/scripts/test-gate.ps1` gains a case that a fixture file
  naming `TEdit` is refused and one naming `TTyEdit` is not. Run `tests\scripts\test-gate.ps1`; the new
  case passes and the real gate fails naming `tyfpcode.mainform.pas`.
- [ ] **Step 2: Replace the controls; update the tests' casts.**
- [ ] **Step 3: Run the suite and `tools\gate.ps1`; both green.**
- [ ] **Step 4: Commit** `refactor: replace the native controls with tycontrols`

---

### Task 7: The status bar is made of items

**Files:**
- Modify: `src/app/tyfpcode.app.controller.pas`, `ide/tyfpcode.mainform.pas`
- Test: `tests/unit/test_controller.pas`, `tests/integration/test_mainform_shell.pas`, the seven
  integration tests that read the form's status text

**Interfaces:**
- Produces in `src/app`: `type TTyStatusItem = (siBranch, siProblems, siOperations, siBuildContext,
  siLaunch, siToolchain, siCaret, siEncoding, siLineEnding, siLanguage, siVersion);`
- Produces: `TAppController.StatusItemText(AItem: TTyStatusItem): string`. `StatusText` stays, composed as
  today, so existing controller tests keep their meaning.
- Produces: `TMainForm.StatusItemText(AItem: TTyStatusItem): string` reading the panel the form shows.

`siBuildContext` is `<active project> · <mode> · <cpu>-<os>` from what the controller already knows;
`siLaunch` is the startup project and profile; `siVersion` is `TyFPCode <version>` and is the last item until
the Welcome tab (phase 2) takes it. Left items: branch, problems, operations, build context, launch,
toolchain. Right items, right-aligned: caret, encoding, line ending, language, version. An item with no value
is hidden, not shown empty. The bar is 22 high at 96 DPI. Clicking items is phase 4.

- [ ] **Step 1: Write the failing tests**
  - Controller: `TheToolchainItemSaysCheckingUntilDiscoveryFinishes` (mirrors the existing whole-string
    test), `TheBuildContextItemNamesProjectModeAndTarget`.
  - Form: `TheStatusBarShowsItemsNotOneString` (`SimplePanel` false, a panel per visible item).
  - `ALongProjectNameLeavesTheRightItemsVisible`: a 200-character project name; the caret panel's right edge
    stays inside the status bar (Review Focus 3).
- [ ] **Step 2: Run; they fail.**
- [ ] **Step 3: Implement; move the seven integration tests to `StatusItemText`.**
- [ ] **Step 4: Run the suite; green.**
- [ ] **Step 5: Commit** `feat: show the status as items`

---

### Task 8: Acceptance

**Files:**
- Create: `docs/acceptance/workbench-shell-phase-1.md`
- Modify: `docs/status/current.md` (test count, findings), the `.lpi`/`.lpk` version (`Patch` advances)

- [ ] **Step 1: Measure window creation** with the method used for F134, before (at `main`) and after; record
  both. More than 20 % slower is a finding to fix before merge.
- [ ] **Step 2: Run `tools\gate.ps1`**; green, and the recorded test count updated.
- [ ] **Step 3: Customer window check**, recorded in the acceptance file: dark by default; View › Theme
  switches live; no repeated titles anywhere; the right bar hidden until something is dragged there and
  restored after a restart; title bar, strip and status bar at 100 % and 150 % scaling (Review Focus 5).
- [ ] **Step 4: Commit** `docs: accept phase 1 of the workbench shell`, then merge to `main` with `--no-ff`
  once the customer signs the acceptance.
