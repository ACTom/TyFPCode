# TyFPCode Stage 3 — acceptance record

Plan: [`2026-12-20-tyfpcode-stage-3-designer.md`](../plans/2026-12-20-tyfpcode-stage-3-designer.md).
Stage 3 started with its designer on 2026-12-20, at the customer's request, while Stage 2's Task 8 ("live
in it") stays open.

## Phase 1 — real forms open and draw

Branch `feature/0.9-designer-real-forms`, 0.9.412.0.

Before it, the designer host knew `TTyForm` and `TATButton`, answered frames with a descriptor that said
`"pixels":false`, and its inspector made up its values; the Design view was a memo of status rows, started
whenever a unit whose lfm mentions `TTyForm` was opened. Every real form was "unresolved".

| Task | What changed | Tests |
| --- | --- | --- |
| 1. A default Designer Profile | The host links TyControls' design-time registration through a minimal IDE bridge and registers the LCL's standard classes: 200 TyControls classes from their palette groups. | `AFormOfTyControlsLoadsInTheHost` |
| 2. Custom roots | The root's ancestor is read from the unit beside the lfm; the host reads the lfm into a design-mode instance of that base class and streams the declared class back. A missing unit, an unknown ancestor and a missing child class each say so. | `TheMainFormLoadsAsItsAncestor`, `AFrameLoadsAsItsAncestor`, `AFormWithoutItsUnitSaysWhy`, `AnAncestorTheProfileLacksIsNamed`, `AMissingChildIsNamedNotTheRoot`, `AChangeKeepsTheDeclaredRootClass` |
| 3. Real pixels, full scene | The root lives in a stage window off-screen; a frame is a BGRA file of the real controls; the scene gives every control its parent, its place in the picture, visibility and z-order. The inspector reads real properties. | `TheFrameIsRealPixels`, `TheSceneGivesEveryControlItsPlaceInTheImage`, `TheFormNeverShowsOnTheScreen`, `TheInspectorReadsTheRealProperties` |
| 4. The Design canvas | `TTyDesignCanvasFrame`: a `TTyPaintPanel` in a `TTyScrollBox` draws the frame with selection handles; a `TTyAlert` carries Preparing, Degraded, Unresolved and stale notices. The scene is decoded and hit-tested in `tyfpcode.design.scene`. | `TDesignSceneTests` (6), `TDesignCanvasTests` (4) |
| 5. Design in the Module tab | `Code \| Design \| LFM`; F12 toggles Code and Design; the designer starts when Design is chosen; a click selects through the host and fills a read-only `TTyValueListEditor` inspector. | `TMainFormDesignTests` (5), three switcher tests in `TMainFormEditorTabsTests` updated to the spec |
| 6. Prove it on TyFPCode | The main form and all 21 frames under `src/ui` open and draw. | `EveryFormOfTyFPCodeOpensAndDraws` |

Mutations, each failing the named test: no default profile (`AFormOfTyControlsLoadsInTheHost`, its RED);
the declared class left unset (`AChangeKeepsTheDeclaredRootClass`, `TheMainFormLoadsAsItsAncestor`); the
stage at 0,0 (`TheFormNeverShowsOnTheScreen`); a hidden control still hit, the shallowest control preferred
(`TDesignSceneTests`); a click that does not select (`AClickSelectsTheControlUnderIt`); Design that does
not start the designer (`ChoosingDesignDrawsTheRealForm`).

Found while doing it: the old host put the form it loaded on the user's screen (F155), and its inspector
answered with placeholders (F156). Measured: loading the main form takes about 0.4 s and painting it 0.1 s
in the Debug host; the host starts on demand, so window creation is untouched.

Tests: 27 new, three switcher tests rewritten for `Code | Design | LFM`; 3589 in all.

**Window check for Phase 1**, in TyFPCode built from `feature/0.9-designer-real-forms`:
1. Open `ide/tyfpcode.mainform.pas`: the tab opens on Code and no designer starts; the switch at the
   bottom left reads `Code | Design | LFM`.
2. Choose Design (or press F12): after a moment the real main form appears, title bar and buttons drawn
   by TyControls; nothing flashes on the desktop or the taskbar. F12 goes back to Code.
3. In Design, click the Search button in the form's title bar: it gets selection handles and the panel on
   the right lists its real properties (Width, Height, Caption...).
4. Open `src/ui/tyfpcode.ui.problemsframe.pas` and choose Design: the Problems frame is drawn, filter box,
   check boxes and all.

## Phase 2 — editing in the designer

Branch `feature/0.9-designer-editing`, 0.9.416.0, stacked on `feature/0.9-tycontrols-4-alpha`. Design:
[`2026-12-23-tyfpcode-designer-editing-design.md`](../specs/2026-12-23-tyfpcode-designer-editing-design.md);
plan: [`2026-12-23-tyfpcode-stage-3-designer-editing.md`](../plans/2026-12-23-tyfpcode-stage-3-designer-editing.md).
The customer asked on 2026-12-22 for a designer as usable as Lazarus's and Delphi's, and left design,
implementation and tests to the implementer until it is.

What there was: a read-only inspector of ten property names, no palette in the window, and change requests
no window path reached. What there is:

| In the window | Is |
| --- | --- |
| Components, right | every component the packages register, by page with its icon, a search box, the last used and the project's frames; placed by a click, by drawing, by double click |
| Object Inspector, left | the component tree, where dragging moves components into or beside others; Properties, Events and Favorites with Lazarus's own property editors behind them, for one component or several; a filter; the handlers that fit an event |
| Canvas | selection, band, eight handles, grid and guidelines with a size hint, keys, cut, copy, paste, delete, tab order, align, size, order, parent, the component's own actions, page tabs, the form's size |
| Anchor editor, Change Class | under the canvas, from its menu; the class of a component changes with its place, handlers and what stands in it |
| Menu editor | under the canvas when a menu is selected, and the menu bar drawn on the form |
| Unit | fields, `uses`, handlers and renames follow the form; the lfm changes only where the design did |
| File menu | New Form, New Frame, New Data Module; New Item adds LCL Form, Inherited Form and LCL Application. A new form joins the `.lpi` and the `.lpr` and opens in Design |
| Designer Packages | the component packages installed in Lazarus, or any `.lpk`, built into a designer of the user's own in the background |

### The ten points

| # | Point | Evidence |
| --- | --- | --- |
| 1 | Every component of a fresh Lazarus and of TyControls can be found and placed | 457 components on the palette's pages and 184 more that come with them, of 14 packages; `EveryPackageRegisters`, and `EveryComponentCanBePlacedShownAndDeleted` places, draws and deletes each one and finds the text as before. One package is left out of the delivered host for its licence (ruling in `current.md`) and can be added |
| 2 | The inspector shows the rows Lazarus's would | the rows come from IDEIntf's `GetPersistentProperties` and the registered editors; `TheInspectorReadsTheRealProperties`, `SeveralComponentsShowWhatTheyShare`, `ASubPropertyIsSet`, `ResettingRemovesTheLine`. A script ran every verb and every dialog property of every component: the editors open, answer and close |
| 3 | Events with fitting handlers; double click makes one | the event tests of `TMainFormDesignEditingTests`; `AnEventIsAssignedCreatedAndCleared` |
| 4 | Components appear in, change in and leave the unit | `TFormUnitTests`, `TDesignerTests`, `ARenamedFormIsFollowedWhenItIsSaved` |
| 5 | The unit compiles | `ManyComponentsWithEveryKindOfEventCompile`: 40 components of 8 packages with a handler for every kind of event, built by lazbuild from the window; `ANewApplicationIsDesignedAndBuilt` |
| 6 | Undo, redo, save, discard | the changes are Document edits; the undo tests of both suites, `NothingIsLoadedWhileDesignIsHidden` |
| 7 | A form read and written keeps its text | 820 forms of Lazarus, its packages and examples and of TyControls' examples were opened and one property set: 798 changed in that one line. The other 22 hold older or hand-written text that the components write anew (SynEdit gutters, a computed scroll bar page, a badge that moves to its target's parent, one file with the same form four times). `EveryFormOfTyFPCodeOpensAndDraws`, `AChangeAndItsOppositeLeaveTheText` |
| 8 | Frames, inherited forms, data modules | `AFormInheritsFromOneOfTheProject`, `ANewFrameIsPlacedFromThePalette`, `ANewDataModuleTakesComponentsThatAreNotSeen`, `AFormInheritsFromAnotherForm`, `FormsThatReferToEachOtherOpen`, `FramesThatHoldEachOtherAreRefused` |
| 9 | A crash, a missing class or invalid text costs no work | `AKilledHostComesBackWithTheWork`, `AHostThatDiesAgainIsLeftAlone` (F161), `TheDesignerIsRestartedByACommand`, `AMissingClassSaysSoAndOffersTheText`, `TextThatIsNoFormIsRefusedWithItsLine` |
| 10 | Quick | see below |

