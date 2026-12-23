# Workbench performance — where the time goes, what was expected, what was measured

**Asked for:** by the customer on 2026-12-22: everything feels sluggish and opening the designer is
unbearably slow; analyse each page and each operation, its bottleneck, its expected and its actual value.
**Version:** `0.9.414.0`, second round `0.9.415.0`. **Branch:** `feature/0.9-tycontrols-4-alpha`.
**Gate:** not run for this branch, at the customer's request; covered by the one at `031d958` (0.9.417.0),
which holds both rounds. **Accepted** 2026-12-23 with the window check of 0.9.417.0
([`stage-3.md`](stage-3.md)).

The customer then asked for the rest: the editor is fast enough and ATSynEdit stays as it is, but every other
operation still stutters and makes them wait. The second round, at the end, answers that. It also corrects
what the first round blamed for the side bar, the panel and resizing.

## How it was measured

- Release build, window 2540x1248 at 96 DPI, Windows 10 in a virtual machine (Xeon Silver 4216,
  2.1 GHz), painting in software.
- A probe outside the repository drives the real `TMainForm` on a desktop of its own: it posts the
  mouse and key messages a user would cause, then waits until no paint or message is left.
- "Before" is the TyControls pin `0e2f47580` without the fixes (`87fecd8`); "After" is `947c91c`, 0.9.414.0.
- Times are milliseconds until the window has settled; two numbers are the median and the 95th
  percentile of 10 to 25 repetitions. Each value is the best round of five (before) or three (after),
  because other GUI tests ran on the machine the whole time: they make every window call wait and inflate
  elapsed time by two to four times. CPU time, the UI thread's own cycles, is less affected and is the
  fairer comparison.
- Expected values come from spec 31.17 (typing 16 ms, workspace 2 s, designer feedback 33 ms, idle below
  1%) and the shell design (window 270 ms). Where they are silent this record chose: 100 ms for a page,
  tab, panel or popover, 50 ms for a query, 33 ms for a resize step, 16 ms for a hover, 500 ms for a theme
  or a 13,000-line unit, 1 s for the first design.

## Results

### Start-up

| Operation | Expected | Before | After | CPU before | CPU after | Where the time goes |
| --- | --- | --- | --- | --- | --- | --- |
| Create the window | 270 | 1071 | 744 | 675 | 530 | Icon lists grew by one icon at a time and told every control each time; panels painted rounded corners nobody sees |
| First paint of the window | 100 | 637 | 610 | 446 | 425 | Creating about 250 window handles, one per TyControls button and scroll bar (R36); a full software paint of 2540x1248 |
| Open the project group | 2000 | 658 | 415 | 548 | 441 | Git ran on the UI thread; the Problems and API Explorer views redrew on every poll |

### Code editor, a 122-line unit

| Operation | Expected | Before | After | CPU before | CPU after | Where the time goes |
| --- | --- | --- | --- | --- | --- | --- |
| Open the unit | 100 | 633 | 259 | 326 | 207 | The shell lays out and repaints around a new tab |
| Caret down | 16 | 38 / 253 | 34 / 54 | 40 | 30 | ATSynEdit repaints its whole surface for one caret step (F163) |
| Type a character | 16 | 35 / 53 | 33 / 44 | 35 | 29 | The same repaint; before, the text was also read and compared several times per key |
| Press Enter | 16 | 66 / 119 | 53 / 86 | 66 | 54 | The same repaint |
| Page down | 16 | 39 / 94 | 37 / 72 | 33 | 31 | The same repaint |
| Wheel step | 16 | 36 / 68 | 34 / 38 | 32 | 30 | The same repaint |

### Code editor, `ide/tyfpcode.mainform.pas` (13,296 lines)

| Operation | Expected | Before | After | CPU before | CPU after | Where the time goes |
| --- | --- | --- | --- | --- | --- | --- |
| Open the unit | 500 | 234 | 222 | 206 | 187 | Reading the file and one full paint; before, the paint also shaped ligatures the font lacks |
| Caret down | 16 | 64 / 217 | 40 / 60 | 60 | 40 | The same whole repaint |
| Type a character | 16 | 93 / 146 | 40 / 64 | 85 | 37 | The repaint; before, also whole copies of the text for undo, for the worker and for comparisons |
| Press Enter | 16 | 144 / 204 | 74 / 88 | 134 | 70 | The repaint and the line table |
| Page down | 16 | 68 / 130 | 39 / 77 | 54 | 40 | The same whole repaint |
| Wheel step | 16 | 40 / 83 | 28 / 43 | 40 | 29 | The same whole repaint |

