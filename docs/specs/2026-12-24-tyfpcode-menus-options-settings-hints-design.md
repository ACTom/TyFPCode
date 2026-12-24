# Menus, project options, settings and code hints — design

**Goal:** the customer asked on 2026-12-24 for the menu bar, the project's properties, the IDE's settings and
the code hints to be designed and built, without stopping for questions. The measure is the one they gave the
designer: as usable as Delphi and Lazarus.

**Authority:** product spec §16 (commands), §17.8 and §25.8 (completion, signature help, Quick Info), §24.9 and
§24.11 (Command Center, settings, keybindings), §32.10 (scopes), §33.2 to §33.6 (feature audit), and the
workbench shell design.

## What is there today

- The menu has 26 entries. No undo, cut, copy or paste, no Save As, no recent files, no way to a tool window.
  No entry shows its key, and none is greyed when it cannot act.
- Commands live in four places: the menu, the Command Center's list, a chain of `if` in `RunCenterCommand` and
  a table of keys in `DispatchBoundKey`. The registry of key bindings is only shown, not obeyed (F151).
- Settings opens `user-settings.cfg` as text. Seventeen things are kept there, and none has a page.
- A project's options cannot be seen or changed. Lazarus is needed for a title, a version, a define or a
  required package.
- Completion opens on Ctrl+Space only. It lists names with the kind of declaration, cut at 200, without types,
  parameters, keywords or snippets. There are no parameter hints, nothing shows under the mouse, and no
  command completes a class.

## Approaches

| Question | Considered | Chosen |
| --- | --- | --- |
| Where commands live | (a) `TActionList`; (b) the registry the Command Center already has, extended by what runs, a check mark and an icon | (b): it has no LCL, the spec's stable IDs, and reasons for what is disabled |
| Settings and project options | (a) two dialogs like Lazarus's; (b) one options page in the editor area, fed by a list of described options | (b) at first, because §24.11 asked for one searchable view with the same pattern for both; since SCR-12 that view stands in a dialog |
| Writing the `.lpi` | (a) load and save its DOM; (b) change the text of the lines that differ | (b): a file of the user's keeps its order, comments and line ends, as `lpitext` already does |
| Hints | (a) ATSynEdit's completion form; (b) a frame of ours beside the caret, fed by the language worker | (b): §25.8 rules (a) out |

## 1. Commands and menus

**One list of commands.** `TTyCommandRegistry` keeps for each command its ID, title, category, icon, whether it
can act now with the reason when it cannot, whether it is checked, and the method that runs it. The menu, the
Command Center, the keys, the Manage gear and the title bar's buttons all go through it.

**Keys obey the registry.** A key press looks up the binding that is in force for the place the focus is in:
`editor` means a code editor has it, empty means everywhere. The user's binding replaces the default one, so the
old key stops working. A command that cannot act leaves its key to the control. In the terminal only the chords
`TerminalPassesShortcut` passes are looked up. The form no longer answers menu shortcuts itself: they are shown,
and the registry runs them.

**The bar.** Eight menus, in the order of Lazarus and Delphi:

| Menu | Entries |
| --- | --- |
| File | New (Project or Item, Unit, Form, Dialog, Frame, Data Module), Open, Open Recent, Save, Save As, Save All, Reload from Disk, Close, Close All, Close Project, Export as Lazarus Template, Exit |
| Edit | Undo, Redo, Cut, Copy, Paste, Select All, Toggle Comment, Indent, Unindent, Duplicate Line, Delete Line, Move Line Up and Down, Uppercase, Lowercase, Suggest, Parameter Hints, Quick Info, Complete Code |
| Search | Find, Find Next, Find Previous, Replace, Find in Files, Go to File, Go to Line, Go to Definition, Declaration or Body, References, Rename, Back, Forward, Next and Previous Problem |
| View | Command Center, the side windows, the panel's pages, Object Inspector, Components, Form or Unit, Editor (wrap, line numbers, white space, minimap, zoom, split), Appearance (bars, theme, moving a window, Reset Layout), API Explorer, Notifications |
| Project | New, Open, Add File, Remove File, View Source, Build Mode, Target Platform, Add Cross Compiler, Startup Project, Project Options |
| Run | Run, Debug, Pause, Stop, the steps, Toggle Breakpoint, Build, Rebuild, Build All, Run Parameters, Run Profile, Deploy |
| Tools | Terminal, Tasks, Toolchain, Designer Packages, Restart Designer, Keyboard Shortcuts, Settings, Open Settings File |
| Help | Welcome, Keyboard Shortcuts, About |

The menu is described by a table in `src/app` and drawn by `TTyMenuBar`. Each menu asks for the state of its
commands when it opens. Recent files, build modes and platforms are lists filled at that moment.

