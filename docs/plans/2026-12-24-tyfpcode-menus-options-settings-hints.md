# Menus, settings, project options and code hints — implementation plan

**Goal, architecture, rulings:**
[`2026-12-24-tyfpcode-menus-options-settings-hints-design.md`](../specs/2026-12-24-tyfpcode-menus-options-settings-hints-design.md).
Part of Stage 3 (usability). Executed inline by the implementer; the ledger is the commits and the acceptance
record in [`stage-3.md`](../acceptance/stage-3.md). Four stacked branches, one gate for the four at the end.

## Tasks

### `feature/0.9-commands-and-menus` (0.9.420.0)

| # | Task | Done when |
| --- | --- | --- |
| 1 | Chords as text and as keys (`app.keychords`), bindings in force (`app.keybindings`) | Every default chord goes both ways; a user's binding silences the default one |
| 2 | The registry runs, checks and names icons; one table of commands with their keys (`app.commands`) | `RunCenterCommand` and `DispatchBoundKey` are lookups; every command listed has something that runs it |
| 3 | The menu from a table (`app.menumodel`, `ui.commandmenu`) | Each entry is a registered command; opening a menu shows the state of that moment |
| 4 | Edit commands on the editor, the design and a text field | Each entry changes what has the focus, and is greyed where it cannot act |
| 5 | Find bar with options, previous, count and replace | Used through the window; replacing is one undo step |
| 6 | Go to Line, Back and Forward, next and previous problem | Used through the window |
| 7 | Save As, Save All, Close All, Close Project, recent files, Rebuild, Clean, adding and removing a file, About | Used through the window; the project file keeps every other line |

### `feature/0.9-settings` (0.9.421.0)

| # | Task | Done when |
| --- | --- | --- |
| 8 | Options described (`core.options`) and the user's settings as such (`app.preferences`) | Values outside their limits are refused with a reason; defaults are not written |
| 9 | The options page (`ui.optionsframe` and a row frame for each kind) | Search, reset, refused values, pages, used through the window |
| 10 | Each setting acts at once and after a restart | A test for each setting that reads the effect, not the value |
| 11 | Keyboard page | Recording, conflicts, reset; the key works at once |

### `feature/0.9-project-options` (0.9.422.0)

| # | Task | Done when |
| --- | --- | --- |
| 12 | Values in `.lpi` text: read, write, take out, in Lazarus's order (`lazarus.lpitext`) | Same document as Lazarus's XML writer over the projects of Lazarus and TyControls |
| 13 | The options of a project (`lazarus.lpioptions`), build modes, changes kept until saved | Set and set back leaves the file as it was; `lazbuild` passes the switches |
| 14 | The tab with its pages, among them Forms and Packages | Used through the window; saving, closing and a file changed meanwhile |
| 15 | Run parameters are used; the project is read again after saving | The started program reports its arguments, folder and environment |

### `feature/0.9-code-hints` (0.9.423.0)

| # | Task | Done when |
| --- | --- | --- |
| 16 | The worker's answers: rich completion, `signature`, `hover`, `jump`, `completecode` | Against the real worker over TyFPCode's own units |
| 17 | The completion model: sources, matching, ranking, what accepting inserts (`app.completion`) | Unit tests on each rule |
| 18 | The completion list opens by itself | Used through the window; the typing budget holds |
| 19 | Parameter hints and Quick Info | Used through the window |
| 20 | Syntax check while typing; Complete Code; Declaration or Body | Used through the window; one undo takes Complete Code back |
| 21 | Proof, performance, records, gate | The design's five points, each with its evidence |

## Rules

- `CLAUDE.md` in full: test first, no comments in Pascal, frames with a real `.lfm`, `resourcestring`, narrow
  commits, no trailers.
- The three editor hosts stay three, and nothing waits for a worker.
- Before a view is built, `deps/tycontrols/docs/controls/` is searched for a control not used yet; what is
  missing goes to `docs/tycontrols-requests.md`.

## Review focus

- A key bound by the user to a chord the editor, the terminal or a text field needs itself.
- An option changed for all modes when one mode has no options of its own.
- A project file changed by Lazarus while the options tab holds unsaved changes.
- An answer of the worker after the caret, the tab or the project changed.
- Typing fast through a list that is just opening, and Enter at that moment.