Timings, Debug builds, on the development machine with the designer already running: from the request to the
new picture and rows on screen, best of eight; a drag step is the mean of eighty.

| Operation | Main form | `richedit` example, 446 components | `admin` example, 217 components, 1500 px wide |
| --- | --- | --- | --- |
| Switch from Code to Design, window blocked | 94 ms | 94 ms | 94 ms |
| Form loaded, after the switch | 344 ms | 594 ms | 1187 ms |
| Form drawn, after the switch | 344 ms | 844 ms | 1578 ms |
| Select a component | 31 ms | 47 ms | 31 ms |
| Set a property | 94 ms | 218 ms | 297 ms |
| Create, delete | 109, 125 ms | 234, 234 ms | 312, 296 ms |
| Undo | 157 ms | 438 ms | 906 ms |
| One step of a drag | 16 ms | 14 ms | 18 ms |

The 200 ms of the design hold for the main form and not for the two largest forms of TyControls' examples.

### The picture

The form's picture was compared, pixel by pixel, with the window the same controls paint on the desktop: 45
controls of the LCL and TyControls on one form differ in 1090 of 481 600 pixels, all in the shade of three
list box borders, a form with nested pages, panels and groups in the shine of a progress bar.

### Gate

The gate passed at `fae9b1c` (0.9.416.0, 3810 tests) on 2026-12-23, in one run on an unlocked desktop. The
branch holds the two below it, `feature/0.9-designer-real-forms` and `feature/0.9-tycontrols-4-alpha`, so the
run covers all three. It had passed at `84784e3` (3801 tests) before the anchor editor, Change Class, Favorites
and the hidden components were added, and at `b41d349` (3808) before the checklist below was walked from end to
end in one window, as `TheChecklistIsWalkedInOneGo` does now, down to the built program showing its form. Five runs before and between them failed on one test each. Their reasons
were waits too short for a machine that other builds were using, a window polled too rarely, and a program timed
at its first start; none was in the designer. The search for them found three faults in the product, all older
than the designer and all fixed: a merge that lost its base version (F184) and compilers left running by a
closed window or a stopped build (F185, F186).

### Third-party components

With the pinned configuration, `AChosenPackageBringsItsComponents` builds a designer with a package the
standard one lacks and uses its component on a form. By hand, a designer was built with the 26 component
packages installed in the customer's own Lazarus (JVCL, Virtual TreeView, BGLControls, LNet, ATSynEdit and
others): it was built in 220 s, passed its check, and offered 175 more components. All but three were placed,
inspected and deleted; the three wizard route maps refuse a parent that is not a wizard.

### Found while doing it

F175 to F187 in [`current.md`](../status/current.md), all fixed; F175, F176 and F184 to F186 were in the product before.
Requests R43 to R48 went to [`tycontrols-requests.md`](../tycontrols-requests.md). Controls used for the
first time: `TTyListGroupPanel` as a palette, `TTyTabSet` in the inspector, `TTySearchBox`,
`TTyToggleSwitch`, `TTySpinEdit`, `TTyTreeSelect`, `TTyTransfer`, `TTyAdvancedComboBox`, `TTyGearActivityIndicator`, `TTyEmpty`, `TTyAlert`'s actions.

### Not in this phase

- Several forms side by side; like Delphi, the window shows the form of the active tab.
- A designer with other packages needs the sources of TyFPCode beside it, as Lazarus needs its own to install a
  package. A clone has them; nothing cuts an Artifact yet, and whatever will has to carry them.

**Window check for Phase 2**, in TyFPCode built from `feature/0.9-designer-editing`:
1. File > New Item > TyControls Application, a name and an empty folder: the project opens and its form is
   in Design, with the component tree and properties on the left and Components on the right.
2. Place a few components: click one in the list and then the form; draw a rectangle for another; double
   click a third. Move and size them with the mouse and the arrow keys; the guidelines show when edges meet.
3. Change Caption, Color, Font (the dialog opens over the window), Anchors; select three controls and set
   one property for all. Ctrl+Z steps back through all of it.
4. Double click a button: the unit shows its new handler. Back in Design, the Events page lists it.
5. Place a TMainMenu: the menu editor opens under the form. Add a few items, move them, give one a shortcut. A
   TyControls form shows it through a TTyMenuBar: set its Align to alTop and its Menu, and the form's MenuBar (R48).
6. File > New Form, then Build and Run: the program runs and creates both forms.
7. The box icon beside the search box opens Designer Packages. Move a package you use to the right and
   choose Build Designer; go on working. When it is ready its components are in the list.
8. Open a form of your own with those components and change something; `git diff` shows only that change.
9. Right-click a button: Anchor Editor, then anchor its left side to a neighbour; Change Class makes it a
   TBitBtn, in the unit too. Drag it onto a panel in the component tree.

## After the window check

The customer looked at 0.9.416.0 on 2026-12-23 and found six things. The designer's three are on
`feature/0.9-designer-editing`; the other three are on `feature/0.9-run-and-targets` (0.9.417.0), stacked on it.
Design of those: [`2026-12-23-tyfpcode-projects-targets-run-design.md`](../specs/2026-12-23-tyfpcode-projects-targets-run-design.md).

