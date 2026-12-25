# The gaps to Delphi and Lazarus, first part — design

**Goal:** on 2026-12-25 the customer asked for a comparison with Delphi and Lazarus and then for every daily gap
and every gap of high priority in it to be closed, without stopping for questions. The measure stays the one of
the earlier rounds: as usable as Delphi and Lazarus.

**Authority:** product spec §14.7 (what is private to the user), §17.8 (transformations), §19 (debugging), §20
(tests), §21 (source control), §22.4 (packages), §25.7 to §25.13 (editor), the workbench shell design, and the
rules of the menus round: one registry of commands, dialogs for options, several options to a row.

## The sixteen gaps

| # | Gap | Today |
| --- | --- | --- |
| 1 | Files that are not UTF-8 | open read-only and empty |
| 2 | Folding | none |
| 3 | Bookmarks | none |
| 4 | Regular expressions, replacing in files | case and whole word only; files can only be searched |
| 5 | Adding a unit to `uses` | none |
| 6 | Finding a symbol of the project by name | files only |
| 7 | What changed in a file | a double click opens the file |
| 8 | Fetch, pull, push, branches, history, blame | the provider has them, no window path does |
| 9 | Breakpoints with a condition or a count, their list, keeping them | lines only, gone after a restart |
| 10 | Watches | one expression at a time |
| 11 | Run to cursor | none |
| 12 | Changing a value | none |
| 13 | Exceptions that do not stop | every exception stops |
| 14 | Changing a project group | groups are only read |
| 15 | Changing a package | packages are only read |
| 16 | Running tests | a template, no runner |

## Approaches

| Question | Considered | Chosen |
| --- | --- | --- |
| Where fold ranges come from | (a) CodeTools in the worker; (b) our lexers on a thread | (b): folds must be there without a project, in every language with a lexer, and while the worker is busy |
| Regular expressions | (a) ATSynEdit's finder; (b) a copy of TRegExpr; (c) `uregexpr` of FPC | (c): it works on UTF-16 like our documents, and `src/core` may not see ATSynEdit |
| Finding symbols and the unit of a name | (a) CodeTools over every unit; (b) an index our Pascal lexer fills on a thread | (b): a second for a thousand units instead of minutes, and completion does not wait behind it. CodeTools still changes the `uses` clause |
| Showing a difference | (a) two more `TATSynEdit`; (b) two memos; (c) one owner-drawn `TTyDrawGrid` | (c): the three editor hosts are Gate 0, one grid scrolls both sides by itself, and only the rows on screen are drawn |
| Git that talks to a server | (a) the provider's waiting calls; (b) a polled process | (b): a push takes as long as the network does. Everything local that the user asks for one at a time stays with the provider |
| Reading test results | (a) a bridge unit linked into the user's tests; (b) the options every FPCUnit console runner has | (b): it works with the tests people have. §20.5 wants (a) for our own template later |
| Changing `.lpg` and `.lpk` | (a) load and save the DOM; (b) change the lines that differ | (b), as with `.lpi` |

## 1. Encodings

A document knows its encoding: UTF-8, UTF-8 with a mark, UTF-16 little and big endian, or a code page. Reading
tries a byte order mark, then strict UTF-8, then the system's code page. A file with zero bytes and no mark is
binary and stays read-only. A code page is taken only when writing the text back gives the same bytes.

The status bar shows the encoding, as it does now. A click offers **Reopen with** and **Save with**, for UTF-8,
both UTF-16, the system's code page and the usual ones (GB18030, Big5, Shift-JIS, EUC-KR, Windows-1250 to 1258,
ISO 8859-1 and -15, KOI8-R). Reopening asks first when there are edits.

Text that the encoding cannot hold is refused at saving, with the first such character and its line; nothing is
written with question marks. Search, replace, merge and rename read files the same way, through the document.

The choice is kept with the session, because a guess would be wrong again after a restart.

Ruling: no guessing between code pages beyond the system's — statistics fail on short sources, and a wrong guess
looks right until it is saved — cost if wrong: one click for a file from another country.

## 2. Folding

`src/core` turns the tokens of a file into ranges. Pascal: sections of a unit, `uses`, type, var and const
blocks, classes, records, routines, `begin`, `case`, `try`, `repeat`, `asm`, `{$region}`, `{$if...}` and
comments over several lines. LFM: objects, collections and binary data. JSON, CSS, JavaScript and C: brackets.
XML and HTML: elements.

A thread computes them when typing rests, from the text of that moment; an answer for an older text is dropped.
Folded places stay folded across edits, tab switches and restarts of the view. A jump into a folded place opens it.

