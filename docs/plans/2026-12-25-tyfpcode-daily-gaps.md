# The gaps to Delphi and Lazarus, first part — implementation plan

**Goal, architecture, rulings:**
[`2026-12-25-tyfpcode-daily-gaps-design.md`](../specs/2026-12-25-tyfpcode-daily-gaps-design.md).
Part of Stage 3 (usability). Executed inline by the implementer; the ledger is the commits and the acceptance
record in [`stage-3.md`](../acceptance/stage-3.md). Five branches stacked on `feature/0.9-icon-sizes`, one gate
for all of them at the end.

## Tasks

### `feature/0.9-editor-essentials` (0.9.426.0)

| # | Task | Done when |
| --- | --- | --- |
| 1 | Text to bytes and back (`core.encodings`); documents know their encoding | GBK, Big5, UTF-16 and mixed line ends come back byte for byte; an unwritable character is named |
| 2 | Reopen with, Save with, from the status bar; the session keeps the choice | Used through the window and after a restart |
| 3 | Fold ranges from tokens (`core.folds`), computed on a thread | Unit tests per language; the main form within 100 ms |
| 4 | Folding in the three hosts, its commands and its setting | Folds survive an edit, a tab switch and a split; a jump opens them |
| 5 | Lines that move with the text (`core.linemarks`); bookmarks and breakpoints use it | An inserted line moves both; the session keeps them |
| 6 | Bookmark commands, gutter marks and the Explorer section | Used through the window |
| 7 | Regular expressions (`core.find`) in the find bar and the search view | Groups in a replacement; a wrong pattern is told; no pattern can hang the window |
| 8 | File masks and replacing in files, with check marks and Undo | Open and closed files, all or none, encodings kept |

### `feature/0.9-symbols-and-uses` (0.9.427.0)

| # | Task | Done when |
| --- | --- | --- |
| 9 | Declarations of a unit (`lang.symbolscan`), the index on a thread and its file | The names and lines of the real units agree with CodeTools' outline |
| 10 | The worker names the units a project can use and writes the `uses` clause | Against the real worker, in both sections |
| 11 | Go to Symbol, `ws:` in the Command Center | Used through the window within the budget |
| 12 | Add Unit to Uses, from the caret and from a problem | Used through the window; one undo |

### `feature/0.9-git-daily` (0.9.428.0)

| # | Task | Done when |
| --- | --- | --- |
| 13 | Git as a polled process, channel Git; fetch, pull, push, switch, create | Against a real bare repository; nothing waits |
| 14 | The bar of Source Control and the branch picker | Used through the window |
| 15 | Two texts side by side (`vcs.comparison`) and the difference tab | Unit tests on alignment; used through the window for staged, unstaged, new and deleted files |
| 16 | Stage and unstage one change from the tab | The index holds just that change |
| 17 | History, File History, Blame | Used through the window on TyFPCode's own repository |

### `feature/0.9-debugger-daily` (0.9.429.0)

| # | Task | Done when |
| --- | --- | --- |
| 18 | The registry of breakpoints, kept with the session; the protocol carries conditions and counts | Against the real adapter |
| 19 | The Breakpoints section, properties, the gutter's menu | Used through the window |
| 20 | Watches | Used through the window; kept after a restart |
| 21 | Run to Cursor | From a stop and from the start; no breakpoint stays |
| 22 | Changing a value | Each kind the design names, read back |
| 23 | Exceptions that do not stop, the Debugger page | A descendant counts; Ignore works at a stop |

### `feature/0.9-groups-packages-tests` (0.9.430.0)

| # | Task | Done when |
| --- | --- | --- |
| 24 | Changing `.lpg` text; the group commands | Lazarus's own reader takes the file; untouched lines stay |
| 25 | The options and files of a package | Set and set back leaves the file; `lazbuild` builds with what was set |
| 26 | Package Options and the tree's menu | Used through the window |
| 27 | Listing and running tests (`test.session`) | Against a real FPCUnit program that passes, fails, errs and dies |
| 28 | The Testing window | Used through the window, on TyFPCode's own suite too |

### Proof

| # | Task | Done when |
| --- | --- | --- |
| 29 | Two independent reviews and their fixes | No critical or important finding is open |
| 30 | Measurements, records, the suite, the gate | The design's seven points, each with its evidence |

## Rules

- `CLAUDE.md` in full: test first, no comments in Pascal, frames with a real `.lfm`, `resourcestring`, narrow
  commits, no trailers.
- The three editor hosts stay three, and nothing waits for a worker, a thread or a process.
- Before a view is built, `deps/tycontrols/docs/controls/` is searched for a control not used yet; what is
  missing goes to `docs/tycontrols-requests.md`.
- A job in the background has a time limit and is looked at when it should be done.

## Review focus

- A file whose bytes fit two encodings, and one the chosen encoding cannot hold after an edit.
- An edit between the moment a fold, a search or an index was computed and the moment it is used.
- Replacing in files while one of them is open with edits, read-only or changed on disk.
- A push that is refused, a pull with edits open, a repository in the middle of a merge.
- A condition that names a variable out of scope; a program that ends while a watch is asked.
- A group or package file with a byte order mark, other line ends or an unknown element.
- A test program that hangs, dies, prints without line ends or needs a build.