| # | What the customer said | What there is now | Evidence |
| --- | --- | --- | --- |
| 1 | A TyFPCode Designer window on the taskbar that does nothing | None of the designer's windows has a taskbar button (F188) | `TheDesignerHasNoButtonOnTheTaskbar` |
| 2 | A new TyControls application has a blank form; TyControls registers its own | Application, form, dialog and frame are TyControls' own templates, letter by letter, the program registers the built-in themes; File > New Dialog; LCL Form and LCL Frame stay under New Item (F189) | `TheTyControlsItemsAreTheOnesItRegisters`, `EveryDesignedItemLoadsInTheHost`, `TheChecklistIsWalkedInOneGo` builds and runs one |
| 3 | The title bar should build, run and switch the mode, as in IDEA | Mode and platform lists, Build, Run, Debug and Stop at the right of the title bar. Run and Debug build first when it is needed (F193) | `TMainFormRunBarTests`; seven tests of launching in `TControllerTests` |
| 4 | Do not copy Lazarus's values for a new project | Debug and Release, products in `build/<system>-<processor>/<mode>`, per-monitor high DPI, version, icon, `.gitignore`, a folder of its own. Console, Library, Test, Empty and Package projects are real projects now (F194) | `TNewProjectsTests` creates each kind, builds it in both modes and runs it; `TheModesAreWhatTheirNamesSay` compiles a program that says which checks it has |
| 5 | The project tree should switch between Win32, Win64, Linux x64, Linux ARM64, where there is a cross compiler | *Target Platforms* under each project with every platform that has a compiler and units, the active one bold; a double click switches; the choice is remembered for the project. *Add Cross Compiler...* takes another installation (F191) | `ThePlatformIsChosenInTheTree`, `TheChoiceComesBackWithTheProject`, `AnAddedCompilerOffersItsPlatforms`; `EveryPlatformOfThisMachineBuilds` built Windows 32-bit, Windows 64-bit, Linux x64, Linux ARM64 and macOS x64 programs on the development machine |
| 6 | Properties that refer to components should be red, and the other colours | Red for references, green for what belongs to an object, grey for what cannot be changed, changed values bold and coloured, in both themes | `TheRowsAreColouredByWhatTheyAre` reads the pixels; `ARowKnowsItsLook` |

The programs for Linux and macOS were built, not run: there is no such machine here. A windowed LCL
application was built by hand for all five platforms too, with its packages compiled into a scratch folder; the
first build for a new platform compiles the LCL and takes half a minute to a minute and a half. A library for
Linux does not link with this machine's cross libraries (F195).

Running what was built found one fault that reading the project file had not: the first version of the icon
held small sizes as PNG, which the LCL refuses, so every new application began with an error message.
`AWindowedProgramShowsItsWindow` now starts both kinds of application in both modes.

`TTyMenuButton` is new to TyFPCode. Request R49 asks TyControls for a colour of the name column, which the
inspector sets through a subclass until then.

### Gate

The gate passed at `031d958` (0.9.417.0, 3856 tests, no failure) on 2026-12-23, in one run on an unlocked
desktop. The branch holds the three below it, so the run covers all four.
**Window check:** passed by the customer on 2026-12-23, on 0.9.417.0. **Accepted** 2026-12-23; the four
branches merge in order.

**Window check**, in TyFPCode built from `feature/0.9-run-and-targets`:
1. File > New Item > TyControls Application. The folder follows the name. The form opens with its title bar
   and style controller; the taskbar shows no window of the designer.
2. The green button in the title bar builds and runs it. Its window has the TyControls title bar.
3. Switch Debug to Release in the title bar and run again: `build/win64-x86_64` holds both.
4. In Projects, open Target Platforms. Double click Windows 32-bit and run; double click Linux ARM64 and build:
   the program is in `build/linux-aarch64/Debug`, and Run is grey.
5. Close and open the project: mode and platform are as they were.
6. Select a button in Design: Action and PopupMenu are red; open Font: its rows are green; a changed value is bold.
7. File > New Dialog, New Frame.
8. Make the window narrow: the platform, the mode and then the search box give way, the buttons stay.

## After the merge

The customer went on with 0.9.417.0 on 2026-12-23 and found two things, fixed on `feature/0.9-run-fixes`
(0.9.418.0).

| What the customer said | Why | What there is now |
| --- | --- | --- |
| Run compiles and then says "Build the current source successfully before running it", and nothing runs | The project, `examples/modern/admin` of TyControls, names no program, and TyFPCode did not know Lazarus's rule for that (F196) | The program is found where Lazarus puts it, for every mode. If a build leaves none, the message names the place |
| Why is the button of the right side bar left of Run? | It came back at the place it had when it was hidden (F197) | Side bar, panel, right side, in this order, right of the run bar |

The rule was checked against Lazarus itself: `lazbuild --get-expand-text=$(TargetFile)` was asked for the 656
build modes of the 527 projects under `C:\lazarus` and in the TyControls pin. Before, 249 had no path and 24 a
wrong one; now all agree. A copy of the reported project was built and run from the title bar of the real window.
Each new test failed first: `ThePathIsTheOneLazarusUses`, `AProgramWithoutANameIsFoundAndRun`,
`ABuildThatLeavesNoProgramSaysWhereItLooked`, `TheModeNamesItsPlatform` and `TheLayoutButtonsStandTogether`;
`AProjectThatNamesNoProgramRuns` was added after the fix and covers the same from the window.

**Gate:** the one at `2a61886` (0.9.419.0), run on the branch stacked on this one
([`tycontrols-4d.md`](tycontrols-4d.md)). **Window check:** passed by the customer on 2026-12-23. **Accepted**
2026-12-23.

**Window check**, in TyFPCode built from `feature/0.9-run-fixes`:
1. Open `examples/modern/admin/admin.lpi` of TyControls and press Run: it is built and its window opens. Press
   Run again after closing it: it starts at once.
2. With the form in Design, the title bar ends with side bar, panel and right side, in this order; also after
   changing the window's width and switching between Code and Design.

## Menus, settings, project options and code hints

The customer asked on 2026-12-24 for the menu bar, the project's properties, the IDE's settings and the code
hints, designed and built without stopping for questions. Design:
[`2026-12-24-tyfpcode-menus-options-settings-hints-design.md`](../specs/2026-12-24-tyfpcode-menus-options-settings-hints-design.md),
plan: [`2026-12-24-tyfpcode-menus-options-settings-hints.md`](../plans/2026-12-24-tyfpcode-menus-options-settings-hints.md).
Four stacked branches: `feature/0.9-commands-and-menus` (0.9.420.0), `feature/0.9-settings` (0.9.421.0),
`feature/0.9-project-options` (0.9.422.0) and `feature/0.9-code-hints` (0.9.423.0).

| Before | Now | Evidence |
| --- | --- | --- |
| 26 menu entries without keys, no undo, cut, copy, paste, Save As or recent files | Eight menus from one table, each entry with its key and greyed when it cannot act; a find bar with replace, Go to Line, Back and Forward, Save As, Save All, Close All, Close Project, Rebuild, files joining and leaving the project, About | `TMainFormCommandsTests` (38), `EveryCommandRunsSomething`, `KeysOfTheMenuAreNotRunTwice` |
| Shortcuts were a table beside the registry (F151) | Every key goes through the registry; the Keyboard page records a new one, names who has it, and it works at once and after a restart | `TKeybindingRegistryTests`, `TKeyAssignmentTests`, `TMainFormKeybindingsTests`, `AKeyIsGivenOnTheKeyboardPage` |
| Settings opened a text file | A dialog with 52 settings on eight pages, one for the keys, and a search over all of them; each acts at once | `TMainFormSettingsTests` (31) reads the effect of each, not its value; `TPreferenceTests` |
| Project options needed Lazarus | A dialog with 114 options of the `.lpi` on 16 pages, for one build mode or for all, forms in their order, packages, run parameters; the file keeps every other line | `TLpiValueTests` against Lazarus's own XML writer, over the projects of Lazarus, TyControls and TyFPCode; `TLpiOptionTests`, `TProjectOptionsTests`, `TMainFormProjectOptionsTests`; `LazarusGivesTheCompilerWhatWasChosen` builds with 30 options and reads the switches |
| Completion on Ctrl+Space only, names without types | A list that opens by itself with declarations, keywords and snippets; parameters of a call; Quick Info under the mouse, or the value while debugging; a wave under a syntax error; Complete Code; Declaration or Body | `TMainFormCodeHintsTests` (34) with the real worker, `TCompletionModelTests`, `TParameterTests`, `TLangWorkerTests` |

