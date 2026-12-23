# Designer editing — design

**Goal:** the form designer is as usable as the one in Lazarus and Delphi. The customer set this goal on
2026-12-22: the component list and the property list were incomplete, and design, implementation and tests
are the implementer's until the goal is met.

**Authority:** product spec §26. This document says how §26.6 to §26.20 are built, where it takes a shorter
way, and what "as usable as Lazarus" is checked against. Plan:
[`2026-12-23-tyfpcode-stage-3-designer-editing.md`](../plans/2026-12-23-tyfpcode-stage-3-designer-editing.md).

## What was wrong

- The inspector lists ten property names written into the host. The palette has no window, and the catalog
  holds two classes.
- Move, resize, create, delete, rename and event requests exist, and nothing in the window reaches them.
- A change is written to the `.lfm` on disk at once, through a second document store. The tab never shows it
  as unsaved, Undo does not know it, and the unit's fields and methods do not follow.
- After a change the picture is not asked for again.

## The host is a Lazarus design-time environment

The host stops imitating design-time services and provides the ones IDEIntf expects, so that Lazarus's and
TyControls' own editors do the work:

| IDEIntf expects | The host gives |
| --- | --- |
| `RegisteredPackages`, `RegisterUnitProc`, `RegisterComponentsProc`, `RegisterNoIconProc`, `RegisterActionsProc` | Every package linked into the host registers itself. The catalog is what they registered: page, class, unit, package, icon. A package is added by requiring it, never by listing its classes |
| `GlobalDesignHook: TPropertyEditorHook` | Handlers for methods, components, selection and `Modified` over the loaded form |
| `TComponentEditorDesigner` | One designer per loaded form, set on the form, so that component editors and design-time code find it |
| `FormEditingHook: TAbstractFormEditor` | Base classes, mediators, unique names, the current designer |

**Reading and writing** follow Lazarus: `CreateLRSReader`, `CreateLRSWriter` and `LRSObjectBinaryToText`.
An event is a method whose code is nil and whose data is a record with the handler's name, so it is a real
property value: it is written, copied and compared by name, and never called. The root, inline frames and
their ancestors get classes made at run time with the declared names, copied from the ancestor's method
table. A form that is only read and written comes back as Lazarus would write it.

**Answers while a dialog is open.** A property editor may open a dialog in the host. The host reads its input
on a thread and keeps its message loop, answers `busy` to anything but `raise`, and places its dialogs over
the workbench. The workbench says that a dialog is open and can bring it to the front.

## Protocol

New verbs, appended:

| Verb | Asks for | Answer |
| --- | --- | --- |
| `catalog` | the registered components | entries and a strip of icons |
| `inspect` | the properties and events of a selection | rows as Lazarus's inspector builds them: path, value, editor attributes, value lists, modified, children |
| `verbs` | the component editor's actions for a selection | captions, enabled, default |
| `change` | one operation on a selection | the new lfm, the scene, the selection, a label for Undo |
| `press` | a mouse press on the form | whether the control took it (a page tab), and the change it made |
| `copy` | the selection as lfm text | text |
| `raise` | the open dialog in front | |

While a modal dialog is open the host also sends a `frame` nobody asked for, when what the user did in the
dialog changed the picture, as an Apply button does. The text follows when the dialog closes.

`change` operations: `bounds`, `create`, `delete`, `set`, `reset`, `edit`, `verb`, `default`, `event`,
`rename`, `parent`, `order`, `place`,
`anchor`, `class`, `align`, `size`, `scale`, `mirror`, `taborder`, `paste`. The host may also send
a change nobody asked for, from an editor window that stays open, such as the collection editor.

Ruling: one `change` per finished gesture replaces the spec's Begin, Update, Prepare, Accept and Abort —
the canvas previews from the scene and the last picture, and a refused document commit reloads the host from
the document — cost if wrong: a control whose layout reacts while it is dragged shows it only on release.

## The workbench

`TTyDesigner` in `src/app`, without LCL, holds the client, the scene, the selection, the catalog and the
queue of changes. One change is in flight at a time; the next waits for its answer, and pending moves of the
same selection merge. It replaces the `Designer*` methods in the main form.

**Documents.** The `.lfm` and the unit are Documents of the window's own store. A change commits the new lfm,
and the unit's matching edit, through each Document's undo. The tab shows unsaved; Save on a module tab saves
both; closing asks for both. Undo and Redo in Design step through the lfm's history, and the unit's fields
follow the lfm.