### Tabs and layout

| Operation | Expected | Before | After | CPU before | CPU after | Where the time goes |
| --- | --- | --- | --- | --- | --- | --- |
| Switch to Welcome | 100 | 437 | 249 | 374 | 276 | The editor area gives way to the page: a layout and a repaint of that area |
| Switch to a unit | 100 | 186 | 107 | 157 | 98 | The editor comes back and repaints |
| Hide the side bar | 100 | 936 | 372 | 674 | 306 | Painting hosts nobody sees and a picture of the whole host for each thin frame (corrected in the second round); before, also two layouts and a copy of the old editor picture pixel by pixel |
| Show the side bar | 100 | 963 | 438 | 698 | 360 | The same, with the views in the side bar |
| Hide the panel | 100 | 432 | 169 | 377 | 170 | The same, less to move |
| Show the panel | 100 | 409 | 139 | 292 | 128 | The same |
| One step of resizing the window | 33 | 690 / 1075 | 384 / 671 | 508 | 320 | The same for the whole window; every step repaints everything |

### Command Center

| Operation | Expected | Before | After | CPU before | CPU after | Where the time goes |
| --- | --- | --- | --- | --- | --- | --- |
| Open | 100 | 873 | 374 | 364 | 226 | 42% is creating and showing the popover window, 17% drawing the rows |
| Type a file query | 50 | 82 | 65 | 77 | 55 | Drawing the result rows |
| Type a command query | 50 | 19 | 21 | 17 | 18 | Within budget |
| Close | 100 | 22 | 25 | 16 | 18 | Within budget |
| Open again | 100 | 182 | 118 | 138 | 86 | The popover window |

### Side bar pages

| Operation | Expected | Before | After | CPU before | CPU after | Where the time goes |
| --- | --- | --- | --- | --- | --- | --- |
| Project | 100 | 348 | 201 | 180 | 158 | Creating the window handles on the first show, and painting it; the tree draws its icons one by one (R33) |
| Search | 100 | 205 | 140 | 126 | 95 | Creating the window handles on the first show, and painting it |
| Source Control | 100 | 213 | 263 | 111 | 187 | The tree of changes. Before, the view mostly showed only the error of F166 here, so the two values do not show the same content |
| Debug | 100 | 168 | 99 | 113 | 80 | Creating the window handles on the first show, and painting it |
| Explorer | 100 | 177 | 140 | 141 | 117 | The tree draws its icons one by one (R33) |

### Panel pages

| Operation | Expected | Before | After | CPU before | CPU after | Where the time goes |
| --- | --- | --- | --- | --- | --- | --- |
| Problems | 100 | 235 | 150 | 131 | 113 | Creating the window handles on the first show, and painting it |
| Output | 100 | 133 | 51 | 82 | 42 | Within budget |
| Terminal | 100 | 221 | 211 | 146 | 139 | Creating the window handles on the first show, and painting it |
| Tasks | 100 | 278 | 166 | 135 | 121 | Creating the window handles on the first show, and painting it |

### Pointer

| Operation | Expected | Before | After | CPU before | CPU after | Where the time goes |
| --- | --- | --- | --- | --- | --- | --- |
| Across the document tabs | 16 | 5 / 18 | 5 / 8 | 5 | 4 | Within budget at the median |
| Down the activity bar | 16 | 8 / 22 | 6 / 13 | 7 | 6 | Within budget at the median |
| Down the folder tree | 16 | 7 / 17 | 8 / 15 | 6 | 6 | Within budget |
| Across the status bar | 16 | 8 / 15 | 8 / 12 | 6 | 7 | Within budget; the whole bar repaints (R35) |
| Across the menu bar | 16 | 22 / 60 | 13 / 23 | 15 | 11 | The bar measures its captions again (R34) |

### Theme

| Operation | Expected | Before | After | CPU before | CPU after | Where the time goes |
| --- | --- | --- | --- | --- | --- | --- |
| Dark to light | 500 | 1058 | 558 | 732 | 508 | Every control repaints in the new style |
| Light to dark | 500 | 634 | 535 | 583 | 462 | The same |

### Designer

