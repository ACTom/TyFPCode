# TyFPCode workbench shell — design

Status: approved by the customer on 2026-11-06. The approval is the decision that authorises
SCR-11 (`docs/status/spec-change-requests.md`) and nothing beyond it. The number skips 9 and 10
because the takeover design cites both for changes that were never made (its erratum is in
`docs/acceptance/stage-1.md`).

## Why

The customer looked at the running window on 2026-11-06 and rejected it before Stage 2 could start:
titles stacked two and three deep, native LCL controls among TyControls ones, and a look that reads as a
1990s tool rather than a modern IDE. Measuring the window behind that screenshot found the causes:

| Seen | Cause |
| --- | --- |
| Looks unstyled | The program never loads a theme, so every control draws the library default |
| Titles stacked two and three deep | The tool window caption, a header panel inside the view, and a first text row all name the same thing: `Outline` / `Outline` / `Outline - ...`; `Code` / `Start Center` / `TyFPCode Start Center` |
| Nothing in a view can be clicked | 23 views write lines of text into a `TTyMemo` through a `TTyMemo*Surface`: the project tree, Problems, Search and the Start Center are all plain text |
| Native controls | 11 `TEdit`, 9 `TComboBox`, 6 `TListBox`, 1 `TImage` in `ide/tyfpcode.mainform.pas` |
| Code has no colour | No syntax highlighter is attached to the editors at all |
| A second icon strip on the right | Search and Rename were docked on the right side bar |

The window is the product. A user comparing TyFPCode with Lazarus or VS Code sees this before any feature,
so this work comes **before Stage 2** and Stage 2 resumes after it.

## Goals

1. The workbench is laid out and behaves like VS Code, the IDE its users already know, with the two
   things Lazarus and Delphi users expect that VS Code lacks: **project groups** and **the form designer**.
2. Every control in the window is a TyControls control, chosen for what the content is. The only
   non-TyControls controls are the ATSynEdit editors and controls the LCL requires as data (`TMainMenu`
   and `TMenuItem` behind `TTyMenuBar`).
3. No title is said twice. A view's name appears once, in the container that hosts it.
4. Structured content is shown in structured controls: a tree is a `TTyTreeView`, not lines of text.
5. The editor area hosts several kinds of content behind one tab strip, so that rich text, an HTML viewer
   and the designer arrive later without reshaping it.
6. It looks modern: one coherent theme, light and dark, consistent spacing, icons, syntax colour.

## Non-goals

- Floating windows, multi-monitor layouts and named layouts (spec §24.4). The layout keeps logical IDs so
  they can come later.
- Per-group tab strips for split editors. The three split Code Views keep their current behaviour.
- The live designer canvas and Object Inspector behaviour. This design gives them their place; drawing
  real forms is Stage 3.
- An HTML viewer. The customer is still choosing one; the tab kind is reserved.
- Writing `.lpg` files. The Lazarus providers never write (`CLAUDE.md`); adding a project to a group is later.

## Anti-goals

- Worse than Lazarus at anything Lazarus users do daily: opening a project group, building, F12 between code
  and form, finding a unit.
- Slower to start. Creating the window takes about 270 ms today; it may not grow noticeably, and the plan
  measures it.
- A keyboard user losing anything. Every region and command stays reachable without a mouse.
- A half-done mixture. A region either moves to the new shell completely or keeps working as it is.

## The layout

```text
+- Title bar -----------------------------------------------------------------+
| [Ty] File Edit Build Run View Help   [ Search everything... ]  [][][]  - o x |
+--+-------------+-------------------------------------------+---+-------------+
|A |  Side bar   |  tab  tab* [tab]  tab              [|] ...| R |  Right side |
|c |  EXPLORER   |  ide > mainform.pas > TMainForm > Poll    | i |  bar        |
|t |  > section  |                                           | g |  (empty by  |
|i |  > section  |  editor, designer, welcome, rich text...  | h |  default;   |
|v |             |                                           | t |  Components |
|i |             +-------------------------------------------+   |  and        |
|t |             | Problems 2  Output  Terminal  [filter][x] |   |  Inspector  |
|y |             | panel content                             |   |  in Design) |
+--+-------------+-------------------------------------------+---+-------------+
| main  x1 !1  tyfpcode . Debug . x86_64-win64  FPC 3.2.2 | Ln 4, Col 6  UTF-8 |
+------------------------------------------------------------------------------+
```

### Title bar

`TTyForm`'s `TTyTitleBar` with `ShowIcon` (replacing the `TImage`), the `TTyMenuBar`, the Command Center
box centred, three layout toggles (side bar, panel, right side bar), and the window buttons. The Command
Center box is a button that opens the Command Center overlay; typing goes to the overlay.