**The unit follows the form.** `tyfpcode.design.formunit` edits Pascal text by tokens: fields added, removed
and renamed in the form class's first section, units added to the interface `uses`, a method declared and
its body added in the style of the unit, empty methods the designer made removed when their event is
cleared. It needs no analysis worker and works on unsaved text.

**Windows.** The Object Inspector opens on the left side, where Lazarus and Delphi have it: the component
tree above, Properties and Events below, a filter, and what the property is. Components opens on the right.
Both are tool windows the user may move; they are shown by Design and leave with it, and what stood there
comes back. The status panel with its memo goes.

Ruling: the Object Inspector takes the left side, not the right as the shell design says — a side shows one
window at a time, and both are needed at once — cost if wrong: one line of layout.

**Canvas.** Click, Ctrl or Shift click, rubber band, Esc to the parent, Tab through the controls; drag and
eight handles with the grid, guidelines and a size hint; arrow keys with Ctrl and Shift as in Lazarus;
Delete, cut, copy, paste, Undo; double click for the default event or editor; a context menu with the
component's actions, align, order, tab order and the rest; components without a window as icons; drop from
the palette by click, by drawing a rectangle, and by double click.

**Menus.** The menu bar of a form is drawn above its client area. Selecting a menu or one of its items opens
the menu editor under the canvas: the items as a tree, with add, submenu, separator, move, indent and delete.
Its changes are the same `create`, `order`, `parent` and `delete` as on the canvas, so Undo knows them.

**Anchors.** Anchor Editor in the canvas menu opens a strip under the canvas, where Lazarus has a window: for
each side whether it holds, the parent or neighbour it goes to, which side of it, and the space; and the space
around. A neighbour is offered with its near side first. Each choice is one change, for all that is selected.

**Another class.** Change Class offers the registered classes of the same kind by page. The host swaps the class
in the text and reads it again, passing over what the new class does not have; events whose parameters differ
are let go. The unit's field, its `uses` and the project's packages follow.

**Checked against the source.** The menus of Lazarus's designer (`designer/designer.pp`) and Object Inspector
were compared entry by entry on 2026-12-23. Left out on purpose: Save as XML; Center a Lost Window, which a
form in a tab cannot become; the page of restricted properties; and the property help from the LCL's
documentation, which is not installed with it.

**New forms.** New Form, New Frame and New Data Module in the File menu write the unit and its `.lfm`, add
the unit to the project and open it in Design. `tyfpcode.lazarus.lpitext` edits the `.lpi` as text and
`formunit` the `.lpr`, each only in the lines the change needs; the providers still only read. The package
that owns a placed component joins the project's requirements. A form renamed in Design is renamed in the
`.lpi` and the `.lpr` when it is saved. Without a project the same items open the flow of New Item.

**Designers with other packages.** The delivered host links the packages of a fresh Lazarus and TyControls.
The Designer Packages page lists the packages installed in the user's Lazarus (`staticpackages.inc`), takes
any other `.lpk`, and builds a host that requires them with the user's own lazbuild, in the background, into
`%LOCALAPPDATA%\tyfpcode\designers\<key>`. The key covers the delivered host, the Lazarus folder and the
`.lpk` files of the chosen packages, so an update of any of them asks for a new build; a package whose units
changed and whose `.lpk` did not is built again with the page's button. A new host must pass its own check before the designer switches to it; until then, and
whenever it is missing, the delivered one serves. The page needs the sources of TyFPCode beside the program.

## Checked against Lazarus

The acceptance record goes through this list on TyFPCode's own forms and on forms of the Lazarus examples.

1. Every component Lazarus shows on a fresh installation, and TyControls', is on the palette with its icon,
   can be found by name, and can be placed.
2. For every registered class, the inspector shows the rows Lazarus's own inspector would build, with its
   value lists, dialogs and defaults, for one component and for several.
3. Every event is listed with the handlers that fit it; double click makes the method and goes to it.
4. A placed, renamed or deleted component appears in, changes in or leaves the unit.
5. The unit with the form compiles after any of it.
6. Everything done in Design can be undone, redone, saved and discarded.
7. A form read and written without a change has the same text.
8. Frames, forms that inherit from another form, and data modules open and can be changed.
9. A crash, a missing class or invalid text costs no work and says what to do.
10. Selection answers at once, a drag follows the mouse, and a change is drawn within 200 ms on the main
    form.