**What the entries need and did not exist.** A find bar with case, whole word, previous, next, a count and
replace; Go to Line in the quick pick; back and forward over the places the user jumped from; Save As, Save All,
Close All and Close Project from the window; adding a file to the project and taking one out; Rebuild; an About
box.

Ruling: the keys are Lazarus's where Lazarus has one, as the workbench's already are, and VS Code's otherwise —
cost if wrong: one table to change, and the user can change each of them.

Ruling: chords are single strokes; ATSynEdit's own two-stroke keys keep working in the editor — cost if wrong:
VS Code's Ctrl+K pairs are asked for.

Ruling: there is no Clean — `lazbuild` has none, and which files of an output folder are the build's cannot be
told safely when it is the source folder; Rebuild compiles everything again — cost if wrong: one command more.

Ruling: the build commands are in Run, as in Lazarus, not in a menu of their own — the bar shares the title bar
with the Command Center and the run bar — cost if wrong: one table to change.

## 2. One options page

A dialog, used by Settings and by Project Options. It was a tab in the editor area until the customer's window
check of 2026-12-24 (SCR-12), which also asked for the options to share rows:

```text
+-------------------+------------------------------------------------------+
| [search........]  |  Editor > Display                                    |
|  Appearance       |                                                      |
|  Editor Display   |  Font [ Consolas   v ] [reset]  Font size    [ 10 ]  |
|  Editor Typing    |  The font of the code editors.  In points.           |
|  Files            |                                                      |
|  Code Hints       |  [on]  Indent guides            [off] Minimap        |
|  Build and Run    |        Draws a line at each           Shows the ...  |
|  Keyboard         |                                                      |
|                   |                              [   OK   ] [ Cancel ]   |
+-------------------+------------------------------------------------------+
```

- An option is described once: ID, page, title, an explanation, its kind (switch, number, text, choice, font,
  folder, file, list of texts or folders), its limits and its default. `src/core` holds the description, without
  LCL.
- Searching shows the matching options of every page under their page's name.
- An option that differs from its default is marked and has a reset button. An option names where its value comes
  from when that is not obvious: the build mode, or all modes.
- A value that is refused stays in its field with the reason beside it, and the last good value stays in force.
- Pages that are not a list of options bring their own frame: Keyboard, Forms, Packages.

**Rows are shared.** A `TTyFlowPanel` places the options. A switch stands before its title. A number or a choice
stands behind its title. Both take one of two columns, of three in a wide dialog. Numbers without an explanation,
such as the four of a version, stand in one row when they fit. A text, a folder or a list has a row of its own, its
title on the left. An explanation that is only the compiler's switch joins the title.

Rows come from one designer-authored frame per kind and are used again from page to page, so a page of twenty
options does not make a hundred windows.

## 3. Settings

Changes act at once and are written to `user-settings.cfg` after a moment, as the layout is. The file keeps its
form, one `key=value` a line, only for values that differ from their default.

| Page | Options |
| --- | --- |
| Appearance | theme, animations, icons in menus |
| Editor, Display | font, size, line spacing, line numbers, current line, white space, indent guides, right margin, wrapping, minimap, ligatures, blinking caret, scrolling past the end |
| Editor, Typing | tab size, spaces for tabs, automatic indent, pairs of brackets, copying a line without a selection, zoom with the wheel |
| Files | removing spaces at line ends and adding a last line end when saving, saving by itself, reloading a file changed on disk when it has no edits, reopening the last session |
| Code Hints | each hint's switch and delay, keywords, snippets, brackets after a routine, Enter accepts, checking the syntax while typing |
| Build and Run | building before running, showing the output when a build starts, the Lazarus folder, its configuration folder, folders with cross compilers, the folder of new projects |
| Designer | grid, snapping and what the canvas menu already offers |
| Terminal | the shell of a new terminal |
| Keyboard | every command with its key; a click records a new one, conflicts are named, each can be reset |

Ruling: there is one scope, the user's. The spec's workspace and project scopes need a file in the user's
repository, which nobody asked for — cost if wrong: the option description gets a scope and the store a second
file.

Ruling: no choice of language. Most of the window is still English, and a half-translated one is worse (the
Stage 5 ruling) — cost if wrong: `--lang=zh_CN` stays the way.

## 4. Project options

The options of the `.lpi`, with the names and defaults of Lazarus 4.4. A bar above the pages chooses the build
mode the compiler pages show: one mode, or all of them, where an option with different values says so and a
change writes it to every mode. The bar also adds, renames, copies and removes modes.