### Measured

TyFPCode's own main form (13,500 lines) on the development machine, on a hidden desktop, Debug build; the
numbers of the Release build are within a few milliseconds of these.

| What | Budget | Measured |
| --- | --- | --- |
| The members of the controller (348) after a dot, from the last key; 150 ms of it is the rest | 350 ms | 265 to 330 ms; the first time after the project opened 750 to 920 ms |
| All names after a letter, from the last key | 350 ms | 150 ms for keywords and snippets, 310 to 410 ms for the worker's 500 names, so up to 60 ms over |
| A key until its character is painted, with the list open | 16 ms | 10 to 13 ms; the list follows as a step of its own, 11 to 25 ms |
| A key with the hints on, and off | the same | 13.6 ms and 15.5 ms; Release 10.5 ms and 11.1 ms |
| The worker's own time for members, all names, parameters, an explanation | | 40, 110, 30 and 30 ms |

The first version of the list was a second late, and a key with it open cost 80 ms, because its rows were items
of a `TTyListView`. The virtual mode of that control, new to TyFPCode, asks only for the rows it draws. The rest
came from sending the whole unit to the worker at every key and from drawing the list before the character.

### Found while doing it

- Going to another tab and back forgot the caret, the scroll place and the undo of a file (F198). Fixed.
- The language worker counts bytes and the window characters. On a line with Chinese text before the name,
  Go to Definition found nothing and Rename replaced the wrong characters without a word (F199). The worker now
  answers in characters, and Rename refuses when a place does not hold the name.
- A worker that restarted, as it does when a project's packages become known, forgot the questions it had not
  answered yet (F200). They are asked once more.
- Workers that started at the same moment took the same trial file, and one of them then knew no `TObject`
  (F202). Each has its own now.

### The review

Two fresh reviewers read the four branches, one the menus, keys and settings, one the project options and the
hints. They found 8 critical and 26 important defects; each was checked in the code, and all are fixed with a
test. The ones that would have hurt most:

| What happened | Now |
| --- | --- |
| A file that saves itself and cannot be written opened a dialog every 50 ms | It is told once as a notification, and the next change is tried again (`ASaveThatFailsIsToldOnce`, `ARefusedVersionIsLeftAlone`) |
| Reloading files that changed on disk could reload the tab chosen a moment later and lose its edits | Only the file that was looked at is reloaded, in the same step (`ReloadingTouchesOnlyTheFileThatChanged`) |
| The Keyboard page ran the command of a key instead of recording it | The key field keeps its keys (`ARecordedKeyRunsNothing`, with a real key message) |
| Save As on a unit with a form left the old tab showing the new file | The form goes along and the heading is renamed (`SaveAsTakesTheFormAlong`) |
| Removing a build mode from a project with counted lists destroyed its additions and overrides | They stay (`RemovingAModeKeepsTheOverridesOfACountedList`) |
| A hidden message that is no number made the project file unreadable | It is refused with a reason (`OnlyNumbersHideMessages`) |
| Closing the project or opening another dropped unsaved options without a question | It asked, until the options became a dialog, which nothing can close but its own answer |
| A form added while the Forms page had changes was no longer created by the program | Both changes are kept (`AFormThatJoinsMeanwhileIsCreated`) |

Mutations, each failing the named test: nothing is shadowed (`AKeyThatWasTakenIsGoneFromItsOwner`), a jump keeps
the way forward (`ANewJumpForgetsTheWayForward`), line ends always LF (`TheLastLineIsEnded`), the default mode
is not special and the matrix keeps the old name (`TLpiOptionTests`), run parameters make a build old
(`RunParametersOfTheProjectAreUsed`), Enter takes a list nobody saw (`EnterIsNotTakenByAListNobodySaw`), another
tab keeps the hints (`AnotherTabClosesEverything`), a question is asked for ever
(`AQuestionSurvivesAWorkerThatDiesOnlyOnce`), and one for each row of the table above but the sixth. A refused
save that is tried again first passed; `ARefusedVersionIsLeftAlone` was added for it and fails.

Left as they are: F201; jumps move the first of several views.

### Gate

`tools/gate.ps1` passed at git `bc3bfc0`, 0.9.423.0, 4160 tests, 0 errors, 0 failures, on 2026-12-24, on its
second run. The first, at `0d3eb4d`, stopped at the suite: `RecentFilesAreOffered` cut the menu's entries one
character too long, which shows only when an earlier suite left a third recent file. The test now opens a third file
itself, which made it fail alone too, and takes the length from the text it expects. The product did not change.

### The first window check

The customer began the window check of 0.9.423.0 on 2026-12-24 and found five things. All are changed in 0.9.424.0,
each with a test that failed before:

| Found | Cause | Now |
| --- | --- | --- |
| The texts and icons of the title bar were red | A rule for red labels had been put into the middle of the list of selectors that gives the title bar its ink, in both themes (F203). Whole-window pictures hide the title bar behind the caption Windows paints, so nobody saw it | The rule stands by itself; every rule of both themes was compared with `main` (`WhatStandsOnTheTitleBarHasItsInk`) |
| A new form was offered the user's folder although a project was open | The page stayed open from before the project and kept its folder and names (F204) | New is a dialog and starts afresh each time (`NewStartsAfreshEachTime`) |
| A second unit was not called `unit2` | Only forms, frames and the like were numbered (F204) | Plain units too (`ANewUnitOfAnOpenProjectIsNumbered`) |
| Every option had a row of its own | The layout knew one shape | Short options share rows (`ShortOptionsShareARow`), and no page overlaps or cuts anything from 450 to 1700 pixels (`ANarrowPageStacksThem`) |
| Settings, New and the like opened in tabs | The spec asked for it, and the choice had not been put to the customer | Five dialogs with OK or Cancel, by the customer's decision (SCR-12, `TMainFormDialogsTests`) |

Changing the order of the options brought up a write into freed memory that had been there from the start: the
filter of a file option was stored through an address taken before the list grew (F205). It is fixed
(`EveryFileOptionKeepsItsFilter`).

Mutations, each failing the named test: Cancel forgets the keys (`CancelPutsTheSettingsBack`), a refused value is let
through (`OkKeepsTheSettings`, `ARefusedValueKeepsTheDialogOpen`), Cancel keeps the project's options
(`CancelThrowsTheChangesAway`), numbers stand one to a row (`ShortOptionsShareARow`), New keeps its last state
(`NewStartsAfreshEachTime`), a template is not numbered (`ANewUnitOfAnOpenProjectIsNumbered`).

The gate on 0.9.424.0 stopped at `3be33ef` with one failure of 4170, `ChangesOfTheSettingsFileActAtOnce`, and it
was a defect: a change of the settings file met while the window saved its own was written but did not act (F206).
It is fixed, and `tools/gate.ps1` passed at git `e074c5f`, 0.9.424.0, 4173 tests, 0 errors, 0 failures, on
2026-12-24. Only documents changed after it. The branch holds the three below it, so the run covers all four.
**Second window check:** passed by the customer on 2026-12-24, on 0.9.424.0. **Accepted** 2026-12-24; the four
branches merge in order.

**Window check**, in TyFPCode built from `feature/0.9-code-hints`, 0.9.424.0:
1. Open each menu: entries show their keys, and what cannot be done now is grey. Edit > Undo, Cut, Copy and Paste
   work in the editor, in a search box and in the designer. The title bar is not red, in both themes.
