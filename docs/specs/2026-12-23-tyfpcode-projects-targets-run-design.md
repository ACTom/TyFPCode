# New projects, target platforms and the run bar — design

**Goal:** what the customer asked for on 2026-12-23 after looking at the designer: the title bar builds, runs
and switches the build mode as in IntelliJ IDEA; a new project starts with well-chosen values instead of a
copy of Lazarus's; and the project tree offers the target platforms that have a compiler, as in Delphi.

**Authority:** product spec §20 (build), §28.21 (templates) and §24 (workbench).

## What was wrong

- Only the two application templates write a project file. Console, Library, Test and Empty write a program
  without one, so they have no build modes. The package file is not one Lazarus can read, and its unit has
  the name of the package's own source.
- The applications have one build mode, `Default`, without checks. The program lands beside the sources.
- A new project is written into the folder of the open project, or into the user's home folder.
- A target can be chosen in the status bar, and the build ignores it. The list is fixed, whatever is
  installed.
- The path of the program is taken from the project file as it is written. With `$(BuildMode)` in it, Run
  finds no file.
- Run and Debug refuse when nothing was built in this session, and run the old program when a file was saved
  since the build.

## Values of a new project

One unit writes every project file, so the templates cannot differ.

| Value | Choice | Why not Lazarus's |
| --- | --- | --- |
| Folder | `<projects folder>/<name>`, following the name until the folder is typed. The projects folder is where the last project was created, first `TyFPCodeProjects` in the user's folder | Lazarus asks when saving |
| Build modes | `Debug` (active) and `Release` | Lazarus writes one, `Default` |
| Program | `build/$(TargetOS)-$(TargetCPU)/$(BuildMode)/<name>` | Beside the sources, one file for every mode and platform |
| Units | `build/$(TargetOS)-$(TargetCPU)/$(BuildMode)/units` | `lib/$(TargetCPU)-$(TargetOS)`, one folder for both modes, so switching compiles everything again |
| Debug | Range, overflow, I/O and stack checks, assertions, local variables filled with garbage, `-O1`, Dwarf 3, `DEBUG` defined | Lazarus's `Default` has none of them |
| Release | `-O3`, smart linking, no debug information, stripped, `RELEASE` defined | The same as Lazarus's Release mode, plus the define |
| High DPI | `Scaled`, `Application.Scaled`, manifest `True/PM_V2`, long paths | Lazarus writes no awareness, so Windows stretches the window |
| Version | 1.0.0.0 with the project's name as product and description | None |
| Icon | A plain window, `<name>.ico` | None in the template until now |
| Ignored by git | `.gitignore` with `build/`, `backup/`, `*.lps` | None |

Ruling: Debug does not use heaptrc, which Lazarus's Debug mode does — a windowed program shows its report as
message boxes at every exit, and a console program prints it after its own output — cost if wrong: leaks are
found one option later.

Ruling: packages keep their own output folders — the LCL compiled into every project's `build` would take a
minute for each — cost if wrong: a package built by two compilers for one platform is compiled again when the
compiler changes.

Ruling: units and forms stay beside the project file — `New Form` and the designer put them there, and
`build/` keeps the folder clean — cost if wrong: a `src` folder is made by hand.

## Target platforms

A platform is a processor and a system, such as `aarch64-linux`. It is offered when a compiler for its
processor and its run-time units are both installed:

```text
<root>/bin/<host>/   fpc, and ppc386 / ppcx64 / ppca64 / ppcarm or ppcross386 / ppcrossx64 / ppcrossa64 / ppcrossarm
<root>/units/<cpu>-<os>/rtl/system.ppu
```

This is the layout of the FPC installer, of the Lazarus installer with its cross add-ons, and of fpcupdeluxe.
On this machine the rule says exactly what compiling a small program for seven platforms says.

Compilers are looked for in this order; the first that has a platform builds it:

1. the bound toolchain,
2. compilers the user added (`cross.compilers` in the settings, *Add Cross Compiler...* in the window),
3. `fpcupdeluxe` and `lazarus` folders at the root of fixed drives and in the user's folder.

The build stays with the user's `lazbuild`, its configuration and packages: `--os`, `--cpu` and, when another
compiler has the platform, `--compiler`. The widgetset is Lazarus's default for the system, except on macOS,
where `lazbuild` would take carbon, which has no 64-bit processors: there it is `--ws=cocoa`.

The project tree shows *Build Modes* and *Target Platforms* with the active one emphasised; a double click
makes another one active. The choice belongs to the project and is remembered in the user's settings. The
program's path follows it. A program for another system is built and not started: Run and Debug say so.

Ruling: only platforms that can be built are shown, as the customer asked — cost if wrong: a user who expects
Linux in the list finds *Add Cross Compiler...* instead.

## The run bar

At the right of the title bar, before the window buttons:

```text
[ Debug v ] [ Windows 64-bit v ]  [hammer] [play] [bug] [stop]
```

- The two lists are `TTyMenuButton`s with the project's build modes and the platforms, the same as in the
  tree. They are gone without a project.
- Build, Run, Debug and Stop are the commands of the menu, with their keys in the hint. Run becomes Continue
  while the debugger is stopped.
- Run and Debug build first when they have to: nothing was built for this mode and platform, a file is
  unsaved, or a source is newer than the program. They start when the build succeeded.
- When the window is narrow, the platform goes first, then the mode; the buttons stay.