| Page | Options |
| --- | --- |
| Application | title, scaling, DPI awareness, manifest, execution level, long paths, UTF-8 code page, icon |
| Forms | which forms the program creates and in which order, the first being the main form |
| Version | whether it is written, the four numbers, counting up the build, language, the texts |
| Languages | translation, its folder, forms |
| Packages | the required packages; adding offers the ones Lazarus knows |
| Run | parameters, working directory, a program that starts it, environment variables |
| Compiler, Paths | program name, units, includes, libraries, output folder, other sources |
| Compiler, Target | system, processor, family, windowed program |
| Compiler, Parsing | mode, assembler style, C operators, assertions, labels, inline, macros, ansi strings, typed address |
| Compiler, Code | checks, optimization, smart linking, smaller code, stack and heap |
| Compiler, Debugging | debug information and its kind, line numbers, heap trace, trash variables, valgrind, gprof, stripping, separate file |
| Compiler, Linking | smart linking, options for the linker |
| Compiler, Messages | what the compiler reports |
| Compiler, Custom | own options, defines |
| Compiler, Commands | what runs before and after a build |
| Project File | where the session is kept and the flags of Lazarus's Miscellaneous page |

**Changes are kept until OK writes them.** Cancel drops them without a question. A value that is refused keeps the
dialog open.
What is kept is the list of changes, not a copy of the file: at saving they are applied to the file as it is
then, so a unit that joined the project meanwhile stays. A value equal to Lazarus's default is taken out, and so
are the elements it leaves empty, as Lazarus does; a new element goes where Lazarus would have written it.

**After saving** the project is read again: the tree, the run bar, the analysis and the next build use it. Run
passes the parameters, the working directory and the environment.

Ruling: only options Lazarus keeps in the `.lpi` are offered, and nothing of TyFPCode's is written there — the
file stays Lazarus's (§14.7) — cost if wrong: none.

Ruling: additions and overrides, IDE macros and conditionals are shown as a count with a hint that Lazarus edits
them, and are never changed — they are little languages of their own — cost if wrong: a page more.

## 5. Code hints

**The worker says more.** A completion item carries its kind, its declaration in short
(`function (const AName: string): Boolean`), the unit it comes from and whether it takes parameters. Three
requests join: `signature` (the overloads at the caret and the parameter the caret is in), `hover` (declaration,
place and comment of the identifier) and `completecode` (CodeTools' class completion, answered as the changed
text). `jump` goes between a routine's declaration and its body. New kinds are added at the end of the
enumeration.

**Completion.**
- It opens by itself after a letter, after a dot, and in a `uses` clause, once typing has rested for a moment;
  Ctrl+Space opens it at once. It does not open in comments and strings, nor while a name is being declared.
- Keywords and snippets are there at once, and what the worker answers joins them.
- Typing narrows the list without asking again, unless the worker had to cut it. A name matches when its start,
  its humps (`gfn` finds `GetFileName`) or its middle match, in this order; the case never matters. Names of the
  nearest scope come before others, and what was chosen lately comes first among equals.
- The chosen row shows its full declaration and origin under the list.
- Enter and Tab accept and replace the word the caret is in. A routine that takes parameters gets its brackets,
  with the caret between them, and its parameter hint opens. `.`, `(`, `;` and the like accept and are typed,
  only when the user moved in the list.

**Parameter hints** open after `(` and `,` and with Ctrl+Shift+Space, over the line, with the current parameter
in bold and `1 of 3` when there are overloads, which Up and Down go through. They follow the caret and close
when it leaves the brackets.

**Quick Info** shows the declaration, the unit and the comment of the identifier under the resting mouse, and of
the one at the caret by command. While a program is stopped in the debugger, it shows the value instead.

**Syntax check while typing.** When typing rests, the worker checks the unit, and the place it stops at is
underlined, with the reason as Quick Info. CodeTools finds one mistake at a time; the compiler stays the
authority (§17.9), so it does not go to Problems.

**Complete Code** (Ctrl+Shift+C) adds the bodies, the private fields and the missing declarations, as one step
that one undo takes back.

Every answer belongs to a request, a document and its version; an answer that comes late is dropped. Nothing
waits for the worker, and when it is gone, keywords, snippets and the words of the document still complete.

Ruling: adding a unit to `uses` from the list is left out — it needs an index of what every unit declares, which
does not exist (the S9 ruling) — cost if wrong: the index becomes a task.

Ruling: hints are controls inside the editor's host, not windows — a window would take the activation from the
main form on some systems, and the host is large enough — cost if wrong: a long list is cut at the editor's
edge.

## Done when

1. Every entry of the bar runs its command from the bar, is greyed with a reason when it cannot, and shows its
   key; every key is dispatched through the registry, and a changed key works at once and after a restart.
2. Every setting changes what it says while the window is open, and is still in force after a restart.
3. For the projects of Lazarus and TyControls, setting an option and setting it back leaves the file as it was,
   and an option set by us and by Lazarus's own XML writer gives the same document. `lazbuild` builds a project
   whose options were set here with the switches they stand for.
4. Completion, parameter hints and Quick Info answer in TyFPCode's own main form. The list opens within 200 ms
   after typing rests, typing with the hints on stays inside the typing budget, and an answer never lands in the
   wrong place.
5. The suite, the gate and a window check pass.
