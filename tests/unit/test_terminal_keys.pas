unit test_terminal_keys;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, LCLType,
  tyfpcode.ui.terminalkeys;

type
  TTerminalKeysTests = class(TTestCase)
  published
    procedure TheWorkbenchChordsPass;
    procedure CtrlCStaysWithTheShell;
    procedure TheCopyAndPasteChordsStayWithTheTerminal;
    procedure AnExtraModifierMakesAChordAnotherChord;
  end;

implementation

procedure TTerminalKeysTests.TheWorkbenchChordsPass;
begin
  AssertTrue('Ctrl+Shift+P', TerminalPassesShortcut(VK_P, [ssCtrl, ssShift]));
  AssertTrue('Ctrl+P', TerminalPassesShortcut(VK_P, [ssCtrl]));
  AssertTrue('Ctrl+B', TerminalPassesShortcut(VK_B, [ssCtrl]));
  AssertTrue('Ctrl+Shift+J', TerminalPassesShortcut(VK_J, [ssCtrl, ssShift]));
  AssertTrue('Ctrl+Shift+E', TerminalPassesShortcut(VK_E, [ssCtrl, ssShift]));
  AssertTrue('Ctrl+Shift+F', TerminalPassesShortcut(VK_F, [ssCtrl, ssShift]));
  AssertTrue('Ctrl+Shift+G', TerminalPassesShortcut(VK_G, [ssCtrl, ssShift]));
  AssertTrue('Ctrl+Tab', TerminalPassesShortcut(VK_TAB, [ssCtrl]));
  AssertTrue('Ctrl+Shift+Tab',
    TerminalPassesShortcut(VK_TAB, [ssCtrl, ssShift]));
end;

procedure TTerminalKeysTests.CtrlCStaysWithTheShell;
begin
  AssertFalse('Ctrl+C', TerminalPassesShortcut(VK_C, [ssCtrl]));
  AssertFalse('Ctrl+V', TerminalPassesShortcut(VK_V, [ssCtrl]));
  AssertFalse('Ctrl+Space', TerminalPassesShortcut(VK_SPACE, [ssCtrl]));
  AssertFalse('Tab', TerminalPassesShortcut(VK_TAB, []));
  AssertFalse('Escape', TerminalPassesShortcut(VK_ESCAPE, []));
  AssertFalse('P alone', TerminalPassesShortcut(VK_P, []));
  AssertFalse('Ctrl+D', TerminalPassesShortcut(VK_D, [ssCtrl]));
  AssertFalse('Ctrl+Z', TerminalPassesShortcut(VK_Z, [ssCtrl]));
  AssertFalse('Ctrl+R', TerminalPassesShortcut(VK_R, [ssCtrl]));
end;

procedure TTerminalKeysTests.TheCopyAndPasteChordsStayWithTheTerminal;
begin
  AssertFalse('Ctrl+Shift+C',
    TerminalPassesShortcut(VK_C, [ssCtrl, ssShift]));
  AssertFalse('Ctrl+Shift+V',
    TerminalPassesShortcut(VK_V, [ssCtrl, ssShift]));
end;

procedure TTerminalKeysTests.AnExtraModifierMakesAChordAnotherChord;
begin
  AssertFalse('Ctrl+Alt+P', TerminalPassesShortcut(VK_P, [ssCtrl, ssAlt]));
  AssertFalse('Ctrl+Alt+Shift+P',
    TerminalPassesShortcut(VK_P, [ssCtrl, ssAlt, ssShift]));
  AssertFalse('Ctrl+Shift+B', TerminalPassesShortcut(VK_B, [ssCtrl, ssShift]));
  AssertFalse('Ctrl+Alt+B', TerminalPassesShortcut(VK_B, [ssCtrl, ssAlt]));
  AssertFalse('Ctrl+J', TerminalPassesShortcut(VK_J, [ssCtrl]));
  AssertFalse('Ctrl+Alt+Tab', TerminalPassesShortcut(VK_TAB, [ssCtrl, ssAlt]));
  AssertFalse('Shift+Tab', TerminalPassesShortcut(VK_TAB, [ssShift]));
  AssertFalse('Ctrl+Meta+P', TerminalPassesShortcut(VK_P, [ssCtrl, ssMeta]));
end;

initialization
  RegisterTest(TTerminalKeysTests);

end.
