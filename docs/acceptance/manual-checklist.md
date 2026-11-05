# Manual checklist

What the suite cannot see. Run the items a change could have touched against the real window before
accepting a stage, and record what was observed in that stage's acceptance record. Numbers are stable; do
not renumber them, because older records cite them.

```text
   1. the application opens as a TTyForm
   2. an .lpr opens in ATSynEdit
   3. a supported save preserves encoding and line endings
   4. a dirty close offers Save, Discard and Cancel, and each behaves
   5. neither the compiler nor the program freezes the user interface
   6. a broken source yields a diagnostic that navigates to its location
   7. a successful source yields a runnable artifact and its output
   8. Stop waits for observed termination, and a child that ignores termination
      produces an explicit deadline-exceeded report rather than a hang
   9. the application depends on no SynEdit and no tycontrols_dt, and constructs
      exactly three TATSynEdit hosts - the split Code Views (G0-B exit:
      the one-editor assertion TheWorkbenchStillConstructsExactlyOneCodeEditor
      retires here by name, now pinning three editors plus three live views)
  10. the dependency checkouts retain their pre-existing status
  11. NOTICE.md covers every linked work and states the combined-work conclusion
  12. every finding in docs/archive/status/0.9.0-progress.md carries a disposition
  13. the workbench opens into a Start Center that is visible without any action
  14. the Start Center renders only entries that work today, plus Toolchain Health
  15. with no compiler reachable at all, the workbench still opens and a .pas file
      opens, reads and edits
  16. discovery runs in the background; the window never freezes and the Toolchain
      Health row updates by itself
  17. removing lazbuild degrades nothing: Build stays Ready and only the lazbuild
      row reports its absence
  18. Bind Toolchain records the binding, the status bar names it, and it survives a
      restart
  19. several Documents open at once, each switchable from the strip, with the
      dirty marker following the document that is actually dirty
  20. Find shows its bar, finds a literal match, and moves the caret to it
  21. a killed process leaves a Recovery Center row naming the unsaved Document
  22. recovering it fills the editor and leaves it dirty; the file on disk is
      unchanged until the user saves
  23. a Workspace binding overrides the user-level default and survives a restart
  24. opening a file adopts its folder as the Workspace and remembers it as recent
  25. a .lpi opens as a Project and is not itself a Document; its main unit opens as one
  26. the Project Explorer lists every declared file and marks a missing one
  27. the status bar names the Project and the Build Mode Build will use
  28. Build invokes lazbuild and reports its diagnostics
  29. a diagnostic in a unit that is not open opens it and navigates
  30. a modified project unit is saved before the build starts, and a
      modified file outside the Project is NOT saved by it
  31. a malformed .lpi reports and leaves the Workspace usable
  32. opening a .lpi from the command line works
  33. closing the window three times never crashes
  34. the Outline lists the active document's declarations and follows a
      document switch without being asked
  35. completion opens at the caret on Ctrl+J or Ctrl+Space, offers the scope's
      own members before inherited ones, and filters by what is already typed
  36. accepting a completion inserts only the part not yet typed, and the key
      that accepted it never reaches the editor
  37. the popup dismisses without inserting anything when focus leaves it
  38. Definition navigates to a declaration in another unit of the Project
  39. References lists every occurrence across the Project, not only the open file
  40. the worker is a separate process, and killing it degrades the language
      features without disturbing the editor
  41. no language request blocks the window; typing stays responsive throughout
  42. a .lpg opens as a group: its targets list with per-target modes,
      and none of them enters the Document strip
  43. a .lpk opens as a package: its files list, a missing file is marked,
      and its required packages list
  44. a required-but-unprovided package appears as an unresolved node with
      repair text, and a workspace build naming it is refused while editing
      stays usable
  45. switching the configuration in the workspace bar restarts the worker
      with the new build mode and keeps every mirror
  46. applying a CPU/OS target names it in the status bar
  47. a named launch profile from the workspace sidecar runs its executable
      with its arguments, and a missing executable is refused with its path
  48. workspace search finds a needle across project units and package files,
      honours the graph scope, and navigates from a result row
  49. rename previews every file and span, commits atomically, refuses a
      stale version with nothing touched, and cancels cleanly
  50. killing the worker mid-row degrades the language features without
      losing edits, and the next request restarts it with every mirror
  51. the terminal opens as a labelled non-PTY console session, resizes,
      tails its transcript at the scrollback cap, and refuses a PTY
      demand with its reason instead of degrading silently
  52. a declared task runs to completion from the Tasks view, and Stop
      settles a runaway through interrupt, graceful close and tree kill
  53. file, hunk and additive-line stage reach the index, and a commit
      with a dirty open document refuses naming the path while an
      unrelated dirty document never blocks the commit
  54. pull fast-forwards and reloads the clean document, and pull
      against a dirty document refuses with both copies intact
  55. a diverged pull resolves as text, a .pas result gates on reparse,
      an .lfm result gates on marker clearance plus syntax, and a
      .pas/.lfm pair groups as one module
  56. package health names the loop, the missing path and both owners
      with repair links, and a healthy graph reports clean
  57. local deploy copies byte-identical and reports its location, and
      a missing provider reports buildable-but-not-runnable before
      spawning anything
  58. a killed task tree reaps the outliving grandchild, Stop covers
      terminal sessions and task runs, and the status names branch,
      ahead/behind, task state and deploy target
  59. the Start Center offers create from Template, and the template
      browser previews tree, diffs, conflicts and Post Actions
  60. a console project and a unit create from a template through
      preview and commit, and a late failure rolls back to
      identical bytes
  61. a snippet expands as document text with tab-stop navigation,
      never writing a file or touching the Project graph
  62. F1 on a workspace symbol opens its help, F1 on an RTL symbol
      opens the cached source, and an unknown symbol falls back
      through declaration, source, inherited members, related API
      and text search in order
  63. the API Explorer projects package, unit, type and member with
      signatures, visibility, inheritance and navigation to a member
  64. FPDoc skeleton inserts at the right node, preview renders the
      active revision, coverage names every undocumented symbol,
      and the formal build names its failing node
  65. Golden Journeys 1-3, 7 and the professional-workspace plus
      daily-engineering loops still pass by hand
  66. one unit splits into three Views, an edit in one converges all
      three on one version with one Undo history, and no refresh
      steals editor focus
  67. closing one View leaves the Document open with the survivors
      still committing exactly once
  68. a dirty Document whose file changed on disk reconciles by
      base/local/remote comparison with the overlapping-edit shape,
      losing neither side
  69. the maximized workbench shows exactly one Results Shelf page behind
      ten tab buttons, every bottom memo one click away, collapse hiding
      all ten and restoring the selection
  70. the left Navigator and the right Search/Rename sidebars collapse and
      restore with their splitters, the Code host keeping the remainder
      in all four combinations with the majority of the client area
  71. the shelf selection plus all three collapsed flags survive a restart
      through the four layout.* settings keys, an unknown page falling
      back to output and corrupt booleans reading as defaults
  72. the 18-memo census still holds with hidden shelf memos addressable,
      the G0-B exit corpus still runs, and G0-D stays open with R1 requested
  73. a TyControls application creates from the template through preview
      and commit, and its form LFM loads in the designer host
  74. opening the generated form shows Code plus Design side by side
      with matching Frame and Scene revisions on the poll tick
  75. a move plus property prepare reaches the host and commits through
      the version-checked document path, a stale prepare refusing
  76. killing the designer host degrades the view with Restart, Previous
      Profile and Safe Mode offers, and recovery keeps the last
      accepted LFM revision with the .lfm bytes unchanged
  77. switching the host Profile needs no IDE restart, rollback
      restores the previous profile, and the SessionId stays stable
  78. Journey 4 opens its first leg: create the TyControls RAD
      application, open its form in the host, see matching revisions,
      prepare a change, kill the host, watch the session recover
  79. Golden Journeys 1-3, 7-9 plus the 0.1.5-0.1.9 loops still pass so
      far as automation plus real-binary launches reach
  80. Journey 4 grows its third leg: invoke the empty OnClick event,
      land on the new method in the Code View with Design still
      visible, rename the button with Pascal plus LFM in one undo,
      open a form with a missing class and see Unresolved instead
      of damage
  81. Journey 4 grows its fourth leg: install a local design-time .lpk
      while the IDE runs, watch only a new Host profile compile, see
      the component in the Palette, place it on a real TTyForm, save,
      build, run; then break the package and watch the rollback keep
      the prior generation alive with the main IDE never restarting
  82. Journey 7 opens its debug leg: launch a built console program
      under the adapter, break on a source line, inspect stack plus
      locals plus watches, continue and terminate
  83. kill the adapter and watch the session fail with fate reported
      and Documents untouched, the main IDE never restarting
  84. Golden Journeys 1-3, 7-9 plus the 0.1.5-0.3.0 loops still pass so
      far as automation plus real-binary launches reach
  85. Journey 7 grows its test leg: discover the workspace FPCUnit
      suite, run all plus selected plus failed, inspect a failure
      with source navigation, debug the selected test with the Debug
      Session linked, keep history plus line coverage
  86. kill the adapter mid-run and watch completed results stay with
      the IDE alive, the main workbench never restarting
  87. Golden Journeys 1-3, 7-9 plus the 0.1.5-0.3.1 loops still pass so
      far as automation plus real-binary launches reach
  88. Journey 7 grows its diagnose leg: profile a built console program
      for CPU plus memory, capture a HeapTrc leak with source
      navigation, import a crash trace with stacks, compare two
      compatible sessions with noise warnings, export a redacted
      bundle; then kill the collector mid-run and watch partial data
      stay with the IDE alive
  89. Golden Journeys 1-3, 7-9 plus the 0.1.5-0.3.2 loops still pass so
      far as automation plus real-binary launches reach
  90. install the demo extension with no native code entering the main
      IDE, invoke its command, render its remote view, answer a
      provider request; then crash it into quarantine and roll an
      update back, with Documents intact and the IDE alive
  91. Golden Journeys 1-3, 7-9 plus the 0.1.5-0.4.0 loops still pass so
      far as automation plus real-binary launches reach
  92. scaffold the demo extension from the SDK template, generate and diff
      its bindings, launch it under the isolated dev profile, inspect
      its redacted RPC trace, run its contract suite against the mock
      broker, and describe launch plus attach, with Documents untouched
      and the main IDE never restarting
  93. Golden Journeys 1-3, 7-9 plus the 0.1.5-0.4.1 loops still pass so
      far as automation plus real-binary launches reach
  94. route two Workspaces through the Broker, bind two Toolchains without
      silent moves, run CLI doctor plus build plus test with JSON, open
      portable plus Temporary Profile plus Safe Modes, migrate with
      rollback, export a redacted bundle, with Documents intact and dirty
      state never lost
  95. Golden Journeys 1-3, 7-9 plus the 0.1.5-0.9.0 loops still pass so
      far as automation plus real-binary launches reach
  96. the Command Center lists every shipped command with reason,
      filters workbench.build to one row, invokes Start Center through
      the same button handler, and dismisses without opening a document
  97. the Command Center finds a Project unit plus a top-level Workspace
      file by typed query and opens the file through the same
      invocation the button path uses
  98. the Operation Center lists the active build with state,
      requests cancel through the stop path, and dismisses
      without terminating the operation
  99. the Operation Center nests Compile Packages plus Link under
      the Build with the derived 62 aggregate, refuses the
      conflicting Toolchain claim, retains channel events under
      the bound, and dismisses without terminating anything
 100. the Notification Center coalesces three posts of one key
      to one row with three occurrences, acknowledges through
      the invoke path, and dismisses without acknowledging
 101. the keybinding viewer lists every shipped command with
      its default chord or unbound, surfaces a seeded conflict
      naming winner plus loser, and dismisses without
      rebinding anything
 102. a failed build finishes its Operation as Failed and posts
      one coalesced notification, a passing build plus a clean
      or stopped run finish quietly, and Stop plus restart
      never double-posts
 103. a passing build toasts once with no row and no shelf
      change, a failed build reveals Output without moving
      focus and posts no toast, and the status names counts
      after failure while matching the controller when quiet
 104. the Command Center finds a declaration in the active document
      by typed query and navigates to its line through the same
      invocation the button path uses, with an empty outline
      listing no symbol rows
 105. the Command Center finds an open project plus package by
      typed query and opens each through the same invocation
      the button path uses, with an empty graph listing
      no project or package rows
 106. the Command Center finds a registered template plus a staged
      API member by typed query, selects the template plus opens
      the member through the same invocation the button path uses,
      with empty catalogs listing no template or API rows
 107. an outline arrival feeds the explorer under the file's unit,
      a re-feed after an edit replaces moved members without
      duplicating, and the Command Center lists the fed member
      as one workspace row with the new line
 108. a `ws:` query lists only workspace rows, an uppercase
      prefix matches, an unknown prefix still searches, and
      ordinary text without a prefix is unchanged
 109. the Context Bar names Startup plus Configuration plus
      Target plus Toolchain plus Launch Profile, a group lists
      its targets with the first selected, a document switch
      keeps Target plus Profile, a single choice collapses while
      staying inspectable in the status, and selecting a profile
      never starts a process

Golden Journey 2 no-op round trip (spec 30.3) - drive it with:
  tools\roundtrip-lpi.ps1 -Mode Prepare
  ...open the staged build_modes.lpi, change nothing, Save All, close...
  tools\roundtrip-lpi.ps1 -Mode Compare
```
