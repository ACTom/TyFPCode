# Looking into a stopped program — design

**Status:** approved by the customer on 2026-12-25, with properties read when their node is opened.

**Why:** at the window check of 0.9.431.0 the customer called the debugger a toy. No page of it scrolls sideways,
though the side bar is narrow; an object cannot be opened, and a member that is a class shows only an address; a
watch takes a variable and nothing else, so `Sender`, declared `TObject` and really a button, cannot be looked at
as a button. They named Visual Studio as the model, as product spec §33.7 does.

**Decided by the customer:** the debugger stays in the side bar. The alternative, two halves in the bottom panel,
is off the table.

**Authority:** product spec §19.8 (a lazy, paged tree), §19.9 (Pascal values), §19.10 (evaluation and side effects),
§33.7; the workbench shell design; CLAUDE.md (TyControls first, no waiting for a worker, enums only appended).

## Goals

1. Any value can be opened, level by level, down to its last field: objects, records, arrays, pointers, interfaces.
2. An object is shown as what it really is, and as any other type on request.
3. Properties are shown, those with a read function too.
4. A watch takes an expression: casts, members, properties, elements, arithmetic, a format.
5. Nothing is cut off without a way to see it, however narrow the side bar is.

**Failure would be:** a tree that is there but flickers, forgets what was open at each step, or holds the window up.

## What was measured

An experimental adapter was asked about a copy of the customer's own program (LCL and TyControls, FPC 3.2.2, win64).

| Question | Answer |
| --- | --- |
| The real class of `Sender` | `TTyButton`, and every ancestor up to `TObject` |
| `TTyButton(Sender)` | works; 1239 members, 347 of them data, listed in 47 ms with visibility and declaring class |
| Properties that read a field (`Name`, `Tag`) | are in the debug information, no call needed |
| Published properties with a read function (`Caption`) | are in the program's type information; the function can be called: 67 properties of the button in 62 ms |
| Public properties with a read function | not in the debug information; the function is, so its name from the source is enough (`Twice` read by `GetTwice` gave 42) |
| A read function that raises an exception | comes back as an error, the program is as before |
| A read function that never returns | broken off after 1 s; locals and position were right again, the program stepped and ended with code 0 |
| Printing a `TStringList` in depth, as today | 1.5 s, so values must be short and be loaded when opened |

Two things the experiment left open and the first task must prove: a second call after one that was broken off (it
failed until the stopped thread is made the current one again), and the same with a 32-bit program. If the first
cannot be had, a call that was broken off is the last one until the next stop. If the second cannot, 32-bit programs
show properties that read a field and say of the others that they cannot be read.

## Approaches

| Question | Considered | Chosen |
| --- | --- | --- |
| What shows the values | (a) `TTyValueListEditor`, as now; (b) `TTyDrawGrid` with our own indentation; (c) `TTyTreeView` with columns | (c): it opens nodes on demand, scrolls both ways, edits in place, and no view of ours uses its columns yet. (a) has two columns and no levels |
| Who keeps a value that can be opened | (a) the window sends its path as text every time; (b) the adapter hands out numbers | (b): a path such as `Items[3]` is not always an expression. The numbers die when the program goes on |
| Where the names of read functions come from | (a) the language worker; (b) our symbol scanner | (b): it reads units on a thread without a project being analysed. It has to learn to keep a property's read function, which it skips today |
| Read functions | (a) never call; (b) a click for each; (c) call when Properties is opened | (c), with a switch in the settings, see "Properties" |

## The side bar

The view keeps its place, its buttons at the top and its accordion. From top to bottom: **Locals**, **Watch**,
**Call Stack**, **Breakpoints**. The section Evaluate goes; a dialog takes its place and leaves the room to the others.

```text
 > || (step buttons) []
 v Locals
   Name                | Value          | Type
   > Self              | {TForm1}       | TForm1
   v Sender            | {TTyButton}    | TObject {TTyButton}
     v Properties      | 67             |
         Caption       | 'TyButton1'    | TTranslateString
       > Font          | {TFont}        | TFont
       FKeyPress       | 0              | Word
     > inherited TTyCustomControl
     sum               | 605  (red)     | LongInt
   <=====scroll bar======>
 v Watch
   TTyButton(Sender).Caption | 'TyButton1' | TTranslateString
   Add a watch...
```

**Room in a narrow bar:**

- All four sections are trees with columns. Their columns have widths of their own and do not shrink with the bar;
  what does not fit is reached with the horizontal scroll bar.
- A column is dragged at its header; a double click on the divider fits it to what it holds. Widths are remembered.
- A cell that is cut off shows its whole text as a hint. Copy Value and Copy Expression are in the menu.
- The debug view remembers its own width of the side bar, 360 pixels at first. Going to another view brings that
  view's width back, so debugging can be wide without making the files wide.

Ruling: one width for the debug view and one for all others — the customer's complaint is the room, and a width for
every view would make the bar jump at each click — cost if wrong: one setting to drop.

**While the program runs** the values stay, greyed. **When it has ended** the trees are empty and say so. A routine
without debug information says that, and names the option to turn on.

## Opening a value

| Value | Its line | Inside |
| --- | --- | --- |
| Object | `{RealClass}`, type `Declared {RealClass}` when they differ | Properties, the fields of its own class, then `inherited X` with the fields of the ancestor and, inside, the next one |
| Record | its first fields, `(X: 1; Y: 2)` | its fields |
| Array | its first elements and its length | elements, in groups of 100 when there are more |
| Pointer | address | what it points to |
| String | its text, cut at 200 characters | nothing; Show Text opens the whole of it |
| Interface | `{RealClass}` when the object behind it can be found, else the address | as an object |
| Method, event | the routine's name and its object | the object |
| `nil` | `nil` | nothing |