### Activity bar and side bars

Two `TTyToolWindowBar`s, left and right, under one `TTyToolWindowManager`. Every tool window starts on
the left, or in the panel; the user may drag any side tool window to the right and back, and the layout is
saved. The right bar is hidden while it is empty (`HideWhenEmpty`). The customer expects to keep the
Component Palette on the right, so **Design work mode places Components and Object Inspector on the right**
(spec §24.5 overlays) unless the user has moved them.

A tool window's **caption is the only title its content gets**. Its actions (refresh, collapse all, filter,
more) sit in `TTyToolWindowActions` on the caption row. A window that holds several views stacks them as
**sections**, the way VS Code's Explorer holds Folders and Outline: each section has a header with its
name, a chevron and its own actions, collapsed sections shrink to their header, and expanded ones share the
height with draggable boundaries. `TTyExPanel` cannot do this (no actions on its header, a click anywhere
collapses it, no shared height). The customer has asked TyControls for both, as a compatible extension of
`TTyExPanel` and a container that stacks them (request R3 in `docs/tycontrols-requests.md`). Until R3 is
delivered, Explorer and Outline stay two tool windows.
One side shows one window at a time, which is how `TTyToolWindowBar` works.

The icon strip takes keyboard commands of its own, as in VS Code: Ctrl+Shift+E Explorer, Ctrl+Shift+F
Search, Ctrl+Shift+G Source Control, Ctrl+B toggles the side bar, Ctrl+Shift+J the panel (Ctrl+J stays
completion in the editor, as in Lazarus), Ctrl+Shift+P opens the Command Center, because
`TTyToolWindowBar` has no keyboard navigation of the strip.

Default activity bar, top to bottom:

| Window | Sections | Was |
| --- | --- | --- |
| Explorer | the Workspace folder as a file tree; Outline | Project and Outline windows |
| Projects | the project group (below) | the text in the Project window |
| Search | query, replace, options; results as a tree | right side Search window |
| Source Control | changes as a tree; commit box | panel page |

A window whose feature does not work yet is not shown: an empty window is the same lie as an unreachable
method (Stage 2 rule). So this work ships the four above. These arrive with the work that makes them real,
in the places this design gives them:

| Window | Sections | Arrives with |
| --- | --- | --- |
| Run and Debug | launch profile; Variables, Watch, Call Stack, Breakpoints | Stage 2's debugger |
| Testing | test tree with run state | a real test adapter |
| Extensions | installed and SDK | whatever real feature stands behind `Ext*` |
| Components, Object Inspector | on the right, revealed by Design | Stage 3's designer |

Settings and Keybindings are reached from the File menu and the Command Center, and from a gear at the foot
of the activity bar once the strip can hold command items (request R5).

### Project groups

Lazarus `.lpg` and Delphi's Project Manager are what Pascal developers use to work on an application and its
packages together. VS Code has no equivalent, so this window follows Delphi:

- The tree is **group → projects and packages → build modes, files, required packages**. It is the logical
  projection (spec §14.2: logical and physical hierarchies stay separate); Explorer is the physical one.
- One project is **active** (bold) and one is the **startup** project (a run marker), and they are distinct
  (spec §14.3). The active project is what Build, Compile and Clean act on, as in Delphi; the startup project
  is what F5 runs. Activating does not change what F5 launches. Pascal analysis follows the project that owns
  the Document, never the active one, so this is not the global current project §24.8 forbids. Today the
  controller has only a startup project, which also feeds the build context
  (`src/app/tyfpcode.app.controller.pas`), so this splits it in `src/app`.
- Each node's context menu offers what applies: Activate, Set as Startup, Build, Compile, Clean, Build From
  Here, Open, Project Options. The caption row offers Build All and Collapse All.
- Opening a single `.lpi` shows it as a group of one, so the window looks the same either way.
- Adding, removing and reordering projects in the group needs an `.lpg` writer and is later.

The status bar shows the active project, build mode and target as one item, and the startup project with
its launch profile as another, because F5 must always run something visible (spec line 3772). Clicking
either opens a Command Center list to change it. That replaces the spec's Context Bar (SCR-11).

### Editor area

One `TTyTabSet` above one body host. **The tab strip does not know what a tab shows.** Each tab is a Document
View (spec §24.3) with a kind, an identity, a caption, an icon and its states: unsaved, preview, pinned,
read-only, changed on disk. Selecting a tab asks its kind to show itself in the body.