2. Ctrl+F and Ctrl+R in a unit: the count, next and previous, replace all, one undo. Ctrl+G asks for a line;
   Alt+Left goes back.
3. Tools > Settings (Ctrl+,) opens a dialog: change the font size, the line numbers and the theme; each acts at
   once. Cancel takes all of it back. Change them again and choose OK. Restart: the values are still there.
4. Settings, Keyboard: give Build another key by pressing it in the field, use it, reset it.
5. Project > Project Options (Ctrl+Shift+F11) in one of your projects: change the title, a define for one mode and
   a check for all modes, choose OK, build. Open the project in Lazarus: it shows the same.
6. Project Options, Run: give parameters and run a program that shows them.
7. In a unit type `Self.` and wait a moment: the list opens. Choose a method with parameters by Enter: its
   parameters are shown. Rest the mouse on a name: its declaration and comment appear.
8. Declare a method in a class and press Ctrl+Shift+C: its body is there; one Ctrl+Z takes it back.
   Ctrl+Shift+Up goes between declaration and body.
9. Leave out a `;` and wait: the place is underlined, and the mouse tells why.

## After the merge: icon sizes

With the approval of 0.9.424.0 the customer said on 2026-12-24 that the icons look out of proportion, those of the
title bar and of the menus above all. Measured in the real window, they were (F207). The customer saw a picture of
two ways to draw the menus and chose the icons of 14 px. Branch `feature/0.9-icon-sizes`, 0.9.425.0.

| Where | Before | Now |
| --- | --- | --- |
| Build, Run, Debug, Stop and the layout buttons of the title bar | as high as the bar allows, 21 px of ink | 16 px, as on the activity bar |
| Menus | 16 px in rows of 20 px, 1 to 2 px from the text | 14 px in rows of 22 px, at least 4 px from the text |
| All other icon buttons | 10 to 16 px by the button's height | 14 px |

The first way to do it asked the shared icon list for the smaller size, and the first menu to open took 90 ms instead
of 17, because the icons were drawn at that moment. The menus have a list of their own now, drawn while the window is
built: 16 to 18 ms again.

Each new test failed first: `EveryDesignedIconNamesItsSize` reads every form file in the program,
`IconsHaveOneSizeForTheirPlace` walks the window, `AMenuLeavesRoomAroundItsIcons` measures the pixels of the Edit menu
in both themes. Mutations, each failing the named test: a size taken out of a form file, the size taken out of the
buttons made in code, the old slot, the old row height, icons of 16 px.

The gate ran at `5432f38` on 2026-12-25 and did not pass in one piece. Its suite passed on the real desktop, 4176
tests without a failure. The next step asked the new program for its version, and it ended with code 217, which is
an exception nobody caught (F208). The gate threw the message away. The same program answered 626 times out of 626
afterwards, eight at a time, and every step of the gate but the suite passed when run again. The gate now prints
what a failed program said. The full gate of the branches stacked on this one covers it again.

**Window check**, in TyFPCode built from `feature/0.9-icon-sizes`, 0.9.425.0:
1. The title bar: the icons are as big as those on the left side; both themes.
2. Open the menus: icons and texts stand apart, rows are not crowded.
3. The small buttons of the find bar, the Explorer, Projects, Run and Debug, Terminal, Problems, the designer and the
   settings rows: one size, nothing cut off.

## The daily gaps to Delphi and Lazarus

The customer asked on 2026-12-25 for a list of what TyFPCode lacks against Delphi and Lazarus, and then for all of its
daily gaps and its high priorities, sixteen items, without stopping for questions. Design:
[`2026-12-25-tyfpcode-daily-gaps-design.md`](../specs/2026-12-25-tyfpcode-daily-gaps-design.md), plan:
[`2026-12-25-tyfpcode-daily-gaps.md`](../plans/2026-12-25-tyfpcode-daily-gaps.md). Five branches stacked on
`feature/0.9-icon-sizes`: `feature/0.9-editor-essentials` (0.9.426.0), `feature/0.9-symbols-and-uses` (0.9.427.0),
`feature/0.9-git-daily` (0.9.428.0), `feature/0.9-debugger-daily` (0.9.429.0) and
`feature/0.9-groups-packages-tests` (0.9.430.0; 0.9.431.0 with the fixes of the review).

| # | Before | Now | Evidence |
| --- | --- | --- | --- |
| 1 | Only UTF-8 could be edited | UTF-8, UTF-16, the system's code page and fifteen others are read, edited and saved as they were; Reopen with and Save with on the status bar | `TEncodingsTests`, `AGbkFileOpensAndSavesInGbk`, `ALostCharacterRefusesTheSaveAndNamesItsLine`, `MarksAndEncodingsComeBackAfterARestart` |
| 2 | No folding | Sections, classes, routines, blocks, regions and conditions fold, forms and the web formats too | `TFoldsTests`, `TMainFormEditorDeskTests` |
| 3 | No bookmarks | Ctrl+F11, ten numbers, a list in the Explorer; they move with their lines | `TLineMarksTests`, `ABookmarkMovesWithItsLine` |
| 4 | Plain text only, no replacing in files | Regular expressions in both, masks, replace in files with a preview, check marks and Undo | `TFindTests`, `ReplacingInFilesChangesOpenAndClosedOnes`, `UndoPutsTheFilesBack` |
| 5 | A missing unit was typed by hand | Alt+F11 or the menu of the problem | `TheUnitIsAddedInOneUndoStep`, `AProblemOffersTheMissingUnit` |
| 6 | Only names of the open file | Ctrl+T over the whole workspace, from an index of our own | `TSymbolIndexTests`, `TMainFormSymbolsTests` |
| 7 | No difference view | Two sides in a tab, words marked, one change staged or taken back | `TComparisonTests`, `ChangesAreSteppedAndStagedFromTheTab` |
| 8 | Commit only | Fetch, pull, push, branches, history, file history, blame | `TRepositoryDeskTests` against real repositories, `TMainFormGitTests` |
| 9 | A breakpoint was a red dot, gone after a restart | Condition, count, on and off, a list, kept with the session | `AConditionStopsOnlyWhenItHolds`, `AConditionIsSetInTheDialog`, `BreakpointsAndWatchesAreKept` |
| 10 | One expression at a time | A list of watches for the chosen frame | `WatchesAndVariablesAreChangedInTheView` |
| 11 | A breakpoint had to be set and taken away | F4, also from the start | `RunToCursorStartsTheProgramAndStopsThere` |
| 12 | Values could only be read | F2 or a double click writes them, and the adapter reads them back | `ValuesAreChangedAndReadBack`, `ValuesThatCannotBeChangedSayWhy` |
| 13 | Every raised exception stopped the program | A switch and a list of classes; Ignore stands beside the exception | `IgnoredExceptionsAndTheirDescendantsDoNotStop`, `AnExceptionIsIgnoredFromItsBanner` |
| 14 | A project group could only be opened | New, add, remove, move, close, from the tree and the menu | `TLpgTextTests` with Lazarus's own reader, `TMainFormGroupTests` |
| 15 | A package could only be looked at | Options, description, files, requirements, compile | `TLpkOptionTests`: every option of the packages of Lazarus and of ours set and set back leaves the file; `APackageIsCompiledFromTheMenu` |
| 16 | Tests ran in a terminal | A Testing window that finds, builds, runs and debugs them | `TTestSessionTests` against a real program that passes, fails, errs and dies; `TMainFormTestingTests` |

### Measured

The project group of TyFPCode itself with its main form (14,000 lines), on the development machine, on a hidden desktop,
Debug build:

| What | Budget | Measured |
| --- | --- | --- |
| Folds of the main form after a change, from the last key; 300 ms of it is the rest | 400 ms | 390 to 420 ms, so up to 20 ms over |
| The first index of the workspace after the group opened, in the background | 10 s | 2.4 to 2.7 s |
| A key in Go to Symbol until the list shows its hits | 100 ms | 31 ms; the first one after the program started 141 to 156 ms |
| The difference of the main form with two changes, in the background | 500 ms | 282 ms |
| The tests of TyFPCode found in its sources, in the background | none | 1.7 to 1.9 s for 4488 tests |
| The same asked from the test program itself | none | 0.4 to 0.5 s |

The window went on in 16 to 32 ms steps meanwhile, but in about one of four runs it stood still once, for 0.5 to 1.5 s
(F215). That is the machine and not the program: the processor stays on one ordinary instruction while its clock goes on, at
a different place each time, and a program of fifty lines that only counts and allocates memory stands still in the same
way, up to eight times in 25 s. The development machine is a virtual one. Before this round 1 of 15 runs did it, because
less work ran beside the window. Opening the first form of a project still takes 0.6 s in one piece, as before the
round: the icons of the designer are drawn then.

### Found while doing it

- An edit of several files at once (rename, add a unit, replace) wrote LF into files whose lines end in CR LF, and
  when one file could not be written the others stayed changed (F209). Both are fixed: a file keeps its ends, and
  all files are changed or none.
- At a raised exception the first frame of the stack is the run time library, which has no source and no variables, so
  the view was empty (F210). The first frame with a source is chosen now and stands bold in the stack.
- FpDebug reports a failure for a write that succeeded. The adapter writes through the process and reads the value back.
- Opening a second project group left the first one loaded. It is closed now.
- `for X in ['a', 'longer']` in FPC cuts every string to the length of the first, so several older tests compared cut
  names (F211). They loop over whole strings now and pass.
- `TTyAlert` leaves its title one word of room in a narrow side bar (R55), and a `TTyStringGrid` brings twelve
  components with it, a memo among them (R56). The banner puts the class of the exception into the message, and the
  watches are a `TTyValueListEditor`.

### The review

Two fresh reviewers read the five branches, one the editor, the symbols and Git, one the debugger, the groups, the
packages and the tests. They found 3 critical, 24 important and 18 minor defects. Each was checked in the code, and all
but the ones named below are fixed, with a test that failed first except where none of ours can bring the case about: two
programs that take the same temporary name, a file that cannot be read between two reads, and 32-bit programs. The ones
that would have hurt most:

| What happened | Now |
| --- | --- |
| Merging a file in GBK or UTF-16 lost its characters or wrote another encoding | The three sides are read and the result is written in the file's own encoding (`TMergeTests`, `TReconcileTests`) |
| Any Git command crashed while a form was open in the designer | There is no caret there, and nothing asks for one (`TheCommandsWorkWhileAFormIsDesigned`) |
| Staging one line of a file whose index holds CR LF changed the ends of every line | The index keeps its ends (`StagingKeepsLineEndsThatAreInTheIndex`) |
| With a folder inside a repository open, every difference was empty | The repository around the folder is used (`AFolderInsideARepositoryShowsItsDifferences`) |
| Replace in Files could write the replacement typed before the last one | Nothing is replaced until the hits show the present text (`NothingIsReplacedWhileTheSearchRuns`) |
| Closing the window killed a pull without a question | It is named in the question (`ClosingAsksWhileGitWorks`) |
| A file changed in two places at once, as Complete Code does, moved the bookmarks between them to wrong lines | Marks find their lines by the text around them (`TwoChangesAtOnceKeepTheLinesBetween`) |
| A running test program stayed behind when the window closed | It ends with the window (`TheProgramEndsWithItsSession`) |
| A test program that wrote anything after its list, as heaptrc does, had no tests | What follows the list is left out (`WhatFollowsTheListIsLeftOut`) |
| The buttons for the selected test stayed grey | They follow the selection (`TheButtonsFollowTheSelection`) |
| Project groups of older Lazarus versions, whose targets are numbered from 0, were read as empty and written wrongly | Read and written as Lazarus does (`GroupReadsTheNumberedTargetsOfOldFiles`, `LazarusReadsWhatIsWritten`) |
| A pointer could not be set to `nil`, and a field of a bit-packed record took its neighbours along | Pointers take `nil`, an address or another pointer; packed fields are refused (`PointersSetsAndBytesAreChanged`, `APackedFieldIsNotChanged`) |

The suite of the debug adapter was run once with a 32-bit program, made by a compiler that not every machine has, so
this is no permanent test: 21 of its 29 tests failed, because the loader of a 32-bit program breaks once by itself and
the adapter took that for a breakpoint (F212). It is passed over now, and all 29 pass.

Left as they are:
- Replacing in 300 closed files takes about 1.3 s in which the window stands still.
- A regular expression that backtracks without end keeps a thread of the lowest priority busy until the window closes,
  one more for each change of the text while it is searched. The window stays usable.

### Mutations

57 places were changed one at a time, 27 of them in the fixes of the review, and 54 made the named test fail. Of the
other three:
- Two tests proved too little and were made stricter. A job that was overtaken before it ran hid that running ones were
  not cancelled (`AJobIsOvertakenAndAbandoned` waits until it runs now, and fails with the change). Names that begin with
  a dash could be given to a branch (`ANameGitRefusesIsNoBranch` asks Git about each name).
- One change did the same as the code it replaced. With the code from before the fix the test fails.

### Gate

`tools/gate.ps1` passed at git `a2e4c15`, 0.9.431.0, 4489 tests, 0 errors, 0 failures, on 2026-12-25, on its second
run. Only documents changed after it. The branch holds the five below it, so the run covers the icon sizes and all of the
daily gaps.

The first run on 2026-12-25, at `98010df`, stopped at the suite with 2 failures of 4489. Both were faults of the tests:
- `ASideInAnotherEncodingIsRefused` gave the merge a side in GBK as a literal, which the compiler may turn into UTF-8
  first, so there was nothing to refuse. The bytes are put there directly now.
- `AChangedProgramIsAskedAgain` built, changed and built its program within two seconds. FPC tells files apart by times of
  two seconds and kept the old unit; tried with FPC alone, a change in the same slot of two seconds is not seen and one
  in the next slot is. The sample is a minute older now.

**Window check**, in TyFPCode built from `feature/0.9-groups-packages-tests`, 0.9.431.0. It holds the icon sizes of
0.9.425.0 too, so the three steps above can be done in the same window.
1. Open a source file in GBK, add a Chinese comment, save it, and open it in Lazarus or Notepad: nothing is garbled.
   The status bar names the encoding, and a click on it changes it.
2. Fold a routine at its `-` in the gutter and open it again. Set a bookmark with Ctrl+F11, insert lines above it:
   it moves along. The Explorer lists it.
3. Ctrl+Shift+R: replace a name in several files, take one hit's check mark away, replace, and take it back with Undo.
4. Ctrl+T: type part of a class name of another file and go there. Put the caret on a name whose unit is missing and
   press Alt+F11: the unit joins `uses`.
5. In a Git repository: double-click a changed file in Source Control, step through the changes, stage one of them.
   Click the branch on the status bar. Open the history, and the blame of a file.
6. Debug a program: F4 runs to the cursor. Add a watch, change a variable by a double click. Right-click a breakpoint
   for its condition. When an exception stops the program, Ignore goes on and does not stop there again.
