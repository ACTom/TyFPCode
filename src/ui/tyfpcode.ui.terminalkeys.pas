unit tyfpcode.ui.terminalkeys;

{$mode objfpc}{$H+}

interface

uses
  Classes, LCLType;

function TerminalPassesShortcut(AKey: Word; AShift: TShiftState): Boolean;

implementation

function TerminalPassesShortcut(AKey: Word; AShift: TShiftState): Boolean;
begin
  if AShift = [ssCtrl] then
    Exit((AKey = VK_P) or (AKey = VK_B) or (AKey = VK_TAB));
  if AShift = [ssCtrl, ssShift] then
    Exit((AKey = VK_P) or (AKey = VK_J) or (AKey = VK_E) or (AKey = VK_F) or
      (AKey = VK_G) or (AKey = VK_TAB));
  Result := False;
end;

end.