| Kind | Shows | Built on | In this work |
| --- | --- | --- | --- |
| Code | a Pascal or text Document | the three shared `TATSynEdit` hosts, unchanged | yes |
| Module | a `.pas` with its `.lfm`: Code, Design, LFM | the Code kind plus the Designer view | the switcher with Code and LFM; Design joins in Stage 3 |
| Welcome | recent work, open, create, toolchain health, shortcuts | an HTML page, shown in `TTyHtmlLabel`s until the HTML kind has a viewer | yes |
| Merge | a three-way merge | existing merge view | moved from the panel |
| Rich text | a rich document | `TTyRichMemo` when TyControls adds it | the kind only |
| HTML | help, FPDoc, rendered documents | to be chosen | the kind only |

**The Module tab is how the designer lives in the editor.** A unit with a form opens as one tab, not three
(spec §24.7). A `TTySegmented` switch at the editor's bottom left reads `Code | Design | LFM`, where
Delphi users look for it, and F12 toggles Code and Design as in Lazarus. Choosing Design applies the Design
work mode, which brings Components and Object Inspector out on the right; leaving it puts back exactly what
was there (spec §24.5). The Design segment appears when Stage 3's designer draws real forms: today's Design
view is a line of status text, and showing it as a designer would be the lie the Stage 2 rule forbids. The
tab contract is built now, so Design arrives without reshaping the tab. Showing Design beside Code in the
split is later; the split keeps its current behaviour.

Under the tab strip, a `TTyBreadcrumb` shows path and symbol for Code tabs; at its right, an editor toolbar
holds split and more. Navigation opens a **preview tab** (italic, replaced by the next preview) until the user
edits or pins it (spec §24.6). Tabs close with a button or middle click, reorder by drag, and have a context
menu: Close, Close Others, Close to the Right, Close Saved, Pin, Copy Path, Reveal in Explorer.

The Welcome tab opens when nothing else is open and can be closed; Help › Welcome reopens it.

**Welcome is an HTML page, not a form of labels.** The customer ruled on 2026-11-06 that Welcome is the reason
TyFPCode wants an HTML viewer, and that until one is chosen `TTyHtmlLabel` stands in. So the page is produced
as HTML from the Start Center's model (version, recent files, capability reports, the toolchain), with
colours from the theme, and the Welcome frame only shows it: a header, then Start and Recent on the left and
Toolchain and Shortcuts on the right, as VS Code lays out its own. `TTyHtmlLabel` draws inline markup only
(bold, italic, colour, size, links, line breaks), so each section is one label and the frame does the columns.
When the HTML kind gets a viewer, the same producer feeds it one document and the frame's columns go. Links
use `tyfpcode:` addresses and act on the next poll tick, never inside their own click.

### Panel

The bottom `TTyToolWindowBar`: the tab row is the only title, and the selected tab's actions sit at its right.

| Tab | Content | Was |
| --- | --- | --- |
| Problems | tree grouped by file with severity icons; filter box and a filter popover for scope, context, producer, lifecycle | memo plus five `TComboBox` |
| Output | channel chooser; read-only log | memo, kept as text because it is text |
| Terminal | TyControls' `tyControls.Terminal` view, an xterm port, on the existing ConPTY sessions | TyFPCode's own `TTyTerminalView`, which writes rows into a memo |
| Tasks | task runs as a list with state | memo |
| Debug Console | debugger output and evaluation | new, with Stage 2's debugger |
| Refactor Preview | shown while a rename or refactoring is pending | right side Rename window |

Panel tabs stay in the panel; nothing in this design moves them to a side bar.

### Status bar

`TTyStatusBar` with panels, not one string. Left, workspace-wide: branch, problem counts, running
operations with a `TTyActivityIndicator`, active project · mode · target, toolchain. Right, about the active
editor: line and column, selection, encoding, line endings, language, language worker health, notifications.
Each item that can be changed is clickable.

### Overlays

- **Command Center**: a `TTyEdit` over a `TTyListView` dropped from the title bar, as VS Code's quick pick.
  Quick Open and the project / mode / target lists use the same overlay.
- **Completion**: a `TTyListView` with kind icons beside the caret.
- **Rename**: F2 puts a `TTyEdit` in a `TTyPopover` at the identifier. Enter applies when nothing conflicts;
  Shift+Enter opens Refactor Preview. The Rename side window goes.
- **Notifications**: `TTyNotification` toasts; the status bar bell opens the notification list in a popover.
- **External change**: a bar above the editor, not a panel page.

### The rest of today's views

Each lands by one rule: structure goes in a tree or list, a flow or a document goes in a tab, a stream goes
in the panel, something transient is an overlay.

