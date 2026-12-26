# Steering a stopped program — design

**Status:** approved by the customer on 2026-12-25, with the threads in the Call Stack and property writes included.

**Why:** the debugger of 0.9.432.0 shows a stopped program well and can do little with it. The customer chose all four
things its design had left for later, to be built together: threads, restarting, moving the next statement and
changing strings. Visual Studio stays the model.

**Authority:** product spec §19.4 (Stop Epoch), §19.8 (threads and frames), §19.10 (Set Variable is an explicit
command), §19.13 (no Edit and Continue), §33.7; [`2026-12-25-tyfpcode-debugger-design.md`](2026-12-25-tyfpcode-debugger-design.md),
whose side bar, trees, menus and rules this one keeps.

## Goals

1. Every thread of the program can be seen with the line of the source it is at, and looked into.
2. One key starts the program again, with what has been changed in the source.
3. The next line to run can be chosen, by dragging the arrow.
4. A string can be changed wherever it is shown, `Caption` included.

**Failure would be:** a program that misbehaves because of what the debugger did to it, without having been warned.

## What was tried

A program with a waiting thread, a counting one, every kind of string, loops and `try` blocks, for 64 and 32 bit, and a
small LCL program, driven through FpDebug of Lazarus 4.4.

| Question | Answer |
| --- | --- |
| Threads and their names | all are listed; a name given with `NameThreadForDebugging` is known |
| The stack of a waiting thread, 64 bit | FpDebug lost it inside the run-time library in one of three cases. With the unwind tables of Windows (`StackWalk64`) it was whole in each, down to `Execute`, 0.2 to 3 ms for a thread and 15 to 20 ms once |
| The same, 32 bit | whole as it is |
| Moving forward, back, into and out of a loop | works on both |
| Moving into a `try` block | works for 64 bit. For 32 bit an exception raised there afterwards ended the program, because the block had never been entered |
| Changing `AnsiString`, `UTF8String`, `UnicodeString`, `WideString`, Chinese included | works on both through the program's own assignment; a second variable that shared the text kept its own, and no memory was lost |
| Changing a property through its write function | works on both |

Lazarus has the command for the next statement in its menus, but its FpDebug debugger does not carry it out.

## Approaches

| Question | Considered | Chosen |
| --- | --- | --- |
| Where the threads are | (a) in the Call Stack, a thread being a line that opens to its frames; (b) a section Threads of its own above it | (a): in a narrow bar a fifth section takes the room of the others, and the two would have to be read together anyway. VS Code does it so. (b) is what Visual Studio does with more room |
| Stacks for 64 bit | (a) FpDebug's guess; (b) the tables of Windows | (b), with (a) where the tables give nothing |
| Moving | (a) only a command; (b) dragging the arrow as well | (b), as in Visual Studio |
| Changing a string | (a) overwrite it in place; (b) let the program assign a new one | (b): it may be longer, and what others share stays |
| Properties | (a) refuse them, as today; (b) call the write function | (b), see "Changing a string" |

## Threads

```text
 v Call Stack
   v Main               | stopped here
       TForm1.Load      | unit1.pas:40
       TForm1.Click     | unit1.pas:28
     > [External Code]  | 11
       $main            | project1.lpr:19
   > Loader             | Execute  unit2.pas:52
   > TCounter           | Execute  unit2.pas:77
   > System threads     | 3
```

- A program with one thread of its own looks as it does today: only the frames, without a line for the thread.
- With more, each has a line: its name, else the class of its thread object, else its number; the first is `Main`.
  Beside it stands where it is in the program's own source. The stopped thread comes first and is open. The others
  are asked for their frames when they are opened.
- Threads that run no code of the program are Windows' own; they share one line at the end.
- Frames without source that follow each other share one grey line, **[External Code]**, with their number. It opens.
- A double click or `Enter` on a frame of any thread goes there. Locals, Watch and Evaluate then show that thread, and
  the line of state above names it. Steps go on in the thread that is looked at, as in Visual Studio. When another one
  reaches a breakpoint meanwhile, the program stops there.
