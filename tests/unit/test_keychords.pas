unit test_keychords;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, LCLType,
  tyfpcode.app.keychords;

type
  TKeyChordTests = class(TTestCase)
  published
    procedure AChordNamesItsKeyAndModifiers;
    procedure EveryKeyGoesBothWays;
    procedure ModifiersComeInOneOrder;
    procedure WhatIsNoChordIsRefused;
  end;

implementation

procedure TKeyChordTests.AChordNamesItsKeyAndModifiers;
var
  Key: Word;
  Shift: TShiftState;
begin
  AssertTrue('Ctrl+Shift+F9', TryParseChord('Ctrl+Shift+F9', Key, Shift));
  AssertEquals('the function key', VK_F9, Key);
  AssertTrue('both modifiers', Shift = [ssCtrl, ssShift]);
  AssertTrue('Ctrl+/', TryParseChord('Ctrl+/', Key, Shift));
  AssertEquals('the slash', VK_LCL_SLASH, Key);
  AssertTrue('alt+left', TryParseChord('alt+left', Key, Shift));
  AssertEquals('names need no case', VK_LEFT, Key);
  AssertTrue('a key alone', TryParseChord('F5', Key, Shift));
  AssertTrue('has no modifier', Shift = []);
end;

procedure TKeyChordTests.EveryKeyGoesBothWays;
const
  Keys: array[0..20] of Word = (VK_A, VK_Z, VK_0, VK_9, VK_F1, VK_F12,
    VK_F24, VK_TAB, VK_RETURN, VK_ESCAPE, VK_SPACE, VK_PRIOR, VK_NEXT,
    VK_INSERT, VK_DELETE, VK_BACK, VK_LCL_COMMA, VK_LCL_POINT, VK_LCL_MINUS,
    VK_LCL_EQUAL, VK_LCL_TILDE);
var
  Back, Key: Word;
  Shift: TShiftState;
begin
  for Key in Keys do
  begin
    AssertTrue('a name for ' + IntToStr(Key), ChordText(Key, [ssAlt]) <> '');
    AssertTrue('that is read again',
      TryParseChord(ChordText(Key, [ssAlt]), Back, Shift));
    AssertEquals('as the same key', Key, Back);
    AssertTrue('with its modifier', Shift = [ssAlt]);
  end;
end;

procedure TKeyChordTests.ModifiersComeInOneOrder;
begin
  AssertEquals('Ctrl+Shift+P', NormalChord('shift+ctrl+p'));
  AssertEquals('Ctrl+Alt+B', NormalChord('Alt+Ctrl+B'));
  AssertEquals('Ctrl+-', NormalChord('ctrl+-'));
end;

procedure TKeyChordTests.WhatIsNoChordIsRefused;
var
  Key: Word;
  Shift: TShiftState;
begin
  AssertFalse('nothing', TryParseChord('', Key, Shift));
  AssertFalse('a modifier alone', TryParseChord('Ctrl+', Key, Shift));
  AssertFalse('a word', TryParseChord('Ctrl+Something', Key, Shift));
  AssertFalse('a function key too far', TryParseChord('F25', Key, Shift));
  AssertEquals('and has no text', '', NormalChord('Ctrl+Something'));
  AssertEquals('as a key without a name has none', '',
    ChordText(VK_LWIN, [ssCtrl]));
end;

initialization
  RegisterTest(TKeyChordTests);

end.