| View | Goes to |
| --- | --- |
| Templates | New Item as a dialog (spec §24.3, SCR-12) |
| Deploy | a dialog (SCR-12) |
| Recovery | a Welcome section and a notification |
| Reconciliation | the external-change bar |
| Help, FPDoc, API Explorer | HTML tabs once the viewer exists; until then their current text in a tab, the named exception to the memo rule |
| Ops, Diagnostics, Extension SDK | decided in the plan by whether a real feature stands behind them (Stage 2 task 7) |

## Look

- **Theme.** TyFPCode's own light and dark `.tycss`, built from the TyControls token set; **dark is the
  default** and the choice is a setting. The editors take their colours from the same theme.
- **Density.** Classic density with IDE sizes, not the library's modern density, whose 40 px rows suit a web
  app: title bar 35, tab row 35, list row 22, status bar 22, activity bar 48 wide, panel tab row 35.
- **Icons.** Lucide through the existing `TTyLucideImageList`, which matches VS Code's line icons; file icons
  by kind. Sizes at 100 %: 16 px on the title bar and the activity bar and in trees and lists, 14 px on every
  other icon button and in menus, whose rows are 22 px (the customer, 2026-12-24).
- **Type.** The system UI font for the shell; Consolas for code.
- **Syntax colour.** Our own line lexers, one per file format, chosen by extension and attached through
  ATSynEdit's highlight adapter; no new dependency. The customer ruled on 2026-11-06 that the common formats
  are coloured, not only Pascal: Pascal, Lazarus forms, XML (the Lazarus project files among them), JSON,
  INI, Markdown, gettext catalogs, shell, batch and PowerShell; and on 2026-11-06 again, the web formats too:
  CSS (TyControls' `.tycss` among them), JavaScript and TypeScript, and HTML with the CSS and JavaScript it
  embeds; with YAML, SQL, C and C++, diff and patch, and `Makefile.fpc` and TOML as INI. Others stay plain
  until asked for. Semantic
  colour from the language worker can later sit on top of Pascal's.

The theme files ship inside the executable as project resources (the `.lpi` resource list), so a plain
Lazarus build works without copying files.

## Constraints

- Everything in `CLAUDE.md`. In particular: new windows, views and dialogs are **designer-authored frames
  with a real `.lfm`**, so the shell's regions become frames as they are rebuilt; the three `TATSynEdit`
  hosts stay three; nothing waits for a worker; strings are `resourcestring`.
- The models and their surface interfaces (`ITy*Surface`) stay. Only the controls behind them change, so
  `src/app` and `src/core` are untouched unless a view needs structure its surface does not yet carry.
- The gate gains two boundaries: no native LCL visual control in `ide/` or `src/ui/` (apart from ATSynEdit
  and the menu data model), and no view that writes its rows into a `TTyMemo` except Output and, until the
  HTML viewer, Help, FPDoc and API Explorer. The exception list is in the gate and only shrinks.
- Tests stop reading memo lines. They assert through the surface interface or the control's items.
- What TyControls lacks goes to its maintainer through `docs/tycontrols-requests.md`, never patched under
  `deps/`. Filed on 2026-11-06: R3 sections, R4 tab states, R5 command items and keyboard on the icon
  strip, R6 a property grid fed from rows, R7 rich text. Each says what this work does until it lands, so no
  phase waits on one.

## Order

Each phase merges on its own, green, after a window check by the customer.

1. **Theme and shell.** Theme, title bar, activity bar on both sides, panel, status bar panels; every
   duplicate title gone; every native control replaced by its TyControls equivalent in place
   (`TTyEdit`, `TTyComboBox`, `TTyListBox`), so the gate's control boundary holds from the first merge.
   Phases 3 and 4 then rebuild some of them, such as the Problems filters and the Command Center.
2. **Editor area.** Tab strip with kinds, Welcome tab, Module tab with the switcher, breadcrumb, preview tabs,
   syntax colour.
3. **Structured views.** Explorer and Outline trees, Projects window, Problems, Search, Source Control.
4. **Overlays and the rest.** Command Center, completion, inline rename with Refactor Preview, notifications,
   the terminal, the remaining views.

## Left to the builder

- Frame boundaries and unit names inside the rules above.
- Token values beyond the sizes given, and the exact light and dark palettes.
- Which Lucide icon names each item uses.
- How the tab-kind contract is spelled in Pascal, provided the tab strip never tests a kind.
- How the existing tests are rewritten, provided the test count does not fall except where a test checked a
  title that no longer exists.