- Properties stand only under Properties, once, inherited ones included; fields stand only under their class. So
  `Tag` is found in the one and `FTag` in the other.
- When the real class has no debug information, the nearest ancestor that has some is used for the fields, and the
  properties still come from the program's type information.
- What was open stays open at the next stop in the same routine. Lines are changed in place, so the tree neither
  flickers nor jumps. A value that differs from the last stop is red.
- At a stop the visible lines are asked for first, then what is open; a tree out of sight asks for nothing.

## Properties

The node **Properties** of an object lists all it has, inherited ones included, in alphabetical order. The published
ones come from the program itself, for any class. The public ones come from the source: when the node of a class is
opened for the first time, the unit of that class and those of its ancestors are scanned on the thread, libraries
included, and the names of the read functions go to the adapter with the request. Without the source the public ones
are missing. Indexed properties are listed with the type they return and are not read.

Opening the node calls the read functions of the lines that come into sight, and while it stays open they are called
again at each stop. Before that nothing is called; resting the pointer over a name and the conditions of breakpoints
never call anything (§19.10). For a call:

- only the stopped thread runs, breakpoints inside are passed over, and it has one second;
- one that raises shows `raised an exception`; one that does not return shows `did not answer in 1 s` and is not
  called again until the user asks with Refresh;
- what the function itself changed stays changed. The settings page **Debugger** gets the switch **Read properties
  through their functions**, on at first. It holds for watches too. When it is off, each such line shows `...` and is
  read by a click.

Ruling: on at first — Visual Studio does the same, and an object without its `Caption` is what was complained about;
the user opens the node, so the call is asked for (§19.10) — cost if wrong: the switch's first value.

## Looking at a value as another type

- The menu of a line has **View As**: its real class, each ancestor, and **Other Type...**, which takes a name.
- The choice is kept for that variable of that routine while the program runs, and **Declared Type** undoes it.
- A type that does not exist is refused in the dialog. A class the object does not descend from is shown anyway,
  with a warning sign, because the user may know better.

## Watch

- The last line is always free: typing there adds a watch. `Ctrl+F5` and a line's **Add Watch** do too.
- An expression may hold variables, members, casts, elements, comparisons and arithmetic, as today, and now
  properties, which are read at each stop. `Sender.Caption` works without a cast, because the real class is known.
- A format follows a comma: `x` hexadecimal, `d` decimal, `b` binary, `s` text behind a pointer, a number for that
  many elements behind a pointer.
- A call written out, `GetTwice()`, runs when it is typed and at Refresh, not at each stop: a function may do
  anything, a property is expected to only read.
- A result opens like a local. An expression that cannot be read shows why in the column Value.

This replaces the earlier rule that watches never call functions.

**Changing a value:** `F2` or a double click in the column Value, for locals, fields, elements and watches. What can
be written stays as it is today: numbers, characters, booleans, enumerations, sets, pointers.

## Over the editor, and Evaluate

- The pointer over a name in a stopped program shows its value, as today. When there is something inside, it shows
  the same tree in a popover that stays while the pointer is in it and closes on `Esc`. Opening Properties there
  calls functions as it does in the side bar.
- **Evaluate/Modify** (`Ctrl+F7`, as in Delphi and Lazarus) is a dialog: the expression with its history, the result
  as a tree whose values can be changed, Add Watch. It begins with the selection or the name under the caret. It is
  modal, as Visual Studio's QuickWatch: what is to stay in sight while stepping belongs in Watch.

## Call Stack and Breakpoints

- Call Stack: Routine, Place. A double click or `Enter` goes there and shows its locals. Routines without source are
  grey. The chosen one has an arrow.
- Breakpoints: Place with a check mark, Condition, Hits, which counts how often it was reached in this run and is
  brought up to date at each stop. The menu stays.

## Between the window and the adapter

Appended to the protocol, nothing renumbered: a verb that opens a value (number, first line, how many) and one that
reads properties; to a value its real type, its number (0 when nothing is inside), how many lines it has, what kind
of line it is, whether it can be written, and the expression that names it; to a breakpoint its hits. The numbers
belong to one Stop Epoch. An answer for an older one is dropped. The window waits for nothing.

`TTyDebugClient` keeps the rows; a model without LCL in `src/debug` decides what is open, what has changed and what to
ask next, so all of it is tested without a window. The frame only draws that model.

## Measures

| What | At most |
| --- | --- |
| From a step to the new values of twenty locals | 100 ms |
| Opening the button of the example, fields | 100 ms |
| Opening its 67 properties | 200 ms |
| The window's own work for one answer | 10 ms |
| Opening an array of a million elements | 100 ms |

## Checked by

The suites drive the real adapter with a program made for it: every kind of value in the table above, a real class
that differs from the declared one, a read function that raises, one that hangs, a 32-bit build. Then the customer's
own example in the real window: open `Self` and `Sender`, find `Caption`, watch `TTyButton(Sender).Caption` and
`Sender.Caption`, step, see `sum` in red, and reach every column in a side bar of 280 pixels.

## Not part of this

Threads, restarting, moving the next statement, changing strings, calling write functions, pinned hints, memory and
registers. The first four are what is missing next against Visual Studio; they follow in an order the customer picks.

## Left to the builder

The names of units and classes, how the numbers are kept in the adapter, the icons of the kinds of line, and the
order of tasks, except that calling functions is proved first.

TyControls: the tree neither fits a column to its content nor shows cut text by itself. Both go to
`docs/tycontrols-requests.md` before our own way around them is written.
