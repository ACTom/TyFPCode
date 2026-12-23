# TyControls answers the performance requests (the pin moves again) — acceptance record

**Version:** `0.9.419.0`. **Branch:** `feature/0.9-tycontrols-performance`, stacked on `feature/0.9-run-fixes`.
**Asked for:** by the customer on 2026-12-23, after the merge of 0.9.417.0: upgrade TyControls.
**Plan:** none of its own, like the move before it ([`tycontrols-4c.md`](tycontrols-4c.md)).
**Gate:** passed at `2a61886` (0.9.419.0, 3855 tests, no failure) on 2026-12-23, on its second run, in 37 minutes. It
covers `feature/0.9-run-fixes` too.
**Window check:** passed by the customer on 2026-12-23. **Accepted** 2026-12-23; the two branches merge in order.

The pin went from `0e2f47580` to `9556e311d`, TyControls' `main` of that day, 49 commits. The licence manifest
was regenerated and the notice names the new revision. All nine programs and the test program compiled without
a change.

## What became of the requests

| Request | In TyControls | In TyFPCode |
| --- | --- | --- |
| R31 rounded corners cost a picture of the whole control | #651, `be12c32f4` | The workbench's panels stay square: that is its look, and nothing depends on it for speed any more |
| R32 icon lists draw four sizes of every icon at once | #627, `c5230b283` | `MultiResolution` is on again in both lists; `AnotherSizeIsDrawnWhenItIsAskedFor` |
| R33 an icon takes 0.4 ms | #652, `6e9bd0ccd` | Nothing to remove |
| R34 the menu bar measures its captions at every change of size | #655, `46004b611` | Nothing to remove |
| R35 the status bar repaints whole | #656, `6881585a9` | Nothing to remove |
| R36 every small button has a window handle | not done | Still requested |
| R37 a covered container is painted | #653, `406508981`; #645, `0c736f31b` | `tyfpcode.ui.coveredpaint` and its suite are deleted; `NothingButTheirStyleIsDrawnOnTheHosts` holds what TyControls asks for |
| R38 a tool window bar paints its whole area | #654, `83162e17f` | Nothing to remove |
| R39 no one switch for animations | #657, `2218179d4` | The document tabs follow the system's setting instead of never animating |
| R40 a frame costs a picture of the whole container | #651, `be12c32f4` | The two hosts around the editor stay without a frame: two separator lines side by side looked wrong |
| R41 a popover builds the windows of its content at every showing | #658, `6862bcb37` | `KeepContent` and `Prepare` instead of `TTyReadyPopover`; the main form no longer overrides `AutoAdjustLayout` |
| R42 a tree paints all its rows for a corner | #654, `8b09db031`, `5f1c7f37b` | Nothing to remove |

R43 to R49, filed the same day as this `main`, are not in it. Each was looked up in the new source and still
holds.

## What else changes with the pin