| Operation | Expected | Before | After | CPU before | CPU after | Where the time goes |
| --- | --- | --- | --- | --- | --- | --- |
| First Design, a frame | 1000 | 1165 | 612 | 913 | 372 | The host started only on the click, on the UI thread, and built each window twice |
| First Design, the main form | 1000 | 1143 | 748 | 916 | 322 | The same |
| Select a component | 33 | 24 | 25 | 24 | 24 | Within budget at the median |
| Back to Code | 100 | 606 | 230 | 479 | 205 | The design panel goes and the editor area grows: a layout of the window |
| Design again | 100 | 697 | 282 | 639 | 241 | The same, and the picture |
| LFM view | 200 | 568 | 556 | 540 | 233 | The text goes into the shared editor |
| Code again | 100 | 50 | 85 | 51 | 77 | Within budget. One round before took 50, the other four 142 to 529; after, 85 to 117 |

### At rest

| State | Expected | Before | After |
| --- | --- | --- | --- |
| Welcome | < 1% | 4.7% | 5.7% |
| Project open | < 1% | 17.2% | 4.7% |
| 13,296-line unit open | < 1% | 21.8% | 6.3% |
| Design open | < 1% | 28.4% | 4.9% |

Shares of one core. Three to four points of each value are the probe's own message loop. Measured apart, the
window's poll takes 0.2 to 0.4 ms every 50 ms, 0.4 to 0.8% of one core, and the LCL's message loop brings
the program at rest to 1 to 2% of one core.

### A Debug build

A Debug build is what `lazbuild --bm=Debug` and the Lazarus IDE give, and it was much slower in the designer.
Before: one round on a quiet machine. After: the best of two.

| Operation | Expected | Before | After |
| --- | --- | --- | --- |
| Create the window | 270 | 1335 | 716 |
| Type a character, 13,296 lines | 16 | 126 / 268 | 71 / 114 |
| Press Enter, 13,296 lines | 16 | 131 / 218 | 74 / 176 |
| Hide the side bar | 100 | 885 | 358 |
| Show the side bar | 100 | 779 | 462 |
| One step of resizing the window | 33 | 569 / 910 | 341 / 373 |
| First Design, the main form | 1000 | 5021 | 794 |
| First Design, a frame | 1000 | 2134 | 685 |
| Select a component, the main form | 33 | 184 | 100 |
| Back to Code, the main form | 100 | 962 | 387 |
| Design again, the main form | 100 | 1199 | 378 |

The very first start of a freshly built executable took another 0.8 to 3 s, on the UI thread, before the
fixes. The virus scanner on this machine is the likely reason, not proven; the designer host now starts
on a thread, so the window no longer waits for it.

## What was wrong and is fixed

| Cause | Fix |
| --- | --- |
| Views redrew, looked projects up and read files on every 50 ms poll | They follow a revision or a change on disk (`172dd7f`, `bf7c171`, `e5246cf`, `39ecf56`, `83c44ed`, `bfad52d`) |
| Git ran on the UI thread | It runs on a thread, after a change on disk (`28eb5ae`) |
| A busy language worker could hold the window for good (F157) | A thread writes to each child (`fc19819`) |
| Typing compared, copied and sent the whole text for each key, and undo kept whole copies (F158) | One read per key, differences for undo, the worker gets the text once typing settles (`02fa870`, `226fa71`, `833530d`, `017b1ad`) |
| The editor shaped ligatures its font does not have | Ligatures are off (`0655223`) |
| An editor that grew copied its old picture pixel by pixel, 134 to 164 ms (Debug) | It drops the picture first, 15 to 21 ms (`7639e3f`) |
| Rounded panels behind the workbench cost about 39 ms per repaint at window size (R31) | They are square (`902220b`) |
| Each view baked its own icons, one at a time (R32) | One shared list, baked once per render (`2369806`) |
| Showing or hiding a bar laid the window out twice | Once: 450 to 325 ms of CPU for the side bar (`30c9135`) |
| The designer host was a 203 MB executable started on the UI thread at the first click (F159) | Symbols beside it, started on a thread when a form unit is shown (`36e6b0e`, `6998d15`, `dda6b83`, `0d33eeb`) |
| The host built each control's window twice | Once: the main form opens in 313 instead of 976 ms (`9081f93`) |
| The code editor came back over an open design (F164) | It stays hidden (`d0b75b9`) |

Found on the way and fixed: the designer host's half-finished registration (F160), a Git lock left behind
when the window closes (F165) and Git's warnings taken for a diff (F166).

