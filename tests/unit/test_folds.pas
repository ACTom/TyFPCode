unit test_folds;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.core.lexer,
  tyfpcode.core.lexpascal, tyfpcode.core.lexlfm, tyfpcode.core.lexjson,
  tyfpcode.core.lexcss, tyfpcode.core.lexjs, tyfpcode.core.lexxml,
  tyfpcode.core.lexhtml, tyfpcode.core.folds, test_support;

type
  TFoldsTests = class(TTestCase)
  private
    procedure Check(const AName, AFile: string;
      const ALines: array of string; const AExpected: string);
    function ShownFolds(const AFile: string;
      const AText: UnicodeString): string;
  published
    procedure AUnitFoldsBySectionsAndRoutines;
    procedure ClassesAndRecordsFoldAndForwardOnesDoNot;
    procedure NestedRoutinesFoldWithTheirBodies;
    procedure BlocksFoldInsideARoutine;
    procedure ConditionalBranchesDoNotUnbalanceTheRest;
    procedure RegionsAndCommentsFold;
    procedure AProgramFoldsItsMainBlock;
    procedure BrokenCodeStillFoldsWhatIsWhole;
    procedure FormsFoldTheirObjects;
    procedure BracketsAndElementsFold;
    procedure EveryLineEndingCounts;
    procedure TheMainFormFoldsInTime;
    procedure EveryUnitOfOursFoldsItsRoutines;
  end;

implementation

function TFoldsTests.ShownFolds(const AFile: string;
  const AText: UnicodeString): string;
var
  Fold: TTyFold;
begin
  Result := '';
  for Fold in FindFolds(LineLexerForFile(AFile), AText) do
    Result := Result + Format('%d-%d ', [Fold.First, Fold.Last]);
  Result := Trim(Result);
end;

procedure TFoldsTests.Check(const AName, AFile: string;
  const ALines: array of string; const AExpected: string);
var
  Line: string;
  Text: string;
begin
  Text := '';
  for Line in ALines do
    Text := Text + Line + #10;
  AssertEquals(AName, AExpected, ShownFolds(AFile, UTF8Decode(Text)));
end;