- A button wider than its icon and caption shows the two together in the middle, where the icon stood at the
  edge before (#650). In the workbench that is *Clear* at the foot of the notifications.
- A new TyControls application of Lazarus declares per-monitor high DPI (#644). TyFPCode's templates did already.
- A content held by a popover is scaled once, not twice, on a monitor of another scale (#666).

## Measurements

Release builds, the window 2540x1248 at 96 DPI, the probe of
[`workbench-performance.md`](workbench-performance.md), elapsed / CPU milliseconds, the best of three rounds. "Old
pin" is 0.9.418.0 with `0e2f47580`, "new pin" the same code with `9556e311d`, "now" without the workarounds. In
two rounds the three ran side by side, which raises elapsed time more than CPU time, so read small differences
with care.

| Operation | Expected | Old pin | New pin | Now |
| --- | --- | --- | --- | --- |
| Create the window | 270 | 342 / 296 | 325 / 246 | 268 / 227 |
| First paint of the window | 100 | 204 / 152 | 158 / 120 | 129 / 117 |
| Hide the side bar | 100 | 123 / 108 | 83 / 82 | 85 / 82 |
| Show the side bar | 100 | 139 / 118 | 63 / 67 | 66 / 69 |
| Show the panel | 100 | 53 / 51 | 35 / 36 | 35 / 37 |
| Command Center, open | 100 | 94 / 80 | 61 / 51 | 50 / 46 |
| Command Center, open again | 100 | 20 / 19 | 14 / 14 | 13 / 13 |
| Hover down the folder tree | 16 | 12 / 11 | 4 / 4 | 4 / 4 |
| Hover across the menu bar | 16 | 6 / 6 | 1 / 1 | 1 / 1 |
| Project page | 100 | 108 / 78 | 34 / 36 | 27 / 29 |
| Search page | 100 | 40 / 34 | 21 / 20 | 16 / 15 |
| Source Control page | 100 | 47 / 41 | 16 / 18 | 15 / 15 |
| Debug page | 100 | 85 / 65 | 40 / 41 | 48 / 43 |
| Problems page | 100 | 40 / 34 | 16 / 16 | 15 / 14 |
| Terminal page | 100 | 52 / 40 | 36 / 36 | 24 / 25 |
| Theme, dark to light | 500 | 348 / 313 | 173 / 190 | 188 / 177 |
| Theme, light to dark | 500 | 256 / 253 | 172 / 162 | 173 / 153 |
| One step of resizing the window | 33 | 191 / 112 | 125 / 90 | 116 / 91 |

The last two columns agree within the noise: nothing TyFPCode did for these requests is missed.

Still over their budgets are the first paint, switching to Welcome (about 200 ms, half of it ATSynEdit copying
its old picture) and resizing. A sample of the resize step on the new pin puts about 40 % of it into Windows
moving the child windows one by one, 18 % into ATSynEdit's repaint and 14 % into everything TyControls paints. What
is left for TyControls there is the number of windows, which is R36.

## Tests

- Removed: `TCoveredPaintTests` (5), for the deleted unit;
  `TWarmWindowsTests.APreparedPopoverHoldsItsContentWithoutShowing`, `APreparedPopoverKeepsItsContentsWindows`
  and `AReturnedPopoverGivesItsContentBack`, for the deleted class. TyControls tests both now.
- New: `TWarmWindowsTests.APopoverIsMadeReadyWithoutShowing`.
- Renamed and turned round: `TIconStoreTests.IconsAreBakedAtOneSize` to `AnotherSizeIsDrawnWhenItIsAskedFor`,
  `TMainFormToolWindowTests.TogglingTheSideBarLeavesCoveredHostsAlone` to
  `NothingButTheirStyleIsDrawnOnTheHosts`.
- `TMainFormOverlaysTests.ThePopoversScaleWithTheWindow` read the size of a closed popover right after the window
  had changed its scale. TyControls scales a kept content when the popover opens next, so the test opens it, and
  opens it again to see that it does not grow twice. Turning `KeepContent` off fails
  `ThePopoversKeepTheirWindowsBetweenShows`.
- The first gate run, at `b24dd5c`, lost two tests. `CopyPathCopiesOnlyARealFile` read an older text from the
  clipboard: it began in the second in which the remote session was connected again, and the remote client
  most likely sent its own clipboard. `TypingIntoALargeUnitIsCheap` took 10.16 ms of its 8 while nine test
  programs of other work ran; the old and the new pin side by side cost the same (42.5 and 41.2 ms for a
  character with its painting). The two processor budgets of `TMainFormIdleTests` now take the best of five
  rounds. Reading the whole text again for each character costs 9.77 ms and still fails; normal is about 4 ms.
- `TNewProjectsTests` built Debug and Release of one project at the same time; now and then one of the two could
  not write the project's `.res`. The modes of one project are built one after the other now.

## Window check

In TyFPCode built from `feature/0.9-tycontrols-performance`:
1. Work as usual for a while: switch tabs, open and close the side bar and the panel, open the Command Center
   twice, scroll a long tree with the pointer over it, change the window's size. Nothing should be slower or look
   different.
2. Open the notifications: icon and caption of *Clear* stand together in the middle.
3. If a second monitor has another scale, move the window there and open the Command Center and the notifications:
   they have the right size, also the second time.
4. In both themes, look over the title bar, the side bar, the status bar and a design.