- Functions are always called in the thread that stopped, whichever is looked at: another one may be waiting in Windows
  and would not answer.

Ruling: a program with one thread shows no line for it — most programs have one, and the bar is narrow — cost if wrong:
one condition.

## Restart

- **Restart Debugging**, `Ctrl+Shift+F5`, in the Run menu, the Command Center and as a button beside Stop, while a
  program is debugged. It ends the program and then does what Start Debugging does: builds what has changed and starts.
- Breakpoints, watches, what is open in the trees and the parameters stay. A test that is debugged starts as that test.
- Nothing is asked. When the build fails, its problems are shown and no program runs.

## The next statement

- The arrow in the gutter can be dragged to another line. While it is dragged the line under it is marked, and lines
  where it cannot go show it. `Esc` leaves it where it was.
- **Set Next Statement** is in the menus of the gutter and of the editor, and `Ctrl+Shift+F10` takes the caret's line.
- Nothing between is run and no value changes. Locals and Watch are read again.
- It is refused, with the reason in a notification, for a line without code, a line of another routine, a thread that
  is not in source of its own, and at an exception, where the routine has already been left.
- In a 32-bit program it is refused too when the way leads into or out of a `try` block.

Ruling: refused and not asked about for 32 bit — the program would break at some later place, where nobody thinks of
the arrow any more — cost if wrong: one question instead of one refusal.

## Changing a string

- `F2` or a double click in the column Value, as for numbers, for `string`, `AnsiString`, `UTF8String`, `UnicodeString`,
  `WideString`, `ShortString` and arrays of characters; in Locals, in opened objects, in Watch and in Evaluate.
- Text in quotes is read as Pascal reads it, `'a''b'#13#10'c'`. Anything else is the text itself.
- The text is written in the code page of the string. A character it does not have, and a text longer than a
  `ShortString` or an array holds, are refused.
- A `PChar` stays as it is: its address can be changed, the text behind it cannot, because the program may free it.

**Properties:** a property with a write function is changed through it, so that a new `Caption` also shows in the
window. This holds for numbers, booleans and enumerations as well. The function has one second, as the read functions
have. One that raises an exception reports it, and the value stays. A property without a write function says that it can
only be read.

Ruling: property writes belong to this round though the earlier design left them out — in an LCL program nearly every
string one wants to change is a property, and writing its field would show nothing — cost if wrong: one more kind of
call into the program.

## Between the window and the adapter

Appended to the protocol, nothing renumbered: a verb for the threads and one for the next statement. A stack is asked
for with the number of its thread, which every request has carried from the beginning. A thread has a number, a name, a
class, its first place in the source and whether it runs code of the program. Answers belong to one Stop Epoch, and an
older one is dropped. The window waits for nothing.

`src/debug` keeps the threads and decides what is asked, without LCL. Whether a line lies in a `try` block is read from
the source in `src/lang`, and the adapter is told.

## Measures

| What | At most |
| --- | --- |
| The threads of a program with twenty, with their places | 100 ms |
| The frames of one thread | 50 ms |
| From dropping the arrow to the new line | 100 ms |
| Changing a string | 100 ms |
| Restarting without a build, until the program runs | 1 s |

A step in a program with one thread takes no longer than today, 79 ms for ten locals.

## Checked by

The suites drive the real adapter with the program of the experiments, for 64 and 32 bit: a waiting thread is found at
its line, locals of another thread are read, a step goes on in it; the arrow moves forward, back and into a loop and is
refused in each case above; every kind of string is changed, shared ones too, and the program ends without lost memory;
a write function that raises, one that hangs. Then the customer's own example in the real window.

## Not part of this

Freezing and naming threads, moving at an exception, changing the text behind a `PChar`, Edit and Continue, pinned
hints, memory and registers.

## Left to the builder

Names of units and classes, icons, how the arrow is drawn while it is dragged, the order of the tasks.

Found while trying: at the end of a routine with strings, Step Over goes to its `begin` once more before `end`, because
the compiler clears the strings in code it assigns to that line. It is corrected in this round if FpDebug allows it, and
becomes a finding otherwise.