7. In Projects make a project group, add a second project, move it up and take it out again.
8. Open the options of a package, add a file, choose OK, and compile it from the menu. Lazarus opens it as before.
9. Open a project with FPCUnit tests and the Testing window: Run All, then double-click a failed test, then debug it.

### The first window check

On 2026-12-25 the customer did not pass 0.9.431.0. All of it is changed on `feature/0.9-daily-use-fixes`, 0.9.432.0:

| Found | Now |
| --- | --- |
| Completion offered names of the run time library and not the local variables and class members (F216) | The names near the caret are there at the first letter, before all others |
| Another project left the files and the Git history of the old one (F217) | The old project is left first; one made while a group is open joins it |
| The Terminal opened with an error (F218) | A shell starts by itself; the arrow beside New offers every shell found |
| Two splitters at the left and one above the status bar (F219) | One edge for each bar |
| "The debugger is a toy" (F220) | See below |

### A debugger that opens values

The customer chose the side bar for it and approved
[`2026-12-25-tyfpcode-debugger-design.md`](../specs/2026-12-25-tyfpcode-debugger-design.md) on 2026-12-25.
Its plan is [`2026-12-25-tyfpcode-debugger.md`](../plans/2026-12-25-tyfpcode-debugger.md).

**Measured** in a Debug build with the customer's example, a `TTyButton` behind `Sender: TObject`, driven by the timers
of the window, worst of two runs:

| Operation | Limit | Measured |
| --- | --- | --- |
| From a step to the new values, ten locals | 100 ms | 79 ms |
| Opening the button, its fields | 100 ms | 56 ms |
| Opening its properties | 200 ms | 56 ms |
| A step with both open | 200 ms | 139 ms |
| The window's own work for one answer: rebuilding the tree and painting it | 10 ms | 4 ms |
| Opening an array of a million elements | 100 ms | 46 ms |

The first version took 338 ms for the properties and 509 ms for the step. The adapter evaluated an expression for each of
142 properties; it looks at the members of the object once now.

Four sessions at once, 64 and 32 bit and with the older format of debug information, answered 396 questions, among them
48 for a function that raises and 12 for one that never returns. Six sessions gave up 84 calls that never return. Each
program had its values afterwards and ran to its end.

**The review** by a reader who had not seen the code before named 3 critical, 12 important and 8 minor points. Changed:

| Found | Now |
| --- | --- |
| Fields of an object behind an interface variable were read and written at a wrong address | Lines are found by where they stand, and an expression with a cast is led to the object (`AnObjectBehindAnInterfaceHasItsOwnFields`) |
| An edit outlived its line and could write to another variable | It ends with the values it belongs to; a watch goes on being typed (`AnEditEndsWithWhatItEdits`) |
| A call that could not be set up was taken for the end of the program | It is refused, and the program stays usable. No test: it needs a function more than 2 GB away |
| Breakpoints of the old project stopped the new one | They leave the debugger with their project (`ABreakpointOfTheOldProjectIsNotSentForTheNew`) |
| What an object behind a property holds could not be opened or changed | It can (`AnObjectBehindAPropertyOpens`) |
| Properties that are records or events did not open | They do when they read a field (`APropertyThatIsARecordOpens`) |
| No property could be read at an exception, nor in a caller's frame | Both work; the registers of the innermost frame are used and the stack is aligned (`PropertiesAreReadWhereAnExceptionStopped`, `PropertiesAreReadInACallersFrame`) |
| The fields of a specialised generic class were missing without a word | They are shown, and a class without debug information says so (`ASpecialisedClassShowsItsOwnFields`) |
| Resetting the layout lost the width of the debugger | It gets its first width back (`TheDebuggerHasItsOwnWidth`) |
| A watch with a format could not be changed, and `,x` showed 16 digits for small types | Both work (`AFormattedValueCanBeChanged`) |
| F2 and Ctrl+C stopped working after the context menu | They work again (`TheMenuLeavesItsShortcutsAlone`) |
| Ctrl+F5 did nothing visible while another view was in front | The debugger comes forward (`AWatchIsTypedInTheViewItOpens`) |
| A step waited for all values asked for before it | They are let go (`WhatWaitsForAStepIsLetGo`) |
| Names of properties could be lost for the session when a step was faster | They are told again at the next stop. No test: the moment cannot be arranged |
| A read that was refused was asked again without end | It is asked once (`ARefusedReadIsNotRepeated`) |
| Another frame marked watches as changed; the call stack outlived its program; properties with an index showed an error | Changed (`AnotherFrameMarksNothingAsChanged`, `AnEditEndsWithWhatItEdits`, `AnIndexReachesTheReadFunction`) |

Left as they are: F222 to F225.

**Mutations:** 30 places of this branch were changed, ten at a time and each with a test of its own, and the named test
of each failed. Two tests had proved too little and were made stricter: `ABreakpointOfTheOldProjectIsNotSentForTheNew`
debugs once before the project changes, since the debugger does not know a breakpoint before that, and
`GitFollowsTheProject` looks at the history right after the change, before the other repository is read.

Found while doing it, besides F221: a line that was scrolled out of sight could not be edited, by F2 or Ctrl+F5.

**Second window check**, in TyFPCode built from `feature/0.9-daily-use-fixes`, 0.9.432.0:
1. Open a project and type the first letter of a local variable or of a field of the class: it stands at the top.
2. Create another project: the files, the Explorer and the Git history of the first one are gone.
3. Click Terminal: a shell runs. The arrow beside `+` lists the shells; choose another one.
4. Look at the edges of the side bar and the panel: one place to drag at each, none above the status bar.
5. Set a breakpoint in the click handler of a button and debug. In Locals open `Self` and `Sender`: Properties, the
   fields, the ancestors. Find `Caption`. Drag a column, double-click its divider, scroll sideways, drag the bar.
6. Right-click `Sender`, View As, choose a class or Other Type.
7. In Watch type `Sender.Caption` and `TTyButton(Sender).Width * 2`. Step: what changed is red and what was open stays
   open. Change a number with F2.
8. Rest the pointer on `Sender` in the editor and open it there. Press Ctrl+F7 on an expression.
9. Double-click a line of the Call Stack: Locals show the variables of that routine.

### The gate of 0.9.432.0

`tools/gate.ps1` ran at git `1bdb87a` on 2026-12-25 for 64 minutes, beside other sessions' builds, and stopped at the
suite: 4614 tests, 0 errors, 19 failures. No fault of the product was among them:
- 16 followed from `TMainFormShellTabTests`, which chose a shell, left the terminal in front and did not put the settings
  back. The gate runs all suites in one process, so later ones began with that. Run by itself each suite passed, which
  had hidden it. The suite puts them back, the test program begins without old settings, and `TLeftoverTests`, the last suite,
  fails when any suite leaves some. Looking for more, test by test, found `TMainFormTerminalLinkTests` and
  `TSplitViewTests`, which left recent files behind; both put the settings back now.
- `AReopenedFlowResumesAnUnfinishedDeploy` expected a hook to be still running that had ended meanwhile. With a pause of
  three seconds before the flow is opened again the old test fails with the same message. The hook waits for the test now.
- `ALongRoutineIsReadInTime` (47 ms of 40) and `FourThousandProblemsRerenderInsideAPoll` (359 ms of 250) lost time to the
  other builds. Tests with such narrow limits count the fastest of up to five runs; on the busy machine these are 15 ms
  and 109 ms.

The 19 passed afterwards in one process and in the order of the gate, together with the shell tabs and the new suite.
What the gate does after the suite was not reached in this run. A rehearsal of it earlier that day passed up to the
rule about memos, which found one; that is corrected, and the rules from there on pass by themselves.

