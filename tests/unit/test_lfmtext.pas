unit test_lfmtext;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.design.lfmtext;

type
  TLfmTextTests = class(TTestCase)
  private
    function Lines(const ALines: array of string;
      const ALineEnd: string = #13#10): string;
  published
    procedure AnUnchangedFormKeepsItsText;
    procedure OnlyTheChangedPropertyIsRewritten;
    procedure ANewPropertyGoesWhereTheWriterPutsIt;
    procedure ARemovedPropertyLeaves;
    procedure AnAddedComponentIsWrittenInItsParent;
    procedure ADeletedComponentLeavesWithItsChildren;
    procedure ReorderedComponentsMove;
    procedure AComponentUnderAnotherParentMoves;
    procedure ValuesOverSeveralLinesAreOneProperty;
    procedure ACollectionIsOneProperty;
    procedure LineEndsFollowTheOriginal;
    procedure TextTheParserCannotReadIsReplacedWhole;
    procedure FieldsLeaveOutWhatIsInsideAFrame;
    procedure TheRootIsNamed;
    procedure AComponentIsFoundAtItsLine;
    procedure WhatAControlComputesStaysOut;
  end;

implementation

function TLfmTextTests.Lines(const ALines: array of string;
  const ALineEnd: string): string;
var
  Index: Integer;
begin
  Result := '';
  for Index := 0 to High(ALines) do
    Result := Result + ALines[Index] + ALineEnd;
end;

procedure TLfmTextTests.AnUnchangedFormKeepsItsText;
var
  Original, Written: string;
begin
  Original := Lines(['object Form1: TForm1', '  Caption = ''A''',
    '  Left = 1', '  object Button1: TButton', '  end', 'end']);
  Written := Lines(['object Form1: TForm1', '  Left = 1',
    '  Caption = ''A''', '  LCLVersion = ''4.4.0.0''',
    '  object Button1: TButton', '    TabOrder = 0', '  end', 'end']);
  AssertEquals('what the writer adds on its own stays out', Original,
    PatchLfm(Original, Written, Written));
end;

procedure TLfmTextTests.OnlyTheChangedPropertyIsRewritten;
var
  After, Before, Original: string;
begin
  Original := Lines(['object Form1: TForm1', '  Width = 9', '  Left = 1',
    '  object Button1: TButton', '    Caption = ''Go''', '    Left = 8',
    '  end', 'end']);
  Before := Lines(['object Form1: TForm1', '  Left = 1', '  Width = 9',
    '  object Button1: TButton', '    Left = 8', '    Caption = ''Go''',
    '    TabOrder = 0', '  end', 'end']);
  After := StringReplace(Before, 'Left = 8', 'Left = 24', []);
  AssertEquals(StringReplace(Original, 'Left = 8', 'Left = 24', []),
    PatchLfm(Original, Before, After));
end;

procedure TLfmTextTests.ANewPropertyGoesWhereTheWriterPutsIt;
var
  Before: string;
begin
  Before := Lines(['object Form1: TForm1', '  Left = 1', '  Width = 9',
    'end']);
  AssertEquals('after the property the writer puts before it',
    Lines(['object Form1: TForm1', '  Width = 9', '  Left = 1',
    '  Top = 2', 'end']),
    PatchLfm(Lines(['object Form1: TForm1', '  Width = 9', '  Left = 1',
    'end']), Before, Lines(['object Form1: TForm1', '  Left = 1',
    '  Top = 2', '  Width = 9', 'end'])));
  AssertEquals('or first, where nothing comes before it',
    Lines(['object Form1: TForm1', '  Tag = 5', '  Left = 1', '  Width = 9',
    'end']), PatchLfm(Before, Before, Lines(['object Form1: TForm1',
    '  Tag = 5', '  Left = 1', '  Width = 9', 'end'])));
end;

procedure TLfmTextTests.ARemovedPropertyLeaves;
var
  Before: string;
begin
  Before := Lines(['object Form1: TForm1', '  Left = 1',
    '  OnClick = FormClick', 'end']);
  AssertEquals(Lines(['object Form1: TForm1', '  Left = 1', 'end']),
    PatchLfm(Before, Before, Lines(['object Form1: TForm1', '  Left = 1',
    'end'])));
end;

procedure TLfmTextTests.AnAddedComponentIsWrittenInItsParent;
var
  Original: string;
begin
  Original := Lines(['object Form1: TForm1', '  object Panel1: TPanel',
    '    Width = 3', '    Left = 1', '  end', 'end']);
  AssertEquals(Lines(['object Form1: TForm1', '  object Panel1: TPanel',
    '    Width = 3', '    Left = 1', '    object Edit1: TEdit',
    '      Left = 2', '    end', '  end', 'end']),
    PatchLfm(Original, Lines(['object Form1: TForm1',
    '  object Panel1: TPanel', '    Left = 1', '    Width = 3', '  end',
    'end']), Lines(['object Form1: TForm1', '  object Panel1: TPanel',
    '    Left = 1', '    Width = 3', '    object Edit1: TEdit',
    '      Left = 2', '    end', '  end', 'end'])));
end;

procedure TLfmTextTests.ADeletedComponentLeavesWithItsChildren;
var
  Before: string;
begin
  Before := Lines(['object Form1: TForm1', '  object Panel1: TPanel',
    '    object Edit1: TEdit', '    end', '  end', '  object B: TButton',
    '  end', 'end']);
  AssertEquals(Lines(['object Form1: TForm1', '  object B: TButton',
    '  end', 'end']), PatchLfm(Before, Before, Lines([
    'object Form1: TForm1', '  object B: TButton', '  end', 'end'])));
end;

procedure TLfmTextTests.ReorderedComponentsMove;
var
  Before: string;
begin
  Before := Lines(['object Form1: TForm1', '  object A: TButton',
    '    Tag = 1', '  end', '  object B: TButton', '  end', 'end']);
  AssertEquals(Lines(['object Form1: TForm1', '  object B: TButton',
    '  end', '  object A: TButton', '    Tag = 1', '  end', 'end']),
    PatchLfm(Before, Before, Lines(['object Form1: TForm1',
    '  object B: TButton', '  end', '  object A: TButton', '    Tag = 1',
    '  end', 'end'])));
end;

procedure TLfmTextTests.AComponentUnderAnotherParentMoves;
var
  After, Before: string;
begin
  Before := Lines(['object Form1: TForm1', '  object P: TPanel', '  end',
    '  object B: TButton', '    Left = 1', '  end', 'end']);
  After := Lines(['object Form1: TForm1', '  object P: TPanel',
    '    object B: TButton', '      Left = 1', '    end', '  end', 'end']);
  AssertEquals(After, PatchLfm(Before, Before, After));
end;

procedure TLfmTextTests.ValuesOverSeveralLinesAreOneProperty;
var
  After, Before: string;
begin
  Before := Lines(['object Form1: TForm1', '  Hint = ', '    ''one'' +',
    '    ''two''#13''end''', '  Lines.Strings = (', '    ''end''',
    '    ''object B: TButton'')', '  Picture.Data = {', '    0A0B0C',
    '    0D', '  }', '  Tag = 1', 'end']);
  After := StringReplace(Before, '''two''', '''three''', []);
  AssertEquals('the string alone', After, PatchLfm(Before, Before, After));
  After := StringReplace(Before, 'Tag = 1', 'Tag = 2', []);
  AssertEquals('what follows them is found', After, PatchLfm(Before, Before,
    After));
end;

procedure TLfmTextTests.ACollectionIsOneProperty;
var
  After, Before: string;
begin
  Before := Lines(['object Form1: TForm1', '  Panels = <',
    '    item', '      Text = ''a>b''', '      Items = <>', '    end    ',
    '    item', '    end>', '  Empty = <>', '  Tag = 1', 'end']);
  After := StringReplace(Before, 'a>b', 'c', []);
  AssertEquals(After, PatchLfm(Before, Before, After));
  After := StringReplace(Before, 'Tag = 1', 'Tag = 2', []);
  AssertEquals(After, PatchLfm(Before, Before, After));
end;

procedure TLfmTextTests.LineEndsFollowTheOriginal;
begin
  AssertEquals(Lines(['object Form1: TForm1', '  Left = 2', 'end'], #10),
    PatchLfm(Lines(['object Form1: TForm1', '  Left = 1', 'end'], #10),
    Lines(['object Form1: TForm1', '  Left = 1', 'end']),
    Lines(['object Form1: TForm1', '  Left = 2', 'end'])));
end;

procedure TLfmTextTests.TextTheParserCannotReadIsReplacedWhole;
begin
  AssertEquals(Lines(['object Form1: TForm1', '  Left = 2', 'end'], #10),
    PatchLfm('object Form1: TForm1' + #10 + '  ???' + #10,
    Lines(['object Form1: TForm1', '  Left = 1', 'end']),
    Lines(['object Form1: TForm1', '  Left = 2', 'end'])));
end;

procedure TLfmTextTests.FieldsLeaveOutWhatIsInsideAFrame;
var
  Fields: TTyLfmFields;
begin
  Fields := LfmFields(Lines(['object Form1: TForm1',
    '  object Panel1: TPanel', '    object Edit1: TEdit', '    end',
    '    inline Frame1: TFrame1', '      inherited Button1: TButton',
    '      end', '      object Extra: TLabel', '      end', '    end',
    '  end', 'end']));
  AssertEquals(3, Length(Fields));
  AssertEquals('Panel1', Fields[0].Name);
  AssertEquals('TPanel', Fields[0].ClassText);
  AssertEquals('Edit1', Fields[1].Name);
  AssertEquals('Frame1', Fields[2].Name);
  AssertEquals('TFrame1', Fields[2].ClassText);
end;

procedure TLfmTextTests.TheRootIsNamed;
var
  ClassText, Name: string;
begin
  AssertTrue(LfmRoot('inherited Form2: TForm2' + #10 + 'end', Name,
    ClassText));
  AssertEquals('Form2', Name);
  AssertEquals('TForm2', ClassText);
  AssertFalse(LfmRoot('nothing', Name, ClassText));
end;

procedure TLfmTextTests.AComponentIsFoundAtItsLine;
var
  Text: string;
begin
  Text := Lines(['object Form1: TForm1', '  Tag = 1',
    '  object Button1: TButton', '    Caption = ''object B: T''', '  end',
    'end']);
  AssertEquals(3, LfmLineOf(Text, 'button1'));
  AssertEquals(0, LfmLineOf(Text, 'B'));
end;

procedure TLfmTextTests.WhatAControlComputesStaysOut;
var
  Before: string;
begin
  Before := Lines(['object B: TTyButton', '  Caption = ''a''',
    '  Constraints.MinWidth = 9', 'end']);
  AssertEquals(Lines(['object B: TTyButton', '  Caption = ''ab''',
    '  Constraints.MinWidth = 9', 'end']), PatchLfm(Before, Before,
    Lines(['object B: TTyButton', '  Caption = ''ab''',
    '  Constraints.MinHeight = 4', '  Constraints.MinWidth = 12', 'end']),
    ['Constraints.MinWidth', 'Constraints.MinHeight']));
end;

initialization
  RegisterTest(TLfmTextTests);
end.