## What is still over its budget

- **Caret, typing, scrolling: about 25 to 40 ms against 16.** ATSynEdit repaints its whole surface each
  time. Repainting only the changed lines is work for ATSynEdit (F163).
- **Side bar, panel and window resizing.** This record first blamed moving about 250 window handles. That was
  wrong: a side bar toggle moves 13 windows. See the second round.
- **Start-up, theme and the first show of a page**: creating window handles (R36) and software painting (R31
  to R35).
- **At rest: 1 to 2% of one core against 1%.** What is left is mostly the message loop around a 50 ms timer.

## Tests of the first round

The full suite holds 3650 tests, 58 more than at 0.9.413.0. It ran at git `947c91c`, suite by suite, six at
a time, the two suites that move the real cursor on their own at the end: 3647 passed. The other three
measure elapsed time or depend on a child's speed, failed while the machine was full, and passed alone three
times out of three (F167). The script suites `test-build.ps1` and `test-gate.ps1` pass. The gate itself,
with its boundary checks, has not run.

## Window check

1. Open `tyfpcode.lpg` and `ide/tyfpcode.mainform.pas`; type, hold the down arrow, scroll with the wheel,
   and undo and redo a few steps.
2. Toggle the side bar (Ctrl+B) and the panel (Ctrl+Shift+J), drag the window's edge, and switch between the
   side bar's and the panel's pages.
3. Choose Design on that unit: a gear turns while the form loads, then the form shows. Go to Code and back,
   to LFM, and to a frame such as `src/ui/tyfpcode.ui.tasksframe.pas`.
4. In Source Control, edit a file, see it listed with its change, close the window, and commit from a
   terminal: no `index.lock` is in the way.
5. Look at the workbench's panels in both themes: they are square, and nothing else is drawn differently.

# Second round — everything but the editor

**Version:** `0.9.415.0`. **Gate** and **window check:** as at the top of this document.

## The machine itself

The largest single cause was outside the program. Windows in this virtual machine read its high-resolution
clock through the hypervisor. "After" is the same machine with the remedy below:

| Measured | Before | After | Usual |
| --- | --- | --- | --- |
| One `QueryPerformanceCounter` | 8 to 11.5 us | 0.024 us | well below 1 us |
| `GetForegroundWindow` | 37 to 55 us | 0.59 us | below 1 us |
| `GetCursorPos`, `PeekMessage` | 92 us | 1.0, 1.5 us | a few us |
| `GetDC` and `ReleaseDC` | 168 us | 11 us | a few us |
| Move / resize one child window | 1.5 / 2.0 ms | 0.15 / 0.14 ms | tens of us |
| Create and destroy one child window | 7.9 ms | 1.1 ms | below 0.5 ms |
| A plain system call | 0.16 to 0.23 us | 0.15 us | the same |

The "usual" column is experience, not a measurement on this hardware.

**Cause, corrected after the round.** Windows ran under its own Hyper-V inside the KVM virtual machine, so
it was a guest within a guest. The hypervisor above Windows named itself `Microsoft Hv` build 19041, gave this
Windows the right to create partitions, and showed no KVM signature; virtualization-based security was running,
with none of its services on. That inner Hyper-V offered no reference clock page (`TscSequence` was 0), so each
reading left through both hypervisors: a bare `CPUID` cost 8.4 to 10.5 us, the same as one clock reading. With
the inner Hyper-V off it costs 1.0 us, KVM's signature shows, and the clock page is valid.
The first version of this section blamed the clock of the KVM host; nothing measured showed that.

Window calls also wait for one another: with 16 threads calling, `GetForegroundWindow` took 219 instead of
37 us, and takes 14 instead of 0.6 us now. That fits any
other busy window program slowing every window down, which was not measured directly.

The remedy, applied by the customer on 2026-12-22 at 22:20: `bcdedit /set hypervisorlaunchtype off` as an
administrator, then a restart. `auto` turns the inner Hyper-V on again. Both WSL distributions here are
version 1 and do not need it; WSL 2, Hyper-V machines, Windows Sandbox and Claude's Cowork machine would. To
keep it, QEMU's documentation asks for `hv-frequencies` with `hv-reenlightenment`, which Proxmox accepts only
in a custom model in `/etc/pve/virtual-guest/cpu-models.conf`. Not tried here.

## Results