Ruling: the gate is not run again for this version — the customer decided so on 2026-12-25, since the next features
bring a gate of their own — cost if wrong: a fault that only the whole run shows is found one round later.

The customer passed the second window check of 0.9.432.0 on 2026-12-25, and with it the icon sizes and the daily gaps.
The seven stacked branches merge in order.

## Steering a stopped program

On 2026-12-25 the customer asked for the four things the debugger of 0.9.432.0 lacked, all together: threads, restarting,
moving the next statement and changing strings. They approved
[`2026-12-25-tyfpcode-debugger-control-design.md`](../specs/2026-12-25-tyfpcode-debugger-control-design.md) that day, with
the threads inside the Call Stack and with properties changed through their write functions. Plan
[`2026-12-25-tyfpcode-debugger-control.md`](../plans/2026-12-25-tyfpcode-debugger-control.md), branch
`feature/0.9-debugger-control`, 0.9.433.0.

| Promise of the design | Where it is tested |
| --- | --- |
| Threads in the Call Stack, frames of each, steps in the one looked at | `TDebugThreadTests`, `TCallStackTests`, `TMainFormThreadTests` |
| The arrow, the menus of the gutter and the editor, `Ctrl+Shift+F10`, refusals with their reason | `TDebugMoveTests`, `TTryBlockTests`, `TMainFormNextStatementTests` |
| Restart Debugging, after a build, for a test as that test | `TMainFormRestartTests`, `ADebuggedTestIsRestartedAsThatTest` |
| Strings of every kind and properties, long texts whole | `TDebugTextTests`, `TTypedTextTests`, `TMainFormChangeTests` |

The adapter suites run with a 64-bit and with a 32-bit program, and the older format of debug information has its own.

### Measured

In a Debug build, in the window, with the program of the tests; for the threads a program with twenty of its own. Worst
of two runs:

| Operation | Limit | Measured |
| --- | --- | --- |
| The threads of a program with twenty, with their places | 100 ms | 62 ms |
| The frames of one thread | 50 ms | 45 ms |
| From dropping the arrow to the new line | 100 ms | 46 ms |
| Changing a string | 100 ms | 64 ms |
| Restarting without a build, until the program runs | 1 s | 0.49 s |
| A step while twenty threads run | 79 ms | 53 ms |

A change took 190 ms at first, because its answer waited for the slow timer of the window. A step costs the adapter 5 ms in
an LCL program, 3 ms more than before, since it looks up where an exception would land.

### Found while doing it

- The answers of 0.9.432.0 garbled values outside ASCII (F226).
- F2 did nothing after a click on a name (F228); TyControls is asked for it in R60.
- Step Over passed `finally` blocks, went back to `begin` at the end of routines with strings, and let the program run on
  after an exception (F229). The plan had only the second of them; the others were seen while it was looked into.
- The code editor had only the bare menu of ATSynEdit. It has one of its own now, since the design puts the next statement
  there.

### The review

Two readers who had not seen the code before, one for the adapter and one for the window, named 2 critical, 7 important
and 15 minor points. All are changed:

| Found | Now |
| --- | --- |
| Changing a `const` string parameter released the text of the caller | A parameter gets a text of its own and the old one is left alone (`AParameterLeavesTheTextOfItsCaller`); a `WideString` parameter is refused |
| Moving from `begin`, or to it, broke the stack of the routine | From there its beginning is finished first; `begin` is refused and not offered (`ARoutineThatHasJustBegunIsWhole`, `TheBeginningIsRefused`) |
| A 64-bit program could be led into an `except` block and ended | Refused, both ways (`AHandlerIsRefused`, `OnlyHandlersCountForABroadProgram`) |
| Public properties of type `Double` and `ShortString`, and `Int64` in 32-bit programs, wrote garbage | The first is passed as the function expects it, the others are refused (`DeclaredPropertiesOfEveryKindAreChanged`, `BroadNumbersReachTheirFunctionOrAreRefused`) |
| A Stop in the middle of a step could be lost | It is remembered for the next run. 72 stops at every quarter of a millisecond of a step all ended the program |
| In a file changed since the build the arrow went to another statement than the one shown | Refused with the reason (`AChangedSourceIsRefused`) |
| Restarting while a build runs ended the program and started none | It waits for the build (`ItWaitsForABuildThatRuns`) |
| The menu of the editor was missing | See above (`TheEditorMenuMovesToTheClickedLine`) |
| A request for an old stop was carried out at the next one | Refused (`AnOldRequestMovesNothing`) |
| After an exception another thread could not be stepped or moved | It can (`AnotherThreadMovesAndStepsAtAnException`) |
| Stepping out of a `finally` block stayed in the routine | It leaves the routine (`SteppingOutAfterAnExitLeavesItToo`) |
| A refused move could empty the call stack and leave values unread | Both are asked for again. No test: it needs requests that are still waiting |
| A double click on an open thread closed it; one while the program runs went to a wrong place | Changed (`ADoubleClickLeavesAThreadOpen`, `WhatRunsGoesNowhere`) |
| Values of two threads were marked as changed; the text window could write into another frame | Changed (`AnotherThreadMarksNothingAsChanged`, `ATextOfAnotherFrameIsOnlyShown`) |
| A start by hand did not end the wish to restart; a line of another file was refused without a word; below the text the gutter meant the last line; a drag without its button went on | Changed (`AStartByHandForgetsIt`, `ALineOfAnotherFileIsRefusedAloud`, `TheGutterBelowTheTextIsNoLine`, `AMoveWithoutTheButtonLetsItGo`) |
| The class of a thread could get lost; `#10` was refused for a `Char` | Changed (`ACharacterIsTypedByItsNumber`; the first has no test) |

One more was found while these were changed: a line inside a statement of several lines could be chosen, and the program
went on in the middle of it. It is refused now (`ALineInsideAStatementBeginsNone`, `ALineInsideAStatementIsRefused`).

Left as they are: F222 to F225 and F227.

### Mutations

36 places of this branch were changed, five to nine at a time and each with a test of its own, and the named test of each
failed. Two tests had proved too little and were made stricter: `ItBeginsAnewAtTheSameBreakpoints` lets the program run to
its end now, where a wish that was not taken back starts it again, and `ALongTextKeepsItsLines` looks at the lines shown.

### Gate

Started at `18859b1` on 2026-12-26 at 14:41. Its result is recorded after the merge.

Ruling: the branch merges before its gate has ended and before a window check is reported — the customer asked for it on
2026-12-26 — cost if wrong: a fault that the gate or the window shows is corrected on a branch after the merge, and
`main` carries it until then.

### Window check

In TyFPCode built from `feature/0.9-debugger-control`, 0.9.433.0:
1. Debug a program with threads. In the Call Stack each thread has a line; open one, double-click a frame: Locals show its
   variables and the line above names the thread.
2. Drag the yellow arrow to another line of the routine and step on. Drag it to another routine: the pointer refuses.
   `Esc` while dragging leaves it. Try `Ctrl+Shift+F10` and the menu of the right mouse button in the text.
3. Change something in the source while it is stopped and press `Ctrl+Shift+F5`: it builds and stops at the same breakpoint.
4. In Locals open `Self`, Properties, choose `Caption`, press F2 and type a new text: the window shows it. Do the same in
   Watch and in Evaluate (`Ctrl+F7`).
5. Press F2 on a text longer than its line: it opens whole. Change it there.
6. Press F8 through a `try..finally`: it stops in the `finally` part. Press F8 at an exception: it goes to its `except`.