procedure TFoldsTests.AUnitFoldsBySectionsAndRoutines;
begin
  Check('a unit', 'a.pas', [
    'unit a;',
    '',
    'interface',
    '',
    'uses',
    '  Classes;',
    '',
    'const',
    '  One = 1;',
    '  Two = 2;',
    '',
    'procedure P(const AName: string;',
    '  var AValue: Integer);',
    '',
    'implementation',
    '',
    'procedure P(const AName: string;',
    '  var AValue: Integer);',
    'var',
    '  X: Integer;',
    'begin',
    '  X := 1;',
    'end;',
    '',
    'initialization',
    '  P('''', X);',
    'end.'],
    '3-13 5-6 8-10 15-23 17-23 19-20 21-23 25-26');
end;

procedure TFoldsTests.ClassesAndRecordsFoldAndForwardOnesDoNot;
begin
  Check('types', 'a.pas', [
    'unit a;',
    'interface',
    'type',
    '  TA = class;',
    '  IA = interface;',
    '  TClass = class of TA;',
    '  EA = class(Exception);',
    '  TEvent = procedure(Sender: TObject) of object;',
    '  TA = class(TObject)',
    '  private',
    '    F: Integer;',
    '    class var G: Integer;',
    '  public',
    '    procedure P;',
    '    class function Q: Integer;',
    '  end;',
    '  TR = packed record',
    '    case Integer of',
    '      0: (X: Integer);',
    '      1: (Y: record',
    '        Z: Byte;',
    '      end);',
    '  end;',
    '  IB = interface',
    '    [''{00000000-0000-0000-0000-000000000000}'']',
    '  end;',
    '  TH = class helper for TA',
    '    procedure R;',
    '  end;',
    'implementation',
    'end.'],
    '2-29 3-29 9-16 17-23 20-22 24-26 27-29');
end;

procedure TFoldsTests.NestedRoutinesFoldWithTheirBodies;
begin
  Check('nested', 'a.pas', [
    'unit a;',
    'interface',
    'implementation',
    'procedure Later; forward;',
    'function GetTick: Integer; external ''x'' name ''y'';',
    'procedure Outer;',
    '  procedure Inner;',
    '  begin',
    '  end;',
    'begin',
    '  Inner;',
    'end;',
    'procedure Later;',
    'begin',
    'end;',
    'end.'],
    '3-15 6-12 7-9 8-9 10-12 13-15 14-15');
end;

procedure TFoldsTests.BlocksFoldInsideARoutine;
begin
  Check('blocks', 'a.pas', [
    'program a;',
    'procedure P;',
    'begin',
    '  try',
    '    case X of',
    '      1: begin',
    '        Y;',
    '      end;',
    '    end;',
    '  finally',
    '    repeat',
    '      Z;',
    '    until Self.End;',
    '  end;',
    'end;',
    'begin',
    'end.'],
    '2-15 3-15 4-14 5-9 6-8 11-13 16-17');
end;

procedure TFoldsTests.ConditionalBranchesDoNotUnbalanceTheRest;
begin
  Check('conditional code', 'a.pas', [
    'unit a;',
    'interface',
    'implementation',
    'procedure P;',
    '{$IFDEF X}',
    'begin',
    '  A;',
    '{$ELSE}',
    'begin',
    '  B;',
    '{$ENDIF}',
    'end;',
    'procedure Q;',
    'begin',
    'end;',
    'end.'],
    '3-15 4-12 5-7 8-11 9-12 13-15 14-15');
end;

procedure TFoldsTests.RegionsAndCommentsFold;
begin
  Check('regions', 'a.pas', [
    'unit a;',
    '{ one',
    '',
    '  two }',
    'interface',
    '// a',
    '// b',
    '',
    '// alone',
    '{$REGION ''types''}',
    'type',
    '  TX = Integer;',
    '{$ENDREGION}',
    'implementation',
    'end.'],
    '2-4 5-12 6-7 10-13 11-12');
end;

procedure TFoldsTests.AProgramFoldsItsMainBlock;
begin
  Check('a program', 'a.lpr', [
    'program a;',
    'uses',
    '  SysUtils;',
    'var',
    '  X: Integer;',
    'begin',
    '  X := 1;',
    'end.'],
    '2-3 4-5 6-8');
end;

procedure TFoldsTests.BrokenCodeStillFoldsWhatIsWhole;
begin
  Check('a missing end', 'a.pas', [
    'unit a;',
    'interface',
    'implementation',
    'procedure P;',
    'begin',
    '  if X then begin',
    'end;',
    'procedure Q;',
    'begin',
    'end;',
    'end.'],
    '3-10 6-7 8-10 9-10');
  Check('one end too many', 'a.pas', [
    'unit a;',
    'interface',
    'implementation',
    'procedure P;',
    'begin',
    'end;',
    'end;',
    'procedure Q;',
    'begin',
    'end;',
    'end.'],
    '3-10 4-6 5-6 8-10 9-10');
end;

procedure TFoldsTests.FormsFoldTheirObjects;
begin
  Check('a form', 'a.lfm', [
    'object Form1: TForm1',
    '  Left = 0',
    '  object List1: TListView',
    '    Columns = <',
    '      item',
    '        Width = 1',
    '      end>',
    '    Picture.Data = {',
    '      0A',
    '    }',
    '  end',
    'end'],
    '1-12 3-11 4-7 5-7 8-10');
end;

procedure TFoldsTests.BracketsAndElementsFold;
begin
  Check('JSON', 'a.json', [
    '{',
    '  "a": [',
    '    1',
    '  ],',
    '  "b": {"c": 1}',
    '}'],
    '1-6 2-4');
  Check('CSS', 'a.css', [
    'a {',
    '  color: red;',
    '}'],
    '1-3');
  Check('JavaScript', 'a.js', [
    'function a() {',
    '  if (b) {',
    '    c("}");',
    '  }',
    '}'],
    '1-5 2-4');
  Check('XML', 'a.xml', [
    '<a>',
    '  <b x="1"',
    '    y="2">',
    '    <c/>',
    '  </b>',
    '</a>'],
    '1-6 2-5');
  Check('HTML', 'a.html', [
    '<body>',
    '  <img src="a">',
    '  <p>one',
    '  <ul>',
    '    <li>x</li>',
    '  </ul>',
    '</body>'],
    '1-7 4-6');
end;

procedure TFoldsTests.EveryLineEndingCounts;
const
  Expected = '1-3';
begin
  AssertEquals('line feeds', Expected, ShownFolds('a.json', '{'#10'1'#10'}'));
  AssertEquals('both', Expected, ShownFolds('a.json', '{'#13#10'1'#13#10'}'));
  AssertEquals('carriage returns', Expected,
    ShownFolds('a.json', '{'#13'1'#13'}'));
end;

procedure TFoldsTests.TheMainFormFoldsInTime;
var
  Folds: TTyFolds;
  Path: string;
  Since: QWord;
  Text: UnicodeString;
begin
  Path := IncludeTrailingPathDelimiter(RepositoryRoot) +
    'ide/tyfpcode.mainform.pas';
  Text := UTF8Decode(ReadTestFile(Path));
  Since := GetTickCount64;
  Folds := FindFolds(LineLexerForFile(Path), Text);
  Since := GetTickCount64 - Since;
  AssertTrue('it has many folds: ' + IntToStr(Length(Folds)),
    Length(Folds) > 1000);
  AssertTrue(Format('it takes %d ms', [Since]), Since < 400);
end;

procedure TFoldsTests.EveryUnitOfOursFoldsItsRoutines;
var
  Folder, Found, Path, Text: string;
  Fold: TTyFold;
  Folds: TTyFolds;
  Info: TSearchRec;
  Bodies, Files, Index, Routines: Integer;
  Lines: TStringList;
begin
  Folder := IncludeTrailingPathDelimiter(RepositoryRoot) + 'src/core/';
  Files := 0;
  Lines := TStringList.Create;
  try
    if FindFirst(Folder + '*.pas', faAnyFile, Info) = 0 then
      repeat
        Path := Folder + Info.Name;
        Text := ReadTestFile(Path);
        Lines.Text := Text;
        Folds := FindFolds(LineLexerForFile(Path), UTF8Decode(Text));
        Bodies := 0;
        for Index := 0 to Lines.Count - 1 do
          if Lines[Index] = 'end;' then
            Inc(Bodies);
        Routines := 0;
        for Fold in Folds do
          if (Fold.Column = 1) and (Fold.Kind in [fokRoutine, fokBlock]) and
            (Lines[Fold.Last - 1] = 'end;') and
            (Pos('begin', Lines[Fold.First - 1]) <> 1) then
            Inc(Routines);
        Found := Info.Name;
        AssertEquals(Found + ' folds each routine', Bodies, Routines);
        Inc(Files);
      until FindNext(Info) <> 0;
    FindClose(Info);
  finally
    Lines.Free;
  end;
  AssertTrue('the units were read', Files > 30);
end;

initialization
  RegisterTest(TFoldsTests);
end.