Release build, the same window and probe. "Before" is 0.9.414.0, the end of the first round. Old and new ran
in turn on the same evening; each value is the best of two or three rounds, elapsed / CPU milliseconds. "Clock
repaired" is 0.9.415.0 again after the restart, the best of two rounds.

| Operation | Expected | Before | After | Clock repaired |
| --- | --- | --- | --- | --- |
| Switch to a small unit | 100 | 123 / 118 | 68 / 57 | 42 / 44 |
| Hide the side bar | 100 | 329 / 331 | 199 / 148 | 93 / 96 |
| Show the side bar | 100 | 308 / 306 | 234 / 201 | 93 / 97 |
| Hide the panel | 100 | 147 / 153 | 141 / 92 | 68 / 69 |
| Show the panel | 100 | 184 / 178 | 77 / 72 | 50 / 52 |
| One step of resizing the window | 33 | 418 / 317 | 203 / 143 | 102 / 102 |
| Command Center, open | 100 | 202 / 169 | 163 / 108 | 74 / 67 |
| Command Center, open again | 100 | 115 / 96 | 61 / 45 | 39 / 40 |
| Command Center, type a file query | 50 | 49 / 51 | 48 / 38 | 34 / 36 |
| Project page | 100 | 179 / 142 | 165 / 105 | 58 / 51 |
| Search page | 100 | 160 / 121 | 99 / 76 | 32 / 27 |
| Source Control page | 100 | 215 / 183 | 188 / 142 | 99 / 103 |
| Debug page | 100 | 96 / 90 | 116 / 79 | 38 / 39 |
| Explorer page | 100 | 173 / 144 | 130 / 100 | 51 / 52 |
| Problems page | 100 | 159 / 120 | 102 / 71 | 29 / 27 |
| Output page | 100 | 55 / 54 | 42 / 34 | 20 / 21 |
| Terminal page | 100 | 209 / 174 | 169 / 104 | 57 / 40 |
| Tasks page | 100 | 155 / 131 | 89 / 75 | 28 / 29 |
| Theme, dark to light | 500 | 545 / 570 | 476 / 372 | 223 / 229 |
| Theme, light to dark | 500 | 431 / 440 | 376 / 294 | 193 / 200 |
| First Design, the main form | 1000 | 621 / 377 | 441 / 207 | 140 / 105 |
| Back to Code, the main form | 100 | 224 / 203 | 112 / 89 | 43 / 45 |
| Design again, the main form | 100 | 321 / 253 | 210 / 142 | 75 / 78 |
| LFM view, the main form | 200 | 349 / 244 | 152 / 95 | 53 / 55 |
| Create the window | 270 | 595 / 511 | 615 / 439 | 275 / 236 |
| First paint of the window | 100 | 659 / 472 | 558 / 305 | 169 / 138 |

The probe acts without a pause, so it opens the pages before the window has built them in advance. A user who
starts to work ten seconds after the start finds them built. The editor's own operations cost what they did
before.

The probe had no steps for the operations below in the first round. "Before" is one round of the same code
taken when the steps were added, so read small differences with care.

| Operation | Expected | Before | After | Clock repaired |
| --- | --- | --- | --- | --- |
| Workspace search, 40 hits | 300 | 1429 / 1588, window blocked | 6 / 4 until the window is free; the hits follow within about 0.5 s | 2 / 2 |
| Workspace search, many hits | 1000 | 1378 / 1304, window blocked | 3 / 3, the same | 2 / 2 |
| Go to definition, first | 200 | 726 / 210 | 686 / 254, the worker reads the project | 519 / 91 |
| Go to definition, again | 100 | 134 / 84 | 144 / 91 | 60 / 41 |
| Completion, first | 150 | 291 / 82 | 255 / 66 | 197 / 23 |
| Completion, again | 150 | 133 / 43 | 140 / 41 | 91 / 13 |
| References | 500 | 571 / 145 | 514 / 101 | 312 / 42 |
| Find bar, open / close | 100 | 283 / 207 | 161 / 99 | 54 / 47 |
| Notifications, open | 100 | 756 / 149 | 82 / 71 | 27 / 23 |
| Open the File menu | 100 | 81 / 59 | 57 / 47 | 13 / 13 |
| Click a row in the folder tree | 50 | 136 / 104 | 113 / 99 | 41 / 40 |
| Click a row in the project tree | 50 | 55 / 48 | 33 / 32 | 20 / 21 |
| Settings tab, open | 300 | 556 / 391 | 229 / 236 | 184 / 185 |
| Welcome tab, open | 200 | 300 / 206 | 74 / 67 | 39 / 40 |
| API Explorer tab, open | 200 | 342 / 266 | 171 / 151 | 129 / 131 |
| Close a tab | 100 | 114 / 88 | 54 / 51 | 30 / 31 |