Commands, in View, Editor: Fold (`Ctrl+Shift+[`), Unfold (`Ctrl+Shift+]`), Fold All, Unfold All, and Fold
Routines, which leaves the declarations open. A setting on the Editor Display page turns the gutter off.

## 3. Bookmarks

Ten numbered ones as in both IDEs: `Ctrl+Shift+0..9` sets or removes, `Ctrl+0..9` goes there. Any number without
one: Toggle Bookmark (`Ctrl+K` is taken by ATSynEdit's pairs, so `Ctrl+F11`), Next (`Ctrl+Alt+Down`), Previous
(`Ctrl+Alt+Up`), Clear All Bookmarks. They move with their line when the text around it changes, and are kept
with the session.

The Explorer gets a third section, **Bookmarks**: file, line and the text of the line; a double click goes there
and `Del` removes it.

Breakpoints use the same tracker, so they stop being left behind when a line is inserted above them.

Ruling: `Ctrl+0` was Reset Zoom; it becomes bookmark 0, as in Delphi and Lazarus, and Reset Zoom moves to
`Ctrl+Alt+0` — cost if wrong: one table to change.

## 4. Regular expressions and replacing in files

The find bar gets a third switch, `.*`. `$1` to `$9` and `$0` stand for groups in the replacement. A pattern that
cannot be read is told beside the field, and finds nothing. A match may not be empty. `^` and `$` are the ends of
a line, and `.` does not cross one.

The search view gets the same switch, a field for the files to look in (`*.pas;*.lfm`, a leading `-` leaves out)
and a replacement field behind a chevron, as VS Code has. With a replacement open, every hit has a check box and
shows what it becomes; **Replace** changes the checked ones, in open and closed files, all or none. Files keep
their encoding and line ends. A notification says how many and offers **Undo**, which puts back every file that
nobody changed since.

A search is limited to 5 seconds of matching per file and 20,000 hits, and says so when it stops there.

## 5. Symbols and uses

**The index.** A thread reads the declarations of units with our Pascal lexer: name, kind, class, line, and
whether the interface shows it. It covers the units of the open projects and packages, then the units the project
can use: required packages, LCL, FCL and RTL. The worker names those, since it knows the paths and the FPC
sources. What was read is kept on disk by path, size and time, for units outside the workspace, so the second
start reads almost nothing. An open document is read again when typing rests.

**Go to Symbol** (`Ctrl+T`) lists the workspace's symbols in the quick pick, with the matching the completion list
uses: start, humps, middle. The Command Center shows them behind `ws:`.

**Add Unit to Uses** (`Alt+F11`, as Delphi) lists the units that declare the name under the caret first, then
every unit by what is typed. CodeTools writes the clause: that of the interface when the caret is there, else that
of the implementation; `Ctrl+Enter` takes the other one. It is one undo step. A problem of the compiler that says
"Identifier not found" offers the same from its menu, at the place it names.

Ruling: completion does not offer names of units that are not used — the list would be flooded and slower, and
the command is one key away — cost if wrong: the index already holds what is needed.

## 6. Source control

**The view** gets a bar: the branch with its commits ahead and behind, Fetch, Pull, Push, History. The branch opens
the quick pick: switch, or type a name and create one. The branch in the status bar does the same. A push of a
branch that has no upstream sets it.

These run as one polled process at a time, with their output in a new channel, **Git**. A failure is a
notification with Git's own sentence and Show Output. Git may ask for a password only through the user's
credential helper; it never waits on a terminal nobody sees. Pull and switching a branch refuse while a document
with edits belongs to the repository, and open files are read again afterwards.

**The difference.** A double click on a change opens a tab: the old text left, the new one right, aligned, with
syntax colours, the changed lines and the changed words marked. Staged files compare HEAD with the index, others
the index with the file. Buttons: previous and next change (`Shift+Alt+F5`, `Alt+F5`), stage or unstage this
change, open the file at this line. The tab follows the repository. Two revisions compare the same way.

**History** is a tab: commits in a `TTyControlList` (subject, author, date, short id), more loaded at the end, and
the files of the chosen one below; a double click shows what the commit did to that file. File History limits
it to one file and follows renames.

**Blame** is a tab: each block of lines with its commit, author and date; a click on it opens the commit in the
history.

Ruling: the panes of a difference are drawn in one grid and are not editable, although §25.16 names
ATSynEdit for them — the three hosts are Gate 0's, and Merge already deviates — cost if wrong: a change is made in
the file, one double click away.

Ruling: discarding changes, stash, tags, amend and rebase stay out; the customer's list does not name them —
cost if wrong: small, the provider has most of them.

## 7. Debugger

**Breakpoints** live in one registry: file, line, enabled, condition, how many hits to pass over. They are kept
with the session. The debug view gets a section **Breakpoints**, a check list: the check mark enables, a double
click goes there, the menu has Properties, Remove, Remove All. Breakpoint Properties is a small dialog with the condition and the count, reached there
and from a right click on the gutter. The adapter evaluates the condition in the frame that hit. A condition that
cannot be evaluated stops the program and says why, instead of passing over in silence.

**Watches** are a section with an editable `TTyStringGrid`: expression, value, type. Typing in the last row adds
one; Add Watch (`Ctrl+F5`) takes the name under the caret or the selection. They are evaluated for the chosen
frame at each stop, are kept with the session, and never call functions.

**Run to Cursor** (`F4`) continues to the caret's line, starting the program first when it is not running. It
leaves no breakpoint behind, and any other stop ends it.

**Changing a value:** `F2` or a double click on a variable or a watch edits it in place. Whole numbers, characters,
booleans, enumerations, sets, floating point and pointers can be written; strings and structures say that they
cannot. The adapter answers with the value it reads back.

**Exceptions:** a page **Debugger** in the settings has a switch, whether exceptions stop at all, and a list of
classes that do not stop, with Lazarus's three to begin with (`EAbort`, `ECodetoolError`, `EFOpenError`). A class counts with its descendants. When the program
stopped on an exception, the debug view offers **Ignore this exception**.

Ruling: a condition may read variables and compare, not call functions — §19.10 forbids side effects there —
cost if wrong: FpDebug can call, a switch away.

## 8. Project groups and packages

**Groups.** Project gets New Project Group, Add Project to Group, Remove from Group, and Move Up and Down in the
tree's menu. Each writes the `.lpg` at once, as adding a file to a project does. When no group is open and a
second project is added, the group asks for its file first. The order is the order of Build All.

**Packages.** A package in the tree has Package Options, Add File, Remove File and Compile. Package Options is the
options dialog with Lazarus's pages: description, author, licence, version, type; compiler options, the same
pages a project has; required packages; files, with the ones that register components. Only lines that change
are written, and a list keeps the way it was counted. Open packages are analysed again after a change.

Ruling: installing a package into Lazarus and the package's Usage options stay in Lazarus — design-time packages
have Designer Packages here — cost if wrong: one page more.

## 9. Tests

A side window **Testing**: a tree of project, class and test with the state of each, how many passed, failed and
were left out, a bar of the progress, and below it the message, what was expected and where, of the chosen one.
Run All, Run Failed, Run and Debug on the chosen one, Stop; a double click goes to the test.

A project has tests when its program uses `consoletestrunner`. Its executable is built as for Run, asked for its
tests (`--list`), and run with `--progress` for the state of each as it ends and an XML file for the messages. A
program that dies leaves what had finished, names the test it was in, and the rest as not run. Tests of an open
project appear before a build from the index: published methods of descendants of `TTestCase`.

Ruling: no process stands between the window and the test program; the program is its own process already, and
`worker/testadapter` stays the stub it is — cost if wrong: the adapter gets the parser.

Ruling: a project with the graphical runner is told what to change and is not changed — cost if wrong: one click
more for its owner.

## What stays the same

- Nothing waits: every process, thread and worker is asked, polled and may be overtaken.
- The gate's rules on editors, memos, CodeTools and literals.
- Every new command is in the registry with a title, a reason when it cannot run, a menu entry and a key that can
  be changed. New texts are resource strings.
- Marks, watches and choices of encoding are private to the user and go to the session, never into the project.

## Done when

1. Each of the sixteen can be reached from the window by mouse and by key, and does what the section says.
2. Files in GBK, UTF-16 and with mixed line ends come back byte for byte when nothing was changed.
3. `.lpg` and `.lpk` files of Lazarus and TyControls stay as they were when an option is set and set back, and
   Lazarus's own reader takes what was written here.
4. In TyFPCode's own workspace: folds of the main form within 100 ms after typing rests, the first index within
   10 s without a stutter, Go to Symbol within 100 ms per key, a difference of the main form within 500 ms.
5. Conditions, watches, run to cursor, written values and ignored exceptions work on TyFPCode's own Debug build.
6. TyFPCode's own suite can be listed and run from the Testing window.
7. The suite, the gate and a window check pass.