The find bar row gives elapsed time only, open and close.

## What was wrong and is fixed

| Cause | Fix |
| --- | --- |
| A workspace search read and searched every file on the UI thread, found where each hit is by counting from the start of the file, and missed a hit that touches the one before | One pass over each file, on a thread; a newer search ends the older one (`abb0446`, `c4e0b29`) |
| An answer from a worker or a thread waited for the next 50 ms tick, and a chosen command too | A 10 ms timer runs only while an answer is due (`c4e0b29`) |
| Panels and frames were painted in full although their children cover them | They are not painted (`66ec954`, `9e643d7`) |
| A framed host builds a picture of its whole area for a frame one pixel wide at every change of size (R40) | The two hosts around the editor have no frame (`765e314`) |
| The chosen document tab faded in over nine repaints | It shows at once (`fdd8519`) |
| Choosing a tab drew the editor twice, the second time for debug marks that had not changed | Once (`b833c42`, `9683557`) |
| The outline emptied and was asked for again at each change of tab | A file shows the outline it had (`d48ee6d`) |
| Popovers built all their windows at each opening (R41), and a page on the click that first shows it | Both are built while nobody acts, and popovers keep them (`9b0fc93`, `32f40b8`) |
| Each toggle or change of page wrote the settings file during the click | It is written a second later, and on closing; a file that cannot be written is tried again and named in the notifications (`ca2ef24`, `6505607`) |
| The Problems tree looked nodes up one by one (`68b6fe5`), and each new row of a list was looked up (`afc71dd`) | An index by place; the row's number is known |
| Opening the settings noted that file as a recent file, which changed it under the editor: a "changed on disk" bar and a second drawing | The settings file is not a recent file, and what is pending is written first (`54ad9ef`, `34f187d`) |

One thing looks different: where a host's frame and its neighbour's edge drew two separator lines side by
side, there is one.

## What is still over its budget

With the clock repaired, the side bar, the panel, every page and the folder tree are within their budgets.
These are not:

- **Resizing, 102 ms a step against 33.** Tool window bars render their whole area for a visible strip (R38).
  Before the restart about half of a step was `SetWindowPos`; the step has not been sampled again since.
- **Switch to Welcome, 200 ms against 100.** The restart did not change it. Half is ATSynEdit copying its old
  picture pixel by pixel when it grows. ATSynEdit stays as it is, at the customer's request.
- **First paint of the window, 169 ms against 100**, after 275 ms for creating the window handles (R36).
- **The first answer of the language worker**: go to definition 519 ms against 200, completion 197 against
  150. The worker reads the project; the window stays free.

## Tests of the second round

The full suite holds 3691 tests, 41 more than in the first round. It ran suite by suite, several at a time.
The suites without a window ran at git `f9fdd6b`: 2890 of 2891 passed, and `AppendingToALongOutputStaysFast`
(F167: 110 instead of 100 ms on a full machine) passed alone. The window suites passed at the same commit,
700 of 700. The overlays ran after the last change to the product: 98 of 98 in one process; run one by one
beside each other, one test found no project open, and passed alone twice. Two tests came with that last
change, about a settings file that cannot be written, and passed with the three that touch the same code.

Each fix was seen to fail its test first, or was taken out again to see the test fail, except the row number
of a list (`afc71dd`), which only saves a look-up and has no test of its own. The tests that type
now send the key press before the character, as a keyboard does: a popover that keeps its windows drops a
character without a key press after Escape.

The script suites `test-build.ps1` and `test-gate.ps1` pass. The gate itself has not run.

## Window check of the second round

1. Switch between tabs, toggle the side bar (Ctrl+B) and the panel (Ctrl+Shift+J), and drag the window's edge.
2. Search the workspace for a common word: the window stays usable, and the hits arrive while you look.
3. Open the Command Center twice, and rename a symbol with F2 twice; type at once each time: no letter is lost.
4. Hide the side bar, open Settings at once: no bar says that the file changed on disk.
5. Wait ten seconds after the start, then open each page of the side bar and the panel for the first time.
6. If a second monitor has another scale, move the window there and open the Command Center: it has the right
   size.
